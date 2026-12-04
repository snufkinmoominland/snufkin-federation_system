---
title: "เครื่องมือที่ 9: OWASP Amass (Attack Surface Mapping & Asset Discovery)"
type: Tool
category: "04 - คลังแสง Kali Linux & เครื่องมือสายเจาะ"
tags:
  - amass
  - owasp
  - osint
  - recon
  - attack-surface
  - subdomain-enumeration
updated: 2026-12-04
---

# 🌐 เครื่องมือที่ 9: OWASP Amass (Attack Surface Mapping & Asset Discovery)

> เชื่อมโยงกลับสู่แผนที่หลัก: [[Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)]]

เครื่องมือมาตรฐานหลักในหมวด **OSINT & External Attack Surface Discovery** สำหรับการทำ Subdomain Enumeration และทำแผนที่โครงสร้างเครือข่ายขององค์กรจากภายนอกก่อนเริ่มแตะต้องระบบจริง

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — OWASP Amass (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**OWASP Amass** คือเครื่องมือทำแผนที่พื้นผิวการโจมตีภายนอก (External Attack Surface Mapping) และค้นหาโดเมนย่อยแบบเชิงลึก ใช้ตอบคำถามสำคัญในระยะ Reconnaissance ว่า:
> *"องค์กรเป้าหมายมีโดเมนย่อย เซิร์ฟเวอร์ ที่อยู่ IP และช่วงหมายเลขระบบอัตโนมัติ (ASN) อะไรเปิดอยู่บนอินเทอร์เน็ตบ้าง รวมถึงมีระบบเก่าที่ถูกลืม (Shadow IT) หลุดรอดจากการดูแลหรือไม่?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
Amass ผสานแหล่งข้อมูลและเทคนิคทางเครือข่ายหลายชั้นเข้าด้วยกันแล้วจัดเก็บเป็นฐานข้อมูลความสัมพันธ์ (Graph Database):
- **Passive Data Aggregation:** ดึงข้อมูลจากแหล่งสาธารณะนับสิบแห่งพร้อมกันโดยไม่ส่งแพ็กเก็ตไปแตะเซิร์ฟเวอร์เป้าหมายเลย เช่น Certificate Transparency Logs (`crt.sh`), Search Engines, Web Archives (Wayback Machine), DNS Aggregators (VirusTotal, SecurityTrails, Shodan) และฐานข้อมูล BGP/ASN
- **Active DNS Enumeration & Zone Transfers:** เมื่อเปิดโหมด Active จะทดสอบ DNS Zone Transfer (`AXFR`), ดึงข้อมูลจากใบรับรอง SSL/TLS (Subject Alternative Names - SANs) บนพอร์ต 443 และทำ DNS Brute-forcing ความเร็วสูง
- **DNS Permutations & Alterations:** นำชื่อ Subdomain ที่พบแล้วมาสร้างคำผสมอัตโนมัติ (เช่น เจอ `api.corp.com` จะลองสร้าง `api-dev.corp.com`, `api-staging.corp.com`, `api2.corp.com`) เพื่อค้นหาระบบทดสอบที่ไม่ได้เผยแพร่ลิงก์สู่สาธารณะ
- **ASN & Netblock Correlation:** เชื่อมโยงชื่อโดเมนเข้ากับหมายเลข IP และช่วงเครือข่าย (CIDR / ASN) เพื่อแยกแยะว่าเครื่องไหนโฮสต์อยู่บน Cloud (AWS/Azure/GCP) และเครื่องไหนอยู่ใน Data Center ขององค์กรเอง

### 3. ชุดคำสั่งหลักและการใช้งานจริง
- **โหมด Passive ล้วน (เงียบสนิท ไม่แตะระบบเป้าหมาย):**
  ```bash
  amass enum -passive -d example.com -o passive_subs.txt
  ```
- **โหมด Active แบบครบเครื่องพร้อมบันทึกผลลงฐานข้อมูลกราฟ:**
  ```bash
  amass enum -active -d example.com -ip -src -dir ./amass_db
  ```
  - `-ip`: แสดงหมายเลข IP ที่ Resolve ได้ประกบคู่กับ Subdomain ทันที
  - `-src`: แสดงแหล่งที่มาที่ค้นพบข้อมูลนั้น (เช่น CertSpotter, AlienVault, Brute Forcing)
- **สืบค้นช่วง IP และระบบเครือข่ายจากชื่อองค์กรหรือ ASN (`intel` subcommand):**
  ```bash
  amass intel -org "Example Corp"
  amass intel -asn 13335 -whois
  ```
- **เรียกดูผลลัพธ์ย้อนหลังจากฐานข้อมูลที่เก็บไว้:**
  ```bash
  amass db -dir ./amass_db -names -d example.com
  ```

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **รัน Amass โดยไม่ใส่ API Keys ในไฟล์คอนฟิก:** แหล่งข้อมูลชั้นดีจำนวนมาก (Shodan, Censys, SecurityTrails, VirusTotal, GitHub) ต้องใส่ API Key ฟรีในไฟล์คอนฟิก หากไม่ใส่ ผลลัพธ์ที่ได้อาจหายไปเกินครึ่ง
- **ทำ DNS Brute-force หนักเกินไปทำให้ Router บ้านหรือ DNS Resolver แฮงก์:** Amass ยิง DNS Query พร้อมกันจำนวนมาก อาจทำให้ State Table ของ Router เล็กๆ เต็มหรือถูก ISP บล็อกพอร์ต 53 ชั่วคราว ควรกำหนด Public DNS Resolvers (`-rf resolvers.txt`) และควบคุมความเร็ว (`-max-dns-queries`)
- **ได้รายชื่อ Subdomain เป็นพันชื่อแล้วไล่เปิดทีละอันด้วยมือ:** รายชื่อจาก Passive Source มักมีโดเมนเก่าที่ปิดไปแล้ว (`NXDOMAIN`) ปนอยู่มาก ต้องนำไปกรองต่อด้วยเครื่องมือตรวจสอบความพร้อมใช้งานก่อนเสมอ

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** ในโหมด `-passive` ระบบขององค์กรเป้าหมายจะ **ไม่เห็นทราฟฟิกหรือ Log ใดๆ เลย** ส่วนในโหมด `-active` จะเห็นการยิง DNS Query จำนวนมาก (รวมถึงคำขอ `AXFR`) พุ่งเข้าสู่ Authoritative DNS Server
- **แนวทางรับมือ:** ปิดการอนุญาตทำ **DNS Zone Transfer (AXFR)** กับ IP ภายนอก, ทำ **Asset Inventory** อย่างสม่ำเสมอเพื่อปิดโดเมนเก่าหรือถอน CNAME ที่ชี้ไปยังบริการ Cloud ที่ยกเลิกไปแล้ว (ป้องกัน **Subdomain Takeover**), และใช้ Wildcard Certificate แทนการออกใบรับรอง Public SSL แยกชื่อระบบภายในทีละตัว

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **`subfinder` (ProjectDiscovery) — ตัวทดแทนเมื่อต้องการความเร็วสูงและผลลัพธ์ที่กระชับ**
   - Amass เก็บข้อมูลละเอียดลึกแต่ใช้เวลานาน ส่วน `subfinder` เน้นความเร็วและการต่อท่อ CLI Pipeline (`subfinder -d example.com -silent`) หน้างานจริงมักรันทั้งสองตัวแล้วนำรายชื่อมารวมกัน (`sort -u`)
2. **`httpx` — ตัวต่อยอดหน้าด่านสำหรับคัดกรองว่า Subdomain ไหน "ยังมีชีวิต" และเปิดเว็บอยู่**
   - ส่งต่อผลลัพธ์เข้า `httpx -l subs.txt -title -tech-detect -status-code` เพื่อตัดโดเมนที่ตายแล้วทิ้ง และคัดเฉพาะ URL ที่ตอบกลับ HTTP/HTTPS พร้อมระบุเทคโนโลยีที่รันอยู่ (Nginx, WordPress, Tomcat)
3. **`dnsx` / `massdns` — ตัวต่อยอดสำหรับตรวจสอบ DNS Resolution และกรอง Wildcard DNS**
   - กรองโดเมนที่ตั้งค่า Wildcard DNS (`*.example.com`) ออกเพื่อลด False Positive และค้นหาโอกาสเกิดช่องโหว่ Subdomain Takeover จาก CNAME ที่ชี้ค้างไว้
4. **Nuclei — ตัวต่อยอดปลายน้ำสำหรับสแกนช่องโหว่ที่รู้จักแล้วบนเป้าหมายทั้งหมดพร้อมกัน**
   - เมื่อได้ Live Web URLs จาก `amass` ➔ `httpx` แล้ว ส่งต่อเข้า `nuclei -l live_urls.txt` เพื่อกวาดหาช่องโหว่ร้ายแรง (CVEs), ไฟล์คอนฟิกหลุดเปิดสาธารณะ (`.env`, `.git`), และ Default Credentials ในคราวเดียว
