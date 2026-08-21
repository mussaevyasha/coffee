package kz.brewclub.api.barista;

import jakarta.validation.Valid;
import kz.brewclub.api.barista.dto.BaristaDtos;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/barista/auth")
@RequiredArgsConstructor
public class BaristaAuthController {

    private final BaristaAuthService baristaAuthService;

    @PostMapping("/login")
    public BaristaDtos.BaristaAuthResponse login(@Valid @RequestBody BaristaDtos.LoginBody body) {
        return baristaAuthService.login(body.phone(), body.password());
    }

    @PostMapping("/refresh")
    public BaristaDtos.BaristaAuthResponse refresh(@Valid @RequestBody BaristaDtos.RefreshBody body) {
        return baristaAuthService.refresh(body.refreshToken());
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> logout(@Valid @RequestBody BaristaDtos.LogoutBody body) {
        baristaAuthService.logout(body.refreshToken());
        return ResponseEntity.noContent().build();
    }
}
