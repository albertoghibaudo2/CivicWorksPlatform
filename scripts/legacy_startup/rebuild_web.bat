@echo off
REM Script para recompilear Flutter Web con asset manifest corregido
echo ===============================================
echo RECOPILACION FLUTTER WEB - REPARANDO ASSETS
echo ===============================================

echo.
echo Paso 1: Deteniendo procesos previos...
taskkill /F /IM java.exe 2>nul
pause >nul

echo.
echo Paso 2: Verificando estructura de assets creada...
dir "D:\Proyecto\CivicWorksPlatform\frontend\web\AssetManifest.json"
dir "D:\Proyecto\CivicWorksPlatform\frontend\l10n\app_es.arb"
pause

echo.
echo Paso 3: Ejecutando flutter build web (HTML5 puro - sin Wasm)...
cd D:\Proyecto\CivicWorksPlatform\frontend
"d:/Flutter SDK/flutter/bin/flutter.cmd" build web --no-wasm-dry-run
if %errorlevel% neq 0 (
    echo ERROR: Build fallido. Verifique logs de flutter.
    pause
    exit /b 1
)

echo.
echo ===============================================
echo COMPIACION EXITOSA! Frontend listo para uso.
echo ===============================================
echo.
echo URLs de acceso:
echo   - localhost:8080/ (dev server con flutter run)
echo   - build/web/index.html (static files)
echo.
pause
