# Q2 — Shell Scripting &amp; Automation (CO2)

The two required executable Bash scripts automate real developer tasks, and a
five-script extended toolkit adds log analysis, cleanup, backups and health
checks. Every script includes a shebang (`#!/usr/bin/env bash`), an author
comment, argument validation and a non-zero exit status on failure.

## Script 2A — `sysinfo.sh`

Prints a formatted report containing:

- a header with **Pranav Gupta**, roll **260160024** and the current date;
- CPU model and logical core count (`lscpu` or `/proc/cpuinfo`);
- total, used, free and available memory (`free -h` + `awk`, with a
  `/proc/meminfo` fallback);
- the top 3 processes by CPU (`ps aux` + `sort` + `head`, or a labelled Windows
  process table when `ps aux` has no CPU column);
- the footer **“Report generated successfully.”**

```bash
chmod +x ShellScripts/sysinfo.sh
./ShellScripts/sysinfo.sh
./ShellScripts/sysinfo.sh > ShellScripts/sysinfo_output.txt
```

**Captured output:** [`sysinfo_output.txt`](sysinfo_output.txt)  
**Screenshot:** [`../Screenshots/sysinfo_demo.png`](../Screenshots/sysinfo_demo.png)

## Script 2B — `backup.sh`

Creates a timestamped compressed archive of a folder:

```bash
chmod +x ShellScripts/backup.sh
./ShellScripts/backup.sh <source-folder>
```

Behaviour:

1. With no argument: prints exactly `Usage: ./backup.sh <folder>` and exits 1.
2. With a missing folder: prints an error and exits 1.
3. With a valid folder: creates
   `~/DeveloperPortfolio_Backups/backup_YYYY-MM-DD_HH-MM-SS.tar.gz`.
4. Prints the archive filename, location and human-readable size.
5. Appends one line to `~/DeveloperPortfolio_Backups/backup.log` with the
   timestamp, result, source, archive name and size.

**Test command**

```bash
./ShellScripts/backup.sh ~/DeveloperPortfolio
```

**Captured output:** [`backup_demo.txt`](backup_demo.txt)  
**Screenshot:** [`../Screenshots/backup_demo.png`](../Screenshots/backup_demo.png)

The test on this Windows machine used a directory junction at
`~/DeveloperPortfolio` that resolves to this repository. The script resolves
junctions/symlinks with `cd … && pwd -P` so the archive contains the folder
contents, not just the link entry.

## Test results

```text
$ ./ShellScripts/sysinfo.sh
...
 Report generated successfully.

$ ./ShellScripts/backup.sh ~/DeveloperPortfolio
Backup completed successfully.
Archive : backup_2026-12-05_06-55-36.tar.gz
Location: ~/DeveloperPortfolio_Backups
Size    : 2.4M

$ ./ShellScripts/backup.sh
Usage: ./backup.sh <folder>

$ ./ShellScripts/tests/test_scripts.sh
RESULT: 41 passed, 0 failed
```

## Files

| File | Purpose |
|---|---|
| `sysinfo.sh` | Required Script 2A. |
| `backup.sh` | Required Script 2B. |
| `sysinfo_output.txt` | Real stdout from `sysinfo.sh`. |
| `backup_demo.txt` | Real stdout from the successful backup test. |
| `lib/common.sh` | Shared logging helpers used by the extended toolkit. |
| `system_info.sh` | Extended system report with JSON output. |
| `backup_home.sh` | Extended backup with rotation and SHA-256 checksums. |
| `log_analyzer.sh` | Access-log summary: status codes, top paths, slowest requests. |
| `log_cleanup.sh` | Age-based log cleanup with a safe dry-run mode. |
| `health_check.sh` | Disk, memory and HTTP checks with warning/critical exit codes. |
| `run_all.sh` | Runs the extended toolkit against `sample_data/` into `sample_output/`. |
| `tests/test_scripts.sh` | 41 offline self-tests for all of the above. |

The five extended scripts are **additional** practice, not part of the required
Q2 brief. Run them all with:

```bash
./ShellScripts/run_all.sh --skip-network
./ShellScripts/tests/test_scripts.sh
```

> **Environment note.** The primary runs and screenshots were captured in
> Ubuntu 26.04.1 LTS on WSL 2, where `free`, `lscpu` and `ps aux` are available.
> The scripts also detect Git Bash on Windows, where those commands are missing,
> and use clearly labelled fallbacks so they still run without errors.
