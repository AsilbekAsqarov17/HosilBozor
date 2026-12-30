package uz.hosil.bozor.identity.internal;

import java.time.Instant;
import java.util.UUID;

record RefreshToken(UUID id, UUID userId, UUID sessionId, Instant expiresAt, Instant usedAt, Instant revokedAt) {
}
