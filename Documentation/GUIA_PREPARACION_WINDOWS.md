# Guía Maestra de Preparación y Puesta en Marcha en Windows
### CivicWorks Platform - República Argentina (2026)

Esta guía documenta el procedimiento completo para preparar **cualquier computadora con Windows 10 o Windows 11 (64-bit)** desde cero y dejarla lista para ejecutar, compilar y probar la plataforma **CivicWorks Platform**.

---

## 🏗️ 1. Arquitectura de Servicios y Puertos Locales

CivicWorks utiliza una arquitectura moderna distribuida que corre localmente sin colisionar con otros servicios:

| Servicio | Tecnología | Puerto Local | Descripción |
| :--- | :--- | :--- | :--- |
| **Base de Datos** | MySQL 8.0 (Docker) | `localhost:3307` | Base de datos relacional principal (`civicworks`). *Nota: Usa puerto 3307 para evitar conflictos si ya tienes MySQL instalado en el 3306.* |
| **Caché & Sesión** | Redis 7.0 (Docker) | `localhost:6379` | Caché distribuido y tokens de sesión. |
| **Backend API** | Spring Boot 3.1.5 (Java 17) | `http://localhost:8081` | Lógica de negocio, licitaciones, quórums INDEC, auditoría y votos. |
| **API Gateway** | Spring Cloud Gateway | `http://localhost:8085` | Proxy inverso y punto de entrada unificado para el frontend (`/api/**`). |
| **Frontend Web** | Flutter Web (Dart) | `http://localhost:puerto_dinamico` | Aplicación web accesible que se abre automáticamente en Google Chrome. |

---

## 📋 2. Requisitos Previos del Sistema

| Herramienta | Versión Requerida | Propósito en CivicWorks |
| :--- | :--- | :--- |
| **Sistema Operativo** | Windows 10 / 11 (64-bit) | Entorno base con soporte para virtualización. |
| **Java JDK** | **Java 17 LTS** (Temurin / Microsoft) | **Obligatorio.** Spring Boot 3 no compila con Java 8 o 11. |
| **Apache Maven** | 3.8.x o 3.9.x | Gestor de dependencias y compilación de Backend y Gateway. |
| **Docker Desktop** | Versión reciente (con WSL2) | Ejecución de MySQL 8.0 y Redis en contenedores aislados. |
| **Flutter SDK** | 3.19.x o superior (Channel Stable) | Compilación y renderizado del Frontend Web. |
| **Google Chrome** | Última versión | Navegador oficial para depuración y renderizado web de Flutter. |
| **Python** | 3.10 o superior + `pip` | Indexación y carga masiva del Censo INDEC 2022 (`2.291` localidades). |
| **Git** | 2.30+ para Windows | Control de versiones y descarga de submódulos. |
| **Node.js LTS** *(Opcional)* | 18.x o superior | Herramientas de Spec-Driven Development (`@fission-ai/openspec`). |

---

## ⚡ 3. Método 1: Preparación Rápida Automatizada (Recomendado)

El repositorio incluye un asistente interactivo inteligente que diagnostica tu PC, instala lo que falte vía **WinGet**, configura las variables de entorno, levanta Docker y carga la base de datos automáticamente.

### Pasos:
1. Abre el Explorador de Archivos en la raíz del proyecto.
2. Haz doble clic sobre **`preparar_entorno_windows.bat`** (o abre PowerShell y ejecuta `.\preparar_entorno_windows.ps1`).
3. El menú principal te presentará las siguientes opciones:

```text
============================================================================
   CIVICWORKS PLATFORM - ASISTENTE DE PREPARACIÓN DE ENTORNO WINDOWS
============================================================================
 [1] Diagnóstico Completo del Sistema (Verificar herramientas instaladas)
 [2] Instalar Herramientas Faltantes Automáticamente (WinGet)
 [3] Configurar Variables de Entorno (JAVA_HOME y PATH)
 [4] Instalar Dependencias Python (pip install -r requirements.txt)
 [5] Iniciar Docker y levantar Contenedores (MySQL :3307 y Redis :6379)
 [6] Cargar Censo INDEC 2022 en Base de Datos (Python load_census.py)
 [7] Precompilar Backend, Gateway y descargar paquetes Flutter
----------------------------------------------------------------------------
 [8] PREPARACIÓN COMPLETA AUTOMÁTICA (Ejecuta pasos 3 al 7 en secuencia)
 [9] Iniciar la Plataforma Completa (Lanzar iniciar_plataforma.bat)
 [0] Salir
```

> **Consejo:** Si es la primera vez que configuras la máquina, selecciona la opción **`[1]`** para ver qué herramientas tienes y cuáles faltan, luego la opción **`[2]`** para instalarlas con WinGet, y finalmente la opción **`[8]`** para dejar la base de datos y los servicios listos con un solo clic.

---

## 🛠️ 4. Método 2: Instalación Manual Paso a Paso

Si tu equipo no cuenta con `winget` o prefieres instalar las herramientas de forma manual:

### Paso 1: Instalar Git para Windows
- Descarga el instalador oficial desde: [git-scm.com/download/win](https://git-scm.com/download/win).
- Instala con las opciones por defecto asegurando que Git esté añadido al `PATH`.

### Paso 2: Instalar Java JDK 17 y configurar `JAVA_HOME`
- Descarga **Eclipse Temurin JDK 17 (LTS)** o **Microsoft Build of OpenJDK 17**:
  - Enlace: [adoptium.net/temurin/releases/?version=17](https://adoptium.net/temurin/releases/?version=17)
- Durante la instalación, marca la casilla **"Set JAVA_HOME variable"** y **"Add to PATH"**.
- Verifica en una nueva consola de PowerShell:
  ```powershell
  java -version
  # Debe indicar: openjdk version "17.0.x" o java version "17.0.x"
  ```

### Paso 3: Instalar Apache Maven
- Descarga el binario zip de Apache Maven: [maven.apache.org/download.cgi](https://maven.apache.org/download.cgi) (archivo `apache-maven-3.9.x-bin.zip`).
- Descomprime el zip en una carpeta fija, por ejemplo: `C:\Program Files\Apache\Maven` o `C:\apache-maven-3.9.11`.
- Agrega la carpeta `bin` de Maven a las Variables de Entorno del Sistema (`Path`):
  - Ejemplo: `C:\apache-maven-3.9.11\bin`
- Verifica en PowerShell:
  ```powershell
  mvn -v
  ```

### Paso 4: Instalar Docker Desktop y Habilitar WSL2
- Descarga Docker Desktop: [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/).
- En Windows 10/11, asegúrate de tener habilitada la plataforma de máquina virtual y WSL2:
  ```powershell
  wsl --install
  ```
- Abre **Docker Desktop** y espera a que el ícono en la barra de tareas se ponga en verde ("Engine running").

### Paso 5: Instalar Flutter SDK
- Descarga el paquete estable de Flutter para Windows: [docs.flutter.dev/get-started/install/windows](https://docs.flutter.dev/get-started/install/windows/web).
- Descomprime el zip en una ruta sin espacios ni caracteres especiales, por ejemplo: `C:\src\flutter`.
- Agrega `C:\src\flutter\bin` al `Path` de tu usuario.
- Ejecuta en PowerShell:
  ```powershell
  flutter doctor
  ```

### Paso 6: Instalar Python y la Librería MySQL
- Descarga Python 3.11 o 3.12 desde [python.org](https://www.python.org/downloads/) asegurándote de marcar la casilla **"Add python.exe to PATH"**.
- Instala las dependencias del proyecto:
  ```powershell
  cd D:\TuRuta\CivicWorksPlatform
  python -m pip install -r requirements.txt
  ```

---

## 🗄️ 5. Inicialización de la Base de Datos y el Censo Nacional 2022

Una vez que Docker está activo, la base de datos se inicializa y se puebla con los datos demográficos oficiales:

1. **Levantar los Contenedores:**
   ```powershell
   docker compose up -d civic-mysql civic-redis
   ```
2. **Poblar las 2.291 Localidades del Censo INDEC:**
   ```powershell
   python load_census.py
   ```
   *Salida esperada:*
   ```text
   Reading census data from census_lookup.xlsx...
   Parsed 2291 official localities from INDEC Census 2022.
   Connected to MySQL on port 3307 successfully.
   Updating locality_demographics table with real INDEC data...
   [OK] Loaded 2291 records across 24 Argentine Provinces/Jurisdictions.
   ```

---

## 🚀 6. Lanzamiento de la Plataforma

Para arrancar toda la plataforma en tu máquina:

### Opción A (Recomendada): Lanzador Automático
Haz doble clic en **`iniciar_plataforma.bat`** o ejecuta en PowerShell:
```powershell
.\iniciar_plataforma.ps1
```
Y selecciona la opción **`[1] Iniciar TODO`**.

El inicializador abrirá 3 terminales coordinadas:
1. **Backend Spring Boot** en `http://localhost:8081`
2. **Spring Cloud Gateway** en `http://localhost:8085` (proxy de APIs `/api/**`)
3. **Frontend Flutter Web** en Google Chrome

### Opción B: Inicio Manual en Terminales Separadas
Si prefieres tener control individual:

- **Terminal 1 (Backend):**
  ```powershell
  cd backend
  mvn spring-boot:run
  ```
- **Terminal 2 (Gateway):**
  ```powershell
  cd gateway
  mvn spring-boot:run
  ```
- **Terminal 3 (Frontend):**
  ```powershell
  cd frontend
  flutter run -d chrome
  ```

---

## 🩺 7. Solución de Problemas Frecuentes en Windows

### 1. Error de Política de Ejecución en PowerShell
- **Síntoma:** `La ejecución de scripts está deshabilitada en este sistema`.
- **Solución:** Ejecuta en PowerShell como Administrador o para la sesión actual:
  ```powershell
  Set-ExecutionPolicy -Scope Process Bypass
  ```
  *(El archivo `preparar_entorno_windows.bat` ya aplica este bypass automáticamente).*

### 2. Error de Docker: `error during connect ... dockerDesktopLinuxEngine`
- **Síntoma:** Docker CLI dice que no puede conectarse al motor o demonio.
- **Solución:**
  1. Abre **Docker Desktop** desde el menú Inicio.
  2. Espera a que termine de cargar el motor de WSL2 (el icono en la bandeja del sistema debe estar en verde).
  3. Si es la primera vez que usas Docker en esa PC, reinicia la computadora para que Windows aplique la virtualización de Hyper-V/WSL2.

### 3. Conflicto de Versión de Java (ej: Java 8 o 21 en lugar de 17)
- **Síntoma:** Error de compilación en Maven: `java.lang.NoSuchFieldError` o `class file has wrong version`.
- **Solución:** Configura la variable `JAVA_HOME` apuntando al JDK 17:
  ```powershell
  [Environment]::SetEnvironmentVariable("JAVA_HOME", "C:\Program Files\Eclipse Adoptium\jdk-17.0.x", "User")
  ```

### 4. Conflicto de Puertos
- **MySQL:** CivicWorks usa intencionalmente el puerto **`3307`** para no chocar con instalaciones locales previas de MySQL o MariaDB en el puerto `3306`.
- Si los puertos `8081` o `8085` están ocupados, puedes identificar qué proceso los usa ejecutando:
  ```powershell
  Get-NetTCPConnection -LocalPort 8081, 8085 -ErrorAction SilentlyContinue
  ```

---

## ✅ 8. Checklist de Validación Final

Antes de presentar o entregar la aplicación, ejecuta la suite de verificación completa:

```powershell
# 1. Verificar Backend (60/60 tests pasados)
cd backend
mvn test

# 2. Verificar Frontend (24/24 tests pasados)
cd ..\frontend
flutter test

# 3. Analizar código estático (0 errors, 0 warnings)
flutter analyze
```

Con estos pasos, cualquier computadora con Windows queda 100% calibrada y lista para ejecutar CivicWorks Platform.
