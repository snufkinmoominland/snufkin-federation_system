---
title: "สถาปัตยกรรม Cyber Deception & Honeytokens ดักจับ AI Attack ร่วมกับ SOAR EDR Webhook (Flask-Gunicorn-Nginx-Fail2Ban)"
type: Architecture & SOAR Guide
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - cyber-deception
  - honeytoken
  - honeypot
  - ai-driven-attack
  - soar
  - edr-isolation
  - flask
  - gunicorn
  - nginx
  - systemd
  - fail2ban
updated: 2026-12-09
---

# 🕸️ สถาปัตยกรรม `Cyber Deception` & `Honeytokens` ดักจับ AI Attack ร่วมกับ `SOAR EDR Webhook` (`Flask` + `Gunicorn` + `Nginx` + `Fail2Ban`)

> **หลักคิดเชิงยุทธศาสตร์ ("Complexity Is Fragile"):** การโจมตีที่ขับเคลื่อนด้วย AI (`AI-Driven Attack`) พึ่งพาการสำรวจข้อมูลอัตโนมัติ (`Automated Reconnaissance`) และการตัดสินใจเชิงตรรกะเพื่อต่อยอด `Exploit Chain` หากเราป้อนข้อมูลลวงที่สมจริง (`Deception Technology` & `Honeytokens`) เข้าไปในอัลกอริทึมของแฮกเกอร์ AI จะนำเหยื่อล่อนั้นไปใช้งานต่อและเปิดเผยตัวตนทันทีโดยมีอัตรา **False Positive แทบเป็นศูนย์**

---

## 1. การออกแบบกับดัก `Deception Technology` 3 ระดับในเครือข่ายองค์กร

1. **ระดับเครื่องลูกข่าย (`Endpoint Breadcrumbs`):**
   - **Decoy Credentials & API Keys:** ฝังรหัสผ่านจำลอง, `AWS Keys`, หรือ `SSH Keys` ไว้ในหน่วยความจำ ไฟล์ Configuration หรือ Source Code ทันทีที่มีการนำคีย์ปลอมไปยืนยันตัวตน ระบบจะแจ้งเตือนและบล็อก IP ทันที
   - **Document Beacons (`Honeytokens` ระดับไฟล์):** สร้างโฟลเดอร์และเอกสารล่อเป้าที่สอดคล้องกับธุรกิจจริง เช่น `Biotech_Procurement_TOR_Confidential/Draft_TOR_Biotechnology_Procurement.docx` พร้อมฝังสคริปต์ `Web Bug` ที่ยิงสัญญาณ (`Beacon`) ระบุ Source IP, User-Agent และพิกัดกลับมายัง SOC ทันทีที่ไฟล์ถูกดึงออกไปเปิด
2. **ระดับเครือข่ายและโครงสร้างพื้นฐาน (`Network & Infrastructure Deception`):**
   - **Shadow Networks (`High-Interaction Honeypots`):** จำลองเซิร์ฟเวอร์หรือโครงข่ายที่มีความซับซ้อนและดูมีมูลค่าสูง เพื่อดูดซับเวลาและทรัพยากรประมวลผลของ AI ผู้โจมตีให้ติดหล่มวิเคราะห์ระบบที่ไม่มีอยู่จริง
   - **Decoy Databases:** แทรกตารางหรือฟิลด์ข้อมูลจัดซื้อจัดจ้างปลอมลงในฐานข้อมูลจริง ซึ่งไม่มีแอปพลิเคชันจริงตัวใดขององค์กรเรียกใช้ หากเกิด `SELECT` มายังตารางนี้ แปลว่ากำลังเกิด **Data Exfiltration** แน่นอน 100%
3. **ระดับการจัดการสิทธิ์ (`Active Directory Deception`):**
   - **Honey-Admins:** สร้างบัญชีผู้ใช้ใน AD ที่มีชื่อคล้ายผู้ดูแลระบบหรือ Service Account และดูเหมือนมีสิทธิ์สูงแต่ไม่ได้ใช้งานจริง เพื่อดักจับพฤติกรรมการสแกนบัญชี การทำ `Kerberoasting` หรือการเรียกขอ `Service Principal Name (SPN)` ตั้งแต่เนิ่นๆ
   - **Fake Shares & GPOs:** วางโฟลเดอร์แชร์จำลองที่เปิดสิทธิ์อ่านได้ บรรจุสคริปต์หลอกล่อที่ดูเหมือนช่วยบายพาสความปลอดภัย
- **กฎเหล็กของการวางกับดัก:** ต้องมีความสมจริงกลมกลืนกับระบบนิเวศธุรกิจจริง (`Authenticity`) และต้อง **หมุนเวียน (`Rotate`) รูปแบบกับดักเสมอ** ไม่ให้อัลกอริทึมฝั่งผู้โจมตีเรียนรู้ Pattern ได้ พร้อมสกัดทั้ง `IoCs` ส่งเข้า TIP/Firewall และถอดรหัส `TTPs` จาก High-Interaction Honeypot มาสร้าง Custom Threat Profile และกฎ SIEM/SOAR อัตโนมัติ (`Automated Feedback Loop`)

---

## 2. สถาปัตยกรรม `Honeytoken SOAR Playbook` 4 ระยะ (Zero-Wait Automated Containment)

เมื่อเอกสารลวง (เช่น `Draft_TOR_Biotechnology_Procurement.docx`) ถูกแตะต้อง ระบบไม่ต้องรอมนุษย์วิเคราะห์เพราะไม่มีการใช้งานจริงตามปกติ:

- **Phase 1 — Ingestion & Triage:** SIEM รับ Alert ระดับ `Critical` จาก Honeytoken ➔ SOAR สกัด `Source IP`, `Hostname`, `Username`, `PID`, และ `C2 Destination IP` อัตโนมัติ
- **Phase 2 — Enrichment & Investigation:** SOAR ยิง API ดึง `Process Tree` จาก EDR เพื่อดู Attack Chain เบื้องหลัง และเทียบ `Destination IP` / `File Hash` กับฐานข้อมูล Threat Intelligence โลก
- **Phase 3 — Automated Containment (ภายในไม่กี่วินาที):**
  1. *Network Isolation:* สั่ง EDR ตัดเครื่องต้นทางออกจากเครือข่าย (`Quarantine`) โดยคงช่องทางคุยกับ Management Server ไว้ทำ Forensics
  2. *Identity Takedown:* สั่ง AD / IAM ระงับบัญชี (`Disable Account`) และเพิกถอนเซสชัน (`Revoke Tokens`) ทันที
  3. *Perimeter Enforcement:* ดัน `C2 IP / Domain` ไปสร้างกฎบล็อกขาออก (`Egress Block`) บน Firewall และ Web Proxy ทั่วทั้งองค์กร
- **Phase 4 — Case Management & Notification:** เปิด Ticket อัตโนมัติพร้อมหลักฐานครบชุด และแจ้งเตือนเข้าแชทหลักของทีม SOC (`"Honeytoken Triggered – Automated Containment Successfully Executed"`)

---

## 3. สคริปต์ Python เชื่อมต่อ `EDR REST API` สำหรับสั่งกักกัน (`Isolate`) และปลดกักกัน (`Unisolate`)

### 3.1 สคริปต์สั่งกักกันเครื่องอัตโนมัติ (`edr_isolate.py`)
```python
import requests
import logging

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

EDR_API_URL = "https://api.your-edr-provider.com/v1/endpoints/isolate"
API_KEY = "YOUR_SECURE_API_TOKEN"

def isolate_network_endpoint(endpoint_id):
    """ส่งคำสั่งกักกันเครือข่ายไปยัง EDR แต่ยังคงช่องทางสื่อสารกับ Management Server ไว้ทำ Forensics"""
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }
    payload = {
        "endpoint_id": endpoint_id,
        "action": "isolate",
        "comment": "Automated isolation triggered by SOAR playbook - Unauthorized access detected"
    }

    try:
        logging.info(f"Initiating network isolation for endpoint ID: {endpoint_id}")
        response = requests.post(EDR_API_URL, headers=headers, json=payload, timeout=10)

        if response.status_code in (200, 201, 202):
            logging.info(f"[SUCCESS] Endpoint {endpoint_id} has been isolated.")
            return True
        else:
            logging.error(f"[FAILED] HTTP {response.status_code} - {response.text}")
            return False

    except requests.exceptions.Timeout:
        logging.error("[TIMEOUT] The EDR API did not respond within the allocated time.")
        return False
    except requests.exceptions.RequestException as e:
        logging.error(f"[ERROR] API Connection failed: {e}")
        return False

if __name__ == "__main__":
    compromised_device_id = "HOST-98765-ABC"
    if isolate_network_endpoint(compromised_device_id):
        print("Isolation process completed successfully.")
    else:
        print("Isolation process failed. Manual intervention required.")
```
- **ข้อแนะนำการใช้งานจริง:** รองรับการต่ออายุ `OAuth 2.0 Access Token` ตามยี่ห้อ EDR, จับคู่ชื่อฟิลด์ Device ID (`agent_id` / `machine_guid` / `sensor_id`) ให้ตรงกับ SIEM Alert, และตั้ง Fallback แจ้งเตือน SOC ทันทีหาก API ตอบล้มเหลว

### 3.2 สคริปต์ปลดการกักกันเครื่อง (`edr_unisolate.py`) — บังคับหลักการ `Human-in-the-Loop`
> ⚠️ **กฎความปลอดภัย:** การกักกัน (`Isolate`) ทำอัตโนมัติได้ทันที แต่การปลดกักกัน (`Unisolate`) **ห้ามตั้งอัตโนมัติเต็มรูปแบบโดยไม่มีคนตรวจ** ต้องผูกกับการกดยืนยัน (`Approve`) ในระบบ Ticket หลังตรวจผลสแกน (`Health Check`) สะอาด 100% แล้วเท่านั้น

```python
import requests
import logging

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

EDR_API_URL = "https://api.your-edr-provider.com/v1/endpoints/unisolate"
API_KEY = "YOUR_SECURE_API_TOKEN"

def remove_network_isolation(endpoint_id):
    """ส่งคำสั่งปลดกักกันเครือข่ายไปยัง EDR เพื่อนำเครื่องที่คลีนแล้วกลับเข้าสู่ระบบ"""
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }
    payload = {
        "endpoint_id": endpoint_id,
        "action": "unisolate",
        "comment": "Remediation complete. Approved to remove network isolation."
    }

    try:
        logging.info(f"Initiating isolation removal for endpoint ID: {endpoint_id}")
        response = requests.post(EDR_API_URL, headers=headers, json=payload, timeout=10)

        if response.status_code in (200, 201, 202):
            logging.info(f"[SUCCESS] Isolation removed. Endpoint {endpoint_id} is back on the network.")
            return True
        else:
            logging.error(f"[FAILED] HTTP {response.status_code} - {response.text}")
            return False

    except requests.exceptions.Timeout:
        logging.error("[TIMEOUT] The EDR API did not respond within the allocated time.")
        return False
    except requests.exceptions.RequestException as e:
        logging.error(f"[ERROR] API Connection failed: {e}")
        return False
```

---

## 4. ระบบ `Flask Webhook API` รับคำสั่งปลดกักกันเมื่อกด `Approved` บน Jira พร้อมแจ้งเตือนการยิงสแกน

ไฟล์ `app.py` (ผสานการตรวจสอบ Bearer Token, ตรวจสถานะ Ticket `Approved`, และยิงแจ้งเตือนเข้า Slack/Teams ทันทีที่มีผู้ไม่มีสิทธิ์พยายามยิงสแกน Webhook):

```python
from flask import Flask, request, jsonify
import requests
import logging
import os

app = Flask(__name__)
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

WEBHOOK_SECRET = os.environ.get("WEBHOOK_SECRET", "super-secret-token-for-jira")
EDR_API_URL = os.environ.get("EDR_API_URL", "https://api.your-edr-provider.com/v1/endpoints/unisolate")
EDR_API_KEY = os.environ.get("EDR_API_KEY", "YOUR_SECURE_API_TOKEN")
SLACK_TEAMS_WEBHOOK_URL = os.environ.get("SLACK_TEAMS_WEBHOOK_URL", "https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK")

def send_security_alert(client_ip, reason):
    """ส่งแจ้งเตือนไปยังทีม SOC เมื่อพบความพยายามยิง Webhook โดยไม่มีสิทธิ์หรือผิดรูปแบบ"""
    message = f"🚨 *SECURITY ALERT:* ตรวจพบการยิง Webhook ผิดปกติ\n*IP ต้นทาง:* {client_ip}\n*สาเหตุ:* {reason}"
    try:
        requests.post(SLACK_TEAMS_WEBHOOK_URL, json={"text": message}, timeout=3)
    except Exception as e:
        logging.error(f"Failed to send alert: {e}")

def remove_network_isolation(endpoint_id):
    headers = {
        "Authorization": f"Bearer {EDR_API_KEY}",
        "Content-Type": "application/json"
    }
    payload = {
        "endpoint_id": endpoint_id,
        "action": "unisolate",
        "comment": "Approved via ticketing system webhook."
    }
    try:
        response = requests.post(EDR_API_URL, headers=headers, json=payload, timeout=10)
        return response.status_code in (200, 201, 202)
    except Exception as e:
        logging.error(f"EDR API Error: {e}")
        return False

@app.route('/webhook/jira-unisolate', methods=['POST'])
def handle_jira_webhook():
    client_ip = request.headers.get('X-Real-IP', request.remote_addr)
    auth_header = request.headers.get('Authorization')

    # 1. Security Check: ตรวจสอบ Authorization Bearer Token
    if not auth_header or auth_header != f"Bearer {WEBHOOK_SECRET}":
        logging.warning(f"Unauthorized access attempt from {client_ip}")
        send_security_alert(client_ip, "Invalid or missing Authorization Token")
        return jsonify({"status": "error", "message": "Unauthorized"}), 401

    # 2. Extract JSON Payload
    data = request.get_json(silent=True)
    if not data:
        send_security_alert(client_ip, "Empty or invalid JSON payload format")
        return jsonify({"status": "error", "message": "Invalid JSON payload"}), 400

    ticket_status = data.get('issue', {}).get('fields', {}).get('status', {}).get('name')
    endpoint_id = data.get('issue', {}).get('fields', {}).get('customfield_10001')

    # 3. Logic Check: ทำงานเฉพาะเมื่อ Ticket ถูกเปลี่ยนสถานะเป็น Approved เท่านั้น
    if ticket_status != 'Approved':
        logging.info(f"Ticket status is '{ticket_status}'. Waiting for 'Approved'.")
        return jsonify({"status": "ignored", "message": "Ticket not in Approved state"}), 200

    if not endpoint_id:
        logging.error("Approved ticket is missing the Endpoint ID.")
        return jsonify({"status": "error", "message": "Missing endpoint_id in ticket"}), 400

    # 4. Execution: สั่งปลดกักกันไปยัง EDR
    logging.info(f"Ticket approved. Proceeding to unisolate endpoint: {endpoint_id}")
    if remove_network_isolation(endpoint_id):
        return jsonify({"status": "success", "message": f"Endpoint {endpoint_id} unisolated successfully"}), 200
    else:
        return jsonify({"status": "error", "message": "Failed to communicate with EDR"}), 500
```

สร้างไฟล์จุดเริ่มต้น `wsgi.py` สำหรับ WSGI Server:
```python
from app import app

if __name__ == "__main__":
    app.run()
```

---

## 5. การนำขึ้น Production อย่างปลอดภัย (`Gunicorn` + `Systemd OnFailure` + `Nginx` + `Fail2Ban`)

ห้ามใช้ Flask Development Server บน Production เด็ดขาด ให้แยกหน้าที่ชัดเจน: **Nginx** รับโหลด/บังคับ HTTPS/จำกัด IP ➔ ส่งผ่าน **Unix Socket** ➔ **Gunicorn** บริหาร Workers ➔ **Systemd** คุมโปรเซสและแจ้งเตือนเมื่อล่ม ➔ **Fail2Ban** แบน IP ที่ยิงผิดซ้ำๆ ระดับ Firewall

### 5.1 ตั้งค่า `Systemd Service` พร้อมระบบแจ้งเตือนเมื่อเซอร์วิสล่ม (`OnFailure`)
1. สร้างสคริปต์แจ้งเตือน `/usr/local/bin/alert-webhook.sh`:
   ```bash
   #!/bin/bash
   SERVICE_NAME=$1
   ALERT_URL="https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK"
   MESSAGE="⚠️ *CRITICAL ALERT:* ตรวจพบ Service \`$SERVICE_NAME\` หยุดทำงานกะทันหันบน Production!"
   curl -X POST -H 'Content-type: application/json' --data "{\"text\": \"$MESSAGE\"}" "$ALERT_URL"
   ```
   ```bash
   sudo chmod +x /usr/local/bin/alert-webhook.sh
   ```
2. สร้าง Template Service `/etc/systemd/system/service-alert@.service`:
   ```ini
   [Unit]
   Description=Send Alert on Service Failure

   [Service]
   Type=oneshot
   ExecStart=/usr/local/bin/alert-webhook.sh %i
   ```
3. สร้างไฟล์เซอร์วิสหลัก `/etc/systemd/system/edr-webhook.service` (ผูกกับ Unix Socket แทนการเปิดพอร์ต TCP 5000 ทิ้งไว้):
   ```ini
   [Unit]
   Description=Gunicorn instance to serve EDR Webhook
   After=network.target
   OnFailure=service-alert@%n.service

   [Service]
   User=youruser
   Group=www-data
   WorkingDirectory=/home/youruser/webhook-project
   Environment="PATH=/home/youruser/webhook-project/venv/bin"
   Environment="WEBHOOK_SECRET=your_super_secret_token"
   Environment="EDR_API_KEY=your_edr_api_token"
   ExecStart=/home/youruser/webhook-project/venv/bin/gunicorn --workers 3 --bind unix:webhook.sock -m 007 wsgi:app

   [Install]
   WantedBy=multi-user.target
   ```
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now edr-webhook
   ```

### 5.2 ตั้งค่า `Nginx Reverse Proxy` (ซ่อนเวอร์ชัน + จำกัด IP เฉพาะระบบ Jira + บังคับ HTTPS & UFW)
ไฟล์ `/etc/nginx/sites-available/edr-webhook`:
```nginx
server {
    listen 80;
    server_name webhook.yourdomain.com;

    # ซ่อนเวอร์ชัน Nginx ป้องกัน Automated Reconnaissance
    server_tokens off;

    location /webhook/jira-unisolate {
        # อนุญาตเฉพาะ IP ของเซิร์ฟเวอร์ระบบ Ticket เท่านั้น
        allow 192.168.1.100;
        allow 203.0.113.50;
        deny all;

        include proxy_params;
        proxy_pass http://unix:/home/youruser/webhook-project/webhook.sock;
    }
}
```
เปิดใช้งาน HTTPS ด้วย Let's Encrypt และล็อกพอร์ตด้วย UFW:
```bash
sudo ln -s /etc/nginx/sites-available/edr-webhook /etc/nginx/sites-enabled
sudo nginx -t && sudo systemctl restart nginx

sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d webhook.yourdomain.com

sudo ufw allow 'Nginx Full'
sudo ufw allow OpenSSH
sudo ufw enable
```

### 5.3 ตั้งค่า `Fail2Ban` บล็อก IP ที่ยิง Webhook ติด `401 / 403` ซ้ำๆ ระดับ Firewall & วิธีปลดแบน (`Unban`)

1. **สร้าง Filter `/etc/fail2ban/filter.d/nginx-webhook-auth.conf`:**
   ```ini
   [Definition]
   # ดักจับ IP ที่ยิง GET หรือ POST เข้ามาที่ /webhook/ แล้วได้ HTTP 401 หรือ 403
   failregex = ^<HOST> -.*"(GET|POST) /webhook/.*" (401|403) .*$
   ignoreregex =
   ```
   ทดสอบ Regex กับไฟล์ Log จริง:
   ```bash
   fail2ban-regex /var/log/nginx/access.log /etc/fail2ban/filter.d/nginx-webhook-auth.conf
   ```
2. **สร้าง Jail ใน `/etc/fail2ban/jail.local`** (ผิดครบ 3 ครั้งใน 60 วินาที สั่งแบน IP ทันทีนาน 1 ชั่วโมง = 3,600 วินาที พร้อมตั้ง `ignoreip` ป้องกันการแบนทีมงานตัวเองซ้ำ):
   ```ini
   [DEFAULT]
   ignoreip = 127.0.0.1/8 ::1 192.168.1.100

   [nginx-webhook-auth]
   enabled  = true
   port     = http,https
   filter   = nginx-webhook-auth
   logpath  = /var/log/nginx/access.log
   maxretry = 3
   findtime = 60
   bantime  = 3600
   ```
3. **รีสตาร์ท ตรวจสอบรายการแบน และคำสั่งปลดล็อก IP กรณีเกิด False Positive (`unbanip`):**
   ```bash
   sudo systemctl restart fail2ban

   # 1. เช็กสถานะและดูรายชื่อ Banned IP list
   sudo fail2ban-client status nginx-webhook-auth

   # 2. สั่งปลดแบน IP ทันที (คืนค่า 1 แปลว่าปลดบล็อกสำเร็จ)
   sudo fail2ban-client set nginx-webhook-auth unbanip 192.168.1.100
   ```
