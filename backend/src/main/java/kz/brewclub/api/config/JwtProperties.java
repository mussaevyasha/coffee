package kz.brewclub.api.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app.jwt")
public record JwtProperties(
        String secret,
        String qrSecret,
        long accessTtlMinutes,
        long refreshTtlDays,
        long registrationTtlMinutes,
        long qrTtlSeconds
) {
}
