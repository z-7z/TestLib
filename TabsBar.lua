local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)

local C = Theme.Colors
local T = Theme.Tween
local S = Theme.Sizes

local create, tween, label = Util.create, Util.tween, Util.label

local TabsBar = {}

-- Builds the left NavigationBar + Divider + Logo + NavList + TabsSidebar holder
-- strictly matching the custom TabsBar design (76px rail + 260px sidebar).
function TabsBar.mountShell(parent, config)
	config = config or {}
	local navWidth = config.NavWidth or S.Nav
	local sidebarWidth = config.SidebarWidth or S.Sidebar

	local navBar = create("Frame", {
		Name = "NavigationBar",
		Size = UDim2.new(0, navWidth, 1, 0),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
	}, parent)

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
		BackgroundColor3 = config.LogoBackground or C.white,
		BorderSizePixel = 0,
	}, navBar)
	Util.corner(logo, 10)
	local logoIcon = Icons.create(logo, config.Logo or "logo", 22, config.LogoColor or C.black)

	local navList = create("Frame", {
		Name = "NavList",
		Position = UDim2.new(0, 0, 0, 92),
		Size = UDim2.new(1, 0, 1, -104),
		BackgroundTransparency = 1,
	}, navBar)
	local navLayout = Util.list(navList, 7)
	navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local bottomNavList = create("Frame", {
		Name = "BottomNavList",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -12),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, navBar)
	local bottomLayout = Util.list(bottomNavList, 7)
	bottomLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	bottomLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local sidebarHolder = create("Frame", {
		Name = "TabsSidebar",
		Position = UDim2.new(0, navWidth, 0, 0),
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		BackgroundColor3 = C.background,
		BorderSizePixel = 0,
	}, parent)

	return {
		NavBar = navBar,
		Logo = logo,
		LogoIcon = logoIcon,
		NavList = navList,
		BottomNavList = bottomNavList,
		SidebarHolder = sidebarHolder,
		NavWidth = navWidth,
		SidebarWidth = sidebarWidth,
		TotalWidth = navWidth + sidebarWidth,
	}
end

-- Creates a single rounded-square (42x42, r=11) icon button in the NavigationBar.
function TabsBar.createNavButton(host, cfg, order, hover, maid, isActiveFn, onClick)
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
		BackgroundColor3 = C.hover,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, wrapper)
	Util.corner(button, 11)
	local press = create("UIScale", { Scale = 1 }, button)

	local icon = Icons.create(button, cfg.Icon or "dot", 22, C.secondary)

	local badgeFrame = create("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -2, 0, 4),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Visible = cfg.Badge ~= nil,
		ZIndex = 3,
	}, wrapper)
	Util.corner(badgeFrame, 9)
	local badgeLabel = label({
		Size = UDim2.fromScale(1, 1),
		Text = cfg.Badge ~= nil and tostring(cfg.Badge) or "",
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.black,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, badgeFrame)

	local state = {
		Wrapper = wrapper,
		Button = button,
		Icon = icon,
		BadgeFrame = badgeFrame,
		BadgeLabel = badgeLabel,
		hovered = false,
	}

	function state.apply(instant)
		local info = not instant and T.Fast or nil
		local isActive = isActiveFn()
		local lit = isActive or state.hovered
		tween(button, info, {
			BackgroundColor3 = isActive and C.selected or C.hover,
			BackgroundTransparency = lit and 0 or 1,
		})
		icon.setColor(isActive and C.text or (state.hovered and C.textSoft or C.secondary), info)
	end

	maid:Give(hover:Register(wrapper, host, function(hovered)
		state.hovered = hovered
		state.apply()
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
	end)

	return state
end

-- Creates a sidebar title + clipped TabsScroller matching the user's exact layout.
function TabsBar.createSidebarPanel(parent, titleText, hover, maid)
	local title = label({
		Name = "Title",
		Position = UDim2.fromOffset(22, 24),
		Size = UDim2.new(1, -44, 0, 24),
		Text = titleText or "",
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
	}, parent)

	local scroller = create("ScrollingFrame", {
		Name = "TabsScroller",
		Position = UDim2.fromOffset(0, 66),
		Size = UDim2.new(1, 0, 1, -66),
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
	Util.padding(scroller, 0, 12, 16, 12)
	Util.list(scroller, 2)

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
	local icon = Icons.create(button, iconKey, 14, baseColor)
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

		arrow = Icons.create(header, "chevdown", 12, C.muted, UDim2.new(0, 20, 0.5, 0))
		arrow.holder.Rotation = collapsed and -90 or 0

		headerTitle = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 36, 0.5, 0),
			Size = UDim2.new(1, -48, 1, 0),
			Text = cfg.Title,
			TextSize = 12,
			Font = Enum.Font.Gotham,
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
			Size = UDim2.new(1, 0, 0, S.Row),
			BackgroundColor3 = C.hover,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, items)
		Util.corner(addFrame, 9)

		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, addFrame)

		local icon = Icons.create(addFrame, "plus", 16, C.muted, UDim2.new(0, 22, 0.5, 0))
		local name = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 42, 0.5, 0),
			Size = UDim2.new(1, -56, 1, 0),
			Text = cfg.AddLabel or "Add",
			TextSize = 13,
			TextColor3 = C.muted,
		}, addFrame)

		maid:Give(hover:Register(addFrame, scroller, function(hovered)
			tween(addFrame, T.Fast, { BackgroundTransparency = hovered and 0 or 1 })
			icon.setColor(hovered and C.secondary or C.muted, T.Fast)
			tween(name, T.Fast, { TextColor3 = hovered and C.secondary or C.muted })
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

-- Creates a single 38px tab row with icon, name, monospace count, and optional hover actions.
function TabsBar.createTabRow(itemsParent, scroller, cfg, order, editable, hover, maid, callbacks)
	local pinned = cfg.Pinned == true or cfg.Locked == true

	local row = create("Frame", {
		Name = cfg.Id,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, S.Row),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, itemsParent)
	Util.corner(row, 9)
	local stroke = Util.stroke(row, C.border, 1, 1)

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 1,
	}, row)

	local icon = Icons.create(row, cfg.Icon or "dot", 18, C.secondary, UDim2.new(0, 22, 0.5, 0))

	local name = label({
		Name = "Name",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 42, 0.5, 0),
		Size = UDim2.new(1, -112, 1, 0),
		Text = cfg.Name or cfg.Id,
		TextSize = 13,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)

	local count = label({
		Name = "Count",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(40, 20),
		Text = cfg.Count ~= nil and tostring(cfg.Count) or "",
		TextSize = 12,
		Font = Enum.Font.Code,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)

	local actions
	if editable and not pinned then
		actions = create("Frame", {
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
		TabsBar.createActionButton(actions, "close", 3, C.secondary, C.danger, function()
			if callbacks.onDelete then
				callbacks.onDelete()
			end
		end)
	end

	local rowObj = {
		Frame = row,
		Stroke = stroke,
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
			BackgroundColor3 = isActive and C.card or C.hover,
			BackgroundTransparency = lit and 0 or 1,
		})
		tween(stroke, info, { Transparency = isActive and 0 or 1 })
		local tone = isActive and C.text or (rowObj.hovered and C.textSoft or C.secondary)
		icon.setColor(tone, info)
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

-- Standalone compact TabsBar (336x640 default) for scripts that only need the bar.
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
		BackgroundColor3 = C.background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	Util.corner(container, 16)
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

	local shell = TabsBar.mountShell(container, {
		NavWidth = config.NavWidth or S.Nav,
		SidebarWidth = size.X - (config.NavWidth or S.Nav),
		Logo = config.Logo,
		LogoBackground = config.LogoBackground,
		LogoColor = config.LogoColor,
	})

	local scroller, titleLabel = TabsBar.createSidebarPanel(shell.SidebarHolder, config.Title or "Tabs", hover, maid)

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
		api.NavChanged:Fire(id)
		navChangedEvent:Fire(id)
	end

	function api:AddNav(def)
		def = type(def) == "string" and { Id = def } or def or {}
		local id = def.Id or ("nav_" .. (#navStates + 1))
		local host = def.Bottom and shell.BottomNavList or shell.NavList
		local st = TabsBar.createNavButton(host, {
			Id = id,
			Icon = def.Icon or "dot",
			Badge = def.Badge,
		}, #navStates + 1, hover, maid, function()
			return activeNavId == id
		end, function()
			api:SelectNav(id)
		end)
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
