[CmdletBinding()]
param([string]$StateRoot = (Join-Path $env:LOCALAPPDATA "HUGO-BROWSER\Tor"))
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$pidFile = Join-Path $StateRoot "tor.pid"
if (-not (Test-Path -LiteralPath $pidFile)) { Write-Output "HUGO Tor is not running."; exit 0 }
$processId = 0
if (-not [int]::TryParse((Get-Content -LiteralPath $pidFile -Raw).Trim(), [ref]$processId)) { throw "Invalid Tor PID file." }
$proc = Get-CimInstance Win32_Process -Filter "ProcessId = $processId" -ErrorAction SilentlyContinue
if ($proc -and [IO.Path]::GetFileName($proc.ExecutablePath) -ieq "tor.exe") {
 Stop-Process -Id $processId -Force
}
Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
Write-Output "Managed HUGO Tor process stopped."
