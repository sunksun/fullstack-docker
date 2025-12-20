#!/bin/bash

##############################################################################
# All-in-One Deployment Script for VPS
# สคริปต์รวมสำหรับ Deploy ทั้งหมด (Database + API + Frontend)
##############################################################################

set -e  # Exit on error

# สี ANSI สำหรับ output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function สำหรับแสดงข้อความ
print_header() {
    echo -e "\n${BLUE}=========================================="
    echo -e "$1"
    echo -e "==========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

# ตรวจสอบว่ารันจาก user ที่ถูกต้องหรือไม่
CURRENT_USER=$(whoami)
if [[ ! $CURRENT_USER =~ ^student[0-9]{2}$ ]]; then
    print_error "This script must be run by student01-student40 users"
    exit 1
fi

# แยกเลขนักศึกษาจากชื่อ user
STUDENT_NUM=$(echo $CURRENT_USER | grep -o '[0-9]\+')
API_PORT=$((3000 + $(echo $STUDENT_NUM | sed 's/^0*//')))
FRONTEND_PORT=$((4000 + $(echo $STUDENT_NUM | sed 's/^0*//')))

print_header "🚀 Full Stack Deployment for $CURRENT_USER"
echo "Student: $CURRENT_USER"
echo "API Port: $API_PORT"
echo "Frontend Port: $FRONTEND_PORT"
echo ""

# ถามผู้ใช้ว่าต้องการดำเนินการต่อหรือไม่
read -p "Continue with deployment? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_info "Deployment cancelled"
    exit 0
fi

##############################################################################
# STEP 1: Database Setup
##############################################################################

print_header "📊 STEP 1/3: Setting up Database"

DB_NAME="${CURRENT_USER}_db"
DB_USER="$CURRENT_USER"
DB_PASSWORD=$(grep -A3 "Student $STUDENT_NUM:" /home/$CURRENT_USER/db_credentials.txt | grep "Password:" | awk '{print $2}')

if [ -z "$DB_PASSWORD" ]; then
    print_error "Cannot read database password from credentials file"
    exit 1
fi

print_info "Database: $DB_NAME"
print_info "User: $DB_USER"

# กำหนดที่อยู่ไฟล์ init.sql
HOME_DIR="/home/$CURRENT_USER"
INIT_SQL="$HOME_DIR/fullstack-docker/init.sql"

if [ ! -f "$INIT_SQL" ]; then
    print_error "init.sql file not found at $INIT_SQL"
    exit 1
fi

print_info "Importing database schema and data..."
mysql -h localhost -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" < "$INIT_SQL" 2>/dev/null

if [ $? -eq 0 ]; then
    print_success "Database setup completed"
else
    print_error "Database setup failed"
    exit 1
fi

##############################################################################
# STEP 2: API Deployment
##############################################################################

print_header "🔧 STEP 2/3: Deploying API"

DEPLOY_DIR="/var/www/$CURRENT_USER"
API_DIR="$DEPLOY_DIR/01_api"

# สร้าง deploy directory
print_info "Creating deployment directories..."
sudo mkdir -p "$DEPLOY_DIR"
sudo chown $CURRENT_USER:$CURRENT_USER "$DEPLOY_DIR"

# คัดลอกไฟล์ API
print_info "Copying API files..."
mkdir -p "$API_DIR"
cp -r $HOME_DIR/fullstack-docker/01_api/* "$API_DIR/"

# สร้าง .env.local file
print_info "Creating production environment file..."
cat > "$API_DIR/.env.local" << EOF
NODE_ENV=production
PORT=$API_PORT
DB_HOST=localhost
DB_PORT=3306
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
EOF

# ติดตั้ง dependencies
print_info "Installing Node.js dependencies..."
cd "$API_DIR"
npm ci --only=production --silent

# ตรวจสอบว่ามี PM2 หรือไม่
if ! command -v pm2 &> /dev/null; then
    print_info "Installing PM2 globally..."
    npm install -g pm2 --silent
fi

# Stop กระบวนการเก่า
print_info "Stopping old API process..."
pm2 delete api-$CURRENT_USER 2>/dev/null || true

# Start API
print_info "Starting API with PM2..."
pm2 start index.js --name "api-$CURRENT_USER" --time

print_success "API deployment completed"

##############################################################################
# STEP 3: Frontend Deployment
##############################################################################

print_header "🎨 STEP 3/3: Deploying Frontend"

FRONTEND_DIR="$DEPLOY_DIR/02_frontend"

# คัดลอกไฟล์ Frontend
print_info "Copying Frontend files..."
mkdir -p "$FRONTEND_DIR"
cp -r $HOME_DIR/fullstack-docker/02_frontend/* "$FRONTEND_DIR/"

# สร้าง .env.production file
print_info "Creating production environment file..."
cat > "$FRONTEND_DIR/.env.production" << EOF
NODE_ENV=production
NEXT_TELEMETRY_DISABLED=1
API_HOST=http://72.60.194.11:$API_PORT
NEXT_PUBLIC_API_HOST=http://72.60.194.11:$API_PORT
EOF

# ติดตั้ง dependencies
print_info "Installing Node.js dependencies..."
cd "$FRONTEND_DIR"
npm ci --silent

# Build Next.js application
print_info "Building Next.js application (this may take a few minutes)..."
export API_HOST=http://72.60.194.11:$API_PORT
export NEXT_PUBLIC_API_HOST=http://72.60.194.11:$API_PORT
npm run build

# Stop กระบวนการเก่า
print_info "Stopping old Frontend process..."
pm2 delete frontend-$CURRENT_USER 2>/dev/null || true

# สร้าง PM2 ecosystem file
cat > "$FRONTEND_DIR/ecosystem.config.js" << EOF
module.exports = {
  apps: [{
    name: 'frontend-$CURRENT_USER',
    script: 'node_modules/next/dist/bin/next',
    args: 'start -p $FRONTEND_PORT',
    cwd: '$FRONTEND_DIR',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '500M',
    env: {
      NODE_ENV: 'production',
      PORT: $FRONTEND_PORT,
      NEXT_PUBLIC_API_HOST: 'http://72.60.194.11:$API_PORT'
    }
  }]
}
EOF

# Start Frontend
print_info "Starting Frontend with PM2..."
pm2 start ecosystem.config.js

# Save PM2 configuration
pm2 save

print_success "Frontend deployment completed"

##############################################################################
# Final Summary
##############################################################################

print_header "🎉 Deployment Completed Successfully!"

echo -e "${GREEN}All services are now running!${NC}\n"

echo "📋 Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Student:      $CURRENT_USER"
echo "Database:     $DB_NAME"
echo "API Port:     $API_PORT"
echo "Frontend Port: $FRONTEND_PORT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo "🌐 Access URLs:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Frontend:     http://72.60.194.11:$FRONTEND_PORT"
echo "API Health:   http://72.60.194.11:$API_PORT/health"
echo "API Data:     http://72.60.194.11:$API_PORT/attractions"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo "📊 PM2 Process Status:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
pm2 status
echo ""

echo "📝 Useful Commands:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "View logs:    pm2 logs"
echo "Restart all:  pm2 restart all"
echo "Stop all:     pm2 stop all"
echo "PM2 status:   pm2 status"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# ทดสอบ API
print_info "Testing API connection..."
sleep 3
API_TEST=$(curl -s http://localhost:$API_PORT/health || echo "failed")
if [[ $API_TEST == *"ok"* ]]; then
    print_success "API is responding correctly"
else
    print_error "API test failed - check logs with: pm2 logs api-$CURRENT_USER"
fi

echo ""
print_success "🎊 Deployment process completed!"
print_info "Open your browser and visit: http://72.60.194.11:$FRONTEND_PORT"
