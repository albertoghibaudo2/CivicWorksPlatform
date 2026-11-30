package com.civicworks.controller;

import com.civicworks.dto.AuthResponse;
import com.civicworks.dto.RegisterRequest;
import com.civicworks.model.mysql.User;
import com.civicworks.exception.OwnershipDeniedException;
import com.civicworks.security.CivicUserPrincipal;
import com.civicworks.service.AuthService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;
import java.util.List;

@RestController
@RequestMapping("/api/auth")
@SecurityRequirements(value = {})
public class AuthController {
    @Autowired
    private AuthService authService;

    @PostMapping("/register")
    public AuthResponse register(@Valid @RequestBody RegisterRequest regReq) {
        return authService.register(regReq.toEntity());
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest req) {
        return authService.login(req.email, req.password);
    }

    @PostMapping("/verify-email")
    public String verifyEmail(@RequestParam String token) {
        return authService.verifyEmail(token);
    }

    @PostMapping("/{id}/force-verify")
    public String forceVerify(@PathVariable Long id) {
        return authService.forceVerifyUser(id);
    }

    @PostMapping("/forgot-password")
    public String forgotPassword(@RequestParam String email) {
        return authService.forgotPassword(email);
    }

    @PostMapping("/reset-password")
    public String resetPassword(@RequestParam String token, @RequestBody String newPassword) {
        return authService.resetPassword(token, newPassword);
    }

    @PostMapping("/password/change")
    public String changePassword(@AuthenticationPrincipal CivicUserPrincipal principal,
            @Valid @RequestBody ChangePasswordRequest req) {
        authService.changePassword(principal.getId(), req.oldPassword, req.newPassword);
        return "Contraseña cambiada exitosamente";
    }

    @GetMapping("/security-question")
    public String getSecurityQuestion(@RequestParam String email) {
        return authService.getSecurityQuestion(email);
    }

    @PostMapping("/password/recover-question")
    public String recoverPasswordWithQuestion(@Valid @RequestBody RecoverQuestionRequest req) {
        return authService.recoverPasswordWithQuestion(req.email, req.answer, req.newPassword);
    }

    @PostMapping("/{id}/team")
    public String addMember(@AuthenticationPrincipal CivicUserPrincipal principal, @PathVariable Long id,
            @RequestParam String email) {
        if (!principal.getId().equals(id)) {
            throw new OwnershipDeniedException("No puedes administrar el equipo de otro usuario.");
        }
        authService.addTeamMember(id, email);
        return "Miembro agregado";
    }

    @GetMapping("/search")
    public List<User> searchUsers(@RequestParam String query) {
        return authService.searchUsers(query);
    }

    @GetMapping("/{id}/team-details")
    public List<User> getTeamMembers(@AuthenticationPrincipal CivicUserPrincipal principal, @PathVariable Long id) {
        if (!principal.getId().equals(id)) {
            throw new OwnershipDeniedException("No puedes ver el equipo de otro usuario.");
        }
        return authService.getTeamMembers(id);
    }

    public static class LoginRequest {
        @NotBlank(message = "El email es obligatorio")
        @Email(message = "Formato de email inválido")
        public String email;

        @NotBlank(message = "La contraseña es obligatoria")
        public String password;
    }

    public static class ChangePasswordRequest {
        @NotBlank(message = "La contraseña actual es obligatoria")
        public String oldPassword;

        @NotBlank(message = "La nueva contraseña es obligatoria")
        public String newPassword;
    }

    public static class RecoverQuestionRequest {
        @NotBlank(message = "El email es obligatorio")
        @Email(message = "Formato de email inválido")
        public String email;

        @NotBlank(message = "La respuesta es obligatoria")
        public String answer;

        @NotBlank(message = "La nueva contraseña es obligatoria")
        public String newPassword;
    }
}
