package kz.brewclub.api.subscription;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import kz.brewclub.api.auth.AuthPrincipal;
import kz.brewclub.api.payment.PaymentService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/subscriptions")
@RequiredArgsConstructor
public class SubscriptionController {

    private final SubscriptionService subscriptionService;
    private final PaymentService paymentService;

    public record CheckoutBody(@NotBlank String planId, @NotBlank String provider) {
    }

    public record CheckoutResponse(UUID paymentId, String status, String checkoutUrl) {
    }

    public record AutoRenewBody(@NotNull Boolean enabled) {
    }

    @GetMapping("/current")
    public SubscriptionService.SubscriptionDto current(@AuthenticationPrincipal AuthPrincipal principal) {
        return subscriptionService.getCurrent(principal.id());
    }

    @PostMapping("/checkout")
    public CheckoutResponse checkout(@AuthenticationPrincipal AuthPrincipal principal,
                                     @Valid @RequestBody CheckoutBody body) {
        PaymentService.CheckoutResult result =
                paymentService.checkout(principal.id(), body.planId(), body.provider());
        return new CheckoutResponse(result.paymentId(), result.status(), result.checkoutUrl());
    }

    @PostMapping("/auto-renew")
    public SubscriptionService.SubscriptionDto autoRenew(@AuthenticationPrincipal AuthPrincipal principal,
                                                         @Valid @RequestBody AutoRenewBody body) {
        return subscriptionService.setAutoRenew(principal.id(), body.enabled());
    }
}
