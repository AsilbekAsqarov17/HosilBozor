package uz.hosil.bozor.shared;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.context.annotation.AnnotationConfigApplicationContext;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

class LocalBrowserAccessTest {

    @Test
    void allowsTheAppInABrowserOnThisComputerOnly() throws Exception {
        assertThat(permissionFor("http://localhost:5000").getHeader("Access-Control-Allow-Origin"))
                .isEqualTo("http://localhost:5000");
        assertThat(permissionFor("https://example.com").getStatus()).isEqualTo(403);
        assertThat(permissionFor("http://localhost.example.com:5000").getStatus()).isEqualTo(403);
    }

    @Test
    void isOffOutsideTheLocalProfile() {
        try (var context = new AnnotationConfigApplicationContext(LocalBrowserAccess.class)) {
            assertThat(context.containsBean("localBrowserFilter")).isFalse();
        }
    }

    private static MockHttpServletResponse permissionFor(String origin) throws Exception {
        MockHttpServletRequest request = new MockHttpServletRequest("OPTIONS", "/api/v1/orders");
        request.addHeader("Origin", origin);
        request.addHeader("Access-Control-Request-Method", "POST");
        request.addHeader("Access-Control-Request-Headers", "authorization,content-type,idempotency-key");
        MockHttpServletResponse response = new MockHttpServletResponse();
        new LocalBrowserAccess().localBrowserFilter().getFilter().doFilter(request, response, new MockFilterChain());
        return response;
    }
}
