package kz.brewclub.api.redemption;

import kz.brewclub.api.auth.AuthPrincipal;
import kz.brewclub.api.auth.JwtService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;

@RestController
@RequestMapping("/qr")
@RequiredArgsConstructor
public class QrController {

    private static final int REFRESH_IN_SECONDS = 30;

    private final JwtService jwtService;

    public record QrResponse(String token, Instant expiresAt, long ttlSeconds, int refreshInSeconds) {
    }

    /** Rotating one-time QR payload. Client refreshes every 30 s; token itself lives 40 s. */
    @GetMapping("/current")
    public QrResponse current(@AuthenticationPrincipal AuthPrincipal principal) {
        JwtService.QrToken qr = jwtService.createQrToken(principal.id());
        return new QrResponse(qr.token(), qr.expiresAt(), jwtService.qrTtlSeconds(), REFRESH_IN_SECONDS);
    }
}
