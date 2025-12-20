#!/bin/bash

##############################################################################
# Database Setup Script for VPS
# สคริปต์สำหรับตั้งค่า Database จาก init.sql
##############################################################################

set -e  # Exit on error

# ตรวจสอบว่ารันจาก user ที่ถูกต้องหรือไม่
CURRENT_USER=$(whoami)
if [[ ! $CURRENT_USER =~ ^student[0-9]{2}$ ]]; then
    echo "❌ Error: This script must be run by student01-student40 users"
    exit 1
fi

# แยกเลขนักศึกษาจากชื่อ user
STUDENT_NUM=$(echo $CURRENT_USER | grep -o '[0-9]\+')

echo "======================================"
echo "🗄️  Database Setup for $CURRENT_USER"
echo "======================================"

# อ่าน credentials จากไฟล์
DB_NAME="${CURRENT_USER}_db"
DB_USER="$CURRENT_USER"
DB_PASSWORD=$(grep -A3 "Student $STUDENT_NUM:" /home/$CURRENT_USER/db_credentials.txt | grep "Password:" | awk '{print $2}')

if [ -z "$DB_PASSWORD" ]; then
    echo "❌ Error: Cannot read database password from credentials file"
    exit 1
fi

echo "Database: $DB_NAME"
echo "User: $DB_USER"
echo "======================================"

# กำหนดที่อยู่ไฟล์ init.sql
HOME_DIR="/home/$CURRENT_USER"
INIT_SQL="$HOME_DIR/fullstack-docker/init.sql"

if [ ! -f "$INIT_SQL" ]; then
    echo "❌ Error: init.sql file not found at $INIT_SQL"
    exit 1
fi

echo "📄 Found init.sql file"
echo "🔧 Setting up database tables and initial data..."

# Import SQL file ไปยัง database
mysql -h localhost -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" < "$INIT_SQL"

if [ $? -eq 0 ]; then
    echo ""
    echo "======================================"
    echo "✅ Database Setup Completed!"
    echo "======================================"
    echo "Database: $DB_NAME"
    echo "Tables created: attraction"
    echo "Sample data: 12 attractions imported"
    echo ""
    echo "🔍 Verify database:"
    echo "mysql -h localhost -u $DB_USER -p$DB_PASSWORD $DB_NAME"
    echo "======================================"
else
    echo ""
    echo "❌ Error: Database setup failed"
    exit 1
fi
