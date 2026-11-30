package com.civicworks.controller;

import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.security.CivicUserPrincipal;
import com.civicworks.service.ChatService;
import com.civicworks.service.PublicWorkService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Collections;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(WorkController.class)
public class WorkControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private com.civicworks.security.JwtUtils jwtUtils;

    @MockBean
    private PublicWorkService workService; // Needed by Controller

    @MockBean
    private ChatService chatService; // Needed by Controller

    @Test
    public void testProposeProject() throws Exception {
        PublicWorkProject mockProject = new PublicWorkProject();
        mockProject.setTitle("New Park"); // Ensure it has data if needed
        mockProject.setCreatedAt(java.time.LocalDateTime.now());

        when(workService.proposeProject(any())).thenReturn(mockProject);

        String json = "{ \"title\": \"New Park\", \"description\": \"A nice park\", \"budgetRequired\": 10000, \"scope\": \"LOCAL\", \"country\": \"Argentina\", \"zone\": \"Rosario\", \"latitude\": -32.9442, \"longitude\": -60.6505 }";

        mockMvc.perform(post("/api/works/propose")
                .with(SecurityMockMvcRequestPostProcessors.user(new CivicUserPrincipal(1L, "user@test.com")))
                .contentType(MediaType.APPLICATION_JSON)
                .content(json)
                .with(csrf()))
                .andExpect(status().isOk());
    }

    @Test
    @WithMockUser
    public void testSearchProjects() throws Exception {
        when(workService.searchProjects("park")).thenReturn(Collections.emptyList());

        mockMvc.perform(get("/api/works/search")
                .param("query", "park"))
                .andExpect(status().isOk());
    }
}
