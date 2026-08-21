package kz.brewclub.api.cafe.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import kz.brewclub.api.menu.MenuItemDto;

import java.time.Instant;
import java.time.LocalTime;
import java.util.List;

public final class CafeDtos {

    private CafeDtos() {
    }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record CafeDto(
            Long id,
            String name,
            String description,
            String address,
            double lat,
            double lon,
            String photoUrl,
            List<String> tags,
            double rating,
            int ratingCount,
            boolean isOpenNow,
            String todayHours,
            Double distanceKm,
            boolean isFavorite
    ) {
    }

    public record CafeHourDto(int dayOfWeek, LocalTime opensAt, LocalTime closesAt, boolean isClosed) {
    }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record CafeDetailDto(
            Long id,
            String name,
            String description,
            String address,
            double lat,
            double lon,
            String photoUrl,
            List<String> tags,
            double rating,
            int ratingCount,
            boolean isOpenNow,
            String todayHours,
            Double distanceKm,
            boolean isFavorite,
            List<CafeHourDto> hours,
            List<MenuItemDto> menu
    ) {
    }

    public record ReviewDto(Long id, String userName, int rating, String text, Instant createdAt) {
    }

    public record ReviewBody(@NotNull @Min(1) @Max(5) Integer rating, String text) {
    }
}
