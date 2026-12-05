# Portfolio — Q4 (CO4)

Professional artefacts for Pranav Gupta: resume, learning roadmap, GitHub and
LinkedIn evidence, and the source for the GitHub Pages portfolio.

## Files

| File | Purpose |
|---|---|
| `resume.pdf` | One-page, ATS-friendly technical resume (required deliverable). |
| `resume.html` | Editable source used to print the PDF; keep for future updates. |
| `learning_roadmap.md` | Semester-wise roadmap from foundations to full-stack + AI. |
| `github_profile.md` | Profile checklist, bio, profile README and pinning instructions. |
| `linkedin_profile.md` | Headline, About, education, project entry and screenshot steps. |
| `../index.html` | GitHub Pages site at the repository root. |

## Resume

`resume.pdf` includes:

- a header with **GitHub** and **LinkedIn** URLs,
- the BCA (AI & DS) education entry with university, batch and roll number,
- a categorised technical-skills section,
- two project entries, including **DeveloperPortfolio** with its GitHub link,
- a planned AWS certification and a short additional-information section.

To regenerate the PDF after editing `resume.html`:

```bash
# Chrome / Edge on Windows
chrome --headless=new --disable-gpu --no-pdf-header-footer \
  --print-to-pdf=Portfolio/resume.pdf \
  Portfolio/resume.html
```

The committed PDF is one A4 page (verified with `pypdf`).

## Learning roadmap

The roadmap covers:

- **Semester 1 (current):** Linux, Bash, Git/GitHub, APIs/JSON, Markdown and
  this capstone as the first integrated milestone.
- **Semester 2:** data structures, DBMS/SQL, web basics and Python practice.
- **Semester 3 onwards:** the **Full-Stack Development with AI** specialisation
  (React, Node/Express, PostgreSQL, Docker, CI/CD, LLM integration).
- **Certification before the end of Semester 2:** AWS Certified Cloud
  Practitioner (CLF-C02), target 30 April 2027.

## GitHub Pages

The site is built from the root `index.html`:

1. Push the repository to GitHub.
2. **Settings → Pages → Build and deployment → Deploy from a branch**.
3. Branch: `main`; folder: `/ (root)`; Save.
4. Wait 2–3 minutes and open
   <https://pranavgupta1980.github.io/DeveloperPortfolio>.

## Screenshots

See [`../Screenshots/README.md`](../Screenshots/README.md) for the full evidence
table. The profile evidence is:

- `Screenshots/github_profile.png` — captured from the public GitHub profile.
- `Screenshots/linkedin_profile.png` — **not committed**; capture it from a
  signed-in browser after applying [`linkedin_profile.md`](linkedin_profile.md).
  No invented profile image is included.

## Commit history

The portfolio was committed in logical stages rather than as one batch:

```text
chore: initialise DeveloperPortfolio repository
docs: add system profile and Linux command outputs
feat: add portable Linux system evidence collector
feat: add sysinfo.sh system report
feat: add backup.sh folder backup utility
feat: add extended shell automation toolkit
test: capture sysinfo and backup script output
data: add GitHub and JSONPlaceholder API responses and summary
feat: add paginated GitHub client and offline tests
docs: add technical resume PDF
docs: add personalised learning roadmap
docs: add GitHub and LinkedIn profile screenshots
feat: add GitHub Pages portfolio website
docs: finalise README and publishing guide
```
