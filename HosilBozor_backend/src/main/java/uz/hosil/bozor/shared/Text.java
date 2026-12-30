package uz.hosil.bozor.shared;

public final class Text {

    private Text() {
    }

    /** Trims text and turns empty text into null. */
    public static String clean(String value) {
        return value == null || value.isBlank() ? null : value.strip();
    }
}
