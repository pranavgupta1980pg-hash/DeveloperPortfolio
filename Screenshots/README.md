# Screenshots — Evidence Index

All images are PNG, captured at a readable resolution. Every screenshot is
referenced from the root [`README.md`](../README.md).

| File | What it proves | How it was captured |
|---|---|---|
| `linux_commands.png` | Q1: `ls -la ~`, `ps aux \| head -10`, `df -h` and `free -h` evidence | Rendered from the real `Linux/commands_output.txt` capture in Git Bash. |
| `sysinfo_demo.png` | Q2: `sysinfo.sh` header, CPU, memory, top 3 processes and success footer | Rendered from the real `ShellScripts/sysinfo_output.txt` run. |
| `backup_demo.png` | Q2: `backup.sh` success message with archive name and size | Rendered from the real `ShellScripts/backup_demo.txt` run against `~/DeveloperPortfolio`. |
| `api_demo.png` | Q3: `curl` + `jq` field extraction, post count and 200/404 checks | Rendered from the real `API/jq_output.txt` capture. |
| `github_profile.png` | Q4: public GitHub profile page | Headless Chrome capture of <https://github.com/Pranavgupta1980>. |
| `linkedin_profile.png` | Q4: LinkedIn profile layout and project evidence | **Preview** built from the public profile data because LinkedIn requires sign-in for automated browsers. Replace with a live capture. |
| `portfolio_website.png` | Q4: GitHub Pages portfolio website rendering | Headless Chrome capture of the local `index.html`. |
| `resume_preview.png` | Q4: one-page resume layout | Headless Chrome capture of `Portfolio/resume.html` (the PDF is generated from the same file). |

## Important replacement step

`linkedin_profile.png` is the only image that is not a literal live-page
capture. LinkedIn serves an `authwall` to headless browsers. Before the viva:

1. Sign in to <https://www.linkedin.com/in/pranav-gupta-1a8356254>.
2. Update the headline, About, Education and DeveloperPortfolio project using
   [`../Portfolio/linkedin_profile.md`](../Portfolio/linkedin_profile.md).
3. Take a clean screenshot of the profile header + About + project section.
4. Overwrite `Screenshots/linkedin_profile.png`.
5. Commit with `docs: replace LinkedIn preview with live profile screenshot`.

Similarly, update `github_profile.png` after adding the display name, bio,
profile README and pinned repository described in
[`../Portfolio/github_profile.md`](../Portfolio/github_profile.md).

## Capture tips

- Use a window at least 1280 px wide; keep text at 100% zoom.
- Show the command and its output in the same image for terminal evidence.
- Do not crop out the prompt or the success line.
- Use PNG for screenshots; avoid JPEG artefacts around small terminal text.
- Keep private notifications, email addresses and tokens out of the frame.
