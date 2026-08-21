package kz.brewclub.api.city;

import kz.brewclub.api.common.LocaleUtil;

public record CityDto(
        Long id,
        String name,
        String nameRu,
        String nameKk,
        double lat,
        double lon
) {
    public static CityDto from(City city) {
        if (city == null) {
            return null;
        }
        return new CityDto(
                city.getId(),
                LocaleUtil.resolve(city.getNameRu(), city.getNameKk()),
                city.getNameRu(),
                city.getNameKk(),
                city.getLat(),
                city.getLon()
        );
    }
}
