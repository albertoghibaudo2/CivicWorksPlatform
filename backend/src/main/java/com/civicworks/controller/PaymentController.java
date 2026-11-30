package com.civicworks.controller;

import com.civicworks.security.CivicUserPrincipal;
import com.civicworks.service.PaymentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal;
import java.util.Map;

@RestController
@RequestMapping("/api/payments")
@CrossOrigin(origins = "*")
public class PaymentController {

    @Autowired
    private PaymentService paymentService;

    // Request: { "projectId": 1, "userId": 5, "amount": 1000, "type": "SPONSORSHIP"
    // }
    @PostMapping("/create-preference")
    public String createPreference(@AuthenticationPrincipal CivicUserPrincipal principal,
            @RequestBody Map<String, Object> body) {
        Long projectId = Long.valueOf(body.get("projectId").toString());
        // Never trust a client-supplied userId: the payment is always attributed to the
        // authenticated principal.
        Long userId = principal.getId();
        BigDecimal amount = new BigDecimal(body.get("amount").toString());
        String type = (String) body.get("type");

        return paymentService.createPreference(projectId, userId, amount, type);
    }

    // Helper for demo "Verify" since webhook is hard on localhost
    // Request: { "preferenceId": "..." }
    @PostMapping("/verify-mock")
    public String verifyPaymentMock(@RequestBody Map<String, String> body) {
        String prefId = body.get("preferenceId");
        paymentService.processPaymentSuccess(prefId, "mock_pay_" + System.currentTimeMillis());
        return "Payment Verified (Mock)";
    }

    // Real webhook
    @PostMapping("/webhook")
    public void webhook(@RequestBody Map<String, Object> payload) {
        String type = (String) payload.get("type");
        if (type == null && payload.containsKey("topic"))
            type = (String) payload.get("topic"); // Handle both formats

        String dataId = null;
        if (payload.containsKey("data")) {
            @SuppressWarnings("unchecked")
            Map<String, Object> data = (Map<String, Object>) payload.get("data");
            if (data != null && data.containsKey("id"))
                dataId = data.get("id").toString();
        } else if (payload.containsKey("id")) {
            // Sometimes top-level ID in some topics
            dataId = payload.get("id").toString();
        }

        if (type != null && dataId != null) {
            paymentService.processWebhook(type, dataId);
        }
    }
}
