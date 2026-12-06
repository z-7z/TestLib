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
	}, parent)
	Util.corner(navBar, R.Sidebar)
	Util.stroke(navBar, C.borderSubtle, 1)

	local logo = create("Frame", {
		Name = "Logo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = config.LogoBackground or C.pureWhite,
		BorderSizePixel = 0,
	}, navBar)
	Util.corner(logo, R.Pill)
	if not config.LogoBackground then
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C.accentLight),
				ColorSequenceKeypoint.new(0.5, C.accent),
				ColorSequenceKeypoint.new(1, C.accentDeep),
			}),
		}, logo)
	end
	local logoIcon = Icons.create(logo, config.Logo or "lunor", 24, config.LogoColor or C.pureWhite)

	local navList = create("Frame", {
		Name = "NavList",
		Position = UDim2.new(0, 0, 0, 74),
		Size = UDim2.new(1, 0, 1, -184),
		BackgroundTransparency = 1,
	}, navBar)
	local navLayout = Util.list(navList, 8)
	navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local bottomNavList = create("Frame", {
		Name = "BottomNavList",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, navBar)
	local bottomLayout = Util.list(bottomNavList, 8)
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

-- Creates a circular 42x42 NavigationBar icon button with hover tooltip, press scale & badge.
function TabsBar.createNavButton(host, cfg, order, hover, maid, isActiveFn, onClick, shell)
	local id = cfg.Id or ("nav_" .. order)
	local wrapper = create("Frame", {
		Name = id,
		LayoutOrder = order,
		Size = UDim2.fromOffset(42, 42),
		BackgroundTransparency = 1,
	}, host)

	local button = create("TextButton", {
		Name = "Button",
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = C.navInactive,
		BackgroundTransparency = 0,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, wrapper)
	Util.corner(button, R.Pill)
	local btnStroke = Util.stroke(button, C.borderSubtle, 1, 0.35)
	local press = create("UIScale", { Scale = 1 }, button)

	local icon = Icons.create(button, cfg.Icon or "dot", 19, C.secondary)

	local badgeFrame = create("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -2, 0, 4),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = cfg.BadgeColor or C.accent,
		BorderSizePixel = 0,
		Visible = cfg.Badge ~= nil,
		ZIndex = 4,
	}, wrapper)
	Util.corner(badgeFrame, R.Pill)
	Util.stroke(badgeFrame, C.sidebar, 1.5, 0)
	local badgeLabel = label({
		Size = UDim2.fromScale(1, 1),
		Text = cfg.Badge ~= nil and tostring(cfg.Badge) or "",
		TextSize = 9,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
	}, badgeFrame)

	local state = {
		Wrapper = wrapper,
		Button = button,
		ButtonStroke = btnStroke,
		Icon = icon,
		BadgeFrame = badgeFrame,
		BadgeLabel = badgeLabel,
		hovered = false,
	}

	function state.apply(instant)
		local info = not instant and T.Fast or nil
		local isActive = isActiveFn()
		tween(button, info, {
			BackgroundColor3 = isActive and C.navActive or (state.hovered and C.cardHover or C.navInactive),
			BackgroundTransparency = 0,
		})
		tween(btnStroke, info, {
			Color = isActive and C.navActiveBorder or (state.hovered and C.borderFocus or C.borderSubtle),
			Transparency = isActive and 0.1 or (state.hovered and 0.15 or 0.4),
		})
		icon.setColor(isActive and C.pureWhite or (state.hovered and C.text or C.secondary), info)
	end

	maid:Give(hover:Register(wrapper, host, function(hovered)
		state.hovered = hovered
		state.apply()
		if shell and shell.Tooltip and cfg.Title then
			if hovered then
				local titleText = tostring(cfg.Title)
				shell.TooltipLabel.Text = titleText
				shell.Tooltip.Size = UDim2.fromOffset(math.max(72, #titleText * 7 + 22), 26)
				local relY = wrapper.AbsolutePosition.Y - shell.NavBar.AbsolutePosition.Y + shell.OuterPad + 8
				shell.Tooltip.Position = UDim2.fromOffset(shell.OuterPad + shell.NavWidth + 8, relY)
				shell.Tooltip.Visible = true
			elseif shell.TooltipLabel.Text == tostring(cfg.Title) then
				shell.Tooltip.Visible = false
			end
		end
	end, function()
		return false
	end))

	button.MouseButton1Click:Connect(onClick)
	button.MouseButton1Down:Connect(function()
		tween(press, T.Press, { Scale = 0.9 })
	end)
	button.MouseButton1Up:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
	end)
	button.MouseLeave:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
		if shell and shell.Tooltip and cfg.Title and shell.TooltipLabel.Text == tostring(cfg.Title) then
			shell.Tooltip.Visible = false
		end
	end)

	return state
end

-- Creates a sidebar header title, subtle divider, and clipped TabsScroller.
function TabsBar.createSidebarPanel(parent, titleText, hover, maid, subtitleText)
	local title = label({
		Name = "Title",
		Position = UDim2.fromOffset(18, 18),
		Size = UDim2.new(1, -36, 0, 22),
		Text = titleText or "",
		TextSize = 15,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)

	if subtitleText and subtitleText ~= "" then
		label({
			Name = "Subtitle",
			Position = UDim2.fromOffset(18, 39),
			Size = UDim2.new(1, -36, 0, 14),
			Text = subtitleText,
			TextSize = 10,
			Font = Theme.Fonts.Regular,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, parent)
	end

	local topOffset = (subtitleText and subtitleText ~= "") and 60 or 54
	create("Frame", {
		Name = "HeaderLine",
		Position = UDim2.new(0, 14, 0, topOffset - 4),
		Size = UDim2.new(1, -28, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, parent)

	local scroller = create("ScrollingFrame", {
		Name = "TabsScroller",
		Position = UDim2.fromOffset(0, topOffset + 4),
		Size = UDim2.new(1, 0, 1, -(topOffset + 4)),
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
	Util.padding(scroller, 2, 10, 14, 10)
	Util.list(scroller, 3)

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
	local icon = Icons.create(button, iconKey, 13, baseColor)
	button.MouseEnter:Connect(function()
		tween(button, T.Fast, { BackgroundTransparency = 0 })
		icon.setColor(hoverColor, T.Fast)
	end)
	button.MouseLeave:Connect(function()
		tween(button, T.Fast, { BackgroundTransparency = 1 })
		icon.setColor(baseColor, T.Fast)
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
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
		}, holder)

		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, header)

		arrow = Icons.create(header, "chevdown", 11, C.muted, UDim2.new(0, 14, 0.5, 0))
		arrow.holder.Rotation = collapsed and -90 or 0

		headerTitle = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 28, 0.5, 0),
			Size = UDim2.new(1, -36, 1, 0),
			Text = cfg.Title,
			TextSize = 11,
			Font = Theme.Fonts.Medium,
			TextColor3 = C.muted,
		}, header)

		maid:Give(hover:Register(header, scroller, function(hovered)
			tween(headerTitle, T.Fast, { TextColor3 = hovered and C.secondary or C.muted })
			arrow.setColor(hovered and C.secondary or C.muted, T.Fast)
		end, function()
			return false
		end))

		hit.MouseButton1Click:Connect(function()
			collapsed = not collapsed
			items.Visible = not collapsed
			tween(arrow.holder, T.Slow, { Rotation = collapsed and -90 or 0 })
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
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = C.hover,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, items)
		Util.corner(addFrame, R.Row)

		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, addFrame)

		local icon = Icons.create(addFrame, "plus", 14, C.muted, UDim2.new(0, 20, 0.5, 0))
		local name = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 38, 0.5, 0),
			Size = UDim2.new(1, -48, 1, 0),
			Text = cfg.AddLabel or "Add",
			TextSize = 12,
			Font = Theme.Fonts.Medium,
			TextColor3 = C.muted,
		}, addFrame)

		maid:Give(hover:Register(addFrame, scroller, function(hovered)
			tween(addFrame, T.Fast, { BackgroundTransparency = hovered and 0 or 1 })
			icon.setColor(hovered and C.accent or C.muted, T.Fast)
			tween(name, T.Fast, { TextColor3 = hovered and C.textSoft or C.muted })
		end, function()
			return false
		end))

		hit.MouseButton1Click:Connect(function()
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

-- Creates a single 38px tab row with active blue accent bar, icon, name, count & hover actions.
function TabsBar.createTabRow(itemsParent, scroller, cfg, order, editable, hover, maid, callbacks)
	local pinned = cfg.Pinned == true or cfg.Locked == true

	local row = create("Frame", {
		Name = cfg.Id,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, S.Row),
		BackgroundColor3 = C.cardSecondary,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, itemsParent)
	Util.corner(row, R.Row)
	local stroke = Util.stroke(row, C.border, 1, 1)

	local accentBar = create("Frame", {
		Name = "Accent",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(3, 16),
		BackgroundColor3 = C.accent,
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

	local icon = Icons.create(row, cfg.Icon or "dot", 16, C.secondary, UDim2.new(0, 22, 0.5, 0))

	local name = label({
		Name = "Name",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 39, 0.5, 0),
		Size = UDim2.new(1, -92, 1, 0),
		Text = cfg.Name or cfg.Id,
		TextSize = 12,
		Font = Theme.Fonts.Medium,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)

	local count = label({
		Name = "Count",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(36, 20),
		Text = cfg.Count ~= nil and tostring(cfg.Count) or "",
		TextSize = 11,
		Font = Theme.Fonts.Mono,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)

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
		Actions = actions,
		hovered = false,
	}

	function rowObj.apply(instant)
		local info = not instant and T.Fast or nil
		local isActive = callbacks.isActive()
		local lit = isActive or rowObj.hovered
		local showActions = actions ~= nil and rowObj.hovered
		tween(row, info, {
			BackgroundColor3 = isActive and C.cardSecondary or C.hover,
			BackgroundTransparency = lit and 0 or 1,
		})
		tween(stroke, info, { Transparency = isActive and 0 or 1 })
		tween(accentBar, info, { BackgroundTransparency = isActive and 0 or 1 })
		local tone = isActive and C.text or (rowObj.hovered and C.textSoft or C.secondary)
		icon.setColor(isActive and C.accentLight or tone, info)
		tween(name, info, { TextColor3 = tone })
		if actions then
			actions.Visible = showActions
		end
		count.Visible = count.Text ~= "" and not showActions
	end

	hit.MouseButton1Click:Connect(function()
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
