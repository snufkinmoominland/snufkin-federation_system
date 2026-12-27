---
title: "นิติวิทยาศาสตร์ SAML XML (Golden SAML & XSW), KQL Cross-Log, Wireshark-lxml & สกัดรหัส LSASS ด้วย Volatility 3 + pypykatz"
type: DFIR & Threat Hunting Guide
category: "07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)"
tags:
  - saml-forensics
  - golden-saml
  - xml-signature-wrapping
  - xsw
  - sentinel-kql
  - wireshark
  - tshark
  - lxml
  - volatility3
  - pypykatz
  - lsass
  - dfir
updated: 2026-12-09
---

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
