package kz.brewclub.api.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app.otp")
public record OtpProperties(
        boolean exposeDevCode,
        long ttlSeconds,
        long resendCooldownSeconds,
        int maxAttempts
) {
}
