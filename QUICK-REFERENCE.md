# 📝 Quick Reference Guide - คำสั่งสำคัญ

## 🚀 การ Deploy (เริ่มต้น)

```bash
# 1. SSH เข้า VPS
ssh student01@72.60.194.11

# 2. Clone โปรเจค
git clone <repo-url> fullstack-docker
cd fullstack-docker

# 3. Deploy ทั้งหมด (แนะนำ)
chmod +x deploy-all.sh
./deploy-all.sh
```

---

## 🔑 ข้อมูลสำคัญ

### ตรวจสอบ Database Credentials
```bash
cat ~/db_credentials.txt
```

### Port ของแต่ละนักศึกษา
```
student01: API=3001, Frontend=4001
student02: API=3002, Frontend=4002
student03: API=3003, Frontend=4003
...
student40: API=3040, Frontend=4040
```

---

## 🎯 คำสั่ง PM2 ที่ใช้บ่อย

### ดูสถานะ
```bash
pm2 status                        # ดูทั้งหมด
pm2 list                          # แบบละเอียด
```

### ดู Logs
```bash
pm2 logs                          # ทั้งหมด
pm2 logs api-student01            # API only
pm2 logs frontend-student01       # Frontend only
pm2 logs --lines 100              # 100 บรรทัดล่าสุด
```

### Restart
```bash
pm2 restart all                   # ทั้งหมด
pm2 restart api-student01         # API only
pm2 restart frontend-student01    # Frontend only
```

### Stop/Start
```bash
pm2 stop all                      # หยุดทั้งหมด
pm2 start all                     # เริ่มทั้งหมด
pm2 stop api-student01            # หยุด API
pm2 start api-student01           # เริ่ม API
```

### Delete Process
```bash
pm2 delete all                    # ลบทั้งหมด
pm2 delete api-student01          # ลบ API
pm2 delete frontend-student01     # ลบ Frontend
```

### Save & Restore
```bash
pm2 save                          # บันทึก process list
pm2 resurrect                     # กู้คืน process list
pm2 startup                       # เริ่มอัตโนมัติเมื่อ reboot
```

---

## 🗄️ คำสั่ง Database

### เข้าสู่ MySQL
```bash
mysql -h localhost -u student01 -p student01_db
```

### Query ข้อมูล (จากนอก MySQL)
```bash
mysql -h localhost -u student01 -p -e "SELECT * FROM attraction;" student01_db
mysql -h localhost -u student01 -p -e "SELECT COUNT(*) FROM attraction;" student01_db
```

### Import SQL file
```bash
mysql -h localhost -u student01 -p student01_db < init.sql
```

---

## 🧪 ทดสอบการทำงาน

### ทดสอบ API
```bash
# Health check
curl http://72.60.194.11:3001/health

# Get attractions
curl http://72.60.194.11:3001/attractions

# Pretty print JSON
curl http://72.60.194.11:3001/attractions | jq
```

### ทดสอบ Frontend
```
เปิดเบราว์เซอร์:
http://72.60.194.11:4001
```

---

## 🔍 ตรวจสอบ Port

### ดู process ที่ใช้ port
```bash
sudo lsof -i :3001                # API port
sudo lsof -i :4001                # Frontend port
```

### ดูทุก port ที่เปิดอยู่
```bash
sudo netstat -tulpn | grep LISTEN
```

### Kill process ที่ใช้ port
```bash
# หา PID
sudo lsof -i :3001

# Kill
sudo kill -9 <PID>
```

---

## 🔄 การอัพเดทโค้ด

### ใช้ Git Pull
```bash
cd ~/fullstack-docker
git pull origin main
./deploy-all.sh
```

### อัพเดทเฉพาะ API
```bash
cd ~/fullstack-docker
git pull origin main
./deploy-api.sh
```

### อัพเดทเฉพาะ Frontend
```bash
cd ~/fullstack-docker
git pull origin main
./deploy-frontend.sh
```

---

## 📂 Directory Structure

```
~/fullstack-docker/               # Source code
/var/www/student01/01_api/        # API production
/var/www/student01/02_frontend/   # Frontend production
```

### ไปยัง directory สำคัญ
```bash
cd ~/fullstack-docker             # Source code
cd /var/www/student01/01_api      # API production
cd /var/www/student01/02_frontend # Frontend production
```

---

## 🔧 แก้ปัญหาเร่งด่วน

### API ไม่ทำงาน
```bash
# 1. ดู logs
pm2 logs api-student01 --lines 50

# 2. Restart
pm2 restart api-student01

# 3. ตรวจสอบ .env
cat /var/www/student01/01_api/.env.local

# 4. ทดสอบ database
mysql -h localhost -u student01 -p student01_db
```

### Frontend ไม่แสดงข้อมูล
```bash
# 1. ตรวจสอบ API ก่อน
curl http://72.60.194.11:3001/health

# 2. ดู Frontend logs
pm2 logs frontend-student01 --lines 50

# 3. Restart Frontend
pm2 restart frontend-student01

# 4. Rebuild (ถ้าจำเป็น)
cd /var/www/student01/02_frontend
npm run build
pm2 restart frontend-student01
```

### Port ถูกใช้งานแล้ว
```bash
# 1. หา process
sudo lsof -i :3001

# 2. ลบใน PM2
pm2 delete api-student01

# 3. หรือ kill process
sudo kill -9 <PID>
```

---

## 📊 ตรวจสอบระบบ

### ดูการใช้ Memory/CPU
```bash
pm2 monit                         # Monitor แบบ interactive
htop                              # System monitor
free -h                           # Memory usage
df -h                             # Disk usage
```

### ดู Process ของตัวเอง
```bash
ps aux | grep student01
ps aux | grep node
```

---

## 🌐 URL สำคัญ

### สำหรับ student01
```
Frontend:    http://72.60.194.11:4001
API Health:  http://72.60.194.11:3001/health
API Data:    http://72.60.194.11:3001/attractions
```

### สำหรับ student02
```
Frontend:    http://72.60.194.11:4002
API Health:  http://72.60.194.11:3002/health
API Data:    http://72.60.194.11:3002/attractions
```

---

## 🔐 ความปลอดภัย

### เปลี่ยนสิทธิ์ไฟล์
```bash
chmod 600 ~/db_credentials.txt    # อ่านได้เฉพาะเจ้าของ
chmod 700 ~/fullstack-docker/     # Execute ได้เฉพาะเจ้าของ
```

### ตรวจสอบไฟล์ที่มีรหัสผ่าน
```bash
find ~ -name "*.env*" -type f
find ~ -name "*credentials*" -type f
```

---

## 🎓 Tips สำหรับมือใหม่

1. **ใช้ Tab completion** - พิมพ์ครึ่งนึงแล้วกด Tab
2. **ใช้ history** - กด ↑ เพื่อเรียกคำสั่งเก่า
3. **ใช้ `pm2 logs`** - เมื่อมีปัญหาอะไร
4. **Backup ก่อนลบ** - คัดลอกไฟล์ก่อนลบหรือแก้ไข
5. **อย่า sudo ทุกคำสั่ง** - ใช้เฉพาะที่จำเป็น

---

## ⚠️ อย่าทำ!

- ❌ อย่าแก้ไขไฟล์ของนักศึกษาคนอื่น
- ❌ อย่า commit ไฟล์ .env
- ❌ อย่าแชร์รหัสผ่าน database
- ❌ อย่า `rm -rf` โดยไม่คิดก่อน
- ❌ อย่า kill process ของคนอื่น

---

## ✅ สิ่งที่ควรทำเป็นประจำ

1. **ตรวจสอบสถานะ:** `pm2 status`
2. **ดู logs:** `pm2 logs`
3. **ทดสอบ API:** `curl http://72.60.194.11:3001/health`
4. **เช็ค disk space:** `df -h`
5. **Save PM2:** `pm2 save` (หลังเปลี่ยนแปลง)

---

**Updated:** 2025-12-19
**Version:** 1.0
