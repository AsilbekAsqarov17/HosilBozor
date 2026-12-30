package uz.hosil.bozor.identity.internal;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;
import uz.hosil.bozor.identity.CodeSender;

/** Writes codes to the log, for development only. */
@Component
@Profile("local")
class LocalCodeSender implements CodeSender {

    private static final Logger log = LoggerFactory.getLogger(LocalCodeSender.class);

    @Override
    public void send(String phone, String code) {
        log.info("Sign-in code for {}: {}", phone, code);
    }
}
