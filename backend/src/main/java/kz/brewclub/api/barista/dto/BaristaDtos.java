package kz.brewclub.api.barista.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import kz.brewclub.api.barista.Barista;
import kz.brewclub.api.common.LocaleUtil;
import kz.brewclub.api.menu.MenuCategory;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class BaristaDtos {

    private BaristaDtos() {
    }

    public record CafeShortDto(Long id, String name, String address) {
    }

    public record BaristaDto(UUID id, String name, String role, String locale, CafeShortDto cafe) {
        public static BaristaDto from(Barista barista) {
            return new BaristaDto(
                    barista.getId(),
                    barista.getName(),
                    barista.getRole().name(),
                    barista.getLocale(),
                    new CafeShortDto(
                            barista.getCafe().getId(),
                            barista.getCafe().getName(),
                            LocaleUtil.resolve(barista.getCafe().getAddressRu(), barista.getCafe().getAddressKk())));
        }
    }

    public record LoginBody(@NotBlank String phone, @NotBlank String password) {
    }

    public record BaristaAuthResponse(String accessToken, String refreshToken, BaristaDto barista) {
    }

    public record RefreshBody(@NotBlank String refreshToken) {
    }

    public record LogoutBody(@NotBlank String refreshToken) {
    }

    public record UpdateMeBody(String name, String locale) {
    }

    public record ScanBody(@NotBlank String qrToken) {
    }

    public record ConfirmBody(@NotNull Long menuItemId) {
    }

    public record TodayItem(UUID id, String customerName, String menuItemName, String status, Instant confirmedAt) {
    }

    public record TodayResponse(List<TodayItem> items, long totalToday) {
    }

    public record MenuItemBody(
            @NotBlank String nameRu,
            @NotBlank String nameKk,
            @NotNull MenuCategory category,
            Integer volumeMl,
            Integer extraCharge,
            Integer sortOrder
    ) {
    }

    public record MenuItemPatchBody(
            String nameRu,
            String nameKk,
            MenuCategory category,
            Integer volumeMl,
            Integer extraCharge,
            Integer sortOrder,
            Boolean isAvailable
    ) {
    }
}
