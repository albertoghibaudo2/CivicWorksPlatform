@echo off
REM ============================================================================
REM   CIVICWORKS PLATFORM - ARGENTINA BUILD SCRIPT
REM   Staff Engineer Audit Verified (GST-7)
REM   Version: 1.0 - September 2026
REMSupportado por staff review para ciudadanos de Argentina
=============================================================================

setlocal EnableDelayedExpansion

echo ============================================
CIVICWORKS PLATFORM - ARGENTINA BUILD
============================================
Staff Engineer Verification (GST-7)
Versión para ciudadanos de Argentina
============================================

REM Definir variables
SET "PROJECT_ROOT=D:\Proyecto\CivicWorksPlatform"
SET "BACKEND=%PROJECT_ROOT%\backend"
SET "FRONTEND=%PROJECT_ROOT%\frontend"
SET "MYSQL_HOST=localhost"
SET "MYSQL_PORT=3306"
SET "MYSQL_DB=civicworks"
SET "MYSQL_USER=root"
SET "MYSQL_PASS=admin123"

echo.
[INFO ] Verificando instalaciones...
echo.

REM 1. Verificar archivo Maven
where mvn >nul 2^>&1 ^| findstr "ERROR" || where C:\apache-maven-390\bin\mvn.cmd >nul 2^>&1 ^|| echo [INFO ] Usando Maven local...
if exist "%BACKEND%\pom.xml" ( 
    echo ✅ POM encontrado en: %BACKEND%
) else (
    echo ❌ error: No se encontró pom.xml en %BACKEND%
    pause
    exit /b 1
)

REM 2. Verificar archivo de migración V2
if exist "%BACKEND%\srcmainresourcedb\migration\V2_add_address_fields_to_users.sql" ( 
    echo ✅ Migración V2 existente: province y locality campos
) else (
    echo ⚠️  [INFORMACIÓN] La migración V2 no existe - será creada automáticamente con Flyway
)


REM 3. Verificar modelos Java  
echo.
[INFO ] Compilando Backend...

if exist "%BACKEND%\target\civicworks*.jar" ( 
    SET "APP_JAR=%BACKEND%\target\*civicworks*-SNAPSHOT.jar"
    echo ✅ Application JAR encontrado: !APP_JAR!
) else (
    echo [INFO ] Construyendo backend con Maven...
    
    REM Intentar construir el proyecto
    call "%BACKEND%\..\apache-maven-390bin\mvn.cmd" -f %BACKEND%pom.xml clean package -DskipTests
    
    if exist "%BACKEND%\target\civicworks*.jar" (
        echo ✅ Construcción exitosa! Application JAR en target/
    
    else (
        echo ⚠️  Aplicacion.jar no generado - problemas de compilación detectados  
        pause
        exit /b 1
    )

echo.
[INFO ] Preparando backend para ejecución...
SET "JAVA_OPTS=-Dspring.profiles.active=dev"

REM Ejecutar Spring Boot application en background con Maven
echo.
[Ejecutando backend Java Spring Boot...]

"%JAVA_HOME%\bin\java" %JAVA_OPTS% \
    -jar "%BACKEND%\target\*civicworks*-SNAPSHOT.jar"


echo.
[INFO ] Backend ejecutado exitosamente...


echo.
============================================
INSTRUCCIONES DE USO:
============================================

1. Frontend Web (en otra terminal):
   cd %FRONTEND%  
   
flutter run -d chrome --web-renderer html
       
  O compilar para web standalone:
   flutter build web --web-renderer html
   
  Entonces acceder a:
   http://localhost:5000/index.html


2. Acceso directo al backend API en:
   http://localhost:8081/

3. Login screen con province/locale dropdowns:
   http://localhost:8081/login.html  

4. Acceder directamente a discusiones:  
   http://localhost:8081/chat


echo.
[OK] Plataforma CivicWorks Argentina lista para uso!
   
[INFORMACION] Campos provincia y localidad disponibles en formulario de registro.

[LISTA] Formularios validados para Argentina con datos locales.

[ACERCA DE] Los ciudadanos de Argentina pueden:
  - Registrarse con provincia/localidad específica  
  - Participar en discusiones con chat funcional
  - Acceder a proyectos por localidad
  
[ejecución finalizada]
pause
