---
title: "รับมือภัย ARTEX Multi-Agent AI (FBI IC3 Advisory): ดักจับ Machine-Speed ด้วย Wazuh Stateful Rules & Elastic EQL"
type: ThreatIntel
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - artex
  - ai-agents
  - autonomous-pentest
  - fbi-ic3
  - wazuh
  - elastic-security
  - eql
  - behavioral-detection
updated: 2026-12-04
---

# 🤖 รับมือภัยคุกคาม ARTEX Multi-Agent AI (FBI IC3 Advisory): ดักจับความเร็วระดับเครื่องจักรด้วย Wazuh & Elastic EQL

> 🔗 **เชื่อมโยงคู่มือตัดเน็ตอัตโนมัติ (Active Response SOAR):** [[คู่มือ Wazuh Active Response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & PowerShell STDIN]]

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
