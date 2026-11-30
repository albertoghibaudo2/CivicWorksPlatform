@echo off
title CivicWorks Platform - Preparacion de Entorno Windows
pushd "%~dp0"

echo ============================================================================
echo   CIVICWORKS PLATFORM - ASISTENTE DE INSTALACION Y PREPARACION WINDOWS
echo   Directorio: %CD%
echo ============================================================================
echo.
echo Iniciando asistente en PowerShell...

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0preparar_entorno_windows.ps1"

popd
pause
