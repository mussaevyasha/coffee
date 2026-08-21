package kz.brewclub.api.menu;

import kz.brewclub.api.common.LocaleUtil;

public record MenuItemDto(
        Long id,
        String name,
        String nameRu,
        String nameKk,
        String category,
        Integer volumeMl,
        int extraCharge,
        boolean isAvailable
) {
    public static MenuItemDto from(MenuItem item) {
        return new MenuItemDto(
                item.getId(),
                LocaleUtil.resolve(item.getNameRu(), item.getNameKk()),
                item.getNameRu(),
                item.getNameKk(),
                item.getCategory().name(),
                item.getVolumeMl(),
                item.getExtraCharge(),
                item.isAvailable()
        );
    }
}
