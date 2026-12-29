# RAG Bundle: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/01 - SDLC & Programming/C/Untitled.md | Tags: - | โยงถึง: -]



---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/01 - SDLC & Programming/Python/Python with snake1 งู.md | Tags: python, snake | โยงถึง: -]

Turtle Snake

### Step 1: Import the required Python modules
เริ่มต้นด้วยการเรียกใช้เครื่องมือที่จำเป็น และตั้งค่าตัวแปรเริ่มต้น (รวมถึงตัวแปรคะแนนจาก Step 13)

```python
# Import modules
import turtle
import time
import random

# Game variables
delay = 0.1
score = 0
high_score = 0
```



### Step 2: Setup the Turtle screen
สร้างหน้าต่างเกมและตั้งค่าขนาดหน้าจอ
```python
# Turtle screen setup
wn = turtle.Screen()
wn.title("My Snake Game")
wn.bgcolor("black")
wn.setup(width=600, height=600)
wn.tracer(0) # ปิดการอัปเดตหน้าจออัตโนมัติ เพื่อให้ภาพเคลื่อนไหวสมูทขึ้น
```


### Step 3: Create the Snake turtle
สร้าง "หัวงู" (แก้ไขคำสั่ง speed และลบ Typo อักขระที่ซ่อนอยู่ออกทั้งหมด)
```python
# Snake head setup
head = turtle.Turtle()
head.speed(0) # ความเร็วในการวาด (0 คือเร็วสุด)
head.shape("square") # ใช้คำสั่ง shape แทน speed สำหรับรูปทรง
head.color("orange")
head.penup()
head.goto(0, 0)
head.direction = "stop"
```



### Step 4: Function to move the snake
สร้างฟังก์ชันอัปเดตพิกัดตามทิศทาง (แก้ไขคำสั่ง `seat` เป็น `sety` ให้ถูกต้องตามหลักไวยากรณ์)
```python
# Function to move the snake
def move():
    if head.direction == "up":
        y = head.ycor() # y coordinate of the turtle
        head.sety(y + 20)
        
    if head.direction == "down":
        y = head.ycor() # y coordinate of the turtle
        head.sety(y - 20)
        
    if head.direction == "right":
        x = head.xcor() # x coordinate of the turtle
        head.setx(x + 20)
        
    if head.direction == "left":
        x = head.xcor() # x coordinate of the turtle
        head.setx(x - 20)
```



### Step 5: Function to go up, down, right, left
สร้างฟังก์ชันกำหนดทิศทาง โดยต้องมีตรรกะป้องกันไม่ให้งูถอยหลังทับตัวเอง (แก้ไขฟังก์ชันที่ซ้ำกันให้มีครบทั้ง 4 ทิศ)
```python
# Function to go up, down, right, left
def go_up():
    if head.direction != "down":
        head.direction = "up"

def go_down():
    if head.direction != "up":
        head.direction = "down"

def go_right():
    if head.direction != "left":
        head.direction = "right"
            
def go_left():
    if head.direction != "right":
        head.direction = "left"
	
```



### Step 6: Bind the Up, Left, Down, Right keys
เชื่อมโยงปุ่มบนคีย์บอร์ดเข้ากับฟังก์ชัน
```python
# Bind the keys to the functions
wn.listen()
wn.onkeypress(go_up, "Up") # ใช้ onkeypress จะตอบสนองไวกว่า onkey
wn.onkeypress(go_left, "Left")
wn.onkeypress(go_down, "Down")
wn.onkeypress(go_right, "Right")

```


###  Step 7: Create the Snake Food Turtle

สร้างอาหารของงู

```python
# Snake food setup
food = turtle.Turtle()
food.speed(0)
food.shape("circle")
food.color("red")
food.penup()
food.goto(100, 100)
```

### Step  8: Create the Scoreboard (เตรียมการจาก Step 13)

_ตรรกะ: เราควรสร้างป้ายคะแนนเตรียมไว้ตั้งแต่แรก ก่อนที่จะเริ่มเข้าสู่ลูปเกมหลัก_
```python
# Scoreboard setup
pen = turtle.Turtle()
pen.speed(0)
pen.shape("square")
pen.color("white")
pen.penup()
pen.hideturtle() # ซ่อนตัวปากกา โชว์แค่ข้อความ
pen.goto(0, 260)
pen.write("Score: 0  High Score: 0", align="center", font=("Courier", 24, "normal"))
```


### Step 9: Add segments list

สร้าง List ว่างๆ เพื่อเตรียมเก็บ "ส่วนหาง" ของงูที่จะเพิ่มขึ้นมา (แก้ไขตัวสะกด `sefments` เป็น `segments`)
```python
# Add segments list
segments = []
```


### Step 10: Main Game Loop & Border Collision
เริ่มต้นลูปหลักของเกม และใส่ตรรกะเช็คการชนขอบจอ (ถ้าชน ให้รีเซ็ตกลับมาตรงกลาง)
```python
# Main game loop
while True:
    wn.update()
    
    # Check for collision with the border
    if head.xcor() > 290 or head.xcor() < -290 or head.ycor() > 290 or head.ycor() < -290:
        time.sleep(1)
        head.goto(0, 0)
        head.direction = "stop"
        
        # Hide the segments
        for segment in segments:
            segment.goto(1000, 1000)
            
        # Clear segment list
        segments.clear()
        
        # Reset score
        score = 0
        pen.clear()
        pen.write(f"Score: {score}  High Score: {high_score}", align="center", font=("Courier", 24, "normal"))
```

### Step 11: Detect Food Collision & Add Segment (เขียนต่อใน while True)
ตรรกะเมื่อหัวงูกินอาหาร ให้สุ่มตำแหน่งอาหารใหม่ สร้างหางเพิ่ม และอัปเดตคะแนน
```python
# Detect if there's a collision with food (ระยะ 20 เหมาะสมที่สุด)
    if head.distance(food) < 20:
        # Move the food to a random position
        x = random.randint(-290, 290)
        y = random.randint(-290, 290)
        food.goto(x, y)
        
        # Add a segment
        new_segment = turtle.Turtle()
        new_segment.speed(0)
        new_segment.shape("square")
        new_segment.color("gray")
        new_segment.penup()
        segments.append(new_segment)
        
        # Update score
        score += 10
        if score > high_score:
            high_score = score
        pen.clear()
        pen.write(f"Score: {score}  High Score: {high_score}", align="center", font=("Courier", 24, "normal"))
```


### Step 12: Move the Segments (เขียนต่อใน while True)
_ตรรกะสำคัญ: คุณต้องสอนให้ผู้เรียนรู้ว่า เราต้องขยับหางชิ้นสุดท้ายไปหาชิ้นก่อนหน้าไล่มาเรื่อยๆ จนถึงหัว "ห้ามขยับหัวก่อน" ไม่เช่นนั้นหางจะไม่เดินตาม_
```python
# Move the end segments first in reverse order
    for index in range(len(segments)-1, 0, -1):
        x = segments[index-1].xcor()
        y = segments[index-1].ycor()
        segments[index].goto(x, y)
        
    # Move segment 0 to where the head is
    if len(segments) > 0:
        x = head.xcor()
        y = head.ycor()
        segments[0].goto(x, y)
        
    # Move the head (เรียกฟังก์ชัน move หลังจากขยับหางเสร็จแล้ว)
    move()
```

### Step 13: Self-Collision Detection (เขียนต่อใน while True)
สุดท้าย เช็คว่าหัวงูชนกับหางของตัวเองหรือไม่ ถ้าชนก็จบเกมและรีเซ็ต
```python
# Check for head collision with the body segments
    for segment in segments:
        if segment.distance(head) < 20:
            time.sleep(1)
            head.goto(0, 0)
            head.direction = "stop"
            
            # Hide the segments & clear list
            for seg in segments:
                seg.goto(1000, 1000)
            segments.clear()
            
            # Reset score
            score = 0
            pen.clear()
            pen.write(f"Score: {score}  High Score: {high_score}", align="center", font=("Courier", 24, "normal"))

    # Delay of the game loop
    time.sleep(delay)

```

**ข้อแนะนำเพิ่มเติมสำหรับการสอน:** เวลาคุณนำไปสอนจริง ตรง **Step 10, 11, 12, และ 13** คุณควรย้ำกับผู้เรียนว่า _"โค้ดเหล่านี้ต้องอยู่ในระดับย่อหน้า (Indentation) เดียวกันภายใต้คำสั่ง `while True:`"_ เพราะนี่คือจุดที่มือใหม่เขียน Python มักจะพลาดเรื่องการเว้นวรรค (Space/Tab) มากที่สุดครับ



### Step 14: Total  code 

```python
import turtle
import time
import random

# ตั้งค่าดีเลย์และคะแนน (Step 13)
delay = 0.1
score = 0
high_score = 0

# Step 2: Setup the Turtle screen
wn = turtle.Screen()
wn.title("My Snake Game")
wn.bgcolor("black")
wn.setup(width=600, height=600)
wn.tracer(0) # ปิดการอัปเดตหน้าจออัตโนมัติ เพื่อให้ภาพสมูท

# Step 3: Create the Snake turtle (แก้ไข Typo และ Shape แล้ว)
head = turtle.Turtle()
head.speed(0) # 0 คือความเร็วสูงสุดในการวาด
head.shape("square")
head.color("orange")
head.penup()
head.goto(0, 0)
head.direction = "stop"

# Step 7: Create the Snake Food Turtle
food = turtle.Turtle()
food.speed(0)
food.shape("circle")
food.color("red")
food.penup()
food.goto(100, 100)

# Step 9: Add segments list (แก้ไข Typo แล้ว)
segments = []

# Step 13 (ส่วนที่ 1): Scoreboard
pen = turtle.Turtle()
pen.speed(0)
pen.shape("square")
pen.color("white")
pen.penup()
pen.hideturtle() # ซ่อนตัวปากกา โชว์แค่ตัวหนังสือ
pen.goto(0, 260)
pen.write("Score: 0  High Score: 0", align="center", font=("Courier", 24, "normal"))

# Step 4: Function to move the snake (แก้ไข seat เป็น sety แล้ว)
def move():
    if head.direction == "up":
        y = head.ycor()
        head.sety(y + 20)
    if head.direction == "down":
        y = head.ycor()
        head.sety(y - 20)
    if head.direction == "right":
        x = head.xcor()
        head.setx(x + 20)
    if head.direction == "left":
        x = head.xcor()
        head.setx(x - 20)

# Step 5: Function to go up, down, right, left (แก้ไขฟังก์ชันซ้ำแล้ว)
def go_up():
    if head.direction != "down":
        head.direction = "up"
def go_down():
    if head.direction != "up":
        head.direction = "down"
def go_right():
    if head.direction != "left":
        head.direction = "right"
def go_left():
    if head.direction != "right":
        head.direction = "left"

# Step 6: Bind the keys
wn.listen()
wn.onkeypress(go_up, "Up") # แนะนำให้ใช้ onkeypress แทน onkey เพื่อการตอบสนองที่ดีกว่า
wn.onkeypress(go_left, "Left")
wn.onkeypress(go_down, "Down")
wn.onkeypress(go_right, "Right")

# Step 8, 10, 11, 12, 13: Main game loop
while True:
    wn.update()

    # Step 11: Check for collision with border
    if head.xcor() > 290 or head.xcor() < -290 or head.ycor() > 290 or head.ycor() < -290:
        time.sleep(1)
        head.goto(0, 0)
        head.direction = "stop"
        
        # Step 12: Hide the segments & clear list
        for segment in segments:
            segment.goto(1000, 1000)
        segments.clear()
        
        # รีเซ็ตคะแนน
        score = 0
        pen.clear()
        pen.write(f"Score: {score}  High Score: {high_score}", align="center", font=("Courier", 24, "normal"))

    # Step 10: Detect if there's a collision with food (ปรับระยะชนเป็น 20 เพื่อความแม่นยำ)
    if head.distance(food) < 20:
        # Move the food to a random position
        x = random.randint(-290, 290)
        y = random.randint(-290, 290)
        food.goto(x, y)
        
        # Add a segment
        new_segment = turtle.Turtle()
        new_segment.speed(0)
        new_segment.shape("square")
        new_segment.color("gray")
        new_segment.penup()
        segments.append(new_segment)
        
        # เพิ่มคะแนน (Step 13)
        score += 10
        if score > high_score:
            high_score = score
        pen.clear()
        pen.write(f"Score: {score}  High Score: {high_score}", align="center", font=("Courier", 24, "normal"))

    # Move the end segments in reverse order (ต้องทำก่อนเลื่อนหัวงู)
    for index in range(len(segments)-1, 0, -1):
        x = segments[index-1].xcor()
        y = segments[index-1].ycor()
        segments[index].goto(x, y)
        
    # Move segment 0 to where the head is
    if len(segments) > 0:
        x = head.xcor()
        y = head.ycor()
        segments[0].goto(x, y)

    move()

    # Step 13 (ส่วนที่ 2): Check for head collision with body segments
    for segment in segments:
        if segment.distance(head) < 20:
            time.sleep(1)
            head.goto(0, 0)
            head.direction = "stop"
            
            # ซ่อนหางและล้างข้อมูล
            for seg in segments:
                seg.goto(1000, 1000)
            segments.clear()
            
            # รีเซ็ตคะแนน
            score = 0
            pen.clear()
            pen.write(f"Score: {score}  High Score: {high_score}", align="center", font=("Courier", 24, "normal"))

    time.sleep(delay)


```

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/01 - SDLC & Programming/Python/Python with turtle1 เต่า.md | Tags: python, turtle, การทำ, รับค่าตัวแปรชื่อcountSideมา, สร้างตัวแปร, หันซ้าย, เปลี่ยนค่าคงที่, เรียกให้ทำงาน, แทนการเลี้ยว, ไปข้างหน้า | โยงถึง: turtle]

ใช้วาดรูปทรงเรขาคณิต

วาดรูป 4 เหลี่ยม 

```python
import turtle as t

#การทำ loop วนซ้ำ 4 ครั้ง
for i in range(4):
#t = turtleเต่า 
#ไปข้างหน้า 100
#หันซ้าย 90 องศา 
	t.forward(100)
	t.left(90)
	
```



วาดรูป 5 เหลี่ยม
```python
import turtle as t
#สร้างตัวแปร 
countSide = 6
#เปลี่ยนค่าคงที่ เป็นชื่อ ตัวแปร
for i in range(countSide):
	t.forward(100)
	#แทนการเลี้ยว 90 ก็ใช้ 360องศา หารด้วยจำนวนด้านที่เราต้องการ
	t.left(360/countSide)
```



```python

import turtle as t

#รับค่าตัวแปรชื่อcountSideมา
def writePic(countSide):
	for i in range(countSide):
		t.forward(100)
		t.left(360/countSide)

countSide = 5

#เรียกให้ทำงาน
writePic(countSide)

```



ลองดู 
```python
from turtle import *

for steps in range(100):
    for c in ('blue', 'red', 'green'):
        color(c)
        forward(steps)
        right(30)
```



สามารถทดลองเพิ่มเติมได้ตามลิ้งค์ https://docs.python.org/3/library/turtle.html

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/01 - SDLC & Programming/Python/Python with หัวใจ 1.md | Tags: heart, python | โยงถึง: -]

```python


for row in range(6):
	for col in range(7):
		if (row==() and col%3!=0) or (row==1 and col%3==0) or (row-col==2) or (row+col==8):
			print('*',end=" ")
		else:
			print(end="  ")
	print()

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/01 - SDLC & Programming/Python/คู่มือการเรียนรู้-ตรรกะและการแก้ไขปัญหาด้วยการเขียนโปรแกรม.md | Tags: Bugs, Debugging, Programming | โยงถึง: -]

การเขียนโปรแกรมคอมพิวเตอร์ไม่ใช่เพียงการพิมพ์คำสั่ง แต่คือ **"การฝึกการคิดเชิงตรรกะและการแก้ไขปัญหาด้วยเหตุและผล"** คู่มือนี้รวบรวมแนวคิดพื้นฐาน วัฏจักรการพัฒนา และกระบวนการค้นหาและแก้ไขข้อผิดพลาด (Debugging) เพื่อเป็นรากฐานในการพัฒนาระบบที่มีประสิทธิภาพ

## 1. แนวคิดพื้นฐานในการเขียนโปรแกรม (Core Concepts)

ก่อนที่จะเริ่มเขียนโปรแกรม ผู้เรียนจำเป็นต้องเข้าใจองค์ประกอบพื้นฐานที่ทำงานร่วมกันอย่างเป็นระบบ:

- **คณิตศาสตร์ (Mathematics):** รากฐานของการคำนวณและตรรกะเงื่อนไขต่างๆ
    
- **การวนซ้ำ (Loop):** กระบวนการทำงานซ้ำๆ ตามเงื่อนไขที่กำหนด เพื่อลดความซ้ำซ้อนของโค้ด
    
- **แนวคิดวิธีการแก้ไขปัญหา (Algorithm):** ลำดับขั้นตอนวิธีคิดเพื่อแก้ปัญหาอย่างเป็นเหตุเป็นผล
    
- **การใช้ตัวแปร (Variables):** หน่วยความจำที่ใช้จัดเก็บและเปลี่ยนแปลงค่าข้อมูล
    
- **การตั้งชื่อกระบวนการ (Procedure):** การกำหนดชุดคำสั่งให้เป็นหมวดหมู่ เพื่อเรียกใช้งานได้ง่าย
    
- **การแบ่งส่วนและซ่อนรายละเอียด (Abstraction):** การยุบรวมรายละเอียดที่ซับซ้อนให้เหลือเพียงแนวคิดหลัก เพื่อให้โปรแกรมมีการแบ่งส่วนการทำงานที่ดีและอ่านเข้าใจง่าย
    
- **การสื่อสารกับผู้ใช้ (Ask & Say):** การแสดงผลและการรับค่าอินพุตจากผู้ใช้งาน
    

## 2. วัฏจักรการเขียนโปรแกรม (The Programming Cycle)

การพัฒนาโปรแกรมที่ซับซ้อนไม่สามารถทำเสร็จได้ในครั้งเดียว แต่เป็นกระบวนการวนลูป (Iterative Process) ที่ต้องสะท้อนความคิดและพัฒนาให้ดีขึ้นในแต่ละรอบ ประกอบด้วย 4 ขั้นตอน:

1. **การคิดและการสร้างแนวคิด (Conceptualization):** ออกแบบวิธีแก้ปัญหา (Algorithm) และคิดหาวิธีว่าโปรแกรมควรทำงานอย่างไรเพื่อผลลัพธ์ที่ต้องการ
    
2. **การถ่ายทอดความคิด (Implementation):** แปลงแนวคิดในหัวให้ออกมาเป็นภาษาคอมพิวเตอร์ (Coding) โดยใช้ไวยากรณ์ (Syntax) ที่ถูกต้อง
    
3. **การทดสอบ (Testing):** รันโปรแกรมเพื่อสังเกตผลลัพธ์ **(จุดนี้คือวินัยสำคัญ: ต้องทดสอบให้ครอบคลุมทุกกรณี (Edge cases) ไม่ใช่แค่กรณีที่คาดว่าจะถูก)**
    
4. **การปรับความคิดและการดีบัก (Reflection & Debugging):** หากผลลัพธ์ไม่ตรงตามคาดหวัง ต้องวิเคราะห์ว่าเกิดจากสาเหตุใด ปรับปรุงแนวคิด แล้ววนกลับไปเริ่มกระบวนการใหม่
    

> ⚠️ **ข้อสังเกตเชิงตรรกะบนโลกความจริง:** นักพัฒนาจำนวนมากมักตกหลุมพรางในขั้นตอนที่ 3 โดยทดสอบเพียง "กรณีที่ทำงานได้" (Happy Path) และละเลยกรณีที่ผิดปกติ การคิดว่าโปรแกรมเสร็จแล้วโดยไม่ผ่านการทดสอบอย่างเข้มงวด คือจุดเริ่มต้นของความล้มเหลวเมื่อนำไปใช้งานจริง

## 3. การดีบักและประเภทของข้อผิดพลาด (Debugging & Types of Bugs)

คำว่า **Bug** คือข้อผิดพลาดที่ซ่อนอยู่ในโปรแกรม ส่วน **Debug** คือกระบวนการค้นหาและแก้ไขข้อผิดพลาดนั้น บั๊กสามารถเกิดขึ้นได้ในทุกขั้นตอนของวัฏจักร ดังนี้:

|**ประเภทของบั๊ก**|**สาเหตุและลักษณะ**|**ตัวอย่างในโลกความเป็นจริง**|
|---|---|---|
|**1. บั๊กจากวิธีคิด (Conceptual Bug)**|แนวคิดหรือสมการที่ใช้แก้ปัญหายังไม่สมบูรณ์ ถือเป็นบั๊กที่มีประโยชน์เพราะทำให้เกิดการเรียนรู้และพัฒนาตรรกะ|การตั้งค่าให้ตัวละครสะท้อนขอบจอแค่ 180 องศา ซึ่งใช้ได้แค่แนวราบ-ดิ่ง แต่เมื่อชนมุมอื่นกลับผิดพลาด ต้องแก้สมการเป็น "2 เท่าของมุมตกกระทบ"|
|**2. บั๊กจากการเขียนโค้ด (Implementation Bug)**|ไวยากรณ์ผิดพลาด หรือปัญหาการสื่อสารระหว่างทีมที่พัฒนาระบบร่วมกัน รวมถึงช่องโหว่ด้านความปลอดภัย|**หายนะยาน Mars Climate Orbiter ของ NASA (1999):** ทีม JPL ใช้หน่วยเมตริก (นิวตัน) แต่ทีม Lockheed Martin ใช้หน่วยอังกฤษ (ปอนด์) ทำให้ค่าคำนวณผิดเพี้ยนจนสูญเสียดาวเทียมมูลค่ามหาศาล|
|**3. บั๊กจากการทดสอบ (Testing Bug)**|โปรแกรมมีข้อผิดพลาดแต่วิธีการทดสอบไม่ครอบคลุมพอที่จะเจอบั๊กนั้น (บั๊กซ้อนบั๊ก)|การเขียนโปรแกรมเครื่องคิดเลขแล้วทดสอบแค่ "2+2=4" แต่เมื่อทดสอบด้วยตัวเลขมหาศาล โปรแกรมกลับคืนค่าเป็น "0" (Overflow)|
|**4. บั๊กจากการตีความ (Interpretation Bug)**|มองเห็นปัญหา แต่ "วิเคราะห์สาเหตุผิดจุด" ทำให้แก้ปัญหาไม่ตรงจุดและเสียเวลาไปกับวัฏจักรที่สูญเปล่า|ตัวละครตรวจจับสีขอบจอไม่ได้ (เพราะเลือกเฉดสีในโค้ดผิด) แต่นักพัฒนาดันตีความว่า "ตัวละครเดินเร็วเกินไป" จึงไปลดความเร็ว ซึ่งไม่ช่วยแก้ปัญหา|

## 4. มุมมองการพัฒนาซอฟต์แวร์ในโลกความจริง (Real-World Reality Check)

เมื่อมองในสเกลการทำงานจริง โปรแกรมที่สมบูรณ์แบบ 100% ตั้งแต่แรกนั้นไม่มีอยู่จริง (ตัวอย่างเช่น ระบบปฏิบัติการ Windows หรือ iOS ที่ต้องมี Patch Update ตลอดเวลา) การเขียนโปรแกรมจึงเป็นงานที่ต้องอยู่กับความเป็นจริงของความไม่สมบูรณ์

- **ลอจิกต้องมาก่อนโค้ด:** หากรากฐานแนวคิด (Algorithm) ผิด การเขียนโค้ดได้เร็วและคล่องแคล่วก็เป็นเพียงการ "สร้างสิ่งที่ผิดพลาดได้อย่างรวดเร็ว" เท่านั้น
    
- **ระบบการทำงานแบบมืออาชีพ:** แนวคิดของวัฏจักร 4 ขั้นตอนนี้ ถูกนำไปต่อยอดเป็นระเบียบวิธีวิศวกรรมซอฟต์แวร์ระดับโลก เช่น **Agile**, **Scrum** หรือ **Extreme Programming (XP)** ที่เน้นการทำซ้ำ (Iteration) ประเมินผล และปรับตัวอย่างรวดเร็ว
    
- **แก่นแท้ของการเรียนรู้:** แม้ไม่ได้นำไปประกอบอาชีพโปรแกรมเมอร์ แต่กระบวนการ Debugging คือการสร้าง **กระบวนการคิดเชิงวิพากษ์ (Critical Thinking)** และการตั้งคำถามต่อข้อผิดพลาดของตนเองอย่างเป็นเหตุเป็นผล ซึ่งสามารถนำไปประยุกต์ใช้ในการแก้ไขปัญหาทุกมิติในชีวิตประจำวัน

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/02 - CI-CD Pipeline/คู่มือสร้าง AI Cognitive Pentest & Closed-Loop Auto-Remediation บน GitLab CI-CD (Ephemeral K8s, SARIF & Auto-MR).md | Tags: ai-pentest, artex, auto-remediation, devsecops, ephemeral-environment, gitlab-ci, kubernetes, merge-request, sarif, separation-of-duties | โยงถึง: รับมือภัย artex multi-agent ai - ดักจับ machine-speed ด้วย wazuh stateful rules & elastic eql]

# 🤖 คู่มือสร้าง `AI Cognitive Pentest` & `Closed-Loop Auto-Remediation` บน GitLab CI/CD (`Ephemeral K8s`, `SARIF` & `Auto-MR`)

> **แนวคิด Closed-Loop DevSecOps:** ยกระดับการทดสอบความปลอดภัยใน CI/CD จากการสแกนหาช่องโหว่เดี่ยวๆ ไปสู่การสร้าง **สภาพแวดล้อมจำลองชั่วคราว (`Ephemeral Kubernetes Sandbox`)** เพื่อให้ **AI Cognitive Pentest Framework** (เช่น แนวทางระดับ ARTEX) จำลองการเชื่อมโยงช่องโหว่เล็กน้อยสู่ RCE (`Attack Chaining`), แปลงผลลัพธ์ขึ้น **GitLab Security Dashboard (`SARIF v2.1.0`)**, สั่งให้ **AI Copilot เขียนแพตช์ซ่อมโค้ดอัตโนมัติ**, และเปิด **Merge Request (`Auto-MR`)** พร้อมแยกบทบาท `Assignee` และ `Reviewer` ตามหลัก **Separation of Duties**

---

## 1. โครงสร้างหลัก `.gitlab-ci.yml` สำหรับ Ephemeral Sandbox + AI Cognitive Pentest + Hard Quality Gate

ทุกครั้งที่มีการ Commit ระบบจะสร้าง Namespace ชั่วคราว `sandbox-${CI_COMMIT_SHORT_SHA}` บน Kubernetes เพื่อเป็นสนามทดสอบโจมตี บล็อก Pipeline ทันทีหากพบช่องโหว่ระดับ `High / Critical` (`allow_failure: false`) และทำลาย Sandbox ทิ้งเสมอ (`when: always`) เพื่อไม่ให้เซิร์ฟเวอร์เปราะบางตกค้างในคลัสเตอร์:

```yaml
stages:
  - build
  - deploy_ephemeral
  - ai_pentest
  - auto_remediate
  - cleanup

variables:
  TARGET_ENV_URL: "http://sandbox-app-${CI_COMMIT_SHORT_SHA}.internal"
  AI_API_ENDPOINT: "https://api.aiframework.local/v1/scans"

# 1. สร้างสภาพแวดล้อมชั่วคราว (Ephemeral Kubernetes Namespace)
deploy_sandbox:
  stage: deploy_ephemeral
  image: dtzar/helm-kubectl:latest
  script:
    - echo "Provisioning Ephemeral Sandbox Namespace..."
    - kubectl create namespace sandbox-${CI_COMMIT_SHORT_SHA}
    - helm upgrade --install web-app ./chart --namespace sandbox-${CI_COMMIT_SHORT_SHA}
  environment:
    name: review/${CI_COMMIT_SHORT_SHA}
    url: $TARGET_ENV_URL

# 2. เรียกใช้งาน AI Cognitive Penetration Testing + แปลงผลเป็น SARIF + Quality Gate
run_cognitive_pentest:
  stage: ai_pentest
  image: python:3.9-alpine
  before_script:
    - apk add --no-cache curl jq
    - chmod +x scripts/wait_for_ai_scan.sh
  script:
    - echo "Triggering AI Framework for Cognitive Attack Chaining..."
    - |
      SCAN_RESPONSE=$(curl -s -X POST "$AI_API_ENDPOINT" \
        -H "Authorization: Bearer $AI_SCANNER_TOKEN" \
        -H "Content-Type: application/json" \
        -d '{
          "target_url": "'"$TARGET_ENV_URL"'",
          "openapi_spec_url": "'"$TARGET_ENV_URL"'/api-docs",
          "depth_level": "deep",
          "attack_chaining": true,
          "ai_instructions": "Complexity is fragile. Focus on extreme logic flaws and attempt to chain minor vulnerabilities into critical RCE.",
          "credentials": {
            "username": "'"$TEST_USER"'",
            "password": "'"$TEST_PASSWORD"'"
          }
        }')
    - SCAN_ID=$(echo "$SCAN_RESPONSE" | jq -r '.scan_id')
    - echo "Scan initiated with ID: $SCAN_ID"

    # รอผลสแกนด้วยสคริปต์ Polling ที่มีระบบ Timeout และทนทานต่อ Network Glitch
    - ./scripts/wait_for_ai_scan.sh "$SCAN_ID"

    # ดึงรายงานดิบมาบันทึกและแปลงเป็นมาตรฐาน SARIF v2.1.0
    - curl -s "$AI_API_ENDPOINT/$SCAN_ID/report" -H "Authorization: Bearer $AI_SCANNER_TOKEN" > ai_results.json
    - python3 scripts/convert_to_sarif.py

    # Hard Quality Gate: บล็อก Pipeline ทันทีหากพบช่องโหว่ระดับ High หรือ Critical
    - VULN_COUNT=$(jq '[.vulnerabilities[]? | select(.severity == "Critical" or .severity == "High")] | length' ai_results.json)
    - |
      if [ "$VULN_COUNT" -gt 0 ]; then
        echo "Pipeline Blocked: AI discovered $VULN_COUNT High/Critical vulnerabilities!"
        exit 1
      else
        echo "AI Scan passed successfully. No critical vulnerabilities found."
      fi
  allow_failure: false
  artifacts:
    when: always
    reports:
      sast: gl-sast-report.sarif
    paths:
      - gl-sast-report.sarif
    expire_in: 1 week

# 3. สั่ง AI Copilot ซ่อมโค้ดและเปิด Merge Request อัตโนมัติเมื่อด่านสแกนตรวจพบช่องโหว่
auto_remediation_job:
  stage: auto_remediate
  image: alpine/git:latest
  when: on_failure
  before_script:
    - apk add --no-cache curl jq python3 py3-requests
    - chmod +x scripts/create_auto_mr.sh
  script:
    - python3 scripts/process_sarif_and_remediate.py
    - ./scripts/create_auto_mr.sh

# 4. ทำลายสภาพแวดล้อมจำลองทิ้งเสมอ ไม่ว่าจะสแกนผ่านหรือไม่ก็ตาม
cleanup_sandbox:
  stage: cleanup
  image: dtzar/helm-kubectl:latest
  script:
    - echo "Destroying Sandbox Namespace to free resources and remove vulnerable targets..."
    - kubectl delete namespace sandbox-${CI_COMMIT_SHORT_SHA}
  when: always
```

---

## 2. สคริปต์ POSIX Shell สำหรับ Polling สถานะอย่างเสถียร (`scripts/wait_for_ai_scan.sh`)

เขียนด้วย `/bin/sh` มาตรฐานเพื่อให้รันได้บนคอนเทนเนอร์ขนาดเล็กทุกชนิด (เช่น `Alpine Linux`) พร้อมแยก `HTTP Status Code` ออกจาก `JSON Body` ป้องกันสคริปต์พังเมื่อ API คืนหน้า HTML `502 / 503 / 504` ชั่วคราว และมี **Timeout** ป้องกัน Pipeline ค้างตลอดกาล:

```sh
#!/bin/sh
# ------------------------------------------------------------------
# Script: wait_for_ai_scan.sh
# Description: Polling script เช็กสถานะ AI Pentest แบบมี Timeout และดักจับ HTTP Error
# ------------------------------------------------------------------

SCAN_ID=$1
if [ -z "$SCAN_ID" ]; then
  echo "Error: กรุณาระบุ SCAN_ID เป็น Argument แรก (เช่น ./wait_for_ai_scan.sh 8848)"
  exit 1
fi

if [ -z "$AI_API_ENDPOINT" ] || [ -z "$AI_SCANNER_TOKEN" ]; then
  echo "Error: ขาดตัวแปร AI_API_ENDPOINT หรือ AI_SCANNER_TOKEN ใน CI/CD Variables"
  exit 1
fi

MAX_RETRIES=60      # จำนวนครั้งสูงสุดที่จะลองเช็ก (60 ครั้ง x 30 วินาที = 30 นาที)
SLEEP_INTERVAL=30   # ระยะเวลาหน่วงในแต่ละรอบ (วินาที)
RETRY_COUNT=0

echo "เริ่มการ Polling ติดตามสถานะ AI Scan (ID: $SCAN_ID)..."
echo "กำหนด Timeout ไว้ที่ $((MAX_RETRIES * SLEEP_INTERVAL / 60)) นาที"

while [ "$RETRY_COUNT" -lt "$MAX_RETRIES" ]; do
  RESPONSE=$(curl -s -w "\n%{http_code}" -X GET "$AI_API_ENDPOINT/$SCAN_ID/status" \
    -H "Authorization: Bearer $AI_SCANNER_TOKEN" \
    -H "Accept: application/json")

  # แยก HTTP_CODE บรรทัดสุดท้าย และ BODY ออกจากกัน (รองรับ POSIX sh)
  HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
  BODY=$(echo "$RESPONSE" | sed '$d')

  if [ "$HTTP_CODE" -ne 200 ]; then
    echo "[WARN] พบปัญหาการเชื่อมต่อ API ชั่วคราว (HTTP $HTTP_CODE) ระบบจะลองใหม่ในรอบถัดไป..."
  else
    STATUS=$(echo "$BODY" | jq -r '.status')

    case "$STATUS" in
      "COMPLETED")
        echo "[OK] สแกนเสร็จสมบูรณ์! (ใช้เวลาไปประมาณ $((RETRY_COUNT * SLEEP_INTERVAL / 60)) นาที)"
        exit 0
        ;;
      "FAILED")
        echo "[ERROR] เกิดข้อผิดพลาดจากฝั่ง AI Framework การสแกนล้มเหลว!"
        exit 1
        ;;
      "IN_PROGRESS" | "PENDING")
        echo "[$( (RETRY_COUNT + 1) )/$MAX_RETRIES] AI กำลังโจมตีและวิเคราะห์ระบบ... สถานะ: $STATUS"
        ;;
      *)
        echo "[WARN] ได้รับสถานะที่ไม่รู้จักจาก API: $STATUS"
        ;;
    esac
  fi

  sleep "$SLEEP_INTERVAL"
  RETRY_COUNT=$((RETRY_COUNT + 1))
done

echo "[TIMEOUT] สิ้นสุดการรอ! AI ใช้เวลาทำงานนานเกินขีดจำกัด $((MAX_RETRIES * SLEEP_INTERVAL / 60)) นาที"
exit 1
```

---

## 3. สคริปต์แปลงรายงาน AI เป็นมาตรฐาน `SARIF v2.1.0` ขึ้น GitLab Security Dashboard (`scripts/convert_to_sarif.py`)

การส่งไฟล์ SARIF ผ่าน `artifacts:reports:sast` ช่วยให้ GitLab แสดงกราฟสถิติ ชี้พิกัดไฟล์/Endpoint และฝัง `Proof of Concept (PoC)` ให้นักพัฒนาเปิด Issue แก้ไขได้ทันทีบนหน้า UI:

```python
import json

def convert():
    with open('ai_results.json', 'r', encoding='utf-8') as f:
        ai_data = json.load(f)

    sarif_output = {
        "version": "2.1.0",
        "$schema": "https://docs.oasis-open.org/sarif/sarif/v2.1.0/os/schemas/sarif-schema-2.1.0.json",
        "runs": [
            {
                "tool": {
                    "driver": {
                        "name": "AI Cognitive Pentest Framework",
                        "informationUri": "https://security.local/ai-docs",
                        "version": "1.0.0"
                    }
                },
                "results": []
            }
        ]
    }

    for vuln in ai_data.get('vulnerabilities', []):
        # GitLab SARIF Severity Mapping: error = High/Critical, warning = Medium/Low
        level = "error" if vuln.get('severity') in ["Critical", "High"] else "warning"

        result = {
            "ruleId": vuln.get('vuln_type', 'AI-FINDING-001'),
            "message": {
                "text": (
                    f"🚨 {vuln.get('title')}\n\n"
                    f"รายละเอียด: {vuln.get('description')}\n"
                    f"PoC: {vuln.get('proof_of_concept', 'N/A')}"
                )
            },
            "level": level,
            "locations": [
                {
                    "physicalLocation": {
                        "artifactLocation": {
                            "uri": vuln.get('endpoint', 'Unknown_Endpoint')
                        }
                    }
                }
            ]
        }
        sarif_output["runs"][0]["results"].append(result)

    with open('gl-sast-report.sarif', 'w', encoding='utf-8') as f:
        json.dump(sarif_output, f, indent=2, ensure_ascii=False)

    print("สร้างไฟล์ gl-sast-report.sarif สำเร็จแล้ว!")

if __name__ == "__main__":
    convert()
```

---

## 4. ระบบซ่อมโค้ดอัตโนมัติ `Auto-Remediation` ด้วย AI Copilot (`scripts/process_sarif_and_remediate.py`)

ทำงานครบ 4 ขั้นตอนของ **Closed-Loop Security** (`Context Ingestion` ➔ `Secure Code Generation` ด้วย `temperature: 0.1` ลดอาการหลอน ➔ `Automated Git Operations` ➔ `Human-in-the-Loop Review`):

```python
import json
import os
import requests

LLM_API_URL = os.getenv("LLM_API_URL", "https://api.copilot.local/v1/chat/completions")
LLM_API_KEY = os.getenv("LLM_API_KEY", "your-secret-token")

def generate_secure_patch(file_path, issue_desc):
    """อ่านไฟล์ซอร์สโค้ดที่มีช่องโหว่และส่งบริบทให้ AI Copilot สังเคราะห์โค้ดที่ปลอดภัยกว่าเดิม"""
    try:
        with open(file_path, 'r', encoding='utf-8') as source_file:
            vulnerable_code = source_file.read()
    except FileNotFoundError:
        return f"Error: หาไฟล์ {file_path} ไม่พบในระบบ"

    prompt = f"""You are an expert DevSecOps and Application Security Engineer.
A vulnerability was found in the following file.

Issue Description: {issue_desc}
File Path: {file_path}

Vulnerable Source Code:
```
{vulnerable_code}
```

Task: Rewrite the code to remediate this vulnerability.
Output ONLY the fixed source code without any markdown formatting or explanations.
"""

    headers = {
        "Authorization": f"Bearer {LLM_API_KEY}",
        "Content-Type": "application/json"
    }
    payload = {
        "model": "secure-coding-model-v1",
        "messages": [
            {"role": "system", "content": "You output only clean, secure code."},
            {"role": "user", "content": prompt}
        ],
        "temperature": 0.1  # ใช้ค่าต่ำเพื่อลดอาการหลอน (Hallucination) ให้เน้นตรรกะที่แม่นยำที่สุด
    }

    print(f"กำลังส่งโค้ดไฟล์ {file_path} ให้ AI Copilot วิเคราะห์...")
    response = requests.post(LLM_API_URL, headers=headers, json=payload, timeout=60)

    if response.status_code == 200:
        return response.json().get("choices", [{}])[0].get("message", {}).get("content", "")
    else:
        return f"Error: API HTTP {response.status_code} - {response.text}"

def process_sarif_and_remediate():
    sarif_file = 'gl-sast-report.sarif'
    if not os.path.exists(sarif_file):
        print(f"ไม่พบไฟล์ {sarif_file}")
        return

    with open(sarif_file, 'r', encoding='utf-8') as f:
        sarif_data = json.load(f)

    for run in sarif_data.get('runs', []):
        for result in run.get('results', []):
            # ซ่อมแซมเฉพาะช่องโหว่ระดับร้ายแรง (error = High / Critical)
            if result.get('level') == "error":
                rule_id = result.get('ruleId')
                message = result.get('message', {}).get('text')
                locations = result.get('locations', [])

                if locations:
                    file_uri = locations[0].get('physicalLocation', {}).get('artifactLocation', {}).get('uri')
                    print(f"[ALERT] พบช่องโหว่ร้ายแรง: {rule_id} ในไฟล์ {file_uri}")

                    fixed_code = generate_secure_patch(file_uri, message)
                    if fixed_code and not fixed_code.startswith("Error"):
                        with open(file_uri, 'w', encoding='utf-8') as f:
                            f.write(fixed_code)
                        print(f"[OK] AI ซ่อมแซมไฟล์ {file_uri} สำเร็จ เตรียมรอสร้าง Merge Request\n")
                    else:
                        print(fixed_code)

if __name__ == "__main__":
    print("เริ่มกระบวนการ Automated Code Remediation...")
    process_sarif_and_remediate()
```

---

## 5. สคริปต์เปิด `GitLab Merge Request` อัตโนมัติพร้อมแยก `Assignee` & `Reviewer` (`scripts/create_auto_mr.sh`)

> **ข้อกำหนดสำคัญของ GitLab API:**
> 1. ต้องสร้าง **Project Access Token** หรือ **Group Access Token** ที่มีสิทธิ์ `api` และ `write_repository` เก็บใน CI/CD Variable ชื่อ `GITLAB_API_TOKEN` (ไม่ใช้ `CI_JOB_TOKEN` ธรรมดาซึ่งถูกจำกัดสิทธิ์สร้าง MR)
> 2. พารามิเตอร์ `assignee_ids` และ `reviewer_ids` ของ GitLab API รับค่าเป็น **Array ของตัวเลข `User ID`** (ไม่ใช่ข้อความ Username) สคริปต์นี้จึงทำ **Dynamic User ID Lookup** ผ่าน `/api/v4/users?username=...` พร้อมระบบ Fail-safe ป้องกัน JSON พังหากไม่พบชื่อผู้ใช้

```sh
#!/bin/sh
# ------------------------------------------------------------------
# Script: create_auto_mr.sh
# Description: สร้าง Branch, Commit แพตช์ของ AI และเปิด GitLab MR พร้อมกำหนด Assignee & Reviewer
# ------------------------------------------------------------------

if [ -z "$GITLAB_API_TOKEN" ]; then
  echo "Error: ไม่พบตัวแปร GITLAB_API_TOKEN (ต้องใช้ Project/Group Access Token สิทธิ์ api และ write_repository)"
  exit 1
fi

# 1. ตรวจสอบว่า AI ได้แก้ไขไฟล์จริงหรือไม่
if git diff --quiet; then
  echo "ไม่พบไฟล์ที่ถูกแก้ไขโดย AI ข้ามการสร้าง Merge Request"
  exit 0
fi

TARGET_BRANCH=${CI_DEFAULT_BRANCH:-main}
BRANCH_NAME="hotfix/ai-sec-patch-$(date +%s)"
MR_TITLE="Auto-Remediation: AI Security Patch Applied"
MR_DESC="Merge Request นี้ถูกสร้างอัตโนมัติโดยระบบ AI Copilot เพื่อแก้ไขช่องโหว่ระดับ High/Critical ที่พบใน CI/CD Pipeline โปรดทำ Code Review ก่อนกด Merge"

# 2. ตั้งค่า Git Bot, แตก Branch ใหม่ และ Push ผ่าน OAuth2 Token
git config --global user.email "ai-security-bot@your-domain.com"
git config --global user.name "AI Security Bot"
git checkout -b "$BRANCH_NAME"
git add .
git commit -m "$MR_TITLE"

echo "กำลัง Push โค้ดขึ้นไปยัง Branch: $BRANCH_NAME..."
git push "https://oauth2:${GITLAB_API_TOKEN}@${CI_SERVER_HOST}/${CI_PROJECT_PATH}.git" "$BRANCH_NAME"

# 3. Dynamic User ID Lookup สำหรับแยกบทบาท Assignee (Lead Dev) และ Reviewer (Security Engineer)
ASSIGNEE_USERNAME=${MR_ASSIGNEE:-"lead_dev_username"}
REVIEWER_USERNAME=${MR_REVIEWER:-"sec_engineer_username"}

echo "ค้นหา GitLab User ID สำหรับ Assignee ($ASSIGNEE_USERNAME) และ Reviewer ($REVIEWER_USERNAME)..."
ASSIGNEE_ID=$(curl -s --header "PRIVATE-TOKEN: ${GITLAB_API_TOKEN}" "${CI_SERVER_URL}/api/v4/users?username=${ASSIGNEE_USERNAME}" | jq -r '.[0].id')
REVIEWER_ID=$(curl -s --header "PRIVATE-TOKEN: ${GITLAB_API_TOKEN}" "${CI_SERVER_URL}/api/v4/users?username=${REVIEWER_USERNAME}" | jq -r '.[0].id')

EXTRA_PAYLOAD=""
if [ "$ASSIGNEE_ID" != "null" ] && [ -n "$ASSIGNEE_ID" ]; then
  echo "พบ Assignee ID: $ASSIGNEE_ID"
  EXTRA_PAYLOAD="${EXTRA_PAYLOAD} \"assignee_ids\": [$ASSIGNEE_ID],"
else
  echo "[WARN] ไม่พบ Assignee ID ระบบจะข้ามการระบุ Assignee"
fi

if [ "$REVIEWER_ID" != "null" ] && [ -n "$REVIEWER_ID" ]; then
  echo "พบ Reviewer ID: $REVIEWER_ID"
  EXTRA_PAYLOAD="${EXTRA_PAYLOAD} \"reviewer_ids\": [$REVIEWER_ID],"
else
  echo "[WARN] ไม่พบ Reviewer ID ระบบจะข้ามการระบุ Reviewer"
fi

# 4. ยิง GitLab REST API สร้าง Merge Request
echo "กำลังสร้าง Merge Request ไปยัง $TARGET_BRANCH..."
RESPONSE_CODE=$(curl -s -o response.json -w "%{http_code}" --request POST \
  --header "PRIVATE-TOKEN: ${GITLAB_API_TOKEN}" \
  --header "Content-Type: application/json" \
  --data '{
    "source_branch": "'"$BRANCH_NAME"'",
    "target_branch": "'"$TARGET_BRANCH"'",
    "title": "'"$MR_TITLE"'",
    "description": "'"$MR_DESC"'",
    '"$EXTRA_PAYLOAD"'
    "remove_source_branch": true
  }' \
  "${CI_SERVER_URL}/api/v4/projects/${CI_PROJECT_ID}/merge_requests")

if [ "$RESPONSE_CODE" -eq 201 ]; then
  MR_URL=$(jq -r '.web_url' response.json)
  echo "สร้าง Merge Request พร้อมกำหนด Assignee และ Reviewer สำเร็จ!"
  echo "ตรวจสอบและ Review โค้ดได้ที่: $MR_URL"
else
  echo "เกิดข้อผิดพลาดในการสร้าง MR (HTTP Status: $RESPONSE_CODE)"
  cat response.json
  exit 1
fi
```

> 🔗 **บทความที่เกี่ยวข้องกับระบบ ARTEX Multi-Agent AI ในคลังความรู้:**
> - รับมือภัย ARTEX Multi-Agent AI - ดักจับ Machine-Speed ด้วย Wazuh Stateful Rules & Elastic EQL

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/02 - CI-CD Pipeline/คู่มือสร้าง Automated API Security & SAST Pipeline บน GitHub Actions ร่วมกับ Slack Routing & PagerDuty Auto-Resolve.md | Tags: api-security, ci-cd-security, devsecops, github-actions, pagerduty, semgrep, slack, spectral, trivy | โยงถึง: -]

# 🚀 คู่มือสร้าง Automated API Security & SAST Pipeline บน `GitHub Actions` ร่วมกับ `Slack Routing` & `PagerDuty Auto-Resolve`

สถาปัตยกรรม **Shift-Left Security** ครบวงจรสำหรับระบบที่มีมาตรฐานความมั่นคงปลอดภัยสูง (เช่น ภาคการเงินและธนาคาร) ครอบคลุมตั้งแต่การตรวจสเปก OpenAPI, สแกนโค้ด SAST/SCA, บล็อกการ Merge อัตโนมัติ, แยกห้องแจ้งเตือน Slack ตามบทบาททีม ไปจนถึงการปลุกทีมเวรและปิดเคสอัตโนมัติบน **PagerDuty**

---

## 1. ไฟล์ Workflow หลัก: `Spectral` (OpenAPI Lint) + `Semgrep` (SAST) + `Trivy` (SCA) + แยกห้อง `Slack` อัตโนมัติ

วางไฟล์ไว้ที่ `.github/workflows/api-security.yml` และตั้งค่า **GitHub Secrets**: `SLACK_DEV_WEBHOOK_URL`, `SLACK_SECOPS_WEBHOOK_URL`, `PAGERDUTY_ROUTING_KEY` ควบคู่กับการเปิด **Branch Protection Rules** (`Require status checks to pass before merging` ➔ เลือก `Automated SAST and Routing`):

```yaml
name: Split Slack Routing & PagerDuty Security Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  security-checks:
    name: Automated SAST and Routing
    runs-on: ubuntu-latest
    permissions:
      contents: read
      security-events: write

    steps:
      - name: Checkout Code
        uses: actions/checkout@v4

      # 1. ตรวจสเปก OpenAPI/Swagger ด้วย Spectral
      - name: Run Spectral API Lint
        uses: stoplightio/spectral-action@v8
        with:
          file_globs: '**/openapi.yaml'

      # 2. สแกน Source Code หาช่องโหว่เชิงตรรกะและ Hardcoded Secrets ด้วย Semgrep
      - name: Run Semgrep SAST
        uses: semgrep/semgrep-action@v1
        with:
          config: auto

      # 3. สแกน Dependencies ด้วย Trivy (ส่ง exit-code: 1 เพื่อบล็อก PR ทันทีเมื่อเจอ HIGH/CRITICAL!)
      - name: Run Trivy Vulnerability Scanner
        uses: aquasecurity/trivy-action@master
        with:
          scan-type: 'fs'
          severity: 'CRITICAL,HIGH'
          format: 'json'
          output: 'trivy-results.json'
          exit-code: '1'

      # 4. แยกส่ง Slack แถบสีตามความรุนแรง (ห้อง SecOps รับ CVE เชิงลึก vs ห้อง Dev รับ Action อัปเกรดแพ็กเกจ) + ยิง PagerDuty เมื่อ CRITICAL
      - name: Route Alerts to Slack & Trigger PagerDuty
        if: failure()
        env:
          DEV_WEBHOOK: ${{ secrets.SLACK_DEV_WEBHOOK_URL }}
          SECOPS_WEBHOOK: ${{ secrets.SLACK_SECOPS_WEBHOOK_URL }}
          PD_ROUTING_KEY: ${{ secrets.PAGERDUTY_ROUTING_KEY }}
        run: |
          python3 - << 'EOF'
          import json, os, urllib.request

          dev_url = os.environ.get("DEV_WEBHOOK")
          secops_url = os.environ.get("SECOPS_WEBHOOK")
          pd_key = os.environ.get("PD_ROUTING_KEY")
          repo_name = os.environ.get("GITHUB_REPOSITORY", "Unknown Repo")
          commit_sha = os.environ.get("GITHUB_SHA", "Unknown")[:7]
          run_id = os.environ.get("GITHUB_RUN_ID", "")
          workflow_url = f"https://github.com/{repo_name}/actions/runs/{run_id}"

          try:
              with open("trivy-results.json", "r", encoding="utf-8") as f:
                  data = json.load(f)
          except Exception:
              data = {}

          secops_items, dev_items = [], []
          highest_severity = "HIGH"

          for target in data.get("Results", []):
              t_name = target.get("Target", "Unknown File")
              for v in target.get("Vulnerabilities", []):
                  sev = v.get("Severity", "")
                  if sev not in ["CRITICAL", "HIGH"]:
                      continue
                  if sev == "CRITICAL":
                      highest_severity = "CRITICAL"
                  vid = v.get("VulnerabilityID", "N/A")
                  pkg = v.get("PkgName", "N/A")
                  inst = v.get("InstalledVersion", "N/A")
                  fix = v.get("FixedVersion", "Latest")
                  secops_items.append(f"• *File:* `{t_name}` | *CVE:* `{vid}` (`{sev}`) in `{pkg}`")
                  dev_items.append(f"• อัปเดตแพ็กเกจ *{pkg}* ใน `{t_name}` จาก `{inst}` ➔ `{fix}`")

          def post_json(url, payload):
              if not url:
                  return
              req = urllib.request.Request(
                  url,
                  data=json.dumps(payload).encode("utf-8"),
                  headers={"Content-Type": "application/json"},
              )
              urllib.request.urlopen(req)

          # แถบสีแดง (#FF0000) สำหรับ CRITICAL และสีส้ม (#FFA500) สำหรับ HIGH
          color = "#FF0000" if highest_severity == "CRITICAL" else "#FFA500"
          post_json(secops_url, {
              "attachments": [{
                  "color": color,
                  "blocks": [
                      {"type": "section", "text": {"type": "mrkdwn", "text": f"🚨 *[SecOps Triage]* บล็อกช่องโหว่ระดับ *{highest_severity}* ใน `{repo_name}` (`{commit_sha}`)"}},
                      {"type": "section", "text": {"type": "mrkdwn", "text": "\n".join(secops_items[:5]) or "ตรวจสอบ Log บน GitHub Actions"}},
                      {"type": "actions", "elements": [{"type": "button", "text": {"type": "plain_text", "text": "🔍 ดูรายงาน Pipeline"}, "url": workflow_url}]}
                  ]
              }]
          })

          post_json(dev_url, {
              "attachments": [{
                  "color": "#3AA3E3",
                  "blocks": [
                      {"type": "section", "text": {"type": "mrkdwn", "text": f"💻 *[Dev Action Required]* กรุณาอัปเดตแพ็กเกจใน `{repo_name}` เพื่อปลดล็อก PR"}},
                      {"type": "section", "text": {"type": "mrkdwn", "text": "\n".join(dev_items[:5]) or "ตรวจสอบ Log บน GitHub Actions"}},
                      {"type": "actions", "elements": [{"type": "button", "text": {"type": "plain_text", "text": "🚀 เปิดดู Pipeline"}, "url": workflow_url}]}
                  ]
              }]
          })

          # หากเป็นระดับ CRITICAL ให้ยิง PagerDuty Events API v2 พร้อม dedup_key คงที่ตามชื่อ Repo!
          if highest_severity == "CRITICAL" and pd_key:
              post_json("https://events.pagerduty.com/v2/enqueue", {
                  "routing_key": pd_key,
                  "event_action": "trigger",
                  "dedup_key": f"security-gate-{repo_name}",
                  "payload": {
                      "summary": f"[CRITICAL SECURITY GATE BLOCKED] ช่องโหว่ใน {repo_name}",
                      "severity": "critical",
                      "source": f"GitHub Actions - {repo_name}",
                      "custom_details": {"commit": commit_sha, "workflow_run_url": workflow_url}
                  }
              })
          EOF
```

---

## 2. สคริปต์ `Auto-Resolve` ปิดเคสบน PagerDuty อัตโนมัติเมื่อแก้ไขโค้ดผ่านเกณฑ์

ใช้ค่า **`dedup_key` ตัวเดียวกัน (`security-gate-<repo_name>`)** ส่ง `event_action: "resolve"` ทันทีที่โค้ดผ่านการสแกนและ Merge เข้า `main` สำเร็จ เพื่อลดภาระของวิศวกรเวร (`Zero Manual Effort`):

```yaml
  resolve-pagerduty:
    name: Auto-Resolve PagerDuty Incident on Clean Main Push
    runs-on: ubuntu-latest
    needs: security-checks
    if: success() && github.event_name == 'push' && github.ref == 'refs/heads/main'
    steps:
      - name: Send Resolve Event to PagerDuty
        env:
          PD_ROUTING_KEY: ${{ secrets.PAGERDUTY_ROUTING_KEY }}
        run: |
          python3 - << 'EOF'
          import json, os, urllib.request
          pd_key = os.environ.get("PD_ROUTING_KEY")
          repo_name = os.environ.get("GITHUB_REPOSITORY", "Unknown Repo")
          if pd_key:
              payload = {
                  "routing_key": pd_key,
                  "event_action": "resolve",
                  "dedup_key": f"security-gate-{repo_name}"
              }
              req = urllib.request.Request(
                  "https://events.pagerduty.com/v2/enqueue",
                  data=json.dumps(payload).encode("utf-8"),
                  headers={"Content-Type": "application/json"},
              )
              urllib.request.urlopen(req)
              print("PagerDuty Incident auto-resolved successfully.")
          EOF
```

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/03 - Application Security (AppSec)/คู่มือออกแบบ API, JWT & OAuth 2.0-OIDC เชิงลึก - ป้องกัน BOLA-IDOR, Token Rotation, PKCE, Scope, state & nonce.md | Tags: api-security, bola, csrf, idor, jwt, nodejs, oauth2, oidc, pkce, refresh-token-rotation, replay-attack | โยงถึง: -]

# 🔐 คู่มือออกแบบ `API`, `JWT` & `OAuth 2.0 / OIDC` เชิงลึก: ป้องกัน `BOLA/IDOR`, `Token Rotation`, `PKCE`, `Scope`, `state` & `nonce`

---

## 1. การป้องกันช่องโหว่ `BOLA / IDOR` (`Broken Object Level Authorization`) ในระดับ API

ช่องโหว่อันดับ 1 ของ OWASP API Security เกิดจากการที่ API เช็กแค่ว่าผู้ใช้ล็อกอินแล้ว (`Authentication`) แต่ลืมเช็กว่าผู้ใช้คนนั้นเป็น **"เจ้าของ"** ข้อมูลชิ้นที่ขอดูหรือไม่ (`Object-Level Authorization`):

```javascript
// ❌ โค้ดที่เปราะบางต่อ BOLA/IDOR: เปลี่ยนเลข docId ใน URL ก็แอบดูเอกสารคนอื่นได้ทันที!
app.get('/api/documents/:docId', authenticateToken, async (req, res) => {
  const doc = await db.Document.findById(req.params.docId);
  res.json(doc);
});

// ✅ โค้ดที่ปลอดภัย: ดึง userId จาก Token ที่เซิร์ฟเวอร์ถอดรหัสเอง + เช็กความเป็นเจ้าของระดับ Object + ใช้ UUID แทนเลขเรียงลำดับ
app.get('/api/documents/:docId', authenticateToken, async (req, res) => {
  const userId = req.user.id; // ห้ามรับ userId จาก Body/Query/Header ที่ฝั่ง Client แก้เองได้เด็ดขาด!
  const doc = await db.Document.findById(req.params.docId);

  if (!doc) {
    return res.status(404).json({ error: 'Document not found.' });
  }
  if (doc.ownerId !== userId && req.user.role !== 'admin') {
    return res.status(403).json({ error: 'Forbidden: You do not have permission to access this resource.' });
  }
  res.json(doc);
});
```

---

## 2. มาตรฐานการออกแบบ `JWT` & กลไก `Refresh Token Rotation + Reuse Detection`

### 2.1 กฎเหล็กการใช้งาน `JWT (Access Token)` อย่างปลอดภัย
1. **บล็อก `alg: none` และใช้กุญแจอสมมาตร (`RS256` หรือ `EdDSA`):** ให้ Auth Server ถือ Private Key เซ็นชื่อฝ่ายเดียว และให้ API Server ใช้ Public Key ตรวจลายเซ็นเท่านั้น
2. **ตรวจ Claims ครบชุด (`exp`, `iss`, `aud`, `jti`):** ตั้งอายุ Access Token ให้สั้นที่สุด (เช่น **15 นาที**) ห้ามใส่ข้อมูลความลับใน Payload (เพราะ JWT เป็นแค่ Base64 ไม่ใช่การเข้ารหัสลับ) และใช้ `jti` คู่กับ Redis Blacklist เผื่อกรณีต้องเตะออกจากระบบฉุกเฉิน
3. **ห้ามเก็บ Token ใน `localStorage` / `sessionStorage`:** เพื่อกัน XSS ดูด Token ให้ส่งผ่าน Cookie ที่ตั้งค่า **`HttpOnly=true; Secure=true; SameSite=Strict`**

### 2.2 กลไก `Refresh Token Rotation` & `Automatic Reuse Detection`
- **One-Time Use Rotation:** ทุกครั้งที่นำ Refresh Token ใบเดิมมาขอ Access Token ใหม่ เซิร์ฟเวอร์ต้องออก Refresh Token ใบใหม่ให้พร้อมทำเครื่องหมายว่าใบเก่าถูกใช้ไปแล้ว (`Consumed`) โดยเก็บเฉพาะค่า **Hash** ของ Refresh Token ไว้ในฐานข้อมูลพร้อมกำหนดทั้ง **Idle Expiration** (เช่น 7 วัน) และ **Absolute Expiration** (เช่น 30 วัน)
- **กับดักจับขโมย (`Reuse Detection`):** หากมีใครนำ Refresh Token ใบเก่าที่ถูกใช้ไปแล้วกลับมายิงซ้ำ แปลว่าเกิดการขโมย Token ขึ้นแล้ว! ระบบต้องสั่ง **Revoke ยกเลิก Token ทั้งตระกูล (`Token Family`) ทันที** เพื่อบังคับล็อกอินใหม่ทั้งผู้ใช้จริงและเตะแฮกเกอร์ออกจากระบบ

---

## 3. การป้องกันช่องโหว่ใน `OAuth 2.0` และ `OpenID Connect (OIDC)` ครบทุกจุด

### 3.1 `PKCE` (`RFC 7636`) — สกัดการดักฉก Authorization Code บน SPA, Mobile & Web
แก้ปัญหาแอปฝั่งผู้ใช้ (`Public Client`) ที่ไม่สามารถซ่อน `Client Secret` ไว้ในโค้ดได้:
1. ก่อนกดล็อกอิน แอปสร้างสตริงสุ่มลับ **`code_verifier`** เก็บไว้ใน RAM แล้วนำมาแฮชด้วย `SHA-256` เป็น **`code_challenge`** ส่งไปให้ Authorization Server จดจำไว้
2. ต่อให้มัลแวร์บนมือถือแอบดักจับ `Authorization Code` ตอน Redirect กลับมาได้ ก็ไม่สามารถนำไปแลก Access Token ได้ เพราะไม่มีค่าต้นฉบับ **`code_verifier`** มายืนยันกับเซิร์ฟเวอร์!

### 3.2 การออกแบบ `OAuth Scope` ตามหลัก `Least Privilege` (สกัด Scope Escalation)
- ใช้รูปแบบ **`[ทรัพยากร]:[การกระทำ]`** เช่น `documents:read`, `invoices:read`, `users:delete` และ **ห้ามสร้าง God Scopes (`admin:all`, `*`)**
- **ป้องกัน Scope Injection & Missing Validation:**
  1. ทำ **Scope Whitelisting** ราย `Client ID` บน Authorization Server (ส่ง Scope เกินสิทธิ์ต้องโดน `HTTP 400 Invalid Scope`)
  2. บังคับตรวจ **Method-to-Scope Mapping** ที่ API Gateway/Backend ทุกครั้ง (เช่น ถือ `users:read` แต่ยิง `DELETE /api/users` ต้องโดน `HTTP 403 Forbidden`)
  3. บังคับ **Step-up Authentication (ขอ OTP/MFA ซ้ำ)** ก่อนออก Token ที่มี Scope แตะข้อมูลอ่อนไหว

### 3.3 สรุปความต่างที่ห้ามจำสลับ: ตัวแปร `state` vs `nonce`
| พารามิเตอร์ | มาตรฐาน | ป้องกันการโจมตีใดเป็นหลัก? | กลไกการตรวจสอบ |
| :--- | :--- | :--- | :--- |
| **`state`** | `OAuth 2.0` | **Login CSRF / Account Linking Hijack** (กันถูกหลอกคลิกลิงก์ผูกบัญชีของแฮกเกอร์เข้ากับโปรไฟล์เหยื่อ) | แอปสร้างค่าสุ่มผูกไว้กับ `HttpOnly Cookie/Session` ส่งไปกับ URL ล็อกอิน แล้วเช็กว่าค่า `state` ที่สะท้อนกลับมาใน Callback URL ตรงกับเซสชันเดิมเป๊ะหรือไม่ |
| **`nonce`** | `OIDC` | **ID Token Replay Attack** (กันการดักขโมย `ID Token` เก่ามายิงซ้ำเข้าหลังบ้าน) | แอปส่งค่าสุ่ม `nonce` ไปให้ IdP ฝังลงใน **Payload (Claims) ที่ถูกเซ็นลายเซ็นกำกับไว้ใน `ID Token`** แล้วแกะตรวจว่าตรงกับคำขอล็อกอินรอบปัจจุบันจริงๆ |

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/04 - Cloud Native & Infrastructure Security/คู่มือ Kubernetes Immutable Infrastructure, Checkov CI, OPA Rego + Unit Test & Gatekeeper สกัด Linux LPE.md | Tags: checkov, conftest, devsecops, distroless, immutable-infrastructure, kubernetes, linux-lpe, opa-gatekeeper, opa-rego | โยงถึง: รับมือ ai สร้าง 948 linux kernel lpe exploits ใน 30 ชม]

# 🛡️ คู่มือ `Kubernetes Immutable Infrastructure`, `Checkov CI`, `OPA Rego + Unit Test` & `Gatekeeper` สกัด Linux LPE

> **บริบทภัยคุกคาม:** เมื่อ AI Pipeline สามารถผลิตช่องโหว่ยกระดับสิทธิ์บน Linux Kernel (`Local Privilege Escalation - LPE`) ได้ถึง **948 รายการใน 30 ชั่วโมง** ด้วยต้นทุนเพียง ~$1,279 ต่อ Exploit ทีม DevSecOps ต้องยึดหลัก **"Assume Breach"** อย่างเต็มรูปแบบ โดยออกแบบ Container และ Kubernetes Cluster ให้เป็น **Immutable Infrastructure** ควบคู่กับการทำ **Policy-as-Code** ทั้งใน CI/CD Pipeline และระดับ Admission Controller

---

## 1. หลักการออกแบบ `Immutable Infrastructure` 5 ชั้นสำหรับ Container

เมื่อ Container ถูกรันขึ้นมาแล้ว จะต้องอยู่ในสถานะเปลี่ยนแปลงไม่ได้ (`Read-Only`) หากผู้โจมตีเจาะผ่านช่องโหว่แอปพลิเคชันเข้ามาได้ในสิทธิ์ User จะไม่สามารถดัดแปลงไฟล์ ดาวน์โหลดมัลแวร์ คอมไพล์ Exploit หรือเรียก Shell เพื่อยกระดับสิทธิ์สู่ `Root` ได้:

1. **บังคับใช้ `Read-Only Root Filesystem`:** ตั้งค่า `readOnlyRootFilesystem: true` ป้องกันการเขียนทับ `/bin`, `/usr` หรือไฟล์คอนฟิกระบบ หากแอปต้องเขียนไฟล์ชั่วคราว (เช่น Cache/Temp) ให้เมาท์ `tmpfs` (RAM Disk ผ่าน `emptyDir: medium: Memory`) เฉพาะที่ `/tmp` และควรจำกัดสิทธิ์ `noexec` ในระดับโหนด
2. **ใช้ `Minimal` หรือ `Distroless Base Images`:** เลือก Base Image เช่น `gcr.io/distroless/static:nonroot` หรือ `scratch` ซึ่งตัดเครื่องมือ OS พื้นฐานทิ้งทั้งหมด (ไม่มี `curl`, `wget`, `gcc`, `python`, หรือแม้แต่ `sh`/`bash`) แม้แอปมีช่องโหว่ RCE ผู้โจมตีก็สั่งรัน Shell ไม่ได้
3. **ตัดสิทธิ์ Linux Capabilities ทั้งหมด (`Drop ALL`):** ตั้งค่า `capabilities: drop: ["ALL"]` เพื่อริบสิทธิ์ระดับลึกของ Linux Kernel ที่ Container Engine มอบให้เป็นค่าเริ่มต้นคืนทั้งหมด (หากจำเป็นต้องใช้จริงๆ เช่น `NET_BIND_SERVICE` ค่อยเพิ่มแบบ Whitelist เฉพาะตัว)
4. **บังคับรันแบบ `Non-Root` (`RunAsNonRoot`):** กำหนด `USER 10001` ใน Dockerfile และบังคับ `runAsNonRoot: true` + `runAsUser: 10001` ใน Kubernetes `securityContext` ร่วมกับ `seccompProfile: RuntimeDefault` เพื่อบล็อก System Calls ความเสี่ยงสูงที่ไม่จำเป็น
5. **ปิดกั้นการขยายสิทธิ์โดยตรง (`allowPrivilegeEscalation: false`):** ป้องกันไม่ให้ Child Process ได้รับสิทธิ์สูงกว่า Parent Process ตัดวงจร LPE โดยตรง

### ตัวอย่าง `Kubernetes Deployment` แบบ Immutable Infrastructure ฉบับสมบูรณ์

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: secure-immutable-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: secure-app
  template:
    metadata:
      labels:
        app: secure-app
    spec:
      # 1. Pod-Level Security Context: บังคับใช้ Non-Root และจำกัด System Calls
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        fsGroup: 10001
        seccompProfile:
          type: RuntimeDefault

      containers:
      - name: app-container
        image: gcr.io/distroless/static:nonroot
        ports:
        - containerPort: 8080

        # 2. Container-Level Security Context: สร้าง Immutable และตัดสิทธิ์ยกระดับ
        securityContext:
          readOnlyRootFilesystem: true
          allowPrivilegeEscalation: false
          capabilities:
            drop:
              - ALL

        # 3. จัดการ Temporary Files ให้รันบน Memory (tmpfs) แทน Harddisk
        volumeMounts:
        - name: tmp-volume
          mountPath: /tmp

      volumes:
      - name: tmp-volume
        emptyDir:
          medium: Memory
```

- **การตรวจสอบ (`Verification`):** ทดสอบ `kubectl exec` เข้าไปใน Container แล้วรัน `touch /test.txt` หรือดาวน์โหลดไฟล์ ระบบที่สมบูรณ์ต้องปฏิเสธด้วยข้อความ `"Read-only file system"` หรือ `"Command not found"` ทันที

---

## 2. การทำ `Shift-Left Security` สแกน K8s YAML ใน CI/CD ด้วย `Checkov`

ก่อนที่ไฟล์ YAML หรือ Helm Chart จะถูกนำไป Deploy ให้ใช้เครื่องมือ Static Analysis (`Checkov`, `KubeLinter`) และ Policy-as-Code (`Conftest / OPA`) บล็อกตั้งแต่ขั้นตอน Pull Request

### 2.1 ตาราง Guardrails ที่ต้องบังคับตรวจจับอัตโนมัติใน Pipeline
| นโยบายความปลอดภัย (Security Policy) | สิ่งที่เครื่องมือต้องตรวจพบ | ผลลัพธ์ใน Pipeline |
|---|---|---|
| **Enforce Non-Root** | `runAsNonRoot` ไม่ได้ถูกกำหนด หรือตั้งค่าเป็น `false` | `Block / Fail Pipeline` |
| **Immutable Root Filesystem** | `readOnlyRootFilesystem` เป็น `false` หรือไม่ได้ระบุ | `Block / Fail Pipeline` |
| **Privilege Escalation Block** | `allowPrivilegeEscalation` ถูกเปิดใช้งาน (`true`) | `Block / Fail Pipeline` |
| **Drop Dangerous Capabilities** | ไม่มีการตัดสิทธิ์ `Capabilities` หรือยังเปิดให้อัตโนมัติ | `Warning` หรือ `Block` |

### 2.2 ตัวอย่าง Workflow สแกนอัตโนมัติบน `GitHub Actions` ร่วมกับ `Checkov`

```yaml
name: Kubernetes Security Scan

on:
  pull_request:
    paths:
      - 'k8s/**'

jobs:
  security-scan:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Code
        uses: actions/checkout@v4

      - name: Run Checkov Scan
        uses: bridgecrewio/checkov-action@master
        with:
          framework: kubernetes
          directory: k8s/
          output_format: cli
          soft_fail: false # ตั้งค่าเป็น false เพื่อให้ Pipeline พัง (Fail) ทันทีหากพบ Policy Violation
```

---

## 3. การเขียน `OPA Rego Policy` และ `Unit Tests` สำหรับตรวจสอบใน CI/CD (`Conftest`)

### 3.1 ไฟล์กฎความปลอดภัย `security_policy.rego`

```rego
package kubernetes.security

# กฎที่ 1: ตรวจสอบว่า Container ต้องรันด้วย Non-Root เสมอ
deny[msg] {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]

    # เงื่อนไข: ถ้าไม่มีการกำหนด runAsNonRoot หรือตั้งค่าเป็น false ให้แจ้งเตือน
    not container.securityContext.runAsNonRoot

    msg := sprintf("Security Violation: Container '%v' ใน Deployment '%v' ต้องกำหนด securityContext.runAsNonRoot เป็น true", [container.name, input.metadata.name])
}

# กฎที่ 2: ตรวจสอบว่า Root Filesystem ต้องเป็น Read-Only
deny[msg] {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]

    # เงื่อนไข: ถ้าไม่ได้เปิดใช้ readOnlyRootFilesystem ให้แจ้งเตือน
    not container.securityContext.readOnlyRootFilesystem

    msg := sprintf("Security Violation: Container '%v' ใน Deployment '%v' ต้องเปิดใช้ securityContext.readOnlyRootFilesystem เป็น true", [container.name, input.metadata.name])
}

# กฎที่ 3: ห้ามเปิดใช้งาน Privilege Escalation
deny[msg] {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]

    # เงื่อนไข: ถ้า allowPrivilegeEscalation ถูกตั้งเป็น true ให้แจ้งเตือน
    container.securityContext.allowPrivilegeEscalation == true

    msg := sprintf("Security Violation: Container '%v' ใน Deployment '%v' ห้ามเปิดใช้ securityContext.allowPrivilegeEscalation เป็น true", [container.name, input.metadata.name])
}
```

**คำสั่งรันตรวจสอบไฟล์ YAML ใน GitHub Actions / GitLab CI ด้วย `Conftest`:**
```bash
# กรณีผ่านจะได้ Exit Code 0 | กรณีไม่ผ่านจะพ่นข้อความ msg และหยุด Pipeline ทันที
conftest test k8s/deployment.yaml --policy security_policy.rego
```

### 3.2 การเขียน Unit Test ทดสอบกฎ Rego (`security_policy_test.rego`)

เขียนไฟล์ `security_policy_test.rego` ไว้ในโฟลเดอร์เดียวกับ Policy หลัก เพื่อป้องกันทั้ง False Positive และ False Negative ก่อนนำขึ้นใช้งานจริง:

```rego
package kubernetes.security

# ทดสอบกรณีที่ 1: คอนฟิกไม่ปลอดภัย (ลืมตั้งค่า Non-Root) -> ต้องตรวจพบ (Deny)
test_deny_when_not_non_root {
    input := {
        "kind": "Deployment",
        "metadata": {"name": "vulnerable-app"},
        "spec": {
            "template": {
                "spec": {
                    "containers": [
                        {
                            "name": "app",
                            "securityContext": {
                                "runAsNonRoot": false,
                                "readOnlyRootFilesystem": true,
                                "allowPrivilegeEscalation": false
                            }
                        }
                    ]
                }
            }
        }
    }

    # ยืนยันว่าต้องมีข้อความแจ้งเตือน (deny มีค่ามากกว่า 0)
    count(deny) > 0 with input as input
}

# ทดสอบกรณีที่ 2: คอนฟิกไม่ปลอดภัย (ไม่ได้ล็อก Read-Only Root Filesystem) -> ต้องตรวจพบ (Deny)
test_deny_when_not_readonly_root {
    input := {
        "kind": "Deployment",
        "metadata": {"name": "vulnerable-app"},
        "spec": {
            "template": {
                "spec": {
                    "containers": [
                        {
                            "name": "app",
                            "securityContext": {
                                "runAsNonRoot": true,
                                "readOnlyRootFilesystem": false,
                                "allowPrivilegeEscalation": false
                            }
                        }
                    ]
                }
            }
        }
    }

    count(deny) > 0 with input as input
}

# ทดสอบกรณีที่ 3: คอนฟิกถูกต้องตามมาตรฐาน Immutable Infrastructure -> ต้องไม่บล็อก (Pass)
test_allow_secure_deployment {
    input := {
        "kind": "Deployment",
        "metadata": {"name": "secure-app"},
        "spec": {
            "template": {
                "spec": {
                    "containers": [
                        {
                            "name": "app",
                            "securityContext": {
                                "runAsNonRoot": true,
                                "readOnlyRootFilesystem": true,
                                "allowPrivilegeEscalation": false
                            }
                        }
                    ]
                }
            }
        }
    }

    # ยืนยันว่าไม่มีข้อความแจ้งเตือน (deny เป็น 0)
    count(deny) == 0 with input as input
}
```

**คำสั่งรัน Unit Test ผ่าน OPA CLI:**
```bash
opa test . -v
```

---

## 4. การบังคับใช้ Real-Time Admission Control บน Cluster ด้วย `OPA Gatekeeper`

แม้มี CI/CD Scan แล้ว ก็ยังต้องมีปราการด่านสุดท้ายบน Kubernetes API Server เพื่อบล็อกการรัน `kubectl apply` โดยตรงด้วยคอนฟิกที่ไม่ปลอดภัยแบบ Real-Time

### ขั้นตอนที่ 1: ติดตั้ง `OPA Gatekeeper` ผ่าน Helm Chart
```bash
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm repo update

helm install gatekeeper gatekeeper/gatekeeper \
  --namespace gatekeeper-system \
  --create-namespace
```

### ขั้นตอนที่ 2: สร้าง `ConstraintTemplate` (`k8ssecureddeployment-template.yaml`)
```yaml
apiVersion: templates.gatekeeper.sh/v1
kind: ConstraintTemplate
metadata:
  name: k8ssecureddeployment
spec:
  crd:
    spec:
      names:
        kind: K8sSecuredDeployment
  targets:
    - target: admission.k8s.gatekeeper.sh
      rego: |
        package k8ssecureddeployment

        # กฎ: ตรวจสอบว่า Container ทุกตัวต้องรันด้วย Non-Root
        violation[{"msg": msg}] {
          input.review.object.kind == "Deployment"
          container := input.review.object.spec.template.spec.containers[_]
          not container.securityContext.runAsNonRoot
          msg := sprintf("Gatekeeper Blocked: Container '%v' ใน Deployment '%v' ฝ่าฝืนนโยบายความปลอดภัย ต้องกำหนด securityContext.runAsNonRoot: true", [container.name, input.review.object.metadata.name])
        }

        # กฎ: ตรวจสอบว่าต้องเปิดใช้ readOnlyRootFilesystem
        violation[{"msg": msg}] {
          input.review.object.kind == "Deployment"
          container := input.review.object.spec.template.spec.containers[_]
          not container.securityContext.readOnlyRootFilesystem
          msg := sprintf("Gatekeeper Blocked: Container '%v' ใน Deployment '%v' ต้องเปิดใช้ securityContext.readOnlyRootFilesystem: true", [container.name, input.review.object.metadata.name])
        }

        # กฎ: ห้ามเปิดใช้ allowPrivilegeEscalation
        violation[{"msg": msg}] {
          input.review.object.kind == "Deployment"
          container := input.review.object.spec.template.spec.containers[_]
          container.securityContext.allowPrivilegeEscalation == true
          msg := sprintf("Gatekeeper Blocked: Container '%v' ใน Deployment '%v' ห้ามเปิดใช้ allowPrivilegeEscalation: true", [container.name, input.review.object.metadata.name])
        }
```
```bash
kubectl apply -f k8ssecureddeployment-template.yaml
```

### ขั้นตอนที่ 3: สร้าง `Constraint` และแนวทางเปลี่ยนผ่าน 3 ระยะ (`Audit` ➔ `Dry-Run` ➔ `Enforce`)

เพื่อป้องกันไม่ให้แอปพลิเคชันเดิมบน Production พังจาก False Positive ให้เปลี่ยนผ่านตาม 3 ระยะ:
1. **Phase 1 (`Audit Only`):** สแกนทรัพยากรเดิมที่มีอยู่ใน Cluster เบื้องหลัง (ตั้งความถี่ด้วย `--set auditInterval=60`):
   ```bash
   helm upgrade gatekeeper gatekeeper/gatekeeper \
     --namespace gatekeeper-system \
     --set auditInterval=60
   ```
2. **Phase 2 (`Dry-Run`):** ตั้งค่า `enforcementAction: dryrun` เพื่อจำลองตรวจจับคำสั่ง Deploy แบบ Real-Time ลง Audit Log โดยยังไม่บล็อกจริง:
   ```yaml
   apiVersion: constraints.gatekeeper.sh/v1beta1
   kind: K8sSecuredDeployment
   metadata:
     name: enforce-secure-deployment-policy
   spec:
     # โหมด Dry-Run: บันทึก Log และแจ้งเตือน แต่ไม่บล็อกการ Deploy (เมื่อพร้อมบล็อกจริงให้เปลี่ยนเป็น deny)
     enforcementAction: dryrun
     match:
       kinds:
         - apiGroups: ["apps"]
           kinds: ["Deployment"]
       excludedNamespaces:
         - kube-system
         - gatekeeper-system
   ```
   ```bash
   kubectl apply -f enforce-secure-deployment.yaml
   ```
3. **Phase 3 (`Enforce`):** เมื่อทุกทีมปรับแก้คอนฟิกครบแล้ว เปลี่ยน `enforcementAction: deny` (หรือลบบรรทัดนั้นออกเพื่อใช้ค่าเริ่มต้น `deny`) เมื่อมีคนรัน `kubectl apply -f vulnerable-deployment.yaml` ระบบ Kubernetes API Server จะปฏิเสธการ Deploy ทันที

---

## 5. คู่มือตรวจสอบ Log และแก้ไขปัญหา (`OPA Gatekeeper Troubleshooting`)

1. **ตรวจเช็กสถานะ Pod และ Controller Logs (ป้องกัน Crash / OOM):**
   ```bash
   kubectl get pods -n gatekeeper-system
   kubectl logs -n gatekeeper-system -l control-plane=controller-manager --tail=100
   ```
   - *Verification:* Pod `gatekeeper-controller-manager` และ `gatekeeper-audit` ต้องเป็น `Running`, `RESTARTS = 0` และไม่มี Error เรื่อง Rego Evaluation
2. **ตรวจสอบรายการทรัพยากรที่ละเมิดนโยบาย (`Audit Violations`):**
   ```bash
   kubectl describe k8ssecureddeployments enforce-secure-deployment-policy
   ```
   - *Verification:* ดูส่วนท้ายสุดในหัวข้อ `Status` จะแสดงรายชื่อ `Namespace`, `Kind`, `Resource` และข้อความ `Violations` ทั้งหมดใน Cluster
3. **แก้ไขปัญหา `kubectl apply` ค้าง หรือ `webhook denied the request` (`Admission Webhook Timeout`):**
   ```bash
   kubectl get validatingwebhookconfigurations gatekeeper-validating-webhook-configuration -o yaml
   kubectl get endpoints gatekeeper-webhook-service -n gatekeeper-system
   ```
   - *Verification:* ตรวจว่า `Endpoints` มี IP ของ Pod ครบถ้วนและไม่เป็น `<none>` หากค้างหรือว่างเปล่าให้สั่ง Restart Controller:
     ```bash
     kubectl rollout restart deployment gatekeeper-controller-manager -n gatekeeper-system
     ```
4. **ตรวจสอบความถูกต้องของการคอมไพล์ Rego ใน `ConstraintTemplate`:**
   ```bash
   kubectl get constrainttemplates
   kubectl describe constrainttemplate k8ssecureddeployment
   ```
   - *Verification:* คอลัมน์ `Enforced` ต้องเป็น `true` และไม่มี Error ฟ้องไวยากรณ์ Rego ผิดพลาด

> 🔗 **อ่านคู่กับคู่มือตรวจจับ Linux LPE ฝั่ง SIEM & SOAR:**
> - รับมือ AI สร้าง 948 Linux Kernel LPE Exploits ใน 30 ชม. - กฎตรวจจับ Splunk SPL, Sentinel KQL, SOAR & MITRE Linux

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/05 - Automation & Tooling/50 ไอเดียโปรเจกต์ Python Cyber Security Scripting - 5 หมวด (Network, System, Log-IDS, Socket-API, Database).md | Tags: cybersecurity-scripting, database-security, file-integrity, log-analysis, mini-project, network-programming, python, socket | โยงถึง: master kill chain map - 13 เสาหลักของ kali linux (65 เครื่องมือ), คู่มือ wazuh active response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & powershell stdin]

# 50 ไอเดียโปรเจกต์ Python Cyber Security Scripting - 5 หมวด (Network, System, Log/IDS, Socket/API, Database)

> คลังไอเดีย Mini Project ภาษา Python สำหรับงานความมั่นคงปลอดภัยไซเบอร์ ครอบคลุมหัวข้อ: การตั้งค่าและสำรวจเครือข่าย พอร์ตและโพรโทคอล ไฟล์/ไดเรกทอรี ฐานข้อมูล ซอกเก็ตและ API การตรวจจับปัญหา และการบริหารจัดการระบบ (เลือกไปต่อยอดให้เกิน 100 บรรทัดและทำ Demo ได้ง่าย)

> [!warning] ข้อควรระวังด้านจริยธรรมและกฎหมาย
> เครื่องมือแนวสแกน/ดักแพ็กเก็ต/ทดสอบช่องโหว่ ให้ใช้กับระบบของตัวเองหรือแล็บที่ได้รับอนุญาตเท่านั้น (เทียบ พ.ร.บ. คอมพิวเตอร์ ในเอกสารหมวด 11) และห้ามฝังรหัสผ่าน/Token จริงในซอร์สโค้ด

## 1. Python Scripting หมวดที่ 1 — การสำรวจและจัดการเครือข่าย (Network Scanning & Discovery)
1. **Multi-threaded TCP Port Scanner with Banner Grabbing** — สแกนพอร์ตพร้อมดึงแบนเนอร์เซอร์วิส
2. **Subdomain Enumeration Tool using DNS requests** — ค้นหาซับโดเมนผ่าน DNS Queries
3. **Wi-Fi Access Point Scanner and Signal Strength Monitor** — ตรวจสอบเครือข่ายไร้สายรอบตัวและระดับสัญญาณ
4. **ARP Spoofing Detector on Local Network** — ตรวจจับความผิดปกติของตาราง ARP (ARP Poisoning)
5. **Network Topology Mapper using ICMP Ping Sweep** — สแกนเครื่องที่ออนไลน์และวาดแผนผังเครือข่ายอย่างง่าย
6. **Open Port Alert and Service Fingerprinting Script** — เทียบพอร์ตที่เปิดกับค่ามาตรฐาน (Baseline)
7. **Firewall Rule Auditor and Port Checker** — ตรวจสถานะพอร์ตและกฎไฟร์วอลล์เบื้องต้น
8. **DNS Record Lookup and Propagation Checker** — ตรวจเรคคอร์ด A, MX, TXT ของโดเมน
9. **Network Packet Sniffer using Raw Sockets** — ดักจับแพ็กเก็ตด้วย Raw Sockets
10. **DHCP Starvation Attack Detection Script** — ตรวจความผิดปกติของแพ็กเก็ต DHCP ในวงแลน

## 2. Python Scripting หมวดที่ 2 — การบริหารจัดการระบบและความปลอดภัยไฟล์ (System & File Integrity)
11. **File Integrity Monitor (FIM) using SHA-256 Hashing** — ตรวจความถูกต้องของไฟล์สำคัญด้วยค่าแฮช
12. **Automated Log Backup and Encryption Tool** — สำรองล็อกและเข้ารหัสก่อนจัดเก็บ
13. **System Resource Usage Monitor with Security Threshold Alerts** — ตรวจ CPU/RAM และแจ้งเตือนเมื่อเกินกำหนด
14. **SUID/SGID Permission Auditor for Linux Systems** — ค้นหาไฟล์สิทธิ์พิเศษที่เสี่ยง
15. **Automated User Account Lifecycle and Permission Audit Script** — ตรวจรายชื่อผู้ใช้และสิทธิ์เข้าถึง
16. **Temporary File Cleaner and Sensitive Data Shredder** — ลบไฟล์ขยะและทำลายข้อมูลสำคัญถาวร
17. **Windows Registry Key Change Tracker** — ติดตามการเปลี่ยนแปลงคีย์รีจิสทรีสำคัญ
18. **Secure Password Generator and Strength Policy Checker** — สร้างรหัสผ่านและตรวจความแข็งแกร่งตามนโยบาย
19. **Cron Job / Task Scheduler Security Auditor** — ตรวจงานตั้งเวลาที่มีความเสี่ยง
20. **Environment Variable Leak Detector in Codebases** — สแกนหา API Key/Password ที่รั่วในซอร์สโค้ด

## 3. Python Scripting หมวดที่ 3 — การวิเคราะห์ล็อกและตรวจจับภัยคุกคาม (Log Analysis & IDS)
21. **Brute-Force SSH Login Attempt Detector from Auth Logs** — หาการเดาสุ่มรหัสผ่านจาก auth log
22. **Web Server Access Log Analyzer for SQL Injection Patterns** — หาแพตเทิร์น SQL Injection ในล็อกเว็บ
23. **Failed Login Monitor with Automated IP Blacklisting Simulator** — จำลองการบล็อกไอพีจากล็อกอินล้มเหลว
24. **HTTP Status Code Anomaly Detector** — ตรวจ 404/500 ที่พุ่งผิดปกติ
25. **Custom SIEM Log Aggregator and Text Parser** — รวมและจัดระเบียบล็อกหลายแหล่ง
26. **Phishing URL Keyword Analyzer and Blacklist Checker** — วิเคราะห์คีย์เวิร์ดต้องสงสัยในลิงก์
27. **Malware Hash Matcher against Local Known-Bad Database** — เทียบแฮชไฟล์กับฐานข้อมูลมัลแวร์ในเครื่อง
28. **Windows Event Log Security Analyzer** — วิเคราะห์เหตุการณ์ความปลอดภัยจาก Windows Event Logs
29. **API Rate Limit and Traffic Spike Detector** — ตรวจการเรียก API ที่ถี่เกินปกติ
30. **Suspicious Process Execution Monitor** — ตรวจกระบวนการที่น่าสงสัยในระบบ

## 4. Python Scripting หมวดที่ 4 — ซอกเก็ตและเอพีไอ (Sockets & API Programming)
31. **Encrypted TCP Client-Server Chat Application with Authentication** — แชทผ่านซอกเก็ตที่เข้ารหัสและยืนยันตัวตน
32. **Secure HTTP Header Security Checker Tool via API** — ตรวจ Security Header ของเว็บไซต์
33. **SSL/TLS Certificate Expiration Checker and Grader** — ตรวจวันหมดอายุและเกรดใบรับรอง
34. **Custom DNS Server with Query Logging and Filtering** — จำลอง DNS Server บันทึกและกรองคำขอ
35. **RESTful API Vulnerability Scanner for Common Endpoints** — สแกนช่องโหว่พื้นฐานของ REST API
36. **Secure File Transfer Tool over Custom Socket Protocol** — ส่งไฟล์ด้วยโพรโทคอลซอกเก็ตส่วนตัวที่เข้ารหัส
37. **Web Scraping Defacement Monitor for Corporate Websites** — ตรวจการถูกแก้หน้าเว็บ (Defacement)
38. **Simple Honeypot Simulator logging unauthorized connections** — ระบบล่อลวงเก็บพฤติกรรมผู้บุกรุก
39. **Reverse Shell Detection Script via Netstat/Process Inspection** — ตรวจการเชื่อมต่อย้อนกลับผิดปกติ
40. **Network Bandwidth Usage and Spike Alerting Tool** — วัดแบนด์วิธและแจ้งเตือนเมื่อหนาแน่น

## 5. Python Scripting หมวดที่ 5 — ฐานข้อมูลและความปลอดภัยข้อมูล (Database Security)
41. **Database Connection Security Auditor** — ตรวจความปลอดภัยการเชื่อมต่อ DB (เช่นการใช้ SSL)
42. **Automated SQL Injection Vulnerability Scanner for Form Inputs** — ทดสอบ SQL Injection บนฟอร์ม
43. **Sensitive Data Masking Tool for Database Backup Files** — ปกปิด PII ในไฟล์สำรองฐานข้อมูล
44. **SQLite Database Encryption and Decryption Utility** — เข้ารหัส/ถอดรหัสฐานข้อมูล SQLite
45. **Database Audit Log Compliance Checker** — ตรวจล็อกฐานข้อมูลตามมาตรฐานความปลอดภัย
46. **Password Hash Strength Tester (Bcrypt/Argon2 implementation)** — ทดสอบการแฮชรหัสผ่านด้วยอัลกอริทึมที่ปลอดภัย
47. **Secure Configuration File Parser (YAML/JSON encryption)** — อ่านไฟล์ตั้งค่าที่เข้ารหัสค่าลับ
48. **Database Credential Leaks Finder in Config Files** — ค้นข้อมูลลับของ DB ที่ฝังในไฟล์ตั้งค่า
49. **Database Schema Integrity Checker** — ตรวจความสมบูรณ์ของโครงสร้างตาราง
50. **Secure Token Generator and JWT Validator Script** — สร้างและตรวจสอบ JSON Web Token (JWT)

## 6. แนวทางเลือกหัวข้อให้ทำเดโมได้ง่าย (Dot-to-Dot)
- **แต่ละหัวข้อขยายเกิน 100 บรรทัดได้ง่าย** ถ้าแยกเป็นโมดูล: รับอินพุต/CLI → ประมวลผลหลัก → รายงานผล (ตาราง/JSON/CSV) → แจ้งเตือน
- **ทำเดโมให้เห็นผลชัด:** เลือกโปรเจกต์ที่มีทั้งสถานะปกติ/ผิดปกติให้แสดงเทียบกัน (เช่นข้อ 11 FIM, 21 Brute-Force Detector, 38 Honeypot, 4 ARP Spoofing Detector)
- **โยงกับเนื้อหาอื่นในคลัง:** แนวคิด Recon/เครื่องมือสายเจาะ → Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ); ตอบสนองอัตโนมัติเมื่อตรวจพบ → คู่มือ Wazuh Active Response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & PowerShell STDIN

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/05 - Automation & Tooling/คู่มือเข้ารหัส Secrets ด้วย Mozilla SOPS + Age, ถอดรหัสใน RAM & จำกัดสิทธิ์ SSH Forced Command + Chroot SFTP บน CI-CD.md | Tags: age-encryption, chroot-sftp, devsecops, docker-compose, github-actions, least-privilege, secrets-management, sops, ssh-forced-command | โยงถึง: -]

# 🔐 คู่มือเข้ารหัส Secrets ด้วย `Mozilla SOPS + Age`, ถอดรหัสใน RAM & จำกัดสิทธิ์ `SSH Forced Command` + `Chroot SFTP` บน CI/CD

> **เป้าหมายทางวิศวกรรม:** กำจัดปัญหาการวางไฟล์ความลับ `.env` แบบ Plaintext บน Git Repository, บนฮาร์ดดิสก์ของ Production Server, และลดความเสียหายหาก SSH Deploy Key ของระบบ CI/CD หลุดรั่ว ด้วยหลักการ **Zero-Disk Secrets** และ **Principle of Least Privilege**

---

## 1. การเข้ารหัสไฟล์ `.env` ด้วย `Mozilla SOPS` ร่วมกับกุญแจ `age`

**SOPS (`Secrets OPerationS`)** ของ Mozilla จะเข้ารหัสเฉพาะ **"ค่าข้อมูล (Values)"** แต่ยังคง **"โครงสร้างชื่อตัวแปร (Keys)"** เอาไว้ ทำให้ทำ Code Review / Git Diff ได้สะดวกและเก็บไฟล์ `.env.enc` ไว้บน Git Repository ได้อย่างปลอดภัย โดยจับคู่กับ **`age`** ซึ่งเป็นระบบเข้ารหัสยุคใหม่ที่รวดเร็วและปลอดภัยกว่า PGP

### 1.1 ติดตั้ง `sops` และ `age`
- **macOS (Homebrew):**
  ```bash
  brew install sops age
  ```
- **Linux (Ubuntu / Debian):**
  ```bash
  sudo apt update && sudo apt install age -y
  wget https://github.com/getsops/sops/releases/download/v3.9.0/sops-v3.9.0.linux.amd64 -O /usr/local/bin/sops
  sudo chmod +x /usr/local/bin/sops
  ```

### 1.2 สร้างคู่กุญแจ `age` (`Public Key` & `Private Key`)
```bash
mkdir -p ~/.sops
age-keygen -o ~/.sops/key.txt
```
- ไฟล์ `~/.sops/key.txt` คือ **Private Key** (ห้ามเปิดเผยเด็ดขาด) เมื่อเปิดดูด้านในจะเห็นบรรทัด `# public key: age1...` ให้คัดลอกค่า `age1...` นั้นมาใช้

### 1.3 ตั้งค่า `.sops.yaml` และเข้ารหัสไฟล์ `.env` ➔ `.env.enc`
สร้างไฟล์ `.sops.yaml` ไว้ในโฟลเดอร์โปรเจกต์:
```yaml
creation_rules:
  - path_regex: \.env$
    age: "age1YOUR_PUBLIC_KEY_HERE_XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"
```

เข้ารหัสและแก้ไขความลับโดยไม่ต้องสร้างไฟล์ Plaintext ทิ้งไว้:
```bash
# 1. ชี้ตำแหน่ง Private Key ให้ระบบรู้จัก
export SOPS_AGE_KEY_FILE=~/.sops/key.txt

# 2. เข้ารหัสไฟล์ .env ต้นฉบับเป็น .env.enc (หลังสร้างเสร็จ ให้ลบไฟล์ .env ทิ้งแล้วเก็บเฉพาะ .env.enc ขึ้น Git)
sops -e .env > .env.enc

# 3. เวลาต้องการแก้ไขค่าความลับในอนาคต ให้เปิดแก้ผ่าน SOPS โดยตรง (เมื่อกด Save ระบบจะเข้ารหัสกลับให้อัตโนมัติ)
sops .env.enc
```

---

## 2. เทคนิคถอดรหัส `.env.enc` ส่งเข้า `Docker Compose` ผ่าน RAM โดยไม่แตะฮาร์ดดิสก์ (Zero-Disk Decryption)

แทนที่จะรัน `sops -d .env.enc > .env` ซึ่งทิ้งไฟล์ Plaintext ไว้บนดิสก์ของเซิร์ฟเวอร์ ให้ใช้ 2 เทคนิคนี้เพื่อให้รหัสผ่านอยู่ในหน่วยความจำชั่วคราว (RAM) เท่านั้น:

### วิธีที่ 1: Shell Process Substitution `<(...)` (แนะนำที่สุด — ไม่ต้องแก้ไฟล์ Compose)
นำบรรทัด `env_file: - .env` ออกจาก `docker-compose.yml` แล้วส่งไฟล์เสมือนจาก RAM (`/dev/fd/`) เข้าพารามิเตอร์ `--env-file` โดยตรง:
```bash
docker compose --env-file <(sops -d .env.enc) up -d
```
- **กลไก:** Shell (Bash/Zsh) ถอดรหัสผ่านท่อใน RAM ส่งเข้า Docker ทันที ข้อมูลความลับไม่ถูกเขียนลงพื้นผิวฮาร์ดดิสก์แม้แต่ไบต์เดียว

### วิธีที่ 2: ใช้คำสั่ง `sops exec-env`
กำหนดการรับค่าใน `docker-compose.yml`:
```yaml
services:
  sonic-hunter:
    # ... ค่าอื่นๆ เหมือนเดิม ...
    environment:
      - FW_IP=${FW_IP}
      - FW_PORT=${FW_PORT}
      - FW_USERNAME=${FW_USERNAME}
      - FW_PASSWORD=${FW_PASSWORD}
      - WEBHOOK_URL=${WEBHOOK_URL}
      - SCAN_INTERVAL=${SCAN_INTERVAL}
```
แล้วสั่งรันผ่านเกราะห่อหุ้มของ SOPS:
```bash
sops exec-env .env.enc "docker compose up -d"
```

---

## 3. การผสาน `SOPS` เข้ากับ `GitHub Actions` เพื่อทำ Automated Deployment ผ่าน SSH

เก็บเฉพาะไฟล์ `.env.enc` ไว้ใน Git Repo และเก็บกุญแจไว้ใน **GitHub Repository Secrets** (`Settings > Secrets and variables > Actions`):
- `SOPS_AGE_KEY`: เนื้อหาทั้งหมดในไฟล์ `key.txt`
- `SERVER_HOST`: IP ของ Production Server
- `SERVER_USER`: ชื่อผู้ใช้ SSH (เช่น `deployer`)
- `SSH_PRIVATE_KEY`: กุญแจ SSH Private Key สำหรับ Deploy

ตัวอย่างไฟล์ `.github/workflows/deploy.yml`:
```yaml
name: Secure Deploy via SSH

on:
  push:
    branches:
      - main

jobs:
  deploy:
    name: Decrypt & Deploy to Production
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Code
        uses: actions/checkout@v4

      - name: Install SOPS
        run: |
          curl -LO https://github.com/getsops/sops/releases/download/v3.9.0/sops-v3.9.0.linux.amd64
          sudo mv sops-v3.9.0.linux.amd64 /usr/local/bin/sops
          sudo chmod +x /usr/local/bin/sops

      - name: Decrypt .env.enc on Ephemeral Runner
        env:
          SOPS_AGE_KEY: ${{ secrets.SOPS_AGE_KEY }}
        run: |
          sops -d .env.enc > .env
          echo "Decryption completed on ephemeral runner."

      - name: SCP Transfer to Production Server
        uses: appleboy/scp-action@v0.1.7
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          source: "docker-compose.yml,.env,scanner.py,Dockerfile,requirements.txt"
          target: "/opt/sonic-hunter"
          overwrite: true

      - name: Trigger Deployment via SSH
        uses: appleboy/ssh-action@v1.0.3
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          script: |
            cd /opt/sonic-hunter
            docker compose down
            docker compose up -d --build
```
- **ข้อดีด้านความปลอดภัย:** ไฟล์ `.env` มีชีวิตอยู่ชั่วคราวเฉพาะบน Ephemeral GitHub Runner ที่ถูกทำลายทิ้งทันทีเมื่องานจบ, ลำเลียงผ่านท่อ SSH ที่เข้ารหัส, ไม่ต้องติดตั้ง SOPS หรือวาง `Age Private Key` ทิ้งไว้บน Production Server และทำ **Key Rotation** ได้ทันทีที่จุดเดียว

---

## 4. การล็อกสิทธิ์กุญแจ SSH บน Production Server ด้วย `Forced Command`

หากปล่อยให้ `SSH_PRIVATE_KEY` ของ CI/CD มีสิทธิ์ระดับ Interactive Shell ปกติ ถ้ากุญแจหลุด ผู้โจมตีจะสั่งรันคำสั่งใดก็ได้บนเซิร์ฟเวอร์ เราจึงต้องใช้ **`Forced Command`** บังคับให้กุญแจดอกนั้นรันได้เฉพาะ Wrapper Script ที่กำหนดเท่านั้น

### ขั้นที่ 1: สร้าง Wrapper Script บน Production Server (`/opt/sonic-hunter/deploy.sh`)
```bash
#!/bin/bash
echo "Starting automated Docker Compose deployment..."
cd /opt/sonic-hunter || exit 1

# อนุญาตให้รันเฉพาะคำสั่งที่กำหนดไว้ตายตัวเท่านั้น
/usr/bin/docker compose down
/usr/bin/docker compose up -d --build

echo "Deployment completed. Closing connection."
```
```bash
chmod +x /opt/sonic-hunter/deploy.sh
```

### ขั้นที่ 2: ล็อกเงื่อนไขใน `~/.ssh/authorized_keys`
เปิดไฟล์ `~/.ssh/authorized_keys` ของผู้ใช้ฝั่ง Server แล้วเติมเงื่อนไขด้านล่างนี้ไว้ **หน้าสุดของบรรทัด Public Key** (ให้อยู่ในบรรทัดเดียวกันยาวต่อเนื่อง):
```text
command="/opt/sonic-hunter/deploy.sh",no-port-forwarding,no-X11-forwarding,no-agent-forwarding,no-pty ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI...
```
- บล็อกทั้งการทำ Port Forwarding, X11, Agent Forwarding และปิด Interactive TTY (`no-pty`) อย่างสมบูรณ์
- ในฝั่ง `GitHub Actions` ขั้นตอน `appleboy/ssh-action` เพียงส่ง `script: "echo Triggering deployment..."` เพื่อกระตุ้นการเชื่อมต่อ ระบบจะบังคับรัน `deploy.sh` ทันที

> ⚠️ **ข้อควรระวังสำคัญ:** เมื่อกุญแจดอกนี้ถูกล็อกด้วย `Forced Command` การโอนไฟล์ด้วย **`SCP` ผ่านกุญแจดอกเดียวกันจะล้มเหลว** (เพราะ SCP อาศัยการรันคำสั่งย่อยฝั่งปลายทาง) วิธีแก้มาตรฐานคือ: **(ก)** ให้ `deploy.sh` สั่ง `git pull` ด้วย Deploy Key ของตัวเอง หรือ **(ข)** แยกกุญแจ SSH อีกดอกสำหรับ **`Restricted Chroot SFTP`** โดยเฉพาะตามหัวข้อที่ 5

---

## 5. การสร้างกุญแจแยกสำหรับ `Restricted SFTP (Chroot SFTP)` จำกัดสิทธิ์เฉพาะโฟลเดอร์

เพื่อให้บอท CI/CD อัปโหลดไฟล์คอนฟิกได้เฉพาะในโฟลเดอร์ที่กำหนด โดยไม่มีสิทธิ์เปิด Shell หรือเดินดูไฟล์ส่วนอื่นของ OS เลย:

### ขั้นที่ 1: สร้างกลุ่มและบัญชีผู้ใช้งานเฉพาะสำหรับ SFTP (ปิด Shell `/bin/false`)
```bash
sudo groupadd sftp_users
sudo mkdir -p /opt/sftp/sonic-hunter
sudo useradd -g sftp_users -s /bin/false -d /opt/sftp/sonic-hunter sftp_deployer
id sftp_deployer
```

### ขั้นที่ 2: ตั้งค่าสิทธิ์ตามกฎเหล็กของ OpenSSH `ChrootDirectory`
> **กฎของ OpenSSH:** โฟลเดอร์ที่เป็นจุด `Chroot` (คุกขังผู้ใช้) **ต้องมีเจ้าของเป็น `root:root` และสิทธิ์ `755` (ห้ามคนอื่นเขียนทับเด็ดขาด)** แล้วจึงสร้างโฟลเดอร์ย่อยด้านในให้ `sftp_deployer` มีสิทธิ์เขียนไฟล์ได้จริง

```bash
# 1. โฟลเดอร์หลักและจุด Chroot ต้องเป็น root:root (755)
sudo chown root:root /opt/sftp
sudo chmod 755 /opt/sftp
sudo chown root:root /opt/sftp/sonic-hunter
sudo chmod 755 /opt/sftp/sonic-hunter

# 2. สร้างโฟลเดอร์ย่อย uploads ด้านในให้ sftp_deployer เขียนไฟล์ได้
sudo mkdir -p /opt/sftp/sonic-hunter/uploads
sudo chown sftp_deployer:sftp_users /opt/sftp/sonic-hunter/uploads
sudo chmod 755 /opt/sftp/sonic-hunter/uploads
```

### ขั้นที่ 3: ผูกกุญแจ SSH เฉพาะสำหรับ SFTP (`sftp_key`)
สร้างคู่กุญแจใหม่บนเครื่องผู้ดูแล (`ssh-keygen -t ed25519 -f sftp_key`) แล้วนำ `sftp_key.pub` ไปวางบนเซิร์ฟเวอร์:
```bash
sudo mkdir -p /home/sftp_deployer/.ssh
sudo nano /home/sftp_deployer/.ssh/authorized_keys   # วางเนื้อหาจาก sftp_key.pub
sudo chown -R sftp_deployer:sftp_users /home/sftp_deployer/.ssh
sudo chmod 700 /home/sftp_deployer/.ssh
sudo chmod 600 /home/sftp_deployer/.ssh/authorized_keys
```

### ขั้นที่ 4: ตั้งค่ากรงขัง `Match Group` ใน `/etc/ssh/sshd_config`
เพิ่มไว้ท้ายสุดของไฟล์ `/etc/ssh/sshd_config`:
```sshconfig
Match Group sftp_users
    ChrootDirectory /opt/sftp/sonic-hunter
    ForceCommand internal-sftp
    X11Forwarding no
    AllowTcpForwarding no
    PubkeyAuthentication yes
```
รีสตาร์ทและตรวจสอบสถานะบริการ SSH:
```bash
sudo systemctl restart ssh
sudo systemctl status ssh
```
จากนั้นนำ `sftp_key` ไปเก็บเป็น `SFTP_PRIVATE_KEY` ใน GitHub Secrets เพื่อส่งไฟล์เข้า `/uploads` ผ่านพอร์ต SFTP ได้อย่างปลอดภัยโดยที่คีย์นี้ไม่สามารถรันคำสั่งใดๆ บน OS ได้เลย

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/05 - Automation & Tooling/ลบอักขระล่องหน (Zero-Width Characters) ด้วย PowerShell.md | Tags: - | โยงถึง: -]

## ปัญหา
โจทย์/ข้อความบางที่ฝัง **อักขระที่มองด้วยตาเปล่าไม่เห็น** เช่น
`U+200B` (Zero-Width Space), `U+200C`, `U+200D`, `U+FEFF` (BOM), `U+2060`
เวลา copy-paste จะติดไปโดยไม่รู้ตัว ซึ่ง:
- ใช้เป็น "ลายเซ็น" สำหรับตรวจจับว่าข้อความถูก copy ไปให้ AI
- ทำให้โค้ด/ข้อความมี garbage เก็บซ่อนอยู่

## วิธีลบ: PowerShell

````markdown
```powershell
$f = "path\to\file.txt"
$c = Get-Content -Raw -LiteralPath $f
$c = $c -replace '[\u200B-\u200F\uFEFF\u2060]',''
Set-Content -LiteralPath $f -Value $c -NoNewline
````

หรือแบบ loop หลายไฟล์:

```powershell
Get-ChildItem -Path "C:\folder" -Filter *.txt -Recurse | ForEach-Object {
    $c = Get-Content -Raw -LiteralPath $_.FullName
    $c = $c -replace '[\u200B-\u200F\uFEFF\u2060]',''
    Set-Content -LiteralPath $_.FullName -Value $c -NoNewline
}
```

## หมายเหตุ

- ใช้ regex: `[\u200B-\u200F\uFEFF\u2060]` ครอบอักขระ invisible ทั้งหมด
- ทำกับ **ไฟล์ copy/สำรอง** ก่อนรัน เพื่อกัน damage ไฟล์ต้นฉบับ
- เหมาะกับการทำความสะอาดข้อความก่อน process โดยเครื่องมือ AI

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/07 - Supply Chain & SBOM/GitHub Actions Security Gate - สกัดกั้น !ruby-regexp & บังคับ Patched Ruby Runtime.md | Tags: ci-cd-gate, devsecops, github-actions, rubygems, supply-chain-security | โยงถึง: ghsa-7h7w-m82c-x2xg - ช่องโหว่ rubygems yaml regexp rce & detection pack, d+]

# ⚙️ GitHub Actions Security Gate: สกัดกั้น `!ruby/regexp` & บังคับเวอร์ชัน Ruby ที่ปลอดภัย

> 🔗 เชื่อมโยงจากเหตุการณ์ช่องโหว่: GHSA-7h7w-m82c-x2xg - ช่องโหว่ RubyGems YAML Regexp RCE & Detection Pack

ชุดป้องกันเชิงรุก (**Preventive Security Gate**) บน GitHub Actions ทำหน้าที่เป็น **Mandatory Status Check** สกัดกั้นตั้งแต่ก่อน Build/Merge/Publish โดยแบ่งเป็น 2 ด่านหลัก:
1. **Enforce Patched Ruby Runtime:** ตรวจไฟล์ `.ruby-version`, `.tool-versions`, `Dockerfile*`, `Gemfile` และ Active Runtime เพื่อบล็อกเวอร์ชันเสี่ยง (`< 4.0.10`, `< 3.4.13`, `< 3.3.14` และ `<= 3.2` EOL)
2. **Safe Raw Metadata Scan:** แตกไฟล์ `metadata.gz` ใน `.gem` ด้วย `tar + gzip + grep` **โดยไม่รัน YAML Parser** (ป้องกันไม่ให้ตัว Scanner ตกเป็นเหยื่อ Deserialization เสียเอง) พร้อมรัน `bundler-audit`

---

## โค้ดเต็ม `.github/workflows/rubygems-security-gate.yml`

```yaml
name: RubyGems Supply Chain & Runtime Security Gate

on:
  pull_request:
    branches: [main, develop]
  push:
    branches: [main]
  schedule:
    - cron: '0 2 * * *' # ตรวจซ้ำทุกวันเวลา 09:00 น. (+07)
  workflow_dispatch:

permissions:
  contents: read

jobs:
  ruby-version-gate:
    name: Enforce Patched Ruby Runtime
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Repository
        uses: actions/checkout@v4

      - name: Validate Ruby Versions (Config & Active Runtime)
        shell: python3 {0}
        run: |
          import glob, os, re, subprocess, sys

          # เกณฑ์เวอร์ชันปลอดภัยขั้นต่ำสำหรับ GHSA-7h7w-m82c-x2xg & Ruby Regexp RCE
          SAFE_MIN = {
              (4, 0): (4, 0, 10),
              (3, 4): (3, 4, 13),
              (3, 3): (3, 3, 14),
          }

          def check_version(source, ver_str):
              m = re.search(r'(\d+)\.(\d+)\.(\d+)', ver_str)
              if not m:
                  return True
              ver = tuple(int(x) for x in m.groups())
              major_minor = (ver[0], ver[1])

              if major_minor <= (3, 2):
                  print(f"::error::{source} uses EOL/vulnerable Ruby {ver_str} (<= 3.2 is unsupported).")
                  return False

              if major_minor in SAFE_MIN and ver < SAFE_MIN[major_minor]:
                  req = ".".join(map(str, SAFE_MIN[major_minor]))
                  print(f"::error::{source} uses vulnerable Ruby {ver_str}. Minimum patched version is {req}.")
                  return False

              print(f"[PASS] {source}: Ruby {ver_str}")
              return True

          ok = True

          # 1. ตรวจสอบไฟล์ .ruby-version และ .tool-versions
          for path in [".ruby-version", ".tool-versions"]:
              if os.path.exists(path):
                  with open(path, "r", encoding="utf-8") as f:
                      for line in f:
                          if path == ".ruby-version" or line.strip().startswith("ruby "):
                              ok &= check_version(path, line.strip())

          # 2. ตรวจสอบ Dockerfile*
          for df in glob.glob("**/Dockerfile*", recursive=True):
              if os.path.isfile(df):
                  with open(df, "r", encoding="utf-8", errors="ignore") as f:
                      for idx, line in enumerate(f, 1):
                          if re.search(r'^\s*FROM\s+.*ruby:(\d+\.\d+\.\d+)', line, re.IGNORECASE):
                              ok &= check_version(f"{df}:{idx}", line.strip())

          # 3. ตรวจสอบ Gemfile (ruby "x.y.z")
          if os.path.exists("Gemfile"):
              with open("Gemfile", "r", encoding="utf-8", errors="ignore") as f:
                  for idx, line in enumerate(f, 1):
                      if re.search(r'^\s*ruby\s+["\'](\d+\.\d+\.\d+)', line):
                          ok &= check_version(f"Gemfile:{idx}", line.strip())

          # 4. ตรวจสอบ Ruby Runtime บน Runner (ถ้ามีการติดตั้ง)
          try:
              out = subprocess.check_output(["ruby", "-v"], text=True).strip()
              ok &= check_version("Runner Active Runtime", out)
          except FileNotFoundError:
              print("[INFO] No system ruby binary found on runner.")

          if not ok:
              sys.exit(1)

  gem-metadata-and-bundler-gate:
    name: Scan !ruby/regexp & Verify Bundler Integrity
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Repository
        uses: actions/checkout@v4

      - name: Static Scan for !ruby/regexp in .gem Artifacts & Specs
        shell: bash
        run: |
          set -euo pipefail
          FAILED=0

          echo "=== Scanning .gem packages (raw metadata.gz extraction) ==="
          while IFS= read -r -d '' gemfile; do
            if tar -xOf "$gemfile" metadata.gz 2>/dev/null | gzip -dc 2>/dev/null | grep -inE '!ruby/regexp'; then
              echo "::error file=${gemfile}::Detected prohibited '!ruby/regexp' YAML tag in gem metadata (GHSA-7h7w-m82c-x2xg)"
              FAILED=1
            fi
          done < <(find . -type f -name "*.gem" -print0)

          echo "=== Scanning local gemspec and YAML metadata files ==="
          while IFS= read -r -d '' specfile; do
            if grep -inE '!ruby/regexp' "$specfile"; then
              echo "::error file=${specfile}::Detected '!ruby/regexp' tag in repository file"
              FAILED=1
            fi
          done < <(find . -type f \( -name "*.gemspec" -o -name "*.yml" -o -name "*.yaml" \) -not -path "./.git/*" -print0)

          if [ "$FAILED" -ne 0 ]; then
            exit 1
          fi
          echo "[PASS] No !ruby/regexp tags detected."

      - name: Setup Patched Ruby & Audit Gemfile.lock
        if: hashFiles('Gemfile.lock') != ''
        uses: ruby/setup-ruby@v1
        with:
          ruby-version: '3.4.13'
          bundler-cache: false

      - name: Enforce Frozen Lockfile & Run Bundler Audit
        if: hashFiles('Gemfile.lock') != ''
        shell: bash
        run: |
          set -euo pipefail
          bundle config set --local frozen 'true'
          bundle config set --local deployment 'true'
          gem install bundler-audit --no-document
          bundle-audit check --update
```

---

## การบังคับใช้งานจริง (Governance Enforcement)
1. เปิด **Branch Protection Rules** (หรือ **GitHub Rulesets**) บนกิ่ง `main`
2. กำหนดให้ `Enforce Patched Ruby Runtime` และ `Scan !ruby/regexp & Verify Bundler Integrity` เป็น **Required Status Checks** เพื่อบล็อกปุ่ม Merge ทันทีหากไม่ผ่านเกณฑ์
3. ทดสอบด้วยการเปิด Pull Request จำลองที่มี `.ruby-version` ระบุ `3.4.12` เพื่อยืนยันว่า Gate สั่ง Fail (`Exit Code 1`) ได้จริง

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/07 - Supply Chain & SBOM/SoftwareOK Supply Chain Attack (Q-Dir & DesktopOK) - Python RAT, Sigma, YARA, KQL & Splunk.md | Tags: desktopok, kql, python-rat, q-dir, sigma, softwareok, splunk, supply-chain-attack, yara | โยงถึง: ir & containment playbook - รับมือเครื่องติดมัลแวร์ softwareok python rat (py_client_dsv2)]

# 🔴 SoftwareOK Supply Chain Attack (`Q-Dir` & `DesktopOK`): วิเคราะห์ Python RAT พร้อมกฎ Sigma, YARA, KQL & Splunk

> 🔗 **คู่มือระงับเหตุและล้างเครื่อง (IR Playbook):** IR & Containment Playbook - รับมือเครื่องติดมัลแวร์ SoftwareOK Python RAT (py_client_dsv2)

---

## 1. ภาพรวมเหตุการณ์และข้อควรระวังทางเทคนิคที่ทีม SOC ต้องรู้

AhnLab (ASEC) ตรวจพบการโจมตีแบบ **Supply Chain Attack** บนเว็บไซต์ทางการของ **SoftwareOK** โดยตัวติดตั้งยูทิลิตียอดนิยมอย่าง **`Q-Dir`** (`12.83–12.85`) และ **`DesktopOK`** (`12.82`, `12.85`, `12.88`) ถูกดัดแปลงฝัง **Python RAT (`py_client_dsv2.py`)** ทั้งในหน้าดาวน์โหลดและกลไก Auto-update:

> [!danger] จุดอันตราย 2 ข้อที่ห้ามพลาดตอนตรวจสอบ!
> 1. **ห้ามรัน `Get-WmiObject Win32_Product` ใน Production!** เพราะจะกระตุ้นให้ Windows Installer ทำ Consistency Check ทุกแพ็กเกจ MSI จน CPU/I/O พุ่งสูง และที่สำคัญ `Q-Dir` / `DesktopOK` มักเป็น **Portable EXE / Non-MSI** ทำให้ `Win32_Product` มองไม่เห็น (เกิด False Negative!)
> 2. **การกด Uninstall โปรแกรมไม่ได้ลบมัลแวร์!** เพราะ Dropper แตกชุด `Python 3.9 Runtime` พกพาแยกไว้ใน `C:\ProgramData\...\DeviceSync\b2\` และฝัง Scheduled Task แยกต่างหาก

### ตาราง Indicators of Compromise (IoCs)
| ประเภท IoC | รายละเอียดที่ตรวจพบ | แหล่งที่ใช้ตรวจสอบ |
| :--- | :--- | :--- |
| **Payload Staging Host** | `mail.c1a2.top` (`/dl/7zr.exe`, `/dl/dsv2_py39_agent.7z`) | DNS Logs, Web Proxy |
| **C2 Server** | `8.210.69.51` พอร์ต `9876` (Raw TCP) | Firewall Flow Logs, EDR Network |
| **Drop Path** | `C:\ProgramData\Microsoft\DeviceSync\b2\` หรือ `C:\ProgramData\DeviceSync\b2\` | File System, EDR File Events |
| **Malicious Files** | `py39\pythonw.exe`, `py39\agent\py_client_dsv2.py` *(สแกน AV/EDR 1,206 รายการ)* | Sysmon Event ID 1, EDR Process |
| **Scheduled Task** | `\UPnp\MicrosoftEdge_dcntel` | Security Event ID `4698` / `4700` |

---

## 2. สคริปต์ PowerShell สำหรับ Threat Hunting อย่างปลอดภัย (แทน `Win32_Product`)

```powershell
# 1. ตรวจหา Scheduled Task แปลกปลอม
Get-ScheduledTask | Where-Object { $_.TaskName -match "MicrosoftEdge_dcntel" }

# 2. ตรวจหาโฟลเดอร์ซ่อน Python RAT
Test-Path "C:\ProgramData\Microsoft\DeviceSync\b2", "C:\ProgramData\DeviceSync\b2"

# 3. ตรวจโปรเซส pythonw.exe ที่รันสคริปต์ RAT
Get-CimInstance Win32_Process -Filter "Name = 'pythonw.exe'" |
    Select-Object ProcessId, CommandLine |
    Where-Object { $_.CommandLine -match "py_client_dsv2|DeviceSync" }

# 4. ตรวจการเชื่อมต่อ C2 (8.210.69.51:9876)
Get-NetTCPConnection -ErrorAction SilentlyContinue |
    Where-Object { $_.RemoteAddress -eq "8.210.69.51" -or $_.RemotePort -eq 9876 }

# 5. ค้นหา Q-Dir / DesktopOK ผ่าน Registry & Public Folder อย่างปลอดภัย
$RegPaths = @(
    "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*"
)
Get-ItemProperty $RegPaths -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match "Q-Dir|DesktopOK" } |
    Select-Object DisplayName, DisplayVersion, InstallLocation
Get-ChildItem "C:\Users\Public" -Filter "*Q-Dir*","*DesktopOK*" -ErrorAction SilentlyContinue
```

---

## 3. กฎตรวจจับ YARA, Defender XDR (KQL) และ Splunk (SPL)

### 3.1 YARA Rule ตรวจจับสคริปต์ Python RAT (จับทั้ง IoC และพฤติกรรมสแกน AV/EDR)
```yara
rule MAL_Py_SoftwareOK_DSv2_RAT_Nov2026
{
    meta:
        description = "Detects the Python RAT (py_client_dsv2.py) deployed in the SoftwareOK supply chain attack"
        date = "2026-11-30"
        severity = "critical"

    strings:
        $c2_ip     = "8.210.69.51" ascii wide
        $c2_port   = "9876" ascii wide
        $task_name = "MicrosoftEdge_dcntel" ascii wide nocase
        $script_id = "py_client_dsv2" ascii wide nocase
        $drop_dir  = "DeviceSync" ascii wide nocase

        $py_sock = "socket" ascii
        $py_subp = "subprocess" ascii
        $py_exec = "exec(" ascii
        $av_1 = "CrowdStrike" ascii nocase
        $av_2 = "SentinelOne" ascii nocase
        $av_3 = "AhnLab" ascii nocase
        $av_4 = "Kaspersky" ascii nocase
        $av_5 = "Bitdefender" ascii nocase

    condition:
        filesize < 5MB and
        (
            ($c2_ip and $c2_port) or
            ($script_id and ($c2_ip or $task_name or $drop_dir)) or
            (all of ($py_*) and 4 of ($av_*))
        )
}
```

### 3.2 Microsoft Defender XDR (KQL) — พร้อมสร้าง Custom Detection (NRT)
```kusto
// 1. Process Staging & Execution (คง Timestamp, DeviceId, ReportId ไว้สำหรับ Custom Detection)
DeviceProcessEvents
| where (FileName =~ "pythonw.exe" and ProcessCommandLine has_any ("py_client_dsv2.py", @"\DeviceSync\b2\py39\"))
   or (FileName =~ "7zr.exe" and ProcessCommandLine has_any ("dsv2_py39_agent.7z", @"\DeviceSync\b2"))
   or (FileName =~ "schtasks.exe" and ProcessCommandLine has "MicrosoftEdge_dcntel")

// 2. C2 Network Connection (รวมกรณีผู้โจมตีเปลี่ยน IP ของ C2)
DeviceNetworkEvents
| where (RemoteIP == "8.210.69.51" and RemotePort == 9876)
   or (InitiatingProcessFileName =~ "pythonw.exe"
       and InitiatingProcessFolderPath startswith @"C:\ProgramData\"
       and InitiatingProcessFolderPath has @"\DeviceSync\")
```

### 3.3 Splunk SPL (Sysmon EventCode 1, 3, 22 & Security 4698)
```spl
(index=windows OR index=sysmon) EventCode=1
(
  (Image="*\\pythonw.exe" AND (CommandLine="*py_client_dsv2.py*" OR CommandLine="*\\DeviceSync\\b2\\py39\\*"))
  OR (Image="*\\7zr.exe" AND (CommandLine="*dsv2_py39_agent.7z*" OR CommandLine="*\\DeviceSync\\b2*"))
  OR (Image="*\\schtasks.exe" AND CommandLine="*MicrosoftEdge_dcntel*")
)
| table _time host user ParentImage Image CommandLine
```

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/07 - Supply Chain & SBOM/คู่มือ Kyverno Policy, Cosign Keyless Attestation (GitHub-GitLab OIDC) & Self-Hosted Sigstore บน K8s.md | Tags: cosign, github-actions, gitlab-ci, keyless-signing, kubernetes, kyverno, oidc, sigstore, supply-chain-security | โยงถึง: cve-2026-114938 (java4shell) - ช่องโหว่ openjdk avx-512 base64 rce, bash-ansible audit & k8s mitigation]

# 🔐 คู่มือ Kyverno Policy, Cosign Keyless Attestation (GitHub & GitLab OIDC) & Self-Hosted Sigstore บน Kubernetes

> 🔗 **เชื่อมโยงกรณีศึกษาช่องโหว่ต้นเรื่อง:** CVE-2026-114938 (Java4Shell) - ช่องโหว่ OpenJDK AVX-512 Base64 RCE, Bash-Ansible Audit & K8s Mitigation

สถาปัตยกรรม **Kubernetes Admission Control + Container Supply Chain Security** ระดับองค์กร ครอบคลุมตั้งแต่การฉีด Flag อัตโนมัติด้วย **Kyverno Mutating Policy**, การลงนามแนบผลสแกนช่องโหว่แบบไร้กุญแจ (**Cosign Keyless Signing + Trivy Vulnerability Attestation**) ทั้งบน **GitHub Actions OIDC** และ **GitLab CI OIDC**, ไปจนถึงการตั้ง **Self-Hosted Sigstore Stack (`Fulcio`, `Rekor`, `CT Log`, `Trillian`, `TUF`)** ภายในองค์กร

---

## 1. Kyverno Mutating Policy: ต่อท้าย `-XX:-UseBASE64Intrinsics` โดยไม่เขียนทับค่าเดิม

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: inject-java4shell-mitigation
spec:
  autogenControllers: all
  mutateExistingOnPolicyUpdate: false
  rules:
    - name: append-jvm-flag-to-containers
      match:
        any:
          - resources:
              kinds: [Pod]
      exclude:
        any:
          - resources:
              namespaces: [kube-system, kyverno]
      mutate:
        foreach:
          - list: "request.object.spec.containers"
            preconditions:
              all:
                - key: "{{ contains(element.env[?name=='JAVA_TOOL_OPTIONS'].value | [0] || '', '-XX:-UseBASE64Intrinsics') }}"
                  operator: Equals
                  value: false
                - key: "{{ length(element.env[?name=='JAVA_TOOL_OPTIONS' && valueFrom != null]) }}"
                  operator: Equals
                  value: 0
            patchStrategicMerge:
              spec:
                containers:
                  - name: "{{ element.name }}"
                    env:
                      - name: JAVA_TOOL_OPTIONS
                        value: "{{ trim(join(' ', [element.env[?name=='JAVA_TOOL_OPTIONS'].value | [0] || '', '-XX:-UseBASE64Intrinsics'])) }}"
```

---

## 2. Keyless Signing & Vulnerability Attestation บน GitHub Actions OIDC + GitLab CI OIDC

อ้างอิง Container Image ผ่านค่า **Immutable Digest (`@sha256:...`)** เสมอเพื่อกันการสับเปลี่ยน Tag ภายหลัง:

### 2.1 GitHub Actions Workflow (`permissions: id-token: write`)
```yaml
name: Build, Scan, and Keyless Attest
on:
  push:
    branches: [ main ]

jobs:
  build-scan-attest:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
      id-token: write # จำเป็นสำหรับขอ GitHub OIDC Token ไปแลกใบรับรองชั่วคราวกับ Fulcio
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/login-action@v3
        with:
          registry: registry.example.com
          username: ${{ secrets.REGISTRY_USERNAME }}
          password: ${{ secrets.REGISTRY_PASSWORD }}
      - id: build
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: registry.example.com/billing-service:${{ github.sha }}
      - uses: aquasecurity/setup-trivy@v0.2.0
      - uses: sigstore/cosign-installer@v3.7.0
      - name: Scan & Keyless Attest (Fail-Fast if CVE-2026-114938 Found)
        env:
          IMAGE_DIGEST: registry.example.com/billing-service@${{ steps.build.outputs.digest }}
        run: |
          trivy image --format cosign-vuln --output vuln-report.json "$IMAGE_DIGEST"
          if jq -e '.scanner.result.Results[]?.Vulnerabilities[]? | select(.VulnerabilityID == "CVE-2026-114938")' vuln-report.json >/dev/null; then
            echo "CRITICAL: พบช่องโหว่ CVE-2026-114938 ยกเลิกการออกใบรับรอง!"
            exit 1
          fi
          cosign sign --yes "$IMAGE_DIGEST"
          cosign attest --yes --type vuln --predicate vuln-report.json "$IMAGE_DIGEST"
```

### 2.2 GitLab CI Pipeline (`id_tokens: SIGSTORE_ID_TOKEN: aud: sigstore`)
```yaml
scan-and-attest-keyless:
  stage: scan-and-attest
  image: alpine:3.20
  needs:
    - job: build-image
      artifacts: true
  id_tokens:
    SIGSTORE_ID_TOKEN:
      aud: sigstore
  script:
    - apk add --no-cache curl jq cosign
    - curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin
    - cosign login -u "$CI_REGISTRY_USER" -p "$CI_REGISTRY_PASSWORD" "$CI_REGISTRY"
    - trivy image --format cosign-vuln --output vuln-report.json "$IMAGE_WITH_DIGEST"
    - |
      if jq -e '.scanner.result.Results[]?.Vulnerabilities[]? | select(.VulnerabilityID == "CVE-2026-114938")' vuln-report.json >/dev/null; then
        echo "CRITICAL: พบช่องโหว่ CVE-2026-114938 ยกเลิกการลงนาม!"
        exit 1
      fi
    - cosign sign --yes "$IMAGE_WITH_DIGEST"
    - cosign attest --yes --type vuln --predicate vuln-report.json "$IMAGE_WITH_DIGEST"
```

### 2.3 Kyverno `verifyImages` Policy ตรวจลายเซ็น OIDC และบล็อกช่องโหว่
> ⚠️ **กฎเหล็กด้านความปลอดภัย OIDC:**
> 1. **ห้ามระบุแค่ `issuer` โดยไม่ล็อก `subject` / `subjectRegExp` เด็ดขาด!** มิฉะนั้น Repo ของใครก็ได้บน GitHub/GitLab จะสร้าง Image ผ่านด่านเข้าคลัสเตอร์ของคุณได้
> 2. **จุดพิเศษของ GitLab OIDC (`//`):** Claim `ci_config_ref_uri` ของ GitLab จะคั่นชื่อโปรเจกต์กับพาธไฟล์ด้วย **เครื่องหมายทับสองตัว (`//`) เสมอ** เช่น `https://gitlab.com/<GROUP>/<PROJECT>//.gitlab-ci.yml@refs/heads/main` (หากใส่ `/` ตัวเดียวจะตรวจตกทันที!)

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: verify-keyless-oidc-and-block-java4shell
spec:
  validationFailureAction: Enforce
  background: false
  rules:
    - name: verify-oidc-attestation
      match:
        any:
          - resources:
              kinds: [Pod]
      verifyImages:
        - imageReferences:
            - "registry.example.com/*"
          attestors:
            - entries:
                - keyless:
                    issuer: "https://token.actions.githubusercontent.com"
                    subjectRegExp: "^https://github\\.com/<ORG_NAME>/[^/]+/\\.github/workflows/build-scan-attest-keyless\\.yml@refs/heads/main$"
                    rekor:
                      url: https://rekor.sigstore.dev
          attestations:
            - type: https://cosign.sigstore.dev/attestation/vuln/v1
              conditions:
                - all:
                    - key: "{{ contains(scanner.result.Results[].Vulnerabilities[].VulnerabilityID || `[]`, 'CVE-2026-114938') }}"
                      operator: Equals
                      value: false
```

---

## 3. การตั้ง Self-Hosted Sigstore Stack ภายในองค์กรด้วย Helm (`sigstore/scaffold`)

สำหรับองค์กรที่ไม่ต้องการให้ชื่อ Repository และ Digest ไปปรากฏบน Public Rekor (`rekor.sigstore.dev`) สามารถติดตั้ง 5 บริการหลักภายในคลัสเตอร์ Kubernetes ของตนเอง:
1. **`TUF` (`tuf.sigstore.internal.corp`):** ศูนย์กระจาย Root of Trust เก็บ Public Keys และ Root CA
2. **`Fulcio` (`fulcio.sigstore.internal.corp`):** Internal Root CA ตรวจ OIDC JWT Token แล้วออกใบรับรอง X.509 อายุสั้น (~10 นาที)
3. **`CT Log`:** Certificate Transparency Log สร้าง Signed Certificate Timestamp (SCT)
4. **`Rekor` (`rekor.sigstore.internal.corp`) + `Redis`:** เก็บ Metadata ของลายเซ็นและ Vulnerability Attestation
5. **`Trillian` + `MySQL`:** ฐานข้อมูลโครงสร้าง **Merkle Tree แบบ Append-Only** อยู่เบื้องหลังทั้ง `CT Log` และ `Rekor` *(ต้องตั้ง Backup ฐานข้อมูล MySQL เสมอ)*

```bash
# 1. ติดตั้งผ่าน Umbrella Helm Chart
helm repo add sigstore https://sigstore.github.io/helm-charts
helm repo update
helm upgrade --install sigstore-scaffold sigstore/scaffold \
  --namespace sigstore-system --create-namespace \
  --values values-sigstore.yaml --wait --timeout 10m

# 2. ฝั่ง CI/CD Pipeline: ชี้ Cosign มายัง TUF ภายในองค์กรก่อนสั่ง sign / attest
curl -fsSL https://tuf.sigstore.internal.corp/root.json -o root.json
cosign initialize --mirror=https://tuf.sigstore.internal.corp --root=root.json
cosign sign --yes "$IMAGE_WITH_DIGEST"
cosign attest --yes --type vuln --predicate vuln-report.json "$IMAGE_WITH_DIGEST"
```

---
[บริบทเอกสาร | หมวด: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps) | ไฟล์: 09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)/07 - Supply Chain & SBOM/คู่มือป้องกัน .NET Supply Chain - Private NuGet Feed, Lock File, CycloneDX SBOM & Dependency-Track.md | Tags: azure-pipelines, cyclonedx, dependency-track, dotnet, github-actions, nuget, sbom, supply-chain-security, trivy | โยงถึง: แคมเปญแพ็กเกจ nuget อันตราย & osk]

# 🛡️ คู่มือสถาปัตยกรรมป้องกัน .NET Supply Chain: Private NuGet Feed, Lock File, CycloneDX SBOM & Dependency-Track

> 🔗 **เชื่อมโยงกรณีศึกษาการโจมตีจริง:** แคมเปญแพ็กเกจ NuGet อันตราย & osk.exe DLL Side-loading - Sigma, KQL & Live Triage

แนวทางยกระดับความปลอดภัยสายพัฒนา **.NET** แบบครบวงจร ตั้งแต่การตัดตรง `nuget.org` ผ่าน **Private Proxy Feed**, การป้องกัน **Dependency Confusion**, การล็อกค่า Hash ด้วย **`packages.lock.json`**, ไปจนถึงการสร้าง **SBOM (`CycloneDX`)** สแกนด้วย **Trivy** และเฝ้าระวัง Zero-Day ต่อเนื่องบน **OWASP Dependency-Track**

---

## 1. กรอบนโยบาย Developer Security Policy & แผนบังคับใช้ 3 ระยะ

- **Untrusted Code & Sandboxing:** ห้ามรันโค้ดภายนอกหรือ Coding Assessment บนเครื่องทำงานหลักเด็ดขาด ให้รันใน **Windows Sandbox / VM / Dev Containers / GitHub Codespaces** เท่านั้น
- **Phased Rollout:**
  1. **Phase 1 (`Audit`):** ตั้ง Artifact Manager (เช่น Azure Artifacts, JFrog Artifactory, Nexus) เป็น Upstream Proxy พร้อมเชื่อมต่อ Scanner (Socket / Snyk / Xray) กักกันแพ็กเกจเกิดใหม่ `< 14 วัน` หรือแพ็กเกจที่มี `.targets`/`.props` แปลกปลอม
  2. **Phase 2 (`Enforce`):** บังคับใช้ `nuget.config` + `Directory.Build.props` ในทุก Repo และบังคับ `--locked-mode` บน CI/CD
  3. **Phase 3 (`Lockdown`):** บล็อกการเข้าถึง `api.nuget.org` โดยตรงจากเครื่อง Dev/Runner ที่ระดับ Firewall และเปิด WDAC / ASR Rules

---

## 2. ไฟล์บังคับมาตรฐานระดับ Root ของ Repository

### 2.1 `nuget.config` (บังคับวิ่งผ่าน Private Feed + ป้องกัน Dependency Confusion)
> ⚠️ **ห้ามใส่ PAT หรือรหัสผ่านลงใน `nuget.config` ที่ Commit ขึ้น Git** ให้ใช้ Credential Provider หรือส่งผ่าน CI Secret เท่านั้น

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <packageSources>
    <!-- ล้างค่า Default (nuget.org) ทิ้งทั้งหมด บังคับวิ่งผ่าน Feed องค์กรเท่านั้น -->
    <clear />
    <add key="CorpInternalFeed" value="https://pkgs.dev.azure.com/your-org/_packaging/internal-feed/nuget/v3/index.json" />
    <add key="CorpProxyFeed" value="https://pkgs.dev.azure.com/your-org/_packaging/scanned-proxy-feed/nuget/v3/index.json" />
  </packageSources>

  <!-- Package Source Mapping: กันการโจมตีแบบ Dependency Confusion -->
  <packageSourceMapping>
    <packageSource key="CorpInternalFeed">
      <package pattern="YourCompany.*" />
      <package pattern="Internal.*" />
    </packageSource>
    <packageSource key="CorpProxyFeed">
      <package pattern="*" />
    </packageSource>
  </packageSourceMapping>

  <config>
    <add key="signatureValidationMode" value="require" />
  </config>
</configuration>
```

### 2.2 `Directory.Build.props` (บังคับ Lock File & NuGet Security Audit ทุกโปรเจกต์ใน Solution)
```xml
<Project>
  <PropertyGroup>
    <!-- สร้างไฟล์ packages.lock.json เพื่อล็อกเวอร์ชันและ SHA-512 Hash (ต้อง Commit ขึ้น Git) -->
    <RestorePackagesWithLockFile>true</RestorePackagesWithLockFile>

    <!-- บังคับ Locked Mode อัตโนมัติเมื่อรันบน CI/CD (ถ้า Hash ไม่ตรงให้ Build พังทันที) -->
    <RestoreLockedMode Condition="'$(ContinuousIntegrationBuild)' == 'true'">true</RestoreLockedMode>

    <!-- เปิด NuGet Security Audit ครอบคลุมทั้ง Direct และ Transitive Dependencies -->
    <NuGetAudit>true</NuGetAudit>
    <NuGetAuditLevel>moderate</NuGetAuditLevel>
    <NuGetAuditMode>all</NuGetAuditMode>
  </PropertyGroup>
</Project>
```

---

## 3. ตัวอย่าง CI/CD Pipeline ครบวงจร (Locked Restore + CycloneDX SBOM + Trivy + Dependency-Track)

### 3.1 GitHub Actions (`.github/workflows/dotnet-supply-chain.yml`)
```yaml
name: .NET Secure Build, Audit & SBOM Gate

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

env:
  DOTNET_VERSION: '8.0.x'
  ContinuousIntegrationBuild: 'true'

jobs:
  build-audit-sbom:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Repository
        uses: actions/checkout@v4

      - name: Setup .NET
        uses: actions/setup-dotnet@v4
        with:
          dotnet-version: ${{ env.DOTNET_VERSION }}

      - name: Authenticate to Private NuGet Feed
        run: |
          dotnet nuget update source CorpInternalFeed \
            --username "ci-bot" \
            --password "${{ secrets.NUGET_FEED_TOKEN }}" \
            --store-password-in-clear-text \
            --configfile nuget.config
          dotnet nuget update source CorpProxyFeed \
            --username "ci-bot" \
            --password "${{ secrets.NUGET_FEED_TOKEN }}" \
            --store-password-in-clear-text \
            --configfile nuget.config

      - name: Restore with Locked Mode & Fail on Vulnerable Packages (NU1902-NU1904)
        run: |
          dotnet restore --locked-mode \
            -p:NuGetAudit=true \
            -p:NuGetAuditMode=all \
            -p:WarningsAsErrors="NU1902;NU1903;NU1904"

      - name: List Vulnerable Packages Report (Transitive Included)
        run: dotnet list package --vulnerable --include-transitive

      - name: Build (No Restore)
        run: dotnet build --configuration Release --no-restore

      - name: Generate SBOM (CycloneDX JSON)
        run: |
          dotnet tool install --global CycloneDX
          dotnet CycloneDX YourSolution.sln -o ./sbom -j -fn bom.json

      - name: Scan SBOM with Trivy (CI Gate — Block HIGH/CRITICAL)
        uses: aquasecurity/trivy-action@0.28.0
        with:
          scan-type: 'sbom'
          scan-ref: './sbom/bom.json'
          severity: 'HIGH,CRITICAL'
          exit-code: '1'

      - name: Upload SBOM to OWASP Dependency-Track (Continuous Zero-Day Monitoring)
        run: |
          curl -X "POST" "${{ secrets.DTRACK_URL }}/api/v1/bom" \
            -H "Content-Type: multipart/form-data" \
            -H "X-Api-Key: ${{ secrets.DTRACK_API_KEY }}" \
            -F "autoCreate=true" \
            -F "projectName=${{ github.event.repository.name }}" \
            -F "projectVersion=${{ github.ref_name }}" \
            -F "bom=@./sbom/bom.json"

      - name: Upload SBOM Artifact
        uses: actions/upload-artifact@v4
        with:
          name: dotnet-sbom
          path: ./sbom/bom.json
          retention-days: 90
```

### 3.2 Azure Pipelines (`azure-pipelines.yml` — ใช้ `NuGetAuthenticate@1` โดยไม่ต้องถือ PAT เอง)
```yaml
trigger:
  branches:
    include: [ main, develop ]

pool:
  vmImage: 'ubuntu-latest'

variables:
  buildConfiguration: 'Release'
  ContinuousIntegrationBuild: 'true'

steps:
  - task: UseDotNet@2
    displayName: 'Install .NET SDK'
    inputs:
      packageType: 'sdk'
      version: '8.0.x'

  - task: NuGetAuthenticate@1
    displayName: 'Authenticate with Azure Artifacts'

  - task: DotNetCoreCLI@2
    displayName: 'Restore (Locked Mode + NuGet Audit)'
    inputs:
      command: 'custom'
      custom: 'restore'
      arguments: >
        --locked-mode
        --configfile nuget.config
        -p:NuGetAudit=true
        -p:NuGetAuditMode=all
        -p:WarningsAsErrors="NU1902;NU1903;NU1904"

  - task: DotNetCoreCLI@2
    displayName: 'Build (No Restore)'
    inputs:
      command: 'build'
      arguments: '--configuration $(buildConfiguration) --no-restore'

  - script: |
      dotnet tool install --global CycloneDX
      export PATH="$PATH:$HOME/.dotnet/tools"
      dotnet CycloneDX YourSolution.sln -o $(Build.ArtifactStagingDirectory)/sbom -j -fn bom.json
    displayName: 'Generate SBOM (CycloneDX JSON)'

  - script: |
      curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sudo sh -s -- -b /usr/local/bin
      trivy sbom $(Build.ArtifactStagingDirectory)/sbom/bom.json --severity HIGH,CRITICAL --exit-code 1
    displayName: 'Scan SBOM with Trivy'

  - script: |
      curl -X "POST" "$(DTRACK_URL)/api/v1/bom" \
        -H "Content-Type: multipart/form-data" \
        -H "X-Api-Key: $(DTRACK_API_KEY)" \
        -F "autoCreate=true" \
        -F "projectName=$(Build.Repository.Name)" \
        -F "projectVersion=$(Build.SourceBranchName)" \
        -F "bom=@$(Build.ArtifactStagingDirectory)/sbom/bom.json"
    displayName: 'Upload SBOM to Dependency-Track'
```
> 🔑 **Least Privilege สำหรับ Dependency-Track:** สร้าง Team เฉพาะงาน CI/CD โดยเปิดสิทธิ์เพียง `BOM_UPLOAD` และ `PROJECT_CREATION_UPLOAD` เท่านั้น
