---
title: "สถาปัตยกรรมเครือข่าย Spine-Leaf vs Zero Trust Architecture (Never Trust, Always Verify)"
type: Concept
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - zero-trust
  - spine-leaf
  - micro-segmentation
  - east-west-traffic
  - network-architecture
updated: 2026-12-04
---

# 🛡️ สถาปัตยกรรมเครือข่าย Spine-Leaf vs สถาปัตยกรรม Zero Trust (MM-OS v2.0)

![สถาปัตยกรรม Spine-Leaf vs Zero Trust Architecture](../../Clippings/spine-leaf-vs-zero-trust-architecture.jpg)

---

## 1. สถาปัตยกรรม Spine-Leaf (ฝั่งซ้าย — โครงสร้างพื้นฐานความเร็วสูงสำหรับ East-West Traffic)

ใน Data Center และ Cloud ยุคใหม่ เซิร์ฟเวอร์และ Microservices ต้องคุยส่งข้อมูลหากันเองในแนวราบ (**East-West Traffic**) มากกว่าคุยออกอินเทอร์เน็ตแนวตั้ง (North-South):
- **โครงสร้าง 2 ชั้น:**
  - **Spine Switches (ชั้นแกนบน):** เปรียบเสมือนกระดูกสันหลังความเร็วสูง ทุกตัวเชื่อมต่อกับ Leaf ทุกตัวแบบ Full-Mesh
  - **Leaf Switches (ชั้นกระจายล่าง):** เชื่อมต่อลงไปยังเซิร์ฟเวอร์ (Servers / Hosts) โดยตรง
- **ข้อดีทางวิศวกรรม:** ไม่ว่าเซิร์ฟเวอร์ต้นทางจะคุยกับเซิร์ฟเวอร์ปลายทางตู้ไหน ข้อมูลจะเดินทางผ่านระยะกระโดดเท่ากันเสมอ (`Leaf ➔ Spine ➔ Leaf`) ทำให้ Latency ต่ำและคาดการณ์ได้แม่นยำ
- **โจทย์ใหญ่ด้านความปลอดภัย:** เมื่อทราฟฟิกแนวราบ (**East-West Traffic**) วิ่งถึงกันได้รวดเร็วมาก หากผู้โจมตียึดเซิร์ฟเวอร์ได้เพียง 1 เครื่อง (เช่น ใช้ [[Chisel - Network Pivoting & Tunneling|Chisel]] หรือ [[BloodHound - Active Directory Attack Path Management|BloodHound]]) เขาก็จะกระจายตัวข้ามเครื่อง (**Lateral Movement**) ไปยังเครื่องอื่นใน Data Center ได้อย่างรวดเร็ว หากไม่มีระบบควบคุมสิทธิ์ภายใน!

---

## 2. สถาปัตยกรรม Zero Trust (ฝั่งขวา — เกราะป้องกันการเคลื่อนที่แนวราบ)

เพื่อปิดจุดอ่อนของเครือข่ายแบบเดิมที่ "ไว้ใจทุกเครื่องที่อยู่ในวง LAN เดียวกัน" **Zero Trust Architecture (NIST SP 800-207)** จึงยึดหลักการเหล็กว่า:
> **"Never Trust, Always Verify — ไม่เคยไว้วางใจ ต้องตรวจสอบเสมอ"**

### ลำดับการทำงาน 3 ด่านของ Zero Trust (ตามแผนภาพฝั่งขวา)
1. **การตรวจสอบตัวตนและสุขภาพอุปกรณ์ (`Identity & Device Verification`):**
   - ทุกครั้งที่ **ผู้ใช้และอุปกรณ์ (`Users & Devices`)** ร้องขอเข้าถึงทรัพยากร ระบบต้องตรวจสอบทั้งตัวตนผู้ใช้ (Phishing-Resistant MFA / Passkeys) และสถานะความปลอดภัยของเครื่อง (Device Posture เช่น เปิด EDR อยู่หรือไม่ แพตช์ล่าสุดหรือยัง)
2. **จุดตัดสินใจและบังคับใช้นโยบาย (`Policy Engine / Policy Enforcement Point - PEP`):**
   - ประเมินความเสี่ยงแบบไดนามิกตาม **นโยบายความปลอดภัย (`Access Policies`)** และหลักสิทธิ์ขั้นต่ำสุด (**Least Privilege**) เฉพาะงานนั้นๆ เท่านั้น
3. **การแบ่งส่วนเครือข่ายย่อยระดับละเอียด (`Micro-segmentation`):**
   - แยกโซนของ **`Data`**, **`Apps`**, และ **`Infrastructure`** ออกจากกันอย่างเด็ดขาด แม้เครื่องหนึ่งจะถูกเจาะ ผู้โจมตีก็ไม่สามารถกระโดดข้ามไปยังฐานข้อมูลหรือระบบอื่นในแนวราบ (East-West) ได้เลย
