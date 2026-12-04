---
title: "Sentinel SOAR Playbook: สั่ง Block Sign-in & Revoke M365 Sessions อัตโนมัติสกัด AiTM (ARM Template)"
type: Playbook
category: "06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)"
tags:
  - microsoft-sentinel
  - soar
  - logic-apps
  - arm-template
  - aitm
  - graph-api
  - zero-touch-containment
updated: 2026-12-04
---

# ⚡ Sentinel SOAR Playbook: สั่ง Block Sign-in & Revoke M365 Sessions อัตโนมัติสกัด AiTM (ARM Template)

> 🔗 **เชื่อมโยงชุดกฎตรวจจับและขั้นตอน IR เต็มรูปแบบ:** [[รับมือภัย AiTM & Vishing บน M365 (Vortex & Cinder) - FIDO2, Token Protection, KQL & IR Playbook]]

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
