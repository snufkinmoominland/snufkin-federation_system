---
title: "เครื่องมือที่ 8: Aircrack-ng (Wireless Network Security Suite)"
type: Tool
category: "04 - คลังแสง Kali Linux & เครื่องมือสายเจาะ"
tags:
  - aircrack-ng
  - wifi-security
  - wireless-auditing
  - wpa2
  - wpa3
  - kali-linux
updated: 2026-12-04
---

# 📡 เครื่องมือที่ 8: Aircrack-ng (Wireless Network Security Suite)

> เชื่อมโยงกลับสู่แผนที่หลัก: [[Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)]]

ชุดเครื่องมือมาตรฐานสำหรับการประเมินความปลอดภัยของเครือข่ายไร้สาย **Wi-Fi (IEEE 802.11)** ตั้งแต่วิธีดักจับคลื่นวิทยุไปจนถึงการทดสอบความแข็งแกร่งของการเข้ารหัส

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — Aircrack-ng (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**Aircrack-ng** คือชุดเครื่องมือตรวจสอบความปลอดภัยเครือข่ายไร้สายแบบครบวงจร ใช้ตอบคำถามสำคัญว่า:
> *"รอบพื้นที่นี้มี Access Point และอุปกรณ์ลูกข่ายใดเชื่อมต่อกันอยู่บ้าง ระบบใช้มาตรฐานการเข้ารหัสที่ล้าสมัย (WEP/WPA) หรือตั้งรหัสผ่าน WPA2/WPA3 ที่อ่อนแอจนถูกดักจับ Handshake ไปถอดรหัสได้หรือไม่?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
คลื่นวิทยุ Wi-Fi กระจายตัวในอากาศรอบทิศทาง ทำให้ดักจับได้จากระยะไกลหากมีฮาร์ดแวร์และโหมดการทำงานที่ถูกต้อง:
- **Monitor Mode (RFMON):** ปกติการ์ด Wi-Fi ทำงานใน *Managed Mode* (รับเฉพาะเฟรมที่ส่งถึง MAC ของตัวเอง) `airmon-ng` จะสลับการ์ดให้อยู่ใน *Monitor Mode* เพื่อดักฟังเฟรม 802.11 ทุกชนิดในอากาศโดยไม่ต้องเชื่อมต่อกับ Router
- **Deauthentication Frame Injection:** ในโปรโตคอล 802.11 รุ่นเก่า (ที่ยังไม่เปิดใช้ **802.11w Protected Management Frames**) เฟรมสั่งตัดการเชื่อมต่อ (Deauth) ไม่มีการเข้ารหัสหรือยืนยันตัวตน ทำให้ส่งเฟรมปลอมไปกระตุ้นให้อุปกรณ์ลูกข่ายหลุดชั่วคราวและเชื่อมต่อกลับเข้ามาใหม่เพื่อดักจับ **4-Way Handshake** ได้ทันที
- **4-Way Handshake & PMKID Capture:** เก็บค่า Nonce และ MIC (Message Integrity Code) ที่แลกเปลี่ยนกันระหว่าง Client กับ AP ลงไฟล์ `.cap` เพื่อนำไปคำนวณเทียบหา Pre-Shared Key (รหัสผ่าน Wi-Fi) แบบออฟไลน์

### 3. ชุดคำสั่งหลักและการใช้งานจริง (Core Suite Workflow 4 ขั้นตอน)

1. **ตรวจสอบการ์ดและเปิด Monitor Mode (`airmon-ng`):**
   ```bash
   sudo airmon-ng check kill
   sudo airmon-ng start wlan0
   ```
   *(`check kill` ปิดโปรเซสอย่าง `NetworkManager` หรือ `wpa_supplicant` ที่มักแย่งควบคุมการ์ดและเปลี่ยน Channel กลับไปมา)*
2. **สแกนหาเครือข่าย Wi-Fi และอุปกรณ์ที่เชื่อมต่อ (`airodump-ng`):**
   ```bash
   sudo airodump-ng wlan0mon
   ```
   *(ดูค่า `BSSID` = MAC ของ AP, `CH` = ช่องสัญญาณ, `ENC` = WPA2/WPA3 และตาราง `STATION` ด้านล่างว่ามีเครื่องลูกข่ายตัวไหนเกาะอยู่บ้าง)*
3. **ล็อกเป้าหมายเพื่อดักจับ 4-Way Handshake (`airodump-ng` + `aireplay-ng`):**
   ```bash
   # หน้าต่างที่ 1: ดักจับเฉพาะช่องสัญญาณและ BSSID เป้าหมาย
   sudo airodump-ng -c 6 --bssid AA:BB:CC:11:22:33 -w capture wlan0mon

   # หน้าต่างที่ 2: ส่งเฟรม Deauth กระตุ้นให้เกิดการเชื่อมต่อใหม่ (ระบุ -c เฉพาะเครื่องทดสอบ)
   sudo aireplay-ng -0 3 -a AA:BB:CC:11:22:33 -c DD:EE:FF:44:55:66 wlan0mon
   ```
   *(เมื่อสำเร็จ มุมขวาบนของ `airodump-ng` จะขึ้นข้อความ `WPA handshake: AA:BB:CC:11:22:33`)*
4. **ทดสอบถอดรหัสผ่านจากไฟล์ที่ดักจับได้ (`aircrack-ng`):**
   ```bash
   aircrack-ng -w /usr/share/wordlists/rockyou.txt capture-01.cap
   ```

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **ใช้การ์ด Wi-Fi ในตัวโน้ตบุ๊กทั่วไปหรือผ่าน VM โดยตรง:** การ์ด Wi-Fi ติดเครื่องส่วนใหญ่มักไม่รองรับ Packet Injection และ VM ไม่สามารถส่งต่อการ์ด PCIe ได้โดยตรง ต้องใช้ **USB Wi-Fi Adapter** ชิปเซ็ตที่รองรับ (เช่น Realtek RTL8812AU, Atheros AR9271, MediaTek MT7612U) แล้วทำ USB Passthrough เข้า VM
- **ยิง Deauth แบบไม่ระบุเครื่องลูกข่าย (`-c`) ในพื้นที่สาธารณะ:** การส่ง Deauth แบบ Broadcast ทำให้ผู้ใช้ทุกคนหลุดพร้อมกัน (เข้าข่าย Denial of Service) ในงานทดสอบที่ได้รับอนุญาตต้องระบุ MAC ของเครื่องทดสอบ (`-c`) เสมอ
- **ใช้ `aircrack-ng` ถอดรหัสด้วย CPU ทั้งที่มีไฟล์ `.cap` ขนาดใหญ่:** `aircrack-ng` คำนวณด้วย CPU ซึ่งช้ากว่า GPU มาก หากใช้ Wordlist ใหญ่ควรแปลงไฟล์ส่งให้ Hashcat แทน

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** Wireless IDS/WIPS (เช่น Kismet หรือ Enterprise AP อย่าง Cisco/Aruba) จะตรวจพบปริมาณเฟรม Deauthentication/Disassociation จำนวนมากผิดปกติที่อ้างชื่อ MAC ของ AP ทั้งที่ AP จริงไม่ได้ส่ง
- **แนวทางรับมือ:** เปิดใช้งานมาตรฐาน **802.11w (Protected Management Frames - PMF)** เพื่อป้องกันการปลอมแปลงเฟรม Deauth, เปลี่ยนไปใช้ **WPA3-Personal (SAE)** หรือ **WPA2/WPA3-Enterprise (802.1X + RADIUS)** ที่ใช้บัญชีผู้ใช้รายบุคคลแทนรหัสผ่านกลาง (PSK) ตัวเดียว

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **[[Hashcat - Password Recovery & Hash Auditing|Hashcat]] (`hcxpcapngtool`) — ตัวต่อยอดความเร็วสูงสำหรับถอดรหัสผ่าน Wi-Fi ด้วย GPU**
   - ใช้ `hcxpcapngtool` แปลงไฟล์ `.cap` เป็นฟอร์แมต `.hc22000` แล้วส่งให้ `hashcat -m 22000` ใช้พลังการ์ดจอถอดรหัส ซึ่งเร็วกว่า CPU หลายสิบถึงหลายร้อยเท่า
2. **`hcxdumptool` — ตัวทดแทนสายดักจับแบบไม่ต้องรอเครื่องลูกข่ายด้วยเทคนิค PMKID**
   - หาก AP เป้าหมายไม่มีเครื่องลูกข่ายเกาะอยู่เลย (`STATION` ว่างเปล่า) `hcxdumptool` สามารถส่งคำขอเชื่อมต่อตรงไปที่ AP เพื่อดึงค่า **PMKID** จากเฟรมแรกของ Handshake ออกมาได้โดยไม่ต้องยิง Deauth รบกวนใคร
3. **Wifite2 — ตัวทำงานอัตโนมัติ (Wrapper) ที่ครอบทับชุดคำสั่ง Aircrack-ng ทั้งหมด**
   - สคริปต์อัตโนมัติที่เรียกใช้ `aircrack-ng`, `hcxdumptool` และ `reaver` อยู่เบื้องหลัง รวมขั้นตอนสแกน เปลี่ยนช่องสัญญาณ และเก็บ Handshake จบในหน้าจอเดียว
4. **Kismet — ตัวทดแทนสายเฝ้าระวังและตรวจจับอุปกรณ์ไร้สายแบบ Passive 100%**
   - ออกแบบมาเพื่อการเฝ้าระวังแบบเงียบเชียบ (Wireless Sniffer & WIDS) ตรวจจับได้ทั้ง Wi-Fi, Bluetooth, อุปกรณ์ IoT และตรวจจับการโจมตีอย่าง Deauth Flood หรือ Rogue AP พร้อมเก็บพิกัด GPS
