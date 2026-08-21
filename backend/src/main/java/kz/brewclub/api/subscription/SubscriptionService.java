package kz.brewclub.api.subscription;

import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.BusinessTime;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.plan.Plan;
import kz.brewclub.api.plan.PlanDto;
import kz.brewclub.api.redemption.RedemptionRepository;
import kz.brewclub.api.redemption.RedemptionStatus;
import kz.brewclub.api.user.User;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class SubscriptionService {

    public static final int DAILY_LIMIT = 2;
    public static final int PERIOD_DAYS = 30;

    private final SubscriptionRepository subscriptionRepository;
    private final RedemptionRepository redemptionRepository;

    public record SubscriptionDto(
            UUID id,
            PlanDto plan,
            String status,
            LocalDate periodStart,
            LocalDate periodEnd,
            int coffeesTotal,
            int coffeesUsed,
            int coffeesLeft,
            long todayUsed,
            int todayLimit,
            boolean autoRenew,
            long daysLeft,
            boolean workdayToday
    ) {
    }

    /**
     * Returns the user's ACTIVE subscription, lazily expiring it when the period has ended.
     */
    @Transactional
    public Optional<Subscription> findActive(UUID userId) {
        Optional<Subscription> active =
                subscriptionRepository.findFirstByUserIdAndStatusOrderByCreatedAtDesc(userId, SubscriptionStatus.ACTIVE);
        if (active.isPresent() && active.get().getPeriodEnd().isBefore(BusinessTime.today())) {
            Subscription expired = active.get();
            expired.setStatus(SubscriptionStatus.EXPIRED);
            subscriptionRepository.save(expired);
            return Optional.empty();
        }
        return active;
    }

    @Transactional
    public SubscriptionDto getCurrent(UUID userId) {
        Subscription sub = findActive(userId).orElseThrow(() -> new ApiException(ErrorCode.NO_SUBSCRIPTION));
        return toDto(sub, userId);
    }

    @Transactional
    public SubscriptionDto setAutoRenew(UUID userId, boolean enabled) {
        Subscription sub = findActive(userId).orElseThrow(() -> new ApiException(ErrorCode.NO_SUBSCRIPTION));
        sub.setAutoRenew(enabled);
        subscriptionRepository.save(sub);
        return toDto(sub, userId);
    }

    /**
     * MVP renewal semantics (documented in SPEC 1.4): if an ACTIVE subscription exists,
     * extend its period_end by 30 days and add the plan's coffees; otherwise create a new
     * ACTIVE subscription for today..today+30d.
     */
    @Transactional
    public Subscription activateOrExtend(User user, Plan plan) {
        Optional<Subscription> active = findActive(user.getId());
        if (active.isPresent()) {
            Subscription sub = active.get();
            sub.setPeriodEnd(sub.getPeriodEnd().plusDays(PERIOD_DAYS));
            sub.setCoffeesTotal(sub.getCoffeesTotal() + plan.getCoffeesPerMonth());
            return subscriptionRepository.save(sub);
        }
        LocalDate today = BusinessTime.today();
        Subscription sub = new Subscription();
        sub.setUser(user);
        sub.setPlan(plan);
        sub.setStatus(SubscriptionStatus.ACTIVE);
        sub.setPeriodStart(today);
        sub.setPeriodEnd(today.plusDays(PERIOD_DAYS));
        sub.setCoffeesTotal(plan.getCoffeesPerMonth());
        sub.setCoffeesUsed(0);
        sub.setAutoRenew(true);
        return subscriptionRepository.save(sub);
    }

    public long confirmedToday(UUID userId) {
        LocalDate today = BusinessTime.today();
        return redemptionRepository.countByUserIdAndStatusAndConfirmedAtGreaterThanEqualAndConfirmedAtLessThan(
                userId, RedemptionStatus.CONFIRMED, BusinessTime.startOfDay(today), BusinessTime.endOfDay(today));
    }

    public SubscriptionDto toDto(Subscription sub, UUID userId) {
        LocalDate today = BusinessTime.today();
        long daysLeft = Math.max(0, ChronoUnit.DAYS.between(today, sub.getPeriodEnd()));
        return new SubscriptionDto(
                sub.getId(),
                PlanDto.from(sub.getPlan()),
                sub.getStatus().name(),
                sub.getPeriodStart(),
                sub.getPeriodEnd(),
                sub.getCoffeesTotal(),
                sub.getCoffeesUsed(),
                Math.max(0, sub.getCoffeesTotal() - sub.getCoffeesUsed()),
                confirmedToday(userId),
                DAILY_LIMIT,
                sub.isAutoRenew(),
                daysLeft,
                BusinessTime.isWorkday(today)
        );
    }
}
