package com.civicworks.service;

import com.civicworks.dto.AuthResponse;
import com.civicworks.model.mysql.User;
import com.civicworks.repository.mysql.UserRepository;
import com.civicworks.security.JwtUtils;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class AuthServiceTest {

    @Mock
    private UserRepository userRepo;
    @Mock
    private PasswordEncoder passwordEncoder;
    @Mock
    private JwtUtils jwtUtils;
    @Mock
    private EmailService emailService;

    @InjectMocks
    private AuthService authService;

    @Test
    public void testRegister_Success() {
        User user = new User();
        user.setId(1L);
        user.setEmail("test@test.com");
        user.setPassword("password");

        when(userRepo.findByEmail(anyString())).thenReturn(Optional.empty());
        when(passwordEncoder.encode(anyString())).thenReturn("encodedPass");
        when(userRepo.save(any(User.class))).thenAnswer(i -> i.getArguments()[0]);

        AuthResponse response = authService.register(user);

        assertNull(response.getToken()); // Token null means waiting for verification
        assertNotNull(user.getVerificationToken());
        assertFalse(user.isEmailVerified());
        assertEquals("encodedPass", user.getPassword());
        verify(emailService, times(1)).sendVerificationEmail(eq("test@test.com"), anyString());
    }

    @Test
    public void testLogin_Success() {
        User user = new User();
        user.setEmail("test@test.com");
        user.setPassword("encodedPass");
        user.setEmailVerified(true);

        when(userRepo.findByEmail("test@test.com")).thenReturn(Optional.of(user));
        when(passwordEncoder.matches("password", "encodedPass")).thenReturn(true);
        when(jwtUtils.generateToken(any(), anyString())).thenReturn("jwt-token");

        AuthResponse response = authService.login("test@test.com", "password");

        assertEquals("jwt-token", response.getToken());
        assertEquals(user, response.getUser());
    }

    @Test
    public void testLogin_Unverified() {
        User user = new User();
        user.setEmail("test@test.com");
        user.setEmailVerified(false);

        when(userRepo.findByEmail("test@test.com")).thenReturn(Optional.of(user));

        Exception exception = assertThrows(RuntimeException.class, () -> {
            authService.login("test@test.com", "password");
        });

        assertTrue(exception.getMessage().contains("verificar tu correo"));
    }

    @Test
    public void testVerifyEmail() {
        User user = new User();
        user.setVerificationToken("token-123");
        user.setEmailVerified(false);

        when(userRepo.findByVerificationToken("token-123")).thenReturn(Optional.of(user));

        String result = authService.verifyEmail("token-123");

        assertTrue(result.contains("verificado correctamente"));
        assertTrue(user.isEmailVerified());
        assertNull(user.getVerificationToken());
        verify(userRepo, times(1)).save(user);
    }
}
