package kz.brewclub.api.auth;

import kz.brewclub.api.common.ApiException;
import kz.brewclub.api.common.ErrorCode;
import kz.brewclub.api.config.OtpProperties;
import lombok.RequiredArgsConstructor;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.regex.Pattern;

@Service
@RequiredArgsConstructor
public class OtpService {

    /** Kazakhstan E.164: +7 followed by 10 digits. */
    private static final Pattern PHONE = Pattern.compile("^\\+7\\d{10}$");

    private final OtpRequestRepository otpRequestRepository;
    private final WhatsAppSender whatsAppSender;
    private final OtpProperties props;
    private final MessageSource messageSource;
    private final SecureRandom random = new SecureRandom();

    // TODO: global per-phone/IP rate limiting is out of scope for MVP (resend cooldown is enforced).

    public record OtpIssue(long ttlSeconds, long resendAfterSeconds, String devCode) {
    }

    @Transactional
    public OtpIssue request(String phone) {
        validatePhone(phone);
        Instant now = Instant.now();
        otpRequestRepository.findFirstByPhoneOrderByCreatedAtDesc(phone).ifPresent(last -> {
            if (last.getCreatedAt().plus(props.resendCooldownSeconds(), ChronoUnit.SECONDS).isAfter(now)) {
                throw new ApiException(ErrorCode.OTP_RESEND_COOLDOWN);
            }
        });
        String code = String.format("%04d", random.nextInt(10_000));
        OtpRequest otp = new OtpRequest();
        otp.setPhone(phone);
        otp.setCodeHash(RefreshTokenService.sha256(code));
        otp.setExpiresAt(now.plus(props.ttlSeconds(), ChronoUnit.SECONDS));
        otpRequestRepository.save(otp);

        String message = messageSource.getMessage("otp.message", new Object[]{code},
                "brewclub code: " + code, LocaleContextHolder.getLocale());
        whatsAppSender.send(phone, message);

        return new OtpIssue(props.ttlSeconds(), props.resendCooldownSeconds(),
                props.exposeDevCode() ? code : null);
    }

    @Transactional
    public void verify(String phone, String code) {
        validatePhone(phone);
        OtpRequest otp = otpRequestRepository.findFirstByPhoneOrderByCreatedAtDesc(phone)
                .orElseThrow(() -> new ApiException(ErrorCode.OTP_INVALID));
        if (otp.isVerified()) {
            throw new ApiException(ErrorCode.OTP_INVALID);
        }
        if (otp.getExpiresAt().isBefore(Instant.now())) {
            throw new ApiException(ErrorCode.OTP_EXPIRED);
        }
        if (otp.getAttempts() >= props.maxAttempts()) {
            throw new ApiException(ErrorCode.OTP_TOO_MANY_ATTEMPTS);
        }
        if (code == null || !RefreshTokenService.sha256(code).equals(otp.getCodeHash())) {
            otp.setAttempts(otp.getAttempts() + 1);
            otpRequestRepository.save(otp);
            throw new ApiException(ErrorCode.OTP_INVALID);
        }
        otp.setVerified(true);
        otpRequestRepository.save(otp);
    }

    private void validatePhone(String phone) {
        if (phone == null || !PHONE.matcher(phone).matches()) {
            throw new ApiException(ErrorCode.VALIDATION_ERROR);
        }
    }
}
