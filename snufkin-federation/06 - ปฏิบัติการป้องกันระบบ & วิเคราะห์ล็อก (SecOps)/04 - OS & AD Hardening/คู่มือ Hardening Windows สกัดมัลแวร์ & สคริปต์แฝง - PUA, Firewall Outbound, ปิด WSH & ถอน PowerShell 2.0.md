---
title: "คู่มือ Hardening Windows สกัดกั้นมัลแวร์และสคริปต์แฝง: PUA Blocking, Firewall Outbound, ปิด WSH & ถอน PowerShell 2.0"
type: Playbook
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - windows-hardening
  - defender
  - firewall
  - powershell
  - wsh
  - amsi-bypass
  - uac
updated: 2026-12-04
---

# 🛡️ คู่มือ Hardening Windows สกัดกั้นมัลแวร์และสคริปต์แฝง: `PUA Blocking`, `Firewall Outbound`, ปิด `WSH` & ถอน `PowerShell 2.0`

แนวทางตั้งค่าความมั่นคงปลอดภัยเชิงป้องกันบน Windows ด้วยเครื่องมือที่มากับระบบปฏิบัติการ เพื่อสกัดกั้นทั้ง `Proxyware`, `Infostealer` และสคริปต์เบื้องหลังตั้งแต่ก่อนฝังตัวลงระบบ

---

## 1. การจำกัดสิทธิ์และคัดกรองแอปพลิเคชัน (`PUA`, `SmartScreen`, `UAC` & `Standard User`)

1. **เปิดบล็อกแอปไม่พึงประสงค์ (`PUA Blocking`) และ `SmartScreen`:**
   - ไปที่ **Windows Security** ➔ **App & browser control** ➔ **Reputation-based protection settings**
   - เปิดสวิตช์ **`Check apps and files`**, **`SmartScreen for Microsoft Edge`** และ **`Potentially unwanted app blocking`** (ติ๊กทั้ง **`Block apps`** และ **`Block downloads`**)
2. **ยกระดับ `UAC` สูงสุด (`Secure Desktop`):**
   - กด `Win + R` พิมพ์ `UserAccountControlSettings` ➔ เลื่อนแถบขึ้นบนสุดที่ **`Always notify`** เพื่อป้องกันไม่ให้โปรแกรมแอบสร้าง Service เงียบๆ
3. **แยกบัญชีใช้งานประจำวันเป็น `Standard User`:**
   - ไปที่ **Settings ➔ Accounts ➔ Other users** สร้างบัญชีประเภท **`Standard User`** สำหรับทำงานทั่วไป/ท่องเว็บ เมื่อมีไฟล์แฝงพยายามขอสิทธิ์แก้ไขระบบ หน้าต่างจะบังคับถามรหัสผ่าน Admin ทันที

---

## 2. การบล็อกการเชื่อมต่อขาออกด้วย `Windows Defender Firewall` (`wf.msc`)

กด `Win + R` พิมพ์ **`wf.msc`** ➔ คลิกขวาที่ **`Outbound Rules`** ➔ **`New Rule...`**:
- **บล็อกรายโปรแกรมน่าสงสัย:** เลือก `Program` ➔ ชี้ไปยังไฟล์ `.exe` ➔ เลือก **`Block the connection`** ครบทุกโปรไฟล์ (`Domain, Private, Public`)
- **บล็อกระดับ IP ของ C2 Server:** เลือก `Custom` ➔ `All Programs` ➔ `Protocol: Any` ➔ ในหน้า **Scope** ช่อง *Which remote IP addresses...* เลือก **`These IP addresses`** แล้วเพิ่ม IP ของ C2 ➔ เลือก **`Block the connection`**

---

## 3. การปิดช่องทางรันสคริปต์เบื้องหลัง (`PowerShell`, `WSH` & ป้องกัน `AMSI Downgrade`)

รันใน **Windows PowerShell (`Run as administrator`)**:

```powershell
# 1. จำกัดสิทธิ์การรันไฟล์สคริปต์อัตโนมัติของ PowerShell (ตรวจยืนยันด้วย Get-ExecutionPolicy -> Restricted)
Set-ExecutionPolicy Restricted -Force

# 2. ปิดการทำงานของ Windows Script Host (WSH) สกัดไฟล์แนบอันตรายตระกูล .vbs และ .js
reg add "HKLM\Software\Microsoft\Windows Script Host\Settings" /v Enabled /t REG_DWORD /d 0 /f

# 3. ถอนการติดตั้ง PowerShell 2.0 ทิ้งถาวร เพื่อปิดช่องโหว่ Downgrade Attack ที่แฮกเกอร์ใช้หลบเลี่ยง AMSI!
Disable-WindowsOptionalFeature -Online -FeatureName MicrosoftWindowsPowerShellV2Root
```
- **วิธีตรวจผลลัพธ์:** หลังปิด WSH หากลองดับเบิลคลิกไฟล์ `.vbs` ระบบจะขึ้นแจ้งเตือน *"Windows Script Host access is disabled on this machine."* และคำสั่งถอน PowerShell 2.0 จะแสดงสถานะสำเร็จ (`RestartNeeded: False` หรือรีสตาร์ทตามแจ้ง)
