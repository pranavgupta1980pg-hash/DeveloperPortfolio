# System Profile — Pranav Gupta

**Workstation:** HP Victus 15 (15-fa1xxx)  
**Hostname:** `LAPTOP-O1C0716G`  
**Linux environment:** Ubuntu 26.04.1 LTS on WSL 2  
**Captured:** 5 December 2026

## Hardware and Operating System

| Component | Specification |
|---|---|
| CPU model | 12th Gen Intel(R) Core(TM) i5-12450H |
| CPU cores | 8 physical cores / 12 logical processors on the host; WSL 2 exposes 12 logical CPUs (6 cores per socket, 2 threads per core) |
| Total RAM | 16 GB on the host (16,802,910,208 bytes); 7.6 GiB visible inside WSL 2 |
| Available RAM | Approximately 7.1 GiB available inside WSL at the time of capture |
| Primary storage | 512 GB Samsung MZVL2512HCJQ-00BH1 NVMe SSD |
| Storage as seen by Linux | `/dev/sdd` is a 1 TB virtual disk; `lsblk` reports it as virtual, while the physical host disk is an SSD |
| Operating system | Ubuntu 26.04.1 LTS (Resolute Raccoon), 64-bit, running on Windows 11 Home Single Language |
| Kernel | Linux 6.18.58.1-microsoft-standard-WSL2 (x86_64) |
| Shell | GNU Bash 5.3.9 |
| Toolchain | Git, Python 3, curl, jq |

> **Environment note.** The four required commands were run inside the Ubuntu
> 26.04.1 LTS WSL 2 distribution. `lscpu` and `uname -a` describe the Linux
> environment, while the physical RAM and NVMe SSD values were cross-checked
> against the Windows host. WSL presents its own 8 GB memory budget and a
> virtual block device, so those values are labelled separately rather than
> presented as the physical hardware.

### Commands used

```bash
lscpu
free -h
lsblk -d -o NAME,SIZE,ROTA,MODEL
uname -a
cat /etc/os-release
df -h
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

Computers use binary because digital circuits have two reliable voltage states,
high and low, represented by 1 and 0, which makes storage and logic simpler and
more resistant to noise than circuits that would need to distinguish many
different voltage levels.

---

*Prepared for the CO1 Linux and system documentation component of the
DeveloperPortfolio capstone.*
