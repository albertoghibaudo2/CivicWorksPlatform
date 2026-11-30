@echo off
title CivicWorks - API Gateway (:8085)
pushd "%~dp0.."
cd gateway
echo ============================================================================
echo   CIVICWORKS - SPRING CLOUD API GATEWAY (Puerto 8085)
echo   Proxy inverso: /api/** -> http://localhost:8081
echo   Directorio: %CD%
echo ============================================================================
echo.
echo Iniciando Spring Cloud Gateway con Maven...
mvn spring-boot:run
echo.
echo Gateway detenido.
popd
pause
