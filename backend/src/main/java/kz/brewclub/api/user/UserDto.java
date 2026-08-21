package kz.brewclub.api.user;

import kz.brewclub.api.city.CityDto;

public record UserDto(
        String id,
        String phone,
        String name,
        String gender,
        CityDto city,
        String locale,
        String avatarUrl
) {
    public static UserDto from(User user) {
        return new UserDto(
                user.getId().toString(),
                user.getPhone(),
                user.getName(),
                user.getGender() == null ? null : user.getGender().name(),
                CityDto.from(user.getCity()),
                user.getLocale(),
                user.getAvatarUrl()
        );
    }
}
