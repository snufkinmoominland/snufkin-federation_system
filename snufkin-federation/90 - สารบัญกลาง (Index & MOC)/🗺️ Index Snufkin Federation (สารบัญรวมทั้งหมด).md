---
type: Index
category: 90 - สารบัญกลาง (Index & MOC)
status: active
tags: [index, moc, rag, snufkin-federation]
updated: 2026-12-20
---

# 🗺️ Index Snufkin Federation (คลังความรู้หลัก & ฐานข้อมูลต้นน้ำ RAG)

> คลังความรู้สาธารณะและฐานข้อมูลต้นน้ำสำหรับทำ **RAG** เชื่อมโยงเนื้อหาจากช่อง **[@SnufkinCybersecurity](https://www.youtube.com/@SnufkinCybersecurity)**, **Gemini**, และ **NotebookLM**

---

## 📥 กล่องรับข้อมูลดิบ (`00 - Inbox (Gemini & NotebookLM)`)
- `01 - Gemini Chats`
- `02 - NotebookLM Summaries`

---

### 📁 `01 - พื้นฐานไซเบอร์ เน็ตเวิร์ก & Linux`
- **`01 - CIA Triad & Fundamentals`**
  - [[วิธีแก้แจ้งเตือน Your connection is not private (SSL-TLS Error) & การใช้คลังเอกสาร Scribd]]
- **`02 - Networking Basics`**
  - [[เปรียบเทียบโครงสร้างเครือข่าย OSI Model (7 ชั้น) vs TCP-IP Stack (4 ชั้น)]]
- **`03 - Linux & OS Mastery`**
  - [[Process Memory Layout & กลไกช่องโหว่ Buffer Overflow (ระดับ RAM)]]
  - [[สถิติส่วนแบ่งตลาดระบบปฏิบัติการโลก (Statcounter OS Market Share) & การวิเคราะห์ Attack Surface]]
- **`04 - Auth & Hardware Security`**
  - [[สถาปัตยกรรม True MPC-TSS, ห้องนิรภัยฮาร์ดแวร์ TEE + mTLS Remote Attestation & โค้ด C แบบ Constant-Time]]
- **`05 - Quantum & PQC`**
  - [[Deterministic PRNG (Pseudo-Random Number Generator)]]
  - [[Deterministic Pseudo-randomness]]
  - [[Harvest Now, Decrypt Later (HNDL)]]
  - [[MLKEM _ MLDSA]]
  - [[PQC Secure Boot]]
  - [[QKMS (Quantum Key Management System)]]
  - [[QRNG - Quantum Random Number Generator]]
  - [[สมการของ Mosca]]
  - [[อัลกอริทึมของชอร์ (Shor’s Algorithm)]]

### 📁 `02 - ข่าวกรองภัยไซเบอร์ & ช่องโหว่วิกฤต (ThreatIntel)`
- **`01 - Series ThreatIntel`**
- **`02 - Critical CVEs & Zero-Day`**
  - [[CVE-2026-114938 (Java4Shell) - ช่องโหว่ OpenJDK AVX-512 Base64 RCE, Bash-Ansible Audit & K8s Mitigation]]
  - [[CVE-2026-124286 - ช่องโหว่ Erlang-OTP & Elixir TLS 1.2 Client Bypass, Suricata Lua & Sentinel SOAR]]
  - [[CVE-2026-19868 - ช่องโหว่ SonicWall SonicOS SSL-VPN บายพาส SAML-MFA & ระบบล่าล็อกอัตโนมัติ sonic-hunter (Docker + Webhook)]]
  - [[CVE-2026-99362 (NFS2ROOT) - ช่องโหว่ Linux Kernel NFS Server (nfsd) Pre-Auth Root RCE]]
  - [[GHSA-7h7w-m82c-x2xg - ช่องโหว่ RubyGems YAML Regexp RCE & Detection Pack]]
- **`03 - Phishing & Social Eng`**
  - [[Social-Engineer Toolkit (SET) - Phishing Simulation]]
  - [[รับมือภัย AiTM & Vishing บน M365 (Vortex & Cinder) - FIDO2, Token Protection, KQL & IR Playbook]]
  - [[Targeted Vishing แอบอ้างคู่ค้าขอคืนสิทธิ์เข้าระบบ - สัญญาณเตือนสำเนียง, OSINT + AI Pretext & Vendor Verification SOP]]
  - [[วิเคราะห์ภัย Event-Driven Phishing แอบอ้าง M365 ล่ม (EX1550543) & ชุดคำสั่ง KQL ล่า SigninLogs]]
- **`04 - Data Breach Cases`**
  - [[กรณีศึกษาข้อมูลผู้โดยสารการบินไทยรั่วไหลผ่านระบบ Amadeus GDS & มาตรการยกระดับไซเบอร์ภาคการเงินไทย (ธปท.)]]
  - [[กรณีศึกษาเจาะระบบ Rosstat (23TB) & ศาลรัสเซีย Pravosudye (Wiper) - กลไก Low-and-Slow Exfiltration, AD Tiering & CII Defense]]
  - [[ช่องโหว่ Web3Auth (tKey) ดูดทรัพย์ Keplr Wallet & คู่มือจัดเก็บคริปโตด้วย SLIP-39 Shamir Backup + Multi-Sig]]
  - [[เหตุการณ์ความปลอดภัย pCloud Pass - Internal API Abuse, Shadow IT Hunting & Sentinel Playbook]]
  - [[เหตุเจาะระบบ College Board (SAT & CSS Profile) - AI-Assisted Breach & Detection Pack]]
  - [[แคมเปญ OPTIMJACK (CVE-2026-132224 บน Optimizely) - Crypto Clipper, Card Skimmer, iOS Exploit & กฎ SIEM]]

### 📁 `03 - เจาะระบบเว็บ & Ethical Hacking (WebSec)`
- **`01 - OWASP Top 10 & Web Exploits`**
  - [[CVE-2026-125812 - ช่องโหว่ WP Rocket Unauthenticated RCE, Cloudflare WAF & Sentinel Auto-Block]]
  - [[CVE-2026-131914 - ช่องโหว่ ASP.NET Idunno.AntiCsrf Deserialization RCE, KQL & กฎ WAF]]
  - [[กรณีศึกษา Apache Felix (admin-admin) & Encoded Slash (%2F) Bypass - ตั้งค่า Nginx-HAProxy & ทดสอบด้วย cURL-Burp Suite]]
  - [[ช่องโหว่วิกฤต PHP (CVE-2026-115560 Upload Progress RCE & CVE-2026-126714 phpAfterShell) - WAF & Linux DFIR]]
  - [[ช่องโหว่วิกฤต WordPress RCE (CVE-2026-115252 & CVE-2026-119977) - Nginx-Apache, Wazuh FIM Auto-Remove & ModSecurity CI]]
  - [[สถาปัตยกรรมป้องกันสคริปต์ฝั่ง Client - Strict CSP, DOM Integrity Monitor, FastAPI Collector & Wazuh-Elastic]]
- **`02 - Series คิดแบบแฮกเกอร์`**
- **`03 - Pentest & Red Team`**
  - [[Chisel - Network Pivoting & Tunneling]]

### 📁 `04 - คลังแสง Kali Linux & เครื่องมือสายเจาะ`
- **`01 - Series Kali Linux & Wi-Fi`**
  - [[Aircrack-ng - Wireless Network Security Suite]]
- **`02 - Recon Tools (Nmap & Wireshark)`**
  - [[OWASP Amass - Attack Surface Mapping & Asset Discovery]]
- **`03 - Cyber Tools & CTF`**
  - [[Hashcat - Password Recovery & Hash Auditing]]
  - [[Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)]]
  - [[Sapper-v2 (Autonomous Pentest Legion) - สถาปัตยกรรม Fact-Graph AI Red Team ร่วมกับ Nmap & Nuclei]]
  - [[Top Cybersecurity Tools Every Professional Should Know]]

### 📁 `05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)`
- **`01 - APT Groups`**
  - [[กลุ่มภัยคุกคาม TGR-STA-0049 (Earth Alux) - มัลแวร์ PerfectPioneer & KUKURAT อำพราง C2 ผ่าน HTTP-3 QUIC]]
  - [[เจาะลึกกลุ่ม APT CyberAv3ngers (IRGC) - การโจมตีระบบน้ำ-พลังงาน OT-ICS, Purdue Firewall & IR Playbook]]
- **`02 - Spyware & Wipers`**
- **`03 - Drone & Electronic Warfare`**
  - [[Anti Jamming + Frequency Hopping]]
  - [[Civil Spillover]]
  - [[Datalink and Payload]]
  - [[One Quantum Break Opens Seven Doors Simultaneously]]
  - [[Spoofing (การสปูฟฟิง)]]
  - [[บทเรียนจากสงครามอิเล็กทรอนิกส์ในสมรภูมิปัจจุบัน]]
  - [[สถาปัตยกรรมโล่ป้องกัน 5 ชั้น (5-Layer Defense)]]

### 📁 `06 - ปฏิบัติการป้องกันระบบ & วิเคราะห์ล็อก (SecOps)`
- **`01 - SecOps & Incident Response`**
  - [[Cyber Kill Chain (7 ขั้นตอนสายบุก) vs PICERL Incident Response (6 ขั้นตอนสายป้องกัน)]]
  - [[Microsoft Sentinel SOAR & MDE Zero-Touch Forensics สำหรับ CI-CD Runner]]
  - [[Microsoft Sentinel SOAR Playbook - กักกันอีเมล Phishing อัตโนมัติผ่าน Microsoft Graph Soft-Delete]]
  - [[Sentinel SOAR Playbook - สั่ง Block Sign-in & Revoke M365 Sessions อัตโนมัติสกัด AiTM (ARM Template)]]
  - [[คู่มือ Wazuh Active Response ตัดเน็ตอัตโนมัติ - firewall-drop, route-null, netsh & PowerShell STDIN]]
  - [[สถาปัตยกรรม Cyber Deception & Honeytokens ดักจับ AI Attack ร่วมกับ SOAR EDR Webhook (Flask-Gunicorn-Nginx-Fail2Ban)]]
- **`02 - SIEM, Logs & Sigma Rules`**
  - [[คู่มือ ModSecurity WAF & การจูน OWASP CRS ลด False Positive ร่วมกับ ELK KQL, Splunk SPL & Slack Alert]]
  - [[รับมือ AI สร้าง 948 Linux Kernel LPE Exploits ใน 30 ชม. - กฎตรวจจับ Splunk SPL, Sentinel KQL, SOAR & MITRE Linux]]
  - [[สถาปัตยกรรม Wazuh + ELK Stack - ระบบ SIEM-XDR & Data Pipeline แบบเรียลไทม์]]
- **`03 - Zero Trust & Firewall`**
  - [[สถาปัตยกรรม 3-2-1-1-0 Air-Gapped Cyber Vault, Cleanroom DR กู้ระบบจาก Wiper & แม่แบบร่าง TOR ด้าน Zero Trust-UEBA]]
  - [[สถาปัตยกรรมเครือข่าย Spine-Leaf vs Zero Trust Architecture (Micro-segmentation)]]
- **`04 - OS & AD Hardening`**
  - [[BloodHound - Active Directory Attack Path Management]]
  - [[คู่มือ Hardening Windows สกัดมัลแวร์ & สคริปต์แฝง - PUA, Firewall Outbound, ปิด WSH & ถอน PowerShell 2.0]]
  - [[คู่มือตั้งค่า AppLocker & WDAC ควบคุมแอป Microsoft Store (Intune OMA-URI & GPO)]]
  - [[คู่มือตั้งค่า Conditional Access & บัญชีฉุกเฉิน Break-Glass Account พร้อม Azure Monitor Alert]]
- **`05 - Threat Hunting & OSINT`**
  - [[รู้จัก BreachArc Archive - คลังสืบค้นประวัติเหตุข้อมูลรั่วไหล (Data Breaches) & งาน Threat Intelligence]]

### 📁 `07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)`
- **`01 - Malware Anatomy`**
  - [[Vinci RAT ผ่าน Microsoft Store - กลไก LOTS, AMSI Bypass & ชุดตรวจจับ Sigma-KQL]]
  - [[มัลแวร์ Android TZRat - แอบสตรีมหน้าจอผ่าน ADB + scrcpy ขโมย OTP, เกณฑ์ MDM & IR Playbook]]
  - [[มัลแวร์ Mirax Android RAT - กลไก GoldCrypt, Cyrillic Homograph, WebSocket VNC-SOCKS5, กฎ YARA & Python Lab]]
  - [[มัลแวร์ Retadup USB Worm & CoffeeLoader (GPU Sandbox Evasion) - Sysmon, Sigma & YARA]]
  - [[มัลแวร์ SYS010 & Browser Management Abuse - Sigma, KQL, Remediate-SYS010.ps1 & IR Playbook]]
  - [[รับมือภัย Proxyware แฝงไฟล์เกมเถื่อนบน Windows - การไล่ล่าด้วย netstat-taskkill & ซ่อมไฟล์ระบบ DISM-SFC]]
- **`02 - Digital Forensics (DFIR)`**
  - [[IR & Containment Playbook - รับมือเครื่องติดมัลแวร์ SoftwareOK Python RAT (py_client_dsv2)]]
  - [[Volatility 3 - Memory Forensics Framework]]
  - [[การล่ามัลแวร์ Memory-Resident (TGR-STA-0049) - กฎ YARA, Invoke-YaraHuntAndDump.ps1 & แกะไฟล์ .dmp ด้วย FLOSS-WinDbg-CAPA]]
  - [[นิติวิทยาศาสตร์ SAML XML (Golden SAML & XSW), KQL Cross-Log, Wireshark-lxml & สกัดรหัส LSASS ด้วย Volatility 3 + pypykatz]]
  - [[แคมเปญแพ็กเกจ NuGet อันตราย & osk.exe DLL Side-loading - Sigma, KQL & Live Triage]]
- **`03 - Reverse Eng & Evasion`**
  - [[Ghidra - Software Reverse Engineering Framework]]
  - [[คู่มือ Reverse Engineering มัลแวร์ Android เชิงลึก - Frida Hooking (SSL-OkHttp-JCA-Native), แกะซ่อม DEX Header & Smali]]

### 📁 `08 - ความปลอดภัย AI & ระบบเอเจนต์อัจฉริยะ (AI Security)`
- **`01 - Shadow AI & OWASP LLM`**
  - [[การรับมือความเสี่ยง Shadow AI ในองค์กร - กรอบป้องกัน 5 ระดับ & บูรณาการ ISO 27001 + ISO 42001]]
- **`02 - AI Agents & MCP Security`**
  - [[คู่มือ SERP API สำหรับ AI Agent, RAG Grounding & งาน OSINT (Python & 8 ผู้ให้บริการ)]]
  - [[รับมือภัย ARTEX Multi-Agent AI - ดักจับ Machine-Speed ด้วย Wazuh Stateful Rules & Elastic EQL]]
  - [[ภูมิทัศน์ Offensive AI Agent (Offsec Harness Index) - 156 โครงการ, ARTEX, CAIRN & แนวเฝ้าระวังเชิงพฤติกรรมช่วงวันหยุดยาว]]
  - [[สกัดภัย Claude Code API C2 - เทคนิค AI-Native LOTS, KQL-Sigma Hunting & Sentinel Containment]]
  - [[สถาปัตยกรรม Enterprise AI & MCP Gateway (LiteLLM Proxy) - Multi-Model Failover, Sovereign VPC & Guardrails]]
  - [[เหตุโจมตี AI Supply Chain บน Cursor ผ่าน Fireworks AI & Backdoor ใน Claude Code Extension]]
  - [[แนวทางออกแบบและใช้งาน AI Deep Research Skill (deep-research-custom vs deep-research-os)]]
- **`03 - Series Agentic AI for Linux`**
- **`04 - Local AI & AGI-ASI`**
  - [[คู่มือรันโมเดล 1-Bit & Ternary (PrismML Bonsai 27B) แบบ Local - QAT, Vision, MCP & Python Streaming Agent]]
  - [[เจาะลึก AI Distillation (Logit vs Sequence-Level, On-Policy GKD & RLAIF) & กรณีพิพาท Kimi K3 vs Fable 5]]
  - [[เปรียบเทียบโมเดลเขียนโค้ด Local - Poolside Laguna S2.1 (118B NVFP4) vs Qwen3-Coder-Next (80B)]]
- **`05 - AI-OS Blueprint`**
  - [[คู่มือพิมพ์เขียวระบบปฏิบัติการ AI อัจฉริยะส่วนบุคคล (Autonomous AI-OS Master Blueprint)]]
  - [[คู่มือพิมพ์เขียวสถาปัตยกรรม AI-OS แห่งอนาคต (Future Autonomous AI-OS Blueprint)]]

### 📁 `09 - วิศวกรรมซอฟต์แวร์ปลอดภัย & ซัพพลายเชน (DevSecOps)`
- **`01 - SDLC & Programming`**
  - [[Python with snake1 งู]]
  - [[Python with turtle1 เต่า]]
  - [[Python with หัวใจ 1]]
  - [[Untitled]]
  - [[คู่มือการเรียนรู้-ตรรกะและการแก้ไขปัญหาด้วยการเขียนโปรแกรม]]
- **`02 - CI-CD Pipeline`**
  - [[คู่มือสร้าง AI Cognitive Pentest & Closed-Loop Auto-Remediation บน GitLab CI-CD (Ephemeral K8s, SARIF & Auto-MR)]]
  - [[คู่มือสร้าง Automated API Security & SAST Pipeline บน GitHub Actions ร่วมกับ Slack Routing & PagerDuty Auto-Resolve]]
- **`03 - Application Security (AppSec)`**
  - [[คู่มือออกแบบ API, JWT & OAuth 2.0-OIDC เชิงลึก - ป้องกัน BOLA-IDOR, Token Rotation, PKCE, Scope, state & nonce]]
- **`04 - Cloud Native & Infrastructure Security`**
  - [[คู่มือ Kubernetes Immutable Infrastructure, Checkov CI, OPA Rego + Unit Test & Gatekeeper สกัด Linux LPE]]
- **`05 - Automation & Tooling`**
  - [[คู่มือเข้ารหัส Secrets ด้วย Mozilla SOPS + Age, ถอดรหัสใน RAM & จำกัดสิทธิ์ SSH Forced Command + Chroot SFTP บน CI-CD]]
  - [[50 ไอเดียโปรเจกต์ Python Cyber Security Scripting - 5 หมวด (Network, System, Log-IDS, Socket-API, Database)]]
  - [[ลบอักขระล่องหน (Zero-Width Characters) ด้วย PowerShell]]
- **`06 - GRC & Collaborative Culture`**
- **`07 - Supply Chain & SBOM`**
  - [[GitHub Actions Security Gate - สกัดกั้น !ruby-regexp & บังคับ Patched Ruby Runtime]]
  - [[SoftwareOK Supply Chain Attack (Q-Dir & DesktopOK) - Python RAT, Sigma, YARA, KQL & Splunk]]
  - [[คู่มือ Kyverno Policy, Cosign Keyless Attestation (GitHub-GitLab OIDC) & Self-Hosted Sigstore บน K8s]]
  - [[คู่มือป้องกัน .NET Supply Chain - Private NuGet Feed, Lock File, CycloneDX SBOM & Dependency-Track]]

### 📁 `10 - คลาวด์ โครงสร้างพื้นฐาน & Data Science`
- **`01 - Cloud Security`**
  - [[ScoutSuite - Multi-Cloud Security Auditing]]
- **`02 - Data Eng & Data Science`**
  - [[คู่มือสรุป Matplotlib, NumPy & Pandas สำหรับสร้างกราฟ Data Visualization]]
  - [[คู่มือสร้าง Interactive Dashboard ด้วย Google Looker Studio (Data Studio)]]
- **`03 - Smart City, IoT & 5G`**

### 📁 `11 - กฎหมายไซเบอร์ PDPA & ธรรมาภิบาล AI (GRC)`
- **`01 - Thai Cyber Laws (PDPA, CCA, CSA)`**
- **`02 - Series AI Governance & Law`**
- **`03 - GRC, ISO-NIST & Security Debt`**
  - [[คู่มือจัดการความเสี่ยงคู่ค้า (Third-Party VRM) & แม่แบบร่าง TOR ด้าน API Security, SLA, Right to Audit และบทปรับ]]
  - [[นโยบาย BYOD, ข้อตกลง e-Signature & ประกาศเตือนภัยองค์กรรับมือ Proxyware แฝงโปรแกรมเถื่อน]]
  - [[หนี้สินด้านความปลอดภัย Security Debt]]
  - [[แม่แบบแจ้งเตือนภัยไซเบอร์องค์กร (Email-Chat Advisory) & แบบทดสอบ Security Awareness (กรณี SYS010)]]
- **`04 - Copyright, IP & e-Transactions`**

### 📁 `12 - แผนพัฒนาสายอาชีพ & ทักษะวิศวกรรมหลัก (Career)`
- **`01 - Security Engineering, Architecture & DevSecOps`**
- **`02 - Security Operations, Threat Hunting & Incident Response`**
- **`03 - Software Engineering & System Architecture`**
- **`04 - Data Engineering, Analytics & AI Platform`**
- **`05 - Governance, Risk, Compliance & Strategic Metrics`**
