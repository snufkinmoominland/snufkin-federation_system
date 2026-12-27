---
title: "คู่มือ Reverse Engineering มัลแวร์ Android เชิงลึก - Frida Hooking (SSL-OkHttp-JCA-Native), แกะซ่อม DEX Header & Smali"
type: Reverse Engineering & Memory Forensics Guide
category: "07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)"
tags:
  - android-reverse-engineering
  - frida
  - ssl-pinning-bypass
  - okhttp
  - proguard-deobfuscation
  - native-hooking
  - openssl
  - dex-carving
  - dex-header-reconstruction
  - jadx
  - smali
  - dfir
updated: 2026-12-09
---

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
