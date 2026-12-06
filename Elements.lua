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
		BackgroundColor3 = Color3.fromHex("#151515"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
	}, section.Body)
	Util.corner(row, 11)
	local rowStroke = Util.stroke(row, Color3.fromHex("#1F1F1F"), 1)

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
	Util.padding(info, 11, reserve == 0 and 14 or 0, 11, 14)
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
			TextColor3 = Color3.fromHex("#7D7D7D"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, info)
	end

	return row, hit, title, detail, info, rowStroke
end

local function hoverRow(section, row, extra, rowStroke)
	local entry = section.Window.Hover:Register(row, section.Region, function(hovered)
		tween(row, T.Fast, { BackgroundColor3 = hovered and Color3.fromHex("#1B1B1B") or Color3.fromHex("#151515") })
		if rowStroke then
			tween(rowStroke, T.Fast, { Color = hovered and Color3.fromHex("#2E2E2E") or Color3.fromHex("#1F1F1F") })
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
	local chipW = actionText and math.clamp(#tostring(actionText) * 7.2 + 36, 66, 120) or 28
	local row, hit, title, detail, _, rowStroke = createRow(section, cfg.Name or "Button", cfg.Description, chipW + 28)

	local chip = create("Frame", {
		Name = "ActionChip",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(chipW, 26),
		BackgroundColor3 = Color3.fromHex("#1E1E1E"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(chip, 8)
	local chipStroke = Util.stroke(chip, Color3.fromHex("#2F2F2F"), 1)

	local icon, chipLbl
	if actionText then
		chipLbl = label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -26, 1, 0),
			Text = tostring(actionText),
			TextSize = 10,
			Font = Enum.Font.GothamMedium,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
		}, chip)
		icon = Icons.create(chip, "arrowright", 11, C.secondary, UDim2.new(1, -13, 0.5, 0), 3)
	else
		icon = Icons.create(chip, "arrowright", 12, C.secondary, UDim2.fromScale(0.5, 0.5), 3)
	end
	local press = create("UIScale", { Scale = 1 }, row)

	hoverRow(section, row, function(hovered)
		tween(chip, T.Fast, { BackgroundColor3 = hovered and Color3.fromHex("#282828") or Color3.fromHex("#1E1E1E") })
		tween(chipStroke, T.Fast, { Color = hovered and Color3.fromHex("#424242") or Color3.fromHex("#2F2F2F") })
		icon.setColor(hovered and C.pureWhite or C.secondary, T.Fast)
		if chipLbl then
			tween(chipLbl, T.Fast, { TextColor3 = hovered and C.pureWhite or C.textSoft })
		end
	end, rowStroke)

	local object = { Instance = row, Type = "Button", Callback = cfg.Callback }

	function object:Fire()
		safeCall(self.Callback)
	end

	hit.MouseButton1Click:Connect(function()
		object:Fire()
	end)
	hit.MouseButton1Down:Connect(function()
		tween(press, T.Press, { Scale = 0.988 })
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
	local row, hit, title, detail, _, rowStroke = createRow(section, cfg.Name or "Toggle", cfg.Description, 66)

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BackgroundColor3 = Color3.fromHex("#222222"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(track, 11)
	local trackStroke = Util.stroke(track, Color3.fromHex("#323232"), 1)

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
		tween(track, info, { BackgroundColor3 = object.Value and C.accent or Color3.fromHex("#222222") })
		tween(trackStroke, info, { Color = object.Value and C.accentLight or Color3.fromHex("#323232"), Transparency = object.Value and 0.45 or 0 })
		tween(knob, info, {
			Position = object.Value and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = object.Value and C.pureWhite or Color3.fromHex("#7D7D7D"),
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
	hoverRow(section, row, nil, rowStroke)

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
	local row, hit, title, detail, info, rowStroke = createRow(section, cfg.Name or "Slider", cfg.Description, 0)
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
		BackgroundColor3 = Color3.fromHex("#1E1E1E"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(valueBadge, 6)
	Util.stroke(valueBadge, Color3.fromHex("#2E2E2E"), 1)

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
			tween(knob, T.Fast, { Size = UDim2.fromOffset(13, 13) })
		end
	end))

	render(false)
	hoverRow(section, row, nil, rowStroke)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Dropdown(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, info, rowStroke = createRow(section, cfg.Name or "Dropdown", cfg.Description, 0)
	title.Size = UDim2.new(1, -210, 0, 18)
	hit.Size = UDim2.new(1, 0, 0, 42)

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
	Util.stroke(list, Color3.fromHex("#242424"), 1)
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
		tween(pillStroke, T.Fast, { Color = Color3.fromHex("#464646") })
	end

	function object:Close()
		self.Opened = false
		list.Visible = false
		tween(arrow.holder, T.Slow, { Rotation = 0 })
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
	hoverRow(section, row, function(hovered)
		if not object.Opened then
			tween(pillStroke, T.Fast, { Color = hovered and Color3.fromHex("#3E3E3E") or Color3.fromHex("#2E2E2E") })
		end
	end, rowStroke)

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
	local row, hit, title, detail, _, rowStroke = createRow(section, cfg.Name or "Input", cfg.Description, 200)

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
		tween(stroke, T.Fast, { Color = C.accent })
	end)

	box.FocusLost:Connect(function(enterPressed)
		tween(stroke, T.Fast, { Color = Color3.fromHex("#2E2E2E") })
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

	hoverRow(section, row, nil, rowStroke)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Keybind(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, _, rowStroke = createRow(section, cfg.Name or "Keybind", cfg.Description, 110)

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
	hoverRow(section, row, nil, rowStroke)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Paragraph(section, cfg)
	cfg = type(cfg) == "string" and { Title = "Info", Content = cfg } or cfg or {}
	section.counter = section.counter + 1

	local row = create("Frame", {
		Name = "Paragraph",
		LayoutOrder = section.counter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#161616"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, section.Body)
	Util.corner(row, 11)
	Util.stroke(row, Color3.fromHex("#252525"), 1)

	-- Crisp left accent bar inside callout
	local rail = create("Frame", {
		Name = "AccentRail",
		Position = UDim2.new(0, 6, 0, 10),
		Size = UDim2.new(0, 2, 1, -20),
		BackgroundColor3 = cfg.Color or Color3.fromHex("#D4D4D4"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(rail, 99)

	local contentBox = create("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, row)
	Util.padding(contentBox, 11, 14, 11, 18)
	Util.list(contentBox, 3)

	local title = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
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
		TextColor3 = Color3.fromHex("#888888"),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, contentBox)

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

return Elements
