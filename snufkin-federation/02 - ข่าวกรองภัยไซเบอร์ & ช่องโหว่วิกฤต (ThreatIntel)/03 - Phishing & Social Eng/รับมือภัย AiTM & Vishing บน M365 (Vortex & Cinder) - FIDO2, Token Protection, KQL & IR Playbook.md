---
title: "รับมือภัย AiTM & Vishing บน Microsoft 365 (กลุ่ม Vortex & Cinder): FIDO2, Token Protection, KQL & IR Playbook"
type: ThreatIntel
category: "02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)"
tags:
  - aitm
  - vishing
  - microsoft-365
  - entra-id
  - fido2
  - passkeys
  - vortex
  - cinder
  - kql
  - incident-response
updated: 2026-12-04
---

# 🎭 รับมือภัย AiTM & Vishing บน Microsoft 365 (กลุ่ม Vortex & Cinder): FIDO2, Token Protection, KQL & IR Playbook

> 🔗 **เชื่อมโยงระบบตัดสิทธิ์อัตโนมัติ (Zero-Touch SOAR):** [[Sentinel SOAR Playbook - สั่ง Block Sign-in & Revoke M365 Sessions อัตโนมัติสกัด AiTM (ARM Template)]]

---

## 1. วิเคราะห์ Attack Chain ของกลุ่ม Vortex & Cinder (Palo Alto Unit 42)

กลุ่มผู้โจมตี **Vortex** (เชี่ยวชาญ AiTM Proxy) และ **Cinder** มุ่งเป้าองค์กรกลุ่ม Healthcare, Pharma และการแพทย์ เพื่อขโมยข้อมูลผู้ป่วย (**PHI**) และงานวิจัยยา โดยไม่ "เจาะ" ช่องโหว่ซอฟต์แวร์ แต่สวมรอยผ่าน 4 ขั้นตอน:
1. **Vishing (`Voice Phishing`):** โทรศัพท์แอบอ้างเป็น IT Support ข้ามด่าน Email Security Gateway ทั้งหมด สร้างความเร่งด่วนหลอกให้เหยื่อเปิด URL ที่ส่งให้
2. **AiTM Proxy (`Adversary-in-the-Middle`):** เว็บล็อกอิน M365 ปลอมทำตัวเป็นทางผ่านรับ-ส่ง Traffic จริงกับ Microsoft เมื่อเหยื่อกดยืนยัน MFA สำเร็จ ตัว Proxy จะดักขโมย **Session Token** ทันที
3. **Persistence (`Rogue MFA Registration`):** ภายในไม่กี่นาทีหลังได้ Session Token ผู้โจมตีรีบลงทะเบียนอุปกรณ์ MFA ใหม่ของตัวเอง (เช่น **`Pixel 10a`**) ทำให้ต่อให้องค์กรสั่ง Reset Password อย่างเดียว ผู้โจมตีก็ยังล็อกอินกลับเข้ามาได้เรื่อยๆ
4. **Automated Exfiltration (`Python Graph API`):** รันสคริปต์ Python กวาดดาวน์โหลดไฟล์สำคัญจาก **SharePoint** และ **OneDrive** ด้วยความเร็วสูง

---

## 2. แนวทางป้องกันเชิงรุกบน Microsoft Entra ID (Hardening)

1. **เปลี่ยนผ่านสู่ Phishing-Resistant MFA ทันที:** เลิกพึ่งพา SMS OTP / TOTP แล้วบังคับใช้ **FIDO2 / Passkeys** หรือ **Windows Hello for Business** ซึ่งผูกกุญแจการยืนยันตัวตนเข้ากับ **Origin Domain จริง** ทำให้โดเมนปลอมของ AiTM Proxy นำไปสวมรอยต่อไม่ได้
2. **เปิดใช้ Token Protection (Conditional Access):** ผูก Session Token เข้ากับอุปกรณ์ขององค์กร (**Device-bound Token**) ต่อให้ Token ถูกขโมยออกไปก็ไม่สามารถนำไป Replay บนเครื่องผู้โจมตีได้
3. **ล็อกเงื่อนไขการลงทะเบียน MFA ใหม่ (`Security Info Registration`):** ตั้ง Conditional Access บังคับให้การเพิ่มอุปกรณ์ MFA ใหม่ทำได้เฉพาะจาก **Trusted Network / Compliant Device** หรือต้องใช้ **Temporary Access Pass (TAP)** ที่ทีม IT ออกให้เท่านั้น

---

## 3. ชุดคำสั่ง KQL ตรวจจับ 3 ระยะบน Microsoft Sentinel & Defender XDR

### 3.1 ตรวจจับ AiTM Sign-in ตามด้วยการลงทะเบียน MFA ใหม่ภายใน 30 นาที (High-Confidence)
```kql
let Lookback = 1d;
let TimeWindow = 30m;
// 1. ค้นหาการล็อกอินที่สำเร็จแต่มีความเสี่ยง หรือมาจากอุปกรณ์ที่ไม่ Compliant
let SuspiciousSignIns = SigninLogs
| where TimeGenerated >= ago(Lookback)
| where ResultType == "0"
| where RiskLevelDuringSignIn in ("medium", "high")
    or RiskEventTypes_V2 has_any ("anonymizedIPAddress", "unfamiliarFeatures", "maliciousIPAddress", "tokenIssuerAnomaly")
    or tostring(DeviceDetail.isCompliant) != "true"
| project SignInTime = TimeGenerated, UserPrincipalName = tolower(UserPrincipalName), SignInIP = IPAddress, Location, RiskEventTypes_V2;
// 2. ค้นหาการลงทะเบียน MFA Device ใหม่
let MFARegistrations = AuditLogs
| where TimeGenerated >= ago(Lookback)
| where OperationName in ("User registered security info", "User registered all required security info")
| extend UserPrincipalName = tolower(tostring(InitiatedBy.user.userPrincipalName))
| extend RegIP = tostring(InitiatedBy.user.ipAddress)
| extend ModifiedDetails = tostring(TargetResources[0].modifiedProperties)
| project MFARegTime = TimeGenerated, UserPrincipalName, RegIP, OperationName, ResultDescription, ModifiedDetails;
// 3. จับคู่เหตุการณ์ที่เกิดขึ้นภายใน 30 นาที
SuspiciousSignIns
| join kind=inner MFARegistrations on UserPrincipalName
| where MFARegTime between (SignInTime .. (SignInTime + TimeWindow))
| project SignInTime, MFARegTime, UserPrincipalName, SignInIP, RegIP, Location, RiskEventTypes_V2, ResultDescription, ModifiedDetails
| sort by MFARegTime desc
```

### 3.2 ตรวจจับการดูดข้อมูลจาก SharePoint / OneDrive ผ่านไลบรารี Python
```kql
OfficeActivity
| where TimeGenerated >= ago(1d)
| where OfficeWorkload in ("SharePoint", "OneDrive")
| where Operation in ("FileDownloaded", "FileSyncDownloadedFull")
| where UserAgent has_any ("python", "requests", "aiohttp", "urllib", "httpx")
| summarize
    DownloadCount = count(),
    UniqueFiles = dcount(OfficeObjectId),
    SampleFiles = make_set(SourceFileName, 10)
    by bin(TimeGenerated, 15m), UserId, ClientIP, UserAgent
| sort by DownloadCount desc
```

### 3.3 ตรวจจับ Mass Download (กรณีผู้โจมตีปลอม User-Agent เป็นเบราว์เซอร์ปกติ)
```kql
let Threshold = 50; // ปรับค่าตามพฤติกรรมปกติขององค์กร
OfficeActivity
| where TimeGenerated >= ago(1d)
| where OfficeWorkload in ("SharePoint", "OneDrive")
| where Operation in ("FileDownloaded", "FileSyncDownloadedFull")
| summarize
    DownloadCount = count(),
    UniqueFiles = dcount(OfficeObjectId),
    TargetSites = make_set(Site_Url, 5),
    UserAgents = make_set(UserAgent, 5)
    by bin(TimeGenerated, 10m), UserId, ClientIP
| where DownloadCount >= Threshold
| sort by DownloadCount desc
```
> 💡 **การปรับใช้บน Defender XDR Advanced Hunting:** เปลี่ยน `SigninLogs` เป็น `AADSignInEventsBeta` (`ErrorCode == 0`) และเปลี่ยน `OfficeActivity` เป็น `CloudAppEvents` (`Application in ("Microsoft SharePoint Online", "Microsoft OneDrive for Business")` และ `ActionType == "FileDownloaded"`)

---

## 4. Incident Response Playbook (Containment-First 5 ขั้นตอน)

1. **Out-of-Band Verification:** โทรยืนยันกับเจ้าของบัญชีทางเบอร์โทรศัพท์ตรง (**ห้ามทักทาง Email หรือ Teams ของบัญชีที่สงสัยว่าถูกยึดเด็ดขาด**) ว่าได้รับสายอ้างเป็น IT Support หรือเพิ่มอุปกรณ์ MFA ใหม่หรือไม่
2. **Containment (บล็อกบัญชี + ทำลาย Refresh/Session Token พร้อมกัน):**
   ```powershell
   Connect-MgGraph -Scopes "User.ReadWrite.All", "Directory.AccessAsUser.All"
   $UserId = "victim@yourdomain.com"

   # 1. บล็อกการเข้าสู่ระบบชั่วคราว
   Update-MgUser -UserId $UserId -AccountEnabled:$false

   # 2. ทำลาย Refresh Token และ Active Sessions ทั้งหมดทันที
   Revoke-MgUserSignInSession -UserId $UserId
   ```
3. **Eradication (ถอน MFA แปลกปลอม + เช็ก OAuth Apps & Inbox Rules ก่อนปลดบล็อกเสมอ):**
   ```powershell
   # ตรวจรายการ MFA ทั้งหมดเพื่อลบอุปกรณ์แปลกปลอม (เช่น Pixel 10a)
   Get-MgUserAuthenticationMethod -UserId $UserId | Format-Table Id, AdditionalProperties

   # ตรวจ Inbox Rules ที่แอบตั้งส่งต่อหรือลบอีเมลแจ้งเตือน
   Get-InboxRule -Mailbox $UserId | Select-Object Name, ForwardTo, DeleteMessage, MoveToFolder
   ```
   พร้อมตรวจสอบหน้า `Entra ID > Users > Applications` เพื่อถอด OAuth App ที่ถูกแอบกด Consent
4. **Exfiltration Scoping (สรุปรายชื่อไฟล์ที่รั่วไหลส่งประเมิน PDPA / PHI):**
   ```kql
   let AttackerIP = "x.x.x.x";
   let VictimUPN = "victim@yourdomain.com";
   OfficeActivity
   | where TimeGenerated between (datetime(2026-11-30T00:00:00Z) .. now())
   | where UserId =~ VictimUPN and ClientIP == AttackerIP
   | where Operation in ("FileDownloaded", "FileSyncDownloadedFull", "FileAccessed", "MailItemsAccessed")
   | project TimeGenerated, OfficeWorkload, Operation, SourceFileName, Site_Url, UserAgent, ClientIP
   | sort by TimeGenerated asc
   ```
5. **Recovery:** รีเซ็ตรหัสผ่านใหม่ ออก **Temporary Access Pass (TAP)** แบบใช้ครั้งเดียวให้ผู้ใช้ลงทะเบียน **FIDO2 / Passkey** หรือ **Windows Hello for Business** แล้วจึงเปิด `AccountEnabled:$true` พร้อมเฝ้าระวังพิเศษ 72 ชั่วโมง
