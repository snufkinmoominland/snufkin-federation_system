---
title: "คู่มือตั้งค่า AppLocker & WDAC ควบคุมและบล็อกแอปที่ไม่น่าเชื่อถือจาก Microsoft Store"
type: Playbook
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - wdac
  - applocker
  - app-control
  - microsoft-store
  - intune
  - gpo
  - windows-hardening
updated: 2026-12-04
---

# 🛡️ คู่มือตั้งค่า AppLocker & WDAC ควบคุมแอป Microsoft Store (Intune OMA-URI & GPO)

> 🔗 ต่อเนื่องจากกรณีศึกษา: [[Vinci RAT ผ่าน Microsoft Store - กลไก LOTS, AMSI Bypass & ชุดตรวจจับ Sigma-KQL]]

> [!important] ข้อเท็จจริงสำคัญก่อนตั้งค่า
> แอปบน Microsoft Store **ทุกตัว** ผ่านการเซ็นรับรอง (Code-Signed) โดยโครงสร้างของ Store เอง ดังนั้นหากตั้งค่าเพียง *"เชื่อถือสิ่งที่ Microsoft เซ็น"* มัลแวร์อย่าง `Setup Assistant` ก็ยังผ่านด่านเข้าไปได้ การป้องกันจึงต้องระบุระดับ **Package Family Name (PFN)** หรือ **Publisher ID** ของแอปที่องค์กรอนุญาตเท่านั้น!

---

## 1. เปรียบเทียบ AppLocker vs WDAC (App Control for Business)

| คุณสมบัติ | AppLocker (Packaged App Rules) | WDAC / App Control for Business |
| :--- | :--- | :--- |
| **ระดับการบังคับใช้** | User-mode (แยกตามผู้ใช้/กลุ่ม AD ได้) | Kernel-mode + User-mode (คุมทั้งเครื่อง) |
| **การจัดการหลัก** | Active Directory / Group Policy (GPO) | Microsoft Intune (OMA-URI) / GPO Startup Script |
| **สิทธิ์ Local Admin** | ผู้ที่มีสิทธิ์ Local Admin อาจปิดกั้นหรือเลี่ยงได้ | แม้แต่ Local Admin ก็ปิดไม่ได้ (เมื่อล็อก Signed Policy/UEFI) |
| **Event ID สำคัญ** | Audit = `8022` (ใน `AppLocker/Packaged app-Deployment`) | Audit = `3076` / Block จริง = `3077` (ใน `CodeIntegrity/Operational`) |

---

## 2. สคริปต์สร้างนโยบาย WDAC อนุญาตเฉพาะแอป Store ที่กำหนด (`Build-WDACStorePolicy.ps1`)

สคริปต์นี้สร้าง **Base Policy** จากเทมเพลต `AllowMicrosoft.xml` (บล็อกแอป Store ภายนอกทั้งหมด) แล้วสแกนสร้าง **Supplemental Policy** เฉพาะแอปที่องค์กรอนุญาต แปลงเป็นไฟล์ `.cip` พร้อมทดสอบใน **Audit Mode**:

```powershell
#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

$WorkDir = "C:\WDAC_Policies"
New-Item -Path $WorkDir -ItemType Directory -Force | Out-Null

# รายชื่อแพ็กเกจแอป Store ที่องค์กรอนุญาต (ตรวจชื่อจริงด้วย Get-AppxPackage)
$AllowedStoreApps = @(
    "*CompanyPortal*",
    "*Microsoft.Teams*",
    "*Zoom*",
    "*Adobe*"
)

$BaseTemplate  = "$env:WINDIR\schemas\CodeIntegrity\ExamplePolicies\AllowMicrosoft.xml"
$BasePolicyXml = "$WorkDir\BasePolicy_AllowMicrosoft.xml"
$SuppPolicyXml = "$WorkDir\Supplemental_AllowedStoreApps.xml"
$TempXmlList   = @()

# 1. สร้าง Base Policy + เปิดรับ Supplemental Policies
Copy-Item -Path $BaseTemplate -Destination $BasePolicyXml -Force
Set-CIPolicyIdInfo -FilePath $BasePolicyXml -PolicyName "Org_Base_AllowMicrosoft" -ResetPolicyID
Set-RuleOption -FilePath $BasePolicyXml -Option 0   # Enabled:UMCI
Set-RuleOption -FilePath $BasePolicyXml -Option 3   # Enabled:Audit Mode (ทดสอบก่อนบล็อกจริง)
Set-RuleOption -FilePath $BasePolicyXml -Option 16  # Enabled:Update Policy No Reboot
Set-RuleOption -FilePath $BasePolicyXml -Option 17  # Enabled:Allow Supplemental Policies

# 2. สแกนแอป Store ที่อนุญาตและรวมเป็น Supplemental Policy
$Index = 1
foreach ($AppPattern in $AllowedStoreApps) {
    $Packages = Get-AppxPackage -AllUsers -Name $AppPattern -ErrorAction SilentlyContinue
    foreach ($Pkg in $Packages) {
        $Rules = New-CIPolicyRule -Package $Pkg
        if ($Rules) {
            $TempXml = "$WorkDir\Temp_AppRule_$Index.xml"
            New-CIPolicy -MultiplePolicyFormat -FilePath $TempXml -Rules $Rules -UserPEs
            $TempXmlList += $TempXml
            $Index++
        }
    }
}

Merge-CIPolicy -PolicyPaths $TempXmlList -OutputFilePath $SuppPolicyXml | Out-Null
Set-CIPolicyIdInfo -FilePath $SuppPolicyXml `
    -PolicyName "Org_Supplemental_StoreApps" `
    -BasePolicyToSupplementPath $BasePolicyXml `
    -ResetPolicyID
Set-RuleOption -FilePath $SuppPolicyXml -Option 3
Set-RuleOption -FilePath $SuppPolicyXml -Option 16
Remove-Item -Path $TempXmlList -Force

# 3. แปลง XML เป็นไบนารี {PolicyID}.cip
[xml]$BaseXmlObj = Get-Content -Path $BasePolicyXml
$BaseCip = "$WorkDir\$($BaseXmlObj.SiPolicy.PolicyID).cip"
ConvertFrom-CIPolicy -XmlFilePath $BasePolicyXml -BinaryFilePath $BaseCip | Out-Null

[xml]$SuppXmlObj = Get-Content -Path $SuppPolicyXml
$SuppCip = "$WorkDir\$($SuppXmlObj.SiPolicy.PolicyID).cip"
ConvertFrom-CIPolicy -XmlFilePath $SuppPolicyXml -BinaryFilePath $SuppCip | Out-Null
```

*(เมื่อทดสอบ Audit Mode ผ่านแล้วไม่พบแอปงานปกติติด Event ID `3076` ให้รัน `Set-RuleOption ... -Option 3 -Delete` ทั้ง 2 ไฟล์แล้วแปลงเป็น `.cip` ซ้ำเพื่อสลับสู่โหมด **Enforce**)*

---

## 3. การกระจายนโยบาย Multi-Policy `.cip` สู่เครื่องลูกข่ายทั้งองค์กร

### แนวทางที่ 1: ผ่าน Microsoft Intune (Custom OMA-URI)
1. จดค่า GUID ของไฟล์ `.cip` ทั้ง 2 ไฟล์ **โดยตัดเครื่องหมายปีกกา `{ }` ออก**
2. สร้างโปรไฟล์ `Windows 10 and later` ➔ `Templates` ➔ `Custom` แล้วเพิ่ม 2 แถว:
   - **OMA-URI:** `./Vendor/MSFT/ApplicationControl/Policies/<GUID_ไม่มีปีกกา>/Policy`
   - **Data type:** `Base64` (อัปโหลดไฟล์ `.cip` คู่ที่ตรงกับ GUID)

### แนวทางที่ 2: ผ่าน Active Directory GPO Startup Script (บังคับใช้ทันทีโดยไม่ต้อง Reboot ซ้ำ)
วางไฟล์ `.cip` ทั้งคู่ไว้บน `SYSVOL` แล้วรันสคริปต์ Startup ดังนี้:
```powershell
$ErrorActionPreference = "Stop"
$SourceDir = "\\corp.local\SYSVOL\corp.local\scripts\WDAC_Policies"
$TargetDir = "$env:WINDIR\System32\CodeIntegrity\CiPolicies\Active"

Get-ChildItem -Path $SourceDir -Filter "*.cip" | ForEach-Object {
    $DestPath = Join-Path -Path $TargetDir -ChildPath $_.Name
    Copy-Item -Path $_.FullName -Destination $DestPath -Force
    Invoke-CimMethod -Namespace "root\Microsoft\Windows\CI" `
        -ClassName "PS_UpdateAndCompareCIPolicy" `
        -MethodName "Update" `
        -Arguments @{ filepath = $DestPath } | Out-Null
}
```
