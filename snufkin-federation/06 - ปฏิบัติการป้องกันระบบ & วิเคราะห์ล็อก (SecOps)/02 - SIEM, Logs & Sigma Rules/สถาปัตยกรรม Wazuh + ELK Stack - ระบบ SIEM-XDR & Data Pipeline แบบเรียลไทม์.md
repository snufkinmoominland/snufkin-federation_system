---
title: "สถาปัตยกรรม Wazuh + ELK Stack: ระบบ SIEM/XDR โอเพนซอร์ส & มุมมอง Real-Time Data Pipeline (ETL)"
type: Concept
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - wazuh
  - elk-stack
  - elasticsearch
  - logstash
  - kibana
  - filebeat
  - siem
  - xdr
  - data-engineering
updated: 2026-12-04
---

# 📡 สถาปัตยกรรม Wazuh + ELK Stack: ระบบ SIEM/XDR โอเพนซอร์ส & มุมมอง Real-Time Data Pipeline (ETL)

> การผสาน **Wazuh** เข้ากับ **ELK (Elastic Stack)** ช่วยสร้างแพลตฟอร์มเฝ้าระวังความปลอดภัยระดับองค์กร (**SIEM**) และตรวจจับ/ตอบสนองภัยคุกคาม (**XDR**) แบบโอเพนซอร์สที่รองรับข้อมูลระดับ Terabytes–Petabytes ได้แบบเรียลไทม์

---

## 1. สถาปัตยกรรมการไหลของข้อมูล (End-to-End Data Flow)

```mermaid
flowchart LR
    A["Wazuh Agents\n(Linux / Windows / macOS / Cloud)"] --> B["Wazuh Manager\n(Decoders + Rules Engine)"]
    B -->|"alerts.json"| C["Filebeat\n(Lightweight Shipper)"]
    C --> D["Logstash (Optional)\n(Filter / GeoIP Enrichment)"]
    C --> E["Elasticsearch / Wazuh Indexer\n(Inverted Index Storage)"]
    D --> E
    E --> F["Kibana / Wazuh Dashboard\n(MITRE ATT&CK, PCI DSS, Hunting)"]
```

1. **Wazuh Agents:** ติดตั้งบนเครื่องปลายทางเพื่อเก็บ System/App Logs, ตรวจจับการดัดแปลงไฟล์ (**FIM**), ตรวจหา Rootkit และสแกนช่องโหว่ส่งกลับไปที่ศูนย์กลาง
2. **Wazuh Manager:** ถอดรหัสข้อมูลดิบด้วย **Decoders** แล้วเทียบกับ **Rules Engine** เมื่อพบร่องรอยผิดปกติจะสร้างแจ้งเตือนลงไฟล์ `alerts.json`
3. **Filebeat:** ติดตั้งอยู่บนเครื่อง Wazuh Manager ทำหน้าที่อ่าน `alerts.json` แล้วส่งต่ออย่างปลอดภัยไปยัง Backend
4. **Logstash (ตัวเลือกเสริม):** เครื่องจักรประมวลผลตรงกลางสำหรับกรองขยะ แยกฟิลด์ หรือเพิ่มบริบท (**Enrichment** เช่น แปลง IP เป็นพิกัดภูมิศาสตร์ **GeoIP**) รวมถึงรับ Log จากระบบอื่นอย่าง Firewall, Suricata หรือ Zeek มารวมกัน
5. **Elasticsearch:** จัดเก็บและสร้างดัชนีแบบ **Inverted Index** ทำให้ค้นหาข้อความ (Full-text Search) ในกองข้อมูลมหาศาลได้ในเสี้ยววินาที
6. **Kibana (+ Wazuh Plugin):** หน้าจอ Dashboard สำเร็จรูปพร้อมแผนที่ **MITRE ATT&CK**, รายงานมาตรฐาน **PCI DSS** และการบริหารจัดการช่องโหว่

---

## 2. จุดเปลี่ยนสำคัญตั้งแต่ Wazuh 4.3+ (Native Stack vs ELK ดั้งเดิม)

จากการปรับเปลี่ยนสัญญาอนุญาต (Licensing) ของฝั่ง Elastic ทาง Wazuh จึงพัฒนา Native Stack ของตัวเองขึ้นมาจากฐานของ **OpenSearch**:
- **`Wazuh Indexer`** (ทำหน้าที่แทน Elasticsearch)
- **`Wazuh Dashboard`** (ทำหน้าที่แทน Kibana)

### แนวทางตัดสินใจเลือกใช้งาน
- **กรณีองค์กรมีคลัสเตอร์ ELK เดิมอยู่แล้ว:** สามารถเชื่อมต่อ Wazuh เข้ากับ ELK เดิมได้ไร้รอยต่อ เพียงตั้งค่า `Filebeat` บน Wazuh Manager ให้ชี้ไปยังโหนด Elasticsearch และติดตั้งปลั๊กอิน Wazuh บน Kibana
- **กรณีสร้างระบบใหม่ตั้งแต่ศูนย์ (Greenfield):** แนะนำให้ติดตั้ง **Wazuh Indexer + Wazuh Dashboard** ของมันเองโดยตรง เพราะเป็นโอเพนซอร์สฟรี 100% และจูนโครงสร้างข้อมูลให้เข้ากับ Wazuh มาตั้งแต่ต้น

---

## 3. มุมมองด้านวิศวกรรมข้อมูล (Data Engineering & ETL Pipeline Lens)

หากมองผ่านเลนส์ของสาย **Data Engineering** ระบบชุดนี้คือสถาปัตยกรรม **Real-Time ETL Pipeline** สำหรับข้อมูลอนุกรมเวลา (**Time-Series Data**):

| องค์ประกอบ | บทบาทด้าน Data Engineering | กลไกการทำงานหลัก |
| :--- | :--- | :--- |
| **Wazuh** | **Data Collection & Normalization** | รวบรวม Unstructured Raw Logs มาสกัดฟิลด์ผ่าน Decoder และแปลงให้อยู่ในโครงสร้าง JSON มาตรฐานเดียวกัน |
| **Filebeat & Logstash** | **Data Routing, Cleansing & Enrichment** | ลำเลียงข้อมูลน้ำหนักเบา คัดกรองข้อมูลขยะ และเติมคุณค่าข้อมูล (เช่น GeoIP, Threat Intel Lookup) |
| **Elasticsearch** | **Big Data NoSQL Storage & Indexing** | จัดเก็บแบบ Non-relational ด้วย **Inverted Index** รองรับการสืบค้นเงื่อนไขซับซ้อนระดับ Petabytes |
| **Kibana** | **BI Visualization & ML Analytics** | ทำ Data Aggregation สรุปสถิติ สร้างกราฟแนวโน้ม (Trend Analysis) และรัน **Anomaly Detection** ด้วย Machine Learning |

---

## 4. ตัวอย่างการประยุกต์ใช้งานจริงทางไซเบอร์

1. **Advanced Threat Hunting:** เชื่อมโยง Access Log ของเว็บเซิร์ฟเวอร์เข้ากับ Endpoint Alert ของ Wazuh เพื่อดูว่าการยิง XSS (`alert(1)`) หรือ LFI ถูกลุกลามต่อจนกลายเป็น Remote Code Execution (RCE) บนโฮสต์หรือไม่
2. **Active Response (การตอบสนองอัตโนมัติ):** สั่งให้ Wazuh บล็อก IP ผู้โจมตีผ่าน `iptables` / `netsh` อัตโนมัติทันทีที่เกิด Alert ระดับวิกฤต (ดูคู่มือตั้งค่าเต็มใน [[คู่มือ Wazuh Active Response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & PowerShell STDIN]])
3. **Unified Log Correlation:** รวม Log จาก Firewall, AWS CloudTrail และ Wazuh Endpoint ไว้ในคลัสเตอร์เดียวกันเพื่อไล่เรียงเส้นทางการโจมตีตั้งแต่ต้นจนจบ
