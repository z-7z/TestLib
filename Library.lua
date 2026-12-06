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
local Streak = require(script.Streak)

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
Library.Streak = Streak
Library.Sound = Util.Sound
Library.Version = "3.11.0"
Library.ActiveWindows = {}

-- Cross-executor safe clipboard helper
function Library:CopyToClipboard(text)
	local str = tostring(text or "")
	local ok = false
	if type(setclipboard) == "function" then
		ok = pcall(setclipboard, str)
	elseif type(toclipboard) == "function" then
		ok = pcall(toclipboard, str)
	elseif type(Clipboard) == "table" and type(Clipboard.set) == "function" then
		ok = pcall(Clipboard.set, str)
	end
	return ok
end

-- Safe executor name detector
function Library:GetExecutorName()
	local name = nil
	if type(identifyexecutor) == "function" then
		local ok, res = pcall(identifyexecutor)
		if ok and res and tostring(res) ~= "" then
			name = tostring(res)
		end
	elseif type(getexecutorname) == "function" then
		local ok, res = pcall(getexecutorname)
		if ok and res and tostring(res) ~= "" then
			name = tostring(res)
		end
	end
	if not name then
		local isStudio = false
		pcall(function()
			isStudio = RunService:IsStudio()
		end)
		name = isStudio and "Roblox Studio" or "Unknown"
	end
	return name
end

local function sanitizeKeyId(id)
	local s = tostring(id or "default"):gsub("[^%w_%-]", "_")
	return s == "" and "default" or s:sub(1, 64)
end

local function getKeyMemStore()
	local env = nil
	pcall(function()
		if type(getgenv) == "function" then
			env = getgenv()
		end
	end)
	if type(env) == "table" then
		env.__TestLibKeyStore = env.__TestLibKeyStore or {}
		return env.__TestLibKeyStore
	end
	Library._keyMemStore = Library._keyMemStore or {}
	return Library._keyMemStore
end

local function readSavedKey(id, folder)
	local safe = sanitizeKeyId(id)
	local dir = tostring(folder or "TestLibKeys")
	local path = dir .. "/" .. safe .. ".txt"
	local okFs, val = pcall(function()
		if type(isfile) == "function" and type(readfile) == "function" and isfile(path) then
			return readfile(path)
		end
		return nil
	end)
	if okFs and type(val) == "string" and val ~= "" then
		return val
	end
	return getKeyMemStore()[safe]
end

local function writeSavedKey(id, keyStr, folder)
	local safe = sanitizeKeyId(id)
	getKeyMemStore()[safe] = tostring(keyStr)
	local dir = tostring(folder or "TestLibKeys")
	local path = dir .. "/" .. safe .. ".txt"
	pcall(function()
		if type(writefile) == "function" then
			if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(dir) then
				makefolder(dir)
			end
			writefile(path, tostring(keyStr))
		end
	end)
end

function Library:ClearSavedKey(id, folder)
	local safe = sanitizeKeyId(id)
	getKeyMemStore()[safe] = nil
	local dir = tostring(folder or "TestLibKeys")
	local path = dir .. "/" .. safe .. ".txt"
	pcall(function()
		if type(isfile) == "function" and type(delfile) == "function" and isfile(path) then
			delfile(path)
		end
	end)
end

-- Built-in floating pure-OLED Key System / Access Gate overlay (zero app background wall!)
function Library:PromptKey(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	local storageId = cfg.Id or cfg.StorageKey or cfg.Title or "lunor_key"
	local folder = cfg.Folder or "TestLibKeys"
	local saveKey = cfg.SaveKey ~= false
	local maxAttempts = tonumber(cfg.MaxAttempts) or 0
	local accent = typeof(cfg.Accent) == "Color3" and cfg.Accent
		or (type(cfg.Accent) == "string" and Color3.fromHex(cfg.Accent))
		or C.violet

	local function checkKey(candidate)
		local trimmed = tostring(candidate or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed == "" then
			return false, "Please enter your access key."
		end
		if type(cfg.Validate) == "function" then
			local ok, valid, msg = pcall(cfg.Validate, trimmed)
			if not ok then
				return false, "Validation error: " .. tostring(valid)
			end
			return valid == true, msg
		end
		if type(cfg.Key) == "string" then
			if trimmed == cfg.Key then
				return true, "Access granted!"
			end
			return false, "Invalid key. Check spelling and try again."
		end
		if type(cfg.Keys) == "table" or type(cfg.Key) == "table" then
			local list = cfg.Keys or cfg.Key
			for _, k in ipairs(list) do
				if trimmed == tostring(k) then
					return true, "Access granted!"
				end
			end
			return false, "Invalid key. Please try again."
		end
		return true, "Access granted!"
	end

	-- Auto-skip if a saved key is already valid (unless Force = true)
	if saveKey and not cfg.Force then
		local saved = readSavedKey(storageId, folder)
		if saved and saved ~= "" then
			local okSaved = checkKey(saved)
			if okSaved then
				if type(cfg.OnSuccess) == "function" then
					task.spawn(cfg.OnSuccess, saved, true)
				end
				return nil, saved
			end
		end
	end

	local parent = cfg.Parent
	if not parent then
		pcall(function()
			if type(gethui) == "function" then
				parent = gethui()
			end
		end)
	end
	if not parent then
		local lp = Players.LocalPlayer
		if lp then
			parent = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui")
		else
			pcall(function()
				parent = game:GetService("CoreGui")
			end)
		end
	end
	local existing = parent and parent:FindFirstChild(cfg.Name or "TestLibKeyGate")
	if existing then
		existing:Destroy()
	end

	local maid = Util.Maid.new()
	local alive = true
	local attempts = 0
	local verified = false

	local gui = create("ScreenGui", {
		Name = cfg.Name or "TestLibKeyGate",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = cfg.DisplayOrder or 96,
	}, parent)

	local dim = create("TextButton", {
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 1,
	}, gui)
	local targetDim = cfg.BackdropTransparency ~= nil and math.clamp(cfg.BackdropTransparency, 0, 1) or 0.72
	tween(dim, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = targetDim })

	local cardW = 368
	local cardH = cfg.GetKeyUrl and 262 or 252
	local shell = create("Frame", {
		Name = "KeyCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(cardW, cardH),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, gui)
	corner(shell, 22)
	create("UIGradient", {
		Name = "KeyCardGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#121212")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#090909")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, shell)
	local shellStroke = stroke(shell, C.pureWhite, 1.15, 0.08)
	create("UIGradient", {
		Rotation = 25,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#4C4C4C")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#3A3A3A")),
		}),
	}, shellStroke)

	-- Soft feathered radial shadow under key card
	local topRim = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(0.76, 0, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, shell)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.68),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topRim)

	local scale = create("UIScale", { Scale = 0.88 }, shell)
	local function updateGateScale()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = math.clamp(math.min((vp.X - 28) / cardW, (vp.Y - 28) / cardH, 1.06), 0.56, 1.06)
		scale.Scale = s
	end
	updateGateScale()
	local targetScale = scale.Scale
	scale.Scale = targetScale * 0.86
	tween(scale, T.Spring or TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale })
	tween(shell, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) })
	Util.playSound("open")

	-- Close 'X' button (if Dismissible ~= false)
	local handle = { Gui = gui, Closed = Util.Signal.new() }
	function handle:IsOpen()
		return alive
	end
	function handle:Close(instant, fromSuccess)
		if not alive then
			return
		end
		alive = false
		maid:Destroy()
		if not fromSuccess and type(cfg.OnCancel) == "function" then
			task.spawn(cfg.OnCancel)
		end
		handle.Closed:Fire(verified)
		if instant then
			if gui.Parent then
				gui:Destroy()
			end
		else
			tween(dim, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
			local tw = tween(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = targetScale * 0.88 })
			if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
				tw.Completed:Once(function()
					if gui.Parent then
						gui:Destroy()
					end
				end)
			else
				if gui.Parent then
					gui:Destroy()
				end
			end
		end
	end
	function handle:Destroy()
		self:Close(true, verified)
	end

	if cfg.Dismissible ~= false then
		local xBtn = create("TextButton", {
			Name = "CloseKeyGate",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 14),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Color3.fromHex("#141414"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 14,
		}, shell)
		corner(xBtn, 99)
		stroke(xBtn, Color3.fromHex("#2B2B2B"), 1)
		Icons.create(xBtn, "close", 11, C.textSoft, UDim2.fromScale(0.5, 0.5), 15)
		xBtn.MouseButton1Click:Connect(function()
			Util.playSound("close")
			handle:Close(false, false)
		end)
	end

	-- Icon medallion
	local medal = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 22),
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, shell)
	corner(medal, 14)
	create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#1E1E1E")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0C0C0C")),
		}),
	}, medal)
	local medalStroke = stroke(medal, accent:Lerp(C.pureWhite, 0.2), 1.15, 0.25)
	Icons.create(medal, cfg.Icon or "key", 20, C.pureWhite, UDim2.fromScale(0.5, 0.5), 13)

	label({
		Position = UDim2.new(0, 22, 0, 78),
		Size = UDim2.new(1, -44, 0, 22),
		Text = tostring(cfg.Title or "Key Verification"),
		TextSize = 15,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 12,
	}, shell)
	label({
		Position = UDim2.new(0, 26, 0, 100),
		Size = UDim2.new(1, -52, 0, 28),
		Text = tostring(cfg.Subtitle or "Enter your daily access key to continue."),
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#9E9E9E"),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 12,
	}, shell)

	-- Pure OLED input box
	local inputWell = create("Frame", {
		Name = "KeyInputWell",
		Position = UDim2.new(0, 22, 0, 138),
		Size = UDim2.new(1, -44, 0, 38),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 12,
	}, shell)
	corner(inputWell, 11)
	local inputStroke = stroke(inputWell, Color3.fromHex("#2A2A2A"), 1.1)

	local submitFn
	local keyBox = create("TextBox", {
		Name = "KeyInput",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(cfg.Default or ""),
		PlaceholderText = tostring(cfg.Placeholder or "Paste your key (e.g. LUNOR-2026)"),
		PlaceholderColor3 = Color3.fromHex("#5C5C5C"),
		TextColor3 = C.pureWhite,
		TextSize = 12,
		Font = Enum.Font.Code,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
	}, inputWell)
	keyBox.Focused:Connect(function()
		tween(inputStroke, T.Fast, { Color = accent:Lerp(C.pureWhite, 0.2) })
	end)
	keyBox.FocusLost:Connect(function(enterPressed)
		tween(inputStroke, T.Fast, { Color = Color3.fromHex("#2A2A2A") })
		if enterPressed and alive then
			submitFn()
		end
	end)

	local statusLbl = label({
		Name = "KeyStatus",
		Position = UDim2.new(0, 24, 0, 180),
		Size = UDim2.new(1, -48, 0, 16),
		Text = cfg.Note and tostring(cfg.Note) or "",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = Color3.fromHex("#888888"),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 12,
	}, shell)

	-- Button row
	local btnRow = create("Frame", {
		Position = UDim2.new(0, 22, 1, -54),
		Size = UDim2.new(1, -44, 0, 36),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, shell)

	local hasGetKey = cfg.GetKeyUrl ~= nil and tostring(cfg.GetKeyUrl) ~= ""
	if hasGetKey then
		local getBtn = create("TextButton", {
			Name = "GetKeyButton",
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.new(0.42, -4, 1, 0),
			BackgroundColor3 = Color3.fromHex("#111111"),
			AutoButtonColor = false,
			Text = tostring(cfg.GetKeyText or "Get Key"),
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#E0E0E0"),
			BorderSizePixel = 0,
			ZIndex = 13,
		}, btnRow)
		corner(getBtn, 99)
		stroke(getBtn, Color3.fromHex("#303030"), 1)
		getBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			Library:CopyToClipboard(cfg.GetKeyUrl)
			statusLbl.Text = "Key link copied to clipboard!"
			statusLbl.TextColor3 = Color3.fromHex("#93C5FD")
		end)
	end

	local verifyBtn = create("TextButton", {
		Name = "VerifyKeyButton",
		Position = hasGetKey and UDim2.new(0.42, 4, 0, 0) or UDim2.fromScale(0, 0),
		Size = hasGetKey and UDim2.new(0.58, -4, 1, 0) or UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		AutoButtonColor = false,
		Text = tostring(cfg.VerifyText or "Verify Access"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, btnRow)
	corner(verifyBtn, 99)
	create("UIGradient", {
		Rotation = 18,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, accent:Lerp(C.pureWhite, 0.14)),
			ColorSequenceKeypoint.new(1, accent:Lerp(Color3.fromHex("#000000"), 0.22)),
		}),
	}, verifyBtn)
	stroke(verifyBtn, C.pureWhite, 1, 0.45)

	local function shakeCard()
		local offsets = { -9, 9, -6, 6, -3, 0 }
		for i, ox in ipairs(offsets) do
			task.delay((i - 1) * 0.04, function()
				if alive and shell.Parent then
					tween(shell, TweenInfo.new(0.038, Enum.EasingStyle.Sine), { Position = UDim2.new(0.5, ox, 0.5, 0) })
				end
			end)
		end
	end

	submitFn = function()
		if not alive or verified then
			return
		end
		local candidate = keyBox.Text
		local ok, msg = checkKey(candidate)
		if ok then
			verified = true
			if saveKey then
				writeSavedKey(storageId, candidate:gsub("^%s+", ""):gsub("%s+$", ""), folder)
			end
			Util.playSound("success")
			statusLbl.Text = tostring(msg or "Access granted!")
			statusLbl.TextColor3 = Color3.fromHex("#86EFAC")
			tween(inputStroke, T.Fast, { Color = C.green })
			tween(medalStroke, T.Fast, { Color = C.green })
			if type(cfg.OnSuccess) == "function" then
				task.spawn(cfg.OnSuccess, candidate:gsub("^%s+", ""):gsub("%s+$", ""), false)
			end
			task.delay(0.32, function()
				if alive then
					handle:Close(false, true)
				end
			end)
		else
			attempts += 1
			Util.playSound("error")
			local suffix = (maxAttempts > 0) and string.format(" (%d/%d)", attempts, maxAttempts) or ""
			statusLbl.Text = tostring(msg or "Invalid key.") .. suffix
			statusLbl.TextColor3 = Color3.fromHex("#FCA5A5")
			tween(inputStroke, T.Fast, { Color = C.red })
			shakeCard()
			if maxAttempts > 0 and attempts >= maxAttempts then
				task.delay(0.45, function()
					if alive then
						handle:Close(false, false)
					end
				end)
			end
		end
	end

	verifyBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		submitFn()
	end)

	maid:Give(UserInputService.InputBegan:Connect(function(inp, processed)
		if processed or not alive then
			return
		end
		if inp.KeyCode == Enum.KeyCode.Escape and cfg.Dismissible ~= false then
			handle:Close(false, false)
		end
	end))

	handle.Submit = submitFn
	handle.Input = keyBox
	return handle
end

function Library:ShowStreak(cfg)
	return Streak.Show(cfg)
end

function Library:GetStreakInfo(key, folder)
	return Streak.GetInfo(key, folder)
end

function Library:RecordDailyStreak(key, folder, customToday)
	return Streak.RecordDaily(key, folder, customToday)
end

function Library:ResetStreak(key, folder)
	return Streak.Reset(key, folder)
end

local function getGlobalRegistry()
	local env = nil
	pcall(function()
		if type(getgenv) == "function" then
			env = getgenv()
		end
	end)
	if type(env) ~= "table" then
		pcall(function()
			if type(shared) == "table" then
				env = shared
			end
		end)
	end
	if type(env) ~= "table" then
		return Library.ActiveWindows
	end
	if type(env.__TestLibActiveWindows) ~= "table" then
		env.__TestLibActiveWindows = {}
	end
	return env.__TestLibActiveWindows
end

function Library:DestroyAll()
	local reg = getGlobalRegistry()
	for k, win in pairs(reg) do
		reg[k] = nil
		if type(win) == "table" and type(win.Destroy) == "function" then
			pcall(win.Destroy, win)
		end
	end
	for k, win in pairs(Library.ActiveWindows) do
		Library.ActiveWindows[k] = nil
		if type(win) == "table" and type(win.Destroy) == "function" then
			pcall(win.Destroy, win)
		end
	end
end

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
	self.VisibilityChanged = Util.Signal.new()
	self.Flags = {}
	self._flagListeners = {}
	self._loops = {}
	self._destroyed = false
	self._locked = false
	self._accentColor = typeof(config.AccentColor) == "Color3" and config.AccentColor
		or (type(config.AccentColor) == "string" and Color3.fromHex(config.AccentColor))
		or C.violet
	self._floatingMode = config.FloatingButton == nil and "WhenHidden" or config.FloatingButton
	self._floatingStyle = tostring(config.FloatingStyle or (config.FloatingCompact and "orb" or "island")):lower()
	self._floatingSnap = config.FloatingSnap ~= false
	self._floatingIcon = config.FloatingIcon or "lunor"
	self._floatingText = config.FloatingText
	self._floatingBadge = config.FloatingBadge
	self._floatingShowKey = config.FloatingShowKey ~= false
	self._floatingShowStreak = config.FloatingShowStreak ~= false
	self._floatingCustomPos = config.FloatingPosition
	self._savedContainerPos = UDim2.fromScale(0.5, 0.5)
	self.navs = {}
	self.navsById = {}
	self.tabsById = {}
	self.searchIndex = {}
	self.notifHistory = {}
	self.unreadNotifs = 0
	self.tabCounter = 0
	self.notifyCounter = 0
	self.activeNav = nil
	self.activeTab = nil
	self.activePopover = nil
	self._commands = {}
	self._keybinds = {}
	self._userScale = math.clamp(tonumber(config.Scale) or 1, 0.65, 1.45)

	-- Re-execute singleton guard (cleanly unloads previous mounted window + loops)
	local uniqueId = tostring(config.UniqueId or config.Name or self.Title or "LunorUILibrary")
	self._uniqueId = uniqueId
	local reg = getGlobalRegistry()
	if config.ReplaceExisting ~= false then
		local prev = reg[uniqueId] or Library.ActiveWindows[uniqueId]
		if prev and prev ~= self and type(prev.Destroy) == "function" then
			pcall(prev.Destroy, prev)
		end
	end
	reg[uniqueId] = self
	Library.ActiveWindows[uniqueId] = self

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
		local autoScale = 1
		if cam then
			local viewport = cam.ViewportSize
			autoScale = math.min((viewport.X - 24) / self.Size.X, (viewport.Y - 24) / self.Size.Y, 1.25)
		end
		self._autoScale = math.max(autoScale, 0.35)
		self._baseScale = math.clamp(self._autoScale * (self._userScale or 1), 0.35, 1.65)
		if self._visible then
			uiScale.Scale = self._baseScale
		end
	end
	self._updateScale = updateScale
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
		Size = UDim2.fromOffset(404, 38),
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
		Size = UDim2.new(1, -86, 1, 0),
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

	-- Quick Command Palette (Ctrl+K) pill badge inside SearchPill (1-tap on mobile & PC)
	if config.CommandPalette ~= false then
		local cmdHint = create("TextButton", {
			Name = "CommandHint",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0),
			Size = UDim2.fromOffset(42, 22),
			BackgroundColor3 = Color3.fromHex("#121212"),
			AutoButtonColor = false,
			Text = "Ctrl K",
			TextSize = 9,
			Font = Enum.Font.Code,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 14,
		}, searchPill)
		corner(cmdHint, 99)
		local cmdStroke = stroke(cmdHint, Color3.fromHex("#282828"), 1)
		cmdHint.MouseEnter:Connect(function()
			tween(cmdHint, T.Fast, { BackgroundColor3 = Color3.fromHex("#1E1E1E"), TextColor3 = C.pureWhite })
			tween(cmdStroke, T.Fast, { Color = Color3.fromHex("#444444") })
		end)
		cmdHint.MouseLeave:Connect(function()
			tween(cmdHint, T.Fast, { BackgroundColor3 = Color3.fromHex("#121212"), TextColor3 = C.secondary })
			tween(cmdStroke, T.Fast, { Color = Color3.fromHex("#282828") })
		end)
		cmdHint.MouseButton1Click:Connect(function()
			self:ToggleCommandPalette()
		end)
	end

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

	-- 1-tap sculpted OLED Hide/Minimize button (pairs with Dynamic Island / Orb / Pill / Notch floating dock)
	if config.MinimizeButton ~= false then
		local minBtn = create("TextButton", {
			Name = "MinimizeButton",
			LayoutOrder = 2,
			Size = UDim2.fromOffset(36, 36),
			BackgroundColor3 = C.pureWhite,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 12,
		}, rightCluster)
		corner(minBtn, R.Pill)
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#181818")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#0E0E0E")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#080808")),
			}),
		}, minBtn)
		local minStroke = stroke(minBtn, C.pureWhite, 1.05, 0.24)
		create("UIGradient", {
			Rotation = 32,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#525252")),
				ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#3A3A3A")),
			}),
		}, minStroke)
		local minRim = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 1),
			Size = UDim2.fromOffset(18, 1),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 13,
		}, minBtn)
		create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.62),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, minRim)
		local minScale = create("UIScale", { Scale = 1 }, minBtn)
		local minIcon = Icons.create(minBtn, "minimize", 15, Color3.fromHex("#BDBDBD"), UDim2.fromScale(0.5, 0.5), 14)
		self._minBtn = minBtn
		bellBtn.LayoutOrder = 3
		avatarBtn.LayoutOrder = 4

		minBtn.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(minStroke, T.Fast, { Transparency = 0.02 })
			tween(minIcon.holder, T.Fast, { Position = UDim2.new(0.5, 0, 0.5, 1.5) })
			minIcon.setColor(C.pureWhite, T.Fast)
			local keyTxt = self.ToggleKey and ("  (" .. self.ToggleKey.Name .. ")") or ""
			self:_showTooltip("Hide Window" .. keyTxt, minBtn)
		end)
		minBtn.MouseLeave:Connect(function()
			tween(minStroke, T.Fast, { Transparency = 0.24 })
			tween(minScale, T.Fast, { Scale = 1 })
			tween(minIcon.holder, T.Fast, { Position = UDim2.fromScale(0.5, 0.5) })
			minIcon.setColor(Color3.fromHex("#BDBDBD"), T.Fast)
			self:_hideTooltip(minBtn)
		end)
		minBtn.MouseButton1Down:Connect(function()
			tween(minScale, T.Press, { Scale = 0.86 })
		end)
		minBtn.MouseButton1Up:Connect(function()
			tween(minScale, T.Spring or T.Fast, { Scale = 1 })
		end)
		minBtn.MouseButton1Click:Connect(function()
			self:_hideTooltip(minBtn)
			Util.playSound("close")
			self:SetVisible(false)
		end)
	end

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

	self.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and self.ToggleKey and input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end))

	if config.CommandPalette ~= false then
		local cmdKey = config.CommandKey or Enum.KeyCode.K
		self.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
			if input.KeyCode == cmdKey then
				local ctrlHeld = false
				pcall(function()
					if type(UserInputService.IsKeyDown) == "function" then
						ctrlHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
							or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
							or UserInputService:IsKeyDown(Enum.KeyCode.LeftMeta)
					end
				end)
				if ctrlHeld or (config.CommandKey and not processed) then
					self:ToggleCommandPalette()
				end
			end
		end))
	end

	-- Premium sculpted OLED Floating Minimized Dock ("island" | "orb" | "pill" | "notch")
	self:_rebuildFloatingDock()

	self:_updateBreadcrumb()

	-- Optional automatic Daily Streak GUI on script load (once per day by default!)
	if config.DailyStreak then
		local scfg = type(config.DailyStreak) == "table" and table.clone(config.DailyStreak) or {}
		if scfg.OnlyOncePerDay == nil then
			scfg.OnlyOncePerDay = true
		end
		local hideUntil = scfg.HideWindowUntilContinue == true
		local userOnContinue = scfg.OnContinue
		scfg.OnContinue = function(info)
			if hideUntil and not self._destroyed then
				self:SetVisible(true)
			end
			if type(userOnContinue) == "function" then
				userOnContinue(info)
			end
		end
		local handle, info = self:ShowStreak(scfg)
		self.StreakInfo = info
		if handle and hideUntil then
			self:SetVisible(false, true)
			if self.FloatingButton then
				self.FloatingButton.Visible = false
			end
		end
	end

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

	self.activeTab = target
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

function Window:GetActiveTab()
	return self.activeTab or (self.activeNav and self.activeNav.activeTab) or nil
end

function Window:SetScale(multiplier, instant)
	self._userScale = math.clamp(tonumber(multiplier) or 1, 0.65, 1.45)
	local base = self._autoScale or 1
	self._baseScale = math.clamp(base * self._userScale, 0.35, 1.65)
	if self._visible and self.UIScale then
		if instant then
			self.UIScale.Scale = self._baseScale
		else
			tween(self.UIScale, T.Fast, { Scale = self._baseScale })
		end
	end
	return self._userScale
end

function Window:GetScale()
	return self._userScale or 1
end

function Window:Center(instant)
	if not self.Container then
		return
	end
	local goal = UDim2.fromScale(0.5, 0.5)
	self._savedContainerPos = goal
	if instant then
		self.Container.Position = goal
	else
		tween(self.Container, T.Smooth or T.Fast, { Position = goal })
	end
end

function Window:SetTitle(newTitle, newSubtitle)
	if newTitle ~= nil then
		self.Title = tostring(newTitle)
		if self.FloatingButton and self._rebuildFloatingDock then
			self:_rebuildFloatingDock()
		end
	end
	if newSubtitle ~= nil then
		self.Subtitle = tostring(newSubtitle)
	end
	self:_updateBreadcrumb()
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

function Window:_emitFlag(flag, value)
	if self._refreshFloatingStats then
		self:_refreshFloatingStats()
	end
	local list = self._flagListeners and self._flagListeners[flag]
	if not list then
		return
	end
	for _, entry in ipairs(list) do
		if entry.active then
			task.spawn(function()
				local ok, err = pcall(entry.fn, value, flag)
				if not ok then
					warn(err)
				end
			end)
		end
	end
end

function Window:GetFlag(flag)
	local obj = self.Flags[flag]
	if obj and type(obj.GetValue) == "function" then
		return obj:GetValue()
	end
	return nil
end

function Window:SetFlag(flag, value, silent)
	local obj = self.Flags[flag]
	if obj and type(obj.SetValue) == "function" then
		obj:SetValue(value, silent)
		return true
	end
	return false
end

function Window:OnFlagChanged(flag, callback)
	if type(callback) ~= "function" then
		return { Disconnect = function() end }
	end
	if not self._flagListeners[flag] then
		self._flagListeners[flag] = {}
	end
	local entry = { fn = callback, active = true }
	function entry:Disconnect()
		self.active = false
	end
	table.insert(self._flagListeners[flag], entry)
	self.maid:Give(entry)
	return entry
end

function Window:GetConfig()
	local data = {}
	for flag, object in self.Flags do
		if type(object) == "table" and type(object.GetValue) == "function" then
			local ok, value = pcall(object.GetValue, object)
			if ok and value ~= nil then
				if typeof(value) == "EnumItem" then
					value = value.Name
				elseif typeof(value) == "Color3" or (type(value) == "table" and value._t == "Color3") then
					value = string.format(
						"#%02X%02X%02X",
						math.clamp(math.floor((value.R or 0) * 255 + 0.5), 0, 255),
						math.clamp(math.floor((value.G or 0) * 255 + 0.5), 0, 255),
						math.clamp(math.floor((value.B or 0) * 255 + 0.5), 0, 255)
					)
				end
				data[flag] = value
			end
		end
	end
	return data
end

function Window:SetConfig(data, silent)
	if type(data) ~= "table" then
		return
	end
	for flag, value in data do
		local object = self.Flags[flag]
		if object and type(object.SetValue) == "function" then
			pcall(object.SetValue, object, value, silent == true)
		end
	end
end

function Window:ResetConfig(silent)
	for _, object in self.Flags do
		if type(object) == "table" and type(object.Reset) == "function" then
			pcall(object.Reset, object, silent == true)
		end
	end
end

function Window:SaveConfig()
	return HttpService:JSONEncode(self:GetConfig())
end

function Window:LoadConfig(json, silent)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if ok and type(data) == "table" then
		self:SetConfig(data, silent)
		return true
	end
	return false
end

-- Built-in safe file-backed Config Profile Manager (auto-falls back to memory when file APIs are unavailable)
function Window:CreateConfigManager(folderName)
	local folder = tostring(folderName or "LunorConfigs"):gsub("[^%w_%-/]", "_")
	local hasFS = type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(isfile) == "function"
		and type(readfile) == "function"
		and type(writefile) == "function"
	local memStore = {}
	local memAuto = nil

	local function ensureDir()
		if hasFS then
			pcall(function()
				if not isfolder(folder) then
					makefolder(folder)
				end
			end)
		end
	end

	local function cleanName(name)
		local s = tostring(name or "default"):gsub("[^%w_%- ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		return s ~= "" and s or "default"
	end

	local function profilePath(name)
		return folder .. "/" .. cleanName(name) .. ".json"
	end

	local autoPath = folder .. "/_autoload.txt"
	local win = self
	local mgr = { Folder = folder, UsingFileSystem = hasFS }

	function mgr:Save(name)
		local key = cleanName(name)
		local json = win:SaveConfig()
		memStore[key] = json
		if hasFS then
			ensureDir()
			local ok = pcall(writefile, profilePath(key), json)
			return ok, key
		end
		return true, key
	end

	function mgr:Load(name, silent)
		local key = cleanName(name)
		local json = memStore[key]
		if hasFS then
			local ok, raw = pcall(function()
				local fp = profilePath(key)
				return isfile(fp) and readfile(fp) or nil
			end)
			if ok and type(raw) == "string" and raw ~= "" then
				json = raw
				memStore[key] = raw
			end
		end
		if type(json) ~= "string" then
			return false, "Profile not found"
		end
		return win:LoadConfig(json, silent), key
	end

	function mgr:Delete(name)
		local key = cleanName(name)
		memStore[key] = nil
		if memAuto == key then
			memAuto = nil
		end
		if hasFS and type(delfile) == "function" then
			pcall(function()
				local fp = profilePath(key)
				if isfile(fp) then
					delfile(fp)
				end
			end)
		end
		return true
	end

	function mgr:List()
		local seen = {}
		local out = {}
		for k in pairs(memStore) do
			if not seen[k] then
				seen[k] = true
				table.insert(out, k)
			end
		end
		if hasFS and type(listfiles) == "function" then
			ensureDir()
			local ok, files = pcall(listfiles, folder)
			if ok and type(files) == "table" then
				for _, fp in ipairs(files) do
					local base = tostring(fp):match("([^/\]+)%.json$")
					if base and not seen[base] then
						seen[base] = true
						table.insert(out, base)
					end
				end
			end
		end
		table.sort(out)
		return out
	end

	function mgr:SetAutoLoad(name)
		local key = name and cleanName(name) or nil
		memAuto = key
		if hasFS then
			ensureDir()
			pcall(function()
				if key then
					writefile(autoPath, key)
				elseif type(delfile) == "function" and isfile(autoPath) then
					delfile(autoPath)
				end
			end)
		end
		return key
	end

	function mgr:GetAutoLoad()
		if hasFS then
			local ok, raw = pcall(function()
				return isfile(autoPath) and readfile(autoPath) or nil
			end)
			if ok and type(raw) == "string" and raw ~= "" then
				memAuto = cleanName(raw)
			end
		end
		return memAuto
	end

	function mgr:LoadAuto(silent)
		local key = self:GetAutoLoad()
		if key then
			return self:Load(key, silent)
		end
		return false
	end

	function mgr:Export(name)
		if name then
			local key = cleanName(name)
			if memStore[key] then
				return memStore[key]
			end
			if hasFS then
				local ok, raw = pcall(function()
					local fp = profilePath(key)
					return isfile(fp) and readfile(fp) or nil
				end)
				if ok and type(raw) == "string" then
					return raw
				end
			end
		end
		return win:SaveConfig()
	end

	function mgr:Import(name, json)
		local key = cleanName(name)
		local ok = win:LoadConfig(json)
		if ok then
			memStore[key] = json
			if hasFS then
				ensureDir()
				pcall(writefile, profilePath(key), json)
			end
		end
		return ok, key
	end

	self.Configs = mgr
	return mgr
end

-- Managed safe loop scheduler (auto-stops on Window:Destroy(), safe recursive task.delay + pcall)
function Window:AddLoop(name, interval, callback)
	if type(interval) == "function" then
		callback = interval
		interval = 0.25
	end
	local key = tostring(name or ("loop_" .. tostring(os.clock())))
	if self._loops[key] then
		self._loops[key]:Destroy()
	end

	local win = self
	local running = false
	local destroyed = false
	local step = math.max(0.016, tonumber(interval) or 0.25)
	local token = 0
	local lastErrTime = 0

	local loop = { Name = key }

	local function schedule(myToken)
		if destroyed or win._destroyed or not running or myToken ~= token then
			return
		end
		local ok, err = pcall(callback, loop)
		if not ok then
			local now = os.clock()
			if now - lastErrTime >= 2 then
				lastErrTime = now
				warn("[Loop:" .. key .. "] " .. tostring(err))
			end
		end
		if not destroyed and not win._destroyed and running and myToken == token then
			task.delay(step, function()
				schedule(myToken)
			end)
		end
	end

	function loop:Start()
		if destroyed or win._destroyed or running then
			return
		end
		running = true
		token += 1
		local t = token
		task.defer(function()
			schedule(t)
		end)
	end

	function loop:Stop()
		running = false
		token += 1
	end

	function loop:SetEnabled(enabled)
		if enabled then
			self:Start()
		else
			self:Stop()
		end
	end

	function loop:SetInterval(sec)
		step = math.max(0.016, tonumber(sec) or step)
	end

	function loop:IsRunning()
		return running and not destroyed and not win._destroyed
	end

	function loop:Destroy()
		destroyed = true
		running = false
		token += 1
		if win._loops[key] == self then
			win._loops[key] = nil
		end
	end

	self._loops[key] = loop
	self.maid:Give(loop)
	return loop
end

function Window:BindToggleLoop(toggleOrFlag, interval, callback)
	local flagName = type(toggleOrFlag) == "string" and toggleOrFlag or (type(toggleOrFlag) == "table" and toggleOrFlag._flag)
	local loopName = flagName or ("toggle_loop_" .. tostring(os.clock()))
	local loop = self:AddLoop(loopName, interval, callback)

	if type(toggleOrFlag) == "table" and type(toggleOrFlag.OnChanged) == "function" then
		toggleOrFlag:OnChanged(function(val)
			loop:SetEnabled(val == true)
		end)
		if type(toggleOrFlag.GetValue) == "function" and toggleOrFlag:GetValue() == true then
			loop:Start()
		end
	elseif type(flagName) == "string" then
		self:OnFlagChanged(flagName, function(val)
			loop:SetEnabled(val == true)
		end)
		if self:GetFlag(flagName) == true then
			loop:Start()
		end
	end
	return loop
end

function Window:AddConnection(conn)
	return self.maid:Give(conn)
end

-- Sleek pure-OLED-black Modal Confirmation / Prompt Dialog API
function Window:Dialog(cfg)
	cfg = type(cfg) == "string" and { Title = "Confirm", Content = cfg } or cfg or {}
	Util.playSound("open")

	if self._activeDialog and self._activeDialog.Close then
		self._activeDialog:Close(true)
	end

	local overlay = create("TextButton", {
		Name = "ModalOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 60,
	}, self.Gui)
	tween(overlay, T.Fast, { BackgroundTransparency = 0.42 })

	local modal = create("Frame", {
		Name = "ModalCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.clamp(cfg.Width or 348, 260, 440), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 61,
	}, overlay)
	corner(modal, 18)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#0B0B0B")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060606")),
		}),
	}, modal)
	local mStroke = stroke(modal, C.pureWhite, 1.1, 0.14)
	create("UIGradient", {
		Rotation = 20,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#464646")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#323232")),
		}),
	}, mStroke)
	Util.topHighlight(modal, 0.65, 63)

	local mScale = create("UIScale", { Scale = 0.90 }, modal)
	tween(mScale, T.Spring or T.Fast, { Scale = 1 })

	local body = create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 62,
	}, modal)
	padding(body, 18, 18, 16, 18)
	Util.list(body, 12)

	-- Header row
	local hdr = create("Frame", {
		Name = "Header",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 62,
	}, body)
	local iconTile = create("Frame", {
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = Color3.fromHex("#151515"),
		BorderSizePixel = 0,
		ZIndex = 62,
	}, hdr)
	corner(iconTile, 9)
	stroke(iconTile, Color3.fromHex("#2F2F2F"), 1)
	local iconTone = cfg.Tone == "red" and C.red or (cfg.Tone == "green" and C.green or (cfg.Tone == "yellow" and C.yellow or C.pureWhite))
	Icons.create(iconTile, cfg.Icon or "alert", 15, iconTone, UDim2.fromScale(0.5, 0.5), 63)
	label({
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -42, 1, 0),
		Text = tostring(cfg.Title or "Confirm Action"),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 62,
	}, hdr)

	if cfg.Content and cfg.Content ~= "" then
		label({
			Name = "Message",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(cfg.Content),
			TextSize = 11,
			Font = F.Regular,
			TextColor3 = Color3.fromHex("#9A9A9A"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 62,
		}, body)
	end

	local promptBox
	if cfg.Input then
		local icfg = type(cfg.Input) == "table" and cfg.Input or {}
		promptBox = create("TextBox", {
			Name = "PromptInput",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Color3.fromHex("#070707"),
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			Text = tostring(icfg.Default or ""),
			PlaceholderText = tostring(icfg.Placeholder or "Type here..."),
			PlaceholderColor3 = C.muted,
			TextColor3 = C.pureWhite,
			TextSize = 11,
			Font = F.Medium,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 62,
		}, body)
		corner(promptBox, 9)
		padding(promptBox, 0, 12, 0, 12)
		stroke(promptBox, Color3.fromHex("#2B2B2B"), 1)
	end

	local btnDefs = type(cfg.Buttons) == "table" and #cfg.Buttons > 0 and cfg.Buttons or {
		{ Text = cfg.CancelText or "Cancel", Style = "cancel", Callback = cfg.OnCancel },
		{ Text = cfg.ConfirmText or "Confirm", Style = "primary", Callback = cfg.OnConfirm },
	}

	local btnRow = create("Frame", {
		Name = "Buttons",
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 62,
	}, body)

	local closed = false
	local escConn
	local dialog = { Instance = overlay, _win = self }
	function dialog:Close(instant)
		if closed then
			return
		end
		closed = true
		if escConn then
			escConn:Disconnect()
		end
		if self._win and self._win._activeDialog == self then
			self._win._activeDialog = nil
		end
		if instant then
			if overlay.Parent then
				overlay:Destroy()
			end
			return
		end
		tween(mScale, T.Fast, { Scale = 0.92 })
		local t = tween(overlay, T.Fast, { BackgroundTransparency = 1 })
		if t and t.PlaybackState ~= Enum.PlaybackState.Completed then
			t.Completed:Once(function()
				if overlay.Parent then
					overlay:Destroy()
				end
			end)
		elseif overlay.Parent then
			overlay:Destroy()
		end
	end
	function dialog:Destroy()
		self:Close(true)
	end
	self._activeDialog = dialog

	local n = #btnDefs
	local gap = 8
	for i, bDef in ipairs(btnDefs) do
		local leftOff = i == 1 and 0 or (gap * 0.5)
		local rightOff = i == n and 0 or (gap * 0.5)
		local isDanger = bDef.Style == "danger" or bDef.Tone == "red" or bDef.Tone == "rose_prism"
		local isPrimary = bDef.Style == "primary" or bDef.Tone == "mint" or bDef.Tone == "ice" or bDef.Tone == "aurora"
		local b = create("TextButton", {
			Name = "DialogBtn_" .. i,
			Position = UDim2.new((i - 1) / n, leftOff, 0, 0),
			Size = UDim2.new(1 / n, -(leftOff + rightOff), 1, 0),
			BackgroundColor3 = isPrimary and C.pureWhite or (isDanger and Color3.fromHex("#1F1013") or Color3.fromHex("#141414")),
			AutoButtonColor = false,
			Text = tostring(bDef.Text or bDef.Name or "OK"),
			TextSize = 11,
			Font = F.Bold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = isPrimary and Color3.fromHex("#080808") or (isDanger and C.red or C.textSoft),
			BorderSizePixel = 0,
			ZIndex = 63,
		}, btnRow)
		corner(b, 99)
		stroke(b, isPrimary and C.pureWhite or (isDanger and C.red or Color3.fromHex("#2C2C2C")), 1, isDanger and 0.45 or 0.15)
		b.MouseButton1Click:Connect(function()
			Util.playSound("click")
			local val = promptBox and promptBox.Text or nil
			if bDef.CloseOnClick ~= false then
				dialog:Close()
			end
			if type(bDef.Callback) == "function" then
				task.spawn(bDef.Callback, val, dialog)
			end
		end)
	end

	if cfg.DismissOnBackdrop ~= false then
		overlay.MouseButton1Click:Connect(function()
			Util.playSound("close")
			dialog:Close()
		end)
	end
	escConn = UserInputService.InputBegan:Connect(function(inp)
		if inp.KeyCode == Enum.KeyCode.Escape then
			dialog:Close()
		end
	end)
	self.maid:Give(dialog)
	return dialog
end

-- Optional compact draggable pure-OLED-black Watermark HUD pill
function Window:CreateWatermark(cfg)
	cfg = type(cfg) == "string" and { Text = cfg } or cfg or {}
	local pill = create("Frame", {
		Name = "Watermark",
		AnchorPoint = Vector2.new(0, 0),
		Position = cfg.Position or UDim2.fromOffset(14, 14),
		Size = UDim2.new(0, 0, 0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		Visible = cfg.Visible ~= false,
		ZIndex = 46,
	}, self.Gui)
	corner(pill, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#070707")),
		}),
	}, pill)
	stroke(pill, Color3.fromHex("#2C2C2C"), 1, 0.1)
	padding(pill, 0, 12, 0, 10)
	Util.hlist(pill, 7, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Left)

	local dot = create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = cfg.DotColor or C.green,
		BorderSizePixel = 0,
		ZIndex = 47,
	}, pill)
	corner(dot, 99)
	Util.pulseDot(dot, self.maid, 2.2)

	local txt = label({
		LayoutOrder = 2,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = tostring(cfg.Text or (self.Title .. " • v" .. Library.Version)),
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		ZIndex = 47,
	}, pill)

	-- Smooth touch + mouse dragging clamped to viewport (enabled by default)
	if cfg.Draggable ~= false then
		local dragging = false
		local startPt, startPos = Vector2.zero, pill.Position
		pill.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				startPt = Vector2.new(inp.Position.X, inp.Position.Y)
				startPos = pill.Position
			end
		end)
		self.maid:Give(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local delta = Vector2.new(inp.Position.X, inp.Position.Y) - startPt
				local cam = Workspace.CurrentCamera
				local vw = cam and cam.ViewportSize.X or 1280
				local vh = cam and cam.ViewportSize.Y or 720
				local pw = math.max(80, pill.AbsoluteSize.X)
				local nx = startPos.X.Scale * vw + startPos.X.Offset + delta.X
				local ny = startPos.Y.Scale * vh + startPos.Y.Offset + delta.Y
				pill.Position = UDim2.fromOffset(
					math.clamp(nx, 8, math.max(8, vw - pw - 8)),
					math.clamp(ny, 8, math.max(8, vh - 36))
				)
			end
		end))
		self.maid:Give(UserInputService.InputEnded:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
			end
		end))
	end

	local wm = { Instance = pill, Label = txt, Dot = dot }
	function wm:SetText(s)
		txt.Text = tostring(s or "")
	end
	function wm:SetVisible(v)
		pill.Visible = v == true
	end
	function wm:IsVisible()
		return pill.Visible == true
	end
	function wm:SetPosition(udim2)
		pill.Position = udim2
	end
	function wm:Destroy()
		pill:Destroy()
	end
	self.maid:Give(wm)
	self.Watermark = wm
	return wm
end

-- ============================================================================
-- Floating Top-Level Tooltip Engine (never clipped by ScrollingFrames)
-- ============================================================================
function Window:_ensureTooltip()
	if self._tooltipFrame and self._tooltipFrame.Parent then
		return self._tooltipFrame
	end
	local tip = create("Frame", {
		Name = "FloatingTooltip",
		Size = UDim2.new(0, 0, 0, 26),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 72,
	}, self.Gui)
	corner(tip, 8)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#171717")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#090909")),
		}),
	}, tip)
	stroke(tip, Color3.fromHex("#343434"), 1, 0.08)
	padding(tip, 5, 10, 5, 10)
	local lbl = label({
		Name = "TipText",
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = Color3.fromHex("#E6E6E6"),
		TextWrapped = true,
		ZIndex = 73,
	}, tip)
	create("UISizeConstraint", { MaxSize = Vector2.new(280, 120) }, lbl)
	self._tooltipFrame = tip
	self._tooltipLabel = lbl
	return tip
end

function Window:_showTooltip(text, owner)
	if self._destroyed or type(text) ~= "string" or text == "" then
		return
	end
	local tip = self:_ensureTooltip()
	self._tooltipOwner = owner
	self._tooltipLabel.Text = text
	local cam = Workspace.CurrentCamera
	local vw = cam and cam.ViewportSize.X or 1280
	local vh = cam and cam.ViewportSize.Y or 720
	local estW = math.clamp(#text * 5.8 + 24, 80, 300)
	local ax, ay = vw * 0.5 - estW * 0.5, 48
	if owner and owner.AbsolutePosition and owner.AbsoluteSize then
		ax = owner.AbsolutePosition.X + math.min(24, owner.AbsoluteSize.X * 0.1)
		ay = owner.AbsolutePosition.Y - 32
		if ay < 10 then
			ay = owner.AbsolutePosition.Y + owner.AbsoluteSize.Y + 6
		end
	end
	tip.Position = UDim2.fromOffset(
		math.clamp(ax, 10, math.max(10, vw - estW - 10)),
		math.clamp(ay, 10, math.max(10, vh - 44))
	)
	tip.Visible = true
end

function Window:_hideTooltip(owner)
	if owner ~= nil and self._tooltipOwner ~= nil and self._tooltipOwner ~= owner then
		return
	end
	self._tooltipOwner = nil
	if self._tooltipFrame then
		self._tooltipFrame.Visible = false
	end
end

-- ============================================================================
-- Compact Draggable Active Keybinds HUD (Window:CreateKeybindList)
-- ============================================================================
function Window:_registerKeybind(kbObj)
	for _, existing in ipairs(self._keybinds) do
		if existing == kbObj then
			return
		end
	end
	table.insert(self._keybinds, kbObj)
	self:_refreshKeybindList()
end

function Window:_unregisterKeybind(kbObj)
	for i, existing in ipairs(self._keybinds) do
		if existing == kbObj then
			table.remove(self._keybinds, i)
			break
		end
	end
	self:_refreshKeybindList()
end

function Window:_refreshKeybindList()
	if self.KeybindList and type(self.KeybindList.Refresh) == "function" then
		self.KeybindList:Refresh()
	end
end

function Window:CreateKeybindList(cfg)
	cfg = cfg or {}
	if self.KeybindList and self.KeybindList.Destroy then
		self.KeybindList:Destroy()
	end

	local panel = create("Frame", {
		Name = "KeybindListHUD",
		Position = cfg.Position or UDim2.fromOffset(14, 52),
		Size = UDim2.fromOffset(math.clamp(cfg.Width or 210, 170, 300), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		Visible = cfg.Visible == true,
		ZIndex = 46,
	}, self.Gui)
	corner(panel, 13)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#121212")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060606")),
		}),
	}, panel)
	stroke(panel, Color3.fromHex("#2B2B2B"), 1, 0.1)
	padding(panel, 9, 10, 9, 10)
	Util.list(panel, 6)

	local hdr = create("Frame", {
		Name = "Header",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 47,
	}, panel)
	Icons.create(hdr, "keyboard", 13, C.pureWhite, UDim2.new(0, 7, 0.5, 0), 48)
	label({
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -48, 1, 0),
		Text = tostring(cfg.Title or "Keybinds"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		ZIndex = 48,
	}, hdr)
	local cntLbl = label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(28, 16),
		Text = "0",
		TextSize = 9,
		Font = Enum.Font.Code,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 48,
	}, hdr)

	local div = create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#222222"),
		BorderSizePixel = 0,
		ZIndex = 47,
	}, panel)
	local _ = div

	local rowsHolder = create("Frame", {
		Name = "Rows",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 47,
	}, panel)
	local rowsLayout = Util.list(rowsHolder, 4)

	-- Draggable header/card
	if cfg.Draggable ~= false then
		local dragging = false
		local startPt, startPos = Vector2.zero, panel.Position
		panel.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				startPt = Vector2.new(inp.Position.X, inp.Position.Y)
				startPos = panel.Position
			end
		end)
		self.maid:Give(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local delta = Vector2.new(inp.Position.X, inp.Position.Y) - startPt
				local cam = Workspace.CurrentCamera
				local vw = cam and cam.ViewportSize.X or 1280
				local vh = cam and cam.ViewportSize.Y or 720
				local nx = startPos.X.Scale * vw + startPos.X.Offset + delta.X
				local ny = startPos.Y.Scale * vh + startPos.Y.Offset + delta.Y
				panel.Position = UDim2.fromOffset(
					math.clamp(nx, 8, math.max(8, vw - panel.Size.X.Offset - 8)),
					math.clamp(ny, 8, math.max(8, vh - 60))
				)
			end
		end))
		self.maid:Give(UserInputService.InputEnded:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
			end
		end))
	end

	local win = self
	local hud = { Instance = panel }
	function hud:Refresh()
		for _, c in ipairs(rowsHolder:GetChildren()) do
			if c ~= rowsLayout then
				c:Destroy()
			end
		end
		local boundCount = 0
		for i, kb in ipairs(win._keybinds) do
			local keyVal = type(kb.GetValue) == "function" and kb:GetValue() or kb.Value
			if keyVal then
				boundCount += 1
				local keyName = typeof(keyVal) == "EnumItem" and keyVal.Name or tostring(keyVal)
				local r = create("Frame", {
					Name = "KB_" .. i,
					LayoutOrder = i,
					Size = UDim2.new(1, 0, 0, 20),
					BackgroundTransparency = 1,
					ZIndex = 47,
				}, rowsHolder)
				label({
					Size = UDim2.new(1, -56, 1, 0),
					Text = tostring(kb.Name or kb._flag or "Keybind"),
					TextSize = 10,
					Font = F.Regular,
					TextColor3 = C.textSoft,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 48,
				}, r)
				local badgeW = math.clamp(math.floor(#keyName * 6.2 + 14), 24, 90)
				local badge = create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(badgeW, 17),
					BackgroundColor3 = Color3.fromHex("#161616"),
					BorderSizePixel = 0,
					ZIndex = 48,
				}, r)
				corner(badge, 5)
				stroke(badge, Color3.fromHex("#303030"), 1)
				label({
					Size = UDim2.fromScale(1, 1),
					Text = keyName,
					TextSize = 9,
					Font = Enum.Font.Code,
					TextColor3 = C.pureWhite,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 49,
				}, badge)
			end
		end
		if boundCount == 0 then
			label({
				Size = UDim2.new(1, 0, 0, 18),
				Text = "No active keybinds",
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.muted,
				ZIndex = 48,
			}, rowsHolder)
		end
		cntLbl.Text = tostring(boundCount)
	end
	function hud:SetVisible(v)
		panel.Visible = v == true
		if panel.Visible then
			self:Refresh()
		end
	end
	function hud:IsVisible()
		return panel.Visible == true
	end
	function hud:SetPosition(udim2)
		panel.Position = udim2
	end
	function hud:Destroy()
		if win.KeybindList == self then
			win.KeybindList = nil
		end
		panel:Destroy()
	end

	hud:Refresh()
	self.maid:Give(hud)
	self.KeybindList = hud
	return hud
end

-- ============================================================================
-- Raycast-Style Quick Command Palette (Ctrl+K / Window:OpenCommandPalette)
-- ============================================================================
function Window:AddCommand(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	local entry = {
		Id = cfg.Id or ("cmd_" .. tostring(#self._commands + 1)),
		Title = tostring(cfg.Title or cfg.Name or "Command"),
		Subtitle = tostring(cfg.Subtitle or cfg.Description or "Action"),
		Icon = cfg.Icon or "command",
		Shortcut = cfg.Shortcut and tostring(cfg.Shortcut) or nil,
		Category = tostring(cfg.Category or "Command"),
		Callback = cfg.Callback,
	}
	table.insert(self._commands, entry)
	return entry
end

function Window:CloseCommandPalette(instant)
	if not self._cmdOverlay then
		return
	end
	local ov = self._cmdOverlay
	local sc = self._cmdScale
	self._cmdOverlay = nil
	self._cmdScale = nil
	if self._cmdKeyConn then
		self._cmdKeyConn:Disconnect()
		self._cmdKeyConn = nil
	end
	if instant then
		if ov.Parent then
			ov:Destroy()
		end
		return
	end
	if sc then
		tween(sc, T.Fast, { Scale = 0.93 })
	end
	local t = tween(ov, T.Fast, { BackgroundTransparency = 1 })
	if t and t.PlaybackState ~= Enum.PlaybackState.Completed then
		t.Completed:Once(function()
			if ov.Parent then
				ov:Destroy()
			end
		end)
	elseif ov.Parent then
		ov:Destroy()
	end
end

function Window:ToggleCommandPalette()
	if self._cmdOverlay and self._cmdOverlay.Parent then
		self:CloseCommandPalette()
	else
		self:OpenCommandPalette()
	end
end

function Window:OpenCommandPalette(initialQuery)
	if self._destroyed then
		return
	end
	self:CloseCommandPalette(true)
	self:_closePopovers()
	Util.playSound("open")

	local win = self
	local overlay = create("TextButton", {
		Name = "CommandPaletteOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 64,
	}, self.Gui)
	tween(overlay, T.Fast, { BackgroundTransparency = 0.44 })

	local card = create("Frame", {
		Name = "CommandPaletteCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.44, 0),
		Size = UDim2.fromOffset(472, 344),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 65,
	}, overlay)
	corner(card, 16)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#0A0A0A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, card)
	local cStroke = stroke(card, C.pureWhite, 1.1, 0.12)
	create("UIGradient", {
		Rotation = 18,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#484848")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#363636")),
		}),
	}, cStroke)
	Util.topHighlight(card, 0.65, 67)
	local cardScale = create("UIScale", { Scale = 0.92 }, card)
	tween(cardScale, T.Spring or T.Fast, { Scale = 1 })

	self._cmdOverlay = overlay
	self._cmdScale = cardScale

	-- Top search input bar (transparent over card's rounded vertical OLED gradient — zero rx=0 corner bleed)
	local topBar = create("Frame", {
		Name = "InputBar",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 66,
	}, card)
	Icons.create(topBar, "command", 15, C.pureWhite, UDim2.new(0, 22, 0.5, 0), 67)
	local queryBox = create("TextBox", {
		Name = "PaletteInput",
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -102, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = tostring(initialQuery or ""),
		PlaceholderText = "Type a command, tab, or control...",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.pureWhite,
		TextSize = 13,
		Font = F.Medium,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 67,
	}, topBar)
	local escPill = create("TextButton", {
		Name = "EscBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(38, 22),
		BackgroundColor3 = Color3.fromHex("#181818"),
		AutoButtonColor = false,
		Text = "ESC",
		TextSize = 9,
		Font = Enum.Font.Code,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		ZIndex = 67,
	}, topBar)
	corner(escPill, 6)
	stroke(escPill, Color3.fromHex("#2E2E2E"), 1)
	escPill.MouseButton1Click:Connect(function()
		win:CloseCommandPalette()
	end)

	create("Frame", {
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#222222"),
		BorderSizePixel = 0,
		ZIndex = 66,
	}, card)

	local results = create("ScrollingFrame", {
		Name = "Results",
		Position = UDim2.fromOffset(0, 49),
		Size = UDim2.new(1, 0, 1, -77),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#3A3A3A"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 66,
	}, card)
	padding(results, 8, 10, 8, 10)
	local resLayout = Util.list(results, 4)

	-- Subtle footer keyboard hints
	create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -28),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#1D1D1D"),
		BorderSizePixel = 0,
		ZIndex = 66,
	}, card)
	local footer = create("Frame", {
		Name = "Footer",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 66,
	}, card)
	local statusLbl = label({
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Text = "↑↓ Navigate   •   ↵ Execute   •   ESC Close",
		TextSize = 9,
		Font = Enum.Font.Code,
		TextColor3 = C.muted,
		ZIndex = 67,
	}, footer)

	-- Gather all entries (custom commands + built-in actions + tabs + controls)
	local pool = {}
	for _, c in ipairs(self._commands) do
		table.insert(pool, c)
	end
	local builtins = {
		{ Title = "Hide / Minimize Window", Subtitle = "Collapse into sleek floating dock" .. (win.ToggleKey and (" (" .. win.ToggleKey.Name .. ")") or ""), Icon = "minimize", Category = "Window", Callback = function() win:SetVisible(false) end },
		{ Title = "Cycle Hide Dock Style", Subtitle = "Switch island / orb / pill / notch", Icon = "dock", Category = "Window", Callback = function()
			local order = { "island", "orb", "pill", "notch" }
			local cur = win:GetFloatingStyle()
			local nxt = order[1]
			for i, k in ipairs(order) do
				if k == cur then
					nxt = order[(i % #order) + 1]
					break
				end
			end
			win:SetFloatingStyle(nxt)
			win:Notify({ Title = "Hide Dock Style", Content = "Switched to: " .. nxt:upper(), Type = "info", Duration = 2 })
		end },
		{ Title = "Center Window", Subtitle = "Reset window position to screen center", Icon = "compass", Category = "Window", Callback = function() win:Center() end },
		{ Title = "Toggle Sidebar", Subtitle = "Expand or collapse secondary tabs rail", Icon = "sidebar", Category = "Window", Callback = function() win:ToggleSidebar() end },
		{ Title = "Toggle UI Sounds", Subtitle = "Mute or unmute hover & click audio", Icon = "volume", Category = "Audio", Callback = function() win:SetSoundsEnabled(not win:IsSoundsEnabled()) end },
		{ Title = "Show Daily Streak", Subtitle = "Replay floating animated flame streak GUI", Icon = "flame", Category = "Streak", Callback = function() win:ShowStreak({ Force = true, AutoRecord = false }) end },
		{ Title = "Reset All Flags", Subtitle = "Restore every control to default value", Icon = "refresh", Category = "Config", Callback = function() win:ResetConfig(false) end },
	}
	if self.StatusBar then
		table.insert(builtins, {
			Title = "Toggle Status Bar HUD",
			Subtitle = "Show or hide compact telemetry bar",
			Icon = "pulse",
			Category = "HUD",
			Callback = function() win.StatusBar:SetVisible(not win.StatusBar:IsVisible()) end,
		})
	end
	if self.Watermark then
		table.insert(builtins, {
			Title = "Toggle Watermark HUD",
			Subtitle = "Show or hide floating status pill",
			Icon = "sparkle",
			Category = "HUD",
			Callback = function() win.Watermark:SetVisible(not win.Watermark.Instance.Visible) end,
		})
	end
	if self.KeybindList then
		table.insert(builtins, {
			Title = "Toggle Keybinds HUD",
			Subtitle = "Show or hide active keybinds overlay",
			Icon = "keyboard",
			Category = "HUD",
			Callback = function() win.KeybindList:SetVisible(not win.KeybindList.Instance.Visible) end,
		})
	end
	if self.Configs then
		table.insert(builtins, {
			Title = "Quick Save Config (default)",
			Subtitle = "Persist current flags via ConfigManager",
			Icon = "save",
			Category = "Config",
			Callback = function()
				win.Configs:Save("default")
				win:Notify({ Title = "Config Saved", Content = "Saved profile: default", Type = "success", Duration = 2 })
			end,
		})
	end
	for _, b in ipairs(builtins) do
		table.insert(pool, b)
	end
	for id, tabObj in pairs(self.tabsById) do
		table.insert(pool, {
			Title = tostring(tabObj.Name or id),
			Subtitle = "Jump to tab",
			Icon = tabObj.Icon or "grid",
			Category = "Tab",
			Callback = function()
				win:SetVisible(true)
				win:SelectTab(id)
			end,
		})
	end
	for _, item in ipairs(self.searchIndex) do
		if item.Tab and item.Name then
			table.insert(pool, {
				Title = tostring(item.Name),
				Subtitle = tostring(item.Kind or "Control") .. " • " .. tostring(item.Subtitle or ""),
				Icon = "sparkle",
				Category = tostring(item.Kind or "Item"),
				Callback = function()
					win:SetVisible(true)
					if item.Tab and item.Tab.Id then
						win:SelectTab(item.Tab.Id)
					end
				end,
			})
		end
	end

	local filtered = {}
	local rowBtns = {}
	local activeIdx = 1

	local function highlightActive()
		for i, info in ipairs(rowBtns) do
			local on = i == activeIdx
			info.btn.BackgroundColor3 = on and Color3.fromHex("#1B1B1B") or Color3.fromHex("#0A0A0A")
			info.stroke.Color = on and Color3.fromHex("#3D3D3D") or Color3.fromHex("#1A1A1A")
		end
	end

	local function executeIndex(idx)
		local item = filtered[idx]
		if not item then
			return
		end
		Util.playSound("click")
		win:CloseCommandPalette()
		if type(item.Callback) == "function" then
			task.spawn(item.Callback)
		end
	end

	local function rebuildResults(q)
		for _, c in ipairs(results:GetChildren()) do
			if c ~= resLayout and c.ClassName ~= "UIPadding" then
				c:Destroy()
			end
		end
		table.clear(filtered)
		table.clear(rowBtns)

		local needle = string.lower(tostring(q or "")):gsub("^%s+", ""):gsub("%s+$", "")
		for _, item in ipairs(pool) do
			if #filtered >= 24 then
				break
			end
			local hay = string.lower(item.Title .. " " .. item.Subtitle .. " " .. item.Category)
			if needle == "" or string.find(hay, needle, 1, true) then
				table.insert(filtered, item)
			end
		end
		activeIdx = math.min(math.max(1, activeIdx), math.max(1, #filtered))

		for i, item in ipairs(filtered) do
			local b = create("TextButton", {
				Name = "CmdRow_" .. i,
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = i == activeIdx and Color3.fromHex("#1B1B1B") or Color3.fromHex("#0A0A0A"),
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 67,
			}, results)
			corner(b, 9)
			local st = stroke(b, i == activeIdx and Color3.fromHex("#3D3D3D") or Color3.fromHex("#1A1A1A"), 1)
			local itile = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 8, 0.5, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundColor3 = Color3.fromHex("#141414"),
				BorderSizePixel = 0,
				ZIndex = 68,
			}, b)
			corner(itile, 6)
			stroke(itile, Color3.fromHex("#282828"), 1)
			Icons.create(itile, item.Icon or "command", 12, C.pureWhite, UDim2.fromScale(0.5, 0.5), 69)

			label({
				Position = UDim2.fromOffset(40, 4),
				Size = UDim2.new(1, -118, 0, 15),
				Text = item.Title,
				TextSize = 11,
				Font = F.Bold,
				TextColor3 = C.pureWhite,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 68,
			}, b)
			label({
				Position = UDim2.fromOffset(40, 19),
				Size = UDim2.new(1, -118, 0, 13),
				Text = item.Subtitle,
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 68,
			}, b)

			local tagText = tostring(item.Shortcut or item.Category)
			local tagW = math.clamp(math.floor(#tagText * 6.0 + 16), 34, 88)
			local tagPill = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(tagW, 18),
				BackgroundColor3 = Color3.fromHex("#121212"),
				BorderSizePixel = 0,
				ZIndex = 68,
			}, b)
			corner(tagPill, 99)
			stroke(tagPill, Color3.fromHex("#282828"), 1)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = tagText,
				TextSize = 9,
				Font = Enum.Font.Code,
				TextColor3 = C.textSoft,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 69,
			}, tagPill)

			b.MouseEnter:Connect(function()
				activeIdx = i
				highlightActive()
			end)
			b.MouseButton1Click:Connect(function()
				executeIndex(i)
			end)
			table.insert(rowBtns, { btn = b, stroke = st })
		end

		if #filtered == 0 then
			label({
				Size = UDim2.new(1, 0, 0, 48),
				Text = "No matching commands or tabs.",
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 67,
			}, results)
		end
		statusLbl.Text = string.format("%d results   •   ↑↓ Navigate   •   ↵ Run   •   ESC Close", #filtered)
	end

	queryBox:GetPropertyChangedSignal("Text"):Connect(function()
		activeIdx = 1
		rebuildResults(queryBox.Text)
	end)
	queryBox.FocusLost:Connect(function(enterPressed)
		if enterPressed and #filtered > 0 then
			executeIndex(activeIdx)
		end
	end)
	overlay.MouseButton1Click:Connect(function()
		win:CloseCommandPalette()
	end)
	self._cmdKeyConn = UserInputService.InputBegan:Connect(function(inp)
		if inp.KeyCode == Enum.KeyCode.Escape then
			win:CloseCommandPalette()
		elseif inp.KeyCode == Enum.KeyCode.Down and #filtered > 0 then
			activeIdx = (activeIdx % #filtered) + 1
			highlightActive()
		elseif inp.KeyCode == Enum.KeyCode.Up and #filtered > 0 then
			activeIdx = ((activeIdx - 2) % #filtered) + 1
			highlightActive()
		elseif inp.KeyCode == Enum.KeyCode.Return and #filtered > 0 then
			executeIndex(activeIdx)
		end
	end)

	rebuildResults(queryBox.Text)
	pcall(function()
		queryBox:CaptureFocus()
	end)
	return overlay
end

-- 1-line helper to mount a complete Config Profile Manager UI inside any Section
function Window:RegisterConfigUI(section, cfg)
	cfg = cfg or {}
	local mgr = self.Configs or self:CreateConfigManager(cfg.Folder or "LunorConfigs")
	local win = self
	local nameInput = section:AddInput({
		Name = cfg.InputName or "Profile Name",
		Description = mgr.UsingFileSystem and ("Stored in " .. mgr.Folder .. "/*.json") or "In-memory session profile (Studio fallback).",
		Icon = "folder",
		Placeholder = "default",
		Default = cfg.DefaultProfile or "default",
		Flag = cfg.NameFlag or "ConfigProfileInput",
	})
	local listDropdown = section:AddDropdown({
		Name = cfg.ListName or "Saved Profiles",
		Description = "Pick an existing saved profile to load or delete.",
		Icon = "save",
		Searchable = true,
		Options = mgr:List(),
		Callback = function(choice)
			if type(choice) == "string" and choice ~= "" then
				nameInput:SetValue(choice, true)
			end
		end,
	})
	local function syncList()
		listDropdown:Refresh(mgr:List(), true)
	end
	local buttons = section:AddMultiButton({
		Name = cfg.ActionsName or "Profile Actions",
		Description = "Save, load, delete, or set auto-load profile.",
		Icon = "sliders",
		IconTone = "green",
		Buttons = {
			{
				Text = "Save",
				Tone = "mint",
				Callback = function()
					local ok, key = mgr:Save(nameInput:GetValue())
					syncList()
					win:Notify({ Title = ok and "Saved" or "Error", Content = "Profile: " .. tostring(key), Type = ok and "success" or "error", Duration = 2 })
				end,
			},
			{
				Text = "Load",
				Tone = "cyber",
				Callback = function()
					local ok, key = mgr:Load(nameInput:GetValue())
					if ok and type(cfg.OnLoaded) == "function" then
						pcall(cfg.OnLoaded, key)
					end
					win:Notify({ Title = ok and "Loaded" or "Not Found", Content = tostring(key), Type = ok and "success" or "warning", Duration = 2 })
				end,
			},
			{
				Text = "Auto",
				Tone = "prism",
				Callback = function()
					local key = mgr:SetAutoLoad(nameInput:GetValue())
					win:Notify({ Title = "AutoLoad", Content = tostring(key) .. " set.", Type = "info", Duration = 2 })
				end,
			},
			{
				Text = "Delete",
				Tone = "rose_prism",
				Callback = function()
					local key = nameInput:GetValue()
					mgr:Delete(key)
					syncList()
					win:Notify({ Title = "Deleted", Content = tostring(key), Type = "warning", Duration = 2 })
				end,
			},
		},
	})
	return { Manager = mgr, Input = nameInput, Dropdown = listDropdown, Buttons = buttons, Refresh = syncList }
end

local function formatShortKey(kc)
	if not kc then
		return nil
	end
	local n = typeof(kc) == "EnumItem" and kc.Name or tostring(kc)
	local map = {
		RightShift = "RShift",
		LeftShift = "LShift",
		RightControl = "RCtrl",
		LeftControl = "LCtrl",
		RightAlt = "RAlt",
		LeftAlt = "LAlt",
		Insert = "Ins",
		Delete = "Del",
		Backspace = "Bksp",
		Escape = "Esc",
	}
	return map[n] or n
end

function Window:GetActiveToggleCount()
	local count = 0
	for _, obj in pairs(self.Flags) do
		if type(obj) == "table" and (obj.Type == "Toggle" or obj.Type == "Checkbox") and type(obj.GetValue) == "function" then
			local ok, v = pcall(obj.GetValue, obj)
			if ok and v == true then
				count += 1
			end
		end
	end
	return count
end

function Window:_refreshFloatingStats()
	if not self.FloatingButton or not self.FloatingButton.Parent then
		return
	end
	local custom = self._floatingBadge
	local activeCount = self:GetActiveToggleCount()
	local badgeTxt = custom ~= nil and tostring(custom) or (activeCount > 0 and (tostring(activeCount) .. " ON") or "READY")
	local badgeLbl = self.FloatingButton:FindFirstChild("BadgeLabel", true)
	local badgePill = self.FloatingButton:FindFirstChild("BadgePill", true)
	if badgeLbl then
		if self._floatingStyle == "orb" then
			local orbTxt = custom ~= nil and tostring(custom) or tostring(activeCount)
			badgeLbl.Text = orbTxt
			if badgePill then
				badgePill.Visible = custom ~= nil or activeCount > 0
				local ow = math.clamp(math.floor(#orbTxt * 6.2 + 10), 17, 42)
				badgePill.Size = UDim2.fromOffset(ow, 17)
			end
		else
			badgeLbl.Text = badgeTxt
			local isLive = custom ~= nil or activeCount > 0
			badgeLbl.TextColor3 = isLive and Color3.fromHex("#86EFAC") or Color3.fromHex("#A3A3A3")
			if badgePill then
				local pw = math.clamp(math.floor(#badgeTxt * 5.8 + 14), 38, 86)
				badgePill.Size = UDim2.fromOffset(pw, 19)
				local bs = badgePill:FindFirstChildOfClass("UIStroke")
				if bs then
					bs.Color = isLive and Color3.fromHex("#1F4D32") or Color3.fromHex("#2B2B2B")
				end
			end
		end
	end
	local streakLbl = self.FloatingButton:FindFirstChild("StreakChipLabel", true)
	local streakChip = self.FloatingButton:FindFirstChild("StreakChip", true)
	if streakChip and streakLbl then
		local sn = self.StreakInfo and tonumber(self.StreakInfo.Streak) or 0
		if self._floatingShowStreak and sn > 0 then
			streakChip.Visible = true
			streakLbl.Text = tostring(sn)
		else
			streakChip.Visible = false
		end
	end
	local keyLbl = self.FloatingButton:FindFirstChild("KeyChipLabel", true)
	local keyChip = self.FloatingButton:FindFirstChild("KeyChip", true)
	if keyChip and keyLbl then
		local sk = self._floatingShowKey and formatShortKey(self.ToggleKey) or nil
		if sk then
			keyChip.Visible = true
			keyLbl.Text = sk
			keyChip.Size = UDim2.fromOffset(math.clamp(#sk * 6 + 12, 34, 62), 19)
		else
			keyChip.Visible = false
		end
	end
end

function Window:_spawnDockPulse()
	local fb = self.FloatingButton
	if not fb or not fb.Parent or not fb.Visible then
		return
	end
	local ring = create("Frame", {
		Name = "DockPulseRing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 47,
	}, fb)
	corner(ring, 99)
	local rs = stroke(ring, C.pureWhite, 1.4, 0.45)
	local rsc = create("UIScale", { Scale = 1 }, ring)
	tween(rsc, TweenInfo.new(0.48, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = self._floatingStyle == "orb" and 1.42 or 1.14 })
	local tw = tween(rs, TweenInfo.new(0.48, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1, Thickness = 0.4 })
	if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
		tw.Completed:Once(function()
			if ring.Parent then
				ring:Destroy()
			end
		end)
	else
		task.delay(0.5, function()
			if ring.Parent then
				ring:Destroy()
			end
		end)
	end
end

-- Build / rebuild the sleek pure-OLED Floating Minimized Dock ("island" | "orb" | "pill" | "notch")
function Window:_rebuildFloatingDock()
	if self._dockMaid then
		self._dockMaid:Destroy()
	end
	if self.FloatingButton and self.FloatingButton.Parent then
		self.FloatingButton:Destroy()
	end

	local dMaid = Util.Maid.new()
	self._dockMaid = dMaid

	local style = tostring(self._floatingStyle or "island"):lower()
	if style ~= "island" and style ~= "orb" and style ~= "pill" and style ~= "notch" then
		style = "island"
		self._floatingStyle = "island"
	end

	local titleStr = tostring(self._floatingText or self.Title or "Lunor UI")
	local iconName = self._floatingIcon or "lunor"
	local accent = self._accentColor or C.violet
	local activeCount = self:GetActiveToggleCount()
	local badgeTxt = self._floatingBadge ~= nil and tostring(self._floatingBadge)
		or (activeCount > 0 and (tostring(activeCount) .. " ON") or "READY")
	local badgeW = math.clamp(math.floor(#badgeTxt * 5.8 + 14), 38, 86)
	local streakNum = self.StreakInfo and tonumber(self.StreakInfo.Streak) or 0
	local hasStreak = self._floatingShowStreak and streakNum > 0
	local shortKey = self._floatingShowKey and formatShortKey(self.ToggleKey) or nil
	local keyW = shortKey and math.clamp(#shortKey * 6 + 12, 34, 62) or 0

	local dockW, dockH, defaultPos, dockAnchor, dockRadius
	local titleW = math.clamp(math.floor(#titleStr * 6.8 + 4), 48, 134)

	if style == "orb" then
		dockW, dockH = 52, 52
		dockRadius = 99
		dockAnchor = Vector2.new(0, 0)
		defaultPos = UDim2.new(0, 18, 0.5, -26)
	elseif style == "notch" then
		dockW = math.clamp(titleW + 84, 138, 224)
		dockH = 28
		dockRadius = 99
		dockAnchor = Vector2.new(0.5, 0)
		defaultPos = UDim2.new(0.5, 0, 0, 8)
	elseif style == "pill" then
		dockW = 10 + 26 + 8 + titleW + 8 + (shortKey and (keyW + 8) or 0) + 22 + 8
		dockW = math.clamp(dockW, 132, 290)
		dockH = 38
		dockRadius = 99
		dockAnchor = Vector2.new(0, 0)
		defaultPos = UDim2.new(0, 18, 0.5, -19)
	else
		-- "island": Dynamic Island floating dock (top-center, crisp sculpted OLED glass + quick actions!)
		local streakW = hasStreak and 38 or 0
		dockW = 8 + 28 + 9 + titleW + 7 + badgeW + (hasStreak and (5 + streakW) or 0) + 9 + 1 + 8 + 24 + 5 + 26 + 7
		dockW = math.clamp(dockW, 214, 410)
		dockH = 42
		dockRadius = 99
		dockAnchor = Vector2.new(0.5, 0)
		defaultPos = UDim2.new(0.5, 0, 0, 14)
	end

	local initPos = self._floatingCustomPos or defaultPos
	local shouldShow = (self._floatingMode == "Always" or self._floatingMode == true)
		or (self._floatingMode ~= false and self._floatingMode ~= "Never" and self._visible == false)

	local floatBtn = create("TextButton", {
		Name = "FloatingToggle",
		AnchorPoint = dockAnchor,
		Position = initPos,
		Size = UDim2.fromOffset(dockW, dockH),
		BackgroundColor3 = C.pureWhite,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Visible = shouldShow,
		ZIndex = 48,
	}, self.Gui)
	corner(floatBtn, dockRadius)

	-- Soft 4-layer feathered OLED drop halo behind the dock (zero hard shadow box!)
	for si = 1, 4 do
		local pad = si * 4
		local sh = create("Frame", {
			Name = "DockShadow_" .. si,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, si * 0.9),
			Size = UDim2.new(1, pad * 2, 1, pad * 2),
			BackgroundColor3 = Color3.fromHex("#000000"),
			BackgroundTransparency = 0.80 + si * 0.042,
			BorderSizePixel = 0,
			ZIndex = 46,
		}, floatBtn)
		corner(sh, 99)
	end

	-- Pure neutral OLED black sculpted body gradient
	create("UIGradient", {
		Name = "DockSurfaceGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#161616")),
			ColorSequenceKeypoint.new(0.48, Color3.fromHex("#0A0A0A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#040404")),
		}),
	}, floatBtn)

	-- Multi-stop metallic chrome bevel rim stroke
	local floatStroke = stroke(floatBtn, C.pureWhite, 1.15, 0.14)
	create("UIGradient", {
		Rotation = 22,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#5A5A5A")),
			ColorSequenceKeypoint.new(0.32, Color3.fromHex("#282828")),
			ColorSequenceKeypoint.new(0.66, Color3.fromHex("#1C1C1C")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#464646")),
		}),
	}, floatStroke)

	-- Crisp 1px top specular glass catchlight (fades gently at both sides)
	local topSheen = create("Frame", {
		Name = "TopSheen",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(style == "orb" and 0.52 or 0.72, 0, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 50,
	}, floatBtn)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.56),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topSheen)

	-- Subtle bottom hover aura hairline (neutral silver -> accent whisper on hover)
	local botGleam = create("Frame", {
		Name = "BottomGleam",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -1),
		Size = UDim2.new(style == "orb" and 0.44 or 0.48, 0, 0, 1),
		BackgroundColor3 = accent:Lerp(C.pureWhite, 0.35),
		BackgroundTransparency = style == "notch" and 0.45 or 0.85,
		BorderSizePixel = 0,
		ZIndex = 50,
	}, floatBtn)
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, botGleam)

	local floatScale = create("UIScale", { Scale = 1 }, floatBtn)
	self._floatScale = floatScale

	-- Style-specific inner layout
	local expandIconRef = nil
	if style == "orb" then
		-- Inner concentric metallic bezel ring
		local innerOrb = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(38, 38),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 49,
		}, floatBtn)
		corner(innerOrb, 99)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#1F1F1F")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#090909")),
			}),
		}, innerOrb)
		stroke(innerOrb, Color3.fromHex("#2F2F2F"), 1, 0.15)
		Icons.create(innerOrb, iconName, 19, C.pureWhite, UDim2.fromScale(0.5, 0.5), 50)

		-- Bottom-right live breathing status dot with dark ring cutout
		local dot = create("Frame", {
			Name = "StatusDot",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -4, 1, -4),
			Size = UDim2.fromOffset(9, 9),
			BackgroundColor3 = C.green,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, floatBtn)
		corner(dot, 99)
		stroke(dot, Color3.fromHex("#060606"), 2)
		Util.pulseDot(dot, dMaid, 2.2)

		-- Top-right active toggles count mini-badge
		local orbTxt = self._floatingBadge ~= nil and tostring(self._floatingBadge) or tostring(activeCount)
		local ow = math.clamp(math.floor(#orbTxt * 6.2 + 10), 17, 42)
		local bPill = create("Frame", {
			Name = "BadgePill",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 2, 0, -2),
			Size = UDim2.fromOffset(ow, 17),
			BackgroundColor3 = Color3.fromHex("#111111"),
			BorderSizePixel = 0,
			Visible = self._floatingBadge ~= nil or activeCount > 0,
			ZIndex = 53,
		}, floatBtn)
		corner(bPill, 99)
		stroke(bPill, Color3.fromHex("#4A4A4A"), 1)
		label({
			Name = "BadgeLabel",
			Size = UDim2.fromScale(1, 1),
			Text = orbTxt,
			TextSize = 9,
			Font = F.Bold,
			TextColor3 = C.pureWhite,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 54,
		}, bPill)

	elseif style == "notch" then
		-- Ultra-stealth slim top handle bar
		local dot = create("Frame", {
			Name = "StatusDot",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = C.green,
			BorderSizePixel = 0,
			ZIndex = 50,
		}, floatBtn)
		corner(dot, 99)
		Util.pulseDot(dot, dMaid, 2.4)

		Icons.create(floatBtn, iconName, 12, C.pureWhite, UDim2.new(0, 29, 0.5, 0), 50)
		label({
			Name = "Label",
			Position = UDim2.fromOffset(40, 0),
			Size = UDim2.new(1, -68, 1, 0),
			Text = titleStr,
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#EFEFEF"),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 50,
		}, floatBtn)
		expandIconRef = Icons.create(floatBtn, "chevdown", 11, Color3.fromHex("#9E9E9E"), UDim2.new(1, -15, 0.5, 0), 50)

	elseif style == "pill" then
		-- Sculpted logo coin
		local coin = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 49,
		}, floatBtn)
		corner(coin, 99)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#222222")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0D0D")),
			}),
		}, coin)
		stroke(coin, Color3.fromHex("#363636"), 1)
		Icons.create(coin, iconName, 13, C.pureWhite, UDim2.fromScale(0.5, 0.5), 50)

		local dot = create("Frame", {
			Name = "StatusDot",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, 1, 1, 1),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = C.green,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, coin)
		corner(dot, 99)
		stroke(dot, Color3.fromHex("#070707"), 1.6)
		Util.pulseDot(dot, dMaid, 2.3)

		local rx = 40
		label({
			Name = "Label",
			Position = UDim2.fromOffset(rx, 0),
			Size = UDim2.fromOffset(titleW, dockH),
			Text = titleStr,
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = C.pureWhite,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 50,
		}, floatBtn)

		-- Hotkey chip (e.g. RShift)
		local kChip = create("Frame", {
			Name = "KeyChip",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -30, 0.5, 0),
			Size = UDim2.fromOffset(math.max(34, keyW), 19),
			BackgroundColor3 = Color3.fromHex("#111111"),
			BorderSizePixel = 0,
			Visible = shortKey ~= nil,
			ZIndex = 50,
		}, floatBtn)
		corner(kChip, 6)
		stroke(kChip, Color3.fromHex("#2D2D2D"), 1)
		label({
			Name = "KeyChipLabel",
			Size = UDim2.fromScale(1, 1),
			Text = shortKey or "",
			TextSize = 9,
			Font = Enum.Font.Code,
			TextColor3 = Color3.fromHex("#9E9E9E"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 51,
		}, kChip)

		expandIconRef = Icons.create(floatBtn, "expand", 11, Color3.fromHex("#BFBFBF"), UDim2.new(1, -16, 0.5, 0), 50)

	else
		-- "island": Premium Dynamic Island floating dock
		local coin = create("Frame", {
			Name = "LogoCoin",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 7, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 49,
		}, floatBtn)
		corner(coin, 99)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#252525")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0D0D")),
			}),
		}, coin)
		stroke(coin, Color3.fromHex("#3C3C3C"), 1)
		Icons.create(coin, iconName, 14, C.pureWhite, UDim2.fromScale(0.5, 0.5), 50)

		-- Breathing emerald live status dot pinned to logo corner
		local dot = create("Frame", {
			Name = "StatusDot",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, 1, 1, 1),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = C.green,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, coin)
		corner(dot, 99)
		stroke(dot, Color3.fromHex("#070707"), 1.6)
		Util.pulseDot(dot, dMaid, 2.2)

		local cx = 44
		label({
			Name = "Label",
			Position = UDim2.fromOffset(cx, 0),
			Size = UDim2.fromOffset(titleW, dockH),
			Text = titleStr,
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#F5F5F5"),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 50,
		}, floatBtn)
		cx += titleW + 7

		-- Live active toggles badge pill (e.g. "3 ON" / "READY" / custom)
		local bPill = create("Frame", {
			Name = "BadgePill",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, cx, 0.5, 0),
			Size = UDim2.fromOffset(badgeW, 19),
			BackgroundColor3 = Color3.fromHex("#101010"),
			BorderSizePixel = 0,
			ZIndex = 50,
		}, floatBtn)
		corner(bPill, 99)
		stroke(bPill, activeCount > 0 and Color3.fromHex("#1F4D32") or Color3.fromHex("#2B2B2B"), 1)
		label({
			Name = "BadgeLabel",
			Size = UDim2.fromScale(1, 1),
			Text = badgeTxt,
			TextSize = 9,
			Font = F.Bold,
			TextColor3 = activeCount > 0 and Color3.fromHex("#86EFAC") or Color3.fromHex("#A3A3A3"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 51,
		}, bPill)
		cx += badgeW + 5

		-- Optional mini flame streak chip (auto-shown when daily streak exists!)
		local sChip = create("TextButton", {
			Name = "StreakChip",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, cx, 0.5, 0),
			Size = UDim2.fromOffset(38, 19),
			BackgroundColor3 = Color3.fromHex("#120D0A"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			Visible = hasStreak,
			ZIndex = 51,
		}, floatBtn)
		corner(sChip, 99)
		stroke(sChip, Color3.fromHex("#592A14"), 1)
		Icons.create(sChip, "flame", 10, Color3.fromHex("#FF7A2F"), UDim2.new(0, 10, 0.5, 0), 52)
		label({
			Name = "StreakChipLabel",
			Position = UDim2.fromOffset(17, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Text = tostring(streakNum),
			TextSize = 9,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#FFB07C"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 52,
		}, sChip)
		sChip.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:ShowStreak({ Force = true, AutoRecord = false })
		end)

		-- Right quick action cluster: hairline divider + Ctrl+K Search micro button + Sculpted Expand Open button
		local vDiv = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -69, 0.5, 0),
			Size = UDim2.fromOffset(1, 16),
			BackgroundColor3 = Color3.fromHex("#282828"),
			BorderSizePixel = 0,
			ZIndex = 50,
		}, floatBtn)
		local _ = vDiv

		local qSearch = create("TextButton", {
			Name = "QuickSearch",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -38, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Color3.fromHex("#111111"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 52,
		}, floatBtn)
		corner(qSearch, 99)
		local qsStroke = stroke(qSearch, Color3.fromHex("#2B2B2B"), 1)
		local qsIcon = Icons.create(qSearch, "search", 11, Color3.fromHex("#A3A3A3"), UDim2.fromScale(0.5, 0.5), 53)
		qSearch.MouseEnter:Connect(function()
			tween(qsStroke, T.Fast, { Color = Color3.fromHex("#4D4D4D") })
			qsIcon.setColor(C.pureWhite, T.Fast)
		end)
		qSearch.MouseLeave:Connect(function()
			tween(qsStroke, T.Fast, { Color = Color3.fromHex("#2B2B2B") })
			qsIcon.setColor(Color3.fromHex("#A3A3A3"), T.Fast)
		end)
		qSearch.MouseButton1Click:Connect(function()
			Util.playSound("open")
			self:SetVisible(true)
			task.delay(0.08, function()
				if not self._destroyed and self.OpenCommandPalette then
					self:OpenCommandPalette()
				end
			end)
		end)

		local openChip = create("Frame", {
			Name = "OpenChip",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 50,
		}, floatBtn)
		corner(openChip, 99)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#282828")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#111111")),
			}),
		}, openChip)
		stroke(openChip, Color3.fromHex("#4A4A4A"), 1)
		expandIconRef = Icons.create(openChip, "expand", 11, C.pureWhite, UDim2.fromScale(0.5, 0.5), 51)
	end

	-- Smart touch/mouse drag (6px tap threshold) + smooth magnetic edge snap
	local fDragging, fMoved = false, false
	local fStartPt, fStartPos = Vector2.zero, floatBtn.Position
	floatBtn.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			fDragging = true
			fMoved = false
			fStartPt = Vector2.new(inp.Position.X, inp.Position.Y)
			fStartPos = floatBtn.Position
			tween(floatScale, T.Press, { Scale = 0.93 })
		end
	end)
	dMaid:Give(UserInputService.InputChanged:Connect(function(inp)
		if fDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - fStartPt
			if delta.Magnitude >= 6 then
				fMoved = true
			end
			if fMoved then
				local cam = Workspace.CurrentCamera
				local vw = cam and cam.ViewportSize.X or 1280
				local vh = cam and cam.ViewportSize.Y or 720
				local baseLeft = fStartPos.X.Scale * vw + fStartPos.X.Offset - dockAnchor.X * dockW
				local baseTop = fStartPos.Y.Scale * vh + fStartPos.Y.Offset - dockAnchor.Y * dockH
				local nx = math.clamp(baseLeft + delta.X, 8, math.max(8, vw - dockW - 8))
				local ny = math.clamp(baseTop + delta.Y, 8, math.max(8, vh - dockH - 8))
				floatBtn.AnchorPoint = Vector2.zero
				dockAnchor = Vector2.zero
				floatBtn.Position = UDim2.fromOffset(nx, ny)
			end
		end
	end))
	dMaid:Give(UserInputService.InputEnded:Connect(function(inp)
		if fDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
			fDragging = false
			tween(floatScale, T.Spring or T.Fast, { Scale = 1 })
			if fMoved then
				local cam = Workspace.CurrentCamera
				local vw = cam and cam.ViewportSize.X or 1280
				local vh = cam and cam.ViewportSize.Y or 720
				local curX = floatBtn.Position.X.Scale * vw + floatBtn.Position.X.Offset
				local curY = floatBtn.Position.Y.Scale * vh + floatBtn.Position.Y.Offset
				if self._floatingSnap then
					if style == "orb" or style == "pill" then
						-- Magnetic snap to nearest left/right screen edge
						local snapX = (curX + dockW * 0.5) < (vw * 0.5) and 14 or math.max(14, vw - dockW - 14)
						local goal = UDim2.fromOffset(snapX, math.clamp(curY, 12, math.max(12, vh - dockH - 12)))
						self._floatingCustomPos = goal
						tween(floatBtn, T.Spring or T.Smooth, { Position = goal })
					else
						-- Snap cleanly to center if dropped near horizontal center
						if math.abs((curX + dockW * 0.5) - vw * 0.5) < 56 then
							local snapY = curY < 48 and (style == "notch" and 8 or 14) or (curY > vh - dockH - 48 and (vh - dockH - 14) or curY)
							local goal = UDim2.fromOffset(math.floor((vw - dockW) * 0.5), snapY)
							self._floatingCustomPos = goal
							tween(floatBtn, T.Spring or T.Smooth, { Position = goal })
						else
							self._floatingCustomPos = floatBtn.Position
						end
					end
				else
					self._floatingCustomPos = floatBtn.Position
				end
			else
				Util.playSound("open")
				self:Toggle()
			end
		end
	end))
	floatBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(floatStroke, T.Fast, { Transparency = 0 })
		tween(botGleam, T.Fast, { BackgroundTransparency = 0.25 })
		tween(floatScale, T.Fast, { Scale = 1.035 })
		if expandIconRef then
			expandIconRef.setColor(C.pureWhite, T.Fast)
		end
	end)
	floatBtn.MouseLeave:Connect(function()
		tween(floatStroke, T.Fast, { Transparency = 0.14 })
		tween(botGleam, T.Fast, { BackgroundTransparency = style == "notch" and 0.45 or 0.85 })
		tween(floatScale, T.Fast, { Scale = 1 })
	end)

	self.FloatingButton = floatBtn
	self._floatAnchor = dockAnchor
	self.maid:Give(dMaid)
	return floatBtn
end

function Window:_syncFloatingButton(animateIn)
	if not self.FloatingButton then
		return
	end
	local want
	if self._floatingMode == false or self._floatingMode == "Never" then
		want = false
	elseif self._floatingMode == true or self._floatingMode == "Always" then
		want = true
	else
		want = not self._visible
	end
	local wasVisible = self.FloatingButton.Visible
	self.FloatingButton.Visible = want
	if want then
		self:_refreshFloatingStats()
		if animateIn and not wasVisible and self._floatScale then
			self._floatScale.Scale = 0.76
			tween(self._floatScale, T.Spring or TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			self:_spawnDockPulse()
		end
	end
end

function Window:SetFloatingButton(mode)
	self._floatingMode = mode
	self:_syncFloatingButton(true)
end

function Window:SetFloatingStyle(style)
	self._floatingStyle = tostring(style or "island"):lower()
	self._floatingCustomPos = nil
	self:_rebuildFloatingDock()
	self:_syncFloatingButton(true)
	return self
end

function Window:GetFloatingStyle()
	return self._floatingStyle or "island"
end

function Window:SetFloatingSnap(enabled)
	self._floatingSnap = enabled == true
	return self
end

function Window:SetFloatingBadge(textOrNil)
	self._floatingBadge = textOrNil
	self:_refreshFloatingStats()
	return self
end

function Window:SetFloatingIcon(iconName)
	self._floatingIcon = tostring(iconName or "lunor")
	self:_rebuildFloatingDock()
	return self
end

function Window:SetHideKeyHint(show)
	self._floatingShowKey = show == true
	self:_refreshFloatingStats()
	return self
end

function Window:SetToggleKey(keyCodeOrNil)
	self.ToggleKey = keyCodeOrNil
	self:_refreshFloatingStats()
	return self
end

function Window:GetToggleKey()
	return self.ToggleKey
end

function Window:OnVisibilityChanged(callback)
	return self.VisibilityChanged:Connect(callback)
end

function Window:OnTabChanged(callback)
	return self.TabChanged:Connect(callback)
end

function Window:SetAccentColor(col)
	if typeof(col) == "Color3" then
		self._accentColor = col
	elseif type(col) == "string" then
		self._accentColor = Color3.fromHex(col)
	end
	if self.FloatingButton and self.FloatingButton.Parent then
		local gleam = self.FloatingButton:FindFirstChild("BottomGleam")
		if gleam then
			tween(gleam, T.Fast, { BackgroundColor3 = self._accentColor:Lerp(C.pureWhite, 0.35) })
		end
	end
	return self
end

function Window:GetAccentColor()
	return self._accentColor or C.violet
end

-- Lock / Unlock window body with a sleek pure-OLED frosted overlay sheet
function Window:IsLocked()
	return self._locked == true
end

function Window:Lock(reason, iconName)
	self._locked = true
	if self._lockOverlay and self._lockOverlay.Parent then
		local rl = self._lockOverlay:FindFirstChild("LockReason", true)
		if rl then
			rl.Text = tostring(reason or "Window is temporarily locked.")
		end
		self._lockOverlay.Visible = true
		return self
	end
	local ov = create("TextButton", {
		Name = "LockOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#040404"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 80,
	}, self.Container)
	corner(ov, R.Window or 18)
	tween(ov, T.Fast, { BackgroundTransparency = 0.24 })

	local box = create("Frame", {
		Name = "LockCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(296, 134),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 81,
	}, ov)
	corner(box, 18)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#141414")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060606")),
		}),
	}, box)
	stroke(box, Color3.fromHex("#363636"), 1.1)
	local bSc = create("UIScale", { Scale = 0.88 }, box)
	tween(bSc, T.Spring or T.Fast, { Scale = 1 })

	local coin = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 20),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Color3.fromHex("#181818"),
		BorderSizePixel = 0,
		ZIndex = 82,
	}, box)
	corner(coin, 12)
	stroke(coin, Color3.fromHex("#3A3A3A"), 1)
	Icons.create(coin, iconName or "lock", 18, C.pureWhite, UDim2.fromScale(0.5, 0.5), 83)

	label({
		Position = UDim2.new(0, 18, 0, 70),
		Size = UDim2.new(1, -36, 0, 18),
		Text = "Interface Locked",
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 82,
	}, box)
	label({
		Name = "LockReason",
		Position = UDim2.new(0, 18, 0, 90),
		Size = UDim2.new(1, -36, 0, 28),
		Text = tostring(reason or "Window is temporarily locked."),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#9E9E9E"),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 82,
	}, box)
	self._lockOverlay = ov
	return self
end

function Window:Unlock()
	self._locked = false
	if self._lockOverlay and self._lockOverlay.Parent then
		local ov = self._lockOverlay
		self._lockOverlay = nil
		local tw = tween(ov, T.Fast, { BackgroundTransparency = 1 })
		if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
			tw.Completed:Once(function()
				if ov.Parent then
					ov:Destroy()
				end
			end)
		else
			ov:Destroy()
		end
	end
	return self
end

-- Quick 1-liner Confirm modal helper
function Window:Confirm(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	return self:Dialog({
		Title = cfg.Title or "Confirm Action",
		Content = cfg.Message or cfg.Content or "Are you sure you want to continue?",
		Icon = cfg.Icon or (cfg.Danger and "alert" or "shield"),
		Buttons = {
			{
				Text = cfg.CancelText or "Cancel",
				Style = "cancel",
				Callback = cfg.OnCancel,
			},
			{
				Text = cfg.ConfirmText or "Confirm",
				Style = cfg.Danger and "danger" or "primary",
				Callback = cfg.OnConfirm,
			},
		},
	})
end

-- Quick 1-liner Pure-OLED Text Input Prompt modal with live validation
function Window:Prompt(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	local maid = Util.Maid.new()
	local alive = true
	local accent = self._accentColor or C.violet

	local ov = create("TextButton", {
		Name = "PromptOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 85,
	}, self.Gui)
	tween(ov, T.Fast, { BackgroundTransparency = 0.62 })

	local card = create("Frame", {
		Name = "PromptCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 10),
		Size = UDim2.fromOffset(352, 198),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 86,
	}, ov)
	corner(card, 18)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#060606")),
		}),
	}, card)
	stroke(card, Color3.fromHex("#3C3C3C"), 1.1)
	local sc = create("UIScale", { Scale = 0.90 }, card)
	tween(sc, T.Spring or T.Fast, { Scale = 1 })
	tween(card, T.Fast, { Position = UDim2.fromScale(0.5, 0.5) })

	label({
		Position = UDim2.new(0, 20, 0, 18),
		Size = UDim2.new(1, -40, 0, 20),
		Text = tostring(cfg.Title or "Enter Value"),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		ZIndex = 87,
	}, card)
	label({
		Position = UDim2.new(0, 20, 0, 40),
		Size = UDim2.new(1, -40, 0, 26),
		Text = tostring(cfg.Message or cfg.Content or ""),
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#9E9E9E"),
		TextWrapped = true,
		ZIndex = 87,
	}, card)

	local well = create("Frame", {
		Position = UDim2.new(0, 20, 0, 78),
		Size = UDim2.new(1, -40, 0, 36),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 87,
	}, card)
	corner(well, 10)
	local wellStroke = stroke(well, Color3.fromHex("#2C2C2C"), 1.1)

	local submitPrompt
	local box = create("TextBox", {
		Name = "PromptInput",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(cfg.Default or ""),
		PlaceholderText = tostring(cfg.Placeholder or "Type here..."),
		PlaceholderColor3 = Color3.fromHex("#5A5A5A"),
		TextColor3 = C.pureWhite,
		TextSize = 12,
		Font = F.Regular,
		ClearTextOnFocus = false,
		ZIndex = 88,
	}, well)
	box.Focused:Connect(function()
		tween(wellStroke, T.Fast, { Color = accent:Lerp(C.pureWhite, 0.2) })
	end)
	box.FocusLost:Connect(function(enter)
		tween(wellStroke, T.Fast, { Color = Color3.fromHex("#2C2C2C") })
		if enter and alive then
			submitPrompt()
		end
	end)

	local errLbl = label({
		Name = "PromptError",
		Position = UDim2.new(0, 22, 0, 118),
		Size = UDim2.new(1, -44, 0, 16),
		Text = "",
		TextSize = 10,
		Font = F.Medium,
		TextColor3 = Color3.fromHex("#FCA5A5"),
		ZIndex = 87,
	}, card)

	local pHandle = { Instance = ov, Input = box }
	function pHandle:Close(fireCancel)
		if not alive then
			return
		end
		alive = false
		maid:Destroy()
		if fireCancel and type(cfg.OnCancel) == "function" then
			task.spawn(cfg.OnCancel)
		end
		if ov.Parent then
			ov:Destroy()
		end
	end
	function pHandle:IsOpen()
		return alive
	end

	local cancelBtn = create("TextButton", {
		Name = "PromptCancel",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 20, 1, -18),
		Size = UDim2.new(0.45, -4, 0, 34),
		BackgroundColor3 = Color3.fromHex("#111111"),
		AutoButtonColor = false,
		Text = tostring(cfg.CancelText or "Cancel"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = Color3.fromHex("#D4D4D4"),
		BorderSizePixel = 0,
		ZIndex = 87,
	}, card)
	corner(cancelBtn, 99)
	stroke(cancelBtn, Color3.fromHex("#2F2F2F"), 1)
	cancelBtn.MouseButton1Click:Connect(function()
		Util.playSound("close")
		pHandle:Close(true)
	end)

	local okBtn = create("TextButton", {
		Name = "PromptSubmit",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -18),
		Size = UDim2.new(0.55, -4, 0, 34),
		BackgroundColor3 = C.pureWhite,
		AutoButtonColor = false,
		Text = tostring(cfg.ConfirmText or "Submit"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 87,
	}, card)
	corner(okBtn, 99)
	create("UIGradient", {
		Rotation = 18,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, accent:Lerp(C.pureWhite, 0.14)),
			ColorSequenceKeypoint.new(1, accent:Lerp(Color3.fromHex("#000000"), 0.22)),
		}),
	}, okBtn)

	submitPrompt = function()
		if not alive then
			return
		end
		local txt = box.Text
		if type(cfg.Validator) == "function" then
			local ok, valid, msg = pcall(cfg.Validator, txt)
			if not ok or valid ~= true then
				Util.playSound("error")
				errLbl.Text = tostring(msg or (not ok and valid) or "Invalid input.")
				tween(wellStroke, T.Fast, { Color = C.red })
				return
			end
		end
		Util.playSound("success")
		pHandle:Close(false)
		if type(cfg.OnSubmit) == "function" then
			task.spawn(cfg.OnSubmit, txt)
		end
	end
	okBtn.MouseButton1Click:Connect(submitPrompt)
	pHandle.Submit = submitPrompt

	maid:Give(UserInputService.InputBegan:Connect(function(inp, processed)
		if not processed and alive and inp.KeyCode == Enum.KeyCode.Escape then
			pHandle:Close(true)
		end
	end))
	self.maid:Give(maid)
	return pHandle
end

-- Draggable pure-OLED floating multi-chip Status Bar HUD
function Window:CreateStatusBar(cfg)
	cfg = type(cfg) == "table" and cfg or {}
	if self.StatusBar and self.StatusBar.Destroy then
		self.StatusBar:Destroy()
	end
	local sMaid = Util.Maid.new()
	local anchorBottom = cfg.Position == nil and (cfg.Anchor ~= "Top")
	local bar = create("Frame", {
		Name = "StatusBarHUD",
		AnchorPoint = Vector2.new(0.5, anchorBottom and 1 or 0),
		Position = cfg.Position or (anchorBottom and UDim2.new(0.5, 0, 1, -14) or UDim2.new(0.5, 0, 0, 64)),
		Size = UDim2.fromOffset(180, 32),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		Visible = cfg.Visible ~= false,
		ZIndex = 45,
	}, self.Gui)
	corner(bar, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#131313")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, bar)
	stroke(bar, Color3.fromHex("#323232"), 1, 0.14)

	local chipsHolder = create("Frame", {
		Name = "Chips",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 46,
	}, bar)
	local layout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, chipsHolder)
	local _ = layout

	local chips = {}
	local orderIdx = 0
	local function recalcWidth()
		local total, n = 22, 0
		for _, ch in pairs(chips) do
			if ch.frame.Parent then
				total += ch.width
				n += 1
			end
		end
		if n > 1 then
			total += (n - 1) * 8
		end
		bar.Size = UDim2.fromOffset(math.clamp(total, 110, 680), 32)
	end

	-- Draggable HUD bar
	if cfg.Draggable ~= false then
		local drag, sp, spos = false, Vector2.zero, bar.Position
		bar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				drag = true
				sp = Vector2.new(inp.Position.X, inp.Position.Y)
				spos = bar.Position
			end
		end)
		sMaid:Give(UserInputService.InputChanged:Connect(function(inp)
			if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = Vector2.new(inp.Position.X, inp.Position.Y) - sp
				bar.Position = UDim2.new(spos.X.Scale, spos.X.Offset + d.X, spos.Y.Scale, spos.Y.Offset + d.Y)
			end
		end))
		sMaid:Give(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				drag = false
			end
		end))
	end

	local win = self
	local sb = { Instance = bar }
	function sb:SetChip(id, chipLabel, chipValue, dotColor)
		local key = tostring(id)
		local lStr = tostring(chipLabel or key)
		local vStr = tostring(chipValue or "")
		local col = typeof(dotColor) == "Color3" and dotColor
			or (type(dotColor) == "string" and Color3.fromHex(dotColor))
			or C.green
		local hasDot = dotColor ~= false
		local textStr = vStr ~= "" and (lStr .. "  " .. vStr) or lStr
		local w = math.clamp(math.floor(#textStr * 5.9 + (hasDot and 24 or 14)), 48, 200)
		local entry = chips[key]
		if not entry then
			orderIdx += 1
			local f = create("Frame", {
				Name = "Chip_" .. key,
				LayoutOrder = orderIdx,
				Size = UDim2.fromOffset(w, 20),
				BackgroundColor3 = Color3.fromHex("#0B0B0B"),
				BorderSizePixel = 0,
				ZIndex = 47,
			}, chipsHolder)
			corner(f, 99)
			stroke(f, Color3.fromHex("#252525"), 1)
			local d = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 7, 0.5, 0),
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = col,
				Visible = hasDot,
				BorderSizePixel = 0,
				ZIndex = 48,
			}, f)
			corner(d, 99)
			local lbl = label({
				Position = UDim2.fromOffset(hasDot and 16 or 7, 0),
				Size = UDim2.new(1, -(hasDot and 22 or 14), 1, 0),
				Text = textStr,
				TextSize = 10,
				Font = Enum.Font.Code,
				TextColor3 = Color3.fromHex("#E5E5E5"),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 48,
			}, f)
			entry = { frame = f, dot = d, lbl = lbl, width = w }
			chips[key] = entry
		else
			entry.width = w
			entry.frame.Size = UDim2.fromOffset(w, 20)
			entry.lbl.Text = textStr
			entry.dot.Visible = hasDot
			entry.dot.BackgroundColor3 = col
		end
		recalcWidth()
		return self
	end
	function sb:RemoveChip(id)
		local key = tostring(id)
		local entry = chips[key]
		if entry then
			if entry.frame.Parent then
				entry.frame:Destroy()
			end
			chips[key] = nil
			recalcWidth()
		end
		return self
	end
	function sb:SetVisible(v)
		bar.Visible = v == true
		return self
	end
	function sb:IsVisible()
		return bar.Visible == true
	end
	function sb:Destroy()
		sMaid:Destroy()
		if bar.Parent then
			bar:Destroy()
		end
		if win.StatusBar == sb then
			win.StatusBar = nil
		end
	end

	if type(cfg.Chips) == "table" then
		for _, ch in ipairs(cfg.Chips) do
			sb:SetChip(ch.Id or ch.Label, ch.Label, ch.Value, ch.Color)
		end
	end
	self.StatusBar = sb
	self.maid:Give(sMaid)
	return sb
end

function Window:IsVisible()
	return self._visible == true
end

function Window:SetVisible(visible, instant)
	visible = visible == true
	local changed = self._visible ~= visible
	self._visible = visible
	self.Gui.Enabled = true
	local slideOffset = (self._floatingStyle == "island" or self._floatingStyle == "notch") and -20 or 16
	if visible then
		self.Container.Visible = true
		local target = self._baseScale or 1
		local restPos = self._savedContainerPos or UDim2.fromScale(0.5, 0.5)
		if instant then
			self.UIScale.Scale = target
			self.Container.Position = restPos
		else
			self.UIScale.Scale = target * 0.90
			self.Container.Position = UDim2.new(restPos.X.Scale, restPos.X.Offset, restPos.Y.Scale, restPos.Y.Offset + slideOffset)
			tween(self.UIScale, T.Spring or T.Smooth, { Scale = target })
			tween(self.Container, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = restPos })
		end
		self:_syncFloatingButton(false)
		task.defer(function()
			self.Hover:Refresh()
		end)
	else
		self:_closePopovers()
		if self.Container and self.Container.Visible then
			self._savedContainerPos = self.Container.Position
		end
		local restPos = self._savedContainerPos or UDim2.fromScale(0.5, 0.5)
		self:_syncFloatingButton(not instant)
		if instant then
			self.Container.Visible = false
		else
			local goalPos = UDim2.new(restPos.X.Scale, restPos.X.Offset, restPos.Y.Scale, restPos.Y.Offset + slideOffset)
			tween(self.Container, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = goalPos })
			local t = tween(self.UIScale, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = (self._baseScale or 1) * 0.89 })
			if t and t.PlaybackState ~= Enum.PlaybackState.Completed then
				t.Completed:Once(function()
					if not self._visible and self.Container and self.Container.Parent then
						self.Container.Visible = false
						self.Container.Position = restPos
					end
				end)
			else
				self.Container.Visible = false
				self.Container.Position = restPos
			end
		end
	end
	if changed and self.VisibilityChanged then
		self.VisibilityChanged:Fire(visible)
	end
end

function Window:GetStreakInfo(folder)
	return Streak.GetInfo(self._uniqueId or self.Title, folder)
end

function Window:ShowStreak(cfg)
	local scfg = type(cfg) == "table" and table.clone(cfg) or {}
	scfg.Key = scfg.Key or scfg.StorageKey or self._uniqueId or self.Title
	scfg.Parent = scfg.Parent or (self.Gui and self.Gui.Parent)
	local handle, info = Streak.Show(scfg)
	self.StreakInfo = info
	if self._floatingStyle == "island" and self._rebuildFloatingDock then
		self:_rebuildFloatingDock()
	elseif self._refreshFloatingStats then
		self:_refreshFloatingStats()
	end
	if handle then
		self.ActiveStreak = handle
		self.maid:Give(handle)
	end
	return handle, info
end

function Window:Toggle()
	self:SetVisible(not self._visible)
end

function Window:Unload()
	self:Destroy()
end

function Window:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	local reg = getGlobalRegistry()
	if self._uniqueId and reg[self._uniqueId] == self then
		reg[self._uniqueId] = nil
	end
	if self._uniqueId and Library.ActiveWindows[self._uniqueId] == self then
		Library.ActiveWindows[self._uniqueId] = nil
	end
	for _, loop in pairs(self._loops) do
		pcall(loop.Destroy, loop)
	end
	self:CloseCommandPalette(true)
	self:_hideTooltip()
	table.clear(self._keybinds)
	table.clear(self._commands)
	table.clear(self._loops)
	table.clear(self._flagListeners)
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
	-- Pure OLED black recessed tray (zero blue/grey cast)
	create("UIGradient", {
		Name = "TrayGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#0A0A0A")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#070707")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, card)
	local secStroke = card:FindFirstChildOfClass("UIStroke")
	if secStroke then
		secStroke.Color = C.pureWhite
		secStroke.Transparency = 0.16
		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#2B2B2B")),
				ColorSequenceKeypoint.new(0.35, Color3.fromHex("#1A1A1A")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#121212")),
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
				ColorSequenceKeypoint.new(0, Color3.fromHex("#101010")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#090909")),
			}),
		}, hdrBg)
		local hdrSquare = create("Frame", {
			Name = "HeaderFlatBot",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, R.Card),
			BackgroundColor3 = Color3.fromHex("#090909"),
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
					ColorSequenceKeypoint.new(0, Color3.fromHex("#1C1C1C")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#0E0E0E")),
				}),
			}, iconBox)
			stroke(iconBox, Color3.fromHex("#2E2E2E"), 1, 0.14)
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
				TextColor3 = Color3.fromHex("#7A7A7A"),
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
			Color = ColorSequence.new(Color3.fromHex("#232323")),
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

function Section:AddColorPicker(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Color", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.ColorPicker(self, cfg)
end

function Section:AddSegmented(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Mode", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Segmented(self, cfg)
end

function Section:AddProgress(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Progress", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Progress(self, cfg)
end

function Section:AddMultiButton(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Actions", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.MultiButton(self, cfg)
end

function Section:AddRangeSlider(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Range", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.RangeSlider(self, cfg)
end

function Section:AddStepper(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Counter", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Stepper(self, cfg)
end

function Section:AddTagPicker(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Tags", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.TagPicker(self, cfg)
end

function Section:AddCopyField(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Copy", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.CopyField(self, cfg)
end

function Section:AddConsole(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Log", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Console(self, cfg)
end

function Section:AddCheckbox(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Checkbox", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.Checkbox(self, cfg)
end

function Section:AddStatusBadge(cfg)
	if type(cfg) == "table" and cfg.Name then
		self.Window:_registerSearch("Status", cfg.Name, self.Tab.Name, self.Tab)
	end
	return Elements.StatusBadge(self, cfg)
end

-- Auto-syncing live Player selector dropdown (updates automatically on PlayerAdded / PlayerRemoving)
function Section:AddPlayerDropdown(cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or table.clone(cfg or {})
	local excludeLocal = cfg.ExcludeLocal ~= false
	local showDisplay = cfg.ShowDisplayName == true
	local labelToPlayer = {}

	local function buildList()
		table.clear(labelToPlayer)
		local out = {}
		local lp = Players.LocalPlayer
		local ok, plist = pcall(Players.GetPlayers, Players)
		if ok and type(plist) == "table" then
			for _, pl in ipairs(plist) do
				if not excludeLocal or pl ~= lp then
					local lbl = (showDisplay and pl.DisplayName and pl.DisplayName ~= pl.Name)
						and (pl.DisplayName .. " (@" .. pl.Name .. ")")
						or pl.Name
					labelToPlayer[lbl] = pl
					table.insert(out, lbl)
				end
			end
		end
		table.sort(out)
		return out
	end

	cfg.Name = cfg.Name or "Select Player"
	cfg.Icon = cfg.Icon or "users"
	if cfg.Searchable == nil then
		cfg.Searchable = true
	end
	cfg.SearchPlaceholder = cfg.SearchPlaceholder or "Search players..."
	cfg.Options = buildList()

	local dd = self:AddDropdown(cfg)
	function dd:RefreshPlayers()
		self:Refresh(buildList(), true)
	end
	function dd:GetSelectedPlayer()
		local v = self:GetValue()
		if type(v) == "table" then
			return v[1] and labelToPlayer[v[1]] or nil
		end
		return v and labelToPlayer[v] or nil
	end
	function dd:GetSelectedPlayers()
		local out = {}
		local v = self:GetValue()
		if type(v) == "table" then
			for _, k in ipairs(v) do
				if labelToPlayer[k] then
					table.insert(out, labelToPlayer[k])
				end
			end
		elseif v and labelToPlayer[v] then
			table.insert(out, labelToPlayer[v])
		end
		return out
	end

	if Players.PlayerAdded then
		self.maid:Give(Players.PlayerAdded:Connect(function()
			dd:RefreshPlayers()
		end))
	end
	if Players.PlayerRemoving then
		self.maid:Give(Players.PlayerRemoving:Connect(function()
			task.defer(function()
				if dd.Instance and dd.Instance.Parent then
					dd:RefreshPlayers()
				end
			end)
		end))
	end
	return dd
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
