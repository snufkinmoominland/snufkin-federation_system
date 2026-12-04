---
title: "คู่มือตั้งค่า ModSecurity WAF, การทำ Surgical Tuning บน OWASP CRS & วิเคราะห์ False Positive บน ELK/Splunk/Slack"
type: Playbook
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - modsecurity
  - owasp-crs
  - waf-tuning
  - false-positive
  - elk-stack
  - splunk
  - slack
  - devsecops
updated: 2026-12-04
---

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
