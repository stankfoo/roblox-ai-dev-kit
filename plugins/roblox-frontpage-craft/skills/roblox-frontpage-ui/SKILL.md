---
name: roblox-frontpage-ui
description: Craft Front-Page Roblox UI/UX using Figma-style design tokens, 9-slice scaling, reactive Luau frameworks (Fusion, Vide, React-Lua + Charm/Reflex), spring micro-interactions, click/hover SFX, and cross-device layout safety. Also clarifies when to use AI UI tools like ForgeGUI or layout plugins like UIForge.
---

# Front-Page Roblox UI & UX

Use this skill when designing, refactoring, or auditing Roblox interfaces (`ScreenGui`, HUDs, shops, inventories, modals, tooltips) so they look crisp and feel tactile across phone, tablet, desktop, and console.

## 1. Design System Before Code (Figma-First Discipline)
Top studios design UI tokens before touching `ScreenGui`:
- **Color Tokens:** Pick 1 dark/light surface palette, 1 primary action accent, 1 reward/gold accent, and 1 danger/warning color. Avoid random saturated rainbow boxes.
- **Typography Hierarchy:** Use max 2 font families (e.g., `GothamSSm` / `FredokaOne` / `Montserrat` bold for headers/numbers, clean semi-bold/medium for labels), with `UITextSizeConstraint` (`MinTextSize >= 10`, `MaxTextSize` capped) and high-contrast `UIStroke` (thickness `1.5–3`, dark outer stroke).
- **9-Slice Frames:** For custom rounded/beveled panels and glossy buttons exported from Figma/Illustrator, configure `ImageLabel.ScaleType = Enum.ScaleType.Slice`, `SliceCenter`, and `SliceScale` so corners never stretch or pixelate on wide vs. tall screens.
- **Spacing & Padding:** Always pair `UIListLayout` / `UIGridLayout` with `UIPadding` (e.g. `0.03–0.06` scale or consistent pixel offsets inside constrained containers) so text never touches borders.

## 2. Where ForgeGUI & UIForge Fit
- **ForgeGUI (AI GUI/Icon Generator):** Useful for rapid visual prototyping, isolated shop icons, or quick thumbnails. Never leave raw generated mockups unorganized in production — extract icons cleanly (no baked text inside icons), unify typography/padding in Luau, and bind real server-authoritative state.
- **UIForge (Studio Layout Plugin):** Useful when manually adjusting Studio `GuiObject` alignment/snapping visually inside Studio, similar to Figma frames. Keep final structural layouts reproducible in code or versioned templates.

## 3. Reactive UI Architecture in Luau
Avoid imperative spaghetti (`label.Text = ...` scattered across 10 scripts). Choose one pattern appropriate to project scale:
- **Fusion (by Elttob):** Lightweight, Luau-native reactive state (`Value`, `Computed`, `Observer`, `Spring`). Ideal for smooth spring animations and solo/small-team Front-Page games.
- **Vide:** Minimalist, ultra-fast fine-grained reactive UI library in Luau with low memory overhead.
- **React-Lua (`jsdotlua/react` + `Charm` or `Reflex`):** Component-driven React architecture best for large teams, complex inventories, grids, and cross-platform controller focus management.
- **Lightweight Modular Luau (zero-dep projects):** Centralize state in one client `UIState` store with signals/callbacks and build reusable component factory functions (`MakeButton`, `MakeCard`, `MakeModal`) so no styling logic is duplicated.

## 4. Tactile Micro-Interactions ("UI Juice")
Every interactive element (`GuiButton`) should respond immediately:
- **Hover & Press Tween/Spring:**
  - Hover: scale from `1.0` → `1.05` (`0.12s`, `Enum.EasingStyle.Back`, `Out`) + slight brightness lift.
  - Press (`MouseButton1Down` / `Activated`): quick dip `1.05` → `0.94` (`0.06s`) then spring back to `1.02`–`1.0`.
- **Modal Transitions:** Animate backdrop `BackgroundTransparency` (`1` → `0.35`) while scaling the modal container from `0.88` → `1.0` (`EasingStyle.Back`, `EasingDirection.Out`, `0.22s`). Always wrap scale animations with a `UIScale` child so `AnchorPoint = Vector2.new(0.5, 0.5)` expands cleanly from center without breaking `UIListLayout`!
- **Audio Feedback:** Play subtle UI click/hover sounds via `SoundService` / `AudioPlayer` with slight pitch variation (`0.97–1.03`).

## 5. Responsive Cross-Device Guardrails
- Position and size root containers with **Scale** (`UDim2.fromScale(...)`) and `AnchorPoint`, keeping `ScreenGui.IgnoreGuiInset = true` only when handling safe areas intentionally (or `ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets`).
- Attach `UIAspectRatioConstraint` on icons, cards, circular buttons, and square tiles so mobile portrait/landscape screens never squash icons.
- Minimum touch target size on mobile: ensure interactive buttons compute to at least ~`44×44 px` (`UISizeConstraint.MinSize = Vector2.new(44, 44)`).
- Test at phone resolution (`375×812` / Studio Device Emulator) and 1080p desktop via `screen_capture` before finishing.
