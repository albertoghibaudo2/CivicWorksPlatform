package com.civicworks.service;

import org.springframework.stereotype.Service;

@Service
public class EmailService {

    // In a real app, use JavaMailSender here.

    public void sendVerificationEmail(String toEmail, String token) {
        System.out.println("--------------------------------------------------");
        System.out.println("MOCK EMAIL SERVICE - VERIFICATION");
        System.out.println("To: " + toEmail);
        System.out.println("Subject: Verifica tu correo");
        System.out.println("Body: Tu código de verificación es: " + token);
        System.out.println("--------------------------------------------------");
    }

    public void sendPasswordResetEmail(String toEmail, String token) {
        System.out.println("--------------------------------------------------");
        System.out.println("MOCK EMAIL SERVICE - PASSWORD RESET");
        System.out.println("To: " + toEmail);
        System.out.println("Subject: Restablecer contraseña");
        System.out.println("Body: Tu código de recuperación es: " + token);
        System.out.println("--------------------------------------------------");
    }
}
