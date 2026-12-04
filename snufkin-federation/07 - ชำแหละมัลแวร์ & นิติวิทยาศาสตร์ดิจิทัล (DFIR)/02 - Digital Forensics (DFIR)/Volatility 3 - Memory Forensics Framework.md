---
title: "เครื่องมือที่ 6: Volatility 3 (Memory Forensics Framework)"
type: Tool
category: "07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)"
tags:
  - volatility3
  - memory-forensics
  - dfir
  - malware-analysis
  - incident-response
updated: 2026-12-04
---

# 🧠 เครื่องมือที่ 6: Volatility 3 (Memory Forensics Framework)

> เชื่อมโยงกลับสู่แผนที่หลัก: [[Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)]]

เครื่องมือแกนหลักในสาย **Digital Forensics & Incident Response (DFIR)** สำหรับวิเคราะห์หน่วยความจำ (Memory Forensics) เพื่อสืบสวนหาหลักฐานที่ซ่อนอยู่บน RAM ซึ่งไม่เคยถูกเขียนลงฮาร์ดดิสก์

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — Volatility 3 (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**Volatility 3** คือเฟรมเวิร์กสำหรับวิเคราะห์ภาพถ่ายหน่วยความจำ (`RAM Dump` / `Memory Image`) แบบเชิงลึก ใช้ตอบคำถามสำคัญในงานสืบสวนว่า:
> *"ณ วินาทีที่เกิดเหตุการณ์ผิดปกติ บนเครื่องเป้าหมายมีโปรเซสใดกำลังรันอยู่ มีการเชื่อมต่อเครือข่ายไปยัง IP ไหน มีมัลแวร์ที่ทำงานเฉพาะในหน่วยความจำ (Fileless Malware) หรือมีการฉีดโค้ดข้ามโปรเซส (Process Injection) ซ่อนอยู่หรือไม่?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
ไฟล์ Memory Dump (เช่น `.raw`, `.mem`, `.vmem`, `.dmp`) เป็นเพียงก้อนข้อมูลไบนารีขนาดใหญ่ที่เรียงต่อกันเป็นไบต์ Volatility 3 แปลข้อมูลดิบเหล่านี้ให้กลับมามีโครงสร้างของระบบปฏิบัติการด้วย 3 กลไก:
- **Symbol Tables (ISF - Intermediate Symbol Format):** ต่างจาก Volatility 2 ที่ต้องระบุชื่อ Profile ของ OS เอง Volatility 3 ใช้ระบบ Symbol Tables (โครงสร้าง Kernel Data Structures ของ Windows, Linux และ macOS) เพื่อค้นหาตัวชี้สำคัญในหน่วยความจำ เช่น `KDBG` หรือโครงสร้าง `EPROCESS` (บน Windows) และ `task_struct` (บน Linux) โดยอัตโนมัติ
- **Virtual-to-Physical Address Translation:** จำลองการทำงานของ MMU / Page Tables ของ CPU เพื่อแปลงที่อยู่หน่วยความจำเสมือน (Virtual Address) ของแต่ละโปรเซสให้ชี้ไปยังตำแหน่งจริงภายในไฟล์ Memory Dump
- **Artifact Reconstruction:** เดินตามรายการเชื่อมโยง (Doubly Linked Lists) ภายใน Kernel เพื่อกู้คืนรายชื่อโปรเซส พอร์ตที่เปิดอยู่ ไดรเวอร์ที่โหลด รวมถึงดึงไฟล์ Executable หรือ DLL ที่ถูกโหลดเข้า RAM ออกมาตรวจสอบย้อนหลังได้

### 3. ชุดคำสั่งหลักและการใช้งานจริง (`vol`)
รูปแบบคำสั่งพื้นฐาน:
```bash
vol -f <ไฟล์_memory_dump> <ชื่อปลั๊กอิน>
```

- **ตรวจสอบข้อมูลพื้นฐานของระบบปฏิบัติการและเวลาที่เก็บข้อมูล:**
  ```bash
  vol -f memory.raw windows.info
  ```
- **ไล่ดูรายการโปรเซสและโครงสร้างลำดับชั้น (Parent-Child Process Tree):**
  ```bash
  vol -f memory.raw windows.pslist
  vol -f memory.raw windows.pstree
  ```
  *(จุดสังเกต: ดูว่ามีโปรเซสระบบเกิดจาก Parent ที่ผิดปกติหรือไม่ เช่น `cmd.exe` หรือ `powershell.exe` ถูกรันออกมาจาก `WINWORD.EXE` หรือ `lsass.exe` มีหลายตัว)*
- **ตรวจสอบการเชื่อมต่อเครือข่ายและพอร์ตที่เปิดค้างอยู่:**
  ```bash
  vol -f memory.raw windows.netscan
  ```
- **ค้นหาร่องรอยการฉีดโค้ดแปลกปลอมในหน่วยความจำ (Code Injection):**
  ```bash
  vol -f memory.raw windows.malfind
  ```
  *(มองหาพื้นที่หน่วยความจำที่มีสิทธิ์ `PAGE_EXECUTE_READWRITE` (`RWX`) และขึ้นต้นด้วย Header ของไฟล์ปฏิบัติการ `MZ` / `4d 5a` หรือ Shellcode)*
- **ดูประวัติคำสั่งที่พิมพ์ใน Command Prompt / PowerShell และดึงไฟล์โปรเซสออกมาวิเคราะห์:**
  ```bash
  vol -f memory.raw windows.cmdline
  vol -f memory.raw -o ./output windows.dumpfiles --pid 1420
  ```

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **เชื่อผลลัพธ์จาก `pslist` เพียงอย่างเดียว:** มัลแวร์ระดับ Rootkit มักใช้วิธีตัดชื่อตัวเองออกจาก Linked List (**DKOM** - Direct Kernel Object Manipulation) ทำให้ `pslist` มองไม่เห็น ต้องใช้ปลั๊กอิน `windows.psscan` (สแกนหาโครงสร้าง `EPROCESS` ทั่วทั้งก้อน RAM โดยตรง) มาเทียบกันเสมอ
- **ขาด Symbol Tables ของ Linux Kernel รุ่นใหม่:** สำหรับ Windows ตัว Volatility 3 ดาวน์โหลด Symbol จาก Microsoft Symbol Server ได้อัตโนมัติ แต่ถ้าวิเคราะห์ Memory Dump ของ Linux จำเป็นต้องสร้างไฟล์ Symbol JSON ให้ตรงกับเวอร์ชัน Kernel เป้าหมายก่อนด้วย `dwarf2json`
- **ละเลยความสมบูรณ์ของไฟล์ Dump (Smearing):** หากเก็บ Memory Dump ขณะที่เครื่องทำงานหนักมาก ข้อมูลใน Page Table กับข้อมูลจริงอาจเปลี่ยนแปลงระหว่างกำลังอ่าน ทำให้ปลั๊กอินบางตัวรายงานข้อมูลไม่ครบถ้วน

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** การวิเคราะห์ด้วย Volatility 3 เป็นการทำงานแบบ Offline บนไฟล์ภาพถ่ายหน่วยความจำ จึงไม่มีผลกระทบต่อเครื่องต้นทาง แต่ผู้โจมตีมักพยายามขัดขวางขั้นตอนการเก็บ Memory Dump (เช่น บล็อกไดรเวอร์ `WinPmem` หรือล้างร่องรอยใน RAM)
- **แนวทางรับมือ:** เปิดใช้งาน **Credential Guard**, **Kernel-mode Hardware-enforced Stack Protection**, บล็อก Vulnerable Drivers (ป้องกัน BYOVD), ตรวจจับพฤติกรรม Process Injection (`CreateRemoteThread`, `VirtualAllocEx`) ผ่าน EDR และเตรียม Incident Response Playbook ให้เก็บ Memory Dump ได้อย่างรวดเร็วเมื่อเกิดเหตุ

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **LiME / WinPmem — เครื่องมือต้นน้ำสำหรับเก็บภาพถ่ายหน่วยความจำก่อนส่งให้ Volatility**
   - Volatility เป็นเครื่องมือ "วิเคราะห์" ไม่ใช่ตัว "ดูดข้อมูลจากเครื่องสด" หน้างานจริงต้องใช้ **LiME** บนฝั่ง Linux หรือ **WinPmem / DumpIt** บนฝั่ง Windows เพื่อดึงข้อมูลทั้งหมดจาก RAM ออกมาเป็นไฟล์ `.raw` หรือ `.lime` ก่อน
2. **`strings` / YARA — ตัวตรวจสอบรวดเร็วหน้าด่านและค้นหาลายเซ็นมัลแวร์ในไฟล์ Dump**
   - ก่อนรันปลั๊กอินเชิงลึก มักใช้ `strings -el memory.raw | grep -i "http"` เพื่อกวาดหา URL/IP อย่างรวดเร็ว หรือใช้ `yara` (รวมถึงปลั๊กอิน `yarascan`) ยิงกฎตรวจจับเพื่อชี้เป้าว่ามัลแวร์ซ่อนอยู่ใน PID ใด
3. **Autopsy / The Sleuth Kit — ตัวคู่ขนานสำหรับวิเคราะห์หลักฐานบนฮาร์ดดิสก์ (Disk Forensics)**
   - Volatility เห็นเฉพาะข้อมูลชั่วคราวใน RAM ส่วน **Autopsy** ใช้ตรวจสอบหลักฐานถาวรบนดิสก์ (ประวัติเบราว์เซอร์, Registry, Event Logs, ไฟล์ที่ถูกลบ) การนำไทม์ไลน์จาก RAM มาประกบกับ Disk ทำให้เห็นภาพเหตุการณ์ครบถ้วน
4. **[[Ghidra - Software Reverse Engineering Framework|Ghidra]] / `binwalk` — ตัวต่อยอดปลายน้ำสำหรับแกะไส้ในไฟล์ที่สกัดออกมาจาก RAM**
   - เมื่อสกัดไฟล์ต้องสงสัยออกมาด้วย `windows.dumpfiles` หรือ `windows.malfind` แล้ว ส่งต่อให้ `binwalk` หรือเปิดใน **Ghidra** เพื่อ Disassemble/Decompile อ่านโค้ดการทำงานจริงของมัลแวร์
