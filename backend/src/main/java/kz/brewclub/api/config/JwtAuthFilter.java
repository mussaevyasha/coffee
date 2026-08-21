package kz.brewclub.api.config;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kz.brewclub.api.auth.AuthPrincipal;
import kz.brewclub.api.auth.JwtService;
import kz.brewclub.api.auth.PrincipalType;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;
import java.util.UUID;

@Component
@RequiredArgsConstructor
public class JwtAuthFilter extends OncePerRequestFilter {

    private final JwtService jwtService;

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            String token = header.substring(7);
            try {
                Claims claims = jwtService.parseAuthToken(token);
                if (JwtService.TYP_ACCESS.equals(claims.get("typ", String.class))) {
                    UUID id = UUID.fromString(claims.getSubject());
                    PrincipalType type = PrincipalType.valueOf(claims.get("ptype", String.class));
                    String role = claims.get("role", String.class);
                    AuthPrincipal principal = new AuthPrincipal(id, type, role);
                    UsernamePasswordAuthenticationToken auth = new UsernamePasswordAuthenticationToken(
                            principal, null, List.of(new SimpleGrantedAuthority("ROLE_" + role)));
                    SecurityContextHolder.getContext().setAuthentication(auth);
                }
            } catch (JwtException | IllegalArgumentException e) {
                // invalid token -> proceed unauthenticated; entry point returns 401 for protected endpoints
            }
        }
        chain.doFilter(request, response);
    }
}
