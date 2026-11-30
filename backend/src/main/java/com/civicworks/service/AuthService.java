package com.civicworks.service;

import com.civicworks.dto.AuthResponse;
import com.civicworks.model.mysql.User;
import com.civicworks.repository.mysql.UserRepository;
import com.civicworks.security.JwtUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Service
public class AuthService {
    @Autowired
    private UserRepository userRepo;
    @Autowired
    private PasswordEncoder passwordEncoder;
    @Autowired
    private JwtUtils jwtUtils;
    @Autowired
    private EmailService emailService;

    public static boolean isValidDni(String dni) {
        if (dni == null) return false;
        String clean = dni.replaceAll("[^0-9]", "");
        return clean.length() == 7 || clean.length() == 8;
    }

    public static boolean isValidCuit(String cuit) {
        if (cuit == null) return false;
        String clean = cuit.replaceAll("[^0-9]", "");
        if (clean.length() != 11) return false;
        int[] weights = {5, 4, 3, 2, 7, 6, 5, 4, 3, 2};
        int sum = 0;
        for (int i = 0; i < 10; i++) {
            sum += Character.getNumericValue(clean.charAt(i)) * weights[i];
        }
        int mod = 11 - (sum % 11);
        int checkDigit = (mod == 11) ? 0 : (mod == 10) ? 9 : mod;
        return Character.getNumericValue(clean.charAt(10)) == checkDigit;
    }

    public AuthResponse register(User user) {
        if (userRepo.findByEmail(user.getEmail()).isPresent()) {
            throw new RuntimeException("Email ya registrado");
        }
        if (user.getRole() == User.UserRole.CITIZEN && user.getDni() != null && !user.getDni().trim().isEmpty()) {
            if (!isValidDni(user.getDni())) {
                throw new RuntimeException("El DNI ingresado no es válido (debe tener 7 u 8 dígitos).");
            }
        }
        if (user.getRole() == User.UserRole.COMPANY && user.getCuit() != null && !user.getCuit().trim().isEmpty()) {
            if (!isValidCuit(user.getCuit())) {
                throw new RuntimeException("El CUIT ingresado no es válido (verifique formato y dígito verificador AFIP).");
            }
        }
        user.setWalletBalance(new BigDecimal("5000.00"));
        user.setPassword(passwordEncoder.encode(user.getPassword()));

        // Generate Verification Token
        String token = java.util.UUID.randomUUID().toString();
        user.setVerificationToken(token);
        user.setEmailVerified(false);

        User savedUser = userRepo.save(user);

        // Send Email
        emailService.sendVerificationEmail(savedUser.getEmail(), token);

        // Return empty token to indicate verification needed (or handle in frontend)
        return new AuthResponse(null, savedUser);
    }

    public AuthResponse login(String email, String password) {
        User u = userRepo.findByEmail(email).orElseThrow(() -> new RuntimeException("Usuario no encontrado"));

        if (!u.isEmailVerified()) {
            throw new RuntimeException("Debes verificar tu correo electrÃ³nico antes de iniciar sesiÃ³n.");
        }

        if (!passwordEncoder.matches(password, u.getPassword())) {
            throw new RuntimeException("ContraseÃ±a incorrecta");
        }
        String token = jwtUtils.generateToken(u.getId(), u.getEmail());
        return new AuthResponse(token, u);
    }

    public String forceVerifyUser(Long userId) {
        User user = userRepo.findById(userId)
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        user.setEmailVerified(true);
        user.setVerificationToken(null);
        userRepo.save(user);
        return "Usuario verificado.";
    }

    public String verifyEmail(String token) {
        User user = userRepo.findByVerificationToken(token)
                .orElseThrow(() -> new RuntimeException("Token invÃ¡lido"));

        user.setEmailVerified(true);
        user.setVerificationToken(null);
        userRepo.save(user);
        return "Email verificado correctamente. Ya puedes iniciar sesiÃ³n.";
    }

    public String forgotPassword(String email) {
        User user = userRepo.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado"));

        String token = java.util.UUID.randomUUID().toString();
        user.setVerificationToken(token);
        userRepo.save(user); // Reuse verificationToken for password reset for simplicity, or add resetToken
                             // field

        emailService.sendPasswordResetEmail(user.getEmail(), token);
        return "Correo de recuperaciÃ³n enviado.";
    }

    public String resetPassword(String token, String newPassword) {
        User user = userRepo.findByVerificationToken(token)
                .orElseThrow(() -> new RuntimeException("Token invÃ¡lido o expirado"));

        user.setPassword(passwordEncoder.encode(newPassword));
        user.setVerificationToken(null);
        userRepo.save(user);

        return "ContraseÃ±a restablecida exitosamente.";
    }

    public void changePassword(Long userId, String oldPassword, String newPassword) {
        User user = userRepo.findById(userId).orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        if (!passwordEncoder.matches(oldPassword, user.getPassword())) {
            throw new RuntimeException("La contraseÃ±a actual es incorrecta");
        }
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepo.save(user);
    }

    public String getSecurityQuestion(String email) {
        User user = userRepo.findByEmail(email).orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        if (user.getSecurityQuestion() == null || user.getSecurityQuestion().isBlank()) {
            throw new RuntimeException("El usuario no tiene configurada una pregunta de seguridad.");
        }
        return user.getSecurityQuestion();
    }

    public String recoverPasswordWithQuestion(String email, String securityAnswer, String newPassword) {
        User user = userRepo.findByEmail(email).orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        if (user.getSecurityAnswer() == null || !user.getSecurityAnswer().equalsIgnoreCase(securityAnswer.trim())) {
            throw new RuntimeException("Respuesta de seguridad incorrecta");
        }
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepo.save(user);
        return "ContraseÃ±a recuperada exitosamente.";
    }

    public void addTeamMember(Long companyId, String memberEmail) {
        User company = userRepo.findById(companyId).orElseThrow();
        if (company.getRole() != User.UserRole.COMPANY)
            throw new RuntimeException("Solo empresas pueden tener equipo");

        User member = userRepo.findByEmail(memberEmail)
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        company.getTeamMemberIds().add(member.getId());
        userRepo.save(company);
    }

    public List<User> searchUsers(String query) {
        return userRepo.findByEmailContaining(query);
    }

    public List<User> getTeamMembers(Long companyId) {
        User company = userRepo.findById(companyId).orElseThrow();
        List<User> members = new ArrayList<>();
        for (Long id : company.getTeamMemberIds()) {
            userRepo.findById(id).ifPresent(members::add);
        }
        return members;
    }
}
