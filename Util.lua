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
