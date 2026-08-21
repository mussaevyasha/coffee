package kz.brewclub.api.auth;

import jakarta.validation.Valid;
import kz.brewclub.api.auth.dto.AuthDtos;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    @PostMapping("/otp/request")
    public AuthDtos.OtpRequestResponse requestOtp(@Valid @RequestBody AuthDtos.OtpRequestBody body) {
        return authService.requestOtp(body.phone());
    }

    @PostMapping("/otp/verify")
    public AuthDtos.OtpVerifyResponse verifyOtp(@Valid @RequestBody AuthDtos.OtpVerifyBody body) {
        return authService.verifyOtp(body.phone(), body.code());
    }

    @PostMapping("/register")
    public AuthDtos.AuthResponse register(@Valid @RequestBody AuthDtos.RegisterBody body) {
        return authService.register(body);
    }

    @PostMapping("/refresh")
    public AuthDtos.AuthResponse refresh(@Valid @RequestBody AuthDtos.RefreshBody body) {
        return authService.refresh(body.refreshToken());
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> logout(@Valid @RequestBody AuthDtos.LogoutBody body) {
        authService.logout(body.refreshToken());
        return ResponseEntity.noContent().build();
    }
}
