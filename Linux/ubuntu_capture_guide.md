# Capturing the Linux profile on a native Ubuntu host

This guide replaces the three Windows limitations in `system_profile.md` with a true Linux capture. It is written so it can be followed in about 15 minutes on a college lab machine, a virtual machine, or WSL2.

The commands are identical to the ones already committed; only the environment changes.

---

## Option A - WSL2 on this laptop (recommended)

WSL2 runs a real Ubuntu kernel inside Windows, so `uname` reports `Linux`, and `free`, `ip`, `apt` and `/etc/passwd` all work.

### 1. Install (PowerShell as Administrator, one time)

```powershell
wsl --install -d Ubuntu
```

Restart when prompted, open **Ubuntu** from the Start menu, and create a UNIX username and password.

### 2. Update and install the tools used by the scripts

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y git curl jq tree shellcheck python3 python3-pip
```

### 3. Clone the portfolio and run the collector

```bash
cd ~
git clone https://github.com/Pranavgupta1980/DeveloperPortfolio.git
cd DeveloperPortfolio/Linux
chmod +x collect_system_info.sh
./collect_system_info.sh
```

The script writes `outputs/system_profile_generated.md` with genuine Linux output.

### 4. Capture the screenshots

Open a terminal at least **120 x 30**, font size 13-14, and run each block. Press `Print Screen` (or `Win + Shift + S`) and save with the exact filenames below into `Screenshots/`.

```bash
# Q1_terminal_system_profile.png
whoami; hostname; uname -a; cat /etc/os-release | head -3; nproc; free -h; df -h

# Q1_permissions.png
mkdir -p /tmp/perm-demo && cd /tmp/perm-demo
echo 'echo hello' > hello.sh
chmod 644 hello.sh; ls -l hello.sh
chmod 755 hello.sh; ls -l hello.sh
chmod 600 hello.sh; ls -l hello.sh

# Q1_network.png
ip -brief address
ip route
ss -tulpn | head
getent hosts github.com
curl -sS -o /dev/null -w 'HTTP %{http_code} in %{time_total}s\n' https://api.github.com
```

`ls -l` now shows the real `rw-`/`rwx` difference that Git Bash cannot enforce.

### 5. Replace the committed report

```bash
cp Linux/outputs/system_profile_generated.md /path/to/DeveloperPortfolio/Linux/outputs/
cd /path/to/DeveloperPortfolio
git add Linux/outputs/system_profile_generated.md Screenshots/
git commit -m "docs(linux): add native Ubuntu system profile and screenshots"
git push
```

---

## Option B - Virtual machine or college lab

Any Ubuntu 22.04/24.04 machine works. Steps 2-5 are the same. If you cannot install packages, the collector still runs with the base system; it simply reports missing optional tools as `[unavailable]`.

---

## Option C - Keep the Windows capture

The committed capture is valid evidence of POSIX command fluency, but it cannot demonstrate Linux kernel behaviour or UNIX permission isolation. If a native capture is impossible, state that clearly in the viva and show this guide as the reproduction plan.

---

## What each screenshot must prove

| File name | Must show | Marker to look for |
|---|---|---|
| `Q1_terminal_system_profile.png` | Terminal with the collector summary and `uname -a` | A line starting with `Linux` and `Ubuntu` in `/etc/os-release` |
| `Q1_permissions.png` | `ls -l` after `chmod 644`, `755` and `600` | `-rw-r--r--`, `-rwxr-xr-x`, `-rw-------` |
| `Q1_network.png` | `ip -brief address`, `ip route`, `curl` status | An interface with an IPv4 address and `HTTP 200` |

Do not crop out the command line - the grader must see the command and its output in the same image.

---

## Verification checklist

- [ ] `uname -s` prints `Linux`
- [ ] `/etc/os-release` shows the Ubuntu version
- [ ] `free -h` prints a memory table
- [ ] `ip -brief address` prints at least `lo` and one network interface
- [ ] `ls -l` shows three different permission strings after the three `chmod` commands
- [ ] `outputs/system_profile_generated.md` was regenerated on the Linux host
- [ ] Screenshots saved with the exact names above and committed

---

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `Permission denied` running the script | execute bit missing | `chmod +x collect_system_info.sh` |
| `bash: ./collect_system_info.sh: /bin/bash^M: bad interpreter` | file saved with Windows CRLF | `sed -i 's/\r$//' collect_system_info.sh` or `git config core.autocrlf input` |
| `wsl --install` says virtualisation is disabled | BIOS/UEFI setting | enable Intel VT-x/AMD-V, then retry |
| `curl: (6) Could not resolve host` | no DNS in WSL | `sudo sh -c 'echo "nameserver 8.8.8.8" > /etc/resolv.conf'`, or restart WSL |
| `ss: command not found` | iproute2 missing | `sudo apt install -y iproute2` |
