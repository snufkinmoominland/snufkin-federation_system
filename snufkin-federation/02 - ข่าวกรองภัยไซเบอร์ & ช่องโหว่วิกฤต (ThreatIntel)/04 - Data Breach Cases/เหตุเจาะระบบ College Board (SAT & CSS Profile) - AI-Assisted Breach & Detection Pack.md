---
title: "กรณีศึกษาเหตุเจาะระบบ College Board (SAT & CSS Profile): AI-Assisted Attack, Third-Party Risk & Detection Pack"
type: ThreatIntel
category: "02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)"
tags:
  - college-board
  - data-breach
  - third-party-risk
  - password-reset-abuse
  - kql
  - sigma
  - exchange-online
updated: 2026-12-04
---

# 🟠 กรณีศึกษาเหตุเจาะระบบ College Board (SAT & CSS Profile): AI-Assisted Breach, Third-Party Risk & Detection Pack

> 🔗 **เชื่อมโยง Playbook ตอบสนองอัตโนมัติ:** [[Microsoft Sentinel SOAR Playbook - กักกันอีเมล Phishing อัตโนมัติผ่าน Microsoft Graph Soft-Delete]]

---

## 1. สรุปเหตุการณ์และข่าวกรองล่าสุด (Threat Intelligence Overview)

**College Board** (องค์กรบริหารการจัดสอบ **SAT** และระบบขอทุนช่วยเหลือทางการเงิน **CSS Profile** ของมหาวิทยาลัยกว่า 400 แห่ง) ประสบเหตุถูกโจมตีทางไซเบอร์ในช่วงวันหยุด **Thanksgiving** (จังหวะที่ทีม IT เฝ้าระวังน้อยลง):

- **การโจมตีแบบ AI-Assisted:** ประเมินเบื้องต้นว่าผู้โจมตีใช้เครื่องมือ AI ขั้นสูงช่วยเร่งกระบวนการโจมตีและสั่ง Initiate Password Reset บัญชีผู้ใช้บางส่วน
- **ความเสี่ยงจาก Third-Party Vendor:** ยืนยันว่าผู้ให้บริการภายนอก (Third-Party Vendor) ที่จัดเก็บเอกสารขอความช่วยเหลือทางการเงินในระบบ CSS Profile ประสบเหตุถูกเจาะในห้วงเวลาใกล้เคียงกัน
- **ข้อมูลที่ได้รับผลกระทบ vs ข้อมูลที่ปลอดภัย:**
  - ชื่อ (Name) และ Email Address ของผู้ใช้บางส่วนรั่วไหล พร้อมมีการสั่งริเริ่ม Password Reset โดยไม่ได้รับอนุญาต
  - **ยังไม่พบหลักฐานการเข้าถึงคลังคะแนนสอบ (Test Scores) หรือเนื้อหาข้อสอบ**
- **มาตรการควบคุมฉุกเฉิน:** ระงับระบบสร้างบัญชีใหม่และยื่น CSS Profile ชั่วคราว, บังคับ Sign-out Active Sessions ทั้งหมด, บังคับ Reset Password และเปิดใช้ OTP ทุกครั้งที่ลงชื่อเข้าใช้

---

## 2. การวิเคราะห์เชิงเทคนิคและ MITRE ATT&CK Mapping

การที่ผู้โจมตีสั่ง Initiate Password Reset ได้ ร่วมกับการเจาะ Third-Party Vendor สร้างความเสี่ยง 2 ชั้น ทั้ง **Account Takeover (ATO)** และการใช้ข้อมูล PII มาทำ **Targeted Phishing / Vishing** หลอกขอ OTP หรือหลอกโอนเงินค่าธรรมเนียม/ทุนการศึกษา

| MITRE Tactic | Technique ID | เทคนิคที่เกี่ยวข้องกับเหตุการณ์ | นัยสำคัญเชิงป้องกัน |
| :--- | :---: | :--- | :--- |
| **Initial Access** | `T1199` | Trusted Relationship (Third-Party Vendor Compromise) | ความเสี่ยง Supply Chain ของ Vendor ที่ถือเอกสารการเงินครอบครัวใน CSS Profile |
| **Persistence / Impact** | `T1098` | Account Manipulation (Unauthorized Password Reset Abuse) | บ่งชี้ว่าผู้โจมตีเข้าถึง API หรือสิทธิ์ระดับ Account Management ได้โดยตรง |
| **Collection** | `T1530` | Data from Cloud Storage / External Repository | เป้าหมายหลักคือเอกสารภาษี รายได้ครัวเรือน และ SSN ในระบบขอทุน มากกว่าคะแนนสอบ |
| **Initial Access (Secondary)** | `T1566.002` | Spearphishing Link (Post-Breach Impersonation) | แคมเปญแอบอ้างอีเมลแจ้ง Reset Password หรือ *"Disabled Account Assistance"* ปลอม |

---

## 3. Threat Hunting & Detection Engineering Pack

### 3.1 KQL #1 — ล่าอีเมล Phishing แอบอ้าง College Board & CSS Profile (Defender XDR / Sentinel)
```kusto
let OfficialDomains = dynamic(["collegeboard.org", "email.collegeboard.org", "cb.org"]);
let LureKeywords = dynamic([
    "college board", "collegeboard", "css profile",
    "sat account", "disabled account assistance",
    "financial aid deadline", "one-time security code"
]);
EmailEvents
| where Timestamp > ago(14d)
| where EmailDirection == "Inbound"
| where not(SenderFromDomain has_any (OfficialDomains))
| where Subject has_any (LureKeywords) or SenderDisplayName has_any (LureKeywords)
| join kind=leftouter (
    EmailUrlInfo
    | where Timestamp > ago(14d)
    | summarize Urls = make_set(Url, 10), UrlDomains = make_set(UrlDomain, 10) by NetworkMessageId
) on NetworkMessageId
| where isempty(UrlDomains) or not(UrlDomains has_any (OfficialDomains))
| project Timestamp, NetworkMessageId, InternetMessageId, RecipientEmailAddress, SenderFromAddress, SenderFromDomain, Subject, DeliveryAction
| sort by Timestamp desc
```

### 3.2 KQL #2 — ตรวจจับการสั่ง Password Reset ผิดปกติแบบความถี่สูง (Entra ID / Sentinel)
ใช้ดักจับพฤติกรรม AI-assisted หรือ Automated Script ที่ยิงคำสั่ง Reset Password จำนวนมากนอกเวลาทำการหรือช่วงวันหยุด:
```kusto
let Lookback = 1h;
let ResetThreshold = 10;
AuditLogs
| where TimeGenerated > ago(24h)
| where OperationName in~ (
    "Reset user password",
    "Reset password (self-service)",
    "Reset password (by admin)",
    "Change user password"
)
| extend Actor = coalesce(
    tostring(InitiatedBy.user.userPrincipalName),
    tostring(InitiatedBy.app.displayName),
    "Unknown"
)
| extend ActorIP = tostring(InitiatedBy.user.ipAddress)
| extend TargetUser = tostring(TargetResources[0].userPrincipalName)
| summarize
    ResetCount = count(),
    DistinctTargets = dcount(TargetUser),
    SampleTargets = make_set(TargetUser, 10),
    Results = make_set(Result)
    by bin(TimeGenerated, Lookback), Actor, ActorIP, OperationName
| where DistinctTargets >= ResetThreshold
| sort by DistinctTargets desc
```

### 3.3 Sigma Rule — Automated Bulk Password Reset Initiation (IAM / Web Auth Logs)
```yaml
title: Anomalous Bulk Password Reset Initiation
id: 7f4a9c21-8e34-4b1e-9d6a-2c5e8f1b4a09
status: experimental
description: Detects high-frequency password reset requests initiated by a single IP, service principal, or administrative account
references:
    - https://newsroom.collegeboard.org/securityupdate
author: Threat Hunting Team
date: 2026-12-02
tags:
    - attack.persistence
    - attack.impact
    - attack.t1098
logsource:
    category: application
    product: iam
detection:
    selection:
        event.action|contains:
            - 'password_reset'
            - 'ResetPassword'
            - 'user.account.reset_password'
            - 'initiate_password_reset'
    timeframe: 15m
    condition: selection | count(user.target.name) by source.ip > 10
falsepositives:
    - Legitimate enterprise-wide password rotation or incident response forced resets by IT Helpdesk
level: high
```

### 3.4 Exchange Online PowerShell — สคริปต์ตรวจสอบอีเมลแอบอ้างในองค์กร/สถานศึกษา
```powershell
Connect-ExchangeOnline -ShowBanner:$false

$StartDate = (Get-Date).AddDays(-7)
$EndDate = Get-Date
$OfficialDomains = @("collegeboard.org", "email.collegeboard.org", "cb.org")

$SuspiciousMessages = Get-MessageTrace -StartDate $StartDate -EndDate $EndDate -PageSize 5000 |
    Where-Object {
        ($_.Subject -match "College Board|CSS Profile|SAT|Disabled Account Assistance") -and
        ($OfficialDomains -notcontains ($_.SenderAddress -split "@")[-1])
    }

if ($SuspiciousMessages) {
    $SuspiciousMessages |
        Select-Object Received, SenderAddress, RecipientAddress, Subject, Status, FromIP |
        Export-Csv -Path ".\CollegeBoard_Phishing_Hunt_$(Get-Date -Format 'yyyyMMdd').csv" -NoTypeInformation
    Write-Warning "Found $($SuspiciousMessages.Count) suspicious messages. Review exported CSV."
} else {
    Write-Output "No suspicious College Board impersonation emails detected in the last 7 days."
}
```
