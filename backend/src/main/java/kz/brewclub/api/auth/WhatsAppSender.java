package kz.brewclub.api.auth;

/** Abstraction over the WhatsApp delivery channel for OTP codes. */
public interface WhatsAppSender {

    void send(String phone, String message);
}
