#Requires -Version 7.0
# Bootstraps Windows (PowerShell 7) from this repo.
# Safe to re-run: existing files and valid symlinks are never replaced.
# Symlinks require Windows Developer Mode enabled or an elevated shell.
$ErrorActionPreference = 'Stop'

$Dotfiles = $PSScriptRoot

function Link-Config {
    param(
        [Parameter(Mandatory)][string]$Source,
        [Parameter(Mandatory)][string]$Destination
    )

    if (Test-Path -LiteralPath $Destination) {
        $item = Get-Item -LiteralPath $Destination -Force
        if ($item.LinkType -eq 'SymbolicLink') {
            $target = @($item.Target)[0]
            if (-not $target -or -not (Test-Path -LiteralPath $target)) {
                Remove-Item -LiteralPath $Destination -Force
            } elseif ((Resolve-Path -LiteralPath $target).Path -eq (Resolve-Path -LiteralPath $Source).Path) {
                return
            } else {
                Write-Host "skip (already exists): $Destination"
                return
            }
        } else {
            Write-Host "skip (already exists): $Destination"
            return
        }
    }

    $parent = Split-Path -Parent $Destination
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    New-Item -ItemType SymbolicLink -Path $Destination -Target $Source | Out-Null
    Write-Host "linked: $Destination"
}

function Ensure-WinGetPackage {
    param(
        [Parameter(Mandatory)][string]$Id,
        [string]$CommandName
    )

    if ($CommandName -and (Get-Command $CommandName -ErrorAction SilentlyContinue)) {
        return
    }
    winget install --id $Id --exact --source winget --accept-package-agreements --accept-source-agreements
}

function Ensure-UserPathPrefix {
    param([string[]]$Entries)

    $current = ([Environment]::GetEnvironmentVariable('Path', 'User') -split ';') | Where-Object { $_ }
    $ordered = [System.Collections.Generic.List[string]]::new()
    foreach ($e in $Entries) {
        if ($e -and ($ordered -notcontains $e)) { $ordered.Add($e) }
    }
    foreach ($e in $current) {
        if ($ordered -notcontains $e) { $ordered.Add($e) }
    }
    $joined = $ordered -join ';'
    [Environment]::SetEnvironmentVariable('Path', $joined, 'User')
    $env:PATH = "$($Entries -join ';');$env:PATH"
}

# ======= WINGET PACKAGES =======
# Cross-platform CLI tools (bat, bun, fd, fzf, gh, jq, node, pnpm, rg, starship, zoxide,
# agent-browser) are installed below via mise from shell/mise/config.toml.
Ensure-WinGetPackage -Id 'Git.Git' -CommandName 'git'
Ensure-WinGetPackage -Id 'jdx.mise' -CommandName 'mise'
Ensure-WinGetPackage -Id 'astral-sh.uv' -CommandName 'uv'
Ensure-WinGetPackage -Id 'eza-community.eza' -CommandName 'eza'
Ensure-WinGetPackage -Id 'aristocratos.btop4win' -CommandName 'btop'
Ensure-WinGetPackage -Id 'Fastfetch-cli.Fastfetch' -CommandName 'fastfetch'

# Ensure shims and ~/.local/bin are ahead of existing User PATH entries so non-interactive
# shells, IDEs, and agents resolve mise-managed tools and uv.
$miseShims = Join-Path $env:LOCALAPPDATA 'mise\shims'
$localBin = Join-Path $HOME '.local\bin'
$pnpmHome = Join-Path $env:LOCALAPPDATA 'pnpm'
Ensure-UserPathPrefix -Entries @(
    $miseShims,
    (Join-Path $pnpmHome 'bin'),
    $pnpmHome,
    $localBin
)

# Refresh machine PATH in current session in case winget installed git/mise under Program Files.
$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
if ($machinePath) { $env:PATH = "$env:PATH;$machinePath" }

# ======= PYTHON TOOLS (UV) =======
if (Get-Command uv -ErrorAction SilentlyContinue) {
    if (-not (Get-Command ruff -ErrorAction SilentlyContinue)) { uv tool install ruff }
    if (-not (Get-Command ty -ErrorAction SilentlyContinue)) { uv tool install ty }
}

# ======= SHARED CONFIG LINKS =======
Link-Config (Join-Path $Dotfiles 'shell\Microsoft.PowerShell_profile.ps1') (Join-Path $HOME 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1')
Link-Config (Join-Path $Dotfiles 'shell\git\config') (Join-Path $HOME '.config\git\config')
Link-Config (Join-Path $Dotfiles 'shell\mise\config.toml') (Join-Path $HOME '.config\mise\config.toml')
Link-Config (Join-Path $Dotfiles 'shell\starship.toml') (Join-Path $HOME '.config\starship.toml')
Link-Config (Join-Path $Dotfiles 'shell\fastfetch') (Join-Path $HOME '.config\fastfetch')

Link-Config (Join-Path $Dotfiles 'agents\AGENTS.md') (Join-Path $HOME '.claude\CLAUDE.md')
Link-Config (Join-Path $Dotfiles 'agents\AGENTS.md') (Join-Path $HOME '.codex\AGENTS.md')
Link-Config (Join-Path $Dotfiles 'agents\AGENTS.md') (Join-Path $HOME '.gemini\GEMINI.md')
Link-Config (Join-Path $Dotfiles 'agents\claude\settings.json') (Join-Path $HOME '.claude\settings.json')

# ======= RUNTIMES & CLI TOOLS =======
if (Get-Command mise -ErrorAction SilentlyContinue) {
    mise install
}
