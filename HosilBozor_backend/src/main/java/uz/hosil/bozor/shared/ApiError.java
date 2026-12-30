package uz.hosil.bozor.shared;

import java.util.Map;

public record ApiError(String code, String message, Map<String, String> fields) {
}
