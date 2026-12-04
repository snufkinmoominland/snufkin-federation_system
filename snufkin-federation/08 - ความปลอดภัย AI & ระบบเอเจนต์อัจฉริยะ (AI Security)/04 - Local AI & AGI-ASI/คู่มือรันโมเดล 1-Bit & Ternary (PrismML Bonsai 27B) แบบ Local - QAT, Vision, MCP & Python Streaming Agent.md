---
title: "คู่มือรันโมเดล 1-Bit & Ternary (PrismML Bonsai 27B) แบบ Local: QAT, Vision, MCP & โค้ด Python Streaming Agent"
type: Playbook
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - 1-bit-llm
  - bonsai-27b
  - quantization-aware-training
  - llama-cpp
  - mlx
  - local-ai
  - tool-calling
  - mcp
  - python
updated: 2026-12-04
---

# 🌱 คู่มือรันโมเดล 1-Bit & Ternary (`PrismML Bonsai 27B`) แบบ Local: กลไก QAT, Vision, MCP & โค้ด Python Streaming Agent

> **ทำไมโมเดล `27B` พารามิเตอร์ (~54 GB ใน FP16) ถึงถูกย่อลงเหลือเพียง `3.9 GB` จนรันออฟไลน์บน iPhone 17 Pro ได้ที่ ~11 tok/s และรันเป็น Local AI Agent บนโน้ตบุ๊กแรม 8–16 GB ได้สบาย?**

---

## 1. ทำไม PTQ แบบเดิมถึงพังที่ระดับ 1-Bit และ `Bonsai` แก้ด้วย QAT อย่างไร?

- **ข้อจำกัดของ Post-Training Quantization (`PTQ`):** วิธีอย่าง `llama.cpp` (k-quants), `GPTQ` และ `AWQ` รักษาคุณภาพได้ดีถึงระดับ **4-bit** (~18 GB) แต่เมื่อปัดเศษลงเหลือ **2-bit หรือ 1-bit** ความคลาดเคลื่อนจะทบต้นข้ามเลเยอร์ (**Compounding Error**) จนโมเดลพ่นคำซ้ำไม่รู้เรื่อง
- **ทางออกด้วย `QAT` (แนวทาง BitNet) + บีบอัด End-to-End:** PrismML ใช้ **Quantization-Aware Training (QAT)** ฝึกให้โมเดลจำลองการปัดเศษทุกครั้งที่ Forward Pass ร่วมกับการกลั่นความรู้จากโมเดลแม่ `Qwen 27B` และบีบอัดทุกส่วนแบบ End-to-End **รวมถึง `LM Head`**

### ตารางเปรียบเทียบ 2 รุ่นหลัก: เลือกรุ่นไหนให้ตรงงาน?
| คุณสมบัติ | `Bonsai 27B (1-Bit)` | `Ternary Bonsai 2.5 27B` *(แนะนำสำหรับงาน Agent)* |
| :--- | :--- | :--- |
| **รูปแบบค่า Weight** | Binary 2 สถานะ (`-1, +1`) + Scale (`1.125 bits`) | Ternary 3 สถานะ (`-1, 0, +1`) + Scale (`1.76 bits`) |
| **ขนาดไฟล์** | **`3.9 GB`** (`Q1_0` — ต้องใช้ Fork ของ PrismML) | **`5.9 GB`** (`PTQ1_0`) / `~7.6 GB` (`Q2_0` — ใช้ `llama.cpp` หลัก `b11556+` ได้เลย!) |
| **ความแม่นยำ Tool Calling** | ดรอปลง ~17.5% และอาจวนลูปในโจทย์ยาวซับซ้อน | **คืนความแม่นยำระดับเทียบเท่า FP16 (~77.2 vs 77.7)** จบงานแก้โค้ดไวขึ้น 51% |
| **อุปกรณ์ที่เหมาะสม** | สมาร์ทโฟน (**iPhone 17 Pro** / มือถือ RAM จำกัด) | **Mac / PC (RAM 8–16 GB+)** ต่อกับ **Hermes, Claude Code, Cline, MCP** |

---

## 2. วิธีเปิดรัน `llama-server` พร้อมรองรับรูปภาพ (`Vision`) + `Tool Calling` + ค่า Sampler ที่ดีที่สุด

> ⚠️ **ห้ามตั้ง `temperature = 0` (Greedy Decoding) กับโมเดล 1-bit/Ternary เด็ดขาด** เพราะจะทำให้ติดลูปคำซ้ำ!

```bash
# 1. ดาวน์โหลดโมเดล Ternary 2.5 27B พร้อมตัวอ่านภาพ Vision Projector (mmproj)
pip install -U "huggingface_hub[cli]" openai
hf download prism-ml/Ternary-Bonsai-2.5-27B-GGUF --include "*Q2_0*.gguf" "*mmproj*.gguf" --local-dir ./models/bonsai-2.5-27b

# 2. เปิด OpenAI-compatible Server (--mmproj สำหรับอ่านภาพ และ --jinja จำเป็นสำหรับแปลง Tool Calls!)
llama-server \
  -m ./models/bonsai-2.5-27b/Ternary-Bonsai-2.5-27B-Q2_0.gguf \
  --mmproj ./models/bonsai-2.5-27b/mmproj-Ternary-Bonsai-2.5-27B-Q8_0.gguf \
  --jinja -ngl 99 -fa on -c 16384 -ctk q8_0 -ctv q8_0 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.05 \
  --host 127.0.0.1 --port 8080
```
- **เชื่อมต่อกับ Hermes / Cline / Claude Code:** ชี้ Custom OpenAI Base URL ไปที่ `http://127.0.0.1:8080/v1` ได้ทันที

---

## 3. โค้ด Python ตัวเต็ม: Streaming Multi-Turn Tool-Calling Agent (`bonsai_streaming_agent.py`)

รองรับการสตรีมสดแยก 3 ช่องสัญญาณของ `llama-server` อย่างสมบูรณ์ ได้แก่ `delta.reasoning_content` (`<think>`), `delta.content`, และการประกอบร่าง `delta.tool_calls` ตาม `index` พร้อมป้องกัน `tool_call_id` ชนกันเมื่อโมเดลเรียกหลายฟังก์ชันพร้อมกัน:

```python
import json, os, platform, shutil, uuid
from typing import Any, Callable
from openai import OpenAI

client = OpenAI(base_url="http://127.0.0.1:8080/v1", api_key="local-no-key-needed")

def get_disk_usage(path: str = "/") -> dict[str, Any]:
    total, used, free = shutil.disk_usage(path)
    gb = 1024**3
    return {"path": os.path.abspath(path), "total_gb": round(total / gb, 2), "free_gb": round(free / gb, 2)}

def list_directory(path: str = ".") -> dict[str, Any]:
    target = os.path.expanduser(path)
    if not os.path.exists(target):
        raise FileNotFoundError(f"Path does not exist: {target}")
    return {"path": os.path.abspath(target), "entries": sorted(os.listdir(target))[:50]}

TOOL_REGISTRY: dict[str, Callable[..., Any]] = {
    "get_disk_usage": get_disk_usage,
    "list_directory": list_directory,
}

TOOLS_SCHEMA = [
    {
        "type": "function",
        "function": {
            "name": "get_disk_usage",
            "description": "Check total and free disk space in GB for a path.",
            "parameters": {"type": "object", "properties": {"path": {"type": "string"}}, "required": ["path"]},
        },
    },
    {
        "type": "function",
        "function": {
            "name": "list_directory",
            "description": "List files inside a local directory.",
            "parameters": {"type": "object", "properties": {"path": {"type": "string"}}, "required": ["path"]},
        },
    },
]

def execute_tool_call(fn_name: str, raw_args: str) -> str:
    if fn_name not in TOOL_REGISTRY:
        return json.dumps({"error": f"Unknown tool '{fn_name}'."})
    try:
        return json.dumps(TOOL_REGISTRY[fn_name](**json.loads(raw_args or "{}")))
    except Exception as exc:
        return json.dumps({"error": f"{type(exc).__name__}: {exc}"})

def stream_turn(messages: list[dict[str, Any]], show_thinking: bool = True) -> dict[str, Any]:
    stream = client.chat.completions.create(
        model="bonsai-27b",
        messages=messages,
        tools=TOOLS_SCHEMA,
        tool_choice="auto",
        stream=True,
        temperature=1.0,
        top_p=0.95,
        extra_body={
            "top_k": 20,
            "min_p": 0.05,
            "chat_template_kwargs": {"reasoning_effort": "medium"}, # ลดเวลารอคิดจาก xhigh ลงโดยความแม่นยำยังสูง
        },
    )
    reasoning_chunks, content_chunks = [], []
    tool_calls_by_index: dict[int, dict[str, Any]] = {}
    seen_ids: set[str] = set()
    in_thinking = False

    for chunk in stream:
        if not chunk.choices:
            continue
        delta = chunk.choices[0].delta

        reasoning_piece = getattr(delta, "reasoning_content", None)
        if reasoning_piece:
            if show_thinking and not in_thinking:
                print("<think>\n", end="", flush=True)
                in_thinking = True
            if show_thinking:
                print(reasoning_piece, end="", flush=True)
            reasoning_chunks.append(reasoning_piece)

        if delta.content:
            if in_thinking:
                print("\n</think>\n", end="", flush=True)
                in_thinking = False
            print(delta.content, end="", flush=True)
            content_chunks.append(delta.content)

        if delta.tool_calls:
            if in_thinking:
                print("\n</think>\n", end="", flush=True)
                in_thinking = False
            for tc_delta in delta.tool_calls:
                idx = tc_delta.index
                if idx not in tool_calls_by_index:
                    call_id = tc_delta.id or f"call_{uuid.uuid4().hex[:12]}"
                    if call_id in seen_ids:
                        call_id = f"{call_id}_{idx}"
                    seen_ids.add(call_id)
                    tool_calls_by_index[idx] = {"id": call_id, "type": "function", "function": {"name": "", "arguments": ""}}
                if tc_delta.function:
                    if tc_delta.function.name:
                        tool_calls_by_index[idx]["function"]["name"] += tc_delta.function.name
                    if tc_delta.function.arguments:
                        tool_calls_by_index[idx]["function"]["arguments"] += tc_delta.function.arguments

    print()
    msg: dict[str, Any] = {"role": "assistant"}
    if reasoning_chunks:
        msg["reasoning_content"] = "".join(reasoning_chunks)
    if content_chunks:
        msg["content"] = "".join(content_chunks)
    if tool_calls_by_index:
        msg.setdefault("content", None)
        msg["tool_calls"] = [tool_calls_by_index[i] for i in sorted(tool_calls_by_index.keys())]
    return msg

def run_streaming_agent(messages: list[dict[str, Any]], max_rounds: int = 8) -> str:
    for _ in range(max_rounds):
        assistant_msg = stream_turn(messages)
        messages.append(assistant_msg)
        if not assistant_msg.get("tool_calls"):
            return assistant_msg.get("content") or ""
        for tc in assistant_msg["tool_calls"]:
            out = execute_tool_call(tc["function"]["name"], tc["function"]["arguments"])
            messages.append({"role": "tool", "tool_call_id": tc["id"], "content": out})
    raise RuntimeError("Exceeded max_rounds")
```
