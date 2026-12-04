---
title: "แกะรอยแคมเปญแพ็กเกจ NuGet อันตราย & osk.exe DLL Side-loading: Sigma, KQL, Hunting & Live Triage"
type: ThreatIntel
category: "07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)"
tags:
  - nuget
  - supply-chain-attack
  - dll-side-loading
  - osk-exe
  - lots
  - sigma
  - kql
  - dfir
  - powershell
updated: 2026-12-04
---

# 🟠 แกะรอยแคมเปญแพ็กเกจ NuGet อันตราย & `osk.exe` DLL Side-loading: Sigma, KQL, Hunting & Live Triage

> 🔗 **เชื่อมโยงสถาปัตยกรรมป้องกันระยะยาวฝั่ง DevSecOps:** [[คู่มือป้องกัน .NET Supply Chain - Private NuGet Feed, Lock File, CycloneDX SBOM & Dependency-Track]]

---

## 1. ภาพรวมแคมเปญโจมตีนักพัฒนา .NET (Socket Threat Research)

นักวิจัยจาก **Socket** ตรวจพบแพ็กเกจ **NuGet อันตราย 13 รายการ** (แคมเปญยาวนานกว่า 3 เดือน ตั้งแต่ 23 ก.ค. – 4 พ.ย. 2026) ที่ผสาน **Fake Job Assessment** เข้ากับ **Living off Trusted Sites (LoTS)** และ **DLL Side-loading**:
1. **หลอกด้วยแบบทดสอบสมัครงานปลอม:** ส่งโปรเจกต์ทดสอบให้ .NET Developer ซึ่งอ้างอิงแพ็กเกจปลอมในกลุ่ม **WinUI 3 / WPF Components**
2. **ดึง Payload ผ่าน GitHub (`LoTS`):** เมื่อสั่ง Build/Run โค้ดจะดาวน์โหลดมัลแวร์จาก `raw.githubusercontent.com` ซึ่ง Corporate Firewall มักอนุญาตผ่าน
3. **พรางตัวด้วย `osk.exe` (`DLL Side-loading`):** นำไบนารีแท้ของ Microsoft On-Screen Keyboard (`osk.exe`) ไปวางนอก `C:\Windows\System32\` คู่กับไฟล์ `.dll` อันตราย เพื่อหลบเลี่ยง Antivirus/EDR
4. **ความเสี่ยงตกค้างใน Global Cache:** ต่อให้ลบโปรเจกต์ทดสอบทิ้งไปแล้ว แพ็กเกจที่เคย Restore มักยังค้างอยู่ใน `%userprofile%\.nuget\packages` (Windows) หรือ `~/.nuget/packages` (macOS/Linux)

---

## 2. ชุดกฎตรวจจับ Sigma Rules & Defender XDR KQL

### 2.1 Sigma Rule A: ตรวจจับ `osk.exe` รันนอก `System32` หรือโหลด DLL จาก User-Writable Path
```yaml
title: Potential DLL Side-Loading via osk.exe
id: 8b9c1a2d-4f3e-4a1b-9c8d-7e6f5a4b3c2d
status: experimental
description: Detects execution of osk.exe from non-standard directories or loading DLLs from user-writable paths
author: Threat Hunting Team
date: 2026/11/30
logsource:
    category: image_load
    product: windows
detection:
    selection_process:
        Image|endswith: '\osk.exe'
    selection_suspicious_dll_path:
        ImageLoaded|contains:
            - '\Users\'
            - '\AppData\'
            - '\Temp\'
            - '\ProgramData\'
            - '\.nuget\'
    filter_legit_path:
        Image|startswith:
            - 'C:\Windows\System32\'
            - 'C:\Windows\SysWOW64\'
    condition: selection_process and (selection_suspicious_dll_path or not filter_legit_path)
falsepositives:
    - Rare third-party accessibility wrappers (verify digital signature of loaded DLLs)
level: high
tags:
    - attack.defense_evasion
    - attack.t1574.002
```

### 2.2 Sigma Rule B: ตรวจจับ `osk.exe` ออกอินเทอร์เน็ตไปยัง GitHub (`T1102`)
```yaml
title: Suspicious Network Connection by osk.exe to GitHub
id: 3f7a9d1e-2c4b-4e8a-b1f0-9d8c7b6a5e4f
status: experimental
description: Detects osk.exe initiating DNS queries or network connections to GitHub domains
author: Threat Hunting Team
date: 2026/11/30
logsource:
    category: dns_query
    product: windows
detection:
    selection:
        Image|endswith: '\osk.exe'
        QueryName|endswith:
            - 'raw.githubusercontent.com'
            - 'github.com'
            - 'githubusercontent.com'
    condition: selection
falsepositives:
    - None expected (osk.exe does not legitimately query GitHub)
level: critical
tags:
    - attack.command_and_control
    - attack.t1102
```

### 2.3 KQL Queries บน Microsoft Defender XDR / Sentinel
```kql
// Query A: ตรวจจับ osk.exe รันนอก System32 หรือโหลด DLL จาก Path ผู้ใช้
DeviceImageLoadEvents
| where Timestamp > ago(30d)
| where InitiatingProcessFileName =~ "osk.exe"
| where not(InitiatingProcessFolderPath startswith @"C:\Windows\System32\" or InitiatingProcessFolderPath startswith @"C:\Windows\SysWOW64\")
    or FolderPath has_any (@"\AppData\", @"\Temp\", @"\Users\", @"\ProgramData\", @"\.nuget\")
| project Timestamp, DeviceName, AccountName = InitiatingProcessAccountName,
          ProcessPath = InitiatingProcessFolderPath,
          ParentProcess = InitiatingProcessParentFileName,
          LoadedDLL = FileName, LoadedDLLPath = FolderPath, SHA256
| sort by Timestamp desc
```

```kql
// Query B: ตรวจจับการเชื่อมต่อไปยัง raw.githubusercontent.com จาก osk.exe หรือ .NET Build Process
DeviceNetworkEvents
| where Timestamp > ago(30d)
| where RemoteUrl has "raw.githubusercontent.com"
| where InitiatingProcessFileName in~ ("osk.exe", "dotnet.exe", "msbuild.exe", "powershell.exe", "pwsh.exe", "cmd.exe")
| extend SeverityHint = iff(InitiatingProcessFileName =~ "osk.exe", "CRITICAL_OSK_NET", "BUILD_OR_SCRIPT_NET")
| project Timestamp, SeverityHint, DeviceName,
          InitiatingProcessFileName, InitiatingProcessCommandLine,
          InitiatingProcessParentFileName, RemoteUrl, RemoteIP
| sort by SeverityHint asc, Timestamp desc
```

---

## 3. สคริปต์ PowerShell สแกน NuGet Global Cache & Rogue `osk.exe` (`Hunt-NuGetOsk.ps1`)

```powershell
# รันด้วยสิทธิ์ Administrator เพื่อสแกนครบทุก User Profile (รองรับ MDE Live Response / Intune / WinRM)
$MaliciousPackages = @(
    "example-malicious-winui-pkg"
    # เพิ่มรายชื่อแพ็กเกจอันตรายทั้ง 13 รายการจากรายงาน Socket ที่นี่
)

$StartDate = Get-Date "2026-07-23"
$EndDate   = Get-Date "2026-11-30"

Write-Host "=== [1/3] กำลังตรวจสอบ NuGet Global Cache ===" -ForegroundColor Cyan
$UserProfiles  = Get-ChildItem -Path "C:\Users" -Directory -ErrorAction SilentlyContinue
$NuGetFindings = @()

foreach ($Profile in $UserProfiles) {
    $NuGetPath = Join-Path $Profile.FullName ".nuget\packages"
    if (Test-Path $NuGetPath) {
        $Packages = Get-ChildItem -Path $NuGetPath -Directory -ErrorAction SilentlyContinue
        foreach ($Pkg in $Packages) {
            $IsIoCMatch = $MaliciousPackages -contains $Pkg.Name
            $IsSuspiciousKeyword = ($Pkg.Name -match "winui|wpf") -and ($Pkg.CreationTime -ge $StartDate -and $Pkg.CreationTime -le $EndDate)
            if ($IsIoCMatch -or $IsSuspiciousKeyword) {
                $Reason = if ($IsIoCMatch) { "CRITICAL: Matched IoC List" } else { "REVIEW: WinUI/WPF pkg created in campaign window" }
                $NuGetFindings += [PSCustomObject]@{
                    User         = $Profile.Name
                    PackageName  = $Pkg.Name
                    CreationTime = $Pkg.CreationTime
                    Reason       = $Reason
                    Path         = $Pkg.FullName
                }
            }
        }
    }
}
if ($NuGetFindings.Count -gt 0) { $NuGetFindings | Format-Table -AutoSize }

Write-Host "`n=== [2/3] กำลังค้นหา osk.exe นอกโฟลเดอร์ระบบ & ตรวจ Signature DLL ข้างเคียง ===" -ForegroundColor Cyan
$RogueOskFiles = Get-ChildItem -Path "C:\Users", "C:\ProgramData", "C:\Temp" -Filter "osk.exe" -Recurse -Force -ErrorAction SilentlyContinue
foreach ($File in $RogueOskFiles) {
    Write-Host "[!] ALERT: $($File.FullName) | Created: $($File.CreationTime)" -ForegroundColor Red
    $SiblingDlls = Get-ChildItem -Path $File.DirectoryName -Filter "*.dll" -Force -ErrorAction SilentlyContinue
    foreach ($Dll in $SiblingDlls) {
        $Sig = Get-AuthenticodeSignature -FilePath $Dll.FullName
        Write-Host "    -> DLL ร่วมโฟลเดอร์: $($Dll.Name) | Signature: $($Sig.Status) | Signer: $($Sig.SignerCertificate.Subject)"
    }
}

Write-Host "`n=== [3/3] ตรวจสอบ Process osk.exe ที่กำลังทำงานอยู่ ===" -ForegroundColor Cyan
$RunningOsk = Get-CimInstance Win32_Process -Filter "Name = 'osk.exe'" -ErrorAction SilentlyContinue
foreach ($Proc in $RunningOsk) {
    $IsLegitPath = $Proc.ExecutablePath -like "C:\Windows\System32\*" -or $Proc.ExecutablePath -like "C:\Windows\SysWOW64\*"
    if (-not $IsLegitPath) {
        Write-Host "[!] CRITICAL: PID $($Proc.ProcessId) รันจาก Path ผิดปกติ: $($Proc.ExecutablePath)" -ForegroundColor Red
    }
}
```

---

## 4. ขั้นตอนรับมือเหตุเครื่อง Developer ติดเชื้อ & สคริปต์เก็บหลักฐาน (`Live Triage`)

> 🛑 **กฎเหล็ก:** ห้ามสั่ง Shutdown หรือรีบลบไฟล์ทิ้งก่อนเก็บหลักฐาน Volatile Data และต้องถือว่า **Secrets ทุกชิ้นบนเครื่อง Developer รั่วไหลแล้วทั้งหมด**!

1. **Containment:** สั่ง `Isolate Device` ผ่าน EDR (หรือถอดสาย LAN / ปิด Wi-Fi โดยไม่ปิดเครื่อง)
2. **Live Triage Collection:** รันสคริปต์เก็บหลักฐานด้านล่างเพื่อดึง Network, Process/Loaded DLLs, Persistence, Sample `.bin` + SHA-256 และ `.evtx` Logs
3. **Total Credential Rotation:** เพิกถอนและออกใหม่ทันทีทั้ง **GitHub/GitLab/Azure DevOps PAT**, **SSH Keys (`~/.ssh/`)**, **Cloud CLI Credentials (`~/.aws/`, `~/.azure/`, `~/.kube/`)**, API Keys ใน `.env` และรีเซ็ต AD/Entra ID พร้อม Revoke Sessions
4. **Source Code Audit & Re-image:** ตรวจ Git Commit History ย้อนหลัง 3 เดือนของเครื่องนั้นว่ามีการแอบแทรก Backdoor หรือไม่ แล้วทำ **Wipe & Re-image** เครื่องใหม่ทั้งหมด

### สคริปต์ PowerShell เก็บหลักฐานนิติวิทยาศาสตร์เบื้องต้น (`Collect-NuGetOskTriage.ps1`)
```powershell
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$OutDir    = "C:\IR_Triage_$($env:COMPUTERNAME)_$Timestamp"
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# 1. Active Network Connections & DNS Cache
Get-NetTCPConnection | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess,
    @{N="ProcessName";E={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}} |
    Export-Csv "$OutDir\01_NetworkConnections.csv" -NoTypeInformation
Get-DnsClientCache | Export-Csv "$OutDir\01_DNSCache.csv" -NoTypeInformation

# 2. Running Processes & Loaded Modules ของ osk.exe
Get-CimInstance Win32_Process | Select-Object ProcessId, ParentProcessId, Name, ExecutablePath, CommandLine, CreationDate |
    Export-Csv "$OutDir\02_RunningProcesses.csv" -NoTypeInformation
$OskProc = Get-Process -Name "osk" -ErrorAction SilentlyContinue
if ($OskProc) {
    $OskProc.Modules | Select-Object ModuleName, FileName, FileVersion |
        Export-Csv "$OutDir\02_OskLoadedModules.csv" -NoTypeInformation
}

# 3. Persistence (Registry Run Keys & Scheduled Tasks)
$RegPaths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce",
    "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
    "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce"
)
$RegResults = foreach ($Path in $RegPaths) {
    if (Test-Path $Path) { Get-ItemProperty -Path $Path }
}
$RegResults | Out-File "$OutDir\03_RegistryRunKeys.txt"
Get-ScheduledTask | Where-Object { $_.State -ne "Disabled" } |
    Select-Object TaskName, TaskPath, State, @{N="Execute";E={$_.Actions.Execute}}, @{N="Args";E={$_.Actions.Arguments}} |
    Export-Csv "$OutDir\03_ScheduledTasks.csv" -NoTypeInformation

# 4. เก็บตัวอย่าง Rogue osk.exe + DLLs (เปลี่ยนนามสกุลเป็น .bin กันเผลอรัน) พร้อมคำนวณ SHA256
$SampleDir = "$OutDir\04_Samples"
New-Item -ItemType Directory -Path $SampleDir -Force | Out-Null
$RogueOsk = Get-ChildItem -Path "C:\Users", "C:\ProgramData", "C:\Temp" -Filter "osk.exe" -Recurse -Force -ErrorAction SilentlyContinue
$HashReport = @()
foreach ($File in $RogueOsk) {
    $FilesToCollect = Get-ChildItem -Path $File.DirectoryName -Include "*.exe", "*.dll", "*.ps1", "*.bat" -File -Force -ErrorAction SilentlyContinue
    foreach ($Item in $FilesToCollect) {
        $Hash = (Get-FileHash -Path $Item.FullName -Algorithm SHA256).Hash
        $HashReport += [PSCustomObject]@{ FileName=$Item.Name; OriginalPath=$Item.FullName; SHA256=$Hash; CreationTime=$Item.CreationTime }
        Copy-Item -Path $Item.FullName -Destination "$SampleDir\$($Item.Name)_$($Hash.Substring(0,8)).bin" -Force -ErrorAction SilentlyContinue
    }
}
$HashReport | Export-Csv "$OutDir\04_SampleHashes.csv" -NoTypeInformation

# 5. Export Windows Event Logs (PowerShell, Sysmon & Security)
foreach ($Log in @("Microsoft-Windows-PowerShell/Operational", "Microsoft-Windows-Sysmon/Operational", "Security")) {
    $SafeName = $Log -replace "[/\\]", "_"
    wevtutil epl "$Log" "$OutDir\05_$SafeName.evtx" 2>$null
}
Write-Host "[+] เก็บหลักฐานเสร็จสมบูรณ์ที่: $OutDir" -ForegroundColor Green
```
