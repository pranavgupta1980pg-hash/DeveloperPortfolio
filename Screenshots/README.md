# Screenshots — Evidence Index

All images are PNG, captured at a readable resolution. Every screenshot is
referenced from the root [`README.md`](../README.md).

| File | What it proves | How it was captured |
|---|---|---|
| `linux_commands.png` | Q1: `ls -la ~`, `ps aux \| head -10`, `df -h` and `free -h` evidence | Rendered from the real `Linux/commands_output.txt` capture in Ubuntu 26.04.1 LTS on WSL 2. |
| `sysinfo_demo.png` | Q2: `sysinfo.sh` header, CPU, memory, top 3 processes and success footer | Rendered from the real `ShellScripts/sysinfo_output.txt` run. |
| `backup_demo.png` | Q2: `backup.sh` success message with archive name and size | Rendered from the real `ShellScripts/backup_demo.txt` run against `~/DeveloperPortfolio`. |
| `api_demo.png` | Q3: `curl` + `jq` field extraction, post count and 200/404 checks | Rendered from the real `API/jq_output.txt` capture. |
| `github_profile.png` | Q4: public GitHub profile page | Headless Chrome capture of <https://github.com/pranavgupta1980pg-hash>. |
| `portfolio_website.png` | Q4: portfolio website rendering | Headless Chrome capture of the deployed GitHub Pages site. |
| `resume_preview.png` | Q4: one-page resume layout | Headless Chrome capture of `Portfolio/resume.html` (the PDF is generated from the same file). |

## Missing evidence you must add

`linkedin_profile.png` is **not committed**. LinkedIn serves an authentication
wall to automated browsers, and an invented profile image would be false
evidence. Capture the real page yourself before the viva:

1. Sign in to <https://www.linkedin.com/in/pranav-gupta-1a8356254>.
2. Update the headline, About, Education and DeveloperPortfolio project using
   [`../Portfolio/linkedin_profile.md`](../Portfolio/linkedin_profile.md).
3. Take a clean screenshot of the profile header, About and project section.
4. Save it as `Screenshots/linkedin_profile.png`.
5. Add it to the repository, then reference it from the root `README.md` and
   `Portfolio/README.md` (or leave those references as the pending note).

`github_profile.png` was recaptured on 6 December 2026 after setting the display
name, bio, profile README and pinned repository described in
[`../Portfolio/github_profile.md`](../Portfolio/github_profile.md). Only the
LinkedIn capture remains outstanding.

## Capture tips

- Use a window at least 1280 px wide; keep text at 100% zoom.
- Show the command and its output in the same image for terminal evidence.
- Do not crop out the prompt or the success line.
- Use PNG for screenshots; avoid JPEG artefacts around small terminal text.
- Keep private notifications, email addresses and tokens out of the frame.
