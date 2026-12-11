param([switch]$Once)

$ErrorActionPreference = 'Stop'
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'never'

Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
$expectedRemote = 'https://github.com/chiqileike13/codex-Amazon.git'
$remote = git remote get-url --push origin
if ($LASTEXITCODE -ne 0 -or $remote -cne $expectedRemote) {
    throw 'The origin push URL does not match the Amazon repository.'
}

$pendingPush = $true
do {
    $branch = git branch --show-current
    if ($LASTEXITCODE -ne 0 -or $branch -cne 'main') {
        Write-Host 'Amazon sync waits for the main branch.'
    } else {
        git add --all
        if ($LASTEXITCODE -eq 0) {
            git diff --cached --quiet
            if ($LASTEXITCODE -eq 1) {
                git commit -m ('Sync Amazon files - ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
                if ($LASTEXITCODE -eq 0) {
                    $pendingPush = $true
                }
            }
            if ($pendingPush) {
                git push --set-upstream origin main:main
                if ($LASTEXITCODE -eq 0) {
                    $pendingPush = $false
                    Write-Host 'Amazon synced to GitHub.'
                } else {
                    Write-Host 'GitHub push failed. Check authentication or remote changes.'
                    if ($Once) { exit 1 }
                }
            }
        } elseif ($Once) {
            exit 1
        }
    }

    if (-not $Once) {
        if ($pendingPush) { Start-Sleep -Seconds 30 }
        else { Start-Sleep -Seconds 10 }
    }
} while (-not $Once)
