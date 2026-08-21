package kz.brewclub.api.cafe;

import jakarta.validation.Valid;
import kz.brewclub.api.auth.AuthPrincipal;
import kz.brewclub.api.cafe.dto.CafeDtos;
import kz.brewclub.api.menu.MenuItemDto;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/cafes")
@RequiredArgsConstructor
public class CafeController {

    private final CafeService cafeService;

    @GetMapping
    public List<CafeDtos.CafeDto> list(@AuthenticationPrincipal AuthPrincipal principal,
                                       @RequestParam(required = false) Long cityId,
                                       @RequestParam(required = false) Double lat,
                                       @RequestParam(required = false) Double lon,
                                       @RequestParam(required = false) Boolean openNow,
                                       @RequestParam(required = false) Double minRating,
                                       @RequestParam(required = false) Boolean favorites,
                                       @RequestParam(required = false) String sort,
                                       @RequestParam(required = false) String search) {
        return cafeService.list(principal.id(), cityId, lat, lon, openNow, minRating, favorites, sort, search);
    }

    @GetMapping("/{id}")
    public CafeDtos.CafeDetailDto detail(@AuthenticationPrincipal AuthPrincipal principal,
                                         @PathVariable Long id,
                                         @RequestParam(required = false) Double lat,
                                         @RequestParam(required = false) Double lon) {
        return cafeService.detail(principal.id(), id, lat, lon);
    }

    @GetMapping("/{id}/menu")
    public List<MenuItemDto> menu(@PathVariable Long id) {
        return cafeService.menu(id);
    }

    @PutMapping("/{id}/favorite")
    public ResponseEntity<Void> addFavorite(@AuthenticationPrincipal AuthPrincipal principal, @PathVariable Long id) {
        cafeService.addFavorite(principal.id(), id);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{id}/favorite")
    public ResponseEntity<Void> removeFavorite(@AuthenticationPrincipal AuthPrincipal principal,
                                               @PathVariable Long id) {
        cafeService.removeFavorite(principal.id(), id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/{id}/reviews")
    public List<CafeDtos.ReviewDto> reviews(@PathVariable Long id) {
        return cafeService.reviews(id);
    }

    @PostMapping("/{id}/reviews")
    public CafeDtos.ReviewDto review(@AuthenticationPrincipal AuthPrincipal principal,
                                     @PathVariable Long id,
                                     @Valid @RequestBody CafeDtos.ReviewBody body) {
        return cafeService.upsertReview(principal.id(), id, body);
    }
}
