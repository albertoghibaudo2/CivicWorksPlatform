package com.civicworks.controller;

import com.civicworks.exception.OwnershipDeniedException;
import com.civicworks.security.CivicUserPrincipal;
import com.civicworks.security.JwtUtils;
import com.civicworks.security.SecurityConfig;
import com.civicworks.service.ChatService;
import com.civicworks.service.PublicWorkService;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors;
import org.springframework.test.web.servlet.MockMvc;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(WorkController.class)
@Import(SecurityConfig.class)
public class WorkSecurityTest {

    @org.springframework.beans.factory.annotation.Autowired
    private MockMvc mockMvc;

    @MockBean
    private JwtUtils jwtUtils;

    @MockBean
    private PublicWorkService workService;

    @MockBean
    private ChatService chatService;

    private void stubValid(String token, Long userId, String email) {
        when(jwtUtils.validateToken(token)).thenReturn(true);
        when(jwtUtils.getUserIdFromToken(token)).thenReturn(userId);
        when(jwtUtils.getEmailFromToken(token)).thenReturn(email);
    }

    @Test
    void voteProposal_withoutToken_isUnauthorized() throws Exception {
        mockMvc.perform(post("/api/works/vote-proposal").param("proposalId", "5"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void voteProposal_usesPrincipalId_notClientParam() throws Exception {
        stubValid("valid-token", 42L, "voter@test.com");
        when(workService.voteForBudgetProposal(42L, 5L)).thenReturn("ok");

        mockMvc.perform(post("/api/works/vote-proposal")
                        .header("Authorization", "Bearer valid-token")
                        .param("proposalId", "5"))
                .andExpect(status().isOk());

        // The vote must be cast as the authenticated principal (42), never a forged id.
        verify(workService).voteForBudgetProposal(42L, 5L);
    }

    @Test
    void deleteProposal_withoutToken_isUnauthorized() throws Exception {
        mockMvc.perform(delete("/api/works/proposal/9").param("userId", "1"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void deleteProposal_crossUserOwnership_returns403() throws Exception {
        stubValid("valid-token", 7L, "owner@test.com");
        // The principal (7) is not the proposal owner; service enforces ownership and denies.
        doThrow(new OwnershipDeniedException("No tienes permiso para eliminar esta propuesta."))
                .when(workService).deleteProposal(eq(9L), eq(7L));

        mockMvc.perform(delete("/api/works/proposal/9")
                        .header("Authorization", "Bearer valid-token"))
                .andExpect(status().isForbidden());
    }

    @Test
    void createPost_setsAuthorToPrincipal() throws Exception {
        stubValid("valid-token", 11L, "author@test.com");
        com.civicworks.model.redis.SocialPost saved = com.civicworks.model.redis.SocialPost.builder()
                .id("post-1").authorId(11L).build();
        when(chatService.createPost(any(com.civicworks.model.redis.SocialPost.class))).thenReturn(saved);

        mockMvc.perform(post("/api/works/1/posts")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"content\":\"hello\",\"channel\":\"GLOBAL\"}"))
                .andExpect(status().isOk());

        // Author must be the authenticated principal, ignoring any client-supplied authorId.
        verify(chatService).createPost(org.mockito.ArgumentMatchers.argThat(p -> p.getAuthorId() != null
                && p.getAuthorId().equals(11L)));
    }

    @Test
    void sponsorProject_usesPrincipalId() throws Exception {
        stubValid("valid-token", 3L, "sponsor@test.com");
        when(workService.sponsorProject(3L, 8L)).thenReturn("ok");

        mockMvc.perform(post("/api/works/8/sponsor")
                        .header("Authorization", "Bearer valid-token"))
                .andExpect(status().isOk());

        verify(workService).sponsorProject(3L, 8L);
    }
}
