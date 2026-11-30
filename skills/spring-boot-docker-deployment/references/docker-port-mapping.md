# Docker Port Mapping Patterns in Compose Deployments

## Problem

MySQL container publishes to 3307 instead of expected 3306:

```bash
docker ps | grep civic_mysql
# Output: ... - Published ports 3307->3306/tcp, [::]:3307->3306/tcp ...
```

## Root Cause Analysis

The mapping shown is `-Published ports 3307->3306/tcp - healthy` which means:
- **Host port**: 3307 (accessible from outside Docker)
- **Container port**: 3306 (MySQL default, unchanged inside container)

This happens when the startup script uses:
```bash
docker-compose up -d
# or
./run_civic.sh
```

And `docker-compose.yml` contains custom port mappings:
```yaml
services:
  mysql:
    image: mysql:8.0
    ports:
      - "3307:3306"  # Explicit mapping to avoid conflicts
```

## Always Verify

### Check Actual Mapping First

Before changing config, always verify what Docker is actually publishing:

```bash
docker ps | grep <container_name>
# Look for: "- Published ports XXXX->YYYY/tcp - healthy"
# Use the XXXX (left side) in your JDBC connection string
```

### MySQL JDBC Connection String Patterns

Use these patterns based on what `docker ps` shows:

**Pattern 1: Default MySQL port (3306)**
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/civicworks?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
```
- Container exposes 3306→3306/tcp

**Pattern 2: Custom host port (3307)** (when you see `- Published ports 3307->3306/tcp - healthy`)
```properties
spring.datasource.url=jdbc:mysql://localhost:3307/civicworks?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
```

**Pattern 3: Using container name in Docker network**
```properties
# When containers run on the same Docker network (no port mapping needed)
spring.datasource.url=jdbc:mysql://civic_mysql_db:3306/civicworks?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
```

## Common Troubleshooting Commands

### Verify container is running and healthy

```bash
docker ps | grep civic_mysql
# Should show: ... - health status: up (healthy) ...
```

### Check if port 3306/3307 is in use on host

```bash
netstat -ano | findstr :3306
netstat -ano | findstr :3307
# Look for LISTENING state and associated PID
```

### Test MySQL connectivity from outside Docker

```bash
mysql -h localhost -P 3307 -u root -p
# Or try 3306 if that's what docker ps shows
```

## When to Change the Configuration

**Port conflicts on shared machines:** Use custom ports (3307) when port 3306 is already in use.

**Development vs production:** Development containers often run on different host ports to avoid conflicts with other services.

**Documentation note**: Always document which host port your `docker-compose.yml` uses so team members don't guess "why am I connecting to 3307 instead of 3306?"
