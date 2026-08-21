package kz.brewclub.api.payment;

import kz.brewclub.api.plan.Plan;
import org.springframework.stereotype.Component;

import java.util.UUID;

/** Dev provider: every checkout immediately succeeds and activates/extends the subscription. */
@Component
public class MockPaymentProvider implements PaymentProvider {

    @Override
    public String key() {
        return "MOCK";
    }

    @Override
    public InitResult initiate(Payment payment, Plan plan) {
        return new InitResult(PaymentStatus.SUCCEEDED, null, "mock-" + UUID.randomUUID());
    }
}
