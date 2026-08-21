package kz.brewclub.api.auth;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import kz.brewclub.api.config.JwtProperties;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.UUID;

/**
 * Issues and parses the three stateless token types:
 * access (typ=access), registration (typ=reg) — signed with the auth secret;
 * QR (typ=qr) — signed with a SEPARATE secret.
 * Refresh tokens are opaque and handled in the refresh_tokens table.
 */
@Service
public class JwtService {

    public static final String TYP_ACCESS = "access";
    public static final String TYP_REGISTRATION = "reg";
    public static final String TYP_QR = "qr";

    private final JwtProperties props;
    private final SecretKey authKey;
    private final SecretKey qrKey;

    public JwtService(JwtProperties props) {
        this.props = props;
        this.authKey = Keys.hmacShaKeyFor(props.secret().getBytes(StandardCharsets.UTF_8));
        this.qrKey = Keys.hmacShaKeyFor(props.qrSecret().getBytes(StandardCharsets.UTF_8));
    }

    public String createAccessToken(AuthPrincipal principal) {
        Instant now = Instant.now();
        return Jwts.builder()
                .subject(principal.id().toString())
                .claim("typ", TYP_ACCESS)
                .claim("ptype", principal.type().name())
                .claim("role", principal.role())
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(props.accessTtlMinutes(), ChronoUnit.MINUTES)))
                .signWith(authKey)
                .compact();
    }

    public String createRegistrationToken(String phone) {
        Instant now = Instant.now();
        return Jwts.builder()
                .subject(phone)
                .claim("typ", TYP_REGISTRATION)
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(props.registrationTtlMinutes(), ChronoUnit.MINUTES)))
                .signWith(authKey)
                .compact();
    }

    public record QrToken(String token, String jti, Instant expiresAt) {
    }

    public QrToken createQrToken(UUID userId) {
        Instant now = Instant.now();
        Instant expiresAt = now.plus(props.qrTtlSeconds(), ChronoUnit.SECONDS);
        String jti = UUID.randomUUID().toString();
        String token = Jwts.builder()
                .subject(userId.toString())
                .id(jti)
                .claim("typ", TYP_QR)
                .issuedAt(Date.from(now))
                .expiration(Date.from(expiresAt))
                .signWith(qrKey)
                .compact();
        return new QrToken(token, jti, expiresAt);
    }

    /** @throws io.jsonwebtoken.JwtException if invalid/expired */
    public Claims parseAuthToken(String token) {
        return Jwts.parser().verifyWith(authKey).build().parseSignedClaims(token).getPayload();
    }

    /** @throws io.jsonwebtoken.JwtException if invalid/expired */
    public Claims parseQrToken(String token) {
        return Jwts.parser().verifyWith(qrKey).build().parseSignedClaims(token).getPayload();
    }

    public long qrTtlSeconds() {
        return props.qrTtlSeconds();
    }

    public long refreshTtlDays() {
        return props.refreshTtlDays();
    }
}
