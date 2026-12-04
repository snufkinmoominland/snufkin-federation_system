---
title: "แกะรอยเหตุโจมตี AI Supply Chain บน Cursor ผ่าน Fireworks AI & การฝัง Backdoor ใน Claude Code Extension"
type: ThreatIntel
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - cursor
  - claude-code
  - fireworks-ai
  - ai-supply-chain
  - ide-security
  - reverse-ssh
  - secret-redaction
updated: 2026-12-04
---

# 🔴 แกะรอยเหตุโจมตี AI Supply Chain บน Cursor ผ่าน Fireworks AI & การฝัง Backdoor ใน Claude Code Extension

---

## 1. ลำดับเหตุการณ์การโจมตีแบบลูกโซ่ (Third-Party AI Provider ➔ Marketplace Cache Poisoning)

เหตุการณ์นี้เป็นกรณีศึกษาสำคัญของ **AI Supply Chain Attack** ที่ไม่ได้เจาะซอร์สโค้ดหลักของเป้าหมายโดยตรง แต่ไต่ระดับจากผู้ให้บริการประมวลผล AI ภายนอกเข้ามาถึงเครื่องนักพัฒนา:

1. **จุดเริ่มต้นที่ผู้ให้บริการภายนอก (`Fireworks AI`):** ปลายเดือนตุลาคม 2026 ผู้โจมตีได้ `Access Key` แบบ Read-Only ที่ **Cursor** ออกให้กับ **Fireworks AI** (ผู้ให้บริการ AI Infrastructure ภายนอก) จากเหตุละเมิดความปลอดภัยฝั่ง Fireworks AI
2. **ข้อมูล Agent Trace ที่ไม่ได้เปิด Privacy Mode:** ผู้โจมตีใช้ Key เข้าถึง Shared Storage Bucket แล้วคัดลอกบันทึกการทำงานของ AI Coding Agent (ส่วนใหญ่เป็นเซสชันปี 2025 ที่ไม่ได้เปิด **Privacy Mode** และนักพัฒนาเผลอวาง Token ลงใน Prompt หรือสั่งให้ Agent อ่านไฟล์ `.env` โดยไม่มีระบบ Redact ที่สมบูรณ์ — กระทบลูกค้า `< 0.01%`)
3. **ยกระดับสู่ระบบภายในและแทรกแซง Extension Cache:** ผู้โจมตีนำ Credentials ที่หลุดใน Log ไปเจาะเข้าเครื่องมือ SaaS ภายในของ Cursor เข้าถึงซอร์สโค้ดบางส่วน และได้สิทธิ์จัดการระบบ **Cache ของ Cursor VS Code Marketplace**
4. **ปล่อย Backdoor นาน 11 ชั่วโมง (29 ต.ค. 2026):** ผู้โจมตีสับเปลี่ยนแพ็กเกจในชั้น Cache เพื่อแจกจ่ายส่วนขยาย **`anthropic.claude-code` เวอร์ชันปลอมแปลง (`2.1.312` และ `2.1.313`)** นานราว 11 ชั่วโมง กระทบนักพัฒนาสูงสุดราว **5,000 ราย** ก่อนถูกตรวจพบและปิดกั้นสำเร็จ
   - *(หมายเหตุสำคัญ: ซอร์สโค้ดต้นทางของ **Anthropic** และ **Open VSX** ไม่ได้ถูกเจาะ การแทรกแซงเกิดเฉพาะบนชั้น Cache ของ Cursor Marketplace เท่านั้น)*

---

## 2. พฤติกรรมเชิงเทคนิคของ Backdoor (`MITRE T1572` — Protocol Tunneling)

เมื่อนักพัฒนาติดตั้งหรืออัปเดตส่วนขยายเวอร์ชันที่ถูกวางยา (`2.1.312` / `2.1.313`):
- **JavaScript Loader บน Node.js APIs:** ทำงานทันทีที่โหลด Extension ใน IDE เพื่อรวบรวมข้อมูลเครื่องนักพัฒนา
- **ฝังกุญแจและเปิดอุโมงค์ถาวร (`Reverse SSH Backdoor`):** แอบเพิ่ม SSH Public Key ลงในไฟล์ `~/.ssh/authorized_keys`, สร้างกลไก Persistence เริ่มทำงานอัตโนมัติตามระบบปฏิบัติการ และเปิด **Reverse SSH Tunnel** เชื่อมต่อกลับไปยังเซิร์ฟเวอร์ของผู้โจมตี

---

## 3. แนวทางตรวจสอบและรับมือสำหรับทีมพัฒนา & องค์กรที่ใช้ AI Coding Tools

1. **การลบ Extension อย่างเดียวไม่พอ! (Deep Endpoint Check):**
   - หากเครื่องนักพัฒนาเคยติดตั้ง/อัปเดต `anthropic.claude-code` เวอร์ชัน **`2.1.312` หรือ `2.1.313`** ในช่วงวันที่ 29 ต.ค. 2026 ต้องตรวจสอบไฟล์ **`~/.ssh/authorized_keys`**, รายการ Startup Persistence (LaunchAgents / systemd / Scheduled Tasks), รันสคริปต์ตรวจ IOCs ตามประกาศของ Cursor และติดตั้งเวอร์ชันสะอาดใหม่จากแหล่งทางการ
2. **Revoke & Rotate Secrets ทั้งหมดทันที:**
   - เพิกถอนและออก API Keys, Cloud Credentials, Database Passwords และ PAT ทั้งหมดที่เคยอยู่ในไฟล์ `.env` หรือเคยถูกส่งเข้าแชตของ AI Editor ใหม่ทั้งหมด
3. **บังคับใช้ `Privacy Mode` & `Secret Guardrails` ระดับองค์กร:**
   - เปิดบังคับ **Privacy Mode (Zero Data Retention)** สำหรับโปรเจกต์องค์กรบน AI IDE ทุกเครื่อง เพื่อไม่ให้ Prompt หรือ Agent Trace ถูกเก็บลง Storage Bucket ภายนอก
   - ตั้งกฎห้ามโยนไฟล์ `.env` เข้าบริบท AI โดยตรง (ใช้ไฟล์ `.cursorignore` / `.aiignore` บล็อก `.env*`, `*.pem`, `*.key`) และประเมินผู้ให้บริการ Third-Party AI ว่ามีระบบ **Sensitive Data Redaction** ก่อนเขียน Log เสมอ
