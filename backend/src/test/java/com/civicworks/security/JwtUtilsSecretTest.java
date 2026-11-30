package com.civicworks.security;

import org.junit.jupiter.api.Test;

import java.lang.reflect.Field;
import java.util.Base64;

import static org.junit.jupiter.api.Assertions.*;

class JwtUtilsSecretTest {

    private void setSecret(JwtUtils utils, String value) throws Exception {
        Field f = JwtUtils.class.getDeclaredField("secret");
        f.setAccessible(true);
        f.set(utils, value);
    }

    @Test
    void shortSecret_isRejected() throws Exception {
        JwtUtils utils = new JwtUtils();
        setSecret(utils, "tooshort");
        assertThrows(IllegalStateException.class, utils::init);
    }

    @Test
    void validBase64Secret_roundTrips() throws Exception {
        JwtUtils utils = new JwtUtils();
        String b64 = Base64.getEncoder().encodeToString("a-very-long-enough-secret-key-1234567890!!".getBytes());
        setSecret(utils, b64);
        utils.init();

        String token = utils.generateToken(1L, "user@test.com");
        assertTrue(utils.validateToken(token));
        assertEquals(1L, (long) utils.getUserIdFromToken(token));
        assertEquals("user@test.com", utils.getEmailFromToken(token));
    }
}
