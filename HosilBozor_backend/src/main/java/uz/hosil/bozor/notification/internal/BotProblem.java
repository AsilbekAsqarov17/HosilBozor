package uz.hosil.bozor.notification.internal;

import java.time.Duration;

/**
 * Telegram did not do what was asked. Never holds the original problem, because its text has the bot's address, and
 * the address has the token.
 */
class BotProblem extends RuntimeException {

    private final int status;
    private final Duration waitFor;

    /** The status is 0 when there was no answer. */
    BotProblem(String what, int status, Duration waitFor) {
        super(what);
        this.status = status;
        this.waitFor = waitFor;
    }

    /** The person blocked the bot, or the chat is gone. */
    boolean chatIsClosed() {
        return status == 403 || (status == 400 && getMessage().contains("chat not found"));
    }

    /** How long Telegram asked to wait. Null if it did not. */
    Duration waitFor() {
        return waitFor;
    }
}
