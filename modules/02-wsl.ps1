$ErrorActionPreference = 'Stop'
. (Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'helper') 'helper.ps1')

Write-Step 'WSL 2 (needed by Docker Desktop)'

if (Test-DryRun) {
    Write-Host '    [dry-run] enable Microsoft-Windows-Subsystem-Linux and VirtualMachinePlatform, wsl --update'
    return
}

# dism.exe directly, with a time limit. Get-WindowsOptionalFeature goes through PowerShell 7's Windows PowerShell
# compatibility session and can hang for minutes with no output (the installer sat here with nothing printed).
$restart = $false
foreach ($feature in 'Microsoft-Windows-Subsystem-Linux', 'VirtualMachinePlatform') {
    Write-Info "enabling $feature (dism, up to 10 minutes)"
    try {
        $dism = Join-Path $env:SystemRoot 'System32\dism.exe'
        $code = Start-TimedProcess -FilePath $dism -Arguments @('/online', '/enable-feature', "/featurename:$feature", '/all', '/norestart') -Minutes 10
        if ($null -eq $code) {
            Write-Warn "dism timed out for $feature"
        } elseif ($code -eq 3010) {
            $restart = $true
            Write-Ok "enabled $feature (restart needed)"
        } elseif ($code -eq 0) {
            Write-Ok "$feature enabled"
        } else {
            Write-Warn "dism failed for $feature (exit $code)"
        }
    } catch {
        Write-Warn "could not enable ${feature}: $($_.Exception.Message)"
    }
}

# Runs wsl.exe with a hard timeout. Output is not captured: wsl --update can wait on input or a stuck download
# forever, and captured output hid that (the whole installer froze here).
function Invoke-WslTimed {
    param([string]$WslArgs, [int]$Seconds = 180)
    $p = Start-Process -FilePath 'wsl.exe' -ArgumentList $WslArgs -NoNewWindow -PassThru
    $null = $p.Handle
    if (-not $p.WaitForExit($Seconds * 1000)) {
        try { Stop-Process -Id $p.Id -Force -ErrorAction Stop } catch { }
        Write-Warn "wsl $WslArgs did not finish in $Seconds s, skipped"
        return $null
    }
    return $p.ExitCode
}

# Docker Desktop will not start unless the WSL package itself is current
function Update-Wsl {
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { return $false }
    Write-Info 'updating WSL (up to 3 minutes per attempt)'
    $code = Invoke-WslTimed '--update --web-download'
    if ($code -ne 0) { $code = Invoke-WslTimed '--update' }
    $null = Invoke-WslTimed '--set-default-version 2' 60
    return ($code -eq 0)
}

if (Update-Wsl) {
    Write-Ok 'WSL 2 is up to date'
} elseif ($restart) {
    # features only become usable after a reboot: finish the update at next logon
    try {
        $cmd = '-NoProfile -WindowStyle Hidden -Command "wsl.exe --update --web-download; if ($LASTEXITCODE -ne 0) { wsl.exe --update }; wsl.exe --set-default-version 2; Unregister-ScheduledTask -TaskName DotsWslUpdate -Confirm:$false"'
        $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $cmd
        $trigger = New-ScheduledTaskTrigger -AtLogOn
        $princ = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -RunLevel Highest
        Register-ScheduledTask -TaskName 'DotsWslUpdate' -Action $action -Trigger $trigger -Principal $princ -Force | Out-Null
        Write-Warn 'reboot required, WSL will finish updating at next logon'
    } catch {
        Write-Warn "reboot, then run: wsl --update"
    }
} else {
    Write-Warn 'WSL update did not complete, run: wsl --update'
}
