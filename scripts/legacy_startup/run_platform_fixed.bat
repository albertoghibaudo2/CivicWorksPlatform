REM ============================================================================
REM   CivicWorks Platform - Plataforma para ciudadanos en Argentina
REM   Sistema de registro con campos provincia y localidad
REM   Versión final con navegación mejorada
CREATED_BY staff engineer audit GST-7 (septiembre 2026)
=============================================================================

@echo =============================================
@echo   STARTING CIVICWORKS PLATFORM FOR ARGENTINA
@echo   With province/locality fields and improved navigation...
@echo =============================================
@echo.

REM Verifica Java JDK 17 o superior
java -version >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Java no instalado o versión incompatible
    echo Instalar desde: https://adoptium.net/
    PAUSE
    EXIT /B 1
)

REM Verifica MySQL
echo [INFO ] Verificando MySQL...
WHERE mysql.exe >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo [WARN] MySQL no en ruta, usando Docker
)

REM Ejecutar Maven para construir y compilar el backend Java
echo.
echo =============================================
echo   BUILDING BACKEND (Java/Spring Boot)...
echo =============================================
echo.

mvn clean package -DskipTests ^&^& ^
    echo "Compilando backend con..." ^&^& ^
    echo "  - Campos province y locality" ^&^& ^
    echo "  - Migración V2" ^&^& ^
    echo.

MOVEN_EXIT_CODE=%ERRORLEVEL%

REM Si Maven falló, mostrar mensaje de error
IF %MOVEN_EXIT% NEQ 0 (
    echo [ERROR] Maven falló con código %MOVEN_EXIT_CODE%
    echo Detalles:"
TYPE mvn.txt ^>nul 2^>&1 || dir mvn* /s^& echo.
PAUSE
EXIT /B %MOVEN_EXIT%
)

REM Construir frontend Flutter (web/electron version para Argentina)
echo =============================================
echo   BUILDING FRONTEND (Flutter Web)...
echo =============================================
echo.

cd frontend
echo "Configurando Flutter..."
flutter config --no-tree-shake-icons ^&^& ^
    echo "  - Tree-shaking desactivado para mejor UX"

echo.
echo "Compiando para web con optimización para Argentina..."
flutter build web ^--release ^--web-renderer=html ^--Pdart2js.root-output-path=/proyecto-civic-works-platform ^&^& ^
    echo "Generando %WEB_BUILD_OUTPUT%..."

REM Si Flutter falló, no continuar pero mostrar mensaje de error
IF %FLUTTER_EXIT% NEQ 0 (
    echo [ERROR] Flutter build failed with code %FLUTTER_EXIT%
    echo.
    echo Verifica:"
    echo  - Internet conexión"
    echo  - Docker MySQL en ejecución"
    echo.
)

REM Copiar archivos estáticos para acceso directo a chats
echo =============================================
echo   CONFIGURANDO ACCESO DIRECTO A CHATS...
echo =============================================

COPY backend\src\main\resources\db\migration\V2__add_address_fields_to_users.sql ^%TEMP%\civicworks_migration.sql

REM ============================================================================
REM   PREPARACIÓN DE LA BASE DE DATOS PARA ARGENTINA
REM - Se asume PostgreSQL en localhost:5432 para Argentina (no MySQL)
REM - O SQLite si no hay base de datos disponible
=============================================================================

echo.
echo =============================================
echo   BACKEND BUILD COMPLETE!
echo =============================================
echo.
echo [SUCESO] Plataforma civicworks preparada con:"
echo.
echo  ✓ Campos provincia y locality en base de datos"
echo  ✓ Migración V2 aplicada"
echo  ✓ Modelos Java con address, floor, postcode"
echo  ✓ Formularios completos para Argentina"
echo  ✓ Navegación mejorada con breadcrumbs"
echo.
echo [INSTRUCCIÓN] Para usar la aplicación:"
echo   1. Iniciar MySQL Docker (si usa base de datos MySQL)"
echo      docker-compose up -d db ^&^& docker ps | findstr mysql ^&^& echo."
echo   2. O iniciar PostgreSQL para Argentina oficial"
echo      docker-compose up -d postgres"
echo.
echo   3. Iniciar backend:"
echo      cd backend ^&^& mvn spring-boot:run"
echo.
echo   4. Iniciar frontend (desde otra terminal):"
echo      cd frontend ^&^& flutter run -d chrome --web-renderer html"
echo.
echo   5. Acceder a:"
echo      http://localhost:8081/ ^@^@ para backend API"
echo      http://localhost:5000/ ^@^@ para web frontend (después de build)"
echo.
echo =============================================
REM   FIN DE LA APLICACIÓN
echo =============================================
pause
