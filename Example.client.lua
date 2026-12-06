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

-- Create the open-source Lunor UI window with the custom 2-column TabsBar (NavigationBar + TabsSidebar).
-- For a standalone 336x640 TabsBar without the content panel, use Library:CreateTabsBar({ ... }).
local C = Library.Theme.Colors

local Window = Library:CreateWindow({
	Title = "Lunor UI",
	ToggleKey = Enum.KeyCode.RightShift,
	SidebarOpen = true,
})

-- ============================================================================
-- 1. Dashboard Nav (Default) — Modern dark KPI, Charts, QuickActions, Table & Strip
-- ============================================================================
local Dashboard = Window:AddNav({
	Id = "dashboard",
	Icon = "grid",
	Title = "Dashboard",
	Subtitle = "Overview & workspaces",
	Default = true,
})

local MainGroup = Dashboard:AddGroup({ Id = "main", Title = "Main" })
local Overview = MainGroup:AddTab({
	Id = "overview",
	Name = "Overview",
	Icon = "home",
	Count = 4,
	Pinned = true,
	HideHeader = true,
	HideBreadcrumb = true,
	Default = true,
})

local stats = Overview:AddStatRow({
	{
		Title = "Active Players",
		Icon = "users",
		Value = "1,284",
		Subtitle = "+14.2% vs yesterday",
		Chart = "blue",
		Ratio = 0.74,
	},
	{
		Title = "Server Health",
		Icon = "pulse",
		Caption = "Global uptime SLA",
		Value = "99.4",
		Suffix = "%",
		Chart = "green",
		Ratio = 0.88,
		Tiers = { "Low", "Good", "Peak" },
		ActiveTier = 3,
	},
	{
		Title = "Memory Usage",
		Icon = "database",
		Chart = "segments",
		Metrics = {
			{ Label = "Assets", Value = "412", Unit = "MB" },
			{ Label = "Physics", Value = "168", Unit = "MB" },
			{ Label = "Scripts", Value = "94", Unit = "MB" },
		},
		Weights = { 0.56, 0.28, 0.16 },
	},
	{
		Title = "Match Modes",
		Icon = "pie",
		Value = "84%",
		Chart = "donut",
		BannerTitle = "All regions optimal",
		Segments = {
			{ ratio = 52, color = C.green },
			{ ratio = 32, color = C.blue },
			{ ratio = 16, color = C.yellow },
		},
		Legend = {
			{ Text = "Ranked • 52%", Tone = "green" },
			{ Text = "Casual • 32%", Tone = "blue" },
			{ Text = "Co-op • 16%", Tone = "yellow" },
		},
	},
}, 172)

local serverRows = {
	{
		Title = "US East — Virginia",
		Subtitle = "node-us-01 • v3.0",
		Badge = "US",
		Tone = "green",
		Values = { "482 / 600", "28 ms" },
		Status = "Optimal",
		StatusTone = "green",
	},
	{
		Title = "EU Central — Frankfurt",
		Subtitle = "node-eu-04 • v3.0",
		Badge = "EU",
		Tone = "blue",
		Values = { "364 / 500", "41 ms" },
		Status = "Healthy",
		StatusTone = "blue",
	},
	{
		Title = "Middle East — Jeddah",
		Subtitle = "node-me-02 • v3.0",
		Badge = "ME",
		Tone = "yellow",
		Values = { "296 / 350", "52 ms" },
		Status = "Busy",
		StatusTone = "yellow",
	},
	{
		Title = "Asia Pacific — Tokyo",
		Subtitle = "node-ap-07 • v2.9",
		Badge = "AP",
		Tone = "red",
		Values = { "142 / 400", "89 ms" },
		Status = "Updating",
		StatusTone = "red",
	},
}

local refreshTick = 0
local grid
grid = Overview:AddDashboardGrid({
	Height = 268,
	Charts = {
		{
			Title = "Frame Rate",
			Icon = "pulse",
			Value = "60 FPS",
			Subtitle = "16.4 ms avg",
			Kind = "wave",
		},
		{
			Title = "Requests / min",
			Icon = "analytics",
			Value = "342",
			Subtitle = "Last 12 checks",
			Kind = "bars",
			Values = { 5, 8, 11, 9, 13, 10, 7, 12, 14, 11, 9, 13 },
		},
	},
	QuickActions = {
		Title = "Quick Actions",
		Actions = {
			{
				Name = "Refresh Metrics",
				Icon = "refresh",
				Callback = function()
					refreshTick += 1
					local players = 1240 + (refreshTick * 37) % 240
					local formatted = string.format("%d,%03d", math.floor(players / 1000), players % 1000)
					local ratio = math.clamp(players / 1600, 0.35, 0.96)
					stats[1]:SetValue(formatted)
					stats[1]:SetRatio(ratio, true)
					stats[2]:SetRatio(0.84 + (refreshTick % 4) * 0.03, true)
					grid.Charts[2]:SetValue(tostring(310 + (refreshTick * 29) % 140))
					grid.Charts[2]:SetValues({
						6 + refreshTick % 4,
						9,
						12 - refreshTick % 3,
						10,
						14,
						11,
						8 + refreshTick % 5,
						13,
						12,
						10,
						11,
						14 - refreshTick % 4,
					})
					Window:Notify({
						Title = "Metrics Refreshed",
						Content = "Updated KPI cards and live chart series.",
						Type = "success",
						Duration = 2.5,
					})
				end,
			},
			{
				Name = "Add Server Row",
				Icon = "plus",
				Callback = function()
					local n = #serverRows + 1
					local entry = {
						Title = "Region Node #" .. n,
						Subtitle = "auto-scaled • v3.0",
						Badge = "N" .. n,
						Tone = "blue",
						Values = { "64 / 250", "34 ms" },
						Status = "Healthy",
						StatusTone = "blue",
					}
					table.insert(serverRows, entry)
					grid.Table:SetRows(serverRows)
					Window:Notify({
						Title = "Row Added",
						Content = entry.Title .. " appended to table.",
						Type = "info",
						Duration = 2.5,
					})
				end,
			},
			{
				Name = "Toggle Sidebar",
				Icon = "sidebar",
				Callback = function()
					Window:ToggleSidebar()
				end,
			},
			{
				Name = "Export Config",
				Icon = "save",
				Callback = function()
					print(Window:SaveConfig())
					Window:Notify({
						Title = "Config Saved",
						Content = "Exported JSON snapshot to output.",
						Type = "success",
						Duration = 2.5,
					})
				end,
			},
		},
	},
	Table = {
		Title = "Active Servers",
		Columns = { "Region", "Players", "Ping", "Status" },
		Rows = serverRows,
		OnRowClick = function(row)
			Window:Notify({
				Title = row.Title,
				Content = "Status: " .. tostring(row.Status) .. " • " .. tostring(row.Subtitle or ""),
				Duration = 2.5,
			})
		end,
	},
})

local moduleItems = {
	{ Title = "Matchmaking", Subtitle = "Enabled • 24 queues", Icon = "users", Tone = "blue", Active = true },
	{ Title = "Live Telemetry", Subtitle = "Streaming metrics", Icon = "analytics", Tone = "green", Active = true },
	{ Title = "Inventory Sync", Subtitle = "DataStore v2 ready", Icon = "database", Tone = "yellow", Active = true },
	{ Title = "Seasonal Event", Subtitle = "Standby mode", Icon = "star", Tone = "red", Active = false },
}

local strip
local function renderStrip()
	for _, item in moduleItems do
		item.Callback = function()
			item.Active = not item.Active
			item.Subtitle = item.Active and "Enabled • active" or "Paused • standby"
			renderStrip()
			Window:Notify({
				Title = item.Title,
				Content = item.Active and "Module enabled." or "Module paused.",
				Type = item.Active and "success" or "warning",
				Duration = 2,
			})
		end
	end
	strip:SetItems(moduleItems)
end

strip = Overview:AddCardStrip({
	Title = "Feature Modules",
	ActionLabel = "Add Module",
	Footer = { "Pure Luau Instances", "Collapsible TabsBar + Widgets", "TestLib v" .. Library.Version },
	Items = moduleItems,
	OnAction = function()
		local idx = #moduleItems + 1
		table.insert(moduleItems, {
			Title = "Module #" .. idx,
			Subtitle = "Enabled • custom",
			Icon = "layers",
			Tone = "blue",
			Active = true,
		})
		renderStrip()
		Window:Notify({ Title = "Module Added", Content = "Added Module #" .. idx .. " to strip.", Type = "success" })
	end,
})
renderStrip()

-- Secondary tab under Dashboard > Main
local AnalyticsTab = MainGroup:AddTab({
	Id = "analytics",
	Name = "Analytics",
	Icon = "analytics",
	Count = 3,
	Pinned = true,
	Description = "Standalone KPI cards, dual charts, and event table widgets.",
})

AnalyticsTab:AddStatRow({
	{ Title = "Daily Sessions", Icon = "users", Value = "18.4K", Subtitle = "+8.6% this week", Chart = "blue", Ratio = 0.81 },
	{ Title = "Retention (D7)", Icon = "heart", Value = "46.2", Suffix = "%", Chart = "green", Ratio = 0.64 },
	{ Title = "Avg. Ping", Icon = "pulse", Value = "38", Suffix = "ms", Subtitle = "Across 4 regions" },
}, 148)

AnalyticsTab:AddChartRow({
	{
		Title = "Bandwidth Trend",
		Icon = "wave",
		Value = "142 KB/s",
		Subtitle = "Downstream waveform",
		Kind = "wave",
	},
	{
		Title = "Hourly Signups",
		Icon = "analytics",
		Value = "612",
		Subtitle = "Peak at 21:00 UTC",
		Kind = "bars",
		Values = { 3, 5, 4, 8, 12, 15, 13, 9, 11, 14, 16, 12 },
	},
}, 138)

AnalyticsTab:AddTable({
	Title = "Recent Events",
	Columns = { "Event", "Source", "Latency", "Result" },
	Rows = {
		{ Title = "Profile Save", Subtitle = "DataService", Badge = "DB", Tone = "green", Values = { "Server #2", "18 ms" }, Status = "OK", StatusTone = "green" },
		{ Title = "Purchase Receipt", Subtitle = "Marketplace", Badge = "MK", Tone = "blue", Values = { "Server #1", "44 ms" }, Status = "Verified", StatusTone = "blue" },
		{ Title = "Queue Rebalance", Subtitle = "Matchmaker", Badge = "MM", Tone = "yellow", Values = { "Global", "92 ms" }, Status = "Queued", StatusTone = "yellow" },
	},
})

-- Editable & Reorderable group showcasing the user's custom TabsBar actions
local Workspaces = Dashboard:AddGroup({
	Id = "workspaces",
	Title = "Workspaces",
	Prefix = "Workspace",
	Editable = true,
	Addable = true,
	AddLabel = "Add workspace",
	OnAdd = function(group)
		local num = #group.tabs + 1
		local newTab = group:AddTab({
			Name = "Workspace " .. num,
			Icon = "folder",
			Count = 0,
			Description = "Dynamically created editable tab. Hover its row in the sidebar to reorder or remove.",
		})
		local sec = newTab:AddSection("Workspace Settings")
		sec:AddParagraph({
			Title = "Editable TabsBar Demo",
			Content = "This tab was added from the sidebar footer button. Hover the row to move it up/down or delete it.",
		})
		sec:AddToggle({ Name = "Pinned to quick list", Default = false })
		sec:AddButton({
			Name = "Increment tab counter",
			Callback = function()
				newTab:SetCount((newTab.Count or 0) + 1)
			end,
		})
		newTab:Select()
	end,
})

local function makeWorkspaceTab(id, name, icon, count, note)
	local t = Workspaces:AddTab({
		Id = id,
		Name = name,
		Icon = icon,
		Count = count,
		Description = note,
	})
	local s = t:AddSection("Details")
	s:AddParagraph({ Title = name, Content = note })
	s:AddToggle({ Name = "Auto-sync layout", Default = true })
	s:AddButton({
		Name = "Bump badge count",
		Callback = function()
			t:SetCount((t.Count or 0) + 1)
		end,
	})
	return t
end

makeWorkspaceTab("lobby_ui", "Lobby HUD", "layers", 6, "Hover this row in the sidebar to reorder (▲/▼) or remove (×).")
makeWorkspaceTab("shop_ui", "Item Shop", "star", 12, "Catalog interface cards, pricing tiers, and bundle previews.")
makeWorkspaceTab("notes_ui", "Release Notes", "file", 3, "Changelog checklists and rollout switches for upcoming builds.")

-- ============================================================================
-- 2. Components Nav — Full Elements.lua showcase
-- ============================================================================
local Components = Window:AddNav({
	Id = "components",
	Icon = "layers",
	Title = "Components",
	Subtitle = "Interactive UI controls",
	Badge = 8,
})

local InputsGroup = Components:AddGroup({ Id = "inputs", Title = "Controls" })
local BasicControls = InputsGroup:AddTab({
	Id = "basic_controls",
	Name = "Input Controls",
	Icon = "edit",
	Count = 8,
	Pinned = true,
	Description = "Every standard form control included in Elements.lua with Flag-based JSON config export.",
})

local FormSec = BasicControls:AddSection("General Inputs")
FormSec:AddParagraph({
	Title = "Open-Source Component Kit",
	Content = "All controls support live callbacks, Flag identifiers for Window:SaveConfig() / LoadConfig(), and instant search from the header bar.",
})
FormSec:AddToggle({
	Name = "Enable Notifications",
	Description = "Display slide-in toast alerts and log them in the header bell popover.",
	Default = true,
	Flag = "Notifications",
})
FormSec:AddSlider({
	Name = "Refresh Interval",
	Description = "Seconds between automatic background updates.",
	Min = 1,
	Max = 60,
	Default = 15,
	Increment = 1,
	Suffix = "s",
	Flag = "RefreshInterval",
})
FormSec:AddDropdown({
	Name = "Default Region",
	Options = { "US East", "EU Central", "Middle East", "Asia Pacific" },
	Default = "Middle East",
	Flag = "DefaultRegion",
})
FormSec:AddDropdown({
	Name = "Visible Columns",
	Options = { "Region", "Players", "Ping", "Status" },
	Default = { "Region", "Players", "Status" },
	Multi = true,
	Flag = "VisibleColumns",
})
FormSec:AddInput({
	Name = "Project Name",
	Placeholder = "Enter title...",
	Default = "Lunor UI",
	Flag = "ProjectName",
})
FormSec:AddKeybind({
	Name = "Quick Action Key",
	Default = Enum.KeyCode.F,
	Flag = "QuickActionKey",
	Callback = function()
		Window:Notify({ Title = "Keybind Pressed", Content = "Quick Action hotkey triggered.", Duration = 2.5 })
	end,
})
FormSec:AddLabel("Tip: Try searching any control name in the top-right Search bar.")

local NotifTab = InputsGroup:AddTab({
	Id = "notifications",
	Name = "Notifications",
	Icon = "bell",
	Count = 4,
	Pinned = true,
	Description = "Trigger styled toast alerts and inspect history inside the top-right bell menu.",
})

local ToastSec = NotifTab:AddSection("Toast Variants")
ToastSec:AddButton({
	Name = "Info Toast",
	Description = "Default blue accent indicator bar.",
	Callback = function()
		Window:Notify({ Title = "Information", Content = "Background sync completed normally.", Type = "info" })
	end,
})
ToastSec:AddButton({
	Name = "Success Toast",
	Description = "Green accent confirmation bar.",
	Callback = function()
		Window:Notify({ Title = "Saved", Content = "All changes were persisted cleanly.", Type = "success" })
	end,
})
ToastSec:AddButton({
	Name = "Warning Toast",
	Description = "Yellow accent alert bar.",
	Callback = function()
		Window:Notify({ Title = "High Load", Content = "Region queue reached 85% capacity.", Type = "warning" })
	end,
})
ToastSec:AddButton({
	Name = "Error Toast",
	Description = "Red accent failure bar.",
	Callback = function()
		Window:Notify({ Title = "Connection Lost", Content = "Retrying endpoint in 5 seconds.", Type = "error" })
	end,
})

-- ============================================================================
-- 3. Directory Nav — Team & Moderation views
-- ============================================================================
local Directory = Window:AddNav({
	Id = "directory",
	Icon = "users",
	Title = "Directory",
	Subtitle = "Roles & audit logs",
})

local TeamGroup = Directory:AddGroup({
	Id = "team_views",
	Title = "Views",
	Prefix = "View",
	Editable = true,
	Addable = true,
	AddLabel = "Add view",
})

local MembersTab = TeamGroup:AddTab({
	Id = "members",
	Name = "Members",
	Icon = "shield",
	Count = 4,
	Pinned = true,
	Description = "Sample directory table with initials badges and status pills.",
})

MembersTab:AddTable({
	Title = "Project Contributors",
	Columns = { "Member", "Role", "Last Active", "Status" },
	Rows = {
		{ Title = "Sami Al-Harbi", Subtitle = "@sami_dev", Badge = "SA", Tone = "blue", Values = { "Lead UI", "Just now" }, Status = "Online", StatusTone = "green" },
		{ Title = "Nadia Mansour", Subtitle = "@nadia_lua", Badge = "NM", Tone = "green", Values = { "Systems", "12m ago" }, Status = "Online", StatusTone = "green" },
		{ Title = "Omar Khalid", Subtitle = "@omark", Badge = "OK", Tone = "yellow", Values = { "QA Tester", "2h ago" }, Status = "Away", StatusTone = "yellow" },
		{ Title = "Lina Tarek", Subtitle = "@linat", Badge = "LT", Tone = "red", Values = { "Audio", "1d ago" }, Status = "Offline", StatusTone = "red" },
	},
})

-- ============================================================================
-- 4. Bottom Settings Nav — Window preferences, Config JSON, About
-- ============================================================================
local SettingsNav = Window:AddNav({
	Id = "settings",
	Icon = "settings",
	Title = "Settings",
	Subtitle = "Library configuration",
	Bottom = true,
})

local PrefGroup = SettingsNav:AddGroup({ Id = "prefs", Title = "Preferences" })
local AppearanceTab = PrefGroup:AddTab({
	Id = "appearance",
	Name = "Appearance",
	Icon = "settings",
	Pinned = true,
	Description = "Window layout controls and JSON configuration snapshots.",
})

local LayoutSec = AppearanceTab:AddSection("Window & Config")
LayoutSec:AddToggle({
	Name = "Show Tabs Sidebar",
	Description = "Collapse the secondary sidebar for a wide full-canvas view.",
	Default = true,
	Flag = "SidebarOpen",
	Callback = function(open)
		Window:SetSidebarOpen(open)
	end,
})

local savedSnapshot = nil
LayoutSec:AddButton({
	Name = "Save Config Snapshot",
	Description = "Store current Flag values using Window:SaveConfig().",
	Callback = function()
		savedSnapshot = Window:SaveConfig()
		print("[TestLib Config]", savedSnapshot)
		Window:Notify({ Title = "Snapshot Saved", Content = "JSON config captured.", Type = "success" })
	end,
})
LayoutSec:AddButton({
	Name = "Restore Config Snapshot",
	Description = "Re-apply the last saved JSON snapshot via Window:LoadConfig().",
	Callback = function()
		if not savedSnapshot then
			Window:Notify({ Title = "No Snapshot", Content = "Save a snapshot first.", Type = "warning" })
			return
		end
		Window:LoadConfig(savedSnapshot)
		Window:Notify({ Title = "Config Restored", Content = "Flags updated from JSON.", Type = "success" })
	end,
})

local AboutTab = PrefGroup:AddTab({
	Id = "about",
	Name = "About",
	Icon = "books",
	Pinned = true,
	Description = "Architecture and standalone TabsBar usage.",
})

local AboutSec = AboutTab:AddSection("TestLib v" .. Library.Version)
AboutSec:AddParagraph({
	Title = "Modular & Standalone",
	Content = "8 clean pure-Instance Luau modules (Theme, Util, Icons, Charts, TabsBar, Elements, Widgets, Library) bundled deterministically into Bundle.lua via build_bundle.py.",
})
AboutSec:AddParagraph({
	Title = "Standalone TabsBar",
	Content = "Need only the 2-column collapsible navigation & editable tabs sidebar? Call Library:CreateTabsBar({ Navs = { ... } }) to mount it standalone without a content pane.",
})

Window.NavChanged:Connect(function(id)
	print("Nav:", id)
end)

Window.TabChanged:Connect(function(id)
	print("Tab:", id)
end)

Window:Notify({
	Title = "Lunor UI Ready",
	Content = "Press RightShift to toggle the window.",
	Type = "success",
	Duration = 3.5,
})
