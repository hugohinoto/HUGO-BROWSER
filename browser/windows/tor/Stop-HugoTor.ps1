[CmdletBinding()]
param([string]$StateRoot=(Join-Path $env:LOCALAPPDATA "HUGO-BROWSER\Tor"))
$ErrorActionPreference="Stop"
Set-StrictMode -Version Latest
$pidFile=Join-Path $StateRoot "tor.pid"
if(-not(Test-Path -LiteralPath $pidFile)){Write-Output "HUGO Tor is not running.";exit 0}
$state=Get-Content -LiteralPath $pidFile -Raw|ConvertFrom-Json
$processId=[int]$state.ProcessId
$expectedPath=[string]$state.ExecutablePath
if([string]::IsNullOrWhiteSpace($expectedPath)-or-not(Test-Path -LiteralPath $expectedPath -PathType Leaf)){throw "Tor PID record is incomplete; refusing to terminate an unknown process."}
$proc=Get-CimInstance Win32_Process -Filter "ProcessId = $processId" -ErrorAction SilentlyContinue
if($proc){
 $actualPath=[string]$proc.ExecutablePath
 if(-not [string]::Equals($actualPath,$expectedPath,[StringComparison]::OrdinalIgnoreCase)){throw "PID $processId no longer belongs to the Tor executable started by this session; refusing to terminate it."}
 Stop-Process -Id $processId -Force
}
Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
Write-Output "Managed HUGO Tor process stopped."
