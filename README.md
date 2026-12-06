# InfinityUI

Liquid-glass Roblox UI library for **Infinity Hub**.

Based on [FishyUI](https://github.com/WithKevinDev/infinityUI5) (MIT) by Fishy Studios — Obsidian-compatible API.

## Load

```lua
local repo = "https://raw.githubusercontent.com/WithKevinDev/infinityUI5/main/"

local Library      = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager  = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()
```

## Quick start

```lua
local Window = Library:CreateWindow({
    Title = "Infinity Hub",
    Brand = "dsc.gg/infinityhubb",
    Footer = "v1.0",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Center = true,
})

local Main = Window:AddTab("Main", "box", "Core")
local Box = Main:AddLeftGroupbox("Features")

Box:AddToggle("Example", {
    Text = "Example toggle",
    Default = false,
    Callback = function(v) end,
})

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
ThemeManager:SetFolder("InfinityHub")
SaveManager:SetFolder("InfinityHub/Config")
```

## Structure

- `Library.lua` — main UI
- `addons/ThemeManager.lua` — themes
- `addons/SaveManager.lua` — configs
- `src/` — source (rebuild with `tools/build.sh`)
- `examples/demo.lua` — demo

## Credits

- Fishy Studios — original FishyUI
- Obsidian API — deividcomsono/Obsidian
- Infinity Hub — branding & distribution
