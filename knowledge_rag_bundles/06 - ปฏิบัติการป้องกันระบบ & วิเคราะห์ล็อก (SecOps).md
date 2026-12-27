# RAG Bundle: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/01 - SecOps & Incident Response/Cyber Kill Chain (7 ขั้นตอนสายบุก) vs PICERL Incident Response (6 ขั้นตอนสายป้องกัน).md | Tags: blue-team, cyber-kill-chain, incident-response, picerl, secops | โยงถึง: owasp amass - attack surface mapping & asset discovery, social-engineer toolkit (set) - phishing simulation, chisel - network pivoting & tunneling, bloodhound - active directory attack path management, master kill chain map - 13 เสาหลักของ kali linux (65 เครื่องมือ)]

# ⚔️🛡️ การจับคู่ฝั่งรุกและฝั่งรับ: Cyber Kill Chain (7 ขั้นตอน) vs PICERL Incident Response (6 ขั้นตอน)

![Cyber Kill Chain vs PICERL Incident Response](../../Clippings/cyber-kill-chain-vs-picerl-ir.jpg)

---

## 1. ฝั่งผู้โจมตี: Cyber Kill Chain (7-Stage Offensive Flow — Lockheed Martin)

1. **`01 Reconnaissance` (การลาดตระเวนเก็บข้อมูล):** สืบค้นข้อมูลองค์กร โดเมนย่อย พอร์ตที่เปิด และอีเมลพนักงาน (เช่น OWASP Amass, Nmap)
2. **`02 Weaponization` (การติดอาวุธ):** ผสมโค้ดโจมตี (Exploit) เข้ากับไฟล์แนบหรือเพย์โหลดเตรียมส่ง
3. **`03 Delivery` (การนำส่งอาวุธ):** ส่งถึงเป้าหมายผ่านอีเมล Phishing, เว็บไซต์, หรือ USB (เช่น SET)
4. **`04 Exploitation` (การเจาะใช้ช่องโหว่):** รันโค้ดโจมตีช่องโหว่ซอฟต์แวร์หรือหลอกให้ผู้ใช้เปิดทำงาน
5. **`05 Installation` (การติดตั้งฝังตัว):** ติดตั้งมัลแวร์ Backdoor หรือสร้าง Persistence เพื่อคงสิทธิ์ในระบบ
6. **`06 Command & Control - C2` (การสั่งการระยะไกล):** เปิดช่องทางติดต่อกลับหาเซิร์ฟเวอร์ผู้โจมตี หรือสร้างอุโมงค์ทะลุเครือข่ายใน (เช่น Chisel)
7. **`07 Actions on Objectives` (ปฏิบัติการตามเป้าหมายสุดท้าย):** ขโมยข้อมูลสำคัญ ยกระดับสิทธิ์ยึดโดเมน (เช่น BloodHound) หรือเข้ารหัสเรียกค่าไถ่ (Ransomware)

---

## 2. ฝั่งทีมป้องกัน: PICERL Incident Response Flow (6-Stage Defensive Flow — SANS)

| ระยะฝั่งป้องกัน (PICERL) | หน้าที่หลักของทีม SecOps / DFIR | รับมือกับช่วงใดของ Kill Chain |
| :--- | :--- | :--- |
| **`01 Preparation` (การเตรียมความพร้อม)** | จัดทำนโยบาย, Hardening, อบรมพนักงาน, เตรียม SIEM/EDR และซ้อมแผนรับมือ | ดักตั้งแต่ก่อนเกิดเหตุ (`Reconnaissance` & `Weaponization`) |
| **`02 Identification` (การตรวจจับและระบุเหตุ)** | วิเคราะห์ Alert จาก WAF/EDR/SIEM แยกแยะเหตุจริงจาก False Positive | จับสัญญาณตั้งแต่ช่วง `Delivery` จนถึง `Exploitation` |
| **`03 Containment` (การจำกัดวงความเสียหาย)** | กักกันเครื่องที่ติดเชื้อ (Network Isolation), บล็อก IP/Domain C2, ระงับบัญชีที่รั่วไหล | ตัดตอนช่วง `Exploitation` และ `Installation` ไม่ให้ลามต่อ |
| **`04 Eradication` (การถอนรากถอนโคน)** | ลบมัลแวร์ ถอด Backdoor แพตช์ช่องโหว่ต้นเหตุ และหมุนเวียนรหัสผ่าน/Secrets ใหม่ทั้งหมด | กำจัดการฝังตัวในระยะ `Installation` & `C2` |
| **`05 Recovery` (การฟื้นฟูระบบกลับสู่สภาวะปกติ)** | กู้คืนระบบจาก Clean Backup และเฝ้าระวังอย่างใกล้ชิดเพื่อยืนยันว่าผู้โจมตีไม่ย้อนกลับมาได้อีก | ฟื้นฟูจากผลกระทบช่วง `C2` & `Actions on Objectives` |
| **`06 Lessons Learned` (การถอดบทเรียน)** | สรุปรายงาน Post-Mortem ปรับปรุงกฎตรวจจับ (Sigma/YARA) และอัปเดต Playbook ให้แข็งแกร่งขึ้น | ย้อนกลับไปยกระดับขั้น `01 Preparation` รอบถัดไป |

🔗 **เชื่อมโยงแผนที่เครื่องมือ:** Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/01 - SecOps & Incident Response/Microsoft Sentinel SOAR & MDE Zero-Touch Forensics สำหรับ CI-CD Runner.md | Tags: azure-bicep, ci-cd-security, dfir, mde-live-response, microsoft-sentinel, soar | โยงถึง: ghsa-7h7w-m82c-x2xg - ช่องโหว่ rubygems yaml regexp rce & detection pack, github actions security gate - สกัดกั้น !ruby-regexp & บังคับ patched ruby runtime]

# 🛡️ Microsoft Sentinel SOAR & MDE Zero-Touch Forensics สำหรับกักกัน CI/CD Runner อัตโนมัติ

> 🔗 เชื่อมโยงกับ: GHSA-7h7w-m82c-x2xg - ช่องโหว่ RubyGems YAML Regexp RCE & Detection Pack และ GitHub Actions Security Gate - สกัดกั้น !ruby-regexp & บังคับ Patched Ruby Runtime

สถาปัตยกรรมตอบสนองอัตโนมัติ (**Automated Containment + Zero-Touch DFIR**) บน **Azure Logic Apps + Microsoft Sentinel + Microsoft Defender for Endpoint (MDE)** เมื่อตรวจพบพฤติกรรมต้องสงสัยบน Self-hosted GitHub Actions Runner

---

## 1. ลำดับการทำงาน 6 ขั้นตอนของ Playbook (`SOAR-Isolate-Compromised-CICD-Runner`)

```mermaid
flowchart TD
    A["1. Sentinel Incident Trigger
(KQL ตรวจพบ Child Process ผิดปกติจาก ruby/bundle/gem)"]
    B["2. Scope Guardrail (MDE)
เช็กว่าเครื่องมีแท็ก 'CI-CD-Runner' จริง
(ป้องกันตัดเครือข่าย Production Server ผิดตัว)"]
    C["3. Host Containment (MDE Full Isolation)
ตัดเน็ตเครื่อง Runner ทันที คงไว้เฉพาะท่อ MDE Cloud"]
    D["4. GitHub Runner Deregistration
ดึง Fine-grained PAT จาก Key Vault ยิง DELETE ถอด Runner ออกจาก GitHub Org"]
    E["5. Zero-Touch Live Response DFIR
สั่งรัน collect_ruby_runner_forensics.sh + ดึงไฟล์เข้า Azure Blob Storage ผ่าน x-ms-copy-source"]
    F["6. SOC Alerting & Case Log
ส่ง Adaptive Card เข้า Teams + บันทึกสถานะลง Sentinel Incident"]

    A --> B --> C --> D --> E --> F
```

### สิทธิ์ขั้นต่ำตามหลัก Least Privilege RBAC (System-Assigned Managed Identity)
| บริการปลายทาง | สิทธิ์ที่มอบให้ Playbook | วัตถุประสงค์ |
| :--- | :--- | :--- |
| **Microsoft Sentinel** | `Microsoft Sentinel Responder` (Resource Group) | อ่าน Incident, ดึง Host Entity และเขียน Comment/Tag |
| **Defender for Endpoint (MDE)** | `Machine.Read.All`, `Machine.Isolate`, `Machine.LiveResponse` | ค้นหาเครื่อง, ตรวจแท็ก `CI-CD-Runner`, สั่งกักกัน Full Isolation และรันสคริปต์เก็บหลักฐาน |
| **Azure Key Vault** | `Key Vault Secrets User` (+ เปิด `Secure Outputs`) | ดึง GitHub Token โดยไม่ให้ค่า Secret โผล่ใน Logic App Run History |
| **Azure Blob Storage** | `Storage Blob Data Contributor` (เฉพาะ Container `dfir-ruby-forensics`) | รับไฟล์หลักฐาน `.tar.gz.gz` แบบ Server-Side Copy (รองรับสูงสุด 5,000 MiB) |
| **GitHub Organization** | Fine-grained PAT: `Organization Self-hosted runners (Read & Write)` | ถอด Runner ที่ถูกเจาะออกจาก Pool ทันที ไม่ให้รับงาน Build ใหม่พร้อม Secrets |

---

## 2. สคริปต์ Bash เก็บหลักฐานนิติวิทยาศาสตร์ (`collect_ruby_runner_forensics.sh`)

ออกแบบภายใต้ข้อจำกัดของ **MDE Live Response บน Linux** โดยเฉพาะ:
- **ไม่ใช้ `set -e`** เพื่อให้เดินหน้าเก็บหลักฐานจนจบแม้บางคำสั่งไม่มีในเครื่อง
- **ยึดหลัก Order of Volatility:** เก็บ Process, Network Socket และรายชื่อตัวแปร Environment ก่อนแตะ Disk
- **ไม่รั่วไหลค่า Secret ดิบออกหน้าจอ:** ดึงเฉพาะ **ชื่อตัวแปร (`ENV KEYS`)** ที่โปรเซส Ruby/Runner มองเห็น เพื่อให้ทีมนำไปทำ **Secret Rotation** ทันที
- **ป้องกัน Double-Exploitation:** สแกนหา `!ruby/regexp` ใน `.gem` ด้วย `tar + gzip + grep` โดยไม่รัน Ruby YAML Parser
- **รองรับ Deterministic Path (`$1`):** เพื่อให้ MDE API เรียก `RunScript` (Index 0) ต่อด้วย `GetFile` (Index 1) ได้ในคำสั่งชุดเดียว

```bash
#!/usr/bin/env bash
# Script: collect_ruby_runner_forensics.sh
# Purpose: MDE Live Response forensic triage for isolated Linux GitHub Actions CI/CD Runners

set -uo pipefail

HOSTNAME_STR="$(hostname -s 2>/dev/null || echo 'unknown-host')"
TS_UTC="$(date -u +%Y%m%dT%H%M%SZ)"
WORK_DIR="/var/tmp/dfir_ruby_${HOSTNAME_STR}_${TS_UTC}"
ARCHIVE_PATH="${1:-/var/tmp/forensics_${HOSTNAME_STR}_${TS_UTC}.tar.gz}"

umask 077
mkdir -p "${WORK_DIR}"/{01_volatile,02_ruby_supply_chain,03_github_runner,04_persistence_and_logs}

log() {
    printf '[%s] %s\n' "$(date -u +%H:%M:%SZ)" "$*" | tee -a "${WORK_DIR}/collection.log"
}

log "[1/4] Collecting volatile system, process, and network state..."
{
    echo "=== SYSTEM INFO ==="
    date -u; uname -a; uptime; id
    echo "=== LOGGED IN USERS ==="
    who -a 2>/dev/null || true
    last -n 30 2>/dev/null || true
} > "${WORK_DIR}/01_volatile/system_info.txt"

ps auxwwwf > "${WORK_DIR}/01_volatile/ps_tree.txt" 2>&1 || true
if command -v ss >/dev/null 2>&1; then
    ss -tunap > "${WORK_DIR}/01_volatile/network_sockets.txt" 2>&1 || true
elif command -v netstat >/dev/null 2>&1; then
    netstat -tunap > "${WORK_DIR}/01_volatile/network_sockets.txt" 2>&1 || true
fi

if command -v lsof >/dev/null 2>&1; then
    lsof -nP -i > "${WORK_DIR}/01_volatile/lsof_network.txt" 2>&1 || true
    lsof +L1 > "${WORK_DIR}/01_volatile/lsof_deleted_open_files.txt" 2>&1 || true
fi

# ดึงเฉพาะรายชื่อ Environment Variable Keys (ไม่เก็บค่า Value เพื่อป้องกัน Secret รั่วซ้ำ)
{
    echo "=== EXPOSED ENVIRONMENT VARIABLE NAMES (VALUES REDACTED FOR SAFETY) ==="
    for pid_dir in /proc/[0-9]*; do
        pid="${pid_dir#/proc/}"
        cmdline="$(tr '\0' ' ' < "${pid_dir}/cmdline" 2>/dev/null || true)"
        if echo "${cmdline}" | grep -qiE '(ruby|bundle|gem|Runner\.Worker|Runner\.Listener)'; then
            exe_link="$(readlink -f "${pid_dir}/exe" 2>/dev/null || echo 'N/A')"
            cwd_link="$(readlink -f "${pid_dir}/cwd" 2>/dev/null || echo 'N/A')"
            echo "--- PID: ${pid} | EXE: ${exe_link} | CWD: ${cwd_link} ---"
            echo "CMD: ${cmdline}"
            if [ -r "${pid_dir}/environ" ]; then
                echo "ENV KEYS:"
                tr '\0' '\n' < "${pid_dir}/environ" 2>/dev/null | cut -d'=' -f1 | sort -u | sed 's/^/  - /'
            fi
        fi
    done
} > "${WORK_DIR}/01_volatile/ruby_runner_proc_env_keys.txt"

log "[2/4] Inspecting Ruby versions and scanning .gem metadata for !ruby/regexp..."
SEARCH_PATHS=()
for p in /actions-runner /home /opt /root /usr/local/bundle /var/lib/gems /tmp /var/tmp; do
    [ -d "${p}" ] && SEARCH_PATHS+=("${p}")
done

REGEXP_HITS="${WORK_DIR}/02_ruby_supply_chain/regexp_tag_hits.txt"
GEM_HASHES="${WORK_DIR}/02_ruby_supply_chain/recent_gem_hashes_72h.txt"
touch "${REGEXP_HITS}" "${GEM_HASHES}"

if [ "${#SEARCH_PATHS[@]}" -gt 0 ]; then
    while IFS= read -r -d '' gemfile; do
        sha256sum "${gemfile}" >> "${GEM_HASHES}" 2>/dev/null || true
        match_out="$(tar -xOf "${gemfile}" metadata.gz 2>/dev/null | gzip -dc 2>/dev/null | grep -inE '!ruby/regexp' || true)"
        if [ -n "${match_out}" ]; then
            {
                echo "[ALERT] Match in: ${gemfile}"
                echo "${match_out}"
                echo "----------------------------------------"
            } >> "${REGEXP_HITS}"
        fi
    done < <(find "${SEARCH_PATHS[@]}" -maxdepth 7 -type f -name "*.gem" -mtime -14 -print0 2>/dev/null)
fi

log "[3/4] Collecting GitHub Actions Runner _diag logs..."
while IFS= read -r -d '' diag_dir; do
    safe_diag="$(echo "${diag_dir}" | tr '/ ' '__')"
    mkdir -p "${WORK_DIR}/03_github_runner/${safe_diag}"
    find "${diag_dir}" -maxdepth 2 -type f -mtime -3 -exec cp -p {} "${WORK_DIR}/03_github_runner/${safe_diag}/" \; 2>/dev/null || true
done < <(find / -maxdepth 4 -type d -name "_diag" 2>/dev/null -print0)

log "[4/4] Collecting persistence artifacts and packaging Chain of Custody..."
tar -czf "${ARCHIVE_PATH}" -C "$(dirname "${WORK_DIR}")" "$(basename "${WORK_DIR}")"
chmod 600 "${ARCHIVE_PATH}"
SHA256_VAL="$(sha256sum "${ARCHIVE_PATH}" | awk '{print $1}')"
echo "${SHA256_VAL}  ${ARCHIVE_PATH}" > "${ARCHIVE_PATH}.sha256"
rm -rf "${WORK_DIR}"

echo "FORENSIC COLLECTION COMPLETE | Archive: ${ARCHIVE_PATH} | SHA-256: ${SHA256_VAL}"
```

---

## 3. จุดสำคัญทางเทคนิคในการ Deploy Bicep & MDE Live Response API

1. **Token Audience ของ MDE API:** แม้ URL จะเรียกไปที่ `https://api.security.microsoft.com/api/...` แต่ค่า `audience` ของ Managed Identity ใน Logic App **ต้องระบุเป็น `https://api.securitycenter.microsoft.com` เสมอ** มิฉะนั้นจะได้ `403 Forbidden`
2. **Sequential Foreach (`repetitions: 1`):** บังคับให้ Loop ทำงานทีละเครื่องเพื่อป้องกัน Variable Race Condition ระหว่าง Polling สถานะ `machineactions` ทุก 30 วินาที
3. **โครงสร้างไฟล์ `.tar.gz.gz`:** คำสั่ง `GetFile` ของ MDE Live Response จะบีบอัด Gzip ทับอีก 1 ชั้นเสมอ เมื่อดาวน์โหลดจาก Azure Blob Storage มาตรวจสอบให้รัน `gzip -d` 1 ครั้งก่อนเทียบค่า SHA-256
4. **คำสั่งมอบสิทธิ์ Graph API ทั้ง 3 Role ให้ Managed Identity หลัง Deploy Bicep:**
   ```bash
   MDE_SP_ID=$(az ad sp show --id fc780465-2017-40d4-a0c5-307022471b92 --query id -o tsv)
   for ROLE_NAME in "Machine.Read.All" "Machine.Isolate" "Machine.LiveResponse"; do
     APP_ROLE_ID=$(az ad sp show --id fc780465-2017-40d4-a0c5-307022471b92 \
       --query "appRoles[?value=='${ROLE_NAME}'].id | [0]" -o tsv)
     az rest --method POST \
       --uri "https://graph.microsoft.com/v1.0/servicePrincipals/${PLAYBOOK_MI_ID}/appRoleAssignments" \
       --body "{\"principalId\":\"${PLAYBOOK_MI_ID}\",\"resourceId\":\"${MDE_SP_ID}\",\"appRoleId\":\"${APP_ROLE_ID}\"}"
   done
   ```

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/01 - SecOps & Incident Response/Microsoft Sentinel SOAR Playbook - กักกันอีเมล Phishing อัตโนมัติผ่าน Microsoft Graph Soft-Delete.md | Tags: azure-bicep, exchange-online, microsoft-graph, microsoft-sentinel, phishing-containment, soar | โยงถึง: เหตุเจาะระบบ college board (sat & css profile) - ai-assisted breach & detection pack]

# 📧 Microsoft Sentinel SOAR Playbook: กักกันอีเมล Phishing อัตโนมัติผ่าน Microsoft Graph Soft-Delete

> 🔗 เชื่อมโยงกรณีศึกษาต้นทาง: เหตุเจาะระบบ College Board (SAT & CSS Profile) - AI-Assisted Breach & Detection Pack

โครงสร้าง Playbook อัตโนมัติบน **Azure Logic Apps + System-Assigned Managed Identity + Microsoft Graph API** ที่ทำ **Soft-Delete** (ย้ายอีเมลต้องสงสัยไปไว้ใน `recoverableitemsdeletions`) แทนการลบถาวร เพื่อให้ทีม SOC นำอีเมลออกจาก Inbox ผู้ใช้ได้ทันทีแต่ยังเก็บหลักฐานทางนิติวิทยาศาสตร์หรือกู้คืนได้หากเกิด False Positive

---

## 1. ลำดับการทำงาน 5 ขั้นตอนของ Playbook (`Playbook-CollegeBoard-Phishing-Containment`)

```mermaid
flowchart TD
    S1["1. รับ Incident จาก Microsoft Sentinel
ดึงรายการ MailMessage Entity ทั้งหมดจาก Incident"]
    S2["2. ตรวจสอบ Official Domain Allowlist (Guardrail)
ถ้าตรงกับ collegeboard.org / email.collegeboard.org / cb.org ให้ข้ามทันที"]
    S3["3. ค้นหาและกักกันอีเมลผ่าน Microsoft Graph API
ค้นด้วย internetMessageId แล้วสั่ง POST /move ไปที่ recoverableitemsdeletions"]
    S4["4. แจ้งเตือนทีม SOC ผ่าน Teams Workflows
ส่ง Adaptive Card สรุปผู้รับ ผู้ส่ง หัวข้อ และสถานะการกักกัน"]
    S5["5. บันทึก Audit Trail & ติดป้ายกำกับบน Sentinel
ลง Comment + ติด Label 'Auto-Quarantined'"]

    S1 --> S2 --> S3 --> S4 --> S5
```

---

## 2. จุดสำคัญทางวิศวกรรม (Entity Mapping & Least Privilege RBAC)

### 2.1 การผูก Entity Mapping ใน KQL Analytics Rule (ห้ามพลาด!)
เพื่อให้ Microsoft Graph API ค้นหาอีเมลเจออย่างแม่นยำ ต้องดึงฟิลด์ **`InternetMessageId`** (รูปแบบ RFC 2822 เช่น `<abc123@malicious.com>`) จากตาราง `EmailEvents` มาผูกแทน GUID ของ `NetworkMessageId`:
- `Recipient` ⬅️ `RecipientEmailAddress`
- `P1Sender` ⬅️ `SenderFromAddress`
- `Subject` ⬅️ `Subject`
- `NetworkMessageId` ⬅️ **`InternetMessageId`**

### 2.2 สิทธิ์ขั้นต่ำตามหลัก Least Privilege ให้ Managed Identity
| ระบบเป้าหมาย | ประเภทสิทธิ์ | ชื่อสิทธิ์ที่ต้องกำหนด | หน้าที่ใน Playbook |
| :--- | :--- | :--- | :--- |
| **Microsoft Graph** | Application Permission | `Mail.ReadWrite` | ค้นหาอีเมลด้วย `internetMessageId` และสั่งย้ายไป `recoverableitemsdeletions` |
| **Exchange Online** | RBAC for Applications | `Application Mail.ReadWrite` *(จำกัดด้วย Management Scope)* | จำกัดขอบเขตไม่ให้ Playbook แตะต้อง Mailbox ของผู้บริหารหรือระบบสำคัญหากไม่จำเป็น |
| **Microsoft Sentinel** | Azure RBAC | `Microsoft Sentinel Responder` | เขียน Comment และอัปเดต `Title`, `Severity`, `Status`, `Labels` บน Incident |

> [!tip] ข้อควรรู้เรื่อง Sentinel REST API (`PUT /Incidents`)
> ในขั้นตอน `Sentinel_Update_Incident_Tags` ต้องส่งฟิลด์ `Title`, `Severity`, และ `Status` เดิมจาก `triggerBody()` แนบไปด้วยเสมอ มิฉะนั้น Sentinel REST API จะปฏิเสธคำสั่ง `PUT /Incidents`

---

## 3. ขั้นตอนการ Deploy จริงด้วย Azure CLI & Microsoft Graph PowerShell

### 3.1 Deploy ไฟล์ Analytics Rule และ Bicep Playbook (ผูกด้วย `ruleId` เดียวกัน)
```bash
RG_NAME="rg-sentinel-prod"
WS_NAME="law-sentinel-prod"
TEAMS_WEBHOOK="https://prod-xx.southeastasia.logic.azure.com:443/workflows/YOUR_WEBHOOK"

# 1. Deploy Scheduled Analytics Rule (ruleId: a8f4c210-6b3e-4d19-9c2a-5f8e1b7d3e01)
az deployment group create \
  --resource-group "$RG_NAME" \
  --template-file ./collegeboard-phishing-analytics-rule.json \
  --parameters workspaceName="$WS_NAME"

# 2. Deploy Logic App Playbook, MSI Connection, RBAC & Automation Rule
PRINCIPAL_ID=$(az deployment group create \
  --resource-group "$RG_NAME" \
  --template-file ./collegeboard-phishing-playbook.bicep \
  --parameters workspaceName="$WS_NAME" teamsWebhookUrl="$TEAMS_WEBHOOK" \
  --query "properties.outputs.playbookPrincipalId.value" -o tsv)

echo "Playbook Managed Identity Principal ID: $PRINCIPAL_ID"
```

### 3.2 มอบสิทธิ์ `Mail.ReadWrite` ให้ Managed Identity ผ่าน Microsoft Graph PowerShell
```powershell
Connect-MgGraph -Scopes "AppRoleAssignment.ReadWrite.All", "Application.Read.All"

$PlaybookPrincipalId = "PASTE_PRINCIPAL_ID_FROM_STEP_1"
$GraphSp = Get-MgServicePrincipal -Filter "AppId eq '00000003-0000-0000-c000-000000000000'"
$MailReadWriteRole = $GraphSp.AppRoles |
    Where-Object { $_.Value -eq "Mail.ReadWrite" -and $_.AllowedMemberTypes -contains "Application" }

New-MgServicePrincipalAppRoleAssignment `
    -ServicePrincipalId $PlaybookPrincipalId `
    -PrincipalId $PlaybookPrincipalId `
    -ResourceId $GraphSp.Id `
    -AppRoleId $MailReadWriteRole.Id
```

### 3.3 ตรวจสอบสิทธิ์ Sentinel Service Principal
เข้าหน้า **Microsoft Sentinel ➔ Settings ➔ Playbook permissions ➔ Configure permissions** แล้วติ๊กเลือก Resource Group ที่ติดตั้ง Playbook เพื่อให้ Sentinel มีสิทธิ์ `Microsoft Sentinel Automation Contributor` สั่งรัน Logic App ได้โดยอัตโนมัติ

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/01 - SecOps & Incident Response/Sentinel SOAR Playbook - สั่ง Block Sign-in & Revoke M365 Sessions อัตโนมัติสกัด AiTM (ARM Template).md | Tags: aitm, arm-template, graph-api, logic-apps, microsoft-sentinel, soar, zero-touch-containment | โยงถึง: รับมือภัย aitm & vishing บน m365 (vortex & cinder) - fido2, token protection, kql & ir playbook]

# ⚡ Sentinel SOAR Playbook: สั่ง Block Sign-in & Revoke M365 Sessions อัตโนมัติสกัด AiTM (ARM Template)

> 🔗 **เชื่อมโยงชุดกฎตรวจจับและขั้นตอน IR เต็มรูปแบบ:** รับมือภัย AiTM & Vishing บน M365 (Vortex & Cinder) - FIDO2, Token Protection, KQL & IR Playbook

สถาปัตยกรรม **Zero-Touch Containment** บน Azure Logic Apps ร่วมกับ **System-Assigned Managed Identity** เพื่อตัดสิทธิ์บัญชีเหยื่อและเตะ AiTM Session Token ทิ้งทันทีที่เกิด Incident พร้อม **Safety Guardrail (`ExcludedUPNs`)** ป้องกันการเผลอล็อกบัญชี Break-Glass / Global Admin

---

## 1. ตารางสิทธิ์แบบ Least Privilege ของ Managed Identity

| เป้าหมาย | สิทธิ์ (Permission / Role) | หน้าที่ใน Playbook |
| :--- | :--- | :--- |
| **Microsoft Graph API** | `User.EnableDisableAccount.All` | สั่งปิดการใช้งานบัญชีชั่วคราว (`"accountEnabled": false`) |
| **Microsoft Graph API** | `User.RevokeSessions.All` | สั่งทำลาย Refresh Token และ Active Sessions (`revokeSignInSessions`) |
| **Sentinel Workspace** | `Microsoft Sentinel Responder` | เขียน Comment แจ้งผลการกักกันลงใน Sentinel Incident |

---

## 2. ไฟล์ ARM Template พร้อม Deploy (`Sentinel-AutoContain-AiTM.json`)

นำไฟล์ JSON นี้ไป Deploy ผ่าน Azure Portal (**Deploy a custom template**) ได้ทันที:

```json
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
  "contentVersion": "1.0.0.0",
  "metadata": {
    "title": "Auto-Contain AiTM (Block Sign-in & Revoke Sessions)",
    "description": "Automatically blocks user sign-in, revokes active sessions via Microsoft Graph API, and adds a comment to Sentinel Incident."
  },
  "parameters": {
    "PlaybookName": {
      "type": "string",
      "defaultValue": "Sentinel-AutoContain-AiTM",
      "metadata": {
        "description": "ชื่อของ Logic App Playbook"
      }
    },
    "ExcludedUPNs": {
      "type": "array",
      "defaultValue": [
        "breakglass@yourdomain.com",
        "admin@yourdomain.com"
      ],
      "metadata": {
        "description": "รายชื่อ UPN ที่ห้ามล็อกอัตโนมัติ (Safety Guardrail)"
      }
    }
  },
  "variables": {
    "AzureSentinelConnectionName": "[concat('azuresentinel-', parameters('PlaybookName'))]"
  },
  "resources": [
    {
      "type": "Microsoft.Web/connections",
      "apiVersion": "2016-06-01",
      "name": "[variables('AzureSentinelConnectionName')]",
      "location": "[resourceGroup().location]",
      "kind": "V1",
      "properties": {
        "displayName": "[variables('AzureSentinelConnectionName')]",
        "parameterValueType": "Alternative",
        "api": {
          "id": "[concat('/subscriptions/', subscription().subscriptionId, '/providers/Microsoft.Web/locations/', resourceGroup().location, '/managedApis/azuresentinel')]"
        }
      }
    },
    {
      "type": "Microsoft.Logic/workflows",
      "apiVersion": "2019-05-01",
      "name": "[parameters('PlaybookName')]",
      "location": "[resourceGroup().location]",
      "identity": {
        "type": "SystemAssigned"
      },
      "dependsOn": [
        "[resourceId('Microsoft.Web/connections', variables('AzureSentinelConnectionName'))]"
      ],
      "properties": {
        "state": "Enabled",
        "definition": {
          "$schema": "https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#",
          "contentVersion": "1.0.0.0",
          "parameters": {
            "$connections": {
              "defaultValue": {},
              "type": "Object"
            },
            "ExcludedUPNs": {
              "defaultValue": "[parameters('ExcludedUPNs')]",
              "type": "Array"
            }
          },
          "triggers": {
            "Microsoft_Sentinel_incident": {
              "type": "ApiConnectionWebhook",
              "inputs": {
                "body": {
                  "callback_url": "@{listCallbackUrl()}"
                },
                "host": {
                  "connection": {
                    "name": "@parameters('$connections')['azuresentinel']['connectionId']"
                  }
                },
                "path": "/incident-creation"
              }
            }
          },
          "actions": {
            "Entities_-_Get_Accounts": {
              "runAfter": {},
              "type": "ApiConnection",
              "inputs": {
                "body": "@triggerBody()?['object']?['properties']?['relatedEntities']",
                "host": {
                  "connection": {
                    "name": "@parameters('$connections')['azuresentinel']['connectionId']"
                  }
                },
                "method": "post",
                "path": "/entities/account"
              }
            },
            "For_each_Account": {
              "foreach": "@body('Entities_-_Get_Accounts')?['Accounts']",
              "runAfter": {
                "Entities_-_Get_Accounts": [
                  "Succeeded"
                ]
              },
              "type": "Foreach",
              "actions": {
                "Condition_-_Safety_Guardrail": {
                  "runAfter": {},
                  "type": "If",
                  "expression": {
                    "and": [
                      {
                        "not": {
                          "equals": [
                            "@coalesce(items('For_each_Account')?['AadUserId'], '')",
                            ""
                          ]
                        }
                      },
                      {
                        "not": {
                          "contains": [
                            "@parameters('ExcludedUPNs')",
                            "@toLower(concat(items('For_each_Account')?['Name'], '@', items('For_each_Account')?['UPNSuffix']))"
                          ]
                        }
                      }
                    ]
                  },
                  "actions": {
                    "HTTP_-_Block_User_Sign-in": {
                      "runAfter": {},
                      "type": "Http",
                      "inputs": {
                        "authentication": {
                          "audience": "https://graph.microsoft.com",
                          "type": "ManagedServiceIdentity"
                        },
                        "body": {
                          "accountEnabled": false
                        },
                        "headers": {
                          "Content-Type": "application/json"
                        },
                        "method": "PATCH",
                        "uri": "https://graph.microsoft.com/v1.0/users/@{items('For_each_Account')?['AadUserId']}"
                      }
                    },
                    "HTTP_-_Revoke_Sign-in_Sessions": {
                      "runAfter": {
                        "HTTP_-_Block_User_Sign-in": [
                          "Succeeded"
                        ]
                      },
                      "type": "Http",
                      "inputs": {
                        "authentication": {
                          "audience": "https://graph.microsoft.com",
                          "type": "ManagedServiceIdentity"
                        },
                        "method": "POST",
                        "uri": "https://graph.microsoft.com/v1.0/users/@{items('For_each_Account')?['AadUserId']}/revokeSignInSessions"
                      }
                    },
                    "Add_comment_-_Containment_Success": {
                      "runAfter": {
                        "HTTP_-_Revoke_Sign-in_Sessions": [
                          "Succeeded"
                        ]
                      },
                      "type": "ApiConnection",
                      "inputs": {
                        "body": {
                          "incidentArmId": "@triggerBody()?['object']?['id']",
                          "message": "<p><strong>[Auto-Containment สำเร็จ]</strong><br>ดำเนินการ Block Sign-in และ Revoke Active Sessions เรียบร้อยแล้ว กรุณาตรวจสอบและลบ MFA Device แปลกปลอม (เช่น Pixel 10a) ต่อทันที</p>"
                        },
                        "host": {
                          "connection": {
                            "name": "@parameters('$connections')['azuresentinel']['connectionId']"
                          }
                        },
                        "method": "post",
                        "path": "/Incidents/Comment"
                      }
                    }
                  },
                  "else": {
                    "actions": {
                      "Add_comment_-_Skipped_Guardrail": {
                        "runAfter": {},
                        "type": "ApiConnection",
                        "inputs": {
                          "body": {
                            "incidentArmId": "@triggerBody()?['object']?['id']",
                            "message": "<p><strong>[Auto-Containment ถูกข้าม]</strong><br>บัญชีอยู่ในรายการ Safety Guardrail (ExcludedUPNs) กรุณาให้ทีม SOC ตรวจสอบด้วยมือด่วน</p>"
                          },
                          "host": {
                            "connection": {
                              "name": "@parameters('$connections')['azuresentinel']['connectionId']"
                            }
                          },
                          "method": "post",
                          "path": "/Incidents/Comment"
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        },
        "parameters": {
          "$connections": {
            "value": {
              "azuresentinel": {
                "connectionId": "[resourceId('Microsoft.Web/connections', variables('AzureSentinelConnectionName'))]",
                "connectionName": "[variables('AzureSentinelConnectionName')]",
                "id": "[concat('/subscriptions/', subscription().subscriptionId, '/providers/Microsoft.Web/locations/', resourceGroup().location, '/managedApis/azuresentinel')]",
                "connectionProperties": {
                  "authentication": {
                    "type": "ManagedServiceIdentity"
                  }
                }
              }
            }
          }
        }
      }
    }
  ]
}
```

---

## 3. ขั้นตอนมอบสิทธิ์หลัง Deploy & การผูกเข้ากับ Analytics Rule

### 3.1 มอบสิทธิ์ Microsoft Graph API ให้ Managed Identity ด้วย PowerShell
```powershell
Connect-MgGraph -Scopes "Application.Read.All", "AppRoleAssignment.ReadWrite.All"

$PlaybookName = "Sentinel-AutoContain-AiTM"
$MSI     = Get-MgServicePrincipal -Filter "displayName eq '$PlaybookName'"
$GraphSP = Get-MgServicePrincipal -Filter "appId eq '00000003-0000-0000-c000-000000000000'"

$Permissions = @("User.EnableDisableAccount.All", "User.RevokeSessions.All")

foreach ($Perm in $Permissions) {
    $AppRole = $GraphSP.AppRoles | Where-Object { $_.Value -eq $Perm -and $_.AllowedMemberTypes -contains "Application" }
    New-MgServicePrincipalAppRoleAssignment `
        -ServicePrincipalId $MSI.Id `
        -PrincipalId $MSI.Id `
        -ResourceId $GraphSP.Id `
        -AppRoleId $AppRole.Id
}
```

### 3.2 จุดห้ามลืมบน Microsoft Sentinel
1. **IAM Role:** มอบสิทธิ์ **`Microsoft Sentinel Responder`** ที่ระดับ Resource Group ของ Sentinel ให้กับ Managed Identity `Sentinel-AutoContain-AiTM`
2. **Entity Mapping:** ใน Analytics Rule ที่ตรวจจับ AiTM MFA Registration ต้อง Map ฟิลด์ `UserPrincipalName` (หรือ `AadUserId`) เข้ากับ Entity ประเภท **`Account`**
3. **Automation Rule:** สร้าง Automation Rule ตั้งเงื่อนไขเมื่อเกิด Incident จากกฎ AiTM ให้สั่ง **`Run playbook`** ทันที

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/01 - SecOps & Incident Response/คู่มือ Wazuh Active Response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & PowerShell STDIN.md | Tags: active-response, devsecops, netsh, network-isolation, powershell, soar, wazuh | โยงถึง: รับมือภัย artex multi-agent ai - ดักจับ machine-speed ด้วย wazuh stateful rules & elastic eql]

# ⚡ คู่มือวิศวกรรม Wazuh Active Response ตัดเน็ตอัตโนมัติ: `firewall-drop`, `route-null`, `netsh` & PowerShell STDIN

> 🔗 **เชื่อมโยงกฎตรวจจับความเร็ว AI Agent ระดับ 14:** รับมือภัย ARTEX Multi-Agent AI - ดักจับ Machine-Speed ด้วย Wazuh Stateful Rules & Elastic EQL

---

## 1. การตั้งค่า Active Response มาตรฐานบน Wazuh Manager (`ossec.conf`)

แก้ไขไฟล์ `/var/ossec/etc/ossec.conf` บนเครื่อง **Wazuh Manager** เพื่อสั่งรันสคริปต์บล็อกเครือข่ายทันทีเมื่อเกิด Alert ระดับวิกฤต (เช่น `level >= 14` หรือระบุ `<rules_id>100102</rules_id>`):

```xml
<!-- 1. ประกาศชุดคำสั่ง (firewall-drop สำหรับ Linux หรือ route-null สำหรับทั้ง Windows/Linux) -->
<command>
  <name>firewall-drop</name>
  <executable>firewall-drop</executable>
  <timeout_allowed>yes</timeout_allowed>
</command>

<command>
  <name>route-null</name>
  <executable>route-null</executable>
  <timeout_allowed>yes</timeout_allowed>
</command>

<!-- 2. ผูกเงื่อนไขสั่งรันที่เครื่องปลายทาง (location=local) เป็นเวลา 3600 วินาที (1 ชั่วโมง) -->
<active-response>
  <command>firewall-drop</command>
  <location>local</location>
  <level>14</level>
  <timeout>3600</timeout>
</active-response>
```

- **ตรวจสอบฝั่ง Agent:** เปิดไฟล์ `ossec.conf` บนเครื่องปลายทาง (เช่น `C:\Program Files (x86)\ossec-agent\ossec.conf` บน Windows) ยืนยันว่า `<active-response><disabled>no</disabled></active-response>`
- **รีสตาร์ท Manager:** `sudo systemctl restart wazuh-manager`

---

## 2. สคริปต์แยกเครื่อง Windows แบบ 100% แต่ยังคุยกับ Wazuh Manager ได้ (`isolate-network.bat`)

เหมาะสำหรับรับมือ AI Agent หรือ Ransomware ที่ต้องการตัดทั้งเน็ตและ LAN ทั้งหมด ยกเว้น IP ของ Wazuh Manager เพียงจุดเดียว วางไว้ที่ `C:\Program Files (x86)\ossec-agent\active-response\bin\isolate-network.bat`:

```bat
@echo off
SETLOCAL EnableDelayedExpansion

:: กำหนด IP จริงของเครื่อง Wazuh Manager
set MANAGER_IP=192.168.1.100
set ACTION=%1

if /I "%ACTION%"=="add" goto :Isolate
if /I "%ACTION%"=="delete" goto :UnIsolate
goto :EOF

:Isolate
netsh advfirewall firewall delete rule name="Allow_Wazuh_Manager_In" >nul 2>&1
netsh advfirewall firewall delete rule name="Allow_Wazuh_Manager_Out" >nul 2>&1

netsh advfirewall firewall add rule name="Allow_Wazuh_Manager_In" dir=in action=allow remoteip=%MANAGER_IP%
netsh advfirewall firewall add rule name="Allow_Wazuh_Manager_Out" dir=out action=allow remoteip=%MANAGER_IP%
netsh advfirewall set allprofiles firewallpolicy blockin,blockout
goto :EOF

:UnIsolate
netsh advfirewall firewall delete rule name="Allow_Wazuh_Manager_In" >nul 2>&1
netsh advfirewall firewall delete rule name="Allow_Wazuh_Manager_Out" >nul 2>&1
netsh advfirewall set allprofiles firewallpolicy blockin,allowout
goto :EOF
```

---

## 3. มาตรฐานใหม่ Wazuh 4.x: อ่าน JSON Full Alert ผ่าน STDIN ด้วย Batch + PowerShell

ใน **Wazuh 4.x+** ระบบจะส่งข้อมูล Alert ทั้งก้อนแบบ JSON บรรทัดเดียวเข้าทาง **Standard Input (`STDIN`)** แทนการส่งผ่าน `%1` แบบเดิม วิธีที่เสถียรที่สุดบน Windows คือใช้ `.bat` เป็น Wrapper เรียก `.ps1`:

### 3.1 ไฟล์ `custom-ar.ps1` (วางใน `...\ossec-agent\active-response\bin\`)
```powershell
$json_input = [Console]::In.ReadLine()
if ([string]::IsNullOrWhiteSpace($json_input)) { exit 1 }

try {
    $payload = $json_input | ConvertFrom-Json
    $command = $payload.command
    $srcip   = $payload.parameters.alert.data.srcip
    $rule_id = $payload.parameters.alert.rule.id

    $log_file = "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log"
    $date = (Get-Date).ToString("yyyy/MM/dd HH:mm:ss")
    Add-Content -Path $log_file -Value "$date active-response/bin/custom-ar.ps1: Executed '$command' for IP: $srcip (Rule: $rule_id)"

    if ($command -eq "add") {
        New-NetFirewallRule -DisplayName "Wazuh_Block_$srcip" -Direction Inbound -RemoteAddress $srcip -Action Block -ErrorAction SilentlyContinue | Out-Null
    } elseif ($command -eq "delete") {
        Remove-NetFirewallRule -DisplayName "Wazuh_Block_$srcip" -ErrorAction SilentlyContinue | Out-Null
    }
} catch {
    exit 1
}
```

### 3.2 ไฟล์ `custom-ar.bat` (วางคู่กันและอ้างอิงชื่อ `.bat` ใน `<executable>` บน Manager)
```bat
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0custom-ar.ps1"
```
- **คำสั่งทดสอบจำลองท่อ STDIN ด้วยตนเอง:**
  ```cmd
  echo {"command":"add","parameters":{"alert":{"rule":{"id":"100100"},"data":{"srcip":"192.168.1.50"}}}} | custom-ar.bat
  ```

---

## 4. วิธีทดสอบระบบตัดเน็ตฉุกเฉินอย่างปลอดภัยด้วย Dummy Rule (`WAZUH-AR-TEST-TRIGGER`)

แทนการรัน Exploit จริง ให้สร้างกฎจำลองชั่วคราวเพื่อพิสูจน์ว่าท่อสั่งการจาก Manager ไปยัง Agent ตัดเน็ตได้จริงใน 1–3 วินาที:
1. **เพิ่มกฎทดสอบใน `/var/ossec/etc/rules/local_rules.xml` แล้วรีสตาร์ท Manager:**
   ```xml
   <group name="local,test,">
     <rule id="100199" level="14">
       <description>Simulate Trigger for Active Response Network Drop</description>
       <match>WAZUH-AR-TEST-TRIGGER</match>
     </rule>
   </group>
   ```
2. **เปิดหน้าต่าง Ping ค้างไว้บนเครื่องทดสอบ:** `ping 8.8.8.8 -t` (Windows) หรือ `ping 8.8.8.8` (Linux)
3. **ยิง Log กระตุก Rule บนเครื่องทดสอบ:**
   - **Linux:** `logger "WAZUH-AR-TEST-TRIGGER"`
   - **Windows (PowerShell Admin):** `Write-EventLog -LogName Application -Source "Application" -EventID 1 -Message "WAZUH-AR-TEST-TRIGGER"`
4. **สังเกตผลและกู้คืน:** หน้าจอ Ping จะขึ้น `Request timed out` / `General failure` ทันที และจะปลดล็อกเองเมื่อครบ `<timeout>` (หรือสั่ง Restart เซอร์วิสของ Wazuh Agent เพื่อปลดล็อกแบบ Manual Override ทันที)

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/01 - SecOps & Incident Response/สถาปัตยกรรม Cyber Deception & Honeytokens ดักจับ AI Attack ร่วมกับ SOAR EDR Webhook (Flask-Gunicorn-Nginx-Fail2Ban).md | Tags: ai-driven-attack, cyber-deception, edr-isolation, fail2ban, flask, gunicorn, honeypot, honeytoken, nginx, soar, systemd | โยงถึง: -]

# 🕸️ สถาปัตยกรรม `Cyber Deception` & `Honeytokens` ดักจับ AI Attack ร่วมกับ `SOAR EDR Webhook` (`Flask` + `Gunicorn` + `Nginx` + `Fail2Ban`)

> **หลักคิดเชิงยุทธศาสตร์ ("Complexity Is Fragile"):** การโจมตีที่ขับเคลื่อนด้วย AI (`AI-Driven Attack`) พึ่งพาการสำรวจข้อมูลอัตโนมัติ (`Automated Reconnaissance`) และการตัดสินใจเชิงตรรกะเพื่อต่อยอด `Exploit Chain` หากเราป้อนข้อมูลลวงที่สมจริง (`Deception Technology` & `Honeytokens`) เข้าไปในอัลกอริทึมของแฮกเกอร์ AI จะนำเหยื่อล่อนั้นไปใช้งานต่อและเปิดเผยตัวตนทันทีโดยมีอัตรา **False Positive แทบเป็นศูนย์**

---

## 1. การออกแบบกับดัก `Deception Technology` 3 ระดับในเครือข่ายองค์กร

1. **ระดับเครื่องลูกข่าย (`Endpoint Breadcrumbs`):**
   - **Decoy Credentials & API Keys:** ฝังรหัสผ่านจำลอง, `AWS Keys`, หรือ `SSH Keys` ไว้ในหน่วยความจำ ไฟล์ Configuration หรือ Source Code ทันทีที่มีการนำคีย์ปลอมไปยืนยันตัวตน ระบบจะแจ้งเตือนและบล็อก IP ทันที
   - **Document Beacons (`Honeytokens` ระดับไฟล์):** สร้างโฟลเดอร์และเอกสารล่อเป้าที่สอดคล้องกับธุรกิจจริง เช่น `Biotech_Procurement_TOR_Confidential/Draft_TOR_Biotechnology_Procurement.docx` พร้อมฝังสคริปต์ `Web Bug` ที่ยิงสัญญาณ (`Beacon`) ระบุ Source IP, User-Agent และพิกัดกลับมายัง SOC ทันทีที่ไฟล์ถูกดึงออกไปเปิด
2. **ระดับเครือข่ายและโครงสร้างพื้นฐาน (`Network & Infrastructure Deception`):**
   - **Shadow Networks (`High-Interaction Honeypots`):** จำลองเซิร์ฟเวอร์หรือโครงข่ายที่มีความซับซ้อนและดูมีมูลค่าสูง เพื่อดูดซับเวลาและทรัพยากรประมวลผลของ AI ผู้โจมตีให้ติดหล่มวิเคราะห์ระบบที่ไม่มีอยู่จริง
   - **Decoy Databases:** แทรกตารางหรือฟิลด์ข้อมูลจัดซื้อจัดจ้างปลอมลงในฐานข้อมูลจริง ซึ่งไม่มีแอปพลิเคชันจริงตัวใดขององค์กรเรียกใช้ หากเกิด `SELECT` มายังตารางนี้ แปลว่ากำลังเกิด **Data Exfiltration** แน่นอน 100%
3. **ระดับการจัดการสิทธิ์ (`Active Directory Deception`):**
   - **Honey-Admins:** สร้างบัญชีผู้ใช้ใน AD ที่มีชื่อคล้ายผู้ดูแลระบบหรือ Service Account และดูเหมือนมีสิทธิ์สูงแต่ไม่ได้ใช้งานจริง เพื่อดักจับพฤติกรรมการสแกนบัญชี การทำ `Kerberoasting` หรือการเรียกขอ `Service Principal Name (SPN)` ตั้งแต่เนิ่นๆ
   - **Fake Shares & GPOs:** วางโฟลเดอร์แชร์จำลองที่เปิดสิทธิ์อ่านได้ บรรจุสคริปต์หลอกล่อที่ดูเหมือนช่วยบายพาสความปลอดภัย
- **กฎเหล็กของการวางกับดัก:** ต้องมีความสมจริงกลมกลืนกับระบบนิเวศธุรกิจจริง (`Authenticity`) และต้อง **หมุนเวียน (`Rotate`) รูปแบบกับดักเสมอ** ไม่ให้อัลกอริทึมฝั่งผู้โจมตีเรียนรู้ Pattern ได้ พร้อมสกัดทั้ง `IoCs` ส่งเข้า TIP/Firewall และถอดรหัส `TTPs` จาก High-Interaction Honeypot มาสร้าง Custom Threat Profile และกฎ SIEM/SOAR อัตโนมัติ (`Automated Feedback Loop`)

---

## 2. สถาปัตยกรรม `Honeytoken SOAR Playbook` 4 ระยะ (Zero-Wait Automated Containment)

เมื่อเอกสารลวง (เช่น `Draft_TOR_Biotechnology_Procurement.docx`) ถูกแตะต้อง ระบบไม่ต้องรอมนุษย์วิเคราะห์เพราะไม่มีการใช้งานจริงตามปกติ:

- **Phase 1 — Ingestion & Triage:** SIEM รับ Alert ระดับ `Critical` จาก Honeytoken ➔ SOAR สกัด `Source IP`, `Hostname`, `Username`, `PID`, และ `C2 Destination IP` อัตโนมัติ
- **Phase 2 — Enrichment & Investigation:** SOAR ยิง API ดึง `Process Tree` จาก EDR เพื่อดู Attack Chain เบื้องหลัง และเทียบ `Destination IP` / `File Hash` กับฐานข้อมูล Threat Intelligence โลก
- **Phase 3 — Automated Containment (ภายในไม่กี่วินาที):**
  1. *Network Isolation:* สั่ง EDR ตัดเครื่องต้นทางออกจากเครือข่าย (`Quarantine`) โดยคงช่องทางคุยกับ Management Server ไว้ทำ Forensics
  2. *Identity Takedown:* สั่ง AD / IAM ระงับบัญชี (`Disable Account`) และเพิกถอนเซสชัน (`Revoke Tokens`) ทันที
  3. *Perimeter Enforcement:* ดัน `C2 IP / Domain` ไปสร้างกฎบล็อกขาออก (`Egress Block`) บน Firewall และ Web Proxy ทั่วทั้งองค์กร
- **Phase 4 — Case Management & Notification:** เปิด Ticket อัตโนมัติพร้อมหลักฐานครบชุด และแจ้งเตือนเข้าแชทหลักของทีม SOC (`"Honeytoken Triggered – Automated Containment Successfully Executed"`)

---

## 3. สคริปต์ Python เชื่อมต่อ `EDR REST API` สำหรับสั่งกักกัน (`Isolate`) และปลดกักกัน (`Unisolate`)

### 3.1 สคริปต์สั่งกักกันเครื่องอัตโนมัติ (`edr_isolate.py`)
```python
import requests
import logging

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

EDR_API_URL = "https://api.your-edr-provider.com/v1/endpoints/isolate"
API_KEY = "YOUR_SECURE_API_TOKEN"

def isolate_network_endpoint(endpoint_id):
    """ส่งคำสั่งกักกันเครือข่ายไปยัง EDR แต่ยังคงช่องทางสื่อสารกับ Management Server ไว้ทำ Forensics"""
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }
    payload = {
        "endpoint_id": endpoint_id,
        "action": "isolate",
        "comment": "Automated isolation triggered by SOAR playbook - Unauthorized access detected"
    }

    try:
        logging.info(f"Initiating network isolation for endpoint ID: {endpoint_id}")
        response = requests.post(EDR_API_URL, headers=headers, json=payload, timeout=10)

        if response.status_code in (200, 201, 202):
            logging.info(f"[SUCCESS] Endpoint {endpoint_id} has been isolated.")
            return True
        else:
            logging.error(f"[FAILED] HTTP {response.status_code} - {response.text}")
            return False

    except requests.exceptions.Timeout:
        logging.error("[TIMEOUT] The EDR API did not respond within the allocated time.")
        return False
    except requests.exceptions.RequestException as e:
        logging.error(f"[ERROR] API Connection failed: {e}")
        return False

if __name__ == "__main__":
    compromised_device_id = "HOST-98765-ABC"
    if isolate_network_endpoint(compromised_device_id):
        print("Isolation process completed successfully.")
    else:
        print("Isolation process failed. Manual intervention required.")
```
- **ข้อแนะนำการใช้งานจริง:** รองรับการต่ออายุ `OAuth 2.0 Access Token` ตามยี่ห้อ EDR, จับคู่ชื่อฟิลด์ Device ID (`agent_id` / `machine_guid` / `sensor_id`) ให้ตรงกับ SIEM Alert, และตั้ง Fallback แจ้งเตือน SOC ทันทีหาก API ตอบล้มเหลว

### 3.2 สคริปต์ปลดการกักกันเครื่อง (`edr_unisolate.py`) — บังคับหลักการ `Human-in-the-Loop`
> ⚠️ **กฎความปลอดภัย:** การกักกัน (`Isolate`) ทำอัตโนมัติได้ทันที แต่การปลดกักกัน (`Unisolate`) **ห้ามตั้งอัตโนมัติเต็มรูปแบบโดยไม่มีคนตรวจ** ต้องผูกกับการกดยืนยัน (`Approve`) ในระบบ Ticket หลังตรวจผลสแกน (`Health Check`) สะอาด 100% แล้วเท่านั้น

```python
import requests
import logging

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

EDR_API_URL = "https://api.your-edr-provider.com/v1/endpoints/unisolate"
API_KEY = "YOUR_SECURE_API_TOKEN"

def remove_network_isolation(endpoint_id):
    """ส่งคำสั่งปลดกักกันเครือข่ายไปยัง EDR เพื่อนำเครื่องที่คลีนแล้วกลับเข้าสู่ระบบ"""
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }
    payload = {
        "endpoint_id": endpoint_id,
        "action": "unisolate",
        "comment": "Remediation complete. Approved to remove network isolation."
    }

    try:
        logging.info(f"Initiating isolation removal for endpoint ID: {endpoint_id}")
        response = requests.post(EDR_API_URL, headers=headers, json=payload, timeout=10)

        if response.status_code in (200, 201, 202):
            logging.info(f"[SUCCESS] Isolation removed. Endpoint {endpoint_id} is back on the network.")
            return True
        else:
            logging.error(f"[FAILED] HTTP {response.status_code} - {response.text}")
            return False

    except requests.exceptions.Timeout:
        logging.error("[TIMEOUT] The EDR API did not respond within the allocated time.")
        return False
    except requests.exceptions.RequestException as e:
        logging.error(f"[ERROR] API Connection failed: {e}")
        return False
```

---

## 4. ระบบ `Flask Webhook API` รับคำสั่งปลดกักกันเมื่อกด `Approved` บน Jira พร้อมแจ้งเตือนการยิงสแกน

ไฟล์ `app.py` (ผสานการตรวจสอบ Bearer Token, ตรวจสถานะ Ticket `Approved`, และยิงแจ้งเตือนเข้า Slack/Teams ทันทีที่มีผู้ไม่มีสิทธิ์พยายามยิงสแกน Webhook):

```python
from flask import Flask, request, jsonify
import requests
import logging
import os

app = Flask(__name__)
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

WEBHOOK_SECRET = os.environ.get("WEBHOOK_SECRET", "super-secret-token-for-jira")
EDR_API_URL = os.environ.get("EDR_API_URL", "https://api.your-edr-provider.com/v1/endpoints/unisolate")
EDR_API_KEY = os.environ.get("EDR_API_KEY", "YOUR_SECURE_API_TOKEN")
SLACK_TEAMS_WEBHOOK_URL = os.environ.get("SLACK_TEAMS_WEBHOOK_URL", "https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK")

def send_security_alert(client_ip, reason):
    """ส่งแจ้งเตือนไปยังทีม SOC เมื่อพบความพยายามยิง Webhook โดยไม่มีสิทธิ์หรือผิดรูปแบบ"""
    message = f"🚨 *SECURITY ALERT:* ตรวจพบการยิง Webhook ผิดปกติ\n*IP ต้นทาง:* {client_ip}\n*สาเหตุ:* {reason}"
    try:
        requests.post(SLACK_TEAMS_WEBHOOK_URL, json={"text": message}, timeout=3)
    except Exception as e:
        logging.error(f"Failed to send alert: {e}")

def remove_network_isolation(endpoint_id):
    headers = {
        "Authorization": f"Bearer {EDR_API_KEY}",
        "Content-Type": "application/json"
    }
    payload = {
        "endpoint_id": endpoint_id,
        "action": "unisolate",
        "comment": "Approved via ticketing system webhook."
    }
    try:
        response = requests.post(EDR_API_URL, headers=headers, json=payload, timeout=10)
        return response.status_code in (200, 201, 202)
    except Exception as e:
        logging.error(f"EDR API Error: {e}")
        return False

@app.route('/webhook/jira-unisolate', methods=['POST'])
def handle_jira_webhook():
    client_ip = request.headers.get('X-Real-IP', request.remote_addr)
    auth_header = request.headers.get('Authorization')

    # 1. Security Check: ตรวจสอบ Authorization Bearer Token
    if not auth_header or auth_header != f"Bearer {WEBHOOK_SECRET}":
        logging.warning(f"Unauthorized access attempt from {client_ip}")
        send_security_alert(client_ip, "Invalid or missing Authorization Token")
        return jsonify({"status": "error", "message": "Unauthorized"}), 401

    # 2. Extract JSON Payload
    data = request.get_json(silent=True)
    if not data:
        send_security_alert(client_ip, "Empty or invalid JSON payload format")
        return jsonify({"status": "error", "message": "Invalid JSON payload"}), 400

    ticket_status = data.get('issue', {}).get('fields', {}).get('status', {}).get('name')
    endpoint_id = data.get('issue', {}).get('fields', {}).get('customfield_10001')

    # 3. Logic Check: ทำงานเฉพาะเมื่อ Ticket ถูกเปลี่ยนสถานะเป็น Approved เท่านั้น
    if ticket_status != 'Approved':
        logging.info(f"Ticket status is '{ticket_status}'. Waiting for 'Approved'.")
        return jsonify({"status": "ignored", "message": "Ticket not in Approved state"}), 200

    if not endpoint_id:
        logging.error("Approved ticket is missing the Endpoint ID.")
        return jsonify({"status": "error", "message": "Missing endpoint_id in ticket"}), 400

    # 4. Execution: สั่งปลดกักกันไปยัง EDR
    logging.info(f"Ticket approved. Proceeding to unisolate endpoint: {endpoint_id}")
    if remove_network_isolation(endpoint_id):
        return jsonify({"status": "success", "message": f"Endpoint {endpoint_id} unisolated successfully"}), 200
    else:
        return jsonify({"status": "error", "message": "Failed to communicate with EDR"}), 500
```

สร้างไฟล์จุดเริ่มต้น `wsgi.py` สำหรับ WSGI Server:
```python
from app import app

if __name__ == "__main__":
    app.run()
```

---

## 5. การนำขึ้น Production อย่างปลอดภัย (`Gunicorn` + `Systemd OnFailure` + `Nginx` + `Fail2Ban`)

ห้ามใช้ Flask Development Server บน Production เด็ดขาด ให้แยกหน้าที่ชัดเจน: **Nginx** รับโหลด/บังคับ HTTPS/จำกัด IP ➔ ส่งผ่าน **Unix Socket** ➔ **Gunicorn** บริหาร Workers ➔ **Systemd** คุมโปรเซสและแจ้งเตือนเมื่อล่ม ➔ **Fail2Ban** แบน IP ที่ยิงผิดซ้ำๆ ระดับ Firewall

### 5.1 ตั้งค่า `Systemd Service` พร้อมระบบแจ้งเตือนเมื่อเซอร์วิสล่ม (`OnFailure`)
1. สร้างสคริปต์แจ้งเตือน `/usr/local/bin/alert-webhook.sh`:
   ```bash
   #!/bin/bash
   SERVICE_NAME=$1
   ALERT_URL="https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK"
   MESSAGE="⚠️ *CRITICAL ALERT:* ตรวจพบ Service \`$SERVICE_NAME\` หยุดทำงานกะทันหันบน Production!"
   curl -X POST -H 'Content-type: application/json' --data "{\"text\": \"$MESSAGE\"}" "$ALERT_URL"
   ```
   ```bash
   sudo chmod +x /usr/local/bin/alert-webhook.sh
   ```
2. สร้าง Template Service `/etc/systemd/system/service-alert@.service`:
   ```ini
   [Unit]
   Description=Send Alert on Service Failure

   [Service]
   Type=oneshot
   ExecStart=/usr/local/bin/alert-webhook.sh %i
   ```
3. สร้างไฟล์เซอร์วิสหลัก `/etc/systemd/system/edr-webhook.service` (ผูกกับ Unix Socket แทนการเปิดพอร์ต TCP 5000 ทิ้งไว้):
   ```ini
   [Unit]
   Description=Gunicorn instance to serve EDR Webhook
   After=network.target
   OnFailure=service-alert@%n.service

   [Service]
   User=youruser
   Group=www-data
   WorkingDirectory=/home/youruser/webhook-project
   Environment="PATH=/home/youruser/webhook-project/venv/bin"
   Environment="WEBHOOK_SECRET=your_super_secret_token"
   Environment="EDR_API_KEY=your_edr_api_token"
   ExecStart=/home/youruser/webhook-project/venv/bin/gunicorn --workers 3 --bind unix:webhook.sock -m 007 wsgi:app

   [Install]
   WantedBy=multi-user.target
   ```
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now edr-webhook
   ```

### 5.2 ตั้งค่า `Nginx Reverse Proxy` (ซ่อนเวอร์ชัน + จำกัด IP เฉพาะระบบ Jira + บังคับ HTTPS & UFW)
ไฟล์ `/etc/nginx/sites-available/edr-webhook`:
```nginx
server {
    listen 80;
    server_name webhook.yourdomain.com;

    # ซ่อนเวอร์ชัน Nginx ป้องกัน Automated Reconnaissance
    server_tokens off;

    location /webhook/jira-unisolate {
        # อนุญาตเฉพาะ IP ของเซิร์ฟเวอร์ระบบ Ticket เท่านั้น
        allow 192.168.1.100;
        allow 203.0.113.50;
        deny all;

        include proxy_params;
        proxy_pass http://unix:/home/youruser/webhook-project/webhook.sock;
    }
}
```
เปิดใช้งาน HTTPS ด้วย Let's Encrypt และล็อกพอร์ตด้วย UFW:
```bash
sudo ln -s /etc/nginx/sites-available/edr-webhook /etc/nginx/sites-enabled
sudo nginx -t && sudo systemctl restart nginx

sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d webhook.yourdomain.com

sudo ufw allow 'Nginx Full'
sudo ufw allow OpenSSH
sudo ufw enable
```

### 5.3 ตั้งค่า `Fail2Ban` บล็อก IP ที่ยิง Webhook ติด `401 / 403` ซ้ำๆ ระดับ Firewall & วิธีปลดแบน (`Unban`)

1. **สร้าง Filter `/etc/fail2ban/filter.d/nginx-webhook-auth.conf`:**
   ```ini
   [Definition]
   # ดักจับ IP ที่ยิง GET หรือ POST เข้ามาที่ /webhook/ แล้วได้ HTTP 401 หรือ 403
   failregex = ^<HOST> -.*"(GET|POST) /webhook/.*" (401|403) .*$
   ignoreregex =
   ```
   ทดสอบ Regex กับไฟล์ Log จริง:
   ```bash
   fail2ban-regex /var/log/nginx/access.log /etc/fail2ban/filter.d/nginx-webhook-auth.conf
   ```
2. **สร้าง Jail ใน `/etc/fail2ban/jail.local`** (ผิดครบ 3 ครั้งใน 60 วินาที สั่งแบน IP ทันทีนาน 1 ชั่วโมง = 3,600 วินาที พร้อมตั้ง `ignoreip` ป้องกันการแบนทีมงานตัวเองซ้ำ):
   ```ini
   [DEFAULT]
   ignoreip = 127.0.0.1/8 ::1 192.168.1.100

   [nginx-webhook-auth]
   enabled  = true
   port     = http,https
   filter   = nginx-webhook-auth
   logpath  = /var/log/nginx/access.log
   maxretry = 3
   findtime = 60
   bantime  = 3600
   ```
3. **รีสตาร์ท ตรวจสอบรายการแบน และคำสั่งปลดล็อก IP กรณีเกิด False Positive (`unbanip`):**
   ```bash
   sudo systemctl restart fail2ban

   # 1. เช็กสถานะและดูรายชื่อ Banned IP list
   sudo fail2ban-client status nginx-webhook-auth

   # 2. สั่งปลดแบน IP ทันที (คืนค่า 1 แปลว่าปลดบล็อกสำเร็จ)
   sudo fail2ban-client set nginx-webhook-auth unbanip 192.168.1.100
   ```

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/02 - SIEM, Logs & Sigma Rules/คู่มือ ModSecurity WAF & การจูน OWASP CRS ลด False Positive ร่วมกับ ELK KQL, Splunk SPL & Slack Alert.md | Tags: devsecops, elk-stack, false-positive, modsecurity, owasp-crs, slack, splunk, waf-tuning | โยงถึง: -]

# 🛡️ คู่มือตั้งค่า `ModSecurity WAF`, การทำ Surgical Tuning บน `OWASP CRS` & วิเคราะห์ False Positive บน ELK/Splunk/Slack

---

## 1. Custom Rules บน `ModSecurity` สำหรับสกัด Encoded Path & Double URL Encoding

ใช้ Transformation `t:urlDecodeUni` และ `t:normalizePath` บังคับถอดรหัสและยุบรวม `.`/`..` ก่อนตรวจจับ พร้อมตรวจ `REQUEST_URI_RAW` เพื่อสกัด Double Encoding (`%252F`):

```apache
# เปิดบันทึก Audit Log เป็น JSON เพื่อให้ส่งเข้า ELK / Splunk ได้ทันทีโดยไม่ต้องเขียน Grok
SecAuditLogFormat JSON

# Rule 1: ป้องกัน Encoded / Path Traversal เข้าสู่หน้า Admin Console
SecRule REQUEST_URI "@rx (?:/|\\|%2f|%5c)(?:system|manager)(?:/|\\|%2f|%5c)console" \
    "id:990001,\
    phase:1,\
    deny,\
    status:403,\
    t:none,t:urlDecodeUni,t:normalizePath,t:lowercase,\
    log,msg:'Critical: Encoded Management Interface Access Attempt',\
    tag:'attack-lfi',\
    tag:'attack-bypass'"

# Rule 2: ดักจับ Double URL Encoding (%252F / %252E / %255C) จาก REQUEST_URI_RAW โดยตรง
SecRule REQUEST_URI_RAW "@rx %(?:25)+(?:2f|2e|5c)" \
    "id:990002,\
    phase:1,\
    deny,\
    status:403,\
    t:none,t:lowercase,\
    log,msg:'Critical: Double URL Encoding Bypass Attempt'"
```

---

## 2. การจูน `OWASP Core Rule Set (CRS)` แบบผ่าตัดเฉพาะจุด (`Surgical Rule Tuning`)

- **เริ่มจาก `Paranoia Level 1 (PL1)`** ในโหมด `SecRuleEngine DetectionOnly` เป็นเวลา 1–2 สัปดาห์ ก่อนปรับเป็น `PL2` และสลับเป็น `SecRuleEngine On`
- **กฎเหล็ก:** ห้ามใช้ `SecRuleRemoveById` ปิดกฎทิ้งแบบ Global เด็ดขาด! ให้วาง Custom Exception (ใช้ ID `10000+` ก่อนโหลด CRS) ดังนี้:

```apache
# เทคนิค A: ยกเว้นเฉพาะ Parameter ที่มีปัญหา (เช่น อนุญาตอักขระพิเศษเฉพาะในช่อง description ของหน้า /api/update)
SecRule REQUEST_FILENAME "@streq /api/update" \
    "id:10001,phase:1,pass,nolog,\
    ctl:ruleRemoveTargetById=942100;ARGS:description"

# เทคนิค B: ยกเว้นกลุ่มกฎ XSS เฉพาะบน Path หลังบ้านที่ต้องรับ JSON/HTML
SecRule REQUEST_FILENAME "@beginsWith /admin/dashboard/" \
    "id:10002,phase:1,pass,nolog,\
    ctl:ruleRemoveById=941100-941199"

# เทคนิค C: ปรับเป็นโหมดบันทึก Log อย่างเดียว (DetectionOnly) เฉพาะ IP ของเครื่องสแกน DAST ในท่อ CI/CD
SecRule REMOTE_ADDR "@ipMatch 10.0.5.50" \
    "id:10003,phase:1,pass,nolog,\
    ctl:ruleEngine=DetectionOnly"
```
*(หากใช้ซอฟต์แวร์สำเร็จรูป เช่น WordPress หรือ Nextcloud ให้เปิด Built-in Exclusion ในไฟล์ `crs-setup.conf` เช่น `setvar:tx.crs_exclusions_wordpress=1`)*

---

## 3. คำสั่งล่า False Positive & ตั้ง Spike Alert บน `ELK Stack` และ `Splunk`

> 💡 **หลักการแยกแยะแฮกเกอร์ออกจากระบบพัง (False Positive Spike):** หากบล็อก `403` พุ่งสูงจาก **`1 IP` เดียวรัวๆ** มักเป็นการสแกนโจมตีจริง แต่หากกฎเดิมบล็อกบน URI เดียวกันจาก **`> 10 Unique IPs` ของผู้ใช้ทั่วไปพร้อมกันใน 5 นาที** มักเกิดจากฝั่งแอปพลิเคชันเพิ่งอัปเดตฟีเจอร์แล้วชนกฎ WAF!

### 3.1 Kibana Query Language (`KQL`) บน ELK Stack
```text
# 1. หา Rule ที่สั่งบล็อก 403 บ่อยที่สุด (นำ transaction.messages.details.ruleId ไปทำกราฟ)
transaction.response.status: 403 AND transaction.messages.message: *

# 2. เจาะลึกดูค่าพารามิเตอร์ต้นตอที่สะกิดกฎ (เช่น Rule 941100 XSS)
transaction.messages.details.ruleId: "941100" AND _exists_: transaction.messages.details.data
```

### 3.2 Splunk `SPL` (ค้นหา Top Noise Rules & ตั้ง Scheduled Spike Alert ทุก 5 นาที)
```spl
index=waf_logs sourcetype=modsecurity transaction.response.status=403
| stats dc(transaction.clientIp) AS UniqueIPs, count BY transaction.messages{}.details.ruleId, transaction.request.uri
| where count > 50 AND UniqueIPs > 10
| sort - count
```

### 3.3 ตัวอย่าง Actionable Slack Block Kit Payload สำหรับแจ้งเตือน WAF Spike
```json
{
  "blocks": [
    {
      "type": "header",
      "text": { "type": "plain_text", "text": "🚨 WAF Spike Alert: Potential False Positive!", "emoji": true }
    },
    {
      "type": "section",
      "fields": [
        { "type": "mrkdwn", "text": "*Rule ID:*\n941100 (XSS)" },
        { "type": "mrkdwn", "text": "*URI:*\n/api/v1/update-profile" },
        { "type": "mrkdwn", "text": "*Unique IPs Blocked:*\n45 IPs" },
        { "type": "mrkdwn", "text": "*Time Window:*\nLast 5 mins" }
      ]
    },
    {
      "type": "actions",
      "elements": [
        {
          "type": "button",
          "text": { "type": "plain_text", "text": "🔍 Investigate in SIEM" },
          "url": "https://siem.example.com/dashboard/waf-triage"
        }
      ]
    }
  ]
}
```

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/02 - SIEM, Logs & Sigma Rules/รับมือ AI สร้าง 948 Linux Kernel LPE Exploits ใน 30 ชม. - กฎตรวจจับ Splunk SPL, Sentinel KQL, SOAR & MITRE Linux.md | Tags: ai-exploit-generation, breach-simulation, kernel-exploit, linux-lpe, mitre-attack, sentinel-kql, soar, splunk-spl | โยงถึง: คู่มือ kubernetes immutable infrastructure, checkov ci, opa rego + unit test & gatekeeper สกัด linux lpe]

# 🚨 รับมือ AI สร้าง 948 Linux Kernel LPE Exploits ใน 30 ชม.: กฎตรวจจับ `Splunk SPL`, `Sentinel KQL`, `SOAR` & `MITRE Linux`

> **แหล่งอ้างอิงข่าวกรอง:** รายงานจาก The Hacker News (*"OpenAI AI Pipeline Generates 948 Linux LPE Exploits in 30 Hours"*, พ.ย. 2569) เปิดเผยผลการทดสอบ AI Pipeline แบบ Multi-Agent บน Linux Kernel ในเดือนตุลาคม 2569 ที่สามารถค้นหาช่องโหว่ ยืนยันผล และสร้าง Working Root Exploit แบบอัตโนมัติ (End-to-End) ในเวลาเพียง **30 ชั่วโมง**

---

## 1. สรุปตัวเลขวิจัย OpenAI Multi-Agent Pipeline & นัยสำคัญเชิงยุทธศาสตร์

### 1.1 สถาปัตยกรรม 3-Agent Pipeline และผลลัพธ์ใน 30 ชั่วโมง
1. **Vulnerability Discovery Agent:** วิเคราะห์ซอร์สโค้ด Linux Kernel เพื่อค้นหาช่องโหว่ระดับหน่วยความจำและ Concurrency เช่น `Race Condition`, `Buffer Overflow`, และ `Use-After-Free (UAF)` ➔ พบ **Candidate Vulnerabilities 2,308 รายการ**
2. **Verification Agent:** ทดสอบจำลองช่องโหว่จริงใน Sandbox ➔ ยืนยันจำลองได้จริง **1,724 รายการ** (อัตราความสำเร็จ **74.7%**)
3. **Exploit Generation Agent:** พัฒนา Working Exploit อัตโนมัติ ➔ สร้าง **Information Disclosure PoC 291 รายการ** และสร้าง **Local Privilege Escalation (`LPE`) Exploit ที่ยกสิทธิ์จาก User ธรรมดาเป็น `Root` ได้จริงถึง 948 รายการ** โดยไม่ต้องมีสิทธิ์พิเศษล่วงหน้า
- **ต้นทุนการผลิต:** ค่าใช้จ่ายรวมประมาณ **~$1.21 ล้านดอลลาร์สหรัฐ** หรือเฉลี่ยเพียง **~$1,279 ต่อ 1 LPE Exploit**

### 1.2 จุดเปลี่ยนกระบวนทัศน์ด้านการป้องกัน (Paradigm Shift in Defense)
- **Commoditization of Exploits (การผลิตอาวุธไซเบอร์ระดับอุตสาหกรรม):** ต้นทุน ~$1,279 ต่อ Exploit ถูกกว่าราคา Zero-Day ในตลาดมืดหลักแสน–ล้านดอลลาร์อย่างมหาศาล ทำให้กลุ่มอาชญากรขนาดกลางหรือ Hacktivist เข้าถึงอาวุธระดับ Kernel ได้โดยไม่ต้องพึ่งแฮกเกอร์ระดับ Elite
- **Zero-Day Window หดสั้นจนวิกฤต:** ช่องว่างเวลาตั้งแต่พบช่องโหว่จนถึงขั้น `Weaponization` หดเหลือระดับชั่วโมง กระบวนการ Patch Management แบบรอรอบ Maintenance ตามปกติไม่สามารถป้องกันได้ทันท่วงที
- **เปลี่ยนจาก Signature สู่ Behavioral-Based Analytics & Assume Breach:** AI สามารถปรับเปลี่ยนโครงสร้างโค้ด Exploit ได้นับร้อยรูปแบบ (`Polymorphic`) การพึ่งพา File Hash จึงไร้ผล ต้องออกแบบระบบบนสมมติฐานว่า *"User ธรรมดาถูกเจาะแล้วแน่นอน"* (บังคับใช้ `SELinux`, `AppArmor`, `seccomp`, `gVisor` / `Kata Containers`) และดักจับที่ **พฤติกรรมระดับ Process & Syscall** ร่วมกับระบบ **Automated Containment (`SOAR`)**

---

## 2. แนวทางออกแบบ Behavioral Detection Rules บน EDR / SIEM (6 แกนหลัก)

1. **การเปลี่ยนแปลงสิทธิ์ (`UID/GID`) แบบข้ามขั้นตอน:** Kernel Exploit (เช่น UAF / Race Condition) มักแก้ไขโครงสร้าง `cred` ในหน่วยความจำเพื่อเปลี่ยน `UID > 0` เป็น `Root (UID 0)` โดยไม่ผ่าน `sudo`, `su`, หรือ `pkexec` (อาศัย Telemetry จาก Process Execution & Syscalls `setuid`, `setresuid`)
2. **การ Spawn Root Shell จาก Process ที่ไม่น่าเชื่อถือ:** จับความผิดปกติของ `Parent-Child Process` เมื่อ `/bin/bash`, `/bin/sh`, หรือ `/bin/dash` ถูกรันด้วยสิทธิ์ `root` แต่มี Parent Process เป็น User ทั่วไปหรือ Service Account (เช่น `www-data`, `nginx`, `apache`, `mysql`)
3. **การสร้างหรือแก้ไขไฟล์ `SUID/SGID` ผิดปกติ (Post-Exploitation):** ดักจับคำสั่ง `chmod +s`, `chmod 4755` หรือ FIM พบไฟล์ที่มี SUID bit ถูกสร้างในโฟลเดอร์ชั่วคราวที่ทุกคนเขียนได้ (`/tmp`, `/dev/shm`, `/var/tmp`)
4. **สัญญาณความไม่เสถียรของ Kernel (`Pre-Exploitation`):** ก่อน AI Exploit จะจูน Memory Layout สำเร็จ มักทิ้งร่องรอยใน `syslog` หรือ `dmesg` เช่น `segmentation fault`, `general protection fault`, `kernel BUG`, หรือ `Oops` ซ้ำๆ จาก Process เดียวกันในช่วงสั้นๆ (เช่น 5 ครั้งภายใน 1 นาที)
5. **การโหลด Kernel Module ที่ไม่ได้รับอนุญาต (`LKM Abuse`):** ดักจับการรัน `insmod`, `modprobe` หรือการเรียก Syscall `init_module()` จาก Session ที่ไม่ใช่ผู้ดูแลระบบตัวจริง หรือโมดูลที่ไม่มี Digital Signature
6. **การเขียนทับไฟล์ระบบควบคุมสิทธิ์:** เฝ้าระวังการแก้ไข `/etc/passwd`, `/etc/shadow`, หรือ `/etc/sudoers` โดย Process ที่ไม่ใช่ Package Manager (`apt`, `dpkg`, `yum`, `rpm`) หรือเครื่องมือจัดการสิทธิ์มาตรฐาน

---

## 3. ชุดคำสั่งตรวจจับพร้อมใช้งานบน `Splunk (SPL)` และ `Microsoft Sentinel (KQL)`

### 3.1 ตัวอย่างกฎตรวจจับบน Splunk (`SPL`)

#### 🔹 Rule 1: ตรวจจับการ Spawn Shell (`bash` / `sh` / `dash`) ด้วยสิทธิ์ `root` จาก User ธรรมดาหรือ Service Account
```spl
index=linux sourcetype=syslog (ProcessName="bash" OR ProcessName="sh" OR ProcessName="dash") 
| eval parent_user=coalesce(ParentUser, parent_uid) 
| search User="root" AND parent_user!="root" AND parent_user!="systemd" 
| table _time host User parent_user ParentProcessName ProcessName CommandLine
| sort - _time
```

#### 🔹 Rule 2: ตรวจจับการสร้างไฟล์ที่มี `SUID Bit` ใน Directory ชั่วคราว (`/tmp`, `/dev/shm`, `/var/tmp`)
```spl
index=linux EventType="FileCreation" (Path="/tmp/*" OR Path="/dev/shm/*" OR Path="/var/tmp/*")
| search Commandline="*chmod*+s*" OR Commandline="*chmod*4755*"
| table _time host User Commandline Path
| sort - _time
```

### 3.2 ตัวอย่างกฎตรวจจับบน Microsoft Sentinel / Defender for Endpoint (`KQL`)

#### 🔹 Rule 1: ตรวจจับการเปลี่ยนสิทธิ์ User เป็น `Root` กะทันหันนอกเหนือจากเครื่องมือมาตรฐาน (`sudo`, `su`, `pkexec`)
```kql
DeviceProcessEvents
| where TimeGenerated > ago(1h)
| where OSFamily == "Linux"
| where ProcessCommandLine has_any ("setuid(0)", "setresuid(0)") 
    and not(ParentProcessName has_any ("sudo", "su", "pkexec", "systemd"))
| project TimeGenerated, DeviceName, AccountName, InitiatingProcessAccountName, ProcessCommandLine, ParentProcessName
| sort by TimeGenerated desc
```

#### 🔹 Rule 2: ตรวจจับความพยายามแก้ไขไฟล์ระบบสำคัญ (`/etc/passwd`, `/etc/shadow`, `/etc/sudoers`)
```kql
DeviceFileEvents
| where TimeGenerated > ago(1h)
| where OSFamily == "Linux"
| where ActionType == "FileCreated" or ActionType == "FileModified"
| where FolderPath in ("/etc/passwd", "/etc/shadow", "/etc/sudoers")
| where InitiatingProcessName !in ("/usr/bin/apt", "/usr/bin/dpkg", "/usr/bin/yum", "/usr/bin/rpm")
| project TimeGenerated, DeviceName, AccountName, InitiatingProcessName, FolderPath, ActionType
| sort by TimeGenerated desc
```

---

## 4. สถาปัตยกรรม `SOAR Playbook` ตัดวงจร Linux LPE อัตโนมัติ (Automated Response)

เนื่องจาก AI ทำงานเร็วกว่าเวลาตอบสนองของมนุษย์ ระบบ SOAR ต้องตัดวงจร Kill Chain ทันทีที่ได้รับ High-Confidence Alert:

1. **ขั้นที่ 1 — Isolation & Network Containment (`< 5 วินาที`):**
   - สั่งการผ่าน API ของ EDR หรือ Network Gateway เพื่อ **Isolate Host** ทันที สกัดไม่ให้ผู้โจมตีใช้สิทธิ์ Root ทำ `Lateral Movement` ใน Internal Network
   - *Verification:* สถานะ Host บน EDR Console เปลี่ยนเป็น `Isolated State` และไม่สามารถ `ping` ออกภายนอกได้
2. **ขั้นที่ 2 — Process Termination & Memory Dump (`ภายใน 10 วินาที`):**
   - สั่ง `Kill` ทั้ง Process ต้นเหตุและ Child Processes ทั้งหมดที่ AI Exploit สร้างขึ้น พร้อมสั่งดึง **Memory Dump** ของ Process เก็บขึ้นเซิร์ฟเวอร์สำรองอัตโนมัติให้ทีม DFIR วิเคราะห์โครงสร้าง Exploit
   - *Verification:* EDR Log ยืนยันสถานะ Process `terminated` และมีไฟล์ Dump ถูกจัดเก็บบน SIEM/Storage เรียบร้อย
3. **ขั้นที่ 3 — Session Revocation & Account Lock (`ภายใน 15 วินาที`):**
   - ตัดการเชื่อมต่อ `Active Sessions / SSH Sessions` ทั้งหมดของบัญชีที่ถูกเจาะ ล็อกบัญชีชั่วคราว และตรวจสอบไฟล์ `~/.ssh/authorized_keys` ว่ามี Public Key แปลกปลอมถูกเพิ่มเข้ามาในกรอบเวลาใกล้เคียงหรือไม่ หากพบให้ลบทันที
   - *Verification:* ตรวจด้วยคำสั่ง `who` หรือ `last` ว่าไม่มี Session ค้างอยู่ และบัญชีถูกล็อกสถานะแล้ว
4. **ขั้นที่ 4 — Incident Ticket Creation & SOC Notification (`ทันที`):**
   - เปิด Ticket บนระบบ Incident Management (`Jira` / `ServiceNow`) แนบหลักฐานครบชุด (Alert Details, Affected Host, Process Tree, User Account) พร้อมยิงแจ้งเตือนด่วนเข้า `Slack`, `Webhook`, หรือ `PagerDuty`

---

## 5. แนวทางการทดสอบ SOAR Playbook & เครื่องมือ Open-Source BAS บน Linux อย่างปลอดภัย

### 5.1 ขั้นตอนการจำลองเหตุการณ์ (Safe Testing Workflow)
1. **จัดเตรียม Testbed แยกเครือข่าย (`Staging / Lab Environment`):** สร้าง Linux VM หรือ Test Container ที่ผูกกับ EDR/SIEM ตัวทดสอบใน Network Segment ที่แยกขาดจาก Production เด็ดขาด
2. **จำลองพฤติกรรม (`Safe Event Injection`):** **หลีกเลี่ยงการรัน Kernel Exploit ของจริง** (เพื่อป้องกัน `Kernel Panic`) ให้ใช้เครื่องมือจำลองพฤติกรรม (Behavioral Simulation) หรือยิง Test Alert ที่ตรงเงื่อนไข Rule แทน
3. **ตรวจสอบการทำงานของ Playbook (`Automated Execution`):** เช็ก Execution Log บนหน้าจอ SOAR ว่าทุกขั้นรันผ่านโดยไม่มี Error
4. **ตรวจสอบผลลัพธ์ (`Validation`):** ยืนยันว่าเครื่องใน Lab ถูก Isolate จริง, Process ถูก Kill, และมี Ticket ถูกสร้างขึ้นอัตโนมัติ

### 5.2 เครื่องมือ Open-Source มาตรฐานสำหรับ Breach & Attack Simulation (`BAS`)
- **1. Atomic Red Team (โดย Red Canary):** คลังชุดทดสอบ (`Test Library`) อ้างอิงตามกรอบ MITRE ATT&CK แยกเป็นเทคนิคย่อยของ Linux ชัดเจน (Privilege Escalation, Persistence, Defense Evasion) สั่งรันทีละคำสั่งแบบแยกส่วน (`Atomic`) ผ่าน Bash/CLI ได้ปลอดภัย ไม่ลุกลาม
- **2. MITRE Caldera:** แพลตฟอร์ม Automated Adversary Emulation จากองค์กร MITRE จำลองตัวเป็น C2 ปล่อย Agent ขนาดเล็กลงเครื่องเป้าหมายใน Lab เพื่อรันแคมเปญจำลองพฤติกรรมผู้โจมตีอัตโนมัติ วัดความเร็วการตรวจจับของ EDR/SIEM + SOAR
- **3. OpenBAS (Open Breach and Attack Simulation):** แพลตฟอร์มวางแผนจำลองการโจมตีและซ้อมรับมือวิกฤตไซเบอร์ (`Crisis Exercises`) รองรับการทำ `Security Controls Validation` ทั้งระดับ Host และ Network

---

## 6. ตาราง Mapping เทคนิค Linux LPE เข้ากับ `MITRE ATT&CK` & แนวคิด SIEM Rule

| MITRE Tactic | Technique & ID | คำอธิบายพฤติกรรมบน Linux | แนวคิดการเขียน Detection Rule (SIEM / Log Query) |
|---|---|---|---|
| **Execution (`TA0002`)** | `T1059.004` — Command & Scripting Interpreter: Unix Shell | การเรียกใช้ `bash`, `sh`, `zsh` ผ่านเครื่องมือหรือสคริปต์ผิดปกติ | ตรวจจับเมื่อ `/bin/sh` หรือ `/bin/bash` ถูกเรียกมาจากโปรเซสฝั่ง Server (เช่น Web Server หรือ Database Service) |
| **Execution (`TA0002`)** | `T1204.002` — User Execution: Malicious File | การหลอกล่อหรือสั่งรันไฟล์ไบนารี/สคริปต์อันตรายในเครื่อง | ตรวจจับการสั่ง Execute ไฟล์ที่เพิ่งถูกสร้างใหม่ใน `/tmp`, `/var/tmp`, หรือ `/dev/shm` |
| **Privilege Escalation (`TA0004`)** | `T1068` — Exploitation for Privilege Escalation | การใช้ช่องโหว่ระดับ Kernel (เช่น Race Condition, UAF) ยกสิทธิ์เป็น `Root` | ตรวจจับ `syslog` / `dmesg` ที่เกิด `general protection fault` หรือ `segmentation fault` ซ้ำๆ ร่วมกับการเปลี่ยน `UID` เป็น `0` |
| **Privilege Escalation (`TA0004`)** | `T1548.001` — Abuse Elevation Control: Setuid & Setgid | การสร้างหรือตั้งค่าไฟล์ให้มี `SUID/SGID Bit` เพื่อคงสิทธิ์ระดับสูง | ดักจับคำสั่ง `chmod +s` หรือ `chmod 4755` โดยเฉพาะในโฟลเดอร์ชั่วคราว (`/tmp`, `/dev/shm`) |
| **Defense Evasion (`TA0005`)** | `T1070.003` — Indicator Removal: Clear Command History | การลบประวัติคำสั่ง (`history -c` หรือลบ `.bash_history`) | ดักจับคำสั่ง `history -c`, `unset HISTFILE`, หรือการ Truncate ไฟล์ `.bash_history` |
| **Defense Evasion (`TA0005`)** | `T1562.001` — Impair Defenses: Disable or Modify Tools | การพยายามปิดการทำงานของระบบเก็บ Log หรือ EDR Agent | ตรวจจับเหตุการณ์ `Service Stop` หรือการ Kill โปรเซสของ `auditd`, `rsyslog`/`syslog`, และ EDR Agent |
| **Persistence (`TA0003`)** | `T1098.004` — Account Manipulation: SSH Authorized Keys | การฝัง Public Key ของผู้โจมตีลงใน `~/.ssh/authorized_keys` | ตรวจจับการสร้างหรือแก้ไขไฟล์ `~/.ssh/authorized_keys` โดยโปรเซสที่ไม่ใช่เครื่องมือดูแลระบบที่ได้รับอนุญาต |
| **Credential Access (`TA0006`)** | `T1003.008` — OS Credential Dumping: `/etc/passwd` & `/etc/shadow` | การแอบอ่าน คัดลอก หรือแก้ไขไฟล์รหัสผ่านของระบบ Linux | ตรวจจับการเข้าถึง `/etc/shadow` หรือการแก้ไข `/etc/passwd` และ `/etc/sudoers` นอกเหนือจาก Package Manager |

> 🔗 **อ่านต่อด้านสถาปัตยกรรมป้องกันเชิงรุกบน Container & Kubernetes:**
> - คู่มือ Kubernetes Immutable Infrastructure, Checkov CI, OPA Rego + Unit Test & Gatekeeper สกัด Linux LPE

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/02 - SIEM, Logs & Sigma Rules/สถาปัตยกรรม Wazuh + ELK Stack - ระบบ SIEM-XDR & Data Pipeline แบบเรียลไทม์.md | Tags: data-engineering, elasticsearch, elk-stack, filebeat, kibana, logstash, siem, wazuh, xdr | โยงถึง: คู่มือ wazuh active response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & powershell stdin]

# 📡 สถาปัตยกรรม Wazuh + ELK Stack: ระบบ SIEM/XDR โอเพนซอร์ส & มุมมอง Real-Time Data Pipeline (ETL)

> การผสาน **Wazuh** เข้ากับ **ELK (Elastic Stack)** ช่วยสร้างแพลตฟอร์มเฝ้าระวังความปลอดภัยระดับองค์กร (**SIEM**) และตรวจจับ/ตอบสนองภัยคุกคาม (**XDR**) แบบโอเพนซอร์สที่รองรับข้อมูลระดับ Terabytes–Petabytes ได้แบบเรียลไทม์

---

## 1. สถาปัตยกรรมการไหลของข้อมูล (End-to-End Data Flow)

```mermaid
flowchart LR
    A["Wazuh Agents\n(Linux / Windows / macOS / Cloud)"] --> B["Wazuh Manager\n(Decoders + Rules Engine)"]
    B -->|"alerts.json"| C["Filebeat\n(Lightweight Shipper)"]
    C --> D["Logstash (Optional)\n(Filter / GeoIP Enrichment)"]
    C --> E["Elasticsearch / Wazuh Indexer\n(Inverted Index Storage)"]
    D --> E
    E --> F["Kibana / Wazuh Dashboard\n(MITRE ATT&CK, PCI DSS, Hunting)"]
```

1. **Wazuh Agents:** ติดตั้งบนเครื่องปลายทางเพื่อเก็บ System/App Logs, ตรวจจับการดัดแปลงไฟล์ (**FIM**), ตรวจหา Rootkit และสแกนช่องโหว่ส่งกลับไปที่ศูนย์กลาง
2. **Wazuh Manager:** ถอดรหัสข้อมูลดิบด้วย **Decoders** แล้วเทียบกับ **Rules Engine** เมื่อพบร่องรอยผิดปกติจะสร้างแจ้งเตือนลงไฟล์ `alerts.json`
3. **Filebeat:** ติดตั้งอยู่บนเครื่อง Wazuh Manager ทำหน้าที่อ่าน `alerts.json` แล้วส่งต่ออย่างปลอดภัยไปยัง Backend
4. **Logstash (ตัวเลือกเสริม):** เครื่องจักรประมวลผลตรงกลางสำหรับกรองขยะ แยกฟิลด์ หรือเพิ่มบริบท (**Enrichment** เช่น แปลง IP เป็นพิกัดภูมิศาสตร์ **GeoIP**) รวมถึงรับ Log จากระบบอื่นอย่าง Firewall, Suricata หรือ Zeek มารวมกัน
5. **Elasticsearch:** จัดเก็บและสร้างดัชนีแบบ **Inverted Index** ทำให้ค้นหาข้อความ (Full-text Search) ในกองข้อมูลมหาศาลได้ในเสี้ยววินาที
6. **Kibana (+ Wazuh Plugin):** หน้าจอ Dashboard สำเร็จรูปพร้อมแผนที่ **MITRE ATT&CK**, รายงานมาตรฐาน **PCI DSS** และการบริหารจัดการช่องโหว่

---

## 2. จุดเปลี่ยนสำคัญตั้งแต่ Wazuh 4.3+ (Native Stack vs ELK ดั้งเดิม)

จากการปรับเปลี่ยนสัญญาอนุญาต (Licensing) ของฝั่ง Elastic ทาง Wazuh จึงพัฒนา Native Stack ของตัวเองขึ้นมาจากฐานของ **OpenSearch**:
- **`Wazuh Indexer`** (ทำหน้าที่แทน Elasticsearch)
- **`Wazuh Dashboard`** (ทำหน้าที่แทน Kibana)

### แนวทางตัดสินใจเลือกใช้งาน
- **กรณีองค์กรมีคลัสเตอร์ ELK เดิมอยู่แล้ว:** สามารถเชื่อมต่อ Wazuh เข้ากับ ELK เดิมได้ไร้รอยต่อ เพียงตั้งค่า `Filebeat` บน Wazuh Manager ให้ชี้ไปยังโหนด Elasticsearch และติดตั้งปลั๊กอิน Wazuh บน Kibana
- **กรณีสร้างระบบใหม่ตั้งแต่ศูนย์ (Greenfield):** แนะนำให้ติดตั้ง **Wazuh Indexer + Wazuh Dashboard** ของมันเองโดยตรง เพราะเป็นโอเพนซอร์สฟรี 100% และจูนโครงสร้างข้อมูลให้เข้ากับ Wazuh มาตั้งแต่ต้น

---

## 3. มุมมองด้านวิศวกรรมข้อมูล (Data Engineering & ETL Pipeline Lens)

หากมองผ่านเลนส์ของสาย **Data Engineering** ระบบชุดนี้คือสถาปัตยกรรม **Real-Time ETL Pipeline** สำหรับข้อมูลอนุกรมเวลา (**Time-Series Data**):

| องค์ประกอบ | บทบาทด้าน Data Engineering | กลไกการทำงานหลัก |
| :--- | :--- | :--- |
| **Wazuh** | **Data Collection & Normalization** | รวบรวม Unstructured Raw Logs มาสกัดฟิลด์ผ่าน Decoder และแปลงให้อยู่ในโครงสร้าง JSON มาตรฐานเดียวกัน |
| **Filebeat & Logstash** | **Data Routing, Cleansing & Enrichment** | ลำเลียงข้อมูลน้ำหนักเบา คัดกรองข้อมูลขยะ และเติมคุณค่าข้อมูล (เช่น GeoIP, Threat Intel Lookup) |
| **Elasticsearch** | **Big Data NoSQL Storage & Indexing** | จัดเก็บแบบ Non-relational ด้วย **Inverted Index** รองรับการสืบค้นเงื่อนไขซับซ้อนระดับ Petabytes |
| **Kibana** | **BI Visualization & ML Analytics** | ทำ Data Aggregation สรุปสถิติ สร้างกราฟแนวโน้ม (Trend Analysis) และรัน **Anomaly Detection** ด้วย Machine Learning |

---

## 4. ตัวอย่างการประยุกต์ใช้งานจริงทางไซเบอร์

1. **Advanced Threat Hunting:** เชื่อมโยง Access Log ของเว็บเซิร์ฟเวอร์เข้ากับ Endpoint Alert ของ Wazuh เพื่อดูว่าการยิง XSS (`alert(1)`) หรือ LFI ถูกลุกลามต่อจนกลายเป็น Remote Code Execution (RCE) บนโฮสต์หรือไม่
2. **Active Response (การตอบสนองอัตโนมัติ):** สั่งให้ Wazuh บล็อก IP ผู้โจมตีผ่าน `iptables` / `netsh` อัตโนมัติทันทีที่เกิด Alert ระดับวิกฤต (ดูคู่มือตั้งค่าเต็มใน คู่มือ Wazuh Active Response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & PowerShell STDIN)
3. **Unified Log Correlation:** รวม Log จาก Firewall, AWS CloudTrail และ Wazuh Endpoint ไว้ในคลัสเตอร์เดียวกันเพื่อไล่เรียงเส้นทางการโจมตีตั้งแต่ต้นจนจบ

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/03 - Zero Trust & Firewall/สถาปัตยกรรม 3-2-1-1-0 Air-Gapped Cyber Vault, Cleanroom DR กู้ระบบจาก Wiper & แม่แบบร่าง TOR ด้าน Zero Trust-UEBA.md | Tags: 3-2-1-1-0, air-gapped-vault, cilium-ebpf, cleanroom-recovery, disaster-recovery, immutable-backup, micro-segmentation, tor-specification, ueba, wiper-resistance, zero-trust | โยงถึง: กรณีศึกษาเจาะระบบ rosstat (23tb) & ศาลรัสเซีย pravosudye (wiper) - กลไก low-and-slow exfiltration, ad tiering & cii defense, คู่มือจัดการความเสี่ยงคู่ค้า (third-party vrm) & แม่แบบร่าง tor ด้าน api security, sla, right to audit และบทปรับ]

# 🏦 สถาปัตยกรรม `3-2-1-1-0 Air-Gapped Cyber Vault`, `Cleanroom DR` กู้ระบบจาก Wiper & แม่แบบร่าง `TOR` ด้าน `Zero Trust`/`UEBA`

> **สมมติฐานการออกแบบ ("Assume Total Domain Compromise"):** มัลแวร์ทำลายล้าง (`Wiper Malware`) แตกต่างจาก Ransomware ตรงที่มุ่งทำลายข้อมูลและไฟล์สำรองทั้งหมดให้สิ้นซากทันทีที่ยึดสิทธิ์ `Domain Admin` ได้สำเร็จ สถาปัตยกรรมสำรองข้อมูลและเครือข่ายระดับองค์กรจึงต้องออกแบบให้ **แม้แฮกเกอร์ยึดครองระบบ Production และ Active Directory ได้ 100% ก็ยังลบข้อมูลในห้องนิรภัย (`Cyber Vault`) ไม่ได้แม้แต่ไบต์เดียว**

---

## 1. การทำ `Identity-Based Micro-Segmentation` บนเครือข่ายและ Kubernetes แบบ GitOps

เพื่อจำกัดรัศมีระเบิด (`Blast Radius`) ไม่ให้มัลแวร์ลุกลามข้ามเครื่องได้หลักหมื่นเครื่องเหมือนเคสเครือข่ายแบนราบ (`Flat Network`):

1. **จาก IP-Based สู่ Workload Identity & Labels:** บน Kubernetes ที่ IP ของ Pod เปลี่ยนตลอดเวลา ให้ประกาศ **`Default Deny All` `NetworkPolicy`** เป็น Baseline ในทุก Namespace แล้วอนุญาตเฉพาะคู่ที่ระบุ Label ชัดเจน (เช่น `app=frontend` คุยกับ `app=backend` เท่านั้น)
2. **Kernel-Level L7 Enforcement & `mTLS`:** ใช้ CNI ที่ขับเคลื่อนด้วย **eBPF** อย่าง **`Cilium`** (หรือ `Calico`) เพื่อคุมทราฟฟิกลึกถึงระดับ Layer 7 API Path (เช่น อนุญาต `GET` แต่บล็อก `POST`) คู่กับ **Service Mesh (`Istio` / `Linkerd`)** เข้ารหัส `Mutual TLS (mTLS)` ทุกการสื่อสารระหว่าง Container
3. **วงจรอัตโนมัติ 4 ขั้น (`GitOps Security Loop`):**
   - *Default Deny Baseline* ➔ *Shift-Left Policy Scan* (`OPA Gatekeeper` / `KubeLinter` บล็อก CI ทันทีหากเผลอเปิด Egress `0.0.0.0/0`) ➔ *Automated GitOps Sync* (`ArgoCD` / `Flux`) ➔ *Runtime Observability* (ส่ง Flow Logs จาก `Cilium Hubble` เข้า SIEM/SOAR เพื่อตัดการเชื่อมต่อ Pod ทันทีที่ตรวจพบพฤติกรรมรัน `nmap` สแกนพอร์ตเพื่อนร่วมคลัสเตอร์)

---

## 2. สถาปัตยกรรมห้องนิรภัย `3-2-1-1-0 Air-Gapped Immutable Cyber Vault`

ยกระดับสู่มาตรฐาน **`3-2-1-1-0`**: เก็บข้อมูล **3** สำเนา, บนสื่อ **2** ชนิดต่างกัน, อยู่นอกสถานที่ **1** ชุด, เป็น **Immutable / Air-gapped 1 ชุด**, และมีข้อผิดพลาด **0** รายการจากการทดสอบกู้คืนอัตโนมัติ

### 2.1 เกราะชั้นที่ 1 — `Immutable Storage (WORM: Write Once, Read Many)`
- **Linux Hardened Repository (สำหรับ On-Premise):** ใช้เซิร์ฟเวอร์ Linux ที่ **ไม่ได้เข้าร่วม Active Directory (`Non-Domain Joined`)**, ปิดสิทธิ์ `Root` ถาวร, และล็อกไฟล์สำรองในระดับ Filesystem ด้วยแฟล็ก `chattr +i` หรือ `XFS Block Cloning`
- **Object Lock (`Compliance Mode` สำหรับ Cloud / S3-Compatible):** เปิดโหมด `Compliance` ซึ่งปฏิเสธคำสั่ง API ลบหรือแก้ไขข้อมูลทุกรูปแบบจนกว่าจะครบ `Retention Period` แม้ผู้สั่งจะเป็นบัญชี `Cloud Root / Global Admin` เองก็ตาม
- **ป้องกันการโกงเวลา (`Time-Tampering Protection`):** แฮกเกอร์มักใช้เทคนิค *Time-travel attack* เร่งนาฬิการะบบให้ข้ามวันหมดอายุ Retention จึงต้องล็อกระบบเวลา (`NTP`) ของ Storage ให้อิงกับแหล่งเวลาฮาร์ดแวร์ที่เข้ารหัสแยกเฉพาะ ไม่อิงกับ NTP บนเครือข่ายหลักหรืออินเทอร์เน็ต

### 2.2 เกราะชั้นที่ 2 — `Pull-Based Logical Air-Gap` & `Physical Tape Vaulting`
- **กลับทิศทางจาก `Push` เป็น `Pull-Based Architecture`:** ห้ามให้ฝั่ง Production มีสิทธิ์ส่ง (`Push`) ข้อมูลเข้าหา Backup Server เด็ดขาด Firewall หน้าห้องนิรภัยต้องตั้ง **`Default Deny All Inbound`** จากเครือข่ายหลักทั้งหมด แล้วให้เซิร์ฟเวอร์ภายใน **Cyber Vault เป็นฝ่ายเปิดการเชื่อมต่อออกไปดึง (`Pull`)** ข้อมูลเข้ามาเองเฉพาะในช่วงหน้าต่างเวลาสั้นๆ (`Time-bound Backup Window` เช่น ตี 2 ถึงตี 3) เมื่อซิงก์เสร็จพอร์ตจะถูกตัดขาดทันที
- **Physical Air-Gap (`LTO Tape Vaulting`):** สำรองชุดวิกฤตลงม้วนเทป LTO แล้วสั่ง Eject นำออกจากเครื่องอ่านไปเก็บในตู้นิรภัยนอกสถานที่ (ตัดขาดทางไฟฟ้าและเครือข่าย 100%)

### 2.3 เกราะชั้นที่ 3 — `Zero Trust Vault IAM` & `Four-Eyes Principle`
- **Separate IAM Realm:** ระบบยืนยันตัวตนของ Cyber Vault ต้องแยกขาดจาก Active Directory ขององค์กร 100% พร้อมบังคับใช้ `OOBM` และ `Hardware-based MFA (FIDO2)`
- **Four-Eyes Principle (`Dual Authorization`):** คำสั่งที่มีผลกระทบรุนแรง (เช่น การอัปเดตเฟิร์มแวร์หรือการแก้ไขโครงสร้างโวลุ่ม) ต้องใช้ผู้ดูแลระบบระดับสูง **2 คนยืนยันตัวตนพร้อมกัน** จึงจะทำงานได้

---

## 3. กระบวนการทดสอบกู้คืนข้อมูลอัตโนมัติรายวัน (`Automated Recovery Verification` = `0` Errors)

เพื่อป้องกันฝันร้ายที่ไฟล์แบ็กอัปเสียหาย (`Corrupted`) หรือมีมัลแวร์แฝงตัวหลับใหลมาตั้งแต่ต้นทาง (`Sleeper Malware`):
1. **Isolated Fenced Sandbox:** ระบบสร้าง Virtual Network ปิดตายที่แยกขาดจากเครือข่าย Production 100%
2. **Read-Only Live Mount (`Instant VM Recovery`):** เมาท์อิมเมจแบ็กอัปแบบ `Read-Only` บูตขึ้นเป็น VM ใน Sandbox ทันทีโดยไม่แตะต้องข้อมูลต้นฉบับ
3. **Service-Level & Database Verification:** ไม่เช็กแค่บูต OS ติด แต่ตรวจสอบพอร์ตบริการจริง (`80`, `443`, `1433`) และรันสคริปต์ยิง `SQL Query` ยืนยันว่าตารางฐานข้อมูลไม่เกิดอาการ Corruption
4. **Deep Sleeper Malware Scanning:** นำเอนจิน Antivirus / EDR และกฎ YARA ล่าสุดเข้าไปสแกนทั้งเครื่องจำลองเพื่อหา Wiper หรือ Ransomware ที่อาจแฝงตัวมาก่อนวันแบ็กอัป
5. **Reporting & Teardown:** ทำลาย Sandbox คืนทรัพยากรและส่งรายงานยืนยันสถานะ `Recovery Point Verified (100% Clean)` ให้ทีมดูแลระบบทุกวัน

---

## 4. คู่มือกู้คืนระบบในห้องปลอดเชื้อ (`5-Phase Cleanroom Disaster Recovery`) หลัง Production ถูกทำลาย

> 🛑 **กฎเหล็กข้อที่ 1 ของ DR จากเหตุ Wiper / Ransomware:** **ห้ามนำ Immutable Backup ไปเสียบเชื่อมต่อกับเครือข่ายเดิมที่เพิ่งถูกโจมตีโดยเด็ดขาด!** เพราะมัลแวร์หรือแฮกเกอร์อาจยังฝัง Backdoor อยู่ในอุปกรณ์เครือข่ายและพร้อมทำลายระบบซ้ำทันที

1. **Phase 1 — Containment & Evidence Preservation:** ตัดขาดเครือข่าย Production เดิมทั้งหมด (`Air-gap`) เพื่อหยุดการลุกลาม และเก็บรักษาสถานะเครื่องเดิมแบบออฟไลน์ให้ทีม DFIR ดึง Log และ Memory/Disk Image หา Root Cause
2. **Phase 2 — Cleanroom Environment Provisioning (`IaC` + `Golden Images`):** ใช้ `Terraform` / `Ansible` สร้างสภาพแวดล้อมใหม่ที่สะอาดหมดจด (`Cleanroom VPC / Subnets`) และขึ้นเครื่อง OS / Application Server ใหม่จาก **Golden Image ต้นฉบับที่สะอาด** ผ่าน CI/CD (**ไม่นำ OS Image เก่าจาก Backup มาบูตใช้งานจริง** เพื่อป้องกัน Kernel Rootkit ที่ฝังตัวลึก)
3. **Phase 3 — Read-Only Mount & Threat Hunting:** เมาท์ Immutable Backup เข้าสู่ Cleanroom ในโหมด **`Read-Only` เท่านั้น** แล้วสแกนข้อมูลทั้งหมดด้วย EDR, Antivirus และ YARA Rules ล่าสุดเพื่อกำจัดมัลแวร์ที่หลับใหลอยู่ระหว่างช่วง Dwell Time
4. **Phase 4 — Tiered Restoration (กู้คืนแบบเรียงลำดับชั้น ห้ามดึงกลับพร้อมกัน):**
   - **`Tier 0 (Identity & Core Security)`:** กู้คืน/ตั้งระบบ Active Directory, DNS, และ MFA ขึ้นมาก่อนเป็นอันดับแรก **พร้อมบังคับรีเซ็ตรหัสผ่านของผู้ใช้และ Service Account ทั้งหมด (`Mass Password Reset` + หมุนคีย์ `krbtgt`)**
   - **`Tier 1 (Pure Core Data)`:** ดึงเฉพาะ **"ข้อมูลล้วนๆ" (Database Records / Files)** ที่สแกนสะอาดแล้ว เข้าสู่ Database Server ตัวใหม่ใน Cleanroom
   - **`Tier 2 (Applications)`:** นำแอปพลิเคชันที่เพิ่ง Deploy ใหม่จากโค้ดสะอาดมาเชื่อมต่อกับฐานข้อมูลและทดสอบในเครือข่ายปิด
5. **Phase 5 — Zero Trust Reconnection & 24/7 Hyper-care:** เปิดให้บริการภายใต้กฎ `Default Deny Micro-segmentation` พร้อมเฝ้าระวังระดับสูงสุด (`SOC + NTA Hyper-care 24/7`) เพื่อยืนยันว่าช่องโหว่เดิมถูกปิดสนิทแล้ว

---

## 5. แม่แบบข้อกำหนดทางเทคนิค (`TOR Specification`) ด้าน `Micro-Segmentation`, `Zero Trust` & `UEBA`

ออกแบบด้วยถ้อยคำเชิงวิศวกรรมที่ผูกกับ **เกณฑ์การทดสอบตรวจรับงานจริง (`Acceptance Testing`)** เพื่อป้องกันการตีความเลี่ยงบาลีของผู้เสนอราคา (เหมาะสำหรับองค์กรวิจัยเทคโนโลยีชีวภาพ การเงิน และโครงสร้างพื้นฐานสำคัญ):

### ส่วนที่ 1: ข้อกำหนดด้านสถาปัตยกรรมเครือข่ายและการแบ่งโซน (`Network & Micro-Segmentation`)
- **1.1** ผู้เสนอราคาจะต้องออกแบบและติดตั้งสถาปัตยกรรมเครือข่ายแบบแยกส่วนย่อย (`Micro-Segmentation`) โดยต้องสามารถแยกทราฟฟิกของฐานข้อมูลสำคัญ แอปพลิเคชันหลัก และผู้ใช้งานทั่วไปออกจากกันอย่างเด็ดขาด
- **1.2** ระบบควบคุมและกรองการรับส่งข้อมูล (`Firewall / Gateway`) จะต้องรองรับการกำหนดนโยบาย (`Policy`) ระดับแอปพลิเคชัน (`Layer 7`) และระดับตัวตนผู้ใช้งาน (`User / Workload Identity`) โดยไม่พึ่งพาเพียงการบล็อกหมายเลข IP หรือ VLAN เพียงอย่างเดียว
- **1.3** ระบบจะต้องบังคับใช้นโยบายการเชื่อมต่อขาออก (`Egress Filtering`) เป็นแบบปฏิเสธทั้งหมดเป็นค่าเริ่มต้น (`Default Deny`) และอนุญาตให้เชื่อมต่อออกได้เฉพาะแอปพลิเคชัน เซิร์ฟเวอร์ หรือโปรโตคอลที่ได้รับอนุมัติล่วงหน้า (`Allowlist`) ควบคู่กับความสามารถในการตรวจสอบทราฟฟิกเข้ารหัส (`TLS/SSL Inspection`)
- **1.4 (เกณฑ์ตรวจรับงาน):** ระหว่างการส่งมอบงาน ผู้เสนอราคาจะต้องแสดงผลการทดสอบเจาะระบบจำลอง (`Simulated Penetration Test`) เพื่อยืนยันว่าหากเครื่องในโซนผู้ใช้งานทั่วไปถูกควบคุม จะไม่สามารถเชื่อมต่อข้ามโซน (`Lateral Movement`) เข้าไปยังโซนข้อมูลสำคัญได้

### ส่วนที่ 2: ข้อกำหนดด้านสถาปัตยกรรมความน่าเชื่อถือศูนย์ (`Zero Trust Architecture`)
- **2.1** ระบบจะต้องไม่เชื่อถืออุปกรณ์หรือผู้ใช้งานใดๆ โดยปริยาย (`Never Trust, Always Verify`) ทุกการร้องขอเข้าถึงระบบภายใน ไม่ว่าจะมาจากเครือข่ายภายในหรือภายนอกองค์กร จะต้องถูกตรวจสอบตัวตนและสิทธิ์อย่างสมบูรณ์ในทุกเซสชัน
- **2.2** ผู้เสนอราคาจะต้องนำเสนอโซลูชันที่รองรับและสามารถบังคับใช้การยืนยันตัวตนแบบหลายปัจจัย (`Multi-Factor Authentication - MFA` ที่ทนทานต่อการฟิชชิง เช่น มาตรฐาน `FIDO2`) สำหรับผู้ใช้งานทุกระดับที่ต้องการเข้าถึงข้อมูลสำคัญ
- **2.3** ระบบจะต้องมีความสามารถในการตรวจสอบสถานะความปลอดภัยของอุปกรณ์ (`Device Posture Check`) เช่น ระดับแพตช์ของระบบปฏิบัติการและสถานะการทำงานของโปรแกรมป้องกันมัลแวร์/EDR ก่อนพิจารณาอนุญาตให้เข้าถึงเครือข่าย
- **2.4** ระบบบริหารจัดการสิทธิ์จะต้องรองรับการให้สิทธิ์แบบจำกัดเวลาตามความจำเป็น (`Just-In-Time Access`) และให้สิทธิ์ขั้นต่ำสุด (`Least Privilege`) โดยไม่อนุญาตให้มีการตั้งค่าสิทธิ์ผู้ดูแลระบบระดับสูงแบบถาวร (`Standing Privileges`) ทิ้งไว้สำหรับระบบที่เก็บข้อมูลสำคัญ

### ส่วนที่ 3: ข้อกำหนดด้านระบบวิเคราะห์พฤติกรรมผู้ใช้และเครือข่าย (`User and Entity Behavior Analytics - UEBA`)
- **3.1 การสร้างเส้นฐานพฤติกรรม (`Baselining`):** ระบบจะต้องใช้เทคโนโลยีปัญญาประดิษฐ์ (`AI`) หรือ `Machine Learning` ในการเรียนรู้และสร้างเส้นฐานพฤติกรรมปกติ (`Normal Behavior Baseline`) ของผู้ใช้งาน อุปกรณ์ เซิร์ฟเวอร์ และบัญชีบริการ (`Service Accounts`) ภายในองค์กรได้โดยอัตโนมัติ โดยไม่ต้องพึ่งพาการเขียนเงื่อนไขด้วยมือ (`Rule-based`) เพียงอย่างเดียว
- **3.2 การตรวจจับความผิดปกติ (`Anomaly Detection`):** ระบบจะต้องสามารถตรวจจับพฤติกรรมที่เบี่ยงเบนไปจากเส้นฐานปกติได้อย่างแม่นยำ เช่น การดาวน์โหลดหรือถ่ายโอนข้อมูลงานวิจัยและข้อมูลเชิงพาณิชย์ในปริมาณผิดปกติ (รวมถึงแบบทยอยส่งต่อเนื่อง `Low-and-Slow`), การเข้าสู่ระบบในเวลาผิดวิสัย, หรือการเข้าถึงจากพิกัดเครือข่ายที่เชื่อมโยงกันไม่ได้ในเวลาอันสั้น (`Impossible Travel`)
- **3.3 การตรวจจับภัยคุกคามภายในและการลอบขยายขอบเขต (`Insider Threat & Lateral Movement`):** ระบบจะต้องสามารถวิเคราะห์และแจ้งเตือนความพยายามยกระดับสิทธิ์ (`Privilege Escalation`) แบบผิดปกติ และการพยายามสแกนหรือเชื่อมต่อแพร่กระจายไปยังเซิร์ฟเวอร์ฐานข้อมูลข้างเคียงโดยไม่ได้รับอนุญาต
- **3.4 การประเมินความเสี่ยงและลดการแจ้งเตือนซ้ำซ้อน (`Risk Scoring & Prioritization`):** ระบบจะต้องสามารถคำนวณคะแนนความเสี่ยง (`Risk Score`) ของแต่ละพฤติกรรมหรือบัญชีผู้ใช้งานเพื่อจัดลำดับความสำคัญ และมีกลไกลดปริมาณการแจ้งเตือนที่ผิดพลาด (`False Positive`)
- **3.5 การตอบสนองอัตโนมัติและการทำงานร่วมกับระบบอื่น (`Automated Response & Integration`):** ระบบจะต้องสามารถเชื่อมต่อผ่าน API กับโครงสร้างพื้นฐานด้านความปลอดภัยหลักขององค์กร (เช่น ระบบ IAM/AD, Firewall, หรือ EDR) เพื่อสั่งระงับเหตุโดยอัตโนมัติเมื่อพบความเสี่ยงระดับวิกฤต เช่น การล็อกบัญชีชั่วคราว หรือการตัดการเชื่อมต่ออุปกรณ์ต้องสงสัยออกจากเครือข่ายทันที

> 🔗 **อ่านคู่กับกรณีศึกษาต้นทางและแม่แบบ TOR ด้าน Third-Party API Security:**
> - กรณีศึกษาเจาะระบบ Rosstat (23TB) & ศาลรัสเซีย Pravosudye (Wiper) - กลไก Low-and-Slow Exfiltration, AD Tiering & CII Defense
> - คู่มือจัดการความเสี่ยงคู่ค้า (Third-Party VRM) & แม่แบบร่าง TOR ด้าน API Security, SLA, Right to Audit และบทปรับ

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/03 - Zero Trust & Firewall/สถาปัตยกรรมเครือข่าย Spine-Leaf vs Zero Trust Architecture (Micro-segmentation).md | Tags: east-west-traffic, micro-segmentation, network-architecture, spine-leaf, zero-trust | โยงถึง: chisel - network pivoting & tunneling, bloodhound - active directory attack path management]

# 🛡️ สถาปัตยกรรมเครือข่าย Spine-Leaf vs สถาปัตยกรรม Zero Trust (MM-OS v2.0)

![สถาปัตยกรรม Spine-Leaf vs Zero Trust Architecture](../../Clippings/spine-leaf-vs-zero-trust-architecture.jpg)

---

## 1. สถาปัตยกรรม Spine-Leaf (ฝั่งซ้าย — โครงสร้างพื้นฐานความเร็วสูงสำหรับ East-West Traffic)

ใน Data Center และ Cloud ยุคใหม่ เซิร์ฟเวอร์และ Microservices ต้องคุยส่งข้อมูลหากันเองในแนวราบ (**East-West Traffic**) มากกว่าคุยออกอินเทอร์เน็ตแนวตั้ง (North-South):
- **โครงสร้าง 2 ชั้น:**
  - **Spine Switches (ชั้นแกนบน):** เปรียบเสมือนกระดูกสันหลังความเร็วสูง ทุกตัวเชื่อมต่อกับ Leaf ทุกตัวแบบ Full-Mesh
  - **Leaf Switches (ชั้นกระจายล่าง):** เชื่อมต่อลงไปยังเซิร์ฟเวอร์ (Servers / Hosts) โดยตรง
- **ข้อดีทางวิศวกรรม:** ไม่ว่าเซิร์ฟเวอร์ต้นทางจะคุยกับเซิร์ฟเวอร์ปลายทางตู้ไหน ข้อมูลจะเดินทางผ่านระยะกระโดดเท่ากันเสมอ (`Leaf ➔ Spine ➔ Leaf`) ทำให้ Latency ต่ำและคาดการณ์ได้แม่นยำ
- **โจทย์ใหญ่ด้านความปลอดภัย:** เมื่อทราฟฟิกแนวราบ (**East-West Traffic**) วิ่งถึงกันได้รวดเร็วมาก หากผู้โจมตียึดเซิร์ฟเวอร์ได้เพียง 1 เครื่อง (เช่น ใช้ Chisel หรือ BloodHound) เขาก็จะกระจายตัวข้ามเครื่อง (**Lateral Movement**) ไปยังเครื่องอื่นใน Data Center ได้อย่างรวดเร็ว หากไม่มีระบบควบคุมสิทธิ์ภายใน!

---

## 2. สถาปัตยกรรม Zero Trust (ฝั่งขวา — เกราะป้องกันการเคลื่อนที่แนวราบ)

เพื่อปิดจุดอ่อนของเครือข่ายแบบเดิมที่ "ไว้ใจทุกเครื่องที่อยู่ในวง LAN เดียวกัน" **Zero Trust Architecture (NIST SP 800-207)** จึงยึดหลักการเหล็กว่า:
> **"Never Trust, Always Verify — ไม่เคยไว้วางใจ ต้องตรวจสอบเสมอ"**

### ลำดับการทำงาน 3 ด่านของ Zero Trust (ตามแผนภาพฝั่งขวา)
1. **การตรวจสอบตัวตนและสุขภาพอุปกรณ์ (`Identity & Device Verification`):**
   - ทุกครั้งที่ **ผู้ใช้และอุปกรณ์ (`Users & Devices`)** ร้องขอเข้าถึงทรัพยากร ระบบต้องตรวจสอบทั้งตัวตนผู้ใช้ (Phishing-Resistant MFA / Passkeys) และสถานะความปลอดภัยของเครื่อง (Device Posture เช่น เปิด EDR อยู่หรือไม่ แพตช์ล่าสุดหรือยัง)
2. **จุดตัดสินใจและบังคับใช้นโยบาย (`Policy Engine / Policy Enforcement Point - PEP`):**
   - ประเมินความเสี่ยงแบบไดนามิกตาม **นโยบายความปลอดภัย (`Access Policies`)** และหลักสิทธิ์ขั้นต่ำสุด (**Least Privilege**) เฉพาะงานนั้นๆ เท่านั้น
3. **การแบ่งส่วนเครือข่ายย่อยระดับละเอียด (`Micro-segmentation`):**
   - แยกโซนของ **`Data`**, **`Apps`**, และ **`Infrastructure`** ออกจากกันอย่างเด็ดขาด แม้เครื่องหนึ่งจะถูกเจาะ ผู้โจมตีก็ไม่สามารถกระโดดข้ามไปยังฐานข้อมูลหรือระบบอื่นในแนวราบ (East-West) ได้เลย

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/04 - OS & AD Hardening/BloodHound - Active Directory Attack Path Management.md | Tags: active-directory, ad-hardening, attack-path, bloodhound, entra-id, pentesting | โยงถึง: master kill chain map - 13 เสาหลักของ kali linux (65 เครื่องมือ), hashcat - password recovery & hash auditing]

# 🩸 เครื่องมือที่ 7: BloodHound (Active Directory Attack Path Management)

> เชื่อมโยงกลับสู่แผนที่หลัก: Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)

เครื่องมือเปลี่ยนเกมในสาย **Active Directory & Internal Network Security** สำหรับมองเห็นเส้นทางการยกระดับสิทธิ์ในเครือข่ายองค์กรขนาดใหญ่ ทั้งในมุมผู้ทดสอบเจาะระบบและผู้ดูแลระบบฝั่งป้องกัน

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — BloodHound (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**BloodHound** คือเครื่องมือวิเคราะห์ความสัมพันธ์และค้นหาเส้นทางการโจมตีภายในระบบ **Microsoft Active Directory (AD)** และ **Entra ID (Azure AD)** โดยใช้ทฤษฎีกราฟ (Graph Theory) ใช้ตอบคำถามสำคัญว่า:
> *"จากบัญชีผู้ใช้ธรรมดา (Low-privileged User) เพียงบัญชีเดียวที่เข้าถึงได้ มีเส้นทางสิทธิ์ (Permissions / Group Memberships / Sessions) ที่ซับซ้อนเชื่อมโยงไปจนถึงสิทธิ์ระดับ Domain Admin ได้อย่างไรบ้าง?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
Active Directory ในองค์กรขนาดใหญ่มักมีผู้ใช้งาน คอมพิวเตอร์ กลุ่มสิทธิ์ และ ACLs นับหมื่นรายการที่เชื่อมโยงกันยุ่งเหยิง BloodHound แบ่งการทำงานเป็น 2 ส่วนหลัก:
- **Ingestors / Collectors (ตัวเก็บข้อมูล):** โปรแกรมขนาดเล็ก (เช่น `SharpHound` บน Windows หรือ `bloodhound-python` บน Kali) ที่ใช้โปรโตคอลมาตรฐาน (`LDAP`, `SMB`, `MSRPC`, `SAMR`) สอบถามโครงสร้างจาก Domain Controller และเครื่องลูกข่าย ออกมาเป็นไฟล์ JSON ประกอบด้วย:
  - **Nodes (จุด):** Users, Groups, Computers, GPOs, OUs, Domains
  - **Edges (เส้นเชื่อมความสัมพันธ์):** `MemberOf`, `AdminTo` (สิทธิ์ Local Admin), `HasSession` (ใครล็อกอินค้างอยู่ที่เครื่องไหน), `GenericAll`, `WriteDacl`, `ForceChangePassword`
- **Graph Database Engine (Neo4j) & Visualization:** นำไฟล์ JSON ทั้งหมดเข้าฐานข้อมูลกราฟ **Neo4j** เพื่อคำนวณหา **Shortest Path (เส้นทางที่สั้นที่สุด)** จากจุดเริ่มต้น (Owned Principal) ไปยังเป้าหมายสำคัญ (เช่น `Domain Admins` หรือ `Enterprise Admins`)

### 3. ขั้นตอนการใช้งานและคำสั่งหลัก
1. **เก็บข้อมูลจากเครือข่าย AD ฝั่ง Kali Linux (ด้วย `bloodhound-python`):**
   ```bash
   bloodhound-python -u 'j.doe' -p 'Password123!' -ns 10.10.10.10 -d corp.local -c All --zip
   ```
   - `-ns`: ระบุ IP ของ Domain Controller (DNS Server)
   - `-c All`: เก็บข้อมูลครบทุกหมวด (Group, LocalAdmin, Session, Trusts, ACL) และบีบอัดเป็นไฟล์ `.zip`
2. **เปิดฐานข้อมูลและหน้าแสดงผลกราฟ:**
   ```bash
   sudo neo4j start
   bloodhound
   ```
3. **วิเคราะห์เส้นทางในหน้ากราฟ (Pre-built Queries):**
   - ลากไฟล์ `.zip` โยนใส่หน้าต่าง BloodHound เพื่อนำเข้าข้อมูล
   - คลิกขวาที่ User หรือ Computer ที่ยึดได้แล้วเลือก **Mark User/Computer as Owned**
   - ใช้แท็บ **Analysis** เลือกคำสั่งสำเร็จรูป เช่น:
     - *Shortest Paths to Domain Admins from Owned Principals*
     - *Find Principals with DCSync Rights*
     - *Find AS-REP Roastable / Kerberoastable Users*

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **การเก็บข้อมูลโหมด Session สร้างทราฟฟิกจำนวนมาก:** การไล่ถามทุกเครื่องว่าใครล็อกอินค้างอยู่ (`Session collection`) จะยิง SMB/RPC ไปยังทุกคอมพิวเตอร์ในโดเมน ซึ่งกระตุ้นการแจ้งเตือนของ EDR หรือ Honey Tokens ได้ง่าย (หากต้องการความเงียบ ควรใช้ `-c DCOnly` เพื่อคุยกับ Domain Controller เพียงเครื่องเดียวก่อน)
- **เวอร์ชันของ Collector กับ BloodHound GUI ไม่ตรงกัน:** หากใช้ `SharpHound` หรือ `bloodhound-python` เวอร์ชันต่างจาก BloodHound GUI / BloodHound Community Edition (BHCE) โครงสร้าง JSON อาจไม่รองรับกันและอัปโหลดไม่เข้า
- **มองข้ามสิทธิ์ ACL เล็กๆ น้อยๆ:** เส้นทางที่พบบ่อยที่สุดใน AD จริงมักเกิดจากการตั้งค่า ACL พลาด เช่น กลุ่มแผนก IT มีสิทธิ์ `GenericWrite` หรือ `AddMember` เหนือกลุ่มที่มีสิทธิ์สูงกว่าอีกทอดหนึ่ง

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** ระบบตรวจจับใน AD (เช่น Microsoft Defender for Identity) จะเห็นการยิง LDAP Query ขนาดใหญ่ผิดปกติที่ดึง Attribute ทั้งหมดของ User/Computer/GPO ในเวลาอันสั้น รวมถึงการกวาดเชื่อมต่อพอร์ต `445 (SMB)` ไปยังเครื่องลูกข่ายจำนวนมากพร้อมกัน
- **แนวทางรับมือ:** ฝั่งผู้ดูแลระบบสามารถใช้ BloodHound ตรวจสอบเครือข่ายตัวเอง (**Defensive Auditing**) เพื่อตัดเส้นทางสิทธิ์ที่ไม่จำเป็น (**Tiering Model**), ถอดสิทธิ์ Local Admin ที่ซ้ำซ้อน, บังคับใช้ **Protected Users Group** สำหรับบัญชีระดับสูง และเปิดการตรวจจับ LDAP Enumeration ที่ผิดปกติ

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **NetExec (`nxc` / อดีต CrackMapExec) — ตัวเปิดทางต้นน้ำและตัวลงมือตามเส้นทางที่ BloodHound ชี้เป้า**
   - ใช้ `nxc smb` ตรวจสอบรหัสผ่านที่ได้มาว่าใช้กับเครื่องไหนได้บ้าง และเมื่อ BloodHound ชี้ว่า User A มีสิทธิ์ `AdminTo` บน Server B ก็ใช้ `nxc` สั่งรันคำสั่งหรือดึงรหัสผ่านต่อทันที
2. **Impacket (`secretsdump.py`, `dacledit.py`, `rbcd.py`) — ชุดเครื่องมือลงมือเจาะตามเส้นทาง ACL ที่ค้นพบ**
   - BloodHound เป็นตัว "วิเคราะห์และชี้เป้า" เมื่อกราฟฟ้องว่ามีสิทธิ์ `WriteDacl` หรือ `GenericAll` ผู้ทดสอบจะหยิบชุด **Impacket** มาแก้ไขสิทธิ์ เพิ่มตัวเองเข้ากลุ่ม หรือทำ DCSync เพื่อยึด Domain Admin
3. **Responder — ตัวหาบัญชีเริ่มต้น (Initial Foothold) ก่อนนำไปรัน BloodHound**
   - หากยังไม่มีบัญชีโดเมนเลย ในวง LAN มักเปิด `Responder` ดักจับ LLMNR/NBT-NS/mDNS เพื่อเก็บค่า NTLMv2 Hash แล้วส่งให้ Hashcat ถอดรหัสมาใช้เปิดประตูเข้า BloodHound
4. **PingCastle — ตัวทดแทนฝั่งผู้ดูแลระบบสำหรับประเมินคะแนนความเสี่ยง AD ภาพรวม**
   - สแกนโครงสร้าง AD ทั้งหมดแล้วสรุปออกมาเป็น **รายงานประเมินความเสี่ยงพร้อมคะแนน (Maturity Score)** แบ่งตามหมวดหมู่ (Stale Objects, Privileged Accounts, Trusts) เหมาะสำหรับทำแผนปรับปรุงเสนอผู้บริหาร

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/04 - OS & AD Hardening/คู่มือ Hardening Windows สกัดมัลแวร์ & สคริปต์แฝง - PUA, Firewall Outbound, ปิด WSH & ถอน PowerShell 2.0.md | Tags: amsi-bypass, defender, firewall, powershell, uac, windows-hardening, wsh | โยงถึง: -]

# 🛡️ คู่มือ Hardening Windows สกัดกั้นมัลแวร์และสคริปต์แฝง: `PUA Blocking`, `Firewall Outbound`, ปิด `WSH` & ถอน `PowerShell 2.0`

แนวทางตั้งค่าความมั่นคงปลอดภัยเชิงป้องกันบน Windows ด้วยเครื่องมือที่มากับระบบปฏิบัติการ เพื่อสกัดกั้นทั้ง `Proxyware`, `Infostealer` และสคริปต์เบื้องหลังตั้งแต่ก่อนฝังตัวลงระบบ

---

## 1. การจำกัดสิทธิ์และคัดกรองแอปพลิเคชัน (`PUA`, `SmartScreen`, `UAC` & `Standard User`)

1. **เปิดบล็อกแอปไม่พึงประสงค์ (`PUA Blocking`) และ `SmartScreen`:**
   - ไปที่ **Windows Security** ➔ **App & browser control** ➔ **Reputation-based protection settings**
   - เปิดสวิตช์ **`Check apps and files`**, **`SmartScreen for Microsoft Edge`** และ **`Potentially unwanted app blocking`** (ติ๊กทั้ง **`Block apps`** และ **`Block downloads`**)
2. **ยกระดับ `UAC` สูงสุด (`Secure Desktop`):**
   - กด `Win + R` พิมพ์ `UserAccountControlSettings` ➔ เลื่อนแถบขึ้นบนสุดที่ **`Always notify`** เพื่อป้องกันไม่ให้โปรแกรมแอบสร้าง Service เงียบๆ
3. **แยกบัญชีใช้งานประจำวันเป็น `Standard User`:**
   - ไปที่ **Settings ➔ Accounts ➔ Other users** สร้างบัญชีประเภท **`Standard User`** สำหรับทำงานทั่วไป/ท่องเว็บ เมื่อมีไฟล์แฝงพยายามขอสิทธิ์แก้ไขระบบ หน้าต่างจะบังคับถามรหัสผ่าน Admin ทันที

---

## 2. การบล็อกการเชื่อมต่อขาออกด้วย `Windows Defender Firewall` (`wf.msc`)

กด `Win + R` พิมพ์ **`wf.msc`** ➔ คลิกขวาที่ **`Outbound Rules`** ➔ **`New Rule...`**:
- **บล็อกรายโปรแกรมน่าสงสัย:** เลือก `Program` ➔ ชี้ไปยังไฟล์ `.exe` ➔ เลือก **`Block the connection`** ครบทุกโปรไฟล์ (`Domain, Private, Public`)
- **บล็อกระดับ IP ของ C2 Server:** เลือก `Custom` ➔ `All Programs` ➔ `Protocol: Any` ➔ ในหน้า **Scope** ช่อง *Which remote IP addresses...* เลือก **`These IP addresses`** แล้วเพิ่ม IP ของ C2 ➔ เลือก **`Block the connection`**

---

## 3. การปิดช่องทางรันสคริปต์เบื้องหลัง (`PowerShell`, `WSH` & ป้องกัน `AMSI Downgrade`)

รันใน **Windows PowerShell (`Run as administrator`)**:

```powershell
# 1. จำกัดสิทธิ์การรันไฟล์สคริปต์อัตโนมัติของ PowerShell (ตรวจยืนยันด้วย Get-ExecutionPolicy -> Restricted)
Set-ExecutionPolicy Restricted -Force

# 2. ปิดการทำงานของ Windows Script Host (WSH) สกัดไฟล์แนบอันตรายตระกูล .vbs และ .js
reg add "HKLM\Software\Microsoft\Windows Script Host\Settings" /v Enabled /t REG_DWORD /d 0 /f

# 3. ถอนการติดตั้ง PowerShell 2.0 ทิ้งถาวร เพื่อปิดช่องโหว่ Downgrade Attack ที่แฮกเกอร์ใช้หลบเลี่ยง AMSI!
Disable-WindowsOptionalFeature -Online -FeatureName MicrosoftWindowsPowerShellV2Root
```
- **วิธีตรวจผลลัพธ์:** หลังปิด WSH หากลองดับเบิลคลิกไฟล์ `.vbs` ระบบจะขึ้นแจ้งเตือน *"Windows Script Host access is disabled on this machine."* และคำสั่งถอน PowerShell 2.0 จะแสดงสถานะสำเร็จ (`RestartNeeded: False` หรือรีสตาร์ทตามแจ้ง)

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/04 - OS & AD Hardening/คู่มือตั้งค่า AppLocker & WDAC ควบคุมแอป Microsoft Store (Intune OMA-URI & GPO).md | Tags: Requires, app-control, applocker, gpo, intune, microsoft-store, wdac, windows-hardening | โยงถึง: vinci rat ผ่าน microsoft store - กลไก lots, amsi bypass & ชุดตรวจจับ sigma-kql]

# 🛡️ คู่มือตั้งค่า AppLocker & WDAC ควบคุมแอป Microsoft Store (Intune OMA-URI & GPO)

> 🔗 ต่อเนื่องจากกรณีศึกษา: Vinci RAT ผ่าน Microsoft Store - กลไก LOTS, AMSI Bypass & ชุดตรวจจับ Sigma-KQL

> [!important] ข้อเท็จจริงสำคัญก่อนตั้งค่า
> แอปบน Microsoft Store **ทุกตัว** ผ่านการเซ็นรับรอง (Code-Signed) โดยโครงสร้างของ Store เอง ดังนั้นหากตั้งค่าเพียง *"เชื่อถือสิ่งที่ Microsoft เซ็น"* มัลแวร์อย่าง `Setup Assistant` ก็ยังผ่านด่านเข้าไปได้ การป้องกันจึงต้องระบุระดับ **Package Family Name (PFN)** หรือ **Publisher ID** ของแอปที่องค์กรอนุญาตเท่านั้น!

---

## 1. เปรียบเทียบ AppLocker vs WDAC (App Control for Business)

| คุณสมบัติ | AppLocker (Packaged App Rules) | WDAC / App Control for Business |
| :--- | :--- | :--- |
| **ระดับการบังคับใช้** | User-mode (แยกตามผู้ใช้/กลุ่ม AD ได้) | Kernel-mode + User-mode (คุมทั้งเครื่อง) |
| **การจัดการหลัก** | Active Directory / Group Policy (GPO) | Microsoft Intune (OMA-URI) / GPO Startup Script |
| **สิทธิ์ Local Admin** | ผู้ที่มีสิทธิ์ Local Admin อาจปิดกั้นหรือเลี่ยงได้ | แม้แต่ Local Admin ก็ปิดไม่ได้ (เมื่อล็อก Signed Policy/UEFI) |
| **Event ID สำคัญ** | Audit = `8022` (ใน `AppLocker/Packaged app-Deployment`) | Audit = `3076` / Block จริง = `3077` (ใน `CodeIntegrity/Operational`) |

---

## 2. สคริปต์สร้างนโยบาย WDAC อนุญาตเฉพาะแอป Store ที่กำหนด (`Build-WDACStorePolicy.ps1`)

สคริปต์นี้สร้าง **Base Policy** จากเทมเพลต `AllowMicrosoft.xml` (บล็อกแอป Store ภายนอกทั้งหมด) แล้วสแกนสร้าง **Supplemental Policy** เฉพาะแอปที่องค์กรอนุญาต แปลงเป็นไฟล์ `.cip` พร้อมทดสอบใน **Audit Mode**:

```powershell
#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

$WorkDir = "C:\WDAC_Policies"
New-Item -Path $WorkDir -ItemType Directory -Force | Out-Null

# รายชื่อแพ็กเกจแอป Store ที่องค์กรอนุญาต (ตรวจชื่อจริงด้วย Get-AppxPackage)
$AllowedStoreApps = @(
    "*CompanyPortal*",
    "*Microsoft.Teams*",
    "*Zoom*",
    "*Adobe*"
)

$BaseTemplate  = "$env:WINDIR\schemas\CodeIntegrity\ExamplePolicies\AllowMicrosoft.xml"
$BasePolicyXml = "$WorkDir\BasePolicy_AllowMicrosoft.xml"
$SuppPolicyXml = "$WorkDir\Supplemental_AllowedStoreApps.xml"
$TempXmlList   = @()

# 1. สร้าง Base Policy + เปิดรับ Supplemental Policies
Copy-Item -Path $BaseTemplate -Destination $BasePolicyXml -Force
Set-CIPolicyIdInfo -FilePath $BasePolicyXml -PolicyName "Org_Base_AllowMicrosoft" -ResetPolicyID
Set-RuleOption -FilePath $BasePolicyXml -Option 0   # Enabled:UMCI
Set-RuleOption -FilePath $BasePolicyXml -Option 3   # Enabled:Audit Mode (ทดสอบก่อนบล็อกจริง)
Set-RuleOption -FilePath $BasePolicyXml -Option 16  # Enabled:Update Policy No Reboot
Set-RuleOption -FilePath $BasePolicyXml -Option 17  # Enabled:Allow Supplemental Policies

# 2. สแกนแอป Store ที่อนุญาตและรวมเป็น Supplemental Policy
$Index = 1
foreach ($AppPattern in $AllowedStoreApps) {
    $Packages = Get-AppxPackage -AllUsers -Name $AppPattern -ErrorAction SilentlyContinue
    foreach ($Pkg in $Packages) {
        $Rules = New-CIPolicyRule -Package $Pkg
        if ($Rules) {
            $TempXml = "$WorkDir\Temp_AppRule_$Index.xml"
            New-CIPolicy -MultiplePolicyFormat -FilePath $TempXml -Rules $Rules -UserPEs
            $TempXmlList += $TempXml
            $Index++
        }
    }
}

Merge-CIPolicy -PolicyPaths $TempXmlList -OutputFilePath $SuppPolicyXml | Out-Null
Set-CIPolicyIdInfo -FilePath $SuppPolicyXml `
    -PolicyName "Org_Supplemental_StoreApps" `
    -BasePolicyToSupplementPath $BasePolicyXml `
    -ResetPolicyID
Set-RuleOption -FilePath $SuppPolicyXml -Option 3
Set-RuleOption -FilePath $SuppPolicyXml -Option 16
Remove-Item -Path $TempXmlList -Force

# 3. แปลง XML เป็นไบนารี {PolicyID}.cip
[xml]$BaseXmlObj = Get-Content -Path $BasePolicyXml
$BaseCip = "$WorkDir\$($BaseXmlObj.SiPolicy.PolicyID).cip"
ConvertFrom-CIPolicy -XmlFilePath $BasePolicyXml -BinaryFilePath $BaseCip | Out-Null

[xml]$SuppXmlObj = Get-Content -Path $SuppPolicyXml
$SuppCip = "$WorkDir\$($SuppXmlObj.SiPolicy.PolicyID).cip"
ConvertFrom-CIPolicy -XmlFilePath $SuppPolicyXml -BinaryFilePath $SuppCip | Out-Null
```

*(เมื่อทดสอบ Audit Mode ผ่านแล้วไม่พบแอปงานปกติติด Event ID `3076` ให้รัน `Set-RuleOption ... -Option 3 -Delete` ทั้ง 2 ไฟล์แล้วแปลงเป็น `.cip` ซ้ำเพื่อสลับสู่โหมด **Enforce**)*

---

## 3. การกระจายนโยบาย Multi-Policy `.cip` สู่เครื่องลูกข่ายทั้งองค์กร

### แนวทางที่ 1: ผ่าน Microsoft Intune (Custom OMA-URI)
1. จดค่า GUID ของไฟล์ `.cip` ทั้ง 2 ไฟล์ **โดยตัดเครื่องหมายปีกกา `{ }` ออก**
2. สร้างโปรไฟล์ `Windows 10 and later` ➔ `Templates` ➔ `Custom` แล้วเพิ่ม 2 แถว:
   - **OMA-URI:** `./Vendor/MSFT/ApplicationControl/Policies/<GUID_ไม่มีปีกกา>/Policy`
   - **Data type:** `Base64` (อัปโหลดไฟล์ `.cip` คู่ที่ตรงกับ GUID)

### แนวทางที่ 2: ผ่าน Active Directory GPO Startup Script (บังคับใช้ทันทีโดยไม่ต้อง Reboot ซ้ำ)
วางไฟล์ `.cip` ทั้งคู่ไว้บน `SYSVOL` แล้วรันสคริปต์ Startup ดังนี้:
```powershell
$ErrorActionPreference = "Stop"
$SourceDir = "\\corp.local\SYSVOL\corp.local\scripts\WDAC_Policies"
$TargetDir = "$env:WINDIR\System32\CodeIntegrity\CiPolicies\Active"

Get-ChildItem -Path $SourceDir -Filter "*.cip" | ForEach-Object {
    $DestPath = Join-Path -Path $TargetDir -ChildPath $_.Name
    Copy-Item -Path $_.FullName -Destination $DestPath -Force
    Invoke-CimMethod -Namespace "root\Microsoft\Windows\CI" `
        -ClassName "PS_UpdateAndCompareCIPolicy" `
        -MethodName "Update" `
        -Arguments @{ filepath = $DestPath } | Out-Null
}
```

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/04 - OS & AD Hardening/คู่มือตั้งค่า Conditional Access & บัญชีฉุกเฉิน Break-Glass Account พร้อม Azure Monitor Alert.md | Tags: azure-monitor, break-glass-account, conditional-access, entra-id, kql, zero-trust | โยงถึง: วิเคราะห์ภัย event-driven phishing แอบอ้าง m365 ล่ม (ex1550543) & ชุดคำสั่ง kql ล่า signinlogs]

# 🛡️ คู่มือตั้งค่า Entra ID Conditional Access & บัญชีฉุกเฉิน Break-Glass Account พร้อม Azure Monitor Alert

> 🔗 **เชื่อมโยงกรณีศึกษาภัย Phishing แอบอ้าง M365:** วิเคราะห์ภัย Event-Driven Phishing แอบอ้าง M365 ล่ม (EX1550543) & ชุดคำสั่ง KQL ล่า SigninLogs

---

## 1. ขั้นตอนตั้งค่า Conditional Access สกัดการล็อกอินเสี่ยงและบังคับเครื่ององค์กร

1. **เข้าเมนูสร้างนโยบาย:** ล็อกอินเข้า `entra.microsoft.com` ➔ `Protection` ➔ **`Conditional Access`** ➔ คลิก **`Create new policy`** (เช่น `"Block Risky Sign-ins and Require MFA + Compliant Device"`)
2. **กำหนดกลุ่มเป้าหมาย (`Users & Target resources`):**
   - เลือก **`All users`** *(และกดแท็บ **`Exclude`** เพื่อยกเว้นบัญชีฉุกเฉิน **Break-glass account** เสมอ!)*
   - เลือก **`All cloud apps`** เพื่อคุ้มครองครบทุกบริการ
3. **กำหนดเงื่อนไขความเสี่ยง (`Conditions`):** คลิก `Sign-in risk` ➔ ตั้งเป็น `Yes` ➔ ติ๊กเลือก **`High`** และ **`Medium`**
4. **กำหนดสิทธิ์การเข้าถึง (`Grant`):** เลือก `Grant access` ➔ ติ๊กทั้ง **`Require multifactor authentication`** และ **`Require device to be marked as compliant`** (ป้องกันแฮกเกอร์ที่ขโมยรหัสผ่าน/Token ไปเปิดบนเครื่องตัวเอง) ➔ เลือก **`Require all the selected controls`**
5. **เปิดโหมดจำลองก่อนใช้งานจริง (`Report-only`):** เลือก `Enable policy = Report-only` เพื่อดูผลจำลองใน `Sign-in logs` ว่าไม่กระทบพนักงานปกติก่อนสลับเป็น **`On`**

---

## 2. มาตรฐานการสร้างและเก็บรักษาบัญชีฉุกเฉิน (`Break-Glass Account`)

บัญชีฉุกเฉินระดับ **Global Administrator** มีไว้กู้ระบบเมื่อเกิดเหตุวิกฤต (เช่น ระบบ MFA ล่ม หรือตั้ง Conditional Access ผิดพลาดจนแอดมินทุกคนถูกล็อกเอาต์):

1. **ใช้โดเมนพื้นฐาน `.onmicrosoft.com` เสมอ:** เช่น `emergency-admin@yourtenant.onmicrosoft.com` เพื่อไม่ให้พังตามหาก DNS ของโดเมนหลักองค์กรมีปัญหาหรือหมดอายุ
2. **มอบสิทธิ์แบบถาวร (`Active Assignment`):** กำหนด Role `Global Administrator` แบบ **Active** (ไม่ผูกผ่าน PIM) เพื่อให้พร้อมกู้ระบบได้ทันทีโดยไม่ต้องรออนุมัติ
3. **รหัสผ่านแยกส่วน (`Split Knowledge`):** ตั้งรหัสผ่านสุ่มยาว **16–32 ตัวอักษร** แบ่งเป็น 2 ส่วนแยกปิดผนึกเก็บในตู้เซฟนิรภัยคนละจุด หรือเก็บใน Enterprise Password Vault ที่ต้องใช้ผู้บริหารระดับสูง 2 คนอนุมัติร่วมกัน (**Dual Control**)
4. **ยกเว้นจากทุกนโยบาย Conditional Access:** ใส่ชื่อบัญชีนี้ไว้ในรายการ **`Exclude`** ของทุก Policy เพื่อให้ล็อกอินกู้ภัยได้เสมอแม้ระบบ MFA ขัดข้อง

---

## 3. การตั้งค่า Azure Monitor Alert แจ้งเตือนระดับวิกฤตทันทีที่มีการใช้ Break-Glass Account

เพราะบัญชีฉุกเฉินถูกยกเว้นจาก Conditional Access จึงต้องมีสัญญาณเตือนภัยระดับ **Severity 0 (Critical)** ทันทีที่มีการล็อกอินแม้แต่ครั้งเดียว:

1. **เตรียม KQL Query ใน Log Analytics Workspace** (ต้องผูก Entra ID `Diagnostic settings` ส่ง `SigninLogs` เข้า Workspace ก่อน):
   ```kql
   SigninLogs
   | where UserPrincipalName == "emergency-admin@yourtenant.onmicrosoft.com"
   | where ResultType == "0"
   ```
2. **สร้างกฎแจ้งเตือน (`+ New alert rule`):**
   - **Measurement:** `Table rows`, Aggregation `Count`, Period **`5 minutes`**
   - **Alert logic:** `Greater than` `0`, Frequency of evaluation **`5 minutes`**
3. **ผูกช่องทางแจ้งเตือนด่วน (`Action Group`):** สร้างกลุ่ม `Security-Critical-Alerts` ส่งตรงทั้ง **Email, SMS และ Voice/Push** ไปยังทีม SOC และผู้บริหารระดับ C-Level
4. **ตั้งความรุนแรงสูงสุดและซ้อมรับมือ:** ตั้ง Severity เป็น **`0 - Critical`** กดสร้างกฎ แล้วทดสอบล็อกอินจริง 1 ครั้งเพื่อยืนยันว่า SMS/Email เด้งภายใน 5 นาที **(หลังซ้อมเสร็จ ต้องเปลี่ยนรหัสผ่าน Break-Glass ชุดใหม่แล้วเก็บเข้าตู้เซฟทันที!)**

---
[บริบทเอกสาร | หมวด: SecOps & OSINT | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/05 - Threat Hunting & OSINT/คู่มือการใช้งาน Shodan.io ค้นหาอุปกรณ์ IoT และตรวจสอบช่องโหว่ (OSINT & Attack Surface).md | Tags: attack-surface-management, banner-grabbing, iot-security, ip-camera, osint, shodan | โยงถึง: -]

# คู่มือการใช้งาน Shodan.io ค้นหาอุปกรณ์ IoT และตรวจสอบช่องโหว่ (OSINT & Attack Surface)

## 1. แนวคิดพื้นฐานของ Shodan.io (Search Engine for the Internet of Things)

**Shodan (`shodan.io`)** คือ Search Engine ที่ทำหน้าที่ค้นหาข้อมูลบนอินเทอร์เน็ตแต่มีแนวคิด (Concept) แตกต่างจาก Google อย่างสิ้นเชิง โดยในขณะที่ Google ดัชนีเนื้อหาหน้าเว็บไซต์ (Web Pages) **Shodan จะค้นหาอุปกรณ์และบริการทั้งหมดที่เชื่อมต่ออินเทอร์เน็ต (Internet-connected / Always-Online Devices) ทั่วโลก** ไม่ว่าจะเป็นเซิร์ฟเวอร์, เราเตอร์, กล้องวงจรปิด (CCTV / IP Camera), Smart TV, ตู้เย็นอัจฉริยะ ไปจนถึงระบบควบคุมโรงงานไฟฟ้าและอุตสาหกรรม (ICS/SCADA)

### กลไกการดึงข้อมูลผ่าน Banner Grabbing
Shodan รันเซิร์ฟเวอร์กระจายอยู่ทั่วโลกเพื่อทำหน้าที่กวาดสแกน (Crawl) อินเทอร์เน็ตตลอด 24/7 โดยดึงข้อมูลที่ได้รับการตอบกลับ (**Response**) จาก **Banner** ของแต่ละพอร์ตที่เปิดอยู่ (Open Ports)
- **Banner** คือข้อมูลเมทาดาทาที่บริการ (Services) บนระบบคอมพิวเตอร์หรือเครือข่ายส่งกลับมาเมื่อมีการเชื่อมต่อไปยัง Open Port ซึ่งระบุรายละเอียดของระบบปฏิบัติการ, ชื่อและเวอร์ชันของซอฟต์แวร์เซิร์ฟเวอร์, โปรโตคอล และสถานะการยืนยันตัวตน

### ขอบเขตการประยุกต์ใช้งานหลักของ Shodan
จากโครงสร้างแพลตฟอร์มหลักของ Shodan (ซึ่งถูกใช้งานโดย **81% ของบริษัทในกลุ่ม Fortune 100**, **มหาวิทยาลัยกว่า 1,000+ แห่ง**, นักวิจัยความปลอดภัย, CERT และองค์กรขนาดใหญ่ทั่วโลก) แบ่งประโยชน์ใช้งานออกเป็น 4 ด้านหลัก:

| มิติการใช้งาน | รายละเอียดและเป้าหมาย |
| :--- | :--- |
| **1. Explore the Internet of Things** | ค้นหาว่ามีอุปกรณ์ใดขององค์กรเชื่อมต่ออินเทอร์เน็ตอยู่บ้าง ตั้งอยู่ที่พิกัดใด และใช้ผู้ให้บริการเครือข่ายรายใด |
| **2. Monitor Network Security** | ติดตามคอมพิวเตอร์และอุปกรณ์ทั้งหมดบนเครือข่ายที่เข้าถึงได้โดยตรงจากอินเทอร์เน็ต (Digital Footprint / Attack Surface) ผ่านบริการเช่น **Shodan Monitor** |
| **3. See the Big Picture** | วิเคราะห์ภาพรวมระดับมหภาคของอินเทอร์เน็ต (เช่น รายงานการแพร่ระบาดของช่องโหว่ระดับโลกอย่าง Heartbleed, สถิติอุปกรณ์ Smart TV หรือโรงไฟฟ้าพลังงานลมในแต่ละประเทศ) |
| **4. Get a Competitive Advantage & API** | วิเคราะห์สัดส่วนการใช้งานผลิตภัณฑ์ในตลาดตามภูมิภาค และเชื่อมต่อ **Shodan Developer API** (`https://developer.shodan.io/api/introduction`) เพื่อสร้างระบบตรวจสอบช่องโหว่อัตโนมัติ |

---

## 2. ตัวกรองคำค้นหา (Shodan Search Filters) และไวยากรณ์พื้นฐาน

ผู้ใช้งานสามารถป้อน **Keyword** (เช่น URL เว็บไซต์, ยี่ห้อกล้อง CCTV, ชื่อ Server Banner) ร่วมกับ **Search Filters** เพื่อจำกัดขอบเขต (Scope) ของการค้นหาให้เจาะจงยิ่งขึ้น:

| ตัวกรอง (Filter) | รูปแบบไวยากรณ์ (Syntax) | คำอธิบายและการใช้งาน |
| :--- | :--- | :--- |
| `country` | `country:"<รหัสประเทศ 2 ตัวอักษร>"` | จำกัดผลการค้นหาเฉพาะประเทศที่ระบุ (เช่น `country:"TH"`) |
| `city` | `city:"<ชื่อเมือง/จังหวัด>"` | จำกัดผลการค้นหาเฉพาะจังหวัดหรือเมือง (เช่น `city:"Bangkok"`) |
| `os` | `os:"<ชื่อระบบปฏิบัติการ>"` | จำกัดระบบปฏิบัติการของอุปกรณ์เป้าหมาย (เช่น `Linux 3.x`, `MikroTik RouterOS`) |
| `port` | `port:<หมายเลขพอร์ต>` | จำกัดเฉพาะหมายเลขพอร์ตที่เปิดให้บริการ (เช่น `port:84`, `port:8080`, `port:22`) |
| `org` | `org:"<ชื่อองค์กร/ISP>"` | จำกัดเฉพาะผู้ให้บริการอินเทอร์เน็ตหรือองค์กรเจ้าของ IP (เช่น `org:"True Internet"`) |

### ตัวอย่างชุดคำสั่งค้นหา (Shodan Dorks) จากกรณีศึกษาจริง

```text
# 1. สำรวจภาพรวมอุปกรณ์ทั้งหมดที่เปิดพอร์ตออนไลน์ในกรุงเทพฯ ประเทศไทย
country:"TH" city:"Bangkok"

# 2. จำกัดขอบเขตเฉพาะอุปกรณ์กล้องวงจรปิด (IP Camera) ในพื้นที่กรุงเทพฯ
ipcamera country:"TH" city:"Bangkok"

# 3. เจาะจงเฉพาะกล้อง IP Camera ในกรุงเทพฯ ที่ใช้งานเครือข่ายของผู้ให้บริการ (ISP) ที่ระบุ
ipcamera country:"TH" city:"Bangkok" org:"True Internet"
```

---

## 3. แนวคิด “ความหลอนทั้ง 3” ของอุปกรณ์ใกล้ตัว (Always-Online IoT Risks)

อุปกรณ์ภายในบ้านและสำนักงานยุคปัจจุบันมักเชื่อมต่ออินเทอร์เน็ตตลอดเวลา (**Always Online**) โดยเฉพาะกล้องวงจรปิด (CCTV / IP Camera) ที่ติดตั้งไว้ในบริเวณที่พักอาศัยซึ่งมักถูกมองข้ามด้านความปลอดภัย นำไปสู่ปัจจัยความเสี่ยงหลัก 3 ประการ:

1. **ความหลอนที่ 1 — เมื่อทุกสิ่งเชื่อมต่อเข้ากับ Internet**: ดังแนวคิดที่สะท้อนในภาพยนตร์เรื่อง *Snowden* ว่า *"ความปลอดภัยนั้นจะหมดไป เมื่อสิ่งนั้นมีการเชื่อมต่อเข้ากับ Internet"* อุปกรณ์ที่ถูกเปิดพอร์ตออกสู่สาธารณะ (Public IP / Port Forwarding) สามารถถูกสแกนพบและเข้าถึงจากที่ใดก็ได้ในโลกโดยที่เจ้าของไม่รู้ตัว
2. **ความหลอนที่ 2 — รายการช่องโหว่ของระบบและอุปกรณ์ (Vulnerability Lists)**: เฟิร์มแวร์และเว็บเซิร์ฟเวอร์ขนาดเล็กในอุปกรณ์ IoT มักล้าสมัยและมีช่องโหว่ที่ผู้โจมตีค้นหาได้ทันทีจากเลขเวอร์ชันบน Banner
3. **ความหลอนที่ 3 — ความน่ากลัวของรหัสผ่านค่าเริ่มต้น (Default Username & Password) หรือการไม่ตั้งรหัสผ่าน**: อุปกรณ์จำนวนมากถูกนำขึ้นออนไลน์โดยใช้บัญชี `admin` ค่าเริ่มต้นจากโรงงาน หรือเปิดหน้าแผงควบคุมทิ้งไว้โดยไม่มีการยืนยันตัวตน (No Authentication)

---

## 4. กรณีศึกษาการจำกัด Scope และวิเคราะห์ Banner บน Shodan ทีละขั้นตอน

### ขั้นตอนที่ 1: การสำรวจภาพรวมระดับเมือง (`country:"TH" city:"Bangkok"`)
เมื่อค้นหาด้วยตัวกรองพื้นที่ประเทศไทยและกรุงเทพฯ เพียงอย่างเดียว พบอุปกรณ์ที่เชื่อมต่ออินเทอร์เน็ตและส่งข้อมูล Banner กลับมาสูงถึง **645,071 รายการ** โดยแผงสรุปสถิติ (Facets) ทางด้านซ้ายจำแนกข้อมูลสำคัญดังนี้:

- **Top Cities**: `Bangkok` (644,969), `Bangkok Noi` (102)
- **Top Services**: `Modem Web Interface` (85,286), `HTTP` (42,258), `HTTP (81)` (41,763), `HTTPS` (28,589), `SSH` (12,541)
- **Top Organizations (ISP)**: `True Internet` (189,287), `TOT` (178,930), `3BB Broadband` (142,175), `AIS Fibre` (23,424), `CAT Telecom public company Ltd` (15,751)
- **Top Operating Systems**: `Linux 3.x` (2,207), `MikroTik RouterOS 6.45.7` (661)
- **ตัวอย่าง Banner ที่ปรากฏในการสแกนภาพรวม**:
  - เว็บเซิร์ฟเวอร์ฝังตัวบนเราเตอร์/อุปกรณ์เครือข่าย: `HTTP/1.0 501 Not Implemented` (`Server: Boa/0.94.14rc21`)
  - บริการรีโมทเชลล์: `SSH-2.0-OpenSSH_7.4` พร้อมกุญแจสาธารณะ `Key type: ssh-rsa`
  - บริการควบคุมหน้าจอระยะไกล (VNC): `RFB 003.008`

### ขั้นตอนที่ 2: การบีบ Scope ด้วย Keyword (`ipcamera country:"TH" city:"Bangkok"`)
เมื่อเติม Keyword ชื่อ Server Name หรือประเภทอุปกรณ์ `ipcamera` ไว้ด้านหน้า ผลลัพธ์ถูกคัดกรองแคบลงเหลือ **73 รายการ**:
- **Top Services**: `HTTP (81)` (6), `Kerberos` (4), `8098` (2), `8099` (2), `HTTP (84)` (2)
- **Top Organizations**: `3BB Broadband` (57), `True Internet` (12), `TOT` (2), `AIS Fibre` (2)
- **Top Operating Systems**: `Linux 3.x` (1)
- **ลักษณะ Banner ที่ตรวจพบ**:
  ```http
  HTTP/1.1 200 OK
  Server: IPCamera HTTP/ONVIF/P2P/RTSP/VOD Multi-Server
  Content-Type: text/html
  Connection: Keep-Alive
  Content-Length: 10933
  ```

### ขั้นตอนที่ 3: การกรองเจาะจงระดับ ISP (`ipcamera country:"TH" city:"Bangkok" org:"True Internet"`)
การคลิกเลือกหัวข้อองค์กรทางแถบซ้ายมือ (หรือระบุ `org:"True Internet"`) จะบีบขอบเขตลงเหลือเฉพาะอุปกรณ์ในเครือข่ายเป้าหมาย (ประมาณ **12–14 รายการ** ตามช่วงเวลาดัชนี) ซึ่งเผยให้เห็นความแตกต่างของสถานะการป้องกันบน HTTP Status Code อย่างชัดเจน:
- **อุปกรณ์ที่มีการป้องกันขั้นต้น (`401 Unauthorized`)**:
  ```http
  HTTP/1.1 401 Unauthorized
  WWW-Authenticate: Digest realm="IPCamera Login", nonce="...", qop="auth"
  Content-Type: text/html
  Content-Length: 351
  Connection: close
  Server: lighttpd/1.4.35
  ```
- **อุปกรณ์ที่เปิดเข้าถึงหน้า Login หรือหน้าควบคุมได้โดยตรง (`200 OK`)**: ตอบกลับด้วย `HTTP/1.1 200 OK` จาก `Server: IPCamera HTTP/ONVIF/P2P/RTSP/VOD Multi-Server`

### ขั้นตอนที่ 4: การวิเคราะห์หน้ารายละเอียดอุปกรณ์ (Host Details View)
เมื่อคลิกเข้าไปดูข้อมูลเชิงลึกของ IP เป้าหมาย Shodan จะแสดงโครงสร้างข้อมูลแบ่งเป็น 2 ฝั่ง:
1. **ฝั่งซ้าย (ข้อมูลเครือข่ายและภูมิศาสตร์)**:
   - **City / Country**: `Bangkok`, `Thailand`
   - **Organization / ISP**: `True Internet`
   - **ASN**: `AS17552`
   - **Hostnames**: รูปแบบ Dynamic DNS ของผู้ให้บริการ เช่น `ppp-*.revip2.asianet.co.th`
2. **ฝั่งขวา (Ports & Services)**:
   - **Port `84/tcp` (`http-simple-new`)**: รัน `IPCamera HTTP/ONVIF/P2P/RTSP/VOD Multi-Server` (`HTTP/1.1 200 OK`, `Content-Length: 10933`)
   - **Port `8080/tcp` (`http`)**: รันเว็บอินเทอร์เฟซเสริม (`HTTP/1.1 200 OK`, `Expires: Thu, 3 Oct 1968 12:00:00 GMT`, `Pragma: no-cache`, `Content-Length: 2034`)

### ผลกระทบทางความมั่นคงปลอดภัยจากอุปกรณ์ที่ไม่ได้ตั้งค่าป้องกัน
ในกรณีศึกษาของกล้อง IP Camera ที่เปิดพอร์ต `84` และ `8080` ออกสู่อินเทอร์เน็ตโดย **ไม่ได้ตั้งค่าบังคับ Login** ผู้ที่เข้าถึง IP และพอร์ตดังกล่าวสามารถเข้าสู่หน้าเว็บควบคุมด้วยสิทธิ์สูงสุด (`Administrator: admin`) ได้ทันที ส่งผลให้เกิดความเสี่ยงร้ายแรงดังนี้:
- ดูภาพวิดีโอสด (**Live Video**) พร้อมเวลาประทับแบบเรียลไทม์ละเมิดความเป็นส่วนตัวโดยสมบูรณ์
- สั่งควบคุมกลไกกล้อง (**PTZ Control**) ทั้งการหันซ้าย-ขวา ก้ม-เงย ซูมเข้า-ออก การกลับด้านภาพ (`Mirror` / `Flip`) และการปรับความถี่ไฟ (`Mode: 50 HZ`)
- เข้าถึงเมนูบริหารจัดการระบบภายในทั้งหมด ได้แก่ `Live Video`, `Ptz`, `Net Connection`, `Front-end Record`, `Alarm Setting`, `Control Panel`, `Diagnose Tool` และแก้ไขการตั้งค่าเครือข่ายหรือบันทึกภาพได้โดยตรง

---

## 5. แนวทางการป้องกันและลดพื้นที่เสี่ยง (Defensive Mitigation)

เพื่อป้องกันไม่ให้อุปกรณ์ IoT กล้องวงจรปิด หรือเซิร์ฟเวอร์ขององค์กรตกเป็นเป้าหมายบน Shodan ควรดำเนินการดังนี้:

1. **ปิดการทำ Port Forwarding / UPnP ที่ไม่จำเป็น**: ห้ามเปิดพอร์ตบริหารจัดการของกล้อง CCTV หรืออุปกรณ์ IoT ออกสู่ Public Internet โดยตรง ให้เข้าถึงจากภายนอกผ่าน **VPN** หรือระบบ Cloud Relay ที่มีการเข้ารหัสและยืนยันตัวตนหลายปัจจัย (MFA)
2. **บังคับเปลี่ยนรหัสผ่านค่าเริ่มต้น (Eliminate Default Credentials)**: เปลี่ยนรหัสผ่านของบัญชี `admin` ทันทีหลังติดตั้ง และปิดบัญชี Guest หรือการเข้าชมแบบไม่ระบุตัวตน (Anonymous Access)
3. **จำกัดสิทธิ์ระดับ Firewall / ACL**: หากจำเป็นต้องเปิดพอร์ตบริการ ให้กำหนด Whitelist เฉพาะ IP ต้นทางที่ได้รับอนุญาตเท่านั้น
4. **ตรวจสอบตัวเองด้วย Shodan อย่างสม่ำเสมอ (Self-Audit & Shodan Monitor)**: ใช้ Shodan ค้นหาช่วง IP หรือชื่อองค์กรของตนเองเป็นประจำเพื่อค้นหาอุปกรณ์ที่เผลอเปิดพอร์ตทิ้งไว้ (Shadow IoT / Exposed Assets) ก่อนที่ผู้ไม่หวังดีจะตรวจพบ
5. **ขอบเขตทางกฎหมายและจริยธรรม**: การใช้ Shodan ค้นหาข้อมูลสาธารณะเป็นส่วนหนึ่งของงาน OSINT และ Attack Surface Management แต่ **การคลิกเข้าไปควบคุมหรือเข้าถึงระบบของผู้อื่นโดยไม่ได้รับอนุญาตมีความผิดตามกฎหมายอาชญากรรมทางคอมพิวเตอร์ (พ.ร.บ. คอมพิวเตอร์ฯ)** จึงต้องทดสอบเฉพาะกับอุปกรณ์ของตนเองหรือระบบที่ได้รับอนุญาตเป็นลายลักษณ์อักษรเท่านั้น

---

## 6. แหล่งอ้างอิง (References)

- **Shodan Official Website**: `https://www.shodan.io`
- **Shodan Developer API Introduction**: `https://developer.shodan.io/api/introduction`
- **TechTalkThai**: *7 ข้อที่ควรรู้ก่อนใช้งาน Shodan Search* (`https://www.techtalkthai.com`)
- **Medium**: *Background (Shodan Membership & Reconnaissance)* และ *A short introduction to Shodan* (`https://medium.com`)

---
[บริบทเอกสาร | หมวด: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps) | ไฟล์: 06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)/05 - Threat Hunting & OSINT/รู้จัก BreachArc Archive - คลังสืบค้นประวัติเหตุข้อมูลรั่วไหล (Data Breaches) & งาน Threat Intelligence.md | Tags: breacharc, data-breach, exposure-management, osint, threat-intelligence | โยงถึง: -]

# 🗂️ รู้จัก `BreachArc Archive` (`archive.breacharc.com`): คลังสืบค้นประวัติเหตุข้อมูลรั่วไหล & งาน Threat Intelligence

> **เว็บไซต์อ้างอิง:** https://archive.breacharc.com/ — แพลตฟอร์มคลังฐานข้อมูลที่รวบรวมบันทึกเหตุการณ์ข้อมูลรั่วไหล (**Data Breaches**) และเหตุการณ์ด้านความมั่นคงปลอดภัยไซเบอร์ในอดีตอย่างเป็นระบบ

---

## 3 ประโยชน์หลักในการทำ Defensive OSINT & Threat Intelligence

1. **สืบค้นประวัติและขอบเขตเหตุข้อมูลรั่วไหลย้อนหลัง (Incident & Breach Cataloging):**
   - ตรวจสอบรายละเอียดของแต่ละเหตุการณ์ เช่น วันที่เกิดเหตุ องค์กรหรืออุตสาหกรรมที่ได้รับผลกระทบ และประเภทของชุดข้อมูลที่หลุดออกไป (เช่น อีเมล รหัสผ่านที่ถูกแฮช ข้อมูลลูกค้า หรือเอกสารภายใน)
2. **วิเคราะห์แนวโน้มและพฤติกรรมกลุ่มผู้โจมตี (Threat Actor Tracking):**
   - ใช้เป็นแหล่งอ้างอิงสำหรับนักวิจัยและทีม **Threat Intelligence** ในการติดตามรูปแบบการโจมตีของกลุ่ม Threat Actors และประเมินความเสี่ยงจากชุดข้อมูลเก่าที่อาจถูกนำกลับมาวนใช้ซ้ำ (**Credential Stuffing / Password Reuse**)
3. **ประเมินความเสี่ยงของโดเมนองค์กรและซัพพลายเชน (Exposure & Third-Party Risk Check):**
   - ช่วยให้ทีม SecOps ตรวจสอบได้ว่า **โดเมนขององค์กร อีเมลพนักงาน หรือผู้ให้บริการภายนอก (Third-Party Vendors)** เคยปรากฏอยู่ในเหตุการณ์ข้อมูลรั่วไหลครั้งใดหรือไม่ เพื่อสั่งบังคับเปลี่ยนรหัสผ่านและยกระดับ MFA ได้ทันท่วงที

> 🛡️ **ข้อควรระวังในการปฏิบัติงาน (Operational Security):** ใช้เพื่อการตรวจสอบความเสี่ยงเชิงป้องกัน (**Defensive Exposure Management**) เท่านั้น ห้ามกรอกรหัสผ่านจริงลงในเว็บตรวจสอบภายนอกใดๆ และห้ามดาวน์โหลดชุดข้อมูลส่วนบุคคลที่รั่วไหลมาเก็บไว้ในเครื่องทำงานโดยไม่ได้รับอนุมัติตามกรอบกฎหมาย **PDPA**
