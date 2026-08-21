package kz.brewclub.api.auth;

import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.HexFormat;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class RefreshTokenService {

    private final RefreshTokenRepository refreshTokenRepository;
    private final JwtService jwtService;

    public record TokenPair(String accessToken, String refreshToken) {
    }

    @Transactional
    public TokenPair issue(AuthPrincipal principal) {
        String access = jwtService.createAccessToken(principal);
        String raw = UUID.randomUUID().toString().replace("-", "") + UUID.randomUUID().toString().replace("-", "");
        RefreshToken entity = new RefreshToken();
        entity.setPrincipalType(principal.type());
        entity.setPrincipalId(principal.id());
        entity.setTokenHash(sha256(raw));
        entity.setExpiresAt(Instant.now().plus(jwtService.refreshTtlDays(), ChronoUnit.DAYS));
        refreshTokenRepository.save(entity);
        return new TokenPair(access, raw);
    }

    /**
     * Validates + revokes the presented refresh token (rotation).
     * Returns the principal (id + type); caller re-resolves the role and calls {@link #issue}.
     */
    @Transactional
    public RefreshToken consume(String rawToken, PrincipalType expectedType) {
        RefreshToken token = refreshTokenRepository.findByTokenHash(sha256(rawToken))
                .orElseThrow(() -> new ApiException(ErrorCode.REFRESH_TOKEN_INVALID));
        if (token.isRevoked() || token.getExpiresAt().isBefore(Instant.now())
                || token.getPrincipalType() != expectedType) {
            throw new ApiException(ErrorCode.REFRESH_TOKEN_INVALID);
        }
        token.setRevoked(true);
        refreshTokenRepository.save(token);
        return token;
    }

    @Transactional
    public void revoke(String rawToken) {
        refreshTokenRepository.findByTokenHash(sha256(rawToken)).ifPresent(token -> {
            token.setRevoked(true);
            refreshTokenRepository.save(token);
        });
    }

    @Transactional
    public void revokeAllFor(PrincipalType type, UUID principalId) {
        refreshTokenRepository.revokeAllFor(type, principalId);
    }

    public static String sha256(String value) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            return HexFormat.of().formatHex(digest.digest(value.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
