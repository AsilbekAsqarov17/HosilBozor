package uz.hosil.bozor.order.internal;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.business.BusinessAccess;
import uz.hosil.bozor.catalog.ListingStock;
import uz.hosil.bozor.delivery.Deliveries;
import uz.hosil.bozor.delivery.DeliveryMethod;
import uz.hosil.bozor.farm.FarmAccess;
import uz.hosil.bozor.identity.People;
import uz.hosil.bozor.order.internal.OrderController.NewOrder;
import uz.hosil.bozor.shared.ApiException;
import uz.hosil.bozor.shared.PageOf;
import uz.hosil.bozor.shared.Text;

/** Each action changes the order, its stock, its delivery and its history together, or not at all. */
@Service
@Transactional
class OrderService {

    private final OrderRepository orders;
    private final OrderReader reader;
    private final OrderEvents events;
    private final OrderNotices notices;
    private final ListingStock stock;
    private final Deliveries deliveries;
    private final BusinessAccess businesses;
    private final FarmAccess farms;
    private final People people;
    private final OrderProperties properties;
    private final JdbcClient db;
    private final Clock clock;

    OrderService(OrderRepository orders, OrderReader reader, OrderEvents events, OrderNotices notices,
                 ListingStock stock, Deliveries deliveries, BusinessAccess businesses, FarmAccess farms, People people,
                 OrderProperties properties, JdbcClient db, Clock clock) {
        this.orders = orders;
        this.reader = reader;
        this.events = events;
        this.notices = notices;
        this.stock = stock;
        this.deliveries = deliveries;
        this.businesses = businesses;
        this.farms = farms;
        this.people = people;
        this.properties = properties;
        this.db = db;
        this.clock = clock;
    }

    public OrderView place(NewOrder input, UUID repeatKey, UUID userId) {
        // One new order at a time per person, so parallel requests cannot repeat an order or pass the limit.
        db.sql("SELECT pg_advisory_xact_lock(hashtextextended(:name, 0))").param("name", "orders-of:" + userId)
                .query((row, index) -> true).list();
        Optional<PurchaseOrder> earlier = orders.findByPlacedByAndRepeatKey(userId, repeatKey);
        if (earlier.isPresent()) {
            return repeated(earlier.get(), input);
        }
        businesses.requireOwner(input.businessId(), userId);
        if (orders.countUnanswered(userId) >= properties.maxUnansweredPerPerson()) {
            throw ApiException.invalid("too_many_unanswered_orders");
        }

        UUID orderId = UUID.randomUUID();
        ListingStock.Reserved reserved =
                stock.reserve(orderId, input.listingId(), input.quantityKg(), input.pricePerKg());
        if (farms.isMember(reserved.farmId(), userId)) {
            throw ApiException.invalid("own_farm");
        }
        Instant now = clock.instant();
        orders.saveAndFlush(new PurchaseOrder(orderId, input.businessId(), reserved.farmId(), input.listingId(),
                userId, repeatKey, reserved.title(), input.quantityKg(), reserved.pricePerKg(),
                now.plus(properties.answerWithin()), now));
        deliveries.plan(orderId, input.deliveryMethod(), farms.pickupPoint(reserved.farmId()),
                destination(input), input.quantityKg());
        record(orderId, "PLACED", Side.BUYER, userId, null);
        return view(orderId, Side.BUYER);
    }

    public OrderView accept(UUID orderId, UUID userId) {
        PurchaseOrder order = lockForFarm(orderId, userId);
        order.accept(clock.instant());
        return changed(order, "ACCEPTED", Side.FARM, userId, null);
    }

    public OrderView decline(UUID orderId, String reason, UUID userId) {
        PurchaseOrder order = lockForFarm(orderId, userId);
        order.decline();
        stock.giveBack(orderId);
        return changed(order, "DECLINED", Side.FARM, userId, reason);
    }

    public OrderView cancel(UUID orderId, String reason, UUID userId) {
        PurchaseOrder order = lock(orderId);
        Side side = sideOf(order.businessId(), order.farmId(), userId);
        order.cancel(side);
        stock.giveBack(orderId);
        return changed(order, "CANCELLED", side, userId, reason);
    }

    public OrderView readyForPickup(UUID orderId, UUID userId) {
        PurchaseOrder order = lockForFarm(orderId, userId);
        order.requireAccepted();
        deliveries.readyForPickup(orderId);
        return changed(order, "READY_FOR_PICKUP", Side.FARM, userId, null);
    }

    public OrderView dispatch(UUID orderId, UUID userId) {
        PurchaseOrder order = lockForFarm(orderId, userId);
        order.requireAccepted();
        deliveries.onTheWay(orderId);
        return changed(order, "ON_THE_WAY", Side.FARM, userId, null);
    }

    /** Works even if the farmer forgot to mark the order ready or on the way. */
    public OrderView receive(UUID orderId, UUID userId) {
        PurchaseOrder order = lock(orderId);
        if (sideOf(order.businessId(), order.farmId(), userId) != Side.BUYER) {
            throw new ApiException(HttpStatus.FORBIDDEN, "forbidden");
        }
        order.complete();
        stock.markSold(orderId);
        deliveries.handedOver(orderId);
        return changed(order, "COMPLETED", Side.BUYER, userId, null);
    }

    /** Does nothing if somebody answered or cancelled first. */
    public void expire(UUID orderId) {
        PurchaseOrder order = lock(orderId);
        if (order.expire(clock.instant())) {
            stock.giveBack(orderId);
            orders.saveAndFlush(order);
            record(orderId, "EXPIRED", Side.SYSTEM, null, null);
        }
    }

    @Transactional(readOnly = true)
    public List<UUID> overdue() {
        return orders.findOverdue(clock.instant());
    }

    @Transactional(readOnly = true)
    public OrderView show(UUID orderId, UUID userId) {
        PurchaseOrder order = orders.findById(orderId).orElseThrow(ApiException::notFound);
        return view(orderId, sideOf(order.businessId(), order.farmId(), userId));
    }

    @Transactional(readOnly = true)
    public PageOf<OrderView> bought(UUID userId, PurchaseOrder.State state, int page, int size) {
        return reader.boughtBy(userId, state, page, size);
    }

    @Transactional(readOnly = true)
    public PageOf<OrderView> sold(UUID userId, PurchaseOrder.State state, int page, int size) {
        return reader.soldBy(farms.farmsOf(userId), state, page, size);
    }

    /** The app repeats a request when it did not get the answer. It must be the same order. */
    private OrderView repeated(PurchaseOrder order, NewOrder input) {
        OrderView view = view(order.id(), Side.BUYER);
        String destination = Text.clean(input.destination());
        boolean same = order.businessId().equals(input.businessId())
                && order.listingId().equals(input.listingId())
                && order.quantityKg().compareTo(input.quantityKg()) == 0
                && order.pricePerKg().compareTo(input.pricePerKg()) == 0
                && view.delivery().method() == input.deliveryMethod()
                && (input.deliveryMethod() == DeliveryMethod.PICKUP || destination == null
                        || destination.equals(view.delivery().destination()));
        if (!same) {
            throw new ApiException(HttpStatus.CONFLICT, "repeat_key_used");
        }
        return view;
    }

    private String destination(NewOrder input) {
        if (input.deliveryMethod() == DeliveryMethod.PICKUP) {
            return null;
        }
        String destination = Text.clean(input.destination());
        return destination == null ? businesses.address(input.businessId()) : destination;
    }

    private PurchaseOrder lock(UUID orderId) {
        return orders.lock(orderId).orElseThrow(ApiException::notFound);
    }

    private PurchaseOrder lockForFarm(UUID orderId, UUID userId) {
        PurchaseOrder order = lock(orderId);
        if (sideOf(order.businessId(), order.farmId(), userId) != Side.FARM) {
            throw new ApiException(HttpStatus.FORBIDDEN, "forbidden");
        }
        return order;
    }

    /** Answers "not found" to anyone outside the order, so they cannot learn that it exists. */
    private Side sideOf(UUID businessId, UUID farmId, UUID userId) {
        if (businesses.isOwner(businessId, userId)) {
            return Side.BUYER;
        }
        farms.requireMember(farmId, userId);
        return Side.FARM;
    }

    private OrderView changed(PurchaseOrder order, String change, Side side, UUID userId, String reason) {
        orders.saveAndFlush(order);
        record(order.id(), change, side, userId, reason);
        return view(order.id(), side);
    }

    private void record(UUID orderId, String change, Side side, UUID userId, String reason) {
        events.add(orderId, change, side, userId, reason);
        notices.changed(reader.find(orderId, side).orElseThrow(ApiException::notFound), change, side, reason);
    }

    private OrderView view(UUID orderId, Side side) {
        OrderView order = reader.find(orderId, side).orElseThrow(ApiException::notFound);
        People.Contact contact = null;
        if (order.state().showsPhones()) {
            contact = people.contact(side == Side.BUYER
                    ? farms.ownerOf(order.farm().id()) : businesses.ownerOf(order.business().id()));
        }
        return order.with(contact, events.of(orderId));
    }
}
