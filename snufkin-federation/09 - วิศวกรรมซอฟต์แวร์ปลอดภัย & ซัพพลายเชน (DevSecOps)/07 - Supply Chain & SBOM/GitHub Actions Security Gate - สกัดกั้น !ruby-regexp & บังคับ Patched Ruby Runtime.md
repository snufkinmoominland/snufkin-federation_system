---
title: "GitHub Actions Security Gate: สกัดกั้น !ruby/regexp & บังคับ Patched Ruby Runtime"
type: Playbook
category: "09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)"
tags:
  - github-actions
  - devsecops
  - supply-chain-security
  - rubygems
  - ci-cd-gate
updated: 2026-12-04
---

# ⚙️ GitHub Actions Security Gate: สกัดกั้น `!ruby/regexp` & บังคับเวอร์ชัน Ruby ที่ปลอดภัย

> 🔗 เชื่อมโยงจากเหตุการณ์ช่องโหว่: [[GHSA-7h7w-m82c-x2xg - ช่องโหว่ RubyGems YAML Regexp RCE & Detection Pack]]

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
