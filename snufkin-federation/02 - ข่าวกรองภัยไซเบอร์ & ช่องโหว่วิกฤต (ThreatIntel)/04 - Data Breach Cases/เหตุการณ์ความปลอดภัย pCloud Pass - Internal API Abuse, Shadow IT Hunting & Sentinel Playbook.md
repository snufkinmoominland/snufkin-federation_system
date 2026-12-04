---
title: "การรับมือเหตุการณ์ความปลอดภัย pCloud Pass: วิเคราะห์ความเสี่ยง Password Manager, Shadow IT Hunting & Sentinel SOAR"
type: ThreatIntel
category: "02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)"
tags:
  - pcloud-pass
  - password-manager
  - shadow-it
  - data-breach
  - kql
  - sigma
  - sentinel-soar
updated: 2026-12-04
---

# 🟠 การรับมือเหตุการณ์ความปลอดภัย `pCloud Pass`: วิเคราะห์ความเสี่ยง Password Manager, Shadow IT Hunting & Sentinel SOAR

---

## 1. ข้อมูลทางเทคนิคเชิงลึก (Enriched Threat Intelligence)

เหตุการณ์ความปลอดภัยบน Password Manager **`pCloud Pass`** มีสัญญาณทางเทคนิคที่ชี้ไปที่ความผิดปกติระดับระบบภายใน (**Internal API Abuse / Notification Pipeline Anomaly**) มากกว่า Credential Stuffing ทั่วไป:
- **อุปกรณ์ปริศนา `pd` จาก IP ของ pCloud เอง:** อีเมลแจ้งเตือนระบุชื่ออุปกรณ์ `pd` เชื่อมต่อมาจาก IP `45.131.244.7` (โครงสร้างพื้นฐานของ pCloud ในลักเซมเบิร์ก) — **⚠️ ห้ามนำ IP นี้ไปบล็อกที่ Firewall ทันที** เพราะจะทำให้บริการ pCloud ปกติหยุดชะงัก
- **ความขัดแย้งกับ 2FA:** ผู้ใช้ที่เปิด 2FA ได้รับแจ้งเตือนเชื่อมต่ออุปกรณ์ใหม่ แต่เมื่อเปิดดูหน้ารายการอุปกรณ์กลับไม่พบ และบางรายไม่เคยสมัครใช้ `pCloud Pass` มาก่อน
- **QA Endpoint หลุดในอีเมลจริง:** ลิงก์ *"Open settings"* ในอีเมลชี้ไปยัง **`passqa1.pcloud.com`** (ระบบ Quality Assurance หลังบ้าน)
- **ความเสี่ยง Offline Vault Cracking:** แม้ข้อมูลจะเข้ารหัสฝั่งผู้ใช้ (Client-side Encryption) แต่หากพนักงานใช้ `pCloud Pass` แบบ Shadow IT เก็บรหัสผ่านองค์กร และตั้ง Master Password อ่อนแอ ย่อมเสี่ยงต่อการถูกสุ่มถอดรหัสแบบลูกโซ่ (Cascading Compromise)

---

## 2. ชุดกฎตรวจจับขอบเขตการใช้งานในองค์กร (KQL, Sigma & PowerShell Extension Audit)

### 2.1 KQL ค้นหาเครื่องพนักงานที่ใช้งาน `pCloud Pass` หรือแตะ `passqa1.pcloud.com`
```kusto
let pCloudDomains = dynamic(["pass.pcloud.com", "passqa1.pcloud.com", "my.pcloud.com"]);
union isfuzzy=true
(
    DeviceNetworkEvents
    | where Timestamp > ago(30d)
    | where RemoteUrl has_any (pCloudDomains) or RemoteIP == "45.131.244.7"
    | project Timestamp, Source="EndpointNetwork", DeviceName, AccountName=InitiatingProcessAccountName, Detail=RemoteUrl
),
(
    DeviceProcessEvents
    | where Timestamp > ago(30d)
    | where FileName has_any ("pcloudpass", "pCloud Pass") or ProcessCommandLine has "pcloud"
    | project Timestamp, Source="EndpointProcess", DeviceName, AccountName, Detail=ProcessCommandLine
)
| summarize EventCount=count(), FirstSeen=min(Timestamp), LastSeen=max(Timestamp), Details=make_set(Detail, 5)
    by DeviceName, AccountName, Source
```

### 2.2 สคริปต์ PowerShell สำรวจ Browser Extension ของ `pCloud Pass` บน Chrome & Edge
```powershell
$BrowserPaths = @(
    "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Extensions",
    "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Extensions"
)
foreach ($Path in $BrowserPaths) {
    if (Test-Path $Path) {
        Get-ChildItem -Path $Path -Recurse -Filter "manifest.json" -ErrorAction SilentlyContinue | ForEach-Object {
            $Content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
            if ($Content -match "pCloud Pass") {
                [PSCustomObject]@{
                    ComputerName = $env:COMPUTERNAME
                    User         = $env:USERNAME
                    Browser      = if ($Path -match "Chrome") { "Chrome" } else { "Edge" }
                    ManifestPath = $_.FullName
                }
            }
        }
    }
}
```

---

## 3. ขั้นตอนรับมือเพิ่มเติมที่มักถูกมองข้าม (Beyond the Advisory)
1. **ออกชุด Recovery Words ใหม่ (`Reissue Recovery Words`):** เพราะ Recovery Words มีสิทธิ์เทียบเท่า Master Password ชุดที่สองและเพิกถอนแยกไม่ได้ หากหลุดออกไปแม้เปลี่ยน Master Password แล้วก็ยังเข้าถึง Vault ได้
2. **ผูก 2FA ใหม่ทั้งหมด (`Re-enroll 2FA Secret`):** ลบ Secret Seed เดิมแล้วสร้างใหม่หลังเปลี่ยน Master Password เป็น Passphrase ยาวอย่างน้อย 16 ตัวอักษร
3. **เปลี่ยนรหัสผ่านบัญชีสำคัญทั้งหมดที่เคยเก็บไว้ใน Vault** (Email หลัก, Work Admin, Cloud Console, Banking)

---

## 4. สถาปัตยกรรม Sentinel SOAR แยก 2 เงื่อนไขอัตโนมัติ
ออกแบบ KQL แยกฟิลด์ `PhishCategory` เป็น 2 เส้นทางใน Logic App:
- **กรณี `SpoofedPhishing` (โดเมนปลอมแอบอ้าง pCloud):** สั่ง Graph API ทำ **Soft-Delete (`recoverableitemsdeletions`)** นำออกจาก Inbox ผู้ใช้ทันที + ส่งอีเมลเตือนผู้ใช้จากกล่องทีม SOC + แจ้ง Teams
- **กรณี `LeakedQAEndpoint` (อีเมลจริงที่มีลิงก์ `passqa1.pcloud.com`):** **คงอีเมลไว้เป็นหลักฐาน Forensics ไม่ลบอัตโนมัติ** แต่ส่งอีเมลเตือนพนักงานว่าอีเมลนี้อยู่ในกลุ่มเสี่ยงรั่วไหลและห้ามคลิกลิงก์ใดๆ
