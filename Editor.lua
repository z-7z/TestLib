local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)
local Highlighter = require(script.Parent.Highlighter)

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween
local create, corner, stroke, padding, list, hlist, label, tween =
	Util.create, Util.corner, Util.stroke, Util.padding, Util.list, Util.hlist, Util.label, Util.tween

local Editor = {}
Editor.__index = Editor

local function makePillButton(parent, cfg)
	local btn = create("TextButton", {
		Name = cfg.Name or "Btn",
		LayoutOrder = cfg.Order or 1,
		Size = cfg.Size or UDim2.fromOffset(cfg.Width or 74, cfg.Height or 28),
		BackgroundColor3 = cfg.Bg or C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = cfg.ZIndex or 3,
	}, parent)
	corner(btn, cfg.Radius or 14)
	local bStroke = stroke(btn, cfg.Border or C.border, 1, 0)

	local iconObj
	if cfg.Icon then
		local ix = cfg.Text and UDim2.new(0, 14, 0.5, 0) or UDim2.fromScale(0.5, 0.5)
		iconObj = Icons.create(btn, cfg.Icon, cfg.IconSize or 12, cfg.TextColor or C.textSoft, ix, (cfg.ZIndex or 3) + 1)
	end

	local lbl
	if cfg.Text then
		lbl = label({
			Position = cfg.Icon and UDim2.fromOffset(25, 0) or UDim2.fromOffset(0, 0),
			Size = cfg.Icon and UDim2.new(1, -30, 1, 0) or UDim2.fromScale(1, 1),
			Text = cfg.Text,
			TextSize = cfg.TextSize or 11,
			Font = cfg.Font or F.Medium,
			TextColor3 = cfg.TextColor or C.textSoft,
			TextXAlignment = cfg.Icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
			ZIndex = (cfg.ZIndex or 3) + 1,
		}, btn)
	end

	btn.MouseEnter:Connect(function()
		tween(btn, T.Fast, { BackgroundColor3 = cfg.HoverBg or C.cardHover })
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, T.Fast, { BackgroundColor3 = cfg.Bg or C.cardSecondary })
	end)
	if cfg.OnClick then
		btn.MouseButton1Click:Connect(cfg.OnClick)
	end

	return { Button = btn, Stroke = bStroke, Label = lbl, Icon = iconObj }
end

function Editor.new(parent, ctx)
	local self = setmetatable({}, Editor)
	self.store = ctx.store
	self.notify = ctx.notify
	self.modals = ctx.modals
	self.maid = Util.Maid.new()
	self.expanded = { dir_modules = true, dir_components = true, dir_server = true }
	self.searchQuery = ""
	self.activeProjectId = nil
	self.activeFileId = nil
	self._syncingText = false
	self._projectMenuOpen = false

	local root = create("Frame", {
		Name = "EditorView",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, parent)
	self.Root = root

	-- LEFT PANEL: Project & Nested Folder Explorer
	local explorer = Util.card(root, {
		Name = "ExplorerCard",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 250, 1, 0),
		ClipsDescendants = true,
	}, Theme.Radius.Card)
	self.Explorer = explorer

	-- Explorer top header
	local expHead = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
	}, explorer)
	padding(expHead, 12, 12, 6, 12)

	local projBtn = create("TextButton", {
		Name = "ProjectPicker",
		Size = UDim2.new(1, -68, 0, 30),
		BackgroundColor3 = C.cardSecondary,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, expHead)
	corner(projBtn, 15)
	stroke(projBtn, C.border, 1, 0)
	Icons.create(projBtn, "layers", 13, C.blue, UDim2.new(0, 15, 0.5, 0), 3)
	self.ProjLabel = label({
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Text = "Project",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, projBtn)
	Icons.create(projBtn, "chevdown", 10, C.secondary, UDim2.new(1, -14, 0.5, 0), 3)

	makePillButton(expHead, {
		Name = "NewFile",
		Size = UDim2.fromOffset(28, 28),
		Icon = "fileplus",
		IconSize = 13,
		OnClick = function()
			local proj = self.store:GetActiveProject()
			if proj then
				self.modals.createFile(proj.Id, self.store:GetActiveFolderId(), function(file)
					self:OpenFile(proj.Id, file.Id)
				end)
			end
		end,
	}).Button.Position = UDim2.new(1, -60, 0, 1)

	makePillButton(expHead, {
		Name = "NewFolder",
		Size = UDim2.fromOffset(28, 28),
		Icon = "folderplus",
		IconSize = 13,
		OnClick = function()
			local proj = self.store:GetActiveProject()
			if proj then
				self.modals.createFolder(proj.Id, self.store:GetActiveFolderId(), function(folder)
					self.expanded[folder.Id] = true
					self:Refresh()
				end)
			end
		end,
	}).Button.Position = UDim2.new(1, -28, 0, 1)

	-- Project dropdown popover inside explorer
	local projMenu = Util.card(explorer, {
		Name = "ProjectMenu",
		Position = UDim2.fromOffset(12, 46),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardSecondary,
		Visible = false,
		ZIndex = 25,
	}, 12, C.borderFocus)
	padding(projMenu, 6, 6, 6, 6)
	list(projMenu, 2)
	self.ProjMenu = projMenu

	projBtn.MouseButton1Click:Connect(function()
		self._projectMenuOpen = not self._projectMenuOpen
		if self._projectMenuOpen then
			self:_rebuildProjectMenu()
		end
		projMenu.Visible = self._projectMenuOpen
	end)

	-- Explorer search box
	local searchWrap = create("Frame", {
		Name = "SearchWrap",
		Position = UDim2.fromOffset(12, 54),
		Size = UDim2.new(1, -24, 0, 30),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, explorer)
	corner(searchWrap, 15)
	stroke(searchWrap, C.border, 1, 0)
	Icons.create(searchWrap, "search", 12, C.muted, UDim2.new(0, 14, 0.5, 0), 3)
	local searchBox = create("TextBox", {
		Name = "SearchInput",
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = F.Regular,
		TextSize = 11,
		TextColor3 = C.text,
		PlaceholderText = "Filter files...",
		PlaceholderColor3 = C.muted,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, searchWrap)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.searchQuery = searchBox.Text
		self:RefreshTree()
	end)

	-- Divider
	create("Frame", {
		Name = "Div",
		Position = UDim2.fromOffset(12, 94),
		Size = UDim2.new(1, -24, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, explorer)

	-- File tree scroller
	local tree = create("ScrollingFrame", {
		Name = "FileTree",
		Position = UDim2.fromOffset(0, 100),
		Size = UDim2.new(1, 0, 1, -138),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, explorer)
	padding(tree, 4, 10, 8, 10)
	list(tree, 2)
	self.Tree = tree

	-- Explorer bottom footer
	local expFoot = create("Frame", {
		Name = "Footer",
		Position = UDim2.new(0, 0, 1, -36),
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
	}, explorer)
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, expFoot)
	self.ExplorerStats = label({
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Text = "0 files • 0 folders",
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.muted,
	}, expFoot)

	-- RIGHT PANEL: Multi-Tab Luau Code Editor
	local panel = Util.card(root, {
		Name = "CodeEditorCard",
		Position = UDim2.fromOffset(262, 0),
		Size = UDim2.new(1, -262, 1, 0),
		ClipsDescendants = true,
	}, Theme.Radius.Card)
	self.Panel = panel

	-- Open Tabs Bar
	local tabBar = create("ScrollingFrame", {
		Name = "TabBar",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, panel)
	padding(tabBar, 7, 12, 7, 12)
	hlist(tabBar, 6)
	self.TabBar = tabBar

	create("Frame", {
		Name = "TabDiv",
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, panel)

	-- Editor Action Toolbar
	local toolbar = create("Frame", {
		Name = "Toolbar",
		Position = UDim2.fromOffset(0, 43),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
	}, panel)
	padding(toolbar, 0, 14, 0, 14)

	self.PathLabel = label({
		Name = "FilePath",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -330, 1, 0),
		Text = "No file selected",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, toolbar)

	local toolActions = create("Frame", {
		Name = "Actions",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(322, 28),
		BackgroundTransparency = 1,
	}, toolbar)
	hlist(toolActions, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	self.SaveBtn = makePillButton(toolActions, {
		Name = "SaveBtn",
		Order = 1,
		Width = 68,
		Text = "Save",
		Icon = "save",
		Bg = C.blueTint,
		HoverBg = C.blue,
		Border = C.blue,
		TextColor = C.text,
		OnClick = function()
			self:SaveActive()
		end,
	})

	makePillButton(toolActions, {
		Name = "ValidateBtn",
		Order = 2,
		Width = 76,
		Text = "Check",
		Icon = "check",
		OnClick = function()
			self:ValidateActive(true)
		end,
	})

	makePillButton(toolActions, {
		Name = "ImportBtn",
		Order = 3,
		Width = 28,
		Icon = "upload",
		OnClick = function()
			self.modals.importData()
		end,
	})

	makePillButton(toolActions, {
		Name = "ExportBtn",
		Order = 4,
		Width = 28,
		Icon = "download",
		OnClick = function()
			if self.activeProjectId and self.activeFileId then
				local file = self.store:GetNode(self.activeProjectId, self.activeFileId)
				if file then
					self.modals.exportData(file.Name, file.Content or "")
				end
			else
				self.modals.exportData("Workspace JSON", self.store:ExportWorkspace())
			end
		end,
	})

	makePillButton(toolActions, {
		Name = "RenameBtn",
		Order = 5,
		Width = 28,
		Icon = "edit",
		OnClick = function()
			if self.activeProjectId and self.activeFileId then
				self.modals.renameNode(self.activeProjectId, self.activeFileId)
			end
		end,
	})

	makePillButton(toolActions, {
		Name = "DeleteBtn",
		Order = 6,
		Width = 28,
		Icon = "trash",
		TextColor = C.red,
		OnClick = function()
			if self.activeProjectId and self.activeFileId then
				self.modals.deleteNode(self.activeProjectId, self.activeFileId)
			end
		end,
	})

	-- Code Surface Container
	local surface = create("Frame", {
		Name = "CodeSurface",
		Position = UDim2.fromOffset(12, 86),
		Size = UDim2.new(1, -24, 1, -124),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, panel)
	corner(surface, 12)
	stroke(surface, C.borderSubtle, 1, 0)
	self.Surface = surface

	local scroller = create("ScrollingFrame", {
		Name = "CodeScroller",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	}, surface)
	padding(scroller, 12, 12, 24, 0)
	self.CodeScroller = scroller

	local gutter = create("TextLabel", {
		Name = "LineNumbers",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 44, 1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = F.Code,
		TextSize = 13,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "1",
		ZIndex = 2,
	}, scroller)
	padding(gutter, 0, 10, 0, 4)
	self.Gutter = gutter

	local gutterLine = create("Frame", {
		Name = "GutterDivider",
		Position = UDim2.fromOffset(45, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, scroller)
	self.GutterLine = gutterLine

	local codeWrap = create("Frame", {
		Name = "CodeWrap",
		Position = UDim2.fromOffset(56, 0),
		Size = UDim2.new(1, -64, 0, 560),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, scroller)
	self.CodeWrap = codeWrap

	local highlightLabel = create("TextLabel", {
		Name = "HighlightLayer",
		Size = UDim2.new(1, 0, 0, 560),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = F.Code,
		TextSize = 13,
		RichText = true,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Text = "",
		ZIndex = 2,
	}, codeWrap)
	self.HighlightLabel = highlightLabel

	local codeBox = create("TextBox", {
		Name = "CodeInput",
		Size = UDim2.new(1, 0, 0, 560),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		MultiLine = true,
		Font = F.Code,
		TextSize = 13,
		TextColor3 = C.text,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Text = "",
		PlaceholderText = "-- Select or create a Luau file to start coding...",
		PlaceholderColor3 = C.muted,
		ZIndex = 3,
	}, codeWrap)
	self.CodeBox = codeBox

	-- Empty state overlay
	local empty = create("Frame", {
		Name = "EmptyState",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 8,
	}, surface)
	Icons.create(empty, "code", 34, C.muted, UDim2.new(0.5, 0, 0.5, -24), 9)
	label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 10),
		Size = UDim2.fromOffset(260, 22),
		Text = "No file open in editor",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 9,
	}, empty)
	label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 30),
		Size = UDim2.fromOffset(300, 18),
		Text = "Pick a script from the explorer or create a new file.",
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 9,
	}, empty)
	self.EmptyState = empty

	-- Bottom status bar
	local statusBar = create("Frame", {
		Name = "StatusBar",
		Position = UDim2.new(0, 0, 1, -30),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = C.sidebar,
		BorderSizePixel = 0,
	}, panel)
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.borderSubtle,
		BorderSizePixel = 0,
	}, statusBar)
	padding(statusBar, 0, 14, 0, 14)

	self.StatusDot = create("Frame", {
		Name = "SyntaxDot",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
	}, statusBar)
	corner(self.StatusDot, 999)

	self.SyntaxLabel = label({
		Position = UDim2.fromOffset(13, 0),
		Size = UDim2.new(0.55, -13, 1, 0),
		Text = "Valid Luau syntax",
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, statusBar)

	self.MetaLabel = label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0.45, 0, 1, 0),
		Text = "Luau • 0 lines • 0 B",
		TextSize = 10,
		Font = F.Code,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, statusBar)

	codeBox:GetPropertyChangedSignal("Text"):Connect(function()
		if self._syncingText then
			return
		end
		if not self.activeProjectId or not self.activeFileId then
			return
		end
		local content = codeBox.Text
		self.store:UpdateFileContent(self.activeProjectId, self.activeFileId, content)
		self:_renderHighlight(content)
		self:_updateStatusBar(content)
		self:RefreshTabs()
	end)

	self.maid:Give(self.store.FileUpdated:Connect(function(projectId, fileId, saved)
		if projectId == self.activeProjectId and fileId == self.activeFileId and saved then
			local file = self.store:GetNode(projectId, fileId)
			if file then
				self:_updateStatusBar(file.Content or "")
				self:RefreshTabs()
				self:RefreshTree()
			end
		end
	end))

	-- Open initial active file if available
	local openTabs = self.store:GetOpenTabs()
	if self.store.data.ActiveFileId then
		local activeProj = self.store:GetActiveProject()
		if activeProj and self.store:GetNode(activeProj.Id, self.store.data.ActiveFileId) then
			self.activeProjectId = activeProj.Id
			self.activeFileId = self.store.data.ActiveFileId
		end
	end
	if not self.activeFileId and openTabs[1] then
		self.activeProjectId = openTabs[1].ProjectId
		self.activeFileId = openTabs[1].FileId
	end

	self:Refresh()
	return self
end

function Editor:_rebuildProjectMenu()
	Util.clearChildren(self.ProjMenu, true)
	local activeProj = self.store:GetActiveProject()
	for idx, proj in self.store:GetProjects() do
		local isActive = activeProj and proj.Id == activeProj.Id
		local item = create("TextButton", {
			Name = proj.Id,
			LayoutOrder = idx,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = isActive and C.selected or C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 26,
		}, self.ProjMenu)
		corner(item, 8)
		label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Text = proj.Name,
			TextSize = 11,
			Font = isActive and F.Medium or F.Regular,
			TextColor3 = isActive and C.text or C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 27,
		}, item)
		item.MouseEnter:Connect(function()
			item.BackgroundColor3 = C.cardHover
		end)
		item.MouseLeave:Connect(function()
			item.BackgroundColor3 = isActive and C.selected or C.cardSecondary
		end)
		item.MouseButton1Click:Connect(function()
			self._projectMenuOpen = false
			self.ProjMenu.Visible = false
			self.store:SetActiveProject(proj.Id)
			self:Refresh()
		end)
	end
end

function Editor:_applySettings()
	local s = self.store:GetSettings()
	local fontSize = math.clamp(tonumber(s.FontSize) or 13, 10, 20)
	local showLines = s.LineNumbers ~= false
	local doHighlight = s.SyntaxHighlight ~= false

	self.Gutter.Visible = showLines
	self.GutterLine.Visible = showLines
	self.Gutter.TextSize = fontSize
	self.HighlightLabel.TextSize = fontSize
	self.CodeBox.TextSize = fontSize
	self.HighlightLabel.Visible = doHighlight
	self.CodeBox.TextTransparency = doHighlight and 1 or 0
	self.CodeWrap.Position = UDim2.fromOffset(showLines and 56 or 14, 0)
	self.CodeWrap.Size = UDim2.new(1, showLines and -64 or -24, 0, 560)
end

function Editor:_renderHighlight(source)
	local s = self.store:GetSettings()
	local lines = Util.countLines(source)
	local nums = {}
	for i = 1, lines do
		nums[i] = tostring(i)
	end
	self.Gutter.Text = table.concat(nums, "\n")

	local minHeight = math.max(520, lines * ((s.FontSize or 13) + 5) + 40)
	self.CodeWrap.Size = UDim2.new(1, (s.LineNumbers ~= false) and -64 or -24, 0, minHeight)
	self.HighlightLabel.Size = UDim2.new(1, 0, 0, minHeight)
	self.CodeBox.Size = UDim2.new(1, 0, 0, minHeight)

	if s.SyntaxHighlight ~= false then
		self.HighlightLabel.Text = Highlighter.Format(source, true)
	else
		self.HighlightLabel.Text = ""
	end
end

function Editor:_updateStatusBar(source)
	local file = self.activeProjectId and self.activeFileId and self.store:GetNode(self.activeProjectId, self.activeFileId)
	local proj = self.activeProjectId and self.store:GetProject(self.activeProjectId)
	local s = self.store:GetSettings()

	if not file or not proj then
		self.PathLabel.Text = "No file selected"
		self.SyntaxLabel.Text = "Ready"
		self.StatusDot.BackgroundColor3 = C.muted
		self.MetaLabel.Text = "Luau"
		return
	end

	local kindName = Util.fileKind(file.Name)
	local pathStr = self.store:GetNodePath(proj.Id, file.Id)
	self.PathLabel.Text = proj.Name .. "  /  " .. pathStr

	local lines = Util.countLines(source)
	local bytes = #source
	local saveTag = file.Modified and "Unsaved" or ("Saved " .. Util.formatClock(file.SavedAt or file.UpdatedAt))
	self.MetaLabel.Text = string.format("%s  •  %d lines  •  %s  •  %s", kindName, lines, Util.formatBytes(bytes), saveTag)

	if file.Modified then
		self.SaveBtn.Button.BackgroundColor3 = C.blue
		self.SaveBtn.Stroke.Color = C.blue
		self.SaveBtn.Label.TextColor3 = C.pureWhite
	else
		self.SaveBtn.Button.BackgroundColor3 = C.cardSecondary
		self.SaveBtn.Stroke.Color = C.border
		self.SaveBtn.Label.TextColor3 = C.secondary
	end

	local valid, msg = Highlighter.Validate(source, "@" .. file.Name)
	local autoTag = s.AutoSave and string.format(" • Auto-save %ds", s.AutoSaveInterval or 2) or " • Auto-save off"
	if valid then
		self.StatusDot.BackgroundColor3 = file.Modified and C.yellow or C.green
		self.SyntaxLabel.Text = (file.Modified and "Modified — " or "") .. msg .. autoTag
		self.SyntaxLabel.TextColor3 = C.secondary
	else
		self.StatusDot.BackgroundColor3 = C.red
		self.SyntaxLabel.Text = msg
		self.SyntaxLabel.TextColor3 = C.red
	end
end

function Editor:OpenFile(projectId, fileId)
	local file = self.store:GetNode(projectId, fileId)
	if not file or file.Type ~= "file" then
		return false
	end
	self.store:OpenTab(projectId, fileId)
	self.activeProjectId = projectId
	self.activeFileId = fileId

	-- Expand parent folders so active file is visible in tree
	local parentId = file.ParentId
	local guard = 0
	while parentId and guard < 16 do
		guard = guard + 1
		self.expanded[parentId] = true
		local pNode = self.store:GetNode(projectId, parentId)
		parentId = pNode and pNode.ParentId or nil
	end

	self:Refresh()
	return true
end

function Editor:SaveActive()
	if not self.activeProjectId or not self.activeFileId then
		return false
	end
	local file = self.store:GetNode(self.activeProjectId, self.activeFileId)
	if not file then
		return false
	end
	self.store:SaveFile(self.activeProjectId, self.activeFileId, false)
	if self.notify then
		self.notify({ Title = "File Saved", Content = file.Name .. " saved to " .. self.store:GetBackendName() .. ".", Type = "success", Duration = 2 })
	end
	return true
end

function Editor:ValidateActive(showToast)
	if not self.activeProjectId or not self.activeFileId then
		return false, "No file open"
	end
	local file = self.store:GetNode(self.activeProjectId, self.activeFileId)
	if not file then
		return false, "File not found"
	end
	local ok, msg = Highlighter.Validate(file.Content or "", "@" .. file.Name)
	self:_updateStatusBar(file.Content or "")
	if showToast and self.notify then
		self.notify({
			Title = ok and "Syntax OK" or "Syntax Issue",
			Content = file.Name .. ": " .. msg,
			Type = ok and "success" or "error",
			Duration = 3,
		})
	end
	return ok, msg
end

function Editor:RefreshTabs()
	Util.clearChildren(self.TabBar, true)
	local tabs = self.store:GetOpenTabs()

	for idx, entry in tabs do
		local file = self.store:GetNode(entry.ProjectId, entry.FileId)
		if file then
			local isActive = entry.ProjectId == self.activeProjectId and entry.FileId == self.activeFileId
			local _, _, accentColor = Util.fileKind(file.Name)

			local chip = create("TextButton", {
				Name = "Tab_" .. file.Id,
				LayoutOrder = idx,
				Size = UDim2.fromOffset(math.clamp(#file.Name * 7 + 58, 108, 196), 28),
				BackgroundColor3 = isActive and C.cardSecondary or C.sidebar,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, self.TabBar)
			corner(chip, 9)
			stroke(chip, isActive and C.borderFocus or C.borderSubtle, 1, isActive and 0 or 0.5)

			local dot = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = file.Modified and C.yellow or accentColor,
				BorderSizePixel = 0,
			}, chip)
			corner(dot, 999)

			label({
				Position = UDim2.fromOffset(22, 0),
				Size = UDim2.new(1, -46, 1, 0),
				Text = file.Name,
				TextSize = 11,
				Font = isActive and F.Medium or F.Regular,
				TextColor3 = isActive and C.text or C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, chip)

			local closeBtn = create("TextButton", {
				Name = "Close",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -5, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = C.selected,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 4,
			}, chip)
			corner(closeBtn, 999)
			Icons.create(closeBtn, "close", 8, C.muted, UDim2.fromScale(0.5, 0.5), 5)

			closeBtn.MouseEnter:Connect(function()
				closeBtn.BackgroundTransparency = 0
			end)
			closeBtn.MouseLeave:Connect(function()
				closeBtn.BackgroundTransparency = 1
			end)
			closeBtn.MouseButton1Click:Connect(function()
				self.store:CloseTab(entry.ProjectId, entry.FileId)
				if isActive then
					local remaining = self.store:GetOpenTabs()
					if remaining[1] then
						self.activeProjectId = remaining[1].ProjectId
						self.activeFileId = remaining[1].FileId
					else
						self.activeProjectId = nil
						self.activeFileId = nil
					end
				end
				self:Refresh()
			end)

			chip.MouseButton1Click:Connect(function()
				self:OpenFile(entry.ProjectId, entry.FileId)
			end)
		end
	end
end

function Editor:RefreshTree()
	Util.clearChildren(self.Tree, true)
	local proj = self.store:GetActiveProject()
	if not proj then
		self.ProjLabel.Text = "No Project"
		self.ExplorerStats.Text = "0 files • 0 folders"
		return
	end

	self.ProjLabel.Text = proj.Name
	local pStats = self.store:GetProjectStats(proj.Id)
	self.ExplorerStats.Text = string.format("%d files  •  %d folders  •  %d lines", pStats.files, pStats.folders, pStats.lines)

	local order = 0
	local query = Util.trim(self.searchQuery)

	local function renderNode(node, depth)
		order = order + 1
		local isFolder = node.Type == "folder"
		local isActive = not isFolder and self.activeProjectId == proj.Id and self.activeFileId == node.Id
		local indent = 8 + depth * 14

		local row = create("Frame", {
			Name = "Node_" .. node.Id,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundColor3 = isActive and C.cardSecondary or C.card,
			BackgroundTransparency = isActive and 0 or 1,
			BorderSizePixel = 0,
		}, self.Tree)
		corner(row, 8)
		if isActive then
			stroke(row, C.border, 1, 0)
			local bar = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.fromOffset(2, 16),
				BackgroundColor3 = C.blue,
				BorderSizePixel = 0,
			}, row)
			corner(bar, 2)
		end

		local hit = create("TextButton", {
			Name = "Hit",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 2,
		}, row)

		if isFolder then
			local open = self.expanded[node.Id] == true
			Icons.create(row, open and "chevdown" or "chevright", 9, C.muted, UDim2.new(0, indent + 4, 0.5, 0), 3)
			Icons.create(row, "folder", 13, C.secondary, UDim2.new(0, indent + 20, 0.5, 0), 3)
		else
			local _, _, col = Util.fileKind(node.Name)
			Icons.create(row, "file", 13, col, UDim2.new(0, indent + 12, 0.5, 0), 3)
		end

		label({
			Position = UDim2.fromOffset(isFolder and (indent + 32) or (indent + 24), 0),
			Size = UDim2.new(1, -(isFolder and (indent + 74) or (indent + 66)), 1, 0),
			Text = node.Name,
			TextSize = 11,
			Font = isActive and F.Medium or F.Regular,
			TextColor3 = isActive and C.text or (isFolder and C.textSoft or C.secondary),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, row)

		-- Save status dot for files
		local statusDot
		if not isFolder then
			statusDot = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = node.Modified and C.yellow or C.green,
				BackgroundTransparency = node.Modified and 0 or 0.45,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, row)
			corner(statusDot, 999)
		end

		-- Hover quick actions (rename / delete)
		local actions = create("Frame", {
			Name = "Actions",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -4, 0.5, 0),
			Size = UDim2.fromOffset(40, 22),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 5,
		}, row)
		hlist(actions, 2, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

		local function miniBtn(iconKey, hoverColor, fn)
			local b = create("TextButton", {
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = C.selected,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 6,
			}, actions)
			corner(b, 5)
			local ic = Icons.create(b, iconKey, 10, C.secondary, UDim2.fromScale(0.5, 0.5), 7)
			b.MouseEnter:Connect(function()
				b.BackgroundTransparency = 0
				ic.setColor(hoverColor, T.Fast)
			end)
			b.MouseLeave:Connect(function()
				b.BackgroundTransparency = 1
				ic.setColor(C.secondary, T.Fast)
			end)
			b.MouseButton1Click:Connect(fn)
		end

		miniBtn("edit", C.text, function()
			self.modals.renameNode(proj.Id, node.Id)
		end)
		miniBtn("trash", C.red, function()
			self.modals.deleteNode(proj.Id, node.Id)
		end)

		row.MouseEnter:Connect(function()
			if not isActive then
				row.BackgroundTransparency = 0
				row.BackgroundColor3 = C.hover
			end
			actions.Visible = true
			if statusDot then
				statusDot.Visible = false
			end
		end)
		row.MouseLeave:Connect(function()
			if not isActive then
				row.BackgroundTransparency = 1
			end
			actions.Visible = false
			if statusDot then
				statusDot.Visible = true
			end
		end)

		hit.MouseButton1Click:Connect(function()
			if isFolder then
				self.expanded[node.Id] = not self.expanded[node.Id]
				self.store:SetActiveFolder(node.Id)
				self:RefreshTree()
			else
				self:OpenFile(proj.Id, node.Id)
			end
		end)

		if isFolder and (self.expanded[node.Id] or query ~= "") then
			for _, child in self.store:GetChildren(proj.Id, node.Id) do
				renderNode(child, depth + 1)
			end
		end
	end

	if query ~= "" then
		local matches = self.store:GetChildren(proj.Id, nil, query)
		if #matches == 0 then
			label({
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 40),
				Text = "No matching files",
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, self.Tree)
		else
			for _, node in matches do
				renderNode(node, 0)
			end
		end
	else
		for _, node in self.store:GetChildren(proj.Id, nil) do
			renderNode(node, 0)
		end
	end
end

function Editor:Refresh()
	self:_applySettings()
	self:RefreshTree()
	self:RefreshTabs()

	local file = self.activeProjectId and self.activeFileId and self.store:GetNode(self.activeProjectId, self.activeFileId)
	if not file or file.Type ~= "file" then
		self.EmptyState.Visible = true
		self._syncingText = true
		self.CodeBox.Text = ""
		self.HighlightLabel.Text = ""
		self.Gutter.Text = ""
		self._syncingText = false
		self:_updateStatusBar("")
		return
	end

	self.EmptyState.Visible = false
	local content = file.Content or ""
	self._syncingText = true
	if self.CodeBox.Text ~= content then
		self.CodeBox.Text = content
	end
	self._syncingText = false
	self:_renderHighlight(content)
	self:_updateStatusBar(content)
end

function Editor:Destroy()
	self.maid:Destroy()
	self.Root:Destroy()
end

return Editor
