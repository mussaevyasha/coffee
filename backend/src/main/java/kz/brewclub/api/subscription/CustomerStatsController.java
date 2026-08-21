package kz.brewclub.api.subscription;

import kz.brewclub.api.auth.AuthPrincipal;
import kz.brewclub.api.common.BusinessTime;
import kz.brewclub.api.common.LocaleUtil;
import kz.brewclub.api.redemption.RedemptionRepository;
import kz.brewclub.api.redemption.RedemptionStatus;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

/** Customer-facing GET /redemptions history and GET /stats. */
@RestController
@RequiredArgsConstructor
public class CustomerStatsController {

    private final RedemptionRepository redemptionRepository;
    private final SubscriptionService subscriptionService;

    public record HistoryItem(UUID id, String cafeName, String menuItemName, Instant confirmedAt) {
    }

    public record StatsResponse(int coffeesUsed, int coffeesLeft, long daysLeft, long cafesVisited,
                                int currentStreakDays) {
    }

    @GetMapping("/redemptions")
    @Transactional(readOnly = true) // keeps the session open for lazy cafe/menuItem access (open-in-view is off)
    public List<HistoryItem> history(@AuthenticationPrincipal AuthPrincipal principal,
                                     @RequestParam(defaultValue = "0") int page,
                                     @RequestParam(defaultValue = "20") int size) {
        return redemptionRepository.findByUserIdAndStatusOrderByConfirmedAtDesc(
                        principal.id(), RedemptionStatus.CONFIRMED,
                        PageRequest.of(Math.max(0, page), Math.min(Math.max(1, size), 100)))
                .map(r -> new HistoryItem(
                        r.getId(),
                        r.getCafe().getName(),
                        r.getMenuItem() == null ? null
                                : LocaleUtil.resolve(r.getMenuItem().getNameRu(), r.getMenuItem().getNameKk()),
                        r.getConfirmedAt()))
                .getContent();
    }

    @GetMapping("/stats")
    public StatsResponse stats(@AuthenticationPrincipal AuthPrincipal principal) {
        UUID userId = principal.id();
        var active = subscriptionService.findActive(userId);
        int coffeesUsed = active.map(s -> s.getCoffeesUsed()).orElse(0);
        int coffeesLeft = active.map(s -> Math.max(0, s.getCoffeesTotal() - s.getCoffeesUsed())).orElse(0);
        long daysLeft = active
                .map(s -> Math.max(0, java.time.temporal.ChronoUnit.DAYS.between(BusinessTime.today(), s.getPeriodEnd())))
                .orElse(0L);
        long cafesVisited = redemptionRepository.countDistinctCafes(userId, RedemptionStatus.CONFIRMED);
        return new StatsResponse(coffeesUsed, coffeesLeft, daysLeft, cafesVisited, streak(userId));
    }

    /**
     * Consecutive workdays (Mon–Fri, Asia/Almaty) with at least one confirmed redemption,
     * ending today (or the last workday before today if today has none yet).
     */
    private int streak(UUID userId) {
        Set<LocalDate> days = redemptionRepository.findByUserIdAndStatus(userId, RedemptionStatus.CONFIRMED).stream()
                .filter(r -> r.getConfirmedAt() != null)
                .map(r -> r.getConfirmedAt().atZone(BusinessTime.ZONE).toLocalDate())
                .collect(Collectors.toSet());
        LocalDate cursor = BusinessTime.today();
        while (!BusinessTime.isWorkday(cursor)) {
            cursor = cursor.minusDays(1);
        }
        if (!days.contains(cursor)) {
            // today (or last workday) has no coffee yet — streak may still be alive from the previous workday
            cursor = previousWorkday(cursor);
        }
        int streak = 0;
        while (days.contains(cursor)) {
            streak++;
            cursor = previousWorkday(cursor);
        }
        return streak;
    }

    private LocalDate previousWorkday(LocalDate date) {
        LocalDate d = date.minusDays(1);
        while (!BusinessTime.isWorkday(d)) {
            d = d.minusDays(1);
        }
        return d;
    }
}
