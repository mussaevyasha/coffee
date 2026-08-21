package kz.brewclub.api.payment;

import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.plan.Plan;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Kaspi.kz payment provider stub.
 * Throws PAYMENT_PROVIDER_NOT_CONFIGURED unless merchant-id and api-key are set.
 *
 * TODO real integration:
 *  - create invoice via Kaspi Pay API and return its checkout URL in InitResult;
 *  - set providerPaymentId to the Kaspi invoice id;
 *  - verify webhook signature in PaymentWebhookController before trusting the callback;
 *  - handle FAILED / REFUNDED statuses.
 */
@Component
public class KaspiPaymentProvider implements PaymentProvider {

    private final String merchantId;
    private final String apiKey;

    public KaspiPaymentProvider(
            @Value("${app.payments.kaspi.merchant-id:}") String merchantId,
            @Value("${app.payments.kaspi.api-key:}") String apiKey) {
        this.merchantId = merchantId;
        this.apiKey = apiKey;
    }

    @Override
    public String key() {
        return "KASPI";
    }

    @Override
    public InitResult initiate(Payment payment, Plan plan) {
        if (merchantId == null || merchantId.isBlank() || apiKey == null || apiKey.isBlank()) {
            throw new ApiException(ErrorCode.PAYMENT_PROVIDER_NOT_CONFIGURED);
        }
        // TODO call Kaspi Pay API here; until then the provider is not usable even when configured.
        throw new ApiException(ErrorCode.PAYMENT_PROVIDER_NOT_CONFIGURED);
    }
}
