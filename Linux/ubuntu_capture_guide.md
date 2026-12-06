# Reproducing the Linux profile on Ubuntu

This is the procedure that produced the committed Linux evidence on 5 December
2026. It can be repeated in about 15 minutes on a college lab machine, a virtual
machine, or Ubuntu on WSL 2.

The committed capture was made inside **Ubuntu 26.04.1 LTS on WSL 2**, so
`uname` reports `Linux`, and `free`, `lsblk`, `ip` and `/etc/os-release` all
work natively.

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
git clone https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio.git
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

`ls -l` now shows the real `rw-`/`rwx` difference enforced by the Linux
permission model.

### 5. Refresh the committed report

When running inside the repository's WSL checkout, the collector writes
directly into `Linux/outputs/`:

```bash
cd /path/to/DeveloperPortfolio
./Linux/collect_system_info.sh
git add Linux/ Linux/outputs/ Screenshots/
git commit -m "docs(linux): refresh native Ubuntu system evidence"
git push
```

---

## Option B - Virtual machine or college lab

Any Ubuntu 22.04/24.04 machine works. Steps 2-5 are the same. If you cannot install packages, the collector still runs with the base system; it simply reports missing optional tools as `[unavailable]`.

---

## Option C - Historical Windows capture (superseded)

The repository previously contained a Git Bash capture. It demonstrated POSIX
command fluency but could not show Linux kernel behaviour or UNIX permissions,
so it was replaced by the Ubuntu capture described above. The old transcript is
not referenced by the current documentation.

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

- [x] `uname -s` prints `Linux`
- [x] `/etc/os-release` shows the Ubuntu version
- [x] `free -h` prints a memory table
- [x] `df -h` and `lsblk` show the WSL virtual disk
- [x] `outputs/system_profile_generated.md` was regenerated on the Linux host
- [x] `commands_output.txt` and its screenshot were captured on Ubuntu
- [ ] Optional: capture the additional permissions and network screenshots above

---

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `Permission denied` running the script | execute bit missing | `chmod +x collect_system_info.sh` |
| `bash: ./collect_system_info.sh: /bin/bash^M: bad interpreter` | file saved with Windows CRLF | `sed -i 's/\r$//' collect_system_info.sh` or `git config core.autocrlf input` |
| `wsl --install` says virtualisation is disabled | BIOS/UEFI setting | enable Intel VT-x/AMD-V, then retry |
| `curl: (6) Could not resolve host` | no DNS in WSL | `sudo sh -c 'echo "nameserver 8.8.8.8" > /etc/resolv.conf'`, or restart WSL |
| `ss: command not found` | iproute2 missing | `sudo apt install -y iproute2` |
