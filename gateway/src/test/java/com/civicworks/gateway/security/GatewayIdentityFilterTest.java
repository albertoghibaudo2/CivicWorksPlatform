package com.civicworks.gateway.security;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.mock.http.server.reactive.MockServerHttpRequest;
import org.springframework.mock.web.server.MockServerWebExchange;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.ReactiveSecurityContextHolder;
import org.springframework.security.core.context.SecurityContextImpl;
import org.springframework.web.server.ServerWebExchange;
import org.springframework.web.server.WebFilterChain;
import reactor.core.publisher.Mono;

import java.util.List;
import java.util.concurrent.atomic.AtomicReference;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
public class GatewayIdentityFilterTest {

    @Mock
    private JwtUtils jwtUtils;

    private GatewayIdentityFilter filter;

    @BeforeEach
    void setup() {
        filter = new GatewayIdentityFilter(jwtUtils);
    }

    private ServerWebExchange exchangeWithToken(String token, String query) {
        MockServerHttpRequest.BaseBuilder<?> builder = MockServerHttpRequest.get("/api/works/vote-proposal");
        if (query != null && query.startsWith("userId=")) {
            builder = builder.queryParam("userId", query.substring("userId=".length()));
        }
        MockServerHttpRequest req = builder.header(HttpHeaders.AUTHORIZATION, "Bearer " + token).build();
        return MockServerWebExchange.from(req);
    }

    private WebFilterChain capturingChain(AtomicReference<ServerWebExchange> captured) {
        return e -> {
            captured.set(e);
            return Mono.empty();
        };
    }

    private Mono<Void> runWithAuth(ServerWebExchange exchange, WebFilterChain chain) {
        return filter.filter(exchange, chain)
                .contextWrite(ReactiveSecurityContextHolder.withSecurityContext(
                        Mono.just(new SecurityContextImpl(new UsernamePasswordAuthenticationToken("user@test.com", null, List.of())))));
    }

    @Test
    void injectsTrustedIdentityHeadersAndStripsClientSupplied() {
        when(jwtUtils.validateToken("tok")).thenReturn(true);
        when(jwtUtils.getUserIdFromToken("tok")).thenReturn(42L);
        when(jwtUtils.getEmailFromToken("tok")).thenReturn("user@test.com");

        // Client tries to impersonate another user via headers.
        MockServerHttpRequest req = MockServerHttpRequest.get("/api/works/vote-proposal")
                .header(HttpHeaders.AUTHORIZATION, "Bearer tok")
                .header(GatewayIdentityFilter.HEADER_USER_ID, "999")
                .header(GatewayIdentityFilter.HEADER_USER_EMAIL, "evil@test.com")
                .build();
        ServerWebExchange exchange = MockServerWebExchange.from(req);
        AtomicReference<ServerWebExchange> captured = new AtomicReference<>();

        runWithAuth(exchange, capturingChain(captured)).block();

        ServerWebExchange downstream = captured.get();
        assertEquals("42", downstream.getRequest().getHeaders().getFirst(GatewayIdentityFilter.HEADER_USER_ID));
        assertEquals("user@test.com",
                downstream.getRequest().getHeaders().getFirst(GatewayIdentityFilter.HEADER_USER_EMAIL));
    }

    @Test
    void rejectsUserIdParamMismatch() {
        when(jwtUtils.validateToken("tok")).thenReturn(true);
        when(jwtUtils.getUserIdFromToken("tok")).thenReturn(42L);
        when(jwtUtils.getEmailFromToken("tok")).thenReturn("user@test.com");

        ServerWebExchange exchange = exchangeWithToken("tok", "userId=99");
        AtomicReference<ServerWebExchange> captured = new AtomicReference<>();

        runWithAuth(exchange, capturingChain(captured)).block();

        assertEquals(HttpStatus.FORBIDDEN, exchange.getResponse().getStatusCode());
        assertNull(captured.get(), "chain must not be invoked when the userId param is tampered");
    }

    @Test
    void allowsMatchingUserIdParam() {
        when(jwtUtils.validateToken("tok")).thenReturn(true);
        when(jwtUtils.getUserIdFromToken("tok")).thenReturn(42L);
        when(jwtUtils.getEmailFromToken("tok")).thenReturn("user@test.com");

        ServerWebExchange exchange = exchangeWithToken("tok", "userId=42");
        AtomicReference<ServerWebExchange> captured = new AtomicReference<>();

        runWithAuth(exchange, capturingChain(captured)).block();

        assertEquals("42", captured.get().getRequest().getHeaders().getFirst(GatewayIdentityFilter.HEADER_USER_ID));
    }

    @Test
    void skipsWhenNotAuthenticated() {
        ServerWebExchange exchange = exchangeWithToken("tok", null);
        AtomicReference<ServerWebExchange> captured = new AtomicReference<>();

        filter.filter(exchange, capturingChain(captured)).block();

        assertNull(captured.get().getRequest().getHeaders().getFirst(GatewayIdentityFilter.HEADER_USER_ID));
    }
}
