# RAG Bundle: 10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science | ไฟล์: 10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science/01 - Cloud Security/ScoutSuite - Multi-Cloud Security Auditing.md | Tags: aws, azure, cloud-security, cspm, gcp, misconfiguration, scoutsuite | โยงถึง: master kill chain map - 13 เสาหลักของ kali linux (65 เครื่องมือ)]

# ☁️ เครื่องมือที่ 12: ScoutSuite (Multi-Cloud Security Auditing Tool)

> เชื่อมโยงกลับสู่แผนที่หลัก: Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)

เครื่องมือตรวจสอบการตั้งค่าที่ผิดพลาด (Cloud Misconfiguration) แบบหลายผู้ให้บริการ ทั้งบน **AWS**, **Microsoft Azure**, และ **Google Cloud Platform (GCP)**

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — ScoutSuite (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**ScoutSuite** ใช้ตอบคำถามสำคัญในยุคที่องค์กรย้ายเซิร์ฟเวอร์และฐานข้อมูลขึ้น Cloud ว่า:
> *"บัญชี AWS, Azure หรือ Google Cloud ขององค์กรมีการตั้งค่าสิทธิ์ (IAM) ที่หละหลวม มีถังเก็บข้อมูล (S3 Bucket / Storage Blob) ที่เผลอเปิดเป็นสาธารณะ หรือมี Security Group เปิดพอร์ตอันตรายทิ้งไว้โดยไม่รู้ตัวหรือไม่?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
ต่างจาก Nmap ที่ต้องยิงแพ็กเก็ตสแกนจากภายนอกเข้ามาหา IP ทีละตัว ScoutSuite ใช้วิธี **API-Driven Read-Only Auditing**:
- **Cloud Provider SDK Integration:** ใช้สิทธิ์อ่านอย่างเดียว (Read-only Credentials / IAM Role) เชื่อมต่อผ่าน API อย่างเป็นทางการของผู้ให้บริการคลาวด์ (เช่น `boto3` ของ AWS) เพื่อดึงข้อมูล Metadata และการตั้งค่าของทุกเซอร์วิสในทุก Region ออกมาเก็บไว้ในเครื่อง
- **Rule-Based Evaluation Engine:** นำไฟล์คอนฟิกที่ดึงมาเทียบกับชุดกฎมาตรฐานความปลอดภัย (เช่น **CIS Benchmarks** และ Cloud Best Practices) เพื่อแยกแยะความเสี่ยงเป็นระดับ **Danger (สีแดง)** และ **Warning (สีเหลือง)**
- **Offline HTML Report Generation:** ประมวลผลทั้งหมดแบบออฟไลน์แล้วสร้างรายงานเชิงโต้ตอบในรูปแบบไฟล์ HTML/JavaScript ทำให้ไล่คลิกดูความเชื่อมโยงระหว่าง IAM Policy, Network ACL และ Storage Permissions ได้ในหน้าต่างเบราว์เซอร์เดียว

### 3. ขั้นตอนการใช้งานและคำสั่งหลัก
1. **เตรียมสิทธิ์การเข้าถึงแบบ Read-Only (ตัวอย่างฝั่ง AWS CLI):**
   ```bash
   aws configure --profile audit-profile
   ```
   *(ใส่ Access Key ID และ Secret Access Key ที่มีสิทธิ์เพียง `SecurityAudit` หรือ `ReadOnlyAccess`)*
2. **สั่งสแกนและสร้างรายงานความเสี่ยงทั้งหมด:**
   ```bash
   scout aws --profile audit-profile --report-dir ./aws_audit_report
   ```
   *(สำหรับคลาวด์เจ้าอื่น ใช้ `scout azure --cli` หรือ `scout gcp --user-account`)*
3. **เปิดดูรายงานผลลัพธ์บนเบราว์เซอร์:**
   ```bash
   firefox ./aws_audit_report/scoutsuite-report/report.html
   ```
   *(จุดที่ต้องตรวจเป็นอันดับแรกคือ **IAM** สิทธิ์ `*` เกินจำเป็น, **S3 / Storage** ที่เปิด Public Read/Write, และ **EC2 / VPC Security Group** ที่เปิด `0.0.0.0/0` บนพอร์ต 22, 3389, 3306)*

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **ขอสิทธิ์ระดับ Admin ในการสแกน:** ScoutSuite ต้องการเพียงสิทธิ์ **Read-Only** (`SecurityAudit` บน AWS หรือ `Reader` บน Azure) การขอสิทธิ์ Administrator มาใช้สแกนเป็นการเพิ่มความเสี่ยงโดยไม่จำเป็น
- **เข้าใจผิดว่า ScoutSuite ใช้ยิงโจมตีจากภายนอกได้:** ScoutSuite เป็นเครื่องมือตรวจสอบจากมุมมองภายในบัญชี (**Authenticated Audit**) ไม่ใช่เครื่องมือสุ่มหา S3 Bucket สาธารณะโดยไม่มีบัญชี
- **API Rate Limiting บนบัญชีขนาดใหญ่:** หากองค์กรมี EC2 หรือ Lambda นับพันตัว การยิง API รัวๆ อาจติด Rate Limit ควรใช้ `--max-workers` ลดจำนวน Thread หรือระบุเฉพาะเซอร์วิสด้วย `--services s3 iam ec2`

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** ระบบบันทึกประวัติ API ของคลาวด์ (**AWS CloudTrail**, **Azure Activity Log**, **GCP Cloud Audit Logs**) จะบันทึกการเรียก API ตระกูล `Describe*`, `List*` และ `Get*` จำนวนมากต่อเนื่องกันจาก IP หรือ IAM User ที่รัน ScoutSuite
- **แนวทางรับมือ:** ใช้หลักการ **Least Privilege** กับทุกบัญชีและ Service Role, เปิดใช้งาน **Block Public Access** ระดับบัญชีสำหรับพื้นที่เก็บข้อมูล (S3 / Blob), และตั้งแจ้งเตือนผ่าน CloudTrail / GuardDuty เมื่อมีการเรียก API สำรวจสิทธิ์ (`iam:GetAccountAuthorizationDetails`) จาก IP ที่ไม่รู้จัก

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **Prowler — ตัวทดแทนสาย CLI ที่โดดเด่นเรื่องมาตรฐาน Compliance และ CI/CD**
   - โดดเด่นด้านการตรวจสอบตามข้อบังคับอย่างละเอียด (CIS, PCI-DSS, HIPAA, SOC2, ISO 27001) และส่งออกเป็น JSON/CSV เพื่อต่อเข้ากับระบบอัตโนมัติหรือ SIEM
2. **Pacu — ตัวต่อยอดเชิงรุกสำหรับจำลองการโจมตีและยกระดับสิทธิ์บน AWS**
   - เปรียบเสมือน "Metasploit ของ AWS" เมื่อ ScoutSuite ชี้ว่ามี IAM Policy ที่ตั้งค่าอ่อนแอ (เช่น `iam:PassRole` หรือ `iam:AttachUserPolicy`) ผู้ทดสอบจะนำสิทธิ์นั้นไปจำลองการยกระดับสิทธิ์จริงใน **Pacu**
3. **TruffleHog / Gitleaks — ตัวเปิดทางต้นน้ำสำหรับค้นหา Cloud API Keys ที่หลุดในซอร์สโค้ด**
   - กวาดหา `AKIA...` (AWS Access Key) หรือ Service Account JSON ที่นักพัฒนาเผลอ Commit ขึ้น GitHub หรือทิ้งไว้ใน Container Image
4. **Trivy — ตัวคู่ขนานสำหรับสแกนช่องโหว่ใน Container, Docker Image และ Infrastructure-as-Code**
   - ในขณะที่ ScoutSuite ตรวจฝั่ง Cloud Control Plane ตัว **Trivy** จะช่วยอุดช่องโหว่ชั้นแอปพลิเคชันและ IaC โดยสแกนหา CVEs ใน Docker Image และตรวจไฟล์ Terraform / Kubernetes YAML ตั้งแต่ก่อน Deploy

---
[บริบทเอกสาร | หมวด: 10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science | ไฟล์: 10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science/02 - Data Eng & Data Science/คู่มือสรุป Matplotlib, NumPy & Pandas สำหรับสร้างกราฟ Data Visualization.md | Tags: data-science, data-visualization, matplotlib, numpy, pandas, python | โยงถึง: -]

# 📊 คู่มือสรุป Matplotlib, NumPy & Pandas สำหรับงาน Data Visualization ใน Python

> **Matplotlib** คือชุดเครื่องมือมาตรฐานสำหรับสร้างกราฟเชิงวิทยาศาสตร์และวิเคราะห์ข้อมูลในภาษา Python ครอบคลุมตั้งแต่ **Line Chart**, **Bar Chart**, **Pie Chart**, **Scatter Plot**, **Subplot** ไปจนถึงการเชื่อมกับ **Pandas DataFrame**

---

## 1. การเริ่มต้นใช้งานและตรวจสอบเวอร์ชัน

```python
import matplotlib
import matplotlib.pyplot as plt
import numpy as np

print(matplotlib.__version__)  # เช่น 3.11.0
```

### กราฟเส้นพื้นฐาน (Basic Line Plot)
สามารถส่งข้อมูลเป็น Python `list` หรือ `numpy.ndarray` (ซึ่งประมวลผลเร็วกว่าในงานข้อมูลขนาดใหญ่):
```python
x = np.array([2023, 2024, 2025, 2026])  # ข้อมูลแกน X (เช่น ปี)
y = np.array([15, 25, 30, 20])          # ข้อมูลแกน Y

plt.plot(x, y)
plt.show()
```

---

## 2. การตกแต่งจุดข้อมูล (`marker`) และเส้นกราฟ (`linestyle`)

### สัญลักษณ์ `marker` ยอดนิยม
| รหัส `marker` | รูปทรง (Symbol) | คำอธิบาย |
| :---: | :---: | :--- |
| `"."` | จุดเล็ก | `point` |
| `"o"` | วงกลม | `circle` |
| `"v"` / `"^"` | สามเหลี่ยมชี้ลง / ชี้ขึ้น | `triangle_down` / `triangle_up` |
| `"s"` | สี่เหลี่ยมจัตุรัส | `square` |
| `"p"` / `"8"` | ห้าเหลี่ยม / แปดเหลี่ยม | `pentagon` / `octagon` |
| `"*"` | รูปดาว | `star` |

### การปรับแต่งสี ขนาด และรูปแบบเส้น (`dict` Unpacking `**`)
สามารถระบุสีเป็นชื่อสี (`"red"`, `"blue"`, `"skyblue"`) หรือรหัสสี **HEX** จาก Color Picker (เช่น `"#eb4034"`) และเก็บชุดสไตล์ไว้ใน `dict` เพื่อนำไปใช้ซ้ำกับหลายเส้นกราฟได้อย่างเป็นระเบียบ:

```python
x  = np.array([2023, 2024, 2025, 2026])
y1 = np.array([15, 25, 30, 20])
y2 = np.array([17, 23, 38, 5])
y3 = np.array([10, 15, 12, 3])

line_style1 = dict(
    marker=".",
    markersize=20,
    markerfacecolor="red",   # สีพื้นด้านในจุด Marker
    markeredgecolor="red",   # สีขอบจุด Marker
    linestyle="solid",       # เลือกได้: "solid", "dotted", "dashdot", "dashed", "None"
    linewidth=2,             # ความหนาของเส้น
    color="blue",            # สีของเส้นกราฟ
)

line_style2 = dict(marker=".", markersize=20, markerfacecolor="black", markeredgecolor="black", linestyle="solid", linewidth=2, color="red")
line_style3 = dict(marker=".", markersize=20, markerfacecolor="green", markeredgecolor="green", linestyle="solid", linewidth=2, color="black")

plt.title("Class size", fontsize=20, family="Arial", fontweight="bold", color="blue")
plt.plot(x, y1, **line_style1)
plt.plot(x, y2, **line_style2)
plt.plot(x, y3, **line_style3)
plt.xticks(x)   # บังคับแสดงพิกัดแกน X เฉพาะค่าใน x (ไม่โชว์ทศนิยม 2023.5)
plt.grid()      # เปิดเส้นตารางพื้นหลัง
plt.show()
```

---

## 3. กราฟแท่ง (Bar Chart), กราฟวงกลม (Pie Chart) และกราฟกระจาย (Scatter Plot)

### 3.1 Bar Chart (`plt.bar`)
```python
categories = np.array(["Grains", "Fruit", "Vegetables", "Protein", "Dairy", "Sweets"])
values = np.array([4, 3, 2, 5, 3, 1])

plt.bar(categories, values)
plt.show()
```

### 3.2 Pie Chart (`plt.pie`) พร้อมแสดงเปอร์เซ็นต์ แยกชิ้นส่วน และเงา
```python
colors = ["red", "yellow", "blue", "green", "skyblue", "pink"]

plt.pie(
    values,
    labels=categories,
    autopct="%1.2f%%",              # แสดงทศนิยม 2 ตำแหน่งพร้อมเครื่องหมาย %
    colors=colors,
    explode=[0, 0, 0.1, 0, 0, 0.2], # ดึงชิ้นส่วนที่ต้องการเน้นให้แยกออกมาจากวงกลม
    shadow=True,                    # เพิ่มเงาใต้กราฟ
    startangle=180,                 # หมุนมุมเริ่มต้นของกราฟวงกลม
)
plt.title("FOOD", fontsize=20, family="Arial", fontweight="bold", color="blue")
plt.show()
```

### 3.3 Scatter Plot (`plt.scatter`) สำหรับดูการกระจายและความสัมพันธ์
```python
x = np.array([0, 1, 1, 2, 3, 4, 5, 6, 7, 7, 8])
y = np.array([55, 60, 65, 62, 68, 70, 75, 78, 82, 85, 87])

plt.scatter(x, y, color="red", alpha=0.5, s=200)  # alpha = ความโปร่งแสง, s = ขนาดจุด
plt.show()
```

---

## 4. การแบ่งหลายกราฟในหน้าต่างเดียว (`plt.subplots`)

```python
x = np.array([1, 2, 3, 4, 5])
figure, axes = plt.subplots(2, 2)  # สร้างตารางกราฟ 2 แถว × 2 คอลัมน์ (รวม 4 ช่อง)

axes[0, 0].plot(x, x * 2, color="red")
axes[0, 0].set_title("First")

axes[0, 1].plot(x, x ** 2, color="blue")
axes[0, 1].set_title("Twice")

axes[1, 0].plot(x, x ** 3, color="green")
axes[1, 0].set_title("Third")

axes[1, 1].plot(x, x ** 4, color="purple")
axes[1, 1].set_title("Fourth")

plt.tight_layout()  # จัดระยะห่างอัตโนมัติไม่ให้ชื่อกราฟและแกนซ้อนทับกัน!
plt.show()
```

---

## 5. การใช้งานจริงร่วมกับ Pandas DataFrame (`pd.read_csv` + `plt.barh`)

เวลาพล็อตกราฟแท่งที่มีหมวดหมู่จำนวนมาก (เช่น 15+ หมวด) หากใช้ `plt.bar()` แนวตั้ง ตัวหนังสือแกน X จะซ้อนทับกันอ่านไม่ออก แก้ได้ด้วยการใช้ **กราฟแท่งแนวนอน (`plt.barh`)**:

```python
import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("Data.csv")

# นับความถี่แต่ละประเภทในคอลัมน์ Type1
type_count = df["Type1"].value_counts(ascending=True)

# พล็อตกราฟแท่งแนวนอนให้อ่านชื่อหมวดหมู่ได้ชัดเจนไม่ซ้อนทับกัน
plt.barh(type_count.index, type_count.values)

# (ทางเลือก) หากต้องการสลับลำดับแกน Y บนลงล่าง:
# plt.gca().invert_yaxis()

plt.tight_layout()
plt.show()
```

---
[บริบทเอกสาร | หมวด: 10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science | ไฟล์: 10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science/02 - Data Eng & Data Science/คู่มือสร้าง Interactive Dashboard ด้วย Google Looker Studio (Data Studio).md | Tags: bi, dashboard, data-science, data-studio, data-visualization, looker-studio | โยงถึง: -]

# 📈 คู่มือสร้างรายงานและ Interactive Dashboard ด้วย Google Looker Studio

> **Google Looker Studio** (ชื่อเดิม *Google Data Studio*) คือเครื่องมือสร้างรายงานและแดชบอร์ดเชิงโต้ตอบ (Interactive Data Visualization) จาก Google ที่ใช้งานได้ฟรีและเชื่อมต่อแหล่งข้อมูลได้หลากหลาย

---

## 1. จุดเด่นสำคัญ 5 ประการของ Looker Studio
1. **ใช้งานฟรี (Free):** เริ่มสร้างรายงานได้ทันทีด้วยบัญชี Google
2. **เชื่อมต่อข้อมูลได้หลากหลาย (Multi-Source Connectors):** รองรับ Google Sheets, BigQuery, CSV/Excel, Google Analytics, SQL Databases ฯลฯ
3. **ปรับแต่งแดชบอร์ดได้อิสระ:** รองรับทั้งเลย์เอาต์แบบอิสระ (Freeform) และเลย์เอาต์ที่ปรับตามหน้าจออุปกรณ์
4. **แชร์และทำงานร่วมกันได้ง่าย:** กำหนดสิทธิ์ดูอย่างเดียวหรือร่วมแก้ไขได้เหมือน Google Docs
5. **ข้อมูลอัปเดตอัตโนมัติ (Real-Time / Scheduled Refresh):** เมื่อข้อมูลต้นทางใน Google Sheets หรือ BigQuery เปลี่ยน กราฟบน Dashboard จะอัปเดตตามได้ทันที

---

## 2. แนวคิดสำคัญที่ต้องแยกให้ออก: มิติข้อมูล (Dimension) vs เมตริก (Metric)

| องค์ประกอบ | สัญลักษณ์ในระบบ | ความหมาย | ตัวอย่างจากชุดข้อมูลรายงาน |
| :--- | :---: | :--- | :--- |
| **มิติข้อมูล (Dimension)** | สีเขียว (`ABC` / ปฏิทิน) | หมวดหมู่หรือคุณลักษณะที่ใช้ **จำแนกกลุ่มข้อมูล** | `จังหวัด`, `ความเสี่ยง`, `เพศ`, `วันที่ลงประกาศ` |
| **เมตริก (Metric)** | สีฟ้า (`123` / `AUT` / `CT` / `CTD`) | ค่าตัวเลขที่นำมา **คำนวณหรือวัดปริมาณ** | `Record Count` (จำนวนแถวทั้งหมด), `อายุ` |

> [!warning] จุดที่มักพลาดเวลาดึงฟิลด์ข้อความมาทำกล่องตัวเลขสรุป (`CT` vs `CTD`)
> หากลากฟิลด์ `เพศ` มาใส่ช่อง **เมตริก** โดยตรง ค่าเริ่มต้นมักตั้งเป็น **`CTD` (จำนวนที่ไม่ซ้ำ / Count Distinct)** ซึ่งจะแสดงผลลัพธ์แค่ `2` (เพราะมีแค่คำว่า ชาย กับ หญิง)!  
> - ถ้าต้องการนับ **จำนวนรายการทั้งหมด** ให้เปลี่ยนการรวมข้อมูลเป็น **`CT` (จำนวน / Count)** หรือใช้ **`Record Count`** คู่กับตัวกรองแทน

---

## 3. ขั้นตอนลงมือสร้าง Dashboard ครบวงจร (Step-by-Step)

### ขั้นที่ 1: สร้างรายงานและเชื่อมต่อข้อมูล (Google Sheets)
1. เข้าเว็บ Looker Studio กดปุ่ม **`+ สร้าง`** ➔ **`รายงาน`**
2. เลือกตัวเชื่อมต่อ **`Google ชีต`** ➔ เลือกไฟล์สเปรดชีตและเวิร์กชีตที่ต้องการ
3. ติ๊กเลือก **`ใช้แถวแรกเป็นส่วนหัว`** (ตรวจให้แน่ใจว่าหัวคอลัมน์ในชีตไม่ซ้ำกันและไม่มีคอลัมน์หัวว่าง) แล้วกด **`เพิ่ม`**

### ขั้นที่ 2: สร้างกล่องตัวเลขสรุปยอด (Scorecard / ตารางสรุปสถิติ) และตัวกรองแยกกลุ่ม
1. กด **`เพิ่มแผนภูมิ`** ➔ **`ตารางสรุปสถิติ (Scorecard)`** เพื่อแสดงยอดรวมทั้งหมด (`Record Count`)
2. ปรับแต่งในแท็บ **`รูปแบบ`** (เปลี่ยนสีพื้นหลัง ปรับขนาดตัวอักษร หรือซ่อน/เปลี่ยนชื่อป้ายกำกับฟิลด์)
3. **วิธีสร้างกล่องนับแยกเฉพาะกลุ่ม (เช่น ยอดเพศชาย / ยอดเพศหญิง):**
   - คัดลอกกล่อง Scorecard ออกมาอีกใบ
   - เลื่อนลงไปด้านล่างของแท็บ **`การตั้งค่า`** ตรงหัวข้อ **`ตัวกรอง`** ➔ กด **`+ เพิ่มตัวกรอง`**
   - ตั้งเงื่อนไข: `รวม` ➔ ฟิลด์ `เพศ` ➔ `เท่ากับ (=)` ➔ พิมพ์ค่า `ชาย` แล้วกด **`บันทึก`** (ทำซ้ำอีกใบสำหรับ `หญิง`)

### ขั้นที่ 3: เพิ่มแผนภูมิวงกลม (Pie Chart) เพื่อดูสัดส่วนและกดกรองข้ามกราฟ (Cross-Filtering)
1. กด **`เพิ่มแผนภูมิ`** ➔ **`วงกลม`** โดยกำหนด **มิติข้อมูล** = `เพศ` และ **เมตริก** = `Record Count`
2. เปิดตัวเลือก **การกรองข้ามแผนภูมิ (Cross-filtering)** ทำให้เวลาผู้ชมคลิกที่เสี้ยวสีฟ้า (`หญิง`) บนกราฟวงกลม ตัวเลขใน Scorecard และตารางทั้งหมดบนหน้าจอจะกรองแสดงเฉพาะข้อมูลของผู้หญิงให้อัตโนมัติทันที!

### ขั้นที่ 4: สร้างตารางข้อมูลและตั้งค่าสีไฮไลต์อัตโนมัติ (Conditional Formatting)
1. กด **`เพิ่มแผนภูมิ`** ➔ **`ตาราง`** ลากมิติข้อมูลที่ต้องการ (เช่น `วันที่ลงประกาศ`, `จังหวัด`, `ความเสี่ยง`) และเมตริก `Record Count` (ตั้งค่า **`จัดเรียงตาม`**: `Record Count` แบบมากไปน้อย)
2. ไปที่แท็บ **`รูปแบบ`** ➔ หัวข้อ **`การจัดรูปแบบตามเงื่อนไข`** ➔ กด **`+ เพิ่มการจัดรูปแบบ`** ซึ่งเลือกใช้งานได้ 2 รูปแบบหลัก:
   - **แบบที่ 1 — สเกลสี (การไล่ระดับสี / Heatmap):** อิงตามค่า `Record Count` เพื่อไล่เฉดสี แดง ➔ ส้ม ➔ เหลือง ➔ เขียว ตามความรุนแรงหรือปริมาณจากมากไปน้อยโดยอัตโนมัติ
   - **แบบที่ 2 — กฎเงื่อนไขเฉพาะเจาะจง (Rule-based):** เช่น กำหนดกฎว่า *ถ้าฟิลด์ `อายุ` น้อยกว่าหรือเท่ากับ `15`* ให้ระบายสีพื้นหลัง **ทั้งแถวเป็นสีแดง** หรือ *ถ้า `จำนวน` มากกว่าหรือเท่ากับ `100`* ให้ระบายแถบสีเหลือง เพื่อดึงดูดสายตาผู้ตัดสินใจทันที
