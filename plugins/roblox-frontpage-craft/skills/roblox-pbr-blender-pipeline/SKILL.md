---
name: roblox-pbr-blender-pipeline
description: Build high-quality 3D assets and escape the default Roblox plastic look using Blender beveled modeling, smooth vertex normals, 4-map PBR SurfaceAppearance textures, Roblox Cube 3D/4D generation, and blender-mcp workflows.
---

# PBR, Blender & AI 3D Pipeline for Roblox

Use this skill when building props, weapons/tools, environments, vehicles, or interactive 3D models so assets look cohesive, modern, and performant instead of blocky raw `Part` stacks.

## 1. Blender Modeling Standards for Roblox
Even stylized / low-poly Front-Page games model hero assets in Blender rather than primitive Studio cubes:
- **Bevel Every Catch-Light Edge:** Sharp 90° edges look flat and synthetic. Add small **bevels** (`Ctrl+B`, 1–2 segments) to catch specular highlights under `Future` lighting.
- **Smooth Shading & Weighted Normals:** Enable *Shade Auto Smooth* / *Weighted Normal* modifier where needed so rounded forms don't show harsh faceting.
- **Triangle Budget Targets:**
  - Hero weapon/tool/avatar accessory: `1,500 – 6,000` tris (cap `< 10,000` tris).
  - Repeated environment prop (trees, rocks, crates, lamps): `300 – 2,500` tris.
  - Complex centerpiece landmark/boss rig: `< 15,000 – 20,000` tris (split logical parts if interactive).
- **Clean Export & Import:**
  - Apply transforms (`Ctrl+A` → Scale & Rotation) and verify origin/pivot sits cleanly at the base or tool grip handle before exporting `.fbx` or `.glTF`.
  - Import via Roblox Studio **3D Importer** (`Asset Manager` / `Import 3D`), confirming scale (`1 Blender meter ≈ 3.57 studs`, or set import scale units cleanly) and `CollisionFidelity` (`Box` or `Hull` for fast physics, `Default` only when hollow concavity matters).

## 2. PBR Materials with `SurfaceAppearance`
Replace flat `Part.Material = Plastic` with `MeshPart` + `SurfaceAppearance` (Substance Painter, Quixel, or hand-painted stylized PBR):
1. **`ColorMap`:** Base albedo color without baked harsh shadows (keep values out of pure `0,0,0` black or `255,255,255` white so lighting works naturally).
2. **`NormalMap`:** OpenGL tangent-space normal map for wood grain, metal scratches, rivets, bark, and fabric seams without adding geometry.
3. **`RoughnessMap`:** Separates matte wood/stone (`0.75–0.95`) from polished edges/optics (`0.15–0.35`).
4. **`MetalnessMap`:** Binary or near-binary mask separating dielectric surfaces (`0`) from metallic blades/trim (`1`).
- Set `SurfaceAppearance.AlphaMode = Enum.AlphaMode.Opaque` when transparency isn't required (saves rendering cost).

## 3. AI 3D Generation Workflows (2026)
Combine native Roblox AI and external tools safely:
- **Roblox Cube 3D (`generate_mesh` / Studio Cube):** Native 3D foundation model trained on 3D topology. Great for fast stylized props, environmental scatter, and matching Studio scale.
- **Roblox 4D Generation (`GenerateModelAsync` & Schemas):** Generates **segmented, interactive** models (`CubePart` / structured `Model`) instead of static single blobs — ideal for vehicles, doors, chests, or runtime user-prompted objects when bound to schemas.
- **Blender + `blender-mcp`:** Let AI write procedural Blender Python (`bpy`) scripts to generate modular buildings, beveled trims, crystals, foliage clusters, and clean UV unwraps, then decimate/optimize and export to `.fbx`/`.glTF`.
- **External AI 3D (Meshy / Tripo):** Always route raw AI meshes through Blender first to **re-mesh/decimate**, fix non-manifold faces, bake clean PBR maps, and set a proper pivot before importing into Studio.

## 4. Asset Hygiene Checklist
- Never leave loose `Script` instances inside imported models (audit descendants after any Creator Store/external import).
- Anchor static map geometry (`Anchored = true`) and disable `CanCollide` / `CastShadow` on tiny decorative leaves, particles, or detail trims to preserve 60 FPS on mobile.
