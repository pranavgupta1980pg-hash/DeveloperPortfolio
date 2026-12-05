# Q1 — Linux Commands & System Documentation (CO1)

This folder documents the workstation used for the capstone and demonstrates
practical Linux command fluency inside Ubuntu 26.04.1 LTS on WSL 2.

## Required deliverables

| File | Contents |
|---|---|
| `system_profile.md` | Markdown table with CPU, RAM, storage, OS and kernel; manual binary conversions; one-sentence explanation of binary. |
| `commands_output.txt` | Captured output of `ls -la ~`, `ps aux \| head -10`, `df -h` and `free -h`. |
| `capture_commands.sh` | Re-runs the four required commands and regenerates `commands_output.txt`. |
| `collect_system_info.sh` | Full hardware/OS collector; writes `outputs/system_profile_generated.md` on Linux. |
| `command_reference.md` | Working reference for the commands used across the semester. |
| `ubuntu_capture_guide.md` | Procedure for re-capturing the profile on Ubuntu or WSL. |

## System summary

| Component | Value |
|---|---|
| CPU | 12th Gen Intel(R) Core(TM) i5-12450H, 8 physical cores / 12 logical processors on the host |
| RAM | 16 GB host; 7.6 GiB visible inside WSL |
| Storage | 512 GB Samsung MZVL2512HCJQ-00BH1 NVMe SSD |
| OS | Ubuntu 26.04.1 LTS (WSL 2) on Windows 11 Home Single Language |
| Kernel | Linux 6.18.58.1-microsoft-standard-WSL2 |
| Shell | GNU Bash 5.3.9 |

> **Environment note.** The required Linux commands were run inside the Ubuntu
> 26.04.1 LTS WSL 2 distribution, so `lscpu`, `free -h`, `lsblk` and `uname -a`
> produce native Linux output. WSL presents its own memory budget and virtual
> block device; the physical 16 GB RAM and 512 GB NVMe SSD were cross-checked
> against the Windows host.

## Reproduce

```bash
cd Linux
chmod +x capture_commands.sh collect_system_info.sh
./capture_commands.sh          # writes commands_output.txt
./collect_system_info.sh       # writes outputs/system_profile_generated.md
```

Confirm the Linux environment with:

```bash
uname -s          # Linux
cat /etc/os-release
free -h
lscpu | head
lsblk -o NAME,SIZE,TYPE,MODEL,ROTA
```

## Binary conversion (summary)

**75₁₀ → binary:** 75 ÷ 2 = 37 remainder **1**; 37 ÷ 2 = 18 remainder **1**;
18 ÷ 2 = 9 remainder **0**; 9 ÷ 2 = 4 remainder **1**; 4 ÷ 2 = 2 remainder
**0**; 2 ÷ 2 = 1 remainder **0**; 1 ÷ 2 = 0 remainder **1**. Reading
bottom-to-top: **1001011₂**.

**110101₂ → decimal:** 1×32 + 1×16 + 0×8 + 1×4 + 0×2 + 1×1 = **53₁₀**.

Computers use binary because digital circuits have two reliable voltage states
(high/low), which makes storage and logic simple and resistant to noise.

## Evidence

![Q1 Linux command outputs](../Screenshots/linux_commands.png)

![Q1 sysinfo report](../Screenshots/sysinfo_demo.png)
