---
title: "กรณีศึกษาเจาะระบบ Rosstat (23TB) & ศาลรัสเซีย Pravosudye (Wiper) - กลไก Low-and-Slow Exfiltration, AD Tiering & CII Defense"
type: Case Study & Architecture Analysis
category: "02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)"
tags:
  - rosstat
  - pravosudye
  - data-breach
  - wiper-malware
  - data-exfiltration
  - active-directory
  - virtualization-security
  - ssl-inspection
  - nta
  - critical-infrastructure
updated: 2026-12-09
---

# 🏛️ กรณีศึกษาเจาะระบบ `Rosstat` (23TB) & ศาลรัสเซีย `Pravosudye` (Wiper): กลไก `Low-and-Slow Exfiltration`, `AD Tiering` & `CII Defense`

> **แหล่งอ้างอิงข่าวกรอง:** รายงานจาก Bloomberg และเอกสารวิเคราะห์วิกฤตโครงสร้างพื้นฐานไซเบอร์รัสเซีย (ต.ค.–พ.ย. 2026) กรณีกลุ่มแฮกเกอร์ **Cyber Partisans** (เบลารุส) และ **Silent Crow** ปฏิบัติการฝังตัวแบบ APT นาน 6 เดือนใน **สำนักงานสถิติแห่งชาติรัสเซีย (`Rosstat`)** เข้าควบคุมคอมพิวเตอร์กว่า **25,000 เครื่อง**, ดูดข้อมูลออกไปราว **10–23 เทราไบต์ (TB)** และสั่งรันสคริปต์ **Storage-Level Wiper** ทำลายระบบจัดเก็บข้อมูลระดับฮาร์ดแวร์ ควบคู่กับบทเรียนเปรียบเทียบจากเหตุโจมตีระบบศาลดิจิทัลรัสเซีย (**`Pravosudye`**) ที่สูญเสียแฟ้มคดีไปกว่า **89 ล้านรายการ**

---

## 1. ชำแหละปฏิบัติการเจาะระบบ `Rosstat` & ตารางเปรียบเทียบกับเคสศาลดิจิทัล `Pravosudye`

### 1.1 ลำดับเหตุการณ์และสถาปัตยกรรมที่ถูกทำลายใน `Rosstat` (`rosstat.local`)
1. **การฝังตัวระยะยาว (`6-Month APT Dwell Time`):** ผู้โจมตีไม่ได้โจมตีแบบฉวยโอกาส แต่แฝงตัวอยู่ในเครือข่ายล่วงหน้านานถึง **6 เดือน** โดยใช้เวลา **4 เดือนแรก** สำรวจเส้นทางเครือข่าย ยกระดับสิทธิ์ (`Privilege Escalation`) และทยอยดึงเอกสารลับออกไปก่อนเริ่มปฏิบัติการทำลายล้างระหว่างวันที่ 29 ต.ค. – 1 พ.ย. 2026
2. **การยึดศูนย์กลาง `Active Directory & Domain Controller`:** ยึดระบบ `Domain Controller` และ `DNS Manager` บนโดเมนภายใน `rosstat.local` ได้สำเร็จเนื่องจากเครือข่ายเป็นแบบแบนราบ (`Flat Network`) และขาดการแยกชั้นสิทธิ์ (`Tiered Administration`) ส่งผลให้ควบคุมเครื่องปลายทางได้กว่า **25,000 เครื่องทั่วประเทศ**
3. **การยึดคอนโซลระบบเสมือนจริง (`Virtualization Management Takeover`):** เข้าควบคุมคอนโซลบริหารจัดการทั้ง **`zVirt`** (แพลตฟอร์มเสมือนจริงของรัสเซียที่พัฒนาต่อยอดจาก `oVirt`), **`oVirt`**, และ **`VMware ESXi`** เพื่อสั่งปิดและลบเครื่องเซิร์ฟเวอร์เสมือนจากศูนย์กลาง
4. **การโจมตีด้วย `Storage-Level Wiper` ระดับฮาร์ดแวร์:** ใช้สิทธิ์ผู้ดูแลระบบส่งสคริปต์สั่งลบข้อมูลตรงไปยังระบบฮาร์ดแวร์จัดเก็บข้อมูล **`Tatlin Storage System`** ทำให้ดิสก์ขนาดหลาย TiB เกิดข้อผิดพลาดในการเขียน (`Write Errors`) และขึ้นข้อความหน้าคอนโซลว่า **`"ROSSTAT KAPUT"`** พร้อมลบไฟล์สำรองข้อมูล (`Binary Backups`) และระบบประมวลผลหลัก ได้แก่ `STATEK` (สถิติต้นทาง), `CSOD` (ศูนย์ข้อมูลสถิติหลัก), `Demography` (ประชากรศาสตร์), `SED` (เอกสารอิเล็กทรอนิกส์), และ `StatRegister`

### 1.2 ตารางเปรียบเทียบผลกระทบเชิงเทคนิคและยุทธศาสตร์ (`Rosstat` vs `Pravosudye`)

| มิติการวิเคราะห์ | สำนักงานสถิติแห่งชาติรัสเซีย (`Rosstat`) | ระบบศาลดิจิทัลรัสเซีย (`Pravosudye`) |
|---|---|---|
| **ขอบเขตความเสียหายของระบบ** | คอมพิวเตอร์กว่า **25,000 เครื่อง** ถูกยึด; ระบบ `STATEK`, `CSOD`, `Demography` และ `Tatlin Storage` ถูกสั่งลบ; ต้องตัดขาดเครือข่าย (`Network Isolation`) และเลื่อนรายงานตัวเลขเศรษฐกิจถึง 13 พ.ย. 2026 | ระบบศูนย์กลาง เว็บไซต์ศาล เครือข่ายสื่อสารภายใน และระบบอีเมลของกระทรวงยุติธรรมทั่วประเทศ **ล่มใช้งานไม่ได้นานกว่า 1 เดือน** |
| **การสูญเสีย / รั่วไหลของข้อมูล** | ข้อมูลราว **10–23 TB** ถูกดึงออก (รวมสถิติอัตราการเสียชีวิตดิบ `Causes of Death` และตัวเลขความสูญเสียทางทหาร); หน้าเว็บถูกเปลี่ยน (`Defacement`) และธนาคารกลางรัสเซียขาดข้อมูลเงินเฟ้อสดใหม่ใช้วิเคราะห์นโยบายการเงิน | แฟ้มคดีและคำตัดสินในคลังส่วนกลาง **สูญหายถาวรกว่า 89 ล้านรายการ** (คิดเป็นประมาณ **1 ใน 3 ของแฟ้มคดีทั้งหมดของประเทศ**) |
| **จุดอ่อนทางสถาปัตยกรรม (`Root Cause`)** | ขาด AD Tiering (`Tier 0/1/2`), ขาดการแยกเครือข่ายคอนโซล `zVirt/ESXi` & `SAN/NAS` (`OOBM`), ไม่มี EDR/UEBA จับพฤติกรรมตลอด 6 เดือน และไฟล์ Backup อยู่ในวงที่ถูกลบถึงได้ | **Single Point of Failure (`SPOF`)** เก็บข้อมูลทั้งหมดไว้ใน Data Center แห่งเดียวไร้ `DR Site` และ **ไม่เคยอัปเดตแพตช์ระบบความปลอดภัยส่วนหน้ามาตั้งแต่ปี 2015** (`Technical Debt` > 10 ปี) |

---

## 2. ชำแหละ 6 เทคนิคทางเครือข่ายที่แฮกเกอร์ใช้ขนข้อมูล `23 TB` ออกโดยไร้สัญญาณเตือน

การโอนข้อมูลระดับ 23 TB ออกนอกองค์กรโดยไม่ให้ Firewall, DLP หรือ SIEM ตัดการเชื่อมต่อ อาศัยการผสมผสาน 6 เทคนิคพรางตัวระดับ APT:

1. **Low and Slow Exfiltration (น้ำซึมบ่อทราย & Traffic Shaping):** จำกัดแบนด์วิดท์ขาออก (`Egress Rate Limiting`) ให้ต่ำกว่าเพดาน Volumetric Alert และตั้งเวลาทยอยส่งเฉพาะช่วงเวลาทำงานปกติ (`Business Hours`) ตลอดหลายเดือนให้กลมกลืนกับทราฟฟิกของพนักงาน
2. **Data Chunking & Strong Encryption:** บีบอัดและหั่นข้อมูลก้อนใหญ่เป็นชิ้นย่อยๆ (เช่น ชิ้นละ `50–100 MB`) เข้ารหัสด้วย `AES-256` และเปลี่ยนนามสกุลไฟล์ ทำให้ระบบ **Signature-based DLP** มองเห็นเป็นเพียงก้อนไบต์สุ่ม (`Randomized Data`) ที่อ่านคีย์เวิร์ดไม่ออก
3. **Living off the Cloud (อาศัยบริการคลาวด์ที่องค์กร Whitelist):** แทนที่จะส่งไปหา IP แปลกปลอมของแฮกเกอร์ซึ่งถูก Threat Intelligence บล็อกง่าย ผู้โจมตีเขียนสคริปต์อัปโหลดผ่าน API ของคลาวด์สาธารณะที่องค์กรอนุญาตอยู่แล้ว เช่น `AWS S3` (`*.amazonaws.com`), `Azure Blob`, `Google Drive`, หรือ `GitHub`
4. **Living off the Land (`LotL`):** ไม่ใช้ไบนารีมัลแวร์แปลกปลอมในการส่งไฟล์ แต่ใช้เครื่องมือมาตรฐานที่ติดมากับ OS เช่น `PowerShell`, `BITSAdmin`, `cURL`, หรือ `WMI` เพื่อหลบเลี่ยง Antivirus/EDR
5. **Protocol Tunneling & Obfuscation:** ซ่อนทราฟฟิกขาออกในพอร์ตที่องค์กรจำเป็นต้องเปิดเสมอ ได้แก่ **`HTTPS (TCP 443)`** (ซึ่งเป็นกล่องดำหากไม่เปิด SSL Inspection) และใช้ **`DNS TXT / ICMP Tunneling`** สำหรับซ่อนสัญญาณ C2 Heartbeat
6. **Pivot Routing (พักข้อมูลบนจุดบอดขอบเครือข่าย):** ไม่ยิงข้อมูลออกจาก Database Server โดยตรง แต่ย้ายข้อมูลภายใน (`Staging`) ไปพักไว้บนอุปกรณ์ขอบเครือข่ายที่มีนโยบายหละหลวมกว่า (เช่น `Print Server`, อุปกรณ์ `IoT`, หรือ `VPN Gateway` เก่า) แล้วจึงส่งออกสู่ภายนอก

---

## 3. สถาปัตยกรรมป้องกันการรั่วไหลระดับ 23 TB: `SSL/TLS Inspection` + `ML-Driven NTA` + `AD Tiering`

### 3.1 การเปิดกล่องดำ HTTPS ขาออกด้วย `SSL/TLS Inspection` แบบ DevSecOps
- **Forward Proxy / Secure Web Gateway (`SWG` / `NGFW`):** บังคับทราฟฟิกขาออก (`Egress`) ทั้งหมดต้องวิ่งผ่าน Proxy (`Default Deny Outbound` + `Allowlist Only`) เพื่อถอดรหัส ตรวจสอบด้วย Next-Gen DLP และเข้ารหัสใหม่ก่อนออกอินเทอร์เน็ต
- **Automated Root CA Deployment:** ใช้เครื่องมือ Configuration Management (`Ansible`, `Terraform`, `MDM`) กระจาย Enterprise Root Certificate ลงทุก Endpoint อัตโนมัติ
- **Policy-as-Code Exception List:** กำหนดรายการยกเว้นการถอดรหัส (เช่น หมวดธุรกรรมการเงินหรือข้อมูลสุขภาพตามกฎหมายความเป็นส่วนตัว) เป็นไฟล์โค้ดใน Git เพื่อทำ Version Control และตรวจสอบย้อนหลัง (`Audit Trail`) ได้ทุกบรรทัด

### 3.2 การจับผิด "น้ำซึมบ่อทราย" ด้วย `Network Traffic Analysis (NTA)` & `Network Chaos Engineering`
- **ML Behavioral Baselining:** ใช้ Machine Learning สร้างเส้นฐานพฤติกรรมรายแผนกและรายเซิร์ฟเวอร์ (เช่น เซิร์ฟเวอร์สถิติไม่เคยส่งข้อมูลออกนอกเครือข่ายเกินวันละ 50 MB หากจู่ๆ มี `Long-lived connection` หรือส่งออกสะสมวันละหลายสิบ GB ให้สั่ง **SOAR Network Isolation** ทันที)
- **Network Chaos Engineering ใน CI/CD:** สร้างสคริปต์จำลองการทำ Data Exfiltration แบบหั่นไฟล์เข้ารหัสยิงทดสอบระบบ SSL Inspection + NTA ขององค์กรอย่างสม่ำเสมอ เพื่อยืนยันว่าระบบตรวจจับยังไม่ตาบอดหลังการแก้กฎ Firewall (`IaC`)

### 3.3 การป้องกันการยึดครองทั้งโดเมนด้วย `AD Tiered Administration` & `Virtualization Hardening`
- **แบ่งชั้นผู้ดูแลระบบเด็ดขาด (`Tier 0 / Tier 1 / Tier 2`):** ห้ามนำบัญชีระดับ `Domain Admin (Tier 0)` ไปล็อกอินบนเซิร์ฟเวอร์ทั่วไป (`Tier 1`) หรือเครื่องลูกข่ายพนักงาน (`Tier 2`) เด็ดขาด เพื่อตัดวงจรการขโมย Hash (`Pass-the-Hash`) จากเครื่องลูกข่ายขึ้นไปยึด Domain Controller
- **Virtualization & Storage Hardening:** เปิด **`Lockdown Mode`** บน `VMware ESXi` / Hypervisor, จำกัดสิทธิ์ API ไม่ให้สั่งฟอร์แมตหรือลบ Storage Volume ขนาดใหญ่ได้ในคำสั่งเดียว, ปิดกั้นเครื่องมือ `LotL` (`PowerShell`, `WMI`, `cURL`) บนเซิร์ฟเวอร์ที่ไม่ได้ใช้งาน และแยกเครือข่ายบริหารจัดการ `Hypervisor + SAN/NAS` เข้าสู่วง **`Out-of-Band Management (OOBM)`** ที่ต้องเข้าผ่าน Jump Server (มี Session Recording + `FIDO2 Hardware MFA` + `Just-In-Time Access`) เท่านั้น

> 🔗 **อ่านต่อสถาปัตยกรรมห้องนิรภัยสำรองข้อมูลต้าน Wiper, ขั้นตอนกู้คืนระบบใน Cleanroom & แม่แบบร่าง TOR:**
> - [[สถาปัตยกรรม 3-2-1-1-0 Air-Gapped Cyber Vault, Cleanroom DR กู้ระบบจาก Wiper & แม่แบบร่าง TOR ด้าน Zero Trust-UEBA]]
