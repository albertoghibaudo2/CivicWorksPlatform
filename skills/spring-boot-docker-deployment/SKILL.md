# spring-boot-docker-deployment | Spring Boot + Docker Compose Deployment Patterns

**Use when deploying Spring Boot applications with Docker Compose and encountering build/runtime errors.**

## Workflow

### 1. Identify the Failing Stage ✅ → 🎯 → 🔧 → 🚪 → 💻

The startup typically follows this sequence - determine which stage fails first:

- **Stopping processes** (Java, Dart, Chrome) - Usually succeeds
- **Verifying Docker infrastructure** - Check if containers are `Running`, not `Upgraded` or `Exited`
- **Building backend services** - Maven build errors need fixing first
- **Starting gateway/sidecars** - May fail if backend is broken
- **Launching frontend** - Often fails before backend starts

### 2. Backend Spring Boot Errors (High Priority)

#### ❌ "Failed to configure a DataSource" / "No embedded datasource configured"

**Root cause**: Missing JDBC connection config in `application.properties`

**Fix steps**:
```properties
# MySQL connection (adjust ports/hostnames based on Docker network)
spring.datasource.url=jdbc:mysql://localhost:3307/civicworks?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
spring.datasource.username=root
spring.datasource.password=root

# Redis connection  
spring.data.redis.host=civic_redis_db
spring.data.redis.port=6379
```

**PITFALL**: Check the MySQL port mapping. Docker sometimes maps to 3307 instead of default 3306:

```bash
docker ps | grep civic_mysql
# Expected: - Published ports 3307->3306/tcp - healthy
```

#### ❌ "Non-parseable POM" / "Unrecognised tag" in Maven builds

**Root cause**: Malformed XML structure in `pom.xml` (mismatched `<dependencies>` vs `</dependencyManagement>`) or improper flyway-core scoping.

**Fix steps**:
1. Use `read_file` with full page pagination to read `/backend/pom.xml` — do NOT use partial views which cause false matches
2. Search for mismatched tags (e.g. `<dependencies>` but closing with `</dependencyManagement>`)
3. Use `patch()` with exact whitespace matching - pay attention to tabs vs spaces
4. Recommended structure includes proper flyway-core dependency in nested `<dependencies>` section under `<dependencyManagement>`:

```xml
<dependencyManagement>
    <dependencies>        <!-- This is REQUIRED -->
        <dependency>...spring-cloud-dependencies</dependency>
        <dependency>...org.flywaydb/flyway-core</dependency>
    </dependencies>       <!-- Required closing tag -->
</dependencyManagement>
```

### 3. Verify Deployment Progression

After each fix, verify the deployment script progresses:
```bash
# Start new process with output capture
D:\Proyecto\CivicWorksPlatform\run_platform.bat > D:\logs\civicworks.log 2>&1 && powershell -Command "tail -40 D:\logs\civicworks.log"

# Or check ports directly when deployment starts:
netstat -ano | findstr :8080   # Frontend
netstat -ano | findstr :8085   # Backend  
```

## References
- [`docker-port-mapping.md`](./references/docker-port-mapping.md) — Common port misconfiguration examples (when MySQL runs on 3307 vs default 3306)  
- [`maven-pom-validation.md`](./references/maven-pom-validation.md) — Checklist for validating POM structure and avoiding XML tag mismatch errors  
