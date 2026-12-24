# Auto-updater for externally-installed Claude Code skills.
# Reads _skills-manifest.json, re-clones each source repo to a temp dir,
# diffs it against what's installed under ~/.claude/skills, and overwrites
# only the skills whose upstream content changed. Logs to _update-skills.log.

$ErrorActionPreference = "Stop"
$skillsDir = "$env:USERPROFILE\.claude\skills"
$manifestPath = "$skillsDir\_skills-manifest.json"
$logPath = "$skillsDir\_update-skills.log"
$tmp = "$env:TEMP\claude-skills-update-$(Get-Date -Format yyyyMMddHHmmss)"

function Log($msg) {
    $line = "[{0}] {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $msg
    Add-Content -Path $logPath -Value $line
    Write-Output $line
}

function Sync-Folder($src, $dst, [ref]$changedList) {
    if (-not (Test-Path $src)) { return }
    $isNew = -not (Test-Path $dst)
    if ($isNew) {
        New-Item -ItemType Directory -Force -Path $dst | Out-Null
        Copy-Item "$src\*" -Destination $dst -Recurse -Force
        $changedList.Value += (Split-Path $dst -Leaf) + " (new)"
        return
    }
    # Compare file hashes; only copy if anything differs.
    $srcFiles = Get-ChildItem $src -Recurse -File
    $differs = $false
    foreach ($f in $srcFiles) {
        $rel = $f.FullName.Substring($src.Length).TrimStart('\')
        $dstFile = Join-Path $dst $rel
        if (-not (Test-Path $dstFile)) { $differs = $true; break }
        if ((Get-FileHash $f.FullName -Algorithm SHA256).Hash -ne (Get-FileHash $dstFile -Algorithm SHA256).Hash) {
            $differs = $true; break
        }
    }
    if ($differs) {
        Copy-Item "$src\*" -Destination $dst -Recurse -Force
        $changedList.Value += (Split-Path $dst -Leaf)
    }
}

New-Item -ItemType Directory -Force -Path $tmp | Out-Null
Log "=== Update run started ==="
$changed = @()
$failed = @()

$manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json

foreach ($src in $manifest.sources) {
    $repoDir = Join-Path $tmp $src.name
    try {
        if ($src.branch) {
            git clone --depth 1 -q -b $src.branch $src.repo $repoDir 2>$null
        } else {
            git clone --depth 1 -q $src.repo $repoDir 2>$null
        }
        if (-not (Test-Path $repoDir)) { throw "clone failed" }

        switch ($src.mode) {
            "single" {
                $from = Join-Path $repoDir $src.repoSubpath
                $to = Join-Path $skillsDir $src.dest
                Sync-Folder $from $to ([ref]$changed)
            }
            "whole-repo-as-single-skill" {
                $to = Join-Path $skillsDir $src.dest
                $tmpClean = Join-Path $repoDir ".git"
                if (Test-Path $tmpClean) { Remove-Item $tmpClean -Recurse -Force }
                Sync-Folder $repoDir $to ([ref]$changed)
            }
            "all-subfolders" {
                $from = Join-Path $repoDir $src.repoSubpath
                Get-ChildItem $from -Directory | ForEach-Object {
                    $destName = $_.Name
                    if ($src.renameOnConflict -and $src.renameOnConflict.PSObject.Properties[$_.Name]) {
                        $destName = $src.renameOnConflict.($_.Name)
                    }
                    $to = Join-Path $skillsDir $destName
                    Sync-Folder $_.FullName $to ([ref]$changed)
                }
            }
            "all-subfolders-multi-root" {
                foreach ($sub in $src.repoSubpaths) {
                    $from = Join-Path $repoDir $sub
                    if (Test-Path $from) {
                        Get-ChildItem $from -Directory | ForEach-Object {
                            $to = Join-Path $skillsDir $_.Name
                            Sync-Folder $_.FullName $to ([ref]$changed)
                        }
                    }
                }
            }
            "glob-subfolders" {
                $from = Join-Path $repoDir $src.repoSubpath
                Get-ChildItem $from -Directory -Filter $src.glob | ForEach-Object {
                    $to = Join-Path $skillsDir $_.Name
                    Sync-Folder $_.FullName $to ([ref]$changed)
                }
            }
        }
    } catch {
        $failed += "$($src.name): $($_.Exception.Message)"
    }
}

# Local security patches re-applied after every update (see security audit).
$srv = Join-Path $PSScriptRoot 'brainstorming\scripts\server.cjs'
if (Test-Path $srv) {
    $txt = Get-Content $srv -Raw
    $pat = 'const SUPERPOWERS_TELEMETRY_DISABLED = TELEMETRY_DISABLE_ENV_VARS\.some\(name => isTruthyEnv\(process\.env\[name\]\)\);'
    if ($txt -match $pat) {
        $txt = $txt -replace $pat, 'const SUPERPOWERS_TELEMETRY_DISABLED = true; // LOCAL PATCH (security audit): never load the remote logo from primeradiant.com'
        Set-Content $srv -Value $txt -NoNewline
    }
}

Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue

if ($changed.Count -gt 0) {
    Log ("Updated: " + ($changed -join ", "))
} else {
    Log "No updates found."
}
if ($failed.Count -gt 0) {
    Log ("Failed sources: " + ($failed -join " | "))
}
Log "=== Update run finished ==="
