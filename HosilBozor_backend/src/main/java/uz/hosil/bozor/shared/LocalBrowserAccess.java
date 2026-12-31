package uz.hosil.bozor.shared;

import java.util.List;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.core.Ordered;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.filter.CorsFilter;

/** Lets the app run in a browser on the developer's own computer. Phones do not need this. */
@Configuration(proxyBeanMethods = false)
@Profile("local")
class LocalBrowserAccess {

    @Bean
    FilterRegistrationBean<CorsFilter> localBrowserFilter() {
        CorsConfiguration rules = new CorsConfiguration();
        rules.setAllowedOriginPatterns(List.of("http://localhost:[*]"));
        rules.setAllowedMethods(List.of("GET", "POST", "PATCH", "DELETE"));
        rules.setAllowedHeaders(List.of("Authorization", "Content-Type", "Accept-Language", "Idempotency-Key"));
        UrlBasedCorsConfigurationSource paths = new UrlBasedCorsConfigurationSource();
        paths.registerCorsConfiguration("/api/**", rules);
        FilterRegistrationBean<CorsFilter> filter = new FilterRegistrationBean<>(new CorsFilter(paths));
        // Before sign-in is checked, because a browser asks for permission without a token.
        filter.setOrder(Ordered.HIGHEST_PRECEDENCE);
        return filter;
    }
}
