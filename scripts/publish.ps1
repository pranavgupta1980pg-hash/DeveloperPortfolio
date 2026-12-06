# publish.ps1 - create the public GitHub repository and enable GitHub Pages.
#
# Author : Pranav Gupta (Roll 260160024)
# Usage  : powershell -ExecutionPolicy Bypass -File scripts/publish.ps1
#          powershell -ExecutionPolicy Bypass -File scripts/publish.ps1 -SkipPages
#
# Requires: Git, GitHub CLI (gh), and `gh auth login` completed as pranavgupta1980pg-hash.
# See PUBLISH.md for the manual steps and troubleshooting.
# -----------------------------------------------------------------------------

param(
  [switch]$SkipPages
)

$ErrorActionPreference = 'Stop'

$owner = 'pranavgupta1980pg-hash'
$name  = 'DeveloperPortfolio'
$full  = "$owner/$name"
$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $repoRoot

function Fail($message) {
  Write-Host "ERROR: $message" -ForegroundColor Red
  exit 1
}

# 1. Tools and authentication.
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Fail 'git is not installed.' }
if (-not (Get-Command gh  -ErrorAction SilentlyContinue)) { Fail 'GitHub CLI (gh) is not installed. Run: winget install --id GitHub.cli -e' }

gh auth status *> $null
if ($LASTEXITCODE -ne 0) { Fail 'gh is not authenticated. Run: gh auth login' }

$login = (gh api user --jq .login 2>$null)
if ($LASTEXITCODE -ne 0) { Fail 'Could not read the authenticated GitHub user.' }
if ($login -ne $owner) {
  Write-Host "WARNING: authenticated as '$login', expected '$owner'." -ForegroundColor Yellow
}

# 2. The local branch must be main and the working tree clean.
$branch = git rev-parse --abbrev-ref HEAD
if ($branch -ne 'main') {
  Write-Host "Renaming branch '$branch' to 'main'..." -ForegroundColor Cyan
  git branch -M main
}

$dirty = git status --porcelain
if ($dirty) {
  Fail 'The working tree has uncommitted changes. Commit them before publishing.'
}

# 3. Create the repository if it does not exist, otherwise reuse it.
gh repo view $full *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host "Creating public repository $full ..." -ForegroundColor Cyan
  git remote get-url origin *> $null
  if ($LASTEXITCODE -eq 0) {
    # `origin` already exists, so let gh create the repo and then push explicitly.
    gh repo create $full --public --source . --push `
      --description 'Developer ecosystem portfolio: Linux, Bash, APIs, resume and GitHub Pages'
    if ($LASTEXITCODE -ne 0) { Fail 'gh repo create failed.' }
    git push -u origin main
  } else {
    gh repo create $full --public --source . --remote origin --push `
      --description 'Developer ecosystem portfolio: Linux, Bash, APIs, resume and GitHub Pages'
  }
  if ($LASTEXITCODE -ne 0) { Fail 'gh repo create failed.' }
} else {
  Write-Host "Repository $full already exists; pushing main ..." -ForegroundColor Cyan
  git remote get-url origin *> $null
  if ($LASTEXITCODE -ne 0) {
    git remote add origin "https://github.com/$full.git"
  }
  git push -u origin main
  if ($LASTEXITCODE -ne 0) { Fail 'git push failed.' }
}

# 4. Enable GitHub Pages from the repository root on main.
if (-not $SkipPages) {
  Write-Host 'Enabling GitHub Pages (branch main, folder /) ...' -ForegroundColor Cyan
  gh api -X POST "repos/$full/pages" -F 'source[branch]=main' -F 'source[path]=/' *> $null
  if ($LASTEXITCODE -ne 0) {
    Write-Host 'Pages POST returned an error (often 409 when already enabled).' -ForegroundColor Yellow
    Write-Host "Check: gh api repos/$full/pages" -ForegroundColor Yellow
  }
}

Write-Host ''
Write-Host "Repository : https://github.com/$full" -ForegroundColor Green
Write-Host "Live site  : https://$($owner.ToLower()).github.io/$name" -ForegroundColor Green
Write-Host 'Pages can take 2-3 minutes to deploy. See PUBLISH.md for verification.' -ForegroundColor Green
