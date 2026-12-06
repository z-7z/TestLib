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
	if tone == "violet" or tone == "accent" then
		return C.accentLight, C.accentPillBg, C.accent
	elseif tone == "green" or tone == "success" then
		return C.green, C.greenPillBg, C.green
	elseif tone == "yellow" or tone == "warning" then
		return C.yellow, C.yellowPillBg, C.yellow
	elseif tone == "red" or tone == "error" then
		return C.red, C.redPillBg, C.red
	elseif tone == "blue" or tone == "info" then
		return C.blue, C.bluePillBg, C.blue
	end
	return Color3.fromHex("#D4D4D4"), Color3.fromHex("#1F1F1F"), Color3.fromHex("#343434")
end

local function createRow(section, name, description, reserve, cfg)
	reserve = reserve or 84
	cfg = cfg or {}
	local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
	local leftPad = hasIcon and 52 or 14
	local fg, bg, br = resolveTone(cfg.IconTone or cfg.Tone)

	local row = create("Frame", {
		Name = name,
		LayoutOrder = nextOrder(section),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#151515"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, section.Body)
	Util.corner(row, 11)
	local rowStroke = Util.stroke(row, Color3.fromHex("#242424"), 1)

	-- Subtle animated left focus rail on hover
	local hoverRail = create("Frame", {
		Name = "HoverRail",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(2, 4),
		BackgroundColor3 = (cfg.IconTone or cfg.Tone) and fg or C.pureWhite,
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
			Position = topAlign and UDim2.fromOffset(12, 10) or UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = bg,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, row)
		Util.corner(iconBox, 8)
		iconStroke = Util.stroke(iconBox, br, 1, (cfg.IconTone or cfg.Tone) and 0.62 or 0.22)
		iconObj = Icons.create(iconBox, cfg.Icon, 13, fg, UDim2.fromScale(0.5, 0.5), 3)
	end

	local info = create("Frame", {
		Name = "Info",
		Size = UDim2.new(1, -reserve, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, row)
	Util.padding(info, 11, reserve == 0 and 14 or 0, 11, leftPad)
	Util.list(info, 2)

	local title = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Text = name,
		TextSize = 12,
		Font = Enum.Font.GothamMedium,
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
			TextSize = 11,
			Font = Enum.Font.Gotham,
			TextColor3 = Color3.fromHex("#828282"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, info)
	end

	local meta = {
		stroke = rowStroke,
		rail = hoverRail,
		iconBox = iconBox,
		icon = iconObj,
		iconStroke = iconStroke,
		iconFg = fg,
		hasTone = (cfg.IconTone or cfg.Tone) ~= nil,
	}
	return row, hit, title, detail, info, meta
end

local function hoverRow(section, row, extra, meta)
	local rowStroke = type(meta) == "table" and meta.stroke or meta
	local rail = type(meta) == "table" and meta.rail or nil
	local iconBox = type(meta) == "table" and meta.iconBox or nil
	local iconStroke = type(meta) == "table" and meta.iconStroke or nil
	local hasTone = type(meta) == "table" and meta.hasTone or false
	local iconScale = iconBox and create("UIScale", { Scale = 1 }, iconBox) or nil

	local entry = section.Window.Hover:Register(row, section.Region, function(hovered)
		tween(row, T.Fast, { BackgroundColor3 = hovered and Color3.fromHex("#1C1C1C") or Color3.fromHex("#151515") })
		if rowStroke then
			tween(rowStroke, T.Fast, { Color = hovered and Color3.fromHex("#363636") or Color3.fromHex("#242424") })
		end
		if rail then
			tween(rail, T.Spring or T.Fast, {
				BackgroundTransparency = hovered and 0.25 or 1,
				Size = hovered and UDim2.fromOffset(2, 16) or UDim2.fromOffset(2, 4),
			})
		end
		if iconScale then
			tween(iconScale, T.Bounce or T.Fast, { Scale = hovered and 1.07 or 1 })
		end
		if iconStroke then
			tween(iconStroke, T.Fast, {
				Transparency = hovered and (hasTone and 0.35 or 0.0) or (hasTone and 0.62 or 0.22),
			})
		end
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
	local actionText = cfg.ActionText
	local tone = cfg.ActionTone
	local chipW = actionText and math.clamp(#tostring(actionText) * 7.5 + 40, 72, 140) or 34
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Button", cfg.Description, chipW + 28, cfg)

	local baseBg = Color3.fromHex("#222222")
	local hoverBg = Color3.fromHex("#2D2D2D")
	local baseStroke = Color3.fromHex("#383838")
	local hoverStroke = Color3.fromHex("#525252")
	local baseText = Color3.fromHex("#E6E6E6")
	local hoverText = C.pureWhite
	local rippleColor = C.pureWhite
	local baseStrokeTrans = 0

	if tone == "primary" then
		baseBg, hoverBg = C.pureWhite, Color3.fromHex("#E8E8E8")
		baseStroke, hoverStroke = C.pureWhite, C.pureWhite
		baseText, hoverText = Color3.fromHex("#090909"), Color3.fromHex("#090909")
		rippleColor = C.pureWhite
	elseif tone == "accent" or tone == "violet" then
		baseBg, hoverBg = C.accent, C.accentLight
		baseStroke, hoverStroke = C.accentLight, C.accentLight
		baseText, hoverText = C.pureWhite, C.pureWhite
		rippleColor = C.accentLight
		baseStrokeTrans = 0.45
	elseif tone == "green" or tone == "success" then
		baseBg, hoverBg = C.greenPillBg, Color3.fromHex("#123624")
		baseStroke, hoverStroke = C.green, C.green
		baseText, hoverText = C.green, C.green
		rippleColor = C.green
		baseStrokeTrans = 0.55
	end

	local chip = create("Frame", {
		Name = "ActionChip",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(chipW, 27),
		BackgroundColor3 = baseBg,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(chip, tone == "primary" and 99 or 8)
	local chipStroke = Util.stroke(chip, baseStroke, 1, baseStrokeTrans)

	local icon, chipLbl
	if actionText then
		chipLbl = label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -26, 1, 0),
			Text = tostring(actionText),
			TextSize = 10,
			Font = (tone == "primary" or tone == "accent") and Enum.Font.GothamBold or Enum.Font.GothamMedium,
			TextColor3 = baseText,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
		}, chip)
		icon = Icons.create(chip, "arrowright", 11, baseText, UDim2.new(1, -13, 0.5, 0), 3)
	else
		icon = Icons.create(chip, "arrowright", 13, baseText, UDim2.fromScale(0.5, 0.5), 3)
	end
	local chipScale = create("UIScale", { Name = "PopScale", Scale = 1 }, chip)
	local isHovered = false

	hoverRow(section, row, function(hovered)
		isHovered = hovered
		tween(chip, T.Fast, { BackgroundColor3 = hovered and hoverBg or baseBg })
		tween(chipStroke, T.Fast, { Color = hovered and hoverStroke or baseStroke })
		icon.setColor(hovered and hoverText or baseText, T.Fast)
		if actionText then
			tween(icon.holder, T.Spring or T.Fast, {
				Position = hovered and UDim2.new(1, -10, 0.5, 0) or UDim2.new(1, -13, 0.5, 0),
			})
		else
			tween(icon.holder, T.Spring or T.Fast, {
				Position = hovered and UDim2.new(0.5, 2, 0.5, 0) or UDim2.fromScale(0.5, 0.5),
			})
		end
		if chipLbl then
			tween(chipLbl, T.Fast, { TextColor3 = hovered and hoverText or baseText })
		end
	end, rowMeta)

	local object = { Instance = row, Type = "Button", Callback = cfg.Callback }

	function object:Fire()
		Util.ripple(row, rippleColor, 0.87, 0.34)
		Util.pop(chip, 1.07)
		if rowMeta and rowMeta.stroke then
			rowMeta.stroke.Color = hoverStroke
			tween(rowMeta.stroke, T.Slow, {
				Color = isHovered and Color3.fromHex("#363636") or Color3.fromHex("#242424"),
			})
		end
		safeCall(self.Callback)
	end

	hit.MouseButton1Click:Connect(function()
		object:Fire()
	end)
	hit.MouseButton1Down:Connect(function()
		tween(chipScale, T.Press, { Scale = 0.92 })
		tween(row, T.Press, { BackgroundColor3 = Color3.fromHex("#1F1F1F") })
	end)
	hit.MouseButton1Up:Connect(function()
		tween(chipScale, T.Spring or T.Fast, { Scale = 1 })
		tween(row, T.Fast, { BackgroundColor3 = isHovered and Color3.fromHex("#1C1C1C") or Color3.fromHex("#151515") })
	end)
	hit.MouseLeave:Connect(function()
		tween(chipScale, T.Fast, { Scale = 1 })
		tween(row, T.Fast, { BackgroundColor3 = isHovered and Color3.fromHex("#1C1C1C") or Color3.fromHex("#151515") })
	end)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Toggle(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Toggle", cfg.Description, 68, cfg)

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(42, 23),
		BackgroundColor3 = Color3.fromHex("#242424"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(track, 12)
	local trackStroke = Util.stroke(track, Color3.fromHex("#363636"), 1)

	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = Color3.fromHex("#8A8A8A"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, track)
	Util.corner(knob, 9)

	local object = { Instance = row, Type = "Toggle", Value = cfg.Default == true, Callback = cfg.Callback }

	local function render(animate)
		local info = animate and T.Fast or nil
		local springInfo = animate and (T.Spring or T.Fast) or nil
		tween(track, info, { BackgroundColor3 = object.Value and C.accent or Color3.fromHex("#242424") })
		tween(trackStroke, info, {
			Color = object.Value and C.accentLight or Color3.fromHex("#363636"),
			Transparency = object.Value and 0.35 or 0,
		})
		if animate then
			-- Tactile squash-and-stretch capsule slide
			local stretchX = object.Value and 14 or 5
			local s = tween(knob, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(22, 16),
				Position = UDim2.new(0, stretchX, 0.5, 0),
				BackgroundColor3 = object.Value and C.pureWhite or Color3.fromHex("#8A8A8A"),
			})
			if s then
				s.Completed:Once(function(state)
					if state == Enum.PlaybackState.Completed and knob.Parent then
						tween(knob, springInfo, {
							Size = UDim2.fromOffset(17, 17),
							Position = object.Value and UDim2.new(0, 22, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
						})
					end
				end)
			end
		else
			knob.Size = UDim2.fromOffset(17, 17)
			knob.Position = object.Value and UDim2.new(0, 22, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
			knob.BackgroundColor3 = object.Value and C.pureWhite or Color3.fromHex("#8A8A8A")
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
			safeCall(self.Callback, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	render(false)
	hoverRow(section, row, nil, rowMeta)

	hit.MouseButton1Click:Connect(function()
		Util.ripple(row, object.Value and C.pureWhite or C.accentLight, 0.90, 0.38)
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
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, hit, title, detail, info, rowMeta = createRow(section, cfg.Name or "Slider", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -86, 0, 18)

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

	local valueBadge = create("Frame", {
		Name = "ValueBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 10),
		Size = UDim2.fromOffset(54, 22),
		BackgroundColor3 = Color3.fromHex("#1F1F1F"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(valueBadge, 6)
	local badgeStroke = Util.stroke(valueBadge, Color3.fromHex("#303030"), 1)

	local valueLabel = label({
		Name = "Value",
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 10,
		Font = Enum.Font.Code,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	}, valueBadge)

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
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = Color3.fromHex("#242424"),
		BorderSizePixel = 0,
	}, holder)
	Util.corner(track, 99)

	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
	}, track)
	Util.corner(fill, 99)
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.accentDeep),
			ColorSequenceKeypoint.new(0.55, C.accent),
			ColorSequenceKeypoint.new(1, C.accentLight),
		}),
	}, fill)

	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(13, 13),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, fill)
	Util.corner(knob, 99)
	Util.stroke(knob, Color3.fromHex("#151515"), 1.5)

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
		local str = string.format("%." .. decimals .. "f", object.Value) .. suffix
		valueLabel.Text = str
		valueBadge.Size = UDim2.fromOffset(math.clamp(#str * 7 + 16, 42, 86), 22)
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
			tween(knob, T.Spring or T.Fast, { Size = UDim2.fromOffset(17, 17) })
			tween(badgeStroke, T.Fast, { Color = C.accentLight })
			tween(valueLabel, T.Fast, { TextColor3 = C.pureWhite })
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
			tween(knob, T.Spring or T.Fast, { Size = UDim2.fromOffset(13, 13) })
			tween(badgeStroke, T.Fast, { Color = Color3.fromHex("#303030") })
			tween(valueLabel, T.Fast, { TextColor3 = C.textSoft })
		end
	end))

	render(false)
	hoverRow(section, row, nil, rowMeta)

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
		Position = UDim2.new(1, -12, 0, 7),
		Size = UDim2.fromOffset(184, 28),
		BackgroundColor3 = Color3.fromHex("#1D1D1D"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(selectPill, 8)
	local pillStroke = Util.stroke(selectPill, Color3.fromHex("#2E2E2E"), 1)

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
		BackgroundColor3 = Color3.fromHex("#101010"),
		BorderSizePixel = 0,
		Visible = false,
	}, info)
	Util.corner(list, 8)
	local listStroke = Util.stroke(list, Color3.fromHex("#242424"), 1)
	Util.padding(list, 4, 4, 4, 4)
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
		tween(pillStroke, T.Fast, { Color = Color3.fromHex("#2E2E2E") })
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
				tween(text, T.Fast, { Position = UDim2.fromOffset(13, 0) })
			end)
			button.MouseLeave:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 1 })
				tween(text, T.Fast, { Position = UDim2.fromOffset(10, 0) })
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
	hoverRow(section, row, function(hovered)
		if not object.Opened then
			tween(pillStroke, T.Fast, { Color = hovered and Color3.fromHex("#424242") or Color3.fromHex("#2E2E2E") })
		end
	end, rowMeta)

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
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Input", cfg.Description, 200, cfg)

	local box = create("TextBox", {
		Name = "Box",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(184, 28),
		BackgroundColor3 = Color3.fromHex("#1D1D1D"),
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
	Util.corner(box, 8)
	Util.padding(box, 0, 10, 0, 10)
	local stroke = Util.stroke(box, Color3.fromHex("#2E2E2E"), 1)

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
		tween(stroke, T.Fast, { Color = C.accentLight })
		tween(box, T.Fast, { BackgroundColor3 = Color3.fromHex("#222222") })
	end)

	box.FocusLost:Connect(function(enterPressed)
		tween(stroke, T.Fast, { Color = Color3.fromHex("#2E2E2E") })
		tween(box, T.Fast, { BackgroundColor3 = Color3.fromHex("#1D1D1D") })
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
		Size = UDim2.fromOffset(48, 26),
		BackgroundColor3 = Color3.fromHex("#1F1F1F"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(button, 7)
	local stroke = Util.stroke(button, Color3.fromHex("#343434"), 1)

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

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Paragraph(section, cfg)
	cfg = type(cfg) == "string" and { Title = "Info", Content = cfg } or cfg or {}
	section.counter = section.counter + 1

	local fg, bg, br = resolveTone(cfg.Tone)
	local railColor = cfg.Color or (cfg.Tone and fg or Color3.fromHex("#DCDCDC"))
	local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
	local hasBadge = cfg.Badge ~= nil and cfg.Badge ~= ""

	local row = create("Frame", {
		Name = "Paragraph",
		LayoutOrder = section.counter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#171717"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, section.Body)
	Util.corner(row, 11)
	local pStroke = Util.stroke(row, Color3.fromHex("#282828"), 1)
	Util.topHighlight(row, 0.86, 1)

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
	function object:SetVisible(visible)
		row.Visible = visible
	end
	function object:Destroy()
		row:Destroy()
	end
	section.maid:Give(row)
	return object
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
		create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, lineX, 0.5, 0),
			Size = UDim2.new(1, -(lineX + 4), 0, 1),
			BackgroundColor3 = Color3.fromHex("#222222"),
			BorderSizePixel = 0,
		}, frame)
		return { Instance = frame, Label = lbl, Type = "Divider" }
	end

	create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.new(1, -8, 0, 1),
		BackgroundColor3 = Color3.fromHex("#222222"),
		BorderSizePixel = 0,
	}, frame)
	return { Instance = frame, Type = "Divider" }
end

return Elements
