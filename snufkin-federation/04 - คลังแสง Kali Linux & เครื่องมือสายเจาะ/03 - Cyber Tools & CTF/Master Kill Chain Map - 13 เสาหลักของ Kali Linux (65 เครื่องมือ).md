---
title: "Master Kill Chain Map: 13 เสาหลักของ Kali Linux (65 เครื่องมือสำคัญ)"
type: Concept
category: "04 - คลังแสง Kali Linux & เครื่องมือสายเจาะ"
tags:
  - kali-linux
  - kill-chain
  - cybersecurity-tools
  - offensive-security
  - blue-team
  - rag-ready
updated: 2026-12-04
---

# 🗺️ Master Kill Chain Map: 13 เสาหลักของ Kali Linux (รวม 65 เครื่องมือสำคัญ)

> สรุปภาพรวมการเชื่อมโยง **13 เครื่องมือแกนหลัก (80%) + 52 เครื่องมือรอง/ต่อยอด (20% × 4) = 65 เครื่องมือสำคัญ** ครอบคลุมตั้งแต่ต้นจนจบวงจรการทำงาน ทั้งในมุมมอง **ฝั่งรุก (Offensive Workflow)** และ **ฝั่งรับ (Defensive Detection)**

---

## 1. ภาพรวมการไหลของข้อมูลในเวิร์กโฟลว์จริง (End-to-End Flow)

```mermaid
flowchart TD
    P1["1. หาทรัพย์สินภายนอก (OSINT & Phishing)
👉 OWASP Amass / SET"]
    P2["2. สแกนพอร์ตและทราฟฟิก (Network & Packet)
👉 Nmap / Wireshark"]
    P3["3. เจาะจุดเข้าถึงเริ่มต้น (Initial Access)
👉 Burp Suite (Web/API) • Aircrack-ng (Wi-Fi) • ScoutSuite (Cloud)"]
    P4["4. ยึดสิทธิ์และถอดรหัส (Exploit & Credential Access)
👉 Metasploit (Exploit) • Hashcat (Password) • Ghidra (Binary)"]
    P5["5. ขยายผลในเครือข่ายใน (AD & Pivoting)
👉 BloodHound (AD Graph) + Chisel (Pivoting Tunnel)"]
    P6["6. สืบสวนและตอบโต้เหตุ (DFIR)
👉 Volatility 3 (Memory Forensics)"]

    P1 --> P2 --> P3 --> P4 --> P5 --> P6
```

---

## 2. ตารางเชื่อมโยงทั้ง 13 เครื่องมือหลัก + 52 เครื่องมือรอง

| ลำดับ | ระยะการทำงาน (Phase) | เครื่องมือหลัก (80%) | เครื่องมือสัมพันธ์ / ทดแทน / ต่อยอด (20% × 4) | จุดชี้วัดฝั่งป้องกัน (Key Detection) |
| :---: | :--- | :--- | :--- | :--- |
| **01** | **Network Discovery** | **Nmap** | `masscan`, `rustscan`, `netcat`, `searchsploit` | Port Sweep / SYN Flood Alerts บน IDS/Firewall |
| **02** | **Packet Analysis** | **Wireshark** | `tcpdump`, `tshark`, `Burp Suite`, `NetworkMiner` / `Zeek` | Dynamic ARP Inspection (DAI) & เข้ารหัส TLS/SSH |
| **03** | **Web & API Testing** | **Burp Suite** | `OWASP ZAP`, `ffuf` / `gobuster`, `sqlmap`, `curl` | WAF Rules, Rate Limiting & Server-side Authz |
| **04** | **Exploitation** | **Metasploit** | `searchsploit`, `impacket`, `Sliver` / `Havoc`, `msfvenom` | EDR Memory Scanning & Egress Firewall Rules |
| **05** | **Password Auditing** | [[Hashcat - Password Recovery & Hash Auditing\|Hashcat]] | `John the Ripper`, `haiti` / `hashid`, `CeWL`, `Hydra` / `NetExec` | ใช้ Argon2id/bcrypt, Passphrase ยาว และ MFA |
| **06** | **Memory Forensics** | [[Volatility 3 - Memory Forensics Framework\|Volatility 3]] | `LiME` / `WinPmem`, `strings` / `YARA`, `Autopsy`, `Ghidra` / `binwalk` | Credential Guard & บล็อก Vulnerable Drivers |
| **07** | **Active Directory** | [[BloodHound - Active Directory Attack Path Management\|BloodHound]] | `NetExec (nxc)`, `impacket`, `Responder`, `PingCastle` | ตรวจจับ LDAP Enumeration & Tiering Model |
| **08** | **Wireless Security** | [[Aircrack-ng - Wireless Network Security Suite\|Aircrack-ng]] | `Hashcat (hc22000)`, `hcxdumptool`, `Wifite2`, `Kismet` | เปิดใช้ 802.11w (PMF) และ WPA3 / 802.1X |
| **09** | **External Recon / OSINT** | [[OWASP Amass - Attack Surface Mapping & Asset Discovery\|OWASP Amass]] | `subfinder`, `httpx`, `dnsx`, `Nuclei` | ปิด DNS Zone Transfer (AXFR) & ลบโดเมนเก่า |
| **10** | **Reverse Engineering** | [[Ghidra - Software Reverse Engineering Framework\|Ghidra]] | `radare2` / `Cutter`, `GDB (pwndbg)`, `binwalk`, `pwntools` | เปิด ASLR/DEP/Canaries & ห้ามฝัง Secret ในโค้ด |
| **11** | **Pivoting & Tunneling** | [[Chisel - Network Pivoting & Tunneling\|Chisel]] | `Ligolo-ng`, `SSH (-D)`, `ProxyChains`, `socat` | Network Segmentation (ห้าม DMZ ทะลุวงในตรงๆ) |
| **12** | **Cloud Security** | [[ScoutSuite - Multi-Cloud Security Auditing\|ScoutSuite]] | `Prowler`, `Pacu`, `TruffleHog` / `Gitleaks`, `Trivy` | CloudTrail API Alerts & IAM Least Privilege |
| **13** | **Social Engineering** | [[Social-Engineer Toolkit (SET) - Phishing Simulation\|SET]] | `GoPhish`, `Evilginx`, `swaks`, `theHarvester` | DMARC (`p=reject`) & Phishing-Resistant MFA (FIDO2) |

---

## 3. แนวทางการนำไปประยุกต์ทำ Lab และเชื่อมโยงข้ามเครื่องมือ

- **การจัดกลุ่มซีรีส์เนื้อหา 13 ตอน:**
  - **EP.1–3 (ภายนอกและเว็บ):** Recon / Network / Web (`Amass`, `Nmap`, `Wireshark`, `Burp Suite`)
  - **EP.4–7 (เจาะระบบและเครือข่ายองค์กร):** Exploitation, Password, AD, Pivoting (`Metasploit`, `Hashcat`, `BloodHound`, `Chisel`)
  - **EP.8–13 (เฉพาะทาง คลาวด์ และการสืบสวน):** Wireless, Cloud, Social Eng, Binary & Memory Forensics (`Aircrack-ng`, `ScoutSuite`, `SET`, `Ghidra`, `Volatility 3`)
- **สูตรจับคู่เครื่องมือข้ามตอนสำหรับฝึก Lab (Pipeline):**
  - **สาย Web Recon-to-Testing:** `Amass` ➔ `httpx` ➔ `Burp Suite` (หรือ `Nuclei`)
  - **สาย Internal Network & Active Directory:** `Responder` ➔ `Hashcat` ➔ `BloodHound` ➔ `Impacket` ➔ `Chisel`
  - **สาย Incident Response & Malware Analysis:** `LiME / WinPmem` ➔ `Volatility 3` ➔ `binwalk` ➔ `Ghidra`
