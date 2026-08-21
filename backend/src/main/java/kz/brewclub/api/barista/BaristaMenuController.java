package kz.brewclub.api.barista;

import jakarta.validation.Valid;
import kz.brewclub.api.auth.AuthPrincipal;
import kz.brewclub.api.barista.dto.BaristaDtos;
import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.menu.MenuItem;
import kz.brewclub.api.menu.MenuItemDto;
import kz.brewclub.api.menu.MenuItemRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/** Cafe menu management. MVP: allowed for both BARISTA and OWNER roles. */
@RestController
@RequestMapping("/barista/menu")
@RequiredArgsConstructor
public class BaristaMenuController {

    private final BaristaRepository baristaRepository;
    private final MenuItemRepository menuItemRepository;

    @GetMapping
    public List<MenuItemDto> list(@AuthenticationPrincipal AuthPrincipal principal) {
        Barista barista = current(principal);
        return menuItemRepository.findByCafeIdOrderBySortOrderAscIdAsc(barista.getCafe().getId()).stream()
                .map(MenuItemDto::from)
                .toList();
    }

    @PostMapping
    public MenuItemDto create(@AuthenticationPrincipal AuthPrincipal principal,
                              @Valid @RequestBody BaristaDtos.MenuItemBody body) {
        Barista barista = current(principal);
        MenuItem item = new MenuItem();
        item.setCafe(barista.getCafe());
        item.setNameRu(body.nameRu());
        item.setNameKk(body.nameKk());
        item.setCategory(body.category());
        item.setVolumeMl(body.volumeMl());
        item.setExtraCharge(body.extraCharge() == null ? 0 : body.extraCharge());
        item.setSortOrder(body.sortOrder() == null ? 0 : body.sortOrder());
        return MenuItemDto.from(menuItemRepository.save(item));
    }

    @PatchMapping("/{id}")
    public MenuItemDto update(@AuthenticationPrincipal AuthPrincipal principal,
                              @PathVariable Long id,
                              @RequestBody BaristaDtos.MenuItemPatchBody body) {
        MenuItem item = ownItem(principal, id);
        if (body.nameRu() != null && !body.nameRu().isBlank()) {
            item.setNameRu(body.nameRu());
        }
        if (body.nameKk() != null && !body.nameKk().isBlank()) {
            item.setNameKk(body.nameKk());
        }
        if (body.category() != null) {
            item.setCategory(body.category());
        }
        if (body.volumeMl() != null) {
            item.setVolumeMl(body.volumeMl());
        }
        if (body.extraCharge() != null) {
            item.setExtraCharge(body.extraCharge());
        }
        if (body.sortOrder() != null) {
            item.setSortOrder(body.sortOrder());
        }
        if (body.isAvailable() != null) {
            item.setAvailable(body.isAvailable());
        }
        return MenuItemDto.from(menuItemRepository.save(item));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@AuthenticationPrincipal AuthPrincipal principal, @PathVariable Long id) {
        menuItemRepository.delete(ownItem(principal, id));
        return ResponseEntity.noContent().build();
    }

    private MenuItem ownItem(AuthPrincipal principal, Long id) {
        Barista barista = current(principal);
        MenuItem item = menuItemRepository.findById(id)
                .orElseThrow(() -> new ApiException(ErrorCode.MENU_ITEM_NOT_FOUND));
        if (!item.getCafe().getId().equals(barista.getCafe().getId())) {
            throw new ApiException(ErrorCode.MENU_ITEM_NOT_FOUND);
        }
        return item;
    }

    private Barista current(AuthPrincipal principal) {
        return baristaRepository.findByIdAndActiveTrue(principal.id())
                .orElseThrow(() -> new ApiException(ErrorCode.UNAUTHORIZED));
    }
}
