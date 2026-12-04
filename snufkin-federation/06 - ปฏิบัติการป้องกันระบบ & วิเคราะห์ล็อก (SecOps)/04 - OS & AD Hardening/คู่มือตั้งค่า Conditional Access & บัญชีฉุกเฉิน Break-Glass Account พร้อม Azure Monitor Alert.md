---
title: "คู่มือตั้งค่า Entra ID Conditional Access & บัญชีฉุกเฉิน Break-Glass Account พร้อม Azure Monitor Alert"
type: Playbook
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - entra-id
  - conditional-access
  - break-glass-account
  - azure-monitor
  - zero-trust
  - kql
updated: 2026-12-04
---

# 🛡️ คู่มือตั้งค่า Entra ID Conditional Access & บัญชีฉุกเฉิน Break-Glass Account พร้อม Azure Monitor Alert

> 🔗 **เชื่อมโยงกรณีศึกษาภัย Phishing แอบอ้าง M365:** [[วิเคราะห์ภัย Event-Driven Phishing แอบอ้าง M365 ล่ม (EX1550543) & ชุดคำสั่ง KQL ล่า SigninLogs]]

---

## 1. ขั้นตอนตั้งค่า Conditional Access สกัดการล็อกอินเสี่ยงและบังคับเครื่ององค์กร

1. **เข้าเมนูสร้างนโยบาย:** ล็อกอินเข้า `entra.microsoft.com` ➔ `Protection` ➔ **`Conditional Access`** ➔ คลิก **`Create new policy`** (เช่น `"Block Risky Sign-ins and Require MFA + Compliant Device"`)
2. **กำหนดกลุ่มเป้าหมาย (`Users & Target resources`):**
   - เลือก **`All users`** *(และกดแท็บ **`Exclude`** เพื่อยกเว้นบัญชีฉุกเฉิน **Break-glass account** เสมอ!)*
   - เลือก **`All cloud apps`** เพื่อคุ้มครองครบทุกบริการ
3. **กำหนดเงื่อนไขความเสี่ยง (`Conditions`):** คลิก `Sign-in risk` ➔ ตั้งเป็น `Yes` ➔ ติ๊กเลือก **`High`** และ **`Medium`**
4. **กำหนดสิทธิ์การเข้าถึง (`Grant`):** เลือก `Grant access` ➔ ติ๊กทั้ง **`Require multifactor authentication`** และ **`Require device to be marked as compliant`** (ป้องกันแฮกเกอร์ที่ขโมยรหัสผ่าน/Token ไปเปิดบนเครื่องตัวเอง) ➔ เลือก **`Require all the selected controls`**
5. **เปิดโหมดจำลองก่อนใช้งานจริง (`Report-only`):** เลือก `Enable policy = Report-only` เพื่อดูผลจำลองใน `Sign-in logs` ว่าไม่กระทบพนักงานปกติก่อนสลับเป็น **`On`**

---

## 2. มาตรฐานการสร้างและเก็บรักษาบัญชีฉุกเฉิน (`Break-Glass Account`)

บัญชีฉุกเฉินระดับ **Global Administrator** มีไว้กู้ระบบเมื่อเกิดเหตุวิกฤต (เช่น ระบบ MFA ล่ม หรือตั้ง Conditional Access ผิดพลาดจนแอดมินทุกคนถูกล็อกเอาต์):

1. **ใช้โดเมนพื้นฐาน `.onmicrosoft.com` เสมอ:** เช่น `emergency-admin@yourtenant.onmicrosoft.com` เพื่อไม่ให้พังตามหาก DNS ของโดเมนหลักองค์กรมีปัญหาหรือหมดอายุ
2. **มอบสิทธิ์แบบถาวร (`Active Assignment`):** กำหนด Role `Global Administrator` แบบ **Active** (ไม่ผูกผ่าน PIM) เพื่อให้พร้อมกู้ระบบได้ทันทีโดยไม่ต้องรออนุมัติ
3. **รหัสผ่านแยกส่วน (`Split Knowledge`):** ตั้งรหัสผ่านสุ่มยาว **16–32 ตัวอักษร** แบ่งเป็น 2 ส่วนแยกปิดผนึกเก็บในตู้เซฟนิรภัยคนละจุด หรือเก็บใน Enterprise Password Vault ที่ต้องใช้ผู้บริหารระดับสูง 2 คนอนุมัติร่วมกัน (**Dual Control**)
4. **ยกเว้นจากทุกนโยบาย Conditional Access:** ใส่ชื่อบัญชีนี้ไว้ในรายการ **`Exclude`** ของทุก Policy เพื่อให้ล็อกอินกู้ภัยได้เสมอแม้ระบบ MFA ขัดข้อง

---

## 3. การตั้งค่า Azure Monitor Alert แจ้งเตือนระดับวิกฤตทันทีที่มีการใช้ Break-Glass Account

เพราะบัญชีฉุกเฉินถูกยกเว้นจาก Conditional Access จึงต้องมีสัญญาณเตือนภัยระดับ **Severity 0 (Critical)** ทันทีที่มีการล็อกอินแม้แต่ครั้งเดียว:

1. **เตรียม KQL Query ใน Log Analytics Workspace** (ต้องผูก Entra ID `Diagnostic settings` ส่ง `SigninLogs` เข้า Workspace ก่อน):
   ```kql
   SigninLogs
   | where UserPrincipalName == "emergency-admin@yourtenant.onmicrosoft.com"
   | where ResultType == "0"
   ```
2. **สร้างกฎแจ้งเตือน (`+ New alert rule`):**
   - **Measurement:** `Table rows`, Aggregation `Count`, Period **`5 minutes`**
   - **Alert logic:** `Greater than` `0`, Frequency of evaluation **`5 minutes`**
3. **ผูกช่องทางแจ้งเตือนด่วน (`Action Group`):** สร้างกลุ่ม `Security-Critical-Alerts` ส่งตรงทั้ง **Email, SMS และ Voice/Push** ไปยังทีม SOC และผู้บริหารระดับ C-Level
4. **ตั้งความรุนแรงสูงสุดและซ้อมรับมือ:** ตั้ง Severity เป็น **`0 - Critical`** กดสร้างกฎ แล้วทดสอบล็อกอินจริง 1 ครั้งเพื่อยืนยันว่า SMS/Email เด้งภายใน 5 นาที **(หลังซ้อมเสร็จ ต้องเปลี่ยนรหัสผ่าน Break-Glass ชุดใหม่แล้วเก็บเข้าตู้เซฟทันที!)**
