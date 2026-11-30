package com.civicworks.controller;

import com.civicworks.security.JwtUtils;
import com.civicworks.security.SecurityConfig;
import com.civicworks.service.AuthService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.test.web.servlet.MockMvc;

import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(AuthController.class)
@Import(SecurityConfig.class)
public class AuthSecurityTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private JwtUtils jwtUtils;

    @MockBean
    private AuthService authService;

    @Test
    void changePassword_withoutToken_isUnauthorized() throws Exception {
        mockMvc.perform(post("/api/auth/password/change")
                        .contentType(org.springframework.http.MediaType.APPLICATION_JSON)
                        .content("{\"oldPassword\":\"old\",\"newPassword\":\"new\"}"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void changePassword_withValidToken_usesPrincipalId() throws Exception {
        when(jwtUtils.validateToken("valid-token")).thenReturn(true);
        when(jwtUtils.getUserIdFromToken("valid-token")).thenReturn(1L);

        mockMvc.perform(post("/api/auth/password/change")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(org.springframework.http.MediaType.APPLICATION_JSON)
                        .content("{\"oldPassword\":\"old\",\"newPassword\":\"new\"}"))
                .andExpect(status().isOk());

        // The controller must act on the authenticated principal, never a path/param userId.
        verify(authService).changePassword(1L, "old", "new");
    }

    @Test
    void changePassword_withInvalidToken_isUnauthorized() throws Exception {
        when(jwtUtils.validateToken("bogus")).thenReturn(false);

        mockMvc.perform(post("/api/auth/password/change")
                        .header("Authorization", "Bearer bogus")
                        .contentType(org.springframework.http.MediaType.APPLICATION_JSON)
                        .content("{\"oldPassword\":\"old\",\"newPassword\":\"new\"}"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void login_remainsPublic() throws Exception {
        mockMvc.perform(post("/api/auth/login")
                        .contentType("application/json")
                        .content("{\"email\":\"a@b.com\",\"password\":\"p\"}"))
                .andExpect(status().isOk());
    }
}
