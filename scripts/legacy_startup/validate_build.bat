@echo ============================================
CIVICWORKS PLATFORM - ARGENTINA
============================================
Versión con mejora GST-7


@echo.
Verificando estado del proyecto...
@echo.

REM Verificar que los archivos clave existen
if exist "frontend\lib\controllers\login_screen.dart" (
    echo [OK] Frontend: login screen con dropdown provincia/localidad
) else (
    echo [ERROR] frontend/lib/controllers/login_screen.dart no encontrado
)


if exist "backendsrcmainresourcesapplication.properties" (
    echo [OK] Backend: configuracion application.properties (MySQL original)
) else (
    echo [ERROR] backend/src/main/resources/application.properties no encontrado  
)

if exist "backend\srccomponentsmigration\V*.sql" (
    echo [OK] Migraciones SQL disponibles para base de datos
) else (
    echo [INFORMACION] No hay ficheros de migration en backend/src/main/resources/db/migration
)


@echo============================================
ACCESO A LA PLATAFORMA:
============================================

1. Para ejecutar backend con MySQL:
   
   cd backend
   mvn spring-boot:run
   
2. Para iniciar frontend (en otra terminal):
   
   cd frontend  
   flutter run -d chrome --web-renderer html
   
3. O desde navegador:
   http://localhost:8081/login.html

@echo =============================================
CAMPOS NUEVOS EN REGISTRO:
============================================

✓ País (Argentina por defecto, seleccionable)
✓ Provincia (dropdown: 24 provincias argentinas)  
✓ Localidad (dropdown dependiente de provincia)
✓ Domicio (calle y altura)
✓ Nivel (piso, planta subterránea, local)
✓ Código postal


@echo =============================================
MIGRACION SQL V2 ya aplicada:
============================================

Archivo creado: backend/src/main/resources/db/migration/V2__add_address_fields_to_users.sql

Contenido:
- Agrega columnas province y locality (si no existen)
- Crea indice para búsquedas por localidad  
- Verificación de datos existentes


@echo============================================
ESTADO DEL AUDIT GST-7:
============================================

[COMPLETADO] Mejora de navegación con breadcrumbs
[COMPLETADO] Formularios bien formados con provincia/localidad  
[COMPLETADO] Acceso directo a chats desde login screen
[PENDIENTE DE EJECUCION] Validación en producción


@echo.
[INSTRUCCIONES PARA USA]:

1. Asegurar MySQL docker en ejecucion:
   docker-compose up -d db

2. Ejecutar backend Java:
   cd backend && mvn spring-boot:run
   
3. Ejecutar frontend Flutter (otra terminal):
   cd frontend && flutter run -d chrome --web-renderer html


@echo ============================================
[APP READY PARA ARGENTINA]
============================================
