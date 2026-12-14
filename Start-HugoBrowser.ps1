[CmdletBinding()]
param(
    [string]$BrowserRoot,
    [string]$FirefoxExe
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrWhiteSpace($scriptRoot)) {
    throw "Unable to determine the HUGO-BROWSER package directory. Run this script from its extracted folder."
}
if ([string]::IsNullOrWhiteSpace($BrowserRoot)) {
    $BrowserRoot = Join-Path $scriptRoot "Browser"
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

if ([string]::IsNullOrWhiteSpace($FirefoxExe)) {
    $FirefoxExe = Find-Firefox -Root $BrowserRoot
}
if (-not (Test-Path -LiteralPath $FirefoxExe -PathType Leaf)) {
    throw "Firefox executable not found: $FirefoxExe"
}

$FirefoxExe = (Resolve-Path -LiteralPath $FirefoxExe).Path
$signature = Get-AuthenticodeSignature -FilePath $FirefoxExe
if ($signature.Status -ne "Valid" -or $signature.SignerCertificate.Subject -notmatch "CN=Mozilla Corporation") {
    throw "Firefox Authenticode verification failed. Expected a valid Mozilla Corporation signature; status=$($signature.Status); signer=$($signature.SignerCertificate.Subject)."
}

$profile = Join-Path $env:LOCALAPPDATA "HUGO-BROWSER\\GeckoProfile"
New-Item -ItemType Directory -Force -Path $profile | Out-Null

Write-Host ""
Write-Host " HUGO BROWSER — Standard Gecko mode" -ForegroundColor Cyan
Write-Host " Browser : $FirefoxExe"
Write-Host " Profile : $profile"
Write-Host ""
Write-Host "Tor mode is currently unavailable. This launcher does not start a Tor daemon,"
Write-Host "configure a SOCKS proxy, or silently switch between network modes." -ForegroundColor Yellow
Write-Host ""

$arguments = '-no-remote -profile "' + $profile + '"'
$browser = Start-Process -FilePath $FirefoxExe -ArgumentList $arguments -PassThru
$browser.WaitForExit()
if ($browser.ExitCode -ne 0) {
    throw "Firefox exited with code $($browser.ExitCode)."
}
