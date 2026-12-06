# InfinityUI2

Liquid-glass Roblox UI library for **Infinity Hub**.

Based on FishyUI (MIT) by Fishy Studios — Obsidian-compatible API.

## Load

```lua
local repo = "https://raw.githubusercontent.com/WithKevinDev/infinityUI2/main/"

local Library      = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager  = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()
```

## Defaults

- Title brand subtitle: `dsc.gg/infinityhubb`
- `ShowCustomCursor = false` (no cursor picker)
- `DefaultHubTabs = true` → auto **About** + **Dashboard**
  - About: links (Discord, TikTok, ScriptBlox, RScripts) + supported games API
  - Dashboard: session, device, quick links

Disable hub tabs:

```lua
Library:CreateWindow({ Title = "Infinity Hub", DefaultHubTabs = false })
```

## Structure

- `Library.lua`
- `addons/ThemeManager.lua`
- `addons/SaveManager.lua`
- `src/` · `tools/` · `examples/`

## Credits

Fishy Studios (FishyUI) · Obsidian API · Infinity Hub
