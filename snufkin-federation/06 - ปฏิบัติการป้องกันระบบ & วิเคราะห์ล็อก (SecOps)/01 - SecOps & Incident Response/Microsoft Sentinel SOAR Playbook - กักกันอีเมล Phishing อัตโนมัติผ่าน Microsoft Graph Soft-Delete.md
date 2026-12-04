---
title: "Microsoft Sentinel SOAR Playbook: กักกันอีเมล Phishing อัตโนมัติผ่าน Microsoft Graph Soft-Delete"
type: Playbook
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - microsoft-sentinel
  - soar
  - phishing-containment
  - microsoft-graph
  - exchange-online
  - azure-bicep
updated: 2026-12-04
---

# 📧 Microsoft Sentinel SOAR Playbook: กักกันอีเมล Phishing อัตโนมัติผ่าน Microsoft Graph Soft-Delete

> 🔗 เชื่อมโยงกรณีศึกษาต้นทาง: [[เหตุเจาะระบบ College Board (SAT & CSS Profile) - AI-Assisted Breach & Detection Pack]]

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
