# 🎓 คู่มือ Workshop - Deploy Fullstack App ด้วย Docker

## 📋 ข้อมูล VPS และการจัดสรร Port

**VPS Information:**
- IP Address: `72.60.194.11`
- OS: Ubuntu 24.04 LTS

**Port Allocation:**

| Student | API Port | Frontend Port | phpMyAdmin Port |
|---------|----------|---------------|-----------------|
| student01 | 3001 | 4001 | 8001 |
| student02 | 3002 | 4002 | 8002 |
| student03 | 3003 | 4003 | 8003 |
| student04 | 3004 | 4004 | 8004 |
| student05 | 3005 | 4005 | 8005 |
| ... | ... | ... | ... |
| student40 | 3040 | 4040 | 8040 |

---

## 🚀 ขั้นตอนการ Deploy (สำหรับนักศึกษา)

### ขั้นตอนที่ 1: เชื่อมต่อ SSH เข้า VPS

```bash
ssh student01@72.60.194.11
```

> ⚠️ เปลี่ยน `student01` เป็น username ของคุณ

ใส่รหัสผ่านที่ได้รับจากอาจารย์

---

### ขั้นตอนที่ 2: Clone โปรเจค

```bash
# Clone จาก GitHub
git clone https://github.com/sunksun/fullstack-docker.git

# เข้าสู่ directory
cd fullstack-docker

# ตรวจสอบไฟล์
ls -la
```

คุณจะเห็นไฟล์:
```
01_api/              # Backend API
02_frontend/         # Frontend Next.js
docker-compose.yml   # Docker configuration
.env.example         # Template สำหรับ config
deploy-docker.sh     # สคริปต์ deploy
init.sql             # Database schema
```

---

### ขั้นตอนที่ 3: สร้างไฟล์ .env

คัดลอกจาก template:

```bash
cp .env.example .env
```

แก้ไขไฟล์ `.env` ให้ตรงกับหมายเลขของคุณ:

```bash
nano .env
```

**สำหรับ student01:**
```env
COMPOSE_PROJECT_NAME=student01

MYSQL_ROOT_PASSWORD=rootpassword
MYSQL_DATABASE=student01_db
MYSQL_USER=student01
MYSQL_PASSWORD=student01_password

API_PORT=3001
FRONTEND_PORT=4001
PHPMYADMIN_PORT=8001
```

**สำหรับ student02:**
```env
COMPOSE_PROJECT_NAME=student02

MYSQL_ROOT_PASSWORD=rootpassword
MYSQL_DATABASE=student02_db
MYSQL_USER=student02
MYSQL_PASSWORD=student02_password

API_PORT=3002
FRONTEND_PORT=4002
PHPMYADMIN_PORT=8002
```

> ⚠️ **สำคัญมาก:**
> - `COMPOSE_PROJECT_NAME` ต้องไม่ซ้ำกับนักศึกษาคนอื่น
> - Port ทั้ง 3 ตัวต้องไม่ซ้ำกับนักศึกษาคนอื่น

กด `Ctrl+X` แล้ว `Y` แล้ว `Enter` เพื่อบันทึก

---

### ขั้นตอนที่ 4: Deploy ด้วย Script

```bash
# ให้สิทธิ์ execute script
chmod +x deploy-docker.sh

# รัน deployment script
./deploy-docker.sh
```

สคริปต์จะ:
1. ✅ ตรวจสอบไฟล์ .env
2. ✅ แสดง configuration และถามยืนยัน
3. ✅ ตรวจสอบว่า Docker ติดตั้งแล้ว
4. ✅ ตรวจสอบว่า Port ว่างหรือไม่
5. ✅ Build และ Start containers ทั้งหมด (MySQL, API, Frontend, phpMyAdmin)
6. ✅ ทดสอบการทำงานของ API
7. ✅ แสดง URL ที่เข้าถึงได้

---

### ขั้นตอนที่ 5: ทดสอบการทำงาน

**ทดสอบ API:**

```bash
# Health check
curl http://localhost:3001/health

# ดูข้อมูล attractions
curl http://localhost:3001/attractions
```

> เปลี่ยน `3001` เป็น API_PORT ของคุณ

**เปิดในเบราว์เซอร์:**

- **Frontend:** `http://72.60.194.11:4001` (เปลี่ยน 4001 เป็น FRONTEND_PORT ของคุณ)
- **API:** `http://72.60.194.11:3001/attractions` (เปลี่ยน 3001 เป็น API_PORT ของคุณ)
- **phpMyAdmin:** `http://72.60.194.11:8001` (เปลี่ยน 8001 เป็น PHPMYADMIN_PORT ของคุณ)

---

## 🔧 คำสั่งที่ใช้บ่อย

### ดูสถานะ Containers

```bash
cd ~/fullstack-docker
docker-compose ps
```

### ดู Logs

```bash
# ดู logs ทั้งหมด
docker-compose logs -f

# ดู logs เฉพาะ API
docker-compose logs -f api

# ดู logs เฉพาะ Frontend
docker-compose logs -f frontend

# ดู logs เฉพาะ MySQL
docker-compose logs -f mysql
```

### Restart Services

```bash
# Restart ทั้งหมด
docker-compose restart

# Restart เฉพาะ API
docker-compose restart api

# Restart เฉพาะ Frontend
docker-compose restart frontend
```

### Stop/Start

```bash
# Stop ทั้งหมด
docker-compose stop

# Start ทั้งหมด
docker-compose start

# Stop และลบ containers
docker-compose down

# Stop และลบทั้ง containers และ volumes
docker-compose down -v
```

---

## 🔄 การอัพเดทโค้ด

เมื่อมีการแก้ไขโค้ด:

```bash
# 1. Pull โค้ดใหม่
cd ~/fullstack-docker
git pull origin main

# 2. Rebuild และ restart
docker-compose up -d --build
```

---

## 🐛 การแก้ปัญหา

### ปัญหา: Port ถูกใช้งานแล้ว

```bash
# ตรวจสอบ process ที่ใช้ port
sudo lsof -i :3001

# หยุด containers
docker-compose down

# แก้ไข port ในไฟล์ .env
nano .env

# Deploy ใหม่
./deploy-docker.sh
```

### ปัญหา: Container ไม่ start

```bash
# ดู logs
docker-compose logs api

# ลอง rebuild
docker-compose up -d --build --force-recreate
```

### ปัญหา: API ไม่เชื่อมต่อ Database

```bash
# ตรวจสอบว่า MySQL container ทำงาน
docker-compose ps

# ดู logs ของ MySQL
docker-compose logs mysql

# ตรวจสอบ .env file
cat .env

# Restart ทั้งหมด
docker-compose restart
```

### ปัญหา: Frontend ไม่แสดงข้อมูล

```bash
# 1. ตรวจสอบ API ก่อน
curl http://localhost:3001/health

# 2. ดู logs ของ Frontend
docker-compose logs frontend

# 3. Rebuild Frontend
docker-compose up -d --build frontend
```

---

## 📊 ตรวจสอบ Resources

### ดูการใช้ Resources ของ Containers

```bash
docker stats
```

### ดู Disk Usage

```bash
# ดู disk space
df -h

# ดู Docker disk usage
docker system df
```

---

## 🗄️ การจัดการ Database

### เข้าสู่ MySQL Container

```bash
docker-compose exec mysql mysql -u student01 -p
```

ใส่รหัสผ่านที่ตั้งไว้ใน `.env`

### Query ข้อมูล

```sql
-- เลือก database
USE student01_db;

-- ดู tables
SHOW TABLES;

-- ดูข้อมูล
SELECT * FROM attraction;

-- นับจำนวน
SELECT COUNT(*) FROM attraction;

-- ออกจาก MySQL
EXIT;
```

### ใช้ phpMyAdmin

เปิดเบราว์เซอร์:
```
http://72.60.194.11:8001
```

Login:
- Server: `mysql`
- Username: `student01` (หรือของคุณ)
- Password: ตามที่ตั้งใน `.env`

---

## 🧹 ทำความสะอาด

### ลบ Containers และ Volumes

```bash
# หยุดและลบทุกอย่าง (รวม database)
docker-compose down -v

# ลบ images ที่ไม่ใช้แล้ว
docker image prune -a

# ลบ volumes ที่ไม่ใช้แล้ว
docker volume prune
```

---

## ✅ Checklist

หลังจาก Deploy สำเร็จ คุณควรทำได้ทุกข้อ:

- [ ] เข้า SSH เข้า VPS ได้
- [ ] Clone โปรเจคสำเร็จ
- [ ] สร้างและแก้ไขไฟล์ `.env` ถูกต้อง
- [ ] รัน `./deploy-docker.sh` สำเร็จ
- [ ] `docker-compose ps` แสดง containers ทุกตัวเป็น `Up`
- [ ] API `/health` ตอบกลับ `{"status":"ok","db":true}`
- [ ] API `/attractions` ส่งข้อมูล 12 รายการ
- [ ] เปิด Frontend ในเบราว์เซอร์ได้และแสดงข้อมูล
- [ ] เข้า phpMyAdmin ได้และเห็นข้อมูลในตาราง

---

## 📞 ขอความช่วยเหลือ

หากพบปัญหา:

1. ดู logs ด้วย `docker-compose logs -f`
2. ตรวจสอบ `.env` file
3. ลอง restart ด้วย `docker-compose restart`
4. ถามอาจารย์หรือผู้ช่วยสอน

---

## 🎯 URLs สำหรับนักศึกษาแต่ละคน

### Student 01
```
Frontend:   http://72.60.194.11:4001
API:        http://72.60.194.11:3001
phpMyAdmin: http://72.60.194.11:8001
```

### Student 02
```
Frontend:   http://72.60.194.11:4002
API:        http://72.60.194.11:3002
phpMyAdmin: http://72.60.194.11:8002
```

### Student 03
```
Frontend:   http://72.60.194.11:4003
API:        http://72.60.194.11:3003
phpMyAdmin: http://72.60.194.11:8003
```

*(และต่อไปเรื่อยๆ)*

---

**Workshop Created by:** Your Instructor
**Date:** 2025-12-20
**Version:** 1.0

**Good luck! 🚀**
