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
| `linkedin_profile.png` | Q4: public LinkedIn profile page | Screenshot of the signed-in LinkedIn mobile profile for <https://www.linkedin.com/in/pranav-gupta-1a8356254>. |
| `portfolio_website.png` | Q4: portfolio website rendering | Headless Chrome capture of the deployed GitHub Pages site (minimal monochrome theme). |
| `resume_preview.png` | Q4: one-page resume layout | Headless Chrome capture of `Portfolio/resume.html` (the PDF is generated from the same file). |

## Notes on the profile captures

`github_profile.png` was recaptured on 6 December 2026 after setting the display
name, bio, profile README and pinned repository described in
[`../Portfolio/github_profile.md`](../Portfolio/github_profile.md).

`linkedin_profile.png` is a real screenshot of the signed-in profile, taken on
6 December 2026. It shows the name, degree, university, location and connection
count. The recommended headline, About section and project entry are still to be
applied; the degree line also reads **"Bechlors"** and should be corrected to
**"Bachelors"**. See
[`../Portfolio/linkedin_profile.md`](../Portfolio/linkedin_profile.md).

## Capture tips

- Use a window at least 1280 px wide; keep text at 100% zoom.
- Show the command and its output in the same image for terminal evidence.
- Do not crop out the prompt or the success line.
- Use PNG for screenshots; avoid JPEG artefacts around small terminal text.
- Keep private notifications, email addresses and tokens out of the frame.
