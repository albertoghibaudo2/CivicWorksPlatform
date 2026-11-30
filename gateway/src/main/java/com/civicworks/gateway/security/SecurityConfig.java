package com.civicworks.gateway.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.reactive.EnableWebFluxSecurity;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.web.server.SecurityWebFiltersOrder;
import org.springframework.security.config.web.server.ServerHttpSecurity;
import org.springframework.security.web.server.SecurityWebFilterChain;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.reactive.CorsConfigurationSource;
import org.springframework.web.cors.reactive.UrlBasedCorsConfigurationSource;
import java.util.Arrays;

import org.springframework.http.HttpMethod;

@Configuration
@EnableWebFluxSecurity
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtAuthenticationFilter;
    private final GatewayIdentityFilter gatewayIdentityFilter;

    public SecurityConfig(JwtAuthenticationFilter jwtAuthenticationFilter,
            GatewayIdentityFilter gatewayIdentityFilter) {
        this.jwtAuthenticationFilter = jwtAuthenticationFilter;
        this.gatewayIdentityFilter = gatewayIdentityFilter;
    }

    @Bean
    public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
        return http
                .cors(Customizer.withDefaults())
                .csrf(ServerHttpSecurity.CsrfSpec::disable)
                .authorizeExchange(exchanges -> exchanges
                        .pathMatchers(HttpMethod.OPTIONS).permitAll() // Preflight
                        .pathMatchers("/api/auth/**").permitAll() // Login, Registro, Recuperación
                        .pathMatchers(HttpMethod.GET, "/api/works/demographics/**").permitAll() // Provincias y
                                                                                                // Localidades
                        .pathMatchers(HttpMethod.GET, "/api/works/**").permitAll() // Consulta de obras públicas
                        .pathMatchers(HttpMethod.GET, "/api/profile/**").permitAll()
                        .pathMatchers(HttpMethod.GET, "/api/works/demographics/provinces").permitAll()
                        .anyExchange().authenticated() // Proteger mutaciones y administración
                )
                .addFilterAt(jwtAuthenticationFilter, SecurityWebFiltersOrder.AUTHENTICATION)
                .addFilterAt(gatewayIdentityFilter, SecurityWebFiltersOrder.AUTHORIZATION)
                .build();
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration configuration = new CorsConfiguration();
        configuration.setAllowedOriginPatterns(Arrays.asList("*"));
        configuration.setAllowedMethods(Arrays.asList("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS", "HEAD"));
        configuration.setAllowedHeaders(Arrays.asList("*"));
        configuration.setExposedHeaders(
                Arrays.asList("authorization", "content-type", "x-auth-token", "x-user-id", "x-user-email"));
        configuration.setAllowCredentials(true);
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", configuration);
        return source;
    }
}
