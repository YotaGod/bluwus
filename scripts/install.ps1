[CmdletBinding()]
param(
    [ValidateSet("project", "global")]
    [string]$Scope = "global",

    [ValidateSet("all", "codex", "claude", "antigravity")]
    [string]$Agent = "all",

    [switch]$DryRun,
    [switch]$Upgrade,
    [switch]$Help
)

$ErrorActionPreference = "Stop"

if ($Help) {
    Write-Output @"
bluwus installer (Windows PowerShell)

Usage:
  install.ps1 [-Scope <project|global>] [-Agent <all|codex|claude|antigravity>] [-DryRun] [-Upgrade] [-Help]

Options:
  -Scope    Install into current project or user home (default: global)
  -Agent    Target AI agent directory (default: all)
  -DryRun   Show planned actions without writing files
  -Upgrade  Overwrite existing bluwus skill files
  -Help     Show this help message
"@
    exit 0
}

$RepoRawBase = "https://raw.githubusercontent.com/YotaGod/bluwus/main"
$Files = @(
    "SKILL.md",
    "references/ddl-template.sql",
    "references/workflow-template.yml",
    "references/docs-template.md"
)

$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$LocalSkillDir = Join-Path (Split-Path -Parent $ScriptDir) "skills\bluwus"
$UseLocal = Test-Path (Join-Path $LocalSkillDir "SKILL.md")

$Targets = @()
if ($Scope -eq "project") {
    if ($Agent -eq "all" -or $Agent -eq "codex") { $Targets += ".codex\skills\bluwus" }
    if ($Agent -eq "all" -or $Agent -eq "claude") { $Targets += ".claude\skills\bluwus" }
    if ($Agent -eq "all" -or $Agent -eq "antigravity") { $Targets += ".agent\skills\bluwus" }
} else {
    $HomeDir = $env:USERPROFILE
    if ($Agent -eq "all" -or $Agent -eq "codex") { $Targets += (Join-Path $HomeDir ".codex\skills\bluwus") }
    if ($Agent -eq "all" -or $Agent -eq "claude") { $Targets += (Join-Path $HomeDir ".claude\skills\bluwus") }
    if ($Agent -eq "all" -or $Agent -eq "antigravity") { $Targets += (Join-Path $HomeDir ".gemini\antigravity\skills\bluwus") }
}

foreach ($TargetDir in $Targets) {
    Write-Output "Installing bluwus -> $TargetDir"

    if ((Test-Path $TargetDir) -and (-not $Upgrade)) {
        Write-Output "  [skip] $TargetDir already exists (use -Upgrade to overwrite)"
        continue
    }

    foreach ($RelFile in $Files) {
        $DestFile = Join-Path $TargetDir ($RelFile -replace "/", "\")
        $DestParent = Split-Path -Parent $DestFile

        if ($DryRun) {
            Write-Output "  [dry-run] write $DestFile"
            continue
        }

        if (-not (Test-Path $DestParent)) {
            New-Item -ItemType Directory -Path $DestParent -Force | Out-Null
        }

        if ($UseLocal) {
            $SrcFile = Join-Path $LocalSkillDir ($RelFile -replace "/", "\")
            Copy-Item -Path $SrcFile -Destination $DestFile -Force
        } else {
            $Url = "$RepoRawBase/skills/bluwus/$RelFile"
            Invoke-WebRequest -Uri $Url -OutFile $DestFile -UseBasicParsing
        }

        Write-Output "  [ok] $DestFile"
    }
}

function Add-BluwusInstructionBlock {
    param([string]$FilePath)

    $MarkerStart = "<!-- bluwus:start -->"
    $Block = @"
<!-- bluwus:start -->
## bluwus — Wake Up Supabase Skill
- Use the ``bluwus`` skill (``.codex/skills/bluwus/SKILL.md`` or ``.claude/skills/bluwus/SKILL.md`` or ``.agent/skills/bluwus/SKILL.md``) when setting up Supabase free-tier keep-alive automation.
- Table name must be strictly ``wakeup_sb`` (lowercase).
<!-- bluwus:end -->
"@

    if ((Test-Path $FilePath) -and ((Get-Content -Raw $FilePath) -match [regex]::Escape($MarkerStart))) {
        Write-Output "  [skip] $FilePath already contains bluwus block"
        return
    }

    if ($DryRun) {
        Write-Output "  [dry-run] append bluwus block to $FilePath"
        return
    }

    if (Test-Path $FilePath) {
        Add-Content -Path $FilePath -Value "`n$Block" -Encoding UTF8
    } else {
        Set-Content -Path $FilePath -Value $Block -Encoding UTF8
    }
    Write-Output "  [ok] updated $FilePath"
}

if ($Scope -eq "project") {
    Write-Output "Updating project agent instruction files..."
    Add-BluwusInstructionBlock -FilePath "AGENTS.md"
    Add-BluwusInstructionBlock -FilePath "CLAUDE.md"
}

Write-Output "Done."
