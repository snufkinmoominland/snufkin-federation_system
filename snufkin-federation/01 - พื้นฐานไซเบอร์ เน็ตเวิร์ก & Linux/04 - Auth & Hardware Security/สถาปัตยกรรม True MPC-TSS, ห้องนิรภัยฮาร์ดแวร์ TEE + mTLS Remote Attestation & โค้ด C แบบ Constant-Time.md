---
title: "สถาปัตยกรรม True MPC-TSS, ห้องนิรภัยฮาร์ดแวร์ TEE + mTLS Remote Attestation & การเขียนโค้ด C แบบ Constant-Time"
type: Concept
category: "01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux"
tags:
  - mpc
  - tss
  - tee
  - intel-sgx
  - amd-sev
  - nitro-enclaves
  - mtls
  - remote-attestation
  - side-channel-attack
  - constant-time
  - c-programming
updated: 2026-12-04
---

# 🏛️ สถาปัตยกรรม `True MPC-TSS`, ห้องนิรภัยฮาร์ดแวร์ `TEE + mTLS Remote Attestation` & การเขียนโค้ด C แบบ `Constant-Time`

บทเรียนเชิงสถาปัตยกรรมจากเหตุการณ์ `Web3Auth` ชี้ให้เห็นว่าการออกแบบระบบจัดการกุญแจและระบบการเงินระดับสูงต้องปกป้องข้อมูลแม้ในจังหวะที่กำลังประมวลผลอยู่ใน RAM (**Data in Use**) และขจัด **Single Point of Failure (SPOF)** อย่างเด็ดขาด

---

## 1. สถาปัตยกรรม `True MPC / TSS` (ไร้การประกอบร่าง Private Key ในหน่วยความจำ)

1. **Zero Key Reconstruction:** ต่างจากระบบรุ่นเก่าที่ดึง Key Shares มารวมเป็น Private Key ชั่วคราวใน RAM (ซึ่งเสี่ยงถูก Memory Dump) ระบบ **True Multi-Party Computation (`MPC`) / Threshold Signature Scheme (`TSS`)** จะให้แต่ละโหนดคำนวณ Partial Signature ของตนเอง แล้วนำผลลัพธ์ทางคณิตศาสตร์มารวมเป็นลายเซ็นที่ถูกต้อง **โดยที่ Private Key ตัวเต็มไม่เคยถูกสร้างขึ้นมาในระบบเลย (`Never Reconstructed`)**
2. **Decentralized Quorum (2-of-3 ที่ผู้ให้บริการไม่มีอำนาจเบ็ดเสร็จ):**
   - **Share 1:** อยู่ใน `Secure Enclave` / `Keychain` บนอุปกรณ์ผู้ใช้
   - **Share 2:** เข้ารหัสเก็บไว้ใน Cloud Storage ส่วนตัวของผู้ใช้
   - **Share 3:** อยู่ที่โหนดของผู้ให้บริการ TSS *(หากโหนดผู้ให้บริการถูกเจาะ แฮกเกอร์ก็ยังขาด Share ฝั่งผู้ใช้ จึงโอนสินทรัพย์ไม่ได้)*
3. **Transaction-Bound OAuth Tokens & OPA Policy Engine:** ผูก OAuth Token เข้ากับ **Hash ของธุรกรรมที่จะเซ็นเท่านั้น** ร่วมกับการสื่อสารระหว่างโหนดผ่าน `mTLS` และตรวจบริบทความเสี่ยงด้วย `Open Policy Agent (OPA)`

---

## 2. การผสาน `TEE` เข้ากับ `Inside-Enclave mTLS` & กระบวนการ `Remote Attestation` 5 ขั้นตอน

**Trusted Execution Environment (`TEE` เช่น Intel SGX, AMD SEV, AWS Nitro Enclaves)** แบ่งพื้นที่ใน CPU และ RAM เป็นห้องนิรภัยเข้ารหัสระดับฮาร์ดแวร์ที่แม้แต่ **Root บน Host OS หรือ Hypervisor ก็แอบอ่านไม่ได้**:

- **กฎเหล็ก Inside-Enclave mTLS Termination:** ห้ามให้ TLS ไปถอดรหัสจบแค่ที่ Load Balancer (เช่น Nginx) หรือ Host OS เด็ดขาด! ต้องย้ายจุดรับ `mTLS` เข้าไปรัน **ข้างใน TEE Enclave** เพื่อให้ข้อมูลวิ่งเป็น Ciphertext ทะลุผ่าน OS เข้าไปถอดรหัสใน CPU โดยตรง

```mermaid
sequenceDiagram
    participant Client as Client / Relying Party
    participant Host as Untrusted Host OS
    participant Enclave as CPU TEE Enclave + Silicon Key
    Enclave->>Enclave: 1. Initial Measurement (วัดค่า Hash โค้ด เช่น MRENCLAVE)
    Enclave->>Enclave: 2. สร้างคู่กุญแจชั่วคราว (Public/Private Key) ใน RAM เข้ารหัส
    Enclave->>Enclave: 3. เซ็น Attestation Quote ด้วย Silicon Attestation Key ของชิป
    Enclave->>Host: 4. ส่งออก Attestation Report (Hash + Enclave PubKey + Signature)
    Host->>Client: ส่งต่อ Report ข้ามเครือข่าย
    Client->>Client: 5. ตรวจใบรับรองกับ Hardware CA (Intel/AMD/AWS) & เทียบ Expected Hash
    Client->>Enclave: เริ่มสร้าง Attestation-Bound mTLS Tunnel ตรงเข้าสู่ Enclave!
```

---

## 3. การป้องกัน `Side-Channel Attacks (SCA)` ด้วย `Constant-Time C Programming`

แม้ข้อมูลจะอยู่ใน TEE แต่ CPU ยังแชร์ Cache (`L1/L2/L3`) และวงจรไฟฟ้าร่วมกัน แฮกเกอร์จึงอาจใช้ **Cache Timing Attack (`Prime+Probe`, `Flush+Reload`)** หรือช่องโหว่ Speculative Execution (`Spectre`, `L1TF`) จับเวลาความต่างระดับนาโนวินาทีเพื่อเดาบิตของกุญแจลับ

### 3.1 เปรียบเทียบโค้ด C ที่มีช่องโหว่ Early Exit vs โค้ดแบบ Constant-Time
```c
#include <stdint.h>
#include <stdbool.h>
#include <stddef.h>

// ❌ มีช่องโหว่ Timing Leak: ทันทีที่เจอบิตแรกไม่ตรง ฟังก์ชันจะกระโดดออก (Early Exit) ทันที!
bool insecure_compare(const uint8_t *secret, const uint8_t *input, size_t length) {
    for (size_t i = 0; i < length; i++) {
        if (secret[i] != input[i]) {
            return false;
        }
    }
    return true;
}

// ✅ ปลอดภัย (Constant-Time + Compiler Barrier): วิ่งครบทุกบิตเสมอและไม่มี Instruction Branching ตามค่าลับ
__attribute__((optimize("O0")))
int secure_compare(const uint8_t *secret, const uint8_t *input, size_t length) {
    uint8_t result = 0;

    for (size_t i = 0; i < length; i++) {
        // XOR (^) ได้ 0 เมื่อบิตตรงกัน และใช้ OR (|) สะสมความต่างโดยไม่ใช้ if-else
        result |= secret[i] ^ input[i];

        // Inline Assembly Barrier ป้องกันไม่ให้ Compiler (-O2/-O3) แอบแปลงกลับเป็น Early Exit!
        __asm__ volatile("" : "+g" (result) : : "memory");
    }

    // คืนค่า 1 เมื่อ result == 0 และคืนค่า 0 เมื่อเป็นค่าอื่น โดยไม่เกิด Conditional Jump
    return (1 & ((result - 1) >> 8));
}
```

### 3.2 วิธีตรวจสอบไบนารีด้วย `objdump` ว่า Compiler ไม่ได้แอบสร้าง `Early Exit`
```bash
# คอมไพล์ด้วยระดับ Optimization จริงบน Production แล้วถอดรหัสดูชุดคำสั่ง x86 Assembly
gcc -O2 -c crypto_utils.c -o crypto_utils.o
objdump -d crypto_utils.o | grep -A 20 "<secure_compare>:"
```
- **จุดสังเกตใน Assembly:** ภายในลูปเปรียบเทียบข้อมูลลับ **ต้องไม่มีคำสั่งกระโดดตามเงื่อนไข (`je`, `jne`, `jz`, `jnz`) ที่หนีออกจากฟังก์ชันกลางคัน** (จะมีได้เฉพาะคำสั่งวนลูปเช็กจำนวนรอบ `cmp %rdx,%rax` เท่านั้น)
- **การตั้งค่าระดับ Infrastructure เสริม:** ปิด **Hyper-Threading (`SMT`)** ใน BIOS, ทำ **CPU Core Pinning** แยกคอร์ให้ TEE แบบ Exclusive และอัปเดต **CPU Microcode** ใน CI/CD Image เสมอ
