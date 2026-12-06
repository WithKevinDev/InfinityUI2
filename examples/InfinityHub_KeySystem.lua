--[[
	Infinity Hub · Junkie UI Source (InfinityUI5)
	Blocks until SCRIPT_KEY is set. Saves key so AutoLoad works on rejoin.
	UI: https://github.com/WithKevinDev/infinityUI2
]]

getgenv().SCRIPT_KEY = nil

local repo = "https://raw.githubusercontent.com/WithKevinDev/infinityUI2/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()

local CONFIG = {
	Service = "Infinity Hub",
	Identifier = "1242911",
	Provider = "infinityhub",
	OneTimeKeys = false,
	Debug = true,

	Discord = "https://discord.gg/xXpzAymqr",
	GamesUrl = "https://infinityhub.itskevin.workers.dev/games",
	HubName = "Infinity Hub",
	Studio = "Infinity Hub",
	Version = "v1.0 2026",
	SaveFolder = "InfinityHub",
	SaveFile = "InfinityHub/key.txt",
	AutoLoad = true,
	Perks = "priority support  |  early access  |  giveaways",
}

local Junkie = loadstring(game:HttpGet("https://jnkie.com/sdk/library.lua"))()
Junkie.service = tostring(CONFIG.Service)
Junkie.identifier = tostring(CONFIG.Identifier)
Junkie.provider = tostring(CONFIG.Provider)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local Market = game:GetService("MarketplaceService")
local Analytics = game:GetService("RbxAnalyticsService")
local LP = Players.LocalPlayer

local done = false

local function clean(s)
	return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function dbg(...)
	if CONFIG.Debug then
		warn("[InfinityHub Key]", ...)
	end
end

local function ensureFolder()
	if not makefolder or not isfolder then
		return
	end
	pcall(function()
		if not isfolder(CONFIG.SaveFolder) then
			makefolder(CONFIG.SaveFolder)
		end
	end)
end

local function writeSaved(k)
	k = clean(k)
	if k == "" then
		return false
	end
	ensureFolder()
	if not writefile then
		dbg("writefile missing — key not saved")
		return false
	end
	local ok, err = pcall(writefile, CONFIG.SaveFile, k)
	if not ok then
		dbg("write failed:", err)
		return false
	end
	if isfile and readfile then
		local ok2, data = pcall(readfile, CONFIG.SaveFile)
		if ok2 and clean(data) == k then
			dbg("key saved OK ->", CONFIG.SaveFile)
			return true
		end
		dbg("save confirm mismatch")
		return false
	end
	return true
end

local function readSaved()
	ensureFolder()
	if not (isfile and readfile) then
		dbg("readfile/isfile missing")
		return nil
	end
	local ok, has = pcall(isfile, CONFIG.SaveFile)
	if not ok or not has then
		dbg("no saved key file")
		return nil
	end
	local ok2, data = pcall(readfile, CONFIG.SaveFile)
	if not ok2 then
		dbg("read failed:", data)
		return nil
	end
	local k = clean(data)
	if k == "" then
		return nil
	end
	dbg("loaded saved key (len=" .. #k .. ")")
	return k
end

local function clearSaved()
	if delfile and isfile then
		pcall(function()
			if isfile(CONFIG.SaveFile) then
				delfile(CONFIG.SaveFile)
			end
		end)
	end
end

local function friendlyError(raw)
	local s = tostring(raw or ""):upper()
	if s == "" then
		return "Key invalid"
	end
	if s:find("EXPIRED") then
		return "Key expired"
	end
	if s:find("DELETED") or s:find("REVOKED") or s:find("INVALIDATED") or s:find("BLACKLIST") or s:find("BANNED") then
		return "Key deleted"
	end
	if s:find("HWID") then
		return "Key is locked to another device"
	end
	if s:find("NOT_FOUND") or s:find("NOT FOUND") or s:find("INVALID") then
		return "Key invalid"
	end
	local t = (tostring(raw):gsub("_", " ")):lower()
	return t:sub(1, 1):upper() .. t:sub(2)
end

local function checkKey(k)
	k = clean(k)
	if k == "" then
		return false, "Please paste a key first."
	end
	if CONFIG.OneTimeKeys then
		return true
	end
	local ok, result = pcall(Junkie.check_key, k)
	if CONFIG.Debug then
		warn("[KeySystem] check_key ->", ok, result)
	end
	if not ok then
		return false, "Key check failed: " .. tostring(result)
	end
	if type(result) ~= "table" then
		return false, "Key check returned: " .. tostring(result)
	end
	if not result.valid then
		return false, friendlyError(result.error or result.message)
	end
	return true
end

local function notify(title, content, kind)
	pcall(function()
		Library:Notify({
			Title = title or "Infinity Hub",
			Description = tostring(content or ""),
			Time = 4,
		})
	end)
end

local function copy(text, title, content)
	local ok = pcall(function()
		setclipboard(tostring(text))
	end)
	notify(ok and title or "Couldn't copy", ok and content or ("Open manually: " .. tostring(text)))
end

local function executorName()
	local ok, name = pcall(function()
		return identifyexecutor and identifyexecutor()
	end)
	return (ok and name) and tostring(name) or "Unknown"
end

local function hwid()
	local id
	if gethwid then
		local ok, v = pcall(gethwid)
		if ok then
			id = tostring(v)
		end
	end
	if not id then
		local ok, v = pcall(function()
			return Analytics:GetClientId()
		end)
		id = ok and tostring(v) or "unavailable"
	end
	if #id > 18 then
		id = id:sub(1, 8) .. "..." .. id:sub(-6)
	end
	return id
end

local function gameName()
	local ok, info = pcall(function()
		return Market:GetProductInfo(game.PlaceId)
	end)
	return (ok and info and info.Name) or game.Name
end

local function pingText()
	local ok, v = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	return ok and (math.floor(v) .. " ms") or "-"
end

local function clock(sec)
	return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
end

local function finishWithKey(k)
	k = clean(k)
	local saved = writeSaved(k)
	getgenv().SCRIPT_KEY = k
	done = true
	dbg("finishWithKey saved=", saved, "SCRIPT_KEY set")
end

local saved = readSaved()
local savedOk = saved ~= nil and saved ~= ""

if CONFIG.AutoLoad and savedOk then
	dbg("AutoLoad trying saved key...")
	local ok, reason = checkKey(saved)
	if ok then
		dbg("AutoLoad success")
		finishWithKey(saved)
	else
		dbg("AutoLoad rejected:", reason)
	end
end

if not done then
	local Window = Library:CreateWindow({
		Title = CONFIG.Studio,
		Brand = "dsc.gg/infinityhubb",
		Footer = CONFIG.Version .. "  ·  " .. gameName(),
		ToggleKeybind = Enum.KeyCode.RightControl,
		Center = true,
		AutoShow = true,
		ShowCustomCursor = false,
		ThemeSelect = false,
		DefaultHubTabs = false,
		Blur = true,
	})

	local KeyTab = Window:AddTab("Key", "key", "Secure access")
	local SetTab = Window:AddTab("Settings", "settings", "Options")

	local Head = KeyTab:AddLeftGroupbox("Welcome")
	Head:AddLabel("Welcome to " .. CONFIG.Studio)
	Head:AddLabel(CONFIG.HubName .. " — one key, all features")
	Head:AddLabel(LP.DisplayName .. "  (@" .. LP.Name .. ")")

	local KeySec = KeyTab:AddRightGroupbox("Secure access")
	local typedKey = savedOk and saved or ""
	KeySec:AddInput({
		Text = "Key",
		Default = typedKey,
		Placeholder = "Paste your key here",
		Callback = function(t)
			typedKey = t
		end,
	})

	local Status = KeySec:AddLabel(
		savedOk and "Saved key found. Press Verify." or "Enter your key to continue."
	)

	local unlocked, busy = false, false

	local function setStatus(msg)
		pcall(function()
			Status:SetText(tostring(msg))
		end)
	end

	local function verify()
		if unlocked or busy then
			return
		end
		busy = true
		setStatus("Checking key...")
		local k = clean(typedKey)
		local ok, reason = checkKey(k)
		busy = false
		if ok then
			unlocked = true
			setStatus("Key verified. Saving...")
			local wrote = writeSaved(k)
			notify(
				"Success",
				wrote and "Key valid and saved." or "Key valid (save failed — executor may block writefile)."
			)
			task.wait(0.35)
			pcall(function()
				if Library.Unload then
					Library:Unload()
				end
			end)
			finishWithKey(k)
			return
		end
		setStatus(reason)
		notify("Key rejected", reason)
	end

	KeySec:AddButton("Get Key", function()
		copy(
			CONFIG.Discord,
			"Discord link copied",
			"Join the server, open the key link, complete the steps, then paste your key here."
		)
	end)
	KeySec:AddButton("Verify", function()
		verify()
	end)
	KeySec:AddButton("Supported Games", function()
		copy(CONFIG.GamesUrl, "Link copied", "Open it in your browser to see supported games.")
	end)

	local Info = KeyTab:AddLeftGroupbox("Session")
	Info:AddLabel("Executor: " .. executorName())
	Info:AddLabel("Device: " .. ((UIS.TouchEnabled and not UIS.KeyboardEnabled) and "Mobile" or "PC"))
	Info:AddLabel("Account age: " .. tostring(LP.AccountAge) .. " days")
	Info:AddLabel("HWID: " .. hwid())
	Info:AddLabel("Game: " .. gameName())
	local SessionRow = Info:AddLabel("Session: 00:00")
	local PingRow = Info:AddLabel("Ping: " .. pingText())

	local Prem = KeyTab:AddRightGroupbox("Premium")
	Prem:AddLabel("Unlock more of " .. CONFIG.HubName)
	Prem:AddLabel(CONFIG.Perks)
	Prem:AddButton("Copy Discord invite", function()
		copy(CONFIG.Discord, "Copied", CONFIG.Discord)
	end)

	local Acc = SetTab:AddLeftGroupbox("Account")
	Acc:AddButton("Forget saved key", function()
		clearSaved()
		notify("Done", "Saved key removed.")
	end)
	Acc:AddLabel("Save path: " .. CONFIG.SaveFile)

	local Look = SetTab:AddRightGroupbox("Info")
	Look:AddLabel("UI: InfinityUI5")
	Look:AddLabel("Repo: WithKevinDev/infinityUI2")
	Look:AddLabel("Press Right Control to hide")

	task.spawn(function()
		local t = 0
		while not done do
			task.wait(1)
			t += 1
			pcall(function()
				SessionRow:SetText("Session: " .. clock(t))
				PingRow:SetText("Ping: " .. pingText())
			end)
		end
	end)
end

while not getgenv().SCRIPT_KEY or getgenv().SCRIPT_KEY == "" do
	task.wait(0.1)
end

print("[Infinity Hub] Key accepted — handing off to Original Code")
