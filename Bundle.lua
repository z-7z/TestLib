--[[
	TestLib — Open-Source Roblox UI Library (Standalone Bundle)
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
		├── Charts (Charts.lua)
		├── TabsBar (TabsBar.lua)
		├── Elements (Elements.lua)
		├── Widgets (Widgets.lua)
		└── Streak (Streak.lua)

	Topological module order:
		1. Theme (Theme.lua) [sha256:357540d016ce] — deps: none
		2. Util (Util.lua) [sha256:eb9459290964] — deps: Theme
		3. Icons (Icons.lua) [sha256:6c82e9a003b1] — deps: Util
		4. TabsBar (TabsBar.lua) [sha256:e9ee1b9c4e46] — deps: Theme, Util, Icons
		5. Elements (Elements.lua) [sha256:da293d24670b] — deps: Util, Theme, Icons
		6. Charts (Charts.lua) [sha256:a7d4148eff68] — deps: Theme, Util
		7. Widgets (Widgets.lua) [sha256:5066be7efa72] — deps: Theme, Util, Icons, Charts
		8. Streak (Streak.lua) [sha256:559e2d21345f] — deps: Theme, Util
		9. Library (Library.lua) [sha256:656652331e82] — deps: Theme, Util, Icons, TabsBar, Elements, Charts, Widgets, Streak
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
	__createNode("Library.Charts", "Charts", "Library")
	__createNode("Library.TabsBar", "TabsBar", "Library")
	__createNode("Library.Elements", "Elements", "Library")
	__createNode("Library.Widgets", "Widgets", "Library")
	__createNode("Library.Streak", "Streak", "Library")
end

-- ============================================================================
-- [1/9] Module: Library.Theme (source: Theme.lua)
-- ============================================================================
__register("Library.Theme", function(script, require)
local Theme = {}

Theme.Colors = {
	-- Pure neutral OLED carbon & monochrome glass palette (zero navy/purple surface cast)
	mainBackground = Color3.fromHex("#040404"),
	window = Color3.fromHex("#080808"),
	background = Color3.fromHex("#080808"),
	sidebar = Color3.fromHex("#0C0C0C"),
	sidebarSecondary = Color3.fromHex("#0A0A0A"),
	panel = Color3.fromHex("#080808"),
	card = Color3.fromHex("#111111"),
	cardSecondary = Color3.fromHex("#161616"),
	cardHover = Color3.fromHex("#1C1C1C"),
	cardGlass = Color3.fromHex("#202020"),
	selected = Color3.fromHex("#242424"),
	hover = Color3.fromHex("#171717"),
	navActive = Color3.fromHex("#202020"),
	navActiveBorder = Color3.fromHex("#3A3A3A"),
	navInactive = Color3.fromHex("#121212"),
	border = Color3.fromHex("#222222"),
	borderSubtle = Color3.fromHex("#191919"),
	borderFocus = Color3.fromHex("#3A3A3A"),

	-- Typography (true crisp neutral greys)
	text = Color3.fromHex("#F5F5F5"),
	textSoft = Color3.fromHex("#D0D0D0"),
	secondary = Color3.fromHex("#8A8A8A"),
	muted = Color3.fromHex("#565656"),

	-- Signature Electric Violet & Aurora Glow accents (used for highlights & photo bento charts)
	accent = Color3.fromHex("#8B5CF6"),
	accentBright = Color3.fromHex("#A855F7"),
	accentLight = Color3.fromHex("#C084FC"),
	accentDeep = Color3.fromHex("#5B21B6"),
	accentTrack = Color3.fromHex("#1E1E1E"),
	accentPillBg = Color3.fromHex("#1D1629"),
	violet = Color3.fromHex("#8B5CF6"),
	violetPillBg = Color3.fromHex("#1D1629"),
	magenta = Color3.fromHex("#D85AD1"),
	pink = Color3.fromHex("#EC5CD8"),
	pinkPillBg = Color3.fromHex("#2B162A"),
	peach = Color3.fromHex("#F7B6A2"),
	blush = Color3.fromHex("#FFE1D4"),

	-- Semantic tones (backwards compatible)
	blue = Color3.fromHex("#3478F6"),
	blueTrack = Color3.fromHex("#1B2433"),
	bluePillBg = Color3.fromHex("#131F32"),
	green = Color3.fromHex("#35D878"),
	greenTrack = Color3.fromHex("#132118"),
	greenPillBg = Color3.fromHex("#102418"),
	red = Color3.fromHex("#F16D79"),
	redPillBg = Color3.fromHex("#291518"),
	yellow = Color3.fromHex("#EBCB48"),
	yellowPillBg = Color3.fromHex("#262111"),
	amber = Color3.fromHex("#E59B3E"),

	-- Legacy semantic aliases (used by Elements & Notify)
	danger = Color3.fromHex("#F16D79"),
	success = Color3.fromHex("#35D878"),
	white = Color3.fromHex("#F5F5F5"),
	pureWhite = Color3.fromHex("#FFFFFF"),
	black = Color3.fromHex("#080808"),
}

Theme.Fonts = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Mono = Enum.Font.Code,
}

Theme.Radius = {
	Window = 22,
	Sidebar = 20,
	HeroCard = 22,
	Card = 18,
	SubCard = 12,
	Row = 10,
	Control = 8,
	Pill = 999,
}

Theme.Tween = {
	Fast = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.38, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	Spring = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Bounce = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

Theme.Sizes = {
	Nav = 58,
	Sidebar = 216,
	OuterPad = 12,
	Gap = 10,
	Topbar = 50,
	Row = 36,
	StandaloneWidth = 310,
	StandaloneHeight = 640,
}

function Theme.Apply(overrides)
	if type(overrides) ~= "table" then
		return
	end
	for key, value in overrides do
		if typeof(value) == "Color3" then
			Theme.Colors[key] = value
		elseif type(value) == "string" and string.sub(value, 1, 1) == "#" then
			Theme.Colors[key] = Color3.fromHex(value)
		end
	end
end

return Theme
end)

-- ============================================================================
-- [2/9] Module: Library.Util (source: Util.lua)
-- ============================================================================
__register("Library.Util", function(script, require)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local okSoundService, SoundService = pcall(function()
	return game:GetService("SoundService")
end)
if not okSoundService then
	SoundService = nil
end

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
	return Util.create("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

function Util.stroke(parent, color, thickness, transparency)
	return Util.create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

function Util.padding(parent, top, right, bottom, left)
	return Util.create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
	}, parent)
end

function Util.list(parent, padding)
	return Util.create("UIListLayout", {
		Padding = UDim.new(0, padding),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
	}, parent)
end

function Util.hlist(parent, padding, vAlign, hAlign)
	return Util.create("UIListLayout", {
		Padding = UDim.new(0, padding),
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

-- Adds pure-Instance UIGradient ambient corner glow inside a ClipsDescendants card.
-- Presets: "aurora" (warm peach -> magenta -> electric violet), "violet", "subtle", "emerald", "blue".
function Util.ambientGlow(card, preset)
	if not preset or preset == false then
		return nil
	end
	card.ClipsDescendants = true

	local holder = Util.create("Frame", {
		Name = "AmbientGlow",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, card)

	local parentCorner = card:FindFirstChildOfClass("UICorner")
	local inheritedRadius = parentCorner and parentCorner.CornerRadius or nil

	local function addLayer(props, colors, trans, rotation, radius)
		local f = Util.create("Frame", {
			Name = props.Name or "GlowLayer",
			AnchorPoint = props.AnchorPoint or Vector2.zero,
			Position = props.Position or UDim2.new(),
			Size = props.Size or UDim2.fromScale(1, 1),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 0,
		}, holder)
		if radius then
			Util.corner(f, radius)
		elseif inheritedRadius then
			Util.create("UICorner", { CornerRadius = inheritedRadius }, f)
		end
		Util.create("UIGradient", {
			Rotation = rotation or 135,
			Color = ColorSequence.new(colors),
			Transparency = NumberSequence.new(trans),
		}, f)
		return f
	end

	if preset == "aurora" then
		-- Pure full-card seamless multi-angle linear washes (zero hard circle edges!)
		-- 1. Wide warm-peach -> rose-magenta -> electric-violet diagonal bloom from top-right
		addLayer({ Name = "DiagonalAurora" }, {
			ColorSequenceKeypoint.new(0, Color3.fromHex("#FFE8DC")),
			ColorSequenceKeypoint.new(0.14, C.peach),
			ColorSequenceKeypoint.new(0.30, C.pink),
			ColorSequenceKeypoint.new(0.48, C.accent),
			ColorSequenceKeypoint.new(0.72, Color3.fromHex("#1A0C2E")),
			ColorSequenceKeypoint.new(1, C.card),
		}, {
			NumberSequenceKeypoint.new(0, 0.16),
			NumberSequenceKeypoint.new(0.14, 0.32),
			NumberSequenceKeypoint.new(0.30, 0.62),
			NumberSequenceKeypoint.new(0.46, 0.88),
			NumberSequenceKeypoint.new(0.62, 1),
			NumberSequenceKeypoint.new(1, 1),
		}, 135)

		-- 2. Right-edge vivid magenta-violet vertical-skew glow (keeps left side deep obsidian)
		addLayer({ Name = "RightMagentaSweep" }, {
			ColorSequenceKeypoint.new(0, C.pink),
			ColorSequenceKeypoint.new(0.26, C.accentBright),
			ColorSequenceKeypoint.new(0.55, C.accentDeep),
			ColorSequenceKeypoint.new(1, C.card),
		}, {
			NumberSequenceKeypoint.new(0, 0.24),
			NumberSequenceKeypoint.new(0.16, 0.56),
			NumberSequenceKeypoint.new(0.36, 0.90),
			NumberSequenceKeypoint.new(0.50, 1),
			NumberSequenceKeypoint.new(1, 1),
		}, 172)

		-- 3. Top-right warm peach/blush specular highlight
		addLayer({ Name = "TopRightWarmth" }, {
			ColorSequenceKeypoint.new(0, Color3.fromHex("#FFF1E8")),
			ColorSequenceKeypoint.new(0.24, C.peach),
			ColorSequenceKeypoint.new(0.55, C.magenta),
			ColorSequenceKeypoint.new(1, C.card),
		}, {
			NumberSequenceKeypoint.new(0, 0.18),
			NumberSequenceKeypoint.new(0.16, 0.54),
			NumberSequenceKeypoint.new(0.34, 0.92),
			NumberSequenceKeypoint.new(0.46, 1),
			NumberSequenceKeypoint.new(1, 1),
		}, 118)

		-- 4. Soft dark bottom vignette so axis labels & bottom edge stay crisp obsidian
		addLayer({ Name = "BottomVignette" }, {
			ColorSequenceKeypoint.new(0, C.card),
			ColorSequenceKeypoint.new(1, C.card),
		}, {
			NumberSequenceKeypoint.new(0, 0.08),
			NumberSequenceKeypoint.new(0.20, 0.55),
			NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(1, 1),
		}, -90)
	elseif preset == "violet" then
		-- Tight crisp top-right violet edge bloom without tinting the whole card navy
		addLayer({ Name = "VioletWash" }, {
			ColorSequenceKeypoint.new(0, C.accentLight),
			ColorSequenceKeypoint.new(0.32, C.accent),
			ColorSequenceKeypoint.new(0.65, C.card),
			ColorSequenceKeypoint.new(1, C.card),
		}, {
			NumberSequenceKeypoint.new(0, 0.68),
			NumberSequenceKeypoint.new(0.22, 0.88),
			NumberSequenceKeypoint.new(0.46, 1),
			NumberSequenceKeypoint.new(1, 1),
		}, 135)
	elseif preset == "emerald" then
		addLayer({ Name = "EmeraldWash" }, {
			ColorSequenceKeypoint.new(0, Color3.fromHex("#7CF0A8")),
			ColorSequenceKeypoint.new(0.38, C.green),
			ColorSequenceKeypoint.new(1, C.card),
		}, {
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.28, 0.90),
			NumberSequenceKeypoint.new(0.54, 1),
			NumberSequenceKeypoint.new(1, 1),
		}, 135)
	elseif preset == "blue" then
		addLayer({ Name = "BlueWash" }, {
			ColorSequenceKeypoint.new(0, Color3.fromHex("#93C5FD")),
			ColorSequenceKeypoint.new(0.38, C.blue),
			ColorSequenceKeypoint.new(1, C.card),
		}, {
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.28, 0.90),
			NumberSequenceKeypoint.new(0.54, 1),
			NumberSequenceKeypoint.new(1, 1),
		}, 135)
	else
		-- Pure neutral silver-glass vertical top sheen + specular top hairline (zero purple/navy cast)
		addLayer({ Name = "SilverSheen" }, {
			ColorSequenceKeypoint.new(0, C.pureWhite),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#CFCFCF")),
			ColorSequenceKeypoint.new(1, C.card),
		}, {
			NumberSequenceKeypoint.new(0, 0.945),
			NumberSequenceKeypoint.new(0.28, 0.982),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(1, 1),
		}, 90)
		Util.topHighlight(holder, 0.78, 1)
	end

	return holder
end

-- Adds a delicate 1px horizontal fading specular highlight along the top edge of a dark glass container.
function Util.topHighlight(parent, peakTransparency, zIndex)
	local line = Util.create("Frame", {
		Name = "TopHighlight",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(1, -24, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = zIndex or 4,
	}, parent)
	local peak = peakTransparency or 0.8
	Util.create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new(C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.22, math.min(1, peak + 0.1)),
			NumberSequenceKeypoint.new(0.5, peak),
			NumberSequenceKeypoint.new(0.78, math.min(1, peak + 0.1)),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, line)
	return line
end

function Util.card(parent, props, radius, borderColor, glowPreset)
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
	if glowPreset then
		Util.ambientGlow(frame, glowPreset)
	end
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

function Util.clearChildren(parent, keepLayouts)
	for _, child in parent:GetChildren() do
		local isLayout = keepLayouts
			and (
				child:IsA("UIListLayout")
				or child:IsA("UIGridLayout")
				or child:IsA("UIPadding")
				or child:IsA("UICorner")
				or child:IsA("UIStroke")
			)
		if not isLayout then
			child:Destroy()
		end
	end
end

function Util.escape(text)
	text = string.gsub(tostring(text or ""), "&", "&amp;")
	text = string.gsub(text, "<", "&lt;")
	text = string.gsub(text, ">", "&gt;")
	return text
end

function Util.formatClock(ts)
	local ok, d = pcall(os.date, "*t", ts or os.time())
	if ok and type(d) == "table" then
		local hour = d.hour % 12
		if hour == 0 then
			hour = 12
		end
		return string.format("%d:%02d %s", hour, d.min, d.hour >= 12 and "PM" or "AM")
	end
	return "Now"
end

function Util.isInside(gui, point)
	if not gui or not gui.Parent then
		return false
	end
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
		if current:IsA("GuiObject") then
			if not current.Visible then
				return false
			end
		elseif current:IsA("LayerCollector") then
			return current.Enabled
		else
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
	if item ~= nil then
		self.items[#self.items + 1] = item
	end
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

-- Pure-scale expanding frosted glass sheen inside a rounded button/card.
-- Uses ZERO pixel offsets (Size stays strictly within 0..1 Scale) so it can
-- NEVER expand AutomaticSize.Y / AutomaticCanvasSize ancestors in Roblox.
function Util.ripple(parent, color, startAlpha, duration)
	if not parent or not parent.Parent then
		return
	end
	local parentCorner = parent:FindFirstChildOfClass("UICorner")
	local wave = Util.create("Frame", {
		Name = "Ripple",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.18, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, parent)
	if parentCorner then
		Util.create("UICorner", { CornerRadius = parentCorner.CornerRadius }, wave)
	end
	local peak = math.clamp(startAlpha or 0.86, 0.55, 0.96)
	Util.create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new(color or C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.22, peak),
			NumberSequenceKeypoint.new(0.5, math.max(0.5, peak - 0.04)),
			NumberSequenceKeypoint.new(0.78, peak),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, wave)
	local info = TweenInfo.new(duration or 0.36, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	local t = TweenService:Create(wave, info, {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	t.Completed:Once(function()
		if wave.Parent then
			wave:Destroy()
		end
	end)
	t:Play()
end

-- Elastic UIScale bump (reuses PopScale child so repeated triggers never stack).
function Util.pop(instance, peakScale, baseScale)
	if not instance or not instance.Parent then
		return
	end
	local scaleObj = instance:FindFirstChild("PopScale") or instance:FindFirstChildOfClass("UIScale")
	if not scaleObj then
		scaleObj = Util.create("UIScale", { Name = "PopScale", Scale = baseScale or 1 }, instance)
	end
	local rest = baseScale or 1
	local up = Util.tween(scaleObj, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Scale = peakScale or 1.14,
	})
	if up then
		up.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and scaleObj.Parent then
				Util.tween(scaleObj, Theme.Tween.Spring or Theme.Tween.Fast, { Scale = rest })
			end
		end)
	end
end

-- Playful damped wiggle for notification bell or alert icons.
function Util.wiggle(instance, angle)
	if not instance or not instance.Parent then
		return
	end
	local a = angle or 14
	local steps = { -a, a * 0.78, -a * 0.45, a * 0.2, 0 }
	local stepInfo = TweenInfo.new(0.075, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local idx = 1
	local function runNext()
		if not instance.Parent or idx > #steps then
			return
		end
		local target = steps[idx]
		idx += 1
		local t = Util.tween(instance, stepInfo, { Rotation = target })
		if t then
			t.Completed:Once(function(state)
				if state == Enum.PlaybackState.Completed then
					runNext()
				end
			end)
		end
	end
	runNext()
end

-- Gentle looping breathing pulse for live/synced status dots.
function Util.pulseDot(dot, maid, period)
	if not dot then
		return
	end
	local alive = true
	local ring = Util.create("Frame", {
		Name = "PulseRing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = dot.BackgroundColor3,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = math.max(1, dot.ZIndex - 1),
	}, dot)
	Util.corner(ring, 999)
	local ringScale = Util.create("UIScale", { Scale = 1 }, ring)
	local p = period or 1.8
	local function stop()
		alive = false
		if ring.Parent then
			ring:Destroy()
		end
	end
	if maid then
		maid:Give(stop)
	end
	dot.Destroying:Once(stop)
	local function tickPulse()
		if not alive or not dot.Parent or not ring.Parent then
			return
		end
		if dot.Visible then
			ringScale.Scale = 1
			ring.BackgroundColor3 = dot.BackgroundColor3
			ring.BackgroundTransparency = 0.45
			TweenService:Create(
				ringScale,
				TweenInfo.new(p * 0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Scale = 2.8 }
			):Play()
			TweenService:Create(
				ring,
				TweenInfo.new(p * 0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 1 }
			):Play()
		end
		task.delay(p, tickPulse)
	end
	task.delay(0.4, tickPulse)
end

-- Subtle periodic diagonal light sweep across a ClipsDescendants hero/banner card.
function Util.shimmer(parent, maid, color, peakTrans, interval)
	if not parent then
		return
	end
	local alive = true
	local overlay = Util.create("Frame", {
		Name = "ShimmerSweep",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, parent)
	local grad = Util.create("UIGradient", {
		Rotation = 22,
		Offset = Vector2.new(-1.3, 0),
		Color = ColorSequence.new(color or C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.50, peakTrans or 0.93),
			NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, overlay)
	local function stop()
		alive = false
		if overlay.Parent then
			overlay:Destroy()
		end
	end
	if maid then
		maid:Give(stop)
	end
	parent.Destroying:Once(stop)
	local waitSec = interval or 4.6
	local function tickShimmer()
		if not alive or not parent.Parent or not overlay.Parent then
			return
		end
		if Util.isVisible(parent) then
			grad.Offset = Vector2.new(-1.25, 0)
			local t = TweenService:Create(
				grad,
				TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ Offset = Vector2.new(1.25, 0) }
			)
			t:Play()
		end
		task.delay(waitSec, tickShimmer)
	end
	task.delay(1.0, tickShimmer)
	return overlay
end

-- ============================================================================
-- Subtle UI Sound Engine (Modern public SFX + guaranteed local client fallback)
-- ============================================================================
local SOUND_PRESETS = {
	Modern = {
		click = { id = "rbxassetid://6895079853", vol = 0.34, pitch = 1.0, fb = "rbxasset://sounds/switch.wav", fbVol = 0.14, fbPitch = 1.65 },
		hover = { id = "rbxassetid://10066931761", vol = 0.12, pitch = 1.16, fb = "rbxasset://sounds/switch.wav", fbVol = 0.04, fbPitch = 2.15, throttle = 0.065, skipTouch = true },
		toggleOn = { id = "rbxassetid://6895079853", vol = 0.38, pitch = 1.28, fb = "rbxasset://sounds/switch.wav", fbVol = 0.16, fbPitch = 1.88 },
		toggleOff = { id = "rbxassetid://6895079853", vol = 0.30, pitch = 0.84, fb = "rbxasset://sounds/switch.wav", fbVol = 0.13, fbPitch = 1.24 },
		tab = { id = "rbxassetid://10066936758", vol = 0.24, pitch = 1.05, fb = "rbxasset://sounds/switch.wav", fbVol = 0.11, fbPitch = 1.48 },
		slider = { id = "rbxassetid://6895079853", vol = 0.15, pitch = 1.0, fb = "rbxasset://sounds/switch.wav", fbVol = 0.06, fbPitch = 1.6, throttle = 0.055 },
		dropdown = { id = "rbxassetid://6895079853", vol = 0.26, pitch = 1.12, fb = "rbxasset://sounds/switch.wav", fbVol = 0.11, fbPitch = 1.56 },
		open = { id = "rbxassetid://9125397583", vol = 0.22, pitch = 1.08, fb = "rbxasset://sounds/snap.mp3", fbVol = 0.11, fbPitch = 1.32 },
		close = { id = "rbxassetid://9125397583", vol = 0.18, pitch = 0.86, fb = "rbxasset://sounds/snap.mp3", fbVol = 0.09, fbPitch = 0.96 },
		notify = { id = "rbxassetid://10066936758", vol = 0.28, pitch = 1.02, fb = "rbxasset://sounds/electronicpingshort.wav", fbVol = 0.11, fbPitch = 1.36 },
		success = { id = "rbxassetid://10066936758", vol = 0.30, pitch = 1.26, fb = "rbxasset://sounds/electronicpingshort.wav", fbVol = 0.12, fbPitch = 1.58 },
		warning = { id = "rbxassetid://10066936758", vol = 0.28, pitch = 0.88, fb = "rbxasset://sounds/electronicpingshort.wav", fbVol = 0.11, fbPitch = 1.05 },
		error = { id = "rbxassetid://6895079853", vol = 0.34, pitch = 0.64, fb = "rbxasset://sounds/button.wav", fbVol = 0.12, fbPitch = 0.72 },
	},
	Soft = {
		click = { id = "rbxassetid://10066931761", vol = 0.22, pitch = 1.05, fb = "rbxasset://sounds/switch.wav", fbVol = 0.08, fbPitch = 1.85 },
		hover = { id = "rbxassetid://10066931761", vol = 0.07, pitch = 1.32, fb = "rbxasset://sounds/switch.wav", fbVol = 0.025, fbPitch = 2.35, throttle = 0.08, skipTouch = true },
		toggleOn = { id = "rbxassetid://10066931761", vol = 0.24, pitch = 1.30, fb = "rbxasset://sounds/switch.wav", fbVol = 0.09, fbPitch = 2.0 },
		toggleOff = { id = "rbxassetid://10066931761", vol = 0.18, pitch = 0.88, fb = "rbxasset://sounds/switch.wav", fbVol = 0.07, fbPitch = 1.35 },
		tab = { id = "rbxassetid://10066931761", vol = 0.16, pitch = 1.15, fb = "rbxasset://sounds/switch.wav", fbVol = 0.06, fbPitch = 1.7 },
		slider = { id = "rbxassetid://10066931761", vol = 0.10, pitch = 1.12, fb = "rbxasset://sounds/switch.wav", fbVol = 0.035, fbPitch = 1.9, throttle = 0.065 },
		dropdown = { id = "rbxassetid://10066931761", vol = 0.18, pitch = 1.18, fb = "rbxasset://sounds/switch.wav", fbVol = 0.07, fbPitch = 1.75 },
		open = { id = "rbxassetid://10066936758", vol = 0.14, pitch = 1.12, fb = "rbxasset://sounds/snap.mp3", fbVol = 0.06, fbPitch = 1.45 },
		close = { id = "rbxassetid://10066936758", vol = 0.11, pitch = 0.90, fb = "rbxasset://sounds/snap.mp3", fbVol = 0.05, fbPitch = 1.05 },
		notify = { id = "rbxassetid://10066936758", vol = 0.18, pitch = 1.08, fb = "rbxasset://sounds/electronicpingshort.wav", fbVol = 0.06, fbPitch = 1.45 },
		success = { id = "rbxassetid://10066936758", vol = 0.20, pitch = 1.32, fb = "rbxasset://sounds/electronicpingshort.wav", fbVol = 0.07, fbPitch = 1.65 },
		warning = { id = "rbxassetid://10066936758", vol = 0.18, pitch = 0.92, fb = "rbxasset://sounds/electronicpingshort.wav", fbVol = 0.06, fbPitch = 1.12 },
		error = { id = "rbxassetid://10066931761", vol = 0.22, pitch = 0.68, fb = "rbxasset://sounds/button.wav", fbVol = 0.07, fbPitch = 0.8 },
	},
	Classic = {
		click = { id = "rbxasset://sounds/switch.wav", vol = 0.22, pitch = 1.55 },
		hover = { id = "rbxasset://sounds/switch.wav", vol = 0.07, pitch = 2.15, throttle = 0.07, skipTouch = true },
		toggleOn = { id = "rbxasset://sounds/switch.wav", vol = 0.25, pitch = 1.85 },
		toggleOff = { id = "rbxasset://sounds/switch.wav", vol = 0.20, pitch = 1.22 },
		tab = { id = "rbxasset://sounds/switch.wav", vol = 0.16, pitch = 1.42 },
		slider = { id = "rbxasset://sounds/switch.wav", vol = 0.10, pitch = 1.55, throttle = 0.06 },
		dropdown = { id = "rbxasset://sounds/switch.wav", vol = 0.18, pitch = 1.50 },
		open = { id = "rbxasset://sounds/snap.mp3", vol = 0.18, pitch = 1.28 },
		close = { id = "rbxasset://sounds/snap.mp3", vol = 0.14, pitch = 0.94 },
		notify = { id = "rbxasset://sounds/electronicpingshort.wav", vol = 0.16, pitch = 1.34 },
		success = { id = "rbxasset://sounds/electronicpingshort.wav", vol = 0.18, pitch = 1.58 },
		warning = { id = "rbxasset://sounds/electronicpingshort.wav", vol = 0.16, pitch = 1.04 },
		error = { id = "rbxasset://sounds/button.wav", vol = 0.18, pitch = 0.72 },
	},
}

local Sound = {
	Enabled = true,
	Volume = 0.65,
	Preset = "Modern",
	Overrides = {},
	Presets = { "Modern", "Soft", "Classic" },
}
local soundFolder = nil
local lastPlayedAt = {}
local failedIds = {}

local function normalizeSoundId(val)
	if type(val) == "number" then
		return "rbxassetid://" .. tostring(val)
	elseif type(val) == "string" then
		if string.match(val, "^%d+$") then
			return "rbxassetid://" .. val
		end
		return val
	end
	return nil
end

local function getSoundFolder()
	if soundFolder and soundFolder.Parent then
		return soundFolder
	end
	if not SoundService then
		return nil
	end
	local ok, folder = pcall(function()
		local existing = SoundService:FindFirstChild("LunorUISounds")
		if existing then
			return existing
		end
		local f = Instance.new("Folder")
		f.Name = "LunorUISounds"
		f.Parent = SoundService
		return f
	end)
	if ok then
		soundFolder = folder
		return folder
	end
	return nil
end

function Sound.setEnabled(enabled)
	Sound.Enabled = enabled == true
end

function Sound.setVolume(vol)
	Sound.Volume = math.clamp(tonumber(vol) or 0.65, 0, 1)
end

function Sound.setPreset(name)
	if SOUND_PRESETS[name] then
		Sound.Preset = name
	end
end

function Sound.setOverrides(map)
	if type(map) ~= "table" then
		return
	end
	for k, v in map do
		if type(v) == "table" then
			local id = normalizeSoundId(v.id or v.SoundId or v[1])
			if id then
				Sound.Overrides[k] = {
					id = id,
					vol = v.vol or v.volume or v.Volume or 0.3,
					pitch = v.pitch or v.PlaybackSpeed or 1.0,
					throttle = v.throttle,
					skipTouch = v.skipTouch,
				}
			end
		elseif v == false then
			Sound.Overrides[k] = false
		else
			local id = normalizeSoundId(v)
			if id then
				Sound.Overrides[k] = { id = id, vol = 0.32, pitch = 1.0 }
			end
		end
	end
end

function Sound.play(name, pitchScale)
	if not Sound.Enabled or Sound.Volume <= 0.001 then
		return
	end
	local ov = Sound.Overrides[name]
	if ov == false then
		return
	end
	local pack = SOUND_PRESETS[Sound.Preset] or SOUND_PRESETS.Modern
	local spec = ov or pack[name] or pack.click
	if not spec then
		return
	end
	if spec.skipTouch and Util.TouchOnly then
		return
	end
	local now = os.clock and os.clock() or 0
	if spec.throttle and lastPlayedAt[name] and (now - lastPlayedAt[name]) < spec.throttle then
		return
	end
	lastPlayedAt[name] = now

	local folder = getSoundFolder()
	if not folder then
		return
	end

	local useFallback = spec.fb ~= nil and failedIds[spec.id] == true
	local sid = useFallback and spec.fb or spec.id
	local vol = (useFallback and (spec.fbVol or spec.vol) or (spec.vol or 0.3)) * Sound.Volume
	local pitch = (useFallback and (spec.fbPitch or spec.pitch) or (spec.pitch or 1.0)) * (pitchScale or 1.0)

	pcall(function()
		local s = Instance.new("Sound")
		s.Name = "SFX_" .. tostring(name)
		s.SoundId = sid
		s.Volume = math.clamp(vol, 0, 1.5)
		s.PlaybackSpeed = math.clamp(pitch, 0.25, 3.0)
		s.PlayOnRemove = false
		s.Parent = folder

		local cleaned = false
		local function cleanup()
			if cleaned then
				return
			end
			cleaned = true
			if s.Parent then
				s:Destroy()
			end
		end

		if s.Ended then
			s.Ended:Once(cleanup)
		end

		s:Play()

		-- If a remote rbxassetid fails to stream in restricted networks, remember & switch to built-in client sound
		if not useFallback and spec.fb and string.sub(sid, 1, 13) == "rbxassetid://" then
			task.delay(0.45, function()
				if not cleaned and s.Parent and not s.IsLoaded and s.TimeLength == 0 then
					failedIds[sid] = true
					s.SoundId = spec.fb
					s.Volume = math.clamp((spec.fbVol or 0.12) * Sound.Volume, 0, 1.5)
					s.PlaybackSpeed = math.clamp((spec.fbPitch or 1.4) * (pitchScale or 1.0), 0.25, 3.0)
					s:Play()
				end
			end)
		end

		task.delay(2.5, cleanup)
	end)
end

Util.Sound = Sound
Util.playSound = Sound.play

return Util
end)

-- ============================================================================
-- [3/9] Module: Library.Icons (source: Icons.lua)
-- ============================================================================
__register("Library.Icons", function(script, require)
local Util = require(script.Parent.Util)

local Icons = {}

-- Each spec is: { cx, cy, w, h, mode ("f"=fill, "o"=outline), cornerRadius, rotation?, strokeThickness? }
-- Drawn inside a normalized 20x20 coordinate box scaled via UIScale.
Icons.Shapes = {
	-- Exact TabsBar icon shapes
	list = { { 10, 5, 14, 2, "f", 1 }, { 10, 10, 14, 2, "f", 1 }, { 10, 15, 14, 2, "f", 1 } },
	archive = { { 10, 6, 16, 4, "o", 1 }, { 10, 13, 14, 8, "o", 2 }, { 10, 12, 4, 2, "f", 1 } },
	circle = { { 10, 10, 15, 15, "o", 8 } },
	half = { { 10, 10, 15, 15, "o", 8 }, { 10, 10, 7, 7, "f", 4 } },
	dot = { { 10, 10, 8, 8, "f", 4 } },
	tick = { { 7, 11, 5, 2, "f", 1, 45 }, { 12.5, 9.5, 10, 2, "f", 1, -50 } },
	checkcircle = { { 10, 10, 16, 16, "o", 8 }, { 8, 11, 4, 2, "f", 1, 45 }, { 11.5, 9.5, 7, 2, "f", 1, -50 } },
	shield = { { 10, 10, 14, 15, "o", 5 }, { 8.5, 11, 3.5, 2, "f", 1, 45 }, { 11.5, 9.5, 7, 2, "f", 1, -50 } },
	home = { { 10, 13, 12, 8, "o", 2 }, { 6.5, 6.5, 9, 2, "f", 1, -40 }, { 13.5, 6.5, 9, 2, "f", 1, 40 } },
	bot = { { 10, 11, 14, 10, "o", 3 }, { 7.5, 11, 3, 3, "f", 2 }, { 12.5, 11, 3, 3, "f", 2 }, { 10, 4, 2, 3, "f", 1 } },
	inbox = { { 10, 10, 15, 15, "o", 3 }, { 10, 11.5, 14, 2, "f", 0 } },
	bed = { { 10, 14, 16, 2, "f", 1 }, { 3.5, 10.5, 2, 9, "f", 1 }, { 7, 10, 5, 3, "o", 1.5 }, { 14, 10, 8, 4, "o", 1.5 } },
	exit = { { 7, 10, 10, 15, "o", 2 }, { 12, 10, 9, 2, "f", 1 }, { 15.5, 7.5, 5, 2, "f", 1, 45 }, { 15.5, 12.5, 5, 2, "f", 1, -45 } },
	history = { { 10, 10, 15, 15, "o", 8 }, { 10, 8, 2, 6, "f", 1 }, { 12, 11, 5, 2, "f", 1 } },
	books = { { 5, 10, 3, 14, "o", 1 }, { 10, 10, 3, 14, "o", 1 }, { 15, 10, 3, 14, "o", 1, 14 } },
	users = { { 7.5, 7, 6, 6, "o", 3 }, { 7.5, 15.5, 10, 5, "o", 2.5 }, { 14.5, 8.5, 4, 4, "o", 2 } },
	alert = { { 10, 10, 15, 15, "o", 8 }, { 10, 8, 2, 5, "f", 1 }, { 10, 13.5, 2, 2, "f", 1 } },
	pulse = { { 10, 10, 16, 16, "o", 5 }, { 10, 10, 12, 2, "f", 1 }, { 10, 9, 2, 7, "f", 1 } },
	scissors = { { 6, 14.5, 5, 5, "o", 3 }, { 14, 14.5, 5, 5, "o", 3 }, { 8.5, 8, 2, 11, "f", 1, -30 }, { 11.5, 8, 2, 11, "f", 1, 30 } },
	smile = { { 10, 10, 15, 15, "o", 8 }, { 7.5, 8.5, 2, 2, "f", 1 }, { 12.5, 8.5, 2, 2, "f", 1 }, { 10, 13, 6, 2, "f", 1 } },
	pill = { { 10, 10, 17, 8, "o", 4, -45 }, { 10, 10, 2, 8, "f", 0, 45 } },
	plus = { { 10, 10, 12, 2, "f", 1 }, { 10, 10, 2, 12, "f", 1 } },
	chevup = { { 7.5, 10, 8, 2, "f", 1, -45 }, { 12.5, 10, 8, 2, "f", 1, 45 } },
	chevdown = { { 7.5, 10, 8, 2, "f", 1, 45 }, { 12.5, 10, 8, 2, "f", 1, -45 } },
	chevright = { { 9, 7.5, 8, 2, "f", 1, 45 }, { 9, 12.5, 8, 2, "f", 1, -45 } },
	chevleft = { { 11, 7.5, 8, 2, "f", 1, -45 }, { 11, 12.5, 8, 2, "f", 1, 45 } },
	close = { { 10, 10, 14, 2, "f", 1, 45 }, { 10, 10, 14, 2, "f", 1, -45 } },
	logo = { { 10, 10, 16, 16, "o", 8 }, { 10, 10, 6, 6, "f", 3 } },
	settings = { { 10, 5, 14, 2, "f", 1 }, { 10, 10, 14, 2, "f", 1 }, { 10, 15, 14, 2, "f", 1 }, { 6, 5, 4, 4, "f", 2 }, { 13, 10, 4, 4, "f", 2 }, { 7, 15, 4, 4, "f", 2 } },
	star = {
		{ 10, 10, 2.2, 13.6, "f", 1.1 },
		{ 10, 10, 13.6, 2.2, "f", 1.1 },
		{ 10, 10, 6.2, 6.2, "f", 1.4, 45 },
	},
	sparkle = {
		{ 9.2, 10.2, 2.0, 12.6, "f", 1 },
		{ 9.2, 10.2, 12.6, 2.0, "f", 1 },
		{ 9.2, 10.2, 5.2, 5.2, "f", 1.2, 45 },
		{ 15.6, 5.0, 2.6, 2.6, "f", 1.3 },
	},
	bag = {
		{ 10, 11.8, 13.0, 9.8, "o", 2.0, 0, 1.4 },
		{ 10, 6.4, 6.6, 5.2, "o", 3.3, 0, 1.4 },
		{ 10, 9.6, 12.0, 1.2, "f", 0 },
	},
	tag = {
		{ 10.2, 10.2, 10.4, 10.4, "o", 2.0, 45, 1.4 },
		{ 8.2, 8.2, 2.4, 2.4, "f", 1.2 },
	},
	crown = {
		{ 10, 14.4, 13.4, 2.2, "f", 0.9 },
		{ 4.6, 10.4, 1.8, 7.6, "f", 0.8, -12 },
		{ 15.4, 10.4, 1.8, 7.6, "f", 0.8, 12 },
		{ 10, 9.4, 1.8, 9.0, "f", 0.8 },
		{ 7.2, 10.4, 5.2, 1.6, "f", 0.7, 36 },
		{ 12.8, 10.4, 5.2, 1.6, "f", 0.7, -36 },
	},
	box = {
		{ 10, 11.2, 13.0, 10.4, "o", 1.8, 0, 1.4 },
		{ 10, 6.6, 14.4, 3.2, "o", 1.2, 0, 1.3 },
		{ 10, 11.4, 1.4, 9.2, "f", 0.5 },
	},
	compass = {
		{ 10, 10, 14.2, 14.2, "o", 8, 0, 1.4 },
		{ 10, 10, 3.6, 8.8, "f", 1.2, 42 },
	},
	rocket = {
		{ 10.4, 9.6, 5.6, 11.2, "o", 3.0, 45, 1.4 },
		{ 11.4, 8.6, 2.2, 2.2, "f", 1.1 },
		{ 6.0, 14.0, 4.0, 1.8, "f", 0.8, -45 },
		{ 5.0, 11.4, 2.8, 1.5, "f", 0.7, 15 },
		{ 8.6, 15.0, 1.5, 2.8, "f", 0.7, -15 },
	},
	eye = {
		{ 10, 10, 14.2, 8.6, "o", 99, 0, 1.4 },
		{ 10, 10, 4.2, 4.2, "f", 99 },
	},

	-- Additional general-purpose icons
	gear = {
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
	wave = {
		{ 3.5, 10.5, 3.6, 1.6, "f", 1 },
		{ 6.6, 8.2, 5.6, 1.6, "f", 1, -66 },
		{ 9.7, 10.2, 9.2, 1.6, "f", 1, 68 },
		{ 12.8, 11.4, 6.2, 1.6, "f", 1, -64 },
		{ 16.0, 10.5, 4.2, 1.6, "f", 1 },
	},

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
	sidebar = {
		{ 10, 10, 14.4, 12.0, "o", 2.2, 0, 1.4 },
		{ 7.2, 10, 1.4, 11.4, "f", 0 },
	},
	filter = {
		{ 10, 6.2, 12.4, 1.8, "f", 1 },
		{ 10, 10.0, 8.6, 1.8, "f", 1 },
		{ 10, 13.8, 4.6, 1.8, "f", 1 },
	},
	arrowright = {
		{ 9.2, 10.0, 10.4, 1.5, "f", 0.8 },
		{ 13.0, 7.6, 5.6, 1.5, "f", 0.8, 45 },
		{ 13.0, 12.4, 5.6, 1.5, "f", 0.8, -45 },
	},
	arrowdown = {
		{ 10.0, 9.2, 1.6, 9.8, "f", 0.8 },
		{ 7.6, 12.6, 5.4, 1.6, "f", 0.8, 45 },
		{ 12.4, 12.6, 5.4, 1.6, "f", 0.8, -45 },
	},
	exchange = {
		{ 10.0, 7.2, 9.6, 1.5, "f", 0.7 },
		{ 13.5, 5.4, 4.4, 1.5, "f", 0.7, 45 },
		{ 13.5, 9.0, 4.4, 1.5, "f", 0.7, -45 },
		{ 10.0, 12.8, 9.6, 1.5, "f", 0.7 },
		{ 6.5, 11.0, 4.4, 1.5, "f", 0.7, -45 },
		{ 6.5, 14.6, 4.4, 1.5, "f", 0.7, 45 },
	},
	eyeoff = {
		{ 10, 10, 13.6, 8.2, "o", 99, 0, 1.4 },
		{ 10, 10, 3.6, 3.6, "f", 99 },
		{ 10, 10, 15.2, 1.6, "f", 0.8, -42 },
	},
	freeze = {
		{ 10, 10, 1.6, 13.0, "f", 0.8 },
		{ 10, 10, 13.0, 1.6, "f", 0.8 },
		{ 10, 10, 11.6, 1.4, "f", 0.7, 45 },
		{ 10, 10, 11.6, 1.4, "f", 0.7, -45 },
	},
	card = {
		{ 10, 10, 14.4, 10.4, "o", 2.2, 0, 1.4 },
		{ 10, 7.8, 13.8, 1.8, "f", 0 },
		{ 6.8, 12.2, 3.6, 1.6, "f", 0.6 },
	},
	bolt = {
		{ 9.2, 7.8, 5.2, 1.8, "f", 0.6, -55 },
		{ 10.0, 10.0, 6.2, 1.8, "f", 0.6, 0 },
		{ 10.8, 12.2, 5.2, 1.8, "f", 0.6, -55 },
	},
	send = {
		{ 9.8, 7.6, 11.4, 1.8, "f", 0.7, -24 },
		{ 12.6, 10.4, 11.2, 1.8, "f", 0.7, -66 },
		{ 8.0, 10.4, 5.4, 1.6, "f", 0.6, 18 },
		{ 9.8, 12.2, 5.4, 1.6, "f", 0.6, 72 },
		{ 11.6, 8.6, 6.0, 1.6, "f", 0.6, -45 },
	},
	volume = {
		{ 5.6, 10.0, 3.4, 5.2, "f", 0.9 },
		{ 8.4, 10.0, 4.2, 8.6, "f", 1.2 },
		{ 13.0, 10.0, 1.6, 5.6, "f", 0.8 },
		{ 15.8, 10.0, 1.6, 10.0, "f", 0.8 },
	},
	mute = {
		{ 5.6, 10.0, 3.4, 5.2, "f", 0.9 },
		{ 8.4, 10.0, 4.2, 8.6, "f", 1.2 },
		{ 14.4, 10.0, 5.6, 1.6, "f", 0.8, 45 },
		{ 14.4, 10.0, 5.6, 1.6, "f", 0.8, -45 },
	},
	sliders = {
		{ 10, 5.5, 14, 1.5, "f", 0.8 },
		{ 7, 5.5, 3.6, 3.6, "f", 2 },
		{ 10, 10, 14, 1.5, "f", 0.8 },
		{ 13, 10, 3.6, 3.6, "f", 2 },
		{ 10, 14.5, 14, 1.5, "f", 0.8 },
		{ 8.5, 14.5, 3.6, 3.6, "f", 2 },
	},
	globe = {
		{ 10, 10, 14.6, 14.6, "o", 8, 0, 1.4 },
		{ 10, 10, 7.2, 14.6, "o", 8, 0, 1.2 },
		{ 10, 10, 14.2, 1.3, "f", 0.6 },
		{ 10, 6.4, 11.4, 1.1, "f", 0.5 },
		{ 10, 13.6, 11.4, 1.1, "f", 0.5 },
	},
	lock = {
		{ 10, 6.6, 6.8, 6.8, "o", 4, 0, 1.5 },
		{ 10, 12.6, 12.0, 8.2, "f", 2.0 },
	},
	unlock = {
		{ 11.8, 6.0, 6.6, 6.4, "o", 4, 0, 1.5 },
		{ 10, 12.6, 12.0, 8.2, "f", 2.0 },
	},
	command = {
		{ 6.2, 6.2, 3.8, 3.8, "o", 2, 0, 1.4 },
		{ 13.8, 6.2, 3.8, 3.8, "o", 2, 0, 1.4 },
		{ 6.2, 13.8, 3.8, 3.8, "o", 2, 0, 1.4 },
		{ 13.8, 13.8, 3.8, 3.8, "o", 2, 0, 1.4 },
		{ 10, 10, 4.2, 4.2, "o", 0.5, 0, 1.4 },
	},
	keyboard = {
		{ 10, 10, 15.6, 10.6, "o", 2.2, 0, 1.4 },
		{ 6.2, 8.2, 1.8, 1.8, "f", 0.5 },
		{ 9.0, 8.2, 1.8, 1.8, "f", 0.5 },
		{ 11.8, 8.2, 1.8, 1.8, "f", 0.5 },
		{ 14.2, 8.2, 1.8, 1.8, "f", 0.5 },
		{ 10, 12.2, 8.2, 1.6, "f", 0.8 },
	},
	hash = {
		{ 10, 7.6, 13.0, 1.5, "f", 0.7 },
		{ 10, 12.4, 13.0, 1.5, "f", 0.7 },
		{ 7.8, 10, 1.5, 13.0, "f", 0.7, 10 },
		{ 12.2, 10, 1.5, 13.0, "f", 0.7, 10 },
	},
	flame = {
		{ 10, 12.8, 9.6, 9.6, "f", 5 },
		{ 9.8, 9.8, 7.2, 7.6, "f", 4 },
		{ 10.1, 7.1, 4.4, 5.2, "f", 2.5 },
		{ 10.2, 4.9, 2.2, 3.4, "f", 1.5 },
		{ 13.2, 11.4, 4.0, 5.2, "f", 2.2, -16 },
	},
	key = {
		{ 7.0, 10.0, 6.8, 6.8, "o", 99, 0, 1.6 },
		{ 13.6, 10.0, 7.2, 1.6, "f", 0.8 },
		{ 16.0, 11.8, 1.6, 3.2, "f", 0.7 },
		{ 13.4, 11.5, 1.5, 2.6, "f", 0.7 },
	},
	minimize = {
		{ 8.2, 8.2, 5.4, 1.6, "f", 0.8, 42 },
		{ 11.8, 8.2, 5.4, 1.6, "f", 0.8, -42 },
		{ 10.0, 14.0, 10.4, 1.7, "f", 0.85 },
	},
	expand = {
		{ 12.4, 6.2, 5.4, 1.5, "f", 0.7 },
		{ 14.2, 8.0, 1.5, 5.4, "f", 0.7 },
		{ 7.6, 13.8, 5.4, 1.5, "f", 0.7 },
		{ 5.8, 12.0, 1.5, 5.4, "f", 0.7 },
		{ 10.0, 10.0, 8.6, 1.5, "f", 0.7, -45 },
	},
	dock = {
		{ 10.0, 10.0, 14.8, 11.6, "o", 2.6, 0, 1.4 },
		{ 10.0, 13.0, 8.0, 1.8, "f", 0.9 },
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
				local stroke = Util.stroke(shape, color, spec[8] or 1.6, 0)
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
-- [4/9] Module: Library.TabsBar (source: TabsBar.lua)
-- ============================================================================
__register("Library.TabsBar", function(script, require)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)

local C = Theme.Colors
local T = Theme.Tween
local S = Theme.Sizes
local R = Theme.Radius

local create, tween, label = Util.create, Util.tween, Util.label

local TabsBar = {}

-- Mounts the 2-column custom TabsBar (floating capsule NavigationBar + rounded TabsSidebar)
-- styled in the modern dark Lunor theme.
function TabsBar.mountShell(parent, config)
	config = config or {}
	local pad = config.OuterPad ~= nil and config.OuterPad or S.OuterPad
	local gap = config.Gap ~= nil and config.Gap or S.Gap
	local navWidth = config.NavWidth or S.Nav
	local sidebarWidth = config.SidebarWidth or S.Sidebar

	local navBar = create("Frame", {
		Name = "NavigationBar",
		Position = UDim2.fromOffset(pad, pad),
		Size = UDim2.new(0, navWidth, 1, -(pad * 2)),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, parent)
	Util.corner(navBar, R.Sidebar)
	Util.stroke(navBar, C.borderSubtle, 1)
	Util.topHighlight(navBar, 0.78, 1)

	-- Refined brushed-graphite glass squircle brand mark
	local logo = create("Frame", {
		Name = "Logo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = config.LogoBackground or C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, navBar)
	Util.corner(logo, 11)
	if not config.LogoBackground then
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#2B2B2B")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#181818")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#111111")),
			}),
		}, logo)
		Util.stroke(logo, Color3.fromHex("#3A3A3A"), 1, 0.15)
	end
	local logoIcon = Icons.create(logo, config.Logo or "lunor", 20, config.LogoColor or C.pureWhite, UDim2.fromScale(0.5, 0.5), 3)
	local logoScale = create("UIScale", { Scale = 1 }, logo)
	local logoHit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 4,
	}, logo)
	logoHit.MouseEnter:Connect(function()
		tween(logoScale, T.Bounce or T.Fast, { Scale = 1.06 })
	end)
	logoHit.MouseLeave:Connect(function()
		tween(logoScale, T.Fast, { Scale = 1 })
	end)
	logoHit.MouseButton1Down:Connect(function()
		tween(logoScale, T.Press, { Scale = 0.9 })
	end)
	logoHit.MouseButton1Up:Connect(function()
		tween(logoScale, T.Spring or T.Fast, { Scale = 1.04 })
	end)
	logoHit.MouseButton1Click:Connect(function()
		Util.pop(logoIcon.holder, 1.18)
	end)

	-- Hairline divider below logo
	create("Frame", {
		Name = "LogoDivider",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 58),
		Size = UDim2.fromOffset(24, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, navBar)

	local navList = create("Frame", {
		Name = "NavList",
		Position = UDim2.new(0, 0, 0, 68),
		Size = UDim2.new(1, 0, 1, -138),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, navBar)
	local navLayout = Util.list(navList, 6)
	navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	-- Hairline divider above bottom utility nav buttons
	create("Frame", {
		Name = "BottomDivider",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -58),
		Size = UDim2.fromOffset(24, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, navBar)

	local bottomNavList = create("Frame", {
		Name = "BottomNavList",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, navBar)
	local bottomLayout = Util.list(bottomNavList, 6)
	bottomLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	bottomLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local sidebarX = pad + navWidth + gap
	local sidebarHolder = create("Frame", {
		Name = "TabsSidebar",
		Position = UDim2.fromOffset(sidebarX, pad),
		Size = UDim2.new(0, sidebarWidth, 1, -(pad * 2)),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, parent)
	Util.corner(sidebarHolder, R.Card)
	Util.stroke(sidebarHolder, C.border, 1)
	Util.topHighlight(sidebarHolder, 0.78, 5)

	-- Optional tooltip pill rendered in parent above everything
	local tooltip = create("Frame", {
		Name = "NavTooltip",
		Size = UDim2.fromOffset(100, 28),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 60,
	}, parent)
	Util.corner(tooltip, 8)
	Util.stroke(tooltip, C.borderFocus, 1)
	local tipLabel = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 11,
		Font = Theme.Fonts.Medium,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 61,
	}, tooltip)

	return {
		NavBar = navBar,
		Logo = logo,
		LogoIcon = logoIcon,
		NavList = navList,
		BottomNavList = bottomNavList,
		SidebarHolder = sidebarHolder,
		Tooltip = tooltip,
		TooltipLabel = tipLabel,
		OuterPad = pad,
		Gap = gap,
		NavWidth = navWidth,
		SidebarWidth = sidebarWidth,
		SidebarX = sidebarX,
		TotalWidth = sidebarX + sidebarWidth + gap,
		CollapsedWidth = pad + navWidth + gap,
	}
end

-- Creates a sleek 38x38 ghost/squircle NavigationBar icon button with left edge active notch,
-- hover tooltip, press scale & inverted monochrome micro-badge.
function TabsBar.createNavButton(host, cfg, order, hover, maid, isActiveFn, onClick, shell)
	local id = cfg.Id or ("nav_" .. order)
	local wrapper = create("Frame", {
		Name = id,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
	}, host)

	-- Flush inner-left active indicator notch
	local indicator = create("Frame", {
		Name = "ActiveNotch",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 16),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, wrapper)
	Util.corner(indicator, R.Pill)

	local button = create("TextButton", {
		Name = "Button",
		Size = UDim2.fromOffset(38, 38),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = C.navActive,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 2,
	}, wrapper)
	Util.corner(button, 11)
	local btnStroke = Util.stroke(button, C.navActiveBorder, 1, 1)
	local press = create("UIScale", { Scale = 1 }, button)

	local activeSheen = create("Frame", {
		Name = "Sheen",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(1, -12, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, button)

	local icon = Icons.create(button, cfg.Icon or "dot", 18, C.secondary, UDim2.fromScale(0.5, 0.5), 3)

	local hasCustomBadge = cfg.BadgeColor ~= nil
	local badgeText = cfg.Badge ~= nil and tostring(cfg.Badge) or ""
	local badgeW = math.clamp(#badgeText * 6 + 12, 18, 30)
	local badgeFrame = create("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 14, 0.5, -13),
		Size = UDim2.fromOffset(badgeW, 17),
		BackgroundColor3 = cfg.BadgeColor or Color3.fromHex("#F0F0F0"),
		BorderSizePixel = 0,
		Visible = cfg.Badge ~= nil,
		ZIndex = 5,
	}, wrapper)
	Util.corner(badgeFrame, R.Pill)
	Util.stroke(badgeFrame, C.sidebar, 1.5, 0)
	local badgeLabel = label({
		Size = UDim2.fromScale(1, 1),
		Text = badgeText,
		TextSize = 10,
		Font = Theme.Fonts.Bold,
		TextColor3 = hasCustomBadge and C.pureWhite or Color3.fromHex("#080808"),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	}, badgeFrame)

	local state = {
		Wrapper = wrapper,
		Button = button,
		ButtonStroke = btnStroke,
		Indicator = indicator,
		Icon = icon,
		BadgeFrame = badgeFrame,
		BadgeLabel = badgeLabel,
		hovered = false,
	}

	function state.apply(instant)
		local info = not instant and T.Fast or nil
		local springInfo = not instant and (T.Spring or T.Fast) or nil
		local isActive = isActiveFn()
		tween(button, info, {
			BackgroundColor3 = isActive and C.navActive or C.hover,
			BackgroundTransparency = isActive and 0 or (state.hovered and 0 or 1),
		})
		tween(btnStroke, info, {
			Color = isActive and C.navActiveBorder or C.border,
			Transparency = isActive and 0.15 or (state.hovered and 0.35 or 1),
		})
		tween(indicator, springInfo, {
			BackgroundTransparency = isActive and 0 or 1,
			Size = isActive and UDim2.fromOffset(3, 18) or UDim2.fromOffset(2, 4),
		})
		tween(activeSheen, info, {
			BackgroundTransparency = isActive and 0.70 or 1,
		})
		icon.setColor(isActive and C.pureWhite or (state.hovered and C.textSoft or Color3.fromHex("#707070")), info)
	end

	maid:Give(hover:Register(wrapper, host, function(hovered)
		state.hovered = hovered
		state.apply()
		if shell and shell.Tooltip and cfg.Title then
			if hovered then
				local titleText = tostring(cfg.Title)
				shell.TooltipLabel.Text = titleText
				shell.Tooltip.Size = UDim2.fromOffset(math.max(74, #titleText * 7.2 + 24), 26)
				local relY = wrapper.AbsolutePosition.Y - shell.NavBar.AbsolutePosition.Y + shell.OuterPad + 7
				local targetX = shell.OuterPad + shell.NavWidth + 8
				shell.Tooltip.Position = UDim2.fromOffset(targetX - 6, relY)
				shell.Tooltip.BackgroundTransparency = 0.45
				shell.Tooltip.Visible = true
				tween(shell.Tooltip, T.Fast, {
					Position = UDim2.fromOffset(targetX, relY),
					BackgroundTransparency = 0,
				})
			elseif shell.TooltipLabel.Text == tostring(cfg.Title) then
				shell.Tooltip.Visible = false
			end
		end
	end, function()
		return false
	end))

	button.MouseButton1Click:Connect(function()
		Util.playSound("tab")
		Util.pop(icon.holder, 1.18)
		if onClick then
			onClick()
		end
	end)
	button.MouseButton1Down:Connect(function()
		tween(press, T.Press, { Scale = 0.88 })
	end)
	button.MouseButton1Up:Connect(function()
		tween(press, T.Spring or T.Fast, { Scale = 1 })
	end)
	button.MouseLeave:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
		if shell and shell.Tooltip and cfg.Title and shell.TooltipLabel.Text == tostring(cfg.Title) then
			shell.Tooltip.Visible = false
		end
	end)

	return state
end

-- Creates a refined sidebar header band, hairline divider, and clipped TabsScroller.
function TabsBar.createSidebarPanel(parent, titleText, hover, maid, subtitleText)
	local hasSub = subtitleText ~= nil and subtitleText ~= ""
	local topOffset = hasSub and 58 or 48

	local hdrBand = create("Frame", {
		Name = "HeaderBand",
		Size = UDim2.new(1, 0, 0, topOffset),
		BackgroundColor3 = Color3.fromHex("#101010"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, parent)

	local title = label({
		Name = "Title",
		Position = UDim2.fromOffset(16, hasSub and 13 or 13),
		Size = UDim2.new(1, -32, 0, 20),
		Text = titleText or "",
		TextSize = 14,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, hdrBand)

	if hasSub then
		label({
			Name = "Subtitle",
			Position = UDim2.fromOffset(16, 33),
			Size = UDim2.new(1, -32, 0, 14),
			Text = subtitleText,
			TextSize = 10,
			Font = Theme.Fonts.Regular,
			TextColor3 = Color3.fromHex("#6E6E6E"),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, hdrBand)
	end

	create("Frame", {
		Name = "HeaderLine",
		Position = UDim2.new(0, 0, 0, topOffset),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, parent)

	local scroller = create("ScrollingFrame", {
		Name = "TabsScroller",
		Position = UDim2.fromOffset(0, topOffset + 1),
		Size = UDim2.new(1, 0, 1, -(topOffset + 1)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ClipsDescendants = true,
	}, parent)
	Util.padding(scroller, 10, 10, 14, 10)
	Util.list(scroller, 10)

	maid:Give(scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		hover:Refresh()
	end))

	return scroller, title
end

-- Creates a compact 22x22 rounded-6 hover action icon button (chevup, chevdown, close).
function TabsBar.createActionButton(parent, iconKey, order, baseColor, hoverColor, onClick)
	local button = create("TextButton", {
		LayoutOrder = order,
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = C.selected,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 5,
	}, parent)
	Util.corner(button, 6)
	local actScale = create("UIScale", { Scale = 1 }, button)
	local icon = Icons.create(button, iconKey, 13, baseColor)
	button.MouseEnter:Connect(function()
		tween(button, T.Fast, { BackgroundTransparency = 0 })
		icon.setColor(hoverColor, T.Fast)
		tween(actScale, T.Bounce or T.Fast, { Scale = 1.08 })
	end)
	button.MouseLeave:Connect(function()
		tween(button, T.Fast, { BackgroundTransparency = 1 })
		icon.setColor(baseColor, T.Fast)
		tween(actScale, T.Fast, { Scale = 1 })
	end)
	button.MouseButton1Down:Connect(function()
		tween(actScale, T.Press, { Scale = 0.84 })
	end)
	button.MouseButton1Up:Connect(function()
		tween(actScale, T.Spring or T.Fast, { Scale = 1 })
	end)
	if onClick then
		button.MouseButton1Click:Connect(onClick)
	end
	return button
end

-- Creates a collapsible tab group with optional title header and "Add ..." row.
function TabsBar.createGroup(scroller, cfg, order, hover, maid, onToggle, onAdd)
	local holder = create("Frame", {
		Name = cfg.Id or cfg.Title or ("Group_" .. order),
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, scroller)
	Util.list(holder, 2)

	local collapsed = cfg.Collapsed == true

	local items = create("Frame", {
		Name = "Items",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = not collapsed,
	}, holder)
	Util.list(items, 2)

	local arrow, headerTitle
	if cfg.Title then
		local header = create("Frame", {
			Name = "Header",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
		}, holder)

		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, header)

		headerTitle = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.new(1, -34, 1, 0),
			Text = string.upper(tostring(cfg.Title)),
			TextSize = 10,
			Font = Theme.Fonts.Bold,
			TextColor3 = Color3.fromHex("#767676"),
		}, header)

		arrow = Icons.create(header, "chevdown", 10, Color3.fromHex("#666666"), UDim2.new(1, -12, 0.5, 0))
		arrow.holder.Rotation = collapsed and -90 or 0

		maid:Give(hover:Register(header, scroller, function(hovered)
			tween(headerTitle, T.Fast, { TextColor3 = hovered and C.textSoft or Color3.fromHex("#767676") })
			arrow.setColor(hovered and C.textSoft or Color3.fromHex("#666666"), T.Fast)
		end, function()
			return false
		end))

		hit.MouseButton1Click:Connect(function()
			Util.playSound("click")
			collapsed = not collapsed
			items.Visible = not collapsed
			tween(arrow.holder, T.Spring or T.Slow, { Rotation = collapsed and -90 or 0 })
			if onToggle then
				onToggle(collapsed)
			end
			task.defer(function()
				hover:Refresh()
			end)
		end)
	end

	local addFrame
	if cfg.Addable then
		addFrame = create("Frame", {
			Name = "Add_" .. (cfg.Id or cfg.Title or tostring(order)),
			LayoutOrder = 100000,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = Color3.fromHex("#111111"),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, items)
		Util.corner(addFrame, 9)
		local addStroke = Util.stroke(addFrame, C.borderSubtle, 1)
		local addScale = create("UIScale", { Scale = 1 }, addFrame)

		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, addFrame)

		local plusBadge = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, addFrame)
		Util.corner(plusBadge, 5)
		local icon = Icons.create(plusBadge, "plus", 10, C.secondary)

		local name = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 33, 0.5, 0),
			Size = UDim2.new(1, -42, 1, 0),
			Text = cfg.AddLabel or "Add",
			TextSize = 11,
			Font = Theme.Fonts.Medium,
			TextColor3 = Color3.fromHex("#848484"),
		}, addFrame)

		maid:Give(hover:Register(addFrame, scroller, function(hovered)
			tween(addFrame, T.Fast, { BackgroundColor3 = hovered and C.cardHover or Color3.fromHex("#111111") })
			tween(addStroke, T.Fast, { Color = hovered and C.borderFocus or C.borderSubtle })
			tween(plusBadge, T.Fast, { BackgroundColor3 = hovered and C.selected or C.cardSecondary })
			tween(icon.holder, T.Spring or T.Fast, { Rotation = hovered and 90 or 0 })
			icon.setColor(hovered and C.pureWhite or C.secondary, T.Fast)
			tween(name, T.Fast, { TextColor3 = hovered and C.text or Color3.fromHex("#848484") })
		end, function()
			return false
		end))

		hit.MouseButton1Down:Connect(function()
			tween(addScale, T.Press, { Scale = 0.97 })
		end)
		hit.MouseButton1Up:Connect(function()
			tween(addScale, T.Spring or T.Fast, { Scale = 1 })
		end)
		hit.MouseLeave:Connect(function()
			tween(addScale, T.Fast, { Scale = 1 })
		end)
		hit.MouseButton1Click:Connect(function()
			Util.playSound("click")
			tween(addScale, T.Spring or T.Fast, { Scale = 1 })
			Util.ripple(addFrame, C.pureWhite, 0.88, 0.32)
			if onAdd then
				onAdd()
			end
		end)
	end

	return {
		Holder = holder,
		Items = items,
		Arrow = arrow,
		Title = headerTitle,
		AddRow = addFrame,
	}
end

-- Creates a single 36px obsidian-glass tab row with crisp active highlight pill, indicator, icon, name & counter pill.
function TabsBar.createTabRow(itemsParent, scroller, cfg, order, editable, hover, maid, callbacks)
	local pinned = cfg.Pinned == true or cfg.Locked == true

	local row = create("Frame", {
		Name = cfg.Id,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, S.Row),
		BackgroundColor3 = C.cardSecondary,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, itemsParent)
	Util.corner(row, R.Row)
	local stroke = Util.stroke(row, Color3.fromHex("#2E2E2E"), 1, 1)
	local rowScale = create("UIScale", { Scale = 1 }, row)

	local topGlint = create("Frame", {
		Name = "Glint",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(1, -18, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)

	local accentBar = create("Frame", {
		Name = "Accent",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(2, 14),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(accentBar, 999)

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 1,
	}, row)

	local icon = Icons.create(row, cfg.Icon or "dot", 15, Color3.fromHex("#737373"), UDim2.new(0, 20, 0.5, 0), 2)

	local name = label({
		Name = "Name",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 36, 0.5, 0),
		Size = UDim2.new(1, -76, 1, 0),
		Text = cfg.Name or cfg.Id,
		TextSize = 12,
		Font = Theme.Fonts.Medium,
		TextColor3 = Color3.fromHex("#9A9A9A"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 2,
	}, row)

	local countPill = create("Frame", {
		Name = "CountPill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(24, 18),
		BackgroundColor3 = Color3.fromHex("#252525"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(countPill, 6)

	local count = label({
		Name = "Count",
		Size = UDim2.fromScale(1, 1),
		Text = cfg.Count ~= nil and tostring(cfg.Count) or "",
		TextSize = 10,
		Font = Theme.Fonts.Mono,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	}, countPill)

	local actions
	if editable and not pinned then
		actions = create("Frame", {
			Name = "Actions",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -6, 0.5, 0),
			Size = UDim2.fromOffset(72, 22),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 4,
		}, row)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}, actions)

		TabsBar.createActionButton(actions, "chevup", 1, C.secondary, C.text, function()
			if callbacks.onMove then
				callbacks.onMove(-1)
			end
		end)
		TabsBar.createActionButton(actions, "chevdown", 2, C.secondary, C.text, function()
			if callbacks.onMove then
				callbacks.onMove(1)
			end
		end)
		TabsBar.createActionButton(actions, "close", 3, C.secondary, C.red, function()
			if callbacks.onDelete then
				callbacks.onDelete()
			end
		end)
	end

	local rowObj = {
		Frame = row,
		Stroke = stroke,
		Accent = accentBar,
		Icon = icon,
		Name = name,
		Count = count,
		CountPill = countPill,
		Actions = actions,
		hovered = false,
	}

	function rowObj.bumpCount()
		if not countPill.Parent or not countPill.Visible then
			return
		end
		countPill.BackgroundColor3 = C.accent
		countPill.BackgroundTransparency = 0.25
		count.TextColor3 = C.pureWhite
		Util.pop(countPill, 1.24)
		task.delay(0.28, function()
			if countPill.Parent then
				local isActive = callbacks.isActive()
				tween(countPill, T.Slow, {
					BackgroundColor3 = Color3.fromHex("#262626"),
					BackgroundTransparency = (isActive and count.Text ~= "") and 0 or 1,
				})
				tween(count, T.Slow, {
					TextColor3 = isActive and Color3.fromHex("#EFEFEF") or Color3.fromHex("#7E7E7E"),
				})
			end
		end)
	end

	function rowObj.apply(instant)
		local info = not instant and T.Fast or nil
		local springInfo = not instant and (T.Spring or T.Fast) or nil
		local isActive = callbacks.isActive()
		local lit = isActive or rowObj.hovered
		local showActions = actions ~= nil and rowObj.hovered
		local nudge = (not isActive and rowObj.hovered) and 2 or 0
		tween(row, info, {
			BackgroundColor3 = isActive and Color3.fromHex("#1A1A1A") or Color3.fromHex("#141414"),
			BackgroundTransparency = lit and 0 or 1,
		})
		tween(stroke, info, { Transparency = isActive and 0.12 or 1 })
		tween(topGlint, info, { BackgroundTransparency = isActive and 0.78 or 1 })
		tween(accentBar, springInfo, {
			BackgroundTransparency = isActive and 0 or 1,
			Size = isActive and UDim2.fromOffset(2, 16) or UDim2.fromOffset(2, 4),
		})
		local tone = isActive and C.pureWhite or (rowObj.hovered and C.textSoft or Color3.fromHex("#9E9E9E"))
		icon.setColor(isActive and C.pureWhite or (rowObj.hovered and C.textSoft or Color3.fromHex("#787878")), info)
		tween(icon.holder, info, { Position = UDim2.new(0, 20 + nudge, 0.5, 0) })
		tween(name, info, {
			TextColor3 = tone,
			Position = UDim2.new(0, 36 + nudge, 0.5, 0),
		})
		local hasCount = count.Text ~= ""
		local pillW = math.clamp(#count.Text * 7 + 12, 22, 36)
		countPill.Size = UDim2.fromOffset(pillW, 18)
		countPill.Visible = hasCount and not showActions
		tween(countPill, info, {
			BackgroundColor3 = Color3.fromHex("#262626"),
			BackgroundTransparency = (isActive and hasCount) and 0 or 1,
		})
		tween(count, info, { TextColor3 = isActive and Color3.fromHex("#EFEFEF") or Color3.fromHex("#7E7E7E") })
		if actions then
			actions.Visible = showActions
		end
		count.Visible = hasCount and not showActions
	end

	hit.MouseButton1Down:Connect(function()
		tween(rowScale, T.Press, { Scale = 0.978 })
	end)
	hit.MouseButton1Up:Connect(function()
		tween(rowScale, T.Spring or T.Fast, { Scale = 1 })
	end)
	hit.MouseLeave:Connect(function()
		tween(rowScale, T.Fast, { Scale = 1 })
	end)
	hit.MouseButton1Click:Connect(function()
		Util.playSound("tab")
		tween(rowScale, T.Spring or T.Fast, { Scale = 1 })
		Util.ripple(row, C.pureWhite, 0.90, 0.32)
		if callbacks.onSelect then
			callbacks.onSelect()
		end
	end)

	maid:Give(row)
	maid:Give(hover:Register(row, scroller, function(hovered)
		rowObj.hovered = hovered
		rowObj.apply()
	end, function()
		return callbacks.isActive()
	end))

	return rowObj
end

-- Standalone compact TabsBar (336x640 default) styled in the modern dark Lunor theme.
function TabsBar.new(config)
	config = config or {}
	local maid = Util.Maid.new()
	local hover = Util.newHover()
	local size = config.Size or Vector2.new(S.StandaloneWidth, S.StandaloneHeight)

	local parent = config.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local guiName = config.Name or "TabsBarGui"
	local old = parent:FindFirstChild(guiName)
	if old then
		old:Destroy()
	end

	local gui = create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		AutoLocalize = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 10,
	}, parent)

	local tabChangedEvent = create("BindableEvent", { Name = "TabChanged" }, gui)
	local navChangedEvent = create("BindableEvent", { Name = "NavChanged" }, gui)

	local container = create("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = config.Position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundColor3 = C.window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	Util.corner(container, R.Window)
	Util.stroke(container, C.border, 1)

	local uiScale = create("UIScale", { Scale = 1 }, container)
	local function updateScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local viewport = cam.ViewportSize
		local scale = math.min((viewport.X - 24) / size.X, (viewport.Y - 24) / size.Y, 1.35)
		uiScale.Scale = math.max(scale, 0.45)
	end
	updateScale()
	if Workspace.CurrentCamera then
		maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end

	maid:Give(UserInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.MouseWheel
		then
			hover:Refresh()
		end
	end))

	local pad = 12
	local gap = 10
	local navW = config.NavWidth or S.Nav
	local shell = TabsBar.mountShell(container, {
		OuterPad = pad,
		Gap = gap,
		NavWidth = navW,
		SidebarWidth = size.X - (pad * 2 + navW + gap),
		Logo = config.Logo,
		LogoBackground = config.LogoBackground,
		LogoColor = config.LogoColor,
	})

	local scroller, titleLabel = TabsBar.createSidebarPanel(shell.SidebarHolder, config.Title or "Tabs", hover, maid, config.Subtitle)

	local api = {
		Gui = gui,
		Container = container,
		UIScale = uiScale,
		Shell = shell,
		Scroller = scroller,
		Title = titleLabel,
		TabChanged = Util.Signal.new(),
		NavChanged = Util.Signal.new(),
		TabChangedEvent = tabChangedEvent,
		NavChangedEvent = navChangedEvent,
		Hover = hover,
	}

	local navStates = {}
	local navDefsById = {}
	local activeNavId = nil
	local activeTabId = config.DefaultTab
	local groups = {}
	local rowObjs = {}
	local rowMaid = Util.Maid.new()
	local uniqueCounter = 0

	function api:SelectNav(id)
		if activeNavId == id then
			return
		end
		activeNavId = id
		for _, item in navStates do
			item.apply()
		end
		local def = navDefsById[id]
		if def then
			if def.Title and not config.Title then
				titleLabel.Text = tostring(def.Title)
			end
			if type(def.Groups) == "table" then
				activeTabId = nil
				for _, g in def.Groups do
					for _, t in (g.Tabs or {}) do
						if t.Default then
							activeTabId = t.Id
						end
					end
				end
				api:SetGroups(def.Groups)
			end
		end
		api.NavChanged:Fire(id)
		navChangedEvent:Fire(id)
	end

	function api:AddNav(def)
		def = type(def) == "string" and { Id = def } or def or {}
		local id = def.Id or ("nav_" .. (#navStates + 1))
		navDefsById[id] = def
		local host = def.Bottom and shell.BottomNavList or shell.NavList
		local st = TabsBar.createNavButton(host, {
			Id = id,
			Title = def.Title,
			Icon = def.Icon or "dot",
			Badge = def.Badge,
			BadgeColor = def.BadgeColor,
		}, #navStates + 1, hover, maid, function()
			return activeNavId == id
		end, function()
			api:SelectNav(id)
		end, shell)
		st.Id = id
		navStates[#navStates + 1] = st
		st.apply(true)
		if def.Default then
			api:SelectNav(id)
		end
		return st
	end

	local function findTab(id)
		for _, g in groups do
			for idx, t in g.Tabs do
				if t.Id == id then
					return g, idx, t
				end
			end
		end
		return nil
	end

	local function rebuild()
		rowMaid:Destroy()
		rowMaid = Util.Maid.new()
		rowObjs = {}
		for _, child in scroller:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		for gIdx, g in groups do
			local editable = g.Editable ~= false
			local gUi = TabsBar.createGroup(scroller, {
				Id = g.Id,
				Title = g.Title,
				Collapsed = g.Collapsed,
				Addable = g.AddLabel ~= nil or g.Addable == true,
				AddLabel = g.AddLabel,
			}, gIdx, hover, rowMaid, function(isCollapsed)
				g.Collapsed = isCollapsed
			end, function()
				uniqueCounter += 1
				local newTab = {
					Id = (g.Id or "group") .. "_custom_" .. uniqueCounter,
					Name = (g.Prefix or g.Title or "Tab") .. " " .. (#g.Tabs + 1),
					Icon = "dot",
					Count = 0,
				}
				table.insert(g.Tabs, newTab)
				activeTabId = newTab.Id
				api.TabChanged:Fire(newTab.Id)
				tabChangedEvent:Fire(newTab.Id)
				rebuild()
			end)
			for tIdx, t in g.Tabs do
				local rObj = TabsBar.createTabRow(gUi.Items, scroller, t, tIdx, editable, hover, rowMaid, {
					isActive = function()
						return activeTabId == t.Id
					end,
					onSelect = function()
						api:SelectTab(t.Id)
					end,
					onMove = function(delta)
						local target = tIdx + delta
						if target >= 1 and target <= #g.Tabs then
							g.Tabs[tIdx], g.Tabs[target] = g.Tabs[target], g.Tabs[tIdx]
							rebuild()
						end
					end,
					onDelete = function()
						table.remove(g.Tabs, tIdx)
						if activeTabId == t.Id then
							local fallback = groups[1] and groups[1].Tabs[1]
							activeTabId = fallback and fallback.Id or nil
							if activeTabId then
								api.TabChanged:Fire(activeTabId)
								tabChangedEvent:Fire(activeTabId)
							end
						end
						rebuild()
					end,
				})
				rowObjs[t.Id] = rObj
				rObj.apply(true)
			end
		end
		task.defer(function()
			hover:Refresh()
		end)
	end

	function api:SelectTab(id)
		if activeTabId == id or not findTab(id) then
			return
		end
		activeTabId = id
		for _, rObj in rowObjs do
			rObj.apply()
		end
		hover:Refresh()
		api.TabChanged:Fire(id)
		tabChangedEvent:Fire(id)
	end

	function api:SetGroups(groupList)
		groups = groupList or {}
		if not activeTabId and groups[1] and groups[1].Tabs[1] then
			activeTabId = groups[1].Tabs[1].Id
		end
		rebuild()
	end

	function api:SetTitle(text)
		titleLabel.Text = tostring(text or "")
	end

	function api:Destroy()
		rowMaid:Destroy()
		maid:Destroy()
		api.TabChanged:Destroy()
		api.NavChanged:Destroy()
		gui:Destroy()
	end

	if type(config.Navs) == "table" then
		for _, def in config.Navs do
			api:AddNav(def)
		end
	end
	if type(config.Groups) == "table" then
		api:SetGroups(config.Groups)
	end
	if config.DefaultNav then
		api:SelectNav(config.DefaultNav)
	elseif navStates[1] and not activeNavId then
		api:SelectNav(navStates[1].Id)
	end

	return api
end

return TabsBar
end)

-- ============================================================================
-- [5/9] Module: Library.Elements (source: Elements.lua)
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

local function resolveTone(tone)
	local key = type(tone) == "string" and string.lower(tone) or nil
	if key == "violet" or key == "accent" or key == "cyber" then
		return C.accentLight, C.accentPillBg, C.accent, Color3.fromHex("#9E6BFF")
	elseif key == "aurora" or key == "primary" then
		return Color3.fromHex("#E4C4FF"), Color3.fromHex("#221730"), Color3.fromHex("#C88BFF"), Color3.fromHex("#D49BFF")
	elseif key == "green" or key == "success" then
		return C.green, C.greenPillBg, C.green, Color3.fromHex("#2FD47A")
	elseif key == "mint" then
		return Color3.fromHex("#5EF2C2"), Color3.fromHex("#102722"), Color3.fromHex("#45E8B4"), Color3.fromHex("#42E2B8")
	elseif key == "yellow" or key == "warning" then
		return C.yellow, C.yellowPillBg, C.yellow, Color3.fromHex("#E6B84A")
	elseif key == "amber" then
		return Color3.fromHex("#FFAD4F"), Color3.fromHex("#2A1D10"), Color3.fromHex("#F09436"), Color3.fromHex("#F28E36")
	elseif key == "smoky" or key == "copper" then
		return Color3.fromHex("#E3A47A"), Color3.fromHex("#261B16"), Color3.fromHex("#C8845B"), Color3.fromHex("#D08458")
	elseif key == "red" or key == "error" or key == "rose_prism" or key == "outline" then
		return C.red, C.redPillBg, C.red, Color3.fromHex("#EB6C8C")
	elseif key == "blue" or key == "info" or key == "prism" or key == "default" then
		return Color3.fromHex("#64A8FF"), C.bluePillBg, C.blue, Color3.fromHex("#4690FF")
	elseif key == "cyan" or key == "ice" or key == "sky" then
		return Color3.fromHex("#74CCFF"), Color3.fromHex("#102334"), Color3.fromHex("#47AEFF"), Color3.fromHex("#4DB8FF")
	end
	return Color3.fromHex("#DCDDE6"), Color3.fromHex("#202128"), Color3.fromHex("#3A3C48"), Color3.fromHex("#B6BBD0")
end

local function createRow(section, name, description, reserve, cfg)
	reserve = reserve or 84
	cfg = cfg or {}
	local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
	local leftPad = hasIcon and 56 or 15
	local toneInput = cfg.IconTone or cfg.Tone or cfg._rowTone
	local hasTone = toneInput ~= nil
	local fg, bg, br, washCol = resolveTone(toneInput)
	local rightCol = cfg._rightGlowColor or (hasTone and washCol or Color3.fromHex("#9DA4BC"))

	-- Sculpted obsidian-glass row card (concentric UICorner overlays — 100% real-Roblox rx=0 safe)
	local ROW_RADIUS = 13
	local row = create("Frame", {
		Name = name,
		LayoutOrder = nextOrder(section),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, section.Body)
	Util.corner(row, ROW_RADIUS)

	-- Pure OLED black sculpted obsidian-glass fill (zero color cast — pure neutral carbon)
	create("UIGradient", {
		Name = "SurfaceGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#111111")),
			ColorSequenceKeypoint.new(0.42, Color3.fromHex("#0B0B0B")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#070707")),
		}),
	}, row)

	-- Subtle monochrome silver overhead glass sheen (pure black onyx depth, concentric corner)
	local toneWash = create("Frame", {
		Name = "ToneWash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(toneWash, ROW_RADIUS)
	create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.pureWhite),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#B8B8B8")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#080808")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.958),
			NumberSequenceKeypoint.new(0.28, 0.985),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, toneWash)

	-- Right-side whisper monochrome catch-light (only softly wakes up when a Toggle is ON)
	local rightWash = create("Frame", {
		Name = "RightWash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(rightWash, ROW_RADIUS)
	local rightWashGrad = create("UIGradient", {
		Rotation = 174,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#E6E6E6")),
			ColorSequenceKeypoint.new(0.32, Color3.fromHex("#4A4A4A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#090909")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.935),
			NumberSequenceKeypoint.new(0.20, 0.975),
			NumberSequenceKeypoint.new(0.40, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, rightWash)

	-- Top hover luminance veil (pure neutral glass lift without mutating #FFFFFF row base)
	local hoverVeil = create("Frame", {
		Name = "HoverVeil",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(hoverVeil, ROW_RADIUS)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.pureWhite),
			ColorSequenceKeypoint.new(0.55, Color3.fromHex("#CCCCCC")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0D0D")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.935),
			NumberSequenceKeypoint.new(0.5, 0.975),
			NumberSequenceKeypoint.new(1, 0.992),
		}),
	}, hoverVeil)

	-- Crisp 1px inset top specular glass lip (strictly inside rounded corners, pure silver-white)
	local topRim = create("Frame", {
		Name = "TopRim",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(1, -(ROW_RADIUS * 2), 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, row)
	create("UIGradient", {
		Color = ColorSequence.new(C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.18, 0.78),
			NumberSequenceKeypoint.new(0.50, 0.70),
			NumberSequenceKeypoint.new(0.82, 0.78),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topRim)

	-- Pure neutral sculpted bevel border (bright top-left specular edge fading to deep black-grey)
	local idleStrokeTrans = 0.14
	local leftBevel = Color3.fromHex("#363636")
	local rowStroke = Util.stroke(row, C.pureWhite, 1, idleStrokeTrans)
	local rowStrokeGrad = create("UIGradient", {
		Rotation = 16,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, leftBevel),
			ColorSequenceKeypoint.new(0.28, Color3.fromHex("#252525")),
			ColorSequenceKeypoint.new(0.68, Color3.fromHex("#161616")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#242424")),
		}),
	}, rowStroke)

	-- Subtle animated left focus rail on hover (clean monochrome silver)
	local hoverRail = create("Frame", {
		Name = "HoverRail",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(2, 4),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, row)
	Util.corner(hoverRail, 99)

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 1,
	}, row)

	local iconBox, iconObj, iconStroke
	if hasIcon then
		local topAlign = cfg._topAlignIcon == true
		iconBox = create("Frame", {
			Name = "IconTile",
			AnchorPoint = Vector2.new(0, topAlign and 0 or 0.5),
			Position = topAlign and UDim2.fromOffset(12, 11) or UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, row)
		Util.corner(iconBox, 9)
		-- Pure black onyx glass icon tile (only the crisp icon glyph carries subtle tone color)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#1A1A1A")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0D0D")),
			}),
		}, iconBox)
		iconStroke = Util.stroke(iconBox, C.pureWhite, 1, 0.28)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#3B3B3B")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#242424")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#161616")),
			}),
		}, iconStroke)
		iconObj = Icons.create(iconBox, cfg.Icon, 14, hasTone and fg:Lerp(C.pureWhite, 0.25) or Color3.fromHex("#E0E0E0"), UDim2.fromScale(0.5, 0.5), 3)
	end

	local info = create("Frame", {
		Name = "Info",
		Size = UDim2.new(1, -reserve, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, row)
	Util.padding(info, 12, reserve == 0 and 14 or 0, 12, leftPad)
	Util.list(info, 2)

	local title = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Text = name,
		TextSize = 12,
		Font = Enum.Font.GothamMedium,
		TextColor3 = Color3.fromHex("#F5F5F5"),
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
			TextSize = 10,
			Font = Enum.Font.Gotham,
			TextColor3 = Color3.fromHex("#7D7D7D"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, info)
	end

	local meta = {
		stroke = rowStroke,
		strokeGrad = rowStrokeGrad,
		idleStrokeTrans = idleStrokeTrans,
		hoverVeil = hoverVeil,
		topRim = topRim,
		rightWash = rightWash,
		rightWashGrad = rightWashGrad,
		rail = hoverRail,
		iconBox = iconBox,
		icon = iconObj,
		iconStroke = iconStroke,
		iconFg = fg,
		leftBevel = leftBevel,
		hasTone = hasTone,
		isActive = false,
	}

	function meta.setActiveGlow(active, _, animate)
		meta.isActive = active == true
		if active then
			rowStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#3D3D3D")),
				ColorSequenceKeypoint.new(0.32, Color3.fromHex("#282828")),
				ColorSequenceKeypoint.new(0.68, Color3.fromHex("#202020")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#464646")),
			})
		else
			rowStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, leftBevel),
				ColorSequenceKeypoint.new(0.28, Color3.fromHex("#252525")),
				ColorSequenceKeypoint.new(0.68, Color3.fromHex("#161616")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#242424")),
			})
		end
		local tInfo = animate and T.Fast or nil
		tween(rightWash, tInfo, { BackgroundTransparency = active and 0 or 1 })
	end

	return row, hit, title, detail, info, meta
end

local function hoverRow(section, row, extra, meta)
	local rowStroke = type(meta) == "table" and meta.stroke or meta
	local idleTrans = (type(meta) == "table" and meta.idleStrokeTrans) or 0.24
	local hoverVeil = type(meta) == "table" and meta.hoverVeil or nil
	local rail = type(meta) == "table" and meta.rail or nil
	local iconBox = type(meta) == "table" and meta.iconBox or nil
	local iconStroke = type(meta) == "table" and meta.iconStroke or nil
	local hasTone = type(meta) == "table" and meta.hasTone or false
	local iconScale = iconBox and create("UIScale", { Scale = 1 }, iconBox) or nil

	local entry = section.Window.Hover:Register(row, section.Region, function(hovered)
		if hoverVeil then
			tween(hoverVeil, T.Fast, { BackgroundTransparency = hovered and 0 or 1 })
		end
		if rowStroke then
			tween(rowStroke, T.Fast, { Transparency = hovered and 0.02 or idleTrans })
		end
		if rail then
			tween(rail, T.Spring or T.Fast, {
				BackgroundTransparency = hovered and 0.12 or 1,
				Size = hovered and UDim2.fromOffset(2, 18) or UDim2.fromOffset(2, 4),
			})
		end
		if iconScale then
			tween(iconScale, T.Bounce or T.Fast, { Scale = hovered and 1.07 or 1 })
		end
		if iconStroke then
			tween(iconStroke, T.Fast, {
				Transparency = hovered and 0.06 or 0.28,
			})
		end
		if extra then
			extra(hovered)
		end
	end, nil)
	section.maid:Give(entry)
	return entry
end

local function cloneValue(v)
	if type(v) == "table" and v._t == nil then
		local copy = {}
		for k, item in pairs(v) do
			copy[k] = item
		end
		return copy
	end
	return v
end

local function finish(section, cfg, object, row, title, detail)
	local listeners = {}
	object._flag = cfg.Flag
	if type(object.GetValue) == "function" then
		local okDef, defVal = pcall(object.GetValue, object)
		if okDef then
			object._default = cloneValue(defVal)
		end
	end

	function object:_notifyChanged(val)
		for _, fn in ipairs(listeners) do
			safeCall(fn, val)
		end
		if cfg.Flag and section.Window and type(section.Window._emitFlag) == "function" then
			section.Window:_emitFlag(cfg.Flag, val)
		end
	end

	function object:OnChanged(fn)
		if type(fn) == "function" then
			table.insert(listeners, fn)
		end
		return self
	end

	function object:Reset(silent)
		if type(self.SetValue) == "function" and self._default ~= nil then
			self:SetValue(cloneValue(self._default), silent)
		end
	end

	if type(object.SetValue) == "function" then
		local rawSet = object.SetValue
		function object:SetValue(value, silent, ...)
			local prev = type(self.GetValue) == "function" and self:GetValue() or nil
			rawSet(self, value, silent, ...)
			local cur = type(self.GetValue) == "function" and self:GetValue() or value
			local isSilent = (silent == true)
				or (self.Type == "RangeSlider" and type(value) == "number" and select(1, ...) == true)
			if not isSilent and (type(cur) == "table" or cur ~= prev) then
				self:_notifyChanged(cur)
			end
		end
	end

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

	local manualVisible = cfg.Visible ~= false
	local depConns = {}
	local depChecks = {}
	local function syncVisibility()
		local show = manualVisible
		if show then
			for _, check in ipairs(depChecks) do
				if not check() then
					show = false
					break
				end
			end
		end
		row.Visible = show
	end

	function object:SetVisible(visible)
		manualVisible = visible == true
		syncVisibility()
	end

	function object:DependsOn(target, expectedOrPredicate)
		local win = section.Window
		local flagName = type(target) == "string" and target or (type(target) == "table" and target._flag or nil)
		local elemObj = type(target) == "table" and target or nil
		local function readVal()
			if elemObj and type(elemObj.GetValue) == "function" then
				return elemObj:GetValue()
			elseif flagName and win and type(win.GetFlag) == "function" then
				return win:GetFlag(flagName)
			end
			return nil
		end
		local function matches(v)
			if type(expectedOrPredicate) == "function" then
				local ok, res = pcall(expectedOrPredicate, v)
				return ok and res == true
			elseif expectedOrPredicate ~= nil then
				return v == expectedOrPredicate
			end
			return v ~= nil and v ~= false and v ~= ""
		end
		table.insert(depChecks, function()
			return matches(readVal())
		end)
		if flagName and win and type(win.OnFlagChanged) == "function" then
			table.insert(depConns, win:OnFlagChanged(flagName, syncVisibility))
		elseif elemObj and type(elemObj.OnChanged) == "function" then
			elemObj:OnChanged(syncVisibility)
		end
		syncVisibility()
		return self
	end

	-- Inline Disabled / Lock overlay (pure OLED translucent veil with concentric r=13 corner)
	local disabledState = false
	local lockVeil, lockBadge, lockLabel
	function object:SetDisabled(disabled, reason)
		disabledState = disabled == true
		if disabledState then
			if not lockVeil then
				lockVeil = create("TextButton", {
					Name = "DisabledVeil",
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.fromHex("#000000"),
					BackgroundTransparency = 0.44,
					AutoButtonColor = false,
					Active = true,
					Text = "",
					BorderSizePixel = 0,
					ZIndex = 24,
				}, row)
				Util.corner(lockVeil, ROW_RADIUS)
				lockBadge = create("Frame", {
					Name = "LockBadge",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -10, 0, 8),
					Size = UDim2.new(0, 0, 0, 18),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Color3.fromHex("#111111"),
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 25,
				}, lockVeil)
				Util.corner(lockBadge, 99)
				Util.stroke(lockBadge, Color3.fromHex("#303030"), 1)
				Util.padding(lockBadge, 0, 7, 0, 6)
				Util.hlist(lockBadge, 4, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Left)
				Icons.create(lockBadge, "lock", 10, C.textSoft, nil, 26)
				lockLabel = label({
					LayoutOrder = 2,
					Size = UDim2.new(0, 0, 1, 0),
					AutomaticSize = Enum.AutomaticSize.X,
					Text = "Locked",
					TextSize = 9,
					Font = Enum.Font.GothamBold,
					TextColor3 = C.textSoft,
					ZIndex = 26,
				}, lockBadge)
			end
			lockVeil.Visible = true
			if type(reason) == "string" and reason ~= "" then
				lockLabel.Text = reason
				lockBadge.Visible = true
			else
				lockBadge.Visible = false
			end
		elseif lockVeil then
			lockVeil.Visible = false
		end
		return self
	end

	function object:IsDisabled()
		return disabledState
	end

	-- Floating hover Tooltip support (rendered in top-level Window Gui, never clipped by ScrollingFrame)
	local tooltipText = type(cfg.Tooltip) == "string" and cfg.Tooltip or nil
	local tooltipBound = false
	local function ensureTooltipHook()
		if tooltipBound then
			return
		end
		tooltipBound = true
		row.MouseEnter:Connect(function()
			if tooltipText and tooltipText ~= "" and section.Window and type(section.Window._showTooltip) == "function" then
				section.Window:_showTooltip(tooltipText, row)
			end
		end)
		row.MouseLeave:Connect(function()
			if section.Window and type(section.Window._hideTooltip) == "function" then
				section.Window:_hideTooltip(row)
			end
		end)
	end
	function object:SetTooltip(text)
		tooltipText = (type(text) == "string" and text ~= "") and text or nil
		if tooltipText then
			ensureTooltipHook()
		end
		return self
	end
	if tooltipText then
		ensureTooltipHook()
	end

	function object:Destroy()
		table.clear(listeners)
		for _, c in ipairs(depConns) do
			if c and type(c.Disconnect) == "function" then
				pcall(c.Disconnect, c)
			end
		end
		table.clear(depConns)
		table.clear(depChecks)
		if section.Window and type(section.Window._hideTooltip) == "function" then
			section.Window:_hideTooltip(row)
		end
		if cfg.Flag and section.Window and section.Window.Flags[cfg.Flag] == object then
			section.Window.Flags[cfg.Flag] = nil
		end
		if object.Type == "Keybind" and section.Window and type(section.Window._unregisterKeybind) == "function" then
			section.Window:_unregisterKeybind(object)
		end
		row:Destroy()
	end

	if cfg.Flag then
		section.Window.Flags[cfg.Flag] = object
	end
	if cfg.Visible == false then
		row.Visible = false
	end
	if cfg.Disabled == true then
		object:SetDisabled(true, cfg.DisabledReason)
	end
	if cfg.DependsOn ~= nil then
		if type(cfg.DependsOn) == "string" then
			object:DependsOn(cfg.DependsOn)
		elseif type(cfg.DependsOn) == "table" then
			if cfg.DependsOn.Flag or cfg.DependsOn.Target then
				object:DependsOn(cfg.DependsOn.Flag or cfg.DependsOn.Target, cfg.DependsOn.Predicate or cfg.DependsOn.Value)
			elseif type(cfg.DependsOn.GetValue) == "function" then
				object:DependsOn(cfg.DependsOn)
			end
		end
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

-- Aurora mesh & iridescent-outline pill button styles (inspired by soft glass capsule buttons)
local BUTTON_STYLES = {
	-- Dark obsidian capsule with iridescent lavender-to-azure hairline stroke
	default = {
		baseBg = Color3.fromHex("#0B0B10"),
		hoverBg = Color3.fromHex("#13131C"),
		strokeGrad = {
			{ 0, Color3.fromHex("#D7B6FF") },
			{ 0.45, Color3.fromHex("#5A6074") },
			{ 1, Color3.fromHex("#46A0FF") },
		},
		strokeRot = 12,
		strokeTrans = 0.08,
		hoverGlow = Color3.fromHex("#7FA8FF"),
		text = Color3.fromHex("#F2F3F7"),
		hoverText = C.pureWhite,
		ripple = Color3.fromHex("#9AB8FF"),
		wash = {
			colors = { Color3.fromHex("#7D5CFF"), Color3.fromHex("#0B0B10"), Color3.fromHex("#2589FF") },
			trans = { 0.86, 0.98, 0.85 },
			rot = 18,
		},
	},
	-- Dark obsidian capsule with pastel mint-butter-rose gradient border
	rose_prism = {
		baseBg = Color3.fromHex("#0C0B0F"),
		hoverBg = Color3.fromHex("#151218"),
		strokeGrad = {
			{ 0, Color3.fromHex("#80FFE4") },
			{ 0.36, Color3.fromHex("#E6F29E") },
			{ 0.72, Color3.fromHex("#F5A6B8") },
			{ 1, Color3.fromHex("#F06B98") },
		},
		strokeRot = 8,
		strokeTrans = 0.05,
		hoverGlow = Color3.fromHex("#F59BB8"),
		text = Color3.fromHex("#F5F5F7"),
		hoverText = C.pureWhite,
		ripple = Color3.fromHex("#F5A6C8"),
		wash = {
			colors = { Color3.fromHex("#2B4F46"), Color3.fromHex("#4F2C24"), Color3.fromHex("#2C1A28") },
			trans = { 0.84, 0.78, 0.88 },
			rot = -12,
		},
	},
	-- Smoky frosted glass capsule with subtle sage, copper & plum bloom
	smoky = {
		baseBg = Color3.fromHex("#14151A"),
		hoverBg = Color3.fromHex("#1C1D24"),
		strokeGrad = {
			{ 0, Color3.fromHex("#5A6660") },
			{ 0.5, Color3.fromHex("#9A7460") },
			{ 1, Color3.fromHex("#665B78") },
		},
		strokeRot = 0,
		strokeTrans = 0.25,
		hoverGlow = Color3.fromHex("#C89068"),
		text = C.pureWhite,
		hoverText = C.pureWhite,
		ripple = Color3.fromHex("#E5A87E"),
		mesh = {
			{ 0, Color3.fromHex("#273B2E") },
			{ 0.42, Color3.fromHex("#5C3732") },
			{ 0.68, Color3.fromHex("#8F5538") },
			{ 1, Color3.fromHex("#3B334D") },
		},
		meshRot = 14,
		bloom = Color3.fromHex("#E09458"),
		bloomTrans = 0.62,
	},
	-- Luminous pearlescent pastel aurora mesh capsule (dark crisp text)
	primary = {
		baseBg = C.pureWhite,
		hoverBg = C.pureWhite,
		strokeGrad = {
			{ 0, Color3.fromHex("#B4F8FF") },
			{ 0.5, Color3.fromHex("#FFFFFF") },
			{ 1, Color3.fromHex("#F6C0FF") },
		},
		strokeRot = 15,
		strokeTrans = 0.1,
		hoverGlow = Color3.fromHex("#E6B8FF"),
		text = Color3.fromHex("#090A0F"),
		hoverText = Color3.fromHex("#050508"),
		ripple = C.pureWhite,
		mesh = {
			{ 0, Color3.fromHex("#A8F7FF") },
			{ 0.36, Color3.fromHex("#E8FBFF") },
			{ 0.68, Color3.fromHex("#F6EEFA") },
			{ 1, Color3.fromHex("#F0AEFF") },
		},
		meshRot = 12,
		bloom = C.pureWhite,
		bloomTrans = 0.22,
		bold = true,
	},
	-- Vivid electric sky-blue to icy white & warm champagne cream mesh capsule
	ice = {
		baseBg = C.pureWhite,
		hoverBg = C.pureWhite,
		strokeGrad = {
			{ 0, Color3.fromHex("#7EC2FF") },
			{ 0.55, Color3.fromHex("#F4FBFF") },
			{ 1, Color3.fromHex("#F2E4D4") },
		},
		strokeRot = 0,
		strokeTrans = 0.1,
		hoverGlow = Color3.fromHex("#5EB3FF"),
		text = Color3.fromHex("#080B12"),
		hoverText = Color3.fromHex("#04060A"),
		ripple = Color3.fromHex("#7EC2FF"),
		mesh = {
			{ 0, Color3.fromHex("#1982FF") },
			{ 0.34, Color3.fromHex("#5AB3FF") },
			{ 0.68, Color3.fromHex("#DCF2FF") },
			{ 1, Color3.fromHex("#EFE3D5") },
		},
		meshRot = -10,
		bloom = Color3.fromHex("#DFFAFF"),
		bloomTrans = 0.28,
		bold = true,
	},
	-- Electric aqua-mint to pastel orchid-pink luminous capsule
	mint = {
		baseBg = C.pureWhite,
		hoverBg = C.pureWhite,
		strokeGrad = {
			{ 0, Color3.fromHex("#9EFFF9") },
			{ 0.5, Color3.fromHex("#D6FFE8") },
			{ 1, Color3.fromHex("#F7B8FF") },
		},
		strokeRot = 6,
		strokeTrans = 0.08,
		hoverGlow = Color3.fromHex("#78F7E8"),
		text = Color3.fromHex("#080B10"),
		hoverText = Color3.fromHex("#040508"),
		ripple = Color3.fromHex("#80FFEE"),
		mesh = {
			{ 0, Color3.fromHex("#69F5F2") },
			{ 0.42, Color3.fromHex("#9DFFDA") },
			{ 0.74, Color3.fromHex("#DDF7F6") },
			{ 1, Color3.fromHex("#EE96FF") },
		},
		meshRot = 8,
		bloom = C.pureWhite,
		bloomTrans = 0.20,
		bold = true,
	},
	-- Aurora teal + electric violet + deep obsidian cyber mesh capsule
	accent = {
		baseBg = C.pureWhite,
		hoverBg = C.pureWhite,
		strokeGrad = {
			{ 0, Color3.fromHex("#64F0DC") },
			{ 0.48, Color3.fromHex("#A98AFF") },
			{ 1, Color3.fromHex("#56708A") },
		},
		strokeRot = 10,
		strokeTrans = 0.14,
		hoverGlow = Color3.fromHex("#9E7BFF"),
		text = C.pureWhite,
		hoverText = C.pureWhite,
		ripple = C.accentLight,
		mesh = {
			{ 0, Color3.fromHex("#2BC9B6") },
			{ 0.34, Color3.fromHex("#4659D6") },
			{ 0.62, Color3.fromHex("#8648FF") },
			{ 0.86, Color3.fromHex("#192638") },
			{ 1, Color3.fromHex("#1F474C") },
		},
		meshRot = 16,
		bloom = Color3.fromHex("#965EFF"),
		bloomTrans = 0.42,
		bold = true,
	},
	-- Deep obsidian emerald capsule with glowing mint-emerald border & wash
	green = {
		baseBg = Color3.fromHex("#08140F"),
		hoverBg = Color3.fromHex("#0D2118"),
		strokeGrad = {
			{ 0, Color3.fromHex("#5CF2A9") },
			{ 0.5, Color3.fromHex("#1CB86E") },
			{ 1, Color3.fromHex("#7EF7E2") },
		},
		strokeRot = 10,
		strokeTrans = 0.14,
		hoverGlow = C.green,
		text = Color3.fromHex("#62F5AC"),
		hoverText = Color3.fromHex("#A2FFD0"),
		ripple = C.green,
		wash = {
			colors = { Color3.fromHex("#19B86B"), Color3.fromHex("#08140F"), Color3.fromHex("#2CE0C8") },
			trans = { 0.80, 0.96, 0.82 },
			rot = -14,
		},
		bold = true,
	},
}
BUTTON_STYLES.prism = BUTTON_STYLES.default
BUTTON_STYLES.outline = BUTTON_STYLES.rose_prism
BUTTON_STYLES.aurora = BUTTON_STYLES.primary
BUTTON_STYLES.sky = BUTTON_STYLES.ice
BUTTON_STYLES.violet = BUTTON_STYLES.accent
BUTTON_STYLES.cyber = BUTTON_STYLES.accent
BUTTON_STYLES.success = BUTTON_STYLES.green

local function makeColorSeq(stops)
	local kps = {}
	for i, s in ipairs(stops) do
		kps[i] = ColorSequenceKeypoint.new(s[1], s[2])
	end
	return ColorSequence.new(kps)
end

function Elements.Button(section, cfg)
	cfg = normalize(cfg, "Name")
	local actionText = cfg.ActionText
	local toneKey = string.lower(tostring(cfg.ActionTone or cfg.Style or "default"))
	local style = BUTTON_STYLES[toneKey] or BUTTON_STYLES.default
	local chipW = actionText and math.clamp(#tostring(actionText) * 6.9 + 46, 86, 152) or 36
	local btnRowCfg = table.clone(cfg)
	btnRowCfg._rowTone = btnRowCfg.IconTone or toneKey
	btnRowCfg._rightGlowColor = style.hoverGlow or style.bloom
	btnRowCfg._rightGlowPeak = style.mesh and 0.855 or 0.905
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Button", cfg.Description, chipW + 26, btnRowCfg)

	local chip = create("Frame", {
		Name = "ActionChip",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(chipW, 28),
		BackgroundColor3 = style.mesh and C.pureWhite or style.baseBg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, row)
	Util.corner(chip, 99)

	-- Gradient hairline capsule border (UIGradient on #FFFFFF UIStroke)
	local chipStroke = Util.stroke(chip, C.pureWhite, 1.1, style.strokeTrans or 0.1)
	local strokeGrad = create("UIGradient", {
		Rotation = style.strokeRot or 0,
		Color = makeColorSeq(style.strokeGrad),
	}, chipStroke)

	local meshGrad, washLayer, bloomLayer
	if style.mesh then
		local meshBg = create("Frame", {
			Name = "MeshFill",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, chip)
		Util.corner(meshBg, 99)
		meshGrad = create("UIGradient", {
			Rotation = style.meshRot or 10,
			Offset = Vector2.new(0, 0),
			Color = makeColorSeq(style.mesh),
		}, meshBg)

		-- Full-capsule bottom glow (exact concentric UICorner=99, zero square corner leak in Roblox)
		if style.bloom then
			bloomLayer = create("Frame", {
				Name = "MeshBloom",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = C.pureWhite,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, chip)
			Util.corner(bloomLayer, 99)
			local baseB = math.min(0.84, (style.bloomTrans or 0.45) + 0.22)
			create("UIGradient", {
				Rotation = -90,
				Color = ColorSequence.new(style.bloom),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, baseB),
					NumberSequenceKeypoint.new(0.45, math.min(0.96, baseB + 0.24)),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, bloomLayer)
		end
	elseif style.wash then
		washLayer = create("Frame", {
			Name = "GlassWash",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, chip)
		Util.corner(washLayer, 99)
		meshGrad = create("UIGradient", {
			Rotation = style.wash.rot or 0,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, style.wash.colors[1]),
				ColorSequenceKeypoint.new(0.5, style.wash.colors[2]),
				ColorSequenceKeypoint.new(1, style.wash.colors[3]),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, style.wash.trans[1]),
				NumberSequenceKeypoint.new(0.5, style.wash.trans[2]),
				NumberSequenceKeypoint.new(1, style.wash.trans[3]),
			}),
		}, washLayer)
	end

	local iconKey = cfg.ActionIcon or "send"
	local icon, chipLbl
	if actionText then
		chipLbl = label({
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -30, 1, 0),
			Text = tostring(actionText),
			TextSize = 10,
			Font = style.bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
			TextColor3 = style.text,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 4,
		}, chip)
		icon = Icons.create(chip, iconKey, 10, style.text, UDim2.new(1, -15, 0.5, 0), 4)
	else
		icon = Icons.create(chip, iconKey, 12, style.text, UDim2.fromScale(0.5, 0.5), 4)
	end
	local chipScale = create("UIScale", { Name = "PopScale", Scale = 1 }, chip)
	local isHovered = false

	hoverRow(section, row, function(hovered)
		isHovered = hovered
		if hovered then
			Util.playSound("hover")
		end
		if not style.mesh then
			tween(chip, T.Fast, { BackgroundColor3 = hovered and style.hoverBg or style.baseBg })
		end
		tween(chipStroke, T.Fast, {
			Transparency = hovered and 0 or (style.strokeTrans or 0.1),
		})
		tween(strokeGrad, T.Smooth or T.Slow, {
			Rotation = hovered and ((style.strokeRot or 0) + 150) or (style.strokeRot or 0),
		})
		if meshGrad then
			tween(meshGrad, T.Smooth or T.Slow, {
				Offset = hovered and Vector2.new(0.14, 0) or Vector2.new(0, 0),
			})
		end
		icon.setColor(hovered and style.hoverText or style.text, T.Fast)
		if actionText then
			tween(icon.holder, T.Spring or T.Fast, {
				Position = hovered and UDim2.new(1, -12, 0.5, -1) or UDim2.new(1, -15, 0.5, 0),
			})
		else
			tween(icon.holder, T.Spring or T.Fast, {
				Position = hovered and UDim2.new(0.5, 1, 0.5, -1) or UDim2.fromScale(0.5, 0.5),
			})
		end
		if chipLbl then
			tween(chipLbl, T.Fast, { TextColor3 = hovered and style.hoverText or style.text })
		end
	end, rowMeta)

	local object = { Instance = row, Type = "Button", Callback = cfg.Callback }

	function object:Fire()
		Util.playSound("click")
		Util.ripple(row, style.ripple or C.pureWhite, 0.87, 0.34)
		Util.pop(chip, 1.07)
		if rowMeta and rowMeta.stroke then
			rowMeta.stroke.Transparency = 0
			tween(rowMeta.stroke, T.Slow, {
				Transparency = isHovered and 0.02 or (rowMeta.idleStrokeTrans or 0.24),
			})
		end
		safeCall(self.Callback)
	end

	hit.MouseButton1Click:Connect(function()
		object:Fire()
	end)
	hit.MouseButton1Down:Connect(function()
		tween(chipScale, T.Press, { Scale = 0.92 })
		if rowMeta and rowMeta.hoverVeil then
			tween(rowMeta.hoverVeil, T.Press, { BackgroundTransparency = 0 })
		end
		if rowMeta and rowMeta.stroke then
			tween(rowMeta.stroke, T.Press, { Transparency = 0 })
		end
	end)
	hit.MouseButton1Up:Connect(function()
		tween(chipScale, T.Spring or T.Fast, { Scale = 1 })
		if rowMeta and rowMeta.hoverVeil then
			tween(rowMeta.hoverVeil, T.Fast, { BackgroundTransparency = isHovered and 0 or 1 })
		end
		if rowMeta and rowMeta.stroke then
			tween(rowMeta.stroke, T.Fast, { Transparency = isHovered and 0.02 or (rowMeta.idleStrokeTrans or 0.24) })
		end
	end)
	hit.MouseLeave:Connect(function()
		tween(chipScale, T.Fast, { Scale = 1 })
		if rowMeta and rowMeta.hoverVeil then
			tween(rowMeta.hoverVeil, T.Fast, { BackgroundTransparency = isHovered and 0 or 1 })
		end
		if rowMeta and rowMeta.stroke then
			tween(rowMeta.stroke, T.Fast, { Transparency = isHovered and 0.02 or (rowMeta.idleStrokeTrans or 0.24) })
		end
	end)

	return finish(section, cfg, object, row, title, detail)
end

-- Tactile frosted-glass toggle tones (default: warm backlit amber-orange glass matching reference)
local TOGGLE_TONES = {
	amber = {
		coreBright = Color3.fromHex("#FFAF38"),
		core = Color3.fromHex("#FF6B14"),
		coreDeep = Color3.fromHex("#C8440A"),
		mid = Color3.fromHex("#A55A42"),
		rim = Color3.fromHex("#CAC3BE"),
		wellTint = Color3.fromHex("#C9A694"),
		borderOn = Color3.fromHex("#FF9C5E"),
	},
	violet = {
		coreBright = Color3.fromHex("#DFB0FF"),
		core = Color3.fromHex("#9B5CFF"),
		coreDeep = Color3.fromHex("#642AD4"),
		mid = Color3.fromHex("#7D5CA0"),
		rim = Color3.fromHex("#C8C2D4"),
		wellTint = Color3.fromHex("#B39ECA"),
		borderOn = Color3.fromHex("#CFA6FF"),
	},
	green = {
		coreBright = Color3.fromHex("#80FFBE"),
		core = Color3.fromHex("#22D37E"),
		coreDeep = Color3.fromHex("#118A50"),
		mid = Color3.fromHex("#478A6C"),
		rim = Color3.fromHex("#C0CCC6"),
		wellTint = Color3.fromHex("#95BFA8"),
		borderOn = Color3.fromHex("#7CF7BA"),
	},
	aurora = {
		coreBright = Color3.fromHex("#FFC4EC"),
		core = Color3.fromHex("#E65CC8"),
		coreDeep = Color3.fromHex("#992E96"),
		mid = Color3.fromHex("#9C588C"),
		rim = Color3.fromHex("#CFC4CE"),
		wellTint = Color3.fromHex("#C49ABA"),
		borderOn = Color3.fromHex("#F5A6E0"),
	},
	cyan = {
		coreBright = Color3.fromHex("#9CF8FF"),
		core = Color3.fromHex("#25C6F0"),
		coreDeep = Color3.fromHex("#0F7DA6"),
		mid = Color3.fromHex("#4C8296"),
		rim = Color3.fromHex("#C0CBD0"),
		wellTint = Color3.fromHex("#94BAC9"),
		borderOn = Color3.fromHex("#88EEFF"),
	},
}

function Elements.Toggle(section, cfg)
	cfg = normalize(cfg, "Name")
	local toneKey = string.lower(tostring(cfg.Tone or "amber"))
	local tone = TOGGLE_TONES[toneKey] or TOGGLE_TONES.amber
	local togRowCfg = table.clone(cfg)
	togRowCfg._rowTone = togRowCfg.IconTone or toneKey
	togRowCfg._rightGlowColor = tone.mid
	togRowCfg._rightGlowPeak = 0.78
	togRowCfg._rightGlowDynamic = true
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Toggle", cfg.Description, 92, togRowCfg)

	local SLIDE_TWEEN = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	-- Outer recessed matte capsule track (68x28) — every child uses concentric UICorner(99) & strict insets
	-- so NOTHING ever pokes past rounded corners under Roblox's rectangular Frame ClipsDescendants.
	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(68, 28),
		BackgroundColor3 = Color3.fromHex("#0C0C0F"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(track, 99)
	local trackStroke = Util.stroke(track, C.pureWhite, 1.2, 0.10)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#3A3A42")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#1C1C22")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#2E2E36")),
		}),
	}, trackStroke)

	-- Concentric full-pill backlit glow (66x26, UICorner=99 — matches track curve perfectly, zero overflow)
	local coreGlow = create("Frame", {
		Name = "CoreGlow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, track)
	Util.corner(coreGlow, 99)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#0C0C0F")),
			ColorSequenceKeypoint.new(0.38, tone.coreDeep),
			ColorSequenceKeypoint.new(0.56, tone.core),
			ColorSequenceKeypoint.new(0.78, tone.coreBright),
			ColorSequenceKeypoint.new(1, tone.core),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.24, 1),
			NumberSequenceKeypoint.new(0.42, 0.56),
			NumberSequenceKeypoint.new(0.55, 0.14),
			NumberSequenceKeypoint.new(0.76, 0.62),
			NumberSequenceKeypoint.new(1, 0.90),
		}),
	}, coreGlow)

	-- Recessed subtle dark inner ring when OFF for machined depth
	local coreOrb = create("Frame", {
		Name = "CoreOrb",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 34, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, track)
	Util.corner(coreOrb, 99)
	create("UIGradient", {
		Rotation = 15,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.coreBright),
			ColorSequenceKeypoint.new(0.62, tone.core),
			ColorSequenceKeypoint.new(1, tone.coreDeep),
		}),
	}, coreOrb)

	-- Crisp ON / OFF track labels with generous clearance from the crescent & sliding capsule
	local onLbl = label({
		Name = "OnLabel",
		Position = UDim2.fromOffset(5, 0),
		Size = UDim2.fromOffset(18, 28),
		Text = "ON",
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromHex("#ECECF2"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, track)
	local offLbl = label({
		Name = "OffLabel",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 0),
		Size = UDim2.fromOffset(22, 28),
		Text = "OFF",
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromHex("#686872"),
		TextTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, track)

	-- Sliding frosted-glass grip capsule thumb (36x22, strictly 3px inset inside 68x28 track on all sides)
	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(36, 22),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, track)
	Util.corner(knob, 99)
	local knobGrad = create("UIGradient", {
		Rotation = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#565660")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#32323A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#232329")),
		}),
	}, knob)
	local knobStroke = Util.stroke(knob, C.pureWhite, 1.0, 0.24)
	local knobStrokeGrad = create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#B8B8C2")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#50505A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#84848E")),
		}),
	}, knobStroke)
	local knobScale = create("UIScale", { Name = "PopScale", Scale = 1 }, knob)

	-- Concentric full-pill top glass rim highlight (UICorner=99 — zero square top corners!)
	local topSheen = create("Frame", {
		Name = "TopSheen",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, knob)
	Util.corner(topSheen, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.36, 0.96),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topSheen)

	-- Crisp 3x3 tactile micro-dot grip matrix (2px dots w/ clean 2px gaps so they stay sharp on mobile)
	local grip = create("Frame", {
		Name = "GripDots",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 20, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, knob)
	local gripDots = {}
	for r = 0, 2 do
		for c = 0, 2 do
			local d = create("Frame", {
				Position = UDim2.fromOffset(c * 4, r * 4),
				Size = UDim2.fromOffset(2, 2),
				BackgroundColor3 = C.pureWhite,
				BackgroundTransparency = 0.60,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, grip)
			Util.corner(d, 99)
			table.insert(gripDots, d)
		end
	end

	-- Circular recessed finger-well indent (14x14, 4px inset top & bottom inside 22px knob)
	local well = create("Frame", {
		Name = "FingerWell",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, knob)
	Util.corner(well, 99)
	local wellGrad = create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#28282E")),
			ColorSequenceKeypoint.new(0.55, Color3.fromHex("#3C3C44")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#6C6C76")),
		}),
	}, well)
	local wellStroke = Util.stroke(well, C.pureWhite, 0.9, 0.56)

	local object = { Instance = row, Type = "Toggle", Value = cfg.Default == true, Callback = cfg.Callback }

	local function render(animate)
		local isOn = object.Value
		local info = animate and T.Fast or nil
		local slideInfo = animate and SLIDE_TWEEN or nil

		tween(coreGlow, info, { BackgroundTransparency = isOn and 0 or 1 })
		tween(coreOrb, slideInfo, {
			BackgroundTransparency = isOn and 0.04 or 1,
			Position = isOn and UDim2.new(0, 34, 0.5, 0) or UDim2.new(0, 22, 0.5, 0),
		})
		tween(onLbl, info, { TextTransparency = isOn and 0.04 or 1 })
		tween(offLbl, info, { TextTransparency = isOn and 1 or 0.08 })
		tween(knob, slideInfo, {
			Position = isOn and UDim2.new(0, 29, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		})
		tween(grip, slideInfo, {
			Position = isOn and UDim2.new(0, 6, 0.5, 0) or UDim2.new(0, 20, 0.5, 0),
		})
		tween(well, slideInfo, {
			Position = isOn and UDim2.new(0, 18, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
			BackgroundTransparency = isOn and 0.18 or 0.28,
		})
		tween(wellStroke, info, { Transparency = isOn and 0.34 or 0.58 })
		tween(knobStroke, info, { Transparency = isOn and 0.14 or 0.28 })

		if isOn then
			knobGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tone.core),
				ColorSequenceKeypoint.new(0.44, tone.mid),
				ColorSequenceKeypoint.new(0.82, tone.rim),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#E6E1DE")),
			})
			knobStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tone.borderOn),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#EAE6E4")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#8A766C")),
			})
			wellGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tone.mid),
				ColorSequenceKeypoint.new(0.55, tone.wellTint),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#E5DFDA")),
			})
		else
			knobGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#5A5A64")),
				ColorSequenceKeypoint.new(0.48, Color3.fromHex("#32323A")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#222228")),
			})
			knobStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#A8A8B2")),
				ColorSequenceKeypoint.new(0.5, Color3.fromHex("#464650")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#70707A")),
			})
			wellGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#222228")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#36363E")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#666670")),
			})
		end

		for _, d in ipairs(gripDots) do
			d.BackgroundTransparency = isOn and 0.38 or 0.64
		end

		if rowMeta and rowMeta.setActiveGlow then
			rowMeta.setActiveGlow(isOn, tone.mid, animate)
		end

		if animate then
			knobScale.Scale = 0.94
			tween(knobScale, SLIDE_TWEEN, { Scale = 1 })
		end
	end

	function object:SetValue(value, silent)
		value = value == true
		if value == self.Value then
			return
		end
		self.Value = value
		render(true)
		if not silent then
			Util.playSound(value and "toggleOn" or "toggleOff")
			safeCall(self.Callback, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	render(false)
	hoverRow(section, row, function(hovered)
		if hovered then
			Util.playSound("hover")
		end
		tween(trackStroke, T.Fast, { Transparency = hovered and 0 or 0.14 })
	end, rowMeta)

	hit.MouseButton1Click:Connect(function()
		Util.ripple(row, object.Value and C.pureWhite or tone.coreBright, 0.90, 0.34)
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

	return finish(section, cfg, object, frame, text, nil)
end

-- Luminous capsule slider palettes (default: iridescent lavender-violet matching reference)
local SLIDER_TONES = {
	violet = {
		eyebrow = Color3.fromHex("#C8B4F2"),
		trackL = Color3.fromHex("#30204A"),
		trackR = Color3.fromHex("#1C132D"),
		fillL = Color3.fromHex("#3B2163"),
		fillR = Color3.fromHex("#884CE8"),
		glow = Color3.fromHex("#C982FF"),
		thumbA = Color3.fromHex("#FFE8FF"),
		thumbB = Color3.fromHex("#F1B3FF"),
		thumbC = Color3.fromHex("#BF78FF"),
		thumbD = Color3.fromHex("#8A42FA"),
		rim = Color3.fromHex("#F7DEFF"),
	},
	aurora = {
		eyebrow = Color3.fromHex("#F2BAE4"),
		trackL = Color3.fromHex("#421E3D"),
		trackR = Color3.fromHex("#22122A"),
		fillL = Color3.fromHex("#5A2256"),
		fillR = Color3.fromHex("#E062BE"),
		glow = Color3.fromHex("#F79CE0"),
		thumbA = Color3.fromHex("#FFF0FA"),
		thumbB = Color3.fromHex("#FFBAE8"),
		thumbC = Color3.fromHex("#DF76E8"),
		thumbD = Color3.fromHex("#9E48F0"),
		rim = Color3.fromHex("#FFE0F6"),
	},
	cyan = {
		eyebrow = Color3.fromHex("#9EEEF8"),
		trackL = Color3.fromHex("#133642"),
		trackR = Color3.fromHex("#0D1F28"),
		fillL = Color3.fromHex("#134B60"),
		fillR = Color3.fromHex("#2CC8F2"),
		glow = Color3.fromHex("#70EBFF"),
		thumbA = Color3.fromHex("#ECFEFF"),
		thumbB = Color3.fromHex("#9AF6FF"),
		thumbC = Color3.fromHex("#4AD2FF"),
		thumbD = Color3.fromHex("#2288F5"),
		rim = Color3.fromHex("#D4FBFF"),
	},
	amber = {
		eyebrow = Color3.fromHex("#F8CAA0"),
		trackL = Color3.fromHex("#402412"),
		trackR = Color3.fromHex("#22140C"),
		fillL = Color3.fromHex("#613211"),
		fillR = Color3.fromHex("#F07622"),
		glow = Color3.fromHex("#FFA04A"),
		thumbA = Color3.fromHex("#FFF3E2"),
		thumbB = Color3.fromHex("#FFCA8A"),
		thumbC = Color3.fromHex("#FF8F3C"),
		thumbD = Color3.fromHex("#E05412"),
		rim = Color3.fromHex("#FFE5C4"),
	},
	green = {
		eyebrow = Color3.fromHex("#A2F2C8"),
		trackL = Color3.fromHex("#123624"),
		trackR = Color3.fromHex("#0B1F16"),
		fillL = Color3.fromHex("#155436"),
		fillR = Color3.fromHex("#2AD680"),
		glow = Color3.fromHex("#6EFFB4"),
		thumbA = Color3.fromHex("#E8FFF2"),
		thumbB = Color3.fromHex("#9AFFC8"),
		thumbC = Color3.fromHex("#42E696"),
		thumbD = Color3.fromHex("#14A862"),
		rim = Color3.fromHex("#D0FFE6"),
	},
}

function Elements.Slider(section, cfg)
	cfg = normalize(cfg, "Name")
	local toneKey = string.lower(tostring(cfg.Tone or "violet"))
	local tone = SLIDER_TONES[toneKey] or SLIDER_TONES.violet
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	rowCfg._rowTone = rowCfg.IconTone or toneKey
	rowCfg._rightGlowColor = tone.glow
	rowCfg._rightGlowPeak = 0.895
	local row, hit, title, detail, info, rowMeta = createRow(section, cfg.Name or "Slider", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -92, 0, 18)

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

	-- Optional subtle tinted uppercase eyebrow tag beside / style polish
	if cfg.Eyebrow then
		title.Text = tostring(cfg.Eyebrow):upper()
		title.TextSize = 9
		title.Font = Enum.Font.GothamBold
		title.TextColor3 = tone.eyebrow
		if detail then
			detail.TextSize = 14
			detail.Font = Enum.Font.GothamBold
			detail.TextColor3 = C.pureWhite
		end
	end

	local valueBadge = create("Frame", {
		Name = "ValueBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 9),
		Size = UDim2.fromOffset(58, 22),
		BackgroundColor3 = Color3.fromHex("#100D16"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(valueBadge, 99)
	local badgeStroke = Util.stroke(valueBadge, tone.glow, 1, 0.62)

	local valueLabel = label({
		Name = "Value",
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	}, valueBadge)

	-- Fixed-height drag region housing the dark translucent pill track + luminous orb capsule
	local holder = create("TextButton", {
		Name = "Drag",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
	}, info)

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 15),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, holder)
	Util.corner(track, 99)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.trackL),
			ColorSequenceKeypoint.new(1, tone.trackR),
		}),
	}, track)
	local trackStroke = Util.stroke(track, tone.glow, 1, 0.84)

	-- Active subtle glowing track fill up to thumb
	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, track)
	Util.corner(fill, 99)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.fillL),
			ColorSequenceKeypoint.new(0.75, tone.fillR),
			ColorSequenceKeypoint.new(1, tone.glow),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.32),
			NumberSequenceKeypoint.new(0.85, 0.14),
			NumberSequenceKeypoint.new(1, 0.04),
		}),
	}, fill)

	-- Concentric full-pill trailing bloom (UIGradient.Offset tracks thumb — zero rounded-end overflow in Roblox)
	local THUMB_W = 26
	local trailGlow = create("Frame", {
		Name = "TrailGlow",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, track)
	Util.corner(trailGlow, 99)
	local trailGrad = create("UIGradient", {
		Rotation = 0,
		Offset = Vector2.new(-0.5, 0),
		Color = ColorSequence.new(tone.glow),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.36, 1),
			NumberSequenceKeypoint.new(0.45, 0.68),
			NumberSequenceKeypoint.new(0.50, 0.16),
			NumberSequenceKeypoint.new(0.55, 0.66),
			NumberSequenceKeypoint.new(0.66, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, trailGlow)

	-- Ultra-soft outer ambient aura around the capsule thumb
	local outerHalo = create("Frame", {
		Name = "ThumbHalo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, THUMB_W * 0.5, 0.5, 0),
		Size = UDim2.fromOffset(36, 22),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, holder)
	Util.corner(outerHalo, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(tone.glow),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.32, 0.88),
			NumberSequenceKeypoint.new(0.5, 0.80),
			NumberSequenceKeypoint.new(0.68, 0.88),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, outerHalo)

	-- Iridescent luminous glass capsule thumb (26x17 full pill)
	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, THUMB_W * 0.5, 0.5, 0),
		Size = UDim2.fromOffset(THUMB_W, 17),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 4,
	}, holder)
	Util.corner(knob, 99)
	create("UIGradient", {
		Rotation = 26,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.thumbA),
			ColorSequenceKeypoint.new(0.38, tone.thumbB),
			ColorSequenceKeypoint.new(0.72, tone.thumbC),
			ColorSequenceKeypoint.new(1, tone.thumbD),
		}),
	}, knob)
	Util.stroke(knob, tone.rim, 1.0, 0.24)

	-- Pearl inner specular glow highlight on left side of the capsule
	local spec = create("Frame", {
		Name = "Specular",
		Position = UDim2.fromOffset(2, 1),
		Size = UDim2.fromOffset(12, 10),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, knob)
	Util.corner(spec, 99)
	create("UIGradient", {
		Rotation = 45,
		Color = ColorSequence.new(C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.34),
			NumberSequenceKeypoint.new(0.7, 0.82),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, spec)

	local function snap(value)
		value = math.clamp(value, min, max)
		value = math.floor((value - min) / increment + 0.5) * increment + min
		return math.clamp(tonumber(string.format("%." .. decimals .. "f", value)), min, max)
	end

	local object = { Instance = row, Type = "Slider", Callback = cfg.Callback }
	object.Value = snap(cfg.Default or min)

	local function thumbPosFor(alpha)
		local half = THUMB_W * 0.5
		-- Interpolate offset cleanly from +half (at alpha=0) to -half (at alpha=1) so thumb stays inside track at any width
		return UDim2.new(alpha, half * (1 - 2 * alpha), 0.5, 0)
	end

	local function render(animate)
		local alpha = max == min and 0 or (object.Value - min) / (max - min)
		local infoAnim = animate and T.Fast or nil
		local pos = thumbPosFor(alpha)
		fill.Visible = alpha > 0.005
		tween(fill, infoAnim, { Size = UDim2.new(alpha, THUMB_W * (1 - alpha) * 0.45, 1, 0) })
		tween(knob, infoAnim, { Position = pos })
		tween(trailGrad, infoAnim, { Offset = Vector2.new(alpha - 0.5, 0) })
		tween(outerHalo, infoAnim, { Position = pos })
		local str = string.format("%." .. decimals .. "f", object.Value) .. suffix
		valueLabel.Text = str
		valueBadge.Size = UDim2.fromOffset(math.clamp(#str * 7 + 18, 44, 92), 22)
	end

	function object:SetValue(value, silent, instant)
		value = snap(tonumber(value) or self.Value)
		if value == self.Value then
			return
		end
		self.Value = value
		render(not instant)
		if not silent then
			local alpha = max == min and 0 or (value - min) / (max - min)
			Util.playSound("slider", 0.84 + alpha * 0.54)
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
		local usable = math.max(1, width - THUMB_W)
		local alpha = math.clamp((positionX - (track.AbsolutePosition.X + THUMB_W * 0.5)) / usable, 0, 1)
		object:SetValue(min + (max - min) * alpha, false, true)
	end

	holder.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			section.Region.ScrollingEnabled = false
			tween(knob, T.Spring or T.Fast, { Size = UDim2.fromOffset(THUMB_W + 4, 19) })
			tween(outerHalo, T.Fast, { Size = UDim2.fromOffset(48, 26) })
			tween(badgeStroke, T.Fast, { Transparency = 0.12 })
			tween(trackStroke, T.Fast, { Transparency = 0.55 })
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
			tween(knob, T.Spring or T.Fast, { Size = UDim2.fromOffset(THUMB_W, 17) })
			tween(outerHalo, T.Fast, { Size = UDim2.fromOffset(36, 22) })
			tween(badgeStroke, T.Fast, { Transparency = 0.62 })
			tween(trackStroke, T.Fast, { Transparency = 0.84 })
		end
	end))

	render(false)
	hoverRow(section, row, function(hovered)
		if hovered then
			Util.playSound("hover")
		end
		if not dragging then
			tween(trackStroke, T.Fast, { Transparency = hovered and 0.66 or 0.84 })
		end
	end, rowMeta)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Dropdown(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, hit, title, detail, info, rowMeta = createRow(section, cfg.Name or "Dropdown", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -196, 0, 18)
	hit.Size = UDim2.new(1, 0, 0, 44)

	local multi = cfg.Multi == true
	local options = table.clone(cfg.Options or {})
	local selected = {}
	local items = {}

	local object = { Instance = row, Type = "Dropdown", Callback = cfg.Callback, Multi = multi, Opened = false }

	local selectPill = create("Frame", {
		Name = "SelectPill",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(184, 30),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(selectPill, 9)
	local pillStroke = Util.stroke(selectPill, Color3.fromHex("#262626"), 1, 0)

	local valueLabel = label({
		Name = "Value",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -30, 1, 0),
		Text = "",
		TextSize = 11,
		Font = Enum.Font.GothamMedium,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, selectPill)

	local arrow = Icons.create(selectPill, "chevdown", 12, C.secondary, UDim2.new(1, -12, 0.5, 0), 3)

	local list = create("Frame", {
		Name = "List",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		Visible = false,
	}, info)
	Util.corner(list, 9)
	local listStroke = Util.stroke(list, Color3.fromHex("#242424"), 1)
	Util.padding(list, 5, 5, 5, 5)
	Util.list(list, 2)

	local searchQuery = ""
	local useSearch = cfg.Searchable == true or (cfg.Searchable ~= false and #options >= 8)
	local searchWrap, searchInput
	local function applySearchFilter()
		local q = string.lower(searchQuery or "")
		for option, item in items do
			item.button.Visible = (q == "") or (string.find(string.lower(tostring(option)), q, 1, true) ~= nil)
		end
	end
	if useSearch then
		searchWrap = create("Frame", {
			Name = "SearchWrap",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = Color3.fromHex("#0D0D0D"),
			BorderSizePixel = 0,
		}, list)
		Util.corner(searchWrap, 7)
		Util.stroke(searchWrap, Color3.fromHex("#252525"), 1)
		Icons.create(searchWrap, "search", 11, C.secondary, UDim2.new(0, 13, 0.5, 0), 2)
		searchInput = create("TextBox", {
			Name = "FilterInput",
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -32, 1, 0),
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			Text = "",
			PlaceholderText = cfg.SearchPlaceholder or "Filter options...",
			PlaceholderColor3 = C.muted,
			TextColor3 = C.text,
			TextSize = 11,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, searchWrap)
		searchInput:GetPropertyChangedSignal("Text"):Connect(function()
			searchQuery = searchInput.Text
			applySearchFilter()
		end)
	end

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
			tween(item.dot, T.Spring or T.Fast, {
				BackgroundTransparency = on and 0 or 1,
				Size = on and UDim2.fromOffset(6, 6) or UDim2.fromOffset(2, 2),
			})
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
		list.BackgroundTransparency = 0.4
		listStroke.Transparency = 0.8
		tween(list, T.Fast, { BackgroundTransparency = 0 })
		tween(listStroke, T.Fast, { Transparency = 0 })
		tween(arrow.holder, T.Spring or T.Slow, { Rotation = 180 })
		tween(pillStroke, T.Fast, { Color = C.accentLight })
	end

	function object:Close()
		self.Opened = false
		list.Visible = false
		tween(arrow.holder, T.Spring or T.Slow, { Rotation = 0 })
		tween(pillStroke, T.Fast, { Color = Color3.fromHex("#262626"), Transparency = 0 })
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
		local val = object:GetValue()
		safeCall(object.Callback, val)
		if object._notifyChanged then
			object:_notifyChanged(val)
		end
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
				tween(text, T.Fast, { Position = UDim2.fromOffset(13, 0) })
			end)
			button.MouseLeave:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 1 })
				tween(text, T.Fast, { Position = UDim2.fromOffset(10, 0) })
			end)
			button.MouseButton1Click:Connect(function()
				Util.playSound("dropdown")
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

	function object:SetOptions(newOptions, keepSelection)
		options = table.clone(newOptions or {})
		if keepSelection == false then
			selected = {}
		else
			local valid = {}
			for _, option in options do
				valid[option] = selected[option]
			end
			selected = valid
		end
		build()
		applySearchFilter()
		refreshText()
	end

	function object:Refresh(newOptions, keepSelection)
		self:SetOptions(newOptions, keepSelection)
	end

	function object:Clear(silent)
		selected = {}
		refreshText()
		refreshMarks()
		if not silent then
			local val = self:GetValue()
			safeCall(self.Callback, val)
			if self._notifyChanged then
				self:_notifyChanged(val)
			end
		end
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
	hoverRow(section, row, function(hovered)
		if not object.Opened then
			tween(pillStroke, T.Fast, { Color = hovered and Color3.fromHex("#3D3D3D") or Color3.fromHex("#262626") })
		end
	end, rowMeta)

	hit.MouseButton1Click:Connect(function()
		if object.Opened then
			Util.playSound("close")
			object:Close()
		else
			Util.playSound("open")
			object:Open()
		end
	end)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Input(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Input", cfg.Description, 200, cfg)

	local box = create("TextBox", {
		Name = "Box",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(184, 30),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Text = cfg.Default and tostring(cfg.Default) or "",
		PlaceholderText = cfg.Placeholder or "",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.text,
		TextSize = 11,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		ZIndex = 2,
	}, row)
	Util.corner(box, 9)
	Util.padding(box, 0, 10, 0, 10)
	local stroke = Util.stroke(box, Color3.fromHex("#262626"), 1, 0)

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
		tween(stroke, T.Fast, { Color = Color3.fromHex("#4A4A4A"), Transparency = 0 })
		tween(box, T.Fast, { BackgroundColor3 = Color3.fromHex("#0C0C0C") })
	end)

	box.FocusLost:Connect(function(enterPressed)
		tween(stroke, T.Fast, { Color = Color3.fromHex("#262626"), Transparency = 0 })
		tween(box, T.Fast, { BackgroundColor3 = Color3.fromHex("#070707") })
		local changed = object.Value ~= box.Text
		object.Value = box.Text
		safeCall(object.Callback, box.Text, enterPressed)
		if changed and object._notifyChanged then
			object:_notifyChanged(box.Text)
		end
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

	hoverRow(section, row, nil, rowMeta)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Keybind(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Keybind", cfg.Description, 110, cfg)

	local button = create("TextButton", {
		Name = "Key",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(50, 28),
		BackgroundColor3 = Color3.fromHex("#070707"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(button, 8)
	local stroke = Util.stroke(button, Color3.fromHex("#2B2B2B"), 1, 0)

	local text = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 11,
		Font = Enum.Font.Code,
		TextColor3 = C.pureWhite,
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
		local labelStr = listening and "..." or (object.Value and object.Value.Name or "None")
		text.Text = labelStr
		button.Size = UDim2.fromOffset(math.clamp(#labelStr * 8 + 22, 34, 96), 26)
		tween(text, T.Fast, { TextColor3 = listening and C.accentLight or C.pureWhite })
		tween(stroke, T.Fast, { Color = listening and C.accent or Color3.fromHex("#343434") })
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
		Util.pop(button, 1.15)
		if not silent then
			safeCall(self.Changed, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	local function startListening()
		Util.playSound("click")
		listening = true
		render()
		Util.pop(button, 1.08)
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
			Util.pop(button, 1.16)
			safeCall(object.Callback)
		end
	end))

	render()
	hoverRow(section, row, nil, rowMeta)

	object.Type = "Keybind"
	object.Name = cfg.Name or "Keybind"
	local res = finish(section, cfg, object, row, title, detail)
	if section.Window and type(section.Window._registerKeybind) == "function" then
		section.Window:_registerKeybind(res)
		res:OnChanged(function()
			if section.Window and type(section.Window._refreshKeybindList) == "function" then
				section.Window:_refreshKeybindList()
			end
		end)
	end
	return res
end

function Elements.Paragraph(section, cfg)
	cfg = type(cfg) == "string" and { Title = "Info", Content = cfg } or cfg or {}
	section.counter = section.counter + 1

	local fg, bg, br, washCol = resolveTone(cfg.Tone)
	local railColor = cfg.Color or (cfg.Tone and fg or Color3.fromHex("#DCDDE6"))
	local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
	local hasBadge = cfg.Badge ~= nil and cfg.Badge ~= ""

	local row = create("Frame", {
		Name = "Paragraph",
		LayoutOrder = section.counter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, section.Body)
	Util.corner(row, 13)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#111111")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#0B0B0B")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#070707")),
		}),
	}, row)
	local pWash = create("Frame", {
		Name = "ToneWash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(pWash, 13)
	create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.pureWhite),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#080808")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.96),
			NumberSequenceKeypoint.new(0.32, 0.988),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, pWash)
	local pStroke = Util.stroke(row, C.pureWhite, 1, 0.14)
	create("UIGradient", {
		Rotation = 16,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#363636")),
			ColorSequenceKeypoint.new(0.35, Color3.fromHex("#232323")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#161616")),
		}),
	}, pStroke)
	Util.topHighlight(row, 0.72, 4)

	-- Crisp left accent bar inside callout
	local rail = create("Frame", {
		Name = "AccentRail",
		Position = UDim2.new(0, 6, 0, 10),
		Size = UDim2.new(0, 2, 1, -20),
		BackgroundColor3 = railColor,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(rail, 99)

	local leftPad = 18
	if hasIcon then
		local iconBox = create("Frame", {
			Name = "IconTile",
			Position = UDim2.fromOffset(16, 11),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = bg,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, row)
		Util.corner(iconBox, 7)
		Util.stroke(iconBox, br, 1, cfg.Tone and 0.6 or 0.25)
		Icons.create(iconBox, cfg.Icon, 12, fg, UDim2.fromScale(0.5, 0.5), 4)
		leftPad = 52
	end

	local badgeW = 0
	if hasBadge then
		local bfg, bbg, bbr = resolveTone(cfg.BadgeTone or cfg.Tone)
		local bStr = tostring(cfg.Badge)
		badgeW = math.clamp(#bStr * 6.4 + 20, 46, 92)
		local pill = create("Frame", {
			Name = "Badge",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 10),
			Size = UDim2.fromOffset(badgeW, 20),
			BackgroundColor3 = bbg,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, row)
		Util.corner(pill, 99)
		Util.stroke(pill, bbr, 1, (cfg.BadgeTone or cfg.Tone) and 0.62 or 0.25)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = bStr,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextColor3 = bfg,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 4,
		}, pill)
	end

	local contentBox = create("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, row)
	Util.padding(contentBox, 11, 14, 12, leftPad)
	Util.list(contentBox, 3)

	local title = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, badgeW > 0 and -(badgeW + 8) or 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Title or "",
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = cfg.Title ~= nil and cfg.Title ~= "",
	}, contentBox)

	local body = label({
		Name = "Content",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Content or "",
		TextSize = 11,
		Font = Enum.Font.Gotham,
		TextColor3 = Color3.fromHex("#8B8B8B"),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, contentBox)

	section.maid:Give(section.Window.Hover:Register(row, section.Region, function(hovered)
		tween(pStroke, T.Fast, { Color = hovered and Color3.fromHex("#3A3A3A") or Color3.fromHex("#282828") })
	end, nil))

	local object = { Instance = row, Type = "Paragraph" }
	function object:SetTitle(text)
		title.Text = tostring(text or "")
		title.Visible = title.Text ~= ""
	end
	function object:SetContent(text)
		body.Text = tostring(text or "")
	end
	return finish(section, cfg, object, row, title, body)
end

function Elements.Divider(section, text)
	section.counter = section.counter + 1
	local hasText = type(text) == "string" and text ~= ""
	local frame = create("Frame", {
		Name = "Divider",
		LayoutOrder = section.counter,
		Size = UDim2.new(1, 0, 0, hasText and 20 or 10),
		BackgroundTransparency = 1,
	}, section.Body)

	if hasText then
		local lbl = label({
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = string.upper(text),
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			TextColor3 = Color3.fromHex("#686868"),
		}, frame)
		local lineX = math.clamp(#text * 6.5 + 16, 48, 180)
		local dLine = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, lineX, 0.5, 0),
			Size = UDim2.new(1, -(lineX + 4), 0, 1),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
		}, frame)
		create("UIGradient", {
			Color = ColorSequence.new(Color3.fromHex("#242424")),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(0.72, 0.42),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, dLine)
		return { Instance = frame, Label = lbl, Type = "Divider" }
	end

	local fLine = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.new(1, -8, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
	}, frame)
	create("UIGradient", {
		Color = ColorSequence.new(Color3.fromHex("#242424")),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.14, 0.25),
			NumberSequenceKeypoint.new(0.86, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, fLine)
	return { Instance = frame, Type = "Divider" }
end

-- Helper: convert Color3 <-> HSV & #RRGGBB (pure math fallback safe for any Luau VM)
local function color3ToHSV(col)
	local r, g, b = col.R or 0, col.G or 0, col.B or 0
	local maxC = math.max(r, g, b)
	local minC = math.min(r, g, b)
	local delta = maxC - minC
	local h = 0
	if delta > 1e-5 then
		if maxC == r then
			h = ((g - b) / delta) % 6
		elseif maxC == g then
			h = ((b - r) / delta) + 2
		else
			h = ((r - g) / delta) + 4
		end
		h = h / 6
		if h < 0 then
			h = h + 1
		end
	end
	local s = maxC > 1e-5 and (delta / maxC) or 0
	return h, s, maxC
end

local function hsvToColor3(h, s, v)
	h = (h or 0) % 1
	s = math.clamp(s or 0, 0, 1)
	v = math.clamp(v or 0, 0, 1)
	local c = v * s
	local x = c * (1 - math.abs(((h * 6) % 2) - 1))
	local m = v - c
	local r, g, b = 0, 0, 0
	local seg = math.floor(h * 6) % 6
	if seg == 0 then
		r, g, b = c, x, 0
	elseif seg == 1 then
		r, g, b = x, c, 0
	elseif seg == 2 then
		r, g, b = 0, c, x
	elseif seg == 3 then
		r, g, b = 0, x, c
	elseif seg == 4 then
		r, g, b = x, 0, c
	else
		r, g, b = c, 0, x
	end
	return Color3.new(r + m, g + m, b + m)
end

local function color3ToHex(col)
	return string.format(
		"#%02X%02X%02X",
		math.clamp(math.floor((col.R or 0) * 255 + 0.5), 0, 255),
		math.clamp(math.floor((col.G or 0) * 255 + 0.5), 0, 255),
		math.clamp(math.floor((col.B or 0) * 255 + 0.5), 0, 255)
	)
end

local function parseColorInput(val)
	if type(val) == "string" then
		local clean = val:gsub("^#", ""):gsub("%s+", "")
		if #clean == 6 and clean:match("^[0-9a-fA-F]+$") then
			return Color3.fromHex(clean)
		end
	elseif type(val) == "table" and type(val.__color) == "string" then
		return parseColorInput(val.__color)
	elseif typeof(val) == "Color3" or (type(val) == "table" and val._t == "Color3") then
		return val
	end
	return nil
end

local COLOR_PRESETS = {
	"#8B5CF6", "#EC5CD8", "#49A8FF", "#45F0C2",
	"#35D878", "#FF9B38", "#EBCB48", "#F16D79",
	"#EF4444", "#FFFFFF", "#9CA3AF", "#262626",
}

-- Pure native HSV ColorPicker (0 external images, full presets + 3 UIGradient sliders + Hex input)
function Elements.ColorPicker(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, hit, title, detail, info, rowMeta = createRow(section, cfg.Name or "Color", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -126, 0, 18)
	hit.Size = UDim2.new(1, 0, 0, 52)

	local initial = parseColorInput(cfg.Default) or C.accent
	local curH, curS, curV = color3ToHSV(initial)

	-- Right preview chip (#RRGGBB + glowing rounded swatch)
	local previewChip = create("TextButton", {
		Name = "ColorChip",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(108, 30),
		BackgroundColor3 = Color3.fromHex("#070707"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(previewChip, 9)
	local chipStroke = Util.stroke(previewChip, Color3.fromHex("#282828"), 1)

	local swatch = create("Frame", {
		Name = "Swatch",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.fromOffset(22, 18),
		BackgroundColor3 = initial,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, previewChip)
	Util.corner(swatch, 6)
	Util.stroke(swatch, C.pureWhite, 1, 0.55)

	local chipHex = label({
		Name = "HexReadout",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Text = color3ToHex(initial),
		TextSize = 10,
		Font = Enum.Font.Code,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, previewChip)

	-- Collapsible inline picker panel
	local panel = create("Frame", {
		Name = "PickerPanel",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#060606"),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
	}, info)
	Util.corner(panel, 10)
	Util.stroke(panel, Color3.fromHex("#222222"), 1)
	Util.padding(panel, 10, 10, 10, 10)
	Util.list(panel, 8)

	-- 12 curated quick-preset dots
	local presetRow = create("Frame", {
		Name = "Presets",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
	}, panel)
	Util.hlist(presetRow, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Left)

	local presets = type(cfg.Presets) == "table" and #cfg.Presets > 0 and cfg.Presets or COLOR_PRESETS
	local object = {
		Instance = row,
		Type = "ColorPicker",
		Value = initial,
		Opened = false,
		Callback = cfg.Callback,
	}

	local hueThumb, satThumb, valThumb, satGrad, valGrad, hexBox
	local hueValLbl, satValLbl, valValLbl

	local function syncVisuals()
		local col = hsvToColor3(curH, curS, curV)
		object.Value = col
		local hexStr = color3ToHex(col)
		swatch.BackgroundColor3 = col
		chipHex.Text = hexStr
		if hexBox and not hexBox:IsFocused() then
			hexBox.Text = hexStr
		end
		local pureHue = hsvToColor3(curH, 1, 1)
		if satGrad then
			satGrad.Color = ColorSequence.new(hsvToColor3(curH, 0, curV), hsvToColor3(curH, 1, curV))
		end
		if valGrad then
			valGrad.Color = ColorSequence.new(Color3.fromHex("#000000"), hsvToColor3(curH, curS, 1))
		end
		if hueThumb then
			hueThumb.Position = UDim2.new(math.clamp(curH, 0, 1), 0, 0.5, 0)
			hueThumb.BackgroundColor3 = pureHue
		end
		if satThumb then
			satThumb.Position = UDim2.new(math.clamp(curS, 0, 1), 0, 0.5, 0)
			satThumb.BackgroundColor3 = col
		end
		if valThumb then
			valThumb.Position = UDim2.new(math.clamp(curV, 0, 1), 0, 0.5, 0)
			valThumb.BackgroundColor3 = col
		end
		if hueValLbl then
			hueValLbl.Text = tostring(math.floor(curH * 360 + 0.5)) .. "°"
		end
		if satValLbl then
			satValLbl.Text = tostring(math.floor(curS * 100 + 0.5)) .. "%"
		end
		if valValLbl then
			valValLbl.Text = tostring(math.floor(curV * 100 + 0.5)) .. "%"
		end
	end

	local function buildChannelBar(order, tag, colorSeq, onDrag)
		local wrap = create("Frame", {
			Name = "Chan_" .. tag,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
		}, panel)
		label({
			Size = UDim2.fromOffset(18, 18),
			Text = tag,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.secondary,
		}, wrap)
		local readLbl = label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(36, 18),
			Text = "0",
			TextSize = 10,
			Font = Enum.Font.Code,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, wrap)
		local bar = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 22, 0.5, 0),
			Size = UDim2.new(1, -64, 0, 10),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
		}, wrap)
		Util.corner(bar, 99)
		Util.stroke(bar, Color3.fromHex("#2C2C2C"), 1, 0.25)
		local grad = create("UIGradient", { Color = colorSeq }, bar)
		local thumb = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, bar)
		Util.corner(thumb, 99)
		Util.stroke(thumb, C.pureWhite, 2, 0)

		local dragging = false
		local function applyX(px)
			local w = math.max(1, bar.AbsoluteSize.X)
			local a = math.clamp((px - bar.AbsolutePosition.X) / w, 0, 1)
			onDrag(a)
			syncVisuals()
			safeCall(object.Callback, object.Value)
			if object._notifyChanged then
				object:_notifyChanged(object.Value)
			end
		end
		bar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				if section.Region and section.Region.Parent then
					section.Region.ScrollingEnabled = false
				end
				applyX(inp.Position.X)
			end
		end)
		section.maid:Give(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				applyX(inp.Position.X)
			end
		end))
		section.maid:Give(UserInputService.InputEnded:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				if section.Region and section.Region.Parent then
					section.Region.ScrollingEnabled = true
				end
			end
		end))
		return thumb, grad, readLbl
	end

	for idx, hexPreset in ipairs(presets) do
		local pCol = parseColorInput(hexPreset) or C.accent
		local dot = create("TextButton", {
			Name = "Preset_" .. idx,
			LayoutOrder = idx,
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = pCol,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, presetRow)
		Util.corner(dot, 99)
		Util.stroke(dot, C.pureWhite, 1, 0.58)
		dot.MouseButton1Click:Connect(function()
			Util.playSound("click")
			Util.pop(dot, 1.18)
			object:SetValue(pCol)
		end)
	end

	hueThumb, _, hueValLbl = buildChannelBar(2, "H", ColorSequence.new({
		ColorSequenceKeypoint.new(0 / 6, Color3.fromHex("#FF3B30")),
		ColorSequenceKeypoint.new(1 / 6, Color3.fromHex("#FFCC00")),
		ColorSequenceKeypoint.new(2 / 6, Color3.fromHex("#34C759")),
		ColorSequenceKeypoint.new(3 / 6, Color3.fromHex("#00C7BE")),
		ColorSequenceKeypoint.new(4 / 6, Color3.fromHex("#3478F6")),
		ColorSequenceKeypoint.new(5 / 6, Color3.fromHex("#AF52DE")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#FF3B30")),
	}), function(a) curH = a end)

	satThumb, satGrad, satValLbl = buildChannelBar(3, "S", ColorSequence.new(C.pureWhite, initial), function(a) curS = a end)
	valThumb, valGrad, valValLbl = buildChannelBar(4, "V", ColorSequence.new(Color3.fromHex("#000000"), initial), function(a) curV = a end)

	-- Bottom Hex input bar
	local hexRow = create("Frame", {
		Name = "HexRow",
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
	}, panel)
	label({
		Size = UDim2.fromOffset(42, 26),
		Text = "HEX",
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.secondary,
	}, hexRow)
	hexBox = create("TextBox", {
		Name = "HexInput",
		Position = UDim2.fromOffset(44, 0),
		Size = UDim2.fromOffset(102, 26),
		BackgroundColor3 = Color3.fromHex("#0E0E0E"),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Text = color3ToHex(initial),
		PlaceholderText = "#8B5CF6",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.text,
		TextSize = 11,
		Font = Enum.Font.Code,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, hexRow)
	Util.corner(hexBox, 7)
	local hexStroke = Util.stroke(hexBox, Color3.fromHex("#282828"), 1)
	hexBox.Focused:Connect(function()
		tween(hexStroke, T.Fast, { Color = Color3.fromHex("#4D4D4D") })
	end)
	hexBox.FocusLost:Connect(function()
		tween(hexStroke, T.Fast, { Color = Color3.fromHex("#282828") })
		local parsed = parseColorInput(hexBox.Text)
		if parsed then
			object:SetValue(parsed)
		else
			hexBox.Text = color3ToHex(object.Value)
		end
	end)

	function object:GetValue()
		return self.Value
	end

	function object:GetHex()
		return color3ToHex(self.Value)
	end

	function object:SetValue(val, silent)
		local parsed = parseColorInput(val)
		if not parsed then
			return
		end
		curH, curS, curV = color3ToHSV(parsed)
		syncVisuals()
		if not silent then
			safeCall(self.Callback, self.Value)
		end
	end

	function object:Open()
		self.Opened = true
		panel.Visible = true
		tween(chipStroke, T.Fast, { Color = Color3.fromHex("#4A4A4A") })
	end

	function object:Close()
		self.Opened = false
		panel.Visible = false
		tween(chipStroke, T.Fast, { Color = Color3.fromHex("#282828") })
	end

	local function toggleOpen()
		Util.playSound("click")
		if object.Opened then
			object:Close()
		else
			object:Open()
		end
	end
	hit.MouseButton1Click:Connect(toggleOpen)
	previewChip.MouseButton1Click:Connect(toggleOpen)

	syncVisuals()
	hoverRow(section, row, function(hovered)
		if hovered then
			Util.playSound("hover")
		end
		if not object.Opened then
			tween(chipStroke, T.Fast, { Color = hovered and Color3.fromHex("#3D3D3D") or Color3.fromHex("#282828") })
		end
	end, rowMeta)

	return finish(section, cfg, object, row, title, detail)
end

-- Sleek animated inline Segmented Control (2-5 quick-switch options)
function Elements.Segmented(section, cfg)
	cfg = normalize(cfg, "Name")
	local options = table.clone(type(cfg.Options) == "table" and #cfg.Options > 0 and cfg.Options or { "Off", "On" })
	local count = #options
	local segW = math.clamp(cfg.Width or (count * 64 + 8), 116, 286)
	local row, _, title, detail, _, rowMeta = createRow(section, cfg.Name or "Mode", cfg.Description, segW + 24, cfg)

	local track = create("Frame", {
		Name = "SegmentTrack",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(segW, 30),
		BackgroundColor3 = Color3.fromHex("#050505"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, row)
	Util.corner(track, 9)
	Util.stroke(track, Color3.fromHex("#232323"), 1)

	local indicator = create("Frame", {
		Name = "ActivePill",
		Position = UDim2.new(0, 3, 0, 3),
		Size = UDim2.new(1 / math.max(1, count), -6, 1, -6),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, track)
	Util.corner(indicator, 7)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#262626")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#161616")),
		}),
	}, indicator)
	Util.stroke(indicator, Color3.fromHex("#3E3E3E"), 1, 0.12)

	local btnHolder = create("Frame", {
		Name = "Buttons",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, track)

	local activeIdx = 1
	if type(cfg.Default) == "number" and options[cfg.Default] then
		activeIdx = cfg.Default
	elseif cfg.Default ~= nil then
		for i, opt in ipairs(options) do
			if opt == cfg.Default then
				activeIdx = i
				break
			end
		end
	end

	local object = {
		Instance = row,
		Type = "Segmented",
		Value = options[activeIdx],
		Index = activeIdx,
		Callback = cfg.Callback,
	}

	local buttons = {}
	local function updateIndicator(animate)
		local n = math.max(1, #options)
		local goal = {
			Position = UDim2.new((activeIdx - 1) / n, 3, 0, 3),
			Size = UDim2.new(1 / n, -6, 1, -6),
		}
		tween(indicator, animate and T.Fast or nil, goal)
		for i, btn in ipairs(buttons) do
			tween(btn, animate and T.Fast or nil, {
				TextColor3 = i == activeIdx and C.pureWhite or C.secondary,
			})
		end
	end

	local function rebuild()
		for _, b in ipairs(buttons) do
			b:Destroy()
		end
		buttons = {}
		local n = math.max(1, #options)
		for i, opt in ipairs(options) do
			local b = create("TextButton", {
				Name = "Seg_" .. i,
				Position = UDim2.fromScale((i - 1) / n, 0),
				Size = UDim2.fromScale(1 / n, 1),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = tostring(opt),
				TextSize = 10,
				Font = Enum.Font.GothamMedium,
				TextColor3 = i == activeIdx and C.pureWhite or C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 4,
			}, btnHolder)
			b.MouseButton1Click:Connect(function()
				if i ~= activeIdx then
					Util.playSound("tab")
					object:SetValue(opt)
				end
			end)
			table.insert(buttons, b)
		end
		updateIndicator(false)
	end

	function object:GetValue()
		return self.Value
	end

	function object:GetIndex()
		return self.Index
	end

	function object:SetValue(val, silent)
		local targetIdx = nil
		if type(val) == "number" and options[val] then
			targetIdx = val
		else
			for i, opt in ipairs(options) do
				if opt == val then
					targetIdx = i
					break
				end
			end
		end
		if not targetIdx then
			return
		end
		activeIdx = targetIdx
		self.Index = targetIdx
		self.Value = options[targetIdx]
		updateIndicator(true)
		if not silent then
			safeCall(self.Callback, self.Value, self.Index)
		end
	end

	function object:SetOptions(newList)
		if type(newList) ~= "table" or #newList == 0 then
			return
		end
		options = table.clone(newList)
		activeIdx = math.clamp(activeIdx, 1, #options)
		self.Index = activeIdx
		self.Value = options[activeIdx]
		rebuild()
	end

	rebuild()
	hoverRow(section, row, function(hovered)
		if hovered then
			Util.playSound("hover")
		end
	end, rowMeta)

	return finish(section, cfg, object, row, title, detail)
end

-- Live animated luminous Progress Bar card (Quest / Boss HP / XP / Backpack)
local PROGRESS_TONES = {
	violet = { l = Color3.fromHex("#4C1D95"), r = Color3.fromHex("#A855F7"), rim = Color3.fromHex("#D8B4FE") },
	aurora = { l = Color3.fromHex("#7C3AED"), r = Color3.fromHex("#F472B6"), rim = Color3.fromHex("#FDE2FF") },
	cyan = { l = Color3.fromHex("#0E7490"), r = Color3.fromHex("#38BDF8"), rim = Color3.fromHex("#BAE6FD") },
	amber = { l = Color3.fromHex("#9A3412"), r = Color3.fromHex("#FB923C"), rim = Color3.fromHex("#FED7AA") },
	green = { l = Color3.fromHex("#065F46"), r = Color3.fromHex("#34D399"), rim = Color3.fromHex("#A7F3D0") },
	white = { l = Color3.fromHex("#7A7A7A"), r = Color3.fromHex("#F5F5F5"), rim = Color3.fromHex("#FFFFFF") },
}

function Elements.Progress(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Progress", cfg.Description or cfg.Status or "", 0, rowCfg)
	title.Size = UDim2.new(1, -92, 0, 18)

	local maxVal = math.max(1e-5, tonumber(cfg.Max) or 100)
	local curVal = math.clamp(tonumber(cfg.Value or cfg.Default) or 0, 0, maxVal)
	local toneKey = string.lower(tostring(cfg.Tone or "violet"))
	local tone = PROGRESS_TONES[toneKey] or PROGRESS_TONES.violet

	local badge = create("Frame", {
		Name = "ProgressBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(72, 22),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(badge, 99)
	Util.stroke(badge, Color3.fromHex("#292929"), 1)
	local badgeLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "0%",
		TextSize = 10,
		Font = Enum.Font.Code,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, badge)

	local trackWrap = create("Frame", {
		Name = "TrackWrap",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
	}, info)

	local barTrack = create("Frame", {
		Name = "BarTrack",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.65),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = Color3.fromHex("#050505"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, trackWrap)
	Util.corner(barTrack, 99)
	Util.stroke(barTrack, Color3.fromHex("#222222"), 1)

	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, barTrack)
	Util.corner(fill, 99)
	local fillGrad = create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.l),
			ColorSequenceKeypoint.new(0.82, tone.r),
			ColorSequenceKeypoint.new(1, tone.rim),
		}),
	}, fill)

	local object = {
		Instance = row,
		Type = "Progress",
		Value = curVal,
		Max = maxVal,
	}

	local function formatBadge(v, m)
		if type(cfg.Format) == "function" then
			return tostring(cfg.Format(v, m))
		end
		if cfg.ShowRatio then
			return string.format("%d / %d", math.floor(v + 0.5), math.floor(m + 0.5))
		end
		return string.format("%d%%", math.floor((v / m) * 100 + 0.5))
	end

	local function renderBar(animate)
		local ratio = math.clamp(curVal / maxVal, 0, 1)
		fill.Visible = ratio > 0.004
		tween(fill, animate and T.Slow or nil, { Size = UDim2.fromScale(math.max(0.02, ratio), 1) })
		badgeLbl.Text = formatBadge(curVal, maxVal)
	end

	function object:SetValue(v, newMax, statusText)
		if newMax ~= nil then
			maxVal = math.max(1e-5, tonumber(newMax) or maxVal)
			self.Max = maxVal
		end
		curVal = math.clamp(tonumber(v) or 0, 0, maxVal)
		self.Value = curVal
		if statusText ~= nil and detail then
			detail.Text = tostring(statusText)
		end
		renderBar(true)
	end

	function object:GetValue()
		return self.Value
	end

	function object:GetMax()
		return self.Max
	end

	function object:GetRatio()
		return math.clamp(self.Value / self.Max, 0, 1)
	end

	function object:SetStatus(text)
		if detail then
			detail.Text = tostring(text or "")
		end
	end

	function object:SetTone(newTone)
		local t = PROGRESS_TONES[string.lower(tostring(newTone or "violet"))] or PROGRESS_TONES.violet
		fillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, t.l),
			ColorSequenceKeypoint.new(0.82, t.r),
			ColorSequenceKeypoint.new(1, t.rim),
		})
	end

	renderBar(false)
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- Compact multi-action row with 2-4 side-by-side Aurora Pill buttons
function Elements.MultiButton(section, cfg)
	cfg = cfg or {}
	local defs = type(cfg.Buttons) == "table" and cfg.Buttons or {}
	if #defs == 0 then
		defs = { { Text = "Confirm", Tone = "mint" }, { Text = "Cancel", Tone = "rose_prism" } }
	end
	local hasTitle = cfg.Name ~= nil and cfg.Name ~= ""
	local row, _, title, detail, info, rowMeta = createRow(
		section,
		hasTitle and cfg.Name or "Actions",
		cfg.Description,
		0,
		hasTitle and cfg or { Icon = cfg.Icon, IconTone = cfg.IconTone }
	)
	if not hasTitle then
		title.Visible = false
	end

	local bar = create("Frame", {
		Name = "ActionButtons",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
	}, info)
	local gap = cfg.Gap or 8
	local n = #defs
	local btnApis = {}

	for i, def in ipairs(defs) do
		local tKey = string.lower(tostring(def.Tone or def.ActionTone or def.Style or "default"))
		local style = BUTTON_STYLES[tKey] or BUTTON_STYLES.default
		local leftOff = i == 1 and 0 or (gap * 0.5)
		local rightOff = i == n and 0 or (gap * 0.5)
		local btn = create("TextButton", {
			Name = "Btn_" .. i,
			Position = UDim2.new((i - 1) / n, leftOff, 0, 2),
			Size = UDim2.new(1 / n, -(leftOff + rightOff), 0, 28),
			BackgroundColor3 = style.mesh and C.pureWhite or style.baseBg,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 3,
		}, bar)
		Util.corner(btn, 99)

		local bStroke = Util.stroke(btn, C.pureWhite, 1.1, style.strokeTrans or 0.1)
		create("UIGradient", { Rotation = style.strokeRot or 0, Color = makeColorSeq(style.strokeGrad) }, bStroke)
		if style.mesh then
			create("UIGradient", { Rotation = style.meshRot or 12, Color = makeColorSeq(style.mesh) }, btn)
		end
		local bScale = create("UIScale", { Scale = 1 }, btn)

		local lbl = label({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(def.Text or def.Name or ("Action " .. i)),
			TextSize = 11,
			Font = Enum.Font.GothamBold,
			TextColor3 = style.text or C.pureWhite,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
		}, btn)

		local function fire()
			Util.playSound("click")
			Util.ripple(btn, style.ripple or C.pureWhite, 0.72, 0.30)
			safeCall(def.Callback)
		end
		btn.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(bScale, T.Fast, { Scale = 1.02 })
			tween(bStroke, T.Fast, { Transparency = 0 })
		end)
		btn.MouseLeave:Connect(function()
			tween(bScale, T.Fast, { Scale = 1 })
			tween(bStroke, T.Fast, { Transparency = style.strokeTrans or 0.1 })
		end)
		btn.MouseButton1Down:Connect(function()
			tween(bScale, T.Press, { Scale = 0.94 })
		end)
		btn.MouseButton1Up:Connect(function()
			tween(bScale, T.Spring or T.Fast, { Scale = 1 })
		end)
		btn.MouseButton1Click:Connect(fire)

		table.insert(btnApis, {
			Instance = btn,
			Fire = fire,
			SetText = function(_, txt) lbl.Text = tostring(txt or "") end,
		})
	end

	local object = { Instance = row, Type = "MultiButton", Buttons = btnApis }
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end


-- ============================================================================
-- RangeSlider — Pure-Instance dual-thumb Min..Max capsule slider (touch+mouse)
-- ============================================================================
function Elements.RangeSlider(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Range", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -112, 0, 18)

	local minB = tonumber(cfg.Min) or 0
	local maxB = tonumber(cfg.Max) or 100
	if maxB <= minB then
		maxB = minB + 1
	end
	local inc = math.max(1e-4, tonumber(cfg.Increment or cfg.Step) or 1)
	local minGap = math.max(0, tonumber(cfg.MinGap) or 0)
	local prefix = tostring(cfg.Prefix or "")
	local suffix = tostring(cfg.Suffix or "")
	local decimals = cfg.Decimals
	if decimals == nil then
		if inc < 0.01 then
			decimals = 3
		elseif inc < 0.1 then
			decimals = 2
		elseif inc < 1 then
			decimals = 1
		else
			decimals = 0
		end
	end

	local function snap(v)
		local s = math.floor(((v - minB) / inc) + 0.5) * inc + minB
		return math.clamp(s, minB, maxB)
	end
	local function fmtNum(v)
		if decimals == 0 then
			return string.format("%d", math.floor(v + (v >= 0 and 0.5 or -0.5)))
		end
		return string.format("%." .. decimals .. "f", v)
	end

	local defTbl = type(cfg.Default) == "table" and cfg.Default or {}
	local lowVal = snap(tonumber(defTbl[1] or defTbl.Min or cfg.DefaultMin) or (minB + (maxB - minB) * 0.2))
	local highVal = snap(tonumber(defTbl[2] or defTbl.Max or cfg.DefaultMax) or (minB + (maxB - minB) * 0.75))
	if highVal < lowVal + minGap then
		highVal = math.clamp(lowVal + minGap, minB, maxB)
		lowVal = math.clamp(highVal - minGap, minB, maxB)
	end

	local toneKey = string.lower(tostring(cfg.Tone or "violet"))
	local tone = PROGRESS_TONES[toneKey] or PROGRESS_TONES.violet

	local pill = create("Frame", {
		Name = "RangeBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(92, 22),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(pill, 99)
	Util.stroke(pill, Color3.fromHex("#292929"), 1)
	local pillLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 10,
		Font = Enum.Font.Code,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, pill)

	local hitWrap = create("Frame", {
		Name = "TrackWrap",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, info)

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = Color3.fromHex("#050505"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, hitWrap)
	Util.corner(track, 99)
	Util.stroke(track, Color3.fromHex("#242424"), 1)

	local fill = create("Frame", {
		Name = "SpanFill",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.2, 0.5),
		Size = UDim2.new(0.55, 0, 1, 0),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, track)
	Util.corner(fill, 99)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.l),
			ColorSequenceKeypoint.new(0.75, tone.r),
			ColorSequenceKeypoint.new(1, tone.rim),
		}),
	}, fill)

	local function makeThumb(name)
		local th = create("Frame", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, track)
		Util.corner(th, 99)
		Util.stroke(th, Color3.fromHex("#0B0B0B"), 1.5, 0.15)
		local core = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = tone.r or C.accent,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, th)
		Util.corner(core, 99)
		local sc = create("UIScale", { Scale = 1 }, th)
		return th, sc
	end
	local lowThumb, lowScale = makeThumb("LowThumb")
	local highThumb, highScale = makeThumb("HighThumb")

	local object = {
		Instance = row,
		Type = "RangeSlider",
		Value = { lowVal, highVal },
		Callback = cfg.Callback,
	}

	local function renderVisuals(instant)
		local span = maxB - minB
		local aL = math.clamp((lowVal - minB) / span, 0, 1)
		local aH = math.clamp((highVal - minB) / span, 0, 1)
		local posFill = UDim2.fromScale(aL, 0.5)
		local sizeFill = UDim2.new(math.max(0.01, aH - aL), 0, 1, 0)
		local posL = UDim2.fromScale(aL, 0.5)
		local posH = UDim2.fromScale(aH, 0.5)
		if instant then
			fill.Position = posFill
			fill.Size = sizeFill
			lowThumb.Position = posL
			highThumb.Position = posH
		else
			tween(fill, T.Fast, { Position = posFill, Size = sizeFill })
			tween(lowThumb, T.Fast, { Position = posL })
			tween(highThumb, T.Fast, { Position = posH })
		end
		local rangeStr = prefix .. fmtNum(lowVal) .. suffix .. " – " .. prefix .. fmtNum(highVal) .. suffix
		pillLbl.Text = rangeStr
		pill.Size = UDim2.fromOffset(math.clamp(math.floor(#rangeStr * 6.2 + 18), 66, 170), 22)
	end

	function object:GetValue()
		return { lowVal, highVal }
	end
	function object:GetMin()
		return lowVal
	end
	function object:GetMax()
		return highVal
	end
	function object:SetValue(v, highArg, silentArg, instant)
		local nl, nh, silent = lowVal, highVal, false
		if type(v) == "table" then
			nl = tonumber(v[1] or v.Min or v.min) or lowVal
			nh = tonumber(v[2] or v.Max or v.max) or highVal
			silent = highArg == true
			instant = silentArg == true
		else
			nl = tonumber(v) or lowVal
			nh = tonumber(highArg) or highVal
			silent = silentArg == true
		end
		nl = snap(nl)
		nh = snap(nh)
		if nl > nh then
			nl, nh = nh, nl
		end
		if nh - nl < minGap then
			nh = math.clamp(nl + minGap, minB, maxB)
			nl = math.clamp(nh - minGap, minB, maxB)
		end
		local changed = nl ~= lowVal or nh ~= highVal
		lowVal, highVal = nl, nh
		self.Value = { lowVal, highVal }
		renderVisuals(instant)
		if changed and not silent then
			safeCall(self.Callback, { lowVal, highVal }, lowVal, highVal)
		end
	end

	local activeThumb = nil -- "low" | "high"
	local function applyPx(px)
		local w = math.max(1, track.AbsoluteSize.X)
		local alpha = math.clamp((px - track.AbsolutePosition.X) / w, 0, 1)
		local raw = snap(minB + (maxB - minB) * alpha)
		if activeThumb == "low" then
			local clamped = math.min(raw, highVal - minGap)
			if clamped ~= lowVal then
				object:SetValue(clamped, highVal, false, true)
			end
		elseif activeThumb == "high" then
			local clamped = math.max(raw, lowVal + minGap)
			if clamped ~= highVal then
				object:SetValue(lowVal, clamped, false, true)
			end
		end
	end

	hitWrap.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			local w = math.max(1, track.AbsoluteSize.X)
			local alpha = math.clamp((inp.Position.X - track.AbsolutePosition.X) / w, 0, 1)
			local aL = (lowVal - minB) / (maxB - minB)
			local aH = (highVal - minB) / (maxB - minB)
			activeThumb = math.abs(alpha - aL) <= math.abs(alpha - aH) and "low" or "high"
			tween(activeThumb == "low" and lowScale or highScale, T.Press, { Scale = 1.18 })
			if section.Region and section.Region.Parent then
				section.Region.ScrollingEnabled = false
			end
			applyPx(inp.Position.X)
		end
	end)
	section.maid:Give(UserInputService.InputChanged:Connect(function(inp)
		if activeThumb and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			applyPx(inp.Position.X)
		end
	end))
	section.maid:Give(UserInputService.InputEnded:Connect(function(inp)
		if activeThumb and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
			tween(lowScale, T.Fast, { Scale = 1 })
			tween(highScale, T.Fast, { Scale = 1 })
			activeThumb = nil
			if section.Region and section.Region.Parent then
				section.Region.ScrollingEnabled = true
			end
		end
	end))

	renderVisuals(true)
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- ============================================================================
-- Stepper — Precision [ - ] value [ + ] numeric pill (great for mobile)
-- ============================================================================
function Elements.Stepper(section, cfg)
	cfg = normalize(cfg, "Name")
	local minV = tonumber(cfg.Min) or 0
	local maxV = tonumber(cfg.Max) or 100
	local stepV = math.max(1e-4, tonumber(cfg.Step or cfg.Increment) or 1)
	local prefix = tostring(cfg.Prefix or "")
	local suffix = tostring(cfg.Suffix or "")
	local decimals = cfg.Decimals
	if decimals == nil then
		decimals = stepV < 0.1 and 2 or (stepV < 1 and 1 or 0)
	end
	local function clampSnap(v)
		local n = math.floor(((tonumber(v) or minV) - minV) / stepV + 0.5) * stepV + minV
		return math.clamp(n, minV, maxV)
	end
	local cur = clampSnap(cfg.Default ~= nil and cfg.Default or cfg.Value or minV)

	local row, _, title, detail, _, rowMeta = createRow(section, cfg.Name or "Counter", cfg.Description, 144, cfg)

	local capsule = create("Frame", {
		Name = "StepperCapsule",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(124, 30),
		BackgroundColor3 = Color3.fromHex("#050505"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(capsule, 99)
	Util.stroke(capsule, Color3.fromHex("#282828"), 1)

	local function makeStepBtn(name, isPlus)
		local b = create("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(isPlus and 1 or 0, 0.5),
			Position = UDim2.new(isPlus and 1 or 0, isPlus and -3 or 3, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Color3.fromHex("#171717"),
			AutoButtonColor = false,
			Text = isPlus and "+" or "−",
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.pureWhite,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, capsule)
		Util.corner(b, 99)
		local st = Util.stroke(b, Color3.fromHex("#303030"), 1)
		local sc = create("UIScale", { Scale = 1 }, b)
		b.MouseEnter:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = Color3.fromHex("#232323") })
			tween(st, T.Fast, { Color = Color3.fromHex("#464646") })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = Color3.fromHex("#171717") })
			tween(st, T.Fast, { Color = Color3.fromHex("#303030") })
			tween(sc, T.Fast, { Scale = 1 })
		end)
		b.MouseButton1Down:Connect(function()
			tween(sc, T.Press, { Scale = 0.88 })
		end)
		b.MouseButton1Up:Connect(function()
			tween(sc, T.Fast, { Scale = 1 })
		end)
		return b
	end
	local minusBtn = makeStepBtn("MinusBtn", false)
	local plusBtn = makeStepBtn("PlusBtn", true)

	local valLbl = label({
		Name = "ValueLabel",
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -56, 1, 0),
		Text = "",
		TextSize = 11,
		Font = Enum.Font.Code,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, capsule)

	local object = {
		Instance = row,
		Type = "Stepper",
		Value = cur,
		Callback = cfg.Callback,
	}

	local function sync()
		local f = decimals == 0
			and string.format("%d", math.floor(cur + (cur >= 0 and 0.5 or -0.5)))
			or string.format("%." .. decimals .. "f", cur)
		valLbl.Text = prefix .. f .. suffix
		minusBtn.TextTransparency = cur <= minV + 1e-6 and 0.65 or 0
		plusBtn.TextTransparency = cur >= maxV - 1e-6 and 0.65 or 0
	end

	function object:GetValue()
		return cur
	end
	function object:SetValue(v, silent)
		local nxt = clampSnap(v)
		local changed = nxt ~= cur
		cur = nxt
		self.Value = cur
		sync()
		if changed and not silent then
			safeCall(self.Callback, cur)
		end
	end
	function object:Increment(delta, silent)
		self:SetValue(cur + (tonumber(delta) or stepV), silent)
	end
	function object:Decrement(delta, silent)
		self:SetValue(cur - (tonumber(delta) or stepV), silent)
	end

	minusBtn.MouseButton1Click:Connect(function()
		if cur > minV + 1e-6 then
			Util.playSound("click")
			object:Decrement()
		end
	end)
	plusBtn.MouseButton1Click:Connect(function()
		if cur < maxV - 1e-6 then
			Util.playSound("click")
			object:Increment()
		end
	end)

	sync()
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- ============================================================================
-- TagPicker — Multi-select wrapping obsidian chip pills
-- ============================================================================
function Elements.TagPicker(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Tags", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -76, 0, 18)

	local options = type(cfg.Options) == "table" and table.clone(cfg.Options) or {}
	local maxSelect = tonumber(cfg.MaxSelect) or nil
	local toneKey = string.lower(tostring(cfg.Tone or "violet"))
	local dotCol = (PROGRESS_TONES[toneKey] and PROGRESS_TONES[toneKey].r) or C.accent
	local selected = {}
	if type(cfg.Default) == "table" then
		for _, item in ipairs(cfg.Default) do
			selected[tostring(item)] = true
		end
	elseif type(cfg.Default) == "string" and cfg.Default ~= "" then
		selected[cfg.Default] = true
	end

	local countPill = create("Frame", {
		Name = "CountBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(48, 20),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(countPill, 99)
	Util.stroke(countPill, Color3.fromHex("#282828"), 1)
	local countLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "0 / 0",
		TextSize = 9,
		Font = Enum.Font.Code,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, countPill)

	local wrap = create("Frame", {
		Name = "TagWrap",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, info)
	local wrapLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Wraps = true,
	}, wrap)
	Util.padding(wrap, 2, 0, 2, 0)

	local chips = {}
	local object = {
		Instance = row,
		Type = "TagPicker",
		Callback = cfg.Callback,
	}

	local function selectedArray()
		local out = {}
		for _, opt in ipairs(options) do
			local k = tostring(opt)
			if selected[k] then
				table.insert(out, k)
			end
		end
		return out
	end

	local function syncChipStyles()
		local activeN = 0
		for _, opt in ipairs(options) do
			local k = tostring(opt)
			local isOn = selected[k] == true
			if isOn then
				activeN += 1
			end
			local ch = chips[k]
			if ch then
				tween(ch.btn, T.Fast, { BackgroundColor3 = isOn and Color3.fromHex("#1C1C1C") or Color3.fromHex("#090909") })
				tween(ch.stroke, T.Fast, { Color = isOn and dotCol or Color3.fromHex("#262626"), Transparency = isOn and 0.15 or 0.1 })
				tween(ch.dot, T.Fast, { BackgroundColor3 = isOn and dotCol or Color3.fromHex("#3A3A3A") })
				tween(ch.lbl, T.Fast, { TextColor3 = isOn and C.pureWhite or C.textSoft })
			end
		end
		local cText = tostring(activeN) .. " / " .. tostring(maxSelect or #options)
		countLbl.Text = cText
		countPill.Size = UDim2.fromOffset(math.clamp(math.floor(#cText * 6.0 + 18), 44, 88), 20)
	end

	local function rebuildChips()
		for _, c in ipairs(wrap:GetChildren()) do
			if c ~= wrapLayout and c.ClassName ~= "UIPadding" then
				c:Destroy()
			end
		end
		table.clear(chips)
		for i, opt in ipairs(options) do
			local k = tostring(opt)
			local chipW = math.clamp(math.floor(#k * 6.5 + 32), 54, 180)
			local b = create("TextButton", {
				Name = "Tag_" .. i,
				LayoutOrder = i,
				Size = UDim2.fromOffset(chipW, 26),
				BackgroundColor3 = Color3.fromHex("#090909"),
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 4,
			}, wrap)
			Util.corner(b, 99)
			local st = Util.stroke(b, Color3.fromHex("#262626"), 1)
			local dot = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = Color3.fromHex("#3A3A3A"),
				BorderSizePixel = 0,
				ZIndex = 5,
			}, b)
			Util.corner(dot, 99)
			local lbl = label({
				Position = UDim2.fromOffset(21, 0),
				Size = UDim2.new(1, -28, 1, 0),
				Text = k,
				TextSize = 10,
				Font = Enum.Font.GothamMedium,
				TextColor3 = C.textSoft,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, b)
			chips[k] = { btn = b, stroke = st, dot = dot, lbl = lbl }
			b.MouseButton1Click:Connect(function()
				Util.playSound("click")
				object:ToggleTag(k)
			end)
		end
		syncChipStyles()
	end

	function object:GetValue()
		return selectedArray()
	end
	function object:SetValue(list, silent)
		selected = {}
		if type(list) == "table" then
			local n = 0
			for _, item in ipairs(list) do
				if not maxSelect or n < maxSelect then
					selected[tostring(item)] = true
					n += 1
				end
			end
		end
		syncChipStyles()
		if not silent then
			safeCall(self.Callback, selectedArray())
		end
	end
	function object:ToggleTag(tag, silent)
		local k = tostring(tag)
		if selected[k] then
			selected[k] = nil
		else
			if maxSelect then
				local cnt = #selectedArray()
				if cnt >= maxSelect then
					return false
				end
			end
			selected[k] = true
		end
		syncChipStyles()
		local arr = selectedArray()
		if not silent then
			safeCall(self.Callback, arr)
			if self._notifyChanged then
				self:_notifyChanged(arr)
			end
		end
		return true
	end
	function object:SelectAll(silent)
		local list = {}
		for _, opt in ipairs(options) do
			if not maxSelect or #list < maxSelect then
				table.insert(list, tostring(opt))
			end
		end
		self:SetValue(list, silent)
	end
	function object:Clear(silent)
		self:SetValue({}, silent)
	end
	function object:SetOptions(newOpts, keepSelection)
		options = type(newOpts) == "table" and table.clone(newOpts) or {}
		if not keepSelection then
			selected = {}
		else
			local valid = {}
			for _, opt in ipairs(options) do
				valid[tostring(opt)] = true
			end
			for k in pairs(selected) do
				if not valid[k] then
					selected[k] = nil
				end
			end
		end
		rebuildChips()
	end

	rebuildChips()
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- ============================================================================
-- CopyField — Read-only monospace copyable pill card (JobId / Discord / Keys)
-- ============================================================================
function Elements.CopyField(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Copy Value", cfg.Description, 0, rowCfg)

	local curVal = tostring(cfg.Value or cfg.Default or "")
	local masked = cfg.Masked == true
	local allowReveal = cfg.AllowReveal ~= false and cfg.Masked == true
	local copyLabel = tostring(cfg.CopyText or "Copy")
	local copiedLabel = tostring(cfg.CopiedText or "Copied")

	local bar = create("Frame", {
		Name = "CopyBar",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = Color3.fromHex("#060606"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, info)
	Util.corner(bar, 9)
	local barStroke = Util.stroke(bar, Color3.fromHex("#252525"), 1)

	local copyBtnW = 66
	local rightPad = allowReveal and (copyBtnW + 34) or (copyBtnW + 10)
	local valLbl = label({
		Name = "CodeText",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -rightPad - 10, 1, 0),
		Text = "",
		TextSize = 11,
		Font = Enum.Font.Code,
		TextColor3 = C.textSoft,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, bar)

	if allowReveal then
		local eyeBtn = create("TextButton", {
			Name = "RevealBtn",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(copyBtnW + 8), 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = Color3.fromHex("#141414"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 5,
		}, bar)
		Util.corner(eyeBtn, 99)
		Util.stroke(eyeBtn, Color3.fromHex("#2B2B2B"), 1)
		Icons.create(eyeBtn, "eye", 12, C.textSoft, UDim2.fromScale(0.5, 0.5), 6)
		eyeBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			masked = not masked
			valLbl.Text = masked and string.rep("•", math.clamp(#curVal, 6, 24)) or curVal
		end)
	end

	local copyBtn = create("TextButton", {
		Name = "CopyBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.fromOffset(copyBtnW, 24),
		BackgroundColor3 = Color3.fromHex("#181818"),
		AutoButtonColor = false,
		Text = copyLabel,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, bar)
	Util.corner(copyBtn, 99)
	local copyStroke = Util.stroke(copyBtn, Color3.fromHex("#343434"), 1)

	local copyToken = 0
	local object = {
		Instance = row,
		Type = "CopyField",
		Value = curVal,
		Callback = cfg.Callback,
	}

	local function renderText()
		valLbl.Text = masked and string.rep("•", math.clamp(#curVal, 6, 24)) or curVal
	end
	function object:GetValue()
		return curVal
	end
	function object:SetValue(str, silent)
		curVal = tostring(str or "")
		self.Value = curVal
		renderText()
		if not silent then
			safeCall(self.Callback, curVal)
		end
	end
	function object:SetMasked(isMasked)
		masked = isMasked == true
		renderText()
	end
	function object:Copy()
		local copied = false
		if type(setclipboard) == "function" then
			copied = pcall(setclipboard, curVal)
		elseif type(toclipboard) == "function" then
			copied = pcall(toclipboard, curVal)
		end
		Util.playSound("click")
		copyToken += 1
		local myTok = copyToken
		copyBtn.Text = copiedLabel
		tween(copyBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#102418"), TextColor3 = C.green })
		tween(copyStroke, T.Fast, { Color = C.green })
		tween(barStroke, T.Fast, { Color = C.green })
		task.delay(1.5, function()
			if myTok == copyToken and copyBtn.Parent then
				copyBtn.Text = copyLabel
				tween(copyBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#181818"), TextColor3 = C.pureWhite })
				tween(copyStroke, T.Fast, { Color = Color3.fromHex("#343434") })
				tween(barStroke, T.Fast, { Color = Color3.fromHex("#252525") })
			end
		end)
		if type(cfg.OnCopy) == "function" then
			safeCall(cfg.OnCopy, curVal, copied)
		end
		return copied
	end

	copyBtn.MouseButton1Click:Connect(function()
		object:Copy()
	end)

	renderText()
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- ============================================================================
-- Console — Live scrolling OLED black activity / debug log widget
-- ============================================================================
local CONSOLE_LEVELS = {
	info = { tag = "INFO", color = Color3.fromHex("#A5B4FC") },
	success = { tag = "OK", color = Color3.fromHex("#34D399") },
	warning = { tag = "WARN", color = Color3.fromHex("#FBBF24") },
	warn = { tag = "WARN", color = Color3.fromHex("#FBBF24") },
	error = { tag = "ERR", color = Color3.fromHex("#F87171") },
}

function Elements.Console(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	rowCfg.Icon = rowCfg.Icon or "terminal"
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Activity Log", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -118, 0, 18)

	local maxLines = math.clamp(tonumber(cfg.MaxLines) or 60, 1, 500)
	local boxHeight = math.clamp(tonumber(cfg.Height) or 126, 68, 360)
	local showTime = cfg.ShowTimestamps ~= false

	local hdrActions = create("Frame", {
		Name = "ConsoleActions",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(102, 22),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, row)
	Util.hlist(hdrActions, 5, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local function makeMiniBtn(order, text)
		local b = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.fromOffset(48, 21),
			BackgroundColor3 = Color3.fromHex("#111111"),
			AutoButtonColor = false,
			Text = text,
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, hdrActions)
		Util.corner(b, 99)
		Util.stroke(b, Color3.fromHex("#282828"), 1)
		b.MouseEnter:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = Color3.fromHex("#1C1C1C"), TextColor3 = C.pureWhite })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = Color3.fromHex("#111111"), TextColor3 = C.textSoft })
		end)
		return b
	end
	local copyBtn = makeMiniBtn(1, "Copy")
	local clearBtn = makeMiniBtn(2, "Clear")

	local box = create("ScrollingFrame", {
		Name = "ConsoleScroll",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, boxHeight),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#3A3A3A"),
		BackgroundColor3 = Color3.fromHex("#040404"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
	}, info)
	Util.corner(box, 9)
	Util.stroke(box, Color3.fromHex("#222222"), 1)
	Util.padding(box, 7, 9, 7, 9)
	local logList = Util.list(box, 3)

	local entries = {}
	local lineCounter = 0
	local object = {
		Instance = row,
		Type = "Console",
	}

	local function nowStamp()
		local ok, s = pcall(function()
			local d = os.date("*t")
			if type(d) == "table" then
				return string.format("%02d:%02d:%02d", d.hour or 0, d.min or 0, d.sec or 0)
			end
			return "00:00:00"
		end)
		return ok and s or "00:00:00"
	end

	function object:Log(msg, level)
		local lvKey = string.lower(tostring(level or "info"))
		local meta = CONSOLE_LEVELS[lvKey] or CONSOLE_LEVELS.info
		local stamp = nowStamp()
		local cleanMsg = tostring(msg or "")
		lineCounter += 1

		local lineFrame = create("Frame", {
			Name = "Line_" .. lineCounter,
			LayoutOrder = lineCounter,
			Size = UDim2.new(1, 0, 0, 16),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, box)

		local prefixTxt = showTime and ("[" .. stamp .. "] ") or ""
		local tagLbl = label({
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(showTime and 96 or 38, 15),
			Text = prefixTxt .. meta.tag,
			TextSize = 10,
			Font = Enum.Font.Code,
			TextColor3 = meta.color,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 4,
		}, lineFrame)
		local msgLbl = label({
			Position = UDim2.fromOffset(showTime and 100 or 42, 0),
			Size = UDim2.new(1, -(showTime and 100 or 42), 0, 15),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = cleanMsg,
			TextSize = 10,
			Font = Enum.Font.Code,
			TextColor3 = Color3.fromHex("#D4D4D4"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 4,
		}, lineFrame)
		local _ = tagLbl, msgLbl

		table.insert(entries, {
			time = stamp,
			level = meta.tag,
			message = cleanMsg,
			node = lineFrame,
		})
		while #entries > maxLines do
			local old = table.remove(entries, 1)
			if old.node and old.node.Parent then
				old.node:Destroy()
			end
		end
		pcall(function()
			local contentY = logList.AbsoluteContentSize.Y
			if contentY > boxHeight then
				box.CanvasPosition = Vector2.new(0, contentY - boxHeight + 16)
			end
		end)
		return self
	end
	function object:Info(m) return self:Log(m, "info") end
	function object:Success(m) return self:Log(m, "success") end
	function object:Warn(m) return self:Log(m, "warning") end
	function object:Error(m) return self:Log(m, "error") end
	function object:Clear()
		for _, e in ipairs(entries) do
			if e.node and e.node.Parent then
				e.node:Destroy()
			end
		end
		table.clear(entries)
		box.CanvasPosition = Vector2.zero
	end
	function object:GetLines()
		local out = {}
		for i, e in ipairs(entries) do
			out[i] = string.format("[%s] [%s] %s", e.time, e.level, e.message)
		end
		return out
	end
	function object:Export()
		return table.concat(self:GetLines(), "\n")
	end

	copyBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		local text = object:Export()
		if type(setclipboard) == "function" then
			pcall(setclipboard, text)
		elseif type(toclipboard) == "function" then
			pcall(toclipboard, text)
		end
		copyBtn.Text = "Done"
		task.delay(1.2, function()
			if copyBtn.Parent then
				copyBtn.Text = "Copy"
			end
		end)
	end)
	clearBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		object:Clear()
	end)

	if type(cfg.Lines) == "table" then
		for _, item in ipairs(cfg.Lines) do
			if type(item) == "table" then
				object:Log(item.Text or item.Message or item[1], item.Level or item[2])
			else
				object:Log(item, "info")
			end
		end
	end

	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- =========================================================================
-- Checkbox (compact sculpted OLED rounded-square check control w/ spring tick)
-- =========================================================================
function Elements.Checkbox(section, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or (cfg or {})
	local value = cfg.Default == true
	local accentHex = cfg.Color
	local activeCol = typeof(accentHex) == "Color3" and accentHex
		or (type(accentHex) == "string" and Color3.fromHex(accentHex))
		or (section.Window and section.Window._accentColor)
		or C.violet

	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Checkbox", cfg.Description, 56, cfg)

	local box = create("Frame", {
		Name = "CheckBox",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 5,
	}, row)
	Util.corner(box, 7)
	local boxStroke = Util.stroke(box, Color3.fromHex("#2F2F2F"), 1.2, 0.05)
	local boxScale = create("UIScale", { Scale = 1 }, box)

	local fill = create("Frame", {
		Name = "CheckFill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = value and 0 or 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, box)
	Util.corner(fill, 7)
	local fillGrad = create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, activeCol:Lerp(C.pureWhite, 0.18)),
			ColorSequenceKeypoint.new(1, activeCol),
		}),
	}, fill)

	-- Crisp pure-Instance vector checkmark
	local tickHolder = create("Frame", {
		Name = "Tick",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, box)
	local tickScale = create("UIScale", { Scale = value and 1 or 0.01 }, tickHolder)
	local armA = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.30, 0.59),
		Size = UDim2.fromOffset(5, 2),
		Rotation = 45,
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = value and 0 or 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, tickHolder)
	Util.corner(armA, 99)
	local armB = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.62, 0.48),
		Size = UDim2.fromOffset(8.5, 2),
		Rotation = -48,
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = value and 0 or 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, tickHolder)
	Util.corner(armB, 99)

	local function applyVisual(animate)
		local info = animate and T.Fast or nil
		local spring = animate and (T.Spring or T.Fast) or nil
		tween(fill, info, { BackgroundTransparency = value and 0 or 1 })
		tween(boxStroke, info, { Color = value and activeCol:Lerp(C.pureWhite, 0.25) or Color3.fromHex("#2F2F2F") })
		tween(armA, info, { BackgroundTransparency = value and 0 or 1 })
		tween(armB, info, { BackgroundTransparency = value and 0 or 1 })
		tween(tickScale, spring, { Scale = value and 1 or 0.01 })
		if rowMeta and rowMeta.setActive then
			rowMeta.setActive(value, animate)
		end
	end

	local object = {
		Type = "Checkbox",
		Instance = row,
	}

	function object:GetValue()
		return value
	end

	function object:SetValue(newVal, silent)
		local nv = newVal == true
		if nv == value then
			return
		end
		value = nv
		applyVisual(true)
		if silent ~= true then
			safeCall(cfg.Callback, value)
		end
	end

	function object:SetColor(col)
		activeCol = typeof(col) == "Color3" and col or Color3.fromHex(tostring(col))
		fillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, activeCol:Lerp(C.pureWhite, 0.18)),
			ColorSequenceKeypoint.new(1, activeCol),
		})
		applyVisual(true)
	end

	function object:Toggle()
		self:SetValue(not value, false)
	end

	hit.MouseButton1Down:Connect(function()
		if object._disabled then
			return
		end
		tween(boxScale, T.Press, { Scale = 0.86 })
	end)
	hit.MouseButton1Up:Connect(function()
		tween(boxScale, T.Spring or T.Fast, { Scale = 1 })
	end)
	hit.MouseButton1Click:Connect(function()
		if object._disabled then
			return
		end
		Util.playSound(value and "toggleOff" or "toggleOn")
		object:SetValue(not value, false)
	end)

	applyVisual(false)
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- =========================================================================
-- StatusBadge (live telemetry status row w/ pulsing dot & explicit-width pill)
-- =========================================================================
local STATUS_TONES = {
	green = { dot = Color3.fromHex("#22C55E"), text = Color3.fromHex("#86EFAC"), rim = Color3.fromHex("#1F4D32") },
	blue = { dot = Color3.fromHex("#3B82F6"), text = Color3.fromHex("#93C5FD"), rim = Color3.fromHex("#1E3A5F") },
	cyan = { dot = Color3.fromHex("#06B6D4"), text = Color3.fromHex("#67E8F9"), rim = Color3.fromHex("#164E63") },
	yellow = { dot = Color3.fromHex("#F59E0B"), text = Color3.fromHex("#FCD34D"), rim = Color3.fromHex("#4D3512") },
	red = { dot = Color3.fromHex("#EF4444"), text = Color3.fromHex("#FCA5A5"), rim = Color3.fromHex("#522020") },
	violet = { dot = Color3.fromHex("#A855F7"), text = Color3.fromHex("#D8B4FE"), rim = Color3.fromHex("#3B2157") },
	neutral = { dot = Color3.fromHex("#A3A3A3"), text = Color3.fromHex("#E5E5E5"), rim = Color3.fromHex("#2F2F2F") },
}

function Elements.StatusBadge(section, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or (cfg or {})
	local statusText = tostring(cfg.Status or cfg.Value or "Online")
	local statusTone = tostring(cfg.Tone or "green"):lower()
	local pulsing = cfg.Pulse ~= false

	local function calcPillW(str)
		return math.clamp(math.floor(#tostring(str) * 6.4 + 34), 66, 176)
	end

	local initW = calcPillW(statusText)
	local row, _, title, detail, _, rowMeta = createRow(section, cfg.Name or "Status", cfg.Description, initW + 28, cfg)
	local meta = STATUS_TONES[statusTone] or STATUS_TONES.green

	local pill = create("Frame", {
		Name = "StatusPill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(initW, 24),
		BackgroundColor3 = Color3.fromHex("#080808"),
		BorderSizePixel = 0,
		ZIndex = 5,
	}, row)
	Util.corner(pill, 99)
	local pillStroke = Util.stroke(pill, meta.rim, 1, 0.05)

	local dotHalo = create("Frame", {
		Name = "DotHalo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = meta.dot,
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, pill)
	Util.corner(dotHalo, 99)

	local dot = create("Frame", {
		Name = "StatusDot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = meta.dot,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, pill)
	Util.corner(dot, 99)
	if pulsing then
		Util.pulseDot(dot, section.maid, 2.2)
	end

	local pillLbl = label({
		Name = "StatusLabel",
		Position = UDim2.fromOffset(22, 0),
		Size = UDim2.new(1, -30, 1, 0),
		Text = statusText,
		TextSize = 10,
		Font = Theme.Fonts.Bold,
		TextColor3 = meta.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	}, pill)

	local object = {
		Type = "StatusBadge",
		Instance = row,
		Pill = pill,
	}

	function object:GetStatus()
		return statusText, statusTone
	end
	function object:GetValue()
		return statusText
	end

	function object:SetStatus(newText, newTone, newDetail)
		if newText ~= nil then
			statusText = tostring(newText)
			pillLbl.Text = statusText
			local nw = calcPillW(statusText)
			tween(pill, T.Fast, { Size = UDim2.fromOffset(nw, 24) })
		end
		if newTone ~= nil then
			statusTone = tostring(newTone):lower()
			local m = STATUS_TONES[statusTone] or STATUS_TONES.neutral
			tween(dot, T.Fast, { BackgroundColor3 = m.dot })
			tween(dotHalo, T.Fast, { BackgroundColor3 = m.dot })
			tween(pillStroke, T.Fast, { Color = m.rim })
			tween(pillLbl, T.Fast, { TextColor3 = m.text })
		end
		if newDetail ~= nil and detail then
			detail.Text = tostring(newDetail)
			detail.Visible = tostring(newDetail) ~= ""
		end
		return self
	end

	function object:SetValue(v, silent)
		if type(v) == "table" then
			self:SetStatus(v.Status or v[1], v.Tone or v[2], v.Description or v[3])
		else
			self:SetStatus(v)
		end
		local _ = silent
	end

	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

return Elements
end)

-- ============================================================================
-- [6/9] Module: Library.Charts (source: Charts.lua)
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
		BackgroundColor3 = C.accentTrack,
		BorderSizePixel = 0,
	}, root)
	corner(track, 7)
	stroke(track, Color3.fromHex("#2A2A2A"), 1)

	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.new(0.65, -2, 1, 0),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, root)
	corner(fill, 7)
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.accentDeep),
			ColorSequenceKeypoint.new(0.55, C.accent),
			ColorSequenceKeypoint.new(1, C.accentLight),
		}),
	}, fill)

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

-- 5. Overlapping multi-line flowing wave chart (supports UDim2 size or pixel width/height)
function Charts.WaveLines(parent, sizeOrWidth, heightOrPos, maybePos)
	local size, position, fallbackW, fallbackH
	if typeof(sizeOrWidth) == "UDim2" then
		size = sizeOrWidth
		position = heightOrPos or UDim2.new(0, 0, 1, -44)
		fallbackW = size.X.Offset > 0 and size.X.Offset or 180
		fallbackH = size.Y.Offset > 0 and size.Y.Offset or 44
	else
		fallbackW = tonumber(sizeOrWidth) or 180
		fallbackH = tonumber(heightOrPos) or 44
		size = UDim2.fromOffset(fallbackW, fallbackH)
		position = maybePos or UDim2.new(0, 12, 1, -54)
	end

	local root = create("Frame", {
		Name = "WaveChart",
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, parent)

	local lastArg = 1
	local function render(arg)
		Util.clearChildren(root, false)
		local width = (root.AbsoluteSize and root.AbsoluteSize.X > 16) and root.AbsoluteSize.X or fallbackW
		local height = (root.AbsoluteSize and root.AbsoluteSize.Y > 8) and root.AbsoluteSize.Y or fallbackH
		local steps = 26
		local curves
		if type(arg) == "table" and #arg > 0 then
			curves = {}
			for i, c in arg do
				table.insert(curves, {
					color = c.color or C.textSoft,
					amp = math.clamp((c.amp or 0.6) * 0.45, 0.1, 0.42),
					freq = c.freq or 1.8,
					phase = c.phase or (i * 0.8),
					thick = c.thickness or c.thick or 1.5,
					trans = c.transparency or c.trans or 0.2,
					z = c.z or i,
				})
			end
		else
			local seed = tonumber(arg) or 1
			curves = {
				{ color = C.muted, amp = 0.28, freq = 1.65, phase = 0.4 + seed * 0.15, thick = 1.3, trans = 0.35, z = 1 },
				{ color = C.red, amp = 0.34, freq = 1.85, phase = 1.8 + seed * 0.22, thick = 1.5, trans = 0.15, z = 2 },
				{ color = C.textSoft, amp = 0.30, freq = 2.05, phase = 3.1 + seed * 0.1, thick = 1.6, trans = 0.25, z = 3 },
			}
		end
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

	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if root.Parent then
			render(lastArg)
		end
	end)

	local api = { Instance = root }
	function api:SetSeries(arg)
		lastArg = arg
		render(arg)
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
			local ratio = math.clamp(v / maxVal, 0.16, 1)
			local isPeak = v >= maxVal * 0.96
			local col = create("Frame", {
				Name = "Col_" .. i,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale((i - 0.5) / count, 1),
				Size = UDim2.new(1 / count, -4, ratio, 0),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
			}, root)
			corner(col, 4)
			if isPeak then
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, C.accentLight),
						ColorSequenceKeypoint.new(0.5, C.accent),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#251642")),
					}),
				}, col)
				stroke(col, C.accentLight, 1, 0.55)
			else
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#303030")),
						ColorSequenceKeypoint.new(0.65, Color3.fromHex("#1E1E1E")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#141414")),
					}),
				}, col)
			end
		end
	end
	return api
end

-- 7. Left-to-right fading polyline sparkline + optional uppercase axis labels (Hero Metric Card)
function Charts.Sparkline(parent, size, position)
	local root = create("Frame", {
		Name = "SparklineChart",
		Position = position or UDim2.new(0, 0, 1, -56),
		Size = size or UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, parent)

	local plot = create("Frame", {
		Name = "Plot",
		Size = UDim2.new(1, 0, 1, -20),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 3,
	}, root)

	local axis = create("Frame", {
		Name = "Axis",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, root)

	local lastValues = { 18, 32, 24, 34, 22, 16, 30, 44 }
	local lastLabels = { "SAT", "SUN", "MON", "TUE", "WED", "THU", "FRI" }
	local lineColor = C.text

	local function render()
		Util.clearChildren(plot, false)
		Util.clearChildren(axis, false)

		local w = (plot.AbsoluteSize and plot.AbsoluteSize.X > 24) and plot.AbsoluteSize.X or 280
		local h = (plot.AbsoluteSize and plot.AbsoluteSize.Y > 8) and plot.AbsoluteSize.Y or 34
		local vals = lastValues
		local count = #vals
		if count >= 2 then
			local minV, maxV = vals[1], vals[1]
			for i = 2, count do
				if vals[i] < minV then
					minV = vals[i]
				end
				if vals[i] > maxV then
					maxV = vals[i]
				end
			end
			local span = math.max(0.001, maxV - minV)
			local prevX, prevY
			for i = 1, count do
				local t = (i - 1) / (count - 1)
				local x = t * w
				local norm = (vals[i] - minV) / span
				local y = (h - 4) - norm * (h - 8)
				if prevX then
					-- Smooth fade-in from left (dim) to right (crisp bright)
					local segT = (i - 1.5) / math.max(1, count - 1)
					local trans = math.clamp(0.84 - segT * 0.80, 0.04, 0.86)
					local col = C.muted:Lerp(lineColor, math.clamp(segT * 1.15, 0, 1))
					Util.line(plot, prevX, prevY, x, y, 1.8, col, trans, 4)
				end
				prevX, prevY = x, y
			end
		end

		local lc = #lastLabels
		if lc > 0 then
			for i, txt in lastLabels do
				label({
					Position = UDim2.fromScale((i - 1) / lc, 0),
					Size = UDim2.fromScale(1 / lc, 1),
					Text = string.upper(tostring(txt)),
					TextSize = 9,
					Font = Theme.Fonts.Medium,
					TextColor3 = C.muted,
					TextXAlignment = i == 1 and Enum.TextXAlignment.Left
						or (i == lc and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
					ZIndex = 4,
				}, axis)
			end
		end
	end

	plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if root.Parent then
			render()
		end
	end)

	local api = { Instance = root, Plot = plot }
	function api:SetData(values, labels, color)
		if type(values) == "table" and #values >= 2 then
			lastValues = values
		end
		if type(labels) == "table" then
			lastLabels = labels
		end
		if color then
			lineColor = color
		end
		render()
	end
	return api
end

-- 8. Diverging vertical split bar chart (Cashflow Inflow/Outflow) with glowing active column & floating tooltip
function Charts.DivergingBars(parent, size, position, onSelect)
	local root = create("Frame", {
		Name = "DivergingBarChart",
		Position = position or UDim2.new(0, 0, 0, 32),
		Size = size or UDim2.new(1, 0, 1, -32),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, parent)

	local items = {}
	local activeIndex = 1
	local inflowLabel = "Inflow"
	local outflowLabel = "Outflow"

	local function formatNum(v)
		if type(v) == "string" then
			return v
		end
		return string.format("%.2f", tonumber(v) or 0)
	end

	local function render()
		Util.clearChildren(root, false)
		local count = #items
		if count == 0 then
			return
		end
		activeIndex = math.clamp(activeIndex, 1, count)

		local maxIn, maxOut = 1, 1
		for _, it in items do
			local iv = tonumber(it.Inflow or it.inflow or 0) or 0
			local ov = tonumber(it.Outflow or it.outflow or 0) or 0
			if iv > maxIn then
				maxIn = iv
			end
			if ov > maxOut then
				maxOut = ov
			end
		end

		local plotH = UDim2.new(1, 0, 1, -22)
		local plot = create("Frame", {
			Name = "Plot",
			Size = plotH,
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, root)

		local baseScaleY = 0.57
		-- Subtle dashed midpoint baseline
		local dashCount = 28
		for d = 1, dashCount do
			if d % 2 == 1 then
				create("Frame", {
					Position = UDim2.fromScale((d - 1) / dashCount, baseScaleY),
					Size = UDim2.new(1 / dashCount, -1, 0, 1),
					BackgroundColor3 = C.borderFocus,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					ZIndex = 4,
				}, plot)
			end
		end

		local axis = create("Frame", {
			Name = "Axis",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, root)

		for i, it in items do
			local isActive = i == activeIndex
			local share = 1 / count
			local colHolder = create("TextButton", {
				Name = "Col_" .. i,
				Position = UDim2.fromScale((i - 1) * share, 0),
				Size = UDim2.fromScale(share, 1),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 5,
			}, plot)

			local iv = tonumber(it.Inflow or it.inflow or 0) or 0
			local ov = tonumber(it.Outflow or it.outflow or 0) or 0
			local inRatio = math.clamp(iv / maxIn, 0.20, 0.92) * (baseScaleY - 0.04)
			local outRatio = math.clamp(ov / maxOut, 0.16, 0.88) * (1 - baseScaleY - 0.06)

			-- Vertical dashed highlight guide line on active bar
			if isActive then
				for vd = 1, 14 do
					if vd % 2 == 1 then
						create("Frame", {
							AnchorPoint = Vector2.new(0.5, 0),
							Position = UDim2.fromScale(0.5, (vd - 1) / 14),
							Size = UDim2.new(0, 1, 1 / 14, -2),
							BackgroundColor3 = C.accentLight,
							BackgroundTransparency = 0.48,
							BorderSizePixel = 0,
							ZIndex = 6,
						}, colHolder)
					end
				end
			end

			-- Upper bar (Inflow)
			local upBar = create("Frame", {
				Name = "Up",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, baseScaleY, -1),
				Size = UDim2.new(1, -6, inRatio, 0),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, colHolder)
			corner(upBar, 7)
			if isActive then
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, C.accentLight),
						ColorSequenceKeypoint.new(0.45, C.accent),
						ColorSequenceKeypoint.new(1, C.accentDeep),
					}),
				}, upBar)
				stroke(upBar, C.accentLight, 1, 0.45)
			else
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#282828")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#161616")),
					}),
				}, upBar)
			end

			-- Lower bar (Outflow)
			local dnBar = create("Frame", {
				Name = "Down",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, baseScaleY, 2),
				Size = UDim2.new(1, -6, outRatio, 0),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, colHolder)
			corner(dnBar, 7)
			if isActive then
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#4C1D95")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#1B0F30")),
					}),
				}, dnBar)
			else
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#1B1B1B")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#101010")),
					}),
				}, dnBar)
			end

			colHolder.MouseButton1Click:Connect(function()
				activeIndex = i
				render()
				if type(onSelect) == "function" then
					task.spawn(onSelect, i, it)
				end
			end)

			label({
				Position = UDim2.fromScale((i - 1) * share, 0),
				Size = UDim2.fromScale(share, 1),
				Text = tostring(it.Label or it.label or ""),
				TextSize = 9,
				Font = isActive and Theme.Fonts.Medium or Theme.Fonts.Regular,
				TextColor3 = isActive and C.textSoft or C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 4,
			}, axis)
		end

		-- Floating dark frosted tooltip pinned near active column
		local activeItem = items[activeIndex]
		if activeItem then
			local placeLeft = activeIndex > math.ceil(count * 0.58)
			local anchorX = placeLeft and 1 or 0
			local colCenter = (activeIndex - 0.5) / count
			local tipX = placeLeft and (colCenter - 0.04) or (colCenter + 0.04)

			local tip = create("Frame", {
				Name = "Tooltip",
				AnchorPoint = Vector2.new(anchorX, 0),
				Position = UDim2.new(math.clamp(tipX, 0.02, 0.98), 0, 0, 4),
				Size = UDim2.fromOffset(118, 52),
				BackgroundColor3 = Color3.fromHex("#121212"),
				BackgroundTransparency = 0.06,
				BorderSizePixel = 0,
				ZIndex = 12,
			}, plot)
			corner(tip, 9)
			stroke(tip, C.borderFocus, 1, 0.15)
			Util.padding(tip, 6, 8, 6, 8)

			label({
				Size = UDim2.new(1, 0, 0, 11),
				Text = tostring(activeItem.Period or activeItem.Label or ""),
				TextSize = 8,
				Font = Theme.Fonts.Regular,
				TextColor3 = C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 13,
			}, tip)

			local function tipRow(y, dotColor, name, val)
				local dot = create("Frame", {
					Position = UDim2.fromOffset(0, y + 3),
					Size = UDim2.fromOffset(5, 5),
					BackgroundColor3 = dotColor,
					BorderSizePixel = 0,
					ZIndex = 13,
				}, tip)
				corner(dot, 99)
				label({
					Position = UDim2.fromOffset(9, y),
					Size = UDim2.new(0.54, -9, 0, 12),
					Text = name,
					TextSize = 8,
					Font = Theme.Fonts.Regular,
					TextColor3 = C.textSoft,
					ZIndex = 13,
				}, tip)
				label({
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, y),
					Size = UDim2.new(0.46, 0, 0, 12),
					Text = formatNum(val),
					TextSize = 8,
					Font = Theme.Fonts.Bold,
					TextColor3 = C.text,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 13,
				}, tip)
			end

			tipRow(15, C.accentLight, inflowLabel, activeItem.InflowText or activeItem.Inflow or 0)
			tipRow(28, Color3.fromHex("#5B21B6"), outflowLabel, activeItem.OutflowText or activeItem.Outflow or 0)
		end
	end

	local api = { Instance = root }
	function api:SetData(data, selectedIdx, labels)
		items = data or {}
		if selectedIdx then
			activeIndex = selectedIdx
		end
		if type(labels) == "table" then
			inflowLabel = labels[1] or inflowLabel
			outflowLabel = labels[2] or outflowLabel
		end
		render()
	end
	function api:SelectIndex(idx)
		activeIndex = idx or 1
		render()
	end
	return api
end

-- 9. Electric-violet gradient area line chart (Apple Inc. / Stock / Traffic card)
function Charts.AreaLine(parent, size, position)
	local root = create("Frame", {
		Name = "AreaLineChart",
		Position = position or UDim2.new(0, 0, 0, 44),
		Size = size or UDim2.new(1, 0, 1, -92),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
	}, parent)

	local lastValues = { 18, 22, 19, 28, 31, 26, 38, 44, 41, 56, 62, 58, 72, 68, 76, 82, 70, 52, 48, 54, 46, 40, 49, 44 }
	local strokeColor = C.accentBright
	local fillTop = C.accent
	local fillBot = C.card

	local function render()
		Util.clearChildren(root, false)
		local vals = lastValues
		local count = #vals
		if count < 2 then
			return
		end
		local w = (root.AbsoluteSize and root.AbsoluteSize.X > 24) and root.AbsoluteSize.X or 280
		local h = (root.AbsoluteSize and root.AbsoluteSize.Y > 12) and root.AbsoluteSize.Y or 86

		local minV, maxV = vals[1], vals[1]
		for i = 2, count do
			if vals[i] < minV then
				minV = vals[i]
			end
			if vals[i] > maxV then
				maxV = vals[i]
			end
		end
		local span = math.max(0.001, maxV - minV)

		-- Dense vertical gradient slices under curve for smooth area fill
		local slices = math.max(count - 1, 24)
		for s = 1, slices do
			local t = (s - 0.5) / slices
			local fIdx = 1 + t * (count - 1)
			local i0 = math.floor(fIdx)
			local i1 = math.min(count, i0 + 1)
			local frac = fIdx - i0
			local interp = vals[i0] + (vals[i1] - vals[i0]) * frac
			local norm = (interp - minV) / span
			local y = (h - 6) - norm * (h - 14)
			local barH = math.max(2, h - y)

			local col = create("Frame", {
				Name = "Fill_" .. s,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new((s - 1) / slices, 0, 1, 0),
				Size = UDim2.new(1 / slices, 1, 0, barH),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, root)
			create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, strokeColor),
					ColorSequenceKeypoint.new(0.45, fillTop),
					ColorSequenceKeypoint.new(1, fillBot),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.42),
					NumberSequenceKeypoint.new(0.55, 0.78),
					NumberSequenceKeypoint.new(1, 0.98),
				}),
			}, col)
		end

		-- Crisp glowing polyline across the peak edge
		local prevX, prevY
		for i = 1, count do
			local t = (i - 1) / (count - 1)
			local x = t * w
			local norm = (vals[i] - minV) / span
			local y = (h - 6) - norm * (h - 14)
			if prevX then
				Util.line(root, prevX, prevY, x, y, 2.0, strokeColor, 0.02, 5)
			end
			prevX, prevY = x, y
		end
	end

	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if root.Parent then
			render()
		end
	end)

	local api = { Instance = root }
	function api:SetValues(values, color)
		if type(values) == "table" and #values >= 2 then
			lastValues = values
		end
		if color then
			strokeColor = color
			fillTop = color
		end
		render()
	end
	return api
end

-- 10. Gapped segmented luminous violet ring donut (May, 2023 / Expenses card)
function Charts.SegmentedDonut(parent, diameter, thickness, position, bgColor)
	diameter = diameter or 122
	thickness = thickness or 11
	bgColor = bgColor or C.card

	local root = create("Frame", {
		Name = "SegmentedDonutChart",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(diameter, diameter),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, parent)

	local ringCount = 72
	local radius = (diameter - thickness) * 0.5
	local cx = diameter * 0.5
	local cy = diameter * 0.5
	local stepRad = (math.pi * 2) / ringCount
	local arcW = (radius * stepRad) + 1.4

	local ringBars = {}
	for i = 1, ringCount do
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
			ZIndex = 4,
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
		ZIndex = 5,
	}, root)
	corner(inner, 999)

	local subLabel = label({
		Name = "Subtitle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -10),
		Size = UDim2.new(1, -12, 0, 14),
		Text = "Total",
		TextSize = 10,
		Font = Theme.Fonts.Regular,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	}, inner)

	local valLabel = label({
		Name = "Value",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 8),
		Size = UDim2.new(1, -8, 0, 22),
		Text = "$0",
		TextSize = 16,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	}, inner)

	local defaultPalette = {
		C.accentLight,
		C.accentBright,
		C.accent,
		Color3.fromHex("#7C3AED"),
		Color3.fromHex("#5B21B6"),
		Color3.fromHex("#3D1E75"),
	}

	local api = { Instance = root, ValueLabel = valLabel, SubtitleLabel = subLabel }
	function api:SetData(subtitle, value, segDefs)
		subLabel.Text = tostring(subtitle or "")
		valLabel.Text = tostring(value or "")
		segDefs = segDefs or {
			{ ratio = 22, color = defaultPalette[1] },
			{ ratio = 18, color = defaultPalette[2] },
			{ ratio = 18, color = defaultPalette[3] },
			{ ratio = 16, color = defaultPalette[4] },
			{ ratio = 14, color = defaultPalette[5] },
			{ ratio = 12, color = defaultPalette[6] },
		}
		local total = 0
		for _, def in segDefs do
			total += math.max(0, def.ratio or 0)
		end
		if total <= 0 then
			for _, bar in ringBars do
				bar.BackgroundTransparency = 0.8
			end
			return
		end

		local gapBars = #segDefs > 1 and 1.4 or 0
		local usable = math.max(1, ringCount - gapBars * #segDefs)
		local cursor = 0
		local ranges = {}
		for idx, def in segDefs do
			local span = (math.max(0, def.ratio or 0) / total) * usable
			local s = cursor + 1
			local e = cursor + span
			table.insert(ranges, {
				s = s,
				e = e,
				color = def.color or defaultPalette[((idx - 1) % #defaultPalette) + 1],
			})
			cursor = e + gapBars
		end

		for i, bar in ringBars do
			local chosen = nil
			for _, r in ranges do
				if i >= r.s and i <= r.e then
					chosen = r.color
					break
				end
			end
			if chosen then
				bar.BackgroundColor3 = chosen
				bar.BackgroundTransparency = 0
			else
				bar.BackgroundColor3 = bgColor
				bar.BackgroundTransparency = 1
			end
		end
	end

	return api
end

return Charts
end)

-- ============================================================================
-- [7/9] Module: Library.Widgets (source: Widgets.lua)
-- ============================================================================
__register("Library.Widgets", function(script, require)
local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)
local Charts = require(script.Parent.Charts)

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween
local R = Theme.Radius

local create, tween, label, corner, stroke, padding =
	Util.create, Util.tween, Util.label, Util.corner, Util.stroke, Util.padding

local Widgets = {}

local function resolveTone(tone)
	if tone == "green" or tone == "success" then
		return C.green, C.greenPillBg
	elseif tone == "red" or tone == "danger" or tone == "error" then
		return C.red, C.redPillBg
	elseif tone == "yellow" or tone == "warning" then
		return C.yellow, C.yellowPillBg
	elseif tone == "amber" then
		return C.amber, C.yellowPillBg
	elseif tone == "blue" then
		return C.blue, C.bluePillBg
	elseif tone == "pink" or tone == "magenta" then
		return C.pink, C.pinkPillBg
	end
	return C.accentLight, C.accentPillBg
end

local function makeHeaderIcon(parent, iconKey, color)
	local pill = create("Frame", {
		Name = "IconPill",
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, parent)
	corner(pill, 8)
	stroke(pill, C.border, 1)
	Icons.create(pill, iconKey or "dot", 12, color or C.textSoft, UDim2.fromScale(0.5, 0.5), 4)
	return pill
end

local function makeStatusPill(parent, text, tone, props)
	local sFg, sBg = resolveTone(tone)
	local base = {
		Size = UDim2.fromOffset(78, 22),
		BackgroundColor3 = sBg,
		BorderSizePixel = 0,
		ZIndex = 4,
	}
	if props then
		for k, v in props do
			base[k] = v
		end
	end
	local pill = create("Frame", base, parent)
	corner(pill, 7)
	stroke(pill, sFg, 1, 0.76)

	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = sFg,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, pill)
	corner(dot, R.Pill)

	label({
		Position = UDim2.fromOffset(17, 0),
		Size = UDim2.new(1, -22, 1, 0),
		Text = tostring(text or ""),
		TextSize = 9,
		Font = F.Medium,
		TextColor3 = sFg,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
	}, pill)
	return pill
end

local function mountCardRoot(tab, defaultName, defaultHeight, parentOverride, propsOverride, radius, glowPreset, borderColor)
	local parent = parentOverride
	local props = propsOverride
	if not parent then
		tab.sectionCounter += 1
		parent = tab.Scroller
		props = {
			Name = defaultName,
			LayoutOrder = tab.sectionCounter,
			Size = UDim2.new(1, 0, 0, defaultHeight),
		}
	else
		props = props or {
			Name = defaultName,
			Size = UDim2.fromScale(1, 1),
		}
	end
	return Util.card(parent, props, radius or R.Card, borderColor or C.border, glowPreset)
end

local function makeCircleActionRow(parent, actions, yOffset, centered)
	local row = create("Frame", {
		Name = "CircleActions",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, yOffset or 0),
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, parent)

	local hAlign = centered and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left
	Util.hlist(row, centered and 16 or 14, Enum.VerticalAlignment.Top, hAlign)

	for idx, def in (actions or {}) do
		local isPrimary = def.Primary == true or (def.Primary == nil and idx == 1)
		local slot = create("Frame", {
			Name = "Action_" .. idx,
			LayoutOrder = idx,
			Size = UDim2.fromOffset(52, 50),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, row)

		local btn = create("TextButton", {
			Name = "Btn",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = isPrimary and C.pureWhite or C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 5,
		}, slot)
		corner(btn, R.Pill)
		local bStroke
		if isPrimary then
			create("UIGradient", {
				Rotation = 135,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, C.accentLight),
					ColorSequenceKeypoint.new(0.5, C.accent),
					ColorSequenceKeypoint.new(1, C.accentDeep),
				}),
			}, btn)
			bStroke = stroke(btn, C.accentLight, 1, 0.55)
		else
			bStroke = stroke(btn, C.border, 1)
		end

		local ic = Icons.create(btn, def.Icon or "plus", 14, isPrimary and C.pureWhite or C.textSoft, UDim2.fromScale(0.5, 0.5), 6)
		local lbl = label({
			Position = UDim2.fromOffset(0, 38),
			Size = UDim2.new(1, 0, 0, 12),
			Text = tostring(def.Name or ""),
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = isPrimary and C.accentLight or C.secondary,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		}, slot)

		btn.MouseEnter:Connect(function()
			if not isPrimary then
				tween(btn, T.Fast, { BackgroundColor3 = C.cardHover })
				tween(bStroke, T.Fast, { Color = C.borderFocus })
				ic.setColor(C.text, T.Fast)
				tween(lbl, T.Fast, { TextColor3 = C.text })
			else
				tween(bStroke, T.Fast, { Transparency = 0.15 })
			end
		end)
		btn.MouseLeave:Connect(function()
			if not isPrimary then
				tween(btn, T.Fast, { BackgroundColor3 = C.cardSecondary })
				tween(bStroke, T.Fast, { Color = C.border })
				ic.setColor(C.textSoft, T.Fast)
				tween(lbl, T.Fast, { TextColor3 = C.secondary })
			else
				tween(bStroke, T.Fast, { Transparency = 0.55 })
			end
		end)
		btn.MouseButton1Click:Connect(function()
			if type(def.Callback) == "function" then
				task.spawn(def.Callback)
			end
		end)
	end

	return row
end

-- ============================================================================
-- NEW REFERENCE-INSPIRED CARDS (v3.1.0)
-- ============================================================================

-- A. Hero Metric Card with ambient corner mesh glow, glass period dropdown,
--    bold hero figure, breakdown rows with directional deltas, and fading sparkline.
function Widgets.HeroMetricCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local glow = cfg.Glow
	if glow == nil then
		glow = "aurora"
	end
	local card = mountCardRoot(tab, "HeroMetricCard", cfg.Height or 296, parentOverride, propsOverride, R.HeroCard, glow, C.border)
	card.ClipsDescendants = true

	local body = create("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, card)
	padding(body, 18, 20, 16, 20)

	-- Header row
	local hdr = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, body)

	local badge = create("Frame", {
		Name = "Badge",
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = Color3.fromHex("#FFFFFF"),
		BackgroundTransparency = 0.80,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, hdr)
	corner(badge, 10)
	stroke(badge, C.pureWhite, 1, 0.78)
	if cfg.Monogram then
		label({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(cfg.Monogram),
			TextSize = 18,
			Font = F.Bold,
			TextColor3 = C.pureWhite,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
		}, badge)
	else
		Icons.create(badge, cfg.Icon or "analytics", 17, C.pureWhite, UDim2.fromScale(0.5, 0.5), 5)
	end

	local hasControls = cfg.Range ~= nil or (type(cfg.Ranges) == "table" and #cfg.Ranges > 0) or cfg.OnMenu ~= nil
	local captionLbl = label({
		Position = UDim2.fromOffset(46, 2),
		Size = UDim2.new(1, hasControls and -178 or -50, 0, 14),
		Text = tostring(cfg.Caption or "Overview"),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, hdr)
	local titleLbl = label({
		Position = UDim2.fromOffset(46, 16),
		Size = UDim2.new(1, hasControls and -178 or -50, 0, 18),
		Text = tostring(cfg.Title or "Total Metric"),
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, hdr)

	-- Right glass controls: Period cycler pill + optional overflow dots pill
	local rightBar = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, -1),
		Size = UDim2.fromOffset(132, 28),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, hdr)
	Util.hlist(rightBar, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local ranges = type(cfg.Ranges) == "table" and cfg.Ranges or nil
	local rangeIdx = 1
	local rangeTextLbl
	local applyRangeFn

	if ranges and #ranges > 0 or cfg.Range then
		local initialLabel = (ranges and ranges[1] and ranges[1].Label) or tostring(cfg.Range or "Last Month")
		local pillW = math.clamp(#initialLabel * 6.4 + 28, 76, 108)
		local rBtn = create("TextButton", {
			Name = "RangePill",
			LayoutOrder = 1,
			Size = UDim2.fromOffset(pillW, 28),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0.85,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 5,
		}, rightBar)
		corner(rBtn, 9)
		local rStroke = stroke(rBtn, C.pureWhite, 1, 0.78)

		rangeTextLbl = label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -24, 1, 0),
			Text = initialLabel,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = C.pureWhite,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 6,
		}, rBtn)
		Icons.create(rBtn, "chevdown", 8, C.pureWhite, UDim2.new(1, -11, 0.5, 0), 6)

		rBtn.MouseEnter:Connect(function()
			tween(rBtn, T.Fast, { BackgroundTransparency = 0.78 })
			tween(rStroke, T.Fast, { Transparency = 0.62 })
		end)
		rBtn.MouseLeave:Connect(function()
			tween(rBtn, T.Fast, { BackgroundTransparency = 0.85 })
			tween(rStroke, T.Fast, { Transparency = 0.78 })
		end)

		if ranges and #ranges > 1 then
			rBtn.MouseButton1Click:Connect(function()
				rangeIdx = (rangeIdx % #ranges) + 1
				local sel = ranges[rangeIdx]
				rangeTextLbl.Text = tostring(sel.Label or "")
				if type(applyRangeFn) == "function" then
					applyRangeFn(sel)
				end
				if type(cfg.OnRangeChange) == "function" then
					task.spawn(cfg.OnRangeChange, sel, rangeIdx)
				end
			end)
		end
	end

	if cfg.ShowMenu ~= false then
		local mBtn = create("TextButton", {
			Name = "MenuPill",
			LayoutOrder = 2,
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0.85,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 5,
		}, rightBar)
		corner(mBtn, 9)
		stroke(mBtn, C.pureWhite, 1, 0.78)
		Icons.create(mBtn, "dots", 12, C.pureWhite, UDim2.fromScale(0.5, 0.5), 6)
		mBtn.MouseEnter:Connect(function()
			tween(mBtn, T.Fast, { BackgroundTransparency = 0.76 })
		end)
		mBtn.MouseLeave:Connect(function()
			tween(mBtn, T.Fast, { BackgroundTransparency = 0.85 })
		end)
		mBtn.MouseButton1Click:Connect(function()
			if type(cfg.OnMenu) == "function" then
				task.spawn(cfg.OnMenu)
			end
		end)
	end

	-- Giant Hero Value
	local function formatHero(val, prefix, suffix)
		local out = ""
		if prefix and prefix ~= "" then
			out ..= string.format('<font color="#A0A0A0" size="18">%s</font>', Util.escape(prefix))
		end
		out ..= Util.escape(val or "0")
		if suffix and suffix ~= "" then
			out ..= string.format('<font color="#A0A0A0" size="16">%s</font>', Util.escape(suffix))
		end
		return out
	end

	local valLbl = label({
		Name = "HeroValue",
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 0, 42),
		RichText = true,
		Text = formatHero(cfg.Value or "0", cfg.Prefix, cfg.Suffix),
		TextSize = 31,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, body)

	-- Breakdown rows
	local bdHolder = create("Frame", {
		Name = "Breakdown",
		Position = UDim2.fromOffset(0, 108),
		Size = UDim2.new(1, 0, 0, 88),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, body)
	Util.list(bdHolder, 4)

	local function renderBreakdown(list)
		Util.clearChildren(bdHolder, true)
		for idx, item in (list or {}) do
			local r = create("Frame", {
				Name = "Row_" .. idx,
				LayoutOrder = idx,
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundTransparency = 1,
				ZIndex = 4,
			}, bdHolder)

			label({
				Size = UDim2.new(0.42, 0, 1, 0),
				Text = tostring(item.Label or ""),
				TextSize = 12,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, r)

			label({
				Position = UDim2.fromScale(0.42, 0),
				Size = UDim2.new(0.32, -4, 1, 0),
				Text = tostring(item.Value or ""),
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = Color3.fromHex("#C6C6C6"),
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, r)

			if item.Delta and item.Delta ~= "" then
				local isUp = item.Up ~= false
				local arrowColor = isUp and C.green or C.red
				Icons.create(
					r,
					isUp and "arrowup" or "arrowdown",
					10,
					arrowColor,
					UDim2.new(0.77, 4, 0.5, 0),
					5
				)
				label({
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.new(0.20, 0, 1, 0),
					Text = tostring(item.Delta),
					TextSize = 11,
					Font = F.Bold,
					TextColor3 = C.pureWhite,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 5,
				}, r)
			end
		end
	end

	-- Bottom fading sparkline
	local spark = Charts.Sparkline(body, UDim2.new(1, 0, 0, 52), UDim2.new(0, 0, 1, -52))

	local api = { Instance = card, TitleLabel = titleLbl, CaptionLabel = captionLbl, ValueLabel = valLbl, Sparkline = spark }
	function api:SetTitle(txt)
		titleLbl.Text = tostring(txt or "")
	end
	function api:SetCaption(txt)
		captionLbl.Text = tostring(txt or "")
	end
	function api:SetValue(val, prefix, suffix)
		valLbl.Text = formatHero(
			val,
			prefix ~= nil and prefix or cfg.Prefix,
			suffix ~= nil and suffix or cfg.Suffix
		)
	end
	function api:SetBreakdown(list)
		renderBreakdown(list)
	end
	function api:SetSeries(vals, labels, col)
		spark:SetData(vals, labels, col)
	end
	function api:SetRange(index)
		if ranges and ranges[index] then
			rangeIdx = index
			local sel = ranges[index]
			if rangeTextLbl then
				rangeTextLbl.Text = tostring(sel.Label or "")
			end
			if sel.Value ~= nil then
				api:SetValue(sel.Value, sel.Prefix, sel.Suffix)
			end
			if sel.Breakdown then
				api:SetBreakdown(sel.Breakdown)
			end
			if sel.Series then
				api:SetSeries(sel.Series, sel.Labels or cfg.Labels)
			end
		end
	end

	applyRangeFn = function(sel)
		if sel.Value ~= nil then
			api:SetValue(sel.Value, sel.Prefix, sel.Suffix)
		end
		if sel.Breakdown then
			api:SetBreakdown(sel.Breakdown)
		end
		if sel.Series then
			api:SetSeries(sel.Series, sel.Labels or cfg.Labels)
		end
	end

	if ranges and ranges[1] then
		api:SetRange(1)
	else
		renderBreakdown(cfg.Breakdown)
		spark:SetData(cfg.Series, cfg.Labels)
	end

	return api
end

-- B. Tabbed Data Table Card (Advances + Billing & Invoice fusion)
--    Inline filter tabs with crisp white bottom active bar, selected row highlight,
--    dot-prefixed tinted status pills, and optional trailing right arrow.
function Widgets.TabbedTable(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local tabsDef = cfg.Tabs or { "All" }
	local columns = cfg.Columns or { "Item", "Info", "Status" }
	local allRows = cfg.Rows or {}
	local activeTab = cfg.DefaultTab or tabsDef[1]
	local selectedIdx = cfg.DefaultSelected or 2
	local showArrow = cfg.ShowArrow ~= false
	local rowH = cfg.RowHeight or 36

	local card = mountCardRoot(tab, "TabbedTable", cfg.Height or 296, parentOverride, propsOverride, R.HeroCard, cfg.Glow, C.border)
	card.ClipsDescendants = true

	-- Top Header Bar (48px) with bottom hairline divider
	local hdr = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)

	create("Frame", {
		Name = "HeaderDivider",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, hdr)

	local iconBox = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 18, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = C.cardGlass,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, hdr)
	corner(iconBox, 7)
	stroke(iconBox, C.borderFocus, 1, 0.45)
	Icons.create(iconBox, cfg.Icon or "filter", 12, C.text, UDim2.fromScale(0.5, 0.5), 5)

	label({
		Position = UDim2.fromOffset(52, 0),
		Size = UDim2.new(0.45, -52, 1, 0),
		Text = tostring(cfg.Title or "Records"),
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, hdr)

	-- Inline filter tabs with bottom crisp white rounded-top indicator
	local tabBar = create("Frame", {
		Name = "FilterTabs",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 0),
		Size = UDim2.new(0.56, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, hdr)
	Util.hlist(tabBar, 16, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local tabButtons = {}
	local renderRows

	for idx, tName in tabsDef do
		local strName = tostring(tName)
		local bw = math.max(30, #strName * 7 + 10)
		local tb = create("TextButton", {
			Name = "Tab_" .. strName,
			LayoutOrder = idx,
			Size = UDim2.new(0, bw, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 5,
		}, tabBar)
		local tLbl = label({
			Size = UDim2.fromScale(1, 1),
			Text = strName,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 6,
		}, tb)
		local bar = create("Frame", {
			Name = "Indicator",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.new(1, 4, 0, 3),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 6,
		}, tb)
		corner(bar, 2)

		tabButtons[strName] = { label = tLbl, bar = bar }

		tb.MouseEnter:Connect(function()
			if activeTab ~= strName then
				tween(tLbl, T.Fast, { TextColor3 = C.textSoft })
			end
		end)
		tb.MouseLeave:Connect(function()
			if activeTab ~= strName then
				tween(tLbl, T.Fast, { TextColor3 = C.secondary })
			end
		end)
		tb.MouseButton1Click:Connect(function()
			if activeTab ~= strName then
				activeTab = strName
				selectedIdx = 1
				for k, ui in tabButtons do
					local on = k == activeTab
					tween(ui.label, T.Fast, { TextColor3 = on and C.pureWhite or C.secondary })
					ui.bar.Visible = on
				end
				renderRows()
				if type(cfg.OnTabChange) == "function" then
					task.spawn(cfg.OnTabChange, activeTab)
				end
			end
		end)
	end

	local function syncTabVisuals()
		for k, ui in tabButtons do
			local on = k == activeTab
			ui.label.TextColor3 = on and C.pureWhite or C.secondary
			ui.bar.Visible = on
		end
	end

	-- Column geometry
	local colCount = math.max(1, #columns)
	local colWidths = {}
	if colCount == 2 then
		colWidths = { 0.68, 0.32 }
	elseif colCount == 3 then
		colWidths = { 0.44, 0.30, 0.26 }
	elseif colCount == 4 then
		colWidths = { 0.31, 0.24, 0.23, 0.22 }
	else
		local s = 1 / colCount
		for i = 1, colCount do
			colWidths[i] = s
		end
	end
	local colOffsets = {}
	local acc = 0
	for i = 1, colCount do
		colOffsets[i] = acc
		acc += colWidths[i]
	end
	local rightPad = showArrow and 26 or 8

	-- Column headers row
	local colHdr = create("Frame", {
		Name = "Columns",
		Position = UDim2.fromOffset(18, 56),
		Size = UDim2.new(1, -(18 + 18 + rightPad - 8), 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)
	for i, cName in columns do
		label({
			Position = UDim2.fromScale(colOffsets[i], 0),
			Size = UDim2.fromScale(colWidths[i], 1),
			Text = tostring(cName),
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = i == 1 and C.textSoft or C.secondary,
			TextXAlignment = i == colCount and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
			ZIndex = 4,
		}, colHdr)
	end

	local scroller = create("ScrollingFrame", {
		Name = "Rows",
		Position = UDim2.fromOffset(10, 77),
		Size = UDim2.new(1, -20, 1, -83),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ZIndex = 4,
	}, card)
	Util.list(scroller, 1)

	renderRows = function()
		Util.clearChildren(scroller, true)
		local filtered = {}
		local activeLower = string.lower(tostring(activeTab or "all"))
		for _, r in allRows do
			if activeLower == "all" then
				table.insert(filtered, r)
			else
				local tag = string.lower(tostring(r.Category or r.Status or ""))
				if tag == activeLower then
					table.insert(filtered, r)
				end
			end
		end

		if #filtered == 0 then
			label({
				Size = UDim2.new(1, 0, 0, 64),
				Text = "No records in " .. tostring(activeTab),
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
			}, scroller)
			return
		end

		for idx, item in filtered do
			local isSelected = idx == selectedIdx
			local hasSub = item.Subtitle ~= nil and item.Subtitle ~= ""
			local rh = hasSub and math.max(rowH, 40) or rowH

			local rBtn = create("TextButton", {
				Name = "Row_" .. idx,
				LayoutOrder = idx,
				Size = UDim2.new(1, 0, 0, rh),
				BackgroundColor3 = isSelected and C.selected or C.hover,
				BackgroundTransparency = isSelected and 0 or 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 4,
			}, scroller)
			corner(rBtn, 9)

			if not isSelected and idx < #filtered then
				create("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 8, 1, 0),
					Size = UDim2.new(1, -16, 0, 1),
					BackgroundColor3 = C.borderSubtle,
					BorderSizePixel = 0,
					ZIndex = 4,
				}, rBtn)
			end

			local inner = create("Frame", {
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -(8 + rightPad), 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 5,
			}, rBtn)

			local primaryColor = isSelected and C.pureWhite or Color3.fromHex("#A4A4A4")
			local valueColor = isSelected and C.pureWhite or C.secondary

			label({
				Position = UDim2.new(0, 0, 0, hasSub and 6 or 0),
				Size = UDim2.new(colWidths[1], -8, hasSub and 0 or 1, hasSub and 15 or 0),
				Text = tostring(item.Title or ""),
				TextSize = 11,
				Font = isSelected and F.Medium or F.Regular,
				TextColor3 = primaryColor,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, inner)
			if hasSub then
				label({
					Position = UDim2.new(0, 0, 0, 21),
					Size = UDim2.new(colWidths[1], -8, 0, 13),
					Text = tostring(item.Subtitle),
					TextSize = 9,
					Font = F.Regular,
					TextColor3 = isSelected and C.textSoft or C.muted,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 5,
				}, inner)
			end

			local vals = item.Values or {}
			for ci = 2, colCount - 1 do
				label({
					Position = UDim2.fromScale(colOffsets[ci], 0),
					Size = UDim2.new(colWidths[ci], -8, 1, 0),
					Text = tostring(vals[ci - 1] or ""),
					TextSize = 11,
					Font = (ci == 2 and isSelected) and F.Bold or F.Regular,
					TextColor3 = valueColor,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 5,
				}, inner)
			end

			if colCount >= 2 then
				if item.Status then
					makeStatusPill(inner, item.Status, item.StatusTone or item.Tone or "green", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(colOffsets[colCount] + colWidths[colCount] * 0.5, 0, 0.5, 0),
						Size = UDim2.fromOffset(74, 21),
					})
				elseif vals[colCount - 1] then
					label({
						Position = UDim2.fromScale(colOffsets[colCount], 0),
						Size = UDim2.fromScale(colWidths[colCount], 1),
						Text = tostring(vals[colCount - 1]),
						TextSize = 11,
						Font = isSelected and F.Bold or F.Regular,
						TextColor3 = valueColor,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 5,
					}, inner)
				end
			end

			if showArrow then
				Icons.create(
					rBtn,
					"arrowright",
					11,
					isSelected and C.textSoft or C.muted,
					UDim2.new(1, -13, 0.5, 0),
					5
				)
			end

			rBtn.MouseEnter:Connect(function()
				if not isSelected then
					tween(rBtn, T.Fast, { BackgroundTransparency = 0 })
				end
			end)
			rBtn.MouseLeave:Connect(function()
				if not isSelected then
					tween(rBtn, T.Fast, { BackgroundTransparency = 1 })
				end
			end)
			rBtn.MouseButton1Click:Connect(function()
				selectedIdx = idx
				renderRows()
				if type(item.Callback) == "function" then
					task.spawn(item.Callback, item)
				elseif type(cfg.OnRowClick) == "function" then
					task.spawn(cfg.OnRowClick, item)
				end
			end)
		end
	end

	syncTabVisuals()
	renderRows()

	local api = { Instance = card, Body = scroller }
	function api:SetRows(rows)
		allRows = rows or {}
		renderRows()
	end
	function api:AddRow(rowItem)
		table.insert(allRows, rowItem)
		renderRows()
	end
	function api:SetFilter(tabName)
		if tabButtons[tabName] then
			activeTab = tabName
			selectedIdx = 1
			syncTabVisuals()
			renderRows()
		end
	end
	function api:SelectRow(idx)
		selectedIdx = idx or 1
		renderRows()
	end
	return api
end

-- C. Cashflow / Diverging Bar Chart Card (Image 2 style)
function Widgets.CashflowCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "CashflowCard", cfg.Height or 224, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 16, 16, 14, 16)

	label({
		Size = UDim2.new(0.65, 0, 0, 18),
		Text = tostring(cfg.Title or "Cashflow"),
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, card)

	if cfg.Subtitle then
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.35, 0, 0, 18),
			Text = tostring(cfg.Subtitle),
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 4,
		}, card)
	end

	local chart = Charts.DivergingBars(card, UDim2.new(1, 0, 1, -28), UDim2.fromOffset(0, 28), cfg.OnSelect)
	chart:SetData(cfg.Data or {}, cfg.Selected or 4, cfg.SeriesLabels)

	local api = { Instance = card, Chart = chart }
	function api:SetData(data, sel, labels)
		chart:SetData(data, sel, labels)
	end
	function api:SelectIndex(idx)
		chart:SelectIndex(idx)
	end
	return api
end

-- D. Area Line Chart Card with timeframe pill switcher & action pills (Image 2 Apple Inc. style)
function Widgets.AreaChartCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "AreaChartCard", cfg.Height or 224, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 16, 16, 14, 16)

	local ranges = cfg.Ranges or {}
	local activeRangeIdx = cfg.DefaultRange or math.min(3, math.max(1, #ranges))

	-- Top title + timeframe pills
	local top = create("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)

	label({
		Size = UDim2.new(0.5, 0, 0, 17),
		Text = tostring(cfg.Title or "Metric Trend"),
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, top)

	if cfg.Subtitle then
		label({
			Position = UDim2.fromOffset(0, 17),
			Size = UDim2.new(0.5, 0, 0, 13),
			Text = tostring(cfg.Subtitle),
			TextSize = 9,
			Font = F.Medium,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
		}, top)
	end

	local rangeBar = create("Frame", {
		Name = "RangeBar",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.55, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, top)
	Util.hlist(rangeBar, 2, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local area = Charts.AreaLine(card, UDim2.new(1, 0, 1, -86), UDim2.fromOffset(0, 40))

	-- Bottom row: Value + delta left, 1–2 pill CTA buttons right
	local bot = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)

	local valLbl = label({
		Size = UDim2.fromOffset(92, 30),
		Text = tostring(cfg.Value or "0"),
		TextSize = 18,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
	}, bot)

	local deltaLbl = label({
		Position = UDim2.fromOffset(94, 0),
		Size = UDim2.fromOffset(66, 30),
		Text = tostring(cfg.Delta or ""),
		TextSize = 9,
		Font = F.Medium,
		TextColor3 = (cfg.Up == false) and C.red or C.green,
		ZIndex = 5,
	}, bot)

	local ctaBar = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(128, 28),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, bot)
	Util.hlist(ctaBar, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local function addCta(order, def, primary)
		if not def then
			return
		end
		local labelText = type(def) == "string" and def or (def.Name or "Action")
		local cb = type(def) == "table" and def.Callback or nil
		local bw = math.clamp(#labelText * 6.5 + 24, 48, 72)
		local b = create("TextButton", {
			Name = "CTA_" .. order,
			LayoutOrder = order,
			Size = UDim2.fromOffset(bw, 26),
			BackgroundColor3 = primary and C.pureWhite or C.cardGlass,
			AutoButtonColor = false,
			Text = labelText,
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = primary and C.pureWhite or C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, ctaBar)
		corner(b, R.Pill)
		if primary then
			create("UIGradient", {
				Rotation = 120,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, C.accentLight),
					ColorSequenceKeypoint.new(0.5, C.accent),
					ColorSequenceKeypoint.new(1, C.accentDeep),
				}),
			}, b)
		else
			stroke(b, C.borderFocus, 1, 0.35)
		end
		b.MouseEnter:Connect(function()
			if not primary then
				tween(b, T.Fast, { BackgroundColor3 = C.selected })
			end
		end)
		b.MouseLeave:Connect(function()
			if not primary then
				tween(b, T.Fast, { BackgroundColor3 = C.cardGlass })
			end
		end)
		b.MouseButton1Click:Connect(function()
			if type(cb) == "function" then
				task.spawn(cb)
			end
		end)
	end

	addCta(1, cfg.PrimaryAction, true)
	addCta(2, cfg.SecondaryAction, false)

	local pillBtns = {}
	local function applyRange(idx)
		activeRangeIdx = idx
		for i, pb in pillBtns do
			local on = i == idx
			pb.BackgroundTransparency = on and 0 or 1
			pb.TextColor3 = on and C.pureWhite or C.muted
			pb.Font = on and F.Bold or F.Medium
		end
		local r = ranges[idx]
		if r then
			if r.Values then
				area:SetValues(r.Values, r.Color or cfg.Color)
			end
			if r.Value ~= nil then
				valLbl.Text = tostring(r.Value)
			end
			if r.Delta ~= nil then
				local arrow = (r.Up == false) and "▼ " or "▲ "
				deltaLbl.Text = arrow .. tostring(r.Delta)
				deltaLbl.TextColor3 = (r.Up == false) and C.red or C.green
			end
		end
	end

	for i, r in ranges do
		local pb = create("TextButton", {
			Name = "R_" .. tostring(r.Label or i),
			LayoutOrder = i,
			Size = UDim2.fromOffset(25, 20),
			BackgroundColor3 = C.cardGlass,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = tostring(r.Label or i),
			TextSize = 9,
			Font = F.Medium,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, rangeBar)
		corner(pb, 6)
		pillBtns[i] = pb
		pb.MouseButton1Click:Connect(function()
			Util.pop(pb, 1.12)
			applyRange(i)
			if type(cfg.OnRangeChange) == "function" then
				task.spawn(cfg.OnRangeChange, r, i)
			end
		end)
	end

	if #ranges > 0 then
		applyRange(activeRangeIdx)
	else
		area:SetValues(cfg.Values, cfg.Color)
		if cfg.Delta then
			deltaLbl.Text = ((cfg.Up == false) and "▼ " or "▲ ") .. tostring(cfg.Delta)
		end
	end

	local api = { Instance = card, Chart = area }
	function api:SelectRange(idx)
		if ranges[idx] then
			applyRange(idx)
		end
	end
	function api:SetValue(v, d, isUp)
		valLbl.Text = tostring(v or "")
		if d ~= nil then
			deltaLbl.Text = ((isUp == false) and "▼ " or "▲ ") .. tostring(d)
			deltaLbl.TextColor3 = (isUp == false) and C.red or C.green
		end
	end
	function api:SetValues(vals, col)
		area:SetValues(vals, col)
	end
	return api
end

-- E. Segmented Glowing Purple Donut Card with pagination dots (Image 2 May, 2023 / Expenses)
function Widgets.SegmentedDonutCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "SegmentedDonutCard", cfg.Height or 224, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 14, 14, 12, 14)

	local captionLbl = label({
		Size = UDim2.new(1, 0, 0, 16),
		Text = tostring(cfg.Caption or ""),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, card)

	local donut = Charts.SegmentedDonut(card, cfg.Diameter or 126, cfg.Thickness or 10, UDim2.new(0.5, 0, 0.5, 2), C.card)

	local pages = cfg.Pages or {
		{
			Caption = cfg.Caption or "Overview",
			Subtitle = cfg.Subtitle or "Total",
			Value = cfg.Value or "$0.00",
			Segments = cfg.Segments,
		},
	}
	local activePage = math.clamp(cfg.DefaultPage or 1, 1, math.max(1, #pages))

	local dotsHolder = create("Frame", {
		Name = "Dots",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundTransparency = 1,
		Visible = #pages > 1,
		ZIndex = 5,
	}, card)
	Util.hlist(dotsHolder, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Center)

	local dotBtns = {}
	local function setPage(idx)
		activePage = math.clamp(idx, 1, math.max(1, #pages))
		local p = pages[activePage]
		if p then
			captionLbl.Text = tostring(p.Caption or "")
			donut:SetData(p.Subtitle or "", p.Value or "", p.Segments)
		end
		for i, d in dotBtns do
			local on = i == activePage
			d.BackgroundColor3 = on and C.accentLight or C.selected
			d.Size = on and UDim2.fromOffset(7, 7) or UDim2.fromOffset(5, 5)
		end
	end

	local function buildDots()
		Util.clearChildren(dotsHolder, true)
		table.clear(dotBtns)
		dotsHolder.Visible = #pages > 1
		for i = 1, #pages do
			local d = create("TextButton", {
				Name = "Dot_" .. i,
				LayoutOrder = i,
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = C.selected,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 6,
			}, dotsHolder)
			corner(d, R.Pill)
			dotBtns[i] = d
			d.MouseButton1Click:Connect(function()
				setPage(i)
				if type(cfg.OnPageChange) == "function" then
					task.spawn(cfg.OnPageChange, pages[i], i)
				end
			end)
		end
	end

	buildDots()
	setPage(activePage)

	local api = { Instance = card, Chart = donut }
	function api:SetPage(idx)
		setPage(idx)
	end
	function api:SetPages(newPages, startIdx)
		pages = newPages or {}
		buildDots()
		setPage(startIdx or 1)
	end
	return api
end

-- F. Spotlight Card Carousel (Image 2 Credit cards showcase — general-purpose pass/plan/profile carousel)
function Widgets.SpotlightCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "SpotlightCard", cfg.Height or 292, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 14, 16, 12, 16)

	local hdr = create("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)

	local prevBtn = create("TextButton", {
		Name = "Prev",
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 5,
	}, hdr)
	Icons.create(prevBtn, "chevleft", 11, C.secondary)

	label({
		Size = UDim2.fromScale(1, 1),
		Text = tostring(cfg.Title or "Featured Cards"),
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, hdr)

	local nextBtn = create("TextButton", {
		Name = "Next",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 5,
	}, hdr)
	Icons.create(nextBtn, "chevright", 11, C.secondary)

	local stage = create("Frame", {
		Name = "Stage",
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 1, -92),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
	}, card)

	local items = cfg.Cards or {
		{ Label = "Balance", Value = "$2,877", Code = "5467 8755 1237 5686", MetaLeft = "03/28", MetaRight = "PRO" },
	}
	local activeIdx = math.clamp(cfg.DefaultIndex or 1, 1, math.max(1, #items))
	local masked = false

	local function drawCardTile(parent, item, isCenter, pos, size, onClick)
		local btn = create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = pos,
			Size = size,
			BackgroundColor3 = isCenter and C.pureWhite or Color3.fromHex("#141414"),
			BackgroundTransparency = isCenter and 0 or 0.12,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = isCenter and 6 or 4,
		}, parent)
		corner(btn, isCenter and 16 or 13)
		stroke(btn, isCenter and C.accentLight or C.border, 1, isCenter and 0.45 or 0.25)

		if isCenter then
			local c1 = item.ColorStart or Color3.fromHex("#25104E")
			local c2 = item.ColorMid or C.accent
			local c3 = item.ColorEnd or C.accentLight
			create("UIGradient", {
				Rotation = 130,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, c1),
					ColorSequenceKeypoint.new(0.52, c2),
					ColorSequenceKeypoint.new(1, c3),
				}),
			}, btn)

			-- Soft diagonal fiber sheen strips
			for s = 1, 3 do
				local band = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.55, (s - 2) * 14, 0.46, (s - 2) * 10),
					Size = UDim2.new(1.5, 0, 0, 14 - s * 2),
					Rotation = 26 + s * 4,
					BackgroundColor3 = C.pureWhite,
					BackgroundTransparency = 0.87 + s * 0.02,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, btn)
				corner(band, 99)
			end
		end

		-- Top emblems: diamond dots left + twin overlapping circles right
		local dotMark = create("Frame", {
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, btn)
		for _, off in { { 4, 0 }, { 0, 4 }, { 8, 4 }, { 4, 8 } } do
			local d = create("Frame", {
				Position = UDim2.fromOffset(off[1], off[2]),
				Size = UDim2.fromOffset(3, 3),
				BackgroundColor3 = isCenter and C.pureWhite or C.secondary,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, dotMark)
			corner(d, 99)
		end

		local cA = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -20, 0, 12),
			Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = isCenter and 0.15 or 0.55,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, btn)
		corner(cA, 99)
		local cB = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 12),
			Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = isCenter and 0.45 or 0.78,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, btn)
		corner(cB, 99)

		-- Balance / Value
		label({
			Position = UDim2.fromOffset(12, isCenter and 68 or 58),
			Size = UDim2.new(1, -24, 0, 12),
			Text = tostring(item.Label or "Balance"),
			TextSize = 8,
			Font = F.Regular,
			TextColor3 = isCenter and Color3.fromHex("#E8DDFB") or C.muted,
			ZIndex = 7,
		}, btn)
		label({
			Position = UDim2.fromOffset(12, isCenter and 80 or 70),
			Size = UDim2.new(1, -24, 0, 22),
			Text = masked and "••••••" or tostring(item.Value or ""),
			TextSize = isCenter and 16 or 12,
			Font = F.Bold,
			TextColor3 = isCenter and C.pureWhite or C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
		}, btn)

		-- Frosted bottom glass strip
		local glass = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, isCenter and 56 or 44),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = isCenter and 0.84 or 0.96,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, btn)
		padding(glass, 8, 12, 8, 12)

		label({
			Size = UDim2.new(1, 0, 0, 10),
			Text = tostring(item.CodeLabel or "ID Number"),
			TextSize = 7,
			Font = F.Regular,
			TextColor3 = isCenter and Color3.fromHex("#E6DAFC") or C.muted,
			ZIndex = 8,
		}, glass)

		local rawCode = tostring(item.Code or "")
		local shownCode = masked and ("•••• •••• " .. string.sub(rawCode, -4)) or rawCode
		label({
			Position = UDim2.fromOffset(0, 12),
			Size = UDim2.new(1, 0, 0, 13),
			Text = shownCode,
			TextSize = 8,
			Font = F.Mono,
			TextColor3 = isCenter and C.pureWhite or C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 8,
		}, glass)

		if isCenter then
			label({
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(0.55, 0, 0, 12),
				Text = tostring(item.MetaLeft or ""),
				TextSize = 8,
				Font = F.Medium,
				TextColor3 = Color3.fromHex("#F0E9FF"),
				ZIndex = 8,
			}, glass)
			label({
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.fromScale(1, 1),
				Size = UDim2.new(0.45, 0, 0, 12),
				Text = tostring(item.MetaRight or ""),
				TextSize = 8,
				Font = F.Bold,
				TextColor3 = C.pureWhite,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 8,
			}, glass)
		end

		if onClick then
			btn.MouseButton1Click:Connect(onClick)
		end
	end

	local function renderStage()
		Util.clearChildren(stage, false)
		local n = #items
		if n == 0 then
			return
		end
		activeIdx = ((activeIdx - 1) % n) + 1
		if n >= 2 then
			local prevIdx = ((activeIdx - 2) % n) + 1
			local nextIdx = (activeIdx % n) + 1
			drawCardTile(stage, items[prevIdx], false, UDim2.new(0.5, -134, 0.5, 2), UDim2.fromOffset(112, 142), function()
				activeIdx = prevIdx
				renderStage()
			end)
			if n >= 3 then
				drawCardTile(stage, items[nextIdx], false, UDim2.new(0.5, 134, 0.5, 2), UDim2.fromOffset(112, 142), function()
					activeIdx = nextIdx
					renderStage()
				end)
			end
		end
		drawCardTile(stage, items[activeIdx], true, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(146, 168))
	end

	prevBtn.MouseButton1Click:Connect(function()
		activeIdx -= 1
		renderStage()
	end)
	nextBtn.MouseButton1Click:Connect(function()
		activeIdx += 1
		renderStage()
	end)

	renderStage()

	local actions = cfg.Actions or {
		{ Name = "Hide", Icon = "eyeoff", Primary = true },
		{ Name = "Freeze", Icon = "freeze" },
		{ Name = "Settings", Icon = "settings" },
	}
	makeCircleActionRow(card, actions, 0, true)

	local api = { Instance = card }
	function api:SelectIndex(idx)
		activeIdx = idx or 1
		renderStage()
	end
	function api:SetMasked(isMasked)
		masked = isMasked == true
		renderStage()
	end
	function api:ToggleMasked()
		masked = not masked
		renderStage()
		return masked
	end
	function api:SetCards(list)
		items = list or {}
		renderStage()
	end
	return api
end

-- G. Tile Deck Card (Image 2 Home / Transactions — big hero metric + 2-row colored tile grid + circular action buttons)
function Widgets.TileDeckCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "TileDeckCard", cfg.Height or 292, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 16, 18, 12, 18)

	local hdr = create("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)
	label({
		Size = UDim2.new(1, -34, 1, 0),
		Text = tostring(cfg.Title or "Overview"),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 4,
	}, hdr)

	if cfg.BadgeText then
		local av = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = C.accentPillBg,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, hdr)
		corner(av, R.Pill)
		stroke(av, C.accentLight, 1, 0.45)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(cfg.BadgeText),
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = C.accentLight,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
		}, av)
	end

	label({
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 14),
		Text = tostring(cfg.Caption or "Main Account"),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		ZIndex = 4,
	}, card)

	local valLbl = label({
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, 0, 0, 30),
		Text = tostring(cfg.Value or "0"),
		TextSize = 24,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 4,
	}, card)

	local subHdr = create("Frame", {
		Position = UDim2.fromOffset(0, 84),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)
	label({
		Size = UDim2.new(0.7, 0, 1, 0),
		Text = tostring(cfg.SectionTitle or "Recent Activity"),
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		ZIndex = 4,
	}, subHdr)
	if cfg.ViewAllLabel or cfg.OnViewAll then
		local va = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(64, 18),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = tostring(cfg.ViewAllLabel or "View all"),
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 5,
		}, subHdr)
		va.MouseEnter:Connect(function()
			tween(va, T.Fast, { TextColor3 = C.text })
		end)
		va.MouseLeave:Connect(function()
			tween(va, T.Fast, { TextColor3 = C.secondary })
		end)
		va.MouseButton1Click:Connect(function()
			if type(cfg.OnViewAll) == "function" then
				task.spawn(cfg.OnViewAll)
			end
		end)
	end

	local scroller = create("ScrollingFrame", {
		Name = "TileScroller",
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 0, 102),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ZIndex = 4,
	}, card)
	Util.hlist(scroller, 8, Enum.VerticalAlignment.Top)

	local function renderItems(list)
		Util.clearChildren(scroller, true)
		list = list or {}
		local cols = math.ceil(#list / 2)
		for c = 1, cols do
			local pair = create("Frame", {
				Name = "Pair_" .. c,
				LayoutOrder = c,
				Size = UDim2.fromOffset(156, 100),
				BackgroundTransparency = 1,
				ZIndex = 4,
			}, scroller)
			Util.list(pair, 8)
			for r = 1, 2 do
				local idx = (c - 1) * 2 + r
				local it = list[idx]
				if it then
					local fg, bg = resolveTone(it.Tone)
					local tile = create("TextButton", {
						Name = "Tile_" .. idx,
						LayoutOrder = r,
						Size = UDim2.new(1, 0, 0, 46),
						BackgroundColor3 = C.cardSecondary,
						AutoButtonColor = false,
						Text = "",
						BorderSizePixel = 0,
						ZIndex = 5,
					}, pair)
					corner(tile, 12)
					local st = stroke(tile, C.border, 1)

					local icBox = create("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 8, 0.5, 0),
						Size = UDim2.fromOffset(30, 30),
						BackgroundColor3 = it.BadgeBg or bg,
						BorderSizePixel = 0,
						ZIndex = 6,
					}, tile)
					corner(icBox, 8)
					if it.Monogram then
						label({
							Size = UDim2.fromScale(1, 1),
							Text = tostring(it.Monogram),
							TextSize = 13,
							Font = F.Bold,
							TextColor3 = it.BadgeFg or fg,
							TextXAlignment = Enum.TextXAlignment.Center,
							ZIndex = 7,
						}, icBox)
					else
						Icons.create(icBox, it.Icon or "star", 14, it.BadgeFg or fg, UDim2.fromScale(0.5, 0.5), 7)
					end

					label({
						Position = UDim2.fromOffset(45, 9),
						Size = UDim2.new(1, -52, 0, 14),
						Text = tostring(it.Title or ""),
						TextSize = 10,
						Font = F.Medium,
						TextColor3 = C.text,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 6,
					}, tile)
					label({
						Position = UDim2.fromOffset(45, 24),
						Size = UDim2.new(1, -52, 0, 13),
						Text = tostring(it.Subtitle or ""),
						TextSize = 9,
						Font = F.Regular,
						TextColor3 = it.Positive and C.green or C.secondary,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 6,
					}, tile)

					tile.MouseEnter:Connect(function()
						tween(tile, T.Fast, { BackgroundColor3 = C.cardHover })
						tween(st, T.Fast, { Color = C.borderFocus })
					end)
					tile.MouseLeave:Connect(function()
						tween(tile, T.Fast, { BackgroundColor3 = C.cardSecondary })
						tween(st, T.Fast, { Color = C.border })
					end)
					tile.MouseButton1Click:Connect(function()
						Util.pop(tile, 0.96)
						if type(it.Callback) == "function" then
							task.spawn(it.Callback, it)
						end
					end)
				end
			end
		end
	end

	renderItems(cfg.Items)

	if type(cfg.Actions) == "table" and #cfg.Actions > 0 then
		makeCircleActionRow(card, cfg.Actions, 0, false)
	end

	local api = { Instance = card }
	function api:SetItems(list)
		renderItems(list)
	end
	function api:SetValue(v)
		valLbl.Text = tostring(v or "")
	end
	return api
end

-- H. Sleek Compact Banner Card (Image 1 bottom Chartly / Revenue Rate bar)
function Widgets.BannerCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "BannerCard", cfg.Height or 66, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	if cfg.Shimmer then
		Util.shimmer(card, tab and tab.maid, C.pureWhite, 0.94, cfg.ShimmerInterval or 4.5)
	end
	padding(card, 12, 18, 12, 18)

	local tile = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = Color3.fromHex("#1D1D1D"),
		BorderSizePixel = 0,
		ZIndex = 4,
	}, card)
	corner(tile, 11)
	stroke(tile, C.borderFocus, 1, 0.35)

	if cfg.Icon then
		Icons.create(tile, cfg.Icon, 17, C.pureWhite, UDim2.fromScale(0.5, 0.5), 5)
	else
		-- Luminous pearl/violet gradient orb matching Image 1's bottom Chartly icon
		local orb = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, tile)
		corner(orb, R.Pill)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C.pureWhite),
				ColorSequenceKeypoint.new(0.65, Color3.fromHex("#E8E4F0")),
				ColorSequenceKeypoint.new(1, C.accentLight),
			}),
		}, orb)
	end

	local bCaptionLbl = label({
		Position = UDim2.fromOffset(50, 5),
		Size = UDim2.new(0.40, -50, 0, 14),
		Text = tostring(cfg.Caption or ""),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, card)
	local bTitleLbl = label({
		Position = UDim2.fromOffset(50, 20),
		Size = UDim2.new(0.40, -50, 0, 18),
		Text = tostring(cfg.Title or "Summary"),
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, card)

	if type(cfg.Badges) == "table" and #cfg.Badges > 0 then
		local mid = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.54, 0.5),
			Size = UDim2.new(0.36, 0, 0, 26),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, card)
		Util.hlist(mid, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Center)
		for idx, b in cfg.Badges do
			makeStatusPill(mid, b.Text or "", b.Tone or "violet", {
				LayoutOrder = idx,
				Size = UDim2.fromOffset(math.max(76, #(b.Text or "") * 6.2 + 28), 24),
			})
		end
	end

	local actionLbl
	if cfg.ActionLabel then
		local bw = math.clamp(#cfg.ActionLabel * 6.5 + 28, 108, 178)
		local btn = create("TextButton", {
			Name = "ActionPill",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(bw, 32),
			BackgroundColor3 = C.cardGlass,
			AutoButtonColor = false,
			Text = cfg.ActionLabel,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, card)
		corner(btn, 10)
		local st = stroke(btn, C.borderFocus, 1, 0.35)
		actionLbl = btn
		btn.MouseEnter:Connect(function()
			tween(btn, T.Fast, { BackgroundColor3 = C.selected, TextColor3 = C.pureWhite })
			tween(st, T.Fast, { Transparency = 0.1 })
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, T.Fast, { BackgroundColor3 = C.cardGlass, TextColor3 = C.textSoft })
			tween(st, T.Fast, { Transparency = 0.35 })
		end)
		btn.MouseButton1Click:Connect(function()
			if type(cfg.OnAction) == "function" then
				task.spawn(cfg.OnAction, btn)
			end
		end)
	end

	local api = { Instance = card, TitleLabel = bTitleLbl, CaptionLabel = bCaptionLbl }
	function api:SetTitle(txt)
		bTitleLbl.Text = tostring(txt or "")
	end
	function api:SetCaption(txt)
		bCaptionLbl.Text = tostring(txt or "")
	end
	function api:SetActionLabel(txt)
		if actionLbl then
			actionLbl.Text = tostring(txt or "")
		end
	end
	return api
end

-- I. Flexible horizontal BentoRow helper — compose any mix of cards side by side
function Widgets.BentoRow(tab, cfg)
	cfg = cfg or {}
	local height = cfg.Height or 260
	local gap = cfg.Gap or 12
	local cols = cfg.Columns or {}
	local count = #cols
	if count == 0 then
		return {}
	end
	tab.sectionCounter += 1

	local row = create("Frame", {
		Name = cfg.Name or "BentoRow",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, tab.Scroller)

	local totalW = 0
	for _, c in cols do
		totalW += (c.Weight or 1)
	end
	if totalW <= 0 then
		totalW = count
	end

	local function wrapSlot(frame)
		local slot = { Frame = frame }
		function slot:AddHeroMetricCard(c)
			return Widgets.HeroMetricCard(tab, c, frame, { Name = "HeroMetricCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddTabbedTable(c)
			return Widgets.TabbedTable(tab, c, frame, { Name = "TabbedTable", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddCashflowCard(c)
			return Widgets.CashflowCard(tab, c, frame, { Name = "CashflowCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddAreaChartCard(c)
			return Widgets.AreaChartCard(tab, c, frame, { Name = "AreaChartCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddSegmentedDonutCard(c)
			return Widgets.SegmentedDonutCard(tab, c, frame, { Name = "SegmentedDonutCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddSpotlightCard(c)
			return Widgets.SpotlightCard(tab, c, frame, { Name = "SpotlightCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddTileDeckCard(c)
			return Widgets.TileDeckCard(tab, c, frame, { Name = "TileDeckCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddBannerCard(c)
			return Widgets.BannerCard(tab, c, frame, { Name = "BannerCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddTable(c)
			return Widgets.Table(tab, c, frame, { Name = "DataTable", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddQuickActions(c)
			return Widgets.QuickActions(tab, c, frame, { Name = "QuickActions", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddMiniChart(c)
			return Widgets.buildMiniChartCard(frame, c, { Name = "MiniChart", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddCardGrid(c)
			return Widgets.CardGrid(tab, c, frame, { Name = "CardGrid", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddSection(c)
			return tab:AddSection(c, frame, {
				Name = "Section",
				Size = UDim2.fromScale(1, 1),
				AutomaticSize = Enum.AutomaticSize.None,
			})
		end
		return slot
	end

	local totalGap = gap * (count - 1)
	local accScale = 0
	local handles = {}
	for i, colDef in cols do
		local wScale = (colDef.Weight or 1) / totalW
		local leftGapPx = (i - 1) * gap - accScale * totalGap
		local widthPx = -wScale * totalGap
		local holder = create("Frame", {
			Name = "Col_" .. i,
			Position = UDim2.new(accScale, math.floor(leftGapPx + 0.5), 0, 0),
			Size = UDim2.new(wScale, math.floor(widthPx + 0.5), 1, 0),
			BackgroundTransparency = 1,
		}, row)
		accScale += wScale

		local slot = wrapSlot(holder)
		if type(colDef.Build) == "function" then
			handles[i] = colDef.Build(slot, holder)
		else
			handles[i] = slot
		end
	end

	return handles, row
end

-- ============================================================================
-- EXISTING BACKWARDS-COMPATIBLE WIDGETS (upgraded to obsidian glass card style)
-- ============================================================================

-- 1. Top KPI Stat Row (unified 3-compartment bar + optional donut card, OR standalone cards)
-- Supports Chart = "blue" | "green" | "segments" | "donut" | nil
function Widgets.StatRow(tab, cards, height)
	cards = cards or {}
	local count = #cards
	if count == 0 then
		return {}
	end
	height = height or 172
	tab.sectionCounter += 1

	local row = create("Frame", {
		Name = "StatRow",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, tab.Scroller)

	local gap = 12
	local handles = {}
	local donutIdx = nil
	for i, cfg in cards do
		if cfg.Chart == "donut" then
			donutIdx = i
		end
	end

	local hasUnified = count >= 3 and donutIdx == count
	local leftCount = hasUnified and (count - 1) or count
	local leftContainer
	if hasUnified then
		leftContainer = Util.card(row, {
			Name = "UnifiedMetrics",
			Size = UDim2.new(0.71, -6, 1, 0),
		}, R.Card, C.border, "subtle")
	end

	for i, cfg in cards do
		local cell, cellOuter
		local isDonut = cfg.Chart == "donut"
		if hasUnified and not isDonut then
			local share = 1 / leftCount
			cell = create("Frame", {
				Name = "Stat_" .. i,
				Position = UDim2.fromScale((i - 1) * share, 0),
				Size = UDim2.fromScale(share, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, leftContainer)
			cellOuter = cell
			if i > 1 then
				create("Frame", {
					Name = "Sep",
					Position = UDim2.new(0, 0, 0, 18),
					Size = UDim2.new(0, 1, 1, -36),
					BackgroundColor3 = C.borderSubtle,
					BorderSizePixel = 0,
					ZIndex = 2,
				}, cell)
			end
		elseif hasUnified and isDonut then
			cellOuter = Util.card(row, {
				Name = "Stat_" .. i,
				Position = UDim2.new(0.71, 6, 0, 0),
				Size = UDim2.new(0.29, -6, 1, 0),
			}, R.Card, C.border, cfg.Glow or "subtle")
			cell = create("Frame", {
				Name = "Inner",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, cellOuter)
		else
			local share = 1 / count
			cellOuter = Util.card(row, {
				Name = "Stat_" .. i,
				Position = UDim2.new((i - 1) * share, i > 1 and (gap * 0.5) or 0, 0, 0),
				Size = UDim2.new(share, -(gap * (count - 1) / count), 1, 0),
			}, R.Card, C.border, cfg.Glow or "subtle")
			cell = create("Frame", {
				Name = "Inner",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, cellOuter)
		end

		padding(cell, 16, 16, 16, 16)

		local hdr = create("Frame", {
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, cell)
		makeHeaderIcon(hdr, cfg.Icon or "analytics", cfg.IconColor or C.textSoft)
		local titleLbl = label({
			Position = UDim2.fromOffset(32, 0),
			Size = UDim2.new(1, -32, 1, 0),
			Text = cfg.Title or "Metric",
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, hdr)

		local handle = { Instance = cellOuter, TitleLabel = titleLbl }

		if isDonut then
			local donut = Charts.Donut(cell, 74, 10, UDim2.fromOffset(0, 31))
			local segs = cfg.Segments or {
				{ ratio = 55, color = C.accentLight },
				{ ratio = 30, color = C.accent },
				{ ratio = 15, color = C.green },
			}
			donut:SetData(tostring(cfg.Value or "0%"), segs)
			handle.Chart = donut

			if type(cfg.Legend) == "table" then
				local leg = create("Frame", {
					Position = UDim2.fromOffset(86, 37),
					Size = UDim2.new(1, -86, 0, 64),
					BackgroundTransparency = 1,
					ZIndex = 3,
				}, cell)
				Util.list(leg, 8)
				for idx, item in cfg.Legend do
					local lrow = create("Frame", {
						LayoutOrder = idx,
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundTransparency = 1,
					}, leg)
					local dot = create("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromScale(0, 0.5),
						Size = UDim2.fromOffset(6, 6),
						BackgroundColor3 = item.Color or resolveTone(item.Tone),
						BorderSizePixel = 0,
					}, lrow)
					corner(dot, R.Pill)
					label({
						Position = UDim2.fromOffset(12, 0),
						Size = UDim2.new(1, -12, 1, 0),
						Text = tostring(item.Text or ""),
						TextSize = 10,
						Font = F.Regular,
						TextColor3 = C.textSoft,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}, lrow)
				end
			end

			if cfg.BannerTitle or cfg.Subtitle then
				local banner = create("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundColor3 = C.cardSecondary,
					BorderSizePixel = 0,
					ZIndex = 3,
				}, cell)
				corner(banner, 8)
				stroke(banner, C.borderSubtle, 1)
				local bDot = create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 8, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					BackgroundColor3 = C.greenPillBg,
					BorderSizePixel = 0,
				}, banner)
				corner(bDot, R.Pill)
				Icons.create(bDot, "check", 7, C.green)
				local bLbl = label({
					Position = UDim2.fromOffset(26, 0),
					Size = UDim2.new(1, -32, 1, 0),
					Text = cfg.BannerTitle or cfg.Subtitle or "",
					TextSize = 10,
					Font = F.Medium,
					TextColor3 = C.textSoft,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, banner)
				function handle:SetSubtitle(txt)
					bLbl.Text = tostring(txt or "")
				end
			end

			function handle:SetData(centerText, newSegs)
				donut:SetData(tostring(centerText or ""), newSegs or segs)
			end
			function handle:SetValue(val)
				donut:SetData(tostring(val or ""), segs)
			end
		elseif cfg.Chart == "segments" then
			if cfg.Value then
				label({
					Position = UDim2.fromOffset(0, 36),
					Size = UDim2.new(1, 0, 0, 26),
					RichText = true,
					Text = cfg.Suffix
							and string.format('%s<font color="#7A7A7A" size="12"> %s</font>', Util.escape(cfg.Value), Util.escape(cfg.Suffix))
						or Util.escape(cfg.Value),
					TextSize = 20,
					Font = F.Bold,
					TextColor3 = C.text,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, cell)
			end
			local metrics = cfg.Metrics or {}
			local mRow = create("Frame", {
				Position = UDim2.new(0, 0, 1, -66),
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundTransparency = 1,
				ZIndex = 3,
			}, cell)
			local mCount = math.max(1, #metrics)
			local mLabels = {}
			for mi, m in metrics do
				local col = create("Frame", {
					Position = UDim2.fromScale((mi - 1) / mCount, 0),
					Size = UDim2.fromScale(1 / mCount, 1),
					BackgroundTransparency = 1,
				}, mRow)
				label({
					Size = UDim2.new(1, -4, 0, 13),
					Text = string.upper(tostring(m.Label or "")),
					TextSize = 8,
					Font = F.Medium,
					TextColor3 = C.secondary,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, col)
				local vl = label({
					Position = UDim2.fromOffset(0, 14),
					Size = UDim2.new(1, -6, 0, 20),
					RichText = true,
					Text = m.Unit and string.format('%s<font color="#8A8A8A" size="8"> %s</font>', Util.escape(m.Value), Util.escape(m.Unit))
						or Util.escape(m.Value or ""),
					TextSize = 11,
					Font = F.Bold,
					TextColor3 = C.text,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, col)
				mLabels[mi] = vl
			end
			local segBar = Charts.SegmentedBar(cell, UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 1, -18))
			if cfg.Weights then
				segBar:SetWeights(cfg.Weights)
			end
			handle.Chart = segBar
			function handle:SetWeights(w)
				segBar:SetWeights(w)
			end
			function handle:SetMetric(index, value, unit)
				local lbl = mLabels[index]
				if lbl then
					lbl.Text = unit and string.format('%s<font color="#8A8A8A" size="8"> %s</font>', Util.escape(value), Util.escape(unit))
						or Util.escape(value)
				end
			end
		else
			local topY = 44
			if cfg.Caption then
				local cap = label({
					Position = UDim2.fromOffset(0, 36),
					Size = UDim2.new(1, 0, 0, 14),
					Text = tostring(cfg.Caption),
					TextSize = 10,
					Font = F.Regular,
					TextColor3 = C.secondary,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, cell)
				handle.CaptionLabel = cap
				topY = 54
			end

			local function formatVal(v, suf)
				if suf and suf ~= "" then
					return string.format('%s<font color="#6E6E6E" size="14">%s</font>', Util.escape(v), Util.escape(suf))
				end
				return Util.escape(v or "")
			end

			local valLbl = label({
				Position = UDim2.fromOffset(0, topY),
				Size = UDim2.new(1, 0, 0, 32),
				RichText = true,
				Text = formatVal(cfg.Value or "0", cfg.Suffix),
				TextSize = 26,
				Font = F.Bold,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
			}, cell)
			handle.ValueLabel = valLbl

			local subLbl = label({
				Position = UDim2.fromOffset(0, topY + 32),
				Size = UDim2.new(1, 0, 0, 15),
				Text = cfg.Subtitle or "",
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Visible = cfg.Subtitle ~= nil and cfg.Subtitle ~= "",
				ZIndex = 3,
			}, cell)
			handle.SubtitleLabel = subLbl

			if cfg.Chart == "blue" or cfg.Chart == "accent" or cfg.Chart == "violet" then
				local bar = Charts.BlueBar(cell, UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 1, -20))
				bar:SetRatio(cfg.Ratio or 0.65, false)
				handle.Chart = bar
				function handle:SetRatio(r, anim)
					bar:SetRatio(r, anim)
				end
			elseif cfg.Chart == "green" then
				if type(cfg.Tiers) == "table" and #cfg.Tiers > 0 then
					local tRow = create("Frame", {
						Position = UDim2.new(0, 0, 1, -38),
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundTransparency = 1,
						ZIndex = 3,
					}, cell)
					local tc = #cfg.Tiers
					for ti, tname in cfg.Tiers do
						label({
							Position = UDim2.fromScale((ti - 1) / tc, 0),
							Size = UDim2.fromScale(1 / tc, 1),
							Text = tostring(tname),
							TextSize = 9,
							Font = F.Regular,
							TextColor3 = ti == (cfg.ActiveTier or tc) and C.textSoft or C.muted,
							TextXAlignment = ti == 1 and Enum.TextXAlignment.Left
								or (ti == tc and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
						}, tRow)
					end
				end
				local bar = Charts.GreenProgress(cell, UDim2.new(1, 0, 0, 22), UDim2.new(0, 0, 1, -22))
				bar:SetRatio(cfg.Ratio or 0.72, false)
				handle.Chart = bar
				function handle:SetRatio(r, anim)
					bar:SetRatio(r, anim)
				end
			end

			function handle:SetValue(v, suf)
				valLbl.Text = formatVal(v, suf ~= nil and suf or cfg.Suffix)
			end
			function handle:SetSubtitle(txt)
				subLbl.Text = tostring(txt or "")
				subLbl.Visible = subLbl.Text ~= ""
			end
		end

		handles[i] = handle
	end

	return handles
end

-- 2. Mini chart card & row
function Widgets.buildMiniChartCard(parent, cfg, props)
	local card = Util.card(parent, props or {}, R.Card, C.border, cfg.Glow or "subtle")
	local body = create("Frame", {
		Name = "Inner",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, card)
	padding(body, 14, 16, 12, 16)

	label({
		Size = UDim2.new(1, -34, 0, 16),
		Text = cfg.Title or "Activity",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, body)

	if cfg.Icon then
		local badge = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Color3.fromHex("#1A1A1A"),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, body)
		corner(badge, 8)
		stroke(badge, Color3.fromHex("#2B2B2B"), 1)
		Icons.create(badge, cfg.Icon, 12, C.textSoft)
	end

	local valLbl = label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, -34, 0, 22),
		Text = tostring(cfg.Value or ""),
		TextSize = 18,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, body)

	local subLbl = label({
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 12),
		Text = tostring(cfg.Subtitle or ""),
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#6E6E6E"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, body)

	-- Faint reference hairline behind mini plot
	create("Frame", {
		Name = "GuideLine",
		Position = UDim2.new(0, 0, 1, -24),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#1A1A1A"),
		BorderSizePixel = 0,
		ZIndex = 1,
	}, body)

	local chart
	if cfg.Kind == "bars" then
		chart = Charts.SteppedBars(body, UDim2.new(1, 0, 0, 48), UDim2.new(0, 0, 1, -48))
		chart:SetValues(cfg.Values or { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 })
	elseif cfg.Kind == "area" then
		chart = Charts.AreaLine(body, UDim2.new(1, 0, 0, 50), UDim2.new(0, 0, 1, -50))
		chart:SetValues(cfg.Values or { 12, 18, 15, 24, 32, 28, 40, 36, 48, 42, 34, 44 })
	else
		chart = Charts.WaveLines(body, UDim2.new(1, 0, 0, 48), UDim2.new(0, 0, 1, -48))
		chart:SetSeries(cfg.Series or {
			{ freq = 2.0, phase = 0.2, amp = 0.72, color = C.pureWhite, thickness = 1.6, transparency = 0.10 },
			{ freq = 2.0, phase = 0.55, amp = 0.68, color = C.accentLight, thickness = 1.4, transparency = 0.18 },
			{ freq = 1.7, phase = 2.1, amp = 0.56, color = Color3.fromHex("#4A4A4A"), thickness = 1.2, transparency = 0.35 },
		})
	end

	local api = { Instance = card, Chart = chart }
	function api:SetValue(v)
		valLbl.Text = tostring(v or "")
	end
	function api:SetSubtitle(s)
		subLbl.Text = tostring(s or "")
	end
	function api:SetValues(vals)
		if chart.SetValues then
			chart:SetValues(vals)
		end
	end
	function api:SetSeries(ser)
		if chart.SetSeries then
			chart:SetSeries(ser)
		end
	end
	return api
end

function Widgets.ChartRow(tab, cards, height)
	cards = cards or {}
	local count = math.max(1, #cards)
	height = height or 132
	tab.sectionCounter += 1

	local row = create("Frame", {
		Name = "ChartRow",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, tab.Scroller)

	local gap = 12
	local handles = {}
	for i, cfg in cards do
		local share = 1 / count
		handles[i] = Widgets.buildMiniChartCard(row, cfg, {
			Name = "Chart_" .. i,
			Position = UDim2.new((i - 1) * share, i > 1 and (gap * 0.5) or 0, 0, 0),
			Size = UDim2.new(share, -(gap * (count - 1) / count), 1, 0),
		})
	end
	return handles
end

-- 3. Quick Actions 2-column hairline-divided card
function Widgets.QuickActions(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local actions = cfg.Actions or {}
	local rowsCount = math.max(1, math.ceil(#actions / 2))
	local cardHeight = 46 + rowsCount * 38

	local qaCard = mountCardRoot(tab, "QuickActions", cardHeight, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(qaCard, 14, 16, 12, 16)
	label({
		Size = UDim2.new(1, 0, 0, 20),
		Text = cfg.Title or "Quick Actions",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
		ZIndex = 3,
	}, qaCard)

	for r = 1, rowsCount - 1 do
		create("Frame", {
			Position = UDim2.fromOffset(0, 26 + r * 38 - 3),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = C.borderSubtle,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, qaCard)
	end
	if #actions >= 2 then
		create("Frame", {
			Position = UDim2.new(0.5, 0, 0, 28),
			Size = UDim2.new(0, 1, 0, rowsCount * 38 - 10),
			BackgroundColor3 = C.borderSubtle,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, qaCard)
	end

	for idx, def in actions do
		local col = (idx - 1) % 2
		local r = math.floor((idx - 1) / 2)
		local qBtn = create("TextButton", {
			Name = "QA_" .. idx,
			Position = UDim2.new(col * 0.5, col == 1 and 8 or 0, 0, 26 + r * 38),
			Size = UDim2.new(0.5, -8, 0, 32),
			BackgroundColor3 = C.cardSecondary,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 4,
		}, qaCard)
		corner(qBtn, 8)

		local ic = Icons.create(qBtn, def.Icon or "plus", 13, C.textSoft, UDim2.new(0, 12, 0.5, 0), 5)
		label({
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, def.Hint and -72 or -32, 1, 0),
			Text = tostring(def.Name or "Action"),
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		}, qBtn)
		if def.Hint then
			label({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 0),
				Size = UDim2.fromOffset(36, 32),
				Text = tostring(def.Hint),
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 5,
			}, qBtn)
		end

		qBtn.MouseEnter:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 0 })
			ic.setColor(C.accentLight, T.Fast)
		end)
		qBtn.MouseLeave:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 1 })
			ic.setColor(C.textSoft, T.Fast)
		end)
		qBtn.MouseButton1Click:Connect(function()
			if type(def.Callback) == "function" then
				task.spawn(def.Callback)
			end
		end)
	end

	return { Instance = qaCard }
end

-- 4. Dark rounded data Table with colored avatar badges & dot-prefixed status pills
function Widgets.Table(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local columns = cfg.Columns or { "Name", "Info", "Status" }
	local rowsData = cfg.Rows or {}

	local card = mountCardRoot(
		tab,
		"DataTable",
		math.max(170, 86 + #rowsData * 46),
		parentOverride,
		propsOverride,
		R.Card,
		cfg.Glow,
		C.border
	)
	padding(card, 16, 18, 12, 18)

	label({
		Size = UDim2.new(1, -28, 0, 20),
		Text = cfg.Title or "Records",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
		ZIndex = 3,
	}, card)

	local colCount = math.max(1, #columns)
	local colWidths = {}
	if colCount == 1 then
		colWidths = { 1 }
	elseif colCount == 2 then
		colWidths = { 0.68, 0.32 }
	elseif colCount == 3 then
		colWidths = { 0.48, 0.28, 0.24 }
	elseif colCount == 4 then
		colWidths = { 0.38, 0.22, 0.20, 0.20 }
	else
		local first = 0.34
		local rem = (1 - first) / (colCount - 1)
		colWidths[1] = first
		for i = 2, colCount do
			colWidths[i] = rem
		end
	end

	local colOffsets = {}
	local acc = 0
	for i = 1, colCount do
		colOffsets[i] = acc
		acc += colWidths[i]
	end

	local hdr = create("Frame", {
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, card)
	for i, colName in columns do
		label({
			Position = UDim2.fromScale(colOffsets[i], 0),
			Size = UDim2.fromScale(colWidths[i], 1),
			Text = tostring(colName),
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = i == colCount and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
		}, hdr)
	end

	local body = create("ScrollingFrame", {
		Name = "Rows",
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 1, -56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ZIndex = 3,
	}, card)
	Util.list(body, 0)

	local api = { Instance = card, Body = body }

	function api:SetRows(listRows)
		rowsData = listRows or {}
		Util.clearChildren(body, true)
		for idx, rowItem in rowsData do
			local rBtn = create("TextButton", {
				Name = "Row_" .. idx,
				LayoutOrder = idx,
				Size = UDim2.new(1, 0, 0, 46),
				BackgroundColor3 = C.hover,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, body)
			corner(rBtn, 10)

			if idx < #rowsData then
				create("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = C.borderSubtle,
					BorderSizePixel = 0,
				}, rBtn)
			end

			local toneFg, toneBg = resolveTone(rowItem.Tone or rowItem.StatusTone)
			local badgeText = rowItem.Badge or string.upper(string.sub(tostring(rowItem.Title or "?"), 1, 2))
			local avatar = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 4, 0.5, 0),
				Size = UDim2.fromOffset(28, 28),
				BackgroundColor3 = toneBg,
				BorderSizePixel = 0,
			}, rBtn)
			corner(avatar, R.Pill)
			stroke(avatar, toneFg, 1, 0.55)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = badgeText,
				TextSize = 10,
				Font = F.Bold,
				TextColor3 = toneFg,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, avatar)

			label({
				Position = UDim2.new(0, 40, 0, rowItem.Subtitle and 8 or 15),
				Size = UDim2.new(colWidths[1], -46, 0, 15),
				Text = tostring(rowItem.Title or ""),
				TextSize = 11,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, rBtn)
			if rowItem.Subtitle then
				label({
					Position = UDim2.new(0, 40, 0, 24),
					Size = UDim2.new(colWidths[1], -46, 0, 13),
					Text = tostring(rowItem.Subtitle),
					TextSize = 9,
					Font = F.Regular,
					TextColor3 = C.muted,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, rBtn)
			end

			local values = rowItem.Values or {}
			for ci = 2, colCount - 1 do
				label({
					Position = UDim2.fromScale(colOffsets[ci], 0),
					Size = UDim2.new(colWidths[ci], -6, 1, 0),
					Text = tostring(values[ci - 1] or ""),
					TextSize = 11,
					Font = F.Regular,
					TextColor3 = C.textSoft,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, rBtn)
			end

			if colCount >= 2 and rowItem.Status then
				makeStatusPill(rBtn, rowItem.Status, rowItem.StatusTone or rowItem.Tone, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(colOffsets[colCount] + colWidths[colCount] * 0.5, 0, 0.5, 0),
					Size = UDim2.fromOffset(78, 22),
				})
			end

			rBtn.MouseEnter:Connect(function()
				tween(rBtn, T.Fast, { BackgroundTransparency = 0 })
			end)
			rBtn.MouseLeave:Connect(function()
				tween(rBtn, T.Fast, { BackgroundTransparency = 1 })
			end)
			rBtn.MouseButton1Click:Connect(function()
				if type(rowItem.Callback) == "function" then
					task.spawn(rowItem.Callback, rowItem)
				elseif type(cfg.OnRowClick) == "function" then
					task.spawn(cfg.OnRowClick, rowItem)
				end
			end)
		end
	end

	function api:AddRow(rowItem)
		table.insert(rowsData, rowItem)
		api:SetRows(rowsData)
	end

	api:SetRows(rowsData)
	return api
end

-- 5. Combined 2-column dashboard middle band (Left: 2 mini charts + QuickActions | Right: Table)
function Widgets.DashboardGrid(tab, cfg)
	cfg = cfg or {}
	local height = cfg.Height or 268
	tab.sectionCounter += 1

	local band = create("Frame", {
		Name = "DashboardGrid",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, tab.Scroller)

	local leftW = 0.40
	local chartH = 122
	local gap = 12
	local chartHandles = {}
	local chartsCfg = cfg.Charts or {}
	if #chartsCfg == 1 then
		chartHandles[1] = Widgets.buildMiniChartCard(band, chartsCfg[1], {
			Name = "MiniChart_1",
			Size = UDim2.new(leftW, -6, 0, chartH),
		})
	elseif #chartsCfg >= 2 then
		local leftHolder = create("Frame", {
			Size = UDim2.new(leftW, -6, 0, chartH),
			BackgroundTransparency = 1,
		}, band)
		chartHandles[1] = Widgets.buildMiniChartCard(leftHolder, chartsCfg[1], {
			Name = "MiniChart_1",
			Size = UDim2.new(0.5, -6, 1, 0),
		})
		chartHandles[2] = Widgets.buildMiniChartCard(leftHolder, chartsCfg[2], {
			Name = "MiniChart_2",
			Position = UDim2.new(0.5, 6, 0, 0),
			Size = UDim2.new(0.5, -6, 1, 0),
		})
	end

	local qaHandle = Widgets.QuickActions(tab, cfg.QuickActions or {}, band, {
		Name = "QuickActions",
		Position = UDim2.fromOffset(0, chartH + gap),
		Size = UDim2.new(leftW, -6, 1, -(chartH + gap)),
	})

	local tableHandle = Widgets.Table(tab, cfg.Table or {}, band, {
		Name = "DataTable",
		Position = UDim2.new(leftW, 6, 0, 0),
		Size = UDim2.new(1 - leftW, -6, 1, 0),
	})

	return {
		Instance = band,
		Charts = chartHandles,
		QuickActions = qaHandle,
		Table = tableHandle,
	}
end

-- 6. Bottom wide horizontal Card Strip with prev/next arrows & optional action button
function Widgets.CardStrip(tab, cfg)
	cfg = cfg or {}
	tab.sectionCounter += 1

	local outerPanel = Util.card(tab.Scroller, {
		Name = "CardStrip",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, cfg.Footer and 172 or 150),
	}, R.Card, C.border, cfg.Glow or "subtle")
	local panel = create("Frame", {
		Name = "Inner",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, outerPanel)
	padding(panel, 16, 18, 12, 18)

	local top = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, panel)
	label({
		Size = UDim2.new(0.55, 0, 1, 0),
		Text = cfg.Title or "Items",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, top)

	local rightBar = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0.45, 0, 0, 28),
		BackgroundTransparency = 1,
	}, top)
	Util.hlist(rightBar, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local function navArrow(key, order, fn)
		local b = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, rightBar)
		corner(b, R.Pill)
		stroke(b, C.border, 1)
		Icons.create(b, key, 11, C.textSoft)
		b.MouseEnter:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = C.cardHover })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = C.cardSecondary })
		end)
		b.MouseButton1Click:Connect(fn)
	end

	local dock = create("Frame", {
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 82),
		BackgroundColor3 = C.sidebarSecondary,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, panel)
	corner(dock, 14)
	stroke(dock, C.borderSubtle, 1)

	local scroller = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ElasticBehavior = Enum.ElasticBehavior.Never,
	}, dock)
	padding(scroller, 9, 10, 9, 10)
	Util.hlist(scroller, 10, Enum.VerticalAlignment.Center)

	navArrow("chevleft", 1, function()
		tween(scroller, T.Slow, { CanvasPosition = Vector2.new(math.max(0, scroller.CanvasPosition.X - 216), 0) })
	end)
	navArrow("chevright", 2, function()
		tween(scroller, T.Slow, { CanvasPosition = Vector2.new(scroller.CanvasPosition.X + 216, 0) })
	end)

	if cfg.ActionLabel then
		local aBtn = create("TextButton", {
			LayoutOrder = 3,
			Size = UDim2.fromOffset(math.max(96, #cfg.ActionLabel * 6.8 + 34), 28),
			BackgroundColor3 = Color3.fromHex("#EFEFEF"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, rightBar)
		corner(aBtn, R.Pill)
		label({
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Text = cfg.ActionLabel,
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#090909"),
		}, aBtn)
		Icons.create(aBtn, "plus", 10, Color3.fromHex("#090909"), UDim2.new(1, -14, 0.5, 0))
		aBtn.MouseEnter:Connect(function()
			tween(aBtn, T.Fast, { BackgroundColor3 = C.pureWhite })
		end)
		aBtn.MouseLeave:Connect(function()
			tween(aBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#EFEFEF") })
		end)
		aBtn.MouseButton1Click:Connect(function()
			if type(cfg.OnAction) == "function" then
				task.spawn(cfg.OnAction)
			end
		end)
	end

	if type(cfg.Footer) == "table" and #cfg.Footer > 0 then
		local foot = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, panel)
		local fc = #cfg.Footer
		for i, txt in cfg.Footer do
			label({
				Position = UDim2.fromScale((i - 1) / fc, 0),
				Size = UDim2.fromScale(1 / fc, 1),
				Text = tostring(txt),
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = i == 1 and Enum.TextXAlignment.Left
					or (i == fc and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
			}, foot)
		end
	end

	local api = { Instance = outerPanel, Scroller = scroller }

	function api:SetItems(items)
		Util.clearChildren(scroller, true)
		for idx, it in (items or {}) do
			local fg, bg = resolveTone(it.Tone or "violet")
			local card = create("TextButton", {
				Name = "Item_" .. idx,
				LayoutOrder = idx,
				Size = UDim2.fromOffset(206, 62),
				BackgroundColor3 = C.card,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, scroller)
			corner(card, R.SubCard)
			local st = stroke(card, C.border, 1)

			local icTile = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(32, 32),
				BackgroundColor3 = bg,
				BorderSizePixel = 0,
			}, card)
			corner(icTile, 9)
			stroke(icTile, fg, 1, 0.5)
			Icons.create(icTile, it.Icon or "star", 15, fg)

			label({
				Position = UDim2.fromOffset(52, 14),
				Size = UDim2.new(1, -84, 0, 16),
				Text = tostring(it.Title or "Item"),
				TextSize = 11,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, card)
			label({
				Position = UDim2.fromOffset(52, 31),
				Size = UDim2.new(1, -84, 0, 13),
				Text = tostring(it.Subtitle or ""),
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = it.Active and C.green or C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, card)

			local ind = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = it.Active and C.green or C.cardSecondary,
				BorderSizePixel = 0,
			}, card)
			corner(ind, R.Pill)
			if it.Active then
				Icons.create(ind, "check", 10, C.black)
			else
				stroke(ind, C.border, 1)
				Icons.create(ind, "check", 9, C.muted)
			end

			card.ClipsDescendants = true
			local icScale = create("UIScale", { Scale = 1 }, icTile)
			card.MouseEnter:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.cardHover })
				tween(st, T.Fast, { Color = C.borderFocus })
				tween(icScale, T.Bounce or T.Fast, { Scale = 1.07 })
			end)
			card.MouseLeave:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.card })
				tween(st, T.Fast, { Color = C.border })
				tween(icScale, T.Fast, { Scale = 1 })
			end)
			card.MouseButton1Click:Connect(function()
				Util.ripple(card, fg, 0.88, 0.36)
				Util.pop(ind, 1.2)
				if type(it.Callback) == "function" then
					task.spawn(it.Callback, it)
				end
			end)
		end
	end

	api:SetItems(cfg.Items)
	return api
end

-- Responsive filterable bento CardGrid (ideal for Item Shops, HUD Modules, Presets, Catalogs)
function Widgets.CardGrid(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local cols = math.clamp(tonumber(cfg.Columns) or 3, 1, 4)
	local gap = cfg.Gap or 10
	local cardH = cfg.CardHeight or 146
	local filters = cfg.Filters or cfg.Tabs or {}
	local activeFilter = cfg.DefaultFilter or filters[1] or "All"
	local allItems = cfg.Items or {}

	local targetParent = parentOverride or tab.Scroller
	if not parentOverride then
		tab.sectionCounter += 1
	end

	local rootProps = {
		Name = cfg.Name or "CardGrid",
		LayoutOrder = parentOverride and 0 or tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		ClipsDescendants = true,
	}
	if propsOverride then
		for k, v in propsOverride do
			rootProps[k] = v
		end
	end

	local panel = Util.card(targetParent, rootProps, R.Card, C.border, cfg.Glow or "subtle")

	local inner = create("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, panel)
	Util.list(inner, 0)

	local filterBtns = {}
	local countLbl
	local renderGrid

	if cfg.Title or #filters > 0 then
		local subText = cfg.Subtitle
		local hasSub = subText ~= nil and subText ~= ""
		local hdrH = hasSub and 56 or 48
		local hdr = create("Frame", {
			Name = "Header",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, hdrH),
			BackgroundColor3 = Color3.fromHex("#131313"),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, inner)
		padding(hdr, 0, 16, 0, 16)

		local textX = 0
		if cfg.Icon then
			local icBox = create("Frame", {
				Name = "IconTile",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(28, 28),
				BackgroundColor3 = Color3.fromHex("#1D1D1D"),
				BorderSizePixel = 0,
				ZIndex = 4,
			}, hdr)
			corner(icBox, 8)
			stroke(icBox, Color3.fromHex("#303030"), 1, 0.12)
			Icons.create(icBox, cfg.Icon, 13, C.text, UDim2.fromScale(0.5, 0.5), 5)
			textX = 38
		end

		if cfg.Title then
			label({
				Name = "Title",
				Position = UDim2.new(0, textX, 0, hasSub and 11 or 0),
				Size = UDim2.new(0.46, -textX, hasSub and 0 or 1, hasSub and 18 or 0),
				Text = tostring(cfg.Title),
				TextSize = 13,
				Font = F.Bold,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 4,
			}, hdr)
			if hasSub then
				label({
					Name = "Subtitle",
					Position = UDim2.new(0, textX, 0, 30),
					Size = UDim2.new(0.46, -textX, 0, 14),
					Text = tostring(subText),
					TextSize = 10,
					Font = F.Regular,
					TextColor3 = Color3.fromHex("#7D7D7D"),
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 4,
				}, hdr)
			end
		end

		-- Right filter pills & counter chip
		local rightBar = create("Frame", {
			Name = "FilterBar",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.new(0.54, 0, 0, 28),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, hdr)
		Util.hlist(rightBar, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

		if #filters > 0 then
			local dockW = 4
			for i, fName in filters do
				dockW += math.max(38, #tostring(fName) * 6.5 + 16) + (i > 1 and 2 or 0)
			end
			local pillDock = create("Frame", {
				Name = "FilterDock",
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dockW, 26),
				BackgroundColor3 = Color3.fromHex("#0D0D0D"),
				BorderSizePixel = 0,
				ZIndex = 4,
			}, rightBar)
			corner(pillDock, 9)
			stroke(pillDock, Color3.fromHex("#242424"), 1)
			padding(pillDock, 2, 2, 2, 2)
			Util.hlist(pillDock, 2, Enum.VerticalAlignment.Center)

			for i, fName in filters do
				local str = tostring(fName)
				local bw = math.max(38, #str * 6.5 + 16)
				local fb = create("TextButton", {
					Name = "Filter_" .. str,
					LayoutOrder = i,
					Size = UDim2.fromOffset(bw, 22),
					BackgroundColor3 = Color3.fromHex("#222222"),
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					Text = str,
					TextSize = 10,
					Font = F.Medium,
					TextColor3 = C.secondary,
					TextXAlignment = Enum.TextXAlignment.Center,
					BorderSizePixel = 0,
					ZIndex = 5,
				}, pillDock)
				corner(fb, 7)
				local fStroke = stroke(fb, Color3.fromHex("#363636"), 1, 1)
				filterBtns[str] = { btn = fb, stroke = fStroke }

				fb.MouseEnter:Connect(function()
					if activeFilter ~= str then
						tween(fb, T.Fast, { TextColor3 = C.text })
					end
				end)
				fb.MouseLeave:Connect(function()
					if activeFilter ~= str then
						tween(fb, T.Fast, { TextColor3 = C.secondary })
					end
				end)
				fb.MouseButton1Click:Connect(function()
					if activeFilter == str then
						return
					end
					activeFilter = str
					Util.pop(fb, 1.08)
					renderGrid(true)
					if type(cfg.OnFilterChange) == "function" then
						task.spawn(cfg.OnFilterChange, str)
					end
				end)
			end
		end

		if cfg.ShowCount ~= false then
			local cPill = create("Frame", {
				Name = "CountChip",
				LayoutOrder = 2,
				Size = UDim2.fromOffset(30, 22),
				BackgroundColor3 = Color3.fromHex("#1B1B1B"),
				BorderSizePixel = 0,
				ZIndex = 4,
			}, rightBar)
			corner(cPill, R.Pill)
			stroke(cPill, Color3.fromHex("#2E2E2E"), 1)
			countLbl = label({
				Size = UDim2.fromScale(1, 1),
				Text = "0",
				TextSize = 9,
				Font = F.Mono,
				TextColor3 = C.textSoft,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
			}, cPill)
		end

		create("Frame", {
			Name = "HeaderDivider",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Color3.fromHex("#1F1F1F"),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, inner)
	end

	local body = create("Frame", {
		Name = "GridBody",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, inner)
	padding(body, 12, 12, 12, 12)
	Util.list(body, gap)

	local function resolveCardAccent(tone)
		if tone == "aurora" then
			return Color3.fromHex("#F09CD8"), Color3.fromHex("#251624"), Color3.fromHex("#8B5CF6"), true
		elseif tone == "green" or tone == "emerald" or tone == "success" then
			return C.green, C.greenPillBg, C.green, false
		elseif tone == "blue" or tone == "info" then
			return C.blue, C.bluePillBg, C.blue, false
		elseif tone == "yellow" or tone == "amber" or tone == "warning" then
			return C.yellow, C.yellowPillBg, C.amber, false
		elseif tone == "red" or tone == "danger" then
			return C.red, C.redPillBg, C.red, false
		elseif tone == "neutral" then
			return Color3.fromHex("#DCDCDC"), Color3.fromHex("#222222"), Color3.fromHex("#666666"), false
		end
		return C.accentLight, C.accentPillBg, C.accent, false
	end

	local cardHandles = {}

	local function updateFilterStyles(animate)
		local info = animate and T.Fast or nil
		for name, fb in filterBtns do
			local on = name == activeFilter
			tween(fb.btn, info, {
				BackgroundTransparency = on and 0 or 1,
				TextColor3 = on and C.pureWhite or C.secondary,
			})
			tween(fb.stroke, info, {
				Transparency = on and 0.25 or 1,
			})
		end
	end

	renderGrid = function(animate)
		Util.clearChildren(body, true)
		cardHandles = {}
		updateFilterStyles(animate)

		local filtered = {}
		for _, it in allItems do
			if #filters == 0 or activeFilter == "All" or tostring(it.Category or "") == activeFilter then
				table.insert(filtered, it)
			end
		end

		if countLbl then
			countLbl.Text = tostring(#filtered)
			if animate and countLbl.Parent then
				Util.pop(countLbl.Parent, 1.18)
			end
		end

		if #filtered == 0 then
			local empty = create("Frame", {
				Name = "Empty",
				Size = UDim2.new(1, 0, 0, 74),
				BackgroundColor3 = Color3.fromHex("#131313"),
				BorderSizePixel = 0,
			}, body)
			corner(empty, 11)
			stroke(empty, Color3.fromHex("#222222"), 1)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = "No items in " .. tostring(activeFilter),
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, empty)
			return
		end

		local totalGap = gap * (cols - 1)
		local wScale = 1 / cols
		local widthOffset = math.floor(-wScale * totalGap + 0.5)
		local rowCount = math.ceil(#filtered / cols)

		local idx = 0
		for r = 1, rowCount do
			local rowFrame = create("Frame", {
				Name = "Row_" .. r,
				LayoutOrder = r,
				Size = UDim2.new(1, 0, 0, cardH),
				BackgroundTransparency = 1,
			}, body)

			for c = 1, cols do
				idx += 1
				local it = filtered[idx]
				if not it then
					break
				end

				local leftPx = math.floor(((c - 1) * gap - ((c - 1) * wScale) * totalGap) + 0.5)
				local fg, bg, washCol, isAurora = resolveCardAccent(it.Tone or "violet")
				local isActive = it.Active == true

				local tile = create("Frame", {
					Name = "Card_" .. tostring(it.Id or idx),
					Position = UDim2.new((c - 1) * wScale, leftPx, 0, 0),
					Size = UDim2.new(wScale, widthOffset, 1, 0),
					BackgroundColor3 = Color3.fromHex("#141414"),
					BorderSizePixel = 0,
					ClipsDescendants = true,
				}, rowFrame)
				corner(tile, 13)
				local tileStroke = stroke(tile, isActive and fg or Color3.fromHex("#252525"), 1, isActive and 0.45 or 0)
				local tileScale = create("UIScale", { Scale = 1 }, tile)

				-- Seamless atmospheric top gradient wash (pure vertical fade to zero — no hard edge)
				local wash = create("Frame", {
					Name = "ToneWash",
					Size = UDim2.fromScale(1, 0.78),
					BackgroundColor3 = C.pureWhite,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					ZIndex = 1,
				}, tile)
				if isAurora then
					create("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromHex("#E8A7C8")),
							ColorSequenceKeypoint.new(0.45, Color3.fromHex("#A845A8")),
							ColorSequenceKeypoint.new(1, Color3.fromHex("#141414")),
						}),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.78),
							NumberSequenceKeypoint.new(0.48, 0.91),
							NumberSequenceKeypoint.new(0.88, 0.99),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}, wash)
				else
					create("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, washCol),
							ColorSequenceKeypoint.new(0.65, washCol),
							ColorSequenceKeypoint.new(1, Color3.fromHex("#141414")),
						}),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.85),
							NumberSequenceKeypoint.new(0.48, 0.94),
							NumberSequenceKeypoint.new(0.88, 0.99),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}, wash)
				end

				local topLine = Util.topHighlight(tile, 0.58, 4)
				topLine.BackgroundTransparency = isActive and 0 or 0.45

				-- Staggered pop animation when switching categories
				if animate then
					tileScale.Scale = 0.93
					local delaySec = (idx - 1) * 0.025
					if delaySec > 0 then
						task.delay(delaySec, function()
							if tileScale.Parent then
								tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
							end
						end)
					else
						tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
					end
				end

				-- Optional diagonal shimmer on featured spotlight items
				if it.Shimmer then
					Util.shimmer(tile, tab and tab.maid, C.pureWhite, 0.93, 5.2)
				end

				-- Top strip: Icon tile + rarity/status tag pill
				local icTile = create("Frame", {
					Name = "IconTile",
					Position = UDim2.fromOffset(13, 13),
					Size = UDim2.fromOffset(34, 34),
					BackgroundColor3 = bg,
					BorderSizePixel = 0,
					ZIndex = 3,
				}, tile)
				corner(icTile, 10)
				local icStroke = stroke(icTile, fg, 1, 0.48)
				local icScale = create("UIScale", { Scale = 1 }, icTile)
				Icons.create(icTile, it.Icon or "star", 16, fg, UDim2.fromScale(0.5, 0.5), 4)

				if it.Tag and it.Tag ~= "" then
					local tagStr = tostring(it.Tag)
					local tw = math.clamp(#tagStr * 6.0 + 18, 44, 88)
					local tagPill = create("Frame", {
						Name = "Tag",
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -12, 0, 14),
						Size = UDim2.fromOffset(tw, 20),
						BackgroundColor3 = isActive and C.greenPillBg or Color3.fromHex("#1C1C1C"),
						BorderSizePixel = 0,
						ZIndex = 3,
					}, tile)
					corner(tagPill, R.Pill)
					stroke(tagPill, isActive and C.green or fg, 1, isActive and 0.55 or 0.65)
					local tDot = create("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 7, 0.5, 0),
						Size = UDim2.fromOffset(4, 4),
						BackgroundColor3 = isActive and C.green or fg,
						BorderSizePixel = 0,
						ZIndex = 4,
					}, tagPill)
					corner(tDot, R.Pill)
					label({
						Position = UDim2.fromOffset(14, 0),
						Size = UDim2.new(1, -18, 1, 0),
						Text = tagStr,
						TextSize = 9,
						Font = F.Medium,
						TextColor3 = isActive and C.green or fg,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 4,
					}, tagPill)
				end

				-- Title & subtitle
				label({
					Name = "Title",
					Position = UDim2.fromOffset(13, 55),
					Size = UDim2.new(1, -26, 0, 17),
					Text = tostring(it.Title or "Item"),
					TextSize = 12,
					Font = F.Bold,
					TextColor3 = C.text,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, tile)

				label({
					Name = "Subtitle",
					Position = UDim2.fromOffset(13, 73),
					Size = UDim2.new(1, -26, 0, 26),
					Text = tostring(it.Subtitle or ""),
					TextSize = 10,
					Font = F.Regular,
					TextColor3 = Color3.fromHex("#808080"),
					TextWrapped = true,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, tile)

				-- Footer divider
				create("Frame", {
					Name = "FooterLine",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 12, 1, -40),
					Size = UDim2.new(1, -24, 0, 1),
					BackgroundColor3 = Color3.fromHex("#212121"),
					BorderSizePixel = 0,
					ZIndex = 3,
				}, tile)

				-- Footer price / metric on left
				local priceLbl = label({
					Name = "Price",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 13, 1, -11),
					Size = UDim2.new(0.55, -13, 0, 20),
					Text = tostring(it.Price or it.Meta or ""),
					TextSize = 12,
					Font = it.Price and F.Bold or F.Medium,
					TextColor3 = it.Price and C.pureWhite or C.secondary,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, tile)

				-- Footer action button pill on right
				local idleAct = tostring(it.ActionText or "Select")
				local onAct = tostring(it.ActiveActionText or "Active")
				local curAct = isActive and onAct or idleAct
				local actW = math.clamp(math.max(#idleAct, #onAct) * 6.4 + 22, 58, 96)

				local actBtn = create("TextButton", {
					Name = "Action",
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, -12, 1, -9),
					Size = UDim2.fromOffset(actW, 24),
					BackgroundColor3 = isActive and C.pureWhite or Color3.fromHex("#212121"),
					AutoButtonColor = false,
					Text = curAct,
					TextSize = 10,
					Font = isActive and F.Bold or F.Medium,
					TextColor3 = isActive and Color3.fromHex("#090909") or C.textSoft,
					TextXAlignment = Enum.TextXAlignment.Center,
					BorderSizePixel = 0,
					ZIndex = 5,
				}, tile)
				corner(actBtn, R.Pill)
				local actStroke = stroke(actBtn, isActive and C.pureWhite or Color3.fromHex("#343434"), 1)

				-- Invisible background hit button so clicking anywhere on the card works
				local hit = create("TextButton", {
					Name = "Hit",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					Text = "",
					ZIndex = 4,
				}, tile)

				local function applyActiveState(on, anim)
					local info = anim and T.Fast or nil
					it.Active = on
					isActive = on
					tween(tileStroke, info, {
						Color = on and fg or Color3.fromHex("#252525"),
						Transparency = on and 0.38 or 0,
					})
					tween(actBtn, info, {
						BackgroundColor3 = on and C.pureWhite or Color3.fromHex("#212121"),
						TextColor3 = on and Color3.fromHex("#090909") or C.textSoft,
					})
					tween(actStroke, info, {
						Color = on and C.pureWhite or Color3.fromHex("#343434"),
					})
					actBtn.Font = on and F.Bold or F.Medium
					actBtn.Text = on and onAct or idleAct
					if anim then
						Util.pop(actBtn, 1.12)
					end
				end

				local function setHover(hovered)
					tween(tile, T.Fast, { BackgroundColor3 = hovered and Color3.fromHex("#191919") or Color3.fromHex("#141414") })
					tween(tileStroke, T.Fast, {
						Color = hovered and fg or (isActive and fg or Color3.fromHex("#252525")),
						Transparency = hovered and 0.25 or (isActive and 0.38 or 0),
					})
					tween(icScale, T.Bounce or T.Fast, { Scale = hovered and 1.08 or 1 })
					tween(icStroke, T.Fast, { Transparency = hovered and 0.18 or 0.48 })
					if topLine then
						tween(topLine, T.Fast, { BackgroundTransparency = hovered and 0 or (isActive and 0 or 0.45) })
					end
					if not isActive then
						tween(actBtn, T.Fast, {
							BackgroundColor3 = hovered and Color3.fromHex("#2C2C2C") or Color3.fromHex("#212121"),
							TextColor3 = hovered and C.pureWhite or C.textSoft,
						})
					end
				end

				local function trigger()
					Util.playSound(it.Toggleable and (state.active and "toggleOff" or "toggleOn") or "click")
					tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
					Util.ripple(tile, fg, 0.86, 0.36)
					if it.Toggleable then
						applyActiveState(not isActive, true)
					else
						Util.pop(actBtn, 1.1)
					end
					if type(it.OnClick) == "function" then
						task.spawn(it.OnClick, it, isActive, priceLbl)
					elseif type(cfg.OnItemClick) == "function" then
						task.spawn(cfg.OnItemClick, it, isActive)
					end
				end

				hit.MouseEnter:Connect(function() setHover(true) end)
				hit.MouseLeave:Connect(function()
					setHover(false)
					tween(tileScale, T.Fast, { Scale = 1 })
				end)
				hit.MouseButton1Down:Connect(function()
					tween(tileScale, T.Press, { Scale = 0.975 })
				end)
				hit.MouseButton1Up:Connect(function()
					tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
				end)
				hit.MouseButton1Click:Connect(trigger)

				actBtn.MouseEnter:Connect(function() setHover(true) end)
				actBtn.MouseButton1Down:Connect(function()
					tween(tileScale, T.Press, { Scale = 0.975 })
				end)
				actBtn.MouseButton1Up:Connect(function()
					tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
				end)
				actBtn.MouseButton1Click:Connect(trigger)

				if it.Id then
					cardHandles[it.Id] = {
						setActive = applyActiveState,
						priceLabel = priceLbl,
						item = it,
					}
				end
			end
		end
	end

	renderGrid(false)

	local api = { Instance = panel }
	function api:SetItems(items)
		allItems = items or {}
		renderGrid(true)
	end
	function api:GetItems()
		return allItems
	end
	function api:SetFilter(cat)
		activeFilter = tostring(cat or "All")
		renderGrid(true)
	end
	function api:GetFilter()
		return activeFilter
	end
	function api:SetCardActive(id, on)
		local h = cardHandles[id]
		if h then
			h.setActive(on == true, true)
		else
			for _, it in allItems do
				if it.Id == id then
					it.Active = on == true
				end
			end
		end
	end
	function api:UpdatePrices(fn)
		for _, h in cardHandles do
			local txt = fn(h.item)
			if txt ~= nil then
				h.priceLabel.Text = tostring(txt)
				h.item.Price = tostring(txt)
			end
		end
	end
	return api
end

return Widgets
end)

-- ============================================================================
-- [8/9] Module: Library.Streak (source: Streak.lua)
-- ============================================================================
__register("Library.Streak", function(script, require)
-- Pure-Instance Floating Daily Streak Overlay GUI (zero external images, zero app background)
-- Inspired by modern OLED streak celebration overlays: floats cleanly directly over gameplay
-- with a layered animated glowing flame, radial light aura, light rays, shockwave rings,
-- rising ember sparks, count-up spring animation, pure-OLED-black weekly pill card & Continue pill.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local create, tween, corner, stroke, padding, label =
	Util.create, Util.tween, Util.corner, Util.stroke, Util.padding, Util.label

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween

local Streak = {}

-- 5 curated volumetric flame palettes (default "fire" matches classic blazing crimson-orange-gold)
Streak.Themes = {
	fire = {
		auraOuter = Color3.fromHex("#FF2200"),
		auraMid = Color3.fromHex("#FF4500"),
		auraInner = Color3.fromHex("#FF7B1F"),
		auraHot = Color3.fromHex("#FFC266"),
		rayColor = Color3.fromHex("#FF4E1A"),
		outerTop = Color3.fromHex("#FFAD42"),
		outerMid = Color3.fromHex("#FF4D1A"),
		outerBot = Color3.fromHex("#D91D0B"),
		midTop = Color3.fromHex("#FFE596"),
		midMid = Color3.fromHex("#FF9C2A"),
		midBot = Color3.fromHex("#FF4D14"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#FFF3D1"),
		coreBot = Color3.fromHex("#FFC978"),
		numTop = Color3.fromHex("#FF8A47"),
		numMid = Color3.fromHex("#FF471F"),
		numBot = Color3.fromHex("#E0260B"),
		subtitle = Color3.fromHex("#FF5E2B"),
		trackL = Color3.fromHex("#2B0E09"),
		trackR = Color3.fromHex("#57180C"),
		trackStroke = Color3.fromHex("#FF4D1F"),
		activeTop = Color3.fromHex("#FF7D3B"),
		activeBot = Color3.fromHex("#F02E14"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#FFE394"),
			Color3.fromHex("#FF9E30"),
			Color3.fromHex("#FF511A"),
		},
		ringColor = Color3.fromHex("#FF6E30"),
	},
	violet = {
		auraOuter = Color3.fromHex("#6D28D9"),
		auraMid = Color3.fromHex("#9333EA"),
		auraInner = Color3.fromHex("#C084FC"),
		auraHot = Color3.fromHex("#F5D0FE"),
		rayColor = Color3.fromHex("#A855F7"),
		outerTop = Color3.fromHex("#F0ABFC"),
		outerMid = Color3.fromHex("#A855F7"),
		outerBot = Color3.fromHex("#5B21B6"),
		midTop = Color3.fromHex("#FAE8FF"),
		midMid = Color3.fromHex("#D946EF"),
		midBot = Color3.fromHex("#7E22CE"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#FAF5FF"),
		coreBot = Color3.fromHex("#E9D5FF"),
		numTop = Color3.fromHex("#E879F9"),
		numMid = Color3.fromHex("#A855F7"),
		numBot = Color3.fromHex("#7C3AED"),
		subtitle = Color3.fromHex("#C084FC"),
		trackL = Color3.fromHex("#1A0B2E"),
		trackR = Color3.fromHex("#3B1464"),
		trackStroke = Color3.fromHex("#A855F7"),
		activeTop = Color3.fromHex("#D946EF"),
		activeBot = Color3.fromHex("#7C3AED"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#F5D0FE"),
			Color3.fromHex("#C084FC"),
			Color3.fromHex("#9333EA"),
		},
		ringColor = Color3.fromHex("#C084FC"),
	},
	cyan = {
		auraOuter = Color3.fromHex("#0369A1"),
		auraMid = Color3.fromHex("#0EA5E9"),
		auraInner = Color3.fromHex("#38BDF8"),
		auraHot = Color3.fromHex("#BAE6FD"),
		rayColor = Color3.fromHex("#22D3EE"),
		outerTop = Color3.fromHex("#A5F3FC"),
		outerMid = Color3.fromHex("#0EA5E9"),
		outerBot = Color3.fromHex("#075985"),
		midTop = Color3.fromHex("#ECFEFF"),
		midMid = Color3.fromHex("#38BDF8"),
		midBot = Color3.fromHex("#0284C7"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#F0F9FF"),
		coreBot = Color3.fromHex("#BAE6FD"),
		numTop = Color3.fromHex("#67E8F9"),
		numMid = Color3.fromHex("#38BDF8"),
		numBot = Color3.fromHex("#0284C7"),
		subtitle = Color3.fromHex("#38BDF8"),
		trackL = Color3.fromHex("#061E2B"),
		trackR = Color3.fromHex("#0B3B54"),
		trackStroke = Color3.fromHex("#38BDF8"),
		activeTop = Color3.fromHex("#38BDF8"),
		activeBot = Color3.fromHex("#0284C7"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#CFFAFE"),
			Color3.fromHex("#38BDF8"),
			Color3.fromHex("#0EA5E9"),
		},
		ringColor = Color3.fromHex("#38BDF8"),
	},
	emerald = {
		auraOuter = Color3.fromHex("#047857"),
		auraMid = Color3.fromHex("#10B981"),
		auraInner = Color3.fromHex("#34D399"),
		auraHot = Color3.fromHex("#A7F3D0"),
		rayColor = Color3.fromHex("#10B981"),
		outerTop = Color3.fromHex("#A7F3D0"),
		outerMid = Color3.fromHex("#10B981"),
		outerBot = Color3.fromHex("#065F46"),
		midTop = Color3.fromHex("#ECFDF5"),
		midMid = Color3.fromHex("#34D399"),
		midBot = Color3.fromHex("#059669"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#ECFDF5"),
		coreBot = Color3.fromHex("#A7F3D0"),
		numTop = Color3.fromHex("#6EE7B7"),
		numMid = Color3.fromHex("#34D399"),
		numBot = Color3.fromHex("#059669"),
		subtitle = Color3.fromHex("#34D399"),
		trackL = Color3.fromHex("#052218"),
		trackR = Color3.fromHex("#0B4330"),
		trackStroke = Color3.fromHex("#34D399"),
		activeTop = Color3.fromHex("#34D399"),
		activeBot = Color3.fromHex("#059669"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#D1FAE5"),
			Color3.fromHex("#34D399"),
			Color3.fromHex("#10B981"),
		},
		ringColor = Color3.fromHex("#34D399"),
	},
	gold = {
		auraOuter = Color3.fromHex("#B45309"),
		auraMid = Color3.fromHex("#F59E0B"),
		auraInner = Color3.fromHex("#FBBF24"),
		auraHot = Color3.fromHex("#FEF08A"),
		rayColor = Color3.fromHex("#F59E0B"),
		outerTop = Color3.fromHex("#FEF08A"),
		outerMid = Color3.fromHex("#F59E0B"),
		outerBot = Color3.fromHex("#B45309"),
		midTop = Color3.fromHex("#FEFCE8"),
		midMid = Color3.fromHex("#FCD34D"),
		midBot = Color3.fromHex("#D97706"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#FEFCE8"),
		coreBot = Color3.fromHex("#FDE68A"),
		numTop = Color3.fromHex("#FDE047"),
		numMid = Color3.fromHex("#F59E0B"),
		numBot = Color3.fromHex("#D97706"),
		subtitle = Color3.fromHex("#FBBF24"),
		trackL = Color3.fromHex("#261805"),
		trackR = Color3.fromHex("#4D310A"),
		trackStroke = Color3.fromHex("#F59E0B"),
		activeTop = Color3.fromHex("#FBBF24"),
		activeBot = Color3.fromHex("#D97706"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#FEF08A"),
			Color3.fromHex("#FBBF24"),
			Color3.fromHex("#F59E0B"),
		},
		ringColor = Color3.fromHex("#FBBF24"),
	},
}

-- Pure-Lua Gregorian civil-day serial number (zero dependence on os.time(tbl) quirks)
local function daysFromCivil(y, m, d)
	y = m <= 2 and (y - 1) or y
	local era = math.floor((y >= 0 and y or (y - 399)) / 400)
	local yoe = y - era * 400
	local mp = m > 2 and (m - 3) or (m + 9)
	local doy = math.floor((153 * mp + 2) / 5) + d - 1
	local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
	return era * 146097 + doe - 719468
end

local function civilFromDays(z)
	z = z + 719468
	local era = math.floor((z >= 0 and z or (z - 146096)) / 146097)
	local doe = z - era * 146097
	local yoe = math.floor((doe - math.floor(doe / 1460) + math.floor(doe / 36524) - math.floor(doe / 146096)) / 365)
	local y = yoe + era * 400
	local doy = doe - (365 * yoe + math.floor(yoe / 4) - math.floor(yoe / 100))
	local mp = math.floor((5 * doy + 2) / 153)
	local d = doy - math.floor((153 * mp + 2) / 5) + 1
	local m = mp < 10 and (mp + 3) or (mp - 9)
	y = m <= 2 and (y + 1) or y
	return y, m, d
end

local function formatDateKey(y, m, d)
	return string.format("%04d-%02d-%02d", y, m, d)
end

local function parseDateKey(str)
	if type(str) ~= "string" then
		return nil
	end
	local y, m, d = str:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	if not y then
		return nil
	end
	return daysFromCivil(tonumber(y), tonumber(m), tonumber(d))
end

local function getTodayCivil()
	local ok, t = pcall(os.date, "*t")
	if ok and type(t) == "table" and t.year and t.month and t.day then
		return t.year, t.month, t.day
	end
	return 2026, 12, 6
end

-- Monday = 1 .. Sunday = 7 (1970-01-01 was Thursday = 4)
local function weekdayMon1(serialDay)
	return ((serialDay + 3) % 7) + 1
end

-- Safe storage backend (file system if available, seamless memory fallback in Studio)
local function getMemStore()
	local env = nil
	pcall(function()
		if type(getgenv) == "function" then
			env = getgenv()
		end
	end)
	if type(env) ~= "table" then
		pcall(function()
			if type(shared) == "table" then
				env = shared
			end
		end)
	end
	if type(env) ~= "table" then
		Streak._mem = Streak._mem or {}
		return Streak._mem
	end
	if type(env.__TestLibStreakStore) ~= "table" then
		env.__TestLibStreakStore = {}
	end
	return env.__TestLibStreakStore
end

local function hasFS()
	return type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(isfile) == "function"
		and type(readfile) == "function"
		and type(writefile) == "function"
end

local function sanitizeKey(key)
	local s = tostring(key or "default"):gsub("[^%w_%-]", "_"):gsub("^_+", ""):gsub("_+$", "")
	return s ~= "" and s or "default"
end

local function readRecord(storageKey, folder)
	local k = sanitizeKey(storageKey)
	local dir = tostring(folder or "TestLibStreaks"):gsub("[^%w_%-/]", "_")
	local fp = dir .. "/" .. k .. ".json"
	local mem = getMemStore()
	if hasFS() then
		local ok, raw = pcall(function()
			return isfile(fp) and readfile(fp) or nil
		end)
		if ok and type(raw) == "string" and raw ~= "" then
			local dok, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
			if dok and type(parsed) == "table" then
				mem[k] = parsed
				return parsed
			end
		end
	end
	return type(mem[k]) == "table" and mem[k] or nil
end

local function writeRecord(storageKey, data, folder)
	local k = sanitizeKey(storageKey)
	local dir = tostring(folder or "TestLibStreaks"):gsub("[^%w_%-/]", "_")
	local fp = dir .. "/" .. k .. ".json"
	getMemStore()[k] = data
	if hasFS() then
		pcall(function()
			if not isfolder(dir) then
				makefolder(dir)
			end
			local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
			if ok and type(encoded) == "string" then
				writefile(fp, encoded)
			end
		end)
	end
end

function Streak.GetInfo(storageKey, folder)
	local rec = readRecord(storageKey, folder)
	local y, m, d = getTodayCivil()
	local todayStr = formatDateKey(y, m, d)
	local todaySerial = daysFromCivil(y, m, d)
	if not rec then
		return {
			Streak = 0,
			Best = 0,
			TotalDays = 0,
			LastDate = nil,
			Today = todayStr,
			CheckedInToday = false,
			History = {},
		}
	end
	local lastSerial = parseDateKey(rec.lastDate)
	local activeStreak = tonumber(rec.streak) or 0
	if lastSerial and (todaySerial - lastSerial) > 1 then
		activeStreak = 0
	end
	return {
		Streak = activeStreak,
		Best = math.max(tonumber(rec.best) or 0, activeStreak),
		TotalDays = tonumber(rec.totalDays) or activeStreak,
		LastDate = rec.lastDate,
		Today = todayStr,
		CheckedInToday = rec.lastDate == todayStr,
		History = type(rec.history) == "table" and table.clone(rec.history) or {},
	}
end

function Streak.RecordDaily(storageKey, folder, customTodayStr)
	local y, m, d = getTodayCivil()
	local todayStr = type(customTodayStr) == "string" and customTodayStr or formatDateKey(y, m, d)
	local todaySerial = parseDateKey(todayStr) or daysFromCivil(y, m, d)
	local rec = readRecord(storageKey, folder)

	local prevStreak = 0
	local newStreak = 1
	local best = 1
	local totalDays = 1
	local isNewToday = true
	local broken = false
	local history = {}

	if rec then
		prevStreak = tonumber(rec.streak) or 0
		best = tonumber(rec.best) or prevStreak
		totalDays = tonumber(rec.totalDays) or prevStreak
		if type(rec.history) == "table" then
			for _, dt in ipairs(rec.history) do
				table.insert(history, tostring(dt))
			end
		end
		local lastSerial = parseDateKey(rec.lastDate)
		if rec.lastDate == todayStr then
			newStreak = math.max(1, prevStreak)
			isNewToday = false
		elseif lastSerial and (todaySerial - lastSerial) == 1 then
			newStreak = math.max(1, prevStreak) + 1
			totalDays += 1
			isNewToday = true
		elseif lastSerial and (todaySerial - lastSerial) < 0 then
			-- Clock moved backwards; preserve current streak gracefully
			newStreak = math.max(1, prevStreak)
			isNewToday = false
		else
			newStreak = 1
			totalDays += 1
			broken = prevStreak > 0
			isNewToday = true
		end
	end

	local isNewRecord = newStreak > best or (best == 0 and newStreak == 1)
	best = math.max(best, newStreak)

	-- Keep unique sorted history of last 35 check-in dates
	local seen = {}
	for _, dt in ipairs(history) do
		seen[dt] = true
	end
	if not seen[todayStr] then
		table.insert(history, todayStr)
	end
	table.sort(history)
	while #history > 35 do
		table.remove(history, 1)
	end

	writeRecord(storageKey, {
		streak = newStreak,
		best = best,
		totalDays = totalDays,
		lastDate = todayStr,
		history = history,
	}, folder)

	return {
		Streak = newStreak,
		Previous = isNewToday and prevStreak or newStreak,
		Best = best,
		TotalDays = totalDays,
		LastDate = todayStr,
		Today = todayStr,
		IsNewToday = isNewToday,
		IsNewRecord = isNewRecord,
		Broken = broken,
		History = history,
	}
end

function Streak.Reset(storageKey, folder)
	local k = sanitizeKey(storageKey)
	getMemStore()[k] = nil
	if hasFS() and type(delfile) == "function" then
		local dir = tostring(folder or "TestLibStreaks"):gsub("[^%w_%-/]", "_")
		local fp = dir .. "/" .. k .. ".json"
		pcall(function()
			if isfile(fp) then
				delfile(fp)
			end
		end)
	end
end

-- Pure-Instance crisp checkmark vector (no images / no missing unicode font boxes!)
local function buildCheckmark(parent, size, color, zIndex)
	local holder = create("Frame", {
		Name = "Check",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, parent)
	local shortBar = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.32, 0.58),
		Size = UDim2.fromOffset(math.max(4, math.floor(size * 0.42)), math.max(1.8, size * 0.16)),
		Rotation = 45,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, holder)
	corner(shortBar, 99)
	local longBar = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.62, 0.48),
		Size = UDim2.fromOffset(math.max(6, math.floor(size * 0.72)), math.max(1.8, size * 0.16)),
		Rotation = -48,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, holder)
	corner(longBar, 99)
	return holder
end

-- Pure-Instance mini chevron '>' for Continue pill
local function buildChevronRight(parent, xOffset, size, color, zIndex)
	local holder = create("Frame", {
		Name = "Chevron",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, xOffset, 0.5, 0),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, parent)
	local armLen = math.max(5, math.floor(size * 0.6))
	local thick = math.max(1.6, size * 0.15)
	local topArm = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.34),
		Size = UDim2.fromOffset(armLen, thick),
		Rotation = 42,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, holder)
	corner(topArm, 99)
	local botArm = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.66),
		Size = UDim2.fromOffset(armLen, thick),
		Rotation = -42,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, holder)
	corner(botArm, 99)
	return holder
end

-- Sample a continuous 3-stop Color3 ramp at t in [0, 1] (zero per-slice gradient seams!)
local function sampleRamp3(c0, c1, c2, t)
	t = math.clamp(t, 0, 1)
	if t <= 0.5 then
		return c0:Lerp(c1, t * 2)
	end
	return c1:Lerp(c2, (t - 0.5) * 2)
end

-- Build a silky-smooth parametric teardrop flame lobe using overlapping capsule slices
-- (100% pure Instance, zero external images, zero gradient restart bands, zero scalloped bumps!)
local function addSmoothTeardrop(parentObj, opts)
	local steps = opts.steps or 26
	local baseX = opts.baseX
	local baseY = opts.baseY
	local maxW = opts.maxW
	local height = opts.height
	local sway1 = opts.sway1 or 0
	local sway2 = opts.sway2 or 0
	local cBot = opts.cBot
	local cMid = opts.cMid
	local cTop = opts.cTop
	local z = opts.z or 1
	local trans = opts.trans or 0
	local minTip = opts.minTip or 2.4
	local stepY = height / steps
	local sliceH = math.max(3.6, stepY * 2.35)

	local tipFrame = nil
	-- Rounded lower-belly cap so the bottom curve forms a seamless semicircle (no flat pinch)
	local cap = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(baseX + sway1 * 0.14, baseY - height * 0.14),
		Size = UDim2.fromOffset(maxW * 0.72, math.max(maxW * 0.50, height * 0.28)),
		BackgroundColor3 = sampleRamp3(cBot, cMid, cTop, 0.08),
		BackgroundTransparency = trans,
		BorderSizePixel = 0,
		ZIndex = z,
	}, parentObj)
	corner(cap, 999)

	for i = 1, steps do
		local t = i / steps
		-- Classic sculpted teardrop envelope: plump rounded base, sweeping waist, tapered sharp tip
		local env = math.sin(math.pi * (t ^ 0.54)) * ((1 - t) ^ 0.26)
		local w = math.max(minTip, maxW * env)
		local h = math.min(sliceH, math.max(minTip, w * 0.92 + stepY))
		if i == steps then
			w = minTip
			h = minTip * 1.45
		end
		local cx = baseX + sway1 * math.sin(t * math.pi * 1.12) + sway2 * (t ^ 1.85)
		local cy = baseY - t * height
		-- Solid continuous color sampled along global lobe height -> 100% smooth gradient!
		local col = sampleRamp3(cBot, cMid, cTop, t)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(cx, cy),
			Size = UDim2.fromOffset(w, h),
			BackgroundColor3 = col,
			BackgroundTransparency = trans,
			BorderSizePixel = 0,
			ZIndex = z,
		}, parentObj)
		corner(f, 999)
		tipFrame = f
	end
	return tipFrame
end

-- Build an ultra-smooth feathered Gaussian radial bloom from N faint concentric circles
-- (each single step has <= 4% alpha so NO hard target-ring edges ever appear!)
local function addFeatheredBloom(parentObj, name, cxScale, cyScale, ox, oy, maxW, maxH, layers, colOuter, colMid, colInner, stepTransOuter, stepTransInner, zBase)
	local wrap = create("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(cxScale, ox or 0, cyScale, oy or 0),
		Size = UDim2.fromOffset(maxW, maxH),
		BackgroundTransparency = 1,
		ZIndex = zBase,
	}, parentObj)
	local sc = create("UIScale", { Scale = 1 }, wrap)
	for i = 0, layers - 1 do
		local u = i / math.max(1, layers - 1) -- 0 = outermost, 1 = innermost
		local frac = 1 - u * 0.80
		local w = maxW * (frac ^ 1.12)
		local h = maxH * (frac ^ 1.12)
		local col = sampleRamp3(colOuter, colMid, colInner, u)
		local tr = stepTransOuter + (stepTransInner - stepTransOuter) * (u ^ 1.4)
		local ring = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(w, h),
			BackgroundColor3 = col,
			BackgroundTransparency = math.clamp(tr, 0.1, 0.992),
			BorderSizePixel = 0,
			ZIndex = zBase,
		}, wrap)
		corner(ring, 999)
	end
	return wrap, sc
end

-- Mini pure-Instance sculpted flame badge for the card footer
local function buildMiniFlame(parent, color, zIndex)
	local wrap = create("Frame", {
		Name = "MiniFlame",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, parent)
	addSmoothTeardrop(wrap, {
		steps = 10,
		baseX = 9,
		baseY = 14.5,
		maxW = 11.5,
		height = 12.5,
		sway1 = -1.1,
		sway2 = 1.4,
		cBot = color,
		cMid = color,
		cTop = color,
		minTip = 1.4,
		z = zIndex,
	})
	-- Hollow inner notch matching sleek outline flame aesthetic
	addSmoothTeardrop(wrap, {
		steps = 6,
		baseX = 9,
		baseY = 13.8,
		maxW = 5.4,
		height = 6.2,
		sway1 = -0.4,
		sway2 = 0.6,
		cBot = Color3.fromHex("#090909"),
		cMid = Color3.fromHex("#090909"),
		cTop = Color3.fromHex("#090909"),
		minTip = 1.0,
		z = zIndex + 1,
	})
	return wrap
end

-- Construct a silky volumetric 3D-style flame with feathered Gaussian fire glow (pure Instances)
local function buildVolumetricFlame(parent, pal, zBase)
	local stage = create("Frame", {
		Name = "FlameStage",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 92),
		Size = UDim2.fromOffset(260, 190),
		BackgroundTransparency = 1,
		ZIndex = zBase,
	}, parent)

	-- 14-layer silky Gaussian outer fire aura (NO hard target-ring edges over bright gameplay!)
	local auraOuter, auraOuterSc = addFeatheredBloom(
		stage, "AuraOuter", 0.5, 0.54, 0, 0,
		276, 256, 14,
		pal.auraOuter, pal.auraOuter, pal.auraMid,
		0.974, 0.946, zBase
	)
	-- 9-layer mid warm corona hugging the flame silhouette
	local auraMid, auraMidSc = addFeatheredBloom(
		stage, "AuraMid", 0.5, 0.56, 0, 2,
		154, 152, 9,
		pal.auraMid, pal.auraInner, pal.auraInner,
		0.958, 0.910, zBase + 1
	)
	-- 6-layer incandescent hot core glow behind the lower heart
	local auraInner, auraInnerSc = addFeatheredBloom(
		stage, "AuraInner", 0.5, 0.61, 0, 2,
		94, 94, 6,
		pal.auraInner, pal.auraHot, pal.coreTop,
		0.935, 0.860, zBase + 2
	)
	local auraHot, auraHotSc = addFeatheredBloom(
		stage, "AuraHot", 0.5, 0.64, 0, 2,
		56, 56, 4,
		pal.auraHot, pal.coreMid, pal.coreTop,
		0.910, 0.840, zBase + 3
	)

	-- Delicate tapered radial light rays (thin & airy, fading cleanly to 100% transparent!)
	local raysHolder = create("Frame", {
		Name = "LightRays",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.56, 0),
		Size = UDim2.fromOffset(240, 240),
		BackgroundTransparency = 1,
		ZIndex = zBase + 1,
	}, stage)
	local rayAngles = { -72, -48, -26, -8, 12, 34, 58, 82 }
	local rayFrames = {}
	for i, ang in ipairs(rayAngles) do
		local ray = create("Frame", {
			Name = "Ray_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(i % 2 == 0 and 3.5 or 2.2, i % 3 == 0 and 216 or 178),
			Rotation = ang,
			BackgroundColor3 = pal.rayColor,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = zBase + 1,
		}, raysHolder)
		corner(ray, 99)
		create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.24, 0.94),
				NumberSequenceKeypoint.new(0.5, 0.84),
				NumberSequenceKeypoint.new(0.76, 0.94),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, ray)
		table.insert(rayFrames, ray)
	end

	-- Main animated flame pivot (anchored near bottom-center so it sways organically like real fire!)
	local flameBody = create("Frame", {
		Name = "FlameBody",
		AnchorPoint = Vector2.new(0.5, 0.82),
		Position = UDim2.new(0.5, 0, 0.58, 30),
		Size = UDim2.fromOffset(108, 118),
		BackgroundTransparency = 1,
		ZIndex = zBase + 5,
	}, stage)
	local flameScale = create("UIScale", { Scale = 1 }, flameBody)

	-- Soft silhouette rim halo hugging the outer teardrop
	addSmoothTeardrop(flameBody, {
		steps = 16,
		baseX = 54,
		baseY = 107,
		maxW = 84,
		height = 104,
		sway1 = -7.5,
		sway2 = 9.5,
		cBot = pal.outerBot,
		cMid = pal.outerMid,
		cTop = pal.outerTop,
		trans = 0.86,
		minTip = 5,
		z = zBase + 4,
	})

	-- LAYER 1: OUTER BLAZING FLAME SILHOUETTE (smooth seamless sweeping teardrop!)
	local tipLobe = addSmoothTeardrop(flameBody, {
		steps = 30,
		baseX = 54,
		baseY = 103,
		maxW = 72,
		height = 95,
		sway1 = -7.5,
		sway2 = 10.5,
		cBot = pal.outerBot,
		cMid = pal.outerMid,
		cTop = pal.outerTop,
		minTip = 2.4,
		z = zBase + 5,
	})

	-- Left sculpted licking flame shoulder
	local leftTongue = create("Frame", {
		Name = "LeftTongue",
		AnchorPoint = Vector2.new(0.5, 0.88),
		Position = UDim2.fromOffset(30, 88),
		Size = UDim2.fromOffset(36, 56),
		BackgroundTransparency = 1,
		ZIndex = zBase + 5,
	}, flameBody)
	addSmoothTeardrop(leftTongue, {
		steps = 18,
		baseX = 20,
		baseY = 50,
		maxW = 28,
		height = 45,
		sway1 = -6.5,
		sway2 = 2.8,
		cBot = pal.outerBot,
		cMid = pal.outerMid,
		cTop = pal.outerTop,
		minTip = 2.0,
		z = zBase + 5,
	})

	-- Iconic right rising flame tongue (matches reference silhouette's sweeping right curve!)
	local rightTongue = create("Frame", {
		Name = "RightTongue",
		AnchorPoint = Vector2.new(0.5, 0.88),
		Position = UDim2.fromOffset(77, 90),
		Size = UDim2.fromOffset(40, 68),
		BackgroundTransparency = 1,
		ZIndex = zBase + 5,
	}, flameBody)
	addSmoothTeardrop(rightTongue, {
		steps = 20,
		baseX = 16,
		baseY = 61,
		maxW = 32,
		height = 57,
		sway1 = 9.0,
		sway2 = -5.5,
		cBot = pal.outerBot,
		cMid = pal.outerMid,
		cTop = pal.outerTop,
		minTip = 2.0,
		z = zBase + 5,
	})

	-- Subtle bright outer-edge sheen inside the left curve
	addSmoothTeardrop(flameBody, {
		steps = 16,
		baseX = 48,
		baseY = 100,
		maxW = 58,
		height = 76,
		sway1 = -6.5,
		sway2 = 8.0,
		cBot = pal.outerMid,
		cMid = pal.midBot,
		cTop = pal.midMid,
		trans = 0.45,
		minTip = 2.0,
		z = zBase + 6,
	})

	-- LAYER 2: MID LUMINOUS AMBER-GOLD TEARDROP
	local midGroup = create("Frame", {
		Name = "MidFlame",
		AnchorPoint = Vector2.new(0.5, 0.86),
		Position = UDim2.fromOffset(54, 100),
		Size = UDim2.fromOffset(76, 82),
		BackgroundTransparency = 1,
		ZIndex = zBase + 7,
	}, flameBody)
	local midScale = create("UIScale", { Scale = 1 }, midGroup)
	addSmoothTeardrop(midGroup, {
		steps = 24,
		baseX = 38,
		baseY = 74,
		maxW = 52,
		height = 68,
		sway1 = -5.5,
		sway2 = 7.2,
		cBot = pal.midBot,
		cMid = pal.midMid,
		cTop = pal.midTop,
		minTip = 2.0,
		z = zBase + 7,
	})
	-- Mid nested right curl
	addSmoothTeardrop(midGroup, {
		steps = 14,
		baseX = 52,
		baseY = 70,
		maxW = 20,
		height = 36,
		sway1 = 5.5,
		sway2 = -3.0,
		cBot = pal.midBot,
		cMid = pal.midMid,
		cTop = pal.midTop,
		minTip = 1.8,
		z = zBase + 7,
	})

	-- LAYER 3: HOT PEARL-WHITE INNER CORE TEARDROP (glowing heart from reference!)
	local coreGroup = create("Frame", {
		Name = "InnerCore",
		AnchorPoint = Vector2.new(0.5, 0.88),
		Position = UDim2.fromOffset(53, 101),
		Size = UDim2.fromOffset(48, 54),
		BackgroundTransparency = 1,
		ZIndex = zBase + 9,
	}, flameBody)
	local coreScale = create("UIScale", { Scale = 1 }, coreGroup)
	-- Soft inner halo
	addSmoothTeardrop(coreGroup, {
		steps = 12,
		baseX = 24,
		baseY = 48,
		maxW = 37,
		height = 45,
		sway1 = -3.8,
		sway2 = 4.6,
		cBot = pal.coreBot,
		cMid = pal.coreMid,
		cTop = pal.coreTop,
		trans = 0.62,
		minTip = 2.0,
		z = zBase + 8,
	})
	addSmoothTeardrop(coreGroup, {
		steps = 18,
		baseX = 24,
		baseY = 47,
		maxW = 30,
		height = 41,
		sway1 = -3.8,
		sway2 = 4.8,
		cBot = pal.coreTop,
		cMid = pal.coreMid,
		cTop = pal.coreBot,
		minTip = 1.6,
		z = zBase + 9,
	})
	-- Crisp side spark curl inside the white heart
	addSmoothTeardrop(coreGroup, {
		steps = 10,
		baseX = 33,
		baseY = 45,
		maxW = 13,
		height = 20,
		sway1 = 3.2,
		sway2 = -2.0,
		cBot = pal.coreTop,
		cMid = pal.coreMid,
		cTop = pal.coreBot,
		minTip = 1.4,
		z = zBase + 9,
	})

	-- Ambient twinkling ember dash streaks & floating spark orbs around the flame
	local dashSpecs = {
		{ x = -40, y = -40, w = 2.2, h = 9, rot = -32, a = 0.22 },
		{ x = 42, y = -34, w = 2.2, h = 9, rot = 34, a = 0.24 },
		{ x = -22, y = -62, w = 2.0, h = 7, rot = -16, a = 0.30 },
		{ x = 24, y = -58, w = 2.0, h = 8, rot = 18, a = 0.28 },
		{ x = -56, y = -8, w = 3.5, h = 3.5, rot = 0, a = 0.34 },
		{ x = 58, y = -14, w = 3.0, h = 3.0, rot = 0, a = 0.32 },
		{ x = -46, y = 26, w = 2.8, h = 2.8, rot = 0, a = 0.42 },
		{ x = 48, y = 22, w = 3.2, h = 3.2, rot = 0, a = 0.40 },
		{ x = -12, y = -74, w = 2.4, h = 2.4, rot = 0, a = 0.38 },
		{ x = 14, y = -70, w = 2.6, h = 2.6, rot = 0, a = 0.44 },
	}
	local dashNodes = {}
	for i, sp in ipairs(dashSpecs) do
		local d = create("Frame", {
			Name = "SparkDash_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, sp.x, 0.56, sp.y),
			Size = UDim2.fromOffset(sp.w, sp.h),
			Rotation = sp.rot,
			BackgroundColor3 = pal.sparkColors[((i - 1) % #pal.sparkColors) + 1],
			BackgroundTransparency = sp.a,
			BorderSizePixel = 0,
			ZIndex = zBase + 10,
		}, stage)
		corner(d, 99)
		table.insert(dashNodes, { frame = d, spec = sp })
	end

	-- Dedicated particle container for rising live embers & shockwave bursts
	local fxLayer = create("Frame", {
		Name = "ParticleLayer",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.56, 0),
		Size = UDim2.fromOffset(300, 260),
		BackgroundTransparency = 1,
		ZIndex = zBase + 11,
	}, stage)

	return {
		stage = stage,
		fxLayer = fxLayer,
		flameBody = flameBody,
		flameScale = flameScale,
		leftTongue = leftTongue,
		rightTongue = rightTongue,
		tipLobe = tipLobe,
		midGroup = midGroup,
		midScale = midScale,
		coreGroup = coreGroup,
		coreScale = coreScale,
		raysHolder = raysHolder,
		rayFrames = rayFrames,
		auraOuter = auraOuter,
		auraOuterSc = auraOuterSc,
		auraMid = auraMid,
		auraMidSc = auraMidSc,
		auraInner = auraInner,
		auraInnerSc = auraInnerSc,
		auraHot = auraHot,
		auraHotSc = auraHotSc,
		dashNodes = dashNodes,
	}
end

local function defaultMessage(streak, isNewRecord, broken)
	if broken then
		return "Fresh flame lit today — come back tomorrow to rebuild your momentum and beat your best streak."
	elseif streak >= 30 then
		return "Unstoppable discipline — your flame is legendary. Every daily session compounds your mastery."
	elseif streak >= 7 then
		return "A full week+ of consistency! Your streak is blazing strong — keep showing up every day."
	elseif isNewRecord and streak > 1 then
		return "New personal record unlocked! Your streak is growing — every session keeps the fire burning brighter."
	elseif streak == 1 then
		return "Day 1 flame ignited! Come back tomorrow to grow your streak and keep the momentum alive."
	end
	return "Your streak is growing — and so is your momentum. Every session you complete keeps the flame alive."
end

local function milestoneLabel(streak, isNewRecord)
	if streak == 100 then
		return "100-DAY LEGEND"
	elseif streak == 50 then
		return "50-DAY MASTER"
	elseif streak == 30 then
		return "30-DAY MILESTONE"
	elseif streak == 14 then
		return "2-WEEK STREAK"
	elseif streak == 7 then
		return "7-DAY MILESTONE"
	elseif isNewRecord and streak >= 2 then
		return "NEW RECORD"
	end
	return nil
end

local DAY_LETTERS = { "M", "T", "W", "T", "F", "S", "S" }

-- Show the floating pure-Instance Streak Overlay GUI
function Streak.Show(cfg)
	cfg = type(cfg) == "table" and cfg or {}

	-- Determine streak data (auto-persisted daily tracker OR explicit preview/override)
	local storageKey = cfg.Key or cfg.StorageKey or cfg.UniqueId or "default"
	local folder = cfg.Folder or "TestLibStreaks"
	local info
	if cfg.Streak ~= nil or cfg.DemoStreak ~= nil then
		local val = math.max(1, math.floor(tonumber(cfg.Streak or cfg.DemoStreak) or 1))
		local y, m, d = getTodayCivil()
		local todayStr = type(cfg.Today) == "string" and cfg.Today or formatDateKey(y, m, d)
		local prev = cfg.Previous ~= nil and tonumber(cfg.Previous) or (val > 1 and (val - 1) or 0)
		info = {
			Streak = val,
			Previous = prev,
			Best = math.max(val, tonumber(cfg.Best) or val),
			TotalDays = math.max(val, tonumber(cfg.TotalDays) or val),
			Today = todayStr,
			LastDate = todayStr,
			IsNewToday = cfg.IsNewToday ~= false,
			IsNewRecord = cfg.IsNewRecord == true,
			Broken = cfg.Broken == true,
			History = type(cfg.History) == "table" and cfg.History or {},
		}
	elseif cfg.AutoRecord == false then
		info = Streak.GetInfo(storageKey, folder)
		if info.Streak == 0 then
			info.Streak = 1
			info.Best = math.max(1, info.Best)
		end
		info.Previous = info.Streak
		info.IsNewToday = false
	else
		info = Streak.RecordDaily(storageKey, folder, cfg.Today)
	end

	-- Respect OnlyOncePerDay unless Force = true
	if cfg.OnlyOncePerDay == true and not cfg.Force and not info.IsNewToday then
		return nil, info
	end

	local themeKey = string.lower(tostring(cfg.Theme or "fire"))
	local pal = Streak.Themes[themeKey] or Streak.Themes.fire

	local lp = Players.LocalPlayer
	local parent = cfg.Parent or (lp and lp:WaitForChild("PlayerGui"))
	if not parent then
		return nil, info
	end

	-- Singleton guard: replace any existing Streak overlay cleanly
	local guiName = tostring(cfg.Name or "TestLibStreakGui")
	local prevGui = parent:FindFirstChild(guiName)
	if prevGui then
		prevGui:Destroy()
	end

	local gui = create("ScreenGui", {
		Name = guiName,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = tonumber(cfg.DisplayOrder) or 120,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, parent)

	local maid = Util.Maid.new()
	local alive = true
	local closing = false

	-- NO opaque app/phone background! Ultra-light optional dim (default 0.86 transparent; 1 = 100% clear over game)
	local targetDim = cfg.BackdropTransparency ~= nil and math.clamp(tonumber(cfg.BackdropTransparency), 0, 1) or 0.86
	local backdrop = create("TextButton", {
		Name = "Backdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#030202"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 1,
	}, gui)
	tween(backdrop, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = targetDim,
	})

	-- Floating center wrapper (100% transparent — ZERO card wall / phone box behind flame & digit!)
	local stageW, stageH = 356, 488
	local root = create("Frame", {
		Name = "StreakFloatingRoot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(stageW, stageH),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, gui)

	local rootScale = create("UIScale", { Scale = 0.86 }, root)
	local baseScale = 1
	local function updateScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			baseScale = 1
			return
		end
		local vp = cam.ViewportSize
		local sx = (vp.X - 28) / stageW
		local sy = (vp.Y - 28) / stageH
		baseScale = math.clamp(math.min(sx, sy, 1.12), 0.48, 1.12)
		if not closing then
			rootScale.Scale = baseScale
		end
	end
	updateScale()
	if Workspace.CurrentCamera then
		maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end
	rootScale.Scale = baseScale * 0.82
	tween(rootScale, T.Spring or TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = baseScale })
	tween(root, TweenInfo.new(0.40, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) })

	-- 1) Optional floating top header pill (subtle, transparent floating text or milestone pill)
	local mBadgeTxt = cfg.Badge or milestoneLabel(info.Streak, info.IsNewRecord)
	if mBadgeTxt and mBadgeTxt ~= "" then
		local bw = math.clamp(math.floor(#tostring(mBadgeTxt) * 6.4 + 28), 88, 196)
		local mb = create("Frame", {
			Name = "MilestoneBadge",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -10),
			Size = UDim2.fromOffset(bw, 22),
			BackgroundColor3 = Color3.fromHex("#0A0A0A"),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ZIndex = 20,
		}, root)
		corner(mb, 99)
		stroke(mb, pal.ringColor, 1, 0.32)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(mBadgeTxt),
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			TextColor3 = pal.auraHot,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 21,
		}, mb)
	elseif cfg.HeaderTitle and cfg.HeaderTitle ~= "" then
		label({
			Name = "HeaderTitle",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -10),
			Size = UDim2.new(1, 0, 0, 20),
			Text = tostring(cfg.HeaderTitle),
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#F2F2F2"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 20,
		}, root)
	end

	-- 2) Layered Volumetric Animated Glowing Pure-Instance Flame
	local flame = buildVolumetricFlame(root, pal, 6)

	-- Shockwave burst helper
	local function spawnShockwave(maxScale, dur, startTrans)
		if not alive or not flame.fxLayer.Parent then
			return
		end
		local ring = create("Frame", {
			Name = "ShockRing",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(72, 72),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 17,
		}, flame.fxLayer)
		corner(ring, 999)
		local rStroke = stroke(ring, pal.ringColor, 2.2, startTrans or 0.15)
		local rScale = create("UIScale", { Scale = 0.65 }, ring)
		tween(rScale, TweenInfo.new(dur or 0.72, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = maxScale or 2.6 })
		local tw = tween(rStroke, TweenInfo.new(dur or 0.72, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1, Thickness = 0.5 })
		if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
			tw.Completed:Once(function()
				if ring.Parent then
					ring:Destroy()
				end
			end)
		else
			task.delay(dur or 0.72, function()
				if ring.Parent then
					ring:Destroy()
				end
			end)
		end
	end

	-- Radial spark burst helper (on ignite + count-up flip!)
	local function spawnSparkBurst(count, speed)
		if not alive or not flame.fxLayer.Parent then
			return
		end
		local n = count or 14
		for i = 1, n do
			local ang = ((i - 1) / n) * math.pi * 2 + (math.random() - 0.5) * 0.35
			local dist = (speed or 82) * (0.55 + math.random() * 0.75)
			local sz = math.random(3, 6)
			local isDash = i % 3 == 0
			local sp = create("Frame", {
				Name = "BurstSpark",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(isDash and 2.5 or sz, isDash and (sz + 5) or sz),
				Rotation = isDash and math.deg(ang) + 90 or 0,
				BackgroundColor3 = pal.sparkColors[((i - 1) % #pal.sparkColors) + 1],
				BackgroundTransparency = 0.05,
				BorderSizePixel = 0,
				ZIndex = 19,
			}, flame.fxLayer)
			corner(sp, 99)
			local dur = 0.48 + math.random() * 0.42
			local tx = math.cos(ang) * dist
			local ty = math.sin(ang) * dist - 18
			tween(sp, TweenInfo.new(dur, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, tx, 0.5, ty),
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
			})
			task.delay(dur + 0.05, function()
				if sp.Parent then
					sp:Destroy()
				end
			end)
		end
	end

	-- Continuous rising ember spawner (pure recursive task.delay — zero while loops!)
	local function startEmberLoop()
		local function tickEmber()
			if not alive or not flame.fxLayer.Parent then
				return
			end
			local startX = (math.random() - 0.5) * 58
			local startY = 12 + (math.random() - 0.5) * 26
			local driftX = startX + (math.random() - 0.5) * 44
			local riseY = startY - (68 + math.random() * 64)
			local sz = 2 + math.random() * 3.4
			local dur = 0.95 + math.random() * 0.85
			local col = pal.sparkColors[math.random(1, #pal.sparkColors)]

			local ember = create("Frame", {
				Name = "Ember",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, startX, 0.5, startY),
				Size = UDim2.fromOffset(sz, sz),
				BackgroundColor3 = col,
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ZIndex = 18,
			}, flame.fxLayer)
			corner(ember, 99)
			tween(ember, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, driftX, 0.5, riseY),
				Size = UDim2.fromOffset(0.5, 0.5),
				BackgroundTransparency = 1,
			})
			task.delay(dur + 0.05, function()
				if ember.Parent then
					ember:Destroy()
				end
			end)
			task.delay(0.11 + math.random() * 0.12, tickEmber)
		end
		task.delay(0.08, tickEmber)
	end

	-- Organic flame breathing, sway, inner core flicker & ambient rays animation
	local flickerStep = 0
	local function startFlameAnim()
		local function tickFlicker()
			if not alive or not flame.flameBody.Parent then
				return
			end
			flickerStep += 1
			local phase = flickerStep % 4
			local sc = phase == 0 and 1.045 or (phase == 1 and 0.985 or (phase == 2 and 1.028 or 0.972))
			local rot = phase == 0 and -2.2 or (phase == 1 and 1.8 or (phase == 2 and -1.2 or 2.4))
			local dur = 0.34
			local ease = TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			tween(flame.flameScale, ease, { Scale = sc })
			tween(flame.flameBody, ease, { Rotation = rot })
			tween(flame.leftTongue, ease, { Rotation = -rot * 2.1 })
			tween(flame.rightTongue, ease, { Rotation = rot * 2.3 })
			tween(flame.midScale, ease, { Scale = phase % 2 == 0 and 1.06 or 0.94 })
			tween(flame.coreScale, ease, { Scale = phase % 2 == 0 and 0.94 or 1.07 })
			tween(flame.auraOuterSc, ease, { Scale = phase % 2 == 0 and 1.08 or 0.94 })
			tween(flame.auraMidSc, ease, { Scale = phase % 2 == 0 and 1.06 or 0.95 })
			tween(flame.auraInnerSc, ease, { Scale = phase % 2 == 0 and 1.10 or 0.92 })
			tween(flame.auraHotSc, ease, { Scale = phase % 2 == 0 and 1.12 or 0.90 })
			tween(flame.raysHolder, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
				Rotation = (flickerStep * 3.2) % 360,
			})
			for idx, dn in ipairs(flame.dashNodes) do
				local bright = (flickerStep + idx) % 2 == 0
				tween(dn.frame, ease, {
					BackgroundTransparency = bright and math.max(0.08, dn.spec.a - 0.16) or math.min(0.85, dn.spec.a + 0.28),
				})
			end
			if flickerStep % 7 == 0 then
				spawnShockwave(2.15, 0.95, 0.58)
			end
			task.delay(dur, tickFlicker)
		end
		task.delay(0.18, tickFlicker)
	end

	-- 3) Giant Glowing Streak Number flanked by horizontal wing hairlines (───  4  ───)
	local numBlock = create("Frame", {
		Name = "NumberBlock",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 166),
		Size = UDim2.new(1, 0, 0, 114),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, root)

	-- Ultra-smooth 10-layer feathered Gaussian radial glow behind digits (ZERO hard oval edge!)
	addFeatheredBloom(
		numBlock, "NumberGlow", 0.5, 0, 0, 46,
		204, 134, 10,
		pal.auraOuter, pal.auraMid, pal.auraInner,
		0.978, 0.946, 11
	)

	-- Crisp flanking tapered hairlines matching right-hand reference image
	local function makeWing(isRight)
		local w = create("Frame", {
			Name = isRight and "RightWing" or "LeftWing",
			AnchorPoint = Vector2.new(isRight and 0 or 1, 0.5),
			Position = UDim2.new(0.5, isRight and 72 or -72, 0, 44),
			Size = UDim2.fromOffset(74, 1),
			BackgroundColor3 = Color3.fromHex("#FFFFFF"),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 12,
		}, numBlock)
		create("UIGradient", {
			Rotation = isRight and 0 or 180,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.52),
				NumberSequenceKeypoint.new(0.7, 0.78),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, w)
		return w
	end
	makeWing(false)
	makeWing(true)

	local initialNum = (info.IsNewToday and info.Previous and info.Previous >= 1 and info.Previous < info.Streak)
		and info.Previous
		or info.Streak

	local numHolder = create("Frame", {
		Name = "DigitHolder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 42),
		Size = UDim2.fromOffset(160, 82),
		BackgroundTransparency = 1,
		ZIndex = 13,
	}, numBlock)
	local numScale = create("UIScale", { Scale = 1 }, numHolder)

	-- Soft drop shadow digit so it pops over bright sky/snow Roblox maps with zero solid background
	local numShadow = label({
		Name = "DigitShadow",
		Position = UDim2.fromOffset(0, 4),
		Size = UDim2.fromScale(1, 1),
		Text = tostring(initialNum),
		TextSize = 72,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Color3.fromHex("#000000"),
		TextTransparency = 0.42,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 13,
	}, numHolder)

	local numLabel = label({
		Name = "StreakNumber",
		Size = UDim2.fromScale(1, 1),
		Text = tostring(initialNum),
		TextSize = 72,
		Font = Enum.Font.GothamBlack,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
	}, numHolder)
	local numGrad = create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, pal.numTop),
			ColorSequenceKeypoint.new(0.52, pal.numMid),
			ColorSequenceKeypoint.new(1, pal.numBot),
		}),
	}, numLabel)
	local _ = numGrad

	local subText = cfg.Subtitle
		or (info.Streak == 1 and "Day Streak" or "Days Streak")
	label({
		Name = "SubtitleShadow",
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 0, 24),
		Text = tostring(subText),
		TextSize = 20,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromHex("#000000"),
		TextTransparency = 0.45,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 13,
	}, numBlock)
	local subLabel = label({
		Name = "StreakSubtitle",
		Position = UDim2.fromOffset(0, 84),
		Size = UDim2.new(1, 0, 0, 24),
		Text = tostring(subText),
		TextSize = 20,
		Font = Enum.Font.GothamBold,
		TextColor3 = pal.subtitle,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 14,
	}, numBlock)
	local _ = subLabel

	-- 4) Floating Pure-OLED-Black Weekly Calendar Pill Card (M T W T F S S)
	local cardW = 332
	local weekCard = create("Frame", {
		Name = "WeekCard",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 286),
		Size = UDim2.fromOffset(cardW, 134),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 14,
	}, root)
	corner(weekCard, 22)
	-- Pure neutral OLED black sculpted obsidian surface (R == G == B)
	create("UIGradient", {
		Name = "WeekCardGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#111111")),
			ColorSequenceKeypoint.new(0.52, Color3.fromHex("#090909")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, weekCard)
	local wcStroke = stroke(weekCard, C.pureWhite, 1.1, 0.14)
	create("UIGradient", {
		Rotation = 22,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#464646")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#363636")),
		}),
	}, wcStroke)
	Util.topHighlight(weekCard, 0.62, 16)

	local padX = 16
	local innerW = cardW - padX * 2
	local colW = innerW / 7
	local todaySerial = parseDateKey(info.Today) or daysFromCivil(getTodayCivil())
	local todayIdx = weekdayMon1(todaySerial) -- 1=Mon .. 7=Sun
	local mondaySerial = todaySerial - (todayIdx - 1)

	-- Build completed day lookup from saved history + backfill current consecutive streak ending today
	local completedSet = {}
	if type(info.History) == "table" then
		for _, dt in ipairs(info.History) do
			local ser = parseDateKey(dt)
			if ser then
				completedSet[ser] = true
			end
		end
	end
	for off = 0, math.min(info.Streak, 7) - 1 do
		completedSet[todaySerial - off] = true
	end

	-- Find contiguous streak run in this week ending on today (for connected ember pill capsule!)
	local runStart = todayIdx
	while runStart > 1 and completedSet[mondaySerial + (runStart - 2)] do
		runStart -= 1
	end

	local rowY = 44
	if todayIdx > runStart then
		local spanCols = todayIdx - runStart + 1
		local capX = padX + (runStart - 1) * colW + (colW - 32) * 0.5
		local capW = (spanCols - 1) * colW + 32
		local streakTrack = create("Frame", {
			Name = "StreakRunPill",
			Position = UDim2.fromOffset(capX, rowY - 16),
			Size = UDim2.fromOffset(capW, 32),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 15,
		}, weekCard)
		corner(streakTrack, 99)
		create("UIGradient", {
			Rotation = 0,
			Color = ColorSequence.new(pal.trackL, pal.trackR),
		}, streakTrack)
		stroke(streakTrack, pal.trackStroke, 1, 0.72)
	end

	local todayCircleScale = nil
	for i = 1, 7 do
		local daySerial = mondaySerial + (i - 1)
		local _, _, dayNum = civilFromDays(daySerial)
		local cx = padX + (i - 0.5) * colW
		local isToday = i == todayIdx
		local isDone = completedSet[daySerial] == true
		local isFuture = i > todayIdx

		-- Day letter header (M T W T F S S)
		label({
			Name = "Dow_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(cx, 18),
			Size = UDim2.fromOffset(24, 14),
			Text = DAY_LETTERS[i],
			TextSize = 10,
			Font = isToday and F.Bold or F.Medium,
			TextColor3 = isToday and C.pureWhite or Color3.fromHex("#A3A3A3"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 16,
		}, weekCard)

		if isToday then
			-- Feathered 6-layer Gaussian fire halo behind today's checkmark circle
			addFeatheredBloom(
				weekCard, "TodayHalo", 0, 0, cx, rowY,
				50, 50, 6,
				pal.auraOuter, pal.auraMid, pal.auraHot,
				0.945, 0.80, 16
			)

			local circ = create("Frame", {
				Name = "TodayCircle",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, rowY),
				Size = UDim2.fromOffset(30, 30),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 17,
			}, weekCard)
			corner(circ, 999)
			create("UIGradient", {
				Rotation = 135,
				Color = ColorSequence.new(pal.activeTop, pal.activeBot),
			}, circ)
			stroke(circ, pal.auraHot, 1, 0.45)
			todayCircleScale = create("UIScale", { Scale = 0.5 }, circ)
			buildCheckmark(circ, 13, C.pureWhite, 18)
		elseif isDone then
			-- Completed streak day: crisp white checkmark inside connected ember capsule
			local slot = create("Frame", {
				Name = "DoneDay_" .. i,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, rowY),
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = pal.trackL,
				BackgroundTransparency = (i >= runStart and i <= todayIdx) and 1 or 0.15,
				BorderSizePixel = 0,
				ZIndex = 17,
			}, weekCard)
			corner(slot, 999)
			buildCheckmark(slot, 11, C.pureWhite, 18)
		elseif isFuture then
			-- Upcoming day: subtle dark circular pill with date number
			local pill = create("Frame", {
				Name = "FutureDay_" .. i,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, rowY),
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = Color3.fromHex("#181818"),
				BorderSizePixel = 0,
				ZIndex = 16,
			}, weekCard)
			corner(pill, 999)
			stroke(pill, Color3.fromHex("#262626"), 1, 0.35)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = tostring(dayNum),
				TextSize = 10,
				Font = F.Medium,
				TextColor3 = Color3.fromHex("#C8C8C8"),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 17,
			}, pill)
		else
			-- Past missed day: minimalist bare date numeral (matches reference "5")
			label({
				Name = "MissedDay_" .. i,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, rowY),
				Size = UDim2.fromOffset(26, 26),
				Text = tostring(dayNum),
				TextSize = 10,
				Font = F.Medium,
				TextColor3 = Color3.fromHex("#8F8F8F"),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 16,
			}, weekCard)
		end
	end

	-- Hairline divider inside OLED weekly card
	create("Frame", {
		Name = "CardDivider",
		Position = UDim2.fromOffset(padX, 72),
		Size = UDim2.new(1, -padX * 2, 0, 1),
		BackgroundColor3 = Color3.fromHex("#1F1F1F"),
		BorderSizePixel = 0,
		ZIndex = 15,
	}, weekCard)

	-- Bottom motivational copy + mini flame glyph
	local msgRow = create("Frame", {
		Name = "MessageRow",
		Position = UDim2.fromOffset(padX, 82),
		Size = UDim2.new(1, -padX * 2, 0, 40),
		BackgroundTransparency = 1,
		ZIndex = 16,
	}, weekCard)
	buildMiniFlame(msgRow, Color3.fromHex("#C4C4C4"), 17)
	local msgText = tostring(cfg.Message or defaultMessage(info.Streak, info.IsNewRecord, info.Broken))
	label({
		Name = "MessageText",
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -26, 1, 0),
		Text = msgText,
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#B4B4B4"),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 17,
	}, msgRow)

	-- 5) Floating Pure-OLED-Black "Continue  >" Capsule Pill Button
	local btnText = tostring(cfg.ButtonText or "Continue")
	local continueBtn = create("TextButton", {
		Name = "ContinueButton",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 434),
		Size = UDim2.fromOffset(cardW, 46),
		BackgroundColor3 = C.pureWhite,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 16,
	}, root)
	corner(continueBtn, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#121212")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, continueBtn)
	local btnStroke = stroke(continueBtn, C.pureWhite, 1.25, 0.14)
	create("UIGradient", {
		Rotation = 16,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#B0B0B0")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#3A3A3A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#8C8C8C")),
		}),
	}, btnStroke)
	local btnScale = create("UIScale", { Scale = 1 }, continueBtn)

	label({
		Name = "BtnLabel",
		Position = UDim2.fromOffset(-7, 0),
		Size = UDim2.fromScale(1, 1),
		Text = btnText,
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 17,
	}, continueBtn)
	local chevOffset = math.clamp(math.floor(#btnText * 3.8 + 10), 28, 76)
	buildChevronRight(continueBtn, chevOffset, 10, C.pureWhite, 17)

	-- Controller handle
	local closedSignal = Util.Signal.new()
	local handle = {
		Gui = gui,
		Info = info,
		Closed = closedSignal,
	}

	function handle:Close(instant)
		if closing then
			return
		end
		closing = true
		alive = false
		maid:Destroy()
		local function finalize()
			if gui.Parent then
				gui:Destroy()
			end
			closedSignal:Fire(info)
			if type(cfg.OnContinue) == "function" then
				task.spawn(cfg.OnContinue, info)
			end
		end
		if instant then
			finalize()
			return
		end
		Util.playSound("close")
		tween(rootScale, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = baseScale * 0.86 })
		tween(root, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 0.5, -18) })
		local tw = tween(backdrop, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
		if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
			tw.Completed:Once(finalize)
		else
			finalize()
		end
	end
	function handle:Destroy()
		self:Close(true)
	end
	function handle:IsOpen()
		return alive and not closing and gui.Parent ~= nil
	end

	continueBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(btnStroke, T.Fast, { Transparency = 0 })
		tween(btnScale, T.Fast, { Scale = 1.02 })
	end)
	continueBtn.MouseLeave:Connect(function()
		tween(btnStroke, T.Fast, { Transparency = 0.14 })
		tween(btnScale, T.Fast, { Scale = 1 })
	end)
	continueBtn.MouseButton1Down:Connect(function()
		tween(btnScale, T.Press, { Scale = 0.95 })
	end)
	continueBtn.MouseButton1Up:Connect(function()
		tween(btnScale, T.Spring or T.Fast, { Scale = 1 })
	end)
	continueBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		handle:Close()
	end)

	if cfg.DismissOnBackdrop == true then
		backdrop.MouseButton1Click:Connect(function()
			handle:Close()
		end)
	end

	maid:Give(UserInputService.InputBegan:Connect(function(inp, processed)
		if processed then
			return
		end
		if inp.KeyCode == Enum.KeyCode.Escape or inp.KeyCode == Enum.KeyCode.Return or inp.KeyCode == Enum.KeyCode.Space then
			handle:Close()
		end
	end))

	-- Launch entrance choreography (ignition sound, shockwave, burst sparks, count-up flip, live embers!)
	if cfg.Sound ~= false then
		Util.playSound("open")
	end
	spawnShockwave(2.5, 0.72, 0.18)
	spawnSparkBurst(14, 78)
	startEmberLoop()
	startFlameAnim()

	-- Pop today's glowing checkmark badge
	if todayCircleScale then
		task.delay(0.22, function()
			if alive and todayCircleScale.Parent then
				tween(todayCircleScale, T.Spring or TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			end
		end)
	end

	-- Dramatic count-up tick animation (prev -> streak) when advancing daily streak!
	if initialNum < info.Streak then
		task.delay(0.42, function()
			if not alive or not numLabel.Parent then
				return
			end
			if cfg.Sound ~= false then
				Util.playSound("success")
			end
			numScale.Scale = 0.58
			numLabel.Text = tostring(info.Streak)
			numShadow.Text = tostring(info.Streak)
			tween(numScale, T.Spring or TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			spawnShockwave(2.85, 0.78, 0.10)
			spawnSparkBurst(18, 102)
		end)
	elseif todayCircleScale then
		todayCircleScale.Scale = 1
	end

	-- Optional AutoDismiss timeout
	if type(cfg.AutoDismiss) == "number" and cfg.AutoDismiss > 0 then
		task.delay(cfg.AutoDismiss, function()
			if alive then
				handle:Close()
			end
		end)
	end

	return handle, info
end

return Streak
end)

-- ============================================================================
-- [9/9] Module: Library (source: Library.lua)
-- ============================================================================
__register("Library", function(script, require)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Theme = require(script.Theme)
local Util = require(script.Util)
local Icons = require(script.Icons)
local TabsBar = require(script.TabsBar)
local Elements = require(script.Elements)
local Charts = require(script.Charts)
local Widgets = require(script.Widgets)
local Streak = require(script.Streak)

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween
local S = Theme.Sizes
local R = Theme.Radius

local create, tween, label, corner, stroke, padding =
	Util.create, Util.tween, Util.label, Util.corner, Util.stroke, Util.padding

local Library = {}
Library.Icons = Icons
Library.Theme = Theme
Library.TabsBar = TabsBar
Library.Charts = Charts
Library.Widgets = Widgets
Library.Streak = Streak
Library.Sound = Util.Sound
Library.Version = "3.11.0"
Library.ActiveWindows = {}

-- Cross-executor safe clipboard helper
function Library:CopyToClipboard(text)
	local str = tostring(text or "")
	local ok = false
	if type(setclipboard) == "function" then
		ok = pcall(setclipboard, str)
	elseif type(toclipboard) == "function" then
		ok = pcall(toclipboard, str)
	elseif type(Clipboard) == "table" and type(Clipboard.set) == "function" then
		ok = pcall(Clipboard.set, str)
	end
	return ok
end

-- Safe executor name detector
function Library:GetExecutorName()
	local name = nil
	if type(identifyexecutor) == "function" then
		local ok, res = pcall(identifyexecutor)
		if ok and res and tostring(res) ~= "" then
			name = tostring(res)
		end
	elseif type(getexecutorname) == "function" then
		local ok, res = pcall(getexecutorname)
		if ok and res and tostring(res) ~= "" then
			name = tostring(res)
		end
	end
	if not name then
		local isStudio = false
		pcall(function()
			isStudio = RunService:IsStudio()
		end)
		name = isStudio and "Roblox Studio" or "Unknown"
	end
	return name
end

local function sanitizeKeyId(id)
	local s = tostring(id or "default"):gsub("[^%w_%-]", "_")
	return s == "" and "default" or s:sub(1, 64)
end

local function getKeyMemStore()
	local env = nil
	pcall(function()
		if type(getgenv) == "function" then
			env = getgenv()
		end
	end)
	if type(env) == "table" then
		env.__TestLibKeyStore = env.__TestLibKeyStore or {}
		return env.__TestLibKeyStore
	end
	Library._keyMemStore = Library._keyMemStore or {}
	return Library._keyMemStore
end

local function readSavedKey(id, folder)
	local safe = sanitizeKeyId(id)
	local dir = tostring(folder or "TestLibKeys")
	local path = dir .. "/" .. safe .. ".txt"
	local okFs, val = pcall(function()
		if type(isfile) == "function" and type(readfile) == "function" and isfile(path) then
			return readfile(path)
		end
		return nil
	end)
	if okFs and type(val) == "string" and val ~= "" then
		return val
	end
	return getKeyMemStore()[safe]
end

local function writeSavedKey(id, keyStr, folder)
	local safe = sanitizeKeyId(id)
	getKeyMemStore()[safe] = tostring(keyStr)
	local dir = tostring(folder or "TestLibKeys")
	local path = dir .. "/" .. safe .. ".txt"
	pcall(function()
		if type(writefile) == "function" then
			if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(dir) then
				makefolder(dir)
			end
			writefile(path, tostring(keyStr))
		end
	end)
end

function Library:ClearSavedKey(id, folder)
	local safe = sanitizeKeyId(id)
	getKeyMemStore()[safe] = nil
	local dir = tostring(folder or "TestLibKeys")
	local path = dir .. "/" .. safe .. ".txt"
	pcall(function()
		if type(isfile) == "function" and type(delfile) == "function" and isfile(path) then
			delfile(path)
		end
	end)
end

-- Built-in floating pure-OLED Key System / Access Gate overlay (zero app background wall!)
function Library:PromptKey(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	local storageId = cfg.Id or cfg.StorageKey or cfg.Title or "lunor_key"
	local folder = cfg.Folder or "TestLibKeys"
	local saveKey = cfg.SaveKey ~= false
	local maxAttempts = tonumber(cfg.MaxAttempts) or 0
	local accent = typeof(cfg.Accent) == "Color3" and cfg.Accent
		or (type(cfg.Accent) == "string" and Color3.fromHex(cfg.Accent))
		or C.violet

	local function checkKey(candidate)
		local trimmed = tostring(candidate or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed == "" then
			return false, "Please enter your access key."
		end
		if type(cfg.Validate) == "function" then
			local ok, valid, msg = pcall(cfg.Validate, trimmed)
			if not ok then
				return false, "Validation error: " .. tostring(valid)
			end
			return valid == true, msg
		end
		if type(cfg.Key) == "string" then
			if trimmed == cfg.Key then
				return true, "Access granted!"
			end
			return false, "Invalid key. Check spelling and try again."
		end
		if type(cfg.Keys) == "table" or type(cfg.Key) == "table" then
			local list = cfg.Keys or cfg.Key
			for _, k in ipairs(list) do
				if trimmed == tostring(k) then
					return true, "Access granted!"
				end
			end
			return false, "Invalid key. Please try again."
		end
		return true, "Access granted!"
	end

	-- Auto-skip if a saved key is already valid (unless Force = true)
	if saveKey and not cfg.Force then
		local saved = readSavedKey(storageId, folder)
		if saved and saved ~= "" then
			local okSaved = checkKey(saved)
			if okSaved then
				if type(cfg.OnSuccess) == "function" then
					task.spawn(cfg.OnSuccess, saved, true)
				end
				return nil, saved
			end
		end
	end

	local parent = cfg.Parent
	if not parent then
		pcall(function()
			if type(gethui) == "function" then
				parent = gethui()
			end
		end)
	end
	if not parent then
		local lp = Players.LocalPlayer
		if lp then
			parent = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui")
		else
			pcall(function()
				parent = game:GetService("CoreGui")
			end)
		end
	end
	local existing = parent and parent:FindFirstChild(cfg.Name or "TestLibKeyGate")
	if existing then
		existing:Destroy()
	end

	local maid = Util.Maid.new()
	local alive = true
	local attempts = 0
	local verified = false

	local gui = create("ScreenGui", {
		Name = cfg.Name or "TestLibKeyGate",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = cfg.DisplayOrder or 96,
	}, parent)

	local dim = create("TextButton", {
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 1,
	}, gui)
	local targetDim = cfg.BackdropTransparency ~= nil and math.clamp(cfg.BackdropTransparency, 0, 1) or 0.72
	tween(dim, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = targetDim })

	local cardW = 368
	local cardH = cfg.GetKeyUrl and 262 or 252
	local shell = create("Frame", {
		Name = "KeyCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(cardW, cardH),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, gui)
	corner(shell, 22)
	create("UIGradient", {
		Name = "KeyCardGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#121212")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#090909")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, shell)
	local shellStroke = stroke(shell, C.pureWhite, 1.15, 0.08)
	create("UIGradient", {
		Rotation = 25,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#4C4C4C")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#3A3A3A")),
		}),
	}, shellStroke)

	-- Soft feathered radial shadow under key card
	local topRim = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(0.76, 0, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, shell)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.68),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topRim)

	local scale = create("UIScale", { Scale = 0.88 }, shell)
	local function updateGateScale()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = math.clamp(math.min((vp.X - 28) / cardW, (vp.Y - 28) / cardH, 1.06), 0.56, 1.06)
		scale.Scale = s
	end
	updateGateScale()
	local targetScale = scale.Scale
	scale.Scale = targetScale * 0.86
	tween(scale, T.Spring or TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale })
	tween(shell, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) })
	Util.playSound("open")

	-- Close 'X' button (if Dismissible ~= false)
	local handle = { Gui = gui, Closed = Util.Signal.new() }
	function handle:IsOpen()
		return alive
	end
	function handle:Close(instant, fromSuccess)
		if not alive then
			return
		end
		alive = false
		maid:Destroy()
		if not fromSuccess and type(cfg.OnCancel) == "function" then
			task.spawn(cfg.OnCancel)
		end
		handle.Closed:Fire(verified)
		if instant then
			if gui.Parent then
				gui:Destroy()
			end
		else
			tween(dim, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
			local tw = tween(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = targetScale * 0.88 })
			if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
				tw.Completed:Once(function()
					if gui.Parent then
						gui:Destroy()
					end
				end)
			else
				if gui.Parent then
					gui:Destroy()
				end
			end
		end
	end
	function handle:Destroy()
		self:Close(true, verified)
	end

	if cfg.Dismissible ~= false then
		local xBtn = create("TextButton", {
			Name = "CloseKeyGate",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 14),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Color3.fromHex("#141414"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 14,
		}, shell)
		corner(xBtn, 99)
		stroke(xBtn, Color3.fromHex("#2B2B2B"), 1)
		Icons.create(xBtn, "close", 11, C.textSoft, UDim2.fromScale(0.5, 0.5), 15)
		xBtn.MouseButton1Click:Connect(function()
			Util.playSound("close")
			handle:Close(false, false)
		end)
	end

	-- Icon medallion
	local medal = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 22),
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, shell)
	corner(medal, 14)
	create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#1E1E1E")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0C0C0C")),
		}),
	}, medal)
	local medalStroke = stroke(medal, accent:Lerp(C.pureWhite, 0.2), 1.15, 0.25)
	Icons.create(medal, cfg.Icon or "key", 20, C.pureWhite, UDim2.fromScale(0.5, 0.5), 13)

	label({
		Position = UDim2.new(0, 22, 0, 78),
		Size = UDim2.new(1, -44, 0, 22),
		Text = tostring(cfg.Title or "Key Verification"),
		TextSize = 15,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 12,
	}, shell)
	label({
		Position = UDim2.new(0, 26, 0, 100),
		Size = UDim2.new(1, -52, 0, 28),
		Text = tostring(cfg.Subtitle or "Enter your daily access key to continue."),
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#9E9E9E"),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 12,
	}, shell)

	-- Pure OLED input box
	local inputWell = create("Frame", {
		Name = "KeyInputWell",
		Position = UDim2.new(0, 22, 0, 138),
		Size = UDim2.new(1, -44, 0, 38),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 12,
	}, shell)
	corner(inputWell, 11)
	local inputStroke = stroke(inputWell, Color3.fromHex("#2A2A2A"), 1.1)

	local submitFn
	local keyBox = create("TextBox", {
		Name = "KeyInput",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(cfg.Default or ""),
		PlaceholderText = tostring(cfg.Placeholder or "Paste your key (e.g. LUNOR-2026)"),
		PlaceholderColor3 = Color3.fromHex("#5C5C5C"),
		TextColor3 = C.pureWhite,
		TextSize = 12,
		Font = Enum.Font.Code,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
	}, inputWell)
	keyBox.Focused:Connect(function()
		tween(inputStroke, T.Fast, { Color = accent:Lerp(C.pureWhite, 0.2) })
	end)
	keyBox.FocusLost:Connect(function(enterPressed)
		tween(inputStroke, T.Fast, { Color = Color3.fromHex("#2A2A2A") })
		if enterPressed and alive then
			submitFn()
		end
	end)

	local statusLbl = label({
		Name = "KeyStatus",
		Position = UDim2.new(0, 24, 0, 180),
		Size = UDim2.new(1, -48, 0, 16),
		Text = cfg.Note and tostring(cfg.Note) or "",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = Color3.fromHex("#888888"),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 12,
	}, shell)

	-- Button row
	local btnRow = create("Frame", {
		Position = UDim2.new(0, 22, 1, -54),
		Size = UDim2.new(1, -44, 0, 36),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, shell)

	local hasGetKey = cfg.GetKeyUrl ~= nil and tostring(cfg.GetKeyUrl) ~= ""
	if hasGetKey then
		local getBtn = create("TextButton", {
			Name = "GetKeyButton",
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.new(0.42, -4, 1, 0),
			BackgroundColor3 = Color3.fromHex("#111111"),
			AutoButtonColor = false,
			Text = tostring(cfg.GetKeyText or "Get Key"),
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#E0E0E0"),
			BorderSizePixel = 0,
			ZIndex = 13,
		}, btnRow)
		corner(getBtn, 99)
		stroke(getBtn, Color3.fromHex("#303030"), 1)
		getBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			Library:CopyToClipboard(cfg.GetKeyUrl)
			statusLbl.Text = "Key link copied to clipboard!"
			statusLbl.TextColor3 = Color3.fromHex("#93C5FD")
		end)
	end

	local verifyBtn = create("TextButton", {
		Name = "VerifyKeyButton",
		Position = hasGetKey and UDim2.new(0.42, 4, 0, 0) or UDim2.fromScale(0, 0),
		Size = hasGetKey and UDim2.new(0.58, -4, 1, 0) or UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		AutoButtonColor = false,
		Text = tostring(cfg.VerifyText or "Verify Access"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, btnRow)
	corner(verifyBtn, 99)
	create("UIGradient", {
		Rotation = 18,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, accent:Lerp(C.pureWhite, 0.14)),
			ColorSequenceKeypoint.new(1, accent:Lerp(Color3.fromHex("#000000"), 0.22)),
		}),
	}, verifyBtn)
	stroke(verifyBtn, C.pureWhite, 1, 0.45)

	local function shakeCard()
		local offsets = { -9, 9, -6, 6, -3, 0 }
		for i, ox in ipairs(offsets) do
			task.delay((i - 1) * 0.04, function()
				if alive and shell.Parent then
					tween(shell, TweenInfo.new(0.038, Enum.EasingStyle.Sine), { Position = UDim2.new(0.5, ox, 0.5, 0) })
				end
			end)
		end
	end

	submitFn = function()
		if not alive or verified then
			return
		end
		local candidate = keyBox.Text
		local ok, msg = checkKey(candidate)
		if ok then
			verified = true
			if saveKey then
				writeSavedKey(storageId, candidate:gsub("^%s+", ""):gsub("%s+$", ""), folder)
			end
			Util.playSound("success")
			statusLbl.Text = tostring(msg or "Access granted!")
			statusLbl.TextColor3 = Color3.fromHex("#86EFAC")
			tween(inputStroke, T.Fast, { Color = C.green })
			tween(medalStroke, T.Fast, { Color = C.green })
			if type(cfg.OnSuccess) == "function" then
				task.spawn(cfg.OnSuccess, candidate:gsub("^%s+", ""):gsub("%s+$", ""), false)
			end
			task.delay(0.32, function()
				if alive then
					handle:Close(false, true)
				end
			end)
		else
			attempts += 1
			Util.playSound("error")
			local suffix = (maxAttempts > 0) and string.format(" (%d/%d)", attempts, maxAttempts) or ""
			statusLbl.Text = tostring(msg or "Invalid key.") .. suffix
			statusLbl.TextColor3 = Color3.fromHex("#FCA5A5")
			tween(inputStroke, T.Fast, { Color = C.red })
			shakeCard()
			if maxAttempts > 0 and attempts >= maxAttempts then
				task.delay(0.45, function()
					if alive then
						handle:Close(false, false)
					end
				end)
			end
		end
	end

	verifyBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		submitFn()
	end)

	maid:Give(UserInputService.InputBegan:Connect(function(inp, processed)
		if processed or not alive then
			return
		end
		if inp.KeyCode == Enum.KeyCode.Escape and cfg.Dismissible ~= false then
			handle:Close(false, false)
		end
	end))

	handle.Submit = submitFn
	handle.Input = keyBox
	return handle
end

function Library:ShowStreak(cfg)
	return Streak.Show(cfg)
end

function Library:GetStreakInfo(key, folder)
	return Streak.GetInfo(key, folder)
end

function Library:RecordDailyStreak(key, folder, customToday)
	return Streak.RecordDaily(key, folder, customToday)
end

function Library:ResetStreak(key, folder)
	return Streak.Reset(key, folder)
end

local function getGlobalRegistry()
	local env = nil
	pcall(function()
		if type(getgenv) == "function" then
			env = getgenv()
		end
	end)
	if type(env) ~= "table" then
		pcall(function()
			if type(shared) == "table" then
				env = shared
			end
		end)
	end
	if type(env) ~= "table" then
		return Library.ActiveWindows
	end
	if type(env.__TestLibActiveWindows) ~= "table" then
		env.__TestLibActiveWindows = {}
	end
	return env.__TestLibActiveWindows
end

function Library:DestroyAll()
	local reg = getGlobalRegistry()
	for k, win in pairs(reg) do
		reg[k] = nil
		if type(win) == "table" and type(win.Destroy) == "function" then
			pcall(win.Destroy, win)
		end
	end
	for k, win in pairs(Library.ActiveWindows) do
		Library.ActiveWindows[k] = nil
		if type(win) == "table" and type(win.Destroy) == "function" then
			pcall(win.Destroy, win)
		end
	end
end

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

local function setShown(group, shown, slideY, slideX)
	if group:GetAttribute("Shown") == shown then
		return
	end
	group:SetAttribute("Shown", shown)
	if shown then
		group.Visible = true
		group.Position = UDim2.fromOffset(slideX or 0, slideY or 0)
		tween(group, T.Smooth or T.Slow, { GroupTransparency = 0, Position = UDim2.new() })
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

local function createScroller(parent, pad)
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
		ClipsDescendants = true,
	}, parent)
	padding(scroller, pad[1], pad[2], pad[3], pad[4])
	return scroller
end

function Library:CreateWindow(config)
	return Window.new(config or {})
end

function Library:CreateTabsBar(config)
	return TabsBar.new(config or {})
end

function Window.new(config)
	if type(config.Theme) == "table" then
		Theme.Apply(config.Theme)
	end

	local self = setmetatable({}, Window)
	local lp = Players.LocalPlayer
	local displayName = (lp and (lp.DisplayName or lp.Name)) or "Developer"

	self.Title = config.Title or "Lunor UI"
	self.Greeting = config.Greeting or ("Welcome Back, " .. displayName)
	self.Size = config.Size or Vector2.new(1180, 760)
	self.ToggleKey = config.ToggleKey
	self.sidebarOpen = config.SidebarOpen ~= false
	self.maid = Util.Maid.new()
	self.Hover = Util.newHover()
	self.TabChanged = Util.Signal.new()
	self.NavChanged = Util.Signal.new()
	self.VisibilityChanged = Util.Signal.new()
	self.Flags = {}
	self._flagListeners = {}
	self._loops = {}
	self._destroyed = false
	self._locked = false
	self._accentColor = typeof(config.AccentColor) == "Color3" and config.AccentColor
		or (type(config.AccentColor) == "string" and Color3.fromHex(config.AccentColor))
		or C.violet
	self._floatingMode = config.FloatingButton == nil and "WhenHidden" or config.FloatingButton
	self._floatingStyle = tostring(config.FloatingStyle or (config.FloatingCompact and "orb" or "island")):lower()
	self._floatingSnap = config.FloatingSnap ~= false
	self._floatingIcon = config.FloatingIcon or "lunor"
	self._floatingText = config.FloatingText
	self._floatingBadge = config.FloatingBadge
	self._floatingShowKey = config.FloatingShowKey ~= false
	self._floatingShowStreak = config.FloatingShowStreak ~= false
	self._floatingCustomPos = config.FloatingPosition
	self._savedContainerPos = UDim2.fromScale(0.5, 0.5)
	self.navs = {}
	self.navsById = {}
	self.tabsById = {}
	self.searchIndex = {}
	self.notifHistory = {}
	self.unreadNotifs = 0
	self.tabCounter = 0
	self.notifyCounter = 0
	self.activeNav = nil
	self.activeTab = nil
	self.activePopover = nil
	self._commands = {}
	self._keybinds = {}
	self._userScale = math.clamp(tonumber(config.Scale) or 1, 0.65, 1.45)

	-- Re-execute singleton guard (cleanly unloads previous mounted window + loops)
	local uniqueId = tostring(config.UniqueId or config.Name or self.Title or "LunorUILibrary")
	self._uniqueId = uniqueId
	local reg = getGlobalRegistry()
	if config.ReplaceExisting ~= false then
		local prev = reg[uniqueId] or Library.ActiveWindows[uniqueId]
		if prev and prev ~= self and type(prev.Destroy) == "function" then
			pcall(prev.Destroy, prev)
		end
	end
	reg[uniqueId] = self
	Library.ActiveWindows[uniqueId] = self

	local parent = config.Parent or lp:WaitForChild("PlayerGui")
	local name = config.Name or "LunorUILibrary"
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end

	self.Gui = create("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		AutoLocalize = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 10,
	}, parent)

	self.TabChangedEvent = create("BindableEvent", { Name = "TabChanged" }, self.Gui)
	self.NavChangedEvent = create("BindableEvent", { Name = "NavChanged" }, self.Gui)

	local container = create("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		BackgroundColor3 = C.window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	corner(container, R.Window)
	stroke(container, C.border, 1)
	self.Container = container

	local uiScale = create("UIScale", { Scale = 1 }, container)
	self._baseScale = 1
	self._visible = true
	local function updateScale()
		local cam = Workspace.CurrentCamera
		local autoScale = 1
		if cam then
			local viewport = cam.ViewportSize
			autoScale = math.min((viewport.X - 24) / self.Size.X, (viewport.Y - 24) / self.Size.Y, 1.25)
		end
		self._autoScale = math.max(autoScale, 0.35)
		self._baseScale = math.clamp(self._autoScale * (self._userScale or 1), 0.35, 1.65)
		if self._visible then
			uiScale.Scale = self._baseScale
		end
	end
	self._updateScale = updateScale
	updateScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end
	self.UIScale = uiScale

	-- Smooth entrance animation on initial mount
	uiScale.Scale = self._baseScale * 0.94
	tween(uiScale, T.Spring or T.Smooth, { Scale = self._baseScale })
	tween(container, T.Smooth or T.Slow, { Position = UDim2.fromScale(0.5, 0.5) })

	-- Configure subtle UI Sound Engine from window options
	if config.Sounds ~= nil then
		Util.Sound.setEnabled(config.Sounds)
	end
	if config.SoundVolume ~= nil then
		Util.Sound.setVolume(config.SoundVolume)
	end
	if config.SoundPreset ~= nil then
		Util.Sound.setPreset(config.SoundPreset)
	end
	if type(config.SoundPack) == "table" then
		Util.Sound.setOverrides(config.SoundPack)
	end

	-- Compact floating obsidian-glass toast notification stack (defaults to BottomRight)
	self._notifyPosition = config.NotifyPosition or "BottomRight"
	self._activeToasts = {}
	self.NotifyHolder = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.new(0, 248, 1, -24),
		BackgroundTransparency = 1,
		ZIndex = 40,
	}, self.Gui)
	self._notifyLayout = create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}, self.NotifyHolder)
	local notifyScale = create("UIScale", { Scale = 1 }, self.NotifyHolder)
	local function updateNotifyScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		notifyScale.Scale = math.clamp((cam.ViewportSize.X - 24) / 310, 0.72, 0.96)
	end
	updateNotifyScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateNotifyScale))
	end
	self:SetNotifyPosition(self._notifyPosition)

	-- Mount custom 2-column TabsBar (NavigationBar capsule + TabsSidebar card)
	local shell = TabsBar.mountShell(container, {
		OuterPad = S.OuterPad,
		Gap = S.Gap,
		NavWidth = config.NavWidth or S.Nav,
		SidebarWidth = config.SidebarWidth or S.Sidebar,
		Logo = config.Logo,
		LogoBackground = config.LogoBackground,
		LogoColor = config.LogoColor,
	})
	self.Shell = shell
	self.NavBar = shell.NavBar
	self.NavList = shell.NavList
	self.BottomNavList = shell.BottomNavList
	self.SidebarHolder = shell.SidebarHolder

	-- Main right-hand workspace area (Header + transparent PageHolder for sleek cards)
	local contentX = self.sidebarOpen and shell.TotalWidth or shell.CollapsedWidth
	shell.SidebarHolder.Visible = self.sidebarOpen

	local content = create("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(contentX, S.OuterPad),
		Size = UDim2.new(1, -(contentX + S.OuterPad), 1, -(S.OuterPad * 2)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
	}, container)
	self.ContentFrame = content

	-- Top Header Bar matching the modern Lunor design
	local header = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, S.Topbar),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, content)
	self.Header = header

	local dragHandle = create("TextButton", {
		Name = "DragBar",
		Size = UDim2.new(1, -310, 1, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 9,
	}, header)

	-- Sidebar collapse/expand button
	local sbBtn = create("TextButton", {
		Name = "SidebarToggle",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = C.card,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 12,
	}, header)
	corner(sbBtn, 10)
	local sbStroke = stroke(sbBtn, C.border, 1)
	local sbScale = create("UIScale", { Scale = 1 }, sbBtn)
	local sbIcon = Icons.create(sbBtn, "sidebar", 16, C.textSoft, UDim2.fromScale(0.5, 0.5), 13)
	sbBtn.MouseEnter:Connect(function()
		tween(sbBtn, T.Fast, { BackgroundColor3 = C.cardHover })
		tween(sbStroke, T.Fast, { Color = C.borderFocus })
		sbIcon.setColor(C.text, T.Fast)
	end)
	sbBtn.MouseLeave:Connect(function()
		tween(sbBtn, T.Fast, { BackgroundColor3 = C.card })
		tween(sbStroke, T.Fast, { Color = C.border })
		tween(sbScale, T.Fast, { Scale = 1 })
		sbIcon.setColor(C.textSoft, T.Fast)
	end)
	sbBtn.MouseButton1Down:Connect(function()
		tween(sbScale, T.Press, { Scale = 0.88 })
	end)
	sbBtn.MouseButton1Up:Connect(function()
		tween(sbScale, T.Spring or T.Fast, { Scale = 1 })
	end)
	sbBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self:ToggleSidebar()
	end)

	self.Breadcrumb = label({
		Name = "Breadcrumb",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 44, 0.5, 0),
		Size = UDim2.new(1, -366, 0, 32),
		Text = "",
		TextSize = 18,
		Font = F.Medium,
		RichText = true,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 11,
	}, header)

	-- Right header cluster: Pill Search + Bell button + User avatar circle
	local rightCluster = create("Frame", {
		Name = "HeaderControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(404, 38),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, header)
	Util.hlist(rightCluster, 10, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local searchPill = create("Frame", {
		Name = "SearchPill",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(216, 38),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, rightCluster)
	corner(searchPill, R.Pill)
	local searchStroke = stroke(searchPill, C.border, 1)
	Icons.create(searchPill, "search", 14, C.secondary, UDim2.new(0, 18, 0.5, 0), 13)

	local searchBox = create("TextBox", {
		Name = "SearchInput",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -86, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		PlaceholderText = config.SearchPlaceholder or "Search",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.text,
		TextSize = 12,
		Font = F.Regular,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		ZIndex = 13,
	}, searchPill)
	self.SearchBox = searchBox

	-- Quick Command Palette (Ctrl+K) pill badge inside SearchPill (1-tap on mobile & PC)
	if config.CommandPalette ~= false then
		local cmdHint = create("TextButton", {
			Name = "CommandHint",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0),
			Size = UDim2.fromOffset(42, 22),
			BackgroundColor3 = Color3.fromHex("#121212"),
			AutoButtonColor = false,
			Text = "Ctrl K",
			TextSize = 9,
			Font = Enum.Font.Code,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 14,
		}, searchPill)
		corner(cmdHint, 99)
		local cmdStroke = stroke(cmdHint, Color3.fromHex("#282828"), 1)
		cmdHint.MouseEnter:Connect(function()
			tween(cmdHint, T.Fast, { BackgroundColor3 = Color3.fromHex("#1E1E1E"), TextColor3 = C.pureWhite })
			tween(cmdStroke, T.Fast, { Color = Color3.fromHex("#444444") })
		end)
		cmdHint.MouseLeave:Connect(function()
			tween(cmdHint, T.Fast, { BackgroundColor3 = Color3.fromHex("#121212"), TextColor3 = C.secondary })
			tween(cmdStroke, T.Fast, { Color = Color3.fromHex("#282828") })
		end)
		cmdHint.MouseButton1Click:Connect(function()
			self:ToggleCommandPalette()
		end)
	end

	-- Notification bell circle button
	local bellBtn = create("TextButton", {
		Name = "NotificationsButton",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = C.card,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 12,
	}, rightCluster)
	corner(bellBtn, R.Pill)
	local bellStroke = stroke(bellBtn, C.border, 1)
	local bellScale = create("UIScale", { Scale = 1 }, bellBtn)
	local bellIcon = Icons.create(bellBtn, "bell", 16, C.textSoft, UDim2.fromScale(0.5, 0.5), 13)
	self._bellIcon = bellIcon

	local bellDot = create("Frame", {
		Name = "UnreadDot",
		Position = UDim2.new(1, -11, 0, 7),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 14,
	}, bellBtn)
	corner(bellDot, R.Pill)
	stroke(bellDot, C.card, 1.5)
	Util.pulseDot(bellDot, self.maid, 2.2)
	self._bellDot = bellDot

	bellBtn.MouseEnter:Connect(function()
		tween(bellBtn, T.Fast, { BackgroundColor3 = C.cardHover })
		tween(bellStroke, T.Fast, { Color = C.borderFocus })
		bellIcon.setColor(C.pureWhite, T.Fast)
	end)
	bellBtn.MouseLeave:Connect(function()
		tween(bellBtn, T.Fast, { BackgroundColor3 = C.card })
		tween(bellStroke, T.Fast, { Color = C.border })
		tween(bellScale, T.Fast, { Scale = 1 })
		bellIcon.setColor(C.textSoft, T.Fast)
	end)
	bellBtn.MouseButton1Down:Connect(function()
		tween(bellScale, T.Press, { Scale = 0.88 })
	end)
	bellBtn.MouseButton1Up:Connect(function()
		tween(bellScale, T.Spring or T.Fast, { Scale = 1 })
	end)

	-- User profile avatar circle button
	local avatarBtn = create("TextButton", {
		Name = "AvatarButton",
		LayoutOrder = 3,
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = Color3.fromHex("#1A1A1A"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 12,
	}, rightCluster)
	corner(avatarBtn, R.Pill)
	local avatarStroke = stroke(avatarBtn, Color3.fromHex("#363636"), 1.2, 0.1)
	local avatarScale = create("UIScale", { Scale = 1 }, avatarBtn)
	avatarBtn.MouseEnter:Connect(function()
		tween(avatarStroke, T.Fast, { Color = C.borderFocus, Transparency = 0 })
		tween(avatarScale, T.Bounce or T.Fast, { Scale = 1.05 })
	end)
	avatarBtn.MouseLeave:Connect(function()
		tween(avatarStroke, T.Fast, { Color = Color3.fromHex("#363636"), Transparency = 0.1 })
		tween(avatarScale, T.Fast, { Scale = 1 })
	end)
	avatarBtn.MouseButton1Down:Connect(function()
		tween(avatarScale, T.Press, { Scale = 0.9 })
	end)
	avatarBtn.MouseButton1Up:Connect(function()
		tween(avatarScale, T.Spring or T.Fast, { Scale = 1 })
	end)

	local avatarInitial = label({
		Size = UDim2.fromScale(1, 1),
		Text = string.upper(string.sub(displayName, 1, 1)),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 13,
	}, avatarBtn)

	if lp and lp.UserId and lp.UserId > 0 then
		local avatarImg = create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = "",
			Visible = false,
			ZIndex = 14,
		}, avatarBtn)
		corner(avatarImg, R.Pill)
		task.spawn(function()
			local ok, url, ready = pcall(
				Players.GetUserThumbnailAsync,
				Players,
				lp.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
			if ok and ready and url and url ~= "" and avatarImg.Parent then
				avatarImg.Image = url
				avatarImg.Visible = true
				avatarInitial.Visible = false
			end
		end)
	end

	-- PageHost (below Header)
	self.PageHolder = create("Frame", {
		Name = "PageHolder",
		Position = UDim2.fromOffset(0, S.Topbar + 10),
		Size = UDim2.new(1, 0, 1, -(S.Topbar + 10)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, content)

	-- Build interactive popovers (Search results, Notification log, Profile menu)
	self:_buildPopovers(container, displayName, lp and lp.Name or "developer")

	searchBox.Focused:Connect(function()
		tween(searchStroke, T.Fast, { Color = C.accentLight })
		tween(searchPill, T.Slow, { Size = UDim2.fromOffset(252, 38), BackgroundColor3 = C.cardSecondary })
		if searchBox.Text ~= "" then
			self:_showSearchResults(searchBox.Text)
		end
	end)
	searchBox.FocusLost:Connect(function()
		tween(searchStroke, T.Fast, { Color = C.border })
		tween(searchPill, T.Slow, { Size = UDim2.fromOffset(216, 38), BackgroundColor3 = C.card })
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local q = searchBox.Text
		if q == "" then
			if self.activePopover == "search" then
				self:_closePopovers()
			end
		else
			self:_showSearchResults(q)
		end
	end)

	bellBtn.MouseButton1Click:Connect(function()
		self.unreadNotifs = 0
		bellDot.Visible = false
		self:_rebuildNotifPopover()
		self:_togglePopover("notif")
	end)

	avatarBtn.MouseButton1Click:Connect(function()
		self:_togglePopover("profile")
	end)

	-- 1-tap sculpted OLED Hide/Minimize button (pairs with Dynamic Island / Orb / Pill / Notch floating dock)
	if config.MinimizeButton ~= false then
		local minBtn = create("TextButton", {
			Name = "MinimizeButton",
			LayoutOrder = 2,
			Size = UDim2.fromOffset(36, 36),
			BackgroundColor3 = C.pureWhite,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 12,
		}, rightCluster)
		corner(minBtn, R.Pill)
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#181818")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#0E0E0E")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#080808")),
			}),
		}, minBtn)
		local minStroke = stroke(minBtn, C.pureWhite, 1.05, 0.24)
		create("UIGradient", {
			Rotation = 32,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#525252")),
				ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#3A3A3A")),
			}),
		}, minStroke)
		local minRim = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 1),
			Size = UDim2.fromOffset(18, 1),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 13,
		}, minBtn)
		create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.62),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, minRim)
		local minScale = create("UIScale", { Scale = 1 }, minBtn)
		local minIcon = Icons.create(minBtn, "minimize", 15, Color3.fromHex("#BDBDBD"), UDim2.fromScale(0.5, 0.5), 14)
		self._minBtn = minBtn
		bellBtn.LayoutOrder = 3
		avatarBtn.LayoutOrder = 4

		minBtn.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(minStroke, T.Fast, { Transparency = 0.02 })
			tween(minIcon.holder, T.Fast, { Position = UDim2.new(0.5, 0, 0.5, 1.5) })
			minIcon.setColor(C.pureWhite, T.Fast)
			local keyTxt = self.ToggleKey and ("  (" .. self.ToggleKey.Name .. ")") or ""
			self:_showTooltip("Hide Window" .. keyTxt, minBtn)
		end)
		minBtn.MouseLeave:Connect(function()
			tween(minStroke, T.Fast, { Transparency = 0.24 })
			tween(minScale, T.Fast, { Scale = 1 })
			tween(minIcon.holder, T.Fast, { Position = UDim2.fromScale(0.5, 0.5) })
			minIcon.setColor(Color3.fromHex("#BDBDBD"), T.Fast)
			self:_hideTooltip(minBtn)
		end)
		minBtn.MouseButton1Down:Connect(function()
			tween(minScale, T.Press, { Scale = 0.86 })
		end)
		minBtn.MouseButton1Up:Connect(function()
			tween(minScale, T.Spring or T.Fast, { Scale = 1 })
		end)
		minBtn.MouseButton1Click:Connect(function()
			self:_hideTooltip(minBtn)
			Util.playSound("close")
			self:SetVisible(false)
		end)
	end

	-- Window dragging (header + sidebar top title strip)
	if config.Draggable ~= false then
		local function bindDrag(target)
			local dragging = false
			local startPoint = Vector2.zero
			local startPosition = container.Position

			target.InputBegan:Connect(function(input)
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

		bindDrag(dragHandle)
		local sbDrag = create("TextButton", {
			Name = "SidebarDragBar",
			Size = UDim2.new(1, 0, 0, 52),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, shell.SidebarHolder)
		bindDrag(sbDrag)
	end

	self.maid:Give(UserInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.MouseWheel
		then
			self.Hover:Refresh()
		end
	end))

	self.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and self.ToggleKey and input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end))

	if config.CommandPalette ~= false then
		local cmdKey = config.CommandKey or Enum.KeyCode.K
		self.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
			if input.KeyCode == cmdKey then
				local ctrlHeld = false
				pcall(function()
					if type(UserInputService.IsKeyDown) == "function" then
						ctrlHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
							or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
							or UserInputService:IsKeyDown(Enum.KeyCode.LeftMeta)
					end
				end)
				if ctrlHeld or (config.CommandKey and not processed) then
					self:ToggleCommandPalette()
				end
			end
		end))
	end

	-- Premium sculpted OLED Floating Minimized Dock ("island" | "orb" | "pill" | "notch")
	self:_rebuildFloatingDock()

	self:_updateBreadcrumb()

	-- Optional automatic Daily Streak GUI on script load (once per day by default!)
	if config.DailyStreak then
		local scfg = type(config.DailyStreak) == "table" and table.clone(config.DailyStreak) or {}
		if scfg.OnlyOncePerDay == nil then
			scfg.OnlyOncePerDay = true
		end
		local hideUntil = scfg.HideWindowUntilContinue == true
		local userOnContinue = scfg.OnContinue
		scfg.OnContinue = function(info)
			if hideUntil and not self._destroyed then
				self:SetVisible(true)
			end
			if type(userOnContinue) == "function" then
				userOnContinue(info)
			end
		end
		local handle, info = self:ShowStreak(scfg)
		self.StreakInfo = info
		if handle and hideUntil then
			self:SetVisible(false, true)
			if self.FloatingButton then
				self.FloatingButton.Visible = false
			end
		end
	end

	return self
end

function Window:_buildPopovers(container, displayName, userName)
	local backdrop = create("TextButton", {
		Name = "PopoverBackdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 48,
	}, container)
	backdrop.MouseButton1Click:Connect(function()
		self:_closePopovers()
	end)
	self._popoverBackdrop = backdrop
	self._popovers = {}

	-- Search popover
	local sPop = Util.card(container, {
		Name = "SearchPopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -110, 0, S.OuterPad + S.Topbar + 6),
		Size = UDim2.fromOffset(296, 244),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 52,
	}, 16, Color3.fromHex("#2B2B2B"))
	padding(sPop, 10, 10, 10, 10)
	local sList = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 53,
	}, sPop)
	Util.list(sList, 4)
	self._searchList = sList
	self._popovers.search = sPop

	-- Notifications popover (matching obsidian glass card style)
	local nPop = Util.card(container, {
		Name = "NotifPopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -56, 0, S.OuterPad + S.Topbar + 6),
		Size = UDim2.fromOffset(276, 238),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 52,
	}, 14, Color3.fromHex("#2B2B2B"), "subtle")
	Util.topHighlight(nPop, 0.68, 56)

	local nHdrBg = create("Frame", {
		Name = "HeaderBg",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Color3.fromHex("#131313"),
		BorderSizePixel = 0,
		ZIndex = 52,
	}, nPop)
	corner(nHdrBg, 14)
	create("Frame", {
		Position = UDim2.new(0, 0, 1, -14),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundColor3 = Color3.fromHex("#131313"),
		BorderSizePixel = 0,
		ZIndex = 52,
	}, nHdrBg)

	local nHdr = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 53,
	}, nPop)
	padding(nHdr, 0, 10, 0, 10)

	local nIcBox = create("Frame", {
		Name = "IconTile",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Color3.fromHex("#1E1E1E"),
		BorderSizePixel = 0,
		ZIndex = 54,
	}, nHdr)
	corner(nIcBox, 7)
	stroke(nIcBox, Color3.fromHex("#323232"), 1)
	Icons.create(nIcBox, "bell", 10, C.pureWhite, UDim2.fromScale(0.5, 0.5), 55)

	label({
		Position = UDim2.fromOffset(29, 0),
		Size = UDim2.fromOffset(82, 38),
		Text = "Notifications",
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 54,
	}, nHdr)

	local nCountPill = create("Frame", {
		Name = "CountPill",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 109, 0.5, 0),
		Size = UDim2.fromOffset(20, 15),
		BackgroundColor3 = Color3.fromHex("#1F1F1F"),
		BorderSizePixel = 0,
		ZIndex = 54,
	}, nHdr)
	corner(nCountPill, R.Pill)
	stroke(nCountPill, Color3.fromHex("#303030"), 1)
	local nCountLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "0",
		TextSize = 8,
		Font = F.Mono,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 55,
	}, nCountPill)
	self._notifCountLbl = nCountLbl

	local clearBtn = create("TextButton", {
		Name = "ClearBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(52, 20),
		BackgroundColor3 = Color3.fromHex("#1C1C1C"),
		AutoButtonColor = false,
		Text = "Clear all",
		TextSize = 9,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		ZIndex = 54,
	}, nHdr)
	corner(clearBtn, R.Pill)
	local clearStroke = stroke(clearBtn, Color3.fromHex("#2E2E2E"), 1)
	clearBtn.MouseEnter:Connect(function()
		tween(clearBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#282828"), TextColor3 = C.pureWhite })
		tween(clearStroke, T.Fast, { Color = Color3.fromHex("#424242") })
	end)
	clearBtn.MouseLeave:Connect(function()
		tween(clearBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#1C1C1C"), TextColor3 = C.textSoft })
		tween(clearStroke, T.Fast, { Color = Color3.fromHex("#2E2E2E") })
	end)
	clearBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		Util.pop(clearBtn, 0.94)
		table.clear(self.notifHistory)
		self:_rebuildNotifPopover()
	end)

	create("Frame", {
		Name = "HeaderDivider",
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#1F1F1F"),
		BorderSizePixel = 0,
		ZIndex = 54,
	}, nPop)

	local nList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 39),
		Size = UDim2.new(1, 0, 1, -39),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 53,
	}, nPop)
	padding(nList, 8, 8, 8, 8)
	Util.list(nList, 5)
	self._notifList = nList
	self._popovers.notif = nPop

	-- Profile popover
	local pPop = Util.card(container, {
		Name = "ProfilePopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -S.OuterPad, 0, S.OuterPad + S.Topbar + 6),
		Size = UDim2.fromOffset(228, 162),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 52,
	}, 16, Color3.fromHex("#2B2B2B"))
	padding(pPop, 12, 12, 12, 12)
	Util.list(pPop, 6)
	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Text = displayName,
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 53,
	}, pPop)
	label({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 14),
		Text = "@" .. userName .. " • " .. self.Title,
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 53,
	}, pPop)
	create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
		ZIndex = 53,
	}, pPop)

	local function menuItem(order, text, iconKey, fn)
		local b = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = C.cardHover,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 53,
		}, pPop)
		corner(b, 8)
		Icons.create(b, iconKey, 13, C.textSoft, UDim2.new(0, 14, 0.5, 0), 54)
		label({
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -36, 1, 0),
			Text = text,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			ZIndex = 54,
		}, b)
		b.MouseEnter:Connect(function()
			tween(b, T.Fast, { BackgroundTransparency = 0 })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundTransparency = 1 })
		end)
		b.MouseButton1Click:Connect(function()
			self:_closePopovers()
			fn()
		end)
	end

	menuItem(4, "Toggle Tabs Sidebar", "sidebar", function()
		self:ToggleSidebar()
	end)
	menuItem(5, "Print Config JSON", "save", function()
		print(self:SaveConfig())
		self:Notify({ Title = "Config Exported", Content = "Printed JSON snapshot to output.", Type = "success", Duration = 2.5 })
	end)
	menuItem(6, "Hide Window" .. (self.ToggleKey and (" (" .. self.ToggleKey.Name .. ")") or ""), "close", function()
		self:SetVisible(false)
	end)

	self._popovers.profile = pPop
end

function Window:_closePopovers()
	self.activePopover = nil
	if self._popoverBackdrop then
		self._popoverBackdrop.Visible = false
	end
	for _, pop in self._popovers do
		pop.Visible = false
	end
end

function Window:_togglePopover(key)
	if self.activePopover == key then
		Util.playSound("close")
		self:_closePopovers()
		return
	end
	self:_closePopovers()
	local pop = self._popovers[key]
	if pop then
		Util.playSound("open")
		self.activePopover = key
		self._popoverBackdrop.Visible = true
		pop.Visible = true
		local ps = pop:FindFirstChild("PopScale") or create("UIScale", { Name = "PopScale", Scale = 1 }, pop)
		ps.Scale = 0.92
		tween(ps, T.Spring or T.Fast, { Scale = 1 })
	end
end

function Window:_rebuildNotifPopover()
	Util.clearChildren(self._notifList, true)
	if self._notifCountLbl then
		self._notifCountLbl.Text = tostring(#self.notifHistory)
	end
	if #self.notifHistory == 0 then
		local empty = create("Frame", {
			Size = UDim2.new(1, 0, 0, 180),
			BackgroundTransparency = 1,
			ZIndex = 54,
		}, self._notifList)
		local ic = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, -16),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = Color3.fromHex("#161616"),
			BorderSizePixel = 0,
			ZIndex = 54,
		}, empty)
		corner(ic, 9)
		stroke(ic, Color3.fromHex("#282828"), 1)
		Icons.create(ic, "bell", 14, C.muted, UDim2.fromScale(0.5, 0.5), 55)
		label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 13),
			Size = UDim2.new(1, -20, 0, 14),
			Text = "All caught up",
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 54,
		}, empty)
		label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 28),
			Size = UDim2.new(1, -20, 0, 12),
			Text = "New alerts will appear here.",
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 54,
		}, empty)
		return
	end
	for idx = #self.notifHistory, 1, -1 do
		local n = self.notifHistory[idx]
		local card = create("Frame", {
			LayoutOrder = #self.notifHistory - idx + 1,
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundColor3 = Color3.fromHex("#141414"),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 54,
		}, self._notifList)
		corner(card, 9)
		local cStroke = stroke(card, Color3.fromHex("#232323"), 1)

		local icBox = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = n.bg or C.accentPillBg,
			BorderSizePixel = 0,
			ZIndex = 55,
		}, card)
		corner(icBox, 7)
		stroke(icBox, n.color or C.accentLight, 1, 0.52)
		Icons.create(icBox, n.icon or "sparkle", 11, n.color or C.accentLight, UDim2.fromScale(0.5, 0.5), 56)

		label({
			Position = UDim2.fromOffset(39, 7),
			Size = UDim2.new(1, -86, 0, 13),
			Text = n.title,
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 55,
		}, card)
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.fromOffset(38, 12),
			Text = n.time,
			TextSize = 8,
			Font = F.Mono,
			TextColor3 = Color3.fromHex("#6E6E6E"),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 55,
		}, card)
		label({
			Position = UDim2.fromOffset(39, 22),
			Size = UDim2.new(1, -47, 0, 12),
			Text = n.content ~= "" and n.content or "Notification",
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = Color3.fromHex("#848484"),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 55,
		}, card)

		local rowHit = create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 56,
		}, card)
		rowHit.MouseEnter:Connect(function()
			tween(card, T.Fast, { BackgroundColor3 = Color3.fromHex("#1B1B1B") })
			tween(cStroke, T.Fast, { Color = Color3.fromHex("#353535") })
		end)
		rowHit.MouseLeave:Connect(function()
			tween(card, T.Fast, { BackgroundColor3 = Color3.fromHex("#141414") })
			tween(cStroke, T.Fast, { Color = Color3.fromHex("#232323") })
		end)
	end
end

function Window:_registerSearch(kind, name, subtitle, tab)
	table.insert(self.searchIndex, {
		kind = kind,
		name = tostring(name or ""),
		subtitle = tostring(subtitle or ""),
		tab = tab,
	})
end

function Window:_showSearchResults(query)
	query = string.lower(tostring(query or ""))
	Util.clearChildren(self._searchList, true)
	local hits = {}
	for _, tab in self.tabsById do
		if not tab.destroyed then
			local hay = string.lower(tab.Name .. " " .. tab.Nav.Title)
			if string.find(hay, query, 1, true) then
				table.insert(hits, {
					title = tab.Name,
					sub = "Tab • " .. tab.Nav.Title,
					icon = tab.IconKey,
					tab = tab,
				})
			end
		end
	end
	for _, entry in self.searchIndex do
		if entry.tab and not entry.tab.destroyed then
			if string.find(string.lower(entry.name), query, 1, true) then
				table.insert(hits, {
					title = entry.name,
					sub = entry.kind .. " • " .. entry.tab.Name,
					icon = "layers",
					tab = entry.tab,
				})
			end
		end
	end
	if #hits == 0 then
		label({
			Size = UDim2.new(1, 0, 0, 48),
			Text = 'No matches for "' .. query .. '"',
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 54,
		}, self._searchList)
	else
		for i = 1, math.min(#hits, 14) do
			local h = hits[i]
			local row = create("TextButton", {
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = C.card,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 54,
			}, self._searchList)
			corner(row, 9)
			Icons.create(row, h.icon or "dot", 14, C.accentLight, UDim2.new(0, 16, 0.5, 0), 55)
			label({
				Position = UDim2.fromOffset(32, 6),
				Size = UDim2.new(1, -40, 0, 14),
				Text = h.title,
				TextSize = 11,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 55,
			}, row)
			label({
				Position = UDim2.fromOffset(32, 20),
				Size = UDim2.new(1, -40, 0, 12),
				Text = h.sub,
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 55,
			}, row)
			row.MouseEnter:Connect(function()
				tween(row, T.Fast, { BackgroundColor3 = C.cardHover })
			end)
			row.MouseLeave:Connect(function()
				tween(row, T.Fast, { BackgroundColor3 = C.card })
			end)
			row.MouseButton1Click:Connect(function()
				self:_closePopovers()
				self.SearchBox.Text = ""
				h.tab:Select()
			end)
		end
	end
	self.activePopover = "search"
	self._popoverBackdrop.Visible = true
	self._popovers.search.Visible = true
end

function Window:SetSidebarOpen(open, instant)
	open = open == true
	if self.sidebarOpen == open then
		return
	end
	self.sidebarOpen = open
	local shell = self.Shell
	local info = not instant and (T.Smooth or T.Slow) or nil
	local targetX = open and shell.TotalWidth or shell.CollapsedWidth
	local sbH = -(shell.OuterPad * 2)
	if open then
		shell.SidebarHolder.Visible = true
		if not instant then
			shell.SidebarHolder.Size = UDim2.new(0, 0, 1, sbH)
		end
		tween(shell.SidebarHolder, info, {
			Size = UDim2.new(0, shell.SidebarWidth, 1, sbH),
		})
	else
		if instant then
			shell.SidebarHolder.Size = UDim2.new(0, 0, 1, sbH)
			shell.SidebarHolder.Visible = false
		else
			local t = tween(shell.SidebarHolder, info, {
				Size = UDim2.new(0, 0, 1, sbH),
			})
			if t then
				t.Completed:Once(function(state)
					if state == Enum.PlaybackState.Completed and not self.sidebarOpen and shell.SidebarHolder.Parent then
						shell.SidebarHolder.Visible = false
					end
				end)
			end
		end
	end
	tween(self.ContentFrame, info, {
		Position = UDim2.fromOffset(targetX, shell.OuterPad),
		Size = UDim2.new(1, -(targetX + shell.OuterPad), 1, -(shell.OuterPad * 2)),
	})
	task.defer(function()
		self.Hover:Refresh()
	end)
end

function Window:ToggleSidebar()
	self:SetSidebarOpen(not self.sidebarOpen)
end

function Window:_updateBreadcrumb()
	local nav = self.activeNav
	local tab = nav and nav.activeTab
	local root = string.format('<font color="#%s">%s</font>', C.text:ToHex(), Util.escape(self.Greeting))
	if tab and not tab.HideBreadcrumb then
		self.Breadcrumb.Text = string.format(
			'%s  <font color="#%s" size="13">/</font>  <font color="#%s" size="13">%s</font>',
			root,
			C.muted:ToHex(),
			C.secondary:ToHex(),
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
		setShown(nav.Sidebar, true, 0, -10)
		for _, other in self.navs do
			other:_applyState()
		end
		self.NavChanged:Fire(nav.Id)
		self.NavChangedEvent:Fire(nav.Id)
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
			self.TabChangedEvent:Fire(target.Id)
		end
	end

	self.activeTab = target
	if target then
		setShown(target.Page, true, 12, 0)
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
		Subtitle = cfg.Subtitle,
		groups = {},
		activeTab = nil,
		hovered = false,
	}, Nav)

	local navHost = cfg.Bottom and self.BottomNavList or self.NavList
	local btnState = TabsBar.createNavButton(navHost, {
		Id = id,
		Title = nav.Title,
		Icon = cfg.Icon or "dot",
		Badge = cfg.Badge,
		BadgeColor = cfg.BadgeColor,
	}, #self.navs + 1, self.Hover, self.maid, function()
		return self.activeNav == nav
	end, function()
		self:_activate(nav)
	end, self.Shell)

	nav._btnState = btnState
	nav.Wrapper = btnState.Wrapper
	nav.Button = btnState.Button
	nav.Icon = btnState.Icon
	nav.BadgeFrame = btnState.BadgeFrame
	nav.BadgeLabel = btnState.BadgeLabel

	nav.Sidebar = createFadeGroup(self.SidebarHolder, id)
	nav.Scroller, nav.TitleLabel = TabsBar.createSidebarPanel(nav.Sidebar, nav.Title, self.Hover, self.maid, nav.Subtitle)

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

function Window:GetActiveTab()
	return self.activeTab or (self.activeNav and self.activeNav.activeTab) or nil
end

function Window:SetScale(multiplier, instant)
	self._userScale = math.clamp(tonumber(multiplier) or 1, 0.65, 1.45)
	local base = self._autoScale or 1
	self._baseScale = math.clamp(base * self._userScale, 0.35, 1.65)
	if self._visible and self.UIScale then
		if instant then
			self.UIScale.Scale = self._baseScale
		else
			tween(self.UIScale, T.Fast, { Scale = self._baseScale })
		end
	end
	return self._userScale
end

function Window:GetScale()
	return self._userScale or 1
end

function Window:Center(instant)
	if not self.Container then
		return
	end
	local goal = UDim2.fromScale(0.5, 0.5)
	self._savedContainerPos = goal
	if instant then
		self.Container.Position = goal
	else
		tween(self.Container, T.Smooth or T.Fast, { Position = goal })
	end
end

function Window:SetTitle(newTitle, newSubtitle)
	if newTitle ~= nil then
		self.Title = tostring(newTitle)
		if self.FloatingButton and self._rebuildFloatingDock then
			self:_rebuildFloatingDock()
		end
	end
	if newSubtitle ~= nil then
		self.Subtitle = tostring(newSubtitle)
	end
	self:_updateBreadcrumb()
end

function Window:SetSoundsEnabled(enabled)
	Util.Sound.setEnabled(enabled)
end

function Window:IsSoundsEnabled()
	return Util.Sound.Enabled
end

function Window:SetSoundVolume(volume)
	Util.Sound.setVolume(volume)
end

function Window:GetSoundVolume()
	return Util.Sound.Volume
end

function Window:SetSoundPreset(preset)
	Util.Sound.setPreset(preset)
end

function Window:SetSounds(overrides)
	Util.Sound.setOverrides(overrides)
end

function Window:PlaySound(name, pitchScale)
	Util.playSound(name, pitchScale)
end

function Window:SetNotifyPosition(position)
	local pos = tostring(position or "BottomRight")
	self._notifyPosition = pos
	local isLeft = pos == "TopLeft" or pos == "BottomLeft"
	local isTop = pos == "TopLeft" or pos == "TopRight"
	self.NotifyHolder.AnchorPoint = Vector2.new(isLeft and 0 or 1, isTop and 0 or 1)
	self.NotifyHolder.Position = UDim2.new(isLeft and 0 or 1, isLeft and 12 or -12, isTop and 0 or 1, isTop and 12 or -12)
	if self._notifyLayout then
		self._notifyLayout.HorizontalAlignment = isLeft and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right
		self._notifyLayout.VerticalAlignment = isTop and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
	end
end

function Window:Notify(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	self.notifyCounter += 1
	local duration = cfg.Duration ~= nil and cfg.Duration or 4
	local kind = string.lower(tostring(cfg.Type or "info"))

	-- Resolve matching obsidian-glass tone, icon, tile fill, pill tag & sound
	local fg, bg, deepCol, defaultIcon, defaultTag, soundName, isAurora =
		C.accentLight, C.accentPillBg, C.accentDeep, "sparkle", "Info", "notify", false
	if kind == "success" then
		fg, bg, deepCol, defaultIcon, defaultTag, soundName =
			C.green, C.greenPillBg, Color3.fromHex("#197B48"), "checkcircle", "Success", "success"
	elseif kind == "warning" then
		fg, bg, deepCol, defaultIcon, defaultTag, soundName =
			C.yellow, C.yellowPillBg, Color3.fromHex("#9E741B"), "alert", "Warning", "warning"
	elseif kind == "error" or kind == "danger" then
		fg, bg, deepCol, defaultIcon, defaultTag, soundName =
			C.red, C.redPillBg, Color3.fromHex("#99262B"), "close", "Error", "error"
	elseif kind == "aurora" or kind == "featured" then
		fg, bg, deepCol, defaultIcon, defaultTag, soundName, isAurora =
			Color3.fromHex("#F09CD8"), Color3.fromHex("#251624"), C.accent, "star", "Featured", "success", true
	end

	if not cfg.Silent then
		Util.playSound(soundName)
	end

	local iconKey = cfg.Icon or defaultIcon
	local tagText = cfg.Tag or defaultTag
	local clockStr = Util.formatClock()

	-- Save in notification history log
	table.insert(self.notifHistory, {
		title = cfg.Title or "Notification",
		content = cfg.Content or "",
		color = fg,
		bg = bg,
		icon = iconKey,
		tag = tagText,
		time = clockStr,
	})
	if #self.notifHistory > 25 then
		table.remove(self.notifHistory, 1)
	end
	if self.activePopover ~= "notif" then
		self.unreadNotifs += 1
		self._bellDot.Visible = true
		if self._bellIcon and self._bellIcon.holder then
			Util.wiggle(self._bellIcon.holder, 14)
		end
	else
		self:_rebuildNotifPopover()
	end

	-- Keep at most 4 simultaneous visible toasts so stack stays clean
	self._activeToasts = self._activeToasts or {}
	while #self._activeToasts >= 4 do
		local oldest = table.remove(self._activeToasts, 1)
		if oldest and oldest.Close then
			oldest:Close()
		end
	end

	local isLeft = self._notifyPosition == "TopLeft" or self._notifyPosition == "BottomLeft"
	local slideStart = isLeft and -28 or 28

	-- Compact 244px obsidian-glass toast wrapper
	local wrapper = create("Frame", {
		Name = "Toast",
		LayoutOrder = self.notifyCounter,
		Size = UDim2.fromOffset(244, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, self.NotifyHolder)

	local card = create("CanvasGroup", {
		Name = "Card",
		Position = UDim2.fromOffset(slideStart, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#0E0E0E"),
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, wrapper)
	corner(card, 11)
	local cardStroke = stroke(card, isAurora and Color3.fromHex("#4A2A48") or Color3.fromHex("#282828"), 1)

	-- Seamless vertical top atmospheric tint matching bento cards
	local wash = create("Frame", {
		Name = "ToneWash",
		Size = UDim2.fromScale(1, 0.85),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, card)
	corner(wash, 11)
	if isAurora then
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#E8A7C8")),
				ColorSequenceKeypoint.new(0.45, Color3.fromHex("#A845A8")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0E0E0E")),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.78),
				NumberSequenceKeypoint.new(0.50, 0.92),
				NumberSequenceKeypoint.new(0.88, 0.99),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, wash)
	else
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, fg),
				ColorSequenceKeypoint.new(0.65, fg),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0E0E0E")),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.86),
				NumberSequenceKeypoint.new(0.50, 0.95),
				NumberSequenceKeypoint.new(0.88, 0.99),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, wash)
	end

	Util.topHighlight(card, 0.64, 5)

	-- Compact 24x24 tinted glass leading icon tile
	local icTile = create("Frame", {
		Name = "IconTile",
		Position = UDim2.fromOffset(9, 9),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)
	corner(icTile, 7)
	stroke(icTile, fg, 1, 0.45)
	Icons.create(icTile, iconKey, 11, fg, UDim2.fromScale(0.5, 0.5), 4)

	-- Tiny top-right close button (x)
	local closeBtn = create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -7, 0, 7),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = Color3.fromHex("#1C1C1C"),
		BackgroundTransparency = 0.55,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 7,
	}, card)
	corner(closeBtn, R.Pill)
	local closeIcon = Icons.create(closeBtn, "close", 7, Color3.fromHex("#7D7D7D"), UDim2.fromScale(0.5, 0.5), 8)

	-- Slim status tag pill beside close button
	local tagW = math.clamp(#tostring(tagText) * 4.6 + 15, 34, 58)
	local tagPill = create("Frame", {
		Name = "Tag",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -28, 0, 9),
		Size = UDim2.fromOffset(tagW, 13),
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)
	corner(tagPill, R.Pill)
	stroke(tagPill, fg, 0.9, 0.60)
	local tagDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(3, 3),
		BackgroundColor3 = fg,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, tagPill)
	corner(tagDot, R.Pill)
	label({
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.new(1, -11, 1, 0),
		Text = tostring(tagText),
		TextSize = 7,
		Font = F.Medium,
		TextColor3 = fg,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, tagPill)

	local hasAction = cfg.ActionText ~= nil and cfg.ActionText ~= ""
	local hasContent = cfg.Content ~= nil and cfg.Content ~= ""
	local bottomPad = duration > 0 and 11 or 8

	local body = create("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, 0, 0, hasContent and 0 or 41),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, card)
	padding(body, 8, 9, bottomPad, 40)
	Util.list(body, 2)

	label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, -(tagW + 24), 0, 14),
		Text = cfg.Title or "Notification",
		TextSize = 10,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, body)

	if hasContent then
		label({
			Name = "Content",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(cfg.Content),
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = Color3.fromHex("#929292"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 4,
		}, body)
	end

	local closed = false
	local toast = {}

	function toast:Close()
		if closed then
			return
		end
		closed = true
		local list = self._list
		local idx = list and table.find(list, toast)
		if idx then
			table.remove(list, idx)
		end
		local t = tween(card, T.Fast, {
			Position = UDim2.fromOffset(slideStart, 0),
			GroupTransparency = 1,
		})
		if t then
			t.Completed:Once(function()
				if wrapper.Parent then
					wrapper:Destroy()
				end
			end)
		elseif wrapper.Parent then
			wrapper:Destroy()
		end
	end
	toast._list = self._activeToasts
	table.insert(self._activeToasts, toast)

	if hasAction then
		local actRow = create("Frame", {
			Name = "ActionRow",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 21),
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, body)
		padding(actRow, 3, 0, 0, 0)
		local actStr = tostring(cfg.ActionText)
		local aw = math.clamp(#actStr * 5.8 + 18, 46, 98)
		local actBtn = create("TextButton", {
			Name = "ActionBtn",
			Size = UDim2.fromOffset(aw, 17),
			BackgroundColor3 = C.pureWhite,
			AutoButtonColor = false,
			Text = actStr,
			TextSize = 8,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#090909"),
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, actRow)
		corner(actBtn, R.Pill)
		actBtn.MouseEnter:Connect(function()
			tween(actBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#E4E4E4") })
		end)
		actBtn.MouseLeave:Connect(function()
			tween(actBtn, T.Fast, { BackgroundColor3 = C.pureWhite })
		end)
		actBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			Util.pop(actBtn, 0.92)
			if type(cfg.OnAction) == "function" then
				task.spawn(cfg.OnAction)
			end
			toast:Close()
		end)
		label({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 1),
			Size = UDim2.fromOffset(42, 12),
			Text = clockStr,
			TextSize = 8,
			Font = F.Mono,
			TextColor3 = Color3.fromHex("#646464"),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 4,
		}, actRow)
	end

	-- Slim inset 2px pill countdown bar
	local barTrack = create("Frame", {
		Name = "ProgressTrack",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -4),
		Size = UDim2.new(1, -18, 0, 2),
		BackgroundColor3 = Color3.fromHex("#1E1E1E"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = duration > 0,
		ZIndex = 4,
	}, card)
	corner(barTrack, R.Pill)

	local bar = create("Frame", {
		Name = "Progress",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, barTrack)
	corner(bar, R.Pill)
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, deepCol),
			ColorSequenceKeypoint.new(1, fg),
		}),
	}, bar)

	-- Hover & click bindings
	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
	}, card)
	hit.MouseEnter:Connect(function()
		tween(card, T.Fast, { BackgroundColor3 = Color3.fromHex("#131313") })
		tween(cardStroke, T.Fast, { Color = fg, Transparency = 0.42 })
	end)
	hit.MouseLeave:Connect(function()
		tween(card, T.Fast, { BackgroundColor3 = Color3.fromHex("#0E0E0E") })
		tween(cardStroke, T.Fast, { Color = isAurora and Color3.fromHex("#4A2A48") or Color3.fromHex("#282828"), Transparency = 0 })
	end)
	hit.MouseButton1Click:Connect(function()
		Util.playSound("close")
		toast:Close()
	end)

	closeBtn.MouseEnter:Connect(function()
		tween(closeBtn, T.Fast, { BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#2A2A2A") })
		closeIcon.setColor(C.pureWhite, T.Fast)
	end)
	closeBtn.MouseLeave:Connect(function()
		tween(closeBtn, T.Fast, { BackgroundTransparency = 0.55, BackgroundColor3 = Color3.fromHex("#1C1C1C") })
		closeIcon.setColor(Color3.fromHex("#7D7D7D"), T.Fast)
	end)
	closeBtn.MouseButton1Click:Connect(function()
		Util.playSound("close")
		toast:Close()
	end)

	-- Smooth obsidian slide + fade-in entrance
	tween(card, T.Smooth or T.Slow, {
		Position = UDim2.fromOffset(0, 0),
		GroupTransparency = 0,
	})
	Util.pop(icTile, 1.14)

	if duration > 0 then
		tween(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
		task.delay(duration, function()
			toast:Close()
		end)
	end

	return toast
end

function Window:_emitFlag(flag, value)
	if self._refreshFloatingStats then
		self:_refreshFloatingStats()
	end
	local list = self._flagListeners and self._flagListeners[flag]
	if not list then
		return
	end
	for _, entry in ipairs(list) do
		if entry.active then
			task.spawn(function()
				local ok, err = pcall(entry.fn, value, flag)
				if not ok then
					warn(err)
				end
			end)
		end
	end
end

function Window:GetFlag(flag)
	local obj = self.Flags[flag]
	if obj and type(obj.GetValue) == "function" then
		return obj:GetValue()
	end
	return nil
end

function Window:SetFlag(flag, value, silent)
	local obj = self.Flags[flag]
	if obj and type(obj.SetValue) == "function" then
		obj:SetValue(value, silent)
		return true
	end
	return false
end

function Window:OnFlagChanged(flag, callback)
	if type(callback) ~= "function" then
		return { Disconnect = function() end }
	end
	if not self._flagListeners[flag] then
		self._flagListeners[flag] = {}
	end
	local entry = { fn = callback, active = true }
	function entry:Disconnect()
		self.active = false
	end
	table.insert(self._flagListeners[flag], entry)
	self.maid:Give(entry)
	return entry
end

function Window:GetConfig()
	local data = {}
	for flag, object in self.Flags do
		if type(object) == "table" and type(object.GetValue) == "function" then
			local ok, value = pcall(object.GetValue, object)
			if ok and value ~= nil then
				if typeof(value) == "EnumItem" then
					value = value.Name
				elseif typeof(value) == "Color3" or (type(value) == "table" and value._t == "Color3") then
					value = string.format(
						"#%02X%02X%02X",
						math.clamp(math.floor((value.R or 0) * 255 + 0.5), 0, 255),
						math.clamp(math.floor((value.G or 0) * 255 + 0.5), 0, 255),
						math.clamp(math.floor((value.B or 0) * 255 + 0.5), 0, 255)
					)
				end
				data[flag] = value
			end
		end
	end
	return data
end

function Window:SetConfig(data, silent)
	if type(data) ~= "table" then
		return
	end
	for flag, value in data do
		local object = self.Flags[flag]
		if object and type(object.SetValue) == "function" then
			pcall(object.SetValue, object, value, silent == true)
		end
	end
end

function Window:ResetConfig(silent)
	for _, object in self.Flags do
		if type(object) == "table" and type(object.Reset) == "function" then
			pcall(object.Reset, object, silent == true)
		end
	end
end

function Window:SaveConfig()
	return HttpService:JSONEncode(self:GetConfig())
end

function Window:LoadConfig(json, silent)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if ok and type(data) == "table" then
		self:SetConfig(data, silent)
		return true
	end
	return false
end

-- Built-in safe file-backed Config Profile Manager (auto-falls back to memory when file APIs are unavailable)
function Window:CreateConfigManager(folderName)
	local folder = tostring(folderName or "LunorConfigs"):gsub("[^%w_%-/]", "_")
	local hasFS = type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(isfile) == "function"
		and type(readfile) == "function"
		and type(writefile) == "function"
	local memStore = {}
	local memAuto = nil

	local function ensureDir()
		if hasFS then
			pcall(function()
				if not isfolder(folder) then
					makefolder(folder)
				end
			end)
		end
	end

	local function cleanName(name)
		local s = tostring(name or "default"):gsub("[^%w_%- ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		return s ~= "" and s or "default"
	end

	local function profilePath(name)
		return folder .. "/" .. cleanName(name) .. ".json"
	end

	local autoPath = folder .. "/_autoload.txt"
	local win = self
	local mgr = { Folder = folder, UsingFileSystem = hasFS }

	function mgr:Save(name)
		local key = cleanName(name)
		local json = win:SaveConfig()
		memStore[key] = json
		if hasFS then
			ensureDir()
			local ok = pcall(writefile, profilePath(key), json)
			return ok, key
		end
		return true, key
	end

	function mgr:Load(name, silent)
		local key = cleanName(name)
		local json = memStore[key]
		if hasFS then
			local ok, raw = pcall(function()
				local fp = profilePath(key)
				return isfile(fp) and readfile(fp) or nil
			end)
			if ok and type(raw) == "string" and raw ~= "" then
				json = raw
				memStore[key] = raw
			end
		end
		if type(json) ~= "string" then
			return false, "Profile not found"
		end
		return win:LoadConfig(json, silent), key
	end

	function mgr:Delete(name)
		local key = cleanName(name)
		memStore[key] = nil
		if memAuto == key then
			memAuto = nil
		end
		if hasFS and type(delfile) == "function" then
			pcall(function()
				local fp = profilePath(key)
				if isfile(fp) then
					delfile(fp)
				end
			end)
		end
		return true
	end

	function mgr:List()
		local seen = {}
		local out = {}
		for k in pairs(memStore) do
			if not seen[k] then
				seen[k] = true
				table.insert(out, k)
			end
		end
		if hasFS and type(listfiles) == "function" then
			ensureDir()
			local ok, files = pcall(listfiles, folder)
			if ok and type(files) == "table" then
				for _, fp in ipairs(files) do
					local base = tostring(fp):match("([^/\]+)%.json$")
					if base and not seen[base] then
						seen[base] = true
						table.insert(out, base)
					end
				end
			end
		end
		table.sort(out)
		return out
	end

	function mgr:SetAutoLoad(name)
		local key = name and cleanName(name) or nil
		memAuto = key
		if hasFS then
			ensureDir()
			pcall(function()
				if key then
					writefile(autoPath, key)
				elseif type(delfile) == "function" and isfile(autoPath) then
					delfile(autoPath)
				end
			end)
		end
		return key
	end

	function mgr:GetAutoLoad()
		if hasFS then
			local ok, raw = pcall(function()
				return isfile(autoPath) and readfile(autoPath) or nil
			end)
			if ok and type(raw) == "string" and raw ~= "" then
				memAuto = cleanName(raw)
			end
		end
		return memAuto
	end

	function mgr:LoadAuto(silent)
		local key = self:GetAutoLoad()
		if key then
			return self:Load(key, silent)
		end
		return false
	end

	function mgr:Export(name)
		if name then
			local key = cleanName(name)
			if memStore[key] then
				return memStore[key]
			end
			if hasFS then
				local ok, raw = pcall(function()
					local fp = profilePath(key)
					return isfile(fp) and readfile(fp) or nil
				end)
				if ok and type(raw) == "string" then
					return raw
				end
			end
		end
		return win:SaveConfig()
	end

	function mgr:Import(name, json)
		local key = cleanName(name)
		local ok = win:LoadConfig(json)
		if ok then
			memStore[key] = json
			if hasFS then
				ensureDir()
				pcall(writefile, profilePath(key), json)
			end
		end
		return ok, key
	end

	self.Configs = mgr
	return mgr
end

-- Managed safe loop scheduler (auto-stops on Window:Destroy(), safe recursive task.delay + pcall)
function Window:AddLoop(name, interval, callback)
	if type(interval) == "function" then
		callback = interval
		interval = 0.25
	end
	local key = tostring(name or ("loop_" .. tostring(os.clock())))
	if self._loops[key] then
		self._loops[key]:Destroy()
	end

	local win = self
	local running = false
	local destroyed = false
	local step = math.max(0.016, tonumber(interval) or 0.25)
	local token = 0
	local lastErrTime = 0

	local loop = { Name = key }

	local function schedule(myToken)
		if destroyed or win._destroyed or not running or myToken ~= token then
			return
		end
		local ok, err = pcall(callback, loop)
		if not ok then
			local now = os.clock()
			if now - lastErrTime >= 2 then
				lastErrTime = now
				warn("[Loop:" .. key .. "] " .. tostring(err))
			end
		end
		if not destroyed and not win._destroyed and running and myToken == token then
			task.delay(step, function()
				schedule(myToken)
			end)
		end
	end

	function loop:Start()
		if destroyed or win._destroyed or running then
			return
		end
		running = true
		token += 1
		local t = token
		task.defer(function()
			schedule(t)
		end)
	end

	function loop:Stop()
		running = false
		token += 1
	end

	function loop:SetEnabled(enabled)
		if enabled then
			self:Start()
		else
			self:Stop()
		end
	end

	function loop:SetInterval(sec)
		step = math.max(0.016, tonumber(sec) or step)
	end

	function loop:IsRunning()
		return running and not destroyed and not win._destroyed
	end

	function loop:Destroy()
		destroyed = true
		running = false
		token += 1
		if win._loops[key] == self then
			win._loops[key] = nil
		end
	end

	self._loops[key] = loop
	self.maid:Give(loop)
	return loop
end

function Window:BindToggleLoop(toggleOrFlag, interval, callback)
	local flagName = type(toggleOrFlag) == "string" and toggleOrFlag or (type(toggleOrFlag) == "table" and toggleOrFlag._flag)
	local loopName = flagName or ("toggle_loop_" .. tostring(os.clock()))
	local loop = self:AddLoop(loopName, interval, callback)

	if type(toggleOrFlag) == "table" and type(toggleOrFlag.OnChanged) == "function" then
		toggleOrFlag:OnChanged(function(val)
			loop:SetEnabled(val == true)
		end)
		if type(toggleOrFlag.GetValue) == "function" and toggleOrFlag:GetValue() == true then
			loop:Start()
		end
	elseif type(flagName) == "string" then
		self:OnFlagChanged(flagName, function(val)
			loop:SetEnabled(val == true)
		end)
		if self:GetFlag(flagName) == true then
			loop:Start()
		end
	end
	return loop
end

function Window:AddConnection(conn)
	return self.maid:Give(conn)
end

-- Sleek pure-OLED-black Modal Confirmation / Prompt Dialog API
function Window:Dialog(cfg)
	cfg = type(cfg) == "string" and { Title = "Confirm", Content = cfg } or cfg or {}
	Util.playSound("open")

	if self._activeDialog and self._activeDialog.Close then
		self._activeDialog:Close(true)
	end

	local overlay = create("TextButton", {
		Name = "ModalOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 60,
	}, self.Gui)
	tween(overlay, T.Fast, { BackgroundTransparency = 0.42 })

	local modal = create("Frame", {
		Name = "ModalCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.clamp(cfg.Width or 348, 260, 440), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 61,
	}, overlay)
	corner(modal, 18)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#0B0B0B")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060606")),
		}),
	}, modal)
	local mStroke = stroke(modal, C.pureWhite, 1.1, 0.14)
	create("UIGradient", {
		Rotation = 20,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#464646")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#323232")),
		}),
	}, mStroke)
	Util.topHighlight(modal, 0.65, 63)

	local mScale = create("UIScale", { Scale = 0.90 }, modal)
	tween(mScale, T.Spring or T.Fast, { Scale = 1 })

	local body = create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 62,
	}, modal)
	padding(body, 18, 18, 16, 18)
	Util.list(body, 12)

	-- Header row
	local hdr = create("Frame", {
		Name = "Header",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 62,
	}, body)
	local iconTile = create("Frame", {
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = Color3.fromHex("#151515"),
		BorderSizePixel = 0,
		ZIndex = 62,
	}, hdr)
	corner(iconTile, 9)
	stroke(iconTile, Color3.fromHex("#2F2F2F"), 1)
	local iconTone = cfg.Tone == "red" and C.red or (cfg.Tone == "green" and C.green or (cfg.Tone == "yellow" and C.yellow or C.pureWhite))
	Icons.create(iconTile, cfg.Icon or "alert", 15, iconTone, UDim2.fromScale(0.5, 0.5), 63)
	label({
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -42, 1, 0),
		Text = tostring(cfg.Title or "Confirm Action"),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 62,
	}, hdr)

	if cfg.Content and cfg.Content ~= "" then
		label({
			Name = "Message",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(cfg.Content),
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = Color3.fromHex("#9A9A9A"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 62,
		}, body)
	end

	local promptBox
	if cfg.Input then
		local icfg = type(cfg.Input) == "table" and cfg.Input or {}
		promptBox = create("TextBox", {
			Name = "PromptInput",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Color3.fromHex("#070707"),
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			Text = tostring(icfg.Default or ""),
			PlaceholderText = tostring(icfg.Placeholder or "Type here..."),
			PlaceholderColor3 = C.muted,
			TextColor3 = C.pureWhite,
			TextSize = 11,
			Font = F.Medium,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 62,
		}, body)
		corner(promptBox, 9)
		padding(promptBox, 0, 12, 0, 12)
		stroke(promptBox, Color3.fromHex("#2B2B2B"), 1)
	end

	local btnDefs = type(cfg.Buttons) == "table" and #cfg.Buttons > 0 and cfg.Buttons or {
		{ Text = cfg.CancelText or "Cancel", Style = "cancel", Callback = cfg.OnCancel },
		{ Text = cfg.ConfirmText or "Confirm", Style = "primary", Callback = cfg.OnConfirm },
	}

	local btnRow = create("Frame", {
		Name = "Buttons",
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 62,
	}, body)

	local closed = false
	local escConn
	local dialog = { Instance = overlay, _win = self }
	function dialog:Close(instant)
		if closed then
			return
		end
		closed = true
		if escConn then
			escConn:Disconnect()
		end
		if self._win and self._win._activeDialog == self then
			self._win._activeDialog = nil
		end
		if instant then
			if overlay.Parent then
				overlay:Destroy()
			end
			return
		end
		tween(mScale, T.Fast, { Scale = 0.92 })
		local t = tween(overlay, T.Fast, { BackgroundTransparency = 1 })
		if t and t.PlaybackState ~= Enum.PlaybackState.Completed then
			t.Completed:Once(function()
				if overlay.Parent then
					overlay:Destroy()
				end
			end)
		elseif overlay.Parent then
			overlay:Destroy()
		end
	end
	function dialog:Destroy()
		self:Close(true)
	end
	self._activeDialog = dialog

	local n = #btnDefs
	local gap = 8
	for i, bDef in ipairs(btnDefs) do
		local leftOff = i == 1 and 0 or (gap * 0.5)
		local rightOff = i == n and 0 or (gap * 0.5)
		local isDanger = bDef.Style == "danger" or bDef.Tone == "red" or bDef.Tone == "rose_prism"
		local isPrimary = bDef.Style == "primary" or bDef.Tone == "mint" or bDef.Tone == "ice" or bDef.Tone == "aurora"
		local b = create("TextButton", {
			Name = "DialogBtn_" .. i,
			Position = UDim2.new((i - 1) / n, leftOff, 0, 0),
			Size = UDim2.new(1 / n, -(leftOff + rightOff), 1, 0),
			BackgroundColor3 = isPrimary and C.pureWhite or (isDanger and Color3.fromHex("#1F1013") or Color3.fromHex("#141414")),
			AutoButtonColor = false,
			Text = tostring(bDef.Text or bDef.Name or "OK"),
			TextSize = 11,
			Font = F.Bold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = isPrimary and Color3.fromHex("#080808") or (isDanger and C.red or C.textSoft),
			BorderSizePixel = 0,
			ZIndex = 63,
		}, btnRow)
		corner(b, 99)
		stroke(b, isPrimary and C.pureWhite or (isDanger and C.red or Color3.fromHex("#2C2C2C")), 1, isDanger and 0.45 or 0.15)
		b.MouseButton1Click:Connect(function()
			Util.playSound("click")
			local val = promptBox and promptBox.Text or nil
			if bDef.CloseOnClick ~= false then
				dialog:Close()
			end
			if type(bDef.Callback) == "function" then
				task.spawn(bDef.Callback, val, dialog)
			end
		end)
	end

	if cfg.DismissOnBackdrop ~= false then
		overlay.MouseButton1Click:Connect(function()
			Util.playSound("close")
			dialog:Close()
		end)
	end
	escConn = UserInputService.InputBegan:Connect(function(inp)
		if inp.KeyCode == Enum.KeyCode.Escape then
			dialog:Close()
		end
	end)
	self.maid:Give(dialog)
	return dialog
end

-- Optional compact draggable pure-OLED-black Watermark HUD pill
function Window:CreateWatermark(cfg)
	cfg = type(cfg) == "string" and { Text = cfg } or cfg or {}
	local pill = create("Frame", {
		Name = "Watermark",
		AnchorPoint = Vector2.new(0, 0),
		Position = cfg.Position or UDim2.fromOffset(14, 14),
		Size = UDim2.new(0, 0, 0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		Visible = cfg.Visible ~= false,
		ZIndex = 46,
	}, self.Gui)
	corner(pill, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#070707")),
		}),
	}, pill)
	stroke(pill, Color3.fromHex("#2C2C2C"), 1, 0.1)
	padding(pill, 0, 12, 0, 10)
	Util.hlist(pill, 7, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Left)

	local dot = create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = cfg.DotColor or C.green,
		BorderSizePixel = 0,
		ZIndex = 47,
	}, pill)
	corner(dot, 99)
	Util.pulseDot(dot, self.maid, 2.2)

	local txt = label({
		LayoutOrder = 2,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = tostring(cfg.Text or (self.Title .. " • v" .. Library.Version)),
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		ZIndex = 47,
	}, pill)

	-- Smooth touch + mouse dragging clamped to viewport (enabled by default)
	if cfg.Draggable ~= false then
		local dragging = false
		local startPt, startPos = Vector2.zero, pill.Position
		pill.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				startPt = Vector2.new(inp.Position.X, inp.Position.Y)
				startPos = pill.Position
			end
		end)
		self.maid:Give(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local delta = Vector2.new(inp.Position.X, inp.Position.Y) - startPt
				local cam = Workspace.CurrentCamera
				local vw = cam and cam.ViewportSize.X or 1280
				local vh = cam and cam.ViewportSize.Y or 720
				local pw = math.max(80, pill.AbsoluteSize.X)
				local nx = startPos.X.Scale * vw + startPos.X.Offset + delta.X
				local ny = startPos.Y.Scale * vh + startPos.Y.Offset + delta.Y
				pill.Position = UDim2.fromOffset(
					math.clamp(nx, 8, math.max(8, vw - pw - 8)),
					math.clamp(ny, 8, math.max(8, vh - 36))
				)
			end
		end))
		self.maid:Give(UserInputService.InputEnded:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
			end
		end))
	end

	local wm = { Instance = pill, Label = txt, Dot = dot }
	function wm:SetText(s)
		txt.Text = tostring(s or "")
	end
	function wm:SetVisible(v)
		pill.Visible = v == true
	end
	function wm:IsVisible()
		return pill.Visible == true
	end
	function wm:SetPosition(udim2)
		pill.Position = udim2
	end
	function wm:Destroy()
		pill:Destroy()
	end
	self.maid:Give(wm)
	self.Watermark = wm
	return wm
end

-- ============================================================================
-- Floating Top-Level Tooltip Engine (never clipped by ScrollingFrames)
-- ============================================================================
function Window:_ensureTooltip()
	if self._tooltipFrame and self._tooltipFrame.Parent then
		return self._tooltipFrame
	end
	local tip = create("Frame", {
		Name = "FloatingTooltip",
		Size = UDim2.new(0, 0, 0, 26),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 72,
	}, self.Gui)
	corner(tip, 8)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#171717")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#090909")),
		}),
	}, tip)
	stroke(tip, Color3.fromHex("#343434"), 1, 0.08)
	padding(tip, 5, 10, 5, 10)
	local lbl = label({
		Name = "TipText",
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = Color3.fromHex("#E6E6E6"),
		TextWrapped = true,
		ZIndex = 73,
	}, tip)
	create("UISizeConstraint", { MaxSize = Vector2.new(280, 120) }, lbl)
	self._tooltipFrame = tip
	self._tooltipLabel = lbl
	return tip
end

function Window:_showTooltip(text, owner)
	if self._destroyed or type(text) ~= "string" or text == "" then
		return
	end
	local tip = self:_ensureTooltip()
	self._tooltipOwner = owner
	self._tooltipLabel.Text = text
	local cam = Workspace.CurrentCamera
	local vw = cam and cam.ViewportSize.X or 1280
	local vh = cam and cam.ViewportSize.Y or 720
	local estW = math.clamp(#text * 5.8 + 24, 80, 300)
	local ax, ay = vw * 0.5 - estW * 0.5, 48
	if owner and owner.AbsolutePosition and owner.AbsoluteSize then
		ax = owner.AbsolutePosition.X + math.min(24, owner.AbsoluteSize.X * 0.1)
		ay = owner.AbsolutePosition.Y - 32
		if ay < 10 then
			ay = owner.AbsolutePosition.Y + owner.AbsoluteSize.Y + 6
		end
	end
	tip.Position = UDim2.fromOffset(
		math.clamp(ax, 10, math.max(10, vw - estW - 10)),
		math.clamp(ay, 10, math.max(10, vh - 44))
	)
	tip.Visible = true
end

function Window:_hideTooltip(owner)
	if owner ~= nil and self._tooltipOwner ~= nil and self._tooltipOwner ~= owner then
		return
	end
	self._tooltipOwner = nil
	if self._tooltipFrame then
		self._tooltipFrame.Visible = false
	end
end

-- ============================================================================
-- Compact Draggable Active Keybinds HUD (Window:CreateKeybindList)
-- ============================================================================
function Window:_registerKeybind(kbObj)
	for _, existing in ipairs(self._keybinds) do
		if existing == kbObj then
			return
		end
	end
	table.insert(self._keybinds, kbObj)
	self:_refreshKeybindList()
end

function Window:_unregisterKeybind(kbObj)
	for i, existing in ipairs(self._keybinds) do
		if existing == kbObj then
			table.remove(self._keybinds, i)
			break
		end
	end
	self:_refreshKeybindList()
end

function Window:_refreshKeybindList()
	if self.KeybindList and type(self.KeybindList.Refresh) == "function" then
		self.KeybindList:Refresh()
	end
end

function Window:CreateKeybindList(cfg)
	cfg = cfg or {}
	if self.KeybindList and self.KeybindList.Destroy then
		self.KeybindList:Destroy()
	end

	local panel = create("Frame", {
		Name = "KeybindListHUD",
		Position = cfg.Position or UDim2.fromOffset(14, 52),
		Size = UDim2.fromOffset(math.clamp(cfg.Width or 210, 170, 300), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		Visible = cfg.Visible == true,
		ZIndex = 46,
	}, self.Gui)
	corner(panel, 13)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#121212")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060606")),
		}),
	}, panel)
	stroke(panel, Color3.fromHex("#2B2B2B"), 1, 0.1)
	padding(panel, 9, 10, 9, 10)
	Util.list(panel, 6)

	local hdr = create("Frame", {
		Name = "Header",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 47,
	}, panel)
	Icons.create(hdr, "keyboard", 13, C.pureWhite, UDim2.new(0, 7, 0.5, 0), 48)
	label({
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -48, 1, 0),
		Text = tostring(cfg.Title or "Keybinds"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		ZIndex = 48,
	}, hdr)
	local cntLbl = label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(28, 16),
		Text = "0",
		TextSize = 9,
		Font = Enum.Font.Code,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 48,
	}, hdr)

	local div = create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#222222"),
		BorderSizePixel = 0,
		ZIndex = 47,
	}, panel)
	local _ = div

	local rowsHolder = create("Frame", {
		Name = "Rows",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 47,
	}, panel)
	local rowsLayout = Util.list(rowsHolder, 4)

	-- Draggable header/card
	if cfg.Draggable ~= false then
		local dragging = false
		local startPt, startPos = Vector2.zero, panel.Position
		panel.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				startPt = Vector2.new(inp.Position.X, inp.Position.Y)
				startPos = panel.Position
			end
		end)
		self.maid:Give(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local delta = Vector2.new(inp.Position.X, inp.Position.Y) - startPt
				local cam = Workspace.CurrentCamera
				local vw = cam and cam.ViewportSize.X or 1280
				local vh = cam and cam.ViewportSize.Y or 720
				local nx = startPos.X.Scale * vw + startPos.X.Offset + delta.X
				local ny = startPos.Y.Scale * vh + startPos.Y.Offset + delta.Y
				panel.Position = UDim2.fromOffset(
					math.clamp(nx, 8, math.max(8, vw - panel.Size.X.Offset - 8)),
					math.clamp(ny, 8, math.max(8, vh - 60))
				)
			end
		end))
		self.maid:Give(UserInputService.InputEnded:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
			end
		end))
	end

	local win = self
	local hud = { Instance = panel }
	function hud:Refresh()
		for _, c in ipairs(rowsHolder:GetChildren()) do
			if c ~= rowsLayout then
				c:Destroy()
			end
		end
		local boundCount = 0
		for i, kb in ipairs(win._keybinds) do
			local keyVal = type(kb.GetValue) == "function" and kb:GetValue() or kb.Value
			if keyVal then
				boundCount += 1
				local keyName = typeof(keyVal) == "EnumItem" and keyVal.Name or tostring(keyVal)
				local r = create("Frame", {
					Name = "KB_" .. i,
					LayoutOrder = i,
					Size = UDim2.new(1, 0, 0, 20),
					BackgroundTransparency = 1,
					ZIndex = 47,
				}, rowsHolder)
				label({
					Size = UDim2.new(1, -56, 1, 0),
					Text = tostring(kb.Name or kb._flag or "Keybind"),
					TextSize = 10,
					Font = F.Regular,
					TextColor3 = C.textSoft,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 48,
				}, r)
				local badgeW = math.clamp(math.floor(#keyName * 6.2 + 14), 24, 90)
				local badge = create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(badgeW, 17),
					BackgroundColor3 = Color3.fromHex("#161616"),
					BorderSizePixel = 0,
					ZIndex = 48,
				}, r)
				corner(badge, 5)
				stroke(badge, Color3.fromHex("#303030"), 1)
				label({
					Size = UDim2.fromScale(1, 1),
					Text = keyName,
					TextSize = 9,
					Font = Enum.Font.Code,
					TextColor3 = C.pureWhite,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 49,
				}, badge)
			end
		end
		if boundCount == 0 then
			label({
				Size = UDim2.new(1, 0, 0, 18),
				Text = "No active keybinds",
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.muted,
				ZIndex = 48,
			}, rowsHolder)
		end
		cntLbl.Text = tostring(boundCount)
	end
	function hud:SetVisible(v)
		panel.Visible = v == true
		if panel.Visible then
			self:Refresh()
		end
	end
	function hud:IsVisible()
		return panel.Visible == true
	end
	function hud:SetPosition(udim2)
		panel.Position = udim2
	end
	function hud:Destroy()
		if win.KeybindList == self then
			win.KeybindList = nil
		end
		panel:Destroy()
	end

	hud:Refresh()
	self.maid:Give(hud)
	self.KeybindList = hud
	return hud
end

-- ============================================================================
-- Raycast-Style Quick Command Palette (Ctrl+K / Window:OpenCommandPalette)
-- ============================================================================
function Window:AddCommand(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	local entry = {
		Id = cfg.Id or ("cmd_" .. tostring(#self._commands + 1)),
		Title = tostring(cfg.Title or cfg.Name or "Command"),
		Subtitle = tostring(cfg.Subtitle or cfg.Description or "Action"),
		Icon = cfg.Icon or "command",
		Shortcut = cfg.Shortcut and tostring(cfg.Shortcut) or nil,
		Category = tostring(cfg.Category or "Command"),
		Callback = cfg.Callback,
	}
	table.insert(self._commands, entry)
	return entry
end

function Window:CloseCommandPalette(instant)
	if not self._cmdOverlay then
		return
	end
	local ov = self._cmdOverlay
	local sc = self._cmdScale
	self._cmdOverlay = nil
	self._cmdScale = nil
	if self._cmdKeyConn then
		self._cmdKeyConn:Disconnect()
		self._cmdKeyConn = nil
	end
	if instant then
		if ov.Parent then
			ov:Destroy()
		end
		return
	end
	if sc then
		tween(sc, T.Fast, { Scale = 0.93 })
	end
	local t = tween(ov, T.Fast, { BackgroundTransparency = 1 })
	if t and t.PlaybackState ~= Enum.PlaybackState.Completed then
		t.Completed:Once(function()
			if ov.Parent then
				ov:Destroy()
			end
		end)
	elseif ov.Parent then
		ov:Destroy()
	end
end

function Window:ToggleCommandPalette()
	if self._cmdOverlay and self._cmdOverlay.Parent then
		self:CloseCommandPalette()
	else
		self:OpenCommandPalette()
	end
end

function Window:OpenCommandPalette(initialQuery)
	if self._destroyed then
		return
	end
	self:CloseCommandPalette(true)
	self:_closePopovers()
	Util.playSound("open")

	local win = self
	local overlay = create("TextButton", {
		Name = "CommandPaletteOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 64,
	}, self.Gui)
	tween(overlay, T.Fast, { BackgroundTransparency = 0.44 })

	local card = create("Frame", {
		Name = "CommandPaletteCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.44, 0),
		Size = UDim2.fromOffset(472, 344),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 65,
	}, overlay)
	corner(card, 16)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#0A0A0A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, card)
	local cStroke = stroke(card, C.pureWhite, 1.1, 0.12)
	create("UIGradient", {
		Rotation = 18,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#484848")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#363636")),
		}),
	}, cStroke)
	Util.topHighlight(card, 0.65, 67)
	local cardScale = create("UIScale", { Scale = 0.92 }, card)
	tween(cardScale, T.Spring or T.Fast, { Scale = 1 })

	self._cmdOverlay = overlay
	self._cmdScale = cardScale

	-- Top search input bar (transparent over card's rounded vertical OLED gradient — zero rx=0 corner bleed)
	local topBar = create("Frame", {
		Name = "InputBar",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 66,
	}, card)
	Icons.create(topBar, "command", 15, C.pureWhite, UDim2.new(0, 22, 0.5, 0), 67)
	local queryBox = create("TextBox", {
		Name = "PaletteInput",
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -102, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = tostring(initialQuery or ""),
		PlaceholderText = "Type a command, tab, or control...",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.pureWhite,
		TextSize = 13,
		Font = F.Medium,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 67,
	}, topBar)
	local escPill = create("TextButton", {
		Name = "EscBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(38, 22),
		BackgroundColor3 = Color3.fromHex("#181818"),
		AutoButtonColor = false,
		Text = "ESC",
		TextSize = 9,
		Font = Enum.Font.Code,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		ZIndex = 67,
	}, topBar)
	corner(escPill, 6)
	stroke(escPill, Color3.fromHex("#2E2E2E"), 1)
	escPill.MouseButton1Click:Connect(function()
		win:CloseCommandPalette()
	end)

	create("Frame", {
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#222222"),
		BorderSizePixel = 0,
		ZIndex = 66,
	}, card)

	local results = create("ScrollingFrame", {
		Name = "Results",
		Position = UDim2.fromOffset(0, 49),
		Size = UDim2.new(1, 0, 1, -77),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#3A3A3A"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 66,
	}, card)
	padding(results, 8, 10, 8, 10)
	local resLayout = Util.list(results, 4)

	-- Subtle footer keyboard hints
	create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -28),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#1D1D1D"),
		BorderSizePixel = 0,
		ZIndex = 66,
	}, card)
	local footer = create("Frame", {
		Name = "Footer",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 66,
	}, card)
	local statusLbl = label({
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Text = "↑↓ Navigate   •   ↵ Execute   •   ESC Close",
		TextSize = 9,
		Font = Enum.Font.Code,
		TextColor3 = C.muted,
		ZIndex = 67,
	}, footer)

	-- Gather all entries (custom commands + built-in actions + tabs + controls)
	local pool = {}
	for _, c in ipairs(self._commands) do
		table.insert(pool, c)
	end
	local builtins = {
		{ Title = "Hide / Minimize Window", Subtitle = "Collapse into sleek floating dock" .. (win.ToggleKey and (" (" .. win.ToggleKey.Name .. ")") or ""), Icon = "minimize", Category = "Window", Callback = function() win:SetVisible(false) end },
		{ Title = "Cycle Hide Dock Style", Subtitle = "Switch island / orb / pill / notch", Icon = "dock", Category = "Window", Callback = function()
			local order = { "island", "orb", "pill", "notch" }
			local cur = win:GetFloatingStyle()
			local nxt = order[1]
			for i, k in ipairs(order) do
				if k == cur then
					nxt = order[(i % #order) + 1]
					break
				end
			end
			win:SetFloatingStyle(nxt)
			win:Notify({ Title = "Hide Dock Style", Content = "Switched to: " .. nxt:upper(), Type = "info", Duration = 2 })
		end },
		{ Title = "Center Window", Subtitle = "Reset window position to screen center", Icon = "compass", Category = "Window", Callback = function() win:Center() end },
		{ Title = "Toggle Sidebar", Subtitle = "Expand or collapse secondary tabs rail", Icon = "sidebar", Category = "Window", Callback = function() win:ToggleSidebar() end },
		{ Title = "Toggle UI Sounds", Subtitle = "Mute or unmute hover & click audio", Icon = "volume", Category = "Audio", Callback = function() win:SetSoundsEnabled(not win:IsSoundsEnabled()) end },
		{ Title = "Show Daily Streak", Subtitle = "Replay floating animated flame streak GUI", Icon = "flame", Category = "Streak", Callback = function() win:ShowStreak({ Force = true, AutoRecord = false }) end },
		{ Title = "Reset All Flags", Subtitle = "Restore every control to default value", Icon = "refresh", Category = "Config", Callback = function() win:ResetConfig(false) end },
	}
	if self.StatusBar then
		table.insert(builtins, {
			Title = "Toggle Status Bar HUD",
			Subtitle = "Show or hide compact telemetry bar",
			Icon = "pulse",
			Category = "HUD",
			Callback = function() win.StatusBar:SetVisible(not win.StatusBar:IsVisible()) end,
		})
	end
	if self.Watermark then
		table.insert(builtins, {
			Title = "Toggle Watermark HUD",
			Subtitle = "Show or hide floating status pill",
			Icon = "sparkle",
			Category = "HUD",
			Callback = function() win.Watermark:SetVisible(not win.Watermark.Instance.Visible) end,
		})
	end
	if self.KeybindList then
		table.insert(builtins, {
			Title = "Toggle Keybinds HUD",
			Subtitle = "Show or hide active keybinds overlay",
			Icon = "keyboard",
			Category = "HUD",
			Callback = function() win.KeybindList:SetVisible(not win.KeybindList.Instance.Visible) end,
		})
	end
	if self.Configs then
		table.insert(builtins, {
			Title = "Quick Save Config (default)",
			Subtitle = "Persist current flags via ConfigManager",
			Icon = "save",
			Category = "Config",
			Callback = function()
				win.Configs:Save("default")
				win:Notify({ Title = "Config Saved", Content = "Saved profile: default", Type = "success", Duration = 2 })
			end,
		})
	end
	for _, b in ipairs(builtins) do
		table.insert(pool, b)
	end
	for id, tabObj in pairs(self.tabsById) do
		table.insert(pool, {
			Title = tostring(tabObj.Name or id),
			Subtitle = "Jump to tab",
			Icon = tabObj.Icon or "grid",
			Category = "Tab",
			Callback = function()
				win:SetVisible(true)
				win:SelectTab(id)
			end,
		})
	end
	for _, item in ipairs(self.searchIndex) do
		if item.Tab and item.Name then
			table.insert(pool, {
				Title = tostring(item.Name),
				Subtitle = tostring(item.Kind or "Control") .. " • " .. tostring(item.Subtitle or ""),
				Icon = "sparkle",
				Category = tostring(item.Kind or "Item"),
				Callback = function()
					win:SetVisible(true)
					if item.Tab and item.Tab.Id then
						win:SelectTab(item.Tab.Id)
					end
				end,
			})
		end
	end

	local filtered = {}
	local rowBtns = {}
	local activeIdx = 1

	local function highlightActive()
		for i, info in ipairs(rowBtns) do
			local on = i == activeIdx
			info.btn.BackgroundColor3 = on and Color3.fromHex("#1B1B1B") or Color3.fromHex("#0A0A0A")
			info.stroke.Color = on and Color3.fromHex("#3D3D3D") or Color3.fromHex("#1A1A1A")
		end
	end

	local function executeIndex(idx)
		local item = filtered[idx]
		if not item then
			return
		end
		Util.playSound("click")
		win:CloseCommandPalette()
		if type(item.Callback) == "function" then
			task.spawn(item.Callback)
		end
	end

	local function rebuildResults(q)
		for _, c in ipairs(results:GetChildren()) do
			if c ~= resLayout and c.ClassName ~= "UIPadding" then
				c:Destroy()
			end
		end
		table.clear(filtered)
		table.clear(rowBtns)

		local needle = string.lower(tostring(q or "")):gsub("^%s+", ""):gsub("%s+$", "")
		for _, item in ipairs(pool) do
			if #filtered >= 24 then
				break
			end
			local hay = string.lower(item.Title .. " " .. item.Subtitle .. " " .. item.Category)
			if needle == "" or string.find(hay, needle, 1, true) then
				table.insert(filtered, item)
			end
		end
		activeIdx = math.min(math.max(1, activeIdx), math.max(1, #filtered))

		for i, item in ipairs(filtered) do
			local b = create("TextButton", {
				Name = "CmdRow_" .. i,
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = i == activeIdx and Color3.fromHex("#1B1B1B") or Color3.fromHex("#0A0A0A"),
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 67,
			}, results)
			corner(b, 9)
			local st = stroke(b, i == activeIdx and Color3.fromHex("#3D3D3D") or Color3.fromHex("#1A1A1A"), 1)
			local itile = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 8, 0.5, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundColor3 = Color3.fromHex("#141414"),
				BorderSizePixel = 0,
				ZIndex = 68,
			}, b)
			corner(itile, 6)
			stroke(itile, Color3.fromHex("#282828"), 1)
			Icons.create(itile, item.Icon or "command", 12, C.pureWhite, UDim2.fromScale(0.5, 0.5), 69)

			label({
				Position = UDim2.fromOffset(40, 4),
				Size = UDim2.new(1, -118, 0, 15),
				Text = item.Title,
				TextSize = 11,
				Font = F.Bold,
				TextColor3 = C.pureWhite,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 68,
			}, b)
			label({
				Position = UDim2.fromOffset(40, 19),
				Size = UDim2.new(1, -118, 0, 13),
				Text = item.Subtitle,
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 68,
			}, b)

			local tagText = tostring(item.Shortcut or item.Category)
			local tagW = math.clamp(math.floor(#tagText * 6.0 + 16), 34, 88)
			local tagPill = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(tagW, 18),
				BackgroundColor3 = Color3.fromHex("#121212"),
				BorderSizePixel = 0,
				ZIndex = 68,
			}, b)
			corner(tagPill, 99)
			stroke(tagPill, Color3.fromHex("#282828"), 1)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = tagText,
				TextSize = 9,
				Font = Enum.Font.Code,
				TextColor3 = C.textSoft,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 69,
			}, tagPill)

			b.MouseEnter:Connect(function()
				activeIdx = i
				highlightActive()
			end)
			b.MouseButton1Click:Connect(function()
				executeIndex(i)
			end)
			table.insert(rowBtns, { btn = b, stroke = st })
		end

		if #filtered == 0 then
			label({
				Size = UDim2.new(1, 0, 0, 48),
				Text = "No matching commands or tabs.",
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 67,
			}, results)
		end
		statusLbl.Text = string.format("%d results   •   ↑↓ Navigate   •   ↵ Run   •   ESC Close", #filtered)
	end

	queryBox:GetPropertyChangedSignal("Text"):Connect(function()
		activeIdx = 1
		rebuildResults(queryBox.Text)
	end)
	queryBox.FocusLost:Connect(function(enterPressed)
		if enterPressed and #filtered > 0 then
			executeIndex(activeIdx)
		end
	end)
	overlay.MouseButton1Click:Connect(function()
		win:CloseCommandPalette()
	end)
	self._cmdKeyConn = UserInputService.InputBegan:Connect(function(inp)
		if inp.KeyCode == Enum.KeyCode.Escape then
			win:CloseCommandPalette()
		elseif inp.KeyCode == Enum.KeyCode.Down and #filtered > 0 then
			activeIdx = (activeIdx % #filtered) + 1
			highlightActive()
		elseif inp.KeyCode == Enum.KeyCode.Up and #filtered > 0 then
			activeIdx = ((activeIdx - 2) % #filtered) + 1
			highlightActive()
		elseif inp.KeyCode == Enum.KeyCode.Return and #filtered > 0 then
			executeIndex(activeIdx)
		end
	end)

	rebuildResults(queryBox.Text)
	pcall(function()
		queryBox:CaptureFocus()
	end)
	return overlay
end

-- 1-line helper to mount a complete Config Profile Manager UI inside any Section
function Window:RegisterConfigUI(section, cfg)
	cfg = cfg or {}
	local mgr = self.Configs or self:CreateConfigManager(cfg.Folder or "LunorConfigs")
	local win = self
	local nameInput = section:AddInput({
		Name = cfg.InputName or "Profile Name",
		Description = mgr.UsingFileSystem and ("Stored in " .. mgr.Folder .. "/*.json") or "In-memory session profile (Studio fallback).",
		Icon = "folder",
		Placeholder = "default",
		Default = cfg.DefaultProfile or "default",
		Flag = cfg.NameFlag or "ConfigProfileInput",
	})
	local listDropdown = section:AddDropdown({
		Name = cfg.ListName or "Saved Profiles",
		Description = "Pick an existing saved profile to load or delete.",
		Icon = "save",
		Searchable = true,
		Options = mgr:List(),
		Callback = function(choice)
			if type(choice) == "string" and choice ~= "" then
				nameInput:SetValue(choice, true)
			end
		end,
	})
	local function syncList()
		listDropdown:Refresh(mgr:List(), true)
	end
	local buttons = section:AddMultiButton({
		Name = cfg.ActionsName or "Profile Actions",
		Description = "Save, load, delete, or set auto-load profile.",
		Icon = "sliders",
		IconTone = "green",
		Buttons = {
			{
				Text = "Save",
				Tone = "mint",
				Callback = function()
					local ok, key = mgr:Save(nameInput:GetValue())
					syncList()
					win:Notify({ Title = ok and "Saved" or "Error", Content = "Profile: " .. tostring(key), Type = ok and "success" or "error", Duration = 2 })
				end,
			},
			{
				Text = "Load",
				Tone = "cyber",
				Callback = function()
					local ok, key = mgr:Load(nameInput:GetValue())
					if ok and type(cfg.OnLoaded) == "function" then
						pcall(cfg.OnLoaded, key)
					end
					win:Notify({ Title = ok and "Loaded" or "Not Found", Content = tostring(key), Type = ok and "success" or "warning", Duration = 2 })
				end,
			},
			{
				Text = "Auto",
				Tone = "prism",
				Callback = function()
					local key = mgr:SetAutoLoad(nameInput:GetValue())
					win:Notify({ Title = "AutoLoad", Content = tostring(key) .. " set.", Type = "info", Duration = 2 })
				end,
			},
			{
				Text = "Delete",
				Tone = "rose_prism",
				Callback = function()
					local key = nameInput:GetValue()
					mgr:Delete(key)
					syncList()
					win:Notify({ Title = "Deleted", Content = tostring(key), Type = "warning", Duration = 2 })
				end,
			},
		},
	})
	return { Manager = mgr, Input = nameInput, Dropdown = listDropdown, Buttons = buttons, Refresh = syncList }
end

local function formatShortKey(kc)
	if not kc then
		return nil
	end
	local n = typeof(kc) == "EnumItem" and kc.Name or tostring(kc)
	local map = {
		RightShift = "RShift",
		LeftShift = "LShift",
		RightControl = "RCtrl",
		LeftControl = "LCtrl",
		RightAlt = "RAlt",
		LeftAlt = "LAlt",
		Insert = "Ins",
		Delete = "Del",
		Backspace = "Bksp",
		Escape = "Esc",
	}
	return map[n] or n
end

function Window:GetActiveToggleCount()
	local count = 0
	for _, obj in pairs(self.Flags) do
		if type(obj) == "table" and (obj.Type == "Toggle" or obj.Type == "Checkbox") and type(obj.GetValue) == "function" then
			local ok, v = pcall(obj.GetValue, obj)
			if ok and v == true then
				count += 1
			end
		end
	end
	return count
end

function Window:_refreshFloatingStats()
	if not self.FloatingButton or not self.FloatingButton.Parent then
		return
	end
	local custom = self._floatingBadge
	local activeCount = self:GetActiveToggleCount()
	local badgeTxt = custom ~= nil and tostring(custom) or (activeCount > 0 and (tostring(activeCount) .. " ON") or "READY")
	local badgeLbl = self.FloatingButton:FindFirstChild("BadgeLabel", true)
	local badgePill = self.FloatingButton:FindFirstChild("BadgePill", true)
	if badgeLbl then
		if self._floatingStyle == "orb" then
			local orbTxt = custom ~= nil and tostring(custom) or tostring(activeCount)
			badgeLbl.Text = orbTxt
			if badgePill then
				badgePill.Visible = custom ~= nil or activeCount > 0
				local ow = math.clamp(math.floor(#orbTxt * 6.2 + 10), 17, 42)
				badgePill.Size = UDim2.fromOffset(ow, 17)
			end
		else
			badgeLbl.Text = badgeTxt
			local isLive = custom ~= nil or activeCount > 0
			badgeLbl.TextColor3 = isLive and Color3.fromHex("#86EFAC") or Color3.fromHex("#A3A3A3")
			if badgePill then
				local pw = math.clamp(math.floor(#badgeTxt * 5.8 + 14), 38, 86)
				badgePill.Size = UDim2.fromOffset(pw, 19)
				local bs = badgePill:FindFirstChildOfClass("UIStroke")
				if bs then
					bs.Color = isLive and Color3.fromHex("#1F4D32") or Color3.fromHex("#2B2B2B")
				end
			end
		end
	end
	local streakLbl = self.FloatingButton:FindFirstChild("StreakChipLabel", true)
	local streakChip = self.FloatingButton:FindFirstChild("StreakChip", true)
	if streakChip and streakLbl then
		local sn = self.StreakInfo and tonumber(self.StreakInfo.Streak) or 0
		if self._floatingShowStreak and sn > 0 then
			streakChip.Visible = true
			streakLbl.Text = tostring(sn)
		else
			streakChip.Visible = false
		end
	end
	local keyLbl = self.FloatingButton:FindFirstChild("KeyChipLabel", true)
	local keyChip = self.FloatingButton:FindFirstChild("KeyChip", true)
	if keyChip and keyLbl then
		local sk = self._floatingShowKey and formatShortKey(self.ToggleKey) or nil
		if sk then
			keyChip.Visible = true
			keyLbl.Text = sk
			keyChip.Size = UDim2.fromOffset(math.clamp(#sk * 6 + 12, 34, 62), 19)
		else
			keyChip.Visible = false
		end
	end
end

function Window:_spawnDockPulse()
	local fb = self.FloatingButton
	if not fb or not fb.Parent or not fb.Visible then
		return
	end
	local ring = create("Frame", {
		Name = "DockPulseRing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 47,
	}, fb)
	corner(ring, 99)
	local rs = stroke(ring, C.pureWhite, 1.4, 0.45)
	local rsc = create("UIScale", { Scale = 1 }, ring)
	tween(rsc, TweenInfo.new(0.48, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = self._floatingStyle == "orb" and 1.42 or 1.14 })
	local tw = tween(rs, TweenInfo.new(0.48, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1, Thickness = 0.4 })
	if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
		tw.Completed:Once(function()
			if ring.Parent then
				ring:Destroy()
			end
		end)
	else
		task.delay(0.5, function()
			if ring.Parent then
				ring:Destroy()
			end
		end)
	end
end

-- Build / rebuild the sleek pure-OLED Floating Minimized Dock ("island" | "orb" | "pill" | "notch")
function Window:_rebuildFloatingDock()
	if self._dockMaid then
		self._dockMaid:Destroy()
	end
	if self.FloatingButton and self.FloatingButton.Parent then
		self.FloatingButton:Destroy()
	end

	local dMaid = Util.Maid.new()
	self._dockMaid = dMaid

	local style = tostring(self._floatingStyle or "island"):lower()
	if style ~= "island" and style ~= "orb" and style ~= "pill" and style ~= "notch" then
		style = "island"
		self._floatingStyle = "island"
	end

	local titleStr = tostring(self._floatingText or self.Title or "Lunor UI")
	local iconName = self._floatingIcon or "lunor"
	local accent = self._accentColor or C.violet
	local activeCount = self:GetActiveToggleCount()
	local badgeTxt = self._floatingBadge ~= nil and tostring(self._floatingBadge)
		or (activeCount > 0 and (tostring(activeCount) .. " ON") or "READY")
	local badgeW = math.clamp(math.floor(#badgeTxt * 5.8 + 14), 38, 86)
	local streakNum = self.StreakInfo and tonumber(self.StreakInfo.Streak) or 0
	local hasStreak = self._floatingShowStreak and streakNum > 0
	local shortKey = self._floatingShowKey and formatShortKey(self.ToggleKey) or nil
	local keyW = shortKey and math.clamp(#shortKey * 6 + 12, 34, 62) or 0

	local dockW, dockH, defaultPos, dockAnchor, dockRadius
	local titleW = math.clamp(math.floor(#titleStr * 6.8 + 4), 48, 134)

	if style == "orb" then
		dockW, dockH = 52, 52
		dockRadius = 99
		dockAnchor = Vector2.new(0, 0)
		defaultPos = UDim2.new(0, 18, 0.5, -26)
	elseif style == "notch" then
		dockW = math.clamp(titleW + 84, 138, 224)
		dockH = 28
		dockRadius = 99
		dockAnchor = Vector2.new(0.5, 0)
		defaultPos = UDim2.new(0.5, 0, 0, 8)
	elseif style == "pill" then
		dockW = 10 + 26 + 8 + titleW + 8 + (shortKey and (keyW + 8) or 0) + 22 + 8
		dockW = math.clamp(dockW, 132, 290)
		dockH = 38
		dockRadius = 99
		dockAnchor = Vector2.new(0, 0)
		defaultPos = UDim2.new(0, 18, 0.5, -19)
	else
		-- "island": Dynamic Island floating dock (top-center, crisp sculpted OLED glass + quick actions!)
		local streakW = hasStreak and 38 or 0
		dockW = 8 + 28 + 9 + titleW + 7 + badgeW + (hasStreak and (5 + streakW) or 0) + 9 + 1 + 8 + 24 + 5 + 26 + 7
		dockW = math.clamp(dockW, 214, 410)
		dockH = 42
		dockRadius = 99
		dockAnchor = Vector2.new(0.5, 0)
		defaultPos = UDim2.new(0.5, 0, 0, 14)
	end

	local initPos = self._floatingCustomPos or defaultPos
	local shouldShow = (self._floatingMode == "Always" or self._floatingMode == true)
		or (self._floatingMode ~= false and self._floatingMode ~= "Never" and self._visible == false)

	local floatBtn = create("TextButton", {
		Name = "FloatingToggle",
		AnchorPoint = dockAnchor,
		Position = initPos,
		Size = UDim2.fromOffset(dockW, dockH),
		BackgroundColor3 = C.pureWhite,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Visible = shouldShow,
		ZIndex = 48,
	}, self.Gui)
	corner(floatBtn, dockRadius)

	-- Soft 4-layer feathered OLED drop halo behind the dock (zero hard shadow box!)
	for si = 1, 4 do
		local pad = si * 4
		local sh = create("Frame", {
			Name = "DockShadow_" .. si,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, si * 0.9),
			Size = UDim2.new(1, pad * 2, 1, pad * 2),
			BackgroundColor3 = Color3.fromHex("#000000"),
			BackgroundTransparency = 0.80 + si * 0.042,
			BorderSizePixel = 0,
			ZIndex = 46,
		}, floatBtn)
		corner(sh, 99)
	end

	-- Pure neutral OLED black sculpted body gradient
	create("UIGradient", {
		Name = "DockSurfaceGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#161616")),
			ColorSequenceKeypoint.new(0.48, Color3.fromHex("#0A0A0A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#040404")),
		}),
	}, floatBtn)

	-- Multi-stop metallic chrome bevel rim stroke
	local floatStroke = stroke(floatBtn, C.pureWhite, 1.15, 0.14)
	create("UIGradient", {
		Rotation = 22,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#5A5A5A")),
			ColorSequenceKeypoint.new(0.32, Color3.fromHex("#282828")),
			ColorSequenceKeypoint.new(0.66, Color3.fromHex("#1C1C1C")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#464646")),
		}),
	}, floatStroke)

	-- Crisp 1px top specular glass catchlight (fades gently at both sides)
	local topSheen = create("Frame", {
		Name = "TopSheen",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(style == "orb" and 0.52 or 0.72, 0, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 50,
	}, floatBtn)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.56),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topSheen)

	-- Subtle bottom hover aura hairline (neutral silver -> accent whisper on hover)
	local botGleam = create("Frame", {
		Name = "BottomGleam",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -1),
		Size = UDim2.new(style == "orb" and 0.44 or 0.48, 0, 0, 1),
		BackgroundColor3 = accent:Lerp(C.pureWhite, 0.35),
		BackgroundTransparency = style == "notch" and 0.45 or 0.85,
		BorderSizePixel = 0,
		ZIndex = 50,
	}, floatBtn)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, botGleam)

	local floatScale = create("UIScale", { Scale = 1 }, floatBtn)
	self._floatScale = floatScale

	-- Style-specific inner layout
	local expandIconRef = nil
	if style == "orb" then
		-- Inner concentric metallic bezel ring
		local innerOrb = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(38, 38),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 49,
		}, floatBtn)
		corner(innerOrb, 99)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#1F1F1F")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#090909")),
			}),
		}, innerOrb)
		stroke(innerOrb, Color3.fromHex("#2F2F2F"), 1, 0.15)
		Icons.create(innerOrb, iconName, 19, C.pureWhite, UDim2.fromScale(0.5, 0.5), 50)

		-- Bottom-right live breathing status dot with dark ring cutout
		local dot = create("Frame", {
			Name = "StatusDot",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -4, 1, -4),
			Size = UDim2.fromOffset(9, 9),
			BackgroundColor3 = C.green,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, floatBtn)
		corner(dot, 99)
		stroke(dot, Color3.fromHex("#060606"), 2)
		Util.pulseDot(dot, dMaid, 2.2)

		-- Top-right active toggles count mini-badge
		local orbTxt = self._floatingBadge ~= nil and tostring(self._floatingBadge) or tostring(activeCount)
		local ow = math.clamp(math.floor(#orbTxt * 6.2 + 10), 17, 42)
		local bPill = create("Frame", {
			Name = "BadgePill",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 2, 0, -2),
			Size = UDim2.fromOffset(ow, 17),
			BackgroundColor3 = Color3.fromHex("#111111"),
			BorderSizePixel = 0,
			Visible = self._floatingBadge ~= nil or activeCount > 0,
			ZIndex = 53,
		}, floatBtn)
		corner(bPill, 99)
		stroke(bPill, Color3.fromHex("#4A4A4A"), 1)
		label({
			Name = "BadgeLabel",
			Size = UDim2.fromScale(1, 1),
			Text = orbTxt,
			TextSize = 9,
			Font = F.Bold,
			TextColor3 = C.pureWhite,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 54,
		}, bPill)

	elseif style == "notch" then
		-- Ultra-stealth slim top handle bar
		local dot = create("Frame", {
			Name = "StatusDot",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = C.green,
			BorderSizePixel = 0,
			ZIndex = 50,
		}, floatBtn)
		corner(dot, 99)
		Util.pulseDot(dot, dMaid, 2.4)

		Icons.create(floatBtn, iconName, 12, C.pureWhite, UDim2.new(0, 29, 0.5, 0), 50)
		label({
			Name = "Label",
			Position = UDim2.fromOffset(40, 0),
			Size = UDim2.new(1, -68, 1, 0),
			Text = titleStr,
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#EFEFEF"),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 50,
		}, floatBtn)
		expandIconRef = Icons.create(floatBtn, "chevdown", 11, Color3.fromHex("#9E9E9E"), UDim2.new(1, -15, 0.5, 0), 50)

	elseif style == "pill" then
		-- Sculpted logo coin
		local coin = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 49,
		}, floatBtn)
		corner(coin, 99)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#222222")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0D0D")),
			}),
		}, coin)
		stroke(coin, Color3.fromHex("#363636"), 1)
		Icons.create(coin, iconName, 13, C.pureWhite, UDim2.fromScale(0.5, 0.5), 50)

		local dot = create("Frame", {
			Name = "StatusDot",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, 1, 1, 1),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = C.green,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, coin)
		corner(dot, 99)
		stroke(dot, Color3.fromHex("#070707"), 1.6)
		Util.pulseDot(dot, dMaid, 2.3)

		local rx = 40
		label({
			Name = "Label",
			Position = UDim2.fromOffset(rx, 0),
			Size = UDim2.fromOffset(titleW, dockH),
			Text = titleStr,
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = C.pureWhite,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 50,
		}, floatBtn)

		-- Hotkey chip (e.g. RShift)
		local kChip = create("Frame", {
			Name = "KeyChip",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -30, 0.5, 0),
			Size = UDim2.fromOffset(math.max(34, keyW), 19),
			BackgroundColor3 = Color3.fromHex("#111111"),
			BorderSizePixel = 0,
			Visible = shortKey ~= nil,
			ZIndex = 50,
		}, floatBtn)
		corner(kChip, 6)
		stroke(kChip, Color3.fromHex("#2D2D2D"), 1)
		label({
			Name = "KeyChipLabel",
			Size = UDim2.fromScale(1, 1),
			Text = shortKey or "",
			TextSize = 9,
			Font = Enum.Font.Code,
			TextColor3 = Color3.fromHex("#9E9E9E"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 51,
		}, kChip)

		expandIconRef = Icons.create(floatBtn, "expand", 11, Color3.fromHex("#BFBFBF"), UDim2.new(1, -16, 0.5, 0), 50)

	else
		-- "island": Premium Dynamic Island floating dock
		local coin = create("Frame", {
			Name = "LogoCoin",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 7, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 49,
		}, floatBtn)
		corner(coin, 99)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#252525")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0D0D")),
			}),
		}, coin)
		stroke(coin, Color3.fromHex("#3C3C3C"), 1)
		Icons.create(coin, iconName, 14, C.pureWhite, UDim2.fromScale(0.5, 0.5), 50)

		-- Breathing emerald live status dot pinned to logo corner
		local dot = create("Frame", {
			Name = "StatusDot",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, 1, 1, 1),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = C.green,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, coin)
		corner(dot, 99)
		stroke(dot, Color3.fromHex("#070707"), 1.6)
		Util.pulseDot(dot, dMaid, 2.2)

		local cx = 44
		label({
			Name = "Label",
			Position = UDim2.fromOffset(cx, 0),
			Size = UDim2.fromOffset(titleW, dockH),
			Text = titleStr,
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#F5F5F5"),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 50,
		}, floatBtn)
		cx += titleW + 7

		-- Live active toggles badge pill (e.g. "3 ON" / "READY" / custom)
		local bPill = create("Frame", {
			Name = "BadgePill",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, cx, 0.5, 0),
			Size = UDim2.fromOffset(badgeW, 19),
			BackgroundColor3 = Color3.fromHex("#101010"),
			BorderSizePixel = 0,
			ZIndex = 50,
		}, floatBtn)
		corner(bPill, 99)
		stroke(bPill, activeCount > 0 and Color3.fromHex("#1F4D32") or Color3.fromHex("#2B2B2B"), 1)
		label({
			Name = "BadgeLabel",
			Size = UDim2.fromScale(1, 1),
			Text = badgeTxt,
			TextSize = 9,
			Font = F.Bold,
			TextColor3 = activeCount > 0 and Color3.fromHex("#86EFAC") or Color3.fromHex("#A3A3A3"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 51,
		}, bPill)
		cx += badgeW + 5

		-- Optional mini flame streak chip (auto-shown when daily streak exists!)
		local sChip = create("TextButton", {
			Name = "StreakChip",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, cx, 0.5, 0),
			Size = UDim2.fromOffset(38, 19),
			BackgroundColor3 = Color3.fromHex("#120D0A"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			Visible = hasStreak,
			ZIndex = 51,
		}, floatBtn)
		corner(sChip, 99)
		stroke(sChip, Color3.fromHex("#592A14"), 1)
		Icons.create(sChip, "flame", 10, Color3.fromHex("#FF7A2F"), UDim2.new(0, 10, 0.5, 0), 52)
		label({
			Name = "StreakChipLabel",
			Position = UDim2.fromOffset(17, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Text = tostring(streakNum),
			TextSize = 9,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#FFB07C"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 52,
		}, sChip)
		sChip.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:ShowStreak({ Force = true, AutoRecord = false })
		end)

		-- Right quick action cluster: hairline divider + Ctrl+K Search micro button + Sculpted Expand Open button
		local vDiv = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -69, 0.5, 0),
			Size = UDim2.fromOffset(1, 16),
			BackgroundColor3 = Color3.fromHex("#282828"),
			BorderSizePixel = 0,
			ZIndex = 50,
		}, floatBtn)
		local _ = vDiv

		local qSearch = create("TextButton", {
			Name = "QuickSearch",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -38, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Color3.fromHex("#111111"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 52,
		}, floatBtn)
		corner(qSearch, 99)
		local qsStroke = stroke(qSearch, Color3.fromHex("#2B2B2B"), 1)
		local qsIcon = Icons.create(qSearch, "search", 11, Color3.fromHex("#A3A3A3"), UDim2.fromScale(0.5, 0.5), 53)
		qSearch.MouseEnter:Connect(function()
			tween(qsStroke, T.Fast, { Color = Color3.fromHex("#4D4D4D") })
			qsIcon.setColor(C.pureWhite, T.Fast)
		end)
		qSearch.MouseLeave:Connect(function()
			tween(qsStroke, T.Fast, { Color = Color3.fromHex("#2B2B2B") })
			qsIcon.setColor(Color3.fromHex("#A3A3A3"), T.Fast)
		end)
		qSearch.MouseButton1Click:Connect(function()
			Util.playSound("open")
			self:SetVisible(true)
			task.delay(0.08, function()
				if not self._destroyed and self.OpenCommandPalette then
					self:OpenCommandPalette()
				end
			end)
		end)

		local openChip = create("Frame", {
			Name = "OpenChip",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 50,
		}, floatBtn)
		corner(openChip, 99)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#282828")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#111111")),
			}),
		}, openChip)
		stroke(openChip, Color3.fromHex("#4A4A4A"), 1)
		expandIconRef = Icons.create(openChip, "expand", 11, C.pureWhite, UDim2.fromScale(0.5, 0.5), 51)
	end

	-- Smart touch/mouse drag (6px tap threshold) + smooth magnetic edge snap
	local fDragging, fMoved = false, false
	local fStartPt, fStartPos = Vector2.zero, floatBtn.Position
	floatBtn.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			fDragging = true
			fMoved = false
			fStartPt = Vector2.new(inp.Position.X, inp.Position.Y)
			fStartPos = floatBtn.Position
			tween(floatScale, T.Press, { Scale = 0.93 })
		end
	end)
	dMaid:Give(UserInputService.InputChanged:Connect(function(inp)
		if fDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - fStartPt
			if delta.Magnitude >= 6 then
				fMoved = true
			end
			if fMoved then
				local cam = Workspace.CurrentCamera
				local vw = cam and cam.ViewportSize.X or 1280
				local vh = cam and cam.ViewportSize.Y or 720
				local baseLeft = fStartPos.X.Scale * vw + fStartPos.X.Offset - dockAnchor.X * dockW
				local baseTop = fStartPos.Y.Scale * vh + fStartPos.Y.Offset - dockAnchor.Y * dockH
				local nx = math.clamp(baseLeft + delta.X, 8, math.max(8, vw - dockW - 8))
				local ny = math.clamp(baseTop + delta.Y, 8, math.max(8, vh - dockH - 8))
				floatBtn.AnchorPoint = Vector2.zero
				dockAnchor = Vector2.zero
				floatBtn.Position = UDim2.fromOffset(nx, ny)
			end
		end
	end))
	dMaid:Give(UserInputService.InputEnded:Connect(function(inp)
		if fDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
			fDragging = false
			tween(floatScale, T.Spring or T.Fast, { Scale = 1 })
			if fMoved then
				local cam = Workspace.CurrentCamera
				local vw = cam and cam.ViewportSize.X or 1280
				local vh = cam and cam.ViewportSize.Y or 720
				local curX = floatBtn.Position.X.Scale * vw + floatBtn.Position.X.Offset
				local curY = floatBtn.Position.Y.Scale * vh + floatBtn.Position.Y.Offset
				if self._floatingSnap then
					if style == "orb" or style == "pill" then
						-- Magnetic snap to nearest left/right screen edge
						local snapX = (curX + dockW * 0.5) < (vw * 0.5) and 14 or math.max(14, vw - dockW - 14)
						local goal = UDim2.fromOffset(snapX, math.clamp(curY, 12, math.max(12, vh - dockH - 12)))
						self._floatingCustomPos = goal
						tween(floatBtn, T.Spring or T.Smooth, { Position = goal })
					else
						-- Snap cleanly to center if dropped near horizontal center
						if math.abs((curX + dockW * 0.5) - vw * 0.5) < 56 then
							local snapY = curY < 48 and (style == "notch" and 8 or 14) or (curY > vh - dockH - 48 and (vh - dockH - 14) or curY)
							local goal = UDim2.fromOffset(math.floor((vw - dockW) * 0.5), snapY)
							self._floatingCustomPos = goal
							tween(floatBtn, T.Spring or T.Smooth, { Position = goal })
						else
							self._floatingCustomPos = floatBtn.Position
						end
					end
				else
					self._floatingCustomPos = floatBtn.Position
				end
			else
				Util.playSound("open")
				self:Toggle()
			end
		end
	end))
	floatBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(floatStroke, T.Fast, { Transparency = 0 })
		tween(botGleam, T.Fast, { BackgroundTransparency = 0.25 })
		tween(floatScale, T.Fast, { Scale = 1.035 })
		if expandIconRef then
			expandIconRef.setColor(C.pureWhite, T.Fast)
		end
	end)
	floatBtn.MouseLeave:Connect(function()
		tween(floatStroke, T.Fast, { Transparency = 0.14 })
		tween(botGleam, T.Fast, { BackgroundTransparency = style == "notch" and 0.45 or 0.85 })
		tween(floatScale, T.Fast, { Scale = 1 })
	end)

	self.FloatingButton = floatBtn
	self._floatAnchor = dockAnchor
	self.maid:Give(dMaid)
	return floatBtn
end

function Window:_syncFloatingButton(animateIn)
	if not self.FloatingButton then
		return
	end
	local want
	if self._floatingMode == false or self._floatingMode == "Never" then
		want = false
	elseif self._floatingMode == true or self._floatingMode == "Always" then
		want = true
	else
		want = not self._visible
	end
	local wasVisible = self.FloatingButton.Visible
	self.FloatingButton.Visible = want
	if want then
		self:_refreshFloatingStats()
		if animateIn and not wasVisible and self._floatScale then
			self._floatScale.Scale = 0.76
			tween(self._floatScale, T.Spring or TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			self:_spawnDockPulse()
		end
	end
end

function Window:SetFloatingButton(mode)
	self._floatingMode = mode
	self:_syncFloatingButton(true)
end

function Window:SetFloatingStyle(style)
	self._floatingStyle = tostring(style or "island"):lower()
	self._floatingCustomPos = nil
	self:_rebuildFloatingDock()
	self:_syncFloatingButton(true)
	return self
end

function Window:GetFloatingStyle()
	return self._floatingStyle or "island"
end

function Window:SetFloatingSnap(enabled)
	self._floatingSnap = enabled == true
	return self
end

function Window:SetFloatingBadge(textOrNil)
	self._floatingBadge = textOrNil
	self:_refreshFloatingStats()
	return self
end

function Window:SetFloatingIcon(iconName)
	self._floatingIcon = tostring(iconName or "lunor")
	self:_rebuildFloatingDock()
	return self
end

function Window:SetHideKeyHint(show)
	self._floatingShowKey = show == true
	self:_refreshFloatingStats()
	return self
end

function Window:SetToggleKey(keyCodeOrNil)
	self.ToggleKey = keyCodeOrNil
	self:_refreshFloatingStats()
	return self
end

function Window:GetToggleKey()
	return self.ToggleKey
end

function Window:OnVisibilityChanged(callback)
	return self.VisibilityChanged:Connect(callback)
end

function Window:OnTabChanged(callback)
	return self.TabChanged:Connect(callback)
end

function Window:SetAccentColor(col)
	if typeof(col) == "Color3" then
		self._accentColor = col
	elseif type(col) == "string" then
		self._accentColor = Color3.fromHex(col)
	end
	if self.FloatingButton and self.FloatingButton.Parent then
		local gleam = self.FloatingButton:FindFirstChild("BottomGleam")
		if gleam then
			tween(gleam, T.Fast, { BackgroundColor3 = self._accentColor:Lerp(C.pureWhite, 0.35) })
		end
	end
	return self
end

function Window:GetAccentColor()
	return self._accentColor or C.violet
end

-- Lock / Unlock window body with a sleek pure-OLED frosted overlay sheet
function Window:IsLocked()
	return self._locked == true
end

function Window:Lock(reason, iconName)
	self._locked = true
	if self._lockOverlay and self._lockOverlay.Parent then
		local rl = self._lockOverlay:FindFirstChild("LockReason", true)
		if rl then
			rl.Text = tostring(reason or "Window is temporarily locked.")
		end
		self._lockOverlay.Visible = true
		return self
	end
	local ov = create("TextButton", {
		Name = "LockOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#040404"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 80,
	}, self.Container)
	corner(ov, R.Window or 18)
	tween(ov, T.Fast, { BackgroundTransparency = 0.24 })

	local box = create("Frame", {
		Name = "LockCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(296, 134),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 81,
	}, ov)
	corner(box, 18)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#141414")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060606")),
		}),
	}, box)
	stroke(box, Color3.fromHex("#363636"), 1.1)
	local bSc = create("UIScale", { Scale = 0.88 }, box)
	tween(bSc, T.Spring or T.Fast, { Scale = 1 })

	local coin = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 20),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Color3.fromHex("#181818"),
		BorderSizePixel = 0,
		ZIndex = 82,
	}, box)
	corner(coin, 12)
	stroke(coin, Color3.fromHex("#3A3A3A"), 1)
	Icons.create(coin, iconName or "lock", 18, C.pureWhite, UDim2.fromScale(0.5, 0.5), 83)

	label({
		Position = UDim2.new(0, 18, 0, 70),
		Size = UDim2.new(1, -36, 0, 18),
		Text = "Interface Locked",
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 82,
	}, box)
	label({
		Name = "LockReason",
		Position = UDim2.new(0, 18, 0, 90),
		Size = UDim2.new(1, -36, 0, 28),
		Text = tostring(reason or "Window is temporarily locked."),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#9E9E9E"),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 82,
	}, box)
	self._lockOverlay = ov
	return self
end

function Window:Unlock()
	self._locked = false
	if self._lockOverlay and self._lockOverlay.Parent then
		local ov = self._lockOverlay
		self._lockOverlay = nil
		local tw = tween(ov, T.Fast, { BackgroundTransparency = 1 })
		if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
			tw.Completed:Once(function()
				if ov.Parent then
					ov:Destroy()
				end
			end)
		else
			ov:Destroy()
		end
	end
	return self
end

-- Quick 1-liner Confirm modal helper
function Window:Confirm(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	return self:Dialog({
		Title = cfg.Title or "Confirm Action",
		Content = cfg.Message or cfg.Content or "Are you sure you want to continue?",
		Icon = cfg.Icon or (cfg.Danger and "alert" or "shield"),
		Buttons = {
			{
				Text = cfg.CancelText or "Cancel",
				Style = "cancel",
				Callback = cfg.OnCancel,
			},
			{
				Text = cfg.ConfirmText or "Confirm",
				Style = cfg.Danger and "danger" or "primary",
				Callback = cfg.OnConfirm,
			},
		},
	})
end

-- Quick 1-liner Pure-OLED Text Input Prompt modal with live validation
function Window:Prompt(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	local maid = Util.Maid.new()
	local alive = true
	local accent = self._accentColor or C.violet

	local ov = create("TextButton", {
		Name = "PromptOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 85,
	}, self.Gui)
	tween(ov, T.Fast, { BackgroundTransparency = 0.62 })

	local card = create("Frame", {
		Name = "PromptCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 10),
		Size = UDim2.fromOffset(352, 198),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 86,
	}, ov)
	corner(card, 18)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060606")),
		}),
	}, card)
	stroke(card, Color3.fromHex("#3C3C3C"), 1.1)
	local sc = create("UIScale", { Scale = 0.90 }, card)
	tween(sc, T.Spring or T.Fast, { Scale = 1 })
	tween(card, T.Fast, { Position = UDim2.fromScale(0.5, 0.5) })

	label({
		Position = UDim2.new(0, 20, 0, 18),
		Size = UDim2.new(1, -40, 0, 20),
		Text = tostring(cfg.Title or "Enter Value"),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		ZIndex = 87,
	}, card)
	label({
		Position = UDim2.new(0, 20, 0, 40),
		Size = UDim2.new(1, -40, 0, 26),
		Text = tostring(cfg.Message or cfg.Content or ""),
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#9E9E9E"),
		TextWrapped = true,
		ZIndex = 87,
	}, card)

	local well = create("Frame", {
		Position = UDim2.new(0, 20, 0, 78),
		Size = UDim2.new(1, -40, 0, 36),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 87,
	}, card)
	corner(well, 10)
	local wellStroke = stroke(well, Color3.fromHex("#2C2C2C"), 1.1)

	local submitPrompt
	local box = create("TextBox", {
		Name = "PromptInput",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(cfg.Default or ""),
		PlaceholderText = tostring(cfg.Placeholder or "Type here..."),
		PlaceholderColor3 = Color3.fromHex("#5A5A5A"),
		TextColor3 = C.pureWhite,
		TextSize = 12,
		Font = F.Regular,
		ClearTextOnFocus = false,
		ZIndex = 88,
	}, well)
	box.Focused:Connect(function()
		tween(wellStroke, T.Fast, { Color = accent:Lerp(C.pureWhite, 0.2) })
	end)
	box.FocusLost:Connect(function(enter)
		tween(wellStroke, T.Fast, { Color = Color3.fromHex("#2C2C2C") })
		if enter and alive then
			submitPrompt()
		end
	end)

	local errLbl = label({
		Name = "PromptError",
		Position = UDim2.new(0, 22, 0, 118),
		Size = UDim2.new(1, -44, 0, 16),
		Text = "",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = Color3.fromHex("#FCA5A5"),
		ZIndex = 87,
	}, card)

	local pHandle = { Instance = ov, Input = box }
	function pHandle:Close(fireCancel)
		if not alive then
			return
		end
		alive = false
		maid:Destroy()
		if fireCancel and type(cfg.OnCancel) == "function" then
			task.spawn(cfg.OnCancel)
		end
		if ov.Parent then
			ov:Destroy()
		end
	end
	function pHandle:IsOpen()
		return alive
	end

	local cancelBtn = create("TextButton", {
		Name = "PromptCancel",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 20, 1, -18),
		Size = UDim2.new(0.45, -4, 0, 34),
		BackgroundColor3 = Color3.fromHex("#111111"),
		AutoButtonColor = false,
		Text = tostring(cfg.CancelText or "Cancel"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = Color3.fromHex("#D4D4D4"),
		BorderSizePixel = 0,
		ZIndex = 87,
	}, card)
	corner(cancelBtn, 99)
	stroke(cancelBtn, Color3.fromHex("#2F2F2F"), 1)
	cancelBtn.MouseButton1Click:Connect(function()
		Util.playSound("close")
		pHandle:Close(true)
	end)

	local okBtn = create("TextButton", {
		Name = "PromptSubmit",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -18),
		Size = UDim2.new(0.55, -4, 0, 34),
		BackgroundColor3 = C.pureWhite,
		AutoButtonColor = false,
		Text = tostring(cfg.ConfirmText or "Submit"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 87,
	}, card)
	corner(okBtn, 99)
	create("UIGradient", {
		Rotation = 18,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, accent:Lerp(C.pureWhite, 0.14)),
			ColorSequenceKeypoint.new(1, accent:Lerp(Color3.fromHex("#000000"), 0.22)),
		}),
	}, okBtn)

	submitPrompt = function()
		if not alive then
			return
		end
		local txt = box.Text
		if type(cfg.Validator) == "function" then
			local ok, valid, msg = pcall(cfg.Validator, txt)
			if not ok or valid ~= true then
				Util.playSound("error")
				errLbl.Text = tostring(msg or (not ok and valid) or "Invalid input.")
				tween(wellStroke, T.Fast, { Color = C.red })
				return
			end
		end
		Util.playSound("success")
		pHandle:Close(false)
		if type(cfg.OnSubmit) == "function" then
			task.spawn(cfg.OnSubmit, txt)
		end
	end
	okBtn.MouseButton1Click:Connect(submitPrompt)
	pHandle.Submit = submitPrompt

	maid:Give(UserInputService.InputBegan:Connect(function(inp, processed)
		if not processed and alive and inp.KeyCode == Enum.KeyCode.Escape then
			pHandle:Close(true)
		end
	end))
	self.maid:Give(maid)
	return pHandle
end

-- Draggable pure-OLED floating multi-chip Status Bar HUD
function Window:CreateStatusBar(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	if self.StatusBar and self.StatusBar.Destroy then
		self.StatusBar:Destroy()
	end
	local sMaid = Util.Maid.new()
	local anchorBottom = cfg.Position == nil and (cfg.Anchor ~= "Top")
	local bar = create("Frame", {
		Name = "StatusBarHUD",
		AnchorPoint = Vector2.new(0.5, anchorBottom and 1 or 0),
		Position = cfg.Position or (anchorBottom and UDim2.new(0.5, 0, 1, -14) or UDim2.new(0.5, 0, 0, 64)),
		Size = UDim2.fromOffset(180, 32),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		Visible = cfg.Visible ~= false,
		ZIndex = 45,
	}, self.Gui)
	corner(bar, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, bar)
	stroke(bar, Color3.fromHex("#323232"), 1, 0.14)

	local chipsHolder = create("Frame", {
		Name = "Chips",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 46,
	}, bar)
	local layout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, chipsHolder)
	local _ = layout

	local chips = {}
	local orderIdx = 0
	local function recalcWidth()
		local total, n = 22, 0
		for _, ch in pairs(chips) do
			if ch.frame.Parent then
				total += ch.width
				n += 1
			end
		end
		if n > 1 then
			total += (n - 1) * 8
		end
		bar.Size = UDim2.fromOffset(math.clamp(total, 110, 680), 32)
	end

	-- Draggable HUD bar
	if cfg.Draggable ~= false then
		local drag, sp, spos = false, Vector2.zero, bar.Position
		bar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				drag = true
				sp = Vector2.new(inp.Position.X, inp.Position.Y)
				spos = bar.Position
			end
		end)
		sMaid:Give(UserInputService.InputChanged:Connect(function(inp)
			if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = Vector2.new(inp.Position.X, inp.Position.Y) - sp
				bar.Position = UDim2.new(spos.X.Scale, spos.X.Offset + d.X, spos.Y.Scale, spos.Y.Offset + d.Y)
			end
		end))
		sMaid:Give(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				drag = false
			end
		end))
	end

	local win = self
	local sb = { Instance = bar }
	function sb:SetChip(id, chipLabel, chipValue, dotColor)
		local key = tostring(id)
		local lStr = tostring(chipLabel or key)
		local vStr = tostring(chipValue or "")
		local col = typeof(dotColor) == "Color3" and dotColor
			or (type(dotColor) == "string" and Color3.fromHex(dotColor))
			or C.green
		local hasDot = dotColor ~= false
		local textStr = vStr ~= "" and (lStr .. "  " .. vStr) or lStr
		local w = math.clamp(math.floor(#textStr * 5.9 + (hasDot and 24 or 14)), 48, 200)
		local entry = chips[key]
		if not entry then
			orderIdx += 1
			local f = create("Frame", {
				Name = "Chip_" .. key,
				LayoutOrder = orderIdx,
				Size = UDim2.fromOffset(w, 20),
				BackgroundColor3 = Color3.fromHex("#0B0B0B"),
				BorderSizePixel = 0,
				ZIndex = 47,
			}, chipsHolder)
			corner(f, 99)
			stroke(f, Color3.fromHex("#252525"), 1)
			local d = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 7, 0.5, 0),
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = col,
				Visible = hasDot,
				BorderSizePixel = 0,
				ZIndex = 48,
			}, f)
			corner(d, 99)
			local lbl = label({
				Position = UDim2.fromOffset(hasDot and 16 or 7, 0),
				Size = UDim2.new(1, -(hasDot and 22 or 14), 1, 0),
				Text = textStr,
				TextSize = 10,
				Font = Enum.Font.Code,
				TextColor3 = Color3.fromHex("#E5E5E5"),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 48,
			}, f)
			entry = { frame = f, dot = d, lbl = lbl, width = w }
			chips[key] = entry
		else
			entry.width = w
			entry.frame.Size = UDim2.fromOffset(w, 20)
			entry.lbl.Text = textStr
			entry.dot.Visible = hasDot
			entry.dot.BackgroundColor3 = col
		end
		recalcWidth()
		return self
	end
	function sb:RemoveChip(id)
		local key = tostring(id)
		local entry = chips[key]
		if entry then
			if entry.frame.Parent then
				entry.frame:Destroy()
			end
			chips[key] = nil
			recalcWidth()
		end
		return self
	end
	function sb:SetVisible(v)
		bar.Visible = v == true
		return self
	end
	function sb:IsVisible()
		return bar.Visible == true
	end
	function sb:Destroy()
		sMaid:Destroy()
		if bar.Parent then
			bar:Destroy()
		end
		if win.StatusBar == sb then
			win.StatusBar = nil
		end
	end

	if type(cfg.Chips) == "table" then
		for _, ch in ipairs(cfg.Chips) do
			sb:SetChip(ch.Id or ch.Label, ch.Label, ch.Value, ch.Color)
		end
	end
	self.StatusBar = sb
	self.maid:Give(sMaid)
	return sb
end

function Window:IsVisible()
	return self._visible == true
end

function Window:SetVisible(visible, instant)
	visible = visible == true
	local changed = self._visible ~= visible
	self._visible = visible
	self.Gui.Enabled = true
	local slideOffset = (self._floatingStyle == "island" or self._floatingStyle == "notch") and -20 or 16
	if visible then
		self.Container.Visible = true
		local target = self._baseScale or 1
		local restPos = self._savedContainerPos or UDim2.fromScale(0.5, 0.5)
		if instant then
			self.UIScale.Scale = target
			self.Container.Position = restPos
		else
			self.UIScale.Scale = target * 0.90
			self.Container.Position = UDim2.new(restPos.X.Scale, restPos.X.Offset, restPos.Y.Scale, restPos.Y.Offset + slideOffset)
			tween(self.UIScale, T.Spring or T.Smooth, { Scale = target })
			tween(self.Container, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = restPos })
		end
		self:_syncFloatingButton(false)
		task.defer(function()
			self.Hover:Refresh()
		end)
	else
		self:_closePopovers()
		if self.Container and self.Container.Visible then
			self._savedContainerPos = self.Container.Position
		end
		local restPos = self._savedContainerPos or UDim2.fromScale(0.5, 0.5)
		self:_syncFloatingButton(not instant)
		if instant then
			self.Container.Visible = false
		else
			local goalPos = UDim2.new(restPos.X.Scale, restPos.X.Offset, restPos.Y.Scale, restPos.Y.Offset + slideOffset)
			tween(self.Container, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = goalPos })
			local t = tween(self.UIScale, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = (self._baseScale or 1) * 0.89 })
			if t and t.PlaybackState ~= Enum.PlaybackState.Completed then
				t.Completed:Once(function()
					if not self._visible and self.Container and self.Container.Parent then
						self.Container.Visible = false
						self.Container.Position = restPos
					end
				end)
			else
				self.Container.Visible = false
				self.Container.Position = restPos
			end
		end
	end
	if changed and self.VisibilityChanged then
		self.VisibilityChanged:Fire(visible)
	end
end

function Window:GetStreakInfo(folder)
	return Streak.GetInfo(self._uniqueId or self.Title, folder)
end

function Window:ShowStreak(cfg)
	local scfg = type(cfg) == "table" and table.clone(cfg) or {}
	scfg.Key = scfg.Key or scfg.StorageKey or self._uniqueId or self.Title
	scfg.Parent = scfg.Parent or (self.Gui and self.Gui.Parent)
	local handle, info = Streak.Show(scfg)
	self.StreakInfo = info
	if self._floatingStyle == "island" and self._rebuildFloatingDock then
		self:_rebuildFloatingDock()
	elseif self._refreshFloatingStats then
		self:_refreshFloatingStats()
	end
	if handle then
		self.ActiveStreak = handle
		self.maid:Give(handle)
	end
	return handle, info
end

function Window:Toggle()
	self:SetVisible(not self._visible)
end

function Window:Unload()
	self:Destroy()
end

function Window:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	local reg = getGlobalRegistry()
	if self._uniqueId and reg[self._uniqueId] == self then
		reg[self._uniqueId] = nil
	end
	if self._uniqueId and Library.ActiveWindows[self._uniqueId] == self then
		Library.ActiveWindows[self._uniqueId] = nil
	end
	for _, loop in pairs(self._loops) do
		pcall(loop.Destroy, loop)
	end
	self:CloseCommandPalette(true)
	self:_hideTooltip()
	table.clear(self._keybinds)
	table.clear(self._commands)
	table.clear(self._loops)
	table.clear(self._flagListeners)
	self.maid:Destroy()
	self.TabChanged:Destroy()
	self.NavChanged:Destroy()
	self.Gui:Destroy()
end

function Nav:_applyState(instant)
	self._btnState.apply(instant)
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
	local str = value ~= nil and tostring(value) or ""
	self.BadgeFrame.Visible = value ~= nil
	self.BadgeLabel.Text = str
	if value ~= nil then
		self.BadgeFrame.Size = UDim2.fromOffset(math.clamp(#str * 6 + 12, 18, 30), 17)
		Util.pop(self.BadgeFrame, 1.24)
	end
end

function Nav:SetTitle(text)
	self.Title = tostring(text or "")
	if self.TitleLabel then
		self.TitleLabel.Text = self.Title
	end
	self.Window:_updateBreadcrumb()
end

function Nav:AddGroup(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	local window = self.Window
	local group = setmetatable({
		Window = window,
		Nav = self,
		Id = cfg.Id,
		Title = cfg.Title,
		Prefix = cfg.Prefix or cfg.Title or "Tab",
		Editable = cfg.Editable == true,
		Addable = cfg.Addable == true or cfg.AddLabel ~= nil,
		AddLabel = cfg.AddLabel or "Add",
		OnAdd = cfg.OnAdd,
		Collapsed = cfg.Collapsed == true,
		tabs = {},
	}, Group)

	local gUi = TabsBar.createGroup(self.Scroller, {
		Id = group.Id,
		Title = group.Title,
		Collapsed = group.Collapsed,
		Addable = group.Addable,
		AddLabel = group.AddLabel,
	}, #self.groups + 1, window.Hover, window.maid, function(isCollapsed)
		group.Collapsed = isCollapsed
	end, function()
		if group.OnAdd then
			task.spawn(group.OnAdd, group)
		else
			local tab = group:AddTab({
				Name = group.Prefix .. " " .. (#group.tabs + 1),
				Count = 0,
			})
			tab:Select()
		end
	end)

	group.Holder = gUi.Holder
	group.Items = gUi.Items
	group.AddRow = gUi.AddRow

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
	window.tabCounter += 1

	local id = cfg.Id or ("tab_" .. window.tabCounter)
	if window.tabsById[id] then
		warn("Duplicate tab id: " .. id)
		id = id .. "_" .. window.tabCounter
	end

	local locked = cfg.Locked == true or cfg.Pinned == true

	local tab = setmetatable({
		Window = window,
		Nav = nav,
		Group = self,
		Id = id,
		Name = cfg.Name or id,
		IconKey = cfg.Icon or "dot",
		Count = cfg.Count,
		Locked = locked,
		Pinned = locked,
		HideBreadcrumb = cfg.HideBreadcrumb == true,
		sectionCounter = 0,
		maid = Util.Maid.new(),
		Destroyed = Util.Signal.new(),
	}, Tab)

	local rowObj = TabsBar.createTabRow(self.Items, nav.Scroller, {
		Id = id,
		Name = tab.Name,
		Icon = tab.IconKey,
		Count = tab.Count,
		Locked = locked,
		Pinned = locked,
	}, #self.tabs + 1, self.Editable, window.Hover, tab.maid, {
		isActive = function()
			return nav.activeTab == tab
		end,
		onSelect = function()
			tab:Select()
		end,
		onMove = function(delta)
			tab:Move(delta)
		end,
		onDelete = function()
			tab:Destroy()
		end,
	})

	tab._rowObj = rowObj
	tab.Row = rowObj.Frame
	tab.RowStroke = rowObj.Stroke
	tab.RowIcon = rowObj.Icon
	tab.RowName = rowObj.Name
	tab.RowCount = rowObj.Count
	tab.Actions = rowObj.Actions

	tab.Page = createFadeGroup(window.PageHolder, id)
	tab.Scroller = createScroller(tab.Page, { 2, 4, 14, 0 })
	Util.list(tab.Scroller, 12)

	local header = create("Frame", {
		Name = "Header",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = cfg.HideHeader ~= true,
	}, tab.Scroller)
	padding(header, 2, 4, 4, 2)
	Util.list(header, 3)
	local titleRow = create("Frame", {
		Name = "TitleRow",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
	}, header)
	local headerBadgeW = 0
	if cfg.Badge and cfg.Badge ~= "" then
		local bStr = tostring(cfg.Badge)
		headerBadgeW = math.clamp(#bStr * 6.5 + 28, 60, 118)
		local bfg, bbg, bbr, bdot = C.textSoft, Color3.fromHex("#181818"), Color3.fromHex("#303030"), C.accentLight
		local bStrokeT = 0.15
		if cfg.BadgeTone == "green" or cfg.BadgeTone == "success" then
			bfg, bbg, bbr, bdot, bStrokeT = C.green, C.greenPillBg, C.green, C.green, 0.65
		elseif cfg.BadgeTone == "violet" or cfg.BadgeTone == "accent" then
			bfg, bbg, bbr, bdot, bStrokeT = C.accentLight, C.accentPillBg, C.accentLight, C.accentLight, 0.65
		elseif cfg.BadgeTone == "yellow" or cfg.BadgeTone == "warning" then
			bfg, bbg, bbr, bdot, bStrokeT = C.yellow, C.yellowPillBg, C.yellow, C.yellow, 0.65
		elseif cfg.BadgeTone == "blue" then
			bfg, bbg, bbr, bdot, bStrokeT = C.blue, C.bluePillBg, C.blue, C.blue, 0.65
		end
		local hPill = create("Frame", {
			Name = "HeaderBadge",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(headerBadgeW, 24),
			BackgroundColor3 = bbg,
			BorderSizePixel = 0,
		}, titleRow)
		corner(hPill, R.Pill)
		stroke(hPill, bbr, 1, bStrokeT)
		local hDot = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = bdot,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, hPill)
		corner(hDot, R.Pill)
		if cfg.BadgeTone == "green" or cfg.BadgePulse then
			Util.pulseDot(hDot, tab.maid, 2.1)
		end
		label({
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -24, 1, 0),
			Text = bStr,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = bfg,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, hPill)
	end
	tab.PageTitle = label({
		Name = "Title",
		Size = UDim2.new(1, headerBadgeW > 0 and -(headerBadgeW + 12) or 0, 1, 0),
		Text = cfg.Title or tab.Name,
		TextSize = 21,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, titleRow)
	tab.PageDescription = label({
		Name = "Description",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Description or "",
		TextSize = 12,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = cfg.Description ~= nil and cfg.Description ~= "",
	}, header)

	tab.maid:Give(tab.Page)
	tab.maid:Give(tab.Destroyed)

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
	self._rowObj.apply(instant)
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
	local changed = self.Count ~= count
	self.Count = count
	self.RowCount.Text = count ~= nil and tostring(count) or ""
	self:_applyState(true)
	if changed and count ~= nil and self._rowObj and self._rowObj.bumpCount then
		self._rowObj.bumpCount()
	end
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

-- General-purpose modern dashboard widgets on Tab
function Tab:AddBentoRow(cfg)
	return Widgets.BentoRow(self, cfg)
end

function Tab:AddHeroMetricCard(cfg)
	return Widgets.HeroMetricCard(self, cfg)
end

function Tab:AddTabbedTable(cfg)
	return Widgets.TabbedTable(self, cfg)
end

function Tab:AddCashflowCard(cfg)
	return Widgets.CashflowCard(self, cfg)
end

function Tab:AddAreaChartCard(cfg)
	return Widgets.AreaChartCard(self, cfg)
end

function Tab:AddSegmentedDonutCard(cfg)
	return Widgets.SegmentedDonutCard(self, cfg)
end

function Tab:AddSpotlightCard(cfg)
	return Widgets.SpotlightCard(self, cfg)
end

function Tab:AddTileDeckCard(cfg)
	return Widgets.TileDeckCard(self, cfg)
end

function Tab:AddBannerCard(cfg)
	return Widgets.BannerCard(self, cfg)
end

function Tab:AddStatRow(cards, height)
	return Widgets.StatRow(self, cards, height)
end

function Tab:AddChartRow(cards, height)
	return Widgets.ChartRow(self, cards, height)
end

function Tab:AddQuickActions(cfg)
	return Widgets.QuickActions(self, cfg)
end

function Tab:AddTable(cfg)
	return Widgets.Table(self, cfg)
end

function Tab:AddDashboardGrid(cfg)
	return Widgets.DashboardGrid(self, cfg)
end

function Tab:AddCardStrip(cfg)
	return Widgets.CardStrip(self, cfg)
end

function Tab:AddCardGrid(cfg)
	return Widgets.CardGrid(self, cfg)
end

function Tab:AddSection(cfg, parentOverride, propsOverride)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	local targetParent = parentOverride or self.Scroller
	if not parentOverride then
		self.sectionCounter += 1
	end

	local cardProps = {
		Name = "Section",
		LayoutOrder = parentOverride and 0 or self.sectionCounter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		ClipsDescendants = true,
	}
	if propsOverride then
		for k, v in propsOverride do
			cardProps[k] = v
		end
	end

	local card = Util.card(targetParent, cardProps, R.Card, C.pureWhite, cfg.Glow)
	-- Pure OLED black recessed tray (zero blue/grey cast)
	create("UIGradient", {
		Name = "TrayGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#0A0A0A")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#070707")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, card)
	local secStroke = card:FindFirstChildOfClass("UIStroke")
	if secStroke then
		secStroke.Color = C.pureWhite
		secStroke.Transparency = 0.16
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#2B2B2B")),
				ColorSequenceKeypoint.new(0.35, Color3.fromHex("#1A1A1A")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#121212")),
			}),
		}, secStroke)
	end
	if not cfg.Glow then
		Util.topHighlight(card, 0.72, 6)
	end

	-- Keep content in its own ZIndex=2 container so AmbientGlow stays flush edge-to-edge
	local fillHeight = propsOverride ~= nil and propsOverride.AutomaticSize == Enum.AutomaticSize.None
	local inner = create("Frame", {
		Name = "Inner",
		Size = fillHeight and UDim2.fromScale(1, 1) or UDim2.new(1, 0, 0, 0),
		AutomaticSize = fillHeight and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, card)
	Util.list(inner, 0)

	local section = setmetatable({
		Window = self.Window,
		Tab = self,
		Region = self.Scroller,
		Card = card,
		counter = 0,
		collapsed = cfg.Collapsed == true,
		maid = Util.Maid.new(),
	}, Section)

	local hdrDivider, collapseArrow
	if cfg.Title then
		local subText = cfg.Subtitle or cfg.Description
		local hasSub = subText ~= nil and subText ~= ""
		local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
		local collapsible = cfg.Collapsible == true
		local hdrH = hasSub and 56 or 46

		local hdr = create("Frame", {
			Name = "Header",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, hdrH),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, inner)
		-- Real-Roblox rx=0-safe rounded header band (concentric top corners + bottom filler)
		local isVibrantGlow = cfg.Glow == "aurora" or cfg.Glow == "violet" or cfg.Glow == "emerald" or cfg.Glow == "blue"
		local hdrBg = create("Frame", {
			Name = "HeaderBg",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = isVibrantGlow and 0.55 or 0,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, hdr)
		corner(hdrBg, R.Card)
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#101010")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#090909")),
			}),
		}, hdrBg)
		local hdrSquare = create("Frame", {
			Name = "HeaderFlatBot",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, R.Card),
			BackgroundColor3 = Color3.fromHex("#090909"),
			BackgroundTransparency = isVibrantGlow and 0.55 or 0,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, hdr)
		local hdrContent = create("Frame", {
			Name = "HeaderContent",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, hdr)
		padding(hdrContent, 0, 16, 0, 16)

		local textX = 0
		if hasIcon then
			local iconBox = create("Frame", {
				Name = "IconTile",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(30, 30),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 4,
			}, hdrContent)
			corner(iconBox, 9)
			create("UIGradient", {
				Rotation = 135,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#1C1C1C")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#0E0E0E")),
				}),
			}, iconBox)
			stroke(iconBox, Color3.fromHex("#2E2E2E"), 1, 0.14)
			Icons.create(iconBox, cfg.Icon, 13, C.text, UDim2.fromScale(0.5, 0.5), 5)
			textX = 40
		end

		local rightReserve = (cfg.Badge and 104 or 0) + (collapsible and 28 or 0)
		local title = label({
			Name = "Title",
			Position = UDim2.new(0, textX, 0, hasSub and 11 or 0),
			Size = UDim2.new(1, -(textX + rightReserve), hasSub and 0 or 1, hasSub and 18 or 0),
			Text = cfg.Title,
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
		}, hdrContent)
		section.TitleLabel = title

		if hasSub then
			label({
				Name = "Subtitle",
				Position = UDim2.new(0, textX, 0, 30),
				Size = UDim2.new(1, -(textX + rightReserve), 0, 14),
				Text = tostring(subText),
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = Color3.fromHex("#7A7A7A"),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 4,
			}, hdrContent)
		end

		if cfg.Badge and cfg.Badge ~= "" then
			local toneFg = C.textSoft
			local toneBg = Color3.fromHex("#1B1B1B")
			local toneStroke = Color3.fromHex("#303030")
			local dotColor = C.accentLight
			local strokeTrans = 0.15
			if cfg.BadgeTone == "green" or cfg.BadgeTone == "success" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.green, C.greenPillBg, C.green, C.green, 0.65
			elseif cfg.BadgeTone == "yellow" or cfg.BadgeTone == "warning" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.yellow, C.yellowPillBg, C.yellow, C.yellow, 0.65
			elseif cfg.BadgeTone == "red" or cfg.BadgeTone == "error" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.red, C.redPillBg, C.red, C.red, 0.65
			elseif cfg.BadgeTone == "violet" or cfg.BadgeTone == "accent" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.accentLight, C.accentPillBg, C.accentLight, C.accentLight, 0.65
			elseif cfg.BadgeTone == "blue" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.blue, C.bluePillBg, C.blue, C.blue, 0.65
			end
			local bStr = tostring(cfg.Badge)
			local bw = math.clamp(#bStr * 6.4 + 28, 56, 100)
			local pill = create("Frame", {
				Name = "Badge",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, collapsible and -28 or 0, 0.5, 0),
				Size = UDim2.fromOffset(bw, 22),
				BackgroundColor3 = toneBg,
				BorderSizePixel = 0,
				ZIndex = 4,
			}, hdrContent)
			corner(pill, R.Pill)
			stroke(pill, toneStroke, 1, strokeTrans)
			local dot = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 9, 0.5, 0),
				Size = UDim2.fromOffset(4, 4),
				BackgroundColor3 = dotColor,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, pill)
			corner(dot, R.Pill)
			if cfg.BadgePulse == true or (cfg.BadgePulse ~= false and (cfg.BadgeTone == "green" or cfg.BadgeTone == "success")) then
				Util.pulseDot(dot, section.maid, 2.2)
			end
			label({
				Position = UDim2.fromOffset(16, 0),
				Size = UDim2.new(1, -22, 1, 0),
				Text = bStr,
				TextSize = 9,
				Font = F.Medium,
				TextColor3 = toneFg,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
			}, pill)
		end

		if collapsible then
			collapseArrow = Icons.create(hdrContent, "chevdown", 12, C.secondary, UDim2.new(1, -8, 0.5, 0), 5)
			collapseArrow.holder.Rotation = section.collapsed and -90 or 0
			local hBtn = create("TextButton", {
				Name = "CollapseHit",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 6,
			}, hdr)
			hBtn.MouseButton1Click:Connect(function()
				Util.playSound("click")
				section:SetCollapsed(not section.collapsed)
			end)
		end

		hdrDivider = create("Frame", {
			Name = "HeaderDivider",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			Visible = not section.collapsed,
			ZIndex = 3,
		}, inner)
		create("UIGradient", {
			Color = ColorSequence.new(Color3.fromHex("#232323")),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.18),
				NumberSequenceKeypoint.new(0.88, 0.18),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, hdrDivider)

		-- Hide HeaderFlatBot when section is collapsed so bottom corners stay round!
		section._hdrSquare = hdrSquare
		hdrSquare.Visible = not section.collapsed

		self.Window:_registerSearch("Section", cfg.Title, self.Name, self)
	end

	section.Body = create("Frame", {
		Name = "Body",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = not section.collapsed,
		ZIndex = 3,
	}, inner)
	padding(section.Body, 12, 13, 13, 13)
	Util.list(section.Body, 8)

	function section:SetCollapsed(collapsed)
		self.collapsed = collapsed == true
		self.Body.Visible = not self.collapsed
		if self._hdrSquare then
			self._hdrSquare.Visible = not self.collapsed
		end
		if hdrDivider then
			hdrDivider.Visible = not self.collapsed
		end
		if collapseArrow then
			tween(collapseArrow.holder, T.Spring or T.Slow, { Rotation = self.collapsed and -90 or 0 })
		end
		task.defer(function()
			self.Window.Hover:Refresh()
		end)
	end

	self.maid:Give(section)
	return section
end

function Section:AddDivider(text)
	return Elements.Divider(self, text)
end

function Section:AddButton(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Button", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Button(self, cfg)
end

function Section:AddToggle(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Toggle", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Toggle(self, cfg)
end

function Section:AddLabel(cfg)
	return Elements.Label(self, cfg)
end

function Section:AddParagraph(cfg)
	return Elements.Paragraph(self, cfg)
end

function Section:AddSlider(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Slider", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Slider(self, cfg)
end

function Section:AddDropdown(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Dropdown", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Dropdown(self, cfg)
end

function Section:AddInput(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Input", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Input(self, cfg)
end

function Section:AddKeybind(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Keybind", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Keybind(self, cfg)
end

function Section:AddColorPicker(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Color", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.ColorPicker(self, cfg)
end

function Section:AddSegmented(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Mode", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Segmented(self, cfg)
end

function Section:AddProgress(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Progress", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Progress(self, cfg)
end

function Section:AddMultiButton(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Actions", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.MultiButton(self, cfg)
end

function Section:AddRangeSlider(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Range", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.RangeSlider(self, cfg)
end

function Section:AddStepper(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Counter", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Stepper(self, cfg)
end

function Section:AddTagPicker(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Tags", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.TagPicker(self, cfg)
end

function Section:AddCopyField(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Copy", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.CopyField(self, cfg)
end

function Section:AddConsole(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Log", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Console(self, cfg)
end

function Section:AddCheckbox(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Checkbox", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Checkbox(self, cfg)
end

function Section:AddStatusBadge(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Status", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.StatusBadge(self, cfg)
end

-- Auto-syncing live Player selector dropdown (updates automatically on PlayerAdded / PlayerRemoving)
function Section:AddPlayerDropdown(cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or table.clone(cfg or {})
	local excludeLocal = cfg.ExcludeLocal ~= false
	local showDisplay = cfg.ShowDisplayName == true
	local labelToPlayer = {}

	local function buildList()
		table.clear(labelToPlayer)
		local out = {}
		local lp = Players.LocalPlayer
		local ok, plist = pcall(Players.GetPlayers, Players)
		if ok and type(plist) == "table" then
			for _, pl in ipairs(plist) do
				if not excludeLocal or pl ~= lp then
					local lbl = (showDisplay and pl.DisplayName and pl.DisplayName ~= pl.Name)
						and (pl.DisplayName .. " (@" .. pl.Name .. ")")
						or pl.Name
					labelToPlayer[lbl] = pl
					table.insert(out, lbl)
				end
			end
		end
		table.sort(out)
		return out
	end

	cfg.Name = cfg.Name or "Select Player"
	cfg.Icon = cfg.Icon or "users"
	if cfg.Searchable == nil then
		cfg.Searchable = true
	end
	cfg.SearchPlaceholder = cfg.SearchPlaceholder or "Search players..."
	cfg.Options = buildList()

	local dd = self:AddDropdown(cfg)
	function dd:RefreshPlayers()
		self:Refresh(buildList(), true)
	end
	function dd:GetSelectedPlayer()
		local v = self:GetValue()
		if type(v) == "table" then
			return v[1] and labelToPlayer[v[1]] or nil
		end
		return v and labelToPlayer[v] or nil
	end
	function dd:GetSelectedPlayers()
		local out = {}
		local v = self:GetValue()
		if type(v) == "table" then
			for _, k in ipairs(v) do
				if labelToPlayer[k] then
					table.insert(out, labelToPlayer[k])
				end
			end
		elseif v and labelToPlayer[v] then
			table.insert(out, labelToPlayer[v])
		end
		return out
	end

	if Players.PlayerAdded then
		self.maid:Give(Players.PlayerAdded:Connect(function()
			dd:RefreshPlayers()
		end))
	end
	if Players.PlayerRemoving then
		self.maid:Give(Players.PlayerRemoving:Connect(function()
			task.defer(function()
				if dd.Instance and dd.Instance.Parent then
					dd:RefreshPlayers()
				end
			end)
		end))
	end
	return dd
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
