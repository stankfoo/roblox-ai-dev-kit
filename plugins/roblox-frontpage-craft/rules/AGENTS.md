# Roblox Front-Page Craft Rules

Apply these standards whenever creating, polishing, or reviewing a Roblox game experience (UI, 3D visuals, lighting, VFX, audio, or project setup).

## 1. Escape the Default Plastic Look
- Never ship raw, untextured primitive blocks with flat default Studio lighting.
- Set `Lighting.Technology = Enum.LightingTechnology.Future` (unless an explicit stylized low-end target requires `ShadowMap`), enable `GlobalShadows = true`, and tune `EnvironmentDiffuseScale` and `EnvironmentSpecularScale`.
- Always configure an `Atmosphere` instance for depth separation between foreground and background, plus calibrated post-processing (`ColorCorrectionEffect`, subtle `BloomEffect`, and `SunRaysEffect` or `DepthOfFieldEffect` where appropriate).
- Use `SurfaceAppearance` (4-map PBR: `ColorMap`, `NormalMap`, `RoughnessMap`, `MetalnessMap`) or custom beveled Blender meshes (`.fbx`/`.glTF` via 3D Importer) for hero props, tools, and landmarks.
- Keep environment palettes controlled/grounded so characters, pickups, auras, hazards, and interactive landmarks pop immediately.

## 2. Front-Page UI Craft
- Design with clear visual hierarchy, consistent color tokens (2–3 primary colors + high-contrast text/stroke), generous padding, and **9-slice** borders for scalable frames.
- Prefer reactive/declarative UI patterns (**Fusion**, **Vide**, **React-Lua** + Charm/Reflex, or clean state-driven Luau UI modules) over scattered imperative mutations.
- Give every interactive button tactile feedback: subtle spring/tween scale on hover and press, clean open/close modal transitions, and responsive click/hover SFX.
- Enforce cross-device responsiveness (`Scale` sizing/positioning, `UIAspectRatioConstraint`, `UISizeConstraint`, `UITextSizeConstraint`, safe-area insets, and comfortable touch/gamepad targets).
- Rapid AI prototyping tools (e.g., ForgeGUI) and layout helpers (e.g., UIForge) are great for drafts, but final UI must match one cohesive design system and clean code hierarchy.

## 3. Game Feel & Kinetic "Juice"
- Layer combat, chopping, pickup, and reward effects: combine **Flipbook** `ParticleEmitter` spritesheets, **Mesh VFX** (expanding rings, slashes, domes tweened smoothly), `Beam`/`Trail` arcs, micro hitstop (`0.03s–0.06s`), and damped camera shake.
- Use Roblox's modern **Audio API** (`AudioPlayer`, `AudioEmitter`, `AudioFader`) when building spatial/layered audio, randomizing `PlaybackSpeed` slightly (`0.95–1.05`) on repetitive actions to prevent ear fatigue.

## 4. Modern 2026 Pro Tooling & Team Collaboration
- Manage CLI tools with **Rokit** (`rokit.toml`), sync scripts from `src/` with **Rojo** (`default.project.json`) or **Script Sync**, validate with `stylua` + `selene`, and run headless checks/CI with **Lune** where applicable.
- Keep `src/` as the single source of truth in Git with atomic Conventional Commits; use **Team Create** for shared 3D scene work and **Roblox Studio MCP** for live closed-loop playtesting (`start_stop_play` → `get_console_output` → `screen_capture`).
