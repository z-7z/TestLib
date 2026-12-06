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
		Size = UDim2.fromOffset(152, 30),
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

function Elements.Paragraph(section, cfg)
	cfg = type(cfg) == "string" and { Title = "Info", Content = cfg } or cfg or {}
	section.counter = section.counter + 1

	local row = create("Frame", {
		Name = "Paragraph",
		LayoutOrder = section.counter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, section.Body)
	Util.corner(row, 10)
	Util.stroke(row, C.borderSubtle or C.border, 1)
	Util.padding(row, 11, 14, 11, 14)
	Util.list(row, 4)

	local title = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Title or "",
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = cfg.Title ~= nil and cfg.Title ~= "",
	}, row)

	local body = label({
		Name = "Content",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Content or "",
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextColor3 = C.secondary,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, row)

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
