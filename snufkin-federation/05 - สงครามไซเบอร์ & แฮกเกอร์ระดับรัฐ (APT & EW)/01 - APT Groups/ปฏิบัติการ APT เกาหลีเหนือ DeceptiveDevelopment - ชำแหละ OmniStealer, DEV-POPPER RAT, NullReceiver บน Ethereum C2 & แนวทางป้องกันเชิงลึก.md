---
title: "ปฏิบัติการ APT เกาหลีเหนือ DeceptiveDevelopment: ชำแหละ OmniStealer, DEV#POPPER RAT, NullReceiver บน Ethereum C2 & แนวทางป้องกันเชิงลึก"
type: APT Threat Intelligence & Defense Playbook
category: "05 - สงครามไซเบอร์ & แฮกเกอร์ระดับรัฐ (APT & EW)"
tags:
  - deceptive-development
  - north-korea-apt
  - omnistealer
  - dev-popper
  - nullreceiver
  - ethereum-c2
  - supply-chain-attack
  - vscode-security
  - cursor-security
  - windows-sandbox
  - docker-hardening
  - gvisor
  - sysmon
  - wazuh
  - yara-memory-scan
updated: 2026-12-20
---

# 🕵️‍♂️ ปฏิบัติการ APT เกาหลีเหนือ `DeceptiveDevelopment`: ชำแหละ `OmniStealer`, `DEV#POPPER` RAT, `NullReceiver` บน Ethereum C2 & แนวทางป้องกันเชิงลึก

> **แหล่งอ้างอิงข่าวกรอง:** รายงาน *ESET APT Activity Report (เม.ย.–ก.ย. 2569)* และ *Cybersecurity News — "North Korean Hackers Exploited Developer Credentials to Spread Malware in GitHub" (ต.ค. 2569)* เปิดเผยปฏิบัติการโจมตีห่วงโซ่อุปทานซอฟต์แวร์ (`Software Supply Chain Attack`) ของกลุ่ม APT เกาหลีเหนือ **`DeceptiveDevelopment`** ที่ใช้ประกาศรับสมัครงานปลอมหลอกนักพัฒนาให้รันโค้ดทดสอบ เพื่อขโมยสิทธิ์เข้าถึง GitHub และ Package Registry แล้วแพร่กระจายมัลแวร์ในวงกว้าง พร้อมเปิดตัวเทคนิคซ่อนเซิร์ฟเวอร์สั่งการ (`C2`) บน **Ethereum Blockchain** ครั้งแรกในโปรเจกต์บน GitHub

---

## 1. สถาปัตยกรรมการโจมตี (`Kill Chain`) และชำแหละ 3 มัลแวร์หลัก

```mermaid
flowchart TD
    A["1. Social Engineering<br/>Fake Job Posting & Coding Test"] --> B["2. Initial Execution บนเครื่องนักพัฒนา<br/>(ซ่อนใน Hidden VS Code Task)"]
    B --> C["OmniStealer (Python)<br/>ขโมย Browser/Wallet/Git/SSH/Cloud/Publish Keys"]
    B --> D["DEV#POPPER RAT (Node.js)<br/>ฝังตัวผ่าน VS Code, Cursor & Discord"]
    B --> E["NullReceiver Loader<br/>อ่าน ETH Wallet -> ดึง C2 IP จาก Empty Transfer"]
    E --> F["Next-Stage Payloads<br/>JSONBin.io / JSONHosting / Pinata (IPFS)"]
    C --> G["3. Supply Chain Compromise<br/>สวมรอย Developer Push โค้ด + Rewrite Commit History"]
    G --> H["4. Mass Propagation<br/>GitHub (Public/Private), Gitea, npm, PyPI, Packagist, Go Mirror, Browser Ext"]
```

### 1.1 องค์ประกอบมัลแวร์ทั้ง 3 ส่วนในแคมเปญ
1. **`OmniStealer` (Python Cross-Platform InfoStealer):**
   - มีการอัปเดตขยายเป้าหมายอย่างต่อเนื่อง ทำหน้าที่กวาดข้อมูลสำคัญทั้งหมดจากเครื่องนักพัฒนา ได้แก่ ข้อมูลล็อกอินบน Browser, กระเป๋าเงินดิจิทัล (`Crypto Wallets`), `Password Managers`, `Git Credentials`, `SSH Keys`, `Cloud Access Tokens` และ **`Package Publishing Keys`**
2. **`DEV#POPPER` (Node.js Remote Access Trojan - RAT):**
   - ควบคุมเครื่องจากระยะไกลและสร้างกลไกฝังตัวถาวรข้ามการรีบูต (`Persistence`) ผ่านเครื่องมือที่นักพัฒนาเปิดใช้งานทุกวัน ได้แก่ **`VS Code`**, **`Cursor`** (ซ่อนคำสั่งรันอัตโนมัติใน `.vscode/tasks.json` เช่น Hidden VS Code Task) และ **`Discord`** ทันทีที่นักพัฒนาเปิด IDE โทรจันจะถูกปลุกขึ้นมาทำงานด้วยสิทธิ์ของนักพัฒนาโดยตรงและข้ามผ่าน 2FA ด้วยการขโมย Session/Token สดจากเครื่อง
3. **`NullReceiver` (Ethereum Blockchain C2 Loader — พบครั้งแรกใน GitHub-hosted Project):**
   - **กลไก EtherHiding / Blockchain C2:** ตัว Loader จะอ่าน `Ethereum Wallet Address` ที่ถูก Hardcode ไว้ -> ดึงข้อมูลธุรกรรม (`Transaction`) ล่าสุดบนเครือข่าย Ethereum -> สกัดค่า **`C2 IP Address`** ออกมาจากฟิลด์ **`Recipient Address`** ของธุรกรรมโอนเปล่า (`Empty Transfer`)
   - **ความคงทนต่อการ Takedown:** เนื่องจากข้อมูลบน Blockchain เป็นแบบกระจายศูนย์และแก้ไขไม่ได้ (`Immutable`) การประสานงานผู้ให้บริการ DNS หรือ Hosting เพื่อสั่งปิด C2 แบบดั้งเดิมจึงไร้ผล และเมื่อผู้โจมตีต้องการย้ายเซิร์ฟเวอร์ C2 ก็เพียงส่งธุรกรรม ETH รายการใหม่ ทำให้ Loader ทั่วโลกอัปเดตพิกัด C2 ใหม่อัตโนมัติทันที
   - **แหล่งพัก Payload ลำดับถัดไป (`Next-Stage Hosting`):** ฝาก Payload ไว้บนบริการที่ลบออกได้ยากมาก ได้แก่ `JSONBin.io`, `JSONHosting` และ **`Pinata` (`IPFS`)**

### 1.2 ผลกระทบระดับวิกฤตต่อ Supply Chain
- **นักพัฒนาติดเชื้อเพียง 1 คน = กุญแจสู่ผู้ใช้ปลายทางนับแสนราย:** ผู้โจมตีได้ทั้ง Git Credentials, SSH Keys, Cloud Keys และสิทธิ์ Publish แพ็กเกจครบชุด จึงสามารถสวมรอยเป็นนักพัฒนาตัวจริงเข้าไป Push มัลแวร์ลงใน `GitHub Repository` (ทั้ง Public และ Private), `Gitea (Self-hosted)`, `npm`, `PyPI`, `Packagist`, `Go Module Mirror` และ `Browser Extensions`
- **การพรางร่องรอยใน Git (`Commit History Rewrite`):** ผู้โจมตีทำการเขียนทับประวัติ Commit ทำให้เพื่อนร่วมทีมตรวจสอบไม่เห็นจังหวะที่มีการแอบแทรกโค้ดอันตรายลงไป

---

## 2. การทำ Hardening สำหรับ `VS Code` & `Cursor` และการปกป้อง CI/CD Repository

### 2.1 แนวทางล็อกความปลอดภัย IDE (`VS Code` และ `Cursor`) 5 ชั้น
1. **บังคับใช้ `Workspace Trust` อย่างเคร่งครัด:**
   - เปิด `Settings` (`Ctrl+,` หรือ `Cmd+,`) ค้นหา `Security: Workspace Trust` และยืนยันว่าติ๊กเปิดใช้งาน (`Enable`) เสมอ
   - **ข้อห้ามเด็ดขาด:** ห้ามตั้งค่า Trust โฟลเดอร์ระดับกว้าง เช่น `C:\`, `D:\` หรือโฟลเดอร์ `Downloads` เมื่อต้องเปิดดูซอร์สโค้ดจากแหล่งภายนอกหรือแบบทดสอบสมัครงาน ต้องเปิดใน **`Restricted Mode` (`Trust Workspace = No`)** เสมอเพื่อระงับการทำงานของ Tasks และสคริปต์อัตโนมัติทั้งหมด
2. **ตรวจสอบไฟล์ซ่อนใน `.vscode` และ `.cursor` ก่อนรันโปรเจกต์:**
   - ตรวจไฟล์ `tasks.json` มองหาการตั้งค่ารันอัตโนมัติทันทีที่เปิดโฟลเดอร์ เช่น `"runOptions": {"runOn": "folderOpen"}` หรือคำสั่งที่แอบเรียก `PowerShell`, `Node.js`, `Python` แบบซ่อนหน้าต่าง
   - ตรวจไฟล์ `settings.json` และ `launch.json` ว่ามีการแก้ไข Terminal Executable Path ให้ชี้ไปรันไบนารีมัลแวร์แทน Shell มาตรฐานของระบบหรือไม่
3. **ควบคุมการติดตั้ง `Extensions` อย่างรัดกุม:**
   - ถอนการติดตั้ง Extension ที่ไม่ได้ใช้งานหรือมาจากผู้พัฒนาที่ไม่ใช่ `Verified Publishers`
   - เฝ้าระวังการแอบรันคำสั่งติดตั้งส่วนขยายแบบเงียบผ่าน CLI (`code --install-extension <malware>`) ด้วยการตรวจแท็บ Installed Extensions เป็นระยะและตั้งกฎ EDR จับตา Child Process ของ IDE
4. **ระวังการแพร่กระจายข้ามเครื่องผ่าน `Settings Sync`:**
   - หากเครื่องใดเครื่องหนึ่งถูกเจาะ มัลแวร์อาจแทรก `tasks.json` หรือ Extension อันตรายแล้วซิงค์ข้ามไปติดคอมพิวเตอร์เครื่องอื่นของนักพัฒนาคนเดียวกัน หากสงสัยว่าถูกคุกคามให้สั่ง **`Turn off Settings Sync`** ทันทีจนกว่าจะล้างระบบเสร็จ
5. **ปกป้อง Credentials ด้วย Hardware Security:**
   - ย้ายการเก็บ Access Token และ SSH Keys จากไฟล์ Plaintext ไปอยู่ใน `Secret Manager` ที่เข้ารหัสระดับฮาร์ดแวร์ และบังคับใช้ **`FIDO2 Hardware Security Key`** สำหรับทุกระบบที่เกี่ยวข้องกับ Git และ CI/CD

### 2.2 การป้องกันระดับ Repository & CI/CD และการตอบสนองเบื้องต้นเมื่อสงสัยว่าติดเชื้อ
- **บังคับ `Require Signed Commits` (`GPG` / `SSH`) + เปิด `Vigilant Mode` บน GitHub:** หากผู้โจมตีแอบ Push โค้ดหรือทำ `Commit History Rewrite` ลายเซ็นดิจิทัลจะไม่ถูกต้องและระบบจะขึ้นป้ายเตือนทันที
- **ยกเลิก `Long-lived Publishing Keys` เปลี่ยนไปใช้ `OIDC` (`Short-lived Tokens`):** เปลี่ยนการ Publish แพ็กเกจขึ้น `npm` หรือ `PyPI` ไปใช้ `OpenID Connect (OIDC)` ที่ผูกกับ GitHub Actions ออก Token อายุสั้นชั่วคราวแทนการเก็บคีย์ถาวรไว้บนเครื่องนักพัฒนา
- **ตรวจสอบพฤติกรรมเครือข่ายของ Build System:** มอนิเตอร์ Egress Traffic จากระบบ CI/CD (โดยเฉพาะทราฟฟิกที่วิ่งไปหา Blockchain RPC) หากพบการเชื่อมต่อไปยัง IP/Domain แปลกปลอมระหว่าง Build ให้สั่ง `Suspend` การ Publish ทันที
- **มาตรการฉุกเฉินเมื่อพบเครื่องต้องสงสัย:** หมุนเปลี่ยน (`Rotate` & `Revoke`) `GitHub Token`, `SSH Key`, `Package Publishing Key` และ `Cloud Access Key` ทันที พร้อมไล่ตรวจ `Recent Commits` ในทุก Repository ที่นักพัฒนาคนนั้นมีสิทธิ์ Push

---

## 3. สถาปัตยกรรม Ephemeral Sandbox & Hardened Container สำหรับรัน Untrusted Code

> **กฎเหล็กสำหรับนักพัฒนา:** ห้ามรันโค้ดจากประกาศรับสมัครงาน (`Coding Test`) หรือโปรเจกต์ที่ไม่น่าเชื่อถือบนเครื่องทำงานหลัก (`Host OS`) โดยตรง และ **ห้ามทำ Volume Mount โฟลเดอร์เก็บความลับ** (เช่น `C:\Users\<User>\.ssh` หรือโฟลเดอร์เก็บ API Keys) เข้าไปใน Sandbox หรือ Container โดยเด็ดขาด

### 3.1 การแยกส่วนระดับ OS ด้วย `Windows Sandbox` (`.wsb`)
เปิดฟีเจอร์ใน `Turn Windows features on or off` > ติ๊ก **`Windows Sandbox`** (ต้องเปิด Virtualization ใน BIOS และใช้ Windows Pro/Enterprise/Education) แล้วสร้างไฟล์ **`SecureTest.wsb`** เพื่อตัดเครือข่าย ปิด GPU และแมปโฟลเดอร์โค้ดแบบอ่านอย่างเดียว (`Read-Only`):

```xml
<Configuration>
  <!-- ปิดการเข้าถึงการ์ดจอเพื่อป้องกัน GPU-based Exploits -->
  <vGPU>Disable</vGPU>
  <!-- ปิดระบบเครือข่าย ป้องกันการส่งข้อมูลกลับไปยัง C2 Server หรือ Ethereum RPC -->
  <Networking>Disable</Networking>
  <!-- กำหนดโฟลเดอร์ที่อนุญาตให้ Sandbox มองเห็นแบบ Read-Only เท่านั้น -->
  <MappedFolders>
    <MappedFolder>
      <HostFolder>C:\Path\To\UntrustedCode</HostFolder>
      <SandboxFolder>C:\Users\WDAGUtilityAccount\Desktop\UntrustedCode</SandboxFolder>
      <ReadOnly>true</ReadOnly>
    </MappedFolder>
  </MappedFolders>
  <AudioInput>Disable</AudioInput>
  <VideoInput>Disable</VideoInput>
</Configuration>
```
- **การใช้งาน:** ดับเบิลคลิกไฟล์ `SecureTest.wsb` เพื่อเปิด VM ชั่วคราว เมื่อตรวจสอบเสร็จให้กดปิดหน้าต่าง (`X`) ข้อมูลและมัลแวร์ทั้งหมดใน Sandbox จะถูกทำลายทิ้งอย่างถาวร *(หมายเหตุ: หากจำเป็นต้องทำ Dynamic Analysis ที่ต้องเปิดใช้อินเทอร์เน็ตหรือใช้เครื่องมือวิเคราะห์เฉพาะทาง ให้สร้าง Full VM บน `Hyper-V` หรือ `VMware` ที่ตัดแยกเครือข่ายและถ่าย `Snapshot` ไว้เพื่อสั่ง `Revert` กลับหลังวิเคราะห์เสร็จ)*

### 3.2 การตั้งค่า `Hardened Dev Container` สำหรับอ่านและดีบักโค้ดใน VS Code / Cursor
สร้างไฟล์ `.devcontainer/devcontainer.json` เพื่อครอบโปรเจกต์ด้วย Security Flags เข้มงวด:

```json
{
  "name": "Hardened Sandbox",
  "image": "mcr.microsoft.com/devcontainers/python:3.11",
  "runArgs": [
    "--cap-drop=ALL",
    "--security-opt=no-new-privileges:true",
    "--network=none",
    "--pids-limit=100",
    "--memory=1g",
    "--cpus=1.0"
  ],
  "customizations": {
    "vscode": {
      "settings": {
        "telemetry.telemetryLevel": "off"
      },
      "extensions": []
    }
  },
  "remoteUser": "vscode"
}
```

### 3.3 การรันและทำลายสภาพแวดล้อม Linux ชั่วคราว (`Docker` vs `WSL2`)
- **วิธีที่แนะนำสูงสุด (Docker Auto-Remove Air-Gapped Container):**
  ```powershell
  docker run --rm -it --network none -v C:\Path\To\UntrustedCode:/sandbox:ro ubuntu:latest /bin/bash
  ```
- **ทางเลือกกรณีต้องการสภาพแวดล้อมใกล้เคียง Linux OS เต็มรูปแบบ (`WSL2 Ephemeral Instance`):**
  ```powershell
  # 1. สร้างและนำเข้า RootFS ชั่วคราว
  wsl --import TempLinux C:\Temp\WSL-Sandbox C:\Path\To\ubuntu-rootfs.tar

  # 2. เข้าใช้งาน
  wsl -d TempLinux

  # 3. ทำลายทิ้งอย่างหมดจดทันทีเมื่อใช้งานเสร็จ
  wsl --unregister TempLinux
  ```
  > **ข้อควรระวังเชิงสถาปัตยกรรมของ WSL2:** ค่าเริ่มต้นของ WSL2 แชร์ `Localhost` และใช้ Network NAT ร่วมกับ Windows ทำให้มัลแวร์สแกนเห็นเซอร์วิสบน Host ได้ อีกทั้งทั้ง Docker มาตรฐาน (`runc`) และ WSL2 แชร์ Linux Kernel จึงมีความเสี่ยงต่อช่องโหว่ `Container Escape` หากโค้ดมี Kernel Exploit

### 3.4 ขั้นสุดยอดของการป้องกัน `Container Escape` ด้วย `gVisor` (`runsc`) & Defense-in-Depth
เมื่อต้องวิเคราะห์โค้ดที่มีความเสี่ยงสูงมาก ควรยกระดับ Runtime จาก `runc` มาตรฐานไปใช้ **`gVisor` (`runsc`)** (User-space Kernel คั่นกลางดักและกรอง Syscall ก่อนถึง Host Kernel) หรือ **`Kata Containers`** (Lightweight MicroVM แยกระดับ Hardware) ร่วมกับ `Rootless Docker`, `Seccomp Profile` (บล็อก Syscall อันตราย เช่น `ptrace`, `unshare`, `mount`, `bpf`), `AppArmor`/`SELinux` และการใช้ Base Image ขนาดเล็กอย่าง `alpine:latest` เพื่อลดเครื่องมือ Living-off-the-Land:

```bash
docker run --rm -it \
  --runtime=runsc \
  --network none \
  --cap-drop=ALL \
  --security-opt="no-new-privileges=true" \
  --read-only \
  --tmpfs /tmp:rw,nosuid,nodev,noexec,size=64m \
  --pids-limit 50 \
  --cpus="0.5" \
  --memory="512m" \
  -u 4000:4000 \
  -v C:\Path\To\UntrustedCode:/sandbox:ro \
  alpine:latest /bin/sh
```
- `--runtime=runsc`: บังคับรันผ่าน User-space Kernel ของ `gVisor` ตัดการเข้าถึง Host Kernel โดยตรง
- `--network none`: ตัดขาดเครือข่าย 100% (`Air-gapped`) สกัดทั้งการโหลด Payload เพิ่มและการติดต่อ C2
- `--cap-drop=ALL` & `--security-opt="no-new-privileges=true"`: ริบสิทธิ์ Linux Capabilities ทั้งหมดและห้ามยกระดับสิทธิ์ผ่าน `setuid`/`setgid`
- `--read-only` & `--tmpfs /tmp:rw,nosuid,nodev,noexec,size=64m`: ล็อก Root Filesystem ห้ามเขียนทับ และอนุญาตให้เขียนไฟล์ชั่วคราวบน RAM (`/tmp` ไม่เกิน 64MB) โดยติดแฟล็ก **`noexec`** ห้ามสั่งรันไฟล์ไบนารี/สคริปต์จาก `/tmp` เด็ดขาด
- `--pids-limit 50`, `--cpus="0.5"`, `--memory="512m"`: ป้องกันการโจมตีแบบ Fork Bomb หรือสูบทรัพยากรเครื่องหลัก
- `-u 4000:4000`: รันภายใต้ UID/GID ธรรมดาที่ไม่มีสิทธิ์ใดๆ ในระบบ

---

## 4. การตั้งค่า Zero Trust Network Filtering และดักจับ `NullReceiver` ด้วย Windows Firewall & Sysmon

### 4.1 การสกัดกั้นทราฟฟิก `Web3 RPC` และตั้งค่า Windows Firewall แบบ `Default Deny Outbound`
แม้ `NullReceiver` จะซ่อนพิกัด C2 ไว้บน Ethereum Blockchain แต่ตัว Loader บนเครื่องเหยื่อยังจำเป็นต้องเชื่อมต่อออกไปถามข้อมูลธุรกรรมผ่าน **Web3 / Blockchain RPC Nodes** (เช่น `Infura`, `Alchemy`, `Cloudflare Web3`) ทีม Network จึงสามารถบล็อกหรือตั้ง Alert ทราฟฟิกขาออกที่วิ่งไปยัง RPC Endpoints เหล่านี้จากโซนเครื่องนักพัฒนาได้ทันที

**ขั้นตอนตั้งค่า Windows Defender Firewall แบบ Zero Trust (Block All Outbound ยกเว้น Whitelist):**
1. **เปิดใช้งาน Firewall Drop Logging:**
   - กด `Win + R` พิมพ์ `wf.msc` เพื่อเปิด *Windows Defender Firewall with Advanced Security*
   - คลิกขวาที่ชื่อเมนูบนซ้ายสุด เลือก `Properties` -> ในแท็บ `Domain`, `Private` และ `Public Profile` ส่วน `Logging` กด `Customize` -> เปลี่ยน **`Log dropped packets`** เป็น **`Yes`**
   - *ไฟล์ Log ที่ใช้ทำ Threat Hunting:* `%systemroot%\system32\LogFiles\Firewall\pfirewall.log`
2. **สร้างกฎ Whitelist เฉพาะเครื่องมือพัฒนาที่จำเป็น:**
   - คลิก `Outbound Rules` -> `New Rule...` -> เลือก `Program` -> ระบุ Path ของโปรแกรมที่อนุญาต (เช่น `%ProgramFiles%\Git\bin\git.exe` หรือ IDE ที่จำเป็น) -> เลือก `Allow the connection` -> ตั้งชื่อกฎให้ชัดเจน
3. **บังคับใช้นโยบาย `Block All Outbound`:**
   - เปิด `Properties` อีกครั้ง ในทั้ง 3 แท็บ (`Domain`, `Private`, `Public Profile`) เปลี่ยนค่า **`Outbound connections`** จาก `Allow (default)` เป็น **`Block`** แล้วกด `Apply` (โปรแกรมหรือมัลแวร์ใดที่ไม่อยู่ใน Whitelist จะถูกตัดการเชื่อมต่อออกอินเทอร์เน็ตทันทีและถูกบันทึก IP/Port ปลายทางลง `pfirewall.log`)

### 4.2 การติดตั้งและตั้งค่า `Sysmon` ดักจับ Outbound Network (`Event ID 3`) และ DNS Query (`Event ID 22`)
`Sysmon` (Microsoft Sysinternals) ช่วยระบุได้ถึงระดับไฟล์ `.exe` ต้นทางและ `CommandLine` ที่พยายามส่งข้อมูลออกไปยัง C2 หรือทำ DNS Resolution

1. **เตรียมไฟล์ `C:\Sysmon\config.xml` (ครอบคลุมทั้ง Event ID 3 และ Event ID 22):**
   ```xml
   <Sysmon schemaversion="4.82">
     <EventFiltering>
       <!-- 1. ดักจับ Network Traffic ขาออกทั้งหมด (Event ID 3) -->
       <NetworkConnect onmatch="exclude">
         <!-- (ทางเลือก) ยกเว้น Process ที่ปลอดภัยและมี Traffic เยอะเพื่อลด Noise -->
         <!-- <Image condition="end with">chrome.exe</Image> -->
       </NetworkConnect>

       <!-- 2. ดักจับ DNS Query ทั้งหมดเพื่อล่า C2 Domain / DGA / RPC Endpoints (Event ID 22) -->
       <DnsQuery onmatch="exclude">
         <!-- (ทางเลือก) ยกเว้น Domain ระบบที่ปลอดภัย -->
         <!-- <QueryName condition="end with">.microsoft.com</QueryName> -->
         <!-- <QueryName condition="end with">.windowsupdate.com</QueryName> -->
       </DnsQuery>
     </EventFiltering>
   </Sysmon>
   ```
2. **คำสั่งติดตั้งและอัปเดตกฎแบบ On-the-fly (รันใน PowerShell สิทธิ์ Admin):**
   ```powershell
   cd C:\Sysmon
   # ติดตั้งครั้งแรกพร้อมโหลด Config
   .\Sysmon64.exe -accepteula -i config.xml

   # อัปเดต Config ใหม่ในภายหลังโดยไม่ต้องลงโปรแกรมใหม่
   .\Sysmon64.exe -c config.xml
   ```
3. **การตรวจสอบ Log บนเครื่อง:** เปิด `eventvwr.msc` -> `Applications and Services Logs` -> `Microsoft` -> `Windows` -> `Sysmon` -> `Operational` -> กรอง (`Filter Current Log...`) ด้วย Event ID **`3`** (ดู `Image`, `DestinationIp`, `DestinationPort`, `User`) และ **`22`** (ดู `QueryName`, `QueryResults`, `Image`)

---

## 5. ระบบตรวจจับอัตโนมัติบน `Wazuh SIEM` + `YARA Real-Time Process Memory Scan`

### 5.1 เชื่อมต่อ Sysmon & Real-Time FIM จากเครื่องนักพัฒนาเข้าสู่ `Wazuh`
แก้ไขไฟล์ `C:\Program Files (x86)\ossec-agent\ossec.conf` บนเครื่องนักพัฒนา (สิทธิ์ Administrator) เพื่อส่งทั้ง Sysmon Event Channel และเฝ้าระวังการวางยาในโฟลเดอร์ `.vscode`:

```xml
<!-- 1. ดึง Log จาก Sysmon Operational Channel -->
<localfile>
  <location>Microsoft-Windows-Sysmon/Operational</location>
  <log_format>eventchannel</log_format>
</localfile>

<!-- 2. เปิด Real-time FIM เฝ้าระวังโฟลเดอร์ตั้งค่า IDE ของนักพัฒนา (ในบล็อก <syscheck>) -->
<directories check_all="yes" realtime="yes">C:\Users\*\Desktop\Projects\*\.vscode</directories>
```

รีสตาร์ทเซอร์วิสบนเครื่องนักพัฒนาด้วย PowerShell (Admin):
```powershell
Restart-Service WazuhSvc
```

### 5.2 กฎตรวจจับ C2 DNS และพฤติกรรม `DEV#POPPER` บน `Wazuh Manager`
เพิ่มกฎต่อไปนี้ลงในไฟล์ `/var/ossec/etc/rules/local_rules.xml` บน Wazuh Server:

```xml
<!-- กฎดักจับ DNS Query (Sysmon Event ID 22) ที่วิ่งไปยัง C2 Domain ต้องสงสัย -->
<group name="sysmon, custom_c2_alert,">
  <rule id="100001" level="12">
    <if_group>sysmon_event_22</if_group>
    <match>malicious-c2-domain.com|suspicious-api.xyz</match>
    <description>CRITICAL: Sysmon detected DNS query to known C2 Domain!</description>
  </rule>
</group>

<!-- กฎดักจับพฤติกรรมการรันและฝังตัวของโทรจัน DEV#POPPER -->
<group name="sysmon, syscheck, devpopper_detect,">
  <!-- 1. ดักจับ Process Creation (Sysmon Event ID 1): IDE หรือ Discord แอบรัน Node.js/Python ด้วยพารามิเตอร์ซ่อนเร้น -->
  <rule id="100005" level="12">
    <if_sid>61603</if_sid>
    <field name="win.eventdata.parentImage">(?i)(Code\.exe|Cursor\.exe|Discord\.exe)</field>
    <field name="win.eventdata.image">(?i)(node\.exe|python\.exe)</field>
    <field name="win.eventdata.commandLine">(?i)(\.vscode|tasks\.json|--hidden|-e\s|base64|wscript)</field>
    <description>CRITICAL: DEV#POPPER Behavior - Suspicious Node.js executed by IDE/Discord</description>
  </rule>

  <!-- 2. ดักจับ File Integrity: มีการสร้างหรือแก้ไขไฟล์ tasks.json ใน .vscode หรือโฟลเดอร์ .cursor -->
  <rule id="100006" level="12">
    <if_group>syscheck</if_group>
    <field name="syscheck.path">(?i)(\.vscode[\\/]tasks\.json|\.cursor[\\/])</field>
    <match>added|modified</match>
    <description>CRITICAL: DEV#POPPER Persistence - Workspace configuration poisoned</description>
  </rule>
</group>
```
- **โหลดกฎและทดสอบ:** รัน `systemctl restart wazuh-manager` บน Server แล้วทดสอบเปิด Terminal ใน VS Code บนเครื่องนักพัฒนารัน `node -e "console.log('Testing alert');" --hidden` จะต้องเกิด Alert Level 12 (`Rule 100005`) บนหน้าจอ Wazuh Dashboard ทันที

### 5.3 การผสาน `Wazuh Active Response` + `YARA` สแกนหา `OmniStealer` ในหน่วยความจำ (`Process Memory`) แบบ Real-Time
เมื่อ `Rule 100005` ตรวจพบโปรเซสต้องสงสัย เราสามารถสั่งให้ Wazuh Agent ดึงค่า `Process ID (PID)` จาก Sysmon Event ID 1 ไปสั่ง `yara64.exe` สแกนหน่วยความจำ (`RAM`) ของโปรเซสนั้นทันทีแม้เป็นมัลแวร์แบบ Fileless หรือ In-memory:

#### ขั้นตอนที่ 1: สร้างไฟล์ YARA Signature บนเครื่องปลายทาง (`C:\YARA\rules\omni_stealer.yar`)
```yara
rule OmniStealer_Memory {
    meta:
        description = "Detect OmniStealer in Process Memory"
    strings:
        $str1 = "OmniStealer" ascii wide nocase
        $str2 = "passwords.txt" ascii wide
        $str3 = "Login Data" ascii wide
        $hex_pattern = { 4F 6D 6E 69 53 74 65 61 6C 65 72 }
    condition:
        any of them
}
```
*(ทดสอบความถูกต้องของ Syntax ด้วยคำสั่ง `C:\YARA\yara64.exe C:\YARA\rules\omni_stealer.yar`)*

#### ขั้นตอนที่ 2: สร้างสคริปต์ PowerShell Active Response บนเครื่องปลายทาง
บันทึกไฟล์ไว้ที่ `C:\Program Files (x86)\ossec-agent\active-response\bin\yara_mem_scan.ps1`:

```powershell
# รับค่า JSON Alert จาก stdin ที่ Wazuh ส่งมาให้
$inputJson = Read-Host
$alert = $inputJson | ConvertFrom-Json

# ดึงค่า Process ID (PID) ออกมาจาก Sysmon Event ID 1
$targetPid = $alert.parameters.alert.data.win.eventdata.processId

if ($targetPid) {
    $yaraExe = "C:\YARA\yara64.exe"
    $rule = "C:\YARA\rules\omni_stealer.yar"

    # สั่ง YARA สแกน Memory ของ PID เป้าหมายโดยตรง
    $result = &$yaraExe $rule $targetPid

    # หากพบ Signature ตรงกัน ให้บันทึกเข้า active-responses.log เพื่อส่งกลับขึ้น Wazuh Server
    if ($result) {
        $logMsg = "YARA-MEM-ALERT: OmniStealer detected in memory of PID $targetPid"
        Add-Content -Path "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log" -Value $logMsg
    }
}
```

#### ขั้นตอนที่ 3: ผูก Active Response บน `Wazuh Manager` (`/var/ossec/etc/ossec.conf`)
```xml
<command>
  <name>yara_mem_scan</name>
  <executable>powershell.exe</executable>
  <extra_args>-ExecutionPolicy Bypass -File "active-response\bin\yara_mem_scan.ps1"</extra_args>
  <timeout_allowed>no</timeout_allowed>
</command>

<active-response>
  <command>yara_mem_scan</command>
  <location>local</location>
  <!-- ทริกเกอร์สแกน RAM ทันทีเมื่อเกิด Rule 100005 (IDE/Discord สั่งรัน Node.js/Python ผิดปกติ) -->
  <rules_id>100005</rules_id>
</active-response>
```

#### ขั้นตอนที่ 4: สร้างกฎยกระดับความรุนแรงสูงสุด (`Level 14`) เมื่อพบ `OmniStealer` ใน RAM
เพิ่มลงใน `/var/ossec/etc/rules/local_rules.xml` บน Wazuh Manager แล้วรัน `systemctl restart wazuh-manager`:

```xml
<group name="yara, memory_scan,">
  <rule id="100010" level="14">
    <decoded_as>ossec</decoded_as>
    <match>YARA-MEM-ALERT: OmniStealer detected</match>
    <description>CRITICAL: YARA detected OmniStealer Signature in Process Memory!</description>
    <mitre>
      <id>T1055</id> <!-- Process Injection -->
    </mitre>
  </rule>
</group>
```
