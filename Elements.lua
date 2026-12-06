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

	-- Satin vertical obsidian-glass fill (refined smoky elevation melting into deep carbon base)
	create("UIGradient", {
		Name = "SurfaceGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#18191F")),
			ColorSequenceKeypoint.new(0.40, Color3.fromHex("#111216")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0B0C0F")),
		}),
	}, row)

	-- Soft left atmospheric glass tint behind icon tile (concentric corner — zero leak)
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
		Rotation = 12,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, washCol),
			ColorSequenceKeypoint.new(0.32, washCol:Lerp(Color3.fromHex("#111216"), 0.62)),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0F1014")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, hasTone and 0.855 or 0.945),
			NumberSequenceKeypoint.new(0.18, hasTone and 0.935 or 0.975),
			NumberSequenceKeypoint.new(0.40, 0.99),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, toneWash)

	-- Right-side ambient backlight reflection (subtle on vibrant buttons/sliders, dynamic on active toggles)
	local hasStaticRight = cfg._rightGlowColor ~= nil and cfg._rightGlowDynamic ~= true
	local rightPeak = cfg._rightGlowPeak or 0.87
	local rightWash = create("Frame", {
		Name = "RightWash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.pureWhite,
		BackgroundTransparency = hasStaticRight and 0 or 1,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, row)
	Util.corner(rightWash, ROW_RADIUS)
	local rightWashGrad = create("UIGradient", {
		Rotation = 172,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rightCol),
			ColorSequenceKeypoint.new(0.30, rightCol:Lerp(Color3.fromHex("#111216"), 0.56)),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0F1014")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, rightPeak),
			NumberSequenceKeypoint.new(0.18, math.min(0.97, rightPeak + 0.09)),
			NumberSequenceKeypoint.new(0.40, 0.992),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, rightWash)

	-- Top hover luminance veil (fades cleanly without mutating row's #FFFFFF UIGradient base!)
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
			ColorSequenceKeypoint.new(0.55, Color3.fromHex("#CFD4E6")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#15161B")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.915),
			NumberSequenceKeypoint.new(0.5, 0.965),
			NumberSequenceKeypoint.new(1, 0.99),
		}),
	}, hoverVeil)

	-- Whisper 1px inset top specular glass lip (strictly inside rounded corners)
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
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, hasTone and fg:Lerp(C.pureWhite, 0.55) or C.pureWhite),
			ColorSequenceKeypoint.new(0.32, C.pureWhite),
			ColorSequenceKeypoint.new(0.75, C.pureWhite),
			ColorSequenceKeypoint.new(1, hasStaticRight and rightCol:Lerp(C.pureWhite, 0.55) or C.pureWhite),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.16, 0.64),
			NumberSequenceKeypoint.new(0.50, 0.58),
			NumberSequenceKeypoint.new(0.84, 0.66),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topRim)

	-- Sculpted directional gradient hairline bevel border (replaces flat uniform grey box outline)
	local idleStrokeTrans = 0.28
	local leftBevel = hasTone and Color3.fromHex("#464854"):Lerp(fg, 0.34) or Color3.fromHex("#42444F")
	local rightBevel = hasStaticRight and Color3.fromHex("#2F313B"):Lerp(rightCol, 0.30) or Color3.fromHex("#292B34")
	local rowStroke = Util.stroke(row, C.pureWhite, 1, idleStrokeTrans)
	local rowStrokeGrad = create("UIGradient", {
		Rotation = 14,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, leftBevel),
			ColorSequenceKeypoint.new(0.26, Color3.fromHex("#2E303A")),
			ColorSequenceKeypoint.new(0.68, Color3.fromHex("#1C1D24")),
			ColorSequenceKeypoint.new(1, rightBevel),
		}),
	}, rowStroke)

	-- Subtle animated left focus rail on hover
	local hoverRail = create("Frame", {
		Name = "HoverRail",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(2, 4),
		BackgroundColor3 = hasTone and fg or C.pureWhite,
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
		local tileTop = hasTone and bg:Lerp(fg, 0.24) or Color3.fromHex("#282A33")
		local tileBot = hasTone and bg:Lerp(Color3.fromHex("#0A0B0E"), 0.45) or Color3.fromHex("#16171D")
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tileTop),
				ColorSequenceKeypoint.new(1, tileBot),
			}),
		}, iconBox)
		iconStroke = Util.stroke(iconBox, C.pureWhite, 1, hasTone and 0.44 or 0.58)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, hasTone and fg:Lerp(C.pureWhite, 0.35) or Color3.fromHex("#707384")),
				ColorSequenceKeypoint.new(0.55, hasTone and br:Lerp(Color3.fromHex("#252630"), 0.55) or Color3.fromHex("#343640")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#1B1C22")),
			}),
		}, iconStroke)
		iconObj = Icons.create(iconBox, cfg.Icon, 14, fg, UDim2.fromScale(0.5, 0.5), 3)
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
		TextColor3 = Color3.fromHex("#F5F6FA"),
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
			TextColor3 = Color3.fromHex("#8B8E9B"),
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

	function meta.setActiveGlow(active, activeColor, animate)
		meta.isActive = active == true
		local col = activeColor or rightCol
		if active then
			rightWashGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, col),
				ColorSequenceKeypoint.new(0.36, col:Lerp(Color3.fromHex("#141519"), 0.52)),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#121317")),
			})
			rowStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, leftBevel),
				ColorSequenceKeypoint.new(0.32, Color3.fromHex("#363844")),
				ColorSequenceKeypoint.new(0.68, Color3.fromHex("#282932"):Lerp(col, 0.22)),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#464854"):Lerp(col, 0.56)),
			})
		else
			rowStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, leftBevel),
				ColorSequenceKeypoint.new(0.28, Color3.fromHex("#353742")),
				ColorSequenceKeypoint.new(0.66, Color3.fromHex("#212229")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#2F313B")),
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
				Transparency = hovered and (hasTone and 0.16 or 0.28) or (hasTone and 0.44 or 0.58),
			})
		end
		if extra then
			extra(hovered)
		end
	end, nil)
	section.maid:Give(entry)
	return entry
end

local function finish(section, cfg, object, row, title, detail)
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

	function object:SetVisible(visible)
		row.Visible = visible
	end

	function object:Destroy()
		row:Destroy()
	end

	if cfg.Flag then
		section.Window.Flags[cfg.Flag] = object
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

	function object:SetVisible(visible)
		frame.Visible = visible
	end

	function object:Destroy()
		frame:Destroy()
	end

	section.maid:Give(object)
	return object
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
		BackgroundColor3 = Color3.fromHex("#0C0D12"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(selectPill, 9)
	local pillStroke = Util.stroke(selectPill, Color3.fromHex("#30323D"), 1, 0.12)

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
		BackgroundColor3 = Color3.fromHex("#101010"),
		BorderSizePixel = 0,
		Visible = false,
	}, info)
	Util.corner(list, 8)
	local listStroke = Util.stroke(list, Color3.fromHex("#242424"), 1)
	Util.padding(list, 4, 4, 4, 4)
	Util.list(list, 2)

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
		tween(pillStroke, T.Fast, { Color = Color3.fromHex("#30323D"), Transparency = 0.12 })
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
		safeCall(object.Callback, object:GetValue())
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

	function object:SetOptions(newOptions)
		options = table.clone(newOptions)
		local valid = {}
		for _, option in options do
			valid[option] = selected[option]
		end
		selected = valid
		build()
		refreshText()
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
			tween(pillStroke, T.Fast, { Color = hovered and Color3.fromHex("#474A5A") or Color3.fromHex("#30323D") })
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
		BackgroundColor3 = Color3.fromHex("#0C0D12"),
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
	local stroke = Util.stroke(box, Color3.fromHex("#30323D"), 1, 0.12)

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
		tween(stroke, T.Fast, { Color = C.accentLight, Transparency = 0 })
		tween(box, T.Fast, { BackgroundColor3 = Color3.fromHex("#12131B") })
	end)

	box.FocusLost:Connect(function(enterPressed)
		tween(stroke, T.Fast, { Color = Color3.fromHex("#30323D"), Transparency = 0.12 })
		tween(box, T.Fast, { BackgroundColor3 = Color3.fromHex("#0C0D12") })
		object.Value = box.Text
		safeCall(object.Callback, box.Text, enterPressed)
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
		BackgroundColor3 = Color3.fromHex("#0C0D12"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 2,
	}, row)
	Util.corner(button, 8)
	local stroke = Util.stroke(button, Color3.fromHex("#343745"), 1, 0.1)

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

	return finish(section, cfg, object, row, title, detail)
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
			ColorSequenceKeypoint.new(0, Color3.fromHex("#18191F")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#111216")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0B0C0F")),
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
		Rotation = 12,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, washCol),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#0F1014")),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, cfg.Tone and 0.855 or 0.945),
			NumberSequenceKeypoint.new(0.26, 0.955),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, pWash)
	local pStroke = Util.stroke(row, C.pureWhite, 1, 0.28)
	create("UIGradient", {
		Rotation = 14,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, cfg.Tone and Color3.fromHex("#4E515E"):Lerp(fg, 0.42) or Color3.fromHex("#4B4D59")),
			ColorSequenceKeypoint.new(0.35, Color3.fromHex("#333540")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#22232B")),
		}),
	}, pStroke)
	Util.topHighlight(row, 0.62, 4)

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
	function object:SetVisible(visible)
		row.Visible = visible
	end
	function object:Destroy()
		row:Destroy()
	end
	section.maid:Give(row)
	return object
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
			Color = ColorSequence.new(Color3.fromHex("#2E303C")),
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
		Color = ColorSequence.new(Color3.fromHex("#2E303C")),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.14, 0.25),
			NumberSequenceKeypoint.new(0.86, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, fLine)
	return { Instance = frame, Type = "Divider" }
end

return Elements
