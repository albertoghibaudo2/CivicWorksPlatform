package com.civicworks.security;

import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.nio.charset.StandardCharsets;
import java.security.Key;
import java.util.Base64;
import java.util.Date;

@Component
public class JwtUtils {

    // Source the signing secret from the environment / secret manager (PIN-12).
    // JWT_SECRET takes precedence; legacy jwt.secret is a fallback. No hardcoded default.
    @Value("${JWT_SECRET:${jwt.secret:}}")
    private String secret;

    private Key key;

    @jakarta.annotation.PostConstruct
    public void init() {
        if (secret == null || secret.isBlank()) {
            // No secret configured: generate an ephemeral key for this process (dev only).
            // Production MUST set JWT_SECRET to a >=256-bit value, or token verification
            // will fail across restarts. See PIN-12.
            this.key = Keys.secretKeyFor(SignatureAlgorithm.HS256);
            return;
        }

        // Accept either a Base64-encoded secret or a raw string.
        byte[] keyBytes;
        try {
            keyBytes = Base64.getDecoder().decode(secret);
        } catch (IllegalArgumentException e) {
            keyBytes = secret.getBytes(StandardCharsets.UTF_8);
        }

        if (keyBytes.length * 8 < 256) {
            throw new IllegalStateException(
                    "JWT secret must be at least 256 bits (32 bytes). Provided secret is only "
                            + (keyBytes.length * 8) + " bits. Refusing to start with a weak key (PIN-12).");
        }

        this.key = Keys.hmacShaKeyFor(keyBytes);
    }

    private static final long EXPIRATION_MS = 86400000; // 1 day

    public String generateToken(Long userId, String email) {
        return Jwts.builder()
                .setSubject(email)
                .claim("uid", userId)
                .setIssuedAt(new Date())
                .setExpiration(new Date(System.currentTimeMillis() + EXPIRATION_MS))
                .signWith(key)
                .compact();
    }

    public String getEmailFromToken(String token) {
        return Jwts.parserBuilder().setSigningKey(key).build()
                .parseClaimsJws(token).getBody().getSubject();
    }

    public Long getUserIdFromToken(String token) {
        return Jwts.parserBuilder().setSigningKey(key).build()
                .parseClaimsJws(token).getBody().get("uid", Long.class);
    }

    public boolean validateToken(String token) {
        try {
            Jwts.parserBuilder().setSigningKey(key).build().parseClaimsJws(token);
            return true;
        } catch (JwtException | IllegalArgumentException e) {
            return false;
        }
    }
}
