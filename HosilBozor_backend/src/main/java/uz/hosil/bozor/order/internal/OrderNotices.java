package uz.hosil.bozor.order.internal;

import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.Locale;
import java.util.UUID;
import org.springframework.stereotype.Component;
import uz.hosil.bozor.business.BusinessAccess;
import uz.hosil.bozor.farm.FarmAccess;
import uz.hosil.bozor.notification.Notices;

/** Tells the other side about each change to an order. Phone numbers stay in the app. */
@Component
class OrderNotices {

    private static final DateTimeFormatter TIME =
            DateTimeFormatter.ofPattern("dd.MM, HH:mm").withZone(ZoneId.of("Asia/Tashkent"));

    private final Notices notices;
    private final BusinessAccess businesses;
    private final FarmAccess farms;

    OrderNotices(Notices notices, BusinessAccess businesses, FarmAccess farms) {
        this.notices = notices;
        this.businesses = businesses;
        this.farms = farms;
    }

    void changed(OrderView order, String change, Side by, String reason) {
        if (by != Side.BUYER) {
            tell(businesses.ownerOf(order.business().id()), "notice.buyer." + change, order, order.farm().name(), reason);
        }
        if (by != Side.FARM) {
            tell(farms.ownerOf(order.farm().id()), "notice.farm." + change, order, order.business().name(), reason);
        }
    }

    private void tell(UUID person, String message, OrderView order, String otherSide, String reason) {
        notices.tell(person, message + (reason == null ? "" : ".reason"), order.productName(),
                number(order.quantityKg()), number(order.total()), otherSide, TIME.format(order.answerBy()),
                reason == null ? "" : reason);
    }

    /** 1 250 000,5 with spaces that do not break across lines. */
    private static String number(BigDecimal value) {
        DecimalFormatSymbols symbols = new DecimalFormatSymbols(Locale.ROOT);
        symbols.setGroupingSeparator('\u00A0');
        symbols.setDecimalSeparator(',');
        return new DecimalFormat("#,##0.##", symbols).format(value);
    }
}
