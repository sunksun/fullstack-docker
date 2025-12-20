#!/bin/bash

##############################################################################
# API Deployment Script for VPS
# สคริปต์สำหรับ Deploy API บน VPS
##############################################################################

set -e  # Exit on error

# ตรวจสอบว่ารันจาก user ที่ถูกต้องหรือไม่
CURRENT_USER=$(whoami)
if [[ ! $CURRENT_USER =~ ^student[0-9]{2}$ ]]; then
    echo "❌ Error: This script must be run by student01-student40 users"
    exit 1
fi

# แยกเลขนักศึกษาจากชื่อ user (เช่น student01 -> 01)
STUDENT_NUM=$(echo $CURRENT_USER | grep -o '[0-9]\+')
STUDENT_PORT=$((3000 + $(echo $STUDENT_NUM | sed 's/^0*//')))  # 3001-3040

echo "======================================"
echo "🚀 API Deployment for $CURRENT_USER"
echo "======================================"
echo "Student: $CURRENT_USER"
echo "API Port: $STUDENT_PORT"
echo "======================================"

# กำหนด directories
HOME_DIR="/home/$CURRENT_USER"
DEPLOY_DIR="/var/www/$CURRENT_USER"
API_DIR="$DEPLOY_DIR/01_api"

# สร้าง deploy directory ถ้ายังไม่มี
echo "📁 Creating deployment directories..."
sudo mkdir -p "$DEPLOY_DIR"
sudo chown $CURRENT_USER:$CURRENT_USER "$DEPLOY_DIR"

# คัดลอกไฟล์ API จาก home directory
echo "📋 Copying API files..."
mkdir -p "$API_DIR"
cp -r $HOME_DIR/fullstack-docker/01_api/* "$API_DIR/"

# สร้าง .env.local file สำหรับ production
echo "⚙️  Creating production environment file..."
cat > "$API_DIR/.env.local" << EOF
# Production Environment Configuration
NODE_ENV=production
PORT=$STUDENT_PORT

# Database Configuration (from VPS credentials)
DB_HOST=localhost
DB_PORT=3306
DB_NAME=${CURRENT_USER}_db
DB_USER=$CURRENT_USER
DB_PASSWORD=$(grep -A3 "Student $STUDENT_NUM:" /home/$CURRENT_USER/db_credentials.txt | grep "Password:" | awk '{print $2}')
EOF

echo "✅ Environment file created"

# ติดตั้ง dependencies
echo "📦 Installing Node.js dependencies..."
cd "$API_DIR"
npm ci --only=production

# ตรวจสอบว่ามี PM2 หรือไม่
if ! command -v pm2 &> /dev/null; then
    echo "📦 Installing PM2 globally..."
    npm install -g pm2
fi

# Stop กระบวนการเก่า (ถ้ามี)
echo "🛑 Stopping old API process..."
pm2 delete api-$CURRENT_USER 2>/dev/null || true

# Start API ด้วย PM2
echo "🚀 Starting API with PM2..."
pm2 start index.js --name "api-$CURRENT_USER" --time

# Save PM2 configuration
pm2 save

# ตั้งค่า PM2 startup
pm2 startup | tail -n 1 | bash || true

echo ""
echo "======================================"
echo "✅ API Deployment Completed!"
echo "======================================"
echo "API URL: http://72.60.194.11:$STUDENT_PORT"
echo "Health Check: http://72.60.194.11:$STUDENT_PORT/health"
echo "Attractions: http://72.60.194.11:$STUDENT_PORT/attractions"
echo ""
echo "📊 PM2 Status:"
pm2 status
echo ""
echo "📝 View logs: pm2 logs api-$CURRENT_USER"
echo "🔄 Restart: pm2 restart api-$CURRENT_USER"
echo "🛑 Stop: pm2 stop api-$CURRENT_USER"
echo "======================================"
