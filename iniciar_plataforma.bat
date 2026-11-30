: << 'BATCH_SCRIPT_HEADER'
@echo off
setlocal EnableDelayedExpansion

REM ============================================================================
REM   CIVICWORKS PLATFORM - SCRIPT DEFINITIVO DE INICIO LOCAL (WINDOWS CMD)
REM   Versión: 2.3 (Argentina 2026 - Con Gateway :8085)
REM ============================================================================

title CivicWorks Argentina - Panel de Control Local

set "PROJECT_ROOT=%~dp0"
if "%PROJECT_ROOT:~-1%"=="\" set "PROJECT_ROOT=%PROJECT_ROOT:~0,-1%"

:MENU
cls
echo ============================================================================
echo        CIVICWORKS PLATFORM - INICIALIZADOR LOCAL (ARGENTINA 2026)
echo ============================================================================
echo.
echo  Directorio: %PROJECT_ROOT%
echo.
echo  [1] Iniciar TODO (Docker + Backend :8081 + Gateway :8085 + Frontend Web)
echo  [2] Iniciar solo Contenedores Docker (MySQL, Redis, ES, Kafka)
echo  [3] Iniciar Backend Spring Boot (:8081)
echo  [4] Iniciar API Gateway (:8085)
echo  [5] Iniciar Frontend Flutter Web
echo  [6] Cargar / Reindexar Censo INDEC 2022 en MySQL (Python)
echo  [7] Detener Contenedores Docker
echo  [8] Salir
echo.
echo ============================================================================
set /p OPCION="Selecciona una opcion [1-8] (por defecto [1]): "

if "%OPCION%"=="" set OPCION=1
if "%OPCION%"=="1" goto INICIAR_TODO
if "%OPCION%"=="2" goto INICIAR_DOCKER
if "%OPCION%"=="3" goto INICIAR_BACKEND
if "%OPCION%"=="4" goto INICIAR_GATEWAY
if "%OPCION%"=="5" goto INICIAR_FRONTEND
if "%OPCION%"=="6" goto CARGAR_CENSO
if "%OPCION%"=="7" goto DETENER_DOCKER
if "%OPCION%"=="8" goto FIN

echo Opcion invalida.
timeout /t 2 >nul
goto MENU

:INICIAR_TODO
cls
echo ============================================================================
echo  1/4. VERIFICANDO Y LEVANTANDO SERVICIOS DOCKER...
echo ============================================================================
call :CHECK_DOCKER
if errorlevel 1 goto PAUSA_MENU

call :START_DOCKER_CONTAINERS
if errorlevel 1 goto PAUSA_MENU

echo.
echo ============================================================================
echo  2/4. LANZANDO BACKEND SPRING BOOT (Puerto 8081)...
echo ============================================================================
start "" "%PROJECT_ROOT%\scripts\run_backend.bat"

echo Esperando 5 segundos para que Backend comience a inicializar...
timeout /t 5 >nul

echo.
echo ============================================================================
echo  3/4. LANZANDO API GATEWAY (Puerto 8085)...
echo ============================================================================
start "" "%PROJECT_ROOT%\scripts\run_gateway.bat"

echo Esperando 4 segundos para que Gateway enlace en :8085...
timeout /t 4 >nul

echo.
echo ============================================================================
echo  4/4. LANZANDO FRONTEND FLUTTER (Chrome Web)...
echo ============================================================================
start "" "%PROJECT_ROOT%\scripts\run_frontend.bat"

echo.
echo ============================================================================
echo  SERVICIOS EN EJECUCION
echo ============================================================================
echo  - MySQL Database:  localhost:3307 (civicworks)
echo  - Redis Cache:     localhost:6379
echo  - Elasticsearch:   localhost:9200
echo  - Backend API:      http://localhost:8081
echo  - API Gateway:     http://localhost:8085 (punto de entrada del front)
echo  - Frontend Web:     Se abrira automaticamente en Google Chrome
echo ============================================================================
echo.
echo Las consolas de Backend, Gateway y Frontend estan abiertas en ventanas separadas.
echo Puedes presionar cualquier tecla para volver al menu.
pause >nul
goto MENU

:INICIAR_DOCKER
cls
echo ============================================================================
echo  LEVANTANDO CONTENEDORES DOCKER...
echo ============================================================================
call :CHECK_DOCKER
if errorlevel 1 goto PAUSA_MENU
call :START_DOCKER_CONTAINERS
goto PAUSA_MENU

:INICIAR_BACKEND
cls
echo ============================================================================
echo  LANZANDO BACKEND SPRING BOOT (:8081)...
echo ============================================================================
start "" "%PROJECT_ROOT%\scripts\run_backend.bat"
echo Backend lanzado en ventana separada.
goto PAUSA_MENU

:INICIAR_GATEWAY
cls
echo ============================================================================
echo  LANZANDO API GATEWAY (:8085)...
echo ============================================================================
start "" "%PROJECT_ROOT%\scripts\run_gateway.bat"
echo Gateway lanzado en ventana separada.
goto PAUSA_MENU

:INICIAR_FRONTEND
cls
echo ============================================================================
echo  LANZANDO FRONTEND FLUTTER WEB...
echo ============================================================================
start "" "%PROJECT_ROOT%\scripts\run_frontend.bat"
echo Frontend lanzado en ventana separada.
goto PAUSA_MENU

:CARGAR_CENSO
cls
echo ============================================================================
echo  CARGANDO CENSO INDEC 2022 EN MYSQL...
echo ============================================================================
cd /d "%PROJECT_ROOT%"
python load_census.py
echo.
goto PAUSA_MENU

:DETENER_DOCKER
cls
echo ============================================================================
echo  DETENIENDO CONTENEDORES DOCKER...
echo ============================================================================
cd /d "%PROJECT_ROOT%"
docker compose stop
echo Contenedores detenidos.
goto PAUSA_MENU

:CHECK_DOCKER
docker info >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Docker no esta respondiendo o Docker Desktop no esta iniciado.
    echo Intentando abrir Docker Desktop...
    if exist "%ProgramFiles%\Docker\Docker\Docker Desktop.exe" (
        start "" "%ProgramFiles%\Docker\Docker\Docker Desktop.exe"
        echo Esperando que Docker Desktop termine de iniciar...
        :WAIT_DOCKER
        timeout /t 5 >nul
        docker info >nul 2>&1
        if errorlevel 1 (
            echo Todavia esperando a Docker...
            goto WAIT_DOCKER
        )
        echo [OK] Docker conectado correctamente.
    ) else (
        echo [ERROR] No se pudo encontrar Docker Desktop. Inicialo manualmente.
        exit /b 1
    )
)
exit /b 0

:START_DOCKER_CONTAINERS
cd /d "%PROJECT_ROOT%"
echo Levantando infraestructura Docker (MySQL, Redis, Elasticsearch, Kafka)...
docker compose up -d civic-mysql civic-redis civic-elasticsearch civic-zookeeper civic-kafka
if errorlevel 1 (
    echo [ERROR] Fallo docker compose up.
    exit /b 1
)
echo [OK] Contenedores Docker activos.
exit /b 0

:PAUSA_MENU
echo.
echo Presiona cualquier tecla para volver al menu...
pause >nul
goto MENU

:FIN
exit /b 0

BATCH_SCRIPT_HEADER
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$DIR/iniciar_plataforma.sh" ]; then
    exec bash "$DIR/iniciar_plataforma.sh" "$@"
else
    exec cmd //c "$(cygpath -w "$0")" "$@"
fi
