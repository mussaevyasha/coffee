package kz.brewclub.api.redemption;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import kz.brewclub.api.auth.JwtService;
import kz.brewclub.api.barista.Barista;
import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.BusinessTime;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.common.LocaleUtil;
import kz.brewclub.api.menu.MenuItem;
import kz.brewclub.api.menu.MenuItemDto;
import kz.brewclub.api.menu.MenuItemRepository;
import kz.brewclub.api.subscription.Subscription;
import kz.brewclub.api.subscription.SubscriptionRepository;
import kz.brewclub.api.subscription.SubscriptionService;
import kz.brewclub.api.subscription.SubscriptionStatus;
import kz.brewclub.api.user.User;
import kz.brewclub.api.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/**
 * SPEC 1.2 business rules, all in Asia/Almaty:
 * 1) QR token valid, not expired, jti never used (unique constraint on redemptions.qr_jti);
 * 2) ACTIVE subscription, period_end >= today, coffees_used < coffees_total;
 * 3) workdays only (Mon–Fri; holiday calendar TODO);
 * 4) max 2 CONFIRMED redemptions per day;
 * 5) scan -> PENDING (burns the jti); confirm -> CONFIRMED + coffees_used++ (only here,
 *    under a pessimistic lock); cancel / 2-min timeout -> CANCELLED/EXPIRED, jti stays burned.
 */
@Service
@RequiredArgsConstructor
public class RedemptionService {

    public static final Duration PENDING_TTL = Duration.ofMinutes(2);

    private final JwtService jwtService;
    private final RedemptionRepository redemptionRepository;
    private final SubscriptionRepository subscriptionRepository;
    private final SubscriptionService subscriptionService;
    private final MenuItemRepository menuItemRepository;
    private final UserRepository userRepository;

    public record CustomerInfo(String name, String avatarUrl) {
    }

    public record Allowance(int coffeesLeft, long todayUsed, int todayLimit) {
    }

    public record ScanResult(UUID redemptionId, CustomerInfo customer, Allowance allowance,
                             List<MenuItemDto> menu) {
    }

    public record ConfirmResult(String status, String customerName, String menuItemName) {
    }

    @Transactional
    public ScanResult scan(Barista barista, String qrToken) {
        Claims claims;
        try {
            claims = jwtService.parseQrToken(qrToken);
        } catch (JwtException | IllegalArgumentException e) {
            throw new ApiException(ErrorCode.QR_EXPIRED);
        }
        if (!JwtService.TYP_QR.equals(claims.get("typ", String.class))) {
            throw new ApiException(ErrorCode.QR_EXPIRED);
        }
        String jti = claims.getId();
        if (jti == null || redemptionRepository.existsByQrJti(jti)) {
            throw new ApiException(ErrorCode.QR_ALREADY_USED);
        }

        User user = userRepository.findByIdAndDeletedAtIsNull(UUID.fromString(claims.getSubject()))
                .orElseThrow(() -> new ApiException(ErrorCode.NO_SUBSCRIPTION));

        Subscription sub = subscriptionRepository
                .findFirstByUserIdAndStatusOrderByCreatedAtDesc(user.getId(), SubscriptionStatus.ACTIVE)
                .orElseThrow(() -> new ApiException(ErrorCode.NO_SUBSCRIPTION));

        LocalDate today = BusinessTime.today();
        if (sub.getPeriodEnd().isBefore(today)) {
            sub.setStatus(SubscriptionStatus.EXPIRED);
            subscriptionRepository.save(sub);
            throw new ApiException(ErrorCode.SUBSCRIPTION_EXPIRED);
        }
        if (!BusinessTime.isWorkday(today)) {
            throw new ApiException(ErrorCode.NOT_A_WORKDAY);
        }
        if (sub.getCoffeesUsed() >= sub.getCoffeesTotal()) {
            throw new ApiException(ErrorCode.NO_COFFEES_LEFT);
        }
        long todayUsed = subscriptionService.confirmedToday(user.getId());
        if (todayUsed >= SubscriptionService.DAILY_LIMIT) {
            throw new ApiException(ErrorCode.DAILY_LIMIT_REACHED);
        }

        Redemption redemption = new Redemption();
        redemption.setSubscription(sub);
        redemption.setUser(user);
        redemption.setCafe(barista.getCafe());
        redemption.setBarista(barista);
        redemption.setQrJti(jti);
        try {
            // unique constraint on qr_jti guards against a concurrent scan of the same code
            redemption = redemptionRepository.saveAndFlush(redemption);
        } catch (DataIntegrityViolationException e) {
            throw new ApiException(ErrorCode.QR_ALREADY_USED);
        }

        List<MenuItemDto> menu = menuItemRepository
                .findByCafeIdAndAvailableTrueOrderBySortOrderAscIdAsc(barista.getCafe().getId()).stream()
                .map(MenuItemDto::from)
                .toList();

        return new ScanResult(
                redemption.getId(),
                new CustomerInfo(user.getName(), user.getAvatarUrl()),
                new Allowance(sub.getCoffeesTotal() - sub.getCoffeesUsed(), todayUsed,
                        SubscriptionService.DAILY_LIMIT),
                menu);
    }

    @Transactional
    public ConfirmResult confirm(Barista barista, UUID redemptionId, Long menuItemId) {
        Redemption redemption = getForCafe(barista, redemptionId);
        expireIfStale(redemption);
        if (redemption.getStatus() != RedemptionStatus.PENDING) {
            throw new ApiException(redemption.getStatus() == RedemptionStatus.EXPIRED
                    ? ErrorCode.REDEMPTION_EXPIRED : ErrorCode.REDEMPTION_NOT_PENDING);
        }

        MenuItem menuItem = menuItemRepository.findById(menuItemId)
                .orElseThrow(() -> new ApiException(ErrorCode.MENU_ITEM_NOT_FOUND));
        if (!menuItem.getCafe().getId().equals(barista.getCafe().getId()) || !menuItem.isAvailable()) {
            throw new ApiException(ErrorCode.MENU_ITEM_NOT_AVAILABLE);
        }

        // Pessimistic lock: coffees_used is incremented ONLY here, race-free.
        Subscription sub = subscriptionRepository.findByIdForUpdate(redemption.getSubscription().getId())
                .orElseThrow(() -> new ApiException(ErrorCode.NO_SUBSCRIPTION));
        if (sub.getStatus() != SubscriptionStatus.ACTIVE || sub.getPeriodEnd().isBefore(BusinessTime.today())) {
            throw new ApiException(ErrorCode.SUBSCRIPTION_EXPIRED);
        }
        if (sub.getCoffeesUsed() >= sub.getCoffeesTotal()) {
            throw new ApiException(ErrorCode.NO_COFFEES_LEFT);
        }
        if (subscriptionService.confirmedToday(redemption.getUser().getId()) >= SubscriptionService.DAILY_LIMIT) {
            throw new ApiException(ErrorCode.DAILY_LIMIT_REACHED);
        }

        sub.setCoffeesUsed(sub.getCoffeesUsed() + 1);
        subscriptionRepository.save(sub);

        redemption.setStatus(RedemptionStatus.CONFIRMED);
        redemption.setConfirmedAt(Instant.now());
        redemption.setMenuItem(menuItem);
        redemption.setBarista(barista);
        redemptionRepository.save(redemption);

        return new ConfirmResult("CONFIRMED", redemption.getUser().getName(),
                LocaleUtil.resolve(menuItem.getNameRu(), menuItem.getNameKk()));
    }

    @Transactional
    public void cancel(Barista barista, UUID redemptionId) {
        Redemption redemption = getForCafe(barista, redemptionId);
        expireIfStale(redemption);
        if (redemption.getStatus() != RedemptionStatus.PENDING
                && redemption.getStatus() != RedemptionStatus.EXPIRED) {
            throw new ApiException(ErrorCode.REDEMPTION_NOT_PENDING);
        }
        if (redemption.getStatus() == RedemptionStatus.PENDING) {
            redemption.setStatus(RedemptionStatus.CANCELLED);
            redemptionRepository.save(redemption);
        }
        // jti stays burned in both cases — customer simply refreshes the QR
    }

    private Redemption getForCafe(Barista barista, UUID redemptionId) {
        Redemption redemption = redemptionRepository.findById(redemptionId)
                .orElseThrow(() -> new ApiException(ErrorCode.REDEMPTION_NOT_FOUND));
        if (!redemption.getCafe().getId().equals(barista.getCafe().getId())) {
            throw new ApiException(ErrorCode.REDEMPTION_NOT_FOUND);
        }
        return redemption;
    }

    /** PENDING redemptions expire lazily 2 minutes after scan. */
    private void expireIfStale(Redemption redemption) {
        if (redemption.getStatus() == RedemptionStatus.PENDING
                && redemption.getCreatedAt().plus(PENDING_TTL).isBefore(Instant.now())) {
            redemption.setStatus(RedemptionStatus.EXPIRED);
            redemptionRepository.save(redemption);
        }
    }
}
