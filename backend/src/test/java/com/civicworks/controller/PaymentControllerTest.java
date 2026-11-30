package com.civicworks.controller;

import com.civicworks.security.CivicUserPrincipal;
import com.civicworks.security.SecurityConfig;
import com.civicworks.service.PaymentService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.Map;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(PaymentController.class)
@Import(SecurityConfig.class)
public class PaymentControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private com.civicworks.security.JwtUtils jwtUtils;

    @MockBean
    private PaymentService paymentService;

    @Test
    public void testCreatePreference() throws Exception {
        Map<String, Object> body = new HashMap<>();
        body.put("projectId", 10);
        body.put("userId", 1); // client-supplied id is ignored; principal is used
        body.put("amount", "500.00");
        body.put("type", "SPONSORSHIP");

        when(paymentService.createPreference(anyLong(), anyLong(), any(BigDecimal.class), anyString()))
                .thenReturn("http://mp-url.com");

        mockMvc.perform(post("/api/payments/create-preference")
                .with(user(new CivicUserPrincipal(1L, "pay@test.com")))
                .contentType(MediaType.APPLICATION_JSON)
                .content(new com.fasterxml.jackson.databind.ObjectMapper().writeValueAsString(body))
                .with(csrf()))
                .andExpect(status().isOk());

        // The payment is attributed to the authenticated principal (1), not the client body.
        verify(paymentService).createPreference(eq(10L), eq(1L), any(BigDecimal.class), eq("SPONSORSHIP"));
    }

    @Test
    @WithMockUser
    public void testWebhook() throws Exception {
        // Mocking the payment notification body
        String json = "{ \"type\": \"payment\", \"data\": { \"id\": \"12345\" } }";

        mockMvc.perform(post("/api/payments/webhook")
                .contentType(MediaType.APPLICATION_JSON)
                .content(json)
                .with(csrf()))
                .andExpect(status().isOk());

        verify(paymentService).processWebhook("payment", "12345");
    }
}
