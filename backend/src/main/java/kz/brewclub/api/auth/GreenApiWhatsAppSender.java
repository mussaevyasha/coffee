package kz.brewclub.api.auth;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.util.Map;

/**
 * Green API (green-api.com) WhatsApp sender.
 * Activated with app.whatsapp.provider=green-api plus instance id/token properties.
 */
@Component
@ConditionalOnProperty(name = "app.whatsapp.provider", havingValue = "green-api")
@Slf4j
public class GreenApiWhatsAppSender implements WhatsAppSender {

    private final RestClient restClient;
    private final String instanceId;
    private final String token;

    public GreenApiWhatsAppSender(
            @Value("${app.whatsapp.green-api.id}") String instanceId,
            @Value("${app.whatsapp.green-api.token}") String token) {
        this.instanceId = instanceId;
        this.token = token;
        this.restClient = RestClient.builder().baseUrl("https://api.green-api.com").build();
        if (instanceId == null || instanceId.isBlank() || token == null || token.isBlank()) {
            throw new IllegalStateException(
                    "Green API sender enabled but app.whatsapp.green-api.id/token are not configured");
        }
    }

    @Override
    public void send(String phone, String message) {
        // Green API chatId format: phone digits without '+' followed by @c.us
        String chatId = phone.replace("+", "") + "@c.us";
        try {
            restClient.post()
                    .uri("/waInstance{id}/sendMessage/{token}", instanceId, token)
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(Map.of("chatId", chatId, "message", message))
                    .retrieve()
                    .toBodilessEntity();
        } catch (Exception e) {
            log.error("Green API sendMessage failed for {}", phone, e);
            throw new IllegalStateException("WhatsApp delivery failed", e);
        }
    }
}
