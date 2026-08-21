package kz.brewclub.api.barista;

import jakarta.validation.Valid;
import kz.brewclub.api.auth.AuthPrincipal;
import kz.brewclub.api.auth.AuthService;
import kz.brewclub.api.barista.dto.BaristaDtos;
import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.BusinessTime;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.common.LocaleUtil;
import kz.brewclub.api.redemption.RedemptionRepository;
import kz.brewclub.api.redemption.RedemptionService;
import kz.brewclub.api.redemption.RedemptionStatus;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/barista")
@RequiredArgsConstructor
public class BaristaController {

    private final BaristaRepository baristaRepository;
    private final RedemptionService redemptionService;
    private final RedemptionRepository redemptionRepository;

    @GetMapping("/me")
    public BaristaDtos.BaristaDto me(@AuthenticationPrincipal AuthPrincipal principal) {
        return BaristaDtos.BaristaDto.from(current(principal));
    }

    @PatchMapping("/me")
    public BaristaDtos.BaristaDto updateMe(@AuthenticationPrincipal AuthPrincipal principal,
                                           @RequestBody BaristaDtos.UpdateMeBody body) {
        Barista barista = current(principal);
        if (body.name() != null && !body.name().isBlank()) {
            barista.setName(body.name());
        }
        if (body.locale() != null) {
            barista.setLocale(AuthService.normalizeLocale(body.locale()));
        }
        return BaristaDtos.BaristaDto.from(baristaRepository.save(barista));
    }

    @PostMapping("/scan")
    public RedemptionService.ScanResult scan(@AuthenticationPrincipal AuthPrincipal principal,
                                             @Valid @RequestBody BaristaDtos.ScanBody body) {
        return redemptionService.scan(current(principal), body.qrToken());
    }

    @PostMapping("/redemptions/{id}/confirm")
    public RedemptionService.ConfirmResult confirm(@AuthenticationPrincipal AuthPrincipal principal,
                                                   @PathVariable UUID id,
                                                   @Valid @RequestBody BaristaDtos.ConfirmBody body) {
        return redemptionService.confirm(current(principal), id, body.menuItemId());
    }

    @PostMapping("/redemptions/{id}/cancel")
    public ResponseEntity<Map<String, String>> cancel(@AuthenticationPrincipal AuthPrincipal principal,
                                                      @PathVariable UUID id) {
        redemptionService.cancel(current(principal), id);
        return ResponseEntity.ok(Map.of("status", "CANCELLED"));
    }

    @GetMapping("/redemptions/today")
    @org.springframework.transaction.annotation.Transactional(readOnly = true) // lazy user/menuItem access (open-in-view is off)
    public BaristaDtos.TodayResponse today(@AuthenticationPrincipal AuthPrincipal principal) {
        Barista barista = current(principal);
        LocalDate today = BusinessTime.today();
        List<BaristaDtos.TodayItem> items = redemptionRepository
                .findByCafeIdAndCreatedAtGreaterThanEqualAndCreatedAtLessThanOrderByCreatedAtDesc(
                        barista.getCafe().getId(), BusinessTime.startOfDay(today), BusinessTime.endOfDay(today))
                .stream()
                .map(r -> new BaristaDtos.TodayItem(
                        r.getId(),
                        r.getUser().getName(),
                        r.getMenuItem() == null ? null
                                : LocaleUtil.resolve(r.getMenuItem().getNameRu(), r.getMenuItem().getNameKk()),
                        r.getStatus().name(),
                        r.getConfirmedAt()))
                .toList();
        long totalToday = items.stream()
                .filter(i -> RedemptionStatus.CONFIRMED.name().equals(i.status()))
                .count();
        return new BaristaDtos.TodayResponse(items, totalToday);
    }

    private Barista current(AuthPrincipal principal) {
        return baristaRepository.findByIdAndActiveTrue(principal.id())
                .orElseThrow(() -> new ApiException(ErrorCode.UNAUTHORIZED));
    }
}
