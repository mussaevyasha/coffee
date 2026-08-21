package kz.brewclub.api.auth.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import kz.brewclub.api.user.Gender;
import kz.brewclub.api.user.UserDto;

public final class AuthDtos {

    private AuthDtos() {
    }

    public record OtpRequestBody(@NotBlank String phone) {
    }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record OtpRequestResponse(long ttlSeconds, long resendAfterSeconds, String devCode) {
    }

    public record OtpVerifyBody(@NotBlank String phone, @NotBlank String code) {
    }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record OtpVerifyResponse(
            String status,               // OK | NEW_USER
            String accessToken,
            String refreshToken,
            UserDto user,
            String registrationToken
    ) {
        public static OtpVerifyResponse ok(String accessToken, String refreshToken, UserDto user) {
            return new OtpVerifyResponse("OK", accessToken, refreshToken, user, null);
        }

        public static OtpVerifyResponse newUser(String registrationToken) {
            return new OtpVerifyResponse("NEW_USER", null, null, null, registrationToken);
        }
    }

    public record RegisterBody(
            @NotBlank String registrationToken,
            @NotBlank String name,
            @NotNull Gender gender,
            @NotNull Long cityId,
            String locale
    ) {
    }

    public record AuthResponse(String accessToken, String refreshToken, UserDto user) {
    }

    public record RefreshBody(@NotBlank String refreshToken) {
    }

    public record LogoutBody(@NotBlank String refreshToken) {
    }
}
