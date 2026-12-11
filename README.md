# Roblox AI Dev Kit (Antigravity + OpenAI Codex + Studio MCP)

Kit portátil e global com **2 plugins completos (31 skills + regras globais)**, wrapper MCP resiliente para o **Roblox Studio** e instaladores automáticos para:
- **Antigravity** (seu PC principal e outro computador)
- **OpenAI Codex CLI** (para colaborar com seu amigo no mesmo projeto)

---

## O que vem no repositório

### 1. Plugins & Skills (31 skills no total)
* `plugins/roblox-studio-kit/` **(26 skills)** — Arquitetura Client/Server, Luau `--!strict`, DataStores, Segurança Zero-Trust, Física, Networking, Performance, Áudio, Animação, Câmera, Open Cloud, Economia Simulator, Map Prover, VFX, Model Forge & Catalog, Rojo/Rokit Tooling, Studio MCP.
* `plugins/roblox-frontpage-craft/` **(5 skills + regras globais de acabamento)** — Padrões visuais e técnicos de jogos **Front Page**:
  * `roblox-frontpage-ui`: Tokens estilo Figma, 9-slice, UI reativa (`Fusion`, `Vide`, `React-Lua` + `Charm`/`Reflex`), micro-animações de mola, click SFX, ForgeGUI/UIForge.
  * `roblox-pbr-blender-pipeline`: Modelagem chanfrada no Blender, `SurfaceAppearance` (4 mapas PBR), Roblox Cube 3D/4D e `blender-mcp`.
  * `roblox-cinematic-lighting`: `Lighting.Technology = Future`, `Atmosphere`, `ColorCorrection`, `Bloom`, `SunRays`, `DepthOfField`.
  * `roblox-game-feel-juice`: Flipbooks, Mesh VFX, `Trail`/`Beam`, hitstop, camera shake e Audio API com randomização de pitch.
  * `roblox-pro-workflow`: Stack 2026 (`Rokit`, `Rojo`/`Script Sync`, `Wally`/`pesde`, `Luau LSP`, `StyLua`, `Selene`, `Lune`, `Open Cloud`) e colaboração em dupla.

### 2. Conexão MCP com o Roblox Studio
* `scripts/roblox-studio-mcp.mjs` — Executa `%LOCALAPPDATA%\Roblox\mcp.bat` (ou localiza automaticamente o `StudioMCP.exe` mais recente em `%LOCALAPPDATA%\Roblox\Versions\`), evitando que atualizações do Studio quebrem a integração.

---

## Pré-requisitos em qualquer PC (Windows)
1. **Roblox Studio** instalado e atualizado.
2. **Node.js LTS** instalado (`node -v` funcionando no terminal).
3. **Git** instalado.
4. *(Para projetos locais com Rojo)* **Rokit** instalado (`rokit install` dentro da pasta do jogo para baixar `rojo`, `wally`, `stylua`, `selene`).

---

## Passo único obrigatório no Roblox Studio (em cada PC)
1. Abra o **Roblox Studio**.
2. Abra o painel **Assistant** → clique em **`...`** → **Manage MCP Servers**.
3. Ative **`Enable Studio as MCP server`**.
4. Para cada projeto salvo na nuvem que usar **Open Cloud** ou upload de arquivos locais, vá em **Assistant → `...` → Settings → MCP Permissions** e libere os escopos/pastas necessários.

---

## Instalação no seu outro PC (Antigravity)

```powershell
git clone <URL-DO-SEU-REPO> roblox-ai-dev-kit
cd roblox-ai-dev-kit
powershell -ExecutionPolicy Bypass -File .\install-antigravity.ps1
```

Depois, reinicie ou recarregue o Antigravity. Os plugins ficam ativos globalmente em `%USERPROFILE%\.gemini\config\plugins\` e o MCP `Roblox_Studio` é configurado no `%USERPROFILE%\.gemini\config\mcp_config.json`.

---

## Instalação para seu amigo (OpenAI Codex CLI)

```powershell
git clone <URL-DO-SEU-REPO> roblox-ai-dev-kit
cd roblox-ai-dev-kit
powershell -ExecutionPolicy Bypass -File .\install-codex.ps1
```

O instalador grava automaticamente:
- Todas as **31 skills** em `%USERPROFILE%\.codex\skills\` e `%USERPROFILE%\.agents\skills\`.
- Regras globais em `%USERPROFILE%\.codex\AGENTS.md`.
- Wrapper MCP em `%USERPROFILE%\.codex\scripts\roblox-studio-mcp.mjs`.
- Bloco `[mcp_servers.roblox_studio]` dentro de `%USERPROFILE%\.codex\config.toml`.

Para conferir no terminal dentro da pasta do jogo:
```powershell
codex
# dentro do Codex, teste:
# /mcp
# /skills
```

---

## Como trabalhar em dupla (Antigravity + Codex no mesmo jogo)
1. **Código (`src/`) no Git + Rojo:** ambos clonam o repositório do jogo, rodam `rokit install` e editam arquivos em `src/` (nunca editar scripts sincronizados pelo Rojo direto via `multi_edit`).
2. **Cena 3D no Team Create:** convide seu amigo para o **Team Create** do place no Roblox Studio para mapas, `Workspace` e `Lighting`, mantendo backups `.rbxmx` de modelos críticos em `assets/catalog/`.
3. **Branches por tarefa:** use branches curtas (`feat/minha-feature`, `fix/bug-tal`) e valide antes do commit com `stylua --check src/`, `selene src/` e `rojo build default.project.json`.

---

## Como subir este repositório para o GitHub pela primeira vez
Crie um repositório vazio no GitHub (ex.: `roblox-ai-dev-kit`) e execute dentro desta pasta:

```powershell
git remote add origin https://github.com/SEU_USUARIO/roblox-ai-dev-kit.git
git push -u origin main
```
