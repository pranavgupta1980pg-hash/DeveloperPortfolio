#requires -Version 5.1
<#
.SYNOPSIS
    Regenerate Report/DeveloperPortfolio_Report.pdf from Report/report.html.

.DESCRIPTION
    Finds an installed Chrome, prints the report HTML to A4 PDF with no browser
    header or footer, and reports the resulting file size.
#>

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$html = Join-Path $root 'Report\report.html'
$pdf = Join-Path $root 'Report\DeveloperPortfolio_Report.pdf'

if (-not (Test-Path $html)) {
    throw "Report source not found: $html"
}

$candidates = @(
    (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
    (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe'),
    (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe')
) | Where-Object { $_ -and (Test-Path $_) }

$browser = $candidates | Select-Object -First 1
if (-not $browser) {
    throw 'Chrome or Edge was not found. Install one or print Report/report.html manually.'
}

$source = (New-Object System.Uri($html)).AbsoluteUri

& $browser --headless=new --disable-gpu --no-pdf-header-footer `
    --virtual-time-budget=15000 --print-to-pdf="$pdf" $source | Out-Null

if (-not (Test-Path $pdf)) {
    throw "PDF was not created: $pdf"
}

$sizeKb = [math]::Round((Get-Item $pdf).Length / 1KB)
Write-Host "Wrote $pdf ($sizeKb KB)"
