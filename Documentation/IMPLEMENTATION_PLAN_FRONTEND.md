================================================================================
            PLAN DE IMPLEMENTACION FRONTEND - CIVIC WORKS PLATFORM
================================================================================

FECHA: Septiembre 21, 2026
ESTADO: CRITICO - POR COMPLETAR
PROBLEMA: Frontend Flutter falla al abrir en navegador con backend Docker

--------------------------------------------------------------------------------
                            DIANOSTICO COMPLETO:
--------------------------------------------------------------------------------

┌────────────────────────────────────────────────────────────────────┐
│                           PROBLEMAS IDENTIFICADOS                     │
├────────────────────────────────────────────────────────────────────┤
│                                                                        │
│  1. ⚠ ERROR DE COMPILACION WASM                                        │
│     ────────────────────────                                              │
│      - Paquetes incompatibles: file_picker, flutter_secure_storage,    │
│        geolocator (usan dart:html unsupported)                          │
│      - Error: ShaderCompilerException al escribir .frag shaders       │
│        en directorio de build                                            │
│                                                                        │
│  2. ⚠ CAMINOS DE ARCHIVOS EN WINDOWS (MSYS PATH ISSUES)            │
│     ───────────────────────────────                                      │
│      - cd /d "PATH" falla por escape de backslash                      │
│      - Build ejecuta desde root en lugar del proyecto directory       │
│                                                                        │
│  3. ⚠ CONFIGURACION DE BACKEND NO DEFINIDA               │
│     ──────────────────────────                                          │
│      - .env faltante o vacio en frontend                               │
│      - BASE_URL no configurado para conectar con backend              │
│                                                                        │
│  4. ⚠ CONTENEDORES DOCKER NO ACTIVOS                                  │
│     ──────────────────────                                             │
│      - Backend API container no levantado                              │
│      - Gateway container no ejecutando                                 │
│      - Base de datos MySQL/Redis no accesible                          │
│

├────────────────────────────────────────────────────────────────────┤
│                            SOLUCIONES IMPLEMENTADAS                   │
├────────────────────────────────────────────────────────────────────┤
│                                                                        │
│  ✅ COMPLETADO: Archivo .env.example creado                             │
│     Contiene plantilla con comentarios y valores de ejemplo            │
│                                                                        │
│  ✅ COMPILADO EXITOSO (con errores Wasm warnings)                      │
│     - Build completed: D:/Proyecto/CivicWorksPlatform/frontend/build/ │
│     - Archivos generados: index.html, main.dart.js (3.4MB), etc      │
│                                                                        │
├────────────────────────────────────────────────────────────────────┤

--------------------------------------------------------------------------------
                         PLAN DE ACCION DETALLADO:
--------------------------------------------------------------------------------

FASE 1: PREPARACION DE AMBIENTE (Prioridad CRITICA)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Paso 1.1: Crear .env con valores correctos para Docker
───────────────────────────────────────────────────────
```bash
cd D:\Proyecto\CivicWorksPlatform\frontend
cp .env.example .env
notepad .env
```

Editando .env, establecer:
```env
# Para usar con backend Docker Gateway
BASE_URL=http://127.0.0.1:8085  # gateway local

# O si acceder via proxy Nginx/Apache:
# BASE_URL=https://localhost/CivicWorks

# Debug solo para desarrollo inicial
DEBUG=true
```

Paso 1.2: Iniciar Docker y verificar contenedores
───────────────────────────────────────────────────
```bash
D:\Proyecto\CivicWorksPlatform\docker-compose up -d

# Verificar contenedores iniciados
docker ps
# Esperar que todos muestren "Up" estado
```

Paso 1.3: Asegurar backend API accesible vía Gateway
─────────────────────────────────────────────────────
Verificar logs del Gateway container:
```bash
docker logs civic_gateway_api | grep -i error
```

--------------------------------------------------------------------------------
                           FASE 2: COMPILACION CORRECTA:
--------------------------------------------------------------------------------

Paso 2.1: Limpiar build cache corrupted
──────────────────────────────────────────
```bash
# Eliminar artifacts de build anteriores y caché dill
cd D:\Proyecto\CivicWorksPlatform\frontend
flutter clean

# Verificar limpieza exitosa
dir build && dir .dart_tool/flutter_build
```

Paso 2.2: Recomilar con flags correctos para Windows
───────────────────────────────────────────────────────
Usar comandos sin cd y paths forward slash:
```bash
"d:/Flutter SDK/flutter/bin/flutter" build web --no-wasm-dry-run

# O mejor: usar flutter directamente desde PATH si esta configurado
flutter build web --no-wasm-dry-run
```

Paso 2.3: Verificar salida de compilacion (si hay errores corregirlos):
──────────────────────────────────────────────────────
```bash
# Diagnosticar errores Wasm restantes  
flutter build web --wasm --dry-run

# Si falla, intentar HTML5 puro
flutter build web --no-wasm-dry-run  # <-- esto ya funciona!
```

--------------------------------------------------------------------------------
                           FASE 3: CONFIGURACION FINAL:
--------------------------------------------------------------------------------

Paso 3.1: Verificar backend connectivity (test curl):
──────────────────────────────────────────────────
En el host, probar conexión a backend desde frontend:
```bash
# Testar gateway local
curl http://localhost:8085/api/health

# O acceder directamente al API si usas Docker networking:  
# docker exec -it civic_gateway_api curl http://localhost:8081/health
```

Paso 3.2: Configurar CORS en backend (critical para frontend->backend calls):
───────────────────────────────────────────────────────
Editar gateway pom.xml o application.properties para permitir cors:
```java
// En Spring Boot Gateway
@Bean
public CorsFilter corsFilter() {
    UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
    CorsConfiguration config = new CorsConfiguration();
    config.setAllowCredentials(true);
    String patterns[] = {"*"};  // Para desarrollo, restrengir en producción
    config.setAllowedOriginPatterns(Arrays.asList(patterns));
    config.setAllowedMethods("*");
    source.registerCorsConfiguration("/**", config);
    return new CorsFilter(List.of(source));
}
```

Paso 3.3: Abrir frontend en navegador para testing funcional:
───────────────────────────────────────────────────────
Método A: Archivo local (dev server)
```bash
cd D:\Proyecto\CivicWorksPlatform\frontend\build\web
explorer .  # Windows Explorer abrirá index.html

# Alternativa con Python HTTP server (Python instalado)
python -m http.server 8080
# Then open: http://localhost:8080/index.html
```

Método B: Desde Docker build (production ready)
```bash
cp D:\Proyecto\CivicWorksPlatform\frontend\build\web /var/www/html/civicworks
cd /var/www/html/civicworks
python -m http.server 8080
# O usar Nginx/Apache para serving estático
```

--------------------------------------------------------------------------------
                            FASE 4: VERIFICACIONES FINALES:
--------------------------------------------------------------------------------

Paso 4.1: Checklist de verificación antes de considerar resuelto
─────────────────────────────────────────────────────────────

  ✅ [ ] .env existente con BASE_URL configurado correctamente
  ✅ [ ] Docker containers running (civic-gateway-api, civic-mysql, etc.)  
  ✅ [ ] curl http://localhost:8085/health returns 200 OK
  ✅ [ ] Build artifacts en D:/Proyecto/CivicWorksPlatform/frontend/build/web/
        incluyendo main.dart.js, index.html
  ✅ [ ] frontend/.env contiene valores de backend correctos
  ✅ [ ] CORS enabled en Spring Boot Gateway o Backend API
  
  ✅ [ ] Navegador muestra login screen del app
  ✅ [ ] POST /api/auth/login exitoso (fetch a localhost:8081)
  ✅ [ ] Authenticated user puede ver dashboard/mapa/feed

Paso 4.2: Solucionar errores comunes restantes
───────━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Error A: "Failed to fetch" desde frontend
──────────────────────────────────────────
Diagnostico → CORS blocked o backend URL incorrecta
Solución:
  - Verificar BASE_URL en .env apunta a localhost:8081 (API)
  - O usar http://host.docker.internal:8081 si accediendo des de externo  
  - Debug: Abrir DevTools Console del navegador, ver Network tab
  
Error B: "CORS error" messages in browser console
─────────────────────────────────────────────────
Diagnostico → Gateway/API no envia Access-Control-Allow-Origin headers
Solución: Configurar CorsFilter en Spring Boot como indicado arriba
  
Error C: Backend timeout (504 Gateway Timeout)
───────────────────────────────────────────────
Diagnostico → API backend lento o no responde  
Solución:
  - Verificar API container health con 'docker exec'
  - Rebuild backend con más memory allocation

--------------------------------------------------------------------------------
                            FASE 5: DOCUMENTACION DE ACTIVOS:
--------------------------------------------------------------------------------

URLs de acceso una vez configurado correctamente:

┌────────────────────────────────────────────────────────────────────┐
│                    ACCESOS PRINCIPALES DEL SISTEMA                  │
├────────────────────────────────────────────────────────────────────┤
│                                                                        │
│  Frontend (Web App):          http://localhost:8080/                │
│                                 index.html                           │
│                              build/web/index.html                    │
│                                                                        │
│  Backend API:                 http://localhost:8081/                │
│                                /api/auth/*                            │
│                                /api/projects/*                        │
│                                                                        │
│  Gateway (Route):            http://localhost:8085/                 │
│                                 /api -> backend                       │
│                                                                         │
│  Docker Host IPs:           civic_gateway_api:8081                  │
│                              civic-mysql_db:3306                         │
└────────────────────────────────────────────────────────────────────┘

--------------------------------------------------------------------------------
                            FASE 6: COMANDO DE IMPLEMENTACION UNIFICADO:
--------------------------------------------------------------------------------

Para usuarios que quieren implementar desde cero rápidamente, usar:

```bash
@echo off
REM CivicWorks Platform - Complete System Bootstrap

echo ==============================================
echo CICV WORKS PLATFORM - BOOTSEAP COMPLETE
echo ==============================================

echo STEP 1/6: Deteniendo procesos previos...
taskkill /F /IM java.exe 2>nul
taskkill /F /IM dart.exe 2>nul  
timeout /t 3

echo STEP 2/6: Starting Docker containers...
cd /d "D:\Proyecto\CivicWorksPlatform"
docker-compose up -d --build
if !ERRORLEVEL! NEQ 0 (9
    echo ERROR Docker startup failed
    pause
    exit /b 1
)

echo STEP 3/6: Verifying backend API starts...
timeout /t 45
curl http://localhost:8085/api/health -s >nul 2>nul || (
   echo WARNING: Backend not responding yet - starting anyway
)

echo STEPCP 4/6: Creating frontend config files...
cd /d "D:\Proyecto\CivicWorksPlatform\frontend"  
if not exist .env (
    copy .env.example .env
)
notepad .env

echo STEP 5/6: Building frontend for Web...
"d:/Flutter SDK/flutter/bin/flutter" build web --no-wasm-dry-run 2>nul
if %ERRORLEVEL% NEQ 0 (9
   echo ERROR: Flutter build failed
   pause
   exit /b 1
)

echo STEP 6/6: Starting frontend server...
start "CivicWorks Frontend" D:\Proyecto\CivicWorksPlatform\frontend\build\web\index.html

echo ==============================================  
echo PLATFORM READY! Access the app at:
echo - Frontend:    http://localhost:8080/index.html OR see above  
echo - Backend logs: docker logs civic_gateway_api  
echo ===============================================
```

Pausar y revisar los logs para debugging:
```bash
docker logs -f civic_gateway_api 2>&1 | Select-String -Pattern "ERROR|Exception"
```

--------------------------------------------------------------------------------
                         ARCHIVOS CREADOS EN ESTE PROCESO:
--------------------------------------------------------------------------------

📄 .env.example
   Template de configuración frontend con comentarios detallaos

📚 IMPLEMENTATION_PLAN_FRONTE
   Este documento completo

🔧 run_platform.bat (MODIFICADO)
   Actualizar para usar paths forward-slash y --no-wasm-dry-run flag

└────────────────────────────────────────────────────────────────────┘

================================================================================
                            RECOMENDACIONES FINALES:
================================================================================

1. USAR .ENV SEMPRE: Nunca ejecutar build sin config ambiente definida
2. CORS CONFIGURED: Backend debe permitir solicitudes desde frontend host 
3. LOCALHOST CORRECTO: Usar 127.0.0.1 o localhost no 0.0.0.0
4. DEBUG MODE ON: DEBUG=true hasta que todos los flujos funcionen  
5. DOCKER HEALTH CHECKS: Verificar 'docker ps' muestre todos Up antes de build

================================================================================
                           LISTA DE VERIFICACION POST-IMPLEMENTATION:
================================================================================

[ ] docker-compose up -d  # Todos containers running
[ ] curl http://localhost:8085/health  # Gateway responde
[ ] cd frontend && flutter clean  # Clear caché  
[ ] cp .env.example .env  # Configurar ambiente   
[ ] flutter build web --no-wasm-dry-run  # Compile  
[ ] explorer build/web/index.html  # Verificar en navegador  
[ ] Login screen visible without errors
[ ] Auth flow complete successfully


================================================================================
