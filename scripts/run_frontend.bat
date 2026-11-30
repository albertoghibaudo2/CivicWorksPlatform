@echo off
title CivicWorks - Frontend Flutter Web
pushd "%~dp0.."
cd frontend
echo ============================================================================
echo   CIVICWORKS - FRONTEND FLUTTER WEB
echo   Directorio: %CD%
echo ============================================================================
echo.
echo Iniciando Flutter Web en Google Chrome...
flutter run -d chrome
echo.
echo Frontend detenido.
popd
pause
