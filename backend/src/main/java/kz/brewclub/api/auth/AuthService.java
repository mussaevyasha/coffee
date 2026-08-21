package kz.brewclub.api.auth;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import kz.brewclub.api.auth.dto.AuthDtos;
import kz.brewclub.api.city.City;
import kz.brewclub.api.city.CityRepository;
import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.user.User;
import kz.brewclub.api.user.UserDto;
import kz.brewclub.api.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class AuthService {

    public static final String ROLE_CUSTOMER = "CUSTOMER";

    private final OtpService otpService;
    private final UserRepository userRepository;
    private final CityRepository cityRepository;
    private final JwtService jwtService;
    private final RefreshTokenService refreshTokenService;

    public AuthDtos.OtpRequestResponse requestOtp(String phone) {
        OtpService.OtpIssue issue = otpService.request(phone);
        return new AuthDtos.OtpRequestResponse(issue.ttlSeconds(), issue.resendAfterSeconds(), issue.devCode());
    }

    @Transactional
    public AuthDtos.OtpVerifyResponse verifyOtp(String phone, String code) {
        otpService.verify(phone, code);
        Optional<User> user = userRepository.findByPhoneAndDeletedAtIsNull(phone);
        if (user.isEmpty()) {
            return AuthDtos.OtpVerifyResponse.newUser(jwtService.createRegistrationToken(phone));
        }
        RefreshTokenService.TokenPair pair = issueFor(user.get());
        return AuthDtos.OtpVerifyResponse.ok(pair.accessToken(), pair.refreshToken(), UserDto.from(user.get()));
    }

    @Transactional
    public AuthDtos.AuthResponse register(AuthDtos.RegisterBody body) {
        String phone;
        try {
            Claims claims = jwtService.parseAuthToken(body.registrationToken());
            if (!JwtService.TYP_REGISTRATION.equals(claims.get("typ", String.class))) {
                throw new ApiException(ErrorCode.REGISTRATION_TOKEN_INVALID);
            }
            phone = claims.getSubject();
        } catch (JwtException e) {
            throw new ApiException(ErrorCode.REGISTRATION_TOKEN_INVALID);
        }

        Optional<User> existing = userRepository.findByPhoneAndDeletedAtIsNull(phone);
        User user;
        if (existing.isPresent()) {
            user = existing.get();
        } else {
            City city = cityRepository.findById(body.cityId())
                    .filter(City::isActive)
                    .orElseThrow(() -> new ApiException(ErrorCode.CITY_NOT_FOUND));
            user = new User();
            user.setPhone(phone);
            user.setName(body.name());
            user.setGender(body.gender());
            user.setCity(city);
            user.setLocale(normalizeLocale(body.locale()));
            user = userRepository.save(user);
        }
        RefreshTokenService.TokenPair pair = issueFor(user);
        return new AuthDtos.AuthResponse(pair.accessToken(), pair.refreshToken(), UserDto.from(user));
    }

    @Transactional
    public AuthDtos.AuthResponse refresh(String refreshToken) {
        RefreshToken consumed = refreshTokenService.consume(refreshToken, PrincipalType.USER);
        User user = userRepository.findByIdAndDeletedAtIsNull(consumed.getPrincipalId())
                .orElseThrow(() -> new ApiException(ErrorCode.REFRESH_TOKEN_INVALID));
        RefreshTokenService.TokenPair pair = issueFor(user);
        return new AuthDtos.AuthResponse(pair.accessToken(), pair.refreshToken(), UserDto.from(user));
    }

    public void logout(String refreshToken) {
        refreshTokenService.revoke(refreshToken);
    }

    private RefreshTokenService.TokenPair issueFor(User user) {
        return refreshTokenService.issue(new AuthPrincipal(user.getId(), PrincipalType.USER, ROLE_CUSTOMER));
    }

    public static String normalizeLocale(String locale) {
        if (locale == null || locale.isBlank()) {
            return "ru";
        }
        if (!Set.of("ru", "kk").contains(locale)) {
            throw new ApiException(ErrorCode.VALIDATION_ERROR);
        }
        return locale;
    }
}
