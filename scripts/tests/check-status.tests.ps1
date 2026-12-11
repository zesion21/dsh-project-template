# Run with pwsh or Windows PowerShell. Fixtures use a disposable Git repository.
$ErrorActionPreference = 'Stop'
$tempDirectory = (Get-Item -LiteralPath ([IO.Path]::GetTempPath())).FullName
$testRepo = Join-Path $tempDirectory ("dsh-status-测试 " + [guid]::NewGuid())
$scriptUnderTest = Join-Path $testRepo 'scripts/check-status.ps1'
$sourceScript = Join-Path (Split-Path -Parent $PSScriptRoot) 'check-status.ps1'
$snapshotFile = Join-Path $testRepo 'docs/PROJECT_STATUS.md'
$mainLog = Join-Path $testRepo 'docs/logs/PROJECT_STATUS_LOG.md'
$annualLog = Join-Path $testRepo 'docs/logs/PROJECT_STATUS_LOG-2026.md'
$logHeader = @(
    '# 项目状态明细日志', '', '## 变更记录', '',
    '| 日期 | 变更人 | 变更内容 | 涉及文件/模块 | 版本 |',
    '| ---- | ------ | -------- | ------------- | ---- |'
) -join [char]10
$oldRow = '| 2026-12-01 | 测试 | 基线 | README.md | v1 |'
$newRow = '| 2026-12-02 | 测试 | 新条目 \| 校验转义 | README.md | v1 |'

function Write-Fixture([string]$Path, [string[]]$Lines) {
    [IO.File]::WriteAllLines($Path, $Lines, [Text.UTF8Encoding]::new($false))
}

function Invoke-TestGit {
    & git -C $testRepo -c core.hooksPath=.git/no-hooks -c core.autocrlf=false -c commit.gpgsign=false @args
    if ($LASTEXITCODE -ne 0) { throw "Fixture Git command failed ($($args -join ' '))" }
}

function Assert-StatusExit([string]$Case, [int]$Expected, [string]$BaseRef) {
    $options = @{}
    if ($BaseRef) { $options.BaseRef = $BaseRef }
    $output = @(& $scriptUnderTest @options 2>&1)
    if ($LASTEXITCODE -ne $Expected) {
        throw "$Case wanted exit $Expected, got $LASTEXITCODE. $output"
    }
    Write-Output "PASS $Case"
}

New-Item -ItemType Directory -Path $testRepo -ErrorAction Stop | Out-Null
try {
    New-Item -ItemType Directory -Path (Join-Path $testRepo 'scripts'), (Join-Path $testRepo 'docs/logs') |
        Out-Null
    Copy-Item -LiteralPath $sourceScript -Destination $scriptUnderTest
    Assert-StatusExit 'missing Git repository' 2

    Invoke-TestGit init --quiet
    Invoke-TestGit config user.name 'Status Tests'
    Invoke-TestGit config user.email 'status-tests@example.invalid'
    Write-Fixture $snapshotFile '> - 最后更新：2026-12-01'
    Write-Fixture $mainLog @($logHeader, $oldRow)
    $fixtureReadme = Join-Path $testRepo 'README.md'
    Write-Fixture $fixtureReadme '# Fixture'
    Assert-StatusExit 'unborn HEAD with initial status' 0
    Invoke-TestGit add --all
    Invoke-TestGit commit --quiet -m 'Initial fixtures'
    Invoke-TestGit branch status-base
    Assert-StatusExit 'clean working tree' 0

    $untrackedFile = Join-Path $testRepo 'docs/未跟踪 说明.md'
    Write-Fixture $untrackedFile 'New content'
    Assert-StatusExit 'untracked file without status update' 1
    Remove-Item -LiteralPath $untrackedFile

    Write-Fixture $fixtureReadme '# Changed fixture'
    Assert-StatusExit 'unstaged change without status update' 1
    Write-Fixture $snapshotFile '> - 最后更新：2026-12-02'
    Assert-StatusExit 'snapshot alone' 1

    Write-Fixture $mainLog @($logHeader, $oldRow, $newRow)
    Assert-StatusExit 'appended at bottom' 1
    Write-Fixture $mainLog @($logHeader, $newRow)
    Assert-StatusExit 'old first row replaced' 1

    Write-Fixture $mainLog @($logHeader, $newRow, $oldRow)
    Write-Fixture $snapshotFile '> - 最后更新：2026-12-01'
    Assert-StatusExit 'snapshot date does not match new row' 1
    Write-Fixture $snapshotFile '> - 最后更新：2026-12-02'
    Assert-StatusExit 'inserted top row in main log' 0

    Invoke-TestGit restore --source=HEAD --worktree -- docs
    Invoke-TestGit add -- README.md
    Assert-StatusExit 'staged change without status update' 1
    Invoke-TestGit commit --quiet -m 'Change with no status entry'
    Assert-StatusExit 'CI sees committed change in clean tree' 1 'status-base'

    Write-Fixture $snapshotFile '> - 最后更新：2026-12-02'
    Write-Fixture $annualLog @($logHeader, '| 2025-12-02 | 测试 | 年份不匹配 | README.md | v1 |')
    Write-Fixture $fixtureReadme '# Changed again'
    Assert-StatusExit 'annual filename requires matching year' 1
    Write-Fixture $annualLog @($logHeader, $newRow)
    Assert-StatusExit 'untracked annual log inserted' 0

    Invoke-TestGit add --all
    Invoke-TestGit commit --quiet -m 'Add annual status entry'
    Write-Fixture $snapshotFile '> - 最后更新：2026-12-01'
    Assert-StatusExit 'CI uses committed annual log and snapshot' 0 'status-base'
    Assert-StatusExit 'invalid CI base' 2 'missing-status-base'
} finally {
    $resolvedTestRepo = (Get-Item -LiteralPath $testRepo).FullName
    if ($resolvedTestRepo -eq $testRepo -and (Split-Path -Parent $resolvedTestRepo) -eq $tempDirectory) {
        Remove-Item -LiteralPath $resolvedTestRepo -Recurse -Force
    }
}
