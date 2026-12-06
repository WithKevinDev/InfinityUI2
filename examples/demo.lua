-- infinity hub - infinityUI demo
-- https://dsc.gg/infinityhubb

local repo = "https://raw.githubusercontent.com/WithKevinDev/infinityUI5/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Window = Library:CreateWindow({
	Title = "Infinity Hub",
	Brand = "dsc.gg/infinityhubb",
	Footer = "Demo",
	ToggleKeybind = Enum.KeyCode.RightControl,
	Center = true,
	AutoShow = true,
	ShowCustomCursor = false,
	ThemeSelect = false,
	DefaultHubTabs = true,
})

local Main = Window:AddTab("Main", "box", "Demo features")
local Left = Main:AddLeftGroupbox("Example")
Left:AddLabel("About + Dashboard are automatic.")
Left:AddToggle("DemoToggle", {
	Text = "Example toggle",
	Default = false,
	Callback = function(v)
		Library:Notify({
			Title = "Infinity Hub",
			Description = "Toggle: " .. tostring(v),
			Time = 2,
		})
	end,
})
Left:AddSlider("DemoSlider", {
	Text = "Example slider",
	Default = 50,
	Min = 0,
	Max = 100,
	Rounding = 0,
	Callback = function(v) end,
})

local Right = Main:AddRightGroupbox("Actions")
Right:AddButton("Notify test", function()
	Library:Notify({
		Title = "Infinity Hub",
		Description = "Demo loaded",
		Time = 3,
	})
end)
Right:AddButton("Copy Discord", function()
	pcall(function()
		setclipboard("https://dsc.gg/infinityhubb")
	end)
	Library:Notify({ Title = "Discord", Description = "Copied", Time = 2 })
end)

local Settings = Window:AddTab("Settings", "settings", "Theme & config")
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
ThemeManager:SetFolder("InfinityHub")
SaveManager:SetFolder("InfinityHub/Demo")
ThemeManager:ApplyToTab(Settings)
SaveManager:BuildConfigSection(Settings)
pcall(function()
	SaveManager:LoadAutoloadConfig()
end)

Library:Notify({
	Title = "Infinity Hub",
	Description = "Demo ready — check About & Dashboard",
	Time = 4,
})
print("[Infinity Hub] InfinityUI demo loaded")
