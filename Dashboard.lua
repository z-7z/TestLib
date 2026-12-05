local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)
local Charts = require(script.Parent.Charts)
local Highlighter = require(script.Parent.Highlighter)
local Templates = require(script.Parent.Templates)
local Storage = require(script.Parent.Storage)
local Editor = require(script.Parent.Editor)

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween
local S = Theme.Sizes

local create, corner, stroke, padding, list, hlist, label, tween =
	Util.create, Util.corner, Util.stroke, Util.padding, Util.list, Util.hlist, Util.label, Util.tween

local Dashboard = {}
Dashboard.__index = Dashboard

local STATUS_STYLES = {
	Active = { bg = C.greenTint, fg = C.green },
	Completed = { bg = C.greenTint, fg = C.green },
	["In Progress"] = { bg = C.blueTint, fg = C.blue },
	Draft = { bg = C.yellowTint, fg = C.yellow },
	Archived = { bg = C.redTint, fg = C.red },
}

local AVATAR_STYLES = {
	blue = { bg = C.blueTint, fg = C.blue },
	green = { bg = C.greenTint, fg = C.green },
	yellow = { bg = C.yellowTint, fg = C.yellow },
	red = { bg = C.redTint, fg = C.red },
}

local NAV_PRIMARY = {
	{ Id = "dashboard", Title = "Dashboard", Icon = "grid" },
	{ Id = "library", Title = "Script Library", Icon = "code" },
	{ Id = "projects", Title = "Projects", Icon = "folder" },
	{ Id = "templates", Title = "Templates", Icon = "template" },
	{ Id = "analytics", Title = "Analytics", Icon = "analytics" },
}

local NAV_BOTTOM = {
	{ Id = "settings", Title = "Settings", Icon = "settings" },
	{ Id = "support", Title = "Support", Icon = "headset" },
}

local function makeIconChip(parent, iconKey, size, iconSize, color, pos)
	local chip = create("Frame", {
		Name = "Chip_" .. iconKey,
		Position = pos or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(size or 24, size or 24),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, parent)
	corner(chip, 999)
	stroke(chip, C.border, 1, 0)
	Icons.create(chip, iconKey, iconSize or 12, color or C.textSoft, UDim2.fromScale(0.5, 0.5), 3)
	return chip
end

local function makePill(parent, cfg)
	local btn = create("TextButton", {
		Name = cfg.Name or "Pill",
		LayoutOrder = cfg.Order or 1,
		Position = cfg.Position or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(cfg.Width or 100, cfg.Height or 30),
		BackgroundColor3 = cfg.Bg or C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = cfg.ZIndex or 3,
	}, parent)
	corner(btn, cfg.Radius or 15)
	local bStroke = stroke(btn, cfg.Border or C.border, 1, 0)

	local lbl
	if cfg.Text then
		lbl = label({
			Name = "Text",
			Position = UDim2.fromOffset(cfg.LeftPad or 12, 0),
			Size = UDim2.new(1, -((cfg.LeftPad or 12) + (cfg.RightPad or 12)), 1, 0),
			Text = cfg.Text,
			TextSize = cfg.TextSize or 11,
			Font = cfg.Font or F.Medium,
			TextColor3 = cfg.TextColor or C.text,
			TextXAlignment = cfg.Align or Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = (cfg.ZIndex or 3) + 1,
		}, btn)
	end

	local iconRight
	if cfg.RightIcon then
		iconRight = Icons.create(
			btn,
			cfg.RightIcon,
			cfg.RightIconSize or 11,
			cfg.RightIconColor or C.textSoft,
			UDim2.new(1, -(cfg.RightIconOffset or 14), 0.5, 0),
			(cfg.ZIndex or 3) + 1
		)
	end

	local iconCenter
	if cfg.CenterIcon then
		iconCenter = Icons.create(
			btn,
			cfg.CenterIcon,
			cfg.CenterIconSize or 12,
			cfg.CenterIconColor or C.secondary,
			UDim2.fromScale(0.5, 0.5),
			(cfg.ZIndex or 3) + 1
		)
	end

	btn.MouseEnter:Connect(function()
		tween(btn, T.Fast, { BackgroundColor3 = cfg.HoverBg or C.cardHover })
		if cfg.HoverBorder then
			tween(bStroke, T.Fast, { Color = cfg.HoverBorder })
		end
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, T.Fast, { BackgroundColor3 = cfg.Bg or C.cardSecondary })
		if cfg.HoverBorder then
			tween(bStroke, T.Fast, { Color = cfg.Border or C.border })
		end
	end)
	if cfg.OnClick then
		btn.MouseButton1Click:Connect(cfg.OnClick)
	end

	return { Button = btn, Label = lbl, Stroke = bStroke, RightIcon = iconRight, CenterIcon = iconCenter }
end

local function makeFileBadge(parent, isFolder, filename, pos)
	local holder = create("Frame", {
		Name = "FileBadge",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = pos or UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(30, 36),
		BackgroundColor3 = isFolder and Color3.fromHex("#232323") or Color3.fromHex("#EDEDED"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, parent)
	corner(holder, 6)

	if isFolder then
		stroke(holder, C.borderFocus, 1, 0)
		local tab = create("Frame", {
			Position = UDim2.fromOffset(3, -3),
			Size = UDim2.fromOffset(12, 5),
			BackgroundColor3 = C.secondary,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, holder)
		corner(tab, 2)
		Icons.create(holder, "folder", 15, C.yellow, UDim2.fromScale(0.5, 0.54), 4)
	else
		local _, _, accentColor = Util.fileKind(filename)
		local cap = create("Frame", {
			Name = "Cap",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 8),
			BackgroundColor3 = accentColor,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, holder)
		corner(cap, 4)
		create("Frame", {
			Position = UDim2.fromOffset(0, 5),
			Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = accentColor,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, holder)
		local strip = create("Frame", {
			Position = UDim2.fromOffset(4, 13),
			Size = UDim2.new(1, -8, 0, 17),
			BackgroundColor3 = Color3.fromHex("#1A1A1A"),
			BorderSizePixel = 0,
			ZIndex = 4,
		}, holder)
		corner(strip, 3)
		create("Frame", {
			Position = UDim2.fromOffset(3, 4),
			Size = UDim2.new(0.7, 0, 0, 2),
			BackgroundColor3 = accentColor,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, strip)
		create("Frame", {
			Position = UDim2.fromOffset(3, 8),
			Size = UDim2.new(0.55, 0, 0, 2),
			BackgroundColor3 = C.textSoft,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, strip)
		create("Frame", {
			Position = UDim2.fromOffset(3, 12),
			Size = UDim2.new(0.62, 0, 0, 2),
			BackgroundColor3 = C.secondary,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, strip)
	end

	return holder
end

function Dashboard.new(config)
	config = config or {}
	local self = setmetatable({}, Dashboard)
	self.Title = config.Title or "Lunor Hub"
	self.Greeting = config.Greeting or "Welcome Back, Developer"
	self.Size = config.Size or Vector2.new(S.WindowWidth, S.WindowHeight)
	self.maid = Util.Maid.new()
	self.Store = Storage.new({
		Storage = config.Storage,
		Plugin = config.Plugin,
	})
	self.maid:Give(self.Store)

	self.NavChanged = Util.Signal.new()
	self.maid:Give(self.NavChanged)

	self.activePage = "dashboard"
	self.pages = {}
	self.navButtons = {}
	self.notifications = {}
	self.unreadCount = 0
	self.notifyCounter = 0
	self.workspaceFilter = ""
	self.templateCategory = "All"
	self.selectedTemplateId = Templates.List[1] and Templates.List[1].Id or nil
	self._openPopover = nil
	self._toggleKey = config.ToggleKey or Enum.KeyCode[self.Store:GetSettings().ToggleKey] or Enum.KeyCode.RightShift

	local parent = config.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local guiName = config.Name or "LunorHub"
	local old = parent:FindFirstChild(guiName)
	if old then
		old:Destroy()
	end

	self.Gui = create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 20,
	}, parent)

	-- Outer rounded window frame (#0B0B0B matching reference)
	local container = create("Frame", {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		BackgroundColor3 = C.window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	corner(container, Theme.Radius.Window)
	stroke(container, C.border, 1, 0)
	create("UIAspectRatioConstraint", {
		AspectRatio = self.Size.X / self.Size.Y,
		AspectType = Enum.AspectType.FitWithinMaxSize,
		DominantAxis = Enum.DominantAxis.Width,
	}, container)
	self.Container = container

	-- Responsive viewport scaling
	local uiScale = create("UIScale", { Scale = 1 }, container)
	local function updateScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local scale = math.min((vp.X - 24) / self.Size.X, (vp.Y - 24) / self.Size.Y, 1.3)
		uiScale.Scale = math.max(scale, 0.3)
	end
	updateScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end
	self.UIScale = uiScale

	-- Toast notification stack
	self.NotifyHolder = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 18),
		Size = UDim2.new(0, 290, 1, -36),
		BackgroundTransparency = 1,
		ZIndex = 90,
	}, self.Gui)
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, self.NotifyHolder)

	-- Build UI layers
	self:_buildSidebar()
	self:_buildHeader(config.Draggable ~= false)
	self:_buildModalLayer()
	self:_buildPopovers()

	-- Main content viewport (x = 92, y = 78, w = 1054, h = 744)
	self.PageHost = create("Frame", {
		Name = "PageHost",
		Position = UDim2.fromOffset(S.OuterPad + S.Nav + 14, S.OuterPad + S.Topbar + 10),
		Size = UDim2.new(1, -(S.OuterPad * 2 + S.Nav + 14), 1, -(S.OuterPad * 2 + S.Topbar + 10)),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
	}, container)

	self:_buildDashboardPage()
	self:_buildLibraryPage()
	self:_buildProjectsPage()
	self:_buildTemplatesPage()
	self:_buildAnalyticsPage()
	self:_buildSettingsPage()
	self:_buildSupportPage()

	-- Global toggle key
	self.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if self._toggleKey and input.KeyCode == self._toggleKey then
			self:Toggle()
		end
	end))

	-- Live store updates
	self.maid:Give(self.Store.Changed:Connect(function()
		self:Refresh()
	end))
	self.maid:Give(self.Store.FileUpdated:Connect(function()
		self:_refreshDashboardStats()
		self:_refreshWorkspaceCards()
	end))

	self:Navigate("dashboard")
	self:Refresh()

	return self
end

-- ============================================================================
-- LEFT FLOATING VERTICAL NAVIGATION RAIL (Exact reference pill sidebar)
-- ============================================================================
function Dashboard:_buildSidebar()
	local rail = create("Frame", {
		Name = "SidebarRail",
		Position = UDim2.fromOffset(S.OuterPad, S.OuterPad),
		Size = UDim2.new(0, S.Nav, 1, -S.OuterPad * 2),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, self.Container)
	corner(rail, Theme.Radius.Sidebar)
	stroke(rail, C.borderSubtle, 1, 0)
	self.Sidebar = rail

	-- Tooltip pill rendered outside rail clip
	local tooltip = create("Frame", {
		Name = "NavTooltip",
		Size = UDim2.fromOffset(110, 28),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 60,
	}, self.Container)
	corner(tooltip, 8)
	stroke(tooltip, C.borderFocus, 1, 0)
	local tipLabel = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 61,
	}, tooltip)

	-- Circular blue Lunor Hub logo at top
	local logoBtn = create("TextButton", {
		Name = "LunorLogo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = C.blue,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 12,
	}, rail)
	corner(logoBtn, 999)
	Icons.create(logoBtn, "lunor", 26, C.pureWhite, UDim2.fromScale(0.5, 0.5), 13)
	logoBtn.MouseButton1Click:Connect(function()
		self:Navigate("dashboard")
	end)
	logoBtn.MouseEnter:Connect(function()
		tipLabel.Text = self.Title
		tooltip.Size = UDim2.fromOffset(math.max(82, #self.Title * 7 + 22), 28)
		tooltip.Position = UDim2.fromOffset(S.OuterPad + S.Nav + 10, S.OuterPad + 18)
		tooltip.Visible = true
	end)
	logoBtn.MouseLeave:Connect(function()
		tooltip.Visible = false
	end)

	local function createNavCircle(parentFrame, item, order, baseYOffset)
		local btn = create("TextButton", {
			Name = "Nav_" .. item.Id,
			LayoutOrder = order,
			Size = UDim2.fromOffset(42, 42),
			BackgroundColor3 = C.navInactive,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 12,
		}, parentFrame)
		corner(btn, 999)
		local bStroke = stroke(btn, C.borderSubtle, 1, 0.35)
		local icon = Icons.create(btn, item.Icon, 17, C.secondary, UDim2.fromScale(0.5, 0.5), 13)
		local press = create("UIScale", { Scale = 1 }, btn)

		local entry = {
			Id = item.Id,
			Title = item.Title,
			Button = btn,
			Stroke = bStroke,
			Icon = icon,
			Hovered = false,
		}
		self.navButtons[item.Id] = entry

		btn.MouseEnter:Connect(function()
			entry.Hovered = true
			self:_styleNavButton(entry)
			tipLabel.Text = item.Title
			tooltip.Size = UDim2.fromOffset(math.max(86, #item.Title * 7 + 24), 28)
			tooltip.Position = UDim2.fromOffset(S.OuterPad + S.Nav + 10, baseYOffset + (order - 1) * 53 + 7)
			tooltip.Visible = true
		end)
		btn.MouseLeave:Connect(function()
			entry.Hovered = false
			self:_styleNavButton(entry)
			tween(press, T.Fast, { Scale = 1 })
			tooltip.Visible = false
		end)
		btn.MouseButton1Down:Connect(function()
			tween(press, T.Press, { Scale = 0.91 })
		end)
		btn.MouseButton1Up:Connect(function()
			tween(press, T.Fast, { Scale = 1 })
		end)
		btn.MouseButton1Click:Connect(function()
			self:Navigate(item.Id)
		end)
	end

	-- 5 Primary Nav Icons positioned vertically aligning with Row 2 (exact reference layout)
	local primaryY = 248
	local primaryStack = create("Frame", {
		Name = "PrimaryNav",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, primaryY),
		Size = UDim2.fromOffset(44, 260),
		BackgroundTransparency = 1,
		ZIndex = 11,
	}, rail)
	local pLayout = list(primaryStack, 11)
	pLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	for i, item in NAV_PRIMARY do
		createNavCircle(primaryStack, item, i, S.OuterPad + primaryY)
	end

	-- 2 Bottom Utility Nav Icons (Settings & Support)
	local bottomStack = create("Frame", {
		Name = "BottomNav",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(44, 96),
		BackgroundTransparency = 1,
		ZIndex = 11,
	}, rail)
	local bLayout = list(bottomStack, 11)
	bLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local bottomBaseY = self.Size.Y - S.OuterPad - 12 - 96
	for i, item in NAV_BOTTOM do
		createNavCircle(bottomStack, item, i, bottomBaseY)
	end
end

function Dashboard:_styleNavButton(entry, instant)
	local info = instant and nil or T.Fast
	local active = self.activePage == entry.Id
	if active then
		tween(entry.Button, info, { BackgroundColor3 = C.navActive })
		tween(entry.Stroke, info, { Color = C.navActiveBorder, Transparency = 0.15 })
		entry.Icon.setColor(C.pureWhite, info)
	elseif entry.Hovered then
		tween(entry.Button, info, { BackgroundColor3 = C.cardHover })
		tween(entry.Stroke, info, { Color = C.borderFocus, Transparency = 0 })
		entry.Icon.setColor(C.text, info)
	else
		tween(entry.Button, info, { BackgroundColor3 = C.navInactive })
		tween(entry.Stroke, info, { Color = C.borderSubtle, Transparency = 0.45 })
		entry.Icon.setColor(C.secondary, info)
	end
end

-- ============================================================================
-- TOP HEADER BAR (Greeting + Pill Search + Bell + User Avatar)
-- ============================================================================
function Dashboard:_buildHeader(draggable)
	local headerX = S.OuterPad + S.Nav + 14
	local header = create("Frame", {
		Name = "TopHeader",
		Position = UDim2.fromOffset(headerX, S.OuterPad),
		Size = UDim2.new(1, -(headerX + S.OuterPad), 0, S.Topbar),
		BackgroundTransparency = 1,
		ZIndex = 15,
	}, self.Container)
	self.Header = header

	if draggable then
		local drag = create("TextButton", {
			Name = "DragBar",
			Size = UDim2.new(1, -340, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 1,
		}, header)
		local dragging = false
		local startPt = Vector2.zero
		local startPos = self.Container.Position

		drag.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = true
				startPt = Vector2.new(input.Position.X, input.Position.Y)
				startPos = self.Container.Position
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
				local delta = (Vector2.new(input.Position.X, input.Position.Y) - startPt) / self.UIScale.Scale
				self.Container.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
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

	self.HeaderTitle = label({
		Name = "Greeting",
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -356, 1, 0),
		Text = self.Greeting,
		TextSize = 18,
		Font = F.Medium,
		RichText = true,
		TextColor3 = C.text,
		ZIndex = 2,
	}, header)

	-- Right controls cluster
	local right = create("Frame", {
		Name = "HeaderControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(328, 40),
		BackgroundTransparency = 1,
		ZIndex = 16,
	}, header)
	hlist(right, 10, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	-- Pill Search bar
	local searchFrame = create("Frame", {
		Name = "SearchBar",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(228, 40),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		ZIndex = 17,
	}, right)
	corner(searchFrame, 20)
	local searchStroke = stroke(searchFrame, C.border, 1, 0)
	Icons.create(searchFrame, "search", 14, C.muted, UDim2.new(0, 18, 0.5, 0), 18)

	local searchBox = create("TextBox", {
		Name = "GlobalSearch",
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -48, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = F.Regular,
		TextSize = 12,
		TextColor3 = C.text,
		PlaceholderText = "Search",
		PlaceholderColor3 = C.muted,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 18,
	}, searchFrame)
	self.GlobalSearch = searchBox

	searchBox.Focused:Connect(function()
		tween(searchStroke, T.Fast, { Color = C.borderFocus })
		if Util.trim(searchBox.Text) ~= "" then
			self:_showSearchResults(searchBox.Text)
		end
	end)
	searchBox.FocusLost:Connect(function()
		tween(searchStroke, T.Fast, { Color = C.border })
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self:_showSearchResults(searchBox.Text)
	end)

	-- Circular Notification Bell button
	local bellBtn = create("TextButton", {
		Name = "NotifyBell",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 17,
	}, right)
	corner(bellBtn, 999)
	stroke(bellBtn, C.border, 1, 0)
	Icons.create(bellBtn, "bell", 16, C.textSoft, UDim2.fromScale(0.5, 0.5), 18)

	self.UnreadDot = create("Frame", {
		Name = "UnreadDot",
		Position = UDim2.fromOffset(26, 9),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 19,
	}, bellBtn)
	corner(self.UnreadDot, 999)

	bellBtn.MouseEnter:Connect(function()
		tween(bellBtn, T.Fast, { BackgroundColor3 = C.cardHover })
	end)
	bellBtn.MouseLeave:Connect(function()
		tween(bellBtn, T.Fast, { BackgroundColor3 = C.cardSecondary })
	end)
	bellBtn.MouseButton1Click:Connect(function()
		self:_togglePopover("notifications")
	end)

	-- Circular User Profile Avatar button
	local avatarBtn = create("TextButton", {
		Name = "UserAvatar",
		LayoutOrder = 3,
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = C.blueTint,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 17,
	}, right)
	corner(avatarBtn, 999)
	stroke(avatarBtn, Color3.fromHex("#D8D8D8"), 1.5, 0.15)

	local lp = Players.LocalPlayer
	local displayChar = lp and lp.Name and string.upper(string.sub(lp.Name, 1, 1)) or "D"
	local avatarLetter = label({
		Size = UDim2.fromScale(1, 1),
		Text = displayChar,
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 18,
	}, avatarBtn)

	if lp and type(Players.GetUserThumbnailAsync) == "function" and type(lp.UserId) == "number" and lp.UserId > 0 then
		task.spawn(function()
			local ok, thumbUrl, ready = pcall(
				Players.GetUserThumbnailAsync,
				Players,
				lp.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
			if ok and ready and type(thumbUrl) == "string" and thumbUrl ~= "" and avatarBtn.Parent then
				local img = create("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Image = thumbUrl,
					ScaleType = Enum.ScaleType.Crop,
					ZIndex = 19,
				}, avatarBtn)
				corner(img, 999)
				avatarLetter.Visible = false
			end
		end)
	end

	avatarBtn.MouseButton1Click:Connect(function()
		self:_togglePopover("profile")
	end)
end

-- ============================================================================
-- POPOVERS (Global Search, Notification Center, Profile Menu, Inline Dropdowns)
-- ============================================================================
function Dashboard:_buildPopovers()
	self.Popovers = {}

	-- Search results popover
	local searchPop = Util.card(self.Container, {
		Name = "SearchPopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -114, 0, S.OuterPad + S.Topbar + 4),
		Size = UDim2.fromOffset(310, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 55,
	}, 14, C.borderFocus)
	padding(searchPop, 8, 8, 8, 8)
	list(searchPop, 3)
	self.Popovers.search = searchPop

	-- Notifications popover
	local notifPop = Util.card(self.Container, {
		Name = "NotificationsPopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -64, 0, S.OuterPad + S.Topbar + 4),
		Size = UDim2.fromOffset(296, 250),
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 55,
	}, 14, C.borderFocus)
	padding(notifPop, 12, 12, 12, 12)
	label({
		Size = UDim2.new(1, -60, 0, 20),
		Text = "Notifications",
		TextSize = 12,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 56,
	}, notifPop)
	local clearBtn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(52, 20),
		BackgroundTransparency = 1,
		Text = "Clear",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = C.blue,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 56,
	}, notifPop)
	clearBtn.MouseButton1Click:Connect(function()
		self.notifications = {}
		self.unreadCount = 0
		self.UnreadDot.Visible = false
		self:_rebuildNotifPopover()
	end)
	self.NotifList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 56,
	}, notifPop)
	list(self.NotifList, 6)
	self.Popovers.notifications = notifPop

	-- Profile quick menu popover
	local profPop = Util.card(self.Container, {
		Name = "ProfilePopover",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, S.OuterPad + S.Topbar + 4),
		Size = UDim2.fromOffset(224, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 55,
	}, 14, C.borderFocus)
	padding(profPop, 12, 12, 12, 12)
	list(profPop, 6)
	local lp = Players.LocalPlayer
	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Text = lp and lp.Name or "Developer",
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 56,
	}, profPop)
	self.ProfileSub = label({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Lunor Hub • Storage: " .. self.Store:GetBackendName(),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		ZIndex = 56,
	}, profPop)
	create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
		ZIndex = 56,
	}, profPop)

	local function profAction(order, text, iconKey, fn)
		local b = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 56,
		}, profPop)
		corner(b, 8)
		Icons.create(b, iconKey, 13, C.secondary, UDim2.new(0, 14, 0.5, 0), 57)
		label({
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.new(1, -34, 1, 0),
			Text = text,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			ZIndex = 57,
		}, b)
		b.MouseEnter:Connect(function()
			b.BackgroundTransparency = 0
		end)
		b.MouseLeave:Connect(function()
			b.BackgroundTransparency = 1
		end)
		b.MouseButton1Click:Connect(function()
			self:_closePopovers()
			fn()
		end)
	end

	profAction(4, "Save All Files", "save", function()
		local count = self.Store:SaveAll()
		self:Notify({ Title = "Workspace Saved", Content = string.format("%d modified file(s) saved.", count), Type = "success", Duration = 2 })
	end)
	profAction(5, "Export Workspace JSON", "download", function()
		self.modals.exportData("Lunor Hub Workspace JSON", self.Store:ExportWorkspace())
	end)
	profAction(6, "Import JSON / Script", "upload", function()
		self.modals.importData()
	end)
	profAction(7, "Open Settings", "settings", function()
		self:Navigate("settings")
	end)
	profAction(8, "Hide Window", "exit", function()
		self:SetVisible(false)
	end)
	self.Popovers.profile = profPop

	-- Generic dropdown popover (used by workspace project/folder selectors)
	local ddPop = Util.card(self.Container, {
		Name = "DropdownPopover",
		Size = UDim2.fromOffset(180, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 58,
	}, 12, C.borderFocus)
	padding(ddPop, 6, 6, 6, 6)
	list(ddPop, 2)
	self.Popovers.dropdown = ddPop
end

function Dashboard:_closePopovers()
	for _, pop in self.Popovers do
		pop.Visible = false
	end
	self._openPopover = nil
end

function Dashboard:_togglePopover(key)
	local wasOpen = self._openPopover == key
	self:_closePopovers()
	if not wasOpen and self.Popovers[key] then
		if key == "notifications" then
			self.unreadCount = 0
			self.UnreadDot.Visible = false
			self:_rebuildNotifPopover()
		end
		self.Popovers[key].Visible = true
		self._openPopover = key
	end
end

function Dashboard:_openDropdownMenu(anchorKey, x, y, width, items)
	if self._openPopover == anchorKey then
		self:_closePopovers()
		return
	end
	self:_closePopovers()
	local pop = self.Popovers.dropdown
	Util.clearChildren(pop, true)
	pop.Size = UDim2.fromOffset(width or 180, 0)
	pop.Position = UDim2.fromOffset(x, y)

	for i, item in items do
		local row = create("TextButton", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = item.Active and C.selected or C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 59,
		}, pop)
		corner(row, 8)
		label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Text = item.Label,
			TextSize = 11,
			Font = item.Active and F.Medium or F.Regular,
			TextColor3 = item.Active and C.text or C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 60,
		}, row)
		row.MouseEnter:Connect(function()
			row.BackgroundColor3 = C.cardHover
		end)
		row.MouseLeave:Connect(function()
			row.BackgroundColor3 = item.Active and C.selected or C.cardSecondary
		end)
		row.MouseButton1Click:Connect(function()
			self:_closePopovers()
			if item.OnSelect then
				item.OnSelect()
			end
		end)
	end

	pop.Visible = true
	self._openPopover = anchorKey
end

function Dashboard:_rebuildNotifPopover()
	Util.clearChildren(self.NotifList, true)
	if #self.notifications == 0 then
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 60),
			Text = "No notifications yet.",
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 57,
		}, self.NotifList)
		return
	end
	for i, n in self.notifications do
		local item = create("Frame", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = C.card,
			BorderSizePixel = 0,
			ZIndex = 57,
		}, self.NotifList)
		corner(item, 9)
		padding(item, 8, 10, 8, 10)
		list(item, 2)
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 15),
			Text = n.Title,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.text,
			ZIndex = 58,
		}, item)
		if n.Content and n.Content ~= "" then
			label({
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = n.Content,
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.secondary,
				TextWrapped = true,
				ZIndex = 58,
			}, item)
		end
	end
end

function Dashboard:_showSearchResults(query)
	local trimmed = Util.trim(query)
	local pop = self.Popovers.search
	if trimmed == "" then
		if self._openPopover == "search" then
			self:_closePopovers()
		end
		return
	end
	self:_closePopovers()
	Util.clearChildren(pop, true)
	local hits = self.Store:Search(trimmed)
	if #hits == 0 then
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 32),
			Text = 'No results for "' .. trimmed .. '"',
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 56,
		}, pop)
	else
		local maxHits = math.min(#hits, 8)
		for i = 1, maxHits do
			local hit = hits[i]
			local iconKey = hit.Kind == "project" and "layers"
				or (hit.Kind == "folder" and "folder" or (hit.Kind == "template" and "template" or "file"))
			local col = hit.Kind == "project" and C.blue
				or (hit.Kind == "folder" and C.yellow or (hit.Kind == "template" and C.green or C.textSoft))
			local row = create("TextButton", {
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = C.card,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 56,
			}, pop)
			corner(row, 8)
			Icons.create(row, iconKey, 13, col, UDim2.new(0, 16, 0.5, 0), 57)
			label({
				Position = UDim2.fromOffset(32, 4),
				Size = UDim2.new(1, -40, 0, 16),
				Text = hit.Title,
				TextSize = 11,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 57,
			}, row)
			label({
				Position = UDim2.fromOffset(32, 20),
				Size = UDim2.new(1, -40, 0, 13),
				Text = hit.Subtitle,
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 57,
			}, row)
			row.MouseEnter:Connect(function()
				row.BackgroundTransparency = 0
			end)
			row.MouseLeave:Connect(function()
				row.BackgroundTransparency = 1
			end)
			row.MouseButton1Click:Connect(function()
				self:_closePopovers()
				self.GlobalSearch.Text = ""
				if hit.Kind == "file" then
					self:OpenFile(hit.ProjectId, hit.NodeId)
				elseif hit.Kind == "folder" then
					self.Store:SetActiveProject(hit.ProjectId)
					self.Store:SetActiveFolder(hit.NodeId)
					self:Navigate("dashboard")
				elseif hit.Kind == "project" then
					self.Store:SetActiveProject(hit.ProjectId)
					self:Navigate("projects")
				elseif hit.Kind == "template" then
					self.selectedTemplateId = hit.TemplateId
					self:Navigate("templates")
					self:_refreshTemplatesPage()
				end
			end)
		end
	end
	pop.Visible = true
	self._openPopover = "search"
end

-- ============================================================================
-- MODAL DIALOG SYSTEM (Create File/Folder/Project, Rename, Delete, Import/Export)
-- ============================================================================
function Dashboard:_buildModalLayer()
	local scrim = create("TextButton", {
		Name = "ModalScrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.black,
		BackgroundTransparency = 0.42,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 70,
	}, self.Container)
	corner(scrim, Theme.Radius.Window)

	local dialog = Util.card(scrim, {
		Name = "ModalDialog",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(420, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card,
		ZIndex = 72,
	}, 18, C.borderFocus)
	padding(dialog, 20, 20, 20, 20)
	list(dialog, 12)

	local function closeModal()
		scrim.Visible = false
		Util.clearChildren(dialog, true)
	end

	scrim.MouseButton1Click:Connect(closeModal)

	local function openModal(titleText, subtitleText, width, buildBody)
		self:_closePopovers()
		Util.clearChildren(dialog, true)
		dialog.Size = UDim2.fromOffset(width or 420, 0)

		-- Stop clicks inside dialog from closing scrim
		local head = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, subtitleText and 36 or 22),
			BackgroundTransparency = 1,
			ZIndex = 73,
		}, dialog)
		label({
			Size = UDim2.new(1, -28, 0, 20),
			Text = titleText,
			TextSize = 15,
			Font = F.Bold,
			TextColor3 = C.text,
			ZIndex = 74,
		}, head)
		if subtitleText then
			label({
				Position = UDim2.fromOffset(0, 21),
				Size = UDim2.new(1, -28, 0, 14),
				Text = subtitleText,
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.secondary,
				ZIndex = 74,
			}, head)
		end
		local xBtn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 74,
		}, head)
		corner(xBtn, 999)
		Icons.create(xBtn, "close", 10, C.secondary, UDim2.fromScale(0.5, 0.5), 75)
		xBtn.MouseButton1Click:Connect(closeModal)

		buildBody(dialog, closeModal)
		scrim.Visible = true
	end

	local function addField(parent, order, caption, placeholder, defaultText, multiHeight)
		local wrap = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, (multiHeight or 34) + 20),
			BackgroundTransparency = 1,
			ZIndex = 73,
		}, parent)
		label({
			Size = UDim2.new(1, 0, 0, 16),
			Text = caption,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.secondary,
			ZIndex = 74,
		}, wrap)
		local box = create("TextBox", {
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, multiHeight or 34),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			MultiLine = multiHeight ~= nil,
			TextWrapped = multiHeight ~= nil,
			Font = multiHeight and F.Code or F.Regular,
			TextSize = multiHeight and 11 or 12,
			TextColor3 = C.text,
			PlaceholderText = placeholder or "",
			PlaceholderColor3 = C.muted,
			Text = defaultText or "",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = multiHeight and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
			ClipsDescendants = true,
			ZIndex = 74,
		}, wrap)
		corner(box, 10)
		stroke(box, C.border, 1, 0)
		padding(box, multiHeight and 8 or 0, 10, multiHeight and 8 or 0, 10)
		return box
	end

	local function addFooter(parent, order, primaryText, primaryColor, onConfirm)
		local foot = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			ZIndex = 73,
		}, parent)
		hlist(foot, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)
		makePill(foot, {
			Order = 1,
			Width = 84,
			Height = 32,
			Text = "Cancel",
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			ZIndex = 74,
			OnClick = closeModal,
		})
		makePill(foot, {
			Order = 2,
			Width = 116,
			Height = 32,
			Text = primaryText,
			Bg = primaryColor or C.blue,
			HoverBg = primaryColor or C.blue,
			Border = primaryColor or C.blue,
			TextColor = C.pureWhite,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			ZIndex = 74,
			OnClick = onConfirm,
		})
	end

	self.modals = {
		close = closeModal,

		createFile = function(projectId, folderId, onCreated)
			local proj = self.Store:GetProject(projectId)
			if not proj then
				return
			end
			local selectedExt = self.Store:GetSettings().DefaultExt or ".lua"
			local pathStr = self.Store:GetNodePath(projectId, folderId)
			openModal("Create New Script", "Location: " .. proj.Name .. " / " .. pathStr, 420, function(dlg, close)
				local nameBox = addField(dlg, 2, "File Name", "e.g. Controller.client.lua", "")

				-- Quick type chips
				local chipsRow = create("Frame", {
					LayoutOrder = 3,
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					ZIndex = 73,
				}, dlg)
				hlist(chipsRow, 6)
				local exts = {
					{ label = "Module (.lua)", ext = ".lua" },
					{ label = "Client (.client.lua)", ext = ".client.lua" },
					{ label = "Server (.server.lua)", ext = ".server.lua" },
				}
				local chipBtns = {}
				local function syncChips()
					for _, cb in chipBtns do
						local on = cb.ext == selectedExt
						cb.pill.Button.BackgroundColor3 = on and C.blueTint or C.cardSecondary
						cb.pill.Stroke.Color = on and C.blue or C.border
						cb.pill.Label.TextColor3 = on and C.text or C.secondary
					end
				end
				for idx, def in exts do
					local pill = makePill(chipsRow, {
						Order = idx,
						Width = idx == 1 and 106 or 128,
						Height = 26,
						Text = def.label,
						TextSize = 10,
						Align = Enum.TextXAlignment.Center,
						LeftPad = 0,
						RightPad = 0,
						ZIndex = 74,
						OnClick = function()
							selectedExt = def.ext
							syncChips()
						end,
					})
					table.insert(chipBtns, { ext = def.ext, pill = pill })
				end
				syncChips()

				addFooter(dlg, 4, "Create File", C.blue, function()
					local raw = Util.trim(nameBox.Text)
					if raw ~= "" and not string.find(raw, ".", 1, true) then
						raw = raw .. selectedExt
					end
					local file, err = self.Store:CreateFile(projectId, folderId, raw)
					if not file then
						self:Notify({ Title = "Cannot Create File", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "File Created", Content = file.Name .. " added.", Type = "success", Duration = 2 })
					if onCreated then
						onCreated(file)
					end
				end)
			end)
		end,

		createFolder = function(projectId, parentFolderId, onCreated)
			local proj = self.Store:GetProject(projectId)
			if not proj then
				return
			end
			local pathStr = self.Store:GetNodePath(projectId, parentFolderId)
			openModal("Create New Folder", "Inside: " .. proj.Name .. " / " .. pathStr, 400, function(dlg, close)
				local nameBox = addField(dlg, 2, "Folder Name", "e.g. controllers", "")
				addFooter(dlg, 3, "Create Folder", C.blue, function()
					local folder, err = self.Store:CreateFolder(projectId, parentFolderId, nameBox.Text)
					if not folder then
						self:Notify({ Title = "Cannot Create Folder", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Folder Created", Content = folder.Name .. "/", Type = "success", Duration = 2 })
					if onCreated then
						onCreated(folder)
					end
				end)
			end)
		end,

		createProject = function(onCreated)
			openModal("Create New Project", "Initialize a new Luau script project.", 420, function(dlg, close)
				local nameBox = addField(dlg, 2, "Project Name", "e.g. InventorySystem", "")
				local descBox = addField(dlg, 3, "Description", "Short project summary", "Modular Roblox Luau project")
				local selectedStatus = "Active"
				local row = create("Frame", {
					LayoutOrder = 4,
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					ZIndex = 73,
				}, dlg)
				hlist(row, 6)
				local statuses = { "Active", "In Progress", "Draft" }
				local pills = {}
				local function sync()
					for _, p in pills do
						local on = p.status == selectedStatus
						p.pill.Button.BackgroundColor3 = on and C.blueTint or C.cardSecondary
						p.pill.Stroke.Color = on and C.blue or C.border
						p.pill.Label.TextColor3 = on and C.text or C.secondary
					end
				end
				for idx, st in statuses do
					local pill = makePill(row, {
						Order = idx,
						Width = 92,
						Height = 26,
						Text = st,
						TextSize = 10,
						Align = Enum.TextXAlignment.Center,
						LeftPad = 0,
						RightPad = 0,
						ZIndex = 74,
						OnClick = function()
							selectedStatus = st
							sync()
						end,
					})
					table.insert(pills, { status = st, pill = pill })
				end
				sync()

				addFooter(dlg, 5, "Create Project", C.blue, function()
					local proj, err = self.Store:CreateProject({
						Name = nameBox.Text,
						Description = descBox.Text,
						Status = selectedStatus,
					})
					if not proj then
						self:Notify({ Title = "Cannot Create Project", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Project Created", Content = proj.Name .. " is now active.", Type = "success", Duration = 2 })
					if onCreated then
						onCreated(proj)
					end
				end)
			end)
		end,

		renameProject = function(projectId)
			local proj = self.Store:GetProject(projectId)
			if not proj then
				return
			end
			openModal("Rename Project", "Update project title.", 390, function(dlg, close)
				local box = addField(dlg, 2, "New Name", "Project name", proj.Name)
				addFooter(dlg, 3, "Rename", C.blue, function()
					local ok, err = self.Store:RenameProject(projectId, box.Text)
					if not ok then
						self:Notify({ Title = "Rename Failed", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Project Renamed", Content = "Renamed to " .. Util.trim(box.Text), Type = "success", Duration = 2 })
				end)
			end)
		end,

		deleteProject = function(projectId)
			local proj = self.Store:GetProject(projectId)
			if not proj then
				return
			end
			openModal("Delete Project", 'Permanently remove "' .. proj.Name .. '" and all its files?', 390, function(dlg, close)
				addFooter(dlg, 2, "Delete", C.red, function()
					local ok, err = self.Store:DeleteProject(projectId)
					if not ok then
						self:Notify({ Title = "Cannot Delete", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Project Deleted", Content = proj.Name .. " removed.", Type = "warning", Duration = 2 })
				end)
			end)
		end,

		renameNode = function(projectId, nodeId)
			local node = self.Store:GetNode(projectId, nodeId)
			if not node then
				return
			end
			openModal("Rename " .. (node.Type == "folder" and "Folder" or "File"), "Current: " .. node.Name, 390, function(dlg, close)
				local box = addField(dlg, 2, "New Name", node.Name, node.Name)
				addFooter(dlg, 3, "Rename", C.blue, function()
					local ok, err = self.Store:RenameNode(projectId, nodeId, box.Text)
					if not ok then
						self:Notify({ Title = "Rename Failed", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Renamed", Content = Util.trim(box.Text), Type = "success", Duration = 2 })
				end)
			end)
		end,

		deleteNode = function(projectId, nodeId)
			local node = self.Store:GetNode(projectId, nodeId)
			if not node then
				return
			end
			local note = node.Type == "folder" and "All nested files and subfolders inside will be deleted."
				or "This script will be permanently deleted from the project."
			openModal("Delete " .. node.Name, note, 390, function(dlg, close)
				addFooter(dlg, 2, "Delete", C.red, function()
					local ok, err = self.Store:DeleteNode(projectId, nodeId)
					if not ok then
						self:Notify({ Title = "Delete Failed", Content = err, Type = "error" })
						return
					end
					close()
					self:Notify({ Title = "Deleted", Content = node.Name .. " removed.", Type = "warning", Duration = 2 })
				end)
			end)
		end,

		importData = function()
			openModal("Import Script or JSON", "Paste Luau source (with filename) or an exported Lunor JSON bundle.", 480, function(dlg, close)
				local nameBox = addField(dlg, 2, "File Name (leave blank for JSON workspace/project import)", "Imported.lua", "")
				local bodyBox = addField(dlg, 3, "Source Code or JSON Payload", "-- Paste Luau code or JSON here...", "", 150)
				addFooter(dlg, 4, "Import", C.blue, function()
					local payload = bodyBox.Text
					if Util.trim(payload) == "" then
						self:Notify({ Title = "Empty Input", Content = "Paste code or JSON to import.", Type = "error" })
						return
					end
					local fname = Util.trim(nameBox.Text)
					if fname == "" and string.sub(Util.trim(payload), 1, 1) == "{" then
						local ok, msg = self.Store:ImportJson(payload)
						if not ok then
							self:Notify({ Title = "Import Failed", Content = msg, Type = "error" })
							return
						end
						close()
						self:Notify({ Title = "Import Complete", Content = msg, Type = "success", Duration = 3 })
						return
					end
					local proj = self.Store:GetActiveProject()
					if not proj then
						return
					end
					if fname == "" then
						fname = "Imported_" .. tostring(Util.now() % 10000) .. ".lua"
					end
					local file, err = self.Store:CreateFile(proj.Id, self.Store:GetActiveFolderId(), fname, payload)
					if not file then
						self:Notify({ Title = "Import Failed", Content = err, Type = "error" })
						return
					end
					close()
					self:OpenFile(proj.Id, file.Id)
					self:Notify({ Title = "File Imported", Content = file.Name .. " opened in editor.", Type = "success", Duration = 2 })
				end)
			end)
		end,

		exportData = function(title, content)
			openModal("Export — " .. tostring(title), "Copy the exported content below.", 500, function(dlg, close)
				local box = addField(dlg, 2, string.format("Content (%s)", Util.formatBytes(#tostring(content or ""))), "", tostring(content or ""), 170)
				local foot = create("Frame", {
					LayoutOrder = 3,
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundTransparency = 1,
					ZIndex = 73,
				}, dlg)
				hlist(foot, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)
				if type(setclipboard) == "function" then
					makePill(foot, {
						Order = 1,
						Width = 118,
						Height = 32,
						Text = "Copy Clipboard",
						Bg = C.greenTint,
						HoverBg = C.green,
						Border = C.green,
						TextColor = C.green,
						Align = Enum.TextXAlignment.Center,
						LeftPad = 0,
						RightPad = 0,
						ZIndex = 74,
						OnClick = function()
							local ok = pcall(setclipboard, box.Text)
							self:Notify({
								Title = ok and "Copied" or "Copy Unavailable",
								Content = ok and "Copied to system clipboard." or "Select the text box to copy manually.",
								Type = ok and "success" or "warning",
								Duration = 2,
							})
						end,
					})
				end
				makePill(foot, {
					Order = 2,
					Width = 86,
					Height = 32,
					Text = "Done",
					Bg = C.blue,
					HoverBg = C.blue,
					Border = C.blue,
					TextColor = C.pureWhite,
					Align = Enum.TextXAlignment.Center,
					LeftPad = 0,
					RightPad = 0,
					ZIndex = 74,
					OnClick = close,
				})
			end)
		end,
	}
end

-- ============================================================================
-- PAGE 1: DASHBOARD (STRICT 1:1 VISUAL MATCH TO REFERENCE IMAGE)
-- ============================================================================
function Dashboard:_buildDashboardPage()
	local page = create("Frame", {
		Name = "Page_dashboard",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, self.PageHost)
	self.pages.dashboard = page

	local topH = 192
	local midY = topH + 12 -- 204
	local midH = 270
	local botY = midY + midH + 12 -- 486
	local botH = 258

	-- ------------------------------------------------------------------------
	-- ROW 1: TOP DASHBOARD CARDS (3-compartment unified card + Workspace Status)
	-- ------------------------------------------------------------------------
	local kpiTriple = Util.card(page, {
		Name = "TopTripleCard",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 782, 0, topH),
		BackgroundColor3 = C.card,
		ClipsDescendants = true,
	}, Theme.Radius.Card)

	-- Vertical hairline dividers between the 3 compartments
	create("Frame", {
		Name = "Divider1",
		Position = UDim2.new(1 / 3, 0, 0, 14),
		Size = UDim2.new(0, 1, 1, -28),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, kpiTriple)
	create("Frame", {
		Name = "Divider2",
		Position = UDim2.new(2 / 3, 0, 0, 14),
		Size = UDim2.new(0, 1, 1, -28),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, kpiTriple)

	-- CARD 1 — Script Statistics (matches Health Score)
	local c1 = create("Frame", {
		Name = "Card_ScriptStatistics",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1 / 3, 1),
		BackgroundTransparency = 1,
	}, kpiTriple)
	padding(c1, 18, 20, 18, 20)
	makeIconChip(c1, "books", 24, 12, C.textSoft, UDim2.fromOffset(0, 0))
	label({
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -32, 0, 24),
		Text = "Script Statistics",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, c1)
	self.KpiScriptsValue = label({
		Name = "TotalScripts",
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 34),
		Text = "12",
		TextSize = 27,
		Font = F.Bold,
		RichText = true,
		TextColor3 = C.text,
	}, c1)
	self.KpiScriptsSub = label({
		Position = UDim2.fromOffset(0, 77),
		Size = UDim2.new(1, 0, 0, 16),
		Text = "Saved scripts",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.secondary,
	}, c1)
	self.BlueBar = Charts.BlueBar(c1, UDim2.new(1, 0, 0, 24), UDim2.new(0, 0, 1, -24))

	-- CARD 2 — Project Activity (matches Hydration)
	local c2 = create("Frame", {
		Name = "Card_ProjectActivity",
		Position = UDim2.fromScale(1 / 3, 0),
		Size = UDim2.fromScale(1 / 3, 1),
		BackgroundTransparency = 1,
	}, kpiTriple)
	padding(c2, 18, 20, 18, 20)
	makeIconChip(c2, "pulse", 24, 12, C.textSoft, UDim2.fromOffset(0, 0))
	label({
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -32, 0, 24),
		Text = "Project Activity",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, c2)
	self.KpiActivityCaption = label({
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 15),
		Text = "Active projects",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.secondary,
	}, c2)
	self.KpiActivityValue = label({
		Name = "ActiveProjects",
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 0, 32),
		Text = "3 active",
		TextSize = 24,
		Font = F.Bold,
		RichText = true,
		TextColor3 = C.text,
	}, c2)
	local scaleLabelsRow = create("Frame", {
		Name = "ScaleLabels",
		Position = UDim2.new(0, 0, 1, -46),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
	}, c2)
	self.ActivityTierLabels = {}
	local tiers = { "Idle", "Low", "Active", "Peak" }
	for i, tier in tiers do
		local tl = label({
			Position = UDim2.fromScale((i - 1) / 4, 0),
			Size = UDim2.fromScale(0.25, 1),
			Text = tier,
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = i == 1 and Enum.TextXAlignment.Left
				or (i == 4 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
		}, scaleLabelsRow)
		self.ActivityTierLabels[i] = tl
	end
	self.GreenBar = Charts.GreenProgress(c2, UDim2.new(1, 0, 0, 24), UDim2.new(0, 0, 1, -24))

	-- CARD 3 — Code Quality (matches Blood Pressure)
	local c3 = create("Frame", {
		Name = "Card_CodeQuality",
		Position = UDim2.fromScale(2 / 3, 0),
		Size = UDim2.fromScale(1 / 3, 1),
		BackgroundTransparency = 1,
	}, kpiTriple)
	padding(c3, 18, 20, 18, 20)
	makeIconChip(c3, "shield", 24, 12, C.textSoft, UDim2.fromOffset(0, 0))
	label({
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -32, 0, 24),
		Text = "Code Quality",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, c3)

	local metricsRow = create("Frame", {
		Name = "QualityMetrics",
		Position = UDim2.new(0, 0, 1, -64),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
	}, c3)
	local function makeQualityCol(idx, heading)
		local col = create("Frame", {
			Position = UDim2.fromScale((idx - 1) / 3, 0),
			Size = UDim2.fromScale(1 / 3, 1),
			BackgroundTransparency = 1,
		}, metricsRow)
		label({
			Size = UDim2.new(1, 0, 0, 13),
			Text = heading,
			TextSize = 9,
			Font = F.Medium,
			TextColor3 = C.secondary,
		}, col)
		return label({
			Position = UDim2.fromOffset(0, 14),
			Size = UDim2.new(1, 0, 0, 18),
			Text = "0",
			TextSize = 13,
			Font = F.Bold,
			RichText = true,
			TextColor3 = C.text,
		}, col)
	end
	self.QualityFiles = makeQualityCol(1, "FILES")
	self.QualityModules = makeQualityCol(2, "MODULES")
	self.QualityLines = makeQualityCol(3, "LINES")
	self.QualityBar = Charts.SegmentedBar(c3, UDim2.new(1, 0, 0, 19), UDim2.new(0, 0, 1, -22))

	-- CARD 4 — Workspace Status (separate rounded right card, matches Health Status)
	local c4 = Util.card(page, {
		Name = "Card_WorkspaceStatus",
		Position = UDim2.fromOffset(794, 0),
		Size = UDim2.new(1, -794, 0, topH),
		BackgroundColor3 = C.card,
	}, Theme.Radius.Card)
	padding(c4, 16, 16, 14, 16)
	makeIconChip(c4, "pie", 24, 12, C.textSoft, UDim2.fromOffset(0, 0))
	label({
		Position = UDim2.fromOffset(31, 0),
		Size = UDim2.new(1, -56, 0, 24),
		Text = "Workspace Status",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, c4)
	local c4Dots = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 2),
		Size = UDim2.fromOffset(22, 20),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, c4)
	Icons.create(c4Dots, "dots", 14, C.muted, UDim2.fromScale(0.5, 0.5), 3)
	c4Dots.MouseButton1Click:Connect(function()
		self:Navigate("analytics")
	end)

	self.StatusDonut = Charts.Donut(c4, 82, 11, UDim2.fromOffset(6, 36), C.card)

	local legend = create("Frame", {
		Name = "Legend",
		Position = UDim2.fromOffset(102, 46),
		Size = UDim2.new(1, -102, 0, 62),
		BackgroundTransparency = 1,
	}, c4)
	list(legend, 8)
	local function makeLegendRow(order, dotColor)
		local r = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
		}, legend)
		local d = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = dotColor,
			BorderSizePixel = 0,
		}, r)
		corner(d, 999)
		return label({
			Position = UDim2.fromOffset(11, 0),
			Size = UDim2.new(1, -11, 1, 0),
			Text = "",
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, r)
	end
	self.LegendScripts = makeLegendRow(1, C.green)
	self.LegendModules = makeLegendRow(2, C.blue)
	self.LegendConfig = makeLegendRow(3, C.yellow)

	local banner = create("Frame", {
		Name = "StatusBanner",
		Position = UDim2.new(0, 0, 1, -34),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, c4)
	corner(banner, 10)
	stroke(banner, C.borderSubtle, 1, 0)
	local badgeCircle = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.greenTint,
		BorderSizePixel = 0,
	}, banner)
	corner(badgeCircle, 999)
	Icons.create(badgeCircle, "check", 10, C.green, UDim2.fromScale(0.5, 0.5), 3)
	self.BannerTitle = label({
		Position = UDim2.fromOffset(34, 4),
		Size = UDim2.new(1, -40, 0, 13),
		Text = "Workspace looks good",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, banner)
	self.BannerSub = label({
		Position = UDim2.fromOffset(34, 17),
		Size = UDim2.new(1, -40, 0, 12),
		Text = "Storage synced",
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, banner)

	-- ------------------------------------------------------------------------
	-- ROW 2: MIDDLE TWO-COLUMN CONTENT AREA
	-- ------------------------------------------------------------------------
	-- LEFT TOP-1: Script Activity (matches Blood Count card)
	local actCard = Util.card(page, {
		Name = "Card_ScriptActivity",
		Position = UDim2.fromOffset(0, midY),
		Size = UDim2.fromOffset(192, 132),
		ClipsDescendants = true,
	}, Theme.Radius.Card)
	padding(actCard, 14, 14, 10, 14)
	label({
		Size = UDim2.new(1, -28, 0, 16),
		Text = "Script Activity",
		TextSize = 12,
		Font = F.Medium,
		TextColor3 = C.text,
	}, actCard)
	makeIconChip(actCard, "link", 22, 11, C.secondary, UDim2.new(1, -22, 0, -2))
	self.ActMetric = label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, -24, 0, 20),
		Text = "14 edits",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
	}, actCard)
	self.ActRecent = label({
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 13),
		Text = "Main.client.lua • Just now",
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = C.muted,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, actCard)
	self.WaveChart = Charts.WaveLines(actCard, 164, 48, UDim2.new(0, 0, 1, -48))
	local actHit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	}, actCard)
	actHit.MouseButton1Click:Connect(function()
		local stats = self.Store:GetStats()
		local top = stats.recentFiles[1]
		if top then
			self:OpenFile(top.ProjectId, top.FileId)
		end
	end)

	-- LEFT TOP-2: Code Volume (matches Glucoge Label card)
	local volCard = Util.card(page, {
		Name = "Card_CodeVolume",
		Position = UDim2.fromOffset(204, midY),
		Size = UDim2.fromOffset(192, 132),
		ClipsDescendants = true,
	}, Theme.Radius.Card)
	padding(volCard, 14, 14, 10, 14)
	label({
		Size = UDim2.new(1, -28, 0, 16),
		Text = "Recent Edits",
		TextSize = 12,
		Font = F.Medium,
		TextColor3 = C.text,
	}, volCard)
	makeIconChip(volCard, "analytics", 22, 11, C.secondary, UDim2.new(1, -22, 0, -2))
	self.VolMetric = label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, -24, 0, 20),
		Text = "342 LOC",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
	}, volCard)
	self.VolSub = label({
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 13),
		Text = "UI.lua • 5m ago",
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = C.muted,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, volCard)
	self.StepChart = Charts.SteppedBars(volCard, UDim2.new(1, 0, 0, 44), UDim2.new(0, 0, 1, -44))
	local volHit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	}, volCard)
	volHit.MouseButton1Click:Connect(function()
		self:Navigate("analytics")
	end)

	-- LEFT BOTTOM: Quick Actions (matches Achievements and goals card)
	local qaCard = Util.card(page, {
		Name = "Card_QuickActions",
		Position = UDim2.fromOffset(0, midY + 144),
		Size = UDim2.fromOffset(396, 126),
	}, Theme.Radius.Card)
	padding(qaCard, 14, 16, 12, 16)
	label({
		Size = UDim2.new(1, 0, 0, 20),
		Text = "Quick Actions",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, qaCard)

	-- Subtle hairline dividers mirroring reference row separators
	create("Frame", {
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, qaCard)
	create("Frame", {
		Position = UDim2.new(0.5, 0, 0, 30),
		Size = UDim2.new(0, 1, 0, 64),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, qaCard)

	local quickDefs = {
		{
			name = "Create Script",
			hint = ".lua",
			icon = "fileplus",
			col = 0,
			row = 0,
			fn = function()
				local proj = self.Store:GetActiveProject()
				if proj then
					self.modals.createFile(proj.Id, self.Store:GetActiveFolderId(), function(file)
						self:OpenFile(proj.Id, file.Id)
					end)
				end
			end,
		},
		{
			name = "Create Project",
			hint = "New",
			icon = "layers",
			col = 1,
			row = 0,
			fn = function()
				self.modals.createProject()
			end,
		},
		{
			name = "Import Files",
			hint = "JSON",
			icon = "upload",
			col = 0,
			row = 1,
			fn = function()
				self.modals.importData()
			end,
		},
		{
			name = "Create Folder",
			hint = "Dir",
			icon = "folderplus",
			col = 1,
			row = 1,
			fn = function()
				local proj = self.Store:GetActiveProject()
				if proj then
					self.modals.createFolder(proj.Id, self.Store:GetActiveFolderId())
				end
			end,
		},
	}

	for _, def in quickDefs do
		local qBtn = create("TextButton", {
			Name = "QA_" .. string.gsub(def.name, "%s+", ""),
			Position = UDim2.new(def.col * 0.5, def.col == 1 and 8 or 0, 0, 27 + def.row * 38),
			Size = UDim2.new(0.5, -8, 0, 32),
			BackgroundColor3 = C.cardSecondary,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, qaCard)
		corner(qBtn, 8)
		local ic = Icons.create(qBtn, def.icon, 13, C.textSoft, UDim2.new(0, 12, 0.5, 0), 3)
		label({
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -72, 1, 0),
			Text = def.name,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, qBtn)
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 0),
			Size = UDim2.fromOffset(32, 32),
			Text = def.hint,
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, qBtn)
		qBtn.MouseEnter:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 0 })
			ic.setColor(C.blue, T.Fast)
		end)
		qBtn.MouseLeave:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 1 })
			ic.setColor(C.textSoft, T.Fast)
		end)
		qBtn.MouseButton1Click:Connect(def.fn)
	end

	-- RIGHT COLUMN: Recent Projects table (matches Upcoming Appointment)
	local projCard = Util.card(page, {
		Name = "Card_RecentProjects",
		Position = UDim2.fromOffset(408, midY),
		Size = UDim2.new(1, -408, 0, midH),
	}, Theme.Radius.Card)
	padding(projCard, 16, 20, 14, 20)

	label({
		Size = UDim2.new(1, -40, 0, 22),
		Text = "Recent Projects",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
	}, projCard)
	local pMore = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(24, 22),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, projCard)
	Icons.create(pMore, "dots", 15, C.textSoft, UDim2.fromScale(0.5, 0.5), 3)
	pMore.MouseButton1Click:Connect(function()
		self:Navigate("projects")
	end)

	-- Table header row
	local tblHead = create("Frame", {
		Name = "TableHeader",
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
	}, projCard)
	local cols = {
		{ text = "Project Name", x = 0, w = 0.36, align = Enum.TextXAlignment.Left },
		{ text = "Files", x = 0.36, w = 0.13, align = Enum.TextXAlignment.Left },
		{ text = "Last Modified", x = 0.49, w = 0.19, align = Enum.TextXAlignment.Left },
		{ text = "Language", x = 0.68, w = 0.14, align = Enum.TextXAlignment.Left },
		{ text = "Status", x = 0.82, w = 0.18, align = Enum.TextXAlignment.Center },
	}
	for _, col in cols do
		label({
			Position = UDim2.fromScale(col.x, 0),
			Size = UDim2.fromScale(col.w, 1),
			Text = col.text,
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = col.align,
		}, tblHead)
	end

	self.RecentProjectsList = create("ScrollingFrame", {
		Name = "ProjectsRows",
		Position = UDim2.fromOffset(0, 60),
		Size = UDim2.new(1, 0, 1, -60),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, projCard)
	list(self.RecentProjectsList, 0)

	-- ------------------------------------------------------------------------
	-- ROW 3: BOTTOM SECTION — YOUR SCRIPT WORKSPACE (matches Medicine Schedules)
	-- ------------------------------------------------------------------------
	local wsCard = Util.card(page, {
		Name = "Card_ScriptWorkspace",
		Position = UDim2.fromOffset(0, botY),
		Size = UDim2.new(1, 0, 0, botH),
	}, Theme.Radius.Card)
	padding(wsCard, 18, 20, 14, 20)

	-- Toolbar header row
	local wsHead = create("Frame", {
		Name = "WorkspaceHeader",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
	}, wsCard)

	local wsLeft = create("Frame", {
		Name = "LeftControls",
		Size = UDim2.new(1, -240, 1, 0),
		BackgroundTransparency = 1,
	}, wsHead)
	hlist(wsLeft, 8)

	label({
		LayoutOrder = 1,
		Size = UDim2.fromOffset(162, 30),
		Text = "Your Script Workspace",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
	}, wsLeft)

	-- Project selector pill (matches "Weekly v")
	self.WsProjectPill = makePill(wsLeft, {
		Name = "ProjectSelector",
		Order = 2,
		Width = 118,
		Height = 30,
		Text = "Lunor Core",
		RightIcon = "chevdown",
		RightIconSize = 9,
		RightPad = 24,
		OnClick = function()
			local items = {}
			local active = self.Store:GetActiveProject()
			for _, proj in self.Store:GetProjects() do
				table.insert(items, {
					Label = proj.Name,
					Active = active and proj.Id == active.Id,
					OnSelect = function()
						self.Store:SetActiveProject(proj.Id)
					end,
				})
			end
			self:_openDropdownMenu("ws_proj", S.OuterPad + S.Nav + 14 + 20 + 170, S.OuterPad + S.Topbar + 10 + botY + 54, 176, items)
		end,
	})

	-- Previous button ("<")
	makePill(wsLeft, {
		Name = "PrevBtn",
		Order = 3,
		Width = 30,
		Height = 30,
		Radius = 999,
		CenterIcon = "chevleft",
		CenterIconSize = 11,
		OnClick = function()
			self:_scrollWorkspace(-242)
		end,
	})

	-- Folder navigation pill (matches "Aug .2026")
	self.WsFolderPill = makePill(wsLeft, {
		Name = "FolderSelector",
		Order = 4,
		Width = 118,
		Height = 30,
		Text = "root/",
		RightIcon = "chevdown",
		RightIconSize = 9,
		RightPad = 24,
		OnClick = function()
			local proj = self.Store:GetActiveProject()
			if not proj then
				return
			end
			local curFolder = self.Store:GetActiveFolderId()
			local items = {
				{
					Label = "root/",
					Active = curFolder == nil,
					OnSelect = function()
						self.Store:SetActiveFolder(nil)
					end,
				},
			}
			for _, folder in self.Store:GetFolders(proj.Id) do
				table.insert(items, {
					Label = self.Store:GetNodePath(proj.Id, folder.Id),
					Active = curFolder == folder.Id,
					OnSelect = function()
						self.Store:SetActiveFolder(folder.Id)
					end,
				})
			end
			self:_openDropdownMenu("ws_folder", S.OuterPad + S.Nav + 14 + 20 + 334, S.OuterPad + S.Topbar + 10 + botY + 54, 196, items)
		end,
	})

	-- Next button (">")
	makePill(wsLeft, {
		Name = "NextBtn",
		Order = 5,
		Width = 30,
		Height = 30,
		Radius = 999,
		CenterIcon = "chevright",
		CenterIconSize = 11,
		OnClick = function()
			self:_scrollWorkspace(242)
		end,
	})

	-- Search Files inline pill
	local wsSearch = create("Frame", {
		Name = "SearchFiles",
		LayoutOrder = 6,
		Size = UDim2.fromOffset(146, 30),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, wsLeft)
	corner(wsSearch, 15)
	stroke(wsSearch, C.border, 1, 0)
	Icons.create(wsSearch, "search", 11, C.muted, UDim2.new(0, 14, 0.5, 0), 3)
	local wsSearchBox = create("TextBox", {
		Name = "WorkspaceSearchInput",
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = F.Regular,
		TextSize = 11,
		TextColor3 = C.text,
		PlaceholderText = "Search files",
		PlaceholderColor3 = C.muted,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, wsSearch)
	wsSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.workspaceFilter = wsSearchBox.Text
		self:_refreshWorkspaceCards()
	end)
	self.WsSearchBox = wsSearchBox

	-- Right buttons: Create Folder + Create File (matches "Add Medicine +")
	local wsRight = create("Frame", {
		Name = "RightControls",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(234, 30),
		BackgroundTransparency = 1,
	}, wsHead)
	hlist(wsRight, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	makePill(wsRight, {
		Name = "CreateFolderBtn",
		Order = 1,
		Width = 116,
		Height = 30,
		Text = "Create Folder",
		RightIcon = "plus",
		RightIconSize = 10,
		RightPad = 24,
		LeftPad = 11,
		HoverBorder = C.borderFocus,
		OnClick = function()
			local proj = self.Store:GetActiveProject()
			if proj then
				self.modals.createFolder(proj.Id, self.Store:GetActiveFolderId())
			end
		end,
	})

	makePill(wsRight, {
		Name = "CreateFileBtn",
		Order = 2,
		Width = 106,
		Height = 30,
		Text = "Create File",
		RightIcon = "plus",
		RightIconSize = 10,
		RightPad = 24,
		LeftPad = 12,
		Border = C.borderFocus,
		HoverBorder = C.blue,
		OnClick = function()
			local proj = self.Store:GetActiveProject()
			if proj then
				self.modals.createFile(proj.Id, self.Store:GetActiveFolderId(), function(file)
					self:OpenFile(proj.Id, file.Id)
				end)
			end
		end,
	})

	-- Folder breadcrumb strip (matches "15. Sunday ... 21. Saturday" index bar)
	self.WsBreadcrumbRow = create("Frame", {
		Name = "FolderBreadcrumbs",
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
	}, wsCard)
	hlist(self.WsBreadcrumbRow, 18)

	-- Horizontal file workspace track
	local trackWrap = create("Frame", {
		Name = "WorkspaceTrack",
		Position = UDim2.fromOffset(0, 74),
		Size = UDim2.new(1, 0, 0, 118),
		BackgroundColor3 = Color3.fromHex("#121212"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, wsCard)
	corner(trackWrap, 14)
	stroke(trackWrap, C.borderSubtle, 1, 0)

	self.WsScroller = create("ScrollingFrame", {
		Name = "FilesScroller",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	}, trackWrap)
	padding(self.WsScroller, 20, 16, 20, 16)
	hlist(self.WsScroller, 14, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Left)

	-- Bottom telemetry ruler strip (matches "10:00 AM ... 10:00 PM" footer scale)
	self.WsRuler = create("Frame", {
		Name = "TelemetryRuler",
		Position = UDim2.new(0, 0, 1, -18),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
	}, wsCard)
	self.WsRulerTicks = {}
	for i = 1, 7 do
		self.WsRulerTicks[i] = label({
			Position = UDim2.fromScale((i - 1) / 7, 0),
			Size = UDim2.fromScale(1 / 7, 1),
			Text = "",
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = i == 1 and Enum.TextXAlignment.Left
				or (i == 7 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
		}, self.WsRuler)
	end
end

function Dashboard:_scrollWorkspace(deltaX)
	local pos = self.WsScroller.CanvasPosition
	local nextX = math.max(0, pos.X + deltaX)
	tween(self.WsScroller, T.Fast, { CanvasPosition = Vector2.new(nextX, 0) })
end

function Dashboard:_refreshDashboardStats()
	local stats = self.Store:GetStats()
	local s = self.Store:GetSettings()

	-- Card 1: Script Statistics
	self.KpiScriptsValue.Text = string.format(
		'%d<font color="#555555" size="14">/%d</font>',
		stats.totalFiles,
		stats.scriptQuota
	)
	self.KpiScriptsSub.Text = string.format(
		"%s • %d saved",
		stats.unsavedFiles == 0 and "All synced" or (stats.unsavedFiles .. " modified"),
		stats.totalFiles - stats.unsavedFiles
	)
	self.BlueBar:SetRatio(stats.totalFiles / math.max(1, stats.scriptQuota), false)

	-- Card 2: Project Activity
	self.KpiActivityCaption.Text = string.format("Modified recently • %d folders", stats.totalFolders)
	self.KpiActivityValue.Text = string.format(
		'%d<font color="#C8C8C8" size="17"> active</font>',
		stats.activeProjects
	)
	local actRatio = math.clamp((stats.activeProjects * 0.22) + (math.min(stats.totalEdits, 20) * 0.015), 0.15, 0.92)
	self.GreenBar:SetRatio(actRatio, false)
	local activeTier = actRatio < 0.28 and 1 or (actRatio < 0.52 and 2 or (actRatio < 0.78 and 3 or 4))
	for i, lbl in self.ActivityTierLabels do
		lbl.TextColor3 = i == activeTier and C.textSoft or C.muted
	end

	-- Card 3: Code Quality
	self.QualityFiles.Text = string.format('%d <font color="#858585" size="9">files</font>', stats.totalFiles)
	self.QualityModules.Text = string.format('%d <font color="#858585" size="9">mods</font>', stats.totalModules)
	self.QualityLines.Text = string.format('%s <font color="#858585" size="9">loc</font>', Util.formatNumber(stats.totalLines))
	self.QualityBar:SetWeights({
		true,
		stats.qualityScore >= 55,
		stats.qualityScore >= 70,
		stats.unsavedFiles >= 0,
		stats.unsavedFiles >= 0,
	})

	-- Card 4: Workspace Status Donut
	local savedPct = stats.totalFiles > 0
		and math.floor(((stats.totalFiles - stats.unsavedFiles) / stats.totalFiles) * 100 + 0.5)
		or 100
	local displayPct = math.clamp(stats.storagePct < 15 and savedPct or stats.storagePct, 1, 100)
	local modRatio = math.max(1, stats.pctModules)
	local scrRatio = math.max(1, stats.pctScripts)
	local cfgRatio = math.max(stats.configFiles > 0 and 10 or 0, stats.pctConfig)
	local dirtyRatio = stats.unsavedFiles > 0 and math.max(10, stats.unsavedFiles * 12) or 8
	self.StatusDonut:SetData(tostring(displayPct) .. "%", {
		{ ratio = cfgRatio > 0 and cfgRatio or 12, color = C.pureWhite },
		{ ratio = modRatio, color = C.blue },
		{ ratio = dirtyRatio, color = C.red },
		{ ratio = scrRatio, color = C.green },
	})
	self.LegendScripts.Text = string.format("Scripts %d%%", stats.pctScripts)
	self.LegendModules.Text = string.format("Modules %d%%", stats.pctModules)
	self.LegendConfig.Text = string.format("Config %d%%", stats.pctConfig)
	self.BannerTitle.Text = stats.unsavedFiles == 0 and "Workspace looks good" or (stats.unsavedFiles .. " unsaved change(s)")
	self.BannerSub.Text = string.format("%s used • %s", Util.formatBytes(stats.totalBytes), s.AutoSave and "Auto-save on" or "Manual save")

	-- Middle-left Card 1: Script Activity
	self.ActMetric.Text = string.format("%d edits", stats.totalEdits)
	local r1 = stats.recentFiles[1]
	self.ActRecent.Text = r1 and (r1.Name .. " • " .. Util.formatTimeAgo(r1.UpdatedAt)) or "No recent edits"
	self.WaveChart:SetSeries(stats.totalEdits)

	-- Middle-left Card 2: Recent Edits / Code Volume
	self.VolMetric.Text = string.format("%s LOC", Util.formatNumber(stats.totalLines))
	local r2 = stats.recentFiles[2] or r1
	self.VolSub.Text = r2 and (r2.Name .. " • " .. Util.formatTimeAgo(r2.UpdatedAt)) or "0 files"
	self.StepChart:SetValues(stats.editBuckets)
end

function Dashboard:_refreshRecentProjects()
	Util.clearChildren(self.RecentProjectsList, true)
	local projects = self.Store:GetProjects()
	local activeProj = self.Store:GetActiveProject()

	for idx, proj in projects do
		local isActive = activeProj and proj.Id == activeProj.Id
		local pStats = self.Store:GetProjectStats(proj.Id)
		local avStyle = AVATAR_STYLES[proj.Color] or AVATAR_STYLES.blue
		local stStyle = STATUS_STYLES[proj.Status] or STATUS_STYLES.Active

		local row = create("TextButton", {
			Name = "ProjRow_" .. proj.Id,
			LayoutOrder = idx,
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = isActive and C.cardSecondary or C.card,
			BackgroundTransparency = isActive and 0.45 or 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, self.RecentProjectsList)
		corner(row, 10)

		if idx < #projects then
			create("Frame", {
				Name = "Divider",
				Position = UDim2.new(0, 0, 1, -1),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = C.borderSubtle,
				BorderSizePixel = 0,
			}, row)
		end

		-- Avatar icon
		local av = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 4, 0.5, 0),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = avStyle.bg,
			BorderSizePixel = 0,
		}, row)
		corner(av, 999)
		stroke(av, avStyle.fg, 1, 0.65)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = string.upper(string.sub(proj.Name, 1, 2)),
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = avStyle.fg,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, av)

		-- Project Name + Subtitle
		label({
			Position = UDim2.fromOffset(44, 12),
			Size = UDim2.new(0.36, -50, 0, 16),
			Text = proj.Name,
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		label({
			Position = UDim2.fromOffset(44, 29),
			Size = UDim2.new(0.36, -50, 0, 14),
			Text = proj.Description or "Luau project",
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)

		-- Files count
		label({
			Position = UDim2.fromScale(0.36, 0),
			Size = UDim2.fromScale(0.13, 1),
			Text = string.format("%d files", pStats.files),
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.textSoft,
		}, row)

		-- Last Modified
		label({
			Position = UDim2.fromScale(0.49, 0),
			Size = UDim2.fromScale(0.19, 1),
			Text = Util.formatDate(proj.UpdatedAt),
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)

		-- Language
		label({
			Position = UDim2.fromScale(0.68, 0),
			Size = UDim2.fromScale(0.14, 1),
			Text = proj.Language or "Luau",
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.textSoft,
		}, row)

		-- Status Pill
		local pillWrap = create("Frame", {
			Position = UDim2.fromScale(0.82, 0),
			Size = UDim2.fromScale(0.18, 1),
			BackgroundTransparency = 1,
		}, row)
		local pill = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(82, 24),
			BackgroundColor3 = stStyle.bg,
			BorderSizePixel = 0,
		}, pillWrap)
		corner(pill, 6)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = proj.Status,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = stStyle.fg,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, pill)

		row.MouseEnter:Connect(function()
			row.BackgroundTransparency = 0.25
			row.BackgroundColor3 = C.cardSecondary
		end)
		row.MouseLeave:Connect(function()
			row.BackgroundTransparency = isActive and 0.45 or 1
		end)
		row.MouseButton1Click:Connect(function()
			self.Store:SetActiveProject(proj.Id)
		end)
	end
end

function Dashboard:_refreshWorkspaceCards()
	Util.clearChildren(self.WsBreadcrumbRow, true)
	Util.clearChildren(self.WsScroller, true)

	local proj = self.Store:GetActiveProject()
	if not proj then
		self.WsProjectPill.Label.Text = "No Project"
		self.WsFolderPill.Label.Text = "root/"
		return
	end

	local folderId = self.Store:GetActiveFolderId()
	local pathStr = self.Store:GetNodePath(proj.Id, folderId)
	self.WsProjectPill.Label.Text = proj.Name
	self.WsFolderPill.Label.Text = pathStr

	-- Breadcrumb & folder quick-jump row (mirrors "15. Sunday ... 21. Saturday")
	local crumbs = self.Store:GetBreadcrumbs(proj.Id, folderId)
	local order = 0
	for idx, c in crumbs do
		order = order + 1
		local isLast = idx == #crumbs
		local cBtn = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.fromOffset(math.max(42, #c.Name * 7 + 12), 20),
			BackgroundTransparency = 1,
			Text = (idx > 1 and "/ " or "") .. c.Name,
			TextSize = 11,
			Font = isLast and F.Medium or F.Regular,
			TextColor3 = isLast and C.text or C.secondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
		}, self.WsBreadcrumbRow)
		cBtn.MouseButton1Click:Connect(function()
			self.Store:SetActiveFolder(c.Id)
		end)
	end

	-- Also show quick-jump tags for subfolders of the project
	for _, fld in self.Store:GetFolders(proj.Id) do
		if fld.Id ~= folderId and order < 9 then
			order = order + 1
			local fPath = self.Store:GetNodePath(proj.Id, fld.Id)
			local fBtn = create("TextButton", {
				LayoutOrder = order,
				Size = UDim2.fromOffset(math.clamp(#fPath * 6.5 + 14, 54, 150), 20),
				BackgroundTransparency = 1,
				Text = fPath,
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
			}, self.WsBreadcrumbRow)
			fBtn.MouseEnter:Connect(function()
				fBtn.TextColor3 = C.textSoft
			end)
			fBtn.MouseLeave:Connect(function()
				fBtn.TextColor3 = C.muted
			end)
			fBtn.MouseButton1Click:Connect(function()
				self.Store:SetActiveFolder(fld.Id)
			end)
		end
	end

	-- Horizontal File & Folder cards (put files first at root when unfiltered so Main.client.lua, Config.lua, UI.lua, Utilities.lua, Functions.lua shine first!)
	local children = self.Store:GetChildren(proj.Id, folderId, self.workspaceFilter)
	local orderedNodes = {}
	local folderNodes = {}
	for _, node in children do
		if node.Type == "file" then
			table.insert(orderedNodes, node)
		else
			table.insert(folderNodes, node)
		end
	end
	for _, fn in folderNodes do
		table.insert(orderedNodes, fn)
	end

	-- Parent folder ".." back card when inside a nested directory
	local cardOrder = 0
	if folderId ~= nil and Util.trim(self.workspaceFilter) == "" then
		local curNode = self.Store:GetNode(proj.Id, folderId)
		local parentId = curNode and curNode.ParentId or nil
		cardOrder = cardOrder + 1
		local backCard = create("TextButton", {
			Name = "Card_ParentUp",
			LayoutOrder = cardOrder,
			Size = UDim2.fromOffset(124, 76),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, self.WsScroller)
		corner(backCard, 13)
		stroke(backCard, C.border, 1, 0)
		Icons.create(backCard, "arrowup", 15, C.secondary, UDim2.new(0, 24, 0.5, 0), 3)
		label({
			Position = UDim2.fromOffset(42, 20),
			Size = UDim2.new(1, -50, 0, 16),
			Text = "..",
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = C.text,
		}, backCard)
		label({
			Position = UDim2.fromOffset(42, 38),
			Size = UDim2.new(1, -50, 0, 14),
			Text = "Up a folder",
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
		}, backCard)
		backCard.MouseButton1Click:Connect(function()
			self.Store:SetActiveFolder(parentId)
		end)
	end

	if #orderedNodes == 0 then
		label({
			LayoutOrder = cardOrder + 1,
			Size = UDim2.fromOffset(320, 60),
			Text = self.workspaceFilter ~= "" and ('No files matching "' .. self.workspaceFilter .. '"')
				or "This folder is empty. Click Create File + to add a script.",
			TextSize = 12,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, self.WsScroller)
	else
		local activeFileId = self.Store.data.ActiveFileId
		for idx, node in orderedNodes do
			cardOrder = cardOrder + 1
			local isFolder = node.Type == "folder"
			local isCurrent = (not isFolder) and (node.Id == activeFileId)

			local card = create("Frame", {
				Name = "WsCard_" .. node.Name,
				LayoutOrder = cardOrder,
				Size = UDim2.fromOffset(228, 76),
				BackgroundColor3 = C.cardSecondary,
				BorderSizePixel = 0,
			}, self.WsScroller)
			corner(card, 13)
			local cStroke = stroke(card, isCurrent and C.borderFocus or C.border, 1, 0)

			local hit = create("TextButton", {
				Name = "Hit",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 2,
			}, card)

			makeFileBadge(card, isFolder, node.Name, UDim2.new(0, 16, 0.5, 0))

			label({
				Position = UDim2.fromOffset(58, 19),
				Size = UDim2.new(1, -98, 0, 18),
				Text = node.Name,
				TextSize = 12,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
			}, card)

			local subText
			if isFolder then
				local subCount = #self.Store:GetChildren(proj.Id, node.Id)
				subText = string.format("Folder — %d item%s", subCount, subCount == 1 and "" or "s")
			else
				local kindName = Util.fileKind(node.Name)
				subText = kindName .. " — " .. (node.Modified and "Modified" or "Saved")
			end
			label({
				Position = UDim2.fromOffset(58, 39),
				Size = UDim2.new(1, -98, 0, 15),
				Text = subText,
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = node.Modified and C.yellow or C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
			}, card)

			-- Right save indicator circle (matches bright green checkmark circle on active item in reference!)
			local ind = create("Frame", {
				Name = "SaveIndicator",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = isFolder and C.card
					or (node.Modified and C.yellowTint or ((isCurrent or idx == 1) and C.green or C.card)),
				BorderSizePixel = 0,
				ZIndex = 3,
			}, card)
			corner(ind, 999)
			if isFolder then
				stroke(ind, C.border, 1, 0)
				Icons.create(ind, "chevright", 9, C.secondary, UDim2.fromScale(0.5, 0.5), 4)
			elseif node.Modified then
				stroke(ind, C.yellow, 1, 0.1)
				local dot = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(6, 6),
					BackgroundColor3 = C.yellow,
					BorderSizePixel = 0,
					ZIndex = 4,
				}, ind)
				corner(dot, 999)
			elseif isCurrent or idx == 1 then
				Icons.create(ind, "check", 9, C.black, UDim2.fromScale(0.5, 0.5), 4)
			else
				stroke(ind, C.border, 1, 0)
				Icons.create(ind, "check", 8, C.muted, UDim2.fromScale(0.5, 0.5), 4)
			end

			-- Micro hover rename/delete buttons
			local hoverBar = create("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -6, 0, 5),
				Size = UDim2.fromOffset(38, 18),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 6,
			}, card)
			hlist(hoverBar, 2, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

			local function microBtn(iconKey, hColor, onClick)
				local mb = create("TextButton", {
					Size = UDim2.fromOffset(17, 17),
					BackgroundColor3 = C.card,
					AutoButtonColor = false,
					Text = "",
					ZIndex = 7,
				}, hoverBar)
				corner(mb, 5)
				stroke(mb, C.border, 1, 0)
				local ic = Icons.create(mb, iconKey, 9, C.secondary, UDim2.fromScale(0.5, 0.5), 8)
				mb.MouseEnter:Connect(function()
					ic.setColor(hColor, T.Fast)
				end)
				mb.MouseLeave:Connect(function()
					ic.setColor(C.secondary, T.Fast)
				end)
				mb.MouseButton1Click:Connect(onClick)
			end

			microBtn("edit", C.text, function()
				self.modals.renameNode(proj.Id, node.Id)
			end)
			microBtn("trash", C.red, function()
				self.modals.deleteNode(proj.Id, node.Id)
			end)

			card.MouseEnter:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.cardHover })
				tween(cStroke, T.Fast, { Color = C.blue })
				hoverBar.Visible = true
			end)
			card.MouseLeave:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.cardSecondary })
				tween(cStroke, T.Fast, { Color = isCurrent and C.borderFocus or C.border })
				hoverBar.Visible = false
			end)

			hit.MouseButton1Click:Connect(function()
				if isFolder then
					self.Store:SetActiveFolder(node.Id)
				else
					self:OpenFile(proj.Id, node.Id)
				end
			end)
		end
	end

	-- Bottom telemetry ruler ticks
	local pStats = self.Store:GetProjectStats(proj.Id)
	local s = self.Store:GetSettings()
	local ticks = {
		proj.Name,
		string.format("%d files", pStats.files),
		string.format("%d folders", pStats.folders),
		string.format("%d lines", pStats.lines),
		Util.formatBytes(pStats.bytes),
		s.AutoSave and "Auto-save ON" or "Auto-save OFF",
		"Saved " .. Util.formatClock(self.Store.data.LastSavedAt),
	}
	for i, lbl in self.WsRulerTicks do
		lbl.Text = ticks[i] or ""
	end
end

-- ============================================================================
-- PAGE 2: SCRIPT LIBRARY (Integrated Multi-Tab Luau Code Editor)
-- ============================================================================
function Dashboard:_buildLibraryPage()
	local page = create("Frame", {
		Name = "Page_library",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.library = page

	self.Editor = Editor.new(page, {
		store = self.Store,
		notify = function(cfg)
			self:Notify(cfg)
		end,
		modals = self.modals,
	})
	self.maid:Give(self.Editor)
end

-- ============================================================================
-- PAGE 3: PROJECTS MANAGER
-- ============================================================================
function Dashboard:_buildProjectsPage()
	local page = create("Frame", {
		Name = "Page_projects",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.projects = page

	local card = Util.card(page, {
		Name = "ProjectsManagerCard",
		Size = UDim2.fromScale(1, 1),
	}, Theme.Radius.Card)
	padding(card, 20, 22, 18, 22)

	local top = create("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
	}, card)
	label({
		Size = UDim2.new(1, -260, 0, 20),
		Text = "Projects",
		TextSize = 16,
		Font = F.Bold,
		TextColor3 = C.text,
	}, top)
	label({
		Position = UDim2.fromOffset(0, 21),
		Size = UDim2.new(1, -260, 0, 14),
		Text = "Manage multi-file Luau projects, status tags, and JSON import/export.",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.secondary,
	}, top)

	local actions = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(250, 32),
		BackgroundTransparency = 1,
	}, top)
	hlist(actions, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)
	makePill(actions, {
		Order = 1,
		Width = 104,
		Height = 32,
		Text = "Import",
		RightIcon = "upload",
		RightIconSize = 11,
		RightPad = 24,
		OnClick = function()
			self.modals.importData()
		end,
	})
	makePill(actions, {
		Order = 2,
		Width = 132,
		Height = 32,
		Text = "New Project",
		Bg = C.blue,
		HoverBg = C.blue,
		Border = C.blue,
		TextColor = C.pureWhite,
		RightIcon = "plus",
		RightIconColor = C.pureWhite,
		RightIconSize = 11,
		RightPad = 24,
		OnClick = function()
			self.modals.createProject()
		end,
	})

	create("Frame", {
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, card)

	self.ProjectsPageList = create("ScrollingFrame", {
		Name = "ProjectsGrid",
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 1, -62),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, card)
	list(self.ProjectsPageList, 10)
end

function Dashboard:_refreshProjectsPage()
	Util.clearChildren(self.ProjectsPageList, true)
	local activeProj = self.Store:GetActiveProject()
	local statusCycle = { Active = "In Progress", ["In Progress"] = "Completed", Completed = "Draft", Draft = "Archived", Archived = "Active" }

	for idx, proj in self.Store:GetProjects() do
		local isActive = activeProj and proj.Id == activeProj.Id
		local pStats = self.Store:GetProjectStats(proj.Id)
		local avStyle = AVATAR_STYLES[proj.Color] or AVATAR_STYLES.blue
		local stStyle = STATUS_STYLES[proj.Status] or STATUS_STYLES.Active

		local item = create("Frame", {
			Name = "ProjectItem_" .. proj.Id,
			LayoutOrder = idx,
			Size = UDim2.new(1, 0, 0, 74),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, self.ProjectsPageList)
		corner(item, 14)
		stroke(item, isActive and C.blue or C.border, 1, 0)
		padding(item, 0, 16, 0, 16)

		local av = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(40, 40),
			BackgroundColor3 = avStyle.bg,
			BorderSizePixel = 0,
		}, item)
		corner(av, 999)
		stroke(av, avStyle.fg, 1, 0.5)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = string.upper(string.sub(proj.Name, 1, 2)),
			TextSize = 12,
			Font = F.Bold,
			TextColor3 = avStyle.fg,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, av)

		label({
			Position = UDim2.fromOffset(54, 16),
			Size = UDim2.new(0.4, -60, 0, 20),
			Text = proj.Name .. (isActive and "  •  Active" or ""),
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, item)
		label({
			Position = UDim2.fromOffset(54, 38),
			Size = UDim2.new(0.4, -60, 0, 16),
			Text = string.format(
				"%s  •  %d files  •  %d folders  •  %d lines",
				proj.Description or "Luau project",
				pStats.files,
				pStats.folders,
				pStats.lines
			),
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, item)

		-- Status toggle badge
		local stBtn = create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.56, 0, 0.5, 0),
			Size = UDim2.fromOffset(92, 26),
			BackgroundColor3 = stStyle.bg,
			AutoButtonColor = false,
			Text = proj.Status,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = stStyle.fg,
			BorderSizePixel = 0,
		}, item)
		corner(stBtn, 7)
		stBtn.MouseButton1Click:Connect(function()
			local nextSt = statusCycle[proj.Status] or "Active"
			self.Store:SetProjectStatus(proj.Id, nextSt)
		end)

		local btns = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(296, 30),
			BackgroundTransparency = 1,
		}, item)
		hlist(btns, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

		makePill(btns, {
			Order = 1,
			Width = 86,
			Height = 28,
			Text = "Open Editor",
			TextSize = 10,
			Bg = C.blueTint,
			HoverBg = C.blue,
			Border = C.blue,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				self.Store:SetActiveProject(proj.Id)
				local firstFile = self.Store:GetChildren(proj.Id, nil)[1]
				if firstFile and firstFile.Type == "file" then
					self:OpenFile(proj.Id, firstFile.Id)
				else
					self:Navigate("library")
				end
			end,
		})
		makePill(btns, {
			Order = 2,
			Width = 68,
			Height = 28,
			Text = "Export",
			TextSize = 10,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				local json = self.Store:ExportProject(proj.Id)
				if json then
					self.modals.exportData(proj.Name .. ".json", json)
				end
			end,
		})
		makePill(btns, {
			Order = 3,
			Width = 66,
			Height = 28,
			Text = "Rename",
			TextSize = 10,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				self.modals.renameProject(proj.Id)
			end,
		})
		makePill(btns, {
			Order = 4,
			Width = 28,
			Height = 28,
			CenterIcon = "trash",
			CenterIconColor = C.red,
			CenterIconSize = 11,
			OnClick = function()
				self.modals.deleteProject(proj.Id)
			end,
		})
	end
end

-- ============================================================================
-- PAGE 4: TEMPLATES LIBRARY (With Live Syntax-Highlighted Preview)
-- ============================================================================
function Dashboard:_buildTemplatesPage()
	local page = create("Frame", {
		Name = "Page_templates",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.templates = page

	local left = Util.card(page, {
		Name = "TemplatesListCard",
		Size = UDim2.new(0, 420, 1, 0),
	}, Theme.Radius.Card)
	padding(left, 18, 16, 16, 16)

	label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Script Templates",
		TextSize = 15,
		Font = F.Bold,
		TextColor3 = C.text,
	}, left)

	local filterBar = create("Frame", {
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
	}, left)
	hlist(filterBar, 6)
	self.TemplateFilterPills = {}
	for i, cat in { "All", "Client", "Server", "Module", "Config" } do
		local p = makePill(filterBar, {
			Order = i,
			Width = cat == "All" and 48 or 66,
			Height = 26,
			Text = cat,
			TextSize = 10,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				self.templateCategory = cat
				self:_refreshTemplatesPage()
			end,
		})
		self.TemplateFilterPills[cat] = p
	end

	self.TemplateCards = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 72),
		Size = UDim2.new(1, 0, 1, -72),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, left)
	list(self.TemplateCards, 8)

	-- Right preview panel
	local right = Util.card(page, {
		Name = "TemplatePreviewCard",
		Position = UDim2.fromOffset(432, 0),
		Size = UDim2.new(1, -432, 1, 0),
	}, Theme.Radius.Card)
	padding(right, 18, 20, 18, 20)

	self.TplPreviewTitle = label({
		Size = UDim2.new(1, -150, 0, 22),
		Text = "Select a template",
		TextSize = 15,
		Font = F.Bold,
		TextColor3 = C.text,
	}, right)
	self.TplPreviewDesc = label({
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, -150, 0, 16),
		Text = "",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, right)

	local useBtn = makePill(right, {
		Name = "UseTemplateBtn",
		Width = 136,
		Height = 32,
		Text = "Use Template",
		Bg = C.blue,
		HoverBg = C.blue,
		Border = C.blue,
		TextColor = C.pureWhite,
		RightIcon = "plus",
		RightIconColor = C.pureWhite,
		RightIconSize = 10,
		RightPad = 22,
		OnClick = function()
			local tpl = Templates.GetById(self.selectedTemplateId)
			local proj = self.Store:GetActiveProject()
			if not tpl or not proj then
				return
			end
			local folderId = self.Store:GetActiveFolderId()
			local baseName = tpl.DefaultFile
			local file, err = self.Store:CreateFile(proj.Id, folderId, baseName, tpl.Content)
			if not file then
				-- Auto-suffix if filename already exists
				local stem, ext = string.match(baseName, "^([^%.]+)(%.+.+)$")
				local alt = (stem or "Script") .. "_" .. tostring(Util.now() % 1000) .. (ext or ".lua")
				file, err = self.Store:CreateFile(proj.Id, folderId, alt, tpl.Content)
			end
			if not file then
				self:Notify({ Title = "Template Error", Content = err, Type = "error" })
				return
			end
			self:OpenFile(proj.Id, file.Id)
			self:Notify({ Title = "Template Added", Content = file.Name .. " created in " .. proj.Name, Type = "success", Duration = 2 })
		end,
	})
	useBtn.Button.AnchorPoint = Vector2.new(1, 0)
	useBtn.Button.Position = UDim2.new(1, 0, 0, 2)

	local codeBoxWrap = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 1, -56),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, right)
	corner(codeBoxWrap, 12)
	stroke(codeBoxWrap, C.borderSubtle, 1, 0)
	padding(codeBoxWrap, 14, 16, 14, 16)

	self.TplPreviewCode = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = F.Code,
		TextSize = 12,
		RichText = true,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Text = "",
	}, codeBoxWrap)
end

function Dashboard:_refreshTemplatesPage()
	for cat, p in self.TemplateFilterPills do
		local on = cat == self.templateCategory
		p.Button.BackgroundColor3 = on and C.blueTint or C.cardSecondary
		p.Stroke.Color = on and C.blue or C.border
		p.Label.TextColor3 = on and C.text or C.secondary
	end

	Util.clearChildren(self.TemplateCards, true)
	local catColors = { Client = C.blue, Server = C.green, Module = C.textSoft, Config = C.yellow }
	local order = 0
	for _, tpl in Templates.List do
		if self.templateCategory == "All" or tpl.Category == self.templateCategory then
			order = order + 1
			local active = tpl.Id == self.selectedTemplateId
			local item = create("TextButton", {
				LayoutOrder = order,
				Size = UDim2.new(1, 0, 0, 68),
				BackgroundColor3 = active and C.hover or C.cardSecondary,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, self.TemplateCards)
			corner(item, 12)
			stroke(item, active and C.blue or C.border, 1, 0)
			padding(item, 12, 14, 12, 14)

			label({
				Size = UDim2.new(1, -74, 0, 18),
				Text = tpl.Name,
				TextSize = 12,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, item)
			local tag = create("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.fromOffset(60, 18),
				BackgroundColor3 = C.card,
				BorderSizePixel = 0,
			}, item)
			corner(tag, 5)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = tpl.Category,
				TextSize = 9,
				Font = F.Medium,
				TextColor3 = catColors[tpl.Category] or C.secondary,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, tag)
			label({
				Position = UDim2.fromOffset(0, 22),
				Size = UDim2.new(1, 0, 0, 24),
				Text = tpl.Description,
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.secondary,
				TextWrapped = true,
			}, item)

			item.MouseButton1Click:Connect(function()
				self.selectedTemplateId = tpl.Id
				self:_refreshTemplatesPage()
			end)
		end
	end

	local selected = Templates.GetById(self.selectedTemplateId) or Templates.List[1]
	if selected then
		self.TplPreviewTitle.Text = selected.Name .. "  (" .. selected.DefaultFile .. ")"
		self.TplPreviewDesc.Text = selected.Description
		self.TplPreviewCode.Text = Highlighter.Format(selected.Content, self.Store:GetSettings().SyntaxHighlight)
	end
end

-- ============================================================================
-- PAGE 5: ANALYTICS
-- ============================================================================
function Dashboard:_buildAnalyticsPage()
	local page = create("Frame", {
		Name = "Page_analytics",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.analytics = page

	-- Top 4 metric tiles
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 112),
		BackgroundTransparency = 1,
	}, page)
	self.AnalyticsTiles = {}
	local defs = {
		{ key = "files", title = "Total Scripts", icon = "file", color = C.blue },
		{ key = "lines", title = "Lines of Code", icon = "code", color = C.green },
		{ key = "bytes", title = "Workspace Size", icon = "database", color = C.yellow },
		{ key = "edits", title = "Recorded Edits", icon = "pulse", color = C.red },
	}
	for i, d in defs do
		local tile = Util.card(row, {
			Position = UDim2.new((i - 1) / 4, i == 1 and 0 or 6, 0, 0),
			Size = UDim2.new(0.25, (i == 1 or i == 4) and -6 or -12, 1, 0),
		}, Theme.Radius.Card)
		padding(tile, 16, 18, 14, 18)
		makeIconChip(tile, d.icon, 24, 12, d.color, UDim2.fromOffset(0, 0))
		label({
			Position = UDim2.fromOffset(32, 0),
			Size = UDim2.new(1, -32, 0, 24),
			Text = d.title,
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.secondary,
		}, tile)
		self.AnalyticsTiles[d.key] = label({
			Position = UDim2.fromOffset(0, 42),
			Size = UDim2.new(1, 0, 0, 32),
			Text = "0",
			TextSize = 26,
			Font = F.Bold,
			TextColor3 = C.text,
		}, tile)
	end

	-- Left: Largest scripts & distribution
	local distCard = Util.card(page, {
		Position = UDim2.fromOffset(0, 124),
		Size = UDim2.new(0.56, -6, 1, -124),
	}, Theme.Radius.Card)
	padding(distCard, 18, 20, 18, 20)
	label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Scripts by Size",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
	}, distCard)
	self.AnalyticsFilesList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, distCard)
	list(self.AnalyticsFilesList, 8)

	-- Right: Activity log feed
	local logCard = Util.card(page, {
		Position = UDim2.new(0.56, 6, 0, 124),
		Size = UDim2.new(0.44, -6, 1, -124),
	}, Theme.Radius.Card)
	padding(logCard, 18, 20, 18, 20)
	label({
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Activity Feed",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
	}, logCard)
	self.AnalyticsLogList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, logCard)
	list(self.AnalyticsLogList, 6)
end

function Dashboard:_refreshAnalyticsPage()
	local stats = self.Store:GetStats()
	self.AnalyticsTiles.files.Text = tostring(stats.totalFiles)
	self.AnalyticsTiles.lines.Text = tostring(stats.totalLines)
	self.AnalyticsTiles.bytes.Text = Util.formatBytes(stats.totalBytes)
	self.AnalyticsTiles.edits.Text = tostring(stats.totalEdits)

	Util.clearChildren(self.AnalyticsFilesList, true)
	local sorted = table.clone(stats.recentFiles)
	table.sort(sorted, function(a, b)
		return a.Lines > b.Lines
	end)
	local maxLines = sorted[1] and math.max(1, sorted[1].Lines) or 1
	for i, f in sorted do
		local _, _, col = Util.fileKind(f.Name)
		local row = create("TextButton", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, self.AnalyticsFilesList)
		corner(row, 10)
		padding(row, 8, 12, 8, 12)
		label({
			Size = UDim2.new(0.65, 0, 0, 16),
			Text = f.Name .. "  (" .. f.ProjectName .. ")",
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.new(0.35, 0, 0, 16),
			Text = string.format("%d lines • %s", f.Lines, Util.formatBytes(f.Bytes)),
			TextSize = 10,
			Font = F.Code,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, row)
		local track = create("Frame", {
			Position = UDim2.fromOffset(0, 23),
			Size = UDim2.new(1, 0, 0, 5),
			BackgroundColor3 = C.card,
			BorderSizePixel = 0,
		}, row)
		corner(track, 3)
		local fill = create("Frame", {
			Size = UDim2.fromScale(math.clamp(f.Lines / maxLines, 0.05, 1), 1),
			BackgroundColor3 = col,
			BorderSizePixel = 0,
		}, track)
		corner(fill, 3)
		row.MouseButton1Click:Connect(function()
			self:OpenFile(f.ProjectId, f.FileId)
		end)
	end

	Util.clearChildren(self.AnalyticsLogList, true)
	for i, ev in stats.activity do
		local item = create("Frame", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, self.AnalyticsLogList)
		corner(item, 10)
		padding(item, 6, 12, 6, 12)
		local dotCol = ev.Action == "delete" and C.red
			or ((ev.Action == "save" or ev.Action == "autosave") and C.green or C.blue)
		local d = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = dotCol,
			BorderSizePixel = 0,
		}, item)
		corner(d, 999)
		label({
			Position = UDim2.fromOffset(14, 2),
			Size = UDim2.new(1, -86, 0, 15),
			Text = string.upper(string.sub(ev.Action, 1, 1)) .. string.sub(ev.Action, 2) .. " • " .. ev.Label,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, item)
		label({
			Position = UDim2.fromOffset(14, 17),
			Size = UDim2.new(1, -86, 0, 12),
			Text = ev.Project or "",
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.muted,
		}, item)
		label({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(68, 16),
			Text = Util.formatTimeAgo(ev.Timestamp),
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, item)
	end
end

-- ============================================================================
-- PAGE 6: SETTINGS
-- ============================================================================
function Dashboard:_buildSettingsPage()
	local page = create("Frame", {
		Name = "Page_settings",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.settings = page

	local scroller = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, page)
	list(scroller, 12)

	local function makeSection(order, titleText, descText)
		local card = Util.card(scroller, {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, Theme.Radius.Card)
		padding(card, 18, 22, 18, 22)
		list(card, 10)
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 20),
			Text = titleText,
			TextSize = 14,
			Font = F.Bold,
			TextColor3 = C.text,
		}, card)
		if descText then
			label({
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 14),
				Text = descText,
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.secondary,
			}, card)
		end
		return card
	end

	local function addToggleRow(parent, order, title, desc, settingKey)
		local row = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, parent)
		corner(row, 11)
		padding(row, 0, 14, 0, 14)
		label({
			Position = UDim2.fromOffset(0, 9),
			Size = UDim2.new(1, -66, 0, 16),
			Text = title,
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.text,
		}, row)
		label({
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, -66, 0, 13),
			Text = desc,
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.secondary,
		}, row)
		local track = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(42, 24),
			BackgroundColor3 = C.selected,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, row)
		corner(track, 999)
		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
		}, track)
		corner(knob, 999)
		local function sync(anim)
			local val = self.Store:GetSettings()[settingKey] == true
			tween(track, anim and T.Fast or nil, { BackgroundColor3 = val and C.green or C.selected })
			tween(knob, anim and T.Fast or nil, {
				Position = val and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			})
		end
		sync(false)
		track.MouseButton1Click:Connect(function()
			local nextVal = not (self.Store:GetSettings()[settingKey] == true)
			self.Store:UpdateSetting(settingKey, nextVal)
			sync(true)
		end)
		return sync
	end

	local function addStepperRow(parent, order, title, desc, settingKey, minVal, maxVal, step, suffix)
		local row = create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, parent)
		corner(row, 11)
		padding(row, 0, 14, 0, 14)
		label({
			Position = UDim2.fromOffset(0, 9),
			Size = UDim2.new(1, -130, 0, 16),
			Text = title,
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.text,
		}, row)
		label({
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, -130, 0, 13),
			Text = desc,
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.secondary,
		}, row)
		local ctrl = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(112, 28),
			BackgroundTransparency = 1,
		}, row)
		hlist(ctrl, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)
		local valLbl
		local function sync()
			local v = self.Store:GetSettings()[settingKey] or minVal
			valLbl.Text = tostring(v) .. (suffix or "")
		end
		makePill(ctrl, {
			Order = 1,
			Width = 28,
			Height = 26,
			Text = "-",
			Bg = C.card,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				local cur = tonumber(self.Store:GetSettings()[settingKey]) or minVal
				self.Store:UpdateSetting(settingKey, math.clamp(cur - step, minVal, maxVal))
				sync()
			end,
		})
		valLbl = label({
			LayoutOrder = 2,
			Size = UDim2.fromOffset(42, 26),
			Text = "",
			TextSize = 11,
			Font = F.Code,
			TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, ctrl)
		makePill(ctrl, {
			Order = 3,
			Width = 28,
			Height = 26,
			Text = "+",
			Bg = C.card,
			Align = Enum.TextXAlignment.Center,
			LeftPad = 0,
			RightPad = 0,
			OnClick = function()
				local cur = tonumber(self.Store:GetSettings()[settingKey]) or minVal
				self.Store:UpdateSetting(settingKey, math.clamp(cur + step, minVal, maxVal))
				sync()
			end,
		})
		sync()
		return sync
	end

	self._settingSyncs = {}
	local edSec = makeSection(1, "Editor & Syntax", "Configure the integrated Luau editor experience.")
	table.insert(self._settingSyncs, addToggleRow(edSec, 3, "Luau Syntax Highlighting", "Colorize keywords, strings, numbers, builtins, and comments.", "SyntaxHighlight"))
	table.insert(self._settingSyncs, addToggleRow(edSec, 4, "Line Numbers Gutter", "Display synchronized line numbers alongside the editor.", "LineNumbers"))
	table.insert(self._settingSyncs, addStepperRow(edSec, 5, "Editor Font Size", "Monospace code text size inside the editor.", "FontSize", 10, 18, 1, "px"))

	local saveSec = makeSection(2, "Auto-Save & Persistence", "Active storage backend: " .. self.Store:GetBackendName())
	table.insert(self._settingSyncs, addToggleRow(saveSec, 3, "Auto-Save", "Automatically persist modified scripts after you stop typing.", "AutoSave"))
	table.insert(self._settingSyncs, addStepperRow(saveSec, 4, "Auto-Save Interval", "Debounce wait time before auto-saving changes.", "AutoSaveInterval", 1, 30, 1, "s"))

	local dataSec = makeSection(3, "Workspace Backup & Data", "Export, import, or reset your complete Lunor Hub workspace.")
	local btnRow = create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
	}, dataSec)
	hlist(btnRow, 8)
	makePill(btnRow, {
		Order = 1,
		Width = 148,
		Height = 32,
		Text = "Export Workspace",
		RightIcon = "download",
		RightPad = 24,
		OnClick = function()
			self.modals.exportData("LunorHub_Workspace.json", self.Store:ExportWorkspace())
		end,
	})
	makePill(btnRow, {
		Order = 2,
		Width = 148,
		Height = 32,
		Text = "Import Workspace",
		RightIcon = "upload",
		RightPad = 24,
		OnClick = function()
			self.modals.importData()
		end,
	})
	makePill(btnRow, {
		Order = 3,
		Width = 122,
		Height = 32,
		Text = "Save All Now",
		Bg = C.blueTint,
		HoverBg = C.blue,
		Border = C.blue,
		Align = Enum.TextXAlignment.Center,
		LeftPad = 0,
		RightPad = 0,
		OnClick = function()
			local n = self.Store:SaveAll()
			self:Notify({ Title = "Saved", Content = string.format("%d file(s) saved.", n), Type = "success", Duration = 2 })
		end,
	})
	makePill(btnRow, {
		Order = 4,
		Width = 128,
		Height = 32,
		Text = "Reset Defaults",
		Bg = C.redTint,
		HoverBg = C.red,
		Border = C.red,
		TextColor = C.red,
		Align = Enum.TextXAlignment.Center,
		LeftPad = 0,
		RightPad = 0,
		OnClick = function()
			self.Store:ResetDefaults()
			self:Notify({ Title = "Workspace Reset", Content = "Restored default Lunor Hub projects.", Type = "warning", Duration = 3 })
		end,
	})
end

-- ============================================================================
-- PAGE 7: SUPPORT & DOCUMENTATION
-- ============================================================================
function Dashboard:_buildSupportPage()
	local page = create("Frame", {
		Name = "Page_support",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.PageHost)
	self.pages.support = page

	local card = Util.card(page, {
		Size = UDim2.fromScale(1, 1),
	}, Theme.Radius.Card)
	padding(card, 22, 24, 22, 24)
	list(card, 14)

	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 24),
		Text = "Lunor Hub — Reference & Support",
		TextSize = 16,
		Font = F.Bold,
		TextColor3 = C.text,
	}, card)

	local items = {
		{ title = "Toggle Visibility", desc = "Press RightShift (or your configured ToggleKey) at any time to show or hide Lunor Hub." },
		{ title = "File Naming Conventions", desc = "Use .client.lua for LocalScripts, .server.lua for ServerScripts, .lua for ModuleScripts, and .json for configs." },
		{ title = "Nested Folders", desc = "Create nested folders inside any project from the Dashboard workspace bar or the Script Library explorer." },
		{ title = "Persistent Storage", desc = "Current backend: " .. self.Store:GetBackendName() .. ". Supports custom adapters, plugin settings, file-system hooks, session attributes, and JSON export/import." },
		{ title = "Standalone Bundle URL", desc = "https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua" },
		{ title = "Classic Library API", desc = "Full backwards compatibility preserved for Library:CreateWindow, AddNav, AddGroup, AddTab, AddSection, and all controls." },
	}
	for i, info in items do
		local row = create("Frame", {
			LayoutOrder = i + 1,
			Size = UDim2.new(1, 0, 0, 58),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, card)
		corner(row, 12)
		stroke(row, C.borderSubtle, 1, 0)
		padding(row, 10, 16, 10, 16)
		label({
			Size = UDim2.new(1, 0, 0, 17),
			Text = info.title,
			TextSize = 12,
			Font = F.Bold,
			TextColor3 = C.text,
		}, row)
		label({
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, 16),
			Text = info.desc,
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
	end
end

-- ============================================================================
-- PUBLIC CONTROLLER API
-- ============================================================================
function Dashboard:Navigate(pageId)
	if not self.pages[pageId] then
		return false
	end
	self:_closePopovers()
	self.activePage = pageId
	for id, frame in self.pages do
		frame.Visible = (id == pageId)
	end
	for _, entry in self.navButtons do
		self:_styleNavButton(entry)
	end

	local titles = {
		dashboard = nil,
		library = "Script Library",
		projects = "Projects",
		templates = "Templates",
		analytics = "Analytics",
		settings = "Settings",
		support = "Support",
	}
	local sub = titles[pageId]
	if sub then
		self.HeaderTitle.Text = string.format(
			'%s  <font color="#555555">/</font>  <font color="#858585" size="14">%s</font>',
			Util.escape(self.Greeting),
			Util.escape(sub)
		)
	else
		self.HeaderTitle.Text = Util.escape(self.Greeting)
	end

	self:Refresh()
	self.NavChanged:Fire(pageId)
	return true
end

function Dashboard:OpenFile(projectId, fileId)
	local ok = self.Editor:OpenFile(projectId, fileId)
	if ok then
		self:Navigate("library")
	end
	return ok
end

function Dashboard:Refresh()
	self:_refreshDashboardStats()
	self:_refreshRecentProjects()
	self:_refreshWorkspaceCards()
	if self.activePage == "library" then
		self.Editor:Refresh()
	elseif self.activePage == "projects" then
		self:_refreshProjectsPage()
	elseif self.activePage == "templates" then
		self:_refreshTemplatesPage()
	elseif self.activePage == "analytics" then
		self:_refreshAnalyticsPage()
	elseif self.activePage == "settings" and self._settingSyncs then
		for _, sync in self._settingSyncs do
			sync(false)
		end
	end
end

function Dashboard:Notify(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
	self.notifyCounter = self.notifyCounter + 1
	local duration = cfg.Duration or 3.5
	local tone = C.blue
	if cfg.Type == "error" then
		tone = C.red
	elseif cfg.Type == "success" then
		tone = C.green
	elseif cfg.Type == "warning" then
		tone = C.yellow
	end

	table.insert(self.notifications, 1, {
		Title = cfg.Title or "Notification",
		Content = cfg.Content or "",
		Type = cfg.Type or "info",
		Timestamp = Util.now(),
	})
	while #self.notifications > 25 do
		table.remove(self.notifications)
	end
	if self._openPopover ~= "notifications" then
		self.unreadCount = self.unreadCount + 1
		self.UnreadDot.Visible = true
	else
		self:_rebuildNotifPopover()
	end

	local wrapper = create("Frame", {
		Name = "Toast",
		LayoutOrder = self.notifyCounter,
		Size = UDim2.fromOffset(290, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 91,
	}, self.NotifyHolder)

	local card = create("Frame", {
		Name = "Card",
		Position = UDim2.fromOffset(320, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 92,
	}, wrapper)
	corner(card, 12)
	stroke(card, C.borderFocus, 1, 0)
	padding(card, 11, 14, 13, 14)
	list(card, 3)

	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Title or "Notification",
		TextSize = 12,
		Font = F.Bold,
		TextColor3 = C.text,
		TextWrapped = true,
		ZIndex = 93,
	}, card)

	if cfg.Content and cfg.Content ~= "" then
		label({
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = cfg.Content,
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextWrapped = true,
			ZIndex = 93,
		}, card)
	end

	local bar = create("Frame", {
		Name = "Progress",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = tone,
		BorderSizePixel = 0,
		ZIndex = 94,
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
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 95,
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

function Dashboard:SetVisible(visible)
	self.Gui.Enabled = visible == true
end

function Dashboard:Toggle()
	self:SetVisible(not self.Gui.Enabled)
end

function Dashboard:Destroy()
	self.maid:Destroy()
	self.Gui:Destroy()
end

return Dashboard
