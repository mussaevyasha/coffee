package kz.brewclub.api.auth;

import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

/**
 * Dev default: just logs the message. Combined with app.otp.expose-dev-code=true
 * the OTP code is also returned in the /auth/otp/request response (devCode).
 */
@Component
@ConditionalOnProperty(name = "app.whatsapp.provider", havingValue = "logging", matchIfMissing = true)
@Slf4j
public class LoggingWhatsAppSender implements WhatsAppSender {

    @Override
    public void send(String phone, String message) {
        log.info("[whatsapp:dev] to={} message={}", phone, message);
    }
}
