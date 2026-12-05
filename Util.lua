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
