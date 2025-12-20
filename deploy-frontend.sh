#!/bin/bash

##############################################################################
# Frontend Deployment Script for VPS
# สคริปต์สำหรับ Deploy Frontend บน VPS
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
API_PORT=$((3000 + $(echo $STUDENT_NUM | sed 's/^0*//')))  # 3001-3040
FRONTEND_PORT=$((4000 + $(echo $STUDENT_NUM | sed 's/^0*//')))  # 4001-4040

echo "=========================================="
echo "🚀 Frontend Deployment for $CURRENT_USER"
echo "=========================================="
echo "Student: $CURRENT_USER"
echo "API Port: $API_PORT"
echo "Frontend Port: $FRONTEND_PORT"
echo "=========================================="

# กำหนด directories
HOME_DIR="/home/$CURRENT_USER"
DEPLOY_DIR="/var/www/$CURRENT_USER"
FRONTEND_DIR="$DEPLOY_DIR/02_frontend"

# สร้าง deploy directory ถ้ายังไม่มี
echo "📁 Creating deployment directories..."
sudo mkdir -p "$DEPLOY_DIR"
sudo chown $CURRENT_USER:$CURRENT_USER "$DEPLOY_DIR"

# คัดลอกไฟล์ Frontend จาก home directory
echo "📋 Copying Frontend files..."
mkdir -p "$FRONTEND_DIR"
cp -r $HOME_DIR/fullstack-docker/02_frontend/* "$FRONTEND_DIR/"

# สร้าง .env.production file
echo "⚙️  Creating production environment file..."
cat > "$FRONTEND_DIR/.env.production" << EOF
# Production Environment Configuration
NODE_ENV=production
NEXT_TELEMETRY_DISABLED=1

# API Configuration
API_HOST=http://72.60.194.11:$API_PORT
NEXT_PUBLIC_API_HOST=http://72.60.194.11:$API_PORT
EOF

echo "✅ Environment file created"

# ติดตั้ง dependencies
echo "📦 Installing Node.js dependencies..."
cd "$FRONTEND_DIR"
npm ci

# Build Next.js application
echo "🔨 Building Next.js application..."
export API_HOST=http://72.60.194.11:$API_PORT
export NEXT_PUBLIC_API_HOST=http://72.60.194.11:$API_PORT
npm run build

# ตรวจสอบว่ามี PM2 หรือไม่
if ! command -v pm2 &> /dev/null; then
    echo "📦 Installing PM2 globally..."
    npm install -g pm2
fi

# Stop กระบวนการเก่า (ถ้ามี)
echo "🛑 Stopping old Frontend process..."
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

# Start Frontend ด้วย PM2
echo "🚀 Starting Frontend with PM2..."
pm2 start ecosystem.config.js

# Save PM2 configuration
pm2 save

# ตั้งค่า PM2 startup
pm2 startup | tail -n 1 | bash || true

echo ""
echo "=========================================="
echo "✅ Frontend Deployment Completed!"
echo "=========================================="
echo "Frontend URL: http://72.60.194.11:$FRONTEND_PORT"
echo "API URL: http://72.60.194.11:$API_PORT"
echo ""
echo "📊 PM2 Status:"
pm2 status
echo ""
echo "📝 View logs: pm2 logs frontend-$CURRENT_USER"
echo "🔄 Restart: pm2 restart frontend-$CURRENT_USER"
echo "🛑 Stop: pm2 stop frontend-$CURRENT_USER"
echo "=========================================="
