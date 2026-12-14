[CmdletBinding()]
param(
    [int]$SocksPort = 9150,
    [int]$ControlPort = 9151,
    [int]$RouteTimeoutSeconds = 240
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

if ($SocksPort -lt 1024 -or $ControlPort -lt 1024 -or $SocksPort -eq $ControlPort) {
    throw "Invalid Tor loopback port configuration."
}

Write-Host "Checking the local Tor SOCKS and control listeners..."
$socksReady = Test-NetConnection -ComputerName "127.0.0.1" -Port $SocksPort -InformationLevel Quiet
$controlReady = Test-NetConnection -ComputerName "127.0.0.1" -Port $ControlPort -InformationLevel Quiet

if (-not $socksReady) { throw "Tor SOCKS listener is not available on 127.0.0.1:$SocksPort." }
if (-not $controlReady) { throw "Tor control listener is not available on 127.0.0.1:$ControlPort." }
Write-Host "PASS: both Tor listeners are reachable on loopback."

$curlCommand = Get-Command "curl.exe" -ErrorAction Stop
$deadline = (Get-Date).AddSeconds($RouteTimeoutSeconds)
$verified = $false
$lastError = "No successful Tor route check has completed."

while ((Get-Date) -lt $deadline -and -not $verified) {
    Write-Host "Checking the HTTPS route through Tor..."
    $curlArguments = @(
        "--fail", "--silent", "--show-error", "--max-time", "45",
        "--socks5-hostname", "127.0.0.1:$SocksPort",
        "https://check.torproject.org/api/ip"
    )
    $response = & $curlCommand.Source @curlArguments 2>&1
    $curlExitCode = $LASTEXITCODE

    if ($curlExitCode -eq 0) {
        try {
            $checkResult = ($response -join [Environment]::NewLine) | ConvertFrom-Json
            if ($checkResult.IsTor -eq $true) {
                $verified = $true
                Write-Host "PASS: Tor Project reports IsTor=true."
            } else {
                $lastError = "The Tor check endpoint did not report IsTor=true."
            }
        } catch {
            $lastError = "The Tor check endpoint returned an unreadable response: $($_.Exception.Message)"
        }
    } else {
        $lastError = "curl.exe exited with code $curlExitCode. $($response -join \" \")"
    }

    if (-not $verified -and (Get-Date) -lt $deadline) {
        Write-Warning $lastError
        Start-Sleep -Seconds 5
    }
}

if (-not $verified) {
    throw "Tor route verification failed within $RouteTimeoutSeconds seconds. $lastError"
}
