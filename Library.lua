local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Theme = require(script.Theme)
local Util = require(script.Util)
local Icons = require(script.Icons)
local Elements = require(script.Elements)
local Highlighter = require(script.Highlighter)
local Templates = require(script.Templates)
local Storage = require(script.Storage)
local Charts = require(script.Charts)
local Dashboard = require(script.Dashboard)

local C = Theme.Colors
local T = Theme.Tween
local S = Theme.Sizes

local create, tween, label = Util.create, Util.tween, Util.label

local Library = {}
Library.Icons = Icons
Library.Theme = Theme
Library.Highlighter = Highlighter
Library.Templates = Templates
Library.Storage = Storage
Library.Charts = Charts
Library.Dashboard = Dashboard
Library.Version = "2.0.0"

function Library:CreateHub(config)
	return Dashboard.new(config or {})
end

Library.CreateLunorHub = Library.CreateHub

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
	}, parent)
	Util.padding(scroller, padding[1], padding[2], padding[3], padding[4])
	return scroller
end

function Library:CreateWindow(config)
	return Window.new(config or {})
end

function Window.new(config)
	local self = setmetatable({}, Window)
	self.Title = config.Title or "Window"
	self.Size = config.Size or Vector2.new(920, 620)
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

	local container = create("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		BackgroundColor3 = C.window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	Util.corner(container, Theme.Radius.Window)
	Util.stroke(container, C.border, 1)
	self.Container = container

	local uiScale = create("UIScale", { Scale = 1 }, container)
	local function updateScale()
		local viewport = Workspace.CurrentCamera.ViewportSize
		local scale = math.min((viewport.X - 24) / self.Size.X, (viewport.Y - 24) / self.Size.Y, 1.35)
		uiScale.Scale = math.max(scale, 0.3)
	end
	updateScale()
	self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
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
		local viewport = Workspace.CurrentCamera.ViewportSize
		notifyScale.Scale = math.clamp((viewport.X - 16) / 312, 0.6, 1)
	end
	updateNotifyScale()
	self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateNotifyScale))

	local navBar = create("Frame", {
		Name = "NavigationBar",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(0, S.Nav, 1, -24),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
	}, container)
	Util.corner(navBar, Theme.Radius.Sidebar)
	Util.stroke(navBar, C.borderSubtle, 1)

	local logo = create("Frame", {
		Name = "Logo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
	}, navBar)
	Util.corner(logo, 999)
	Icons.create(logo, config.Logo or "lunor", 24, C.pureWhite)

	self.NavList = create("Frame", {
		Name = "NavList",
		Position = UDim2.new(0, 0, 0, 86),
		Size = UDim2.new(1, 0, 1, -188),
		BackgroundTransparency = 1,
	}, navBar)
	local navLayout = Util.list(self.NavList, 10)
	navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	self.BottomNavList = create("Frame", {
		Name = "BottomNavList",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 96),
		BackgroundTransparency = 1,
	}, navBar)
	local bottomLayout = Util.list(self.BottomNavList, 10)
	bottomLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	bottomLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

	self.SidebarHolder = create("Frame", {
		Name = "SidebarHolder",
		Position = UDim2.new(0, S.Nav + 20, 0, 0),
		Size = UDim2.new(0, S.Sidebar, 1, 0),
		BackgroundTransparency = 1,
	}, container)

	local contentOffset = S.Nav + S.Sidebar + 24
	local content = create("Frame", {
		Name = "Content",
		Position = UDim2.new(0, contentOffset, 0, 12),
		Size = UDim2.new(1, -(contentOffset + 12), 1, -24),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, container)
	Util.corner(content, Theme.Radius.Card)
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
		local dragBar = create("TextButton", {
			Name = "DragBar",
			Size = UDim2.new(1, 0, 0, S.Topbar),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, content)
		local dragging = false
		local startPoint = Vector2.zero
		local startPosition = container.Position

		dragBar.InputBegan:Connect(function(input)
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
	if tab then
		self.Breadcrumb.Text = string.format(
			'%s  <font color="#%s">/</font>  <font color="#%s">%s</font>',
			root,
			C.muted:ToHex(),
			C.text:ToHex(),
			Util.escape(tab.Name)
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
	local wrapper = create("Frame", {
		Name = id,
		LayoutOrder = #self.navs + 1,
		Size = UDim2.fromOffset(42, 42),
		BackgroundTransparency = 1,
	}, navHost)

	local button = create("TextButton", {
		Name = "Button",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.navInactive,
		BackgroundTransparency = 0,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, wrapper)
	Util.corner(button, 999)
	nav.ButtonStroke = Util.stroke(button, C.borderSubtle, 1, 0.4)
	local press = create("UIScale", { Scale = 1 }, button)

	nav.Wrapper = wrapper
	nav.Button = button
	nav.Icon = Icons.create(button, cfg.Icon or "dot", 18, C.secondary)

	nav.BadgeFrame = create("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -2, 0, 4),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Visible = cfg.Badge ~= nil,
		ZIndex = 3,
	}, wrapper)
	Util.corner(nav.BadgeFrame, 9)
	nav.BadgeLabel = label({
		Size = UDim2.fromScale(1, 1),
		Text = cfg.Badge and tostring(cfg.Badge) or "",
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.black,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, nav.BadgeFrame)

	nav.Sidebar = createFadeGroup(self.SidebarHolder, id)
	label({
		Name = "Title",
		Position = UDim2.fromOffset(22, 24),
		Size = UDim2.new(1, -44, 0, 24),
		Text = nav.Title,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
	}, nav.Sidebar)

	local scrollerHolder = create("Frame", {
		Name = "ScrollerHolder",
		Position = UDim2.fromOffset(0, 66),
		Size = UDim2.new(1, 0, 1, -66),
		BackgroundTransparency = 1,
	}, nav.Sidebar)
	nav.Scroller = createScroller(scrollerHolder, { 0, 12, 16, 12 })
	Util.list(nav.Scroller, 2)
	self.maid:Give(nav.Scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		self.Hover:Refresh()
	end))

	self.maid:Give(self.Hover:Register(wrapper, navHost, function(hovered)
		nav.hovered = hovered
		nav:_applyState()
	end, nil))

	button.MouseButton1Click:Connect(function()
		self:_activate(nav)
	end)
	button.MouseButton1Down:Connect(function()
		tween(press, T.Press, { Scale = 0.9 })
	end)
	button.MouseButton1Up:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
	end)
	button.MouseLeave:Connect(function()
		tween(press, T.Fast, { Scale = 1 })
	end)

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
	self.Gui:Destroy()
end

function Nav:_applyState(instant)
	local info = not instant and T.Fast or nil
	local active = self.Window.activeNav == self
	tween(self.Button, info, {
		BackgroundColor3 = active and C.navActive or (self.hovered and C.cardHover or C.navInactive),
		BackgroundTransparency = 0,
	})
	if self.ButtonStroke then
		tween(self.ButtonStroke, info, {
			Color = active and C.navActiveBorder or C.borderSubtle,
			Transparency = active and 0.15 or 0.4,
		})
	end
	self.Icon.setColor(active and C.pureWhite or (self.hovered and C.text or C.secondary), info)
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

function Nav:AddGroup(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	local window = self.Window
	local group = setmetatable({
		Window = window,
		Nav = self,
		Title = cfg.Title,
		Editable = cfg.Editable == true,
		Addable = cfg.Addable == true,
		AddLabel = cfg.AddLabel or "Add",
		OnAdd = cfg.OnAdd,
		Collapsed = cfg.Collapsed == true,
		tabs = {},
	}, Group)

	local holder = create("Frame", {
		Name = cfg.Title or "Group",
		LayoutOrder = #self.groups + 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, self.Scroller)
	Util.list(holder, 2)
	group.Holder = holder

	group.Items = create("Frame", {
		Name = "Items",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = not group.Collapsed,
	}, holder)
	Util.list(group.Items, 2)

	if group.Title then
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
		local arrow = Icons.create(header, "chevdown", 12, C.muted, UDim2.new(0, 20, 0.5, 0))
		arrow.holder.Rotation = group.Collapsed and -90 or 0
		local title = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 36, 0.5, 0),
			Size = UDim2.new(1, -48, 1, 0),
			Text = group.Title,
			TextSize = 12,
			Font = Enum.Font.Gotham,
			TextColor3 = C.muted,
		}, header)

		window.maid:Give(window.Hover:Register(header, self.Scroller, function(hovered)
			tween(title, T.Fast, { TextColor3 = hovered and C.secondary or C.muted })
			arrow.setColor(hovered and C.secondary or C.muted, T.Fast)
		end, nil))

		hit.MouseButton1Click:Connect(function()
			group.Collapsed = not group.Collapsed
			group.Items.Visible = not group.Collapsed
			tween(arrow.holder, T.Slow, { Rotation = group.Collapsed and -90 or 0 })
			task.defer(function()
				window.Hover:Refresh()
			end)
		end)
	end

	if group.Addable then
		local frame = create("Frame", {
			Name = "AddRow",
			LayoutOrder = 100000,
			Size = UDim2.new(1, 0, 0, S.Row),
			BackgroundColor3 = C.hover,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, group.Items)
		Util.corner(frame, 9)
		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, frame)
		local icon = Icons.create(frame, "plus", 16, C.muted, UDim2.new(0, 22, 0.5, 0))
		local name = label({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 42, 0.5, 0),
			Size = UDim2.new(1, -56, 1, 0),
			Text = group.AddLabel,
			TextSize = 13,
			TextColor3 = C.muted,
		}, frame)

		window.maid:Give(window.Hover:Register(frame, self.Scroller, function(hovered)
			tween(frame, T.Fast, { BackgroundTransparency = hovered and 0 or 1 })
			icon.setColor(hovered and C.secondary or C.muted, T.Fast)
			tween(name, T.Fast, { TextColor3 = hovered and C.secondary or C.muted })
		end, nil))

		hit.MouseButton1Click:Connect(function()
			if group.OnAdd then
				task.spawn(group.OnAdd, group)
			else
				local tab = group:AddTab({ Name = (group.Title or "Tab") .. " " .. (#group.tabs + 1) })
				tab:Select()
			end
		end)
	end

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

	local tab = setmetatable({
		Window = window,
		Nav = nav,
		Group = self,
		Id = id,
		Name = cfg.Name or id,
		IconKey = cfg.Icon or "dot",
		Count = cfg.Count,
		Locked = cfg.Locked == true,
		hovered = false,
		sectionCounter = 0,
		maid = Util.Maid.new(),
		Destroyed = Util.Signal.new(),
	}, Tab)

	local row = create("Frame", {
		Name = id,
		LayoutOrder = #self.tabs + 1,
		Size = UDim2.new(1, 0, 0, S.Row),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, self.Items)
	Util.corner(row, 9)
	tab.Row = row
	tab.RowStroke = Util.stroke(row, C.border, 1, 1)

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 1,
	}, row)

	tab.RowIcon = Icons.create(row, tab.IconKey, 18, C.secondary, UDim2.new(0, 22, 0.5, 0))

	tab.RowName = label({
		Name = "Name",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 42, 0.5, 0),
		Size = UDim2.new(1, -112, 1, 0),
		Text = tab.Name,
		TextSize = 13,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)

	tab.RowCount = label({
		Name = "Count",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(40, 20),
		Text = tab.Count ~= nil and tostring(tab.Count) or "",
		TextSize = 12,
		Font = Enum.Font.Code,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)

	if self.Editable and not tab.Locked then
		local actions = create("Frame", {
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
		tab.Actions = actions

		local function actionButton(iconKey, order, hoverColor, callback)
			local button = create("TextButton", {
				LayoutOrder = order,
				Size = UDim2.fromOffset(22, 22),
				BackgroundColor3 = C.selected,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 5,
			}, actions)
			Util.corner(button, 6)
			local icon = Icons.create(button, iconKey, 14, C.secondary)
			button.MouseEnter:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 0 })
				icon.setColor(hoverColor, T.Fast)
			end)
			button.MouseLeave:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 1 })
				icon.setColor(C.secondary, T.Fast)
			end)
			button.MouseButton1Click:Connect(callback)
		end

		actionButton("chevup", 1, C.text, function()
			tab:Move(-1)
		end)
		actionButton("chevdown", 2, C.text, function()
			tab:Move(1)
		end)
		actionButton("close", 3, C.danger, function()
			tab:Destroy()
		end)
	end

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

	tab.maid:Give(row)
	tab.maid:Give(tab.Page)
	tab.maid:Give(window.Hover:Register(row, nav.Scroller, function(hovered)
		tab.hovered = hovered
		tab:_applyState()
	end, function()
		return nav.activeTab == tab
	end))
	tab.maid:Give(tab.Destroyed)

	hit.MouseButton1Click:Connect(function()
		tab:Select()
	end)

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
	local info = not instant and T.Fast or nil
	local active = self.Nav.activeTab == self
	local lit = active or self.hovered
	local showActions = self.Actions ~= nil and self.hovered
	local tone = active and C.text or (self.hovered and C.textSoft or C.secondary)
	tween(self.Row, info, {
		BackgroundColor3 = active and C.card or C.hover,
		BackgroundTransparency = lit and 0 or 1,
	})
	tween(self.RowStroke, info, { Transparency = active and 0 or 1 })
	self.RowIcon.setColor(tone, info)
	tween(self.RowName, info, { TextColor3 = tone })
	if self.Actions then
		self.Actions.Visible = showActions
	end
	self.RowCount.Visible = self.Count ~= nil and not showActions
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
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, self.Scroller)
	Util.corner(card, 14)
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
