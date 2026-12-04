---
title: "คู่มือสร้าง Automated API Security & SAST Pipeline บน GitHub Actions ร่วมกับ Slack Routing & PagerDuty Auto-Resolve"
type: Playbook
category: "09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)"
tags:
  - github-actions
  - ci-cd-security
  - api-security
  - spectral
  - semgrep
  - trivy
  - slack
  - pagerduty
  - devsecops
updated: 2026-12-04
---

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
