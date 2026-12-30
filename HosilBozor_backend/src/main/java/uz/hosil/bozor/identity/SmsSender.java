package uz.hosil.bozor.identity;

/** Sends one text message. Production needs an implementation for the chosen SMS provider. */
public interface SmsSender {

    void send(String phone, String text);
}
