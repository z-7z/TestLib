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

local function createRow(section, name, description)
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
		Size = UDim2.new(1, -84, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, row)
	Util.padding(info, 10, 0, 10, 14)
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

	return row, hit, title, detail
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

function Elements.Button(section, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or cfg or {}
	local row, hit, title, detail = createRow(section, cfg.Name or "Button", cfg.Description)
	local icon = Icons.create(row, "chevright", 16, C.muted, UDim2.new(1, -24, 0.5, 0))
	local press = create("UIScale", { Scale = 1 }, row)

	hoverRow(section, row, function(hovered)
		icon.setColor(hovered and C.text or C.muted, T.Fast)
	end)

	local object = { Instance = row, Callback = cfg.Callback }

	function object:Fire()
		safeCall(self.Callback)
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

	function object:Destroy()
		row:Destroy()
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

	section.maid:Give(object)
	return object
end

function Elements.Toggle(section, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or cfg or {}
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

	local object = { Instance = row, Value = cfg.Default == true, Callback = cfg.Callback }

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

	function object:Destroy()
		row:Destroy()
	end

	render(false)
	hoverRow(section, row)

	hit.MouseButton1Click:Connect(function()
		object:SetValue(not object.Value)
	end)

	if cfg.Flag then
		section.Window.Flags[cfg.Flag] = object
	end

	section.maid:Give(object)
	return object
end

function Elements.Label(section, cfg)
	cfg = type(cfg) == "string" and { Text = cfg } or cfg or {}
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

	local object = { Instance = frame }

	function object:SetText(value)
		text.Text = value
	end

	function object:Destroy()
		frame:Destroy()
	end

	section.maid:Give(object)
	return object
end

return Elements
