# Publishing DeveloperPortfolio

The repository and GitHub Pages site are already published. This file keeps the
original one-time setup procedure for reference and for rebuilding on a new
machine.

**Repository:** <https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio>  
**Live site:** <https://pranavgupta1980pg-hash.github.io/DeveloperPortfolio>

## 1. Sign in to GitHub CLI

```powershell
gh auth login
```

Choose **GitHub.com → HTTPS → Login with a web browser**, then paste the
one-time code. Confirm the account is `pranavgupta1980pg-hash`:

```powershell
gh auth status
```

If `gh` is not installed:

```powershell
winget install --id GitHub.cli -e
```

## 2. Create the public repository and push

From the repository root:

```powershell
cd "C:\Users\Subha Gupta\OneDrive\Documents\Default Project\DeveloperPortfolio"

# The local history already exists on the main branch.
# `gh repo create` adds `origin` and pushes for you.
gh repo create pranavgupta1980pg-hash/DeveloperPortfolio `
  --public `
  --source . `
  --remote origin `
  --push `
  --description "Developer ecosystem portfolio: Linux, Bash, APIs, resume and GitHub Pages"
```

`gh repo create` is idempotent enough for a first publish. If `origin` already
exists, skip the command above and run `git push -u origin main` instead. If the
repository already exists, use `git push -u origin main` as well.

Verify:

```powershell
gh repo view pranavgupta1980pg-hash/DeveloperPortfolio --web
git log --oneline
```

## 3. Enable GitHub Pages

### Option A — CLI

```powershell
gh api -X POST repos/pranavgupta1980pg-hash/DeveloperPortfolio/pages `
  -F "source[branch]=main" `
  -F "source[path]=/"
```

If Pages is already enabled, the API returns `409 Already exists`; that is
harmless. Check the result:

```powershell
gh api repos/pranavgupta1980pg-hash/DeveloperPortfolio/pages
```

### Option B — Web UI

1. Open the repository on GitHub.
2. **Settings → Pages**.
3. **Build and deployment → Source:** *Deploy from a branch*.
4. **Branch:** `main` · **Folder:** `/ (root)` → **Save**.
5. Wait 2–3 minutes.

## 4. Verify the live site

```powershell
curl.exe -I https://pranavgupta1980pg-hash.github.io/DeveloperPortfolio/
```

A `200`/`301` response means the site is live. Open
<https://pranavgupta1980pg-hash.github.io/DeveloperPortfolio> and check:

- the hero shows **Pranav Gupta**, BCA (AI & DS), Batch 2026–2029;
- the project cards link to both repositories;
- the Contact section links to GitHub and LinkedIn;
- the layout is readable on a narrow window (responsive check).

> The first deployment can take a few minutes, and a `404` immediately after
> saving is normal. Re-check the **Actions** tab for the `pages build and
> deployment` workflow.

## 5. Post-publish profile updates (recommended)

These settings need a signed-in browser and are not part of the repository:

1. **GitHub profile:** set the display name, bio, location and website from
   [`Portfolio/github_profile.md`](Portfolio/github_profile.md), publish the
   profile README, and pin `DeveloperPortfolio`.
2. **LinkedIn:** apply the headline, About and project entry from
   [`Portfolio/linkedin_profile.md`](Portfolio/linkedin_profile.md).
3. Re-capture `Screenshots/github_profile.png` and capture
   `Screenshots/linkedin_profile.png` from the signed-in profiles. The LinkedIn
   image is intentionally absent until a real capture is available.
4. Commit the refreshed evidence:

   ```powershell
   git add Screenshots
   git commit -m "docs: refresh profile screenshots after publishing"
   git push
   ```

## Troubleshooting

| Symptom | Fix |
|---|---|
| `gh: not logged in` | Run `gh auth login` and retry. |
| `remote origin already exists` | `git remote set-url origin https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio.git` |
| `repository not found` on push | The repo was not created, or the account lacks access. Run `gh repo create` again. |
| Pages shows 404 | Confirm branch `main`, folder `/ (root)`, and that `index.html` is at the repository root. |
| Pages builds an old version | Push a new commit or re-run the workflow from the **Actions** tab. |
| LinkedIn screenshot is missing | Expected: LinkedIn blocks automated capture. Sign in, update the profile, capture the page and add `Screenshots/linkedin_profile.png` as described in [`Screenshots/README.md`](Screenshots/README.md). |
