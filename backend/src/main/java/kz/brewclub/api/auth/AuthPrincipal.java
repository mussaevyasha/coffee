package kz.brewclub.api.auth;

import java.util.UUID;

/**
 * Authenticated principal stored in the SecurityContext.
 * Role is CUSTOMER for users, BARISTA or OWNER for baristas.
 */
public record AuthPrincipal(UUID id, PrincipalType type, String role) {
}
