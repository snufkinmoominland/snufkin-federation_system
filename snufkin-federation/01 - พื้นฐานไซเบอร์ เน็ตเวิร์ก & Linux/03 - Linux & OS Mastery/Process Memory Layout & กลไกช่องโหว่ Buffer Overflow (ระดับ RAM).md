---
title: "Process Memory Layout & กลไกช่องโหว่ Buffer Overflow (ระดับ RAM แบบ Dot-to-Dot)"
type: Concept
category: "01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux"
tags:
  - buffer-overflow
  - memory-layout
  - stack
  - heap
  - binary-exploitation
  - memory-safety
updated: 2026-12-04
---

# 🧬 Process Memory Layout & กลไกช่องโหว่ Buffer Overflow (อธิบายแบบ Dot-to-Dot ตั้งแต่ระดับ RAM)

![Process Memory Layout & Buffer Overflow](../../Clippings/process-memory-layout-buffer-overflow.jpg)

---

## 1. โครงสร้างหน่วยความจำของโปรเซส (Process Memory Layout — จากล่างขึ้นบน)

เมื่อโปรแกรมเริ่มทำงาน ระบบปฏิบัติการจะจัดสรรพื้นที่หน่วยความจำเสมือน (Virtual Memory) แบ่งออกเป็น 5 ส่วนหลัก เรียงจากตำแหน่งต่ำสุด (**Low Memory**) ไปยังตำแหน่งสูงสุด (**High Memory**) ดังนี้:

1. **`TEXT / CODE` (Low Memory):** เก็บรหัสคำสั่งเครื่อง (Machine Instructions) ของโปรแกรม มักตั้งสิทธิ์เป็น Read & Execute เท่านั้น (ห้ามเขียนทับ)
2. **`DATA` (Initialized Data):** เก็บตัวแปร Global และ Static ที่มีการกำหนดค่าเริ่มต้นไว้แล้วตั้งแต่เขียนโค้ด
3. **`BSS` (Uninitialized Data):** เก็บตัวแปร Global และ Static ที่ยังไม่ได้กำหนดค่าเริ่มต้น
4. **`HEAP` (Grows Up ⬆️):** พื้นที่หน่วยความจำแบบไดนามิกที่โปรแกรมขอจองเพิ่มขณะรัน (เช่น `malloc()` ใน C หรือ `new` ใน C++) **เติบโตจากล่างขึ้นบน** เข้าหาพื้นที่ว่างตรงกลาง
5. **`STACK` (High Memory — Grows Down ⬇️):** เก็บข้อมูลการทำงานชั่วคราวของแต่ละฟังก์ชัน (**Stack Frame**) เช่น ตัวแปรท้องถิ่น (`Local Variables`), พารามิเตอร์ที่ส่งเข้าฟังก์ชัน (`Function Arguments`), และที่สำคัญที่สุดคือ **`RETURN ADDRESS`** โดย Stack จะ **เติบโตจากบนลงล่าง**

---

## 2. เกิดอะไรขึ้นเมื่อเกิด Stack Buffer Overflow? (Dot-to-Dot)

ดูที่ภาพขยาย **Stack Frame** ด้านขวา:
1. **สภาวะปกติ:** ภายใน Stack Frame ของฟังก์ชันหนึ่ง จะวางเรียง `[Local Variables / Buffer]` อยู่ใกล้กับ `[Saved Frame Pointer]` และ **`[RETURN ADDRESS]`** (ซึ่งจดจำว่าพอจบฟังก์ชันนี้แล้ว CPU ต้องกระโดดกลับไปทำงานต่อที่บรรทัดไหน)
2. **จุดบกพร่อง (Unbounded Input):** หากโปรแกรมใช้ฟังก์ชันที่ไม่ตรวจความยาวข้อมูลขาเข้า (เช่น `gets()`, `strcpy()`, `sprintf()` ในภาษา C) แล้วรับข้อมูลยาวเกินขนาด `Buffer` ที่จองไว้
3. **การล้นทับ (Overwrite):** ข้อมูลส่วนเกินจะไหลทะลักทับ `[Saved Frame Pointer]` ลงไปเขียนทับ **`[RETURN ADDRESS]`** ด้วยค่าที่ผู้โจมตีกำหนดเอง!
4. **การยึดเส้นทางคำสั่ง (Control-Flow Hijacking):** ทันทีที่ฟังก์ชันทำงานจบและรันคำสั่ง `RET` แทนที่ CPU จะกลับไปทำงานที่เดิม มันกลับกระโดดไปยังที่อยู่ใหม่ที่ผู้โจมตีเขียนทับไว้ (เช่น กระโดดไปรัน Shellcode หรือทำ ROP Chain)

---

## 3. แนวทางป้องกันแบบครบวงจร (Defense-in-Depth)

- **ระดับการเขียนโค้ด (Secure Coding):** เลิกใช้ฟังก์ชันที่ไม่ตรวจขอบเขต (`strcpy` ➔ ใช้ `snprintf` / `strlcpy`) หรือเลือกใช้ภาษาประเภท **Memory-Safe** เช่น **Rust**, **Go**, **Java**, **Python**
- **ระดับคอมไพเลอร์และระบบปฏิบัติการ:**
  - **Stack Canaries (`-fstack-protector-strong`):** วางค่าสุ่มลับคั่นไว้หน้า `RETURN ADDRESS` หากค่านี้ถูกเขียนทับ โปรแกรมจะสั่งหยุดทำงานทันทีก่อนรันคำสั่ง `RET`
  - **DEP / NX (Data Execution Prevention / No-Execute):** ห้าม CPU รันโค้ดที่วางอยู่ในพื้นที่ข้อมูลอย่าง Stack หรือ Heap
  - **ASLR (Address Space Layout Randomization):** สุ่มตำแหน่งที่อยู่ของ Stack, Heap และไลบรารีทุกครั้งที่รันโปรแกรม ทำให้ผู้โจมตีเดาตำแหน่งกระโดดไปไม่ถูก

🔗 **เชื่อมโยงเครื่องมือวิเคราะห์จริง:** [[Ghidra - Software Reverse Engineering Framework]] | [[Volatility 3 - Memory Forensics Framework]]
