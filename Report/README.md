# Project Report

A single printable document that consolidates the capstone for submission or
viva printing.

| File | Purpose |
|---|---|
| `DeveloperPortfolio_Report.pdf` | Final report, A4, 12 pages, generated with headless Chrome. |
| `report.html` | Editable source. Uses only inline CSS; screenshots are referenced from `../Screenshots/`. |

## Contents

1. Executive summary
2. Requirement coverage (the Assessment Map)
3. Q1 — Linux and system documentation
4. Q2 — Shell scripting
5. Q3 — Git, GitHub and APIs
6. Q4 — Portfolio, GitHub, LinkedIn and the live site
7. Commit history
8. Verification and limitations
9. Declaration

The report quotes the captured command and API output verbatim and embeds the
committed screenshots, so nothing in it is retyped for presentation.

## Regenerate the PDF

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build_report.ps1
```

The script finds the installed Chrome automatically, opens `report.html` and
prints it to `DeveloperPortfolio_Report.pdf` without browser headers or footers.
If you edit `report.html`, also update this README when the page count changes.
