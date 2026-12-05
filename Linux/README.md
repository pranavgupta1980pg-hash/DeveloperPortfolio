# Q1 — Linux Commands &amp; System Documentation (CO1)

This folder documents the workstation used for the capstone and demonstrates
practical Linux command fluency.

## Required deliverables

| File | Contents |
|---|---|
| `system_profile.md` | Markdown table with CPU, RAM, storage, OS and kernel; manual binary conversions; one-sentence explanation of binary. |
| `commands_output.txt` | Captured output of `ls -la ~`, `ps aux \| head -10`, `df -h` and `free -h`. |
| `capture_commands.sh` | Re-runs the four required commands and regenerates `commands_output.txt`. |
| `collect_system_info.sh` | Full hardware/OS collector; writes `outputs/system_profile_generated.md` on Linux. |
| `command_reference.md` | Working reference for the commands used across the semester. |
| `ubuntu_capture_guide.md` | 15-minute procedure for re-capturing the profile on a native Ubuntu/WSL host. |

## System summary

| Component | Value |
|---|---|
| CPU | 12th Gen Intel® Core™ i5-12450H, 8 cores / 12 logical processors |
| RAM | 16 GB total; ≈ 5.1 GiB free at capture |
| Storage | 512 GB Samsung MZVL2512HCJQ-00BH1 NVMe SSD |
| OS | Windows 11 Home Single Language, 64-bit, build 26300 |
| Kernel | Windows NT 10.0.26300 |
| Shell | GNU Bash 5.3.15 (Git Bash / MSYS2) |

> **Environment note.** The laptop has no WSL distribution installed, so the
> Linux-only tools `lscpu`, `free` and `lsblk` are not available in Git Bash.
> `system_profile.md` states this explicitly and uses native CIM/PowerShell
> equivalents for those three values. Everything else — `uname -a`, `nproc`,
> `/proc/cpuinfo`, `/proc/meminfo`, `df -h`, `ls`, `ps` — was captured in a real
> Bash shell. The scripts run unchanged on Ubuntu, where `lscpu`, `free -h` and
> `lsblk` produce the canonical Linux output.
>
> **Account note.** The laptop is shared, so the local Windows profile folder is
> named `Subha Gupta`; that name appears only inside the raw `ls -la ~` output.
> The student and author is **Pranav Gupta**.

## Reproduce

```bash
cd Linux
chmod +x capture_commands.sh collect_system_info.sh
./capture_commands.sh          # writes commands_output.txt
./collect_system_info.sh       # writes outputs/system_profile_generated.md
```

On native Linux, confirm the environment with:

```bash
uname -s          # Linux
cat /etc/os-release
free -h
lscpu | head
lsblk -o NAME,SIZE,TYPE,MODEL,ROTA
```

## Binary conversion (summary)

**75₁₀ → binary:** 75 ÷ 2 = 37 R **1**; 37 ÷ 2 = 18 R **1**; 18 ÷ 2 = 9 R
**0**; 9 ÷ 2 = 4 R **1**; 4 ÷ 2 = 2 R **0**; 2 ÷ 2 = 1 R **0**; 1 ÷ 2 = 0 R
**1**. Reading bottom-to-top: **1001011₂**.

**110101₂ → decimal:** 1×32 + 1×16 + 0×8 + 1×4 + 0×2 + 1×1 = **53₁₀**.

Computers use binary because digital circuits have two reliable voltage states
(high/low), which makes storage and logic simple and resistant to noise.

## Evidence

![Q1 Linux command outputs](../Screenshots/linux_commands.png)

![Q1 sysinfo report](../Screenshots/sysinfo_demo.png)
