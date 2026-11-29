# Check or deliberately update the vendored Matt Pocock skills.
# Default mode is read-only. Pass -Apply to replace the imported snapshots.
param(
    [string]$Ref = 'main',
    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$skillsRoot = Join-Path $repoRoot 'skills'
$sourceFile = Join-Path $repoRoot 'mattpocock-skills-source.json'
$tempRoot = Join-Path ([IO.Path]::GetTempPath()) ("mattpocock-skills-" + [guid]::NewGuid())
$productivity = @('grilling', 'handoff', 'teach', 'to-questionnaire', 'wait-what', 'writing-for-agents')

function Sync-SnapshotSkill {
    param([string]$Source, [string]$Name)
    if ($Name -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') { throw "Unsafe skill name: $Name" }
    $rootPath = [IO.Path]::GetFullPath($skillsRoot).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
    $target = [IO.Path]::GetFullPath((Join-Path $skillsRoot $Name))
    if (-not $target.StartsWith($rootPath, [StringComparison]::OrdinalIgnoreCase)) { throw "Target escapes skills root: $target" }
    $staging = Join-Path $skillsRoot (".mattpocock-$Name-" + [guid]::NewGuid())
    Copy-Item -LiteralPath $Source -Destination $staging -Recurse
    try {
        if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
        Move-Item -LiteralPath $staging -Destination $target
    }
    finally {
        if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
    }
}

try {
    git init --quiet $tempRoot
    git -C $tempRoot remote add origin https://github.com/mattpocock/skills.git
    git -C $tempRoot fetch --quiet --depth 1 origin $Ref
    if ($LASTEXITCODE -ne 0) { throw "git fetch failed for ref '$Ref'" }
    git -C $tempRoot checkout --quiet --detach FETCH_HEAD
    if ($LASTEXITCODE -ne 0) { throw "git checkout failed for ref '$Ref'" }
    $commit = (git -C $tempRoot rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Could not resolve the upstream commit.' }

    $current = Get-Content -Raw -LiteralPath $sourceFile | ConvertFrom-Json
    Write-Host "installed $($current.commit)"
    Write-Host "upstream  $commit"

    if (-not $Apply) {
        if ($current.commit -eq $commit) { Write-Host 'up to date' } else { Write-Host 'update available; review upstream, then rerun with -Apply' }
        return
    }

    foreach ($skill in Get-ChildItem -LiteralPath (Join-Path $tempRoot 'skills/engineering') -Directory) {
        Sync-SnapshotSkill -Source $skill.FullName -Name $skill.Name
    }
    foreach ($name in $productivity) {
        $source = Join-Path $tempRoot "skills/productivity/$name"
        Sync-SnapshotSkill -Source $source -Name $name
    }
    # Claude accepts these frontmatter keys; Codex keeps the same policy in agents/openai.yaml.
    $importedNames = @((Get-ChildItem -LiteralPath (Join-Path $tempRoot 'skills/engineering') -Directory).Name) + $productivity
    foreach ($name in $importedNames) {
        $skillFile = Join-Path $skillsRoot "$name/SKILL.md"
        $text = [IO.File]::ReadAllText($skillFile)
        $text = [regex]::Replace($text, '(?m)^(disable-model-invocation|argument-hint):.*\r?\n', '')
        [IO.File]::WriteAllText($skillFile, $text, [Text.UTF8Encoding]::new($false))
        $openaiFile = Join-Path $skillsRoot "$name/agents/openai.yaml"
        if (Test-Path -LiteralPath $openaiFile) {
            $openai = [IO.File]::ReadAllText($openaiFile)
            $openai = [regex]::Replace($openai, '(?m)^policy:\r?\n  allow_implicit_invocation: false\r?\n?', '')
            [IO.File]::WriteAllText($openaiFile, $openai, [Text.UTF8Encoding]::new($false))
        }
    }
    Copy-Item -LiteralPath (Join-Path $tempRoot 'LICENSE') -Destination (Join-Path $repoRoot 'LICENSE-mattpocock-skills.txt') -Force
    $current.commit = $commit
    $current | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $sourceFile -Encoding utf8
    Write-Host 'snapshot updated; inspect the diff and run link-skills.ps1'
}
finally {
    if (Test-Path -LiteralPath $tempRoot) { Remove-Item -LiteralPath $tempRoot -Recurse -Force }
}
