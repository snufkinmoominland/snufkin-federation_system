---
title: "เจาะลึกกลุ่ม APT CyberAv3ngers (IRGC): การโจมตีระบบน้ำ-พลังงาน OT/ICS, กฎ Purdue Firewall & Safety-First IR Playbook"
type: ThreatIntel
category: "05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)"
tags:
  - apt
  - cyberav3ngers
  - irgc
  - ot-security
  - ics
  - scada
  - plc
  - purdue-model
  - suricata
updated: 2026-12-04
---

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
