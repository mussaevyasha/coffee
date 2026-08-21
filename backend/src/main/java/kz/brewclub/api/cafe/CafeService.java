package kz.brewclub.api.cafe;

import kz.brewclub.api.cafe.dto.CafeDtos;
import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.BusinessTime;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.common.GeoUtil;
import kz.brewclub.api.common.LocaleUtil;
import kz.brewclub.api.menu.MenuItemDto;
import kz.brewclub.api.menu.MenuItemRepository;
import kz.brewclub.api.user.User;
import kz.brewclub.api.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalTime;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Comparator;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CafeService {

    private static final DateTimeFormatter HH_MM = DateTimeFormatter.ofPattern("HH:mm");

    private final CafeRepository cafeRepository;
    private final MenuItemRepository menuItemRepository;
    private final FavoriteRepository favoriteRepository;
    private final ReviewRepository reviewRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public List<CafeDtos.CafeDto> list(UUID userId, Long cityId, Double lat, Double lon, Boolean openNow,
                                       Double minRating, Boolean favoritesOnly, String sort, String search) {
        List<Cafe> cafes = cityId != null
                ? cafeRepository.findByCityIdAndActiveTrue(cityId)
                : cafeRepository.findByActiveTrue();
        Set<Long> favorites = favoriteIds(userId);
        ZonedDateTime now = BusinessTime.now();

        var stream = cafes.stream()
                .filter(cafe -> matchesSearch(cafe, search))
                .filter(cafe -> favoritesOnly == null || !favoritesOnly || favorites.contains(cafe.getId()))
                .filter(cafe -> minRating == null || cafe.getRatingAvg() >= minRating)
                .map(cafe -> toListDto(cafe, now, lat, lon, favorites))
                .filter(dto -> openNow == null || !openNow || dto.isOpenNow());

        Comparator<CafeDtos.CafeDto> comparator;
        if ("distance".equalsIgnoreCase(sort) && lat != null && lon != null) {
            comparator = Comparator.comparing(CafeDtos.CafeDto::distanceKm,
                    Comparator.nullsLast(Comparator.naturalOrder()));
        } else if ("rating".equalsIgnoreCase(sort)) {
            comparator = Comparator.comparingDouble(CafeDtos.CafeDto::rating).reversed();
        } else if (lat != null && lon != null) {
            comparator = Comparator.comparing(CafeDtos.CafeDto::distanceKm,
                    Comparator.nullsLast(Comparator.naturalOrder()));
        } else {
            comparator = Comparator.comparingDouble(CafeDtos.CafeDto::rating).reversed();
        }
        return stream.sorted(comparator).toList();
    }

    @Transactional(readOnly = true)
    public CafeDtos.CafeDetailDto detail(UUID userId, Long cafeId, Double lat, Double lon) {
        Cafe cafe = getActiveCafe(cafeId);
        ZonedDateTime now = BusinessTime.now();
        CafeDtos.CafeDto base = toListDto(cafe, now, lat, lon, favoriteIds(userId));
        List<CafeDtos.CafeHourDto> hours = cafe.getHours().stream()
                .sorted(Comparator.comparingInt(CafeHour::getDayOfWeek))
                .map(h -> new CafeDtos.CafeHourDto(h.getDayOfWeek(), h.getOpensAt(), h.getClosesAt(), h.isClosed()))
                .toList();
        List<MenuItemDto> menu = menuItemRepository.findByCafeIdOrderBySortOrderAscIdAsc(cafeId).stream()
                .map(MenuItemDto::from)
                .toList();
        return new CafeDtos.CafeDetailDto(base.id(), base.name(), base.description(), base.address(),
                base.lat(), base.lon(), base.photoUrl(), base.tags(), base.rating(), base.ratingCount(),
                base.isOpenNow(), base.todayHours(), base.distanceKm(), base.isFavorite(), hours, menu);
    }

    @Transactional(readOnly = true)
    public List<MenuItemDto> menu(Long cafeId) {
        getActiveCafe(cafeId);
        return menuItemRepository.findByCafeIdOrderBySortOrderAscIdAsc(cafeId).stream()
                .map(MenuItemDto::from)
                .toList();
    }

    @Transactional
    public void addFavorite(UUID userId, Long cafeId) {
        getActiveCafe(cafeId);
        Favorite.FavoriteId id = new Favorite.FavoriteId(userId, cafeId);
        if (!favoriteRepository.existsById(id)) {
            favoriteRepository.save(new Favorite(userId, cafeId));
        }
    }

    @Transactional
    public void removeFavorite(UUID userId, Long cafeId) {
        favoriteRepository.deleteById(new Favorite.FavoriteId(userId, cafeId));
    }

    @Transactional(readOnly = true)
    public List<CafeDtos.ReviewDto> reviews(Long cafeId) {
        getActiveCafe(cafeId);
        return reviewRepository.findByCafeIdOrderByCreatedAtDesc(cafeId).stream()
                .map(r -> new CafeDtos.ReviewDto(r.getId(), r.getUser().getName(), r.getRating(),
                        r.getText(), r.getCreatedAt()))
                .toList();
    }

    /** Upsert the user's own review, then recalc denormalized cafe rating. */
    @Transactional
    public CafeDtos.ReviewDto upsertReview(UUID userId, Long cafeId, CafeDtos.ReviewBody body) {
        Cafe cafe = getActiveCafe(cafeId);
        User user = userRepository.findByIdAndDeletedAtIsNull(userId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));
        Review review = reviewRepository.findByCafeIdAndUserId(cafeId, userId).orElseGet(() -> {
            Review r = new Review();
            r.setCafe(cafe);
            r.setUser(user);
            return r;
        });
        review.setRating(body.rating());
        review.setText(body.text());
        review = reviewRepository.save(review);

        List<Review> all = reviewRepository.findByCafeId(cafeId);
        cafe.setRatingCount(all.size());
        cafe.setRatingAvg(all.isEmpty() ? 0
                : Math.round(all.stream().mapToInt(Review::getRating).average().orElse(0) * 10.0) / 10.0);
        cafeRepository.save(cafe);

        return new CafeDtos.ReviewDto(review.getId(), user.getName(), review.getRating(),
                review.getText(), review.getCreatedAt());
    }

    public Cafe getActiveCafe(Long cafeId) {
        return cafeRepository.findById(cafeId)
                .filter(Cafe::isActive)
                .orElseThrow(() -> new ApiException(ErrorCode.CAFE_NOT_FOUND));
    }

    private Set<Long> favoriteIds(UUID userId) {
        if (userId == null) {
            return Set.of();
        }
        return favoriteRepository.findByIdUserId(userId).stream()
                .map(f -> f.getId().getCafeId())
                .collect(Collectors.toSet());
    }

    private CafeDtos.CafeDto toListDto(Cafe cafe, ZonedDateTime now, Double lat, Double lon, Set<Long> favorites) {
        CafeHour today = cafe.getHours().stream()
                .filter(h -> h.getDayOfWeek() == now.getDayOfWeek().getValue())
                .findFirst()
                .orElse(null);
        boolean openNow = isOpen(today, now.toLocalTime());
        String todayHours = (today == null || today.isClosed() || today.getOpensAt() == null)
                ? null
                : today.getOpensAt().format(HH_MM) + "–" + today.getClosesAt().format(HH_MM);
        Double distanceKm = (lat == null || lon == null) ? null
                : Math.round(GeoUtil.distanceKm(lat, lon, cafe.getLat(), cafe.getLon()) * 100.0) / 100.0;
        List<String> tags = cafe.getTags().stream()
                .map(t -> LocaleUtil.resolve(t.getTagRu(), t.getTagKk()))
                .filter(Objects::nonNull)
                .toList();
        return new CafeDtos.CafeDto(
                cafe.getId(),
                cafe.getName(),
                LocaleUtil.resolve(cafe.getDescriptionRu(), cafe.getDescriptionKk()),
                LocaleUtil.resolve(cafe.getAddressRu(), cafe.getAddressKk()),
                cafe.getLat(),
                cafe.getLon(),
                cafe.getPhotoUrl(),
                tags,
                cafe.getRatingAvg(),
                cafe.getRatingCount(),
                openNow,
                todayHours,
                distanceKm,
                favorites.contains(cafe.getId())
        );
    }

    private boolean isOpen(CafeHour hour, LocalTime time) {
        if (hour == null || hour.isClosed() || hour.getOpensAt() == null || hour.getClosesAt() == null) {
            return false;
        }
        return !time.isBefore(hour.getOpensAt()) && time.isBefore(hour.getClosesAt());
    }

    private boolean matchesSearch(Cafe cafe, String search) {
        if (search == null || search.isBlank()) {
            return true;
        }
        String q = search.toLowerCase();
        return contains(cafe.getName(), q)
                || contains(cafe.getDescriptionRu(), q) || contains(cafe.getDescriptionKk(), q)
                || contains(cafe.getAddressRu(), q) || contains(cafe.getAddressKk(), q);
    }

    private boolean contains(String value, String q) {
        return value != null && value.toLowerCase().contains(q);
    }
}
