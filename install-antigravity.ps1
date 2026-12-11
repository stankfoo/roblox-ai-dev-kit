#Requires -Version 5.1
<#
.SYNOPSIS
Instala globalmente os plugins Roblox (roblox-studio-kit + roblox-frontpage-craft),
o wrapper MCP do Roblox Studio e configura o mcp_config.json do Antigravity no Windows.
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$GeminiConfig = Join-Path $env:USERPROFILE ".gemini\config"
$PluginsDest = Join-Path $GeminiConfig "plugins"
$ScriptsDest = Join-Path $GeminiConfig "scripts"
$McpConfigPath = Join-Path $GeminiConfig "mcp_config.json"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

Write-Host "=== Instalando Roblox AI Dev Kit para Antigravity ===" -ForegroundColor Cyan

New-Item -ItemType Directory -Force -Path $PluginsDest, $ScriptsDest | Out-Null

$PluginNames = @("roblox-studio-kit", "roblox-frontpage-craft")
foreach ($name in $PluginNames) {
	$src = Join-Path $RepoRoot ("plugins\" + $name)
	$dst = Join-Path $PluginsDest $name
	if (-not (Test-Path $src)) {
		throw "Plugin de origem não encontrado: $src"
	}
	if (Test-Path $dst) {
		Remove-Item -Recurse -Force $dst
	}
	Copy-Item -Recurse -Force $src $dst
	$skillCount = (Get-ChildItem -Path (Join-Path $dst "skills") -Directory -ErrorAction SilentlyContinue).Count
	Write-Host "[OK] Plugin global instalado: $name ($skillCount skills)" -ForegroundColor Green
}

$ScriptSrc = Join-Path $RepoRoot "scripts\roblox-studio-mcp.mjs"
$ScriptDst = Join-Path $ScriptsDest "roblox-studio-mcp.mjs"
Copy-Item -Force $ScriptSrc $ScriptDst
Write-Host "[OK] Wrapper MCP copiado para: $ScriptDst" -ForegroundColor Green

# Configurar ou mesclar mcp_config.json preservando outros servidores MCP
$configObj = $null
if (Test-Path $McpConfigPath) {
	$backupPath = "$McpConfigPath.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
	Copy-Item -Force $McpConfigPath $backupPath
	Write-Host "[INFO] Backup criado em: $backupPath" -ForegroundColor DarkGray
	$rawJson = [System.IO.File]::ReadAllText($McpConfigPath, $Utf8NoBom)
	if (-not [string]::IsNullOrWhiteSpace($rawJson)) {
		$configObj = $rawJson | ConvertFrom-Json
	}
}

if ($null -eq $configObj) {
	$configObj = [PSCustomObject]@{}
}

if ($null -eq $configObj.PSObject.Properties["mcpServers"]) {
	$configObj | Add-Member -NotePropertyName "mcpServers" -NotePropertyValue ([PSCustomObject]@{})
}

$robloxEntry = [PSCustomObject]@{
	command = "node"
	args = @($ScriptDst)
}

if ($null -eq $configObj.mcpServers.PSObject.Properties["Roblox_Studio"]) {
	$configObj.mcpServers | Add-Member -NotePropertyName "Roblox_Studio" -NotePropertyValue $robloxEntry
} else {
	$configObj.mcpServers.Roblox_Studio = $robloxEntry
}

$jsonOut = ($configObj | ConvertTo-Json -Depth 10) + "`n"
[System.IO.File]::WriteAllText($McpConfigPath, $jsonOut, $Utf8NoBom)
Write-Host "[OK] mcp_config.json atualizado em: $McpConfigPath" -ForegroundColor Green

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
	Write-Warning "Node.js ('node') não foi encontrado no PATH. Instale o Node.js LTS antes de usar o MCP do Roblox Studio."
}

Write-Host ""
Write-Host "Proximos passos:" -ForegroundColor Yellow
Write-Host "1. Abra o Roblox Studio -> Assistant -> ... -> Manage MCP Servers -> ative 'Enable Studio as MCP server'."
Write-Host "2. Para usar Open Cloud/upload no projeto: Assistant -> ... -> Settings -> MCP Permissions."
Write-Host "3. Reinicie ou recarregue o Antigravity para carregar os novos plugins e o MCP."
