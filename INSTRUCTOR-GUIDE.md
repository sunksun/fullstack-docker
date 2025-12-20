# 👨‍🏫 คู่มือสำหรับอาจารย์ผู้สอน - Docker Workshop

## 📚 ภาพรวม Workshop

Workshop นี้สอนนักศึกษาให้ Deploy โปรเจค Fullstack (MySQL + Express.js API + Next.js Frontend) ด้วย Docker Compose บน VPS Ubuntu

---

## 🎯 วัตถุประสงค์การเรียนรู้

นักศึกษาจะได้เรียนรู้:

1. ✅ การใช้ Docker และ Docker Compose
2. ✅ การ Deploy แอปพลิเคชันบน Cloud VPS
3. ✅ การจัดการ Environment Variables
4. ✅ การ Debug และดู Logs
5. ✅ การจัดการ Port Mapping สำหรับ Multi-user environment

---

## 🖥️ ข้อกำหนดของระบบ

### VPS Requirements

- **OS:** Ubuntu 24.04 LTS
- **RAM:** ≥ 4GB (แนะนำ 8GB+ สำหรับ 40+ นักศึกษา)
- **Disk:** ≥ 50GB
- **CPU:** ≥ 4 cores

### Software ที่ต้องติดตั้งบน VPS

```bash
# 1. Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 2. Docker Compose (มักมากับ Docker แล้ว)
docker compose version

# 3. เพิ่ม user ให้ใช้ Docker ได้โดยไม่ต้อง sudo
sudo usermod -aG docker $USER

# 4. Git
sudo apt update
sudo apt install git -y
```

---

## 👥 การเตรียม User Accounts

### สร้าง User สำหรับนักศึกษา

```bash
# สคริปต์สำหรับสร้าง users (student01-student40)
for i in {01..40}; do
    sudo useradd -m -s /bin/bash student$i
    echo "student$i:password$i" | sudo chpasswd
    sudo usermod -aG docker student$i
    echo "Created user: student$i"
done
```

### แจก Credentials ให้นักศึกษา

สร้างไฟล์ `student_credentials.txt`:

```
Student 01:
  Username: student01
  Password: password01
  SSH: ssh student01@72.60.194.11
  Ports: API=3001, Frontend=4001, phpMyAdmin=8001

Student 02:
  Username: student02
  Password: password02
  SSH: ssh student02@72.60.194.11
  Ports: API=3002, Frontend=4002, phpMyAdmin=8002

...
```

---

## 📊 Port Allocation Strategy

แต่ละนักศึกษาใช้ 3 ports:

```
student01: 3001 (API), 4001 (Frontend), 8001 (phpMyAdmin)
student02: 3002 (API), 4002 (Frontend), 8002 (phpMyAdmin)
student03: 3003 (API), 4003 (Frontend), 8003 (phpMyAdmin)
...
student40: 3040 (API), 4040 (Frontend), 8040 (phpMyAdmin)
```

**Total Ports Required:** 120 ports (40 students × 3 ports)

---

## 🗂️ ไฟล์ที่เตรียมไว้ให้นักศึกษา

```
fullstack-docker/
├── 01_api/                    # Express.js Backend
├── 02_frontend/               # Next.js Frontend
├── docker-compose.yml         # Docker Compose config (with MySQL)
├── .env.example               # Template สำหรับนักศึกษา
├── deploy-docker.sh           # สคริปต์ deploy อัตโนมัติ
├── init.sql                   # Database schema + sample data
├── WORKSHOP-GUIDE.md          # คู่มือสำหรับนักศึกษา
└── INSTRUCTOR-GUIDE.md        # ไฟล์นี้
```

---

## 📝 ขั้นตอนการสอน (Step by Step)

### Part 1: Introduction (15 นาที)

1. แนะนำ Docker และ Docker Compose
2. อธิบายสถาปัตยกรรมของโปรเจค
3. แจก credentials และ port allocation

### Part 2: Hands-on Practice (60 นาที)

#### ขั้นตอนที่ 1: SSH และ Clone (10 นาที)

```bash
# นักศึกษา SSH เข้า VPS
ssh student01@72.60.194.11

# Clone โปรเจค
git clone https://github.com/sunksun/fullstack-docker.git
cd fullstack-docker
ls -la
```

#### ขั้นตอนที่ 2: Configure .env File (10 นาที)

```bash
# คัดลอก template
cp .env.example .env

# แก้ไขไฟล์
nano .env
```

**สอนให้นักศึกษาแก้:**
- `COMPOSE_PROJECT_NAME=student01` → ต้องไม่ซ้ำกัน
- `API_PORT=3001` → ตามที่กำหนด
- `FRONTEND_PORT=4001` → ตามที่กำหนด
- `PHPMYADMIN_PORT=8001` → ตามที่กำหนด

#### ขั้นตอนที่ 3: Deploy (15 นาที)

```bash
# ให้สิทธิ์ execute
chmod +x deploy-docker.sh

# รัน script
./deploy-docker.sh
```

**สิ่งที่นักศึกษาจะเห็น:**
- สคริปต์จะตรวจสอบ .env
- Build Docker images
- Start containers
- ทดสอบ API
- แสดง URLs

#### ขั้นตอนที่ 4: ทดสอบ (10 นาที)

```bash
# ทดสอบ API
curl http://localhost:3001/health
curl http://localhost:3001/attractions

# ดู containers
docker-compose ps

# ดู logs
docker-compose logs -f
```

**เปิดในเบราว์เซอร์:**
- Frontend: `http://72.60.194.11:4001`
- phpMyAdmin: `http://72.60.194.11:8001`

#### ขั้นตอนที่ 5: Docker Commands (15 นาที)

สอนคำสั่งพื้นฐาน:

```bash
# ดูสถานะ
docker-compose ps

# ดู logs
docker-compose logs -f api

# Restart
docker-compose restart

# Stop/Start
docker-compose stop
docker-compose start

# ลบทั้งหมด
docker-compose down
docker-compose down -v  # รวม volumes
```

### Part 3: Troubleshooting (15 นาที)

สอนการแก้ปัญหาที่พบบ่อย:

1. **Port conflict** → แก้ .env
2. **API ไม่ทำงาน** → ดู logs
3. **Frontend ไม่แสดงข้อมูล** → ตรวจสอบ API URL

---

## 🐛 ปัญหาที่อาจพบและวิธีแก้

### 1. Port Already in Use

**สาเหตุ:** นักศึกษาใช้ port ซ้ำกัน

**วิธีแก้:**

```bash
# ตรวจสอบ port
sudo lsof -i :3001

# แก้ไข .env
nano .env

# Deploy ใหม่
docker-compose down
./deploy-docker.sh
```

### 2. Container Name Conflict

**สาเหตุ:** `COMPOSE_PROJECT_NAME` ซ้ำกัน

**วิธีแก้:**

```bash
# ลบ containers เก่า
docker-compose down

# แก้ .env
nano .env  # เปลี่ยน COMPOSE_PROJECT_NAME

# Deploy ใหม่
./deploy-docker.sh
```

### 3. Out of Disk Space

**ตรวจสอบ:**

```bash
# ดู disk usage
df -h
docker system df
```

**แก้ไข:**

```bash
# ลบ images และ containers ที่ไม่ใช้
docker system prune -a --volumes
```

### 4. MySQL Won't Start

**ดู logs:**

```bash
docker-compose logs mysql
```

**แก้ไขที่พบบ่อย:**
- รหัสผ่านไม่ถูกต้อง → แก้ .env
- Volume มีปัญหา → `docker-compose down -v`

---

## 📊 Monitoring ระหว่าง Workshop

### ตรวจสอบ System Resources

```bash
# CPU และ Memory
htop

# Docker stats
docker stats

# Disk usage
df -h
watch -n 1 df -h
```

### ตรวจสอบว่านักศึกษาคนไหน Deploy แล้ว

```bash
# ดู running containers
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# นับ containers
docker ps | wc -l
```

### ดู Ports ที่ใช้งานอยู่

```bash
# ดูทุก ports
sudo netstat -tulpn | grep LISTEN

# กรอง port range
sudo netstat -tulpn | grep -E ':(300[0-9]|301[0-9]|302[0-9]|303[0-9]|304[0-9])'
```

---

## 🔒 Security Best Practices

### 1. Firewall Configuration

```bash
# อนุญาต SSH
sudo ufw allow 22/tcp

# อนุญาต port range สำหรับนักศึกษา
sudo ufw allow 3001:3040/tcp  # API
sudo ufw allow 4001:4040/tcp  # Frontend
sudo ufw allow 8001:8040/tcp  # phpMyAdmin

# เปิด firewall
sudo ufw enable
```

### 2. User Permissions

```bash
# จำกัดสิทธิ์ home directory
for i in {01..40}; do
    sudo chmod 700 /home/student$i
done
```

### 3. Resource Limits

แก้ไข `/etc/security/limits.conf`:

```
student* soft nofile 4096
student* hard nofile 8192
student* soft nproc 100
student* hard nproc 200
```

---

## 📈 Post-Workshop Cleanup

หลังจาก workshop เสร็จ:

```bash
# สคริปต์ลบทุกอย่างของนักศึกษา
for i in {01..40}; do
    echo "Cleaning student$i..."
    sudo -u student$i bash -c "cd ~/fullstack-docker && docker compose down -v" 2>/dev/null || true
    sudo userdel -r student$i 2>/dev/null || true
done

# ลบ Docker resources ที่ไม่ใช้
docker system prune -a --volumes -f
```

---

## 📋 Checklist สำหรับอาจารย์

### ก่อน Workshop

- [ ] VPS พร้อมใช้งาน (Docker, Git ติดตั้งแล้ว)
- [ ] สร้าง user accounts สำหรับนักศึกษา
- [ ] แจก credentials
- [ ] ทดสอบ deploy ที่ student01
- [ ] เตรียม slide/presentation
- [ ] แจก WORKSHOP-GUIDE.md ให้นักศึกษา

### ระหว่าง Workshop

- [ ] Monitor system resources
- [ ] ช่วยนักศึกษาที่มีปัญหา
- [ ] บันทึก issues ที่พบบ่อย
- [ ] ตรวจสอบว่าทุกคน deploy สำเร็จ

### หลัง Workshop

- [ ] Cleanup containers และ users
- [ ] สำรองข้อมูล logs (ถ้าต้องการ)
- [ ] รวบรวม feedback
- [ ] อัพเดทเอกสารตาม feedback

---

## 🎓 Learning Outcomes

หลังจบ workshop นักศึกษาควรสามารถ:

1. ✅ เข้าใจ Docker containers และ Docker Compose
2. ✅ Deploy fullstack application ด้วย Docker
3. ✅ จัดการ environment variables
4. ✅ Debug ด้วย logs
5. ✅ ใช้ docker-compose commands พื้นฐาน
6. ✅ เข้าถึงและจัดการ database ผ่าน phpMyAdmin

---

## 📞 Support

หากมีปัญหาหรือคำถาม:

- GitHub Issues: https://github.com/sunksun/fullstack-docker/issues
- Email: your-email@example.com

---

**Created by:** Instructor Team
**Last Updated:** 2025-12-20
**Version:** 1.0
