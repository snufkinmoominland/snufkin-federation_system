---
title: "เครื่องมือที่ 12: ScoutSuite (Multi-Cloud Security Auditing Tool)"
type: Tool
category: "10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science"
tags:
  - scoutsuite
  - cloud-security
  - aws
  - azure
  - gcp
  - cspm
  - misconfiguration
updated: 2026-12-04
---

# ☁️ เครื่องมือที่ 12: ScoutSuite (Multi-Cloud Security Auditing Tool)

> เชื่อมโยงกลับสู่แผนที่หลัก: [[Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)]]

เครื่องมือตรวจสอบการตั้งค่าที่ผิดพลาด (Cloud Misconfiguration) แบบหลายผู้ให้บริการ ทั้งบน **AWS**, **Microsoft Azure**, และ **Google Cloud Platform (GCP)**

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — ScoutSuite (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**ScoutSuite** ใช้ตอบคำถามสำคัญในยุคที่องค์กรย้ายเซิร์ฟเวอร์และฐานข้อมูลขึ้น Cloud ว่า:
> *"บัญชี AWS, Azure หรือ Google Cloud ขององค์กรมีการตั้งค่าสิทธิ์ (IAM) ที่หละหลวม มีถังเก็บข้อมูล (S3 Bucket / Storage Blob) ที่เผลอเปิดเป็นสาธารณะ หรือมี Security Group เปิดพอร์ตอันตรายทิ้งไว้โดยไม่รู้ตัวหรือไม่?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
ต่างจาก Nmap ที่ต้องยิงแพ็กเก็ตสแกนจากภายนอกเข้ามาหา IP ทีละตัว ScoutSuite ใช้วิธี **API-Driven Read-Only Auditing**:
- **Cloud Provider SDK Integration:** ใช้สิทธิ์อ่านอย่างเดียว (Read-only Credentials / IAM Role) เชื่อมต่อผ่าน API อย่างเป็นทางการของผู้ให้บริการคลาวด์ (เช่น `boto3` ของ AWS) เพื่อดึงข้อมูล Metadata และการตั้งค่าของทุกเซอร์วิสในทุก Region ออกมาเก็บไว้ในเครื่อง
- **Rule-Based Evaluation Engine:** นำไฟล์คอนฟิกที่ดึงมาเทียบกับชุดกฎมาตรฐานความปลอดภัย (เช่น **CIS Benchmarks** และ Cloud Best Practices) เพื่อแยกแยะความเสี่ยงเป็นระดับ **Danger (สีแดง)** และ **Warning (สีเหลือง)**
- **Offline HTML Report Generation:** ประมวลผลทั้งหมดแบบออฟไลน์แล้วสร้างรายงานเชิงโต้ตอบในรูปแบบไฟล์ HTML/JavaScript ทำให้ไล่คลิกดูความเชื่อมโยงระหว่าง IAM Policy, Network ACL และ Storage Permissions ได้ในหน้าต่างเบราว์เซอร์เดียว

### 3. ขั้นตอนการใช้งานและคำสั่งหลัก
1. **เตรียมสิทธิ์การเข้าถึงแบบ Read-Only (ตัวอย่างฝั่ง AWS CLI):**
   ```bash
   aws configure --profile audit-profile
   ```
   *(ใส่ Access Key ID และ Secret Access Key ที่มีสิทธิ์เพียง `SecurityAudit` หรือ `ReadOnlyAccess`)*
2. **สั่งสแกนและสร้างรายงานความเสี่ยงทั้งหมด:**
   ```bash
   scout aws --profile audit-profile --report-dir ./aws_audit_report
   ```
   *(สำหรับคลาวด์เจ้าอื่น ใช้ `scout azure --cli` หรือ `scout gcp --user-account`)*
3. **เปิดดูรายงานผลลัพธ์บนเบราว์เซอร์:**
   ```bash
   firefox ./aws_audit_report/scoutsuite-report/report.html
   ```
   *(จุดที่ต้องตรวจเป็นอันดับแรกคือ **IAM** สิทธิ์ `*` เกินจำเป็น, **S3 / Storage** ที่เปิด Public Read/Write, และ **EC2 / VPC Security Group** ที่เปิด `0.0.0.0/0` บนพอร์ต 22, 3389, 3306)*

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **ขอสิทธิ์ระดับ Admin ในการสแกน:** ScoutSuite ต้องการเพียงสิทธิ์ **Read-Only** (`SecurityAudit` บน AWS หรือ `Reader` บน Azure) การขอสิทธิ์ Administrator มาใช้สแกนเป็นการเพิ่มความเสี่ยงโดยไม่จำเป็น
- **เข้าใจผิดว่า ScoutSuite ใช้ยิงโจมตีจากภายนอกได้:** ScoutSuite เป็นเครื่องมือตรวจสอบจากมุมมองภายในบัญชี (**Authenticated Audit**) ไม่ใช่เครื่องมือสุ่มหา S3 Bucket สาธารณะโดยไม่มีบัญชี
- **API Rate Limiting บนบัญชีขนาดใหญ่:** หากองค์กรมี EC2 หรือ Lambda นับพันตัว การยิง API รัวๆ อาจติด Rate Limit ควรใช้ `--max-workers` ลดจำนวน Thread หรือระบุเฉพาะเซอร์วิสด้วย `--services s3 iam ec2`

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** ระบบบันทึกประวัติ API ของคลาวด์ (**AWS CloudTrail**, **Azure Activity Log**, **GCP Cloud Audit Logs**) จะบันทึกการเรียก API ตระกูล `Describe*`, `List*` และ `Get*` จำนวนมากต่อเนื่องกันจาก IP หรือ IAM User ที่รัน ScoutSuite
- **แนวทางรับมือ:** ใช้หลักการ **Least Privilege** กับทุกบัญชีและ Service Role, เปิดใช้งาน **Block Public Access** ระดับบัญชีสำหรับพื้นที่เก็บข้อมูล (S3 / Blob), และตั้งแจ้งเตือนผ่าน CloudTrail / GuardDuty เมื่อมีการเรียก API สำรวจสิทธิ์ (`iam:GetAccountAuthorizationDetails`) จาก IP ที่ไม่รู้จัก

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **Prowler — ตัวทดแทนสาย CLI ที่โดดเด่นเรื่องมาตรฐาน Compliance และ CI/CD**
   - โดดเด่นด้านการตรวจสอบตามข้อบังคับอย่างละเอียด (CIS, PCI-DSS, HIPAA, SOC2, ISO 27001) และส่งออกเป็น JSON/CSV เพื่อต่อเข้ากับระบบอัตโนมัติหรือ SIEM
2. **Pacu — ตัวต่อยอดเชิงรุกสำหรับจำลองการโจมตีและยกระดับสิทธิ์บน AWS**
   - เปรียบเสมือน "Metasploit ของ AWS" เมื่อ ScoutSuite ชี้ว่ามี IAM Policy ที่ตั้งค่าอ่อนแอ (เช่น `iam:PassRole` หรือ `iam:AttachUserPolicy`) ผู้ทดสอบจะนำสิทธิ์นั้นไปจำลองการยกระดับสิทธิ์จริงใน **Pacu**
3. **TruffleHog / Gitleaks — ตัวเปิดทางต้นน้ำสำหรับค้นหา Cloud API Keys ที่หลุดในซอร์สโค้ด**
   - กวาดหา `AKIA...` (AWS Access Key) หรือ Service Account JSON ที่นักพัฒนาเผลอ Commit ขึ้น GitHub หรือทิ้งไว้ใน Container Image
4. **Trivy — ตัวคู่ขนานสำหรับสแกนช่องโหว่ใน Container, Docker Image และ Infrastructure-as-Code**
   - ในขณะที่ ScoutSuite ตรวจฝั่ง Cloud Control Plane ตัว **Trivy** จะช่วยอุดช่องโหว่ชั้นแอปพลิเคชันและ IaC โดยสแกนหา CVEs ใน Docker Image และตรวจไฟล์ Terraform / Kubernetes YAML ตั้งแต่ก่อน Deploy
