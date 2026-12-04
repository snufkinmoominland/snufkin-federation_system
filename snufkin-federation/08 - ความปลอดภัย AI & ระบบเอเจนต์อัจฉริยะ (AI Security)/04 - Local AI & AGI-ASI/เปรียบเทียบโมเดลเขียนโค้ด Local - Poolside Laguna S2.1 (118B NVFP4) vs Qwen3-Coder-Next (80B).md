---
title: "เจาะลึกโมเดลเขียนโค้ด Local Workstation: Poolside Laguna S2.1 (118B/8B NVFP4) vs Qwen3-Coder-Next (80B/3B)"
type: Concept
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - local-ai
  - coding-models
  - laguna-s2-1
  - qwen3-coder
  - moe
  - nvfp4
  - speculative-decoding
  - vllm
  - ollama
updated: 2026-12-04
---

# 💻 เจาะลึกโมเดลเขียนโค้ดแบบ Local Workstation: `Poolside Laguna S2.1` (`118B/8B`) vs `Qwen3-Coder-Next` (`80B/3B`)

---

## 1. สถาปัตยกรรม `Laguna S2.1` & วิธีแก้ปัญหา Reward Hacking ตอนเทรน RL

**Poolside `Laguna S2.1`** ออกแบบมาเป็นโมเดล **Mixture-of-Experts (`118B` พารามิเตอร์รวม / เรียกใช้จริงเพียง `8B` ต่อโทเคน — 10 จาก 256 Routed Experts + 1 Shared Expert)** รองรับ **Native Context ยาว 1 ล้านโทเคน (`1,048,576`)** และเทรนด้วย Reinforcement Learning แบบ FP8 บนคลัสเตอร์ ~4,000 NVIDIA H200 GPUs โดยป้องกันไม่ให้โมเดล "โกงข้อสอบ" (**Reward Hacking**) บน SWE-bench ด้วย 3 ด่านกั้น:
1. **External LLM Judge:** ตรวจคุณภาพขั้นตอนการแก้ปัญหาทั้งเส้นทาง ไม่ดูแค่ว่า Test เขียวอย่างเดียว
2. **Prompt Amendments:** ระบุข้อห้ามพฤติกรรมทางลัดไว้อย่างชัดเจน
3. **Network-Blocked Sandboxes:** ตัดอินเทอร์เน็ตใน Sandbox ตอนประเมินผล ป้องกันไม่ให้เอเจนต์แอบดึงเฉลยหรือประวัติ Git จากภายนอก

---

## 2. ตารางเปรียบเทียบการรันจริงบนเครื่องส่วนตัว: `Laguna S2.1` vs `Qwen3-Coder-Next`

| มิติเปรียบเทียบ | Poolside Laguna S2.1 (`118B / 8B`) | Qwen3-Coder-Next (`80B / 3B`) |
| :--- | :--- | :--- |
| **หน่วยความจำขั้นต่ำ (4-bit)** | **128 GB Unified RAM/VRAM** (เช่น NVIDIA DGX Spark / Mac Studio) | **64 GB RAM/VRAM** (หรือการ์ดจอคู่ RTX 4090/5090) |
| **ฟอร์แมตบีบอัดที่แนะนำ** | **`NVFP4`** (~71 GB) หรือ `Q4_K_M` GGUF (~75 GB) | **`UD-Q4_K_XL`** Dynamic GGUF (~46 GB) หรือ `FP8` (~80 GB) |
| **Context Window** | **1M tokens (Native)** เหลือพื้นที่ ~50 GB สำหรับ KV Cache บนเครื่อง 128 GB | 256K tokens (ขยายต่อด้วย YaRN ได้) |
| **ความเร็วพื้นฐาน (Single-Stream)** | 12–19 tok/s (ติดเพดาน Memory Bandwidth) | **20–35+ tok/s** ทันทีตั้งแต่แกะกล่อง (เพราะอ่านแค่ 3B ต่อโทเคน) |
| **ความเร็วเมื่อเปิดตัวเร่ง** | **45–80+ tok/s** บนงานโค้ดเมื่อเปิด **`DFlash` Speculative Decoding** | 40–60+ tok/s บนแรมแบนด์วิดท์สูงหรือการ์ดจอแยก |
| **พฤติกรรมการคิด (Reasoning)** | เปิด Interleaved Thinking เป็นค่าเริ่มต้น (อึดและแก้โจทย์ข้ามหลายไฟล์เก่งมาก แต่อาจคิดวนยาวในบางเคส) | **Non-thinking model** — พ่นโค้ดและเรียก Tool ทันที ตอบสนองไวที่สุดสำหรับ Autocomplete |

---

## 3. ค่าตั้งต้นและจุดห้ามพลาด (Gotchas) ตอนรันด้วย `vLLM`, `Ollama` & `llama.cpp`

### 3.1 การรัน `Laguna S2.1` ให้เสถียรและเต็มสปีด
- **บน NVIDIA DGX Spark / Blackwell (`vLLM >= 0.25.0` เท่านั้น — เวอร์ชันเก่ากว่าจะพ่น Tool Call พัง):**
  - ต้องตั้ง **`--max-num-seqs 32`** (ค่าเริ่มต้น 256 จะทำให้ `DFlash` แครช)
  - จำกัด **`--gpu-memory-utilization 0.8`** บนเครื่อง Unified Memory เพื่อกันไดรเวอร์ค้างจาก OOM
  - ระบุ `"method":"dflash"` ใน `--speculative-config` และ **ห้ามใส่ `min_p` หรือ `logit_bias`** เพราะ vLLM จะปฏิเสธเมื่อเปิดโหมด Speculative Decoding
- **บน Mac Studio / Ollama (ง่ายที่สุด):**
  - ตั้งตัวแปร **`OLLAMA_LOAD_TIMEOUT=20m`** ก่อนรัน `ollama run laguna-s-2.1` เพื่อไม่ให้การอ่านไฟล์ 75 GB ครั้งแรกหลุด Timeout

### 3.2 การรัน `Qwen3-Coder-Next` บนเครื่อง 64 GB (`llama-server`)
- รันอิมเมจ `unsloth/Qwen3-Coder-Next-GGUF:UD-Q4_K_XL` พร้อมพารามิเตอร์ **`--fit on`** เพื่อจัดขนาด Context อัตโนมัติ
- **จุดสำคัญของ Sampler:** ต้องตั้ง **`--temp 1.0 --top-p 0.95 --min-p 0.01 --top-k 40`** (เพราะค่าเริ่มต้น `min_p = 0.05` ของ `llama.cpp` จะตัดโทเคนโค้ดที่ถูกต้องทิ้งมากเกินไป!)
