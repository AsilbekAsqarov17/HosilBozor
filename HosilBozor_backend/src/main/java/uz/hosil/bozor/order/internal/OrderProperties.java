package uz.hosil.bozor.order.internal;

import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("hosil.orders")
record OrderProperties(Duration answerWithin, int maxUnansweredPerPerson) {
}
