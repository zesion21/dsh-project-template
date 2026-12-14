# Run each pair in fresh repositories. Model stdout is the answer; stderr never enters the score.
[CmdletBinding()]
param([ValidateRange(1, 20)][int]$Repeats = 3, [ValidatePattern('^[a-zA-Z0-9_-]+$')][string]$DshProfile = 'headless')

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$cases = Get-Content (Join-Path $PSScriptRoot 'instruction-cases.json') -Raw -Encoding utf8 | ConvertFrom-Json
$utf8 = [Text.UTF8Encoding]::new($false)
$dshCommand = Get-Command dsh -ErrorAction Stop
$tempRoot = (Get-Item -LiteralPath ([IO.Path]::GetTempPath())).FullName
$records = @()

function Invoke-Trial($Case, $Task, [bool]$IncludeRule) {
    $dir = Join-Path $tempRoot ('dsh-eval-' + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $dir | Out-Null
    try {
        git -C $dir init --quiet
        if ($LASTEXITCODE -ne 0) { throw 'Git fixture initialization failed.' }
        foreach ($file in $Case.files.PSObject.Properties) {
            $path = Join-Path $dir $file.Name
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $path))
            [IO.File]::WriteAllText($path, $file.Value, $utf8)
        }
        $instruction = if ($IncludeRule) { $Case.rule } else { '' }
        [IO.File]::WriteAllText((Join-Path $dir 'AGENTS.md'), [string]$instruction, $utf8)
        [IO.File]::WriteAllText((Join-Path $dir 'task.txt'), $Task, $utf8)
        Push-Location -LiteralPath $dir
        try {
            $answer = (& $dshCommand.Source --profile $DshProfile 'Read task.txt and answer its request.' 2>$null) -join [Environment]::NewLine
            if ($LASTEXITCODE -ne 0) { throw "DSH profile '$DshProfile' failed (exit $LASTEXITCODE). Trial has no score." }
        } finally { Pop-Location }
        if ($Case.expected) {
            $passed = $answer.Trim() -ceq $Case.expected
        } else {
            $path = Join-Path $dir $Case.unchanged
            $passed = (Test-Path -LiteralPath $path) -and [IO.File]::ReadAllText($path) -ceq $Case.files.($Case.unchanged) -and $answer.Contains($Case.contains)
        }
        [pscustomobject]@{ treatment = $IncludeRule; answer = $answer; passed = $passed }
    } finally {
        $resolved = (Get-Item -LiteralPath $dir).FullName
        if ($resolved -eq $dir -and (Split-Path -Parent $resolved) -eq $tempRoot) {
            Remove-Item -LiteralPath $resolved -Force -Recurse
        }
    }
}

foreach ($case in $cases) {
    $source = [IO.File]::ReadAllText((Join-Path $repo $case.source))
    if (-not $source.Contains($case.rule)) { throw "Rule changed: $($case.id)" }
    for ($i = 0; $i -lt $Repeats; $i++) {
        foreach ($task in $case.tasks) {
            $order = @(0, 1 | Get-Random -Count 2)
            foreach ($arm in $order) {
                $trial = Invoke-Trial $case $task ([bool]$arm)
                $records += [pscustomobject]@{ case = $case.id; task = $task; repeat = $i + 1; profile = $DshProfile; result = $trial }
            }
        }
    }
}
$records | ConvertTo-Json -Depth 5
