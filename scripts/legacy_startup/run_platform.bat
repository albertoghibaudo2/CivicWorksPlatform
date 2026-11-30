@echo off
setlocal

echo [1/5] Deteniendo procesos previos (Java, Dart, Chrome)...
taskkill /F /IM java.exe /T 2>nul
taskkill /F /IM dart.exe /T 2>nul
taskkill /F /IM flutter.exe /T 2>nul
taskkill /F /IM chrome.exe /T 2>nul

echo [2/5] Verificando Infrastructure (Docker)...
cd /d "d:\Proyecto\CivicWorksPlatform"
docker-compose up -d
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: No se pudo levantar Docker. Asegurate de que Docker Desktop este corriendo.
    pause
    exit /b %ERRORLEVEL%
)

echo [3/5] Levantando Backend (Puerto 8081)...
cd /d "d:\Proyecto\CivicWorksPlatform\backend"
start /b mvn spring-boot:run
timeout /t 15

echo [4/5] Levantando Gateway (Puerto 8085)...
cd /d "d:\Proyecto\CivicWorksPlatform\gateway"
start /b mvn spring-boot:run
timeout /t 10

echo [5/5] Levantando Frontend (Puerto 8080)...
cd /d "d:\Proyecto\CivicWorksPlatform\frontend"
start /b flutter run -d chrome --web-port 8080 --web-hostname localhost

echo ======================================================
echo CivicWorks Platform se esta iniciando...
echo Frontend: http://localhost:8080
echo Gateway: http://localhost:8085
echo Backend: http://localhost:8081
echo ======================================================
echo No cierres esta ventana hasta que Chrome abra la plataforma.
pause
