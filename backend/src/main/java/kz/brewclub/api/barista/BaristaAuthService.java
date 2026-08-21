package kz.brewclub.api.barista;

import kz.brewclub.api.auth.AuthPrincipal;
import kz.brewclub.api.auth.PrincipalType;
import kz.brewclub.api.auth.RefreshToken;
import kz.brewclub.api.auth.RefreshTokenService;
import kz.brewclub.api.barista.dto.BaristaDtos;
import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class BaristaAuthService {

    private final BaristaRepository baristaRepository;
    private final PasswordEncoder passwordEncoder;
    private final RefreshTokenService refreshTokenService;

    @Transactional
    public BaristaDtos.BaristaAuthResponse login(String phone, String password) {
        Barista barista = baristaRepository.findByPhoneAndActiveTrue(phone)
                .orElseThrow(() -> new ApiException(ErrorCode.INVALID_CREDENTIALS));
        if (!passwordEncoder.matches(password, barista.getPasswordHash())) {
            throw new ApiException(ErrorCode.INVALID_CREDENTIALS);
        }
        return respond(barista);
    }

    @Transactional
    public BaristaDtos.BaristaAuthResponse refresh(String refreshToken) {
        RefreshToken consumed = refreshTokenService.consume(refreshToken, PrincipalType.BARISTA);
        Barista barista = baristaRepository.findByIdAndActiveTrue(consumed.getPrincipalId())
                .orElseThrow(() -> new ApiException(ErrorCode.REFRESH_TOKEN_INVALID));
        return respond(barista);
    }

    public void logout(String refreshToken) {
        refreshTokenService.revoke(refreshToken);
    }

    private BaristaDtos.BaristaAuthResponse respond(Barista barista) {
        RefreshTokenService.TokenPair pair = refreshTokenService.issue(
                new AuthPrincipal(barista.getId(), PrincipalType.BARISTA, barista.getRole().name()));
        return new BaristaDtos.BaristaAuthResponse(pair.accessToken(), pair.refreshToken(),
                BaristaDtos.BaristaDto.from(barista));
    }
}
