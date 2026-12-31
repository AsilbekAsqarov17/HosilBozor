package uz.hosil.bozor.notification.internal;

import java.time.Duration;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.SmartLifecycle;
import org.springframework.stereotype.Component;

/**
 * Asks Telegram what people wrote to the bot. This needs no public address, so it also works on a developer's
 * computer. Telegram allows only one listener for a bot at a time.
 */
@Component
class BotListener implements SmartLifecycle {

    private static final Logger log = LoggerFactory.getLogger(BotListener.class);
    private static final Duration AFTER_A_PROBLEM = Duration.ofSeconds(5);

    private final TelegramBot bot;
    private final TelegramLinks links;
    private volatile Thread listener;

    BotListener(TelegramBot bot, TelegramLinks links) {
        this.bot = bot;
        this.links = links;
    }

    @Override
    public void start() {
        if (bot.enabled()) {
            listener = Thread.ofVirtual().name("telegram-bot").start(this::listen);
        }
    }

    @Override
    public void stop() {
        Thread running = listener;
        listener = null;
        if (running != null) {
            running.interrupt();
        }
    }

    @Override
    public boolean isRunning() {
        return listener != null;
    }

    private void listen() {
        long next = 0;
        while (listener == Thread.currentThread()) {
            try {
                for (TelegramBot.Heard heard : bot.listen(next)) {
                    next = heard.updateId() + 1;
                    answer(heard);
                }
            } catch (RuntimeException problem) {
                if (listener != Thread.currentThread()) {
                    return;
                }
                log.warn("Could not hear from the Telegram bot: {}", describe(problem));
                try {
                    Thread.sleep(AFTER_A_PROBLEM);
                } catch (InterruptedException stopped) {
                    return;
                }
            }
        }
    }

    private void answer(TelegramBot.Heard heard) {
        // In a group, everyone would see the orders.
        if (!heard.privateChat() || heard.text().isBlank()) {
            return;
        }
        try {
            bot.send(heard.chatId(), links.answer(heard));
        } catch (RuntimeException problem) {
            log.warn("Could not answer in Telegram: {}", describe(problem));
        }
    }

    private static String describe(RuntimeException problem) {
        return problem instanceof BotProblem ? problem.getMessage() : problem.toString();
    }
}
