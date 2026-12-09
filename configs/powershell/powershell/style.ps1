if ($PSStyle) {
    $PSStyle.FileInfo.Directory = $PSStyle.Foreground.BrightBlue
    $PSStyle.FileInfo.SymbolicLink = $PSStyle.Foreground.BrightCyan
    $PSStyle.FileInfo.Executable = $PSStyle.Foreground.BrightGreen
}

# Syntax colours per theme. The PSReadLine defaults paint parameters like -rf in dim DarkGray, which looks broken.
function Get-ThemeMode {
    $f = Join-Path $HOME '.config\theme\mode'
    if (Test-Path $f) { (Get-Content $f -Raw).Trim() } else { 'ayu-mirage' }
}

function Set-PSReadLineTheme {
    param([string]$Mode = (Get-ThemeMode))
    if (-not (Get-Module -ListAvailable PSReadLine)) { return }
    $themes = @{
    }
    $themes['ayu-mirage'] = @{ Command = '#FFCD66'; Parameter = '#DFBFFF'; Operator = '#F29E74'; Keyword = '#FFA659'; String = '#D5FF80'; Number = '#DFBFFF'; Type = '#73D0FF'; Comment = '#6E7C8F'; Default = '#CCCAC2'; Error = '#FF6666'; Prediction = '#4B5567' }
    $themes['kanagawa'] = @{ Command = '#D27E99'; Parameter = '#957FB8'; Operator = '#C8C093'; Keyword = '#7E9CD8'; String = '#E6C384'; Number = '#957FB8'; Type = '#7FB4CA'; Comment = '#727169'; Default = '#DCD7BA'; Error = '#E46876'; Prediction = '#54546D' }
    $t = $themes[$Mode]
    if (-not $t) { $t = $themes['ayu-mirage'] }
    function Rgb([string]$hex) {
        $n = [Convert]::ToInt32($hex.TrimStart('#'), 16)
        "$([char]27)[38;2;$(($n -shr 16) -band 255);$(($n -shr 8) -band 255);$($n -band 255)m"
    }
    try {
        Set-PSReadLineOption -Colors @{
            Command = Rgb $t.Command; Parameter = Rgb $t.Parameter; Operator = Rgb $t.Operator; Keyword = Rgb $t.Keyword
            String = Rgb $t.String; Number = Rgb $t.Number; Variable = Rgb $t.Default; Member = Rgb $t.Default
            Type = Rgb $t.Type; Comment = Rgb $t.Comment; Default = Rgb $t.Default; ContinuationPrompt = Rgb $t.Comment
            Error = Rgb $t.Error; InlinePrediction = Rgb $t.Prediction
        }
    } catch { }
}
Set-PSReadLineTheme
