---
title: "สถิติส่วนแบ่งตลาดระบบปฏิบัติการโลก (Statcounter OS Market Share) & การวิเคราะห์ลำดับความสำคัญด้าน Attack Surface"
type: Concept
category: "01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux"
tags:
  - os-market-share
  - statcounter
  - android
  - windows
  - ios
  - linux
  - attack-surface
updated: 2026-12-04
---

# 📊 สถิติส่วนแบ่งตลาดระบบปฏิบัติการโลก (`Statcounter Global Stats`) & การวิเคราะห์ Attack Surface

> **แหล่งข้อมูลอ้างอิง:** https://gs.statcounter.com/os-market-share — เครื่องมือแสดงสัดส่วนผู้ใช้งานระบบปฏิบัติการ (Operating System) จากการเข้าชมเว็บไซต์ทั่วโลกผ่านเครือข่าย Statcounter ย้อนหลังได้ตั้งแต่ปลายปี 2008 ถึงปัจจุบัน

---

## 1. ภาพรวมสัดส่วนระบบปฏิบัติการทั่วโลก (Worldwide — ทุกแพลตฟอร์มรวมกัน, ต.ค. 2026)

| อันดับ | ระบบปฏิบัติการ (OS) | ส่วนแบ่งตลาด (Worldwide) | นัยสำคัญด้าน Cybersecurity & Attack Surface |
| :---: | :--- | :---: | :--- |
| **1** | **Android** | **`44.56%`** | เป้าหมายอันดับ 1 ของภัยคุกคามฝั่งผู้ใช้ทั่วไป (เช่น APK ปลอม, Accessibility Abuse, มัลแวร์ดูดหน้าจออย่าง [[มัลแวร์ Android TZRat - แอบสตรีมหน้าจอผ่าน ADB + scrcpy ขโมย OTP, เกณฑ์ MDM & IR Playbook\|TZRat]]) |
| **2** | **Windows** | **`29.08%`** | เป้าหมายหลักของเครื่องทำงานองค์กร (Endpoint / Active Directory) เสี่ยงต่อ Infostealer, RAT, DLL Side-loading และ Ransomware สูงที่สุด |
| **3** | **iOS** | **`17.45%`** | ระบบปิดที่มีความปลอดภัยสูง แต่เป็นเป้าหมายมูลค่าสูงของ Exploit Kit ขั้นสูง (เช่น การ Routing ผ่านแคมเปญ Web Supply Chain) และ Spyware ระดับรัฐ |
| **4** | **OS X / macOS** | **`3.74%` + `2.20%` (`5.94%`)** | นิยมสูงในกลุ่ม Developer, DevOps และผู้บริหารระดับสูง จึงมักตกเป็นเป้าหมายของ Fake Job Assessment และ Supply Chain Infostealer |
| **5** | **Linux** | **`2.15%`** *(ฝั่งเข้าเว็บ)* | แม้สัดส่วนฝั่งเบราว์เซอร์ผู้ใช้ทั่วไปจะอยู่ที่ ~2% แต่ในฝั่ง **Cloud Server, Docker/Kubernetes และโครงสร้างพื้นฐานหลังบ้าน Linux ครองสัดส่วนหลักของโลก** |

---

## 2. ฟีเจอร์การกรองและส่งออกข้อมูลบน Statcounter เพื่อใช้วิเคราะห์งานจริง

1. **กรองตามภูมิภาค/ประเทศ (`Region / Country`):** เปรียบเทียบสัดส่วนทั่วโลก (Worldwide) กับเฉพาะ **ประเทศไทย (Thailand)** เพื่อดูว่ากลุ่มเป้าหมายในไทยใช้อุปกรณ์ระบบใดมากที่สุด
2. **แยกประเภทอุปกรณ์ (`Platform`):** กรองดูเฉพาะ `Desktop`, `Mobile`, `Tablet` หรือ `Console` (เช่น หากกรองเฉพาะ `Desktop` สัดส่วนของ **Windows** จะพุ่งขึ้นเป็นอันดับ 1 ทันที)
3. **ปรับความถี่ช่วงเวลา (`Period`) & ดาวน์โหลดข้อมูลดิบ:** เลือกดูรายวัน รายเดือน รายไตรมาส หรือรายปี พร้อมกดดาวน์โหลดเป็นไฟล์ **`.csv`** (นำไปพล็อตต่อด้วย [[คู่มือสรุป Matplotlib, NumPy & Pandas สำหรับสร้างกราฟ Data Visualization|Matplotlib & Pandas]]) หรือบันทึกภาพกราฟ **`.png`** ไปทำสไลด์รายงานได้ทันที
