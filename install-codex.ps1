#Requires -Version 5.1
<#
.SYNOPSIS
Instala todas as 31 skills de Roblox, regras globais (AGENTS.md),
wrapper MCP do Roblox Studio e configura o ~/.codex/config.toml para o OpenAI Codex CLI no Windows.
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CodexHome = Join-Path $env:USERPROFILE ".codex"
$CodexSkills = Join-Path $CodexHome "skills"
$AgentsSkills = Join-Path $env:USERPROFILE ".agents\skills"
$CodexScripts = Join-Path $CodexHome "scripts"
$ConfigTomlPath = Join-Path $CodexHome "config.toml"
$AgentsMdDest = Join-Path $CodexHome "AGENTS.md"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

Write-Host "=== Instalando Roblox AI Dev Kit para OpenAI Codex CLI ===" -ForegroundColor Cyan

New-Item -ItemType Directory -Force -Path $CodexHome, $CodexSkills, $AgentsSkills, $CodexScripts | Out-Null

# 1. Instalar todas as skills (roblox-studio-kit + roblox-frontpage-craft)
$SkillSources = @(
	(Join-Path $RepoRoot "plugins\roblox-studio-kit\skills"),
	(Join-Path $RepoRoot "plugins\roblox-frontpage-craft\skills")
)

$InstalledCount = 0
foreach ($sourceRoot in $SkillSources) {
	if (-not (Test-Path $sourceRoot)) {
		throw "Pasta de skills não encontrada: $sourceRoot"
	}
	$dirs = Get-ChildItem -Path $sourceRoot -Directory
	foreach ($dir in $dirs) {
		foreach ($targetRoot in @($CodexSkills, $AgentsSkills)) {
			$dest = Join-Path $targetRoot $dir.Name
			if (Test-Path $dest) {
				Remove-Item -Recurse -Force $dest
			}
			Copy-Item -Recurse -Force $dir.FullName $dest
		}
		$InstalledCount++
	}
}
Write-Host "[OK] $InstalledCount skills instaladas em '$CodexSkills' e '$AgentsSkills'" -ForegroundColor Green

# 2. Copiar AGENTS.md global do Codex
$AgentsMdSrc = Join-Path $RepoRoot "codex\AGENTS.md"
if (Test-Path $AgentsMdDest) {
	$backupMd = "$AgentsMdDest.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
	Copy-Item -Force $AgentsMdDest $backupMd
	Write-Host "[INFO] Backup de AGENTS.md criado em: $backupMd" -ForegroundColor DarkGray
}
Copy-Item -Force $AgentsMdSrc $AgentsMdDest
Write-Host "[OK] Regras globais instaladas em: $AgentsMdDest" -ForegroundColor Green

# 3. Copiar wrapper MCP resiliente a atualizacoes do Studio
$ScriptSrc = Join-Path $RepoRoot "scripts\roblox-studio-mcp.mjs"
$ScriptDst = Join-Path $CodexScripts "roblox-studio-mcp.mjs"
Copy-Item -Force $ScriptSrc $ScriptDst
Write-Host "[OK] Wrapper MCP copiado para: $ScriptDst" -ForegroundColor Green

# 4. Atualizar ~/.codex/config.toml preservando configuracoes existentes
$EscapedScriptPath = $ScriptDst.Replace('\', '\\')
$McpSection = @"
[mcp_servers.roblox_studio]
command = "node"
args = ["$EscapedScriptPath"]
"@.Trim()

if (Test-Path $ConfigTomlPath) {
	$backupToml = "$ConfigTomlPath.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
	Copy-Item -Force $ConfigTomlPath $backupToml
	Write-Host "[INFO] Backup de config.toml criado em: $backupToml" -ForegroundColor DarkGray

	$rawToml = [System.IO.File]::ReadAllText($ConfigTomlPath, $Utf8NoBom)
	$sectionPattern = '(?ms)^\[mcp_servers\.roblox_studio\]\r?\n.*?(?=^\[|\z)'
	if ($rawToml -match $sectionPattern) {
		$updatedToml = [regex]::Replace($rawToml, $sectionPattern, $McpSection + "`r`n`r`n")
	} else {
		$trimmed = $rawToml.TrimEnd()
		if ([string]::IsNullOrWhiteSpace($trimmed)) {
			$updatedToml = $McpSection + "`r`n"
		} else {
			$updatedToml = $trimmed + "`r`n`r`n" + $McpSection + "`r`n"
		}
	}
	[System.IO.File]::WriteAllText($ConfigTomlPath, $updatedToml, $Utf8NoBom)
} else {
	[System.IO.File]::WriteAllText($ConfigTomlPath, $McpSection + "`r`n", $Utf8NoBom)
}
Write-Host "[OK] config.toml atualizado em: $ConfigTomlPath" -ForegroundColor Green

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
	Write-Warning "Node.js ('node') não foi encontrado no PATH. Instale o Node.js LTS antes de usar o MCP do Roblox Studio."
}

Write-Host ""
Write-Host "Proximos passos para usar no Codex:" -ForegroundColor Yellow
Write-Host "1. Abra o Roblox Studio -> Assistant -> ... -> Manage MCP Servers -> ative 'Enable Studio as MCP server'."
Write-Host "2. Em Assistant -> ... -> Settings -> MCP Permissions, libere as permissoes necessarias para o projeto."
Write-Host "3. Abra o terminal na pasta do jogo e rode: codex"
Write-Host "4. Dentro do Codex, digite /mcp e /skills para confirmar que roblox_studio e as 31 skills carregaram."
