package kz.brewclub.api.user;

import kz.brewclub.api.auth.AuthService;
import kz.brewclub.api.auth.PrincipalType;
import kz.brewclub.api.auth.RefreshTokenService;
import kz.brewclub.api.city.City;
import kz.brewclub.api.city.CityRepository;
import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final CityRepository cityRepository;
    private final RefreshTokenService refreshTokenService;

    public record UpdateMeBody(String name, Gender gender, Long cityId, String locale, String avatarUrl) {
    }

    public User getUser(UUID id) {
        return userRepository.findByIdAndDeletedAtIsNull(id)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));
    }

    @Transactional
    public User updateUser(UUID id, UpdateMeBody body) {
        User user = getUser(id);
        if (body.name() != null && !body.name().isBlank()) {
            user.setName(body.name());
        }
        if (body.gender() != null) {
            user.setGender(body.gender());
        }
        if (body.cityId() != null) {
            City city = cityRepository.findById(body.cityId())
                    .filter(City::isActive)
                    .orElseThrow(() -> new ApiException(ErrorCode.CITY_NOT_FOUND));
            user.setCity(city);
        }
        if (body.locale() != null) {
            user.setLocale(AuthService.normalizeLocale(body.locale()));
        }
        if (body.avatarUrl() != null) {
            user.setAvatarUrl(body.avatarUrl().isBlank() ? null : body.avatarUrl());
        }
        return userRepository.save(user);
    }

    @Transactional
    public void softDelete(UUID id) {
        User user = getUser(id);
        user.setDeletedAt(Instant.now());
        userRepository.save(user);
        refreshTokenService.revokeAllFor(PrincipalType.USER, id);
    }
}
