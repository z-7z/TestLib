local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Theme = require(script.Theme)
local Util = require(script.Util)
local Icons = require(script.Icons)
local TabsBar = require(script.TabsBar)
local Elements = require(script.Elements)

local C = Theme.Colors
local T = Theme.Tween
local S = Theme.Sizes

local create, tween, label = Util.create, Util.tween, Util.label

local Library = {}
Library.Icons = Icons
Library.Theme = Theme
Library.TabsBar = TabsBar
Library.Version = "2.1.0"

local Window = {}
Window.__index = Window

local Nav = {}
Nav.__index = Nav

local Group = {}
Group.__index = Group

local Tab = {}
Tab.__index = Tab

local Section = {}
Section.__index = Section

local function setShown(group, shown, slide)
	if group:GetAttribute("Shown") == shown then
		return
	end
	group:SetAttribute("Shown", shown)
	if shown then
		group.Visible = true
		group.Position = UDim2.fromOffset(0, slide or 0)
		tween(group, T.Slow, { GroupTransparency = 0, Position = UDim2.new() })
	else
		local t = tween(group, T.Fast, { GroupTransparency = 1 })
		t.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed and group.Parent and group:GetAttribute("Shown") == false then
				group.Visible = false
			end
		end)
	end
end

local function createFadeGroup(parent, name)
	local group = create("CanvasGroup", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
		BorderSizePixel = 0,
	}, parent)
	group:SetAttribute("Shown", false)
	return group
end

local function createScroller(parent, padding)
	local scroller = create("ScrollingFrame", {
		Name = "Scroller",
		Size = UDim2.fromScale(1, 1),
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
	Util.padding(scroller, padding[1], padding[2], padding[3], padding[4])
	return scroller
end

function Library:CreateWindow(config)
	return Window.new(config or {})
end

function Library:CreateTabsBar(config)
	return TabsBar.new(config or {})
end

function Window.new(config)
	if type(config.Theme) == "table" then
		Theme.Apply(config.Theme)
	end

	local self = setmetatable({}, Window)
	self.Title = config.Title or "Window"
	self.Size = config.Size or Vector2.new(920, 640)
	self.maid = Util.Maid.new()
	self.Hover = Util.newHover()
	self.TabChanged = Util.Signal.new()
	self.NavChanged = Util.Signal.new()
	self.Flags = {}
	self.navs = {}
	self.navsById = {}
	self.tabsById = {}
	self.tabCounter = 0
	self.notifyCounter = 0
	self.activeNav = nil

	local parent = config.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local name = config.Name or "UILibrary"
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end

	self.Gui = create("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 10,
	}, parent)

	self.TabChangedEvent = create("BindableEvent", { Name = "TabChanged" }, self.Gui)
	self.NavChangedEvent = create("BindableEvent", { Name = "NavChanged" }, self.Gui)

	local container = create("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		BackgroundColor3 = C.background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	Util.corner(container, 16)
	Util.stroke(container, C.border, 1)
	self.Container = container

	local uiScale = create("UIScale", { Scale = 1 }, container)
	local function updateScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local viewport = cam.ViewportSize
		local scale = math.min((viewport.X - 24) / self.Size.X, (viewport.Y - 24) / self.Size.Y, 1.35)
		uiScale.Scale = math.max(scale, 0.35)
	end
	updateScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end
	self.UIScale = uiScale

	self.NotifyHolder = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.new(0, 280, 1, -32),
		BackgroundTransparency = 1,
		ZIndex = 20,
	}, self.Gui)
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, self.NotifyHolder)
	local notifyScale = create("UIScale", { Scale = 1 }, self.NotifyHolder)
	local function updateNotifyScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local viewport = cam.ViewportSize
		notifyScale.Scale = math.clamp((viewport.X - 16) / 312, 0.6, 1)
	end
	updateNotifyScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateNotifyScale))
	end

	-- Mount the custom TabsBar (NavigationBar 76px + Divider + Logo + TabsSidebar 260px)
	local shell = TabsBar.mountShell(container, {
		NavWidth = config.NavWidth or S.Nav,
		SidebarWidth = config.SidebarWidth or S.Sidebar,
		Logo = config.Logo,
		LogoBackground = config.LogoBackground,
		LogoColor = config.LogoColor,
	})
	self.Shell = shell
	self.NavBar = shell.NavBar
	self.NavList = shell.NavList
	self.BottomNavList = shell.BottomNavList
	self.SidebarHolder = shell.SidebarHolder

	local contentOffset = shell.TotalWidth
	local content = create("Frame", {
		Name = "Content",
		Position = UDim2.new(0, contentOffset, 0, 8),
		Size = UDim2.new(1, -(contentOffset + 8), 1, -16),
		BackgroundColor3 = C.panel,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, container)
	Util.corner(content, 14)
	Util.stroke(content, C.border, 1)
	self.ContentFrame = content

	self.Breadcrumb = label({
		Name = "Breadcrumb",
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -48, 0, S.Topbar),
		Text = "",
		TextSize = 13,
		RichText = true,
		TextColor3 = C.secondary,
	}, content)

	create("Frame", {
		Name = "TopbarDivider",
		Position = UDim2.new(0, 0, 0, S.Topbar),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, content)

	self.PageHolder = create("Frame", {
		Name = "PageHolder",
		Position = UDim2.new(0, 0, 0, S.Topbar + 1),
		Size = UDim2.new(1, 0, 1, -(S.Topbar + 1)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, content)

	if config.Draggable ~= false then
		local function bindDrag(target)
			local dragging = false
			local startPoint = Vector2.zero
			local startPosition = container.Position

			target.InputBegan:Connect(function(input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					dragging = true
					startPoint = Vector2.new(input.Position.X, input.Position.Y)
					startPosition = container.Position
				end
			end)

			self.maid:Give(UserInputService.InputChanged:Connect(function(input)
				if
					dragging
					and (
						input.UserInputType == Enum.UserInputType.MouseMovement
						or input.UserInputType == Enum.UserInputType.Touch
					)
				then
					local delta = (Vector2.new(input.Position.X, input.Position.Y) - startPoint) / uiScale.Scale
					container.Position = UDim2.new(
						startPosition.X.Scale,
						startPosition.X.Offset + delta.X,
						startPosition.Y.Scale,
						startPosition.Y.Offset + delta.Y
					)
				end
			end))

			self.maid:Give(UserInputService.InputEnded:Connect(function(input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					dragging = false
				end
			end))
		end

		local dragBar = create("TextButton", {
			Name = "DragBar",
			Size = UDim2.new(1, 0, 0, S.Topbar),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, content)
		bindDrag(dragBar)

		local sidebarDrag = create("TextButton", {
			Name = "SidebarDragBar",
			Size = UDim2.new(1, 0, 0, 62),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, shell.SidebarHolder)
		bindDrag(sidebarDrag)
	end

	self.maid:Give(UserInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.MouseWheel
		then
			self.Hover:Refresh()
		end
	end))

	if config.ToggleKey then
		self.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == config.ToggleKey then
				self:Toggle()
			end
		end))
	end

	self:_updateBreadcrumb()
	return self
end

function Window:_updateBreadcrumb()
	local nav = self.activeNav
	local tab = nav and nav.activeTab
	local root = string.format('<font color="#%s">%s</font>', C.secondary:ToHex(), Util.escape(self.Title))
	if nav and tab then
		self.Breadcrumb.Text = string.format(
			'%s  <font color="#%s">/</font>  <font color="#%s">%s</font>',
			root,
			C.muted:ToHex(),
			C.text:ToHex(),
			Util.escape(tab.Name)
		)
	elseif nav then
		self.Breadcrumb.Text = string.format(
			'%s  <font color="#%s">/</font>  <font color="#%s">%s</font>',
			root,
			C.muted:ToHex(),
			C.text:ToHex(),
			Util.escape(nav.Title)
		)
	else
		self.Breadcrumb.Text = root
	end
end

function Window:_activate(nav, tab)
	local changedNav = nav ~= self.activeNav
	if changedNav then
		local old = self.activeNav
		if old then
			setShown(old.Sidebar, false)
			if old.activeTab and old.activeTab.Page.Parent then
				setShown(old.activeTab.Page, false)
			end
		end
		self.activeNav = nav
		setShown(nav.Sidebar, true, 0)
		for _, other in self.navs do
			other:_applyState()
		end
		self.NavChanged:Fire(nav.Id)
		self.NavChangedEvent:Fire(nav.Id)
	end

	local target = tab or nav.activeTab or nav:_firstTab()
	local previous = nav.activeTab
	if target ~= previous then
		if previous and not changedNav and previous.Page.Parent then
			setShown(previous.Page, false)
		end
		nav.activeTab = target
		if previous then
			previous:_applyState()
		end
		if target then
			target:_applyState()
			self.TabChanged:Fire(target.Id)
			self.TabChangedEvent:Fire(target.Id)
		end
	end

	if target then
		setShown(target.Page, true, 10)
	end

	self:_updateBreadcrumb()
	task.defer(function()
		self.Hover:Refresh()
	end)
end

function Window:AddNav(cfg)
	cfg = type(cfg) == "string" and { Id = cfg } or cfg or {}
	local id = cfg.Id or ("nav_" .. (#self.navs + 1))
	local nav = setmetatable({
		Window = self,
		Id = id,
		Title = cfg.Title or id,
		groups = {},
		activeTab = nil,
		hovered = false,
	}, Nav)

	local navHost = cfg.Bottom and self.BottomNavList or self.NavList
	local btnState = TabsBar.createNavButton(navHost, {
		Id = id,
		Icon = cfg.Icon or "dot",
		Badge = cfg.Badge,
	}, #self.navs + 1, self.Hover, self.maid, function()
		return self.activeNav == nav
	end, function()
		self:_activate(nav)
	end)

	nav._btnState = btnState
	nav.Wrapper = btnState.Wrapper
	nav.Button = btnState.Button
	nav.Icon = btnState.Icon
	nav.BadgeFrame = btnState.BadgeFrame
	nav.BadgeLabel = btnState.BadgeLabel

	nav.Sidebar = createFadeGroup(self.SidebarHolder, id)
	nav.Scroller, nav.TitleLabel = TabsBar.createSidebarPanel(nav.Sidebar, nav.Title, self.Hover, self.maid)

	table.insert(self.navs, nav)
	self.navsById[id] = nav
	nav:_applyState(true)

	if not self.activeNav or cfg.Default then
		self:_activate(nav)
	end

	return nav
end

function Window:SelectNav(id)
	local nav = type(id) == "table" and id or self.navsById[id]
	if nav then
		self:_activate(nav)
	end
end

function Window:SelectTab(id)
	local tab = type(id) == "table" and id or self.tabsById[id]
	if tab then
		self:_activate(tab.Nav, tab)
	end
end

function Window:GetTab(id)
	return self.tabsById[id]
end

function Window:Notify(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	self.notifyCounter = self.notifyCounter + 1
	local duration = cfg.Duration or 4
	local tone = C.accent
	if cfg.Type == "error" then
		tone = C.danger
	elseif cfg.Type == "success" then
		tone = C.success
	end

	local wrapper = create("Frame", {
		Name = "Toast",
		LayoutOrder = self.notifyCounter,
		Size = UDim2.fromOffset(280, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, self.NotifyHolder)

	local card = create("Frame", {
		Name = "Card",
		Position = UDim2.fromOffset(320, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, wrapper)
	Util.corner(card, 10)
	Util.stroke(card, C.border, 1)
	Util.padding(card, 12, 14, 14, 14)
	Util.list(card, 3)

	label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Title or "Notification",
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, card)

	if cfg.Content and cfg.Content ~= "" then
		label({
			Name = "Content",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = cfg.Content,
			TextSize = 12,
			TextColor3 = C.secondary,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, card)
	end

	local bar = create("Frame", {
		Name = "Progress",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = tone,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, card)

	local closed = false
	local toast = {}

	function toast:Close()
		if closed then
			return
		end
		closed = true
		local t = tween(card, T.Fast, { Position = UDim2.fromOffset(320, 0) })
		t.Completed:Once(function()
			wrapper:Destroy()
		end)
	end

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 3,
	}, card)
	hit.MouseButton1Click:Connect(function()
		toast:Close()
	end)

	tween(card, T.Slow, { Position = UDim2.fromOffset(0, 0) })

	if duration > 0 then
		tween(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
		task.delay(duration, function()
			toast:Close()
		end)
	else
		bar.Visible = false
	end

	return toast
end

function Window:GetConfig()
	local data = {}
	for flag, object in self.Flags do
		local value = object:GetValue()
		if typeof(value) == "EnumItem" then
			value = value.Name
		end
		data[flag] = value
	end
	return data
end

function Window:SetConfig(data)
	for flag, value in data do
		local object = self.Flags[flag]
		if object then
			pcall(object.SetValue, object, value, false)
		end
	end
end

function Window:SaveConfig()
	return HttpService:JSONEncode(self:GetConfig())
end

function Window:LoadConfig(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if ok and type(data) == "table" then
		self:SetConfig(data)
		return true
	end
	return false
end

function Window:SetVisible(visible)
	self.Gui.Enabled = visible
	if visible then
		task.defer(function()
			self.Hover:Refresh()
		end)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Gui.Enabled)
end

function Window:Destroy()
	self.maid:Destroy()
	self.TabChanged:Destroy()
	self.NavChanged:Destroy()
	self.Gui:Destroy()
end

function Nav:_applyState(instant)
	self._btnState.apply(instant)
end

function Nav:_firstTab()
	for _, group in self.groups do
		if group.tabs[1] then
			return group.tabs[1]
		end
	end
	return nil
end

function Nav:SetBadge(value)
	self.BadgeFrame.Visible = value ~= nil
	self.BadgeLabel.Text = value ~= nil and tostring(value) or ""
end

function Nav:SetTitle(text)
	self.Title = tostring(text or "")
	if self.TitleLabel then
		self.TitleLabel.Text = self.Title
	end
	self.Window:_updateBreadcrumb()
end

function Nav:AddGroup(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	local window = self.Window
	local group = setmetatable({
		Window = window,
		Nav = self,
		Id = cfg.Id,
		Title = cfg.Title,
		Prefix = cfg.Prefix or cfg.Title or "Tab",
		Editable = cfg.Editable == true,
		Addable = cfg.Addable == true or cfg.AddLabel ~= nil,
		AddLabel = cfg.AddLabel or "Add",
		OnAdd = cfg.OnAdd,
		Collapsed = cfg.Collapsed == true,
		tabs = {},
	}, Group)

	local gUi = TabsBar.createGroup(self.Scroller, {
		Id = group.Id,
		Title = group.Title,
		Collapsed = group.Collapsed,
		Addable = group.Addable,
		AddLabel = group.AddLabel,
	}, #self.groups + 1, window.Hover, window.maid, function(isCollapsed)
		group.Collapsed = isCollapsed
	end, function()
		if group.OnAdd then
			task.spawn(group.OnAdd, group)
		else
			local tab = group:AddTab({
				Name = group.Prefix .. " " .. (#group.tabs + 1),
				Count = 0,
			})
			tab:Select()
		end
	end)

	group.Holder = gUi.Holder
	group.Items = gUi.Items
	group.AddRow = gUi.AddRow

	table.insert(self.groups, group)
	return group
end

function Nav:AddTab(cfg)
	if not self.defaultGroup then
		self.defaultGroup = self:AddGroup({})
	end
	return self.defaultGroup:AddTab(cfg)
end

function Group:_reindex()
	for index, tab in self.tabs do
		tab.Row.LayoutOrder = index
	end
end

function Group:AddTab(cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or cfg or {}
	local window, nav = self.Window, self.Nav
	window.tabCounter = window.tabCounter + 1

	local id = cfg.Id or ("tab_" .. window.tabCounter)
	if window.tabsById[id] then
		warn("Duplicate tab id: " .. id)
		id = id .. "_" .. window.tabCounter
	end

	local locked = cfg.Locked == true or cfg.Pinned == true

	local tab = setmetatable({
		Window = window,
		Nav = nav,
		Group = self,
		Id = id,
		Name = cfg.Name or id,
		IconKey = cfg.Icon or "dot",
		Count = cfg.Count,
		Locked = locked,
		Pinned = locked,
		sectionCounter = 0,
		maid = Util.Maid.new(),
		Destroyed = Util.Signal.new(),
	}, Tab)

	local rowObj = TabsBar.createTabRow(self.Items, nav.Scroller, {
		Id = id,
		Name = tab.Name,
		Icon = tab.IconKey,
		Count = tab.Count,
		Locked = locked,
		Pinned = locked,
	}, #self.tabs + 1, self.Editable, window.Hover, tab.maid, {
		isActive = function()
			return nav.activeTab == tab
		end,
		onSelect = function()
			tab:Select()
		end,
		onMove = function(delta)
			tab:Move(delta)
		end,
		onDelete = function()
			tab:Destroy()
		end,
	})

	tab._rowObj = rowObj
	tab.Row = rowObj.Frame
	tab.RowStroke = rowObj.Stroke
	tab.RowIcon = rowObj.Icon
	tab.RowName = rowObj.Name
	tab.RowCount = rowObj.Count
	tab.Actions = rowObj.Actions

	tab.Page = createFadeGroup(window.PageHolder, id)
	tab.Scroller = createScroller(tab.Page, { 24, 24, 24, 24 })
	Util.list(tab.Scroller, 14)

	local header = create("Frame", {
		Name = "Header",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, tab.Scroller)
	Util.list(header, 4)
	tab.PageTitle = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 34),
		Text = cfg.Title or tab.Name,
		TextSize = 26,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, header)
	tab.PageDescription = label({
		Name = "Description",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Description or "",
		TextSize = 13,
		TextColor3 = C.secondary,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = cfg.Description ~= nil and cfg.Description ~= "",
	}, header)

	tab.maid:Give(tab.Page)
	tab.maid:Give(tab.Destroyed)

	table.insert(self.tabs, tab)
	window.tabsById[id] = tab
	tab:_applyState(true)

	if not nav.activeTab or cfg.Default then
		if window.activeNav == nav then
			window:_activate(nav, tab)
		else
			local previous = nav.activeTab
			nav.activeTab = tab
			if previous then
				previous:_applyState()
			end
			tab:_applyState(true)
		end
	end

	return tab
end

function Tab:_applyState(instant)
	self._rowObj.apply(instant)
end

function Tab:Select()
	self.Window:_activate(self.Nav, self)
end

function Tab:Move(delta)
	local tabs = self.Group.tabs
	local index = table.find(tabs, self)
	local target = index and index + delta
	if not target or target < 1 or target > #tabs then
		return
	end
	tabs[index], tabs[target] = tabs[target], tabs[index]
	self.Group:_reindex()
	task.defer(function()
		self.Window.Hover:Refresh()
	end)
end

function Tab:SetName(name)
	self.Name = name
	self.RowName.Text = name
	self.PageTitle.Text = name
	self.Window:_updateBreadcrumb()
end

function Tab:SetCount(count)
	self.Count = count
	self.RowCount.Text = count ~= nil and tostring(count) or ""
	self:_applyState(true)
end

function Tab:SetDescription(text)
	self.PageDescription.Text = text or ""
	self.PageDescription.Visible = text ~= nil and text ~= ""
end

function Tab:Destroy()
	if self.destroyed then
		return
	end
	self.destroyed = true
	local window, nav, group = self.Window, self.Nav, self.Group

	local index = table.find(group.tabs, self)
	if index then
		table.remove(group.tabs, index)
	end
	window.tabsById[self.Id] = nil
	group:_reindex()

	local wasActive = nav.activeTab == self
	if wasActive then
		nav.activeTab = nil
	end

	self.Destroyed:Fire()
	self.maid:Destroy()

	if wasActive then
		if window.activeNav == nav then
			window:_activate(nav, nil)
		else
			nav.activeTab = nav:_firstTab()
		end
	end
end

function Tab:AddSection(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	self.sectionCounter = self.sectionCounter + 1

	local card = create("Frame", {
		Name = "Section",
		LayoutOrder = self.sectionCounter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
	}, self.Scroller)
	Util.corner(card, 12)
	Util.stroke(card, C.border, 1)
	Util.padding(card, 8, 8, 8, 8)
	Util.list(card, 2)

	local section = setmetatable({
		Window = self.Window,
		Tab = self,
		Region = self.Scroller,
		Card = card,
		counter = 0,
		maid = Util.Maid.new(),
	}, Section)

	if cfg.Title then
		local title = label({
			Name = "Title",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 28),
			Text = cfg.Title,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.text,
		}, card)
		Util.padding(title, 0, 0, 0, 6)
		section.TitleLabel = title
	end

	section.Body = create("Frame", {
		Name = "Body",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, card)
	Util.list(section.Body, 2)

	self.maid:Give(section)
	return section
end

function Section:AddButton(cfg)
	return Elements.Button(self, cfg)
end

function Section:AddToggle(cfg)
	return Elements.Toggle(self, cfg)
end

function Section:AddLabel(cfg)
	return Elements.Label(self, cfg)
end

function Section:AddSlider(cfg)
	return Elements.Slider(self, cfg)
end

function Section:AddDropdown(cfg)
	return Elements.Dropdown(self, cfg)
end

function Section:AddInput(cfg)
	return Elements.Input(self, cfg)
end

function Section:AddKeybind(cfg)
	return Elements.Keybind(self, cfg)
end

function Section:SetTitle(text)
	if self.TitleLabel then
		self.TitleLabel.Text = text
	end
end

function Section:Destroy()
	self.maid:Destroy()
	self.Card:Destroy()
end

return Library
