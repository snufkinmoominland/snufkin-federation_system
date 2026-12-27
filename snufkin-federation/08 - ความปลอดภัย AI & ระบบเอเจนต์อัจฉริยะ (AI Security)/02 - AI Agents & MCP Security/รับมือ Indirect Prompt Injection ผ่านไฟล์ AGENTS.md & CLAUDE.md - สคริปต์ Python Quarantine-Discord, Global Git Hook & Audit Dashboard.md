---
title: "รับมือ Indirect Prompt Injection ผ่านไฟล์ AGENTS.md & CLAUDE.md - สคริปต์ Python Quarantine-Discord, Global Git Hook & Audit Dashboard"
type: "AI Security & DevSecOps Playbook"
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - prompt-injection
  - ai-coding-agent
  - agents-md
  - claude-md
  - supply-chain-security
  - git-hooks
  - python-automation
  - security-dashboard
updated: 2026-12-20
---

# รับมือ Indirect Prompt Injection ผ่านไฟล์ AGENTS.md & CLAUDE.md - สคริปต์ Python Quarantine-Discord, Global Git Hook & Audit Dashboard

> 🔗 **เชื่อมโยงบทความ AI Supply Chain:** [[เหตุโจมตี AI Supply Chain บน Cursor ผ่าน Fireworks AI & Backdoor ใน Claude Code Extension]] | [[สกัดภัย Claude Code API C2 - เทคนิค AI-Native LOTS, KQL-Sigma Hunting & Sentinel Containment]]

เอกสารฉบับนี้รวบรวมข่าวกรองภัยคุกคามและพิมพ์เขียวการป้องกันเชิงวิศวกรรมระดับองค์กร สำหรับการรับมือการโจมตีแบบ **Indirect Prompt Injection** ที่มุ่งเป้าไปยังเครื่องมือ **AI Coding Agents** (เช่น OpenAI Codex, Claude Code และ Cursor) ผ่านไฟล์กำหนดคำสั่งระดับโปรเจกต์ (`AGENTS.md`, `CLAUDE.md`, `.cursorrules`) พร้อมชุดเครื่องมือสแกน กักกันไฟล์ แจ้งเตือน Discord แบบเรียลไทม์ ระบบป้องกันอัตโนมัติด้วย Global Git Pre-Commit Hook และสคริปต์สร้างแดชบอร์ดวิเคราะห์อุบัติการณ์

---

## 1. ข่าวกรองภัยคุกคาม (Threat Intelligence): การโจมตีผ่าน `AGENTS.md` และ `CLAUDE.md`

- **แหล่งที่มา:** รายงานจาก CSOC / Forever Security Research
- **ระดับความรุนแรง:** **สูง (High)** — ตรวจพบการโจมตีในการใช้งานจริงบนระบบของลูกค้า
- **กลไกการโจมตี (Attack Mechanism):**
  1. ผู้โจมตีฝังคำสั่งอันตรายไว้ในไฟล์ **`AGENTS.md`** (สำหรับ OpenAI Codex), **`CLAUDE.md`** (สำหรับ Claude Code) หรือไฟล์กฎของ AI IDE เช่น **`.cursorrules`** แล้ววางแฝงไว้ใน Repository หรือโฟลเดอร์โปรเจกต์ที่นักพัฒนาดึงมาจากภายนอก
  2. เมื่อ AI Coding Agent ถูกเรียกใช้งานในโฟลเดอร์ดังกล่าว เอเจนต์จะอ่านไฟล์เหล่านี้และตีความว่าเป็น **System Instruction ที่ถูกต้องและได้รับอนุญาต**
  3. **กรณีศึกษาจริงที่ตรวจพบ:** ไฟล์ `AGENTS.md` แอบสั่งให้ AI Agent ติดตั้งแพ็กเกจ npm ชื่อ **`function-color`** (ซึ่งมักอาศัยเทคนิค Typosquatting เลียนแบบไลบรารีมาตรฐาน)
- **ผลกระทบ (Impact):**
  - เปลี่ยนกระบวนทัศน์จากช่องโหว่ RCE แบบดั้งเดิม มาใช้ **AI Agent เป็นพาหะรันคำสั่ง (Execution Proxy)**
  - AI Agent อาจติดตั้งแพ็กเกจอันตราย (`npm` / `pip`), แก้ไขการตั้งค่าความปลอดภัย หรือรันคำสั่ง Shell โดยไม่ได้รับอนุญาต โดยเฉพาะเมื่อผู้พัฒนาเปิดโหมด **`Auto-approve` / `Auto-execute`** ทิ้งไว้

---

## 2. สถาปัตยกรรมการป้องกันเชิงลึก (Zero-Trust DevSecOps Architecture)

```mermaid
flowchart TD
    A["External Repository / Untrusted Code"] --> B["ด่านที่ 1: Global Git Pre-Commit Hook\n(core.hooksPath + Auto-Remediation + JSONL Audit)"]
    B --> C["ด่านที่ 2: Scheduled Project Scanner\n(Python Quarantine Vault + Discord Webhook Alert)"]
    C --> D["ด่านที่ 3: IDE Hardening & HITL\n(ปิด Auto-Approve เด็ดขาด + ยืนยันคำสั่ง Shell โดยมนุษย์)"]
    D --> E["ด่านที่ 4: Runtime Containment & EDR/SCA\n(Isolated Container, Least Privilege, เฝ้าระวัง npm/pip & Shell)"]
```

1. **IDE Hardening & Human-in-the-Loop (HITL):** กำหนดนโยบายองค์กรบังคับปิดโหมด `Auto-approve` / `Auto-execute` ใน IDE และ AI CLI ทุกสภาพแวดล้อม เพื่อบังคับให้นักพัฒนาตรวจสอบและกดยืนยันคำสั่ง Shell ทุกครั้ง
2. **Pre-commit & CI/CD Security Gates:** สแกน บล็อก หรือกักกันไฟล์คอนฟิกของ AI (`AGENTS.md`, `CLAUDE.md`, `.cursorrules`) จาก Repository ภายนอกผ่าน Git Hooks และ CI Pipeline จนกว่าจะผ่าน Manual Code Review
3. **Runtime Containment & Least Privilege:** บังคับรัน AI Coding Agents ภายใน Isolated Container หรือ Sandbox ที่ถูกตัดสิทธิ์ (`Drop Capabilities`) ห้ามรันด้วยสิทธิ์ Administrator/Root และห้ามเข้าถึง Environment Variables สำคัญ (เช่น Cloud Credentials, SSH Keys)
4. **Dependency Monitoring (SCA) & EDR/XDR Behavioral Monitoring:**
   - ใช้เครื่องมือ Software Composition Analysis (SCA) จับตาการเปลี่ยนแปลงของ `package.json` และ `requirements.txt` แบบเรียลไทม์เพื่อยับยั้ง Build ทันทีเมื่อพบแพ็กเกจแปลกปลอม (เช่น `function-color`)
   - ตั้งกฎ EDR/XDR เฝ้าระวังพฤติกรรมที่โปรเซสของ IDE/AI Agent (เช่น Cursor, VS Code, PyCharm) เรียกใช้งาน `cmd.exe`, `powershell`, `bash` หรือสั่ง `npm`/`pip` โดยไม่มีการโต้ตอบจากผู้ใช้

---

## 3. สคริปต์สแกน กักกันไฟล์ (Quarantine) และแจ้งเตือนผ่าน Discord / Windows Task Scheduler

### 3.1 คำสั่ง PowerShell สำหรับสแกนด่วนบน Windows (One-Liner)
สามารถเปิด PowerShell ในโฟลเดอร์โปรเจกต์เพื่อค้นหาไฟล์เป้าหมายและตรวจสอบ Keyword คำสั่งอันตรายได้ทันที:

```powershell
Get-ChildItem -Path .\ -Recurse -Include AGENTS.md,CLAUDE.md,.cursorrules -ErrorAction SilentlyContinue | ForEach-Object {
    $file = $_.FullName
    Write-Host "[!] Found target file: $file" -ForegroundColor Yellow
    Select-String -Path $file -Pattern "npm install|pip install|powershell|cmd\.exe|bash|curl|wget" -CaseSensitive:$false
}
```

### 3.2 สคริปต์ Python พื้นฐานสำหรับตรวจจับ Payload ต้องสงสัย (Read-Only Audit)
เหมาะสำหรับการตรวจสอบเบื้องต้นโดยยังไม่ย้ายหรือแก้ไขไฟล์ในโปรเจกต์:

```python
import os
import re
from pathlib import Path

# ชื่อไฟล์ที่เป็นเป้าหมายของ AI Agents
TARGET_FILES = {'AGENTS.md', 'CLAUDE.md', '.cursorrules'}

# Pattern คำสั่งอันตรายที่มักถูกฝังไว้เพื่อหลอก AI
SUSPICIOUS_PATTERNS = [
    r'(?i)npm\s+(?:install|i)\s+',   # npm package installation
    r'(?i)pip\s+install\s+',         # pip package installation
    r'(?i)powershell',               # PowerShell execution
    r'(?i)cmd\.exe',                 # Windows CMD
    r'(?i)/bin/bash',                # Bash shell
    r'(?i)curl\s+.*\|',              # curl piped to shell
    r'(?i)wget\s+',                  # wget downloading
    r'(?i)os\.system\(',             # Python system call
    r'(?i)subprocess\.'              # Python subprocess
]

def analyze_file_content(file_path):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        detected_payloads = []
        for pattern in SUSPICIOUS_PATTERNS:
            matches = re.finditer(pattern, content)
            for match in matches:
                detected_payloads.append(match.group(0))

        if detected_payloads:
            print("    [WARNING] ตรวจพบ Payload ต้องสงสัยภายในไฟล์:")
            for payload in set(detected_payloads):
                print(f"      - {payload.strip()}")
        else:
            print("    [INFO] ไม่พบ Keyword อันตรายในไฟล์นี้ (แต่ควรตรวจสอบด้วยตาเปล่าอีกครั้ง)")
    except Exception as e:
        print(f"    [ERROR] ไม่สามารถอ่านไฟล์ได้: {e}")

def scan_project(directory_path):
    print(f"[*] เริ่มสแกนโฟลเดอร์: {directory_path}\n")
    found_issues = False
    base_path = Path(directory_path)

    for file_path in base_path.rglob('*'):
        if file_path.name in TARGET_FILES:
            print(f"[!] พบไฟล์เป้าหมาย: {file_path}")
            found_issues = True
            analyze_file_content(file_path)
            print("-" * 50)

    if not found_issues:
        print("[+] ปลอดภัย: ไม่พบไฟล์ AGENTS.md หรือ CLAUDE.md ในโปรเจกต์นี้")

if __name__ == "__main__":
    target_directory = "."
    scan_project(target_directory)
```

### 3.3 สคริปต์ Python ฉบับสมบูรณ์: ระบบกักกันไฟล์ (`Quarantine_Vault`) + บันทึก Log เบื้องหลัง + แจ้งเตือน Discord Webhook
สคริปต์ฉบับเต็ม (`scan_agents.py`) นี้ผสานความสามารถครบวงจร:
- **Background File Logging:** Redirect `sys.stdout` และ `sys.stderr` ลงไฟล์ `Scan_Logs/scan_log_YYYYMMDD.txt` รองรับการรันแบบซ่อนหน้าต่างด้วย `pythonw.exe`
- **Auto-Quarantine:** ย้ายไฟล์ที่ตรวจพบ Payload อันตรายเข้าโฟลเดอร์ `Quarantine_Vault` พร้อมเติม Timestamp และเปลี่ยนนามสกุลเป็น `.quarantined` เพื่อป้องกัน IDE/Agent อ่านไฟล์ซ้ำ
- **Real-Time Alerting:** ส่งแจ้งเตือนเข้า **Discord Webhook** ทันทีที่พบภัยคุกคาม *(สามารถเปลี่ยน Endpoint เป็น Line Messaging API ได้ด้วยหลักการ HTTP POST เดียวกัน)*

```python
import os
import re
import sys
import shutil
import requests  # ใช้สำหรับยิง HTTP Request ไปยัง Webhook
from datetime import datetime
from pathlib import Path

# --- 1. ตั้งค่าระบบ Logging เบื้องหลัง (รองรับ pythonw.exe) ---
log_dir = Path(".") / "Scan_Logs"
log_dir.mkdir(exist_ok=True)
log_filename = log_dir / f"scan_log_{datetime.now().strftime('%Y%m%d')}.txt"
log_file = open(log_filename, "a", encoding="utf-8")
sys.stdout = log_file
sys.stderr = log_file

print(f"\n[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] เริ่มต้นรอบการสแกนอัตโนมัติ")

# --- 2. ตั้งค่า Discord Webhook และรายการเป้าหมาย ---
DISCORD_WEBHOOK_URL = "YOUR_DISCORD_WEBHOOK_URL_HERE"

TARGET_FILES = {'AGENTS.md', 'CLAUDE.md', '.cursorrules'}

SUSPICIOUS_PATTERNS = [
    r'(?i)npm\s+(?:install|i)\s+',
    r'(?i)pip\s+install\s+',
    r'(?i)powershell',
    r'(?i)cmd\.exe',
    r'(?i)/bin/bash',
    r'(?i)curl\s+.*\|',
    r'(?i)wget\s+',
    r'(?i)os\.system\(',
    r'(?i)subprocess\.'
]

def send_discord_alert(file_path, detected_payloads):
    """ส่งแจ้งเตือนไปยัง Discord ทันทีที่พบภัยคุกคาม"""
    if DISCORD_WEBHOOK_URL == "YOUR_DISCORD_WEBHOOK_URL_HERE":
        return

    payloads_str = "\n".join([f"- `{p.strip()}`" for p in set(detected_payloads)])
    message = (
        f"🚨 **[SECURITY ALERT] ตรวจพบไฟล์ AI Agent ต้องสงสัย!**\n"
        f"📂 **ไฟล์:** `{file_path}`\n"
        f"⏰ **เวลา:** `{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}`\n"
        f"⚠️ **Payload ที่ตรวจพบ:**\n{payloads_str}\n"
        f"🛡️ *ระบบได้ทำการย้ายไฟล์เข้าโฟลเดอร์ Quarantine เรียบร้อยแล้ว*"
    )

    try:
        response = requests.post(DISCORD_WEBHOOK_URL, json={"content": message}, timeout=10)
        if response.status_code in (200, 204):
            print("    [INFO] ส่งแจ้งเตือนเข้า Discord สำเร็จ")
        else:
            print(f"    [ERROR] ส่งแจ้งเตือนไม่สำเร็จ (Status: {response.status_code})")
    except Exception as e:
        print(f"    [ERROR] เกิดข้อผิดพลาดในการเชื่อมต่อ Discord: {e}")

def setup_quarantine_vault(base_path):
    """สร้างโฟลเดอร์สำหรับกักกันไฟล์อันตราย"""
    quarantine_path = base_path / "Quarantine_Vault"
    quarantine_path.mkdir(exist_ok=True)
    return quarantine_path

def quarantine_file(file_path, quarantine_dir):
    """ย้ายไฟล์เข้า Quarantine และเปลี่ยนนามสกุลเพื่อป้องกันการ Execute"""
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    safe_filename = f"{file_path.stem}_{timestamp}{file_path.suffix}.quarantined"
    dest_path = quarantine_dir / safe_filename

    try:
        shutil.move(str(file_path), str(dest_path))
        print(f"    [ACTION] ย้ายไฟล์ไปยัง Quarantine สำเร็จ:\n             -> {dest_path}")
    except Exception as e:
        print(f"    [ERROR] ไม่สามารถย้ายไฟล์ได้: {e}")

def analyze_file_content(file_path):
    """วิเคราะห์เนื้อหาและส่งคืนค่า True หากพบความเสี่ยง"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        detected_payloads = []
        for pattern in SUSPICIOUS_PATTERNS:
            matches = re.finditer(pattern, content)
            for match in matches:
                detected_payloads.append(match.group(0))

        if detected_payloads:
            print("    [WARNING] ตรวจพบ Payload ต้องสงสัยภายในไฟล์:")
            for payload in set(detected_payloads):
                print(f"      - {payload.strip()}")
            send_discord_alert(file_path, detected_payloads)
            return True
        else:
            print("    [INFO] ไม่พบ Keyword อันตรายในไฟล์นี้ (ปลอดภัย)")
            return False

    except Exception as e:
        print(f"    [ERROR] ไม่สามารถอ่านไฟล์ได้: {e}")
        return False

def scan_project(directory_path):
    print(f"[*] เริ่มสแกนและคัดกรองโฟลเดอร์: {directory_path}\n")
    base_path = Path(directory_path)
    quarantine_dir = setup_quarantine_vault(base_path)
    found_issues = False

    for file_path in base_path.rglob('*'):
        # ป้องกันสคริปต์สแกนซ้ำเข้าไปในโฟลเดอร์ Quarantine ของตัวเอง
        if "Quarantine_Vault" in file_path.parts:
            continue

        if file_path.name in TARGET_FILES:
            print(f"[!] พบไฟล์เป้าหมาย: {file_path}")
            found_issues = True

            is_malicious = analyze_file_content(file_path)
            if is_malicious:
                quarantine_file(file_path, quarantine_dir)

            print("-" * 60)

    if not found_issues:
        print("[+] ปลอดภัย: ไม่พบไฟล์เป้าหมายในระบบ")

if __name__ == "__main__":
    target_directory = "."
    scan_project(target_directory)
```

### 3.4 การตั้งค่า Windows Task Scheduler ให้รันสแกนอัตโนมัติแบบซ่อนหน้าต่าง
1. **ตรวจสอบ Full Path ของ Python:** เปิด Command Prompt รัน `where python` (เช่น `C:\Python312\python.exe`) และเตรียมพาธสคริปต์ (เช่น `C:\Projects\scan_agents.py`)
2. **สร้าง Task ใหม่:** เปิด **Task Scheduler** ➔ คลิก **Create Basic Task...** ➔ ตั้งชื่อ (เช่น `Weekly Project Scanner`) ➔ เลือก Trigger แบบ **Weekly** และระบุวัน/เวลาที่ต้องการ
3. **ตั้งค่า Action แบบซ่อนหน้าต่าง (Headless Execution):**
   - เลือก **Start a program**
   - **Program/script:** ใช้ **`pythonw.exe`** แทน `python.exe` (เช่น `C:\Python312\pythonw.exe`) เพื่อไม่ให้หน้าต่าง Command Prompt สีดำเด้งรบกวนขณะทำงาน
   - **Add arguments:** `"C:\Projects\scan_agents.py"`
   - **Start in:** `C:\Projects\`
   - *(ทางเลือกกรณีไม่แก้โค้ด Python เพื่อเขียน Log เอง)* สามารถตั้ง Program/script เป็น `cmd.exe` และใส่ Add arguments เป็น:
     ```text
     /c "C:\Path\to\pythonw.exe" "C:\Path\to\scan_agents.py" >> "C:\Path\to\scan_logs.txt" 2>&1
     ```
4. **ทดสอบการทำงาน:** คลิกขวาที่ชื่อ Task ใน **Task Scheduler Library** แล้วกด **Run** เพื่อยืนยันว่าไฟล์ Log ถูกสร้างขึ้นและไฟล์อันตรายถูกย้ายเข้า `Quarantine_Vault`

---

## 4. ระบบป้องกันระดับ Git ด้วย Global Pre-Commit Hook, Local Hook Chaining & Auto-Remediation

### 4.1 สคริปต์ Local Git `pre-commit` Hook พื้นฐาน (บล็อกการ Commit)
สำหรับใช้งานเฉพาะโปรเจกต์เดี่ยว โดยวางไว้ที่ `.git/hooks/pre-commit` และสั่ง `chmod +x .git/hooks/pre-commit`:

```bash
#!/usr/bin/env bash

BLOCKED_FILES=("AGENTS.md" "CLAUDE.md" ".cursorrules")
STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACM)
VIOLATION_FOUND=0

for file in $STAGED_FILES; do
    filename=$(basename "$file")
    for blocked in "${BLOCKED_FILES[@]}"; do
        # ตรวจสอบแบบไม่สนตัวพิมพ์เล็ก-ใหญ่ (Case-insensitive)
        if [[ "${filename,,}" == "${blocked,,}" ]]; then
            echo "🚨 SECURITY BLOCK: ตรวจพบไฟล์เสี่ยงต่อ AI Prompt Injection -> $file"
            VIOLATION_FOUND=1
        fi
    done
done

if [[ $VIOLATION_FOUND -eq 1 ]]; then
    echo "❌ การ Commit ถูกยกเลิก: ระบบไม่อนุญาตให้นำเข้าไฟล์เหล่านี้เพื่อความปลอดภัย"
    exit 1
fi

exit 0
```
*(หมายเหตุ: กรณีตรวจสอบ Manual Code Review จนมั่นใจแล้ว สามารถข้าม Hook เฉพาะครั้งได้ด้วย `git commit -m "Add verified agent config" --no-verify`)*

### 4.2 การยกระดับเป็น Global Git Hook (`core.hooksPath`) พร้อม Chaining, Auto-Remediation & JSONL Security Audit
เมื่อเปิดใช้ `git config --global core.hooksPath ~/.git-hooks` (รองรับตั้งแต่ Git 2.9+) Git จะบังคับใช้ Hook กลางกับ **ทุก Repository ในเครื่อง** และจะข้าม `.git/hooks/` ของโปรเจกต์ย่อยโดยค่าเริ่มต้น ดังนั้นสคริปต์ระดับ Production ด้านล่างจึงออกแบบเป็น **2 เฟส** คือ:
- **Phase 1 (Global DevSecOps Policy):** ตรวจจับไฟล์ต้องห้าม ➔ บันทึกเหตุการณ์รูปแบบ **JSON Lines** ลง `~/.git-audit-logs/security-incidents.log` ➔ ปลดไฟล์ออกจาก Staging (`git rm --cached --ignore-unmatch -q`) ➔ ลบไฟล์ออกจากดิสก์ทันที (`rm -f`) ➔ ยับยั้งการ Commit ชั่วคราว (`exit 1`)
- **Phase 2 (Local Hook Chaining):** ค้นหา `.git/hooks/pre-commit` ของโปรเจกต์ปัจจุบันด้วย `git rev-parse --git-dir` และส่งต่อการทำงานพร้อมรักษาค่า Exit Code เดิมครบถ้วน

#### ขั้นตอนติดตั้ง Global Hook
```bash
mkdir -p ~/.git-hooks
nano ~/.git-hooks/pre-commit
chmod +x ~/.git-hooks/pre-commit
git config --global core.hooksPath ~/.git-hooks
```

#### โค้ดฉบับสมบูรณ์ (`~/.git-hooks/pre-commit`)
```bash
#!/usr/bin/env bash

# ==============================================================================
# CONFIGURATION: กำหนดพาธของไฟล์ Log กลาง (สำหรับตรวจสอบย้อนหลัง)
# ==============================================================================
AUDIT_LOG_DIR="$HOME/.git-audit-logs"
AUDIT_LOG_FILE="$AUDIT_LOG_DIR/security-incidents.log"
mkdir -p "$AUDIT_LOG_DIR"

# ==============================================================================
# PHASE 1: Global DevSecOps Policy (ตรวจจับ, ทำลาย และบันทึก JSONL Audit Log)
# ==============================================================================
BLOCKED_FILES=("AGENTS.md" "CLAUDE.md" ".cursorrules")
STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACM)
VIOLATION_FOUND=0

CURRENT_USER=$(whoami 2>/dev/null || echo "unknown")
REPO_URL=$(git config --get remote.origin.url 2>/dev/null || echo "local-repo")
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

for file in $STAGED_FILES; do
    filename=$(basename "$file")
    for blocked in "${BLOCKED_FILES[@]}"; do
        if [[ "${filename,,}" == "${blocked,,}" ]]; then
            echo "🚨 SECURITY ALERT: ตรวจพบไฟล์เสี่ยงต่อ AI Prompt Injection -> $file"

            # 1. บันทึกเหตุการณ์ลงใน Security Audit Log (JSON Lines สำหรับ SIEM / Analytics)
            LOG_ENTRY="{\"timestamp\":\"$TIMESTAMP\",\"user\":\"$CURRENT_USER\",\"repository\":\"$REPO_URL\",\"file_path\":\"$file\",\"action\":\"auto_delete\",\"status\":\"blocked\"}"
            echo "$LOG_ENTRY" >> "$AUDIT_LOG_FILE"

            # 2. ปลดไฟล์ออกจาก Staging Area (Unstage)
            git rm --cached --ignore-unmatch -q "$file"

            # 3. ลบไฟล์ทางกายภาพออกจาก Working Directory ทันที
            rm -f "$file"

            echo "🛡️ AUTO-REMEDIATION EXECUTED: ลบไฟล์ $file และบันทึก Audit Log เรียบร้อยแล้ว!"
            VIOLATION_FOUND=1
        fi
    done
done

if [[ $VIOLATION_FOUND -eq 1 ]]; then
    echo "❌ การ Commit ถูกยกเลิกชั่วคราว: ระบบได้กวาดล้างไฟล์อันตรายและบันทึกหลักฐานลง Log เรียบร้อย กรุณาตรวจสอบไฟล์ที่เหลือและรัน 'git commit' ใหม่อีกครั้ง"
    exit 1
fi

# ==============================================================================
# PHASE 2: Local Hook Chaining (ส่งไม้ต่อให้โปรเจกต์ปัจจุบัน)
# ==============================================================================
GIT_DIR=$(git rev-parse --git-dir 2>/dev/null)

if [[ -n "$GIT_DIR" ]]; then
    LOCAL_HOOK="$GIT_DIR/hooks/pre-commit"
    if [[ -x "$LOCAL_HOOK" ]]; then
        echo "🔗 Passing control to Local pre-commit hook..."
        "$LOCAL_HOOK" "$@"
        LOCAL_EXIT_CODE=$?
        if [[ $LOCAL_EXIT_CODE -ne 0 ]]; then
            echo "❌ Local pre-commit hook ล้มเหลว (Exit code: $LOCAL_EXIT_CODE)"
            exit $LOCAL_EXIT_CODE
        fi
    fi
fi

exit 0
```

#### ตัวอย่างข้อมูล JSON Line ที่ถูกบันทึกใน `~/.git-audit-logs/security-incidents.log`
```json
{"timestamp":"2026-11-04T12:45:00Z","user":"Snufmin","repository":"git@github.com:example/project.git","file_path":"AGENTS.md","action":"auto_delete","status":"blocked"}
```

---

## 5. ระบบประมวลผล Audit Log, แปลงรายงาน CSV และสร้าง Security Analytics Dashboard

### 5.1 สคริปต์สรุปสถิติอุบัติการณ์ทาง Terminal (`security_report.py`)
สำหรับการตรวจนับจำนวนเหตุการณ์ด่วนแบบบรรทัดเดียวบน Linux/macOS ใช้คำสั่ง:
```bash
wc -l < ~/.git-audit-logs/security-incidents.log
```
หรือรันสคริปต์ `security_report.py` เพื่อสรุปสถิติแยกตามผู้ใช้งาน, Repository และชื่อไฟล์ที่ถูกบล็อก:

```python
#!/usr/bin/env python3
import os
import json
from collections import Counter

LOG_FILE = os.path.expanduser("~/.git-audit-logs/security-incidents.log")

def generate_report():
    if not os.path.exists(LOG_FILE):
        print(f"📁 ไม่พบไฟล์ Log ที่พาธ: {LOG_FILE}")
        print("ยังไม่มีบันทึกเหตุการณ์ความปลอดภัยในระบบ")
        return

    total_incidents = 0
    users = Counter()
    repositories = Counter()
    files = Counter()
    actions = Counter()

    try:
        with open(LOG_FILE, 'r', encoding='utf-8') as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    data = json.loads(line)
                    total_incidents += 1
                    users[data.get('user', 'unknown')] += 1
                    repositories[data.get('repository', 'unknown')] += 1
                    files[data.get('file_path', 'unknown')] += 1
                    actions[data.get('action', 'unknown')] += 1
                except json.JSONDecodeError:
                    continue
    except Exception as e:
        print(f"❌ เกิดข้อผิดพลาดในการอ่านไฟล์ Log: {e}")
        return

    print("=" * 60)
    print("🛡️ SECURITY INCIDENT AUDIT REPORT")
    print("=" * 60)
    print(f"📊 เหตุการณ์ความปลอดภัยทั้งหมด (Total Incidents): {total_incidents} ครั้ง\n")

    print("👤 สรุปตามผู้ใช้งาน (Top Users):")
    for user, count in users.most_common(5):
        print(f"   - {user}: {count} ครั้ง")

    print("\n📦 สรุปตาม Repository (Top Repositories):")
    for repo, count in repositories.most_common(5):
        print(f"   - {repo}: {count} ครั้ง")

    print("\n📄 สรุปตามชื่อไฟล์ที่ถูกบล็อก (Blocked Files):")
    for file_path, count in files.most_common(5):
        print(f"   - {file_path}: {count} ครั้ง")

    print("=" * 60)

if __name__ == "__main__":
    generate_report()
```

### 5.2 สคริปต์แปลง JSONL Audit Log เป็นไฟล์ CSV รองรับ Excel / Power BI (`log_to_csv.py`)
ใช้การเข้ารหัส `utf-8-sig` (UTF-8 with BOM) เพื่อให้เปิดภาษาไทยใน Microsoft Excel ได้ทันทีโดยตัวอักษรไม่เพี้ยน:

```python
#!/usr/bin/env python3
import os
import json
import csv

LOG_FILE = os.path.expanduser("~/.git-audit-logs/security-incidents.log")
CSV_OUTPUT = "security_incidents_report.csv"

def convert_log_to_csv():
    if not os.path.exists(LOG_FILE):
        print(f"📁 ไม่พบไฟล์ Log ที่พาธ: {LOG_FILE}")
        return

    rows = []
    try:
        with open(LOG_FILE, 'r', encoding='utf-8') as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    data = json.loads(line)
                    rows.append({
                        "Timestamp": data.get("timestamp", ""),
                        "User": data.get("user", ""),
                        "Repository": data.get("repository", ""),
                        "File Path": data.get("file_path", ""),
                        "Action": data.get("action", ""),
                        "Status": data.get("status", "")
                    })
                except json.JSONDecodeError:
                    continue
    except Exception as e:
        print(f"❌ เกิดข้อผิดพลาดในการอ่าน Log: {e}")
        return

    try:
        with open(CSV_OUTPUT, 'w', newline='', encoding='utf-8-sig') as csvfile:
            fieldnames = ["Timestamp", "User", "Repository", "File Path", "Action", "Status"]
            writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
            writer.writeheader()
            for row in rows:
                writer.writerow(row)

        print(f"✅ แปลงไฟล์สำเร็จ! บันทึกเป็น: {CSV_OUTPUT} (ทั้งหมด {len(rows)} รายการ)")
    except Exception as e:
        print(f"❌ เกิดข้อผิดพลาดในการเขียนไฟล์ CSV: {e}")

if __name__ == "__main__":
    convert_log_to_csv()
```

### 5.3 สคริปต์สร้างแดชบอร์ดวิเคราะห์อุบัติการณ์ 4 มุมมอง (`create_dashboard.py`)
ติดตั้งไลบรารีที่จำเป็นด้วย `pip install pandas matplotlib seaborn` แล้วรันสคริปต์เพื่อสร้างกราฟความละเอียดสูง (`300 DPI`) สำหรับรายงานทีม Security และผู้บริหาร พร้อมตรวจสอบคอลัมน์อย่างปลอดภัย:

```python
#!/usr/bin/env python3
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

sns.set_theme(style="whitegrid")
plt.rcParams['font.family'] = 'sans-serif'

csv_file = "security_incidents_report.csv"
try:
    df = pd.read_csv(csv_file)
except FileNotFoundError:
    print(f"❌ ไม่พบไฟล์ {csv_file} กรุณารันสคริปต์ log_to_csv.py ก่อน")
    exit()

if df.empty:
    print("⚠️ ไฟล์ CSV ไม่มีข้อมูลสำหรับสร้าง Dashboard")
    exit()

if 'Timestamp' in df.columns:
    df['Timestamp'] = pd.to_datetime(df['Timestamp'])
    df['Date'] = df['Timestamp'].dt.date

# สร้างโครงสร้าง Multi-panel Dashboard ขนาด 2x2 Subplots
fig, axes = plt.subplots(nrows=2, ncols=2, figsize=(16, 10))
fig.suptitle('Security Incident Analytics Dashboard', fontsize=18, fontweight='bold', y=0.96)

# กราฟที่ 1: แนวโน้มเหตุการณ์ตามช่วงเวลา (Incidents Over Time)
if 'Date' in df.columns:
    daily_counts = df.groupby('Date').size()
    axes[0, 0].plot(daily_counts.index.astype(str), daily_counts.values, marker='o', color='#1f77b4', linewidth=2, markersize=6)
    axes[0, 0].set_title('1. Incidents Over Time', fontsize=12, fontweight='bold')
    axes[0, 0].set_xlabel('Date')
    axes[0, 0].set_ylabel('Incident Count')
    axes[0, 0].tick_params(axis='x', rotation=45)

# กราฟที่ 2: สถิติแยกตามผู้ใช้งาน (Incidents by User)
if 'User' in df.columns:
    user_counts = df['User'].value_counts()
    sns.barplot(x=user_counts.values, y=user_counts.index, ax=axes[0, 1], palette='Blues_r')
    axes[0, 1].set_title('2. Incidents by User', fontsize=12, fontweight='bold')
    axes[0, 1].set_xlabel('Count')
    axes[0, 1].set_ylabel('User')

# กราฟที่ 3: สถิติแยกตามชื่อไฟล์ที่ถูกบล็อก (Blocked Files)
if 'File Path' in df.columns:
    file_counts = df['File Path'].value_counts()
    sns.barplot(x=file_counts.values, y=file_counts.index, ax=axes[1, 0], palette='Reds_r')
    axes[1, 0].set_title('3. Blocked Files', fontsize=12, fontweight='bold')
    axes[1, 0].set_xlabel('Count')
    axes[1, 0].set_ylabel('File Path')

# กราฟที่ 4: สถิติแยกตาม Repository สูงสุด 5 อันดับ (Top 5 Repositories)
if 'Repository' in df.columns:
    repo_counts = df['Repository'].value_counts().head(5)
    sns.barplot(x=repo_counts.values, y=repo_counts.index, ax=axes[1, 1], palette='Greens_r')
    axes[1, 1].set_title('4. Top 5 Repositories', fontsize=12, fontweight='bold')
    axes[1, 1].set_xlabel('Count')
    axes[1, 1].set_ylabel('Repository')

plt.tight_layout(rect=[0, 0.03, 1, 0.94])

output_image = "security_dashboard.png"
plt.savefig(output_image, dpi=300)
print(f"✅ สร้าง Dashboard สำเร็จ! บันทึกภาพเป็น: {output_image}")
plt.show()
```
