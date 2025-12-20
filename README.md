# 🚀 Fullstack Docker - Workshop Project

โปรเจค Fullstack Application (MySQL + Express.js + Next.js) สำหรับการอบรม Docker Deployment บน Cloud VPS

---

## 📚 เอกสารทั้งหมด

### สำหรับนักศึกษา

1. **[WORKSHOP-GUIDE.md](./WORKSHOP-GUIDE.md)** - คู่มือหลักสำหรับนักศึกษา (เริ่มที่นี่!)
   - ขั้นตอนการ Deploy ทีละขั้น
   - คำสั่ง Docker ที่ใช้บ่อย
   - วิธีแก้ปัญหา

### สำหรับอาจารย์ผู้สอน

2. **[INSTRUCTOR-GUIDE.md](./INSTRUCTOR-GUIDE.md)** - คู่มือสำหรับอาจารย์
   - การเตรียม VPS
   - การสร้าง user accounts
   - แผนการสอน
   - Monitoring และ Cleanup

### เอกสารอ้างอิง (สำหรับ Deploy แบบอื่น)

3. **[DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md)** - คู่มือ Deploy แบบ PM2 (ไม่ใช้ Docker)
4. **[README-DEPLOYMENT.md](./README-DEPLOYMENT.md)** - อธิบายสคริปต์ PM2
5. **[QUICK-REFERENCE.md](./QUICK-REFERENCE.md)** - รวมคำสั่งสำคัญ

---

## 🏗️ โครงสร้างโปรเจค

```
fullstack-docker/
├── 01_api/                    # Backend API (Express.js)
│   ├── index.js              # API server
│   ├── package.json
│   └── Dockerfile
│
├── 02_frontend/              # Frontend (Next.js 15)
│   ├── app/
│   ├── package.json
│   ├── next.config.mjs
│   └── Dockerfile
│
├── docker-compose.yml        # Docker Compose configuration
├── init.sql                  # Database schema + sample data
├── .env.example              # Environment template
│
├── deploy-docker.sh          # สคริปต์ deploy (แนะนำ)
├── deploy-all.sh             # สคริปต์ deploy แบบ PM2
├── deploy-api.sh             # Deploy API เท่านั้น (PM2)
├── deploy-frontend.sh        # Deploy Frontend เท่านั้น (PM2)
├── setup-database.sh         # Setup database (PM2)
│
└── Documentation/
    ├── WORKSHOP-GUIDE.md     # สำหรับนักศึกษา
    ├── INSTRUCTOR-GUIDE.md   # สำหรับอาจารย์
    ├── DEPLOYMENT_GUIDE.md   # Deploy แบบ PM2
    └── QUICK-REFERENCE.md    # คำสั่งสำคัญ
```

---

## 🎯 วิธีใช้งาน

### สำหรับ Workshop (แนะนำ)

**นักศึกษา:** อ่าน [WORKSHOP-GUIDE.md](./WORKSHOP-GUIDE.md)

**อาจารย์:** อ่าน [INSTRUCTOR-GUIDE.md](./INSTRUCTOR-GUIDE.md)

### Quick Start

```bash
# 1. SSH เข้า VPS
ssh student01@72.60.194.11

# 2. Clone project
git clone https://github.com/sunksun/fullstack-docker.git
cd fullstack-docker

# 3. Setup environment
cp .env.example .env
nano .env  # แก้ไข COMPOSE_PROJECT_NAME และ ports

# 4. Deploy
chmod +x deploy-docker.sh
./deploy-docker.sh
```

---

## 🛠️ เทคโนโลยีที่ใช้

### Backend (API)

- **Node.js 20**
- **Express.js 5** - Web framework
- **MySQL2** - Database driver
- **CORS** - Cross-Origin Resource Sharing
- **dotenv** - Environment variables

### Frontend

- **Next.js 15** - React framework
- **React 19** - UI library
- **Standalone output** - Optimized deployment

### Database

- **MySQL 8.0** - Relational database

### DevOps

- **Docker** - Containerization
- **Docker Compose** - Multi-container orchestration
- **PM2** - Process manager (alternative deployment)

---

## 📊 Architecture

```
┌─────────────┐
│   Browser   │
└──────┬──────┘
       │
       │ HTTP
       ▼
┌─────────────────────────────────────┐
│  Frontend (Next.js)                 │
│  Port: 4001-4040                    │
└──────┬──────────────────────────────┘
       │
       │ API Calls
       ▼
┌─────────────────────────────────────┐
│  API (Express.js)                   │
│  Port: 3001-3040                    │
└──────┬──────────────────────────────┘
       │
       │ MySQL Protocol
       ▼
┌─────────────────────────────────────┐
│  Database (MySQL 8.0)               │
│  Port: 3306 (internal)              │
└─────────────────────────────────────┘
```

---

## 🌐 API Endpoints

### Health Check

```
GET /health
Response: {"status": "ok", "db": true}
```

### Get Attractions

```
GET /attractions
Response: Array of attraction objects
```

---

## 🔧 Environment Variables

แต่ละนักศึกษาต้องตั้งค่าใน `.env`:

```env
# Project (ต้องไม่ซ้ำกัน!)
COMPOSE_PROJECT_NAME=student01

# Database
MYSQL_ROOT_PASSWORD=rootpassword
MYSQL_DATABASE=student01_db
MYSQL_USER=student01
MYSQL_PASSWORD=student01_password

# Ports (ต้องไม่ซ้ำกัน!)
API_PORT=3001
FRONTEND_PORT=4001
PHPMYADMIN_PORT=8001
```

---

## 🎓 Port Allocation

| Student    | API Port | Frontend Port | phpMyAdmin Port |
|------------|----------|---------------|-----------------|
| student01  | 3001     | 4001          | 8001            |
| student02  | 3002     | 4002          | 8002            |
| student03  | 3003     | 4003          | 8003            |
| ...        | ...      | ...           | ...             |
| student40  | 3040     | 4040          | 8040            |

---

## 🐳 Docker Commands

```bash
# ดูสถานะ
docker-compose ps

# ดู logs
docker-compose logs -f

# Restart
docker-compose restart

# Stop/Start
docker-compose stop
docker-compose start

# ลบทั้งหมด
docker-compose down
docker-compose down -v  # รวม volumes
```

---

## 🐛 Troubleshooting

### Port Already in Use

```bash
sudo lsof -i :3001
# แก้: เปลี่ยน port ใน .env
```

### Container Won't Start

```bash
docker-compose logs api
docker-compose logs mysql
```

### Database Connection Failed

```bash
# ตรวจสอบ credentials ใน .env
cat .env

# Restart containers
docker-compose restart
```

---

## 📞 Support

- **GitHub Issues:** [Report here](https://github.com/sunksun/fullstack-docker/issues)
- **Documentation:** อ่านคู่มือที่เกี่ยวข้อง

---

## 📝 License

MIT License - Free to use for educational purposes

---

## 🙏 Credits

Created for Docker Workshop Training

**Version:** 1.0
**Last Updated:** 2025-12-20

---

## 🚀 Getting Started

1. **นักศึกษา:** เริ่มที่ [WORKSHOP-GUIDE.md](./WORKSHOP-GUIDE.md)
2. **อาจารย์:** เริ่มที่ [INSTRUCTOR-GUIDE.md](./INSTRUCTOR-GUIDE.md)

**Good luck with your workshop! 🎉**
