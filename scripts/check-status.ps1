# Check the working tree by default, or the committed PR diff with -BaseRef.
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$BaseRef
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$snapshotPath = 'docs/PROJECT_STATUS.md'
$logPathPattern = '^docs/logs/PROJECT_STATUS_LOG(?:-\d{4})?\.md$'

function Invoke-ProjectGit {
    $output = & git --no-optional-locks -C $projectRoot @args
    if ($LASTEXITCODE -ne 0) {
        throw "Git 命令失败（$($args -join ' ')，退出码 $LASTEXITCODE）。"
    }
    $output
}

function ConvertFrom-GitPaths([string[]]$OutputLines) {
    ($OutputLines -join [char]10) -split [char]0 | Where-Object { $_ }
}

function Get-ChangedPaths([string]$Baseline) {
    if ($BaseRef) {
        ConvertFrom-GitPaths (Invoke-ProjectGit diff --name-only --no-renames -z $Baseline HEAD --)
        return
    }
    if ($Baseline) {
        ConvertFrom-GitPaths (Invoke-ProjectGit diff --name-only --no-renames -z $Baseline --)
        ConvertFrom-GitPaths (Invoke-ProjectGit diff --cached --name-only --no-renames -z $Baseline --)
    } else {
        ConvertFrom-GitPaths (Invoke-ProjectGit ls-files --cached -z)
    }
    ConvertFrom-GitPaths (Invoke-ProjectGit ls-files --others --exclude-standard -z)
}

function Get-StateText([string]$RelativePath, [string]$Revision) {
    if ($Revision) {
        if (Invoke-ProjectGit ls-tree --name-only $Revision -- $RelativePath) {
            $objectName = '{0}:{1}' -f $Revision, $RelativePath
            (Invoke-ProjectGit show $objectName) -join [char]10
        }
        return
    }
    $path = Join-Path $projectRoot $RelativePath
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        Get-Content -LiteralPath $path -Encoding UTF8 -Raw
    }
}

function Get-LogRows([string]$Content) {
    $pattern = '(?m)^##[ \t]+变更记录[^\r\n]*\r?\n(?:[ \t]*\r?\n)*[ \t]*\|[ \t]*日期[ \t]*\|[^\r\n]*\r?\n[ \t]*\|[ \t]*:?-{3,}[^\r\n]*\r?\n((?:[ \t]*\|[^\r\n]*(?:\r?\n|$))+)'
    $table = [regex]::Match($Content, $pattern)
    foreach ($row in ($table.Groups[1].Value -split '\r?\n')) {
        if ($row.Trim()) { $row.Trim() }
    }
}

function Get-LogRowDate([string]$Row) {
    $fields = $Row.Trim().Trim('|') -split '(?<!\\)\|'
    if ($fields.Count -ne 5) { return }
    foreach ($field in $fields) {
        if (-not $field.Trim() -or $field -match '\{\{') { return }
    }
    $dateText = $fields[0].Trim()
    $parsedDate = [datetime]::MinValue
    if ([datetime]::TryParseExact($dateText, 'yyyy-MM-dd', [cultureinfo]::InvariantCulture,
        [Globalization.DateTimeStyles]::None, [ref]$parsedDate)) {
        $dateText
    }
}

function Get-InsertedLogDate([string[]]$LogPaths, [string]$Baseline, [string]$Revision) {
    $logs = foreach ($path in $LogPaths) {
        $previous = @()
        if ($Baseline) {
            $previous = @(Get-LogRows (Get-StateText $path $Baseline))
        }
        [pscustomobject]@{
            Path = $path
            Previous = $previous
            Current = @(Get-LogRows (Get-StateText $path $Revision))
        }
    }

    $previousRows = @($logs | ForEach-Object { $_.Previous })
    $currentRows = @($logs | ForEach-Object { $_.Current })
    foreach ($log in $logs) {
        if ($log.Current.Count -eq 0 -or $log.Current[0] -in $previousRows) { continue }
        $newDate = Get-LogRowDate $log.Current[0]
        if (-not $newDate) { continue }
        if ($log.Path -match '-(\d{4})\.md$' -and $newDate.Substring(0, 4) -ne $Matches[1]) { continue }

        # The previous top entry must survive, either below the new row or in an archive.
        $previousTop = $log.Previous | Where-Object { Get-LogRowDate $_ } | Select-Object -First 1
        if (-not $previousTop -or $previousTop -in $currentRows) {
            $newDate
        }
    }
}

$gitOutputEncoding = [Console]::OutputEncoding
try {
    [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
    if (-not (Get-Command git -ErrorAction SilentlyContinue) -or -not (Test-Path -LiteralPath (Join-Path $projectRoot '.git'))) {
        throw '状态检查需要 Git 和已初始化的项目仓库。'
    }

    $baseline = $null
    $revision = $null
    if ($BaseRef) {
        $baseCommit = Invoke-ProjectGit rev-parse --verify --end-of-options "$BaseRef^{commit}"
        $baseline = Invoke-ProjectGit merge-base $baseCommit HEAD
        $revision = 'HEAD'
    } else {
        $baseline = & git --no-optional-locks -C $projectRoot rev-parse --verify --quiet HEAD
        if ($LASTEXITCODE -notin @(0, 1)) { throw '无法读取 Git HEAD。' }
    }

    $changedPaths = @(Get-ChangedPaths $baseline | Sort-Object -Unique)
    $otherPaths = @($changedPaths | Where-Object { $_ -ne $snapshotPath -and $_ -notmatch $logPathPattern })
    if ($otherPaths.Count -eq 0) { exit 0 }

    $logPaths = @($changedPaths | Where-Object { $_ -match $logPathPattern })
    $logDates = @(Get-InsertedLogDate $logPaths $baseline $revision)
    if ($logDates.Count -eq 0) {
        Write-Output '请在明细日志或当年卷的「变更记录」表顶部插入一条新记录，保留原有历史。'
        exit 1
    }

    $snapshot = Get-StateText $snapshotPath $revision
    $snapshotDate = [regex]::Match([string]$snapshot, '(?m)^[ \t]*>[ \t]*-[ \t]*最后更新[：:][ \t]*(\d{4}-\d{2}-\d{2})[ \t]*\r?$').Groups[1].Value
    if ($snapshotDate -notin $logDates) {
        Write-Output '请将 docs/PROJECT_STATUS.md 的「最后更新」日期同步为新日志条目的日期。'
        exit 1
    }
    exit 0
} catch {
    Write-Output $_.Exception.Message
    exit 2
} finally {
    [Console]::OutputEncoding = $gitOutputEncoding
}
