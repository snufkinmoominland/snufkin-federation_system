# RAG Bundle: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/01 - APT Groups/กลุ่มภัยคุกคาม TGR-STA-0049 (Earth Alux) - มัลแวร์ PerfectPioneer & KUKURAT อำพราง C2 ผ่าน HTTP-3 QUIC.md | Tags: earth-alux, firewall, godzilla, http3, ink-dragon, kukurat, perfectpioneer, quic, suo5, suricata, tgr-sta-0049 | โยงถึง: การล่ามัลแวร์ memory-resident (tgr-sta-0049) - กฎ yara, invoke-yarahuntanddump.ps1 & แกะไฟล์ ]

# 🔴 เจาะลึกกลุ่ม APT `TGR-STA-0049` (`Earth Alux` / `Ink Dragon`): Web Shells, มัลแวร์ `PerfectPioneer` & `KUKURAT` และการสกัด `HTTP/3 QUIC C2`

> 🔗 **เชื่อมโยงคู่มือล่ามัลแวร์ใน RAM และแกะ Memory Dump เชิงลึก:** การล่ามัลแวร์ Memory-Resident (TGR-STA-0049) - กฎ YARA, Invoke-YaraHuntAndDump.ps1 & แกะไฟล์ .dmp ด้วย FLOSS-WinDbg-CAPA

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

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/01 - APT Groups/ปฏิบัติการ APT เกาหลีเหนือ DeceptiveDevelopment - ชำแหละ OmniStealer, DEV-POPPER RAT, NullReceiver บน Ethereum C2 & แนวทางป้องกันเชิงลึก.md | Tags: cursor-security, deceptive-development, dev-popper, docker-hardening, ethereum-c2, gvisor, north-korea-apt, nullreceiver, omnistealer, supply-chain-attack, sysmon, vscode-security, wazuh, windows-sandbox, yara-memory-scan | โยงถึง: -]

# 🕵️‍♂️ ปฏิบัติการ APT เกาหลีเหนือ `DeceptiveDevelopment`: ชำแหละ `OmniStealer`, `DEV#POPPER` RAT, `NullReceiver` บน Ethereum C2 & แนวทางป้องกันเชิงลึก

> **แหล่งอ้างอิงข่าวกรอง:** รายงาน *ESET APT Activity Report (เม.ย.–ก.ย. 2569)* และ *Cybersecurity News — "North Korean Hackers Exploited Developer Credentials to Spread Malware in GitHub" (ต.ค. 2569)* เปิดเผยปฏิบัติการโจมตีห่วงโซ่อุปทานซอฟต์แวร์ (`Software Supply Chain Attack`) ของกลุ่ม APT เกาหลีเหนือ **`DeceptiveDevelopment`** ที่ใช้ประกาศรับสมัครงานปลอมหลอกนักพัฒนาให้รันโค้ดทดสอบ เพื่อขโมยสิทธิ์เข้าถึง GitHub และ Package Registry แล้วแพร่กระจายมัลแวร์ในวงกว้าง พร้อมเปิดตัวเทคนิคซ่อนเซิร์ฟเวอร์สั่งการ (`C2`) บน **Ethereum Blockchain** ครั้งแรกในโปรเจกต์บน GitHub

---

## 1. สถาปัตยกรรมการโจมตี (`Kill Chain`) และชำแหละ 3 มัลแวร์หลัก

```mermaid
flowchart TD
    A["1. Social Engineering<br/>Fake Job Posting & Coding Test"] --> B["2. Initial Execution บนเครื่องนักพัฒนา<br/>(ซ่อนใน Hidden VS Code Task)"]
    B --> C["OmniStealer (Python)<br/>ขโมย Browser/Wallet/Git/SSH/Cloud/Publish Keys"]
    B --> D["DEV#POPPER RAT (Node.js)<br/>ฝังตัวผ่าน VS Code, Cursor & Discord"]
    B --> E["NullReceiver Loader<br/>อ่าน ETH Wallet -> ดึง C2 IP จาก Empty Transfer"]
    E --> F["Next-Stage Payloads<br/>JSONBin.io / JSONHosting / Pinata (IPFS)"]
    C --> G["3. Supply Chain Compromise<br/>สวมรอย Developer Push โค้ด + Rewrite Commit History"]
    G --> H["4. Mass Propagation<br/>GitHub (Public/Private), Gitea, npm, PyPI, Packagist, Go Mirror, Browser Ext"]
```

### 1.1 องค์ประกอบมัลแวร์ทั้ง 3 ส่วนในแคมเปญ
1. **`OmniStealer` (Python Cross-Platform InfoStealer):**
   - มีการอัปเดตขยายเป้าหมายอย่างต่อเนื่อง ทำหน้าที่กวาดข้อมูลสำคัญทั้งหมดจากเครื่องนักพัฒนา ได้แก่ ข้อมูลล็อกอินบน Browser, กระเป๋าเงินดิจิทัล (`Crypto Wallets`), `Password Managers`, `Git Credentials`, `SSH Keys`, `Cloud Access Tokens` และ **`Package Publishing Keys`**
2. **`DEV#POPPER` (Node.js Remote Access Trojan - RAT):**
   - ควบคุมเครื่องจากระยะไกลและสร้างกลไกฝังตัวถาวรข้ามการรีบูต (`Persistence`) ผ่านเครื่องมือที่นักพัฒนาเปิดใช้งานทุกวัน ได้แก่ **`VS Code`**, **`Cursor`** (ซ่อนคำสั่งรันอัตโนมัติใน `.vscode/tasks.json` เช่น Hidden VS Code Task) และ **`Discord`** ทันทีที่นักพัฒนาเปิด IDE โทรจันจะถูกปลุกขึ้นมาทำงานด้วยสิทธิ์ของนักพัฒนาโดยตรงและข้ามผ่าน 2FA ด้วยการขโมย Session/Token สดจากเครื่อง
3. **`NullReceiver` (Ethereum Blockchain C2 Loader — พบครั้งแรกใน GitHub-hosted Project):**
   - **กลไก EtherHiding / Blockchain C2:** ตัว Loader จะอ่าน `Ethereum Wallet Address` ที่ถูก Hardcode ไว้ -> ดึงข้อมูลธุรกรรม (`Transaction`) ล่าสุดบนเครือข่าย Ethereum -> สกัดค่า **`C2 IP Address`** ออกมาจากฟิลด์ **`Recipient Address`** ของธุรกรรมโอนเปล่า (`Empty Transfer`)
   - **ความคงทนต่อการ Takedown:** เนื่องจากข้อมูลบน Blockchain เป็นแบบกระจายศูนย์และแก้ไขไม่ได้ (`Immutable`) การประสานงานผู้ให้บริการ DNS หรือ Hosting เพื่อสั่งปิด C2 แบบดั้งเดิมจึงไร้ผล และเมื่อผู้โจมตีต้องการย้ายเซิร์ฟเวอร์ C2 ก็เพียงส่งธุรกรรม ETH รายการใหม่ ทำให้ Loader ทั่วโลกอัปเดตพิกัด C2 ใหม่อัตโนมัติทันที
   - **แหล่งพัก Payload ลำดับถัดไป (`Next-Stage Hosting`):** ฝาก Payload ไว้บนบริการที่ลบออกได้ยากมาก ได้แก่ `JSONBin.io`, `JSONHosting` และ **`Pinata` (`IPFS`)**

### 1.2 ผลกระทบระดับวิกฤตต่อ Supply Chain
- **นักพัฒนาติดเชื้อเพียง 1 คน = กุญแจสู่ผู้ใช้ปลายทางนับแสนราย:** ผู้โจมตีได้ทั้ง Git Credentials, SSH Keys, Cloud Keys และสิทธิ์ Publish แพ็กเกจครบชุด จึงสามารถสวมรอยเป็นนักพัฒนาตัวจริงเข้าไป Push มัลแวร์ลงใน `GitHub Repository` (ทั้ง Public และ Private), `Gitea (Self-hosted)`, `npm`, `PyPI`, `Packagist`, `Go Module Mirror` และ `Browser Extensions`
- **การพรางร่องรอยใน Git (`Commit History Rewrite`):** ผู้โจมตีทำการเขียนทับประวัติ Commit ทำให้เพื่อนร่วมทีมตรวจสอบไม่เห็นจังหวะที่มีการแอบแทรกโค้ดอันตรายลงไป

---

## 2. การทำ Hardening สำหรับ `VS Code` & `Cursor` และการปกป้อง CI/CD Repository

### 2.1 แนวทางล็อกความปลอดภัย IDE (`VS Code` และ `Cursor`) 5 ชั้น
1. **บังคับใช้ `Workspace Trust` อย่างเคร่งครัด:**
   - เปิด `Settings` (`Ctrl+,` หรือ `Cmd+,`) ค้นหา `Security: Workspace Trust` และยืนยันว่าติ๊กเปิดใช้งาน (`Enable`) เสมอ
   - **ข้อห้ามเด็ดขาด:** ห้ามตั้งค่า Trust โฟลเดอร์ระดับกว้าง เช่น `C:\`, `D:\` หรือโฟลเดอร์ `Downloads` เมื่อต้องเปิดดูซอร์สโค้ดจากแหล่งภายนอกหรือแบบทดสอบสมัครงาน ต้องเปิดใน **`Restricted Mode` (`Trust Workspace = No`)** เสมอเพื่อระงับการทำงานของ Tasks และสคริปต์อัตโนมัติทั้งหมด
2. **ตรวจสอบไฟล์ซ่อนใน `.vscode` และ `.cursor` ก่อนรันโปรเจกต์:**
   - ตรวจไฟล์ `tasks.json` มองหาการตั้งค่ารันอัตโนมัติทันทีที่เปิดโฟลเดอร์ เช่น `"runOptions": {"runOn": "folderOpen"}` หรือคำสั่งที่แอบเรียก `PowerShell`, `Node.js`, `Python` แบบซ่อนหน้าต่าง
   - ตรวจไฟล์ `settings.json` และ `launch.json` ว่ามีการแก้ไข Terminal Executable Path ให้ชี้ไปรันไบนารีมัลแวร์แทน Shell มาตรฐานของระบบหรือไม่
3. **ควบคุมการติดตั้ง `Extensions` อย่างรัดกุม:**
   - ถอนการติดตั้ง Extension ที่ไม่ได้ใช้งานหรือมาจากผู้พัฒนาที่ไม่ใช่ `Verified Publishers`
   - เฝ้าระวังการแอบรันคำสั่งติดตั้งส่วนขยายแบบเงียบผ่าน CLI (`code --install-extension <malware>`) ด้วยการตรวจแท็บ Installed Extensions เป็นระยะและตั้งกฎ EDR จับตา Child Process ของ IDE
4. **ระวังการแพร่กระจายข้ามเครื่องผ่าน `Settings Sync`:**
   - หากเครื่องใดเครื่องหนึ่งถูกเจาะ มัลแวร์อาจแทรก `tasks.json` หรือ Extension อันตรายแล้วซิงค์ข้ามไปติดคอมพิวเตอร์เครื่องอื่นของนักพัฒนาคนเดียวกัน หากสงสัยว่าถูกคุกคามให้สั่ง **`Turn off Settings Sync`** ทันทีจนกว่าจะล้างระบบเสร็จ
5. **ปกป้อง Credentials ด้วย Hardware Security:**
   - ย้ายการเก็บ Access Token และ SSH Keys จากไฟล์ Plaintext ไปอยู่ใน `Secret Manager` ที่เข้ารหัสระดับฮาร์ดแวร์ และบังคับใช้ **`FIDO2 Hardware Security Key`** สำหรับทุกระบบที่เกี่ยวข้องกับ Git และ CI/CD

### 2.2 การป้องกันระดับ Repository & CI/CD และการตอบสนองเบื้องต้นเมื่อสงสัยว่าติดเชื้อ
- **บังคับ `Require Signed Commits` (`GPG` / `SSH`) + เปิด `Vigilant Mode` บน GitHub:** หากผู้โจมตีแอบ Push โค้ดหรือทำ `Commit History Rewrite` ลายเซ็นดิจิทัลจะไม่ถูกต้องและระบบจะขึ้นป้ายเตือนทันที
- **ยกเลิก `Long-lived Publishing Keys` เปลี่ยนไปใช้ `OIDC` (`Short-lived Tokens`):** เปลี่ยนการ Publish แพ็กเกจขึ้น `npm` หรือ `PyPI` ไปใช้ `OpenID Connect (OIDC)` ที่ผูกกับ GitHub Actions ออก Token อายุสั้นชั่วคราวแทนการเก็บคีย์ถาวรไว้บนเครื่องนักพัฒนา
- **ตรวจสอบพฤติกรรมเครือข่ายของ Build System:** มอนิเตอร์ Egress Traffic จากระบบ CI/CD (โดยเฉพาะทราฟฟิกที่วิ่งไปหา Blockchain RPC) หากพบการเชื่อมต่อไปยัง IP/Domain แปลกปลอมระหว่าง Build ให้สั่ง `Suspend` การ Publish ทันที
- **มาตรการฉุกเฉินเมื่อพบเครื่องต้องสงสัย:** หมุนเปลี่ยน (`Rotate` & `Revoke`) `GitHub Token`, `SSH Key`, `Package Publishing Key` และ `Cloud Access Key` ทันที พร้อมไล่ตรวจ `Recent Commits` ในทุก Repository ที่นักพัฒนาคนนั้นมีสิทธิ์ Push

---

## 3. สถาปัตยกรรม Ephemeral Sandbox & Hardened Container สำหรับรัน Untrusted Code

> **กฎเหล็กสำหรับนักพัฒนา:** ห้ามรันโค้ดจากประกาศรับสมัครงาน (`Coding Test`) หรือโปรเจกต์ที่ไม่น่าเชื่อถือบนเครื่องทำงานหลัก (`Host OS`) โดยตรง และ **ห้ามทำ Volume Mount โฟลเดอร์เก็บความลับ** (เช่น `C:\Users\<User>\.ssh` หรือโฟลเดอร์เก็บ API Keys) เข้าไปใน Sandbox หรือ Container โดยเด็ดขาด

### 3.1 การแยกส่วนระดับ OS ด้วย `Windows Sandbox` (`.wsb`)
เปิดฟีเจอร์ใน `Turn Windows features on or off` > ติ๊ก **`Windows Sandbox`** (ต้องเปิด Virtualization ใน BIOS และใช้ Windows Pro/Enterprise/Education) แล้วสร้างไฟล์ **`SecureTest.wsb`** เพื่อตัดเครือข่าย ปิด GPU และแมปโฟลเดอร์โค้ดแบบอ่านอย่างเดียว (`Read-Only`):

```xml
<Configuration>
  <!-- ปิดการเข้าถึงการ์ดจอเพื่อป้องกัน GPU-based Exploits -->
  <vGPU>Disable</vGPU>
  <!-- ปิดระบบเครือข่าย ป้องกันการส่งข้อมูลกลับไปยัง C2 Server หรือ Ethereum RPC -->
  <Networking>Disable</Networking>
  <!-- กำหนดโฟลเดอร์ที่อนุญาตให้ Sandbox มองเห็นแบบ Read-Only เท่านั้น -->
  <MappedFolders>
    <MappedFolder>
      <HostFolder>C:\Path\To\UntrustedCode</HostFolder>
      <SandboxFolder>C:\Users\WDAGUtilityAccount\Desktop\UntrustedCode</SandboxFolder>
      <ReadOnly>true</ReadOnly>
    </MappedFolder>
  </MappedFolders>
  <AudioInput>Disable</AudioInput>
  <VideoInput>Disable</VideoInput>
</Configuration>
```
- **การใช้งาน:** ดับเบิลคลิกไฟล์ `SecureTest.wsb` เพื่อเปิด VM ชั่วคราว เมื่อตรวจสอบเสร็จให้กดปิดหน้าต่าง (`X`) ข้อมูลและมัลแวร์ทั้งหมดใน Sandbox จะถูกทำลายทิ้งอย่างถาวร *(หมายเหตุ: หากจำเป็นต้องทำ Dynamic Analysis ที่ต้องเปิดใช้อินเทอร์เน็ตหรือใช้เครื่องมือวิเคราะห์เฉพาะทาง ให้สร้าง Full VM บน `Hyper-V` หรือ `VMware` ที่ตัดแยกเครือข่ายและถ่าย `Snapshot` ไว้เพื่อสั่ง `Revert` กลับหลังวิเคราะห์เสร็จ)*

### 3.2 การตั้งค่า `Hardened Dev Container` สำหรับอ่านและดีบักโค้ดใน VS Code / Cursor
สร้างไฟล์ `.devcontainer/devcontainer.json` เพื่อครอบโปรเจกต์ด้วย Security Flags เข้มงวด:

```json
{
  "name": "Hardened Sandbox",
  "image": "mcr.microsoft.com/devcontainers/python:3.11",
  "runArgs": [
    "--cap-drop=ALL",
    "--security-opt=no-new-privileges:true",
    "--network=none",
    "--pids-limit=100",
    "--memory=1g",
    "--cpus=1.0"
  ],
  "customizations": {
    "vscode": {
      "settings": {
        "telemetry.telemetryLevel": "off"
      },
      "extensions": []
    }
  },
  "remoteUser": "vscode"
}
```

### 3.3 การรันและทำลายสภาพแวดล้อม Linux ชั่วคราว (`Docker` vs `WSL2`)
- **วิธีที่แนะนำสูงสุด (Docker Auto-Remove Air-Gapped Container):**
  ```powershell
  docker run --rm -it --network none -v C:\Path\To\UntrustedCode:/sandbox:ro ubuntu:latest /bin/bash
  ```
- **ทางเลือกกรณีต้องการสภาพแวดล้อมใกล้เคียง Linux OS เต็มรูปแบบ (`WSL2 Ephemeral Instance`):**
  ```powershell
  # 1. สร้างและนำเข้า RootFS ชั่วคราว
  wsl --import TempLinux C:\Temp\WSL-Sandbox C:\Path\To\ubuntu-rootfs.tar

  # 2. เข้าใช้งาน
  wsl -d TempLinux

  # 3. ทำลายทิ้งอย่างหมดจดทันทีเมื่อใช้งานเสร็จ
  wsl --unregister TempLinux
  ```
  > **ข้อควรระวังเชิงสถาปัตยกรรมของ WSL2:** ค่าเริ่มต้นของ WSL2 แชร์ `Localhost` และใช้ Network NAT ร่วมกับ Windows ทำให้มัลแวร์สแกนเห็นเซอร์วิสบน Host ได้ อีกทั้งทั้ง Docker มาตรฐาน (`runc`) และ WSL2 แชร์ Linux Kernel จึงมีความเสี่ยงต่อช่องโหว่ `Container Escape` หากโค้ดมี Kernel Exploit

### 3.4 ขั้นสุดยอดของการป้องกัน `Container Escape` ด้วย `gVisor` (`runsc`) & Defense-in-Depth
เมื่อต้องวิเคราะห์โค้ดที่มีความเสี่ยงสูงมาก ควรยกระดับ Runtime จาก `runc` มาตรฐานไปใช้ **`gVisor` (`runsc`)** (User-space Kernel คั่นกลางดักและกรอง Syscall ก่อนถึง Host Kernel) หรือ **`Kata Containers`** (Lightweight MicroVM แยกระดับ Hardware) ร่วมกับ `Rootless Docker`, `Seccomp Profile` (บล็อก Syscall อันตราย เช่น `ptrace`, `unshare`, `mount`, `bpf`), `AppArmor`/`SELinux` และการใช้ Base Image ขนาดเล็กอย่าง `alpine:latest` เพื่อลดเครื่องมือ Living-off-the-Land:

```bash
docker run --rm -it \
  --runtime=runsc \
  --network none \
  --cap-drop=ALL \
  --security-opt="no-new-privileges=true" \
  --read-only \
  --tmpfs /tmp:rw,nosuid,nodev,noexec,size=64m \
  --pids-limit 50 \
  --cpus="0.5" \
  --memory="512m" \
  -u 4000:4000 \
  -v C:\Path\To\UntrustedCode:/sandbox:ro \
  alpine:latest /bin/sh
```
- `--runtime=runsc`: บังคับรันผ่าน User-space Kernel ของ `gVisor` ตัดการเข้าถึง Host Kernel โดยตรง
- `--network none`: ตัดขาดเครือข่าย 100% (`Air-gapped`) สกัดทั้งการโหลด Payload เพิ่มและการติดต่อ C2
- `--cap-drop=ALL` & `--security-opt="no-new-privileges=true"`: ริบสิทธิ์ Linux Capabilities ทั้งหมดและห้ามยกระดับสิทธิ์ผ่าน `setuid`/`setgid`
- `--read-only` & `--tmpfs /tmp:rw,nosuid,nodev,noexec,size=64m`: ล็อก Root Filesystem ห้ามเขียนทับ และอนุญาตให้เขียนไฟล์ชั่วคราวบน RAM (`/tmp` ไม่เกิน 64MB) โดยติดแฟล็ก **`noexec`** ห้ามสั่งรันไฟล์ไบนารี/สคริปต์จาก `/tmp` เด็ดขาด
- `--pids-limit 50`, `--cpus="0.5"`, `--memory="512m"`: ป้องกันการโจมตีแบบ Fork Bomb หรือสูบทรัพยากรเครื่องหลัก
- `-u 4000:4000`: รันภายใต้ UID/GID ธรรมดาที่ไม่มีสิทธิ์ใดๆ ในระบบ

---

## 4. การตั้งค่า Zero Trust Network Filtering และดักจับ `NullReceiver` ด้วย Windows Firewall & Sysmon

### 4.1 การสกัดกั้นทราฟฟิก `Web3 RPC` และตั้งค่า Windows Firewall แบบ `Default Deny Outbound`
แม้ `NullReceiver` จะซ่อนพิกัด C2 ไว้บน Ethereum Blockchain แต่ตัว Loader บนเครื่องเหยื่อยังจำเป็นต้องเชื่อมต่อออกไปถามข้อมูลธุรกรรมผ่าน **Web3 / Blockchain RPC Nodes** (เช่น `Infura`, `Alchemy`, `Cloudflare Web3`) ทีม Network จึงสามารถบล็อกหรือตั้ง Alert ทราฟฟิกขาออกที่วิ่งไปยัง RPC Endpoints เหล่านี้จากโซนเครื่องนักพัฒนาได้ทันที

**ขั้นตอนตั้งค่า Windows Defender Firewall แบบ Zero Trust (Block All Outbound ยกเว้น Whitelist):**
1. **เปิดใช้งาน Firewall Drop Logging:**
   - กด `Win + R` พิมพ์ `wf.msc` เพื่อเปิด *Windows Defender Firewall with Advanced Security*
   - คลิกขวาที่ชื่อเมนูบนซ้ายสุด เลือก `Properties` -> ในแท็บ `Domain`, `Private` และ `Public Profile` ส่วน `Logging` กด `Customize` -> เปลี่ยน **`Log dropped packets`** เป็น **`Yes`**
   - *ไฟล์ Log ที่ใช้ทำ Threat Hunting:* `%systemroot%\system32\LogFiles\Firewall\pfirewall.log`
2. **สร้างกฎ Whitelist เฉพาะเครื่องมือพัฒนาที่จำเป็น:**
   - คลิก `Outbound Rules` -> `New Rule...` -> เลือก `Program` -> ระบุ Path ของโปรแกรมที่อนุญาต (เช่น `%ProgramFiles%\Git\bin\git.exe` หรือ IDE ที่จำเป็น) -> เลือก `Allow the connection` -> ตั้งชื่อกฎให้ชัดเจน
3. **บังคับใช้นโยบาย `Block All Outbound`:**
   - เปิด `Properties` อีกครั้ง ในทั้ง 3 แท็บ (`Domain`, `Private`, `Public Profile`) เปลี่ยนค่า **`Outbound connections`** จาก `Allow (default)` เป็น **`Block`** แล้วกด `Apply` (โปรแกรมหรือมัลแวร์ใดที่ไม่อยู่ใน Whitelist จะถูกตัดการเชื่อมต่อออกอินเทอร์เน็ตทันทีและถูกบันทึก IP/Port ปลายทางลง `pfirewall.log`)

### 4.2 การติดตั้งและตั้งค่า `Sysmon` ดักจับ Outbound Network (`Event ID 3`) และ DNS Query (`Event ID 22`)
`Sysmon` (Microsoft Sysinternals) ช่วยระบุได้ถึงระดับไฟล์ `.exe` ต้นทางและ `CommandLine` ที่พยายามส่งข้อมูลออกไปยัง C2 หรือทำ DNS Resolution

1. **เตรียมไฟล์ `C:\Sysmon\config.xml` (ครอบคลุมทั้ง Event ID 3 และ Event ID 22):**
   ```xml
   <Sysmon schemaversion="4.82">
     <EventFiltering>
       <!-- 1. ดักจับ Network Traffic ขาออกทั้งหมด (Event ID 3) -->
       <NetworkConnect onmatch="exclude">
         <!-- (ทางเลือก) ยกเว้น Process ที่ปลอดภัยและมี Traffic เยอะเพื่อลด Noise -->
         <!-- <Image condition="end with">chrome.exe</Image> -->
       </NetworkConnect>

       <!-- 2. ดักจับ DNS Query ทั้งหมดเพื่อล่า C2 Domain / DGA / RPC Endpoints (Event ID 22) -->
       <DnsQuery onmatch="exclude">
         <!-- (ทางเลือก) ยกเว้น Domain ระบบที่ปลอดภัย -->
         <!-- <QueryName condition="end with">.microsoft.com</QueryName> -->
         <!-- <QueryName condition="end with">.windowsupdate.com</QueryName> -->
       </DnsQuery>
     </EventFiltering>
   </Sysmon>
   ```
2. **คำสั่งติดตั้งและอัปเดตกฎแบบ On-the-fly (รันใน PowerShell สิทธิ์ Admin):**
   ```powershell
   cd C:\Sysmon
   # ติดตั้งครั้งแรกพร้อมโหลด Config
   .\Sysmon64.exe -accepteula -i config.xml

   # อัปเดต Config ใหม่ในภายหลังโดยไม่ต้องลงโปรแกรมใหม่
   .\Sysmon64.exe -c config.xml
   ```
3. **การตรวจสอบ Log บนเครื่อง:** เปิด `eventvwr.msc` -> `Applications and Services Logs` -> `Microsoft` -> `Windows` -> `Sysmon` -> `Operational` -> กรอง (`Filter Current Log...`) ด้วย Event ID **`3`** (ดู `Image`, `DestinationIp`, `DestinationPort`, `User`) และ **`22`** (ดู `QueryName`, `QueryResults`, `Image`)

---

## 5. ระบบตรวจจับอัตโนมัติบน `Wazuh SIEM` + `YARA Real-Time Process Memory Scan`

### 5.1 เชื่อมต่อ Sysmon & Real-Time FIM จากเครื่องนักพัฒนาเข้าสู่ `Wazuh`
แก้ไขไฟล์ `C:\Program Files (x86)\ossec-agent\ossec.conf` บนเครื่องนักพัฒนา (สิทธิ์ Administrator) เพื่อส่งทั้ง Sysmon Event Channel และเฝ้าระวังการวางยาในโฟลเดอร์ `.vscode`:

```xml
<!-- 1. ดึง Log จาก Sysmon Operational Channel -->
<localfile>
  <location>Microsoft-Windows-Sysmon/Operational</location>
  <log_format>eventchannel</log_format>
</localfile>

<!-- 2. เปิด Real-time FIM เฝ้าระวังโฟลเดอร์ตั้งค่า IDE ของนักพัฒนา (ในบล็อก <syscheck>) -->
<directories check_all="yes" realtime="yes">C:\Users\*\Desktop\Projects\*\.vscode</directories>
```

รีสตาร์ทเซอร์วิสบนเครื่องนักพัฒนาด้วย PowerShell (Admin):
```powershell
Restart-Service WazuhSvc
```

### 5.2 กฎตรวจจับ C2 DNS และพฤติกรรม `DEV#POPPER` บน `Wazuh Manager`
เพิ่มกฎต่อไปนี้ลงในไฟล์ `/var/ossec/etc/rules/local_rules.xml` บน Wazuh Server:

```xml
<!-- กฎดักจับ DNS Query (Sysmon Event ID 22) ที่วิ่งไปยัง C2 Domain ต้องสงสัย -->
<group name="sysmon, custom_c2_alert,">
  <rule id="100001" level="12">
    <if_group>sysmon_event_22</if_group>
    <match>malicious-c2-domain.com|suspicious-api.xyz</match>
    <description>CRITICAL: Sysmon detected DNS query to known C2 Domain!</description>
  </rule>
</group>

<!-- กฎดักจับพฤติกรรมการรันและฝังตัวของโทรจัน DEV#POPPER -->
<group name="sysmon, syscheck, devpopper_detect,">
  <!-- 1. ดักจับ Process Creation (Sysmon Event ID 1): IDE หรือ Discord แอบรัน Node.js/Python ด้วยพารามิเตอร์ซ่อนเร้น -->
  <rule id="100005" level="12">
    <if_sid>61603</if_sid>
    <field name="win.eventdata.parentImage">(?i)(Code\.exe|Cursor\.exe|Discord\.exe)</field>
    <field name="win.eventdata.image">(?i)(node\.exe|python\.exe)</field>
    <field name="win.eventdata.commandLine">(?i)(\.vscode|tasks\.json|--hidden|-e\s|base64|wscript)</field>
    <description>CRITICAL: DEV#POPPER Behavior - Suspicious Node.js executed by IDE/Discord</description>
  </rule>

  <!-- 2. ดักจับ File Integrity: มีการสร้างหรือแก้ไขไฟล์ tasks.json ใน .vscode หรือโฟลเดอร์ .cursor -->
  <rule id="100006" level="12">
    <if_group>syscheck</if_group>
    <field name="syscheck.path">(?i)(\.vscode[\\/]tasks\.json|\.cursor[\\/])</field>
    <match>added|modified</match>
    <description>CRITICAL: DEV#POPPER Persistence - Workspace configuration poisoned</description>
  </rule>
</group>
```
- **โหลดกฎและทดสอบ:** รัน `systemctl restart wazuh-manager` บน Server แล้วทดสอบเปิด Terminal ใน VS Code บนเครื่องนักพัฒนารัน `node -e "console.log('Testing alert');" --hidden` จะต้องเกิด Alert Level 12 (`Rule 100005`) บนหน้าจอ Wazuh Dashboard ทันที

### 5.3 การผสาน `Wazuh Active Response` + `YARA` สแกนหา `OmniStealer` ในหน่วยความจำ (`Process Memory`) แบบ Real-Time
เมื่อ `Rule 100005` ตรวจพบโปรเซสต้องสงสัย เราสามารถสั่งให้ Wazuh Agent ดึงค่า `Process ID (PID)` จาก Sysmon Event ID 1 ไปสั่ง `yara64.exe` สแกนหน่วยความจำ (`RAM`) ของโปรเซสนั้นทันทีแม้เป็นมัลแวร์แบบ Fileless หรือ In-memory:

#### ขั้นตอนที่ 1: สร้างไฟล์ YARA Signature บนเครื่องปลายทาง (`C:\YARA\rules\omni_stealer.yar`)
```yara
rule OmniStealer_Memory {
    meta:
        description = "Detect OmniStealer in Process Memory"
    strings:
        $str1 = "OmniStealer" ascii wide nocase
        $str2 = "passwords.txt" ascii wide
        $str3 = "Login Data" ascii wide
        $hex_pattern = { 4F 6D 6E 69 53 74 65 61 6C 65 72 }
    condition:
        any of them
}
```
*(ทดสอบความถูกต้องของ Syntax ด้วยคำสั่ง `C:\YARA\yara64.exe C:\YARA\rules\omni_stealer.yar`)*

#### ขั้นตอนที่ 2: สร้างสคริปต์ PowerShell Active Response บนเครื่องปลายทาง
บันทึกไฟล์ไว้ที่ `C:\Program Files (x86)\ossec-agent\active-response\bin\yara_mem_scan.ps1`:

```powershell
# รับค่า JSON Alert จาก stdin ที่ Wazuh ส่งมาให้
$inputJson = Read-Host
$alert = $inputJson | ConvertFrom-Json

# ดึงค่า Process ID (PID) ออกมาจาก Sysmon Event ID 1
$targetPid = $alert.parameters.alert.data.win.eventdata.processId

if ($targetPid) {
    $yaraExe = "C:\YARA\yara64.exe"
    $rule = "C:\YARA\rules\omni_stealer.yar"

    # สั่ง YARA สแกน Memory ของ PID เป้าหมายโดยตรง
    $result = &$yaraExe $rule $targetPid

    # หากพบ Signature ตรงกัน ให้บันทึกเข้า active-responses.log เพื่อส่งกลับขึ้น Wazuh Server
    if ($result) {
        $logMsg = "YARA-MEM-ALERT: OmniStealer detected in memory of PID $targetPid"
        Add-Content -Path "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log" -Value $logMsg
    }
}
```

#### ขั้นตอนที่ 3: ผูก Active Response บน `Wazuh Manager` (`/var/ossec/etc/ossec.conf`)
```xml
<command>
  <name>yara_mem_scan</name>
  <executable>powershell.exe</executable>
  <extra_args>-ExecutionPolicy Bypass -File "active-response\bin\yara_mem_scan.ps1"</extra_args>
  <timeout_allowed>no</timeout_allowed>
</command>

<active-response>
  <command>yara_mem_scan</command>
  <location>local</location>
  <!-- ทริกเกอร์สแกน RAM ทันทีเมื่อเกิด Rule 100005 (IDE/Discord สั่งรัน Node.js/Python ผิดปกติ) -->
  <rules_id>100005</rules_id>
</active-response>
```

#### ขั้นตอนที่ 4: สร้างกฎยกระดับความรุนแรงสูงสุด (`Level 14`) เมื่อพบ `OmniStealer` ใน RAM
เพิ่มลงใน `/var/ossec/etc/rules/local_rules.xml` บน Wazuh Manager แล้วรัน `systemctl restart wazuh-manager`:

```xml
<group name="yara, memory_scan,">
  <rule id="100010" level="14">
    <decoded_as>ossec</decoded_as>
    <match>YARA-MEM-ALERT: OmniStealer detected</match>
    <description>CRITICAL: YARA detected OmniStealer Signature in Process Memory!</description>
    <mitre>
      <id>T1055</id> <!-- Process Injection -->
    </mitre>
  </rule>
</group>
```

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/01 - APT Groups/เจาะลึกกลุ่ม APT CyberAv3ngers (IRGC) - การโจมตีระบบน้ำ-พลังงาน OT-ICS, Purdue Firewall & IR Playbook.md | Tags: apt, cyberav3ngers, ics, irgc, ot-security, plc, purdue-model, scada, suricata | โยงถึง: -]

# 🌍 เจาะลึกกลุ่ม APT `CyberAv3ngers` (IRGC): การโจมตีระบบน้ำ-พลังงาน OT/ICS, กฎ Purdue Firewall & Safety-First IR Playbook

---

## 1. วิวัฒนาการภัยคุกคามและกลยุทธ์ Operational Deception

รายงานร่วมจาก **Unit 42 (Palo Alto Networks)** และ **Siemens ProductCERT** ชี้ให้เห็นจุดเปลี่ยนสำคัญของกลุ่ม **CyberAv3ngers** (เชื่อมโยงกับ IRGC ของอิหร่าน) ในการโจมตีโครงสร้างพื้นฐานสำคัญ (**ระบบผลิตน้ำประปา/บำบัดน้ำเสีย และระบบพลังงาน**):

- **จาก Defacement (2023) สู่ Multi-Vendor Industrial Workbench (2026):** ผู้โจมตีเช่า VPS เตรียม Master VM ที่ติดตั้งชุดซอฟต์แวร์ **Legitimate Engineering Workstation (EWS)** ของแท้จากหลายผู้ผลิตไว้ล่วงหน้า เพื่อพร้อมเจาะและแก้โปรแกรม PLC ข้ามค่ายได้ทันทีที่พบพอร์ตเปิดออกอินเทอร์เน็ต
- **Living-off-the-Land ในโลก OT + Manipulation of View:**
  - ไม่ใช้ช่องโหว่ Zero-Day แต่อาศัยพอร์ตอุตสาหกรรมที่เปิดออกเน็ตโดยตรง แล้วส่งคำสั่งแก้ไข PLC Logic / ลบ Add-On Instructions (AOIs) / ปิด Safety Interlock
  - **อันตรายสูงสุด:** ปลอมแปลงค่าที่แสดงบนหน้าจอ **HMI / SCADA Dashboard** ให้เจ้าหน้าที่หน้าห้องควบคุมเห็นว่า *"ทุกอย่างปกติ"* ทั้งที่กระบวนการผลิตจริงกำลังอยู่ในสภาวะอันตราย!

### พอร์ตและโปรโตคอลอุตสาหกรรมเป้าหมาย (MITRE ATT&CK for ICS)
| โปรโตคอล / บริการ | พอร์ตหลัก | ยุทธวิธีและพฤติกรรมที่ต้องเฝ้าระวัง |
| :--- | :---: | :--- |
| **EtherNet/IP (CIP)** | `TCP 44818` | สอบถามข้อมูลอุปกรณ์และส่งคำสั่งควบคุม `CIP SendRRData (0x006f)` |
| **ISO-TSAP (Siemens S7comm)** | `TCP 102` | ดึงหรือเขียนทับ PLC Logic (`Request Download 0x1a`) หรือสั่ง `PLC Stop (0x29)` |
| **OPC-UA & SCADA Gateway** | `TCP 4840`, `8088` | เข้าถึงข้อมูลกระบวนการผลิตและแทรกแซงการแสดงผลบนหน้าจอ HMI/SCADA |

---

## 2. สถาปัตยกรรมป้องกัน: Purdue Model 4 โซน, กฎ Firewall & สวิตช์กายภาพ

1. **เกราะฮาร์ดแวร์ที่ทำได้ทันที:** บิดกุญแจหรือสวิตช์กายภาพบนตัวเครื่อง PLC ไปที่โหมด **`RUN`** (แทน `REMOTE`) เพื่อล็อกไม่ให้เขียนทับ Logic จากระยะไกลได้ในระดับฮาร์ดแวร์!
2. **แยกเครือข่ายตาม Purdue Model (Default Deny):**
   - **Zone 1 (IT / Internet, Level 4–5)** ➔ ห้ามคุยตรงกับ OT เด็ดขาด
   - **Zone 2 (Industrial DMZ / IDMZ, Level 3.5)** ➔ วาง Jump Server / PAW ที่บังคับ MFA & Session Recording
   - **Zone 3 (OT Supervisory, Level 3)** ➔ วาง SCADA, HMI และ Engineering Workstation (`EWS`)
   - **Zone 4 (Control & Field, Level 1–2)** ➔ วาง PLC, RTU และ Safety Instrumented Systems (`SIS`)

### ตารางกฎ Firewall พื้นฐาน (Baseline Allowlist)
| ลำดับ | ต้นทาง (Source) | ปลายทาง (Destination) | พอร์ต / โปรโตคอล | Action | วัตถุประสงค์ |
| :---: | :--- | :--- | :--- | :---: | :--- |
| **1** | `Any (Internet / IT)` | `OT / PLC Zone` | `Any` | **DENY** | บล็อกการเข้าถึง PLC จากภายนอกทั้งหมด |
| **2** | `Authorized Admin` | `IDMZ (Jump / PAW)` | `TCP 443 / VPN (MFA)` | **ALLOW** | เข้า Jump Server ผ่าน VPN + MFA เท่านั้น |
| **3** | `IDMZ (Jump / PAW)` | `OT Supervisory (EWS)` | `TCP 3389 / SSH` | **ALLOW** | เข้าเครื่อง EWS เฉพาะช่วงซ่อมบำรุง |
| **4** | `EWS (Fixed IP)` | `Control Zone (PLC)` | `TCP 44818, 102` | **ALLOW** | อนุญาตเฉพาะเครื่อง EWS ตัวจริงแก้ Logic ได้ |
| **5** | `SCADA / HMI` | `Control Zone (PLC)` | `TCP 4840, 8088` | **ALLOW** | อ่านค่าสถานะ (เปิด DPI คุม Read/Write) |
| **6** | `Control Zone (PLC)` | `Any (Internet / IT)` | `Any` | **DENY** | ห้าม PLC ต่อออกอินเทอร์เน็ต (กัน Reverse Shell/C2) |

---

## 3. กฎตรวจจับ Suricata (Passive TAP/SPAN เท่านั้น!) & Sigma Out-of-Hours

> [!warning] ห้ามวางเซ็นเซอร์ IPS แบบ Inline ขวางหน้า PLC!
> ต้องต่อ Suricata ผ่านพอร์ต **SPAN / Network TAP แบบ Passive** เท่านั้น เพื่อป้องกัน Latency กระทบระบบควบคุมเครื่องจักร

```yaml
title: Unauthorized or Out-of-Hours PLC Engineering Connection
id: 8f3a1c2e-4b7d-4e9a-9c1f-2a5b6c7d8e9f
status: experimental
logsource:
    category: firewall
detection:
    selection_plc_ports:
        dst_port: [44818, 102, 4840, 8088]
    filter_authorized_ews:
        src_ip:
            - '10.20.30.10'
            - '10.20.30.11'
    condition: selection_plc_ports and not filter_authorized_ews
level: high
tags:
    - attack.ics.t0855
    - attack.ics.t0843
```

---

## 4. Safety-First Incident Response Playbook (ประสานงาน SOC + OT Engineer)

> **กฎเหล็กสูงสุด: ความปลอดภัยทางกายภาพและชีวิตมาก่อน (Safety First)!** ทีม SOC **ห้ามสั่งบล็อกพอร์ตภายในหรือรีบูต PLC เองโดยพลการ**

1. **Triage & Out-of-Band Alert (0–15 นาที):** SOC เทียบ Alert กับใบขอซ่อมบำรุง (`Change Request`) หากไม่มีใบอนุมัติ ให้โทรแจ้ง **OT Engineer หน้างานทันที** ผ่านโทรศัพท์/วิทยุสื่อสาร
2. **Physical Verification (ต้านทานการหลอกหน้าจอ HMI):** OT Engineer เดินไปดูค่าแรงดัน อุณหภูมิ หรือระดับน้ำจาก **เกจวัดกายภาพ (`Physical Gauge` / `Independent Sensor`)** หน้าเครื่องจักรจริงเทียบกับจอ HMI และตรวจความพร้อมของระบบควบคุมมือ (Manual Override)
3. **Containment ที่ขอบเครือข่าย:** SOC ตัด Session ที่ขอบ `IDMZ / Firewall` ขาเข้าจากภายนอก ส่วน OT Engineer บิดสวิตช์กายภาพบน PLC เป็น **`RUN`**
4. **Forensics & Golden Backup Recovery:** ใช้ Clean EWS ดึงโปรแกรมปัจจุบันออกจาก PLC มาเปรียบเทียบ Hash/Logic กับ **Golden Backup** เมื่อกระบวนการผลิตอยู่ในจังหวะปลอดภัยแล้วจึงโหลด Golden Backup ทับและทดสอบ Safety Interlock ทุกจุดก่อนเดินเครื่องปกติ

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/03 - Drone & Electronic Warfare/Anti Jamming + Frequency Hopping.md | Tags: - | โยงถึง: -]

## 1. Anti-Jamming คืออะไร

Anti-Jamming คือเทคนิคที่ช่วยให้ **โดรนยังสามารถสื่อสารกับรีโมตหรือสถานีควบคุมได้ แม้มีคนพยายามรบกวนสัญญาณ (Jamming)**

การรบกวนอาจเกิดจาก

- เครื่อง Jammer
    
- สัญญาณ Wi-Fi จำนวนมาก
    
- คลื่นวิทยุอื่น
    
- สภาพแวดล้อมที่มีสัญญาณหนาแน่น
    

เป้าหมายคือ

- ไม่ให้โดรนขาดการเชื่อมต่อ
    
- ส่งข้อมูลควบคุมได้ต่อเนื่อง
    
- ส่งภาพวิดีโอได้เสถียรขึ้น
    

---

## 2. Frequency Hopping คืออะไร

Frequency Hopping (FH หรือ FHSS - Frequency Hopping Spread Spectrum)

เป็นเทคนิคที่ **เปลี่ยนความถี่ในการส่งสัญญาณตลอดเวลา**

เช่น

แทนที่จะส่งที่

```
2.412 GHz
```

ตลอดเวลา

ระบบจะกระโดดไป

```
2.412
↓

2.437
↓

2.462
↓

2.427
↓

2.452
↓

...
```

หลายร้อยหรือหลายพันครั้งต่อวินาที

ทั้งตัวส่งและตัวรับจะรู้ "ลำดับการกระโดด" เดียวกัน

---

## 3. ทำไมถึงช่วยป้องกัน Jam

สมมติ Jammer ยิงคลื่นที่

```
2.437 GHz
```

แต่โดรนกระโดดไป

```
2.452 GHz
```

ทันที

จึงถูกรบกวนเพียงช่วงสั้น ๆ

ถ้าเปลี่ยนความถี่เร็วพอ

Jammer จะตามไม่ทัน

---

## 4. วิธี Anti-Jamming ที่ใช้กับโดรน

นอกจาก Frequency Hopping แล้ว ยังมีอีกหลายวิธี เช่น

- **FHSS (Frequency Hopping Spread Spectrum)** – เปลี่ยนช่องความถี่ตลอดเวลา
    
- **DSSS (Direct Sequence Spread Spectrum)** – กระจายข้อมูลออกไปบนแบนด์วิดท์กว้าง
    
- **Adaptive Frequency Selection** – เลือกช่องที่มีสัญญาณรบกวนน้อย
    
- **Dual-band Communication** – ใช้งานทั้ง 2.4 GHz และ 5.8 GHz
    
- **Beamforming** – ส่งสัญญาณแบบมุ่งทิศทาง
    
- **Multiple Antennas (MIMO)** – ใช้หลายเสาอากาศเพื่อเพิ่มความทนทานของลิงก์
    

---

## 5. ใช้ในโดรนแบบไหน

พบได้ใน

- โดรนถ่ายภาพ
    
- โดรนอุตสาหกรรม
    
- โดรนสำรวจ
    
- โดรนค้นหาและกู้ภัย
    
- โดรนที่ใช้ในงานด้านความมั่นคง
    

ระบบเหล่านี้ช่วยเพิ่มความทนทานต่อสัญญาณรบกวน แต่ **ไม่ได้ทำให้โดรน "กัน Jam ได้ 100%"** หากเผชิญการรบกวนที่มีกำลังสูงหรือครอบคลุมหลายย่านความถี่พร้อมกัน ประสิทธิภาพการสื่อสารก็ยังอาจลดลงได้

---

## 6. ภาพแนวคิด

```
โดรน -------------------- รีโมต

ความถี่

2.412 GHz  ✓

↓

2.437 GHz  ✓

↓

2.462 GHz  ✓

↓

2.427 GHz  ✓

↓

2.452 GHz  ✓

Jammer ยิง

2.437 GHz

โดรนกระโดดหนีไป 2.452 GHz
จึงยังสื่อสารต่อได้
```

### สรุป

- **Anti-Jamming** คือกลุ่มเทคนิคที่ช่วยให้การสื่อสารของโดรนทนต่อการรบกวนสัญญาณ
    
- **Frequency Hopping (FHSS)** เป็นหนึ่งในเทคนิคสำคัญ โดยสลับความถี่อย่างรวดเร็วตามลำดับที่ทั้งตัวส่งและตัวรับรู้ร่วมกัน
    
- การใช้ FHSS ร่วมกับเทคนิคอื่น เช่น DSSS, การเลือกช่องสัญญาณอัตโนมัติ และหลายเสาอากาศ จะช่วยเพิ่มความน่าเชื่อถือของลิงก์สื่อสาร แต่ไม่สามารถรับประกันการป้องกันการรบกวนได้ในทุกสถานการณ์ โดยเฉพาะเมื่อมีการรบกวนที่ครอบคลุมหลายย่านความถี่หรือมีกำลังส่งสูงมาก

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/03 - Drone & Electronic Warfare/Civil Spillover.md | Tags: - | โยงถึง: -]

ปรากฏการณ์ที่การโจมตีหรือการรบกวนสัญญาณทางทหารส่งผลกระทบในวงกว้างต่อภาคพลเรือน เช่น การเดินเรือหรือการบินพาณิชย์


**เส้นแบ่งที่เลือนลางระหว่างความมั่นคงทางทหารและภาคธุรกิจ**

**เส้นแบ่งที่เลือนลางระหว่างความมั่นคงทางทหารและภาคธุรกิจ:** จากแนวคิดที่ว่าข้อมูลพาณิชย์อาจถูกดักเก็บเพื่อถอดรหัสในอนาคต ให้วิเคราะห์ว่าเหตุใดความปลอดภัยระดับควอนตัมจึงไม่ใช่เรื่องของกองทัพเพียงอย่างเดียว แต่เป็นเรื่องสำคัญของเศรษฐกิจโลก

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/03 - Drone & Electronic Warfare/Datalink and Payload.md | Tags: - | โยงถึง: -]



---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/03 - Drone & Electronic Warfare/One Quantum Break Opens Seven Doors Simultaneously.md | Tags: - | โยงถึง: 518eca4e-e042-4627-b2fc-69f354d02ccf]

!518eca4e-e042-4627-b2fc-69f354d02ccf.png

**"One Quantum Break Opens Seven Doors Simultaneously"** เป็นแนวคิดที่สะท้อนให้เห็นถึงจุดอ่อนเชิงโครงสร้างของแพลตฟอร์มโดรน (UAV Platform) หากระบบการเข้ารหัสแบบดั้งเดิม (Classical Cryptography) ถูกทำลายลงด้วยเทคโนโลยีควอนตัม

สาเหตุหลักมาจากระบบย่อยทั้ง 7 จุดใช้รากฐานทางคณิตศาสตร์แบบเดียวกัน (เช่น Public Key Cryptography / Weak Entropy) ทำให้เมื่อกุญแจสำคัญถูกถอดรหัส ประตูความเสี่ยงทั้ง 7 บานจะเปิดออกพร้อมกันทันที ดังนี้:

### ประตูความเสี่ยง 7 บาน (7 Vectors of Attack)

#### 1. GCS / C2 Uplink (Command Injection & Hijack)

- **ความเสี่ยง:** ลิงก์สั่งการระหว่างสถานีควบคุมพื้นดิน (Ground Control Station) กับโดรน
    
- **ผลกระทบ:** เมื่อการเข้ารหัสสัญญาณถูกถอด ผู้โจมตีสามารถแทรกคำสั่ง (Command Injection) หรือเข้ายึดการควบคุมโดรน (Hijack) ได้กลางอากาศ
    

#### 2. Telemetry Link (Eavesdropping)

- **ความเสี่ยง:** ช่องทางส่งข้อมูลสถานะการบิน (เช่น ความเร็ว ความสูง พิกัด แบตเตอรี่)
    
- **ผลกระทบ:** ถูกดักฟังข้อมูล (Eavesdropping) แบบ Real-time ทำให้ผู้โจมตีล่วงรู้สถานะ การเคลื่อนที่ และภารกิจของโดรนทั้งหมด
    

#### 3. Firmware / Boot (Malicious Updates & Key Theft)

- **ความเสี่ยง:** กระบวนการตรวจสอบความถูกต้องของเฟิร์มแวร์และการบูตระบบ
    
- **ผลกระทบ:** หากระบบ Digital Signature สำหรับตรวจซอฟต์แวร์ถูกทำลาย ผู้โจมตีสามารถแอบขโมยกุญแจเข้ารหัส (Key Theft) และแอบอัปเดตเฟิร์มแวร์แฝงมัลแวร์ (Malicious Updates) เข้าสู่ตัวโดรนได้
    

#### 4. Supply Chain (Cloning & Impersonation)

- **ความเสี่ยง:** ห่วงโซ่อุปทานการผลิต อุปกรณ์ฮาร์ดแวร์ และตัวตนของอุปกรณ์
    
- **ผลกระทบ:** สามารถปลอมแปลงตัวตนอุปกรณ์ (Impersonation) หรือสร้างโดรนปลอม/ชิ้นส่วนปลอม (Cloning) ที่ผ่านการตรวจสอบสิทธิ์เพื่อแทรกซึมเข้าสู่ระบบปฏิบัติการได้
    

#### 5. Payload / Video (Exfiltration & Harvest)

- **ความเสี่ยง:** ข้อมูลจากเซนเซอร์ กล้องวิดีโอ หรือสัมภาระที่โดรนบรรทุก
    
- **ผลกระทบ:** ข้อมูลภาพและวิดีโอที่ส่งกลับมาจะถูกดักจับและดึงออกไป (Exfiltration & Harvest) หรือถูกเก็บไว้ถอดรหัสภายหลัง (Harvest Now, Decrypt Later)
    

#### 6. GNSS / NAV (Spoofing & Meaconing)

- **ความเสี่ยง:** สัญญาณระบบนำทางผ่านดาวเทียม (GPS/GNSS)
    
- **ผลกระทบ:** ถูกหลอกพิกัด (Spoofing) หรือถูกดักจับและส่งสัญญาณนำทางหลอกลวงกลับไป (Meaconing) ทำให้โดรนบินออกนอกเส้นทางหรือหลงทิศทาง
    

#### 7. IFF / Remote ID (Forged Friend-or-Foe & Swarm Infiltration)

- **ความเสี่ยง:** ระบบระบุตัวตนมิตรหรือศัตรู (Identification Friend or Foe) และระบบ Remote ID
    
- **ผลกระทบ:** ถูกปลอมแปลงลายเซ็นดิจิทัลเพื่อส่งสัญญาณว่าเป็น "ฝั่งเดียวกัน" (Forged Friend-or-Foe) เปิดโอกาสให้ฝูงโดรนแปลกปลอมแทรกซึม (Swarm Infiltration) เข้ามาในพื้นที่ปลอดภัยได้
    

### มุมมองเชิงวิพากษ์ (Devil's Advocate Analysis)

แม้ภาพนี้จะฉายให้เห็นความน่ากลัวของ "Single Point of Failure" ในเชิงคณิตศาสตร์ แต่หากพิจารณาบนหลักความเป็นจริงและการออกแบบระบบรักษาความปลอดภัยไซเบอร์ มีข้อสังเกตที่ต้องเบรกไว้ดังนี้:

1. **สถาปัตยกรรมโดรนที่ดีต้องไม่มี Single Key:** ภาพนี้ตั้งสมมติฐานว่าระบบทั้ง 7 จุดใช้อัลกอริทึมและกุญแจชุดเดียวกันทั้งหมด แต่ในการออกแบบระบบความมั่นคงสูง (Defense-in-Depth) แต่ละส่วน (เช่น C2 Link, GPS, Firmware Signature) ควรใช้ Key Management และโปรโตคอลที่แยกส่วนกัน (Isolation)
    
2. **GNSS Spoofing ไม่ต้องใช้ Quantum Computer:** ในความเป็นจริง การโจมตีระบบนำทาง (GNSS Spoofing) สามารถทำได้ตั้งแต่ระดับกายภาพ/คลื่นวิทยุโดยไม่ต้องถอดรหัสคณิตศาสตร์ขั้นสูงเลย การเอาเรื่องนี้ไปผูกกับ Quantum Break จึงเป็นการมองปัญหากว้างเกินจริงไปบ้าง
    
3. **ทางออกคือ Cryptographic Agility & Hybrid Encryption:** ระบบโดรนรุ่นใหม่ที่จะรับมือกับปัญหานี้ ไม่จำเป็นต้องรอให้ระบบเดิมถูกทำลายทั้งหมด แต่ต้องเริ่มปรับใช้โครงสร้างเข้ารหัสแบบผสมผสาน (Hybrid Cryptography) ที่ใช้ทั้ง Classical Algorithm ร่วมกับ Post-Quantum Cryptography (PQC) เพื่อปิดประตูทั้ง 7 บานล่วงหน้า

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/03 - Drone & Electronic Warfare/Spoofing (การสปูฟฟิง).md | Tags: - | โยงถึง: -]

การปลอมแปลงสัญญาณ (เช่น GPS) เพื่อล่อหลอกให้เป้าหมายเข้าใจผิดและปฏิบัติตามคำสั่งของศัตรู

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/03 - Drone & Electronic Warfare/บทเรียนจากสงครามอิเล็กทรอนิกส์ในสมรภูมิปัจจุบัน.md | Tags: - | โยงถึง: -]

**บทเรียนจากสงครามอิเล็กทรอนิกส์ในสมรภูมิปัจจุบัน:** ใช้กรณีศึกษาจากสงครามรัสเซีย-ยูเครน เพื่ออธิบายว่าการรบกวนสัญญาณ (Jamming) และการเพิ่มขึ้นของอุบัติการณ์ในพื้นที่ต่างๆ ส่งผลต่อความปลอดภัยของทั้งโดรนทหารและภาคพลเรือน (Civil Spillover) อย่างไร

---
[บริบทเอกสาร | หมวด: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW) | ไฟล์: 05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)/03 - Drone & Electronic Warfare/สถาปัตยกรรมโล่ป้องกัน 5 ชั้น (5-Layer Defense).md | Tags: - | โยงถึง: -]

**สถาปัตยกรรมโล่ป้องกัน 5 ชั้น (5-Layer Defense):** ให้อภิปรายถึงความสำคัญของการแยกส่วนการทำงาน (Isolation) และการประสานงานกันของชั้นการป้องกันต่างๆ ตั้งแต่ QRNG ไปจนถึง QKMS ว่าสามารถสร้างความเชื่อมั่นในอธิปไตยทางข้อมูลได้อย่างไร


 สถาปัตยกรรมความปลอดภัยที่ออกแบบมาเพื่อปกป้องโดรนจากภัยคุกคามในยุคควอนตัมประกอบด้วย **5 ชั้น (5 Layers)** ที่ทำงานประสานกันแต่แยกส่วนกันเพื่อความปลอดภัยสูงสุด ดังนี้ครับ:

1. **QRNG (Quantum Random Number Generator):** เป็นรากฐานสำคัญที่สุด โดยใช้ปรากฏการณ์ทางฟิสิกส์ควอนตัมจากการวัดสถานะของอนุภาคแสง (โฟตอน) เพื่อ**สร้างค่าความสุ่มที่แท้จริง** ซึ่งต่างจากระบบเดิมที่เป็นเพียงความสุ่มแบบคาดเดาได้ (Deterministic) ทำให้ศัตรูไม่สามารถคำนวณรหัสลับย้อนหลังได้แม้จะมีคอมพิวเตอร์ควอนตัมที่ทรงพลังก็ตาม
   
2. **PQC Secure Boot:** คือการ**ฝังลายเซ็นดิจิทัลที่ทนทานต่อควอนตัมลงในเฟิร์มแวร์ (Firmware)** ของโดรน เพื่อให้แน่ใจว่าเครื่องจะรันเฉพาะคำสั่งที่เป็นของแท้เท่านั้น ป้องกันการถูกแฮกเพื่อฝังมัลแวร์หรือเขียนระบบปฏิบัติการทับหากโดรนถูกศัตรูยึดไป
   
3. **Data Link and Payload Security:** ชั้นนี้จะนำกุญแจรหัสจาก QRNG มาใช้**เข้ารหัสข้อมูลภาพและวิดีโอ** รวมถึงนำความสุ่มนั้นมาใช้ในระบบ **Frequency Hopping (การกระโดดเปลี่ยนคลื่นความถี่)** ทำให้การสื่อสารระหว่างโดรนและสถานีควบคุมเป็นการสุ่มที่แท้จริงจนศัตรูไม่สามารถดักทางหรือรบกวนสัญญาณได้
   
4. **Commands and IFF (Identification Friend or Foe):** เปลี่ยนมาใช้ชุดอัลกอริทึมมาตรฐานใหม่ เช่น **ML-KEM** สำหรับแลกเปลี่ยนรหัสลับ และ **ML-DSA** สำหรับลายเซ็นดิจิทัล เพื่อใช้ใน**ระบบระบุตัวตน** ป้องกันไม่ให้ศัตรูปลอมแปลงเป็นฝ่ายเดียวกัน (Hostile as Friend) หรือทำให้ระบบสับสนจนยิงพวกเดียวกันเอง (Friend as Hostile),
   
5. **QKMS (Quantum Key Management System):** ระบบ**บริหารจัดการกุญแจรหัสทั้งหมดของฝูงบินโดรนแบบเบ็ดเสร็จ** โดยเน้นย้ำว่าต้องอยู่ภายใต้อำนาจอธิปไตยของผู้ใช้งานเอง ไม่ไปฝากกุญแจไว้กับบริษัทต่างชาติ เพื่อป้องกันการถูกแทรกแซงในระดับรัฐ

ความโดดเด่นของสถาปัตยกรรมทั้ง 5 ชั้นนี้คือ หากชั้นใดชั้นหนึ่งถูกเจาะทะลุ จะ**ไม่ส่งผลกระทบลูกโซ่ให้ระบบทั้งหมดพังทลาย** เพราะทุกวงมีกลไกป้องกันที่เป็นอิสระต่อกัน
