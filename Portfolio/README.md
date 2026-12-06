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

The site is built from the root `index.html` and is deployed from `main` /
`/ (root)`:

- **Live site:** <https://pranavgupta1980pg-hash.github.io/DeveloperPortfolio>
- **Repository:** <https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio>

Every push to `main` republishes the site automatically.

## Screenshots

See [`../Screenshots/README.md`](../Screenshots/README.md) for the full evidence
table. The profile evidence is:

- `Screenshots/github_profile.png` — captured from the public GitHub profile.
- `Screenshots/linkedin_profile.png` — real signed-in capture of the LinkedIn
  profile; the recommended headline and About text in
  [`linkedin_profile.md`](linkedin_profile.md) can still be added.

## Commit history

The portfolio was committed in logical stages rather than as one batch. Run
`git log --oneline` for the full Conventional Commit history; the root
[`README.md`](../README.md#commit-history) shows the same list with context.
