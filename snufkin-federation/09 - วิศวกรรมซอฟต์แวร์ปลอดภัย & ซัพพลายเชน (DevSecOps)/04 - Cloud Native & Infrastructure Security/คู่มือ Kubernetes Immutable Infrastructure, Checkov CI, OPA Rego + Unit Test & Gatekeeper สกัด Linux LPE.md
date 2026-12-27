---
title: "คู่มือ Kubernetes Immutable Infrastructure, Checkov CI, OPA Rego + Unit Test & Gatekeeper สกัด Linux LPE"
type: Engineering Guide
category: "09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)"
tags:
  - kubernetes
  - immutable-infrastructure
  - distroless
  - checkov
  - opa-rego
  - conftest
  - opa-gatekeeper
  - linux-lpe
  - devsecops
updated: 2026-12-09
---

# 🛡️ คู่มือ `Kubernetes Immutable Infrastructure`, `Checkov CI`, `OPA Rego + Unit Test` & `Gatekeeper` สกัด Linux LPE

> **บริบทภัยคุกคาม:** เมื่อ AI Pipeline สามารถผลิตช่องโหว่ยกระดับสิทธิ์บน Linux Kernel (`Local Privilege Escalation - LPE`) ได้ถึง **948 รายการใน 30 ชั่วโมง** ด้วยต้นทุนเพียง ~$1,279 ต่อ Exploit ทีม DevSecOps ต้องยึดหลัก **"Assume Breach"** อย่างเต็มรูปแบบ โดยออกแบบ Container และ Kubernetes Cluster ให้เป็น **Immutable Infrastructure** ควบคู่กับการทำ **Policy-as-Code** ทั้งใน CI/CD Pipeline และระดับ Admission Controller

---

## 1. หลักการออกแบบ `Immutable Infrastructure` 5 ชั้นสำหรับ Container

เมื่อ Container ถูกรันขึ้นมาแล้ว จะต้องอยู่ในสถานะเปลี่ยนแปลงไม่ได้ (`Read-Only`) หากผู้โจมตีเจาะผ่านช่องโหว่แอปพลิเคชันเข้ามาได้ในสิทธิ์ User จะไม่สามารถดัดแปลงไฟล์ ดาวน์โหลดมัลแวร์ คอมไพล์ Exploit หรือเรียก Shell เพื่อยกระดับสิทธิ์สู่ `Root` ได้:

1. **บังคับใช้ `Read-Only Root Filesystem`:** ตั้งค่า `readOnlyRootFilesystem: true` ป้องกันการเขียนทับ `/bin`, `/usr` หรือไฟล์คอนฟิกระบบ หากแอปต้องเขียนไฟล์ชั่วคราว (เช่น Cache/Temp) ให้เมาท์ `tmpfs` (RAM Disk ผ่าน `emptyDir: medium: Memory`) เฉพาะที่ `/tmp` และควรจำกัดสิทธิ์ `noexec` ในระดับโหนด
2. **ใช้ `Minimal` หรือ `Distroless Base Images`:** เลือก Base Image เช่น `gcr.io/distroless/static:nonroot` หรือ `scratch` ซึ่งตัดเครื่องมือ OS พื้นฐานทิ้งทั้งหมด (ไม่มี `curl`, `wget`, `gcc`, `python`, หรือแม้แต่ `sh`/`bash`) แม้แอปมีช่องโหว่ RCE ผู้โจมตีก็สั่งรัน Shell ไม่ได้
3. **ตัดสิทธิ์ Linux Capabilities ทั้งหมด (`Drop ALL`):** ตั้งค่า `capabilities: drop: ["ALL"]` เพื่อริบสิทธิ์ระดับลึกของ Linux Kernel ที่ Container Engine มอบให้เป็นค่าเริ่มต้นคืนทั้งหมด (หากจำเป็นต้องใช้จริงๆ เช่น `NET_BIND_SERVICE` ค่อยเพิ่มแบบ Whitelist เฉพาะตัว)
4. **บังคับรันแบบ `Non-Root` (`RunAsNonRoot`):** กำหนด `USER 10001` ใน Dockerfile และบังคับ `runAsNonRoot: true` + `runAsUser: 10001` ใน Kubernetes `securityContext` ร่วมกับ `seccompProfile: RuntimeDefault` เพื่อบล็อก System Calls ความเสี่ยงสูงที่ไม่จำเป็น
5. **ปิดกั้นการขยายสิทธิ์โดยตรง (`allowPrivilegeEscalation: false`):** ป้องกันไม่ให้ Child Process ได้รับสิทธิ์สูงกว่า Parent Process ตัดวงจร LPE โดยตรง

### ตัวอย่าง `Kubernetes Deployment` แบบ Immutable Infrastructure ฉบับสมบูรณ์

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: secure-immutable-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: secure-app
  template:
    metadata:
      labels:
        app: secure-app
    spec:
      # 1. Pod-Level Security Context: บังคับใช้ Non-Root และจำกัด System Calls
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        fsGroup: 10001
        seccompProfile:
          type: RuntimeDefault

      containers:
      - name: app-container
        image: gcr.io/distroless/static:nonroot
        ports:
        - containerPort: 8080

        # 2. Container-Level Security Context: สร้าง Immutable และตัดสิทธิ์ยกระดับ
        securityContext:
          readOnlyRootFilesystem: true
          allowPrivilegeEscalation: false
          capabilities:
            drop:
              - ALL

        # 3. จัดการ Temporary Files ให้รันบน Memory (tmpfs) แทน Harddisk
        volumeMounts:
        - name: tmp-volume
          mountPath: /tmp

      volumes:
      - name: tmp-volume
        emptyDir:
          medium: Memory
```

- **การตรวจสอบ (`Verification`):** ทดสอบ `kubectl exec` เข้าไปใน Container แล้วรัน `touch /test.txt` หรือดาวน์โหลดไฟล์ ระบบที่สมบูรณ์ต้องปฏิเสธด้วยข้อความ `"Read-only file system"` หรือ `"Command not found"` ทันที

---

## 2. การทำ `Shift-Left Security` สแกน K8s YAML ใน CI/CD ด้วย `Checkov`

ก่อนที่ไฟล์ YAML หรือ Helm Chart จะถูกนำไป Deploy ให้ใช้เครื่องมือ Static Analysis (`Checkov`, `KubeLinter`) และ Policy-as-Code (`Conftest / OPA`) บล็อกตั้งแต่ขั้นตอน Pull Request

### 2.1 ตาราง Guardrails ที่ต้องบังคับตรวจจับอัตโนมัติใน Pipeline
| นโยบายความปลอดภัย (Security Policy) | สิ่งที่เครื่องมือต้องตรวจพบ | ผลลัพธ์ใน Pipeline |
|---|---|---|
| **Enforce Non-Root** | `runAsNonRoot` ไม่ได้ถูกกำหนด หรือตั้งค่าเป็น `false` | `Block / Fail Pipeline` |
| **Immutable Root Filesystem** | `readOnlyRootFilesystem` เป็น `false` หรือไม่ได้ระบุ | `Block / Fail Pipeline` |
| **Privilege Escalation Block** | `allowPrivilegeEscalation` ถูกเปิดใช้งาน (`true`) | `Block / Fail Pipeline` |
| **Drop Dangerous Capabilities** | ไม่มีการตัดสิทธิ์ `Capabilities` หรือยังเปิดให้อัตโนมัติ | `Warning` หรือ `Block` |

### 2.2 ตัวอย่าง Workflow สแกนอัตโนมัติบน `GitHub Actions` ร่วมกับ `Checkov`

```yaml
name: Kubernetes Security Scan

on:
  pull_request:
    paths:
      - 'k8s/**'

jobs:
  security-scan:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Code
        uses: actions/checkout@v4

      - name: Run Checkov Scan
        uses: bridgecrewio/checkov-action@master
        with:
          framework: kubernetes
          directory: k8s/
          output_format: cli
          soft_fail: false # ตั้งค่าเป็น false เพื่อให้ Pipeline พัง (Fail) ทันทีหากพบ Policy Violation
```

---

## 3. การเขียน `OPA Rego Policy` และ `Unit Tests` สำหรับตรวจสอบใน CI/CD (`Conftest`)

### 3.1 ไฟล์กฎความปลอดภัย `security_policy.rego`

```rego
package kubernetes.security

# กฎที่ 1: ตรวจสอบว่า Container ต้องรันด้วย Non-Root เสมอ
deny[msg] {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]

    # เงื่อนไข: ถ้าไม่มีการกำหนด runAsNonRoot หรือตั้งค่าเป็น false ให้แจ้งเตือน
    not container.securityContext.runAsNonRoot

    msg := sprintf("Security Violation: Container '%v' ใน Deployment '%v' ต้องกำหนด securityContext.runAsNonRoot เป็น true", [container.name, input.metadata.name])
}

# กฎที่ 2: ตรวจสอบว่า Root Filesystem ต้องเป็น Read-Only
deny[msg] {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]

    # เงื่อนไข: ถ้าไม่ได้เปิดใช้ readOnlyRootFilesystem ให้แจ้งเตือน
    not container.securityContext.readOnlyRootFilesystem

    msg := sprintf("Security Violation: Container '%v' ใน Deployment '%v' ต้องเปิดใช้ securityContext.readOnlyRootFilesystem เป็น true", [container.name, input.metadata.name])
}

# กฎที่ 3: ห้ามเปิดใช้งาน Privilege Escalation
deny[msg] {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]

    # เงื่อนไข: ถ้า allowPrivilegeEscalation ถูกตั้งเป็น true ให้แจ้งเตือน
    container.securityContext.allowPrivilegeEscalation == true

    msg := sprintf("Security Violation: Container '%v' ใน Deployment '%v' ห้ามเปิดใช้ securityContext.allowPrivilegeEscalation เป็น true", [container.name, input.metadata.name])
}
```

**คำสั่งรันตรวจสอบไฟล์ YAML ใน GitHub Actions / GitLab CI ด้วย `Conftest`:**
```bash
# กรณีผ่านจะได้ Exit Code 0 | กรณีไม่ผ่านจะพ่นข้อความ msg และหยุด Pipeline ทันที
conftest test k8s/deployment.yaml --policy security_policy.rego
```

### 3.2 การเขียน Unit Test ทดสอบกฎ Rego (`security_policy_test.rego`)

เขียนไฟล์ `security_policy_test.rego` ไว้ในโฟลเดอร์เดียวกับ Policy หลัก เพื่อป้องกันทั้ง False Positive และ False Negative ก่อนนำขึ้นใช้งานจริง:

```rego
package kubernetes.security

# ทดสอบกรณีที่ 1: คอนฟิกไม่ปลอดภัย (ลืมตั้งค่า Non-Root) -> ต้องตรวจพบ (Deny)
test_deny_when_not_non_root {
    input := {
        "kind": "Deployment",
        "metadata": {"name": "vulnerable-app"},
        "spec": {
            "template": {
                "spec": {
                    "containers": [
                        {
                            "name": "app",
                            "securityContext": {
                                "runAsNonRoot": false,
                                "readOnlyRootFilesystem": true,
                                "allowPrivilegeEscalation": false
                            }
                        }
                    ]
                }
            }
        }
    }

    # ยืนยันว่าต้องมีข้อความแจ้งเตือน (deny มีค่ามากกว่า 0)
    count(deny) > 0 with input as input
}

# ทดสอบกรณีที่ 2: คอนฟิกไม่ปลอดภัย (ไม่ได้ล็อก Read-Only Root Filesystem) -> ต้องตรวจพบ (Deny)
test_deny_when_not_readonly_root {
    input := {
        "kind": "Deployment",
        "metadata": {"name": "vulnerable-app"},
        "spec": {
            "template": {
                "spec": {
                    "containers": [
                        {
                            "name": "app",
                            "securityContext": {
                                "runAsNonRoot": true,
                                "readOnlyRootFilesystem": false,
                                "allowPrivilegeEscalation": false
                            }
                        }
                    ]
                }
            }
        }
    }

    count(deny) > 0 with input as input
}

# ทดสอบกรณีที่ 3: คอนฟิกถูกต้องตามมาตรฐาน Immutable Infrastructure -> ต้องไม่บล็อก (Pass)
test_allow_secure_deployment {
    input := {
        "kind": "Deployment",
        "metadata": {"name": "secure-app"},
        "spec": {
            "template": {
                "spec": {
                    "containers": [
                        {
                            "name": "app",
                            "securityContext": {
                                "runAsNonRoot": true,
                                "readOnlyRootFilesystem": true,
                                "allowPrivilegeEscalation": false
                            }
                        }
                    ]
                }
            }
        }
    }

    # ยืนยันว่าไม่มีข้อความแจ้งเตือน (deny เป็น 0)
    count(deny) == 0 with input as input
}
```

**คำสั่งรัน Unit Test ผ่าน OPA CLI:**
```bash
opa test . -v
```

---

## 4. การบังคับใช้ Real-Time Admission Control บน Cluster ด้วย `OPA Gatekeeper`

แม้มี CI/CD Scan แล้ว ก็ยังต้องมีปราการด่านสุดท้ายบน Kubernetes API Server เพื่อบล็อกการรัน `kubectl apply` โดยตรงด้วยคอนฟิกที่ไม่ปลอดภัยแบบ Real-Time

### ขั้นตอนที่ 1: ติดตั้ง `OPA Gatekeeper` ผ่าน Helm Chart
```bash
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm repo update

helm install gatekeeper gatekeeper/gatekeeper \
  --namespace gatekeeper-system \
  --create-namespace
```

### ขั้นตอนที่ 2: สร้าง `ConstraintTemplate` (`k8ssecureddeployment-template.yaml`)
```yaml
apiVersion: templates.gatekeeper.sh/v1
kind: ConstraintTemplate
metadata:
  name: k8ssecureddeployment
spec:
  crd:
    spec:
      names:
        kind: K8sSecuredDeployment
  targets:
    - target: admission.k8s.gatekeeper.sh
      rego: |
        package k8ssecureddeployment

        # กฎ: ตรวจสอบว่า Container ทุกตัวต้องรันด้วย Non-Root
        violation[{"msg": msg}] {
          input.review.object.kind == "Deployment"
          container := input.review.object.spec.template.spec.containers[_]
          not container.securityContext.runAsNonRoot
          msg := sprintf("Gatekeeper Blocked: Container '%v' ใน Deployment '%v' ฝ่าฝืนนโยบายความปลอดภัย ต้องกำหนด securityContext.runAsNonRoot: true", [container.name, input.review.object.metadata.name])
        }

        # กฎ: ตรวจสอบว่าต้องเปิดใช้ readOnlyRootFilesystem
        violation[{"msg": msg}] {
          input.review.object.kind == "Deployment"
          container := input.review.object.spec.template.spec.containers[_]
          not container.securityContext.readOnlyRootFilesystem
          msg := sprintf("Gatekeeper Blocked: Container '%v' ใน Deployment '%v' ต้องเปิดใช้ securityContext.readOnlyRootFilesystem: true", [container.name, input.review.object.metadata.name])
        }

        # กฎ: ห้ามเปิดใช้ allowPrivilegeEscalation
        violation[{"msg": msg}] {
          input.review.object.kind == "Deployment"
          container := input.review.object.spec.template.spec.containers[_]
          container.securityContext.allowPrivilegeEscalation == true
          msg := sprintf("Gatekeeper Blocked: Container '%v' ใน Deployment '%v' ห้ามเปิดใช้ allowPrivilegeEscalation: true", [container.name, input.review.object.metadata.name])
        }
```
```bash
kubectl apply -f k8ssecureddeployment-template.yaml
```

### ขั้นตอนที่ 3: สร้าง `Constraint` และแนวทางเปลี่ยนผ่าน 3 ระยะ (`Audit` ➔ `Dry-Run` ➔ `Enforce`)

เพื่อป้องกันไม่ให้แอปพลิเคชันเดิมบน Production พังจาก False Positive ให้เปลี่ยนผ่านตาม 3 ระยะ:
1. **Phase 1 (`Audit Only`):** สแกนทรัพยากรเดิมที่มีอยู่ใน Cluster เบื้องหลัง (ตั้งความถี่ด้วย `--set auditInterval=60`):
   ```bash
   helm upgrade gatekeeper gatekeeper/gatekeeper \
     --namespace gatekeeper-system \
     --set auditInterval=60
   ```
2. **Phase 2 (`Dry-Run`):** ตั้งค่า `enforcementAction: dryrun` เพื่อจำลองตรวจจับคำสั่ง Deploy แบบ Real-Time ลง Audit Log โดยยังไม่บล็อกจริง:
   ```yaml
   apiVersion: constraints.gatekeeper.sh/v1beta1
   kind: K8sSecuredDeployment
   metadata:
     name: enforce-secure-deployment-policy
   spec:
     # โหมด Dry-Run: บันทึก Log และแจ้งเตือน แต่ไม่บล็อกการ Deploy (เมื่อพร้อมบล็อกจริงให้เปลี่ยนเป็น deny)
     enforcementAction: dryrun
     match:
       kinds:
         - apiGroups: ["apps"]
           kinds: ["Deployment"]
       excludedNamespaces:
         - kube-system
         - gatekeeper-system
   ```
   ```bash
   kubectl apply -f enforce-secure-deployment.yaml
   ```
3. **Phase 3 (`Enforce`):** เมื่อทุกทีมปรับแก้คอนฟิกครบแล้ว เปลี่ยน `enforcementAction: deny` (หรือลบบรรทัดนั้นออกเพื่อใช้ค่าเริ่มต้น `deny`) เมื่อมีคนรัน `kubectl apply -f vulnerable-deployment.yaml` ระบบ Kubernetes API Server จะปฏิเสธการ Deploy ทันที

---

## 5. คู่มือตรวจสอบ Log และแก้ไขปัญหา (`OPA Gatekeeper Troubleshooting`)

1. **ตรวจเช็กสถานะ Pod และ Controller Logs (ป้องกัน Crash / OOM):**
   ```bash
   kubectl get pods -n gatekeeper-system
   kubectl logs -n gatekeeper-system -l control-plane=controller-manager --tail=100
   ```
   - *Verification:* Pod `gatekeeper-controller-manager` และ `gatekeeper-audit` ต้องเป็น `Running`, `RESTARTS = 0` และไม่มี Error เรื่อง Rego Evaluation
2. **ตรวจสอบรายการทรัพยากรที่ละเมิดนโยบาย (`Audit Violations`):**
   ```bash
   kubectl describe k8ssecureddeployments enforce-secure-deployment-policy
   ```
   - *Verification:* ดูส่วนท้ายสุดในหัวข้อ `Status` จะแสดงรายชื่อ `Namespace`, `Kind`, `Resource` และข้อความ `Violations` ทั้งหมดใน Cluster
3. **แก้ไขปัญหา `kubectl apply` ค้าง หรือ `webhook denied the request` (`Admission Webhook Timeout`):**
   ```bash
   kubectl get validatingwebhookconfigurations gatekeeper-validating-webhook-configuration -o yaml
   kubectl get endpoints gatekeeper-webhook-service -n gatekeeper-system
   ```
   - *Verification:* ตรวจว่า `Endpoints` มี IP ของ Pod ครบถ้วนและไม่เป็น `<none>` หากค้างหรือว่างเปล่าให้สั่ง Restart Controller:
     ```bash
     kubectl rollout restart deployment gatekeeper-controller-manager -n gatekeeper-system
     ```
4. **ตรวจสอบความถูกต้องของการคอมไพล์ Rego ใน `ConstraintTemplate`:**
   ```bash
   kubectl get constrainttemplates
   kubectl describe constrainttemplate k8ssecureddeployment
   ```
   - *Verification:* คอลัมน์ `Enforced` ต้องเป็น `true` และไม่มี Error ฟ้องไวยากรณ์ Rego ผิดพลาด

> 🔗 **อ่านคู่กับคู่มือตรวจจับ Linux LPE ฝั่ง SIEM & SOAR:**
> - [[รับมือ AI สร้าง 948 Linux Kernel LPE Exploits ใน 30 ชม. - กฎตรวจจับ Splunk SPL, Sentinel KQL, SOAR & MITRE Linux]]
