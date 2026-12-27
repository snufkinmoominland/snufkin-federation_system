---
title: "การล่าภัยคุกคามและตอบสนองเหตุ Claude Code Extension ปลอมบน Cursor (v2.1.312-2.1.313): YARA, KQL, SPL, Ansible Auto-Isolate & Egress Architecture"
type: Incident Response & Threat Hunting Playbook
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - cursor-ide
  - claude-code-extension
  - supply-chain-attack
  - ssh-backdoor
  - threat-hunting
  - yara
  - kql
  - splunk-spl
  - ansible-soar
  - network-isolation
  - egress-monitoring
updated: 2026-12-20
---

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
