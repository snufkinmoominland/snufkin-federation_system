# RAG Bundle: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)

> รวมเอกสารหมวดเดียวกันแบบ Self-Contained พร้อม Metadata สำหรับ LangMind RAG

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/01 - Malware Anatomy/Vinci RAT ผ่าน Microsoft Store - กลไก LOTS, AMSI Bypass & ชุดตรวจจับ Sigma-KQL.md | Tags: amsi-bypass, kql, microsoft-store, scheduled-task, seo-poisoning, sigma, vinci-rat | โยงถึง: คู่มือตั้งค่า applocker & wdac ควบคุมแอป microsoft store (intune oma-uri & gpo)]

# 🦠 รับมือมัลแวร์ Vinci RAT ผ่าน Microsoft Store: กลไก LOTS, AMSI Bypass & ชุดตรวจจับ Sigma/KQL

> 🔗 **เชื่อมโยงคู่มือบล็อกแอป Store ระดับองค์กร:** คู่มือตั้งค่า AppLocker & WDAC ควบคุมแอป Microsoft Store (Intune OMA-URI & GPO)

---

## 1. ภาพรวมเหตุการณ์และ Attack Chain (Living off Trusted Sites + SEO Poisoning)

eSentire ตรวจพบแคมเปญแพร่กระจาย **Vinci RAT** โดยไม่พึ่งช่องโหว่ Zero-day แต่อาศัย **"ความเชื่อใจ" (Living off Trusted Sites - LOTS)** ผสานกับ **SEO Poisoning**:
1. **Fake Website & SEO Poisoning (`T1189`):** ดักเหยื่อที่ค้นหาโปรแกรมพื้นฐานอย่าง *Snipping Tool* (ซึ่งติดมากับ Windows อยู่แล้ว), *Microsoft Teams* และ *Roblox*
2. **Signed Installer + Microsoft Store App (`T1553.002`):** พาไปติดตั้งแอปแฝงชื่อ **`Setup Assistant`** บน Microsoft Store เพื่อผ่านด่าน SmartScreen โดยไม่แจ้งเตือน
3. **PowerShell + AMSI Bypass (`T1059.001` / `T1562.001`):** รัน PowerShell แบบหลบเลี่ยง AMSI (`AmsiUtils` / `amsiInitFailed`) ทำให้ Antivirus แบบ Signature มองไม่เห็น
4. **Scheduled Task Persistence (`T1053.005`):** ฝังตัวให้รันซ้ำอัตโนมัติแม้รีบูตเครื่อง แล้วดึง **Vinci RAT** เข้ามาควบคุมเครื่องระยะไกลและขโมยข้อมูล

---

## 2. ชุดกฎตรวจจับพฤติกรรม (Sigma Rules & Defender XDR KQL)

### 2.1 ตรวจจับ PowerShell AMSI Bypass (Event ID 4104 / `DeviceEvents`)

```yaml
title: PowerShell AMSI Bypass Attempt
status: experimental
description: Detects common PowerShell keywords used to bypass AMSI.
logsource:
    product: windows
    category: ps_script
detection:
    selection:
        ScriptBlockText|contains:
            - 'AmsiUtils'
            - 'amsiInitFailed'
            - 'AmsiScanBuffer'
    condition: selection
falsepositives:
    - Security testing tools
level: high
tags:
    - attack.defense_evasion
    - attack.execution
```

```kusto
DeviceEvents
| where ActionType == "PowerShellCommand"
| where AdditionalFields has_any ("AmsiUtils", "amsiInitFailed", "AmsiScanBuffer")
| project Timestamp, DeviceName, AccountName, AdditionalFields
| sort by Timestamp desc
```

### 2.2 ตรวจจับการสร้าง Scheduled Task รัน PowerShell (`schtasks.exe /create`)

```yaml
title: Suspicious Scheduled Task Running PowerShell
status: experimental
description: Detects scheduled task creation executing PowerShell for persistence.
logsource:
    product: windows
    category: process_creation
detection:
    selection_tool:
        Image|endswith: '\schtasks.exe'
        CommandLine|contains: '/create'
    selection_payload:
        CommandLine|contains:
            - 'powershell'
            - 'pwsh'
    condition: selection_tool and selection_payload
level: medium
tags:
    - attack.persistence
    - attack.execution
```

> [!tip] เทคนิคลด False Positive (Correlation)
> แนะนำให้จับคู่ Alert ของ **AMSI Bypass** ที่เกิดก่อนการสร้าง **Scheduled Task** ภายในช่วงเวลา **5–10 นาทีบนเครื่องเดียวกัน** และกรองบัญชีระบบออก (`| where AccountName !in ("SYSTEM", "admin_deploy")`)

---

## 3. ชุด KQL กวาดหาแอป `Setup Assistant` และแอป Store แปลกปลอมทั่วองค์กร

```kusto
// 1. ตรวจจับการสร้างไฟล์ติดตั้งแอป "Setup Assistant"
DeviceFileEvents
| where ActionType in ("FileCreated", "FileModified")
| where FolderPath has_any (@"C:\Program Files\WindowsApps\", @"\AppData\Local\Packages\")
| where FolderPath has_any ("SetupAssistant", "Setup.Assistant", "Setup_Assistant")
    or FileName has_any ("SetupAssistant", "Setup.Assistant")
| project Timestamp, DeviceName, ActionType, FileName, FolderPath, InitiatingProcessFileName

// 2. ล่าแอป Third-party ที่รันจากโฟลเดอร์ WindowsApps (กรองแอปมาตรฐานของ Microsoft ออก)
DeviceProcessEvents
| where FolderPath startswith @"C:\Program Files\WindowsApps\"
| where not(FolderPath has_any ("Microsoft.", "MicrosoftCorporationII.", "MicrosoftWindows.", "Windows.", "Realtek", "IntelCorp", "NVIDIA"))
| summarize ExecutionCount = count(), FirstSeen = min(Timestamp), LastSeen = max(Timestamp)
    by DeviceName, FileName, FolderPath, AccountName
| sort by LastSeen desc

// 3. ตรวจเช็ก Inventory ย้อนหลังผ่าน Defender Vulnerability Management
DeviceTvmSoftwareInventory
| where SoftwareName has_any ("setup_assistant", "setup assistant", "setupassistant")
| project DeviceName, OSPlatform, SoftwareName, SoftwareVersion, SoftwareVendor
```

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/01 - Malware Anatomy/มัลแวร์ Android TZRat - แอบสตรีมหน้าจอผ่าน ADB + scrcpy ขโมย OTP, เกณฑ์ MDM & IR Playbook.md | Tags: accessibility-service, adb, android-malware, banking-trojan, mdm, mobile-security, scrcpy, tzrat | โยงถึง: -]

# 📱 มัลแวร์ Android `TZRat`: กลไกยึด ADB + `scrcpy` แอบสตรีมหน้าจอขโมย OTP แบบไร้แจ้งเตือน, เกณฑ์ MDM & IR Playbook

---

## 1. ความอันตรายระดับวิกฤตของ `TZRat` (ESET Research)

**`TZRat`** คือมัลแวร์ประเภท Remote Access Trojan (RAT) มุ่งเป้าธุรกรรมทางการเงินบน Android ที่แพร่กระจายผ่านไฟล์ `.apk` ปลอมตัวเป็น **Google Chrome** (รวมถึงแอป Calculator / Settings) โดยมีเทคนิคเชิงลึกที่อันตรายกว่ามัลแวร์ทั่วไป 4 ประการ:

1. **ยึดสิทธิ์ ADB ด้วยตัวเองโดยไม่ต้องเสียบสายคอม (`Wireless Debugging Self-Pairing`):**
   - อาศัยสิทธิ์ **Accessibility Services** ที่หลอกขอตั้งแต่แรก แอบเข้าไปกดเปิด *Developer Options* และ *Wireless Debugging* เอง
   - จับคู่กับตัวเองในชื่ออุปกรณ์ **`tz-admin@android`** เปิดพอร์ต **ADB TCP `5555`** จนได้สิทธิ์ระดับ `Shell (UID 2000)`
   - มอบสิทธิ์ `WRITE_SECURE_SETTINGS` ให้ตัวเองแล้วรัน **`scrcpy`** เพื่อถ่ายทอดสดหน้าจอแบบเรียลไทม์ไปยัง C2 (`v3.p9a[.]xyz` ผ่าน WebSocket) **โดยข้ามหน้าต่างขออนุญาต `MediaProjection` และไม่แสดงจุดไฟ/ไอคอนอัดหน้าจอบน Android 14+ เลย!**
2. **เห็นครบทุก OTP และโอนเงินได้ทันที:** เห็นทั้งรหัส SMS OTP, แอป 2FA Authenticator, ยอดเงินในแอปธนาคาร/PromptPay พร้อมสั่งแตะหน้าจออัตโนมัติผ่าน `input tap`
3. **ขโมยและปลดล็อกหน้าจอระยะไกล:** ดักจับรหัส PIN และ Pattern 3×3 เก็บลง `tz_keylog.db` เพื่อนำไป Replay ปลดล็อกเครื่องระยะไกลยามเหยื่อวางโทรศัพท์ทิ้งไว้
4. **กันระบบหลับและต้านทานการลบขั้นสุด:** เล่นไฟล์เสียงความดังต่ำ `1%` วนลูปเพื่อให้ Android มองว่าเป็นแอปเล่นสื่อจะได้ไม่สั่งปิดเบื้องหลัง พร้อมขอสิทธิ์ *Device Administrator* และกดปุ่ม *Cancel / Home* ขัดขวางทันทีเมื่อเหยื่อพยายามกด Uninstall!

---

## 2. เกณฑ์ตรวจจับและป้องกันระดับองค์กร 3 ชั้น (MDM, NDR & SIEM)

### 2.1 นโยบายบังคับใช้บน MDM / UEM (Intune, Workspace ONE, Jamf)
| เกณฑ์การตรวจจับ (Posture) | เหตุผลเชิงเทคนิค | มาตรการบังคับใช้ (Action) |
| :--- | :--- | :--- |
| **`Developer Options / Wireless Debugging = Enabled`** | TZRat ต้องเปิดเพื่อทำ Self-Pairing พอร์ต 5555 | แจ้งเตือน SOC และบังคับปิดผ่าน MDM Restriction Profile |
| **`App Sideloading` (`INSTALL_NON_MARKET_APPS`)** | แพร่กระจายผ่านไฟล์ `.apk` นอกสโตร์เท่านั้น | บล็อก Unknown Sources บนเครื่องบริษัท 100% |
| **Accessibility Services Anomaly** | แอปชื่อ Chrome แต่ Package ไม่ใช่ `com.android.chrome` ขอสิทธิ์นี้ | บังคับใช้ Accessibility Allowlist เฉพาะแอปที่รับรอง |
| **Unauthorized Device Admin** | ขอสิทธิ์เพื่อกันการถอนการติดตั้ง | แจ้งเตือนทันทีที่มีแอปขอ Device Admin นอกเหนือจาก MDM |

### 2.2 กฎ Correlation บน SIEM / NDR
- ตรวจจับเครื่องมือถือในวง Wi-Fi องค์กรที่เปิดพอร์ต **`TCP 5555`** ค้างไว้
- ตรวจจับการเชื่อมต่อออกไปยัง `v3.p9a[.]xyz` หรือทราฟฟิก Unencrypted WebSocket (`ws://`) ปริมาณสูงต่อเนื่อง (สตรีมภาพหน้าจอจาก `scrcpy`) ไปยังโดเมนจดใหม่

---

## 3. ขั้นตอนรับมือฉุกเฉินเมื่อพบเครื่องพนักงานติด `TZRat` (Mobile IR Playbook)

1. **นาทีที่ 0–5 — ตัดการเชื่อมต่อทันที (`Network Isolation`):**
   - สั่งเปิด **Airplane Mode**, ปิด Wi-Fi/Mobile Data และ **ถอดซิมการ์ดออกทันที** (หากมัลแวร์เด้งกลับไม่ให้กดปุ่ม ให้ใส่ถุงกันคลื่น Faraday Bag หรือบล็อก MAC บนระบบ Wi-Fi/NAC และสั่ง Isolate จาก MDM)
   - **ห้ามพิมพ์รหัสผ่านหรือปลดล็อกแอปธนาคารขณะเครื่องยังต่อเน็ตเด็ดขาด!**
2. **นาทีที่ 5–15 — ระงับบัญชีและธุรกรรม (`Identity & Financial Containment`):**
   - ใช้คอมพิวเตอร์เครื่องอื่นสั่ง **Revoke Active Sessions & OAuth Tokens** ทั้งหมดบน Entra ID / Google Workspace และโทรแจ้งธนาคารเพื่อระงับแอป Mobile Banking ชั่วคราวทันที
3. **นาทีที่ 15–60 — ล้างเครื่องระดับโรงงานผ่าน Recovery Mode (`Factory Reset`):**
   - เนื่องจากมัลแวร์ฝังสิทธิ์ ADB Shell และ Device Admin จึงห้ามลบแค่ตัวแอป ต้องสั่ง **Remote Wipe** ผ่าน MDM หรือกดปุ่มเข้า **Recovery Mode** เพื่อทำ Factory Reset เต็มรูปแบบ และ **ห้าม Restore แอปจาก Backup เดิม**
4. **การยกระดับป้องกันถาวร:** เปลี่ยนมาใช้ **Passkey / Hardware Security Key (FIDO2)** แทน SMS OTP เพราะ Physical Key ไม่สามารถถูกขโมยผ่านการแอบดูหน้าจอได้

---

## 4. แม่แบบข้อความแจ้งเตือนพนักงาน (พร้อมก๊อปปี้ส่งใน LINE / MS Teams / Slack)

```text
🚨 [เตือนภัยไซเบอร์] ระวังมัลแวร์ Android ปลอมเป็น Google Chrome แอบดูหน้าจอขโมย OTP!

ขณะนี้พบมัลแวร์ Android ตัวใหม่ (TZRat) ปลอมเป็นไฟล์ติดตั้งแอป Google Chrome หากเผลอติดตั้ง มัลแวร์จะสามารถแอบดูหน้าจอมือถือแบบเรียลไทม์ (โดยไม่ขึ้นสัญลักษณ์อัดหน้าจอ) เพื่อขโมยรหัสผ่าน, OTP และสั่งโอนเงินได้ทันที

✅ 3 ข้อควรระวังสำหรับผู้ใช้ Android:
1. ห้ามโหลดไฟล์ .apk นอก Google Play Store เด็ดขาด (แม้จะเป็นลิงก์ชวนอัปเดต Chrome จากแชตหรือเว็บ)
2. ห้ามกดอนุญาตสิทธิ์ Accessibility (การช่วยเหลือพิเศษ) ให้แอปที่ไม่น่าเชื่อถือหรือแอป Chrome
3. เช็กเครื่องตัวเอง: ไปที่ Settings > Accessibility > Installed Apps ว่ามีแอปแปลกปลอมแอบเปิดสิทธิ์อยู่หรือไม่

⚠️ หากเผลอกดติดตั้งไปแล้ว: ให้เปิด Airplane Mode (โหมดเครื่องบิน) และถอดซิมการ์ดทันที ห้ามเปิดแอปธนาคารหรือพิมพ์รหัสผ่าน แล้วรีบแจ้งทีม IT โดยด่วนครับ/ค่ะ
```

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/01 - Malware Anatomy/มัลแวร์ Mirax Android RAT - กลไก GoldCrypt, Cyrillic Homograph, WebSocket VNC-SOCKS5, กฎ YARA & Python Lab.md | Tags: accessibility-service, android-malware, goldcrypt, homograph-spoofing, mirax-rat, mobile-banking, residential-proxy, scapy, websocket, yara | โยงถึง: คู่มือ reverse engineering มัลแวร์ android เชิงลึก - frida hooking (ssl-okhttp-jca-native), แกะซ่อม dex header & smali]

# 📱 มัลแวร์ `Mirax Android RAT`: กลไก `GoldCrypt`, `Cyrillic Homograph`, `WebSocket VNC/SOCKS5`, กฎ `YARA` & `Python Lab`

> **แหล่งอ้างอิงข่าวกรอง:** รายงานวิจัยเชิงลึกจาก **Group-IB** และ **Cleafy** (อ้างอิง CyberSecurityNews *"Mirax Android RAT Distributed Via Ads in Streaming Apps to Steal Banking Data"*, พ.ย. 2569) เปิดโปงแคมเปญ Malware-as-a-Service (`MaaS`) ชื่อ **Mirax Android RAT** (พบ Campaign Tag ยืนยันตัวตนว่า `aquafina`) ที่แพร่ระบาดในอุปกรณ์ Android หลายพันเครื่องระหว่างมีนาคม–กันยายน 2569 สร้างความเสียหายจากการโอนเงิน Mobile Banking หลายล้านดอลลาร์ พร้อมเปลี่ยนสมาร์ทโฟนเหยื่อเป็น **SOCKS5 Residential Proxy Node**

---

## 1. ห่วงโซ่การโจมตี (`Attack Chain`) & การจับคู่ `MITRE ATT&CK for Mobile`

1. **Initial Access & Gateway Bypass (`T1475`):**
   - ผู้โจมตี **ไม่ได้อัปโหลดมัลแวร์ตัวเต็มขึ้น Google Play โดยตรง** แต่ซื้อโฆษณา (`Malvertising`) ภายในแอปสตรีมมิงวิดีโอ/IPTV ความน่าเชื่อถือต่ำบน Google Play เพื่อหลอกผู้ใช้ให้กดลิงก์ออกไปดาวน์โหลดไฟล์ `.apk` นอกสโตร์ (`Sideloading` เช่น แอปปลอมชื่อ `"TikTok 18+"`)
   - ตัวแอปปลอมทำหน้าที่เป็น **Dropper** หลอกให้ผู้ใช้อนุญาตสิทธิ์ `Install from Unknown Sources` เพื่อดึง Payload หลักลงมาติดตั้ง
2. **Defense Evasion — `GoldCrypt` & `Cyrillic Homograph Spoofing` (`T1406` & `T1622`):**
   - **In-Memory Unpacking:** Payload จริงถูกซ่อนในรูปไฟล์ Encrypted Dalvik Executable (`.dex`) ที่แพ็กด้วย **`GoldCrypt` (Golden Encryption)** ร่วมกับอัลกอริทึม **`RC4`** และ Hardcoded Key โดยจะถอดรหัสตัวเองในหน่วยความจำ (`RAM`) เท่านั้น ทำให้ Antivirus แบบ Signature-based ตรวจไม่เจอ
   - **Homograph Spoofing & Icon Hiding:** ตั้งชื่อแอป Payload ว่า **`"Google Play Services"`** โดยจงใจผสม **อักขระภาษารัสเซีย (`Cyrillic` เช่น `а`, `е`)** ที่หน้าตาเหมือนอักษรละตินทุกประการ แล้วซ่อนไอคอนออกจาก Home Screen / App Drawer หลังติดตั้งเสร็จ
3. **Privilege Escalation — `Accessibility Service Abuse` (`T1626`):**
   - เปิดหน้า WebView หลอกล่อและวนขอสิทธิ์ `android.permission.BIND_ACCESSIBILITY_SERVICE` จนกว่าเหยื่อจะกดยอมรับ ซึ่งเป็นกุญแจระดับรากที่ใช้ทำ **Screen Scraping** (อ่านรหัสผ่าน, ยอดเงิน, ความยาว/รูปแบบ PIN หน้า Lock Screen, และ OTP), **Keylogging**, และทำ **HTML / Black Screen Overlay** บังหน้าจอขณะสั่งโอนเงินอัตโนมัติ (`Automated Fund Transfer - AFT`)
4. **Command & Control (`T1571` & `T1646`):**
   - ซ่อนการเรียกชื่อโดเมน C2 ด้วย **`DNS-over-HTTPS (DoH)`** และใช้ `HTTP Long-polling` เป็นช่องทางสำรอง
   - เปิดการเชื่อมต่อถาวรผ่าน **`WebSocket`** บน 2 พอร์ตเฉพาะทาง:
     - **พอร์ต `8444` (Endpoint `/data`):** ควบคุมและสตรีมหน้าจอเครื่องเหยื่อแบบเรียลไทม์ (`VNC`)
     - **พอร์ต `8445` (Endpoint `/tunnel`):** เปิด **`SOCKS5 Proxy`** เปลี่ยนมือถือเหยื่อให้กลายเป็นฐานยิงทราฟฟิกโจมตีผู้อื่นต่อ (`Residential Proxy Node`)

---

## 2. แนวทางป้องกันสำหรับ SOC, ระบบ MDM/MTD & การเก็บหลักฐานเบื้องต้น

### 2.1 มาตรการป้องกันระดับองค์กร (`BYOD / COPE`) และผู้พัฒนาแอปธนาคาร
- **MDM + Mobile Threat Defense (`MTD`):** บล็อก `Install from Unknown Sources` ในระดับ Work Profile และสร้าง Policy แจ้งเตือน/กักกันทันทีเมื่อมีแอปที่ไม่ได้มาจาก System Partition เรียกร้องสิทธิ์ `BIND_ACCESSIBILITY_SERVICE`
- **Runtime Application Self-Protection (`RASP`):** แอปธนาคารควรฝัง RASP ตรวจจับการอ่านหน้าจอผ่าน Accessibility Service และการวาง `Screen Overlay` ทับซ้อน เพื่อระงับธุรกรรมทันที
- **Network & DNS Inspection:** บล็อกทราฟฟิก `DoH` สาธารณะที่ไม่ได้วิ่งผ่าน DNS Server ขององค์กร (บังคับให้ตกกลับมาเป็น Plaintext DNS เพื่อให้ DNS Firewall จับคู่ Threat Intel ได้) และเขียนกฎ NIDS (`Suricata` / `Snort`) เฝ้าระวัง HTTP Header `Upgrade: websocket` บนพอร์ต `8444` (`/data`) และ `8445` (`/tunnel`)

### 2.2 คำสั่งตรวจสอบและเก็บหลักฐานบนเครื่องต้องสงสัย (`Mobile DFIR Triage`)
```bash
# 1. ตรวจสอบว่ามี Service แปลกปลอมตัวใดได้รับสิทธิ์ Accessibility อยู่ และผูกกับ Package ใด
adb shell dumpsys accessibility

# 2. ค้นหาและดึงไฟล์ APK ต้องสงสัยจากเครื่องออกมาวิเคราะห์แบบออฟไลน์
adb shell pm list packages -f
adb pull /data/app/<suspicious_package_dir>/base.apk ./suspect_dropper.apk
```
- ตรวจไฟล์ `AndroidManifest.xml` หาสิทธิ์ `BIND_ACCESSIBILITY_SERVICE`, `READ_SMS`, `RECEIVE_SMS`, `SYSTEM_ALERT_WINDOW` และตรวจ `/data/data/<package>/shared_prefs/` หาค่าคอนฟิก C2 / RC4 Key

---

## 3. กฎ `YARA Rule` สำหรับสแกนไฟล์ APK / DEX และ Memory Dump ของ `Mirax RAT`

```yara
rule Mirax_Android_RAT_Artifacts {
    meta:
        description = "Detects Mirax Android RAT (Dropper/Payload) based on known strings and C2 endpoints"
        author = "Snufkin Federation Threat Intel"
        date = "2026-11-08"
        threat_level = "High"

    strings:
        // ตรวจจับ Campaign Tag ที่พบในรายงานของ Group-IB
        $campaign_tag = "aquafina" ascii wide

        // ตรวจจับ WebSocket Endpoints ที่ใช้สื่อสารกับ C2 Server
        $c2_endpoint_vnc = "/data" ascii wide
        $c2_endpoint_proxy = "/tunnel" ascii wide

        // ตรวจจับชื่อปลอมและสิทธิ์หลักที่ใช้ยึดเครื่อง
        $fake_service = "Google Play Services" nocase wide
        $accessibility_req = "android.permission.BIND_ACCESSIBILITY_SERVICE" ascii

        // รูปแบบการอัปเกรดโปรโตคอลเป็น WebSocket
        $ws_upgrade = "Upgrade: websocket" ascii

    condition:
        // ตรวจสอบว่าเป็นไฟล์ DEX ('de' = 0x6564) หรือ APK/ZIP ('PK' = 0x4B50)
        (uint16(0) == 0x6564 or uint16(0) == 0x4B50) and
        (
            $accessibility_req and
            (2 of ($c2_endpoint_vnc, $c2_endpoint_proxy, $campaign_tag, $ws_upgrade, $fake_service))
        )
}
```

---

## 4. สคริปต์ Python ดักจับทราฟฟิกเครือข่าย (`Scapy Sniffer`) & ห้องแล็บจำลอง `WebSocket C2` อย่างปลอดภัย

### 4.1 สคริปต์ดักจับสัญญาณ WebSocket ของ Mirax บนพอร์ต `8444 / 8445` (`sniffer.py`)
ต้องติดตั้ง `pip install scapy` และรันด้วยสิทธิ์ `Root / Administrator`:

```python
from scapy.all import sniff, TCP, IP, Raw

def detect_mirax_traffic(packet):
    if packet.haslayer(TCP) and packet.haslayer(IP):
        src_ip = packet[IP].src
        dst_ip = packet[IP].dst
        sport = packet[TCP].sport
        dport = packet[TCP].dport

        mirax_ports = [8444, 8445]
        if sport in mirax_ports or dport in mirax_ports:
            print("[ALERT] Potential Mirax RAT Network Activity!")
            print(f"    [>] Connection: {src_ip}:{sport} --> {dst_ip}:{dport}")

            if packet.haslayer(Raw):
                try:
                    payload = packet[Raw].load.decode(errors='ignore')
                    if "Upgrade: websocket" in payload:
                        print("    [!] Confidence High: WebSocket Upgrade header detected.")
                    if "/data" in payload:
                        print("    [!] Endpoint Match: '/data' (Screen Control/VNC port 8444)")
                    if "/tunnel" in payload:
                        print("    [!] Endpoint Match: '/tunnel' (SOCKS5 Proxy port 8445)")
                except Exception:
                    pass
            print("-" * 50)

if __name__ == "__main__":
    print("[*] Sniffing network traffic for Mirax RAT indicators (Ports 8444, 8445)...")
    print("[*] Press Ctrl+C to stop.")
    # กรณีทดสอบบน localhost ในแล็บ สามารถระบุ iface="lo" (Linux) หรือ Adapter Loopback ได้
    sniff(filter="tcp port 8444 or tcp port 8445", prn=detect_mirax_traffic, store=False)
```

### 4.2 สคริปต์จำลองฝั่ง C2 Server และเครื่องเหยื่อสำหรับทดสอบระบบตรวจจับใน Lab (`pip install websockets`)

#### ก. เซิร์ฟเวอร์จำลองรับสัญญาณ WebSocket บน `127.0.0.1:8444` (`dummy_c2.py`)
```python
import asyncio
import websockets

async def dummy_c2_handler(websocket):
    client_ip, client_port = websocket.remote_address[:2]
    req_path = getattr(websocket, "path", getattr(getattr(websocket, "request", None), "path", "/data"))

    print(f"[+] ได้รับการเชื่อมต่อจำลองจาก {client_ip}:{client_port} | Endpoint Path: {req_path}")
    try:
        async for message in websocket:
            print(f"    [>] ข้อมูลจำลองที่รับได้: {message}")
            await websocket.send("ACK: Server ได้รับข้อมูลจำลองเรียบร้อยแล้ว")
    except websockets.exceptions.ConnectionClosed:
        print(f"[-] การเชื่อมต่อจาก {client_ip} ถูกปิดแล้ว")

async def main():
    print("[*] Dummy WebSocket C2 Lab Online บน 127.0.0.1:8444 ...")
    async with websockets.serve(dummy_c2_handler, "127.0.0.1", 8444):
        await asyncio.Future()

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        print("\n[*] ปิดระบบเซิร์ฟเวอร์จำลอง")
```

#### ข. สคริปต์จำลองทราฟฟิกขาออกจากเครื่องเหยื่อ (`victim_sim.py`)
```python
import asyncio
import websockets

async def simulate_victim():
    uri = "ws://127.0.0.1:8444/data"
    print(f"[*] จำลองการเชื่อมต่อจากเครื่องเหยื่อไปยัง {uri} ...")
    try:
        async with websockets.connect(uri) as websocket:
            print("[+] เชื่อมต่อสำเร็จ (เกิด HTTP Upgrade เป็น WebSocket แล้ว)")
            test_payload = "Mock VNC Screen Metadata for Detection Lab Testing"
            await websocket.send(test_payload)
            response = await websocket.recv()
            print(f"[<] C2 ตอบกลับ: {response}")
    except ConnectionRefusedError:
        print("[-] เชื่อมต่อไม่ได้ กรุณารัน dummy_c2.py ก่อน")

if __name__ == "__main__":
    asyncio.run(simulate_victim())
```
- **วิธีทดสอบใน 3 หน้าต่าง Terminal:** รัน `sniffer.py` (ช่อง 1) ➔ รัน `dummy_c2.py` (ช่อง 2) ➔ รัน `victim_sim.py` (ช่อง 3) จะเห็นตัว Sniffer แจ้งเตือน `WebSocket Upgrade header detected` และ `Endpoint Match: '/data'` ทันทีโดยไม่ต้องใช้มัลแวร์จริง

> 🔗 **อ่านต่อคู่มือแกะโค้ดมัลแวร์ Android ในหน่วยความจำระดับลึก:**
> - คู่มือ Reverse Engineering มัลแวร์ Android เชิงลึก - Frida Hooking (SSL-OkHttp-JCA-Native), แกะซ่อม DEX Header & Smali

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/01 - Malware Anatomy/มัลแวร์ Retadup USB Worm & CoffeeLoader (GPU Sandbox Evasion) - Sysmon, Sigma & YARA.md | Tags: autoit, coffeeloader, gpu-fingerprinting, retadup, sandbox-evasion, sigma, sysmon, usb-worm, yara | โยงถึง: -]

# 🦠 รับมือมัลแวร์ `Retadup` USB Worm คืนชีพ & `CoffeeLoader` (GPU Sandbox Evasion): กฎ Sysmon, Sigma & YARA

---

## 1. ภาพรวมการคืนชีพของบอตเน็ตเก่าผสาน Loader ยุคใหม่ (Kaspersky Threat Research)

หลังจากเจ้าหน้าที่ฝรั่งเศสร่วมกับ Avast กวาดล้างบอตเน็ต **Retadup** ไปกว่า 850,000 เครื่องในปี 2019 ล่าสุดกลุ่มผู้โจมตีได้ **จดทะเบียนโดเมน C2 เดิมที่หมดอายุขึ้นมาใหม่ (Domain Reclaiming / C2 Resurrection)** ทำให้เครื่องเก่าที่ยังไม่เคยล้างระบบ (เช่น เครื่องในสายการผลิตหรือเครือข่ายแยกส่วน **Air-gapped / OT**) ตื่นกลับมารับคำสั่งและแพร่กระจายต่อผ่านแฟลชไดรฟ์ USB โดยเปลี่ยนจากขุดเหรียญคริปโตมาปล่อย **`CoffeeLoader`** ที่มีเทคนิคหลบเลี่ยงขั้นสูง:

1. **USB Propagation (`Retadup`):** ซ่อนโฟลเดอร์จริงด้วยคำสั่ง `attrib +h +s` แล้ววางไฟล์ทางลัด **`.lnk`** ชื่อเดียวกันเพื่อหลอกให้คลิกรันสคริปต์ **`AutoIt3.exe`** (`.au3` / `.a3x`)
2. **GPU Sandbox Evasion & Sleep Obfuscation (`CoffeeLoader`):** โหลดไลบรารีการ์ดจอ (`OpenCL.dll`, `dxgi.dll`, `nvapi64.dll`, `amdxc64.dll`) เพื่อเช็กว่าเครื่องรันอยู่บน VM/Sandbox ที่ไม่มี GPU จริงหรือไม่ พร้อมเข้ารหัสหน่วยความจำตัวเองขณะหลับ (**Sleep Obfuscation**) และทำ Call-Stack Spoofing / Process Injection เข้าโปรเซสระบบ

---

## 2. ไฟล์ตั้งค่า Sysmon v4.90 ดักจับครบ 5 Event IDs (`sysmon-retadup-coffeeloader.xml`)

```xml
<Sysmon schemaversion="4.90">
  <EventFiltering>
    <!-- Event ID 1: จับการรัน AutoIt, การซ่อนไฟล์ด้วย attrib +h +s และการรันผ่าน .lnk -->
    <RuleGroup name="Retadup_Process_Creation" groupRelation="or">
      <ProcessCreate onmatch="include">
        <OriginalFileName condition="is">AutoIt3.exe</OriginalFileName>
        <CommandLine condition="contains all">attrib;+h;+s</CommandLine>
        <Rule groupRelation="and">
          <ParentImage condition="end with">\explorer.exe</ParentImage>
          <Image condition="end with any">\cmd.exe;\powershell.exe;\wscript.exe;\mshta.exe</Image>
          <CommandLine condition="contains any">\.lnk;.a3x;.au3</CommandLine>
        </Rule>
      </ProcessCreate>
    </RuleGroup>

    <!-- Event ID 7: จับโปรเซสในโฟลเดอร์ชั่วคราวหรือ LOLBins แอบโหลด DLL การ์ดจอทำ GPU Sandbox Evasion -->
    <RuleGroup name="CoffeeLoader_GPU_Fingerprinting" groupRelation="and">
      <ImageLoad onmatch="include">
        <ImageLoaded condition="end with any">\OpenCL.dll;\dxgi.dll;\nvapi64.dll;\amdxc64.dll</ImageLoaded>
        <Image condition="contains any">\AppData\;\Temp\;\ProgramData\;\Users\Public\;\rundll32.exe;\regsvr32.exe;\svchost.exe</Image>
      </ImageLoad>
    </RuleGroup>

    <!-- Event ID 8: จับการทำ Process Injection เข้าสู่ System Process -->
    <RuleGroup name="CoffeeLoader_Process_Injection" groupRelation="and">
      <CreateRemoteThread onmatch="include">
        <SourceImage condition="contains any">\AppData\;\Temp\;\ProgramData\;\Users\Public\</SourceImage>
        <TargetImage condition="end with any">\svchost.exe;\dllhost.exe;\explorer.exe;\werfault.exe</TargetImage>
      </CreateRemoteThread>
    </RuleGroup>

    <!-- Event ID 11: จับการสร้างไฟล์ .lnk บนไดรฟ์ USB (D:-H:) หรือในโฟลเดอร์ Startup -->
    <RuleGroup name="Retadup_File_Creation" groupRelation="or">
      <FileCreate onmatch="include">
        <TargetFilename condition="end with any">.au3;.a3x</TargetFilename>
        <Rule groupRelation="and">
          <TargetFilename condition="end with">.lnk</TargetFilename>
          <TargetFilename condition="begin with any">D:\;E:\;F:\;G:\;H:\</TargetFilename>
          <Image condition="is not">C:\Windows\explorer.exe</Image>
        </Rule>
      </FileCreate>
    </RuleGroup>

    <!-- Event ID 13: จับการฝังตัวผ่าน Registry Run Keys -->
    <RuleGroup name="Retadup_Registry_Persistence" groupRelation="and">
      <RegistryEvent onmatch="include">
        <TargetObject condition="contains">\CurrentVersion\Run</TargetObject>
        <Details condition="contains any">\AppData\;\Temp\;\ProgramData\;.au3;.a3x;AutoIt</Details>
      </RegistryEvent>
    </RuleGroup>
  </EventFiltering>
</Sysmon>
```

---

## 3. กฎตรวจจับ Sigma Rules & YARA Rules (Disk + Process Memory)

### 3.1 Sigma Rule: ตรวจจับ `CoffeeLoader` ทำ GPU Enumeration เพื่อหลบเลี่ยง Sandbox (`T1497.001`)
```yaml
title: Potential CoffeeLoader GPU Enumeration for Sandbox Evasion
id: 5d9b2e87-1a4c-4f63-8e2d-7b0c9a3f1e52
status: experimental
logsource:
    category: image_load
    product: windows
detection:
    selection_dll:
        ImageLoaded|endswith:
            - '\OpenCL.dll'
            - '\dxgi.dll'
            - '\nvapi64.dll'
            - '\amdxc64.dll'
    selection_suspicious_process:
        Image|endswith:
            - '\rundll32.exe'
            - '\regsvr32.exe'
            - '\svchost.exe'
            - '\msiexec.exe'
    selection_suspicious_path:
        Image|contains:
            - '\AppData\Local\Temp\'
            - '\AppData\Roaming\'
            - '\Users\Public\'
            - '\ProgramData\'
    filter_known_gpu_apps:
        Image|endswith:
            - '\Discord.exe'
            - '\Slack.exe'
            - '\Teams.exe'
            - '\Code.exe'
            - '\chrome.exe'
            - '\msedge.exe'
    condition: selection_dll and (selection_suspicious_process or (selection_suspicious_path and not filter_known_gpu_apps))
level: high
tags:
    - attack.defense_evasion
    - attack.t1497.001
```

### 3.2 ชุดกฎ YARA สแกนหา `Retadup` และ `CoffeeLoader`
```yara
rule Win_Worm_Retadup_Disk_And_Script {
    meta:
        description = "Detects Retadup USB Worm AutoIt scripts and propagation artifacts"
        severity = "high"
    strings:
        $autoit_hdr = "AU3!EA06" ascii wide
        $attrib_cmd = "attrib +h +s" ascii wide nocase
        $lnk_ext = ".lnk" ascii wide nocase
        $wscript_obj = "WScript.Shell" ascii wide nocase
        $reg_run = "CurrentVersion\\Run" ascii wide nocase
    condition:
        filesize < 5MB and (
            ($autoit_hdr and ($attrib_cmd or $reg_run)) or
            ($attrib_cmd and $lnk_ext and $wscript_obj)
        )
}

rule Win_Loader_CoffeeLoader_Memory_And_Disk {
    meta:
        description = "Detects CoffeeLoader GPU fingerprinting and Native memory allocation indicators"
        severity = "high"
    strings:
        $gpu_dll1 = "OpenCL.dll" ascii wide nocase
        $gpu_dll2 = "dxgi.dll" ascii wide nocase
        $gpu_api1 = "clGetPlatformIDs" ascii
        $gpu_api2 = "clGetDeviceIDs" ascii
        $mem_api1 = "NtAllocateVirtualMemory" ascii
        $mem_api2 = "NtProtectVirtualMemory" ascii
    condition:
        1 of ($gpu_dll*) and 1 of ($gpu_api*) and 1 of ($mem_api*)
}
```
> 💡 **เคล็ดลับการสแกน Memory:** เนื่องจาก `CoffeeLoader` เข้ารหัสตัวเองตอน Sleep ให้ตั้งทริกเกอร์สแกน YARA ในหน่วยความจำ **จังหวะที่โปรเซสกำลังส่งทราฟฟิกเครือข่ายขาออก (C2 Beaconing)** ซึ่งเป็นเสี้ยววินาทีที่ Payload ถูกถอดรหัสออกมาทำงานจริง

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/01 - Malware Anatomy/มัลแวร์ SYS010 & Browser Management Abuse - Sigma, KQL, Remediate-SYS010.ps1 & IR Playbook.md | Tags: browser-management-abuse, incident-response, infostealer, kql, malvertising, meta-ads, powershell, sigma, sys010 | โยงถึง: แม่แบบแจ้งเตือนภัยไซเบอร์องค์กร (email-chat advisory) & แบบทดสอบ security awareness (กรณี sys010)]

# 🦠 ตรวจจับและถอนรากมัลแวร์ SYS010 (`Browser Management Abuse`): Sigma, KQL, `Remediate-SYS010.ps1` & IR Playbook

> 🔗 **เชื่อมโยงชุดสื่อสารพนักงานและแบบทดสอบความตระหนักรู้:** แม่แบบแจ้งเตือนภัยไซเบอร์องค์กร (Email-Chat Advisory) & แบบทดสอบ Security Awareness (กรณี SYS010)

---

## 1. กลไกการทำงานของ SYS010 ทำไมกดลบ Extension เองไม่ได้?

**Bitdefender** ตรวจพบการแพร่ระบาดของ **SYS010** (สายพันธุ์ต่อยอดจาก SYS01 Infostealer) ที่มุ่งเป้าผู้ใช้งานใน **ประเทศไทย** ผ่านโฆษณาบน Facebook / Instagram (**Malvertising**) ที่หลอกแจก *Wallpaper Engine* หรือ *Lively Wallpapers* ฟรี:
1. **Trojanized App ตบตาเหยื่อ:** ตัวโปรแกรมปลอมแสดงภาพพื้นหลังเคลื่อนไหวได้จริงตามโฆษณา ทำให้เหยื่อตายใจไม่ลบทิ้ง
2. **Browser Management Abuse (`T1176` / LotL):** แทนที่จะแก้ไฟล์เบราว์เซอร์ตรงๆ มัลแวร์กลับแอบเขียนคีย์ Windows Registry **`ExtensionInstallForcelist`** และ **`ExtensionSettings`** เพื่อสวมรอยเป็น IT Admin บังคับลงส่วนขยายอันตราย ทำให้หน้า `chrome://extensions/` หรือ `edge://extensions/` ขึ้นข้อความ **`"Installed by your administrator"`** และปุ่ม Remove ถูกปิดตาย!
3. **ขโมย Session Token อีเมลเพื่อยืด Dwell Time (`T1564.008`):** ขโมยคุกกี้ Gmail / Outlook เพื่อดักลบอีเมลแจ้งเตือนความปลอดภัย (`Security Alert`) จาก `@facebookmail.com` / `meta.com` แบบอัตโนมัติ ทำให้ผู้โจมตียึด **Meta Business Manager** ไปผลาญงบโฆษณา (Ad Budget) ได้นานขึ้นโดยที่เจ้าของบัญชีไม่รู้ตัว

---

## 2. ชุดกฎตรวจจับ Sigma Rules (Windows Endpoint & M365 Exchange)

### 2.1 Sigma Rule 1: จับ Process แปลกปลอมแก้คีย์ `ExtensionInstallForcelist`
```yaml
title: Suspicious Browser Extension Force-Install via Policy Registry (SYS010 Style)
id: 7a8b9c0d-1e2f-4a3b-8c5d-6e7f8a9b0c1d
status: experimental
description: Detects non-standard processes modifying Chrome or Edge enterprise policy registry keys to force-install malicious extensions
author: Threat Hunting Team
date: 2026/11/30
tags:
    - attack.persistence
    - attack.defense_evasion
    - attack.t1176
logsource:
    category: registry_set
    product: windows
detection:
    selection_keys:
        TargetObject|contains:
            - '\Policies\Google\Chrome\ExtensionInstallForcelist'
            - '\Policies\Google\Chrome\ExtensionSettings'
            - '\Policies\Microsoft\Edge\ExtensionInstallForcelist'
            - '\Policies\Microsoft\Edge\ExtensionSettings'
    filter_legit_mgmt:
        Image|endswith:
            - '\svchost.exe'
            - '\msiexec.exe'
            - '\gpupdate.exe'
            - '\IntuneManagementExtension.exe'
            - '\CcmExec.exe'
    condition: selection_keys and not filter_legit_mgmt
level: high
```

### 2.2 Sigma Rule 2: จับการสร้าง Inbox Rule ซ่อน/ลบอีเมลแจ้งเตือนจาก Meta หรือ Security
```yaml
title: Suspicious Inbox Rule Hiding Security or Meta Alerts
id: 2b3c4d5e-6f7a-4b8c-9d0e-1f2a3b4c5d6e
status: experimental
description: Detects creation or modification of Exchange Online inbox rules designed to delete or hide security alerts
author: Threat Hunting Team
date: 2026/11/30
tags:
    - attack.defense_evasion
    - attack.t1564.008
logsource:
    product: m365
    service: exchange
detection:
    selection_op:
        Operation:
            - 'New-InboxRule'
            - 'Set-InboxRule'
    selection_action:
        Parameters|contains:
            - 'DeleteMessage'
            - 'SoftDeleteMessage'
            - 'MarkAsRead'
            - 'RSS Feeds'
            - 'Conversation History'
    selection_keywords:
        Parameters|contains:
            - 'facebookmail.com'
            - 'meta.com'
            - 'security'
            - 'alert'
            - 'login'
            - 'ad account'
    condition: selection_op and selection_action and selection_keywords
level: medium
```

---

## 3. ชุดคำสั่ง KQL 4 มิติบน Microsoft Defender XDR (Endpoint & Cloud Email)

```kql
// 1. MDE: ตรวจจับ Process ที่ไม่ใช่เครื่องมือองค์กรเข้ามาเขียน Browser Policy Registry
let LegitMgmtProcesses = dynamic(["svchost.exe", "msiexec.exe", "gpupdate.exe", "IntuneManagementExtension.exe", "CcmExec.exe"]);
DeviceRegistryEvents
| where Timestamp > ago(7d)
| where ActionType in ("RegistryValueSet", "RegistryKeyCreated")
| where RegistryKey has_any (
    @"\Policies\Google\Chrome\ExtensionInstallForcelist",
    @"\Policies\Google\Chrome\ExtensionSettings",
    @"\Policies\Microsoft\Edge\ExtensionInstallForcelist",
    @"\Policies\Microsoft\Edge\ExtensionSettings"
)
| where not(InitiatingProcessFileName in~ (LegitMgmtProcesses))
| project Timestamp, DeviceName, InitiatingProcessAccountName, InitiatingProcessFileName,
          InitiatingProcessCommandLine, RegistryKey, RegistryValueName, RegistryValueData
| sort by Timestamp desc
```

```kql
// 2. MDE: ไล่ล่าตัวติดตั้ง Wallpaper ปลอมและการฝัง Persistence
DeviceProcessEvents
| where Timestamp > ago(7d)
| where (FileName has_any ("wallpaper", "lively") or ProcessCommandLine has_any ("wallpaper", "lively"))
    and FolderPath has_any (@"\Users\", @"\AppData\", @"\Temp\", @"\Downloads\")
| where ProcessCommandLine has_any ("schtasks", "reg add", "ExtensionInstallForcelist", "powershell", "-enc", "cmd.exe")
    or InitiatingProcessFileName has_any ("wallpaper", "lively")
| project Timestamp, DeviceName, AccountName, InitiatingProcessFileName, FileName, ProcessCommandLine, SHA256
| sort by Timestamp desc
```

```kql
// 3. Cloud Email: ตรวจจับการสร้าง Inbox Rule ซ่อนอีเมลแจ้งเตือนบน Exchange Online
CloudAppEvents
| where Timestamp > ago(7d)
| where Application == "Microsoft Exchange Online"
| where ActionType in ("New-InboxRule", "Set-InboxRule")
| extend RawData = tostring(RawEventData)
| where RawData has_any ("DeleteMessage", "SoftDeleteMessage", "MarkAsRead", "RSS Feeds", "Conversation History")
| where RawData has_any ("facebookmail.com", "meta.com", "facebook", "security", "alert", "ad account", "login")
| project Timestamp, AccountDisplayName, ActionType, IPAddress, CountryCode, UserAgent, RawEventData
| sort by Timestamp desc
```

```kql
// 4. Cloud Email: ตรวจจับการสั่งลบอีเมลแบบรัวผิดปกติหรือลบจากหลายประเทศ (Automated Deletion)
CloudAppEvents
| where Timestamp > ago(7d)
| where Application == "Microsoft Exchange Online"
| where ActionType in ("HardDelete", "SoftDelete", "MoveToDeletedItems")
| summarize
    DeleteCount = count(),
    DistinctIPs = make_set(IPAddress, 5),
    Countries = make_set(CountryCode, 5),
    UserAgents = make_set(UserAgent, 3)
    by AccountDisplayName, AccountObjectId, bin(Timestamp, 15m)
| where DeleteCount >= 10 or array_length(Countries) > 1
| sort by DeleteCount desc
```

---

## 4. สคริปต์ PowerShell ตรวจสอบและถอนราก SYS010 แบบ 2 โหมด (`Remediate-SYS010.ps1`)

รองรับโหมดปลอดภัย **`Audit` (ค่าเริ่มต้น — ไม่ลบอะไร)** และโหมด **`-Remediate` (สำรอง `.reg` ไว้ก่อนล้าง Policy + ปิด Scheduled Tasks + ลบ Startup Run Keys)**:

```powershell
[CmdletBinding()]
param (
    [switch]$Remediate
)

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "กรุณารัน PowerShell ด้วยสิทธิ์ Administrator"
    exit 1
}

$backupDir = "C:\Temp\SYS010_Backup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
$modeText  = if ($Remediate) { "REMEDIATION MODE (สำรองข้อมูล + ล้าง Policy & Persistence)" } else { "AUDIT MODE (ตรวจสอบอย่างเดียว)" }
Write-Host "=== เริ่มต้นการทำงาน: $modeText ===" -ForegroundColor Cyan

if ($Remediate) {
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    Get-Process -Name "chrome", "msedge" -ErrorAction SilentlyContinue | Stop-Process -Force
}

# 1. ตรวจสอบและล้าง Browser Policy Registry Keys
$policyPaths = @(
    "HKLM:\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist",
    "HKCU:\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist",
    "HKLM:\SOFTWARE\Policies\Google\Chrome\ExtensionSettings",
    "HKCU:\SOFTWARE\Policies\Google\Chrome\ExtensionSettings",
    "HKLM:\SOFTWARE\Policies\Microsoft\Edge\ExtensionInstallForcelist",
    "HKCU:\SOFTWARE\Policies\Microsoft\Edge\ExtensionInstallForcelist",
    "HKLM:\SOFTWARE\Policies\Microsoft\Edge\ExtensionSettings",
    "HKCU:\SOFTWARE\Policies\Microsoft\Edge\ExtensionSettings"
)

foreach ($path in $policyPaths) {
    if (Test-Path $path) {
        Write-Host "[!] พบ Policy: $path" -ForegroundColor Red
        Get-ItemProperty -Path $path | Select-Object * -ExcludeProperty PSPath, PSParentPath, PSChildName, PSDrive, PSProvider | Format-List
        if ($Remediate) {
            $regPath  = $path -replace "HKLM:\\", "HKLM\" -replace "HKCU:\\", "HKCU\"
            $safeName = ($regPath -replace "\\", "_") + ".reg"
            reg export $regPath "$backupDir\$safeName" /y | Out-Null
            Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "    [+] สำรองข้อมูลและลบ Policy เรียบร้อยแล้ว" -ForegroundColor Green
        }
    }
}

# 2. ตรวจสอบและปิด Scheduled Tasks น่าสงสัย
$suspiciousPathRegex = '(?i)(\\AppData\\|\\Temp\\|\\Users\\Public\\|wallpaper|lively)'
foreach ($task in (Get-ScheduledTask | Where-Object { $_.State -ne 'Disabled' })) {
    foreach ($action in $task.Actions) {
        $exec = "$($action.Execute) $($action.Arguments)"
        if ($exec -match $suspiciousPathRegex) {
            Write-Host "[!] พบ Scheduled Task น่าสงสัย: $($task.TaskName) -> $exec" -ForegroundColor Red
            if ($Remediate) {
                Disable-ScheduledTask -TaskName $task.TaskName -TaskPath $task.TaskPath | Out-Null
                Write-Host "    [+] สั่ง Disable Task เรียบร้อยแล้ว" -ForegroundColor Green
            }
        }
    }
}

# 3. ตรวจสอบและลบ Startup Registry Run Keys
foreach ($runKey in @("HKCU:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run")) {
    if (Test-Path $runKey) {
        $props = Get-ItemProperty -Path $runKey
        $props.PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object {
            if ($_.Value -match $suspiciousPathRegex) {
                Write-Host "[!] พบ Startup Entry น่าสงสัยใน ${runKey}: $($_.Name) = $($_.Value)" -ForegroundColor Red
                if ($Remediate) {
                    "$($_.Name) = $($_.Value)" | Out-File -FilePath "$backupDir\Removed_RunKeys.txt" -Append
                    Remove-ItemProperty -Path $runKey -Name $_.Name -Force
                    Write-Host "    [+] ลบ Startup Entry เรียบร้อยแล้ว" -ForegroundColor Green
                }
            }
        }
    }
}
```

---

## 5. Enterprise Incident Response Playbook & การล็อก GPO ระยะยาว

- **Phase 1 — Containment (ภายใน 30 นาที):**
  - สั่ง `Isolate Device` บน EDR
  - เตะ Session ทันทีทั้ง **M365 (`Revoke-MgUserSignInSession`)** และ **Google Workspace (`Admin Console > Users > Security > Sign-in cookies > Reset`)**
  - ให้ทีม Marketing ใช้เครื่องสะอาดเข้า **Meta Business Settings** เพื่อระงับแคมเปญโฆษณาผิดปกติ อายัด Payment Method ชั่วคราว และเตะ Active Sessions แปลกปลอม
- **Phase 2 — Eradication:** รัน `.\Remediate-SYS010.ps1 -Remediate`, เปิด `chrome://policy` กด `Reload policies` แล้วลบส่วนขยายที่ค้างออก พร้อมลบ Inbox Rules / OAuth Apps แปลกปลอมบนอีเมล
- **Phase 3 — Recovery:** หากเป็นเครื่อง Admin/ผู้ถือบัตรโฆษณาแนะนำให้ **Wipe & Re-image** (หากเลือก Cleanup ให้รัน `gpupdate /force` ดึง GPO องค์กรกลับมาก่อนปลด Isolation) กู้คืนอีเมลที่ถูกลบจาก **Recoverable Items (`Purges`) / Google Vault** และยื่นขอคืนเงินกับ Meta Support
- **Phase 4 — Hardening ระยะยาว:** ตั้งค่า GPO / Intune **`ExtensionInstallBlocklist = *`** บล็อกส่วนขยายทั้งหมดเป็นค่าเริ่มต้น แล้วอนุญาตเฉพาะส่วนขยายที่อนุมัติใน **`ExtensionInstallAllowlist`** เท่านั้น

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/01 - Malware Anatomy/รับมือภัย Proxyware แฝงไฟล์เกมเถื่อนบน Windows - การไล่ล่าด้วย netstat-taskkill & ซ่อมไฟล์ระบบ DISM-SFC.md | Tags: dfir, dism, netstat, proxyware, residential-proxy, sfc, taskkill, windows-malware | โยงถึง: คู่มือ hardening windows สกัดมัลแวร์ & สคริปต์แฝง - pua, firewall outbound, ปิด wsh & ถอน powershell 2]

# 🕵️‍♂️ รับมือภัย `Proxyware` แฝงไฟล์เกมและซอฟต์แวร์ปลอมบน Windows: การไล่ล่าด้วย `netstat`/`taskkill` & ซ่อมระบบด้วย `DISM`/`SFC`

> **แหล่งอ้างอิงข่าวกรอง:** คำเตือนจาก Microsoft (*"Microsoft Warns Fake Game Downloads Spreading Proxyware on Windows"*) เกี่ยวกับแคมเปญหลอกให้ดาวน์โหลดตัวติดตั้งเกมและซอฟต์แวร์ละเมิดลิขสิทธิ์ (`Crack` / `Keygen`) เพื่อฝัง **Proxyware** เปลี่ยนเครื่องเหยื่อให้กลายเป็น **Residential Proxy Node**

---

## 1. กลไกการโจมตีและผลกระทบต่อผู้ใช้ & องค์กร (BYOD)

1. **Social Engineering ให้ปิดเกราะเอง:** โพสต์แจกไฟล์ Crack บน Forum, Torrent และ Social Media มักแนบคำแนะนำหลอกให้ผู้ใช้ **ปิด Windows Defender ก่อนติดตั้ง** ทำให้ตัวติดตั้งแอบฝัง `Proxyware` เป็น **Background Service** ได้โดยไม่ถูกขัดขวาง
2. **การขายแบนด์วิดท์และเป็น Dropper ต่อยอด:** มัลแวร์จะลงทะเบียนเครื่องกับ C2 เพื่อขาย IP บ้านจริง (`Residential IP`) และแบนด์วิดท์ให้บุคคลที่สามนำไปใช้โจมตีไซเบอร์ ทำ Credential Stuffing หรือทำเรื่องผิดกฎหมาย (ซึ่งสืบย้อนกลับมาที่ IP ของเจ้าของเครื่อง) และบางแคมเปญยังใช้เป็น **Dropper** ดึง `Infostealer` หรือ `Crypto Clipper` ลงมาซ้ำ
3. **ความเสี่ยงระดับองค์กร (`BYOD Pivot Point`):** หากพนักงานนำโน้ตบุ๊กส่วนตัวที่ติด Proxyware มาต่อ **Corporate VPN** เครื่องนั้นอาจกลายเป็นสะพาน (`Pivot Point`) ให้ผู้ไม่หวังดีเข้าถึงเครือข่ายภายในได้ โดยตรวจจับยากกว่า Ransomware เพราะไม่มีอาการทำลายไฟล์ให้เห็นชัดเจน

---

## 2. ขั้นตอนตรวจสอบและกำจัด `Proxyware` เชิงรุกผ่าน `Command Prompt (Admin)`

### ขั้นตอนที่ 1: เช็กปริมาณเน็ตผิดปกติและไล่ล่าโปรเซสแอบต่อ IP แปลกปลอม (`netstat` + `tasklist`)
เปิด **Command Prompt (`Run as administrator`)** แล้วรันตามลำดับ:

```bat
:: 1. ดูรายการเชื่อมต่อเครือข่ายทั้งหมดพร้อมหมายเลข PID (สังเกตบรรทัด ESTABLISHED ที่ติดต่อไปยัง Foreign Address แปลกๆ)
netstat -ano

:: 2. นำหมายเลข PID ที่น่าสงสัย (สมมติคือ 4321) ไปค้นหาชื่อไฟล์ .exe ต้นเหตุ
tasklist | findstr 4321
```
- นำ IP ปลายทาง (`Foreign Address`) ไปตรวจสอบประวัติใน **AbuseIPDB** หรือ **VirusTotal** และตรวจเทียบกับแท็บ **Performance / Processes / Startup apps** ใน `Task Manager` (`Ctrl + Shift + Esc`)

### ขั้นตอนที่ 2: บังคับฆ่าโปรเซส (`taskkill`) และตามลบไฟล์ต้นทางถาวร
```bat
:: 1. บังคับยุติโปรเซสทันทีด้วยพารามิเตอร์ /F (Force)
taskkill /F /PID 4321

:: 2. ยืนยันว่าโปรเซสไม่เด้งกลับมาใหม่
tasklist | findstr 4321

:: 3. ค้นหาพิกัดซ่อนตัวของไฟล์ .exe ทั่วทั้งไดรฟ์ C: (รวมไฟล์ซ่อน /a)
dir /s /b /a C:\badproxy.exe
```
- เมื่อทราบ Path ต้นทาง (เช่น `C:\Users\<User>\AppData\Local\Temp\badproxy.exe`) ให้ตามไปลบถาวรด้วย **`Shift + Delete`** พร้อมล้างโฟลเดอร์ชั่วคราว (`Win + R` ➔ พิมพ์ `%temp%`) และรัน **Microsoft Defender Full Scan / Offline Scan**

---

## 3. การตรวจสอบและซ่อมแซมไฟล์ระบบ Windows หลังกำจัดมัลแวร์ (`DISM` + `SFC`)

มัลแวร์มักดัดแปลงไฟล์ระบบบางส่วนเพื่อให้ตัวเองรันอัตโนมัติ หลังล้างมัลแวร์แล้วให้รัน 2 คำสั่งมาตรฐานใน **Command Prompt (Admin)** ตามลำดับแล้วรีสตาร์ทเครื่อง 1 ครั้ง:

```bat
:: 1. ดึงอิมเมจต้นฉบับที่สมบูรณ์จากเซิร์ฟเวอร์อัปเดตของ Microsoft มาซ่อมแซมคลังไฟล์ระบบ (ใช้เวลา ~10-15 นาที)
DISM /Online /Cleanup-Image /RestoreHealth

:: 2. สแกนไฟล์ระบบ Windows ทั้งหมดและแทนที่ไฟล์ที่เสียหายทันที
sfc /scannow
```

> 🔗 **ขั้นตอนตั้งค่าป้องกันระยะยาวบน Windows:** คู่มือ Hardening Windows สกัดมัลแวร์ & สคริปต์แฝง - PUA, Firewall Outbound, ปิด WSH & ถอน PowerShell 2.0

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/02 - Digital Forensics (DFIR)/IR & Containment Playbook - รับมือเครื่องติดมัลแวร์ SoftwareOK Python RAT (py_client_dsv2).md | Tags: containment, dfir, incident-response, python-rat, softwareok | โยงถึง: softwareok supply chain attack (q-dir & desktopok) - python rat, sigma, yara, kql & splunk]

# 🚑 Incident Response & Containment Playbook: รับมือเครื่องที่ติด SoftwareOK Python RAT (`py_client_dsv2.py`)

> 🔗 ข้อมูล IoCs และชุดกฎตรวจจับต้นทาง: SoftwareOK Supply Chain Attack (Q-Dir & DesktopOK) - Python RAT, Sigma, YARA, KQL & Splunk

- **ระดับความรุนแรง:** `Critical (P1)` — **เป้าหมาย SLA การกักกัน: ภายใน 15 นาทีหลังตรวจพบ Alert**
- **เหตุผลเร่งด่วน:** ทันทีที่รัน มัลแวร์จะสแกนรายชื่อ AV/EDR บนเครื่องกว่า 1,206 รายการส่งกลับไปยัง C2 (`8.210.69.51:9876`) เพื่อส่ง Second-stage Payload หรือขโมยข้อมูลรับรอง

---

## ลำดับปฏิบัติการ 6 ขั้นตอน (Step-by-Step IR Workflow)

### ขั้นที่ 1: แยกเครื่องออกจากเครือข่ายและปิดกั้น C2 ทันที *(ห้ามเพิ่ง Shutdown/Restart ก่อนเก็บ RAM!)*
1. **Host Isolation:** สั่ง Isolate เครื่องผ่านคอนโซล EDR ทันที (หากไม่มี EDR ให้ตัดสาย LAN/Wi-Fi หรือบล็อก Firewall ขาออกชั่วคราว):
   ```powershell
   New-NetFirewallRule -DisplayName "IR-Block-SoftwareOK-C2" -Direction Outbound -RemoteAddress 8.210.69.51 -Action Block
   ```
2. **Perimeter & DNS Sinkhole:** บล็อก `8.210.69.51:9876` และโดเมน `mail.c1a2.top` บนองค์กร Firewall/Proxy
3. **คงโปรเซสไว้ชั่วคราวก่อนเก็บ RAM:** อย่าเพิ่งสั่ง Kill `pythonw.exe` จนกว่าจะดัมพ์หน่วยความจำในขั้นที่ 2 เสร็จ (ยกเว้นพบการเข้ารหัสไฟล์ Ransomware หรือ Lateral Movement สดๆ)

### ขั้นที่ 2: เก็บหลักฐานดิจิทัลและข้อมูลใน RAM (Forensic Preservation)
1. **Memory Dump:** ใช้ `WinPmem`, `Magnet RAM Capture` หรือ EDR Live Response เก็บภาพจำของ `pythonw.exe` (เพราะ RAT รับคำสั่งมารันในหน่วยความจำโดยตรง)
2. **สคริปต์รวบรวมหลักฐานและค่าแฮช (`SHA-256`):**
   ```powershell
   $EvDir = "C:\IR_Evidence_$($env:COMPUTERNAME)"
   New-Item -ItemType Directory -Path $EvDir -Force | Out-Null

   Get-CimInstance Win32_Process |
       Select-Object ProcessId, ParentProcessId, Name, ExecutablePath, CommandLine |
       Export-Csv "$EvDir\processes.csv" -NoTypeInformation

   Get-NetTCPConnection |
       Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess |
       Export-Csv "$EvDir\network_connections.csv" -NoTypeInformation

   Get-ScheduledTask -TaskName "MicrosoftEdge_dcntel" -ErrorAction SilentlyContinue |
       Export-ScheduledTask | Out-File "$EvDir\MicrosoftEdge_dcntel.xml"

   foreach ($Path in @("C:\ProgramData\Microsoft\DeviceSync", "C:\ProgramData\DeviceSync")) {
       if (Test-Path $Path) {
           Get-ChildItem $Path -Recurse -Force | Get-FileHash -Algorithm SHA256 |
               Export-Csv "$EvDir\malware_hashes.csv" -Append -NoTypeInformation
           Copy-Item -Path $Path -Destination "$EvDir\Artifact_$(Split-Path $Path -Leaf)" -Recurse -Force
       }
   }
   ```

### ขั้นที่ 3: สืบค้นขอบเขตการแพร่กระจายย้อนหลัง 30 วัน (Scope Assessment)
- สแกน SIEM/Firewall หาเครื่องอื่นที่เคยคุยกับ `8.210.69.51` หรือ `mail.c1a2.top`
- **ตรวจ Shared Drive ของทีม IT:** ลบไฟล์ติดตั้ง `Q-Dir*.exe` / `DesktopOK*.exe` ที่แอดมินอาจเซฟเก็บไว้ในคลังรวมเพื่อกันการนำไปลงซ้ำ
- ตรวจหาร่องรอย Post-Exploitation (`lsass.exe` access, Local Admin ใหม่, การเชื่อมต่อไปพอร์ต `445`/`3389`/`5985`)

### ขั้นที่ 4: รีเซ็ตรหัสผ่านและเพิกถอน Session Tokens ทุกบัญชีที่เคยล็อกอินบนเครื่องนั้น
- รีเซ็ตรหัสผ่าน AD / Entra ID (หากเป็นบัญชี Domain Admin ให้รีเซ็ต 2 ครั้งติดกันเพื่อล้าง Kerberos `TGT`)
- สั่ง `Revoke-MgUserSignInSession` เพื่อตัด Refresh Tokens และ Session Cookies ทั้งหมด
- หมุนเวียนรหัส Local Admin (LAPS) รวมถึง SSH Keys / Cloud CLI Tokens (`~/.aws`, `~/.azure`) ที่เก็บในเครื่อง

### ขั้นที่ 5: กำจัดมัลแวร์และฟื้นฟูระบบ (Eradication)
- **มาตรฐานแนะนำสูงสุด:** **Full OS Re-image** จาก Golden Image สำหรับเครื่องของทีม IT, Developer หรือเครื่องที่พบทราฟฟิกคุยกับ C2 สำเร็จแล้ว
- **กรณีล้างแบบ Manual (เฉพาะเครื่องที่เพิ่งรันและยังไม่เชื่อม C2):**
  ```powershell
  Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" |
      Where-Object { $_.CommandLine -match "py_client_dsv2|DeviceSync" } |
      ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
  Unregister-ScheduledTask -TaskName "MicrosoftEdge_dcntel" -Confirm:$false -ErrorAction SilentlyContinue
  Remove-Item -Path "C:\ProgramData\Microsoft\DeviceSync", "C:\ProgramData\DeviceSync" -Recurse -Force -ErrorAction SilentlyContinue
  ```

### ขั้นที่ 6: ตรวจสอบความสะอาดและยกระดับการป้องกัน (Recovery & Hardening)
- รัน YARA + EDR Full Scan ซ้ำก่อนปลด Host Isolation
- ใช้ **WDAC / AppLocker** บล็อกการรัน `python.exe`, `pythonw.exe`, `7zr.exe` จากโฟลเดอร์ที่ผู้ใช้เขียนได้ (`C:\ProgramData\`, `C:\Users\Public\`) และกำหนดให้ลงซอฟต์แวร์ผ่าน Internal Catalog ที่ตรวจ SHA-256 แล้วเท่านั้น

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/02 - Digital Forensics (DFIR)/Volatility 3 - Memory Forensics Framework.md | Tags: dfir, incident-response, malware-analysis, memory-forensics, volatility3 | โยงถึง: master kill chain map - 13 เสาหลักของ kali linux (65 เครื่องมือ), ghidra - software reverse engineering framework]

# 🧠 เครื่องมือที่ 6: Volatility 3 (Memory Forensics Framework)

> เชื่อมโยงกลับสู่แผนที่หลัก: Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)

เครื่องมือแกนหลักในสาย **Digital Forensics & Incident Response (DFIR)** สำหรับวิเคราะห์หน่วยความจำ (Memory Forensics) เพื่อสืบสวนหาหลักฐานที่ซ่อนอยู่บน RAM ซึ่งไม่เคยถูกเขียนลงฮาร์ดดิสก์

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — Volatility 3 (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**Volatility 3** คือเฟรมเวิร์กสำหรับวิเคราะห์ภาพถ่ายหน่วยความจำ (`RAM Dump` / `Memory Image`) แบบเชิงลึก ใช้ตอบคำถามสำคัญในงานสืบสวนว่า:
> *"ณ วินาทีที่เกิดเหตุการณ์ผิดปกติ บนเครื่องเป้าหมายมีโปรเซสใดกำลังรันอยู่ มีการเชื่อมต่อเครือข่ายไปยัง IP ไหน มีมัลแวร์ที่ทำงานเฉพาะในหน่วยความจำ (Fileless Malware) หรือมีการฉีดโค้ดข้ามโปรเซส (Process Injection) ซ่อนอยู่หรือไม่?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
ไฟล์ Memory Dump (เช่น `.raw`, `.mem`, `.vmem`, `.dmp`) เป็นเพียงก้อนข้อมูลไบนารีขนาดใหญ่ที่เรียงต่อกันเป็นไบต์ Volatility 3 แปลข้อมูลดิบเหล่านี้ให้กลับมามีโครงสร้างของระบบปฏิบัติการด้วย 3 กลไก:
- **Symbol Tables (ISF - Intermediate Symbol Format):** ต่างจาก Volatility 2 ที่ต้องระบุชื่อ Profile ของ OS เอง Volatility 3 ใช้ระบบ Symbol Tables (โครงสร้าง Kernel Data Structures ของ Windows, Linux และ macOS) เพื่อค้นหาตัวชี้สำคัญในหน่วยความจำ เช่น `KDBG` หรือโครงสร้าง `EPROCESS` (บน Windows) และ `task_struct` (บน Linux) โดยอัตโนมัติ
- **Virtual-to-Physical Address Translation:** จำลองการทำงานของ MMU / Page Tables ของ CPU เพื่อแปลงที่อยู่หน่วยความจำเสมือน (Virtual Address) ของแต่ละโปรเซสให้ชี้ไปยังตำแหน่งจริงภายในไฟล์ Memory Dump
- **Artifact Reconstruction:** เดินตามรายการเชื่อมโยง (Doubly Linked Lists) ภายใน Kernel เพื่อกู้คืนรายชื่อโปรเซส พอร์ตที่เปิดอยู่ ไดรเวอร์ที่โหลด รวมถึงดึงไฟล์ Executable หรือ DLL ที่ถูกโหลดเข้า RAM ออกมาตรวจสอบย้อนหลังได้

### 3. ชุดคำสั่งหลักและการใช้งานจริง (`vol`)
รูปแบบคำสั่งพื้นฐาน:
```bash
vol -f <ไฟล์_memory_dump> <ชื่อปลั๊กอิน>
```

- **ตรวจสอบข้อมูลพื้นฐานของระบบปฏิบัติการและเวลาที่เก็บข้อมูล:**
  ```bash
  vol -f memory.raw windows.info
  ```
- **ไล่ดูรายการโปรเซสและโครงสร้างลำดับชั้น (Parent-Child Process Tree):**
  ```bash
  vol -f memory.raw windows.pslist
  vol -f memory.raw windows.pstree
  ```
  *(จุดสังเกต: ดูว่ามีโปรเซสระบบเกิดจาก Parent ที่ผิดปกติหรือไม่ เช่น `cmd.exe` หรือ `powershell.exe` ถูกรันออกมาจาก `WINWORD.EXE` หรือ `lsass.exe` มีหลายตัว)*
- **ตรวจสอบการเชื่อมต่อเครือข่ายและพอร์ตที่เปิดค้างอยู่:**
  ```bash
  vol -f memory.raw windows.netscan
  ```
- **ค้นหาร่องรอยการฉีดโค้ดแปลกปลอมในหน่วยความจำ (Code Injection):**
  ```bash
  vol -f memory.raw windows.malfind
  ```
  *(มองหาพื้นที่หน่วยความจำที่มีสิทธิ์ `PAGE_EXECUTE_READWRITE` (`RWX`) และขึ้นต้นด้วย Header ของไฟล์ปฏิบัติการ `MZ` / `4d 5a` หรือ Shellcode)*
- **ดูประวัติคำสั่งที่พิมพ์ใน Command Prompt / PowerShell และดึงไฟล์โปรเซสออกมาวิเคราะห์:**
  ```bash
  vol -f memory.raw windows.cmdline
  vol -f memory.raw -o ./output windows.dumpfiles --pid 1420
  ```

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **เชื่อผลลัพธ์จาก `pslist` เพียงอย่างเดียว:** มัลแวร์ระดับ Rootkit มักใช้วิธีตัดชื่อตัวเองออกจาก Linked List (**DKOM** - Direct Kernel Object Manipulation) ทำให้ `pslist` มองไม่เห็น ต้องใช้ปลั๊กอิน `windows.psscan` (สแกนหาโครงสร้าง `EPROCESS` ทั่วทั้งก้อน RAM โดยตรง) มาเทียบกันเสมอ
- **ขาด Symbol Tables ของ Linux Kernel รุ่นใหม่:** สำหรับ Windows ตัว Volatility 3 ดาวน์โหลด Symbol จาก Microsoft Symbol Server ได้อัตโนมัติ แต่ถ้าวิเคราะห์ Memory Dump ของ Linux จำเป็นต้องสร้างไฟล์ Symbol JSON ให้ตรงกับเวอร์ชัน Kernel เป้าหมายก่อนด้วย `dwarf2json`
- **ละเลยความสมบูรณ์ของไฟล์ Dump (Smearing):** หากเก็บ Memory Dump ขณะที่เครื่องทำงานหนักมาก ข้อมูลใน Page Table กับข้อมูลจริงอาจเปลี่ยนแปลงระหว่างกำลังอ่าน ทำให้ปลั๊กอินบางตัวรายงานข้อมูลไม่ครบถ้วน

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** การวิเคราะห์ด้วย Volatility 3 เป็นการทำงานแบบ Offline บนไฟล์ภาพถ่ายหน่วยความจำ จึงไม่มีผลกระทบต่อเครื่องต้นทาง แต่ผู้โจมตีมักพยายามขัดขวางขั้นตอนการเก็บ Memory Dump (เช่น บล็อกไดรเวอร์ `WinPmem` หรือล้างร่องรอยใน RAM)
- **แนวทางรับมือ:** เปิดใช้งาน **Credential Guard**, **Kernel-mode Hardware-enforced Stack Protection**, บล็อก Vulnerable Drivers (ป้องกัน BYOVD), ตรวจจับพฤติกรรม Process Injection (`CreateRemoteThread`, `VirtualAllocEx`) ผ่าน EDR และเตรียม Incident Response Playbook ให้เก็บ Memory Dump ได้อย่างรวดเร็วเมื่อเกิดเหตุ

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **LiME / WinPmem — เครื่องมือต้นน้ำสำหรับเก็บภาพถ่ายหน่วยความจำก่อนส่งให้ Volatility**
   - Volatility เป็นเครื่องมือ "วิเคราะห์" ไม่ใช่ตัว "ดูดข้อมูลจากเครื่องสด" หน้างานจริงต้องใช้ **LiME** บนฝั่ง Linux หรือ **WinPmem / DumpIt** บนฝั่ง Windows เพื่อดึงข้อมูลทั้งหมดจาก RAM ออกมาเป็นไฟล์ `.raw` หรือ `.lime` ก่อน
2. **`strings` / YARA — ตัวตรวจสอบรวดเร็วหน้าด่านและค้นหาลายเซ็นมัลแวร์ในไฟล์ Dump**
   - ก่อนรันปลั๊กอินเชิงลึก มักใช้ `strings -el memory.raw | grep -i "http"` เพื่อกวาดหา URL/IP อย่างรวดเร็ว หรือใช้ `yara` (รวมถึงปลั๊กอิน `yarascan`) ยิงกฎตรวจจับเพื่อชี้เป้าว่ามัลแวร์ซ่อนอยู่ใน PID ใด
3. **Autopsy / The Sleuth Kit — ตัวคู่ขนานสำหรับวิเคราะห์หลักฐานบนฮาร์ดดิสก์ (Disk Forensics)**
   - Volatility เห็นเฉพาะข้อมูลชั่วคราวใน RAM ส่วน **Autopsy** ใช้ตรวจสอบหลักฐานถาวรบนดิสก์ (ประวัติเบราว์เซอร์, Registry, Event Logs, ไฟล์ที่ถูกลบ) การนำไทม์ไลน์จาก RAM มาประกบกับ Disk ทำให้เห็นภาพเหตุการณ์ครบถ้วน
4. **Ghidra / `binwalk` — ตัวต่อยอดปลายน้ำสำหรับแกะไส้ในไฟล์ที่สกัดออกมาจาก RAM**
   - เมื่อสกัดไฟล์ต้องสงสัยออกมาด้วย `windows.dumpfiles` หรือ `windows.malfind` แล้ว ส่งต่อให้ `binwalk` หรือเปิดใน **Ghidra** เพื่อ Disassemble/Decompile อ่านโค้ดการทำงานจริงของมัลแวร์

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/02 - Digital Forensics (DFIR)/การล่ามัลแวร์ Memory-Resident (TGR-STA-0049) - กฎ YARA, Invoke-YaraHuntAndDump.ps1 & แกะไฟล์ .dmp ด้วย FLOSS-WinDbg-CAPA.md | Tags: Requires, capa, dbghelp, dfir, floss, memory-forensics, minidump, tgr-sta-0049, windbg, yara | โยงถึง: กลุ่มภัยคุกคาม tgr-sta-0049 (earth alux) - มัลแวร์ perfectpioneer & kukurat อำพราง c2 ผ่าน http-3 quic, ghidra - software reverse engineering framework]

# 🔬 คู่มือล่ามัลแวร์ใน RAM (`Memory-Resident RAT`): กฎ YARA, `Invoke-YaraHuntAndDump.ps1` & การแกะไฟล์ `.dmp` ด้วย FLOSS / WinDbg / CAPA

> 🔗 **เชื่อมโยงข่าวกรองและการสกัด QUIC C2 ระดับเครือข่าย:** กลุ่มภัยคุกคาม TGR-STA-0049 (Earth Alux) - มัลแวร์ PerfectPioneer & KUKURAT อำพราง C2 ผ่าน HTTP-3 QUIC

---

## 1. ชุดกฎ YARA สแกนได้ทั้งไฟล์บนดิสก์และ Live Process Memory (`tgr_sta_0049_hunt.yar`)

ออกแบบโดย **ไม่ผูกติดกับ `filesize` หรือ `pe.imports()`** เพื่อให้ยิงสแกนทะลุเข้าไปในหน่วยความจำของโปรเซสที่กำลังรันอยู่ (`w3wp.exe`, `rundll32.exe`, `dllhost.exe`) ได้ทันที:

```yara
rule TGR_STA_0049_HTTP3_QUIC_RAT_Implant {
    meta:
        description = "Detects Windows implants combining HTTP/3 (QUIC) transport with process injection"
        threat_actor = "TGR-STA-0049"
        malware_family = "KUKURAT / PerfectPioneer"
        scan_target = "Disk and Process Memory"
    strings:
        $alpn_h3_wire = { 02 68 33 }
        $alpn_h3_draft = "h3-29" ascii wide
        $msquic_api = "MsQuicOpenVersion" ascii
        $msquic_dll = "msquic.dll" ascii wide nocase
        $winhttp_opt = "WinHttpSetOption" ascii
        $winhttp_req = "WinHttpOpenRequest" ascii
        $exec_1 = "CreateProcessA" ascii
        $exec_2 = "CreateProcessW" ascii
        $mem_1 = "VirtualAlloc" ascii
        $mem_2 = "VirtualProtect" ascii
        $mem_3 = "WriteProcessMemory" ascii
        $mem_4 = "NtAllocateVirtualMemory" ascii
    condition:
        (any of ($msquic_*) or (all of ($winhttp_*) and any of ($alpn_h3_*))) and
        any of ($exec_*) and 2 of ($mem_*)
}

rule TGR_STA_0049_PerfectPioneer_Recon_And_Loader {
    meta:
        malware_family = "PerfectPioneer"
    strings:
        $api_1 = "GetProcAddress" ascii
        $api_2 = "LoadLibraryA" ascii
        $api_3 = "LoadLibraryW" ascii
        $api_4 = "VirtualAllocEx" ascii
        $api_5 = "CreateRemoteThread" ascii
        $recon_1 = "nltest /domain_trusts" ascii wide nocase
        $recon_2 = "systeminfo" ascii wide nocase
        $recon_3 = "tasklist /v" ascii wide nocase
        $recon_4 = "quser" ascii wide nocase
        $recon_5 = "net group \"Domain Admins\" /domain" ascii wide nocase
        $stage_1 = "C:\\ProgramData\\" ascii wide nocase
        $stage_2 = "\\AppData\\Local\\Temp\\" ascii wide nocase
        $ipc_pipe = "\\\\.\\pipe\\" ascii wide
    condition:
        2 of ($api_*) and 2 of ($recon_*) and any of ($stage_*, $ipc_pipe)
}

rule TGR_STA_0049_Memory_WebShell_Suo5_Godzilla {
    meta:
        malware_family = "Suo5 / Godzilla"
        scan_target = "Disk and w3wp.exe Memory"
    strings:
        $suo5_1 = "X-Accel-Buffering" ascii wide
        $suo5_2 = "application/octet-stream" ascii wide
        $suo5_3 = "InputStream" ascii wide
        $suo5_4 = "OutputStream" ascii wide
        $godzilla_1 = "System.Reflection.Assembly" ascii wide
        $godzilla_2 = "RijndaelManaged" ascii wide
        $godzilla_3 = "AesCryptoServiceProvider" ascii wide
        $godzilla_4 = "FromBase64String" ascii wide
    condition:
        (3 of ($suo5_*)) or (3 of ($godzilla_*))
}
```

---

## 2. สคริปต์ PowerShell สแกน YARA + ดึง Full Memory Dump ผ่าน `dbghelp.dll` อัตโนมัติ (`Invoke-YaraHuntAndDump.ps1`)

> 🛡️ **เคล็ดลับความปลอดภัยทาง Forensics:**
> 1. **ห้ามสั่ง Kill Process หรือรีบูตเครื่องก่อนดึง Dump เด็ดขาด** เพราะ C2 URL และกุญแจเข้ารหัสของ Reflective RAT อยู่ในหน้า `MEM_PRIVATE` (`RWX`) เท่านั้น
> 2. เรียกฟังก์ชัน `MiniDumpWriteDump` ผ่าน **`dbghelp.dll`** โดยตรงแทน `comsvcs.dll` เพื่อไม่ให้ชนกับกฎป้องกัน LSASS Credential Dumping ของ EDR และข้ามโปรเซสเบราว์เซอร์ปกติ (`chrome`, `msedge`, `firefox`) ที่ใช้ QUIC ตามธรรมชาติ

```powershell
#Requires -RunAsAdministrator
param(
    [string]$YaraExePath  = "$PSScriptRoot\yara64.exe",
    [string]$YaraRulePath = "$PSScriptRoot\tgr_sta_0049_hunt.yar",
    [string]$EvidenceRoot = "C:\DFIR_Evidence_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
)

if (-not (Test-Path $YaraExePath) -or -not (Test-Path $YaraRulePath)) {
    Write-Error "[!] ไม่พบ yara64.exe หรือไฟล์กฎ .yar"; exit 1
}

$DumpDir = Join-Path $EvidenceRoot "MemoryDumps"
New-Item -ItemType Directory -Path $DumpDir -Force | Out-Null
$LogFile = Join-Path $EvidenceRoot "Hunt_Report.csv"
$Results = @()

$DumperCode = @"
using System;
using System.Runtime.InteropServices;
using System.Diagnostics;
using System.IO;

public class ForensicDumper {
    [DllImport("dbghelp.dll", SetLastError = true)]
    public static extern bool MiniDumpWriteDump(IntPtr hProcess, uint ProcessId, SafeHandle hFile, uint DumpType, IntPtr ExceptionParam, IntPtr UserStreamParam, IntPtr CallbackParam);

    public static bool CreateFullDump(int pid, string outputPath) {
        try {
            Process proc = Process.GetProcessById(pid);
            using (FileStream fs = new FileStream(outputPath, FileMode.Create, FileAccess.ReadWrite, FileShare.Write)) {
                return MiniDumpWriteDump(proc.Handle, (uint)pid, fs.SafeFileHandle, 2, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
            }
        } catch { return false; }
    }
}
"@
Add-Type -TypeDefinition $DumperCode -Language CSharp

# 1. สแกนโฟลเดอร์เสี่ยงบนดิสก์
foreach ($Dir in @("C:\inetpub\wwwroot", "C:\Program Files\Microsoft\Exchange Server\V15\FrontEnd\HttpProxy", "C:\ProgramData", "C:\Windows\Temp")) {
    if (Test-Path $Dir) {
        $DiskOut = & $YaraExePath -r -s $YaraRulePath $Dir 2>$null
        foreach ($line in $DiskOut) {
            if ($line) { $Results += [PSCustomObject]@{ Timestamp=(Get-Date -Format "o"); ScanType="Disk"; Target=$Dir; Detail=$line; DumpPath="N/A"; SHA256="N/A" } }
        }
    }
}

# 2. สแกน Live Process Memory (ข้ามเบราว์เซอร์ปกติ) และทำ Full Memory Dump ทันทีที่พบ Match
$ExcludedBrowsers = @("chrome", "msedge", "firefox", "brave", "opera")
$RunningProcs = Get-Process | Where-Object { $_.Id -ne $PID -and $_.Id -gt 4 -and ($ExcludedBrowsers -notcontains $_.ProcessName.ToLower()) }

foreach ($Proc in $RunningProcs) {
    $MemMatch = & $YaraExePath $YaraRulePath $Proc.Id 2>$null
    if (-not [string]::IsNullOrWhiteSpace($MemMatch)) {
        $MatchedRules = ($MemMatch -join " | ")
        $DumpFullPath = Join-Path $DumpDir "$($Proc.ProcessName)_PID$($Proc.Id)_$(Get-Date -Format 'HHmmss').dmp"
        $ok = [ForensicDumper]::CreateFullDump($Proc.Id, $DumpFullPath)
        $hash = if ($ok -and (Test-Path $DumpFullPath)) { (Get-FileHash -Path $DumpFullPath -Algorithm SHA256).Hash } else { "DUMP_FAILED" }
        $Results += [PSCustomObject]@{ Timestamp=(Get-Date -Format "o"); ScanType="ProcessMemory"; Target="$($Proc.ProcessName) ($($Proc.Id))"; Detail=$MatchedRules; DumpPath=$DumpFullPath; SHA256=$hash }
    }
}

if ($Results.Count -gt 0) { $Results | Export-Csv -Path $LogFile -NoTypeInformation -Encoding UTF8 }
```

---

## 3. ขั้นตอนชำแหละไฟล์ `.dmp` บนเครื่อง REMnux / Flare-VM (4 ขั้นตอนครบวงจร)

### 3.1 สกัด Stack Strings & Network IOCs ด้วย `FLOSS` + `strings`
```bash
strings -a -n 6 target_process.dmp > ascii_strings.txt
strings -a -el -n 6 target_process.dmp > unicode_strings.txt
floss target_process.dmp > floss_decoded.txt

# กรองหา URL, QUIC ALPN (h3-29 / msquic) และ Named Pipes
grep -E -i "(https?://|h3-29|msquic|WinHttp|User-Agent:|X-Accel-Buffering)" ascii_strings.txt unicode_strings.txt floss_decoded.txt | sort -u
grep -E -i "(\\\\\.\\pipe\\|Global\\|Local\\)" unicode_strings.txt | sort -u
```

### 3.2 หาหน้าหน่วยความจำ `PAGE_EXECUTE_READWRITE` และตัดแยกไฟล์ PE (`Carving`)
```bash
python3 -m minidump target_process.dmp --memory | grep -i "PAGE_EXECUTE_READWRITE"
```
```python
import re

with open("target_process.dmp", "rb") as f:
    data = f.read()

for count, offset in enumerate(m.start() for m in re.finditer(b"\x4d\x5a", data)):
    if offset + 0x40 < len(data):
        pe_off = int.from_bytes(data[offset + 0x3C : offset + 0x40], "little")
        if 0 < pe_off < 0x1000 and data[offset + pe_off : offset + pe_off + 4] == b"PE\x00\x00":
            out = f"carved_pe_{count}_0x{offset:x}.bin"
            open(out, "wb").write(data[offset : offset + 2 * 1024 * 1024])
            print(f"[+] Extracted PE candidate -> {out}")
```

### 3.3 ตรวจ Call Stack ด้วย `WinDbg` และสแกนขีดความสามารถด้วย Mandiant `CAPA`
- **ใน WinDbg:** รัน `lm` (ดู DLL ปกติ) ➔ `~*k` (หา Thread ที่รันจาก Address ลอยๆ ไม่มีชื่อ Module นำหน้า) ➔ `!address <Address>` ➔ `.writemem C:\Analysis\suspicious_region.bin <Start> <End>`
- **สแกนพฤติกรรมด้วย CAPA:** `capa -v carved_pe_0_0x1a40000.bin` (ระบุการเข้ารหัส AES/ChaCha20, การสร้างท่อ QUIC และ Persistence อัตโนมัติ — แล้วส่งวิเคราะห์ต่อใน Ghidra)

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/02 - Digital Forensics (DFIR)/นิติวิทยาศาสตร์ SAML XML (Golden SAML & XSW), KQL Cross-Log, Wireshark-lxml & สกัดรหัส LSASS ด้วย Volatility 3 + pypykatz.md | Tags: dfir, golden-saml, lsass, lxml, pypykatz, saml-forensics, sentinel-kql, tshark, volatility3, wireshark, xml-signature-wrapping, xsw | โยงถึง: -]

# 🔬 นิติวิทยาศาสตร์ `SAML XML` (`Golden SAML` & `XSW`), `KQL Cross-Log`, `Wireshark`-`lxml` & สกัดรหัส `LSASS` ด้วย `Volatility 3` + `pypykatz`

> **บริบทการสืบสวน:** คู่มือปฏิบัติการเชิงลึกสำหรับนักวิจัย SOC และ Digital Forensics (DFIR) ในการชำแหละการโจมตีระบบยืนยันตัวตนระดับองค์กร (`SAML 2.0 SSO Bypass`, `Golden SAML`, `XML Signature Wrapping`) ตั้งแต่การทำ Cross-Log Correlation บน SIEM, การแกะไฟล์ PCAP ด้วย `Wireshark`/`tshark`/`lxml`, ไปจนถึงการสกัดรหัสผ่านและตั๋ว Kerberos จากหน่วยความจำของเซิร์ฟเวอร์ที่ถูกเจาะด้วย `Volatility 3` และ `pypykatz`

---

## 1. โครงสร้างเชิงลึกของ `SAML XML Assertion` & 5 ยุทธวิธีการดัดแปลงพารามิเตอร์

### 1.1 องค์ประกอบหลักใน `<saml:Assertion>` ที่ Service Provider (`SP`) ใช้ตรวจสอบ
- **`<saml:Issuer>`:** ระบุตัวตนของ Identity Provider (`IdP`) ผู้ออกใบรับรอง
- **`<ds:Signature>`:** ลายเซ็นดิจิทัล (`XML Signature`) รับรองความถูกต้อง (`Integrity`) อ้างอิงไปยังบล็อกที่เซ็นผ่าน `<ds:Reference URI="#[Assertion_ID]">`
- **`<saml:Subject>`:** ระบุตัวตนผู้ใช้งานใน `<saml:NameID>` พร้อม `<saml:SubjectConfirmation>` ที่บรรจุ `InResponseTo` (ผูกกับ Request ID เริ่มต้น) และ `Recipient` (ACS URL ปลายทาง)
- **`<saml:Conditions>`:** กำหนดกรอบเวลาใช้งานผ่าน `NotBefore`, `NotOnOrAfter` และ `<saml:AudienceRestriction>` ระบุ SP ที่มีสิทธิ์ใช้ตั๋วนี้
- **`<saml:AuthnStatement>`:** บันทึกเวลาล็อกอิน (`AuthnInstant`) และวิธีการยืนยันตัวตน (`AuthnContext`)

### 1.2 ยุทธวิธีการโจมตีดัดแปลง SAML (`Manipulation Techniques`) 5 รูปแบบ
1. **XML Signature Wrapping (`XSW`):** ผู้โจมตีดักจับ `SAML Response` ที่มีลายเซ็นถูกต้อง (เช่น ของ User ธรรมดา) แล้วย้าย `<saml:Assertion>` ตัวจริงที่เซ็นแล้วไปซ่อนในโหนดอื่นที่ SP ไม่ได้อ่านค่าสิทธิ์ (เช่น `<saml:Advice>` หรือ `<samlp:Extensions>`) จากนั้นแทรก `<saml:Assertion>` ปลอมที่ระบุสิทธิ์ `Admin` ไว้ด้านบน ทำให้ตัวตรวจลายเซ็นเช็กผ่าน (เพราะไปเช็กตัวที่ซ่อนอยู่) แต่ตัวอ่านสิทธิ์ล็อกอินกลับไปหยิบ Assertion ปลอมมาใช้งาน
2. **Signature Stripping (การถอดลายเซ็น):** ลบบล็อก `<ds:Signature>` ออกทั้งหมดแล้วแก้ `<saml:NameID>` เป็นบัญชีเป้าหมาย เจาะช่องโหว่ SP ที่ตั้งค่าผิดพลาดแบบ *"ตรวจลายเซ็นเฉพาะเมื่อมีลายเซ็นแนบมา (If exists, verify)"*
3. **XML Comment Injection:** ลงทะเบียนอีเมลเช่น `admin@domain.com.attacker.com` แต่แทรก XML Comment คั่นกลาง `<saml:NameID>admin<!-- comment -->@domain.com</saml:NameID>` หากกลไก XML Canonicalization ของ SP ไม่รัดกุม ระบบจะตีความผู้ใช้เป็น `admin@domain.com`
4. **Golden SAML (`Forged SAML Assertion`):** ขโมย `Token-Signing Private Key` ของ IdP (เช่น ดึงกุญแจ `DKM` จากเซิร์ฟเวอร์ `ADFS` แบบเดียวกับแคมเปญ SolarWinds) มาสร้างและเซ็น SAML Assertion ปลอมเองทั้งหมด บายพาส MFA ได้ 100% โดยที่ทราฟฟิกไม่วิ่งผ่าน IdP เลย
5. **Parameter Replay / Session Extension:** นำ Assertion เดิมมาส่งซ้ำ (`Replay`) หรือแก้ `Assertion ID` / `NotOnOrAfter` ในระบบ SP ที่ไม่เก็บแคช ID ที่ใช้งานไปแล้ว

---

## 2. การออกแบบ SIEM Use Cases & ชุดคำสั่ง `KQL` ล่า `Golden SAML` และ `XSW`

### 2.1 Logic การตรวจจับ 2 แกนหลักสำหรับ SOC
- **การตรวจจับ `Golden SAML`:**
  1. *ระยะขโมยกุญแจ (`Pre-Exploitation` บน Active Directory):* เฝ้าระวัง Windows Security **Event ID `4662`** ที่เข้าถึง Object ของ Directory Key Management (`DKM` เช่น `CN=ADFS,CN=Microsoft,CN=Program Data,DC=...`) โดยบัญชีอื่นที่ไม่ใช่ Service Account ของ ADFS Server (ยกระดับเป็น `Critical` ทันที)
  2. *ระยะใช้กุญแจปลอม (`Cross-Log Discrepancy`):* พบการล็อกอินสำเร็จด้วย SAML บนฝั่ง SP (เช่น AWS `ConsoleLogin` SAML 2.0) แต่เมื่อค้นใน ADFS Logs ย้อนหลังกลับ **ไม่พบ Event ID `1200` หรือ `1202`** (Token Issuance)
- **การตรวจจับ `XML Signature Wrapping (XSW)`:**
  1. *ระดับ WAF / DPI (`Malformed SAML Assertion`):* ถอดรหัส Base64 ของ `SAMLResponse` แล้วนับจำนวนโหนด `<saml:Assertion>` > 1, `<ds:Signature>` > 1, หรือมีค่า Attribute `ID` ซ้ำกันในเอกสารเดียว
  2. *ระดับ Application Error Log (`Trial-and-Error Brute-force`):* พบ `Cryptographic Error` / `XML Parsing Exception` / `Signature Validation Failure` ซ้ำๆ (เช่น ≥ 5 ครั้งใน 1 นาทีจาก Source IP เดียวกัน) แล้วตามด้วย `Login Success` ของบัญชีระดับ Admin

### 2.2 ชุดคำสั่ง `KQL` (Microsoft Sentinel) ค้นหา `Golden SAML` ด้วย Cross-Log Discrepancy
เปรียบเทียบบันทึกการเข้าใช้ฝั่ง SP (`AWSCloudTrail`) กับบันทึกการออกตั๋วฝั่ง IdP (`SigninLogs` ของ Microsoft Entra ID):

```kql
// -------------------------------------------------------------------------
// การค้นหาความขัดแย้ง (Log Discrepancy) ระหว่าง SP และ IdP
// สมมติฐาน: Login สำเร็จบน SP ด้วย SAML แต่ไม่พบร่องรอยการออก Token จาก IdP
// -------------------------------------------------------------------------

let timeframe = 1d;
let time_buffer = 15m; // เผื่อความคลาดเคลื่อนของนาฬิการะหว่างสองระบบ

// 1. ดึงข้อมูลการ Login ด้วย SAML ฝั่ง Service Provider (ตัวอย่าง: AWS Console)
let sp_logins = AWSCloudTrail
    | where TimeGenerated >= ago(timeframe)
    | where EventName == "ConsoleLogin"
    | where RequestParameters has "SAML 2.0"
    | where ErrorMessage == ""
    | extend SP_User = tostring(parse_json(userIdentity).principalId)
    | project SP_Time = TimeGenerated, SP_User, SourceIpAddress, EventName;

// 2. ดึงข้อมูลการออก Token ฝั่ง Identity Provider (ตัวอย่าง: Microsoft Entra ID)
let idp_logins = SigninLogs
    | where TimeGenerated >= ago(timeframe + time_buffer)
    | where ResultType == "0" // 0 = Success
    | extend IdP_User = tostring(UserPrincipalName)
    | project IdP_Time = TimeGenerated, IdP_User, AppDisplayName;

// 3. เปรียบเทียบ (Left-Outer Correlation) หา SP Login ที่ไร้ประวัติ IdP Token
sp_logins
    | join kind=leftouter (
        idp_logins
    ) on $left.SP_User == $right.IdP_User
    | where IdP_Time == datetime(null) or (SP_Time - IdP_Time between (0m .. time_buffer))
    | summarize
        TotalIdPLogins = countif(isnotempty(IdP_Time)),
        IdPLogins_Details = make_set(IdP_Time)
        by SP_Time, SP_User, SourceIpAddress
    | where TotalIdPLogins == 0
    | project
        TimeGenerated = SP_Time,
        Compromised_User = SP_User,
        Attacker_IP = SourceIpAddress,
        Alert = "Golden SAML Behavior Detected: SAML Login on SP without corresponding Token Issuance on IdP."
```
- **แนวทางปรับจูนใน SOC จริง:** ปรับการทำ **Identity Mapping** (เช่นใช้ `extract()` จัดรูปชื่อ `Role_Admin_AWS` ให้ตรงกับ `admin@domain.com` ก่อน `join`), จูน `time_buffer` ให้อยู่ในช่วง `5m–15m`, และทำ Exclusion List สำหรับ Service-to-Service Automation

---

## 3. กระบวนการแกะไฟล์ `PCAP` สืบสวนโครงสร้าง `XSW` ด้วย `Wireshark`, `tshark`, `xmllint` & `Python lxml`

### 3.1 การสกัด `SAMLResponse` จากไฟล์ PCAP
- **แบบ Manual บน `Wireshark`:**
  1. ใส่ Display Filter ดัก HTTP POST ไปยัง ACS URL:
     ```text
     http.request.method == "POST" && urlencoded-form.key == "SAMLResponse"
     ```
  2. ขยายส่วน `HTML Form URL Encoded: application/x-www-form-urlencoded` ➔ คลิกขวาที่ Value ของ `SAMLResponse` ➔ `Copy > Value` ➔ นำไปทำ **URL Decode + Base64 Decode** (เช่น ใน CyberChef)
- **แบบอัตโนมัติผ่าน CLI ด้วย `tshark` + Python One-Liner:**
  ```bash
  # 1. สกัดค่า SAMLResponse จากไฟล์ PCAP ขนาดใหญ่
  tshark -r evidence.pcap -Y "http.request.method == POST and urlencoded-form.key == 'SAMLResponse'" -T fields -e urlencoded-form.value > encoded_saml.txt

  # 2. ถอดรหัส URL-Encode และ Base64 ออกมาเป็นไฟล์ XML พร้อมวิเคราะห์
  cat encoded_saml.txt | python3 -c "import sys, urllib.parse, base64; raw = urllib.parse.unquote(sys.stdin.read().strip()); print(base64.b64decode(raw).decode('utf-8', errors='replace'))" > decoded_saml.xml
  ```

### 3.2 การตรวจสอบโครงสร้าง XML อย่างรวดเร็วด้วย `xmllint` + XPath
ตัวอย่างโครงสร้าง `XSW` ที่ซ่อน Assertion จริงไว้ใต้ `<saml:Advice>`:
```xml
<samlp:Response>
    <!-- Assertion ปลอม (ผู้โจมตีสร้างขึ้นเพื่อเอาสิทธิ์ Admin) -->
    <saml:Assertion ID="Forged_Admin_Assertion"> ... </saml:Assertion>
    <saml:Advice>
        <!-- Assertion จริง (ของ User ปกติ ที่มีลายเซ็นถูกต้อง ผู้โจมตีซ่อนไว้ที่นี่) -->
        <saml:Assertion ID="Original_Signed_Assertion">
            <ds:Signature>
                <ds:Reference URI="#Original_Signed_Assertion">...</ds:Reference>
            </ds:Signature>
        </saml:Assertion>
    </saml:Advice>
</samlp:Response>
```
คำสั่งเช็กความผิดปกติทันทีผ่าน CLI:
```bash
# 1. นับจำนวน Assertion ทั้งหมด (หากผลลัพธ์ > 1 ต้องสอบสวนเชิงลึกทันที!)
xmllint --xpath "count(//*[local-name()='Assertion'])" decoded_saml.xml

# 2. ดึงค่า Attribute ID ของทุก Assertion ออกมาเปรียบเทียบกับ ds:Reference URI
xmllint --xpath "//*[local-name()='Assertion']/@ID" decoded_saml.xml
```

### 3.3 สคริปต์ Python `lxml` + XPath ตรวจหาตัวชี้วัด `XSW` อัตโนมัติ (`detect_xsw_indicators.py`)

```python
from lxml import etree
import sys

def detect_xsw_indicators(xml_file_path):
    """
    วิเคราะห์โครงสร้าง SAML XML Tree เพื่อค้นหาตัวชี้วัด XML Signature Wrapping (XSW):
    1. Multiple Assertions (> 1 รายการ)
    2. Wrapper Manipulation (ซ่อน Assertion ไว้ใต้ <Advice> หรือ <Extensions>)
    3. Signature Reference URI Mismatch (ลายเซ็นชี้ไปยัง ID อื่นที่ไม่ใช่ Root Assertion ตัวแรก)
    """
    print(f"[*] กำลังวิเคราะห์โครงสร้าง SAML Payload: {xml_file_path} ...")

    try:
        tree = etree.parse(xml_file_path)
        root = tree.getroot()

        ns = {
            'samlp': 'urn:oasis:names:tc:SAML:2.0:protocol',
            'saml': 'urn:oasis:names:tc:SAML:2.0:assertion',
            'ds': 'http://www.w3.org/2000/09/xmldsig#'
        }

        # Indicator 1: นับจำนวน <saml:Assertion> ทั้งหมด
        all_assertions = root.xpath('//saml:Assertion', namespaces=ns)
        assertion_count = len(all_assertions)
        print(f"[-] จำนวน <saml:Assertion> ทั้งหมดในเอกสาร: {assertion_count}")

        if assertion_count > 1:
            print("    [!] RED FLAG: พบ Assertion มากกว่า 1 รายการ เข้าข่ายเทคนิค XSW แบบซ้อนทับ!")

        # Indicator 2: ค้นหา Assertion ที่ถูกซุกซ่อนในโหนด <Advice> หรือ <Extensions>
        hidden_xpath = '//saml:Advice//saml:Assertion | //samlp:Extensions//saml:Assertion'
        hidden_assertions = root.xpath(hidden_xpath, namespaces=ns)

        if hidden_assertions:
            print(f"    [!] RED FLAG: พบ Assertion ถูกซุกซ่อนอยู่ใต้แท็ก <Advice> หรือ <Extensions> จำนวน {len(hidden_assertions)} รายการ!")
            for element in hidden_assertions:
                hidden_id = element.get('ID', 'No_ID_Found')
                print(f"        -> Hidden Assertion ID: {hidden_id}")

        # Indicator 3: ตรวจสอบว่า ds:Reference URI ชี้ไปที่ ID ใด เทียบกับ Root Assertion
        root_assertions = root.xpath('/samlp:Response/saml:Assertion', namespaces=ns)
        primary_id = root_assertions[0].get('ID', '') if root_assertions else ''

        signatures = root.xpath('//ds:Signature/ds:SignedInfo/ds:Reference', namespaces=ns)
        for sig in signatures:
            ref_uri = sig.get('URI', '').replace('#', '')
            print(f"[-] ลายเซ็นดิจิทัล (ds:Reference) อ้างอิงไปยัง ID: {ref_uri}")
            if primary_id and ref_uri != primary_id:
                print(f"    [!] RED FLAG: ลายเซ็นชี้ไปยัง '{ref_uri}' แต่ Root Assertion ที่ใช้อ่านสิทธิ์คือ '{primary_id}'!")

    except etree.XMLSyntaxError as e:
        print(f"[x] ข้อผิดพลาด: โครงสร้าง XML ผิดรูปแบบ (Malformed XML) - {e}")
    except Exception as e:
        print(f"[x] เกิดข้อผิดพลาดในกระบวนการวิเคราะห์: {e}")

if __name__ == "__main__":
    target = sys.argv[1] if len(sys.argv) > 1 else "decoded_saml.xml"
    detect_xsw_indicators(target)
```

---

## 4. การสกัด Credentials และตั๋ว Kerberos จาก Memory Dump ด้วย `Volatility 3` & `pypykatz`

เมื่อผู้โจมตีทะลวง SSL-VPN เข้ามายึดเซิร์ฟเวอร์ Windows ภายในได้ นักวิเคราะห์ DFIR สามารถเก็บ Full Memory Dump (`server_memory.raw`) มาสกัดร่องรอยบัญชีที่ผู้โจมตีใช้แบบออฟไลน์ได้โดยไม่ต้องรันเครื่องมือบนเครื่องเป้าหมายจริง

### 4.1 ขั้นตอนสกัด Hashes, LSA Secrets และดัมป์ `lsass.exe` ด้วย `Volatility 3`
```bash
# 1. ตรวจสอบความสมบูรณ์ของไฟล์ Memory Dump และข้อมูล OS / Kernel Build
python3 vol.py -f server_memory.raw windows.info

# 2. สกัด Local Account NTLM Hashes จาก Registry Hives (SAM & SYSTEM) รูปแบบ User:RID:LMHash:NTLMHash
python3 vol.py -f server_memory.raw windows.hashdump

# 3. สกัด LSA Secrets (รหัส Service Accounts / Scheduled Tasks) และ Domain Cached Credentials (MSCache)
python3 vol.py -f server_memory.raw windows.lsadump
python3 vol.py -f server_memory.raw windows.cachedump

# 4. ค้นหาหมายเลข PID ของโปรเซส lsass.exe แล้วดัมป์ Memory Space ออกมาเป็นไฟล์ .dmp
python3 vol.py -f server_memory.raw windows.pslist | grep lsass.exe
python3 vol.py -f server_memory.raw windows.memmap --dump --pid <หมายเลข_PID_ที่หาได้>
# ผลลัพธ์จะได้ไฟล์ pid.<PID>.dmp (เช่น pid.568.dmp)

# 5. ตรวจหา Plaintext Credentials ที่ผู้โจมตีเผลอพิมพ์ค้างไว้ใน Command Line / Console History (เช่น PsExec -u -p)
python3 vol.py -f server_memory.raw windows.cmdline
python3 vol.py -f server_memory.raw windows.console
```

### 4.2 การชำแหละไฟล์ `pid.<PID>.dmp` แบบ Cross-Platform ด้วย `pypykatz`
`pypykatz` เป็น Python Implementation ของ Mimikatz ที่รันวิเคราะห์ไฟล์ LSASS minidump บนเครื่องวิเคราะห์ Linux/macOS ได้ทันที:

```bash
# 1. ติดตั้ง pypykatz
pip install pypykatz

# 2. วิเคราะห์โครงสร้างข้อมูลยืนยันตัวตนทั้งหมดใน LSASS (Logon Sessions, MSV1_0, WDigest, Kerberos, DPAPI)
pypykatz lsa minidump pid.568.dmp

# 3. ส่งออกผลลัพธ์เป็น JSON เพื่อค้นหา Cleartext Password ใต้โมดูล wdigest หรือ ssp และส่งเข้า SIEM
pypykatz lsa minidump --json pid.568.dmp > parsed_credentials.json

# 4. สกัดตั๋ว Kerberos (TGT / TGS) ออกมาเป็นไฟล์ .kirbi ([Username].[Domain].kirbi) เพื่อตรวจสอบขอบเขตสิทธิ์และ Ticket Lifetime
pypykatz lsa minidump --extract-tickets pid.568.dmp
```

> ⚠️ **ข้อควรระวังทางนิติวิทยาศาสตร์ดิจิทัล:**
> - **Point-in-Time Integrity:** ข้อมูลใน `LSASS` จะสูญหายทั้งหมดหากมีการรีสตาร์ทเซิร์ฟเวอร์ก่อนทำ Memory Acquisition
> - **Stale Credentials Filtering:** บัญชีบางรายการที่ค้างอยู่ใน LSASS อาจเป็น Session เก่าที่ออกจากระบบไปนานแล้ว นักวิเคราะห์ต้องนำเวลาไปเทียบเคียง (`Correlate`) กับ Windows Security **Event ID `4624` (Logon)** เสมอเพื่อยืนยันว่าบัญชีนั้นถูกใช้งานในช่วงเวลาเกิดเหตุจริง

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/02 - Digital Forensics (DFIR)/แคมเปญแพ็กเกจ NuGet อันตราย & osk.exe DLL Side-loading - Sigma, KQL & Live Triage.md | Tags: dfir, dll-side-loading, kql, lots, nuget, osk-exe, powershell, sigma, supply-chain-attack | โยงถึง: คู่มือป้องกัน ]

# 🟠 แกะรอยแคมเปญแพ็กเกจ NuGet อันตราย & `osk.exe` DLL Side-loading: Sigma, KQL, Hunting & Live Triage

> 🔗 **เชื่อมโยงสถาปัตยกรรมป้องกันระยะยาวฝั่ง DevSecOps:** คู่มือป้องกัน .NET Supply Chain - Private NuGet Feed, Lock File, CycloneDX SBOM & Dependency-Track

---

## 1. ภาพรวมแคมเปญโจมตีนักพัฒนา .NET (Socket Threat Research)

นักวิจัยจาก **Socket** ตรวจพบแพ็กเกจ **NuGet อันตราย 13 รายการ** (แคมเปญยาวนานกว่า 3 เดือน ตั้งแต่ 23 ก.ค. – 4 พ.ย. 2026) ที่ผสาน **Fake Job Assessment** เข้ากับ **Living off Trusted Sites (LoTS)** และ **DLL Side-loading**:
1. **หลอกด้วยแบบทดสอบสมัครงานปลอม:** ส่งโปรเจกต์ทดสอบให้ .NET Developer ซึ่งอ้างอิงแพ็กเกจปลอมในกลุ่ม **WinUI 3 / WPF Components**
2. **ดึง Payload ผ่าน GitHub (`LoTS`):** เมื่อสั่ง Build/Run โค้ดจะดาวน์โหลดมัลแวร์จาก `raw.githubusercontent.com` ซึ่ง Corporate Firewall มักอนุญาตผ่าน
3. **พรางตัวด้วย `osk.exe` (`DLL Side-loading`):** นำไบนารีแท้ของ Microsoft On-Screen Keyboard (`osk.exe`) ไปวางนอก `C:\Windows\System32\` คู่กับไฟล์ `.dll` อันตราย เพื่อหลบเลี่ยง Antivirus/EDR
4. **ความเสี่ยงตกค้างใน Global Cache:** ต่อให้ลบโปรเจกต์ทดสอบทิ้งไปแล้ว แพ็กเกจที่เคย Restore มักยังค้างอยู่ใน `%userprofile%\.nuget\packages` (Windows) หรือ `~/.nuget/packages` (macOS/Linux)

---

## 2. ชุดกฎตรวจจับ Sigma Rules & Defender XDR KQL

### 2.1 Sigma Rule A: ตรวจจับ `osk.exe` รันนอก `System32` หรือโหลด DLL จาก User-Writable Path
```yaml
title: Potential DLL Side-Loading via osk.exe
id: 8b9c1a2d-4f3e-4a1b-9c8d-7e6f5a4b3c2d
status: experimental
description: Detects execution of osk.exe from non-standard directories or loading DLLs from user-writable paths
author: Threat Hunting Team
date: 2026/11/30
logsource:
    category: image_load
    product: windows
detection:
    selection_process:
        Image|endswith: '\osk.exe'
    selection_suspicious_dll_path:
        ImageLoaded|contains:
            - '\Users\'
            - '\AppData\'
            - '\Temp\'
            - '\ProgramData\'
            - '\.nuget\'
    filter_legit_path:
        Image|startswith:
            - 'C:\Windows\System32\'
            - 'C:\Windows\SysWOW64\'
    condition: selection_process and (selection_suspicious_dll_path or not filter_legit_path)
falsepositives:
    - Rare third-party accessibility wrappers (verify digital signature of loaded DLLs)
level: high
tags:
    - attack.defense_evasion
    - attack.t1574.002
```

### 2.2 Sigma Rule B: ตรวจจับ `osk.exe` ออกอินเทอร์เน็ตไปยัง GitHub (`T1102`)
```yaml
title: Suspicious Network Connection by osk.exe to GitHub
id: 3f7a9d1e-2c4b-4e8a-b1f0-9d8c7b6a5e4f
status: experimental
description: Detects osk.exe initiating DNS queries or network connections to GitHub domains
author: Threat Hunting Team
date: 2026/11/30
logsource:
    category: dns_query
    product: windows
detection:
    selection:
        Image|endswith: '\osk.exe'
        QueryName|endswith:
            - 'raw.githubusercontent.com'
            - 'github.com'
            - 'githubusercontent.com'
    condition: selection
falsepositives:
    - None expected (osk.exe does not legitimately query GitHub)
level: critical
tags:
    - attack.command_and_control
    - attack.t1102
```

### 2.3 KQL Queries บน Microsoft Defender XDR / Sentinel
```kql
// Query A: ตรวจจับ osk.exe รันนอก System32 หรือโหลด DLL จาก Path ผู้ใช้
DeviceImageLoadEvents
| where Timestamp > ago(30d)
| where InitiatingProcessFileName =~ "osk.exe"
| where not(InitiatingProcessFolderPath startswith @"C:\Windows\System32\" or InitiatingProcessFolderPath startswith @"C:\Windows\SysWOW64\")
    or FolderPath has_any (@"\AppData\", @"\Temp\", @"\Users\", @"\ProgramData\", @"\.nuget\")
| project Timestamp, DeviceName, AccountName = InitiatingProcessAccountName,
          ProcessPath = InitiatingProcessFolderPath,
          ParentProcess = InitiatingProcessParentFileName,
          LoadedDLL = FileName, LoadedDLLPath = FolderPath, SHA256
| sort by Timestamp desc
```

```kql
// Query B: ตรวจจับการเชื่อมต่อไปยัง raw.githubusercontent.com จาก osk.exe หรือ .NET Build Process
DeviceNetworkEvents
| where Timestamp > ago(30d)
| where RemoteUrl has "raw.githubusercontent.com"
| where InitiatingProcessFileName in~ ("osk.exe", "dotnet.exe", "msbuild.exe", "powershell.exe", "pwsh.exe", "cmd.exe")
| extend SeverityHint = iff(InitiatingProcessFileName =~ "osk.exe", "CRITICAL_OSK_NET", "BUILD_OR_SCRIPT_NET")
| project Timestamp, SeverityHint, DeviceName,
          InitiatingProcessFileName, InitiatingProcessCommandLine,
          InitiatingProcessParentFileName, RemoteUrl, RemoteIP
| sort by SeverityHint asc, Timestamp desc
```

---

## 3. สคริปต์ PowerShell สแกน NuGet Global Cache & Rogue `osk.exe` (`Hunt-NuGetOsk.ps1`)

```powershell
# รันด้วยสิทธิ์ Administrator เพื่อสแกนครบทุก User Profile (รองรับ MDE Live Response / Intune / WinRM)
$MaliciousPackages = @(
    "example-malicious-winui-pkg"
    # เพิ่มรายชื่อแพ็กเกจอันตรายทั้ง 13 รายการจากรายงาน Socket ที่นี่
)

$StartDate = Get-Date "2026-07-23"
$EndDate   = Get-Date "2026-11-30"

Write-Host "=== [1/3] กำลังตรวจสอบ NuGet Global Cache ===" -ForegroundColor Cyan
$UserProfiles  = Get-ChildItem -Path "C:\Users" -Directory -ErrorAction SilentlyContinue
$NuGetFindings = @()

foreach ($Profile in $UserProfiles) {
    $NuGetPath = Join-Path $Profile.FullName ".nuget\packages"
    if (Test-Path $NuGetPath) {
        $Packages = Get-ChildItem -Path $NuGetPath -Directory -ErrorAction SilentlyContinue
        foreach ($Pkg in $Packages) {
            $IsIoCMatch = $MaliciousPackages -contains $Pkg.Name
            $IsSuspiciousKeyword = ($Pkg.Name -match "winui|wpf") -and ($Pkg.CreationTime -ge $StartDate -and $Pkg.CreationTime -le $EndDate)
            if ($IsIoCMatch -or $IsSuspiciousKeyword) {
                $Reason = if ($IsIoCMatch) { "CRITICAL: Matched IoC List" } else { "REVIEW: WinUI/WPF pkg created in campaign window" }
                $NuGetFindings += [PSCustomObject]@{
                    User         = $Profile.Name
                    PackageName  = $Pkg.Name
                    CreationTime = $Pkg.CreationTime
                    Reason       = $Reason
                    Path         = $Pkg.FullName
                }
            }
        }
    }
}
if ($NuGetFindings.Count -gt 0) { $NuGetFindings | Format-Table -AutoSize }

Write-Host "`n=== [2/3] กำลังค้นหา osk.exe นอกโฟลเดอร์ระบบ & ตรวจ Signature DLL ข้างเคียง ===" -ForegroundColor Cyan
$RogueOskFiles = Get-ChildItem -Path "C:\Users", "C:\ProgramData", "C:\Temp" -Filter "osk.exe" -Recurse -Force -ErrorAction SilentlyContinue
foreach ($File in $RogueOskFiles) {
    Write-Host "[!] ALERT: $($File.FullName) | Created: $($File.CreationTime)" -ForegroundColor Red
    $SiblingDlls = Get-ChildItem -Path $File.DirectoryName -Filter "*.dll" -Force -ErrorAction SilentlyContinue
    foreach ($Dll in $SiblingDlls) {
        $Sig = Get-AuthenticodeSignature -FilePath $Dll.FullName
        Write-Host "    -> DLL ร่วมโฟลเดอร์: $($Dll.Name) | Signature: $($Sig.Status) | Signer: $($Sig.SignerCertificate.Subject)"
    }
}

Write-Host "`n=== [3/3] ตรวจสอบ Process osk.exe ที่กำลังทำงานอยู่ ===" -ForegroundColor Cyan
$RunningOsk = Get-CimInstance Win32_Process -Filter "Name = 'osk.exe'" -ErrorAction SilentlyContinue
foreach ($Proc in $RunningOsk) {
    $IsLegitPath = $Proc.ExecutablePath -like "C:\Windows\System32\*" -or $Proc.ExecutablePath -like "C:\Windows\SysWOW64\*"
    if (-not $IsLegitPath) {
        Write-Host "[!] CRITICAL: PID $($Proc.ProcessId) รันจาก Path ผิดปกติ: $($Proc.ExecutablePath)" -ForegroundColor Red
    }
}
```

---

## 4. ขั้นตอนรับมือเหตุเครื่อง Developer ติดเชื้อ & สคริปต์เก็บหลักฐาน (`Live Triage`)

> 🛑 **กฎเหล็ก:** ห้ามสั่ง Shutdown หรือรีบลบไฟล์ทิ้งก่อนเก็บหลักฐาน Volatile Data และต้องถือว่า **Secrets ทุกชิ้นบนเครื่อง Developer รั่วไหลแล้วทั้งหมด**!

1. **Containment:** สั่ง `Isolate Device` ผ่าน EDR (หรือถอดสาย LAN / ปิด Wi-Fi โดยไม่ปิดเครื่อง)
2. **Live Triage Collection:** รันสคริปต์เก็บหลักฐานด้านล่างเพื่อดึง Network, Process/Loaded DLLs, Persistence, Sample `.bin` + SHA-256 และ `.evtx` Logs
3. **Total Credential Rotation:** เพิกถอนและออกใหม่ทันทีทั้ง **GitHub/GitLab/Azure DevOps PAT**, **SSH Keys (`~/.ssh/`)**, **Cloud CLI Credentials (`~/.aws/`, `~/.azure/`, `~/.kube/`)**, API Keys ใน `.env` และรีเซ็ต AD/Entra ID พร้อม Revoke Sessions
4. **Source Code Audit & Re-image:** ตรวจ Git Commit History ย้อนหลัง 3 เดือนของเครื่องนั้นว่ามีการแอบแทรก Backdoor หรือไม่ แล้วทำ **Wipe & Re-image** เครื่องใหม่ทั้งหมด

### สคริปต์ PowerShell เก็บหลักฐานนิติวิทยาศาสตร์เบื้องต้น (`Collect-NuGetOskTriage.ps1`)
```powershell
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$OutDir    = "C:\IR_Triage_$($env:COMPUTERNAME)_$Timestamp"
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# 1. Active Network Connections & DNS Cache
Get-NetTCPConnection | Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess,
    @{N="ProcessName";E={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}} |
    Export-Csv "$OutDir\01_NetworkConnections.csv" -NoTypeInformation
Get-DnsClientCache | Export-Csv "$OutDir\01_DNSCache.csv" -NoTypeInformation

# 2. Running Processes & Loaded Modules ของ osk.exe
Get-CimInstance Win32_Process | Select-Object ProcessId, ParentProcessId, Name, ExecutablePath, CommandLine, CreationDate |
    Export-Csv "$OutDir\02_RunningProcesses.csv" -NoTypeInformation
$OskProc = Get-Process -Name "osk" -ErrorAction SilentlyContinue
if ($OskProc) {
    $OskProc.Modules | Select-Object ModuleName, FileName, FileVersion |
        Export-Csv "$OutDir\02_OskLoadedModules.csv" -NoTypeInformation
}

# 3. Persistence (Registry Run Keys & Scheduled Tasks)
$RegPaths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce",
    "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
    "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce"
)
$RegResults = foreach ($Path in $RegPaths) {
    if (Test-Path $Path) { Get-ItemProperty -Path $Path }
}
$RegResults | Out-File "$OutDir\03_RegistryRunKeys.txt"
Get-ScheduledTask | Where-Object { $_.State -ne "Disabled" } |
    Select-Object TaskName, TaskPath, State, @{N="Execute";E={$_.Actions.Execute}}, @{N="Args";E={$_.Actions.Arguments}} |
    Export-Csv "$OutDir\03_ScheduledTasks.csv" -NoTypeInformation

# 4. เก็บตัวอย่าง Rogue osk.exe + DLLs (เปลี่ยนนามสกุลเป็น .bin กันเผลอรัน) พร้อมคำนวณ SHA256
$SampleDir = "$OutDir\04_Samples"
New-Item -ItemType Directory -Path $SampleDir -Force | Out-Null
$RogueOsk = Get-ChildItem -Path "C:\Users", "C:\ProgramData", "C:\Temp" -Filter "osk.exe" -Recurse -Force -ErrorAction SilentlyContinue
$HashReport = @()
foreach ($File in $RogueOsk) {
    $FilesToCollect = Get-ChildItem -Path $File.DirectoryName -Include "*.exe", "*.dll", "*.ps1", "*.bat" -File -Force -ErrorAction SilentlyContinue
    foreach ($Item in $FilesToCollect) {
        $Hash = (Get-FileHash -Path $Item.FullName -Algorithm SHA256).Hash
        $HashReport += [PSCustomObject]@{ FileName=$Item.Name; OriginalPath=$Item.FullName; SHA256=$Hash; CreationTime=$Item.CreationTime }
        Copy-Item -Path $Item.FullName -Destination "$SampleDir\$($Item.Name)_$($Hash.Substring(0,8)).bin" -Force -ErrorAction SilentlyContinue
    }
}
$HashReport | Export-Csv "$OutDir\04_SampleHashes.csv" -NoTypeInformation

# 5. Export Windows Event Logs (PowerShell, Sysmon & Security)
foreach ($Log in @("Microsoft-Windows-PowerShell/Operational", "Microsoft-Windows-Sysmon/Operational", "Security")) {
    $SafeName = $Log -replace "[/\\]", "_"
    wevtutil epl "$Log" "$OutDir\05_$SafeName.evtx" 2>$null
}
Write-Host "[+] เก็บหลักฐานเสร็จสมบูรณ์ที่: $OutDir" -ForegroundColor Green
```

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/03 - Reverse Eng & Evasion/Ghidra - Software Reverse Engineering Framework.md | Tags: binary-exploitation, decompiler, firmware-analysis, ghidra, malware-analysis, reverse-engineering | โยงถึง: master kill chain map - 13 เสาหลักของ kali linux (65 เครื่องมือ)]

# 🧩 เครื่องมือที่ 10: Ghidra (Software Reverse Engineering Framework)

> เชื่อมโยงกลับสู่แผนที่หลัก: Master Kill Chain Map - 13 เสาหลักของ Kali Linux (65 เครื่องมือ)

แพลตฟอร์มวิศวกรรมย้อนกลับซอฟต์แวร์ระดับมืออาชีพที่พัฒนาโดย **NSA** และเปิดเป็น Open-Source สำหรับแกะซอร์สโค้ดและวิเคราะห์การทำงานภายในของโปรแกรม มัลแวร์ หรือเฟิร์มแวร์โดยไม่ต้องมีโค้ดต้นฉบับ

---

## ส่วนที่ 1: เจาะลึกเครื่องมือหลัก — Ghidra (80%)

### 1. บทบาทหลักและปัญหาที่แก้ไข
**Ghidra** ใช้ตอบคำถามสำคัญเมื่อต้องตรวจสอบไฟล์ปฏิบัติการ (Binary / Executable), มัลแวร์ หรือเฟิร์มแวร์ที่ไม่มีซอร์สโค้ดว่า:
> *"โปรแกรมนี้ทำงานอย่างไรในระดับคำสั่งเครื่อง มีตรรกะซ่อนเร้น (Backdoor/C2) อะไรอยู่ข้างใน และมีจุดบกพร่องด้านการจัดการหน่วยความจำ (เช่น Buffer Overflow, Use-After-Free) ที่นำไปสู่ช่องโหว่ตรงไหน?"*

### 2. กลไกการทำงานเบื้องหลัง (Under the Hood)
เมื่อคอมไพเลอร์แปลงภาษา C/C++ หรือ Rust ให้เป็นไฟล์ไบนารี ชื่อตัวแปรและโครงสร้างระดับสูงจะหายไป เหลือเพียงรหัสเครื่อง (Machine Code) Ghidra ใช้กลไก 3 ชั้นเพื่อย้อนกระบวนการนี้:
- **Loader & Binary Parsers:** อ่านโครงสร้างหัวไฟล์ปฏิบัติการมาตรฐาน (ELF บน Linux, PE บน Windows, Mach-O บน macOS รวมถึง Raw Firmware) เพื่อแยกส่วนโค้ด (`.text`), ข้อมูลคงที่ (`.rodata`), และตารางฟังก์ชันนำเข้า/ส่งออก (Import/Export Tables)
- **Disassembler & SLEIGH Processor Specification:** แปลงไบต์รหัสเครื่องให้เป็นภาษาแอสเซมบลี (Assembly) ตามสถาปัตยกรรม CPU เป้าหมาย (`x86`, `x64`, `ARM`, `MIPS`, `RISC-V`)
- **P-Code & Decompiler Engine:** จุดแข็งที่สุดของ Ghidra คือการแปลง Assembly ของทุกสถาปัตยกรรมให้กลายเป็นภาษากลางที่เรียกว่า **P-Code** ก่อน แล้ววิเคราะห์ Control Flow / Data Flow เพื่อสังเคราะห์กลับมาเป็น **โค้ดเทียมภาษา C (Decompiled C Code)** ที่มนุษย์อ่านเข้าใจตรรกะ `if-else`, `while` ได้เร็วกว่าไล่อ่าน Assembly หลายเท่า

### 3. ขั้นตอนการใช้งานและฟีเจอร์หลัก (CodeBrowser Workflow)
1. **สร้างโปรเจกต์และนำเข้าไฟล์ (`ghidraRun`):**
   - เปิด Ghidra สร้างโปรเจกต์ (`File` ➔ `New Project`) ลากไฟล์ไบนารี (เช่น `target_app` หรือ `malware.exe`) เข้ามา ดับเบิลคลิกเปิดใน **CodeBrowser** และกด **Analyze**
2. **สำรวจโครงสร้างจากหน้าต่างหลัก 4 ส่วน:**
   - **Symbol Tree (ซ้ายบน):** ไล่ดูรายชื่อ `Imports` (ฟังก์ชันระบบที่เรียกใช้ เช่น `strcpy`, `system`, `connect`, `VirtualAlloc`), `Functions` (เริ่มไล่จาก `main` หรือ `entry`), และ `Exports`
   - **Listing View (กลาง):** แสดงโค้ด Assembly พร้อมที่อยู่หน่วยความจำ (Memory Address)
   - **Decompile View (ขวา):** แสดงโค้ดภาษา C ที่แปลงให้แบบเรียลไทม์ตามตำแหน่งเคอร์เซอร์ในหน้าต่าง Assembly
   - **Defined Strings (`Window` ➔ `Defined Strings`):** ค้นหาข้อความ Hardcoded เช่น URL, รหัสผ่าน, คำสั่ง Shell แล้วคลิกกระโดดไปยังฟังก์ชันที่อ้างถึงข้อความนั้น (**XREFs**)
3. **การปรับแต่งโค้ดให้อ่านง่ายขึ้น (Refactoring):**
   - กดปุ่ม `L` บนชื่อตัวแปรหรือชื่อฟังก์ชัน (เช่น `FUN_004011a0`) เพื่อเปลี่ยนชื่อให้สื่อความหมาย (เช่น `check_password` หรือ `decrypt_payload`)
   - กด `Ctrl + L` เพื่อแก้ชนิดข้อมูล (Data Type) ซึ่งจะอัปเดตให้เห็นทั่วทั้งโปรเจกต์ทันที

### 4. ข้อควรระวังและจุดที่มักเข้าใจผิด
- **เชื่อโค้ดในหน้าต่าง Decompiler 100% โดยไม่เช็ก Assembly:** Decompiler เป็นการ "เดาโครงสร้าง" กลับมาจากรหัสเครื่อง บางครั้งอาจแสดงชนิดตัวแปรผิดหรือยุบเงื่อนไขแปลกไป เมื่อวิเคราะห์จุดสำคัญต้องเทียบกับหน้าต่าง Assembly (Listing) ควบคู่กันเสมอ
- **วิเคราะห์ไฟล์ที่ถูกบีบอัดหรือเข้ารหัส (Packed/Obfuscated Binary) ทันที:** หากเปิดไฟล์แล้วเจอฟังก์ชันน้อยผิดปกติ หรือมี Import แค่ `LoadLibrary` กับ `GetProcAddress` แปลว่าไฟล์ถูกแพ็กไว้ (เช่น UPX หรือ Custom Packer) ต้อง Unpack หรือ Dump ออกจากหน่วยความจำก่อนนำเข้า Ghidra
- **สับสนระหว่าง Static Analysis กับ Dynamic Analysis:** Ghidra เป็นเครื่องมือวิเคราะห์แบบอยู่นิ่ง (Static) ไม่ได้รันโปรแกรมจริง โค้ดที่คำนวณค่าตอนรัน (เช่น ถอดรหัส String ในหน่วยความจำ) ต้องใช้ Debugger ช่วยดูค่าจริงควบคู่กัน

### 5. มุมมองฝั่งป้องกันและการตรวจจับ (Detection & Mitigation)
- **ร่องรอยที่เกิดขึ้น:** การวิเคราะห์ด้วย Ghidra ทำงานแบบ Offline บนเครื่องผู้วิเคราะห์จึงไม่สร้างร่องรอยบนระบบต้นทาง แต่ผู้สร้างซอฟต์แวร์/มัลแวร์มักขัดขวางด้วยเทคนิค Anti-Debugging, Control Flow Flattening และการเข้ารหัสข้อความสำคัญ
- **แนวทางรับมือ (ฝั่งผู้พัฒนาซอฟต์แวร์):** ห้ามฝังความลับ (API Keys, Hardcoded Passwords, Private Keys) ไว้ในไบนารีของแอปเด็ดขาดเพราะแกะดูได้เสมอ, เปิดใช้งานกลไกป้องกันระดับคอมไพเลอร์ (**ASLR**, **DEP/NX**, **Stack Canaries**, **RELRO**), และใช้ Code Obfuscation สำหรับโค้ดทรัพย์สินทางปัญญาที่สำคัญ

---

## ส่วนที่ 2: เครือข่ายความสัมพันธ์ การทดแทน และการต่อยอด (20% × 4)

1. **`radare2` / Cutter — ตัวทดแทนสาย Command-Line และแบบน้ำหนักเบาสำหรับงานรวดเร็ว**
   - Ghidra เขียนด้วย Java จึงใช้เวลาเปิดโปรเจกต์และกินแรมค่อนข้างมาก หากต้องการดูโครงสร้างไบนารีอย่างรวดเร็วใน Terminal หรือเขียนสคริปต์อัตโนมัติ มักใช้ `radare2 (r2)` หรือหน้ากาก GUI อย่าง **Cutter** ก่อน
2. **GDB (พร้อมส่วนเสริม `pwndbg` / `GEF`) — ตัวคู่ขนานสาย Dynamic Analysis สำหรับรันดูค่าจริงใน RAM**
   - Ghidra คือการอ่านแผนที่ (Static) ส่วน **GDB** คือการลงพื้นที่จริง (Dynamic) โดยนำ Address ของฟังก์ชันน่าสงสัยจาก Ghidra ไปตั้ง Breakpoint ใน GDB เพื่อดูค่าใน Register (`RAX`, `RIP`, `RSP`) และ Stack ขณะโปรแกรมทำงานจริง
3. **`binwalk` — ตัวเปิดทางต้นน้ำสำหรับแยกไฟล์ซ้อนและแกะเฟิร์มแวร์ก่อนส่งให้ Ghidra**
   - ไฟล์เฟิร์มแวร์ของ Router/IoT (`firmware.bin`) มักรวมระบบไฟล์ไว้ทั้งก้อน ต้องใช้ `binwalk -e firmware.bin` แตกไฟล์ระบบ (`SquashFS`, `JFFS2`) ออกมาก่อน แล้วจึงดึงไบนารีข้างใน (เช่น `/bin/httpd`) ส่งต่อให้ Ghidra
4. **`pwntools` — ตัวต่อยอดปลายน้ำสำหรับเขียนโค้ดโจมตีช่องโหว่ (Exploit Development)**
   - เมื่อใช้ Ghidra และ GDB วิเคราะห์จนเจอช่องโหว่ (เช่น Buffer Overflow) และคำนวณระยะ Offset ได้แล้ว จะใช้ไลบรารี Python ชื่อ `pwntools` สร้าง Payload จัดเรียง ROP Chain เพื่อพิสูจน์ผลกระทบจริง

---
[บริบทเอกสาร | หมวด: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR) | ไฟล์: 07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)/03 - Reverse Eng & Evasion/คู่มือ Reverse Engineering มัลแวร์ Android เชิงลึก - Frida Hooking (SSL-OkHttp-JCA-Native), แกะซ่อม DEX Header & Smali.md | Tags: android-reverse-engineering, dex-carving, dex-header-reconstruction, dfir, frida, jadx, native-hooking, okhttp, openssl, proguard-deobfuscation, smali, ssl-pinning-bypass | โยงถึง: -]

# 🧬 คู่มือ Reverse Engineering มัลแวร์ Android เชิงลึก: `Frida Hooking` (`SSL`/`OkHttp`/`JCA`/`Native`), แกะซ่อม `DEX Header` & `Smali`

> **บริบทการใช้งาน:** คู่มือปฏิบัติการระดับ Byte-Level สำหรับนักวิเคราะห์มัลแวร์และทีม DFIR เพื่อชำแหละมัลแวร์ Android ยุคใหม่ (เช่น `Mirax RAT`) ที่ใช้ Packer เข้ารหัสไฟล์ `.dex` ในหน่วยความจำ (`GoldCrypt` / `RC4`), ทำ `ProGuard/R8 Obfuscation`, ล็อก `SSL Pinning`, ซ่อนการเข้ารหัสในไลบรารี `C/C++ (.so)`, และใช้เทคนิค Anti-Forensics ลบหัวไฟล์ (`DEX Header Wiping`)

---

## 1. ขั้นตอนการแกะโครงสร้าง APK & ชำแหละกลไก `AccessibilityService` ระดับ Code Analysis

1. **Unpacking & Decompiling:**
   - ใช้ **`Apktool`** แตกทรัพยากรและแปลง `AndroidManifest.xml` จาก Binary XML เป็นข้อความปกติ
   - ใช้ **`JADX-GUI`** แปลง `classes.dex` กลับเป็นโค้ด Java (หรือใช้ `Baksmali` แปลงเป็นภาษา `Smali` กรณีโค้ดถูกกวนอย่างหนัก)
2. **ชี้เป้าจุดเริ่มต้นใน `AndroidManifest.xml`:**
   - ค้นหา `<uses-permission android:name="android.permission.BIND_ACCESSIBILITY_SERVICE" />`
   - ค้นหาแท็ก `<service>` ที่ประกาศ `<action android:name="android.accessibilityservice.AccessibilityService" />` เพื่อดูชื่อคลาสหลักของมัลแวร์ (เช่น `com.malware.rat.CoreService`)
3. **3 เมธอดหัวใจที่ต้องตรวจสอบในคลาสที่ `extends AccessibilityService`:**
   - `onServiceConnected()`: จุดตั้งค่า `AccessibilityServiceInfo` ซึ่งมักระบุรายชื่อ **Package Name ของแอปธนาคารเป้าหมาย** ที่ต้องการดักจับ
   - `onAccessibilityEvent(AccessibilityEvent event)`: จุดทำ **Screen Scraping / Keylogging** ผ่าน `event.getSource()` ➔ `AccessibilityNodeInfo` ➔ `getText()` และ `getContentDescription()` เพื่อดูดรหัสผ่าน ยอดเงิน และ OTP
   - `performAction(AccessibilityNodeInfo.ACTION_CLICK)` / `ACTION_SCROLL_FORWARD`: จุดสั่งแตะหน้าจอโอนเงินหรือกดอนุญาตสิทธิ์อัตโนมัติแทนเหยื่อ

---

## 2. ชุดสคริปต์ `Frida Dynamic Instrumentation` ดักจับ C2 และกุญแจเข้ารหัสแบบ Real-Time

รันบนเครื่องวิเคราะห์ในขณะที่ต่อกับอุปกรณ์/Emulator ที่ Root และรัน `frida-server` ไว้แล้วด้วยคำสั่ง:
```bash
frida -U -f <package_name_ของ_malware> -l <script_name>.js --no-pause
```

### 2.1 สคริปต์ปลดล็อก `SSL Pinning` + ดักจับ `java.net.URL` (`ssl_bypass.js`)
```javascript
Java.perform(function() {
    console.log("[*] Starting SSL Pinning Bypass & URL Hook...");

    // 1. สร้าง Fake TrustManager ที่ยอมรับทุก Certificate (รวมถึง Proxy อย่าง Burp Suite)
    var X509TrustManager = Java.use('javax.net.ssl.X509TrustManager');
    var SSLContext = Java.use('javax.net.ssl.SSLContext');

    var TrustManager = Java.registerClass({
        name: 'com.dfirlab.FakeTrustManager',
        implements: [X509TrustManager],
        methods: {
            checkClientTrusted: function(chain, authType) {},
            checkServerTrusted: function(chain, authType) {},
            getAcceptedIssuers: function() { return []; }
        }
    });

    var TrustManagers = [TrustManager.$new()];
    var SSLContext_init = SSLContext.init.overload(
        '[Ljavax.net.ssl.KeyManager;', '[Ljavax.net.ssl.TrustManager;', 'java.security.SecureRandom'
    );

    SSLContext_init.implementation = function(keyManager, trustManager, secureRandom) {
        console.log("[+] Intercepted SSLContext.init(), injecting Fake TrustManager");
        SSLContext_init.call(this, keyManager, TrustManagers, secureRandom);
    };

    // 2. ดักจับ Constructor ของ java.net.URL
    var URL = Java.use('java.net.URL');
    URL.$init.overload('java.lang.String').implementation = function(url_string) {
        console.log("[*] Malware Requesting URL: " + url_string);
        return this.$init(url_string);
    };
});
```

### 2.2 สคริปต์ดักจับ `OkHttp3` โดยไม่ทำให้แอปแครชจาก Stream Consumption (`okhttp_dump.js`)
> ⚠️ **ข้อควรระวังเรื่อง Stream Consumption:** Response Body ใน OkHttp เป็นแบบอ่านได้ครั้งเดียว (`One-shot stream`) ห้ามเรียก `response.body().string()` ตรงๆ ใน Hook เพราะจะทำให้แอปได้รับ Body ว่างเปล่าและแครช ให้ดักที่ `Request$Builder` และ `Response$Builder` แทน (หรือทำ `response.peekBody(...)` / Clone Buffer):

```javascript
Java.perform(function() {
    console.log("[*] Starting OkHttp3 Hook for Forensics Analysis...");

    try {
        // 1. ดักจับขาออกผ่าน Request.Builder
        var RequestBuilder = Java.use('okhttp3.Request$Builder');
        RequestBuilder.build.implementation = function() {
            var request = this.build();
            console.log("\n[OUTBOUND] === OkHttp Request ===");
            console.log("URL: " + request.url().toString());
            console.log("Method: " + request.method());

            var headers = request.headers();
            for (var i = 0; i < headers.size(); i++) {
                console.log("Header -> " + headers.name(i) + ": " + headers.value(i));
            }
            return request;
        };

        // 2. ดักจับขาเข้าผ่าน Response.Builder (ไม่ Consume Response Body Stream)
        var ResponseBuilder = Java.use('okhttp3.Response$Builder');
        ResponseBuilder.build.implementation = function() {
            var response = this.build();
            console.log("\n[INBOUND] === OkHttp Response ===");
            if (response.request() !== null) {
                console.log("URL: " + response.request().url().toString());
            }
            console.log("Status Code: " + response.code());
            return response;
        };
    } catch (e) {
        console.log("[-] OkHttp3 classes not found (อาจถูก ProGuard/R8 Obfuscate): " + e.message);
    }
});
```

#### 🔎 3 เทคนิคตามล่าชื่อคลาส `OkHttp` ที่ถูกทำ `ProGuard / R8 Obfuscation` (เช่น กลายเป็น `a.b.c`)
เมื่อ Obfuscator เปลี่ยนชื่อคลาสและเมธอด แต่ไม่สามารถเปลี่ยน **String Literals** และ **โครงสร้าง Builder Pattern** ได้ ให้เปิด `JADX-GUI` แล้วค้นหาด้วย 3 วิธี:
1. **ค้นหาจาก Unique String Literals:** ค้นหาข้อความ `"unexpected end of stream"`, `"multipart/form-data"`, `"application/x-www-form-urlencoded"`, `"OkHttp-Prefetch"`, หรือ `"Content-Disposition: form-data"` แล้วกด **Find Usage** ไล่ย้อนกลับไปหาคลาส Request/Response
2. **วิเคราะห์โครงสร้าง `Builder Pattern`:** มองหาคลาสที่มีเมธอดจำนวนมากคืนค่าเป็นตัวมันเอง (`return this`), มีเมธอดรับ `(String, String)` (คือ `addHeader`), และเมธอดรับ `(String)` ที่เช็ก HTTP/HTTPS (คือ `url()`) ➔ คลาสนั้นคือ `Request$Builder`
3. **ตามรอยผ่าน Exception Messages:** ค้นหา `"network interceptor "`, `" must retain the same host and port"`, หรือ `"Too many follow-up requests:"` เพื่อหา `RealCall` / `HttpEngine` แล้วนำชื่อคลาสจริงที่เจอ (เช่น `com.malware.a.b` และเมธอด `.a()`) ไปใส่ใน `Java.use('com.malware.a.b')`

### 2.3 สคริปต์ดักจับกุญแจและข้อมูลดิบก่อนเข้ารหัสระดับ Java JCA (`crypto_dump.js`)
ดักที่ `SecretKeySpec` (ขโมยกุญแจ AES/RC4/DES) และ `Cipher.doFinal()` (ดูข้อมูล Plaintext สุดท้ายก่อนกลายเป็น Ciphertext):

```javascript
Java.perform(function() {
    console.log("[*] Starting JCA Crypto Hook for Key & Plaintext Extraction...");

    function bytesToHex(bytes) {
        var hex = [];
        for (var i = 0; i < bytes.length; i++) {
            var current = bytes[i] & 0xff;
            hex.push((current < 16 ? "0" : "") + current.toString(16));
        }
        return hex.join("");
    }

    try {
        // 1. ดักจับ SecretKeySpec เพื่อสกัด Encryption Key
        var SecretKeySpec = Java.use('javax.crypto.spec.SecretKeySpec');
        SecretKeySpec.$init.overload('[B', 'java.lang.String').implementation = function(keyBytes, algorithm) {
            console.log("\n[KEY] === Captured Crypto Key ===");
            console.log("Algorithm: " + algorithm);
            console.log("Key (Hex): " + bytesToHex(keyBytes));
            try {
                var StringCls = Java.use('java.lang.String');
                console.log("Key (UTF-8): " + StringCls.$new(keyBytes, "UTF-8"));
            } catch (e) {}
            return this.$init(keyBytes, algorithm);
        };

        // 2. ดักจับ Cipher.doFinal เพื่อดู Plaintext Payload ก่อนถูกเข้ารหัส
        var Cipher = Java.use('javax.crypto.Cipher');
        Cipher.doFinal.overload('[B').implementation = function(input) {
            console.log("\n[PAYLOAD] === Intercepted Cipher.doFinal() ===");
            var dataHex = bytesToHex(input);
            console.log("Input Length: " + input.length + " bytes");
            console.log("Input (Hex): " + dataHex.substring(0, 200) + (dataHex.length > 200 ? "..." : ""));
            try {
                var StringCls = Java.use('java.lang.String');
                console.log("Plaintext Content:\n" + StringCls.$new(input, "UTF-8"));
            } catch (e) {}
            return this.doFinal(input);
        };
    } catch (e) {
        console.log("[-] Error setting up crypto hooks: " + e.message);
    }
});
```

### 2.4 สคริปต์ดักจับการเข้ารหัสระดับ Native `C/C++` ใน `libcrypto.so` (`native_crypto_hook.js`)
กรณีมัลแวร์ย้ายการเข้ารหัสลงไปซ่อนใน JNI Native Library (`OpenSSL` / `BoringSSL` `libcrypto.so`) ซึ่ง Java Hook มองไม่เห็น ให้ใช้ **`Interceptor.attach`** ดักฟังก์ชันตระกูล `EVP`:

```javascript
setTimeout(function() {
    console.log("[*] Starting Native OpenSSL (libcrypto.so) Crypto Hook...");

    var libcrypto = Process.findModuleByName("libcrypto.so");
    if (libcrypto === null) {
        console.log("[-] libcrypto.so not found (มัลแวร์อาจใช้ Custom Crypto หรือ Static Linking)");
        return;
    }
    console.log("[+] Found libcrypto.so at base address: " + libcrypto.base);

    // 1. ดักจับ EVP_EncryptInit_ex(ctx, type, impl, key, iv) เพื่อดัมป์ Key (args[3]) และ IV (args[4])
    var encryptInitPtr = Module.findExportByName("libcrypto.so", "EVP_EncryptInit_ex");
    if (encryptInitPtr !== null) {
        Interceptor.attach(encryptInitPtr, {
            onEnter: function(args) {
                console.log("\n[NATIVE KEY] === EVP_EncryptInit_ex Called ===");
                var keyPtr = args[3];
                var ivPtr = args[4];
                if (!keyPtr.isNull()) {
                    console.log("Key Bytes (32-byte dump):");
                    console.log(hexdump(keyPtr, { length: 32, ansi: true, header: true }));
                }
                if (!ivPtr.isNull()) {
                    console.log("IV Bytes (16-byte dump):");
                    console.log(hexdump(ivPtr, { length: 16, ansi: true, header: true }));
                }
            }
        });
    }

    // 2. ดักจับ EVP_EncryptUpdate(ctx, out, outl, in, inl) เพื่อดัมป์ Plaintext (args[3], ความยาว args[4])
    var encryptUpdatePtr = Module.findExportByName("libcrypto.so", "EVP_EncryptUpdate");
    if (encryptUpdatePtr !== null) {
        Interceptor.attach(encryptUpdatePtr, {
            onEnter: function(args) {
                var inPtr = args[3];
                var inLen = args[4].toInt32();
                if (inLen > 0 && !inPtr.isNull()) {
                    console.log("\n[NATIVE PAYLOAD] === EVP_EncryptUpdate (" + inLen + " bytes) ===");
                    console.log(hexdump(inPtr, { length: Math.min(inLen, 256), ansi: true, header: true }));
                }
            }
        });
    }
}, 0);
```
- **เทคนิคแก้ทางกรณี `Stripped Symbols` หรือ `Static Linking`:** หาก `findExportByName` ไม่เจอชื่อฟังก์ชัน ให้เปิดไฟล์ `.so` ใน **Ghidra** หาค่าคงที่ของอัลกอริทึม (เช่น `AES S-box` หรือ `ASN.1 OIDs`) เพื่อนำค่า Offset จริงมาบวกกับ Base Address ด้วย `libcrypto.base.add(0xOFFSET)` แทน

---

## 3. Android Memory Forensics: การสกัดไฟล์ `.dex` จาก RAM & การซ่อม `DEX Header Wiping`

### 3.1 การดัมป์หน่วยความจำของโปรเซสและโครงสร้าง `DEX Header` (112 ไบต์ / `0x70`)
- **วิธีดัมป์หน่วยความจำ:** ใช้เครื่องมืออัตโนมัติอย่าง `frida-dexdump` หรือดัมป์ผ่าน `/proc/[pid]/maps` (เลือกบล็อกสิทธิ์ `r-x`) ร่วมกับคำสั่ง `dd` จาก `/proc/[pid]/mem`
- **ตารางพิมพ์เขียว `DEX Header` มาตรฐาน (112 ไบต์แรก เก็บแบบ `Little-Endian`):**

| Offset (Hex) | ขนาด (Bytes) | ชื่อฟิลด์ | ความหมายและบทบาทในงาน Memory Forensics |
|---|---|---|---|
| `0x00` | `8` | `magic` | Magic Bytes ระบุชนิดไฟล์ (`dex\n035\0` หรือ Hex `64 65 78 0A 30 33 35 00`) |
| `0x08` | `4` | `checksum` | ค่า **Adler32 Checksum** คำนวณตั้งแต่ Offset `0x0C` ไปจนจบไฟล์ (รวมค่า SHA-1 ด้วย) |
| `0x0C` | `20` | `signature` | ค่า **SHA-1 Hash** คำนวณตั้งแต่ Offset `0x20` ไปจนจบไฟล์ |
| `0x20` | `4` | `file_size` | **ขนาดรวมของไฟล์ `.dex` ทั้งหมด** (ใช้กำหนดความยาวตอนตัด Carve ออกจาก RAM) |
| `0x24` | `4` | `header_size` | ขนาดของ Header (มาตรฐานคือ `0x70` = 112 ไบต์) |
| `0x28` | `4` | `endian_tag` | ค่าตรวจลำดับไบต์ (มาตรฐานคือ `0x12345678`) |
| `0x34` | `4` | `map_off` | Offset ชี้ไปยัง `Map List` ท้ายไฟล์ (เข็มทิศหลักในการกู้คืนเมื่อหัวไฟล์ถูกลบทิ้ง) |

### 3.2 สคริปต์ Python สกัดไฟล์ `.dex` จาก Memory Dump พร้อม Sanity Check (`carve_dex_from_memory.py`)

```python
import struct
import os

def carve_dex_from_memory(dump_filepath, output_dir):
    print(f"[*] เริ่มสแกนหาไฟล์ DEX ใน Memory Dump: {dump_filepath}")
    os.makedirs(output_dir, exist_ok=True)

    with open(dump_filepath, 'rb') as f:
        memory_data = f.read()

    # รองรับ DEX เวอร์ชัน 035, 037, 038, 039
    dex_magic_prefix = b'dex\n'
    offset = 0
    found_count = 0

    while True:
        index = memory_data.find(dex_magic_prefix, offset)
        if index == -1:
            break

        print(f"\n[+] พบ DEX Magic Prefix ที่ Offset: {hex(index)}")
        if index + 112 > len(memory_data):
            print("[-] ข้อมูลเหลือไม่ครบขนาด Header (112 ไบต์)")
            break

        # อ่านค่า file_size (4 ไบต์ Little-Endian) จาก Offset 0x20
        file_size = struct.unpack('<I', memory_data[index + 0x20 : index + 0x24])[0]
        print(f"    [>] ขนาดไฟล์ที่ระบุใน Header (file_size): {file_size} bytes")

        # Sanity Check: กรอง False Positive จาก String ขยะใน RAM (ขนาดต้องอยู่ระหว่าง 112 ไบต์ ถึง 50 MB)
        if file_size < 112 or file_size > 50 * 1024 * 1024:
            print("    [!] ขนาดไฟล์ผิดปกติ (False Positive หรือ Header ถูกแก้ไข) ข้าม...")
            offset = index + 4
            continue

        carved_dex = memory_data[index : index + file_size]
        if len(carved_dex) == file_size:
            out_filename = os.path.join(output_dir, f"carved_dex_{hex(index)}.dex")
            with open(out_filename, 'wb') as out_f:
                out_f.write(carved_dex)
            print(f"    [OK] สกัดไฟล์สำเร็จ -> {out_filename}")
            found_count += 1
        else:
            print("    [x] ข้อมูลใน Dump สิ้นสุดก่อนครบขนาดไฟล์ที่ระบุ")

        offset = index + file_size

    print(f"\n[*] เสร็จสิ้น! สกัดไฟล์ DEX ออกมาได้ทั้งหมด: {found_count} ไฟล์")
```

### 3.3 การแก้ทาง Anti-Forensics `Header Wiping` & สคริปต์ Python ซ่อมสร้าง `DEX Header` (`repair_dex_header.py`)

มัลแวร์ขั้นสูงมักเขียนทับ `0x00` (Null Bytes) ลบ `magic`, `checksum`, และ `signature` ทิ้งทันทีที่ `InMemoryDexClassLoader` โหลดโค้ดเข้า RAM เสร็จ นักวิเคราะห์สามารถหาจุดเริ่มต้น (`Base Address`) และจุดสิ้นสุดของไฟล์ย้อนกลับได้จาก **`Map List` ท้ายไฟล์** (สแกนลำดับ `map_item` Type Code `0x0000` Header Item, `0x0001` String ID Item) หรือคำนวณ Offset ย้อนกลับจากตารางสตริงมาตรฐาน (`Ljava/lang/String;`, `Landroid/content/Context;`) จากนั้นนำก้อนไบต์ที่ตัดออกมาเข้าสคริปต์ผ่าตัดซ่อม Header ตามลำดับบังคับ (**ต้องคำนวณ `SHA-1` ก่อน แล้วจึงคำนวณ `Adler32` ทับ!**):

```python
import struct
import hashlib
import zlib

def repair_dex_header(corrupted_filepath, repaired_filepath):
    """
    ซ่อมแซม DEX Header ที่ถูกทำ Header Wiping ให้สมบูรณ์ 100% ตามลำดับมาตรฐาน Dalvik:
    1. เขียน Magic Bytes (0x00-0x07) -> 2. เขียน File Size (0x20-0x23)
    3. คำนวณ SHA-1 จาก 0x20..EOF ใส่ 0x0C-0x1F -> 4. คำนวณ Adler32 จาก 0x0C..EOF ใส่ 0x08-0x0B
    """
    print(f"[*] เริ่มกระบวนการซ่อมแซม DEX Header: {corrupted_filepath}")

    with open(corrupted_filepath, 'rb') as f:
        data = bytearray(f.read())

    file_size = len(data)
    if file_size < 112:
        print("[-] ข้อผิดพลาด: ไฟล์เล็กกว่าขนาดขั้นต่ำของ DEX Header (112 ไบต์)")
        return

    # ขั้นที่ 1: ชุบชีวิต Magic Bytes มาตรฐาน (Offset 0x00 - 0x07)
    data[0:8] = b'dex\n035\0'
    print("    [+] 1/4 เขียน Magic Bytes (dex\\n035\\0) สำเร็จ")

    # ขั้นที่ 2: ฝังขนาดไฟล์รวมแบบ Little-Endian 4 ไบต์ (Offset 0x20 - 0x23)
    data[0x20:0x24] = struct.pack('<I', file_size)
    print(f"    [+] 2/4 อัปเดต File Size ({file_size} bytes) สำเร็จ")

    # ขั้นที่ 3: คำนวณ SHA-1 Signature (20 ไบต์) จากข้อมูลตั้งแต่ Offset 0x20 จนจบไฟล์
    sha1_sig = hashlib.sha1(data[0x20:]).digest()
    data[0x0C:0x20] = sha1_sig
    print(f"    [+] 3/4 สร้าง SHA-1 Signature สำเร็จ: {sha1_sig.hex()[:16]}...")

    # ขั้นที่ 4: คำนวณ Adler32 Checksum (4 ไบต์) จากข้อมูลตั้งแต่ Offset 0x0C จนจบไฟล์ (รวม SHA-1 ด้วย)
    adler32_val = zlib.adler32(data[0x0C:]) & 0xffffffff
    data[0x08:0x0C] = struct.pack('<I', adler32_val)
    print(f"    [+] 4/4 สร้าง Adler32 Checksum สำเร็จ: {hex(adler32_val)}")

    with open(repaired_filepath, 'wb') as f:
        f.write(data)

    print(f"[OK] ซ่อมแซมเสร็จสมบูรณ์! พร้อมโยนเข้า JADX / Ghidra -> {repaired_filepath}")
```

---

## 4. การตั้งค่าเครื่องมือ Decompiler ระดับมืออาชีพ & คู่มืออ่านภาษา `Smali Bytecode` ฉบับพกพา

### 4.1 การตั้งค่า 3 เครื่องมือหลักสำหรับวิเคราะห์ไฟล์ `.dex` ที่กู้คืนมาได้
1. **`JADX-GUI`:**
   - เปิด `File -> Preferences -> Deobfuscation` เพื่อแปลงชื่อคลาส `a.a.a` เป็นชื่อที่มีโครงสร้างติดตามง่าย (เช่น `p001.class`)
   - ติ๊กเลือก **`Show inconsistent code`** เพื่อบังคับแสดงตรรกะแม้ผู้สร้างมัลแวร์จงใจทำให้ Bytecode ผิดเพี้ยนแกล้ง Decompiler
   - เพิ่มหน่วยความจำป้องกันแอปค้างกับ Payload ขนาดใหญ่: `JAVA_OPTS="-Xmx4G" jadx-gui`
2. **`Bytecode Viewer`:** เปิดโหมด **3-Pane View** เทียบผลพร้อมกัน (`Pane 1: Procyon`, `Pane 2: CFR`, `Pane 3: Smali`) หาก Engine หนึ่งแปลงฟังก์ชันพัง อีกตัวมักแปลงผ่าน
3. **`Ghidra`:** ใช้ **`Function Graph`** คลี่โค้ดที่ทำ `Control Flow Flattening` และใช้วิเคราะห์ไลบรารี `JNI / NDK (.so)`

### 4.2 คู่มืออ่าน `Smali Bytecode` เมื่อ Decompiler แปลงเป็น Java ไม่สำเร็จ
1. **ระบบ Registers 2 ประเภท:**
   - `v0, v1, v2...` (**Local Registers**): ตัวแปรท้องถิ่นในเมธอด
   - `p0, p1, p2...` (**Parameter Registers**): พารามิเตอร์ขาเข้า (*ข้อสังเกต:* ใน Non-static method ตัว **`p0` คือ `this` เสมอ** พารามิเตอร์ตัวแรกจึงเริ่มที่ `p1`)
2. **รหัสชนิดข้อมูล (`Type Signatures`):**
   - `V` = `void` | `Z` = `boolean` | `B` = `byte` | `S` = `short` | `C` = `char` | `I` = `int` | `F` = `float`
   - `J` = `long` (ใช้ 2 Registers) | `D` = `double` (ใช้ 2 Registers)
   - `Ljava/lang/String;` = Object Class (ขึ้นต้นด้วย `L` ปิดท้ายด้วย `;`) | `[I` = Array ของ `int` (`[` นำหน้า = Array)
3. **คำสั่ง `Opcodes` ที่พบบ่อยที่สุด:**
   - กำหนดค่า/ย้ายค่า: `const/4 v0, 0x0`, `const-string v0, "Hello"`, `move v0, v1`, `move-object v0, v1`
   - เรียกเมธอด: `invoke-static`, `invoke-virtual` (Instance method), `invoke-direct` (Constructor `<init>()`) ตามด้วย `move-result v1` หรือ `move-result-object v1` เพื่อรับค่าที่ Return กลับมา
   - เงื่อนไข/คืนค่า: `if-eq v0, v1, :cond_0`, `if-nez v0, :cond_1` (ไม่เท่ากับศูนย์ / ไม่เป็น Null), `return-void`, `return v0`, `return-object v0`

#### ตัวอย่างการถอดรหัส `Smali` กลับเป็นตรรกะ `Java`
```smali
.method public checkAuth(Ljava/lang/String;)Z
    .locals 2

    const-string v0, "secret_token"
    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1

    return v1
.end method
```
เทียบเท่าโค้ด Java:
```java
public boolean checkAuth(String inputStr) {
    String expected = "secret_token";
    boolean result = inputStr.equals(expected);
    return result;
}
```
