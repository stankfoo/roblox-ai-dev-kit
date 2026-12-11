# Global Roblox Studio, Luau & Front-Page Craft Rules (Codex)

Apply these rules whenever working in any Roblox Studio, Luau, or Rojo project (`default.project.json`, `.luau`, `.rbxl`, `.rbxlx`, or Studio MCP sessions).

## 1. Strict Service Map (Client vs. Server vs. Shared)
- **`ServerScriptService`**: Authoritative gameplay logic, combat/cutting validation, economy, RNG, matchmaking orchestration, anti-exploit checks, and DataStores (`ProfileStore`).
- **`ServerStorage`**: Private templates, maps, tool models, server-only catalogs (e.g., `ServerStorage/CatalogoModelos`), and assets never exposed to clients prematurely.
- **`ReplicatedStorage`**: `RemoteEvents`/`RemoteFunctions`, shared `ModuleScripts` (configs, types, constants, shared formulas), and client-clonable VFX/SFX/public assets.
- **`StarterPlayer` (`StarterPlayerScripts` / `StarterCharacterScripts`)**: Input handling, camera, local VFX/SFX, client UI controllers, and sending player intentions to the server.
- **`StarterGui`**: Responsive `ScreenGui` interfaces (`Scale`, `UICorner`, `UIListLayout`, `UIAspectRatioConstraint`), presentation-only. Never place gameplay authority or currency logic in UI scripts.
- **`Workspace`**: Physical 3D scene instances, organized cleanly in folders/models and tagged via `CollectionService` + `Attributes`. Never scatter loose scripts inside individual `Part`s.

## 2. Zero-Trust Client Rule
Never trust the client. Clients only send intentions. The server MUST always validate player presence/distance/cooldowns, ownership, currency balances, RNG rolls, HP mutations, and DataStore persistence.

## 3. Modern Luau Standards (`--!strict`)
- Declare `--!strict` at the top of scripts and modules when feasible, with explicit parameter and return types.
- Fetch services with `game:GetService(...)` at the top of modules/scripts.
- Use `task.wait`, `task.spawn`, `task.delay`, and `task.defer`. Never use deprecated APIs (`wait()`, `spawn()`, `delay()`, `BodyVelocity`, `BodyPosition`, legacy Chat).
- Clean up connections and temporary instances cleanly (e.g., `Trove` or explicit connection tracking).

## 4. Rojo + Roblox Studio MCP Coexistence
- **Rojo projects (`default.project.json` present)**: The local filesystem (`src/`) is the single source of truth for all scripts. Edit `.luau` files on disk and let Rojo sync; do NOT overwrite Rojo-synced scripts inside Studio with `multi_edit`.
- **Roblox Studio MCP (`roblox_studio`)**: Use MCP tools (`list_roblox_studios`, `get_studio_state`, `search_game_tree`, `inspect_instance`, `execute_luau`, `search_asset`, `insert_asset`, `generate_mesh`, `generate_procedural_model`, `generate_material`, `start_stop_play`, `get_console_output`, `screen_capture`) for 3D building, Creator Store inspection, and live playtest verification.
- Wrap edit-time Studio `execute_luau` builds in `ChangeHistoryService:TryBeginRecording` / `FinishRecording`.

## 5. Third-Party & Creator Store Security
Never trust free models blindly. Inspect all descendants with `search_game_tree` and read embedded scripts with `script_read`. Remove unexpected scripts or `require(assetId)` backdoors.

## 6. Front-Page Visuals, UI Craft & Game Feel
- **Escape Plastic Look:** Use `Lighting.Technology = Enum.LightingTechnology.Future`, `GlobalShadows = true`, `Atmosphere`, calibrated `ColorCorrectionEffect` + subtle `BloomEffect`, and `SurfaceAppearance` (PBR) / beveled Blender meshes (`.fbx`/`.glTF`).
- **Front-Page UI:** Design tokens, consistent typography (`UITextSizeConstraint` + `UIStroke`), **9-slice** borders, reactive state patterns (**Fusion**, **Vide**, **React-Lua** + Charm/Reflex or clean modular state), spring hover/press tweens, click SFX, and mobile-safe sizing (`>= 44x44` px touch targets).
- **Kinetic Juice:** Layer **Flipbook** particles, tweened **Mesh VFX** rings/slashes, `Trail`/`Beam` arcs, damped camera shake, micro hitstop, and modern **Audio API** SFX with `PlaybackSpeed` randomization (`0.95–1.05`).
- **2026 Tooling:** Use **Rokit** (`rokit.toml`), **Rojo**/**Script Sync**, **Wally**/**pesde**, `stylua`, `selene`, **Lune** for headless checks, and atomic Git commits.
