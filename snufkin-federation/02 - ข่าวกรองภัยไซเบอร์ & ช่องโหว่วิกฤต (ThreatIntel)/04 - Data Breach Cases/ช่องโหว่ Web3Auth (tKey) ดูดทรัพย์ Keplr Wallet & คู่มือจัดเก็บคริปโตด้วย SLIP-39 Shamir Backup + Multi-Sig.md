---
title: "ช่องโหว่ Web3Auth (tKey) ดูดทรัพย์ Keplr Wallet & คู่มือจัดเก็บคริปโตขั้นสูงด้วย SLIP-39 Shamir Backup + Multi-Sig"
type: ThreatIntel
category: "02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)"
tags:
  - web3auth
  - keplr-wallet
  - threshold-key-management
  - oauth-bypass
  - hardware-wallet
  - slip-39
  - shamir-backup
  - multi-sig
  - web3-security
updated: 2026-12-04
---

# 🔐 ช่องโหว่ `Web3Auth` (`tKey`) ดูดทรัพย์ `Keplr Wallet` & คู่มือจัดเก็บคริปโตขั้นสูงด้วย `SLIP-39 Shamir Backup` + `Multi-Sig`

> **แหล่งอ้างอิง:** รายงานข่าวกรอง *The Hacker News — "Web3Auth Flaw Exploited to Steal Keplr Wallet Cryptocurrency"* กรณีช่องโหว่ใน Infrastructure ของ **Web3Auth** ที่เปิดทางให้ผู้โจมตีขโมย Key Shares ไปประกอบร่างเป็น Private Key ของผู้ใช้ **Keplr Wallet** (บนเครือข่าย Cosmos) ที่สร้างกระเป๋าผ่าน **Google / Apple Social Login**

---

## 1. กลไก `tKey` (2-of-3 Shares) และจุดตายของ Social Login บน Web3

ระบบ **Threshold Key Management (`tKey`)** ของ Web3Auth แบ่ง Private Key ออกเป็น 3 ชิ้นส่วน (ต้องใช้ 2 ใน 3 เพื่อประกอบกุญแจ):
1. **Device Share:** เก็บในอุปกรณ์ของผู้ใช้
2. **Social Login Share:** ดูแลโดยเครือข่าย **Web3Auth Oracle Nodes** (ตั้งเงื่อนไขให้ปล่อย Share เมื่อตรวจสอบ OAuth Token จาก Google/Apple ผ่าน)
3. **Recovery Share:** ส่วนสำรองฉุกเฉิน

- **สาเหตุการถูกดูดทรัพย์:** ผู้โจมตีค้นพบช่องโหว่ **Authentication / OAuth Verification Bypass** บน Node Infrastructure ทำให้ส่งคำขอเบิก Key Shares ออกมาประกอบร่าง (`Reconstruct`) เป็น Private Key ตัวเต็มและเซ็นโอนเหรียญออกไปได้ทันทีโดยไม่สามารถย้อนกลับธุรกรรมบนบล็อกเชนได้ (`Irreversible`)
- **กลุ่มที่รอดปลอดภัย 100%:** ผู้ใช้ที่สร้างกระเป๋าด้วย **Recovery Phrase (Seed Phrase 12–24 คำ)** โดยตรง หรือใช้ **Hardware Wallet** เนื่องจากกุญแจไม่เคยผ่านเซิร์ฟเวอร์ของ Web3Auth
- **มาตรการเร่งด่วนสำหรับผู้ใช้ Social Login:** ต้องสร้าง Wallet ใบใหม่ด้วย Seed Phrase / Hardware Wallet แล้ว **อพยพโอนสินทรัพย์ทั้งหมดออกจากกระเป๋าเดิมทันที (`Immediate Migration`)**

---

## 2. แนวทางปฏิบัติระดับมาตรฐานทองคำสำหรับผู้ถือครองสินทรัพย์ดิจิทัล

### 2.1 การแบ่งชั้นกระเป๋าเงิน (`Wallet Segregation`: Hot vs Cold Wallet)
| คุณสมบัติ | 🔥 Hot Wallet (ออนไลน์ตลอดเวลา) | 🧊 Cold Wallet / Hardware Wallet (ออฟไลน์ 100%) |
| :--- | :--- | :--- |
| **ตัวอย่าง** | MetaMask, Trust Wallet, Keplr (Extension/App) | **Trezor** (Safe 3/5), **Keystone 3 Pro**, Ledger, Coldcard |
| **จุดเด่น / ข้อจำกัด** | สะดวก เชื่อมต่อ DApps ไว แต่เสี่ยงต่อมัลแวร์/ฟิชชิ่ง/Third-party | Private Key อยู่ในชิปนิรภัย ต้องกดปุ่มยืนยันบนตัวเครื่องเสมอ |
| **การใช้งานที่แนะนำ** | ใช้เป็น **"กระเป๋าเงินทอน"** เก็บยอดต่ำสำหรับทำธุรกรรมรายวัน | เก็บสินทรัพย์หลักและเงินออมระยะยาวทั้งหมด |

### 2.2 กฎเหล็กการเก็บรักษา Seed Phrase ในโลกกายภาพ
1. **Zero Digital Footprint:** ห้ามพิมพ์ลงคอมพิวเตอร์ มือถือ แอปจดโน้ต คลาวด์ หรือถ่ายรูปเก็บไว้เด็ดขาด
2. **Metal Seed Storage:** ตอกหรือเรียงอักษรลงบนแผ่นสเตนเลสสตีลหรือไทเทเนียมเพื่อทนไฟไหม้และความชื้น
3. **BIP39 Passphrase (คำที่ 13 หรือ 25):** ตั้งรหัสผ่านลับเพิ่มเติมนอกเหนือจาก Seed มาตรฐาน เพื่อสร้างกระเป๋าซ่อน (`Hidden Wallet`)
4. **ห้ามตัดแบ่งกระดาษ Seed Phrase ด้วยมือเอง:** หากต้องการกระจายจุดเก็บ ให้ใช้มาตรฐานคณิตศาสตร์ **`Shamir Backup (SLIP-39)`** เท่านั้น

---

## 3. เปรียบเทียบ `Shamir Backup (SLIP-39)` vs `Multi-Signature (Multi-Sig)`

| มิติเปรียบเทียบ | `Shamir Backup (SLIP-39)` | `Multi-Signature (Multi-Sig)` |
| :--- | :--- | :--- |
| **ระดับการทำงาน** | ระดับ **การสำรองกุญแจ (`Storage`)** — แบ่ง Seed เดียวออกเป็นหลาย Shares (เช่น 3-of-5) | ระดับ **บล็อกเชน / Smart Contract (`Execution`)** — ต้องใช้ Private Key คนละเส้นมาเซ็นร่วมกัน (เช่น 2-of-3) |
| **อุดรอยรั่วเรื่องใด** | ป้องกันแผ่นจด Seed หาย ไฟไหม้ หรือโจรขโมยไปได้จุดเดียว | ป้องกันการโอนเงินโดยพลการ หรือกุญแจเครื่องใดเครื่องหนึ่งติดมัลแวร์ขณะใช้งาน |
| **สถาปัตยกรรมขั้นสูงสุด** | ผสานทั้งคู่เข้าด้วยกัน: สร้างตู้เซฟ **`Multi-Sig` ข้ามยี่ห้อฮาร์ดแวร์** (เช่น ผสม **Trezor** + **Keystone 3 Pro** แบบ Air-gapped QR + **Coldcard** ผ่านซอฟต์แวร์ Coordinator อย่าง **Sparrow Wallet** เพื่อกัน Supply Chain Attack ของผู้ผลิตรายเดียว) และสำรองกุญแจแต่ละดอกด้วย **SLIP-39** |

> 🔗 **เจาะลึกสถาปัตยกรรมฝั่งวิศวกรรมระบบ (MPC-TSS, TEE + mTLS & Constant-Time C):** [[สถาปัตยกรรม True MPC-TSS, ห้องนิรภัยฮาร์ดแวร์ TEE + mTLS Remote Attestation & โค้ด C แบบ Constant-Time]]
