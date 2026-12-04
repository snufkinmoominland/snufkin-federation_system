---
title: "เปรียบเทียบโครงสร้างเครือข่าย OSI Model (7 ชั้น) vs TCP/IP Stack (4 ชั้น)"
type: Concept
category: "01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux"
tags:
  - osi-model
  - tcp-ip
  - networking-basics
  - protocols
  - packet-analysis
updated: 2026-12-04
---

# 🌐 เปรียบเทียบโครงสร้างเครือข่าย OSI Model (7 ชั้น) vs TCP/IP Stack (4 ชั้น)

![OSI Model vs TCP/IP Stack](../../Clippings/osi-model-vs-tcp-ip-stack.jpg)

---

## ตารางเทียบชั้นต่อชั้น หน่วยข้อมูล (PDU) โปรโตคอล และมุมมองด้านความปลอดภัย

| ชั้น OSI Model (7 Layers) | หน่วยข้อมูล (PDU) | โปรโตคอลและเทคโนโลยีหลัก | เทียบกับ TCP/IP Stack (4 Layers) | ตัวอย่างภัยคุกคาม & การป้องกันในแต่ละชั้น |
| :--- | :---: | :--- | :--- | :--- |
| **7. Application** | Data | `HTTP`, `DNS`, `FTP`, `SMTP` | **4. Application** | SQLi, XSS, DNS Spoofing, Phishing ➔ ป้องกันด้วย **WAF**, Secure Coding, DMARC |
| **6. Presentation** | Data | การเข้ารหัสและแปลงข้อมูล (`TLS/SSL`) | **4. Application** | SSL Stripping, Weak Cipher ➔ บังคับใช้ **TLS 1.3** / HTTPS |
| **5. Session** | Data | การจัดการจังหวะการเชื่อมต่อ (`TLS/SSL`, Session Tokens) | **4. Application** | Session Hijacking / AitM ➔ ใช้ HttpOnly/Secure Cookies & **Passkeys (FIDO2)** |
| **4. Transport** | **Segment** (TCP) / Datagram (UDP) | `TCP`, `UDP` (Ports `0–65535`) | **3. Transport** | SYN Flood, Port Scanning ➔ ป้องกันด้วย **Stateful Firewall**, SYN Cookies |
| **3. Network** | **Packet** | `IP` (IPv4/IPv6), `ICMP` | **2. Internet** | IP Spoofing, ICMP Tunneling, Routing Attacks ➔ ป้องกันด้วย **Network Segmentation / ACLs** |
| **2. Data Link** | **Frame** | MAC Address, `ARP`, VLAN, Wi-Fi (802.11) | **1. Network Access** | ARP Spoofing, Deauth Attack ([[Aircrack-ng - Wireless Network Security Suite\|Aircrack-ng]]) ➔ ใช้ **Dynamic ARP Inspection (DAI)** & **802.11w / WPA3** |
| **1. Physical** | **Bits** (`0` / `1`) | สาย `Ethernet`, คลื่นวิทยุ `Wi-Fi`, Fiber Optic | **1. Network Access** | การดักฟังสายสัญญาณ หรือการรบกวนคลื่นวิทยุ (Jamming) ➔ ป้องกันกายภาพและ FHSS |

---

## เคล็ดลับจำง่ายแบบ Dot-to-Dot
- **OSI 7 ชั้น** คือ **"ภาษากลางเวลาวิเคราะห์ปัญหาและคุยงานด้าน Security"** (เช่น พูดว่า *Layer 7 Firewall* แปลว่าตรวจถึงระดับเนื้อหา HTTP แต่ถ้า *Layer 4 Firewall* แปลว่าดูแค่ IP และเลขพอร์ต TCP/UDP)
- **TCP/IP 4 ชั้น** คือ **"สถาปัตยกรรมที่ใช้งานจริงบนโลกอินเทอร์เน็ต"** โดยยุบรวมชั้น 5–6–7 เข้าเป็น `Application` ก้อนเดียว และยุบรวมชั้น 1–2 เข้าเป็น `Network Access` ก้อนเดียว
