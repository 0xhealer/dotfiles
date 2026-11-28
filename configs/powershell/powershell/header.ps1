# Session banner in the session banner layout (Windows): ─ <icon> <OS> · <build> · <shell> ─
# Uses the 16 ANSI colours, so it follows the active active theme palette.
if ($Host.Name -eq 'ConsoleHost' -and -not $env:_DOTS_HEADER_SHOWN -and -not [Console]::IsOutputRedirected) {
    $env:_DOTS_HEADER_SHOWN = '1'
    # Registry read instead of Get-CimInstance (CIM costs ~300 ms at every shell start)
    try {
        $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
        $name = $cv.ProductName -replace '^Microsoft\s+', ''
        $build = '10.0.' + $cv.CurrentBuildNumber
        if ([int]$cv.CurrentBuildNumber -ge 22000) { $name = $name -replace 'Windows 10', 'Windows 11' }   # ProductName still says 10 on Windows 11
    } catch { $name = 'Windows'; $build = [Environment]::OSVersion.Version.ToString() }
    $e = [char]27
    $icon = [char]0xf17a   # nf-fa-windows
    $shellName = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh' } else { 'powershell' }
    Write-Host ("  $e[90m─ $e[95m$icon $e[1;37m$name$e[0m $e[90m·$e[0m $e[36m$build$e[0m $e[90m·$e[0m $e[33mexplorer$e[0m $e[90m·$e[0m $e[35m$shellName$e[0m $e[90m─$e[0m`n")
}
