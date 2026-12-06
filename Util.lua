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

return Util
