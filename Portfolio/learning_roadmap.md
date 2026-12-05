# Structured Learning Roadmap

**Owner:** Pranav Gupta · BCA (AI & Data Science), Roll 260160024, Section C
**Created:** December 2026 · **Review cadence:** monthly, last Sunday
**Target:** a data analytics or junior Python developer internship by **December 2027**

---

## 1. Where I am now

An honest audit, based on evidence in this repository rather than on how confident I feel.

| Skill | Evidence I can show | Level (1-5) |
|---|---|---|
| Linux command line | `Linux/` system profile, 30+ command reference, real captured output | 3 |
| Bash scripting | 5 production scripts, 41 passing tests, cron design | 3 |
| Git & GitHub | This repository, staged commits, branch/merge workflow | 3 |
| Python fundamentals | `API/github_api.py`, SwiftCart pipeline, 13 unit tests | 3 |
| REST APIs & JSON | GitHub client with pagination, retries, rate limits | 3 |
| pandas / data cleaning | SwiftCart: 1,800 → 1,766 rows, validation, manifest | 3 |
| SQL | Coursework only; no independent project yet | 2 |
| Statistics | Coursework; used in EDA, not yet in inference | 2 |
| Machine learning | 4 models, SMOTE, pipelines, MLflow, honest metrics | 3 |
| Visualization | Plotly dashboard, Matplotlib figures | 3 |
| Technical writing | READMEs, reports, this roadmap | 3 |
| Cloud / deployment | Not yet | 1 |
| Testing | pytest in SwiftCart, unittest in API lab, Bash self-tests | 3 |

**Strengths to lead with:** reproducible pipelines, clear documentation, Linux/automation.
**Gaps to close first:** SQL depth, statistics, deployment, interview practice.

---

## 2. Goal and success criteria

> **Goal:** secure a 3-6 month internship in data analytics or junior Python development by December 2027, while shipping four public projects that a reviewer can run without asking me questions.

Measurable success criteria:

- [ ] 4 new public repositories, each with a README, tests and a screenshot
- [ ] 150+ SQL practice problems solved (SQLBolt + LeetCode database)
- [ ] 1 deployed application with a public URL
- [ ] 100+ quality job applications, tracked in a spreadsheet
- [ ] 5 mock interviews completed with written feedback
- [ ] LinkedIn and GitHub profiles reviewed by two working professionals

---

## 3. The 12-month plan at a glance

| Phase | Months | Theme | Main deliverable | Hours/week |
|---|---|---|---|---|
| 1 | Jan - Mar 2027 | Depth in Python, SQL and Linux | SQL + Python CLI project | 10 |
| 2 | Apr - Jun 2027 | Data analysis and visual storytelling | Public-data dashboard + report | 10 |
| 3 | Jul - Sep 2027 | Machine learning and deployment | Deployed ML API with CI | 12 |
| 4 | Oct - Dec 2027 | Professional presence and job search | Portfolio v2 + 100 applications | 12 |

---

## 4. Phase 1 - Foundations, properly (January - March 2027)

**Outcome:** I stop learning syntax and start solving problems without a tutorial open.

### Topics

1. **Python**
   - functions, modules, virtual environments, type hints, exceptions
   - file I/O, `pathlib`, `argparse`, `logging`
   - testing with `pytest` (fixtures, parametrisation, coverage)
2. **SQL**
   - `SELECT`, `WHERE`, `GROUP BY`, `HAVING`, joins, subqueries, CTEs
   - window functions (`ROW_NUMBER`, `LAG`, `SUM OVER`)
   - indexes and `EXPLAIN` at a conceptual level
3. **Linux**
   - `grep`, `sed`, `awk`, `xargs`, `find` combinations
   - processes, signals, `systemd` units, cron
   - permissions, users, `ssh`, `scp`
4. **Git**
   - rebase vs merge, conflict resolution, tags, `.gitignore` hygiene
   - pull-request review and conventional commits

### Resources

- Harvard **CS50P** - <https://cs50.harvard.edu/python/>
- **MIT Missing Semester** - <https://missing.csail.mit.edu/>
- **SQLBolt** - <https://sqlbolt.com/>
- **Mode SQL Tutorial** - <https://mode.com/sql-tutorial/>
- **Linux Journey** - <https://linuxjourney.com/>
- Python docs - <https://docs.python.org/3/tutorial/>

### Weekly rhythm (10 hours)

| Day | Focus | Time |
|---|---|---|
| Mon | Python exercises | 90 min |
| Tue | SQL problems | 60 min |
| Wed | Linux / shell practice | 90 min |
| Thu | SQL problems | 60 min |
| Fri | Reading + notes | 60 min |
| Sat | Project work | 3 h |
| Sun | Review, write, publish | 60 min |

### Deliverable

**`sql-sales-analysis`**: a public repository that loads a CSV into SQLite, answers 15 business questions in SQL, and prints a formatted report from Python. Tests cover the query results.

### Milestone (31 March 2027)

- [ ] 75 SQL problems solved
- [ ] `sql-sales-analysis` published with tests
- [ ] Can explain `JOIN`, `GROUP BY` and a window function on a whiteboard

---

## 5. Phase 2 - Analysis and visual storytelling (April - June 2027)

**Outcome:** I can take an unfamiliar dataset and produce a decision-ready report in under a week.

### Topics

- pandas: reshaping (`melt`, `pivot`), `groupby.agg`, time series, categoricals
- statistics: distributions, sampling, confidence intervals, hypothesis tests, effect size
- visual design: chart choice, colour, annotation, honest axes, accessibility
- BI tools: Power BI or Tableau Public (whichever the college provides)
- storytelling: problem → evidence → recommendation → limitation

### Resources

- **Kaggle Learn**: Pandas, Data Visualization, Statistics - <https://www.kaggle.com/learn>
- pandas user guide - <https://pandas.pydata.org/docs/user_guide/>
- **Storytelling with Data** (book, library copy)
- **Datawrapper Academy** - <https://academy.datawrapper.de/>
- **Makeover Monday** - weekly chart critique practice

### Deliverable

**`public-data-dashboard`**: pick one open dataset (transport, air quality or education), clean it reproducibly, publish an interactive dashboard and a one-page written brief with three findings and one recommendation.

### Milestone (30 June 2027)

- [ ] Dashboard live on GitHub Pages or Tableau Public
- [ ] One-page brief with a clear recommendation
- [ ] Three Makeover Monday redesigns posted on LinkedIn

---

## 6. Phase 3 - Machine learning and deployment (July - September 2027)

**Outcome:** a model that someone else can call over HTTP, not just a notebook.

### Topics

- scikit-learn: pipelines, `ColumnTransformer`, cross-validation, imbalanced data
- model evaluation: precision/recall trade-offs, ROC-AUC, calibration, leakage
- experiment tracking: MLflow (already used once)
- deployment: FastAPI, Docker, environment variables, health checks
- CI: GitHub Actions running tests and linting on every push
- cloud: one free-tier deployment (Render, Fly.io or Azure for Students)

### Resources

- scikit-learn user guide - <https://scikit-learn.org/stable/user_guide.html>
- **MLflow docs** - <https://mlflow.org/docs/latest/>
- **FastAPI tutorial** - <https://fastapi.tiangolo.com/tutorial/>
- **Docker Getting Started** - <https://docs.docker.com/get-started/>
- **GitHub Actions docs** - <https://docs.github.com/actions>

### Deliverable

**`delivery-risk-api`**: package the SwiftCart model behind a FastAPI endpoint, containerise it, add `/health` and `/predict`, run tests in GitHub Actions, and deploy it. Document the request/response contract and a curl example.

### Milestone (30 September 2027)

- [ ] Public URL responds with a prediction
- [ ] CI badge green on `main`
- [ ] README explains the model's limits and ethical risks

---

## 7. Phase 4 - Professional presence and job search (October - December 2027)

**Outcome:** a portfolio that converts, and a repeatable interview process.

### Topics

- resume tailoring: one page, keywords from the job description, quantified results
- LinkedIn: headline, about, featured projects, weekly posting
- GitHub: pinned repositories, profile README, issue hygiene
- interview practice: SQL live coding, Python fundamentals, project deep-dives
- communication: STAR answers, explaining trade-offs, asking good questions
- negotiation basics: internship stipends, notice periods, learning value

### Resources

- **GitHub Skills** - <https://skills.github.com/>
- **LeetCode** database problems - <https://leetcode.com/problemset/database/>
- **NeetCode** patterns (free tier)
- **Interviewing.io** blog and mock-interview guides
- College placement cell + two alumni mock interviews

### Deliverable

- Portfolio v2: this repository plus three new projects, all documented
- A tracked application spreadsheet: company, role, source, date, status, follow-up
- A 90-second project pitch recorded and reviewed

### Milestone (31 December 2027)

- [ ] 100+ applications submitted, 20+ replies
- [ ] 5 mock interviews completed
- [ ] 2 offers or a written plan to continue with specific gaps

---

## 8. Project ladder

Each project adds one new capability. None repeats the last.

| # | Project | New skill | When |
|---|---|---|---|
| 1 | `DeveloperPortfolio` (done) | Linux, Bash, APIs, docs | Dec 2026 |
| 2 | `sql-sales-analysis` | SQL + Python integration | Q1 2027 |
| 3 | `public-data-dashboard` | pandas, BI, storytelling | Q2 2027 |
| 4 | `delivery-risk-api` | FastAPI, Docker, CI/CD | Q3 2027 |
| 5 | `portfolio-v2` | personal site, writing, polish | Q4 2027 |

---

## 9. Monthly review ritual

On the last Sunday of every month, answer five questions in a journal file:

1. What did I ship that someone else can use?
2. Which skill did I practise most, and what is the evidence?
3. What did I avoid because it felt uncomfortable?
4. What is the one thing I will finish next month?
5. Is my public profile (GitHub, LinkedIn, resume) still accurate?

Update the tracking board and adjust the next month's plan. If a phase slips by more than three weeks, cut scope rather than hours.

---

## 10. Tracking board

Use a GitHub Projects board with five columns: **Backlog → This month → In progress → Review → Done**.

Suggested cards for the first month:

- [ ] Set up `sql-sales-analysis` repository and sample database
- [ ] Complete SQLBolt lessons 1-12
- [ ] Rewrite `backup_home.sh` in Python as an exercise
- [ ] Read MIT Missing Semester: shell tools and scripting
- [ ] Publish one LinkedIn post about the DeveloperPortfolio

---

## 11. Risks and mitigations

| Risk | Likelihood | Mitigation |
|---|---|---|
| College workload crowds out the plan | High | Protect Saturday mornings; reduce to 6 h/week rather than skipping |
| Tutorial hell (watching without building) | High | Every topic ends with a committed artefact, not a certificate |
| Perfectionism delays publishing | Medium | Ship a working version, then improve in public commits |
| No response to applications | Medium | Ask two reviewers to critique the resume and GitHub before mass applying |
| Hardware limits (16 GB RAM) | Low | Use free cloud notebooks (Colab/Kaggle) for heavy experiments |
| Comparing myself to senior developers | Medium | Track against last month's self, not against strangers online |

---

## 12. Foundation already completed

| Item | Evidence | Date |
|---|---|---|
| Linux system documentation | `Linux/system_profile.md` | Dec 2026 |
| Bash automation toolkit | `ShellScripts/` with 41 tests | Dec 2026 |
| REST API client | `API/github_api.py` with 13 tests | Dec 2026 |
| Resume and profiles | `Portfolio/` | Dec 2026 |
| End-to-end analytics capstone | `swiftcart-delivery-analytics` repository | Nov 2026 |

This roadmap starts from that baseline. The next commit is the first SQL exercise.
