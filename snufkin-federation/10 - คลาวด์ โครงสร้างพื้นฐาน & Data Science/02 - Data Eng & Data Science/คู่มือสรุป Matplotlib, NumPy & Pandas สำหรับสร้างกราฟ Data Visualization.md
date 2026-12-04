---
title: "คู่มือสรุป Matplotlib, NumPy & Pandas สำหรับงาน Data Visualization ใน Python"
type: Concept
category: "10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science"
tags:
  - python
  - matplotlib
  - pandas
  - numpy
  - data-visualization
  - data-science
updated: 2026-12-04
---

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
