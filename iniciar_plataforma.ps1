<#
.SYNOPSIS
    Script definitivo de inicialización local para CivicWorks Platform (Argentina).
.DESCRIPTION
    Verifica Docker, levanta contenedores MySQL (3307) y Redis (6379),
    inicia el backend Spring Boot (8081), el API Gateway (8085) y el frontend Flutter Web.
#>

$ProjectRoot = $PSScriptRoot
$BackendDir  = Join-Path $ProjectRoot "backend"
$GatewayDir  = Join-Path $ProjectRoot "gateway"
$FrontendDir = Join-Path $ProjectRoot "frontend"

function Show-Header {
    Clear-Host
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host "        CIVICWORKS PLATFORM - INICIALIZADOR LOCAL (ARGENTINA 2026)" -ForegroundColor White -NoNewline
    Write-Host ""
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host " Raíz del Proyecto: $ProjectRoot" -ForegroundColor Gray
    Write-Host " Servicios: MySQL :3307 | Redis :6379 | Backend :8081 | Gateway :8085 | Web" -ForegroundColor Gray
    Write-Host ""
}

function Test-DockerRunning {
    docker info 2>&1 | Out-Null
    return ($LASTEXITCODE -eq 0)
}

function Ensure-Docker {
    Write-Host "[1/4] Verificando Docker..." -ForegroundColor Yellow
    if (-not (Test-DockerRunning)) {
        Write-Host "Docker Desktop no está corriendo. Intentando iniciarlo..." -ForegroundColor Magenta
        $dockerPath = "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe"
        if (Test-Path $dockerPath) {
            Start-Process $dockerPath
            Write-Host "Esperando inicialización del daemon de Docker..." -ForegroundColor Gray
            do {
                Start-Sleep -Seconds 4
                Write-Host "." -NoNewline -ForegroundColor Gray
            } until (Test-DockerRunning)
            Write-Host "`nDocker está activo." -ForegroundColor Green
        } else {
            Write-Warning "Docker Desktop no encontrado en la ruta por defecto. Por favor inícialo manualmente."
            return $false
        }
    }
    
    Write-Host "Levantando contenedores civic-mysql y civic-redis..." -ForegroundColor Cyan
    Set-Location $ProjectRoot
    docker compose up -d civic-mysql civic-redis
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Contenedores Docker listos (MySQL 3307 / Redis 6379)." -ForegroundColor Green
        return $true
    } else {
        Write-Error "Error al levantar docker compose."
        return $false
    }
}

function Start-Backend {
    Write-Host "[2/4] Iniciando Backend Spring Boot en :8081..." -ForegroundColor Yellow
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location '$BackendDir'; Write-Host '--- CivicWorks Backend (:8081) ---' -ForegroundColor Cyan; mvn spring-boot:run"
}

function Start-Gateway {
    Write-Host "[3/4] Iniciando Spring Cloud API Gateway en :8085..." -ForegroundColor Yellow
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location '$GatewayDir'; Write-Host '--- CivicWorks API Gateway (:8085) ---' -ForegroundColor Cyan; mvn spring-boot:run"
}

function Start-Frontend {
    Write-Host "[4/4] Iniciando Frontend Flutter Web (Chrome)..." -ForegroundColor Yellow
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location '$FrontendDir'; Write-Host '--- CivicWorks Frontend Flutter Web ---' -ForegroundColor Cyan; flutter run -d chrome"
}

function Show-Menu {
    Show-Header
    Write-Host " [1] Iniciar TODO (Docker + Backend :8081 + Gateway :8085 + Frontend Web)" -ForegroundColor Green
    Write-Host " [2] Iniciar solo Contenedores Docker (MySQL :3307 y Redis :6379)" -ForegroundColor White
    Write-Host " [3] Iniciar solo Backend Spring Boot (:8081)" -ForegroundColor White
    Write-Host " [4] Iniciar solo API Gateway (:8085)" -ForegroundColor White
    Write-Host " [5] Iniciar solo Frontend Flutter Web" -ForegroundColor White
    Write-Host " [6] Cargar / Reindexar Censo INDEC 2022 en MySQL (Python)" -ForegroundColor White
    Write-Host " [7] Detener Contenedores Docker" -ForegroundColor Yellow
    Write-Host " [8] Salir" -ForegroundColor Gray
    Write-Host ""
    $choice = Read-Host "Selecciona una opción [1-8] (Enter para opción 1)"
    if ([string]::IsNullOrWhiteSpace($choice)) { $choice = "1" }

    switch ($choice) {
        "1" {
            if (Ensure-Docker) {
                Start-Backend
                Start-Sleep -Seconds 5
                Start-Gateway
                Start-Sleep -Seconds 4
                Start-Frontend
                Write-Host "`nTodo iniciado en consolas independientes." -ForegroundColor Green
            }
            Pause
            Show-Menu
        }
        "2" {
            Ensure-Docker | Out-Null
            Pause
            Show-Menu
        }
        "3" {
            Start-Backend
            Pause
            Show-Menu
        }
        "4" {
            Start-Gateway
            Pause
            Show-Menu
        }
        "5" {
            Start-Frontend
            Pause
            Show-Menu
        }
        "6" {
            Set-Location $ProjectRoot
            python load_census.py
            Pause
            Show-Menu
        }
        "7" {
            Set-Location $ProjectRoot
            docker compose stop
            Write-Host "Contenedores detenidos." -ForegroundColor Yellow
            Pause
            Show-Menu
        }
        "8" {
            Write-Host "Hasta luego." -ForegroundColor Gray
            Exit
        }
        Default {
            Show-Menu
        }
    }
}

Show-Menu
