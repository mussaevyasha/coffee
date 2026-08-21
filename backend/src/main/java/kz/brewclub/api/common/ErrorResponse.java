package kz.brewclub.api.common;

/** RFC-7807-ish error body: {"code": "SUBSCRIPTION_EXPIRED", "message": "<localized>", "status": 409} */
public record ErrorResponse(String code, String message, int status) {
}
