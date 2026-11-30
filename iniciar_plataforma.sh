#!/usr/bin/env bash
# ==============================================================================
#   CIVICWORKS PLATFORM - SCRIPT PARA GIT BASH (WINDOWS 10)
#   Versión: 2.3 (Argentina 2026 - Con Gateway :8085)
#   Uso: ./iniciar_plataforma.sh
# ==============================================================================

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;90m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WIN_PROJECT_ROOT="$(cygpath -w "$SCRIPT_DIR" 2>/dev/null || pwd -W 2>/dev/null || echo "$SCRIPT_DIR")"

show_header() {
    clear
    echo -e "${CYAN}============================================================================${NC}"
    echo -e "       ${GREEN}CIVICWORKS PLATFORM - INICIALIZADOR LOCAL (GIT BASH)${NC}"
    echo -e "${CYAN}============================================================================${NC}"
    echo -e " Directorio: ${GRAY}${WIN_PROJECT_ROOT}${NC}"
    echo ""
}

check_docker() {
    echo -e "${YELLOW}[1/4] Verificando estado de Docker...${NC}"
    if ! docker info >/dev/null 2>&1; then
        echo -e "${YELLOW}Docker no responde o Docker Desktop no está iniciado.${NC}"
        DOCKER_EXE="/c/Program Files/Docker/Docker/Docker Desktop.exe"
        if [ -f "$DOCKER_EXE" ]; then
            echo -e "${CYAN}Iniciando Docker Desktop en segundo plano...${NC}"
            cmd //c start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
            echo -n "Esperando que Docker Desktop inicialice (puede tardar unos segundos)"
            while ! docker info >/dev/null 2>&1; do
                echo -n "."
                sleep 4
            done
            echo -e "\n${GREEN}[OK] Docker Desktop conectado.${NC}"
        else
            echo -e "${RED}[ERROR] No se encontró Docker Desktop. Por favor inícialo manualmente.${NC}"
            return 1
        fi
    fi

    echo -e "${CYAN}Levantando infraestructura Docker (MySQL :3307, Redis :6379, Elasticsearch :9200, Kafka :9092)...${NC}"
    cd "$SCRIPT_DIR"
    docker compose up -d civic-mysql civic-redis civic-elasticsearch civic-zookeeper civic-kafka
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}[OK] Contenedores Docker listos.${NC}"
        if ! curl -s http://localhost:9200 >/dev/null 2>&1; then
            echo -n "Esperando que Elasticsearch inicialice"
            for i in {1..8}; do
                if curl -s http://localhost:9200 >/dev/null 2>&1; then
                    break
                fi
                echo -n "."
                sleep 2
            done
            echo ""
        fi
        return 0
    else
        echo -e "${RED}[ERROR] Falló docker compose up.${NC}"
        return 1
    fi
}

start_backend() {
    echo -e "${YELLOW}[2/4] Lanzando Backend Spring Boot en :8081...${NC}"
    cmd //c start "" "${WIN_PROJECT_ROOT}\\scripts\\run_backend.bat"
}

start_gateway() {
    echo -e "${YELLOW}[3/4] Lanzando API Gateway en :8085 (Proxy a :8081)...${NC}"
    cmd //c start "" "${WIN_PROJECT_ROOT}\\scripts\\run_gateway.bat"
}

start_frontend() {
    echo -e "${YELLOW}[4/4] Lanzando Frontend Flutter Web (Chrome)...${NC}"
    cmd //c start "" "${WIN_PROJECT_ROOT}\\scripts\\run_frontend.bat"
}

run_census_load() {
    clear
    echo -e "${CYAN}============================================================================${NC}"
    echo -e "  CARGANDO CENSO INDEC 2022 EN MYSQL..."
    echo -e "${CYAN}============================================================================${NC}"
    cd "$SCRIPT_DIR"
    python load_census.py
    echo ""
    read -p "Presiona Enter para continuar..."
}

stop_docker() {
    clear
    echo -e "${YELLOW}Deteniendo contenedores Docker...${NC}"
    cd "$SCRIPT_DIR"
    docker compose stop
    echo -e "${GREEN}Contenedores detenidos.${NC}"
    read -p "Presiona Enter para continuar..."
}

while true; do
    show_header
    echo -e " ${GREEN}[1]${NC} Iniciar TODO (Docker + Backend :8081 + Gateway :8085 + Frontend Web)"
    echo -e " ${CYAN}[2]${NC} Iniciar solo Contenedores Docker (MySQL, Redis, ES, Kafka)"
    echo -e " ${CYAN}[3]${NC} Iniciar Backend Spring Boot (:8081)"
    echo -e " ${CYAN}[4]${NC} Iniciar API Gateway (:8085)"
    echo -e " ${CYAN}[5]${NC} Iniciar Frontend Flutter Web"
    echo -e " ${CYAN}[6]${NC} Cargar / Reindexar Censo INDEC 2022 en MySQL (Python)"
    echo -e " ${YELLOW}[7]${NC} Detener Contenedores Docker"
    echo -e " ${GRAY}[8]${NC} Salir"
    echo ""
    read -p "Selecciona una opción [1-8] (por defecto [1]): " OPCION
    OPCION=${OPCION:-1}

    case "$OPCION" in
        1)
            show_header
            if check_docker; then
                start_backend
                echo "Esperando 5 segundos para que Backend comience a inicializar..."
                sleep 5
                start_gateway
                echo "Esperando 4 segundos para que Gateway enlace en :8085..."
                sleep 4
                start_frontend
                echo ""
                echo -e "${GREEN}============================================================================${NC}"
                echo -e "  ✅ STACK COMPLETO EN EJECUCIÓN (Ventanas dedicadas abiertas)"
                echo -e "  • MySQL Database:  localhost:3307 (civicworks)"
                echo -e "  • Redis Cache:     localhost:6379"
                echo -e "  • Elasticsearch:   localhost:9200"
                echo -e "  • Backend API:      http://localhost:8081"
                echo -e "  • API Gateway:     http://localhost:8085 (punto de entrada del front)"
                echo -e "  • Frontend Web:     Se abrirá automáticamente en Google Chrome"
                echo -e "${GREEN}============================================================================${NC}"
            fi
            echo ""
            read -p "Presiona Enter para volver al menú..."
            ;;
        2)
            show_header
            check_docker
            read -p "Presiona Enter para volver al menú..."
            ;;
        3)
            show_header
            start_backend
            read -p "Presiona Enter para volver al menú..."
            ;;
        4)
            show_header
            start_gateway
            read -p "Presiona Enter para volver al menú..."
            ;;
        5)
            show_header
            start_frontend
            read -p "Presiona Enter para volver al menú..."
            ;;
        6)
            run_census_load
            ;;
        7)
            stop_docker
            ;;
        8)
            echo "Hasta luego."
            exit 0
            ;;
        *)
            echo -e "${RED}Opción inválida.${NC}"
            sleep 1
            ;;
    esac
done
