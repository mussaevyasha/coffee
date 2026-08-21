package kz.brewclub.api.payment;

import kz.brewclub.api.plan.Plan;

/** Payment gateway abstraction. Implementations: MOCK (dev) and KASPI (stub). */
public interface PaymentProvider {

    /** Provider key as stored in payments.provider: MOCK | KASPI. */
    String key();

    /**
     * Starts a checkout for the given payment.
     * May complete synchronously (MOCK) or return a checkout URL to redirect the user to.
     */
    InitResult initiate(Payment payment, Plan plan);

    record InitResult(PaymentStatus status, String checkoutUrl, String providerPaymentId) {
    }
}
