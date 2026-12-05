--[[
	TestLib — Standalone Bundled Library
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
		└── Elements (Elements.lua)

	Topological module order:
		1. Theme (Theme.lua) [sha256:862eac7f295d] — deps: none
		2. Util (Util.lua) [sha256:03b8b3e49955] — deps: Theme
		3. Icons (Icons.lua) [sha256:10cc928281e6] — deps: Util
		4. Elements (Elements.lua) [sha256:42f07c302ce4] — deps: Util, Theme, Icons
		5. Library (Library.lua) [sha256:530198a8c83b] — deps: Theme, Util, Icons, Elements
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
end

-- ============================================================================
-- [1/5] Module: Library.Theme (source: Theme.lua)
-- ============================================================================
__register("Library.Theme", function(script, require)
local Theme = {}

Theme.Colors = {
	background = Color3.fromHex("#080808"),
	sidebar = Color3.fromHex("#090909"),
	panel = Color3.fromHex("#111111"),
	card = Color3.fromHex("#202020"),
	cardHover = Color3.fromHex("#262626"),
	selected = Color3.fromHex("#303030"),
	hover = Color3.fromHex("#151515"),
	text = Color3.fromHex("#F2F2F2"),
	textSoft = Color3.fromHex("#B8B8B8"),
	secondary = Color3.fromHex("#858585"),
	muted = Color3.fromHex("#4E4E4E"),
	accent = Color3.fromHex("#FFB52E"),
	border = Color3.fromHex("#242424"),
	danger = Color3.fromHex("#D9534F"),
	success = Color3.fromHex("#4CAF50"),
	white = Color3.fromHex("#FFFFFF"),
	black = Color3.fromHex("#0A0A0A"),
}

Theme.Tween = {
	Fast = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

Theme.Sizes = {
	Nav = 76,
	Sidebar = 260,
	Topbar = 52,
	Row = 38,
}

return Theme
end)

-- ============================================================================
-- [2/5] Module: Library.Util (source: Util.lua)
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
		Padding = UDim.new(0, padding or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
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

function Util.escape(text)
	text = string.gsub(text, "&", "&amp;")
	text = string.gsub(text, "<", "&lt;")
	text = string.gsub(text, ">", "&gt;")
	return text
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
-- [3/5] Module: Library.Icons (source: Icons.lua)
-- ============================================================================
__register("Library.Icons", function(script, require)
local Util = require(script.Parent.Util)

local Icons = {}

Icons.Shapes = {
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
	close = { { 10, 10, 14, 2, "f", 1, 45 }, { 10, 10, 14, 2, "f", 1, -45 } },
	logo = { { 10, 10, 16, 16, "o", 8 }, { 10, 10, 6, 6, "f", 3 } },
	settings = { { 10, 5, 14, 2, "f", 1 }, { 10, 10, 14, 2, "f", 1 }, { 10, 15, 14, 2, "f", 1 }, { 6, 5, 4, 4, "f", 2 }, { 13, 10, 4, 4, "f", 2 }, { 7, 15, 4, 4, "f", 2 } },
	star = { { 10, 10, 10, 10, "o", 2, 0 }, { 10, 10, 10, 10, "o", 2, 45 } },
}

Icons.Images = {}

function Icons.Register(name, definition)
	if type(definition) == "string" or (type(definition) == "table" and definition.Image) then
		Icons.Images[name] = definition
	else
		Icons.Shapes[name] = definition
	end
end

function Icons.create(parent, key, px, color, position)
	local holder = Util.create("Frame", {
		Name = "Icon_" .. key,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(px, px),
		BackgroundTransparency = 1,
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
			}, canvas)
			Util.corner(shape, spec[6] or 0)
			if spec[5] == "f" then
				parts[#parts + 1] = { instance = shape, property = "BackgroundColor3" }
			else
				local stroke = Util.stroke(shape, color, 1.6, 0)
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
-- [4/5] Module: Library.Elements (source: Elements.lua)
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
		Size = UDim2.fromOffset(134, 28),
		BackgroundColor3 = C.hover,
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
	Util.corner(box, 7)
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
		Size = UDim2.fromOffset(80, 26),
		BackgroundColor3 = C.hover,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(button, 7)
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
-- [5/5] Module: Library (source: Library.lua)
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

local C = Theme.Colors
local T = Theme.Tween
local S = Theme.Sizes

local create, tween, label = Util.create, Util.tween, Util.label

local Library = {}
Library.Icons = Icons
Library.Theme = Theme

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
		BackgroundColor3 = C.background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	Util.corner(container, 16)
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
		Size = UDim2.new(0, S.Nav, 1, 0),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
	}, container)
	create("Frame", {
		Name = "Divider",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, navBar)

	local logo = create("Frame", {
		Name = "Logo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 22),
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
	}, navBar)
	Util.corner(logo, 10)
	Icons.create(logo, config.Logo or "logo", 22, C.black)

	self.NavList = create("Frame", {
		Name = "NavList",
		Position = UDim2.new(0, 0, 0, 92),
		Size = UDim2.new(1, 0, 1, -104),
		BackgroundTransparency = 1,
	}, navBar)
	local navLayout = Util.list(self.NavList, 7)
	navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	self.SidebarHolder = create("Frame", {
		Name = "SidebarHolder",
		Position = UDim2.new(0, S.Nav, 0, 0),
		Size = UDim2.new(0, S.Sidebar, 1, 0),
		BackgroundTransparency = 1,
	}, container)

	local contentOffset = S.Nav + S.Sidebar
	local content = create("Frame", {
		Name = "Content",
		Position = UDim2.new(0, contentOffset, 0, 8),
		Size = UDim2.new(1, -(contentOffset + 8), 1, -16),
		BackgroundColor3 = C.panel,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, container)
	Util.corner(content, 14)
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

	local wrapper = create("Frame", {
		Name = id,
		LayoutOrder = #self.navs + 1,
		Size = UDim2.fromOffset(42, 42),
		BackgroundTransparency = 1,
	}, self.NavList)

	local button = create("TextButton", {
		Name = "Button",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.hover,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, wrapper)
	Util.corner(button, 11)
	local press = create("UIScale", { Scale = 1 }, button)

	nav.Wrapper = wrapper
	nav.Button = button
	nav.Icon = Icons.create(button, cfg.Icon or "dot", 22, C.secondary)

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

	self.maid:Give(self.Hover:Register(wrapper, self.NavList, function(hovered)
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
		BackgroundColor3 = active and C.selected or C.hover,
		BackgroundTransparency = (active or self.hovered) and 0 or 1,
	})
	self.Icon.setColor(active and C.text or (self.hovered and C.textSoft or C.secondary), info)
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
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
	}, self.Scroller)
	Util.corner(card, 12)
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
