---
name: roblox-pro-workflow
description: Operate the 2026 professional Roblox engineering workflow using Rokit, Rojo/Script Sync, Wally/pesde, Luau LSP, StyLua, Selene, Lune headless testing, Open Cloud, Roblox Studio MCP closed-loop verification, and multi-agent Git collaboration (Antigravity + Codex).
---

# Modern 2026 Roblox Engineering & AI Collaboration Workflow

Use this skill when bootstrapping a new Roblox repository, configuring CI/tooling, or collaborating across multiple AI tools (**Antigravity** + **OpenAI Codex CLI**) and developers on one project.

## 1. The 2026 Toolchain Stack
Pin exact tool binaries at repo root via **Rokit** (`rokit.toml`, superseding Aftman and Foreman):
- **`rojo`** (`rojo-rbx/rojo`) — Filesystem-first sync (`src/` → Studio DataModel via `default.project.json`, or `rojo build -o build/game.rbxl`).
  *(Alternative: Studio **Script Sync** / **Azul** for Studio-first teams; never mix two-way editing on the same files simultaneously.)*
- **`wally`** or **`pesde`** — Package management for shared Luau dependencies (`ProfileStore`, `Trove`, `Fusion`, `Vide`, `React-Lua`, `Jest`).
- **`stylua`** & **`selene`** — Formatting and static linting before every commit.
- **`luau-lsp`** — Type checking (`--!strict`) with generated `sourcemap.json` (`rojo sourcemap default.project.json -o sourcemap.json`).
- **`lune`** (`lune-org/lune`) — Standalone Luau runtime for headless unit tests, build scripts, and CI automation without opening Studio.

## 2. AI Closed-Loop Workflow (Disk + Rojo + Studio MCP)
Never guess whether Luau code compiles or runs:
1. **Plan & Guard:** Read project `AGENTS.md` / GDD first; check `git status` is clean before big refactors.
2. **Author on Disk:** Edit `.luau` files under `src/` (`ServerScriptService`, `ReplicatedStorage`, `StarterPlayerScripts`) with `--!strict` and server-authoritative validation.
3. **Static Gate:** Run `stylua --check src/`, `selene src/`, and `rojo build default.project.json -o build/game.rbxl`.
4. **Live Studio MCP Loop:**
   - `list_roblox_studios` → verify connected `studio_id`.
   - Ensure Rojo sync is active (or test via playtest) and call `start_stop_play` (`Start`).
   - Run assertions via `execute_luau` (`Server`/`Client`), inspect `get_console_output` for zero runtime errors/warnings, and capture visual state with `screen_capture`.
   - Always `start_stop_play` (`Stop`) when finished.
5. **Cloud Operations:** Use `open_cloud_invoke` (after user approves MCP Permissions) for Developer Products, Badges, Universe config, and asset uploads.
6. **Atomic Commit:** Commit in Conventional Commits (`feat(...)`, `fix(...)`, `balance(...)`), ignoring `build/`, `*.rbxl`, `*.rbxl.lock`, `Packages/`, and `sourcemap.json` in `.gitignore`.

## 3. Team Collaboration: Antigravity + OpenAI Codex CLI
When two developers work together on the same game (one in **Antigravity**, one in **Codex CLI**):
- **Shared Repo Truth:** Both tools operate on the exact same `AGENTS.md`, `rokit.toml`, `default.project.json`, and `src/` folder.
- **Branch Discipline:** Work on short-lived feature branches (`feat/shop-ui`, `fix/matchmaking`) or coordinate separate folders so `rojo serve` doesn't fight over the same script.
- **Scene vs. Code Split:** Use **Team Create** in Roblox Studio for 3D terrain/builds (`Workspace`, `Lighting`, `StarterGui` visual templates) while keeping scripts in `src/` via Rojo; commit `.rbxmx` exports to `assets/catalog/` for versioned props/tools.
- **Same Skills Everywhere:** Keep shared skills mirrored in the team's `roblox-ai-dev-kit` repo (`~/.gemini/config/plugins/` for Antigravity and `~/.codex/skills/` + `~/.agents/skills/` for Codex) so both agents follow identical Luau, security, and Front-Page visual standards.
