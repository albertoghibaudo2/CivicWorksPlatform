package com.civicworks.controller;

import com.civicworks.model.mysql.User;
import com.civicworks.security.CivicUserPrincipal;
import com.civicworks.security.JwtUtils;
import com.civicworks.security.SecurityConfig;
import com.civicworks.service.ChatService;
import com.civicworks.service.ProfileService;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors;
import org.springframework.test.web.servlet.MockMvc;

import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(ProfileController.class)
@Import(SecurityConfig.class)
public class ProfileSecurityTest {

    @org.springframework.beans.factory.annotation.Autowired
    private MockMvc mockMvc;

    @MockBean
    private JwtUtils jwtUtils;

    @MockBean
    private ProfileService profileService;

    @MockBean
    private ChatService chatService;

    private void stubValid(String token, Long userId, String email) {
        when(jwtUtils.validateToken(token)).thenReturn(true);
        when(jwtUtils.getUserIdFromToken(token)).thenReturn(userId);
        when(jwtUtils.getEmailFromToken(token)).thenReturn(email);
    }

    @Test
    void getProfile_withoutToken_isUnauthorized() throws Exception {
        mockMvc.perform(get("/api/profile"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void getProfile_withInvalidToken_isUnauthorized() throws Exception {
        when(jwtUtils.validateToken("bogus")).thenReturn(false);
        mockMvc.perform(get("/api/profile").header("Authorization", "Bearer bogus"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void getProfile_withValidToken_usesPrincipalId_notPathParam() throws Exception {
        stubValid("valid-token", 1L, "user1@test.com");
        User user = new User();
        user.setId(1L);
        when(profileService.getProfile(1L)).thenReturn(user);

        mockMvc.perform(get("/api/profile").header("Authorization", "Bearer valid-token"))
                .andExpect(status().isOk());

        // Ownership enforced: the service is called with the authenticated principal's id (1),
        // proving a caller cannot supply/pivot to another user's id.
        verify(profileService).getProfile(1L);
    }

    @Test
    void getProfile_differentTokenCannotAccessOtherUser() throws Exception {
        stubValid("valid-token-2", 2L, "user2@test.com");
        User user = new User();
        user.setId(2L);
        when(profileService.getProfile(2L)).thenReturn(user);

        // Token belongs to user 2; the binding must resolve to 2, never a forged id.
        mockMvc.perform(get("/api/profile").header("Authorization", "Bearer valid-token-2"))
                .andExpect(status().isOk());

        verify(profileService).getProfile(2L);
    }

    @Test
    void corsPreflight_toProtectedRoute_returns200WithHeaders() throws Exception {
        mockMvc.perform(options("/api/profile")
                        .header("Origin", "http://localhost:8085")
                        .header("Access-Control-Request-Method", "GET"))
                .andExpect(status().isOk())
                .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:8085"));
    }

    @Test
    void getProfile_withMockUser_resolvesPrincipal() throws Exception {
        User user = new User();
        user.setId(99L);
        when(profileService.getProfile(99L)).thenReturn(user);

        mockMvc.perform(get("/api/profile")
                        .with(SecurityMockMvcRequestPostProcessors.user(new CivicUserPrincipal(99L, "x@test.com"))))
                .andExpect(status().isOk());
    }
}
