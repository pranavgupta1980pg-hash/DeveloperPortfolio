# Assessment Map

A quick index from each capstone requirement to the evidence that satisfies it.
Every screenshot listed is committed in this repository.

| Requirement | Where the evidence lives | Status |
|---|---|---|
| Q1 / CO1 — Linux commands and system documentation | [`Linux/system_profile.md`](Linux/system_profile.md), [`Linux/commands_output.txt`](Linux/commands_output.txt), [`Linux/command_reference.md`](Linux/command_reference.md) | Complete |
| Q1 — required `ls`, `ps`, `df`, `free` outputs | `Linux/commands_output.txt`; screenshot [`Screenshots/linux_commands.png`](Screenshots/linux_commands.png) | Complete (captured on Ubuntu 26.04.1 LTS / WSL 2) |
| Q1 — reproducible system audit | [`Linux/collect_system_info.sh`](Linux/collect_system_info.sh) and [`Linux/ubuntu_capture_guide.md`](Linux/ubuntu_capture_guide.md) | Complete |
| Q2 / CO2 — required `sysinfo.sh` | [`ShellScripts/sysinfo.sh`](ShellScripts/sysinfo.sh), output in `ShellScripts/sysinfo_output.txt` | Complete |
| Q2 / CO2 — required `backup.sh` | [`ShellScripts/backup.sh`](ShellScripts/backup.sh), output in `ShellScripts/backup_demo.txt` | Complete |
| Q2 — quality and testing | 41 automated checks in [`ShellScripts/tests/test_scripts.sh`](ShellScripts/tests/test_scripts.sh); five-script extended toolkit | Complete |
| Q3 / CO3 — public GitHub repository named `DeveloperPortfolio` | <https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio>, Conventional Commit history | Complete — public |
| Q3 / CO3 — API interaction and JSON | [`API/github_profile.json`](API/github_profile.json), [`API/sample_posts.json`](API/sample_posts.json), [`API/jq_output.txt`](API/jq_output.txt), [`API/api_summary.md`](API/api_summary.md) | Complete |
| Q3 — Python API client | [`API/github_api.py`](API/github_api.py), 13 offline tests in [`API/tests/test_github_api.py`](API/tests/test_github_api.py) | Complete |
| Q4 / CO4 — professional resume PDF | [`Portfolio/resume.pdf`](Portfolio/resume.pdf), source [`Portfolio/resume.html`](Portfolio/resume.html) | Complete |
| Q4 / CO4 — LinkedIn profile | [`Portfolio/linkedin_profile.md`](Portfolio/linkedin_profile.md), screenshot [`Screenshots/linkedin_profile.png`](Screenshots/linkedin_profile.png) | Complete — real signed-in capture |
| Q4 / CO4 — GitHub profile | [`Portfolio/github_profile.md`](Portfolio/github_profile.md), screenshot [`Screenshots/github_profile.png`](Screenshots/github_profile.png) | Complete — bio, profile README and pinned repository set |
| Q4 / CO4 — structured learning roadmap | [`Portfolio/learning_roadmap.md`](Portfolio/learning_roadmap.md) | Complete |
| Q4 / CO4 — portfolio website | [`index.html`](index.html), screenshot [`Screenshots/portfolio_website.png`](Screenshots/portfolio_website.png) | Complete — live on GitHub Pages |
| Root README for full marks | [`README.md`](README.md) | Complete |
| Screenshot evidence index | [`Screenshots/README.md`](Screenshots/README.md) | Complete — every required screenshot present |
| Printable submission report | [`Report/DeveloperPortfolio_Report.pdf`](Report/DeveloperPortfolio_Report.pdf) | Complete — 12 pages, generated from `Report/report.html` |

## Honest limitations

- The Linux evidence was captured inside **Ubuntu 26.04.1 LTS on WSL 2**, so
  `lscpu`, `free -h`, `lsblk` and `uname -a` are native Linux commands. WSL
  presents its own memory budget and a virtual block device, so the physical
  16 GB RAM and 512 GB NVMe SSD are cross-checked against the Windows host and
  labelled separately in `Linux/system_profile.md`.
- The repository is public at
  <https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio> and GitHub Pages
  is live at <https://pranavgupta1980pg-hash.github.io/DeveloperPortfolio>.
- The LinkedIn screenshot is a real signed-in capture of the public profile; no
  image was invented. The profile text still needs the headline, About section
  and project entry described in `Portfolio/linkedin_profile.md`.
