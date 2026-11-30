package com.civicworks.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.junit.jupiter.MockitoExtension;
import java.io.ByteArrayOutputStream;
import java.io.PrintStream;

import static org.junit.jupiter.api.Assertions.assertTrue;

@ExtendWith(MockitoExtension.class)
public class EmailServiceTest {

    @InjectMocks
    private EmailService emailService;

    @Test
    public void testSendVerificationEmail() {
        // Capture stdout to verify mock print
        ByteArrayOutputStream outContent = new ByteArrayOutputStream();
        System.setOut(new PrintStream(outContent));

        emailService.sendVerificationEmail("test@test.com", "token-123");

        String output = outContent.toString();
        assertTrue(output.contains("MOCK EMAIL SERVICE"));
        assertTrue(output.contains("test@test.com"));
        assertTrue(output.contains("token-123"));

        System.setOut(System.out); // Reset
    }
}
