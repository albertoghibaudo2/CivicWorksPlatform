@echo off
title CivicWorks - Backend Spring Boot (:8081)
pushd "%~dp0.."
cd backend
echo ============================================================================
echo   CIVICWORKS - BACKEND SPRING BOOT (Puerto 8081)
echo   Directorio: %CD%
echo ============================================================================
echo.
echo Iniciando Spring Boot con Maven...
mvn spring-boot:run
echo.
echo Backend detenido.
popd
pause
