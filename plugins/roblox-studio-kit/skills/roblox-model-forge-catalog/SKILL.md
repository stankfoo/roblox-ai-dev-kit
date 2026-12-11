---
name: roblox-model-forge-catalog
description: >-
  Source, generate, procedurally build, audit, and catalog 3D Roblox models and Tools
  (such as giant trees, chainsaws, axes, brushcutters, laser guns, bombs, shredders, and props)
  via Roblox Studio MCP, and save them into clickable Roblox Studio catalogs
  (ServerStorage/CatalogoModelos, local .rbxmx backups, and Toolbox My Models).
  Use whenever the user asks to create, find, recommend, assemble, or catalog a 3D model,
  weapon/tool, prop, or environment piece for Roblox Studio.
---

# Roblox Model Forge & Clickable Catalog Workflow

Use this workflow whenever creating, sourcing, assembling, or cataloging 3D models and `Tool`s in Roblox Studio.

## Route Selection

Choose the right route (or combine them) based on the user's request:

1. **Need fast curated options / recommendations?** -> Use **Route 1 (Creator Store Search & Audit)**.
2. **Need an organic/sculpted 3D mesh or custom PBR surface?** -> Use **Route 2 (Native Cube 3D Generation)**.
3. **Need exact gameplay sockets, articulated parts, `Tool` grips, or custom machines (e.g., Giant Tree with breakable branch sockets, Shredder Machine, Holographic Pads, custom Chainsaw)?** -> Use **Route 3 (Procedural Luau Builder)**.
4. **Always finish by registering the asset** -> Use **Route 4 (Clickable Studio & Cloud Catalog)**.

---

## Route 1 — Creator Store Search & Security Audit

1. Discover the open Studio session via `list_roblox_studios` and inspect `get_studio_state`.
2. Search the Creator Store using `search_asset` (specify clean keywords like `"chainsaw"`, `"giant tree"`, `"axe"`, `"industrial shredder"`).
3. Present top candidates clearly to the user when recommending (include asset name, Creator, Asset ID, and suitability).
4. Before keeping an inserted asset (`insert_asset`), **audit every descendant**:
   - Use `search_game_tree` on the inserted model to list all `Script`, `LocalScript`, `ModuleScript`, and `RemoteEvent` instances.
   - Read every script with `script_read`. Delete unexpected scripts or `require(numericId)` backdoors immediately.
   - Normalize `PrimaryPart`, `Anchored`/`CanCollide` flags, `WeldConstraint`s (avoid legacy `Weld` if unanchored `Tool`), and scale (~5 studs player height reference).

---

## Route 2 — Native 3D Generation (Cube 3D via Studio MCP)

When Studio MCP exposes native generation tools:
1. Call `generate_mesh`, `generate_procedural_model`, or `generate_material` with concise, descriptive prompts.
2. Always wait for completion via `wait_job_finished` before mutating or parenting the result.
3. Inspect the generated instance (`inspect_instance`) for:
   - Bounding box / scale relative to a 5-stud R15 character.
   - `CollisionFidelity` (prefer `Box` or `Hull` for gameplay props/tools; avoid unnecessary `PreciseConvexDecomposition` on heavy meshes).
   - **Asset Privacy check:** Newly created/generated assets on new accounts or groups can appear blank/invisible due to Restricted permissions. Check `get_console_output` for permission/grant errors and remind the user to grant access in Creator Dashboard if needed.

---

## Route 3 — Procedural Luau Model & `Tool` Builder

Use `execute_luau` with `datamodel_type = "Edit"`. Always wrap scene edits in `ChangeHistoryService` so the user can Undo (`Ctrl+Z`) cleanly in a single step:

```lua
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local recording = ChangeHistoryService:TryBeginRecording("BuildProceduralModel")
local ok, err = pcall(function()
	-- Build model here
end)
if recording then
	ChangeHistoryService:FinishRecording(
		recording,
		if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel
	)
end
assert(ok, err)
```

### Standard for `Tool` Models (Weapons / Harvesting Tools)
Every `Tool` placed in the catalog MUST obey:
- Root class: `Tool` with `RequiresHandle = true`, `CanBeDropped = false`.
- Primary grip part named `Handle` (`BasePart`, `Anchored = false`, `CanCollide = false`, `Massless = true`).
- Set `Tool.Grip` CFrame thoughtfully so the tool aligns naturally in an R15 right hand (blade/barrel pointing forward `-Z`, handle vertical/angled).
- All visual sub-parts (`Blade`, `EngineBody`, `ChainBar`, `Trigger`, `EmitterTip`, etc.):
  - `Anchored = false`, `CanCollide = false`, `Massless = true`
  - Welded directly to `Handle` via `WeldConstraint` (`Part0 = Handle`, `Part1 = subPart`, parented under `subPart`).
- Attach `Attributes` on the `Tool` root: `ToolId` (string), `Tier` (number), `Archetype` (string).
- Optional VFX/SFX children placed inside dedicated attachments (e.g., `TipAttachment` with `ParticleEmitter`, `PointLight`, `Beam`, or `Sound`) for laser beams, chainsaw sparks, or bomb fuses.

### Standard for World / Arena Models (Trees, Machines, Pads)
- Root class: `Model` with an explicit `PrimaryPart` at the base/pivot (`Anchored = true`).
- Use `CollectionService:AddTag(model, ...)` and `SetAttribute(...)` for behavior hooks instead of embedding scripts inside geometry.
- **Modular Giant Tree pattern:**
  - Base trunk segments anchored (`PrimaryPart` at ground level `Y = 0` relative to pivot).
  - Named attachment/socket points or child folder `Branches` where each branch is its own `Model` with `BranchId`, `Tier`, `HeightNorm`, `HP`, `MaxHP`, and `Value` attributes so gameplay scripts can detach/fall individual branches cleanly.
- **Scale Guidelines:**
  - R15 Player ~`5` studs tall.
  - Lobby stand / counter ~`3.5–4` studs high.
  - Handheld tools ~`2–5` studs long (except heavy 2-handed Chainsaw / Laser Cannon ~`4.5–6` studs).

---

## Route 4 — Saving to Clickable Roblox Studio Catalogs

Always save approved or newly forged models into a **clickable catalog** so the user can inspect, drag, duplicate, or reuse them easily:

### A. Project Catalog (Instant Access Inside Studio Explorer & Rojo)
1. Organize models under `ServerStorage/CatalogoModelos/`:
   - `Ferramentas/` (Mãos VFX, Faca, Facão, Machado, Machado Maior, Roçadeira, Motosserra, Motosserra Maior, Arma Laser, Bomba, TNT, Bomba Nuclear)
   - `Arvores/` (Árvore Gigante, variantes de Galhos)
   - `Maquinas/` (Triturador, Roleta, Stands de Loja)
   - `Lobby/` (Pads Holográficos)
   - `Cosmeticos/` (Chapéus, Auras, Trilhas)
2. To make models persistent across Rojo rebuilds and tracked in Git:
   - Export XML backups into `assets/catalog/<Categoria>/<Nome>.rbxmx` (via Studio right-click **Save to File...** -> `.rbxmx` or via Rojo `.model.json`).
   - Rojo automatically syncs `assets/catalog/` into `ServerStorage/CatalogoModelos`.

### B. Cloud Catalog (`Toolbox -> Inventory -> My Models`)
To make a model appear directly inside Roblox Studio's **Toolbox → Inventory → My Models** so the user can click and insert it into **any** future game:
1. **Via Studio UI (Zero extra permissions, 1 click):**
   - Select the newly built model for the user via `execute_luau`:
     ```lua
     game:GetService("Selection"):Set({ targetModel })
     ```
   - Tell the user: *"O modelo está selecionado no Explorer: clique com o botão direito nele → **Save to Roblox...** (ou **Publish to Roblox**) para salvá-lo em **Toolbox → Inventory → My Models**."*
2. **Via `open_cloud_invoke` (Automated Cloud Upload):**
   - Only when the user has enabled **Publish & manage assets** in Studio **MCP Permissions** (`asset:read`, `asset:write`).
   - Export/upload via the Open Cloud Assets workflow (`roblox-open-cloud`) and report the returned `AssetId` so it can be inserted anytime via `InsertService` or Toolbox.

## Verification Checklist

- [ ] No unexpected `Script`/`LocalScript` hidden inside imported Creator Store models.
- [ ] `PrimaryPart` set on every `Model`; `Handle` + `WeldConstraint` + `Massless = true` on every `Tool`.
- [ ] Visual proportions inspected via `screen_capture` or bounding box printout in `Edit` mode.
- [ ] Saved under `ServerStorage/CatalogoModelos/<Categoria>/` and selected in Explorer (or uploaded) for 1-click Toolbox saving.
