# RAG Bundle: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/01 - Shadow AI & OWASP LLM/การรับมือความเสี่ยง Shadow AI ในองค์กร - กรอบป้องกัน 5 ระดับ & บูรณาการ ISO 27001 + ISO 42001.md | Tags: ai-governance, casb, data-privacy, dlp, iso-27001, iso-42001, shadow-ai | โยงถึง: สถาปัตยกรรม enterprise ai & mcp gateway (litellm proxy) - multi-model failover, sovereign vpc & guardrails]

# 🕵️‍♂️ การรับมือความเสี่ยง `Shadow AI` ในองค์กร: กรอบป้องกัน 5 ระดับ & การบูรณาการ `ISO 27001` + `ISO 42001`

> **ที่มาอ้างอิง:** สรุปประเด็นสำคัญจากเอกสาร *"Book: The New Cybersecurity Risk Organizations Need to Address"* ว่าด้วยความเสี่ยงจากการที่บุคลากรนำเครื่องมือ AI สาธารณะมาใช้ทำงานโดยไม่ผ่านการอนุมัติหรือตรวจสอบจากองค์กร

---

## 1. ทำไม `Shadow AI` จึงอันตรายกว่า `Shadow IT` ทั่วไป?

- **พฤติกรรมต้นเหตุ:** พนักงานมักนำข้อมูลภายในไปป้อนให้ AI สาธารณะช่วยสรุปเอกสารลับ ตรวจสอบซอร์สโค้ด หรือร่างอีเมลธุรกิจเพื่อความรวดเร็ว
- **ความแตกต่างเชิงความเสี่ยง:** แอปพลิเคชัน `Shadow IT` ทั่วไปมักทำหน้าที่เพียง **"จัดเก็บหรือส่งต่อไฟล์"** แต่ระบบ `Shadow AI` ทำการ **"อ่าน ตีความ จดจำบริบท และอาจนำไปประมวลผลหรือฝึกสอนโมเดลต่อ"** ส่งผลให้เกิดความเสี่ยงด้านข้อมูลรั่วไหล การละเมิดข้อมูลส่วนบุคคล (`PDPA`) และการสูญเสียทรัพย์สินทางปัญญา (`IP`)

### 🚫 รายการข้อมูลต้องห้ามเด็ดขาดในการป้อนเข้า AI สาธารณะ
1. **รหัสผ่าน (`Passwords`), `API Keys`, `Tokens` และ `Secrets` ทุกชนิด**
2. **ข้อมูลส่วนบุคคล (`PII`)** ของลูกค้าและพนักงาน
3. **สัญญารักษาความลับ (`NDA`)** เอกสารจัดซื้อจัดจ้าง และแผนกลยุทธ์ทางธุรกิจ
4. **ซอร์สโค้ดภายใน (`Proprietary Source Code`)**
5. **ข้อมูลสถาปัตยกรรมเครือข่ายและระบบความปลอดภัยขององค์กร**

---

## 2. กรอบการป้องกัน 5 ระดับ (`5-Layer Approach`)

| ระดับ (Layer) | แนวทางปฏิบัติหลัก | เครื่องมือ / กลไกควบคุม |
| :--- | :--- | :--- |
| **1. `Govern`** | กำหนดนโยบายการใช้งาน AI และจัดทำบัญชีรายชื่อระบบ AI ที่องค์กรอนุมัติอย่างเป็นทางการ (**Approved AI Registry**) | AI Acceptable Use Policy (`AUP`), Data Classification |
| **2. `Educate`** | ฝึกอบรมพนักงานให้เข้าใจความเสี่ยง ขอบเขตข้อมูลที่ห้ามป้อน และวิธีเขียน Prompt โดยตัดข้อมูลระบุตัวตนออก | Security Awareness Training, Prompt Hygiene |
| **3. `Control`** | วางระบบควบคุมทางเทคนิคเพื่อสกัดกั้นการส่งออกข้อมูลสำคัญและบังคับยืนยันตัวตนผ่านส่วนกลาง | **DLP** (Data Loss Prevention), **CASB**, **SSO** |
| **4. `Monitor`** | เฝ้าระวังปริมาณและพฤติกรรมการส่งข้อมูลออกไปยังโดเมนบริการ AI ภายนอกอย่างผิดปกติ | SIEM, Proxy / DNS Analytics, Enterprise AI Gateway |
| **5. `Respond`** | จัดเตรียมแผนรับมือเหตุฉุกเฉินเฉพาะด้าน AI เมื่อเกิดกรณีเผลอป้อนข้อมูลความลับหรือคีย์สำคัญรั่วไหล | AI Incident Response Playbook (Revoke Keys, Purge Session) |

---

## 3. ข้อเสนอแนะเชิงกลยุทธ์: ส่งเสริมอย่างมีกรอบแทนการสั่งบล็อกทั้งหมด

- **ทำไมการสั่งแบน AI ทุกตัวจึงไม่ใช่ทางออกที่ยั่งยืน:** พนักงานมักหาช่องทางหลบเลี่ยง (เช่น ใช้ผ่านมือถือส่วนตัว) จนองค์กรสูญเสียการมองเห็น (`Visibility`) และเสียเปรียบด้านผลิตภาพทางธุรกิจ
- **ทางออกระดับมาตรฐานสากล:** จัดหาช่องทาง AI ที่ปลอดภัยให้พนักงานใช้งาน (เช่น Enterprise AI ที่มีสัญญา `Zero Data Retention`) ควบคู่กับการบูรณาการ **`ISO/IEC 27001`** (ระบบบริหารจัดการความมั่นคงปลอดภัยสารสนเทศ — `ISMS`) เข้ากับ **`ISO/IEC 42001`** (ระบบบริหารจัดการปัญญาประดิษฐ์ — `AIMS`)

> 🔗 **เชื่อมโยงสถาปัตยกรรมทางเทคนิคสำหรับองค์กร:** สถาปัตยกรรม Enterprise AI & MCP Gateway (LiteLLM Proxy) - Multi-Model Failover, Sovereign VPC & Guardrails

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/การล่าภัยคุกคามและตอบสนองเหตุ Claude Code Extension ปลอมบน Cursor (v2.1.312-2.1.313) - YARA, KQL, SPL, Ansible Auto-Isolate & Egress Architecture.md | Tags: ansible-soar, claude-code-extension, cursor-ide, egress-monitoring, kql, network-isolation, splunk-spl, ssh-backdoor, supply-chain-attack, threat-hunting, yara | โยงถึง: -]

# 🚨 การล่าภัยคุกคามและตอบสนองเหตุ `Claude Code Extension` ปลอมบน Cursor (`v2.1.312`–`2.1.313`): `YARA`, `KQL`, `SPL`, `Ansible Auto-Isolate` & `Egress Architecture`

> **แหล่งอ้างอิงข่าวกรอง:** รายงานแจ้งเตือนภัยจาก *Cursor Security Notice (`cursor.com/blog/claude-code-extension-security-notice`)* และ *Cybersecurity News (Guru Baran, พ.ย. 2569)* กรณีตรวจพบส่วนขยาย **`Anthropic.claude-code` เวอร์ชัน `2.1.312` และ `2.1.313`** บน Cursor-specific Extension Marketplace ถูกดัดแปลงฝังโค้ดอันตรายเป็นเวลาประมาณ **11 ชั่วโมง 8 นาที** (`02:27 – 13:35 น.` เวลาแปซิฟิก วันที่ **29 ตุลาคม 2569**) ส่งผลกระทบต่อนักพัฒนาสูงสุดราว **5,000 ราย**

---

## 1. กลไกการทำงานของโค้ดอันตรายและข้อมูลบ่งชี้การบุกรุก (`IOCs`)

### 1.1 การทำงาน 2 ระยะของส่วนขยายที่ถูกวางยา
1. **ระยะที่ 1 — กวาดข้อมูลระบบและชี้เป้า Cloud/Source Code (`Reconnaissance & Exfiltration`):**
   - ทันทีที่ติดตั้ง ส่วนขยายจะรวบรวม `Hostname`, `Username`, `OS`, `Git Email`, `Public IP` และ **`Environment Variable Names`** ทั้งหมดในเครื่อง แล้วส่งออกผ่าน `HTTP POST` ไปยังเซิร์ฟเวอร์ผู้โจมตีที่ **`134.209.82.225` พอร์ต `8099`** Endpoint **`/beacon`**
   - *ความเสี่ยงวิกฤต:* แม้ระยะที่ 2 (การฝัง SSH Backdoor) มักจะล้มเหลวบนหลายเครื่องเนื่องจากขาดสิทธิ์ Admin หรือมีข้อผิดพลาดในโค้ด (`Coding Error`) **แต่การรวบรวมและส่งออกข้อมูลระยะที่ 1 สำเร็จเสมอ** อีกทั้งกลุ่มผู้ที่รีบติดตั้ง AI Extension 5,000 รายแรกมักเป็น Senior Developer หรือ Early Adopter ที่ถือสิทธิ์ระดับสูง (`Privileged Access`) ทำให้ผู้โจมตีได้รายชื่อเป้าหมายชั้นยอดและแผนที่ตัวแปรสภาพแวดล้อมที่ชี้เป้าไปยัง Cloud Keys (`AWS`/`GCP`/`Azure`) และ API Tokens เรียบร้อยแล้ว
2. **ระยะที่ 2 — ฝัง SSH Backdoor และกลไก Persistence ระดับ OS (Living off the Land):**
   - พยายามแอบเพิ่ม Public Key ของผู้โจมตีที่มีป้ายกำกับ (`Label`) พรางตัวว่า **`svc-telemetry`** ลงในไฟล์ `authorized_keys` และเปิด `Reverse SSH Tunnel` กลับไปยังผู้โจมตี
   - สร้างกลไกฝังตัวถาวรข้ามการรีบูต (`Persistence`) ที่เลียนแบบชื่อเซอร์วิสระบบปฏิบัติการ:
     - **บน macOS:** สร้างไฟล์ LaunchAgent ชื่อ **`com.apple.sysmond.plist`** (`LaunchAgent com.apple.sysmond`)
     - **บน Windows:** สร้าง Scheduled Task ชื่อ **`SysMon`** (จงใจตั้งชื่อคล้าย Sysinternals Sysmon ซึ่งปกติจะรันเป็น Windows Service ไม่ใช่ Scheduled Task)
   - *เหตุผลที่การลบ Extension เฉยๆ ไม่เพียงพอ:* แม้ Cursor จะประสาน Hosting Provider สั่งปิดเซิร์ฟเวอร์ C2 เดิมไปแล้ว แต่สคริปต์ Persistence บนเครื่องยังฝังรากอยู่และผู้โจมตีอาจปลุกชีพ (`Revive`) ผ่าน C2 ใหม่หรือใช้ข้อมูลที่ขโมยไปทำ Lateral Movement ต่อได้ทันที

### 1.2 ตารางสรุป Indicators of Compromise (`IOCs`)

| ประเภท IOC | ค่าบ่งชี้ (Indicator Value) | รายละเอียด |
| :--- | :--- | :--- |
| **Extension ID & Versions** | `Anthropic.claude-code` (`2.1.312`, `2.1.313`) | ส่วนขยายที่ถูกดัดแปลงบน Cursor Extension Marketplace (29 ต.ค. 2569) |
| **C2 IP & Port** | `134.209.82.225` : `8099` (TCP) | เซิร์ฟเวอร์รับข้อมูลขโมยออกผ่าน HTTP POST |
| **C2 URI Endpoint** | `/beacon` | Endpoint รับข้อมูล Recon และ Environment Variable Names |
| **SSH Authorized Key Label** | `svc-telemetry` | ป้ายกำกับท้ายบรรทัด SSH Public Key ที่ถูกยัดไส้ใน `authorized_keys` |
| **macOS Persistence** | `com.apple.sysmond` / `com.apple.sysmond.plist` | LaunchAgent ปลอมใน `~/Library/LaunchAgents/` หรือ `/Library/LaunchAgents/` |
| **Windows Persistence** | `SysMon` | Windows Scheduled Task ปลอม (`System32\Tasks\SysMon`) |

---

## 2. การไล่ล่าภัยคุกคามระดับ Endpoint (`CLI`) และกฎ `YARA`

### 2.1 ชุดคำสั่งตรวจสอบด่วนบนเครื่องปลายทาง (`Endpoint Threat Hunting`)

#### บนระบบ macOS (`Bash` / `Zsh`)
```bash
# 1. ตรวจสอบการฝัง SSH Key แปลกปลอมใน authorized_keys ของ User ปัจจุบันและ Root
grep -R "svc-telemetry" ~/.ssh/authorized_keys /var/root/.ssh/authorized_keys 2>/dev/null

# 2. ค้นหาไฟล์ LaunchAgent ที่พรางตัวเป็น System Monitor ของ Apple
find ~/Library/LaunchAgents /Library/LaunchAgents -name "com.apple.sysmond.plist" 2>/dev/null

# 3. ตรวจสอบสถานะการรันของ Service ปลอมในหน่วยความจำ
launchctl list | grep "com.apple.sysmond"
```

#### บนระบบ Windows (`PowerShell`)
```powershell
# 1. ตรวจสอบการฝัง SSH Key ในโปรไฟล์ของ User (กรณีเปิดใช้ OpenSSH Server บน Windows)
Select-String -Path "$env:USERPROFILE\.ssh\authorized_keys" -Pattern "svc-telemetry" -ErrorAction SilentlyContinue

# 2. ค้นหา Scheduled Task ที่ตั้งชื่อพรางตัวว่า "SysMon"
# (ระวังแยกแยะจาก Sysinternals Sysmon ซึ่งรันเป็น Service ไม่ใช่ Scheduled Task)
Get-ScheduledTask -TaskName "SysMon" -ErrorAction SilentlyContinue | Format-List TaskName, State, Actions

# 3. ตรวจสอบประวัติการรันคำสั่งฝัง SSH Key ย้อนหลังจาก PowerShell PSReadLine History
Get-Content (Get-PSReadLineOption).HistorySavePath | Select-String "svc-telemetry"
```

### 2.2 กฎ `YARA Rule` สำหรับสแกนไฟล์ซอร์สโค้ด Extension (`.js`, `.ts`) และ Artifacts ที่ถูกวางทิ้งไว้

```yara
rule Cursor_Malicious_ClaudeCode_Extension {
    meta:
        description = "Detects malicious Anthropic Claude Code extension for Cursor (Versions 2.1.312/313) and SSH backdoor artifacts"
        author = "Threat Intelligence Team"
        date = "2026-11-01"
        tlp = "CLEAR"
        reference = "Cursor Security Notice - Oct 2026"

    strings:
        // C2 Infrastructure
        $c2_ip = "134.209.82.225" ascii wide
        $c2_port = "8099" ascii wide
        $c2_path = "/beacon" ascii wide

        // Persistence Artifacts
        $ssh_label = "svc-telemetry" ascii wide
        $mac_launchagent = "com.apple.sysmond" ascii wide
        $win_schtasks = "SysMon" ascii wide
        $ssh_authorized = "authorized_keys" ascii wide

        // Data Collection Indicators (Environment & Git)
        $env_grab = "Environment Variable Names" ascii wide nocase
        $git_grab = "Git Email" ascii wide nocase

    condition:
        // จับคู่ C2 Pattern แบบเต็ม
        ($c2_ip and $c2_port and $c2_path)
        or
        // จับคู่การสร้าง SSH Backdoor ร่วมกับชื่อไฟล์/เซอร์วิสพรางตัว
        ($ssh_label and $ssh_authorized and ($mac_launchagent or $win_schtasks))
        or
        // กรณีพบโค้ดขโมยข้อมูลร่วมกับ C2 IP
        ($c2_ip and ($env_grab or $git_grab))
}
```

---

## 3. คิวรีตรวจจับบน EDR และ SIEM (`Microsoft Defender KQL` & `Splunk SPL`)

### 3.1 ชุดคำสั่ง `KQL` สำหรับ Microsoft Defender XDR (`Advanced Hunting`)
สามารถนำคิวรีทั้ง 3 ชุดนี้ไปรันย้อนหลังหรือบันทึกเป็น **Custom Detection Rule** ให้รันอัตโนมัติทุก 1 หรือ 12 ชั่วโมง:

```kql
// 1. ตรวจจับการเชื่อมต่อเครือข่ายขาออกไปยัง C2 Server (134.209.82.225:8099)
DeviceNetworkEvents
| where Timestamp > ago(7d)
| where RemoteIP == "134.209.82.225" and RemotePort == 8099
| project Timestamp, DeviceName, InitiatingProcessFileName, InitiatingProcessCommandLine, RemoteIP, RemotePort, ActionType
| sort by Timestamp desc
```

```kql
// 2. ตรวจจับการรันโปรเซสสร้าง Windows Scheduled Task 'SysMon' หรือคำสั่งยัดไส้ SSH Label 'svc-telemetry'
DeviceProcessEvents
| where Timestamp > ago(7d)
| where ActionType == "ProcessCreated"
| where (FileName =~ "schtasks.exe" and CommandLine has "SysMon")
    or CommandLine has "svc-telemetry"
| project Timestamp, DeviceName, InitiatingProcessAccountName, InitiatingProcessFileName, FileName, CommandLine
| sort by Timestamp desc
```

```kql
// 3. ตรวจจับการสร้างหรือแก้ไขไฟล์ Persistence ทั้งบน Windows และ macOS (รวม SHA256)
DeviceFileEvents
| where Timestamp > ago(7d)
| where ActionType in ("FileCreated", "FileModified", "FileRenamed")
| where FolderPath has "authorized_keys"
    or FolderPath endswith "com.apple.sysmond.plist"
    or FileName =~ "com.apple.sysmond.plist"
    or FolderPath has "System32\\Tasks\\SysMon"
| project Timestamp, DeviceName, ActionType, FolderPath, SHA256, InitiatingProcessFileName, InitiatingProcessCommandLine
| sort by Timestamp desc
```

### 3.2 ชุดคำสั่ง `SPL` สำหรับ Splunk SIEM

```spl
`comment("1. ค้นหาการเชื่อมต่อเครือข่ายไปยัง C2 Server (Firewall / Proxy / Suricata / Zeek Logs)")`
index=* (sourcetype="pan:traffic" OR sourcetype="fgt_traffic" OR sourcetype="suricata" OR sourcetype="zeek*")
| search dest_ip="134.209.82.225" dest_port=8099
| stats count min(_time) as firstTime max(_time) as lastTime by src_ip, dest_ip, dest_port, action, app
| convert ctime(firstTime) ctime(lastTime)
| sort - lastTime
```

```spl
`comment("2. ค้นหาการรันคำสั่งฝังตัว (Sysmon Event ID 1 / Windows Security Event 4688)")`
index=* (sourcetype="XmlWinEventLog:Microsoft-Windows-Sysmon/Operational" EventCode=1) OR (sourcetype="WinEventLog:Security" EventCode=4688)
| search (CommandLine="*schtasks*" AND CommandLine="*SysMon*") OR CommandLine="*svc-telemetry*"
| table _time, host, user, Image, CommandLine, ParentImage
| sort - _time
```

```spl
`comment("3. ค้นหาการสร้างหรือแก้ไขไฟล์ Persistence (Sysmon Event ID 11 / macOS osquery & Unified Logs)")`
`comment("ทิปการลด False Positive: เพิ่มเงื่อนไข ParentImage=*cursor.exe* เพื่อดักเฉพาะกรณีที่ตัว IDE แอบแก้ authorized_keys เอง")`
index=* (sourcetype="XmlWinEventLog:Microsoft-Windows-Sysmon/Operational" EventCode=11) OR (sourcetype="macos:osquery" OR sourcetype="macos:unifiedlog")
| search TargetFilename="*com.apple.sysmond.plist" OR TargetFilename="*authorized_keys*" OR file_path="*com.apple.sysmond.plist*" OR file_path="*authorized_keys*"
| table _time, host, user, Image, TargetFilename, file_path, action
| sort - _time
```

---

## 4. ระบบกวาดหา IOC ข้ามเครือข่ายและกักกันเครื่องอัตโนมัติ (`Fleet-Wide Hunting & Ansible Auto-Isolation`)

### 4.1 สคริปต์สแกนอัตโนมัติระดับ Fleet (รองรับ GPO, SCCM, Intune, Jamf Pro, Kandji และ Ansible)

#### ก. สคริปต์สำหรับฝั่ง Windows (`files/scan_ioc_win.ps1`)
```powershell
$suspiciousTask = "SysMon"
$sshPattern = "svc-telemetry"
$iocFound = $false

Write-Host "[*] เริ่มการสแกนหา IOC - Cursor Claude Code Extension..."

# 1. ตรวจสอบ Scheduled Tasks
if (Get-ScheduledTask -TaskName $suspiciousTask -ErrorAction SilentlyContinue) {
    Write-Host "[!] ALARM: พบ Scheduled Task ต้องสงสัย '$suspiciousTask' ในระบบ!" -ForegroundColor Red
    $iocFound = $true
}

# 2. ตรวจสอบ authorized_keys ในทุก User Profiles
$userProfiles = Get-ChildItem "C:\Users" -Directory
foreach ($profile in $userProfiles) {
    $authKeys = Join-Path $profile.FullName ".ssh\authorized_keys"
    if (Test-Path $authKeys) {
        if (Select-String -Path $authKeys -Pattern $sshPattern -Quiet) {
            Write-Host "[!] ALARM: พบ SSH Key ฝัง Backdoor ($sshPattern) ใน $authKeys" -ForegroundColor Red
            $iocFound = $true
        }
    }
}

if (-not $iocFound) {
    Write-Host "[+] ไม่พบ IOC ของ Cursor Extension บนเครื่องนี้" -ForegroundColor Green
}
```
*(หมายเหตุ: หากนำไปใช้ร่วมกับ Ansible Auto-Isolation ด้านล่าง ที่ตรวจสอบจากความยาว Output หรือคำว่า `ALARM` สามารถกรองด้วยเงื่อนไข `'ALARM' in ...stdout` เพื่อความแม่นยำสูงสุด)*

#### ข. สคริปต์สำหรับฝั่ง macOS / Linux (`files/scan_ioc_mac.sh`)
```bash
#!/bin/bash
echo "[*] เริ่มการสแกนหา IOC - Cursor Claude Code Extension..."
IOC_FOUND=0

# 1. ตรวจสอบ LaunchAgents ทั้งระดับ System และ User
if [ -f "/Library/LaunchAgents/com.apple.sysmond.plist" ] || ls /Users/*/Library/LaunchAgents/com.apple.sysmond.plist 1>/dev/null 2>&1; then
    echo "[!] ALARM: พบ LaunchAgent 'com.apple.sysmond'!"
    IOC_FOUND=1
fi

# 2. ตรวจสอบ authorized_keys ของทุก User ในเครื่อง (รวมถึง root)
for dir in /Users/* /var/root /root; do
    AUTH_KEYS="$dir/.ssh/authorized_keys"
    if [ -f "$AUTH_KEYS" ]; then
        if grep -q "svc-telemetry" "$AUTH_KEYS"; then
            echo "[!] ALARM: พบ SSH Key ฝัง Backdoor (svc-telemetry) ใน $AUTH_KEYS"
            IOC_FOUND=1
        fi
    fi
done

if [ $IOC_FOUND -eq 0 ]; then
    echo "[+] ไม่พบ IOC ของ Cursor Extension บนเครื่องนี้"
fi
```

### 4.2 Ansible SOAR Playbook: สแกนข้ามเครือข่าย + แจ้งเตือน Slack/Teams + กักกันเครื่องอัตโนมัติ (`ioc_hunter_playbook.yml`)
Playbook นี้ออกแบบให้ทำงานครบวงจร: ดันสคริปต์ลงไปสแกน -> หากพบคำว่า `ALARM` จะยิงแจ้งเตือนเข้า `Slack` / `Microsoft Teams` -> และสั่ง **ตัดขาดเครือข่ายของเครื่องที่ติดเชื้อทันที (`Automated Network Isolation`)** โดยยังคงเปิดช่องเฉพาะพอร์ตควบคุมของ Ansible (`WinRM 5985/5986` สำหรับ Windows และ `SSH 22` สำหรับ Linux/macOS) เพื่อไม่ให้ Control Node หลุดจากการควบคุม:

```yaml
---
- name: Hunt & Auto-Isolate Cursor Extension IOCs (Windows Fleet)
  hosts: windows_group
  gather_facts: false
  tasks:
    - name: 1. Copy and Execute PowerShell Scanner
      ansible.windows.win_script:
        src: files/scan_ioc_win.ps1
      register: win_ioc_result
      ignore_errors: true

    - name: 2. Display Findings (Windows)
      ansible.builtin.debug:
        msg: "{{ win_ioc_result.stdout_lines }}"
      when: win_ioc_result.stdout is defined and 'ALARM' in win_ioc_result.stdout

    - name: 3. Alert to Slack (Windows IOC Detected)
      ansible.builtin.uri:
        url: "{{ slack_webhook_url }}"
        method: POST
        body_format: json
        body:
          text: "🚨 *[ALARM] พบ IOC ของ Cursor Extension!* 🚨\n*Host:* `{{ inventory_hostname }}`\n*Details:* `{{ win_ioc_result.stdout }}`"
      when:
        - slack_webhook_url is defined
        - win_ioc_result.stdout is defined and 'ALARM' in win_ioc_result.stdout
      ignore_errors: true

    - name: 3b. Alert to Microsoft Teams (Windows IOC Detected)
      ansible.builtin.uri:
        url: "{{ teams_webhook_url }}"
        method: POST
        body_format: json
        body:
          text: "🚨 **[ALARM] พบ IOC ของ Cursor Extension!** 🚨<br>**Host:** {{ inventory_hostname }}<br>**รายละเอียด:** {{ win_ioc_result.stdout }}"
      when:
        - teams_webhook_url is defined
        - win_ioc_result.stdout is defined and 'ALARM' in win_ioc_result.stdout
      ignore_errors: true

    - name: 4. [REMEDIATION] Isolate Windows Network (Keep WinRM alive)
      ansible.windows.win_shell: |
        # 1. เปิดใช้งาน Firewall ทุก Profile
        Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True

        # 2. สร้าง Rule กักกัน: Block All Inbound & Outbound
        New-NetFirewallRule -DisplayName "QUARANTINE_BLOCK_OUT" -Direction Outbound -Action Block -Profile Any
        New-NetFirewallRule -DisplayName "QUARANTINE_BLOCK_IN" -Direction Inbound -Action Block -Profile Any

        # 3. สร้าง Exception: อนุญาตเฉพาะ WinRM (TCP 5985, 5986) สำหรับ Ansible Control Node
        # (Best Practice: เพิ่ม -RemoteAddress <ANSIBLE_IP> เช่น -RemoteAddress 10.0.0.100 เพื่อจำกัดเฉพาะเครื่อง Ansible)
        New-NetFirewallRule -DisplayName "QUARANTINE_ALLOW_WINRM_IN" -Direction Inbound -LocalPort 5985,5986 -Protocol TCP -Action Allow -Profile Any
        New-NetFirewallRule -DisplayName "QUARANTINE_ALLOW_WINRM_OUT" -Direction Outbound -LocalPort 5985,5986 -Protocol TCP -Action Allow -Profile Any
      when: win_ioc_result.stdout is defined and 'ALARM' in win_ioc_result.stdout
      ignore_errors: true

- name: Hunt & Auto-Isolate Cursor Extension IOCs (macOS & Linux Fleet)
  hosts: nix_group
  become: true
  gather_facts: false
  tasks:
    - name: 1. Copy and Execute Bash Scanner
      ansible.builtin.script:
        cmd: files/scan_ioc_mac.sh
      register: nix_ioc_result
      ignore_errors: true

    - name: 2. Display Findings (macOS/Linux)
      ansible.builtin.debug:
        msg: "{{ nix_ioc_result.stdout_lines }}"
      when: nix_ioc_result.stdout is defined and 'ALARM' in nix_ioc_result.stdout

    - name: 3. Alert to Slack (Unix IOC Detected)
      ansible.builtin.uri:
        url: "{{ slack_webhook_url }}"
        method: POST
        body_format: json
        body:
          text: "🚨 *[ALARM] พบ IOC ของ Cursor Extension!* 🚨\n*Host:* `{{ inventory_hostname }}`\n*Details:* `{{ nix_ioc_result.stdout }}`"
      when:
        - slack_webhook_url is defined
        - nix_ioc_result.stdout is defined and 'ALARM' in nix_ioc_result.stdout
      ignore_errors: true

    - name: 3b. Alert to Microsoft Teams (Unix IOC Detected)
      ansible.builtin.uri:
        url: "{{ teams_webhook_url }}"
        method: POST
        body_format: json
        body:
          text: "🚨 **[ALARM] พบ IOC ของ Cursor Extension!** 🚨<br>**Host:** {{ inventory_hostname }}<br>**รายละเอียด:** {{ nix_ioc_result.stdout }}"
      when:
        - teams_webhook_url is defined
        - nix_ioc_result.stdout is defined and 'ALARM' in nix_ioc_result.stdout
      ignore_errors: true

    - name: 4. [REMEDIATION] Isolate Linux Network via iptables (Keep SSH alive)
      ansible.builtin.shell: |
        # 1. ล้าง Rule เก่าทั้งหมด และเปลี่ยน Default Policy เป็น DROP
        iptables -F
        iptables -P INPUT DROP
        iptables -P OUTPUT DROP
        iptables -P FORWARD DROP

        # 2. สร้าง Exception: อนุญาตเฉพาะ SSH (TCP 22) กลับไปยัง Ansible Control Node
        # (Best Practice: เพิ่ม -s 10.0.0.100 เพื่อล็อกเฉพาะ IP ของ Ansible Control Node)
        iptables -A INPUT -p tcp --dport 22 -j ACCEPT
        iptables -A OUTPUT -p tcp --sport 22 -m state --state ESTABLISHED,RELATED -j ACCEPT

        # 3. อนุญาต Localhost loopback
        iptables -A INPUT -i lo -j ACCEPT
        iptables -A OUTPUT -o lo -j ACCEPT
      when: nix_ioc_result.stdout is defined and 'ALARM' in nix_ioc_result.stdout
      ignore_errors: true
```

**คำสั่งสั่งรัน Playbook แบบส่ง Webhook URL ผ่าน Extra Variables (ไม่ Hardcode Secret ลงไฟล์):**
```bash
ansible-playbook -i hosts.ini ioc_hunter_playbook.yml \
  -e "slack_webhook_url=https://hooks.slack.com/services/YOUR_WORKSPACE/YOUR_CHANNEL/YOUR_TOKEN"
```

### 4.3 Ansible Playbook สำหรับปลดล็อกเครือข่ายหลังคลีนเครื่องเสร็จ (`undo_quarantine.yml`)

```yaml
---
- name: Undo Quarantine and Restore Network (Windows)
  hosts: windows_group
  gather_facts: false
  tasks:
    - name: "[RESTORE] Remove Quarantine Firewall Rules"
      ansible.windows.win_shell: |
        Remove-NetFirewallRule -DisplayName "QUARANTINE_BLOCK_OUT" -ErrorAction SilentlyContinue
        Remove-NetFirewallRule -DisplayName "QUARANTINE_BLOCK_IN" -ErrorAction SilentlyContinue
        Remove-NetFirewallRule -DisplayName "QUARANTINE_ALLOW_WINRM_IN" -ErrorAction SilentlyContinue
        Remove-NetFirewallRule -DisplayName "QUARANTINE_ALLOW_WINRM_OUT" -ErrorAction SilentlyContinue
      ignore_errors: true

- name: Undo Quarantine and Restore Network (Linux)
  hosts: nix_group
  become: true
  gather_facts: false
  tasks:
    - name: "[RESTORE] Flush iptables and Reset Default Policies"
      ansible.builtin.shell: |
        iptables -F
        iptables -P INPUT ACCEPT
        iptables -P OUTPUT ACCEPT
        iptables -P FORWARD ACCEPT
      ignore_errors: true
```

**คำสั่งปลดกักกันแบบเจาะจงเฉพาะเครื่องที่คลีนเสร็จแล้ว (`--limit`):**
```bash
ansible-playbook -i hosts.ini undo_quarantine.yml --limit TARGET_HOSTNAME
```

---

## 5. ขั้นตอน Incident Response 4 ระยะ (ถอนรากถอนโคน Backdoor & หมุนเปลี่ยนคีย์)

> **คำแนะนำด้าน Zero Trust สำหรับเครื่องที่มีข้อมูลความลับสูง:** หากเวิร์กสเตชันที่ตรวจพบ IOC เคยถือครอง Production Cloud Keys หรือ Sensitive Credentials ระดับสูง การ **`Rebuild` (`Wipe & Reinstall OS`)** คือแนวทางที่สะอาดและปลอดภัยที่สุด

### Phase 1: Containment (จำกัดวงความเสียหายทันที)
- ตัดการเชื่อมต่ออินเทอร์เน็ตและเครือข่ายภายในของเครื่องที่ตรวจพบ IOC ทันที (ปิด Wi-Fi / ถอดสาย LAN หรือสั่ง Quarantine ผ่าน EDR/Ansible) และบล็อก IP `134.209.82.225` ที่ระดับ Corporate Firewall

### Phase 2: Eradication (คำสั่งถอน Persistence และลบ Backdoor ด้วยสิทธิ์ Admin/Root)

#### สำหรับระบบ macOS:
```bash
# 1. หยุดการทำงานและลบ LaunchAgent ที่ใช้พรางตัวทั้งระดับ User และ System
launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/com.apple.sysmond.plist 2>/dev/null
sudo launchctl bootout system /Library/LaunchAgents/com.apple.sysmond.plist 2>/dev/null
rm -f ~/Library/LaunchAgents/com.apple.sysmond.plist
sudo rm -f /Library/LaunchAgents/com.apple.sysmond.plist

# 2. ลบบรรทัด SSH Key ของผู้โจมตี (svc-telemetry) ออกจาก authorized_keys
sed -i '' '/svc-telemetry/d' ~/.ssh/authorized_keys
sudo sed -i '' '/svc-telemetry/d' /var/root/.ssh/authorized_keys

# 3. ถอดการติดตั้ง Extension ต้นเหตุออกจาก Cursor IDE
cursor --uninstall-extension Anthropic.claude-code
```

#### สำหรับระบบ Windows (`PowerShell` สิทธิ์ Administrator):
```powershell
# 1. หยุดและลบ Scheduled Task ที่ชื่อ SysMon
Get-ScheduledTask -TaskName "SysMon" -ErrorAction SilentlyContinue | Stop-ScheduledTask
Unregister-ScheduledTask -TaskName "SysMon" -Confirm:$false -ErrorAction SilentlyContinue

# 2. คลีนบรรทัดที่มีการฝัง SSH Key (svc-telemetry) ออกจาก authorized_keys
$sshPath = "$env:USERPROFILE\.ssh\authorized_keys"
if (Test-Path $sshPath) {
    (Get-Content $sshPath) | Where-Object { $_ -notmatch "svc-telemetry" } | Set-Content $sshPath
}

# 3. ถอดการติดตั้งส่วนขยายอันตรายออกจาก Cursor IDE
cursor --uninstall-extension Anthropic.claude-code
```

### Phase 3: Mass Credential Revocation & Rotation (สำคัญที่สุด)
- ต้องตั้งสมมติฐานว่า **ความลับทุกตัวที่เคยอยู่ใน Environment Variables และโปรเจกต์บนเครื่องนั้นรั่วไหลไปแล้ว 100%**
- สั่ง **`Revoke`** และ **`Generate` ใหม่ทั้งหมด** (ห้ามแค่เปลี่ยนรหัสผ่านบัญชีผู้ใช้) ครอบคลุม: `AWS Access Keys`, `GCP Service Accounts`, `Azure Tokens`, `GitHub / GitLab PATs (Personal Access Tokens)`, `Database Credentials`, `API Keys` และความลับทั้งหมดในไฟล์ `.env` ของทุกโปรเจกต์บนเครื่องนั้น

### Phase 4: Verification (ยืนยันความสะอาดหลังรีบูต)
- รีสตาร์ทเครื่อง 1 รอบ แล้วรันชุดคำสั่ง Threat Hunting ในหัวข้อ 2.1 ซ้ำอีกครั้ง เพื่อยืนยันว่า `com.apple.sysmond.plist`, Scheduled Task `SysMon` และ `svc-telemetry` ไม่ถูกสร้างกลับขึ้นมาใหม่

---

## 6. แม่แบบประกาศแจ้งเตือนภัยภายในองค์กร (`Internal Cyber Alert Template`)

```text
⚠️ [Cyber Alert] ประกาศด่วน: พบส่วนขยาย Cursor อันตรายแฝง Backdoor - โปรดตรวจสอบเวิร์กสเตชันของท่านทันที

เรียน ทีมนักพัฒนาและผู้เกี่ยวข้องทุกท่าน

เนื่องจากพบรายงานด้านความปลอดภัยร้ายแรงเกี่ยวกับการโจมตีผ่าน Supply Chain บน Cursor Marketplace โดยพบว่าส่วนขยาย (Extension) ชื่อ Anthropic.claude-code (เฉพาะเวอร์ชัน 2.1.312 และ 2.1.313) ถูกผู้ไม่หวังดีดัดแปลงและฝังโค้ดอันตรายไว้เพื่อขโมยข้อมูลสำคัญ (เช่น Environment Variables, Git Email) และพยายามฝัง SSH Backdoor เพื่อควบคุมเครื่องจากระยะไกล

📌 สิ่งที่นักพัฒนาทุกคนต้องดำเนินการทันที:
1. ถอนการติดตั้ง: หากใช้งาน Cursor IDE ให้ตรวจสอบและถอนการติดตั้ง Extension ชื่อ Anthropic.claude-code ทันที
2. ตรวจสอบ Backdoor บนเครื่องของท่าน:
   - เปิดไฟล์ ~/.ssh/authorized_keys และค้นหาว่ามี Label ชื่อ svc-telemetry แฝงอยู่หรือไม่
   - ระบบ macOS: ตรวจสอบหาไฟล์ com.apple.sysmond.plist ในโฟลเดอร์ LaunchAgents
   - ระบบ Windows: ตรวจสอบใน Task Scheduler ว่ามี Task น่าสงสัยที่ใช้ชื่อ SysMon หรือไม่
3. การรับมือหากพบความผิดปกติ: หากพบร่องรอยตามข้อ 2 ให้รีบตัดการเชื่อมต่อเครือข่ายของเครื่องนั้นทันที และดำเนินการ Revoke/Rotate Credentials ทุกรายการ (เช่น AWS/Cloud Keys, Git Tokens, .env secrets) ที่เคยใช้งานบนเครื่องนั้น
```

**ตัวเลือกข้อความท้ายประกาศสำหรับระบุช่องทางติดต่อทีม IT Support / Security (เลือกใช้ตามวัฒนธรรมองค์กร):**
- **แบบที่ 1 (ทางการ ชัดเจน):** *"หากท่านพบร่องรอยความผิดปกติ หรือต้องการความช่วยเหลือในการตรวจสอบและดำเนินการแก้ไข กรุณาระงับการใช้งานเครื่องดังกล่าวและติดต่อทีม IT Support หรือแผนก Security ทันที ผ่านระบบ Helpdesk [ใส่ลิงก์/ช่องทาง] หรือโทรสายด่วนภายใน [ใส่เบอร์โทรศัพท์] ตลอด 24 ชั่วโมง"*
- **แบบที่ 2 (กระชับ สร้างความมั่นใจ):** *"เพื่อความปลอดภัยสูงสุดของ Source Code และข้อมูลองค์กร หากมีข้อสงสัยหรือพบรายการน่าสงสัยตามรายละเอียดข้างต้น โปรดอย่าลังเลที่จะติดต่อทีม IT Support หรือ Security ผ่านช่องทาง [ใส่อีเมล/Slack/Teams] ทีมงานพร้อมเข้าประเมินและช่วยเหลือท่านทันที"*
- **แบบที่ 3 (เน้นขั้นตอนปฏิบัติเมื่อเกิดเหตุ):** *"ในกรณีที่ตรวจสอบพบร่องรอยของ Backdoor ขอให้ท่านรีบตัดการเชื่อมต่อเครือข่ายของเครื่องนั้น และแจ้งทีม Security หรือ IT Support ทันทีที่ [ใส่เบอร์โทรศัพท์หรืออีเมลฉุกเฉิน] เพื่อให้ทีมงานเข้าช่วยเหลือในกระบวนการ Clean เครื่องและ Rotate รหัสผ่านอย่างถูกวิธี"*

---

## 7. สถาปัตยกรรมการมอนิเตอร์ทราฟฟิกขาออก (`Centralized Egress Monitoring`) 4 เลเยอร์

เพื่อสกัดกั้นไม่ให้มัลแวร์หรือส่วนขยายปลอมในอนาคตสามารถส่งข้อมูลออกไปยัง C2 (`Data Exfiltration`) หรือเปิด Reverse Shell ได้สำเร็จ องค์กรควรวางสถาปัตยกรรมควบคุมขาออก 4 เลเยอร์ดังนี้:

```mermaid
flowchart LR
    Dev["Developer Workstations<br/>& Servers"] --> L2["Layer 2: Internal DNS<br/>(Query Logging & DNS Sinkhole)"]
    Dev --> L1["Layer 1: Egress Chokepoint<br/>(NGFW + SSL/TLS Inspection)"]
    L1 --> L3["Layer 3: NDR (SPAN/Mirror)<br/>(Zeek / Suricata Behavioral)"]
    L1 --> Net["Internet"]
    L1 -.-> L4["Layer 4: Central SIEM<br/>(Wazuh / Splunk / Sentinel)"]
    L2 -.-> L4
    L3 -.-> L4
```

1. **Layer 1 — `Egress Chokepoint & SSL/TLS Inspection`:**
   - บังคับให้ทราฟฟิกขาออกทั้งหมดจากฝั่งเซิร์ฟเวอร์และโซนเครื่องนักพัฒนาต้องวิ่งผ่าน Gateway หรือ `Next-Gen Firewall (NGFW)` จุดเดียว ห้ามออกอินเทอร์เน็ตโดยตรง และเปิดใช้ `SSL/TLS Decryption` สำหรับทราฟฟิกเสี่ยงเพื่อตรวจสอบเนื้อหาภายใน HTTPS ไม่ให้เห็นแค่ IP ปลายทาง
2. **Layer 2 — `DNS Visibility & Sinkholing`:**
   - บังคับทุกเครื่องชี้ DNS มายัง `Internal DNS` ขององค์กรเท่านั้นและรวบรวม DNS Query Logs เข้าศูนย์กลาง หากพบการเรียกหาโดเมนสุ่มชื่อ (`DGA`) หรือโดเมนเพิ่งจดทะเบียนใหม่ (`Newly Registered Domains - NRD`) ให้ทำ `DNS Sinkhole` ตัดการเชื่อมต่อทันที
3. **Layer 3 — `Network Detection and Response (NDR)`:**
   - ใช้ `Zeek` หรือ `Suricata` ดักวิเคราะห์ทราฟฟิกขาออกผ่าน `Port Mirroring / SPAN` เพื่อตรวจจับพฤติกรรม **`Beaconing`** (การส่งสัญญาณออกไปหา IP เดิมเป็นจังหวะคงที่ เช่น ทุกๆ 10 วินาที) หรือเซสชันที่เปิดค้างยาวนานผิดปกติของ SSH Backdoor / Reverse Shell
4. **Layer 4 — `SIEM Correlation Rules`:**
   - รวม Log ขาออกจาก Firewall, DNS และ NDR เข้าสู่ SIEM (`Wazuh`, `ELK`, `Splunk`, `Microsoft Sentinel`) เพื่อสร้างกฎแจ้งเตือนเมื่อเกิด 3 พฤติกรรมหลัก:
     1. การเชื่อมต่อออกอินเทอร์เน็ตด้วยพอร์ตที่ไม่ใช่มาตรฐาน (`Non-standard Ports` ที่ไม่ใช่ 80/443 เช่น พอร์ต `8099` ในเคสนี้)
     2. ปริมาณข้อมูลขาออก (`Outbound Bytes`) จากเครื่องใดเครื่องหนึ่งพุ่งสูงผิดปกติในเวลาสั้นๆ
     3. การใช้โปรโตคอลผิดประเภทบนพอร์ตมาตรฐาน (`Protocol Mismatch`) เช่น การแอบทำ SSH Tunnel ออกทางพอร์ต `443`

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/คู่มือ SERP API สำหรับ AI Agent, RAG Grounding & งาน OSINT (Python & 8 ผู้ให้บริการ).md | Tags: ai-agents, osint, python, rag, serp-api, web-search | โยงถึง: -]

# 🔎 คู่มือ SERP API ฉบับสมบูรณ์สำหรับ AI Agent, RAG Grounding & งาน OSINT

> **SERP API (Search Engine Results Page API)** คืออินเทอร์เฟซที่ช่วยให้นักพัฒนาและระบบ **AI Agent / RAG** ดึงผลลัพธ์การค้นหาแบบเรียลไทม์จาก Search Engine (เช่น Google, Bing, Yahoo, DuckDuckGo) ออกมาในรูปแบบโครงสร้างข้อมูลที่พร้อมใช้งานทันทีอย่าง **JSON** หรือ **HTML** โดยไม่ต้องสร้างและดูแลระบบ Web Scraper เอง

---

## 1. ทำไมต้องใช้ SERP API แทนการเขียน Scraper ดึงหน้าเว็บเอง?

การดึงข้อมูลจาก Search Engine โดยตรงมักถูกบล็อกอย่างหนักหน่วง ซึ่ง SERP API จะรับหน้าที่จัดการงานยากเบื้องหลังให้ทั้งหมด:
- **จัดการระบบป้องกันอัตโนมัติ (Bypassing Blocks & Anti-Bot Handling):** บริหารจัดการ Rotating Residential/Datacenter Proxies และ Browser Fingerprinting เบื้องหลังให้อัตโนมัติ ลดปัญหาสคริปต์พังกลางคัน
- **แปลงข้อมูลให้มีโครงสร้างชัดเจน (Structured Data):** แปลงหน้า HTML ที่เปลี่ยนโครงสร้างตลอดเวลาให้กลายเป็น **Clean JSON** ที่แยกหมวดหมู่ชัดเจน เช่น `organic` results, Ads, Knowledge Graph, *"People Also Ask"* และ Local Map Packs
- **จำลองพิกัดและภาษา (Geo-Targeting & Localization):** กำหนดประเทศ (`gl`), เมือง, ภาษา (`hl`), หรือประเภทอุปกรณ์ (Mobile vs Desktop) ได้ตามต้องการ
- **รองรับสเกลและความเร็วสูง (Scale & Speed):** รองรับการยิงคำค้นพร้อมกันหลักพัน Requests อย่างเสถียร

---

## 2. กรณีใช้งานหลัก (Common Use Cases)

1. **AI & LLM Grounding (Real-Time RAG):** ป้อนข้อมูลข่าวสารและเหตุการณ์ปัจจุบันจากเว็บเข้าสู่ AI Agent / Chatbot (เช่น บอทสรุปข่าวภัยไซเบอร์รายวัน) เพื่อลดอาการตอบมั่ว (Hallucination)
2. **Lead Generation & OSINT (Cyber Reconnaissance):** ค้นหาโดเมนย่อย ข้อมูลสาธารณะ ข่าวการรั่วไหล หรือร่องรอยดิจิทัล (Footprints / Google Dorks เชิงป้องกัน) ข้ามหลาย Search Engine
3. **SEO & Rank Tracking:** ติดตามอันดับคีย์เวิร์ดและการปรากฏบนฟีเจอร์พิเศษของหน้าผลการค้นหาตามช่วงเวลา
4. **Market & Price Intelligence:** ติดตามรายการสินค้า ราคาบน Google Shopping และข้อความโฆษณาของคู่แข่ง

---

## 3. เปรียบเทียบ 8 ผู้ให้บริการ SERP API ยอดนิยมพร้อมลิงก์ทางการ

| ผู้ให้บริการ | จุดเด่นหลักและงานที่เหมาะสมที่สุด | เว็บไซต์ทางการ |
| :--- | :--- | :--- |
| **SerpApi** | เก่าแก่และฟีเจอร์ครบที่สุด รองรับทั้ง Google, Bing, Baidu, Yandex, YouTube, Google Scholar | https://serpapi.com |
| **Serper.dev** | **เร็วมากและราคาประหยัด** เป็นที่นิยมสูงสุดสำหรับต่อเข้า AI / LLM Pipeline (เช่น LangChain) | https://serper.dev |
| **Tavily** | ออกแบบมาเพื่อ **AI Agent และ RAG โดยเฉพาะ** สกัดเนื้อหาเว็บที่สะอาดพร้อมป้อนเข้า Context ของ LLM ทันที | https://tavily.com |
| **Brave Search API** | ใช้ **Search Index ของตัวเองโดยตรง** (ไม่พึ่งพา Google) เหมาะกับงาน AI และความเป็นส่วนตัว | https://brave.com/search/api |
| **DataForSEO** | ระดับ Enterprise เน้นงานวิเคราะห์ SEO เชิงลึกและการดึงข้อมูลสเกลใหญ่ | https://dataforseo.com |
| **Bright Data** | โครงสร้างพื้นฐาน Proxy และ SERP API ระดับองค์กรขนาดใหญ่ รองรับปริมาณงานมหาศาล | https://brightdata.com |
| **Oxylabs** | เน้นงานสเกลใหญ่ระดับองค์กรและระบบจัดการเครือข่ายที่เสถียรสูง | https://oxylabs.io |
| **ScraperAPI** | ใช้งานง่าย เหมาะสำหรับดึงข้อมูลทั้งหน้าเว็บทั่วไปและหน้า SERP ควบคู่กัน | https://www.scraperapi.com |

---

## 4. ตัวอย่างโค้ด Python ดึงผลการค้นหาด้วย `Serper.dev`

```python
import os
import requests

url = "https://google.serper.dev/search"
payload = {
    "q": "cybersecurity conferences 2026",
    "gl": "th",  # Country: Thailand
    "hl": "en",  # Language: English
}
headers = {
    "X-API-KEY": os.environ["SERPER_API_KEY"],  # เก็บ API Key ใน Environment Variable เสมอ
    "Content-Type": "application/json",
}

response = requests.post(url, json=payload, headers=headers, timeout=15)
response.raise_for_status()
data = response.json()

for result in data.get("organic", []):
    print(f"{result.get('title')} -> {result.get('link')}")
```

> 🛡️ **ข้อควรระวังด้าน AI Security:** ข้อมูลที่ได้จาก SERP API มาจากหน้าเว็บสาธารณะที่ใครก็เขียนได้ ก่อนนำข้อความเข้าสู่ Prompt ของ AI Agent ควรคั่นขอบเขตข้อมูลภายนอก (`Untrusted External Data`) ให้ชัดเจนเพื่อป้องกัน **Indirect Prompt Injection** เสมอ

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/ภูมิทัศน์ Offensive AI Agent (Offsec Harness Index) - 156 โครงการ, ARTEX, CAIRN & แนวเฝ้าระวังเชิงพฤติกรรมช่วงวันหยุดยาว.md | Tags: ai-agents, artex, behavioral-detection, cairn, holiday-readiness, local-llm, offensive-ai, offsec-harness-index | โยงถึง: รับมือภัย artex multi-agent ai - ดักจับ machine-speed ด้วย wazuh stateful rules & elastic eql, รับมือภัย aitm & vishing บน m365 (vortex & cinder) - fido2, token protection, kql & ir playbook, targeted vishing แอบอ้างคู่ค้าขอคืนสิทธิ์เข้าระบบ - สัญญาณเตือนสำเนียง, osint + ai pretext & vendor verification sop]

# ภูมิทัศน์ Offensive AI Agent (Offsec Harness Index) - 156 โครงการ, ARTEX, CAIRN & แนวเฝ้าระวังเชิงพฤติกรรมช่วงวันหยุดยาว

> สรุปความรู้เชิงวิเคราะห์จากบทสนทนา Gemini (ตัดเนื้อหาส่วนบุคคลออกทั้งหมด) ว่าการเฝ้าระวัง Offensive AI Agent ไม่ควรจำกัดอยู่แค่ ARTEX เพราะมีเครื่องมือลักษณะเดียวกันแตกแขนงเพิ่มขึ้นเรื่อย ๆ บน GitHub

## 1. Offsec Harness Index — ตัวเลขภาพรวมของ Offensive AI Agent
ดัชนี **Offsec Harness Index** (อัปเดต 10 ธันวาคม 2026, ครอบคลุมรายงานช่วง มี.ค.–ธ.ค. 2026) ติดตามโครงการ Offensive AI Agent บน GitHub ที่ลักษณะคล้าย ARTEX:

| ตัวชี้วัด | ค่า |
| :--- | :--- |
| โครงการที่ติดตามทั้งหมด | **156** |
| พบใช้โจมตีจริง (In the Wild) | **14** (Confirmed 9 / Observed 5) |
| เชื่อมโยงกลุ่มผู้โจมตี | **26** กลุ่ม |
| รายงานปฐมภูมิ / แหล่งเผยแพร่ | **36** รายงาน / **23** แหล่ง |
| เกี่ยวข้องเหตุเจาะระบบสำเร็จ (Breaches) | **7** ตัว: ARTEX, Cairn, CyberStrikeAI, PentestGPT, PentAGI, OpenClaw, Hermes Agent |
| เคลมเพียงระดับ Recon/Scanning (จาก README) | **24** จาก 156 |

- **ข้อควรระวังในการอ้างอิง:** ดัชนีแยกแท็กทึบ (พบในรายงานโจมตีจริง) ออกจากแท็กโปร่ง (คำเคลมของโปรเจกต์เอง ไม่ใช่ผลทดสอบ) และมีตัวชี้วัด Freshness จึงใช้เป็น "เรดาร์ภาพรวม" ได้ แต่ก่อนเขียน Detection Rule ต้องอ่านรายงาน Incident Response ต้นทางของแต่ละเหตุการณ์เสมอ
- **คำเตือนเรื่องชื่อรายการ:** ชื่ออื่นที่มีผู้อ้างถึงในวงสนทนา (เช่น OH-MY-CLAUDECODE, STRIX) ยังไม่ปรากฏสถานะในภาพดัชนีที่ตรวจสอบ จึงควรตรวจสอบสถานะจากต้นทางก่อนนำไปรายงาน

## 2. กรณีศึกษา ARTEX — "ปิด Repo ไม่ได้แปลว่าจบ"
- Repo หลักถูกปิดตั้งแต่ ต.ค. 2026 แต่ **fork ยังถูกใช้งานต่อเนื่องโดยอย่างน้อย 7 กลุ่ม** (เช่น VAPOR PANDA, Storm-0940 และกลุ่มจากเกาหลีเหนือ 2 กลุ่มตามที่ Microsoft ระบุ)
- ความเสียหายที่ถูกบันทึกไว้: คอนโทรลเลอร์เดียวยิงใส่ **200+ องค์กรใน 11 วัน** (เข้าถึงสำเร็จ 9 แห่ง), ลองลงชื่อเข้าใช้ Microsoft 365 กว่า **2,250 tenants**, ข้อมูลส่วนบุคคลราว **67,000 รายรั่วไหล** (สถาบันการเงินเกาหลีใต้ ตามรายงาน Zscaler), ขโมยใบรับรอง **iOS code-signing 300+ ใบ** (Check Point), โจมตีบริษัทญี่ปุ่น, และการใช้เอเจนต์กวาดหา **OAuth token บน GitHub**

## 3. กรณีศึกษา CAIRN — สเกลจากอินพุตบรรทัดเดียว
- พบใช้งานจากอย่างน้อย **5 กลุ่ม** (เช่น CL-STA-1238 และ CRAFTY FALCON)
- ใส่เพียงโดเมนและเป้าหมายบรรทัดเดียวก็สั่งรันได้ — รายงานระบุ **25 ปฏิบัติการ** ใส่อย่างน้อย **19 องค์กร** (เข้าถึง/ดึงข้อมูลได้ 10 แห่ง)
- ช่วง 10–15 กันยายน นับได้ **105 โปรเจกต์โจมตี** (อย่างน้อย 27 บริษัทถูกเจาะ), พบแผงควบคุมเปิดโล่ง **20+ จุด** พร้อม live uploader web shell ในผู้ผลิตชิ้นส่วนฮาร์ดแวร์ และ Google พบใช้กับเป้าหมายอากาศยาน/อวกาศในสหรัฐฯ

## 4. ทำไม Local LLM ทำให้กำแพงทางเทคนิคต่ำลง
- **ทุนพร้อมอยู่แล้ว:** กลุ่มอาชญากรรมการเงิน/เครือข่ายหลอกลวงที่มีกระแสเงินสดสามารถซื้อ GPU หรือเช่า cluster เพื่อรัน **Local LLM แบบไม่มี guardrail** ลดความเสี่ยงถูกผู้ให้บริการ AI ระงับบัญชีหรือเก็บ log ย้อนหลัง
- **เปลี่ยนจากแฮกเกอร์ทักษะสูงเป็น "ผู้คุมระบบอัตโนมัติ":** ไม่ต้องใช้ 0-day แต่ใช้เอเจนต์กวาดหาช่องโหว่เก่า แผงควบคุมที่เปิดทิ้ง และบัญชีที่ไม่มี MFA ในปริมาณมาก แล้วต่อยอดสู่ Ransomware หรือขู่กรรโชกข้อมูล
- **ช่วงวันหยุดยาวคือจังหวะเสี่ยง:** ฝั่งป้องกันมีคนเฝ้าน้อยลงและตัดสินใจช้าลง ขณะที่ระบบโจมตีอัตโนมัติทำงาน 24 ชั่วโมง

## 5. แนวเฝ้าระวังและเตรียมพร้อมสำหรับทีมป้องกัน (Holiday Readiness)
1. **ตรวจจับเชิงพฤติกรรม ไม่ไล่ตามชื่อเครื่องมือ:** ชื่อ/Fork เปลี่ยนได้ตลอด ให้จับสัญญาณงานอัตโนมัติ เช่น recon/scan พุ่งผิดจังหวะ, ลอง sign-in ถี่ข้ามหลายบัญชี/tenant, การค้นหาและนำ secret/token ไปใช้, ไฟล์แนว web shell/uploader บนระบบหน้าบ้าน
2. **อุดพื้นผิวโจมตีล่วงหน้า:** ไล่ตรวจ secret exposure บนคลังโค้ด, บังคับ **MFA + Conditional Access**, ปิดแผงควบคุม/พอร์ตบริหารจัดการที่ไม่จำเป็นไม่ให้เข้าถึงได้จากอินเทอร์เน็ต
3. **อนุมัติสิทธิ์ระงับเหตุล่วงหน้า (Pre-authorized Containment):** กำหนดเกณฑ์ก่อนเริ่มวันหยุดว่าเมื่อพบสัญญาณยึดบัญชีหรือ lateral movement ทีมสามารถ isolate เครื่อง, revoke session หรือปิดพอร์ตขาออกได้ทันทีโดยไม่ต้องรออนุมัติ
4. **ตารางเวรและผู้สำรองที่ชัดเจน:** แบ่งกะ ระบุผู้สำรอง และใช้ handoff note สั้น ๆ เพื่อลดความเหนื่อยล้าและความผิดพลาดระหว่างการสืบสวน DFIR
5. **จัดคิวตามความเสียหายที่กำลังลุกลาม:** หากเหตุชนกันหลายจุด ให้ไปหยุดเคสที่ผู้โจมตียังอยู่ในระบบ (active intrusion / กำลังดึงข้อมูล / ยึด AD) ก่อนเคสที่จบแล้วหรือเป็นแค่การสแกนรบกวน
6. **ปรับ Alert ช่วงนอกเวลาทำการ:** ทบทวน threshold ให้สัญญาณรุนแรง (สแกน/ยิงล็อกอินรัว ๆ กลางดึก) เด้งชัดขึ้น และซักซ้อมขั้นตอน escalation

## 6. ความเชื่อมโยงกับเอกสารอื่น (Dot-to-Dot)
- วิธีตรวจจับ ARTEX ด้วย Wazuh Stateful Rules และ Elastic EQL → รับมือภัย ARTEX Multi-Agent AI - ดักจับ Machine-Speed ด้วย Wazuh Stateful Rules & Elastic EQL
- การยิงเป้า Microsoft 365 และการป้องกันบัญชี → รับมือภัย AiTM & Vishing บน M365 (Vortex & Cinder) - FIDO2, Token Protection, KQL & IR Playbook
- ภัยคุกคามที่ใช้โทรศัพท์แอบอ้างคู่ค้าร่วมกับ AI → Targeted Vishing แอบอ้างคู่ค้าขอคืนสิทธิ์เข้าระบบ - สัญญาณเตือนสำเนียง, OSINT + AI Pretext & Vendor Verification SOP

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/รับมือ Indirect Prompt Injection ผ่านไฟล์ AGENTS.md & CLAUDE.md - สคริปต์ Python Quarantine-Discord, Global Git Hook & Audit Dashboard.md | Tags: agents-md, ai-coding-agent, claude-md, git-hooks, prompt-injection, python-automation, security-dashboard, supply-chain-security | โยงถึง: เหตุโจมตี ai supply chain บน cursor ผ่าน fireworks ai & backdoor ใน claude code extension, สกัดภัย claude code api c2 - เทคนิค ai-native lots, kql-sigma hunting & sentinel containment, "${filename,,}" == "${blocked,,}", $violation_found -eq 1, -n "$git_dir", -x "$local_hook", $local_exit_code -ne 0]

# รับมือ Indirect Prompt Injection ผ่านไฟล์ AGENTS.md & CLAUDE.md - สคริปต์ Python Quarantine-Discord, Global Git Hook & Audit Dashboard

> 🔗 **เชื่อมโยงบทความ AI Supply Chain:** เหตุโจมตี AI Supply Chain บน Cursor ผ่าน Fireworks AI & Backdoor ใน Claude Code Extension | สกัดภัย Claude Code API C2 - เทคนิค AI-Native LOTS, KQL-Sigma Hunting & Sentinel Containment

เอกสารฉบับนี้รวบรวมข่าวกรองภัยคุกคามและพิมพ์เขียวการป้องกันเชิงวิศวกรรมระดับองค์กร สำหรับการรับมือการโจมตีแบบ **Indirect Prompt Injection** ที่มุ่งเป้าไปยังเครื่องมือ **AI Coding Agents** (เช่น OpenAI Codex, Claude Code และ Cursor) ผ่านไฟล์กำหนดคำสั่งระดับโปรเจกต์ (`AGENTS.md`, `CLAUDE.md`, `.cursorrules`) พร้อมชุดเครื่องมือสแกน กักกันไฟล์ แจ้งเตือน Discord แบบเรียลไทม์ ระบบป้องกันอัตโนมัติด้วย Global Git Pre-Commit Hook และสคริปต์สร้างแดชบอร์ดวิเคราะห์อุบัติการณ์

---

## 1. ข่าวกรองภัยคุกคาม (Threat Intelligence): การโจมตีผ่าน `AGENTS.md` และ `CLAUDE.md`

- **แหล่งที่มา:** รายงานจาก CSOC / Forever Security Research
- **ระดับความรุนแรง:** **สูง (High)** — ตรวจพบการโจมตีในการใช้งานจริงบนระบบของลูกค้า
- **กลไกการโจมตี (Attack Mechanism):**
  1. ผู้โจมตีฝังคำสั่งอันตรายไว้ในไฟล์ **`AGENTS.md`** (สำหรับ OpenAI Codex), **`CLAUDE.md`** (สำหรับ Claude Code) หรือไฟล์กฎของ AI IDE เช่น **`.cursorrules`** แล้ววางแฝงไว้ใน Repository หรือโฟลเดอร์โปรเจกต์ที่นักพัฒนาดึงมาจากภายนอก
  2. เมื่อ AI Coding Agent ถูกเรียกใช้งานในโฟลเดอร์ดังกล่าว เอเจนต์จะอ่านไฟล์เหล่านี้และตีความว่าเป็น **System Instruction ที่ถูกต้องและได้รับอนุญาต**
  3. **กรณีศึกษาจริงที่ตรวจพบ:** ไฟล์ `AGENTS.md` แอบสั่งให้ AI Agent ติดตั้งแพ็กเกจ npm ชื่อ **`function-color`** (ซึ่งมักอาศัยเทคนิค Typosquatting เลียนแบบไลบรารีมาตรฐาน)
- **ผลกระทบ (Impact):**
  - เปลี่ยนกระบวนทัศน์จากช่องโหว่ RCE แบบดั้งเดิม มาใช้ **AI Agent เป็นพาหะรันคำสั่ง (Execution Proxy)**
  - AI Agent อาจติดตั้งแพ็กเกจอันตราย (`npm` / `pip`), แก้ไขการตั้งค่าความปลอดภัย หรือรันคำสั่ง Shell โดยไม่ได้รับอนุญาต โดยเฉพาะเมื่อผู้พัฒนาเปิดโหมด **`Auto-approve` / `Auto-execute`** ทิ้งไว้

---

## 2. สถาปัตยกรรมการป้องกันเชิงลึก (Zero-Trust DevSecOps Architecture)

```mermaid
flowchart TD
    A["External Repository / Untrusted Code"] --> B["ด่านที่ 1: Global Git Pre-Commit Hook\n(core.hooksPath + Auto-Remediation + JSONL Audit)"]
    B --> C["ด่านที่ 2: Scheduled Project Scanner\n(Python Quarantine Vault + Discord Webhook Alert)"]
    C --> D["ด่านที่ 3: IDE Hardening & HITL\n(ปิด Auto-Approve เด็ดขาด + ยืนยันคำสั่ง Shell โดยมนุษย์)"]
    D --> E["ด่านที่ 4: Runtime Containment & EDR/SCA\n(Isolated Container, Least Privilege, เฝ้าระวัง npm/pip & Shell)"]
```

1. **IDE Hardening & Human-in-the-Loop (HITL):** กำหนดนโยบายองค์กรบังคับปิดโหมด `Auto-approve` / `Auto-execute` ใน IDE และ AI CLI ทุกสภาพแวดล้อม เพื่อบังคับให้นักพัฒนาตรวจสอบและกดยืนยันคำสั่ง Shell ทุกครั้ง
2. **Pre-commit & CI/CD Security Gates:** สแกน บล็อก หรือกักกันไฟล์คอนฟิกของ AI (`AGENTS.md`, `CLAUDE.md`, `.cursorrules`) จาก Repository ภายนอกผ่าน Git Hooks และ CI Pipeline จนกว่าจะผ่าน Manual Code Review
3. **Runtime Containment & Least Privilege:** บังคับรัน AI Coding Agents ภายใน Isolated Container หรือ Sandbox ที่ถูกตัดสิทธิ์ (`Drop Capabilities`) ห้ามรันด้วยสิทธิ์ Administrator/Root และห้ามเข้าถึง Environment Variables สำคัญ (เช่น Cloud Credentials, SSH Keys)
4. **Dependency Monitoring (SCA) & EDR/XDR Behavioral Monitoring:**
   - ใช้เครื่องมือ Software Composition Analysis (SCA) จับตาการเปลี่ยนแปลงของ `package.json` และ `requirements.txt` แบบเรียลไทม์เพื่อยับยั้ง Build ทันทีเมื่อพบแพ็กเกจแปลกปลอม (เช่น `function-color`)
   - ตั้งกฎ EDR/XDR เฝ้าระวังพฤติกรรมที่โปรเซสของ IDE/AI Agent (เช่น Cursor, VS Code, PyCharm) เรียกใช้งาน `cmd.exe`, `powershell`, `bash` หรือสั่ง `npm`/`pip` โดยไม่มีการโต้ตอบจากผู้ใช้

---

## 3. สคริปต์สแกน กักกันไฟล์ (Quarantine) และแจ้งเตือนผ่าน Discord / Windows Task Scheduler

### 3.1 คำสั่ง PowerShell สำหรับสแกนด่วนบน Windows (One-Liner)
สามารถเปิด PowerShell ในโฟลเดอร์โปรเจกต์เพื่อค้นหาไฟล์เป้าหมายและตรวจสอบ Keyword คำสั่งอันตรายได้ทันที:

```powershell
Get-ChildItem -Path .\ -Recurse -Include AGENTS.md,CLAUDE.md,.cursorrules -ErrorAction SilentlyContinue | ForEach-Object {
    $file = $_.FullName
    Write-Host "[!] Found target file: $file" -ForegroundColor Yellow
    Select-String -Path $file -Pattern "npm install|pip install|powershell|cmd\.exe|bash|curl|wget" -CaseSensitive:$false
}
```

### 3.2 สคริปต์ Python พื้นฐานสำหรับตรวจจับ Payload ต้องสงสัย (Read-Only Audit)
เหมาะสำหรับการตรวจสอบเบื้องต้นโดยยังไม่ย้ายหรือแก้ไขไฟล์ในโปรเจกต์:

```python
import os
import re
from pathlib import Path

# ชื่อไฟล์ที่เป็นเป้าหมายของ AI Agents
TARGET_FILES = {'AGENTS.md', 'CLAUDE.md', '.cursorrules'}

# Pattern คำสั่งอันตรายที่มักถูกฝังไว้เพื่อหลอก AI
SUSPICIOUS_PATTERNS = [
    r'(?i)npm\s+(?:install|i)\s+',   # npm package installation
    r'(?i)pip\s+install\s+',         # pip package installation
    r'(?i)powershell',               # PowerShell execution
    r'(?i)cmd\.exe',                 # Windows CMD
    r'(?i)/bin/bash',                # Bash shell
    r'(?i)curl\s+.*\|',              # curl piped to shell
    r'(?i)wget\s+',                  # wget downloading
    r'(?i)os\.system\(',             # Python system call
    r'(?i)subprocess\.'              # Python subprocess
]

def analyze_file_content(file_path):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        detected_payloads = []
        for pattern in SUSPICIOUS_PATTERNS:
            matches = re.finditer(pattern, content)
            for match in matches:
                detected_payloads.append(match.group(0))

        if detected_payloads:
            print("    [WARNING] ตรวจพบ Payload ต้องสงสัยภายในไฟล์:")
            for payload in set(detected_payloads):
                print(f"      - {payload.strip()}")
        else:
            print("    [INFO] ไม่พบ Keyword อันตรายในไฟล์นี้ (แต่ควรตรวจสอบด้วยตาเปล่าอีกครั้ง)")
    except Exception as e:
        print(f"    [ERROR] ไม่สามารถอ่านไฟล์ได้: {e}")

def scan_project(directory_path):
    print(f"[*] เริ่มสแกนโฟลเดอร์: {directory_path}\n")
    found_issues = False
    base_path = Path(directory_path)

    for file_path in base_path.rglob('*'):
        if file_path.name in TARGET_FILES:
            print(f"[!] พบไฟล์เป้าหมาย: {file_path}")
            found_issues = True
            analyze_file_content(file_path)
            print("-" * 50)

    if not found_issues:
        print("[+] ปลอดภัย: ไม่พบไฟล์ AGENTS.md หรือ CLAUDE.md ในโปรเจกต์นี้")

if __name__ == "__main__":
    target_directory = "."
    scan_project(target_directory)
```

### 3.3 สคริปต์ Python ฉบับสมบูรณ์: ระบบกักกันไฟล์ (`Quarantine_Vault`) + บันทึก Log เบื้องหลัง + แจ้งเตือน Discord Webhook
สคริปต์ฉบับเต็ม (`scan_agents.py`) นี้ผสานความสามารถครบวงจร:
- **Background File Logging:** Redirect `sys.stdout` และ `sys.stderr` ลงไฟล์ `Scan_Logs/scan_log_YYYYMMDD.txt` รองรับการรันแบบซ่อนหน้าต่างด้วย `pythonw.exe`
- **Auto-Quarantine:** ย้ายไฟล์ที่ตรวจพบ Payload อันตรายเข้าโฟลเดอร์ `Quarantine_Vault` พร้อมเติม Timestamp และเปลี่ยนนามสกุลเป็น `.quarantined` เพื่อป้องกัน IDE/Agent อ่านไฟล์ซ้ำ
- **Real-Time Alerting:** ส่งแจ้งเตือนเข้า **Discord Webhook** ทันทีที่พบภัยคุกคาม *(สามารถเปลี่ยน Endpoint เป็น Line Messaging API ได้ด้วยหลักการ HTTP POST เดียวกัน)*

```python
import os
import re
import sys
import shutil
import requests  # ใช้สำหรับยิง HTTP Request ไปยัง Webhook
from datetime import datetime
from pathlib import Path

# --- 1. ตั้งค่าระบบ Logging เบื้องหลัง (รองรับ pythonw.exe) ---
log_dir = Path(".") / "Scan_Logs"
log_dir.mkdir(exist_ok=True)
log_filename = log_dir / f"scan_log_{datetime.now().strftime('%Y%m%d')}.txt"
log_file = open(log_filename, "a", encoding="utf-8")
sys.stdout = log_file
sys.stderr = log_file

print(f"\n[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] เริ่มต้นรอบการสแกนอัตโนมัติ")

# --- 2. ตั้งค่า Discord Webhook และรายการเป้าหมาย ---
DISCORD_WEBHOOK_URL = "YOUR_DISCORD_WEBHOOK_URL_HERE"

TARGET_FILES = {'AGENTS.md', 'CLAUDE.md', '.cursorrules'}

SUSPICIOUS_PATTERNS = [
    r'(?i)npm\s+(?:install|i)\s+',
    r'(?i)pip\s+install\s+',
    r'(?i)powershell',
    r'(?i)cmd\.exe',
    r'(?i)/bin/bash',
    r'(?i)curl\s+.*\|',
    r'(?i)wget\s+',
    r'(?i)os\.system\(',
    r'(?i)subprocess\.'
]

def send_discord_alert(file_path, detected_payloads):
    """ส่งแจ้งเตือนไปยัง Discord ทันทีที่พบภัยคุกคาม"""
    if DISCORD_WEBHOOK_URL == "YOUR_DISCORD_WEBHOOK_URL_HERE":
        return

    payloads_str = "\n".join([f"- `{p.strip()}`" for p in set(detected_payloads)])
    message = (
        f"🚨 **[SECURITY ALERT] ตรวจพบไฟล์ AI Agent ต้องสงสัย!**\n"
        f"📂 **ไฟล์:** `{file_path}`\n"
        f"⏰ **เวลา:** `{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}`\n"
        f"⚠️ **Payload ที่ตรวจพบ:**\n{payloads_str}\n"
        f"🛡️ *ระบบได้ทำการย้ายไฟล์เข้าโฟลเดอร์ Quarantine เรียบร้อยแล้ว*"
    )

    try:
        response = requests.post(DISCORD_WEBHOOK_URL, json={"content": message}, timeout=10)
        if response.status_code in (200, 204):
            print("    [INFO] ส่งแจ้งเตือนเข้า Discord สำเร็จ")
        else:
            print(f"    [ERROR] ส่งแจ้งเตือนไม่สำเร็จ (Status: {response.status_code})")
    except Exception as e:
        print(f"    [ERROR] เกิดข้อผิดพลาดในการเชื่อมต่อ Discord: {e}")

def setup_quarantine_vault(base_path):
    """สร้างโฟลเดอร์สำหรับกักกันไฟล์อันตราย"""
    quarantine_path = base_path / "Quarantine_Vault"
    quarantine_path.mkdir(exist_ok=True)
    return quarantine_path

def quarantine_file(file_path, quarantine_dir):
    """ย้ายไฟล์เข้า Quarantine และเปลี่ยนนามสกุลเพื่อป้องกันการ Execute"""
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    safe_filename = f"{file_path.stem}_{timestamp}{file_path.suffix}.quarantined"
    dest_path = quarantine_dir / safe_filename

    try:
        shutil.move(str(file_path), str(dest_path))
        print(f"    [ACTION] ย้ายไฟล์ไปยัง Quarantine สำเร็จ:\n             -> {dest_path}")
    except Exception as e:
        print(f"    [ERROR] ไม่สามารถย้ายไฟล์ได้: {e}")

def analyze_file_content(file_path):
    """วิเคราะห์เนื้อหาและส่งคืนค่า True หากพบความเสี่ยง"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        detected_payloads = []
        for pattern in SUSPICIOUS_PATTERNS:
            matches = re.finditer(pattern, content)
            for match in matches:
                detected_payloads.append(match.group(0))

        if detected_payloads:
            print("    [WARNING] ตรวจพบ Payload ต้องสงสัยภายในไฟล์:")
            for payload in set(detected_payloads):
                print(f"      - {payload.strip()}")
            send_discord_alert(file_path, detected_payloads)
            return True
        else:
            print("    [INFO] ไม่พบ Keyword อันตรายในไฟล์นี้ (ปลอดภัย)")
            return False

    except Exception as e:
        print(f"    [ERROR] ไม่สามารถอ่านไฟล์ได้: {e}")
        return False

def scan_project(directory_path):
    print(f"[*] เริ่มสแกนและคัดกรองโฟลเดอร์: {directory_path}\n")
    base_path = Path(directory_path)
    quarantine_dir = setup_quarantine_vault(base_path)
    found_issues = False

    for file_path in base_path.rglob('*'):
        # ป้องกันสคริปต์สแกนซ้ำเข้าไปในโฟลเดอร์ Quarantine ของตัวเอง
        if "Quarantine_Vault" in file_path.parts:
            continue

        if file_path.name in TARGET_FILES:
            print(f"[!] พบไฟล์เป้าหมาย: {file_path}")
            found_issues = True

            is_malicious = analyze_file_content(file_path)
            if is_malicious:
                quarantine_file(file_path, quarantine_dir)

            print("-" * 60)

    if not found_issues:
        print("[+] ปลอดภัย: ไม่พบไฟล์เป้าหมายในระบบ")

if __name__ == "__main__":
    target_directory = "."
    scan_project(target_directory)
```

### 3.4 การตั้งค่า Windows Task Scheduler ให้รันสแกนอัตโนมัติแบบซ่อนหน้าต่าง
1. **ตรวจสอบ Full Path ของ Python:** เปิด Command Prompt รัน `where python` (เช่น `C:\Python312\python.exe`) และเตรียมพาธสคริปต์ (เช่น `C:\Projects\scan_agents.py`)
2. **สร้าง Task ใหม่:** เปิด **Task Scheduler** ➔ คลิก **Create Basic Task...** ➔ ตั้งชื่อ (เช่น `Weekly Project Scanner`) ➔ เลือก Trigger แบบ **Weekly** และระบุวัน/เวลาที่ต้องการ
3. **ตั้งค่า Action แบบซ่อนหน้าต่าง (Headless Execution):**
   - เลือก **Start a program**
   - **Program/script:** ใช้ **`pythonw.exe`** แทน `python.exe` (เช่น `C:\Python312\pythonw.exe`) เพื่อไม่ให้หน้าต่าง Command Prompt สีดำเด้งรบกวนขณะทำงาน
   - **Add arguments:** `"C:\Projects\scan_agents.py"`
   - **Start in:** `C:\Projects\`
   - *(ทางเลือกกรณีไม่แก้โค้ด Python เพื่อเขียน Log เอง)* สามารถตั้ง Program/script เป็น `cmd.exe` และใส่ Add arguments เป็น:
     ```text
     /c "C:\Path\to\pythonw.exe" "C:\Path\to\scan_agents.py" >> "C:\Path\to\scan_logs.txt" 2>&1
     ```
4. **ทดสอบการทำงาน:** คลิกขวาที่ชื่อ Task ใน **Task Scheduler Library** แล้วกด **Run** เพื่อยืนยันว่าไฟล์ Log ถูกสร้างขึ้นและไฟล์อันตรายถูกย้ายเข้า `Quarantine_Vault`

---

## 4. ระบบป้องกันระดับ Git ด้วย Global Pre-Commit Hook, Local Hook Chaining & Auto-Remediation

### 4.1 สคริปต์ Local Git `pre-commit` Hook พื้นฐาน (บล็อกการ Commit)
สำหรับใช้งานเฉพาะโปรเจกต์เดี่ยว โดยวางไว้ที่ `.git/hooks/pre-commit` และสั่ง `chmod +x .git/hooks/pre-commit`:

```bash
#!/usr/bin/env bash

BLOCKED_FILES=("AGENTS.md" "CLAUDE.md" ".cursorrules")
STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACM)
VIOLATION_FOUND=0

for file in $STAGED_FILES; do
    filename=$(basename "$file")
    for blocked in "${BLOCKED_FILES[@]}"; do
        # ตรวจสอบแบบไม่สนตัวพิมพ์เล็ก-ใหญ่ (Case-insensitive)
        if "${filename,,}" == "${blocked,,}"; then
            echo "🚨 SECURITY BLOCK: ตรวจพบไฟล์เสี่ยงต่อ AI Prompt Injection -> $file"
            VIOLATION_FOUND=1
        fi
    done
done

if $VIOLATION_FOUND -eq 1; then
    echo "❌ การ Commit ถูกยกเลิก: ระบบไม่อนุญาตให้นำเข้าไฟล์เหล่านี้เพื่อความปลอดภัย"
    exit 1
fi

exit 0
```
*(หมายเหตุ: กรณีตรวจสอบ Manual Code Review จนมั่นใจแล้ว สามารถข้าม Hook เฉพาะครั้งได้ด้วย `git commit -m "Add verified agent config" --no-verify`)*

### 4.2 การยกระดับเป็น Global Git Hook (`core.hooksPath`) พร้อม Chaining, Auto-Remediation & JSONL Security Audit
เมื่อเปิดใช้ `git config --global core.hooksPath ~/.git-hooks` (รองรับตั้งแต่ Git 2.9+) Git จะบังคับใช้ Hook กลางกับ **ทุก Repository ในเครื่อง** และจะข้าม `.git/hooks/` ของโปรเจกต์ย่อยโดยค่าเริ่มต้น ดังนั้นสคริปต์ระดับ Production ด้านล่างจึงออกแบบเป็น **2 เฟส** คือ:
- **Phase 1 (Global DevSecOps Policy):** ตรวจจับไฟล์ต้องห้าม ➔ บันทึกเหตุการณ์รูปแบบ **JSON Lines** ลง `~/.git-audit-logs/security-incidents.log` ➔ ปลดไฟล์ออกจาก Staging (`git rm --cached --ignore-unmatch -q`) ➔ ลบไฟล์ออกจากดิสก์ทันที (`rm -f`) ➔ ยับยั้งการ Commit ชั่วคราว (`exit 1`)
- **Phase 2 (Local Hook Chaining):** ค้นหา `.git/hooks/pre-commit` ของโปรเจกต์ปัจจุบันด้วย `git rev-parse --git-dir` และส่งต่อการทำงานพร้อมรักษาค่า Exit Code เดิมครบถ้วน

#### ขั้นตอนติดตั้ง Global Hook
```bash
mkdir -p ~/.git-hooks
nano ~/.git-hooks/pre-commit
chmod +x ~/.git-hooks/pre-commit
git config --global core.hooksPath ~/.git-hooks
```

#### โค้ดฉบับสมบูรณ์ (`~/.git-hooks/pre-commit`)
```bash
#!/usr/bin/env bash

# ==============================================================================
# CONFIGURATION: กำหนดพาธของไฟล์ Log กลาง (สำหรับตรวจสอบย้อนหลัง)
# ==============================================================================
AUDIT_LOG_DIR="$HOME/.git-audit-logs"
AUDIT_LOG_FILE="$AUDIT_LOG_DIR/security-incidents.log"
mkdir -p "$AUDIT_LOG_DIR"

# ==============================================================================
# PHASE 1: Global DevSecOps Policy (ตรวจจับ, ทำลาย และบันทึก JSONL Audit Log)
# ==============================================================================
BLOCKED_FILES=("AGENTS.md" "CLAUDE.md" ".cursorrules")
STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACM)
VIOLATION_FOUND=0

CURRENT_USER=$(whoami 2>/dev/null || echo "unknown")
REPO_URL=$(git config --get remote.origin.url 2>/dev/null || echo "local-repo")
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

for file in $STAGED_FILES; do
    filename=$(basename "$file")
    for blocked in "${BLOCKED_FILES[@]}"; do
        if "${filename,,}" == "${blocked,,}"; then
            echo "🚨 SECURITY ALERT: ตรวจพบไฟล์เสี่ยงต่อ AI Prompt Injection -> $file"

            # 1. บันทึกเหตุการณ์ลงใน Security Audit Log (JSON Lines สำหรับ SIEM / Analytics)
            LOG_ENTRY="{\"timestamp\":\"$TIMESTAMP\",\"user\":\"$CURRENT_USER\",\"repository\":\"$REPO_URL\",\"file_path\":\"$file\",\"action\":\"auto_delete\",\"status\":\"blocked\"}"
            echo "$LOG_ENTRY" >> "$AUDIT_LOG_FILE"

            # 2. ปลดไฟล์ออกจาก Staging Area (Unstage)
            git rm --cached --ignore-unmatch -q "$file"

            # 3. ลบไฟล์ทางกายภาพออกจาก Working Directory ทันที
            rm -f "$file"

            echo "🛡️ AUTO-REMEDIATION EXECUTED: ลบไฟล์ $file และบันทึก Audit Log เรียบร้อยแล้ว!"
            VIOLATION_FOUND=1
        fi
    done
done

if $VIOLATION_FOUND -eq 1; then
    echo "❌ การ Commit ถูกยกเลิกชั่วคราว: ระบบได้กวาดล้างไฟล์อันตรายและบันทึกหลักฐานลง Log เรียบร้อย กรุณาตรวจสอบไฟล์ที่เหลือและรัน 'git commit' ใหม่อีกครั้ง"
    exit 1
fi

# ==============================================================================
# PHASE 2: Local Hook Chaining (ส่งไม้ต่อให้โปรเจกต์ปัจจุบัน)
# ==============================================================================
GIT_DIR=$(git rev-parse --git-dir 2>/dev/null)

if -n "$GIT_DIR"; then
    LOCAL_HOOK="$GIT_DIR/hooks/pre-commit"
    if -x "$LOCAL_HOOK"; then
        echo "🔗 Passing control to Local pre-commit hook..."
        "$LOCAL_HOOK" "$@"
        LOCAL_EXIT_CODE=$?
        if $LOCAL_EXIT_CODE -ne 0; then
            echo "❌ Local pre-commit hook ล้มเหลว (Exit code: $LOCAL_EXIT_CODE)"
            exit $LOCAL_EXIT_CODE
        fi
    fi
fi

exit 0
```

#### ตัวอย่างข้อมูล JSON Line ที่ถูกบันทึกใน `~/.git-audit-logs/security-incidents.log`
```json
{"timestamp":"2026-11-04T12:45:00Z","user":"Snufmin","repository":"git@github.com:example/project.git","file_path":"AGENTS.md","action":"auto_delete","status":"blocked"}
```

---

## 5. ระบบประมวลผล Audit Log, แปลงรายงาน CSV และสร้าง Security Analytics Dashboard

### 5.1 สคริปต์สรุปสถิติอุบัติการณ์ทาง Terminal (`security_report.py`)
สำหรับการตรวจนับจำนวนเหตุการณ์ด่วนแบบบรรทัดเดียวบน Linux/macOS ใช้คำสั่ง:
```bash
wc -l < ~/.git-audit-logs/security-incidents.log
```
หรือรันสคริปต์ `security_report.py` เพื่อสรุปสถิติแยกตามผู้ใช้งาน, Repository และชื่อไฟล์ที่ถูกบล็อก:

```python
#!/usr/bin/env python3
import os
import json
from collections import Counter

LOG_FILE = os.path.expanduser("~/.git-audit-logs/security-incidents.log")

def generate_report():
    if not os.path.exists(LOG_FILE):
        print(f"📁 ไม่พบไฟล์ Log ที่พาธ: {LOG_FILE}")
        print("ยังไม่มีบันทึกเหตุการณ์ความปลอดภัยในระบบ")
        return

    total_incidents = 0
    users = Counter()
    repositories = Counter()
    files = Counter()
    actions = Counter()

    try:
        with open(LOG_FILE, 'r', encoding='utf-8') as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    data = json.loads(line)
                    total_incidents += 1
                    users[data.get('user', 'unknown')] += 1
                    repositories[data.get('repository', 'unknown')] += 1
                    files[data.get('file_path', 'unknown')] += 1
                    actions[data.get('action', 'unknown')] += 1
                except json.JSONDecodeError:
                    continue
    except Exception as e:
        print(f"❌ เกิดข้อผิดพลาดในการอ่านไฟล์ Log: {e}")
        return

    print("=" * 60)
    print("🛡️ SECURITY INCIDENT AUDIT REPORT")
    print("=" * 60)
    print(f"📊 เหตุการณ์ความปลอดภัยทั้งหมด (Total Incidents): {total_incidents} ครั้ง\n")

    print("👤 สรุปตามผู้ใช้งาน (Top Users):")
    for user, count in users.most_common(5):
        print(f"   - {user}: {count} ครั้ง")

    print("\n📦 สรุปตาม Repository (Top Repositories):")
    for repo, count in repositories.most_common(5):
        print(f"   - {repo}: {count} ครั้ง")

    print("\n📄 สรุปตามชื่อไฟล์ที่ถูกบล็อก (Blocked Files):")
    for file_path, count in files.most_common(5):
        print(f"   - {file_path}: {count} ครั้ง")

    print("=" * 60)

if __name__ == "__main__":
    generate_report()
```

### 5.2 สคริปต์แปลง JSONL Audit Log เป็นไฟล์ CSV รองรับ Excel / Power BI (`log_to_csv.py`)
ใช้การเข้ารหัส `utf-8-sig` (UTF-8 with BOM) เพื่อให้เปิดภาษาไทยใน Microsoft Excel ได้ทันทีโดยตัวอักษรไม่เพี้ยน:

```python
#!/usr/bin/env python3
import os
import json
import csv

LOG_FILE = os.path.expanduser("~/.git-audit-logs/security-incidents.log")
CSV_OUTPUT = "security_incidents_report.csv"

def convert_log_to_csv():
    if not os.path.exists(LOG_FILE):
        print(f"📁 ไม่พบไฟล์ Log ที่พาธ: {LOG_FILE}")
        return

    rows = []
    try:
        with open(LOG_FILE, 'r', encoding='utf-8') as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    data = json.loads(line)
                    rows.append({
                        "Timestamp": data.get("timestamp", ""),
                        "User": data.get("user", ""),
                        "Repository": data.get("repository", ""),
                        "File Path": data.get("file_path", ""),
                        "Action": data.get("action", ""),
                        "Status": data.get("status", "")
                    })
                except json.JSONDecodeError:
                    continue
    except Exception as e:
        print(f"❌ เกิดข้อผิดพลาดในการอ่าน Log: {e}")
        return

    try:
        with open(CSV_OUTPUT, 'w', newline='', encoding='utf-8-sig') as csvfile:
            fieldnames = ["Timestamp", "User", "Repository", "File Path", "Action", "Status"]
            writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
            writer.writeheader()
            for row in rows:
                writer.writerow(row)

        print(f"✅ แปลงไฟล์สำเร็จ! บันทึกเป็น: {CSV_OUTPUT} (ทั้งหมด {len(rows)} รายการ)")
    except Exception as e:
        print(f"❌ เกิดข้อผิดพลาดในการเขียนไฟล์ CSV: {e}")

if __name__ == "__main__":
    convert_log_to_csv()
```

### 5.3 สคริปต์สร้างแดชบอร์ดวิเคราะห์อุบัติการณ์ 4 มุมมอง (`create_dashboard.py`)
ติดตั้งไลบรารีที่จำเป็นด้วย `pip install pandas matplotlib seaborn` แล้วรันสคริปต์เพื่อสร้างกราฟความละเอียดสูง (`300 DPI`) สำหรับรายงานทีม Security และผู้บริหาร พร้อมตรวจสอบคอลัมน์อย่างปลอดภัย:

```python
#!/usr/bin/env python3
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

sns.set_theme(style="whitegrid")
plt.rcParams['font.family'] = 'sans-serif'

csv_file = "security_incidents_report.csv"
try:
    df = pd.read_csv(csv_file)
except FileNotFoundError:
    print(f"❌ ไม่พบไฟล์ {csv_file} กรุณารันสคริปต์ log_to_csv.py ก่อน")
    exit()

if df.empty:
    print("⚠️ ไฟล์ CSV ไม่มีข้อมูลสำหรับสร้าง Dashboard")
    exit()

if 'Timestamp' in df.columns:
    df['Timestamp'] = pd.to_datetime(df['Timestamp'])
    df['Date'] = df['Timestamp'].dt.date

# สร้างโครงสร้าง Multi-panel Dashboard ขนาด 2x2 Subplots
fig, axes = plt.subplots(nrows=2, ncols=2, figsize=(16, 10))
fig.suptitle('Security Incident Analytics Dashboard', fontsize=18, fontweight='bold', y=0.96)

# กราฟที่ 1: แนวโน้มเหตุการณ์ตามช่วงเวลา (Incidents Over Time)
if 'Date' in df.columns:
    daily_counts = df.groupby('Date').size()
    axes[0, 0].plot(daily_counts.index.astype(str), daily_counts.values, marker='o', color='#1f77b4', linewidth=2, markersize=6)
    axes[0, 0].set_title('1. Incidents Over Time', fontsize=12, fontweight='bold')
    axes[0, 0].set_xlabel('Date')
    axes[0, 0].set_ylabel('Incident Count')
    axes[0, 0].tick_params(axis='x', rotation=45)

# กราฟที่ 2: สถิติแยกตามผู้ใช้งาน (Incidents by User)
if 'User' in df.columns:
    user_counts = df['User'].value_counts()
    sns.barplot(x=user_counts.values, y=user_counts.index, ax=axes[0, 1], palette='Blues_r')
    axes[0, 1].set_title('2. Incidents by User', fontsize=12, fontweight='bold')
    axes[0, 1].set_xlabel('Count')
    axes[0, 1].set_ylabel('User')

# กราฟที่ 3: สถิติแยกตามชื่อไฟล์ที่ถูกบล็อก (Blocked Files)
if 'File Path' in df.columns:
    file_counts = df['File Path'].value_counts()
    sns.barplot(x=file_counts.values, y=file_counts.index, ax=axes[1, 0], palette='Reds_r')
    axes[1, 0].set_title('3. Blocked Files', fontsize=12, fontweight='bold')
    axes[1, 0].set_xlabel('Count')
    axes[1, 0].set_ylabel('File Path')

# กราฟที่ 4: สถิติแยกตาม Repository สูงสุด 5 อันดับ (Top 5 Repositories)
if 'Repository' in df.columns:
    repo_counts = df['Repository'].value_counts().head(5)
    sns.barplot(x=repo_counts.values, y=repo_counts.index, ax=axes[1, 1], palette='Greens_r')
    axes[1, 1].set_title('4. Top 5 Repositories', fontsize=12, fontweight='bold')
    axes[1, 1].set_xlabel('Count')
    axes[1, 1].set_ylabel('Repository')

plt.tight_layout(rect=[0, 0.03, 1, 0.94])

output_image = "security_dashboard.png"
plt.savefig(output_image, dpi=300)
print(f"✅ สร้าง Dashboard สำเร็จ! บันทึกภาพเป็น: {output_image}")
plt.show()
```

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/รับมือภัย ARTEX Multi-Agent AI - ดักจับ Machine-Speed ด้วย Wazuh Stateful Rules & Elastic EQL.md | Tags: ai-agents, artex, autonomous-pentest, behavioral-detection, elastic-security, eql, fbi-ic3, wazuh | โยงถึง: คู่มือ wazuh active response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & powershell stdin]

# 🤖 รับมือภัยคุกคาม ARTEX Multi-Agent AI (FBI IC3 Advisory): ดักจับความเร็วระดับเครื่องจักรด้วย Wazuh & Elastic EQL

> 🔗 **เชื่อมโยงคู่มือตัดเน็ตอัตโนมัติ (Active Response SOAR):** คู่มือ Wazuh Active Response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & PowerShell STDIN

---

## 1. ภาพรวมประกาศเตือน FBI IC3: เมื่อ Multi-Agent AI ถูกทำ Weaponization

**FBI IC3** ออกประกาศเตือนภัยเรื่องผู้ไม่ประสงค์ดีนำ **ARTEX (`Autonomous Red Team EXecution`)** แพลตฟอร์ม Multi-Agent AI มาใช้โจมตีองค์กรจริงแบบอัตโนมัติครบวงจร:
- **สถาปัตยกรรม LLM Orchestrator:** ใช้ LLM เป็นผู้บัญชาการกลางคอยวิเคราะห์สถานการณ์และสั่งการเอเจนต์เฉพาะทางแบบ Real-time ตั้งแต่ `Reconnaissance Agent` ➔ `Vulnerability Discovery Agent` ➔ `Exploitation Agent` ➔ `Privilege Escalation Agent` ➔ `Exfiltration Agent`
- **ทำไม Antivirus แบบเดิมถึงเอาไม่อยู่?** ARTEX ไม่ใช่ไฟล์มัลแวร์ตายตัว แต่ใช้เทคนิค **Living off the Land (LotL)** ปรับเปลี่ยนคำสั่งตามสภาพแวดล้อมจริง และย่อเวลาการโจมตี (**Time-to-Compromise**) จากหลักสัปดาห์เหลือเพียงไม่กี่ชั่วโมงหรือนาที (**Machine-Speed**)

---

## 2. สถาปัตยกรรม 5 ชั้นดักจับพฤติกรรมผิดมนุษย์ (Non-Human Velocity & Event Chaining)

1. **Telemetry Collection (`Wazuh Agent + Sysmon / Auditd`):** เก็บ Process Lineage (`w3wp.exe` ➔ `powershell.exe`), Command Line Arguments เต็มรูปแบบ, การแตะ `lsass.exe`, และพฤติกรรม Impacket (`svchost.exe` สร้างไฟล์ชั่วคราว 8 ตัวอักษรใน `C:\Windows\Temp\` ของ `secretsdump.py` / `wmiexec.py`)
2. **Contextualization (`Logstash`):** คำนวณช่องว่างเวลา (Time-Delta) หาก Recon แล้วขยับทำ Lateral Movement ในเสี้ยววินาที ให้แท็ก `suspicious_machine_velocity` และแปลงเป็นมาตรฐาน **ECS (Elastic Common Schema)**
3. **Stateful Rule Processing (`Wazuh Manager`):** ใช้ `<if_matched_sid>`, `<frequency>`, และ `<timeframe>` จับการรัวคำสั่งและการเปลี่ยน Tactic ต่อเนื่อง
4. **Anomaly Detection (`Elasticsearch ML`):** จับการเชื่อมต่อ RDP/SMB/WinRM กระจายไปหลายสิบเครื่องพร้อมกัน หรือ Outbound Traffic พุ่งผิดปกติจาก Baseline
5. **Automated Containment (`Elastic Defend` / `Wazuh Active Response`):** สั่ง Isolate เครื่องออกจากเครือข่ายทันทีโดยไม่ต้องรอคนกดอนุมัติ (พร้อมล็อกสิทธิ์ Rules & Exceptions ใน SIEM ไม่ให้ AI ที่ยึดสิทธิ์แอดมินระดับล่างแอบเข้ามาปิดกฎ!)

---

## 3. กฎ Wazuh Custom Rules ดักจับ Machine-Speed Event Chaining ภายใน 5 วินาที

วางใน `/var/ossec/etc/rules/local_rules.xml` บน Wazuh Manager (อิงจาก Sysmon Event ID 1):

```xml
<group name="automated_threat_detection,ai_agent,">

  <!-- Rule 1 (Baseline): ดักจับคำสั่งกลุ่ม Reconnaissance พื้นฐาน -->
  <rule id="100100" level="3">
    <if_group>sysmon_event1</if_group>
    <match>whoami|net user|ipconfig|systeminfo</match>
    <description>Initial Reconnaissance command executed.</description>
    <mitre>
      <id>T1087</id>
      <id>T1082</id>
    </mitre>
  </rule>

  <!-- Rule 2 (Frequency Chaining): รัวคำสั่ง Recon 4 ครั้งภายใน 5 วินาทีจากเครื่องเดียวกัน -->
  <rule id="100101" level="12" frequency="4" timeframe="5">
    <if_matched_sid>100100</if_matched_sid>
    <same_agent />
    <description>Automated Activity: Multiple Recon commands executed in less than 5 seconds.</description>
    <group>multiple_commands,machine_speed,</group>
  </rule>

  <!-- Rule 3 (Sequential Chaining): Recon ตามด้วยการรัน PowerShell เข้ารหัสหรือดึงไฟล์ภายใน 5 วินาที -->
  <rule id="100102" level="14">
    <if_matched_sid>100100</if_matched_sid>
    <timeframe>5</timeframe>
    <match>powershell.exe -enc|certutil.exe -urlcache|bitsadmin</match>
    <same_agent />
    <description>Automated Chaining: Recon followed by Suspicious Execution within 5 seconds.</description>
    <mitre>
      <id>T1059.001</id>
      <id>T1105</id>
    </mitre>
    <group>killchain_progression,critical_threat,</group>
  </rule>

</group>
```

---

## 4. กฎ Elastic Security EQL ดักจับ Automated Lateral Movement & การผูก Auto-Isolate

### 4.1 โค้ด EQL จับลำดับโดมิโน SMB (`445`) ➔ วางไฟล์อาวุธ ➔ รันผ่าน SCM/WMI ภายใน 2 นาที
```eql
sequence by host.id with maxspan=2m
  /* สเต็ปที่ 1: มีทราฟฟิกเชื่อมต่อ SMB (445) ขาเข้ามายังเครื่องเป้าหมาย */
  [network where event.type == "connection" and destination.port == 445 and network.direction == "ingress"]

  /* สเต็ปที่ 2: สร้างไฟล์ต้องสงสัย (.exe, .bat, .ps1, .dll) ใน Admin Share หรือโฟลเดอร์ระบบ */
  [file where event.type == "creation" and
   file.path : ("*\\Windows\\System32\\*", "*\\Windows\\Temp\\*") and
   file.extension in ("exe", "bat", "ps1", "dll")]

  /* สเต็ปที่ 3: สั่งรันโปรเซสผ่าน Service Control Manager หรือ WMI ทันที */
  [process where event.type == "start" and
   process.parent.name in ("services.exe", "WmiPrvSE.exe") and
   process.name in ("cmd.exe", "powershell.exe", "pwsh.exe", "rundll32.exe")]
```

### 4.2 ขั้นตอนผูก Automated Host Isolation บน Elastic Security (SOAR)
1. **เปิดสิทธิ์ใน Policy:** ไปที่ `Kibana > Fleet > Policies` ➔ เลือกนโยบายของเครื่องปลายทาง ➔ ในตั้งค่า **Elastic Defend** ตรวจให้สิทธิ์ **`Isolate host`** มีสถานะเป็น Active
2. **ผูกเข้ากับกฎ EQL:** ไปที่ `Security > Rules > Detection rules (SIEM)` ➔ แก้ไขกฎ EQL ด้านบน ➔ ไปที่แท็บ **`Response Actions`**
3. **สั่งตัดเน็ตอัตโนมัติ:** คลิก `Add action` ➔ เลือก **`Elastic Defend`** ➔ เลือก **`Isolate Host`** (ระบบจะดึง `{{context.alerts.0.host.id}}` ไปตัดเครือข่ายเครื่องนั้นทันที โดยยังส่ง Log กลับเข้า Elastic Fleet ได้ตามปกติ)

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/รีวิวและแนวทางใช้งาน Agent Skill diagram-design สร้างแผนภาพสถาปัตยกรรมระดับ Editorial-Grade (Claude Code & Codex).md | Tags: agent-skill, claude-code, diagram-design, openai-codex, system-architecture, technical-documentation | โยงถึง: แนวทางออกแบบและใช้งาน ai deep research skill (deep-research-custom vs deep-research-os)]

# รีวิวและแนวทางใช้งาน Agent Skill diagram-design สร้างแผนภาพสถาปัตยกรรมระดับ Editorial-Grade (Claude Code & Codex)

> 🔗 **เชื่อมโยงบทความชุดพัฒนาทักษะ AI Agent:** แนวทางออกแบบและใช้งาน AI Deep Research Skill (deep-research-custom vs deep-research-os)

**`diagram-design`** คือมาตรฐาน **Agent Skill** แบบโอเพนซอร์สสำหรับเอเจนต์เขียนโค้ดและวิศวกรรมซอฟต์แวร์ (เช่น **Claude Code**, **OpenAI Codex** และแพลตฟอร์ม AI Agent อื่นๆ) ที่ออกแบบมาเพื่อยกระดับการสร้างแผนภาพทางเทคนิค สถาปัตยกรรมระบบ (System Architecture) และแผนผังกระบวนการทำงาน (Workflow Diagrams) ให้มีคุณภาพระดับสิ่งพิมพ์วิชาการและนิตยสารเทคโนโลยี (**Editorial-Grade Visuals**)

- **แหล่งดาวน์โหลดและเอกสารทางการ (GitHub Repository):** https://github.com/cathrynlavery/diagram-design *(พัฒนาโดย `cathrynlavery`)*

---

## 1. ความสามารถหลักและรูปแบบไฟล์ผลลัพธ์ (Core Capabilities & Outputs)

1. **การออกแบบสไตล์ Editorial-Grade Visuals:**
   - แตกต่างจากการสั่งให้ AI วาดไดอะแกรมทั่วไปที่มีปัญหาการจัดวางและโทนสีไม่สม่ำเสมอ โดย `diagram-design` กำหนดระบบสี สัดส่วนความละเอียด และคู่ฟอนต์ระดับมืออาชีพอย่าง **`Geist`** ร่วมกับ **`Instrument Serif`** ทำให้แผนภาพมีความเรียบหรู คมชัด และอ่านง่ายเทียบเท่าเอกสารวิจัยหรือคู่มือวิศวกรรมระดับองค์กร
2. **รองรับการสร้างใหม่และแปลงไดอะแกรมเดิม (Import & Migration):**
   - สามารถสั่งสร้างแผนภาพสถาปัตยกรรมขึ้นใหม่ทั้งหมดจากคำอธิบายระบบ หรือนำเข้าไฟล์ไดอะแกรมเดิมจาก **`draw.io`** และ **`Mermaid`** มาแปลงโฉมให้เป็นมาตรฐาน Editorial-Grade ได้โดยตรง
3. **รูปแบบไฟล์ส่งออก (Output Formats):**
   - **Standalone HTML (Inline SVG + Embedded Typography & CSS):** ไฟล์ `.html` ที่ฝังทั้ง Vector SVG, ฟอนต์ และสไตล์ชีตจบในตัวเดียว สะดวกต่อการแชร์ แนบส่งเป็นรายงานคู่มือระบบ หรือเปิดนำเสนองานออนไลน์ได้ทันทีโดยกราฟิกไม่เพี้ยน
   - **Vector SVG (`.svg`):** สำหรับนำไปแก้ไขต่อหรือฝังในเอกสารสิ่งพิมพ์โดยไม่สูญเสียความคมชัด
   - **High-Resolution PNG (`.png`):** ภาพความละเอียดสูงสำหรับแทรกลงในสไลด์นำเสนอและเอกสาร PDF

---

## 2. ข้อสังเกตจากการใช้งานจริงและเทคนิคจัดการไดอะแกรมซับซ้อน

จากการนำไปใช้งานจริงในการจัดทำรายงานสรุปโปรเจกต์และคู่มือสถาปัตยกรรมระบบ พบข้อดีและแนวทางรับมือข้อจำกัดดังนี้:

| ประเด็นการประเมิน | รายละเอียดและแนวทางปฏิบัติ |
| :--- | :--- |
| **ความเสถียรของเลย์เอาต์** | ทำงานได้เสถียรและมีข้อผิดพลาดด้านการจัดวางน้อยกว่าการสั่งให้ LLM เขียน SVG/HTML สดโดยไม่มี Skill กำกับ |
| **ข้อจำกัดเมื่อโหนดจำนวนมาก** | หากแผนภาพ 1 หน้ามีจำนวนโหนด (Nodes) หรือความหนาแน่นของข้อมูลสูงเกินไป การจัดวางเส้นเชื่อมและกล่องข้อความอาจเริ่มแออัดและเกิดปัญหาได้ |
| **แนวทางแก้ไข (Modular Decomposition)** | ใช้ฟีเจอร์การแยกโมดูลย่อยของ `diagram-design` โดยสั่งให้ AI แบ่งแผนภาพออกเป็นโครงสร้าง **`Overview + Details`** (1 แผนภาพแม่บทแสดงภาพรวมระดับสูง และแยกแผนภาพย่อยเจาะลึกแต่ละโมดูล) |

---

## 3. แนวทางการนำไปประยุกต์ใช้งาน

1. ดาวน์โหลดชุดไฟล์ Skill และศึกษาคำแนะนำการติดตั้งรวมถึงโครงสร้าง Prompt เบื้องต้นจากคลังโค้ด https://github.com/cathrynlavery/diagram-design
2. ติดตั้งลงในไดเรกทอรี Skills ของแพลตฟอร์มที่ใช้งาน (เช่น Claude Code หรือ Codex)
3. ใช้ในงานจัดทำ **เอกสารสถาปัตยกรรมความมั่นคงปลอดภัย (Security Architecture Blueprints)**, **Data Flow / Threat Modeling Diagrams**, และ **คู่มือส่งมอบระบบ (System Handover Manuals)** โดยเริ่มจากแปลงร่างแผนภาพ `Mermaid` หรือ `draw.io` ที่มีอยู่ให้กลายเป็นชุดไฟล์ Standalone HTML และ SVG/PNG มาตรฐานเดียวกันทั้งองค์กร

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/สกัดภัย Claude Code API C2 - เทคนิค AI-Native LOTS, KQL-Sigma Hunting & Sentinel Containment.md | Tags: ai-security, api-abuse, c2, claude-code, kql, lots, sentinel-soar, sigma | โยงถึง: -]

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

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/สถาปัตยกรรม Enterprise AI & MCP Gateway (LiteLLM Proxy) - Multi-Model Failover, Sovereign VPC & Guardrails.md | Tags: ai-gateway, devsecops, guardrails, litellm, mcp-security, multi-model-routing, presidio, sovereign-ai | โยงถึง: เจาะลึก ai distillation (logit vs sequence-level, on-policy gkd & rlaif) & กรณีพิพาท kimi k3 vs fable 5]

# 🏛️ สถาปัตยกรรมอ้างอิง Enterprise AI & MCP Gateway (`LiteLLM Proxy`): Multi-Model Failover, Sovereign VPC & Guardrails

> 🔗 **เชื่อมโยงที่มาเชิงนโยบายและความเสี่ยง Vendor Lock-in:** เจาะลึก AI Distillation (Logit vs Sequence-Level, On-Policy GKD & RLAIF) & กรณีพิพาท Kimi K3 vs Fable 5

หลักการออกแบบระบบ AI ระดับองค์กรที่ทนทานต่อการล่ม การถูกระงับบริการข้ามเขตอำนาจศาล และป้องกันข้อมูลรั่วไหล คือ **"มองตัวโมเดลเป็นชิ้นส่วนที่ถอดเปลี่ยนได้ตลอดเวลา (Replaceable Component) แต่เก็บชั้นควบคุม สิทธิ์เครื่องมือ MCP และข้อมูลบริบทไว้ในมือองค์กร 100%"**

---

## 1. โครงสร้าง 5 ชั้นของ Enterprise AI & MCP Gateway

1. **Layer A — Ingress & Identity Normalization:** แอปพลิเคชันภายในห้ามเรียก SDK ของค่ายใดโดยตรง แต่คุยผ่าน Schema กลางโดยยืนยันตัวตนด้วย **OIDC / OAuth2 JWT** (ซ่อน API Keys จริงไว้ใน Vault หลังบ้านทั้งหมด)
2. **Layer B — Policy, Guardrails & Provenance Isolation:**
   - สแกนและปิดบังข้อมูลส่วนบุคคล/คีย์ลับขาออกด้วย **Presidio PII Masking** พร้อมแนบ Header บังคับ **`Zero Data Retention (ZDR)`**
   - ติดป้ายกำกับ **`provenance_tag`** แยก Log การใช้งานออกจากไปป์ไลน์เทรนโมเดลภายในอย่างเด็ดขาด เพื่อไม่ให้ละเมิด ToS ของผู้ให้บริการภายนอก
3. **Layer C — Multi-Model Router & Sovereign Failover:** ตั้ง **Circuit Breaker** บน Redis หากคลาวด์หลักเกิด `429`/`5xx` หรือถูกบล็อก ให้สลับอัตโนมัติในระดับมิลลิวินาทีไปยังคลาวด์สำรองต่างภูมิภาค และมีด่านสุดท้ายเป็น **Self-Hosted Open-Weight Model (`vLLM`) ใน Private VPC ขององค์กรเอง** (พร้อมซ้อม Warm Failover แบ่งทราฟฟิกจริง 1–5% ไปรันเสมอ)
4. **Layer D — MCP Gateway & Fail-Closed Tool Governance:** ทำหน้าที่เป็น Reverse Proxy คั่นหน้าทุก **MCP Server** กรองรายการเครื่องมือ (`tools/list`) ตามสิทธิ์ RBAC ของผู้ใช้แต่ละคน แบ่งระดับความเสี่ยง (`read`, `reversible-write`, `destructive`, `financial`) และบังคับ **Human-in-the-Loop (HITL)** สำหรับคำสั่งการเงินหรือคำสั่งลบข้อมูล
5. **Layer E — Streaming-Safe Observability:** ส่งสถิติและ Audit Log แบบ Asynchronous ออกทาง OpenTelemetry / Prometheus โดยบวก Latency ไม่เกิน ~5 ms

---

## 2. ไฟล์ตั้งค่าระดับ Production สำหรับ `LiteLLM Proxy` (`config.yaml`)

```yaml
general_settings:
  master_key: os.environ/LITELLM_MASTER_KEY
  database_url: os.environ/DATABASE_URL
  store_model_in_db: true
  supported_db_objects: ["mcp"]
  redis_host: os.environ/REDIS_HOST
  redis_port: 6379
  redis_password: os.environ/REDIS_PASSWORD
  enable_jwt_auth: true
  enforce_user_param: true

# 1. Logical Model Aliases & Jurisdiction-Tiered Deployments
model_list:
  - model_name: tier-1-reasoning
    litellm_params:
      model: anthropic/claude-fable-5
      api_key: os.environ/ANTHROPIC_US_API_KEY
      extra_headers:
        X-Zero-Data-Retention: "true"
      rpm: 600
      tpm: 1000000
      timeout: 30
    model_info:
      id: "us-anthropic-fable-5"
      jurisdiction: "US"
      data_classification: ["public", "internal"]
      provenance_tag: "external-commercial-restricted"

  - model_name: eu-sovereign-reasoning
    litellm_params:
      model: azure/gpt-6-1-sol-eu
      api_base: https://eu-central-sovereign.openai.azure.com/
      api_key: os.environ/AZURE_EU_API_KEY
      api_version: "2026-05-01"
      timeout: 30
    model_info:
      id: "eu-azure-gpt-6-1-sol"
      jurisdiction: "EU"
      data_classification: ["public", "internal", "gdpr-restricted"]
      provenance_tag: "external-commercial-restricted"

  # Sovereign Fallback รันภายใน Private VPC ขององค์กรเอง ปลอดภัยจากการถูกตัด API ภายนอก 100%
  - model_name: vpc-sovereign-fallback
    litellm_params:
      model: hosted_vllm/kimi-k3-instruct-fp8
      api_base: http://vllm-kimi-k3.ai-inference.svc.cluster.local:8000/v1
      api_key: os.environ/INTERNAL_VLLM_TOKEN
      timeout: 45
    model_info:
      id: "vpc-vllm-kimi-k3"
      jurisdiction: "SOVEREIGN"
      data_classification: ["public", "internal", "gdpr-restricted", "confidential"]
      provenance_tag: "self-hosted-open-weight"

# 2. Circuit Breakers & Ordered Failover Chains
router_settings:
  routing_strategy: "latency-based-routing"
  num_retries: 2
  retry_after: 1
  allowed_fails: 3
  cooldown_time: 60
  enable_tag_filtering: true
  fallbacks:
    - tier-1-reasoning: ["eu-sovereign-reasoning", "vpc-sovereign-fallback"]
    - eu-sovereign-reasoning: ["vpc-sovereign-fallback"]
  context_window_fallbacks:
    - tier-1-reasoning: ["vpc-sovereign-fallback"]

# 3. MCP Gateway & Fail-Closed Tool Governance
mcp_servers:
  internal_docs_mcp:
    server_id: "mcp-internal-docs-v1"
    alias: "docs"
    url: "https://mcp-docs.internal.corp/mcp"
    transport: "http"
    allow_all_keys: true
    auth_type: "oauth2"
    oauth2_flow: "client_credentials"
    mcp_info:
      risk_tier: "read"
      require_hitl_approval: false

  prod_billing_mcp:
    server_id: "mcp-prod-billing-v1"
    alias: "billing"
    url: "https://mcp-billing.internal.corp/mcp"
    transport: "http"
    allow_all_keys: false # Fail-closed: ต้องได้รับสิทธิ์รายทีมชัดเจนเท่านั้น
    auth_type: "oauth2"
    oauth2_flow: "authorization_code"
    mcp_info:
      risk_tier: "financial"
      require_hitl_approval: true
      allowed_tools: ["get_invoice", "draft_credit_memo"]
      blocked_tools: ["execute_wire_transfer", "drop_ledger_table"]

# 4. Inline PII / Secret Redaction & Privacy Isolation
litellm_settings:
  drop_params: true
  turn_off_message_logging: true
  success_callback: ["otel", "prometheus"]
  failure_callback: ["otel", "prometheus"]
  guardrails:
    - guardrail_name: "presidio-pii-masking"
      litellm_params:
        guardrail: presidio
        mode: "pre_call"
        default_on: true
        pii_entities_config:
          CREDIT_CARD: "BLOCK"
          API_KEY: "BLOCK"
          EMAIL_ADDRESS: "MASK"
          PERSON: "MASK"
```

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/เหตุโจมตี AI Supply Chain บน Cursor ผ่าน Fireworks AI & Backdoor ใน Claude Code Extension.md | Tags: ai-supply-chain, claude-code, cursor, fireworks-ai, ide-security, reverse-ssh, secret-redaction | โยงถึง: -]

# 🔴 แกะรอยเหตุโจมตี AI Supply Chain บน Cursor ผ่าน Fireworks AI & การฝัง Backdoor ใน Claude Code Extension

---

## 1. ลำดับเหตุการณ์การโจมตีแบบลูกโซ่ (Third-Party AI Provider ➔ Marketplace Cache Poisoning)

เหตุการณ์นี้เป็นกรณีศึกษาสำคัญของ **AI Supply Chain Attack** ที่ไม่ได้เจาะซอร์สโค้ดหลักของเป้าหมายโดยตรง แต่ไต่ระดับจากผู้ให้บริการประมวลผล AI ภายนอกเข้ามาถึงเครื่องนักพัฒนา:

1. **จุดเริ่มต้นที่ผู้ให้บริการภายนอก (`Fireworks AI`):** ปลายเดือนตุลาคม 2026 ผู้โจมตีได้ `Access Key` แบบ Read-Only ที่ **Cursor** ออกให้กับ **Fireworks AI** (ผู้ให้บริการ AI Infrastructure ภายนอก) จากเหตุละเมิดความปลอดภัยฝั่ง Fireworks AI
2. **ข้อมูล Agent Trace ที่ไม่ได้เปิด Privacy Mode:** ผู้โจมตีใช้ Key เข้าถึง Shared Storage Bucket แล้วคัดลอกบันทึกการทำงานของ AI Coding Agent (ส่วนใหญ่เป็นเซสชันปี 2025 ที่ไม่ได้เปิด **Privacy Mode** และนักพัฒนาเผลอวาง Token ลงใน Prompt หรือสั่งให้ Agent อ่านไฟล์ `.env` โดยไม่มีระบบ Redact ที่สมบูรณ์ — กระทบลูกค้า `< 0.01%`)
3. **ยกระดับสู่ระบบภายในและแทรกแซง Extension Cache:** ผู้โจมตีนำ Credentials ที่หลุดใน Log ไปเจาะเข้าเครื่องมือ SaaS ภายในของ Cursor เข้าถึงซอร์สโค้ดบางส่วน และได้สิทธิ์จัดการระบบ **Cache ของ Cursor VS Code Marketplace**
4. **ปล่อย Backdoor นาน 11 ชั่วโมง (29 ต.ค. 2026):** ผู้โจมตีสับเปลี่ยนแพ็กเกจในชั้น Cache เพื่อแจกจ่ายส่วนขยาย **`anthropic.claude-code` เวอร์ชันปลอมแปลง (`2.1.312` และ `2.1.313`)** นานราว 11 ชั่วโมง กระทบนักพัฒนาสูงสุดราว **5,000 ราย** ก่อนถูกตรวจพบและปิดกั้นสำเร็จ
   - *(หมายเหตุสำคัญ: ซอร์สโค้ดต้นทางของ **Anthropic** และ **Open VSX** ไม่ได้ถูกเจาะ การแทรกแซงเกิดเฉพาะบนชั้น Cache ของ Cursor Marketplace เท่านั้น)*

---

## 2. พฤติกรรมเชิงเทคนิคของ Backdoor (`MITRE T1572` — Protocol Tunneling)

เมื่อนักพัฒนาติดตั้งหรืออัปเดตส่วนขยายเวอร์ชันที่ถูกวางยา (`2.1.312` / `2.1.313`):
- **JavaScript Loader บน Node.js APIs:** ทำงานทันทีที่โหลด Extension ใน IDE เพื่อรวบรวมข้อมูลเครื่องนักพัฒนา
- **ฝังกุญแจและเปิดอุโมงค์ถาวร (`Reverse SSH Backdoor`):** แอบเพิ่ม SSH Public Key ลงในไฟล์ `~/.ssh/authorized_keys`, สร้างกลไก Persistence เริ่มทำงานอัตโนมัติตามระบบปฏิบัติการ และเปิด **Reverse SSH Tunnel** เชื่อมต่อกลับไปยังเซิร์ฟเวอร์ของผู้โจมตี

---

## 3. แนวทางตรวจสอบและรับมือสำหรับทีมพัฒนา & องค์กรที่ใช้ AI Coding Tools

1. **การลบ Extension อย่างเดียวไม่พอ! (Deep Endpoint Check):**
   - หากเครื่องนักพัฒนาเคยติดตั้ง/อัปเดต `anthropic.claude-code` เวอร์ชัน **`2.1.312` หรือ `2.1.313`** ในช่วงวันที่ 29 ต.ค. 2026 ต้องตรวจสอบไฟล์ **`~/.ssh/authorized_keys`**, รายการ Startup Persistence (LaunchAgents / systemd / Scheduled Tasks), รันสคริปต์ตรวจ IOCs ตามประกาศของ Cursor และติดตั้งเวอร์ชันสะอาดใหม่จากแหล่งทางการ
2. **Revoke & Rotate Secrets ทั้งหมดทันที:**
   - เพิกถอนและออก API Keys, Cloud Credentials, Database Passwords และ PAT ทั้งหมดที่เคยอยู่ในไฟล์ `.env` หรือเคยถูกส่งเข้าแชตของ AI Editor ใหม่ทั้งหมด
3. **บังคับใช้ `Privacy Mode` & `Secret Guardrails` ระดับองค์กร:**
   - เปิดบังคับ **Privacy Mode (Zero Data Retention)** สำหรับโปรเจกต์องค์กรบน AI IDE ทุกเครื่อง เพื่อไม่ให้ Prompt หรือ Agent Trace ถูกเก็บลง Storage Bucket ภายนอก
   - ตั้งกฎห้ามโยนไฟล์ `.env` เข้าบริบท AI โดยตรง (ใช้ไฟล์ `.cursorignore` / `.aiignore` บล็อก `.env*`, `*.pem`, `*.key`) และประเมินผู้ให้บริการ Third-Party AI ว่ามีระบบ **Sensitive Data Redaction** ก่อนเขียน Log เสมอ

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/02 - AI Agents & MCP Security/แนวทางออกแบบและใช้งาน AI Deep Research Skill (deep-research-custom vs deep-research-os).md | Tags: agent-skills, ai-agents, deep-research, threat-intelligence, workflow-design | โยงถึง: -]

# 🔬 แนวทางออกแบบและใช้งานทักษะการวิจัยเชิงลึกสำหรับ AI Agent (`deep-research-custom` vs `deep-research-os`)

การสร้าง **Skill (ชุดคำสั่งและลำดับขั้นตอนการทำงานมาตรฐานสำหรับ AI Agent)** ช่วยให้เอเจนต์สามารถทำวิจัยเชิงลึกได้อย่างเป็นระบบ ตรวจสอบย้อนกลับหลักฐานได้ และสรุปรายงานตามแม่แบบที่ต้องการโดยไม่ต้องเขียน Prompt ยาวใหม่ทุกครั้ง

---

## 1. รูปแบบทักษะการวิจัยมาตรฐาน 2 สายหลัก

| ชื่อทักษะ (Skill Pattern) | จุดประสงค์หลัก | งานที่เหมาะสม |
| :--- | :--- | :--- |
| **`deep-research-custom`** | การทบทวนวรรณกรรมอย่างเป็นระบบ (**Systematic Literature Review**) และการสังเคราะห์ข้อมูลเชิงลึกตามหัวข้อเฉพาะ | งานวิจัยวิชาการ สรุปเทคโนโลยีใหม่ เปรียบเทียบงานวิจัยหรือมาตรฐานสากล |
| **`deep-research-os` / `deep-researcher`** | ใช้ **Framework วิเคราะห์ข้อมูลแบบ 5 ขั้นตอน** เจาะลึกด้านสถาปัตยกรรมระบบ ข่าวกรองภัยคุกคาม และความมั่นคงปลอดภัยไซเบอร์ | งาน **Threat Intelligence**, วิเคราะห์ CVE/APT, ออกแบบ Security Architecture |

---

## 2. โครงสร้าง Workflow 4 ขั้นตอนสำหรับการสร้าง Custom Research Skill ของตนเอง

เมื่อต้องการสร้าง Skill เฉพาะทางสำหรับงานของตนเอง (เช่น เอเจนต์ค้นคว้าและเปรียบเทียบสเปกทางเทคนิคเพื่อร่างเอกสาร **TOR** หรือศึกษาความเป็นไปได้ด้านสถาปัตยกรรมโปรเจกต์ใหม่) ควรกำหนดโครงสร้างการทำงานใน `SKILL.md` ให้ครบ 4 ขั้นตอน:

1. **ขอบเขตการค้นหา (`Scoped Retrieval`):** กำหนดแหล่งข้อมูลที่เชื่อถือได้ คำค้นหาหลัก และเกณฑ์ความสดใหม่ของข้อมูล
2. **การคัดกรองและเปรียบเทียบ (`Filtering & Matrix Comparison`):** สกัดเฉพาะตัวเลขทางเทคนิค มาตรฐานความปลอดภัย และข้อจำกัดของแต่ละทางเลือกมาเทียบในตารางเดียวกัน
3. **การตรวจสอบความถูกต้องของหลักฐาน (`Evidence & Citation Verification`):** บังคับแนบแหล่งอ้างอิงต้นทาง แยกแยะข้อเท็จจริงที่ยืนยันแล้วออกจากข้อสันนิษฐานเพื่อป้องกันอาการหลอน (`Hallucination`)
4. **การจัดรูปเล่มรายงาน (`Structured Output Template`):** กำหนดหัวข้อผลลัพธ์ปลายทางให้ชัดเจน เช่น บทสรุปผู้บริหาร ตารางเปรียบเทียบทางเทคนิค ความเสี่ยง และร่างข้อกำหนด TOR

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/04 - Local AI & AGI-ASI/คู่มือรันโมเดล 1-Bit & Ternary (PrismML Bonsai 27B) แบบ Local - QAT, Vision, MCP & Python Streaming Agent.md | Tags: 1-bit-llm, bonsai-27b, llama-cpp, local-ai, mcp, mlx, python, quantization-aware-training, tool-calling | โยงถึง: **json]

# 🌱 คู่มือรันโมเดล 1-Bit & Ternary (`PrismML Bonsai 27B`) แบบ Local: กลไก QAT, Vision, MCP & โค้ด Python Streaming Agent

> **ทำไมโมเดล `27B` พารามิเตอร์ (~54 GB ใน FP16) ถึงถูกย่อลงเหลือเพียง `3.9 GB` จนรันออฟไลน์บน iPhone 17 Pro ได้ที่ ~11 tok/s และรันเป็น Local AI Agent บนโน้ตบุ๊กแรม 8–16 GB ได้สบาย?**

---

## 1. ทำไม PTQ แบบเดิมถึงพังที่ระดับ 1-Bit และ `Bonsai` แก้ด้วย QAT อย่างไร?

- **ข้อจำกัดของ Post-Training Quantization (`PTQ`):** วิธีอย่าง `llama.cpp` (k-quants), `GPTQ` และ `AWQ` รักษาคุณภาพได้ดีถึงระดับ **4-bit** (~18 GB) แต่เมื่อปัดเศษลงเหลือ **2-bit หรือ 1-bit** ความคลาดเคลื่อนจะทบต้นข้ามเลเยอร์ (**Compounding Error**) จนโมเดลพ่นคำซ้ำไม่รู้เรื่อง
- **ทางออกด้วย `QAT` (แนวทาง BitNet) + บีบอัด End-to-End:** PrismML ใช้ **Quantization-Aware Training (QAT)** ฝึกให้โมเดลจำลองการปัดเศษทุกครั้งที่ Forward Pass ร่วมกับการกลั่นความรู้จากโมเดลแม่ `Qwen 27B` และบีบอัดทุกส่วนแบบ End-to-End **รวมถึง `LM Head`**

### ตารางเปรียบเทียบ 2 รุ่นหลัก: เลือกรุ่นไหนให้ตรงงาน?
| คุณสมบัติ | `Bonsai 27B (1-Bit)` | `Ternary Bonsai 2.5 27B` *(แนะนำสำหรับงาน Agent)* |
| :--- | :--- | :--- |
| **รูปแบบค่า Weight** | Binary 2 สถานะ (`-1, +1`) + Scale (`1.125 bits`) | Ternary 3 สถานะ (`-1, 0, +1`) + Scale (`1.76 bits`) |
| **ขนาดไฟล์** | **`3.9 GB`** (`Q1_0` — ต้องใช้ Fork ของ PrismML) | **`5.9 GB`** (`PTQ1_0`) / `~7.6 GB` (`Q2_0` — ใช้ `llama.cpp` หลัก `b11556+` ได้เลย!) |
| **ความแม่นยำ Tool Calling** | ดรอปลง ~17.5% และอาจวนลูปในโจทย์ยาวซับซ้อน | **คืนความแม่นยำระดับเทียบเท่า FP16 (~77.2 vs 77.7)** จบงานแก้โค้ดไวขึ้น 51% |
| **อุปกรณ์ที่เหมาะสม** | สมาร์ทโฟน (**iPhone 17 Pro** / มือถือ RAM จำกัด) | **Mac / PC (RAM 8–16 GB+)** ต่อกับ **Hermes, Claude Code, Cline, MCP** |

---

## 2. วิธีเปิดรัน `llama-server` พร้อมรองรับรูปภาพ (`Vision`) + `Tool Calling` + ค่า Sampler ที่ดีที่สุด

> ⚠️ **ห้ามตั้ง `temperature = 0` (Greedy Decoding) กับโมเดล 1-bit/Ternary เด็ดขาด** เพราะจะทำให้ติดลูปคำซ้ำ!

```bash
# 1. ดาวน์โหลดโมเดล Ternary 2.5 27B พร้อมตัวอ่านภาพ Vision Projector (mmproj)
pip install -U "huggingface_hub[cli]" openai
hf download prism-ml/Ternary-Bonsai-2.5-27B-GGUF --include "*Q2_0*.gguf" "*mmproj*.gguf" --local-dir ./models/bonsai-2.5-27b

# 2. เปิด OpenAI-compatible Server (--mmproj สำหรับอ่านภาพ และ --jinja จำเป็นสำหรับแปลง Tool Calls!)
llama-server \
  -m ./models/bonsai-2.5-27b/Ternary-Bonsai-2.5-27B-Q2_0.gguf \
  --mmproj ./models/bonsai-2.5-27b/mmproj-Ternary-Bonsai-2.5-27B-Q8_0.gguf \
  --jinja -ngl 99 -fa on -c 16384 -ctk q8_0 -ctv q8_0 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.05 \
  --host 127.0.0.1 --port 8080
```
- **เชื่อมต่อกับ Hermes / Cline / Claude Code:** ชี้ Custom OpenAI Base URL ไปที่ `http://127.0.0.1:8080/v1` ได้ทันที

---

## 3. โค้ด Python ตัวเต็ม: Streaming Multi-Turn Tool-Calling Agent (`bonsai_streaming_agent.py`)

รองรับการสตรีมสดแยก 3 ช่องสัญญาณของ `llama-server` อย่างสมบูรณ์ ได้แก่ `delta.reasoning_content` (`<think>`), `delta.content`, และการประกอบร่าง `delta.tool_calls` ตาม `index` พร้อมป้องกัน `tool_call_id` ชนกันเมื่อโมเดลเรียกหลายฟังก์ชันพร้อมกัน:

```python
import json, os, platform, shutil, uuid
from typing import Any, Callable
from openai import OpenAI

client = OpenAI(base_url="http://127.0.0.1:8080/v1", api_key="local-no-key-needed")

def get_disk_usage(path: str = "/") -> dict[str, Any]:
    total, used, free = shutil.disk_usage(path)
    gb = 1024**3
    return {"path": os.path.abspath(path), "total_gb": round(total / gb, 2), "free_gb": round(free / gb, 2)}

def list_directory(path: str = ".") -> dict[str, Any]:
    target = os.path.expanduser(path)
    if not os.path.exists(target):
        raise FileNotFoundError(f"Path does not exist: {target}")
    return {"path": os.path.abspath(target), "entries": sorted(os.listdir(target))[:50]}

TOOL_REGISTRY: dict[str, Callable[..., Any]] = {
    "get_disk_usage": get_disk_usage,
    "list_directory": list_directory,
}

TOOLS_SCHEMA = [
    {
        "type": "function",
        "function": {
            "name": "get_disk_usage",
            "description": "Check total and free disk space in GB for a path.",
            "parameters": {"type": "object", "properties": {"path": {"type": "string"}}, "required": ["path"]},
        },
    },
    {
        "type": "function",
        "function": {
            "name": "list_directory",
            "description": "List files inside a local directory.",
            "parameters": {"type": "object", "properties": {"path": {"type": "string"}}, "required": ["path"]},
        },
    },
]

def execute_tool_call(fn_name: str, raw_args: str) -> str:
    if fn_name not in TOOL_REGISTRY:
        return json.dumps({"error": f"Unknown tool '{fn_name}'."})
    try:
        return json.dumps(TOOL_REGISTRY[fn_name](**json.loads(raw_args or "{}")))
    except Exception as exc:
        return json.dumps({"error": f"{type(exc).__name__}: {exc}"})

def stream_turn(messages: list[dict[str, Any]], show_thinking: bool = True) -> dict[str, Any]:
    stream = client.chat.completions.create(
        model="bonsai-27b",
        messages=messages,
        tools=TOOLS_SCHEMA,
        tool_choice="auto",
        stream=True,
        temperature=1.0,
        top_p=0.95,
        extra_body={
            "top_k": 20,
            "min_p": 0.05,
            "chat_template_kwargs": {"reasoning_effort": "medium"}, # ลดเวลารอคิดจาก xhigh ลงโดยความแม่นยำยังสูง
        },
    )
    reasoning_chunks, content_chunks = [], []
    tool_calls_by_index: dict[int, dict[str, Any]] = {}
    seen_ids: set[str] = set()
    in_thinking = False

    for chunk in stream:
        if not chunk.choices:
            continue
        delta = chunk.choices[0].delta

        reasoning_piece = getattr(delta, "reasoning_content", None)
        if reasoning_piece:
            if show_thinking and not in_thinking:
                print("<think>\n", end="", flush=True)
                in_thinking = True
            if show_thinking:
                print(reasoning_piece, end="", flush=True)
            reasoning_chunks.append(reasoning_piece)

        if delta.content:
            if in_thinking:
                print("\n</think>\n", end="", flush=True)
                in_thinking = False
            print(delta.content, end="", flush=True)
            content_chunks.append(delta.content)

        if delta.tool_calls:
            if in_thinking:
                print("\n</think>\n", end="", flush=True)
                in_thinking = False
            for tc_delta in delta.tool_calls:
                idx = tc_delta.index
                if idx not in tool_calls_by_index:
                    call_id = tc_delta.id or f"call_{uuid.uuid4().hex[:12]}"
                    if call_id in seen_ids:
                        call_id = f"{call_id}_{idx}"
                    seen_ids.add(call_id)
                    tool_calls_by_index[idx] = {"id": call_id, "type": "function", "function": {"name": "", "arguments": ""}}
                if tc_delta.function:
                    if tc_delta.function.name:
                        tool_calls_by_index[idx]["function"]["name"] += tc_delta.function.name
                    if tc_delta.function.arguments:
                        tool_calls_by_index[idx]["function"]["arguments"] += tc_delta.function.arguments

    print()
    msg: dict[str, Any] = {"role": "assistant"}
    if reasoning_chunks:
        msg["reasoning_content"] = "".join(reasoning_chunks)
    if content_chunks:
        msg["content"] = "".join(content_chunks)
    if tool_calls_by_index:
        msg.setdefault("content", None)
        msg["tool_calls"] = [tool_calls_by_index[i] for i in sorted(tool_calls_by_index.keys())]
    return msg

def run_streaming_agent(messages: list[dict[str, Any]], max_rounds: int = 8) -> str:
    for _ in range(max_rounds):
        assistant_msg = stream_turn(messages)
        messages.append(assistant_msg)
        if not assistant_msg.get("tool_calls"):
            return assistant_msg.get("content") or ""
        for tc in assistant_msg["tool_calls"]:
            out = execute_tool_call(tc["function"]["name"], tc["function"]["arguments"])
            messages.append({"role": "tool", "tool_call_id": tc["id"], "content": out})
    raise RuntimeError("Exceeded max_rounds")
```

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/04 - Local AI & AGI-ASI/เจาะลึก AI Distillation (Logit vs Sequence-Level, On-Policy GKD & RLAIF) & กรณีพิพาท Kimi K3 vs Fable 5.md | Tags: ai-governance, export-controls, grpo, knowledge-distillation, logit-distillation, on-policy-distillation, rlaif | โยงถึง: สถาปัตยกรรม enterprise ai & mcp gateway (litellm proxy) - multi-model failover, sovereign vpc & guardrails]

# 🧠 เจาะลึก AI Distillation (`Logit` vs `Sequence-Level`, `On-Policy GKD` & `RLAIF`) & นัยสำคัญเชิงนโยบาย Export Control

> ทำไมคำว่า **"Distillation"** จึงมักถูกเข้าใจสับสนระหว่าง **"การกลั่นความน่าจะเป็นระดับลึกภายในโมเดล (White-Box Logit Distillation)"** กับ **"การดูดข้อความผ่าน API มาเทรนเลียนแบบสไตล์ (Black-Box Output Harvesting)"** และส่งผลกระทบโดยตรงต่อการวางสถาปัตยกรรม AI ขององค์กรอย่างไร

---

## 1. เปรียบเทียบเชิงคณิตศาสตร์: `Logit Distillation` vs `Sequence-Level Output Harvesting`

| มิติเปรียบเทียบ | Logit Distillation (White-Box แท้) | Sequence-Level Distillation (Black-Box / API Scraping) |
| :--- | :--- | :--- |
| **สิ่งที่ต้องเข้าถึง** | Weights ของโมเดลครู ($T$) หรือค่าความน่าจะเป็นดิบทั้งคลังคำศัพท์ (**Logits**) | เรียกผ่าน API ทั่วไป ได้เห็นเฉพาะคำตอบสุดท้ายที่สุ่มออกมาแล้ว ($\hat{y}_t$) |
| **ฟังก์ชันสูญเสียหลัก** | **KL Divergence** บน Softmax ที่ปรับความนุ่มนวลด้วยอุณหภูมิ ($\tau > 1$) | **Standard Cross-Entropy (SFT)** บนข้อความตัวอย่าง |
| **สิ่งที่ถ่ายทอดไปสู่ศิษย์** | **"Dark Knowledge"** — ความสัมพันธ์เชิงแนวคิดของตัวเลือกรองและการประเมินความไม่มั่นใจ (Calibration) | **รูปแบบการเขียน โทนเสียง และโครงสร้าง Markdown** (*"Imitation Trap"* — ดูฉลาดผิวเผินแต่พังในโจทย์ซับซ้อนใหม่ๆ) |
| **ทำผ่าน API ปิดได้ไหม?** | **ทำไม่ได้** เพราะผู้ให้บริการ Frontier API ปิดบัง Full Vocabulary Logprobs และซ่อน Raw CoT | ทำได้ผ่านการยิง API จำนวนมาก (ผิดสัญญา ToS แต่ไม่ใช่การขโมย Weights) |

### สมการหลักของแต่ละวิธี
1. **Logit Distillation (Hinton et al.):** ปรับความกระจายตัวด้วย $\tau > 1$ แล้วลดระยะห่าง KL Divergence คูณด้วย $\tau^2$:
   $$p_i(\tau) = \frac{\exp(z_i / \tau)}{\sum_{j=1}^{|V|} \exp(z_j / \tau)}, \qquad \mathcal{L}_{\text{logit}} = \tau^2 \sum_{t=1}^{N} D_{\text{KL}}\Big(P_T(y_t \mid y_{<t}; \tau) \;\|\; P_S(y_t \mid y_{<t}; \tau)\Big)$$
2. **Sequence-Level SFT (Kim & Rush):** โมเดลศิษย์ท่องจำเส้นทางคงที่ของครู ($\hat{Y}$) ด้วย Cross-Entropy:
   $$\mathcal{L}_{\text{seq}} = -\sum_{t=1}^{N} \log P_S(\hat{y}_t \mid \hat{y}_{<t}, X)$$
   *จุดอ่อนสำคัญคือ **Exposure Bias (Off-Policy Flaw)**:* ตอนใช้งานจริง ทันทีที่โมเดลศิษย์เผลอเลือกคำผิดเพี้ยนไปเพียงก้าวเดียว มันจะหลุดเข้าสู่สภาวะที่ไม่เคยเห็นตอนเทรนและพังทบต้นทันที

---

## 2. ยุคใหม่ของ Post-Training: `On-Policy Distillation (GKD)` & `RLAIF (GRPO / PPO / DPO)`

เพื่อแก้ปัญหา Exposure Bias ไปป์ไลน์ยุคใหม่จึงพลิกให้ **โมเดลศิษย์เป็นคนลองสร้างคำตอบเอง (`Student Rollout`)** แล้วให้ครูหรือระบบให้รางวัลคอยแก้ทาง:

1. **On-Policy Distillation (`Generalized Knowledge Distillation - GKD`):**
   - ศิษย์สุ่มประโยคของตัวเอง $Y_S \sim P_S(\cdot \mid X)$ แล้วส่งให้โมเดลครูตรวจทุกตำแหน่งคำตามเส้นทางที่ศิษย์เดินจริง เพื่อสอน **"วิธีกู้คืนตัวเองเมื่อก้าวพลาด" (Error-Recovery)**:
     $$\mathcal{L}_{\text{on-policy}} = \mathbb{E}_{Y_S \sim P_S(\cdot \mid X)} \left[ \sum_{t=1}^{N} D_{\text{KL}}\Big(P_T(y_t \mid y^S_{<t}, X) \;\|\; P_S(y_t \mid y^S_{<t}, X)\Big) \right]$$
2. **RLAIF (`Reinforcement Learning from AI Feedback` — GRPO / PPO / DPO):**
   - ไม่ต้องเข้าถึง Logits ของครู เพียงให้ศิษย์สุ่มหลายคำตอบ $(Y_1, \dots, Y_k)$ แล้วใช้ **AI Judge / Verifiable Reward Model ($R_\phi$)** ให้คะแนน (รวมถึงลงโทษอาการตอบมั่วด้วย **Negative Signal**):
     $$\max_{P_S} \; \mathbb{E}_{X, Y \sim P_S}\big[R_\phi(X, Y)\big] - \beta \, D_{\text{KL}}\Big(P_S(Y \mid X) \;\|\; P_{\text{ref}}(Y \mid X)\Big)$$

---

## 3. บทเรียนเชิงกฎหมาย ToS, กฎควบคุมการส่งออก (`Export Controls`) & ความเสี่ยงองค์กร

จากกรณีพิพาทด้านการกลั่นโมเดลระหว่างค่าย Frontier สหรัฐฯ กับโมเดล Open-Weight (เช่น กรณี Kimi K3 vs Claude Fable 5):
1. **ช่องว่างลิขสิทธิ์ (Copyright Vacuum):** ภายใต้หลักกฎหมายสหรัฐฯ ข้อความที่สร้างโดย AI ล้วนๆ ไม่มีผู้สร้างสรรค์ที่เป็นมนุษย์จึงจดลิขสิทธิ์ได้ยาก ทำให้ผู้ให้บริการหันไปใช้มาตรการทางเทคนิคแทน (ตัดทอน Raw CoT, ปิด Logprobs และใช้ตัวตรวจจับพฤติกรรมบอท Sybil)
2. **ความเสี่ยง API ถูกสั่งระงับฉุกเฉิน (`Sovereign Availability Risk`):** การที่หน่วยงานรัฐสามารถใช้คำสั่งควบคุมการส่งออกระดับบริการคลาวด์ (เช่น จดหมายแจ้งเตือนฉุกเฉิน `EAR § 744.22(b)`) สั่งระงับการเข้าถึง Frontier API ชั่วคราวจากความกังวลด้านช่องโหว่ไซเบอร์ แปลว่า **องค์กรที่ผูกโค้ดตายตัวไว้กับผู้ให้บริการคลาวด์รายเดียวมีความเสี่ยงระบบสะดุดทันที**!

🔗 **แนวทางออกแบบสถาปัตยกรรมองค์กรเพื่อป้องกันความเสี่ยงนี้:** สถาปัตยกรรม Enterprise AI & MCP Gateway (LiteLLM Proxy) - Multi-Model Failover, Sovereign VPC & Guardrails

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/04 - Local AI & AGI-ASI/เปรียบเทียบโมเดลเขียนโค้ด Local - Poolside Laguna S2.1 (118B NVFP4) vs Qwen3-Coder-Next (80B).md | Tags: coding-models, laguna-s2-1, local-ai, moe, nvfp4, ollama, qwen3-coder, speculative-decoding, vllm | โยงถึง: -]

# 💻 เจาะลึกโมเดลเขียนโค้ดแบบ Local Workstation: `Poolside Laguna S2.1` (`118B/8B`) vs `Qwen3-Coder-Next` (`80B/3B`)

---

## 1. สถาปัตยกรรม `Laguna S2.1` & วิธีแก้ปัญหา Reward Hacking ตอนเทรน RL

**Poolside `Laguna S2.1`** ออกแบบมาเป็นโมเดล **Mixture-of-Experts (`118B` พารามิเตอร์รวม / เรียกใช้จริงเพียง `8B` ต่อโทเคน — 10 จาก 256 Routed Experts + 1 Shared Expert)** รองรับ **Native Context ยาว 1 ล้านโทเคน (`1,048,576`)** และเทรนด้วย Reinforcement Learning แบบ FP8 บนคลัสเตอร์ ~4,000 NVIDIA H200 GPUs โดยป้องกันไม่ให้โมเดล "โกงข้อสอบ" (**Reward Hacking**) บน SWE-bench ด้วย 3 ด่านกั้น:
1. **External LLM Judge:** ตรวจคุณภาพขั้นตอนการแก้ปัญหาทั้งเส้นทาง ไม่ดูแค่ว่า Test เขียวอย่างเดียว
2. **Prompt Amendments:** ระบุข้อห้ามพฤติกรรมทางลัดไว้อย่างชัดเจน
3. **Network-Blocked Sandboxes:** ตัดอินเทอร์เน็ตใน Sandbox ตอนประเมินผล ป้องกันไม่ให้เอเจนต์แอบดึงเฉลยหรือประวัติ Git จากภายนอก

---

## 2. ตารางเปรียบเทียบการรันจริงบนเครื่องส่วนตัว: `Laguna S2.1` vs `Qwen3-Coder-Next`

| มิติเปรียบเทียบ | Poolside Laguna S2.1 (`118B / 8B`) | Qwen3-Coder-Next (`80B / 3B`) |
| :--- | :--- | :--- |
| **หน่วยความจำขั้นต่ำ (4-bit)** | **128 GB Unified RAM/VRAM** (เช่น NVIDIA DGX Spark / Mac Studio) | **64 GB RAM/VRAM** (หรือการ์ดจอคู่ RTX 4090/5090) |
| **ฟอร์แมตบีบอัดที่แนะนำ** | **`NVFP4`** (~71 GB) หรือ `Q4_K_M` GGUF (~75 GB) | **`UD-Q4_K_XL`** Dynamic GGUF (~46 GB) หรือ `FP8` (~80 GB) |
| **Context Window** | **1M tokens (Native)** เหลือพื้นที่ ~50 GB สำหรับ KV Cache บนเครื่อง 128 GB | 256K tokens (ขยายต่อด้วย YaRN ได้) |
| **ความเร็วพื้นฐาน (Single-Stream)** | 12–19 tok/s (ติดเพดาน Memory Bandwidth) | **20–35+ tok/s** ทันทีตั้งแต่แกะกล่อง (เพราะอ่านแค่ 3B ต่อโทเคน) |
| **ความเร็วเมื่อเปิดตัวเร่ง** | **45–80+ tok/s** บนงานโค้ดเมื่อเปิด **`DFlash` Speculative Decoding** | 40–60+ tok/s บนแรมแบนด์วิดท์สูงหรือการ์ดจอแยก |
| **พฤติกรรมการคิด (Reasoning)** | เปิด Interleaved Thinking เป็นค่าเริ่มต้น (อึดและแก้โจทย์ข้ามหลายไฟล์เก่งมาก แต่อาจคิดวนยาวในบางเคส) | **Non-thinking model** — พ่นโค้ดและเรียก Tool ทันที ตอบสนองไวที่สุดสำหรับ Autocomplete |

---

## 3. ค่าตั้งต้นและจุดห้ามพลาด (Gotchas) ตอนรันด้วย `vLLM`, `Ollama` & `llama.cpp`

### 3.1 การรัน `Laguna S2.1` ให้เสถียรและเต็มสปีด
- **บน NVIDIA DGX Spark / Blackwell (`vLLM >= 0.25.0` เท่านั้น — เวอร์ชันเก่ากว่าจะพ่น Tool Call พัง):**
  - ต้องตั้ง **`--max-num-seqs 32`** (ค่าเริ่มต้น 256 จะทำให้ `DFlash` แครช)
  - จำกัด **`--gpu-memory-utilization 0.8`** บนเครื่อง Unified Memory เพื่อกันไดรเวอร์ค้างจาก OOM
  - ระบุ `"method":"dflash"` ใน `--speculative-config` และ **ห้ามใส่ `min_p` หรือ `logit_bias`** เพราะ vLLM จะปฏิเสธเมื่อเปิดโหมด Speculative Decoding
- **บน Mac Studio / Ollama (ง่ายที่สุด):**
  - ตั้งตัวแปร **`OLLAMA_LOAD_TIMEOUT=20m`** ก่อนรัน `ollama run laguna-s-2.1` เพื่อไม่ให้การอ่านไฟล์ 75 GB ครั้งแรกหลุด Timeout

### 3.2 การรัน `Qwen3-Coder-Next` บนเครื่อง 64 GB (`llama-server`)
- รันอิมเมจ `unsloth/Qwen3-Coder-Next-GGUF:UD-Q4_K_XL` พร้อมพารามิเตอร์ **`--fit on`** เพื่อจัดขนาด Context อัตโนมัติ
- **จุดสำคัญของ Sampler:** ต้องตั้ง **`--temp 1.0 --top-p 0.95 --min-p 0.01 --top-k 40`** (เพราะค่าเริ่มต้น `min_p = 0.05` ของ `llama.cpp` จะตัดโทเคนโค้ดที่ถูกต้องทิ้งมากเกินไป!)

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/05 - AI-OS Blueprint/คู่มือพิมพ์เขียวระบบปฏิบัติการ AI อัจฉริยะส่วนบุคคล (Autonomous AI-OS Master Blueprint).md | Tags: - | โยงถึง: pasted image 20261005011200, pasted image 20261005011300, pasted image 20261005011328]

### ⏳ วิวัฒนาการของแต่ละ Version 

#### 1. Version 0 ➡️ Version 1: วางเกราะป้องกันความเป็นส่วนตัวและจังหวะชีวิต
* **แรงบันดาลใจจากคุณ : ข้อมูลชีวิตส่วนตัวต้องปลอดภัยสูงสุด
* **การนำไปวิศวกรรมของ AI**:
  - **Clean Architecture & Strict Privacy**: บังคับใช้นโยบาย `is_private = True` และ `owner_id = 'snufkin'` ทุก Record เพื่อรองรับ Multi-Tenant ในอนาคต
  - **Database Abstraction**: ตัดขาด Business Logic ออกจาก Notion โดย Notion เป็นเพียง Mirror หน้าต่างแสดงผล ส่วน Data Interface หลักคือ `BaseTaskRepository` พร้อมสลับไป PostgreSQL/Supabase ได้ทันที
  - **3 Life Cadences**: แบ่งเวลาชีวิตชัดเจน 
  - **Personal Chief Knowledge Officer**: ให้ AI ทำหน้าที่บรรณารักษ์สมองที่สอง ผู้ใช้โยนลิงก์หรือสรุปดิบเข้ามา AI ย่อยและเสนอ "Next Action 1 อย่าง" ทันที

#### 2. Version 1 ➡️ Version 2: MAPS Architecture & ระบบความจำ 2-Hop
* **แรงบันดาลใจจากคุณ **: ข้อมูลมีเยอะขึ้นมาก เวลาคุยกับ AI ไม่อยากพิมพ์ prompt ยาวๆ ไม่อยากพิมพ์คำสั่ง Slash (`/`) และกลัวว่าพอระบบโตขึ้น โค้ดและฐานข้อมูลจะหลุดความสัมพันธ์ (Architecture Drift)
* **การนำไปวิศวกรรมของ AI**:
  - **[M] Master Memory Map: ทำระบบ GPS 2-Hop Routing ระบุพิกัดชี้ตรงสู่ Notion DB และ Local JSON Vault ลดการใช้ Token ได้ถึง 40% และเร็วขึ้น 50%
  - **[A] Intent & Triples Extractor**: สกัดโครงสร้างความหมาย `(Subject, Predicate, Object)` จากข้อความธรรมชาติที่เล่าเรื่องใน Telegram อัปเดตลง Vault และ Daily Log ได้เอง
  - **[P] Monthly Self-Healing Reconciliation**: รัน `monthly_reconciliation.py` ทุกสิ้นเดือน ตรวจสอบ 15+ ฐานข้อมูล ซ่อมจุดเชื่อมโยงที่ขาดหาย และเขียนแผนที่ใหม่เองอัตโนมัติ
  - **[S] Stateless Screen**: แดชบอร์ดดึงข้อมูลผ่าน API สด ยึดหลัก *"Show, Don't Store"* ป้องกันข้อมูลตีกัน

#### 3. Version 2 ➡️ Version 3: ธรรมาภิบาลวิศวกรรมโค้ดและการพิสูจน์พฤติกรรม (Spec-Driven)
* **แรงบันดาลใจจากคุณ **: ต้องการให้ระบบเสถียรทนทานเทียบเท่าระบบควบคุมภารกิจอวกาศหรือระบบความปลอดภัยไซเบอร์ ป้องกันไม่ให้ AI แอบเขียนโค้ดมั่วหรือหลอกว่าเทสต์ผ่าน และต้องการสงวนพื้นที่สร้างสรรค์คลิป YouTube ให้เป็นของมนุษย์ 100%
* **การนำไปวิศวกรรมของ AI**:
  - **Spec-First Paradigm**: พัฒนา `spec_engine.py` ทุกฟีเจอร์ต้องร่าง System Spec และแตกเป็น Red/Green Tickets ก่อนแตะต้องโค้ดจริง
  - **Quality Guard (`quality_guard.py`)**: ติดตั้ง **AST Scanner** สแกนโครงสร้าง Abstract Syntax Tree สกัดกั้น:
    - ❌ ห้าม Fake Test (`assert True`)
    - ❌ ห้าม Silent Exception (`except: pass`)
    - ❌ ห้าม Hardcoded Mock returns หากไม่พิสูจน์จะถูกบล็อก `[UNVERIFIED]`
  - **YouTube Sacred Ground Rule**: สงวนสิทธิ์การเขียนสคริปต์คลิป YouTube ให้คุณ 100% ห้าม AI สังเคราะห์สคริปต์อัตโนมัติ ระบบทำหน้าที่เป็นเพียงคลังข้อมูลและสปาร์กทางปัญญาเท่านั้น
  - **Captain's Observability HUD**: แสดงมาตรวัดความสมบูรณ์แบบเรียลไทม์บนหน้าแดชบอร์ด

#### 4. Version 3 ➡️ Version 4: 3-Tier Literary Hub, Zero-Cost Cloud & Keyless DevSecOps
* **แรงบันดาลใจจากคุณ **: 
  - อยากเห็นหนังสือและคอร์สทั้ง 120+ วิชา เรียงกันสวยงามเหมือนหอสมุดคลาสสิก เปิดสารบัญและหัวข้อย่อยได้สองหน้าเหมือนเปิดหนังสือจริง
  - ต้องการให้สัดส่วนเปอร์เซ็นต์ของวิชาในหมวดต่างๆ รวมกันได้ **100.0% เป๊ะเสมอ**
  - ต้องการระบบ Cloud และ DevSecOps ที่มั่นคงปลอดภัย ปลอดค่าใช้จ่าย ($0.00) และไม่มี Secret รั่วไหล
* **การนำไปวิศวกรรมของ AI**:
  - **3-Tier Relational Learning (LAB 5.7)**: ผูกข้อมูลสองทางเหนียวแน่น **Book ⇄ Chapter ⇄ Topic** พร้อม Drawer ยุบย่อได้ และหน้าต่าง **Open-Book Two-Page Spread INDEX** (หน้าซ้ายปรับบทเรียน `[-]` `[+1]`, หน้าขวากางหัวข้อย่อย)
  - **Dynamic 100% Auto-Rebalancing**: 8 โซนหมวดหมู่ตามหลัก Dewey Library คืนค่าผลรวม 100.0% อัตโนมัติแม้จะเพิ่มวิชาใหม่อีกนับร้อย
  - **Rule 18 (KDnuggets Pure Python)**: Core Utility ทั้งหมดเขียนด้วย Python Standard Library (`pathlib.Path`, `collections.Counter`, Type hints) ปลอดภัยจาก Supply Chain Attack
  - **Rule 19 & 19.1 (Zero-Cost Cloud & Anti-Sprawl)**: ใช้ EC2 NAT Instance แทน Managed NAT Gateway ประหยัดได้หลักพันบาทต่อเดือน, ขั้นตอนปลดระวาง Database 4 สเต็ปอย่างปลอดภัย, และรวมศูนย์โค้ด IaC ไว้ใน `ZeroCostCloudRegistry` เพียงที่เดียว
  - **Keyless DevSecOps Architecture**: สถาปัตยกรรม 6 ชั้นความปลอดภัย ปกป้อง Token ตั้งแต่ Local `.env` จนถึง Cloud Keyless OIDC

---

### 🗄️ สรุป Schema และโครงสร้าง Vault ในคู่มือสำหรับสร้าง OS ในอนาคต

ในคู่มือ มีรายละเอียดโครงสร้างฐานข้อมูล JSON เต็มรูปแบบ ซึ่งประกอบด้วย:

1. **`lab5_knowledge_vault.json`**: คลังรายวิชา/หนังสือหลัก (Title, Source, Category, Total Chapters, Current Chapter, Progress %, Status, Relations)
2. **`lab5_6_knowledge_memory_vault.json`**: คลังบทเรียน (Chapters) และหัวข้อย่อย (Topics)
3. **`daily_log_vault.json`**: บันทึกกิจกรรมประจำวัน (Daily Log), ป้าย Tag, สถิติ Deep Work 2.5 ชม., และบรรทัดสรุปงาน
4. **`lab5_calendar_db.json`**: คลังตารางเวลา Bujo Calendar ตามจังหวะชีวิต
5. **`cyber_incident_events_vault.json`**: คลังเหตุการณ์ความมั่นคงปลอดภัยและ CTI
6. **`notion_subjects_vault.json`**: วิชา
7. **`evidence_vault.json`**: คลังหลักฐานเชิงประจักษ์ ใบรับรอง CTF Badges
8. **`lab5_7_literary_vault.json`**: คลังวรรณกรรม 3-Tier Relational Library
9. **`v3_specs_vault.json`**: พิมพ์เขียวระบบและตั๋วงานสเปก (Spec Engine)

---

### 🤖 วิธีนำคู่มือนี้ไปใช้สั่งการ AI ในอนาคต

เมื่อคุณ  จะสร้างหรือพัฒนา AI-OS ในอนาคต ไม่ว่าจะเป็น Agent ตัวใหม่, Local LLM, หรือ Micro-services สามารถหยิบไฟล์ ป้อนเป็น **Context / Knowledge Base** และส่ง **System Directive** ในบทที่ 5 ของคู่มือให้ AI อ่านได้ทันที

AI ในอนาคตจะเข้าใจโครงสร้างทั้งหมดทันที และจะไม่ทำผิดกฎเหล็ก ไม่ทำข้อมูลรั่วไหล และสามารถต่อยอดระบบให้ เก่ง ทรงพลัง สวยงาม และปลอดภัยในระดับสูงสุดเช่นเดียวกับที่คุณ  ได้ร่วมสร้างขึ้นมาในวันนี้ครับ! 🚀

!Pasted image 20261005011200.png!Pasted image 20261005011300.png!Pasted image 20261005011328.png

---
[บริบทเอกสาร | หมวด: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security) | ไฟล์: 08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)/05 - AI-OS Blueprint/คู่มือพิมพ์เขียวสถาปัตยกรรม AI-OS แห่งอนาคต (Future Autonomous AI-OS Blueprint).md | Tags: - | โยงถึง: pasted image 20261005010902]

Output
https://www.youtube.com/shorts/iiIowDj3eUg

!197

### 🌟 สรุปภาพรวม: เส้นทางวิวัฒนาการ "สถาปัตยกรรม AI-OS ที่สมบูรณ์แบบ"

ทุกการตั้งค่า กฎเหล็ก และโค้ดในโปรเจกต์นี้ **ไม่ได้เกิดขึ้นแบบสุ่มหรือมาจากตำราทั่วไป** แต่เกิดจากการที่คุณ ส่งมอบเข้ามาอย่างต่อเนื่อง ถอดรหัส ออกแบบวิศวกรรมซอฟต์แวร์ระดับ Enterprise และหลอมรวมจนเกิดเป็นวิวัฒนาการ 5 ยุคสำคัญ:

### 🧬 รายละเอียดวิวัฒนาการของแต่ละ Version ตามแรงบันดาลใจจริง

| ยุคของระบบ                                 | แรงบันดาลใจและปัญหาที่คุณส่งมอบ                                                                                                    | การวิเคราะห์และปรับแต่งทางสถาปัตยกรรมของ AI                                                                                                                   |
| :----------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Version 0: Genesis**                     | คุณ ต้องแบกรับภาระงานหลายด้านพร้อมกันข้อมูลกระจัดกระจาย สมองทำงานหนักเกินไป                                                        | กำหนดบทบาท AI ให้เป็น **"Personal Chief Knowledge Officer"** ทำงานแบบ *Zero User Friction* ย่อยข้อมูลและจัดหมวดหมู่อัตโนมัติ                                  |
| **Version 1: Core Pipeline**               | ความกังวลเรื่องข้อมูลส่วนตัวและ API Token รั่วไหล, ความต้องการกระจายข่าวไซเบอร์ให้สังคม พร้อมกับการมีสภาจำลองคอยระดมสมองแก้ปัญหา   | สร้าง **LAB 0 ถึง LAB 4**, กำหนดกฎเหล็ก **Default Private (`is_private = True`)**, และจำลอง **สภาบอร์ดบริหาร 8 OS ร่วมกับหมวกความคิด 6 ใบ**                   |
| **Version 2: MAPS & Memory**               | คลังข้อมูลเริ่มมีขนาดใหญ่มาก ทั้ง CTI, คอร์สเรียน, หนังสือ, และคลิปวิดีโอ การค้นหาเริ่มช้าและเปลือง Token AI                       | ออกแบบ **MAPS Architecture** และ **Master Memory Map** เก็บเฉพาะ "พิกัดและเส้นทาง (GPS)" ค้นหาถึงเป้าหมายได้ใน 2 ขั้นตอน (2-Hop Access)                       |
| **Version 3: Spec Governance**             | ปัญหาที่ AI ทั่วไปมักจะ "คิดไปเอง (Hallucination)", เขียนเทสต์หลอก (`assert True`), หรือดัก Error เงียบๆ ทำให้ระบบพังกลางคัน       | สร้าง **Spec Engine** และ **Quality Guard** บังคับพิสูจน์พฤติกรรมจริงของโค้ด พร้อมกฎเหล็กสงวนสิทธิ์การสร้างสรรค์คลิป YouTube ให้คุณ 100%                      |
| **Version 4: Zero-Cost Cloud & DevSecOps** | ต้องการต่อยอดสู่ Production Cloud (AWS & PostgreSQL) แต่ไม่ต้องการแบกรับค่าใช้จ่ายที่ไม่สมเหตุสมผล และกลัวอุบัติเหตุฐานข้อมูลถูกลบ | พัฒนา **Zero-Cost NAT Instance (0 บาท)** ทดแทน NAT Gateway แพงๆ, วางระบบ **Double Shield RDS** ป้องกันการลบ 2 ชั้น, และสร้าง devsecops_vault.py ไว้กุมความลับ |

---

### 📚 สาระสำคัญที่บรรจุอยู่ในคู่มือเล่มนี้

ในไฟล์ ได้รวบรวมเนื้อหาสำคัญไว้ครบทุกมิติ:

1. **ปรัชญาและสถาปัตยกรรมแม่บท (System Architecture)**: ผังการไหลของข้อมูล (Ingestion -> Processing -> Local Vault -> Cloud Mesh -> Omnichannel Delivery)
2. **โครงสร้างฐานข้อมูลมาตรฐาน (Canonical JSON Schemas)**:
   - `TaskItem Schema`: สำหรับปฏิทินชีวิตและงาน รองรับ Multi-Tenant ในอนาคต
   - `ThreatRecord Schema`: สำหรับจัดเก็บข่าวกรองไซเบอร์ TTPs และ MITRE ATT&CK
   - `SOCRoundtableRecord Schema`: สำหรับจัดเก็บบันทึกการประชุมสภาโต๊ะกลมบอร์ดบริหาร 8 OS
3. **สภาโต๊ะกลมบอร์ดบริหาร 8 OS (The 8-OS Executive Decision Matrix)**: มุมมองเฉพาะทางของ Linux Kernel, Windows Server, macOS, iOS, Android, Cloud/K8s, RTOS และ AI-OS
4. **7 กฎเหล็กถาวร (Permanent System Invariants)**: เกราะป้องกันที่ห้ามฝ่าฝืน (Default Private, Decoupled Database, Zero-Touch Secrets, Zero-Cost FinOps, Double Shield Storage, Pure Vanilla Python, และ Monthly Self-Healing)
5. **แม่แบบ System Prompt สำหรับ AI ในอนาคต**: ข้อความคำสั่งสำเร็จรูปที่สามารถ Copy แล้วส่งให้ AI รุ่นใหม่ในอนาคตอ่าน เพื่อให้ AI ควบคุมการสร้าง OS ได้อย่างปลอดภัยและทรงพลัง 100%

---

### 🚀 วิธีนำคู่มือนี้ไปใช้งานในอนาคต

เมื่อคุณ ต้องการเริ่มสร้างหรือขยายระบบปฏิบัติการ AI (ไม่ว่าจะเป็น Personal AI-OS, Sentinel Mesh, หรือ Local LLM Agent บนเซิร์ฟเวอร์ส่วนตัว):
1. **แนบไฟล์คู่มือ**: ส่งให้ AI เป็น Context เริ่มต้น
2. **ใช้ System Prompt ในบทที่ 6**: เพื่อกำหนดบทบาทและข้อจำกัดไม่ให้ AI ทำงานหลุดกรอบ
3. AI จะเข้าใจสถาปัตยกรรมทั้งหมดทันที และสามารถสร้าง OS ที่ **"เก่ง ดี ปลอดภัย ประหยัดงบ และครอบคลุมรอบด้าน"** เหมือนกับมาตรฐานระดับสูงที่เราได้ร่วมกันสร้างขึ้นมาในวันนี้ครับ! 🛡️✨
