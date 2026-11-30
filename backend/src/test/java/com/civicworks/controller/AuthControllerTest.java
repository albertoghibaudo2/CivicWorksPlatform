package com.civicworks.controller;

import com.civicworks.dto.AuthResponse;
import com.civicworks.dto.RegisterRequest;
import com.civicworks.model.mysql.User;
import com.civicworks.security.JwtUtils;
import com.civicworks.service.AuthService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(AuthController.class)
public class AuthControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private AuthService authService;

    @MockBean
    private JwtUtils jwtUtils;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    @WithMockUser
    public void testRegister() throws Exception {
        RegisterRequest req = RegisterRequest.builder()
                .email("test@test.com")
                .password("password")
                .fullName("Test User")
                .country("Argentina")
                .province("Santa Fe")
                .locality("Rosario")
                .address("Calle 123")
                .role(User.UserRole.CITIZEN)
                .build();

        when(authService.register(any(User.class))).thenReturn(new AuthResponse(null, new User()));

        mockMvc.perform(post("/api/auth/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(req))
                .with(csrf()))
                .andExpect(status().isOk());
    }

    @Test
    @WithMockUser
    public void testLogin() throws Exception {
        AuthController.LoginRequest req = new AuthController.LoginRequest();
        req.email = "test@test.com";
        req.password = "password";

        when(authService.login(anyString(), anyString())).thenReturn(new AuthResponse("token", new User()));

        mockMvc.perform(post("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(req))
                .with(csrf()))
                .andExpect(status().isOk());
    }

    @Test
    @WithMockUser
    public void testVerifyEmail() throws Exception {
        when(authService.verifyEmail("token-123")).thenReturn("OK");

        mockMvc.perform(post("/api/auth/verify-email")
                .param("token", "token-123")
                .with(csrf()))
                .andExpect(status().isOk());
    }
}
