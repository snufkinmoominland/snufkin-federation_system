---
title: "คู่มือวิศวกรรม Wazuh Active Response ตัดเน็ตอัตโนมัติ: firewall-drop, route-null, netsh & PowerShell STDIN"
type: Playbook
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - wazuh
  - active-response
  - soar
  - network-isolation
  - netsh
  - powershell
  - devsecops
updated: 2026-12-04
---

# ⚡ คู่มือวิศวกรรม Wazuh Active Response ตัดเน็ตอัตโนมัติ: `firewall-drop`, `route-null`, `netsh` & PowerShell STDIN

> 🔗 **เชื่อมโยงกฎตรวจจับความเร็ว AI Agent ระดับ 14:** [[รับมือภัย ARTEX Multi-Agent AI - ดักจับ Machine-Speed ด้วย Wazuh Stateful Rules & Elastic EQL]]

---

## 1. การตั้งค่า Active Response มาตรฐานบน Wazuh Manager (`ossec.conf`)

แก้ไขไฟล์ `/var/ossec/etc/ossec.conf` บนเครื่อง **Wazuh Manager** เพื่อสั่งรันสคริปต์บล็อกเครือข่ายทันทีเมื่อเกิด Alert ระดับวิกฤต (เช่น `level >= 14` หรือระบุ `<rules_id>100102</rules_id>`):

```xml
<!-- 1. ประกาศชุดคำสั่ง (firewall-drop สำหรับ Linux หรือ route-null สำหรับทั้ง Windows/Linux) -->
<command>
  <name>firewall-drop</name>
  <executable>firewall-drop</executable>
  <timeout_allowed>yes</timeout_allowed>
</command>

<command>
  <name>route-null</name>
  <executable>route-null</executable>
  <timeout_allowed>yes</timeout_allowed>
</command>

<!-- 2. ผูกเงื่อนไขสั่งรันที่เครื่องปลายทาง (location=local) เป็นเวลา 3600 วินาที (1 ชั่วโมง) -->
<active-response>
  <command>firewall-drop</command>
  <location>local</location>
  <level>14</level>
  <timeout>3600</timeout>
</active-response>
```

- **ตรวจสอบฝั่ง Agent:** เปิดไฟล์ `ossec.conf` บนเครื่องปลายทาง (เช่น `C:\Program Files (x86)\ossec-agent\ossec.conf` บน Windows) ยืนยันว่า `<active-response><disabled>no</disabled></active-response>`
- **รีสตาร์ท Manager:** `sudo systemctl restart wazuh-manager`

---

## 2. สคริปต์แยกเครื่อง Windows แบบ 100% แต่ยังคุยกับ Wazuh Manager ได้ (`isolate-network.bat`)

เหมาะสำหรับรับมือ AI Agent หรือ Ransomware ที่ต้องการตัดทั้งเน็ตและ LAN ทั้งหมด ยกเว้น IP ของ Wazuh Manager เพียงจุดเดียว วางไว้ที่ `C:\Program Files (x86)\ossec-agent\active-response\bin\isolate-network.bat`:

```bat
@echo off
SETLOCAL EnableDelayedExpansion

:: กำหนด IP จริงของเครื่อง Wazuh Manager
set MANAGER_IP=192.168.1.100
set ACTION=%1

if /I "%ACTION%"=="add" goto :Isolate
if /I "%ACTION%"=="delete" goto :UnIsolate
goto :EOF

:Isolate
netsh advfirewall firewall delete rule name="Allow_Wazuh_Manager_In" >nul 2>&1
netsh advfirewall firewall delete rule name="Allow_Wazuh_Manager_Out" >nul 2>&1

netsh advfirewall firewall add rule name="Allow_Wazuh_Manager_In" dir=in action=allow remoteip=%MANAGER_IP%
netsh advfirewall firewall add rule name="Allow_Wazuh_Manager_Out" dir=out action=allow remoteip=%MANAGER_IP%
netsh advfirewall set allprofiles firewallpolicy blockin,blockout
goto :EOF

:UnIsolate
netsh advfirewall firewall delete rule name="Allow_Wazuh_Manager_In" >nul 2>&1
netsh advfirewall firewall delete rule name="Allow_Wazuh_Manager_Out" >nul 2>&1
netsh advfirewall set allprofiles firewallpolicy blockin,allowout
goto :EOF
```

---

## 3. มาตรฐานใหม่ Wazuh 4.x: อ่าน JSON Full Alert ผ่าน STDIN ด้วย Batch + PowerShell

ใน **Wazuh 4.x+** ระบบจะส่งข้อมูล Alert ทั้งก้อนแบบ JSON บรรทัดเดียวเข้าทาง **Standard Input (`STDIN`)** แทนการส่งผ่าน `%1` แบบเดิม วิธีที่เสถียรที่สุดบน Windows คือใช้ `.bat` เป็น Wrapper เรียก `.ps1`:

### 3.1 ไฟล์ `custom-ar.ps1` (วางใน `...\ossec-agent\active-response\bin\`)
```powershell
$json_input = [Console]::In.ReadLine()
if ([string]::IsNullOrWhiteSpace($json_input)) { exit 1 }

try {
    $payload = $json_input | ConvertFrom-Json
    $command = $payload.command
    $srcip   = $payload.parameters.alert.data.srcip
    $rule_id = $payload.parameters.alert.rule.id

    $log_file = "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log"
    $date = (Get-Date).ToString("yyyy/MM/dd HH:mm:ss")
    Add-Content -Path $log_file -Value "$date active-response/bin/custom-ar.ps1: Executed '$command' for IP: $srcip (Rule: $rule_id)"

    if ($command -eq "add") {
        New-NetFirewallRule -DisplayName "Wazuh_Block_$srcip" -Direction Inbound -RemoteAddress $srcip -Action Block -ErrorAction SilentlyContinue | Out-Null
    } elseif ($command -eq "delete") {
        Remove-NetFirewallRule -DisplayName "Wazuh_Block_$srcip" -ErrorAction SilentlyContinue | Out-Null
    }
} catch {
    exit 1
}
```

### 3.2 ไฟล์ `custom-ar.bat` (วางคู่กันและอ้างอิงชื่อ `.bat` ใน `<executable>` บน Manager)
```bat
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0custom-ar.ps1"
```
- **คำสั่งทดสอบจำลองท่อ STDIN ด้วยตนเอง:**
  ```cmd
  echo {"command":"add","parameters":{"alert":{"rule":{"id":"100100"},"data":{"srcip":"192.168.1.50"}}}} | custom-ar.bat
  ```

---

## 4. วิธีทดสอบระบบตัดเน็ตฉุกเฉินอย่างปลอดภัยด้วย Dummy Rule (`WAZUH-AR-TEST-TRIGGER`)

แทนการรัน Exploit จริง ให้สร้างกฎจำลองชั่วคราวเพื่อพิสูจน์ว่าท่อสั่งการจาก Manager ไปยัง Agent ตัดเน็ตได้จริงใน 1–3 วินาที:
1. **เพิ่มกฎทดสอบใน `/var/ossec/etc/rules/local_rules.xml` แล้วรีสตาร์ท Manager:**
   ```xml
   <group name="local,test,">
     <rule id="100199" level="14">
       <description>Simulate Trigger for Active Response Network Drop</description>
       <match>WAZUH-AR-TEST-TRIGGER</match>
     </rule>
   </group>
   ```
2. **เปิดหน้าต่าง Ping ค้างไว้บนเครื่องทดสอบ:** `ping 8.8.8.8 -t` (Windows) หรือ `ping 8.8.8.8` (Linux)
3. **ยิง Log กระตุก Rule บนเครื่องทดสอบ:**
   - **Linux:** `logger "WAZUH-AR-TEST-TRIGGER"`
   - **Windows (PowerShell Admin):** `Write-EventLog -LogName Application -Source "Application" -EventID 1 -Message "WAZUH-AR-TEST-TRIGGER"`
4. **สังเกตผลและกู้คืน:** หน้าจอ Ping จะขึ้น `Request timed out` / `General failure` ทันที และจะปลดล็อกเองเมื่อครบ `<timeout>` (หรือสั่ง Restart เซอร์วิสของ Wazuh Agent เพื่อปลดล็อกแบบ Manual Override ทันที)
