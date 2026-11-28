# Port of bash/functions/utils.bash

# Run `<tool> init powershell` once and dot-source the cached result afterwards. Spawning starship/zoxide on every
# shell start was most of the "Loading personal and system profiles took NNNms" warning. The cache refreshes when
# the executable is newer than it.
function Import-CachedInit {
    param([Parameter(Mandatory)][string]$Tool, [Parameter(Mandatory)][string[]]$InitArgs)
    $cmd = Get-Command $Tool -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $cmd) { return }
    $dir = Join-Path $HOME '.cache\pwsh-init'
    $file = Join-Path $dir ("$Tool.ps1")
    $stale = -not (Test-Path $file) -or ((Get-Item $file).LastWriteTime -lt (Get-Item $cmd.Source).LastWriteTime)
    if ($stale) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        (& $cmd.Source @InitArgs) | Out-String | Set-Content -Path $file -Encoding utf8
    }
    . $file
}

function mkcd {
    param([Parameter(Mandatory)][string]$Path)
    New-Item -ItemType Directory -Force -Path $Path | Out-Null
    Set-Location $Path
}

function extract {
    param([Parameter(Mandatory)][string]$Path)

    if (-not (Test-Path $Path -PathType Leaf)) {
        Write-Host "'$Path' is not a valid file"
        return
    }

    # tar (bsdtar) ships natively on Windows 10 1803+ and handles most of
    # these directly, same as the bash version relying on GNU tar's
    # auto-detection. Expand-Archive covers .zip since tar's zip support
    # is inconsistent across bsdtar builds.
    switch -Regex ($Path) {
        '\.zip$'                    { Expand-Archive -Path $Path -DestinationPath . }
        '\.(tar\.gz|tgz)$'          { tar xzf $Path }
        '\.(tar\.bz2|tbz2)$'        { tar xjf $Path }
        '\.tar\.xz$'                { tar xJf $Path }
        '\.tar\.zst$'               { tar --zstd -xf $Path }
        '\.tar$'                    { tar xf $Path }
        '\.7z$'                     { 7z x $Path }
        '\.gz$'                     { tar xzf $Path }
        default                     { Write-Host "'$Path' cannot be extracted" }
    }
}

function hgrep {
    param([string]$Pattern)
    Get-History | Where-Object { $_.CommandLine -match $Pattern }
}

function dirsize {
    param([string]$Path = ".")
    $bytes = (Get-ChildItem $Path -Recurse -Force -ErrorAction SilentlyContinue |
        Measure-Object -Property Length -Sum).Sum
    "{0:N2} MB" -f ($bytes / 1MB)
}

function path {
    # Windows PATH is semicolon-delimited, not colon-delimited like Unix -
    # this is the one line in the whole port where the separator itself
    # had to change, not just the cmdlet.
    $env:PATH -split ';' | ForEach-Object -Begin { $i = 1 } -Process { "$i`t$_"; $i++ }
}

function backup {
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path $Path -PathType Leaf)) {
        Write-Host "File not found: $Path"
        return
    }
    $dest = "$Path.backup.$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    Copy-Item -Path $Path -Destination $dest
    Write-Host "Backup created: $dest"
}
