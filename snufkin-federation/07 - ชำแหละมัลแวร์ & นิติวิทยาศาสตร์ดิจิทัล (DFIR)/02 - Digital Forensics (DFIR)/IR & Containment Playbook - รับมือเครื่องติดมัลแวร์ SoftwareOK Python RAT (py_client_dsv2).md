---
title: "Incident Response & Containment Playbook: รับมือเครื่องที่ติด SoftwareOK Python RAT (py_client_dsv2.py)"
type: Playbook
category: "07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)"
tags:
  - incident-response
  - dfir
  - containment
  - python-rat
  - softwareok
updated: 2026-12-04
---

# 🚑 Incident Response & Containment Playbook: รับมือเครื่องที่ติด SoftwareOK Python RAT (`py_client_dsv2.py`)

> 🔗 ข้อมูล IoCs และชุดกฎตรวจจับต้นทาง: [[SoftwareOK Supply Chain Attack (Q-Dir & DesktopOK) - Python RAT, Sigma, YARA, KQL & Splunk]]

- **ระดับความรุนแรง:** `Critical (P1)` — **เป้าหมาย SLA การกักกัน: ภายใน 15 นาทีหลังตรวจพบ Alert**
- **เหตุผลเร่งด่วน:** ทันทีที่รัน มัลแวร์จะสแกนรายชื่อ AV/EDR บนเครื่องกว่า 1,206 รายการส่งกลับไปยัง C2 (`8.210.69.51:9876`) เพื่อส่ง Second-stage Payload หรือขโมยข้อมูลรับรอง

---

## ลำดับปฏิบัติการ 6 ขั้นตอน (Step-by-Step IR Workflow)

### ขั้นที่ 1: แยกเครื่องออกจากเครือข่ายและปิดกั้น C2 ทันที *(ห้ามเพิ่ง Shutdown/Restart ก่อนเก็บ RAM!)*
1. **Host Isolation:** สั่ง Isolate เครื่องผ่านคอนโซล EDR ทันที (หากไม่มี EDR ให้ตัดสาย LAN/Wi-Fi หรือบล็อก Firewall ขาออกชั่วคราว):
   ```powershell
   New-NetFirewallRule -DisplayName "IR-Block-SoftwareOK-C2" -Direction Outbound -RemoteAddress 8.210.69.51 -Action Block
   ```
2. **Perimeter & DNS Sinkhole:** บล็อก `8.210.69.51:9876` และโดเมน `mail.c1a2.top` บนองค์กร Firewall/Proxy
3. **คงโปรเซสไว้ชั่วคราวก่อนเก็บ RAM:** อย่าเพิ่งสั่ง Kill `pythonw.exe` จนกว่าจะดัมพ์หน่วยความจำในขั้นที่ 2 เสร็จ (ยกเว้นพบการเข้ารหัสไฟล์ Ransomware หรือ Lateral Movement สดๆ)

### ขั้นที่ 2: เก็บหลักฐานดิจิทัลและข้อมูลใน RAM (Forensic Preservation)
1. **Memory Dump:** ใช้ `WinPmem`, `Magnet RAM Capture` หรือ EDR Live Response เก็บภาพจำของ `pythonw.exe` (เพราะ RAT รับคำสั่งมารันในหน่วยความจำโดยตรง)
2. **สคริปต์รวบรวมหลักฐานและค่าแฮช (`SHA-256`):**
   ```powershell
   $EvDir = "C:\IR_Evidence_$($env:COMPUTERNAME)"
   New-Item -ItemType Directory -Path $EvDir -Force | Out-Null

   Get-CimInstance Win32_Process |
       Select-Object ProcessId, ParentProcessId, Name, ExecutablePath, CommandLine |
       Export-Csv "$EvDir\processes.csv" -NoTypeInformation

   Get-NetTCPConnection |
       Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess |
       Export-Csv "$EvDir\network_connections.csv" -NoTypeInformation

   Get-ScheduledTask -TaskName "MicrosoftEdge_dcntel" -ErrorAction SilentlyContinue |
       Export-ScheduledTask | Out-File "$EvDir\MicrosoftEdge_dcntel.xml"

   foreach ($Path in @("C:\ProgramData\Microsoft\DeviceSync", "C:\ProgramData\DeviceSync")) {
       if (Test-Path $Path) {
           Get-ChildItem $Path -Recurse -Force | Get-FileHash -Algorithm SHA256 |
               Export-Csv "$EvDir\malware_hashes.csv" -Append -NoTypeInformation
           Copy-Item -Path $Path -Destination "$EvDir\Artifact_$(Split-Path $Path -Leaf)" -Recurse -Force
       }
   }
   ```

### ขั้นที่ 3: สืบค้นขอบเขตการแพร่กระจายย้อนหลัง 30 วัน (Scope Assessment)
- สแกน SIEM/Firewall หาเครื่องอื่นที่เคยคุยกับ `8.210.69.51` หรือ `mail.c1a2.top`
- **ตรวจ Shared Drive ของทีม IT:** ลบไฟล์ติดตั้ง `Q-Dir*.exe` / `DesktopOK*.exe` ที่แอดมินอาจเซฟเก็บไว้ในคลังรวมเพื่อกันการนำไปลงซ้ำ
- ตรวจหาร่องรอย Post-Exploitation (`lsass.exe` access, Local Admin ใหม่, การเชื่อมต่อไปพอร์ต `445`/`3389`/`5985`)

### ขั้นที่ 4: รีเซ็ตรหัสผ่านและเพิกถอน Session Tokens ทุกบัญชีที่เคยล็อกอินบนเครื่องนั้น
- รีเซ็ตรหัสผ่าน AD / Entra ID (หากเป็นบัญชี Domain Admin ให้รีเซ็ต 2 ครั้งติดกันเพื่อล้าง Kerberos `TGT`)
- สั่ง `Revoke-MgUserSignInSession` เพื่อตัด Refresh Tokens และ Session Cookies ทั้งหมด
- หมุนเวียนรหัส Local Admin (LAPS) รวมถึง SSH Keys / Cloud CLI Tokens (`~/.aws`, `~/.azure`) ที่เก็บในเครื่อง

### ขั้นที่ 5: กำจัดมัลแวร์และฟื้นฟูระบบ (Eradication)
- **มาตรฐานแนะนำสูงสุด:** **Full OS Re-image** จาก Golden Image สำหรับเครื่องของทีม IT, Developer หรือเครื่องที่พบทราฟฟิกคุยกับ C2 สำเร็จแล้ว
- **กรณีล้างแบบ Manual (เฉพาะเครื่องที่เพิ่งรันและยังไม่เชื่อม C2):**
  ```powershell
  Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" |
      Where-Object { $_.CommandLine -match "py_client_dsv2|DeviceSync" } |
      ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
  Unregister-ScheduledTask -TaskName "MicrosoftEdge_dcntel" -Confirm:$false -ErrorAction SilentlyContinue
  Remove-Item -Path "C:\ProgramData\Microsoft\DeviceSync", "C:\ProgramData\DeviceSync" -Recurse -Force -ErrorAction SilentlyContinue
  ```

### ขั้นที่ 6: ตรวจสอบความสะอาดและยกระดับการป้องกัน (Recovery & Hardening)
- รัน YARA + EDR Full Scan ซ้ำก่อนปลด Host Isolation
- ใช้ **WDAC / AppLocker** บล็อกการรัน `python.exe`, `pythonw.exe`, `7zr.exe` จากโฟลเดอร์ที่ผู้ใช้เขียนได้ (`C:\ProgramData\`, `C:\Users\Public\`) และกำหนดให้ลงซอฟต์แวร์ผ่าน Internal Catalog ที่ตรวจ SHA-256 แล้วเท่านั้น
