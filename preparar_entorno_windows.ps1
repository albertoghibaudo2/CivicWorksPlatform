<#
.SYNOPSIS
    Script maestro para preparar cualquier PC con Windows para CivicWorks Platform.
.DESCRIPTION
    Verifica e instala todos los prerrequisitos: Java JDK 17, Maven, Docker Desktop,
    Flutter SDK, Python 3, Git, Google Chrome, variables de entorno (JAVA_HOME, PATH),
    levanta los contenedores MySQL/Redis y puebla el Censo Nacional INDEC 2022.
#>

[CmdletBinding()]
param([switch]$DiagnosticOnly)

$ProjectRoot = $PSScriptRoot
if (-not $ProjectRoot) { $ProjectRoot = Get-Location }

# Colores y Formato
function Write-Header {
    param([string]$Title)
    Write-Host "`n============================================================================" -ForegroundColor Cyan
    Write-Host "   $Title" -ForegroundColor White
    Write-Host "============================================================================" -ForegroundColor Cyan
}

function Write-Success { param([string]$Msg) Write-Host " [OK] $Msg" -ForegroundColor Green }
function Write-Warn    { param([string]$Msg) Write-Host " [AVISO] $Msg" -ForegroundColor Yellow }
function Write-Fail    { param([string]$Msg) Write-Host " [FALTA] $Msg" -ForegroundColor Red }
function Write-Info    { param([string]$Msg) Write-Host " [INFO] $Msg" -ForegroundColor Cyan }

function Test-Admin {
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-CommandAvailable {
    param([string]$Cmd)
    return [bool](Get-Command $Cmd -ErrorAction SilentlyContinue)
}

# -----------------------------------------------------------------------------
# 1. DIAGNOSTICO DEL SISTEMA
# -----------------------------------------------------------------------------
function Invoke-Diagnostic {
    Write-Header "DIAGNOSTICO DEL SISTEMA - CIVICWORKS PLATFORM (WINDOWS)"
    Write-Host " Raiz del proyecto: $ProjectRoot" -ForegroundColor Gray
    Write-Host " Fecha: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | Usuario: $env:USERNAME" -ForegroundColor Gray
    if (Test-Admin) {
        Write-Host " Privilegios: Administrador (Elevado)" -ForegroundColor Green
    } else {
        Write-Host " Privilegios: Usuario estandar (Para instalar paquetes se requerira elevacion)" -ForegroundColor Yellow
    }
    Write-Host ""

    $allOk = $true

    # 1. WinGet
    if (Test-CommandAvailable "winget") {
        $wingetVer = (winget --version 2>&1).Trim()
        Write-Success "Windows Package Manager (winget) disponible: $wingetVer"
    } else {
        Write-Warn "winget no detectado. Las instalaciones automaticas requeriran instalacion manual."
    }

    # 2. Git
    if (Test-CommandAvailable "git") {
        $gitVer = (git --version 2>&1).Trim()
        Write-Success "Git instalado: $gitVer"
    } else {
        Write-Fail "Git no instalado. Requerido para clonar repositorios y Flutter."
        $allOk = $false
    }

    # 3. Java JDK 17
    $javaFound = $false
    if (Test-CommandAvailable "java") {
        $javaVerOutput = (java -version 2>&1 | Out-String)
        if ($javaVerOutput -match 'version "(\d+)') {
            $majorVer = [int]$matches[1]
            if ($majorVer -ge 17) {
                Write-Success "Java JDK instalado: Version $majorVer (Compatible con Spring Boot 3)"
                $javaFound = $true
            } else {
                Write-Fail "Java instalado es version $majorVer. Se REQUIERE Java 17 o superior para Spring Boot 3."
                $allOk = $false
            }
        }
    }
    if (-not $javaFound) {
        if (-not (Test-CommandAvailable "java")) {
            Write-Fail "Java JDK no detectado en PATH."
            $allOk = $false
        }
    }

    # Verificar JAVA_HOME
    $javaHome = [Environment]::GetEnvironmentVariable("JAVA_HOME", "Process")
    if (-not $javaHome) { $javaHome = [Environment]::GetEnvironmentVariable("JAVA_HOME", "User") }
    if (-not $javaHome) { $javaHome = [Environment]::GetEnvironmentVariable("JAVA_HOME", "Machine") }
    if ($javaHome -and (Test-Path $javaHome)) {
        Write-Success "JAVA_HOME configurado: $javaHome"
    } else {
        Write-Warn "JAVA_HOME no esta definido o la ruta no existe."
    }

    # 4. Apache Maven
    if (Test-CommandAvailable "mvn") {
        $mvnVer = (mvn -v 2>&1 | Select-String "Apache Maven").Line
        Write-Success "Maven instalado: $mvnVer"
    } else {
        Write-Fail "Maven (mvn) no encontrado en PATH. Requerido para compilar Backend y Gateway."
        $allOk = $false
    }

    # 5. Docker & Daemon
    if (Test-CommandAvailable "docker") {
        $dockerVer = (docker --version 2>&1).Trim()
        Write-Success "Docker CLI instalado: $dockerVer"
        docker info 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Docker Daemon en ejecucion (Listo para contenedores MySQL y Redis)."
        } else {
            Write-Warn "Docker Desktop esta instalado pero el demonio NO esta corriendo actualmente."
        }
    } else {
        Write-Fail "Docker Desktop no detectado. Requerido para MySQL (:3307) y Redis (:6379)."
        $allOk = $false
    }

    # 6. Flutter SDK
    if (Test-CommandAvailable "flutter") {
        $flutterVer = (flutter --version 2>&1 | Select-String "Flutter \d").Line
        Write-Success "Flutter SDK instalado: $flutterVer"
    } else {
        Write-Fail "Flutter SDK no encontrado en PATH. Requerido para el Frontend Web."
        $allOk = $false
    }

    # 7. Google Chrome
    $chromePaths = @(
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
        "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
    )
    $chromeFound = $false
    foreach ($p in $chromePaths) {
        if (Test-Path $p) {
            Write-Success "Google Chrome detectado en: $p"
            $chromeFound = $true
            break
        }
    }
    if (-not $chromeFound) {
        Write-Warn "Google Chrome no detectado en rutas estandar. Flutter Web lo requiere para 'flutter run -d chrome'."
    }

    # 8. Python & Dependencias
    if (Test-CommandAvailable "python") {
        $pyVer = (python --version 2>&1).Trim()
        Write-Success "Python instalado: $pyVer"
        python -c "import mysql.connector" 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Libreria [mysql-connector-python] instalada y lista para cargar Censo INDEC 2022."
        } else {
            Write-Warn "Falta libreria [mysql-connector-python]. Ejecuta: pip install -r requirements.txt"
        }
    } else {
        Write-Fail "Python no detectado en PATH. Requerido para scripts de indexacion del Censo 2022."
        $allOk = $false
    }

    # 9. Node.js & npm (Opcional / OpenSpec)
    if (Test-CommandAvailable "node") {
        $nodeVer = (node --version 2>&1).Trim()
        Write-Success "Node.js instalado: $nodeVer (Listo para OpenSpec CLI y tooling)"
    } else {
        Write-Info "Node.js no detectado (opcional para tooling y CLI de OpenSpec)."
    }

    Write-Host ""
    if ($allOk) {
        Write-Host ">> FELICITACIONES! Todos los prerrequisitos clave estan instalados y listos." -ForegroundColor Green
    } else {
        Write-Host ">> Hay componentes faltantes. Puedes usar la opcion [2] para instalarlos con WinGet." -ForegroundColor Yellow
    }
    Write-Host ""
}

# -----------------------------------------------------------------------------
# 2. INSTALACION AUTOMATICA DE PRERREQUISITOS CON WINGET Y DESCARGA
# -----------------------------------------------------------------------------
function Install-Prerequisites {
    Write-Header "INSTALACION AUTOMATICA DE PRERREQUISITOS CON WINGET"
    if (-not (Test-CommandAvailable "winget")) {
        Write-Error "WinGet no esta disponible en este sistema. Por favor instala las herramientas manualmente siguiendo la GUIA_PREPARACION_WINDOWS.md."
        return
    }

    Write-Host "Selecciona los componentes a instalar:" -ForegroundColor Cyan
    Write-Host " [1] Instalar TODO lo recomendado (Java 17, Maven, Docker, Python 3, Chrome, Git)" -ForegroundColor Green
    Write-Host " [2] Instalar solo Java JDK 17 (Eclipse Temurin 17)" -ForegroundColor White
    Write-Host " [3] Instalar solo Apache Maven 3.9" -ForegroundColor White
    Write-Host " [4] Instalar solo Docker Desktop" -ForegroundColor White
    Write-Host " [5] Instalar solo Python 3.11" -ForegroundColor White
    Write-Host " [6] Instalar solo Google Chrome" -ForegroundColor White
    Write-Host " [7] Instalar solo Git" -ForegroundColor White
    Write-Host " [0] Volver al menu principal" -ForegroundColor Gray
    Write-Host ""
    $opt = Read-Host "Opcion"

    switch ($opt) {
        "1" {
            Install-Package "EclipseAdoptium.Temurin.17.JDK" "Java JDK 17 (Temurin)"
            Install-MavenManual
            Install-Package "Docker.DockerDesktop" "Docker Desktop"
            Install-Package "Python.Python.3.11" "Python 3.11"
            Install-Package "Google.Chrome" "Google Chrome"
            Install-Package "Git.Git" "Git"
            Install-Package "OpenJS.NodeJS.LTS" "Node.js LTS"
        }
        "2" { Install-Package "EclipseAdoptium.Temurin.17.JDK" "Java JDK 17" }
        "3" { Install-MavenManual }
        "4" { Install-Package "Docker.DockerDesktop" "Docker Desktop" }
        "5" { Install-Package "Python.Python.3.11" "Python 3.11" }
        "6" { Install-Package "Google.Chrome" "Google Chrome" }
        "7" { Install-Package "Git.Git" "Git" }
        Default { return }
    }

    Write-Host "`nInstalacion finalizada. Nota: Tras instalar Docker o Git puede ser necesario reiniciar la terminal." -ForegroundColor Yellow
}

function Install-Package {
    param([string]$Id, [string]$Name)
    Write-Host "`nInstalando $Name via winget ($Id)..." -ForegroundColor Cyan
    winget install -e --id $Id --accept-package-agreements --accept-source-agreements --silent
    if ($LASTEXITCODE -eq 0) {
        Write-Success "$Name instalado correctamente."
    } else {
        Write-Warn "WinGet devolvio codigo $LASTEXITCODE para $Name. Si ya estaba instalado, puede ser normal."
    }
}

function Install-MavenManual {
    Write-Host "`nInstalando Apache Maven..." -ForegroundColor Cyan
    if (Test-CommandAvailable "mvn") {
        Write-Success "Maven ya esta instalado en el sistema."
        return
    }

    $mvnInstallDir = "$env:LOCALAPPDATA\Programs\Apache\Maven"
    $mvnZip = "$env:TEMP\apache-maven-3.9.6-bin.zip"
    $mvnUrl = "https://archive.apache.org/dist/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.zip"

    try {
        Write-Info "Descargando Apache Maven 3.9.6..."
        Invoke-WebRequest -Uri $mvnUrl -OutFile $mvnZip -UseBasicParsing
        Write-Info "Extrayendo en $mvnInstallDir..."
        if (-not (Test-Path $mvnInstallDir)) { New-Item -ItemType Directory -Path $mvnInstallDir -Force | Out-Null }
        Expand-Archive -Path $mvnZip -DestinationPath $mvnInstallDir -Force
        
        $extractedFolder = Get-ChildItem -Path $mvnInstallDir -Directory | Where-Object { $_.Name -like "apache-maven*" } | Select-Object -First 1
        if ($extractedFolder) {
            $binPath = Join-Path $extractedFolder.FullName "bin"
            Add-PathToUser $binPath
            Write-Success "Maven instalado en $($extractedFolder.FullName) y anadido a PATH."
        }
    } catch {
        Write-Fail "No se pudo descargar automaticamente Maven: $_"
        Write-Info "Descargalo manualmente de https://maven.apache.org/download.cgi y agregalo al PATH."
    } finally {
        if (Test-Path $mvnZip) { Remove-Item $mvnZip -Force -ErrorAction SilentlyContinue }
    }
}

function Add-PathToUser {
    param([string]$NewPath)
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath -split ';' -notcontains $NewPath) {
        $updatedPath = "$userPath;$NewPath"
        [Environment]::SetEnvironmentVariable("Path", $updatedPath, "User")
        $env:Path = "$env:Path;$NewPath"
        Write-Success "PATH actualizado con: $NewPath"
    }
}

# -----------------------------------------------------------------------------
# 3. CONFIGURAR VARIABLES DE ENTORNO (JAVA_HOME, PATH)
# -----------------------------------------------------------------------------
function Configure-EnvironmentVariables {
    Write-Header "CONFIGURAR VARIABLES DE ENTORNO (JAVA_HOME, PATH)"
    
    # 1. Buscar JDK 17 en rutas tipicas
    $candidateJdkPaths = @(
        "C:\Program Files\Java\jdk-17*",
        "C:\Program Files\Eclipse Adoptium\jdk-17*",
        "C:\Program Files\Microsoft\jdk-17*",
        "C:\Program Files\BellSoft\LibericaJDK-17*",
        "C:\Program Files\Amazon Corretto\jdk17*"
    )
    
    $detectedJdk = $null
    foreach ($pattern in $candidateJdkPaths) {
        $found = Get-Item -Path $pattern -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found -and (Test-Path (Join-Path $found.FullName "bin\java.exe"))) {
            $detectedJdk = $found.FullName
            break
        }
    }

    if ($detectedJdk) {
        Write-Success "JDK 17 detectado en: $detectedJdk"
        [Environment]::SetEnvironmentVariable("JAVA_HOME", $detectedJdk, "User")
        $env:JAVA_HOME = $detectedJdk
        Write-Success "JAVA_HOME de Usuario configurado a: $detectedJdk"
        Add-PathToUser "$detectedJdk\bin"
    } else {
        $currentJavaHome = [Environment]::GetEnvironmentVariable("JAVA_HOME", "User")
        if ($currentJavaHome) {
            Write-Info "JAVA_HOME actual: $currentJavaHome"
        } else {
            Write-Warn "No se encontro automaticamente una carpeta JDK 17 estandar en C:\Program Files."
            $manual = Read-Host "Si conoces la ruta del JDK 17, escribela aqui (o presiona Enter para omitir)"
            if ($manual -and (Test-Path $manual)) {
                [Environment]::SetEnvironmentVariable("JAVA_HOME", $manual, "User")
                $env:JAVA_HOME = $manual
                Add-PathToUser "$manual\bin"
                Write-Success "JAVA_HOME configurado manualmente a: $manual"
            }
        }
    }
}

# -----------------------------------------------------------------------------
# 4. INSTALAR DEPENDENCIAS PYTHON
# -----------------------------------------------------------------------------
function Install-PythonDeps {
    Write-Header "INSTALANDO DEPENDENCIAS PYTHON (requirements.txt)"
    if (-not (Test-CommandAvailable "python")) {
        Write-Fail "Python no esta instalado. Instalalo primero con la opcion [2]."
        return
    }

    Set-Location $ProjectRoot
    Write-Info "Ejecutando: python -m pip install -r requirements.txt..."
    python -m pip install -r requirements.txt
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Dependencias Python instaladas correctamente (mysql-connector-python lista)."
    } else {
        Write-Fail "Fallo al instalar dependencias Python."
    }
}

# -----------------------------------------------------------------------------
# 5. INICIAR DOCKER Y CONTENEDORES
# -----------------------------------------------------------------------------
function Start-DockerServices {
    Write-Header "INICIANDO SERVICIOS DOCKER (MySQL :3307 y Redis :6379)"
    if (-not (Test-CommandAvailable "docker")) {
        Write-Fail "Docker no esta instalado en este equipo."
        return $false
    }

    docker info 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Warn "Docker Desktop no esta corriendo. Intentando iniciarlo..."
        $dockerExe = "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe"
        if (Test-Path $dockerExe) {
            Start-Process $dockerExe
            Write-Info "Esperando inicializacion del daemon de Docker..."
            $maxWait = 60
            $waited = 0
            while ($waited -lt $maxWait) {
                Start-Sleep -Seconds 3
                $waited += 3
                Write-Host "." -NoNewline -ForegroundColor Gray
                docker info 2>&1 | Out-Null
                if ($LASTEXITCODE -eq 0) { break }
            }
            Write-Host ""
            if ($LASTEXITCODE -ne 0) {
                Write-Fail "Docker demoro demasiado en iniciar. Por favor abrelo manualmente y vuelve a intentar."
                return $false
            }
            Write-Success "Docker Daemon iniciado correctamente."
        } else {
            Write-Fail "No se encontro el ejecutable de Docker Desktop en $dockerExe."
            return $false
        }
    }

    Set-Location $ProjectRoot
    Write-Info "Ejecutando: docker compose up -d civic-mysql civic-redis..."
    docker compose up -d civic-mysql civic-redis
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Contenedores civic-mysql y civic-redis levantados."
        Write-Info "Esperando a que MySQL responda en localhost:3307..."
        $ready = $false
        for ($i = 0; $i -lt 15; $i++) {
            Start-Sleep -Seconds 2
            $test = Test-NetConnection -ComputerName localhost -Port 3307 -WarningAction SilentlyContinue
            if ($test.TcpTestSucceeded) {
                $ready = $true
                break
            }
            Write-Host "." -NoNewline -ForegroundColor Gray
        }
        Write-Host ""
        if ($ready) {
            Write-Success "MySQL esta escuchando activamente en el puerto 3307."
            return $true
        } else {
            Write-Warn "El puerto 3307 aun no responde. Puede que MySQL tarde unos segundos mas en inicializar."
            return $true
        }
    } else {
        Write-Fail "Fallo docker compose up."
        return $false
    }
}

# -----------------------------------------------------------------------------
# 6. CARGAR BASE DE DATOS Y CENSO INDEC 2022
# -----------------------------------------------------------------------------
function Load-DatabaseCensus {
    Write-Header "POBLANDO BASE DE DATOS - CENSO INDEC 2022 (2.291 LOCALIDADES)"
    if (-not (Test-CommandAvailable "python")) {
        Write-Fail "Python no esta disponible."
        return
    }

    Set-Location $ProjectRoot
    if (-not (Test-Path "census_lookup.xlsx")) {
        Write-Fail "No se encontro el archivo census_lookup.xlsx en la raiz del proyecto."
        return
    }

    Write-Info "Ejecutando: python load_census.py..."
    python load_census.py
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Censo Nacional INDEC 2022 cargado exitosamente en MySQL (civicworks)."
    } else {
        Write-Fail "Error al ejecutar python load_census.py. Asegurate de que Docker MySQL (puerto 3307) este arriba."
    }
}

# -----------------------------------------------------------------------------
# 7. PRECOMPILAR BACKEND Y DEPENDENCIAS FLUTTER
# -----------------------------------------------------------------------------
function Precompile-Project {
    Write-Header "PRECOMPILACION Y DESCARGA DE DEPENDENCIAS (MAVEN + FLUTTER)"
    
    # Backend
    if (Test-CommandAvailable "mvn") {
        Write-Info "Descargando dependencias y compilando Backend..."
        Set-Location "$ProjectRoot\backend"
        mvn test-compile -DskipTests
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Backend compilado exitosamente."
        } else {
            Write-Warn "Fallo parcial en compilacion de Backend (puede requerir conexion a internet)."
        }

        Write-Info "Descargando dependencias y compilando API Gateway..."
        Set-Location "$ProjectRoot\gateway"
        mvn test-compile -DskipTests
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Gateway compilado exitosamente."
        }
    } else {
        Write-Warn "Maven no esta disponible en PATH. Se omitio la precompilacion Java."
    }

    # Frontend
    if (Test-CommandAvailable "flutter") {
        Write-Info "Descargando paquetes Flutter (flutter pub get)..."
        Set-Location "$ProjectRoot\frontend"
        flutter pub get
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Dependencias de Flutter descargadas correctamente."
        }
    } else {
        Write-Warn "Flutter SDK no esta disponible en PATH. Se omitio [flutter pub get]."
    }
    Set-Location $ProjectRoot
}

# -----------------------------------------------------------------------------
# MENU PRINCIPAL
# -----------------------------------------------------------------------------
function Show-MainMenu {
    Clear-Host
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host "   CIVICWORKS PLATFORM - ASISTENTE DE PREPARACION DE ENTORNO WINDOWS" -ForegroundColor White
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host " Raiz del proyecto: $ProjectRoot" -ForegroundColor Gray
    Write-Host ""
    Write-Host " [1] Diagnostico Completo del Sistema (Verificar herramientas instaladas)" -ForegroundColor Green
    Write-Host " [2] Instalar Herramientas Faltantes Automaticamente (WinGet)" -ForegroundColor White
    Write-Host " [3] Configurar Variables de Entorno (JAVA_HOME y PATH)" -ForegroundColor White
    Write-Host " [4] Instalar Dependencias Python (pip install -r requirements.txt)" -ForegroundColor White
    Write-Host " [5] Iniciar Docker y levantar Contenedores (MySQL :3307 y Redis :6379)" -ForegroundColor White
    Write-Host " [6] Cargar Censo INDEC 2022 en Base de Datos (Python load_census.py)" -ForegroundColor White
    Write-Host " [7] Precompilar Backend, Gateway y descargar paquetes Flutter" -ForegroundColor White
    Write-Host "----------------------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host " [8] PREPARACION COMPLETA AUTOMATICA (Ejecuta pasos 3 al 7 en secuencia)" -ForegroundColor Yellow
    Write-Host " [9] Iniciar la Plataforma Completa (Lanzar iniciar_plataforma.bat)" -ForegroundColor Cyan
    Write-Host " [0] Salir" -ForegroundColor Gray
    Write-Host ""
    $choice = Read-Host "Selecciona una opcion [0-9] (Enter para diagnostico [1])"
    if ([string]::IsNullOrWhiteSpace($choice)) { $choice = "1" }

    switch ($choice) {
        "1" { Invoke-Diagnostic; Pause; Show-MainMenu }
        "2" { Install-Prerequisites; Pause; Show-MainMenu }
        "3" { Configure-EnvironmentVariables; Pause; Show-MainMenu }
        "4" { Install-PythonDeps; Pause; Show-MainMenu }
        "5" { Start-DockerServices | Out-Null; Pause; Show-MainMenu }
        "6" { Load-DatabaseCensus; Pause; Show-MainMenu }
        "7" { Precompile-Project; Pause; Show-MainMenu }
        "8" {
            Configure-EnvironmentVariables
            Install-PythonDeps
            if (Start-DockerServices) {
                Load-DatabaseCensus
                Precompile-Project
                Write-Host "`n>> ENTORNO 100% PREPARADO PARA EJECUTAR CIVICWORKS!" -ForegroundColor Green
            }
            Pause
            if ($DiagnosticOnly) { Invoke-Diagnostic } else { Show-MainMenu }
        }
        "9" {
            Set-Location $ProjectRoot
            if (Test-Path "iniciar_plataforma.bat") {
                Start-Process "$ProjectRoot\iniciar_plataforma.bat"
            } elseif (Test-Path "iniciar_plataforma.ps1") {
                & "$ProjectRoot\iniciar_plataforma.ps1"
            }
            Exit
        }
        "0" { Exit }
        Default { Show-MainMenu }
    }
}

if ($DiagnosticOnly) { Invoke-Diagnostic } else { Show-MainMenu }
