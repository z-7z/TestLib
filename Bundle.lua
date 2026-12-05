--[[
	Lunor Hub (TestLib) — Standalone Bundled Library
	Repository: https://github.com/z-7z/TestLib
	Raw URL:    https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua

	AUTO-GENERATED FILE — Do not edit directly.
	Regenerate from the modular source files with:
		python3 build_bundle.py
	Verify synchronization with:
		python3 build_bundle.py --check

	Module hierarchy:
		Library (Library.lua)
		├── Theme (Theme.lua)
		├── Util (Util.lua)
		├── Icons (Icons.lua)
		├── Elements (Elements.lua)
		├── Highlighter (Highlighter.lua)
		├── Templates (Templates.lua)
		├── Storage (Storage.lua)
		├── Charts (Charts.lua)
		├── Editor (Editor.lua)
		└── Dashboard (Dashboard.lua)

	Topological module order:
		1. Theme (Theme.lua) [sha256:48f006df68f0] — deps: none
		2. Util (Util.lua) [sha256:9ede96958439] — deps: Theme
		3. Icons (Icons.lua) [sha256:10011b84311e] — deps: Util
		4. Elements (Elements.lua) [sha256:4f36efc09dd5] — deps: Util, Theme, Icons
		5. Highlighter (Highlighter.lua) [sha256:a668a3ef3e6c] — deps: Theme, Util
		6. Templates (Templates.lua) [sha256:153dc1a9a45d] — deps: none
		7. Storage (Storage.lua) [sha256:8fab9ff664f2] — deps: Util, Templates
		8. Charts (Charts.lua) [sha256:c09524475656] — deps: Theme, Util
		9. Editor (Editor.lua) [sha256:4150b954a132] — deps: Theme, Util, Icons, Highlighter
		10. Dashboard (Dashboard.lua) [sha256:1c79ac84ee55] — deps: Theme, Util, Icons, Charts, Highlighter, Templates, Storage, Editor
		11. Library (Library.lua) [sha256:584b03d4b9a1] — deps: Theme, Util, Icons, Elements, Highlighter, Templates, Storage, Charts, Dashboard
]]

local __nativeRequire = require
local __factories = {}
local __cache = {}
local __loaded = {}
local __loading = {}
local __nodes = {}
local __nodeIds = {}
local __children = {}

local function __createNode(id, name, parentId)
	local kids = {}
	__children[id] = kids

	local node = {}
	__nodes[id] = node
	__nodeIds[node] = id

	setmetatable(node, {
		__index = function(_, key)
			if key == "Name" then
				return name
			elseif key == "Parent" then
				return parentId and __nodes[parentId] or nil
			elseif key == "ClassName" then
				return "ModuleScript"
			elseif key == "FindFirstChild" then
				return function(_, childName)
					return kids[childName]
				end
			elseif key == "WaitForChild" then
				return function(_, childName)
					local child = kids[childName]
					if not child then
						error("[TestLib Bundle] Missing module '" .. tostring(childName) .. "' inside '" .. id .. "'", 2)
					end
					return child
				end
			elseif key == "GetFullName" then
				return function()
					return id
				end
			elseif key == "IsA" then
				return function(_, className)
					return className == "ModuleScript"
						or className == "LuaSourceContainer"
						or className == "Instance"
				end
			end

			local child = kids[key]
			if child then
				return child
			end

			error("[TestLib Bundle] '" .. tostring(key) .. "' is not a valid member of bundled module '" .. id .. "'", 2)
		end,
		__newindex = function(_, key)
			error("[TestLib Bundle] Cannot assign property '" .. tostring(key) .. "' on bundled module '" .. id .. "'", 2)
		end,
		__tostring = function()
			return name
		end,
	})

	if parentId then
		local parentKids = __children[parentId]
		if not parentKids then
			error("[TestLib Bundle] Parent module '" .. tostring(parentId) .. "' must be created before '" .. id .. "'", 2)
		end
		parentKids[name] = node
	end

	return node
end

local function __require(target)
	local id = __nodeIds[target]
	if not id then
		if type(__nativeRequire) == "function" then
			return __nativeRequire(target)
		end
		error("[TestLib Bundle] Cannot require unknown module: " .. tostring(target), 2)
	end

	if __loaded[id] then
		return __cache[id]
	end

	if __loading[id] then
		error("[TestLib Bundle] Circular dependency detected while loading module '" .. id .. "'", 2)
	end

	local factory = __factories[id]
	if not factory then
		error("[TestLib Bundle] No module factory registered for '" .. id .. "'", 2)
	end

	__loading[id] = true
	local results = table.pack(pcall(factory, target, __require))
	__loading[id] = false

	if not results[1] then
		error("[TestLib Bundle] Failed to initialize module '" .. id .. "': " .. tostring(results[2]), 0)
	end

	local returnCount = results.n - 1
	if returnCount ~= 1 then
		error("[TestLib Bundle] Module '" .. id .. "' must return exactly one value (got " .. tostring(returnCount) .. ")", 0)
	end

	local exported = results[2]
	__cache[id] = exported
	__loaded[id] = true
	return exported
end

local function __register(id, factory)
	__factories[id] = factory
end

-- Declare virtual ModuleScript hierarchy
do
	__createNode("Library", "Library", nil)
	__createNode("Library.Theme", "Theme", "Library")
	__createNode("Library.Util", "Util", "Library")
	__createNode("Library.Icons", "Icons", "Library")
	__createNode("Library.Elements", "Elements", "Library")
	__createNode("Library.Highlighter", "Highlighter", "Library")
	__createNode("Library.Templates", "Templates", "Library")
	__createNode("Library.Storage", "Storage", "Library")
	__createNode("Library.Charts", "Charts", "Library")
	__createNode("Library.Editor", "Editor", "Library")
	__createNode("Library.Dashboard", "Dashboard", "Library")
end

-- ============================================================================
-- [1/11] Module: Library.Theme (source: Theme.lua)
-- ============================================================================
__register("Library.Theme", function(script, require)
local Theme = {}

Theme.Colors = {
	-- Exact Lunor Hub reference palette
	mainBackground = Color3.fromHex("#080808"),
	window = Color3.fromHex("#0B0B0B"),
	background = Color3.fromHex("#0B0B0B"),
	sidebar = Color3.fromHex("#101010"),
	panel = Color3.fromHex("#0B0B0B"),
	card = Color3.fromHex("#151515"),
	cardSecondary = Color3.fromHex("#191919"),
	cardHover = Color3.fromHex("#1E1E1E"),
	selected = Color3.fromHex("#2A2A2A"),
	hover = Color3.fromHex("#1C1C1C"),
	navActive = Color3.fromHex("#4C4C4C"),
	navActiveBorder = Color3.fromHex("#646464"),
	navInactive = Color3.fromHex("#161616"),
	border = Color3.fromHex("#242424"),
	borderSubtle = Color3.fromHex("#1E1E1E"),
	borderFocus = Color3.fromHex("#3A3A3A"),

	-- Typography
	text = Color3.fromHex("#F2F2F2"),
	textSoft = Color3.fromHex("#C8C8C8"),
	secondary = Color3.fromHex("#858585"),
	muted = Color3.fromHex("#555555"),

	-- Accents
	accent = Color3.fromHex("#3478F6"),
	blue = Color3.fromHex("#3478F6"),
	green = Color3.fromHex("#35D878"),
	red = Color3.fromHex("#F16D79"),
	yellow = Color3.fromHex("#EBCB48"),
	amber = Color3.fromHex("#E59B3E"),

	-- Tinted surfaces for status pills & charts
	blueTrack = Color3.fromHex("#1A2740"),
	blueDeep = Color3.fromHex("#163161"),
	blueTint = Color3.fromHex("#13223D"),
	greenTrack = Color3.fromHex("#14281D"),
	greenTint = Color3.fromHex("#12291C"),
	redTint = Color3.fromHex("#2C161A"),
	yellowTint = Color3.fromHex("#2B2512"),

	-- Semantic aliases (preserved for library compatibility)
	danger = Color3.fromHex("#F16D79"),
	success = Color3.fromHex("#35D878"),
	warning = Color3.fromHex("#EBCB48"),
	white = Color3.fromHex("#F2F2F2"),
	pureWhite = Color3.fromHex("#FFFFFF"),
	black = Color3.fromHex("#080808"),
}

Theme.Syntax = {
	keyword = "#3478F6",
	builtin = "#EBCB48",
	boolean = "#F16D79",
	string = "#35D878",
	number = "#EBCB48",
	comment = "#555555",
	operator = "#A8B2C1",
	func = "#8AB4F8",
	plain = "#F2F2F2",
}

Theme.Fonts = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	SemiBold = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Code = Enum.Font.Code,
}

Theme.Radius = {
	Window = 24,
	Sidebar = 32,
	Card = 18,
	SubCard = 14,
	Control = 10,
	Badge = 6,
	Pill = 999,
}

Theme.Tween = {
	Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

Theme.Sizes = {
	WindowWidth = 1160,
	WindowHeight = 836,
	OuterPad = 14,
	Nav = 64,
	Sidebar = 236,
	Topbar = 54,
	Row = 38,
	Gap = 12,
}

return Theme
end)

-- ============================================================================
-- [2/11] Module: Library.Util (source: Util.lua)
-- ============================================================================
__register("Library.Util", function(script, require)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)

local C = Theme.Colors

local Util = {}

Util.TouchOnly = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

local activeTweens = {}

function Util.tween(instance, info, goal)
	local bucket = activeTweens[instance]
	if not bucket then
		bucket = {}
		activeTweens[instance] = bucket
		instance.Destroying:Once(function()
			activeTweens[instance] = nil
		end)
	end
	local last
	for property, value in goal do
		local previous = bucket[property]
		if previous then
			previous:Cancel()
			bucket[property] = nil
		end
		if info then
			local t = TweenService:Create(instance, info, { [property] = value })
			bucket[property] = t
			t.Completed:Once(function()
				if bucket[property] == t then
					bucket[property] = nil
				end
			end)
			t:Play()
			last = t
		else
			instance[property] = value
		end
	end
	return last
end

function Util.create(className, props, parent)
	local instance = Instance.new(className)
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

function Util.corner(parent, radius)
	if radius and radius >= 999 then
		return Util.create("UICorner", { CornerRadius = UDim.new(1, 0) }, parent)
	end
	return Util.create("UICorner", { CornerRadius = UDim.new(0, radius or 0) }, parent)
end

function Util.stroke(parent, color, thickness, transparency)
	return Util.create("UIStroke", {
		Color = color or C.border,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

function Util.padding(parent, top, right, bottom, left)
	return Util.create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
	}, parent)
end

function Util.list(parent, padding)
	return Util.create("UIListLayout", {
		Padding = UDim.new(0, padding or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
	}, parent)
end

function Util.hlist(parent, padding, vAlign, hAlign)
	return Util.create("UIListLayout", {
		Padding = UDim.new(0, padding or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Center,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
	}, parent)
end

function Util.label(props, parent)
	local base = {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "",
	}
	for key, value in props do
		base[key] = value
	end
	return Util.create("TextLabel", base, parent)
end

function Util.card(parent, props, radius, borderColor)
	local base = {
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
	}
	if props then
		for key, value in props do
			base[key] = value
		end
	end
	local frame = Util.create("Frame", base, parent)
	Util.corner(frame, radius or Theme.Radius.Card)
	Util.stroke(frame, borderColor or C.border, 1, 0)
	return frame
end

function Util.line(parent, x1, y1, x2, y2, thickness, color, transparency, zIndex)
	local dx = x2 - x1
	local dy = y2 - y1
	local length = math.sqrt(dx * dx + dy * dy)
	if length < 0.25 then
		return nil
	end
	local cx = (x1 + x2) * 0.5
	local cy = (y1 + y2) * 0.5
	local angle = math.deg(math.atan2(dy, dx))
	local seg = Util.create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(cx, cy),
		Size = UDim2.fromOffset(length + thickness * 0.45, thickness),
		Rotation = angle,
		BackgroundColor3 = color,
		BackgroundTransparency = transparency or 0,
		BorderSizePixel = 0,
		ZIndex = zIndex or 2,
	}, parent)
	Util.corner(seg, 999)
	return seg
end

function Util.escape(text)
	text = string.gsub(tostring(text or ""), "&", "&amp;")
	text = string.gsub(text, "<", "&lt;")
	text = string.gsub(text, ">", "&gt;")
	return text
end

function Util.trim(text)
	return string.match(tostring(text or ""), "^%s*(.-)%s*$") or ""
end

function Util.countLines(source)
	if not source or source == "" then
		return 1
	end
	local _, count = string.gsub(source, "\n", "")
	return count + 1
end

function Util.formatNumber(n)
	n = math.floor(n or 0)
	if n >= 1000000 then
		return string.format("%.1fm", n / 1000000)
	elseif n >= 1000 then
		return string.format("%.1fk", n / 1000)
	end
	return tostring(n)
end

function Util.formatBytes(bytes)
	bytes = bytes or 0
	if bytes >= 1048576 then
		return string.format("%.1f MB", bytes / 1048576)
	elseif bytes >= 1024 then
		return string.format("%.1f KB", bytes / 1024)
	end
	return string.format("%d B", bytes)
end

function Util.now()
	local ok, t = pcall(os.time)
	return ok and t or 0
end

function Util.formatDate(ts)
	ts = ts or Util.now()
	local months = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sept", "Oct", "Nov", "Dec" }
	local ok, d = pcall(os.date, "*t", ts)
	if ok and type(d) == "table" then
		return string.format("%d %s %d", d.day, months[d.month] or "Jan", d.year)
	end
	return "Recent"
end

function Util.formatClock(ts)
	ts = ts or Util.now()
	local ok, d = pcall(os.date, "*t", ts)
	if ok and type(d) == "table" then
		local hour = d.hour % 12
		if hour == 0 then
			hour = 12
		end
		local suffix = d.hour >= 12 and "PM" or "AM"
		return string.format("%02d:%02d %s", hour, d.min, suffix)
	end
	return "12:00 PM"
end

function Util.formatTimeAgo(ts, reference)
	if not ts then
		return "Just now"
	end
	local now = reference or Util.now()
	local diff = math.max(0, now - ts)
	if diff < 60 then
		return "Just now"
	elseif diff < 3600 then
		return string.format("%dm ago", math.floor(diff / 60))
	elseif diff < 86400 then
		return string.format("%dh ago", math.floor(diff / 3600))
	elseif diff < 604800 then
		return string.format("%dd ago", math.floor(diff / 86400))
	end
	return Util.formatDate(ts)
end

function Util.fileKind(filename)
	local lower = string.lower(tostring(filename or ""))
	if string.sub(lower, -11) == ".client.lua" or string.sub(lower, -12) == ".client.luau" then
		return "LocalScript", "client", C.blue
	elseif string.sub(lower, -11) == ".server.lua" or string.sub(lower, -12) == ".server.luau" then
		return "ServerScript", "server", C.green
	elseif string.sub(lower, -5) == ".json" then
		return "JSON Config", "config", C.yellow
	elseif string.find(lower, "config", 1, true) and (string.sub(lower, -4) == ".lua" or string.sub(lower, -5) == ".luau") then
		return "Config Module", "config", C.yellow
	elseif string.sub(lower, -4) == ".lua" or string.sub(lower, -5) == ".luau" then
		return "ModuleScript", "module", C.blue
	end
	return "Text File", "file", C.secondary
end

local idCounter = 0
function Util.id(prefix)
	idCounter = idCounter + 1
	return string.format("%s_%d_%d", prefix or "id", Util.now(), idCounter)
end

function Util.safeCall(callback, ...)
	if not callback then
		return
	end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(callback, table.unpack(args, 1, args.n))
		if not ok then
			warn(err)
		end
	end)
end

function Util.clearChildren(parent, keepLayouts)
	for _, child in parent:GetChildren() do
		if
			not keepLayouts
			or (
				not child:IsA("UILayout")
				and not child:IsA("UIListLayout")
				and not child:IsA("UIGridLayout")
				and not child:IsA("UIPadding")
				and not child:IsA("UICorner")
				and not child:IsA("UIStroke")
				and not child:IsA("UIScale")
				and not child:IsA("UIAspectRatioConstraint")
			)
		then
			child:Destroy()
		end
	end
end

function Util.isInside(gui, point)
	local position = gui.AbsolutePosition
	local size = gui.AbsoluteSize
	return point.X >= position.X
		and point.X <= position.X + size.X
		and point.Y >= position.Y
		and point.Y <= position.Y + size.Y
end

function Util.isVisible(gui)
	local current = gui
	while current do
		if current:IsA("ScreenGui") then
			return current.Enabled
		end
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end
		current = current.Parent
	end
	return false
end

local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({ items = {} }, Maid)
end

function Maid:Give(item)
	table.insert(self.items, item)
	return item
end

function Maid:Destroy()
	local items = self.items
	self.items = {}
	for _, item in items do
		local kind = typeof(item)
		if kind == "RBXScriptConnection" then
			item:Disconnect()
		elseif kind == "Instance" then
			item:Destroy()
		elseif kind == "function" then
			item()
		elseif kind == "table" and item.Destroy then
			item:Destroy()
		end
	end
end

Util.Maid = Maid

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ handlers = {} }, Signal)
end

function Signal:Connect(callback)
	local handle = { callback = callback }
	self.handlers[handle] = true
	local connection = {}
	function connection.Disconnect()
		self.handlers[handle] = nil
	end
	connection.Destroy = connection.Disconnect
	return connection
end

function Signal:Fire(...)
	local list = {}
	for handle in self.handlers do
		list[#list + 1] = handle
	end
	for _, handle in list do
		if self.handlers[handle] then
			task.spawn(handle.callback, ...)
		end
	end
end

function Signal:Destroy()
	self.handlers = {}
end

Util.Signal = Signal

function Util.newHover()
	local hover = { entries = {} }

	function hover:Register(frame, region, callback, touchState)
		local entry = {
			frame = frame,
			region = region,
			callback = callback,
			touchState = touchState,
			state = false,
		}
		self.entries[entry] = true
		function entry.Destroy()
			hover.entries[entry] = nil
		end
		return entry
	end

	function hover:Refresh()
		local point = UserInputService:GetMouseLocation()
		local list = {}
		for entry in self.entries do
			list[#list + 1] = entry
		end
		for _, entry in list do
			if self.entries[entry] then
				local hovered = false
				if Util.isVisible(entry.frame) then
					if Util.TouchOnly then
						hovered = entry.touchState ~= nil and entry.touchState() or false
					else
						hovered = Util.isInside(entry.region, point) and Util.isInside(entry.frame, point)
					end
				end
				if hovered ~= entry.state then
					entry.state = hovered
					entry.callback(hovered)
				end
			end
		end
	end

	return hover
end

return Util
end)

-- ============================================================================
-- [3/11] Module: Library.Icons (source: Icons.lua)
-- ============================================================================
__register("Library.Icons", function(script, require)
local Util = require(script.Parent.Util)

local Icons = {}

-- Each spec is: { cx, cy, w, h, mode ("f"=fill, "o"=outline), cornerRadius, rotation?, strokeThickness? }
-- Drawn inside a normalized 20x20 coordinate box scaled via UIScale.
Icons.Shapes = {
	-- Preserved original shapes
	list = { { 10, 5, 14, 1.8, "f", 1 }, { 10, 10, 14, 1.8, "f", 1 }, { 10, 15, 14, 1.8, "f", 1 } },
	archive = { { 10, 6, 15, 3.6, "o", 1 }, { 10, 13, 13, 8, "o", 2 }, { 10, 12, 4, 1.8, "f", 1 } },
	circle = { { 10, 10, 14, 14, "o", 8 } },
	half = { { 10, 10, 14, 14, "o", 8 }, { 10, 10, 6, 6, "f", 4 } },
	dot = { { 10, 10, 7, 7, "f", 4 } },
	tick = { { 7.2, 11.2, 4.6, 1.8, "f", 1, 45 }, { 12.4, 9.4, 9.2, 1.8, "f", 1, -48 } },
	checkcircle = { { 10, 10, 15, 15, "o", 8 }, { 8, 11, 4, 1.8, "f", 1, 45 }, { 11.6, 9.4, 6.8, 1.8, "f", 1, -48 } },
	shield = { { 10, 10, 13, 14.5, "o", 4.5 }, { 8.4, 10.8, 3.4, 1.6, "f", 1, 45 }, { 11.5, 9.5, 6.2, 1.6, "f", 1, -48 } },
	home = { { 10, 13, 12, 8, "o", 2 }, { 6.5, 6.5, 9, 1.8, "f", 1, -40 }, { 13.5, 6.5, 9, 1.8, "f", 1, 40 } },
	bot = { { 10, 11, 14, 10, "o", 3 }, { 7.5, 11, 2.6, 2.6, "f", 2 }, { 12.5, 11, 2.6, 2.6, "f", 2 }, { 10, 4, 1.8, 3, "f", 1 } },
	inbox = { { 10, 10, 14, 14, "o", 3 }, { 10, 11.5, 13, 1.8, "f", 0 } },
	bed = { { 10, 14, 16, 1.8, "f", 1 }, { 3.5, 10.5, 1.8, 9, "f", 1 }, { 7, 10, 5, 3, "o", 1.5 }, { 14, 10, 8, 4, "o", 1.5 } },
	exit = { { 7, 10, 10, 14, "o", 2 }, { 12, 10, 9, 1.8, "f", 1 }, { 15.5, 7.6, 4.5, 1.8, "f", 1, 45 }, { 15.5, 12.4, 4.5, 1.8, "f", 1, -45 } },
	history = { { 10, 10, 14.5, 14.5, "o", 8 }, { 10, 8, 1.8, 5.6, "f", 1 }, { 12, 11, 4.8, 1.8, "f", 1 } },
	books = { { 5, 10, 3, 13, "o", 1 }, { 10, 10, 3, 13, "o", 1 }, { 15, 10, 3, 13, "o", 1, 12 } },
	users = { { 7.5, 7, 5.6, 5.6, "o", 3 }, { 7.5, 15, 9.6, 4.8, "o", 2.5 }, { 14.5, 8.5, 3.8, 3.8, "o", 2 } },
	alert = { { 10, 10, 14.5, 14.5, "o", 8 }, { 10, 8, 1.8, 4.8, "f", 1 }, { 10, 13.5, 1.9, 1.9, "f", 1 } },
	pulse = {
		{ 3.5, 10.5, 3.6, 1.6, "f", 1 },
		{ 6.6, 8.2, 5.6, 1.6, "f", 1, -66 },
		{ 9.7, 10.2, 9.2, 1.6, "f", 1, 68 },
		{ 12.8, 11.4, 6.2, 1.6, "f", 1, -64 },
		{ 16.0, 10.5, 4.2, 1.6, "f", 1 },
	},
	scissors = { { 6, 14.5, 4.8, 4.8, "o", 3 }, { 14, 14.5, 4.8, 4.8, "o", 3 }, { 8.5, 8, 1.8, 10.5, "f", 1, -30 }, { 11.5, 8, 1.8, 10.5, "f", 1, 30 } },
	smile = { { 10, 10, 14.5, 14.5, "o", 8 }, { 7.5, 8.5, 1.8, 1.8, "f", 1 }, { 12.5, 8.5, 1.8, 1.8, "f", 1 }, { 10, 13, 5.6, 1.8, "f", 1 } },
	pill = { { 10, 10, 16, 7.5, "o", 4, -45 }, { 10, 10, 1.8, 7.5, "f", 0, 45 } },
	plus = { { 10, 10, 11, 1.7, "f", 1 }, { 10, 10, 1.7, 11, "f", 1 } },
	chevup = { { 7.6, 10, 6.8, 1.7, "f", 1, -45 }, { 12.4, 10, 6.8, 1.7, "f", 1, 45 } },
	chevdown = { { 7.6, 10, 6.8, 1.7, "f", 1, 45 }, { 12.4, 10, 6.8, 1.7, "f", 1, -45 } },
	chevright = { { 9.5, 7.6, 6.8, 1.7, "f", 1, 45 }, { 9.5, 12.4, 6.8, 1.7, "f", 1, -45 } },
	chevleft = { { 10.5, 7.6, 6.8, 1.7, "f", 1, -45 }, { 10.5, 12.4, 6.8, 1.7, "f", 1, 45 } },
	close = { { 10, 10, 12, 1.7, "f", 1, 45 }, { 10, 10, 12, 1.7, "f", 1, -45 } },
	logo = {
		-- Crisp geometric Lunor butterfly / monogram emblem matching the reference blue logo badge
		{ 6.2, 10, 3.0, 11.2, "f", 1.2 },
		{ 13.8, 10, 3.0, 11.2, "f", 1.2 },
		{ 10, 10, 11.8, 2.8, "f", 1.1, 40 },
		{ 10, 10, 11.8, 2.8, "f", 1.1, -40 },
		{ 10, 10, 3.8, 3.8, "f", 1.2, 45 },
	},
	settings = {
		{ 10, 10, 10.4, 10.4, "o", 6, 0, 1.5 },
		{ 10, 10, 4.0, 4.0, "o", 3, 0, 1.4 },
		{ 10, 3.0, 2.1, 2.6, "f", 0.7 },
		{ 10, 17.0, 2.1, 2.6, "f", 0.7 },
		{ 3.0, 10, 2.6, 2.1, "f", 0.7 },
		{ 17.0, 10, 2.6, 2.1, "f", 0.7 },
		{ 5.1, 5.1, 2.1, 2.6, "f", 0.7, -45 },
		{ 14.9, 14.9, 2.1, 2.6, "f", 0.7, -45 },
		{ 14.9, 5.1, 2.1, 2.6, "f", 0.7, 45 },
		{ 5.1, 14.9, 2.1, 2.6, "f", 0.7, 45 },
	},
	star = { { 10, 10, 10, 10, "o", 2, 0 }, { 10, 10, 10, 10, "o", 2, 45 } },

	-- Lunor Hub dashboard monochrome vector icons
	lunor = {
		{ 6.2, 10, 3.0, 11.2, "f", 1.2 },
		{ 13.8, 10, 3.0, 11.2, "f", 1.2 },
		{ 10, 10, 11.8, 2.8, "f", 1.1, 40 },
		{ 10, 10, 11.8, 2.8, "f", 1.1, -40 },
		{ 10, 10, 3.8, 3.8, "f", 1.2, 45 },
	},
	grid = {
		-- 2x2 rounded squares (exact reference Dashboard icon)
		{ 6.5, 6.5, 5.0, 5.0, "o", 1.4, 0, 1.4 },
		{ 13.5, 6.5, 5.0, 5.0, "o", 1.4, 0, 1.4 },
		{ 6.5, 13.5, 5.0, 5.0, "o", 1.4, 0, 1.4 },
		{ 13.5, 13.5, 5.0, 5.0, "o", 1.4, 0, 1.4 },
	},
	code = {
		{ 5.2, 8.2, 5.4, 1.6, "f", 0.8, -45 },
		{ 5.2, 11.8, 5.4, 1.6, "f", 0.8, 45 },
		{ 14.8, 8.2, 5.4, 1.6, "f", 0.8, 45 },
		{ 14.8, 11.8, 5.4, 1.6, "f", 0.8, -45 },
		{ 10, 10, 1.5, 9.6, "f", 0.8, 18 },
	},
	folder = {
		{ 6.5, 5.6, 5.6, 2.8, "f", 1 },
		{ 10, 11.2, 14.4, 9.4, "o", 2, 0, 1.4 },
	},
	folderplus = {
		{ 6.5, 5.6, 5.2, 2.6, "f", 1 },
		{ 10, 11.2, 14.4, 9.4, "o", 2, 0, 1.4 },
		{ 10, 11.3, 5.2, 1.4, "f", 0.7 },
		{ 10, 11.3, 1.4, 5.2, "f", 0.7 },
	},
	file = {
		{ 10, 10, 11.2, 14.2, "o", 2, 0, 1.4 },
		{ 10, 8.2, 5.8, 1.3, "f", 0.6 },
		{ 10, 11.4, 5.8, 1.3, "f", 0.6 },
		{ 8.8, 14.2, 3.4, 1.3, "f", 0.6 },
	},
	fileplus = {
		{ 10, 10, 11.2, 14.2, "o", 2, 0, 1.4 },
		{ 10, 10.2, 5.4, 1.4, "f", 0.7 },
		{ 10, 10.2, 1.4, 5.4, "f", 0.7 },
	},
	template = {
		{ 10, 10, 12.6, 14.0, "o", 2, 0, 1.4 },
		{ 10, 6.8, 12.0, 1.3, "f", 0 },
		{ 7.5, 11.8, 1.3, 7.6, "f", 0 },
	},
	analytics = {
		{ 5.5, 13.0, 2.4, 7.0, "f", 1 },
		{ 10.0, 10.0, 2.4, 13.0, "f", 1 },
		{ 14.5, 11.5, 2.4, 10.0, "f", 1 },
	},
	headset = {
		-- Reference bottom support icon
		{ 10, 9.2, 12.2, 11.6, "o", 7, 0, 1.4 },
		{ 4.1, 12.4, 2.8, 5.2, "f", 1.2 },
		{ 15.9, 12.4, 2.8, 5.2, "f", 1.2 },
		{ 12.2, 16.5, 5.0, 1.4, "f", 0.7, -14 },
	},
	search = {
		{ 8.8, 8.8, 9.6, 9.6, "o", 6, 0, 1.5 },
		{ 14.8, 14.8, 5.6, 1.6, "f", 0.8, 45 },
	},
	bell = {
		{ 10, 9.2, 9.6, 10.4, "o", 4.5, 0, 1.4 },
		{ 10, 14.0, 13.4, 1.5, "f", 0.8 },
		{ 10, 16.6, 3.0, 1.8, "f", 1 },
		{ 10, 3.2, 1.8, 1.8, "f", 1 },
	},
	user = {
		{ 10, 6.8, 5.8, 5.8, "o", 4, 0, 1.4 },
		{ 10, 15.4, 11.4, 5.4, "o", 3.2, 0, 1.4 },
	},
	dots = {
		{ 5.2, 10, 2.2, 2.2, "f", 2 },
		{ 10.0, 10, 2.2, 2.2, "f", 2 },
		{ 14.8, 10, 2.2, 2.2, "f", 2 },
	},
	edit = {
		{ 10.5, 9.5, 3.4, 11.2, "o", 0.8, 45, 1.3 },
		{ 5.4, 14.6, 2.8, 2.8, "f", 0.5, 45 },
	},
	trash = {
		{ 10, 5.6, 12.4, 1.5, "f", 0.7 },
		{ 10, 3.8, 4.8, 1.5, "f", 0.7 },
		{ 10, 11.8, 9.6, 9.8, "o", 1.6, 0, 1.4 },
		{ 8.3, 11.8, 1.2, 5.2, "f", 0.5 },
		{ 11.7, 11.8, 1.2, 5.2, "f", 0.5 },
	},
	upload = {
		{ 10, 9.2, 1.6, 8.6, "f", 0.8 },
		{ 7.8, 6.6, 5.2, 1.6, "f", 0.8, -45 },
		{ 12.2, 6.6, 5.2, 1.6, "f", 0.8, 45 },
		{ 10, 15.6, 12.2, 1.6, "f", 0.8 },
		{ 4.3, 13.8, 1.6, 3.6, "f", 0.7 },
		{ 15.7, 13.8, 1.6, 3.6, "f", 0.7 },
	},
	download = {
		{ 10, 8.4, 1.6, 8.6, "f", 0.8 },
		{ 7.8, 10.8, 5.2, 1.6, "f", 0.8, 45 },
		{ 12.2, 10.8, 5.2, 1.6, "f", 0.8, -45 },
		{ 10, 15.6, 12.2, 1.6, "f", 0.8 },
		{ 4.3, 13.8, 1.6, 3.6, "f", 0.7 },
		{ 15.7, 13.8, 1.6, 3.6, "f", 0.7 },
	},
	save = {
		{ 10, 10, 13.2, 13.2, "o", 2, 0, 1.4 },
		{ 10, 6.0, 6.6, 3.6, "o", 0.6, 0, 1.2 },
		{ 10, 13.4, 7.6, 4.4, "o", 0.6, 0, 1.2 },
	},
	play = {
		{ 8.0, 10, 1.8, 10.4, "f", 0.8 },
		{ 11.4, 7.8, 8.4, 1.8, "f", 0.8, 32 },
		{ 11.4, 12.2, 8.4, 1.8, "f", 0.8, -32 },
	},
	copy = {
		{ 11.8, 11.8, 9.2, 10.4, "o", 1.6, 0, 1.4 },
		{ 7.8, 7.6, 9.2, 10.4, "o", 1.6, 0, 1.4 },
	},
	layers = {
		{ 10, 6.6, 11.2, 4.4, "o", 1.2, 0, 1.3 },
		{ 10, 11.2, 12.4, 1.5, "f", 0.7 },
		{ 10, 14.8, 12.4, 1.5, "f", 0.7 },
	},
	terminal = {
		{ 10, 10, 14.4, 11.6, "o", 2.2, 0, 1.4 },
		{ 6.8, 8.8, 3.6, 1.3, "f", 0.6, 42 },
		{ 6.8, 11.2, 3.6, 1.3, "f", 0.6, -42 },
		{ 12.2, 11.8, 4.2, 1.3, "f", 0.6 },
	},
	database = {
		{ 10, 5.6, 12.4, 4.0, "o", 2, 0, 1.3 },
		{ 10, 10.0, 12.4, 4.0, "o", 2, 0, 1.3 },
		{ 10, 14.4, 12.4, 4.0, "o", 2, 0, 1.3 },
	},
	pie = {
		{ 10, 10, 13.6, 13.6, "o", 8, 0, 1.4 },
		{ 10, 6.8, 1.4, 6.4, "f", 0.5 },
		{ 13.2, 10, 6.4, 1.4, "f", 0.5 },
	},
	check = {
		{ 7.2, 11.2, 4.6, 2.0, "f", 1, 45 },
		{ 12.4, 9.4, 8.8, 2.0, "f", 1, -48 },
	},
	refresh = {
		{ 10, 10, 12.4, 12.4, "o", 8, 0, 1.4 },
		{ 15.2, 6.0, 3.6, 1.5, "f", 0.7, 30 },
		{ 15.6, 8.0, 3.4, 1.5, "f", 0.7, -70 },
	},
	arrowup = {
		{ 10, 10.6, 1.6, 9.6, "f", 0.8 },
		{ 7.8, 7.6, 5.4, 1.6, "f", 0.8, -45 },
		{ 12.2, 7.6, 5.4, 1.6, "f", 0.8, 45 },
	},
	link = {
		{ 7.5, 11.8, 7.4, 4.4, "o", 2.2, -45, 1.4 },
		{ 12.5, 8.2, 7.4, 4.4, "o", 2.2, -45, 1.4 },
	},
	calendar = {
		{ 10, 11.0, 13.2, 11.4, "o", 2, 0, 1.4 },
		{ 10, 8.4, 12.6, 1.3, "f", 0 },
		{ 6.8, 4.8, 1.5, 2.8, "f", 0.7 },
		{ 13.2, 4.8, 1.5, 2.8, "f", 0.7 },
	},
	heart = {
		{ 7.6, 8.6, 5.8, 5.8, "o", 4, 0, 1.3 },
		{ 12.4, 8.6, 5.8, 5.8, "o", 4, 0, 1.3 },
		{ 10, 12.4, 6.4, 6.4, "o", 1, 45, 1.3 },
	},
}

Icons.Images = {}

function Icons.Register(name, definition)
	if type(definition) == "string" or (type(definition) == "table" and definition.Image) then
		Icons.Images[name] = definition
	else
		Icons.Shapes[name] = definition
	end
end

function Icons.create(parent, key, px, color, position, zIndex)
	local holder = Util.create("Frame", {
		Name = "Icon_" .. tostring(key),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(px, px),
		BackgroundTransparency = 1,
		ZIndex = zIndex or 2,
	}, parent)

	local parts = {}
	local custom = Icons.Images[key]

	if custom then
		local definition = type(custom) == "table" and custom or { Image = custom }
		local image = Util.create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = definition.Image,
			ImageColor3 = color,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = zIndex or 2,
		}, holder)
		if definition.RectOffset then
			image.ImageRectOffset = definition.RectOffset
			image.ImageRectSize = definition.RectSize or Vector2.new(48, 48)
		end
		parts[1] = { instance = image, property = "ImageColor3" }
	else
		local canvas = Util.create("Frame", {
			Name = "Canvas",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			ZIndex = zIndex or 2,
		}, holder)
		Util.create("UIScale", { Scale = px / 20 }, canvas)

		for _, spec in Icons.Shapes[key] or Icons.Shapes.dot do
			local shape = Util.create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(spec[1], spec[2]),
				Size = UDim2.fromOffset(spec[3], spec[4]),
				Rotation = spec[7] or 0,
				BorderSizePixel = 0,
				BackgroundColor3 = color,
				BackgroundTransparency = spec[5] == "f" and 0 or 1,
				ZIndex = zIndex or 2,
			}, canvas)
			Util.corner(shape, spec[6] or 0)
			if spec[5] == "f" then
				parts[#parts + 1] = { instance = shape, property = "BackgroundColor3" }
			else
				local stroke = Util.stroke(shape, color, spec[8] or 1.5, 0)
				parts[#parts + 1] = { instance = stroke, property = "Color" }
			end
		end
	end

	local icon = { holder = holder }

	function icon.setColor(newColor, info)
		for _, part in parts do
			Util.tween(part.instance, info, { [part.property] = newColor })
		end
	end

	return icon
end

return Icons
end)

-- ============================================================================
-- [4/11] Module: Library.Elements (source: Elements.lua)
-- ============================================================================
__register("Library.Elements", function(script, require)
local UserInputService = game:GetService("UserInputService")

local Util = require(script.Parent.Util)
local Theme = require(script.Parent.Theme)
local Icons = require(script.Parent.Icons)

local C = Theme.Colors
local T = Theme.Tween

local create, tween, label = Util.create, Util.tween, Util.label

local Elements = {}

local function safeCall(callback, ...)
	if not callback then
		return
	end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(callback, table.unpack(args, 1, args.n))
		if not ok then
			warn(err)
		end
	end)
end

local function nextOrder(section)
	section.counter = section.counter + 1
	return section.counter
end

local function createRow(section, name, description, reserve)
	reserve = reserve or 84
	local row = create("Frame", {
		Name = name,
		LayoutOrder = nextOrder(section),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardHover,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, section.Body)
	Util.corner(row, 9)

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 1,
	}, row)

	local info = create("Frame", {
		Name = "Info",
		Size = UDim2.new(1, -reserve, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, row)
	Util.padding(info, 10, reserve == 0 and 14 or 0, 10, 14)
	Util.list(info, 2)

	local title = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 20),
		Text = name,
		TextSize = 13,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, info)

	local detail
	if description and description ~= "" then
		detail = label({
			Name = "Description",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = description,
			TextSize = 12,
			TextColor3 = C.secondary,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, info)
	end

	return row, hit, title, detail, info
end

local function hoverRow(section, row, extra)
	local entry = section.Window.Hover:Register(row, section.Region, function(hovered)
		tween(row, T.Fast, { BackgroundTransparency = hovered and 0 or 1 })
		if extra then
			extra(hovered)
		end
	end, nil)
	section.maid:Give(entry)
	return entry
end

local function finish(section, cfg, object, row, title, detail)
	function object:SetName(text)
		title.Text = text
	end

	function object:SetDescription(text)
		if detail then
			detail.Text = text
		end
	end

	function object:SetCallback(callback)
		self.Callback = callback
	end

	function object:SetVisible(visible)
		row.Visible = visible
	end

	function object:Destroy()
		row:Destroy()
	end

	if cfg.Flag then
		section.Window.Flags[cfg.Flag] = object
	end

	section.maid:Give(object)
	return object
end

local function normalize(cfg, key)
	if type(cfg) == "string" then
		return { [key] = cfg }
	end
	return cfg or {}
end

function Elements.Button(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail = createRow(section, cfg.Name or "Button", cfg.Description)
	local icon = Icons.create(row, "chevright", 16, C.muted, UDim2.new(1, -24, 0.5, 0))
	local press = create("UIScale", { Scale = 1 }, row)

	hoverRow(section, row, function(hovered)
		icon.setColor(hovered and C.text or C.muted, T.Fast)
	end)

	local object = { Instance = row, Type = "Button", Callback = cfg.Callback }

	function object:Fire()
		safeCall(self.Callback)
	end

	hit.MouseButton1Click:Connect(function()
		object:Fire()
	end)
	hit.MouseButton1Down:Connect(function()
		tween(press, T.Press, { Scale = 0.985 })
	end)
	hit.MouseButton1Up:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
	end)
	hit.MouseLeave:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
	end)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Toggle(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail = createRow(section, cfg.Name or "Toggle", cfg.Description)

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(38, 22),
		BackgroundColor3 = C.selected,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(track, 11)

	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = C.secondary,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, track)
	Util.corner(knob, 8)

	local object = { Instance = row, Type = "Toggle", Value = cfg.Default == true, Callback = cfg.Callback }

	local function render(animate)
		local info = animate and T.Fast or nil
		tween(track, info, { BackgroundColor3 = object.Value and C.accent or C.selected })
		tween(knob, info, {
			Position = object.Value and UDim2.new(0, 19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = object.Value and C.white or C.secondary,
		})
	end

	function object:SetValue(value, silent)
		value = value == true
		if value == self.Value then
			return
		end
		self.Value = value
		render(true)
		if not silent then
			safeCall(self.Callback, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	render(false)
	hoverRow(section, row)

	hit.MouseButton1Click:Connect(function()
		object:SetValue(not object.Value)
	end)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Label(section, cfg)
	cfg = normalize(cfg, "Text")
	local frame = create("Frame", {
		Name = "Label",
		LayoutOrder = nextOrder(section),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, section.Body)
	Util.padding(frame, 8, 14, 8, 14)

	local text = label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Text or "",
		TextSize = 12,
		TextColor3 = C.secondary,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, frame)

	local object = { Instance = frame, Type = "Label" }

	function object:SetText(value)
		text.Text = value
	end

	function object:SetVisible(visible)
		frame.Visible = visible
	end

	function object:Destroy()
		frame:Destroy()
	end

	section.maid:Give(object)
	return object
end

function Elements.Slider(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, info = createRow(section, cfg.Name or "Slider", cfg.Description, 0)
	title.Size = UDim2.new(1, -80, 0, 20)

	local min = cfg.Min or 0
	local max = cfg.Max or 100
	local increment = cfg.Increment or 1
	local suffix = cfg.Suffix or ""
	local decimals = 0
	local incrementText = tostring(increment)
	local dot = string.find(incrementText, ".", 1, true)
	if dot then
		decimals = #incrementText - dot
	end

	local valueLabel = label({
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 10),
		Size = UDim2.fromOffset(70, 20),
		Text = "",
		TextSize = 12,
		Font = Enum.Font.Code,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	}, row)

	local holder = create("TextButton", {
		Name = "Drag",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
	}, info)

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = C.selected,
		BorderSizePixel = 0,
	}, holder)
	Util.corner(track, 2)

	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
	}, track)
	Util.corner(fill, 2)

	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
	}, fill)
	Util.corner(knob, 8)

	local function snap(value)
		value = math.clamp(value, min, max)
		value = math.floor((value - min) / increment + 0.5) * increment + min
		return math.clamp(tonumber(string.format("%." .. decimals .. "f", value)), min, max)
	end

	local object = { Instance = row, Type = "Slider", Callback = cfg.Callback }
	object.Value = snap(cfg.Default or min)

	local function render(animate)
		local alpha = max == min and 0 or (object.Value - min) / (max - min)
		tween(fill, animate and T.Fast or nil, { Size = UDim2.fromScale(alpha, 1) })
		valueLabel.Text = string.format("%." .. decimals .. "f", object.Value) .. suffix
	end

	function object:SetValue(value, silent, instant)
		value = snap(tonumber(value) or self.Value)
		if value == self.Value then
			return
		end
		self.Value = value
		render(not instant)
		if not silent then
			safeCall(self.Callback, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	local dragging = false

	local function update(positionX)
		local width = track.AbsoluteSize.X
		if width <= 0 then
			return
		end
		local alpha = math.clamp((positionX - track.AbsolutePosition.X) / width, 0, 1)
		object:SetValue(min + (max - min) * alpha, false, true)
	end

	holder.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			section.Region.ScrollingEnabled = false
			tween(knob, T.Fast, { Size = UDim2.fromOffset(15, 15) })
			update(input.Position.X)
		end
	end)

	section.maid:Give(UserInputService.InputChanged:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			update(input.Position.X)
		end
	end))

	section.maid:Give(UserInputService.InputEnded:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			dragging = false
			if section.Region.Parent then
				section.Region.ScrollingEnabled = true
			end
			tween(knob, T.Fast, { Size = UDim2.fromOffset(12, 12) })
		end
	end))

	render(false)
	hoverRow(section, row)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Dropdown(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, info = createRow(section, cfg.Name or "Dropdown", cfg.Description, 0)
	title.Size = UDim2.new(1, -190, 0, 20)
	hit.Size = UDim2.new(1, 0, 0, 40)

	local multi = cfg.Multi == true
	local options = table.clone(cfg.Options or {})
	local selected = {}
	local items = {}

	local object = { Instance = row, Type = "Dropdown", Callback = cfg.Callback, Multi = multi, Opened = false }

	local valueLabel = label({
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -40, 0, 10),
		Size = UDim2.fromOffset(150, 20),
		Text = "",
		TextSize = 12,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 2,
	}, row)

	local arrow = Icons.create(row, "chevdown", 14, C.muted, UDim2.new(1, -24, 0, 20))

	local list = create("Frame", {
		Name = "List",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
	}, info)
	Util.padding(list, 6, 0, 0, 0)
	Util.list(list, 2)

	local function refreshText()
		local names = {}
		for _, option in options do
			if selected[option] then
				table.insert(names, option)
			end
		end
		valueLabel.Text = #names > 0 and table.concat(names, ", ") or (cfg.Placeholder or "Select")
	end

	local function refreshMarks()
		for option, item in items do
			local on = selected[option] == true
			tween(item.label, T.Fast, { TextColor3 = on and C.text or C.secondary })
			tween(item.dot, T.Fast, { BackgroundTransparency = on and 0 or 1 })
		end
	end

	function object:GetValue()
		if multi then
			local result = {}
			for _, option in options do
				if selected[option] then
					table.insert(result, option)
				end
			end
			return result
		end
		for _, option in options do
			if selected[option] then
				return option
			end
		end
		return nil
	end

	function object:Open()
		self.Opened = true
		list.Visible = true
		tween(arrow.holder, T.Slow, { Rotation = 180 })
	end

	function object:Close()
		self.Opened = false
		list.Visible = false
		tween(arrow.holder, T.Slow, { Rotation = 0 })
		for _, item in items do
			item.button.BackgroundTransparency = 1
		end
	end

	local function choose(option)
		if multi then
			selected[option] = not selected[option] or nil
		else
			selected = { [option] = true }
		end
		refreshText()
		refreshMarks()
		safeCall(object.Callback, object:GetValue())
		if not multi then
			object:Close()
		end
	end

	local function build()
		for _, item in items do
			item.button:Destroy()
		end
		items = {}
		for index, option in options do
			local button = create("TextButton", {
				Name = option,
				LayoutOrder = index,
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundColor3 = C.selected,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, list)
			Util.corner(button, 7)
			local text = label({
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -40, 1, 0),
				Text = option,
				TextSize = 12,
				TextColor3 = C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, button)
			local mark = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = C.accent,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, button)
			Util.corner(mark, 3)
			button.MouseEnter:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 0 })
			end)
			button.MouseLeave:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 1 })
			end)
			button.MouseButton1Click:Connect(function()
				choose(option)
			end)
			items[option] = { button = button, label = text, dot = mark }
		end
		refreshMarks()
	end

	function object:SetValue(value, silent)
		selected = {}
		if multi and type(value) == "table" then
			for _, option in value do
				selected[option] = true
			end
		elseif type(value) == "string" then
			selected[value] = true
		end
		refreshText()
		refreshMarks()
		if not silent then
			safeCall(self.Callback, self:GetValue())
		end
	end

	function object:SetOptions(newOptions)
		options = table.clone(newOptions)
		local valid = {}
		for _, option in options do
			valid[option] = selected[option]
		end
		selected = valid
		build()
		refreshText()
	end

	if multi and type(cfg.Default) == "table" then
		for _, option in cfg.Default do
			selected[option] = true
		end
	elseif type(cfg.Default) == "string" then
		selected[cfg.Default] = true
	end

	build()
	refreshText()
	hoverRow(section, row)

	hit.MouseButton1Click:Connect(function()
		if object.Opened then
			object:Close()
		else
			object:Open()
		end
	end)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Input(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail = createRow(section, cfg.Name or "Input", cfg.Description, 160)

	local box = create("TextBox", {
		Name = "Box",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(146, 30),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Text = cfg.Default and tostring(cfg.Default) or "",
		PlaceholderText = cfg.Placeholder or "",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.text,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		ZIndex = 2,
	}, row)
	Util.corner(box, 8)
	Util.padding(box, 0, 8, 0, 8)
	local stroke = Util.stroke(box, C.border, 1)

	local object = { Instance = row, Type = "Input", Callback = cfg.Callback, Value = box.Text }

	if cfg.Numeric then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local cleaned = string.gsub(box.Text, "[^%d%.%-]", "")
			if cleaned ~= box.Text then
				box.Text = cleaned
			end
		end)
	end

	box.Focused:Connect(function()
		tween(stroke, T.Fast, { Color = C.accent })
	end)

	box.FocusLost:Connect(function(enterPressed)
		tween(stroke, T.Fast, { Color = C.border })
		object.Value = box.Text
		safeCall(object.Callback, box.Text, enterPressed)
	end)

	function object:SetValue(value, silent)
		box.Text = tostring(value)
		self.Value = box.Text
		if not silent then
			safeCall(self.Callback, box.Text, false)
		end
	end

	function object:GetValue()
		return self.Value
	end

	hoverRow(section, row)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Keybind(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail = createRow(section, cfg.Name or "Keybind", cfg.Description, 110)

	local button = create("TextButton", {
		Name = "Key",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(88, 28),
		BackgroundColor3 = C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(button, 8)
	local stroke = Util.stroke(button, C.border, 1)

	local text = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 12,
		Font = Enum.Font.Code,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	}, button)

	local object = {
		Instance = row,
		Type = "Keybind",
		Value = cfg.Default,
		Callback = cfg.Callback,
		Changed = cfg.OnChanged,
	}
	local listening = false

	local function render()
		text.Text = listening and "..." or (object.Value and object.Value.Name or "None")
		tween(text, T.Fast, { TextColor3 = listening and C.accent or C.text })
		tween(stroke, T.Fast, { Color = listening and C.accent or C.border })
	end

	function object:SetValue(value, silent)
		if type(value) == "string" then
			local ok, key = pcall(function()
				return Enum.KeyCode[value]
			end)
			value = ok and key or nil
		end
		self.Value = value
		render()
		if not silent then
			safeCall(self.Changed, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	local function startListening()
		listening = true
		render()
	end

	button.MouseButton1Click:Connect(startListening)
	hit.MouseButton1Click:Connect(startListening)

	section.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				if input.KeyCode == Enum.KeyCode.Escape then
					render()
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					object:SetValue(nil)
				else
					object:SetValue(input.KeyCode)
				end
			end
			return
		end
		if not processed and object.Value and input.KeyCode == object.Value then
			safeCall(object.Callback)
		end
	end))

	render()
	hoverRow(section, row)

	return finish(section, cfg, object, row, title, detail)
end

return Elements
end)

-- ============================================================================
-- [5/11] Module: Library.Highlighter (source: Highlighter.lua)
-- ============================================================================
__register("Library.Highlighter", function(script, require)
local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local S = Theme.Syntax

local Highlighter = {}

local KEYWORDS = {
	["and"] = true,
	["break"] = true,
	["continue"] = true,
	["do"] = true,
	["else"] = true,
	["elseif"] = true,
	["end"] = true,
	["export"] = true,
	["for"] = true,
	["function"] = true,
	["if"] = true,
	["in"] = true,
	["local"] = true,
	["not"] = true,
	["or"] = true,
	["repeat"] = true,
	["return"] = true,
	["self"] = true,
	["then"] = true,
	["type"] = true,
	["until"] = true,
	["while"] = true,
}

local BOOLEANS = {
	["true"] = true,
	["false"] = true,
	["nil"] = true,
}

local BUILTINS = {
	["assert"] = true,
	["bit32"] = true,
	["buffer"] = true,
	["CFrame"] = true,
	["Color3"] = true,
	["ColorSequence"] = true,
	["coroutine"] = true,
	["debug"] = true,
	["Enum"] = true,
	["error"] = true,
	["game"] = true,
	["getmetatable"] = true,
	["Instance"] = true,
	["ipairs"] = true,
	["loadstring"] = true,
	["math"] = true,
	["next"] = true,
	["NumberRange"] = true,
	["NumberSequence"] = true,
	["os"] = true,
	["pairs"] = true,
	["pcall"] = true,
	["print"] = true,
	["rawequal"] = true,
	["rawget"] = true,
	["rawlen"] = true,
	["rawset"] = true,
	["Ray"] = true,
	["Rect"] = true,
	["require"] = true,
	["script"] = true,
	["select"] = true,
	["setmetatable"] = true,
	["shared"] = true,
	["string"] = true,
	["table"] = true,
	["task"] = true,
	["tick"] = true,
	["time"] = true,
	["tonumber"] = true,
	["tostring"] = true,
	["TweenInfo"] = true,
	["type"] = true,
	["typeof"] = true,
	["UDim"] = true,
	["UDim2"] = true,
	["unpack"] = true,
	["utf8"] = true,
	["Vector2"] = true,
	["Vector3"] = true,
	["warn"] = true,
	["workspace"] = true,
	["xpcall"] = true,
	["_G"] = true,
}

local function matchLongBracket(src, pos)
	if string.sub(src, pos, pos) ~= "[" then
		return nil
	end
	local i = pos + 1
	local len = #src
	while i <= len and string.sub(src, i, i) == "=" do
		i = i + 1
	end
	if i <= len and string.sub(src, i, i) == "[" then
		return i - pos - 1
	end
	return nil
end

local function wrap(colorHex, rawText)
	return '<font color="' .. colorHex .. '">' .. Util.escape(rawText) .. "</font>"
end

local function isIdentStart(ch)
	return string.match(ch, "^[A-Za-z_]$") ~= nil
end

local function isIdentChar(ch)
	return string.match(ch, "^[A-Za-z0-9_]$") ~= nil
end

local function isDigit(ch)
	return string.match(ch, "^%d$") ~= nil
end

function Highlighter.Tokenize(source)
	source = tostring(source or "")
	local tokens = {}
	local n = #source
	local i = 1

	while i <= n do
		local ch = string.sub(source, i, i)

		-- Whitespace
		if ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then
			local j = i + 1
			while j <= n do
				local c = string.sub(source, j, j)
				if c ~= " " and c ~= "\t" and c ~= "\n" and c ~= "\r" then
					break
				end
				j = j + 1
			end
			tokens[#tokens + 1] = { kind = "ws", text = string.sub(source, i, j - 1) }
			i = j

		-- Comments
		elseif ch == "-" and string.sub(source, i + 1, i + 1) == "-" then
			local eq = matchLongBracket(source, i + 2)
			if eq then
				local closer = "]" .. string.rep("=", eq) .. "]"
				local _, stop = string.find(source, closer, i + 4 + eq, true)
				local endPos = stop or n
				tokens[#tokens + 1] = { kind = "comment", text = string.sub(source, i, endPos), unclosed = stop == nil }
				i = endPos + 1
			else
				local nl = string.find(source, "\n", i + 2, true)
				local endPos = nl and (nl - 1) or n
				tokens[#tokens + 1] = { kind = "comment", text = string.sub(source, i, endPos) }
				i = endPos + 1
			end

		-- Long bracket strings
		elseif ch == "[" and matchLongBracket(source, i) ~= nil then
			local eq = matchLongBracket(source, i)
			local closer = "]" .. string.rep("=", eq) .. "]"
			local _, stop = string.find(source, closer, i + 2 + eq, true)
			local endPos = stop or n
			tokens[#tokens + 1] = { kind = "string", text = string.sub(source, i, endPos), unclosed = stop == nil }
			i = endPos + 1

		-- Quoted / interpolated strings
		elseif ch == '"' or ch == "'" or ch == "`" then
			local quote = ch
			local j = i + 1
			local closed = false
			while j <= n do
				local c = string.sub(source, j, j)
				if c == "\\" then
					j = j + 2
				elseif c == quote then
					closed = true
					j = j + 1
					break
				elseif c == "\n" and quote ~= "`" then
					break
				else
					j = j + 1
				end
			end
			tokens[#tokens + 1] = { kind = "string", text = string.sub(source, i, j - 1), unclosed = not closed }
			i = j

		-- Numbers
		elseif isDigit(ch) or (ch == "." and i < n and isDigit(string.sub(source, i + 1, i + 1))) then
			local j = i
			local nextCh = string.sub(source, i + 1, i + 1)
			if ch == "0" and (nextCh == "x" or nextCh == "X") then
				j = i + 2
				while j <= n and string.match(string.sub(source, j, j), "^[%da-fA-F_]$") do
					j = j + 1
				end
			elseif ch == "0" and (nextCh == "b" or nextCh == "B") then
				j = i + 2
				while j <= n and string.match(string.sub(source, j, j), "^[01_]$") do
					j = j + 1
				end
			else
				while j <= n and string.match(string.sub(source, j, j), "^[%d_]$") do
					j = j + 1
				end
				if j <= n and string.sub(source, j, j) == "." then
					j = j + 1
					while j <= n and string.match(string.sub(source, j, j), "^[%d_]$") do
						j = j + 1
					end
				end
				local exp = string.sub(source, j, j)
				if exp == "e" or exp == "E" then
					j = j + 1
					local sign = string.sub(source, j, j)
					if sign == "+" or sign == "-" then
						j = j + 1
					end
					while j <= n and string.match(string.sub(source, j, j), "^[%d_]$") do
						j = j + 1
					end
				end
			end
			tokens[#tokens + 1] = { kind = "number", text = string.sub(source, i, j - 1) }
			i = j

		-- Identifiers & keywords
		elseif isIdentStart(ch) then
			local j = i + 1
			while j <= n and isIdentChar(string.sub(source, j, j)) do
				j = j + 1
			end
			local word = string.sub(source, i, j - 1)
			local kind = "ident"
			if KEYWORDS[word] then
				kind = "keyword"
			elseif BOOLEANS[word] then
				kind = "boolean"
			elseif BUILTINS[word] then
				kind = "builtin"
			else
				local peek = string.match(source, "^%s*([%(])", j)
				if peek == "(" then
					kind = "func"
				end
			end
			tokens[#tokens + 1] = { kind = kind, text = word }
			i = j

		-- Multi-character operators / punctuation
		else
			local two = string.sub(source, i, i + 1)
			local three = string.sub(source, i, i + 2)
			if three == "..." or three == "..=" then
				tokens[#tokens + 1] = { kind = "op", text = three }
				i = i + 3
			elseif
				two == "=="
				or two == "~="
				or two == "<="
				or two == ">="
				or two == ".."
				or two == "+="
				or two == "-="
				or two == "*="
				or two == "/="
				or two == "//"
				or two == "->"
				or two == "::"
			then
				tokens[#tokens + 1] = { kind = "op", text = two }
				i = i + 2
			else
				tokens[#tokens + 1] = { kind = "op", text = ch }
				i = i + 1
			end
		end
	end

	return tokens
end

function Highlighter.Format(source, enabled)
	source = tostring(source or "")
	if enabled == false then
		return Util.escape(source)
	end
	local tokens = Highlighter.Tokenize(source)
	local parts = table.create and table.create(#tokens) or {}
	for idx, tok in tokens do
		local kind = tok.kind
		if kind == "ws" or kind == "ident" then
			parts[idx] = Util.escape(tok.text)
		elseif kind == "keyword" then
			parts[idx] = wrap(S.keyword, tok.text)
		elseif kind == "boolean" then
			parts[idx] = wrap(S.boolean, tok.text)
		elseif kind == "builtin" then
			parts[idx] = wrap(S.builtin, tok.text)
		elseif kind == "string" then
			parts[idx] = wrap(S.string, tok.text)
		elseif kind == "number" then
			parts[idx] = wrap(S.number, tok.text)
		elseif kind == "comment" then
			parts[idx] = wrap(S.comment, tok.text)
		elseif kind == "func" then
			parts[idx] = wrap(S.func, tok.text)
		else
			parts[idx] = wrap(S.operator, tok.text)
		end
	end
	return table.concat(parts)
end

-- Returns ok (boolean), message (string)
function Highlighter.Validate(source, chunkName)
	source = tostring(source or "")

	-- Prefer real Luau compilation check when loadstring is allowed
	if type(loadstring) == "function" then
		local callOk, fn, err = pcall(loadstring, source, chunkName or "@script.lua")
		if callOk then
			if type(fn) == "function" then
				return true, "Valid Luau syntax"
			end
			return false, tostring(err or "Syntax error")
		end
	end

	-- Pure-Luau structural fallback (for standard LocalScripts where loadstring is disabled)
	local tokens = Highlighter.Tokenize(source)
	local openers = { ["("] = ")", ["{"] = "}", ["["] = "]" }
	local closers = { [")"] = "(", ["}"] = "{", ["]"] = "[" }
	local stack = {}
	local line = 1

	for _, tok in tokens do
		if tok.unclosed then
			return false, string.format("Line %d: unclosed %s", line, tok.kind)
		end
		if tok.kind == "op" then
			if openers[tok.text] then
				table.insert(stack, { ch = tok.text, line = line })
			elseif closers[tok.text] then
				local top = stack[#stack]
				if not top or top.ch ~= closers[tok.text] then
					return false, string.format("Line %d: unexpected '%s'", line, tok.text)
				end
				table.remove(stack)
			end
		elseif tok.kind == "keyword" then
			if tok.text == "function" or tok.text == "do" or tok.text == "then" or tok.text == "repeat" then
				-- Avoid double-counting `elseif ... then`
				if tok.text == "then" and stack[#stack] and stack[#stack].ch == "elseif" then
					stack[#stack].ch = "then"
				else
					table.insert(stack, { ch = tok.text, line = line })
				end
			elseif tok.text == "elseif" then
				if stack[#stack] and stack[#stack].ch == "then" then
					stack[#stack].ch = "elseif"
				end
			elseif tok.text == "until" then
				local top = stack[#stack]
				if not top or top.ch ~= "repeat" then
					return false, string.format("Line %d: unexpected 'until'", line)
				end
				table.remove(stack)
			elseif tok.text == "end" then
				local top = stack[#stack]
				if not top or (top.ch ~= "function" and top.ch ~= "do" and top.ch ~= "then") then
					return false, string.format("Line %d: unexpected 'end'", line)
				end
				table.remove(stack)
			end
		end
		local _, nl = string.gsub(tok.text, "\n", "")
		line = line + nl
	end

	if #stack > 0 then
		local top = stack[#stack]
		return false, string.format("Line %d: unclosed '%s'", top.line, top.ch)
	end

	return true, "Valid syntax"
end

return Highlighter
end)

-- ============================================================================
-- [6/11] Module: Library.Templates (source: Templates.lua)
-- ============================================================================
__register("Library.Templates", function(script, require)
local Templates = {}

Templates.List = {
	{
		Id = "client_ui",
		Name = "Client UI Controller",
		DefaultFile = "UIController.client.lua",
		Category = "Client",
		Kind = "LocalScript",
		Description = "Starter LocalScript with PlayerGui mounting and UserInputService keybinds.",
		Content = [[-- Client UI Controller
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local state = {
	enabled = true,
	toggleKey = Enum.KeyCode.RightShift,
}

local function setVisible(visible)
	state.enabled = visible
	print("[UIController] Visible:", visible)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == state.toggleKey then
		setVisible(not state.enabled)
	end
end)

print("[UIController] Ready for", player.Name, "in", playerGui.Name)
]],
	},
	{
		Id = "server_data",
		Name = "Server Data Manager",
		DefaultFile = "DataManager.server.lua",
		Category = "Server",
		Kind = "ServerScript",
		Description = "Server player lifecycle handler with safe session caching and save hooks.",
		Content = [[-- Server Data Manager
local Players = game:GetService("Players")

local DEFAULT_DATA = {
	Coins = 100,
	Level = 1,
	Settings = {
		Music = true,
		Shadows = true,
	},
}

local sessions = {}

local function cloneDefaults()
	return {
		Coins = DEFAULT_DATA.Coins,
		Level = DEFAULT_DATA.Level,
		Settings = table.clone(DEFAULT_DATA.Settings),
	}
end

local function onPlayerAdded(player)
	sessions[player.UserId] = cloneDefaults()
	print("[DataManager] Loaded profile for", player.Name)
end

local function onPlayerRemoving(player)
	local profile = sessions[player.UserId]
	if profile then
		sessions[player.UserId] = nil
		print("[DataManager] Saved profile for", player.Name)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
]],
	},
	{
		Id = "module_util",
		Name = "Utility Module",
		DefaultFile = "Utilities.lua",
		Category = "Module",
		Kind = "ModuleScript",
		Description = "Reusable ModuleScript with table helpers, clamping, and safe invocation.",
		Content = [[-- Utility Module
local Utilities = {}

function Utilities.Lerp(a, b, alpha)
	return a + (b - a) * math.clamp(alpha, 0, 1)
end

function Utilities.DeepCopy(source)
	if type(source) ~= "table" then
		return source
	end
	local copy = {}
	for key, value in source do
		copy[key] = Utilities.DeepCopy(value)
	end
	return copy
end

function Utilities.SafeCall(fn, ...)
	local ok, result = pcall(fn, ...)
	if not ok then
		warn("[Utilities]", result)
		return nil
	end
	return result
end

return Utilities
]],
	},
	{
		Id = "module_signal",
		Name = "Signal & Cleanup",
		DefaultFile = "Signal.lua",
		Category = "Module",
		Kind = "ModuleScript",
		Description = "Lightweight event Signal class with Connect, Once, Fire, and Destroy.",
		Content = [[-- Lightweight Signal Module
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _listeners = {} }, Signal)
end

function Signal:Connect(callback)
	local token = { fn = callback, once = false }
	self._listeners[token] = true
	return {
		Disconnect = function()
			self._listeners[token] = nil
		end,
	}
end

function Signal:Once(callback)
	local conn
	conn = self:Connect(function(...)
		conn.Disconnect()
		callback(...)
	end)
	return conn
end

function Signal:Fire(...)
	for token in table.clone(self._listeners) do
		if self._listeners[token] then
			task.spawn(token.fn, ...)
		end
	end
end

function Signal:Destroy()
	table.clear(self._listeners)
end

return Signal
]],
	},
	{
		Id = "config_module",
		Name = "Config Settings Table",
		DefaultFile = "Config.lua",
		Category = "Config",
		Kind = "Config Module",
		Description = "Structured project configuration table with environment toggles and constants.",
		Content = [[-- Project Configuration
local Config = {
	AppName = "Lunor Hub",
	Version = "2.0.0",
	Debug = false,
	Network = {
		Timeout = 15,
		RetryCount = 3,
	},
	Defaults = {
		AutoSave = true,
		AutoSaveInterval = 2,
		Theme = "Dark",
	},
}

return Config
]],
	},
	{
		Id = "remote_client",
		Name = "Remote Event Client",
		DefaultFile = "Network.client.lua",
		Category = "Client",
		Kind = "LocalScript",
		Description = "Client-side RemoteEvent wrapper with dispatch queue and error protection.",
		Content = [[-- Remote Event Client
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:FindFirstChild("Remotes")

local function dispatch(eventName, payload)
	if not remotes then
		warn("[Network] Remotes folder not found")
		return false
	end
	local remote = remotes:FindFirstChild(eventName)
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(payload)
		return true
	end
	return false
end

dispatch("ClientReady", { timestamp = os.time() })
]],
	},
	{
		Id = "remote_server",
		Name = "Remote Event Router",
		DefaultFile = "Router.server.lua",
		Category = "Server",
		Kind = "ServerScript",
		Description = "Validated server-side RemoteEvent router with rate limiting per player.",
		Content = [[-- Server Remote Router
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
folder.Name = "Remotes"
folder.Parent = ReplicatedStorage

local handlers = {}
local lastCall = {}

local function register(name, cooldown, fn)
	local remote = folder:FindFirstChild(name) or Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = folder
	handlers[name] = fn

	remote.OnServerEvent:Connect(function(player, payload)
		local key = player.UserId .. ":" .. name
		local now = os.clock()
		if lastCall[key] and (now - lastCall[key]) < cooldown then
			return
		end
		lastCall[key] = now
		local ok, err = pcall(fn, player, payload)
		if not ok then
			warn("[Router]", name, err)
		end
	end)
end

register("Ping", 0.5, function(player)
	print("[Router] Ping from", player.Name)
end)
]],
	},
	{
		Id = "lunor_window",
		Name = "Lunor Classic Window",
		DefaultFile = "MyScript.client.lua",
		Category = "Client",
		Kind = "LocalScript",
		Description = "Starter script using Lunor Hub's classic CreateWindow / AddSection API.",
		Content = [[-- Lunor Hub Starter Window
local BUNDLE_URL = "https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua"
local Library = loadstring(game:HttpGet(BUNDLE_URL))()

local Window = Library:CreateWindow({
	Title = "My Script",
	ToggleKey = Enum.KeyCode.RightShift,
})

local Home = Window:AddNav({ Id = "home", Icon = "grid", Title = "Main" })
local Tab = Home:AddTab({ Id = "general", Name = "General", Icon = "code" })
local Section = Tab:AddSection("Controls")

Section:AddToggle({
	Name = "Enable Feature",
	Default = false,
	Flag = "Enabled",
	Callback = function(value)
		print("Feature enabled:", value)
	end,
})

Section:AddButton({
	Name = "Notify",
	Callback = function()
		Window:Notify({ Title = "Lunor Hub", Content = "Action triggered.", Type = "success" })
	end,
})
]],
	},
}

function Templates.GetById(id)
	for _, tpl in Templates.List do
		if tpl.Id == id then
			return tpl
		end
	end
	return nil
end

function Templates.DefaultContent(filename)
	local lower = string.lower(tostring(filename or ""))
	if string.sub(lower, -11) == ".client.lua" then
		return "-- " .. filename .. "\nlocal Players = game:GetService(\"Players\")\nlocal player = Players.LocalPlayer\n\nprint(\"Loaded " .. filename .. " for\", player.Name)\n"
	elseif string.sub(lower, -11) == ".server.lua" then
		return "-- " .. filename .. "\nlocal Players = game:GetService(\"Players\")\n\nprint(\"Server script started: " .. filename .. "\")\n"
	elseif string.sub(lower, -5) == ".json" then
		return "{\n\t\"name\": \"config\",\n\t\"enabled\": true\n}\n"
	end
	local modName = string.match(filename or "Module", "^([A-Za-z_][A-Za-z0-9_]*)") or "Module"
	return "-- " .. filename .. "\nlocal " .. modName .. " = {}\n\nfunction " .. modName .. ".Init()\n\treturn true\nend\n\nreturn " .. modName .. "\n"
end

return Templates
end)

-- ============================================================================
-- [7/11] Module: Library.Storage (source: Storage.lua)
-- ============================================================================
__register("Library.Storage", function(script, require)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Util = require(script.Parent.Util)
local Templates = require(script.Parent.Templates)

local Storage = {}
Storage.__index = Storage

local STORAGE_FOLDER = "LunorHub"
local STORAGE_FILE = "LunorHub/workspace_v2.json"
local PLUGIN_KEY = "LunorHub_Workspace_v2"
local ATTR_KEY = "LunorHub_Workspace_v2"

local DEFAULT_SETTINGS = {
	AutoSave = true,
	AutoSaveInterval = 2,
	SyntaxHighlight = true,
	LineNumbers = true,
	FontSize = 13,
	DefaultExt = ".lua",
	ToggleKey = "RightShift",
	ScriptQuota = 20,
	StorageQuotaBytes = 16384,
}

local function detectBackend(options)
	options = options or {}

	if type(options.Storage) == "table" and type(options.Storage.Load) == "function" and type(options.Storage.Save) == "function" then
		return {
			name = options.Storage.Name or "Custom",
			load = function()
				local ok, data = pcall(options.Storage.Load)
				return ok and data or nil
			end,
			save = function(json)
				local ok, err = pcall(options.Storage.Save, json)
				return ok, err
			end,
		}
	end

	if options.Plugin then
		local pluginRef = options.Plugin
		local canRead = pcall(function()
			return type(pluginRef.GetSetting) == "function" and type(pluginRef.SetSetting) == "function"
		end)
		if canRead then
			return {
				name = "PluginSetting",
				load = function()
					local ok, data = pcall(pluginRef.GetSetting, pluginRef, PLUGIN_KEY)
					return ok and type(data) == "string" and data or nil
				end,
				save = function(json)
					local ok, err = pcall(pluginRef.SetSetting, pluginRef, PLUGIN_KEY, json)
					return ok, err
				end,
			}
		end
	end

	local hasFs = type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function"
	if hasFs then
		return {
			name = "FileSystem",
			load = function()
				local okExists, exists = pcall(isfile, STORAGE_FILE)
				if not okExists or not exists then
					return nil
				end
				local okRead, content = pcall(readfile, STORAGE_FILE)
				return okRead and type(content) == "string" and content or nil
			end,
			save = function(json)
				if type(makefolder) == "function" then
					local hasFolder = type(isfolder) == "function" and select(2, pcall(isfolder, STORAGE_FOLDER))
					if not hasFolder then
						pcall(makefolder, STORAGE_FOLDER)
					end
				end
				local okWrite, err = pcall(writefile, STORAGE_FILE, json)
				return okWrite, err
			end,
		}
	end

	local lp = Players.LocalPlayer
	if lp and type(lp.GetAttribute) == "function" and type(lp.SetAttribute) == "function" then
		return {
			name = "SessionAttr",
			load = function()
				local ok, val = pcall(lp.GetAttribute, lp, ATTR_KEY)
				return ok and type(val) == "string" and val ~= "" and val or nil
			end,
			save = function(json)
				local ok, err = pcall(lp.SetAttribute, lp, ATTR_KEY, json)
				return ok, err
			end,
		}
	end

	local memoryBlob = nil
	return {
		name = "Memory",
		load = function()
			return memoryBlob
		end,
		save = function(json)
			memoryBlob = json
			return true
		end,
	}
end

local function createDefaultData()
	local now = Util.now()
	if now <= 0 then
		now = 1789464000
	end

	local p1 = {
		Id = "proj_lunor_core",
		Name = "Lunor Core",
		Description = "Main client UI & runtime",
		Language = "Luau",
		Status = "Active",
		Color = "green",
		CreatedAt = now - 86400 * 6,
		UpdatedAt = now - 120,
		Nodes = {
			{
				Id = "f_main",
				Name = "Main.client.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 6,
				UpdatedAt = now - 120,
				SavedAt = now - 120,
				Content = [[-- Lunor Core — Entry Client Script
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(script.Parent.Config)
local UI = require(script.Parent.UI)
local Utilities = require(script.Parent.Utilities)

local player = Players.LocalPlayer

local function bootstrap()
	local startedAt = os.clock()
	UI.Mount(player:WaitForChild("PlayerGui"), Config)

	local elapsed = math.round((os.clock() - startedAt) * 1000)
	Utilities.Log("Lunor Core initialized in " .. tostring(elapsed) .. "ms")
	return true
end

local ok, err = pcall(bootstrap)
if not ok then
	warn("[LunorCore] Startup error:", err)
end
]],
			},
			{
				Id = "f_config",
				Name = "Config.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 5,
				UpdatedAt = now - 900,
				SavedAt = now - 900,
				Content = [[-- Lunor Core Configuration
local Config = {
	Name = "Lunor Hub",
	Version = "2.4.0",
	ToggleKey = Enum.KeyCode.RightShift,
	AutoSave = true,
	AutoSaveDelay = 2,
	Palette = {
		Background = "#0B0B0B",
		Card = "#151515",
		Accent = "#3478F6",
		Success = "#35D878",
	},
	Features = {
		SyntaxHighlight = true,
		LineNumbers = true,
		LiveSearch = true,
	},
}

return Config
]],
			},
			{
				Id = "f_ui",
				Name = "UI.lua",
				Type = "file",
				ParentId = nil,
				Modified = true,
				CreatedAt = now - 86400 * 4,
				UpdatedAt = now - 300,
				SavedAt = now - 2400,
				Content = [[-- UI Mounting & Theme Helpers
local TweenService = game:GetService("TweenService")

local UI = {}

local FAST = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

function UI.Tween(instance, goal)
	local tween = TweenService:Create(instance, FAST, goal)
	tween:Play()
	return tween
end

function UI.Mount(playerGui, config)
	local existing = playerGui:FindFirstChild(config.Name)
	if existing then
		existing:Destroy()
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = config.Name
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.Parent = playerGui
	return screen
end

return UI
]],
			},
			{
				Id = "f_utilities",
				Name = "Utilities.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 4,
				UpdatedAt = now - 3600,
				SavedAt = now - 3600,
				Content = [[-- Shared Utility Helpers
local Utilities = {}

function Utilities.Log(message)
	print("[Lunor]", tostring(message))
end

function Utilities.Clamp(value, minVal, maxVal)
	return math.clamp(value, minVal, maxVal)
end

function Utilities.FormatBytes(bytes)
	if bytes >= 1024 then
		return string.format("%.1f KB", bytes / 1024)
	end
	return string.format("%d B", bytes)
end

function Utilities.Debounce(waitTime, fn)
	local token = 0
	return function(...)
		token += 1
		local current = token
		local args = table.pack(...)
		task.delay(waitTime, function()
			if current == token then
				fn(table.unpack(args, 1, args.n))
			end
		end)
	end
end

return Utilities
]],
			},
			{
				Id = "f_functions",
				Name = "Functions.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 3,
				UpdatedAt = now - 5400,
				SavedAt = now - 5400,
				Content = [[-- Functional Actions & Event Bindings
local Functions = {}

local registry = {}

function Functions.Register(name, handler)
	assert(type(name) == "string", "Action name must be a string")
	assert(type(handler) == "function", "Handler must be a function")
	registry[name] = handler
end

function Functions.Invoke(name, ...)
	local handler = registry[name]
	if not handler then
		warn("[Functions] Unknown action:", name)
		return false, nil
	end
	return pcall(handler, ...)
end

function Functions.List()
	local names = {}
	for key in registry do
		table.insert(names, key)
	end
	table.sort(names)
	return names
end

return Functions
]],
			},
			{
				Id = "dir_modules",
				Name = "modules",
				Type = "folder",
				ParentId = nil,
				CreatedAt = now - 86400 * 3,
				UpdatedAt = now - 7200,
			},
			{
				Id = "dir_components",
				Name = "components",
				Type = "folder",
				ParentId = "dir_modules",
				CreatedAt = now - 86400 * 2,
				UpdatedAt = now - 7200,
			},
			{
				Id = "f_signal",
				Name = "Signal.lua",
				Type = "file",
				ParentId = "dir_modules",
				Modified = false,
				CreatedAt = now - 86400 * 2,
				UpdatedAt = now - 7200,
				SavedAt = now - 7200,
				Content = Templates.GetById("module_signal").Content,
			},
			{
				Id = "f_card",
				Name = "Card.lua",
				Type = "file",
				ParentId = "dir_components",
				Modified = false,
				CreatedAt = now - 86400 * 1,
				UpdatedAt = now - 10800,
				SavedAt = now - 10800,
				Content = [[-- Dark Card Component
local Card = {}

function Card.Create(parent, radius)
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.fromHex("#151515")
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 18)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromHex("#242424")
	stroke.Thickness = 1
	stroke.Parent = frame

	return frame
end

return Card
]],
			},
			{
				Id = "dir_server",
				Name = "server",
				Type = "folder",
				ParentId = nil,
				CreatedAt = now - 86400 * 2,
				UpdatedAt = now - 14400,
			},
			{
				Id = "f_router",
				Name = "Router.server.lua",
				Type = "file",
				ParentId = "dir_server",
				Modified = false,
				CreatedAt = now - 86400 * 2,
				UpdatedAt = now - 14400,
				SavedAt = now - 14400,
				Content = Templates.GetById("remote_server").Content,
			},
		},
	}

	local p2 = {
		Id = "proj_combat",
		Name = "Combat Engine",
		Description = "Hitboxes & skill cooldowns",
		Language = "Luau",
		Status = "In Progress",
		Color = "blue",
		CreatedAt = now - 86400 * 12,
		UpdatedAt = now - 3600 * 5,
		Nodes = {
			{
				Id = "c_main",
				Name = "Combat.client.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 10,
				UpdatedAt = now - 3600 * 5,
				SavedAt = now - 3600 * 5,
				Content = [[-- Combat Input Controller
local UserInputService = game:GetService("UserInputService")
local Cooldowns = require(script.Parent.Cooldowns)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.Q and Cooldowns.Ready("Dash", 1.5) then
		print("[Combat] Dash triggered")
	end
end)
]],
			},
			{
				Id = "c_server",
				Name = "Validator.server.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 9,
				UpdatedAt = now - 3600 * 8,
				SavedAt = now - 3600 * 8,
				Content = [[-- Server Hit Validation
local MAX_REACH = 14

local function validateHit(origin, target)
	if not origin or not target then
		return false
	end
	return (origin.Position - target.Position).Magnitude <= MAX_REACH
end

print("[Validator] Active reach:", MAX_REACH)
]],
			},
			{
				Id = "c_cd",
				Name = "Cooldowns.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 8,
				UpdatedAt = now - 3600 * 12,
				SavedAt = now - 3600 * 12,
				Content = [[-- Ability Cooldown Tracker
local Cooldowns = {}
local stamps = {}

function Cooldowns.Ready(key, duration)
	local now = os.clock()
	if stamps[key] and (now - stamps[key]) < duration then
		return false
	end
	stamps[key] = now
	return true
end

function Cooldowns.Remaining(key, duration)
	local last = stamps[key]
	if not last then
		return 0
	end
	return math.max(0, duration - (os.clock() - last))
end

return Cooldowns
]],
			},
		},
	}

	local p3 = {
		Id = "proj_admin",
		Name = "Admin Suite",
		Description = "Moderation & command parser",
		Language = "Luau",
		Status = "In Progress",
		Color = "yellow",
		CreatedAt = now - 86400 * 18,
		UpdatedAt = now - 86400,
		Nodes = {
			{
				Id = "a_cmd",
				Name = "Commands.server.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 18,
				UpdatedAt = now - 86400,
				SavedAt = now - 86400,
				Content = [[-- Admin Command Registry
local Commands = {}

function Commands.Parse(text)
	local parts = string.split(text, " ")
	local name = string.lower(parts[1] or "")
	table.remove(parts, 1)
	return name, parts
end

print("[AdminSuite] Command parser online")
]],
			},
			{
				Id = "a_perms",
				Name = "Permissions.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 16,
				UpdatedAt = now - 86400 * 2,
				SavedAt = now - 86400 * 2,
				Content = [[-- Role Permission Levels
local Permissions = {
	Owner = 100,
	Admin = 70,
	Moderator = 40,
	Member = 10,
}

function Permissions.HasAccess(rank, required)
	return (rank or 0) >= (required or 0)
end

return Permissions
]],
			},
		},
	}

	return {
		Version = 2,
		ActiveProjectId = p1.Id,
		ActiveFolderId = nil,
		ActiveFileId = "f_main",
		OpenTabs = {
			{ ProjectId = p1.Id, FileId = "f_main" },
			{ ProjectId = p1.Id, FileId = "f_config" },
		},
		Settings = table.clone(DEFAULT_SETTINGS),
		Projects = { p1, p2, p3 },
		Activity = {
			{ Action = "edit", Label = "Main.client.lua", Project = "Lunor Core", Timestamp = now - 120 },
			{ Action = "edit", Label = "UI.lua", Project = "Lunor Core", Timestamp = now - 300 },
			{ Action = "save", Label = "Config.lua", Project = "Lunor Core", Timestamp = now - 900 },
			{ Action = "save", Label = "Utilities.lua", Project = "Lunor Core", Timestamp = now - 3600 },
			{ Action = "create", Label = "Functions.lua", Project = "Lunor Core", Timestamp = now - 5400 },
		},
		EditBuckets = { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 },
		LastSavedAt = now - 120,
		TotalEdits = 14,
	}
end

local function sanitizeSettings(raw)
	local out = table.clone(DEFAULT_SETTINGS)
	if type(raw) == "table" then
		for k, v in raw do
			if DEFAULT_SETTINGS[k] ~= nil and type(v) == type(DEFAULT_SETTINGS[k]) then
				out[k] = v
			end
		end
	end
	return out
end

function Storage.new(options)
	local self = setmetatable({}, Storage)
	self.options = options or {}
	self.backend = detectBackend(self.options)
	self.Changed = Util.Signal.new()
	self.FileUpdated = Util.Signal.new()
	self.Persisted = Util.Signal.new()
	self._saveToken = 0
	self._destroyed = false

	local loaded = self:_loadFromBackend()
	if loaded then
		self.data = loaded
	else
		self.data = createDefaultData()
		self:Persist(true)
	end

	return self
end

function Storage:_loadFromBackend()
	local raw = self.backend.load()
	if type(raw) ~= "string" or raw == "" then
		return nil
	end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(decoded) ~= "table" or type(decoded.Projects) ~= "table" or #decoded.Projects == 0 then
		return nil
	end
	decoded.Settings = sanitizeSettings(decoded.Settings)
	decoded.OpenTabs = type(decoded.OpenTabs) == "table" and decoded.OpenTabs or {}
	decoded.Activity = type(decoded.Activity) == "table" and decoded.Activity or {}
	decoded.EditBuckets = type(decoded.EditBuckets) == "table" and #decoded.EditBuckets >= 6 and decoded.EditBuckets
		or { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 }
	decoded.TotalEdits = tonumber(decoded.TotalEdits) or 0
	decoded.LastSavedAt = tonumber(decoded.LastSavedAt) or Util.now()

	local activeExists = false
	for _, proj in decoded.Projects do
		proj.Nodes = type(proj.Nodes) == "table" and proj.Nodes or {}
		proj.Language = proj.Language or "Luau"
		proj.Status = proj.Status or "Active"
		proj.Color = proj.Color or "blue"
		if proj.Id == decoded.ActiveProjectId then
			activeExists = true
		end
	end
	if not activeExists then
		decoded.ActiveProjectId = decoded.Projects[1].Id
		decoded.ActiveFolderId = nil
	end
	return decoded
end

function Storage:GetBackendName()
	return self.backend.name
end

function Storage:GetSettings()
	return self.data.Settings
end

function Storage:UpdateSetting(key, value)
	if DEFAULT_SETTINGS[key] == nil then
		return
	end
	self.data.Settings[key] = value
	self:Persist(true)
	self.Changed:Fire("settings", key)
end

function Storage:_recordActivity(action, label, projectName)
	local list = self.data.Activity
	table.insert(list, 1, {
		Action = action,
		Label = label,
		Project = projectName or "",
		Timestamp = Util.now(),
	})
	while #list > 30 do
		table.remove(list)
	end
	local buckets = self.data.EditBuckets
	if #buckets > 0 then
		buckets[#buckets] = math.min(24, (buckets[#buckets] or 1) + 1)
	end
	self.data.TotalEdits = (self.data.TotalEdits or 0) + 1
end

function Storage:Persist(silent)
	local okEnc, json = pcall(HttpService.JSONEncode, HttpService, self.data)
	if not okEnc then
		return false, tostring(json)
	end
	self.data.LastSavedAt = Util.now()
	local okSave, err = self.backend.save(json)
	if okSave and not silent then
		self.Persisted:Fire(self.data.LastSavedAt)
	end
	return okSave, err
end

function Storage:ScheduleAutoSave(projectId, fileId)
	local settings = self.data.Settings
	if not settings.AutoSave then
		return
	end
	self._saveToken = self._saveToken + 1
	local token = self._saveToken
	local delaySec = math.clamp(tonumber(settings.AutoSaveInterval) or 2, 0.5, 60)
	task.delay(delaySec, function()
		if self._destroyed or token ~= self._saveToken then
			return
		end
		if projectId and fileId then
			self:SaveFile(projectId, fileId, true)
		else
			self:SaveAll()
		end
	end)
end

-- Project accessors
function Storage:GetProjects()
	return self.data.Projects
end

function Storage:GetProject(projectId)
	for _, proj in self.data.Projects do
		if proj.Id == projectId then
			return proj
		end
	end
	return nil
end

function Storage:GetActiveProject()
	local proj = self:GetProject(self.data.ActiveProjectId)
	if not proj and #self.data.Projects > 0 then
		proj = self.data.Projects[1]
		self.data.ActiveProjectId = proj.Id
		self.data.ActiveFolderId = nil
	end
	return proj
end

function Storage:SetActiveProject(projectId)
	local proj = self:GetProject(projectId)
	if not proj then
		return false
	end
	self.data.ActiveProjectId = proj.Id
	self.data.ActiveFolderId = nil
	self:Persist(true)
	self.Changed:Fire("activeProject", proj.Id)
	return true
end

function Storage:GetActiveFolderId()
	local proj = self:GetActiveProject()
	if not proj or not self.data.ActiveFolderId then
		return nil
	end
	local node = self:GetNode(proj.Id, self.data.ActiveFolderId)
	if not node or node.Type ~= "folder" then
		self.data.ActiveFolderId = nil
		return nil
	end
	return node.Id
end

function Storage:SetActiveFolder(folderId)
	local proj = self:GetActiveProject()
	if not proj then
		return
	end
	if folderId ~= nil then
		local node = self:GetNode(proj.Id, folderId)
		if not node or node.Type ~= "folder" then
			return
		end
	end
	self.data.ActiveFolderId = folderId
	self.Changed:Fire("activeFolder", folderId)
end

function Storage:CreateProject(cfg)
	cfg = cfg or {}
	local name = Util.trim(cfg.Name or "")
	if name == "" then
		return nil, "Project name cannot be empty"
	end
	local colors = { "blue", "green", "yellow", "red" }
	local now = Util.now()
	local proj = {
		Id = Util.id("proj"),
		Name = name,
		Description = Util.trim(cfg.Description or "Custom Luau project"),
		Language = cfg.Language or "Luau",
		Status = cfg.Status or "Active",
		Color = cfg.Color or colors[(#self.data.Projects % #colors) + 1],
		CreatedAt = now,
		UpdatedAt = now,
		Nodes = {},
	}
	if cfg.WithStarter ~= false then
		table.insert(proj.Nodes, {
			Id = Util.id("file"),
			Name = "Main.client.lua",
			Type = "file",
			ParentId = nil,
			Modified = false,
			CreatedAt = now,
			UpdatedAt = now,
			SavedAt = now,
			Content = Templates.DefaultContent("Main.client.lua"),
		})
	end
	table.insert(self.data.Projects, 1, proj)
	self.data.ActiveProjectId = proj.Id
	self.data.ActiveFolderId = nil
	self:_recordActivity("create_project", proj.Name, proj.Name)
	self:Persist(true)
	self.Changed:Fire("projects", proj.Id)
	return proj
end

function Storage:RenameProject(projectId, newName)
	newName = Util.trim(newName or "")
	if newName == "" then
		return false, "Project name cannot be empty"
	end
	local proj = self:GetProject(projectId)
	if not proj then
		return false, "Project not found"
	end
	proj.Name = newName
	proj.UpdatedAt = Util.now()
	self:_recordActivity("rename_project", newName, newName)
	self:Persist(true)
	self.Changed:Fire("projects", projectId)
	return true
end

function Storage:SetProjectStatus(projectId, status)
	local proj = self:GetProject(projectId)
	if not proj then
		return false
	end
	proj.Status = status
	proj.UpdatedAt = Util.now()
	self:Persist(true)
	self.Changed:Fire("projects", projectId)
	return true
end

function Storage:DeleteProject(projectId)
	if #self.data.Projects <= 1 then
		return false, "At least one project must remain in the workspace"
	end
	for idx, proj in self.data.Projects do
		if proj.Id == projectId then
			table.remove(self.data.Projects, idx)
			-- Close open tabs belonging to deleted project
			local kept = {}
			for _, tab in self.data.OpenTabs do
				if tab.ProjectId ~= projectId then
					table.insert(kept, tab)
				end
			end
			self.data.OpenTabs = kept
			if self.data.ActiveProjectId == projectId then
				self.data.ActiveProjectId = self.data.Projects[1].Id
				self.data.ActiveFolderId = nil
			end
			self:_recordActivity("delete_project", proj.Name, proj.Name)
			self:Persist(true)
			self.Changed:Fire("projects", projectId)
			return true
		end
	end
	return false, "Project not found"
end

-- Node (file & folder) helpers
function Storage:GetNode(projectId, nodeId)
	local proj = self:GetProject(projectId)
	if not proj or not nodeId then
		return nil
	end
	for _, node in proj.Nodes do
		if node.Id == nodeId then
			return node
		end
	end
	return nil
end

function Storage:GetChildren(projectId, parentId, filterQuery)
	local proj = self:GetProject(projectId)
	if not proj then
		return {}
	end
	local query = filterQuery and string.lower(Util.trim(filterQuery)) or ""
	local folders = {}
	local files = {}
	for _, node in proj.Nodes do
		local matchesParent = (query ~= "") or (node.ParentId == parentId)
		if matchesParent then
			if query == "" or string.find(string.lower(node.Name), query, 1, true) then
				if node.Type == "folder" then
					table.insert(folders, node)
				else
					table.insert(files, node)
				end
			end
		end
	end
	table.sort(folders, function(a, b)
		return string.lower(a.Name) < string.lower(b.Name)
	end)
	table.sort(files, function(a, b)
		return (a.CreatedAt or 0) < (b.CreatedAt or 0)
	end)
	local combined = {}
	for _, f in folders do
		table.insert(combined, f)
	end
	for _, f in files do
		table.insert(combined, f)
	end
	return combined
end

function Storage:GetFolders(projectId)
	local proj = self:GetProject(projectId)
	if not proj then
		return {}
	end
	local result = {}
	for _, node in proj.Nodes do
		if node.Type == "folder" then
			table.insert(result, node)
		end
	end
	table.sort(result, function(a, b)
		return string.lower(self:GetNodePath(projectId, a.Id)) < string.lower(self:GetNodePath(projectId, b.Id))
	end)
	return result
end

function Storage:GetNodePath(projectId, nodeId)
	if not nodeId then
		return "root/"
	end
	local segments = {}
	local currentId = nodeId
	local guard = 0
	while currentId and guard < 32 do
		guard = guard + 1
		local node = self:GetNode(projectId, currentId)
		if not node then
			break
		end
		table.insert(segments, 1, node.Name)
		currentId = node.ParentId
	end
	if #segments == 0 then
		return "root/"
	end
	local last = self:GetNode(projectId, nodeId)
	return table.concat(segments, "/") .. (last and last.Type == "folder" and "/" or "")
end

function Storage:GetBreadcrumbs(projectId, folderId)
	local crumbs = {}
	local currentId = folderId
	local guard = 0
	while currentId and guard < 32 do
		guard = guard + 1
		local node = self:GetNode(projectId, currentId)
		if not node then
			break
		end
		table.insert(crumbs, 1, { Id = node.Id, Name = node.Name })
		currentId = node.ParentId
	end
	table.insert(crumbs, 1, { Id = nil, Name = "root" })
	return crumbs
end

function Storage:_hasSiblingName(projectId, parentId, name, ignoreId)
	local proj = self:GetProject(projectId)
	if not proj then
		return false
	end
	local target = string.lower(name)
	for _, node in proj.Nodes do
		if node.ParentId == parentId and node.Id ~= ignoreId and string.lower(node.Name) == target then
			return true
		end
	end
	return false
end

function Storage:CreateFolder(projectId, parentId, name)
	local proj = self:GetProject(projectId)
	if not proj then
		return nil, "Project not found"
	end
	name = string.gsub(Util.trim(name or ""), "[/\\]", "")
	if name == "" then
		return nil, "Folder name cannot be empty"
	end
	if parentId ~= nil then
		local pNode = self:GetNode(projectId, parentId)
		if not pNode or pNode.Type ~= "folder" then
			return nil, "Parent folder not found"
		end
	end
	if self:_hasSiblingName(projectId, parentId, name) then
		return nil, "A file or folder named '" .. name .. "' already exists here"
	end
	local now = Util.now()
	local folder = {
		Id = Util.id("dir"),
		Name = name,
		Type = "folder",
		ParentId = parentId,
		CreatedAt = now,
		UpdatedAt = now,
	}
	table.insert(proj.Nodes, folder)
	proj.UpdatedAt = now
	self:_recordActivity("create_folder", name .. "/", proj.Name)
	self:Persist(true)
	self.Changed:Fire("nodes", projectId)
	return folder
end

function Storage:CreateFile(projectId, parentId, name, content)
	local proj = self:GetProject(projectId)
	if not proj then
		return nil, "Project not found"
	end
	name = string.gsub(Util.trim(name or ""), "[/\\]", "")
	if name == "" then
		return nil, "File name cannot be empty"
	end
	if not string.find(name, ".", 1, true) then
		name = name .. (self.data.Settings.DefaultExt or ".lua")
	end
	if parentId ~= nil then
		local pNode = self:GetNode(projectId, parentId)
		if not pNode or pNode.Type ~= "folder" then
			return nil, "Parent folder not found"
		end
	end
	if self:_hasSiblingName(projectId, parentId, name) then
		return nil, "A file named '" .. name .. "' already exists in this folder"
	end
	local now = Util.now()
	local file = {
		Id = Util.id("file"),
		Name = name,
		Type = "file",
		ParentId = parentId,
		Content = content ~= nil and tostring(content) or Templates.DefaultContent(name),
		Modified = false,
		CreatedAt = now,
		UpdatedAt = now,
		SavedAt = now,
	}
	table.insert(proj.Nodes, file)
	proj.UpdatedAt = now
	self:_recordActivity("create", name, proj.Name)
	self:Persist(true)
	self.Changed:Fire("nodes", projectId)
	return file
end

function Storage:RenameNode(projectId, nodeId, newName)
	local proj = self:GetProject(projectId)
	local node = self:GetNode(projectId, nodeId)
	if not proj or not node then
		return false, "Item not found"
	end
	newName = string.gsub(Util.trim(newName or ""), "[/\\]", "")
	if newName == "" then
		return false, "Name cannot be empty"
	end
	if self:_hasSiblingName(projectId, node.ParentId, newName, nodeId) then
		return false, "An item named '" .. newName .. "' already exists here"
	end
	node.Name = newName
	node.UpdatedAt = Util.now()
	proj.UpdatedAt = node.UpdatedAt
	self:_recordActivity("rename", newName, proj.Name)
	self:Persist(true)
	self.Changed:Fire("nodes", projectId)
	return true
end

function Storage:DeleteNode(projectId, nodeId)
	local proj = self:GetProject(projectId)
	local target = self:GetNode(projectId, nodeId)
	if not proj or not target then
		return false, "Item not found"
	end

	-- Collect node + all recursive descendants
	local toRemove = { [nodeId] = true }
	local changed = true
	while changed do
		changed = false
		for _, node in proj.Nodes do
			if not toRemove[node.Id] and node.ParentId and toRemove[node.ParentId] then
				toRemove[node.Id] = true
				changed = true
			end
		end
	end

	local remaining = {}
	for _, node in proj.Nodes do
		if not toRemove[node.Id] then
			table.insert(remaining, node)
		end
	end
	proj.Nodes = remaining

	local keptTabs = {}
	for _, tab in self.data.OpenTabs do
		if not (tab.ProjectId == projectId and toRemove[tab.FileId]) then
			table.insert(keptTabs, tab)
		end
	end
	self.data.OpenTabs = keptTabs

	if self.data.ActiveProjectId == projectId and self.data.ActiveFolderId and toRemove[self.data.ActiveFolderId] then
		self.data.ActiveFolderId = target.ParentId
	end
	if self.data.ActiveFileId and toRemove[self.data.ActiveFileId] then
		self.data.ActiveFileId = keptTabs[1] and keptTabs[1].FileId or nil
	end

	proj.UpdatedAt = Util.now()
	self:_recordActivity("delete", target.Name, proj.Name)
	self:Persist(true)
	self.Changed:Fire("nodes", projectId)
	return true
end

function Storage:UpdateFileContent(projectId, fileId, newContent)
	local proj = self:GetProject(projectId)
	local file = self:GetNode(projectId, fileId)
	if not proj or not file or file.Type ~= "file" then
		return false
	end
	newContent = tostring(newContent or "")
	if file.Content == newContent then
		return true
	end
	file.Content = newContent
	file.Modified = true
	file.UpdatedAt = Util.now()
	proj.UpdatedAt = file.UpdatedAt
	self.FileUpdated:Fire(projectId, fileId, false)
	self:ScheduleAutoSave(projectId, fileId)
	return true
end

function Storage:SaveFile(projectId, fileId, isAuto)
	local proj = self:GetProject(projectId)
	local file = self:GetNode(projectId, fileId)
	if not proj or not file or file.Type ~= "file" then
		return false
	end
	local now = Util.now()
	file.Modified = false
	file.SavedAt = now
	file.UpdatedAt = now
	proj.UpdatedAt = now
	self:_recordActivity(isAuto and "autosave" or "save", file.Name, proj.Name)
	self:Persist(false)
	self.FileUpdated:Fire(projectId, fileId, true)
	self.Changed:Fire("save", fileId)
	return true
end

function Storage:SaveAll()
	local now = Util.now()
	local savedCount = 0
	for _, proj in self.data.Projects do
		for _, node in proj.Nodes do
			if node.Type == "file" and node.Modified then
				node.Modified = false
				node.SavedAt = now
				savedCount = savedCount + 1
			end
		end
	end
	self:Persist(false)
	if savedCount > 0 then
		self.Changed:Fire("saveAll", savedCount)
	end
	return savedCount
end

-- Open editor tabs
function Storage:GetOpenTabs()
	local valid = {}
	for _, tab in self.data.OpenTabs do
		local file = self:GetNode(tab.ProjectId, tab.FileId)
		if file and file.Type == "file" then
			table.insert(valid, tab)
		end
	end
	self.data.OpenTabs = valid
	return valid
end

function Storage:OpenTab(projectId, fileId)
	local file = self:GetNode(projectId, fileId)
	if not file or file.Type ~= "file" then
		return false
	end
	local exists = false
	for _, tab in self.data.OpenTabs do
		if tab.ProjectId == projectId and tab.FileId == fileId then
			exists = true
			break
		end
	end
	if not exists then
		table.insert(self.data.OpenTabs, { ProjectId = projectId, FileId = fileId })
	end
	self.data.ActiveProjectId = projectId
	self.data.ActiveFileId = fileId
	self:Persist(true)
	self.Changed:Fire("tabs", fileId)
	return true
end

function Storage:CloseTab(projectId, fileId)
	for idx, tab in self.data.OpenTabs do
		if tab.ProjectId == projectId and tab.FileId == fileId then
			table.remove(self.data.OpenTabs, idx)
			if self.data.ActiveFileId == fileId then
				local nextTab = self.data.OpenTabs[math.min(idx, #self.data.OpenTabs)]
				self.data.ActiveFileId = nextTab and nextTab.FileId or nil
			end
			self:Persist(true)
			self.Changed:Fire("tabs", fileId)
			return true
		end
	end
	return false
end

-- Search across all projects, files, folders, and templates
function Storage:Search(query)
	query = string.lower(Util.trim(query or ""))
	if query == "" then
		return {}
	end
	local hits = {}
	for _, proj in self.data.Projects do
		if string.find(string.lower(proj.Name), query, 1, true) then
			table.insert(hits, {
				Kind = "project",
				Title = proj.Name,
				Subtitle = proj.Description or "Project",
				ProjectId = proj.Id,
			})
		end
		for _, node in proj.Nodes do
			local nameMatch = string.find(string.lower(node.Name), query, 1, true) ~= nil
			local contentMatch = node.Type == "file"
				and not nameMatch
				and string.find(string.lower(node.Content or ""), query, 1, true) ~= nil
			if nameMatch or contentMatch then
				table.insert(hits, {
					Kind = node.Type,
					Title = node.Name,
					Subtitle = proj.Name .. " / " .. self:GetNodePath(proj.Id, node.ParentId) .. (contentMatch and " (code match)" or ""),
					ProjectId = proj.Id,
					NodeId = node.Id,
				})
			end
		end
	end
	for _, tpl in Templates.List do
		if
			string.find(string.lower(tpl.Name), query, 1, true)
			or string.find(string.lower(tpl.Category), query, 1, true)
		then
			table.insert(hits, {
				Kind = "template",
				Title = tpl.Name,
				Subtitle = "Template • " .. tpl.Category,
				TemplateId = tpl.Id,
			})
		end
	end
	return hits
end

-- Live metrics for dashboard & analytics
function Storage:GetProjectStats(projectId)
	local proj = self:GetProject(projectId)
	local files, folders, modules, lines, bytes, unsaved = 0, 0, 0, 0, 0, 0
	if proj then
		for _, node in proj.Nodes do
			if node.Type == "folder" then
				folders = folders + 1
			else
				files = files + 1
				local _, cat = Util.fileKind(node.Name)
				if cat == "module" or cat == "config" then
					modules = modules + 1
				end
				local content = node.Content or ""
				lines = lines + Util.countLines(content)
				bytes = bytes + #content
				if node.Modified then
					unsaved = unsaved + 1
				end
			end
		end
	end
	return {
		files = files,
		folders = folders,
		modules = modules,
		lines = lines,
		bytes = bytes,
		unsaved = unsaved,
	}
end

function Storage:GetStats()
	local totalProjects = #self.data.Projects
	local activeProjects = 0
	local totalFiles = 0
	local totalFolders = 0
	local totalModules = 0
	local clientScripts = 0
	local serverScripts = 0
	local configFiles = 0
	local totalLines = 0
	local totalBytes = 0
	local unsavedFiles = 0
	local recentFiles = {}

	for _, proj in self.data.Projects do
		if proj.Status ~= "Archived" then
			activeProjects = activeProjects + 1
		end
		for _, node in proj.Nodes do
			if node.Type == "folder" then
				totalFolders = totalFolders + 1
			else
				totalFiles = totalFiles + 1
				local content = node.Content or ""
				local lineCount = Util.countLines(content)
				totalLines = totalLines + lineCount
				totalBytes = totalBytes + #content
				if node.Modified then
					unsavedFiles = unsavedFiles + 1
				end
				local _, cat = Util.fileKind(node.Name)
				if cat == "client" then
					clientScripts = clientScripts + 1
				elseif cat == "server" then
					serverScripts = serverScripts + 1
				elseif cat == "config" then
					configFiles = configFiles + 1
					totalModules = totalModules + 1
				else
					totalModules = totalModules + 1
				end
				table.insert(recentFiles, {
					ProjectId = proj.Id,
					ProjectName = proj.Name,
					FileId = node.Id,
					Name = node.Name,
					Lines = lineCount,
					Bytes = #content,
					Modified = node.Modified == true,
					UpdatedAt = node.UpdatedAt or 0,
				})
			end
		end
	end

	table.sort(recentFiles, function(a, b)
		return a.UpdatedAt > b.UpdatedAt
	end)

	local quota = math.max(totalFiles, self.data.Settings.ScriptQuota or 20)
	local storageQuota = math.max(1024, self.data.Settings.StorageQuotaBytes or 16384)
	local storagePct = math.clamp(math.floor((totalBytes / storageQuota) * 100 + 0.5), 1, 100)

	local denom = math.max(1, totalFiles)
	local pctModules = math.floor(((totalModules - configFiles) / denom) * 100 + 0.5)
	local pctScripts = math.floor(((clientScripts + serverScripts) / denom) * 100 + 0.5)
	local pctConfig = math.max(0, 100 - pctModules - pctScripts)

	local qualityScore = 100
	if totalFiles > 0 then
		qualityScore = math.clamp(math.floor(100 - (unsavedFiles / totalFiles) * 30), 40, 100)
	end

	return {
		totalProjects = totalProjects,
		activeProjects = activeProjects,
		totalFiles = totalFiles,
		totalFolders = totalFolders,
		totalModules = totalModules,
		clientScripts = clientScripts,
		serverScripts = serverScripts,
		configFiles = configFiles,
		totalLines = totalLines,
		totalBytes = totalBytes,
		unsavedFiles = unsavedFiles,
		scriptQuota = quota,
		storageQuota = storageQuota,
		storagePct = storagePct,
		pctScripts = pctScripts,
		pctModules = pctModules,
		pctConfig = pctConfig,
		qualityScore = qualityScore,
		recentFiles = recentFiles,
		editBuckets = self.data.EditBuckets,
		totalEdits = self.data.TotalEdits or 0,
		lastSavedAt = self.data.LastSavedAt,
		activity = self.data.Activity,
	}
end

-- Import / Export JSON
function Storage:ExportWorkspace()
	return HttpService:JSONEncode(self.data)
end

function Storage:ExportProject(projectId)
	local proj = self:GetProject(projectId)
	if not proj then
		return nil, "Project not found"
	end
	return HttpService:JSONEncode({ LunorProject = true, Version = 2, Project = proj })
end

function Storage:ExportFile(projectId, fileId)
	local file = self:GetNode(projectId, fileId)
	if not file or file.Type ~= "file" then
		return nil, "File not found"
	end
	return file.Content or ""
end

function Storage:ImportJson(jsonText)
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, tostring(jsonText or ""))
	if not ok or type(decoded) ~= "table" then
		return false, "Invalid JSON payload"
	end

	-- Case 1: Full workspace bundle
	if type(decoded.Projects) == "table" and #decoded.Projects > 0 then
		decoded.Settings = sanitizeSettings(decoded.Settings)
		decoded.OpenTabs = type(decoded.OpenTabs) == "table" and decoded.OpenTabs or {}
		decoded.Activity = type(decoded.Activity) == "table" and decoded.Activity or {}
		decoded.EditBuckets = type(decoded.EditBuckets) == "table" and decoded.EditBuckets
			or { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 }
		self.data = decoded
		if not self:GetProject(self.data.ActiveProjectId) then
			self.data.ActiveProjectId = self.data.Projects[1].Id
		end
		self.data.ActiveFolderId = nil
		self:Persist(true)
		self.Changed:Fire("importWorkspace")
		return true, string.format("Imported workspace (%d projects)", #decoded.Projects)
	end

	-- Case 2: Single exported project
	local projData = decoded.LunorProject and decoded.Project or (decoded.Name and type(decoded.Nodes) == "table" and decoded or nil)
	if projData then
		local now = Util.now()
		projData.Id = Util.id("proj")
		projData.UpdatedAt = now
		projData.Language = projData.Language or "Luau"
		projData.Status = projData.Status or "Active"
		projData.Color = projData.Color or "blue"
		table.insert(self.data.Projects, 1, projData)
		self.data.ActiveProjectId = projData.Id
		self.data.ActiveFolderId = nil
		self:_recordActivity("import_project", projData.Name, projData.Name)
		self:Persist(true)
		self.Changed:Fire("projects", projData.Id)
		return true, "Imported project '" .. tostring(projData.Name) .. "'"
	end

	return false, "JSON is not a recognized Lunor workspace or project"
end

function Storage:ResetDefaults()
	self.data = createDefaultData()
	self:Persist(true)
	self.Changed:Fire("reset")
end

function Storage:Destroy()
	self._destroyed = true
	self._saveToken = self._saveToken + 1
	self.Changed:Destroy()
	self.FileUpdated:Destroy()
	self.Persisted:Destroy()
end

return Storage
end)

-- ============================================================================
-- [8/11] Module: Library.Charts (source: Charts.lua)
-- ============================================================================
__register("Library.Charts", function(script, require)
local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local C = Theme.Colors
local create, tween, corner, stroke, label = Util.create, Util.tween, Util.corner, Util.stroke, Util.label

local Charts = {}

-- 1. Chunky split horizontal blue progress bar (matches Health Score bar)
function Charts.BlueBar(parent, size, position)
	local root = create("Frame", {
		Name = "BlueProgressBar",
		Position = position or UDim2.new(0, 0, 1, -24),
		Size = size or UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
	}, parent)

	local track = create("Frame", {
		Name = "Track",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.blueTrack,
		BorderSizePixel = 0,
	}, root)
	corner(track, 6)

	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.new(0.65, -2, 1, 0),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, root)
	corner(fill, 6)

	local divider = create("Frame", {
		Name = "Gap",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0.65, -2, 0, 0),
		Size = UDim2.new(0, 3, 1, 0),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, root)

	local api = { Instance = root }
	function api:SetRatio(ratio, animate)
		ratio = math.clamp(ratio or 0, 0.08, 1)
		local info = animate and Theme.Tween.Slow or nil
		local isFull = ratio >= 0.99
		tween(fill, info, { Size = UDim2.new(ratio, isFull and 0 or -2, 1, 0) })
		divider.Visible = not isFull
		tween(divider, info, { Position = UDim2.new(ratio, -2, 0, 0) })
	end
	return api
end

-- 2. Green horizontal slider indicator bar (matches Hydration bar)
function Charts.GreenProgress(parent, size, position)
	local root = create("Frame", {
		Name = "GreenProgressBar",
		Position = position or UDim2.new(0, 0, 1, -24),
		Size = size or UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, parent)
	corner(root, 6)

	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#121A15")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#1F5E34")),
			ColorSequenceKeypoint.new(1, C.green),
		}),
	}, root)

	local rail = create("Frame", {
		Name = "Rail",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.new(1, -20, 0, 2),
		BackgroundColor3 = Color3.fromHex("#7CF0A8"),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, root)
	corner(rail, 1)

	local handle = create("Frame", {
		Name = "Handle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.68, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, rail)
	corner(handle, 999)
	stroke(handle, C.pureWhite, 2, 0)

	local api = { Instance = root }
	function api:SetRatio(ratio, animate)
		ratio = math.clamp(ratio or 0.5, 0.04, 0.96)
		tween(handle, animate and Theme.Tween.Slow or nil, {
			Position = UDim2.fromScale(ratio, 0.5),
		})
	end
	return api
end

-- 3. 5-segment horizontal pill status indicator (matches Blood Pressure pills)
function Charts.SegmentedBar(parent, size, position)
	local root = create("Frame", {
		Name = "SegmentedBar",
		Position = position or UDim2.new(0, 0, 1, -22),
		Size = size or UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
	}, parent)

	local palette = {
		C.green,
		C.green,
		C.yellow,
		C.amber,
		C.red,
	}

	local segments = {}
	local count = #palette
	for i = 1, count do
		local seg = create("Frame", {
			Name = "Seg_" .. i,
			Position = UDim2.new((i - 1) / count, i == 1 and 0 or 2, 0, 0),
			Size = UDim2.new(1 / count, (i == 1 or i == count) and -2 or -4, 1, 0),
			BackgroundColor3 = palette[i],
			BorderSizePixel = 0,
		}, root)
		corner(seg, 5)
		segments[i] = seg
	end

	local api = { Instance = root, Segments = segments }
	function api:SetWeights(weights)
		for i, seg in segments do
			local active = not weights or weights[i] ~= false
			seg.BackgroundTransparency = active and 0 or 0.65
		end
	end
	return api
end

-- 4. Smooth multi-segment circular donut chart (matches Health Status chart)
function Charts.Donut(parent, diameter, thickness, position, bgColor)
	diameter = diameter or 84
	thickness = thickness or 11
	bgColor = bgColor or C.card

	local root = create("Frame", {
		Name = "DonutChart",
		Position = position or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(diameter, diameter),
		BackgroundTransparency = 1,
	}, parent)

	local ringCount = 72
	local radius = (diameter - thickness) * 0.5
	local cx = diameter * 0.5
	local cy = diameter * 0.5
	local stepRad = (math.pi * 2) / ringCount
	local arcW = (radius * stepRad) + 1.8

	local ringBars = {}
	for i = 1, ringCount do
		-- Start at top-right (-90 deg) going clockwise
		local angleRad = ((i - 1) / ringCount) * math.pi * 2 - math.pi * 0.5
		local px = cx + math.cos(angleRad) * radius
		local py = cy + math.sin(angleRad) * radius
		local bar = create("Frame", {
			Name = "Arc_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(px, py),
			Size = UDim2.fromOffset(thickness, arcW),
			Rotation = math.deg(angleRad),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, root)
		corner(bar, 2)
		ringBars[i] = bar
	end

	local innerSize = diameter - thickness * 2 + 2
	local inner = create("Frame", {
		Name = "InnerHole",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(innerSize, innerSize),
		BackgroundColor3 = bgColor,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, root)
	corner(inner, 999)

	local valueLabel = label({
		Name = "Percent",
		Size = UDim2.fromScale(1, 1),
		Text = "0%",
		TextSize = 16,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
	}, inner)

	local api = { Instance = root, Label = valueLabel }
	-- segments = { { ratio = 0.5, color = Color3 }, ... }
	function api:SetData(centerText, segDefs)
		valueLabel.Text = tostring(centerText or "0%")
		local total = 0
		for _, def in segDefs do
			total = total + math.max(0, def.ratio or 0)
		end
		if total <= 0 then
			for _, bar in ringBars do
				bar.BackgroundColor3 = C.selected
			end
			return
		end
		local cursor = 0
		local ranges = {}
		for _, def in segDefs do
			local span = (math.max(0, def.ratio or 0) / total) * ringCount
			local startIdx = cursor + 1
			local endIdx = cursor + span
			table.insert(ranges, { s = startIdx, e = endIdx, color = def.color })
			cursor = endIdx
		end
		for i, bar in ringBars do
			local chosen = C.selected
			for _, r in ranges do
				if i >= r.s and i <= r.e + 0.001 then
					chosen = r.color
					break
				end
			end
			bar.BackgroundColor3 = chosen
		end
	end

	return api
end

-- 5. Overlapping multi-line flowing wave chart (matches Blood Count card)
function Charts.WaveLines(parent, width, height, position)
	local root = create("Frame", {
		Name = "WaveChart",
		Position = position or UDim2.new(0, 12, 1, -54),
		Size = UDim2.fromOffset(width, height),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, parent)

	local api = { Instance = root }
	function api:SetSeries(seed)
		Util.clearChildren(root, false)
		seed = tonumber(seed) or 1
		local steps = 26
		local curves = {
			{ color = C.muted, amp = 0.28, freq = 1.65, phase = 0.4 + seed * 0.15, thick = 1.3, trans = 0.35, z = 1 },
			{ color = C.red, amp = 0.34, freq = 1.85, phase = 1.8 + seed * 0.22, thick = 1.5, trans = 0.15, z = 2 },
			{ color = C.textSoft, amp = 0.30, freq = 2.05, phase = 3.1 + seed * 0.1, thick = 1.6, trans = 0.25, z = 3 },
		}
		for _, curve in curves do
			local prevX, prevY
			for i = 0, steps do
				local t = i / steps
				local x = t * width
				local wave = math.sin(t * math.pi * 2 * curve.freq + curve.phase)
					+ 0.25 * math.cos(t * math.pi * 4 + curve.phase * 0.7)
				local env = 0.55 + 0.45 * math.sin(t * math.pi)
				local y = (height * 0.54) - (wave * env * height * curve.amp)
				y = math.clamp(y, 3, height - 3)
				if prevX then
					Util.line(root, prevX, prevY, x, y, curve.thick, curve.color, curve.trans, curve.z)
				end
				prevX, prevY = x, y
			end
		end
	end
	return api
end

-- 6. Stepped blue histogram bar chart (matches Glucoge Label card)
function Charts.SteppedBars(parent, size, position)
	local root = create("Frame", {
		Name = "SteppedBarChart",
		Position = position or UDim2.new(0, 14, 1, -50),
		Size = size or UDim2.new(1, -28, 0, 40),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, parent)

	local api = { Instance = root }
	function api:SetValues(values)
		Util.clearChildren(root, false)
		values = values or { 4, 7, 11, 10, 7, 6, 9, 10, 7, 5, 8, 6 }
		local count = math.max(1, #values)
		local maxVal = 1
		for _, v in values do
			if v > maxVal then
				maxVal = v
			end
		end
		for i, v in values do
			local ratio = math.clamp(v / maxVal, 0.18, 1)
			local col = create("Frame", {
				Name = "Col_" .. i,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale((i - 1) / count, 1),
				Size = UDim2.new(1 / count, 1, ratio, 0),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
			}, root)
			create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, C.blue),
					ColorSequenceKeypoint.new(0.28, Color3.fromHex("#1F4B99")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#0E1D38")),
				}),
			}, col)
			create("Frame", {
				Name = "Cap",
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = C.blue,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, col)
		end
	end
	return api
end

return Charts
end)

-- ============================================================================
-- [9/11] Module: Library.Editor (source: Editor.lua)
-- ============================================================================
__register("Library.Editor", function(script, require)
local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)
local Highlighter = require(script.Parent.Highlighter)

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween
local create, corner, stroke, padding, list, hlist, label, tween =
	Util.create, Util.corner, Util.stroke, Util.padding, Util.list, Util.hlist, Util.label, Util.tween

local Editor = {}
Editor.__index = Editor

local function makePillButton(parent, cfg)
	local btn = create("TextButton", {
		Name = cfg.Name or "Btn",
		LayoutOrder = cfg.Order or 1,
		Size = cfg.Size or UDim2.fromOffset(cfg.Width or 74, cfg.Height or 28),
		BackgroundColor3 = cfg.Bg or C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = cfg.ZIndex or 3,
	}, parent)
	corner(btn, cfg.Radius or 14)
	local bStroke = stroke(btn, cfg.Border or C.border, 1, 0)

	local iconObj
	if cfg.Icon then
		local ix = cfg.Text and UDim2.new(0, 14, 0.5, 0) or UDim2.fromScale(0.5, 0.5)
		iconObj = Icons.create(btn, cfg.Icon, cfg.IconSize or 12, cfg.TextColor or C.textSoft, ix, (cfg.ZIndex or 3) + 1)
	end

	local lbl
	if cfg.Text then
		lbl = label({
			Position = cfg.Icon and UDim2.fromOffset(25, 0) or UDim2.fromOffset(0, 0),
			Size = cfg.Icon and UDim2.new(1, -30, 1, 0) or UDim2.fromScale(1, 1),
			Text = cfg.Text,
			TextSize = cfg.TextSize or 11,
			Font = cfg.Font or F.Medium,
			TextColor3 = cfg.TextColor or C.textSoft,
			TextXAlignment = cfg.Icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
			ZIndex = (cfg.ZIndex or 3) + 1,
		}, btn)
	end

	btn.MouseEnter:Connect(function()
		tween(btn, T.Fast, { BackgroundColor3 = cfg.HoverBg or C.cardHover })
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, T.Fast, { BackgroundColor3 = cfg.Bg or C.cardSecondary })
	end)
	if cfg.OnClick then
		btn.MouseButton1Click:Connect(cfg.OnClick)
	end

	return { Button = btn, Stroke = bStroke, Label = lbl, Icon = iconObj }
end

function Editor.new(parent, ctx)
	local self = setmetatable({}, Editor)
	self.store = ctx.store
	self.notify = ctx.notify
	self.modals = ctx.modals
	self.maid = Util.Maid.new()
	self.expanded = { dir_modules = true, dir_components = true, dir_server = true }
	self.searchQuery = ""
	self.activeProjectId = nil
	self.activeFileId = nil
	self._syncingText = false
	self._projectMenuOpen = false

	local root = create("Frame", {
		Name = "EditorView",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, parent)
	self.Root = root

	-- LEFT PANEL: Project & Nested Folder Explorer
	local explorer = Util.card(root, {
		Name = "ExplorerCard",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 250, 1, 0),
		ClipsDescendants = true,
	}, Theme.Radius.Card)
	self.Explorer = explorer

	-- Explorer top header
	local expHead = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
	}, explorer)
	padding(expHead, 12, 12, 6, 12)

	local projBtn = create("TextButton", {
		Name = "ProjectPicker",
		Size = UDim2.new(1, -68, 0, 30),
		BackgroundColor3 = C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, expHead)
	corner(projBtn, 15)
	stroke(projBtn, C.border, 1, 0)
	Icons.create(projBtn, "layers", 13, C.blue, UDim2.new(0, 15, 0.5, 0), 3)
	self.ProjLabel = label({
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Text = "Project",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, projBtn)
	Icons.create(projBtn, "chevdown", 10, C.secondary, UDim2.new(1, -14, 0.5, 0), 3)

	makePillButton(expHead, {
		Name = "NewFile",
		Size = UDim2.fromOffset(28, 28),
		Icon = "fileplus",
		IconSize = 13,
		OnClick = function()
			local proj = self.store:GetActiveProject()
			if proj then
				self.modals.createFile(proj.Id, self.store:GetActiveFolderId(), function(file)
					self:OpenFile(proj.Id, file.Id)
				end)
			end
		end,
	}).Button.Position = UDim2.new(1, -60, 0, 1)

	makePillButton(expHead, {
		Name = "NewFolder",
		Size = UDim2.fromOffset(28, 28),
		Icon = "folderplus",
		IconSize = 13,
		OnClick = function()
			local proj = self.store:GetActiveProject()
			if proj then
				self.modals.createFolder(proj.Id, self.store:GetActiveFolderId(), function(folder)
					self.expanded[folder.Id] = true
					self:Refresh()
				end)
			end
		end,
	}).Button.Position = UDim2.new(1, -28, 0, 1)

	-- Project dropdown popover inside explorer
	local projMenu = Util.card(explorer, {
		Name = "ProjectMenu",
		Position = UDim2.fromOffset(12, 46),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 25,
	}, 12, C.borderFocus)
	padding(projMenu, 6, 6, 6, 6)
	list(projMenu, 2)
	self.ProjMenu = projMenu

	projBtn.MouseButton1Click:Connect(function()
		self._projectMenuOpen = not self._projectMenuOpen
		if self._projectMenuOpen then
			self:_rebuildProjectMenu()
		end
		projMenu.Visible = self._projectMenuOpen
	end)

	-- Explorer search box
	local searchWrap = create("Frame", {
		Name = "SearchWrap",
		Position = UDim2.fromOffset(12, 54),
		Size = UDim2.new(1, -24, 0, 30),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, explorer)
	corner(searchWrap, 15)
	stroke(searchWrap, C.border, 1, 0)
	Icons.create(searchWrap, "search", 12, C.muted, UDim2.new(0, 14, 0.5, 0), 3)
	local searchBox = create("TextBox", {
		Name = "SearchInput",
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = F.Regular,
		TextSize = 11,
		TextColor3 = C.text,
		PlaceholderText = "Filter files...",
		PlaceholderColor3 = C.muted,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, searchWrap)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.searchQuery = searchBox.Text
		self:RefreshTree()
	end)

	-- Divider
	create("Frame", {
		Name = "Div",
		Position = UDim2.fromOffset(12, 94),
		Size = UDim2.new(1, -24, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, explorer)

	-- File tree scroller
	local tree = create("ScrollingFrame", {
		Name = "FileTree",
		Position = UDim2.fromOffset(0, 100),
		Size = UDim2.new(1, 0, 1, -138),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, explorer)
	padding(tree, 4, 10, 8, 10)
	list(tree, 2)
	self.Tree = tree

	-- Explorer bottom footer
	local expFoot = create("Frame", {
		Name = "Footer",
		Position = UDim2.new(0, 0, 1, -36),
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
	}, explorer)
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, expFoot)
	self.ExplorerStats = label({
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Text = "0 files • 0 folders",
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.muted,
	}, expFoot)

	-- RIGHT PANEL: Multi-Tab Luau Code Editor
	local panel = Util.card(root, {
		Name = "CodeEditorCard",
		Position = UDim2.fromOffset(262, 0),
		Size = UDim2.new(1, -262, 1, 0),
		ClipsDescendants = true,
	}, Theme.Radius.Card)
	self.Panel = panel

	-- Open Tabs Bar
	local tabBar = create("ScrollingFrame", {
		Name = "TabBar",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, panel)
	padding(tabBar, 7, 12, 7, 12)
	hlist(tabBar, 6)
	self.TabBar = tabBar

	create("Frame", {
		Name = "TabDiv",
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, panel)

	-- Editor Action Toolbar
	local toolbar = create("Frame", {
		Name = "Toolbar",
		Position = UDim2.fromOffset(0, 43),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
	}, panel)
	padding(toolbar, 0, 14, 0, 14)

	self.PathLabel = label({
		Name = "FilePath",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -330, 1, 0),
		Text = "No file selected",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, toolbar)

	local toolActions = create("Frame", {
		Name = "Actions",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(322, 28),
		BackgroundTransparency = 1,
	}, toolbar)
	hlist(toolActions, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	self.SaveBtn = makePillButton(toolActions, {
		Name = "SaveBtn",
		Order = 1,
		Width = 68,
		Text = "Save",
		Icon = "save",
		Bg = C.blueTint,
		HoverBg = C.blue,
		Border = C.blue,
		TextColor = C.text,
		OnClick = function()
			self:SaveActive()
		end,
	})

	makePillButton(toolActions, {
		Name = "ValidateBtn",
		Order = 2,
		Width = 76,
		Text = "Check",
		Icon = "check",
		OnClick = function()
			self:ValidateActive(true)
		end,
	})

	makePillButton(toolActions, {
		Name = "ImportBtn",
		Order = 3,
		Width = 28,
		Icon = "upload",
		OnClick = function()
			self.modals.importData()
		end,
	})

	makePillButton(toolActions, {
		Name = "ExportBtn",
		Order = 4,
		Width = 28,
		Icon = "download",
		OnClick = function()
			if self.activeProjectId and self.activeFileId then
				local file = self.store:GetNode(self.activeProjectId, self.activeFileId)
				if file then
					self.modals.exportData(file.Name, file.Content or "")
				end
			else
				self.modals.exportData("Workspace JSON", self.store:ExportWorkspace())
			end
		end,
	})

	makePillButton(toolActions, {
		Name = "RenameBtn",
		Order = 5,
		Width = 28,
		Icon = "edit",
		OnClick = function()
			if self.activeProjectId and self.activeFileId then
				self.modals.renameNode(self.activeProjectId, self.activeFileId)
			end
		end,
	})

	makePillButton(toolActions, {
		Name = "DeleteBtn",
		Order = 6,
		Width = 28,
		Icon = "trash",
		TextColor = C.red,
		OnClick = function()
			if self.activeProjectId and self.activeFileId then
				self.modals.deleteNode(self.activeProjectId, self.activeFileId)
			end
		end,
	})

	-- Code Surface Container
	local surface = create("Frame", {
		Name = "CodeSurface",
		Position = UDim2.fromOffset(12, 86),
		Size = UDim2.new(1, -24, 1, -124),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, panel)
	corner(surface, 12)
	stroke(surface, C.borderSubtle, 1, 0)
	self.Surface = surface

	local scroller = create("ScrollingFrame", {
		Name = "CodeScroller",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	}, surface)
	padding(scroller, 12, 12, 24, 0)
	self.CodeScroller = scroller

	local gutter = create("TextLabel", {
		Name = "LineNumbers",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 44, 1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = F.Code,
		TextSize = 13,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "1",
		ZIndex = 2,
	}, scroller)
	padding(gutter, 0, 10, 0, 4)
	self.Gutter = gutter

	local gutterLine = create("Frame", {
		Name = "GutterDivider",
		Position = UDim2.fromOffset(45, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, scroller)
	self.GutterLine = gutterLine

	local codeWrap = create("Frame", {
		Name = "CodeWrap",
		Position = UDim2.fromOffset(56, 0),
		Size = UDim2.new(1, -64, 0, 560),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, scroller)
	self.CodeWrap = codeWrap

	local highlightLabel = create("TextLabel", {
		Name = "HighlightLayer",
		Size = UDim2.new(1, 0, 0, 560),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = F.Code,
		TextSize = 13,
		RichText = true,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Text = "",
		ZIndex = 2,
	}, codeWrap)
	self.HighlightLabel = highlightLabel

	local codeBox = create("TextBox", {
		Name = "CodeInput",
		Size = UDim2.new(1, 0, 0, 560),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		MultiLine = true,
		Font = F.Code,
		TextSize = 13,
		TextColor3 = C.text,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Text = "",
		PlaceholderText = "-- Select or create a Luau file to start coding...",
		PlaceholderColor3 = C.muted,
		ZIndex = 3,
	}, codeWrap)
	self.CodeBox = codeBox

	-- Empty state overlay
	local empty = create("Frame", {
		Name = "EmptyState",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 8,
	}, surface)
	Icons.create(empty, "code", 34, C.muted, UDim2.new(0.5, 0, 0.5, -24), 9)
	label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 10),
		Size = UDim2.fromOffset(260, 22),
		Text = "No file open in editor",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 9,
	}, empty)
	label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 30),
		Size = UDim2.fromOffset(300, 18),
		Text = "Pick a script from the explorer or create a new file.",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 9,
	}, empty)
	self.EmptyState = empty

	-- Bottom status bar
	local statusBar = create("Frame", {
		Name = "StatusBar",
		Position = UDim2.new(0, 0, 1, -30),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
	}, panel)
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, statusBar)
	padding(statusBar, 0, 14, 0, 14)

	self.StatusDot = create("Frame", {
		Name = "SyntaxDot",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
	}, statusBar)
	corner(self.StatusDot, 999)

	self.SyntaxLabel = label({
		Position = UDim2.fromOffset(13, 0),
		Size = UDim2.new(0.55, -13, 1, 0),
		Text = "Valid Luau syntax",
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, statusBar)

	self.MetaLabel = label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0.45, 0, 1, 0),
		Text = "Luau • 0 lines • 0 B",
		TextSize = 10,
		Font = F.Code,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, statusBar)

	codeBox:GetPropertyChangedSignal("Text"):Connect(function()
		if self._syncingText then
			return
		end
		if not self.activeProjectId or not self.activeFileId then
			return
		end
		local content = codeBox.Text
		self.store:UpdateFileContent(self.activeProjectId, self.activeFileId, content)
		self:_renderHighlight(content)
		self:_updateStatusBar(content)
		self:RefreshTabs()
	end)

	self.maid:Give(self.store.FileUpdated:Connect(function(projectId, fileId, saved)
		if projectId == self.activeProjectId and fileId == self.activeFileId and saved then
			local file = self.store:GetNode(projectId, fileId)
			if file then
				self:_updateStatusBar(file.Content or "")
				self:RefreshTabs()
				self:RefreshTree()
			end
		end
	end))

	-- Open initial active file if available
	local openTabs = self.store:GetOpenTabs()
	if self.store.data.ActiveFileId then
		local activeProj = self.store:GetActiveProject()
		if activeProj and self.store:GetNode(activeProj.Id, self.store.data.ActiveFileId) then
			self.activeProjectId = activeProj.Id
			self.activeFileId = self.store.data.ActiveFileId
		end
	end
	if not self.activeFileId and openTabs[1] then
		self.activeProjectId = openTabs[1].ProjectId
		self.activeFileId = openTabs[1].FileId
	end

	self:Refresh()
	return self
end

function Editor:_rebuildProjectMenu()
	Util.clearChildren(self.ProjMenu, true)
	local activeProj = self.store:GetActiveProject()
	for idx, proj in self.store:GetProjects() do
		local isActive = activeProj and proj.Id == activeProj.Id
		local item = create("TextButton", {
			Name = proj.Id,
			LayoutOrder = idx,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = isActive and C.selected or C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 26,
		}, self.ProjMenu)
		corner(item, 8)
		label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Text = proj.Name,
			TextSize = 11,
			Font = isActive and F.Medium or F.Regular,
			TextColor3 = isActive and C.text or C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 27,
		}, item)
		item.MouseEnter:Connect(function()
			item.BackgroundColor3 = C.cardHover
		end)
		item.MouseLeave:Connect(function()
			item.BackgroundColor3 = isActive and C.selected or C.cardSecondary
		end)
		item.MouseButton1Click:Connect(function()
			self._projectMenuOpen = false
			self.ProjMenu.Visible = false
			self.store:SetActiveProject(proj.Id)
			self:Refresh()
		end)
	end
end

function Editor:_applySettings()
	local s = self.store:GetSettings()
	local fontSize = math.clamp(tonumber(s.FontSize) or 13, 10, 20)
	local showLines = s.LineNumbers ~= false
	local doHighlight = s.SyntaxHighlight ~= false

	self.Gutter.Visible = showLines
	self.GutterLine.Visible = showLines
	self.Gutter.TextSize = fontSize
	self.HighlightLabel.TextSize = fontSize
	self.CodeBox.TextSize = fontSize
	self.HighlightLabel.Visible = doHighlight
	self.CodeBox.TextTransparency = doHighlight and 1 or 0
	self.CodeWrap.Position = UDim2.fromOffset(showLines and 56 or 14, 0)
	self.CodeWrap.Size = UDim2.new(1, showLines and -64 or -24, 0, 560)
end

function Editor:_renderHighlight(source)
	local s = self.store:GetSettings()
	local lines = Util.countLines(source)
	local nums = {}
	for i = 1, lines do
		nums[i] = tostring(i)
	end
	self.Gutter.Text = table.concat(nums, "\n")

	local minHeight = math.max(520, lines * ((s.FontSize or 13) + 5) + 40)
	self.CodeWrap.Size = UDim2.new(1, (s.LineNumbers ~= false) and -64 or -24, 0, minHeight)
	self.HighlightLabel.Size = UDim2.new(1, 0, 0, minHeight)
	self.CodeBox.Size = UDim2.new(1, 0, 0, minHeight)

	if s.SyntaxHighlight ~= false then
		self.HighlightLabel.Text = Highlighter.Format(source, true)
	else
		self.HighlightLabel.Text = ""
	end
end

function Editor:_updateStatusBar(source)
	local file = self.activeProjectId and self.activeFileId and self.store:GetNode(self.activeProjectId, self.activeFileId)
	local proj = self.activeProjectId and self.store:GetProject(self.activeProjectId)
	local s = self.store:GetSettings()

	if not file or not proj then
		self.PathLabel.Text = "No file selected"
		self.SyntaxLabel.Text = "Ready"
		self.StatusDot.BackgroundColor3 = C.muted
		self.MetaLabel.Text = "Luau"
		return
	end

	local kindName = Util.fileKind(file.Name)
	local pathStr = self.store:GetNodePath(proj.Id, file.Id)
	self.PathLabel.Text = proj.Name .. "  /  " .. pathStr

	local lines = Util.countLines(source)
	local bytes = #source
	local saveTag = file.Modified and "Unsaved" or ("Saved " .. Util.formatClock(file.SavedAt or file.UpdatedAt))
	self.MetaLabel.Text = string.format("%s  •  %d lines  •  %s  •  %s", kindName, lines, Util.formatBytes(bytes), saveTag)

	if file.Modified then
		self.SaveBtn.Button.BackgroundColor3 = C.blue
		self.SaveBtn.Stroke.Color = C.blue
		self.SaveBtn.Label.TextColor3 = C.pureWhite
	else
		self.SaveBtn.Button.BackgroundColor3 = C.cardSecondary
		self.SaveBtn.Stroke.Color = C.border
		self.SaveBtn.Label.TextColor3 = C.secondary
	end

	local valid, msg = Highlighter.Validate(source, "@" .. file.Name)
	local autoTag = s.AutoSave and string.format(" • Auto-save %ds", s.AutoSaveInterval or 2) or " • Auto-save off"
	if valid then
		self.StatusDot.BackgroundColor3 = file.Modified and C.yellow or C.green
		self.SyntaxLabel.Text = (file.Modified and "Modified — " or "") .. msg .. autoTag
		self.SyntaxLabel.TextColor3 = C.secondary
	else
		self.StatusDot.BackgroundColor3 = C.red
		self.SyntaxLabel.Text = msg
		self.SyntaxLabel.TextColor3 = C.red
	end
end

function Editor:OpenFile(projectId, fileId)
	local file = self.store:GetNode(projectId, fileId)
	if not file or file.Type ~= "file" then
		return false
	end
	self.store:OpenTab(projectId, fileId)
	self.activeProjectId = projectId
	self.activeFileId = fileId

	-- Expand parent folders so active file is visible in tree
	local parentId = file.ParentId
	local guard = 0
	while parentId and guard < 16 do
		guard = guard + 1
		self.expanded[parentId] = true
		local pNode = self.store:GetNode(projectId, parentId)
		parentId = pNode and pNode.ParentId or nil
	end

	self:Refresh()
	return true
end

function Editor:SaveActive()
	if not self.activeProjectId or not self.activeFileId then
		return false
	end
	local file = self.store:GetNode(self.activeProjectId, self.activeFileId)
	if not file then
		return false
	end
	self.store:SaveFile(self.activeProjectId, self.activeFileId, false)
	if self.notify then
		self.notify({ Title = "File Saved", Content = file.Name .. " saved to " .. self.store:GetBackendName() .. ".", Type = "success", Duration = 2 })
	end
	return true
end

function Editor:ValidateActive(showToast)
	if not self.activeProjectId or not self.activeFileId then
		return false, "No file open"
	end
	local file = self.store:GetNode(self.activeProjectId, self.activeFileId)
	if not file then
		return false, "File not found"
	end
	local ok, msg = Highlighter.Validate(file.Content or "", "@" .. file.Name)
	self:_updateStatusBar(file.Content or "")
	if showToast and self.notify then
		self.notify({
			Title = ok and "Syntax OK" or "Syntax Issue",
			Content = file.Name .. ": " .. msg,
			Type = ok and "success" or "error",
			Duration = 3,
		})
	end
	return ok, msg
end

function Editor:RefreshTabs()
	Util.clearChildren(self.TabBar, true)
	local tabs = self.store:GetOpenTabs()

	for idx, entry in tabs do
		local file = self.store:GetNode(entry.ProjectId, entry.FileId)
		if file then
			local isActive = entry.ProjectId == self.activeProjectId and entry.FileId == self.activeFileId
			local _, _, accentColor = Util.fileKind(file.Name)

			local chip = create("TextButton", {
				Name = "Tab_" .. file.Id,
				LayoutOrder = idx,
				Size = UDim2.fromOffset(math.clamp(#file.Name * 7 + 58, 108, 196), 28),
				BackgroundColor3 = isActive and C.cardSecondary or C.sidebar,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, self.TabBar)
			corner(chip, 9)
			stroke(chip, isActive and C.borderFocus or C.borderSubtle, 1, isActive and 0 or 0.5)

			local dot = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = file.Modified and C.yellow or accentColor,
				BorderSizePixel = 0,
			}, chip)
			corner(dot, 999)

			label({
				Position = UDim2.fromOffset(22, 0),
				Size = UDim2.new(1, -46, 1, 0),
				Text = file.Name,
				TextSize = 11,
				Font = isActive and F.Medium or F.Regular,
				TextColor3 = isActive and C.text or C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, chip)

			local closeBtn = create("TextButton", {
				Name = "Close",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -5, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = C.selected,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 4,
			}, chip)
			corner(closeBtn, 999)
			Icons.create(closeBtn, "close", 8, C.muted, UDim2.fromScale(0.5, 0.5), 5)

			closeBtn.MouseEnter:Connect(function()
				closeBtn.BackgroundTransparency = 0
			end)
			closeBtn.MouseLeave:Connect(function()
				closeBtn.BackgroundTransparency = 1
			end)
			closeBtn.MouseButton1Click:Connect(function()
				self.store:CloseTab(entry.ProjectId, entry.FileId)
				if isActive then
					local remaining = self.store:GetOpenTabs()
					if remaining[1] then
						self.activeProjectId = remaining[1].ProjectId
						self.activeFileId = remaining[1].FileId
					else
						self.activeProjectId = nil
						self.activeFileId = nil
					end
				end
				self:Refresh()
			end)

			chip.MouseButton1Click:Connect(function()
				self:OpenFile(entry.ProjectId, entry.FileId)
			end)
		end
	end
end

function Editor:RefreshTree()
	Util.clearChildren(self.Tree, true)
	local proj = self.store:GetActiveProject()
	if not proj then
		self.ProjLabel.Text = "No Project"
		self.ExplorerStats.Text = "0 files • 0 folders"
		return
	end

	self.ProjLabel.Text = proj.Name
	local pStats = self.store:GetProjectStats(proj.Id)
	self.ExplorerStats.Text = string.format("%d files  •  %d folders  •  %d lines", pStats.files, pStats.folders, pStats.lines)

	local order = 0
	local query = Util.trim(self.searchQuery)

	local function renderNode(node, depth)
		order = order + 1
		local isFolder = node.Type == "folder"
		local isActive = not isFolder and self.activeProjectId == proj.Id and self.activeFileId == node.Id
		local indent = 8 + depth * 14

		local row = create("Frame", {
			Name = "Node_" .. node.Id,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundColor3 = isActive and C.cardSecondary or C.card,
			BackgroundTransparency = isActive and 0 or 1,
			BorderSizePixel = 0,
		}, self.Tree)
		corner(row, 8)
		if isActive then
			stroke(row, C.border, 1, 0)
			local bar = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.fromOffset(2, 16),
				BackgroundColor3 = C.blue,
				BorderSizePixel = 0,
			}, row)
			corner(bar, 2)
		end

		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 2,
		}, row)

		if isFolder then
			local open = self.expanded[node.Id] == true
			Icons.create(row, open and "chevdown" or "chevright", 9, C.muted, UDim2.new(0, indent + 4, 0.5, 0), 3)
			Icons.create(row, "folder", 13, C.secondary, UDim2.new(0, indent + 20, 0.5, 0), 3)
		else
			local _, _, col = Util.fileKind(node.Name)
			Icons.create(row, "file", 13, col, UDim2.new(0, indent + 12, 0.5, 0), 3)
		end

		label({
			Position = UDim2.fromOffset(isFolder and (indent + 32) or (indent + 24), 0),
			Size = UDim2.new(1, -(isFolder and (indent + 74) or (indent + 66)), 1, 0),
			Text = node.Name,
			TextSize = 11,
			Font = isActive and F.Medium or F.Regular,
			TextColor3 = isActive and C.text or (isFolder and C.textSoft or C.secondary),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, row)

		-- Save status dot for files
		local statusDot
		if not isFolder then
			statusDot = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = node.Modified and C.yellow or C.green,
				BackgroundTransparency = node.Modified and 0 or 0.45,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, row)
			corner(statusDot, 999)
		end

		-- Hover quick actions (rename / delete)
		local actions = create("Frame", {
			Name = "Actions",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -4, 0.5, 0),
			Size = UDim2.fromOffset(40, 22),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 5,
		}, row)
		hlist(actions, 2, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

		local function miniBtn(iconKey, hoverColor, fn)
			local b = create("TextButton", {
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = C.selected,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 6,
			}, actions)
			corner(b, 5)
			local ic = Icons.create(b, iconKey, 10, C.secondary, UDim2.fromScale(0.5, 0.5), 7)
			b.MouseEnter:Connect(function()
				b.BackgroundTransparency = 0
				ic.setColor(hoverColor, T.Fast)
			end)
			b.MouseLeave:Connect(function()
				b.BackgroundTransparency = 1
				ic.setColor(C.secondary, T.Fast)
			end)
			b.MouseButton1Click:Connect(fn)
		end

		miniBtn("edit", C.text, function()
			self.modals.renameNode(proj.Id, node.Id)
		end)
		miniBtn("trash", C.red, function()
			self.modals.deleteNode(proj.Id, node.Id)
		end)

		row.MouseEnter:Connect(function()
			if not isActive then
				row.BackgroundTransparency = 0
				row.BackgroundColor3 = C.hover
			end
			actions.Visible = true
			if statusDot then
				statusDot.Visible = false
			end
		end)
		row.MouseLeave:Connect(function()
			if not isActive then
				row.BackgroundTransparency = 1
			end
			actions.Visible = false
			if statusDot then
				statusDot.Visible = true
			end
		end)

		hit.MouseButton1Click:Connect(function()
			if isFolder then
				self.expanded[node.Id] = not self.expanded[node.Id]
				self.store:SetActiveFolder(node.Id)
				self:RefreshTree()
			else
				self:OpenFile(proj.Id, node.Id)
			end
		end)

		if isFolder and (self.expanded[node.Id] or query ~= "") then
			for _, child in self.store:GetChildren(proj.Id, node.Id) do
				renderNode(child, depth + 1)
			end
		end
	end

	if query ~= "" then
		local matches = self.store:GetChildren(proj.Id, nil, query)
		if #matches == 0 then
			label({
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 40),
				Text = "No matching files",
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, self.Tree)
		else
			for _, node in matches do
				renderNode(node, 0)
			end
		end
	else
		for _, node in self.store:GetChildren(proj.Id, nil) do
			renderNode(node, 0)
		end
	end
end

function Editor:Refresh()
	self:_applySettings()
	self:RefreshTree()
	self:RefreshTabs()

	local file = self.activeProjectId and self.activeFileId and self.store:GetNode(self.activeProjectId, self.activeFileId)
	if not file or file.Type ~= "file" then
		self.EmptyState.Visible = true
		self._syncingText = true
		self.CodeBox.Text = ""
		self.HighlightLabel.Text = ""
		self.Gutter.Text = ""
		self._syncingText = false
		self:_updateStatusBar("")
		return
	end

	self.EmptyState.Visible = false
	local content = file.Content or ""
	self._syncingText = true
	if self.CodeBox.Text ~= content then
		self.CodeBox.Text = content
	end
	self._syncingText = false
	self:_renderHighlight(content)
	self:_updateStatusBar(content)
end

function Editor:Destroy()
	self.maid:Destroy()
	self.Root:Destroy()
end

return Editor
end)

-- ============================================================================
-- [10/11] Module: Library.Dashboard (source: Dashboard.lua)
-- ============================================================================
__register("Library.Dashboard", function(script, require)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)
local Charts = require(script.Parent.Charts)
local Highlighter = require(script.Parent.Highlighter)
local Templates = require(script.Parent.Templates)
local Storage = require(script.Parent.Storage)
local Editor = require(script.Parent.Editor)

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween
local S = Theme.Sizes

local create, corner, stroke, padding, list, hlist, label, tween =
	Util.create, Util.corner, Util.stroke, Util.padding, Util.list, Util.hlist, Util.label, Util.tween

local Dashboard = {}
Dashboard.__index = Dashboard

local STATUS_STYLES = {
	Active = { bg = C.greenTint, fg = C.green },
	Completed = { bg = C.greenTint, fg = C.green },
	["In Progress"] = { bg = C.blueTint, fg = C.blue },
	Draft = { bg = C.yellowTint, fg = C.yellow },
	Archived = { bg = C.redTint, fg = C.red },
}

local AVATAR_STYLES = {
	blue = { bg = C.blueTint, fg = C.blue },
	green = { bg = C.greenTint, fg = C.green },
	yellow = { bg = C.yellowTint, fg = C.yellow },
	red = { bg = C.redTint, fg = C.red },
}

local NAV_PRIMARY = {
	{ Id = "dashboard", Title = "Dashboard", Icon = "grid" },
	{ Id = "library", Title = "Script Library", Icon = "code" },
	{ Id = "projects", Title = "Projects", Icon = "folder" },
	{ Id = "templates", Title = "Templates", Icon = "template" },
	{ Id = "analytics", Title = "Analytics", Icon = "analytics" },
}

local NAV_BOTTOM = {
	{ Id = "settings", Title = "Settings", Icon = "settings" },
	{ Id = "support", Title = "Support", Icon = "headset" },
}

local function makeIconChip(parent, iconKey, size, iconSize, color, pos)
	local chip = create("Frame", {
		Name = "Chip_" .. iconKey,
		Position = pos or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(size or 24, size or 24),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, parent)
	corner(chip, 999)
	stroke(chip, C.border, 1, 0)
	Icons.create(chip, iconKey, iconSize or 12, color or C.textSoft, UDim2.fromScale(0.5, 0.5), 3)
	return chip
end

local function makePill(parent, cfg)
	local btn = create("TextButton", {
		Name = cfg.Name or "Pill",
		LayoutOrder = cfg.Order or 1,
		Position = cfg.Position or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(cfg.Width or 100, cfg.Height or 30),
		BackgroundColor3 = cfg.Bg or C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = cfg.ZIndex or 3,
	}, parent)
	corner(btn, cfg.Radius or 15)
	local bStroke = stroke(btn, cfg.Border or C.border, 1, 0)

	local lbl
	if cfg.Text then
		lbl = label({
			Name = "Text",
			Position = UDim2.fromOffset(cfg.LeftPad or 12, 0),
			Size = UDim2.new(1, -((cfg.LeftPad or 12) + (cfg.RightPad or 12)), 1, 0),
			Text = cfg.Text,
			TextSize = cfg.TextSize or 11,
			Font = cfg.Font or F.Medium,
			TextColor3 = cfg.TextColor or C.text,
			TextXAlignment = cfg.Align or Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = (cfg.ZIndex or 3) + 1,
		}, btn)
	end

	local iconRight
	if cfg.RightIcon then
		iconRight = Icons.create(
			btn,
			cfg.RightIcon,
			cfg.RightIconSize or 11,
			cfg.RightIconColor or C.textSoft,
			UDim2.new(1, -(cfg.RightIconOffset or 14), 0.5, 0),
			(cfg.ZIndex or 3) + 1
		)
	end

	local iconCenter
	if cfg.CenterIcon then
		iconCenter = Icons.create(
			btn,
			cfg.CenterIcon,
			cfg.CenterIconSize or 12,
			cfg.CenterIconColor or C.secondary,
			UDim2.fromScale(0.5, 0.5),
			(cfg.ZIndex or 3) + 1
		)
	end

	btn.MouseEnter:Connect(function()
		tween(btn, T.Fast, { BackgroundColor3 = cfg.HoverBg or C.cardHover })
		if cfg.HoverBorder then
			tween(bStroke, T.Fast, { Color = cfg.HoverBorder })
		end
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, T.Fast, { BackgroundColor3 = cfg.Bg or C.cardSecondary })
		if cfg.HoverBorder then
			tween(bStroke, T.Fast, { Color = cfg.Border or C.border })
		end
	end)
	if cfg.OnClick then
		btn.MouseButton1Click:Connect(cfg.OnClick)
	end

	return { Button = btn, Label = lbl, Stroke = bStroke, RightIcon = iconRight, CenterIcon = iconCenter }
end

local function makeFileBadge(parent, isFolder, filename, pos)
	local holder = create("Frame", {
		Name = "FileBadge",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = pos or UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(30, 36),
		BackgroundColor3 = isFolder and Color3.fromHex("#232323") or Color3.fromHex("#EDEDED"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, parent)
	corner(holder, 6)

	if isFolder then
		stroke(holder, C.borderFocus, 1, 0)
		local tab = create("Frame", {
			Position = UDim2.fromOffset(3, -3),
			Size = UDim2.fromOffset(12, 5),
			BackgroundColor3 = C.secondary,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, holder)
		corner(tab, 2)
		Icons.create(holder, "folder", 15, C.yellow, UDim2.fromScale(0.5, 0.54), 4)
	else
		local _, _, accentColor = Util.fileKind(filename)
		local cap = create("Frame", {
			Name = "Cap",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 8),
			BackgroundColor3 = accentColor,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, holder)
		corner(cap, 4)
		create("Frame", {
			Position = UDim2.fromOffset(0, 5),
			Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = accentColor,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, holder)
		local strip = create("Frame", {
			Position = UDim2.fromOffset(4, 13),
			Size = UDim2.new(1, -8, 0, 17),
			BackgroundColor3 = Color3.fromHex("#1A1A1A"),
			BorderSizePixel = 0,
			ZIndex = 4,
		}, holder)
		corner(strip, 3)
		create("Frame", {
			Position = UDim2.fromOffset(3, 4),
			Size = UDim2.new(0.7, 0, 0, 2),
			BackgroundColor3 = accentColor,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, strip)
		create("Frame", {
			Position = UDim2.fromOffset(3, 8),
			Size = UDim2.new(0.55, 0, 0, 2),
			BackgroundColor3 = C.textSoft,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, strip)
		create("Frame", {
			Position = UDim2.fromOffset(3, 12),
			Size = UDim2.new(0.62, 0, 0, 2),
			BackgroundColor3 = C.secondary,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, strip)
	end

	return holder
end

function Dashboard.new(config)
	config = config or {}
	local self = setmetatable({}, Dashboard)
	self.Title = config.Title or "Lunor Hub"
	self.Greeting = config.Greeting or "Welcome Back, Developer"
	self.Size = config.Size or Vector2.new(S.WindowWidth, S.WindowHeight)
	self.maid = Util.Maid.new()
	self.Store = Storage.new({
		Storage = config.Storage,
		Plugin = config.Plugin,
	})
	self.maid:Give(self.Store)

	self.NavChanged = Util.Signal.new()
	self.maid:Give(self.NavChanged)

	self.activePage = "dashboard"
	self.pages = {}
	self.navButtons = {}
	self.notifications = {}
	self.unreadCount = 0
	self.notifyCounter = 0
	self.workspaceFilter = ""
	self.templateCategory = "All"
	self.selectedTemplateId = Templates.List[1] and Templates.List[1].Id or nil
	self._openPopover = nil
	self._toggleKey = config.ToggleKey or Enum.KeyCode[self.Store:GetSettings().ToggleKey] or Enum.KeyCode.RightShift

	local parent = config.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local guiName = config.Name or "LunorHub"
	local old = parent:FindFirstChild(guiName)
	if old then
		old:Destroy()
	end

	self.Gui = create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 20,
	}, parent)

	-- Outer rounded window frame (#0B0B0B matching reference)
	local container = create("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		BackgroundColor3 = C.window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	corner(container, Theme.Radius.Window)
	stroke(container, C.border, 1, 0)
	create("UIAspectRatioConstraint", {
		AspectRatio = self.Size.X / self.Size.Y,
		AspectType = Enum.AspectType.FitWithinMaxSize,
		DominantAxis = Enum.DominantAxis.Width,
	}, container)
	self.Container = container

	-- Responsive viewport scaling
	local uiScale = create("UIScale", { Scale = 1 }, container)
	local function updateScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local scale = math.min((vp.X - 24) / self.Size.X, (vp.Y - 24) / self.Size.Y, 1.3)
		uiScale.Scale = math.max(scale, 0.3)
	end
	updateScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end
	self.UIScale = uiScale

	-- Toast notification stack
	self.NotifyHolder = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 18),
		Size = UDim2.new(0, 290, 1, -36),
		BackgroundTransparency = 1,
		ZIndex = 90,
	}, self.Gui)
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, self.NotifyHolder)

	-- Build UI layers
	self:_buildSidebar()
	self:_buildHeader(config.Draggable ~= false)
	self:_buildModalLayer()
	self:_buildPopovers()

	-- Main content viewport (x = 92, y = 78, w = 1054, h = 744)
	self.PageHost = create("Frame", {
		Name = "PageHost",
		Position = UDim2.fromOffset(S.OuterPad + S.Nav + 14, S.OuterPad + S.Topbar + 10),
		Size = UDim2.new(1, -(S.OuterPad * 2 + S.Nav + 14), 1, -(S.OuterPad * 2 + S.Topbar + 10)),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
	}, container)

	self:_buildDashboardPage()
	self:_buildLibraryPage()
	self:_buildProjectsPage()
	self:_buildTemplatesPage()
	self:_buildAnalyticsPage()
	self:_buildSettingsPage()
	self:_buildSupportPage()

	-- Global toggle key
	self.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if self._toggleKey and input.KeyCode == self._toggleKey then
			self:Toggle()
		end
	end))

	-- Live store updates
	self.maid:Give(self.Store.Changed:Connect(function()
		self:Refresh()
	end))
	self.maid:Give(self.Store.FileUpdated:Connect(function()
		self:_refreshDashboardStats()
		self:_refreshWorkspaceCards()
	end))

	self:Navigate("dashboard")
	self:Refresh()

	return self
end

-- ============================================================================
-- LEFT FLOATING VERTICAL NAVIGATION RAIL (Exact reference pill sidebar)
-- ============================================================================
function Dashboard:_buildSidebar()
	local rail = create("Frame", {
		Name = "SidebarRail",
		Position = UDim2.fromOffset(S.OuterPad, S.OuterPad),
		Size = UDim2.new(0, S.Nav, 1, -S.OuterPad * 2),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, self.Container)
	corner(rail, Theme.Radius.Sidebar)
	stroke(rail, C.borderSubtle, 1, 0)
	self.Sidebar = rail

	-- Tooltip pill rendered outside rail clip
	local tooltip = create("Frame", {
		Name = "NavTooltip",
		Size = UDim2.fromOffset(110, 28),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 60,
	}, self.Container)
	corner(tooltip, 8)
	stroke(tooltip, C.borderFocus, 1, 0)
	local tipLabel = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 61,
	}, tooltip)

	-- Circular blue Lunor Hub logo at top
	local logoBtn = create("TextButton", {
		Name = "LunorLogo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = C.blue,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 12,
	}, rail)
	corner(logoBtn, 999)
	Icons.create(logoBtn, "lunor", 26, C.pureWhite, UDim2.fromScale(0.5, 0.5), 13)
	logoBtn.MouseButton1Click:Connect(function()
		self:Navigate("dashboard")
	end)
	logoBtn.MouseEnter:Connect(function()
		tipLabel.Text = self.Title
		tooltip.Size = UDim2.fromOffset(math.max(82, #self.Title * 7 + 22), 28)
		tooltip.Position = UDim2.fromOffset(S.OuterPad + S.Nav + 10, S.OuterPad + 18)
		tooltip.Visible = true
	end)
	logoBtn.MouseLeave:Connect(function()
		tooltip.Visible = false
	end)

	local function createNavCircle(parentFrame, item, order, baseYOffset)
		local btn = create("TextButton", {
			Name = "Nav_" .. item.Id,
			LayoutOrder = order,
			Size = UDim2.fromOffset(42, 42),
			BackgroundColor3 = C.navInactive,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 12,
		}, parentFrame)
		corner(btn, 999)
		local bStroke = stroke(btn, C.borderSubtle, 1, 0.35)
		local icon = Icons.create(btn, item.Icon, 17, C.secondary, UDim2.fromScale(0.5, 0.5), 13)
		local press = create("UIScale", { Scale = 1 }, btn)

		local entry = {
			Id = item.Id,
			Title = item.Title,
			Button = btn,
			Stroke = bStroke,
			Icon = icon,
			Hovered = false,
		}
		self.navButtons[item.Id] = entry

		btn.MouseEnter:Connect(function()
			entry.Hovered = true
			self:_styleNavButton(entry)
			tipLabel.Text = item.Title
			tooltip.Size = UDim2.fromOffset(math.max(86, #item.Title * 7 + 24), 28)
			tooltip.Position = UDim2.fromOffset(S.OuterPad + S.Nav + 10, baseYOffset + (order - 1) * 53 + 7)
			tooltip.Visible = true
		end)
		btn.MouseLeave:Connect(function()
			entry.Hovered = false
			self:_styleNavButton(entry)
			tween(press, T.Fast, { Scale = 1 })
			tooltip.Visible = false
		end)
		btn.MouseButton1Down:Connect(function()
			tween(press, T.Press, { Scale = 0.91 })
		end)
		btn.MouseButton1Up:Connect(function()
			tween(press, T.Fast, { Scale = 1 })
		end)
		btn.MouseButton1Click:Connect(function()
			self:Navigate(item.Id)
		end)
	end

	-- 5 Primary Nav Icons positioned vertically aligning with Row 2 (exact reference layout)
	local primaryY = 248
	local primaryStack = create("Frame", {
		Name = "PrimaryNav",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, primaryY),
		Size = UDim2.fromOffset(44, 260),
		BackgroundTransparency = 1,
		ZIndex = 11,
	}, rail)
	local pLayout = list(primaryStack, 11)
	pLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	for i, item in NAV_PRIMARY do
		createNavCircle(primaryStack, item, i, S.OuterPad + primaryY)
	end

	-- 2 Bottom Utility Nav Icons (Settings & Support)
	local bottomStack = create("Frame", {
		Name = "BottomNav",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(44, 96),
		BackgroundTransparency = 1,
		ZIndex = 11,
	}, rail)
	local bLayout = list(bottomStack, 11)
	bLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local bottomBaseY = self.Size.Y - S.OuterPad - 12 - 96
	for i, item in NAV_BOTTOM do
		createNavCircle(bottomStack, item, i, bottomBaseY)
	end
end

function Dashboard:_styleNavButton(entry, instant)
	local info = instant and nil or T.Fast
	local active = self.activePage == entry.Id
	if active then
		tween(entry.Button, info, { BackgroundColor3 = C.navActive })
		tween(entry.Stroke, info, { Color = C.navActiveBorder, Transparency = 0.15 })
		entry.Icon.setColor(C.pureWhite, info)
	elseif entry.Hovered then
		tween(entry.Button, info, { BackgroundColor3 = C.cardHover })
		tween(entry.Stroke, info, { Color = C.borderFocus, Transparency = 0 })
		entry.Icon.setColor(C.text, info)
	else
		tween(entry.Button, info, { BackgroundColor3 = C.navInactive })
		tween(entry.Stroke, info, { Color = C.borderSubtle, Transparency = 0.45 })
		entry.Icon.setColor(C.secondary, info)
	end
end

-- ============================================================================
-- TOP HEADER BAR (Greeting + Pill Search + Bell + User Avatar)
-- ============================================================================
function Dashboard:_buildHeader(draggable)
	local headerX = S.OuterPad + S.Nav + 14
	local header = create("Frame", {
		Name = "TopHeader",
		Position = UDim2.fromOffset(headerX, S.OuterPad),
		Size = UDim2.new(1, -(headerX + S.OuterPad), 0, S.Topbar),
		BackgroundTransparency = 1,
		ZIndex = 15,
	}, self.Container)
	self.Header = header

	if draggable then
		local drag = create("TextButton", {
			Name = "DragBar",
			Size = UDim2.new(1, -340, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 1,
		}, header)
		local dragging = false
		local startPt = Vector2.zero
		local startPos = self.Container.Position

		drag.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = true
				startPt = Vector2.new(input.Position.X, input.Position.Y)
				startPos = self.Container.Position
			end
		end)
		self.maid:Give(UserInputService.InputChanged:Connect(function(input)
			if
				dragging
				and (
					input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch
				)
			then
				local delta = (Vector2.new(input.Position.X, input.Position.Y) - startPt) / self.UIScale.Scale
				self.Container.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end))
		self.maid:Give(UserInputService.InputEnded:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = false
			end
		end))
	end

	self.HeaderTitle = label({
		Name = "Greeting",
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -356, 1, 0),
		Text = self.Greeting,
		TextSize = 18,
		Font = F.Medium,
		RichText = true,
		TextColor3 = C.text,
		ZIndex = 2,
	}, header)

	-- Right controls cluster
	local right = create("Frame", {
		Name = "HeaderControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(328, 40),
		BackgroundTransparency = 1,
		ZIndex = 16,
	}, header)
	hlist(right, 10, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	-- Pill Search bar
	local searchFrame = create("Frame", {
		Name = "SearchBar",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(228, 40),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		ZIndex = 17,
	}, right)
	corner(searchFrame, 20)
	local searchStroke = stroke(searchFrame, C.border, 1, 0)
	Icons.create(searchFrame, "search", 14, C.muted, UDim2.new(0, 18, 0.5, 0), 18)

	local searchBox = create("TextBox", {
		Name = "GlobalSearch",
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -48, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = F.Regular,
		TextSize = 12,
		TextColor3 = C.text,
		PlaceholderText = "Search",
		PlaceholderColor3 = C.muted,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 18,
	}, searchFrame)
	self.GlobalSearch = searchBox

	searchBox.Focused:Connect(function()
		tween(searchStroke, T.Fast, { Color = C.borderFocus })
		if Util.trim(searchBox.Text) ~= "" then
			self:_showSearchResults(searchBox.Text)
		end
	end)
	searchBox.FocusLost:Connect(function()
		tween(searchStroke, T.Fast, { Color = C.border })
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self:_showSearchResults(searchBox.Text)
	end)

	-- Circular Notification Bell button
	local bellBtn = create("TextButton", {
		Name = "NotifyBell",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 17,
	}, right)
	corner(bellBtn, 999)
	stroke(bellBtn, C.border, 1, 0)
	Icons.create(bellBtn, "bell", 16, C.textSoft, UDim2.fromScale(0.5, 0.5), 18)

	self.UnreadDot = create("Frame", {
		Name = "UnreadDot",
		Position = UDim2.fromOffset(26, 9),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 19,
	}, bellBtn)
	corner(self.UnreadDot, 999)

	bellBtn.MouseEnter:Connect(function()
		tween(bellBtn, T.Fast, { BackgroundColor3 = C.cardHover })
	end)
	bellBtn.MouseLeave:Connect(function()
		tween(bellBtn, T.Fast, { BackgroundColor3 = C.cardSecondary })
	end)
	bellBtn.MouseButton1Click:Connect(function()
		self:_togglePopover("notifications")
	end)

	-- Circular User Profile Avatar button
	local avatarBtn = create("TextButton", {
		Name = "UserAvatar",
		LayoutOrder = 3,
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = C.blueTint,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 17,
	}, right)
	corner(avatarBtn, 999)
	stroke(avatarBtn, Color3.fromHex("#D8D8D8"), 1.5, 0.15)

	local lp = Players.LocalPlayer
	local displayChar = lp and lp.Name and string.upper(string.sub(lp.Name, 1, 1)) or "D"
	local avatarLetter = label({
		Size = UDim2.fromScale(1, 1),
		Text = displayChar,
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 18,
	}, avatarBtn)

	if lp and type(Players.GetUserThumbnailAsync) == "function" and type(lp.UserId) == "number" and lp.UserId > 0 then
		task.spawn(function()
			local ok, thumbUrl, ready = pcall(
				Players.GetUserThumbnailAsync,
				Players,
				lp.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
			if ok and ready and type(thumbUrl) == "string" and thumbUrl ~= "" and avatarBtn.Parent then
				local img = create("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Image = thumbUrl,
					ScaleType = Enum.ScaleType.Crop,
					ZIndex = 19,
				}, avatarBtn)
				corner(img, 999)
				avatarLetter.Visible = false
			end
		end)
	end

	avatarBtn.MouseButton1Click:Connect(function()
		self:_togglePopover("profile")
	end)
end

-- ============================================================================
-- POPOVERS (Global Search, Notification Center, Profile Menu, Inline Dropdowns)
-- ============================================================================
function Dashboard:_buildPopovers()
	self.Popovers = {}

	-- Search results popover
	local searchPop = Util.card(self.Container, {
		Name = "SearchPopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -114, 0, S.OuterPad + S.Topbar + 4),
		Size = UDim2.fromOffset(310, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 55,
	}, 14, C.borderFocus)
	padding(searchPop, 8, 8, 8, 8)
	list(searchPop, 3)
	self.Popovers.search = searchPop

	-- Notifications popover
	local notifPop = Util.card(self.Container, {
		Name = "NotificationsPopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -64, 0, S.OuterPad + S.Topbar + 4),
		Size = UDim2.fromOffset(296, 250),
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 55,
	}, 14, C.borderFocus)
	padding(notifPop, 12, 12, 12, 12)
	label({
		Size = UDim2.new(1, -60, 0, 20),
		Text = "Notifications",
		TextSize = 12,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 56,
	}, notifPop)
	local clearBtn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(52, 20),
		BackgroundTransparency = 1,
		Text = "Clear",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = C.blue,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 56,
	}, notifPop)
	clearBtn.MouseButton1Click:Connect(function()
		self.notifications = {}
		self.unreadCount = 0
		self.UnreadDot.Visible = false
		self:_rebuildNotifPopover()
	end)
	self.NotifList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 56,
	}, notifPop)
	list(self.NotifList, 6)
	self.Popovers.notifications = notifPop

	-- Profile quick menu popover
	local profPop = Util.card(self.Container, {
		Name = "ProfilePopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, S.OuterPad + S.Topbar + 4),
		Size = UDim2.fromOffset(224, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 55,
	}, 14, C.borderFocus)
	padding(profPop, 12, 12, 12, 12)
	list(profPop, 6)
	local lp = Players.LocalPlayer
	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Text = lp and lp.Name or "Developer",
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 56,
	}, profPop)
	self.ProfileSub = label({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Lunor Hub • Storage: " .. self.Store:GetBackendName(),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		ZIndex = 56,
	}, profPop)
	create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
		ZIndex = 56,
	}, profPop)

	local function profAction(order, text, iconKey, fn)
		local b = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 56,
		}, profPop)
		corner(b, 8)
		Icons.create(b, iconKey, 13, C.secondary, UDim2.new(0, 14, 0.5, 0), 57)
		label({
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.new(1, -34, 1, 0),
			Text = text,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			ZIndex = 57,
		}, b)
		b.MouseEnter:Connect(function()
			b.BackgroundTransparency = 0
		end)
		b.MouseLeave:Connect(function()
			b.BackgroundTransparency = 1
		end)
		b.MouseButton1Click:Connect(function()
			self:_closePopovers()
			fn()
		end)
	end

	profAction(4, "Save All Files", "save", function()
		local count = self.Store:SaveAll()
		self:Notify({ Title = "Workspace Saved", Content = string.format("%d modified file(s) saved.", count), Type = "success", Duration = 2 })
	end)
	profAction(5, "Export Workspace JSON", "download", function()
		self.modals.exportData("Lunor Hub Workspace JSON", self.Store:ExportWorkspace())
	end)
	profAction(6, "Import JSON / Script", "upload", function()
		self.modals.importData()
	end)
	profAction(7, "Open Settings", "settings", function()
		self:Navigate("settings")
	end)
	profAction(8, "Hide Window", "exit", function()
		self:SetVisible(false)
	end)
	self.Popovers.profile = profPop

	-- Generic dropdown popover (used by workspace project/folder selectors)
	local ddPop = Util.card(self.Container, {
		Name = "DropdownPopover",
		Size = UDim2.fromOffset(180, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 58,
	}, 12, C.borderFocus)
	padding(ddPop, 6, 6, 6, 6)
	list(ddPop, 2)
	self.Popovers.dropdown = ddPop
end

function Dashboard:_closePopovers()
	for _, pop in self.Popovers do
		pop.Visible = false
	end
	self._openPopover = nil
end

function Dashboard:_togglePopover(key)
	local wasOpen = self._openPopover == key
	self:_closePopovers()
	if not wasOpen and self.Popovers[key] then
		if key == "notifications" then
			self.unreadCount = 0
			self.UnreadDot.Visible = false
			self:_rebuildNotifPopover()
		end
		self.Popovers[key].Visible = true
		self._openPopover = key
	end
end

function Dashboard:_openDropdownMenu(anchorKey, x, y, width, items)
	if self._openPopover == anchorKey then
		self:_closePopovers()
		return
	end
	self:_closePopovers()
	local pop = self.Popovers.dropdown
	Util.clearChildren(pop, true)
	pop.Size = UDim2.fromOffset(width or 180, 0)
	pop.Position = UDim2.fromOffset(x, y)

	for i, item in items do
		local row = create("TextButton", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = item.Active and C.selected or C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 59,
		}, pop)
		corner(row, 8)
		label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Text = item.Label,
			TextSize = 11,
			Font = item.Active and F.Medium or F.Regular,
			TextColor3 = item.Active and C.text or C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 60,
		}, row)
		row.MouseEnter:Connect(function()
			row.BackgroundColor3 = C.cardHover
		end)
		row.MouseLeave:Connect(function()
			row.BackgroundColor3 = item.Active and C.selected or C.cardSecondary
		end)
		row.MouseButton1Click:Connect(function()
			self:_closePopovers()
			if item.OnSelect then
				item.OnSelect()
			end
		end)
	end

	pop.Visible = true
	self._openPopover = anchorKey
end

function Dashboard:_rebuildNotifPopover()
	Util.clearChildren(self.NotifList, true)
	if #self.notifications == 0 then
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 60),
			Text = "No notifications yet.",
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 57,
		}, self.NotifList)
		return
	end
	for i, n in self.notifications do
		local item = create("Frame", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = C.card,
			BorderSizePixel = 0,
			ZIndex = 57,
		}, self.NotifList)
		corner(item, 9)
		padding(item, 8, 10, 8, 10)
		list(item, 2)
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 15),
			Text = n.Title,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.text,
			ZIndex = 58,
		}, item)
		if n.Content and n.Content ~= "" then
			label({
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = n.Content,
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.secondary,
				TextWrapped = true,
				ZIndex = 58,
			}, item)
		end
	end
end

function Dashboard:_showSearchResults(query)
	local trimmed = Util.trim(query)
	local pop = self.Popovers.search
	if trimmed == "" then
		if self._openPopover == "search" then
			self:_closePopovers()
		end
		return
	end
	self:_closePopovers()
	Util.clearChildren(pop, true)
	local hits = self.Store:Search(trimmed)
	if #hits == 0 then
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 32),
			Text = 'No results for "' .. trimmed .. '"',
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 56,
		}, pop)
	else
		local maxHits = math.min(#hits, 8)
		for i = 1, maxHits do
			local hit = hits[i]
			local iconKey = hit.Kind == "project" and "layers"
				or (hit.Kind == "folder" and "folder" or (hit.Kind == "template" and "template" or "file"))
			local col = hit.Kind == "project" and C.blue
				or (hit.Kind == "folder" and C.yellow or (hit.Kind == "template" and C.green or C.textSoft))
			local row = create("TextButton", {
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = C.card,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 56,
			}, pop)
			corner(row, 8)
			Icons.create(row, iconKey, 13, col, UDim2.new(0, 16, 0.5, 0), 57)
			label({
				Position = UDim2.fromOffset(32, 4),
				Size = UDim2.new(1, -40, 0, 16),
				Text = hit.Title,
				TextSize = 11,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 57,
			}, row)
			label({
				Position = UDim2.fromOffset(32, 20),
				Size = UDim2.new(1, -40, 0, 13),
				Text = hit.Subtitle,
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 57,
			}, row)
			row.MouseEnter:Connect(function()
				row.BackgroundTransparency = 0
			end)
			row.MouseLeave:Connect(function()
				row.BackgroundTransparency = 1
			end)
			row.MouseButton1Click:Connect(function()
				self:_closePopovers()
				self.GlobalSearch.Text = ""
				if hit.Kind == "file" then
					self:OpenFile(hit.ProjectId, hit.NodeId)
				elseif hit.Kind == "folder" then
					self.Store:SetActiveProject(hit.ProjectId)
					self.Store:SetActiveFolder(hit.NodeId)
					self:Navigate("dashboard")
				elseif hit.Kind == "project" then
					self.Store:SetActiveProject(hit.ProjectId)
					self:Navigate("projects")
				elseif hit.Kind == "template" then
					self.selectedTemplateId = hit.TemplateId
					self:Navigate("templates")
					self:_refreshTemplatesPage()
				end
			end)
		end
	end
	pop.Visible = true
	self._openPopover = "search"
end

-- ============================================================================
-- MODAL DIALOG SYSTEM (Create File/Folder/Project, Rename, Delete, Import/Export)
-- ============================================================================
function Dashboard:_buildModalLayer()
	local scrim = create("TextButton", {
		Name = "ModalScrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.black,
		BackgroundTransparency = 0.42,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 70,
	}, self.Container)
	corner(scrim, Theme.Radius.Window)

	local dialog = Util.card(scrim, {
		Name = "ModalDialog",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(420, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card,
		ZIndex = 72,
	}, 18, C.borderFocus)
	padding(dialog, 20, 20, 20, 20)
	list(dialog, 12)

	local function closeModal()
		scrim.Visible = false
		Util.clearChildren(dialog, true)
	end

	scrim.MouseButton1Click:Connect(closeModal)

	local function openModal(titleText, subtitleText, width, buildBody)
		self:_closePopovers()
		Util.clearChildren(dialog, true)
		dialog.Size = UDim2.fromOffset(width or 420, 0)

		-- Stop clicks inside dialog from closing scrim
		local head = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, subtitleText and 36 or 22),
			BackgroundTransparency = 1,
			ZIndex = 73,
		}, dialog)
		label({
			Size = UDim2.new(1, -28, 0, 20),
			Text = titleText,
			TextSize = 15,
			Font = F.Bold,
			TextColor3 = C.text,
			ZIndex = 74,
		}, head)
		if subtitleText then
			label({
				Position = UDim2.fromOffset(0, 21),
				Size = UDim2.new(1, -28, 0, 14),
				Text = subtitleText,
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.secondary,
				ZIndex = 74,
			}, head)
		end
		local xBtn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 74,
		}, head)
		corner(xBtn, 999)
		Icons.create(xBtn, "close", 10, C.secondary, UDim2.fromScale(0.5, 0.5), 75)
		xBtn.MouseButton1Click:Connect(closeModal)

		buildBody(dialog, closeModal)
		scrim.Visible = true
	end

	local function addField(parent, order, caption, placeholder, defaultText, multiHeight)
		local wrap = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, (multiHeight or 34) + 20),
			BackgroundTransparency = 1,
			ZIndex = 73,
		}, parent)
		label({
			Size = UDim2.new(1, 0, 0, 16),
			Text = caption,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.secondary,
			ZIndex = 74,
		}, wrap)
		local box = create("TextBox", {
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, multiHeight or 34),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			MultiLine = multiHeight ~= nil,
			TextWrapped = multiHeight ~= nil,
			Font = multiHeight and F.Code or F.Regular,
			TextSize = multiHeight and 11 or 12,
			TextColor3 = C.text,
			PlaceholderText = placeholder or "",
			PlaceholderColor3 = C.muted,
			Text = defaultText or "",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = multiHeight and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
			ClipsDescendants = true,
			ZIndex = 74,
		}, wrap)
		corner(box, 10)
		stroke(box, C.border, 1, 0)
		padding(box, multiHeight and 8 or 0, 10, multiHeight and 8 or 0, 10)
		return box
	end

	local function addFooter(parent, order, primaryText, primaryColor, onConfirm)
		local foot = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			ZIndex = 73,
		}, parent)
		hlist(foot, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)
		makePill(foot, {
			Order = 1,
			Width = 84,
			Height = 32,
			Text = "Cancel",
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			ZIndex = 74,
			OnClick = closeModal,
		})
		makePill(foot, {
			Order = 2,
			Width = 116,
			Height = 32,
			Text = primaryText,
			Bg = primaryColor or C.blue,
			HoverBg = primaryColor or C.blue,
			Border = primaryColor or C.blue,
			TextColor = C.pureWhite,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			ZIndex = 74,
			OnClick = onConfirm,
		})
	end

	self.modals = {
		close = closeModal,

		createFile = function(projectId, folderId, onCreated)
			local proj = self.Store:GetProject(projectId)
			if not proj then
				return
			end
			local selectedExt = self.Store:GetSettings().DefaultExt or ".lua"
			local pathStr = self.Store:GetNodePath(projectId, folderId)
			openModal("Create New Script", "Location: " .. proj.Name .. " / " .. pathStr, 420, function(dlg, close)
				local nameBox = addField(dlg, 2, "File Name", "e.g. Controller.client.lua", "")

				-- Quick type chips
				local chipsRow = create("Frame", {
					LayoutOrder = 3,
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					ZIndex = 73,
				}, dlg)
				hlist(chipsRow, 6)
				local exts = {
					{ label = "Module (.lua)", ext = ".lua" },
					{ label = "Client (.client.lua)", ext = ".client.lua" },
					{ label = "Server (.server.lua)", ext = ".server.lua" },
				}
				local chipBtns = {}
				local function syncChips()
					for _, cb in chipBtns do
						local on = cb.ext == selectedExt
						cb.pill.Button.BackgroundColor3 = on and C.blueTint or C.cardSecondary
						cb.pill.Stroke.Color = on and C.blue or C.border
						cb.pill.Label.TextColor3 = on and C.text or C.secondary
					end
				end
				for idx, def in exts do
					local pill = makePill(chipsRow, {
						Order = idx,
						Width = idx == 1 and 106 or 128,
						Height = 26,
						Text = def.label,
						TextSize = 10,
						Align = Enum.TextXAlignment.Center,
						LeftPad = 0,
						RightPad = 0,
						ZIndex = 74,
						OnClick = function()
							selectedExt = def.ext
							syncChips()
						end,
					})
					table.insert(chipBtns, { ext = def.ext, pill = pill })
				end
				syncChips()

				addFooter(dlg, 4, "Create File", C.blue, function()
					local raw = Util.trim(nameBox.Text)
					if raw ~= "" and not string.find(raw, ".", 1, true) then
						raw = raw .. selectedExt
					end
					local file, err = self.Store:CreateFile(projectId, folderId, raw)
					if not file then
						self:Notify({ Title = "Cannot Create File", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "File Created", Content = file.Name .. " added.", Type = "success", Duration = 2 })
					if onCreated then
						onCreated(file)
					end
				end)
			end)
		end,

		createFolder = function(projectId, parentFolderId, onCreated)
			local proj = self.Store:GetProject(projectId)
			if not proj then
				return
			end
			local pathStr = self.Store:GetNodePath(projectId, parentFolderId)
			openModal("Create New Folder", "Inside: " .. proj.Name .. " / " .. pathStr, 400, function(dlg, close)
				local nameBox = addField(dlg, 2, "Folder Name", "e.g. controllers", "")
				addFooter(dlg, 3, "Create Folder", C.blue, function()
					local folder, err = self.Store:CreateFolder(projectId, parentFolderId, nameBox.Text)
					if not folder then
						self:Notify({ Title = "Cannot Create Folder", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Folder Created", Content = folder.Name .. "/", Type = "success", Duration = 2 })
					if onCreated then
						onCreated(folder)
					end
				end)
			end)
		end,

		createProject = function(onCreated)
			openModal("Create New Project", "Initialize a new Luau script project.", 420, function(dlg, close)
				local nameBox = addField(dlg, 2, "Project Name", "e.g. InventorySystem", "")
				local descBox = addField(dlg, 3, "Description", "Short project summary", "Modular Roblox Luau project")
				local selectedStatus = "Active"
				local row = create("Frame", {
					LayoutOrder = 4,
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					ZIndex = 73,
				}, dlg)
				hlist(row, 6)
				local statuses = { "Active", "In Progress", "Draft" }
				local pills = {}
				local function sync()
					for _, p in pills do
						local on = p.status == selectedStatus
						p.pill.Button.BackgroundColor3 = on and C.blueTint or C.cardSecondary
						p.pill.Stroke.Color = on and C.blue or C.border
						p.pill.Label.TextColor3 = on and C.text or C.secondary
					end
				end
				for idx, st in statuses do
					local pill = makePill(row, {
						Order = idx,
						Width = 92,
						Height = 26,
						Text = st,
						TextSize = 10,
						Align = Enum.TextXAlignment.Center,
						LeftPad = 0,
						RightPad = 0,
						ZIndex = 74,
						OnClick = function()
							selectedStatus = st
							sync()
						end,
					})
					table.insert(pills, { status = st, pill = pill })
				end
				sync()

				addFooter(dlg, 5, "Create Project", C.blue, function()
					local proj, err = self.Store:CreateProject({
						Name = nameBox.Text,
						Description = descBox.Text,
						Status = selectedStatus,
					})
					if not proj then
						self:Notify({ Title = "Cannot Create Project", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Project Created", Content = proj.Name .. " is now active.", Type = "success", Duration = 2 })
					if onCreated then
						onCreated(proj)
					end
				end)
			end)
		end,

		renameProject = function(projectId)
			local proj = self.Store:GetProject(projectId)
			if not proj then
				return
			end
			openModal("Rename Project", "Update project title.", 390, function(dlg, close)
				local box = addField(dlg, 2, "New Name", "Project name", proj.Name)
				addFooter(dlg, 3, "Rename", C.blue, function()
					local ok, err = self.Store:RenameProject(projectId, box.Text)
					if not ok then
						self:Notify({ Title = "Rename Failed", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Project Renamed", Content = "Renamed to " .. Util.trim(box.Text), Type = "success", Duration = 2 })
				end)
			end)
		end,

		deleteProject = function(projectId)
			local proj = self.Store:GetProject(projectId)
			if not proj then
				return
			end
			openModal("Delete Project", 'Permanently remove "' .. proj.Name .. '" and all its files?', 390, function(dlg, close)
				addFooter(dlg, 2, "Delete", C.red, function()
					local ok, err = self.Store:DeleteProject(projectId)
					if not ok then
						self:Notify({ Title = "Cannot Delete", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Project Deleted", Content = proj.Name .. " removed.", Type = "warning", Duration = 2 })
				end)
			end)
		end,

		renameNode = function(projectId, nodeId)
			local node = self.Store:GetNode(projectId, nodeId)
			if not node then
				return
			end
			openModal("Rename " .. (node.Type == "folder" and "Folder" or "File"), "Current: " .. node.Name, 390, function(dlg, close)
				local box = addField(dlg, 2, "New Name", node.Name, node.Name)
				addFooter(dlg, 3, "Rename", C.blue, function()
					local ok, err = self.Store:RenameNode(projectId, nodeId, box.Text)
					if not ok then
						self:Notify({ Title = "Rename Failed", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Renamed", Content = Util.trim(box.Text), Type = "success", Duration = 2 })
				end)
			end)
		end,

		deleteNode = function(projectId, nodeId)
			local node = self.Store:GetNode(projectId, nodeId)
			if not node then
				return
			end
			local note = node.Type == "folder" and "All nested files and subfolders inside will be deleted."
				or "This script will be permanently deleted from the project."
			openModal("Delete " .. node.Name, note, 390, function(dlg, close)
				addFooter(dlg, 2, "Delete", C.red, function()
					local ok, err = self.Store:DeleteNode(projectId, nodeId)
					if not ok then
						self:Notify({ Title = "Delete Failed", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Deleted", Content = node.Name .. " removed.", Type = "warning", Duration = 2 })
				end)
			end)
		end,

		importData = function()
			openModal("Import Script or JSON", "Paste Luau source (with filename) or an exported Lunor JSON bundle.", 480, function(dlg, close)
				local nameBox = addField(dlg, 2, "File Name (leave blank for JSON workspace/project import)", "Imported.lua", "")
				local bodyBox = addField(dlg, 3, "Source Code or JSON Payload", "-- Paste Luau code or JSON here...", "", 150)
				addFooter(dlg, 4, "Import", C.blue, function()
					local payload = bodyBox.Text
					if Util.trim(payload) == "" then
						self:Notify({ Title = "Empty Input", Content = "Paste code or JSON to import.", Type = "error" })
						return
					end
					local fname = Util.trim(nameBox.Text)
					if fname == "" and string.sub(Util.trim(payload), 1, 1) == "{" then
						local ok, msg = self.Store:ImportJson(payload)
						if not ok then
							self:Notify({ Title = "Import Failed", Content = msg, Type = "error" })
							return
						end
						close()
						self:Notify({ Title = "Import Complete", Content = msg, Type = "success", Duration = 3 })
						return
					end
					local proj = self.Store:GetActiveProject()
					if not proj then
						return
					end
					if fname == "" then
						fname = "Imported_" .. tostring(Util.now() % 10000) .. ".lua"
					end
					local file, err = self.Store:CreateFile(proj.Id, self.Store:GetActiveFolderId(), fname, payload)
					if not file then
						self:Notify({ Title = "Import Failed", Content = err, Type = "error" })
						return
					end
					close()
					self:OpenFile(proj.Id, file.Id)
					self:Notify({ Title = "File Imported", Content = file.Name .. " opened in editor.", Type = "success", Duration = 2 })
				end)
			end)
		end,

		exportData = function(title, content)
			openModal("Export — " .. tostring(title), "Copy the exported content below.", 500, function(dlg, close)
				local box = addField(dlg, 2, string.format("Content (%s)", Util.formatBytes(#tostring(content or ""))), "", tostring(content or ""), 170)
				local foot = create("Frame", {
					LayoutOrder = 3,
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundTransparency = 1,
					ZIndex = 73,
				}, dlg)
				hlist(foot, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)
				if type(setclipboard) == "function" then
					makePill(foot, {
						Order = 1,
						Width = 118,
						Height = 32,
						Text = "Copy Clipboard",
						Bg = C.greenTint,
						HoverBg = C.green,
						Border = C.green,
						TextColor = C.green,
						Align = Enum.TextXAlignment.Center,
						LeftPad = 0,
						RightPad = 0,
						ZIndex = 74,
						OnClick = function()
							local ok = pcall(setclipboard, box.Text)
							self:Notify({
								Title = ok and "Copied" or "Copy Unavailable",
								Content = ok and "Copied to system clipboard." or "Select the text box to copy manually.",
								Type = ok and "success" or "warning",
								Duration = 2,
							})
						end,
					})
				end
				makePill(foot, {
					Order = 2,
					Width = 86,
					Height = 32,
					Text = "Done",
					Bg = C.blue,
					HoverBg = C.blue,
					Border = C.blue,
					TextColor = C.pureWhite,
					Align = Enum.TextXAlignment.Center,
					LeftPad = 0,
					RightPad = 0,
					ZIndex = 74,
					OnClick = close,
				})
			end)
		end,
	}
end

-- ============================================================================
-- PAGE 1: DASHBOARD (STRICT 1:1 VISUAL MATCH TO REFERENCE IMAGE)
-- ============================================================================
function Dashboard:_buildDashboardPage()
	local page = create("Frame", {
		Name = "Page_dashboard",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, self.PageHost)
	self.pages.dashboard = page

	local topH = 192
	local midY = topH + 12 -- 204
	local midH = 270
	local botY = midY + midH + 12 -- 486
	local botH = 258

	-- ------------------------------------------------------------------------
	-- ROW 1: TOP DASHBOARD CARDS (3-compartment unified card + Workspace Status)
	-- ------------------------------------------------------------------------
	local kpiTriple = Util.card(page, {
		Name = "TopTripleCard",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 782, 0, topH),
		BackgroundColor3 = C.card,
		ClipsDescendants = true,
	}, Theme.Radius.Card)

	-- Vertical hairline dividers between the 3 compartments
	create("Frame", {
		Name = "Divider1",
		Position = UDim2.new(1 / 3, 0, 0, 14),
		Size = UDim2.new(0, 1, 1, -28),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, kpiTriple)
	create("Frame", {
		Name = "Divider2",
		Position = UDim2.new(2 / 3, 0, 0, 14),
		Size = UDim2.new(0, 1, 1, -28),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, kpiTriple)

	-- CARD 1 — Script Statistics (matches Health Score)
	local c1 = create("Frame", {
		Name = "Card_ScriptStatistics",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1 / 3, 1),
		BackgroundTransparency = 1,
	}, kpiTriple)
	padding(c1, 18, 20, 18, 20)
	makeIconChip(c1, "books", 24, 12, C.textSoft, UDim2.fromOffset(0, 0))
	label({
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -32, 0, 24),
		Text = "Script Statistics",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, c1)
	self.KpiScriptsValue = label({
		Name = "TotalScripts",
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 34),
		Text = "12",
		TextSize = 27,
		Font = F.Bold,
		RichText = true,
		TextColor3 = C.text,
	}, c1)
	self.KpiScriptsSub = label({
		Position = UDim2.fromOffset(0, 77),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "Saved scripts",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.secondary,
	}, c1)
	self.BlueBar = Charts.BlueBar(c1, UDim2.new(1, 0, 0, 24), UDim2.new(0, 0, 1, -24))

	-- CARD 2 — Project Activity (matches Hydration)
	local c2 = create("Frame", {
		Name = "Card_ProjectActivity",
		Position = UDim2.fromScale(1 / 3, 0),
		Size = UDim2.fromScale(1 / 3, 1),
		BackgroundTransparency = 1,
	}, kpiTriple)
	padding(c2, 18, 20, 18, 20)
	makeIconChip(c2, "pulse", 24, 12, C.textSoft, UDim2.fromOffset(0, 0))
	label({
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -32, 0, 24),
		Text = "Project Activity",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, c2)
	self.KpiActivityCaption = label({
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 15),
		Text = "Active projects",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.secondary,
	}, c2)
	self.KpiActivityValue = label({
		Name = "ActiveProjects",
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 0, 32),
		Text = "3 active",
		TextSize = 24,
		Font = F.Bold,
		RichText = true,
		TextColor3 = C.text,
	}, c2)
	local scaleLabelsRow = create("Frame", {
		Name = "ScaleLabels",
		Position = UDim2.new(0, 0, 1, -46),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
	}, c2)
	self.ActivityTierLabels = {}
	local tiers = { "Idle", "Low", "Active", "Peak" }
	for i, tier in tiers do
		local tl = label({
			Position = UDim2.fromScale((i - 1) / 4, 0),
			Size = UDim2.fromScale(0.25, 1),
			Text = tier,
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = i == 1 and Enum.TextXAlignment.Left
				or (i == 4 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
		}, scaleLabelsRow)
		self.ActivityTierLabels[i] = tl
	end
	self.GreenBar = Charts.GreenProgress(c2, UDim2.new(1, 0, 0, 24), UDim2.new(0, 0, 1, -24))

	-- CARD 3 — Code Quality (matches Blood Pressure)
	local c3 = create("Frame", {
		Name = "Card_CodeQuality",
		Position = UDim2.fromScale(2 / 3, 0),
		Size = UDim2.fromScale(1 / 3, 1),
		BackgroundTransparency = 1,
	}, kpiTriple)
	padding(c3, 18, 20, 18, 20)
	makeIconChip(c3, "shield", 24, 12, C.textSoft, UDim2.fromOffset(0, 0))
	label({
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -32, 0, 24),
		Text = "Code Quality",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, c3)

	local metricsRow = create("Frame", {
		Name = "QualityMetrics",
		Position = UDim2.new(0, 0, 1, -64),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
	}, c3)
	local function makeQualityCol(idx, heading)
		local col = create("Frame", {
			Position = UDim2.fromScale((idx - 1) / 3, 0),
			Size = UDim2.fromScale(1 / 3, 1),
			BackgroundTransparency = 1,
		}, metricsRow)
		label({
			Size = UDim2.new(1, 0, 0, 13),
			Text = heading,
			TextSize = 9,
			Font = F.Medium,
			TextColor3 = C.secondary,
		}, col)
		return label({
			Position = UDim2.fromOffset(0, 14),
			Size = UDim2.new(1, 0, 0, 18),
			Text = "0",
			TextSize = 13,
			Font = F.Bold,
			RichText = true,
			TextColor3 = C.text,
		}, col)
	end
	self.QualityFiles = makeQualityCol(1, "FILES")
	self.QualityModules = makeQualityCol(2, "MODULES")
	self.QualityLines = makeQualityCol(3, "LINES")
	self.QualityBar = Charts.SegmentedBar(c3, UDim2.new(1, 0, 0, 19), UDim2.new(0, 0, 1, -22))

	-- CARD 4 — Workspace Status (separate rounded right card, matches Health Status)
	local c4 = Util.card(page, {
		Name = "Card_WorkspaceStatus",
		Position = UDim2.fromOffset(794, 0),
		Size = UDim2.new(1, -794, 0, topH),
		BackgroundColor3 = C.card,
	}, Theme.Radius.Card)
	padding(c4, 16, 16, 14, 16)
	makeIconChip(c4, "pie", 24, 12, C.textSoft, UDim2.fromOffset(0, 0))
	label({
		Position = UDim2.fromOffset(31, 0),
		Size = UDim2.new(1, -56, 0, 24),
		Text = "Workspace Status",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, c4)
	local c4Dots = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 2),
		Size = UDim2.fromOffset(22, 20),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, c4)
	Icons.create(c4Dots, "dots", 14, C.muted, UDim2.fromScale(0.5, 0.5), 3)
	c4Dots.MouseButton1Click:Connect(function()
		self:Navigate("analytics")
	end)

	self.StatusDonut = Charts.Donut(c4, 82, 11, UDim2.fromOffset(6, 36), C.card)

	local legend = create("Frame", {
		Name = "Legend",
		Position = UDim2.fromOffset(102, 46),
		Size = UDim2.new(1, -102, 0, 62),
		BackgroundTransparency = 1,
	}, c4)
	list(legend, 8)
	local function makeLegendRow(order, dotColor)
		local r = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
		}, legend)
		local d = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = dotColor,
			BorderSizePixel = 0,
		}, r)
		corner(d, 999)
		return label({
			Position = UDim2.fromOffset(11, 0),
			Size = UDim2.new(1, -11, 1, 0),
			Text = "",
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, r)
	end
	self.LegendScripts = makeLegendRow(1, C.green)
	self.LegendModules = makeLegendRow(2, C.blue)
	self.LegendConfig = makeLegendRow(3, C.yellow)

	local banner = create("Frame", {
		Name = "StatusBanner",
		Position = UDim2.new(0, 0, 1, -34),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, c4)
	corner(banner, 10)
	stroke(banner, C.borderSubtle, 1, 0)
	local badgeCircle = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.greenTint,
		BorderSizePixel = 0,
	}, banner)
	corner(badgeCircle, 999)
	Icons.create(badgeCircle, "check", 10, C.green, UDim2.fromScale(0.5, 0.5), 3)
	self.BannerTitle = label({
		Position = UDim2.fromOffset(34, 4),
		Size = UDim2.new(1, -40, 0, 13),
		Text = "Workspace looks good",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, banner)
	self.BannerSub = label({
		Position = UDim2.fromOffset(34, 17),
		Size = UDim2.new(1, -40, 0, 12),
		Text = "Storage synced",
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, banner)

	-- ------------------------------------------------------------------------
	-- ROW 2: MIDDLE TWO-COLUMN CONTENT AREA
	-- ------------------------------------------------------------------------
	-- LEFT TOP-1: Script Activity (matches Blood Count card)
	local actCard = Util.card(page, {
		Name = "Card_ScriptActivity",
		Position = UDim2.fromOffset(0, midY),
		Size = UDim2.fromOffset(192, 132),
		ClipsDescendants = true,
	}, Theme.Radius.Card)
	padding(actCard, 14, 14, 10, 14)
	label({
		Size = UDim2.new(1, -28, 0, 16),
		Text = "Script Activity",
		TextSize = 12,
		Font = F.Medium,
		TextColor3 = C.text,
	}, actCard)
	makeIconChip(actCard, "link", 22, 11, C.secondary, UDim2.new(1, -22, 0, -2))
	self.ActMetric = label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, -24, 0, 20),
		Text = "14 edits",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
	}, actCard)
	self.ActRecent = label({
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 13),
		Text = "Main.client.lua • Just now",
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = C.muted,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, actCard)
	self.WaveChart = Charts.WaveLines(actCard, 164, 48, UDim2.new(0, 0, 1, -48))
	local actHit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	}, actCard)
	actHit.MouseButton1Click:Connect(function()
		local stats = self.Store:GetStats()
		local top = stats.recentFiles[1]
		if top then
			self:OpenFile(top.ProjectId, top.FileId)
		end
	end)

	-- LEFT TOP-2: Code Volume (matches Glucoge Label card)
	local volCard = Util.card(page, {
		Name = "Card_CodeVolume",
		Position = UDim2.fromOffset(204, midY),
		Size = UDim2.fromOffset(192, 132),
		ClipsDescendants = true,
	}, Theme.Radius.Card)
	padding(volCard, 14, 14, 10, 14)
	label({
		Size = UDim2.new(1, -28, 0, 16),
		Text = "Recent Edits",
		TextSize = 12,
		Font = F.Medium,
		TextColor3 = C.text,
	}, volCard)
	makeIconChip(volCard, "analytics", 22, 11, C.secondary, UDim2.new(1, -22, 0, -2))
	self.VolMetric = label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, -24, 0, 20),
		Text = "342 LOC",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
	}, volCard)
	self.VolSub = label({
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 13),
		Text = "UI.lua • 5m ago",
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = C.muted,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, volCard)
	self.StepChart = Charts.SteppedBars(volCard, UDim2.new(1, 0, 0, 44), UDim2.new(0, 0, 1, -44))
	local volHit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	}, volCard)
	volHit.MouseButton1Click:Connect(function()
		self:Navigate("analytics")
	end)

	-- LEFT BOTTOM: Quick Actions (matches Achievements and goals card)
	local qaCard = Util.card(page, {
		Name = "Card_QuickActions",
		Position = UDim2.fromOffset(0, midY + 144),
		Size = UDim2.fromOffset(396, 126),
	}, Theme.Radius.Card)
	padding(qaCard, 14, 16, 12, 16)
	label({
		Size = UDim2.new(1, 0, 0, 20),
		Text = "Quick Actions",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, qaCard)

	-- Subtle hairline dividers mirroring reference row separators
	create("Frame", {
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, qaCard)
	create("Frame", {
		Position = UDim2.new(0.5, 0, 0, 30),
		Size = UDim2.new(0, 1, 0, 64),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, qaCard)

	local quickDefs = {
		{
			name = "Create Script",
			hint = ".lua",
			icon = "fileplus",
			col = 0,
			row = 0,
			fn = function()
				local proj = self.Store:GetActiveProject()
				if proj then
					self.modals.createFile(proj.Id, self.Store:GetActiveFolderId(), function(file)
						self:OpenFile(proj.Id, file.Id)
					end)
				end
			end,
		},
		{
			name = "Create Project",
			hint = "New",
			icon = "layers",
			col = 1,
			row = 0,
			fn = function()
				self.modals.createProject()
			end,
		},
		{
			name = "Import Files",
			hint = "JSON",
			icon = "upload",
			col = 0,
			row = 1,
			fn = function()
				self.modals.importData()
			end,
		},
		{
			name = "Create Folder",
			hint = "Dir",
			icon = "folderplus",
			col = 1,
			row = 1,
			fn = function()
				local proj = self.Store:GetActiveProject()
				if proj then
					self.modals.createFolder(proj.Id, self.Store:GetActiveFolderId())
				end
			end,
		},
	}

	for _, def in quickDefs do
		local qBtn = create("TextButton", {
			Name = "QA_" .. string.gsub(def.name, "%s+", ""),
			Position = UDim2.new(def.col * 0.5, def.col == 1 and 8 or 0, 0, 27 + def.row * 38),
			Size = UDim2.new(0.5, -8, 0, 32),
			BackgroundColor3 = C.cardSecondary,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, qaCard)
		corner(qBtn, 8)
		local ic = Icons.create(qBtn, def.icon, 13, C.textSoft, UDim2.new(0, 12, 0.5, 0), 3)
		label({
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -72, 1, 0),
			Text = def.name,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, qBtn)
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 0),
			Size = UDim2.fromOffset(32, 32),
			Text = def.hint,
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, qBtn)
		qBtn.MouseEnter:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 0 })
			ic.setColor(C.blue, T.Fast)
		end)
		qBtn.MouseLeave:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 1 })
			ic.setColor(C.textSoft, T.Fast)
		end)
		qBtn.MouseButton1Click:Connect(def.fn)
	end

	-- RIGHT COLUMN: Recent Projects table (matches Upcoming Appointment)
	local projCard = Util.card(page, {
		Name = "Card_RecentProjects",
		Position = UDim2.fromOffset(408, midY),
		Size = UDim2.new(1, -408, 0, midH),
	}, Theme.Radius.Card)
	padding(projCard, 16, 20, 14, 20)

	label({
		Size = UDim2.new(1, -40, 0, 22),
		Text = "Recent Projects",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
	}, projCard)
	local pMore = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(24, 22),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, projCard)
	Icons.create(pMore, "dots", 15, C.textSoft, UDim2.fromScale(0.5, 0.5), 3)
	pMore.MouseButton1Click:Connect(function()
		self:Navigate("projects")
	end)

	-- Table header row
	local tblHead = create("Frame", {
		Name = "TableHeader",
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
	}, projCard)
	local cols = {
		{ text = "Project Name", x = 0, w = 0.36, align = Enum.TextXAlignment.Left },
		{ text = "Files", x = 0.36, w = 0.13, align = Enum.TextXAlignment.Left },
		{ text = "Last Modified", x = 0.49, w = 0.19, align = Enum.TextXAlignment.Left },
		{ text = "Language", x = 0.68, w = 0.14, align = Enum.TextXAlignment.Left },
		{ text = "Status", x = 0.82, w = 0.18, align = Enum.TextXAlignment.Center },
	}
	for _, col in cols do
		label({
			Position = UDim2.fromScale(col.x, 0),
			Size = UDim2.fromScale(col.w, 1),
			Text = col.text,
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = col.align,
		}, tblHead)
	end

	self.RecentProjectsList = create("ScrollingFrame", {
		Name = "ProjectsRows",
		Position = UDim2.fromOffset(0, 60),
		Size = UDim2.new(1, 0, 1, -60),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, projCard)
	list(self.RecentProjectsList, 0)

	-- ------------------------------------------------------------------------
	-- ROW 3: BOTTOM SECTION — YOUR SCRIPT WORKSPACE (matches Medicine Schedules)
	-- ------------------------------------------------------------------------
	local wsCard = Util.card(page, {
		Name = "Card_ScriptWorkspace",
		Position = UDim2.fromOffset(0, botY),
		Size = UDim2.new(1, 0, 0, botH),
	}, Theme.Radius.Card)
	padding(wsCard, 18, 20, 14, 20)

	-- Toolbar header row
	local wsHead = create("Frame", {
		Name = "WorkspaceHeader",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
	}, wsCard)

	local wsLeft = create("Frame", {
		Name = "LeftControls",
		Size = UDim2.new(1, -240, 1, 0),
		BackgroundTransparency = 1,
	}, wsHead)
	hlist(wsLeft, 8)

	label({
		LayoutOrder = 1,
		Size = UDim2.fromOffset(162, 30),
		Text = "Your Script Workspace",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
	}, wsLeft)

	-- Project selector pill (matches "Weekly v")
	self.WsProjectPill = makePill(wsLeft, {
		Name = "ProjectSelector",
		Order = 2,
		Width = 118,
		Height = 30,
		Text = "Lunor Core",
		RightIcon = "chevdown",
		RightIconSize = 9,
		RightPad = 24,
		OnClick = function()
			local items = {}
			local active = self.Store:GetActiveProject()
			for _, proj in self.Store:GetProjects() do
				table.insert(items, {
					Label = proj.Name,
					Active = active and proj.Id == active.Id,
					OnSelect = function()
						self.Store:SetActiveProject(proj.Id)
					end,
				})
			end
			self:_openDropdownMenu("ws_proj", S.OuterPad + S.Nav + 14 + 20 + 170, S.OuterPad + S.Topbar + 10 + botY + 54, 176, items)
		end,
	})

	-- Previous button ("<")
	makePill(wsLeft, {
		Name = "PrevBtn",
		Order = 3,
		Width = 30,
		Height = 30,
		Radius = 999,
		CenterIcon = "chevleft",
		CenterIconSize = 11,
		OnClick = function()
			self:_scrollWorkspace(-242)
		end,
	})

	-- Folder navigation pill (matches "Aug .2026")
	self.WsFolderPill = makePill(wsLeft, {
		Name = "FolderSelector",
		Order = 4,
		Width = 118,
		Height = 30,
		Text = "root/",
		RightIcon = "chevdown",
		RightIconSize = 9,
		RightPad = 24,
		OnClick = function()
			local proj = self.Store:GetActiveProject()
			if not proj then
				return
			end
			local curFolder = self.Store:GetActiveFolderId()
			local items = {
				{
					Label = "root/",
					Active = curFolder == nil,
					OnSelect = function()
						self.Store:SetActiveFolder(nil)
					end,
				},
			}
			for _, folder in self.Store:GetFolders(proj.Id) do
				table.insert(items, {
					Label = self.Store:GetNodePath(proj.Id, folder.Id),
					Active = curFolder == folder.Id,
					OnSelect = function()
						self.Store:SetActiveFolder(folder.Id)
					end,
				})
			end
			self:_openDropdownMenu("ws_folder", S.OuterPad + S.Nav + 14 + 20 + 334, S.OuterPad + S.Topbar + 10 + botY + 54, 196, items)
		end,
	})

	-- Next button (">")
	makePill(wsLeft, {
		Name = "NextBtn",
		Order = 5,
		Width = 30,
		Height = 30,
		Radius = 999,
		CenterIcon = "chevright",
		CenterIconSize = 11,
		OnClick = function()
			self:_scrollWorkspace(242)
		end,
	})

	-- Search Files inline pill
	local wsSearch = create("Frame", {
		Name = "SearchFiles",
		LayoutOrder = 6,
		Size = UDim2.fromOffset(146, 30),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, wsLeft)
	corner(wsSearch, 15)
	stroke(wsSearch, C.border, 1, 0)
	Icons.create(wsSearch, "search", 11, C.muted, UDim2.new(0, 14, 0.5, 0), 3)
	local wsSearchBox = create("TextBox", {
		Name = "WorkspaceSearchInput",
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = F.Regular,
		TextSize = 11,
		TextColor3 = C.text,
		PlaceholderText = "Search files",
		PlaceholderColor3 = C.muted,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, wsSearch)
	wsSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.workspaceFilter = wsSearchBox.Text
		self:_refreshWorkspaceCards()
	end)
	self.WsSearchBox = wsSearchBox

	-- Right buttons: Create Folder + Create File (matches "Add Medicine +")
	local wsRight = create("Frame", {
		Name = "RightControls",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(234, 30),
		BackgroundTransparency = 1,
	}, wsHead)
	hlist(wsRight, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	makePill(wsRight, {
		Name = "CreateFolderBtn",
		Order = 1,
		Width = 116,
		Height = 30,
		Text = "Create Folder",
		RightIcon = "plus",
		RightIconSize = 10,
		RightPad = 24,
		LeftPad = 11,
		HoverBorder = C.borderFocus,
		OnClick = function()
			local proj = self.Store:GetActiveProject()
			if proj then
				self.modals.createFolder(proj.Id, self.Store:GetActiveFolderId())
			end
		end,
	})

	makePill(wsRight, {
		Name = "CreateFileBtn",
		Order = 2,
		Width = 106,
		Height = 30,
		Text = "Create File",
		RightIcon = "plus",
		RightIconSize = 10,
		RightPad = 24,
		LeftPad = 12,
		Border = C.borderFocus,
		HoverBorder = C.blue,
		OnClick = function()
			local proj = self.Store:GetActiveProject()
			if proj then
				self.modals.createFile(proj.Id, self.Store:GetActiveFolderId(), function(file)
					self:OpenFile(proj.Id, file.Id)
				end)
			end
		end,
	})

	-- Folder breadcrumb strip (matches "15. Sunday ... 21. Saturday" index bar)
	self.WsBreadcrumbRow = create("Frame", {
		Name = "FolderBreadcrumbs",
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
	}, wsCard)
	hlist(self.WsBreadcrumbRow, 18)

	-- Horizontal file workspace track
	local trackWrap = create("Frame", {
		Name = "WorkspaceTrack",
		Position = UDim2.fromOffset(0, 74),
		Size = UDim2.new(1, 0, 0, 118),
		BackgroundColor3 = Color3.fromHex("#121212"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, wsCard)
	corner(trackWrap, 14)
	stroke(trackWrap, C.borderSubtle, 1, 0)

	self.WsScroller = create("ScrollingFrame", {
		Name = "FilesScroller",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	}, trackWrap)
	padding(self.WsScroller, 20, 16, 20, 16)
	hlist(self.WsScroller, 14, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Left)

	-- Bottom telemetry ruler strip (matches "10:00 AM ... 10:00 PM" footer scale)
	self.WsRuler = create("Frame", {
		Name = "TelemetryRuler",
		Position = UDim2.new(0, 0, 1, -18),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
	}, wsCard)
	self.WsRulerTicks = {}
	for i = 1, 7 do
		self.WsRulerTicks[i] = label({
			Position = UDim2.fromScale((i - 1) / 7, 0),
			Size = UDim2.fromScale(1 / 7, 1),
			Text = "",
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = i == 1 and Enum.TextXAlignment.Left
				or (i == 7 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
		}, self.WsRuler)
	end
end

function Dashboard:_scrollWorkspace(deltaX)
	local pos = self.WsScroller.CanvasPosition
	local nextX = math.max(0, pos.X + deltaX)
	tween(self.WsScroller, T.Fast, { CanvasPosition = Vector2.new(nextX, 0) })
end

function Dashboard:_refreshDashboardStats()
	local stats = self.Store:GetStats()
	local s = self.Store:GetSettings()

	-- Card 1: Script Statistics
	self.KpiScriptsValue.Text = string.format(
		'%d<font color="#555555" size="14">/%d</font>',
		stats.totalFiles,
		stats.scriptQuota
	)
	self.KpiScriptsSub.Text = string.format(
		"%s • %d saved",
		stats.unsavedFiles == 0 and "All synced" or (stats.unsavedFiles .. " modified"),
		stats.totalFiles - stats.unsavedFiles
	)
	self.BlueBar:SetRatio(stats.totalFiles / math.max(1, stats.scriptQuota), false)

	-- Card 2: Project Activity
	self.KpiActivityCaption.Text = string.format("Modified recently • %d folders", stats.totalFolders)
	self.KpiActivityValue.Text = string.format(
		'%d<font color="#C8C8C8" size="17"> active</font>',
		stats.activeProjects
	)
	local actRatio = math.clamp((stats.activeProjects * 0.22) + (math.min(stats.totalEdits, 20) * 0.015), 0.15, 0.92)
	self.GreenBar:SetRatio(actRatio, false)
	local activeTier = actRatio < 0.28 and 1 or (actRatio < 0.52 and 2 or (actRatio < 0.78 and 3 or 4))
	for i, lbl in self.ActivityTierLabels do
		lbl.TextColor3 = i == activeTier and C.textSoft or C.muted
	end

	-- Card 3: Code Quality
	self.QualityFiles.Text = string.format('%d <font color="#858585" size="9">files</font>', stats.totalFiles)
	self.QualityModules.Text = string.format('%d <font color="#858585" size="9">mods</font>', stats.totalModules)
	self.QualityLines.Text = string.format('%s <font color="#858585" size="9">loc</font>', Util.formatNumber(stats.totalLines))
	self.QualityBar:SetWeights({
		true,
		stats.qualityScore >= 55,
		stats.qualityScore >= 70,
		stats.unsavedFiles >= 0,
		stats.unsavedFiles >= 0,
	})

	-- Card 4: Workspace Status Donut
	local savedPct = stats.totalFiles > 0
		and math.floor(((stats.totalFiles - stats.unsavedFiles) / stats.totalFiles) * 100 + 0.5)
		or 100
	local displayPct = math.clamp(stats.storagePct < 15 and savedPct or stats.storagePct, 1, 100)
	local modRatio = math.max(1, stats.pctModules)
	local scrRatio = math.max(1, stats.pctScripts)
	local cfgRatio = math.max(stats.configFiles > 0 and 10 or 0, stats.pctConfig)
	local dirtyRatio = stats.unsavedFiles > 0 and math.max(10, stats.unsavedFiles * 12) or 8
	self.StatusDonut:SetData(tostring(displayPct) .. "%", {
		{ ratio = cfgRatio > 0 and cfgRatio or 12, color = C.pureWhite },
		{ ratio = modRatio, color = C.blue },
		{ ratio = dirtyRatio, color = C.red },
		{ ratio = scrRatio, color = C.green },
	})
	self.LegendScripts.Text = string.format("Scripts %d%%", stats.pctScripts)
	self.LegendModules.Text = string.format("Modules %d%%", stats.pctModules)
	self.LegendConfig.Text = string.format("Config %d%%", stats.pctConfig)
	self.BannerTitle.Text = stats.unsavedFiles == 0 and "Workspace looks good" or (stats.unsavedFiles .. " unsaved change(s)")
	self.BannerSub.Text = string.format("%s used • %s", Util.formatBytes(stats.totalBytes), s.AutoSave and "Auto-save on" or "Manual save")

	-- Middle-left Card 1: Script Activity
	self.ActMetric.Text = string.format("%d edits", stats.totalEdits)
	local r1 = stats.recentFiles[1]
	self.ActRecent.Text = r1 and (r1.Name .. " • " .. Util.formatTimeAgo(r1.UpdatedAt)) or "No recent edits"
	self.WaveChart:SetSeries(stats.totalEdits)

	-- Middle-left Card 2: Recent Edits / Code Volume
	self.VolMetric.Text = string.format("%s LOC", Util.formatNumber(stats.totalLines))
	local r2 = stats.recentFiles[2] or r1
	self.VolSub.Text = r2 and (r2.Name .. " • " .. Util.formatTimeAgo(r2.UpdatedAt)) or "0 files"
	self.StepChart:SetValues(stats.editBuckets)
end

function Dashboard:_refreshRecentProjects()
	Util.clearChildren(self.RecentProjectsList, true)
	local projects = self.Store:GetProjects()
	local activeProj = self.Store:GetActiveProject()

	for idx, proj in projects do
		local isActive = activeProj and proj.Id == activeProj.Id
		local pStats = self.Store:GetProjectStats(proj.Id)
		local avStyle = AVATAR_STYLES[proj.Color] or AVATAR_STYLES.blue
		local stStyle = STATUS_STYLES[proj.Status] or STATUS_STYLES.Active

		local row = create("TextButton", {
			Name = "ProjRow_" .. proj.Id,
			LayoutOrder = idx,
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = isActive and C.cardSecondary or C.card,
			BackgroundTransparency = isActive and 0.45 or 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, self.RecentProjectsList)
		corner(row, 10)

		if idx < #projects then
			create("Frame", {
				Name = "Divider",
				Position = UDim2.new(0, 0, 1, -1),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = C.borderSubtle,
				BorderSizePixel = 0,
			}, row)
		end

		-- Avatar icon
		local av = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 4, 0.5, 0),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = avStyle.bg,
			BorderSizePixel = 0,
		}, row)
		corner(av, 999)
		stroke(av, avStyle.fg, 1, 0.65)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = string.upper(string.sub(proj.Name, 1, 2)),
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = avStyle.fg,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, av)

		-- Project Name + Subtitle
		label({
			Position = UDim2.fromOffset(44, 12),
			Size = UDim2.new(0.36, -50, 0, 16),
			Text = proj.Name,
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		label({
			Position = UDim2.fromOffset(44, 29),
			Size = UDim2.new(0.36, -50, 0, 14),
			Text = proj.Description or "Luau project",
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)

		-- Files count
		label({
			Position = UDim2.fromScale(0.36, 0),
			Size = UDim2.fromScale(0.13, 1),
			Text = string.format("%d files", pStats.files),
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.textSoft,
		}, row)

		-- Last Modified
		label({
			Position = UDim2.fromScale(0.49, 0),
			Size = UDim2.fromScale(0.19, 1),
			Text = Util.formatDate(proj.UpdatedAt),
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)

		-- Language
		label({
			Position = UDim2.fromScale(0.68, 0),
			Size = UDim2.fromScale(0.14, 1),
			Text = proj.Language or "Luau",
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.textSoft,
		}, row)

		-- Status Pill
		local pillWrap = create("Frame", {
			Position = UDim2.fromScale(0.82, 0),
			Size = UDim2.fromScale(0.18, 1),
			BackgroundTransparency = 1,
		}, row)
		local pill = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(82, 24),
			BackgroundColor3 = stStyle.bg,
			BorderSizePixel = 0,
		}, pillWrap)
		corner(pill, 6)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = proj.Status,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = stStyle.fg,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, pill)

		row.MouseEnter:Connect(function()
			row.BackgroundTransparency = 0.25
			row.BackgroundColor3 = C.cardSecondary
		end)
		row.MouseLeave:Connect(function()
			row.BackgroundTransparency = isActive and 0.45 or 1
		end)
		row.MouseButton1Click:Connect(function()
			self.Store:SetActiveProject(proj.Id)
		end)
	end
end

function Dashboard:_refreshWorkspaceCards()
	Util.clearChildren(self.WsBreadcrumbRow, true)
	Util.clearChildren(self.WsScroller, true)

	local proj = self.Store:GetActiveProject()
	if not proj then
		self.WsProjectPill.Label.Text = "No Project"
		self.WsFolderPill.Label.Text = "root/"
		return
	end

	local folderId = self.Store:GetActiveFolderId()
	local pathStr = self.Store:GetNodePath(proj.Id, folderId)
	self.WsProjectPill.Label.Text = proj.Name
	self.WsFolderPill.Label.Text = pathStr

	-- Breadcrumb & folder quick-jump row (mirrors "15. Sunday ... 21. Saturday")
	local crumbs = self.Store:GetBreadcrumbs(proj.Id, folderId)
	local order = 0
	for idx, c in crumbs do
		order = order + 1
		local isLast = idx == #crumbs
		local cBtn = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.fromOffset(math.max(42, #c.Name * 7 + 12), 20),
			BackgroundTransparency = 1,
			Text = (idx > 1 and "/ " or "") .. c.Name,
			TextSize = 11,
			Font = isLast and F.Medium or F.Regular,
			TextColor3 = isLast and C.text or C.secondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
		}, self.WsBreadcrumbRow)
		cBtn.MouseButton1Click:Connect(function()
			self.Store:SetActiveFolder(c.Id)
		end)
	end

	-- Also show quick-jump tags for subfolders of the project
	for _, fld in self.Store:GetFolders(proj.Id) do
		if fld.Id ~= folderId and order < 9 then
			order = order + 1
			local fPath = self.Store:GetNodePath(proj.Id, fld.Id)
			local fBtn = create("TextButton", {
				LayoutOrder = order,
				Size = UDim2.fromOffset(math.clamp(#fPath * 6.5 + 14, 54, 150), 20),
				BackgroundTransparency = 1,
				Text = fPath,
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
			}, self.WsBreadcrumbRow)
			fBtn.MouseEnter:Connect(function()
				fBtn.TextColor3 = C.textSoft
			end)
			fBtn.MouseLeave:Connect(function()
				fBtn.TextColor3 = C.muted
			end)
			fBtn.MouseButton1Click:Connect(function()
				self.Store:SetActiveFolder(fld.Id)
			end)
		end
	end

	-- Horizontal File & Folder cards (put files first at root when unfiltered so Main.client.lua, Config.lua, UI.lua, Utilities.lua, Functions.lua shine first!)
	local children = self.Store:GetChildren(proj.Id, folderId, self.workspaceFilter)
	local orderedNodes = {}
	local folderNodes = {}
	for _, node in children do
		if node.Type == "file" then
			table.insert(orderedNodes, node)
		else
			table.insert(folderNodes, node)
		end
	end
	for _, fn in folderNodes do
		table.insert(orderedNodes, fn)
	end

	-- Parent folder ".." back card when inside a nested directory
	local cardOrder = 0
	if folderId ~= nil and Util.trim(self.workspaceFilter) == "" then
		local curNode = self.Store:GetNode(proj.Id, folderId)
		local parentId = curNode and curNode.ParentId or nil
		cardOrder = cardOrder + 1
		local backCard = create("TextButton", {
			Name = "Card_ParentUp",
			LayoutOrder = cardOrder,
			Size = UDim2.fromOffset(124, 76),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, self.WsScroller)
		corner(backCard, 13)
		stroke(backCard, C.border, 1, 0)
		Icons.create(backCard, "arrowup", 15, C.secondary, UDim2.new(0, 24, 0.5, 0), 3)
		label({
			Position = UDim2.fromOffset(42, 20),
			Size = UDim2.new(1, -50, 0, 16),
			Text = "..",
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = C.text,
		}, backCard)
		label({
			Position = UDim2.fromOffset(42, 38),
			Size = UDim2.new(1, -50, 0, 14),
			Text = "Up a folder",
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
		}, backCard)
		backCard.MouseButton1Click:Connect(function()
			self.Store:SetActiveFolder(parentId)
		end)
	end

	if #orderedNodes == 0 then
		label({
			LayoutOrder = cardOrder + 1,
			Size = UDim2.fromOffset(320, 60),
			Text = self.workspaceFilter ~= "" and ('No files matching "' .. self.workspaceFilter .. '"')
				or "This folder is empty. Click Create File + to add a script.",
			TextSize = 12,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, self.WsScroller)
	else
		local activeFileId = self.Store.data.ActiveFileId
		for idx, node in orderedNodes do
			cardOrder = cardOrder + 1
			local isFolder = node.Type == "folder"
			local isCurrent = (not isFolder) and (node.Id == activeFileId)

			local card = create("Frame", {
				Name = "WsCard_" .. node.Name,
				LayoutOrder = cardOrder,
				Size = UDim2.fromOffset(228, 76),
				BackgroundColor3 = C.cardSecondary,
				BorderSizePixel = 0,
			}, self.WsScroller)
			corner(card, 13)
			local cStroke = stroke(card, isCurrent and C.borderFocus or C.border, 1, 0)

			local hit = create("TextButton", {
				Name = "Hit",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 2,
			}, card)

			makeFileBadge(card, isFolder, node.Name, UDim2.new(0, 16, 0.5, 0))

			label({
				Position = UDim2.fromOffset(58, 19),
				Size = UDim2.new(1, -98, 0, 18),
				Text = node.Name,
				TextSize = 12,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
			}, card)

			local subText
			if isFolder then
				local subCount = #self.Store:GetChildren(proj.Id, node.Id)
				subText = string.format("Folder — %d item%s", subCount, subCount == 1 and "" or "s")
			else
				local kindName = Util.fileKind(node.Name)
				subText = kindName .. " — " .. (node.Modified and "Modified" or "Saved")
			end
			label({
				Position = UDim2.fromOffset(58, 39),
				Size = UDim2.new(1, -98, 0, 15),
				Text = subText,
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = node.Modified and C.yellow or C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
			}, card)

			-- Right save indicator circle (matches bright green checkmark circle on active item in reference!)
			local ind = create("Frame", {
				Name = "SaveIndicator",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = isFolder and C.card
					or (node.Modified and C.yellowTint or ((isCurrent or idx == 1) and C.green or C.card)),
				BorderSizePixel = 0,
				ZIndex = 3,
			}, card)
			corner(ind, 999)
			if isFolder then
				stroke(ind, C.border, 1, 0)
				Icons.create(ind, "chevright", 9, C.secondary, UDim2.fromScale(0.5, 0.5), 4)
			elseif node.Modified then
				stroke(ind, C.yellow, 1, 0.1)
				local dot = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(6, 6),
					BackgroundColor3 = C.yellow,
					BorderSizePixel = 0,
					ZIndex = 4,
				}, ind)
				corner(dot, 999)
			elseif isCurrent or idx == 1 then
				Icons.create(ind, "check", 9, C.black, UDim2.fromScale(0.5, 0.5), 4)
			else
				stroke(ind, C.border, 1, 0)
				Icons.create(ind, "check", 8, C.muted, UDim2.fromScale(0.5, 0.5), 4)
			end

			-- Micro hover rename/delete buttons
			local hoverBar = create("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -6, 0, 5),
				Size = UDim2.fromOffset(38, 18),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 6,
			}, card)
			hlist(hoverBar, 2, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

			local function microBtn(iconKey, hColor, onClick)
				local mb = create("TextButton", {
					Size = UDim2.fromOffset(17, 17),
					BackgroundColor3 = C.card,
					AutoButtonColor = false,
					Text = "",
					ZIndex = 7,
				}, hoverBar)
				corner(mb, 5)
				stroke(mb, C.border, 1, 0)
				local ic = Icons.create(mb, iconKey, 9, C.secondary, UDim2.fromScale(0.5, 0.5), 8)
				mb.MouseEnter:Connect(function()
					ic.setColor(hColor, T.Fast)
				end)
				mb.MouseLeave:Connect(function()
					ic.setColor(C.secondary, T.Fast)
				end)
				mb.MouseButton1Click:Connect(onClick)
			end

			microBtn("edit", C.text, function()
				self.modals.renameNode(proj.Id, node.Id)
			end)
			microBtn("trash", C.red, function()
				self.modals.deleteNode(proj.Id, node.Id)
			end)

			card.MouseEnter:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.cardHover })
				tween(cStroke, T.Fast, { Color = C.blue })
				hoverBar.Visible = true
			end)
			card.MouseLeave:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.cardSecondary })
				tween(cStroke, T.Fast, { Color = isCurrent and C.borderFocus or C.border })
				hoverBar.Visible = false
			end)

			hit.MouseButton1Click:Connect(function()
				if isFolder then
					self.Store:SetActiveFolder(node.Id)
				else
					self:OpenFile(proj.Id, node.Id)
				end
			end)
		end
	end

	-- Bottom telemetry ruler ticks
	local pStats = self.Store:GetProjectStats(proj.Id)
	local s = self.Store:GetSettings()
	local ticks = {
		proj.Name,
		string.format("%d files", pStats.files),
		string.format("%d folders", pStats.folders),
		string.format("%d lines", pStats.lines),
		Util.formatBytes(pStats.bytes),
		s.AutoSave and "Auto-save ON" or "Auto-save OFF",
		"Saved " .. Util.formatClock(self.Store.data.LastSavedAt),
	}
	for i, lbl in self.WsRulerTicks do
		lbl.Text = ticks[i] or ""
	end
end

-- ============================================================================
-- PAGE 2: SCRIPT LIBRARY (Integrated Multi-Tab Luau Code Editor)
-- ============================================================================
function Dashboard:_buildLibraryPage()
	local page = create("Frame", {
		Name = "Page_library",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.library = page

	self.Editor = Editor.new(page, {
		store = self.Store,
		notify = function(cfg)
			self:Notify(cfg)
		end,
		modals = self.modals,
	})
	self.maid:Give(self.Editor)
end

-- ============================================================================
-- PAGE 3: PROJECTS MANAGER
-- ============================================================================
function Dashboard:_buildProjectsPage()
	local page = create("Frame", {
		Name = "Page_projects",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.projects = page

	local card = Util.card(page, {
		Name = "ProjectsManagerCard",
		Size = UDim2.fromScale(1, 1),
	}, Theme.Radius.Card)
	padding(card, 20, 22, 18, 22)

	local top = create("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
	}, card)
	label({
		Size = UDim2.new(1, -260, 0, 20),
		Text = "Projects",
		TextSize = 16,
		Font = F.Bold,
		TextColor3 = C.text,
	}, top)
	label({
		Position = UDim2.fromOffset(0, 21),
		Size = UDim2.new(1, -260, 0, 14),
		Text = "Manage multi-file Luau projects, status tags, and JSON import/export.",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.secondary,
	}, top)

	local actions = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(250, 32),
		BackgroundTransparency = 1,
	}, top)
	hlist(actions, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)
	makePill(actions, {
		Order = 1,
		Width = 104,
		Height = 32,
		Text = "Import",
		RightIcon = "upload",
		RightIconSize = 11,
		RightPad = 24,
		OnClick = function()
			self.modals.importData()
		end,
	})
	makePill(actions, {
		Order = 2,
		Width = 132,
		Height = 32,
		Text = "New Project",
		Bg = C.blue,
		HoverBg = C.blue,
		Border = C.blue,
		TextColor = C.pureWhite,
		RightIcon = "plus",
		RightIconColor = C.pureWhite,
		RightIconSize = 11,
		RightPad = 24,
		OnClick = function()
			self.modals.createProject()
		end,
	})

	create("Frame", {
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, card)

	self.ProjectsPageList = create("ScrollingFrame", {
		Name = "ProjectsGrid",
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 1, -62),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, card)
	list(self.ProjectsPageList, 10)
end

function Dashboard:_refreshProjectsPage()
	Util.clearChildren(self.ProjectsPageList, true)
	local activeProj = self.Store:GetActiveProject()
	local statusCycle = { Active = "In Progress", ["In Progress"] = "Completed", Completed = "Draft", Draft = "Archived", Archived = "Active" }

	for idx, proj in self.Store:GetProjects() do
		local isActive = activeProj and proj.Id == activeProj.Id
		local pStats = self.Store:GetProjectStats(proj.Id)
		local avStyle = AVATAR_STYLES[proj.Color] or AVATAR_STYLES.blue
		local stStyle = STATUS_STYLES[proj.Status] or STATUS_STYLES.Active

		local item = create("Frame", {
			Name = "ProjectItem_" .. proj.Id,
			LayoutOrder = idx,
			Size = UDim2.new(1, 0, 0, 74),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, self.ProjectsPageList)
		corner(item, 14)
		stroke(item, isActive and C.blue or C.border, 1, 0)
		padding(item, 0, 16, 0, 16)

		local av = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(40, 40),
			BackgroundColor3 = avStyle.bg,
			BorderSizePixel = 0,
		}, item)
		corner(av, 999)
		stroke(av, avStyle.fg, 1, 0.5)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = string.upper(string.sub(proj.Name, 1, 2)),
			TextSize = 12,
			Font = F.Bold,
			TextColor3 = avStyle.fg,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, av)

		label({
			Position = UDim2.fromOffset(54, 16),
			Size = UDim2.new(0.4, -60, 0, 20),
			Text = proj.Name .. (isActive and "  •  Active" or ""),
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, item)
		label({
			Position = UDim2.fromOffset(54, 38),
			Size = UDim2.new(0.4, -60, 0, 16),
			Text = string.format(
				"%s  •  %d files  •  %d folders  •  %d lines",
				proj.Description or "Luau project",
				pStats.files,
				pStats.folders,
				pStats.lines
			),
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, item)

		-- Status toggle badge
		local stBtn = create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.56, 0, 0.5, 0),
			Size = UDim2.fromOffset(92, 26),
			BackgroundColor3 = stStyle.bg,
			AutoButtonColor = false,
			Text = proj.Status,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = stStyle.fg,
			BorderSizePixel = 0,
		}, item)
		corner(stBtn, 7)
		stBtn.MouseButton1Click:Connect(function()
			local nextSt = statusCycle[proj.Status] or "Active"
			self.Store:SetProjectStatus(proj.Id, nextSt)
		end)

		local btns = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(296, 30),
			BackgroundTransparency = 1,
		}, item)
		hlist(btns, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

		makePill(btns, {
			Order = 1,
			Width = 86,
			Height = 28,
			Text = "Open Editor",
			TextSize = 10,
			Bg = C.blueTint,
			HoverBg = C.blue,
			Border = C.blue,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				self.Store:SetActiveProject(proj.Id)
				local firstFile = self.Store:GetChildren(proj.Id, nil)[1]
				if firstFile and firstFile.Type == "file" then
					self:OpenFile(proj.Id, firstFile.Id)
				else
					self:Navigate("library")
				end
			end,
		})
		makePill(btns, {
			Order = 2,
			Width = 68,
			Height = 28,
			Text = "Export",
			TextSize = 10,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				local json = self.Store:ExportProject(proj.Id)
				if json then
					self.modals.exportData(proj.Name .. ".json", json)
				end
			end,
		})
		makePill(btns, {
			Order = 3,
			Width = 66,
			Height = 28,
			Text = "Rename",
			TextSize = 10,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				self.modals.renameProject(proj.Id)
			end,
		})
		makePill(btns, {
			Order = 4,
			Width = 28,
			Height = 28,
			CenterIcon = "trash",
			CenterIconColor = C.red,
			CenterIconSize = 11,
			OnClick = function()
				self.modals.deleteProject(proj.Id)
			end,
		})
	end
end

-- ============================================================================
-- PAGE 4: TEMPLATES LIBRARY (With Live Syntax-Highlighted Preview)
-- ============================================================================
function Dashboard:_buildTemplatesPage()
	local page = create("Frame", {
		Name = "Page_templates",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.templates = page

	local left = Util.card(page, {
		Name = "TemplatesListCard",
		Size = UDim2.new(0, 420, 1, 0),
	}, Theme.Radius.Card)
	padding(left, 18, 16, 16, 16)

	label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Script Templates",
		TextSize = 15,
		Font = F.Bold,
		TextColor3 = C.text,
	}, left)

	local filterBar = create("Frame", {
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
	}, left)
	hlist(filterBar, 6)
	self.TemplateFilterPills = {}
	for i, cat in { "All", "Client", "Server", "Module", "Config" } do
		local p = makePill(filterBar, {
			Order = i,
			Width = cat == "All" and 48 or 66,
			Height = 26,
			Text = cat,
			TextSize = 10,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				self.templateCategory = cat
				self:_refreshTemplatesPage()
			end,
		})
		self.TemplateFilterPills[cat] = p
	end

	self.TemplateCards = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 72),
		Size = UDim2.new(1, 0, 1, -72),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, left)
	list(self.TemplateCards, 8)

	-- Right preview panel
	local right = Util.card(page, {
		Name = "TemplatePreviewCard",
		Position = UDim2.fromOffset(432, 0),
		Size = UDim2.new(1, -432, 1, 0),
	}, Theme.Radius.Card)
	padding(right, 18, 20, 18, 20)

	self.TplPreviewTitle = label({
		Size = UDim2.new(1, -150, 0, 22),
		Text = "Select a template",
		TextSize = 15,
		Font = F.Bold,
		TextColor3 = C.text,
	}, right)
	self.TplPreviewDesc = label({
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, -150, 0, 16),
		Text = "",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, right)

	local useBtn = makePill(right, {
		Name = "UseTemplateBtn",
		Width = 136,
		Height = 32,
		Text = "Use Template",
		Bg = C.blue,
		HoverBg = C.blue,
		Border = C.blue,
		TextColor = C.pureWhite,
		RightIcon = "plus",
		RightIconColor = C.pureWhite,
		RightIconSize = 10,
		RightPad = 22,
		OnClick = function()
			local tpl = Templates.GetById(self.selectedTemplateId)
			local proj = self.Store:GetActiveProject()
			if not tpl or not proj then
				return
			end
			local folderId = self.Store:GetActiveFolderId()
			local baseName = tpl.DefaultFile
			local file, err = self.Store:CreateFile(proj.Id, folderId, baseName, tpl.Content)
			if not file then
				-- Auto-suffix if filename already exists
				local stem, ext = string.match(baseName, "^([^%.]+)(%.+.+)$")
				local alt = (stem or "Script") .. "_" .. tostring(Util.now() % 1000) .. (ext or ".lua")
				file, err = self.Store:CreateFile(proj.Id, folderId, alt, tpl.Content)
			end
			if not file then
				self:Notify({ Title = "Template Error", Content = err, Type = "error" })
				return
			end
			self:OpenFile(proj.Id, file.Id)
			self:Notify({ Title = "Template Added", Content = file.Name .. " created in " .. proj.Name, Type = "success", Duration = 2 })
		end,
	})
	useBtn.Button.AnchorPoint = Vector2.new(1, 0)
	useBtn.Button.Position = UDim2.new(1, 0, 0, 2)

	local codeBoxWrap = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 1, -56),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, right)
	corner(codeBoxWrap, 12)
	stroke(codeBoxWrap, C.borderSubtle, 1, 0)
	padding(codeBoxWrap, 14, 16, 14, 16)

	self.TplPreviewCode = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = F.Code,
		TextSize = 12,
		RichText = true,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Text = "",
	}, codeBoxWrap)
end

function Dashboard:_refreshTemplatesPage()
	for cat, p in self.TemplateFilterPills do
		local on = cat == self.templateCategory
		p.Button.BackgroundColor3 = on and C.blueTint or C.cardSecondary
		p.Stroke.Color = on and C.blue or C.border
		p.Label.TextColor3 = on and C.text or C.secondary
	end

	Util.clearChildren(self.TemplateCards, true)
	local catColors = { Client = C.blue, Server = C.green, Module = C.textSoft, Config = C.yellow }
	local order = 0
	for _, tpl in Templates.List do
		if self.templateCategory == "All" or tpl.Category == self.templateCategory then
			order = order + 1
			local active = tpl.Id == self.selectedTemplateId
			local item = create("TextButton", {
				LayoutOrder = order,
				Size = UDim2.new(1, 0, 0, 68),
				BackgroundColor3 = active and C.hover or C.cardSecondary,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, self.TemplateCards)
			corner(item, 12)
			stroke(item, active and C.blue or C.border, 1, 0)
			padding(item, 12, 14, 12, 14)

			label({
				Size = UDim2.new(1, -74, 0, 18),
				Text = tpl.Name,
				TextSize = 12,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, item)
			local tag = create("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.fromOffset(60, 18),
				BackgroundColor3 = C.card,
				BorderSizePixel = 0,
			}, item)
			corner(tag, 5)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = tpl.Category,
				TextSize = 9,
				Font = F.Medium,
				TextColor3 = catColors[tpl.Category] or C.secondary,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, tag)
			label({
				Position = UDim2.fromOffset(0, 22),
				Size = UDim2.new(1, 0, 0, 24),
				Text = tpl.Description,
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.secondary,
				TextWrapped = true,
			}, item)

			item.MouseButton1Click:Connect(function()
				self.selectedTemplateId = tpl.Id
				self:_refreshTemplatesPage()
			end)
		end
	end

	local selected = Templates.GetById(self.selectedTemplateId) or Templates.List[1]
	if selected then
		self.TplPreviewTitle.Text = selected.Name .. "  (" .. selected.DefaultFile .. ")"
		self.TplPreviewDesc.Text = selected.Description
		self.TplPreviewCode.Text = Highlighter.Format(selected.Content, self.Store:GetSettings().SyntaxHighlight)
	end
end

-- ============================================================================
-- PAGE 5: ANALYTICS
-- ============================================================================
function Dashboard:_buildAnalyticsPage()
	local page = create("Frame", {
		Name = "Page_analytics",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.analytics = page

	-- Top 4 metric tiles
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 112),
		BackgroundTransparency = 1,
	}, page)
	self.AnalyticsTiles = {}
	local defs = {
		{ key = "files", title = "Total Scripts", icon = "file", color = C.blue },
		{ key = "lines", title = "Lines of Code", icon = "code", color = C.green },
		{ key = "bytes", title = "Workspace Size", icon = "database", color = C.yellow },
		{ key = "edits", title = "Recorded Edits", icon = "pulse", color = C.red },
	}
	for i, d in defs do
		local tile = Util.card(row, {
			Position = UDim2.new((i - 1) / 4, i == 1 and 0 or 6, 0, 0),
			Size = UDim2.new(0.25, (i == 1 or i == 4) and -6 or -12, 1, 0),
		}, Theme.Radius.Card)
		padding(tile, 16, 18, 14, 18)
		makeIconChip(tile, d.icon, 24, 12, d.color, UDim2.fromOffset(0, 0))
		label({
			Position = UDim2.fromOffset(32, 0),
			Size = UDim2.new(1, -32, 0, 24),
			Text = d.title,
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.secondary,
		}, tile)
		self.AnalyticsTiles[d.key] = label({
			Position = UDim2.fromOffset(0, 42),
			Size = UDim2.new(1, 0, 0, 32),
			Text = "0",
			TextSize = 26,
			Font = F.Bold,
			TextColor3 = C.text,
		}, tile)
	end

	-- Left: Largest scripts & distribution
	local distCard = Util.card(page, {
		Position = UDim2.fromOffset(0, 124),
		Size = UDim2.new(0.56, -6, 1, -124),
	}, Theme.Radius.Card)
	padding(distCard, 18, 20, 18, 20)
	label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Scripts by Size",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
	}, distCard)
	self.AnalyticsFilesList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, distCard)
	list(self.AnalyticsFilesList, 8)

	-- Right: Activity log feed
	local logCard = Util.card(page, {
		Position = UDim2.new(0.56, 6, 0, 124),
		Size = UDim2.new(0.44, -6, 1, -124),
	}, Theme.Radius.Card)
	padding(logCard, 18, 20, 18, 20)
	label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Activity Feed",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
	}, logCard)
	self.AnalyticsLogList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, logCard)
	list(self.AnalyticsLogList, 6)
end

function Dashboard:_refreshAnalyticsPage()
	local stats = self.Store:GetStats()
	self.AnalyticsTiles.files.Text = tostring(stats.totalFiles)
	self.AnalyticsTiles.lines.Text = tostring(stats.totalLines)
	self.AnalyticsTiles.bytes.Text = Util.formatBytes(stats.totalBytes)
	self.AnalyticsTiles.edits.Text = tostring(stats.totalEdits)

	Util.clearChildren(self.AnalyticsFilesList, true)
	local sorted = table.clone(stats.recentFiles)
	table.sort(sorted, function(a, b)
		return a.Lines > b.Lines
	end)
	local maxLines = sorted[1] and math.max(1, sorted[1].Lines) or 1
	for i, f in sorted do
		local _, _, col = Util.fileKind(f.Name)
		local row = create("TextButton", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, self.AnalyticsFilesList)
		corner(row, 10)
		padding(row, 8, 12, 8, 12)
		label({
			Size = UDim2.new(0.65, 0, 0, 16),
			Text = f.Name .. "  (" .. f.ProjectName .. ")",
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.new(0.35, 0, 0, 16),
			Text = string.format("%d lines • %s", f.Lines, Util.formatBytes(f.Bytes)),
			TextSize = 10,
			Font = F.Code,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, row)
		local track = create("Frame", {
			Position = UDim2.fromOffset(0, 23),
			Size = UDim2.new(1, 0, 0, 5),
			BackgroundColor3 = C.card,
			BorderSizePixel = 0,
		}, row)
		corner(track, 3)
		local fill = create("Frame", {
			Size = UDim2.fromScale(math.clamp(f.Lines / maxLines, 0.05, 1), 1),
			BackgroundColor3 = col,
			BorderSizePixel = 0,
		}, track)
		corner(fill, 3)
		row.MouseButton1Click:Connect(function()
			self:OpenFile(f.ProjectId, f.FileId)
		end)
	end

	Util.clearChildren(self.AnalyticsLogList, true)
	for i, ev in stats.activity do
		local item = create("Frame", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, self.AnalyticsLogList)
		corner(item, 10)
		padding(item, 6, 12, 6, 12)
		local dotCol = ev.Action == "delete" and C.red
			or ((ev.Action == "save" or ev.Action == "autosave") and C.green or C.blue)
		local d = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = dotCol,
			BorderSizePixel = 0,
		}, item)
		corner(d, 999)
		label({
			Position = UDim2.fromOffset(14, 2),
			Size = UDim2.new(1, -86, 0, 15),
			Text = string.upper(string.sub(ev.Action, 1, 1)) .. string.sub(ev.Action, 2) .. " • " .. ev.Label,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, item)
		label({
			Position = UDim2.fromOffset(14, 17),
			Size = UDim2.new(1, -86, 0, 12),
			Text = ev.Project or "",
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.muted,
		}, item)
		label({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(68, 16),
			Text = Util.formatTimeAgo(ev.Timestamp),
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, item)
	end
end

-- ============================================================================
-- PAGE 6: SETTINGS
-- ============================================================================
function Dashboard:_buildSettingsPage()
	local page = create("Frame", {
		Name = "Page_settings",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.settings = page

	local scroller = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, page)
	list(scroller, 12)

	local function makeSection(order, titleText, descText)
		local card = Util.card(scroller, {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, Theme.Radius.Card)
		padding(card, 18, 22, 18, 22)
		list(card, 10)
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 20),
			Text = titleText,
			TextSize = 14,
			Font = F.Bold,
			TextColor3 = C.text,
		}, card)
		if descText then
			label({
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 14),
				Text = descText,
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.secondary,
			}, card)
		end
		return card
	end

	local function addToggleRow(parent, order, title, desc, settingKey)
		local row = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, parent)
		corner(row, 11)
		padding(row, 0, 14, 0, 14)
		label({
			Position = UDim2.fromOffset(0, 9),
			Size = UDim2.new(1, -66, 0, 16),
			Text = title,
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.text,
		}, row)
		label({
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, -66, 0, 13),
			Text = desc,
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.secondary,
		}, row)
		local track = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(42, 24),
			BackgroundColor3 = C.selected,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, row)
		corner(track, 999)
		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
		}, track)
		corner(knob, 999)
		local function sync(anim)
			local val = self.Store:GetSettings()[settingKey] == true
			tween(track, anim and T.Fast or nil, { BackgroundColor3 = val and C.green or C.selected })
			tween(knob, anim and T.Fast or nil, {
				Position = val and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			})
		end
		sync(false)
		track.MouseButton1Click:Connect(function()
			local nextVal = not (self.Store:GetSettings()[settingKey] == true)
			self.Store:UpdateSetting(settingKey, nextVal)
			sync(true)
		end)
		return sync
	end

	local function addStepperRow(parent, order, title, desc, settingKey, minVal, maxVal, step, suffix)
		local row = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, parent)
		corner(row, 11)
		padding(row, 0, 14, 0, 14)
		label({
			Position = UDim2.fromOffset(0, 9),
			Size = UDim2.new(1, -130, 0, 16),
			Text = title,
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.text,
		}, row)
		label({
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, -130, 0, 13),
			Text = desc,
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.secondary,
		}, row)
		local ctrl = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(112, 28),
			BackgroundTransparency = 1,
		}, row)
		hlist(ctrl, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)
		local valLbl
		local function sync()
			local v = self.Store:GetSettings()[settingKey] or minVal
			valLbl.Text = tostring(v) .. (suffix or "")
		end
		makePill(ctrl, {
			Order = 1,
			Width = 28,
			Height = 26,
			Text = "-",
			Bg = C.card,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				local cur = tonumber(self.Store:GetSettings()[settingKey]) or minVal
				self.Store:UpdateSetting(settingKey, math.clamp(cur - step, minVal, maxVal))
				sync()
			end,
		})
		valLbl = label({
			LayoutOrder = 2,
			Size = UDim2.fromOffset(42, 26),
			Text = "",
			TextSize = 11,
			Font = F.Code,
			TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, ctrl)
		makePill(ctrl, {
			Order = 3,
			Width = 28,
			Height = 26,
			Text = "+",
			Bg = C.card,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				local cur = tonumber(self.Store:GetSettings()[settingKey]) or minVal
				self.Store:UpdateSetting(settingKey, math.clamp(cur + step, minVal, maxVal))
				sync()
			end,
		})
		sync()
		return sync
	end

	self._settingSyncs = {}
	local edSec = makeSection(1, "Editor & Syntax", "Configure the integrated Luau editor experience.")
	table.insert(self._settingSyncs, addToggleRow(edSec, 3, "Luau Syntax Highlighting", "Colorize keywords, strings, numbers, builtins, and comments.", "SyntaxHighlight"))
	table.insert(self._settingSyncs, addToggleRow(edSec, 4, "Line Numbers Gutter", "Display synchronized line numbers alongside the editor.", "LineNumbers"))
	table.insert(self._settingSyncs, addStepperRow(edSec, 5, "Editor Font Size", "Monospace code text size inside the editor.", "FontSize", 10, 18, 1, "px"))

	local saveSec = makeSection(2, "Auto-Save & Persistence", "Active storage backend: " .. self.Store:GetBackendName())
	table.insert(self._settingSyncs, addToggleRow(saveSec, 3, "Auto-Save", "Automatically persist modified scripts after you stop typing.", "AutoSave"))
	table.insert(self._settingSyncs, addStepperRow(saveSec, 4, "Auto-Save Interval", "Debounce wait time before auto-saving changes.", "AutoSaveInterval", 1, 30, 1, "s"))

	local dataSec = makeSection(3, "Workspace Backup & Data", "Export, import, or reset your complete Lunor Hub workspace.")
	local btnRow = create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
	}, dataSec)
	hlist(btnRow, 8)
	makePill(btnRow, {
		Order = 1,
		Width = 148,
		Height = 32,
		Text = "Export Workspace",
		RightIcon = "download",
		RightPad = 24,
		OnClick = function()
			self.modals.exportData("LunorHub_Workspace.json", self.Store:ExportWorkspace())
		end,
	})
	makePill(btnRow, {
		Order = 2,
		Width = 148,
		Height = 32,
		Text = "Import Workspace",
		RightIcon = "upload",
		RightPad = 24,
		OnClick = function()
			self.modals.importData()
		end,
	})
	makePill(btnRow, {
		Order = 3,
		Width = 122,
		Height = 32,
		Text = "Save All Now",
		Bg = C.blueTint,
		HoverBg = C.blue,
		Border = C.blue,
		Align = Enum.TextXAlignment.Center,
		LeftPad = 0,
		RightPad = 0,
		OnClick = function()
			local n = self.Store:SaveAll()
			self:Notify({ Title = "Saved", Content = string.format("%d file(s) saved.", n), Type = "success", Duration = 2 })
		end,
	})
	makePill(btnRow, {
		Order = 4,
		Width = 128,
		Height = 32,
		Text = "Reset Defaults",
		Bg = C.redTint,
		HoverBg = C.red,
		Border = C.red,
		TextColor = C.red,
		Align = Enum.TextXAlignment.Center,
		LeftPad = 0,
		RightPad = 0,
		OnClick = function()
			self.Store:ResetDefaults()
			self:Notify({ Title = "Workspace Reset", Content = "Restored default Lunor Hub projects.", Type = "warning", Duration = 3 })
		end,
	})
end

-- ============================================================================
-- PAGE 7: SUPPORT & DOCUMENTATION
-- ============================================================================
function Dashboard:_buildSupportPage()
	local page = create("Frame", {
		Name = "Page_support",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.support = page

	local card = Util.card(page, {
		Size = UDim2.fromScale(1, 1),
	}, Theme.Radius.Card)
	padding(card, 22, 24, 22, 24)
	list(card, 14)

	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 24),
		Text = "Lunor Hub — Reference & Support",
		TextSize = 16,
		Font = F.Bold,
		TextColor3 = C.text,
	}, card)

	local items = {
		{ title = "Toggle Visibility", desc = "Press RightShift (or your configured ToggleKey) at any time to show or hide Lunor Hub." },
		{ title = "File Naming Conventions", desc = "Use .client.lua for LocalScripts, .server.lua for ServerScripts, .lua for ModuleScripts, and .json for configs." },
		{ title = "Nested Folders", desc = "Create nested folders inside any project from the Dashboard workspace bar or the Script Library explorer." },
		{ title = "Persistent Storage", desc = "Current backend: " .. self.Store:GetBackendName() .. ". Supports custom adapters, plugin settings, file-system hooks, session attributes, and JSON export/import." },
		{ title = "Standalone Bundle URL", desc = "https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua" },
		{ title = "Classic Library API", desc = "Full backwards compatibility preserved for Library:CreateWindow, AddNav, AddGroup, AddTab, AddSection, and all controls." },
	}
	for i, info in items do
		local row = create("Frame", {
			LayoutOrder = i + 1,
			Size = UDim2.new(1, 0, 0, 58),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, card)
		corner(row, 12)
		stroke(row, C.borderSubtle, 1, 0)
		padding(row, 10, 16, 10, 16)
		label({
			Size = UDim2.new(1, 0, 0, 17),
			Text = info.title,
			TextSize = 12,
			Font = F.Bold,
			TextColor3 = C.text,
		}, row)
		label({
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, 16),
			Text = info.desc,
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
	end
end

-- ============================================================================
-- PUBLIC CONTROLLER API
-- ============================================================================
function Dashboard:Navigate(pageId)
	if not self.pages[pageId] then
		return false
	end
	self:_closePopovers()
	self.activePage = pageId
	for id, frame in self.pages do
		frame.Visible = (id == pageId)
	end
	for _, entry in self.navButtons do
		self:_styleNavButton(entry)
	end

	local titles = {
		dashboard = nil,
		library = "Script Library",
		projects = "Projects",
		templates = "Templates",
		analytics = "Analytics",
		settings = "Settings",
		support = "Support",
	}
	local sub = titles[pageId]
	if sub then
		self.HeaderTitle.Text = string.format(
			'%s  <font color="#555555">/</font>  <font color="#858585" size="14">%s</font>',
			Util.escape(self.Greeting),
			Util.escape(sub)
		)
	else
		self.HeaderTitle.Text = Util.escape(self.Greeting)
	end

	self:Refresh()
	self.NavChanged:Fire(pageId)
	return true
end

function Dashboard:OpenFile(projectId, fileId)
	local ok = self.Editor:OpenFile(projectId, fileId)
	if ok then
		self:Navigate("library")
	end
	return ok
end

function Dashboard:Refresh()
	self:_refreshDashboardStats()
	self:_refreshRecentProjects()
	self:_refreshWorkspaceCards()
	if self.activePage == "library" then
		self.Editor:Refresh()
	elseif self.activePage == "projects" then
		self:_refreshProjectsPage()
	elseif self.activePage == "templates" then
		self:_refreshTemplatesPage()
	elseif self.activePage == "analytics" then
		self:_refreshAnalyticsPage()
	elseif self.activePage == "settings" and self._settingSyncs then
		for _, sync in self._settingSyncs do
			sync(false)
		end
	end
end

function Dashboard:Notify(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	self.notifyCounter = self.notifyCounter + 1
	local duration = cfg.Duration or 3.5
	local tone = C.blue
	if cfg.Type == "error" then
		tone = C.red
	elseif cfg.Type == "success" then
		tone = C.green
	elseif cfg.Type == "warning" then
		tone = C.yellow
	end

	table.insert(self.notifications, 1, {
		Title = cfg.Title or "Notification",
		Content = cfg.Content or "",
		Type = cfg.Type or "info",
		Timestamp = Util.now(),
	})
	while #self.notifications > 25 do
		table.remove(self.notifications)
	end
	if self._openPopover ~= "notifications" then
		self.unreadCount = self.unreadCount + 1
		self.UnreadDot.Visible = true
	else
		self:_rebuildNotifPopover()
	end

	local wrapper = create("Frame", {
		Name = "Toast",
		LayoutOrder = self.notifyCounter,
		Size = UDim2.fromOffset(290, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 91,
	}, self.NotifyHolder)

	local card = create("Frame", {
		Name = "Card",
		Position = UDim2.fromOffset(320, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 92,
	}, wrapper)
	corner(card, 12)
	stroke(card, C.borderFocus, 1, 0)
	padding(card, 11, 14, 13, 14)
	list(card, 3)

	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Title or "Notification",
		TextSize = 12,
		Font = F.Bold,
		TextColor3 = C.text,
		TextWrapped = true,
		ZIndex = 93,
	}, card)

	if cfg.Content and cfg.Content ~= "" then
		label({
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = cfg.Content,
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextWrapped = true,
			ZIndex = 93,
		}, card)
	end

	local bar = create("Frame", {
		Name = "Progress",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = tone,
		BorderSizePixel = 0,
		ZIndex = 94,
	}, card)

	local closed = false
	local toast = {}
	function toast:Close()
		if closed then
			return
		end
		closed = true
		local t = tween(card, T.Fast, { Position = UDim2.fromOffset(320, 0) })
		t.Completed:Once(function()
			wrapper:Destroy()
		end)
	end

	local hit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 95,
	}, card)
	hit.MouseButton1Click:Connect(function()
		toast:Close()
	end)

	tween(card, T.Slow, { Position = UDim2.fromOffset(0, 0) })
	if duration > 0 then
		tween(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
		task.delay(duration, function()
			toast:Close()
		end)
	else
		bar.Visible = false
	end
	return toast
end

function Dashboard:SetVisible(visible)
	self.Gui.Enabled = visible == true
end

function Dashboard:Toggle()
	self:SetVisible(not self.Gui.Enabled)
end

function Dashboard:Destroy()
	self.maid:Destroy()
	self.Gui:Destroy()
end

return Dashboard
end)

-- ============================================================================
-- [11/11] Module: Library (source: Library.lua)
-- ============================================================================
__register("Library", function(script, require)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Theme = require(script.Theme)
local Util = require(script.Util)
local Icons = require(script.Icons)
local Elements = require(script.Elements)
local Highlighter = require(script.Highlighter)
local Templates = require(script.Templates)
local Storage = require(script.Storage)
local Charts = require(script.Charts)
local Dashboard = require(script.Dashboard)

local C = Theme.Colors
local T = Theme.Tween
local S = Theme.Sizes

local create, tween, label = Util.create, Util.tween, Util.label

local Library = {}
Library.Icons = Icons
Library.Theme = Theme
Library.Highlighter = Highlighter
Library.Templates = Templates
Library.Storage = Storage
Library.Charts = Charts
Library.Dashboard = Dashboard
Library.Version = "2.0.0"

function Library:CreateHub(config)
	return Dashboard.new(config or {})
end

Library.CreateLunorHub = Library.CreateHub

local Window = {}
Window.__index = Window

local Nav = {}
Nav.__index = Nav

local Group = {}
Group.__index = Group

local Tab = {}
Tab.__index = Tab

local Section = {}
Section.__index = Section

local function setShown(group, shown, slide)
	if group:GetAttribute("Shown") == shown then
		return
	end
	group:SetAttribute("Shown", shown)
	if shown then
		group.Visible = true
		group.Position = UDim2.fromOffset(0, slide or 0)
		tween(group, T.Slow, { GroupTransparency = 0, Position = UDim2.new() })
	else
		local t = tween(group, T.Fast, { GroupTransparency = 1 })
		t.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and group.Parent and group:GetAttribute("Shown") == false then
				group.Visible = false
			end
		end)
	end
end

local function createFadeGroup(parent, name)
	local group = create("CanvasGroup", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
		BorderSizePixel = 0,
	}, parent)
	group:SetAttribute("Shown", false)
	return group
end

local function createScroller(parent, padding)
	local scroller = create("ScrollingFrame", {
		Name = "Scroller",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	}, parent)
	Util.padding(scroller, padding[1], padding[2], padding[3], padding[4])
	return scroller
end

function Library:CreateWindow(config)
	return Window.new(config or {})
end

function Window.new(config)
	local self = setmetatable({}, Window)
	self.Title = config.Title or "Window"
	self.Size = config.Size or Vector2.new(920, 620)
	self.maid = Util.Maid.new()
	self.Hover = Util.newHover()
	self.TabChanged = Util.Signal.new()
	self.NavChanged = Util.Signal.new()
	self.Flags = {}
	self.navs = {}
	self.navsById = {}
	self.tabsById = {}
	self.tabCounter = 0
	self.notifyCounter = 0
	self.activeNav = nil

	local parent = config.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local name = config.Name or "UILibrary"
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end

	self.Gui = create("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 10,
	}, parent)

	local container = create("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		BackgroundColor3 = C.window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	Util.corner(container, Theme.Radius.Window)
	Util.stroke(container, C.border, 1)
	self.Container = container

	local uiScale = create("UIScale", { Scale = 1 }, container)
	local function updateScale()
		local viewport = Workspace.CurrentCamera.ViewportSize
		local scale = math.min((viewport.X - 24) / self.Size.X, (viewport.Y - 24) / self.Size.Y, 1.35)
		uiScale.Scale = math.max(scale, 0.3)
	end
	updateScale()
	self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	self.UIScale = uiScale

	self.NotifyHolder = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.new(0, 280, 1, -32),
		BackgroundTransparency = 1,
		ZIndex = 20,
	}, self.Gui)
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, self.NotifyHolder)
	local notifyScale = create("UIScale", { Scale = 1 }, self.NotifyHolder)
	local function updateNotifyScale()
		local viewport = Workspace.CurrentCamera.ViewportSize
		notifyScale.Scale = math.clamp((viewport.X - 16) / 312, 0.6, 1)
	end
	updateNotifyScale()
	self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateNotifyScale))

	local navBar = create("Frame", {
		Name = "NavigationBar",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(0, S.Nav, 1, -24),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
	}, container)
	Util.corner(navBar, Theme.Radius.Sidebar)
	Util.stroke(navBar, C.borderSubtle, 1)

	local logo = create("Frame", {
		Name = "Logo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
	}, navBar)
	Util.corner(logo, 999)
	Icons.create(logo, config.Logo or "lunor", 24, C.pureWhite)

	self.NavList = create("Frame", {
		Name = "NavList",
		Position = UDim2.new(0, 0, 0, 86),
		Size = UDim2.new(1, 0, 1, -188),
		BackgroundTransparency = 1,
	}, navBar)
	local navLayout = Util.list(self.NavList, 10)
	navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	self.BottomNavList = create("Frame", {
		Name = "BottomNavList",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 96),
		BackgroundTransparency = 1,
	}, navBar)
	local bottomLayout = Util.list(self.BottomNavList, 10)
	bottomLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	bottomLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

	self.SidebarHolder = create("Frame", {
		Name = "SidebarHolder",
		Position = UDim2.new(0, S.Nav + 20, 0, 0),
		Size = UDim2.new(0, S.Sidebar, 1, 0),
		BackgroundTransparency = 1,
	}, container)

	local contentOffset = S.Nav + S.Sidebar + 24
	local content = create("Frame", {
		Name = "Content",
		Position = UDim2.new(0, contentOffset, 0, 12),
		Size = UDim2.new(1, -(contentOffset + 12), 1, -24),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, container)
	Util.corner(content, Theme.Radius.Card)
	Util.stroke(content, C.border, 1)
	self.ContentFrame = content

	self.Breadcrumb = label({
		Name = "Breadcrumb",
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -48, 0, S.Topbar),
		Text = "",
		TextSize = 13,
		RichText = true,
		TextColor3 = C.secondary,
	}, content)

	create("Frame", {
		Name = "TopbarDivider",
		Position = UDim2.new(0, 0, 0, S.Topbar),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, content)

	self.PageHolder = create("Frame", {
		Name = "PageHolder",
		Position = UDim2.new(0, 0, 0, S.Topbar + 1),
		Size = UDim2.new(1, 0, 1, -(S.Topbar + 1)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, content)

	if config.Draggable ~= false then
		local dragBar = create("TextButton", {
			Name = "DragBar",
			Size = UDim2.new(1, 0, 0, S.Topbar),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, content)
		local dragging = false
		local startPoint = Vector2.zero
		local startPosition = container.Position

		dragBar.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = true
				startPoint = Vector2.new(input.Position.X, input.Position.Y)
				startPosition = container.Position
			end
		end)

		self.maid:Give(UserInputService.InputChanged:Connect(function(input)
			if
				dragging
				and (
					input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch
				)
			then
				local delta = (Vector2.new(input.Position.X, input.Position.Y) - startPoint) / uiScale.Scale
				container.Position = UDim2.new(
					startPosition.X.Scale,
					startPosition.X.Offset + delta.X,
					startPosition.Y.Scale,
					startPosition.Y.Offset + delta.Y
				)
			end
		end))

		self.maid:Give(UserInputService.InputEnded:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = false
			end
		end))
	end

	self.maid:Give(UserInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.MouseWheel
		then
			self.Hover:Refresh()
		end
	end))

	if config.ToggleKey then
		self.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == config.ToggleKey then
				self:Toggle()
			end
		end))
	end

	self:_updateBreadcrumb()
	return self
end

function Window:_updateBreadcrumb()
	local nav = self.activeNav
	local tab = nav and nav.activeTab
	local root = string.format('<font color="#%s">%s</font>', C.secondary:ToHex(), Util.escape(self.Title))
	if tab then
		self.Breadcrumb.Text = string.format(
			'%s  <font color="#%s">/</font>  <font color="#%s">%s</font>',
			root,
			C.muted:ToHex(),
			C.text:ToHex(),
			Util.escape(tab.Name)
		)
	else
		self.Breadcrumb.Text = root
	end
end

function Window:_activate(nav, tab)
	local changedNav = nav ~= self.activeNav
	if changedNav then
		local old = self.activeNav
		if old then
			setShown(old.Sidebar, false)
			if old.activeTab and old.activeTab.Page.Parent then
				setShown(old.activeTab.Page, false)
			end
		end
		self.activeNav = nav
		setShown(nav.Sidebar, true, 0)
		for _, other in self.navs do
			other:_applyState()
		end
		self.NavChanged:Fire(nav.Id)
	end

	local target = tab or nav.activeTab or nav:_firstTab()
	local previous = nav.activeTab
	if target ~= previous then
		if previous and not changedNav and previous.Page.Parent then
			setShown(previous.Page, false)
		end
		nav.activeTab = target
		if previous then
			previous:_applyState()
		end
		if target then
			target:_applyState()
			self.TabChanged:Fire(target.Id)
		end
	end

	if target then
		setShown(target.Page, true, 10)
	end

	self:_updateBreadcrumb()
	task.defer(function()
		self.Hover:Refresh()
	end)
end

function Window:AddNav(cfg)
	cfg = type(cfg) == "string" and { Id = cfg } or cfg or {}
	local id = cfg.Id or ("nav_" .. (#self.navs + 1))
	local nav = setmetatable({
		Window = self,
		Id = id,
		Title = cfg.Title or id,
		groups = {},
		activeTab = nil,
		hovered = false,
	}, Nav)

	local navHost = cfg.Bottom and self.BottomNavList or self.NavList
	local wrapper = create("Frame", {
		Name = id,
		LayoutOrder = #self.navs + 1,
		Size = UDim2.fromOffset(42, 42),
		BackgroundTransparency = 1,
	}, navHost)

	local button = create("TextButton", {
		Name = "Button",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.navInactive,
		BackgroundTransparency = 0,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, wrapper)
	Util.corner(button, 999)
	nav.ButtonStroke = Util.stroke(button, C.borderSubtle, 1, 0.4)
	local press = create("UIScale", { Scale = 1 }, button)

	nav.Wrapper = wrapper
	nav.Button = button
	nav.Icon = Icons.create(button, cfg.Icon or "dot", 18, C.secondary)

	nav.BadgeFrame = create("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -2, 0, 4),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Visible = cfg.Badge ~= nil,
		ZIndex = 3,
	}, wrapper)
	Util.corner(nav.BadgeFrame, 9)
	nav.BadgeLabel = label({
		Size = UDim2.fromScale(1, 1),
		Text = cfg.Badge and tostring(cfg.Badge) or "",
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.black,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, nav.BadgeFrame)

	nav.Sidebar = createFadeGroup(self.SidebarHolder, id)
	label({
		Name = "Title",
		Position = UDim2.fromOffset(22, 24),
		Size = UDim2.new(1, -44, 0, 24),
		Text = nav.Title,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
	}, nav.Sidebar)

	local scrollerHolder = create("Frame", {
		Name = "ScrollerHolder",
		Position = UDim2.fromOffset(0, 66),
		Size = UDim2.new(1, 0, 1, -66),
		BackgroundTransparency = 1,
	}, nav.Sidebar)
	nav.Scroller = createScroller(scrollerHolder, { 0, 12, 16, 12 })
	Util.list(nav.Scroller, 2)
	self.maid:Give(nav.Scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		self.Hover:Refresh()
	end))

	self.maid:Give(self.Hover:Register(wrapper, navHost, function(hovered)
		nav.hovered = hovered
		nav:_applyState()
	end, nil))

	button.MouseButton1Click:Connect(function()
		self:_activate(nav)
	end)
	button.MouseButton1Down:Connect(function()
		tween(press, T.Press, { Scale = 0.9 })
	end)
	button.MouseButton1Up:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
	end)
	button.MouseLeave:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
	end)

	table.insert(self.navs, nav)
	self.navsById[id] = nav
	nav:_applyState(true)

	if not self.activeNav or cfg.Default then
		self:_activate(nav)
	end

	return nav
end

function Window:SelectNav(id)
	local nav = type(id) == "table" and id or self.navsById[id]
	if nav then
		self:_activate(nav)
	end
end

function Window:SelectTab(id)
	local tab = type(id) == "table" and id or self.tabsById[id]
	if tab then
		self:_activate(tab.Nav, tab)
	end
end

function Window:GetTab(id)
	return self.tabsById[id]
end

function Window:Notify(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	self.notifyCounter = self.notifyCounter + 1
	local duration = cfg.Duration or 4
	local tone = C.accent
	if cfg.Type == "error" then
		tone = C.danger
	elseif cfg.Type == "success" then
		tone = C.success
	end

	local wrapper = create("Frame", {
		Name = "Toast",
		LayoutOrder = self.notifyCounter,
		Size = UDim2.fromOffset(280, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, self.NotifyHolder)

	local card = create("Frame", {
		Name = "Card",
		Position = UDim2.fromOffset(320, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, wrapper)
	Util.corner(card, 10)
	Util.stroke(card, C.border, 1)
	Util.padding(card, 12, 14, 14, 14)
	Util.list(card, 3)

	label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Title or "Notification",
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, card)

	if cfg.Content and cfg.Content ~= "" then
		label({
			Name = "Content",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = cfg.Content,
			TextSize = 12,
			TextColor3 = C.secondary,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, card)
	end

	local bar = create("Frame", {
		Name = "Progress",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = tone,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, card)

	local closed = false
	local toast = {}

	function toast:Close()
		if closed then
			return
		end
		closed = true
		local t = tween(card, T.Fast, { Position = UDim2.fromOffset(320, 0) })
		t.Completed:Once(function()
			wrapper:Destroy()
		end)
	end

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 3,
	}, card)
	hit.MouseButton1Click:Connect(function()
		toast:Close()
	end)

	tween(card, T.Slow, { Position = UDim2.fromOffset(0, 0) })

	if duration > 0 then
		tween(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
		task.delay(duration, function()
			toast:Close()
		end)
	else
		bar.Visible = false
	end

	return toast
end

function Window:GetConfig()
	local data = {}
	for flag, object in self.Flags do
		local value = object:GetValue()
		if typeof(value) == "EnumItem" then
			value = value.Name
		end
		data[flag] = value
	end
	return data
end

function Window:SetConfig(data)
	for flag, value in data do
		local object = self.Flags[flag]
		if object then
			pcall(object.SetValue, object, value, false)
		end
	end
end

function Window:SaveConfig()
	return HttpService:JSONEncode(self:GetConfig())
end

function Window:LoadConfig(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if ok and type(data) == "table" then
		self:SetConfig(data)
		return true
	end
	return false
end

function Window:SetVisible(visible)
	self.Gui.Enabled = visible
	if visible then
		task.defer(function()
			self.Hover:Refresh()
		end)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Gui.Enabled)
end

function Window:Destroy()
	self.maid:Destroy()
	self.Gui:Destroy()
end

function Nav:_applyState(instant)
	local info = not instant and T.Fast or nil
	local active = self.Window.activeNav == self
	tween(self.Button, info, {
		BackgroundColor3 = active and C.navActive or (self.hovered and C.cardHover or C.navInactive),
		BackgroundTransparency = 0,
	})
	if self.ButtonStroke then
		tween(self.ButtonStroke, info, {
			Color = active and C.navActiveBorder or C.borderSubtle,
			Transparency = active and 0.15 or 0.4,
		})
	end
	self.Icon.setColor(active and C.pureWhite or (self.hovered and C.text or C.secondary), info)
end

function Nav:_firstTab()
	for _, group in self.groups do
		if group.tabs[1] then
			return group.tabs[1]
		end
	end
	return nil
end

function Nav:SetBadge(value)
	self.BadgeFrame.Visible = value ~= nil
	self.BadgeLabel.Text = value ~= nil and tostring(value) or ""
end

function Nav:AddGroup(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	local window = self.Window
	local group = setmetatable({
		Window = window,
		Nav = self,
		Title = cfg.Title,
		Editable = cfg.Editable == true,
		Addable = cfg.Addable == true,
		AddLabel = cfg.AddLabel or "Add",
		OnAdd = cfg.OnAdd,
		Collapsed = cfg.Collapsed == true,
		tabs = {},
	}, Group)

	local holder = create("Frame", {
		Name = cfg.Title or "Group",
		LayoutOrder = #self.groups + 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, self.Scroller)
	Util.list(holder, 2)
	group.Holder = holder

	group.Items = create("Frame", {
		Name = "Items",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = not group.Collapsed,
	}, holder)
	Util.list(group.Items, 2)

	if group.Title then
		local header = create("Frame", {
			Name = "Header",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
		}, holder)
		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, header)
		local arrow = Icons.create(header, "chevdown", 12, C.muted, UDim2.new(0, 20, 0.5, 0))
		arrow.holder.Rotation = group.Collapsed and -90 or 0
		local title = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 36, 0.5, 0),
			Size = UDim2.new(1, -48, 1, 0),
			Text = group.Title,
			TextSize = 12,
			Font = Enum.Font.Gotham,
			TextColor3 = C.muted,
		}, header)

		window.maid:Give(window.Hover:Register(header, self.Scroller, function(hovered)
			tween(title, T.Fast, { TextColor3 = hovered and C.secondary or C.muted })
			arrow.setColor(hovered and C.secondary or C.muted, T.Fast)
		end, nil))

		hit.MouseButton1Click:Connect(function()
			group.Collapsed = not group.Collapsed
			group.Items.Visible = not group.Collapsed
			tween(arrow.holder, T.Slow, { Rotation = group.Collapsed and -90 or 0 })
			task.defer(function()
				window.Hover:Refresh()
			end)
		end)
	end

	if group.Addable then
		local frame = create("Frame", {
			Name = "AddRow",
			LayoutOrder = 100000,
			Size = UDim2.new(1, 0, 0, S.Row),
			BackgroundColor3 = C.hover,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, group.Items)
		Util.corner(frame, 9)
		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, frame)
		local icon = Icons.create(frame, "plus", 16, C.muted, UDim2.new(0, 22, 0.5, 0))
		local name = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 42, 0.5, 0),
			Size = UDim2.new(1, -56, 1, 0),
			Text = group.AddLabel,
			TextSize = 13,
			TextColor3 = C.muted,
		}, frame)

		window.maid:Give(window.Hover:Register(frame, self.Scroller, function(hovered)
			tween(frame, T.Fast, { BackgroundTransparency = hovered and 0 or 1 })
			icon.setColor(hovered and C.secondary or C.muted, T.Fast)
			tween(name, T.Fast, { TextColor3 = hovered and C.secondary or C.muted })
		end, nil))

		hit.MouseButton1Click:Connect(function()
			if group.OnAdd then
				task.spawn(group.OnAdd, group)
			else
				local tab = group:AddTab({ Name = (group.Title or "Tab") .. " " .. (#group.tabs + 1) })
				tab:Select()
			end
		end)
	end

	table.insert(self.groups, group)
	return group
end

function Nav:AddTab(cfg)
	if not self.defaultGroup then
		self.defaultGroup = self:AddGroup({})
	end
	return self.defaultGroup:AddTab(cfg)
end

function Group:_reindex()
	for index, tab in self.tabs do
		tab.Row.LayoutOrder = index
	end
end

function Group:AddTab(cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or cfg or {}
	local window, nav = self.Window, self.Nav
	window.tabCounter = window.tabCounter + 1

	local id = cfg.Id or ("tab_" .. window.tabCounter)
	if window.tabsById[id] then
		warn("Duplicate tab id: " .. id)
		id = id .. "_" .. window.tabCounter
	end

	local tab = setmetatable({
		Window = window,
		Nav = nav,
		Group = self,
		Id = id,
		Name = cfg.Name or id,
		IconKey = cfg.Icon or "dot",
		Count = cfg.Count,
		Locked = cfg.Locked == true,
		hovered = false,
		sectionCounter = 0,
		maid = Util.Maid.new(),
		Destroyed = Util.Signal.new(),
	}, Tab)

	local row = create("Frame", {
		Name = id,
		LayoutOrder = #self.tabs + 1,
		Size = UDim2.new(1, 0, 0, S.Row),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, self.Items)
	Util.corner(row, 9)
	tab.Row = row
	tab.RowStroke = Util.stroke(row, C.border, 1, 1)

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 1,
	}, row)

	tab.RowIcon = Icons.create(row, tab.IconKey, 18, C.secondary, UDim2.new(0, 22, 0.5, 0))

	tab.RowName = label({
		Name = "Name",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 42, 0.5, 0),
		Size = UDim2.new(1, -112, 1, 0),
		Text = tab.Name,
		TextSize = 13,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)

	tab.RowCount = label({
		Name = "Count",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(40, 20),
		Text = tab.Count ~= nil and tostring(tab.Count) or "",
		TextSize = 12,
		Font = Enum.Font.Code,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)

	if self.Editable and not tab.Locked then
		local actions = create("Frame", {
			Name = "Actions",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(72, 22),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 4,
		}, row)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}, actions)
		tab.Actions = actions

		local function actionButton(iconKey, order, hoverColor, callback)
			local button = create("TextButton", {
				LayoutOrder = order,
				Size = UDim2.fromOffset(22, 22),
				BackgroundColor3 = C.selected,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 5,
			}, actions)
			Util.corner(button, 6)
			local icon = Icons.create(button, iconKey, 14, C.secondary)
			button.MouseEnter:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 0 })
				icon.setColor(hoverColor, T.Fast)
			end)
			button.MouseLeave:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 1 })
				icon.setColor(C.secondary, T.Fast)
			end)
			button.MouseButton1Click:Connect(callback)
		end

		actionButton("chevup", 1, C.text, function()
			tab:Move(-1)
		end)
		actionButton("chevdown", 2, C.text, function()
			tab:Move(1)
		end)
		actionButton("close", 3, C.danger, function()
			tab:Destroy()
		end)
	end

	tab.Page = createFadeGroup(window.PageHolder, id)
	tab.Scroller = createScroller(tab.Page, { 24, 24, 24, 24 })
	Util.list(tab.Scroller, 14)

	local header = create("Frame", {
		Name = "Header",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, tab.Scroller)
	Util.list(header, 4)
	tab.PageTitle = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 34),
		Text = cfg.Title or tab.Name,
		TextSize = 26,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, header)
	tab.PageDescription = label({
		Name = "Description",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Description or "",
		TextSize = 13,
		TextColor3 = C.secondary,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = cfg.Description ~= nil and cfg.Description ~= "",
	}, header)

	tab.maid:Give(row)
	tab.maid:Give(tab.Page)
	tab.maid:Give(window.Hover:Register(row, nav.Scroller, function(hovered)
		tab.hovered = hovered
		tab:_applyState()
	end, function()
		return nav.activeTab == tab
	end))
	tab.maid:Give(tab.Destroyed)

	hit.MouseButton1Click:Connect(function()
		tab:Select()
	end)

	table.insert(self.tabs, tab)
	window.tabsById[id] = tab
	tab:_applyState(true)

	if not nav.activeTab or cfg.Default then
		if window.activeNav == nav then
			window:_activate(nav, tab)
		else
			local previous = nav.activeTab
			nav.activeTab = tab
			if previous then
				previous:_applyState()
			end
			tab:_applyState(true)
		end
	end

	return tab
end

function Tab:_applyState(instant)
	local info = not instant and T.Fast or nil
	local active = self.Nav.activeTab == self
	local lit = active or self.hovered
	local showActions = self.Actions ~= nil and self.hovered
	local tone = active and C.text or (self.hovered and C.textSoft or C.secondary)
	tween(self.Row, info, {
		BackgroundColor3 = active and C.card or C.hover,
		BackgroundTransparency = lit and 0 or 1,
	})
	tween(self.RowStroke, info, { Transparency = active and 0 or 1 })
	self.RowIcon.setColor(tone, info)
	tween(self.RowName, info, { TextColor3 = tone })
	if self.Actions then
		self.Actions.Visible = showActions
	end
	self.RowCount.Visible = self.Count ~= nil and not showActions
end

function Tab:Select()
	self.Window:_activate(self.Nav, self)
end

function Tab:Move(delta)
	local tabs = self.Group.tabs
	local index = table.find(tabs, self)
	local target = index and index + delta
	if not target or target < 1 or target > #tabs then
		return
	end
	tabs[index], tabs[target] = tabs[target], tabs[index]
	self.Group:_reindex()
	task.defer(function()
		self.Window.Hover:Refresh()
	end)
end

function Tab:SetName(name)
	self.Name = name
	self.RowName.Text = name
	self.PageTitle.Text = name
	self.Window:_updateBreadcrumb()
end

function Tab:SetCount(count)
	self.Count = count
	self.RowCount.Text = count ~= nil and tostring(count) or ""
	self:_applyState(true)
end

function Tab:SetDescription(text)
	self.PageDescription.Text = text or ""
	self.PageDescription.Visible = text ~= nil and text ~= ""
end

function Tab:Destroy()
	if self.destroyed then
		return
	end
	self.destroyed = true
	local window, nav, group = self.Window, self.Nav, self.Group

	local index = table.find(group.tabs, self)
	if index then
		table.remove(group.tabs, index)
	end
	window.tabsById[self.Id] = nil
	group:_reindex()

	local wasActive = nav.activeTab == self
	if wasActive then
		nav.activeTab = nil
	end

	self.Destroyed:Fire()
	self.maid:Destroy()

	if wasActive then
		if window.activeNav == nav then
			window:_activate(nav, nil)
		else
			nav.activeTab = nav:_firstTab()
		end
	end
end

function Tab:AddSection(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	self.sectionCounter = self.sectionCounter + 1

	local card = create("Frame", {
		Name = "Section",
		LayoutOrder = self.sectionCounter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, self.Scroller)
	Util.corner(card, 14)
	Util.stroke(card, C.border, 1)
	Util.padding(card, 8, 8, 8, 8)
	Util.list(card, 2)

	local section = setmetatable({
		Window = self.Window,
		Tab = self,
		Region = self.Scroller,
		Card = card,
		counter = 0,
		maid = Util.Maid.new(),
	}, Section)

	if cfg.Title then
		local title = label({
			Name = "Title",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 28),
			Text = cfg.Title,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.text,
		}, card)
		Util.padding(title, 0, 0, 0, 6)
		section.TitleLabel = title
	end

	section.Body = create("Frame", {
		Name = "Body",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, card)
	Util.list(section.Body, 2)

	self.maid:Give(section)
	return section
end

function Section:AddButton(cfg)
	return Elements.Button(self, cfg)
end

function Section:AddToggle(cfg)
	return Elements.Toggle(self, cfg)
end

function Section:AddLabel(cfg)
	return Elements.Label(self, cfg)
end

function Section:AddSlider(cfg)
	return Elements.Slider(self, cfg)
end

function Section:AddDropdown(cfg)
	return Elements.Dropdown(self, cfg)
end

function Section:AddInput(cfg)
	return Elements.Input(self, cfg)
end

function Section:AddKeybind(cfg)
	return Elements.Keybind(self, cfg)
end

function Section:SetTitle(text)
	if self.TitleLabel then
		self.TitleLabel.Text = text
	end
end

function Section:Destroy()
	self.maid:Destroy()
	self.Card:Destroy()
end

return Library
end)

-- Entry point: resolve and return the Library module API
return __require(__nodes["Library"])
