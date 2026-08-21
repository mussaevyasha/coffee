package kz.brewclub.api.common;

/**
 * Machine-readable error codes returned to clients as {@code {code, message, status}}.
 * Messages are localized via messages_ru.properties / messages_kk.properties
 * (key {@code error.<CODE>}).
 */
public enum ErrorCode {
    VALIDATION_ERROR(400),
    UNAUTHORIZED(401),
    FORBIDDEN(403),
    NOT_FOUND(404),
    INTERNAL_ERROR(500),

    OTP_INVALID(400),
    OTP_EXPIRED(400),
    OTP_TOO_MANY_ATTEMPTS(429),
    OTP_RESEND_COOLDOWN(429),
    REGISTRATION_TOKEN_INVALID(401),
    REFRESH_TOKEN_INVALID(401),
    INVALID_CREDENTIALS(401),

    USER_NOT_FOUND(404),
    CITY_NOT_FOUND(404),
    CAFE_NOT_FOUND(404),
    PLAN_NOT_FOUND(404),
    MENU_ITEM_NOT_FOUND(404),
    MENU_ITEM_NOT_AVAILABLE(409),
    REDEMPTION_NOT_FOUND(404),
    REDEMPTION_NOT_PENDING(409),
    REDEMPTION_EXPIRED(409),
    PAYMENT_NOT_FOUND(404),

    NO_SUBSCRIPTION(404),
    SUBSCRIPTION_EXPIRED(409),
    QR_EXPIRED(409),
    QR_ALREADY_USED(409),
    DAILY_LIMIT_REACHED(409),
    NOT_A_WORKDAY(409),
    NO_COFFEES_LEFT(409),

    PAYMENT_PROVIDER_NOT_CONFIGURED(503);

    private final int status;

    ErrorCode(int status) {
        this.status = status;
    }

    public int status() {
        return status;
    }
}
