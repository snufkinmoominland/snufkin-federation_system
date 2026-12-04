---
title: "วิเคราะห์ภัย Event-Driven Phishing แอบอ้างเหตุ M365 ขัดข้อง (EX1550543) & ชุดคำสั่ง KQL ล่า SigninLogs"
type: ThreatIntel
category: "02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)"
tags:
  - event-driven-phishing
  - microsoft-365
  - social-engineering
  - bec
  - entra-id
  - kql
updated: 2026-12-04
---

# 🎣 วิเคราะห์ภัย Event-Driven Phishing แอบอ้างเหตุ Microsoft 365 ขัดข้อง (`EX1550543`) & ชุดคำสั่ง KQL ล่า `SigninLogs`

> 🔗 **เชื่อมโยงคู่มือตั้งด่านป้องกันระดับสถาปัตยกรรม:** [[คู่มือตั้งค่า Conditional Access & บัญชีฉุกเฉิน Break-Glass Account พร้อม Azure Monitor Alert]]

---

## 1. กลไกจิตวิทยาและเทคนิคของ Event-Driven Phishing

**Microsoft Threat Intelligence** ตรวจพบแคมเปญ Phishing ที่ฉวยโอกาสภายใน **24 ชั่วโมง** หลังเกิดเหตุ Exchange Online ขัดข้องจริง โดยส่งอีเมลเลียนแบบ **Service Health Notification** อ้างอิงรหัสเหตุการณ์จริง **`EX1550543`** พร้อมขู่ว่า *"ข้อความที่ถูกพักไว้จะถูกลบภายใน 24 ชั่วโมงหากไม่คลิกลิงก์กู้คืน"*:

1. **ความน่าเชื่อถือสูงผิดปกติ (Real Incident Verification):** หากเหยื่อนำรหัส `EX1550543` ไปค้นหาบนอินเทอร์เน็ต จะพบว่าเป็นรหัสเหตุการณ์ขัดข้องจริง ทำให้การ์ดป้องกันตัวลดลงทันที
2. **Scarcity & Urgency Exploitation:** บีบเวลา 24 ชั่วโมงร่วมกับความกังวลว่าอีเมลงานสำคัญจะหาย ผลักดันให้ผู้ใช้รีบกรอกรหัสผ่านบนหน้า Login ปลอมโดยไม่ทันสังเกตโดเมน
3. **จุดสังเกต Red Flag สำคัญที่สุด:** **Microsoft ไม่เคยส่ง Service Health Alert ทางอีเมลพร้อมลิงก์ตรงให้กดกู้คืนข้อความของผู้ใช้รายบุคคล** การตรวจสถานะระบบต้องเข้า `portal.office.com` หรือ `admin.microsoft.com` โดยตรงเท่านั้น
4. **ผลกระทบต่อองค์กร:** เมื่อยึด **Microsoft Identity** ได้ ผู้โจมตีจะเข้าถึงทั้ง Outlook, OneDrive, Teams, SharePoint และแอบสร้าง Inbox Rules เพื่อต่อยอดทำ **Business Email Compromise (BEC)** หลอกโอนเงินจากฝ่ายการเงินหรือคู่ค้า

---

## 2. ชุดคำสั่ง KQL วิเคราะห์ `SigninLogs` ย้อนหลังบน Microsoft Entra ID / Sentinel

นำไปรันในเมนู `Log Analytics workspaces > Logs` เพื่อตามรอยผู้บุกรุกใน 3 สถานการณ์หลัก:

### 2.1 ล่าต้นตอ Brute-force หรือ Password Spraying
```kql
SigninLogs
| where TimeGenerated >= ago(7d)
| where ResultType != "0" // คัดกรองเฉพาะการล็อกอินที่ล้มเหลว
| summarize FailedAttempts = count() by IPAddress, UserPrincipalName, Location, AppDisplayName
| where FailedAttempts >= 10
| sort by FailedAttempts desc
```

### 2.2 ล่าการล็อกอินสำเร็จแต่มีความเสี่ยงสูง (Risky Successful Sign-ins — สำคัญที่สุด!)
หมายถึงแฮกเกอร์ได้รหัสผ่านไปแล้วและล็อกอินสำเร็จ (`ResultType == "0"`) แต่มาจากประเทศ/IP แปลกปลอม:
```kql
SigninLogs
| where TimeGenerated >= ago(30d)
| where ResultType == "0"
| where RiskLevelDuringSignIn in ("high", "medium")
| project TimeGenerated, UserPrincipalName, IPAddress, Location, AppDisplayName, RiskDetail, RiskEventTypes
| sort by TimeGenerated desc
```

### 2.3 ล่าการหลอกขอสิทธิ์แอปแปลกปลอม (Rare / Malicious OAuth App Consent)
จับกรณี Phishing ที่ไม่ได้ขโมยรหัสผ่าน แต่หลอกให้เหยื่อกดยอมรับสิทธิ์ (Consent) แอปอันตรายที่ไม่ค่อยมีใครใช้ในองค์กร:
```kql
SigninLogs
| where TimeGenerated >= ago(14d)
| where ResultType == "0"
| summarize SignInCount = count() by AppDisplayName, AppId
| where SignInCount < 5
| sort by SignInCount asc
```
> 💡 **Pro Tip ตอนตรวจผล:** หากพบการล็อกอินสำเร็จจากประเทศที่องค์กรไม่มีพนักงานประจำอยู่ ให้ถือเป็น **Red Flag ทันที** และนำ `UserPrincipalName` ไปเช็กต่อว่าอุปกรณ์ที่ใช้ (`Device ID`) มีสถานะเป็นเครื่ององค์กร (**Compliant**) หรือไม่
