# ============================================================
# POWERSHELL 7 PROFILE — Windows
# Mirrors shell/.zshrc for native Windows PowerShell 7 (pwsh).
# ============================================================

# Resolve the dotfiles repo root from this file (follows symlinks).
$_profileItem = Get-Item -LiteralPath $PSCommandPath -Force
$_profileReal = if ($_profileItem.LinkType -and $_profileItem.Target) {
    $t = @($_profileItem.Target)[0]
    if ([System.IO.Path]::IsPathRooted($t)) { $t } else { Join-Path (Split-Path $PSCommandPath) $t }
} else {
    $PSCommandPath
}
$env:DOTFILES = Split-Path (Split-Path $_profileReal -Parent) -Parent
Remove-Variable _profileItem, _profileReal -ErrorAction SilentlyContinue

# ======= PATH =======
$env:PNPM_HOME = Join-Path $env:LOCALAPPDATA 'pnpm'
$_extraPaths = @(
    (Join-Path $env:LOCALAPPDATA 'mise\shims'),
    (Join-Path $env:PNPM_HOME 'bin'),
    $env:PNPM_HOME,
    (Join-Path $HOME '.local\bin')
)
foreach ($p in $_extraPaths) {
    if ((Test-Path $p) -and (($env:PATH -split ';') -notcontains $p)) {
        $env:PATH = "$p;$env:PATH"
    }
}
Remove-Variable _extraPaths -ErrorAction SilentlyContinue

# ======= FILE & DIRECTORY HELPERS =======
if (Get-Command eza -ErrorAction SilentlyContinue) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { eza --long --color=auto --icons=auto --no-permissions --no-user @args }
    function lsa { eza --long --color=auto --icons=auto --no-permissions -alh @args }
    function lst {
        param([string]$Depth = '2')
        if ($Depth -match '^\d+$') {
            eza --long --color=auto --icons=auto --no-permissions -T -L $Depth @args
        } else {
            eza --long --color=auto --icons=auto --no-permissions -T -L 2 $Depth @args
        }
    }
}

# ======= SANDBOX HELPERS =======
if (Get-Command sbx -ErrorAction SilentlyContinue) {
    function pi-new-sbx { sbx run "$env:DOTFILES\sbx\pi-kit\" -m 8gb @args }
    function pi-sbx { sbx run "$env:DOTFILES\sbx\pi-kit\" @args }
    function claude-new-sbx { sbx run claude --kit "$env:DOTFILES\sbx\claude-kit\" -m 8gb @args }
    function claude-sbx { sbx run claude @args }
}

# ======= MACHINE-LOCAL OVERRIDES =======
# Sourced before `mise activate` so machine-local PATH changes are settled first.
$_localProfile = Join-Path (Split-Path $PROFILE) 'profile.local.ps1'
if (Test-Path $_localProfile) {
    . $_localProfile
}
Remove-Variable _localProfile -ErrorAction SilentlyContinue

# ======= CLI TOOL INTEGRATIONS =======
# mise runtime & CLI manager (puts direct install paths ahead of shims)
if (Get-Command mise -ErrorAction SilentlyContinue) {
    (& mise activate pwsh) | Out-String | Invoke-Expression
}

# Starship prompt (skip under TERM=dumb, e.g. IDE / agent environment probes)
if ($env:TERM -ne 'dumb' -and (Get-Command starship -ErrorAction SilentlyContinue)) {
    Invoke-Expression (& starship init powershell)
}

# Zoxide directory navigation
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# fzf defaults backed by fd + bat/eza previews
if (Get-Command fd -ErrorAction SilentlyContinue) {
    $env:FZF_DEFAULT_COMMAND = 'fd --type f --hidden --exclude .git'
    $env:FZF_CTRL_T_COMMAND = $env:FZF_DEFAULT_COMMAND
    $env:FZF_ALT_C_COMMAND = 'fd --type d --hidden --exclude .git'
}
if (Get-Command bat -ErrorAction SilentlyContinue) {
    $env:FZF_CTRL_T_OPTS = "--preview 'bat -n --color=always --line-range :200 {}'"
}
if (Get-Command eza -ErrorAction SilentlyContinue) {
    $env:FZF_ALT_C_OPTS = "--preview 'eza --tree --level=2 --color=always --icons=auto {}'"
}

# ======= READLINE SUGGESTIONS =======
if (-not [Console]::IsOutputRedirected -and (Get-Module -Name PSReadLine)) {
    try {
        Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView -ErrorAction Stop
    } catch {}
}

# ======= STARTUP MESSAGE =======
if ($Host.Name -eq 'ConsoleHost' -and -not [Console]::IsOutputRedirected -and $env:TERM -ne 'dumb') {
    $psVer = $PSVersionTable.PSVersion.ToString()
    $arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLower()
    Write-Host "[pwsh $psVer | Windows ($arch) | $env:COMPUTERNAME]" -ForegroundColor DarkGray
    Write-Host "keep it up. dont give up. keep going"
}
