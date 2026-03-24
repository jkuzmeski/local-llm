[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$vllmWrapperPath = Join-Path $scriptDir "vllm.ps1"
$opencodeWrapperPath = Join-Path $scriptDir "opencode-local.ps1"
$profilePath = $PROFILE.CurrentUserCurrentHost
$profileDir = Split-Path -Parent $profilePath

if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
}

if (-not (Test-Path $profilePath)) {
    New-Item -ItemType File -Path $profilePath -Force | Out-Null
}

$startMarker = "# >>> local-llm-agent-lab commands >>>"
$endMarker = "# <<< local-llm-agent-lab commands <<<"

$profileContent = Get-Content -Path $profilePath -Raw

$escapedStart = [regex]::Escape($startMarker)
$escapedEnd = [regex]::Escape($endMarker)
$profileContent = [regex]::Replace(
    $profileContent,
    "(?s)$escapedStart.*?$escapedEnd`r?`n?",
    ""
).TrimEnd()

$block = @"
$startMarker
function global:vllm {
    & '$vllmWrapperPath' @args
}
function global:opencode-local {
    & '$opencodeWrapperPath' @args
}
$endMarker
"@

if ($profileContent) {
    $profileContent += "`r`n`r`n$block`r`n"
} else {
    $profileContent = "$block`r`n"
}

Set-Content -Path $profilePath -Value $profileContent

Write-Host "Installed vllm and opencode-local functions into $profilePath" -ForegroundColor Green
Write-Host "Open a new PowerShell window, or run: . `"$profilePath`"" -ForegroundColor Yellow
Write-Host "Then you can start the local model with: vllm" -ForegroundColor Yellow
Write-Host "And launch OpenCode in WSL with: opencode-local" -ForegroundColor Yellow
