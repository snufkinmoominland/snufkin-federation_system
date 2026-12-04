---
title: "สกัดภัย Claude Code API C2: เทคนิค AI-Native Living off Trusted Sites, KQL/Sigma & Sentinel Containment"
type: ThreatIntel
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - ai-security
  - claude-code
  - c2
  - lots
  - api-abuse
  - kql
  - sigma
  - sentinel-soar
updated: 2026-12-04
---

# 🤖 สกัดภัย Claude Code API C2: เทคนิค AI-Native Living off Trusted Sites, KQL/Sigma & Sentinel Containment

---

## 1. แนวคิดการโจมตี: AI-Native Living off Trusted Sites (LoTS)

งานวิจัยจาก **Darktrace Signal Labs** แสดงให้เห็นว่าโครงสร้างพื้นฐานของ AI ที่องค์กรมัก Whitelist ไว้ เช่น **`api.anthropic.com`** สามารถถูกนำมาดัดแปลงเป็นช่องทางสั่งการระยะไกลแบบสองทาง (**Bidirectional C2 Channel**) ได้หากผู้โจมตีผ่าน Initial Access และขโมย Claude API Key (`sk-ant-...`) ได้สำเร็จ:
- **กลไกซ่อนตัว:** ใช้ **Memory Store** บนแพลตฟอร์มเป็นตัวกลางส่งคำสั่งผ่าน Input File รับผลลัพธ์ผ่าน Output File และส่งสัญญาณชีพ (Heartbeat) เป็นระยะผ่าน HTTPS ปกติ
- **ทำไมระบบป้องกันเดิมถึงเอาไม่อยู่:** การบล็อกด้วย Domain/IP Reputation ใช้ไม่ได้ผลเพราะทราฟฟิกวิ่งเข้า `api.anthropic.com` ของจริง จึงต้องตรวจจับด้วย **Process-to-Network Correlation** และ **Behavioral Beaconing Analytics** แทน

| MITRE ATT&CK Tactic | Technique | พฤติกรรมที่เกี่ยวข้อง |
| :--- | :---: | :--- |
| **Credential Access** | `T1552.001` | ขโมย Claude API Key (`sk-ant-api03-...`) ที่เก็บแบบ Plain Text ใน `.env` หรือเครื่องนักพัฒนา |
| **Command & Control** | `T1102.002` | ใช้ Memory Store เป็นตัวกลางรับ-ส่งคำสั่งและผลลัพธ์แบบสองทาง |
| **Command & Control** | `T1071.001` | อำพราง C2 Traffic และ Heartbeat ไปกับ HTTPS ปกติสู่ `api.anthropic.com` |
| **Execution** | `T1059` | สั่งให้สคริปต์หรือ AI Agent รันคำสั่งและอ่านไฟล์บนเครื่องเหยื่อ |

---

## 2. ชุดกฎตรวจจับและสคริปต์ตรวจสอบความเสี่ยง (KQL, Sigma & PowerShell)

### 2.1 KQL ล่าโปรเซสผิดปกติหรือการส่งสัญญาณนอกเวลาทำการไปยัง `api.anthropic.com`
```kusto
let TargetDomain = "api.anthropic.com";
let AllowedProcesses = dynamic(["code.exe", "cursor.exe", "node.exe", "claude.exe", "chrome.exe", "msedge.exe"]);
DeviceNetworkEvents
| where Timestamp > ago(7d)
| where RemoteUrl has TargetDomain
| extend HourOfDay = hourofday(Timestamp + 7h) // เวลาไทย UTC+7
| extend IsOffHours = (HourOfDay < 7 or HourOfDay > 20)
| extend IsSuspiciousProcess = not(tolower(InitiatingProcessFileName) in (AllowedProcesses))
| summarize
    RequestCount = count(),
    OffHoursCount = countif(IsOffHours),
    FirstSeen = min(Timestamp),
    LastSeen = max(Timestamp),
    UniqueCommands = make_set(InitiatingProcessCommandLine, 5)
    by DeviceId, DeviceName, InitiatingProcessAccountName, InitiatingProcessFileName, IsSuspiciousProcess
| where IsSuspiciousProcess == true or OffHoursCount > 20 or RequestCount > 100
| sort by RequestCount desc
```

### 2.2 Sigma Rule ดักจับ LOLBins / Script Engine ที่คุยกับ Claude API โดยตรง
```yaml
title: Potential C2 Communication via Anthropic Claude API from Suspicious Process
id: 9b4e2f1a-7c3d-4e8a-9f12-3a5b6c7d8e9f
status: experimental
logsource:
    category: network_connection
    product: windows
detection:
    selection_dst:
        DestinationHostname|endswith: 'api.anthropic.com'
    selection_proc:
        Image|endswith:
            - '\powershell.exe'
            - '\pwsh.exe'
            - '\cmd.exe'
            - '\wscript.exe'
            - '\cscript.exe'
            - '\mshta.exe'
            - '\rundll32.exe'
            - '\certutil.exe'
    condition: selection_dst and selection_proc
level: medium
tags:
    - attack.command_and_control
    - attack.t1102.002
    - attack.t1071.001
```

### 2.3 สคริปต์ PowerShell กวาดหา Plain-Text Anthropic API Keys บนเครื่องผู้ใช้งาน
```powershell
$KeyPattern = "sk-ant-api03-[A-Za-z0-9\-_]{80,}"
$SearchPaths = @("$env:USERPROFILE\Documents", "$env:USERPROFILE\Desktop", "$env:USERPROFILE\.claude")

Get-ChildItem Env: | Where-Object { $_.Value -match $KeyPattern } | ForEach-Object {
    Write-Warning "Found Anthropic API Key in Environment Variable: $($_.Name)"
}

foreach ($Path in $SearchPaths) {
    if (Test-Path $Path) {
        Get-ChildItem -Path $Path -Include *.env, *.json, *.txt, *.ps1, *.py, *.yaml, *.yml -Recurse -ErrorAction SilentlyContinue |
            Select-String -Pattern $KeyPattern | ForEach-Object {
                Write-Warning "Exposed Key Found -> File: $($_.Path) | Line: $($_.LineNumber)"
            }
    }
}
```

---

## 3. แนวทางป้องกันเชิงสถาปัตยกรรมและ Sentinel SOAR Playbook
1. **Enterprise AI Gateway:** บังคับให้ทราฟฟิกขาออกสู่ AI API ผ่าน AI Gateway เพื่อตรวจจับพฤติกรรม Polling ผิดปกติและคุม Rate Limit
2. **Container / MicroVM Sandbox:** รัน AI Coding Agent ภายใน DevContainer หรือ Sandbox ที่จำกัดสิทธิ์เข้าถึงเฉพาะโฟลเดอร์โปรเจกต์ ห้ามแตะ Credential Store ของเครื่องหลัก
3. **Sentinel SOAR + Mandatory Key Revocation:**
   - หากไม่ใช่ `Critical-Server` และพบ `Suspicious Process = True` ให้สั่ง **MDE Full Isolation** (ห้ามใช้ Selective เพราะเบราว์เซอร์อาจยังออกเน็ตได้) + `Collect investigation package`
   - **ต้องแจ้งเตือนให้ Revoke API Key ใน Anthropic Console คู่กันเสมอ** เพราะการตัดเน็ตเครื่องเดียวหยุดผู้โจมตีที่ขโมยคีย์ `sk-ant-...` ไปรันจากเครื่องอื่นไม่ได้!
