---
title: "คู่มือออกแบบ API, JWT & OAuth 2.0/OIDC เชิงลึก: ป้องกัน BOLA/IDOR, Token Rotation, PKCE, Scope, state & nonce"
type: Playbook
category: "09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)"
tags:
  - api-security
  - bola
  - idor
  - jwt
  - refresh-token-rotation
  - oauth2
  - pkce
  - oidc
  - csrf
  - replay-attack
  - nodejs
updated: 2026-12-04
---

# 🔐 คู่มือออกแบบ `API`, `JWT` & `OAuth 2.0 / OIDC` เชิงลึก: ป้องกัน `BOLA/IDOR`, `Token Rotation`, `PKCE`, `Scope`, `state` & `nonce`

---

## 1. การป้องกันช่องโหว่ `BOLA / IDOR` (`Broken Object Level Authorization`) ในระดับ API

ช่องโหว่อันดับ 1 ของ OWASP API Security เกิดจากการที่ API เช็กแค่ว่าผู้ใช้ล็อกอินแล้ว (`Authentication`) แต่ลืมเช็กว่าผู้ใช้คนนั้นเป็น **"เจ้าของ"** ข้อมูลชิ้นที่ขอดูหรือไม่ (`Object-Level Authorization`):

```javascript
// ❌ โค้ดที่เปราะบางต่อ BOLA/IDOR: เปลี่ยนเลข docId ใน URL ก็แอบดูเอกสารคนอื่นได้ทันที!
app.get('/api/documents/:docId', authenticateToken, async (req, res) => {
  const doc = await db.Document.findById(req.params.docId);
  res.json(doc);
});

// ✅ โค้ดที่ปลอดภัย: ดึง userId จาก Token ที่เซิร์ฟเวอร์ถอดรหัสเอง + เช็กความเป็นเจ้าของระดับ Object + ใช้ UUID แทนเลขเรียงลำดับ
app.get('/api/documents/:docId', authenticateToken, async (req, res) => {
  const userId = req.user.id; // ห้ามรับ userId จาก Body/Query/Header ที่ฝั่ง Client แก้เองได้เด็ดขาด!
  const doc = await db.Document.findById(req.params.docId);

  if (!doc) {
    return res.status(404).json({ error: 'Document not found.' });
  }
  if (doc.ownerId !== userId && req.user.role !== 'admin') {
    return res.status(403).json({ error: 'Forbidden: You do not have permission to access this resource.' });
  }
  res.json(doc);
});
```

---

## 2. มาตรฐานการออกแบบ `JWT` & กลไก `Refresh Token Rotation + Reuse Detection`

### 2.1 กฎเหล็กการใช้งาน `JWT (Access Token)` อย่างปลอดภัย
1. **บล็อก `alg: none` และใช้กุญแจอสมมาตร (`RS256` หรือ `EdDSA`):** ให้ Auth Server ถือ Private Key เซ็นชื่อฝ่ายเดียว และให้ API Server ใช้ Public Key ตรวจลายเซ็นเท่านั้น
2. **ตรวจ Claims ครบชุด (`exp`, `iss`, `aud`, `jti`):** ตั้งอายุ Access Token ให้สั้นที่สุด (เช่น **15 นาที**) ห้ามใส่ข้อมูลความลับใน Payload (เพราะ JWT เป็นแค่ Base64 ไม่ใช่การเข้ารหัสลับ) และใช้ `jti` คู่กับ Redis Blacklist เผื่อกรณีต้องเตะออกจากระบบฉุกเฉิน
3. **ห้ามเก็บ Token ใน `localStorage` / `sessionStorage`:** เพื่อกัน XSS ดูด Token ให้ส่งผ่าน Cookie ที่ตั้งค่า **`HttpOnly=true; Secure=true; SameSite=Strict`**

### 2.2 กลไก `Refresh Token Rotation` & `Automatic Reuse Detection`
- **One-Time Use Rotation:** ทุกครั้งที่นำ Refresh Token ใบเดิมมาขอ Access Token ใหม่ เซิร์ฟเวอร์ต้องออก Refresh Token ใบใหม่ให้พร้อมทำเครื่องหมายว่าใบเก่าถูกใช้ไปแล้ว (`Consumed`) โดยเก็บเฉพาะค่า **Hash** ของ Refresh Token ไว้ในฐานข้อมูลพร้อมกำหนดทั้ง **Idle Expiration** (เช่น 7 วัน) และ **Absolute Expiration** (เช่น 30 วัน)
- **กับดักจับขโมย (`Reuse Detection`):** หากมีใครนำ Refresh Token ใบเก่าที่ถูกใช้ไปแล้วกลับมายิงซ้ำ แปลว่าเกิดการขโมย Token ขึ้นแล้ว! ระบบต้องสั่ง **Revoke ยกเลิก Token ทั้งตระกูล (`Token Family`) ทันที** เพื่อบังคับล็อกอินใหม่ทั้งผู้ใช้จริงและเตะแฮกเกอร์ออกจากระบบ

---

## 3. การป้องกันช่องโหว่ใน `OAuth 2.0` และ `OpenID Connect (OIDC)` ครบทุกจุด

### 3.1 `PKCE` (`RFC 7636`) — สกัดการดักฉก Authorization Code บน SPA, Mobile & Web
แก้ปัญหาแอปฝั่งผู้ใช้ (`Public Client`) ที่ไม่สามารถซ่อน `Client Secret` ไว้ในโค้ดได้:
1. ก่อนกดล็อกอิน แอปสร้างสตริงสุ่มลับ **`code_verifier`** เก็บไว้ใน RAM แล้วนำมาแฮชด้วย `SHA-256` เป็น **`code_challenge`** ส่งไปให้ Authorization Server จดจำไว้
2. ต่อให้มัลแวร์บนมือถือแอบดักจับ `Authorization Code` ตอน Redirect กลับมาได้ ก็ไม่สามารถนำไปแลก Access Token ได้ เพราะไม่มีค่าต้นฉบับ **`code_verifier`** มายืนยันกับเซิร์ฟเวอร์!

### 3.2 การออกแบบ `OAuth Scope` ตามหลัก `Least Privilege` (สกัด Scope Escalation)
- ใช้รูปแบบ **`[ทรัพยากร]:[การกระทำ]`** เช่น `documents:read`, `invoices:read`, `users:delete` และ **ห้ามสร้าง God Scopes (`admin:all`, `*`)**
- **ป้องกัน Scope Injection & Missing Validation:**
  1. ทำ **Scope Whitelisting** ราย `Client ID` บน Authorization Server (ส่ง Scope เกินสิทธิ์ต้องโดน `HTTP 400 Invalid Scope`)
  2. บังคับตรวจ **Method-to-Scope Mapping** ที่ API Gateway/Backend ทุกครั้ง (เช่น ถือ `users:read` แต่ยิง `DELETE /api/users` ต้องโดน `HTTP 403 Forbidden`)
  3. บังคับ **Step-up Authentication (ขอ OTP/MFA ซ้ำ)** ก่อนออก Token ที่มี Scope แตะข้อมูลอ่อนไหว

### 3.3 สรุปความต่างที่ห้ามจำสลับ: ตัวแปร `state` vs `nonce`
| พารามิเตอร์ | มาตรฐาน | ป้องกันการโจมตีใดเป็นหลัก? | กลไกการตรวจสอบ |
| :--- | :--- | :--- | :--- |
| **`state`** | `OAuth 2.0` | **Login CSRF / Account Linking Hijack** (กันถูกหลอกคลิกลิงก์ผูกบัญชีของแฮกเกอร์เข้ากับโปรไฟล์เหยื่อ) | แอปสร้างค่าสุ่มผูกไว้กับ `HttpOnly Cookie/Session` ส่งไปกับ URL ล็อกอิน แล้วเช็กว่าค่า `state` ที่สะท้อนกลับมาใน Callback URL ตรงกับเซสชันเดิมเป๊ะหรือไม่ |
| **`nonce`** | `OIDC` | **ID Token Replay Attack** (กันการดักขโมย `ID Token` เก่ามายิงซ้ำเข้าหลังบ้าน) | แอปส่งค่าสุ่ม `nonce` ไปให้ IdP ฝังลงใน **Payload (Claims) ที่ถูกเซ็นลายเซ็นกำกับไว้ใน `ID Token`** แล้วแกะตรวจว่าตรงกับคำขอล็อกอินรอบปัจจุบันจริงๆ |
