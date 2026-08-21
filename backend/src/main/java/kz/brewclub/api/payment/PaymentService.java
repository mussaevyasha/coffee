package kz.brewclub.api.payment;

import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.plan.Plan;
import kz.brewclub.api.plan.PlanRepository;
import kz.brewclub.api.subscription.Subscription;
import kz.brewclub.api.subscription.SubscriptionService;
import kz.brewclub.api.user.User;
import kz.brewclub.api.user.UserRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Slf4j
public class PaymentService {

    private final PaymentRepository paymentRepository;
    private final PlanRepository planRepository;
    private final UserRepository userRepository;
    private final SubscriptionService subscriptionService;
    private final Map<String, PaymentProvider> providers;

    public PaymentService(PaymentRepository paymentRepository,
                          PlanRepository planRepository,
                          UserRepository userRepository,
                          SubscriptionService subscriptionService,
                          List<PaymentProvider> providerList) {
        this.paymentRepository = paymentRepository;
        this.planRepository = planRepository;
        this.userRepository = userRepository;
        this.subscriptionService = subscriptionService;
        this.providers = providerList.stream()
                .collect(Collectors.toUnmodifiableMap(PaymentProvider::key, Function.identity()));
    }

    public record CheckoutResult(UUID paymentId, String status, String checkoutUrl) {
    }

    @Transactional
    public CheckoutResult checkout(UUID userId, String planId, String providerKey) {
        PaymentProvider provider = providers.get(providerKey);
        if (provider == null) {
            throw new ApiException(ErrorCode.VALIDATION_ERROR);
        }
        User user = userRepository.findByIdAndDeletedAtIsNull(userId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));
        Plan plan = planRepository.findByIdAndActiveTrue(planId)
                .orElseThrow(() -> new ApiException(ErrorCode.PLAN_NOT_FOUND));

        Payment payment = new Payment();
        payment.setUser(user);
        payment.setProvider(provider.key());
        payment.setAmountKzt(plan.getPriceKzt());
        payment = paymentRepository.save(payment);

        PaymentProvider.InitResult result = provider.initiate(payment, plan);
        payment.setProviderPaymentId(result.providerPaymentId());
        payment.setCheckoutUrl(result.checkoutUrl());

        if (result.status() == PaymentStatus.SUCCEEDED) {
            applySuccess(payment, user, plan);
        }
        paymentRepository.save(payment);
        return new CheckoutResult(payment.getId(), payment.getStatus().name(), payment.getCheckoutUrl());
    }

    private void applySuccess(Payment payment, User user, Plan plan) {
        payment.setStatus(PaymentStatus.SUCCEEDED);
        payment.setPaidAt(Instant.now());
        Subscription subscription = subscriptionService.activateOrExtend(user, plan);
        payment.setSubscription(subscription);
    }

    /**
     * Provider webhook (public endpoint).
     * TODO: verify the provider's signature before trusting the payload (Kaspi integration).
     */
    @Transactional
    public void handleWebhook(String providerKey, Map<String, Object> payload) {
        log.info("Payment webhook from {}: {}", providerKey, payload);
        Object providerPaymentId = payload.get("providerPaymentId");
        Object status = payload.get("status");
        if (providerPaymentId == null || status == null) {
            return; // nothing actionable; acknowledged with 200
        }
        paymentRepository.findByProviderAndProviderPaymentId(providerKey.toUpperCase(), providerPaymentId.toString())
                .ifPresent(payment -> {
                    if (payment.getStatus() == PaymentStatus.CREATED
                            && "SUCCEEDED".equalsIgnoreCase(status.toString())) {
                        applySuccess(payment, payment.getUser(),
                                planRepository.findById(planIdFor(payment)).orElseThrow());
                        paymentRepository.save(payment);
                    }
                });
    }

    private String planIdFor(Payment payment) {
        // MVP: the webhook payload doesn't carry the plan; amount uniquely identifies it in seed data.
        return planRepository.findAll().stream()
                .filter(p -> p.getPriceKzt() == payment.getAmountKzt())
                .map(Plan::getId)
                .findFirst()
                .orElseThrow(() -> new ApiException(ErrorCode.PLAN_NOT_FOUND));
    }
}
