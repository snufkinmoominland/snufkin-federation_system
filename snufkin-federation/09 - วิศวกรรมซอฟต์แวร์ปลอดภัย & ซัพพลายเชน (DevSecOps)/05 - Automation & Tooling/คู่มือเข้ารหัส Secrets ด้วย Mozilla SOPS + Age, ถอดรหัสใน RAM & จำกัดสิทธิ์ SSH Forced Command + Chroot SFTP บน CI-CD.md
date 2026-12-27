---
title: "คู่มือเข้ารหัส Secrets ด้วย Mozilla SOPS + Age, ถอดรหัสใน RAM & จำกัดสิทธิ์ SSH Forced Command + Chroot SFTP บน CI-CD"
type: Engineering Guide
category: "09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)"
tags:
  - sops
  - age-encryption
  - secrets-management
  - docker-compose
  - github-actions
  - ssh-forced-command
  - chroot-sftp
  - least-privilege
  - devsecops
updated: 2026-12-09
---

# 🔐 คู่มือเข้ารหัส Secrets ด้วย `Mozilla SOPS + Age`, ถอดรหัสใน RAM & จำกัดสิทธิ์ `SSH Forced Command` + `Chroot SFTP` บน CI/CD

> **เป้าหมายทางวิศวกรรม:** กำจัดปัญหาการวางไฟล์ความลับ `.env` แบบ Plaintext บน Git Repository, บนฮาร์ดดิสก์ของ Production Server, และลดความเสียหายหาก SSH Deploy Key ของระบบ CI/CD หลุดรั่ว ด้วยหลักการ **Zero-Disk Secrets** และ **Principle of Least Privilege**

---

## 1. การเข้ารหัสไฟล์ `.env` ด้วย `Mozilla SOPS` ร่วมกับกุญแจ `age`

**SOPS (`Secrets OPerationS`)** ของ Mozilla จะเข้ารหัสเฉพาะ **"ค่าข้อมูล (Values)"** แต่ยังคง **"โครงสร้างชื่อตัวแปร (Keys)"** เอาไว้ ทำให้ทำ Code Review / Git Diff ได้สะดวกและเก็บไฟล์ `.env.enc` ไว้บน Git Repository ได้อย่างปลอดภัย โดยจับคู่กับ **`age`** ซึ่งเป็นระบบเข้ารหัสยุคใหม่ที่รวดเร็วและปลอดภัยกว่า PGP

### 1.1 ติดตั้ง `sops` และ `age`
- **macOS (Homebrew):**
  ```bash
  brew install sops age
  ```
- **Linux (Ubuntu / Debian):**
  ```bash
  sudo apt update && sudo apt install age -y
  wget https://github.com/getsops/sops/releases/download/v3.9.0/sops-v3.9.0.linux.amd64 -O /usr/local/bin/sops
  sudo chmod +x /usr/local/bin/sops
  ```

### 1.2 สร้างคู่กุญแจ `age` (`Public Key` & `Private Key`)
```bash
mkdir -p ~/.sops
age-keygen -o ~/.sops/key.txt
```
- ไฟล์ `~/.sops/key.txt` คือ **Private Key** (ห้ามเปิดเผยเด็ดขาด) เมื่อเปิดดูด้านในจะเห็นบรรทัด `# public key: age1...` ให้คัดลอกค่า `age1...` นั้นมาใช้

### 1.3 ตั้งค่า `.sops.yaml` และเข้ารหัสไฟล์ `.env` ➔ `.env.enc`
สร้างไฟล์ `.sops.yaml` ไว้ในโฟลเดอร์โปรเจกต์:
```yaml
creation_rules:
  - path_regex: \.env$
    age: "age1YOUR_PUBLIC_KEY_HERE_XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"
```

เข้ารหัสและแก้ไขความลับโดยไม่ต้องสร้างไฟล์ Plaintext ทิ้งไว้:
```bash
# 1. ชี้ตำแหน่ง Private Key ให้ระบบรู้จัก
export SOPS_AGE_KEY_FILE=~/.sops/key.txt

# 2. เข้ารหัสไฟล์ .env ต้นฉบับเป็น .env.enc (หลังสร้างเสร็จ ให้ลบไฟล์ .env ทิ้งแล้วเก็บเฉพาะ .env.enc ขึ้น Git)
sops -e .env > .env.enc

# 3. เวลาต้องการแก้ไขค่าความลับในอนาคต ให้เปิดแก้ผ่าน SOPS โดยตรง (เมื่อกด Save ระบบจะเข้ารหัสกลับให้อัตโนมัติ)
sops .env.enc
```

---

## 2. เทคนิคถอดรหัส `.env.enc` ส่งเข้า `Docker Compose` ผ่าน RAM โดยไม่แตะฮาร์ดดิสก์ (Zero-Disk Decryption)

แทนที่จะรัน `sops -d .env.enc > .env` ซึ่งทิ้งไฟล์ Plaintext ไว้บนดิสก์ของเซิร์ฟเวอร์ ให้ใช้ 2 เทคนิคนี้เพื่อให้รหัสผ่านอยู่ในหน่วยความจำชั่วคราว (RAM) เท่านั้น:

### วิธีที่ 1: Shell Process Substitution `<(...)` (แนะนำที่สุด — ไม่ต้องแก้ไฟล์ Compose)
นำบรรทัด `env_file: - .env` ออกจาก `docker-compose.yml` แล้วส่งไฟล์เสมือนจาก RAM (`/dev/fd/`) เข้าพารามิเตอร์ `--env-file` โดยตรง:
```bash
docker compose --env-file <(sops -d .env.enc) up -d
```
- **กลไก:** Shell (Bash/Zsh) ถอดรหัสผ่านท่อใน RAM ส่งเข้า Docker ทันที ข้อมูลความลับไม่ถูกเขียนลงพื้นผิวฮาร์ดดิสก์แม้แต่ไบต์เดียว

### วิธีที่ 2: ใช้คำสั่ง `sops exec-env`
กำหนดการรับค่าใน `docker-compose.yml`:
```yaml
services:
  sonic-hunter:
    # ... ค่าอื่นๆ เหมือนเดิม ...
    environment:
      - FW_IP=${FW_IP}
      - FW_PORT=${FW_PORT}
      - FW_USERNAME=${FW_USERNAME}
      - FW_PASSWORD=${FW_PASSWORD}
      - WEBHOOK_URL=${WEBHOOK_URL}
      - SCAN_INTERVAL=${SCAN_INTERVAL}
```
แล้วสั่งรันผ่านเกราะห่อหุ้มของ SOPS:
```bash
sops exec-env .env.enc "docker compose up -d"
```

---

## 3. การผสาน `SOPS` เข้ากับ `GitHub Actions` เพื่อทำ Automated Deployment ผ่าน SSH

เก็บเฉพาะไฟล์ `.env.enc` ไว้ใน Git Repo และเก็บกุญแจไว้ใน **GitHub Repository Secrets** (`Settings > Secrets and variables > Actions`):
- `SOPS_AGE_KEY`: เนื้อหาทั้งหมดในไฟล์ `key.txt`
- `SERVER_HOST`: IP ของ Production Server
- `SERVER_USER`: ชื่อผู้ใช้ SSH (เช่น `deployer`)
- `SSH_PRIVATE_KEY`: กุญแจ SSH Private Key สำหรับ Deploy

ตัวอย่างไฟล์ `.github/workflows/deploy.yml`:
```yaml
name: Secure Deploy via SSH

on:
  push:
    branches:
      - main

jobs:
  deploy:
    name: Decrypt & Deploy to Production
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Code
        uses: actions/checkout@v4

      - name: Install SOPS
        run: |
          curl -LO https://github.com/getsops/sops/releases/download/v3.9.0/sops-v3.9.0.linux.amd64
          sudo mv sops-v3.9.0.linux.amd64 /usr/local/bin/sops
          sudo chmod +x /usr/local/bin/sops

      - name: Decrypt .env.enc on Ephemeral Runner
        env:
          SOPS_AGE_KEY: ${{ secrets.SOPS_AGE_KEY }}
        run: |
          sops -d .env.enc > .env
          echo "Decryption completed on ephemeral runner."

      - name: SCP Transfer to Production Server
        uses: appleboy/scp-action@v0.1.7
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          source: "docker-compose.yml,.env,scanner.py,Dockerfile,requirements.txt"
          target: "/opt/sonic-hunter"
          overwrite: true

      - name: Trigger Deployment via SSH
        uses: appleboy/ssh-action@v1.0.3
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          script: |
            cd /opt/sonic-hunter
            docker compose down
            docker compose up -d --build
```
- **ข้อดีด้านความปลอดภัย:** ไฟล์ `.env` มีชีวิตอยู่ชั่วคราวเฉพาะบน Ephemeral GitHub Runner ที่ถูกทำลายทิ้งทันทีเมื่องานจบ, ลำเลียงผ่านท่อ SSH ที่เข้ารหัส, ไม่ต้องติดตั้ง SOPS หรือวาง `Age Private Key` ทิ้งไว้บน Production Server และทำ **Key Rotation** ได้ทันทีที่จุดเดียว

---

## 4. การล็อกสิทธิ์กุญแจ SSH บน Production Server ด้วย `Forced Command`

หากปล่อยให้ `SSH_PRIVATE_KEY` ของ CI/CD มีสิทธิ์ระดับ Interactive Shell ปกติ ถ้ากุญแจหลุด ผู้โจมตีจะสั่งรันคำสั่งใดก็ได้บนเซิร์ฟเวอร์ เราจึงต้องใช้ **`Forced Command`** บังคับให้กุญแจดอกนั้นรันได้เฉพาะ Wrapper Script ที่กำหนดเท่านั้น

### ขั้นที่ 1: สร้าง Wrapper Script บน Production Server (`/opt/sonic-hunter/deploy.sh`)
```bash
#!/bin/bash
echo "Starting automated Docker Compose deployment..."
cd /opt/sonic-hunter || exit 1

# อนุญาตให้รันเฉพาะคำสั่งที่กำหนดไว้ตายตัวเท่านั้น
/usr/bin/docker compose down
/usr/bin/docker compose up -d --build

echo "Deployment completed. Closing connection."
```
```bash
chmod +x /opt/sonic-hunter/deploy.sh
```

### ขั้นที่ 2: ล็อกเงื่อนไขใน `~/.ssh/authorized_keys`
เปิดไฟล์ `~/.ssh/authorized_keys` ของผู้ใช้ฝั่ง Server แล้วเติมเงื่อนไขด้านล่างนี้ไว้ **หน้าสุดของบรรทัด Public Key** (ให้อยู่ในบรรทัดเดียวกันยาวต่อเนื่อง):
```text
command="/opt/sonic-hunter/deploy.sh",no-port-forwarding,no-X11-forwarding,no-agent-forwarding,no-pty ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI...
```
- บล็อกทั้งการทำ Port Forwarding, X11, Agent Forwarding และปิด Interactive TTY (`no-pty`) อย่างสมบูรณ์
- ในฝั่ง `GitHub Actions` ขั้นตอน `appleboy/ssh-action` เพียงส่ง `script: "echo Triggering deployment..."` เพื่อกระตุ้นการเชื่อมต่อ ระบบจะบังคับรัน `deploy.sh` ทันที

> ⚠️ **ข้อควรระวังสำคัญ:** เมื่อกุญแจดอกนี้ถูกล็อกด้วย `Forced Command` การโอนไฟล์ด้วย **`SCP` ผ่านกุญแจดอกเดียวกันจะล้มเหลว** (เพราะ SCP อาศัยการรันคำสั่งย่อยฝั่งปลายทาง) วิธีแก้มาตรฐานคือ: **(ก)** ให้ `deploy.sh` สั่ง `git pull` ด้วย Deploy Key ของตัวเอง หรือ **(ข)** แยกกุญแจ SSH อีกดอกสำหรับ **`Restricted Chroot SFTP`** โดยเฉพาะตามหัวข้อที่ 5

---

## 5. การสร้างกุญแจแยกสำหรับ `Restricted SFTP (Chroot SFTP)` จำกัดสิทธิ์เฉพาะโฟลเดอร์

เพื่อให้บอท CI/CD อัปโหลดไฟล์คอนฟิกได้เฉพาะในโฟลเดอร์ที่กำหนด โดยไม่มีสิทธิ์เปิด Shell หรือเดินดูไฟล์ส่วนอื่นของ OS เลย:

### ขั้นที่ 1: สร้างกลุ่มและบัญชีผู้ใช้งานเฉพาะสำหรับ SFTP (ปิด Shell `/bin/false`)
```bash
sudo groupadd sftp_users
sudo mkdir -p /opt/sftp/sonic-hunter
sudo useradd -g sftp_users -s /bin/false -d /opt/sftp/sonic-hunter sftp_deployer
id sftp_deployer
```

### ขั้นที่ 2: ตั้งค่าสิทธิ์ตามกฎเหล็กของ OpenSSH `ChrootDirectory`
> **กฎของ OpenSSH:** โฟลเดอร์ที่เป็นจุด `Chroot` (คุกขังผู้ใช้) **ต้องมีเจ้าของเป็น `root:root` และสิทธิ์ `755` (ห้ามคนอื่นเขียนทับเด็ดขาด)** แล้วจึงสร้างโฟลเดอร์ย่อยด้านในให้ `sftp_deployer` มีสิทธิ์เขียนไฟล์ได้จริง

```bash
# 1. โฟลเดอร์หลักและจุด Chroot ต้องเป็น root:root (755)
sudo chown root:root /opt/sftp
sudo chmod 755 /opt/sftp
sudo chown root:root /opt/sftp/sonic-hunter
sudo chmod 755 /opt/sftp/sonic-hunter

# 2. สร้างโฟลเดอร์ย่อย uploads ด้านในให้ sftp_deployer เขียนไฟล์ได้
sudo mkdir -p /opt/sftp/sonic-hunter/uploads
sudo chown sftp_deployer:sftp_users /opt/sftp/sonic-hunter/uploads
sudo chmod 755 /opt/sftp/sonic-hunter/uploads
```

### ขั้นที่ 3: ผูกกุญแจ SSH เฉพาะสำหรับ SFTP (`sftp_key`)
สร้างคู่กุญแจใหม่บนเครื่องผู้ดูแล (`ssh-keygen -t ed25519 -f sftp_key`) แล้วนำ `sftp_key.pub` ไปวางบนเซิร์ฟเวอร์:
```bash
sudo mkdir -p /home/sftp_deployer/.ssh
sudo nano /home/sftp_deployer/.ssh/authorized_keys   # วางเนื้อหาจาก sftp_key.pub
sudo chown -R sftp_deployer:sftp_users /home/sftp_deployer/.ssh
sudo chmod 700 /home/sftp_deployer/.ssh
sudo chmod 600 /home/sftp_deployer/.ssh/authorized_keys
```

### ขั้นที่ 4: ตั้งค่ากรงขัง `Match Group` ใน `/etc/ssh/sshd_config`
เพิ่มไว้ท้ายสุดของไฟล์ `/etc/ssh/sshd_config`:
```sshconfig
Match Group sftp_users
    ChrootDirectory /opt/sftp/sonic-hunter
    ForceCommand internal-sftp
    X11Forwarding no
    AllowTcpForwarding no
    PubkeyAuthentication yes
```
รีสตาร์ทและตรวจสอบสถานะบริการ SSH:
```bash
sudo systemctl restart ssh
sudo systemctl status ssh
```
จากนั้นนำ `sftp_key` ไปเก็บเป็น `SFTP_PRIVATE_KEY` ใน GitHub Secrets เพื่อส่งไฟล์เข้า `/uploads` ผ่านพอร์ต SFTP ได้อย่างปลอดภัยโดยที่คีย์นี้ไม่สามารถรันคำสั่งใดๆ บน OS ได้เลย
