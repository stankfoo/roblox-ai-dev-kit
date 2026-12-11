# Roblox Studio & Luau Global Rules

Apply these rules whenever working in a Roblox Studio, Luau, or Rojo project (`default.project.json`, `.luau`, `.rbxl`, `.rbxlx`, or Studio MCP sessions).

## 1. Strict Service Map (Client vs. Server vs. Shared)

Place every instance and script in its authoritative Roblox service:

- **`ServerScriptService`**: Authoritative gameplay logic, combat/cutting validation, economy, RNG (e.g., roulette), matchmaking orchestration, anti-exploit checks, and DataStores (`ProfileStore`).
- **`ServerStorage`**: Private templates, maps, tool models, server-only catalogs (e.g., `ServerStorage/CatalogoModelos`), and assets never exposed to clients prematurely.
- **`ReplicatedStorage`**: `RemoteEvents`/`RemoteFunctions`, shared `ModuleScripts` (configs, types, constants, shared formulas), and client-clonable VFX/SFX/public assets.
- **`StarterPlayer` (`StarterPlayerScripts` / `StarterCharacterScripts`)**: Input handling, camera, local VFX/SFX, client UI controllers, and sending player intentions to the server.
- **`StarterGui`**: Responsive `ScreenGui` interfaces (`Scale`, `UICorner`, `UIListLayout`, `UIAspectRatioConstraint`), presentation-only. Never place gameplay authority or currency logic in UI scripts.
- **`Workspace`**: Physical 3D scene instances, organized cleanly in folders/models and tagged via `CollectionService` + `Attributes`. Never scatter loose scripts inside individual `Part`s.

## 2. Zero-Trust Client Rule

Never trust the client. Clients only send intentions (e.g., "swing tool at target", "buy tool X", "spin roulette", "pick up branch").
The server MUST always validate:
- Player state, character alive/presence, and physical distance/line-of-sight.
- Tool/cosmetic ownership, cooldowns, and rate limits.
- Currency balances, RNG rolls, HP mutations, and DataStore persistence.

## 3. Modern Luau Standards (`--!strict`)

- Always declare `--!strict` at the top of scripts and modules when feasible, with explicit parameter and return types.
- Fetch services with `game:GetService(...)` at the top of modules/scripts.
- Use `task.wait`, `task.spawn`, `task.delay`, and `task.defer`. Never use deprecated APIs (`wait()`, `spawn()`, `delay()`, `BodyVelocity`, `BodyPosition`, legacy Chat).
- Clean up connections and temporary instances cleanly (e.g., using `Trove` or explicit connection tracking).

## 4. Rojo + Roblox Studio MCP Coexistence

- **Rojo projects (`default.project.json` present)**: The local filesystem (`src/`) is the single source of truth for all scripts. Edit `.luau` files on disk and let Rojo sync; do NOT overwrite Rojo-synced scripts inside Studio with `multi_edit`.
- **Roblox Studio MCP**: Use Studio MCP tools (`list_roblox_studios`, `get_studio_state`, `search_game_tree`, `inspect_instance`, `execute_luau`, `search_asset`, `insert_asset`, `generate_mesh`, `generate_procedural_model`, `generate_material`, `start_stop_play`, `get_console_output`, `screen_capture`) for 3D scene building, procedural models, Creator Store inspection, catalog management, and live playtest verification.
- Wrap edit-time Studio `execute_luau` builds in `ChangeHistoryService:TryBeginRecording` / `FinishRecording` so edits remain cleanly undoable in Studio.

## 5. Third-Party & Creator Store Security

Never trust inserted Creator Store or free models blindly. Before keeping or executing any imported asset:
- Inspect all descendants with `search_game_tree` and read any embedded scripts with `script_read`.
- Remove unexpected scripts, `require(assetId)` backdoors, or hidden `Script`/`LocalScript` instances unless explicitly audited and needed.
