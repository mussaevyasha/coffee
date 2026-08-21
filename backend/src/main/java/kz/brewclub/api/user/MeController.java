package kz.brewclub.api.user;

import kz.brewclub.api.auth.AuthPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/me")
@RequiredArgsConstructor
public class MeController {

    private final UserService userService;

    @GetMapping
    public UserDto me(@AuthenticationPrincipal AuthPrincipal principal) {
        return UserDto.from(userService.getUser(principal.id()));
    }

    @PatchMapping
    public UserDto update(@AuthenticationPrincipal AuthPrincipal principal,
                          @RequestBody UserService.UpdateMeBody body) {
        return UserDto.from(userService.updateUser(principal.id(), body));
    }

    @DeleteMapping
    public ResponseEntity<Void> delete(@AuthenticationPrincipal AuthPrincipal principal) {
        userService.softDelete(principal.id());
        return ResponseEntity.noContent().build();
    }
}
