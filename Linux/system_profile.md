# System Profile — Pranav Gupta

**Workstation:** HP Victus 15 (15-fa1xxx)  
**Hostname:** `LAPTOP-O1C0716G`  
**Captured:** 5 December 2026  
**Repository:** [DeveloperPortfolio](https://github.com/Pranavgupta1980/DeveloperPortfolio)

## Hardware and Operating System

| Component | Specification |
|---|---|
| CPU model | 12th Gen Intel® Core™ i5-12450H (2.00 GHz base, 12 MB cache) |
| CPU cores | 8 physical cores / 12 logical processors |
| Total RAM | 16 GB (16,802,910,208 bytes ≈ 15.65 GiB) |
| Available RAM | ≈ 5.1 GiB available at the time of capture (/proc/meminfo) |
| Primary storage | 512 GB Samsung MZVL2512HCJQ-00BH1 NVMe SSD |
| Storage layout | C: 218.16 GiB (Windows) · D: 257.00 GiB (data) |
| Operating system | Microsoft Windows 11 Home Single Language, 64-bit |
| OS version | 10.0.26300 (Windows 11, build 26300) |
| Kernel | Windows NT 10.0.26300 |
| Shell | GNU Bash 5.3.15 (Git Bash / MSYS2) |
| Toolchain | Git 2.56.0 · Python 3.12.10 · Node.js 26.13.1 · GNU Awk 5.4.1 |

> **Environment note.** The laptop does not dual-boot Linux and has no WSL
> distribution installed, so `lscpu`, `free -h` and `lsblk` are not available in
> Git Bash. The values above were collected with the native Windows
> CIM/PowerShell equivalents and cross-checked in Git Bash with `uname -a`,
> `nproc`, `/proc/cpuinfo`, `/proc/meminfo` and `df -h`. On a native Linux host
> the script [`collect_system_info.sh`](collect_system_info.sh) runs the exact
> commands `lscpu`, `free -h`, `lsblk` and `uname -a` and regenerates this
> evidence.
>
> **Account note.** This is a shared family laptop, so the local Windows profile
> folder is named `Subha Gupta`. That name appears only inside the raw
> `ls -la ~` output in [`commands_output.txt`](commands_output.txt); the student
> and author of this repository is **Pranav Gupta**.

### Commands used

```bash
# Linux / Git Bash
uname -a
nproc
grep -m1 'model name' /proc/cpuinfo
grep -E '^(MemTotal|MemFree|MemAvailable):' /proc/meminfo
df -h
```

```powershell
# Windows equivalents used for the hardware table
Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors
Get-CimInstance Win32_ComputerSystem | Select-Object TotalPhysicalMemory
Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber,FreePhysicalMemory
Get-PhysicalDisk | Select-Object FriendlyName,MediaType,Size,BusType
```

## Binary Number Representation

### 1. Decimal 75 to binary (repeated division by 2)

| Step | Division | Quotient | Remainder |
|---:|---|---:|---:|
| 1 | 75 ÷ 2 | 37 | **1** |
| 2 | 37 ÷ 2 | 18 | **1** |
| 3 | 18 ÷ 2 | 9 | **0** |
| 4 | 9 ÷ 2 | 4 | **1** |
| 5 | 4 ÷ 2 | 2 | **0** |
| 6 | 2 ÷ 2 | 1 | **0** |
| 7 | 1 ÷ 2 | 0 | **1** |

Reading the remainders from the **bottom to the top** gives:

**75₁₀ = 1001011₂**

Verification: 64 + 8 + 2 + 1 = **75**.

### 2. Binary 110101 to decimal (positional weights)

| Bit | Position | Weight | Calculation |
|---:|---:|---:|---:|
| 1 | 5 | 2⁵ = 32 | 1 × 32 = 32 |
| 1 | 4 | 2⁴ = 16 | 1 × 16 = 16 |
| 0 | 3 | 2³ = 8 | 0 × 8 = 0 |
| 1 | 2 | 2² = 4 | 1 × 4 = 4 |
| 0 | 1 | 2¹ = 2 | 0 × 2 = 0 |
| 1 | 0 | 2⁰ = 1 | 1 × 1 = 1 |

**110101₂ = 32 + 16 + 0 + 4 + 0 + 1 = 53₁₀**

### 3. Why computers use binary internally

Computers use binary because digital circuits have two stable, easy-to-detect
voltage states — high and low, represented as 1 and 0 — which makes storage,
logic and error-resistant hardware dramatically simpler and more reliable than
circuits that would need to distinguish many different voltage levels.

---

*Prepared for the CO1 Linux and system documentation component of the
DeveloperPortfolio capstone.*
