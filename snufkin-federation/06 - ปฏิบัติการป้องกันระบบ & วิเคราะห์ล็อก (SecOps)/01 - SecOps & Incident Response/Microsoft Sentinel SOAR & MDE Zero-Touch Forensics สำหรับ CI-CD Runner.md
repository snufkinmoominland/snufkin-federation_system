---
title: "Microsoft Sentinel SOAR & MDE Zero-Touch Forensics สำหรับกักกัน CI/CD Runner อัตโนมัติ"
type: Playbook
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - microsoft-sentinel
  - soar
  - mde-live-response
  - azure-bicep
  - dfir
  - ci-cd-security
updated: 2026-12-04
---

# 🛡️ Microsoft Sentinel SOAR & MDE Zero-Touch Forensics สำหรับกักกัน CI/CD Runner อัตโนมัติ

> 🔗 เชื่อมโยงกับ: [[GHSA-7h7w-m82c-x2xg - ช่องโหว่ RubyGems YAML Regexp RCE & Detection Pack]] และ [[GitHub Actions Security Gate - สกัดกั้น !ruby-regexp & บังคับ Patched Ruby Runtime]]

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
