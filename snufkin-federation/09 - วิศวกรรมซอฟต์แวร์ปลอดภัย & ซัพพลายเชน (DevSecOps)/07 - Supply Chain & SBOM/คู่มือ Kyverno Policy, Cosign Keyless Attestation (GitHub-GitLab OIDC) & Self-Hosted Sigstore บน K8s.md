---
title: "คู่มือ Kyverno Policy, Cosign Keyless Attestation (GitHub/GitLab OIDC) & Self-Hosted Sigstore บน Kubernetes"
type: Playbook
category: "09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)"
tags:
  - kyverno
  - cosign
  - sigstore
  - keyless-signing
  - oidc
  - github-actions
  - gitlab-ci
  - kubernetes
  - supply-chain-security
updated: 2026-12-04
---

# 🔐 คู่มือ Kyverno Policy, Cosign Keyless Attestation (GitHub & GitLab OIDC) & Self-Hosted Sigstore บน Kubernetes

> 🔗 **เชื่อมโยงกรณีศึกษาช่องโหว่ต้นเรื่อง:** [[CVE-2026-114938 (Java4Shell) - ช่องโหว่ OpenJDK AVX-512 Base64 RCE, Bash-Ansible Audit & K8s Mitigation]]

สถาปัตยกรรม **Kubernetes Admission Control + Container Supply Chain Security** ระดับองค์กร ครอบคลุมตั้งแต่การฉีด Flag อัตโนมัติด้วย **Kyverno Mutating Policy**, การลงนามแนบผลสแกนช่องโหว่แบบไร้กุญแจ (**Cosign Keyless Signing + Trivy Vulnerability Attestation**) ทั้งบน **GitHub Actions OIDC** และ **GitLab CI OIDC**, ไปจนถึงการตั้ง **Self-Hosted Sigstore Stack (`Fulcio`, `Rekor`, `CT Log`, `Trillian`, `TUF`)** ภายในองค์กร

---

## 1. Kyverno Mutating Policy: ต่อท้าย `-XX:-UseBASE64Intrinsics` โดยไม่เขียนทับค่าเดิม

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: inject-java4shell-mitigation
spec:
  autogenControllers: all
  mutateExistingOnPolicyUpdate: false
  rules:
    - name: append-jvm-flag-to-containers
      match:
        any:
          - resources:
              kinds: [Pod]
      exclude:
        any:
          - resources:
              namespaces: [kube-system, kyverno]
      mutate:
        foreach:
          - list: "request.object.spec.containers"
            preconditions:
              all:
                - key: "{{ contains(element.env[?name=='JAVA_TOOL_OPTIONS'].value | [0] || '', '-XX:-UseBASE64Intrinsics') }}"
                  operator: Equals
                  value: false
                - key: "{{ length(element.env[?name=='JAVA_TOOL_OPTIONS' && valueFrom != null]) }}"
                  operator: Equals
                  value: 0
            patchStrategicMerge:
              spec:
                containers:
                  - name: "{{ element.name }}"
                    env:
                      - name: JAVA_TOOL_OPTIONS
                        value: "{{ trim(join(' ', [element.env[?name=='JAVA_TOOL_OPTIONS'].value | [0] || '', '-XX:-UseBASE64Intrinsics'])) }}"
```

---

## 2. Keyless Signing & Vulnerability Attestation บน GitHub Actions OIDC + GitLab CI OIDC

อ้างอิง Container Image ผ่านค่า **Immutable Digest (`@sha256:...`)** เสมอเพื่อกันการสับเปลี่ยน Tag ภายหลัง:

### 2.1 GitHub Actions Workflow (`permissions: id-token: write`)
```yaml
name: Build, Scan, and Keyless Attest
on:
  push:
    branches: [ main ]

jobs:
  build-scan-attest:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
      id-token: write # จำเป็นสำหรับขอ GitHub OIDC Token ไปแลกใบรับรองชั่วคราวกับ Fulcio
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/login-action@v3
        with:
          registry: registry.example.com
          username: ${{ secrets.REGISTRY_USERNAME }}
          password: ${{ secrets.REGISTRY_PASSWORD }}
      - id: build
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: registry.example.com/billing-service:${{ github.sha }}
      - uses: aquasecurity/setup-trivy@v0.2.0
      - uses: sigstore/cosign-installer@v3.7.0
      - name: Scan & Keyless Attest (Fail-Fast if CVE-2026-114938 Found)
        env:
          IMAGE_DIGEST: registry.example.com/billing-service@${{ steps.build.outputs.digest }}
        run: |
          trivy image --format cosign-vuln --output vuln-report.json "$IMAGE_DIGEST"
          if jq -e '.scanner.result.Results[]?.Vulnerabilities[]? | select(.VulnerabilityID == "CVE-2026-114938")' vuln-report.json >/dev/null; then
            echo "CRITICAL: พบช่องโหว่ CVE-2026-114938 ยกเลิกการออกใบรับรอง!"
            exit 1
          fi
          cosign sign --yes "$IMAGE_DIGEST"
          cosign attest --yes --type vuln --predicate vuln-report.json "$IMAGE_DIGEST"
```

### 2.2 GitLab CI Pipeline (`id_tokens: SIGSTORE_ID_TOKEN: aud: sigstore`)
```yaml
scan-and-attest-keyless:
  stage: scan-and-attest
  image: alpine:3.20
  needs:
    - job: build-image
      artifacts: true
  id_tokens:
    SIGSTORE_ID_TOKEN:
      aud: sigstore
  script:
    - apk add --no-cache curl jq cosign
    - curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin
    - cosign login -u "$CI_REGISTRY_USER" -p "$CI_REGISTRY_PASSWORD" "$CI_REGISTRY"
    - trivy image --format cosign-vuln --output vuln-report.json "$IMAGE_WITH_DIGEST"
    - |
      if jq -e '.scanner.result.Results[]?.Vulnerabilities[]? | select(.VulnerabilityID == "CVE-2026-114938")' vuln-report.json >/dev/null; then
        echo "CRITICAL: พบช่องโหว่ CVE-2026-114938 ยกเลิกการลงนาม!"
        exit 1
      fi
    - cosign sign --yes "$IMAGE_WITH_DIGEST"
    - cosign attest --yes --type vuln --predicate vuln-report.json "$IMAGE_WITH_DIGEST"
```

### 2.3 Kyverno `verifyImages` Policy ตรวจลายเซ็น OIDC และบล็อกช่องโหว่
> ⚠️ **กฎเหล็กด้านความปลอดภัย OIDC:**
> 1. **ห้ามระบุแค่ `issuer` โดยไม่ล็อก `subject` / `subjectRegExp` เด็ดขาด!** มิฉะนั้น Repo ของใครก็ได้บน GitHub/GitLab จะสร้าง Image ผ่านด่านเข้าคลัสเตอร์ของคุณได้
> 2. **จุดพิเศษของ GitLab OIDC (`//`):** Claim `ci_config_ref_uri` ของ GitLab จะคั่นชื่อโปรเจกต์กับพาธไฟล์ด้วย **เครื่องหมายทับสองตัว (`//`) เสมอ** เช่น `https://gitlab.com/<GROUP>/<PROJECT>//.gitlab-ci.yml@refs/heads/main` (หากใส่ `/` ตัวเดียวจะตรวจตกทันที!)

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: verify-keyless-oidc-and-block-java4shell
spec:
  validationFailureAction: Enforce
  background: false
  rules:
    - name: verify-oidc-attestation
      match:
        any:
          - resources:
              kinds: [Pod]
      verifyImages:
        - imageReferences:
            - "registry.example.com/*"
          attestors:
            - entries:
                - keyless:
                    issuer: "https://token.actions.githubusercontent.com"
                    subjectRegExp: "^https://github\\.com/<ORG_NAME>/[^/]+/\\.github/workflows/build-scan-attest-keyless\\.yml@refs/heads/main$"
                    rekor:
                      url: https://rekor.sigstore.dev
          attestations:
            - type: https://cosign.sigstore.dev/attestation/vuln/v1
              conditions:
                - all:
                    - key: "{{ contains(scanner.result.Results[].Vulnerabilities[].VulnerabilityID || `[]`, 'CVE-2026-114938') }}"
                      operator: Equals
                      value: false
```

---

## 3. การตั้ง Self-Hosted Sigstore Stack ภายในองค์กรด้วย Helm (`sigstore/scaffold`)

สำหรับองค์กรที่ไม่ต้องการให้ชื่อ Repository และ Digest ไปปรากฏบน Public Rekor (`rekor.sigstore.dev`) สามารถติดตั้ง 5 บริการหลักภายในคลัสเตอร์ Kubernetes ของตนเอง:
1. **`TUF` (`tuf.sigstore.internal.corp`):** ศูนย์กระจาย Root of Trust เก็บ Public Keys และ Root CA
2. **`Fulcio` (`fulcio.sigstore.internal.corp`):** Internal Root CA ตรวจ OIDC JWT Token แล้วออกใบรับรอง X.509 อายุสั้น (~10 นาที)
3. **`CT Log`:** Certificate Transparency Log สร้าง Signed Certificate Timestamp (SCT)
4. **`Rekor` (`rekor.sigstore.internal.corp`) + `Redis`:** เก็บ Metadata ของลายเซ็นและ Vulnerability Attestation
5. **`Trillian` + `MySQL`:** ฐานข้อมูลโครงสร้าง **Merkle Tree แบบ Append-Only** อยู่เบื้องหลังทั้ง `CT Log` และ `Rekor` *(ต้องตั้ง Backup ฐานข้อมูล MySQL เสมอ)*

```bash
# 1. ติดตั้งผ่าน Umbrella Helm Chart
helm repo add sigstore https://sigstore.github.io/helm-charts
helm repo update
helm upgrade --install sigstore-scaffold sigstore/scaffold \
  --namespace sigstore-system --create-namespace \
  --values values-sigstore.yaml --wait --timeout 10m

# 2. ฝั่ง CI/CD Pipeline: ชี้ Cosign มายัง TUF ภายในองค์กรก่อนสั่ง sign / attest
curl -fsSL https://tuf.sigstore.internal.corp/root.json -o root.json
cosign initialize --mirror=https://tuf.sigstore.internal.corp --root=root.json
cosign sign --yes "$IMAGE_WITH_DIGEST"
cosign attest --yes --type vuln --predicate vuln-report.json "$IMAGE_WITH_DIGEST"
```
