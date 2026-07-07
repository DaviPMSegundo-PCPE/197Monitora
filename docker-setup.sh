#!/bin/bash

# ============================================================
# 197 MONITORA - Docker Setup Script
# ============================================================
# Script para facilitar setup e teste local com Docker Compose

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================
# FUNÇÕES
# ============================================================

print_header() {
    echo -e "\n${BLUE}════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}\n"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# ============================================================
# VERIFICAÇÕES PRÉ-REQUISITOS
# ============================================================

check_prerequisites() {
    print_header "Verificando Pré-requisitos"

    # Verificar Docker
    if ! command -v docker &> /dev/null; then
        print_error "Docker não está instalado"
        echo "  Instale em: https://docs.docker.com/get-docker/"
        exit 1
    fi
    print_success "Docker: $(docker --version)"

    # Verificar Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose não está instalado"
        echo "  Instale em: https://docs.docker.com/compose/install/"
        exit 1
    fi
    print_success "Docker Compose: $(docker-compose --version)"

    # Verificar git (opcional)
    if command -v git &> /dev/null; then
        print_success "Git: $(git --version)"
    fi
}

# ============================================================
# SETUP ENVIRONMENT
# ============================================================

setup_environment() {
    print_header "Configurando Variáveis de Ambiente"

    if [ ! -f .env.local ]; then
        print_error ".env.local não encontrado"
        echo "  Copiando de .env.local.example ou criando novo..."
        
        if [ -f .env.local.example ]; then
            cp .env.local.example .env.local
            print_success ".env.local criado de .env.local.example"
        else
            print_error "Nenhum arquivo de exemplo encontrado"
            exit 1
        fi
    else
        print_success ".env.local encontrado"
    fi

    # Gerar JWT_SECRET_KEY se não existir
    if ! grep -q "JWT_SECRET_KEY=" .env.local || grep "JWT_SECRET_KEY=your-secret" .env.local > /dev/null; then
        print_info "Gerando JWT_SECRET_KEY..."
        SECRET=$(openssl rand -hex 32)
        sed -i.bak "s/JWT_SECRET_KEY=.*/JWT_SECRET_KEY=$SECRET/" .env.local && rm -f .env.local.bak || true
        print_success "JWT_SECRET_KEY gerado"
    fi
}

# ============================================================
# BUILD IMAGES
# ============================================================

build_images() {
    print_header "Buildando Imagens Docker"

    print_info "Buildando backend..."
    docker-compose build backend

    print_info "Buildando frontend..."
    docker-compose build frontend

    print_success "Imagens buildadas com sucesso"
}

# ============================================================
# START SERVICES
# ============================================================

start_services() {
    print_header "Iniciando Serviços"

    print_info "Iniciando containers..."
    docker-compose up -d

    print_success "Containers iniciados"

    # Esperar services ficarem ready
    print_info "Aguardando services ficarem prontos..."
    sleep 5

    # Check PostgreSQL
    print_info "Aguardando PostgreSQL..."
    for i in {1..30}; do
        if docker exec monitora-postgres psql -U postgres -d monitora_dev -c "SELECT 1" > /dev/null 2>&1; then
            print_success "PostgreSQL ready"
            break
        fi
        if [ $i -eq 30 ]; then
            print_warning "PostgreSQL não respondeu no tiempo esperado"
        fi
        echo -n "."
        sleep 1
    done

    # Check Redis
    print_info "Aguardando Redis..."
    if docker exec monitora-redis redis-cli ping > /dev/null 2>&1; then
        print_success "Redis ready"
    fi

    # Check Backend
    print_info "Aguardando Backend..."
    for i in {1..30}; do
        if curl -s http://localhost:8000/health > /dev/null 2>&1; then
            print_success "Backend ready"
            break
        fi
        if [ $i -eq 30 ]; then
            print_warning "Backend não respondeu no tempo esperado"
        fi
        echo -n "."
        sleep 1
    done
}

# ============================================================
# SHOW URLS & INFO
# ============================================================

show_urls() {
    print_header "URLs de Acesso"

    echo "🎨 Frontend:"
    echo "   ${BLUE}http://localhost:5173${NC}"
    echo ""
    echo "🐍 Backend API:"
    echo "   ${BLUE}http://localhost:8000${NC}"
    echo ""
    echo "📚 API Documentation (Swagger):"
    echo "   ${BLUE}http://localhost:8000/docs${NC}"
    echo ""
    echo "📖 API Documentation (ReDoc):"
    echo "   ${BLUE}http://localhost:8000/redoc${NC}"
    echo ""
    echo "🗄️  Database Credentials:"
    echo "   Host: localhost"
    echo "   Port: 5432"
    echo "   User: postgres"
    echo "   Password: password"
    echo "   Database: monitora_dev"
    echo ""
    echo "🔴 Redis:"
    echo "   Host: localhost"
    echo "   Port: 6379"
}

# ============================================================
# SHOW COMMANDS
# ============================================================

show_commands() {
    print_header "Comandos Úteis"

    echo "📊 Ver logs de todos os containers:"
    echo "   ${BLUE}docker-compose logs -f${NC}"
    echo ""
    echo "📊 Ver logs de um serviço específico:"
    echo "   ${BLUE}docker-compose logs -f backend${NC}"
    echo ""
    echo "🔄 Reiniciar todos os serviços:"
    echo "   ${BLUE}docker-compose restart${NC}"
    echo ""
    echo "🛑 Parar todos os serviços:"
    echo "   ${BLUE}docker-compose stop${NC}"
    echo ""
    echo "🗑️  Remover todos os containers:"
    echo "   ${BLUE}docker-compose down${NC}"
    echo ""
    echo "🗑️  Remover todos os containers e volumes:"
    echo "   ${BLUE}docker-compose down -v${NC}"
    echo ""
    echo "🐚 Conectar ao banco de dados:"
    echo "   ${BLUE}docker exec -it monitora-postgres psql -U postgres -d monitora_dev${NC}"
    echo ""
    echo "💾 Fazer backup do banco:"
    echo "   ${BLUE}docker exec monitora-postgres pg_dump -U postgres monitora_dev > backup.sql${NC}"
    echo ""
    echo "🔄 Restaurar backup:"
    echo "   ${BLUE}docker exec -i monitora-postgres psql -U postgres monitora_dev < backup.sql${NC}"
}

# ============================================================
# CLEANUP
# ============================================================

cleanup() {
    print_header "Limpandoa Containers Antigos"

    if docker ps -a --format='{{.Names}}' | grep -q "monitora-"; then
        print_info "Removendo containers antigos..."
        docker-compose down --remove-orphans 2>/dev/null || true
        print_success "Containers removidos"
    else
        print_info "Nenhum container antigo encontrado"
    fi
}

# ============================================================
# MAIN FLOW
# ============================================================

main() {
    print_header "197 MONITORA - Docker Local Setup"

    # Parse arguments
    case "${1:-up}" in
        up)
            check_prerequisites
            cleanup
            setup_environment
            build_images
            start_services
            show_urls
            show_commands
            ;;
        down)
            print_header "Parando Serviços"
            docker-compose down
            print_success "Serviços parados"
            ;;
        logs)
            docker-compose logs -f "${2:-}"
            ;;
        restart)
            print_header "Reiniciando Serviços"
            docker-compose restart
            print_success "Serviços reiniciados"
            ;;
        ps)
            docker-compose ps
            ;;
        *)
            print_header "Uso"
            echo "  bash docker-setup.sh [COMMAND]"
            echo ""
            echo "Comandos disponíveis:"
            echo "  up         - Setup inicial e iniciar todos os serviços (padrão)"
            echo "  down       - Parar e remover containers"
            echo "  logs       - Ver logs em tempo real"
            echo "  restart    - Reiniciar todos os serviços"
            echo "  ps         - Mostrar status dos containers"
            echo ""
            ;;
    esac
}

# ============================================================
# EXECUTE
# ============================================================

main "$@"
