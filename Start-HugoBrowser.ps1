[CmdletBinding()]
param(
    [string]$BrowserRoot,
    [string]$TorRoot,
    [string]$FirefoxExe
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

# Resolve paths after PowerShell has entered script execution. Automatic
# variables such as $PSScriptRoot can be empty while parameter defaults
# are being evaluated by some launch paths.
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrWhiteSpace($scriptRoot)) {
    throw "Unable to determine the HUGO-BROWSER package directory. Run this script from its extracted folder."
}
if ([string]::IsNullOrWhiteSpace($BrowserRoot)) {
    $BrowserRoot = Join-Path $scriptRoot "Browser"
}
if ([string]::IsNullOrWhiteSpace($TorRoot)) {
    $TorRoot = Join-Path $scriptRoot "Tor"
}

function Find-Firefox([string]$Root) {
    if (-not (Test-Path -LiteralPath $Root -PathType Container)) {
        throw "Browser folder not found: $Root"
    }
    $candidates = @(Get-ChildItem -LiteralPath $Root -Filter "firefox.exe" -File -Recurse |
        Where-Object { $_.FullName -notmatch '[\\/](uninstall|updated|distribution)[\\/]' } |
        Sort-Object FullName)
    if ($candidates.Count -eq 0) { throw "firefox.exe was not found under: $Root" }
    if ($candidates.Count -gt 1) {
        $preferred = @($candidates | Where-Object { $_.Directory.Name -eq "bin" })
        if ($preferred.Count -eq 1) { return $preferred[0].FullName }
        throw "Multiple firefox.exe files found. Pass -FirefoxExe with the exact executable path."
    }
    return $candidates[0].FullName
}

if (-not (Test-Path -LiteralPath $TorRoot -PathType Container)) {
    throw "Tor runtime folder not found: $TorRoot. Extract the verified HUGO-BROWSER Tor runtime there."
}
if (-not (Get-ChildItem -LiteralPath $TorRoot -Filter "tor.exe" -File -Recurse | Select-Object -First 1)) {
    throw "tor.exe was not found under: $TorRoot"
}
if ([string]::IsNullOrWhiteSpace($FirefoxExe)) {
    $FirefoxExe = Find-Firefox -Root $BrowserRoot
}
if (-not (Test-Path -LiteralPath $FirefoxExe -PathType Leaf)) {
    throw "Firefox executable not found: $FirefoxExe"
}

$torScripts = Join-Path $scriptRoot "browser\\windows\\tor"
$torLauncher = Join-Path $torScripts "Launch-HugoTorFirefox.ps1"
if (-not (Test-Path -LiteralPath $torLauncher -PathType Leaf)) {
    throw "HUGO Tor launcher scripts are missing: $torScripts"
}

Write-Host ""
Write-Host " HUGO BROWSER — Tor session" -ForegroundColor Cyan
Write-Host " Browser : $FirefoxExe"
Write-Host " Tor     : $TorRoot"
Write-Host " Proxy   : SOCKS5h 127.0.0.1:9150"
Write-Host ""
Write-Host "Tor will be tested before the browser opens. The managed Tor process"
Write-Host "will be stopped when the browser session closes." -ForegroundColor Gray
Write-Host ""

& $torLauncher -FirefoxExe $FirefoxExe -TorRoot $TorRoot
