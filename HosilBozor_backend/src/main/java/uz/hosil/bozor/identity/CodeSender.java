package uz.hosil.bozor.identity;

/** Sends a sign-in code to the person who owns the phone number. */
public interface CodeSender {

    void send(String phone, String code);
}
