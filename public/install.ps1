# cad-to-bom's installer for Windows (Windows PowerShell 5.1 and PowerShell 7):
#
#   irm https://cadtobom.dev/install.ps1 | iex
#
# It makes sure uv is here (installing it with uv's own installer when it is not), installs or upgrades the
# cad-to-bom command as a uv tool, and puts the cad-to-bom skill into each agent app it finds on this computer.
# Run it again to update both. Everything happens inside Install-CadToBom, so a download cut short runs nothing.

function Install-CadToBom {
    $ErrorActionPreference = 'Continue'
    $SkillUrl = if ($env:CAD_TO_BOM_SKILL_URL) { $env:CAD_TO_BOM_SKILL_URL } else { 'https://cadtobom.dev/skill/SKILL.md' }  # the override is for tests

    function Find-Uv {
        $cmd = Get-Command uv -ErrorAction SilentlyContinue
        if ($cmd) { return $cmd.Source }
        foreach ($dir in @($env:UV_INSTALL_DIR, $env:XDG_BIN_HOME, "$HOME\.local\bin", "$HOME\.cargo\bin")) {
            if ($dir -and (Test-Path "$dir\uv.exe")) { return "$dir\uv.exe" }
        }
        return $null
    }

    $uv = Find-Uv
    if (-not $uv) {
        Write-Host 'Installing uv (https://docs.astral.sh/uv/)...'
        powershell -ExecutionPolicy ByPass -NoProfile -Command 'irm https://astral.sh/uv/install.ps1 | iex'
        $uv = Find-Uv
        if (-not $uv) { throw 'uv was installed but could not be found; open a new terminal and run this again' }
    }

    Write-Host 'Installing cad-to-bom...'
    & $uv tool install --upgrade --python '>=3.11' cad-to-bom
    if ($LASTEXITCODE -ne 0) { throw 'uv could not install cad-to-bom' }

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("cad-to-bom-" + [Guid]::NewGuid())
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $SkillUrl -OutFile "$tmp\SKILL.md" -ErrorAction Stop
        $claude = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { "$HOME\.claude" }
        $codex = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { "$HOME\.codex" }
        $put = @()
        foreach ($base in @($claude, $codex, "$HOME\.agents")) {
            if (Test-Path $base) {
                $dest = Join-Path $base 'skills\cad-to-bom'
                New-Item -ItemType Directory -Force -Path $dest | Out-Null
                Copy-Item "$tmp\SKILL.md" (Join-Path $dest 'SKILL.md') -Force
                $put += $dest
            }
        }
        if ($put.Count -eq 0) {
            $dest = "$HOME\.agents\skills\cad-to-bom"
            New-Item -ItemType Directory -Force -Path $dest | Out-Null
            Copy-Item "$tmp\SKILL.md" (Join-Path $dest 'SKILL.md') -Force
            Write-Host "No agent app found; skill saved to $dest. Copy it into your agent's skills folder."
        } else {
            $put | ForEach-Object { Write-Host "Skill installed: $_" }
        }
    } catch {
        Write-Host 'warning: the agent skill could not be downloaded; cad-to-bom itself is installed'
    } finally {
        Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    }

    if (-not (Get-Command cad-to-bom -ErrorAction SilentlyContinue)) {
        Write-Host "cad-to-bom is installed but not on your PATH yet. Run '$uv tool update-shell' or open a new terminal."
    }
    Write-Host 'Done. Ask your agent for a BOM, or run: cad-to-bom init my-project; cad-to-bom serve -c my-project --open'
    Write-Host 'To remove it: uv tool uninstall cad-to-bom, and delete the skills\cad-to-bom folders listed above.'
}

try { Install-CadToBom } catch { Write-Host "error: $_"; throw }
