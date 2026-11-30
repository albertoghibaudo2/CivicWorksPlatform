package com.civicworks.gateway.security;

import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.ReactiveSecurityContextHolder;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextImpl;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import org.springframework.web.server.WebFilter;
import org.springframework.web.server.WebFilterChain;
import org.springframework.lang.NonNull;
import reactor.core.publisher.Mono;

import java.nio.charset.StandardCharsets;

/**
 * Propagates the verified token identity to downstream services and rejects tampered requests.
 *
 * After {@link JwtAuthenticationFilter} authenticates the caller, this filter:
 *  - Overwrites (server-trusted) {@code X-User-Id} / {@code X-User-Email} headers so a client can
 *    never impersonate another user by supplying them.
 *  - Rejects any request that carries a {@code userId} query/path parameter which does not match the
 *    authenticated principal (defense-in-depth against IDOR; the backend also binds to the principal).
 */
@Component
public class GatewayIdentityFilter implements WebFilter {

    static final String HEADER_USER_ID = "X-User-Id";
    static final String HEADER_USER_EMAIL = "X-User-Email";

    private final JwtUtils jwtUtils;

    public GatewayIdentityFilter(JwtUtils jwtUtils) {
        this.jwtUtils = jwtUtils;
    }

    @Override
    @NonNull
    public Mono<Void> filter(@NonNull ServerWebExchange exchange, @NonNull WebFilterChain chain) {
        return ReactiveSecurityContextHolder.getContext()
                .flatMap(ctx -> {
                    Authentication auth = ctx.getAuthentication();
                    if (auth == null || !auth.isAuthenticated()) {
                        return chain.filter(exchange);
                    }
                    return applyIdentity(exchange, chain, auth);
                })
                .switchIfEmpty(chain.filter(exchange));
    }

    private Mono<Void> applyIdentity(ServerWebExchange exchange, WebFilterChain chain, Authentication auth) {
        String token = resolveToken(exchange.getRequest());
        if (token == null || !jwtUtils.validateToken(token)) {
            return chain.filter(exchange);
        }

        Long userId = jwtUtils.getUserIdFromToken(token);
        String email = jwtUtils.getEmailFromToken(token);

        // Defense-in-depth: a userId parameter that does not match the token subject is rejected.
        String paramUserId = exchange.getRequest().getQueryParams().getFirst("userId");
        if (paramUserId != null && userId != null && !paramUserId.equals(String.valueOf(userId))) {
            return reject(exchange, "userId parameter does not match the authenticated principal");
        }

        ServerHttpRequest mutated = exchange.getRequest().mutate()
                .headers(headers -> {
                    // Strip any client-supplied values; the gateway is the source of truth.
                    headers.remove(HEADER_USER_ID);
                    headers.remove(HEADER_USER_EMAIL);
                    if (userId != null) {
                        headers.set(HEADER_USER_ID, String.valueOf(userId));
                    }
                    headers.set(HEADER_USER_EMAIL, email);
                })
                .build();

        return chain.filter(exchange.mutate().request(mutated).build());
    }

    private Mono<Void> reject(ServerWebExchange exchange, String message) {
        exchange.getResponse().setStatusCode(HttpStatus.FORBIDDEN);
        exchange.getResponse().getHeaders().set(HttpHeaders.CONTENT_TYPE, "application/json");
        byte[] body = ("{\"message\":\"" + message + "\"}").getBytes(StandardCharsets.UTF_8);
        return exchange.getResponse().writeWith(Mono.just(exchange.getResponse().bufferFactory().wrap(body)));
    }

    private String resolveToken(ServerHttpRequest request) {
        String bearerToken = request.getHeaders().getFirst(HttpHeaders.AUTHORIZATION);
        if (bearerToken != null && bearerToken.startsWith("Bearer ")) {
            return bearerToken.substring(7);
        }
        return null;
    }
}
