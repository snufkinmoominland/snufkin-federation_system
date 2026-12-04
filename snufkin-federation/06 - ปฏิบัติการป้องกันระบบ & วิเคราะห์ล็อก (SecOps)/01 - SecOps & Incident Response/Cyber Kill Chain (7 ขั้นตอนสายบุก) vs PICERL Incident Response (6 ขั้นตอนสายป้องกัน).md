---
title: "Aligning Attack & Defense: Cyber Kill Chain (7 ขั้นสายบุก) vs PICERL Incident Response (6 ขั้นสายรับ)"
type: Concept
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - cyber-kill-chain
  - picerl
  - incident-response
  - secops
  - blue-team
updated: 2026-12-04
---

# ⚔️🛡️ การจับคู่ฝั่งรุกและฝั่งรับ: Cyber Kill Chain (7 ขั้นตอน) vs PICERL Incident Response (6 ขั้นตอน)

![Cyber Kill Chain vs PICERL Incident Response](../../Clippings/cyber-kill-chain-vs-picerl-ir.jpg)

---

## 1. ฝั่งผู้โจมตี: Cyber Kill Chain (7-Stage Offensive Flow — Lockheed Martin)

1. **`01 Reconnaissance` (การลาดตระเวนเก็บข้อมูล):** สืบค้นข้อมูลองค์กร โดเมนย่อย พอร์ตที่เปิด และอีเมลพนักงาน (เช่น [[OWASP Amass - Attack Surface Mapping & Asset Discovery|OWASP Amass]], Nmap)
2. **`02 Weaponization` (การติดอาวุธ):** ผสมโค้ดโจมตี (Exploit) เข้ากับไฟล์แนบหรือเพย์โหลดเตรียมส่ง
3. **`03 Delivery` (การนำส่งอาวุธ):** ส่งถึงเป้าหมายผ่านอีเมล Phishing, เว็บไซต์, หรือ USB (เช่น [[Social-Engineer Toolkit (SET) - Phishing Simulation|SET]])
4. **`04 Exploitation` (การเจาะใช้ช่องโหว่):** รันโค้ดโจมตีช่องโหว่ซอฟต์แวร์หรือหลอกให้ผู้ใช้เปิดทำงาน
5. **`05 Installation` (การติดตั้งฝังตัว):** ติดตั้งมัลแวร์ Backdoor หรือสร้าง Persistence เพื่อคงสิทธิ์ในระบบ
6. **`06 Command & Control - C2` (การสั่งการระยะไกล):** เปิดช่องทางติดต่อกลับหาเซิร์ฟเวอร์ผู้โจมตี หรือสร้างอุโมงค์ทะลุเครือข่ายใน (เช่น [[Chisel - Network Pivoting & Tunneling|Chisel]])
7. **`07 Actions on Objectives` (ปฏิบัติการตามเป้าหมายสุดท้าย):** ขโมยข้อมูลสำคัญ ยกระดับสิทธิ์ยึดโดเมน (เช่น [[BloodHound - Active Directory Attack Path Management|BloodHound]]) หรือเข้ารหัสเรียกค่าไถ่ (Ransomware)

---

## 2. ฝั่งทีมป้องกัน: PICERL Incident Response Flow (6-Stage Defensive Flow — SANS)

| ระยะฝั่งป้องกัน (PICERL) | หน้าที่หลักของทีม SecOps / DFIR | รับมือกับช่วงใดของ Kill Chain |
| :--- | :--- | :--- |
| **`01 Preparation` (การเตรียมความพร้อม)** | จัดทำนโยบาย, Hardening, อบรมพนักงาน, เตรียม SIEM/EDR และซ้อมแผนรับมือ | ดักตั้งแต่ก่อนเกิดเหตุ (`Reconnaissance` & `Weaponization`) |
| **`02 Identification` (การตรวจจับและระบุเหตุ)** | วิเคราะห์ Alert จาก WAF/EDR/SIEM แยกแยะเหตุจริงจาก False Positive | จับสัญญาณตั้งแต่ช่วง `Delivery` จนถึง `Exploitation` |
| **`03 Containment` (การจำกัดวงความเสียหาย)** | กักกันเครื่องที่ติดเชื้อ (Network Isolation), บล็อก IP/Domain C2, ระงับบัญชีที่รั่วไหล | ตัดตอนช่วง `Exploitation` และ `Installation` ไม่ให้ลามต่อ |
| **`04 Eradication` (การถอนรากถอนโคน)** | ลบมัลแวร์ ถอด Backdoor แพตช์ช่องโหว่ต้นเหตุ และหมุนเวียนรหัสผ่าน/Secrets ใหม่ทั้งหมด | กำจัดการฝังตัวในระยะ `Installation` & `C2` |
| **`05 Recovery` (การฟื้นฟูระบบกลับสู่สภาวะปกติ)** | กู้คืนระบบจาก Clean Backup และเฝ้าระวังอย่างใกล้ชิดเพื่อยืนยันว่าผู้โจมตีไม่ย้อนกลับมาได้อีก | ฟื้นฟูจากผลกระทบช่วง `C2` & `Actions on Objectives` |
| **`06 Lessons Learned` (การถอดบทเรียน)** | สรุปรายงาน Post-Mortem ปรับปรุงกฎตรวจจับ (Sigma/YARA) และอัปเดต Playbook ให้แข็งแกร่งขึ้น | ย้อนกลับไปยกระดับขั้น `01 Preparation` รอบถัดไป |

🔗 **เชื่อมโยงแผนที่เครื่องมือ:** [[Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)]]
