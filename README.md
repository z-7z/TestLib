# TestLib (Lunor UI Library)

[![Version](https://img.shields.io/badge/version-3.11.0-7C3AED?style=flat-square)](https://github.com/z-7z/TestLib)
[![License: MIT](https://img.shields.io/badge/license-MIT-22C55E?style=flat-square)](./LICENSE)
[![Language: Luau](https://img.shields.io/badge/language-Luau-00A2FF?style=flat-square)](https://luau.org/)
[![Assets: Zero Images](https://img.shields.io/badge/external%20images-0%20(pure%20Instance)-111111?style=flat-square)](#highlights)

A modern, open-source **pure-OLED-black (`R == G == B`)** Roblox Luau UI library designed for both **PC and mobile**, built entirely out of native Roblox UI instances — **zero external image assets**, **zero dependencies**, single-file deployable via `Bundle.lua` or modular in Roblox Studio.

> مكتبة واجهات **Luau / Roblox** مفتوحة المصدر بترخيص **MIT** — تصميم أسود OLED نقي بدون أي صور خارجية، تدعم الجوال والكمبيوتر، وتشمل واجهة **Daily Streak** متوهجة عائمة، **4 ستايلات إخفاء/تصغير**، نظام **Key System** مدمج، لوحة أوامر `Ctrl+K`، وأكثر من **20 عنصر تحكم** و**95 أيقونة متجهة**.

---

## Highlights

- **Pure Neutral OLED Black Surfaces (`R == G == B`):** Sculpted obsidian-glass cards, metallic bevel strokes, and top specular highlights without muddy colored background washes.
- **100% Pure-Instance Graphics:** **95** built-in 20×20 vector icons (`Icons.lua`), volumetric layered fire (`Streak.lua`), **10** charts (`Charts.lua`), and **20** card elements (`Elements.lua`) rendered purely with Roblox `Frame` / `UICorner` / `UIGradient` / `UIStroke` instances.
- **4 Redesigned Floating Hide / Minimize Dock Styles:**
  - `island` *(default)* — Dynamic Island top-center dock with live active-toggle counter, clickable daily streak flame chip, quick `Ctrl+K` search button, and expand trigger.
  - `orb` — Compact `52×52` floating crystal OLED orb with corner toggle badge (ideal for mobile).
  - `pill` — Sleek beveled pill with dynamic hotkey chip (`RShift`).
  - `notch` — Ultra-slim `28px` top-edge handle bar.
  - Includes smooth touch/mouse drag (`6px` tap threshold) + optional **magnetic edge snap** (`FloatingSnap`).
- **Floating Daily Streak Overlay (`Library.Streak`):** Pops up automatically **once per day** directly over gameplay (no app/phone frame), featuring a silky 3-layer animated volumetric flame, feathered radial glow, rotating sunburst rays, rising embers, shockwave bursts, count-up numeral (`Previous → Streak`), real Gregorian week calendar (`M–S`), **5 themes** (`fire`, `violet`, `cyan`, `emerald`, `gold`), and automatic file/memory persistence.
- **Built-in Floating Key System (`Library:PromptKey`):** Supports static key, key list, or custom `Validate(input)` callback, `Get Key` auto-copy button, max attempts, invalid-key shake animation, and automatic local key caching.
- **Developer-First Architecture:** Reactive `Flags`, `ConfigManager` + `RegisterConfigUI`, `Ctrl+K` Command Palette (`AddCommand`), draggable `Watermark`, `KeybindList`, and `StatusBar` HUDs, `AddLoop` / `BindToggleLoop` / `AddConnection`, singleton re-execute guard, universal `DependsOn` / `SetDisabled` / `SetTooltip`, and built-in UI sound presets.

---

## Quick Start

### Run the Full Demo (`Example.client.lua`)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Example.client.lua"))()
```

### Load the Library in Your Own Script (`Bundle.lua`)

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua"))()

local Window = Library:CreateWindow({
	Title = "My Hub",
	ToggleKey = Enum.KeyCode.RightShift,
	FloatingStyle = "island", -- "island" | "orb" | "pill" | "notch"
	FloatingSnap = true,
	Sounds = true,
	SoundPreset = "Modern",
	DailyStreak = {
		Key = "my_hub_daily_streak",
		OnlyOncePerDay = true,
		HideWindowUntilContinue = true,
		Theme = "fire", -- "fire" | "violet" | "cyan" | "emerald" | "gold"
		BackdropTransparency = 0.86, -- 1 = 100% transparent over gameplay
	},
})

local MainNav = Window:AddNav({ Id = "main", Icon = "home", Title = "Main" })
local HomeTab = MainNav:AddTab({ Id = "overview", Name = "Overview", Icon = "grid" })
local Section = HomeTab:AddSection({ Title = "Controls", Icon = "sliders" })

Section:AddStatusBadge({
	Name = "Executor",
	Status = Library:GetExecutorName(),
	Tone = "green",
})

local AutoToggle = Section:AddToggle({
	Name = "Auto Farm",
	Flag = "AutoFarm",
	Default = false,
	Callback = function(state)
		print("Auto Farm:", state)
	end,
})

Section:AddSlider({
	Name = "Walk Speed",
	Flag = "WalkSpeed",
	Min = 16,
	Max = 120,
	Default = 24,
	DependsOn = { Flag = "AutoFarm", Value = true },
})

Section:AddCheckbox({
	Name = "Safe Mode",
	Flag = "SafeMode",
	Default = true,
})

Window:BindToggleLoop(AutoToggle, 0.5, function()
	-- Runs every 0.5s while AutoFarm is enabled; cleaned up automatically on Unload()
end)
```

### Roblox Studio Setup

Place `Library.lua` as a `ModuleScript` named `Library` inside `ReplicatedStorage`, and add `Theme`, `Util`, `Icons`, `TabsBar`, `Elements`, `Charts`, `Widgets`, and `Streak` as child `ModuleScript`s:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Library = require(ReplicatedStorage:WaitForChild("Library"))
```

---

## Core API Overview

### Library-Level APIs
- `Library:CreateWindow(config)` / `Library:CreateTabsBar(config)` / `Library:DestroyAll()`
- `Library:ShowStreak(cfg)` / `GetStreakInfo(key, folder)` / `RecordDailyStreak(key, folder)` / `ResetStreak(key, folder)`
- `Library:PromptKey(cfg)` / `ClearSavedKey(id, folder)`
- `Library:CopyToClipboard(text)` / `Library:GetExecutorName()`

### Window-Level APIs
- **Visibility & Dock:** `SetVisible(bool, instant)`, `IsVisible()`, `Toggle()`, `SetFloatingButton(mode)`, `SetFloatingStyle("island"|"orb"|"pill"|"notch")`, `GetFloatingStyle()`, `SetFloatingSnap(bool)`, `SetFloatingBadge(textOrNil)`, `SetFloatingIcon(icon)`, `SetHideKeyHint(bool)`, `SetToggleKey(keyCode)`, `GetToggleKey()`, `GetActiveToggleCount()`, `OnVisibilityChanged(cb)`
- **Layout & Theme:** `SetScale(mult, instant)`, `GetScale()`, `Center(instant)`, `SetTitle(title, subtitle)`, `SetAccentColor(color)`, `GetAccentColor()`, `SelectNav(id)`, `SelectTab(id)`, `GetTab(id)`, `GetActiveTab()`, `OnTabChanged(cb)`, `ToggleSidebar()`, `SetSidebarOpen(bool)`
- **Overlays & Modals:** `Notify(cfg)`, `Dialog(cfg)`, `Confirm(cfg)`, `Prompt(cfg)`, `Lock(reason, icon)`, `Unlock()`, `IsLocked()`, `ShowStreak(cfg)`, `GetStreakInfo(folder)`, `AddCommand(cfg)`, `OpenCommandPalette(query)`, `ToggleCommandPalette()`, `CloseCommandPalette()`
- **HUDs:** `CreateWatermark(cfg)`, `CreateKeybindList(cfg)`, `CreateStatusBar(cfg)`
- **Flags, Config & Lifecycle:** `GetFlag(flag)`, `SetFlag(flag, val, silent)`, `OnFlagChanged(flag, cb)`, `GetConfig()`, `SetConfig(data, silent)`, `ResetConfig(silent)`, `SaveConfig()`, `LoadConfig(json, silent)`, `CreateConfigManager(folder)`, `RegisterConfigUI(section, cfg)`, `AddLoop(name, interval, cb)`, `BindToggleLoop(toggleOrFlag, interval, cb)`, `AddConnection(conn)`, `Unload()`, `Destroy()`
- **Audio:** `SetSoundsEnabled(bool)`, `IsSoundsEnabled()`, `SetSoundVolume(vol)`, `GetSoundVolume()`, `SetSoundPreset(name)`, `SetSounds(overrides)`, `PlaySound(name, pitch)`

### Section Elements (`Elements.lua` — 20 controls + live `AddPlayerDropdown`)
`Button` · `Toggle` · `Checkbox` · `StatusBadge` · `Label` · `Paragraph` · `Divider` · `Slider` · `RangeSlider` · `Stepper` · `Dropdown` · `PlayerDropdown` · `TagPicker` · `Input` · `CopyField` · `Keybind` · `ColorPicker` · `Segmented` · `Progress` · `MultiButton` · `Console`

> Every element supports `OnChanged(fn)`, `Reset(silent)`, `DependsOn`, `SetDisabled(bool)`, `IsDisabled()`, and `SetTooltip(text)`.

### Charts (`Charts.lua` — 10) & Widgets (`Widgets.lua` — 17)
- **Charts:** `BlueBar`, `GreenProgress`, `SegmentedBar`, `Donut`, `WaveLines`, `SteppedBars`, `Sparkline`, `DivergingBars`, `AreaLine`, `SegmentedDonut`
- **Widgets:** `HeroMetricCard`, `TabbedTable`, `CashflowCard`, `AreaChartCard`, `SegmentedDonutCard`, `SpotlightCard`, `TileDeckCard`, `BannerCard`, `BentoRow`, `StatRow`, `buildMiniChartCard`, `ChartRow`, `QuickActions`, `Table`, `DashboardGrid`, `CardStrip`, `CardGrid`

---

## Repository Structure

| File | Description |
|---|---|
| `Theme.lua` | Pure OLED carbon palette (`#040404`–`#3A3A3A`), fonts, radius, tween presets, sizes |
| `Util.lua` | Instance helpers, `Maid`, `Signal`, `Hover`, ripples, pulsing dots, `Util.Sound` engine |
| `Icons.lua` | 95 pure-Instance 20×20 vector icons + `Icons.Register` |
| `TabsBar.lua` | Collapsible/editable 2-column tabs bar (also usable standalone) |
| `Elements.lua` | 20 sculpted OLED card controls routed through shared `finish()` lifecycle |
| `Charts.lua` | 10 pure-Instance data visualization charts |
| `Widgets.lua` | 17 dashboard bento cards, tables, banners, and spotlight widgets |
| `Streak.lua` | Floating animated daily streak overlay with Gregorian persistence & 5 flame palettes |
| `Library.lua` | Main entry point (`Window`, `Tab`, `Section`, docks, HUDs, modals, key gate, palette) |
| `build_bundle.py` | Deterministic topological bundler generating `Bundle.lua` |
| `Bundle.lua` | Pre-built single-file bundle combining all 9 modules |
| `Example.client.lua` | Complete interactive demo showcasing all tabs, widgets, Streak GUI, and APIs |

---

## Building the Bundle

After editing any source module, regenerate and verify `Bundle.lua`:

```bash
python3 -B build_bundle.py
python3 -B build_bundle.py --check
```

---

## Contributing

Contributions, bug reports, and feature ideas are welcome! Please read [CONTRIBUTING.md](./CONTRIBUTING.md) before opening a pull request.

---

## License

This project is open-source and released under the **[MIT License](./LICENSE)** — Copyright © 2026 **z-7z**. You are free to use, copy, modify, merge, publish, distribute, sublicense, and sell copies of the software under the terms of the MIT License.
