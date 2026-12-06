# DeveloperPortfolio

**Pranav Gupta** · BCA (Artificial Intelligence &amp; Data Science) · Section C  
**Roll number:** 260160024 · **Batch:** 2026–2029  
**University:** K. R. Mangalam University, School of Engineering &amp; Technology (SOET)

[![GitHub](https://img.shields.io/badge/GitHub-pranavgupta1980pg-hash-181717?logo=github)](https://github.com/pranavgupta1980pg-hash)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-pranav--gupta--1a8356254-0A66C2?logo=linkedin)](https://www.linkedin.com/in/pranav-gupta-1a8356254)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A beginner developer ecosystem portfolio that connects four kinds of evidence:
the machine I work on, the scripts I write, the APIs I can consume, and the
professional profile I am building. Every claim below has a file, a command or
a screenshot behind it.

> **Publication status:** the repository and its commit history are complete
> locally, but it has **not been pushed to GitHub yet**. [`PUBLISH.md`](PUBLISH.md)
> contains the one-time publish and GitHub Pages steps. URLs labelled
> *(after publishing)* will exist only after those steps run.
>
> **Grader shortcut:** [`Assessment_Map.md`](Assessment_Map.md) maps every
> requirement to the file that satisfies it.

## What is inside

| Folder | Question | Evidence |
|---|---|---|
| [`Linux/`](Linux/) | **Q1 — CO1** | System profile, required command outputs, binary conversion and a reproducible collector. |
| [`ShellScripts/`](ShellScripts/) | **Q2 — CO2** | Executable `sysinfo.sh` and `backup.sh`, real output files and screenshots. |
| [`API/`](API/) | **Q3 — CO3** | GitHub Users + JSONPlaceholder JSON, `jq` extraction, Python client and a written API summary. |
| [`Portfolio/`](Portfolio/) | **Q4 — CO4** | One-page resume PDF, semester-wise roadmap, GitHub profile guide and LinkedIn profile plan. |
| [`Screenshots/`](Screenshots/) | All sections | Terminal, API, profile, website and resume evidence. |
| [`index.html`](index.html) | Q4 — CO4 | Responsive GitHub Pages portfolio. |

## Repository structure

```text
DeveloperPortfolio/
├── Linux/
│   ├── system_profile.md
│   ├── commands_output.txt
│   ├── capture_commands.sh
│   ├── collect_system_info.sh
│   ├── command_reference.md
│   ├── ubuntu_capture_guide.md
│   └── README.md
├── ShellScripts/
│   ├── sysinfo.sh
│   ├── backup.sh
│   ├── sysinfo_output.txt
│   ├── backup_demo.txt
│   ├── system_info.sh
│   ├── backup_home.sh
│   ├── health_check.sh
│   ├── log_analyzer.sh
│   ├── log_cleanup.sh
│   ├── run_all.sh
│   ├── lib/common.sh
│   ├── sample_data/
│   ├── tests/test_scripts.sh
│   └── README.md
├── API/
│   ├── github_profile.json
│   ├── sample_posts.json
│   ├── jq_output.txt
│   ├── api_summary.md
│   ├── api_commands.sh
│   ├── api_fetch.py
│   ├── github_api.py
│   ├── samples/
│   ├── tests/test_github_api.py
│   └── README.md
├── Portfolio/
│   ├── resume.pdf
│   ├── resume.html
│   ├── learning_roadmap.md
│   ├── github_profile.md
│   ├── linkedin_profile.md
│   └── README.md
├── Screenshots/
│   ├── linux_commands.png
│   ├── sysinfo_demo.png
│   ├── backup_demo.png
│   ├── api_demo.png
│   ├── github_profile.png
│   ├── portfolio_website.png
│   ├── resume_preview.png
│   └── README.md
├── scripts/
│   └── publish.ps1
├── .gitignore
├── .gitattributes
├── Assessment_Map.md
├── LICENSE
├── PUBLISH.md
├── index.html
└── README.md
```

## Q1 — Linux commands and system documentation (CO1)

The workstation is an HP Victus 15 with a **12th Gen Intel Core i5-12450H**
(8 cores / 12 logical processors), **16 GB RAM**, a **512 GB Samsung NVMe SSD**
and **Windows 11 Home Single Language** (build 26300). The full two-column
specification table, the command evidence and the environment note are in
[`Linux/system_profile.md`](Linux/system_profile.md).

**Binary conversion**

| Conversion | Working | Result |
|---|---|---|
| Decimal 75 → binary | 75÷2=37 R1 · 37÷2=18 R1 · 18÷2=9 R0 · 9÷2=4 R1 · 4÷2=2 R0 · 2÷2=1 R0 · 1÷2=0 R1 | **1001011₂** |
| Binary 110101 → decimal | 1×32 + 1×16 + 0×8 + 1×4 + 0×2 + 1×1 | **53₁₀** |

Computers use binary because digital circuits have two stable voltage states,
which makes storage and logic simpler and more reliable than multi-level
circuits.

**Required command outputs:** [`Linux/commands_output.txt`](Linux/commands_output.txt)  
**Screenshot:** [`Screenshots/linux_commands.png`](Screenshots/linux_commands.png)

![Q1 — Linux command outputs](Screenshots/linux_commands.png)

> **Environment note.** The Q1 transcript was captured inside **Ubuntu 26.04.1
> LTS on WSL 2**, so `lscpu`, `free -h`, `lsblk` and `uname -a` are native Linux
> commands. WSL exposes its own 7.6 GiB memory budget and a virtual block device;
> the physical 16 GB RAM and 512 GB Samsung NVMe SSD were cross-checked against
> the Windows host. The full evidence and re-capture commands are in
> [`Linux/system_profile.md`](Linux/system_profile.md) and
> [`Linux/commands_output.txt`](Linux/commands_output.txt).

## Q2 — Shell scripting and automation (CO2)

The two required scripts are executable, include an author comment and validate
their inputs. They were tested without errors inside Ubuntu 26.04.1 LTS on WSL 2.
Five additional automation scripts (system inventory, home backup with rotation,
log analysis, log cleanup and health checks) and a 41-check test suite
demonstrate the same practices at a larger scale.

### `sysinfo.sh`

```bash
chmod +x ShellScripts/sysinfo.sh
./ShellScripts/sysinfo.sh > ShellScripts/sysinfo_output.txt
```

The report includes the student header, CPU model, core count, memory usage,
the top three CPU processes and the footer **“Report generated successfully.”**

**Output:** [`ShellScripts/sysinfo_output.txt`](ShellScripts/sysinfo_output.txt)  
**Screenshot:** [`Screenshots/sysinfo_demo.png`](Screenshots/sysinfo_demo.png)

![Q2 — sysinfo.sh report](Screenshots/sysinfo_demo.png)

### `backup.sh`

```bash
chmod +x ShellScripts/backup.sh
./ShellScripts/backup.sh ~/DeveloperPortfolio
```

It creates `~/DeveloperPortfolio_Backups/backup_YYYY-MM-DD_HH-MM-SS.tar.gz`,
prints the archive name and size, and appends a timestamped success line to
`~/DeveloperPortfolio_Backups/backup.log`. With no argument it prints exactly:

```text
Usage: ./backup.sh <folder>
```

**Output:** [`ShellScripts/backup_demo.txt`](ShellScripts/backup_demo.txt)  
**Screenshot:** [`Screenshots/backup_demo.png`](Screenshots/backup_demo.png)

![Q2 — backup.sh success message](Screenshots/backup_demo.png)

### Extended automation toolkit

| Script | Purpose |
|---|---|
| `system_info.sh` | System report with JSON output. |
| `backup_home.sh` | Home backup with rotation and SHA-256 checksums. |
| `log_analyzer.sh` | Access-log summary: status codes, top paths, slowest requests. |
| `log_cleanup.sh` | Age-based cleanup with a safe dry-run mode. |
| `health_check.sh` | Disk, memory and HTTP checks with warning/critical exit codes. |
| `run_all.sh` | Runs the toolkit against `sample_data/` into `sample_output/`. |

```bash
./ShellScripts/run_all.sh --skip-network
./ShellScripts/tests/test_scripts.sh   # RESULT: 41 passed, 0 failed
```

Full behaviour and captured output are documented in
[`ShellScripts/README.md`](ShellScripts/README.md).

## Q3 — GitHub repository and API interaction (CO3)

### Repository quality

- Repository named exactly **DeveloperPortfolio**, ready to publish (see
  [`PUBLISH.md`](PUBLISH.md)).
- `.gitignore` covers `__pycache__/`, `*.pyc`, `.env` and `.DS_Store`.
- A staged **Conventional Commit** history, with one commit per deliverable
  rather than one giant commit.
- Root README introduces the portfolio, lists all four sections and links to
  GitHub and LinkedIn.
- All five required folders are present.

```bash
git log --oneline
```

### API evidence

| File | Source |
|---|---|
| [`API/github_profile.json`](API/github_profile.json) | `https://api.github.com/users/pranavgupta1980pg-hash` |
| [`API/sample_posts.json`](API/sample_posts.json) | `https://jsonplaceholder.typicode.com/posts` |
| [`API/jq_output.txt`](API/jq_output.txt) | Exact commands + 200/404 status codes |
| [`API/api_summary.md`](API/api_summary.md) | REST explanation, status codes and the jq filter explained |

```bash
curl https://api.github.com/users/pranavgupta1980pg-hash > API/github_profile.json
cat API/github_profile.json | jq '{name:.name, repos:.public_repos, followers:.followers, joined:.created_at}'

curl https://jsonplaceholder.typicode.com/posts > API/sample_posts.json
cat API/sample_posts.json | jq length
```

Observed output:

```json
{
  "name": "Pranav Gupta",
  "repos": 5,
  "followers": 0,
  "joined": "2025-09-02T11:02:46Z"
}
```

```text
100
```

The profile exposes the display name **Pranav Gupta**, and the repository count
includes the published `DeveloperPortfolio` repository. The JSONPlaceholder
collection contains 100 posts. A missing repository returns **404**, while both
successful requests return **200**.

**Screenshot:** [`Screenshots/api_demo.png`](Screenshots/api_demo.png)

![Q3 — curl and jq evidence](Screenshots/api_demo.png)

## Q4 — Developer portfolio and career roadmap (CO4)

### Resume

[`Portfolio/resume.pdf`](Portfolio/resume.pdf) is a one-page, single-column,
ATS-friendly resume with clickable GitHub and LinkedIn URLs, education,
categorised technical skills, the DeveloperPortfolio project and a planned AWS
certification. The editable source is [`Portfolio/resume.html`](Portfolio/resume.html).

![Resume preview](Screenshots/resume_preview.png)

### Learning roadmap

[`Portfolio/learning_roadmap.md`](Portfolio/learning_roadmap.md) covers:

- **Semester 1 (current):** Linux, Bash, Git/GitHub, APIs/JSON, Markdown and
  this capstone as the first integrated milestone.
- **Semester 2:** data structures, DBMS/SQL, web basics and Python practice.
- **Semester 3 onwards:** **Full-Stack Development with AI** — React,
  Node/Express, PostgreSQL, Docker, CI/CD and LLM integration.
- **Certification before the end of Semester 2:** **AWS Certified Cloud
  Practitioner (CLF-C02)**, target 30 April 2027.

### GitHub profile

**Profile:** <https://github.com/pranavgupta1980pg-hash>  
**Screenshot:** [`Screenshots/github_profile.png`](Screenshots/github_profile.png)  
**Setup guide + profile README:** [`Portfolio/github_profile.md`](Portfolio/github_profile.md)

![GitHub profile](Screenshots/github_profile.png)

### LinkedIn profile

**Profile:** <https://www.linkedin.com/in/pranav-gupta-1a8356254>  
**Headline, About and project entry:** [`Portfolio/linkedin_profile.md`](Portfolio/linkedin_profile.md)

A signed-in LinkedIn screenshot is **not committed**. LinkedIn serves an
authentication wall to automated browsers, and inventing a profile image would
be misleading evidence. Apply the text in the guide, capture your own profile,
and add it as `Screenshots/linkedin_profile.png`; the exact steps are in
[`Screenshots/README.md`](Screenshots/README.md).

### Portfolio website (GitHub Pages-ready)

The root [`index.html`](index.html) contains:

- name, university and batch in the header;
- an About Me paragraph;
- a skills section with badges;
- project cards for **DeveloperPortfolio** and SwiftCart, each with a GitHub link;
- a contact section with GitHub, LinkedIn and repository links.

**Deployment URL (after publishing):** <https://pranavgupta1980pg-hash.github.io/DeveloperPortfolio>

![Portfolio website](Screenshots/portfolio_website.png)

**Deploy:** Settings → Pages → Deploy from a branch → `main` → `/ (root)` → Save.
Wait 2–3 minutes, then open the URL above.

## How to run

```bash
git clone https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio.git
cd DeveloperPortfolio

chmod +x Linux/*.sh ShellScripts/*.sh API/*.sh

./Linux/capture_commands.sh
./Linux/collect_system_info.sh
./ShellScripts/sysinfo.sh
./ShellScripts/backup.sh ~/DeveloperPortfolio
./ShellScripts/tests/test_scripts.sh

./API/api_commands.sh      # requires curl and jq
python API/api_fetch.py    # Python-only alternative
python API/github_api.py   # extended client: pagination, retries, summary
```

> Before the repository is published, run the same commands from the local
> folder; `git clone` only works after step 1 of [`PUBLISH.md`](PUBLISH.md).

## Publishing

The repository is prepared locally and the commit history is complete. To make
it public and turn on GitHub Pages:

```powershell
gh auth login
powershell -ExecutionPolicy Bypass -File scripts/publish.ps1
```

Manual commands, verification steps and troubleshooting are in
[`PUBLISH.md`](PUBLISH.md). The target URLs are:

- Repository — <https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio>
- Site (after publishing) — <https://pranavgupta1980pg-hash.github.io/DeveloperPortfolio>

## Commit history

The work was committed question by question, as required. Full output of
`git log --oneline`:

```text
5632815 docs: correct test counts and refresh resume evidence
ea73ac5 fix: capture Linux evidence inside Ubuntu WSL 2
13f9562 docs: clarify the Linux capture environment
a293e6b docs: add assessment map for graders
487c3b5 chore: refresh captured Linux command evidence
0fdd467 fix: remove unverifiable LinkedIn screenshot and correct claims
a3a0e22 chore: enforce LF line endings for scripts and docs
a302898 docs: finalise README and publishing guide
d92d648 feat: add GitHub Pages portfolio website
09d15c7 docs: add GitHub profile screenshot and profile guides
c34605a docs: add personalised learning roadmap
7efed98 docs: add technical resume PDF
6a4dc51 feat: add paginated GitHub client and offline tests
d10e677 data: add GitHub and JSONPlaceholder API responses and summary
3cadd15 test: capture sysinfo and backup script output
8e7d374 feat: add extended shell automation toolkit
1d91cbe feat: add backup.sh folder backup utility
cccd15c feat: add sysinfo.sh system report
3c4ba05 feat: add portable Linux system evidence collector
3ac4f97 docs: add system profile and Linux command outputs
d09be01 chore: initialise DeveloperPortfolio repository
```

## Profiles

| Platform | URL |
|---|---|
| GitHub | <https://github.com/pranavgupta1980pg-hash> |
| LinkedIn | <https://www.linkedin.com/in/pranav-gupta-1a8356254> |
| Portfolio site (after publishing) | <https://pranavgupta1980pg-hash.github.io/DeveloperPortfolio> |
| Repository (after publishing) | <https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio> |

## Academic integrity

All scripts, documentation, screenshots and analysis in this repository were
produced by **Pranav Gupta** for the DeveloperPortfolio capstone. API responses
come from the public GitHub and JSONPlaceholder services and are stored exactly
as received. The lecture material from K. R. Mangalam University informed the
structure of the resume, roadmap and profile guidance; the implementation and
wording are original.

## License

[MIT](LICENSE) © 2026 Pranav Gupta
