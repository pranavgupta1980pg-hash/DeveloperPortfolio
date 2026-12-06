# Linux Command Reference

A working reference for the commands used in this portfolio. Each entry states **what it does**, **a real example**, and **where it was used**. Commands are grouped by the job they do, not alphabetically, because that is how they are reached for in practice.

> The examples were verified inside Ubuntu 26.04.1 LTS on WSL 2, with the values in the right-hand column. On a native Ubuntu installation the same commands apply; `ipconfig` is the Windows equivalent of `ip`.

---

## 1. Identity - who and where am I?

| Command | Purpose | Example | Used in |
|---|---|---|---|
| `whoami` | Print the effective user name | `whoami` → `Pranav Gupta` | `system_profile.md` §1 |
| `id` | Print UID, GID and groups | `id` → `uid=197609(Pranav Gupta) gid=197609` | `system_profile.md` §1 |
| `hostname` | Machine name on the network | `hostname` → `LAPTOP-O1C0716G` | `system_profile.md` §1 |
| `pwd` | Absolute path of the current directory | `pwd` → `/c/Users/.../DeveloperPortfolio/Linux` | `system_profile.md` §1 |
| `date -u` | UTC timestamp, unambiguous in reports | `date -u '+%Y-%m-%d %H:%M:%S'` | collector header |
| `groups` | Groups the user belongs to | `groups` | `system_profile.md` §5 |
| `umask` | Default permission mask for new files | `umask` → `0022` | `system_profile.md` §5 |

**Why it matters:** every report needs to say *who* ran *what* on *which* host at *what* time. These six commands answer that in under a second.

---

## 2. Operating system and kernel

| Command | Purpose | Example | Used in |
|---|---|---|---|
| `uname -a` | Kernel, hostname, release, architecture | `uname -a` | `system_profile.md` §2 |
| `uname -srm` | Compact system/release/machine triple | `uname -srm` → `MINGW64_NT-10.0-26300 ... x86_64` | `system_profile.md` §2 |
| `cat /etc/os-release` | Distribution name and version (Ubuntu/Debian/Fedora) | `cat /etc/os-release` | `system_profile.md` §2 |
| `cat /proc/version` | Kernel build string from the kernel itself | `cat /proc/version` | `system_profile.md` §2 |
| `getconf LONG_BIT` | 32-bit or 64-bit userland | `getconf LONG_BIT` → `64` | `system_profile.md` §2 |
| `lsb_release -a` | Distribution description (Ubuntu package) | `lsb_release -a` | `ubuntu_capture_guide.md` |

**Why it matters:** the distribution decides whether the package manager is `apt`, `dnf` or `pacman`, and the kernel decides which features (cgroups, namespaces, eBPF) exist.

---

## 3. CPU, memory and disk

| Command | Purpose | Example | Used in |
|---|---|---|---|
| `nproc` | Number of schedulable processing units | `nproc` → `12` | `system_profile.md` §3 |
| `lscpu` | CPU model, cores, threads, cache | `lscpu` | `ubuntu_capture_guide.md` |
| `grep -m1 'model name' /proc/cpuinfo` | CPU model when `lscpu` is absent | `grep -m1 'model name' /proc/cpuinfo` | `system_profile.md` §3 |
| `free -h` | RAM and swap in human units | `free -h` | `ubuntu_capture_guide.md` |
| `df -h` | Per-filesystem size, used, available | `df -h` | `system_profile.md` §3 |
| `du -sh .` | Total size of a directory tree | `du -sh .` → `26K .` | `system_profile.md` §3 |
| `du -sh */ \| sort -h` | Largest folders first | `du -sh */ \| sort -h` | `system_profile.md` §6 |

**Why it matters:** "the machine is slow" becomes actionable once you know whether the limit is CPU, RAM or disk. `-h` makes the numbers readable; `sort -h` orders them by real size, not alphabetically.

---

## 4. Processes and load

| Command | Purpose | Example | Used in |
|---|---|---|---|
| `ps -ef` | Every process: UID, PID, PPID, start, command | `ps -ef \| head -12` | `system_profile.md` §4 |
| `ps aux \| sort -k3 -nr \| head` | Top processes by CPU | `ps aux \| sort -k3 -nr \| head -6` | `system_profile.md` §4 |
| `ps aux \| sort -k4 -nr \| head` | Top processes by memory | `ps aux \| sort -k4 -nr \| head -6` | `system_profile.md` §4 |
| `uptime` | Load average for 1, 5 and 15 minutes | `uptime` | `ubuntu_capture_guide.md` |
| `top -b -n1` | One non-interactive snapshot for a report | `top -b -n1 \| head -15` | `ubuntu_capture_guide.md` |
| `kill -TERM <pid>` | Ask a process to stop cleanly | `kill -TERM 4242` | process management demo |
| `kill -9 <pid>` | Force-stop as a last resort | `kill -9 4242` | process management demo |

**Why it matters:** `PID` is the handle you use to inspect or stop a process. `TERM` lets the program save state; `KILL` does not - so it is the last resort, not the first.

---

## 5. Files, directories and permissions

| Command | Purpose | Example | Used in |
|---|---|---|---|
| `ls -la` | All entries with permissions, owner, size, date | `ls -la` | `system_profile.md` §6 |
| `mkdir -p a/b/c` | Create a nested path, ignore existing | `mkdir -p /tmp/demo/a/b` | `collect_system_info.sh` |
| `cp -r src dst` | Copy a folder recursively | `cp -r Linux Linux.bak` | backup demo |
| `mv old new` | Rename or move | `mv notes.txt docs/` | file operations |
| `rm -rf dir` | Delete recursively and forcefully | `rm -rf /tmp/demo` | cleanup in collector |
| `find . -type f -name '*.sh'` | Locate files by type and name | `find . -name '*.sh'` | `system_profile.md` §6 |
| `stat -c '%A %a %n' file` | Symbolic and numeric permission mode | `stat -c '%A %a %n' script.sh` | `system_profile.md` §5 |
| `chmod 644 file` | Owner read/write, group/others read | `chmod 644 notes.txt` | `system_profile.md` §5 |
| `chmod +x script.sh` | Make a script executable | `chmod +x collect_system_info.sh` | every script |
| `chown user:group file` | Change owner and group (needs root) | `sudo chown pranav:pranav file` | `ubuntu_capture_guide.md` |
| `ln -s target link` | Create a symbolic link | `ln -s /data/raw data/raw` | file operations |

**Permission numbers:** read = 4, write = 2, execute = 1. Add one digit each for owner, group and others.

| Mode | Owner | Group | Others | Typical use |
|---|---|---|---|---|
| `644` | rw- | r-- | r-- | documents, source files |
| `755` | rwx | r-x | r-x | directories, executables |
| `600` | rw- | --- | --- | private keys, secrets |
| `700` | rwx | --- | --- | private directories |

---

## 6. Text processing and pipes

| Command | Purpose | Example | Used in |
|---|---|---|---|
| `cat file` | Print a whole file | `cat README.md` | viewing outputs |
| `head -n 20 file` | First 20 lines | `head -n 20 access.log` | log preview |
| `tail -n 50 file` | Last 50 lines | `tail -n 50 access.log` | log preview |
| `tail -f file` | Follow a growing log | `tail -f app.log` | live debugging |
| `wc -l file` | Count lines | `wc -l README.md` → `33` | `system_profile.md` §6 |
| `grep -RIn 'Q1' .` | Recursive search with file and line number | `grep -RIn 'Q1' ..` | `system_profile.md` §6 |
| `grep -c ' 404 ' file` | Count matching lines | `grep -c ' 404 ' access.log` | `log_analyzer.sh` |
| `cut -d' ' -f1` | Select a field by delimiter | `cut -d' ' -f1 access.log` | `log_analyzer.sh` |
| `sort \| uniq -c \| sort -nr` | Frequency ranking | `cut -d' ' -f1 access.log \| sort \| uniq -c \| sort -nr` | `log_analyzer.sh` |
| `awk '{sum+=$10} END {print sum}'` | Sum a column | `awk '{s+=$10} END {print s}' access.log` | `log_analyzer.sh` |
| `sed 's/old/new/g'` | Stream substitution | `sed 's/GET/GET/' access.log` | log normalisation |
| `tee file` | Write to a file *and* the terminal | `./script.sh \| tee run.log` | `run_all.sh` |
| `xargs` | Build command arguments from stdin | `find . -name '*.tmp' \| xargs rm` | cleanup |

**Why it matters:** a pipe (`|`) connects the output of one command to the input of the next. Three small commands in a pipe often replace a whole script.

---

## 7. Networking

| Command | Purpose | Example | Used in |
|---|---|---|---|
| `ip -brief address` | Interface names and IP addresses (Linux) | `ip -brief address` | `ubuntu_capture_guide.md` |
| `ip route` | Routing table and default gateway | `ip route` | `ubuntu_capture_guide.md` |
| `ss -tulpn` | Listening TCP/UDP ports and owning process | `sudo ss -tulpn` | `ubuntu_capture_guide.md` |
| `getent hosts github.com` | Resolve a name via the system resolver | `getent hosts github.com` | `system_profile.md` §7 |
| `curl -I https://api.github.com` | Fetch response headers only | `curl -I https://api.github.com` | API lab |
| `curl -sS -o /dev/null -w '%{http_code}' URL` | Print only the status code | `curl -sS -o /dev/null -w '%{http_code}' https://api.github.com` | `health_check.sh` |
| `ping -c 2 127.0.0.1` | Loopback reachability | `ping -c 2 127.0.0.1` | `system_profile.md` §7 |
| `wget -q URL -O file` | Download a file quietly | `wget -q https://example.com -O page.html` | download demo |

**Why it matters:** "the internet is down" is really four separate questions - link, address, DNS, HTTP. Each command above answers one of them.

---

## 8. Toolchain and packages

| Command | Purpose | Example | Used in |
|---|---|---|---|
| `bash --version` | Shell version | `bash --version \| head -1` | `system_profile.md` §8 |
| `git --version` | Git version | `git --version` | `system_profile.md` §8 |
| `python --version` | Python version | `python --version` | API lab |
| `pip --version` | Package manager for Python | `pip --version` | API lab |
| `node --version` | Node.js runtime version | `node --version` | `system_profile.md` §8 |
| `apt update && apt upgrade` | Refresh and upgrade Debian/Ubuntu packages | `sudo apt update` | `ubuntu_capture_guide.md` |
| `apt install -y jq` | Install a package without prompting | `sudo apt install -y jq` | `ubuntu_capture_guide.md` |
| `dpkg -l` | List installed Debian packages | `dpkg -l \| wc -l` | `system_profile.md` §9 |

**Why it matters:** recording versions makes a result reproducible. A script that works on Python 3.12 may fail on 3.8; the version line explains why.

---

## Quick recipe: the five commands to run on any new machine

```bash
whoami && hostname                 # who and where
uname -a                           # what kernel
df -h && free -h                   # capacity
ps aux --sort=-%cpu | head         # what is busy
ip -brief address && ip route      # connectivity
```

If those five are clean, you know enough to start working.
