# 📘 คู่มือการ Deploy โปรเจค Fullstack บน VPS

## 📋 ข้อมูล VPS

- **IP Address:** `72.60.194.11`
- **ระบบปฏิบัติการ:** Ubuntu 24.04 LTS
- **จำนวนผู้ใช้:** 40 คน (student01 - student40)

## 👤 ข้อมูลผู้ใช้แต่ละคน

แต่ละนักศึกษาจะได้รับ:
- **User Account:** `student01` ถึง `student40`
- **Home Directory:** `/home/student{01-40}`
- **Deploy Directory:** `/var/www/student{01-40}`
- **API Port:** `3001-3040` (แต่ละคนต่างกัน)
- **Frontend Port:** `4001-4040` (แต่ละคนต่างกัน)
- **Database:** `student{01-40}_db`
- **DB User:** `student{01-40}`
- **DB Password:** ดูได้จากไฟล์ `/home/student{XX}/db_credentials.txt`

---

## 🚀 ขั้นตอนการ Deploy

### ขั้นตอนที่ 1: เชื่อมต่อ SSH เข้า VPS

```bash
ssh student01@72.60.194.11
```

> เปลี่ยน `student01` เป็นชื่อ user ของคุณ

เมื่อเชื่อมต่อสำเร็จ ให้ใส่รหัสผ่านที่ได้รับ

---

### ขั้นตอนที่ 2: ตรวจสอบ Database Credentials

```bash
cat ~/db_credentials.txt
```

คุณจะเห็นข้อมูลดังนี้:

```
Student XX:
  Database: studentXX_db
  Username: studentXX
  Password: StudentXXDB!
  Connection: mysql://studentXX:StudentXXDB!@localhost:3306/studentXX_db
```

> **สำคัญ:** จดข้อมูลเหล่านี้ไว้

---

### ขั้นตอนที่ 3: Upload โปรเจคขึ้น VPS

#### วิธีที่ 1: ใช้ Git Clone (แนะนำ)

```bash
cd ~
git clone <your-repository-url> fullstack-docker
cd fullstack-docker
```

#### วิธีที่ 2: ใช้ SCP Upload จากเครื่องของคุณ

จากเครื่องคอมพิวเตอร์ของคุณ (Windows/Mac/Linux):

```bash
# Windows (ใช้ PowerShell หรือ CMD)
scp -r d:\fullstack-docker student01@72.60.194.11:~/

# Mac/Linux
scp -r /path/to/fullstack-docker student01@72.60.194.11:~/
```

---

### ขั้นตอนที่ 4: ตั้งค่า Database

```bash
cd ~/fullstack-docker
chmod +x setup-database.sh
./setup-database.sh
```

สคริปต์นี้จะ:
- อ่าน credentials อัตโนมัติจากไฟล์
- สร้าง table `attraction`
- Import ข้อมูลตัวอย่าง 12 รายการ

**ตรวจสอบ Database:**

```bash
mysql -h localhost -u student01 -p student01_db
```

ใส่รหัสผ่านที่ได้จากไฟล์ credentials

ทดสอบ Query:

```sql
USE student01_db;
SHOW TABLES;
SELECT * FROM attraction LIMIT 5;
EXIT;
```

---

### ขั้นตอนที่ 5: Deploy API (Backend)

```bash
cd ~/fullstack-docker
chmod +x deploy-api.sh
./deploy-api.sh
```

สคริปต์นี้จะ:
1. สร้าง directory `/var/www/studentXX/01_api`
2. คัดลอกไฟล์ API ไปยัง deploy directory
3. สร้างไฟล์ `.env.local` พร้อม credentials อัตโนมัติ
4. ติดตั้ง dependencies ด้วย `npm ci`
5. Start API ด้วย PM2

**ตรวจสอบ API:**

```bash
# ดูสถานะ PM2
pm2 status

# ดู logs
pm2 logs api-student01

# ทดสอบ API
curl http://72.60.194.11:3001/health
curl http://72.60.194.11:3001/attractions
```

> เปลี่ยน `3001` เป็น port ของคุณ (student01=3001, student02=3002, ...)

---

### ขั้นตอนที่ 6: Deploy Frontend

```bash
cd ~/fullstack-docker
chmod +x deploy-frontend.sh
./deploy-frontend.sh
```

สคริปต์นี้จะ:
1. สร้าง directory `/var/www/studentXX/02_frontend`
2. คัดลอกไฟล์ Frontend ไปยัง deploy directory
3. สร้างไฟล์ `.env.production` ที่เชื่อมต่อกับ API
4. ติดตั้ง dependencies และ build Next.js
5. Start Frontend ด้วย PM2

**ตรวจสอบ Frontend:**

```bash
# ดูสถานะ PM2
pm2 status

# ดู logs
pm2 logs frontend-student01
```

---

### ขั้นตอนที่ 7: เข้าใช้งานเว็บไซต์

เปิดเว็บเบราว์เซอร์และเข้าไปที่:

```
http://72.60.194.11:4001
```

> เปลี่ยน `4001` เป็น Frontend port ของคุณ (student01=4001, student02=4002, ...)

**ทดสอบ API โดยตรง:**

```
http://72.60.194.11:3001/health
http://72.60.194.11:3001/attractions
```

---

## 🔧 คำสั่งที่ใช้บ่อย

### PM2 Commands

```bash
# ดูสถานะทั้งหมด
pm2 status

# ดู logs
pm2 logs api-student01
pm2 logs frontend-student01

# Restart
pm2 restart api-student01
pm2 restart frontend-student01

# Stop
pm2 stop api-student01
pm2 stop frontend-student01

# Start
pm2 start api-student01
pm2 start frontend-student01

# ลบ process
pm2 delete api-student01
pm2 delete frontend-student01
```

### ตรวจสอบ Process ที่ใช้ Port

```bash
# ดู process ที่ใช้ port 3001
sudo lsof -i :3001

# ดู process ที่ใช้ port 4001
sudo lsof -i :4001
```

---

## 📊 Port Mapping

| Student | API Port | Frontend Port |
|---------|----------|---------------|
| student01 | 3001 | 4001 |
| student02 | 3002 | 4002 |
| student03 | 3003 | 4003 |
| ... | ... | ... |
| student40 | 3040 | 4040 |

---

## 🔄 การ Update โค้ด

เมื่อต้องการอัพเดทโค้ดใหม่:

### วิธีที่ 1: ใช้ Git Pull

```bash
cd ~/fullstack-docker
git pull origin main
```

### วิธีที่ 2: Upload ไฟล์ใหม่ด้วย SCP

จากเครื่องของคุณ:

```bash
scp -r d:\fullstack-docker student01@72.60.194.11:~/
```

### จากนั้น Deploy ใหม่:

```bash
# Deploy API ใหม่
cd ~/fullstack-docker
./deploy-api.sh

# Deploy Frontend ใหม่
./deploy-frontend.sh
```

---

## 🐛 การแก้ปัญหา (Troubleshooting)

### ปัญหา: API ไม่สามารถเชื่อมต่อ Database

```bash
# ตรวจสอบ credentials
cat ~/db_credentials.txt

# ทดสอบเชื่อมต่อ MySQL
mysql -h localhost -u student01 -pStudent01DB! student01_db

# ตรวจสอบ .env.local
cat /var/www/student01/01_api/.env.local

# ดู logs
pm2 logs api-student01
```

### ปัญหา: Port ถูกใช้งานแล้ว

```bash
# หา process ที่ใช้ port
sudo lsof -i :3001

# Kill process (ถ้าจำเป็น)
sudo kill -9 <PID>

# หรือใช้ PM2
pm2 delete api-student01
```

### ปัญหา: Frontend ไม่แสดงข้อมูล

```bash
# ตรวจสอบว่า API ทำงานหรือไม่
curl http://72.60.194.11:3001/health

# ตรวจสอบ environment variables
cat /var/www/student01/02_frontend/.env.production

# ดู logs
pm2 logs frontend-student01

# Rebuild และ restart
cd /var/www/student01/02_frontend
npm run build
pm2 restart frontend-student01
```

### ปัญหา: PM2 ไม่เริ่มต้นอัตโนมัติหลัง reboot

```bash
# Setup PM2 startup
pm2 startup
pm2 save
```

---

## 🔒 ความปลอดภัย

1. **อย่าแชร์รหัสผ่าน Database** - เก็บไว้ในไฟล์ที่มีสิทธิ์ 600 เท่านั้น
2. **ไม่ควร commit ไฟล์ .env** - ใช้ .gitignore
3. **อย่าเปลี่ยนแปลงไฟล์ของนักศึกษาคนอื่น** - ใช้เฉพาะ directory ของตัวเอง

---

## 📁 โครงสร้าง Directory

```
/home/student01/              # Home directory
├── fullstack-docker/         # Source code (Git repository)
│   ├── 01_api/
│   ├── 02_frontend/
│   ├── init.sql
│   ├── deploy-api.sh
│   ├── deploy-frontend.sh
│   └── setup-database.sh
└── db_credentials.txt        # Database credentials (อ่านอย่างเดียว)

/var/www/student01/           # Deploy directory (Production)
├── 01_api/                   # API production files
│   ├── index.js
│   ├── package.json
│   ├── .env.local           # Production environment
│   └── node_modules/
└── 02_frontend/              # Frontend production files
    ├── .next/
    ├── package.json
    ├── .env.production       # Production environment
    ├── ecosystem.config.js   # PM2 config
    └── node_modules/
```

---

## 🎯 Checklist การ Deploy

- [ ] เชื่อมต่อ SSH เข้า VPS สำเร็จ
- [ ] ตรวจสอบ Database credentials
- [ ] Upload/Clone โปรเจคลงใน ~/fullstack-docker
- [ ] รัน setup-database.sh และตรวจสอบ tables
- [ ] รัน deploy-api.sh และทดสอบ /health endpoint
- [ ] รัน deploy-frontend.sh และตรวจสอบ PM2 status
- [ ] เปิดเว็บเบราว์เซอร์และทดสอบการทำงาน
- [ ] ตรวจสอบว่าข้อมูลจาก API แสดงบน Frontend

---

## 📞 ติดต่อขอความช่วยเหลือ

หากพบปัญหาในการ Deploy ให้:

1. ตรวจสอบ logs ด้วย `pm2 logs`
2. ตรวจสอบ environment variables
3. ตรวจสอบ database connection
4. ติดต่ออาจารย์หรือผู้ช่วยสอน

---

## ✅ หลังจาก Deploy สำเร็จ

คุณจะสามารถเข้าถึงแอปพลิเคชันของคุณได้ที่:

- **Frontend:** `http://72.60.194.11:400X` (X = เลขนักศึกษา)
- **API Health Check:** `http://72.60.194.11:300X/health`
- **API Attractions:** `http://72.60.194.11:300X/attractions`

---

**สร้างโดย:** Claude Code
**วันที่:** 2025-12-19
**เวอร์ชัน:** 1.0
