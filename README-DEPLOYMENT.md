# 🚀 Fullstack Docker - VPS Deployment Scripts

สคริปต์สำหรับ Deploy โปรเจค Fullstack (API + Frontend) บน VPS Ubuntu 24.04 LTS

## 📦 ไฟล์ที่รวมอยู่ในโปรเจค

```
fullstack-docker/
├── 01_api/                    # Express.js API
├── 02_frontend/               # Next.js Frontend
├── init.sql                   # Database schema และ sample data
├── setup-database.sh          # สคริปต์สร้าง database
├── deploy-api.sh              # สคริปต์ deploy API
├── deploy-frontend.sh         # สคริปต์ deploy Frontend
├── deploy-all.sh              # สคริปต์ deploy ทั้งหมดในคำสั่งเดียว
├── DEPLOYMENT_GUIDE.md        # คู่มือการ deploy แบบละเอียด
└── README-DEPLOYMENT.md       # ไฟล์นี้
```

---

## 🎯 วิธีใช้งาน (Quick Start)

### วิธีที่ 1: Deploy ทั้งหมดในคำสั่งเดียว (แนะนำ)

```bash
# 1. SSH เข้า VPS
ssh student01@72.60.194.11

# 2. Clone โปรเจค (หรือ upload ด้วย SCP)
git clone <your-repo-url> fullstack-docker
cd fullstack-docker

# 3. ให้สิทธิ์ execute script
chmod +x deploy-all.sh

# 4. รัน deployment
./deploy-all.sh
```

**สคริปต์นี้จะทำทุกอย่างให้อัตโนมัติ:**
- ✅ ตั้งค่า database และ import ข้อมูล
- ✅ Deploy API และเริ่ม service
- ✅ Deploy Frontend และ build production
- ✅ แสดงสถานะและ URL ที่เข้าถึงได้

---

### วิธีที่ 2: Deploy แยกทีละส่วน

#### Step 1: ตั้งค่า Database

```bash
chmod +x setup-database.sh
./setup-database.sh
```

#### Step 2: Deploy API

```bash
chmod +x deploy-api.sh
./deploy-api.sh
```

#### Step 3: Deploy Frontend

```bash
chmod +x deploy-frontend.sh
./deploy-frontend.sh
```

---

## 📋 ข้อกำหนดของระบบ

### บน VPS (ต้องติดตั้งไว้แล้ว)

- ✅ Ubuntu 24.04 LTS
- ✅ Node.js 18+ (หรือ 20)
- ✅ MySQL 8.0+
- ✅ Git
- ✅ PM2 (หรือจะติดตั้งอัตโนมัติ)

### บนเครื่องของคุณ (สำหรับ upload)

- Git (สำหรับ clone/push)
- SSH client
- SCP (สำหรับ upload files)

---

## 🔑 ข้อมูลสำคัญ

### Port Allocation

แต่ละนักศึกษาจะได้ port เฉพาะ:

| Student | API Port | Frontend Port |
|---------|----------|---------------|
| student01 | 3001 | 4001 |
| student02 | 3002 | 4002 |
| student03 | 3003 | 4003 |
| ... | ... | ... |
| student40 | 3040 | 4040 |

### Database Credentials

อ่านได้จากไฟล์:

```bash
cat ~/db_credentials.txt
```

---

## 🔍 รายละเอียดสคริปต์แต่ละตัว

### 1. `setup-database.sh`

**หน้าที่:**
- อ่าน database credentials อัตโนมัติ
- Import schema จาก `init.sql`
- สร้าง table `attraction`
- Import ข้อมูลตัวอย่าง 12 รายการ

**การใช้งาน:**

```bash
./setup-database.sh
```

**Output:**
```
🗄️  Database Setup for student01
Database: student01_db
User: student01
✅ Database Setup Completed!
```

---

### 2. `deploy-api.sh`

**หน้าที่:**
- สร้าง directory `/var/www/studentXX/01_api`
- คัดลอกไฟล์ API
- สร้างไฟล์ `.env.local` พร้อม credentials
- ติดตั้ง dependencies
- Start API ด้วย PM2

**การใช้งาน:**

```bash
./deploy-api.sh
```

**Output:**
```
🚀 API Deployment for student01
API URL: http://72.60.194.11:3001
Health Check: http://72.60.194.11:3001/health
✅ API Deployment Completed!
```

**ทดสอบ API:**

```bash
# Health check
curl http://72.60.194.11:3001/health

# Get attractions
curl http://72.60.194.11:3001/attractions
```

---

### 3. `deploy-frontend.sh`

**หน้าที่:**
- สร้าง directory `/var/www/studentXX/02_frontend`
- คัดลอกไฟล์ Frontend
- สร้างไฟล์ `.env.production`
- Build Next.js application
- Start Frontend ด้วย PM2

**การใช้งาน:**

```bash
./deploy-frontend.sh
```

**Output:**
```
🚀 Frontend Deployment for student01
Frontend URL: http://72.60.194.11:4001
✅ Frontend Deployment Completed!
```

**เปิดในเบราว์เซอร์:**
```
http://72.60.194.11:4001
```

---

### 4. `deploy-all.sh` (All-in-One)

**หน้าที่:**
- รัน `setup-database.sh` อัตโนมัติ
- รัน `deploy-api.sh` อัตโนมัติ
- รัน `deploy-frontend.sh` อัตโนมัติ
- แสดง summary และทดสอบการทำงาน

**การใช้งาน:**

```bash
./deploy-all.sh
```

**Output:**
```
🚀 Full Stack Deployment for student01
Continue with deployment? (y/n) y

📊 STEP 1/3: Setting up Database
✅ Database setup completed

🔧 STEP 2/3: Deploying API
✅ API deployment completed

🎨 STEP 3/3: Deploying Frontend
✅ Frontend deployment completed

🎉 Deployment Completed Successfully!

🌐 Access URLs:
Frontend:     http://72.60.194.11:4001
API Health:   http://72.60.194.11:3001/health
API Data:     http://72.60.194.11:3001/attractions
```

---

## 🔧 คำสั่งที่ใช้บ่อย

### PM2 Management

```bash
# ดูสถานะทั้งหมด
pm2 status

# ดู logs
pm2 logs                          # ทั้งหมด
pm2 logs api-student01            # API only
pm2 logs frontend-student01       # Frontend only

# Restart
pm2 restart all
pm2 restart api-student01
pm2 restart frontend-student01

# Stop
pm2 stop all
pm2 stop api-student01
pm2 stop frontend-student01

# Start
pm2 start all
pm2 start api-student01
pm2 start frontend-student01

# ลบ process
pm2 delete api-student01
pm2 delete frontend-student01
```

### Database Commands

```bash
# เข้าสู่ MySQL
mysql -h localhost -u student01 -p student01_db

# ตรวจสอบข้อมูล
mysql -h localhost -u student01 -p -e "SELECT * FROM attraction LIMIT 5;" student01_db
```

### ตรวจสอบ Ports

```bash
# ดู process ที่ใช้ port
sudo lsof -i :3001
sudo lsof -i :4001

# ดูทุก port ที่เปิดอยู่
sudo netstat -tulpn | grep LISTEN
```

---

## 🔄 การอัพเดทโค้ด

### วิธีที่ 1: ใช้ Git

```bash
cd ~/fullstack-docker
git pull origin main
./deploy-all.sh
```

### วิธีที่ 2: Upload ใหม่ด้วย SCP

จากเครื่องของคุณ:

```bash
# Windows PowerShell
scp -r d:\fullstack-docker\01_api student01@72.60.194.11:~/fullstack-docker/
scp -r d:\fullstack-docker\02_frontend student01@72.60.194.11:~/fullstack-docker/

# Mac/Linux
scp -r /path/to/fullstack-docker/01_api student01@72.60.194.11:~/fullstack-docker/
scp -r /path/to/fullstack-docker/02_frontend student01@72.60.194.11:~/fullstack-docker/
```

จากนั้นบน VPS:

```bash
cd ~/fullstack-docker
./deploy-all.sh
```

---

## 🐛 การแก้ปัญหา

### ปัญหา: API ไม่สามารถเชื่อมต่อ Database

**วิธีแก้:**

```bash
# 1. ตรวจสอบ credentials
cat ~/db_credentials.txt

# 2. ทดสอบเชื่อมต่อ MySQL
mysql -h localhost -u student01 -p student01_db

# 3. ตรวจสอบ .env.local
cat /var/www/student01/01_api/.env.local

# 4. ดู logs
pm2 logs api-student01 --lines 50
```

### ปัญหา: Port ถูกใช้งานแล้ว

**วิธีแก้:**

```bash
# 1. หา process ที่ใช้ port
sudo lsof -i :3001

# 2. Kill process
sudo kill -9 <PID>

# 3. หรือลบใน PM2
pm2 delete api-student01
```

### ปัญหา: Frontend แสดงข้อความ "Failed to fetch"

**วิธีแก้:**

```bash
# 1. ตรวจสอบว่า API ทำงาน
curl http://72.60.194.11:3001/health

# 2. ตรวจสอบ environment
cat /var/www/student01/02_frontend/.env.production

# 3. Rebuild
cd /var/www/student01/02_frontend
npm run build
pm2 restart frontend-student01
```

### ปัญหา: PM2 ไม่เริ่มอัตโนมัติหลัง reboot

**วิธีแก้:**

```bash
pm2 startup
pm2 save
```

---

## 📁 โครงสร้าง Directory

```
/home/student01/
├── fullstack-docker/              # Source code (Git)
│   ├── 01_api/
│   ├── 02_frontend/
│   ├── init.sql
│   ├── deploy-*.sh
│   └── DEPLOYMENT_GUIDE.md
└── db_credentials.txt             # Database credentials

/var/www/student01/                # Production deployment
├── 01_api/
│   ├── .env.local                # Production config
│   └── (ไฟล์ production อื่นๆ)
└── 02_frontend/
    ├── .env.production            # Production config
    ├── ecosystem.config.js        # PM2 config
    └── (ไฟล์ production อื่นๆ)
```

---

## 🎓 ตัวอย่างการใช้งานจริง

### สำหรับ student01:

```bash
# 1. SSH เข้า VPS
ssh student01@72.60.194.11

# 2. Clone project
git clone https://github.com/your-repo/fullstack-docker.git
cd fullstack-docker

# 3. Deploy ทั้งหมด
chmod +x deploy-all.sh
./deploy-all.sh

# 4. เปิดเบราว์เซอร์
# ไปที่: http://72.60.194.11:4001
```

### สำหรับ student15:

```bash
# 1. SSH เข้า VPS
ssh student15@72.60.194.11

# 2. Clone project
git clone https://github.com/your-repo/fullstack-docker.git
cd fullstack-docker

# 3. Deploy ทั้งหมด
chmod +x deploy-all.sh
./deploy-all.sh

# 4. เปิดเบราว์เซอร์
# ไปที่: http://72.60.194.11:4015
# API: http://72.60.194.11:3015
```

---

## 🔒 ความปลอดภัย

1. **ไม่แชร์รหัสผ่าน** - เก็บเป็นความลับ
2. **ไม่ commit .env files** - ใช้ .gitignore
3. **ใช้เฉพาะ directory ของตัวเอง** - อย่าแก้ไขของคนอื่น
4. **Credentials มีสิทธิ์ 600** - อ่านได้เฉพาะเจ้าของ

---

## 📞 ต้องการความช่วยเหลือ?

1. อ่าน [DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md) (คู่มือแบบละเอียด)
2. ตรวจสอบ logs ด้วย `pm2 logs`
3. ทดสอบ API ด้วย `curl`
4. ติดต่ออาจารย์หรือผู้ช่วยสอน

---

## ✅ Checklist

หลังจาก deploy สำเร็จ ควรทำได้ทุกข้อ:

- [ ] เข้า SSH ได้
- [ ] Database มี table `attraction` พร้อมข้อมูล
- [ ] API `/health` ตอบกลับ `{"status":"ok"}`
- [ ] API `/attractions` ส่งข้อมูล 12 รายการ
- [ ] Frontend แสดงหน้าเว็บได้
- [ ] PM2 status แสดง process ทั้งหมดเป็น `online`

---

**Good luck! 🚀**

**Created by:** Claude Code
**Date:** 2025-12-19
**Version:** 1.0
