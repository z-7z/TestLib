local UserInputService = game:GetService("UserInputService")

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

local function resolveTone(tone)
	local key = type(tone) == "string" and string.lower(tone) or nil
	if key == "violet" or key == "accent" or key == "cyber" then
		return C.accentLight, C.accentPillBg, C.accent, Color3.fromHex("#9E6BFF")
	elseif key == "aurora" or key == "primary" then
		return Color3.fromHex("#E4C4FF"), Color3.fromHex("#221730"), Color3.fromHex("#C88BFF"), Color3.fromHex("#D49BFF")
	elseif key == "green" or key == "success" then
		return C.green, C.greenPillBg, C.green, Color3.fromHex("#2FD47A")
	elseif key == "mint" then
		return Color3.fromHex("#5EF2C2"), Color3.fromHex("#102722"), Color3.fromHex("#45E8B4"), Color3.fromHex("#42E2B8")
	elseif key == "yellow" or key == "warning" then
		return C.yellow, C.yellowPillBg, C.yellow, Color3.fromHex("#E6B84A")
	elseif key == "amber" then
		return Color3.fromHex("#FFAD4F"), Color3.fromHex("#2A1D10"), Color3.fromHex("#F09436"), Color3.fromHex("#F28E36")
	elseif key == "smoky" or key == "copper" then
		return Color3.fromHex("#E3A47A"), Color3.fromHex("#261B16"), Color3.fromHex("#C8845B"), Color3.fromHex("#D08458")
	elseif key == "red" or key == "error" or key == "rose_prism" or key == "outline" then
		return C.red, C.redPillBg, C.red, Color3.fromHex("#EB6C8C")
	elseif key == "blue" or key == "info" or key == "prism" or key == "default" then
		return Color3.fromHex("#64A8FF"), C.bluePillBg, C.blue, Color3.fromHex("#4690FF")
	elseif key == "cyan" or key == "ice" or key == "sky" then
		return Color3.fromHex("#74CCFF"), Color3.fromHex("#102334"), Color3.fromHex("#47AEFF"), Color3.fromHex("#4DB8FF")
	end
	return Color3.fromHex("#DCDDE6"), Color3.fromHex("#202128"), Color3.fromHex("#3A3C48"), Color3.fromHex("#B6BBD0")
end

local function createRow(section, name, description, reserve, cfg)
	reserve = reserve or 84
	cfg = cfg or {}
	local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
	local leftPad = hasIcon and 56 or 15
	local toneInput = cfg.IconTone or cfg.Tone or cfg._rowTone
	local hasTone = toneInput ~= nil
	local fg, bg, br, washCol = resolveTone(toneInput)
	local rightCol = cfg._rightGlowColor or (hasTone and washCol or Color3.fromHex("#9DA4BC"))

	-- Sculpted obsidian-glass row card (concentric UICorner overlays — 100% real-Roblox rx=0 safe)
	local ROW_RADIUS = 13
	local row = create("Frame", {
		Name = name,
		LayoutOrder = nextOrder(section),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, section.Body)
	Util.corner(row, ROW_RADIUS)

	-- Pure OLED black sculpted obsidian-glass fill (zero color cast — pure neutral carbon)
	create("UIGradient", {
		Name = "SurfaceGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#111111")),
			ColorSequenceKeypoint.new(0.42, Color3.fromHex("#0B0B0B")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#070707")),
		}),
	}, row)

	-- Subtle monochrome silver overhead glass sheen (pure black onyx depth, concentric corner)
	local toneWash = create("Frame", {
		Name = "ToneWash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(toneWash, ROW_RADIUS)
	create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.pureWhite),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#B8B8B8")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#080808")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.958),
			NumberSequenceKeypoint.new(0.28, 0.985),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, toneWash)

	-- Right-side whisper monochrome catch-light (only softly wakes up when a Toggle is ON)
	local rightWash = create("Frame", {
		Name = "RightWash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(rightWash, ROW_RADIUS)
	local rightWashGrad = create("UIGradient", {
		Rotation = 174,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#E6E6E6")),
			ColorSequenceKeypoint.new(0.32, Color3.fromHex("#4A4A4A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#090909")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.935),
			NumberSequenceKeypoint.new(0.20, 0.975),
			NumberSequenceKeypoint.new(0.40, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, rightWash)

	-- Top hover luminance veil (pure neutral glass lift without mutating #FFFFFF row base)
	local hoverVeil = create("Frame", {
		Name = "HoverVeil",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(hoverVeil, ROW_RADIUS)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.pureWhite),
			ColorSequenceKeypoint.new(0.55, Color3.fromHex("#CCCCCC")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0D0D")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.935),
			NumberSequenceKeypoint.new(0.5, 0.975),
			NumberSequenceKeypoint.new(1, 0.992),
		}),
	}, hoverVeil)

	-- Crisp 1px inset top specular glass lip (strictly inside rounded corners, pure silver-white)
	local topRim = create("Frame", {
		Name = "TopRim",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(1, -(ROW_RADIUS * 2), 0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, row)
	create("UIGradient", {
		Color = ColorSequence.new(C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.18, 0.78),
			NumberSequenceKeypoint.new(0.50, 0.70),
			NumberSequenceKeypoint.new(0.82, 0.78),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topRim)

	-- Pure neutral sculpted bevel border (bright top-left specular edge fading to deep black-grey)
	local idleStrokeTrans = 0.14
	local leftBevel = Color3.fromHex("#363636")
	local rowStroke = Util.stroke(row, C.pureWhite, 1, idleStrokeTrans)
	local rowStrokeGrad = create("UIGradient", {
		Rotation = 16,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, leftBevel),
			ColorSequenceKeypoint.new(0.28, Color3.fromHex("#252525")),
			ColorSequenceKeypoint.new(0.68, Color3.fromHex("#161616")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#242424")),
		}),
	}, rowStroke)

	-- Subtle animated left focus rail on hover (clean monochrome silver)
	local hoverRail = create("Frame", {
		Name = "HoverRail",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(2, 4),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, row)
	Util.corner(hoverRail, 99)

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 1,
	}, row)

	local iconBox, iconObj, iconStroke
	if hasIcon then
		local topAlign = cfg._topAlignIcon == true
		iconBox = create("Frame", {
			Name = "IconTile",
			AnchorPoint = Vector2.new(0, topAlign and 0 or 0.5),
			Position = topAlign and UDim2.fromOffset(12, 11) or UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, row)
		Util.corner(iconBox, 9)
		-- Pure black onyx glass icon tile (only the crisp icon glyph carries subtle tone color)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#1A1A1A")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0D0D0D")),
			}),
		}, iconBox)
		iconStroke = Util.stroke(iconBox, C.pureWhite, 1, 0.28)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#3B3B3B")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#242424")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#161616")),
			}),
		}, iconStroke)
		iconObj = Icons.create(iconBox, cfg.Icon, 14, hasTone and fg:Lerp(C.pureWhite, 0.25) or Color3.fromHex("#E0E0E0"), UDim2.fromScale(0.5, 0.5), 3)
	end

	local info = create("Frame", {
		Name = "Info",
		Size = UDim2.new(1, -reserve, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, row)
	Util.padding(info, 12, reserve == 0 and 14 or 0, 12, leftPad)
	Util.list(info, 2)

	local title = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Text = name,
		TextSize = 12,
		Font = Enum.Font.GothamMedium,
		TextColor3 = Color3.fromHex("#F5F5F5"),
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
			TextSize = 10,
			Font = Enum.Font.Gotham,
			TextColor3 = Color3.fromHex("#7D7D7D"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, info)
	end

	local meta = {
		stroke = rowStroke,
		strokeGrad = rowStrokeGrad,
		idleStrokeTrans = idleStrokeTrans,
		hoverVeil = hoverVeil,
		topRim = topRim,
		rightWash = rightWash,
		rightWashGrad = rightWashGrad,
		rail = hoverRail,
		iconBox = iconBox,
		icon = iconObj,
		iconStroke = iconStroke,
		iconFg = fg,
		leftBevel = leftBevel,
		hasTone = hasTone,
		isActive = false,
	}

	function meta.setActiveGlow(active, _, animate)
		meta.isActive = active == true
		if active then
			rowStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#3D3D3D")),
				ColorSequenceKeypoint.new(0.32, Color3.fromHex("#282828")),
				ColorSequenceKeypoint.new(0.68, Color3.fromHex("#202020")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#464646")),
			})
		else
			rowStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, leftBevel),
				ColorSequenceKeypoint.new(0.28, Color3.fromHex("#252525")),
				ColorSequenceKeypoint.new(0.68, Color3.fromHex("#161616")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#242424")),
			})
		end
		local tInfo = animate and T.Fast or nil
		tween(rightWash, tInfo, { BackgroundTransparency = active and 0 or 1 })
	end

	return row, hit, title, detail, info, meta
end

local function hoverRow(section, row, extra, meta)
	local rowStroke = type(meta) == "table" and meta.stroke or meta
	local idleTrans = (type(meta) == "table" and meta.idleStrokeTrans) or 0.24
	local hoverVeil = type(meta) == "table" and meta.hoverVeil or nil
	local rail = type(meta) == "table" and meta.rail or nil
	local iconBox = type(meta) == "table" and meta.iconBox or nil
	local iconStroke = type(meta) == "table" and meta.iconStroke or nil
	local hasTone = type(meta) == "table" and meta.hasTone or false
	local iconScale = iconBox and create("UIScale", { Scale = 1 }, iconBox) or nil

	local entry = section.Window.Hover:Register(row, section.Region, function(hovered)
		if hoverVeil then
			tween(hoverVeil, T.Fast, { BackgroundTransparency = hovered and 0 or 1 })
		end
		if rowStroke then
			tween(rowStroke, T.Fast, { Transparency = hovered and 0.02 or idleTrans })
		end
		if rail then
			tween(rail, T.Spring or T.Fast, {
				BackgroundTransparency = hovered and 0.12 or 1,
				Size = hovered and UDim2.fromOffset(2, 18) or UDim2.fromOffset(2, 4),
			})
		end
		if iconScale then
			tween(iconScale, T.Bounce or T.Fast, { Scale = hovered and 1.07 or 1 })
		end
		if iconStroke then
			tween(iconStroke, T.Fast, {
				Transparency = hovered and 0.06 or 0.28,
			})
		end
		if extra then
			extra(hovered)
		end
	end, nil)
	section.maid:Give(entry)
	return entry
end

local function cloneValue(v)
	if type(v) == "table" and v._t == nil then
		local copy = {}
		for k, item in pairs(v) do
			copy[k] = item
		end
		return copy
	end
	return v
end

local function finish(section, cfg, object, row, title, detail)
	local listeners = {}
	object._flag = cfg.Flag
	if type(object.GetValue) == "function" then
		local okDef, defVal = pcall(object.GetValue, object)
		if okDef then
			object._default = cloneValue(defVal)
		end
	end

	function object:_notifyChanged(val)
		for _, fn in ipairs(listeners) do
			safeCall(fn, val)
		end
		if cfg.Flag and section.Window and type(section.Window._emitFlag) == "function" then
			section.Window:_emitFlag(cfg.Flag, val)
		end
	end

	function object:OnChanged(fn)
		if type(fn) == "function" then
			table.insert(listeners, fn)
		end
		return self
	end

	function object:Reset(silent)
		if type(self.SetValue) == "function" and self._default ~= nil then
			self:SetValue(cloneValue(self._default), silent)
		end
	end

	if type(object.SetValue) == "function" then
		local rawSet = object.SetValue
		function object:SetValue(value, silent, ...)
			local prev = type(self.GetValue) == "function" and self:GetValue() or nil
			rawSet(self, value, silent, ...)
			local cur = type(self.GetValue) == "function" and self:GetValue() or value
			local isSilent = (silent == true)
				or (self.Type == "RangeSlider" and type(value) == "number" and select(1, ...) == true)
			if not isSilent and (type(cur) == "table" or cur ~= prev) then
				self:_notifyChanged(cur)
			end
		end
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

	local manualVisible = cfg.Visible ~= false
	local depConns = {}
	local depChecks = {}
	local function syncVisibility()
		local show = manualVisible
		if show then
			for _, check in ipairs(depChecks) do
				if not check() then
					show = false
					break
				end
			end
		end
		row.Visible = show
	end

	function object:SetVisible(visible)
		manualVisible = visible == true
		syncVisibility()
	end

	function object:DependsOn(target, expectedOrPredicate)
		local win = section.Window
		local flagName = type(target) == "string" and target or (type(target) == "table" and target._flag or nil)
		local elemObj = type(target) == "table" and target or nil
		local function readVal()
			if elemObj and type(elemObj.GetValue) == "function" then
				return elemObj:GetValue()
			elseif flagName and win and type(win.GetFlag) == "function" then
				return win:GetFlag(flagName)
			end
			return nil
		end
		local function matches(v)
			if type(expectedOrPredicate) == "function" then
				local ok, res = pcall(expectedOrPredicate, v)
				return ok and res == true
			elseif expectedOrPredicate ~= nil then
				return v == expectedOrPredicate
			end
			return v ~= nil and v ~= false and v ~= ""
		end
		table.insert(depChecks, function()
			return matches(readVal())
		end)
		if flagName and win and type(win.OnFlagChanged) == "function" then
			table.insert(depConns, win:OnFlagChanged(flagName, syncVisibility))
		elseif elemObj and type(elemObj.OnChanged) == "function" then
			elemObj:OnChanged(syncVisibility)
		end
		syncVisibility()
		return self
	end

	-- Inline Disabled / Lock overlay (pure OLED translucent veil with concentric r=13 corner)
	local disabledState = false
	local lockVeil, lockBadge, lockLabel
	function object:SetDisabled(disabled, reason)
		disabledState = disabled == true
		if disabledState then
			if not lockVeil then
				lockVeil = create("TextButton", {
					Name = "DisabledVeil",
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.fromHex("#000000"),
					BackgroundTransparency = 0.44,
					AutoButtonColor = false,
					Active = true,
					Text = "",
					BorderSizePixel = 0,
					ZIndex = 24,
				}, row)
				Util.corner(lockVeil, ROW_RADIUS)
				lockBadge = create("Frame", {
					Name = "LockBadge",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -10, 0, 8),
					Size = UDim2.new(0, 0, 0, 18),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Color3.fromHex("#111111"),
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 25,
				}, lockVeil)
				Util.corner(lockBadge, 99)
				Util.stroke(lockBadge, Color3.fromHex("#303030"), 1)
				Util.padding(lockBadge, 0, 7, 0, 6)
				Util.hlist(lockBadge, 4, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Left)
				Icons.create(lockBadge, "lock", 10, C.textSoft, nil, 26)
				lockLabel = label({
					LayoutOrder = 2,
					Size = UDim2.new(0, 0, 1, 0),
					AutomaticSize = Enum.AutomaticSize.X,
					Text = "Locked",
					TextSize = 9,
					Font = Enum.Font.GothamBold,
					TextColor3 = C.textSoft,
					ZIndex = 26,
				}, lockBadge)
			end
			lockVeil.Visible = true
			if type(reason) == "string" and reason ~= "" then
				lockLabel.Text = reason
				lockBadge.Visible = true
			else
				lockBadge.Visible = false
			end
		elseif lockVeil then
			lockVeil.Visible = false
		end
		return self
	end

	function object:IsDisabled()
		return disabledState
	end

	-- Floating hover Tooltip support (rendered in top-level Window Gui, never clipped by ScrollingFrame)
	local tooltipText = type(cfg.Tooltip) == "string" and cfg.Tooltip or nil
	local tooltipBound = false
	local function ensureTooltipHook()
		if tooltipBound then
			return
		end
		tooltipBound = true
		row.MouseEnter:Connect(function()
			if tooltipText and tooltipText ~= "" and section.Window and type(section.Window._showTooltip) == "function" then
				section.Window:_showTooltip(tooltipText, row)
			end
		end)
		row.MouseLeave:Connect(function()
			if section.Window and type(section.Window._hideTooltip) == "function" then
				section.Window:_hideTooltip(row)
			end
		end)
	end
	function object:SetTooltip(text)
		tooltipText = (type(text) == "string" and text ~= "") and text or nil
		if tooltipText then
			ensureTooltipHook()
		end
		return self
	end
	if tooltipText then
		ensureTooltipHook()
	end

	function object:Destroy()
		table.clear(listeners)
		for _, c in ipairs(depConns) do
			if c and type(c.Disconnect) == "function" then
				pcall(c.Disconnect, c)
			end
		end
		table.clear(depConns)
		table.clear(depChecks)
		if section.Window and type(section.Window._hideTooltip) == "function" then
			section.Window:_hideTooltip(row)
		end
		if cfg.Flag and section.Window and section.Window.Flags[cfg.Flag] == object then
			section.Window.Flags[cfg.Flag] = nil
		end
		if object.Type == "Keybind" and section.Window and type(section.Window._unregisterKeybind) == "function" then
			section.Window:_unregisterKeybind(object)
		end
		row:Destroy()
	end

	if cfg.Flag then
		section.Window.Flags[cfg.Flag] = object
	end
	if cfg.Visible == false then
		row.Visible = false
	end
	if cfg.Disabled == true then
		object:SetDisabled(true, cfg.DisabledReason)
	end
	if cfg.DependsOn ~= nil then
		if type(cfg.DependsOn) == "string" then
			object:DependsOn(cfg.DependsOn)
		elseif type(cfg.DependsOn) == "table" then
			if cfg.DependsOn.Flag or cfg.DependsOn.Target then
				object:DependsOn(cfg.DependsOn.Flag or cfg.DependsOn.Target, cfg.DependsOn.Predicate or cfg.DependsOn.Value)
			elseif type(cfg.DependsOn.GetValue) == "function" then
				object:DependsOn(cfg.DependsOn)
			end
		end
	end

	section.maid:Give(object)
	return object
end

local function normalize(cfg, key)
	if type(cfg) == "string" then
		return { [key] = cfg }
	end
	return cfg or {}
end

-- Aurora mesh & iridescent-outline pill button styles (inspired by soft glass capsule buttons)
local BUTTON_STYLES = {
	-- Dark obsidian capsule with iridescent lavender-to-azure hairline stroke
	default = {
		baseBg = Color3.fromHex("#0B0B10"),
		hoverBg = Color3.fromHex("#13131C"),
		strokeGrad = {
			{ 0, Color3.fromHex("#D7B6FF") },
			{ 0.45, Color3.fromHex("#5A6074") },
			{ 1, Color3.fromHex("#46A0FF") },
		},
		strokeRot = 12,
		strokeTrans = 0.08,
		hoverGlow = Color3.fromHex("#7FA8FF"),
		text = Color3.fromHex("#F2F3F7"),
		hoverText = C.pureWhite,
		ripple = Color3.fromHex("#9AB8FF"),
		wash = {
			colors = { Color3.fromHex("#7D5CFF"), Color3.fromHex("#0B0B10"), Color3.fromHex("#2589FF") },
			trans = { 0.86, 0.98, 0.85 },
			rot = 18,
		},
	},
	-- Dark obsidian capsule with pastel mint-butter-rose gradient border
	rose_prism = {
		baseBg = Color3.fromHex("#0C0B0F"),
		hoverBg = Color3.fromHex("#151218"),
		strokeGrad = {
			{ 0, Color3.fromHex("#80FFE4") },
			{ 0.36, Color3.fromHex("#E6F29E") },
			{ 0.72, Color3.fromHex("#F5A6B8") },
			{ 1, Color3.fromHex("#F06B98") },
		},
		strokeRot = 8,
		strokeTrans = 0.05,
		hoverGlow = Color3.fromHex("#F59BB8"),
		text = Color3.fromHex("#F5F5F7"),
		hoverText = C.pureWhite,
		ripple = Color3.fromHex("#F5A6C8"),
		wash = {
			colors = { Color3.fromHex("#2B4F46"), Color3.fromHex("#4F2C24"), Color3.fromHex("#2C1A28") },
			trans = { 0.84, 0.78, 0.88 },
			rot = -12,
		},
	},
	-- Smoky frosted glass capsule with subtle sage, copper & plum bloom
	smoky = {
		baseBg = Color3.fromHex("#14151A"),
		hoverBg = Color3.fromHex("#1C1D24"),
		strokeGrad = {
			{ 0, Color3.fromHex("#5A6660") },
			{ 0.5, Color3.fromHex("#9A7460") },
			{ 1, Color3.fromHex("#665B78") },
		},
		strokeRot = 0,
		strokeTrans = 0.25,
		hoverGlow = Color3.fromHex("#C89068"),
		text = C.pureWhite,
		hoverText = C.pureWhite,
		ripple = Color3.fromHex("#E5A87E"),
		mesh = {
			{ 0, Color3.fromHex("#273B2E") },
			{ 0.42, Color3.fromHex("#5C3732") },
			{ 0.68, Color3.fromHex("#8F5538") },
			{ 1, Color3.fromHex("#3B334D") },
		},
		meshRot = 14,
		bloom = Color3.fromHex("#E09458"),
		bloomTrans = 0.62,
	},
	-- Luminous pearlescent pastel aurora mesh capsule (dark crisp text)
	primary = {
		baseBg = C.pureWhite,
		hoverBg = C.pureWhite,
		strokeGrad = {
			{ 0, Color3.fromHex("#B4F8FF") },
			{ 0.5, Color3.fromHex("#FFFFFF") },
			{ 1, Color3.fromHex("#F6C0FF") },
		},
		strokeRot = 15,
		strokeTrans = 0.1,
		hoverGlow = Color3.fromHex("#E6B8FF"),
		text = Color3.fromHex("#090A0F"),
		hoverText = Color3.fromHex("#050508"),
		ripple = C.pureWhite,
		mesh = {
			{ 0, Color3.fromHex("#A8F7FF") },
			{ 0.36, Color3.fromHex("#E8FBFF") },
			{ 0.68, Color3.fromHex("#F6EEFA") },
			{ 1, Color3.fromHex("#F0AEFF") },
		},
		meshRot = 12,
		bloom = C.pureWhite,
		bloomTrans = 0.22,
		bold = true,
	},
	-- Vivid electric sky-blue to icy white & warm champagne cream mesh capsule
	ice = {
		baseBg = C.pureWhite,
		hoverBg = C.pureWhite,
		strokeGrad = {
			{ 0, Color3.fromHex("#7EC2FF") },
			{ 0.55, Color3.fromHex("#F4FBFF") },
			{ 1, Color3.fromHex("#F2E4D4") },
		},
		strokeRot = 0,
		strokeTrans = 0.1,
		hoverGlow = Color3.fromHex("#5EB3FF"),
		text = Color3.fromHex("#080B12"),
		hoverText = Color3.fromHex("#04060A"),
		ripple = Color3.fromHex("#7EC2FF"),
		mesh = {
			{ 0, Color3.fromHex("#1982FF") },
			{ 0.34, Color3.fromHex("#5AB3FF") },
			{ 0.68, Color3.fromHex("#DCF2FF") },
			{ 1, Color3.fromHex("#EFE3D5") },
		},
		meshRot = -10,
		bloom = Color3.fromHex("#DFFAFF"),
		bloomTrans = 0.28,
		bold = true,
	},
	-- Electric aqua-mint to pastel orchid-pink luminous capsule
	mint = {
		baseBg = C.pureWhite,
		hoverBg = C.pureWhite,
		strokeGrad = {
			{ 0, Color3.fromHex("#9EFFF9") },
			{ 0.5, Color3.fromHex("#D6FFE8") },
			{ 1, Color3.fromHex("#F7B8FF") },
		},
		strokeRot = 6,
		strokeTrans = 0.08,
		hoverGlow = Color3.fromHex("#78F7E8"),
		text = Color3.fromHex("#080B10"),
		hoverText = Color3.fromHex("#040508"),
		ripple = Color3.fromHex("#80FFEE"),
		mesh = {
			{ 0, Color3.fromHex("#69F5F2") },
			{ 0.42, Color3.fromHex("#9DFFDA") },
			{ 0.74, Color3.fromHex("#DDF7F6") },
			{ 1, Color3.fromHex("#EE96FF") },
		},
		meshRot = 8,
		bloom = C.pureWhite,
		bloomTrans = 0.20,
		bold = true,
	},
	-- Aurora teal + electric violet + deep obsidian cyber mesh capsule
	accent = {
		baseBg = C.pureWhite,
		hoverBg = C.pureWhite,
		strokeGrad = {
			{ 0, Color3.fromHex("#64F0DC") },
			{ 0.48, Color3.fromHex("#A98AFF") },
			{ 1, Color3.fromHex("#56708A") },
		},
		strokeRot = 10,
		strokeTrans = 0.14,
		hoverGlow = Color3.fromHex("#9E7BFF"),
		text = C.pureWhite,
		hoverText = C.pureWhite,
		ripple = C.accentLight,
		mesh = {
			{ 0, Color3.fromHex("#2BC9B6") },
			{ 0.34, Color3.fromHex("#4659D6") },
			{ 0.62, Color3.fromHex("#8648FF") },
			{ 0.86, Color3.fromHex("#192638") },
			{ 1, Color3.fromHex("#1F474C") },
		},
		meshRot = 16,
		bloom = Color3.fromHex("#965EFF"),
		bloomTrans = 0.42,
		bold = true,
	},
	-- Deep obsidian emerald capsule with glowing mint-emerald border & wash
	green = {
		baseBg = Color3.fromHex("#08140F"),
		hoverBg = Color3.fromHex("#0D2118"),
		strokeGrad = {
			{ 0, Color3.fromHex("#5CF2A9") },
			{ 0.5, Color3.fromHex("#1CB86E") },
			{ 1, Color3.fromHex("#7EF7E2") },
		},
		strokeRot = 10,
		strokeTrans = 0.14,
		hoverGlow = C.green,
		text = Color3.fromHex("#62F5AC"),
		hoverText = Color3.fromHex("#A2FFD0"),
		ripple = C.green,
		wash = {
			colors = { Color3.fromHex("#19B86B"), Color3.fromHex("#08140F"), Color3.fromHex("#2CE0C8") },
			trans = { 0.80, 0.96, 0.82 },
			rot = -14,
		},
		bold = true,
	},
}
BUTTON_STYLES.prism = BUTTON_STYLES.default
BUTTON_STYLES.outline = BUTTON_STYLES.rose_prism
BUTTON_STYLES.aurora = BUTTON_STYLES.primary
BUTTON_STYLES.sky = BUTTON_STYLES.ice
BUTTON_STYLES.violet = BUTTON_STYLES.accent
BUTTON_STYLES.cyber = BUTTON_STYLES.accent
BUTTON_STYLES.success = BUTTON_STYLES.green

local function makeColorSeq(stops)
	local kps = {}
	for i, s in ipairs(stops) do
		kps[i] = ColorSequenceKeypoint.new(s[1], s[2])
	end
	return ColorSequence.new(kps)
end

function Elements.Button(section, cfg)
	cfg = normalize(cfg, "Name")
	local actionText = cfg.ActionText
	local toneKey = string.lower(tostring(cfg.ActionTone or cfg.Style or "default"))
	local style = BUTTON_STYLES[toneKey] or BUTTON_STYLES.default
	local chipW = actionText and math.clamp(#tostring(actionText) * 6.9 + 46, 86, 152) or 36
	local btnRowCfg = table.clone(cfg)
	btnRowCfg._rowTone = btnRowCfg.IconTone or toneKey
	btnRowCfg._rightGlowColor = style.hoverGlow or style.bloom
	btnRowCfg._rightGlowPeak = style.mesh and 0.855 or 0.905
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Button", cfg.Description, chipW + 26, btnRowCfg)

	local chip = create("Frame", {
		Name = "ActionChip",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(chipW, 28),
		BackgroundColor3 = style.mesh and C.pureWhite or style.baseBg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, row)
	Util.corner(chip, 99)

	-- Gradient hairline capsule border (UIGradient on #FFFFFF UIStroke)
	local chipStroke = Util.stroke(chip, C.pureWhite, 1.1, style.strokeTrans or 0.1)
	local strokeGrad = create("UIGradient", {
		Rotation = style.strokeRot or 0,
		Color = makeColorSeq(style.strokeGrad),
	}, chipStroke)

	local meshGrad, washLayer, bloomLayer
	if style.mesh then
		local meshBg = create("Frame", {
			Name = "MeshFill",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, chip)
		Util.corner(meshBg, 99)
		meshGrad = create("UIGradient", {
			Rotation = style.meshRot or 10,
			Offset = Vector2.new(0, 0),
			Color = makeColorSeq(style.mesh),
		}, meshBg)

		-- Full-capsule bottom glow (exact concentric UICorner=99, zero square corner leak in Roblox)
		if style.bloom then
			bloomLayer = create("Frame", {
				Name = "MeshBloom",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = C.pureWhite,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, chip)
			Util.corner(bloomLayer, 99)
			local baseB = math.min(0.84, (style.bloomTrans or 0.45) + 0.22)
			create("UIGradient", {
				Rotation = -90,
				Color = ColorSequence.new(style.bloom),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, baseB),
					NumberSequenceKeypoint.new(0.45, math.min(0.96, baseB + 0.24)),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, bloomLayer)
		end
	elseif style.wash then
		washLayer = create("Frame", {
			Name = "GlassWash",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, chip)
		Util.corner(washLayer, 99)
		meshGrad = create("UIGradient", {
			Rotation = style.wash.rot or 0,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, style.wash.colors[1]),
				ColorSequenceKeypoint.new(0.5, style.wash.colors[2]),
				ColorSequenceKeypoint.new(1, style.wash.colors[3]),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, style.wash.trans[1]),
				NumberSequenceKeypoint.new(0.5, style.wash.trans[2]),
				NumberSequenceKeypoint.new(1, style.wash.trans[3]),
			}),
		}, washLayer)
	end

	local iconKey = cfg.ActionIcon or "send"
	local icon, chipLbl
	if actionText then
		chipLbl = label({
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -30, 1, 0),
			Text = tostring(actionText),
			TextSize = 10,
			Font = style.bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
			TextColor3 = style.text,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 4,
		}, chip)
		icon = Icons.create(chip, iconKey, 10, style.text, UDim2.new(1, -15, 0.5, 0), 4)
	else
		icon = Icons.create(chip, iconKey, 12, style.text, UDim2.fromScale(0.5, 0.5), 4)
	end
	local chipScale = create("UIScale", { Name = "PopScale", Scale = 1 }, chip)
	local isHovered = false

	hoverRow(section, row, function(hovered)
		isHovered = hovered
		if hovered then
			Util.playSound("hover")
		end
		if not style.mesh then
			tween(chip, T.Fast, { BackgroundColor3 = hovered and style.hoverBg or style.baseBg })
		end
		tween(chipStroke, T.Fast, {
			Transparency = hovered and 0 or (style.strokeTrans or 0.1),
		})
		tween(strokeGrad, T.Smooth or T.Slow, {
			Rotation = hovered and ((style.strokeRot or 0) + 150) or (style.strokeRot or 0),
		})
		if meshGrad then
			tween(meshGrad, T.Smooth or T.Slow, {
				Offset = hovered and Vector2.new(0.14, 0) or Vector2.new(0, 0),
			})
		end
		icon.setColor(hovered and style.hoverText or style.text, T.Fast)
		if actionText then
			tween(icon.holder, T.Spring or T.Fast, {
				Position = hovered and UDim2.new(1, -12, 0.5, -1) or UDim2.new(1, -15, 0.5, 0),
			})
		else
			tween(icon.holder, T.Spring or T.Fast, {
				Position = hovered and UDim2.new(0.5, 1, 0.5, -1) or UDim2.fromScale(0.5, 0.5),
			})
		end
		if chipLbl then
			tween(chipLbl, T.Fast, { TextColor3 = hovered and style.hoverText or style.text })
		end
	end, rowMeta)

	local object = { Instance = row, Type = "Button", Callback = cfg.Callback }

	function object:Fire()
		Util.playSound("click")
		Util.ripple(row, style.ripple or C.pureWhite, 0.87, 0.34)
		Util.pop(chip, 1.07)
		if rowMeta and rowMeta.stroke then
			rowMeta.stroke.Transparency = 0
			tween(rowMeta.stroke, T.Slow, {
				Transparency = isHovered and 0.02 or (rowMeta.idleStrokeTrans or 0.24),
			})
		end
		safeCall(self.Callback)
	end

	hit.MouseButton1Click:Connect(function()
		object:Fire()
	end)
	hit.MouseButton1Down:Connect(function()
		tween(chipScale, T.Press, { Scale = 0.92 })
		if rowMeta and rowMeta.hoverVeil then
			tween(rowMeta.hoverVeil, T.Press, { BackgroundTransparency = 0 })
		end
		if rowMeta and rowMeta.stroke then
			tween(rowMeta.stroke, T.Press, { Transparency = 0 })
		end
	end)
	hit.MouseButton1Up:Connect(function()
		tween(chipScale, T.Spring or T.Fast, { Scale = 1 })
		if rowMeta and rowMeta.hoverVeil then
			tween(rowMeta.hoverVeil, T.Fast, { BackgroundTransparency = isHovered and 0 or 1 })
		end
		if rowMeta and rowMeta.stroke then
			tween(rowMeta.stroke, T.Fast, { Transparency = isHovered and 0.02 or (rowMeta.idleStrokeTrans or 0.24) })
		end
	end)
	hit.MouseLeave:Connect(function()
		tween(chipScale, T.Fast, { Scale = 1 })
		if rowMeta and rowMeta.hoverVeil then
			tween(rowMeta.hoverVeil, T.Fast, { BackgroundTransparency = isHovered and 0 or 1 })
		end
		if rowMeta and rowMeta.stroke then
			tween(rowMeta.stroke, T.Fast, { Transparency = isHovered and 0.02 or (rowMeta.idleStrokeTrans or 0.24) })
		end
	end)

	return finish(section, cfg, object, row, title, detail)
end

-- Tactile frosted-glass toggle tones (default: warm backlit amber-orange glass matching reference)
local TOGGLE_TONES = {
	amber = {
		coreBright = Color3.fromHex("#FFAF38"),
		core = Color3.fromHex("#FF6B14"),
		coreDeep = Color3.fromHex("#C8440A"),
		mid = Color3.fromHex("#A55A42"),
		rim = Color3.fromHex("#CAC3BE"),
		wellTint = Color3.fromHex("#C9A694"),
		borderOn = Color3.fromHex("#FF9C5E"),
	},
	violet = {
		coreBright = Color3.fromHex("#DFB0FF"),
		core = Color3.fromHex("#9B5CFF"),
		coreDeep = Color3.fromHex("#642AD4"),
		mid = Color3.fromHex("#7D5CA0"),
		rim = Color3.fromHex("#C8C2D4"),
		wellTint = Color3.fromHex("#B39ECA"),
		borderOn = Color3.fromHex("#CFA6FF"),
	},
	green = {
		coreBright = Color3.fromHex("#80FFBE"),
		core = Color3.fromHex("#22D37E"),
		coreDeep = Color3.fromHex("#118A50"),
		mid = Color3.fromHex("#478A6C"),
		rim = Color3.fromHex("#C0CCC6"),
		wellTint = Color3.fromHex("#95BFA8"),
		borderOn = Color3.fromHex("#7CF7BA"),
	},
	aurora = {
		coreBright = Color3.fromHex("#FFC4EC"),
		core = Color3.fromHex("#E65CC8"),
		coreDeep = Color3.fromHex("#992E96"),
		mid = Color3.fromHex("#9C588C"),
		rim = Color3.fromHex("#CFC4CE"),
		wellTint = Color3.fromHex("#C49ABA"),
		borderOn = Color3.fromHex("#F5A6E0"),
	},
	cyan = {
		coreBright = Color3.fromHex("#9CF8FF"),
		core = Color3.fromHex("#25C6F0"),
		coreDeep = Color3.fromHex("#0F7DA6"),
		mid = Color3.fromHex("#4C8296"),
		rim = Color3.fromHex("#C0CBD0"),
		wellTint = Color3.fromHex("#94BAC9"),
		borderOn = Color3.fromHex("#88EEFF"),
	},
}

function Elements.Toggle(section, cfg)
	cfg = normalize(cfg, "Name")
	local toneKey = string.lower(tostring(cfg.Tone or "amber"))
	local tone = TOGGLE_TONES[toneKey] or TOGGLE_TONES.amber
	local togRowCfg = table.clone(cfg)
	togRowCfg._rowTone = togRowCfg.IconTone or toneKey
	togRowCfg._rightGlowColor = tone.mid
	togRowCfg._rightGlowPeak = 0.78
	togRowCfg._rightGlowDynamic = true
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Toggle", cfg.Description, 92, togRowCfg)

	local SLIDE_TWEEN = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	-- Outer recessed matte capsule track (68x28) — every child uses concentric UICorner(99) & strict insets
	-- so NOTHING ever pokes past rounded corners under Roblox's rectangular Frame ClipsDescendants.
	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(68, 28),
		BackgroundColor3 = Color3.fromHex("#0C0C0F"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(track, 99)
	local trackStroke = Util.stroke(track, C.pureWhite, 1.2, 0.10)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#3A3A42")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#1C1C22")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#2E2E36")),
		}),
	}, trackStroke)

	-- Concentric full-pill backlit glow (66x26, UICorner=99 — matches track curve perfectly, zero overflow)
	local coreGlow = create("Frame", {
		Name = "CoreGlow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, track)
	Util.corner(coreGlow, 99)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#0C0C0F")),
			ColorSequenceKeypoint.new(0.38, tone.coreDeep),
			ColorSequenceKeypoint.new(0.56, tone.core),
			ColorSequenceKeypoint.new(0.78, tone.coreBright),
			ColorSequenceKeypoint.new(1, tone.core),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.24, 1),
			NumberSequenceKeypoint.new(0.42, 0.56),
			NumberSequenceKeypoint.new(0.55, 0.14),
			NumberSequenceKeypoint.new(0.76, 0.62),
			NumberSequenceKeypoint.new(1, 0.90),
		}),
	}, coreGlow)

	-- Recessed subtle dark inner ring when OFF for machined depth
	local coreOrb = create("Frame", {
		Name = "CoreOrb",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 34, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, track)
	Util.corner(coreOrb, 99)
	create("UIGradient", {
		Rotation = 15,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.coreBright),
			ColorSequenceKeypoint.new(0.62, tone.core),
			ColorSequenceKeypoint.new(1, tone.coreDeep),
		}),
	}, coreOrb)

	-- Crisp ON / OFF track labels with generous clearance from the crescent & sliding capsule
	local onLbl = label({
		Name = "OnLabel",
		Position = UDim2.fromOffset(5, 0),
		Size = UDim2.fromOffset(18, 28),
		Text = "ON",
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromHex("#ECECF2"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, track)
	local offLbl = label({
		Name = "OffLabel",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 0),
		Size = UDim2.fromOffset(22, 28),
		Text = "OFF",
		TextSize = 7,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromHex("#686872"),
		TextTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, track)

	-- Sliding frosted-glass grip capsule thumb (36x22, strictly 3px inset inside 68x28 track on all sides)
	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(36, 22),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, track)
	Util.corner(knob, 99)
	local knobGrad = create("UIGradient", {
		Rotation = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#565660")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#32323A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#232329")),
		}),
	}, knob)
	local knobStroke = Util.stroke(knob, C.pureWhite, 1.0, 0.24)
	local knobStrokeGrad = create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#B8B8C2")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#50505A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#84848E")),
		}),
	}, knobStroke)
	local knobScale = create("UIScale", { Name = "PopScale", Scale = 1 }, knob)

	-- Concentric full-pill top glass rim highlight (UICorner=99 — zero square top corners!)
	local topSheen = create("Frame", {
		Name = "TopSheen",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, knob)
	Util.corner(topSheen, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.36, 0.96),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topSheen)

	-- Crisp 3x3 tactile micro-dot grip matrix (2px dots w/ clean 2px gaps so they stay sharp on mobile)
	local grip = create("Frame", {
		Name = "GripDots",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 20, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, knob)
	local gripDots = {}
	for r = 0, 2 do
		for c = 0, 2 do
			local d = create("Frame", {
				Position = UDim2.fromOffset(c * 4, r * 4),
				Size = UDim2.fromOffset(2, 2),
				BackgroundColor3 = C.pureWhite,
				BackgroundTransparency = 0.60,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, grip)
			Util.corner(d, 99)
			table.insert(gripDots, d)
		end
	end

	-- Circular recessed finger-well indent (14x14, 4px inset top & bottom inside 22px knob)
	local well = create("Frame", {
		Name = "FingerWell",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, knob)
	Util.corner(well, 99)
	local wellGrad = create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#28282E")),
			ColorSequenceKeypoint.new(0.55, Color3.fromHex("#3C3C44")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#6C6C76")),
		}),
	}, well)
	local wellStroke = Util.stroke(well, C.pureWhite, 0.9, 0.56)

	local object = { Instance = row, Type = "Toggle", Value = cfg.Default == true, Callback = cfg.Callback }

	local function render(animate)
		local isOn = object.Value
		local info = animate and T.Fast or nil
		local slideInfo = animate and SLIDE_TWEEN or nil

		tween(coreGlow, info, { BackgroundTransparency = isOn and 0 or 1 })
		tween(coreOrb, slideInfo, {
			BackgroundTransparency = isOn and 0.04 or 1,
			Position = isOn and UDim2.new(0, 34, 0.5, 0) or UDim2.new(0, 22, 0.5, 0),
		})
		tween(onLbl, info, { TextTransparency = isOn and 0.04 or 1 })
		tween(offLbl, info, { TextTransparency = isOn and 1 or 0.08 })
		tween(knob, slideInfo, {
			Position = isOn and UDim2.new(0, 29, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		})
		tween(grip, slideInfo, {
			Position = isOn and UDim2.new(0, 6, 0.5, 0) or UDim2.new(0, 20, 0.5, 0),
		})
		tween(well, slideInfo, {
			Position = isOn and UDim2.new(0, 18, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
			BackgroundTransparency = isOn and 0.18 or 0.28,
		})
		tween(wellStroke, info, { Transparency = isOn and 0.34 or 0.58 })
		tween(knobStroke, info, { Transparency = isOn and 0.14 or 0.28 })

		if isOn then
			knobGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tone.core),
				ColorSequenceKeypoint.new(0.44, tone.mid),
				ColorSequenceKeypoint.new(0.82, tone.rim),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#E6E1DE")),
			})
			knobStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tone.borderOn),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#EAE6E4")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#8A766C")),
			})
			wellGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tone.mid),
				ColorSequenceKeypoint.new(0.55, tone.wellTint),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#E5DFDA")),
			})
		else
			knobGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#5A5A64")),
				ColorSequenceKeypoint.new(0.48, Color3.fromHex("#32323A")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#222228")),
			})
			knobStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#A8A8B2")),
				ColorSequenceKeypoint.new(0.5, Color3.fromHex("#464650")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#70707A")),
			})
			wellGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#222228")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#36363E")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#666670")),
			})
		end

		for _, d in ipairs(gripDots) do
			d.BackgroundTransparency = isOn and 0.38 or 0.64
		end

		if rowMeta and rowMeta.setActiveGlow then
			rowMeta.setActiveGlow(isOn, tone.mid, animate)
		end

		if animate then
			knobScale.Scale = 0.94
			tween(knobScale, SLIDE_TWEEN, { Scale = 1 })
		end
	end

	function object:SetValue(value, silent)
		value = value == true
		if value == self.Value then
			return
		end
		self.Value = value
		render(true)
		if not silent then
			Util.playSound(value and "toggleOn" or "toggleOff")
			safeCall(self.Callback, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	render(false)
	hoverRow(section, row, function(hovered)
		if hovered then
			Util.playSound("hover")
		end
		tween(trackStroke, T.Fast, { Transparency = hovered and 0 or 0.14 })
	end, rowMeta)

	hit.MouseButton1Click:Connect(function()
		Util.ripple(row, object.Value and C.pureWhite or tone.coreBright, 0.90, 0.34)
		object:SetValue(not object.Value)
	end)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Label(section, cfg)
	cfg = normalize(cfg, "Text")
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

	local object = { Instance = frame, Type = "Label" }

	function object:SetText(value)
		text.Text = value
	end

	return finish(section, cfg, object, frame, text, nil)
end

-- Luminous capsule slider palettes (default: iridescent lavender-violet matching reference)
local SLIDER_TONES = {
	violet = {
		eyebrow = Color3.fromHex("#C8B4F2"),
		trackL = Color3.fromHex("#30204A"),
		trackR = Color3.fromHex("#1C132D"),
		fillL = Color3.fromHex("#3B2163"),
		fillR = Color3.fromHex("#884CE8"),
		glow = Color3.fromHex("#C982FF"),
		thumbA = Color3.fromHex("#FFE8FF"),
		thumbB = Color3.fromHex("#F1B3FF"),
		thumbC = Color3.fromHex("#BF78FF"),
		thumbD = Color3.fromHex("#8A42FA"),
		rim = Color3.fromHex("#F7DEFF"),
	},
	aurora = {
		eyebrow = Color3.fromHex("#F2BAE4"),
		trackL = Color3.fromHex("#421E3D"),
		trackR = Color3.fromHex("#22122A"),
		fillL = Color3.fromHex("#5A2256"),
		fillR = Color3.fromHex("#E062BE"),
		glow = Color3.fromHex("#F79CE0"),
		thumbA = Color3.fromHex("#FFF0FA"),
		thumbB = Color3.fromHex("#FFBAE8"),
		thumbC = Color3.fromHex("#DF76E8"),
		thumbD = Color3.fromHex("#9E48F0"),
		rim = Color3.fromHex("#FFE0F6"),
	},
	cyan = {
		eyebrow = Color3.fromHex("#9EEEF8"),
		trackL = Color3.fromHex("#133642"),
		trackR = Color3.fromHex("#0D1F28"),
		fillL = Color3.fromHex("#134B60"),
		fillR = Color3.fromHex("#2CC8F2"),
		glow = Color3.fromHex("#70EBFF"),
		thumbA = Color3.fromHex("#ECFEFF"),
		thumbB = Color3.fromHex("#9AF6FF"),
		thumbC = Color3.fromHex("#4AD2FF"),
		thumbD = Color3.fromHex("#2288F5"),
		rim = Color3.fromHex("#D4FBFF"),
	},
	amber = {
		eyebrow = Color3.fromHex("#F8CAA0"),
		trackL = Color3.fromHex("#402412"),
		trackR = Color3.fromHex("#22140C"),
		fillL = Color3.fromHex("#613211"),
		fillR = Color3.fromHex("#F07622"),
		glow = Color3.fromHex("#FFA04A"),
		thumbA = Color3.fromHex("#FFF3E2"),
		thumbB = Color3.fromHex("#FFCA8A"),
		thumbC = Color3.fromHex("#FF8F3C"),
		thumbD = Color3.fromHex("#E05412"),
		rim = Color3.fromHex("#FFE5C4"),
	},
	green = {
		eyebrow = Color3.fromHex("#A2F2C8"),
		trackL = Color3.fromHex("#123624"),
		trackR = Color3.fromHex("#0B1F16"),
		fillL = Color3.fromHex("#155436"),
		fillR = Color3.fromHex("#2AD680"),
		glow = Color3.fromHex("#6EFFB4"),
		thumbA = Color3.fromHex("#E8FFF2"),
		thumbB = Color3.fromHex("#9AFFC8"),
		thumbC = Color3.fromHex("#42E696"),
		thumbD = Color3.fromHex("#14A862"),
		rim = Color3.fromHex("#D0FFE6"),
	},
}

function Elements.Slider(section, cfg)
	cfg = normalize(cfg, "Name")
	local toneKey = string.lower(tostring(cfg.Tone or "violet"))
	local tone = SLIDER_TONES[toneKey] or SLIDER_TONES.violet
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	rowCfg._rowTone = rowCfg.IconTone or toneKey
	rowCfg._rightGlowColor = tone.glow
	rowCfg._rightGlowPeak = 0.895
	local row, hit, title, detail, info, rowMeta = createRow(section, cfg.Name or "Slider", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -92, 0, 18)

	local min = cfg.Min or 0
	local max = cfg.Max or 100
	local increment = cfg.Increment or 1
	local suffix = cfg.Suffix or ""
	local decimals = 0
	local incrementText = tostring(increment)
	local dot = string.find(incrementText, ".", 1, true)
	if dot then
		decimals = #incrementText - dot
	end

	-- Optional subtle tinted uppercase eyebrow tag beside / style polish
	if cfg.Eyebrow then
		title.Text = tostring(cfg.Eyebrow):upper()
		title.TextSize = 9
		title.Font = Enum.Font.GothamBold
		title.TextColor3 = tone.eyebrow
		if detail then
			detail.TextSize = 14
			detail.Font = Enum.Font.GothamBold
			detail.TextColor3 = C.pureWhite
		end
	end

	local valueBadge = create("Frame", {
		Name = "ValueBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 9),
		Size = UDim2.fromOffset(58, 22),
		BackgroundColor3 = Color3.fromHex("#100D16"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(valueBadge, 99)
	local badgeStroke = Util.stroke(valueBadge, tone.glow, 1, 0.62)

	local valueLabel = label({
		Name = "Value",
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	}, valueBadge)

	-- Fixed-height drag region housing the dark translucent pill track + luminous orb capsule
	local holder = create("TextButton", {
		Name = "Drag",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
	}, info)

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 15),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, holder)
	Util.corner(track, 99)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.trackL),
			ColorSequenceKeypoint.new(1, tone.trackR),
		}),
	}, track)
	local trackStroke = Util.stroke(track, tone.glow, 1, 0.84)

	-- Active subtle glowing track fill up to thumb
	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, track)
	Util.corner(fill, 99)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.fillL),
			ColorSequenceKeypoint.new(0.75, tone.fillR),
			ColorSequenceKeypoint.new(1, tone.glow),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.32),
			NumberSequenceKeypoint.new(0.85, 0.14),
			NumberSequenceKeypoint.new(1, 0.04),
		}),
	}, fill)

	-- Concentric full-pill trailing bloom (UIGradient.Offset tracks thumb — zero rounded-end overflow in Roblox)
	local THUMB_W = 26
	local trailGlow = create("Frame", {
		Name = "TrailGlow",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, track)
	Util.corner(trailGlow, 99)
	local trailGrad = create("UIGradient", {
		Rotation = 0,
		Offset = Vector2.new(-0.5, 0),
		Color = ColorSequence.new(tone.glow),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.36, 1),
			NumberSequenceKeypoint.new(0.45, 0.68),
			NumberSequenceKeypoint.new(0.50, 0.16),
			NumberSequenceKeypoint.new(0.55, 0.66),
			NumberSequenceKeypoint.new(0.66, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, trailGlow)

	-- Ultra-soft outer ambient aura around the capsule thumb
	local outerHalo = create("Frame", {
		Name = "ThumbHalo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, THUMB_W * 0.5, 0.5, 0),
		Size = UDim2.fromOffset(36, 22),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, holder)
	Util.corner(outerHalo, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(tone.glow),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.32, 0.88),
			NumberSequenceKeypoint.new(0.5, 0.80),
			NumberSequenceKeypoint.new(0.68, 0.88),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, outerHalo)

	-- Iridescent luminous glass capsule thumb (26x17 full pill)
	local knob = create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, THUMB_W * 0.5, 0.5, 0),
		Size = UDim2.fromOffset(THUMB_W, 17),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 4,
	}, holder)
	Util.corner(knob, 99)
	create("UIGradient", {
		Rotation = 26,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.thumbA),
			ColorSequenceKeypoint.new(0.38, tone.thumbB),
			ColorSequenceKeypoint.new(0.72, tone.thumbC),
			ColorSequenceKeypoint.new(1, tone.thumbD),
		}),
	}, knob)
	Util.stroke(knob, tone.rim, 1.0, 0.24)

	-- Pearl inner specular glow highlight on left side of the capsule
	local spec = create("Frame", {
		Name = "Specular",
		Position = UDim2.fromOffset(2, 1),
		Size = UDim2.fromOffset(12, 10),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, knob)
	Util.corner(spec, 99)
	create("UIGradient", {
		Rotation = 45,
		Color = ColorSequence.new(C.pureWhite),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.34),
			NumberSequenceKeypoint.new(0.7, 0.82),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, spec)

	local function snap(value)
		value = math.clamp(value, min, max)
		value = math.floor((value - min) / increment + 0.5) * increment + min
		return math.clamp(tonumber(string.format("%." .. decimals .. "f", value)), min, max)
	end

	local object = { Instance = row, Type = "Slider", Callback = cfg.Callback }
	object.Value = snap(cfg.Default or min)

	local function thumbPosFor(alpha)
		local half = THUMB_W * 0.5
		-- Interpolate offset cleanly from +half (at alpha=0) to -half (at alpha=1) so thumb stays inside track at any width
		return UDim2.new(alpha, half * (1 - 2 * alpha), 0.5, 0)
	end

	local function render(animate)
		local alpha = max == min and 0 or (object.Value - min) / (max - min)
		local infoAnim = animate and T.Fast or nil
		local pos = thumbPosFor(alpha)
		fill.Visible = alpha > 0.005
		tween(fill, infoAnim, { Size = UDim2.new(alpha, THUMB_W * (1 - alpha) * 0.45, 1, 0) })
		tween(knob, infoAnim, { Position = pos })
		tween(trailGrad, infoAnim, { Offset = Vector2.new(alpha - 0.5, 0) })
		tween(outerHalo, infoAnim, { Position = pos })
		local str = string.format("%." .. decimals .. "f", object.Value) .. suffix
		valueLabel.Text = str
		valueBadge.Size = UDim2.fromOffset(math.clamp(#str * 7 + 18, 44, 92), 22)
	end

	function object:SetValue(value, silent, instant)
		value = snap(tonumber(value) or self.Value)
		if value == self.Value then
			return
		end
		self.Value = value
		render(not instant)
		if not silent then
			local alpha = max == min and 0 or (value - min) / (max - min)
			Util.playSound("slider", 0.84 + alpha * 0.54)
			safeCall(self.Callback, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	local dragging = false

	local function update(positionX)
		local width = track.AbsoluteSize.X
		if width <= 0 then
			return
		end
		local usable = math.max(1, width - THUMB_W)
		local alpha = math.clamp((positionX - (track.AbsolutePosition.X + THUMB_W * 0.5)) / usable, 0, 1)
		object:SetValue(min + (max - min) * alpha, false, true)
	end

	holder.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			section.Region.ScrollingEnabled = false
			tween(knob, T.Spring or T.Fast, { Size = UDim2.fromOffset(THUMB_W + 4, 19) })
			tween(outerHalo, T.Fast, { Size = UDim2.fromOffset(48, 26) })
			tween(badgeStroke, T.Fast, { Transparency = 0.12 })
			tween(trackStroke, T.Fast, { Transparency = 0.55 })
			update(input.Position.X)
		end
	end)

	section.maid:Give(UserInputService.InputChanged:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			update(input.Position.X)
		end
	end))

	section.maid:Give(UserInputService.InputEnded:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			dragging = false
			if section.Region.Parent then
				section.Region.ScrollingEnabled = true
			end
			tween(knob, T.Spring or T.Fast, { Size = UDim2.fromOffset(THUMB_W, 17) })
			tween(outerHalo, T.Fast, { Size = UDim2.fromOffset(36, 22) })
			tween(badgeStroke, T.Fast, { Transparency = 0.62 })
			tween(trackStroke, T.Fast, { Transparency = 0.84 })
		end
	end))

	render(false)
	hoverRow(section, row, function(hovered)
		if hovered then
			Util.playSound("hover")
		end
		if not dragging then
			tween(trackStroke, T.Fast, { Transparency = hovered and 0.66 or 0.84 })
		end
	end, rowMeta)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Dropdown(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, hit, title, detail, info, rowMeta = createRow(section, cfg.Name or "Dropdown", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -196, 0, 18)
	hit.Size = UDim2.new(1, 0, 0, 44)

	local multi = cfg.Multi == true
	local options = table.clone(cfg.Options or {})
	local selected = {}
	local items = {}

	local object = { Instance = row, Type = "Dropdown", Callback = cfg.Callback, Multi = multi, Opened = false }

	local selectPill = create("Frame", {
		Name = "SelectPill",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(184, 30),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(selectPill, 9)
	local pillStroke = Util.stroke(selectPill, Color3.fromHex("#262626"), 1, 0)

	local valueLabel = label({
		Name = "Value",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -30, 1, 0),
		Text = "",
		TextSize = 11,
		Font = Enum.Font.GothamMedium,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, selectPill)

	local arrow = Icons.create(selectPill, "chevdown", 12, C.secondary, UDim2.new(1, -12, 0.5, 0), 3)

	local list = create("Frame", {
		Name = "List",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		Visible = false,
	}, info)
	Util.corner(list, 9)
	local listStroke = Util.stroke(list, Color3.fromHex("#242424"), 1)
	Util.padding(list, 5, 5, 5, 5)
	Util.list(list, 2)

	local searchQuery = ""
	local useSearch = cfg.Searchable == true or (cfg.Searchable ~= false and #options >= 8)
	local searchWrap, searchInput
	local function applySearchFilter()
		local q = string.lower(searchQuery or "")
		for option, item in items do
			item.button.Visible = (q == "") or (string.find(string.lower(tostring(option)), q, 1, true) ~= nil)
		end
	end
	if useSearch then
		searchWrap = create("Frame", {
			Name = "SearchWrap",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = Color3.fromHex("#0D0D0D"),
			BorderSizePixel = 0,
		}, list)
		Util.corner(searchWrap, 7)
		Util.stroke(searchWrap, Color3.fromHex("#252525"), 1)
		Icons.create(searchWrap, "search", 11, C.secondary, UDim2.new(0, 13, 0.5, 0), 2)
		searchInput = create("TextBox", {
			Name = "FilterInput",
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -32, 1, 0),
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			Text = "",
			PlaceholderText = cfg.SearchPlaceholder or "Filter options...",
			PlaceholderColor3 = C.muted,
			TextColor3 = C.text,
			TextSize = 11,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, searchWrap)
		searchInput:GetPropertyChangedSignal("Text"):Connect(function()
			searchQuery = searchInput.Text
			applySearchFilter()
		end)
	end

	local function refreshText()
		local names = {}
		for _, option in options do
			if selected[option] then
				table.insert(names, option)
			end
		end
		valueLabel.Text = #names > 0 and table.concat(names, ", ") or (cfg.Placeholder or "Select")
	end

	local function refreshMarks()
		for option, item in items do
			local on = selected[option] == true
			tween(item.label, T.Fast, { TextColor3 = on and C.text or C.secondary })
			tween(item.dot, T.Spring or T.Fast, {
				BackgroundTransparency = on and 0 or 1,
				Size = on and UDim2.fromOffset(6, 6) or UDim2.fromOffset(2, 2),
			})
		end
	end

	function object:GetValue()
		if multi then
			local result = {}
			for _, option in options do
				if selected[option] then
					table.insert(result, option)
				end
			end
			return result
		end
		for _, option in options do
			if selected[option] then
				return option
			end
		end
		return nil
	end

	function object:Open()
		self.Opened = true
		list.Visible = true
		list.BackgroundTransparency = 0.4
		listStroke.Transparency = 0.8
		tween(list, T.Fast, { BackgroundTransparency = 0 })
		tween(listStroke, T.Fast, { Transparency = 0 })
		tween(arrow.holder, T.Spring or T.Slow, { Rotation = 180 })
		tween(pillStroke, T.Fast, { Color = C.accentLight })
	end

	function object:Close()
		self.Opened = false
		list.Visible = false
		tween(arrow.holder, T.Spring or T.Slow, { Rotation = 0 })
		tween(pillStroke, T.Fast, { Color = Color3.fromHex("#262626"), Transparency = 0 })
		for _, item in items do
			item.button.BackgroundTransparency = 1
		end
	end

	local function choose(option)
		if multi then
			selected[option] = not selected[option] or nil
		else
			selected = { [option] = true }
		end
		refreshText()
		refreshMarks()
		local val = object:GetValue()
		safeCall(object.Callback, val)
		if object._notifyChanged then
			object:_notifyChanged(val)
		end
		if not multi then
			object:Close()
		end
	end

	local function build()
		for _, item in items do
			item.button:Destroy()
		end
		items = {}
		for index, option in options do
			local button = create("TextButton", {
				Name = option,
				LayoutOrder = index,
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundColor3 = C.selected,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, list)
			Util.corner(button, 7)
			local text = label({
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -40, 1, 0),
				Text = option,
				TextSize = 12,
				TextColor3 = C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, button)
			local mark = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = C.accent,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, button)
			Util.corner(mark, 3)
			button.MouseEnter:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 0 })
				tween(text, T.Fast, { Position = UDim2.fromOffset(13, 0) })
			end)
			button.MouseLeave:Connect(function()
				tween(button, T.Fast, { BackgroundTransparency = 1 })
				tween(text, T.Fast, { Position = UDim2.fromOffset(10, 0) })
			end)
			button.MouseButton1Click:Connect(function()
				Util.playSound("dropdown")
				choose(option)
			end)
			items[option] = { button = button, label = text, dot = mark }
		end
		refreshMarks()
	end

	function object:SetValue(value, silent)
		selected = {}
		if multi and type(value) == "table" then
			for _, option in value do
				selected[option] = true
			end
		elseif type(value) == "string" then
			selected[value] = true
		end
		refreshText()
		refreshMarks()
		if not silent then
			safeCall(self.Callback, self:GetValue())
		end
	end

	function object:SetOptions(newOptions, keepSelection)
		options = table.clone(newOptions or {})
		if keepSelection == false then
			selected = {}
		else
			local valid = {}
			for _, option in options do
				valid[option] = selected[option]
			end
			selected = valid
		end
		build()
		applySearchFilter()
		refreshText()
	end

	function object:Refresh(newOptions, keepSelection)
		self:SetOptions(newOptions, keepSelection)
	end

	function object:Clear(silent)
		selected = {}
		refreshText()
		refreshMarks()
		if not silent then
			local val = self:GetValue()
			safeCall(self.Callback, val)
			if self._notifyChanged then
				self:_notifyChanged(val)
			end
		end
	end

	if multi and type(cfg.Default) == "table" then
		for _, option in cfg.Default do
			selected[option] = true
		end
	elseif type(cfg.Default) == "string" then
		selected[cfg.Default] = true
	end

	build()
	refreshText()
	hoverRow(section, row, function(hovered)
		if not object.Opened then
			tween(pillStroke, T.Fast, { Color = hovered and Color3.fromHex("#3D3D3D") or Color3.fromHex("#262626") })
		end
	end, rowMeta)

	hit.MouseButton1Click:Connect(function()
		if object.Opened then
			Util.playSound("close")
			object:Close()
		else
			Util.playSound("open")
			object:Open()
		end
	end)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Input(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Input", cfg.Description, 200, cfg)

	local box = create("TextBox", {
		Name = "Box",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(184, 30),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Text = cfg.Default and tostring(cfg.Default) or "",
		PlaceholderText = cfg.Placeholder or "",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.text,
		TextSize = 11,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		ZIndex = 2,
	}, row)
	Util.corner(box, 9)
	Util.padding(box, 0, 10, 0, 10)
	local stroke = Util.stroke(box, Color3.fromHex("#262626"), 1, 0)

	local object = { Instance = row, Type = "Input", Callback = cfg.Callback, Value = box.Text }

	if cfg.Numeric then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local cleaned = string.gsub(box.Text, "[^%d%.%-]", "")
			if cleaned ~= box.Text then
				box.Text = cleaned
			end
		end)
	end

	box.Focused:Connect(function()
		tween(stroke, T.Fast, { Color = Color3.fromHex("#4A4A4A"), Transparency = 0 })
		tween(box, T.Fast, { BackgroundColor3 = Color3.fromHex("#0C0C0C") })
	end)

	box.FocusLost:Connect(function(enterPressed)
		tween(stroke, T.Fast, { Color = Color3.fromHex("#262626"), Transparency = 0 })
		tween(box, T.Fast, { BackgroundColor3 = Color3.fromHex("#070707") })
		local changed = object.Value ~= box.Text
		object.Value = box.Text
		safeCall(object.Callback, box.Text, enterPressed)
		if changed and object._notifyChanged then
			object:_notifyChanged(box.Text)
		end
	end)

	function object:SetValue(value, silent)
		box.Text = tostring(value)
		self.Value = box.Text
		if not silent then
			safeCall(self.Callback, box.Text, false)
		end
	end

	function object:GetValue()
		return self.Value
	end

	hoverRow(section, row, nil, rowMeta)

	return finish(section, cfg, object, row, title, detail)
end

function Elements.Keybind(section, cfg)
	cfg = normalize(cfg, "Name")
	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Keybind", cfg.Description, 110, cfg)

	local button = create("TextButton", {
		Name = "Key",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(50, 28),
		BackgroundColor3 = Color3.fromHex("#070707"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(button, 8)
	local stroke = Util.stroke(button, Color3.fromHex("#2B2B2B"), 1, 0)

	local text = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 11,
		Font = Enum.Font.Code,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	}, button)

	local object = {
		Instance = row,
		Type = "Keybind",
		Value = cfg.Default,
		Callback = cfg.Callback,
		Changed = cfg.OnChanged,
	}
	local listening = false

	local function render()
		local labelStr = listening and "..." or (object.Value and object.Value.Name or "None")
		text.Text = labelStr
		button.Size = UDim2.fromOffset(math.clamp(#labelStr * 8 + 22, 34, 96), 26)
		tween(text, T.Fast, { TextColor3 = listening and C.accentLight or C.pureWhite })
		tween(stroke, T.Fast, { Color = listening and C.accent or Color3.fromHex("#343434") })
	end

	function object:SetValue(value, silent)
		if type(value) == "string" then
			local ok, key = pcall(function()
				return Enum.KeyCode[value]
			end)
			value = ok and key or nil
		end
		self.Value = value
		render()
		Util.pop(button, 1.15)
		if not silent then
			safeCall(self.Changed, value)
		end
	end

	function object:GetValue()
		return self.Value
	end

	local function startListening()
		Util.playSound("click")
		listening = true
		render()
		Util.pop(button, 1.08)
	end

	button.MouseButton1Click:Connect(startListening)
	hit.MouseButton1Click:Connect(startListening)

	section.maid:Give(UserInputService.InputBegan:Connect(function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				if input.KeyCode == Enum.KeyCode.Escape then
					render()
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					object:SetValue(nil)
				else
					object:SetValue(input.KeyCode)
				end
			end
			return
		end
		if not processed and object.Value and input.KeyCode == object.Value then
			Util.pop(button, 1.16)
			safeCall(object.Callback)
		end
	end))

	render()
	hoverRow(section, row, nil, rowMeta)

	object.Type = "Keybind"
	object.Name = cfg.Name or "Keybind"
	local res = finish(section, cfg, object, row, title, detail)
	if section.Window and type(section.Window._registerKeybind) == "function" then
		section.Window:_registerKeybind(res)
		res:OnChanged(function()
			if section.Window and type(section.Window._refreshKeybindList) == "function" then
				section.Window:_refreshKeybindList()
			end
		end)
	end
	return res
end

function Elements.Paragraph(section, cfg)
	cfg = type(cfg) == "string" and { Title = "Info", Content = cfg } or cfg or {}
	section.counter = section.counter + 1

	local fg, bg, br, washCol = resolveTone(cfg.Tone)
	local railColor = cfg.Color or (cfg.Tone and fg or Color3.fromHex("#DCDDE6"))
	local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
	local hasBadge = cfg.Badge ~= nil and cfg.Badge ~= ""

	local row = create("Frame", {
		Name = "Paragraph",
		LayoutOrder = section.counter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, section.Body)
	Util.corner(row, 13)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#111111")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#0B0B0B")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#070707")),
		}),
	}, row)
	local pWash = create("Frame", {
		Name = "ToneWash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(pWash, 13)
	create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.pureWhite),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#080808")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.96),
			NumberSequenceKeypoint.new(0.32, 0.988),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, pWash)
	local pStroke = Util.stroke(row, C.pureWhite, 1, 0.14)
	create("UIGradient", {
		Rotation = 16,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#363636")),
			ColorSequenceKeypoint.new(0.35, Color3.fromHex("#232323")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#161616")),
		}),
	}, pStroke)
	Util.topHighlight(row, 0.72, 4)

	-- Crisp left accent bar inside callout
	local rail = create("Frame", {
		Name = "AccentRail",
		Position = UDim2.new(0, 6, 0, 10),
		Size = UDim2.new(0, 2, 1, -20),
		BackgroundColor3 = railColor,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(rail, 99)

	local leftPad = 18
	if hasIcon then
		local iconBox = create("Frame", {
			Name = "IconTile",
			Position = UDim2.fromOffset(16, 11),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = bg,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, row)
		Util.corner(iconBox, 7)
		Util.stroke(iconBox, br, 1, cfg.Tone and 0.6 or 0.25)
		Icons.create(iconBox, cfg.Icon, 12, fg, UDim2.fromScale(0.5, 0.5), 4)
		leftPad = 52
	end

	local badgeW = 0
	if hasBadge then
		local bfg, bbg, bbr = resolveTone(cfg.BadgeTone or cfg.Tone)
		local bStr = tostring(cfg.Badge)
		badgeW = math.clamp(#bStr * 6.4 + 20, 46, 92)
		local pill = create("Frame", {
			Name = "Badge",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 10),
			Size = UDim2.fromOffset(badgeW, 20),
			BackgroundColor3 = bbg,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, row)
		Util.corner(pill, 99)
		Util.stroke(pill, bbr, 1, (cfg.BadgeTone or cfg.Tone) and 0.62 or 0.25)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = bStr,
			TextSize = 9,
			Font = Enum.Font.GothamMedium,
			TextColor3 = bfg,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 4,
		}, pill)
	end

	local contentBox = create("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, row)
	Util.padding(contentBox, 11, 14, 12, leftPad)
	Util.list(contentBox, 3)

	local title = label({
		Name = "Title",
		LayoutOrder = 1,
		Size = UDim2.new(1, badgeW > 0 and -(badgeW + 8) or 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Title or "",
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = cfg.Title ~= nil and cfg.Title ~= "",
	}, contentBox)

	local body = label({
		Name = "Content",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Content or "",
		TextSize = 11,
		Font = Enum.Font.Gotham,
		TextColor3 = Color3.fromHex("#8B8B8B"),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, contentBox)

	section.maid:Give(section.Window.Hover:Register(row, section.Region, function(hovered)
		tween(pStroke, T.Fast, { Color = hovered and Color3.fromHex("#3A3A3A") or Color3.fromHex("#282828") })
	end, nil))

	local object = { Instance = row, Type = "Paragraph" }
	function object:SetTitle(text)
		title.Text = tostring(text or "")
		title.Visible = title.Text ~= ""
	end
	function object:SetContent(text)
		body.Text = tostring(text or "")
	end
	return finish(section, cfg, object, row, title, body)
end

function Elements.Divider(section, text)
	section.counter = section.counter + 1
	local hasText = type(text) == "string" and text ~= ""
	local frame = create("Frame", {
		Name = "Divider",
		LayoutOrder = section.counter,
		Size = UDim2.new(1, 0, 0, hasText and 20 or 10),
		BackgroundTransparency = 1,
	}, section.Body)

	if hasText then
		local lbl = label({
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = string.upper(text),
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			TextColor3 = Color3.fromHex("#686868"),
		}, frame)
		local lineX = math.clamp(#text * 6.5 + 16, 48, 180)
		local dLine = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, lineX, 0.5, 0),
			Size = UDim2.new(1, -(lineX + 4), 0, 1),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
		}, frame)
		create("UIGradient", {
			Color = ColorSequence.new(Color3.fromHex("#242424")),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(0.72, 0.42),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, dLine)
		return { Instance = frame, Label = lbl, Type = "Divider" }
	end

	local fLine = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.new(1, -8, 0, 1),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
	}, frame)
	create("UIGradient", {
		Color = ColorSequence.new(Color3.fromHex("#242424")),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.14, 0.25),
			NumberSequenceKeypoint.new(0.86, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, fLine)
	return { Instance = frame, Type = "Divider" }
end

-- Helper: convert Color3 <-> HSV & #RRGGBB (pure math fallback safe for any Luau VM)
local function color3ToHSV(col)
	local r, g, b = col.R or 0, col.G or 0, col.B or 0
	local maxC = math.max(r, g, b)
	local minC = math.min(r, g, b)
	local delta = maxC - minC
	local h = 0
	if delta > 1e-5 then
		if maxC == r then
			h = ((g - b) / delta) % 6
		elseif maxC == g then
			h = ((b - r) / delta) + 2
		else
			h = ((r - g) / delta) + 4
		end
		h = h / 6
		if h < 0 then
			h = h + 1
		end
	end
	local s = maxC > 1e-5 and (delta / maxC) or 0
	return h, s, maxC
end

local function hsvToColor3(h, s, v)
	h = (h or 0) % 1
	s = math.clamp(s or 0, 0, 1)
	v = math.clamp(v or 0, 0, 1)
	local c = v * s
	local x = c * (1 - math.abs(((h * 6) % 2) - 1))
	local m = v - c
	local r, g, b = 0, 0, 0
	local seg = math.floor(h * 6) % 6
	if seg == 0 then
		r, g, b = c, x, 0
	elseif seg == 1 then
		r, g, b = x, c, 0
	elseif seg == 2 then
		r, g, b = 0, c, x
	elseif seg == 3 then
		r, g, b = 0, x, c
	elseif seg == 4 then
		r, g, b = x, 0, c
	else
		r, g, b = c, 0, x
	end
	return Color3.new(r + m, g + m, b + m)
end

local function color3ToHex(col)
	return string.format(
		"#%02X%02X%02X",
		math.clamp(math.floor((col.R or 0) * 255 + 0.5), 0, 255),
		math.clamp(math.floor((col.G or 0) * 255 + 0.5), 0, 255),
		math.clamp(math.floor((col.B or 0) * 255 + 0.5), 0, 255)
	)
end

local function parseColorInput(val)
	if type(val) == "string" then
		local clean = val:gsub("^#", ""):gsub("%s+", "")
		if #clean == 6 and clean:match("^[0-9a-fA-F]+$") then
			return Color3.fromHex(clean)
		end
	elseif type(val) == "table" and type(val.__color) == "string" then
		return parseColorInput(val.__color)
	elseif typeof(val) == "Color3" or (type(val) == "table" and val._t == "Color3") then
		return val
	end
	return nil
end

local COLOR_PRESETS = {
	"#8B5CF6", "#EC5CD8", "#49A8FF", "#45F0C2",
	"#35D878", "#FF9B38", "#EBCB48", "#F16D79",
	"#EF4444", "#FFFFFF", "#9CA3AF", "#262626",
}

-- Pure native HSV ColorPicker (0 external images, full presets + 3 UIGradient sliders + Hex input)
function Elements.ColorPicker(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, hit, title, detail, info, rowMeta = createRow(section, cfg.Name or "Color", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -126, 0, 18)
	hit.Size = UDim2.new(1, 0, 0, 52)

	local initial = parseColorInput(cfg.Default) or C.accent
	local curH, curS, curV = color3ToHSV(initial)

	-- Right preview chip (#RRGGBB + glowing rounded swatch)
	local previewChip = create("TextButton", {
		Name = "ColorChip",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(108, 30),
		BackgroundColor3 = Color3.fromHex("#070707"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(previewChip, 9)
	local chipStroke = Util.stroke(previewChip, Color3.fromHex("#282828"), 1)

	local swatch = create("Frame", {
		Name = "Swatch",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.fromOffset(22, 18),
		BackgroundColor3 = initial,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, previewChip)
	Util.corner(swatch, 6)
	Util.stroke(swatch, C.pureWhite, 1, 0.55)

	local chipHex = label({
		Name = "HexReadout",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Text = color3ToHex(initial),
		TextSize = 10,
		Font = Enum.Font.Code,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, previewChip)

	-- Collapsible inline picker panel
	local panel = create("Frame", {
		Name = "PickerPanel",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#060606"),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
	}, info)
	Util.corner(panel, 10)
	Util.stroke(panel, Color3.fromHex("#222222"), 1)
	Util.padding(panel, 10, 10, 10, 10)
	Util.list(panel, 8)

	-- 12 curated quick-preset dots
	local presetRow = create("Frame", {
		Name = "Presets",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
	}, panel)
	Util.hlist(presetRow, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Left)

	local presets = type(cfg.Presets) == "table" and #cfg.Presets > 0 and cfg.Presets or COLOR_PRESETS
	local object = {
		Instance = row,
		Type = "ColorPicker",
		Value = initial,
		Opened = false,
		Callback = cfg.Callback,
	}

	local hueThumb, satThumb, valThumb, satGrad, valGrad, hexBox
	local hueValLbl, satValLbl, valValLbl

	local function syncVisuals()
		local col = hsvToColor3(curH, curS, curV)
		object.Value = col
		local hexStr = color3ToHex(col)
		swatch.BackgroundColor3 = col
		chipHex.Text = hexStr
		if hexBox and not hexBox:IsFocused() then
			hexBox.Text = hexStr
		end
		local pureHue = hsvToColor3(curH, 1, 1)
		if satGrad then
			satGrad.Color = ColorSequence.new(hsvToColor3(curH, 0, curV), hsvToColor3(curH, 1, curV))
		end
		if valGrad then
			valGrad.Color = ColorSequence.new(Color3.fromHex("#000000"), hsvToColor3(curH, curS, 1))
		end
		if hueThumb then
			hueThumb.Position = UDim2.new(math.clamp(curH, 0, 1), 0, 0.5, 0)
			hueThumb.BackgroundColor3 = pureHue
		end
		if satThumb then
			satThumb.Position = UDim2.new(math.clamp(curS, 0, 1), 0, 0.5, 0)
			satThumb.BackgroundColor3 = col
		end
		if valThumb then
			valThumb.Position = UDim2.new(math.clamp(curV, 0, 1), 0, 0.5, 0)
			valThumb.BackgroundColor3 = col
		end
		if hueValLbl then
			hueValLbl.Text = tostring(math.floor(curH * 360 + 0.5)) .. "°"
		end
		if satValLbl then
			satValLbl.Text = tostring(math.floor(curS * 100 + 0.5)) .. "%"
		end
		if valValLbl then
			valValLbl.Text = tostring(math.floor(curV * 100 + 0.5)) .. "%"
		end
	end

	local function buildChannelBar(order, tag, colorSeq, onDrag)
		local wrap = create("Frame", {
			Name = "Chan_" .. tag,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
		}, panel)
		label({
			Size = UDim2.fromOffset(18, 18),
			Text = tag,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.secondary,
		}, wrap)
		local readLbl = label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(36, 18),
			Text = "0",
			TextSize = 10,
			Font = Enum.Font.Code,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, wrap)
		local bar = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 22, 0.5, 0),
			Size = UDim2.new(1, -64, 0, 10),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
		}, wrap)
		Util.corner(bar, 99)
		Util.stroke(bar, Color3.fromHex("#2C2C2C"), 1, 0.25)
		local grad = create("UIGradient", { Color = colorSeq }, bar)
		local thumb = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, bar)
		Util.corner(thumb, 99)
		Util.stroke(thumb, C.pureWhite, 2, 0)

		local dragging = false
		local function applyX(px)
			local w = math.max(1, bar.AbsoluteSize.X)
			local a = math.clamp((px - bar.AbsolutePosition.X) / w, 0, 1)
			onDrag(a)
			syncVisuals()
			safeCall(object.Callback, object.Value)
			if object._notifyChanged then
				object:_notifyChanged(object.Value)
			end
		end
		bar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				if section.Region and section.Region.Parent then
					section.Region.ScrollingEnabled = false
				end
				applyX(inp.Position.X)
			end
		end)
		section.maid:Give(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				applyX(inp.Position.X)
			end
		end))
		section.maid:Give(UserInputService.InputEnded:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				if section.Region and section.Region.Parent then
					section.Region.ScrollingEnabled = true
				end
			end
		end))
		return thumb, grad, readLbl
	end

	for idx, hexPreset in ipairs(presets) do
		local pCol = parseColorInput(hexPreset) or C.accent
		local dot = create("TextButton", {
			Name = "Preset_" .. idx,
			LayoutOrder = idx,
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = pCol,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, presetRow)
		Util.corner(dot, 99)
		Util.stroke(dot, C.pureWhite, 1, 0.58)
		dot.MouseButton1Click:Connect(function()
			Util.playSound("click")
			Util.pop(dot, 1.18)
			object:SetValue(pCol)
		end)
	end

	hueThumb, _, hueValLbl = buildChannelBar(2, "H", ColorSequence.new({
		ColorSequenceKeypoint.new(0 / 6, Color3.fromHex("#FF3B30")),
		ColorSequenceKeypoint.new(1 / 6, Color3.fromHex("#FFCC00")),
		ColorSequenceKeypoint.new(2 / 6, Color3.fromHex("#34C759")),
		ColorSequenceKeypoint.new(3 / 6, Color3.fromHex("#00C7BE")),
		ColorSequenceKeypoint.new(4 / 6, Color3.fromHex("#3478F6")),
		ColorSequenceKeypoint.new(5 / 6, Color3.fromHex("#AF52DE")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#FF3B30")),
	}), function(a) curH = a end)

	satThumb, satGrad, satValLbl = buildChannelBar(3, "S", ColorSequence.new(C.pureWhite, initial), function(a) curS = a end)
	valThumb, valGrad, valValLbl = buildChannelBar(4, "V", ColorSequence.new(Color3.fromHex("#000000"), initial), function(a) curV = a end)

	-- Bottom Hex input bar
	local hexRow = create("Frame", {
		Name = "HexRow",
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
	}, panel)
	label({
		Size = UDim2.fromOffset(42, 26),
		Text = "HEX",
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.secondary,
	}, hexRow)
	hexBox = create("TextBox", {
		Name = "HexInput",
		Position = UDim2.fromOffset(44, 0),
		Size = UDim2.fromOffset(102, 26),
		BackgroundColor3 = Color3.fromHex("#0E0E0E"),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Text = color3ToHex(initial),
		PlaceholderText = "#8B5CF6",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.text,
		TextSize = 11,
		Font = Enum.Font.Code,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, hexRow)
	Util.corner(hexBox, 7)
	local hexStroke = Util.stroke(hexBox, Color3.fromHex("#282828"), 1)
	hexBox.Focused:Connect(function()
		tween(hexStroke, T.Fast, { Color = Color3.fromHex("#4D4D4D") })
	end)
	hexBox.FocusLost:Connect(function()
		tween(hexStroke, T.Fast, { Color = Color3.fromHex("#282828") })
		local parsed = parseColorInput(hexBox.Text)
		if parsed then
			object:SetValue(parsed)
		else
			hexBox.Text = color3ToHex(object.Value)
		end
	end)

	function object:GetValue()
		return self.Value
	end

	function object:GetHex()
		return color3ToHex(self.Value)
	end

	function object:SetValue(val, silent)
		local parsed = parseColorInput(val)
		if not parsed then
			return
		end
		curH, curS, curV = color3ToHSV(parsed)
		syncVisuals()
		if not silent then
			safeCall(self.Callback, self.Value)
		end
	end

	function object:Open()
		self.Opened = true
		panel.Visible = true
		tween(chipStroke, T.Fast, { Color = Color3.fromHex("#4A4A4A") })
	end

	function object:Close()
		self.Opened = false
		panel.Visible = false
		tween(chipStroke, T.Fast, { Color = Color3.fromHex("#282828") })
	end

	local function toggleOpen()
		Util.playSound("click")
		if object.Opened then
			object:Close()
		else
			object:Open()
		end
	end
	hit.MouseButton1Click:Connect(toggleOpen)
	previewChip.MouseButton1Click:Connect(toggleOpen)

	syncVisuals()
	hoverRow(section, row, function(hovered)
		if hovered then
			Util.playSound("hover")
		end
		if not object.Opened then
			tween(chipStroke, T.Fast, { Color = hovered and Color3.fromHex("#3D3D3D") or Color3.fromHex("#282828") })
		end
	end, rowMeta)

	return finish(section, cfg, object, row, title, detail)
end

-- Sleek animated inline Segmented Control (2-5 quick-switch options)
function Elements.Segmented(section, cfg)
	cfg = normalize(cfg, "Name")
	local options = table.clone(type(cfg.Options) == "table" and #cfg.Options > 0 and cfg.Options or { "Off", "On" })
	local count = #options
	local segW = math.clamp(cfg.Width or (count * 64 + 8), 116, 286)
	local row, _, title, detail, _, rowMeta = createRow(section, cfg.Name or "Mode", cfg.Description, segW + 24, cfg)

	local track = create("Frame", {
		Name = "SegmentTrack",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(segW, 30),
		BackgroundColor3 = Color3.fromHex("#050505"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, row)
	Util.corner(track, 9)
	Util.stroke(track, Color3.fromHex("#232323"), 1)

	local indicator = create("Frame", {
		Name = "ActivePill",
		Position = UDim2.new(0, 3, 0, 3),
		Size = UDim2.new(1 / math.max(1, count), -6, 1, -6),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, track)
	Util.corner(indicator, 7)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#262626")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#161616")),
		}),
	}, indicator)
	Util.stroke(indicator, Color3.fromHex("#3E3E3E"), 1, 0.12)

	local btnHolder = create("Frame", {
		Name = "Buttons",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, track)

	local activeIdx = 1
	if type(cfg.Default) == "number" and options[cfg.Default] then
		activeIdx = cfg.Default
	elseif cfg.Default ~= nil then
		for i, opt in ipairs(options) do
			if opt == cfg.Default then
				activeIdx = i
				break
			end
		end
	end

	local object = {
		Instance = row,
		Type = "Segmented",
		Value = options[activeIdx],
		Index = activeIdx,
		Callback = cfg.Callback,
	}

	local buttons = {}
	local function updateIndicator(animate)
		local n = math.max(1, #options)
		local goal = {
			Position = UDim2.new((activeIdx - 1) / n, 3, 0, 3),
			Size = UDim2.new(1 / n, -6, 1, -6),
		}
		tween(indicator, animate and T.Fast or nil, goal)
		for i, btn in ipairs(buttons) do
			tween(btn, animate and T.Fast or nil, {
				TextColor3 = i == activeIdx and C.pureWhite or C.secondary,
			})
		end
	end

	local function rebuild()
		for _, b in ipairs(buttons) do
			b:Destroy()
		end
		buttons = {}
		local n = math.max(1, #options)
		for i, opt in ipairs(options) do
			local b = create("TextButton", {
				Name = "Seg_" .. i,
				Position = UDim2.fromScale((i - 1) / n, 0),
				Size = UDim2.fromScale(1 / n, 1),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = tostring(opt),
				TextSize = 10,
				Font = Enum.Font.GothamMedium,
				TextColor3 = i == activeIdx and C.pureWhite or C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 4,
			}, btnHolder)
			b.MouseButton1Click:Connect(function()
				if i ~= activeIdx then
					Util.playSound("tab")
					object:SetValue(opt)
				end
			end)
			table.insert(buttons, b)
		end
		updateIndicator(false)
	end

	function object:GetValue()
		return self.Value
	end

	function object:GetIndex()
		return self.Index
	end

	function object:SetValue(val, silent)
		local targetIdx = nil
		if type(val) == "number" and options[val] then
			targetIdx = val
		else
			for i, opt in ipairs(options) do
				if opt == val then
					targetIdx = i
					break
				end
			end
		end
		if not targetIdx then
			return
		end
		activeIdx = targetIdx
		self.Index = targetIdx
		self.Value = options[targetIdx]
		updateIndicator(true)
		if not silent then
			safeCall(self.Callback, self.Value, self.Index)
		end
	end

	function object:SetOptions(newList)
		if type(newList) ~= "table" or #newList == 0 then
			return
		end
		options = table.clone(newList)
		activeIdx = math.clamp(activeIdx, 1, #options)
		self.Index = activeIdx
		self.Value = options[activeIdx]
		rebuild()
	end

	rebuild()
	hoverRow(section, row, function(hovered)
		if hovered then
			Util.playSound("hover")
		end
	end, rowMeta)

	return finish(section, cfg, object, row, title, detail)
end

-- Live animated luminous Progress Bar card (Quest / Boss HP / XP / Backpack)
local PROGRESS_TONES = {
	violet = { l = Color3.fromHex("#4C1D95"), r = Color3.fromHex("#A855F7"), rim = Color3.fromHex("#D8B4FE") },
	aurora = { l = Color3.fromHex("#7C3AED"), r = Color3.fromHex("#F472B6"), rim = Color3.fromHex("#FDE2FF") },
	cyan = { l = Color3.fromHex("#0E7490"), r = Color3.fromHex("#38BDF8"), rim = Color3.fromHex("#BAE6FD") },
	amber = { l = Color3.fromHex("#9A3412"), r = Color3.fromHex("#FB923C"), rim = Color3.fromHex("#FED7AA") },
	green = { l = Color3.fromHex("#065F46"), r = Color3.fromHex("#34D399"), rim = Color3.fromHex("#A7F3D0") },
	white = { l = Color3.fromHex("#7A7A7A"), r = Color3.fromHex("#F5F5F5"), rim = Color3.fromHex("#FFFFFF") },
}

function Elements.Progress(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Progress", cfg.Description or cfg.Status or "", 0, rowCfg)
	title.Size = UDim2.new(1, -92, 0, 18)

	local maxVal = math.max(1e-5, tonumber(cfg.Max) or 100)
	local curVal = math.clamp(tonumber(cfg.Value or cfg.Default) or 0, 0, maxVal)
	local toneKey = string.lower(tostring(cfg.Tone or "violet"))
	local tone = PROGRESS_TONES[toneKey] or PROGRESS_TONES.violet

	local badge = create("Frame", {
		Name = "ProgressBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(72, 22),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(badge, 99)
	Util.stroke(badge, Color3.fromHex("#292929"), 1)
	local badgeLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "0%",
		TextSize = 10,
		Font = Enum.Font.Code,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, badge)

	local trackWrap = create("Frame", {
		Name = "TrackWrap",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
	}, info)

	local barTrack = create("Frame", {
		Name = "BarTrack",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.65),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = Color3.fromHex("#050505"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, trackWrap)
	Util.corner(barTrack, 99)
	Util.stroke(barTrack, Color3.fromHex("#222222"), 1)

	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, barTrack)
	Util.corner(fill, 99)
	local fillGrad = create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.l),
			ColorSequenceKeypoint.new(0.82, tone.r),
			ColorSequenceKeypoint.new(1, tone.rim),
		}),
	}, fill)

	local object = {
		Instance = row,
		Type = "Progress",
		Value = curVal,
		Max = maxVal,
	}

	local function formatBadge(v, m)
		if type(cfg.Format) == "function" then
			return tostring(cfg.Format(v, m))
		end
		if cfg.ShowRatio then
			return string.format("%d / %d", math.floor(v + 0.5), math.floor(m + 0.5))
		end
		return string.format("%d%%", math.floor((v / m) * 100 + 0.5))
	end

	local function renderBar(animate)
		local ratio = math.clamp(curVal / maxVal, 0, 1)
		fill.Visible = ratio > 0.004
		tween(fill, animate and T.Slow or nil, { Size = UDim2.fromScale(math.max(0.02, ratio), 1) })
		badgeLbl.Text = formatBadge(curVal, maxVal)
	end

	function object:SetValue(v, newMax, statusText)
		if newMax ~= nil then
			maxVal = math.max(1e-5, tonumber(newMax) or maxVal)
			self.Max = maxVal
		end
		curVal = math.clamp(tonumber(v) or 0, 0, maxVal)
		self.Value = curVal
		if statusText ~= nil and detail then
			detail.Text = tostring(statusText)
		end
		renderBar(true)
	end

	function object:GetValue()
		return self.Value
	end

	function object:GetMax()
		return self.Max
	end

	function object:GetRatio()
		return math.clamp(self.Value / self.Max, 0, 1)
	end

	function object:SetStatus(text)
		if detail then
			detail.Text = tostring(text or "")
		end
	end

	function object:SetTone(newTone)
		local t = PROGRESS_TONES[string.lower(tostring(newTone or "violet"))] or PROGRESS_TONES.violet
		fillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, t.l),
			ColorSequenceKeypoint.new(0.82, t.r),
			ColorSequenceKeypoint.new(1, t.rim),
		})
	end

	renderBar(false)
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- Compact multi-action row with 2-4 side-by-side Aurora Pill buttons
function Elements.MultiButton(section, cfg)
	cfg = cfg or {}
	local defs = type(cfg.Buttons) == "table" and cfg.Buttons or {}
	if #defs == 0 then
		defs = { { Text = "Confirm", Tone = "mint" }, { Text = "Cancel", Tone = "rose_prism" } }
	end
	local hasTitle = cfg.Name ~= nil and cfg.Name ~= ""
	local row, _, title, detail, info, rowMeta = createRow(
		section,
		hasTitle and cfg.Name or "Actions",
		cfg.Description,
		0,
		hasTitle and cfg or { Icon = cfg.Icon, IconTone = cfg.IconTone }
	)
	if not hasTitle then
		title.Visible = false
	end

	local bar = create("Frame", {
		Name = "ActionButtons",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
	}, info)
	local gap = cfg.Gap or 8
	local n = #defs
	local btnApis = {}

	for i, def in ipairs(defs) do
		local tKey = string.lower(tostring(def.Tone or def.ActionTone or def.Style or "default"))
		local style = BUTTON_STYLES[tKey] or BUTTON_STYLES.default
		local leftOff = i == 1 and 0 or (gap * 0.5)
		local rightOff = i == n and 0 or (gap * 0.5)
		local btn = create("TextButton", {
			Name = "Btn_" .. i,
			Position = UDim2.new((i - 1) / n, leftOff, 0, 2),
			Size = UDim2.new(1 / n, -(leftOff + rightOff), 0, 28),
			BackgroundColor3 = style.mesh and C.pureWhite or style.baseBg,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 3,
		}, bar)
		Util.corner(btn, 99)

		local bStroke = Util.stroke(btn, C.pureWhite, 1.1, style.strokeTrans or 0.1)
		create("UIGradient", { Rotation = style.strokeRot or 0, Color = makeColorSeq(style.strokeGrad) }, bStroke)
		if style.mesh then
			create("UIGradient", { Rotation = style.meshRot or 12, Color = makeColorSeq(style.mesh) }, btn)
		end
		local bScale = create("UIScale", { Scale = 1 }, btn)

		local lbl = label({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(def.Text or def.Name or ("Action " .. i)),
			TextSize = 11,
			Font = Enum.Font.GothamBold,
			TextColor3 = style.text or C.pureWhite,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
		}, btn)

		local function fire()
			Util.playSound("click")
			Util.ripple(btn, style.ripple or C.pureWhite, 0.72, 0.30)
			safeCall(def.Callback)
		end
		btn.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(bScale, T.Fast, { Scale = 1.02 })
			tween(bStroke, T.Fast, { Transparency = 0 })
		end)
		btn.MouseLeave:Connect(function()
			tween(bScale, T.Fast, { Scale = 1 })
			tween(bStroke, T.Fast, { Transparency = style.strokeTrans or 0.1 })
		end)
		btn.MouseButton1Down:Connect(function()
			tween(bScale, T.Press, { Scale = 0.94 })
		end)
		btn.MouseButton1Up:Connect(function()
			tween(bScale, T.Spring or T.Fast, { Scale = 1 })
		end)
		btn.MouseButton1Click:Connect(fire)

		table.insert(btnApis, {
			Instance = btn,
			Fire = fire,
			SetText = function(_, txt) lbl.Text = tostring(txt or "") end,
		})
	end

	local object = { Instance = row, Type = "MultiButton", Buttons = btnApis }
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end


-- ============================================================================
-- RangeSlider — Pure-Instance dual-thumb Min..Max capsule slider (touch+mouse)
-- ============================================================================
function Elements.RangeSlider(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Range", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -112, 0, 18)

	local minB = tonumber(cfg.Min) or 0
	local maxB = tonumber(cfg.Max) or 100
	if maxB <= minB then
		maxB = minB + 1
	end
	local inc = math.max(1e-4, tonumber(cfg.Increment or cfg.Step) or 1)
	local minGap = math.max(0, tonumber(cfg.MinGap) or 0)
	local prefix = tostring(cfg.Prefix or "")
	local suffix = tostring(cfg.Suffix or "")
	local decimals = cfg.Decimals
	if decimals == nil then
		if inc < 0.01 then
			decimals = 3
		elseif inc < 0.1 then
			decimals = 2
		elseif inc < 1 then
			decimals = 1
		else
			decimals = 0
		end
	end

	local function snap(v)
		local s = math.floor(((v - minB) / inc) + 0.5) * inc + minB
		return math.clamp(s, minB, maxB)
	end
	local function fmtNum(v)
		if decimals == 0 then
			return string.format("%d", math.floor(v + (v >= 0 and 0.5 or -0.5)))
		end
		return string.format("%." .. decimals .. "f", v)
	end

	local defTbl = type(cfg.Default) == "table" and cfg.Default or {}
	local lowVal = snap(tonumber(defTbl[1] or defTbl.Min or cfg.DefaultMin) or (minB + (maxB - minB) * 0.2))
	local highVal = snap(tonumber(defTbl[2] or defTbl.Max or cfg.DefaultMax) or (minB + (maxB - minB) * 0.75))
	if highVal < lowVal + minGap then
		highVal = math.clamp(lowVal + minGap, minB, maxB)
		lowVal = math.clamp(highVal - minGap, minB, maxB)
	end

	local toneKey = string.lower(tostring(cfg.Tone or "violet"))
	local tone = PROGRESS_TONES[toneKey] or PROGRESS_TONES.violet

	local pill = create("Frame", {
		Name = "RangeBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(92, 22),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(pill, 99)
	Util.stroke(pill, Color3.fromHex("#292929"), 1)
	local pillLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 10,
		Font = Enum.Font.Code,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, pill)

	local hitWrap = create("Frame", {
		Name = "TrackWrap",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, info)

	local track = create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = Color3.fromHex("#050505"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, hitWrap)
	Util.corner(track, 99)
	Util.stroke(track, Color3.fromHex("#242424"), 1)

	local fill = create("Frame", {
		Name = "SpanFill",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.2, 0.5),
		Size = UDim2.new(0.55, 0, 1, 0),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, track)
	Util.corner(fill, 99)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tone.l),
			ColorSequenceKeypoint.new(0.75, tone.r),
			ColorSequenceKeypoint.new(1, tone.rim),
		}),
	}, fill)

	local function makeThumb(name)
		local th = create("Frame", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, track)
		Util.corner(th, 99)
		Util.stroke(th, Color3.fromHex("#0B0B0B"), 1.5, 0.15)
		local core = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = tone.r or C.accent,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, th)
		Util.corner(core, 99)
		local sc = create("UIScale", { Scale = 1 }, th)
		return th, sc
	end
	local lowThumb, lowScale = makeThumb("LowThumb")
	local highThumb, highScale = makeThumb("HighThumb")

	local object = {
		Instance = row,
		Type = "RangeSlider",
		Value = { lowVal, highVal },
		Callback = cfg.Callback,
	}

	local function renderVisuals(instant)
		local span = maxB - minB
		local aL = math.clamp((lowVal - minB) / span, 0, 1)
		local aH = math.clamp((highVal - minB) / span, 0, 1)
		local posFill = UDim2.fromScale(aL, 0.5)
		local sizeFill = UDim2.new(math.max(0.01, aH - aL), 0, 1, 0)
		local posL = UDim2.fromScale(aL, 0.5)
		local posH = UDim2.fromScale(aH, 0.5)
		if instant then
			fill.Position = posFill
			fill.Size = sizeFill
			lowThumb.Position = posL
			highThumb.Position = posH
		else
			tween(fill, T.Fast, { Position = posFill, Size = sizeFill })
			tween(lowThumb, T.Fast, { Position = posL })
			tween(highThumb, T.Fast, { Position = posH })
		end
		local rangeStr = prefix .. fmtNum(lowVal) .. suffix .. " – " .. prefix .. fmtNum(highVal) .. suffix
		pillLbl.Text = rangeStr
		pill.Size = UDim2.fromOffset(math.clamp(math.floor(#rangeStr * 6.2 + 18), 66, 170), 22)
	end

	function object:GetValue()
		return { lowVal, highVal }
	end
	function object:GetMin()
		return lowVal
	end
	function object:GetMax()
		return highVal
	end
	function object:SetValue(v, highArg, silentArg, instant)
		local nl, nh, silent = lowVal, highVal, false
		if type(v) == "table" then
			nl = tonumber(v[1] or v.Min or v.min) or lowVal
			nh = tonumber(v[2] or v.Max or v.max) or highVal
			silent = highArg == true
			instant = silentArg == true
		else
			nl = tonumber(v) or lowVal
			nh = tonumber(highArg) or highVal
			silent = silentArg == true
		end
		nl = snap(nl)
		nh = snap(nh)
		if nl > nh then
			nl, nh = nh, nl
		end
		if nh - nl < minGap then
			nh = math.clamp(nl + minGap, minB, maxB)
			nl = math.clamp(nh - minGap, minB, maxB)
		end
		local changed = nl ~= lowVal or nh ~= highVal
		lowVal, highVal = nl, nh
		self.Value = { lowVal, highVal }
		renderVisuals(instant)
		if changed and not silent then
			safeCall(self.Callback, { lowVal, highVal }, lowVal, highVal)
		end
	end

	local activeThumb = nil -- "low" | "high"
	local function applyPx(px)
		local w = math.max(1, track.AbsoluteSize.X)
		local alpha = math.clamp((px - track.AbsolutePosition.X) / w, 0, 1)
		local raw = snap(minB + (maxB - minB) * alpha)
		if activeThumb == "low" then
			local clamped = math.min(raw, highVal - minGap)
			if clamped ~= lowVal then
				object:SetValue(clamped, highVal, false, true)
			end
		elseif activeThumb == "high" then
			local clamped = math.max(raw, lowVal + minGap)
			if clamped ~= highVal then
				object:SetValue(lowVal, clamped, false, true)
			end
		end
	end

	hitWrap.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			local w = math.max(1, track.AbsoluteSize.X)
			local alpha = math.clamp((inp.Position.X - track.AbsolutePosition.X) / w, 0, 1)
			local aL = (lowVal - minB) / (maxB - minB)
			local aH = (highVal - minB) / (maxB - minB)
			activeThumb = math.abs(alpha - aL) <= math.abs(alpha - aH) and "low" or "high"
			tween(activeThumb == "low" and lowScale or highScale, T.Press, { Scale = 1.18 })
			if section.Region and section.Region.Parent then
				section.Region.ScrollingEnabled = false
			end
			applyPx(inp.Position.X)
		end
	end)
	section.maid:Give(UserInputService.InputChanged:Connect(function(inp)
		if activeThumb and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			applyPx(inp.Position.X)
		end
	end))
	section.maid:Give(UserInputService.InputEnded:Connect(function(inp)
		if activeThumb and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
			tween(lowScale, T.Fast, { Scale = 1 })
			tween(highScale, T.Fast, { Scale = 1 })
			activeThumb = nil
			if section.Region and section.Region.Parent then
				section.Region.ScrollingEnabled = true
			end
		end
	end))

	renderVisuals(true)
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- ============================================================================
-- Stepper — Precision [ - ] value [ + ] numeric pill (great for mobile)
-- ============================================================================
function Elements.Stepper(section, cfg)
	cfg = normalize(cfg, "Name")
	local minV = tonumber(cfg.Min) or 0
	local maxV = tonumber(cfg.Max) or 100
	local stepV = math.max(1e-4, tonumber(cfg.Step or cfg.Increment) or 1)
	local prefix = tostring(cfg.Prefix or "")
	local suffix = tostring(cfg.Suffix or "")
	local decimals = cfg.Decimals
	if decimals == nil then
		decimals = stepV < 0.1 and 2 or (stepV < 1 and 1 or 0)
	end
	local function clampSnap(v)
		local n = math.floor(((tonumber(v) or minV) - minV) / stepV + 0.5) * stepV + minV
		return math.clamp(n, minV, maxV)
	end
	local cur = clampSnap(cfg.Default ~= nil and cfg.Default or cfg.Value or minV)

	local row, _, title, detail, _, rowMeta = createRow(section, cfg.Name or "Counter", cfg.Description, 144, cfg)

	local capsule = create("Frame", {
		Name = "StepperCapsule",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(124, 30),
		BackgroundColor3 = Color3.fromHex("#050505"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(capsule, 99)
	Util.stroke(capsule, Color3.fromHex("#282828"), 1)

	local function makeStepBtn(name, isPlus)
		local b = create("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(isPlus and 1 or 0, 0.5),
			Position = UDim2.new(isPlus and 1 or 0, isPlus and -3 or 3, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Color3.fromHex("#171717"),
			AutoButtonColor = false,
			Text = isPlus and "+" or "−",
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.pureWhite,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, capsule)
		Util.corner(b, 99)
		local st = Util.stroke(b, Color3.fromHex("#303030"), 1)
		local sc = create("UIScale", { Scale = 1 }, b)
		b.MouseEnter:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = Color3.fromHex("#232323") })
			tween(st, T.Fast, { Color = Color3.fromHex("#464646") })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = Color3.fromHex("#171717") })
			tween(st, T.Fast, { Color = Color3.fromHex("#303030") })
			tween(sc, T.Fast, { Scale = 1 })
		end)
		b.MouseButton1Down:Connect(function()
			tween(sc, T.Press, { Scale = 0.88 })
		end)
		b.MouseButton1Up:Connect(function()
			tween(sc, T.Fast, { Scale = 1 })
		end)
		return b
	end
	local minusBtn = makeStepBtn("MinusBtn", false)
	local plusBtn = makeStepBtn("PlusBtn", true)

	local valLbl = label({
		Name = "ValueLabel",
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -56, 1, 0),
		Text = "",
		TextSize = 11,
		Font = Enum.Font.Code,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, capsule)

	local object = {
		Instance = row,
		Type = "Stepper",
		Value = cur,
		Callback = cfg.Callback,
	}

	local function sync()
		local f = decimals == 0
			and string.format("%d", math.floor(cur + (cur >= 0 and 0.5 or -0.5)))
			or string.format("%." .. decimals .. "f", cur)
		valLbl.Text = prefix .. f .. suffix
		minusBtn.TextTransparency = cur <= minV + 1e-6 and 0.65 or 0
		plusBtn.TextTransparency = cur >= maxV - 1e-6 and 0.65 or 0
	end

	function object:GetValue()
		return cur
	end
	function object:SetValue(v, silent)
		local nxt = clampSnap(v)
		local changed = nxt ~= cur
		cur = nxt
		self.Value = cur
		sync()
		if changed and not silent then
			safeCall(self.Callback, cur)
		end
	end
	function object:Increment(delta, silent)
		self:SetValue(cur + (tonumber(delta) or stepV), silent)
	end
	function object:Decrement(delta, silent)
		self:SetValue(cur - (tonumber(delta) or stepV), silent)
	end

	minusBtn.MouseButton1Click:Connect(function()
		if cur > minV + 1e-6 then
			Util.playSound("click")
			object:Decrement()
		end
	end)
	plusBtn.MouseButton1Click:Connect(function()
		if cur < maxV - 1e-6 then
			Util.playSound("click")
			object:Increment()
		end
	end)

	sync()
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- ============================================================================
-- TagPicker — Multi-select wrapping obsidian chip pills
-- ============================================================================
function Elements.TagPicker(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Tags", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -76, 0, 18)

	local options = type(cfg.Options) == "table" and table.clone(cfg.Options) or {}
	local maxSelect = tonumber(cfg.MaxSelect) or nil
	local toneKey = string.lower(tostring(cfg.Tone or "violet"))
	local dotCol = (PROGRESS_TONES[toneKey] and PROGRESS_TONES[toneKey].r) or C.accent
	local selected = {}
	if type(cfg.Default) == "table" then
		for _, item in ipairs(cfg.Default) do
			selected[tostring(item)] = true
		end
	elseif type(cfg.Default) == "string" and cfg.Default ~= "" then
		selected[cfg.Default] = true
	end

	local countPill = create("Frame", {
		Name = "CountBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(48, 20),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, row)
	Util.corner(countPill, 99)
	Util.stroke(countPill, Color3.fromHex("#282828"), 1)
	local countLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "0 / 0",
		TextSize = 9,
		Font = Enum.Font.Code,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, countPill)

	local wrap = create("Frame", {
		Name = "TagWrap",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, info)
	local wrapLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Wraps = true,
	}, wrap)
	Util.padding(wrap, 2, 0, 2, 0)

	local chips = {}
	local object = {
		Instance = row,
		Type = "TagPicker",
		Callback = cfg.Callback,
	}

	local function selectedArray()
		local out = {}
		for _, opt in ipairs(options) do
			local k = tostring(opt)
			if selected[k] then
				table.insert(out, k)
			end
		end
		return out
	end

	local function syncChipStyles()
		local activeN = 0
		for _, opt in ipairs(options) do
			local k = tostring(opt)
			local isOn = selected[k] == true
			if isOn then
				activeN += 1
			end
			local ch = chips[k]
			if ch then
				tween(ch.btn, T.Fast, { BackgroundColor3 = isOn and Color3.fromHex("#1C1C1C") or Color3.fromHex("#090909") })
				tween(ch.stroke, T.Fast, { Color = isOn and dotCol or Color3.fromHex("#262626"), Transparency = isOn and 0.15 or 0.1 })
				tween(ch.dot, T.Fast, { BackgroundColor3 = isOn and dotCol or Color3.fromHex("#3A3A3A") })
				tween(ch.lbl, T.Fast, { TextColor3 = isOn and C.pureWhite or C.textSoft })
			end
		end
		local cText = tostring(activeN) .. " / " .. tostring(maxSelect or #options)
		countLbl.Text = cText
		countPill.Size = UDim2.fromOffset(math.clamp(math.floor(#cText * 6.0 + 18), 44, 88), 20)
	end

	local function rebuildChips()
		for _, c in ipairs(wrap:GetChildren()) do
			if c ~= wrapLayout and c.ClassName ~= "UIPadding" then
				c:Destroy()
			end
		end
		table.clear(chips)
		for i, opt in ipairs(options) do
			local k = tostring(opt)
			local chipW = math.clamp(math.floor(#k * 6.5 + 32), 54, 180)
			local b = create("TextButton", {
				Name = "Tag_" .. i,
				LayoutOrder = i,
				Size = UDim2.fromOffset(chipW, 26),
				BackgroundColor3 = Color3.fromHex("#090909"),
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 4,
			}, wrap)
			Util.corner(b, 99)
			local st = Util.stroke(b, Color3.fromHex("#262626"), 1)
			local dot = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = Color3.fromHex("#3A3A3A"),
				BorderSizePixel = 0,
				ZIndex = 5,
			}, b)
			Util.corner(dot, 99)
			local lbl = label({
				Position = UDim2.fromOffset(21, 0),
				Size = UDim2.new(1, -28, 1, 0),
				Text = k,
				TextSize = 10,
				Font = Enum.Font.GothamMedium,
				TextColor3 = C.textSoft,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, b)
			chips[k] = { btn = b, stroke = st, dot = dot, lbl = lbl }
			b.MouseButton1Click:Connect(function()
				Util.playSound("click")
				object:ToggleTag(k)
			end)
		end
		syncChipStyles()
	end

	function object:GetValue()
		return selectedArray()
	end
	function object:SetValue(list, silent)
		selected = {}
		if type(list) == "table" then
			local n = 0
			for _, item in ipairs(list) do
				if not maxSelect or n < maxSelect then
					selected[tostring(item)] = true
					n += 1
				end
			end
		end
		syncChipStyles()
		if not silent then
			safeCall(self.Callback, selectedArray())
		end
	end
	function object:ToggleTag(tag, silent)
		local k = tostring(tag)
		if selected[k] then
			selected[k] = nil
		else
			if maxSelect then
				local cnt = #selectedArray()
				if cnt >= maxSelect then
					return false
				end
			end
			selected[k] = true
		end
		syncChipStyles()
		local arr = selectedArray()
		if not silent then
			safeCall(self.Callback, arr)
			if self._notifyChanged then
				self:_notifyChanged(arr)
			end
		end
		return true
	end
	function object:SelectAll(silent)
		local list = {}
		for _, opt in ipairs(options) do
			if not maxSelect or #list < maxSelect then
				table.insert(list, tostring(opt))
			end
		end
		self:SetValue(list, silent)
	end
	function object:Clear(silent)
		self:SetValue({}, silent)
	end
	function object:SetOptions(newOpts, keepSelection)
		options = type(newOpts) == "table" and table.clone(newOpts) or {}
		if not keepSelection then
			selected = {}
		else
			local valid = {}
			for _, opt in ipairs(options) do
				valid[tostring(opt)] = true
			end
			for k in pairs(selected) do
				if not valid[k] then
					selected[k] = nil
				end
			end
		end
		rebuildChips()
	end

	rebuildChips()
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- ============================================================================
-- CopyField — Read-only monospace copyable pill card (JobId / Discord / Keys)
-- ============================================================================
function Elements.CopyField(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Copy Value", cfg.Description, 0, rowCfg)

	local curVal = tostring(cfg.Value or cfg.Default or "")
	local masked = cfg.Masked == true
	local allowReveal = cfg.AllowReveal ~= false and cfg.Masked == true
	local copyLabel = tostring(cfg.CopyText or "Copy")
	local copiedLabel = tostring(cfg.CopiedText or "Copied")

	local bar = create("Frame", {
		Name = "CopyBar",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = Color3.fromHex("#060606"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, info)
	Util.corner(bar, 9)
	local barStroke = Util.stroke(bar, Color3.fromHex("#252525"), 1)

	local copyBtnW = 66
	local rightPad = allowReveal and (copyBtnW + 34) or (copyBtnW + 10)
	local valLbl = label({
		Name = "CodeText",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -rightPad - 10, 1, 0),
		Text = "",
		TextSize = 11,
		Font = Enum.Font.Code,
		TextColor3 = C.textSoft,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, bar)

	if allowReveal then
		local eyeBtn = create("TextButton", {
			Name = "RevealBtn",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(copyBtnW + 8), 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = Color3.fromHex("#141414"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 5,
		}, bar)
		Util.corner(eyeBtn, 99)
		Util.stroke(eyeBtn, Color3.fromHex("#2B2B2B"), 1)
		Icons.create(eyeBtn, "eye", 12, C.textSoft, UDim2.fromScale(0.5, 0.5), 6)
		eyeBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			masked = not masked
			valLbl.Text = masked and string.rep("•", math.clamp(#curVal, 6, 24)) or curVal
		end)
	end

	local copyBtn = create("TextButton", {
		Name = "CopyBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.fromOffset(copyBtnW, 24),
		BackgroundColor3 = Color3.fromHex("#181818"),
		AutoButtonColor = false,
		Text = copyLabel,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, bar)
	Util.corner(copyBtn, 99)
	local copyStroke = Util.stroke(copyBtn, Color3.fromHex("#343434"), 1)

	local copyToken = 0
	local object = {
		Instance = row,
		Type = "CopyField",
		Value = curVal,
		Callback = cfg.Callback,
	}

	local function renderText()
		valLbl.Text = masked and string.rep("•", math.clamp(#curVal, 6, 24)) or curVal
	end
	function object:GetValue()
		return curVal
	end
	function object:SetValue(str, silent)
		curVal = tostring(str or "")
		self.Value = curVal
		renderText()
		if not silent then
			safeCall(self.Callback, curVal)
		end
	end
	function object:SetMasked(isMasked)
		masked = isMasked == true
		renderText()
	end
	function object:Copy()
		local copied = false
		if type(setclipboard) == "function" then
			copied = pcall(setclipboard, curVal)
		elseif type(toclipboard) == "function" then
			copied = pcall(toclipboard, curVal)
		end
		Util.playSound("click")
		copyToken += 1
		local myTok = copyToken
		copyBtn.Text = copiedLabel
		tween(copyBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#102418"), TextColor3 = C.green })
		tween(copyStroke, T.Fast, { Color = C.green })
		tween(barStroke, T.Fast, { Color = C.green })
		task.delay(1.5, function()
			if myTok == copyToken and copyBtn.Parent then
				copyBtn.Text = copyLabel
				tween(copyBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#181818"), TextColor3 = C.pureWhite })
				tween(copyStroke, T.Fast, { Color = Color3.fromHex("#343434") })
				tween(barStroke, T.Fast, { Color = Color3.fromHex("#252525") })
			end
		end)
		if type(cfg.OnCopy) == "function" then
			safeCall(cfg.OnCopy, curVal, copied)
		end
		return copied
	end

	copyBtn.MouseButton1Click:Connect(function()
		object:Copy()
	end)

	renderText()
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- ============================================================================
-- Console — Live scrolling OLED black activity / debug log widget
-- ============================================================================
local CONSOLE_LEVELS = {
	info = { tag = "INFO", color = Color3.fromHex("#A5B4FC") },
	success = { tag = "OK", color = Color3.fromHex("#34D399") },
	warning = { tag = "WARN", color = Color3.fromHex("#FBBF24") },
	warn = { tag = "WARN", color = Color3.fromHex("#FBBF24") },
	error = { tag = "ERR", color = Color3.fromHex("#F87171") },
}

function Elements.Console(section, cfg)
	cfg = normalize(cfg, "Name")
	local rowCfg = table.clone(cfg)
	rowCfg._topAlignIcon = true
	rowCfg.Icon = rowCfg.Icon or "terminal"
	local row, _, title, detail, info, rowMeta = createRow(section, cfg.Name or "Activity Log", cfg.Description, 0, rowCfg)
	title.Size = UDim2.new(1, -118, 0, 18)

	local maxLines = math.clamp(tonumber(cfg.MaxLines) or 60, 1, 500)
	local boxHeight = math.clamp(tonumber(cfg.Height) or 126, 68, 360)
	local showTime = cfg.ShowTimestamps ~= false

	local hdrActions = create("Frame", {
		Name = "ConsoleActions",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(102, 22),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, row)
	Util.hlist(hdrActions, 5, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local function makeMiniBtn(order, text)
		local b = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.fromOffset(48, 21),
			BackgroundColor3 = Color3.fromHex("#111111"),
			AutoButtonColor = false,
			Text = text,
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, hdrActions)
		Util.corner(b, 99)
		Util.stroke(b, Color3.fromHex("#282828"), 1)
		b.MouseEnter:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = Color3.fromHex("#1C1C1C"), TextColor3 = C.pureWhite })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = Color3.fromHex("#111111"), TextColor3 = C.textSoft })
		end)
		return b
	end
	local copyBtn = makeMiniBtn(1, "Copy")
	local clearBtn = makeMiniBtn(2, "Clear")

	local box = create("ScrollingFrame", {
		Name = "ConsoleScroll",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, boxHeight),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromHex("#3A3A3A"),
		BackgroundColor3 = Color3.fromHex("#040404"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
	}, info)
	Util.corner(box, 9)
	Util.stroke(box, Color3.fromHex("#222222"), 1)
	Util.padding(box, 7, 9, 7, 9)
	local logList = Util.list(box, 3)

	local entries = {}
	local lineCounter = 0
	local object = {
		Instance = row,
		Type = "Console",
	}

	local function nowStamp()
		local ok, s = pcall(function()
			local d = os.date("*t")
			if type(d) == "table" then
				return string.format("%02d:%02d:%02d", d.hour or 0, d.min or 0, d.sec or 0)
			end
			return "00:00:00"
		end)
		return ok and s or "00:00:00"
	end

	function object:Log(msg, level)
		local lvKey = string.lower(tostring(level or "info"))
		local meta = CONSOLE_LEVELS[lvKey] or CONSOLE_LEVELS.info
		local stamp = nowStamp()
		local cleanMsg = tostring(msg or "")
		lineCounter += 1

		local lineFrame = create("Frame", {
			Name = "Line_" .. lineCounter,
			LayoutOrder = lineCounter,
			Size = UDim2.new(1, 0, 0, 16),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, box)

		local prefixTxt = showTime and ("[" .. stamp .. "] ") or ""
		local tagLbl = label({
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(showTime and 96 or 38, 15),
			Text = prefixTxt .. meta.tag,
			TextSize = 10,
			Font = Enum.Font.Code,
			TextColor3 = meta.color,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 4,
		}, lineFrame)
		local msgLbl = label({
			Position = UDim2.fromOffset(showTime and 100 or 42, 0),
			Size = UDim2.new(1, -(showTime and 100 or 42), 0, 15),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = cleanMsg,
			TextSize = 10,
			Font = Enum.Font.Code,
			TextColor3 = Color3.fromHex("#D4D4D4"),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 4,
		}, lineFrame)
		local _ = tagLbl, msgLbl

		table.insert(entries, {
			time = stamp,
			level = meta.tag,
			message = cleanMsg,
			node = lineFrame,
		})
		while #entries > maxLines do
			local old = table.remove(entries, 1)
			if old.node and old.node.Parent then
				old.node:Destroy()
			end
		end
		pcall(function()
			local contentY = logList.AbsoluteContentSize.Y
			if contentY > boxHeight then
				box.CanvasPosition = Vector2.new(0, contentY - boxHeight + 16)
			end
		end)
		return self
	end
	function object:Info(m) return self:Log(m, "info") end
	function object:Success(m) return self:Log(m, "success") end
	function object:Warn(m) return self:Log(m, "warning") end
	function object:Error(m) return self:Log(m, "error") end
	function object:Clear()
		for _, e in ipairs(entries) do
			if e.node and e.node.Parent then
				e.node:Destroy()
			end
		end
		table.clear(entries)
		box.CanvasPosition = Vector2.zero
	end
	function object:GetLines()
		local out = {}
		for i, e in ipairs(entries) do
			out[i] = string.format("[%s] [%s] %s", e.time, e.level, e.message)
		end
		return out
	end
	function object:Export()
		return table.concat(self:GetLines(), "\n")
	end

	copyBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		local text = object:Export()
		if type(setclipboard) == "function" then
			pcall(setclipboard, text)
		elseif type(toclipboard) == "function" then
			pcall(toclipboard, text)
		end
		copyBtn.Text = "Done"
		task.delay(1.2, function()
			if copyBtn.Parent then
				copyBtn.Text = "Copy"
			end
		end)
	end)
	clearBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		object:Clear()
	end)

	if type(cfg.Lines) == "table" then
		for _, item in ipairs(cfg.Lines) do
			if type(item) == "table" then
				object:Log(item.Text or item.Message or item[1], item.Level or item[2])
			else
				object:Log(item, "info")
			end
		end
	end

	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- =========================================================================
-- Checkbox (compact sculpted OLED rounded-square check control w/ spring tick)
-- =========================================================================
function Elements.Checkbox(section, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or (cfg or {})
	local value = cfg.Default == true
	local accentHex = cfg.Color
	local activeCol = typeof(accentHex) == "Color3" and accentHex
		or (type(accentHex) == "string" and Color3.fromHex(accentHex))
		or (section.Window and section.Window._accentColor)
		or C.violet

	local row, hit, title, detail, _, rowMeta = createRow(section, cfg.Name or "Checkbox", cfg.Description, 56, cfg)

	local box = create("Frame", {
		Name = "CheckBox",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Color3.fromHex("#070707"),
		BorderSizePixel = 0,
		ZIndex = 5,
	}, row)
	Util.corner(box, 7)
	local boxStroke = Util.stroke(box, Color3.fromHex("#2F2F2F"), 1.2, 0.05)
	local boxScale = create("UIScale", { Scale = 1 }, box)

	local fill = create("Frame", {
		Name = "CheckFill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = value and 0 or 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, box)
	Util.corner(fill, 7)
	local fillGrad = create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, activeCol:Lerp(C.pureWhite, 0.18)),
			ColorSequenceKeypoint.new(1, activeCol),
		}),
	}, fill)

	-- Crisp pure-Instance vector checkmark
	local tickHolder = create("Frame", {
		Name = "Tick",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, box)
	local tickScale = create("UIScale", { Scale = value and 1 or 0.01 }, tickHolder)
	local armA = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.30, 0.59),
		Size = UDim2.fromOffset(5, 2),
		Rotation = 45,
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = value and 0 or 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, tickHolder)
	Util.corner(armA, 99)
	local armB = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.62, 0.48),
		Size = UDim2.fromOffset(8.5, 2),
		Rotation = -48,
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = value and 0 or 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, tickHolder)
	Util.corner(armB, 99)

	local function applyVisual(animate)
		local info = animate and T.Fast or nil
		local spring = animate and (T.Spring or T.Fast) or nil
		tween(fill, info, { BackgroundTransparency = value and 0 or 1 })
		tween(boxStroke, info, { Color = value and activeCol:Lerp(C.pureWhite, 0.25) or Color3.fromHex("#2F2F2F") })
		tween(armA, info, { BackgroundTransparency = value and 0 or 1 })
		tween(armB, info, { BackgroundTransparency = value and 0 or 1 })
		tween(tickScale, spring, { Scale = value and 1 or 0.01 })
		if rowMeta and rowMeta.setActive then
			rowMeta.setActive(value, animate)
		end
	end

	local object = {
		Type = "Checkbox",
		Instance = row,
	}

	function object:GetValue()
		return value
	end

	function object:SetValue(newVal, silent)
		local nv = newVal == true
		if nv == value then
			return
		end
		value = nv
		applyVisual(true)
		if silent ~= true then
			safeCall(cfg.Callback, value)
		end
	end

	function object:SetColor(col)
		activeCol = typeof(col) == "Color3" and col or Color3.fromHex(tostring(col))
		fillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, activeCol:Lerp(C.pureWhite, 0.18)),
			ColorSequenceKeypoint.new(1, activeCol),
		})
		applyVisual(true)
	end

	function object:Toggle()
		self:SetValue(not value, false)
	end

	hit.MouseButton1Down:Connect(function()
		if object._disabled then
			return
		end
		tween(boxScale, T.Press, { Scale = 0.86 })
	end)
	hit.MouseButton1Up:Connect(function()
		tween(boxScale, T.Spring or T.Fast, { Scale = 1 })
	end)
	hit.MouseButton1Click:Connect(function()
		if object._disabled then
			return
		end
		Util.playSound(value and "toggleOff" or "toggleOn")
		object:SetValue(not value, false)
	end)

	applyVisual(false)
	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

-- =========================================================================
-- StatusBadge (live telemetry status row w/ pulsing dot & explicit-width pill)
-- =========================================================================
local STATUS_TONES = {
	green = { dot = Color3.fromHex("#22C55E"), text = Color3.fromHex("#86EFAC"), rim = Color3.fromHex("#1F4D32") },
	blue = { dot = Color3.fromHex("#3B82F6"), text = Color3.fromHex("#93C5FD"), rim = Color3.fromHex("#1E3A5F") },
	cyan = { dot = Color3.fromHex("#06B6D4"), text = Color3.fromHex("#67E8F9"), rim = Color3.fromHex("#164E63") },
	yellow = { dot = Color3.fromHex("#F59E0B"), text = Color3.fromHex("#FCD34D"), rim = Color3.fromHex("#4D3512") },
	red = { dot = Color3.fromHex("#EF4444"), text = Color3.fromHex("#FCA5A5"), rim = Color3.fromHex("#522020") },
	violet = { dot = Color3.fromHex("#A855F7"), text = Color3.fromHex("#D8B4FE"), rim = Color3.fromHex("#3B2157") },
	neutral = { dot = Color3.fromHex("#A3A3A3"), text = Color3.fromHex("#E5E5E5"), rim = Color3.fromHex("#2F2F2F") },
}

function Elements.StatusBadge(section, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or (cfg or {})
	local statusText = tostring(cfg.Status or cfg.Value or "Online")
	local statusTone = tostring(cfg.Tone or "green"):lower()
	local pulsing = cfg.Pulse ~= false

	local function calcPillW(str)
		return math.clamp(math.floor(#tostring(str) * 6.4 + 34), 66, 176)
	end

	local initW = calcPillW(statusText)
	local row, _, title, detail, _, rowMeta = createRow(section, cfg.Name or "Status", cfg.Description, initW + 28, cfg)
	local meta = STATUS_TONES[statusTone] or STATUS_TONES.green

	local pill = create("Frame", {
		Name = "StatusPill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(initW, 24),
		BackgroundColor3 = Color3.fromHex("#080808"),
		BorderSizePixel = 0,
		ZIndex = 5,
	}, row)
	Util.corner(pill, 99)
	local pillStroke = Util.stroke(pill, meta.rim, 1, 0.05)

	local dotHalo = create("Frame", {
		Name = "DotHalo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = meta.dot,
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, pill)
	Util.corner(dotHalo, 99)

	local dot = create("Frame", {
		Name = "StatusDot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = meta.dot,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, pill)
	Util.corner(dot, 99)
	if pulsing then
		Util.pulseDot(dot, section.maid, 2.2)
	end

	local pillLbl = label({
		Name = "StatusLabel",
		Position = UDim2.fromOffset(22, 0),
		Size = UDim2.new(1, -30, 1, 0),
		Text = statusText,
		TextSize = 10,
		Font = Theme.Fonts.Bold,
		TextColor3 = meta.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	}, pill)

	local object = {
		Type = "StatusBadge",
		Instance = row,
		Pill = pill,
	}

	function object:GetStatus()
		return statusText, statusTone
	end
	function object:GetValue()
		return statusText
	end

	function object:SetStatus(newText, newTone, newDetail)
		if newText ~= nil then
			statusText = tostring(newText)
			pillLbl.Text = statusText
			local nw = calcPillW(statusText)
			tween(pill, T.Fast, { Size = UDim2.fromOffset(nw, 24) })
		end
		if newTone ~= nil then
			statusTone = tostring(newTone):lower()
			local m = STATUS_TONES[statusTone] or STATUS_TONES.neutral
			tween(dot, T.Fast, { BackgroundColor3 = m.dot })
			tween(dotHalo, T.Fast, { BackgroundColor3 = m.dot })
			tween(pillStroke, T.Fast, { Color = m.rim })
			tween(pillLbl, T.Fast, { TextColor3 = m.text })
		end
		if newDetail ~= nil and detail then
			detail.Text = tostring(newDetail)
			detail.Visible = tostring(newDetail) ~= ""
		end
		return self
	end

	function object:SetValue(v, silent)
		if type(v) == "table" then
			self:SetStatus(v.Status or v[1], v.Tone or v[2], v.Description or v[3])
		else
			self:SetStatus(v)
		end
		local _ = silent
	end

	hoverRow(section, row, nil, rowMeta)
	return finish(section, cfg, object, row, title, detail)
end

return Elements
