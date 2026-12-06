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
-- 1. Dashboard Nav (Default) — Aurora Hero Card, Tabbed Table, Cashflow, Area, Donut & Banner
-- ============================================================================
local Dashboard = Window:AddNav({
	Id = "dashboard",
	Icon = "grid",
	Title = "Dashboard",
	Subtitle = "Modern bento cards",
	Default = true,
})

local MainGroup = Dashboard:AddGroup({ Id = "main", Title = "Main" })
local Overview = MainGroup:AddTab({
	Id = "overview",
	Name = "Overview",
	Icon = "home",
	Count = 6,
	Pinned = true,
	HideHeader = true,
	HideBreadcrumb = true,
	Default = true,
})

-- Row 1: Aurora Hero Metric Card (left) + Tabbed Filterable Data Table (right)
Overview:AddBentoRow({
	Height = 294,
	Gap = 12,
	Columns = {
		{
			Weight = 0.44,
			Build = function(slot)
				return slot:AddHeroMetricCard({
					Glow = "aurora",
					Monogram = "S",
					Caption = "Sales Expert",
					Title = "Total Sales",
					Prefix = "$",
					Labels = { "SAT", "SUN", "MON", "TUE", "WED", "THU", "FRI" },
					Ranges = {
						{
							Label = "Last Month",
							Value = "16,765.34",
							Breakdown = {
								{ Label = "Gamepasses", Value = "$10,065.23", Delta = "87.2%", Up = true },
								{ Label = "Dev Products", Value = "$5,721.63", Delta = "21.7%", Up = false },
								{ Label = "UGC Store", Value = "$1,268.18", Delta = "1.9%", Up = false },
							},
							Series = { 16, 30, 22, 27, 32, 22, 18, 15, 29, 34, 46 },
						},
						{
							Label = "This Quarter",
							Value = "48,920.10",
							Breakdown = {
								{ Label = "Gamepasses", Value = "$29,410.00", Delta = "64.5%", Up = true },
								{ Label = "Dev Products", Value = "$14,190.40", Delta = "12.4%", Up = true },
								{ Label = "UGC Store", Value = "$5,319.70", Delta = "4.1%", Up = false },
							},
							Series = { 22, 26, 35, 31, 40, 38, 44, 49, 46, 54, 62 },
						},
						{
							Label = "Year to Date",
							Value = "142,380.95",
							Breakdown = {
								{ Label = "Gamepasses", Value = "$86,120.50", Delta = "92.8%", Up = true },
								{ Label = "Dev Products", Value = "$41,080.15", Delta = "31.2%", Up = true },
								{ Label = "UGC Store", Value = "$15,180.30", Delta = "8.6%", Up = true },
							},
							Series = { 12, 18, 24, 29, 27, 36, 42, 48, 52, 59, 68 },
						},
					},
					OnRangeChange = function(sel)
						Window:Notify({
							Title = "Period Updated",
							Content = "Showing metrics for " .. sel.Label .. ".",
							Duration = 2,
						})
					end,
					OnMenu = function()
						Window:Notify({
							Title = "Total Sales Card",
							Content = "Click the range pill to cycle Last Month / Quarter / YTD.",
							Duration = 2.5,
						})
					end,
				})
			end,
		},
		{
			Weight = 0.56,
			Build = function(slot)
				return slot:AddTabbedTable({
					Title = "Advances",
					Icon = "filter",
					Tabs = { "All", "Active", "Paid" },
					DefaultTab = "All",
					DefaultSelected = 2,
					RowHeight = 34,
					Columns = { "Advance Date", "Amount", "Channel", "Status" },
					Rows = {
						{ Title = "May 05, 2026", Values = { "$500.00", "DevEx Studio" }, Status = "Pending", Category = "Active", StatusTone = "yellow" },
						{ Title = "Apr 27, 2026", Values = { "$2,500.00", "Creator Payout" }, Status = "Active", Category = "Active", StatusTone = "violet" },
						{ Title = "Mar 31, 2026", Values = { "$1,900.00", "UGC Royalties" }, Status = "Paid", Category = "Paid", StatusTone = "green" },
						{ Title = "Feb 28, 2026", Values = { "$2,500.00", "Storefront" }, Status = "Paid", Category = "Paid", StatusTone = "green" },
						{ Title = "Dec 22, 2025", Values = { "$1,500.00", "Seasonal Pass" }, Status = "Paid", Category = "Paid", StatusTone = "green" },
						{ Title = "Nov 03, 2025", Values = { "$5,000.00", "Creator Payout" }, Status = "Paid", Category = "Paid", StatusTone = "green" },
					},
					OnRowClick = function(row)
						Window:Notify({
							Title = row.Title,
							Content = (row.Values[1] or "") .. " • " .. tostring(row.Status or ""),
							Duration = 2,
						})
					end,
				})
			end,
		},
	},
})

-- Row 2: Diverging Cashflow Bars + Glowing Purple Area Chart + Gapped Segmented Donut
Overview:AddBentoRow({
	Height = 228,
	Gap = 12,
	Columns = {
		{
			Weight = 0.37,
			Build = function(slot)
				return slot:AddCashflowCard({
					Title = "Cashflow",
					Selected = 4,
					SeriesLabels = { "Inflow", "Outflow" },
					Data = {
						{ Label = "May", Period = "May, 2026", Inflow = 620.40, Outflow = 310.20 },
						{ Label = "Jun", Period = "June, 2026", Inflow = 470.15, Outflow = 195.80 },
						{ Label = "Jul", Period = "July, 2026", Inflow = 540.90, Outflow = 415.00 },
						{ Label = "Aug", Period = "August, 2026", Inflow = 765.23, Outflow = 289.58 },
						{ Label = "Sep", Period = "September, 2026", Inflow = 510.60, Outflow = 340.12 },
						{ Label = "Oct", Period = "October, 2026", Inflow = 640.00, Outflow = 245.50 },
					},
				})
			end,
		},
		{
			Weight = 0.40,
			Build = function(slot)
				return slot:AddAreaChartCard({
					Title = "Pulse Index",
					Subtitle = "LUNR",
					DefaultRange = 3,
					Ranges = {
						{
							Label = "1D",
							Value = "$176.40",
							Delta = "0.42%",
							Up = true,
							Values = { 44, 46, 43, 49, 52, 50, 54, 53, 58, 55, 61, 60, 64, 62, 66, 65, 68 },
						},
						{
							Label = "3M",
							Value = "$171.85",
							Delta = "3.14%",
							Up = true,
							Values = { 26, 29, 25, 34, 38, 32, 41, 45, 42, 48, 52, 46, 55, 59, 54, 61, 58 },
						},
						{
							Label = "6M",
							Value = "$178.02",
							Delta = "0.19%",
							Up = true,
							Values = { 20, 24, 18, 28, 22, 34, 30, 42, 39, 52, 58, 54, 66, 62, 74, 71, 80, 86, 68, 50, 56, 47, 52, 44, 48, 36, 44, 39, 49, 42 },
						},
						{
							Label = "1Y",
							Value = "$194.20",
							Delta = "14.8%",
							Up = true,
							Values = { 14, 18, 22, 19, 27, 35, 32, 44, 49, 45, 58, 63, 60, 72, 69, 77, 84, 81, 88 },
						},
						{
							Label = "5Y",
							Value = "$162.10",
							Delta = "1.24%",
							Up = false,
							Values = { 55, 62, 58, 70, 74, 66, 61, 69, 64, 58, 53, 60, 56, 49, 52, 46, 48 },
						},
					},
					PrimaryAction = {
						Name = "Buy",
						Callback = function()
							Window:Notify({ Title = "Primary Action", Content = "Executed Buy action callback.", Type = "success", Duration = 2 })
						end,
					},
					SecondaryAction = {
						Name = "Sell",
						Callback = function()
							Window:Notify({ Title = "Secondary Action", Content = "Executed Sell action callback.", Duration = 2 })
						end,
					},
				})
			end,
		},
		{
			Weight = 0.23,
			Build = function(slot)
				return slot:AddSegmentedDonutCard({
					DefaultPage = 3,
					Diameter = 124,
					Thickness = 10,
					Pages = {
						{ Caption = "Mar, 2026", Subtitle = "Expenses", Value = "$1,840.20" },
						{ Caption = "Apr, 2026", Subtitle = "Expenses", Value = "$2,110.00" },
						{
							Caption = "May, 2026",
							Subtitle = "Expenses",
							Value = "$2,324.56",
							Segments = {
								{ ratio = 20, color = Color3.fromHex("#C084FC") },
								{ ratio = 14, color = Color3.fromHex("#6D28D9") },
								{ ratio = 22, color = Color3.fromHex("#A855F7") },
								{ ratio = 16, color = Color3.fromHex("#8B5CF6") },
								{ ratio = 15, color = Color3.fromHex("#4C1D95") },
								{ ratio = 13, color = Color3.fromHex("#7C3AED") },
							},
						},
						{ Caption = "Jun, 2026", Subtitle = "Expenses", Value = "$1,962.80" },
						{ Caption = "Jul, 2026", Subtitle = "Expenses", Value = "$2,498.15" },
					},
				})
			end,
		},
	},
})

-- Row 3: Sleek Bottom Banner Card (Image 1 Chartly / Revenue Rate style)
local bannerPeriods = { "Jan 2026 - Dec 2026", "Jul 2025 - Jun 2026", "All Time (2024–2026)" }
local bannerIdx = 1
local bannerCard
bannerCard = Overview:AddBannerCard({
	Caption = "Chartly",
	Title = "Revenue Rate",
	Badges = {
		{ Text = "+24.8% YoY", Tone = "green" },
		{ Text = "Live Sync", Tone = "violet" },
	},
	ActionLabel = bannerPeriods[1],
	OnAction = function()
		bannerIdx = (bannerIdx % #bannerPeriods) + 1
		bannerCard:SetActionLabel(bannerPeriods[bannerIdx])
		Window:Notify({ Title = "Range Changed", Content = bannerPeriods[bannerIdx], Duration = 2 })
	end,
})

-- ============================================================================
-- Tab 2: Cards & Wallet (Spotlight Card Carousel + 2-Row Tile Deck + Billing)
-- ============================================================================
local WalletTab = MainGroup:AddTab({
	Id = "cards_wallet",
	Name = "Cards & Wallet",
	Icon = "card",
	Count = 3,
	Pinned = true,
	HideHeader = true,
})

local spotlightHandle
WalletTab:AddBentoRow({
	Height = 296,
	Gap = 12,
	Columns = {
		{
			Weight = 0.41,
			Build = function(slot)
				spotlightHandle = slot:AddSpotlightCard({
					Title = "Featured cards",
					DefaultIndex = 2,
					Cards = {
						{
							Label = "Reserve",
							Value = "$1,420",
							CodeLabel = "Card number",
							Code = "4912 3308 9765 5433",
							MetaLeft = "Exp 09/27",
							MetaRight = "CVV 768",
							ColorStart = Color3.fromHex("#13284A"),
							ColorMid = C.blue,
							ColorEnd = Color3.fromHex("#93C5FD"),
						},
						{
							Label = "Balance",
							Value = "$2,877",
							CodeLabel = "Card number",
							Code = "5467 8755 1237 5686",
							MetaLeft = "Exp 03/28",
							MetaRight = "CVV 284",
						},
						{
							Label = "Rewards",
							Value = "$894",
							CodeLabel = "Card number",
							Code = "7568 2352 6241 4410",
							MetaLeft = "Exp 11/28",
							MetaRight = "CVV 519",
							ColorStart = Color3.fromHex("#3A1038"),
							ColorMid = C.pink,
							ColorEnd = C.peach,
						},
					},
					Actions = {
						{
							Name = "Hide",
							Icon = "eyeoff",
							Primary = true,
							Callback = function()
								local hidden = spotlightHandle:ToggleMasked()
								Window:Notify({
									Title = hidden and "Details Hidden" or "Details Visible",
									Content = hidden and "Card numbers masked." or "Card numbers revealed.",
									Duration = 2,
								})
							end,
						},
						{
							Name = "Freeze",
							Icon = "freeze",
							Callback = function()
								Window:Notify({ Title = "Card Frozen", Content = "Temporary lock toggled.", Type = "warning", Duration = 2 })
							end,
						},
						{
							Name = "Settings",
							Icon = "settings",
							Callback = function()
								Window:SelectNav("settings")
							end,
						},
					},
				})
				return spotlightHandle
			end,
		},
		{
			Weight = 0.59,
			Build = function(slot)
				return slot:AddTileDeckCard({
					Title = "Home",
					Caption = "Main Account ▾",
					Value = "$8,458.25",
					BadgeText = "Z",
					SectionTitle = "Transactions",
					ViewAllLabel = "View all",
					OnViewAll = function()
						Window:Notify({ Title = "Transactions", Content = "Showing all recent entries below.", Duration = 2 })
					end,
					Items = {
						{ Title = "Storefront", Subtitle = "- $23.50", Monogram = "M", BadgeBg = Color3.fromHex("#1F4B2C"), BadgeFg = Color3.fromHex("#FCD34D") },
						{ Title = "Cloud Host", Subtitle = "- $52.30", Icon = "bolt", BadgeBg = Color3.fromHex("#134B8A"), BadgeFg = Color3.fromHex("#FDE047") },
						{ Title = "Asset Market", Subtitle = "- $67.99", Monogram = "a", BadgeBg = Color3.fromHex("#F5F5F7"), BadgeFg = Color3.fromHex("#111115") },
						{ Title = "Audio Pack", Subtitle = "- $38.45", Icon = "star", BadgeBg = Color3.fromHex("#D97706"), BadgeFg = Color3.fromHex("#FEF08A") },
						{ Title = "CDN Edge", Subtitle = "- $18.75", Monogram = "U", BadgeBg = Color3.fromHex("#1B1B22"), BadgeFg = Color3.fromHex("#F5F5F7") },
						{ Title = "Dev Payout", Subtitle = "+ $245.00", Icon = "check", Positive = true, BadgeBg = Color3.fromHex("#105B35"), BadgeFg = Color3.fromHex("#86EFAC") },
					},
					Actions = {
						{ Name = "Add", Icon = "plus", Primary = true, Callback = function() Window:Notify({ Title = "Add Entry", Content = "Opened quick entry callback.", Type = "success", Duration = 2 }) end },
						{ Name = "Exchange", Icon = "exchange", Callback = function() Window:Notify({ Title = "Exchange", Content = "Triggered transfer callback.", Duration = 2 }) end },
						{ Name = "Schedule", Icon = "calendar", Callback = function() Window:Notify({ Title = "Schedule", Content = "No scheduled payouts.", Duration = 2 }) end },
						{ Name = "Insights", Icon = "pie", Callback = function() Window:SelectTab("overview") end },
					},
				})
			end,
		},
	},
})

WalletTab:AddTabbedTable({
	Title = "Billing & invoice",
	Icon = "file",
	Height = 290,
	RowHeight = 42,
	Tabs = { "All", "Paid", "Pending" },
	DefaultSelected = 0,
	Columns = { "Date", "Invoice", "Provider", "Status" },
	Rows = {
		{ Title = "12 May", Subtitle = "INV_036859", Values = { "$860.00", "TechVista Inc." }, Status = "Pending", Category = "Pending", StatusTone = "yellow" },
		{ Title = "16 May", Subtitle = "INV_0745671", Values = { "$1,634.99", "GreenLeaf" }, Status = "Paid", Category = "Paid", StatusTone = "green" },
		{ Title = "24 May", Subtitle = "INV_086963", Values = { "$435.00", "WildWave" }, Status = "Paid", Category = "Paid", StatusTone = "green" },
		{ Title = "25 May", Subtitle = "INV_024568", Values = { "$1,233.00", "TechVista Inc." }, Status = "Paid", Category = "Paid", StatusTone = "green" },
	},
})

-- ============================================================================
-- Tab 3: Classic Widgets (backwards-compatible upgraded StatRow, ChartRow & CardStrip)
-- ============================================================================
local AnalyticsTab = MainGroup:AddTab({
	Id = "analytics",
	Name = "Classic Widgets",
	Icon = "analytics",
	Count = 3,
	Pinned = true,
	Description = "Backwards-compatible StatRow, ChartRow, and CardStrip upgraded to the new dark glass style.",
})

AnalyticsTab:AddStatRow({
	{ Title = "Active Players", Icon = "users", Value = "1,284", Subtitle = "+14.2% vs yesterday", Chart = "violet", Ratio = 0.74 },
	{ Title = "Server Health", Icon = "pulse", Caption = "Uptime SLA", Value = "99.4", Suffix = "%", Chart = "green", Ratio = 0.88, Tiers = { "Low", "Good", "Peak" }, ActiveTier = 3 },
	{
		Title = "Memory Usage",
		Icon = "database",
		Value = "674",
		Suffix = "MB",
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
			{ ratio = 52, color = C.accentLight },
			{ ratio = 32, color = C.accent },
			{ ratio = 16, color = C.green },
		},
		Legend = {
			{ Text = "Ranked • 52%", Tone = "violet" },
			{ Text = "Casual • 32%", Color = C.accent },
			{ Text = "Co-op • 16%", Tone = "green" },
		},
	},
}, 172)

AnalyticsTab:AddChartRow({
	{ Title = "Frame Rate", Icon = "wave", Value = "60 FPS", Subtitle = "16.4 ms avg", Kind = "wave" },
	{ Title = "Requests / min", Icon = "analytics", Value = "612", Subtitle = "Peak at 21:00 UTC", Kind = "bars", Values = { 4, 6, 5, 9, 12, 15, 13, 9, 11, 14, 16, 12 } },
}, 136)

local moduleItems = {
	{ Title = "Matchmaking", Subtitle = "Enabled • 24 queues", Icon = "users", Tone = "violet", Active = true },
	{ Title = "Live Telemetry", Subtitle = "Streaming metrics", Icon = "analytics", Tone = "green", Active = true },
	{ Title = "Inventory Sync", Subtitle = "DataStore v2 ready", Icon = "database", Tone = "yellow", Active = true },
	{ Title = "Seasonal Event", Subtitle = "Standby mode", Icon = "star", Tone = "pink", Active = false },
}
local strip
local function renderStrip()
	for _, item in moduleItems do
		item.Callback = function()
			item.Active = not item.Active
			item.Subtitle = item.Active and "Enabled • active" or "Paused • standby"
			renderStrip()
		end
	end
	strip:SetItems(moduleItems)
end
strip = AnalyticsTab:AddCardStrip({
	Title = "Feature Modules",
	ActionLabel = "Add Module",
	Footer = { "Pure Luau Instances", "Collapsible TabsBar + Bento Cards", "TestLib v" .. Library.Version },
	Items = moduleItems,
	OnAction = function()
		local idx = #moduleItems + 1
		table.insert(moduleItems, { Title = "Module #" .. idx, Subtitle = "Enabled • custom", Icon = "layers", Tone = "violet", Active = true })
		renderStrip()
	end,
})
renderStrip()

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
			Count = 3,
			Badge = "Draft",
			BadgeTone = "violet",
			Description = "Dynamically created editable workspace. Hover its row in the sidebar to reorder (▲/▼) or remove (×).",
		})
		newTab:AddBannerCard({
			Caption = "Dynamic Workspace #" .. num,
			Title = "Ready to customize",
			Icon = "sparkle",
			Shimmer = true,
			ActionLabel = "Editable Tab",
			Badges = {
				{ Text = "Live Sync", Tone = "green" },
				{ Text = "3 Templates", Tone = "violet" },
			},
		})
		newTab:AddCardGrid({
			Title = "Starter Templates",
			Subtitle = "Pick a layout preset for this workspace",
			Icon = "grid",
			Columns = 3,
			CardHeight = 132,
			Items = {
				{
					Id = "tpl_bento",
					Title = "Bento Analytics",
					Subtitle = "Hero metric, diverging bars, and area chart row.",
					Icon = "analytics",
					Tone = "violet",
					Tag = "Preset",
					Meta = "4 cards",
					Toggleable = true,
					Active = true,
					ActionText = "Apply",
					ActiveActionText = "Selected",
				},
				{
					Id = "tpl_store",
					Title = "Catalog Grid",
					Subtitle = "Filterable 3-column storefront with live discounts.",
					Icon = "bag",
					Tone = "emerald",
					Tag = "Shop",
					Meta = "6 items",
					Toggleable = true,
					ActionText = "Apply",
					ActiveActionText = "Selected",
				},
				{
					Id = "tpl_form",
					Title = "Settings Panel",
					Subtitle = "Flag-backed toggles, sliders, and JSON snapshots.",
					Icon = "settings",
					Tone = "blue",
					Tag = "Config",
					Meta = "8 inputs",
					Toggleable = true,
					ActionText = "Apply",
					ActiveActionText = "Selected",
				},
			},
			OnItemClick = function(item)
				Window:Notify({ Title = "Template Updated", Content = item.Title .. " applied to " .. newTab.Name .. ".", Type = "success", Duration = 2.5 })
			end,
		})
		local sec = newTab:AddSection({
			Title = "Workspace Settings",
			Subtitle = "Editable TabsBar item controls",
			Icon = "folder",
			Badge = "New",
			BadgeTone = "green",
			Collapsible = true,
			Glow = "subtle",
		})
		sec:AddToggle({
			Name = "Auto-sync layout",
			Description = "Automatically persist card order inside this workspace.",
			Icon = "refresh",
			IconTone = "green",
			Default = true,
		})
		sec:AddButton({
			Name = "Increment tab counter",
			Description = "Triggers the animated counter pill pop inside TabsBar.",
			Icon = "plus",
			IconTone = "violet",
			ActionText = "+1 Count",
			ActionTone = "primary",
			Callback = function()
				newTab:SetCount((newTab.Count or 0) + 1)
			end,
		})
		newTab:Select()
	end,
})

-- 1) Lobby HUD workspace tab
local LobbyTab = Workspaces:AddTab({
	Id = "lobby_ui",
	Name = "Lobby HUD",
	Icon = "layers",
	Count = 6,
	Badge = "6 Active",
	BadgeTone = "green",
	Description = "Toggle on-screen HUD widgets, preview anchor zones, and hover the sidebar row to reorder (▲/▼).",
})

LobbyTab:AddStatRow({
	{
		Title = "Active Widgets",
		Icon = "layers",
		Value = "5 / 6",
		Subtitle = "Safe-area compliant",
		Chart = "violet",
		Ratio = 0.83,
	},
	{
		Title = "HUD Scale",
		Icon = "pulse",
		Caption = "Viewport Fit",
		Value = "100",
		Suffix = "%",
		Chart = "green",
		Ratio = 0.68,
		Tiers = { "75%", "100%", "125%" },
		ActiveTier = 2,
	},
	{
		Title = "Render Budget",
		Icon = "bolt",
		Value = "0.42",
		Suffix = "ms",
		Chart = "segments",
		Metrics = {
			{ Label = "Topbar", Value = "0.14", Unit = "ms" },
			{ Label = "Radar", Value = "0.18", Unit = "ms" },
			{ Label = "Feed", Value = "0.10", Unit = "ms" },
		},
		Weights = { 0.34, 0.42, 0.24 },
	},
	{
		Title = "Screen Free",
		Icon = "pie",
		Value = "88%",
		Chart = "donut",
		BannerTitle = "Zero overlap detected",
		Segments = {
			{ ratio = 88, color = C.green },
			{ ratio = 8, color = C.accentLight },
			{ ratio = 4, color = C.blue },
		},
		Legend = {
			{ Text = "Canvas • 88%", Tone = "green" },
			{ Text = "HUD • 8%", Tone = "violet" },
			{ Text = "Alerts • 4%", Color = C.blue },
		},
	},
}, 168)

LobbyTab:AddCardGrid({
	Title = "HUD Modules",
	Subtitle = "Click any module card to enable or hide it live",
	Icon = "grid",
	Columns = 3,
	CardHeight = 136,
	Filters = { "All", "Core", "Combat" },
	Items = {
		{
			Id = "hud_timer",
			Title = "Match Timer",
			Subtitle = "Top-center round countdown & score pill.",
			Category = "Core",
			Icon = "history",
			Tone = "violet",
			Tag = "Top",
			Meta = "0.06 ms",
			Toggleable = true,
			Active = true,
			ActionText = "Show",
			ActiveActionText = "Visible",
		},
		{
			Id = "hud_currency",
			Title = "Currency Pill",
			Subtitle = "Live cash balance with quick add button.",
			Category = "Core",
			Icon = "card",
			Tone = "yellow",
			Tag = "Left",
			Meta = "0.08 ms",
			Toggleable = true,
			Active = true,
			ActionText = "Show",
			ActiveActionText = "Visible",
		},
		{
			Id = "hud_radar",
			Title = "Minimap Radar",
			Subtitle = "Rotating objective & teammate tracker.",
			Category = "Combat",
			Icon = "compass",
			Tone = "blue",
			Tag = "Corner",
			Meta = "0.18 ms",
			Toggleable = true,
			Active = true,
			ActionText = "Show",
			ActiveActionText = "Visible",
		},
		{
			Id = "hud_quests",
			Title = "Quest Tracker",
			Subtitle = "Collapsible daily challenge progress rows.",
			Category = "Core",
			Icon = "checkcircle",
			Tone = "emerald",
			Tag = "Right",
			Meta = "0.05 ms",
			Toggleable = true,
			Active = true,
			ActionText = "Show",
			ActiveActionText = "Visible",
		},
		{
			Id = "hud_feed",
			Title = "Action Ticker",
			Subtitle = "Animated event & elimination slide feed.",
			Category = "Combat",
			Icon = "bolt",
			Tone = "red",
			Tag = "Top-R",
			Meta = "0.05 ms",
			Toggleable = true,
			Active = true,
			ActionText = "Show",
			ActiveActionText = "Visible",
		},
		{
			Id = "hud_emotes",
			Title = "Quick Emotes",
			Subtitle = "Radial wheel bound to B or touch chip.",
			Category = "Core",
			Icon = "sparkle",
			Tone = "neutral",
			Tag = "Bottom",
			Meta = "Standby",
			Toggleable = true,
			Active = false,
			ActionText = "Show",
			ActiveActionText = "Visible",
		},
	},
	OnItemClick = function(item, active)
		Window:Notify({
			Title = item.Title,
			Content = active and "Module enabled in Lobby HUD." or "Module hidden from Lobby HUD.",
			Type = active and "success" or "info",
			Duration = 2.2,
		})
	end,
})

local LobbySec = LobbyTab:AddSection({
	Title = "Layout Preferences",
	Subtitle = "Responsive scaling & mobile safe-area options",
	Icon = "settings",
	Badge = "Synced",
	BadgeTone = "green",
	Collapsible = true,
	Glow = "subtle",
})
LobbySec:AddToggle({
	Name = "Auto-sync layout",
	Description = "Mirror anchor positions across desktop and mobile viewports.",
	Icon = "refresh",
	IconTone = "green",
	Default = true,
})
LobbySec:AddSlider({
	Name = "Global HUD Scale",
	Description = "Adjust UIScale multiplier for all active lobby widgets.",
	Icon = "layers",
	IconTone = "violet",
	Min = 75,
	Max = 125,
	Default = 100,
	Increment = 5,
	Suffix = "%",
})
LobbySec:AddButton({
	Name = "Bump badge count",
	Description = "Increment the Lobby HUD counter pill with spring animation.",
	Icon = "plus",
	IconTone = "blue",
	ActionText = "+1 Count",
	ActionTone = "primary",
	Callback = function()
		LobbyTab:SetCount((LobbyTab.Count or 0) + 1)
	end,
})

-- 2) Item Shop workspace tab (rich interactive storefront redesign)
local ShopTab = Workspaces:AddTab({
	Id = "shop_ui",
	Name = "Item Shop",
	Icon = "bag",
	Count = 12,
	Badge = "Synced",
	BadgeTone = "green",
	Description = "Interactive storefront catalog cards, live flash-sale pricing, and recent purchase activity.",
})

ShopTab:AddStatRow({
	{
		Title = "Catalog Items",
		Icon = "bag",
		Value = "12",
		Subtitle = "+3 added this season",
		Chart = "violet",
		Ratio = 0.78,
	},
	{
		Title = "Conversion Rate",
		Icon = "pulse",
		Caption = "Storefront SLA",
		Value = "6.8",
		Suffix = "%",
		Chart = "green",
		Ratio = 0.74,
		Tiers = { "Low", "Avg", "Peak" },
		ActiveTier = 3,
	},
	{
		Title = "Revenue Mix",
		Icon = "tag",
		Value = "48.2K",
		Suffix = "R$",
		Chart = "segments",
		Metrics = {
			{ Label = "Bundles", Value = "24", Unit = "K" },
			{ Label = "Passes", Value = "15", Unit = "K" },
			{ Label = "Skins", Value = "9.2", Unit = "K" },
		},
		Weights = { 0.50, 0.31, 0.19 },
	},
	{
		Title = "Featured Share",
		Icon = "pie",
		Value = "75%",
		Chart = "donut",
		BannerTitle = "Flash sale ready",
		Segments = {
			{ ratio = 45, color = C.accentLight },
			{ ratio = 30, color = C.accent },
			{ ratio = 25, color = C.green },
		},
		Legend = {
			{ Text = "Bundles • 45%", Tone = "violet" },
			{ Text = "Passes • 30%", Color = C.accent },
			{ Text = "Skins • 25%", Tone = "green" },
		},
	},
}, 168)

local function formatRobux(amount)
	local n = math.max(1, math.floor(amount + 0.5))
	local s = tostring(n)
	local formatted = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
	if string.sub(formatted, 1, 1) == "," then
		formatted = string.sub(formatted, 2)
	end
	return "R$ " .. formatted
end

local shopCatalog = {
	{
		Id = "vip_pass",
		Title = "VIP Season Pass",
		Subtitle = "Exclusive tag, 2× daily rewards & bonus crate keys.",
		Category = "Passes",
		Icon = "crown",
		Tone = "aurora",
		Tag = "Popular",
		BasePrice = 499,
		Price = "R$ 499",
		Shimmer = true,
		Toggleable = true,
		Active = true,
		ActionText = "Feature",
		ActiveActionText = "Featured",
	},
	{
		Id = "obsidian_bundle",
		Title = "Obsidian Bundle",
		Subtitle = "4-piece matte carbon gear set with weapon trail.",
		Category = "Bundles",
		Icon = "box",
		Tone = "violet",
		Tag = "Best Value",
		BasePrice = 1250,
		Price = "R$ 1,250",
		Toggleable = true,
		Active = false,
		ActionText = "Feature",
		ActiveActionText = "Featured",
	},
	{
		Id = "phantom_aura",
		Title = "Phantom Aura",
		Subtitle = "Animated dark-glass halo & reactive footsteps.",
		Category = "Skins",
		Icon = "sparkle",
		Tone = "blue",
		Tag = "Limited",
		BasePrice = 650,
		Price = "R$ 650",
		Toggleable = true,
		Active = false,
		ActionText = "Preview",
		ActiveActionText = "Active",
	},
	{
		Id = "luck_boost",
		Title = "2× Luck Boost",
		Subtitle = "60-minute server-wide drop rate multiplier.",
		Category = "Passes",
		Icon = "bolt",
		Tone = "emerald",
		Tag = "Live",
		BasePrice = 199,
		Price = "R$ 199",
		Toggleable = true,
		Active = true,
		ActionText = "Enable",
		ActiveActionText = "Active",
	},
	{
		Id = "starter_kit",
		Title = "Creator Starter Kit",
		Subtitle = "Starter coins, sprint coil & 3 cosmetic crates.",
		Category = "Bundles",
		Icon = "bag",
		Tone = "yellow",
		Tag = "New",
		BasePrice = 350,
		Price = "R$ 350",
		Toggleable = true,
		Active = false,
		ActionText = "Feature",
		ActiveActionText = "Featured",
	},
	{
		Id = "mythic_tags",
		Title = "Mythic Tag Pack",
		Subtitle = "Custom gradient chat prefix & profile frame.",
		Category = "Skins",
		Icon = "tag",
		Tone = "red",
		Tag = "Rare",
		BasePrice = 420,
		Price = "R$ 420",
		Toggleable = true,
		Active = false,
		ActionText = "Preview",
		ActiveActionText = "Active",
	},
}

local shopGrid = ShopTab:AddCardGrid({
	Title = "Featured Catalog",
	Subtitle = "Filter tiers or click any item card to toggle status",
	Icon = "bag",
	Columns = 3,
	CardHeight = 144,
	Filters = { "All", "Bundles", "Passes", "Skins" },
	Items = shopCatalog,
	OnItemClick = function(item, active)
		Window:Notify({
			Title = item.Title,
			Content = (active and "Spotlight enabled • " or "Moved to standard • ") .. tostring(item.Price),
			Type = active and "success" or "info",
			Duration = 2.5,
		})
	end,
})

ShopTab:AddBentoRow({
	Height = 296,
	Gap = 12,
	Columns = {
		{
			Weight = 1.08,
			Build = function(slot)
				local ctrl = slot:AddSection({
					Title = "Shop Controls",
					Subtitle = "Live pricing & catalog sync",
					Icon = "settings",
					Badge = "Synced",
					BadgeTone = "green",
					Glow = "subtle",
				})
				ctrl:AddToggle({
					Name = "Auto-sync catalog",
					Description = "Push price & bundle updates to live servers.",
					Icon = "refresh",
					IconTone = "green",
					Default = true,
					Flag = "ShopAutoSync",
				})
				ctrl:AddSlider({
					Name = "Flash sale discount",
					Description = "Recalculates every catalog card price live.",
					Icon = "tag",
					IconTone = "violet",
					Min = 0,
					Max = 50,
					Default = 0,
					Increment = 5,
					Suffix = "%",
					Flag = "ShopDiscount",
					Callback = function(pct)
						local mult = 1 - (pct / 100)
						for _, it in shopCatalog do
							it.Price = formatRobux(it.BasePrice * mult)
						end
						shopGrid:UpdatePrices(function(it)
							return formatRobux(it.BasePrice * mult)
						end)
					end,
				})
				ctrl:AddButton({
					Name = "Bump badge count",
					Description = "Test the spring counter pop in TabsBar.",
					Icon = "plus",
					IconTone = "blue",
					ActionText = "+1 Count",
					ActionTone = "primary",
					Callback = function()
						ShopTab:SetCount((ShopTab.Count or 0) + 1)
						Window:Notify({
							Title = "Badge Updated",
							Content = "Item Shop count is now " .. tostring(ShopTab.Count) .. ".",
							Type = "success",
							Duration = 2,
						})
					end,
				})
				return ctrl
			end,
		},
		{
			Weight = 1.0,
			Build = function(slot)
				return slot:AddTabbedTable({
					Title = "Recent Orders",
					Icon = "card",
					RowHeight = 46,
					Tabs = { "All", "Passes", "Bundles" },
					DefaultSelected = 1,
					Columns = { "Item", "Price", "Buyer", "Status" },
					Rows = {
						{ Title = "VIP Season Pass", Values = { "R$ 499", "@zayd" }, Status = "Paid", Category = "Passes", StatusTone = "green" },
						{ Title = "Obsidian Bundle", Values = { "R$ 1,250", "@nadia" }, Status = "Paid", Category = "Bundles", StatusTone = "green" },
						{ Title = "2× Luck Boost", Values = { "R$ 199", "@omar" }, Status = "Active", Category = "Passes", StatusTone = "violet" },
						{ Title = "Creator Starter", Values = { "R$ 350", "@lina" }, Status = "Pending", Category = "Bundles", StatusTone = "yellow" },
					},
				})
			end,
		},
	},
})

-- 3) Release Notes workspace tab
local NotesTab = Workspaces:AddTab({
	Id = "notes_ui",
	Name = "Release Notes",
	Icon = "rocket",
	Count = 3,
	Badge = "v" .. Library.Version,
	BadgeTone = "violet",
	Description = "Changelog history, rollout toggles, and highlights for the latest TestLib build.",
})

NotesTab:AddBannerCard({
	Caption = "TestLib v" .. Library.Version,
	Title = "Motion & CardGrid",
	Icon = "rocket",
	Shimmer = true,
	ActionLabel = "Dec 2026",
	Badges = {
		{ Text = "+Animations", Tone = "violet" },
		{ Text = "Stable", Tone = "green" },
	},
	OnAction = function()
		Window:Notify({ Title = "Build Info", Content = "Running TestLib v" .. Library.Version .. " (Dec 2026).", Type = "info", Duration = 2.5 })
	end,
})

NotesTab:AddTabbedTable({
	Title = "Changelog",
	Icon = "file",
	Height = 250,
	RowHeight = 40,
	Tabs = { "All", "Added", "Polish" },
	DefaultSelected = 1,
	Columns = { "Update", "Module", "Impact", "Type" },
	Rows = {
		{ Title = "Filterable CardGrid widget", Subtitle = "Responsive 2/3/4-column cards", Values = { "Widgets.lua", "High" }, Status = "Added", Category = "Added", StatusTone = "green" },
		{ Title = "Spring motion & ripple suite", Subtitle = "Toggles, popovers, bell & badges", Values = { "Util.lua", "High" }, Status = "Added", Category = "Added", StatusTone = "green" },
		{ Title = "Sliding sidebar drawer", Subtitle = "Smooth width collapse tween", Values = { "Library.lua", "Medium" }, Status = "Polish", Category = "Polish", StatusTone = "violet" },
		{ Title = "Mobile badge & label legibility", Subtitle = "AutoLocalize off + larger sizes", Values = { "TabsBar.lua", "High" }, Status = "Polish", Category = "Polish", StatusTone = "blue" },
	},
})

local NotesSec = NotesTab:AddSection({
	Title = "Rollout Switches",
	Subtitle = "Feature preview flags for upcoming builds",
	Icon = "shield",
	Badge = "Synced",
	BadgeTone = "green",
	Collapsible = true,
	Glow = "subtle",
})
NotesSec:AddToggle({
	Name = "Enable spring animations",
	Description = "Smooth Back/Exponential transitions on popovers, tabs & controls.",
	Icon = "sparkle",
	IconTone = "violet",
	Default = true,
})
NotesSec:AddButton({
	Name = "Bump badge count",
	Description = "Increment the Release Notes sidebar badge with a pop effect.",
	Icon = "plus",
	IconTone = "green",
	ActionText = "+1 Count",
	Callback = function()
		NotesTab:SetCount((NotesTab.Count or 0) + 1)
	end,
})

-- ============================================================================
-- 2. Components Nav — Upgraded Glass Section Content Cards + Elements.lua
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
	Description = "Upgraded glass-bordered section cards with icon tiles, hover rails, spring animations, and JSON flags.",
})

local FormSec = BasicControls:AddSection({
	Title = "General Inputs",
	Subtitle = "Flag-backed form controls with JSON config support",
	Icon = "filter",
	Badge = "8 Active",
	Collapsible = true,
	Glow = "subtle",
})
FormSec:AddParagraph({
	Title = "Open-Source Component Kit",
	Content = "All controls support live callbacks, Flag identifiers for Window:SaveConfig() / LoadConfig(), and instant search from the header bar.",
	Icon = "sparkle",
	Tone = "violet",
	Badge = "v" .. Library.Version,
})
FormSec:AddToggle({
	Name = "Enable Notifications",
	Description = "Display compact obsidian toast alerts and log them in the header bell popover.",
	Icon = "bell",
	IconTone = "yellow",
	Tone = "amber",
	Default = true,
	Flag = "Notifications",
})
local timerSlider
timerSlider = FormSec:AddSlider({
	Name = "Refresh Interval",
	Description = "Only 38min left",
	Eyebrow = "SIBLING SQUAD",
	Icon = "history",
	IconTone = "violet",
	Tone = "violet",
	Min = 0,
	Max = 60,
	Default = 38,
	Increment = 1,
	Suffix = "m",
	Flag = "RefreshInterval",
	Callback = function(v)
		if timerSlider then
			timerSlider:SetDescription("Only " .. tostring(v) .. "min left")
		end
	end,
})
FormSec:AddDropdown({
	Name = "Default Region",
	Icon = "compass",
	Options = { "US East", "EU Central", "Middle East", "Asia Pacific" },
	Default = "Middle East",
	Flag = "DefaultRegion",
})
FormSec:AddDropdown({
	Name = "Visible Columns",
	Icon = "layers",
	Options = { "Date", "Amount", "Channel", "Status" },
	Default = { "Date", "Amount", "Status" },
	Multi = true,
	Flag = "VisibleColumns",
})
FormSec:AddInput({
	Name = "Project Name",
	Icon = "edit",
	Placeholder = "Enter title...",
	Default = "Lunor UI",
	Flag = "ProjectName",
})
FormSec:AddKeybind({
	Name = "Quick Action Key",
	Icon = "bolt",
	IconTone = "yellow",
	Default = Enum.KeyCode.F,
	Flag = "QuickActionKey",
	Callback = function()
		Window:Notify({ Title = "Keybind Pressed", Content = "Quick Action hotkey triggered.", Duration = 2.5 })
	end,
})
FormSec:AddLabel("Tip: Try searching any control name in the top-right Search bar.")

local ToggleSliderSec = BasicControls:AddSection({
	Title = "Frosted Toggles & Luminous Sliders",
	Subtitle = "Tactile backlit glass switches with dot-matrix grip & glowing capsule sliders",
	Icon = "sparkle",
	Badge = "New v" .. Library.Version,
	BadgeTone = "accent",
	Glow = "subtle",
})
ToggleSliderSec:AddToggle({
	Name = "Amber Glass Switch",
	Description = "Warm backlit orange core with frosted dot-grip capsule (default).",
	Icon = "bolt",
	IconTone = "yellow",
	Tone = "amber",
	Default = true,
	Flag = "ToggleAmber",
})
ToggleSliderSec:AddToggle({
	Name = "Violet Glass Switch",
	Description = "Electric violet backlit core matching dashboard accents.",
	Icon = "sparkle",
	IconTone = "violet",
	Tone = "violet",
	Default = true,
	Flag = "ToggleViolet",
})
ToggleSliderSec:AddToggle({
	Name = "Emerald Glass Switch",
	Description = "Fresh mint-green backlit switch for live/sync states.",
	Icon = "checkcircle",
	IconTone = "green",
	Tone = "green",
	Default = false,
	Flag = "ToggleGreen",
})
ToggleSliderSec:AddToggle({
	Name = "Aurora Glass Switch",
	Description = "Orchid-pink glass switch matching the Total Sales spotlight.",
	Icon = "crown",
	IconTone = "violet",
	Tone = "aurora",
	Default = true,
	Flag = "ToggleAurora",
})
ToggleSliderSec:AddDivider("Sliders")
ToggleSliderSec:AddSlider({
	Name = "Session Timer",
	Description = "Iridescent lavender capsule with soft trailing glow.",
	Icon = "sparkle",
	IconTone = "violet",
	Tone = "violet",
	Min = 0,
	Max = 100,
	Default = 18,
	Suffix = "%",
	Flag = "SliderViolet",
})
ToggleSliderSec:AddSlider({
	Name = "Aurora Glow",
	Description = "Pink-violet capsule intensity slider with pitch-mapped audio ticks.",
	Icon = "crown",
	IconTone = "violet",
	Tone = "aurora",
	Min = 0,
	Max = 100,
	Default = 64,
	Suffix = "%",
	Flag = "SliderAurora",
})
ToggleSliderSec:AddSlider({
	Name = "Coolant Output",
	Description = "Electric aqua luminous pill slider.",
	Icon = "compass",
	IconTone = "blue",
	Tone = "cyan",
	Min = 0,
	Max = 100,
	Default = 46,
	Suffix = "%",
	Flag = "SliderCyan",
})

local BtnStyleSec = BasicControls:AddSection({
	Title = "Aurora Pill Buttons",
	Subtitle = "Full-capsule mesh & iridescent gradient-outline buttons with send icon",
	Icon = "send",
	Badge = "8 Styles",
	Glow = "subtle",
})
BtnStyleSec:AddButton({
	Name = "Ice Azure Mesh",
	Description = "Electric sky-blue to icy white & warm champagne gradient pill.",
	Icon = "send",
	IconTone = "blue",
	ActionText = "Start Now",
	ActionTone = "ice",
	Callback = function()
		Window:Notify({ Title = "Ice Mesh", Content = "Azure champagne pill pressed.", Type = "info", Duration = 2.4 })
	end,
})
BtnStyleSec:AddButton({
	Name = "Mint Orchid Mesh",
	Description = "Luminous aqua-mint fading into soft pastel orchid.",
	Icon = "sparkle",
	IconTone = "green",
	ActionText = "Start Now",
	ActionTone = "mint",
	Callback = function()
		Window:Notify({ Title = "Mint Mesh", Content = "Aqua-orchid pill pressed.", Type = "success", Duration = 2.4 })
	end,
})
BtnStyleSec:AddButton({
	Name = "Cyber Aurora Mesh",
	Description = "Teal, electric violet & deep obsidian glass capsule.",
	Icon = "bolt",
	IconTone = "violet",
	ActionText = "Start Now",
	ActionTone = "cyber",
	Callback = function()
		Window:Notify({ Title = "Cyber Mesh", Content = "Teal-violet pill pressed.", Type = "aurora", Duration = 2.4 })
	end,
})
BtnStyleSec:AddButton({
	Name = "Rose Prism Outline",
	Description = "Pitch-dark pill with mint-butter-rose gradient border.",
	Icon = "crown",
	IconTone = "red",
	ActionText = "Start Now",
	ActionTone = "rose_prism",
	Callback = function()
		Window:Notify({ Title = "Rose Prism", Content = "Iridescent outline pill pressed.", Type = "aurora", Duration = 2.4 })
	end,
})
BtnStyleSec:AddButton({
	Name = "Smoky Copper Glass",
	Description = "Matte frosted obsidian with soft sage, copper & plum bloom.",
	Icon = "layers",
	IconTone = "yellow",
	ActionText = "Start Now",
	ActionTone = "smoky",
	Callback = function()
		Window:Notify({ Title = "Smoky Glass", Content = "Warm frosted pill pressed.", Type = "warning", Duration = 2.4 })
	end,
})
BtnStyleSec:AddButton({
	Name = "Prism Dark Outline",
	Description = "Obsidian capsule with lavender-to-azure hairline stroke (default).",
	Icon = "compass",
	IconTone = "blue",
	ActionText = "Start Now",
	ActionTone = "prism",
	Callback = function()
		Window:Notify({ Title = "Prism Outline", Content = "Default iridescent pill pressed.", Type = "info", Duration = 2.4 })
	end,
})

local NotifTab = InputsGroup:AddTab({
	Id = "notifications",
	Name = "Notifications",
	Icon = "bell",
	Count = 6,
	Pinned = true,
	Description = "Trigger styled obsidian-glass toasts, test corner anchoring, and inspect the bell popover.",
})

local ToastSec = NotifTab:AddSection({
	Title = "Toast Variants",
	Subtitle = "Obsidian glass toasts with tinted wash, icon tile, tag pill & inset progress",
	Icon = "bell",
	Badge = "Live",
	BadgeTone = "green",
	Glow = "subtle",
})
ToastSec:AddDropdown({
	Name = "Stack Corner",
	Description = "Choose which corner floating notifications appear in.",
	Icon = "compass",
	Options = { "BottomRight", "TopRight", "BottomLeft", "TopLeft" },
	Default = "BottomRight",
	Flag = "NotifyPosition",
	Callback = function(pos)
		Window:SetNotifyPosition(pos)
		Window:Notify({ Title = "Position Updated", Content = "Toasts now anchor to " .. tostring(pos) .. ".", Type = "info", Duration = 2.5 })
	end,
})
ToastSec:AddDivider("Variants")
ToastSec:AddButton({
	Name = "Info Toast",
	Description = "Soft electric-violet top wash, sparkle icon tile & tag pill.",
	Icon = "sparkle",
	IconTone = "violet",
	ActionText = "Send",
	ActionTone = "accent",
	Callback = function()
		Window:Notify({ Title = "Information", Content = "Background sync completed normally.", Type = "info" })
	end,
})
ToastSec:AddButton({
	Name = "Success Toast",
	Description = "Emerald glass wash with check-circle icon tile.",
	Icon = "checkcircle",
	IconTone = "green",
	ActionText = "Send",
	ActionTone = "green",
	Callback = function()
		Window:Notify({ Title = "Saved", Content = "All changes were persisted cleanly.", Type = "success" })
	end,
})
ToastSec:AddButton({
	Name = "Warning Toast",
	Description = "Warm amber glass wash with alert icon tile.",
	Icon = "alert",
	IconTone = "yellow",
	ActionText = "Send",
	ActionTone = "smoky",
	Callback = function()
		Window:Notify({ Title = "High Load", Content = "Region queue reached 85% capacity.", Type = "warning" })
	end,
})
ToastSec:AddButton({
	Name = "Error Toast",
	Description = "Soft crimson glass wash with inline Retry action pill.",
	Icon = "close",
	IconTone = "red",
	ActionText = "Send",
	ActionTone = "rose_prism",
	Callback = function()
		Window:Notify({
			Title = "Connection Lost",
			Content = "Could not reach sync endpoint.",
			Type = "error",
			ActionText = "Retry",
			OnAction = function()
				Window:Notify({ Title = "Reconnected", Content = "Session restored in 120 ms.", Type = "success", Duration = 2.5 })
			end,
		})
	end,
})
ToastSec:AddButton({
	Name = "Aurora Spotlight Toast",
	Description = "Matches the Total Sales aurora gradient with action button.",
	Icon = "crown",
	IconTone = "violet",
	ActionText = "Preview",
	ActionTone = "primary",
	Callback = function()
		Window:Notify({
			Title = "Season Pass Live",
			Content = "12 catalog cards & flash-sale pricing are active.",
			Type = "aurora",
			Icon = "crown",
			ActionText = "Open Shop",
			Duration = 5,
			OnAction = function()
				Window:SelectTab("shop_ui")
			end,
		})
	end,
})
ToastSec:AddButton({
	Name = "Test All (Burst)",
	Description = "Stagger a stack of 4 live toasts to inspect spacing and cap.",
	Icon = "rocket",
	IconTone = "green",
	ActionText = "Launch",
	ActionTone = "primary",
	Callback = function()
		Window:Notify({ Title = "Synced", Content = "Workspace profile up to date.", Type = "success", Duration = 4 })
		task.delay(0.22, function()
			Window:Notify({ Title = "Build Ready", Content = "Bundle compiled with zero warnings.", Type = "info", Duration = 4.2 })
		end)
		task.delay(0.44, function()
			Window:Notify({ Title = "Rate Limit", Content = "Approaching 85% request quota.", Type = "warning", Duration = 4.4 })
		end)
		task.delay(0.66, function()
			Window:Notify({
				Title = "Season Pass Live",
				Content = "Flash-sale rewards unlocked.",
				Type = "aurora",
				Icon = "crown",
				ActionText = "Open Shop",
				Duration = 4.8,
				OnAction = function()
					Window:SelectTab("shop_ui")
				end,
			})
		end)
	end,
})

-- ============================================================================
-- 3. Directory Nav — Filterable Team Table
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
	Description = "Filterable tabbed directory card with selected-row highlight and dot status pills.",
})

MembersTab:AddTabbedTable({
	Title = "Project Contributors",
	Icon = "users",
	Height = 310,
	RowHeight = 44,
	Tabs = { "All", "Online", "Away" },
	DefaultSelected = 1,
	Columns = { "Member", "Role", "Last Active", "Status" },
	Rows = {
		{ Title = "Sami Al-Harbi", Subtitle = "@sami_dev", Values = { "Lead UI", "Just now" }, Status = "Online", Category = "Online", StatusTone = "green" },
		{ Title = "Nadia Mansour", Subtitle = "@nadia_lua", Values = { "Systems", "12m ago" }, Status = "Online", Category = "Online", StatusTone = "green" },
		{ Title = "Omar Khalid", Subtitle = "@omark", Values = { "QA Tester", "2h ago" }, Status = "Away", Category = "Away", StatusTone = "yellow" },
		{ Title = "Lina Tarek", Subtitle = "@linat", Values = { "Audio", "1d ago" }, Status = "Offline", Category = "Away", StatusTone = "red" },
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

local SoundSec = AppearanceTab:AddSection({
	Title = "Sound Effects",
	Subtitle = "Tactile click, hover, toggle, slider & notification audio feedback",
	Icon = "volume",
	Badge = "Built-in",
	BadgeTone = "green",
	Glow = "subtle",
})
SoundSec:AddToggle({
	Name = "UI Sound Effects",
	Description = "Play soft tactile clicks on buttons, toggles, tabs, sliders & toasts.",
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
	Description = "Master loudness for all UI sound effects.",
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
	Description = "Modern (public short SFX w/ local fallback), Soft, or Classic (offline client audio).",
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
	Name = "Preview Notification Chime",
	Description = "Test the active sound profile & volume.",
	Icon = "bell",
	IconTone = "green",
	ActionText = "Test SFX",
	ActionTone = "mint",
	Callback = function()
		Window:Notify({ Title = "Audio Active", Content = "Playing chime at current volume.", Type = "success", Duration = 2.5 })
	end,
})

local LayoutSec = AppearanceTab:AddSection({
	Title = "Window & Config",
	Subtitle = "Layout toggle & Flag snapshot helpers",
	Icon = "settings",
	Glow = "subtle",
})
LayoutSec:AddToggle({
	Name = "Show Tabs Sidebar",
	Description = "Smoothly slide the secondary sidebar open or closed.",
	Icon = "sidebar",
	IconTone = "violet",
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
	Icon = "save",
	IconTone = "green",
	ActionText = "Save",
	ActionTone = "primary",
	Callback = function()
		savedSnapshot = Window:SaveConfig()
		print("[TestLib Config]", savedSnapshot)
		Window:Notify({ Title = "Snapshot Saved", Content = "JSON config captured.", Type = "success" })
	end,
})
LayoutSec:AddButton({
	Name = "Restore Config Snapshot",
	Description = "Re-apply the last saved JSON snapshot via Window:LoadConfig().",
	Icon = "refresh",
	IconTone = "blue",
	ActionText = "Restore",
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
	Description = "Architecture, card catalog, motion suite, and standalone TabsBar usage.",
})

local AboutSec = AboutTab:AddSection({
	Title = "TestLib v" .. Library.Version,
	Subtitle = "Open-source Roblox UI Library",
	Icon = "books",
	Badge = "v" .. Library.Version,
	Glow = "subtle",
})
AboutSec:AddParagraph({
	Title = "Card Components",
	Icon = "grid",
	Tone = "violet",
	Badge = "16 Widgets",
	Content = "AddBentoRow, AddCardGrid, AddHeroMetricCard, AddTabbedTable, AddCashflowCard, AddAreaChartCard, AddSegmentedDonutCard, AddSpotlightCard, AddTileDeckCard, AddBannerCard — plus StatRow, ChartRow, QuickActions, Table, DashboardGrid, and CardStrip.",
})
AboutSec:AddParagraph({
	Title = "Motion & Micro-Interactions",
	Icon = "sparkle",
	Tone = "green",
	Badge = "60 FPS",
	Content = "Spring Back/Exponential easing, squash-and-stretch toggle knobs, expanding ink ripples, sliding sidebar drawer, pulsing status badges, live bell wiggle, and diagonal shimmer sweeps.",
})
AboutSec:AddParagraph({
	Title = "Standalone TabsBar",
	Icon = "sidebar",
	Tone = "blue",
	Content = "Need only the 2-column collapsible navigation & editable tabs sidebar? Call Library:CreateTabsBar({ Navs = { ... } }) to mount it standalone without a content pane.",
})

Window.NavChanged:Connect(function(id)
	print("Nav:", id)
end)

Window.TabChanged:Connect(function(id)
	print("Tab:", id)
end)

Window:Notify({
	Title = "Lunor UI v" .. Library.Version,
	Content = "Press RightShift to toggle the window.",
	Type = "success",
	Duration = 3.5,
})
