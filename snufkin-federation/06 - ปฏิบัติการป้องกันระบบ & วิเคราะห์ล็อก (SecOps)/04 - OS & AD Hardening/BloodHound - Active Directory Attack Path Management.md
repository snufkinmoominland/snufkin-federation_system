---
title: "เครื่องมือที่ 7: BloodHound (Active Directory Attack Path Management)"
type: Tool
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - bloodhound
  - active-directory
  - entra-id
  - attack-path
  - pentesting
  - ad-hardening
updated: 2026-12-04
---

# 🩸 เครื่องมือที่ 7: BloodHound (Active Directory Attack Path Management)

> เชื่อมโยงกลับสู่แผนที่หลัก: [[Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)]]

เครื่องมือเปลี่ยนเกมในสาย **Active Directory & Internal Network Security** สำหรับมองเห็นเส้นทางการยกระดับสิทธิ์ในเครือข่ายองค์กรขนาดใหญ่ ทั้งในมุมผู้ทดสอบเจาะระบบและผู้ดูแลระบบฝั่งป้องกัน

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — BloodHound (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**BloodHound** คือเครื่องมือวิเคราะห์ความสัมพันธ์และค้นหาเส้นทางการโจมตีภายในระบบ **Microsoft Active Directory (AD)** และ **Entra ID (Azure AD)** โดยใช้ทฤษฎีกราฟ (Graph Theory) ใช้ตอบคำถามสำคัญว่า:
> *"จากบัญชีผู้ใช้ธรรมดา (Low-privileged User) เพียงบัญชีเดียวที่เข้าถึงได้ มีเส้นทางสิทธิ์ (Permissions / Group Memberships / Sessions) ที่ซับซ้อนเชื่อมโยงไปจนถึงสิทธิ์ระดับ Domain Admin ได้อย่างไรบ้าง?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
Active Directory ในองค์กรขนาดใหญ่มักมีผู้ใช้งาน คอมพิวเตอร์ กลุ่มสิทธิ์ และ ACLs นับหมื่นรายการที่เชื่อมโยงกันยุ่งเหยิง BloodHound แบ่งการทำงานเป็น 2 ส่วนหลัก:
- **Ingestors / Collectors (ตัวเก็บข้อมูล):** โปรแกรมขนาดเล็ก (เช่น `SharpHound` บน Windows หรือ `bloodhound-python` บน Kali) ที่ใช้โปรโตคอลมาตรฐาน (`LDAP`, `SMB`, `MSRPC`, `SAMR`) สอบถามโครงสร้างจาก Domain Controller และเครื่องลูกข่าย ออกมาเป็นไฟล์ JSON ประกอบด้วย:
  - **Nodes (จุด):** Users, Groups, Computers, GPOs, OUs, Domains
  - **Edges (เส้นเชื่อมความสัมพันธ์):** `MemberOf`, `AdminTo` (สิทธิ์ Local Admin), `HasSession` (ใครล็อกอินค้างอยู่ที่เครื่องไหน), `GenericAll`, `WriteDacl`, `ForceChangePassword`
- **Graph Database Engine (Neo4j) & Visualization:** นำไฟล์ JSON ทั้งหมดเข้าฐานข้อมูลกราฟ **Neo4j** เพื่อคำนวณหา **Shortest Path (เส้นทางที่สั้นที่สุด)** จากจุดเริ่มต้น (Owned Principal) ไปยังเป้าหมายสำคัญ (เช่น `Domain Admins` หรือ `Enterprise Admins`)

### 3. ขั้นตอนการใช้งานและคำสั่งหลัก
1. **เก็บข้อมูลจากเครือข่าย AD ฝั่ง Kali Linux (ด้วย `bloodhound-python`):**
   ```bash
   bloodhound-python -u 'j.doe' -p 'Password123!' -ns 10.10.10.10 -d corp.local -c All --zip
   ```
   - `-ns`: ระบุ IP ของ Domain Controller (DNS Server)
   - `-c All`: เก็บข้อมูลครบทุกหมวด (Group, LocalAdmin, Session, Trusts, ACL) และบีบอัดเป็นไฟล์ `.zip`
2. **เปิดฐานข้อมูลและหน้าแสดงผลกราฟ:**
   ```bash
   sudo neo4j start
   bloodhound
   ```
3. **วิเคราะห์เส้นทางในหน้ากราฟ (Pre-built Queries):**
   - ลากไฟล์ `.zip` โยนใส่หน้าต่าง BloodHound เพื่อนำเข้าข้อมูล
   - คลิกขวาที่ User หรือ Computer ที่ยึดได้แล้วเลือก **Mark User/Computer as Owned**
   - ใช้แท็บ **Analysis** เลือกคำสั่งสำเร็จรูป เช่น:
     - *Shortest Paths to Domain Admins from Owned Principals*
     - *Find Principals with DCSync Rights*
     - *Find AS-REP Roastable / Kerberoastable Users*

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **การเก็บข้อมูลโหมด Session สร้างทราฟฟิกจำนวนมาก:** การไล่ถามทุกเครื่องว่าใครล็อกอินค้างอยู่ (`Session collection`) จะยิง SMB/RPC ไปยังทุกคอมพิวเตอร์ในโดเมน ซึ่งกระตุ้นการแจ้งเตือนของ EDR หรือ Honey Tokens ได้ง่าย (หากต้องการความเงียบ ควรใช้ `-c DCOnly` เพื่อคุยกับ Domain Controller เพียงเครื่องเดียวก่อน)
- **เวอร์ชันของ Collector กับ BloodHound GUI ไม่ตรงกัน:** หากใช้ `SharpHound` หรือ `bloodhound-python` เวอร์ชันต่างจาก BloodHound GUI / BloodHound Community Edition (BHCE) โครงสร้าง JSON อาจไม่รองรับกันและอัปโหลดไม่เข้า
- **มองข้ามสิทธิ์ ACL เล็กๆ น้อยๆ:** เส้นทางที่พบบ่อยที่สุดใน AD จริงมักเกิดจากการตั้งค่า ACL พลาด เช่น กลุ่มแผนก IT มีสิทธิ์ `GenericWrite` หรือ `AddMember` เหนือกลุ่มที่มีสิทธิ์สูงกว่าอีกทอดหนึ่ง

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** ระบบตรวจจับใน AD (เช่น Microsoft Defender for Identity) จะเห็นการยิง LDAP Query ขนาดใหญ่ผิดปกติที่ดึง Attribute ทั้งหมดของ User/Computer/GPO ในเวลาอันสั้น รวมถึงการกวาดเชื่อมต่อพอร์ต `445 (SMB)` ไปยังเครื่องลูกข่ายจำนวนมากพร้อมกัน
- **แนวทางรับมือ:** ฝั่งผู้ดูแลระบบสามารถใช้ BloodHound ตรวจสอบเครือข่ายตัวเอง (**Defensive Auditing**) เพื่อตัดเส้นทางสิทธิ์ที่ไม่จำเป็น (**Tiering Model**), ถอดสิทธิ์ Local Admin ที่ซ้ำซ้อน, บังคับใช้ **Protected Users Group** สำหรับบัญชีระดับสูง และเปิดการตรวจจับ LDAP Enumeration ที่ผิดปกติ

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **NetExec (`nxc` / อดีต CrackMapExec) — ตัวเปิดทางต้นน้ำและตัวลงมือตามเส้นทางที่ BloodHound ชี้เป้า**
   - ใช้ `nxc smb` ตรวจสอบรหัสผ่านที่ได้มาว่าใช้กับเครื่องไหนได้บ้าง และเมื่อ BloodHound ชี้ว่า User A มีสิทธิ์ `AdminTo` บน Server B ก็ใช้ `nxc` สั่งรันคำสั่งหรือดึงรหัสผ่านต่อทันที
2. **Impacket (`secretsdump.py`, `dacledit.py`, `rbcd.py`) — ชุดเครื่องมือลงมือเจาะตามเส้นทาง ACL ที่ค้นพบ**
   - BloodHound เป็นตัว "วิเคราะห์และชี้เป้า" เมื่อกราฟฟ้องว่ามีสิทธิ์ `WriteDacl` หรือ `GenericAll` ผู้ทดสอบจะหยิบชุด **Impacket** มาแก้ไขสิทธิ์ เพิ่มตัวเองเข้ากลุ่ม หรือทำ DCSync เพื่อยึด Domain Admin
3. **Responder — ตัวหาบัญชีเริ่มต้น (Initial Foothold) ก่อนนำไปรัน BloodHound**
   - หากยังไม่มีบัญชีโดเมนเลย ในวง LAN มักเปิด `Responder` ดักจับ LLMNR/NBT-NS/mDNS เพื่อเก็บค่า NTLMv2 Hash แล้วส่งให้ [[Hashcat - Password Recovery & Hash Auditing|Hashcat]] ถอดรหัสมาใช้เปิดประตูเข้า BloodHound
4. **PingCastle — ตัวทดแทนฝั่งผู้ดูแลระบบสำหรับประเมินคะแนนความเสี่ยง AD ภาพรวม**
   - สแกนโครงสร้าง AD ทั้งหมดแล้วสรุปออกมาเป็น **รายงานประเมินความเสี่ยงพร้อมคะแนน (Maturity Score)** แบ่งตามหมวดหมู่ (Stale Objects, Privileged Accounts, Trusts) เหมาะสำหรับทำแผนปรับปรุงเสนอผู้บริหาร
