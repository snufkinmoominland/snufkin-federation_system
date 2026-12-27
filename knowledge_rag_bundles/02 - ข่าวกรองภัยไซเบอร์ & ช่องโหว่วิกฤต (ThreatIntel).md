# RAG Bundle: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/02 - Critical CVEs & Zero-Day/CVE-2026-114938 (Java4Shell) - ช่องโหว่ OpenJDK AVX-512 Base64 RCE, Bash-Ansible Audit & K8s Mitigation.md | Tags: ansible, avx-512, bash, cve-2026-114938, java4shell, kubernetes, openjdk, rce | โยงถึง: คู่มือ kyverno policy, cosign keyless attestation (github-gitlab oidc) & self-hosted sigstore บน k8s, "$arch" == "x86_64", "$has_avx512_vbmi" != "yes", -z "$major", "$major" -eq 17 && ( ( "$minor" -eq 0 && "$patch" -ge 6 ), "$major" -ge 18 && "$major" -le 27, -r "$pid_exe", java, "$(is_affected_version "$ver_num")" == "yes", "$risk_found" -eq 1]

# 🔴 รับมือช่องโหว่ Java4Shell (`CVE-2026-114938`): OpenJDK AVX-512 Base64 RCE, Fleet Audit & Kubernetes Mitigation

> 🔗 **เชื่อมโยงสถาปัตยกรรมบังคับนโยบายอัตโนมัติระดับคลัสเตอร์และ CI/CD:** คู่มือ Kyverno Policy, Cosign Keyless Attestation (GitHub-GitLab OIDC) & Self-Hosted Sigstore บน K8s

---

## 1. กลไกช่องโหว่ Java4Shell & ตารางเช็กเงื่อนไขความเสี่ยงด่วน (3 ปัจจัยร่วม)

นักวิจัยจาก **Calif** ค้นพบช่องโหว่ **Heap-based Buffer Overflow / Out-of-bounds Write (`CWE-122` / `CWE-787`, CVSS 4.0 = `9.2`)** ในกระบวนการถอดรหัส **Base64 (`HotSpot C2 JIT Intrinsics`)** ของ JVM ทำให้ระบบใดก็ตามที่รับค่า Base64 จากภายนอก (เช่น `Authorization` Header, JWT Token, Cookie, API Payload) เสี่ยงต่อ **Memory Leak + Unauthenticated RCE** ทันที หากเข้าเงื่อนไขครบทั้ง 3 ข้อ:

| ปัจจัยตรวจสอบ | สถานะที่ได้รับผลกระทบ (Vulnerable) | สถานะที่ปลอดภัย (Safe / Mitigated) |
| :--- | :--- | :--- |
| **1. ฮาร์ดแวร์ CPU** | `x86-64` ที่รองรับชุดคำสั่ง **`avx512vbmi`** (Intel Xeon Ice Lake / Sapphire Rapids+ หรือ AMD Zen 4+) | **ARM64** (AWS Graviton, Apple Silicon) หรือ `x86-64` รุ่นที่ไม่รองรับ `avx512vbmi` |
| **2. เวอร์ชัน Java** | **OpenJDK `17.0.6+` และ `18–27`** (รวม LTS 17, 21, 25 และ Oracle `8u511b33-perf`) ที่ยังไม่ได้ลงแพตช์ พ.ย. 2026 | OpenJDK 8 มาตรฐาน, OpenJDK 11, เวอร์ชัน `17.0.0–17.0.5`, หรืออัปเดตแพตช์ พ.ย. 2026 แล้ว |
| **3. JVM Flags** | รันด้วยค่าเริ่มต้น (เปิด C2 JIT Base64 Intrinsics) | ใส่ Flag **`-XX:-UseBASE64Intrinsics`** *(แนะนำสูงสุด ใช้ได้ทุกสถาปัตยกรรม)* |

> ⚠️ **คำเตือนสำคัญสำหรับ Kubernetes โหนดผสม (`amd64` + `arm64`):** ห้ามใช้ Flag `-XX:UseAVX=2` บนโหนด ARM64 (เช่น AWS Graviton) เด็ดขาดเพราะจะทำให้ JVM สตาร์ตไม่ขึ้น (`CrashLoopBackOff`) ให้ใช้ **`-XX:-UseBASE64Intrinsics`** เสมอ และ **ระวังการตั้ง `JAVA_TOOL_OPTIONS` ทับค่าเดิมของแอป** (เช่น `-XX:MaxRAMPercentage=75.0`) ต้องนำค่าเดิมมาต่อท้ายด้วยเสมอ!

---

## 2. สคริปต์ Bash สแกนโฮสต์ครบทั้ง CPU Flag, Java Binaries & Running PIDs (`check_java4shell.sh`)

```bash
#!/usr/bin/env bash
set -euo pipefail

HOSTNAME_STR=$(hostname -f 2>/dev/null || hostname)
ARCH=$(uname -m)
HAS_AVX512_VBMI="no"
RISK_FOUND=0

echo "=== CVE-2026-114938 (Java4Shell) Audit : ${HOSTNAME_STR} ==="

if "$ARCH" == "x86_64" && grep -qwi "avx512vbmi" /proc/cpuinfo 2>/dev/null; then
    HAS_AVX512_VBMI="yes"
fi
echo "[*] Architecture: ${ARCH} | AVX-512 VBMI: ${HAS_AVX512_VBMI}"

if "$HAS_AVX512_VBMI" != "yes"; then
    echo "[OK] ฮาร์ดแวร์ไม่รองรับ AVX-512 VBMI (ปลอดภัยระดับ CPU)"
    exit 0
fi

is_affected_version() {
    local clean_ver major minor patch
    clean_ver=$(echo "$1" | sed -E 's/^1\.([0-9]+).*/\1/' | grep -oE '^[0-9]+(\.[0-9]+\.[0-9]+)?' || true)
    major=$(echo "$clean_ver" | cut -d. -f1)
    minor=$(echo "$clean_ver" | cut -d. -f2 -s); minor=${minor:-0}
    patch=$(echo "$clean_ver" | cut -d. -f3 -s); patch=${patch:-0}
    -z "$major" && { echo "unknown"; return; }
    if | "$minor" -gt 0 ); then
        echo "yes"
    elif "$major" -ge 18 && "$major" -le 27; then
        echo "yes"
    else
        echo "no"
    fi
}

declare -A JAVA_BINS
command -v java >/dev/null 2>&1 && JAVA_BINS["$(readlink -f "$(command -v java)")"]=1
for pid_exe in /proc/[0-9]*/exe; do
    if -r "$pid_exe"; then
        target=$(readlink -f "$pid_exe" 2>/dev/null || true)
        "$target" == */bin/java && JAVA_BINS["$target"]=1
    fi
done

[[ ${#JAVA_BINS[@]} -eq 0 ]] && { echo "[OK] ไม่พบการติดตั้ง Java บนเครื่องนี้"; exit 0; }

for bin in "${!JAVA_BINS[@]}"; do
    ver_out=$("$bin" -version 2>&1 | head -n 1 || true)
    ver_num=$(echo "$ver_out" | grep -oE '"[^"]+"' | tr -d '"' || echo "unknown")
    if "$(is_affected_version "$ver_num")" == "yes"; then
        echo "[!] AT RISK Binary: ${bin} (${ver_out})"
        RISK_FOUND=1
    else
        echo "[OK] Safe Binary: ${bin} (${ver_out})"
    fi
done

for pid in $(pgrep -x java || true); do
    cmdline=$(tr '\0' ' ' < "/proc/${pid}/cmdline" 2>/dev/null || true)
    if echo "$cmdline" | grep -qE -- '(-XX:-UseBASE64Intrinsics|-XX:UseAVX=[0-2]\b)'; then
        echo "[MITIGATED] PID ${pid} มี JVM Mitigation Flag แล้ว"
    else
        echo "[WARNING] PID ${pid} ยังไม่มี Mitigation Flag!"
        RISK_FOUND=1
    fi
done

"$RISK_FOUND" -eq 1 && { echo "สรุปผล: [AT RISK]"; exit 1; } || { echo "สรุปผล: [SAFE / MITIGATED]"; exit 0; }
```

---

## 3. Ansible Playbook กวาดตรวจทั้ง Fleet และออกรายงาน CSV (`audit_java4shell.yml`)

รันขนานทีละ 20 เครื่องด้วย `ansible-playbook -i inventory.ini audit_java4shell.yml -f 20`:

```yaml
---
- name: Audit Servers for CVE-2026-114938 (Java4Shell) Exposure
  hosts: all
  become: true
  gather_facts: true
  vars:
    report_file: "./java4shell_audit_report.csv"
  tasks:
    - name: Check if x86_64 CPU supports AVX-512 VBMI
      ansible.builtin.shell: |
        if [ "{{ ansible_architecture }}" = "x86_64" ] && grep -qwi "avx512vbmi" /proc/cpuinfo; then
          echo "yes"
        else
          echo "no"
        fi
      register: avx512_vbmi_check
      changed_when: false

    - name: Discover Java binaries and running JVM processes
      ansible.builtin.shell: |
        set -o pipefail
        BINS=""
        command -v java >/dev/null 2>&1 && BINS=$(readlink -f "$(command -v java)")
        PROC_BINS=$(find /proc/[0-9]*/exe -lname "*/bin/java" 2>/dev/null | xargs -r readlink -f | sort -u)
        ALL_BINS=$(printf "%s\n%s\n" "$BINS" "$PROC_BINS" | grep -v '^$' | sort -u)
        [ -z "$ALL_BINS" ] && { echo "NO_JAVA"; exit 0; }
        for b in $ALL_BINS; do
          v=$("$b" -version 2>&1 | head -n 1 | grep -oE '"[^"]+"' | tr -d '"')
          echo "${b}=${v}"
        done
      args:
        executable: /bin/bash
      register: java_binaries_info
      changed_when: false

    - name: Check running Java processes for mitigation JVM flags
      ansible.builtin.shell: |
        PIDS=$(pgrep -x java || true)
        [ -z "$PIDS" ] && { echo "NO_RUNNING_PROCESS"; exit 0; }
        UNMITIGATED=0
        for p in $PIDS; do
          CMD=$(tr '\0' ' ' < "/proc/${p}/cmdline" 2>/dev/null || true)
          echo "$CMD" | grep -qE -- '(-XX:-UseBASE64Intrinsics|-XX:UseAVX=[0-2]\b)' || UNMITIGATED=$((UNMITIGATED + 1))
        done
        [ "$UNMITIGATED" -gt 0 ] && echo "UNMITIGATED_PIDS:${UNMITIGATED}" || echo "ALL_MITIGATED"
      args:
        executable: /bin/bash
      register: jvm_mitigation_status
      changed_when: false

    - name: Evaluate host vulnerability posture
      ansible.builtin.set_fact:
        host_vuln_status: >-
          {%- if avx512_vbmi_check.stdout | trim != 'yes' -%}SAFE_NO_AVX512VBMI
          {%- elif java_binaries_info.stdout | trim == 'NO_JAVA' -%}SAFE_NO_JAVA
          {%- elif jvm_mitigation_status.stdout | trim == 'ALL_MITIGATED' -%}MITIGATED_VIA_JVM_FLAG
          {%- else -%}REVIEW_REQUIRED{%- endif -%}

    - name: Initialize CSV report header on control node
      ansible.builtin.copy:
        dest: "{{ report_file }}"
        content: "hostname,ip_address,arch,avx512vbmi,java_versions,process_mitigation,status\n"
        force: false
      delegate_to: localhost
      run_once: true

    - name: Append host audit result to CSV report
      ansible.builtin.lineinfile:
        path: "{{ report_file }}"
        line: "{{ inventory_hostname }},{{ ansible_default_ipv4.address | default('N/A') }},{{ ansible_architecture }},{{ avx512_vbmi_check.stdout | trim }},\"{{ java_binaries_info.stdout_lines | join(' | ') }}\",{{ jvm_mitigation_status.stdout | trim }},{{ host_vuln_status | trim }}"
      delegate_to: localhost
      throttle: 1
```

---

## 4. สคริปต์สแกน Kubernetes Pods บนโหนด `amd64` & คำสั่ง Rollout ฉุกเฉิน

### 4.1 สแกน Image ด้วย Trivy / Syft และสแกน Running Pods ด้วย `kubectl`
```bash
# สแกน Container Image โดยไม่ต้องรันจริง
trivy image --scanners vuln --severity CRITICAL,HIGH <IMAGE_NAME:TAG>
syft <IMAGE_NAME:TAG> -o json | jq -r '.artifacts[] | select(.name | test("openjdk|temurin|corretto|zulu|jre|jdk"; "i")) | "\(.name) -> \(.version)"'

# คำสั่ง Rollout ฉุกเฉินบน Kubernetes Deployment (ตรวจค่า JAVA_TOOL_OPTIONS เดิมก่อนเสมอ!)
kubectl describe deployment/<DEPLOYMENT_NAME> -n <NAMESPACE> | grep -A2 JAVA_TOOL_OPTIONS
kubectl set env deployment/<DEPLOYMENT_NAME> JAVA_TOOL_OPTIONS="-XX:-UseBASE64Intrinsics" -n <NAMESPACE>
kubectl rollout status deployment/<DEPLOYMENT_NAME> -n <NAMESPACE>
kubectl logs deployment/<DEPLOYMENT_NAME> -n <NAMESPACE> | grep "Picked up JAVA_TOOL_OPTIONS"
```

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/02 - Critical CVEs & Zero-Day/CVE-2026-124286 - ช่องโหว่ Erlang-OTP & Elixir TLS 1.2 Client Bypass, Suricata Lua & Sentinel SOAR.md | Tags: chunk, couchdb, cve-2026-124286, data, elixir, erlang, hs_buf, hs_parts, rabbitmq, sentinel, suricata-lua, tls, zeek | โยงถึง: -]

# 🔴 เจาะลึก `CVE-2026-124286` (CVSS 9.1): ช่องโหว่ Erlang/OTP & Elixir TLS 1.2 Client ข้ามการตรวจใบรับรอง พร้อม Suricata Lua & Sentinel SOAR

---

## 1. ประเด็นเทคนิคสำคัญที่ต้องเข้าใจให้ถูก (Root Cause & Misconceptions)

**`CVE-2026-124286`** (`GHSA-7mff-v332-665j`, CVSS 4.0: **9.1 Critical**, `CWE-347`) เป็นช่องโหว่ใน **Erlang/OTP `ssl` Client** ที่ส่งผลกระทบในวงกว้างต่อ **RabbitMQ**, **CouchDB**, และแอปพลิเคชันภาษา **Elixir** (`Phoenix`, `Finch`, `Mint`, `Hackney`):

1. **ไม่ได้ส่ง "Certificate ปลอม" แต่ "ไม่ส่ง Certificate เลย":** ผู้โจมตีในตำแหน่ง MitM จะข้ามการส่งข้อความ `Certificate` (`0x0b`) ออกไปทั้งหมด แล้วส่ง `ServerKeyExchange` (`0x0c`) แบบไม่มีลายเซ็น (Unsigned) บน TLS 1.2 / DTLS 1.2 (กลุ่ม Ephemeral Key Exchange เช่น ECDHE/DHE) ทำให้ Erlang/OTP `ssl` client ยอมรับการเชื่อมต่อทันทีโดยไม่ตรวจอะไรเลย!
2. **Certificate Pinning ช่วยไม่ได้หากยังไม่แพตช์!** เนื่องจากขั้นตอนตรวจใบรับรองถูกข้ามไปทั้งหมด ฟังก์ชัน `{verify, verify_peer}` และ `verify_fun` (ที่ใช้ทำ Pinning) จึง **ไม่ถูกเรียกทำงานเลย**
3. **กระทบทั้ง Elixir และ DTLS 1.2:** การตั้ง Workaround `{versions, ['tlsv1.3']}` ช่วยได้เฉพาะ TLS ปกติ แต่ไม่ครอบคลุมระบบที่ใช้ DTLS 1.2

### ตารางเวอร์ชันที่แก้ไขแล้ว (ต้องตรวจทั้งเลข OTP และเลข `ssl` App!)
| สายเวอร์ชัน (Branch) | เวอร์ชัน Erlang/OTP ที่ปลอดภัย | เวอร์ชัน `ssl` Application ที่ปลอดภัย |
| :--- | :--- | :--- |
| **OTP 29** | **`29.0.3`** ขึ้นไป | **`11.7.3`** ขึ้นไป |
| **OTP 28** | **`28.5.0.9`** ขึ้นไป | **`11.6.0.8`** ขึ้นไป |
| **OTP 27** | **`27.3.4.14`** ขึ้นไป | **`11.2.12.10`** ขึ้นไป |
| **OTP 17.0 – 26.x** | *EOL — ต้องอัปเกรดข้ามสาย* | *ต่ำกว่าด้านบนทั้งหมดถือว่าเสี่ยง* |

### คำสั่งตรวจเวอร์ชันจริงแบบละเอียด (Linux / Container)
```bash
erl -noshell -eval '
  application:load(ssl),
  {ok, SslVsn} = application:get_key(ssl, vsn),
  VsnFile = filename:join([code:root_dir(), "releases", erlang:system_info(otp_release), "OTP_VERSION"]),
  {ok, OtpVsn} = file:read_file(VsnFile),
  io:format("OTP: ~sSSL: ~s~n", [OtpVsn, SslVsn]),
  halt().'
```

---

## 2. การตรวจจับระดับเครือข่าย (Zeek Sigma & Suricata Lua Stream Parser)

### 2.1 กฎ Sigma สำหรับ Zeek SSL Logs (`Certificate-less TLS 1.2 Handshake`)
```yaml
title: Certificate-less TLS 1.2 Handshake (CVE-2026-124286)
id: 8c4e1a2b-9d3f-4b5e-8a1c-202612428601
status: experimental
logsource:
    product: zeek
    service: ssl
detection:
    selection:
        version: 'TLSv12'
        established: true
    missing_cert:
        - cert_chain_fuids: null
        - cert_chain_fuids: ''
        - cert_chain_fuids: '[]'
    filter_legit_nocert:
        cipher|contains:
            - 'anon'
            - 'PSK'
            - 'SRP'
    filter_resumption:
        resumed: true
    condition: selection and missing_cert and not (filter_legit_nocert or filter_resumption)
level: high
tags:
    - attack.credential_access
    - attack.collection
    - cve.2026-124286
```

### 2.2 สคริปต์ Suricata Lua (`/etc/suricata/rules/detect_cve_2026_124286.lua`)
แก้ข้อจำกัดของ Raw Content Rule กรณี `ServerHello` + `Certificate` + `ServerKeyExchange` ถูกแพ็กรวมใน TCP Packet เดียวกัน และ **ไม่เกิด False Positive กับ TLS Session Resumption** (เพราะ Session Resumption ส่ง `ChangeCipherSpec 0x14` โดยไม่มี `ServerKeyExchange 0x0c`):

```lua
function init(args)
    local needs = {}
    needs["stream"] = tostring(true)
    return needs
end

local function is_nocert_cipher(cs)
    if cs == 0x0018 or cs == 0x001B or cs == 0x0034 or cs == 0x003A or cs == 0x006C or cs == 0x006D then return true end
    if (cs >= 0x008A and cs <= 0x0095) or (cs >= 0x00A6 and cs <= 0x00B9) then return true end
    if (cs >= 0xC015 and cs <= 0xC022) or (cs >= 0xC033 and cs <= 0xC03B) then return true end
    if (cs >= 0xC0A4 and cs <= 0xC0AB) or (cs >= 0xCCAB and cs <= 0xCCAE) then return true end
    return false
end

function match(args)
    local data = args["stream"]
    if not data or #data < 15 then return 0 end

    local hs_parts, pos, data_len, rec_count, total_hs_bytes = {}, 1, #data, 0, 0
    while pos + 4 <= data_len and rec_count < 16 and total_hs_bytes < 16384 do
        local rec_type = string.byte(data, pos)
        local ver_maj, ver_min = string.byte(data, pos + 1, pos + 2)
        local len_hi, len_lo = string.byte(data, pos + 3, pos + 4)
        local rec_len = len_hi * 256 + len_lo
        if rec_type ~= 0x16 or ver_maj ~= 0x03 or ver_min > 0x03 or rec_len == 0 then break end
        local payload_end = math.min(pos + 4 + rec_len, data_len)
        if pos + 5 <= payload_end then
            local chunk = string.sub(data, pos + 5, payload_end)
            hs_parts[#hs_parts + 1] = chunk
            total_hs_bytes = total_hs_bytes + #chunk
        end
        pos = pos + 5 + rec_len
        rec_count = rec_count + 1
    end
    if #hs_parts == 0 then return 0 end

    local hs_buf = table.concat(hs_parts)
    local hs_len, hpos = #hs_buf, 1
    local seen_server_hello, is_tls12, seen_valid_cert = false, false, false

    while hpos + 3 <= hs_len do
        local htype = string.byte(hs_buf, hpos)
        local b1, b2, b3 = string.byte(hs_buf, hpos + 1, hpos + 3)
        local mlen = b1 * 65536 + b2 * 256 + b3
        local body_start, body_end = hpos + 4, hpos + 3 + mlen

        if htype == 0x02 then
            if body_start + 34 <= hs_len and body_end <= hs_len then
                local sh_maj, sh_min = string.byte(hs_buf, body_start, body_start + 1)
                if sh_maj ~= 0x03 or sh_min ~= 0x03 then return 0 end
                is_tls12, seen_server_hello = true, true
                local sid_len = string.byte(hs_buf, body_start + 34)
                local cs_pos = body_start + 35 + sid_len
                if cs_pos + 1 <= body_end then
                    local cs_hi, cs_lo = string.byte(hs_buf, cs_pos, cs_pos + 1)
                    if is_nocert_cipher(cs_hi * 256 + cs_lo) then return 0 end
                end
            else break end
        elseif htype == 0x0b then
            if body_start + 2 <= hs_len then
                local c1, c2, c3 = string.byte(hs_buf, body_start, body_start + 2)
                if (c1 * 65536 + c2 * 256 + c3) > 0 then return 0 end
            end
        elseif htype == 0x0c then
            if seen_server_hello and is_tls12 and not seen_valid_cert then return 1 end
            return 0
        end
        if body_end > hs_len then break end
        hpos = body_end + 1
    end
    return 0
end
```

---

## 3. สถาปัตยกรรมเชื่อม Suricata ➔ Microsoft Sentinel + Human-in-the-Loop SOAR
1. **Ingestion-Time Transformation (AMA + DCR):** กรองเฉพาะ `event_type in ("alert", "tls")` จาก `/var/log/suricata/eve.json` เข้าตาราง `SuricataEve_CL` เพื่อประหยัดค่า Log Ingestion
2. **MDE Correlation KQL:** Join `SuricataEve_CL` (`VictimIp`) เข้ากับ `DeviceNetworkEvents` ของเครื่องที่รัน `beam.smp` / `erl.exe` เพื่อยืนยันว่าเป็นเครื่อง Erlang/RabbitMQ จริง
3. **Human-in-the-Loop Selective Isolation:** ส่ง Adaptive Card เข้า Teams ให้ SOC Analyst ตรวจสอบและกดเลือก **Isolate เครื่องต้นทางที่เป็น MitM** (แทนการเผลอตัดเน็ตคลัสเตอร์ RabbitMQ/CouchDB โดยอัตโนมัติ)

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/02 - Critical CVEs & Zero-Day/CVE-2026-19868 - ช่องโหว่ SonicWall SonicOS SSL-VPN บายพาส SAML-MFA & ระบบล่าล็อกอัตโนมัติ sonic-hunter (Docker + Webhook).md | Tags: cve-2026-19868, docker-compose, mfa-bypass, python, saml-bypass, slack-webhook, sonicos, sonicwall, ssl-vpn, threat-hunting | โยงถึง: คู่มือเข้ารหัส secrets ด้วย mozilla sops + age, ถอดรหัสใน ram & จำกัดสิทธิ์ ssh forced command + chroot sftp บน ci-cd, นิติวิทยาศาสตร์ saml xml (golden saml & xsw), kql cross-log, wireshark-lxml & สกัดรหัส lsass ด้วย volatility 3 + pypykatz]

# 🚨 `CVE-2026-19868` — ช่องโหว่ SonicWall SonicOS SSL-VPN บายพาส `SAML`/`MFA` & ระบบล่าล็อกอัตโนมัติ `sonic-hunter` (`Docker` + `Webhook`)

> **แหล่งอ้างอิงข่าวกรอง:** รายงานจาก CyberSecurityNews (*"SonicOS SSL-VPN Vulnerability CVE-2026-19868 Exploited in the Wild"*, พ.ย. 2569) เปิดเผยช่องโหว่ด้านการจัดการสถานะการยืนยันตัวตนใน **SonicWall SonicOS SSL-VPN** (`CVE-2026-19868`, คะแนน **CVSS 7.1**) ซึ่งเปิดทางให้ผู้โจมตีที่มีรหัสผ่านพื้นฐานสามารถข้ามขั้นตอน `SAML Authentication` และ `MFA` เข้าสู่เครือข่ายภายในองค์กรได้โดยตรง และมีรายงานแนวโน้มการโจมตีจริงในสภาพแวดล้อมใช้งานจริงแล้ว

---

## 1. วิเคราะห์เจาะลึกกลไกช่องโหว่ & เส้นทางผู้บุกรุก (`MITRE ATT&CK Kill Chain`)

หลักการ **"Complexity Is Fragile"** สะท้อนชัดเจนในช่องโหว่นี้: เมื่อองค์กรผูกการทำ `MFA` ไว้กับ `Identity Provider (IdP)` ภายนอกผ่านโปรโตคอล `SAML` เพียงจุดเดียว ความบกพร่องในการจัดการ State ของฝั่ง `Service Provider (SonicOS)` จึงทำให้ปราการทั้งสองชั้นพังทลายพร้อมกัน

1. **Initial Access (`T1078 Valid Accounts`):** ผู้โจมตีไม่ได้เจาะทะลุ IdP โดยตรง แต่รวบรวม `Username / Password` พื้นฐานของพนักงานมาก่อนผ่าน `Phishing`, `Credential Stuffing`, หรือซื้อข้อมูลรั่วไหลจาก Dark Web
2. **Defense Evasion & MFA Bypass (`T1556 Modify Authentication Process`):**
   - ตามปกติ SonicOS ต้องส่งตัวผู้ใช้ไปตรวจสอบสิทธิ์และประทับตรา MFA ที่ฝั่ง `IdP` (เช่น Entra ID / Okta / ADFS) แล้วรับ `SAML Assertion` กลับมาเปิดประตู
   - ใน `CVE-2026-19868` การจัดการสถานะ (`State Management`) ของ SAML SSO ภายใน SonicOS มีช่องโหว่ ผู้โจมตีใช้ Credential ขั้นต้นเริ่มต้นการเชื่อมต่อแล้วส่ง **Crafted Requests** บิดเบือนลำดับขั้นตอน หลอกให้ SonicOS เชื่อว่าผ่านการรับรองจาก IdP เสร็จสิ้นแล้ว (ข้ามการ Redirect ไปยัง IdP)
   - ส่งผลให้ **MFA ที่ผูกอยู่กับ SAML IdP ถูกข้ามไปโดยปริยาย** โดยไม่มีแจ้งเตือน Push Notification ใดๆ ไปที่มือถือของเหยื่อ
3. **Lateral Movement (`T1021 Remote Services`):** เมื่อได้ IP ภายในจาก SSL-VPN Pool ผู้โจมตีจะสแกนเครือข่ายภายใน (`East-West Traffic`) เข้าถึงเซิร์ฟเวอร์สำคัญผ่าน `RDP`, `SSH`, `SMB` เพื่อขโมยข้อมูลวิจัย/ความลับองค์กร หรือฝัง `Ransomware`

---

## 2. มาตรการแก้ไข ป้องกันเชิงสถาปัตยกรรม & ข้อกำหนด `TOR` ระดับองค์กร

1. **อัปเดต Firmware เร่งด่วน (`Patching`):** ติดตาม SonicWall PSIRT Advisory และอัปเกรด SonicOS ทันที (เช่น **Gen7** อัปเกรดเป็น `7.3.4-7013` ขึ้นไป หรือ **Gen8** เป็น `8.2.3-8015` ขึ้นไป) เพื่อซ่อมตรรกะตรวจสอบ SAML State
2. **แยกชั้นการยืนยันตัวตน (`Authentication Decoupling / Independent MFA`):** ไม่พึ่งพา MFA ที่ผูกกับ SAML IdP เพียงจุดเดียว ให้บังคับใช้ **`Client Certificate (Mutual TLS)`** ที่ติดตั้งเฉพาะบนเครื่องบริษัท หรือ **Hardware Token** ที่ทำงานแยกขาดจาก SAML Flow
3. **Zero Trust Micro-segmentation & Source IP Allowlist:** จำกัดสิทธิ์ของ IP Pool ที่แจกให้ SSL-VPN Client ให้เข้าถึงได้เฉพาะแอปพลิเคชันที่จำเป็นตามบทบาท (`Least Privilege`) แยก `Management VLAN` ออกจาก VPN Zone เด็ดขาด และจำกัด Source IP ที่อนุญาตให้เข้าหน้า SSL-VPN ในช่วงรอแพตช์
4. **ข้อกำหนดพิเศษสำหรับร่าง `TOR` จัดซื้อ Gateway / Firewall (เช่น ห้องปฏิบัติการวิจัยชีวภาพหรือองค์กรข้อมูลมูลค่าสูง):**
   - **Zero Trust Continuous Verification:** ระบบต้องรองรับการตรวจสอบสิทธิ์และสถานะอุปกรณ์ตลอดอายุการใช้งาน Session ไม่ใช่ตรวจผ่านหน้าประตูครั้งเดียวจบ
   - **Independent Multi-Layer MFA:** ระบบต้องรองรับการบังคับใช้ MFA หรือ Device Certificate ที่ทำงานเป็นอิสระแยกส่วนจากโปรโตคอล SAML เพื่อป้องกันภาวะล้มโดมิโน (`Single Point of Authentication Failure`)

---

## 3. สคริปต์ Python แกะรอย `Syslog Time-Based Discrepancy` สำหรับงาน Forensics

หัวใจของการล่าช่องโหว่นี้ในไฟล์ Syslog คือการหา **"ความขัดแย้งของลำดับเหตุการณ์ (`Log Discrepancies`)"**: พบเหตุการณ์เชื่อมต่อ `SSL-VPN Login Successful` (`m=1154`) แต่เมื่อย้อนดูกรอบเวลา **5 นาทีก่อนหน้า** กลับไม่พบเหตุการณ์ `SAML Authentication Successful` (`m=6000`):

```python
import re
from datetime import datetime, timedelta

def forensic_saml_discrepancy_hunter(log_path):
    """
    สคริปต์แกะรอย SAML Bypass Forensics จากไฟล์ SonicWall Syslog
    ตรวจจับ Time-based Log Discrepancy (มี SSL-VPN Login แต่ไม่มี SAML Auth นำหน้าภายใน 5 นาที)
    """
    print("[*] เริ่มวิเคราะห์ไฟล์ SonicWall Syslog เพื่อค้นหาความขัดแย้งของเวลา (Log Discrepancies)...")

    # รูปแบบ Regex พื้นฐานสำหรับ SonicWall Syslog: m=1154 (SSL-VPN Login Success), m=6000 (SAML Auth Success)
    log_pattern = re.compile(
        r'time="(?P<time>\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})".*?m=(?P<msg_id>\d+).*?usr="(?P<user>[^"]+)".*?src=(?P<src_ip>[^\s"]+)'
    )

    saml_timestamps = {}
    anomalies = []

    try:
        with open(log_path, 'r', encoding='utf-8') as file:
            for line in file:
                match = log_pattern.search(line)
                if match:
                    event_time_str = match.group('time')
                    msg_id = match.group('msg_id')
                    user = match.group('user')
                    src_ip = match.group('src_ip')

                    try:
                        event_time = datetime.strptime(event_time_str, "%Y-%m-%d %H:%M:%S")
                    except ValueError:
                        continue

                    # 1. บันทึกเวลาล่าสุดที่ผู้ใช้ผ่านด่าน SAML สำเร็จ
                    if msg_id == '6000':
                        saml_timestamps[user] = event_time

                    # 2. พบการเข้าประตู SSL-VPN สำเร็จ -> ตรวจสอบประวัติย้อนหลัง
                    elif msg_id == '1154':
                        last_saml_time = saml_timestamps.get(user)

                        # เงื่อนไข Discrepancy: ไม่เคยมีประวัติ SAML เลย หรือห่างเกิน 5 นาที
                        if not last_saml_time or (event_time - last_saml_time) > timedelta(minutes=5):
                            anomalies.append({
                                'user': user,
                                'time': event_time_str,
                                'ip': src_ip,
                                'issue': 'Log Discrepancy: SSL-VPN Login สำเร็จ แต่ไม่มี SAML Event ในช่วงเวลา 5 นาทีก่อนหน้า'
                            })

        print("\n" + "=" * 60)
        if anomalies:
            print(f"[!] พบการเข้าสู่ระบบที่น่าสงสัยเข้าข่าย SAML Bypass ({len(anomalies)} รายการ):")
            for alert in anomalies:
                print(f"  - เวลา: {alert['time']} | บัญชี: {alert['user']} | IP ต้นทาง: {alert['ip']}")
                print(f"    > สาเหตุ: {alert['issue']}")
            print("\nคำแนะนำ: Isolate IP/Session เหล่านี้และตรวจสอบ Lateral Movement ทันที")
        else:
            print("[OK] ไม่พบความขัดแย้งของเหตุการณ์ SAML/SSL-VPN ในไฟล์ Log นี้")
        print("=" * 60)

    except FileNotFoundError:
        print(f"[ERROR] ไม่พบไฟล์ Log ในเส้นทางที่ระบุ: {log_path}")

# ตัวอย่างการรัน:
# forensic_saml_discrepancy_hunter('sonicwall_syslog.txt')
```

---

## 4. ระบบเฝ้าระวังอัตโนมัติ 24 ชม. `sonic-hunter` (SonicOS REST API + Slack/Teams Webhook + Docker Compose)

เพื่อเฝ้าระวังแบบ Real-Time ตลอด 24 ชั่วโมงโดยดึงข้อมูลตรงจาก **SonicOS REST API** (`/api/sonicos/auth` และ `/api/sonicos/reporting/log` เช็ก `event_id == 1464` SAML Success เทียบกับ `event_id in [1154, 1080]` SSL-VPN Login) พร้อมยิงแจ้งเตือนเข้า **Slack หรือ Microsoft Teams Incoming Webhook**

> 💡 **ข้อควรระวังสำคัญเรื่อง `cron` ใน Docker:** ระบบ `cron` ใน Linux Container จะ **ล้างค่า Environment Variables (`.env`) ทิ้งทั้งหมดตอนรันงาน** ทำให้สคริปต์ Python มองไม่เห็นรหัสผ่านที่ส่งมาจาก `docker-compose.yml` แนวทาง **Docker-Native** ที่เสถียรและปลอดภัยที่สุดคือการตัด `cron` ออก แล้วให้ Python รัน `while True` Native Loop คู่กับพารามิเตอร์ `python -u` (Unbuffered Log) และดึงความลับผ่าน `.env`

### 4.1 โครงสร้างโปรเจกต์ `sonic-hunter/`
```text
sonic-hunter/
├── Dockerfile
├── docker-compose.yml
├── requirements.txt
├── .env              # (ห้ามอัปโหลดขึ้น Git! ใส่ใน .gitignore หรือเข้ารหัสด้วย SOPS)
└── scanner.py
```

### 4.2 ไฟล์ `requirements.txt`
```text
requests
urllib3
```

### 4.3 ไฟล์ `.env`
```dotenv
# ตั้งค่าไฟร์วอลล์ SonicWall
FW_IP=192.168.1.99
FW_PORT=443
FW_USERNAME=admin
FW_PASSWORD=your_super_secret_password

# ตั้งค่า Incoming Webhook (ใช้ได้ทั้ง Slack และ Microsoft Teams)
WEBHOOK_URL=https://hooks.slack.com/services/YOUR_WORKSPACE/YOUR_CHANNEL/YOUR_TOKEN

# ระยะเวลาสแกน (วินาที) - 300 วินาที = 5 นาที
SCAN_INTERVAL=300
```

### 4.4 ไฟล์ `Dockerfile` (Docker-Native รุ่นเบาและพ่น Real-Time Log)
```dockerfile
FROM python:3.9-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY scanner.py .

# รันด้วย -u (unbuffered) เพื่อให้พ่น Log ออกมาที่ Docker แบบ Real-time ทันที
CMD ["python", "-u", "scanner.py"]
```

### 4.5 ไฟล์ `docker-compose.yml` (พร้อม Timezone & Log Rotation ป้องกันดิสก์เต็ม)
```yaml
services:
  sonic-hunter:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: sonic-hunter-container
    restart: unless-stopped
    env_file:
      - .env
    environment:
      - TZ=Asia/Bangkok
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

### 4.6 โค้ดสคริปต์หลัก `scanner.py`
```python
import os
import json
import time
import urllib3
import requests
from datetime import datetime

# ปิดแจ้งเตือน SSL Certificate กรณีอุปกรณ์ Firewall ใช้ Self-signed
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

# โหลดค่าคอนฟิกจาก Environment Variables
FW_IP = os.getenv("FW_IP")
PORT = os.getenv("FW_PORT", "443")
USERNAME = os.getenv("FW_USERNAME")
PASSWORD = os.getenv("FW_PASSWORD")
WEBHOOK_URL = os.getenv("WEBHOOK_URL")
SCAN_INTERVAL = int(os.getenv("SCAN_INTERVAL", "300"))

BASE_URL = f"https://{FW_IP}:{PORT}/api/sonicos"
HEADERS = {
    "Accept": "application/json",
    "Content-Type": "application/json",
    "Accept-Encoding": "application/json"
}

def authenticate():
    auth_url = f"{BASE_URL}/auth"
    try:
        response = requests.post(auth_url, auth=(USERNAME, PASSWORD), headers=HEADERS, verify=False, timeout=10)
        if response.status_code == 200:
            print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] ยืนยันตัวตน SonicOS API สำเร็จ กำลังดึง Log...")
            return True
        else:
            print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] ยืนยันตัวตนไม่สำเร็จ: HTTP {response.status_code}")
            return False
    except Exception as e:
        print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] ข้อผิดพลาดการเชื่อมต่อ: {e}")
        return False

def send_webhook_alert(alerts):
    """ส่งแจ้งเตือนไปยัง Slack หรือ MS Teams Incoming Webhook"""
    if not WEBHOOK_URL:
        print("[WARN] ไม่พบ WEBHOOK_URL ข้ามการส่งแจ้งเตือน")
        return

    message = "🚨 *สัญญาณเตือนภัยฉุกเฉินระดับสีแดง!* 🚨\nตรวจพบพฤติกรรมหลบเลี่ยง SAML/MFA (CVE-2026-19868):\n\n"
    for alert in alerts:
        message += f"⏰ เวลา: {alert['timestamp']} | 👤 บัญชี: {alert['user']} | 🌐 IP: {alert['source_ip']}\n"
    message += "\n*แนวทางปฏิบัติ:* ตรวจสอบ Access Log และระงับบัญชีที่น่าสงสัยทันที!"

    try:
        response = requests.post(
            WEBHOOK_URL,
            data=json.dumps({"text": message}),
            headers={'Content-Type': 'application/json'},
            timeout=10
        )
        # MS Teams บางครั้งตอบกลับด้วย 202 Accepted ส่วน Slack ตอบ 200 OK
        if response.status_code in [200, 202]:
            print("[OK] ส่งสัญญาณแจ้งเตือนเข้า Webhook สำเร็จ!")
        else:
            print(f"[WARN] การส่ง Webhook ขัดข้อง: HTTP {response.status_code} - {response.text}")
    except Exception as e:
        print(f"[ERROR] ขัดข้องในการส่ง Webhook: {e}")

def fetch_and_analyze_logs():
    log_url = f"{BASE_URL}/reporting/log"
    try:
        response = requests.get(log_url, headers=HEADERS, verify=False, timeout=15)
        if response.status_code != 200:
            print(f"[WARN] ไม่สามารถดึง Log ได้: HTTP {response.status_code}")
            return

        logs = response.json()
        # 1. รวบรวมรายชื่อผู้ใช้ที่ผ่าน SAML Success (event_id == 1464)
        saml_success_users = set(
            entry.get("user_name")
            for entry in logs.get("log_entries", [])
            if entry.get("event_id") == 1464
        )
        suspicious_logins = []

        # 2. ตรวจจับการ Login SSL-VPN (event_id 1154 หรือ 1080) ที่ไม่มี SAML นำหน้า
        for entry in logs.get("log_entries", []):
            if entry.get("event_id") in [1154, 1080]:
                user = entry.get("user_name")
                if user and user not in saml_success_users:
                    suspicious_logins.append({
                        "timestamp": entry.get("timestamp", "unknown"),
                        "user": user,
                        "source_ip": entry.get("src_ip", "unknown"),
                        "event_id": entry.get("event_id")
                    })

        if suspicious_logins:
            print(f"[ALERT] พบความผิดปกติ {len(suspicious_logins)} รายการ!")
            send_webhook_alert(suspicious_logins)
        else:
            print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] สถานะปกติ ไม่พบการล็อกอินที่ข้าม SAML")
    except Exception as e:
        print(f"[ERROR] ข้อผิดพลาดระหว่างวิเคราะห์: {e}")

def logout():
    requests.delete(f"{BASE_URL}/auth", headers=HEADERS, verify=False, timeout=10)

if __name__ == "__main__":
    if not all([FW_IP, USERNAME, PASSWORD]):
        print("[FATAL] ขาดข้อมูลใน .env (FW_IP, FW_USERNAME, FW_PASSWORD) ไม่สามารถเริ่มทำงานได้!")
        exit(1)

    print(f"[*] เริ่มต้นระบบสแกนอัตโนมัติ sonic-hunter (รอบละ {SCAN_INTERVAL} วินาที)...")
    while True:
        if authenticate():
            fetch_and_analyze_logs()
            logout()
        time.sleep(SCAN_INTERVAL)
```

### 4.7 คำสั่งรันและจัดการ Container
```bash
# สร้างและรันเบื้องหลัง
docker compose up -d --build

# ตรวจสอบ Log แบบ Real-time
docker compose logs -f

# หยุดและลบ Container
docker compose down
```

> 🔗 **คู่มือต่อยอดด้าน DevSecOps Secrets & DFIR เชิงลึกจากเคสนี้:**
> - คู่มือเข้ารหัส Secrets ด้วย Mozilla SOPS + Age, ถอดรหัสใน RAM & จำกัดสิทธิ์ SSH Forced Command + Chroot SFTP บน CI-CD
> - นิติวิทยาศาสตร์ SAML XML (Golden SAML & XSW), KQL Cross-Log, Wireshark-lxml & สกัดรหัส LSASS ด้วย Volatility 3 + pypykatz

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/02 - Critical CVEs & Zero-Day/CVE-2026-99362 (NFS2ROOT) - ช่องโหว่ Linux Kernel NFS Server (nfsd) Pre-Auth Root RCE.md | Tags: cve-2026-99362, heap-overflow, host-detection, kaslr-bypass, kubernetes, linux-kernel, nfs2root, nfsd | โยงถึง: -]

# 🔴 เจาะลึกและสรุปช่องโหว่ NFS2ROOT (`CVE-2026-99362`, CVSS 9.8): ยึดสิทธิ์ Root บน Linux Kernel NFS Server (`nfsd`) โดยไม่ต้องยืนยันตัวตน

---

## 1. ประเด็นสำคัญที่ต้องระวังความเข้าใจผิด (Fact-Check เชิงเทคนิค)

นักวิจัยจาก **ANSSI** (สำนักงานความมั่นคงไซเบอร์ฝรั่งเศส) และ **OpenSec** ค้นพบช่องโหว่ระดับ **Critical (`CVSS 9.8`)** ที่ซ่อนตัวอยู่ใน Linux Kernel มานานกว่า **12 ปี** (ตั้งแต่เวอร์ชัน `3.16` เมื่อปี 2014):

> ⚠️ **จุดที่ข่าวมักเขียนสลับกัน:** ช่องโหว่ **NFS2ROOT ไม่ได้เกิดในฝั่ง NFS Client** แต่เกิดจาก **Heap Out-of-Bounds Write ในตัว `Linux Kernel NFS Server (nfsd)`** ขณะทำ `reply caching` สำหรับคำสั่ง `SEQUENCE` บนโปรโตคอล **NFSv4.1 และ NFSv4.2**!  
> ดังนั้นเครื่องที่เสี่ยงคือ **Linux File Server, NAS, และ Kubernetes Storage Node ที่เปิดให้บริการ NFS Server (`TCP Port 2049`)** ไม่ใช่เครื่องลูกข่ายที่แค่สั่ง `mount` ไปใช้งาน

---

## 2. กลไกการโจมตีแบบ Pre-Auth & ความเสี่ยงใน Kubernetes / LAN

1. **Pre-Auth Heap Overflow + KASLR Bypass:**
   - ผู้โจมตี **ไม่ต้อง Login** — เพียงเชื่อมต่อเข้า `TCP Port 2049` แล้วต่อรองขนาด `reply cache` ให้เล็กที่สุด (`minimal cached reply size`) จากนั้นส่งแพ็กเก็ตให้เขียนข้อมูลทะลุขอบเขตใน Heap
   - ตัว NFS Server จะเผลอส่งข้อมูลหน่วยความจำบางส่วนที่ถูกเขียนทับกลับไปหาผู้โจมตีด้วย (**Kernel Memory Leak**) ทำให้ผู้โจมตีใช้คำนวณตำแหน่งหน่วยความจำเพื่อ **Bypass KASLR** แล้ววาง Callback สั่งรันโค้ดระดับ **Kernel (`Root` RCE)** ตอนปิดการเชื่อมต่อได้ทันที
2. **ไม่ต้องเปิดออกอินเทอร์เน็ตก็อันตรายสูง:**
   - แม้ไม่ได้เปิด Port 2049 สู่ Internet แต่หากผู้โจมตีเจาะเข้ามาได้ 1 จุดในวง LAN หรือหลุดเข้า Pod หนึ่งใน **Kubernetes Cluster** ที่ใช้ NFS เป็น **Persistent Volume Provider** จะสามารถยิงช่องโหว่นี้ทำ **Lateral Movement ยึด Storage Node ทั้งคลัสเตอร์และขโมย Kubernetes Secrets** ได้ทันที
3. **เวอร์ชันที่ได้รับผลกระทบ & เวอร์ชันที่แพตช์แล้ว:**
   - **ได้รับผลกระทบ:** Linux Kernel ตั้งแต่ `3.16` เป็นต้นมา (รวมถึง Ubuntu LTS `16.04–24.04` ที่ยังไม่ได้อัปเดต)
   - **Kernel ที่แก้ไขแล้ว:** **`6.12.117`**, **`6.18.61`**, **`7.3.2`**, **`7.4-rc1`** (และ Debian Security Update ล่าสุด)

---

## 3. แนวทางป้องกัน บรรเทาความเสี่ยงชั่วคราว & คำสั่งตรวจสอบ

### 3.1 สำรวจเครื่องที่เปิดใช้งาน NFS Server ในองค์กร (Inventory)
```bash
systemctl status nfs-server
exportfs -v
```
*(หากเครื่องใดไม่ได้ใช้งานจริง ให้สั่งปิดและระงับบริการทันที: `sudo systemctl disable --now nfs-server`)*

### 3.2 อัปเดต Kernel และ Reboot (การแก้ไขถาวร)
```bash
# บน Ubuntu / Debian
sudo apt update && sudo apt upgrade -y
sudo reboot

# หลังเครื่องกลับมาทำงาน ตรวจสอบเวอร์ชัน Kernel ที่รันจริง
uname -r
```

### 3.3 การบรรเทาความเสี่ยงชั่วคราว (หากยัง Reboot เพื่ออัปเดต Kernel ไม่ได้)
1. **ปิดเฉพาะโปรโตคอล NFSv4.1 และ NFSv4.2 ชั่วคราว:** แก้ไขไฟล์ `/etc/nfs.conf` ภายใต้บล็อก `[nfsd]` แล้วรีสตาร์ทบริการ *(หมายเหตุ: ฟีเจอร์ pNFS และความสามารถเฉพาะของ v4.2 จะหยุดทำงานชั่วคราว)*:
   ```ini
   [nfsd]
   vers4.1=n
   vers4.2=n
   ```
   ```bash
   sudo systemctl restart nfs-server
   ```
2. **จำกัดการเข้าถึง TCP Port 2049 ทั้งฝั่ง IPv4 และ IPv6 (ห้ามลืม IPv6!):**
   ```bash
   # บล็อกทุกต้นทางยกเว้นวงเครือข่ายที่ได้รับอนุญาต (ทั้ง iptables และ ip6tables)
   sudo iptables -A INPUT -p tcp -s 10.10.20.0/24 --dport 2049 -j ACCEPT
   sudo iptables -A INPUT -p tcp --dport 2049 -j DROP

   sudo ip6tables -A INPUT -p tcp --dport 2049 -j DROP
   ```

---

## 4. จุดเฝ้าระวังและตรวจจับระดับ Host (Host-Based Detection)

OpenSec ระบุว่าการโจมตีวิ่งปะปนในทราฟฟิก NFS ปกติ ทำให้ IDS/IPS ระดับเครือข่ายตรวจจับได้ยาก ทีม SecOps จึงควรเฝ้าระวังที่ระดับ **Kernel / Host Logs** บนเครื่อง File Server แทน:

1. **ค้นหาคำเตือน `nfsd4_check_resp_size` ใน Kernel Logs:** ข้อความนี้จะปรากฏ **ทุกครั้งที่มีความพยายามโจมตี** ไม่ว่าจะสำเร็จหรือไม่ก็ตาม:
   ```bash
   sudo journalctl -k | grep -iE "nfsd4_check_resp_size|nfsd4_|call_usermodehelper"
   ```
2. **เฝ้าระวัง Kernel Oops / Crash:** ตรวจจับ Stack Trace ที่อ้างถึงฟังก์ชัน `nfsd4_*`, `svc_*` หรือ `call_usermodehelper*`
3. **เฝ้าระวัง EDR / Auditd บนเครื่อง NFS Server:** ตั้ง Alert ทันทีหากพบ Shell (`sh`, `bash`) ถูกแตกโปรเซสออกมาจาก **Kernel Worker Processes (`kworker`)** หรือพบปริมาณ NFSv4.1 Session สั้นๆ พุ่งสูงผิดปกติจาก IP ต้นทางเดียว

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/02 - Critical CVEs & Zero-Day/GHSA-7h7w-m82c-x2xg - ช่องโหว่ RubyGems YAML Regexp RCE & Detection Pack.md | Tags: deserialization, ghsa-7h7w-m82c-x2xg, kql, rce, rubygems, sigma, supply-chain, yara | โยงถึง: github actions security gate - สกัดกั้น !ruby-regexp & บังคับ patched ruby runtime, microsoft sentinel soar & mde zero-touch forensics สำหรับ ci-cd runner]

# 🔴 รับมือช่องโหว่ RubyGems `GHSA-7h7w-m82c-x2xg` (CVSS 9.0 Critical) — YAML Deserialization สู่ RCE ระดับ Ecosystem

> 🔗 **ชุดคู่มือปฏิบัติการต่อเนื่อง:**
> - **การป้องกันบน Pipeline:** GitHub Actions Security Gate - สกัดกั้น !ruby-regexp & บังคับ Patched Ruby Runtime
> - **การกักกันและเก็บหลักฐานอัตโนมัติ (SOAR & DFIR):** Microsoft Sentinel SOAR & MDE Zero-Touch Forensics สำหรับ CI-CD Runner

---

## 1. สรุปภาพรวมช่องโหว่และผลกระทบ (Executive Summary)

**`GHSA-7h7w-m82c-x2xg`** (CVSS v4.0 **9.0 Critical**, `CWE-502`, ไม่มีหมายเลข CVE แยก) คือช่องโหว่การตรวจสอบ YAML Metadata บน **RubyGems.org** ที่เปิดทางให้ผู้ถือ Push-capable API Key ใดๆ (ซึ่งสมัครบัญชีใหม่ได้ง่าย) สามารถสั่ง Compile Regular Expression บน **Upload Worker** ได้ **ก่อนการตรวจสอบสิทธิ์ความเป็นเจ้าของ Gem (Ownership Check Bypass)**

- **สถานะแพตช์ฝั่ง Registry:** Hosted RubyGems.org แพตช์แล้วตั้งแต่ 4 พฤศจิกายน 2026
- **ช่องว่างสำคัญที่องค์กรต้องรีบปิดเอง:**
  1. **อัปเกรด Ruby Runtime ทันที** เป็นเวอร์ชัน **`>= 4.0.10`**, **`>= 3.4.13`**, หรือ **`>= 3.3.14`** เพื่อปิดช่องโหว่ต้นทาง **Regexp Memory Corruption RCE** (Ruby 3.2 และต่ำกว่าเข้าสู่สถานะ EOL แล้ว)
  2. **แพตช์ Self-hosted RubyGems Registry** หากองค์กรรันเซิร์ฟเวอร์ภายในเอง

---

## 2. เจาะลึกกลไกการโจมตีและแพตช์ (Root Cause Analysis)

| องค์ประกอบ | รายละเอียดทางเทคนิค |
| :--- | :--- |
| **Endpoint เป้าหมาย** | `POST /api/v1/gems` (กระบวนการ Gem Push) |
| **จุดบกพร่อง (Parser Differential)** | `GemValidator::NodeInfo::IGNORED_TAGS` ระบุให้ละเว้นแท็ก `!ruby/regexp` ทำให้ `read_tag` คืนค่า `nil` ฟิลด์ String อย่าง `summary: !ruby/regexp /.../` จึงผ่าน Schema Check ในฐานะ Scalar ปกติ |
| **Deserialization & Bypass** | `GemValidator::Package` เรียก `gemspec_ast.to_ruby` ผ่าน `Psych` ทำให้ `!ruby/regexp` ถูกแปลงและ Compile เป็นออบเจกต์ `Regexp` **ก่อนที่ Pusher จะตรวจสิทธิ์ความเป็นเจ้าของ Gem** |
| **Exploit Chain สู่ RCE** | ยืนยันการทำ **RCE บน Ruby 4.0.9** โดยเชื่อมช่องโหว่นี้เข้ากับบั๊ก Memory Corruption ใน Regexp Compiler (ส่วนเวอร์ชันอื่นยังเสี่ยงต่อ Worker Crash หรือ Memory Exhaustion / DoS) |
| **สถานะ Telemetry** | ตรวจสอบ 29,100 Gems (5 ต.ค. – 4 พ.ย. 2026) ไม่พบหลักฐานการโจมตีโดยตรง แต่ด้วยระยะเวลาเก็บ Log ที่จำกัดและการไม่บันทึก Upload Payload ที่ล้มเหลวจึงไม่อาจตัดโอกาสการโจมตีก่อนหน้านั้นออกได้ทั้งหมด |
| **การแก้ไขของ RubyGems.org** | ลบ `!ruby/regexp` ออกจาก `IGNORED_TAGS` (คืนค่า `HTTP 422`), เปลี่ยนมาใช้ `safe_to_ruby` ร่วมกับ `Psych::ClassLoader::Restricted` และ `Psych::Visitors::NoAliasRuby`, และจำกัดความยาว Pattern ใน `OIDC::AccessPolicy` ที่ 255 ตัวอักษร |

> [!warning] ข้อควรระวังระดับ Production
> ช่องโหว่ใน Regexp Engine และ String Case-Conversion ของ Ruby (รวม 7 รายการ โดย 5 รายการมี PoC ยืนยันทำ RCE ได้) **ยังคงถูกโจมตีได้โดยตรงผ่านแอปพลิเคชัน Ruby ที่รับ Regex หรือ Input จากภายนอก** แม้จะไม่เกี่ยวข้องกับ RubyGems.org ก็ตาม

---

## 3. Detection Engineering & Threat Hunting Pack

### 3.1 YARA Rule — ตรวจจับ `!ruby/regexp` แฝงใน Gem Metadata
ใช้สแกนไฟล์ `metadata` (หลังจากแตก `metadata.gz` ภายในแพ็กเกจ `.gem`) ก่อนอนุญาตให้ Sync เข้า Private Mirror (Artifactory / Nexus):

```yara
rule Suspicious_RubyGem_YAML_Regexp_Tag_GHSA_7h7w_m82c_x2xg {
    meta:
        description = "Detects !ruby/regexp YAML tag embedded in RubyGems gemspec metadata (GHSA-7h7w-m82c-x2xg)"
        author = "Threat Hunting Team"
        date = "2026-12-02"
        reference = "https://github.com/rubygems/rubygems.org/security/advisories/GHSA-7h7w-m82c-x2xg"
        severity = "critical"

    strings:
        $gemspec_hdr = "!ruby/object:Gem::Specification" ascii
        $regexp_tag  = "!ruby/regexp" ascii nocase
        $susp_field1 = /summary:\s*!ruby\/regexp/i
        $susp_field2 = /description:\s*!ruby\/regexp/i
        $susp_field3 = /homepage:\s*!ruby\/regexp/i
        $susp_field4 = /authors:[\s\S]{0,40}!ruby\/regexp/i

    condition:
        $gemspec_hdr and ($regexp_tag and any of ($susp_field*))
}
```

### 3.2 Sigma Rule — ตรวจจับความพยายาม Exploitation บน Self-hosted RubyGems
```yaml
title: RubyGems.org YAML Regexp Tag Injection Attempt (GHSA-7h7w-m82c-x2xg)
id: 9b4e2f1a-7c83-4d91-a6e2-51f8c30d7h7w
status: experimental
description: Detects attempts to exploit GHSA-7h7w-m82c-x2xg via !ruby/regexp YAML tag injection against POST /api/v1/gems
date: 2026-12-02
logsource:
    category: webserver
detection:
    selection_endpoint:
        cs-method: 'POST'
        cs-uri-stem|contains: '/api/v1/gems'
    selection_indicator:
        - sc-status: 422
        - response_body|contains: 'expected no tag, but got "!ruby/regexp"'
        - request_body|contains: '!ruby/regexp'
    condition: selection_endpoint and selection_indicator
falsepositives:
    - Legitimate malformed gem uploads rejected with HTTP 422
level: high
tags:
    - attack.initial_access
    - attack.t1195.002
    - attack.execution
    - attack.t1203
```

### 3.3 KQL Hunting Query — ล่าหาพฤติกรรมผิดปกติบน CI/CD Build Runner (Microsoft Defender XDR / Sentinel)
```kusto
// ล่าหาคำสั่ง bundle/gem ที่แตก Child Process เป็น Shell หรือ Network Tool ผิดปกติระหว่าง CI/CD Build
DeviceProcessEvents
| where Timestamp > ago(30d)
| where InitiatingProcessFileName in~ ("ruby", "ruby.exe", "bundle", "gem")
| where FileName in~ ("sh", "bash", "curl", "wget", "nc", "ncat", "python", "python3", "powershell.exe", "cmd.exe")
| where ProcessCommandLine has_any ("http://", "https://", "/dev/tcp", "base64", "eval", "rubygems", "env", "GITHUB_TOKEN")
| project Timestamp, DeviceName, AccountName, InitiatingProcessFileName, InitiatingProcessCommandLine, FileName, ProcessCommandLine
| sort by Timestamp desc
```

---

## 4. แนวทางปฏิบัติและคำสั่งตรวจสอบทันที (Actionable Hardening)

1. **ตรวจสอบและอัปเกรด Ruby Runtime บนทุก Environment:**
   ```bash
   ruby -v
   # เป้าหมายที่ปลอดภัย: >= 4.0.10, >= 3.4.13, หรือ >= 3.3.14 (<= 3.2 เป็น EOL)
   ```
2. **ล็อก Supply Chain ใน CI/CD และ Production ด้วย Bundler:**
   ```bash
   bundle config set --local deployment 'true'
   bundle config set --local frozen 'true'
   bundle check
   bundle audit check --update
   ```
3. **สำหรับองค์กรที่เป็น Gem Publisher:** เปิด MFA ทันที, เพิกถอน (Revoke) Static API Keys ที่ไม่จำเป็น, และย้ายไปใช้ **Trusted Publishing (OIDC Token จาก GitHub Actions)**

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/03 - Phishing & Social Eng/Social-Engineer Toolkit (SET) - Phishing Simulation.md | Tags: aitm, kali-linux, phishing, security-awareness, setoolkit, social-engineering | โยงถึง: master kill chain map - 13 เสาหลักของ kali linux (65 เครื่องมือ)]

# 🎭 เครื่องมือที่ 13: Social-Engineer Toolkit (SET)

> เชื่อมโยงกลับสู่แผนที่หลัก: Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)

เฟรมเวิร์กโอเพนซอร์สสำหรับการจำลองการโจมตีด้าน **วิศวกรรมสังคม (Social Engineering & Phishing Simulation)** ซึ่งเป็นด่านแรกที่ผู้โจมตีมักใช้เจาะผ่าน "กำแพงมนุษย์" เข้ามาในองค์กร

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — Social-Engineer Toolkit (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**Social-Engineer Toolkit (SET)** ใช้ตอบคำถามสำคัญในการประเมินความตระหนักรู้ด้านความปลอดภัยของบุคลากรและประสิทธิภาพของระบบกรองอีเมล/เว็บว่า:
> *"หากผู้โจมตีสร้างหน้าล็อกอินปลอม (Credential Harvester) หรือส่งอีเมลแนบเพย์โหลดหลอกล่อ พนักงานในองค์กรและระบบป้องกันอีเมล (Email Gateway) จะสามารถตรวจจับและรับมือได้มากน้อยแค่ไหน?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
SET ทำงานเป็นตัวประสานงานอัตโนมัติ (Orchestrator) เชื่อมโยงเว็บเซิร์ฟเวอร์ ระบบส่งอีเมล และ Metasploit เข้าด้วยกันผ่านเมนูโต้ตอบ:
- **Website Cloning & Credential Harvesting:** ดึงโค้ดหน้าเว็บต้นฉบับ (HTML/CSS/JS) ของหน้าล็อกอินเป้าหมายมาจำลองไว้บนเว็บเซิร์ฟเวอร์ทดสอบ พร้อมแก้ไขแท็ก `<form action="...">` ให้บันทึกข้อมูลที่กรอกทดสอบก่อน Redirect กลับไปยังหน้าเว็บจริง
- **Spear-Phishing & Payload Delivery:** จำลองอีเมลปลอมแปลงส่วนหัว (Header Spoofing) หรือไฟล์เอกสารทดสอบเพื่อประเมินการตรวจจับของ Email Gateway และ Endpoint Security
- **Infectious Media & QR Code Generation:** จำลองเวกเตอร์อุปกรณ์พกพา (USB HID Simulation) หรือสร้าง QR Code จำลองสถานการณ์ **Quishing (QR Phishing)**

### 3. ขั้นตอนการใช้งานและเมนูหลัก (`setoolkit`)
1. **เปิดใช้งานเฟรมเวิร์กด้วยสิทธิ์ `root`:**
   ```bash
   sudo setoolkit
   ```
2. **เส้นทางจำลองหน้าเว็บทดสอบดักจับรหัสผ่าน (Credential Harvester Simulation):**
   - เลือก `1` — *Social-Engineering Attacks*
   - เลือก `2` — *Website Attack Vectors*
   - เลือก `3` — *Credential Harvester Attack Method*
   - เลือก `2` — *Site Cloner*
   - กรอก IP ของเซิร์ฟเวอร์ทดสอบ และกรอก URL ของหน้าล็อกอินที่ต้องการจำลอง (เช่น `https://portal.example.com/login`)
3. **ผลลัพธ์การทำงาน:** SET จะเปิดพอร์ต 80/443 จำลองหน้าเว็บดังกล่าวและบันทึกสถิติการทดสอบลงใน `/var/www/html/harvester_*.txt`

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **ขอบเขตทางกฎหมายและจริยธรรม (สำคัญสูงสุด):** การจำลอง Phishing ในองค์กร **ต้องได้รับอนุมัติเป็นลายลักษณ์อักษรอย่างชัดเจน (Rules of Engagement)** ห้ามส่งอีเมลออกไปยังบุคคลภายนอกองค์กรเด็ดขาด และต้องเข้ารหัสหรือลบข้อมูลการทดสอบทันทีหลังสรุปสถิติความตระหนักรู้เสร็จสิ้น
- **ใช้หน้าเว็บจำลองแบบ HTTP ธรรมดาในการซ้อมจริง:** เบราว์เซอร์สมัยใหม่จะแจ้งเตือนตัวแดง (`Not Secure`) ทันทีและระบบกรองอีเมลจะบล็อกลิงก์ที่เป็น IP เปล่า ในการซ้อมระดับองค์กรจึงต้องตั้งโดเมนทดสอบพร้อมใบรับรอง SSL/TLS (เช่น Let's Encrypt)
- **เว็บสมัยใหม่ที่ใช้ JavaScript Framework (SPA) มักโคลนไม่สมบูรณ์:** ฟีเจอร์ Site Cloner ทำงานได้ดีกับ HTML/Form แบบดั้งเดิม แต่หน้าล็อกอินยุคใหม่ที่ใช้ React/Angular หรือมี CORS/Anti-scraping มักต้องปรับแต่งเทมเพลต HTML ด้วยมือ

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** ระบบ **Secure Email Gateway (SEG)** จะตรวจพบความไม่สอดคล้องของ **SPF, DKIM และ DMARC**, โดเมนผู้ส่งที่เพิ่งจดทะเบียนใหม่ (**Newly Registered Domains - NRD**) และลิงก์ปลายทางที่ไม่ตรงกับโดเมนหลักขององค์กร
- **แนวทางรับมือ:** บังคับใช้มาตรฐาน **DMARC (นโยบาย `p=reject`)** ควบคู่กับ SPF และ DKIM, เปลี่ยนไปใช้การยืนยันตัวตนแบบ **Phishing-Resistant MFA (FIDO2 / Passkeys)** ซึ่งผูกติดกับชื่อโดเมนจริงทางคริปโตกราฟี (ทำให้ล็อกอินบนเว็บปลอมไม่ได้แม้จะรู้รหัสผ่าน), และจัดฝึกอบรม Security Awareness ให้พนักงานรายงานอีเมลต้องสงสัยอย่างสม่ำเสมอ

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **GoPhish — ตัวทดแทนมาตรฐานระดับองค์กรสำหรับการจัดการแคมเปญซ้อม Phishing และเก็บสถิติ**
   - มาพร้อมหน้า Dashboard แบบเว็บที่จัดการส่งอีเมลซ้อมความตระหนักรู้ ตั้งเวลาส่ง และเก็บสถิติอย่างเป็นระบบว่ามีผู้เปิดอ่าน (Opened), คลิก (Clicked) หรือกรอกข้อมูล (Submitted) กี่เปอร์เซ็นต์เพื่อทำรายงานผู้บริหาร
2. **Evilginx2 / Evilginx3 — ตัวต่อยอดขั้นสูงสำหรับจำลองการข้ามผ่านระบบ MFA แบบดั้งเดิม (AitM)**
   - เว็บโคลนทั่วไปเก็บได้แค่รหัสผ่านซึ่งติดด่าน OTP แต่ **Evilginx** ทำตัวเป็น Reverse Proxy (Adversary-in-the-Middle) ดักจับทั้งรหัสผ่านและ **Session Cookie** ที่ผ่าน MFA แล้ว ใช้สาธิตให้องค์กรเห็นความจำเป็นของการเปลี่ยนมาใช้ **Passkeys / FIDO2**
3. **Swaks (Swiss Army Knife for SMTP) — ตัวทดแทนสาย CLI สำหรับทดสอบการกรองอีเมลและ Spoofing**
   - เมื่อต้องการทดสอบเฉพาะจุดว่า Mail Server ขององค์กรตั้งค่า SPF/DKIM/DMARC ถูกต้องหรือไม่ ใช้ `swaks` ยิงคำสั่ง SMTP ตรงจาก Terminal เพื่อดูผลตอบกลับได้ทันที
4. **theHarvester — ตัวเปิดทางต้นน้ำสำหรับสำรวจรายชื่ออีเมลที่เปิดเผยต่อสาธารณะก่อนเริ่มประเมิน**
   - ใช้ `theHarvester -d corp.com -b all` ตรวจสอบว่ามีอีเมลพนักงานและรูปแบบการตั้งชื่ออีเมลขององค์กรรั่วไหลหรือเปิดเผยอยู่บน Search Engines สาธารณะมากน้อยเพียงใด

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/03 - Phishing & Social Eng/Targeted Vishing แอบอ้างคู่ค้าขอคืนสิทธิ์เข้าระบบ - สัญญาณเตือนสำเนียง, OSINT + AI Pretext & Vendor Verification SOP.md | Tags: access-reprovisioning, helpdesk, social-engineering, vendor-impersonation, verification-sop, vishing, voice-cloning | โยงถึง: รับมือภัย aitm & vishing บน m365 (vortex & cinder) - fido2, token protection, kql & ir playbook, ภูมิทัศน์ offensive ai agent (offsec harness index) - 156 โครงการ, artex, cairn & แนวเฝ้าระวังเชิงพฤติกรรมช่วงวันหยุดยาว]

# Targeted Vishing แอบอ้างคู่ค้าขอคืนสิทธิ์เข้าระบบ - สัญญาณเตือนสำเนียง, OSINT + AI Pretext & Vendor Verification SOP

> เคสสมมติเชิงวิเคราะห์: ผู้โทรเข้าอ้างว่าเคยทำโปรเจกต์ให้บริษัทและขอ access ระบบอีกครั้ง พร้อมบอกรายละเอียดโครงการได้ถูกต้อง (ชื่อระบบ ช่วงเวลา รายชื่อผู้เกี่ยวข้อง) แต่การออกเสียงชื่อโปรเจกต์/โปรดักส์ยังไม่ชัด

## 1. ประเภทภัยคุกคาม: Targeted Vishing + Vendor Impersonation
- เป็น **Voice Phishing แบบเจาะจงเป้าหมาย** ผสม **การแอบอ้างคู่ค้า** เพื่อขอคืนสิทธิ์เข้าถึงระบบ (Access Re-provisioning)
- ข้ามด่านป้องกันเชิงเทคนิค (Firewall, EDR) โดยโจมตี "คนและกระบวนการ" โดยตรง

## 2. ผู้โจมตีรู้รายละเอียดโครงการได้อย่างไร
การบอกรายละเอียดได้ถูกต้องไม่ได้พิสูจน์ว่าเป็นผู้ร่วมงานจริง ข้อมูลอาจมาจาก:
1. **ข้อมูลรั่วจากฝั่งคู่ค้า (Third-Party / Supply Chain):** อีเมล บันทึกประชุม เอกสารส่งมอบ หรือบัญชีของ Vendor ที่ถูกเจาะด้วย InfoStealer หรือ BEC
2. **OSINT + AI สรุปสคริปต์:** รวบรวมจากโปรไฟล์ LinkedIn, เอกสารประกวดราคาสาธารณะ (TOR/e-GP) หรือข่าวเปิดตัวระบบ แล้วให้ LLM เรียบเรียงเป็นบทสนทนา (Pretext) ที่น่าเชื่อถือในเวลาไม่กี่นาที
3. **เอกสารภายใน/บัญชีเก่าที่รั่ว:** เช่น รายชื่อโครงการและผู้รับผิดชอบจากระบบ Ticketing หรือแชร์ไฟล์ที่หลุดก่อนหน้า

## 3. ทำไม "การออกเสียงชื่อระบบไม่ชัด" จึงเป็นสัญญาณพิรุธ
- **ผู้โทรเป็น "คนอ่านสคริปต์":** ทำงานแบบแบ่งหน้าที่ (เช่น Call Center / ผู้รับจ้างโทรหลอก) จึงจำชื่อคน-ปีที่ทำได้แม่นแต่ไม่คุ้นศัพท์เฉพาะและชื่อเรียกย่อที่ใช้จริงในองค์กร
- **อาจใช้ AI TTS / Real-time Voice Conversion:** โมเดลเสียงมักสะดุดหรือเพี้ยนสำเนียงกับชื่อเฉพาะ (Proper Nouns), ชื่อย่อภาษาอังกฤษปนไทย และชื่อโปรดักส์ภายในที่ไม่อยู่ในชุดฝึกมาตรฐาน
- ข้อสังเกตนี้เป็น **สัญญาณประกอบ** เท่านั้น ห้ามใช้ตัดสินแทนขั้นตอนยืนยันตัวตนอย่างเป็นทางการ

## 4. Red Flags สำหรับคู่มือรับมือ
- ข้อมูลตามเอกสารเป๊ะ แต่บริบทหน้างานไม่เนียน (ชื่อเรียกระบบไม่ตรงกับที่ทีมใช้จริง)
- เลี่ยงขั้นตอนมาตรฐานมาใช้การโทร แทนการส่งคำขอผ่านระบบ Ticket หรืออีเมลโดเมนทางการของคู่ค้า
- ฉวยจังหวะช่องว่างการตรวจสอบ: ช่วงเร่งด่วน ช่วงเปลี่ยนผ่านพนักงาน หรือวันหยุดยาวที่เจ้าของโครงการตัวจริงติดต่อยืนยันได้ยาก

## 5. Vendor Verification SOP (ขั้นตอนยืนยันตัวตนบังคับ)
1. **ห้ามเปิด/คืนสิทธิ์จากสายโทรเข้าเด็ดขาด:** คำขอเพิ่มสิทธิ์ คืนสิทธิ์บัญชีเก่า หรือรีเซ็ต MFA ต้องเข้าระบบ Ticket / Change Request และได้รับอนุมัติจาก **Project Owner / System Owner ภายในองค์กร** เท่านั้น
2. **ยืนยันแบบ Out-of-Band Callback:** วางสายแล้วติดต่อกลับเบอร์กลางหรือ Project Manager ของคู่ค้าผ่านช่องทางในทะเบียนคู่ค้าเดิม (ห้ามโทรกลับเบอร์ที่ผู้โทรให้มาเอง)
3. **ถามคำถามนอกเอกสาร (Context Verification):** ซักบริบทที่ไม่อยู่ในสรุปโครงการ หรือขอยืนยันด้วยวิดีโอควบคู่กับคำขอจากอีเมลทางการของคู่ค้า
4. **บริหารบัญชีคู่ค้าตามวงจรชีวิต (Vendor Lifecycle):** ปิดบัญชีทันทีเมื่อสิ้นสัญญา, ใช้สิทธิ์ชั่วคราวตามเวลาจริง (Just-in-Time Access), ตั้ง SIEM Alert ระดับสูงเมื่อมีการปลุก Dormant Account หรือขอรีเซ็ต MFA ของกลุ่มบัญชี Vendor

## 6. ความเชื่อมโยงกับเอกสารอื่น (Dot-to-Dot)
- การป้องกันบัญชีและ MFA เมื่อโดน Vishing/AiTM บน Microsoft 365 → รับมือภัย AiTM & Vishing บน M365 (Vortex & Cinder) - FIDO2, Token Protection, KQL & IR Playbook
- ที่มาของการโจมตีแบบอัตโนมัติด้วย Offensive AI ที่ทำให้ Pretext สร้างได้เร็วขึ้น → ภูมิทัศน์ Offensive AI Agent (Offsec Harness Index) - 156 โครงการ, ARTEX, CAIRN & แนวเฝ้าระวังเชิงพฤติกรรมช่วงวันหยุดยาว

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/03 - Phishing & Social Eng/รับมือภัย AiTM & Vishing บน M365 (Vortex & Cinder) - FIDO2, Token Protection, KQL & IR Playbook.md | Tags: aitm, cinder, entra-id, fido2, incident-response, kql, microsoft-365, passkeys, vishing, vortex | โยงถึง: sentinel soar playbook - สั่ง block sign-in & revoke m365 sessions อัตโนมัติสกัด aitm (arm template)]

# 🎭 รับมือภัย AiTM & Vishing บน Microsoft 365 (กลุ่ม Vortex & Cinder): FIDO2, Token Protection, KQL & IR Playbook

> 🔗 **เชื่อมโยงระบบตัดสิทธิ์อัตโนมัติ (Zero-Touch SOAR):** Sentinel SOAR Playbook - สั่ง Block Sign-in & Revoke M365 Sessions อัตโนมัติสกัด AiTM (ARM Template)

---

## 1. วิเคราะห์ Attack Chain ของกลุ่ม Vortex & Cinder (Palo Alto Unit 42)

กลุ่มผู้โจมตี **Vortex** (เชี่ยวชาญ AiTM Proxy) และ **Cinder** มุ่งเป้าองค์กรกลุ่ม Healthcare, Pharma และการแพทย์ เพื่อขโมยข้อมูลผู้ป่วย (**PHI**) และงานวิจัยยา โดยไม่ "เจาะ" ช่องโหว่ซอฟต์แวร์ แต่สวมรอยผ่าน 4 ขั้นตอน:
1. **Vishing (`Voice Phishing`):** โทรศัพท์แอบอ้างเป็น IT Support ข้ามด่าน Email Security Gateway ทั้งหมด สร้างความเร่งด่วนหลอกให้เหยื่อเปิด URL ที่ส่งให้
2. **AiTM Proxy (`Adversary-in-the-Middle`):** เว็บล็อกอิน M365 ปลอมทำตัวเป็นทางผ่านรับ-ส่ง Traffic จริงกับ Microsoft เมื่อเหยื่อกดยืนยัน MFA สำเร็จ ตัว Proxy จะดักขโมย **Session Token** ทันที
3. **Persistence (`Rogue MFA Registration`):** ภายในไม่กี่นาทีหลังได้ Session Token ผู้โจมตีรีบลงทะเบียนอุปกรณ์ MFA ใหม่ของตัวเอง (เช่น **`Pixel 10a`**) ทำให้ต่อให้องค์กรสั่ง Reset Password อย่างเดียว ผู้โจมตีก็ยังล็อกอินกลับเข้ามาได้เรื่อยๆ
4. **Automated Exfiltration (`Python Graph API`):** รันสคริปต์ Python กวาดดาวน์โหลดไฟล์สำคัญจาก **SharePoint** และ **OneDrive** ด้วยความเร็วสูง

---

## 2. แนวทางป้องกันเชิงรุกบน Microsoft Entra ID (Hardening)

1. **เปลี่ยนผ่านสู่ Phishing-Resistant MFA ทันที:** เลิกพึ่งพา SMS OTP / TOTP แล้วบังคับใช้ **FIDO2 / Passkeys** หรือ **Windows Hello for Business** ซึ่งผูกกุญแจการยืนยันตัวตนเข้ากับ **Origin Domain จริง** ทำให้โดเมนปลอมของ AiTM Proxy นำไปสวมรอยต่อไม่ได้
2. **เปิดใช้ Token Protection (Conditional Access):** ผูก Session Token เข้ากับอุปกรณ์ขององค์กร (**Device-bound Token**) ต่อให้ Token ถูกขโมยออกไปก็ไม่สามารถนำไป Replay บนเครื่องผู้โจมตีได้
3. **ล็อกเงื่อนไขการลงทะเบียน MFA ใหม่ (`Security Info Registration`):** ตั้ง Conditional Access บังคับให้การเพิ่มอุปกรณ์ MFA ใหม่ทำได้เฉพาะจาก **Trusted Network / Compliant Device** หรือต้องใช้ **Temporary Access Pass (TAP)** ที่ทีม IT ออกให้เท่านั้น

---

## 3. ชุดคำสั่ง KQL ตรวจจับ 3 ระยะบน Microsoft Sentinel & Defender XDR

### 3.1 ตรวจจับ AiTM Sign-in ตามด้วยการลงทะเบียน MFA ใหม่ภายใน 30 นาที (High-Confidence)
```kql
let Lookback = 1d;
let TimeWindow = 30m;
// 1. ค้นหาการล็อกอินที่สำเร็จแต่มีความเสี่ยง หรือมาจากอุปกรณ์ที่ไม่ Compliant
let SuspiciousSignIns = SigninLogs
| where TimeGenerated >= ago(Lookback)
| where ResultType == "0"
| where RiskLevelDuringSignIn in ("medium", "high")
    or RiskEventTypes_V2 has_any ("anonymizedIPAddress", "unfamiliarFeatures", "maliciousIPAddress", "tokenIssuerAnomaly")
    or tostring(DeviceDetail.isCompliant) != "true"
| project SignInTime = TimeGenerated, UserPrincipalName = tolower(UserPrincipalName), SignInIP = IPAddress, Location, RiskEventTypes_V2;
// 2. ค้นหาการลงทะเบียน MFA Device ใหม่
let MFARegistrations = AuditLogs
| where TimeGenerated >= ago(Lookback)
| where OperationName in ("User registered security info", "User registered all required security info")
| extend UserPrincipalName = tolower(tostring(InitiatedBy.user.userPrincipalName))
| extend RegIP = tostring(InitiatedBy.user.ipAddress)
| extend ModifiedDetails = tostring(TargetResources[0].modifiedProperties)
| project MFARegTime = TimeGenerated, UserPrincipalName, RegIP, OperationName, ResultDescription, ModifiedDetails;
// 3. จับคู่เหตุการณ์ที่เกิดขึ้นภายใน 30 นาที
SuspiciousSignIns
| join kind=inner MFARegistrations on UserPrincipalName
| where MFARegTime between (SignInTime .. (SignInTime + TimeWindow))
| project SignInTime, MFARegTime, UserPrincipalName, SignInIP, RegIP, Location, RiskEventTypes_V2, ResultDescription, ModifiedDetails
| sort by MFARegTime desc
```

### 3.2 ตรวจจับการดูดข้อมูลจาก SharePoint / OneDrive ผ่านไลบรารี Python
```kql
OfficeActivity
| where TimeGenerated >= ago(1d)
| where OfficeWorkload in ("SharePoint", "OneDrive")
| where Operation in ("FileDownloaded", "FileSyncDownloadedFull")
| where UserAgent has_any ("python", "requests", "aiohttp", "urllib", "httpx")
| summarize
    DownloadCount = count(),
    UniqueFiles = dcount(OfficeObjectId),
    SampleFiles = make_set(SourceFileName, 10)
    by bin(TimeGenerated, 15m), UserId, ClientIP, UserAgent
| sort by DownloadCount desc
```

### 3.3 ตรวจจับ Mass Download (กรณีผู้โจมตีปลอม User-Agent เป็นเบราว์เซอร์ปกติ)
```kql
let Threshold = 50; // ปรับค่าตามพฤติกรรมปกติขององค์กร
OfficeActivity
| where TimeGenerated >= ago(1d)
| where OfficeWorkload in ("SharePoint", "OneDrive")
| where Operation in ("FileDownloaded", "FileSyncDownloadedFull")
| summarize
    DownloadCount = count(),
    UniqueFiles = dcount(OfficeObjectId),
    TargetSites = make_set(Site_Url, 5),
    UserAgents = make_set(UserAgent, 5)
    by bin(TimeGenerated, 10m), UserId, ClientIP
| where DownloadCount >= Threshold
| sort by DownloadCount desc
```
> 💡 **การปรับใช้บน Defender XDR Advanced Hunting:** เปลี่ยน `SigninLogs` เป็น `AADSignInEventsBeta` (`ErrorCode == 0`) และเปลี่ยน `OfficeActivity` เป็น `CloudAppEvents` (`Application in ("Microsoft SharePoint Online", "Microsoft OneDrive for Business")` และ `ActionType == "FileDownloaded"`)

---

## 4. Incident Response Playbook (Containment-First 5 ขั้นตอน)

1. **Out-of-Band Verification:** โทรยืนยันกับเจ้าของบัญชีทางเบอร์โทรศัพท์ตรง (**ห้ามทักทาง Email หรือ Teams ของบัญชีที่สงสัยว่าถูกยึดเด็ดขาด**) ว่าได้รับสายอ้างเป็น IT Support หรือเพิ่มอุปกรณ์ MFA ใหม่หรือไม่
2. **Containment (บล็อกบัญชี + ทำลาย Refresh/Session Token พร้อมกัน):**
   ```powershell
   Connect-MgGraph -Scopes "User.ReadWrite.All", "Directory.AccessAsUser.All"
   $UserId = "victim@yourdomain.com"

   # 1. บล็อกการเข้าสู่ระบบชั่วคราว
   Update-MgUser -UserId $UserId -AccountEnabled:$false

   # 2. ทำลาย Refresh Token และ Active Sessions ทั้งหมดทันที
   Revoke-MgUserSignInSession -UserId $UserId
   ```
3. **Eradication (ถอน MFA แปลกปลอม + เช็ก OAuth Apps & Inbox Rules ก่อนปลดบล็อกเสมอ):**
   ```powershell
   # ตรวจรายการ MFA ทั้งหมดเพื่อลบอุปกรณ์แปลกปลอม (เช่น Pixel 10a)
   Get-MgUserAuthenticationMethod -UserId $UserId | Format-Table Id, AdditionalProperties

   # ตรวจ Inbox Rules ที่แอบตั้งส่งต่อหรือลบอีเมลแจ้งเตือน
   Get-InboxRule -Mailbox $UserId | Select-Object Name, ForwardTo, DeleteMessage, MoveToFolder
   ```
   พร้อมตรวจสอบหน้า `Entra ID > Users > Applications` เพื่อถอด OAuth App ที่ถูกแอบกด Consent
4. **Exfiltration Scoping (สรุปรายชื่อไฟล์ที่รั่วไหลส่งประเมิน PDPA / PHI):**
   ```kql
   let AttackerIP = "x.x.x.x";
   let VictimUPN = "victim@yourdomain.com";
   OfficeActivity
   | where TimeGenerated between (datetime(2026-11-30T00:00:00Z) .. now())
   | where UserId =~ VictimUPN and ClientIP == AttackerIP
   | where Operation in ("FileDownloaded", "FileSyncDownloadedFull", "FileAccessed", "MailItemsAccessed")
   | project TimeGenerated, OfficeWorkload, Operation, SourceFileName, Site_Url, UserAgent, ClientIP
   | sort by TimeGenerated asc
   ```
5. **Recovery:** รีเซ็ตรหัสผ่านใหม่ ออก **Temporary Access Pass (TAP)** แบบใช้ครั้งเดียวให้ผู้ใช้ลงทะเบียน **FIDO2 / Passkey** หรือ **Windows Hello for Business** แล้วจึงเปิด `AccountEnabled:$true` พร้อมเฝ้าระวังพิเศษ 72 ชั่วโมง

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/03 - Phishing & Social Eng/วิเคราะห์ภัย Event-Driven Phishing แอบอ้าง M365 ล่ม (EX1550543) & ชุดคำสั่ง KQL ล่า SigninLogs.md | Tags: bec, entra-id, event-driven-phishing, kql, microsoft-365, social-engineering | โยงถึง: คู่มือตั้งค่า conditional access & บัญชีฉุกเฉิน break-glass account พร้อม azure monitor alert]

# 🎣 วิเคราะห์ภัย Event-Driven Phishing แอบอ้างเหตุ Microsoft 365 ขัดข้อง (`EX1550543`) & ชุดคำสั่ง KQL ล่า `SigninLogs`

> 🔗 **เชื่อมโยงคู่มือตั้งด่านป้องกันระดับสถาปัตยกรรม:** คู่มือตั้งค่า Conditional Access & บัญชีฉุกเฉิน Break-Glass Account พร้อม Azure Monitor Alert

---

## 1. กลไกจิตวิทยาและเทคนิคของ Event-Driven Phishing

**Microsoft Threat Intelligence** ตรวจพบแคมเปญ Phishing ที่ฉวยโอกาสภายใน **24 ชั่วโมง** หลังเกิดเหตุ Exchange Online ขัดข้องจริง โดยส่งอีเมลเลียนแบบ **Service Health Notification** อ้างอิงรหัสเหตุการณ์จริง **`EX1550543`** พร้อมขู่ว่า *"ข้อความที่ถูกพักไว้จะถูกลบภายใน 24 ชั่วโมงหากไม่คลิกลิงก์กู้คืน"*:

1. **ความน่าเชื่อถือสูงผิดปกติ (Real Incident Verification):** หากเหยื่อนำรหัส `EX1550543` ไปค้นหาบนอินเทอร์เน็ต จะพบว่าเป็นรหัสเหตุการณ์ขัดข้องจริง ทำให้การ์ดป้องกันตัวลดลงทันที
2. **Scarcity & Urgency Exploitation:** บีบเวลา 24 ชั่วโมงร่วมกับความกังวลว่าอีเมลงานสำคัญจะหาย ผลักดันให้ผู้ใช้รีบกรอกรหัสผ่านบนหน้า Login ปลอมโดยไม่ทันสังเกตโดเมน
3. **จุดสังเกต Red Flag สำคัญที่สุด:** **Microsoft ไม่เคยส่ง Service Health Alert ทางอีเมลพร้อมลิงก์ตรงให้กดกู้คืนข้อความของผู้ใช้รายบุคคล** การตรวจสถานะระบบต้องเข้า `portal.office.com` หรือ `admin.microsoft.com` โดยตรงเท่านั้น
4. **ผลกระทบต่อองค์กร:** เมื่อยึด **Microsoft Identity** ได้ ผู้โจมตีจะเข้าถึงทั้ง Outlook, OneDrive, Teams, SharePoint และแอบสร้าง Inbox Rules เพื่อต่อยอดทำ **Business Email Compromise (BEC)** หลอกโอนเงินจากฝ่ายการเงินหรือคู่ค้า

---

## 2. ชุดคำสั่ง KQL วิเคราะห์ `SigninLogs` ย้อนหลังบน Microsoft Entra ID / Sentinel

นำไปรันในเมนู `Log Analytics workspaces > Logs` เพื่อตามรอยผู้บุกรุกใน 3 สถานการณ์หลัก:

### 2.1 ล่าต้นตอ Brute-force หรือ Password Spraying
```kql
SigninLogs
| where TimeGenerated >= ago(7d)
| where ResultType != "0" // คัดกรองเฉพาะการล็อกอินที่ล้มเหลว
| summarize FailedAttempts = count() by IPAddress, UserPrincipalName, Location, AppDisplayName
| where FailedAttempts >= 10
| sort by FailedAttempts desc
```

### 2.2 ล่าการล็อกอินสำเร็จแต่มีความเสี่ยงสูง (Risky Successful Sign-ins — สำคัญที่สุด!)
หมายถึงแฮกเกอร์ได้รหัสผ่านไปแล้วและล็อกอินสำเร็จ (`ResultType == "0"`) แต่มาจากประเทศ/IP แปลกปลอม:
```kql
SigninLogs
| where TimeGenerated >= ago(30d)
| where ResultType == "0"
| where RiskLevelDuringSignIn in ("high", "medium")
| project TimeGenerated, UserPrincipalName, IPAddress, Location, AppDisplayName, RiskDetail, RiskEventTypes
| sort by TimeGenerated desc
```

### 2.3 ล่าการหลอกขอสิทธิ์แอปแปลกปลอม (Rare / Malicious OAuth App Consent)
จับกรณี Phishing ที่ไม่ได้ขโมยรหัสผ่าน แต่หลอกให้เหยื่อกดยอมรับสิทธิ์ (Consent) แอปอันตรายที่ไม่ค่อยมีใครใช้ในองค์กร:
```kql
SigninLogs
| where TimeGenerated >= ago(14d)
| where ResultType == "0"
| summarize SignInCount = count() by AppDisplayName, AppId
| where SignInCount < 5
| sort by SignInCount asc
```
> 💡 **Pro Tip ตอนตรวจผล:** หากพบการล็อกอินสำเร็จจากประเทศที่องค์กรไม่มีพนักงานประจำอยู่ ให้ถือเป็น **Red Flag ทันที** และนำ `UserPrincipalName` ไปเช็กต่อว่าอุปกรณ์ที่ใช้ (`Device ID`) มีสถานะเป็นเครื่ององค์กร (**Compliant**) หรือไม่

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/04 - Data Breach Cases/กรณีศึกษาข้อมูลผู้โดยสารการบินไทยรั่วไหลผ่านระบบ Amadeus GDS & มาตรการยกระดับไซเบอร์ภาคการเงินไทย (ธปท.).md | Tags: amadeus, bank-of-thailand, dwell-time, gds, spear-phishing, tb-cert, thai-airways, third-party-risk | โยงถึง: คู่มือจัดการความเสี่ยงคู่ค้า (third-party vrm) & แม่แบบร่าง tor ด้าน api security, sla, right to audit และบทปรับ, คู่มือออกแบบ api, jwt & oauth 2]

# ✈️ กรณีศึกษาข้อมูลผู้โดยสารการบินไทยรั่วไหลผ่านระบบ `Amadeus GDS` & มาตรการยกระดับไซเบอร์ภาคการเงินไทย (`ธปท.`)

สองเหตุการณ์สำคัญในประเทศไทยที่เกิดขึ้นในช่วงเวลาเดียวกัน สะท้อนภาพชัดเจนว่า **ความเสี่ยงจากผู้ให้บริการภายนอก (`Third-Party / Supply Chain Risk`)** และการตรวจจับพฤติกรรมแฝงตัวระยะยาว (`Dwell Time`) คือสมรภูมิหลักของโครงสร้างพื้นฐานสำคัญระดับประเทศ

---

## 1. ผ่าเคสข้อมูลผู้โดยสารการบินไทยรั่วไหลผ่านระบบสำรองที่นั่ง `Amadeus`

- **ขอบเขตเหตุการณ์:** เกิดการเข้าถึงโดยมิชอบในระบบของผู้ให้บริการภายนอกระดับโลก **Amadeus (`Global Distribution System — GDS`)** ไม่ใช่ระบบภายในของการบินไทยโดยตรง กระทบข้อมูลการจองประมาณ **60,529 รายการ** (ชื่อผู้โดยสาร รหัสจองตั๋ว วันเดินทาง เส้นทางบิน ชั้นโดยสาร) และมี **~376 รายการ** ที่อาจกระทบข้อมูลเชิงลึก (อีเมล เบอร์โทรศัพท์ เลขพาสปอร์ต สัญชาติ สมาชิกสะสมไมล์)
- **ทำไมข้อมูลบัตรเครดิตจึงยังปลอดภัย:** เป็นผลลัพธ์โดยตรงของการทำ **Data Segregation** และ **Tokenization ตามมาตรฐาน `PCI-DSS`** แยกข้อมูลการชำระเงินออกจากฐานข้อมูล `PII` ทั่วไปอย่างเด็ดขาด
- **จุดวิกฤตที่ต้องถอดบทเรียน:**
  1. **`Dwell Time` ยาวนานกว่า 3 ปี (10 ส.ค. 2566 – 23 ก.ย. 2569):** ผู้โจมตีซุ่มดึงข้อมูลเงียบๆ ได้นานกว่า 3 ปี สะท้อนถึงความยากในการตรวจจับเมื่อแฮกเกอร์ใช้สิทธิ์บัญชีจริงที่ขโมยมาแทนการลงมัลแวร์
  2. **ความเสี่ยงต่อเนื่องด้าน `Targeted Spear Phishing`:** รหัสจองตั๋ว + ชื่อ-นามสกุล + เที่ยวบินจริง คือวัตถุดิบชั้นเยี่ยมที่มิจฉาชีพใช้ส่ง SMS/Email ปลอมเป็นสายการบินหลอกให้ผู้โดยสารกดลิงก์ยืนยันบัตรเครดิต

### 5 รูปแบบการโจมตียอดฮิตต่อระบบจองตั๋วสากล (`GDS`: Amadeus / Sabre / Galileo)
1. **Compromised Admin/System Credentials:** ขโมยรหัสผ่านบัญชีผู้ดูแลหรือตัวแทนจำหน่าย (`OTA`) แล้วล็อกอินเข้าดึงข้อมูลเสมือนการใช้งานปกติ
2. **Third-Party & API Pivoting:** เจาะผ่าน API ของพาร์ทเนอร์รายย่อยที่ตั้งค่าสิทธิ์หลวม หรือมีช่องโหว่ `BOLA/IDOR`
3. **Business Logic Abuse:** ใช้บอททำ **`Seat Spinning` (`Denial-of-Inventory`)** กดจองกั๊กที่นั่งโดยไม่ชำระเงิน หรือทำ **`SMS Pumping`** ปั่นยอดค่าส่ง OTP
4. **Residential IP Botnets & CAPTCHA Farms:** กระจายบอทผ่าน IP บ้านจริงเพื่อสุ่มรหัสจองตั๋ว (`Booking Reference`) และดูดข้อมูล (`Scraping`)
5. **Booking Display Environment Vulnerabilities:** เจาะผ่านช่องโหว่ในหน้าเว็บแสดงผลการจองฝั่งหน้าบ้าน

---

## 2. มาตรการยกระดับเฝ้าระวังภัยไซเบอร์ "รายวัน" ของภาคการเงินไทย (`ธปท.` & `TB-CERT`)

จากความพยายามเจาะและสแกนระบบโครงสร้างพื้นฐานไทยที่พุ่งสูงขึ้น ธนาคารแห่งประเทศไทย (`ธปท.`), กระทรวงการคลัง และสมาคมธนาคารไทย จึงยกระดับมาตรการเข้มข้น:

1. **รายงานภัยไซเบอร์รายวัน & แชร์ Threat Intelligence ผ่าน `TB-CERT`:** บังคับอัปเดตซอฟต์แวร์ระบบที่เปิดออกสู่อินเทอร์เน็ตเป็นเวอร์ชันล่าสุดทันที ซักซ้อมแผน `BCP` (เนื่องจากบริการการเงินหยุดชะงักเพียง 5 นาทีก็ส่งผลกระทบรุนแรง)
2. **สู้ AI ด้วย AI & บีบค่า `MTTD` / `MTTR` ให้ต่ำที่สุด:** องค์กรที่น่ากังวลที่สุดคือองค์กรที่ **"ถูกแฮกแล้วแต่ไม่รู้ตัว"** จึงต้องนำ AI Behavioral/Anomaly Detection เข้ามาช่วยศูนย์ SOC 24 ชั่วโมงเพื่อกดระยะเวลาตรวจพบ (`MTTD`) และระยะเวลากู้คืน (`MTTR`) ให้สั้นที่สุด
3. **เข้มงวด `Third-Party Inventory` & เตือนภัยประชาชน:** ทำบัญชีสำรวจ Vendor ทุกจุดที่เชื่อมต่อระบบหลัก และเตือนประชาชนห้ามกดลิงก์แอบอ้าง *"อัปเดตความปลอดภัยแอปธนาคาร"* เด็ดขาด

> 🔗 **เชื่อมโยงคู่มือปฏิบัติการต่อเนื่อง:**
> - แม่แบบร่าง TOR และสัญญาคุมเข้มคู่ค้า: คู่มือจัดการความเสี่ยงคู่ค้า (Third-Party VRM) & แม่แบบร่าง TOR ด้าน API Security, SLA, Right to Audit และบทปรับ
> - สถาปัตยกรรมป้องกัน API เชิงเทคนิค: คู่มือออกแบบ API, JWT & OAuth 2.0-OIDC เชิงลึก - ป้องกัน BOLA-IDOR, Token Rotation, PKCE, Scope, state & nonce

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/04 - Data Breach Cases/กรณีศึกษาเจาะระบบ Rosstat (23TB) & ศาลรัสเซีย Pravosudye (Wiper) - กลไก Low-and-Slow Exfiltration, AD Tiering & CII Defense.md | Tags: active-directory, critical-infrastructure, data-breach, data-exfiltration, nta, pravosudye, rosstat, ssl-inspection, virtualization-security, wiper-malware | โยงถึง: สถาปัตยกรรม 3-2-1-1-0 air-gapped cyber vault, cleanroom dr กู้ระบบจาก wiper & แม่แบบร่าง tor ด้าน zero trust-ueba]

# 🏛️ กรณีศึกษาเจาะระบบ `Rosstat` (23TB) & ศาลรัสเซีย `Pravosudye` (Wiper): กลไก `Low-and-Slow Exfiltration`, `AD Tiering` & `CII Defense`

> **แหล่งอ้างอิงข่าวกรอง:** รายงานจาก Bloomberg และเอกสารวิเคราะห์วิกฤตโครงสร้างพื้นฐานไซเบอร์รัสเซีย (ต.ค.–พ.ย. 2026) กรณีกลุ่มแฮกเกอร์ **Cyber Partisans** (เบลารุส) และ **Silent Crow** ปฏิบัติการฝังตัวแบบ APT นาน 6 เดือนใน **สำนักงานสถิติแห่งชาติรัสเซีย (`Rosstat`)** เข้าควบคุมคอมพิวเตอร์กว่า **25,000 เครื่อง**, ดูดข้อมูลออกไปราว **10–23 เทราไบต์ (TB)** และสั่งรันสคริปต์ **Storage-Level Wiper** ทำลายระบบจัดเก็บข้อมูลระดับฮาร์ดแวร์ ควบคู่กับบทเรียนเปรียบเทียบจากเหตุโจมตีระบบศาลดิจิทัลรัสเซีย (**`Pravosudye`**) ที่สูญเสียแฟ้มคดีไปกว่า **89 ล้านรายการ**

---

## 1. ชำแหละปฏิบัติการเจาะระบบ `Rosstat` & ตารางเปรียบเทียบกับเคสศาลดิจิทัล `Pravosudye`

### 1.1 ลำดับเหตุการณ์และสถาปัตยกรรมที่ถูกทำลายใน `Rosstat` (`rosstat.local`)
1. **การฝังตัวระยะยาว (`6-Month APT Dwell Time`):** ผู้โจมตีไม่ได้โจมตีแบบฉวยโอกาส แต่แฝงตัวอยู่ในเครือข่ายล่วงหน้านานถึง **6 เดือน** โดยใช้เวลา **4 เดือนแรก** สำรวจเส้นทางเครือข่าย ยกระดับสิทธิ์ (`Privilege Escalation`) และทยอยดึงเอกสารลับออกไปก่อนเริ่มปฏิบัติการทำลายล้างระหว่างวันที่ 29 ต.ค. – 1 พ.ย. 2026
2. **การยึดศูนย์กลาง `Active Directory & Domain Controller`:** ยึดระบบ `Domain Controller` และ `DNS Manager` บนโดเมนภายใน `rosstat.local` ได้สำเร็จเนื่องจากเครือข่ายเป็นแบบแบนราบ (`Flat Network`) และขาดการแยกชั้นสิทธิ์ (`Tiered Administration`) ส่งผลให้ควบคุมเครื่องปลายทางได้กว่า **25,000 เครื่องทั่วประเทศ**
3. **การยึดคอนโซลระบบเสมือนจริง (`Virtualization Management Takeover`):** เข้าควบคุมคอนโซลบริหารจัดการทั้ง **`zVirt`** (แพลตฟอร์มเสมือนจริงของรัสเซียที่พัฒนาต่อยอดจาก `oVirt`), **`oVirt`**, และ **`VMware ESXi`** เพื่อสั่งปิดและลบเครื่องเซิร์ฟเวอร์เสมือนจากศูนย์กลาง
4. **การโจมตีด้วย `Storage-Level Wiper` ระดับฮาร์ดแวร์:** ใช้สิทธิ์ผู้ดูแลระบบส่งสคริปต์สั่งลบข้อมูลตรงไปยังระบบฮาร์ดแวร์จัดเก็บข้อมูล **`Tatlin Storage System`** ทำให้ดิสก์ขนาดหลาย TiB เกิดข้อผิดพลาดในการเขียน (`Write Errors`) และขึ้นข้อความหน้าคอนโซลว่า **`"ROSSTAT KAPUT"`** พร้อมลบไฟล์สำรองข้อมูล (`Binary Backups`) และระบบประมวลผลหลัก ได้แก่ `STATEK` (สถิติต้นทาง), `CSOD` (ศูนย์ข้อมูลสถิติหลัก), `Demography` (ประชากรศาสตร์), `SED` (เอกสารอิเล็กทรอนิกส์), และ `StatRegister`

### 1.2 ตารางเปรียบเทียบผลกระทบเชิงเทคนิคและยุทธศาสตร์ (`Rosstat` vs `Pravosudye`)

| มิติการวิเคราะห์ | สำนักงานสถิติแห่งชาติรัสเซีย (`Rosstat`) | ระบบศาลดิจิทัลรัสเซีย (`Pravosudye`) |
|---|---|---|
| **ขอบเขตความเสียหายของระบบ** | คอมพิวเตอร์กว่า **25,000 เครื่อง** ถูกยึด; ระบบ `STATEK`, `CSOD`, `Demography` และ `Tatlin Storage` ถูกสั่งลบ; ต้องตัดขาดเครือข่าย (`Network Isolation`) และเลื่อนรายงานตัวเลขเศรษฐกิจถึง 13 พ.ย. 2026 | ระบบศูนย์กลาง เว็บไซต์ศาล เครือข่ายสื่อสารภายใน และระบบอีเมลของกระทรวงยุติธรรมทั่วประเทศ **ล่มใช้งานไม่ได้นานกว่า 1 เดือน** |
| **การสูญเสีย / รั่วไหลของข้อมูล** | ข้อมูลราว **10–23 TB** ถูกดึงออก (รวมสถิติอัตราการเสียชีวิตดิบ `Causes of Death` และตัวเลขความสูญเสียทางทหาร); หน้าเว็บถูกเปลี่ยน (`Defacement`) และธนาคารกลางรัสเซียขาดข้อมูลเงินเฟ้อสดใหม่ใช้วิเคราะห์นโยบายการเงิน | แฟ้มคดีและคำตัดสินในคลังส่วนกลาง **สูญหายถาวรกว่า 89 ล้านรายการ** (คิดเป็นประมาณ **1 ใน 3 ของแฟ้มคดีทั้งหมดของประเทศ**) |
| **จุดอ่อนทางสถาปัตยกรรม (`Root Cause`)** | ขาด AD Tiering (`Tier 0/1/2`), ขาดการแยกเครือข่ายคอนโซล `zVirt/ESXi` & `SAN/NAS` (`OOBM`), ไม่มี EDR/UEBA จับพฤติกรรมตลอด 6 เดือน และไฟล์ Backup อยู่ในวงที่ถูกลบถึงได้ | **Single Point of Failure (`SPOF`)** เก็บข้อมูลทั้งหมดไว้ใน Data Center แห่งเดียวไร้ `DR Site` และ **ไม่เคยอัปเดตแพตช์ระบบความปลอดภัยส่วนหน้ามาตั้งแต่ปี 2015** (`Technical Debt` > 10 ปี) |

---

## 2. ชำแหละ 6 เทคนิคทางเครือข่ายที่แฮกเกอร์ใช้ขนข้อมูล `23 TB` ออกโดยไร้สัญญาณเตือน

การโอนข้อมูลระดับ 23 TB ออกนอกองค์กรโดยไม่ให้ Firewall, DLP หรือ SIEM ตัดการเชื่อมต่อ อาศัยการผสมผสาน 6 เทคนิคพรางตัวระดับ APT:

1. **Low and Slow Exfiltration (น้ำซึมบ่อทราย & Traffic Shaping):** จำกัดแบนด์วิดท์ขาออก (`Egress Rate Limiting`) ให้ต่ำกว่าเพดาน Volumetric Alert และตั้งเวลาทยอยส่งเฉพาะช่วงเวลาทำงานปกติ (`Business Hours`) ตลอดหลายเดือนให้กลมกลืนกับทราฟฟิกของพนักงาน
2. **Data Chunking & Strong Encryption:** บีบอัดและหั่นข้อมูลก้อนใหญ่เป็นชิ้นย่อยๆ (เช่น ชิ้นละ `50–100 MB`) เข้ารหัสด้วย `AES-256` และเปลี่ยนนามสกุลไฟล์ ทำให้ระบบ **Signature-based DLP** มองเห็นเป็นเพียงก้อนไบต์สุ่ม (`Randomized Data`) ที่อ่านคีย์เวิร์ดไม่ออก
3. **Living off the Cloud (อาศัยบริการคลาวด์ที่องค์กร Whitelist):** แทนที่จะส่งไปหา IP แปลกปลอมของแฮกเกอร์ซึ่งถูก Threat Intelligence บล็อกง่าย ผู้โจมตีเขียนสคริปต์อัปโหลดผ่าน API ของคลาวด์สาธารณะที่องค์กรอนุญาตอยู่แล้ว เช่น `AWS S3` (`*.amazonaws.com`), `Azure Blob`, `Google Drive`, หรือ `GitHub`
4. **Living off the Land (`LotL`):** ไม่ใช้ไบนารีมัลแวร์แปลกปลอมในการส่งไฟล์ แต่ใช้เครื่องมือมาตรฐานที่ติดมากับ OS เช่น `PowerShell`, `BITSAdmin`, `cURL`, หรือ `WMI` เพื่อหลบเลี่ยง Antivirus/EDR
5. **Protocol Tunneling & Obfuscation:** ซ่อนทราฟฟิกขาออกในพอร์ตที่องค์กรจำเป็นต้องเปิดเสมอ ได้แก่ **`HTTPS (TCP 443)`** (ซึ่งเป็นกล่องดำหากไม่เปิด SSL Inspection) และใช้ **`DNS TXT / ICMP Tunneling`** สำหรับซ่อนสัญญาณ C2 Heartbeat
6. **Pivot Routing (พักข้อมูลบนจุดบอดขอบเครือข่าย):** ไม่ยิงข้อมูลออกจาก Database Server โดยตรง แต่ย้ายข้อมูลภายใน (`Staging`) ไปพักไว้บนอุปกรณ์ขอบเครือข่ายที่มีนโยบายหละหลวมกว่า (เช่น `Print Server`, อุปกรณ์ `IoT`, หรือ `VPN Gateway` เก่า) แล้วจึงส่งออกสู่ภายนอก

---

## 3. สถาปัตยกรรมป้องกันการรั่วไหลระดับ 23 TB: `SSL/TLS Inspection` + `ML-Driven NTA` + `AD Tiering`

### 3.1 การเปิดกล่องดำ HTTPS ขาออกด้วย `SSL/TLS Inspection` แบบ DevSecOps
- **Forward Proxy / Secure Web Gateway (`SWG` / `NGFW`):** บังคับทราฟฟิกขาออก (`Egress`) ทั้งหมดต้องวิ่งผ่าน Proxy (`Default Deny Outbound` + `Allowlist Only`) เพื่อถอดรหัส ตรวจสอบด้วย Next-Gen DLP และเข้ารหัสใหม่ก่อนออกอินเทอร์เน็ต
- **Automated Root CA Deployment:** ใช้เครื่องมือ Configuration Management (`Ansible`, `Terraform`, `MDM`) กระจาย Enterprise Root Certificate ลงทุก Endpoint อัตโนมัติ
- **Policy-as-Code Exception List:** กำหนดรายการยกเว้นการถอดรหัส (เช่น หมวดธุรกรรมการเงินหรือข้อมูลสุขภาพตามกฎหมายความเป็นส่วนตัว) เป็นไฟล์โค้ดใน Git เพื่อทำ Version Control และตรวจสอบย้อนหลัง (`Audit Trail`) ได้ทุกบรรทัด

### 3.2 การจับผิด "น้ำซึมบ่อทราย" ด้วย `Network Traffic Analysis (NTA)` & `Network Chaos Engineering`
- **ML Behavioral Baselining:** ใช้ Machine Learning สร้างเส้นฐานพฤติกรรมรายแผนกและรายเซิร์ฟเวอร์ (เช่น เซิร์ฟเวอร์สถิติไม่เคยส่งข้อมูลออกนอกเครือข่ายเกินวันละ 50 MB หากจู่ๆ มี `Long-lived connection` หรือส่งออกสะสมวันละหลายสิบ GB ให้สั่ง **SOAR Network Isolation** ทันที)
- **Network Chaos Engineering ใน CI/CD:** สร้างสคริปต์จำลองการทำ Data Exfiltration แบบหั่นไฟล์เข้ารหัสยิงทดสอบระบบ SSL Inspection + NTA ขององค์กรอย่างสม่ำเสมอ เพื่อยืนยันว่าระบบตรวจจับยังไม่ตาบอดหลังการแก้กฎ Firewall (`IaC`)

### 3.3 การป้องกันการยึดครองทั้งโดเมนด้วย `AD Tiered Administration` & `Virtualization Hardening`
- **แบ่งชั้นผู้ดูแลระบบเด็ดขาด (`Tier 0 / Tier 1 / Tier 2`):** ห้ามนำบัญชีระดับ `Domain Admin (Tier 0)` ไปล็อกอินบนเซิร์ฟเวอร์ทั่วไป (`Tier 1`) หรือเครื่องลูกข่ายพนักงาน (`Tier 2`) เด็ดขาด เพื่อตัดวงจรการขโมย Hash (`Pass-the-Hash`) จากเครื่องลูกข่ายขึ้นไปยึด Domain Controller
- **Virtualization & Storage Hardening:** เปิด **`Lockdown Mode`** บน `VMware ESXi` / Hypervisor, จำกัดสิทธิ์ API ไม่ให้สั่งฟอร์แมตหรือลบ Storage Volume ขนาดใหญ่ได้ในคำสั่งเดียว, ปิดกั้นเครื่องมือ `LotL` (`PowerShell`, `WMI`, `cURL`) บนเซิร์ฟเวอร์ที่ไม่ได้ใช้งาน และแยกเครือข่ายบริหารจัดการ `Hypervisor + SAN/NAS` เข้าสู่วง **`Out-of-Band Management (OOBM)`** ที่ต้องเข้าผ่าน Jump Server (มี Session Recording + `FIDO2 Hardware MFA` + `Just-In-Time Access`) เท่านั้น

> 🔗 **อ่านต่อสถาปัตยกรรมห้องนิรภัยสำรองข้อมูลต้าน Wiper, ขั้นตอนกู้คืนระบบใน Cleanroom & แม่แบบร่าง TOR:**
> - สถาปัตยกรรม 3-2-1-1-0 Air-Gapped Cyber Vault, Cleanroom DR กู้ระบบจาก Wiper & แม่แบบร่าง TOR ด้าน Zero Trust-UEBA

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/04 - Data Breach Cases/ช่องโหว่ Web3Auth (tKey) ดูดทรัพย์ Keplr Wallet & คู่มือจัดเก็บคริปโตด้วย SLIP-39 Shamir Backup + Multi-Sig.md | Tags: hardware-wallet, keplr-wallet, multi-sig, oauth-bypass, shamir-backup, slip-39, threshold-key-management, web3-security, web3auth | โยงถึง: สถาปัตยกรรม true mpc-tss, ห้องนิรภัยฮาร์ดแวร์ tee + mtls remote attestation & โค้ด c แบบ constant-time]

# 🔐 ช่องโหว่ `Web3Auth` (`tKey`) ดูดทรัพย์ `Keplr Wallet` & คู่มือจัดเก็บคริปโตขั้นสูงด้วย `SLIP-39 Shamir Backup` + `Multi-Sig`

> **แหล่งอ้างอิง:** รายงานข่าวกรอง *The Hacker News — "Web3Auth Flaw Exploited to Steal Keplr Wallet Cryptocurrency"* กรณีช่องโหว่ใน Infrastructure ของ **Web3Auth** ที่เปิดทางให้ผู้โจมตีขโมย Key Shares ไปประกอบร่างเป็น Private Key ของผู้ใช้ **Keplr Wallet** (บนเครือข่าย Cosmos) ที่สร้างกระเป๋าผ่าน **Google / Apple Social Login**

---

## 1. กลไก `tKey` (2-of-3 Shares) และจุดตายของ Social Login บน Web3

ระบบ **Threshold Key Management (`tKey`)** ของ Web3Auth แบ่ง Private Key ออกเป็น 3 ชิ้นส่วน (ต้องใช้ 2 ใน 3 เพื่อประกอบกุญแจ):
1. **Device Share:** เก็บในอุปกรณ์ของผู้ใช้
2. **Social Login Share:** ดูแลโดยเครือข่าย **Web3Auth Oracle Nodes** (ตั้งเงื่อนไขให้ปล่อย Share เมื่อตรวจสอบ OAuth Token จาก Google/Apple ผ่าน)
3. **Recovery Share:** ส่วนสำรองฉุกเฉิน

- **สาเหตุการถูกดูดทรัพย์:** ผู้โจมตีค้นพบช่องโหว่ **Authentication / OAuth Verification Bypass** บน Node Infrastructure ทำให้ส่งคำขอเบิก Key Shares ออกมาประกอบร่าง (`Reconstruct`) เป็น Private Key ตัวเต็มและเซ็นโอนเหรียญออกไปได้ทันทีโดยไม่สามารถย้อนกลับธุรกรรมบนบล็อกเชนได้ (`Irreversible`)
- **กลุ่มที่รอดปลอดภัย 100%:** ผู้ใช้ที่สร้างกระเป๋าด้วย **Recovery Phrase (Seed Phrase 12–24 คำ)** โดยตรง หรือใช้ **Hardware Wallet** เนื่องจากกุญแจไม่เคยผ่านเซิร์ฟเวอร์ของ Web3Auth
- **มาตรการเร่งด่วนสำหรับผู้ใช้ Social Login:** ต้องสร้าง Wallet ใบใหม่ด้วย Seed Phrase / Hardware Wallet แล้ว **อพยพโอนสินทรัพย์ทั้งหมดออกจากกระเป๋าเดิมทันที (`Immediate Migration`)**

---

## 2. แนวทางปฏิบัติระดับมาตรฐานทองคำสำหรับผู้ถือครองสินทรัพย์ดิจิทัล

### 2.1 การแบ่งชั้นกระเป๋าเงิน (`Wallet Segregation`: Hot vs Cold Wallet)
| คุณสมบัติ | 🔥 Hot Wallet (ออนไลน์ตลอดเวลา) | 🧊 Cold Wallet / Hardware Wallet (ออฟไลน์ 100%) |
| :--- | :--- | :--- |
| **ตัวอย่าง** | MetaMask, Trust Wallet, Keplr (Extension/App) | **Trezor** (Safe 3/5), **Keystone 3 Pro**, Ledger, Coldcard |
| **จุดเด่น / ข้อจำกัด** | สะดวก เชื่อมต่อ DApps ไว แต่เสี่ยงต่อมัลแวร์/ฟิชชิ่ง/Third-party | Private Key อยู่ในชิปนิรภัย ต้องกดปุ่มยืนยันบนตัวเครื่องเสมอ |
| **การใช้งานที่แนะนำ** | ใช้เป็น **"กระเป๋าเงินทอน"** เก็บยอดต่ำสำหรับทำธุรกรรมรายวัน | เก็บสินทรัพย์หลักและเงินออมระยะยาวทั้งหมด |

### 2.2 กฎเหล็กการเก็บรักษา Seed Phrase ในโลกกายภาพ
1. **Zero Digital Footprint:** ห้ามพิมพ์ลงคอมพิวเตอร์ มือถือ แอปจดโน้ต คลาวด์ หรือถ่ายรูปเก็บไว้เด็ดขาด
2. **Metal Seed Storage:** ตอกหรือเรียงอักษรลงบนแผ่นสเตนเลสสตีลหรือไทเทเนียมเพื่อทนไฟไหม้และความชื้น
3. **BIP39 Passphrase (คำที่ 13 หรือ 25):** ตั้งรหัสผ่านลับเพิ่มเติมนอกเหนือจาก Seed มาตรฐาน เพื่อสร้างกระเป๋าซ่อน (`Hidden Wallet`)
4. **ห้ามตัดแบ่งกระดาษ Seed Phrase ด้วยมือเอง:** หากต้องการกระจายจุดเก็บ ให้ใช้มาตรฐานคณิตศาสตร์ **`Shamir Backup (SLIP-39)`** เท่านั้น

---

## 3. เปรียบเทียบ `Shamir Backup (SLIP-39)` vs `Multi-Signature (Multi-Sig)`

| มิติเปรียบเทียบ | `Shamir Backup (SLIP-39)` | `Multi-Signature (Multi-Sig)` |
| :--- | :--- | :--- |
| **ระดับการทำงาน** | ระดับ **การสำรองกุญแจ (`Storage`)** — แบ่ง Seed เดียวออกเป็นหลาย Shares (เช่น 3-of-5) | ระดับ **บล็อกเชน / Smart Contract (`Execution`)** — ต้องใช้ Private Key คนละเส้นมาเซ็นร่วมกัน (เช่น 2-of-3) |
| **อุดรอยรั่วเรื่องใด** | ป้องกันแผ่นจด Seed หาย ไฟไหม้ หรือโจรขโมยไปได้จุดเดียว | ป้องกันการโอนเงินโดยพลการ หรือกุญแจเครื่องใดเครื่องหนึ่งติดมัลแวร์ขณะใช้งาน |
| **สถาปัตยกรรมขั้นสูงสุด** | ผสานทั้งคู่เข้าด้วยกัน: สร้างตู้เซฟ **`Multi-Sig` ข้ามยี่ห้อฮาร์ดแวร์** (เช่น ผสม **Trezor** + **Keystone 3 Pro** แบบ Air-gapped QR + **Coldcard** ผ่านซอฟต์แวร์ Coordinator อย่าง **Sparrow Wallet** เพื่อกัน Supply Chain Attack ของผู้ผลิตรายเดียว) และสำรองกุญแจแต่ละดอกด้วย **SLIP-39** |

> 🔗 **เจาะลึกสถาปัตยกรรมฝั่งวิศวกรรมระบบ (MPC-TSS, TEE + mTLS & Constant-Time C):** สถาปัตยกรรม True MPC-TSS, ห้องนิรภัยฮาร์ดแวร์ TEE + mTLS Remote Attestation & โค้ด C แบบ Constant-Time

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/04 - Data Breach Cases/เหตุการณ์ความปลอดภัย pCloud Pass - Internal API Abuse, Shadow IT Hunting & Sentinel Playbook.md | Tags: data-breach, kql, password-manager, pcloud-pass, sentinel-soar, shadow-it, sigma | โยงถึง: -]

# 🟠 การรับมือเหตุการณ์ความปลอดภัย `pCloud Pass`: วิเคราะห์ความเสี่ยง Password Manager, Shadow IT Hunting & Sentinel SOAR

---

## 1. ข้อมูลทางเทคนิคเชิงลึก (Enriched Threat Intelligence)

เหตุการณ์ความปลอดภัยบน Password Manager **`pCloud Pass`** มีสัญญาณทางเทคนิคที่ชี้ไปที่ความผิดปกติระดับระบบภายใน (**Internal API Abuse / Notification Pipeline Anomaly**) มากกว่า Credential Stuffing ทั่วไป:
- **อุปกรณ์ปริศนา `pd` จาก IP ของ pCloud เอง:** อีเมลแจ้งเตือนระบุชื่ออุปกรณ์ `pd` เชื่อมต่อมาจาก IP `45.131.244.7` (โครงสร้างพื้นฐานของ pCloud ในลักเซมเบิร์ก) — **⚠️ ห้ามนำ IP นี้ไปบล็อกที่ Firewall ทันที** เพราะจะทำให้บริการ pCloud ปกติหยุดชะงัก
- **ความขัดแย้งกับ 2FA:** ผู้ใช้ที่เปิด 2FA ได้รับแจ้งเตือนเชื่อมต่ออุปกรณ์ใหม่ แต่เมื่อเปิดดูหน้ารายการอุปกรณ์กลับไม่พบ และบางรายไม่เคยสมัครใช้ `pCloud Pass` มาก่อน
- **QA Endpoint หลุดในอีเมลจริง:** ลิงก์ *"Open settings"* ในอีเมลชี้ไปยัง **`passqa1.pcloud.com`** (ระบบ Quality Assurance หลังบ้าน)
- **ความเสี่ยง Offline Vault Cracking:** แม้ข้อมูลจะเข้ารหัสฝั่งผู้ใช้ (Client-side Encryption) แต่หากพนักงานใช้ `pCloud Pass` แบบ Shadow IT เก็บรหัสผ่านองค์กร และตั้ง Master Password อ่อนแอ ย่อมเสี่ยงต่อการถูกสุ่มถอดรหัสแบบลูกโซ่ (Cascading Compromise)

---

## 2. ชุดกฎตรวจจับขอบเขตการใช้งานในองค์กร (KQL, Sigma & PowerShell Extension Audit)

### 2.1 KQL ค้นหาเครื่องพนักงานที่ใช้งาน `pCloud Pass` หรือแตะ `passqa1.pcloud.com`
```kusto
let pCloudDomains = dynamic(["pass.pcloud.com", "passqa1.pcloud.com", "my.pcloud.com"]);
union isfuzzy=true
(
    DeviceNetworkEvents
    | where Timestamp > ago(30d)
    | where RemoteUrl has_any (pCloudDomains) or RemoteIP == "45.131.244.7"
    | project Timestamp, Source="EndpointNetwork", DeviceName, AccountName=InitiatingProcessAccountName, Detail=RemoteUrl
),
(
    DeviceProcessEvents
    | where Timestamp > ago(30d)
    | where FileName has_any ("pcloudpass", "pCloud Pass") or ProcessCommandLine has "pcloud"
    | project Timestamp, Source="EndpointProcess", DeviceName, AccountName, Detail=ProcessCommandLine
)
| summarize EventCount=count(), FirstSeen=min(Timestamp), LastSeen=max(Timestamp), Details=make_set(Detail, 5)
    by DeviceName, AccountName, Source
```

### 2.2 สคริปต์ PowerShell สำรวจ Browser Extension ของ `pCloud Pass` บน Chrome & Edge
```powershell
$BrowserPaths = @(
    "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Extensions",
    "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Extensions"
)
foreach ($Path in $BrowserPaths) {
    if (Test-Path $Path) {
        Get-ChildItem -Path $Path -Recurse -Filter "manifest.json" -ErrorAction SilentlyContinue | ForEach-Object {
            $Content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
            if ($Content -match "pCloud Pass") {
                [PSCustomObject]@{
                    ComputerName = $env:COMPUTERNAME
                    User         = $env:USERNAME
                    Browser      = if ($Path -match "Chrome") { "Chrome" } else { "Edge" }
                    ManifestPath = $_.FullName
                }
            }
        }
    }
}
```

---

## 3. ขั้นตอนรับมือเพิ่มเติมที่มักถูกมองข้าม (Beyond the Advisory)
1. **ออกชุด Recovery Words ใหม่ (`Reissue Recovery Words`):** เพราะ Recovery Words มีสิทธิ์เทียบเท่า Master Password ชุดที่สองและเพิกถอนแยกไม่ได้ หากหลุดออกไปแม้เปลี่ยน Master Password แล้วก็ยังเข้าถึง Vault ได้
2. **ผูก 2FA ใหม่ทั้งหมด (`Re-enroll 2FA Secret`):** ลบ Secret Seed เดิมแล้วสร้างใหม่หลังเปลี่ยน Master Password เป็น Passphrase ยาวอย่างน้อย 16 ตัวอักษร
3. **เปลี่ยนรหัสผ่านบัญชีสำคัญทั้งหมดที่เคยเก็บไว้ใน Vault** (Email หลัก, Work Admin, Cloud Console, Banking)

---

## 4. สถาปัตยกรรม Sentinel SOAR แยก 2 เงื่อนไขอัตโนมัติ
ออกแบบ KQL แยกฟิลด์ `PhishCategory` เป็น 2 เส้นทางใน Logic App:
- **กรณี `SpoofedPhishing` (โดเมนปลอมแอบอ้าง pCloud):** สั่ง Graph API ทำ **Soft-Delete (`recoverableitemsdeletions`)** นำออกจาก Inbox ผู้ใช้ทันที + ส่งอีเมลเตือนผู้ใช้จากกล่องทีม SOC + แจ้ง Teams
- **กรณี `LeakedQAEndpoint` (อีเมลจริงที่มีลิงก์ `passqa1.pcloud.com`):** **คงอีเมลไว้เป็นหลักฐาน Forensics ไม่ลบอัตโนมัติ** แต่ส่งอีเมลเตือนพนักงานว่าอีเมลนี้อยู่ในกลุ่มเสี่ยงรั่วไหลและห้ามคลิกลิงก์ใดๆ

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/04 - Data Breach Cases/เหตุเจาะระบบ College Board (SAT & CSS Profile) - AI-Assisted Breach & Detection Pack.md | Tags: college-board, data-breach, exchange-online, kql, password-reset-abuse, sigma, third-party-risk | โยงถึง: microsoft sentinel soar playbook - กักกันอีเมล phishing อัตโนมัติผ่าน microsoft graph soft-delete]

# 🟠 กรณีศึกษาเหตุเจาะระบบ College Board (SAT & CSS Profile): AI-Assisted Breach, Third-Party Risk & Detection Pack

> 🔗 **เชื่อมโยง Playbook ตอบสนองอัตโนมัติ:** Microsoft Sentinel SOAR Playbook - กักกันอีเมล Phishing อัตโนมัติผ่าน Microsoft Graph Soft-Delete

---

## 1. สรุปเหตุการณ์และข่าวกรองล่าสุด (Threat Intelligence Overview)

**College Board** (องค์กรบริหารการจัดสอบ **SAT** และระบบขอทุนช่วยเหลือทางการเงิน **CSS Profile** ของมหาวิทยาลัยกว่า 400 แห่ง) ประสบเหตุถูกโจมตีทางไซเบอร์ในช่วงวันหยุด **Thanksgiving** (จังหวะที่ทีม IT เฝ้าระวังน้อยลง):

- **การโจมตีแบบ AI-Assisted:** ประเมินเบื้องต้นว่าผู้โจมตีใช้เครื่องมือ AI ขั้นสูงช่วยเร่งกระบวนการโจมตีและสั่ง Initiate Password Reset บัญชีผู้ใช้บางส่วน
- **ความเสี่ยงจาก Third-Party Vendor:** ยืนยันว่าผู้ให้บริการภายนอก (Third-Party Vendor) ที่จัดเก็บเอกสารขอความช่วยเหลือทางการเงินในระบบ CSS Profile ประสบเหตุถูกเจาะในห้วงเวลาใกล้เคียงกัน
- **ข้อมูลที่ได้รับผลกระทบ vs ข้อมูลที่ปลอดภัย:**
  - ชื่อ (Name) และ Email Address ของผู้ใช้บางส่วนรั่วไหล พร้อมมีการสั่งริเริ่ม Password Reset โดยไม่ได้รับอนุญาต
  - **ยังไม่พบหลักฐานการเข้าถึงคลังคะแนนสอบ (Test Scores) หรือเนื้อหาข้อสอบ**
- **มาตรการควบคุมฉุกเฉิน:** ระงับระบบสร้างบัญชีใหม่และยื่น CSS Profile ชั่วคราว, บังคับ Sign-out Active Sessions ทั้งหมด, บังคับ Reset Password และเปิดใช้ OTP ทุกครั้งที่ลงชื่อเข้าใช้

---

## 2. การวิเคราะห์เชิงเทคนิคและ MITRE ATT&CK Mapping

การที่ผู้โจมตีสั่ง Initiate Password Reset ได้ ร่วมกับการเจาะ Third-Party Vendor สร้างความเสี่ยง 2 ชั้น ทั้ง **Account Takeover (ATO)** และการใช้ข้อมูล PII มาทำ **Targeted Phishing / Vishing** หลอกขอ OTP หรือหลอกโอนเงินค่าธรรมเนียม/ทุนการศึกษา

| MITRE Tactic | Technique ID | เทคนิคที่เกี่ยวข้องกับเหตุการณ์ | นัยสำคัญเชิงป้องกัน |
| :--- | :---: | :--- | :--- |
| **Initial Access** | `T1199` | Trusted Relationship (Third-Party Vendor Compromise) | ความเสี่ยง Supply Chain ของ Vendor ที่ถือเอกสารการเงินครอบครัวใน CSS Profile |
| **Persistence / Impact** | `T1098` | Account Manipulation (Unauthorized Password Reset Abuse) | บ่งชี้ว่าผู้โจมตีเข้าถึง API หรือสิทธิ์ระดับ Account Management ได้โดยตรง |
| **Collection** | `T1530` | Data from Cloud Storage / External Repository | เป้าหมายหลักคือเอกสารภาษี รายได้ครัวเรือน และ SSN ในระบบขอทุน มากกว่าคะแนนสอบ |
| **Initial Access (Secondary)** | `T1566.002` | Spearphishing Link (Post-Breach Impersonation) | แคมเปญแอบอ้างอีเมลแจ้ง Reset Password หรือ *"Disabled Account Assistance"* ปลอม |

---

## 3. Threat Hunting & Detection Engineering Pack

### 3.1 KQL #1 — ล่าอีเมล Phishing แอบอ้าง College Board & CSS Profile (Defender XDR / Sentinel)
```kusto
let OfficialDomains = dynamic(["collegeboard.org", "email.collegeboard.org", "cb.org"]);
let LureKeywords = dynamic([
    "college board", "collegeboard", "css profile",
    "sat account", "disabled account assistance",
    "financial aid deadline", "one-time security code"
]);
EmailEvents
| where Timestamp > ago(14d)
| where EmailDirection == "Inbound"
| where not(SenderFromDomain has_any (OfficialDomains))
| where Subject has_any (LureKeywords) or SenderDisplayName has_any (LureKeywords)
| join kind=leftouter (
    EmailUrlInfo
    | where Timestamp > ago(14d)
    | summarize Urls = make_set(Url, 10), UrlDomains = make_set(UrlDomain, 10) by NetworkMessageId
) on NetworkMessageId
| where isempty(UrlDomains) or not(UrlDomains has_any (OfficialDomains))
| project Timestamp, NetworkMessageId, InternetMessageId, RecipientEmailAddress, SenderFromAddress, SenderFromDomain, Subject, DeliveryAction
| sort by Timestamp desc
```

### 3.2 KQL #2 — ตรวจจับการสั่ง Password Reset ผิดปกติแบบความถี่สูง (Entra ID / Sentinel)
ใช้ดักจับพฤติกรรม AI-assisted หรือ Automated Script ที่ยิงคำสั่ง Reset Password จำนวนมากนอกเวลาทำการหรือช่วงวันหยุด:
```kusto
let Lookback = 1h;
let ResetThreshold = 10;
AuditLogs
| where TimeGenerated > ago(24h)
| where OperationName in~ (
    "Reset user password",
    "Reset password (self-service)",
    "Reset password (by admin)",
    "Change user password"
)
| extend Actor = coalesce(
    tostring(InitiatedBy.user.userPrincipalName),
    tostring(InitiatedBy.app.displayName),
    "Unknown"
)
| extend ActorIP = tostring(InitiatedBy.user.ipAddress)
| extend TargetUser = tostring(TargetResources[0].userPrincipalName)
| summarize
    ResetCount = count(),
    DistinctTargets = dcount(TargetUser),
    SampleTargets = make_set(TargetUser, 10),
    Results = make_set(Result)
    by bin(TimeGenerated, Lookback), Actor, ActorIP, OperationName
| where DistinctTargets >= ResetThreshold
| sort by DistinctTargets desc
```

### 3.3 Sigma Rule — Automated Bulk Password Reset Initiation (IAM / Web Auth Logs)
```yaml
title: Anomalous Bulk Password Reset Initiation
id: 7f4a9c21-8e34-4b1e-9d6a-2c5e8f1b4a09
status: experimental
description: Detects high-frequency password reset requests initiated by a single IP, service principal, or administrative account
references:
    - https://newsroom.collegeboard.org/securityupdate
author: Threat Hunting Team
date: 2026-12-02
tags:
    - attack.persistence
    - attack.impact
    - attack.t1098
logsource:
    category: application
    product: iam
detection:
    selection:
        event.action|contains:
            - 'password_reset'
            - 'ResetPassword'
            - 'user.account.reset_password'
            - 'initiate_password_reset'
    timeframe: 15m
    condition: selection | count(user.target.name) by source.ip > 10
falsepositives:
    - Legitimate enterprise-wide password rotation or incident response forced resets by IT Helpdesk
level: high
```

### 3.4 Exchange Online PowerShell — สคริปต์ตรวจสอบอีเมลแอบอ้างในองค์กร/สถานศึกษา
```powershell
Connect-ExchangeOnline -ShowBanner:$false

$StartDate = (Get-Date).AddDays(-7)
$EndDate = Get-Date
$OfficialDomains = @("collegeboard.org", "email.collegeboard.org", "cb.org")

$SuspiciousMessages = Get-MessageTrace -StartDate $StartDate -EndDate $EndDate -PageSize 5000 |
    Where-Object {
        ($_.Subject -match "College Board|CSS Profile|SAT|Disabled Account Assistance") -and
        ($OfficialDomains -notcontains ($_.SenderAddress -split "@")[-1])
    }

if ($SuspiciousMessages) {
    $SuspiciousMessages |
        Select-Object Received, SenderAddress, RecipientAddress, Subject, Status, FromIP |
        Export-Csv -Path ".\CollegeBoard_Phishing_Hunt_$(Get-Date -Format 'yyyyMMdd').csv" -NoTypeInformation
    Write-Warning "Found $($SuspiciousMessages.Count) suspicious messages. Review exported CSV."
} else {
    Write-Output "No suspicious College Board impersonation emails detected in the last 7 days."
}
```

---
[บริบทเอกสาร | หมวด: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel) | ไฟล์: 02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)/04 - Data Breach Cases/แคมเปญ OPTIMJACK (CVE-2026-132224 บน Optimizely) - Crypto Clipper, Card Skimmer, iOS Exploit & กฎ SIEM.md | Tags: card-skimmer, client-side-supply-chain, crypto-clipper, cve-2026-132224, kql, magecart, optimizely, optimjack, sigma, splunk | โยงถึง: สถาปัตยกรรมป้องกันสคริปต์ฝั่ง client - strict csp, dom integrity monitor, fastapi collector & wazuh-elastic]

# 🟠 เจาะลึกแคมเปญ OPTIMJACK (`CVE-2026-132224` บน Optimizely): Crypto Clipper, Card Skimmer, iOS Exploit & กฎ SIEM

> 🔗 **เชื่อมโยงสถาปัตยกรรมป้องกันฝั่ง Client แบบครบวงจร:** สถาปัตยกรรมป้องกันสคริปต์ฝั่ง Client - Strict CSP, DOM Integrity Monitor, FastAPI Collector & Wazuh-Elastic

---

## 1. สาเหตุรากฐาน (Root Cause) & กลไก 4 โมดูลของ Payload

เมื่อวันที่ 16 พฤศจิกายน 2026 ผู้โจมตีอาศัยช่องโหว่ **`CVE-2026-132224` (Signup-flow flaw)** ในขั้นตอนสมัครสมาชิกของ **Optimizely Web Experimentation** เพื่อสวมสิทธิ์เป็น Administrator เข้าไปแทรกโค้ด JavaScript อันตรายในช่อง `Project JavaScript` รวม **188 สคริปต์ ใน 178 องค์กรทั่วโลก** (เช่น CNN, Zoom, Salesforce, BBC, HSBC, IKEA, GitLab, Equifax, Ledger):

- **กลไก Loader 3 ชั้นเพื่อเลี่ยงการบล็อก:**
  1. โหลดสคริปต์ตรงจาก `1688360[.]cc/track.js`
  2. เข้ารหัส URL ด้วย Base64 แล้วถอดรหัสผ่าน `atob()`
  3. **Inline Fallback ผ่าน `eval()`:** ฝังโค้ดสลับกระเป๋าคริปโตไว้ในตัว Loader เลย ทำให้ยังทำงานได้แม้โดเมน C2 จะถูกบล็อกไปแล้ว (หากเว็บเหยื่อเปิด `'unsafe-eval'` ใน CSP)
- **4 ความสามารถหลักของ Payload:**
  1. **Crypto Address Swapper:** สแกนหน้าเว็บและ Clipboard เพื่อสลับเลขกระเป๋าคริปโตครอบคลุม 8 บล็อกเชน
  2. **Card Skimmer:** ดักเลขบัตร วันหมดอายุ และ CVV ส่งออกผ่าน `navigator.sendBeacon` ไปยัง `1688360[.]cc/card.php` *(เว็บไซต์ที่แยกฟอร์มจ่ายเงินด้วย **Hosted Payment iframe** เช่น Stripe หรือ Adyen จะรอดจากการถูกขโมยบัตร)*
  3. **Cookie & Screenshot Theft:** ดึง `document.cookie` (ที่ไม่ติด `HttpOnly`) พร้อมแคปภาพหน้าจอด้วย `html2canvas.min.js` ส่งไปยัง `1688360[.]cc/hit.php`
  4. **iOS Exploit Kit Routing:** หากเข้าชมผ่าน iPhone / iPad จะโหลด Router บนโดเมน `.icu` ส่งต่อไปยังชุดเจาะระบบ **`Coruna`** และ **`DarkSword`** (ต้องเร่งอัปเดตเป็น **iOS `18.7.6` / iOS `26.3.1` ขึ้นไป**)

> ⚠️ **ข้อเท็จจริงสำคัญทางวิศวกรรม:** **ห้ามใช้ SRI (`Subresource Integrity`) กับสคริปต์ A/B Testing ของ Optimizely** เพราะค่า Hash จะเปลี่ยนทุกครั้งที่ทีม Marketing แก้แคมเปญ ทำให้หน้าเว็บพังทันที ต้องป้องกันด้วย **Strict CSP (ถอด `'unsafe-eval'` + ล็อก `connect-src`)** และ **ห้ามบล็อก `cdn.optimizely[.]com`** ซึ่งเป็น CDN หลัก

---

## 2. ตารางสรุป Indicators of Compromise (IoCs — Defanged)

| ประเภท | Indicator (Defanged) | บทบาททางเทคนิค |
| :--- | :--- | :--- |
| **Domain / URLs** | `1688360[.]cc` (`/track.js`, `/card.php`, `/hit.php`, `/html2canvas.min.js`) | C2 หลักสำหรับจ่าย Payload และรับข้อมูลบัตร/คุกกี้/ภาพหน้าจอ |
| **Domain** | `webshell[.]lol` (`/get.js`) | โดเมนตัวแปร Injector ระยะเริ่มต้น |
| **iOS Router Domains** | `5vobauua3ojpklx[.]icu`, `eil786npto9u5bq[.]icu`, `1y69gy2mdzaltz1[.]icu`, `gm38duxoihbmy5o[.]icu`, `p55abnw2pnsz0bo[.]icu` | ส่งต่ออุปกรณ์ iPhone/iPad ไปยังชุดเจาะระบบ Coruna / DarkSword (`/boot.js`, `/JIUJIU888/weifile.html`, `/A8/a.html`) |
| **IPv4 (Hunt ย้อนหลัง)** | `136.113.106[.]136`, `34.87.36[.]58`, `34.96.213[.]201` | A Record ของ C2 และ iOS Exploit Stage Hosts |
| **DOM / JS Artifacts** | `window._k7`, `window._cc`, `window._qxc`, `sessionStorage` ขึ้นต้น `cc_`, `data-channel-code="02111110"` | ตัวแปรและแอตทริบิวต์ที่ Payload สร้างในหน่วยความจำเบราว์เซอร์ |

---

## 3. ชุดกฎตรวจจับย้อนหลัง (Sigma, Splunk SPL & Defender KQL)

### 3.1 Universal Sigma Rule สำหรับ Web Proxy / DNS Logs
```yaml
title: OPTIMJACK Supply-Chain Skimmer and iOS Exploit Kit Infrastructure
id: 8f4b9c2e-7a1d-4e6b-9c3f-2d8a1e5b7c04
status: experimental
description: Detects DNS queries or HTTP/HTTPS connections to C2 and iOS exploit routing infrastructure associated with OPTIMJACK
date: 2026-11-21
tags:
    - attack.initial_access
    - attack.t1195.002
    - attack.t1189
    - attack.collection
    - attack.t1056
logsource:
    category: proxy
detection:
    selection_domains:
        c-uri|contains:
            - '1688360.cc'
            - 'webshell.lol'
            - '5vobauua3ojpklx.icu'
            - 'eil786npto9u5bq.icu'
            - '1y69gy2mdzaltz1.icu'
            - 'gm38duxoihbmy5o.icu'
            - 'p55abnw2pnsz0bo.icu'
    selection_paths:
        c-uri-path|endswith:
            - '/track.js'
            - '/card.php'
            - '/hit.php'
            - '/JIUJIU888/weifile.html'
        cs-referer|contains: 'optimizely'
    condition: selection_domains or selection_paths
level: high
```

### 3.2 Splunk SPL (จำแนกระยะความรุนแรงจาก Proxy & ตรวจ CSP Violation Reports)
```spl
index=proxy OR index=dns earliest="11/13/2026:00:00:00" latest="11/18/2026:00:00:00"
(
    dest_host IN ("*1688360.cc*", "*webshell.lol*", "*5vobauua3ojpklx.icu*", "*eil786npto9u5bq.icu*", "*1y69gy2mdzaltz1.icu*", "*gm38duxoihbmy5o.icu*", "*p55abnw2pnsz0bo.icu*")
    OR dest_ip IN ("136.113.106.136", "34.87.36.58", "34.96.213.201")
)
| eval stage=case(
    like(url, "%/card.php%"), "Critical: Card Skimmer Exfiltration",
    like(url, "%/hit.php%"), "High: Cookie & Screenshot Theft",
    like(url, "%/track.js%"), "Medium: Clipper/Skimmer Payload Loaded",
    like(dest_host, "%.icu%"), "Critical: iOS Exploit Kit Routing (Coruna/DarkSword)",
    true(), "Suspicious C2 Lookup"
)
| stats count min(_time) as first_seen max(_time) as last_seen values(stage) as attack_stages values(http_user_agent) as user_agents by src_ip, user, dest_host
| convert ctime(first_seen) ctime(last_seen)
| sort - first_seen
```

```spl
index=web_csp
("csp-report.blocked-uri"="*1688360.cc*" OR "csp-report.blocked-uri"="*.icu*" OR "csp-report.blocked-uri"="*webshell.lol*" OR "csp-report.blocked-uri"="eval")
| stats count by "csp-report.document-uri", "csp-report.violated-directive", "csp-report.blocked-uri", "csp-report.source-file"
| sort - count
```

### 3.3 Microsoft Defender XDR / Sentinel KQL
```kql
let MaliciousDomains = dynamic([
    "1688360.cc", "webshell.lol",
    "5vobauua3ojpklx.icu", "eil786npto9u5bq.icu",
    "1y69gy2mdzaltz1.icu", "gm38duxoihbmy5o.icu", "p55abnw2pnsz0bo.icu"
]);
let MaliciousIPs = dynamic(["136.113.106.136", "34.87.36.58", "34.96.213.201"]);
DeviceNetworkEvents
| where Timestamp between (datetime(2026-11-13) .. datetime(2026-11-18))
| where RemoteUrl has_any (MaliciousDomains) or RemoteIP in (MaliciousIPs)
| project Timestamp, DeviceName, InitiatingProcessAccountName, InitiatingProcessFileName, RemoteUrl, RemoteIP, RemotePort
| sort by Timestamp desc
```

---

## 4. Incident Response Playbook สำหรับเหตุ Third-Party Script Compromise (5 ขั้นตอน)

1. **Triage & Scope (15–30 นาทีแรก):** ตรวจ CSP Violation / Proxy Logs และรันหน้าเว็บผ่าน Isolated Headless Browser ดู Network Waterfall; จัดเป็น **P1 (Critical)** ทันทีหากเกิดบนหน้า Login / Checkout
2. **Immediate Containment:** Pause สคริปต์ใน Portal ของ Vendor (หรือใช้ CDN Edge Worker / WAF ตัด `<script>` Tag ออกชั่วคราว), บังคับ **Strict CSP Enforce Mode** เพื่อตัดการส่งออกข้อมูลแม้ไฟล์ JS ยังค้างใน Browser Cache ผู้ใช้, และ Rotate สิทธิ์บัญชี Admin บนแพลตฟอร์ม Vendor
3. **Forensic & Exposure Assessment:** เก็บไฟล์ JS ที่ติดเชื้อพร้อมคำนวณ SHA-256 และ Audit Log ก่อนล้าง; แยกแยะผู้ที่แค่โหลด `track.js` กับผู้ที่เกิด `POST /card.php` หรือ `/hit.php` สำเร็จ (`HTTP 200 OK` = Confirmed Exposure)
4. **Eradication & Purge:** ล้างโค้ดแปลกปลอม สั่ง **Purge CDN Cache** ทั้งหมด และ Invalidate Session/Refresh Tokens ของผู้ใช้ที่เข้าเว็บในช่วง Exposure Window
5. **Notification & Governance:** แจ้งเตือนผู้ได้รับผลกระทบและหน่วยงานกำกับตามกรอบเวลา PDPA / PCI DSS v4.0 (Requirement 6.4.3 & 11.6.1) พร้อมกำหนดกฎห้ามเอา Custom JS ขึ้น Production โดยไม่ผ่าน Security Code Review
