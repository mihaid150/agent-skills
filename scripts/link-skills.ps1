# Leagă fiecare skill din repo în ~/.claude/skills și ~/.codex/skills prin junction-uri.
# Fără -Force: sare peste folderele reale existente. Cu -Force: le mută într-un backup.
param([switch]$Force)

$repoRoot = Split-Path $PSScriptRoot -Parent
$repoSkills = Join-Path $repoRoot 'skills'
$targets = @((Join-Path $HOME '.claude\skills'), (Join-Path $HOME '.codex\skills'))
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

foreach ($root in $targets) {
    New-Item -ItemType Directory -Force -Path $root | Out-Null
    foreach ($skill in Get-ChildItem $repoSkills -Directory) {
        $link = Join-Path $root $skill.Name
        $item = Get-Item $link -Force -ErrorAction SilentlyContinue

        if ($item -and $item.LinkType -eq 'Junction') {
            if ($item.Target -eq $skill.FullName) { Write-Host "ok      $link"; continue }
            $item.Delete()  # junction către alt loc: șterge doar legătura, nu conținutul
        }
        elseif ($item -and (Test-Path -LiteralPath (Join-Path $link '.agent-skills-copy'))) {
            $managedTarget = Get-Content -Raw -LiteralPath (Join-Path $link '.agent-skills-copy')
            if ($managedTarget.Trim() -ne $skill.FullName) {
                Write-Host "SKIP    $link (managed-copy marker mismatch)"
                continue
            }
            Remove-Item -LiteralPath $link -Recurse -Force
        }
        elseif ($item) {
            if (-not $Force) { Write-Host "SKIP    $link (folder real; rulează cu -Force)"; continue }
            $backup = "$root-backup-$stamp"
            New-Item -ItemType Directory -Force -Path $backup | Out-Null
            Move-Item $link (Join-Path $backup $skill.Name)
            Write-Host "backup  $link -> $backup"
        }

        try {
            New-Item -ItemType Junction -Path $link -Target $skill.FullName -ErrorAction Stop | Out-Null
            Write-Host "linked  $link"
        }
        catch {
            # Restricted sandboxes may deny reparse points even when ordinary writes are allowed.
            Copy-Item -LiteralPath $skill.FullName -Destination $link -Recurse -ErrorAction Stop
            Set-Content -LiteralPath (Join-Path $link '.agent-skills-copy') -Value $skill.FullName -Encoding utf8
            Write-Host "copied  $link (junction denied; rerun outside the sandbox to relink)"
        }
    }
}

# Keep one concise, version-controlled engineering gateway in both global steering files.
$steering = Get-Content -Raw -LiteralPath (Join-Path $repoRoot 'steering\engineering-flow.md')
$startMarker = '<!-- agent-skills:engineering-flow:start -->'
$endMarker = '<!-- agent-skills:engineering-flow:end -->'
$managedBlock = "$startMarker`r`n$($steering.Trim())`r`n$endMarker"

foreach ($file in @((Join-Path $HOME '.codex\AGENTS.md'), (Join-Path $HOME '.claude\CLAUDE.md'))) {
    $parent = Split-Path $file -Parent
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    $content = if (Test-Path -LiteralPath $file) { Get-Content -Raw -LiteralPath $file } else { '' }
    $pattern = '(?s)' + [regex]::Escape($startMarker) + '.*?' + [regex]::Escape($endMarker)
    if ($content -match $pattern) {
        $updated = [regex]::Replace($content, $pattern, $managedBlock)
    }
    else {
        $updated = $content.TrimEnd() + "`r`n`r`n" + $managedBlock + "`r`n"
    }
    Set-Content -LiteralPath $file -Value $updated -Encoding utf8
    Write-Host "steered $file"
}
