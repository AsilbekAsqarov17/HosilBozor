package uz.hosil.bozor.identity.internal;

import uz.hosil.bozor.shared.ApiException;

final class PhoneNumber {

    private PhoneNumber() {
    }

    /** Accepts common ways to write an Uzbek number and returns +998XXXXXXXXX. */
    static String normalize(String input) {
        String compact = input.replaceAll("[\\s()-]", "");
        if (compact.matches("998[0-9]{9}")) {
            compact = "+" + compact;
        }
        if (!compact.matches("\\+998[0-9]{9}")) {
            throw ApiException.invalid("invalid_phone");
        }
        return compact;
    }
}
