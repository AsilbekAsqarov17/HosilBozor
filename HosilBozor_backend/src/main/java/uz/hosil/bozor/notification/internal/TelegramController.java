package uz.hosil.bozor.notification.internal;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uz.hosil.bozor.identity.CurrentUser;
import uz.hosil.bozor.shared.ApiException;

/** Connects a person's Telegram, where they hear about their orders. */
@RestController
@RequestMapping("/api/v1/me/telegram")
class TelegramController {

    /** The app hides everything about Telegram when it is not available. */
    record Status(boolean available, boolean connected) {
    }

    record Invite(String url) {
    }

    private static final Logger log = LoggerFactory.getLogger(TelegramController.class);

    private final TelegramBot bot;
    private final TelegramLinks links;

    TelegramController(TelegramBot bot, TelegramLinks links) {
        this.bot = bot;
        this.links = links;
    }

    @GetMapping
    Status show(Authentication authentication) {
        return new Status(bot.enabled(), bot.enabled() && links.isConnected(CurrentUser.id(authentication)));
    }

    @PostMapping("/invite")
    Invite invite(Authentication authentication) {
        String name;
        try {
            if (!bot.enabled()) {
                throw unavailable();
            }
            name = bot.name();
        } catch (BotProblem problem) {
            log.error("Could not ask Telegram for the bot's name: {}", problem.getMessage());
            throw unavailable();
        }
        return new Invite("https://t.me/" + name + "?start=" + links.invite(CurrentUser.id(authentication)));
    }

    @DeleteMapping
    Status disconnect(Authentication authentication) {
        links.disconnect(CurrentUser.id(authentication));
        return show(authentication);
    }

    private static ApiException unavailable() {
        return new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "telegram_unavailable");
    }
}
