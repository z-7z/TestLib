local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Theme = require(script.Theme)
local Util = require(script.Util)
local Icons = require(script.Icons)
local TabsBar = require(script.TabsBar)
local Elements = require(script.Elements)
local Charts = require(script.Charts)
local Widgets = require(script.Widgets)

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween
local S = Theme.Sizes
local R = Theme.Radius

local create, tween, label, corner, stroke, padding =
	Util.create, Util.tween, Util.label, Util.corner, Util.stroke, Util.padding

local Library = {}
Library.Icons = Icons
Library.Theme = Theme
Library.TabsBar = TabsBar
Library.Charts = Charts
Library.Widgets = Widgets
Library.Sound = Util.Sound
Library.Version = "3.7.0"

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

local function setShown(group, shown, slideY, slideX)
	if group:GetAttribute("Shown") == shown then
		return
	end
	group:SetAttribute("Shown", shown)
	if shown then
		group.Visible = true
		group.Position = UDim2.fromOffset(slideX or 0, slideY or 0)
		tween(group, T.Smooth or T.Slow, { GroupTransparency = 0, Position = UDim2.new() })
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

local function createScroller(parent, pad)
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
	padding(scroller, pad[1], pad[2], pad[3], pad[4])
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
	local lp = Players.LocalPlayer
	local displayName = (lp and (lp.DisplayName or lp.Name)) or "Developer"

	self.Title = config.Title or "Lunor UI"
	self.Greeting = config.Greeting or ("Welcome Back, " .. displayName)
	self.Size = config.Size or Vector2.new(1180, 760)
	self.ToggleKey = config.ToggleKey
	self.sidebarOpen = config.SidebarOpen ~= false
	self.maid = Util.Maid.new()
	self.Hover = Util.newHover()
	self.TabChanged = Util.Signal.new()
	self.NavChanged = Util.Signal.new()
	self.Flags = {}
	self.navs = {}
	self.navsById = {}
	self.tabsById = {}
	self.searchIndex = {}
	self.notifHistory = {}
	self.unreadNotifs = 0
	self.tabCounter = 0
	self.notifyCounter = 0
	self.activeNav = nil
	self.activePopover = nil

	local parent = config.Parent or lp:WaitForChild("PlayerGui")
	local name = config.Name or "LunorUILibrary"
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end

	self.Gui = create("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		AutoLocalize = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 10,
	}, parent)

	self.TabChangedEvent = create("BindableEvent", { Name = "TabChanged" }, self.Gui)
	self.NavChangedEvent = create("BindableEvent", { Name = "NavChanged" }, self.Gui)

	local container = create("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		BackgroundColor3 = C.window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	corner(container, R.Window)
	stroke(container, C.border, 1)
	self.Container = container

	local uiScale = create("UIScale", { Scale = 1 }, container)
	self._baseScale = 1
	self._visible = true
	local function updateScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local viewport = cam.ViewportSize
		local scale = math.min((viewport.X - 24) / self.Size.X, (viewport.Y - 24) / self.Size.Y, 1.25)
		self._baseScale = math.max(scale, 0.35)
		if self._visible then
			uiScale.Scale = self._baseScale
		end
	end
	updateScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end
	self.UIScale = uiScale

	-- Smooth entrance animation on initial mount
	uiScale.Scale = self._baseScale * 0.94
	tween(uiScale, T.Spring or T.Smooth, { Scale = self._baseScale })
	tween(container, T.Smooth or T.Slow, { Position = UDim2.fromScale(0.5, 0.5) })

	-- Configure subtle UI Sound Engine from window options
	if config.Sounds ~= nil then
		Util.Sound.setEnabled(config.Sounds)
	end
	if config.SoundVolume ~= nil then
		Util.Sound.setVolume(config.SoundVolume)
	end
	if config.SoundPreset ~= nil then
		Util.Sound.setPreset(config.SoundPreset)
	end
	if type(config.SoundPack) == "table" then
		Util.Sound.setOverrides(config.SoundPack)
	end

	-- Compact floating obsidian-glass toast notification stack (defaults to BottomRight)
	self._notifyPosition = config.NotifyPosition or "BottomRight"
	self._activeToasts = {}
	self.NotifyHolder = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.new(0, 248, 1, -24),
		BackgroundTransparency = 1,
		ZIndex = 40,
	}, self.Gui)
	self._notifyLayout = create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}, self.NotifyHolder)
	local notifyScale = create("UIScale", { Scale = 1 }, self.NotifyHolder)
	local function updateNotifyScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		notifyScale.Scale = math.clamp((cam.ViewportSize.X - 24) / 310, 0.72, 0.96)
	end
	updateNotifyScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateNotifyScale))
	end
	self:SetNotifyPosition(self._notifyPosition)

	-- Mount custom 2-column TabsBar (NavigationBar capsule + TabsSidebar card)
	local shell = TabsBar.mountShell(container, {
		OuterPad = S.OuterPad,
		Gap = S.Gap,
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

	-- Main right-hand workspace area (Header + transparent PageHolder for sleek cards)
	local contentX = self.sidebarOpen and shell.TotalWidth or shell.CollapsedWidth
	shell.SidebarHolder.Visible = self.sidebarOpen

	local content = create("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(contentX, S.OuterPad),
		Size = UDim2.new(1, -(contentX + S.OuterPad), 1, -(S.OuterPad * 2)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
	}, container)
	self.ContentFrame = content

	-- Top Header Bar matching the modern Lunor design
	local header = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, S.Topbar),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, content)
	self.Header = header

	local dragHandle = create("TextButton", {
		Name = "DragBar",
		Size = UDim2.new(1, -310, 1, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 9,
	}, header)

	-- Sidebar collapse/expand button
	local sbBtn = create("TextButton", {
		Name = "SidebarToggle",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = C.card,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 12,
	}, header)
	corner(sbBtn, 10)
	local sbStroke = stroke(sbBtn, C.border, 1)
	local sbScale = create("UIScale", { Scale = 1 }, sbBtn)
	local sbIcon = Icons.create(sbBtn, "sidebar", 16, C.textSoft, UDim2.fromScale(0.5, 0.5), 13)
	sbBtn.MouseEnter:Connect(function()
		tween(sbBtn, T.Fast, { BackgroundColor3 = C.cardHover })
		tween(sbStroke, T.Fast, { Color = C.borderFocus })
		sbIcon.setColor(C.text, T.Fast)
	end)
	sbBtn.MouseLeave:Connect(function()
		tween(sbBtn, T.Fast, { BackgroundColor3 = C.card })
		tween(sbStroke, T.Fast, { Color = C.border })
		tween(sbScale, T.Fast, { Scale = 1 })
		sbIcon.setColor(C.textSoft, T.Fast)
	end)
	sbBtn.MouseButton1Down:Connect(function()
		tween(sbScale, T.Press, { Scale = 0.88 })
	end)
	sbBtn.MouseButton1Up:Connect(function()
		tween(sbScale, T.Spring or T.Fast, { Scale = 1 })
	end)
	sbBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self:ToggleSidebar()
	end)

	self.Breadcrumb = label({
		Name = "Breadcrumb",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 44, 0.5, 0),
		Size = UDim2.new(1, -366, 0, 32),
		Text = "",
		TextSize = 18,
		Font = F.Medium,
		RichText = true,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 11,
	}, header)

	-- Right header cluster: Pill Search + Bell button + User avatar circle
	local rightCluster = create("Frame", {
		Name = "HeaderControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(356, 38),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, header)
	Util.hlist(rightCluster, 10, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local searchPill = create("Frame", {
		Name = "SearchPill",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(216, 38),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, rightCluster)
	corner(searchPill, R.Pill)
	local searchStroke = stroke(searchPill, C.border, 1)
	Icons.create(searchPill, "search", 14, C.secondary, UDim2.new(0, 18, 0.5, 0), 13)

	local searchBox = create("TextBox", {
		Name = "SearchInput",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -46, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		PlaceholderText = config.SearchPlaceholder or "Search",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.text,
		TextSize = 12,
		Font = F.Regular,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		ZIndex = 13,
	}, searchPill)
	self.SearchBox = searchBox

	-- Notification bell circle button
	local bellBtn = create("TextButton", {
		Name = "NotificationsButton",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = C.card,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 12,
	}, rightCluster)
	corner(bellBtn, R.Pill)
	local bellStroke = stroke(bellBtn, C.border, 1)
	local bellScale = create("UIScale", { Scale = 1 }, bellBtn)
	local bellIcon = Icons.create(bellBtn, "bell", 16, C.textSoft, UDim2.fromScale(0.5, 0.5), 13)
	self._bellIcon = bellIcon

	local bellDot = create("Frame", {
		Name = "UnreadDot",
		Position = UDim2.new(1, -11, 0, 7),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 14,
	}, bellBtn)
	corner(bellDot, R.Pill)
	stroke(bellDot, C.card, 1.5)
	Util.pulseDot(bellDot, self.maid, 2.2)
	self._bellDot = bellDot

	bellBtn.MouseEnter:Connect(function()
		tween(bellBtn, T.Fast, { BackgroundColor3 = C.cardHover })
		tween(bellStroke, T.Fast, { Color = C.borderFocus })
		bellIcon.setColor(C.pureWhite, T.Fast)
	end)
	bellBtn.MouseLeave:Connect(function()
		tween(bellBtn, T.Fast, { BackgroundColor3 = C.card })
		tween(bellStroke, T.Fast, { Color = C.border })
		tween(bellScale, T.Fast, { Scale = 1 })
		bellIcon.setColor(C.textSoft, T.Fast)
	end)
	bellBtn.MouseButton1Down:Connect(function()
		tween(bellScale, T.Press, { Scale = 0.88 })
	end)
	bellBtn.MouseButton1Up:Connect(function()
		tween(bellScale, T.Spring or T.Fast, { Scale = 1 })
	end)

	-- User profile avatar circle button
	local avatarBtn = create("TextButton", {
		Name = "AvatarButton",
		LayoutOrder = 3,
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = Color3.fromHex("#1A1A1A"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 12,
	}, rightCluster)
	corner(avatarBtn, R.Pill)
	local avatarStroke = stroke(avatarBtn, Color3.fromHex("#363636"), 1.2, 0.1)
	local avatarScale = create("UIScale", { Scale = 1 }, avatarBtn)
	avatarBtn.MouseEnter:Connect(function()
		tween(avatarStroke, T.Fast, { Color = C.borderFocus, Transparency = 0 })
		tween(avatarScale, T.Bounce or T.Fast, { Scale = 1.05 })
	end)
	avatarBtn.MouseLeave:Connect(function()
		tween(avatarStroke, T.Fast, { Color = Color3.fromHex("#363636"), Transparency = 0.1 })
		tween(avatarScale, T.Fast, { Scale = 1 })
	end)
	avatarBtn.MouseButton1Down:Connect(function()
		tween(avatarScale, T.Press, { Scale = 0.9 })
	end)
	avatarBtn.MouseButton1Up:Connect(function()
		tween(avatarScale, T.Spring or T.Fast, { Scale = 1 })
	end)

	local avatarInitial = label({
		Size = UDim2.fromScale(1, 1),
		Text = string.upper(string.sub(displayName, 1, 1)),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 13,
	}, avatarBtn)

	if lp and lp.UserId and lp.UserId > 0 then
		local avatarImg = create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = "",
			Visible = false,
			ZIndex = 14,
		}, avatarBtn)
		corner(avatarImg, R.Pill)
		task.spawn(function()
			local ok, url, ready = pcall(
				Players.GetUserThumbnailAsync,
				Players,
				lp.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
			if ok and ready and url and url ~= "" and avatarImg.Parent then
				avatarImg.Image = url
				avatarImg.Visible = true
				avatarInitial.Visible = false
			end
		end)
	end

	-- PageHost (below Header)
	self.PageHolder = create("Frame", {
		Name = "PageHolder",
		Position = UDim2.fromOffset(0, S.Topbar + 10),
		Size = UDim2.new(1, 0, 1, -(S.Topbar + 10)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, content)

	-- Build interactive popovers (Search results, Notification log, Profile menu)
	self:_buildPopovers(container, displayName, lp and lp.Name or "developer")

	searchBox.Focused:Connect(function()
		tween(searchStroke, T.Fast, { Color = C.accentLight })
		tween(searchPill, T.Slow, { Size = UDim2.fromOffset(252, 38), BackgroundColor3 = C.cardSecondary })
		if searchBox.Text ~= "" then
			self:_showSearchResults(searchBox.Text)
		end
	end)
	searchBox.FocusLost:Connect(function()
		tween(searchStroke, T.Fast, { Color = C.border })
		tween(searchPill, T.Slow, { Size = UDim2.fromOffset(216, 38), BackgroundColor3 = C.card })
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local q = searchBox.Text
		if q == "" then
			if self.activePopover == "search" then
				self:_closePopovers()
			end
		else
			self:_showSearchResults(q)
		end
	end)

	bellBtn.MouseButton1Click:Connect(function()
		self.unreadNotifs = 0
		bellDot.Visible = false
		self:_rebuildNotifPopover()
		self:_togglePopover("notif")
	end)

	avatarBtn.MouseButton1Click:Connect(function()
		self:_togglePopover("profile")
	end)

	-- Window dragging (header + sidebar top title strip)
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

		bindDrag(dragHandle)
		local sbDrag = create("TextButton", {
			Name = "SidebarDragBar",
			Size = UDim2.new(1, 0, 0, 52),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
		}, shell.SidebarHolder)
		bindDrag(sbDrag)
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

function Window:_buildPopovers(container, displayName, userName)
	local backdrop = create("TextButton", {
		Name = "PopoverBackdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 48,
	}, container)
	backdrop.MouseButton1Click:Connect(function()
		self:_closePopovers()
	end)
	self._popoverBackdrop = backdrop
	self._popovers = {}

	-- Search popover
	local sPop = Util.card(container, {
		Name = "SearchPopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -110, 0, S.OuterPad + S.Topbar + 6),
		Size = UDim2.fromOffset(296, 244),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 52,
	}, 16, Color3.fromHex("#2B2B2B"))
	padding(sPop, 10, 10, 10, 10)
	local sList = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 53,
	}, sPop)
	Util.list(sList, 4)
	self._searchList = sList
	self._popovers.search = sPop

	-- Notifications popover (matching obsidian glass card style)
	local nPop = Util.card(container, {
		Name = "NotifPopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -56, 0, S.OuterPad + S.Topbar + 6),
		Size = UDim2.fromOffset(276, 238),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 52,
	}, 14, Color3.fromHex("#2B2B2B"), "subtle")
	Util.topHighlight(nPop, 0.68, 56)

	local nHdrBg = create("Frame", {
		Name = "HeaderBg",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Color3.fromHex("#131313"),
		BorderSizePixel = 0,
		ZIndex = 52,
	}, nPop)
	corner(nHdrBg, 14)
	create("Frame", {
		Position = UDim2.new(0, 0, 1, -14),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundColor3 = Color3.fromHex("#131313"),
		BorderSizePixel = 0,
		ZIndex = 52,
	}, nHdrBg)

	local nHdr = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 53,
	}, nPop)
	padding(nHdr, 0, 10, 0, 10)

	local nIcBox = create("Frame", {
		Name = "IconTile",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Color3.fromHex("#1E1E1E"),
		BorderSizePixel = 0,
		ZIndex = 54,
	}, nHdr)
	corner(nIcBox, 7)
	stroke(nIcBox, Color3.fromHex("#323232"), 1)
	Icons.create(nIcBox, "bell", 10, C.pureWhite, UDim2.fromScale(0.5, 0.5), 55)

	label({
		Position = UDim2.fromOffset(29, 0),
		Size = UDim2.fromOffset(82, 38),
		Text = "Notifications",
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 54,
	}, nHdr)

	local nCountPill = create("Frame", {
		Name = "CountPill",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 109, 0.5, 0),
		Size = UDim2.fromOffset(20, 15),
		BackgroundColor3 = Color3.fromHex("#1F1F1F"),
		BorderSizePixel = 0,
		ZIndex = 54,
	}, nHdr)
	corner(nCountPill, R.Pill)
	stroke(nCountPill, Color3.fromHex("#303030"), 1)
	local nCountLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "0",
		TextSize = 8,
		Font = F.Mono,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 55,
	}, nCountPill)
	self._notifCountLbl = nCountLbl

	local clearBtn = create("TextButton", {
		Name = "ClearBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(52, 20),
		BackgroundColor3 = Color3.fromHex("#1C1C1C"),
		AutoButtonColor = false,
		Text = "Clear all",
		TextSize = 9,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		ZIndex = 54,
	}, nHdr)
	corner(clearBtn, R.Pill)
	local clearStroke = stroke(clearBtn, Color3.fromHex("#2E2E2E"), 1)
	clearBtn.MouseEnter:Connect(function()
		tween(clearBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#282828"), TextColor3 = C.pureWhite })
		tween(clearStroke, T.Fast, { Color = Color3.fromHex("#424242") })
	end)
	clearBtn.MouseLeave:Connect(function()
		tween(clearBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#1C1C1C"), TextColor3 = C.textSoft })
		tween(clearStroke, T.Fast, { Color = Color3.fromHex("#2E2E2E") })
	end)
	clearBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		Util.pop(clearBtn, 0.94)
		table.clear(self.notifHistory)
		self:_rebuildNotifPopover()
	end)

	create("Frame", {
		Name = "HeaderDivider",
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#1F1F1F"),
		BorderSizePixel = 0,
		ZIndex = 54,
	}, nPop)

	local nList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 39),
		Size = UDim2.new(1, 0, 1, -39),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 53,
	}, nPop)
	padding(nList, 8, 8, 8, 8)
	Util.list(nList, 5)
	self._notifList = nList
	self._popovers.notif = nPop

	-- Profile popover
	local pPop = Util.card(container, {
		Name = "ProfilePopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -S.OuterPad, 0, S.OuterPad + S.Topbar + 6),
		Size = UDim2.fromOffset(228, 162),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 52,
	}, 16, Color3.fromHex("#2B2B2B"))
	padding(pPop, 12, 12, 12, 12)
	Util.list(pPop, 6)
	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Text = displayName,
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 53,
	}, pPop)
	label({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 14),
		Text = "@" .. userName .. " • " .. self.Title,
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 53,
	}, pPop)
	create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
		ZIndex = 53,
	}, pPop)

	local function menuItem(order, text, iconKey, fn)
		local b = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = C.cardHover,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 53,
		}, pPop)
		corner(b, 8)
		Icons.create(b, iconKey, 13, C.textSoft, UDim2.new(0, 14, 0.5, 0), 54)
		label({
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -36, 1, 0),
			Text = text,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			ZIndex = 54,
		}, b)
		b.MouseEnter:Connect(function()
			tween(b, T.Fast, { BackgroundTransparency = 0 })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundTransparency = 1 })
		end)
		b.MouseButton1Click:Connect(function()
			self:_closePopovers()
			fn()
		end)
	end

	menuItem(4, "Toggle Tabs Sidebar", "sidebar", function()
		self:ToggleSidebar()
	end)
	menuItem(5, "Print Config JSON", "save", function()
		print(self:SaveConfig())
		self:Notify({ Title = "Config Exported", Content = "Printed JSON snapshot to output.", Type = "success", Duration = 2.5 })
	end)
	menuItem(6, "Hide Window" .. (self.ToggleKey and (" (" .. self.ToggleKey.Name .. ")") or ""), "close", function()
		self:SetVisible(false)
	end)

	self._popovers.profile = pPop
end

function Window:_closePopovers()
	self.activePopover = nil
	if self._popoverBackdrop then
		self._popoverBackdrop.Visible = false
	end
	for _, pop in self._popovers do
		pop.Visible = false
	end
end

function Window:_togglePopover(key)
	if self.activePopover == key then
		Util.playSound("close")
		self:_closePopovers()
		return
	end
	self:_closePopovers()
	local pop = self._popovers[key]
	if pop then
		Util.playSound("open")
		self.activePopover = key
		self._popoverBackdrop.Visible = true
		pop.Visible = true
		local ps = pop:FindFirstChild("PopScale") or create("UIScale", { Name = "PopScale", Scale = 1 }, pop)
		ps.Scale = 0.92
		tween(ps, T.Spring or T.Fast, { Scale = 1 })
	end
end

function Window:_rebuildNotifPopover()
	Util.clearChildren(self._notifList, true)
	if self._notifCountLbl then
		self._notifCountLbl.Text = tostring(#self.notifHistory)
	end
	if #self.notifHistory == 0 then
		local empty = create("Frame", {
			Size = UDim2.new(1, 0, 0, 180),
			BackgroundTransparency = 1,
			ZIndex = 54,
		}, self._notifList)
		local ic = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, -16),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = Color3.fromHex("#161616"),
			BorderSizePixel = 0,
			ZIndex = 54,
		}, empty)
		corner(ic, 9)
		stroke(ic, Color3.fromHex("#282828"), 1)
		Icons.create(ic, "bell", 14, C.muted, UDim2.fromScale(0.5, 0.5), 55)
		label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 13),
			Size = UDim2.new(1, -20, 0, 14),
			Text = "All caught up",
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 54,
		}, empty)
		label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 28),
			Size = UDim2.new(1, -20, 0, 12),
			Text = "New alerts will appear here.",
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 54,
		}, empty)
		return
	end
	for idx = #self.notifHistory, 1, -1 do
		local n = self.notifHistory[idx]
		local card = create("Frame", {
			LayoutOrder = #self.notifHistory - idx + 1,
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundColor3 = Color3.fromHex("#141414"),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 54,
		}, self._notifList)
		corner(card, 9)
		local cStroke = stroke(card, Color3.fromHex("#232323"), 1)

		local icBox = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = n.bg or C.accentPillBg,
			BorderSizePixel = 0,
			ZIndex = 55,
		}, card)
		corner(icBox, 7)
		stroke(icBox, n.color or C.accentLight, 1, 0.52)
		Icons.create(icBox, n.icon or "sparkle", 11, n.color or C.accentLight, UDim2.fromScale(0.5, 0.5), 56)

		label({
			Position = UDim2.fromOffset(39, 7),
			Size = UDim2.new(1, -86, 0, 13),
			Text = n.title,
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 55,
		}, card)
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.fromOffset(38, 12),
			Text = n.time,
			TextSize = 8,
			Font = F.Mono,
			TextColor3 = Color3.fromHex("#6E6E6E"),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 55,
		}, card)
		label({
			Position = UDim2.fromOffset(39, 22),
			Size = UDim2.new(1, -47, 0, 12),
			Text = n.content ~= "" and n.content or "Notification",
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = Color3.fromHex("#848484"),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 55,
		}, card)

		local rowHit = create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 56,
		}, card)
		rowHit.MouseEnter:Connect(function()
			tween(card, T.Fast, { BackgroundColor3 = Color3.fromHex("#1B1B1B") })
			tween(cStroke, T.Fast, { Color = Color3.fromHex("#353535") })
		end)
		rowHit.MouseLeave:Connect(function()
			tween(card, T.Fast, { BackgroundColor3 = Color3.fromHex("#141414") })
			tween(cStroke, T.Fast, { Color = Color3.fromHex("#232323") })
		end)
	end
end

function Window:_registerSearch(kind, name, subtitle, tab)
	table.insert(self.searchIndex, {
		kind = kind,
		name = tostring(name or ""),
		subtitle = tostring(subtitle or ""),
		tab = tab,
	})
end

function Window:_showSearchResults(query)
	query = string.lower(tostring(query or ""))
	Util.clearChildren(self._searchList, true)
	local hits = {}
	for _, tab in self.tabsById do
		if not tab.destroyed then
			local hay = string.lower(tab.Name .. " " .. tab.Nav.Title)
			if string.find(hay, query, 1, true) then
				table.insert(hits, {
					title = tab.Name,
					sub = "Tab • " .. tab.Nav.Title,
					icon = tab.IconKey,
					tab = tab,
				})
			end
		end
	end
	for _, entry in self.searchIndex do
		if entry.tab and not entry.tab.destroyed then
			if string.find(string.lower(entry.name), query, 1, true) then
				table.insert(hits, {
					title = entry.name,
					sub = entry.kind .. " • " .. entry.tab.Name,
					icon = "layers",
					tab = entry.tab,
				})
			end
		end
	end
	if #hits == 0 then
		label({
			Size = UDim2.new(1, 0, 0, 48),
			Text = 'No matches for "' .. query .. '"',
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 54,
		}, self._searchList)
	else
		for i = 1, math.min(#hits, 14) do
			local h = hits[i]
			local row = create("TextButton", {
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = C.card,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 54,
			}, self._searchList)
			corner(row, 9)
			Icons.create(row, h.icon or "dot", 14, C.accentLight, UDim2.new(0, 16, 0.5, 0), 55)
			label({
				Position = UDim2.fromOffset(32, 6),
				Size = UDim2.new(1, -40, 0, 14),
				Text = h.title,
				TextSize = 11,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 55,
			}, row)
			label({
				Position = UDim2.fromOffset(32, 20),
				Size = UDim2.new(1, -40, 0, 12),
				Text = h.sub,
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 55,
			}, row)
			row.MouseEnter:Connect(function()
				tween(row, T.Fast, { BackgroundColor3 = C.cardHover })
			end)
			row.MouseLeave:Connect(function()
				tween(row, T.Fast, { BackgroundColor3 = C.card })
			end)
			row.MouseButton1Click:Connect(function()
				self:_closePopovers()
				self.SearchBox.Text = ""
				h.tab:Select()
			end)
		end
	end
	self.activePopover = "search"
	self._popoverBackdrop.Visible = true
	self._popovers.search.Visible = true
end

function Window:SetSidebarOpen(open, instant)
	open = open == true
	if self.sidebarOpen == open then
		return
	end
	self.sidebarOpen = open
	local shell = self.Shell
	local info = not instant and (T.Smooth or T.Slow) or nil
	local targetX = open and shell.TotalWidth or shell.CollapsedWidth
	local sbH = -(shell.OuterPad * 2)
	if open then
		shell.SidebarHolder.Visible = true
		if not instant then
			shell.SidebarHolder.Size = UDim2.new(0, 0, 1, sbH)
		end
		tween(shell.SidebarHolder, info, {
			Size = UDim2.new(0, shell.SidebarWidth, 1, sbH),
		})
	else
		if instant then
			shell.SidebarHolder.Size = UDim2.new(0, 0, 1, sbH)
			shell.SidebarHolder.Visible = false
		else
			local t = tween(shell.SidebarHolder, info, {
				Size = UDim2.new(0, 0, 1, sbH),
			})
			if t then
				t.Completed:Once(function(state)
					if state == Enum.PlaybackState.Completed and not self.sidebarOpen and shell.SidebarHolder.Parent then
						shell.SidebarHolder.Visible = false
					end
				end)
			end
		end
	end
	tween(self.ContentFrame, info, {
		Position = UDim2.fromOffset(targetX, shell.OuterPad),
		Size = UDim2.new(1, -(targetX + shell.OuterPad), 1, -(shell.OuterPad * 2)),
	})
	task.defer(function()
		self.Hover:Refresh()
	end)
end

function Window:ToggleSidebar()
	self:SetSidebarOpen(not self.sidebarOpen)
end

function Window:_updateBreadcrumb()
	local nav = self.activeNav
	local tab = nav and nav.activeTab
	local root = string.format('<font color="#%s">%s</font>', C.text:ToHex(), Util.escape(self.Greeting))
	if tab and not tab.HideBreadcrumb then
		self.Breadcrumb.Text = string.format(
			'%s  <font color="#%s" size="13">/</font>  <font color="#%s" size="13">%s</font>',
			root,
			C.muted:ToHex(),
			C.secondary:ToHex(),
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
		setShown(nav.Sidebar, true, 0, -10)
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
		setShown(target.Page, true, 12, 0)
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
		Subtitle = cfg.Subtitle,
		groups = {},
		activeTab = nil,
		hovered = false,
	}, Nav)

	local navHost = cfg.Bottom and self.BottomNavList or self.NavList
	local btnState = TabsBar.createNavButton(navHost, {
		Id = id,
		Title = nav.Title,
		Icon = cfg.Icon or "dot",
		Badge = cfg.Badge,
		BadgeColor = cfg.BadgeColor,
	}, #self.navs + 1, self.Hover, self.maid, function()
		return self.activeNav == nav
	end, function()
		self:_activate(nav)
	end, self.Shell)

	nav._btnState = btnState
	nav.Wrapper = btnState.Wrapper
	nav.Button = btnState.Button
	nav.Icon = btnState.Icon
	nav.BadgeFrame = btnState.BadgeFrame
	nav.BadgeLabel = btnState.BadgeLabel

	nav.Sidebar = createFadeGroup(self.SidebarHolder, id)
	nav.Scroller, nav.TitleLabel = TabsBar.createSidebarPanel(nav.Sidebar, nav.Title, self.Hover, self.maid, nav.Subtitle)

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

function Window:SetSoundsEnabled(enabled)
	Util.Sound.setEnabled(enabled)
end

function Window:IsSoundsEnabled()
	return Util.Sound.Enabled
end

function Window:SetSoundVolume(volume)
	Util.Sound.setVolume(volume)
end

function Window:GetSoundVolume()
	return Util.Sound.Volume
end

function Window:SetSoundPreset(preset)
	Util.Sound.setPreset(preset)
end

function Window:SetSounds(overrides)
	Util.Sound.setOverrides(overrides)
end

function Window:PlaySound(name, pitchScale)
	Util.playSound(name, pitchScale)
end

function Window:SetNotifyPosition(position)
	local pos = tostring(position or "BottomRight")
	self._notifyPosition = pos
	local isLeft = pos == "TopLeft" or pos == "BottomLeft"
	local isTop = pos == "TopLeft" or pos == "TopRight"
	self.NotifyHolder.AnchorPoint = Vector2.new(isLeft and 0 or 1, isTop and 0 or 1)
	self.NotifyHolder.Position = UDim2.new(isLeft and 0 or 1, isLeft and 12 or -12, isTop and 0 or 1, isTop and 12 or -12)
	if self._notifyLayout then
		self._notifyLayout.HorizontalAlignment = isLeft and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right
		self._notifyLayout.VerticalAlignment = isTop and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
	end
end

function Window:Notify(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	self.notifyCounter += 1
	local duration = cfg.Duration ~= nil and cfg.Duration or 4
	local kind = string.lower(tostring(cfg.Type or "info"))

	-- Resolve matching obsidian-glass tone, icon, tile fill, pill tag & sound
	local fg, bg, deepCol, defaultIcon, defaultTag, soundName, isAurora =
		C.accentLight, C.accentPillBg, C.accentDeep, "sparkle", "Info", "notify", false
	if kind == "success" then
		fg, bg, deepCol, defaultIcon, defaultTag, soundName =
			C.green, C.greenPillBg, Color3.fromHex("#197B48"), "checkcircle", "Success", "success"
	elseif kind == "warning" then
		fg, bg, deepCol, defaultIcon, defaultTag, soundName =
			C.yellow, C.yellowPillBg, Color3.fromHex("#9E741B"), "alert", "Warning", "warning"
	elseif kind == "error" or kind == "danger" then
		fg, bg, deepCol, defaultIcon, defaultTag, soundName =
			C.red, C.redPillBg, Color3.fromHex("#99262B"), "close", "Error", "error"
	elseif kind == "aurora" or kind == "featured" then
		fg, bg, deepCol, defaultIcon, defaultTag, soundName, isAurora =
			Color3.fromHex("#F09CD8"), Color3.fromHex("#251624"), C.accent, "star", "Featured", "success", true
	end

	if not cfg.Silent then
		Util.playSound(soundName)
	end

	local iconKey = cfg.Icon or defaultIcon
	local tagText = cfg.Tag or defaultTag
	local clockStr = Util.formatClock()

	-- Save in notification history log
	table.insert(self.notifHistory, {
		title = cfg.Title or "Notification",
		content = cfg.Content or "",
		color = fg,
		bg = bg,
		icon = iconKey,
		tag = tagText,
		time = clockStr,
	})
	if #self.notifHistory > 25 then
		table.remove(self.notifHistory, 1)
	end
	if self.activePopover ~= "notif" then
		self.unreadNotifs += 1
		self._bellDot.Visible = true
		if self._bellIcon and self._bellIcon.holder then
			Util.wiggle(self._bellIcon.holder, 14)
		end
	else
		self:_rebuildNotifPopover()
	end

	-- Keep at most 4 simultaneous visible toasts so stack stays clean
	self._activeToasts = self._activeToasts or {}
	while #self._activeToasts >= 4 do
		local oldest = table.remove(self._activeToasts, 1)
		if oldest and oldest.Close then
			oldest:Close()
		end
	end

	local isLeft = self._notifyPosition == "TopLeft" or self._notifyPosition == "BottomLeft"
	local slideStart = isLeft and -28 or 28

	-- Compact 244px obsidian-glass toast wrapper
	local wrapper = create("Frame", {
		Name = "Toast",
		LayoutOrder = self.notifyCounter,
		Size = UDim2.fromOffset(244, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, self.NotifyHolder)

	local card = create("CanvasGroup", {
		Name = "Card",
		Position = UDim2.fromOffset(slideStart, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#0E0E0E"),
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, wrapper)
	corner(card, 11)
	local cardStroke = stroke(card, isAurora and Color3.fromHex("#4A2A48") or Color3.fromHex("#282828"), 1)

	-- Seamless vertical top atmospheric tint matching bento cards
	local wash = create("Frame", {
		Name = "ToneWash",
		Size = UDim2.fromScale(1, 0.85),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, card)
	corner(wash, 11)
	if isAurora then
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#E8A7C8")),
				ColorSequenceKeypoint.new(0.45, Color3.fromHex("#A845A8")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0E0E0E")),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.78),
				NumberSequenceKeypoint.new(0.50, 0.92),
				NumberSequenceKeypoint.new(0.88, 0.99),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, wash)
	else
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, fg),
				ColorSequenceKeypoint.new(0.65, fg),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0E0E0E")),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.86),
				NumberSequenceKeypoint.new(0.50, 0.95),
				NumberSequenceKeypoint.new(0.88, 0.99),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, wash)
	end

	Util.topHighlight(card, 0.64, 5)

	-- Compact 24x24 tinted glass leading icon tile
	local icTile = create("Frame", {
		Name = "IconTile",
		Position = UDim2.fromOffset(9, 9),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)
	corner(icTile, 7)
	stroke(icTile, fg, 1, 0.45)
	Icons.create(icTile, iconKey, 11, fg, UDim2.fromScale(0.5, 0.5), 4)

	-- Tiny top-right close button (x)
	local closeBtn = create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -7, 0, 7),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = Color3.fromHex("#1C1C1C"),
		BackgroundTransparency = 0.55,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 7,
	}, card)
	corner(closeBtn, R.Pill)
	local closeIcon = Icons.create(closeBtn, "close", 7, Color3.fromHex("#7D7D7D"), UDim2.fromScale(0.5, 0.5), 8)

	-- Slim status tag pill beside close button
	local tagW = math.clamp(#tostring(tagText) * 4.6 + 15, 34, 58)
	local tagPill = create("Frame", {
		Name = "Tag",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -28, 0, 9),
		Size = UDim2.fromOffset(tagW, 13),
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)
	corner(tagPill, R.Pill)
	stroke(tagPill, fg, 0.9, 0.60)
	local tagDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(3, 3),
		BackgroundColor3 = fg,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, tagPill)
	corner(tagDot, R.Pill)
	label({
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.new(1, -11, 1, 0),
		Text = tostring(tagText),
		TextSize = 7,
		Font = F.Medium,
		TextColor3 = fg,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, tagPill)

	local hasAction = cfg.ActionText ~= nil and cfg.ActionText ~= ""
	local hasContent = cfg.Content ~= nil and cfg.Content ~= ""
	local bottomPad = duration > 0 and 11 or 8

	local body = create("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, 0, 0, hasContent and 0 or 41),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, card)
	padding(body, 8, 9, bottomPad, 40)
	Util.list(body, 2)

	label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, -(tagW + 24), 0, 14),
		Text = cfg.Title or "Notification",
		TextSize = 10,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, body)

	if hasContent then
		label({
			Name = "Content",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(cfg.Content),
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = Color3.fromHex("#929292"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 4,
		}, body)
	end

	local closed = false
	local toast = {}

	function toast:Close()
		if closed then
			return
		end
		closed = true
		local list = self._list
		local idx = list and table.find(list, toast)
		if idx then
			table.remove(list, idx)
		end
		local t = tween(card, T.Fast, {
			Position = UDim2.fromOffset(slideStart, 0),
			GroupTransparency = 1,
		})
		if t then
			t.Completed:Once(function()
				if wrapper.Parent then
					wrapper:Destroy()
				end
			end)
		elseif wrapper.Parent then
			wrapper:Destroy()
		end
	end
	toast._list = self._activeToasts
	table.insert(self._activeToasts, toast)

	if hasAction then
		local actRow = create("Frame", {
			Name = "ActionRow",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 21),
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, body)
		padding(actRow, 3, 0, 0, 0)
		local actStr = tostring(cfg.ActionText)
		local aw = math.clamp(#actStr * 5.8 + 18, 46, 98)
		local actBtn = create("TextButton", {
			Name = "ActionBtn",
			Size = UDim2.fromOffset(aw, 17),
			BackgroundColor3 = C.pureWhite,
			AutoButtonColor = false,
			Text = actStr,
			TextSize = 8,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#090909"),
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, actRow)
		corner(actBtn, R.Pill)
		actBtn.MouseEnter:Connect(function()
			tween(actBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#E4E4E4") })
		end)
		actBtn.MouseLeave:Connect(function()
			tween(actBtn, T.Fast, { BackgroundColor3 = C.pureWhite })
		end)
		actBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			Util.pop(actBtn, 0.92)
			if type(cfg.OnAction) == "function" then
				task.spawn(cfg.OnAction)
			end
			toast:Close()
		end)
		label({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 1),
			Size = UDim2.fromOffset(42, 12),
			Text = clockStr,
			TextSize = 8,
			Font = F.Mono,
			TextColor3 = Color3.fromHex("#646464"),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 4,
		}, actRow)
	end

	-- Slim inset 2px pill countdown bar
	local barTrack = create("Frame", {
		Name = "ProgressTrack",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -4),
		Size = UDim2.new(1, -18, 0, 2),
		BackgroundColor3 = Color3.fromHex("#1E1E1E"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = duration > 0,
		ZIndex = 4,
	}, card)
	corner(barTrack, R.Pill)

	local bar = create("Frame", {
		Name = "Progress",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, barTrack)
	corner(bar, R.Pill)
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, deepCol),
			ColorSequenceKeypoint.new(1, fg),
		}),
	}, bar)

	-- Hover & click bindings
	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
	}, card)
	hit.MouseEnter:Connect(function()
		tween(card, T.Fast, { BackgroundColor3 = Color3.fromHex("#131313") })
		tween(cardStroke, T.Fast, { Color = fg, Transparency = 0.42 })
	end)
	hit.MouseLeave:Connect(function()
		tween(card, T.Fast, { BackgroundColor3 = Color3.fromHex("#0E0E0E") })
		tween(cardStroke, T.Fast, { Color = isAurora and Color3.fromHex("#4A2A48") or Color3.fromHex("#282828"), Transparency = 0 })
	end)
	hit.MouseButton1Click:Connect(function()
		Util.playSound("close")
		toast:Close()
	end)

	closeBtn.MouseEnter:Connect(function()
		tween(closeBtn, T.Fast, { BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#2A2A2A") })
		closeIcon.setColor(C.pureWhite, T.Fast)
	end)
	closeBtn.MouseLeave:Connect(function()
		tween(closeBtn, T.Fast, { BackgroundTransparency = 0.55, BackgroundColor3 = Color3.fromHex("#1C1C1C") })
		closeIcon.setColor(Color3.fromHex("#7D7D7D"), T.Fast)
	end)
	closeBtn.MouseButton1Click:Connect(function()
		Util.playSound("close")
		toast:Close()
	end)

	-- Smooth obsidian slide + fade-in entrance
	tween(card, T.Smooth or T.Slow, {
		Position = UDim2.fromOffset(0, 0),
		GroupTransparency = 0,
	})
	Util.pop(icTile, 1.14)

	if duration > 0 then
		tween(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
		task.delay(duration, function()
			toast:Close()
		end)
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

function Window:SetVisible(visible, instant)
	visible = visible == true
	self._visible = visible
	if visible then
		self.Gui.Enabled = true
		local target = self._baseScale or 1
		if instant then
			self.UIScale.Scale = target
		else
			self.UIScale.Scale = target * 0.93
			tween(self.UIScale, T.Spring or T.Smooth, { Scale = target })
		end
		task.defer(function()
			self.Hover:Refresh()
		end)
	else
		self:_closePopovers()
		if instant then
			self.Gui.Enabled = false
		else
			local t = tween(self.UIScale, T.Fast, { Scale = (self._baseScale or 1) * 0.93 })
			if t then
				t.Completed:Once(function(state)
					if state == Enum.PlaybackState.Completed and not self._visible and self.Gui.Parent then
						self.Gui.Enabled = false
					end
				end)
			else
				self.Gui.Enabled = false
			end
		end
	end
end

function Window:Toggle()
	self:SetVisible(not self._visible)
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
	local str = value ~= nil and tostring(value) or ""
	self.BadgeFrame.Visible = value ~= nil
	self.BadgeLabel.Text = str
	if value ~= nil then
		self.BadgeFrame.Size = UDim2.fromOffset(math.clamp(#str * 6 + 12, 18, 30), 17)
		Util.pop(self.BadgeFrame, 1.24)
	end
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
	window.tabCounter += 1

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
		HideBreadcrumb = cfg.HideBreadcrumb == true,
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
	tab.Scroller = createScroller(tab.Page, { 2, 4, 14, 0 })
	Util.list(tab.Scroller, 12)

	local header = create("Frame", {
		Name = "Header",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = cfg.HideHeader ~= true,
	}, tab.Scroller)
	padding(header, 2, 4, 4, 2)
	Util.list(header, 3)
	local titleRow = create("Frame", {
		Name = "TitleRow",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
	}, header)
	local headerBadgeW = 0
	if cfg.Badge and cfg.Badge ~= "" then
		local bStr = tostring(cfg.Badge)
		headerBadgeW = math.clamp(#bStr * 6.5 + 28, 60, 118)
		local bfg, bbg, bbr, bdot = C.textSoft, Color3.fromHex("#181818"), Color3.fromHex("#303030"), C.accentLight
		local bStrokeT = 0.15
		if cfg.BadgeTone == "green" or cfg.BadgeTone == "success" then
			bfg, bbg, bbr, bdot, bStrokeT = C.green, C.greenPillBg, C.green, C.green, 0.65
		elseif cfg.BadgeTone == "violet" or cfg.BadgeTone == "accent" then
			bfg, bbg, bbr, bdot, bStrokeT = C.accentLight, C.accentPillBg, C.accentLight, C.accentLight, 0.65
		elseif cfg.BadgeTone == "yellow" or cfg.BadgeTone == "warning" then
			bfg, bbg, bbr, bdot, bStrokeT = C.yellow, C.yellowPillBg, C.yellow, C.yellow, 0.65
		elseif cfg.BadgeTone == "blue" then
			bfg, bbg, bbr, bdot, bStrokeT = C.blue, C.bluePillBg, C.blue, C.blue, 0.65
		end
		local hPill = create("Frame", {
			Name = "HeaderBadge",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(headerBadgeW, 24),
			BackgroundColor3 = bbg,
			BorderSizePixel = 0,
		}, titleRow)
		corner(hPill, R.Pill)
		stroke(hPill, bbr, 1, bStrokeT)
		local hDot = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = bdot,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, hPill)
		corner(hDot, R.Pill)
		if cfg.BadgeTone == "green" or cfg.BadgePulse then
			Util.pulseDot(hDot, tab.maid, 2.1)
		end
		label({
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -24, 1, 0),
			Text = bStr,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = bfg,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, hPill)
	end
	tab.PageTitle = label({
		Name = "Title",
		Size = UDim2.new(1, headerBadgeW > 0 and -(headerBadgeW + 12) or 0, 1, 0),
		Text = cfg.Title or tab.Name,
		TextSize = 21,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, titleRow)
	tab.PageDescription = label({
		Name = "Description",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Description or "",
		TextSize = 12,
		Font = F.Regular,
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
	local changed = self.Count ~= count
	self.Count = count
	self.RowCount.Text = count ~= nil and tostring(count) or ""
	self:_applyState(true)
	if changed and count ~= nil and self._rowObj and self._rowObj.bumpCount then
		self._rowObj.bumpCount()
	end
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

-- General-purpose modern dashboard widgets on Tab
function Tab:AddBentoRow(cfg)
	return Widgets.BentoRow(self, cfg)
end

function Tab:AddHeroMetricCard(cfg)
	return Widgets.HeroMetricCard(self, cfg)
end

function Tab:AddTabbedTable(cfg)
	return Widgets.TabbedTable(self, cfg)
end

function Tab:AddCashflowCard(cfg)
	return Widgets.CashflowCard(self, cfg)
end

function Tab:AddAreaChartCard(cfg)
	return Widgets.AreaChartCard(self, cfg)
end

function Tab:AddSegmentedDonutCard(cfg)
	return Widgets.SegmentedDonutCard(self, cfg)
end

function Tab:AddSpotlightCard(cfg)
	return Widgets.SpotlightCard(self, cfg)
end

function Tab:AddTileDeckCard(cfg)
	return Widgets.TileDeckCard(self, cfg)
end

function Tab:AddBannerCard(cfg)
	return Widgets.BannerCard(self, cfg)
end

function Tab:AddStatRow(cards, height)
	return Widgets.StatRow(self, cards, height)
end

function Tab:AddChartRow(cards, height)
	return Widgets.ChartRow(self, cards, height)
end

function Tab:AddQuickActions(cfg)
	return Widgets.QuickActions(self, cfg)
end

function Tab:AddTable(cfg)
	return Widgets.Table(self, cfg)
end

function Tab:AddDashboardGrid(cfg)
	return Widgets.DashboardGrid(self, cfg)
end

function Tab:AddCardStrip(cfg)
	return Widgets.CardStrip(self, cfg)
end

function Tab:AddCardGrid(cfg)
	return Widgets.CardGrid(self, cfg)
end

function Tab:AddSection(cfg, parentOverride, propsOverride)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	local targetParent = parentOverride or self.Scroller
	if not parentOverride then
		self.sectionCounter += 1
	end

	local cardProps = {
		Name = "Section",
		LayoutOrder = parentOverride and 0 or self.sectionCounter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		ClipsDescendants = true,
	}
	if propsOverride then
		for k, v in propsOverride do
			cardProps[k] = v
		end
	end

	local card = Util.card(targetParent, cardProps, R.Card, C.pureWhite, cfg.Glow)
	-- Deep recessed smoked-obsidian tray so elevated control cards float with crisp depth
	create("UIGradient", {
		Name = "TrayGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#0C0C10")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#09090C")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060608")),
		}),
	}, card)
	local secStroke = card:FindFirstChildOfClass("UIStroke")
	if secStroke then
		secStroke.Color = C.pureWhite
		secStroke.Transparency = 0.22
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#343640")),
				ColorSequenceKeypoint.new(0.35, Color3.fromHex("#1E1F26")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#15161B")),
			}),
		}, secStroke)
	end
	if not cfg.Glow then
		Util.topHighlight(card, 0.72, 6)
	end

	-- Keep content in its own ZIndex=2 container so AmbientGlow stays flush edge-to-edge
	local fillHeight = propsOverride ~= nil and propsOverride.AutomaticSize == Enum.AutomaticSize.None
	local inner = create("Frame", {
		Name = "Inner",
		Size = fillHeight and UDim2.fromScale(1, 1) or UDim2.new(1, 0, 0, 0),
		AutomaticSize = fillHeight and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, card)
	Util.list(inner, 0)

	local section = setmetatable({
		Window = self.Window,
		Tab = self,
		Region = self.Scroller,
		Card = card,
		counter = 0,
		collapsed = cfg.Collapsed == true,
		maid = Util.Maid.new(),
	}, Section)

	local hdrDivider, collapseArrow
	if cfg.Title then
		local subText = cfg.Subtitle or cfg.Description
		local hasSub = subText ~= nil and subText ~= ""
		local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
		local collapsible = cfg.Collapsible == true
		local hdrH = hasSub and 56 or 46

		local hdr = create("Frame", {
			Name = "Header",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, hdrH),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, inner)
		-- Real-Roblox rx=0-safe rounded header band (concentric top corners + bottom filler)
		local isVibrantGlow = cfg.Glow == "aurora" or cfg.Glow == "violet" or cfg.Glow == "emerald" or cfg.Glow == "blue"
		local hdrBg = create("Frame", {
			Name = "HeaderBg",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = isVibrantGlow and 0.55 or 0,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, hdr)
		corner(hdrBg, R.Card)
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#15161B")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0E12")),
			}),
		}, hdrBg)
		local hdrSquare = create("Frame", {
			Name = "HeaderFlatBot",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, R.Card),
			BackgroundColor3 = Color3.fromHex("#0D0E12"),
			BackgroundTransparency = isVibrantGlow and 0.55 or 0,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, hdr)
		local hdrContent = create("Frame", {
			Name = "HeaderContent",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, hdr)
		padding(hdrContent, 0, 16, 0, 16)

		local textX = 0
		if hasIcon then
			local iconBox = create("Frame", {
				Name = "IconTile",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(30, 30),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 4,
			}, hdrContent)
			corner(iconBox, 9)
			create("UIGradient", {
				Rotation = 135,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#252730")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#14151B")),
				}),
			}, iconBox)
			stroke(iconBox, Color3.fromHex("#383A47"), 1, 0.16)
			Icons.create(iconBox, cfg.Icon, 13, C.text, UDim2.fromScale(0.5, 0.5), 5)
			textX = 40
		end

		local rightReserve = (cfg.Badge and 104 or 0) + (collapsible and 28 or 0)
		local title = label({
			Name = "Title",
			Position = UDim2.new(0, textX, 0, hasSub and 11 or 0),
			Size = UDim2.new(1, -(textX + rightReserve), hasSub and 0 or 1, hasSub and 18 or 0),
			Text = cfg.Title,
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
		}, hdrContent)
		section.TitleLabel = title

		if hasSub then
			label({
				Name = "Subtitle",
				Position = UDim2.new(0, textX, 0, 30),
				Size = UDim2.new(1, -(textX + rightReserve), 0, 14),
				Text = tostring(subText),
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = Color3.fromHex("#828593"),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 4,
			}, hdrContent)
		end

		if cfg.Badge and cfg.Badge ~= "" then
			local toneFg = C.textSoft
			local toneBg = Color3.fromHex("#1B1B1B")
			local toneStroke = Color3.fromHex("#303030")
			local dotColor = C.accentLight
			local strokeTrans = 0.15
			if cfg.BadgeTone == "green" or cfg.BadgeTone == "success" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.green, C.greenPillBg, C.green, C.green, 0.65
			elseif cfg.BadgeTone == "yellow" or cfg.BadgeTone == "warning" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.yellow, C.yellowPillBg, C.yellow, C.yellow, 0.65
			elseif cfg.BadgeTone == "red" or cfg.BadgeTone == "error" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.red, C.redPillBg, C.red, C.red, 0.65
			elseif cfg.BadgeTone == "violet" or cfg.BadgeTone == "accent" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.accentLight, C.accentPillBg, C.accentLight, C.accentLight, 0.65
			elseif cfg.BadgeTone == "blue" then
				toneFg, toneBg, toneStroke, dotColor, strokeTrans = C.blue, C.bluePillBg, C.blue, C.blue, 0.65
			end
			local bStr = tostring(cfg.Badge)
			local bw = math.clamp(#bStr * 6.4 + 28, 56, 100)
			local pill = create("Frame", {
				Name = "Badge",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, collapsible and -28 or 0, 0.5, 0),
				Size = UDim2.fromOffset(bw, 22),
				BackgroundColor3 = toneBg,
				BorderSizePixel = 0,
				ZIndex = 4,
			}, hdrContent)
			corner(pill, R.Pill)
			stroke(pill, toneStroke, 1, strokeTrans)
			local dot = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 9, 0.5, 0),
				Size = UDim2.fromOffset(4, 4),
				BackgroundColor3 = dotColor,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, pill)
			corner(dot, R.Pill)
			if cfg.BadgePulse == true or (cfg.BadgePulse ~= false and (cfg.BadgeTone == "green" or cfg.BadgeTone == "success")) then
				Util.pulseDot(dot, section.maid, 2.2)
			end
			label({
				Position = UDim2.fromOffset(16, 0),
				Size = UDim2.new(1, -22, 1, 0),
				Text = bStr,
				TextSize = 9,
				Font = F.Medium,
				TextColor3 = toneFg,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
			}, pill)
		end

		if collapsible then
			collapseArrow = Icons.create(hdrContent, "chevdown", 12, C.secondary, UDim2.new(1, -8, 0.5, 0), 5)
			collapseArrow.holder.Rotation = section.collapsed and -90 or 0
			local hBtn = create("TextButton", {
				Name = "CollapseHit",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 6,
			}, hdr)
			hBtn.MouseButton1Click:Connect(function()
				Util.playSound("click")
				section:SetCollapsed(not section.collapsed)
			end)
		end

		hdrDivider = create("Frame", {
			Name = "HeaderDivider",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			Visible = not section.collapsed,
			ZIndex = 3,
		}, inner)
		create("UIGradient", {
			Color = ColorSequence.new(Color3.fromHex("#2E303B")),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.18),
				NumberSequenceKeypoint.new(0.88, 0.18),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, hdrDivider)

		-- Hide HeaderFlatBot when section is collapsed so bottom corners stay round!
		section._hdrSquare = hdrSquare
		hdrSquare.Visible = not section.collapsed

		self.Window:_registerSearch("Section", cfg.Title, self.Name, self)
	end

	section.Body = create("Frame", {
		Name = "Body",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = not section.collapsed,
		ZIndex = 3,
	}, inner)
	padding(section.Body, 12, 13, 13, 13)
	Util.list(section.Body, 8)

	function section:SetCollapsed(collapsed)
		self.collapsed = collapsed == true
		self.Body.Visible = not self.collapsed
		if self._hdrSquare then
			self._hdrSquare.Visible = not self.collapsed
		end
		if hdrDivider then
			hdrDivider.Visible = not self.collapsed
		end
		if collapseArrow then
			tween(collapseArrow.holder, T.Spring or T.Slow, { Rotation = self.collapsed and -90 or 0 })
		end
		task.defer(function()
			self.Window.Hover:Refresh()
		end)
	end

	self.maid:Give(section)
	return section
end

function Section:AddDivider(text)
	return Elements.Divider(self, text)
end

function Section:AddButton(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Button", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Button(self, cfg)
end

function Section:AddToggle(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Toggle", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Toggle(self, cfg)
end

function Section:AddLabel(cfg)
	return Elements.Label(self, cfg)
end

function Section:AddParagraph(cfg)
	return Elements.Paragraph(self, cfg)
end

function Section:AddSlider(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Slider", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Slider(self, cfg)
end

function Section:AddDropdown(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Dropdown", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Dropdown(self, cfg)
end

function Section:AddInput(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Input", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Input(self, cfg)
end

function Section:AddKeybind(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Keybind", cfg.Name, self.Tab.Name, self.Tab)
	end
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
