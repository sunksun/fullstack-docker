#!/bin/bash

##############################################################################
# Docker Compose Deployment Script
# สคริปต์สำหรับ Deploy ด้วย Docker Compose บน VPS
##############################################################################

set -e  # Exit on error

# สี ANSI
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

print_header() {
    echo -e "\n${BLUE}=========================================="
    echo -e "$1"
    echo -e "==========================================${NC}\n"
}

print_success() { echo -e "${GREEN}✅ $1${NC}"; }
print_error() { echo -e "${RED}❌ $1${NC}"; }
print_info() { echo -e "${YELLOW}ℹ️  $1${NC}"; }

##############################################################################
# ตรวจสอบว่ารันจาก directory ที่ถูกต้อง
##############################################################################

if [ ! -f "docker-compose.yml" ]; then
    print_error "docker-compose.yml not found!"
    print_info "Please run this script from the project directory"
    exit 1
fi

CURRENT_USER=$(whoami)

print_header "🚀 Docker Compose Deployment for $CURRENT_USER"

##############################################################################
# ตรวจสอบและสร้างไฟล์ .env
##############################################################################

if [ ! -f ".env" ]; then
    print_info ".env file not found. Creating from template..."

    if [ ! -f ".env.example" ]; then
        print_error ".env.example file not found!"
        exit 1
    fi

    cp .env.example .env
    print_success ".env file created from .env.example"
    echo ""
    print_info "⚠️  IMPORTANT: Please edit .env file and update:"
    print_info "   1. COMPOSE_PROJECT_NAME (must be unique)"
    print_info "   2. Ports (API_PORT, FRONTEND_PORT, PHPMYADMIN_PORT)"
    print_info "   3. Database credentials"
    echo ""
    read -p "Press Enter after you've edited .env file..."
fi

##############################################################################
# แสดงข้อมูล configuration
##############################################################################

print_info "Loading configuration from .env file..."
source .env

echo ""
echo "Configuration:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Project Name:     $COMPOSE_PROJECT_NAME"
echo "Database:         $MYSQL_DATABASE"
echo "API Port:         $API_PORT"
echo "Frontend Port:    $FRONTEND_PORT"
echo "phpMyAdmin Port:  $PHPMYADMIN_PORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

read -p "Is this configuration correct? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_info "Please edit .env file and run this script again"
    exit 0
fi

##############################################################################
# ตรวจสอบว่า Docker และ Docker Compose ติดตั้งแล้วหรือยัง
##############################################################################

print_info "Checking Docker installation..."

if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed!"
    print_info "Please install Docker first: https://docs.docker.com/engine/install/"
    exit 1
fi

# ตรวจสอบว่ามี docker compose (แบบใหม่) หรือ docker-compose (แบบเก่า)
DOCKER_COMPOSE_CMD=""
if command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE_CMD="docker-compose"
elif docker compose version &> /dev/null 2>&1; then
    DOCKER_COMPOSE_CMD="docker compose"
else
    print_error "Docker Compose is not installed!"
    print_info "Please install Docker Compose first"
    exit 1
fi

print_success "Docker is installed (using: $DOCKER_COMPOSE_CMD)"

##############################################################################
# ตรวจสอบว่า Port ว่างหรือไม่
##############################################################################

print_info "Checking if ports are available..."

check_port() {
    local port=$1
    if sudo lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        return 1  # Port is in use
    else
        return 0  # Port is free
    fi
}

PORTS_OK=true

if ! check_port $API_PORT; then
    print_error "Port $API_PORT (API) is already in use!"
    PORTS_OK=false
fi

if ! check_port $FRONTEND_PORT; then
    print_error "Port $FRONTEND_PORT (Frontend) is already in use!"
    PORTS_OK=false
fi

if ! check_port $PHPMYADMIN_PORT; then
    print_error "Port $PHPMYADMIN_PORT (phpMyAdmin) is already in use!"
    PORTS_OK=false
fi

if [ "$PORTS_OK" = false ]; then
    print_error "Some ports are already in use. Please change ports in .env file"
    exit 1
fi

print_success "All ports are available"

##############################################################################
# Stop และลบ container เก่า (ถ้ามี)
##############################################################################

print_info "Stopping old containers (if any)..."
$DOCKER_COMPOSE_CMD down --remove-orphans 2>/dev/null || true
print_success "Old containers stopped"

##############################################################################
# Build และ Start containers
##############################################################################

print_header "📦 Building and Starting Containers"

print_info "This may take a few minutes..."
$DOCKER_COMPOSE_CMD up -d --build

##############################################################################
# รอให้ services พร้อม
##############################################################################

print_info "Waiting for services to be ready..."
sleep 10

##############################################################################
# ตรวจสอบสถานะ containers
##############################################################################

print_header "📊 Container Status"
$DOCKER_COMPOSE_CMD ps

##############################################################################
# ทดสอบการทำงาน
##############################################################################

print_header "🧪 Testing Services"

# รอ API พร้อม
print_info "Waiting for API to be ready..."
for i in {1..30}; do
    if curl -s http://localhost:$API_PORT/health > /dev/null 2>&1; then
        print_success "API is responding!"
        break
    fi
    sleep 2
    if [ $i -eq 30 ]; then
        print_error "API is not responding after 60 seconds"
        print_info "Check logs: docker-compose logs api"
    fi
done

##############################################################################
# แสดงผลสรุป
##############################################################################

print_header "🎉 Deployment Completed!"

echo -e "${GREEN}All services are running!${NC}\n"

echo "🌐 Access URLs:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Frontend:     http://72.60.194.11:$FRONTEND_PORT"
echo "API:          http://72.60.194.11:$API_PORT"
echo "API Health:   http://72.60.194.11:$API_PORT/health"
echo "API Data:     http://72.60.194.11:$API_PORT/attractions"
echo "phpMyAdmin:   http://72.60.194.11:$PHPMYADMIN_PORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo "📝 Useful Commands:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "View logs:        $DOCKER_COMPOSE_CMD logs -f"
echo "View API logs:    $DOCKER_COMPOSE_CMD logs -f api"
echo "Restart all:      $DOCKER_COMPOSE_CMD restart"
echo "Stop all:         $DOCKER_COMPOSE_CMD stop"
echo "Start all:        $DOCKER_COMPOSE_CMD start"
echo "Remove all:       $DOCKER_COMPOSE_CMD down"
echo "Remove with data: $DOCKER_COMPOSE_CMD down -v"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

print_success "Deployment completed successfully! 🎊"
print_info "Open your browser: http://72.60.194.11:$FRONTEND_PORT"
