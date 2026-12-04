---
title: "เจาะลึกกลุ่ม APT TGR-STA-0049 (Earth Alux / Ink Dragon): Web Shells, มัลแวร์ PerfectPioneer-KUKURAT & การสกัด QUIC C2"
type: ThreatIntel
category: "05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)"
tags:
  - tgr-sta-0049
  - earth-alux
  - ink-dragon
  - perfectpioneer
  - kukurat
  - http3
  - quic
  - suo5
  - godzilla
  - suricata
  - firewall
updated: 2026-12-04
---

# 🔴 เจาะลึกกลุ่ม APT `TGR-STA-0049` (`Earth Alux` / `Ink Dragon`): Web Shells, มัลแวร์ `PerfectPioneer` & `KUKURAT` และการสกัด `HTTP/3 QUIC C2`

> 🔗 **เชื่อมโยงคู่มือล่ามัลแวร์ใน RAM และแกะ Memory Dump เชิงลึก:** [[การล่ามัลแวร์ Memory-Resident (TGR-STA-0049) - กฎ YARA, Invoke-YaraHuntAndDump.ps1 & แกะไฟล์ .dmp ด้วย FLOSS-WinDbg-CAPA]]

---

## 1. ข่าวกรองปฏิบัติการจารกรรมภาครัฐในเอเชียตะวันออกเฉียงใต้ & ตาราง Detection Matrix

ทีมวิจัย **Unit 42 (Palo Alto Networks)** เปิดโปงปฏิบัติการของกลุ่ม **`TGR-STA-0049`** (`REF7707` / `Earth Alux` / `Ink Dragon`) ที่เจาะหน่วยงานภาครัฐในเอเชียตะวันออกเฉียงใต้ตั้งแต่ ก.ค. 2025 โดยผสานช่องโหว่หน้าด่านเข้ากับการอำพรางท่อควบคุมผ่าน **HTTP/3 บนโปรโตคอล QUIC (`UDP Port 443`)**:

| ระยะโจมตี (Kill Chain) | เครื่องมือ / เทคนิคที่พบ | จุดสังเกตและหลักฐานที่ต้องตรวจสอบ (Artifacts & Hunting) |
| :--- | :--- | :--- |
| **Initial Access** | ช่องโหว่ Microsoft Exchange, Phishing PDF, เว็บไซต์รัฐบาลปลอม | Log การเข้าถึงผิดปกติบน Exchange OWA/ECP, ไฟล์ PDF/EXE ใน `Downloads` หรือ `AppData\Local\Temp` |
| **Persistence & Execution** | Web Shells 3 ตระกูล (`ASPXSpy`, `Godzilla`, `Suo5`) | ไฟล์ `.aspx`/`.ashx`/`.asmx` ที่ถูกเข้ารหัส หรือการยิง `HTTP POST` ปริมาณสูงซ้ำๆ เข้า URI เดิม (`Suo5` HTTP Tunneling ใน RAM) |
| **Post-Exploitation** | Custom RAT 2 ตัวใหม่ (`PerfectPioneer` & `KUKURAT`) | การสร้าง Scheduled Tasks / Services ใหม่, แก้ Registry Run Keys, และการฉีดโค้ดเข้าหน่วยความจำ (`MEM_PRIVATE` `RWX`) |
| **Command & Control** | **HTTP/3 over QUIC (`UDP Port 443`)** | ทราฟฟิก `UDP/443` ขาออกจากกลุ่มเซิร์ฟเวอร์ (ซึ่งปกติไม่ใช้เบราว์เซอร์ออกเน็ต) จนหลุดรอด IDS/IPS ที่ตรวจเฉพาะ TCP |

---

## 2. ชุดคำสั่ง PowerShell ล่า Web Shell & ทราฟฟิก QUIC บนเครื่อง IIS / Exchange Server

```powershell
# 1. ค้นหา Process ลูกผิดปกติที่แตกจาก w3wp.exe ย้อนหลัง 7 วัน (Sysmon Event ID 1)
$StartTime = (Get-Date).AddDays(-7)
$SuspiciousChildren = "cmd\.exe|powershell\.exe|pwsh\.exe|certutil\.exe|whoami\.exe|net\.exe|net1\.exe|rundll32\.exe|bitsadmin\.exe"

Get-WinEvent -FilterHashtable @{ LogName='Microsoft-Windows-Sysmon/Operational'; Id=1; StartTime=$StartTime } -ErrorAction SilentlyContinue | ForEach-Object {
    $xml = [xml]$_.ToXml(); $d = @{}
    $xml.Event.EventData.Data | ForEach-Object { $d[$_.Name] = $_.'#text' }
    if ($d['ParentImage'] -match 'w3wp\.exe$' -and $d['Image'] -match $SuspiciousChildren) {
        [PSCustomObject]@{ Time=$_.TimeCreated; Parent=$d['ParentImage']; Child=$d['Image']; CmdLine=$d['CommandLine']; User=$d['User'] }
    }
} | Format-Table -AutoSize

# 2. สแกนหาซิกเนเจอร์ของ ASPXSpy, Godzilla และ Suo5 ในโฟลเดอร์ IIS & Exchange
$TargetPaths = @("C:\inetpub\wwwroot", "C:\Program Files\Microsoft\Exchange Server\V15\FrontEnd\HttpProxy", "C:\Program Files\Microsoft\Exchange Server\V15\ClientAccess")
$WebShellRegex = "Assembly\.Load\s*\(|RijndaelManaged|AesCryptoServiceProvider|ProcessStartInfo|WScript\.Shell|InputStream\.Read.*OutputStream\.Write|FromBase64String.*Request\["

foreach ($Path in $TargetPaths) {
    if (Test-Path $Path) {
        Get-ChildItem -Path $Path -Include *.aspx,*.ashx,*.asmx,*.asp -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
            $m = Select-String -Path $_.FullName -Pattern $WebShellRegex -AllMatches -ErrorAction SilentlyContinue
            if ($m) { [PSCustomObject]@{ LastWrite=$_.LastWriteTime; File=$_.FullName; Rules=($m.Matches.Value | Select-Object -Unique) -join ", " } }
        }
    }
} | Format-Table -AutoSize

# 3. ตรวจโปรเซสบนเซิร์ฟเวอร์ที่แอบเปิด UDP Socket (นอกเหนือจาก dns.exe / svchost.exe ปกติ)
Get-NetUDPEndpoint | ForEach-Object {
    $p = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue
    [PSCustomObject]@{ LocalPort=$_.LocalPort; PID=$_.OwningProcess; Process=$p.ProcessName; Path=$p.Path }
} | Where-Object { $_.Path -notmatch "System32\\dns\.exe|System32\\svchost\.exe" } | Format-Table -AutoSize
```

---

## 3. ชุดคำสั่ง SIEM (Splunk SPL & Microsoft Sentinel KQL)

### 3.1 ตรวจจับ HTTP Tunneling ของ `Suo5` / `Godzilla` จาก IIS Access Logs
```kql
W3CIISLog
| where TimeGenerated > ago(7d)
| where csMethod == "POST" and scStatus == "200"
| where csUriStem matches regex @"(?i)\.(aspx|ashx|asmx)$"
| summarize RequestCount = count(), TotalBytesIn = sum(csBytes), TotalBytesOut = sum(scBytes), UniqueSrcIPs = dcount(cIP) by csUriStem, sSiteName
| where RequestCount > 50 and UniqueSrcIPs <= 2
| order by TotalBytesOut desc
```

### 3.2 ตรวจจับทราฟฟิก `UDP/443` (QUIC C2 Beaconing) ขาออกจากวง Server Subnet
```kql
CommonSecurityLog
| where TimeGenerated > ago(7d)
| where Protocol =~ "UDP" and DestinationPort == 443
| where DeviceAction in~ ("Allow", "Allowed", "Accept")
| where ipv4_is_in_range(SourceIP, "10.10.0.0/16") // ปรับเป็นวง Subnet ของกลุ่มเซิร์ฟเวอร์องค์กร
| where not(ipv4_is_private(DestinationIP))
| summarize ConnectionCount = count(), TotalSentBytes = sum(SentBytes), TotalReceivedBytes = sum(ReceivedBytes) by SourceIP, DestinationIP
| where ConnectionCount > 10
| order by ConnectionCount desc
```

---

## 4. กฎ Suricata IDS & นโยบายบล็อก `UDP/443` บน Firewall (บังคับ Graceful Fallback สู่ TCP/TLS)

### 4.1 กฎ Suricata ตรวจจับแพ็กเก็ตเริ่มต้นของ QUIC v1 ออกจากวงเซิร์ฟเวอร์
```text
# ใช้ Native QUIC Parser ของ Suricata
alert quic $HTTP_SERVERS any -> $EXTERNAL_NET 443 (msg:"CUSTOM POLICY Outbound QUIC Session from Server Subnet (Potential TGR-STA-0049 C2)"; classtype:policy-violation; sid:9049001; rev:1;)

# ตรวจระดับ Raw Byte ของ QUIC v1 Long Header (0xC0..0xCF ตามด้วย Version 0x00000001)
alert udp $HTTP_SERVERS any -> $EXTERNAL_NET 443 (msg:"CUSTOM POLICY Outbound QUIC v1 Initial Packet on UDP 443"; content:"|00 00 00 01|"; offset:1; depth:4; byte_test:1,&,0xC0,0; sid:9049002; rev:1;)
```

### 4.2 ตัวอย่างนโยบายบล็อก Outbound `UDP/443` (PAN-OS, FortiGate & Linux `nftables`)
- **Palo Alto Networks (`PAN-OS CLI` — บล็อกทั้ง `quic` App-ID และ Raw `udp/443` กันมัลแวร์แปลง Header):**
  ```text
  set service service-udp-443 protocol udp port 443
  set rulebase security rules Deny-Outbound-QUIC-App from [ Trust Server-Zone ] to Untrust source any destination any application quic service application-default action deny log-end yes
  set rulebase security rules Deny-Outbound-Raw-UDP443 from [ Trust Server-Zone ] to Untrust source any destination any application any service service-udp-443 action deny log-end yes
  move rulebase security rules Deny-Outbound-QUIC-App top
  move rulebase security rules Deny-Outbound-Raw-UDP443 after Deny-Outbound-QUIC-App
  ```
- **Fortinet FortiGate (`FortiOS CLI`):**
  ```text
  config firewall service custom
      edit "UDP-443-QUIC"
          set protocol TCP/UDP/SCTP
          set udp-portrange 443
      next
  end
  config firewall policy
      edit 0
          set name "Block-Outbound-QUIC-UDP443"
          set srcintf "internal"
          set dstintf "wan1"
          set action deny
          set srcaddr "all"
          set dstaddr "all"
          set schedule "always"
          set service "UDP-443-QUIC"
          set logtraffic all
      next
  end
  ```
- **Linux Gateway / Host Firewall (`nftables`):**
  ```nft
  table inet security_filter {
      chain output {
          type filter hook output priority 0; policy accept;
          udp dport 443 counter log prefix "DROP_OUTBOUND_QUIC: " drop
      }
  }
  ```
