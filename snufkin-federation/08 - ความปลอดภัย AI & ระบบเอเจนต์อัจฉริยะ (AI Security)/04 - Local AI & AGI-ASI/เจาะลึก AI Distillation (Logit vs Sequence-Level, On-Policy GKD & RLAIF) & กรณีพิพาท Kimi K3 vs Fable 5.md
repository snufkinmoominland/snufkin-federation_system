---
title: "เจาะลึกสมการ AI Distillation (Logit vs Sequence-Level, On-Policy GKD & RLAIF) & นัยสำคัญเชิงนโยบาย Export Control"
type: Concept
category: "08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)"
tags:
  - knowledge-distillation
  - logit-distillation
  - on-policy-distillation
  - rlaif
  - grpo
  - ai-governance
  - export-controls
updated: 2026-12-04
---

# 🧠 เจาะลึก AI Distillation (`Logit` vs `Sequence-Level`, `On-Policy GKD` & `RLAIF`) & นัยสำคัญเชิงนโยบาย Export Control

> ทำไมคำว่า **"Distillation"** จึงมักถูกเข้าใจสับสนระหว่าง **"การกลั่นความน่าจะเป็นระดับลึกภายในโมเดล (White-Box Logit Distillation)"** กับ **"การดูดข้อความผ่าน API มาเทรนเลียนแบบสไตล์ (Black-Box Output Harvesting)"** และส่งผลกระทบโดยตรงต่อการวางสถาปัตยกรรม AI ขององค์กรอย่างไร

---

## 1. เปรียบเทียบเชิงคณิตศาสตร์: `Logit Distillation` vs `Sequence-Level Output Harvesting`

| มิติเปรียบเทียบ | Logit Distillation (White-Box แท้) | Sequence-Level Distillation (Black-Box / API Scraping) |
| :--- | :--- | :--- |
| **สิ่งที่ต้องเข้าถึง** | Weights ของโมเดลครู ($T$) หรือค่าความน่าจะเป็นดิบทั้งคลังคำศัพท์ (**Logits**) | เรียกผ่าน API ทั่วไป ได้เห็นเฉพาะคำตอบสุดท้ายที่สุ่มออกมาแล้ว ($\hat{y}_t$) |
| **ฟังก์ชันสูญเสียหลัก** | **KL Divergence** บน Softmax ที่ปรับความนุ่มนวลด้วยอุณหภูมิ ($\tau > 1$) | **Standard Cross-Entropy (SFT)** บนข้อความตัวอย่าง |
| **สิ่งที่ถ่ายทอดไปสู่ศิษย์** | **"Dark Knowledge"** — ความสัมพันธ์เชิงแนวคิดของตัวเลือกรองและการประเมินความไม่มั่นใจ (Calibration) | **รูปแบบการเขียน โทนเสียง และโครงสร้าง Markdown** (*"Imitation Trap"* — ดูฉลาดผิวเผินแต่พังในโจทย์ซับซ้อนใหม่ๆ) |
| **ทำผ่าน API ปิดได้ไหม?** | **ทำไม่ได้** เพราะผู้ให้บริการ Frontier API ปิดบัง Full Vocabulary Logprobs และซ่อน Raw CoT | ทำได้ผ่านการยิง API จำนวนมาก (ผิดสัญญา ToS แต่ไม่ใช่การขโมย Weights) |

### สมการหลักของแต่ละวิธี
1. **Logit Distillation (Hinton et al.):** ปรับความกระจายตัวด้วย $\tau > 1$ แล้วลดระยะห่าง KL Divergence คูณด้วย $\tau^2$:
   $$p_i(\tau) = \frac{\exp(z_i / \tau)}{\sum_{j=1}^{|V|} \exp(z_j / \tau)}, \qquad \mathcal{L}_{\text{logit}} = \tau^2 \sum_{t=1}^{N} D_{\text{KL}}\Big(P_T(y_t \mid y_{<t}; \tau) \;\|\; P_S(y_t \mid y_{<t}; \tau)\Big)$$
2. **Sequence-Level SFT (Kim & Rush):** โมเดลศิษย์ท่องจำเส้นทางคงที่ของครู ($\hat{Y}$) ด้วย Cross-Entropy:
   $$\mathcal{L}_{\text{seq}} = -\sum_{t=1}^{N} \log P_S(\hat{y}_t \mid \hat{y}_{<t}, X)$$
   *จุดอ่อนสำคัญคือ **Exposure Bias (Off-Policy Flaw)**:* ตอนใช้งานจริง ทันทีที่โมเดลศิษย์เผลอเลือกคำผิดเพี้ยนไปเพียงก้าวเดียว มันจะหลุดเข้าสู่สภาวะที่ไม่เคยเห็นตอนเทรนและพังทบต้นทันที

---

## 2. ยุคใหม่ของ Post-Training: `On-Policy Distillation (GKD)` & `RLAIF (GRPO / PPO / DPO)`

เพื่อแก้ปัญหา Exposure Bias ไปป์ไลน์ยุคใหม่จึงพลิกให้ **โมเดลศิษย์เป็นคนลองสร้างคำตอบเอง (`Student Rollout`)** แล้วให้ครูหรือระบบให้รางวัลคอยแก้ทาง:

1. **On-Policy Distillation (`Generalized Knowledge Distillation - GKD`):**
   - ศิษย์สุ่มประโยคของตัวเอง $Y_S \sim P_S(\cdot \mid X)$ แล้วส่งให้โมเดลครูตรวจทุกตำแหน่งคำตามเส้นทางที่ศิษย์เดินจริง เพื่อสอน **"วิธีกู้คืนตัวเองเมื่อก้าวพลาด" (Error-Recovery)**:
     $$\mathcal{L}_{\text{on-policy}} = \mathbb{E}_{Y_S \sim P_S(\cdot \mid X)} \left[ \sum_{t=1}^{N} D_{\text{KL}}\Big(P_T(y_t \mid y^S_{<t}, X) \;\|\; P_S(y_t \mid y^S_{<t}, X)\Big) \right]$$
2. **RLAIF (`Reinforcement Learning from AI Feedback` — GRPO / PPO / DPO):**
   - ไม่ต้องเข้าถึง Logits ของครู เพียงให้ศิษย์สุ่มหลายคำตอบ $(Y_1, \dots, Y_k)$ แล้วใช้ **AI Judge / Verifiable Reward Model ($R_\phi$)** ให้คะแนน (รวมถึงลงโทษอาการตอบมั่วด้วย **Negative Signal**):
     $$\max_{P_S} \; \mathbb{E}_{X, Y \sim P_S}\big[R_\phi(X, Y)\big] - \beta \, D_{\text{KL}}\Big(P_S(Y \mid X) \;\|\; P_{\text{ref}}(Y \mid X)\Big)$$

---

## 3. บทเรียนเชิงกฎหมาย ToS, กฎควบคุมการส่งออก (`Export Controls`) & ความเสี่ยงองค์กร

จากกรณีพิพาทด้านการกลั่นโมเดลระหว่างค่าย Frontier สหรัฐฯ กับโมเดล Open-Weight (เช่น กรณี Kimi K3 vs Claude Fable 5):
1. **ช่องว่างลิขสิทธิ์ (Copyright Vacuum):** ภายใต้หลักกฎหมายสหรัฐฯ ข้อความที่สร้างโดย AI ล้วนๆ ไม่มีผู้สร้างสรรค์ที่เป็นมนุษย์จึงจดลิขสิทธิ์ได้ยาก ทำให้ผู้ให้บริการหันไปใช้มาตรการทางเทคนิคแทน (ตัดทอน Raw CoT, ปิด Logprobs และใช้ตัวตรวจจับพฤติกรรมบอท Sybil)
2. **ความเสี่ยง API ถูกสั่งระงับฉุกเฉิน (`Sovereign Availability Risk`):** การที่หน่วยงานรัฐสามารถใช้คำสั่งควบคุมการส่งออกระดับบริการคลาวด์ (เช่น จดหมายแจ้งเตือนฉุกเฉิน `EAR § 744.22(b)`) สั่งระงับการเข้าถึง Frontier API ชั่วคราวจากความกังวลด้านช่องโหว่ไซเบอร์ แปลว่า **องค์กรที่ผูกโค้ดตายตัวไว้กับผู้ให้บริการคลาวด์รายเดียวมีความเสี่ยงระบบสะดุดทันที**!

🔗 **แนวทางออกแบบสถาปัตยกรรมองค์กรเพื่อป้องกันความเสี่ยงนี้:** [[สถาปัตยกรรม Enterprise AI & MCP Gateway (LiteLLM Proxy) - Multi-Model Failover, Sovereign VPC & Guardrails]]
