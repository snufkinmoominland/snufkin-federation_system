---
title: "GHSA-7h7w-m82c-x2xg: ช่องโหว่ RubyGems.org YAML Regexp RCE & Detection Pack"
type: ThreatIntel
category: "02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)"
severity: Critical (CVSS v4.0 9.0)
tags:
  - rubygems
  - ghsa-7h7w-m82c-x2xg
  - supply-chain
  - deserialization
  - rce
  - yara
  - sigma
  - kql
updated: 2026-12-04
---

# 🔴 รับมือช่องโหว่ RubyGems `GHSA-7h7w-m82c-x2xg` (CVSS 9.0 Critical) — YAML Deserialization สู่ RCE ระดับ Ecosystem

> 🔗 **ชุดคู่มือปฏิบัติการต่อเนื่อง:**
> - **การป้องกันบน Pipeline:** [[GitHub Actions Security Gate - สกัดกั้น !ruby-regexp & บังคับ Patched Ruby Runtime]]
> - **การกักกันและเก็บหลักฐานอัตโนมัติ (SOAR & DFIR):** [[Microsoft Sentinel SOAR & MDE Zero-Touch Forensics สำหรับ CI-CD Runner]]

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
