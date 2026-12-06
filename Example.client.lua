local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local BUNDLE_URL = "https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua"

local function getClientHttpGet()
	local ok, fn = pcall(function()
		return game.HttpGet
	end)
	if ok and type(fn) == "function" then
		return fn
	end
	return nil
end

local function checkHttpAvailability()
	local isClientOk, isClient = pcall(RunService.IsClient, RunService)
	local isServerOk, isServer = pcall(RunService.IsServer, RunService)
	isClient = isClientOk and isClient == true or false
	isServer = isServerOk and isServer == true or false

	local httpGet = getClientHttpGet()

	local canReadEnabled, httpEnabled = pcall(function()
		return HttpService.HttpEnabled
	end)
	local httpServiceEnabled = canReadEnabled and httpEnabled == true

	if httpServiceEnabled or httpGet then
		return true, {
			isClient = isClient,
			isServer = isServer,
			httpServiceEnabled = httpServiceEnabled,
			httpGet = httpGet,
		}
	end

	if isClient and not isServer then
		return false,
			"HTTP requests are not available in this client context. "
				.. "Standard Roblox LocalScripts cannot call HttpService directly; "
				.. "enable HTTP requests on the server and proxy the download, "
				.. "or run in a client environment that provides game:HttpGet."
	end

	if canReadEnabled and httpEnabled == false then
		return false,
			"HTTP requests are disabled (HttpService.HttpEnabled is false). "
				.. "Enable 'Allow HTTP Requests' in Game Settings > Security."
	end

	return false, "HTTP requests are unavailable because HttpService could not be accessed."
end

local function fetchViaHttpService(url)
	local hasRequestAsync, requestAsyncFn = pcall(function()
		return HttpService.RequestAsync
	end)

	if hasRequestAsync and type(requestAsyncFn) == "function" then
		local ok, response = pcall(requestAsyncFn, HttpService, {
			Url = url,
			Method = "GET",
			Headers = {
				Accept = "text/plain",
			},
		})
		if not ok then
			return false, "network", "HttpService:RequestAsync failed: " .. tostring(response)
		end
		if type(response) ~= "table" then
			return false,
				"http",
				"HttpService:RequestAsync returned an invalid response (" .. typeof(response) .. ")"
		end
		local statusCode = tonumber(response.StatusCode)
		if not response.Success or not statusCode or statusCode < 200 or statusCode >= 300 then
			local statusText = response.StatusMessage and tostring(response.StatusMessage) or "Unknown Status"
			return false,
				"http",
				string.format("HTTP %s (%s) while fetching %s", tostring(response.StatusCode or "?"), statusText, url)
		end
		return true, "ok", response.Body
	end

	local hasGetAsync, getAsyncFn = pcall(function()
		return HttpService.GetAsync
	end)
	if hasGetAsync and type(getAsyncFn) == "function" then
		local ok, body = pcall(getAsyncFn, HttpService, url, true)
		if not ok then
			return false, "network", "HttpService:GetAsync failed: " .. tostring(body)
		end
		return true, "ok", body
	end

	return false, "unavailable", "HttpService provides neither RequestAsync nor GetAsync"
end

local function fetchViaHttpGet(httpGet, url)
	local ok, body = pcall(httpGet, game, url)
	if not ok then
		return false, "network", "game:HttpGet failed: " .. tostring(body)
	end
	return true, "ok", body
end

local function downloadBundle(url, env)
	local attempts = {}

	if env.isClient and not env.isServer then
		if env.httpGet then
			local ok, kind, result = fetchViaHttpGet(env.httpGet, url)
			if ok then
				return true, result
			end
			table.insert(attempts, result)
			if kind == "http" then
				return false, result
			end
		end
		if env.httpServiceEnabled then
			local ok, kind, result = fetchViaHttpService(url)
			if ok then
				return true, result
			end
			table.insert(attempts, result)
			if kind == "http" then
				return false, result
			end
		end
	else
		if env.httpServiceEnabled then
			local ok, kind, result = fetchViaHttpService(url)
			if ok then
				return true, result
			end
			table.insert(attempts, result)
			if kind == "http" then
				return false, result
			end
		end
		if env.httpGet then
			local ok, _, result = fetchViaHttpGet(env.httpGet, url)
			if ok then
				return true, result
			end
			table.insert(attempts, result)
		end
	end

	if #attempts == 0 then
		return false, "No supported HTTP transport is available."
	end

	return false, "Failed to download Bundle.lua (" .. table.concat(attempts, "; ") .. ")"
end

local function validateResponseBody(body, url)
	if type(body) ~= "string" then
		return false, "Invalid HTTP response body: expected string, got " .. typeof(body)
	end

	local trimmed = string.match(body, "^%s*(.-)%s*$")
	if trimmed == "" then
		return false, "HTTP response body is empty for " .. url
	end

	if trimmed == "404: Not Found" or string.match(trimmed, "^404:") then
		return false, "GitHub returned 404: Not Found for " .. url
	end

	if string.match(trimmed, "^[45]%d%d:") then
		return false, "GitHub returned an error response (" .. string.sub(trimmed, 1, 80) .. ") for " .. url
	end

	local lowerHead = string.lower(string.sub(trimmed, 1, 64))
	if string.find(lowerHead, "^<!doctype%s+html") or string.find(lowerHead, "^<html") then
		return false, "Expected Lua source code but received an HTML response from " .. url
	end

	return true, body
end

local function loadLibraryFromGitHub(url)
	if type(url) ~= "string" or url == "" then
		error("Bundle URL must be a non-empty string.", 0)
	end

	-- 1. Check that HTTP requests are available
	local httpOk, envOrErr = checkHttpAvailability()
	if not httpOk then
		error(envOrErr, 0)
	end

	-- 2. Download Bundle.lua from GitHub (handling network errors)
	local downloadOk, bodyOrErr = downloadBundle(url, envOrErr)
	if not downloadOk then
		error(bodyOrErr, 0)
	end

	-- 3. Check the HTTP response
	local validOk, sourceOrErr = validateResponseBody(bodyOrErr, url)
	if not validOk then
		error(sourceOrErr, 0)
	end

	-- 4. Compile and initialize the downloaded library
	local compiler = loadstring
	if type(compiler) ~= "function" then
		error(
			"loadstring is not available in this context. "
				.. "Enable ServerScriptService.LoadStringEnabled on the server, "
				.. "or run in an environment that provides loadstring.",
			0
		)
	end

	local callOk, chunk, compileErr = pcall(compiler, sourceOrErr, "@TestLib/Bundle.lua")
	if not callOk then
		error(
			"loadstring could not be called: "
				.. tostring(chunk)
				.. " (Ensure ServerScriptService.LoadStringEnabled is enabled if running in Roblox Studio.)",
			0
		)
	end

	if type(chunk) ~= "function" then
		error("Syntax error while compiling Bundle.lua: " .. tostring(compileErr or "unknown error"), 0)
	end

	local initOk, library = pcall(chunk)
	if not initOk then
		error("Runtime error while initializing Bundle.lua: " .. tostring(library), 0)
	end

	-- 5. Validate and return the Library API
	if type(library) ~= "table" or type(library.CreateWindow) ~= "function" then
		error("Bundle.lua did not return a valid Library API table (missing CreateWindow).", 0)
	end

	return library
end

-- Prefer a local ModuleScript in ReplicatedStorage (standard Roblox Studio setup),
-- and fall back to fetching the standalone Bundle.lua from GitHub.
local Library
local localModule = ReplicatedStorage:FindFirstChild("Library")
if localModule and localModule:IsA("ModuleScript") then
	Library = require(localModule)
else
	local loaded, result = pcall(loadLibraryFromGitHub, BUNDLE_URL)
	if not loaded then
		local errorMessage = string.format(
			"[TestLib] Failed to load library from %s\nReason: %s",
			BUNDLE_URL,
			tostring(result)
		)
		warn(errorMessage)
		error(errorMessage, 0)
	end
	Library = result
end

-- ============================================================================
-- Script Configuration (edit these fields once — Dashboard updates everywhere)
-- ============================================================================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local okMkt, MarketplaceService = pcall(function()
	return game:GetService("MarketplaceService")
end)
if not okMkt then
	MarketplaceService = nil
end
local okStats, StatsService = pcall(function()
	return game:GetService("Stats")
end)
if not okStats then
	StatsService = nil
end

local SCRIPT_META = {
	Name = "Lunor Hub",
	Version = "v" .. Library.Version,
	Build = "Stable",
	Status = "Online",
	Author = "z-7z",
	Community = "discord.gg/lunor",
	-- Replace these defaults or connect your own HTTPS counter endpoint below:
	-- CounterUrl = "https://your-api.example.com/stats",
	GlobalRuns = 148920,
	WeekRuns = 18450,
	TodayRuns = 1240,
}

local function formatNumber(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

local function formatDuration(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	if h > 0 then
		return string.format("%02d:%02d:%02d", h, m, s)
	end
	return string.format("%02d:%02d", m, s)
end

local function tryCopyClipboard(text, label)
	local copied = false
	if type(setclipboard) == "function" then
		copied = pcall(setclipboard, tostring(text))
	elseif type(toclipboard) == "function" then
		copied = pcall(toclipboard, tostring(text))
	end
	return copied, label
end

-- Live Roblox player, place & server metadata (100% safe standard reads)
local localPlayer = Players.LocalPlayer
local displayName = (localPlayer and localPlayer.DisplayName) or "Player"
local userName = (localPlayer and localPlayer.Name) or "player"
local userId = (localPlayer and localPlayer.UserId) or 0
local accountAge = 0
pcall(function()
	if localPlayer and localPlayer.AccountAge then
		accountAge = localPlayer.AccountAge
	end
end)

local placeId = 0
local gameId = 0
local jobId = "local-session"
pcall(function()
	if game.PlaceId and game.PlaceId ~= 0 then
		placeId = game.PlaceId
	end
	if game.GameId and game.GameId ~= 0 then
		gameId = game.GameId
	end
	if game.JobId and game.JobId ~= "" then
		jobId = game.JobId
	end
end)
local shortJobId = #jobId > 14 and (string.sub(jobId, 1, 8) .. "…" .. string.sub(jobId, -4)) or jobId

local deviceType = (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) and "Mobile Touch" or "Desktop PC"
local mapName = placeId > 0 and ("Place #" .. tostring(placeId)) or "Studio Experience"

local function getPlayerCountText()
	local count, maxP = 1, 24
	pcall(function()
		local list = Players.GetPlayers and Players:GetPlayers()
		if type(list) == "table" and #list > 0 then
			count = #list
		end
		if Players.MaxPlayers and Players.MaxPlayers > 0 then
			maxP = Players.MaxPlayers
		end
	end)
	return string.format("%d / %d", count, maxP), count, maxP
end

local function readPingMs()
	local ping = 42
	pcall(function()
		if StatsService and StatsService.Network then
			local item = StatsService.Network.ServerStatsItem["Data Ping"]
			if item and item.GetValue then
				ping = math.max(1, math.floor(item:GetValue() + 0.5))
			end
		end
	end)
	return ping
end

-- Local per-user execution counter (auto-increments if file storage is available)
local userRuns = 1
pcall(function()
	if type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function" then
		local path = "lunor_runs_" .. tostring(placeId) .. ".txt"
		if isfile(path) then
			userRuns = (tonumber(readfile(path)) or 0) + 1
		end
		writefile(path, tostring(userRuns))
	end
end)

local globalRuns = SCRIPT_META.GlobalRuns + 1
local todayRuns = SCRIPT_META.TodayRuns + 1
local weekRuns = SCRIPT_META.WeekRuns + 1
local sessionStart = os.clock and os.clock() or 0
local currentFps = 60
local currentPing = readPingMs()
local silentToasts = false

-- Create the main window (compact notifications, built-in sound effects, 2-column TabsBar)
local Window = Library:CreateWindow({
	Title = SCRIPT_META.Name,
	ToggleKey = Enum.KeyCode.RightShift,
	SidebarOpen = true,
	NotifyPosition = "BottomRight",
	Sounds = true,
	SoundVolume = 0.65,
	SoundPreset = "Modern",
	FloatingStyle = "island",
	FloatingSnap = true,
	DailyStreak = {
		Key = "lunor_hub_daily_streak",
		OnlyOncePerDay = true,
		HideWindowUntilContinue = true,
		Theme = "fire",
		BackdropTransparency = 0.86,
		ButtonText = "Continue",
	},
})

local function notify(cfg)
	if silentToasts and not (type(cfg) == "table" and cfg.Force) then
		return
	end
	return Window:Notify(cfg)
end

-- Track active script feature toggles live so the Dashboard updates in real time
local activeFeatureFlags = {}
local totalTrackedFeatures = 0
local refreshDashboardStats = function() end

local function trackFeature(key, defaultState, callback)
	totalTrackedFeatures += 1
	activeFeatureFlags[key] = defaultState == true
	return function(enabled)
		activeFeatureFlags[key] = enabled == true
		refreshDashboardStats()
		if type(callback) == "function" then
			callback(enabled)
		end
	end
end

local function countActiveFeatures()
	local n = 0
	for _, on in pairs(activeFeatureFlags) do
		if on then
			n += 1
		end
	end
	return n
end

-- ============================================================================
-- 1. Main Nav — Single Dashboard Tab + Core Script Feature Tabs
-- ============================================================================
local MainNav = Window:AddNav({
	Id = "main",
	Icon = "home",
	Title = SCRIPT_META.Name,
	Subtitle = SCRIPT_META.Version .. " • " .. SCRIPT_META.Status,
	Default = true,
})

local HomeGroup = MainNav:AddGroup({ Id = "home_group", Title = "Overview" })
local DashboardTab = HomeGroup:AddTab({
	Id = "dashboard",
	Name = "Dashboard",
	Icon = "grid",
	Pinned = true,
	HideHeader = true,
	HideBreadcrumb = true,
	Default = true,
})

local heroCard, infoTable, statusBanner, kpiGrid

local function buildInfoRows()
	local pText, pCount, pMax = getPlayerCountText()
	local uptime = formatDuration((os.clock and os.clock() or 0) - sessionStart)
	return {
		-- Profile tab
		{ Title = "Display Name", Values = { displayName, "Verified" }, Status = "Active", Category = "Profile", StatusTone = "green" },
		{ Title = "Username", Values = { "@" .. userName, "ID " .. tostring(userId) }, Status = "User", Category = "Profile", StatusTone = "violet" },
		{ Title = "Your Executions", Values = { formatNumber(userRuns) .. " runs", "This device" }, Status = "+1 now", Category = "Profile", StatusTone = "green" },
		{ Title = "Account Age", Values = { formatNumber(accountAge) .. " days", deviceType }, Status = "Ready", Category = "Profile", StatusTone = "violet" },
		{ Title = "Script Version", Values = { SCRIPT_META.Version, SCRIPT_META.Build }, Status = "Latest", Category = "Profile", StatusTone = "green" },
		{ Title = "Author", Values = { SCRIPT_META.Author, SCRIPT_META.Community }, Status = "Official", Category = "Profile", StatusTone = "violet" },

		-- Server tab
		{ Title = "Map Name", Values = { mapName, "#" .. tostring(placeId) }, Status = "Live", Category = "Server", StatusTone = "green" },
		{ Title = "Players", Values = { pText, tostring(pMax - pCount) .. " free" }, Status = pCount >= pMax and "Full" or "Open", Category = "Server", StatusTone = pCount >= pMax and "yellow" or "green" },
		{ Title = "Job ID", Values = { shortJobId, "#" .. tostring(gameId) }, Status = "Copy", Category = "Server", StatusTone = "violet" },
		{ Title = "Performance", Values = { tostring(currentFps) .. " FPS", tostring(currentPing) .. " ms ping" }, Status = currentPing < 120 and "Smooth" or "High", Category = "Server", StatusTone = currentPing < 120 and "green" or "yellow" },
		{ Title = "Session Time", Values = { uptime, deviceType }, Status = "Running", Category = "Server", StatusTone = "green" },
		{ Title = "Global Runs", Values = { formatNumber(globalRuns), "+" .. formatNumber(todayRuns) .. " today" }, Status = "Public", Category = "Server", StatusTone = "violet" },

		-- Updates tab
		{ Title = SCRIPT_META.Version, Values = { "Pure black obsidian cards", "Today" }, Status = "Current", Category = "Updates", StatusTone = "green" },
		{ Title = "v3.6.0", Values = { "Single Dashboard + Features", "Recent" }, Status = "Applied", Category = "Updates", StatusTone = "violet" },
		{ Title = "v3.5.1", Values = { "Pure concentric Toggle/Slider", "Recent" }, Status = "Applied", Category = "Updates", StatusTone = "violet" },
		{ Title = "v3.5.0", Values = { "Compact toasts + SFX engine", "Archive" }, Status = "Stable", Category = "Updates", StatusTone = "green" },
	}
end

local function buildHeroRanges()
	local pText = getPlayerCountText()
	return {
		{
			Label = "All Time",
			Value = formatNumber(globalRuns),
			Breakdown = {
				{ Label = "Your Executions", Value = formatNumber(userRuns) .. " runs", Delta = "+1", Up = true },
				{ Label = "Script Version", Value = SCRIPT_META.Version, Delta = SCRIPT_META.Build, Up = true },
				{ Label = "Server Players", Value = pText, Delta = tostring(currentPing) .. "ms", Up = currentPing < 120 },
			},
			Series = { 42, 54, 49, 63, 72, 68, 79, 86, 82, 94, 108 },
		},
		{
			Label = "This Week",
			Value = formatNumber(weekRuns),
			Breakdown = {
				{ Label = "Daily Average", Value = formatNumber(math.floor(weekRuns / 7)), Delta = "+14.2%", Up = true },
				{ Label = "Today Runs", Value = formatNumber(todayRuns), Delta = "Live", Up = true },
				{ Label = "Your Executions", Value = formatNumber(userRuns) .. " runs", Delta = "Local", Up = true },
			},
			Series = { 18, 22, 20, 27, 31, 29, 36, 39, 35, 44, 48 },
		},
		{
			Label = "Today",
			Value = formatNumber(todayRuns),
			Breakdown = {
				{ Label = "Your Session", Value = formatNumber(userRuns) .. " runs", Delta = "Active", Up = true },
				{ Label = "Performance", Value = tostring(currentFps) .. " FPS", Delta = tostring(currentPing) .. "ms", Up = true },
				{ Label = "Active Features", Value = string.format("%d / %d", countActiveFeatures(), math.max(1, totalTrackedFeatures)), Delta = "Live", Up = true },
			},
			Series = { 12, 16, 15, 24, 28, 33, 30, 41, 46, 52, 59 },
		},
	}
end

-- Row 1: Aurora Hero Card (Map Name + Total/User Executions + Version) & Live Tabbed Info Table
DashboardTab:AddBentoRow({
	Height = 292,
	Gap = 12,
	Columns = {
		{
			Weight = 0.44,
			Build = function(slot)
				heroCard = slot:AddHeroMetricCard({
					Glow = "aurora",
					Icon = "rocket",
					Caption = "Active Map",
					Title = mapName,
					Prefix = "",
					Suffix = " runs",
					Labels = { "SAT", "SUN", "MON", "TUE", "WED", "THU", "FRI" },
					Ranges = buildHeroRanges(),
					OnRangeChange = function(sel)
						notify({ Title = "Stats Period", Content = "Showing " .. sel.Label .. " executions.", Duration = 1.8 })
					end,
					OnMenu = function()
						local ok = tryCopyClipboard(tostring(placeId), "Place ID")
						notify({
							Title = ok and "Place ID Copied" or "Map Info",
							Content = mapName .. " (" .. tostring(placeId) .. ")",
							Type = "info",
							Duration = 2.2,
						})
					end,
				})
				return heroCard
			end,
		},
		{
			Weight = 0.56,
			Build = function(slot)
				infoTable = slot:AddTabbedTable({
					Title = "User & Server Info",
					Icon = "user",
					Tabs = { "Profile", "Server", "Updates" },
					DefaultTab = "Profile",
					DefaultSelected = 1,
					RowHeight = 34,
					Columns = { "Field", "Value", "Detail", "Status" },
					Rows = buildInfoRows(),
					OnRowClick = function(row)
						local raw = row.Title == "Job ID" and jobId or (row.Values[1] or row.Title)
						local ok = tryCopyClipboard(raw, row.Title)
						notify({
							Title = row.Title,
							Content = (ok and "Copied: " or "") .. tostring(raw),
							Type = ok and "success" or "info",
							Duration = 2,
						})
					end,
				})
				return infoTable
			end,
		},
	},
})

-- Row 2: Quick Script & Map Status Banner
statusBanner = DashboardTab:AddBannerCard({
	Caption = SCRIPT_META.Name .. " • " .. SCRIPT_META.Build .. " Build",
	Title = mapName,
	Icon = "crown",
	Badges = {
		{ Text = SCRIPT_META.Status, Tone = "green" },
		{ Text = SCRIPT_META.Version, Tone = "violet" },
	},
	ActionLabel = "Copy Job ID",
	OnAction = function()
		local ok = tryCopyClipboard(jobId, "Job ID")
		notify({
			Title = ok and "Job ID Copied" or "Current Job ID",
			Content = shortJobId,
			Type = ok and "success" or "info",
			Duration = 2.2,
		})
	end,
})

-- Row 3: 4 Live Compact Metric Cards (Global Runs, Your Runs, Active Modules, Server / Uptime)
kpiGrid = DashboardTab:AddCardGrid({
	Columns = 4,
	CardHeight = 122,
	Gap = 10,
	Items = {
		{
			Id = "kpi_global",
			Title = formatNumber(globalRuns),
			Subtitle = "Global script executions",
			Icon = "rocket",
			Tone = "violet",
			Tag = "Global",
			Meta = "+" .. formatNumber(todayRuns) .. " today",
			ActionText = "Copy",
		},
		{
			Id = "kpi_user",
			Title = formatNumber(userRuns) .. " runs",
			Subtitle = "@" .. userName .. " total",
			Icon = "user",
			Tone = "green",
			Tag = "You",
			Meta = "Local counter",
			ActionText = "Profile",
		},
		{
			Id = "kpi_modules",
			Title = "0 Active",
			Subtitle = "Enabled script features",
			Icon = "bolt",
			Tone = "yellow",
			Tag = "Live",
			Meta = "Auto toggles",
			ActionText = "Open",
		},
		{
			Id = "kpi_session",
			Title = tostring(currentFps) .. " FPS",
			Subtitle = "Players: " .. select(1, getPlayerCountText()),
			Icon = "pulse",
			Tone = "blue",
			Tag = tostring(currentPing) .. "ms",
			Meta = "Uptime 00:00",
			ActionText = "Sync",
		},
	},
	OnItemClick = function(item)
		if item.Id == "kpi_modules" then
			Window:SelectTab("auto_farm")
		elseif item.Id == "kpi_session" then
			refreshDashboardStats()
			notify({ Title = "Session Synced", Content = tostring(currentFps) .. " FPS • " .. tostring(currentPing) .. " ms", Type = "success", Duration = 1.8 })
		elseif item.Id == "kpi_global" then
			local ok = tryCopyClipboard(tostring(globalRuns), "Global Runs")
			notify({ Title = ok and "Copied" or "Global Runs", Content = formatNumber(globalRuns) .. " total runs", Type = "info", Duration = 2 })
		elseif item.Id == "kpi_user" then
			if infoTable then
				infoTable:SetFilter("Profile")
			end
			notify({ Title = displayName, Content = "@" .. userName .. " • " .. formatNumber(userRuns) .. " runs", Duration = 2 })
		end
	end,
})

-- Row 4: Execution Activity Area Chart + Script Overview Donut
DashboardTab:AddBentoRow({
	Height = 214,
	Gap = 12,
	Columns = {
		{
			Weight = 0.65,
			Build = function(slot)
				return slot:AddAreaChartCard({
					Title = "Execution Activity",
					Subtitle = SCRIPT_META.Version,
					DefaultRange = 2,
					Ranges = {
						{
							Label = "24H",
							Value = formatNumber(todayRuns),
							Delta = "18.4%",
							Up = true,
							Values = { 18, 22, 19, 26, 32, 30, 38, 44, 41, 49, 53, 58, 55, 64, 62, 70, 74 },
						},
						{
							Label = "7D",
							Value = formatNumber(weekRuns),
							Delta = "14.2%",
							Up = true,
							Values = { 24, 30, 28, 36, 33, 44, 48, 52, 46, 58, 63, 60, 71, 68, 79, 84, 76, 88 },
						},
						{
							Label = "30D",
							Value = formatNumber(math.floor(globalRuns * 0.42)),
							Delta = "29.6%",
							Up = true,
							Values = { 15, 20, 24, 22, 31, 35, 39, 44, 42, 50, 56, 59, 64, 61, 70, 76, 82 },
						},
						{
							Label = "ALL",
							Value = formatNumber(globalRuns),
							Delta = "100%",
							Up = true,
							Values = { 8, 12, 16, 21, 27, 34, 38, 45, 52, 60, 66, 73, 81, 88, 95, 102, 110 },
						},
					},
					PrimaryAction = {
						Name = "Auto Farm",
						Callback = function()
							Window:SelectTab("auto_farm")
						end,
					},
					SecondaryAction = {
						Name = "Refresh",
						Callback = function()
							refreshDashboardStats()
							notify({ Title = "Stats Refreshed", Content = "Live session counters updated.", Type = "success", Duration = 1.8 })
						end,
					},
				})
			end,
		},
		{
			Weight = 0.35,
			Build = function(slot)
				local pText = getPlayerCountText()
				return slot:AddSegmentedDonutCard({
					DefaultPage = 1,
					Diameter = 114,
					Thickness = 9,
					Pages = {
						{
							Caption = "Execution Share",
							Subtitle = "Global",
							Value = formatNumber(globalRuns),
							Segments = {
								{ ratio = 36, color = Color3.fromHex("#C084FC") },
								{ ratio = 24, color = Color3.fromHex("#8B5CF6") },
								{ ratio = 18, color = Color3.fromHex("#45F09E") },
								{ ratio = 12, color = Color3.fromHex("#60A5FA") },
								{ ratio = 10, color = Color3.fromHex("#4C1D95") },
							},
						},
						{
							Caption = "Current Server",
							Subtitle = "Players",
							Value = pText,
						},
						{
							Caption = "Your Device",
							Subtitle = "Runs",
							Value = formatNumber(userRuns),
						},
					},
				})
			end,
		},
	},
})

-- Row 5: Quick Copy & Launch Utilities
local QuickDashSec = DashboardTab:AddSection({
	Title = "Quick Utilities",
	Subtitle = "One-tap map IDs, session summary & navigation",
	Icon = "bolt",
	Collapsible = true,
	Glow = "subtle",
})
QuickDashSec:AddButton({
	Name = "Open Auto Farm",
	Description = "Jump directly to the main automation controls.",
	Icon = "rocket",
	IconTone = "green",
	ActionText = "Start Now",
	ActionTone = "mint",
	Callback = function()
		Window:SelectTab("auto_farm")
	end,
})
QuickDashSec:AddButton({
	Name = "Copy Full Session Summary",
	Description = "Copy map name, PlaceId, JobId, username & script version.",
	Icon = "copy",
	IconTone = "blue",
	ActionText = "Copy Info",
	ActionTone = "ice",
	Callback = function()
		local summary = string.format(
			"%s %s | Map: %s (%d) | Job: %s | User: @%s (%d) | Runs: %d",
			SCRIPT_META.Name, SCRIPT_META.Version, mapName, placeId, jobId, userName, userId, userRuns
		)
		local ok = tryCopyClipboard(summary, "Summary")
		print("[Session Summary]", summary)
		notify({
			Title = ok and "Summary Copied" or "Summary Printed",
			Content = mapName .. " • " .. SCRIPT_META.Version,
			Type = "success",
			Duration = 2.4,
		})
	end,
})

-- Helper to refresh all live Dashboard labels safely
refreshDashboardStats = function()
	currentPing = readPingMs()
	local uptime = formatDuration((os.clock and os.clock() or 0) - sessionStart)
	local pText = getPlayerCountText()
	local activeCount = countActiveFeatures()

	if heroCard then
		heroCard:SetTitle(mapName)
		heroCard:SetCaption("Active Map")
	end
	if statusBanner then
		statusBanner:SetTitle(mapName)
	end
	if infoTable then
		infoTable:SetRows(buildInfoRows())
	end
	if kpiGrid and kpiGrid.Instance then
		local mTile = kpiGrid.Instance:FindFirstChild("Card_kpi_modules", true)
		if mTile then
			local ttl = mTile:FindFirstChild("Title")
			if ttl and ttl:IsA("TextLabel") then
				ttl.Text = string.format("%d / %d Active", activeCount, math.max(1, totalTrackedFeatures))
			end
		end
		local sTile = kpiGrid.Instance:FindFirstChild("Card_kpi_session", true)
		if sTile then
			local ttl = sTile:FindFirstChild("Title")
			if ttl and ttl:IsA("TextLabel") then
				ttl.Text = tostring(currentFps) .. " FPS"
			end
			local sub = sTile:FindFirstChild("Subtitle")
			if sub and sub:IsA("TextLabel") then
				sub.Text = "Players: " .. pText
			end
			local tag = sTile:FindFirstChild("Tag")
			if tag and tag:IsA("TextLabel") then
				tag.Text = tostring(currentPing) .. "ms"
			end
			local meta = sTile:FindFirstChild("Price")
			if meta and meta:IsA("TextLabel") then
				meta.Text = "Uptime " .. uptime
			end
		end
	end
end

-- Real lightweight FPS sampler (uses RunService.RenderStepped via pcall)
pcall(function()
	local RunService = game:GetService("RunService")
	local frames, lastSample = 0, os.clock and os.clock() or 0
	if RunService and RunService.RenderStepped then
		Window.maid:Give(RunService.RenderStepped:Connect(function()
			frames += 1
			local now = os.clock and os.clock() or lastSample
			local dt = now - lastSample
			if dt >= 1.0 then
				currentFps = math.clamp(math.floor((frames / dt) + 0.5), 1, 999)
				frames = 0
				lastSample = now
			end
		end))
	end
end)

-- Fetch real live map name safely without blocking UI startup
if MarketplaceService and placeId > 0 then
	task.spawn(function()
		local okInfo, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, placeId)
		if okInfo and type(info) == "table" and info.Name and info.Name ~= "" then
			mapName = info.Name
			refreshDashboardStats()
		end
	end)
end

-- Live FPS / uptime / player count updates (stops cleanly when Window is destroyed)
local alive = true
Window.Gui.Destroying:Once(function()
	alive = false
end)
pcall(function()
	if Players.PlayerAdded then
		Window.maid:Give(Players.PlayerAdded:Connect(function()
			refreshDashboardStats()
		end))
	end
	if Players.PlayerRemoving then
		Window.maid:Give(Players.PlayerRemoving:Connect(function()
			refreshDashboardStats()
		end))
	end
end)
task.delay(2, function()
	local function tickStats()
		if not alive or not Window.Gui.Parent then
			return
		end
		refreshDashboardStats()
		task.delay(3, tickStats)
	end
	tickStats()
end)

-- ============================================================================
-- Core Script Feature Tabs (clean template callbacks ready for your logic)
-- ============================================================================
local ScriptGroup = MainNav:AddGroup({ Id = "script_group", Title = "Features" })

-- 1) Auto Farm Tab
local FarmTab = ScriptGroup:AddTab({
	Id = "auto_farm",
	Name = "Auto Farm",
	Icon = "rocket",
	Count = 7,
	Pinned = true,
	Badge = "Core",
	BadgeTone = "green",
	Description = "Primary automation controls — connect your game loop inside each callback.",
})

local FarmMainSec = FarmTab:AddSection({
	Title = "Main Automation",
	Subtitle = "Toggle master farm state, mode & targeting rules",
	Icon = "rocket",
	Badge = "Ready",
	BadgeTone = "green",
	Glow = "subtle",
})
local autoFarmToggle = FarmMainSec:AddToggle({
	Name = "Auto Farm",
	Description = "Master switch for your main farming routine.",
	Icon = "rocket",
	IconTone = "yellow",
	Tone = "amber",
	Default = false,
	Flag = "AutoFarm",
	Callback = trackFeature("AutoFarm", false, function(on)
		-- TODO: start / stop your game's main farm loop here
		notify({
			Title = "Auto Farm",
			Content = on and "Farming routine started." or "Farming routine paused.",
			Type = on and "success" or "info",
			Duration = 2,
		})
	end),
})
FarmMainSec:AddDropdown({
	Name = "Farm Mode",
	Description = "Choose which activity the farm cycle prioritizes.",
	Icon = "filter",
	Options = { "Nearest Target", "Quests", "Bosses", "Chests", "Resources" },
	Default = "Nearest Target",
	Flag = "FarmMode",
})
FarmMainSec:AddDropdown({
	Name = "Target Priority",
	Description = "Sorting rule when selecting the next target.",
	Icon = "compass",
	Options = { "Closest First", "Lowest HP", "Highest Reward", "Random" },
	Default = "Closest First",
	Flag = "TargetPriority",
})
local farmDistSlider
farmDistSlider = FarmMainSec:AddSlider({
	Name = "Farm Distance",
	Description = "Keep 8 studs offset",
	Icon = "compass",
	IconTone = "violet",
	Tone = "violet",
	Min = 2,
	Max = 40,
	Default = 8,
	Increment = 1,
	Suffix = "m",
	Flag = "FarmDistance",
	Callback = function(v)
		if farmDistSlider then
			farmDistSlider:SetDescription("Keep " .. tostring(v) .. " studs offset")
		end
	end,
})
FarmMainSec:AddSlider({
	Name = "Cycle Speed",
	Description = "Delay in seconds between farm actions.",
	Icon = "pulse",
	IconTone = "violet",
	Tone = "aurora",
	Min = 0.1,
	Max = 3.0,
	Default = 0.5,
	Increment = 0.1,
	Suffix = "s",
	Flag = "FarmDelay",
})

local FarmExtrasSec = FarmTab:AddSection({
	Title = "Auto Helpers",
	Subtitle = "Secondary loops for quests, loot pickup & selling",
	Icon = "sparkle",
	Collapsible = true,
	Glow = "subtle",
})
FarmExtrasSec:AddToggle({
	Name = "Auto Quest",
	Description = "Automatically accept & claim matching area quests.",
	Icon = "checkcircle",
	IconTone = "violet",
	Tone = "violet",
	Default = false,
	Flag = "AutoQuest",
	Callback = trackFeature("AutoQuest", false),
})
FarmExtrasSec:AddToggle({
	Name = "Auto Collect Drops",
	Description = "Pick up nearby coins, gems, chests & orbs.",
	Icon = "bag",
	IconTone = "green",
	Tone = "green",
	Default = false,
	Flag = "AutoCollect",
	Callback = trackFeature("AutoCollect", false),
})
FarmExtrasSec:AddToggle({
	Name = "Auto Sell / Store",
	Description = "Clear inventory automatically when backpack fills up.",
	Icon = "box",
	IconTone = "blue",
	Tone = "cyan",
	Default = false,
	Flag = "AutoSell",
	Callback = trackFeature("AutoSell", false),
})
FarmExtrasSec:AddDivider("Actions")
FarmExtrasSec:AddButton({
	Name = "Run Single Cycle",
	Description = "Trigger one manual farm step for testing.",
	Icon = "play",
	IconTone = "green",
	ActionText = "Run Once",
	ActionTone = "mint",
	Callback = function()
		notify({ Title = "Farm Step", Content = "Executed single test cycle.", Type = "info", Duration = 2 })
	end,
})
FarmExtrasSec:AddButton({
	Name = "Emergency Stop",
	Description = "Disable Auto Farm immediately.",
	Icon = "close",
	IconTone = "red",
	ActionText = "Stop",
	ActionTone = "rose_prism",
	Callback = function()
		autoFarmToggle:SetValue(false)
		notify({ Title = "Stopped", Content = "Auto Farm disabled.", Type = "warning", Duration = 2 })
	end,
})

-- 2) Combat Tab
local CombatTab = ScriptGroup:AddTab({
	Id = "combat",
	Name = "Combat",
	Icon = "bolt",
	Count = 6,
	Pinned = true,
	Description = "Configure auto-attack, skill rotation, parry timing, and survival thresholds.",
})

local CombatSec = CombatTab:AddSection({
	Title = "Attack & Skills",
	Subtitle = "Automated combat triggers and key rotation",
	Icon = "bolt",
	Glow = "subtle",
})
CombatSec:AddToggle({
	Name = "Auto Attack",
	Description = "Continuously fire primary weapon attack on active target.",
	Icon = "bolt",
	IconTone = "yellow",
	Tone = "amber",
	Default = false,
	Flag = "AutoAttack",
	Callback = trackFeature("AutoAttack", false),
})
CombatSec:AddDropdown({
	Name = "Auto Skills",
	Description = "Select which ability slots rotate automatically.",
	Icon = "layers",
	Options = { "Z — Primary", "X — Burst", "C — Area", "V — Ultimate", "F — Special" },
	Default = { "Z — Primary", "X — Burst" },
	Multi = true,
	Flag = "AutoSkills",
})
CombatSec:AddDropdown({
	Name = "Weapon Slot",
	Icon = "tag",
	Options = { "Melee", "Sword", "Ranged", "Magic" },
	Default = "Sword",
	Flag = "WeaponSlot",
})
CombatSec:AddToggle({
	Name = "Auto Parry / Dodge",
	Description = "Enable defensive timing handler during combat.",
	Icon = "shield",
	IconTone = "violet",
	Tone = "violet",
	Default = false,
	Flag = "AutoParry",
	Callback = trackFeature("AutoParry", false),
})
CombatSec:AddSlider({
	Name = "Skill Rotation Delay",
	Description = "Interval between casting queued abilities.",
	Icon = "history",
	IconTone = "violet",
	Tone = "aurora",
	Min = 0.1,
	Max = 5.0,
	Default = 0.8,
	Increment = 0.1,
	Suffix = "s",
	Flag = "SkillDelay",
})

local SurvSec = CombatTab:AddSection({
	Title = "Survival",
	Subtitle = "Low-HP safety threshold and auto-heal toggle",
	Icon = "heart",
	Collapsible = true,
	Glow = "subtle",
})
SurvSec:AddToggle({
	Name = "Auto Heal / Potion",
	Description = "Trigger healing callback when HP drops below threshold.",
	Icon = "heart",
	IconTone = "green",
	Tone = "green",
	Default = false,
	Flag = "AutoHeal",
	Callback = trackFeature("AutoHeal", false),
})
SurvSec:AddSlider({
	Name = "Safe HP Threshold",
	Description = "Retreat or heal when health falls below this percent.",
	Icon = "shield",
	IconTone = "blue",
	Tone = "cyan",
	Min = 5,
	Max = 90,
	Default = 30,
	Increment = 5,
	Suffix = "%",
	Flag = "SafeHP",
})

-- 3) Player Tab
local PlayerTab = ScriptGroup:AddTab({
	Id = "player",
	Name = "Player",
	Icon = "user",
	Count = 5,
	Description = "Local character preferences, camera FOV, and idle utility hooks.",
})

local MoveSec = PlayerTab:AddSection({
	Title = "Character & Camera",
	Subtitle = "Attach your own game-specific movement handlers",
	Icon = "user",
	Glow = "subtle",
})
MoveSec:AddToggle({
	Name = "Custom Speed Hook",
	Description = "Enable custom movement speed state.",
	Icon = "bolt",
	IconTone = "yellow",
	Tone = "amber",
	Default = false,
	Flag = "SpeedEnabled",
	Callback = trackFeature("SpeedEnabled", false),
})
MoveSec:AddSlider({
	Name = "Walk Speed Value",
	Description = "Target speed value passed to your movement handler.",
	Icon = "rocket",
	IconTone = "violet",
	Tone = "violet",
	Min = 16,
	Max = 120,
	Default = 16,
	Increment = 1,
	Flag = "WalkSpeed",
})
MoveSec:AddToggle({
	Name = "Custom Jump Hook",
	Description = "Enable custom jump power state.",
	Icon = "arrowup",
	IconTone = "violet",
	Tone = "violet",
	Default = false,
	Flag = "JumpEnabled",
	Callback = trackFeature("JumpEnabled", false),
})
MoveSec:AddSlider({
	Name = "Jump Power Value",
	Description = "Target jump power value passed to your handler.",
	Icon = "arrowup",
	IconTone = "blue",
	Tone = "cyan",
	Min = 50,
	Max = 200,
	Default = 50,
	Increment = 5,
	Flag = "JumpPower",
})
MoveSec:AddSlider({
	Name = "Camera Field of View",
	Description = "Adjusts CurrentCamera.FieldOfView in real time.",
	Icon = "eye",
	IconTone = "violet",
	Tone = "aurora",
	Min = 50,
	Max = 120,
	Default = 70,
	Increment = 1,
	Suffix = "°",
	Flag = "CameraFOV",
	Callback = function(fov)
		pcall(function()
			if Workspace.CurrentCamera then
				Workspace.CurrentCamera.FieldOfView = fov
			end
		end)
	end,
})
MoveSec:AddToggle({
	Name = "Idle Session Guard",
	Description = "Track idle timer state for long sessions.",
	Icon = "history",
	IconTone = "green",
	Tone = "green",
	Default = true,
	Flag = "IdleGuard",
	Callback = trackFeature("IdleGuard", true),
})

-- 4) Teleport Tab
local TeleportTab = ScriptGroup:AddTab({
	Id = "teleport",
	Name = "Teleport",
	Icon = "compass",
	Count = 6,
	Description = "Zone selector and one-tap saved waypoint cards.",
})

local TpSec = TeleportTab:AddSection({
	Title = "Zone Navigation",
	Subtitle = "Select a destination and travel method",
	Icon = "compass",
	Glow = "subtle",
})
local zoneDrop = TpSec:AddDropdown({
	Name = "Destination Zone",
	Icon = "compass",
	Options = { "Spawn Lobby", "Starter Island", "Crystal Cave", "Volcano Peak", "Sky Citadel", "Boss Arena" },
	Default = "Spawn Lobby",
	Flag = "SelectedZone",
})
TpSec:AddDropdown({
	Name = "Travel Mode",
	Icon = "rocket",
	Options = { "Instant CFrame", "Smooth Tween" },
	Default = "Smooth Tween",
	Flag = "TravelMode",
})
TpSec:AddSlider({
	Name = "Tween Speed",
	Description = "Studs per second when using Smooth Tween mode.",
	Icon = "pulse",
	IconTone = "blue",
	Tone = "cyan",
	Min = 50,
	Max = 400,
	Default = 180,
	Increment = 10,
	Suffix = " s/s",
	Flag = "TweenSpeed",
})
TpSec:AddButton({
	Name = "Teleport to Selected Zone",
	Description = "Runs your teleport handler for the chosen zone.",
	Icon = "send",
	IconTone = "blue",
	ActionText = "Teleport",
	ActionTone = "ice",
	Callback = function()
		-- TODO: move character to zone CFrame table
		notify({
			Title = "Teleport",
			Content = "Traveling to " .. tostring(zoneDrop:GetValue()) .. ".",
			Type = "info",
			Duration = 2.2,
		})
	end,
})

TeleportTab:AddCardGrid({
	Title = "Quick Waypoints",
	Subtitle = "Tap any card to trigger a zone callback",
	Columns = 3,
	CardHeight = 132,
	Gap = 10,
	Items = {
		{ Id = "wp_spawn", Title = "Spawn Lobby", Subtitle = "Main safe zone & teleporter hub.", Icon = "home", Tone = "violet", Tag = "Safe", Meta = "Zone 1", ActionText = "Go" },
		{ Id = "wp_shop", Title = "Item Shop NPC", Subtitle = "Upgrades, gear & daily stock.", Icon = "bag", Tone = "green", Tag = "NPC", Meta = "Zone 1", ActionText = "Go" },
		{ Id = "wp_quest", Title = "Quest Board", Subtitle = "Accept & claim active missions.", Icon = "checkcircle", Tone = "blue", Tag = "Quest", Meta = "Zone 2", ActionText = "Go" },
		{ Id = "wp_cave", Title = "Crystal Cave", Subtitle = "Mid-tier resource & chest route.", Icon = "sparkle", Tone = "violet", Tag = "Farm", Meta = "Zone 3", ActionText = "Go" },
		{ Id = "wp_boss", Title = "Boss Gate", Subtitle = "Raid entrance & spawn timer.", Icon = "crown", Tone = "red", Tag = "Boss", Meta = "Zone 5", ActionText = "Go" },
		{ Id = "wp_vault", Title = "Storage Vault", Subtitle = "Deposit items & manage trades.", Icon = "box", Tone = "yellow", Tag = "Bank", Meta = "Zone 1", ActionText = "Go" },
	},
	OnItemClick = function(item)
		notify({ Title = item.Title, Content = "Waypoint callback triggered (" .. item.Meta .. ").", Type = "success", Duration = 2 })
	end,
})

-- 5) Shop & Visuals Tab
local VisualsTab = ScriptGroup:AddTab({
	Id = "visuals_shop",
	Name = "Shop & Visuals",
	Icon = "bag",
	Count = 6,
	Description = "On-screen target markers, render distance, and quick auto-buy toggles.",
})

local VisSec = VisualsTab:AddSection({
	Title = "Visual Overlays",
	Subtitle = "Toggle clean indicator labels and draw distance",
	Icon = "eye",
	Glow = "subtle",
})
VisSec:AddToggle({
	Name = "Target Highlights",
	Description = "Highlight active quest targets & bosses.",
	Icon = "eye",
	IconTone = "violet",
	Tone = "aurora",
	Default = false,
	Flag = "VisTargets",
	Callback = trackFeature("VisTargets", false),
})
VisSec:AddToggle({
	Name = "Chest & Drop Markers",
	Description = "Display markers on spawned chests and loot drops.",
	Icon = "box",
	IconTone = "yellow",
	Tone = "amber",
	Default = false,
	Flag = "VisChests",
	Callback = trackFeature("VisChests", false),
})
VisSec:AddToggle({
	Name = "Distance Labels",
	Description = "Show stud distance under active markers.",
	Icon = "compass",
	IconTone = "blue",
	Tone = "cyan",
	Default = false,
	Flag = "VisDistance",
	Callback = trackFeature("VisDistance", false),
})
VisSec:AddSlider({
	Name = "Max Render Range",
	Description = "Hide indicators beyond this distance.",
	Icon = "eye",
	IconTone = "blue",
	Tone = "cyan",
	Min = 50,
	Max = 2000,
	Default = 500,
	Increment = 50,
	Suffix = "m",
	Flag = "VisRange",
})

VisualsTab:AddCardGrid({
	Title = "Auto-Buy Upgrades",
	Subtitle = "Toggle automatic purchases when currency is ready",
	Columns = 3,
	CardHeight = 128,
	Gap = 10,
	Tabs = { "All", "Boosts", "Gear" },
	Items = {
		{ Id = "buy_energy", Title = "Energy Pack", Subtitle = "Auto restock stamina boost.", Category = "Boosts", Icon = "bolt", Tone = "yellow", Tag = "Boost", Meta = "500 Coins", Toggleable = true, Active = false, ActionText = "Enable", ActiveActionText = "Auto On" },
		{ Id = "buy_luck", Title = "Luck Charm", Subtitle = "Keep 2× drop charm active.", Category = "Boosts", Icon = "sparkle", Tone = "violet", Tag = "2× Drop", Meta = "1,200 Coins", Toggleable = true, Active = false, ActionText = "Enable", ActiveActionText = "Auto On" },
		{ Id = "buy_bag", Title = "Storage +50", Subtitle = "Upgrade backpack slot tier.", Category = "Gear", Icon = "bag", Tone = "green", Tag = "Tier", Meta = "2,500 Coins", Toggleable = true, Active = false, ActionText = "Enable", ActiveActionText = "Auto On" },
	},
	OnItemClick = function(item, active)
		notify({
			Title = item.Title,
			Content = active and "Auto-buy enabled." or "Auto-buy disabled.",
			Type = active and "success" or "info",
			Duration = 2,
		})
	end,
})

-- 6) Misc Tab
local MiscTab = ScriptGroup:AddTab({
	Id = "misc",
	Name = "Misc",
	Icon = "layers",
	Count = 5,
	Description = "Codes, silent toast mode, server IDs, and webhook placeholder.",
})

local MiscSec = MiscTab:AddSection({
	Title = "Utilities & Codes",
	Subtitle = "General quality-of-life script controls",
	Icon = "layers",
	Glow = "subtle",
})
MiscSec:AddToggle({
	Name = "Silent Mode (Hide Toasts)",
	Description = "Suppress non-critical notification popups while farming.",
	Icon = "bell",
	IconTone = "violet",
	Tone = "violet",
	Default = false,
	Flag = "SilentMode",
	Callback = function(v)
		silentToasts = v == true
		if not silentToasts then
			Window:Notify({ Title = "Notifications Active", Content = "Toast alerts are visible again.", Type = "info", Duration = 2 })
		end
	end,
})
MiscSec:AddToggle({
	Name = "Auto Rejoin Flag",
	Description = "Store preference for reconnecting on disconnect.",
	Icon = "refresh",
	IconTone = "green",
	Tone = "green",
	Default = false,
	Flag = "AutoRejoin",
	Callback = trackFeature("AutoRejoin", false),
})
local codeInput = MiscSec:AddInput({
	Name = "Promo Code",
	Icon = "tag",
	Placeholder = "Enter code...",
	Flag = "PromoCode",
})
MiscSec:AddButton({
	Name = "Redeem Code",
	Description = "Send entered code to your game's redeem Remote.",
	Icon = "send",
	IconTone = "violet",
	ActionText = "Redeem",
	ActionTone = "cyber",
	Callback = function()
		local code = codeInput:GetValue()
		if code == "" then
			notify({ Title = "Empty Code", Content = "Type a promo code first.", Type = "warning", Duration = 2, Force = true })
			return
		end
		notify({ Title = "Redeem Queued", Content = "Submitted code: " .. tostring(code), Type = "success", Duration = 2.2, Force = true })
	end,
})
MiscSec:AddInput({
	Name = "Webhook URL",
	Icon = "link",
	Placeholder = "https://...",
	Flag = "WebhookUrl",
})
MiscSec:AddButton({
	Name = "Copy Server Job ID",
	Description = "Copy the current JobId to share or rejoin this server.",
	Icon = "copy",
	IconTone = "blue",
	ActionText = "Copy",
	ActionTone = "prism",
	Callback = function()
		local ok = tryCopyClipboard(jobId, "Job ID")
		notify({ Title = ok and "Copied" or "Job ID", Content = shortJobId, Type = "info", Duration = 2, Force = true })
	end,
})

-- ============================================================================
-- 2. UI Kit Nav — Reference Gallery for Buttons, Toggles, Sliders & Toasts
-- ============================================================================
local KitNav = Window:AddNav({
	Id = "uikit",
	Icon = "sparkle",
	Title = "UI Kit",
	Subtitle = "Component styles",
	Badge = 8,
})

local KitGroup = KitNav:AddGroup({ Id = "kit_controls", Title = "Styles" })
local GalleryTab = KitGroup:AddTab({
	Id = "style_gallery",
	Name = "Style Gallery",
	Icon = "sparkle",
	Count = 8,
	Pinned = true,
	Description = "Live preview of every built-in Toggle, Slider, and Aurora Pill Button tone.",
})

local GalleryNewSec = GalleryTab:AddSection({
	Title = "v3.8 New Controls & APIs",
	Subtitle = "ColorPicker, Segmented pills, Progress bars, MultiButton, Searchable Dropdown & Dialog",
	Icon = "sparkle",
	Badge = "NEW",
	BadgeTone = "green",
	Glow = "subtle",
})
local accentPicker = GalleryNewSec:AddColorPicker({
	Name = "Highlight Accent",
	Description = "Pure-Instance HSV bars, 12 presets & live #RRGGBB hex input.",
	Icon = "sparkle",
	IconTone = "violet",
	Default = "#A855F7",
	Flag = "AccentColor",
	Callback = function(col)
		notify({
			Title = "Color Updated",
			Content = string.format("#%02X%02X%02X", math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5)),
			Type = "info",
			Duration = 1.6,
		})
	end,
})
local speedMode = GalleryNewSec:AddSegmented({
	Name = "Execution Profile",
	Description = "Compact sliding obsidian pill selector (2–5 modes).",
	Icon = "bolt",
	IconTone = "yellow",
	Options = { "Stealth", "Balanced", "Turbo" },
	Default = "Balanced",
	Flag = "ExecProfile",
})
speedMode:OnChanged(function(mode)
	notify({ Title = "Profile Mode", Content = "Switched to " .. tostring(mode), Type = "success", Duration = 1.6 })
end)
local demoProgress = GalleryNewSec:AddProgress({
	Name = "Sync Progress",
	Description = "Live progress bar with ratio, custom status text & tone switching.",
	Icon = "rocket",
	IconTone = "green",
	Value = 62,
	Max = 100,
	Tone = "aurora",
	Status = "Ready",
	Flag = "DemoProgress",
})
GalleryNewSec:AddMultiButton({
	Name = "Progress Controls",
	Description = "Side-by-side Aurora action pills inside one compact card.",
	Icon = "settings",
	IconTone = "blue",
	Buttons = {
		{
			Text = "-20%",
			Tone = "smoky",
			Callback = function()
				local nxt = math.max(0, demoProgress:GetValue() - 20)
				demoProgress:SetValue(nxt, 100, nxt == 0 and "Idle" or "Rewinding")
			end,
		},
		{
			Text = "+20%",
			Tone = "mint",
			Callback = function()
				local nxt = math.min(100, demoProgress:GetValue() + 20)
				demoProgress:SetValue(nxt, 100, nxt == 100 and "Complete" or "Syncing...")
			end,
		},
		{
			Text = "Reset",
			Tone = "rose_prism",
			Callback = function()
				demoProgress:SetValue(62, 100, "Ready")
				accentPicker:Reset(true)
			end,
		},
	},
})
GalleryNewSec:AddDropdown({
	Name = "Searchable Region",
	Description = "Auto-enabled search box for long option lists (supports :Refresh() & :Clear()).",
	Icon = "compass",
	IconTone = "blue",
	Searchable = true,
	SearchPlaceholder = "Filter regions...",
	Options = {
		"Europe West",
		"Europe North",
		"Middle East (Jeddah)",
		"Middle East (Dubai)",
		"US East (Virginia)",
		"US West (Oregon)",
		"Asia (Tokyo)",
		"Asia (Singapore)",
		"South America",
		"Oceania (Sydney)",
	},
	Default = "Middle East (Jeddah)",
	Flag = "PreferredRegion",
})
GalleryNewSec:AddMultiButton({
	Name = "Modal Dialogs",
	Description = "Centered OLED confirmation & input prompt popups (Esc to dismiss).",
	Icon = "alert",
	IconTone = "violet",
	Buttons = {
		{
			Text = "Confirm Modal",
			Tone = "cyber",
			Callback = function()
				Window:Dialog({
					Title = "Reset All Flags?",
					Content = "This restores every Toggle, Slider, Dropdown, Segmented pill, and ColorPicker to its default value.",
					Icon = "refresh",
					Tone = "yellow",
					Buttons = {
						{ Text = "Cancel", Style = "cancel" },
						{
							Text = "Reset Now",
							Style = "danger",
							Callback = function()
								Window:ResetConfig(false)
								notify({ Title = "Flags Reset", Content = "Defaults restored cleanly.", Type = "success", Duration = 2.2, Force = true })
							end,
						},
					},
				})
			end,
		},
		{
			Text = "Input Prompt",
			Tone = "aurora",
			Callback = function()
				Window:Dialog({
					Title = "Rename Watermark",
					Content = "Enter custom text for the floating corner status pill.",
					Icon = "edit",
					Input = { Placeholder = "e.g. Lunor Hub • VIP", Default = SCRIPT_META.Name .. " • " .. SCRIPT_META.Version },
					Buttons = {
						{ Text = "Cancel", Style = "cancel" },
						{
							Text = "Apply",
							Style = "primary",
							Callback = function(text)
								if Window.Watermark and text and text ~= "" then
									Window.Watermark:SetText(text)
									Window.Watermark:SetVisible(true)
								end
								notify({ Title = "Watermark Updated", Content = tostring(text or ""), Type = "success", Duration = 2, Force = true })
							end,
						},
					},
				})
			end,
		},
	},
})

local PowerTab = KitGroup:AddTab({
	Id = "power_apis",
	Name = "Power APIs",
	Icon = "command",
	Count = 9,
	Pinned = true,
	Description = "v3.9 dual-thumb RangeSlider, Stepper, TagPicker, CopyField, Console, live PlayerDropdown, DependsOn & Ctrl+K Palette.",
})

local DockApiSec = PowerTab:AddSection({
	Title = "Hide Dock & New APIs (v3.11)",
	Subtitle = "4 sculpted OLED hide styles, Key System, StatusBar, Lock, Prompt, Confirm & Checkbox",
	Icon = "dock",
	Badge = "v3.11",
	BadgeTone = "green",
	Glow = "subtle",
})

local statusBarHud = Window:CreateStatusBar({
	Visible = false,
	Anchor = "Bottom",
	Chips = {
		{ Id = "fps", Label = "FPS", Value = tostring(currentFps), Color = "#22C55E" },
		{ Id = "ping", Label = "PING", Value = tostring(currentPing) .. "ms", Color = "#3B82F6" },
		{ Id = "active", Label = "ON", Value = tostring(Window:GetActiveToggleCount()), Color = "#A855F7" },
		{ Id = "exec", Label = Library:GetExecutorName(), Value = "", Color = "#F59E0B" },
	},
})

local execBadge = DockApiSec:AddStatusBadge({
	Name = "Executor Runtime",
	Description = "Live detection via Library:GetExecutorName() + dynamic SetStatus().",
	Icon = "shield",
	IconTone = "green",
	Status = Library:GetExecutorName(),
	Tone = "green",
	Pulse = true,
})

DockApiSec:AddSegmented({
	Name = "Hide / Minimize Dock Style",
	Description = "Choose floating style shown when minimized (try Hide Preview below!).",
	Icon = "minimize",
	IconTone = "violet",
	Options = { "island", "orb", "pill", "notch" },
	Default = "island",
	Flag = "HideDockStyle",
	Callback = function(style)
		Window:SetFloatingStyle(style)
		notify({ Title = "Hide Dock Updated", Content = "Active style: " .. tostring(style):upper(), Type = "info", Duration = 2 })
	end,
})

DockApiSec:AddCheckbox({
	Name = "Magnetic Edge Snap",
	Description = "Smoothly snap floating dock to nearest edge / center after drag.",
	Icon = "compass",
	IconTone = "blue",
	Default = true,
	Flag = "FloatingSnap",
	Callback = function(v)
		Window:SetFloatingSnap(v)
	end,
})

DockApiSec:AddCheckbox({
	Name = "Show Keybind Hint on Pill Dock",
	Description = "Displays dynamic shortcut chip (syncs automatically with SetToggleKey).",
	Icon = "keyboard",
	IconTone = "yellow",
	Default = true,
	Flag = "DockKeyHint",
	Callback = function(v)
		Window:SetHideKeyHint(v)
	end,
})

DockApiSec:AddKeybind({
	Name = "Window Hide / Show Key",
	Description = "Rebinds Window:SetToggleKey() live — updates tooltip & dock chip.",
	Icon = "key",
	IconTone = "violet",
	Default = Enum.KeyCode.RightShift,
	Flag = "WindowHideKey",
	Callback = function() end,
}):OnChanged(function(kc)
	if typeof(kc) == "EnumItem" then
		Window:SetToggleKey(kc)
	end
end)

DockApiSec:AddMultiButton({
	Name = "Dock & Window Controls",
	Description = "Test the redesigned minimize dock, bottom StatusBar HUD, or window lock sheet.",
	Icon = "dock",
	IconTone = "green",
	Buttons = {
		{
			Text = "Hide Preview",
			Tone = "smoky",
			Callback = function()
				Window:SetVisible(false)
			end,
		},
		{
			Text = "Toggle StatusBar",
			Tone = "mint",
			Callback = function()
				local nextVis = not statusBarHud:IsVisible()
				statusBarHud:SetChip("active", "ON", tostring(Window:GetActiveToggleCount()), "#A855F7")
				statusBarHud:SetVisible(nextVis)
			end,
		},
		{
			Text = "Lock 2s Demo",
			Tone = "rose_prism",
			Callback = function()
				Window:Lock("Syncing remote profile... auto-unlocks in 2s")
				task.delay(2, function()
					if not Window._destroyed then
						Window:Unlock()
						execBadge:SetStatus("Synced", "cyan")
					end
				end)
			end,
		},
	},
})

DockApiSec:AddMultiButton({
	Name = "Floating Key Gate & Modals",
	Description = "Launch Library:PromptKey (key: LUNOR-2026), Window:Prompt, or Window:Confirm.",
	Icon = "key",
	IconTone = "yellow",
	Buttons = {
		{
			Text = "Key System",
			Tone = "smoky",
			Callback = function()
				Library:PromptKey({
					Id = "lunor_demo_key",
					Title = "Lunor Access Gate",
					Subtitle = "Demo floating pure-OLED key gate (try LUNOR-2026).",
					Key = "LUNOR-2026",
					GetKeyUrl = "https://github.com/z-7z/TestLib",
					Force = true,
					SaveKey = false,
					OnSuccess = function(k)
						notify({ Title = "Key Verified", Content = "Welcome! Key: " .. tostring(k), Type = "success", Duration = 2.6, Force = true })
					end,
				})
			end,
		},
		{
			Text = "Prompt Input",
			Tone = "mint",
			Callback = function()
				Window:Prompt({
					Title = "Custom Dock Badge",
					Message = "Type a short tag for the minimized dock (leave empty for auto toggle count).",
					Placeholder = "e.g. VIP, 60 FPS...",
					ConfirmText = "Apply",
					Validator = function(t)
						if #t > 12 then
							return false, "Max 12 characters."
						end
						return true
					end,
					OnSubmit = function(t)
						local clean = t:gsub("^%s+", ""):gsub("%s+$", "")
						Window:SetFloatingBadge(clean ~= "" and clean or nil)
						notify({ Title = "Dock Badge Set", Content = clean ~= "" and clean or "Auto active-toggle counter", Type = "success", Duration = 2.2 })
					end,
				})
			end,
		},
		{
			Text = "Confirm Modal",
			Tone = "rose_prism",
			Callback = function()
				Window:Confirm({
					Title = "Reset Dock Badge?",
					Message = "Restore the automatic live toggle counter on the floating dock.",
					ConfirmText = "Reset",
					Danger = true,
					OnConfirm = function()
						Window:SetFloatingBadge(nil)
						notify({ Title = "Restored", Content = "Dock badge back to auto count.", Type = "info", Duration = 2 })
					end,
				})
			end,
		},
	},
})

Window:OnVisibilityChanged(function(isVis)
	if statusBarHud and statusBarHud:IsVisible() then
		statusBarHud:SetChip("active", "ON", tostring(Window:GetActiveToggleCount()), isVis and "#A855F7" or "#22C55E")
	end
end)

local StreakSec = PowerTab:AddSection({
	Title = "Daily Streak GUI (v3.10)",
	Subtitle = "Auto-shows once daily on load — floating flame with zero app background",
	Icon = "flame",
	Badge = "NEW",
	BadgeTone = "green",
	Glow = "subtle",
})
local streakThemeSeg = StreakSec:AddSegmented({
	Name = "Flame Theme",
	Description = "Switch volumetric pure-Instance flame color palette.",
	Icon = "flame",
	IconTone = "yellow",
	Options = { "fire", "violet", "cyan", "emerald", "gold" },
	Default = "fire",
	Flag = "StreakTheme",
})
local streakDemoStep = StreakSec:AddStepper({
	Name = "Preview Day Count",
	Description = "Test count-up animation, weekly ember capsule & milestone badges.",
	Icon = "hash",
	IconTone = "red",
	Min = 1,
	Max = 100,
	Step = 1,
	Default = 4,
	Flag = "StreakPreviewDays",
})
StreakSec:AddMultiButton({
	Name = "Launch Streak Overlay",
	Description = "Hides no app wall — floats directly over the game with rising embers & sound.",
	Icon = "sparkle",
	IconTone = "yellow",
	Buttons = {
		{
			Text = "Preview Streak",
			Tone = "smoky",
			Callback = function()
				local n = streakDemoStep:GetValue()
				Window:SetVisible(false, true)
				if Window.FloatingButton then
					Window.FloatingButton.Visible = false
				end
				Window:ShowStreak({
					DemoStreak = n,
					Previous = n > 1 and (n - 1) or 0,
					Theme = streakThemeSeg:GetValue(),
					BackdropTransparency = 0.86,
					IsNewRecord = n >= 4,
					Force = true,
					OnContinue = function()
						Window:SetVisible(true)
					end,
				})
			end,
		},
		{
			Text = "My Real Streak",
			Tone = "mint",
			Callback = function()
				Window:SetVisible(false, true)
				if Window.FloatingButton then
					Window.FloatingButton.Visible = false
				end
				Window:ShowStreak({
					Key = "lunor_hub_daily_streak",
					AutoRecord = false,
					Theme = streakThemeSeg:GetValue(),
					BackdropTransparency = 0.86,
					Force = true,
					OnContinue = function()
						Window:SetVisible(true)
					end,
				})
			end,
		},
		{
			Text = "Reset Saved",
			Tone = "rose_prism",
			Callback = function()
				Library:ResetStreak("lunor_hub_daily_streak")
				notify({ Title = "Streak Reset", Content = "Will auto-show again on next script run.", Type = "warning", Duration = 2.4, Force = true })
			end,
		},
	},
})

local PowerSec = PowerTab:AddSection({
	Title = "v3.9 Power Controls & UX",
	Subtitle = "100% pure OLED black Luau instances — touch & mouse ready",
	Icon = "sliders",
	Badge = "v3.9",
	BadgeTone = "green",
	Glow = "subtle",
})
PowerSec:AddRangeSlider({
	Name = "Random Action Delay",
	Description = "Dual-thumb Min..Max range slider with nearest-thumb drag & JSON array config.",
	Tooltip = "Drag either circular thumb to adjust delay bounds.",
	Icon = "sliders",
	IconTone = "violet",
	Tone = "aurora",
	Min = 0.1,
	Max = 2.0,
	Increment = 0.1,
	MinGap = 0.2,
	Default = { 0.3, 1.1 },
	Suffix = "s",
	Flag = "ActionDelayRange",
})
PowerSec:AddStepper({
	Name = "Retry Attempts",
	Description = "Precision [−] value [+] numeric counter designed for mobile taps.",
	Tooltip = "Tap minus or plus to step exact integers.",
	Icon = "hash",
	IconTone = "blue",
	Min = 1,
	Max = 12,
	Step = 1,
	Default = 4,
	Suffix = "x",
	Flag = "RetryCount",
})
PowerSec:AddTagPicker({
	Name = "Target Filters",
	Description = "Multi-select wrapping obsidian chip pills with MaxSelect cap.",
	Icon = "tag",
	IconTone = "green",
	Tone = "green",
	Options = { "Bosses", "Chests", "Quests", "Drops", "Events", "Rare" },
	Default = { "Bosses", "Drops", "Rare" },
	MaxSelect = 4,
	Flag = "TargetTags",
})
PowerSec:AddCopyField({
	Name = "Server Job ID",
	Description = "Read-only monospace field with 1-tap clipboard copy feedback.",
	Icon = "copy",
	IconTone = "violet",
	Value = jobId,
	OnCopy = function(val)
		notify({ Title = "Copied Job ID", Content = tostring(val), Type = "success", Duration = 1.8 })
	end,
})
PowerSec:AddCopyField({
	Name = "Session Token (Masked)",
	Description = "Masked CopyField with built-in eye reveal toggle.",
	Icon = "lock",
	IconTone = "yellow",
	Value = "lunor-live-390-" .. shortJobId,
	Masked = true,
	AllowReveal = true,
})
PowerSec:AddPlayerDropdown({
	Name = "Live Player Picker",
	Description = "Auto-syncs with Players.PlayerAdded & PlayerRemoving.",
	Icon = "globe",
	IconTone = "blue",
	ExcludeLocal = false,
	ShowDisplayName = true,
	Flag = "SelectedPlayer",
})
local advToggle = PowerSec:AddToggle({
	Name = "Show Conditional Controls",
	Description = "Toggle on to reveal controls linked via :DependsOn().",
	Icon = "bolt",
	IconTone = "yellow",
	Tone = "amber",
	Default = true,
	Flag = "ShowAdvancedDemo",
})
local lockedDemoSlider = PowerSec:AddSlider({
	Name = "Burst Multiplier (Conditional)",
	Description = "Automatically hidden when 'Show Conditional Controls' is off.",
	Icon = "rocket",
	IconTone = "violet",
	Tone = "cyan",
	Min = 1,
	Max = 10,
	Default = 3,
	Suffix = "x",
	Flag = "BurstMult",
}):DependsOn(advToggle)
local lockState = false
PowerSec:AddMultiButton({
	Name = "Quick UX Actions",
	Description = "Test Command Palette (Ctrl+K), Lock/Disable state, or append live log entries.",
	Icon = "command",
	IconTone = "violet",
	Buttons = {
		{
			Text = "Command (Ctrl K)",
			Tone = "aurora",
			Callback = function()
				Window:OpenCommandPalette()
			end,
		},
		{
			Text = "Toggle Lock",
			Tone = "smoky",
			Callback = function()
				lockState = not lockState
				lockedDemoSlider:SetDisabled(lockState, "Locked")
			end,
		},
	},
})

local demoConsole = PowerSec:AddConsole({
	Name = "Live Activity Log",
	Description = "Scrolling timestamped OLED monospace console with Copy & Clear.",
	Height = 128,
	MaxLines = 80,
	Lines = {
		{ "TestLib " .. SCRIPT_META.Version .. " initialized cleanly.", "success" },
		{ "Connected to " .. mapName .. " (" .. shortJobId .. ").", "info" },
		{ "Press Ctrl+K or tap the header badge to launch Command Palette.", "info" },
		{ "Latency nominal (" .. tostring(currentPing) .. " ms).", "warning" },
	},
})
PowerSec:AddMultiButton({
	Name = "Console Test",
	Buttons = {
		{ Text = "+ Info", Tone = "prism", Callback = function() demoConsole:Info("Heartbeat synced cleanly.") end },
		{ Text = "+ Success", Tone = "mint", Callback = function() demoConsole:Success("Profile checkpoint verified.") end },
		{ Text = "+ Error", Tone = "rose_prism", Callback = function() demoConsole:Error("Simulated timeout (retry 1/4).") end },
	},
})

local GalleryBtnSec = GalleryTab:AddSection({
	Title = "Aurora Pill Buttons",
	Subtitle = "Use ActionTone = 'ice' | 'mint' | 'cyber' | 'aurora' | 'rose_prism' | 'smoky' | 'prism' | 'green'",
	Icon = "send",
	Badge = "8 Styles",
	Glow = "subtle",
})
for _, entry in ipairs({
	{ name = "Ice Azure Mesh", tone = "ice", ic = "ice", desc = "Electric sky-blue to icy white & champagne." },
	{ name = "Mint Orchid Mesh", tone = "mint", ic = "mint", desc = "Luminous aqua-mint to pastel orchid." },
	{ name = "Cyber Aurora Mesh", tone = "cyber", ic = "violet", desc = "Teal, electric violet & obsidian." },
	{ name = "Aurora Pearl Mesh", tone = "aurora", ic = "aurora", desc = "Soft pearlescent pastel mesh (primary)." },
	{ name = "Rose Prism Outline", tone = "rose_prism", ic = "red", desc = "Dark capsule with mint-butter-rose border." },
	{ name = "Smoky Copper Glass", tone = "smoky", ic = "smoky", desc = "Frosted obsidian with warm copper bloom." },
	{ name = "Prism Dark Outline", tone = "prism", ic = "blue", desc = "Dark capsule with lavender-azure border." },
	{ name = "Emerald Outline", tone = "green", ic = "green", desc = "Dark emerald glass with mint border." },
}) do
	GalleryBtnSec:AddButton({
		Name = entry.name,
		Description = entry.desc,
		Icon = "send",
		IconTone = entry.ic,
		ActionText = "Start Now",
		ActionTone = entry.tone,
		Callback = function()
			notify({ Title = entry.name, Content = "ActionTone = '" .. entry.tone .. "'", Type = "info", Duration = 2, Force = true })
		end,
	})
end

local GalleryTogSec = GalleryTab:AddSection({
	Title = "Frosted Toggles & Luminous Sliders",
	Subtitle = "100% pure concentric Luau capsules — zero external images",
	Icon = "bolt",
	Collapsible = true,
	Glow = "subtle",
})
GalleryTogSec:AddToggle({ Name = "Amber (default)", Tone = "amber", Icon = "bolt", IconTone = "yellow", Default = true })
GalleryTogSec:AddToggle({ Name = "Violet", Tone = "violet", Icon = "sparkle", IconTone = "violet", Default = true })
GalleryTogSec:AddToggle({ Name = "Green", Tone = "green", Icon = "checkcircle", IconTone = "green", Default = false })
GalleryTogSec:AddToggle({ Name = "Aurora", Tone = "aurora", Icon = "crown", IconTone = "violet", Default = true })
GalleryTogSec:AddToggle({ Name = "Cyan", Tone = "cyan", Icon = "compass", IconTone = "blue", Default = true })
GalleryTogSec:AddDivider("Sliders")
GalleryTogSec:AddSlider({ Name = "Violet Capsule", Tone = "violet", Min = 0, Max = 100, Default = 38, Suffix = "%" })
GalleryTogSec:AddSlider({ Name = "Aurora Capsule", Tone = "aurora", Min = 0, Max = 100, Default = 64, Suffix = "%" })
GalleryTogSec:AddSlider({ Name = "Cyan Capsule", Tone = "cyan", Min = 0, Max = 100, Default = 46, Suffix = "%" })

local NotifTab = KitGroup:AddTab({
	Id = "notifications",
	Name = "Notifications",
	Icon = "bell",
	Count = 6,
	Pinned = true,
	Description = "Test compact obsidian-glass toasts, stack corners, and the bell popover.",
})

local ToastSec = NotifTab:AddSection({
	Title = "Compact Toast Tester",
	Subtitle = "244px floating cards with icon tile, tag pill & 2px progress bar",
	Icon = "bell",
	Badge = "Live",
	BadgeTone = "green",
	Glow = "subtle",
})
ToastSec:AddDropdown({
	Name = "Stack Corner",
	Icon = "compass",
	Options = { "BottomRight", "TopRight", "BottomLeft", "TopLeft" },
	Default = "BottomRight",
	Flag = "NotifyPosition",
	Callback = function(pos)
		Window:SetNotifyPosition(pos)
		Window:Notify({ Title = "Corner Updated", Content = "Anchored to " .. tostring(pos) .. ".", Type = "info", Duration = 2.2 })
	end,
})
ToastSec:AddButton({ Name = "Info Toast", Icon = "sparkle", IconTone = "violet", ActionText = "Send", ActionTone = "cyber", Callback = function() Window:Notify({ Title = "Information", Content = "Sync completed normally.", Type = "info" }) end })
ToastSec:AddButton({ Name = "Success Toast", Icon = "checkcircle", IconTone = "green", ActionText = "Send", ActionTone = "green", Callback = function() Window:Notify({ Title = "Saved", Content = "Profile persisted cleanly.", Type = "success" }) end })
ToastSec:AddButton({ Name = "Warning Toast", Icon = "alert", IconTone = "yellow", ActionText = "Send", ActionTone = "smoky", Callback = function() Window:Notify({ Title = "High Ping", Content = "Server latency above 150ms.", Type = "warning" }) end })
ToastSec:AddButton({ Name = "Error Toast", Icon = "close", IconTone = "red", ActionText = "Send", ActionTone = "rose_prism", Callback = function() Window:Notify({ Title = "Retry Needed", Content = "Action timed out.", Type = "error", ActionText = "Retry", OnAction = function() Window:Notify({ Title = "Recovered", Content = "Completed on retry.", Type = "success", Duration = 2 }) end }) end })
ToastSec:AddButton({ Name = "Aurora Toast", Icon = "crown", IconTone = "violet", ActionText = "Preview", ActionTone = "aurora", Callback = function() Window:Notify({ Title = SCRIPT_META.Name, Content = "Dashboard & Auto Farm ready.", Type = "aurora", Icon = "crown", ActionText = "Dashboard", OnAction = function() Window:SelectTab("dashboard") end }) end })
ToastSec:AddButton({
	Name = "Test Stack (4 Toasts)",
	Icon = "rocket",
	IconTone = "green",
	ActionText = "Launch",
	ActionTone = "mint",
	Callback = function()
		Window:Notify({ Title = "Synced", Content = "Config loaded.", Type = "success", Duration = 3.5 })
		task.delay(0.2, function() Window:Notify({ Title = "Map Ready", Content = mapName, Type = "info", Duration = 3.7 }) end)
		task.delay(0.4, function() Window:Notify({ Title = "Ping Check", Content = tostring(currentPing) .. " ms", Type = "warning", Duration = 3.9 }) end)
		task.delay(0.6, function() Window:Notify({ Title = SCRIPT_META.Version, Content = "All modules online.", Type = "aurora", Icon = "crown", ActionText = "Open", Duration = 4.2 }) end)
	end,
})

-- ============================================================================
-- 3. Bottom Settings Nav — Sound Effects, Window Layout, Config JSON & About
-- ============================================================================
local SettingsNav = Window:AddNav({
	Id = "settings",
	Icon = "settings",
	Title = "Settings",
	Subtitle = "Audio & configs",
	Bottom = true,
})

local PrefGroup = SettingsNav:AddGroup({ Id = "prefs", Title = "Preferences" })
local AppearanceTab = PrefGroup:AddTab({
	Id = "appearance",
	Name = "Settings",
	Icon = "settings",
	Pinned = true,
	Description = "Sound effects, UI layout, hotkeys, and JSON config snapshots.",
})

local SoundSec = AppearanceTab:AddSection({
	Title = "Sound Effects",
	Subtitle = "Tactile click, hover, toggle, slider & toast audio feedback",
	Icon = "volume",
	Badge = "Built-in",
	BadgeTone = "green",
	Glow = "subtle",
})
SoundSec:AddToggle({
	Name = "UI Sound Effects",
	Description = "Play soft tactile clicks across all controls.",
	Icon = "volume",
	IconTone = "yellow",
	Tone = "amber",
	Default = true,
	Flag = "UISounds",
	Callback = function(enabled)
		Window:SetSoundsEnabled(enabled)
	end,
})
SoundSec:AddSlider({
	Name = "Sound Volume",
	Description = "Master loudness for UI sounds.",
	Icon = "volume",
	IconTone = "violet",
	Tone = "violet",
	Min = 0,
	Max = 100,
	Default = 65,
	Increment = 5,
	Suffix = "%",
	Flag = "SoundVolume",
	Callback = function(pct)
		Window:SetSoundVolume(pct / 100)
	end,
})
SoundSec:AddDropdown({
	Name = "Sound Profile",
	Description = "Modern (public SFX w/ local fallback), Soft, or Classic (offline).",
	Icon = "sparkle",
	Options = { "Modern", "Soft", "Classic" },
	Default = "Modern",
	Flag = "SoundPreset",
	Callback = function(preset)
		Window:SetSoundPreset(preset)
		Window:PlaySound("success")
	end,
})
SoundSec:AddButton({
	Name = "Preview Chime",
	Icon = "bell",
	IconTone = "green",
	ActionText = "Test SFX",
	ActionTone = "mint",
	Callback = function()
		Window:Notify({ Title = "Audio Active", Content = "Playing active sound profile.", Type = "success", Duration = 2.2 })
	end,
})

local LayoutSec = AppearanceTab:AddSection({
	Title = "Window & Config",
	Subtitle = "Sidebar visibility, hotkey & Flag JSON snapshot",
	Icon = "save",
	Glow = "subtle",
})
LayoutSec:AddToggle({
	Name = "Show Tabs Sidebar",
	Description = "Slide the secondary sidebar open or closed.",
	Icon = "sidebar",
	IconTone = "violet",
	Tone = "violet",
	Default = true,
	Flag = "SidebarOpen",
	Callback = function(open)
		Window:SetSidebarOpen(open)
	end,
})
LayoutSec:AddKeybind({
	Name = "Quick Farm Hotkey",
	Description = "Toggle Auto Farm directly from your keyboard.",
	Icon = "bolt",
	IconTone = "yellow",
	Default = Enum.KeyCode.F,
	Flag = "FarmHotkey",
	Callback = function()
		autoFarmToggle:SetValue(not autoFarmToggle:GetValue())
	end,
})

local watermark = Window:CreateWatermark({
	Text = SCRIPT_META.Name .. " • " .. SCRIPT_META.Version,
	Visible = false,
})
local keybindHud = Window:CreateKeybindList({
	Title = "Active Keybinds",
	Visible = false,
})
Window:AddCommand({
	Title = "Open Power APIs Tab",
	Subtitle = "Preview RangeSlider, Stepper, TagPicker, CopyField & Console",
	Icon = "command",
	Shortcut = "v3.9",
	Callback = function()
		Window:SetVisible(true)
		Window:SelectTab("power_apis")
	end,
})
Window:AddCommand({
	Title = "Append Test Log Entry",
	Subtitle = "Write a live line to the Activity Log console",
	Icon = "terminal",
	Callback = function()
		demoConsole:Success("Triggered via Ctrl+K Command Palette!")
		Window:SelectTab("power_apis")
	end,
})
local configMgr = Window:CreateConfigManager("LunorHub")
local wmLoopToggle = LayoutSec:AddToggle({
	Name = "Floating Watermark HUD",
	Description = "Draggable corner status pill updated via Window:BindToggleLoop().",
	Icon = "sparkle",
	IconTone = "green",
	Tone = "green",
	Default = false,
	Flag = "ShowWatermark",
	Callback = function(on)
		watermark:SetVisible(on)
	end,
})
Window:BindToggleLoop(wmLoopToggle, 1.5, function()
	local up = formatDuration((os.clock and os.clock() or 0) - sessionStart)
	watermark:SetText(SCRIPT_META.Name .. " • " .. SCRIPT_META.Version .. " • " .. tostring(currentPing) .. "ms • " .. up)
end)
LayoutSec:AddToggle({
	Name = "Active Keybinds HUD",
	Description = "Draggable floating panel showing all bound keyboard shortcuts.",
	Icon = "keyboard",
	IconTone = "violet",
	Tone = "violet",
	Default = false,
	Flag = "ShowKeybindList",
	Callback = function(on)
		keybindHud:SetVisible(on)
	end,
})
LayoutSec:AddStepper({
	Name = "UI Zoom Scale",
	Description = "Adjust global interface scale (75% – 130%) via Window:SetScale().",
	Icon = "sliders",
	IconTone = "blue",
	Min = 75,
	Max = 130,
	Step = 5,
	Default = 100,
	Suffix = "%",
	Flag = "UIZoomPercent",
	Callback = function(pct)
		Window:SetScale(pct / 100)
	end,
})
LayoutSec:AddSegmented({
	Name = "Floating Open Button",
	Description = "Draggable mobile/PC pill to reopen the UI after tapping minimize (−).",
	Icon = "compass",
	IconTone = "blue",
	Options = { "WhenHidden", "Always", "Off" },
	Default = "WhenHidden",
	Flag = "FloatingButtonMode",
	Callback = function(mode)
		Window:SetFloatingButton(mode == "Off" and false or mode)
	end,
})

local profileNameInput = LayoutSec:AddInput({
	Name = "Profile Name",
	Description = configMgr.UsingFileSystem and ("Saved under " .. configMgr.Folder .. "/*.json") or "In-memory session profile (Studio fallback).",
	Icon = "folder",
	Placeholder = "default",
	Default = "default",
	Flag = "ActiveProfileName",
})
LayoutSec:AddMultiButton({
	Name = "Config Profile Manager",
	Description = "Save, load, auto-load or reset named flag profiles.",
	Icon = "save",
	IconTone = "green",
	Buttons = {
		{
			Text = "Save",
			Tone = "mint",
			Callback = function()
				local ok, key = configMgr:Save(profileNameInput:GetValue())
				notify({ Title = ok and "Profile Saved" or "Save Failed", Content = "Profile: " .. tostring(key), Type = ok and "success" or "error", Duration = 2.2, Force = true })
			end,
		},
		{
			Text = "Load",
			Tone = "cyber",
			Callback = function()
				local ok, key = configMgr:Load(profileNameInput:GetValue())
				if ok then
					refreshDashboardStats()
				end
				notify({ Title = ok and "Profile Loaded" or "Not Found", Content = tostring(key), Type = ok and "success" or "warning", Duration = 2.2, Force = true })
			end,
		},
		{
			Text = "AutoLoad",
			Tone = "prism",
			Callback = function()
				local key = configMgr:SetAutoLoad(profileNameInput:GetValue())
				notify({ Title = "AutoLoad Set", Content = tostring(key) .. " loads next run.", Type = "info", Duration = 2.2, Force = true })
			end,
		},
		{
			Text = "Reset",
			Tone = "rose_prism",
			Callback = function()
				Window:ResetConfig(false)
				refreshDashboardStats()
				notify({ Title = "Defaults Restored", Content = "All flags reset.", Type = "success", Duration = 2.2, Force = true })
			end,
		},
	},
})

local savedSnapshot = nil
LayoutSec:AddButton({
	Name = "Save Config Snapshot",
	Description = "Capture all current Flag values as JSON.",
	Icon = "save",
	IconTone = "green",
	ActionText = "Save",
	ActionTone = "primary",
	Callback = function()
		savedSnapshot = Window:SaveConfig()
		tryCopyClipboard(savedSnapshot, "Config JSON")
		notify({ Title = "Config Saved", Content = "JSON snapshot stored.", Type = "success", Duration = 2.2, Force = true })
	end,
})
LayoutSec:AddButton({
	Name = "Restore Config Snapshot",
	Description = "Re-apply the last saved JSON snapshot.",
	Icon = "refresh",
	IconTone = "blue",
	ActionText = "Restore",
	ActionTone = "prism",
	Callback = function()
		if not savedSnapshot then
			notify({ Title = "No Snapshot", Content = "Save a snapshot first.", Type = "warning", Duration = 2.2, Force = true })
			return
		end
		Window:LoadConfig(savedSnapshot)
		refreshDashboardStats()
		notify({ Title = "Config Restored", Content = "All flags restored.", Type = "success", Duration = 2.2, Force = true })
	end,
})

local AboutTab = PrefGroup:AddTab({
	Id = "about",
	Name = "About",
	Icon = "books",
	Pinned = true,
	Description = "Script metadata, library version, and counter API integration guide.",
})

local AboutSec = AboutTab:AddSection({
	Title = SCRIPT_META.Name .. " " .. SCRIPT_META.Version,
	Subtitle = "Powered by TestLib open-source UI library",
	Icon = "books",
	Badge = SCRIPT_META.Version,
	Glow = "subtle",
})
AboutSec:AddParagraph({
	Title = "Connecting a Real Global Run Counter",
	Icon = "database",
	Tone = "violet",
	Badge = "Guide",
	Content = "Edit the SCRIPT_META table near line 290 of Example.client.lua. Your own HTTPS counter endpoint (e.g. Cloudflare Worker / Supabase) can return total & today counts and update GlobalRuns on launch. User runs already auto-increment locally when file APIs exist.",
})
AboutSec:AddParagraph({
	Title = "Full Widget Library Included",
	Icon = "grid",
	Tone = "green",
	Badge = "17 Widgets",
	Content = "Bundle.lua still exports every chart & bento card (HeroMetricCard, TabbedTable, CashflowCard, AreaChartCard, SegmentedDonutCard, SpotlightCard, TileDeckCard, BannerCard, CardGrid, StatRow) plus standalone Library:CreateTabsBar().",
})

-- Initialize live Active Modules counter with defaults
refreshDashboardStats()

Window:Notify({
	Title = SCRIPT_META.Name .. " " .. SCRIPT_META.Version,
	Content = "Loaded on " .. mapName .. " • Run #" .. formatNumber(userRuns),
	Type = "success",
	Duration = 3.2,
})
