[CmdletBinding()]
param(
    [string]$RepoPath = "/mnt/d/local-llm-agent-lab",
    [string]$Distro = "",
    [string]$OpenCodePath = "/home/jkuzm/.opencode/bin/opencode"
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    throw "wsl.exe was not found. Install WSL first."
}

function Invoke-WslBash {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Command
    )

    $args = @()
    if ($Distro) {
        $args += @("-d", $Distro)
    }
    $args += @("bash", "-lc", $Command)

    & wsl.exe @args
    if ($LASTEXITCODE -ne 0) {
        throw "WSL command failed with exit code $LASTEXITCODE"
    }
}

Write-Host "Starting OpenCode through WSL..." -ForegroundColor Cyan
Write-Host "Repo: $RepoPath"
if ($Distro) {
    Write-Host "Distro: $Distro"
}
Write-Host ""

Invoke-WslBash "cd '$RepoPath' && '$OpenCodePath'"
