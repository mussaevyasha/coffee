package kz.brewclub.api.payment;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/payments")
@RequiredArgsConstructor
public class PaymentWebhookController {

    private final PaymentService paymentService;

    /** Public endpoint. TODO: verify provider signature (see PaymentService.handleWebhook). */
    @PostMapping("/webhook/{provider}")
    public ResponseEntity<Void> webhook(@PathVariable String provider,
                                        @RequestBody(required = false) Map<String, Object> payload) {
        paymentService.handleWebhook(provider, payload == null ? Map.of() : payload);
        return ResponseEntity.ok().build();
    }
}
