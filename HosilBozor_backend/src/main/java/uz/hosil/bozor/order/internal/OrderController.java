package uz.hosil.bozor.order.internal;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.hosil.bozor.delivery.DeliveryMethod;
import uz.hosil.bozor.identity.CurrentUser;
import uz.hosil.bozor.shared.PageOf;
import uz.hosil.bozor.shared.Text;

@RestController
@RequestMapping("/api/v1/orders")
class OrderController {

    enum As { BUYER, FARM }

    /** pricePerKg is the price the buyer saw. Without a destination, the farmer delivers to the business address. */
    record NewOrder(
            @NotNull UUID businessId,
            @NotNull UUID listingId,
            @NotNull @Positive @Digits(integer = 10, fraction = 2) BigDecimal quantityKg,
            @NotNull @Positive @Digits(integer = 12, fraction = 2) BigDecimal pricePerKg,
            @NotNull DeliveryMethod deliveryMethod,
            @Size(max = 200) String destination) {
    }

    record Decline(@Size(max = 300) String reason) {
    }

    record Cancel(@NotBlank @Size(max = 300) String reason) {
    }

    private final OrderService orders;

    OrderController(OrderService orders) {
        this.orders = orders;
    }

    /** The app makes one new key per order and sends the same key again if it retries. */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    OrderView place(@RequestHeader("Idempotency-Key") UUID key, @Valid @RequestBody NewOrder order,
                    Authentication authentication) {
        return orders.place(order, key, CurrentUser.id(authentication));
    }

    @GetMapping
    PageOf<OrderView> list(@RequestParam(defaultValue = "BUYER") As as,
                           @RequestParam(required = false) PurchaseOrder.State state,
                           @RequestParam(defaultValue = "0") @Min(0) @Max(1000) int page,
                           @RequestParam(defaultValue = "20") @Min(1) @Max(50) int size,
                           Authentication authentication) {
        UUID userId = CurrentUser.id(authentication);
        return as == As.BUYER ? orders.bought(userId, state, page, size) : orders.sold(userId, state, page, size);
    }

    @GetMapping("/{id}")
    OrderView show(@PathVariable UUID id, Authentication authentication) {
        return orders.show(id, CurrentUser.id(authentication));
    }

    @PostMapping("/{id}/accept")
    OrderView accept(@PathVariable UUID id, Authentication authentication) {
        return orders.accept(id, CurrentUser.id(authentication));
    }

    @PostMapping("/{id}/decline")
    OrderView decline(@PathVariable UUID id, @Valid @RequestBody(required = false) Decline decline,
                      Authentication authentication) {
        return orders.decline(id, decline == null ? null : Text.clean(decline.reason()),
                CurrentUser.id(authentication));
    }

    @PostMapping("/{id}/cancel")
    OrderView cancel(@PathVariable UUID id, @Valid @RequestBody Cancel cancel, Authentication authentication) {
        return orders.cancel(id, cancel.reason().strip(), CurrentUser.id(authentication));
    }

    @PostMapping("/{id}/ready")
    OrderView ready(@PathVariable UUID id, Authentication authentication) {
        return orders.readyForPickup(id, CurrentUser.id(authentication));
    }

    @PostMapping("/{id}/dispatch")
    OrderView dispatch(@PathVariable UUID id, Authentication authentication) {
        return orders.dispatch(id, CurrentUser.id(authentication));
    }

    @PostMapping("/{id}/receive")
    OrderView receive(@PathVariable UUID id, Authentication authentication) {
        return orders.receive(id, CurrentUser.id(authentication));
    }
}
