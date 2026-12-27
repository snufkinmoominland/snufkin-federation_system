# RAG Bundle: 00 - Templates & DeckBook

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/!DeckBook/Bugs.md | Tags: Bugs | โยงถึง: -]

```dataview
TABLE due_date AS "เดดไลน์", priority AS "ความสำคัญ", status AS "สถานะ"
FROM #Bugs
WHERE status != "Completed"
SORT due_date ASC
```

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/!DeckBook/Cheat Sheet.md | Tags: - | โยงถึง: -]



---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/!DeckBook/Debugging.md | Tags: Debugging | โยงถึง: -]

```dataview
TABLE due_date AS "เดดไลน์", priority AS "ความสำคัญ", status AS "สถานะ"
FROM #Debugging
WHERE status != "Completed"
SORT due_date ASC
```

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/!DeckBook/Programming.md | Tags: Programming | โยงถึง: -]

```dataview
TABLE due_date AS "เดดไลน์", priority AS "ความสำคัญ", status AS "สถานะ"
FROM #Programming
WHERE status != "Completed"
SORT due_date ASC
```

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/!DeckBook/cybersecurity.md | Tags: cybersecurity | โยงถึง: -]

ระบบจะดึงโน้ตทุกใบที่มี Tag `#cybersecurity` มาทำเป็นตารางสรุปให้คุณทันทีโดยไม่ต้องค้นหาเอง

```dataview
TABLE severity AS "ระดับความรุนแรง", status AS "สถานะ"
FROM #cybersecurity
SORT severity DESC
```

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/!DeckBook/linux.md | Tags: linux | โยงถึง: -]

```dataview
TABLE category AS "เครื่องมือ/ระบบ", description AS "คำอธิบายการทำงาน", usage AS "ความบ่อยในการใช้"

FROM #linux
SORT category ASC
```


```

### 🐧 รวมคำสั่ง Linux พื้นฐาน
```bash
# ตรวจสอบสิทธิ์การเข้าถึงไฟล์ (Permission)
ls -la

# ยกระดับสิทธิ์เป็น Root (Administrator)
sudo -i


```

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/!DeckBook/nmap.md | Tags: linux | โยงถึง: -]

```dataview
TABLE category AS "เครื่องมือ/ระบบ", description AS "คำอธิบายการทำงาน", usage AS "ความบ่อยในการใช้"

FROM #linux
SORT category ASC
```

### 🔍 รวมคำสั่ง Nmap สำหรับสแกนระบบ


```bash
# สแกนหาเวอร์ชันของบริการ (Service Version Detection)
nmap -sV 192.168.1.1

# สแกนพอร์ตแบบเร็วและเปิดเผยน้อยที่สุด (Syn Stealth Scan)
nmap -sS -Pn 10.0.0.5

```

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/!DeckBook/python.md | Tags: python | โยงถึง: -]

ระบบจะดึงโน้ตทุกใบที่มี Tag `#Python` มาทำเป็นตารางสรุปให้คุณทันทีโดยไม่ต้องค้นหาเอง
```dataview
TABLE severity AS "เรื่อง", status AS "สถานะ"
FROM #python
SORT severity DESC
```

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/ต้นแบบ DeckBook.md | Tags: cybersecurity, task | โยงถึง: -]

ระบบจะดึงโน้ตทุกใบที่มี Tag `#cybersecurity` มาทำเป็นตารางสรุปให้คุณทันทีโดยไม่ต้องค้นหาเอง

```dataview
TABLE severity AS "ระดับความรุนแรง", status AS "สถานะ"
FROM #cybersecurity
SORT severity DESC
```





คำอธิบายโค้ด: ระบบจะดึงโน้ตทุกใบที่มีแท็ก `#task` มาร้อยเรียงเป็นตาราง โดยกรองเอาเฉพาะงานที่ยังทำไม่เสร็จ (`status != "Completed"`) และเรียงลำดับตามวันเดดไลน์ที่ใกล้ที่สุดขึ้นก่อนอัตโนมัติครับ

```dataview
TABLE due_date AS "เดดไลน์", priority AS "ความสำคัญ", status AS "สถานะ"
FROM #task
WHERE status != "Completed"
SORT due_date ASC
```

---
[บริบทเอกสาร | หมวด: 00 - Templates & DeckBook | ไฟล์: 00 - Templates & DeckBook/ต้นแบบ File ทั่วไป.md | Tags: cybersec-lab, task | โยงถึง: -]

คัดลอกไปวาง
---
``` 
---
tags: [task, cybersec-lab]
due_date: 2026-08-01
priority: High
status: In-Progress
---

```

---
[บริบทเอกสาร | หมวด: dfir-and-blue-team | ไฟล์: 00 - Templates & DeckBook/ต้นแบบ GraphRAG Note (v2.1).md | Tags: cybersecurity, dfir, dot-to-dot | โยงถึง: 00-dot-to-dot-map, ใส่ชื่อไฟล์ที่เกี่ยวข้อง]

# ชื่อบทความ (ระบุชื่อเรื่องและคีย์เวิร์ดหลักให้ชัด)

> สรุปสั้น 2–3 บรรทัดว่าบทความนี้แก้ปัญหาอะไร และเกี่ยวข้องกับระบบ/กฎหมายใด

## 1. [ชื่อเรื่อง] — แนวคิดหลักและกลไกการทำงาน
- อธิบายแบบ Dot-to-Dot กระชับ เข้าใจง่าย

## 2. [ชื่อเรื่อง] — ขั้นตอนปฏิบัติ / คำสั่ง / กฎตรวจจับ
```text
# หมายเหตุความปลอดภัย: ห้ามวาง API Key / Token จริง หรือรูปแบบ T00000000/B00000000/XXXX
# ให้ใช้ Placeholder เช่น YOUR_API_KEY หรือ YOUR_WORKSPACE/YOUR_CHANNEL/YOUR_TOKEN เสมอ
```

## 3. [ชื่อเรื่อง] — ข้อควรระวังและจุดเชื่อมโยงกับเอกสารอื่น (Dot-to-Dot)
- เชื่อมโยงไปที่: ใส่ชื่อไฟล์ที่เกี่ยวข้อง
