---
name: roblox-cinematic-lighting
description: Calibrate Front-Page Roblox Lighting (Future technology, Atmosphere depth, ColorCorrection grading, subtle Bloom, SunRays, DepthOfField) and cohesive color palette hierarchy for stylized or realistic worlds.
---

# Cinematic Roblox Lighting & Atmosphere

Use this skill whenever configuring `Lighting`, skyboxes, fog, day/night cycles, or fixing worlds that look washed out, overly plastic, or flat.

## 1. Core `Lighting` Configuration
Set the baseline properties on `game:GetService("Lighting")`:
- **`Technology`:** `Enum.LightingTechnology.Future` for real-time shadows and accurate PBR specular highlights (fall back to `ShadowMap` only if targeting ultra-low-end mobile budgets with heavy transparent geometry).
- **`GlobalShadows`:** `true`.
- **`Brightness`:** `2.0 – 3.2` for bright stylized daylight; `1.0 – 1.8` for moody/golden-hour/night scenes.
- **`Ambient` & `OutdoorAmbient`:** Avoid pure black `(0,0,0)` or muddy grey. Tint shadows subtly (cool slate blue `Color3.fromRGB(45, 58, 82)` for warm sunlit worlds; warm plum/indigo for twilight) to create rich contrast between lit and shadowed faces.
- **`EnvironmentDiffuseScale` / `EnvironmentSpecularScale`:** Set to `0.6 – 1.0` so `SurfaceAppearance` PBR metals and roughness maps actually reflect the skybox!
- **`ShadowSoftness`:** `0.15 – 0.35` (tighter crisp shadows feel sharper; softer values feel dreamy).

## 2. Depth Separation with `Atmosphere`
Never leave a map without `Atmosphere` inside `Lighting` — without atmospheric scattering, distant hills and trees look pasted onto a void:
- **`Density`:** `0.22 – 0.38` for open arenas/islands (enough to haze far edges softly without blinding the player).
- **`Offset`:** `0.15 – 0.35` (keeps nearby gameplay crisp while fading distant silhouettes).
- **`Color` & `Decay`:** Match sky horizon tones (warm cream/peach near golden hour, crisp sky-cyan at noon, deep teal/violet at dusk).
- **`Glare` & `Haze`:** Keep `Glare` subtle (`0.1 – 0.35`) and `Haze` around `1.2 – 2.5` for natural horizon glow.

## 3. Post-Processing Stack (`Lighting` Children)
Layer lightweight effects cleanly (name them consistently so scripts can tween between Lobby / Match / Cutscene presets):
1. **`ColorCorrectionEffect`:**
   - `Contrast`: `0.06 – 0.14` (instant crispness).
   - `Saturation`: `0.08 – 0.22` for stylized/simulator vibrancy; `-0.05 – 0.05` for gritty realism.
   - `TintColor`: gentle warm `RGB(255, 248, 240)` or cool `RGB(238, 245, 255)` — never extreme neon tints that ruin UI readability.
2. **`BloomEffect`:**
   - Keep `Threshold >= 1.1` (around `1.2 – 1.8`) so white UI/clouds don't blow out, and only `Neon` materials / emissive VFX glow cleanly (`Intensity = 0.3 – 0.65`, `Size = 18 – 28`).
3. **`SunRaysEffect`:**
   - Subtle `Intensity = 0.04 – 0.10`, `Spread = 0.5 – 0.85`.
4. **`DepthOfFieldEffect`:**
   - Keep disabled or `FarIntensity = 0` during fast action gameplay; enable smoothly via tween during lobby shop zoom-ins, crate openings, or cutscenes.

## 4. Palette Discipline (Visual Hierarchy)
- Keep ground, walls, and background terrain slightly lower in saturation/contrast.
- Reserve high saturation + `Neon`/emissive accents + `Highlight` outlines for **interactive targets, drops, pads, hazards, and player cosmetics**.
- Verify lighting changes via `screen_capture` at spawn, mid-ground, and facing toward/away from the sun (`ClockTime`, `GeographicLatitude`).
