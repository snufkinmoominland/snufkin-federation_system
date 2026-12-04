---
title: "SoftwareOK Supply Chain Attack (Q-Dir & DesktopOK): วิเคราะห์ Python RAT พร้อมกฎ Sigma, YARA, KQL & Splunk"
type: ThreatIntel
category: "09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)"
tags:
  - softwareok
  - supply-chain-attack
  - python-rat
  - q-dir
  - desktopok
  - sigma
  - yara
  - kql
  - splunk
updated: 2026-12-04
---

# 🔴 SoftwareOK Supply Chain Attack (`Q-Dir` & `DesktopOK`): วิเคราะห์ Python RAT พร้อมกฎ Sigma, YARA, KQL & Splunk

> 🔗 **คู่มือระงับเหตุและล้างเครื่อง (IR Playbook):** [[IR & Containment Playbook - รับมือเครื่องติดมัลแวร์ SoftwareOK Python RAT (py_client_dsv2)]]

---

## 1. ภาพรวมเหตุการณ์และข้อควรระวังทางเทคนิคที่ทีม SOC ต้องรู้

AhnLab (ASEC) ตรวจพบการโจมตีแบบ **Supply Chain Attack** บนเว็บไซต์ทางการของ **SoftwareOK** โดยตัวติดตั้งยูทิลิตียอดนิยมอย่าง **`Q-Dir`** (`12.83–12.85`) และ **`DesktopOK`** (`12.82`, `12.85`, `12.88`) ถูกดัดแปลงฝัง **Python RAT (`py_client_dsv2.py`)** ทั้งในหน้าดาวน์โหลดและกลไก Auto-update:

> [!danger] จุดอันตราย 2 ข้อที่ห้ามพลาดตอนตรวจสอบ!
> 1. **ห้ามรัน `Get-WmiObject Win32_Product` ใน Production!** เพราะจะกระตุ้นให้ Windows Installer ทำ Consistency Check ทุกแพ็กเกจ MSI จน CPU/I/O พุ่งสูง และที่สำคัญ `Q-Dir` / `DesktopOK` มักเป็น **Portable EXE / Non-MSI** ทำให้ `Win32_Product` มองไม่เห็น (เกิด False Negative!)
> 2. **การกด Uninstall โปรแกรมไม่ได้ลบมัลแวร์!** เพราะ Dropper แตกชุด `Python 3.9 Runtime` พกพาแยกไว้ใน `C:\ProgramData\...\DeviceSync\b2\` และฝัง Scheduled Task แยกต่างหาก

### ตาราง Indicators of Compromise (IoCs)
| ประเภท IoC | รายละเอียดที่ตรวจพบ | แหล่งที่ใช้ตรวจสอบ |
| :--- | :--- | :--- |
| **Payload Staging Host** | `mail.c1a2.top` (`/dl/7zr.exe`, `/dl/dsv2_py39_agent.7z`) | DNS Logs, Web Proxy |
| **C2 Server** | `8.210.69.51` พอร์ต `9876` (Raw TCP) | Firewall Flow Logs, EDR Network |
| **Drop Path** | `C:\ProgramData\Microsoft\DeviceSync\b2\` หรือ `C:\ProgramData\DeviceSync\b2\` | File System, EDR File Events |
| **Malicious Files** | `py39\pythonw.exe`, `py39\agent\py_client_dsv2.py` *(สแกน AV/EDR 1,206 รายการ)* | Sysmon Event ID 1, EDR Process |
| **Scheduled Task** | `\UPnp\MicrosoftEdge_dcntel` | Security Event ID `4698` / `4700` |

---

## 2. สคริปต์ PowerShell สำหรับ Threat Hunting อย่างปลอดภัย (แทน `Win32_Product`)

```powershell
# 1. ตรวจหา Scheduled Task แปลกปลอม
Get-ScheduledTask | Where-Object { $_.TaskName -match "MicrosoftEdge_dcntel" }

# 2. ตรวจหาโฟลเดอร์ซ่อน Python RAT
Test-Path "C:\ProgramData\Microsoft\DeviceSync\b2", "C:\ProgramData\DeviceSync\b2"

# 3. ตรวจโปรเซส pythonw.exe ที่รันสคริปต์ RAT
Get-CimInstance Win32_Process -Filter "Name = 'pythonw.exe'" |
    Select-Object ProcessId, CommandLine |
    Where-Object { $_.CommandLine -match "py_client_dsv2|DeviceSync" }

# 4. ตรวจการเชื่อมต่อ C2 (8.210.69.51:9876)
Get-NetTCPConnection -ErrorAction SilentlyContinue |
    Where-Object { $_.RemoteAddress -eq "8.210.69.51" -or $_.RemotePort -eq 9876 }

# 5. ค้นหา Q-Dir / DesktopOK ผ่าน Registry & Public Folder อย่างปลอดภัย
$RegPaths = @(
    "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*"
)
Get-ItemProperty $RegPaths -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match "Q-Dir|DesktopOK" } |
    Select-Object DisplayName, DisplayVersion, InstallLocation
Get-ChildItem "C:\Users\Public" -Filter "*Q-Dir*","*DesktopOK*" -ErrorAction SilentlyContinue
```

---

## 3. กฎตรวจจับ YARA, Defender XDR (KQL) และ Splunk (SPL)

### 3.1 YARA Rule ตรวจจับสคริปต์ Python RAT (จับทั้ง IoC และพฤติกรรมสแกน AV/EDR)
```yara
rule MAL_Py_SoftwareOK_DSv2_RAT_Nov2026
{
    meta:
        description = "Detects the Python RAT (py_client_dsv2.py) deployed in the SoftwareOK supply chain attack"
        date = "2026-11-30"
        severity = "critical"

    strings:
        $c2_ip     = "8.210.69.51" ascii wide
        $c2_port   = "9876" ascii wide
        $task_name = "MicrosoftEdge_dcntel" ascii wide nocase
        $script_id = "py_client_dsv2" ascii wide nocase
        $drop_dir  = "DeviceSync" ascii wide nocase

        $py_sock = "socket" ascii
        $py_subp = "subprocess" ascii
        $py_exec = "exec(" ascii
        $av_1 = "CrowdStrike" ascii nocase
        $av_2 = "SentinelOne" ascii nocase
        $av_3 = "AhnLab" ascii nocase
        $av_4 = "Kaspersky" ascii nocase
        $av_5 = "Bitdefender" ascii nocase

    condition:
        filesize < 5MB and
        (
            ($c2_ip and $c2_port) or
            ($script_id and ($c2_ip or $task_name or $drop_dir)) or
            (all of ($py_*) and 4 of ($av_*))
        )
}
```

### 3.2 Microsoft Defender XDR (KQL) — พร้อมสร้าง Custom Detection (NRT)
```kusto
// 1. Process Staging & Execution (คง Timestamp, DeviceId, ReportId ไว้สำหรับ Custom Detection)
DeviceProcessEvents
| where (FileName =~ "pythonw.exe" and ProcessCommandLine has_any ("py_client_dsv2.py", @"\DeviceSync\b2\py39\"))
   or (FileName =~ "7zr.exe" and ProcessCommandLine has_any ("dsv2_py39_agent.7z", @"\DeviceSync\b2"))
   or (FileName =~ "schtasks.exe" and ProcessCommandLine has "MicrosoftEdge_dcntel")

// 2. C2 Network Connection (รวมกรณีผู้โจมตีเปลี่ยน IP ของ C2)
DeviceNetworkEvents
| where (RemoteIP == "8.210.69.51" and RemotePort == 9876)
   or (InitiatingProcessFileName =~ "pythonw.exe"
       and InitiatingProcessFolderPath startswith @"C:\ProgramData\"
       and InitiatingProcessFolderPath has @"\DeviceSync\")
```

### 3.3 Splunk SPL (Sysmon EventCode 1, 3, 22 & Security 4698)
```spl
(index=windows OR index=sysmon) EventCode=1
(
  (Image="*\\pythonw.exe" AND (CommandLine="*py_client_dsv2.py*" OR CommandLine="*\\DeviceSync\\b2\\py39\\*"))
  OR (Image="*\\7zr.exe" AND (CommandLine="*dsv2_py39_agent.7z*" OR CommandLine="*\\DeviceSync\\b2*"))
  OR (Image="*\\schtasks.exe" AND CommandLine="*MicrosoftEdge_dcntel*")
)
| table _time host user ParentImage Image CommandLine
```
