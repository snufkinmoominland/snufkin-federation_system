# RAG Bundle: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/01 - CIA Triad & Fundamentals/วิธีแก้แจ้งเตือน Your connection is not private (SSL-TLS Error) & การใช้คลังเอกสาร Scribd.md | Tags: browser-security, certificate-error, oscp, scribd, ssl-tls, windows-time-sync | โยงถึง: -]

# 🔒 เจาะลึกแจ้งเตือน `"Your connection is not private"` (SSL/TLS Error): ความเสี่ยง วิธีแก้ที่ต้นเหตุ & การใช้งาน Scribd

---

## 1. ทำไมเบราว์เซอร์ถึงขึ้น `"Your connection is not private"`?

เมื่อเข้าเว็บไซต์ทั่วไป (เช่น คลังเอกสารดิจิทัล **Scribd** `https://www.scribd.com/`) แล้ว Google Chrome หรือ Edge แสดงหน้าแจ้งเตือนสีแดง สาเหตุหลักเกิดจาก **การตรวจสอบใบรับรองความปลอดภัย (SSL/TLS Certificate) ไม่ผ่าน** ซึ่งมักมาจาก 3 ต้นตอ:
1. **วันที่และเวลาในเครื่องคอมพิวเตอร์ไม่ตรงกับความจริง (พบบ่อยที่สุดบน Windows):** ทำให้เบราว์เซอร์คำนวณวันหมดอายุใบรับรองผิดพลาด
2. **ระบบเครือข่ายหรือ Antivirus เข้ามาคั่นกลาง (HTTPS Inspection / Captive Portal Wi-Fi):** เช่น Wi-Fi โรงแรม/ร้านกาแฟที่บังคับหน้า Login ก่อนออกเน็ต หรือเกิดการดักฟังแบบ **Man-in-the-Middle (MitM)**
3. **ใบรับรองของฝั่งเว็บไซต์หมดอายุหรือตั้งค่าผิดพลาดเอง**

---

## 2. ถ้ากดปุ่ม `Advanced` ➔ `Proceed (unsafe)` จะอันตรายไหม?

การกดข้ามบังคับเข้าเว็บจะทำให้เซสชันนั้น **สูญเสียการรับรองความถูกต้องของการเข้ารหัส TLS**:
- **ความเสี่ยงต่ำ:** หากแค่เปิดอ่านบทความสาธารณะทั่วไปโดยไม่ได้ล็อกอินหรือกรอกข้อมูลใดๆ (ไม่ได้ทำให้ติดมัลแวร์จากการกดข้ามเพียงอย่างเดียว)
- **ความเสี่ยงสูงมาก (ห้ามกดข้ามเด็ดขาด!):** หากต้อง **ล็อกอินรหัสผ่าน กรอกข้อมูลบัตรเครดิต/PayPal หรือรับ-ส่งข้อมูลสำคัญ** เพราะผู้โจมตีในวงแลนเดียวกันอาจดักอ่านข้อมูลหรือขโมย Session ได้ทันที

---

## 3. วิธีแก้ปัญหาที่ต้นเหตุอย่างปลอดภัยที่สุดบน Windows (ซิงก์เวลาให้ตรงปัจจุบัน)

1. **เปิดเมนูตั้งค่าเวลา:** คลิกขวาที่ตัวเลขนาฬิกามุมขวาล่างของหน้าจอ (**Taskbar**) ➔ เลือก **`Adjust date/time`**
2. **บังคับซิงก์เวลามาตรฐาน:**
   - เปิดสวิตช์ **`Set time automatically`** เป็น **`On`**
   - คลิกปุ่ม **`Sync now`** เพื่ออัปเดตเวลากับเซิร์ฟเวอร์มาตรฐานทันที และเช็กว่าโซนเวลา (**Time zone**) ตรงกับประเทศปัจจุบัน
3. **รีเฟรชหน้าเว็บ:** กลับไปที่ Chrome กด **`F5` (Reload)** หรือลองเปิดในโหมดไม่ระบุตัวตน (`Ctrl + Shift + N`) เพื่อล้างแคชใบรับรองเดิม — สังเกตว่าหน้าแจ้งเตือนสีแดงหายไปและมีสัญลักษณ์ปลอดภัยที่ช่อง URL

---

## 4. รู้จักแพลตฟอร์ม Scribd & ขั้นตอนเริ่มต้นใช้งานอย่างระมัดระวัง

**Scribd (`https://www.scribd.com/`)** คือแพลตฟอร์มห้องสมุดดิจิทัลแบบสมัครสมาชิกที่รวบรวมอีบุ๊ก หนังสือเสียง และเอกสาร PDF ที่ผู้ใช้งานอัปโหลดแบ่งปันไว้จำนวนมาก (เช่น สรุปคำสั่ง **Cheat Sheet**, สมุดโน้ตเตรียมสอบ และตัวอย่างรายงาน Penetration Test สำหรับการสอบใบเซอร์สายบุกอย่าง **OSCP**)

### ขั้นตอนสมัครทดลองใช้ฟรี (โดยไม่เผลอถูกตัดเงินอัตโนมัติ)
1. **ตรวจเช็กรูปกุญแจ HTTPS ก่อนเสมอ:** เข้าหน้าเว็บ `https://www.scribd.com/` หลังซิงก์เวลาเครื่องให้ถูกต้องแล้วเท่านั้น
2. **เริ่มทดลองใช้ฟรี:** คลิกปุ่ม **`Read free for 30 days`**
3. **สร้างบัญชีและผูกช่องทางชำระเงิน:** เลือกล็อกอินด้วยอีเมลแยกเฉพาะหรือบัญชีหลัก แล้วผูกบัตรเดบิต/เครดิตจำกัดวงเงิน หรือ PayPal (ระบบจะยังไม่ตัดเงินในช่วง 30 วันแรก)
4. **เคล็ดลับป้องกันลืมยกเลิก:** หากต้องการทดลองใช้งานเพียงเดือนเดียว ทันทีที่สมัครเสร็จสามารถเข้าไปกด **`Cancel Subscription`** ล่วงหน้าไว้ที่หน้า **`Account Settings`** ได้ทันที เพื่อป้องกันการตัดเงินรายเดือนอัตโนมัติหลังครบกำหนด

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/01 - CIA Triad & Fundamentals/หลักการความปลอดภัยของข้อมูลและสารสนเทศ 4 เสาหลัก (CIA & Non-Repudiation) และความเป็นส่วนตัวดิจิทัล.md | Tags: cia-triad, data-privacy, data-security, information-security, non-repudiation, privacy-paradox, security-culture | โยงถึง: จาก xss สู่ rce และการวางระบบ strict csp nonce ในระดับ production (flask, express, next]

# หลักการความปลอดภัยของข้อมูลและสารสนเทศ 4 เสาหลัก (CIA & Non-Repudiation) และความเป็นส่วนตัวดิจิทัล

ในยุคดิจิทัลที่จำนวนผู้ใช้งานอินเทอร์เน็ต อุปกรณ์ IoT และโครงสร้างพื้นฐานระดับคลาวด์เติบโตอย่างก้าวกระโดด ปริมาณข้อมูลมหาศาลถูกสร้างและประมวลผลตลอดเวลา สถิติด้านความมั่นคงปลอดภัยชี้ให้เห็นว่า **สาเหตุหลักของเหตุการณ์ข้อมูลรั่วไหลสูงถึง 68% เกิดจากความผิดพลาดของมนุษย์ (Human Element)** ซึ่งนำไปสู่ภัยคุกคามร้ายแรง เช่น การถูกขโมยรหัสผ่าน การโจมตีแบบหลอกลวงทางอีเมล (Phishing) และมัลแวร์เรียกค่าไถ่ (Ransomware)

> [!info] บทความที่เกี่ยวข้อง
> สำหรับแนวทางการยกระดับช่องโหว่ระดับแอปพลิเคชันจาก XSS สู่ RCE และการบังคับใช้ Strict Content Security Policy (CSP Nonce) เชิงวิศวกรรม สามารถศึกษาต่อได้ที่ จาก XSS สู่ RCE และการวางระบบ Strict CSP Nonce ในระดับ Production (Flask, Express, Next.js, PHP, GTM & reCAPTCHA)

---

## 1. ความแตกต่างระหว่างข้อมูล (Data) และสารสนเทศ (Information)

การออกแบบสถาปัตยกรรมความปลอดภัยต้องเริ่มจากการจำแนกคุณค่าและสถานะของทรัพย์สินดิจิทัลให้ชัดเจน:

- **ข้อมูล (Data)**: ข้อมูลดิบที่เป็นข้อเท็จจริงซึ่งยังไม่ได้ผ่านการประมวลผลหรือจัดระเบียบ
- **สารสนเทศ (Information)**: ข้อมูลที่ผ่านการประมวลผลและมีบริบท (Context) ชัดเจน ทำให้สามารถนำไปใช้วิเคราะห์และตัดสินใจได้จริง

### การปกป้องข้อมูลครบวงจรชีวิตทั้ง 3 สถานะ (Data Lifecycle States)

```mermaid
flowchart LR
    A["Data at Rest<br/>(ข้อมูลที่ถูกจัดเก็บ)"] -->|"Encryption + Access Control"| B["Data in Transit<br/>(ข้อมูลระหว่างการรับ-ส่ง)"]
    B -->|"TLS/HTTPS, SFTP, VPN, IPsec"| C["Data in Use<br/>(ข้อมูลที่กำลังถูกประมวลผล)"]
    C -->|"MFA + Auditing & Monitoring"| A
```

| สถานะของข้อมูล | คำอธิบาย | มาตรการควบคุมและป้องกันหลัก |
| :--- | :--- | :--- |
| **Data at Rest** | ข้อมูลที่ถูกจัดเก็บนิ่งอยู่ในสื่อบันทึกข้อมูล ฐานข้อมูล หรือคลาวด์สตอเรจ | การเข้ารหัสข้อมูล (Encryption) และการจำกัดสิทธิ์การเข้าถึง (Access Control) |
| **Data in Transit** | ข้อมูลที่กำลังเคลื่อนที่ผ่านเครือข่ายภายในหรืออินเทอร์เน็ต | ป้องกันการดักจับระหว่างทางด้วยโปรโตคอลปลอดภัย เช่น `TLS/HTTPS`, `SFTP`, `VPN` และ `IPsec` |
| **Data in Use** | ข้อมูลที่กำลังถูกเรียกใช้งานในหน่วยความจำหรือแอปพลิเคชัน | การยืนยันตัวตนแบบหลายปัจจัย (MFA), การจำกัดสิทธิ์ และการตรวจสอบบันทึกกิจกรรม (Auditing & Monitoring) |

---

## 2. เสาหลัก 4 ประการของความปลอดภัยของข้อมูล (4 Pillars of Data Security)

นอกเหนือจาก CIA Triad ดั้งเดิม มาตรฐานความมั่นคงปลอดภัยสารสนเทศสมัยใหม่ได้รวม **Non-repudiation** เข้าเป็นเสาหลักที่ 4 เพื่อให้เกิดความรับผิดชอบที่พิสูจน์ได้ทางนิติวิทยาศาสตร์ดิจิทัล:

```mermaid
flowchart TD
    Core["4 เสาหลักความปลอดภัยของข้อมูล<br/>(4 Pillars of Data Security)"]
    Core --> C["1. Confidentiality<br/>(การรักษาความลับ)"]
    Core --> I["2. Integrity<br/>(ความถูกต้องสมบูรณ์)"]
    Core --> A["3. Availability<br/>(ความพร้อมใช้งาน)"]
    Core --> N["4. Non-repudiation<br/>(การห้ามปฏิเสธความรับผิดชอบ)"]

    C --- C1["Encryption, Authentication,<br/>Access Control ป้องกัน OSINT/Data Leak"]
    I --- I1["One-way Hashing (SHA-256),<br/>Digital Signatures"]
    A --- A1["Load Balancing, Redundancy (Active-Active),<br/>Anti-DDoS & Backup Centers"]
    N --- N1["Digital Signatures, Biometrics,<br/>Detailed Audit Logs"]
```

1. **Confidentiality (การรักษาความลับ)**
   - ควบคุมให้เฉพาะบุคคลหรือระบบที่ได้รับอนุญาตเท่านั้นที่สามารถเข้าถึงข้อมูลได้
   - ป้องกันการเข้าถึงโดยพลการหรือข้อมูลรั่วไหล (รวมถึงภัยจากการสืบค้นข้อมูลเปิดหรือ OSINT) ผ่านการเข้ารหัส (Encryption), การยืนยันตัวตน (Authentication) และการจำกัดสิทธิ์การเข้าถึง (Access Control)
2. **Integrity (ความถูกต้องสมบูรณ์)**
   - ป้องกันไม่ให้ข้อมูลถูกแก้ไข เปลี่ยนแปลง หรือทำลายโดยไม่ได้รับอนุญาต เพื่อให้ข้อมูลมีความน่าเชื่อถือตลอดอายุการใช้งาน
   - อาศัยกลไกการแฮชทางเดียว (One-way Hashing เช่น `SHA-256`) และลายเซ็นดิจิทัล (Digital Signatures) ในการพิสูจน์ความถูกต้อง
3. **Availability (ความพร้อมใช้งาน)**
   - ทำให้มั่นใจว่าระบบและข้อมูลพร้อมให้บริการเสมอเมื่อผู้ใช้งานที่มีสิทธิ์ต้องการเข้าถึง
   - ป้องกันปัญหาระบบล่มหรือการโจมตีแบบ DDoS ด้วยการกระจายโหลด (Load Balancing), การออกแบบระบบสำรอง (Redundancy เช่น สถาปัตยกรรม `Active-Active`) และศูนย์สำรองข้อมูล
4. **Non-repudiation (การห้ามปฏิเสธความรับผิดชอบ)**
   - กลไกที่ผูกการกระทำเข้ากับตัวบุคคลอย่างรัดกุม ทำให้ผู้กระทำไม่สามารถปฏิเสธการกระทำของตนบนระบบได้ในภายหลัง
   - อาศัยหลักฐานที่ตรวจสอบได้ชัดเจน เช่น ลายเซ็นดิจิทัล (Digital Signatures), การยืนยันตัวตนด้วยข้อมูลไบโอเมตริก (Biometrics) และการบันทึกประวัติการใช้งานอย่างละเอียด (Audit Logs)

---

## 3. การวิเคราะห์ข้อมูล (Data Mining / Analytics) และความเป็นส่วนตัว (Privacy)

- **การทำเหมืองข้อมูล (Data Mining & Big Data Analytics)**: ช่วยสร้างประสบการณ์เฉพาะบุคคล (Personalization) ได้อย่างแม่นยำ เช่น ระบบคาดเดาคำศัพท์ การแนะนำสถานที่ หรือการแนะนำสินค้าที่ตรงใจผู้ใช้
- **วิเคราะห์ร่องรอยดิจิทัล (Digital Footprints)**: ระบบไม่ได้มีความสามารถในการ "อ่านใจ" มนุษย์ แต่อาศัยเทคนิค Data Mining วิเคราะห์พฤติกรรมจากร่องรอยที่ผู้ใช้ทิ้งไว้ เช่น ประวัติการค้นหา การคลิก ตำแหน่งที่ตั้ง (Location) และเครือข่ายสังคมออนไลน์ เพื่อสร้างโปรไฟล์ผู้ใช้และคาดเดาความต้องการ
- **ปรากฏการณ์ย้อนแย้งด้านความเป็นส่วนตัว (The Privacy Paradox)**: ผู้ใช้งานต้องการความสะดวกจากบริการที่ปรับแต่งเฉพาะบุคคล แต่ในขณะเดียวกันก็มีความกังวลต่อการถูกละเมิดความเป็นส่วนตัวและการถูกสร้างโปรไฟล์โดยไม่พึงประสงค์
- **ความเสี่ยงที่ตามมา**: หากขาดการกำกับดูแลที่รัดกุม การรวบรวม Big Data อาจนำไปสู่การละเมิดความเป็นส่วนตัว (Privacy Invasion), เหตุข้อมูลรั่วไหล (Data Breaches), การนำข้อมูลไปใช้เพื่อโน้มน้าวหรือชี้นำพฤติกรรม (Manipulation) และการเข้าถึงข้อมูลโดยบุคคลที่สามโดยไม่ได้รับอนุญาต

---

## 4. แนวทางการป้องกันการโจมตีระบบเครือข่ายและวัฒนธรรมความปลอดภัย

### มาตรการป้องกันระดับเครือข่าย (Network Defense Strategy)

1. **การปกป้องข้อมูลระหว่างทาง (Data in Transit Protection)**: บังคับใช้การเข้ารหัสทุกครั้งที่มีการรับ-ส่งข้อมูลในเครือข่าย เช่น `TLS/HTTPS`, `SFTP` หรือการสร้างอุโมงค์เชื่อมต่อที่ปลอดภัยผ่าน `VPN` และ `IPsec`
2. **การป้องกันระดับสถาปัตยกรรมและ Availability**: กระจายปริมาณทราฟฟิกด้วย `Load Balancing` ควบคู่กับสถาปัตยกรรม `High Availability (Active-Active)` เพื่อให้มีเซิร์ฟเวอร์สำรองทำงานแทนทันทีเมื่อถูกโจมตีแบบ DDoS
3. **การควบคุมการเข้าถึงเครือข่าย (Network Access Control)**: บังคับใช้ `MFA`, จำกัดสิทธิ์ผู้ใช้งานตามหลักการสิทธิ์ต่ำสุด (**Least Privilege**), กำหนด `Session Timeouts` อัตโนมัติเมื่อไม่มีการใช้งาน และเชื่อมโยงเข้าสู่ระบบ **SIEM** เพื่อมอนิเตอร์ความผิดปกติแบบเรียลไทม์
4. **การลดความเสี่ยงจากปัจจัยมนุษย์ (The Human Element & Security-First Culture)**:
   - เนื่องจากกว่า **68% ของการถูกเจาะระบบมีต้นตอมาจากฝั่งผู้ใช้งาน** องค์กรจึงต้องจัดฝึกอบรม **Security Awareness** อย่างต่อเนื่องเพื่อให้พนักงานตระหนักถึงภัยแบบ Phishing
   - บังคับใช้นโยบายรหัสผ่านที่คาดเดายาก เปิดใช้งาน MFA ตรวจสอบความถูกต้องก่อนคลิกลิงก์แปลกปลอม และหลีกเลี่ยงการเชื่อมต่อเครือข่ายสาธารณะโดยไม่ป้องกัน โดยถือเป็นความรับผิดชอบร่วมกันของทุกคนในองค์กร

### Checklist ตรวจสอบพื้นฐานด้านความปลอดภัยข้อมูลองค์กร

- [ ] จำแนกและเข้ารหัสข้อมูลครบทั้ง 3 สถานะ (`Data at Rest`, `Data in Transit`, `Data in Use`)
- [ ] ยืนยันความถูกต้องของข้อมูลสำคัญด้วย `SHA-256` และ `Digital Signatures`
- [ ] ออกแบบระบบหลักให้มี `Load Balancing` และ `Active-Active Redundancy` รองรับเหตุ DDoS
- [ ] เปิดใช้งาน `Audit Logs` และกลไกระบุตัวตนเพื่อรองรับหลักการ `Non-repudiation`
- [ ] บังคับใช้ `MFA`, `Least Privilege`, `Session Timeouts` และส่งล็อกเข้าสู่ `SIEM`
- [ ] จัดอบรม `Security Awareness` และทดสอบรับมือ Phishing ให้บุคลากรอย่างสม่ำเสมอ

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/02 - Networking Basics/เปรียบเทียบโครงสร้างเครือข่าย OSI Model (7 ชั้น) vs TCP-IP Stack (4 ชั้น).md | Tags: networking-basics, osi-model, packet-analysis, protocols, tcp-ip | โยงถึง: aircrack-ng - wireless network security suite]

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
| **2. Data Link** | **Frame** | MAC Address, `ARP`, VLAN, Wi-Fi (802.11) | **1. Network Access** | ARP Spoofing, Deauth Attack (Aircrack-ng) ➔ ใช้ **Dynamic ARP Inspection (DAI)** & **802.11w / WPA3** |
| **1. Physical** | **Bits** (`0` / `1`) | สาย `Ethernet`, คลื่นวิทยุ `Wi-Fi`, Fiber Optic | **1. Network Access** | การดักฟังสายสัญญาณ หรือการรบกวนคลื่นวิทยุ (Jamming) ➔ ป้องกันกายภาพและ FHSS |

---

## เคล็ดลับจำง่ายแบบ Dot-to-Dot
- **OSI 7 ชั้น** คือ **"ภาษากลางเวลาวิเคราะห์ปัญหาและคุยงานด้าน Security"** (เช่น พูดว่า *Layer 7 Firewall* แปลว่าตรวจถึงระดับเนื้อหา HTTP แต่ถ้า *Layer 4 Firewall* แปลว่าดูแค่ IP และเลขพอร์ต TCP/UDP)
- **TCP/IP 4 ชั้น** คือ **"สถาปัตยกรรมที่ใช้งานจริงบนโลกอินเทอร์เน็ต"** โดยยุบรวมชั้น 5–6–7 เข้าเป็น `Application` ก้อนเดียว และยุบรวมชั้น 1–2 เข้าเป็น `Network Access` ก้อนเดียว

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/03 - Linux & OS Mastery/Process Memory Layout & กลไกช่องโหว่ Buffer Overflow (ระดับ RAM).md | Tags: binary-exploitation, buffer-overflow, heap, memory-layout, memory-safety, stack | โยงถึง: ghidra - software reverse engineering framework, volatility 3 - memory forensics framework]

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

🔗 **เชื่อมโยงเครื่องมือวิเคราะห์จริง:** Ghidra - Software Reverse Engineering Framework | Volatility 3 - Memory Forensics Framework

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/03 - Linux & OS Mastery/คู่มือ Hardening ระบบ Linux APT (รับมือ CVE-2026-109518) - บังคับใช้ GPG Signed-By, ล้าง Obsolete Packages & แกะรอย APT-DPKG Logs.md | Tags: apt, cve-2026-109518, dpkg, gpg-keyring, linux, log-forensics, os-hardening | โยงถึง: :space:]

# คู่มือ Hardening ระบบ Linux APT (รับมือ CVE-2026-109518) - บังคับใช้ GPG Signed-By, ล้าง Obsolete Packages & แกะรอย APT-DPKG Logs

คู่มือปฏิบัติการเชิงลึกสำหรับการยกระดับความมั่นคงปลอดภัยของระบบจัดการแพ็กเกจ **APT (Advanced Package Tool)** บนระบบปฏิบัติการตระกูล Debian และ Ubuntu เพื่อปิดช่องโหว่จากการปลอมแปลงหรือสวมรอยคลังแพ็กเกจ (รวมถึงการรับมือช่องโหว่ **APT CVE-2026-109518**) ครอบคลุมตั้งแต่การตรวจสอบและบังคับใช้ `signed-by` รายคลังซอฟต์แวร์ การจัดเก็บ GPG Keyring ตามมาตรฐานใหม่โดยเลิกใช้ `apt-key` การถอนคลังและแพ็กเกจตกค้างอย่างสะอาด ไปจนถึงการแกะรอยประวัติการติดตั้งผ่านล็อกและการกู้คืนระบบเมื่อเกิดปัญหาแพ็กเกจเสียหาย

```mermaid
flowchart LR
    A["1. Audit sources.list\nค้นหาบรรทัดที่ขาด signed-by"] --> B["2. GPG Keyring Isolation\nแยกคีย์ไว้ที่ /etc/apt/keyrings/"]
    B --> C["3. Repository Hygiene\nลบคลังเก่า + Purge Obsolete (~o & ^rc)"]
    C --> D["4. APT & DPKG Forensics\nhistory.log / term.log / dpkg.log"]
    D --> E["5. System Recovery\nซ่อม Broken Packages & เคลียร์พื้นที่ดิสก์"]
```

---

## 1. การตรวจสอบ Repository ที่ยังไม่ได้บังคับใช้ `signed-by`

ในสถาปัตยกรรม APT แบบดั้งเดิม หากไฟล์รายการ Repository ไม่ได้ระบุพารามิเตอร์ `signed-by` อย่างเจาะจง ระบบจะยอมรับแพ็กเกจที่ลงนามด้วย GPG Key ตัวใดก็ได้ที่อยู่ในคลังคีย์รวมของเครื่อง ซึ่งเปิดโอกาสให้คีย์ของ Third-Party Repository ที่ถูกเจาะถูกนำไปใช้สวมรอยรับรองแพ็กเกจของระบบหลักได้

### 1.1 สแกนค้นหาบรรทัด Repository ที่ขาด `signed-by`
รันคำสั่งด้านล่างเพื่อค้นหาบรรทัด `deb` ที่เปิดใช้งานอยู่ (ไม่ถูกคอมเมนต์ด้วย `#`) ทั้งใน `/etc/apt/sources.list` และ `/etc/apt/sources.list.d/` แต่ยังไม่มีการระบุ `signed-by`:

```bash
grep -rE '^:space:*deb ' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null | grep -iv "signed-by"
```

- **การตรวจสอบผลลัพธ์ (Verification):**
  - หากคำสั่ง **คืนค่าว่างเปล่า** (ไม่มีข้อความใดแสดงบนหน้าจอ) แสดงว่าทุก Repository ในเครื่องบังคับใช้ `signed-by` ครบถ้วนแล้ว
  - หากมีรายการที่ไม่ปลอดภัยหลงเหลือ ระบบจะแสดงในรูปแบบ `ที่อยู่ไฟล์:เนื้อหาบรรทัดนั้น` เช่น:
    ```text
    /etc/apt/sources.list:deb https://archive.ubuntu.com/ubuntu focal main
    ```
    ให้บันทึกพาธของไฟล์เหล่านั้นไว้เพื่อดำเนินการแก้ไขในขั้นตอนถัดไป

---

## 2. การผูก GPG Key สำหรับ Official Repository (Ubuntu / Debian)

ไฟล์ GPG Key มาตรฐานของ Official Repository บน Debian และ Ubuntu ถูกติดตั้งมาพร้อมกับระบบปฏิบัติการตั้งแต่ต้นภายในไดเรกทอรี `/usr/share/keyrings/`

1. **ตรวจสอบรายชื่อไฟล์ GPG Key ที่มีในระบบ:**
   ```bash
   ls -l /usr/share/keyrings/
   ```
2. **เลือกพาธไฟล์ Key ให้ตรงกับระบบปฏิบัติการ:**
   - **Ubuntu:** `/usr/share/keyrings/ubuntu-archive-keyring.gpg`
   - **Debian:** `/usr/share/keyrings/debian-archive-keyring.gpg`
3. **แก้ไขไฟล์ `sources.list` เพื่อระบุ `signed-by`:**
   เปิดไฟล์ `/etc/apt/sources.list` (หรือไฟล์ `.list` ใน `/etc/apt/sources.list.d/`) ด้วย `nano` หรือโปรแกรมแก้ไขข้อความ แล้วแทรก `[signed-by=/...]` หลังคำว่า `deb`:
   ```text
   deb [signed-by=/usr/share/keyrings/ubuntu-archive-keyring.gpg] https://archive.ubuntu.com/ubuntu focal main
   ```
4. **ยืนยันความถูกต้อง:**
   ```bash
   sudo apt update
   ```
   ระบบต้องดึงข้อมูลอัปเดตได้ตามปกติโดยไม่มีข้อผิดพลาดเกี่ยวกับการตรวจสอบ GPG Signature

---

## 3. มาตรฐานการติดตั้ง GPG Key สำหรับ 3rd Party Repository อย่างปลอดภัย

การเพิ่มคลังซอฟต์แวร์ภายนอก (เช่น Docker, Node.js หรือเครื่องมืออื่นๆ) **ห้ามใช้คำสั่ง `apt-key add` อีกต่อไป** เพื่อป้องกันไม่ให้คีย์ภายนอกได้รับสิทธิ์รับรองแพ็กเกจทั้งระบบ มาตรฐานปัจจุบันคือการแยกเก็บไฟล์คีย์รูปแบบไบนารีไว้ใน `/etc/apt/keyrings/` และผูกสิทธิ์เฉพาะคลังด้วย `signed-by`

### ขั้นตอนปฏิบัติ (ตัวอย่างคลังแพ็กเกจ Docker)

1. **สร้างไดเรกทอรีจัดเก็บคีย์ภายนอก (`/etc/apt/keyrings`) ด้วยสิทธิ์ `0755`:**
   ```bash
   sudo install -m 0755 -d /etc/apt/keyrings
   ```
   *ตรวจสอบ:* รัน `ls -ld /etc/apt/keyrings` ต้องปรากฏสิทธิ์เป็น `drwxr-xr-x`

2. **ดาวน์โหลด GPG Key ผ่าน HTTPS และแปลงเป็นรูปแบบไบนารี (`--dearmor`):**
   ```bash
   curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
   sudo chmod a+r /etc/apt/keyrings/docker.gpg
   ```
   *ตรวจสอบ:* รัน `ls -l /etc/apt/keyrings/docker.gpg` เพื่อยืนยันว่าไฟล์ถูกสร้างขึ้นจริงและมีสิทธิ์อ่านได้ (`-rw-r--r--`)

3. **สร้างไฟล์ `.list` และผูกคีย์เฉพาะเจาะจงด้วย `signed-by`:**
   ```bash
   echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu focal stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
   ```
   *ตรวจสอบ:* รัน `cat /etc/apt/sources.list.d/docker.list` เพื่อยืนยันว่ามีออปชัน `signed-by=/etc/apt/keyrings/docker.gpg` ครบถ้วน

4. **อัปเดตฐานข้อมูล APT เพื่อทดสอบการทำงานของคีย์:**
   ```bash
   sudo apt update
   ```
   ระบบต้องดึง Metadata จาก URL ของ 3rd Party ได้สำเร็จโดยไม่มี Error หรือ Warning เรื่อง GPG Signature

---

## 4. การถอน 3rd Party Repository, GPG Key และแพ็กเกจตกค้าง (Obsolete & Residual Configs)

Repository ภายนอกที่เลิกใช้งานหรือถูกผู้พัฒนาทอดทิ้งอาจกลายเป็นช่องทางโจมตี (Abandoned Repo / Domain Takeover) จึงควรถอนออกพร้อมคีย์และแพ็กเกจที่เกี่ยวข้องอย่างหมดจด

### 4.1 ลบไฟล์ตั้งค่า Repository และ GPG Key
1. **ตรวจสอบและลบไฟล์ `.list` ของคลังซอฟต์แวร์:**
   ```bash
   # ดูรายชื่อไฟล์ทั้งหมด
   ls -l /etc/apt/sources.list.d/

   # ลบไฟล์เป้าหมาย (เช่น docker.list)
   sudo rm /etc/apt/sources.list.d/<ชื่อไฟล์ที่ต้องการลบ>.list
   ```
2. **ตรวจสอบและลบไฟล์ GPG Key ที่เคยอนุญาต:**
   ตรวจสอบทั้งใน `/etc/apt/keyrings/` (มาตรฐานใหม่) และ `/usr/share/keyrings/`:
   ```bash
   ls -l /etc/apt/keyrings/
   sudo rm /etc/apt/keyrings/<ชื่อไฟล์คีย์>.gpg
   ```
3. **รีเฟรชฐานข้อมูล APT และลบ Dependency ส่วนเกิน:**
   ```bash
   sudo apt update
   sudo apt autoremove
   ```

### 4.2 สแกนและถอนรากถอนโคนแพ็กเกจตกค้าง (Obsolete Packages)
เมื่อลบ Repository ออกแล้ว แพ็กเกจที่เคยติดตั้งจากคลังนั้นจะถูกตัดขาดจากการอัปเดตและเปลี่ยนสถานะเป็น **Obsolete** ทันที:

1. **ค้นหาแพ็กเกจ Obsolete ด้วยฟีเจอร์ Pattern Search (`~o`):**
   ```bash
   apt list ~o
   ```
   *การอ่านผล:* แพ็กเกจที่ไม่มีคลังต้นทางอ้างอิงจะแสดงพร้อมสถานะ `[installed,local]`
2. **ถอนการติดตั้งพร้อมล้างไฟล์ตั้งค่าด้วย `purge`:**
   ```bash
   sudo apt purge <ชื่อแพ็กเกจที่ต้องการลบ>
   ```
   *ตรวจสอบ:* รัน `apt list ~o` ซ้ำอีกครั้งจนไม่เหลือแพ็กเกจเป้าหมาย
3. **เก็บกวาดเศษซากไฟล์ตั้งค่าเก่าทั้งระบบ (สถานะ `rc` - Residual Configs):**
   หากในอดีตเคยลบซอฟต์แวร์ด้วย `apt remove` ธรรมดา ระบบจะยังเก็บไฟล์ Config ทิ้งไว้ในสถานะ `rc`:
   ```bash
   # ตรวจสอบแพ็กเกจสถานะ rc ที่ตกค้าง
   dpkg -l | grep '^rc'

   # สั่งล้างไฟล์ตั้งค่าตกค้างทั้งหมดในครั้งเดียว
   sudo apt purge $(dpkg -l | grep '^rc' | awk '{print $2}')
   ```

---

## 5. นิติวิทยาศาสตร์และการตรวจสอบประวัติการทำงานของ APT & DPKG ย้อนหลัง

ระบบ Linux บันทึกกิจกรรมการติดตั้ง อัปเกรด และลบแพ็กเกจไว้ในล็อกหลัก 3 ส่วน ซึ่งใช้ตรวจสอบย้อนหลังเมื่อสงสัยว่ามีแพ็กเกจผิดปกติหรือเกิดข้อผิดพลาดระหว่างอัปเดต

### 5.1 ตรวจสอบประวัติคำสั่งและผู้สั่งการ (`/var/log/apt/history.log`)
ไฟล์นี้บันทึก `Start-Date`, `Commandline`, ผู้สั่งรัน (`Requested-By`), รายการ `Install` / `Upgrade` / `Remove` และ `End-Date`:

```bash
# อ่านประวัติล่าสุดทั้งหมด
cat /var/log/apt/history.log

# คัดกรองเฉพาะคำสั่ง install, remove หรือ purge พร้อมแสดงวันที่ก่อนหน้า 1 บรรทัด
grep -E "Commandline:.*(install|remove|purge)" /var/log/apt/history.log -B 1 -A 2

# ค้นหาย้อนหลังในไฟล์ล็อกเก่าที่ถูกบีบอัด (Log Rotation .gz) โดยไม่ต้องแตกไฟล์
zgrep -E "Commandline:.*(install|remove)" /var/log/apt/history.log.*.gz
```

### 5.2 ตรวจสอบสถานะระดับ Low-Level ใน `/var/log/dpkg.log`
ใช้ยืนยันว่าการแตกไฟล์และติดตั้งระดับระบบเสร็จสมบูรณ์ (`status installed`) หรือค้างครึ่งกลาง (`status half-installed`):

```bash
grep " status installed " /var/log/dpkg.log
```

### 5.3 แกะรอยข้อความหน้าจอ Terminal ย้อนหลัง (`/var/log/apt/term.log`)
เก็บ Output ทุกบรรทัดที่แสดงบน Terminal ขณะ APT/DPKG ทำงาน รวมถึง Warning และ Error ของ Pre/Post-install scripts:

```bash
# 1. สแกนหาบรรทัดข้อผิดพลาดอย่างรวดเร็ว
grep -iE "error|failed|warning|dpkg:" /var/log/apt/term.log

# 2. เปิดอ่านบริบทแวดล้อมก่อนเกิด Error (กด / พิมพ์ error, กด n ไปจุดถัดไป, กด q เพื่อออก)
less /var/log/apt/term.log

# 3. ค้นหาข้อผิดพลาดย้อนหลังในไฟล์ Archive (.gz)
zgrep -iE "error|failed|dpkg:" /var/log/apt/term.log.*.gz
```

---

## 6. การกู้คืนระบบจากปัญหา Broken Packages, พื้นที่ดิสก์เต็ม และ System Errors

### 6.1 ลำดับขั้นตอนแก้ไข Broken Packages (จากเบาไปหาหนัก)
เมื่อการติดตั้งถูกขัดจังหวะ (เช่น เน็ตหลุดหรือปิด Terminal กะทันหัน) ให้ดำเนินการตามลำดับดังนี้:

1. **ซ่อมแซม Dependency ที่ขาดหายอัตโนมัติ:**
   ```bash
   sudo apt --fix-broken install
   ```
2. **บังคับประมวลผลแพ็กเกจที่แตกไฟล์แล้วแต่ยังไม่ได้ตั้งค่า (Unpacked / Unconfigured):**
   ```bash
   sudo dpkg --configure -a
   ```
3. **บังคับถอนแพ็กเกจต้นเหตุที่เสียหายหนัก (กรณี 2 ขั้นตอนแรกไม่สำเร็จ):**
   ```bash
   # ลองลบผ่าน APT ก่อน
   sudo apt remove --purge <package_name>

   # หาก APT ลบไม่ได้ ให้บังคับลบระดับ DPKG
   sudo dpkg --remove --force-remove-reinstreq <package_name>
   ```
   *ตรวจสอบ:* `dpkg -l | grep <package_name>` ต้องไม่พบสถานะค้างในระบบอีก
4. **ล้างแคชไฟล์ติดตั้งที่อาจเสียหายและสร้างฐานข้อมูลใหม่:**
   ```bash
   sudo apt clean
   sudo apt update
   ```

### 6.2 การตรวจสอบและกู้คืนพื้นที่ดิสก์เมื่อ APT ติดตั้งไม่ผ่าน
พาร์ทิชัน `/` หรือ `/var` ที่เต็ม (Use% 98%–100%) จะทำให้ APT ไม่สามารถเขียนแคชหรือแตกไฟล์ `.deb` ได้:

```bash
# 1. ตรวจสอบพื้นที่ว่างของทุกพาร์ทิชัน
df -h

# 2. ตรวจสอบขนาดไดเรกทอรีที่มักกินพื้นที่สูง
sudo du -sh /var/cache/apt/ /var/log/ /tmp/

# 3. เคลียร์ไฟล์แคช .deb ของ APT ทันที
sudo apt clean

# 4. กำจัดแพ็กเกจส่วนเกินและบีบขนาด Systemd Journal ให้เหลือย้อนหลัง 3 วัน
sudo apt autoremove --purge
sudo journalctl --vacuum-time=3d
```

### 6.3 การวิเคราะห์ System Log เพื่อหาต้นตอปัญหาเบื้องหลังระดับ OS
หากบริการที่เพิ่งอัปเดตสตาร์ทไม่ขึ้นหรือมีปัญหาในระดับระบบปฏิบัติการ:

```bash
# 1. สแกนหา Error ระดับระบบของการบูทรอบปัจจุบัน
journalctl -p err -b

# 2. ติดตาม Log ของ Service เป้าหมายแบบเรียลไทม์ (เปลี่ยน nginx เป็นชื่อบริการ เช่น ssh หรือ docker)
journalctl -u nginx -f

# 3. ค้นหาเหตุการณ์วิกฤต 50 รายการล่าสุดจากไฟล์ /var/log/syslog
sudo grep -iE "error|fail|crit" /var/log/syslog | tail -n 50
```

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/03 - Linux & OS Mastery/สถิติส่วนแบ่งตลาดระบบปฏิบัติการโลก (Statcounter OS Market Share) & การวิเคราะห์ Attack Surface.md | Tags: android, attack-surface, ios, linux, os-market-share, statcounter, windows | โยงถึง: มัลแวร์ android tzrat - แอบสตรีมหน้าจอผ่าน adb + scrcpy ขโมย otp, เกณฑ์ mdm & ir playbook, คู่มือสรุป matplotlib, numpy & pandas สำหรับสร้างกราฟ data visualization]

# 📊 สถิติส่วนแบ่งตลาดระบบปฏิบัติการโลก (`Statcounter Global Stats`) & การวิเคราะห์ Attack Surface

> **แหล่งข้อมูลอ้างอิง:** https://gs.statcounter.com/os-market-share — เครื่องมือแสดงสัดส่วนผู้ใช้งานระบบปฏิบัติการ (Operating System) จากการเข้าชมเว็บไซต์ทั่วโลกผ่านเครือข่าย Statcounter ย้อนหลังได้ตั้งแต่ปลายปี 2008 ถึงปัจจุบัน

---

## 1. ภาพรวมสัดส่วนระบบปฏิบัติการทั่วโลก (Worldwide — ทุกแพลตฟอร์มรวมกัน, ต.ค. 2026)

| อันดับ | ระบบปฏิบัติการ (OS) | ส่วนแบ่งตลาด (Worldwide) | นัยสำคัญด้าน Cybersecurity & Attack Surface |
| :---: | :--- | :---: | :--- |
| **1** | **Android** | **`44.56%`** | เป้าหมายอันดับ 1 ของภัยคุกคามฝั่งผู้ใช้ทั่วไป (เช่น APK ปลอม, Accessibility Abuse, มัลแวร์ดูดหน้าจออย่าง TZRat) |
| **2** | **Windows** | **`29.08%`** | เป้าหมายหลักของเครื่องทำงานองค์กร (Endpoint / Active Directory) เสี่ยงต่อ Infostealer, RAT, DLL Side-loading และ Ransomware สูงที่สุด |
| **3** | **iOS** | **`17.45%`** | ระบบปิดที่มีความปลอดภัยสูง แต่เป็นเป้าหมายมูลค่าสูงของ Exploit Kit ขั้นสูง (เช่น การ Routing ผ่านแคมเปญ Web Supply Chain) และ Spyware ระดับรัฐ |
| **4** | **OS X / macOS** | **`3.74%` + `2.20%` (`5.94%`)** | นิยมสูงในกลุ่ม Developer, DevOps และผู้บริหารระดับสูง จึงมักตกเป็นเป้าหมายของ Fake Job Assessment และ Supply Chain Infostealer |
| **5** | **Linux** | **`2.15%`** *(ฝั่งเข้าเว็บ)* | แม้สัดส่วนฝั่งเบราว์เซอร์ผู้ใช้ทั่วไปจะอยู่ที่ ~2% แต่ในฝั่ง **Cloud Server, Docker/Kubernetes และโครงสร้างพื้นฐานหลังบ้าน Linux ครองสัดส่วนหลักของโลก** |

---

## 2. ฟีเจอร์การกรองและส่งออกข้อมูลบน Statcounter เพื่อใช้วิเคราะห์งานจริง

1. **กรองตามภูมิภาค/ประเทศ (`Region / Country`):** เปรียบเทียบสัดส่วนทั่วโลก (Worldwide) กับเฉพาะ **ประเทศไทย (Thailand)** เพื่อดูว่ากลุ่มเป้าหมายในไทยใช้อุปกรณ์ระบบใดมากที่สุด
2. **แยกประเภทอุปกรณ์ (`Platform`):** กรองดูเฉพาะ `Desktop`, `Mobile`, `Tablet` หรือ `Console` (เช่น หากกรองเฉพาะ `Desktop` สัดส่วนของ **Windows** จะพุ่งขึ้นเป็นอันดับ 1 ทันที)
3. **ปรับความถี่ช่วงเวลา (`Period`) & ดาวน์โหลดข้อมูลดิบ:** เลือกดูรายวัน รายเดือน รายไตรมาส หรือรายปี พร้อมกดดาวน์โหลดเป็นไฟล์ **`.csv`** (นำไปพล็อตต่อด้วย Matplotlib & Pandas) หรือบันทึกภาพกราฟ **`.png`** ไปทำสไลด์รายงานได้ทันที

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/04 - Auth & Hardware Security/สถาปัตยกรรม True MPC-TSS, ห้องนิรภัยฮาร์ดแวร์ TEE + mTLS Remote Attestation & โค้ด C แบบ Constant-Time.md | Tags: amd-sev, c-programming, constant-time, include, intel-sgx, mpc, mtls, nitro-enclaves, remote-attestation, side-channel-attack, tee, tss | โยงถึง: -]

# 🏛️ สถาปัตยกรรม `True MPC-TSS`, ห้องนิรภัยฮาร์ดแวร์ `TEE + mTLS Remote Attestation` & การเขียนโค้ด C แบบ `Constant-Time`

บทเรียนเชิงสถาปัตยกรรมจากเหตุการณ์ `Web3Auth` ชี้ให้เห็นว่าการออกแบบระบบจัดการกุญแจและระบบการเงินระดับสูงต้องปกป้องข้อมูลแม้ในจังหวะที่กำลังประมวลผลอยู่ใน RAM (**Data in Use**) และขจัด **Single Point of Failure (SPOF)** อย่างเด็ดขาด

---

## 1. สถาปัตยกรรม `True MPC / TSS` (ไร้การประกอบร่าง Private Key ในหน่วยความจำ)

1. **Zero Key Reconstruction:** ต่างจากระบบรุ่นเก่าที่ดึง Key Shares มารวมเป็น Private Key ชั่วคราวใน RAM (ซึ่งเสี่ยงถูก Memory Dump) ระบบ **True Multi-Party Computation (`MPC`) / Threshold Signature Scheme (`TSS`)** จะให้แต่ละโหนดคำนวณ Partial Signature ของตนเอง แล้วนำผลลัพธ์ทางคณิตศาสตร์มารวมเป็นลายเซ็นที่ถูกต้อง **โดยที่ Private Key ตัวเต็มไม่เคยถูกสร้างขึ้นมาในระบบเลย (`Never Reconstructed`)**
2. **Decentralized Quorum (2-of-3 ที่ผู้ให้บริการไม่มีอำนาจเบ็ดเสร็จ):**
   - **Share 1:** อยู่ใน `Secure Enclave` / `Keychain` บนอุปกรณ์ผู้ใช้
   - **Share 2:** เข้ารหัสเก็บไว้ใน Cloud Storage ส่วนตัวของผู้ใช้
   - **Share 3:** อยู่ที่โหนดของผู้ให้บริการ TSS *(หากโหนดผู้ให้บริการถูกเจาะ แฮกเกอร์ก็ยังขาด Share ฝั่งผู้ใช้ จึงโอนสินทรัพย์ไม่ได้)*
3. **Transaction-Bound OAuth Tokens & OPA Policy Engine:** ผูก OAuth Token เข้ากับ **Hash ของธุรกรรมที่จะเซ็นเท่านั้น** ร่วมกับการสื่อสารระหว่างโหนดผ่าน `mTLS` และตรวจบริบทความเสี่ยงด้วย `Open Policy Agent (OPA)`

---

## 2. การผสาน `TEE` เข้ากับ `Inside-Enclave mTLS` & กระบวนการ `Remote Attestation` 5 ขั้นตอน

**Trusted Execution Environment (`TEE` เช่น Intel SGX, AMD SEV, AWS Nitro Enclaves)** แบ่งพื้นที่ใน CPU และ RAM เป็นห้องนิรภัยเข้ารหัสระดับฮาร์ดแวร์ที่แม้แต่ **Root บน Host OS หรือ Hypervisor ก็แอบอ่านไม่ได้**:

- **กฎเหล็ก Inside-Enclave mTLS Termination:** ห้ามให้ TLS ไปถอดรหัสจบแค่ที่ Load Balancer (เช่น Nginx) หรือ Host OS เด็ดขาด! ต้องย้ายจุดรับ `mTLS` เข้าไปรัน **ข้างใน TEE Enclave** เพื่อให้ข้อมูลวิ่งเป็น Ciphertext ทะลุผ่าน OS เข้าไปถอดรหัสใน CPU โดยตรง

```mermaid
sequenceDiagram
    participant Client as Client / Relying Party
    participant Host as Untrusted Host OS
    participant Enclave as CPU TEE Enclave + Silicon Key
    Enclave->>Enclave: 1. Initial Measurement (วัดค่า Hash โค้ด เช่น MRENCLAVE)
    Enclave->>Enclave: 2. สร้างคู่กุญแจชั่วคราว (Public/Private Key) ใน RAM เข้ารหัส
    Enclave->>Enclave: 3. เซ็น Attestation Quote ด้วย Silicon Attestation Key ของชิป
    Enclave->>Host: 4. ส่งออก Attestation Report (Hash + Enclave PubKey + Signature)
    Host->>Client: ส่งต่อ Report ข้ามเครือข่าย
    Client->>Client: 5. ตรวจใบรับรองกับ Hardware CA (Intel/AMD/AWS) & เทียบ Expected Hash
    Client->>Enclave: เริ่มสร้าง Attestation-Bound mTLS Tunnel ตรงเข้าสู่ Enclave!
```

---

## 3. การป้องกัน `Side-Channel Attacks (SCA)` ด้วย `Constant-Time C Programming`

แม้ข้อมูลจะอยู่ใน TEE แต่ CPU ยังแชร์ Cache (`L1/L2/L3`) และวงจรไฟฟ้าร่วมกัน แฮกเกอร์จึงอาจใช้ **Cache Timing Attack (`Prime+Probe`, `Flush+Reload`)** หรือช่องโหว่ Speculative Execution (`Spectre`, `L1TF`) จับเวลาความต่างระดับนาโนวินาทีเพื่อเดาบิตของกุญแจลับ

### 3.1 เปรียบเทียบโค้ด C ที่มีช่องโหว่ Early Exit vs โค้ดแบบ Constant-Time
```c
#include <stdint.h>
#include <stdbool.h>
#include <stddef.h>

// ❌ มีช่องโหว่ Timing Leak: ทันทีที่เจอบิตแรกไม่ตรง ฟังก์ชันจะกระโดดออก (Early Exit) ทันที!
bool insecure_compare(const uint8_t *secret, const uint8_t *input, size_t length) {
    for (size_t i = 0; i < length; i++) {
        if (secret[i] != input[i]) {
            return false;
        }
    }
    return true;
}

// ✅ ปลอดภัย (Constant-Time + Compiler Barrier): วิ่งครบทุกบิตเสมอและไม่มี Instruction Branching ตามค่าลับ
__attribute__((optimize("O0")))
int secure_compare(const uint8_t *secret, const uint8_t *input, size_t length) {
    uint8_t result = 0;

    for (size_t i = 0; i < length; i++) {
        // XOR (^) ได้ 0 เมื่อบิตตรงกัน และใช้ OR (|) สะสมความต่างโดยไม่ใช้ if-else
        result |= secret[i] ^ input[i];

        // Inline Assembly Barrier ป้องกันไม่ให้ Compiler (-O2/-O3) แอบแปลงกลับเป็น Early Exit!
        __asm__ volatile("" : "+g" (result) : : "memory");
    }

    // คืนค่า 1 เมื่อ result == 0 และคืนค่า 0 เมื่อเป็นค่าอื่น โดยไม่เกิด Conditional Jump
    return (1 & ((result - 1) >> 8));
}
```

### 3.2 วิธีตรวจสอบไบนารีด้วย `objdump` ว่า Compiler ไม่ได้แอบสร้าง `Early Exit`
```bash
# คอมไพล์ด้วยระดับ Optimization จริงบน Production แล้วถอดรหัสดูชุดคำสั่ง x86 Assembly
gcc -O2 -c crypto_utils.c -o crypto_utils.o
objdump -d crypto_utils.o | grep -A 20 "<secure_compare>:"
```
- **จุดสังเกตใน Assembly:** ภายในลูปเปรียบเทียบข้อมูลลับ **ต้องไม่มีคำสั่งกระโดดตามเงื่อนไข (`je`, `jne`, `jz`, `jnz`) ที่หนีออกจากฟังก์ชันกลางคัน** (จะมีได้เฉพาะคำสั่งวนลูปเช็กจำนวนรอบ `cmp %rdx,%rax` เท่านั้น)
- **การตั้งค่าระดับ Infrastructure เสริม:** ปิด **Hyper-Threading (`SMT`)** ใน BIOS, ทำ **CPU Core Pinning** แยกคอร์ให้ TEE แบบ Exclusive และอัปเดต **CPU Microcode** ใน CI/CD Image เสมอ

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/Deterministic PRNG (Pseudo-Random Number Generator).md | Tags: - | โยงถึง: -]

ในโลกความเป็นจริง คอมพิวเตอร์ไม่มีความสามารถในการสร้าง "ความสุ่ม" (True Randomness) ด้วยตัวมันเองได้ เพราะคอมพิวเตอร์คือเครื่องจักรทางตรรกะที่ทำงานตามคำสั่งที่ถูกเขียนไว้ล่วงหน้าอย่างตายตัว (Deterministic)

เมื่อคุณต้องการตัวเลขสุ่มในระบบคอมพิวเตอร์ สิ่งที่คุณได้ไม่ใช่ความสุ่มจริงๆ แต่เป็น **PRNG (Pseudo-Random Number Generator)** หรือ "ตัวสร้างเลขสุ่มเทียม" ซึ่งทำงานอยู่บนพื้นฐานของ **ความสุ่มแบบคาดเดาได้ (Deterministic Randomness)**

## กลไกความสุ่มลวงตา (How it works)

PRNG ไม่ได้สุ่มอะไรเลยในเชิงกายภาพ แต่มันคือ **สมการคณิตศาสตร์** ที่ต้องการจุดเริ่มต้นจุดหนึ่งที่เรียกว่า **Seed (ค่าเริ่มต้น)**

- เมื่อคุณป้อนค่า Seed ลงในสมการ PRNG มันจะทำการคำนวณและพ่นตัวเลขออกมาเป็นชุด
    
- **ตรรกะความเป็นจริงคือ:** หากคุณใช้ค่า Seed เดิม และใช้สมการ PRNG ตัวเดิม คุณจะได้ "ตัวเลขชุดเดิมเหมือนกันทุกประการ" เสมอ 100%
    

ด้วยเหตุนี้ มันจึงถูกเรียกว่า Deterministic (ถูกกำหนดไว้แล้ว) และ Predictable (คาดเดาได้)

## มองมุมกลับแบบ Devil's Advocate: ทำไมเรื่องนี้ถึงอันตราย?

ถ้าเรามองตามหลักเหตุผล หากคุณกำลังเขียนโปรแกรมเกม การสุ่มไอเทมดรอปด้วย PRNG ปกติ (เช่น ดึงค่า Seed จากเวลาของระบบนาฬิกาคอมพิวเตอร์ - System Clock) ถือว่ายอมรับได้ เพราะผลลัพธ์ไม่ได้มีผลกระทบร้ายแรง

แต่ในมุมมองด้านความมั่นคงปลอดภัย (Cybersecurity) การยอมรับว่า PRNG คือ "ความสุ่ม" ถือเป็น **ตรรกะที่วิบัติและนำไปสู่ความหายนะ**

1. **จุดอ่อนของการใช้เวลาเป็น Seed:** โปรแกรมเมอร์หลายคนมักใช้เวลา (Timestamp) ระดับมิลลิวินาทีของเครื่องเซิร์ฟเวอร์มาเป็นค่า Seed หากแฮ็กเกอร์รู้ว่าเซิร์ฟเวอร์ของคุณสร้าง Session ID, Token หรือ Key ในเวลาใด แฮ็กเกอร์สามารถคำนวณย้อนกลับ (Reverse Engineer) เพื่อหาค่า Seed และสร้างตัวเลขชุดเดียวกันออกมาเพื่อสวมรอยเข้าระบบได้ทันที
    
2. **การเข้ารหัสที่พังทลาย (Broken Cryptography):** อัลกอริทึมการเข้ารหัสเครือข่ายจะไม่มีความหมายเลย หากกุญแจ (Encryption Key) ที่ใช้ล็อกข้อมูล ถูกสุ่มขึ้นมาจาก PRNG ธรรมดา เพราะคนที่รู้สมการและเดาค่า Seed ได้ ก็จะถอดรหัสได้ทั้งหมด
    

## ทางออกในโลกความเป็นจริง

เพื่อเบรกความเสี่ยงตามหลักตรรกะ ระบบที่ต้องการความปลอดภัยสูงจะไม่ใช้ PRNG ธรรมดา แต่จะใช้ 2 ทางเลือกนี้:

|**ประเภท**|**หลักการทำงาน**|**ความเหมาะสม**|
|---|---|---|
|**CSPRNG** (Cryptographically Secure PRNG)|ยังเป็นสมการคณิตศาสตร์ แต่ถูกออกแบบให้ยุ่งยากมากจนไม่สามารถคำนวณย้อนกลับเพื่อหาค่า Seed ได้ในเวลาอันสั้น และมีการดึงค่าเอนโทรปี (Entropy) จากระบบปฏิบัติการมาผสม|มาตรฐานที่ใช้ในระบบ Security, การสร้าง Token และ Key ในปัจจุบัน|
|**TRNG** (True Random Number Generator)|ทิ้งสมการคณิตศาสตร์ไป แล้วอาศัยปรากฏการณ์ทางกายภาพที่คาดเดาไม่ได้จริงๆ เช่น สัญญาณรบกวนทางคลื่นวิทยุ (Thermal noise) หรือการสลายตัวของสารกัมมันตรังสี|ใช้ในระบบที่ต้องการความปลอดภัยขั้นสูงสุดระดับสถาบันการเงินหรือการทหาร|

> **ข้อคิดตามหลักความเป็นจริง:** อย่าเชื่อใจฟังก์ชันอย่าง `Math.random()` ในการทำระบบที่ต้องการความปลอดภัย เพราะหลังบ้านของมันคือ Deterministic PRNG ที่พร้อมจะถูกคาดเดาได้เสมอเมื่อเงื่อนไขครบ

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/Deterministic Pseudo-randomness.md | Tags: - | โยงถึง: -]

ความสุ่มแบบหลอกที่เกิดจากสมการคณิตศาสตร์ ซึ่งมีแบบแผนที่สามารถคำนวณหรือคาดเดาได้หากทราบค่าเริ่มต้น (Seed)

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/Harvest Now, Decrypt Later (HNDL).md | Tags: - | โยงถึง: -]

กลยุทธ์การดักเก็บข้อมูลที่เข้ารหัสไว้ในปัจจุบัน เพื่อนำไปถอดรหัสในอนาคตด้วยคอมพิวเตอร์ควอนตัม

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/MLKEM _ MLDSA.md | Tags: - | โยงถึง: -]

มาตรฐานการเข้ารหัสและลายเซ็นดิจิทัลยุคใหม่ (อ้างอิง FIPS 203/204) ที่ออกแบบมาเพื่อป้องกันภัยจากควอนตัม

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/PQC Secure Boot.md | Tags: - | โยงถึง: -]

**PQC (Post-Quantum Cryptography)**

 ชุดอัลกอริทึมการเข้ารหัสลับที่ถูกออกแบบมาให้ทนทานต่อการโจมตีจากทั้งคอมพิวเตอร์คลาสสิกและคอมพิวเตอร์ควอนตัม
 
**ความท้าทายในการเปลี่ยนผ่านสู่มาตรฐาน PQC:** วิเคราะห์ความกดดันที่ผู้ผลิตโดรนและสตาร์ทอัพต้องเผชิญ ทั้งในแง่ของกฎระเบียบโลก (เช่น CNSA 2.0) และความคุ้มค่าเชิงธุรกิจในการลงทุนกับเทคโนโลยีที่ยังอยู่ในช่วงเริ่มต้น

-----
**Post-Quantum Cryptography (PQC) Secure Boot** หมายถึงการรักษาความปลอดภัยของกระบวนการบูต (โดยเฉพาะ UEFI Secure Boot และ Root-of-Trust ของเฟิร์มแวร์/ระบบฝังตัว) โดยใช้ขั้นตอนวิธีลายเซ็นดิจิทัลที่ต้านทานควอนตัม แทนที่ (หรือใช้ร่วมกับ) ขั้นตอนวิธีแบบคลาสสิก เช่น RSA-2048 หรือ ECDSA

### ทำไมจึงสำคัญ
Secure Boot ในปัจจุบันพึ่งพาการเข้ารหัสด้วยกุญแจสาธารณะ (ส่วนใหญ่เป็น RSA และ ECC) ซึ่งคอมพิวเตอร์ควอนตัมขนาดใหญ่ที่ใช้ Shor’s algorithm สามารถทำลายได้ เฟิร์มแวร์และอิมเมจบูตมีอายุการใช้งานยาวนานมาก จึงต้องเริ่มย้ายไปใช้เทคโนโลยีใหม่ตั้งแต่เนิ่น ๆ  
CNSA 2.0 ของ NSA กำหนดให้การลงนามซอฟต์แวร์/เฟิร์มแวร์ใช้ขั้นตอนวิธีที่ปลอดภัยจากควอนตัมเป็นค่าเริ่มต้นภายในประมาณปี 2025 และเป็นทางเลือกเดียวภายในปี 2030 หน่วยงานระดับชาติอื่น ๆ ก็มีแนวทางคล้ายกัน

### ขั้นตอนวิธี PQC ที่เกี่ยวข้องกับ Secure Boot
ตัวเลือกที่ NIST มาตรฐานหรือแนะนำ และมักถูกใช้หรือประเมินสำหรับบูต:

| ขั้นตอนวิธี              | มาตรฐาน / สเปก          | ประเภท                  | หมายเหตุสำหรับ Secure Boot |
|------------------------|--------------------------|-----------------------|-----------------------|
| **ML-DSA** (Dilithium) | FIPS 204                | แบบแลตทิซ (ไม่มีสถานะ) | ตัวเลือกหลักสำหรับงานทั่วไป สมดุลดีระหว่างขนาดและประสิทธิภาพ |
| **SLH-DSA** (SPHINCS+) | FIPS 205                | แบบแฮช (ไม่มีสถานะ)   | ความปลอดภัยสูงมาก ลายเซ็นใหญ่ ได้รับความนิยมในฮาร์ดแวร์เปิดบางตัว (เช่น OpenTitan) |
| **LMS / HSS**          | RFC 8554 / NIST SP 800-208 | แบบแฮช (มีสถานะ) | ความเร็วในการตรวจสอบดีเยี่ยม และลายเซ็นเล็ก การจัดการสถานะเป็นความท้าทายหลัก |
| **XMSS**               | RFC 8391                | แบบแฮช (มีสถานะ) | คล้ายกับ LMS |

แนวทางแบบไฮบริด (ลายเซ็นคลาสสิก + PQC) ถูกแนะนำอย่างกว้างขวางในช่วงเปลี่ยนผ่าน เพื่อความคล่องตัวทางคริปโตและความต่อเนื่อง

### ความคืบหน้าในอุตสาหกรรม
- **UEFI Forum**: กำลังปรับปรุงสเปกเพื่อรองรับความคล่องตัวทางคริปโตใน Secure Boot (รองรับหลายลายเซ็น ตัวบ่งชี้ขั้นตอนวิธี การเปลี่ยนแปลงการจัดการ db/dbx/PK/KEK และ EFI Crypto Indicator Table) เป้าหมายคือทำให้โครงสร้างพื้นฐานพร้อมสำหรับ PQC โดยไม่บังคับขั้นตอนวิธีเฉพาะ
- **โซลูชันฮาร์ดแวร์**:
  - Microchip Trust Shield TS1800 / TS50x: เร่งด้วยฮาร์ดแวร์สำหรับ ML-DSA, LMS, ML-KEM ใน Platform Root of Trust และตัวควบคุม Secure Boot
  - PQSecure Technologies: PQSecure-Boot (HW IP + ไลบรารีซอฟต์แวร์) รองรับ ML-DSA, LMS, SLH-DSA
  - อื่น ๆ: SEALSQ, PQShield, OpenTitan (SPHINCS+/SLH-DSA ใน mask ROM), และ IP core สำหรับ FPGA/ASIC ต่าง ๆ
- **การนำไปใช้จริง**: HP เปิดตัว Secure Boot แบบไฮบริด RSA + LMS ที่ปลอดภัยจากควอนตัมตั้งแต่ปี 2024 OpenTitan รองรับ post-quantum secure boot ด้วย SPHINCS+ ตั้งแต่ตัวอย่างซิลิคอนรุ่นแรก

### ข้อควรพิจารณาในทางปฏิบัติ
- **ประสิทธิภาพการตรวจสอบ** สำคัญมาก (ต้องเร็วบน boot ROM หรือเฟิร์มแวร์ระยะแรกที่มีข้อจำกัด) ขั้นตอนวิธีแบบแฮชมักทำได้ดีในจุดนี้
- **ขนาดลายเซ็นและกุญแจ** ใหญ่กว่า RSA/ECDSA → ส่งผลต่อการจัดเก็บในแฟลช ฐานข้อมูลใบรับรอง และเวลาในการถ่ายโอน
- **ขั้นตอนวิธีที่มีสถานะ** (LMS/XMSS) ต้องจัดการสถานะกุญแจอย่างระมัดระวังเพื่อป้องกันการใช้ซ้ำ การสูญเสียสถานะอาจทำให้การอัปเดตใช้ไม่ได้
- **ความคล่องตัวทางคริปโต** จำเป็น: ระบบควรรองรับหลายขั้นตอนวิธีและลายเซ็นไฮบริด เพื่อให้เปลี่ยนขั้นตอนวิธีได้ในภายหลังโดยไม่ต้องออกแบบฮาร์ดแวร์ใหม่
- **Root of Trust** ต้องปลอดภัยจากควอนตัมตั้งแต่เปิดเครื่องครั้งแรก (การตรวจสอบที่บังคับด้วยฮาร์ดแวร์ดีกว่าการใช้ซอฟต์แวร์ล้วน)
- อุปกรณ์เดิมบางตัวอาจได้รับความคุ้มครองบางส่วนผ่านการออกแบบที่ชาญฉลาด (เช่น ใช้เฉพาะสมมาตร/แฮช หรือตัวควบคุม RoT ภายนอก) แต่การป้องกันเต็มรูปแบบมักต้องใช้ซิลิคอนใหม่หรืออัปเดตเฟิร์มแวร์ในกรณีที่ทำได้

### สรุป
PQC Secure Boot เป็นหัวข้อที่มีความสำคัญสูงและมีการพัฒนาอย่างต่อเนื่อง เส้นทางที่แนะนำคือใช้ลายเซ็นไฮบริดในปัจจุบัน แล้วค่อย ๆ ย้ายไปใช้ PQC ล้วน (หลัก ๆ คือ ML-DSA หรือแบบแฮช) เมื่อมาตรฐานเติบโตเต็มที่และการรองรับฮาร์ดแวร์แพร่หลายมากขึ้น UEFI ผู้ผลิตซิลิคอนรายใหญ่ และแนวทางจากหน่วยงานรัฐบาล ล้วนสอดคล้องกันในการทำให้การเปลี่ยนผ่านนี้เป็นไปได้จริงทั้งในคอมพิวเตอร์และระบบฝังตัว/IoT

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/QKMS (Quantum Key Management System).md | Tags: - | โยงถึง: -]

ระบบบริหารจัดการกุญแจรหัสลับในระดับเครือข่าย เพื่อให้มั่นใจว่าการแจกจ่ายรหัสเป็นไปอย่างปลอดภัยและอยู่ภายใต้อำนาจควบคุมของผู้ใช้งานเอง

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/QRNG - Quantum Random Number Generator.md | Tags: - | โยงถึง: -]

**QRNG** ย่อมาจาก **Quantum Random Number Generator** (เครื่องสร้างเลขสุ่มควอนตัม)
เครื่องกำเนิดตัวเลขสุ่มที่อาศัยปรากฏการณ์ทางฟิสิกส์ควอนตัม เพื่อให้ได้ความสุ่มที่แท้จริงและคาดเดาไม่ได้
### QRNG คืออะไร?
เป็นอุปกรณ์หรือระบบที่สร้าง **เลขสุ่มแท้จริง (true random numbers)** โดยอาศัยปรากฏการณ์ทางฟิสิกส์ควอนตัม ซึ่งโดยธรรมชาติแล้วมีลักษณะไม่แน่นอนและคาดเดาไม่ได้

ต่างจากวิธีทั่วไป:
- **PRNG (Pseudo-Random Number Generator)**: ใช้สูตรคณิตศาสตร์ + ค่าเริ่มต้น (seed) → ถ้ามีคนรู้ seed ก็สามารถทำนายลำดับตัวเลขได้
- **TRNG แบบคลาสสิก**: ใช้ปรากฏการณ์ทางกายภาพธรรมดา (เช่น เสียงรบกวนอิเล็กทรอนิกส์) ซึ่งยังอาจมีรูปแบบที่วิเคราะห์ได้บางส่วน

QRNG ใช้คุณสมบัติควอนตัม เช่น:
- การวัดสถานะซ้อนทับ (superposition) ของโฟตอน
- ความไม่แน่นอนของควอนตัม (uncertainty principle)
- การสลายตัวของสถานะควอนตัมเมื่อวัด

ผลลัพธ์ที่ได้จึงเป็นเลขสุ่มที่ **คาดเดาไม่ได้โดยพื้นฐาน** ตามกฎของฟิสิกส์

### ใช้ทำอะไร?
- สร้างกุญแจเข้ารหัส (cryptographic keys) ที่ปลอดภัยสูง
- ระบบความปลอดภัยไซเบอร์
- Quantum Key Distribution (QKD)
- เกม การจำลองทางวิทยาศาสตร์ และงานที่ต้องการความสุ่มระดับสูง

ปัจจุบันมีทั้งแบบชิปขนาดเล็ก (QRNG chip) ที่ใส่ในอุปกรณ์ได้ และแบบโมดูลประสิทธิภาพสูงจากบริษัทอย่าง ID Quantique, Quside เป็นต้น

สรุปสั้น ๆ: **QRNG = เครื่องสร้างเลขสุ่มจากควอนตัม** ที่ให้ความสุ่มแท้จริงและปลอดภัยกว่าวิธีแบบเดิมมาก โดยเฉพาะในงานด้านความปลอดภัยข้อมูล

---------------------
**การประยุกต์ใช้ QRNG (Quantum Random Number Generator)** มีหลากหลาย โดยเฉพาะในงานที่ต้องการความสุ่มแท้จริง (true randomness) ที่คาดเดาไม่ได้และปลอดภัยสูง

### 1. ด้านความปลอดภัยทางไซเบอร์และวิทยาการเข้ารหัส (Cryptography & Cybersecurity)
- สร้างกุญแจเข้ารหัส (cryptographic keys), nonces, salts และ Initialization Vectors (IVs) สำหรับอัลกอริทึมอย่าง AES, RSA, ECC รวมถึง Post-Quantum Cryptography (เช่น ML-KEM, ML-DSA)
- ใช้ในระบบ VPN, TLS/SSL, Hardware Security Modules (HSM) และ Key Management Systems
- เพิ่มความปลอดภัยให้กับการยืนยันตัวตน (authentication) และป้องกันการโจมตีแบบ replay
- เป็นส่วนสำคัญใน **Quantum Key Distribution (QKD)** สำหรับการเลือกสถานะหรือฐานการวัด

### 2. การเงินและการธนาคาร (Banking & Finance)
- ปกป้องธุรกรรมออนไลน์ ข้อมูลลูกค้า และการเข้ารหัสระบบธนาคาร
- ใช้ในระบบที่ต้องการความปลอดภัยระดับสูงและการปฏิบัติตามกฎระเบียบ (compliance)
- เร่งความเร็วของ Monte Carlo simulations ในการวิเคราะห์ความเสี่ยงทางการเงิน

### 3. เกมและการพนัน / ลอตเตอรี่ (Gaming & Lotteries)
- สร้างผลลัพธ์ที่สุ่มจริงและยุติธรรมในเกมออนไลน์ เครื่องสล็อต หรือการจับรางวัล
- ป้องกันการโกงโดยการทำนายผลลัพธ์ เพราะเลขสุ่มจาก QRNG ไม่มี bias และคาดเดาไม่ได้

### 4. อุปกรณ์มือถือและ IoT
- ฝังในสมาร์ทโฟน (เช่น Samsung Galaxy บางรุ่นร่วมกับ SK Telecom) เพื่อเพิ่มความปลอดภัยของแอป การทำธุรกรรม และการสื่อสาร
- ใช้เป็น root-of-trust ในอุปกรณ์ IoT, smart cards, eSIM และยานยนต์
- ช่วยสร้างกุญแจตอนผลิตอุปกรณ์เพื่อความปลอดภัยระยะยาว

### 5. การสื่อสารและเครือข่าย (Telecommunications & Secure Communications)
- เสริมระบบเข้ารหัสข้อมูลในเครือข่ายโทรคมนาคม
- ใช้ในดาวเทียม (เช่น โครงการอวกาศ) และการสื่อสารควอนตัมระยะไกล
- Entropy-as-a-Service (EaaS) สำหรับศูนย์ข้อมูลและคลาวด์

### 6. การวิจัยทางวิทยาศาสตร์และการจำลอง (Scientific Research & Simulations)
- Monte Carlo simulations ในฟิสิกส์ เคมี การเงิน และ AI
- งานที่ต้องการความสุ่มคุณภาพสูงเพื่อลด bias และเพิ่มความแม่นยำ

### 7. หน่วยงานรัฐบาล ทหาร และความมั่นคง
- ระบบสื่อสารลับ การจัดการสิทธิ์เข้าถึง และการป้องกันข้อมูลสำคัญ
- Public randomness beacons (เช่น ของ NIST) สำหรับการจับฉลาก การเลือกคณะลูกขุน หรือการจัดสรรทรัพยากรอย่างโปร่งใส

### 8. การใช้งานอื่น ๆ
- Blockchain และกระเป๋าเงินคริปโต (สร้าง private keys)
- ระบบ Identity Management และการจัดเก็บข้อมูลที่ปลอดภัย
- การเร่งงานที่ต้องใช้เลขสุ่มจำนวนมากในศูนย์ข้อมูล

**สรุป**: QRNG มีจุดเด่นเรื่องความสุ่มที่พิสูจน์ได้จากกฎฟิสิกส์ควอนตัม จึงเหมาะกับงานที่ต้องการความปลอดภัยสูง ความยุติธรรม และความน่าเชื่อถือในระยะยาว โดยเฉพาะในยุคที่คอมพิวเตอร์ควอนตัมกำลังพัฒนา

ปัจจุบันมีทั้งแบบชิปขนาดเล็ก (ฝังในอุปกรณ์) และแบบเครื่องประสิทธิภาพสูงสำหรับศูนย์ข้อมูล ทำให้การนำไปใช้กว้างขึ้นเรื่อย ๆ

---------
## จุดบอดทางตรรกะ: ทำไม 10 ล้านรูปแบบ ถึงโดนแฮ็กใน 1 วินาที?

ตามหลักเหตุผล โปรแกรมเมอร์ทั่วไปมักคิดว่า "ถ้ารหัสผ่านมี 6 หลัก แปลว่ามีโอกาสเดาถูก 1 ในล้าน (1,000,000 รูปแบบ) แฮ็กเกอร์คงต้องใช้เวลาเดานานมากกว่าจะสุ่มเจอ"

**Devil's Advocate:** ในโลกความเป็นจริง แฮ็กเกอร์ไม่ได้ใช้ระบบสุ่มเพื่อเดา "รหัสผ่าน" แต่พวกเขาเดา **"Seed"** หากระบบใช้เวลาปัจจุบัน (Timestamp) เป็น Seed แฮ็กเกอร์ที่รู้เวลาโดยประมาณ (เช่น ตอนที่ระบบส่งอีเมลรีเซ็ตรหัสผ่าน) จะรู้ทันทีว่าเซิร์ฟเวอร์ใช้ตัวเลขใดเป็นจุดเริ่มต้น จำนวน 1 ล้านรูปแบบ จะถูกบีบเหลือแค่ **การเดาเวลาบวกลบไม่กี่วินาที** (ไม่ถึง 10 รูปแบบ)

## 1. ตัวอย่างโค้ดที่มีช่องโหว่ (Vulnerable Code)

ในภาษา Python โมดูล `random` ทำงานแบบ PRNG ธรรมดา (ใช้สมการ Mersenne Twister) โค้ดด้านล่างนี้จำลองระบบที่สร้างรหัสผ่านชั่วคราว (OTP) 6 หลักแบบผิดวิธี

Python

```
import random
import time

def generate_temp_password():
    # [จุดตาย] ใช้เวลาของเซิร์ฟเวอร์ในระดับวินาทีมาเป็น Seed
    current_timestamp = int(time.time())
    random.seed(current_timestamp)
    
    # สุ่มตัวเลข 6 หลัก (100000 - 999999)
    password = str(random.randint(100000, 999999))
    return password

print(f"รหัสผ่านของคุณคือ: {generate_temp_password()}")
```

## 2. วิธีการที่แฮ็กเกอร์ใช้โจมตี (The Exploit)

สมมติว่าเหยื่อกดขอรีเซ็ตรหัสผ่าน แฮ็กเกอร์รู้ว่าระบบรันคำสั่งตอนเวลาประมาณ `1722874947` (Timestamp) แฮ็กเกอร์ไม่ต้องสนใจตัวเลข 6 หลัก แต่แค่เขียนโค้ดจำลองสมการ PRNG เดียวกัน แล้วใส่ Seed ในช่วงเวลานั้นลงไป

Python

```
import random

def crack_password(approximate_time):
    print("เริ่มเจาะรหัสผ่านจากการเดา Time Seed...")
    
    # เดาเวลาบวกลบ 5 วินาทีจากเวลาที่แฮ็กเกอร์คาดเดา
    for guessed_time in range(approximate_time - 5, approximate_time + 5):
        # บังคับให้ PRNG เริ่มต้นที่ Seed ที่เดา
        random.seed(guessed_time)
        
        # PRNG จะคายผลลัพธ์แบบ Deterministic ออกมาตามสมการเป๊ะๆ
        cracked_password = str(random.randint(100000, 999999))
        print(f"[Timestamp: {guessed_time}] รหัสที่ระบบน่าจะสร้างคือ -> {cracked_password}")

# สมมติเวลาที่แฮ็กเกอร์บันทึกได้จากการดักจับทราฟฟิก หรือดูเวลาส่งอีเมล
approx_time = 1722874947
crack_password(approx_time)
```

**ผลลัพธ์บนโลกความจริง:** แฮ็กเกอร์จะได้ชุดรหัสผ่านที่เป็นไปได้ทั้งหมดออกมาในเสี้ยววินาที และหนึ่งในรหัสนั้นคือรหัสผ่านจริงๆ ของระบบ นี่คือความน่ากลัวของการใช้ตรรกะที่คาดเดาได้มาสร้างความปลอดภัย

## 3. วิธีแก้ปัญหา (The Fix)

ตามหลัก Cybersecurity การสร้างอะไรก็ตามที่เกี่ยวข้องกับสิทธิ์การเข้าถึง (รหัสผ่าน, Session ID, Token) ห้ามใช้ `random` เด็ดขาด ต้องเปลี่ยนไปใช้ **CSPRNG** ซึ่งใน Python ได้เตรียมโมดูล `secrets` ไว้สำหรับงานนี้โดยเฉพาะ

Python

```
import secrets

def generate_secure_password():
    # โมดูล secrets จะไปดึงค่าความสุ่ม (Entropy) จากระบบปฏิบัติการ (เช่น /dev/urandom)
    # ซึ่งนำข้อมูลทางกายภาพในเครื่องที่คาดเดาไม่ได้เลยมาใช้เป็น Seed
    
    # สุ่มตัวเลข 6 หลักอย่างปลอดภัย (100000 - 999999)
    secure_password = str(secrets.randbelow(900000) + 100000)
    return secure_password

print(f"รหัสผ่านที่ปลอดภัยคือ: {generate_secure_password()}")
```

**ทำไมวิธีนี้ถึงแก้ปัญหาได้จริง?**

เพราะ `secrets` ไม่ได้รับ Seed จากค่าเวลาอีกต่อไป ต่อให้แฮ็กเกอร์รู้เวลาเป๊ะๆ ในระดับเสี้ยววินาที หรือรู้สภาพแวดล้อมของเซิร์ฟเวอร์ ก็ไม่มีจุดเชื่อมโยงทางสมการคณิตศาสตร์ให้สามารถคำนวณย้อนกลับเพื่อหารหัสผ่านของคุณได้เลย

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/สมการของ Mosca.md | Tags: - | โยงถึง: -]

**Mosca’s Equation (สมการของมอสกา)**

หลักการคำนวณเพื่อหาว่าเมื่อใดที่องค์กรต้องเริ่มเปลี่ยนผ่านระบบความปลอดภัย เพื่อให้ทันต่อการมาถึงของภัยคุกคามควอนตัม

**สมการของมอสก้า (Mosca’s theorem / Mosca’s inequality)** คือกรอบประเมินความเสี่ยงด้านความปลอดภัยทางไซเบอร์ที่เกี่ยวข้องกับคอมพิวเตอร์ควอนตัม โดย Michele Mosca (ผู้เชี่ยวชาญด้านควอนตัมคอมพิวติ้งและการเข้ารหัส)

### สมการหลัก
\[
X + Y > Z
\]

- **X** = ระยะเวลาที่ข้อมูลต้องคงความปลอดภัย (security shelf life / อายุการใช้งานของข้อมูลที่ต้องการปกป้อง เช่น 10–30 ปี สำหรับข้อมูลสำคัญ)
- **Y** = เวลาที่ใช้ในการย้ายระบบไปใช้การเข้ารหัสที่ทนทานต่อควอนตัม (migration time / เวลาในการเปลี่ยนไปใช้ Post-Quantum Cryptography)
- **Z** = เวลาที่คาดว่าคอมพิวเตอร์ควอนตัมที่มีความสามารถพอจะทำลายการเข้ารหัสปัจจุบันจะเกิดขึ้น (threat timeline / ระยะเวลาจนถึง “Q-Day”)

**ความหมาย**: ถ้า \( X + Y > Z \) แสดงว่าองค์กรมีความเสี่ยงสูง เพราะข้อมูลอาจถูกถอดรหัสได้ก่อนที่จะย้ายระบบเสร็จสมบูรณ์ (รวมถึงการโจมตีแบบ “harvest now, decrypt later” ที่เก็บข้อมูลเข้ารหัสไว้ก่อนแล้วถอดภายหลัง)

### ตัวอย่างง่าย ๆ
- ต้องการให้ข้อมูลปลอดภัยอีก 15 ปี (X = 15)
- ใช้เวลา 5–10 ปีในการอัปเกรดระบบ (Y = 5–10)
- คาดว่าคอมพิวเตอร์ควอนตัมจะพร้อมประมาณปี 2030–2035 (Z ≈ 4–9 ปี จากปัจจุบัน)

ถ้าผลรวม X + Y มากกว่า Z ต้องเริ่มย้ายระบบทันที

ทฤษฎีนี้ช่วยให้หน่วยงานและองค์กรประเมินว่าควรเริ่มเปลี่ยนไปใช้การเข้ารหัสหลังควอนตัม (Post-Quantum Cryptography) เร็วแค่ไหน และถูกใช้อย่างกว้างขวางในวงการ cybersecurity ปัจจุบัน

-------------


ในมุมมองของผู้ปฏิบัติงานด้านความมั่นคงปลอดภัยไซเบอร์ (Cybersecurity) ผมมองว่า **สมการของ Mosca ($X + Y > Z$) เป็น "เครื่องมือปลุกกระแส (Wake-up Call)" ที่ยอดเยี่ยมมาก** โดยเฉพาะการชี้ให้เห็นถึงภัยคุกคามแบบ _Harvest Now, Decrypt Later_ ที่ทำให้องค์กรตระหนักว่าภัยคุกคามนี้ไม่ใช่เรื่องของอนาคต แต่เป็นสิ่งที่กำลังเกิดขึ้นในปัจจุบัน

แต่ในฐานะของ **Devil's Advocate** ที่ต้องมองตามหลักความเป็นจริงและตรรกะของการทำงานในโลกธุรกิจและโครงสร้างพื้นฐานเครือข่าย ผมขอ "เบรก" ความตื่นตระหนกนี้ด้วยมุมมองเชิงวิพากษ์ดังนี้ครับ:

### 1. ค่า $Z$ (Q-Day) เป็นเพียงตัวเลขคาดเดาที่ลวงตา

การนำความเสี่ยงขององค์กรไปผูกกับค่า $Z$ (เวลาที่ Quantum Computer จะทำลายการเข้ารหัสได้สำเร็จ) ถือเป็นความเสี่ยงในตัวเอง เพราะไม่มีใครระบุกรอบเวลาที่แน่ชัดได้ นักวิจัยบางกลุ่มประเมินว่าอาจจะเกิดใน 5-10 ปี แต่บางกลุ่มก็มองว่าข้อจำกัดทางฟิสิกส์และ Error Correction อาจทำให้ใช้เวลาเกิน 20 ปี การทุ่มงบประมาณมหาศาลเพื่อไล่ตามค่า $Z$ ที่คลุมเครือ อาจทำให้สูญเสียทรัพยากรที่ควรนำไปอุดช่องโหว่พื้นฐาน (เช่น Phishing หรือ Ransomware) ที่สร้างความเสียหายอยู่ทุกวัน

### 2. ค่า $Y$ (Migration Time) มักถูกประเมินต่ำกว่าความเป็นจริงเสมอ

ในหน้างานจริง การอัปเกรดระบบเพื่อเปลี่ยนมาตรฐานการเข้ารหัส (Cryptography Transition) ไม่ใช่แค่การกดปุ่มอัปเดตซอฟต์แวร์ โครงสร้างพื้นฐานเครือข่าย ระบบ Routing เก่าๆ อุปกรณ์ IoT หรือแม้แต่แอปพลิเคชันที่เขียนขึ้นมาใช้ภายใน ล้วนมีข้อจำกัด หากใครเคยทำ Lab หรือต้องคอนฟิกระบบ Network ขนาดใหญ่จะทราบดีว่า การเปลี่ยนโปรโตคอลการเข้ารหัสท่ามกลางระบบที่ทำงานอยู่ (Live Environment) มีโอกาสที่ระบบจะล่มหรือเกิด Downtime สูงมาก ค่า $Y$ ขององค์กรขนาดใหญ่อาจกินเวลานานกว่าทศวรรษ

### 3. ค่า $X$ (Data Shelf Life) ข้อมูลไม่ได้มีมูลค่าตลอดไป

สมการนี้ทำให้หลายคนเหมารวมว่า "ต้องปกป้องข้อมูลทั้งหมด" แต่ในโลกความเป็นจริง ข้อมูลส่วนใหญ่มีช่วงอายุความสำคัญที่สั้นมาก (Perishable Data) รหัสผ่านสามารถถูกรีเซ็ตได้ ข้อมูลการทำธุรกรรมบางอย่างหมดความสำคัญภายในไม่กี่เดือน มีเพียงข้อมูลระดับความมั่นคงของชาติ สิทธิบัตร หรือข้อมูลสุขภาพเท่านั้นที่ค่า $X$ จะสูงถึง 15-30 ปี การทำ Data Classification เพื่อแยกแยะว่าข้อมูลไหนควรได้รับงบประมาณในการทำ Post-Quantum Cryptography (PQC) จึงสำคัญกว่าการใช้สมการนี้กับระบบทั้งบริษัท

> **ข้อสรุปเชิงปฏิบัติ (Pragmatic Approach)**
> 
> สมการของ Mosca มีประโยชน์ในการวางแผนวิสัยทัศน์ แต่ในการลงมือปฏิบัติจริง องค์กรไม่ควรแพนิกกับค่า $Z$ จนเกินเหตุ สิ่งที่ควรทำทันทีไม่ใช่การรื้อระบบทั้งหมด แต่คือการสร้าง **Cryptographic Agility (ความคล่องตัวของการเข้ารหัส)** หรือการออกแบบสถาปัตยกรรมเครือข่ายให้พร้อมรองรับการถอดเปลี่ยนอัลกอริทึมได้ง่าย (Modular) เมื่อถึงเวลาที่ PQC ได้รับการรับรองมาตรฐานอย่างสมบูรณ์

---
[บริบทเอกสาร | หมวด: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux | ไฟล์: 01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux/05 - Quantum & PQC/อัลกอริทึมของชอร์ (Shor’s Algorithm).md | Tags: - | โยงถึง: -]

**อัลกอริทึมของชอร์ (Shor’s Algorithm)** คืออัลกอริทึมควอนตัมที่คิดค้นโดย Peter Shor ในปี 1994 ใช้สำหรับ **แยกตัวประกอบจำนวนเต็มขนาดใหญ่** ได้อย่างมีประสิทธิภาพ

อัลกอริทึมควอนตัมที่สามารถทำลายระบบเข้ารหัสพื้นฐาน (RSA/ECC) ได้อย่างรวดเร็วด้วยการแยกตัวประกอบทางคณิตศาสตร์

### ความสำคัญ
- คอมพิวเตอร์คลาสสิกใช้เวลานานมากในการแยกตัวประกอบจำนวนที่มีหลักหลายร้อยหลัก (เช่น RSA-2048) → ความปลอดภัยของการเข้ารหัสแบบ RSA ขึ้นอยู่กับความยากนี้
- คอมพิวเตอร์ควอนตัมที่ใช้ Shor’s Algorithm สามารถทำได้ในเวลาพหุนาม (polynomial time) → ถ้ามีคอมพิวเตอร์ควอนตัมที่มีคิวบิตมากพอและทนทานต่อข้อผิดพลาดเพียงพอ จะทำลายระบบเข้ารหัส RSA, Diffie-Hellman, และ ECC ได้

### หลักการทำงานโดยย่อ
Shor’s Algorithm แปลงปัญหาการแยกตัวประกอบให้กลายเป็นปัญหาการหา **คาบ (period)** ของฟังก์ชัน

1. **เลือกจำนวนสุ่ม** \( a \) ที่เป็นจำนวนเฉพาะร่วมกับ \( N \) (ตัวเลขที่ต้องการแยกตัวประกอบ)
2. **สร้างฟังก์ชัน** \( f(x) = a^x \mod N \)
3. ใช้คอมพิวเตอร์ควอนตัมหา **คาบ \( r \)** ของฟังก์ชันนี้ (ค่าที่เล็กที่สุดที่ \( a^r \equiv 1 \pmod{N} \)) โดยอาศัย
   - Quantum Fourier Transform (QFT)
   - Phase estimation
4. เมื่อได้คาบ \( r \) แล้ว ใช้สูตรคลาสสิกคำนวณตัวประกอบของ \( N \) ได้จาก
   \[
   \gcd(a^{r/2} \pm 1, N)
   \]

### ทำไมถึงเร็วกว่าคอมพิวเตอร์ปกติ?
- ส่วนที่ยากที่สุดคือการหาคาบ ซึ่งคอมพิวเตอร์คลาสสิกทำได้ช้า
- คอมพิวเตอร์ควอนตัมใช้คุณสมบัติของ superposition และการรบกวนของคลื่นความน่าจะเป็น ทำให้หาคาบได้เร็วมาก

### สถานะปัจจุบัน (ปี 2026)
- ยังไม่มีคอมพิวเตอร์ควอนตัมที่ใหญ่และเสถียรพอที่จะแยกตัวประกอบ RSA-2048 ได้จริง
- แต่มีการสาธิตกับจำนวนเล็ก ๆ แล้วหลายครั้ง
- นี่คือเหตุผลหลักที่ทำให้เกิดการพัฒนาระบบ **Post-Quantum Cryptography (PQC)** และเกี่ยวข้องโดยตรงกับทฤษฎีบทของมอสก้าที่คุยกันก่อนหน้านี้
