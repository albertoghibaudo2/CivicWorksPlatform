package com.civicworks.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.junit.jupiter.MockitoExtension;

import java.io.ByteArrayOutputStream;
import java.io.PrintStream;

import static org.junit.jupiter.api.Assertions.assertTrue;

@ExtendWith(MockitoExtension.class)
public class NotificationServiceTest {

    @InjectMocks
    private NotificationService notificationService;

    @Test
    public void testNotifyUser() {
        ByteArrayOutputStream outContent = new ByteArrayOutputStream();
        System.setOut(new PrintStream(outContent));

        notificationService.notifyUser("test@test.com", "Subject", "Test Message");

        String output = outContent.toString();
        assertTrue(output.contains("NOTIFICATION to [test@test.com]"));
        assertTrue(output.contains("Subject"));
        assertTrue(output.contains("Test Message"));

        System.setOut(System.out);
    }
}
