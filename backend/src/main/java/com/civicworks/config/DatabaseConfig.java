package com.civicworks.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.data.redis.repository.configuration.EnableRedisRepositories;

@Configuration
@EnableJpaRepositories(basePackages = "com.civicworks.repository.mysql")
@EnableRedisRepositories(basePackages = "com.civicworks.repository.redis")
public class DatabaseConfig {
}
