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
