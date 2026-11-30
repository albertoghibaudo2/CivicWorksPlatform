# Arquitectura Técnica — CivicWorks Argentina

**Versión:** 2.0  
**Fecha:** Noviembre 2026  
**Ámbito:** Plataforma Integral de Obras Públicas y Participación Ciudadana

---

## 1. Stack Tecnológico

| Capa | Tecnología | Detalle |
|---|---|---|
| **Frontend** | Flutter 3.x / Dart 3.x | Multiplataforma (Android, iOS, Web, Desktop), Material 3 |
| **API Gateway** | Spring Cloud Gateway (Java 17) | Puerto 8085, Rate Limiting (Redis), filtro JWT y proxy a :8081 |
| **Backend** | Spring Boot 3.1.5 (Java 17) | Puerto 8081, API RESTful, Spring Data JPA, Spring Security |
| **Base de Datos** | MySQL 8.0 | Contenedor `civic_mysql_db`, puerto 3307 |
| **Caché / Sesiones** | Redis 7.0 | Contenedor `civic_redis_db`, puerto 6379 |
| **Autenticación** | JWT (JSON Web Tokens) | Stateless con expiración y roles (CIUDADANO, EMPRESA) |
| **Infraestructura** | Docker & Docker Compose | Red `civicworksplatform_default` |

---

## 2. Diagrama de Arquitectura en Capas

```
┌─────────────────────────────────────────────────────────────┐
│                      FRONTEND FLUTTER                       │
│  - Screens (MapHomeScreen, FeedScreen, ProjectDetail, etc.) │
│  - State Management & Services (ApiService, AuthService)   │
│  - Widgets Accesibles (BreadcrumbsWidget, ChatInput, etc.) │
└──────────────────────────────┬──────────────────────────────┘
                               │ HTTPS / JSON (JWT Bearer)
                               ▼
┌─────────────────────────────────────────────────────────────┐
│                 BACKEND SPRING BOOT (REST API)              │
│  ┌───────────────────────────────────────────────────────┐  │
│  │ Controllers (AuthController, WorkController, Profile)  │  │
│  └───────────────────────────┬───────────────────────────┘  │
│                              │                              │
│  ┌───────────────────────────▼───────────────────────────┐  │
│  │ Services (PublicWorkService, AuthService, ProfileSvc) │  │
│  │ - Quórum Cívico Escalonado INDEC 2022                │  │
│  │ - Validación Fiscal CUIT (Módulo 11) y DNI           │  │
│  └───────────────────────────┬───────────────────────────┘  │
│                              │                              │
│  ┌───────────────────────────▼───────────────────────────┐  │
│  │ Repositories (Spring Data JPA / Hibernate)           │  │
│  └───────────────────────────┬───────────────────────────┘  │
└──────────────────────────────┼──────────────────────────────┘
                               │
            ┌──────────────────┴──────────────────┐
            ▼                                     ▼
┌──────────────────────┐              ┌──────────────────────┐
│     MySQL 8.0        │              │      Redis 7.0       │
│  - 2.291 Localidades │              │  - Cache transitorio │
│  - Proyectos e Hitos │              │  - Rate limiting     │
│  - Votos y Usuarios  │              │                      │
└──────────────────────┘              └──────────────────────┘
```

---

## 3. Catálogo de Endpoints Principales

| Método | Endpoint | Auth | Descripción |
|---|---|---|---|
| `POST` | `/api/auth/register` | Pública | Registro de usuarios (valida DNI o CUIT Módulo 11) |
| `POST` | `/api/auth/login` | Pública | Login, emisión de JWT |
| `GET` | `/api/works` | Pública / Opcional | Lista general de obras (retorna `ProjectDTO` enriquecido) |
| `POST` | `/api/works` | Bearer (Ciudadano) | Crear propuesta inicial de obra pública |
| `GET` | `/api/works/{id}` | Pública | Detalle de proyecto, hitos y estado |
| `GET` | `/api/works/search` | Pública | Búsqueda por texto libre, provincia o estado |
| `GET` | `/api/works/geo` | Pública | Búsqueda por cercanía / radio geográfico |
| `GET` | `/api/works/localities` | Pública | Lista de 2.291 localidades con `codgl` y población censal |
| `POST` | `/api/works/{id}/proposals` | Bearer (Empresa) | Enviar propuesta presupuestaria e hitos |
| `POST` | `/api/works/{id}/vote` | Bearer (Ciudadano) | Voto gratuito para activar o validar propuestas |
| `POST` | `/api/works/{id}/milestones/{mId}/validate` | Bearer (Ciudadano) | Voto de validación para liberar fondos de hito |
| `GET` | `/api/profile` | Bearer | Obtener perfil del usuario autenticado |
| `PUT` | `/api/profile` | Bearer | Actualizar datos personales o societarios |

---

## 4. Modelo de Datos Central

1. **`User`**: Identificador, email, password hash, rol (`ROLE_CIUDADANO`, `ROLE_EMPRESA`), DNI, CUIT, provincia, localidad, dirección, balance de billetera.
2. **`PublicWorkProject`**: Título, descripción, zona geográfica, latitud/longitud, estado (`PROPOSED`, `BIDDING`, `IN_PROGRESS`, `COMPLETED`), presupuesto objetivo, hito actual.
3. **`BudgetProposal`**: Presupuesto ofertado por empresa, desglose de hitos, votos acumulados.
4. **`ProjectMilestone`**: Orden del hito, descripción técnica, monto asignado, estado (`PENDING`, `IN_PROGRESS`, `EVIDENCE_SUBMITTED`, `VALIDATED`), URL evidencia.
5. **`LocalityDemographics`**: Código INDEC (`codgl`), provincia, departamento, municipio, población Censo 2022, unidades habitacionales.
6. **`Vote`**: Relación usuario-proyecto o usuario-hito con geofencing.

---

## 5. Algoritmo de Quórum Cívico Escalonado

En reemplazo del 5% plano, se utiliza una curva logarítmica/escalonada calibrada con las 2.291 localidades de Argentina:

```java
public long calculateTargetVotes(long population) {
    if (population <= 2000) {
        return Math.min(Math.max(5, population / 40), 100);
    } else if (population <= 20000) {
        return Math.min(Math.max(15, population / 100), 300);
    } else if (population <= 100000) {
        return Math.min(Math.max(50, population / 250), 500);
    } else if (population <= 500000) {
        return Math.min(Math.max(100, population / 600), 1000);
    } else {
        return Math.min(Math.max(250, population / 2000), 1500);
    }
}
```

---

## 6. Variables de Configuración (`application.properties`)

```properties
spring.datasource.url=jdbc:mysql://localhost:3307/civic_works_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
spring.datasource.username=root
spring.datasource.password=civicpass
spring.jpa.hibernate.ddl-auto=update
jwt.secret=civicworks_secret_key_very_long_and_secure_2026_argentina
jwt.expiration=86400000
```


---

## 7. Credenciales del Entorno y Cuentas de Prueba

### A. Infraestructura Local (Docker)

| Servicio | Host | Puerto | Base de Datos | Usuario | Contraseña |
|---|---|---|---|---|---|
| **MySQL 8.0** | `localhost` | `3307` | `civicworks` | `root` | `admin123` |
| **Redis 7.0** | `localhost` | `6379` | `0` | - | *(sin password)* |
| **Elasticsearch** | `localhost` | `9200` | - | - | *(xpack security: false)* |
| **Kafka Broker** | `localhost` | `9092` | - | - | PLAINTEXT |
| **Zookeeper** | `localhost` | `2181` | - | - | - |

---

### B. Cuentas Preconfiguradas para Pruebas (Seed Data)

Estas cuentas se encuentran activas en la base de datos `civicworks`:

#### 1. Perfil Ciudadano (Rol: `CITIZEN`)
- **Email:** `maria.fernandez@citizen.com`
- **Contraseña:** `Vecina2025!`
- **Nombre:** María Fernández
- **DNI:** `30123456`
- **Provincia:** Buenos Aires
- **Localidad:** La Plata
- **Capacidades:** Votar presupuestos, validar avances de obra, comentar y proponer obras.

#### 2. Perfil Empresa Constructora (Rol: `COMPANY`)
- **Email:** `contacto@austral.com.ar`
- **Contraseña:** `Empresa2025!`
- **Razón Social:** Constructora Austral S.A.
- **CUIT:** `30-11223344-5` (Validado con algoritmo AFIP Módulo 11)
- **Provincia:** Buenos Aires
- **Localidad:** La Plata
- **Capacidades:** Presentar ofertas presupuestarias (bidding), ejecutar hitos, solicitar redeterminación de precios.
