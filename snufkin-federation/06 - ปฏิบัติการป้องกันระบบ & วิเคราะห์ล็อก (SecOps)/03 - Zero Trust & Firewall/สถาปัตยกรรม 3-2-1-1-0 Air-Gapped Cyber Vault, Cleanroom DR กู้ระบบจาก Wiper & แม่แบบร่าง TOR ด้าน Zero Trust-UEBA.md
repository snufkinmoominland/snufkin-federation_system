---
title: "สถาปัตยกรรม 3-2-1-1-0 Air-Gapped Cyber Vault, Cleanroom DR กู้ระบบจาก Wiper & แม่แบบร่าง TOR ด้าน Zero Trust-UEBA"
type: Architecture, DR Playbook & TOR Specification
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - immutable-backup
  - air-gapped-vault
  - 3-2-1-1-0
  - disaster-recovery
  - cleanroom-recovery
  - wiper-resistance
  - zero-trust
  - micro-segmentation
  - cilium-ebpf
  - ueba
  - tor-specification
updated: 2026-12-09
---

# 🏦 สถาปัตยกรรม `3-2-1-1-0 Air-Gapped Cyber Vault`, `Cleanroom DR` กู้ระบบจาก Wiper & แม่แบบร่าง `TOR` ด้าน `Zero Trust`/`UEBA`

> **สมมติฐานการออกแบบ ("Assume Total Domain Compromise"):** มัลแวร์ทำลายล้าง (`Wiper Malware`) แตกต่างจาก Ransomware ตรงที่มุ่งทำลายข้อมูลและไฟล์สำรองทั้งหมดให้สิ้นซากทันทีที่ยึดสิทธิ์ `Domain Admin` ได้สำเร็จ สถาปัตยกรรมสำรองข้อมูลและเครือข่ายระดับองค์กรจึงต้องออกแบบให้ **แม้แฮกเกอร์ยึดครองระบบ Production และ Active Directory ได้ 100% ก็ยังลบข้อมูลในห้องนิรภัย (`Cyber Vault`) ไม่ได้แม้แต่ไบต์เดียว**

---

## 1. การทำ `Identity-Based Micro-Segmentation` บนเครือข่ายและ Kubernetes แบบ GitOps

เพื่อจำกัดรัศมีระเบิด (`Blast Radius`) ไม่ให้มัลแวร์ลุกลามข้ามเครื่องได้หลักหมื่นเครื่องเหมือนเคสเครือข่ายแบนราบ (`Flat Network`):

1. **จาก IP-Based สู่ Workload Identity & Labels:** บน Kubernetes ที่ IP ของ Pod เปลี่ยนตลอดเวลา ให้ประกาศ **`Default Deny All` `NetworkPolicy`** เป็น Baseline ในทุก Namespace แล้วอนุญาตเฉพาะคู่ที่ระบุ Label ชัดเจน (เช่น `app=frontend` คุยกับ `app=backend` เท่านั้น)
2. **Kernel-Level L7 Enforcement & `mTLS`:** ใช้ CNI ที่ขับเคลื่อนด้วย **eBPF** อย่าง **`Cilium`** (หรือ `Calico`) เพื่อคุมทราฟฟิกลึกถึงระดับ Layer 7 API Path (เช่น อนุญาต `GET` แต่บล็อก `POST`) คู่กับ **Service Mesh (`Istio` / `Linkerd`)** เข้ารหัส `Mutual TLS (mTLS)` ทุกการสื่อสารระหว่าง Container
3. **วงจรอัตโนมัติ 4 ขั้น (`GitOps Security Loop`):**
   - *Default Deny Baseline* ➔ *Shift-Left Policy Scan* (`OPA Gatekeeper` / `KubeLinter` บล็อก CI ทันทีหากเผลอเปิด Egress `0.0.0.0/0`) ➔ *Automated GitOps Sync* (`ArgoCD` / `Flux`) ➔ *Runtime Observability* (ส่ง Flow Logs จาก `Cilium Hubble` เข้า SIEM/SOAR เพื่อตัดการเชื่อมต่อ Pod ทันทีที่ตรวจพบพฤติกรรมรัน `nmap` สแกนพอร์ตเพื่อนร่วมคลัสเตอร์)

---

## 2. สถาปัตยกรรมห้องนิรภัย `3-2-1-1-0 Air-Gapped Immutable Cyber Vault`

ยกระดับสู่มาตรฐาน **`3-2-1-1-0`**: เก็บข้อมูล **3** สำเนา, บนสื่อ **2** ชนิดต่างกัน, อยู่นอกสถานที่ **1** ชุด, เป็น **Immutable / Air-gapped 1 ชุด**, และมีข้อผิดพลาด **0** รายการจากการทดสอบกู้คืนอัตโนมัติ

### 2.1 เกราะชั้นที่ 1 — `Immutable Storage (WORM: Write Once, Read Many)`
- **Linux Hardened Repository (สำหรับ On-Premise):** ใช้เซิร์ฟเวอร์ Linux ที่ **ไม่ได้เข้าร่วม Active Directory (`Non-Domain Joined`)**, ปิดสิทธิ์ `Root` ถาวร, และล็อกไฟล์สำรองในระดับ Filesystem ด้วยแฟล็ก `chattr +i` หรือ `XFS Block Cloning`
- **Object Lock (`Compliance Mode` สำหรับ Cloud / S3-Compatible):** เปิดโหมด `Compliance` ซึ่งปฏิเสธคำสั่ง API ลบหรือแก้ไขข้อมูลทุกรูปแบบจนกว่าจะครบ `Retention Period` แม้ผู้สั่งจะเป็นบัญชี `Cloud Root / Global Admin` เองก็ตาม
- **ป้องกันการโกงเวลา (`Time-Tampering Protection`):** แฮกเกอร์มักใช้เทคนิค *Time-travel attack* เร่งนาฬิการะบบให้ข้ามวันหมดอายุ Retention จึงต้องล็อกระบบเวลา (`NTP`) ของ Storage ให้อิงกับแหล่งเวลาฮาร์ดแวร์ที่เข้ารหัสแยกเฉพาะ ไม่อิงกับ NTP บนเครือข่ายหลักหรืออินเทอร์เน็ต

### 2.2 เกราะชั้นที่ 2 — `Pull-Based Logical Air-Gap` & `Physical Tape Vaulting`
- **กลับทิศทางจาก `Push` เป็น `Pull-Based Architecture`:** ห้ามให้ฝั่ง Production มีสิทธิ์ส่ง (`Push`) ข้อมูลเข้าหา Backup Server เด็ดขาด Firewall หน้าห้องนิรภัยต้องตั้ง **`Default Deny All Inbound`** จากเครือข่ายหลักทั้งหมด แล้วให้เซิร์ฟเวอร์ภายใน **Cyber Vault เป็นฝ่ายเปิดการเชื่อมต่อออกไปดึง (`Pull`)** ข้อมูลเข้ามาเองเฉพาะในช่วงหน้าต่างเวลาสั้นๆ (`Time-bound Backup Window` เช่น ตี 2 ถึงตี 3) เมื่อซิงก์เสร็จพอร์ตจะถูกตัดขาดทันที
- **Physical Air-Gap (`LTO Tape Vaulting`):** สำรองชุดวิกฤตลงม้วนเทป LTO แล้วสั่ง Eject นำออกจากเครื่องอ่านไปเก็บในตู้นิรภัยนอกสถานที่ (ตัดขาดทางไฟฟ้าและเครือข่าย 100%)

### 2.3 เกราะชั้นที่ 3 — `Zero Trust Vault IAM` & `Four-Eyes Principle`
- **Separate IAM Realm:** ระบบยืนยันตัวตนของ Cyber Vault ต้องแยกขาดจาก Active Directory ขององค์กร 100% พร้อมบังคับใช้ `OOBM` และ `Hardware-based MFA (FIDO2)`
- **Four-Eyes Principle (`Dual Authorization`):** คำสั่งที่มีผลกระทบรุนแรง (เช่น การอัปเดตเฟิร์มแวร์หรือการแก้ไขโครงสร้างโวลุ่ม) ต้องใช้ผู้ดูแลระบบระดับสูง **2 คนยืนยันตัวตนพร้อมกัน** จึงจะทำงานได้

---

## 3. กระบวนการทดสอบกู้คืนข้อมูลอัตโนมัติรายวัน (`Automated Recovery Verification` = `0` Errors)

เพื่อป้องกันฝันร้ายที่ไฟล์แบ็กอัปเสียหาย (`Corrupted`) หรือมีมัลแวร์แฝงตัวหลับใหลมาตั้งแต่ต้นทาง (`Sleeper Malware`):
1. **Isolated Fenced Sandbox:** ระบบสร้าง Virtual Network ปิดตายที่แยกขาดจากเครือข่าย Production 100%
2. **Read-Only Live Mount (`Instant VM Recovery`):** เมาท์อิมเมจแบ็กอัปแบบ `Read-Only` บูตขึ้นเป็น VM ใน Sandbox ทันทีโดยไม่แตะต้องข้อมูลต้นฉบับ
3. **Service-Level & Database Verification:** ไม่เช็กแค่บูต OS ติด แต่ตรวจสอบพอร์ตบริการจริง (`80`, `443`, `1433`) และรันสคริปต์ยิง `SQL Query` ยืนยันว่าตารางฐานข้อมูลไม่เกิดอาการ Corruption
4. **Deep Sleeper Malware Scanning:** นำเอนจิน Antivirus / EDR และกฎ YARA ล่าสุดเข้าไปสแกนทั้งเครื่องจำลองเพื่อหา Wiper หรือ Ransomware ที่อาจแฝงตัวมาก่อนวันแบ็กอัป
5. **Reporting & Teardown:** ทำลาย Sandbox คืนทรัพยากรและส่งรายงานยืนยันสถานะ `Recovery Point Verified (100% Clean)` ให้ทีมดูแลระบบทุกวัน

---

## 4. คู่มือกู้คืนระบบในห้องปลอดเชื้อ (`5-Phase Cleanroom Disaster Recovery`) หลัง Production ถูกทำลาย

> 🛑 **กฎเหล็กข้อที่ 1 ของ DR จากเหตุ Wiper / Ransomware:** **ห้ามนำ Immutable Backup ไปเสียบเชื่อมต่อกับเครือข่ายเดิมที่เพิ่งถูกโจมตีโดยเด็ดขาด!** เพราะมัลแวร์หรือแฮกเกอร์อาจยังฝัง Backdoor อยู่ในอุปกรณ์เครือข่ายและพร้อมทำลายระบบซ้ำทันที

1. **Phase 1 — Containment & Evidence Preservation:** ตัดขาดเครือข่าย Production เดิมทั้งหมด (`Air-gap`) เพื่อหยุดการลุกลาม และเก็บรักษาสถานะเครื่องเดิมแบบออฟไลน์ให้ทีม DFIR ดึง Log และ Memory/Disk Image หา Root Cause
2. **Phase 2 — Cleanroom Environment Provisioning (`IaC` + `Golden Images`):** ใช้ `Terraform` / `Ansible` สร้างสภาพแวดล้อมใหม่ที่สะอาดหมดจด (`Cleanroom VPC / Subnets`) และขึ้นเครื่อง OS / Application Server ใหม่จาก **Golden Image ต้นฉบับที่สะอาด** ผ่าน CI/CD (**ไม่นำ OS Image เก่าจาก Backup มาบูตใช้งานจริง** เพื่อป้องกัน Kernel Rootkit ที่ฝังตัวลึก)
3. **Phase 3 — Read-Only Mount & Threat Hunting:** เมาท์ Immutable Backup เข้าสู่ Cleanroom ในโหมด **`Read-Only` เท่านั้น** แล้วสแกนข้อมูลทั้งหมดด้วย EDR, Antivirus และ YARA Rules ล่าสุดเพื่อกำจัดมัลแวร์ที่หลับใหลอยู่ระหว่างช่วง Dwell Time
4. **Phase 4 — Tiered Restoration (กู้คืนแบบเรียงลำดับชั้น ห้ามดึงกลับพร้อมกัน):**
   - **`Tier 0 (Identity & Core Security)`:** กู้คืน/ตั้งระบบ Active Directory, DNS, และ MFA ขึ้นมาก่อนเป็นอันดับแรก **พร้อมบังคับรีเซ็ตรหัสผ่านของผู้ใช้และ Service Account ทั้งหมด (`Mass Password Reset` + หมุนคีย์ `krbtgt`)**
   - **`Tier 1 (Pure Core Data)`:** ดึงเฉพาะ **"ข้อมูลล้วนๆ" (Database Records / Files)** ที่สแกนสะอาดแล้ว เข้าสู่ Database Server ตัวใหม่ใน Cleanroom
   - **`Tier 2 (Applications)`:** นำแอปพลิเคชันที่เพิ่ง Deploy ใหม่จากโค้ดสะอาดมาเชื่อมต่อกับฐานข้อมูลและทดสอบในเครือข่ายปิด
5. **Phase 5 — Zero Trust Reconnection & 24/7 Hyper-care:** เปิดให้บริการภายใต้กฎ `Default Deny Micro-segmentation` พร้อมเฝ้าระวังระดับสูงสุด (`SOC + NTA Hyper-care 24/7`) เพื่อยืนยันว่าช่องโหว่เดิมถูกปิดสนิทแล้ว

---

## 5. แม่แบบข้อกำหนดทางเทคนิค (`TOR Specification`) ด้าน `Micro-Segmentation`, `Zero Trust` & `UEBA`

ออกแบบด้วยถ้อยคำเชิงวิศวกรรมที่ผูกกับ **เกณฑ์การทดสอบตรวจรับงานจริง (`Acceptance Testing`)** เพื่อป้องกันการตีความเลี่ยงบาลีของผู้เสนอราคา (เหมาะสำหรับองค์กรวิจัยเทคโนโลยีชีวภาพ การเงิน และโครงสร้างพื้นฐานสำคัญ):

### ส่วนที่ 1: ข้อกำหนดด้านสถาปัตยกรรมเครือข่ายและการแบ่งโซน (`Network & Micro-Segmentation`)
- **1.1** ผู้เสนอราคาจะต้องออกแบบและติดตั้งสถาปัตยกรรมเครือข่ายแบบแยกส่วนย่อย (`Micro-Segmentation`) โดยต้องสามารถแยกทราฟฟิกของฐานข้อมูลสำคัญ แอปพลิเคชันหลัก และผู้ใช้งานทั่วไปออกจากกันอย่างเด็ดขาด
- **1.2** ระบบควบคุมและกรองการรับส่งข้อมูล (`Firewall / Gateway`) จะต้องรองรับการกำหนดนโยบาย (`Policy`) ระดับแอปพลิเคชัน (`Layer 7`) และระดับตัวตนผู้ใช้งาน (`User / Workload Identity`) โดยไม่พึ่งพาเพียงการบล็อกหมายเลข IP หรือ VLAN เพียงอย่างเดียว
- **1.3** ระบบจะต้องบังคับใช้นโยบายการเชื่อมต่อขาออก (`Egress Filtering`) เป็นแบบปฏิเสธทั้งหมดเป็นค่าเริ่มต้น (`Default Deny`) และอนุญาตให้เชื่อมต่อออกได้เฉพาะแอปพลิเคชัน เซิร์ฟเวอร์ หรือโปรโตคอลที่ได้รับอนุมัติล่วงหน้า (`Allowlist`) ควบคู่กับความสามารถในการตรวจสอบทราฟฟิกเข้ารหัส (`TLS/SSL Inspection`)
- **1.4 (เกณฑ์ตรวจรับงาน):** ระหว่างการส่งมอบงาน ผู้เสนอราคาจะต้องแสดงผลการทดสอบเจาะระบบจำลอง (`Simulated Penetration Test`) เพื่อยืนยันว่าหากเครื่องในโซนผู้ใช้งานทั่วไปถูกควบคุม จะไม่สามารถเชื่อมต่อข้ามโซน (`Lateral Movement`) เข้าไปยังโซนข้อมูลสำคัญได้

### ส่วนที่ 2: ข้อกำหนดด้านสถาปัตยกรรมความน่าเชื่อถือศูนย์ (`Zero Trust Architecture`)
- **2.1** ระบบจะต้องไม่เชื่อถืออุปกรณ์หรือผู้ใช้งานใดๆ โดยปริยาย (`Never Trust, Always Verify`) ทุกการร้องขอเข้าถึงระบบภายใน ไม่ว่าจะมาจากเครือข่ายภายในหรือภายนอกองค์กร จะต้องถูกตรวจสอบตัวตนและสิทธิ์อย่างสมบูรณ์ในทุกเซสชัน
- **2.2** ผู้เสนอราคาจะต้องนำเสนอโซลูชันที่รองรับและสามารถบังคับใช้การยืนยันตัวตนแบบหลายปัจจัย (`Multi-Factor Authentication - MFA` ที่ทนทานต่อการฟิชชิง เช่น มาตรฐาน `FIDO2`) สำหรับผู้ใช้งานทุกระดับที่ต้องการเข้าถึงข้อมูลสำคัญ
- **2.3** ระบบจะต้องมีความสามารถในการตรวจสอบสถานะความปลอดภัยของอุปกรณ์ (`Device Posture Check`) เช่น ระดับแพตช์ของระบบปฏิบัติการและสถานะการทำงานของโปรแกรมป้องกันมัลแวร์/EDR ก่อนพิจารณาอนุญาตให้เข้าถึงเครือข่าย
- **2.4** ระบบบริหารจัดการสิทธิ์จะต้องรองรับการให้สิทธิ์แบบจำกัดเวลาตามความจำเป็น (`Just-In-Time Access`) และให้สิทธิ์ขั้นต่ำสุด (`Least Privilege`) โดยไม่อนุญาตให้มีการตั้งค่าสิทธิ์ผู้ดูแลระบบระดับสูงแบบถาวร (`Standing Privileges`) ทิ้งไว้สำหรับระบบที่เก็บข้อมูลสำคัญ

### ส่วนที่ 3: ข้อกำหนดด้านระบบวิเคราะห์พฤติกรรมผู้ใช้และเครือข่าย (`User and Entity Behavior Analytics - UEBA`)
- **3.1 การสร้างเส้นฐานพฤติกรรม (`Baselining`):** ระบบจะต้องใช้เทคโนโลยีปัญญาประดิษฐ์ (`AI`) หรือ `Machine Learning` ในการเรียนรู้และสร้างเส้นฐานพฤติกรรมปกติ (`Normal Behavior Baseline`) ของผู้ใช้งาน อุปกรณ์ เซิร์ฟเวอร์ และบัญชีบริการ (`Service Accounts`) ภายในองค์กรได้โดยอัตโนมัติ โดยไม่ต้องพึ่งพาการเขียนเงื่อนไขด้วยมือ (`Rule-based`) เพียงอย่างเดียว
- **3.2 การตรวจจับความผิดปกติ (`Anomaly Detection`):** ระบบจะต้องสามารถตรวจจับพฤติกรรมที่เบี่ยงเบนไปจากเส้นฐานปกติได้อย่างแม่นยำ เช่น การดาวน์โหลดหรือถ่ายโอนข้อมูลงานวิจัยและข้อมูลเชิงพาณิชย์ในปริมาณผิดปกติ (รวมถึงแบบทยอยส่งต่อเนื่อง `Low-and-Slow`), การเข้าสู่ระบบในเวลาผิดวิสัย, หรือการเข้าถึงจากพิกัดเครือข่ายที่เชื่อมโยงกันไม่ได้ในเวลาอันสั้น (`Impossible Travel`)
- **3.3 การตรวจจับภัยคุกคามภายในและการลอบขยายขอบเขต (`Insider Threat & Lateral Movement`):** ระบบจะต้องสามารถวิเคราะห์และแจ้งเตือนความพยายามยกระดับสิทธิ์ (`Privilege Escalation`) แบบผิดปกติ และการพยายามสแกนหรือเชื่อมต่อแพร่กระจายไปยังเซิร์ฟเวอร์ฐานข้อมูลข้างเคียงโดยไม่ได้รับอนุญาต
- **3.4 การประเมินความเสี่ยงและลดการแจ้งเตือนซ้ำซ้อน (`Risk Scoring & Prioritization`):** ระบบจะต้องสามารถคำนวณคะแนนความเสี่ยง (`Risk Score`) ของแต่ละพฤติกรรมหรือบัญชีผู้ใช้งานเพื่อจัดลำดับความสำคัญ และมีกลไกลดปริมาณการแจ้งเตือนที่ผิดพลาด (`False Positive`)
- **3.5 การตอบสนองอัตโนมัติและการทำงานร่วมกับระบบอื่น (`Automated Response & Integration`):** ระบบจะต้องสามารถเชื่อมต่อผ่าน API กับโครงสร้างพื้นฐานด้านความปลอดภัยหลักขององค์กร (เช่น ระบบ IAM/AD, Firewall, หรือ EDR) เพื่อสั่งระงับเหตุโดยอัตโนมัติเมื่อพบความเสี่ยงระดับวิกฤต เช่น การล็อกบัญชีชั่วคราว หรือการตัดการเชื่อมต่ออุปกรณ์ต้องสงสัยออกจากเครือข่ายทันที

> 🔗 **อ่านคู่กับกรณีศึกษาต้นทางและแม่แบบ TOR ด้าน Third-Party API Security:**
> - [[กรณีศึกษาเจาะระบบ Rosstat (23TB) & ศาลรัสเซีย Pravosudye (Wiper) - กลไก Low-and-Slow Exfiltration, AD Tiering & CII Defense]]
> - [[คู่มือจัดการความเสี่ยงคู่ค้า (Third-Party VRM) & แม่แบบร่าง TOR ด้าน API Security, SLA, Right to Audit และบทปรับ]]
