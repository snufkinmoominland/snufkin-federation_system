---
title: "คู่มือล่ามัลแวร์ Memory-Resident (TGR-STA-0049): กฎ YARA, Invoke-YaraHuntAndDump.ps1 & แกะ .dmp ด้วย FLOSS/WinDbg/CAPA"
type: Playbook
category: "07 - ชำแหละมัลแวร์ & นิติวิทยาศาสตร์ดิจิทัล (DFIR)"
tags:
  - memory-forensics
  - yara
  - minidump
  - dbghelp
  - floss
  - windbg
  - capa
  - tgr-sta-0049
  - dfir
updated: 2026-12-04
---

# 🔬 คู่มือล่ามัลแวร์ใน RAM (`Memory-Resident RAT`): กฎ YARA, `Invoke-YaraHuntAndDump.ps1` & การแกะไฟล์ `.dmp` ด้วย FLOSS / WinDbg / CAPA

> 🔗 **เชื่อมโยงข่าวกรองและการสกัด QUIC C2 ระดับเครือข่าย:** [[กลุ่มภัยคุกคาม TGR-STA-0049 (Earth Alux) - มัลแวร์ PerfectPioneer & KUKURAT อำพราง C2 ผ่าน HTTP-3 QUIC]]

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
- **สแกนพฤติกรรมด้วย CAPA:** `capa -v carved_pe_0_0x1a40000.bin` (ระบุการเข้ารหัส AES/ChaCha20, การสร้างท่อ QUIC และ Persistence อัตโนมัติ — แล้วส่งวิเคราะห์ต่อใน [[Ghidra - Software Reverse Engineering Framework|Ghidra]])
