# Plan de Corrección de Credenciales y Despliegue de CivicWorks Platform

Se detectó una inconsistencia entre los archivos de configuración (`.env`, `docker-compose.yml`, `application.properties`, y scripts en Python) respecto a la contraseña de MySQL (`rootpassword` vs `admin123`) y el nombre de la base de datos (`civic_works_db` vs `civicworks`). Esto provocó que al ejecutar `run_platform.bat`, Docker iniciara MySQL con credenciales diferentes a las que Spring Boot backend intentaba usar para conectarse, resultando en un fallo de autenticación de base de datos.

## Proposed Changes

### Configuration & Infrastructure

#### [MODIFY] [.env](file:///D:/Proyecto/CivicWorksPlatform/.env)
- Estandarizar la contraseña de MySQL a `admin123`.
- Estandarizar el nombre de la base de datos a `civicworks`.
- Agregar variable por defecto para `JWT_SECRET`.

#### [MODIFY] [application.properties](file:///D:/Proyecto/CivicWorksPlatform/backend/src/main/resources/application.properties)
- Confirmar conexión JDBC a `jdbc:mysql://localhost:3307/civicworks`.
- Confirmar usuario `root` y clave `admin123`.
- Añadir fallback para `jwt.secret`.

#### [MODIFY] [application.yml](file:///D:/Proyecto/CivicWorksPlatform/gateway/src/main/resources/application.yml)
- Configurar fallback para `jwt.secret` para evitar errores al iniciar Spring Cloud Gateway si la variable de entorno no está seteada.

#### [MODIFY] [load_census.py](file:///D:/Proyecto/CivicWorksPlatform/load_census.py)
#### [MODIFY] [list_dbs.py](file:///D:/Proyecto/CivicWorksPlatform/list_dbs.py)
#### [MODIFY] [list_tables.py](file:///D:/Proyecto/CivicWorksPlatform/list_tables.py)
- Actualizar las credenciales de MySQL a `password="admin123"` y `database="civicworks"`.

---

### Deployment & Verification Operations

1. **Reinicio de Volúmenes y Contenedores Docker**:
   - Detener los contenedores actuales y eliminar los volúmenes antiguos de MySQL (`docker-compose down -v`).
   - Volver a iniciar la infraestructura con `docker-compose up -d` para que MySQL se inicialice limpiamente con el usuario `root`, la contraseña `admin123` y la base de datos `civicworks`.

2. **Carga Inicial de Datos (Censo)**:
   - Ejecutar `python load_census.py census_2022_municipalities.csv` para popular los datos de localidades en MySQL.

3. **Inicio y Verificación de Servicios**:
   - Iniciar Backend (`backend` en puerto 8081).
   - Iniciar API Gateway (`gateway` en puerto 8085).
   - Iniciar Frontend (`frontend` Flutter Web en puerto 8080).
   - Verificar respuesta HTTP en `http://localhost:8080` (Frontend), `http://localhost:8085` (Gateway) y `http://localhost:8081/actuator/health` o endpoints de API.

## Verification Plan

### Automated Verification
- Comprobar que `docker-compose ps` muestra los contenedores `civic_mysql_db`, `civic_redis_db`, `civic_elasticsearch`, `civic_kafka`, `civic_zookeeper` en estado UP / Healthy.
- Ejecutar `python list_tables.py` para verificar que la base de datos `civicworks` fue creada y las migraciones de Flyway se aplicaron correctamente.
- Comprobar endpoints de API mediante solicitudes HTTP (curl / python requests).

### Manual Verification
- Verificar en el navegador la apertura y renderizado del Frontend en `http://localhost:8080`.
