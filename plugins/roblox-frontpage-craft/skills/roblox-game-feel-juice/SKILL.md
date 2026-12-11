---
name: roblox-game-feel-juice
description: Add Front-Page kinetic game feel ("juice") in Roblox using layered Flipbook particles, Mesh VFX rings/slashes, Beams/Trails, modern Audio API SFX with pitch randomization, hitstop, damped camera shake, and anticipation/follow-through animations.
---

# Game Feel, VFX & Kinetic Juice

Use this skill when making combat, chopping, explosions, item pickups, upgrades, or UI transitions feel punchy, responsive, and rewarding instead of flat or static.

## 1. Layered VFX (Never Use 1 Generic Emitter)
A single default `ParticleEmitter` looks amateur. Stack 3 complementary layers on client-side VFX:
1. **Flipbook Spritesheets (`ParticleEmitter.FlipbookLayout`):**
   - Use animated flipbooks (`Grid2x2`, `Grid4x4`, `Grid8x8`) for smoke puffs, fire bursts, electrical arcs, and cartoon slashes (`FlipbookFramerate`, `Brightness >= 2` for crisp `Neon`/emissive pop).
2. **Mesh VFX (Geometric Impact Shapes):**
   - Clone pre-built translucent `MeshPart` / `SpecialMesh` shapes (expanding torus shockwave ring, crescent slash arc, dome flash) and tween `Size`, `CFrame` rotation, and `Transparency` (`0.15 → 1` over `0.18–0.35s` with `EasingStyle.Quad` `Out`).
   - Always set `Anchored = true`, `CanCollide = false`, `CanQuery = false`, `CastShadow = false`, and clean up via `Debris` or object pooling!
3. **`Beam` & `Trail` Motion Arcs:**
   - Attach dual `Attachment` points along blades/tools (`Trail.Enabled` toggled strictly during swing active frames) and `Beam` shock-lines for lasers, dashes, and zip-lines.

## 2. Layered Sound Design (Modern Audio API)
Every player action needs clear audio confirmation:
- **Prefer Roblox Audio API (`AudioPlayer`, `AudioEmitter`, `AudioListener`, `AudioDeviceOutput`, `Wire`):** Routes spatial 3D SFX cleanly through `AudioFader` / `AudioCompressor` / `AudioEqualizer` without clipping when multiple players act at once.
- **Pitch Randomization:** Slightly randomize `PlaybackSpeed` (`math.random(95, 105) / 100`) on repeated swings, footsteps, wood hits, and coin pickups so loops never sound robotic.
- **Layer Impact Sounds:** Combine a sharp transient ("crack"/"slice") + low-end punch ("thump") on heavy hits, finishers, or explosions.

## 3. Kinetic Feedback & Timing
- **Micro Hitstop / Freeze-Frame (Local Visual Punch):** Brief `0.03s–0.06s` pause or slow-down on local weapon animation/hit VFX on critical strikes (never stall authoritative server physics!).
- **Damped Camera Shake:** Offset `Camera.CFrame` inside `RunService:BindToRenderStep` using decaying Perlin/simplex noise or damped sine waves (`intensity * math.exp(-decay * t)`), scaled down cleanly if the player disables shake or is in third-person.
- **Squash, Stretch & Recoil:** Pop target scale briefly (`1.0 → 1.08 → 1.0`) or flash a short white/gold `Highlight` (`FillTransparency` tweened `0.35 → 1` in `0.14s`) when a branch, crate, or enemy takes damage.
- **Animation Curves:** Use anticipation (wind-up) and follow-through (overshoot + settle) in `KeyframeSequence` / Moon Animator / Blender rigs rather than linear `CFrame` interpolation.
