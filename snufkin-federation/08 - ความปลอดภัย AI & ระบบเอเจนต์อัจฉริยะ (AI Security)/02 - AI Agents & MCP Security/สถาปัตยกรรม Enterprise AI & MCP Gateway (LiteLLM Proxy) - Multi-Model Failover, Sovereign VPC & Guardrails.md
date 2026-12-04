---
title: "สถาปัตยกรรมอ้างอิง Enterprise AI & MCP Gateway (LiteLLM Proxy): Multi-Model Failover, Sovereign VPC & Guardrails"
type: Playbook
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - ai-gateway
  - litellm
  - mcp-security
  - multi-model-routing
  - sovereign-ai
  - guardrails
  - presidio
  - devsecops
updated: 2026-12-04
---

# 🏛️ สถาปัตยกรรมอ้างอิง Enterprise AI & MCP Gateway (`LiteLLM Proxy`): Multi-Model Failover, Sovereign VPC & Guardrails

> 🔗 **เชื่อมโยงที่มาเชิงนโยบายและความเสี่ยง Vendor Lock-in:** [[เจาะลึก AI Distillation (Logit vs Sequence-Level, On-Policy GKD & RLAIF) & กรณีพิพาท Kimi K3 vs Fable 5]]

หลักการออกแบบระบบ AI ระดับองค์กรที่ทนทานต่อการล่ม การถูกระงับบริการข้ามเขตอำนาจศาล และป้องกันข้อมูลรั่วไหล คือ **"มองตัวโมเดลเป็นชิ้นส่วนที่ถอดเปลี่ยนได้ตลอดเวลา (Replaceable Component) แต่เก็บชั้นควบคุม สิทธิ์เครื่องมือ MCP และข้อมูลบริบทไว้ในมือองค์กร 100%"**

---

## 1. โครงสร้าง 5 ชั้นของ Enterprise AI & MCP Gateway

1. **Layer A — Ingress & Identity Normalization:** แอปพลิเคชันภายในห้ามเรียก SDK ของค่ายใดโดยตรง แต่คุยผ่าน Schema กลางโดยยืนยันตัวตนด้วย **OIDC / OAuth2 JWT** (ซ่อน API Keys จริงไว้ใน Vault หลังบ้านทั้งหมด)
2. **Layer B — Policy, Guardrails & Provenance Isolation:**
   - สแกนและปิดบังข้อมูลส่วนบุคคล/คีย์ลับขาออกด้วย **Presidio PII Masking** พร้อมแนบ Header บังคับ **`Zero Data Retention (ZDR)`**
   - ติดป้ายกำกับ **`provenance_tag`** แยก Log การใช้งานออกจากไปป์ไลน์เทรนโมเดลภายในอย่างเด็ดขาด เพื่อไม่ให้ละเมิด ToS ของผู้ให้บริการภายนอก
3. **Layer C — Multi-Model Router & Sovereign Failover:** ตั้ง **Circuit Breaker** บน Redis หากคลาวด์หลักเกิด `429`/`5xx` หรือถูกบล็อก ให้สลับอัตโนมัติในระดับมิลลิวินาทีไปยังคลาวด์สำรองต่างภูมิภาค และมีด่านสุดท้ายเป็น **Self-Hosted Open-Weight Model (`vLLM`) ใน Private VPC ขององค์กรเอง** (พร้อมซ้อม Warm Failover แบ่งทราฟฟิกจริง 1–5% ไปรันเสมอ)
4. **Layer D — MCP Gateway & Fail-Closed Tool Governance:** ทำหน้าที่เป็น Reverse Proxy คั่นหน้าทุก **MCP Server** กรองรายการเครื่องมือ (`tools/list`) ตามสิทธิ์ RBAC ของผู้ใช้แต่ละคน แบ่งระดับความเสี่ยง (`read`, `reversible-write`, `destructive`, `financial`) และบังคับ **Human-in-the-Loop (HITL)** สำหรับคำสั่งการเงินหรือคำสั่งลบข้อมูล
5. **Layer E — Streaming-Safe Observability:** ส่งสถิติและ Audit Log แบบ Asynchronous ออกทาง OpenTelemetry / Prometheus โดยบวก Latency ไม่เกิน ~5 ms

---

## 2. ไฟล์ตั้งค่าระดับ Production สำหรับ `LiteLLM Proxy` (`config.yaml`)

```yaml
general_settings:
  master_key: os.environ/LITELLM_MASTER_KEY
  database_url: os.environ/DATABASE_URL
  store_model_in_db: true
  supported_db_objects: ["mcp"]
  redis_host: os.environ/REDIS_HOST
  redis_port: 6379
  redis_password: os.environ/REDIS_PASSWORD
  enable_jwt_auth: true
  enforce_user_param: true

# 1. Logical Model Aliases & Jurisdiction-Tiered Deployments
model_list:
  - model_name: tier-1-reasoning
    litellm_params:
      model: anthropic/claude-fable-5
      api_key: os.environ/ANTHROPIC_US_API_KEY
      extra_headers:
        X-Zero-Data-Retention: "true"
      rpm: 600
      tpm: 1000000
      timeout: 30
    model_info:
      id: "us-anthropic-fable-5"
      jurisdiction: "US"
      data_classification: ["public", "internal"]
      provenance_tag: "external-commercial-restricted"

  - model_name: eu-sovereign-reasoning
    litellm_params:
      model: azure/gpt-6-1-sol-eu
      api_base: https://eu-central-sovereign.openai.azure.com/
      api_key: os.environ/AZURE_EU_API_KEY
      api_version: "2026-05-01"
      timeout: 30
    model_info:
      id: "eu-azure-gpt-6-1-sol"
      jurisdiction: "EU"
      data_classification: ["public", "internal", "gdpr-restricted"]
      provenance_tag: "external-commercial-restricted"

  # Sovereign Fallback รันภายใน Private VPC ขององค์กรเอง ปลอดภัยจากการถูกตัด API ภายนอก 100%
  - model_name: vpc-sovereign-fallback
    litellm_params:
      model: hosted_vllm/kimi-k3-instruct-fp8
      api_base: http://vllm-kimi-k3.ai-inference.svc.cluster.local:8000/v1
      api_key: os.environ/INTERNAL_VLLM_TOKEN
      timeout: 45
    model_info:
      id: "vpc-vllm-kimi-k3"
      jurisdiction: "SOVEREIGN"
      data_classification: ["public", "internal", "gdpr-restricted", "confidential"]
      provenance_tag: "self-hosted-open-weight"

# 2. Circuit Breakers & Ordered Failover Chains
router_settings:
  routing_strategy: "latency-based-routing"
  num_retries: 2
  retry_after: 1
  allowed_fails: 3
  cooldown_time: 60
  enable_tag_filtering: true
  fallbacks:
    - tier-1-reasoning: ["eu-sovereign-reasoning", "vpc-sovereign-fallback"]
    - eu-sovereign-reasoning: ["vpc-sovereign-fallback"]
  context_window_fallbacks:
    - tier-1-reasoning: ["vpc-sovereign-fallback"]

# 3. MCP Gateway & Fail-Closed Tool Governance
mcp_servers:
  internal_docs_mcp:
    server_id: "mcp-internal-docs-v1"
    alias: "docs"
    url: "https://mcp-docs.internal.corp/mcp"
    transport: "http"
    allow_all_keys: true
    auth_type: "oauth2"
    oauth2_flow: "client_credentials"
    mcp_info:
      risk_tier: "read"
      require_hitl_approval: false

  prod_billing_mcp:
    server_id: "mcp-prod-billing-v1"
    alias: "billing"
    url: "https://mcp-billing.internal.corp/mcp"
    transport: "http"
    allow_all_keys: false # Fail-closed: ต้องได้รับสิทธิ์รายทีมชัดเจนเท่านั้น
    auth_type: "oauth2"
    oauth2_flow: "authorization_code"
    mcp_info:
      risk_tier: "financial"
      require_hitl_approval: true
      allowed_tools: ["get_invoice", "draft_credit_memo"]
      blocked_tools: ["execute_wire_transfer", "drop_ledger_table"]

# 4. Inline PII / Secret Redaction & Privacy Isolation
litellm_settings:
  drop_params: true
  turn_off_message_logging: true
  success_callback: ["otel", "prometheus"]
  failure_callback: ["otel", "prometheus"]
  guardrails:
    - guardrail_name: "presidio-pii-masking"
      litellm_params:
        guardrail: presidio
        mode: "pre_call"
        default_on: true
        pii_entities_config:
          CREDIT_CARD: "BLOCK"
          API_KEY: "BLOCK"
          EMAIL_ADDRESS: "MASK"
          PERSON: "MASK"
```
