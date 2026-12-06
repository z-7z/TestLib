local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)
local Charts = require(script.Parent.Charts)

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween
local R = Theme.Radius

local create, tween, label, corner, stroke, padding =
	Util.create, Util.tween, Util.label, Util.corner, Util.stroke, Util.padding

local Widgets = {}

local function resolveTone(tone)
	if tone == "green" or tone == "success" then
		return C.green, C.greenPillBg
	elseif tone == "red" or tone == "danger" or tone == "error" then
		return C.red, C.redPillBg
	elseif tone == "yellow" or tone == "warning" then
		return C.yellow, C.yellowPillBg
	elseif tone == "amber" then
		return C.amber, C.yellowPillBg
	elseif tone == "blue" then
		return C.blue, C.bluePillBg
	elseif tone == "pink" or tone == "magenta" then
		return C.pink, C.pinkPillBg
	end
	return C.accentLight, C.accentPillBg
end

local function makeHeaderIcon(parent, iconKey, color)
	local pill = create("Frame", {
		Name = "IconPill",
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, parent)
	corner(pill, 8)
	stroke(pill, C.border, 1)
	Icons.create(pill, iconKey or "dot", 12, color or C.textSoft, UDim2.fromScale(0.5, 0.5), 4)
	return pill
end

local function makeStatusPill(parent, text, tone, props)
	local sFg, sBg = resolveTone(tone)
	local base = {
		Size = UDim2.fromOffset(78, 22),
		BackgroundColor3 = sBg,
		BorderSizePixel = 0,
		ZIndex = 4,
	}
	if props then
		for k, v in props do
			base[k] = v
		end
	end
	local pill = create("Frame", base, parent)
	corner(pill, 7)
	stroke(pill, sFg, 1, 0.76)

	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = sFg,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, pill)
	corner(dot, R.Pill)

	label({
		Position = UDim2.fromOffset(17, 0),
		Size = UDim2.new(1, -22, 1, 0),
		Text = tostring(text or ""),
		TextSize = 9,
		Font = F.Medium,
		TextColor3 = sFg,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
	}, pill)
	return pill
end

local function mountCardRoot(tab, defaultName, defaultHeight, parentOverride, propsOverride, radius, glowPreset, borderColor)
	local parent = parentOverride
	local props = propsOverride
	if not parent then
		tab.sectionCounter += 1
		parent = tab.Scroller
		props = {
			Name = defaultName,
			LayoutOrder = tab.sectionCounter,
			Size = UDim2.new(1, 0, 0, defaultHeight),
		}
	else
		props = props or {
			Name = defaultName,
			Size = UDim2.fromScale(1, 1),
		}
	end
	return Util.card(parent, props, radius or R.Card, borderColor or C.border, glowPreset)
end

local function makeCircleActionRow(parent, actions, yOffset, centered)
	local row = create("Frame", {
		Name = "CircleActions",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, yOffset or 0),
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, parent)

	local hAlign = centered and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left
	Util.hlist(row, centered and 16 or 14, Enum.VerticalAlignment.Top, hAlign)

	for idx, def in (actions or {}) do
		local isPrimary = def.Primary == true or (def.Primary == nil and idx == 1)
		local slot = create("Frame", {
			Name = "Action_" .. idx,
			LayoutOrder = idx,
			Size = UDim2.fromOffset(52, 50),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, row)

		local btn = create("TextButton", {
			Name = "Btn",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = isPrimary and C.pureWhite or C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 5,
		}, slot)
		corner(btn, R.Pill)
		local bStroke
		if isPrimary then
			create("UIGradient", {
				Rotation = 135,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, C.accentLight),
					ColorSequenceKeypoint.new(0.5, C.accent),
					ColorSequenceKeypoint.new(1, C.accentDeep),
				}),
			}, btn)
			bStroke = stroke(btn, C.accentLight, 1, 0.55)
		else
			bStroke = stroke(btn, C.border, 1)
		end

		local ic = Icons.create(btn, def.Icon or "plus", 14, isPrimary and C.pureWhite or C.textSoft, UDim2.fromScale(0.5, 0.5), 6)
		local lbl = label({
			Position = UDim2.fromOffset(0, 38),
			Size = UDim2.new(1, 0, 0, 12),
			Text = tostring(def.Name or ""),
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = isPrimary and C.accentLight or C.secondary,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		}, slot)

		btn.MouseEnter:Connect(function()
			if not isPrimary then
				tween(btn, T.Fast, { BackgroundColor3 = C.cardHover })
				tween(bStroke, T.Fast, { Color = C.borderFocus })
				ic.setColor(C.text, T.Fast)
				tween(lbl, T.Fast, { TextColor3 = C.text })
			else
				tween(bStroke, T.Fast, { Transparency = 0.15 })
			end
		end)
		btn.MouseLeave:Connect(function()
			if not isPrimary then
				tween(btn, T.Fast, { BackgroundColor3 = C.cardSecondary })
				tween(bStroke, T.Fast, { Color = C.border })
				ic.setColor(C.textSoft, T.Fast)
				tween(lbl, T.Fast, { TextColor3 = C.secondary })
			else
				tween(bStroke, T.Fast, { Transparency = 0.55 })
			end
		end)
		btn.MouseButton1Click:Connect(function()
			if type(def.Callback) == "function" then
				task.spawn(def.Callback)
			end
		end)
	end

	return row
end

-- ============================================================================
-- NEW REFERENCE-INSPIRED CARDS (v3.1.0)
-- ============================================================================

-- A. Hero Metric Card with ambient corner mesh glow, glass period dropdown,
--    bold hero figure, breakdown rows with directional deltas, and fading sparkline.
function Widgets.HeroMetricCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local glow = cfg.Glow
	if glow == nil then
		glow = "aurora"
	end
	local card = mountCardRoot(tab, "HeroMetricCard", cfg.Height or 296, parentOverride, propsOverride, R.HeroCard, glow, C.border)
	card.ClipsDescendants = true

	local body = create("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, card)
	padding(body, 18, 20, 16, 20)

	-- Header row
	local hdr = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, body)

	local badge = create("Frame", {
		Name = "Badge",
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = Color3.fromHex("#FFFFFF"),
		BackgroundTransparency = 0.80,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, hdr)
	corner(badge, 10)
	stroke(badge, C.pureWhite, 1, 0.78)
	if cfg.Monogram then
		label({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(cfg.Monogram),
			TextSize = 18,
			Font = F.Bold,
			TextColor3 = C.pureWhite,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
		}, badge)
	else
		Icons.create(badge, cfg.Icon or "analytics", 17, C.pureWhite, UDim2.fromScale(0.5, 0.5), 5)
	end

	local hasControls = cfg.Range ~= nil or (type(cfg.Ranges) == "table" and #cfg.Ranges > 0) or cfg.OnMenu ~= nil
	local captionLbl = label({
		Position = UDim2.fromOffset(46, 2),
		Size = UDim2.new(1, hasControls and -178 or -50, 0, 14),
		Text = tostring(cfg.Caption or "Overview"),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, hdr)
	local titleLbl = label({
		Position = UDim2.fromOffset(46, 16),
		Size = UDim2.new(1, hasControls and -178 or -50, 0, 18),
		Text = tostring(cfg.Title or "Total Metric"),
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, hdr)

	-- Right glass controls: Period cycler pill + optional overflow dots pill
	local rightBar = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, -1),
		Size = UDim2.fromOffset(132, 28),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, hdr)
	Util.hlist(rightBar, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local ranges = type(cfg.Ranges) == "table" and cfg.Ranges or nil
	local rangeIdx = 1
	local rangeTextLbl
	local applyRangeFn

	if ranges and #ranges > 0 or cfg.Range then
		local initialLabel = (ranges and ranges[1] and ranges[1].Label) or tostring(cfg.Range or "Last Month")
		local pillW = math.clamp(#initialLabel * 6.4 + 28, 76, 108)
		local rBtn = create("TextButton", {
			Name = "RangePill",
			LayoutOrder = 1,
			Size = UDim2.fromOffset(pillW, 28),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0.85,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 5,
		}, rightBar)
		corner(rBtn, 9)
		local rStroke = stroke(rBtn, C.pureWhite, 1, 0.78)

		rangeTextLbl = label({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -24, 1, 0),
			Text = initialLabel,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = C.pureWhite,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 6,
		}, rBtn)
		Icons.create(rBtn, "chevdown", 8, C.pureWhite, UDim2.new(1, -11, 0.5, 0), 6)

		rBtn.MouseEnter:Connect(function()
			tween(rBtn, T.Fast, { BackgroundTransparency = 0.78 })
			tween(rStroke, T.Fast, { Transparency = 0.62 })
		end)
		rBtn.MouseLeave:Connect(function()
			tween(rBtn, T.Fast, { BackgroundTransparency = 0.85 })
			tween(rStroke, T.Fast, { Transparency = 0.78 })
		end)

		if ranges and #ranges > 1 then
			rBtn.MouseButton1Click:Connect(function()
				rangeIdx = (rangeIdx % #ranges) + 1
				local sel = ranges[rangeIdx]
				rangeTextLbl.Text = tostring(sel.Label or "")
				if type(applyRangeFn) == "function" then
					applyRangeFn(sel)
				end
				if type(cfg.OnRangeChange) == "function" then
					task.spawn(cfg.OnRangeChange, sel, rangeIdx)
				end
			end)
		end
	end

	if cfg.ShowMenu ~= false then
		local mBtn = create("TextButton", {
			Name = "MenuPill",
			LayoutOrder = 2,
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = 0.85,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 5,
		}, rightBar)
		corner(mBtn, 9)
		stroke(mBtn, C.pureWhite, 1, 0.78)
		Icons.create(mBtn, "dots", 12, C.pureWhite, UDim2.fromScale(0.5, 0.5), 6)
		mBtn.MouseEnter:Connect(function()
			tween(mBtn, T.Fast, { BackgroundTransparency = 0.76 })
		end)
		mBtn.MouseLeave:Connect(function()
			tween(mBtn, T.Fast, { BackgroundTransparency = 0.85 })
		end)
		mBtn.MouseButton1Click:Connect(function()
			if type(cfg.OnMenu) == "function" then
				task.spawn(cfg.OnMenu)
			end
		end)
	end

	-- Giant Hero Value
	local function formatHero(val, prefix, suffix)
		local out = ""
		if prefix and prefix ~= "" then
			out ..= string.format('<font color="#A0A0A0" size="18">%s</font>', Util.escape(prefix))
		end
		out ..= Util.escape(val or "0")
		if suffix and suffix ~= "" then
			out ..= string.format('<font color="#A0A0A0" size="16">%s</font>', Util.escape(suffix))
		end
		return out
	end

	local valLbl = label({
		Name = "HeroValue",
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 0, 42),
		RichText = true,
		Text = formatHero(cfg.Value or "0", cfg.Prefix, cfg.Suffix),
		TextSize = 31,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, body)

	-- Breakdown rows
	local bdHolder = create("Frame", {
		Name = "Breakdown",
		Position = UDim2.fromOffset(0, 108),
		Size = UDim2.new(1, 0, 0, 88),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, body)
	Util.list(bdHolder, 4)

	local function renderBreakdown(list)
		Util.clearChildren(bdHolder, true)
		for idx, item in (list or {}) do
			local r = create("Frame", {
				Name = "Row_" .. idx,
				LayoutOrder = idx,
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundTransparency = 1,
				ZIndex = 4,
			}, bdHolder)

			label({
				Size = UDim2.new(0.42, 0, 1, 0),
				Text = tostring(item.Label or ""),
				TextSize = 12,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, r)

			label({
				Position = UDim2.fromScale(0.42, 0),
				Size = UDim2.new(0.32, -4, 1, 0),
				Text = tostring(item.Value or ""),
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = Color3.fromHex("#C6C6C6"),
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, r)

			if item.Delta and item.Delta ~= "" then
				local isUp = item.Up ~= false
				local arrowColor = isUp and C.green or C.red
				Icons.create(
					r,
					isUp and "arrowup" or "arrowdown",
					10,
					arrowColor,
					UDim2.new(0.77, 4, 0.5, 0),
					5
				)
				label({
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.new(0.20, 0, 1, 0),
					Text = tostring(item.Delta),
					TextSize = 11,
					Font = F.Bold,
					TextColor3 = C.pureWhite,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 5,
				}, r)
			end
		end
	end

	-- Bottom fading sparkline
	local spark = Charts.Sparkline(body, UDim2.new(1, 0, 0, 52), UDim2.new(0, 0, 1, -52))

	local api = { Instance = card, TitleLabel = titleLbl, CaptionLabel = captionLbl, ValueLabel = valLbl, Sparkline = spark }
	function api:SetTitle(txt)
		titleLbl.Text = tostring(txt or "")
	end
	function api:SetCaption(txt)
		captionLbl.Text = tostring(txt or "")
	end
	function api:SetValue(val, prefix, suffix)
		valLbl.Text = formatHero(
			val,
			prefix ~= nil and prefix or cfg.Prefix,
			suffix ~= nil and suffix or cfg.Suffix
		)
	end
	function api:SetBreakdown(list)
		renderBreakdown(list)
	end
	function api:SetSeries(vals, labels, col)
		spark:SetData(vals, labels, col)
	end
	function api:SetRange(index)
		if ranges and ranges[index] then
			rangeIdx = index
			local sel = ranges[index]
			if rangeTextLbl then
				rangeTextLbl.Text = tostring(sel.Label or "")
			end
			if sel.Value ~= nil then
				api:SetValue(sel.Value, sel.Prefix, sel.Suffix)
			end
			if sel.Breakdown then
				api:SetBreakdown(sel.Breakdown)
			end
			if sel.Series then
				api:SetSeries(sel.Series, sel.Labels or cfg.Labels)
			end
		end
	end

	applyRangeFn = function(sel)
		if sel.Value ~= nil then
			api:SetValue(sel.Value, sel.Prefix, sel.Suffix)
		end
		if sel.Breakdown then
			api:SetBreakdown(sel.Breakdown)
		end
		if sel.Series then
			api:SetSeries(sel.Series, sel.Labels or cfg.Labels)
		end
	end

	if ranges and ranges[1] then
		api:SetRange(1)
	else
		renderBreakdown(cfg.Breakdown)
		spark:SetData(cfg.Series, cfg.Labels)
	end

	return api
end

-- B. Tabbed Data Table Card (Advances + Billing & Invoice fusion)
--    Inline filter tabs with crisp white bottom active bar, selected row highlight,
--    dot-prefixed tinted status pills, and optional trailing right arrow.
function Widgets.TabbedTable(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local tabsDef = cfg.Tabs or { "All" }
	local columns = cfg.Columns or { "Item", "Info", "Status" }
	local allRows = cfg.Rows or {}
	local activeTab = cfg.DefaultTab or tabsDef[1]
	local selectedIdx = cfg.DefaultSelected or 2
	local showArrow = cfg.ShowArrow ~= false
	local rowH = cfg.RowHeight or 36

	local card = mountCardRoot(tab, "TabbedTable", cfg.Height or 296, parentOverride, propsOverride, R.HeroCard, cfg.Glow, C.border)
	card.ClipsDescendants = true

	-- Top Header Bar (48px) with bottom hairline divider
	local hdr = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)

	create("Frame", {
		Name = "HeaderDivider",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, hdr)

	local iconBox = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 18, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = C.cardGlass,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, hdr)
	corner(iconBox, 7)
	stroke(iconBox, C.borderFocus, 1, 0.45)
	Icons.create(iconBox, cfg.Icon or "filter", 12, C.text, UDim2.fromScale(0.5, 0.5), 5)

	label({
		Position = UDim2.fromOffset(52, 0),
		Size = UDim2.new(0.45, -52, 1, 0),
		Text = tostring(cfg.Title or "Records"),
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, hdr)

	-- Inline filter tabs with bottom crisp white rounded-top indicator
	local tabBar = create("Frame", {
		Name = "FilterTabs",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 0),
		Size = UDim2.new(0.56, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, hdr)
	Util.hlist(tabBar, 16, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local tabButtons = {}
	local renderRows

	for idx, tName in tabsDef do
		local strName = tostring(tName)
		local bw = math.max(30, #strName * 7 + 10)
		local tb = create("TextButton", {
			Name = "Tab_" .. strName,
			LayoutOrder = idx,
			Size = UDim2.new(0, bw, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 5,
		}, tabBar)
		local tLbl = label({
			Size = UDim2.fromScale(1, 1),
			Text = strName,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 6,
		}, tb)
		local bar = create("Frame", {
			Name = "Indicator",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.new(1, 4, 0, 3),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 6,
		}, tb)
		corner(bar, 2)

		tabButtons[strName] = { label = tLbl, bar = bar }

		tb.MouseEnter:Connect(function()
			if activeTab ~= strName then
				tween(tLbl, T.Fast, { TextColor3 = C.textSoft })
			end
		end)
		tb.MouseLeave:Connect(function()
			if activeTab ~= strName then
				tween(tLbl, T.Fast, { TextColor3 = C.secondary })
			end
		end)
		tb.MouseButton1Click:Connect(function()
			if activeTab ~= strName then
				activeTab = strName
				selectedIdx = 1
				for k, ui in tabButtons do
					local on = k == activeTab
					tween(ui.label, T.Fast, { TextColor3 = on and C.pureWhite or C.secondary })
					ui.bar.Visible = on
				end
				renderRows()
				if type(cfg.OnTabChange) == "function" then
					task.spawn(cfg.OnTabChange, activeTab)
				end
			end
		end)
	end

	local function syncTabVisuals()
		for k, ui in tabButtons do
			local on = k == activeTab
			ui.label.TextColor3 = on and C.pureWhite or C.secondary
			ui.bar.Visible = on
		end
	end

	-- Column geometry
	local colCount = math.max(1, #columns)
	local colWidths = {}
	if colCount == 2 then
		colWidths = { 0.68, 0.32 }
	elseif colCount == 3 then
		colWidths = { 0.44, 0.30, 0.26 }
	elseif colCount == 4 then
		colWidths = { 0.31, 0.24, 0.23, 0.22 }
	else
		local s = 1 / colCount
		for i = 1, colCount do
			colWidths[i] = s
		end
	end
	local colOffsets = {}
	local acc = 0
	for i = 1, colCount do
		colOffsets[i] = acc
		acc += colWidths[i]
	end
	local rightPad = showArrow and 26 or 8

	-- Column headers row
	local colHdr = create("Frame", {
		Name = "Columns",
		Position = UDim2.fromOffset(18, 56),
		Size = UDim2.new(1, -(18 + 18 + rightPad - 8), 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)
	for i, cName in columns do
		label({
			Position = UDim2.fromScale(colOffsets[i], 0),
			Size = UDim2.fromScale(colWidths[i], 1),
			Text = tostring(cName),
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = i == 1 and C.textSoft or C.secondary,
			TextXAlignment = i == colCount and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
			ZIndex = 4,
		}, colHdr)
	end

	local scroller = create("ScrollingFrame", {
		Name = "Rows",
		Position = UDim2.fromOffset(10, 77),
		Size = UDim2.new(1, -20, 1, -83),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ZIndex = 4,
	}, card)
	Util.list(scroller, 1)

	renderRows = function()
		Util.clearChildren(scroller, true)
		local filtered = {}
		local activeLower = string.lower(tostring(activeTab or "all"))
		for _, r in allRows do
			if activeLower == "all" then
				table.insert(filtered, r)
			else
				local tag = string.lower(tostring(r.Category or r.Status or ""))
				if tag == activeLower then
					table.insert(filtered, r)
				end
			end
		end

		if #filtered == 0 then
			label({
				Size = UDim2.new(1, 0, 0, 64),
				Text = "No records in " .. tostring(activeTab),
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
			}, scroller)
			return
		end

		for idx, item in filtered do
			local isSelected = idx == selectedIdx
			local hasSub = item.Subtitle ~= nil and item.Subtitle ~= ""
			local rh = hasSub and math.max(rowH, 40) or rowH

			local rBtn = create("TextButton", {
				Name = "Row_" .. idx,
				LayoutOrder = idx,
				Size = UDim2.new(1, 0, 0, rh),
				BackgroundColor3 = isSelected and C.selected or C.hover,
				BackgroundTransparency = isSelected and 0 or 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 4,
			}, scroller)
			corner(rBtn, 9)

			if not isSelected and idx < #filtered then
				create("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 8, 1, 0),
					Size = UDim2.new(1, -16, 0, 1),
					BackgroundColor3 = C.borderSubtle,
					BorderSizePixel = 0,
					ZIndex = 4,
				}, rBtn)
			end

			local inner = create("Frame", {
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -(8 + rightPad), 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 5,
			}, rBtn)

			local primaryColor = isSelected and C.pureWhite or Color3.fromHex("#A4A4A4")
			local valueColor = isSelected and C.pureWhite or C.secondary

			label({
				Position = UDim2.new(0, 0, 0, hasSub and 6 or 0),
				Size = UDim2.new(colWidths[1], -8, hasSub and 0 or 1, hasSub and 15 or 0),
				Text = tostring(item.Title or ""),
				TextSize = 11,
				Font = isSelected and F.Medium or F.Regular,
				TextColor3 = primaryColor,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			}, inner)
			if hasSub then
				label({
					Position = UDim2.new(0, 0, 0, 21),
					Size = UDim2.new(colWidths[1], -8, 0, 13),
					Text = tostring(item.Subtitle),
					TextSize = 9,
					Font = F.Regular,
					TextColor3 = isSelected and C.textSoft or C.muted,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 5,
				}, inner)
			end

			local vals = item.Values or {}
			for ci = 2, colCount - 1 do
				label({
					Position = UDim2.fromScale(colOffsets[ci], 0),
					Size = UDim2.new(colWidths[ci], -8, 1, 0),
					Text = tostring(vals[ci - 1] or ""),
					TextSize = 11,
					Font = (ci == 2 and isSelected) and F.Bold or F.Regular,
					TextColor3 = valueColor,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 5,
				}, inner)
			end

			if colCount >= 2 then
				if item.Status then
					makeStatusPill(inner, item.Status, item.StatusTone or item.Tone or "green", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(colOffsets[colCount] + colWidths[colCount] * 0.5, 0, 0.5, 0),
						Size = UDim2.fromOffset(74, 21),
					})
				elseif vals[colCount - 1] then
					label({
						Position = UDim2.fromScale(colOffsets[colCount], 0),
						Size = UDim2.fromScale(colWidths[colCount], 1),
						Text = tostring(vals[colCount - 1]),
						TextSize = 11,
						Font = isSelected and F.Bold or F.Regular,
						TextColor3 = valueColor,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 5,
					}, inner)
				end
			end

			if showArrow then
				Icons.create(
					rBtn,
					"arrowright",
					11,
					isSelected and C.textSoft or C.muted,
					UDim2.new(1, -13, 0.5, 0),
					5
				)
			end

			rBtn.MouseEnter:Connect(function()
				if not isSelected then
					tween(rBtn, T.Fast, { BackgroundTransparency = 0 })
				end
			end)
			rBtn.MouseLeave:Connect(function()
				if not isSelected then
					tween(rBtn, T.Fast, { BackgroundTransparency = 1 })
				end
			end)
			rBtn.MouseButton1Click:Connect(function()
				selectedIdx = idx
				renderRows()
				if type(item.Callback) == "function" then
					task.spawn(item.Callback, item)
				elseif type(cfg.OnRowClick) == "function" then
					task.spawn(cfg.OnRowClick, item)
				end
			end)
		end
	end

	syncTabVisuals()
	renderRows()

	local api = { Instance = card, Body = scroller }
	function api:SetRows(rows)
		allRows = rows or {}
		renderRows()
	end
	function api:AddRow(rowItem)
		table.insert(allRows, rowItem)
		renderRows()
	end
	function api:SetFilter(tabName)
		if tabButtons[tabName] then
			activeTab = tabName
			selectedIdx = 1
			syncTabVisuals()
			renderRows()
		end
	end
	function api:SelectRow(idx)
		selectedIdx = idx or 1
		renderRows()
	end
	return api
end

-- C. Cashflow / Diverging Bar Chart Card (Image 2 style)
function Widgets.CashflowCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "CashflowCard", cfg.Height or 224, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 16, 16, 14, 16)

	label({
		Size = UDim2.new(0.65, 0, 0, 18),
		Text = tostring(cfg.Title or "Cashflow"),
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, card)

	if cfg.Subtitle then
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.35, 0, 0, 18),
			Text = tostring(cfg.Subtitle),
			TextSize = 9,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 4,
		}, card)
	end

	local chart = Charts.DivergingBars(card, UDim2.new(1, 0, 1, -28), UDim2.fromOffset(0, 28), cfg.OnSelect)
	chart:SetData(cfg.Data or {}, cfg.Selected or 4, cfg.SeriesLabels)

	local api = { Instance = card, Chart = chart }
	function api:SetData(data, sel, labels)
		chart:SetData(data, sel, labels)
	end
	function api:SelectIndex(idx)
		chart:SelectIndex(idx)
	end
	return api
end

-- D. Area Line Chart Card with timeframe pill switcher & action pills (Image 2 Apple Inc. style)
function Widgets.AreaChartCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "AreaChartCard", cfg.Height or 224, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 16, 16, 14, 16)

	local ranges = cfg.Ranges or {}
	local activeRangeIdx = cfg.DefaultRange or math.min(3, math.max(1, #ranges))

	-- Top title + timeframe pills
	local top = create("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)

	label({
		Size = UDim2.new(0.5, 0, 0, 17),
		Text = tostring(cfg.Title or "Metric Trend"),
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, top)

	if cfg.Subtitle then
		label({
			Position = UDim2.fromOffset(0, 17),
			Size = UDim2.new(0.5, 0, 0, 13),
			Text = tostring(cfg.Subtitle),
			TextSize = 9,
			Font = F.Medium,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
		}, top)
	end

	local rangeBar = create("Frame", {
		Name = "RangeBar",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.55, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, top)
	Util.hlist(rangeBar, 2, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local area = Charts.AreaLine(card, UDim2.new(1, 0, 1, -86), UDim2.fromOffset(0, 40))

	-- Bottom row: Value + delta left, 1–2 pill CTA buttons right
	local bot = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)

	local valLbl = label({
		Size = UDim2.fromOffset(92, 30),
		Text = tostring(cfg.Value or "0"),
		TextSize = 18,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
	}, bot)

	local deltaLbl = label({
		Position = UDim2.fromOffset(94, 0),
		Size = UDim2.fromOffset(66, 30),
		Text = tostring(cfg.Delta or ""),
		TextSize = 9,
		Font = F.Medium,
		TextColor3 = (cfg.Up == false) and C.red or C.green,
		ZIndex = 5,
	}, bot)

	local ctaBar = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(128, 28),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, bot)
	Util.hlist(ctaBar, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local function addCta(order, def, primary)
		if not def then
			return
		end
		local labelText = type(def) == "string" and def or (def.Name or "Action")
		local cb = type(def) == "table" and def.Callback or nil
		local bw = math.clamp(#labelText * 6.5 + 24, 48, 72)
		local b = create("TextButton", {
			Name = "CTA_" .. order,
			LayoutOrder = order,
			Size = UDim2.fromOffset(bw, 26),
			BackgroundColor3 = primary and C.pureWhite or C.cardGlass,
			AutoButtonColor = false,
			Text = labelText,
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = primary and C.pureWhite or C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, ctaBar)
		corner(b, R.Pill)
		if primary then
			create("UIGradient", {
				Rotation = 120,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, C.accentLight),
					ColorSequenceKeypoint.new(0.5, C.accent),
					ColorSequenceKeypoint.new(1, C.accentDeep),
				}),
			}, b)
		else
			stroke(b, C.borderFocus, 1, 0.35)
		end
		b.MouseEnter:Connect(function()
			if not primary then
				tween(b, T.Fast, { BackgroundColor3 = C.selected })
			end
		end)
		b.MouseLeave:Connect(function()
			if not primary then
				tween(b, T.Fast, { BackgroundColor3 = C.cardGlass })
			end
		end)
		b.MouseButton1Click:Connect(function()
			if type(cb) == "function" then
				task.spawn(cb)
			end
		end)
	end

	addCta(1, cfg.PrimaryAction, true)
	addCta(2, cfg.SecondaryAction, false)

	local pillBtns = {}
	local function applyRange(idx)
		activeRangeIdx = idx
		for i, pb in pillBtns do
			local on = i == idx
			pb.BackgroundTransparency = on and 0 or 1
			pb.TextColor3 = on and C.pureWhite or C.muted
			pb.Font = on and F.Bold or F.Medium
		end
		local r = ranges[idx]
		if r then
			if r.Values then
				area:SetValues(r.Values, r.Color or cfg.Color)
			end
			if r.Value ~= nil then
				valLbl.Text = tostring(r.Value)
			end
			if r.Delta ~= nil then
				local arrow = (r.Up == false) and "▼ " or "▲ "
				deltaLbl.Text = arrow .. tostring(r.Delta)
				deltaLbl.TextColor3 = (r.Up == false) and C.red or C.green
			end
		end
	end

	for i, r in ranges do
		local pb = create("TextButton", {
			Name = "R_" .. tostring(r.Label or i),
			LayoutOrder = i,
			Size = UDim2.fromOffset(25, 20),
			BackgroundColor3 = C.cardGlass,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = tostring(r.Label or i),
			TextSize = 9,
			Font = F.Medium,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, rangeBar)
		corner(pb, 6)
		pillBtns[i] = pb
		pb.MouseButton1Click:Connect(function()
			Util.pop(pb, 1.12)
			applyRange(i)
			if type(cfg.OnRangeChange) == "function" then
				task.spawn(cfg.OnRangeChange, r, i)
			end
		end)
	end

	if #ranges > 0 then
		applyRange(activeRangeIdx)
	else
		area:SetValues(cfg.Values, cfg.Color)
		if cfg.Delta then
			deltaLbl.Text = ((cfg.Up == false) and "▼ " or "▲ ") .. tostring(cfg.Delta)
		end
	end

	local api = { Instance = card, Chart = area }
	function api:SelectRange(idx)
		if ranges[idx] then
			applyRange(idx)
		end
	end
	function api:SetValue(v, d, isUp)
		valLbl.Text = tostring(v or "")
		if d ~= nil then
			deltaLbl.Text = ((isUp == false) and "▼ " or "▲ ") .. tostring(d)
			deltaLbl.TextColor3 = (isUp == false) and C.red or C.green
		end
	end
	function api:SetValues(vals, col)
		area:SetValues(vals, col)
	end
	return api
end

-- E. Segmented Glowing Purple Donut Card with pagination dots (Image 2 May, 2023 / Expenses)
function Widgets.SegmentedDonutCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "SegmentedDonutCard", cfg.Height or 224, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 14, 14, 12, 14)

	local captionLbl = label({
		Size = UDim2.new(1, 0, 0, 16),
		Text = tostring(cfg.Caption or ""),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, card)

	local donut = Charts.SegmentedDonut(card, cfg.Diameter or 126, cfg.Thickness or 10, UDim2.new(0.5, 0, 0.5, 2), C.card)

	local pages = cfg.Pages or {
		{
			Caption = cfg.Caption or "Overview",
			Subtitle = cfg.Subtitle or "Total",
			Value = cfg.Value or "$0.00",
			Segments = cfg.Segments,
		},
	}
	local activePage = math.clamp(cfg.DefaultPage or 1, 1, math.max(1, #pages))

	local dotsHolder = create("Frame", {
		Name = "Dots",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundTransparency = 1,
		Visible = #pages > 1,
		ZIndex = 5,
	}, card)
	Util.hlist(dotsHolder, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Center)

	local dotBtns = {}
	local function setPage(idx)
		activePage = math.clamp(idx, 1, math.max(1, #pages))
		local p = pages[activePage]
		if p then
			captionLbl.Text = tostring(p.Caption or "")
			donut:SetData(p.Subtitle or "", p.Value or "", p.Segments)
		end
		for i, d in dotBtns do
			local on = i == activePage
			d.BackgroundColor3 = on and C.accentLight or C.selected
			d.Size = on and UDim2.fromOffset(7, 7) or UDim2.fromOffset(5, 5)
		end
	end

	local function buildDots()
		Util.clearChildren(dotsHolder, true)
		table.clear(dotBtns)
		dotsHolder.Visible = #pages > 1
		for i = 1, #pages do
			local d = create("TextButton", {
				Name = "Dot_" .. i,
				LayoutOrder = i,
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = C.selected,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 6,
			}, dotsHolder)
			corner(d, R.Pill)
			dotBtns[i] = d
			d.MouseButton1Click:Connect(function()
				setPage(i)
				if type(cfg.OnPageChange) == "function" then
					task.spawn(cfg.OnPageChange, pages[i], i)
				end
			end)
		end
	end

	buildDots()
	setPage(activePage)

	local api = { Instance = card, Chart = donut }
	function api:SetPage(idx)
		setPage(idx)
	end
	function api:SetPages(newPages, startIdx)
		pages = newPages or {}
		buildDots()
		setPage(startIdx or 1)
	end
	return api
end

-- F. Spotlight Card Carousel (Image 2 Credit cards showcase — general-purpose pass/plan/profile carousel)
function Widgets.SpotlightCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "SpotlightCard", cfg.Height or 292, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 14, 16, 12, 16)

	local hdr = create("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)

	local prevBtn = create("TextButton", {
		Name = "Prev",
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 5,
	}, hdr)
	Icons.create(prevBtn, "chevleft", 11, C.secondary)

	label({
		Size = UDim2.fromScale(1, 1),
		Text = tostring(cfg.Title or "Featured Cards"),
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
	}, hdr)

	local nextBtn = create("TextButton", {
		Name = "Next",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 5,
	}, hdr)
	Icons.create(nextBtn, "chevright", 11, C.secondary)

	local stage = create("Frame", {
		Name = "Stage",
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 1, -92),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
	}, card)

	local items = cfg.Cards or {
		{ Label = "Balance", Value = "$2,877", Code = "5467 8755 1237 5686", MetaLeft = "03/28", MetaRight = "PRO" },
	}
	local activeIdx = math.clamp(cfg.DefaultIndex or 1, 1, math.max(1, #items))
	local masked = false

	local function drawCardTile(parent, item, isCenter, pos, size, onClick)
		local btn = create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = pos,
			Size = size,
			BackgroundColor3 = isCenter and C.pureWhite or Color3.fromHex("#141414"),
			BackgroundTransparency = isCenter and 0 or 0.12,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = isCenter and 6 or 4,
		}, parent)
		corner(btn, isCenter and 16 or 13)
		stroke(btn, isCenter and C.accentLight or C.border, 1, isCenter and 0.45 or 0.25)

		if isCenter then
			local c1 = item.ColorStart or Color3.fromHex("#25104E")
			local c2 = item.ColorMid or C.accent
			local c3 = item.ColorEnd or C.accentLight
			create("UIGradient", {
				Rotation = 130,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, c1),
					ColorSequenceKeypoint.new(0.52, c2),
					ColorSequenceKeypoint.new(1, c3),
				}),
			}, btn)

			-- Soft diagonal fiber sheen strips
			for s = 1, 3 do
				local band = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.55, (s - 2) * 14, 0.46, (s - 2) * 10),
					Size = UDim2.new(1.5, 0, 0, 14 - s * 2),
					Rotation = 26 + s * 4,
					BackgroundColor3 = C.pureWhite,
					BackgroundTransparency = 0.87 + s * 0.02,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, btn)
				corner(band, 99)
			end
		end

		-- Top emblems: diamond dots left + twin overlapping circles right
		local dotMark = create("Frame", {
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, btn)
		for _, off in { { 4, 0 }, { 0, 4 }, { 8, 4 }, { 4, 8 } } do
			local d = create("Frame", {
				Position = UDim2.fromOffset(off[1], off[2]),
				Size = UDim2.fromOffset(3, 3),
				BackgroundColor3 = isCenter and C.pureWhite or C.secondary,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, dotMark)
			corner(d, 99)
		end

		local cA = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -20, 0, 12),
			Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = isCenter and 0.15 or 0.55,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, btn)
		corner(cA, 99)
		local cB = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 12),
			Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = isCenter and 0.45 or 0.78,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, btn)
		corner(cB, 99)

		-- Balance / Value
		label({
			Position = UDim2.fromOffset(12, isCenter and 68 or 58),
			Size = UDim2.new(1, -24, 0, 12),
			Text = tostring(item.Label or "Balance"),
			TextSize = 8,
			Font = F.Regular,
			TextColor3 = isCenter and Color3.fromHex("#E8DDFB") or C.muted,
			ZIndex = 7,
		}, btn)
		label({
			Position = UDim2.fromOffset(12, isCenter and 80 or 70),
			Size = UDim2.new(1, -24, 0, 22),
			Text = masked and "••••••" or tostring(item.Value or ""),
			TextSize = isCenter and 16 or 12,
			Font = F.Bold,
			TextColor3 = isCenter and C.pureWhite or C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
		}, btn)

		-- Frosted bottom glass strip
		local glass = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, isCenter and 56 or 44),
			BackgroundColor3 = C.pureWhite,
			BackgroundTransparency = isCenter and 0.84 or 0.96,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, btn)
		padding(glass, 8, 12, 8, 12)

		label({
			Size = UDim2.new(1, 0, 0, 10),
			Text = tostring(item.CodeLabel or "ID Number"),
			TextSize = 7,
			Font = F.Regular,
			TextColor3 = isCenter and Color3.fromHex("#E6DAFC") or C.muted,
			ZIndex = 8,
		}, glass)

		local rawCode = tostring(item.Code or "")
		local shownCode = masked and ("•••• •••• " .. string.sub(rawCode, -4)) or rawCode
		label({
			Position = UDim2.fromOffset(0, 12),
			Size = UDim2.new(1, 0, 0, 13),
			Text = shownCode,
			TextSize = 8,
			Font = F.Mono,
			TextColor3 = isCenter and C.pureWhite or C.secondary,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 8,
		}, glass)

		if isCenter then
			label({
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(0.55, 0, 0, 12),
				Text = tostring(item.MetaLeft or ""),
				TextSize = 8,
				Font = F.Medium,
				TextColor3 = Color3.fromHex("#F0E9FF"),
				ZIndex = 8,
			}, glass)
			label({
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.fromScale(1, 1),
				Size = UDim2.new(0.45, 0, 0, 12),
				Text = tostring(item.MetaRight or ""),
				TextSize = 8,
				Font = F.Bold,
				TextColor3 = C.pureWhite,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 8,
			}, glass)
		end

		if onClick then
			btn.MouseButton1Click:Connect(onClick)
		end
	end

	local function renderStage()
		Util.clearChildren(stage, false)
		local n = #items
		if n == 0 then
			return
		end
		activeIdx = ((activeIdx - 1) % n) + 1
		if n >= 2 then
			local prevIdx = ((activeIdx - 2) % n) + 1
			local nextIdx = (activeIdx % n) + 1
			drawCardTile(stage, items[prevIdx], false, UDim2.new(0.5, -134, 0.5, 2), UDim2.fromOffset(112, 142), function()
				activeIdx = prevIdx
				renderStage()
			end)
			if n >= 3 then
				drawCardTile(stage, items[nextIdx], false, UDim2.new(0.5, 134, 0.5, 2), UDim2.fromOffset(112, 142), function()
					activeIdx = nextIdx
					renderStage()
				end)
			end
		end
		drawCardTile(stage, items[activeIdx], true, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(146, 168))
	end

	prevBtn.MouseButton1Click:Connect(function()
		activeIdx -= 1
		renderStage()
	end)
	nextBtn.MouseButton1Click:Connect(function()
		activeIdx += 1
		renderStage()
	end)

	renderStage()

	local actions = cfg.Actions or {
		{ Name = "Hide", Icon = "eyeoff", Primary = true },
		{ Name = "Freeze", Icon = "freeze" },
		{ Name = "Settings", Icon = "settings" },
	}
	makeCircleActionRow(card, actions, 0, true)

	local api = { Instance = card }
	function api:SelectIndex(idx)
		activeIdx = idx or 1
		renderStage()
	end
	function api:SetMasked(isMasked)
		masked = isMasked == true
		renderStage()
	end
	function api:ToggleMasked()
		masked = not masked
		renderStage()
		return masked
	end
	function api:SetCards(list)
		items = list or {}
		renderStage()
	end
	return api
end

-- G. Tile Deck Card (Image 2 Home / Transactions — big hero metric + 2-row colored tile grid + circular action buttons)
function Widgets.TileDeckCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "TileDeckCard", cfg.Height or 292, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(card, 16, 18, 12, 18)

	local hdr = create("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)
	label({
		Size = UDim2.new(1, -34, 1, 0),
		Text = tostring(cfg.Title or "Overview"),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 4,
	}, hdr)

	if cfg.BadgeText then
		local av = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = C.accentPillBg,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, hdr)
		corner(av, R.Pill)
		stroke(av, C.accentLight, 1, 0.45)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(cfg.BadgeText),
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = C.accentLight,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
		}, av)
	end

	label({
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 14),
		Text = tostring(cfg.Caption or "Main Account"),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		ZIndex = 4,
	}, card)

	local valLbl = label({
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, 0, 0, 30),
		Text = tostring(cfg.Value or "0"),
		TextSize = 24,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 4,
	}, card)

	local subHdr = create("Frame", {
		Position = UDim2.fromOffset(0, 84),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, card)
	label({
		Size = UDim2.new(0.7, 0, 1, 0),
		Text = tostring(cfg.SectionTitle or "Recent Activity"),
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		ZIndex = 4,
	}, subHdr)
	if cfg.ViewAllLabel or cfg.OnViewAll then
		local va = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(64, 18),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = tostring(cfg.ViewAllLabel or "View all"),
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.secondary,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 5,
		}, subHdr)
		va.MouseEnter:Connect(function()
			tween(va, T.Fast, { TextColor3 = C.text })
		end)
		va.MouseLeave:Connect(function()
			tween(va, T.Fast, { TextColor3 = C.secondary })
		end)
		va.MouseButton1Click:Connect(function()
			if type(cfg.OnViewAll) == "function" then
				task.spawn(cfg.OnViewAll)
			end
		end)
	end

	local scroller = create("ScrollingFrame", {
		Name = "TileScroller",
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 0, 102),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ZIndex = 4,
	}, card)
	Util.hlist(scroller, 8, Enum.VerticalAlignment.Top)

	local function renderItems(list)
		Util.clearChildren(scroller, true)
		list = list or {}
		local cols = math.ceil(#list / 2)
		for c = 1, cols do
			local pair = create("Frame", {
				Name = "Pair_" .. c,
				LayoutOrder = c,
				Size = UDim2.fromOffset(156, 100),
				BackgroundTransparency = 1,
				ZIndex = 4,
			}, scroller)
			Util.list(pair, 8)
			for r = 1, 2 do
				local idx = (c - 1) * 2 + r
				local it = list[idx]
				if it then
					local fg, bg = resolveTone(it.Tone)
					local tile = create("TextButton", {
						Name = "Tile_" .. idx,
						LayoutOrder = r,
						Size = UDim2.new(1, 0, 0, 46),
						BackgroundColor3 = C.cardSecondary,
						AutoButtonColor = false,
						Text = "",
						BorderSizePixel = 0,
						ZIndex = 5,
					}, pair)
					corner(tile, 12)
					local st = stroke(tile, C.border, 1)

					local icBox = create("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 8, 0.5, 0),
						Size = UDim2.fromOffset(30, 30),
						BackgroundColor3 = it.BadgeBg or bg,
						BorderSizePixel = 0,
						ZIndex = 6,
					}, tile)
					corner(icBox, 8)
					if it.Monogram then
						label({
							Size = UDim2.fromScale(1, 1),
							Text = tostring(it.Monogram),
							TextSize = 13,
							Font = F.Bold,
							TextColor3 = it.BadgeFg or fg,
							TextXAlignment = Enum.TextXAlignment.Center,
							ZIndex = 7,
						}, icBox)
					else
						Icons.create(icBox, it.Icon or "star", 14, it.BadgeFg or fg, UDim2.fromScale(0.5, 0.5), 7)
					end

					label({
						Position = UDim2.fromOffset(45, 9),
						Size = UDim2.new(1, -52, 0, 14),
						Text = tostring(it.Title or ""),
						TextSize = 10,
						Font = F.Medium,
						TextColor3 = C.text,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 6,
					}, tile)
					label({
						Position = UDim2.fromOffset(45, 24),
						Size = UDim2.new(1, -52, 0, 13),
						Text = tostring(it.Subtitle or ""),
						TextSize = 9,
						Font = F.Regular,
						TextColor3 = it.Positive and C.green or C.secondary,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 6,
					}, tile)

					tile.MouseEnter:Connect(function()
						tween(tile, T.Fast, { BackgroundColor3 = C.cardHover })
						tween(st, T.Fast, { Color = C.borderFocus })
					end)
					tile.MouseLeave:Connect(function()
						tween(tile, T.Fast, { BackgroundColor3 = C.cardSecondary })
						tween(st, T.Fast, { Color = C.border })
					end)
					tile.MouseButton1Click:Connect(function()
						Util.pop(tile, 0.96)
						if type(it.Callback) == "function" then
							task.spawn(it.Callback, it)
						end
					end)
				end
			end
		end
	end

	renderItems(cfg.Items)

	if type(cfg.Actions) == "table" and #cfg.Actions > 0 then
		makeCircleActionRow(card, cfg.Actions, 0, false)
	end

	local api = { Instance = card }
	function api:SetItems(list)
		renderItems(list)
	end
	function api:SetValue(v)
		valLbl.Text = tostring(v or "")
	end
	return api
end

-- H. Sleek Compact Banner Card (Image 1 bottom Chartly / Revenue Rate bar)
function Widgets.BannerCard(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local card = mountCardRoot(tab, "BannerCard", cfg.Height or 66, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	if cfg.Shimmer then
		Util.shimmer(card, tab and tab.maid, C.pureWhite, 0.94, cfg.ShimmerInterval or 4.5)
	end
	padding(card, 12, 18, 12, 18)

	local tile = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = Color3.fromHex("#1D1D1D"),
		BorderSizePixel = 0,
		ZIndex = 4,
	}, card)
	corner(tile, 11)
	stroke(tile, C.borderFocus, 1, 0.35)

	if cfg.Icon then
		Icons.create(tile, cfg.Icon, 17, C.pureWhite, UDim2.fromScale(0.5, 0.5), 5)
	else
		-- Luminous pearl/violet gradient orb matching Image 1's bottom Chartly icon
		local orb = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, tile)
		corner(orb, R.Pill)
		create("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C.pureWhite),
				ColorSequenceKeypoint.new(0.65, Color3.fromHex("#E8E4F0")),
				ColorSequenceKeypoint.new(1, C.accentLight),
			}),
		}, orb)
	end

	local bCaptionLbl = label({
		Position = UDim2.fromOffset(50, 5),
		Size = UDim2.new(0.40, -50, 0, 14),
		Text = tostring(cfg.Caption or ""),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, card)
	local bTitleLbl = label({
		Position = UDim2.fromOffset(50, 20),
		Size = UDim2.new(0.40, -50, 0, 18),
		Text = tostring(cfg.Title or "Summary"),
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, card)

	if type(cfg.Badges) == "table" and #cfg.Badges > 0 then
		local mid = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.54, 0.5),
			Size = UDim2.new(0.36, 0, 0, 26),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, card)
		Util.hlist(mid, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Center)
		for idx, b in cfg.Badges do
			makeStatusPill(mid, b.Text or "", b.Tone or "violet", {
				LayoutOrder = idx,
				Size = UDim2.fromOffset(math.max(76, #(b.Text or "") * 6.2 + 28), 24),
			})
		end
	end

	local actionLbl
	if cfg.ActionLabel then
		local bw = math.clamp(#cfg.ActionLabel * 6.5 + 28, 108, 178)
		local btn = create("TextButton", {
			Name = "ActionPill",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(bw, 32),
			BackgroundColor3 = C.cardGlass,
			AutoButtonColor = false,
			Text = cfg.ActionLabel,
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextXAlignment = Enum.TextXAlignment.Center,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, card)
		corner(btn, 10)
		local st = stroke(btn, C.borderFocus, 1, 0.35)
		actionLbl = btn
		btn.MouseEnter:Connect(function()
			tween(btn, T.Fast, { BackgroundColor3 = C.selected, TextColor3 = C.pureWhite })
			tween(st, T.Fast, { Transparency = 0.1 })
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, T.Fast, { BackgroundColor3 = C.cardGlass, TextColor3 = C.textSoft })
			tween(st, T.Fast, { Transparency = 0.35 })
		end)
		btn.MouseButton1Click:Connect(function()
			if type(cfg.OnAction) == "function" then
				task.spawn(cfg.OnAction, btn)
			end
		end)
	end

	local api = { Instance = card, TitleLabel = bTitleLbl, CaptionLabel = bCaptionLbl }
	function api:SetTitle(txt)
		bTitleLbl.Text = tostring(txt or "")
	end
	function api:SetCaption(txt)
		bCaptionLbl.Text = tostring(txt or "")
	end
	function api:SetActionLabel(txt)
		if actionLbl then
			actionLbl.Text = tostring(txt or "")
		end
	end
	return api
end

-- I. Flexible horizontal BentoRow helper — compose any mix of cards side by side
function Widgets.BentoRow(tab, cfg)
	cfg = cfg or {}
	local height = cfg.Height or 260
	local gap = cfg.Gap or 12
	local cols = cfg.Columns or {}
	local count = #cols
	if count == 0 then
		return {}
	end
	tab.sectionCounter += 1

	local row = create("Frame", {
		Name = cfg.Name or "BentoRow",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, tab.Scroller)

	local totalW = 0
	for _, c in cols do
		totalW += (c.Weight or 1)
	end
	if totalW <= 0 then
		totalW = count
	end

	local function wrapSlot(frame)
		local slot = { Frame = frame }
		function slot:AddHeroMetricCard(c)
			return Widgets.HeroMetricCard(tab, c, frame, { Name = "HeroMetricCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddTabbedTable(c)
			return Widgets.TabbedTable(tab, c, frame, { Name = "TabbedTable", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddCashflowCard(c)
			return Widgets.CashflowCard(tab, c, frame, { Name = "CashflowCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddAreaChartCard(c)
			return Widgets.AreaChartCard(tab, c, frame, { Name = "AreaChartCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddSegmentedDonutCard(c)
			return Widgets.SegmentedDonutCard(tab, c, frame, { Name = "SegmentedDonutCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddSpotlightCard(c)
			return Widgets.SpotlightCard(tab, c, frame, { Name = "SpotlightCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddTileDeckCard(c)
			return Widgets.TileDeckCard(tab, c, frame, { Name = "TileDeckCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddBannerCard(c)
			return Widgets.BannerCard(tab, c, frame, { Name = "BannerCard", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddTable(c)
			return Widgets.Table(tab, c, frame, { Name = "DataTable", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddQuickActions(c)
			return Widgets.QuickActions(tab, c, frame, { Name = "QuickActions", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddMiniChart(c)
			return Widgets.buildMiniChartCard(frame, c, { Name = "MiniChart", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddCardGrid(c)
			return Widgets.CardGrid(tab, c, frame, { Name = "CardGrid", Size = UDim2.fromScale(1, 1) })
		end
		function slot:AddSection(c)
			return tab:AddSection(c, frame, {
				Name = "Section",
				Size = UDim2.fromScale(1, 1),
				AutomaticSize = Enum.AutomaticSize.None,
			})
		end
		return slot
	end

	local totalGap = gap * (count - 1)
	local accScale = 0
	local handles = {}
	for i, colDef in cols do
		local wScale = (colDef.Weight or 1) / totalW
		local leftGapPx = (i - 1) * gap - accScale * totalGap
		local widthPx = -wScale * totalGap
		local holder = create("Frame", {
			Name = "Col_" .. i,
			Position = UDim2.new(accScale, math.floor(leftGapPx + 0.5), 0, 0),
			Size = UDim2.new(wScale, math.floor(widthPx + 0.5), 1, 0),
			BackgroundTransparency = 1,
		}, row)
		accScale += wScale

		local slot = wrapSlot(holder)
		if type(colDef.Build) == "function" then
			handles[i] = colDef.Build(slot, holder)
		else
			handles[i] = slot
		end
	end

	return handles, row
end

-- ============================================================================
-- EXISTING BACKWARDS-COMPATIBLE WIDGETS (upgraded to obsidian glass card style)
-- ============================================================================

-- 1. Top KPI Stat Row (unified 3-compartment bar + optional donut card, OR standalone cards)
-- Supports Chart = "blue" | "green" | "segments" | "donut" | nil
function Widgets.StatRow(tab, cards, height)
	cards = cards or {}
	local count = #cards
	if count == 0 then
		return {}
	end
	height = height or 172
	tab.sectionCounter += 1

	local row = create("Frame", {
		Name = "StatRow",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, tab.Scroller)

	local gap = 12
	local handles = {}
	local donutIdx = nil
	for i, cfg in cards do
		if cfg.Chart == "donut" then
			donutIdx = i
		end
	end

	local hasUnified = count >= 3 and donutIdx == count
	local leftCount = hasUnified and (count - 1) or count
	local leftContainer
	if hasUnified then
		leftContainer = Util.card(row, {
			Name = "UnifiedMetrics",
			Size = UDim2.new(0.71, -6, 1, 0),
		}, R.Card, C.border, "subtle")
	end

	for i, cfg in cards do
		local cell, cellOuter
		local isDonut = cfg.Chart == "donut"
		if hasUnified and not isDonut then
			local share = 1 / leftCount
			cell = create("Frame", {
				Name = "Stat_" .. i,
				Position = UDim2.fromScale((i - 1) * share, 0),
				Size = UDim2.fromScale(share, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, leftContainer)
			cellOuter = cell
			if i > 1 then
				create("Frame", {
					Name = "Sep",
					Position = UDim2.new(0, 0, 0, 18),
					Size = UDim2.new(0, 1, 1, -36),
					BackgroundColor3 = C.borderSubtle,
					BorderSizePixel = 0,
					ZIndex = 2,
				}, cell)
			end
		elseif hasUnified and isDonut then
			cellOuter = Util.card(row, {
				Name = "Stat_" .. i,
				Position = UDim2.new(0.71, 6, 0, 0),
				Size = UDim2.new(0.29, -6, 1, 0),
			}, R.Card, C.border, cfg.Glow or "subtle")
			cell = create("Frame", {
				Name = "Inner",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, cellOuter)
		else
			local share = 1 / count
			cellOuter = Util.card(row, {
				Name = "Stat_" .. i,
				Position = UDim2.new((i - 1) * share, i > 1 and (gap * 0.5) or 0, 0, 0),
				Size = UDim2.new(share, -(gap * (count - 1) / count), 1, 0),
			}, R.Card, C.border, cfg.Glow or "subtle")
			cell = create("Frame", {
				Name = "Inner",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, cellOuter)
		end

		padding(cell, 16, 16, 16, 16)

		local hdr = create("Frame", {
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, cell)
		makeHeaderIcon(hdr, cfg.Icon or "analytics", cfg.IconColor or C.textSoft)
		local titleLbl = label({
			Position = UDim2.fromOffset(32, 0),
			Size = UDim2.new(1, -32, 1, 0),
			Text = cfg.Title or "Metric",
			TextSize = 12,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, hdr)

		local handle = { Instance = cellOuter, TitleLabel = titleLbl }

		if isDonut then
			local donut = Charts.Donut(cell, 74, 10, UDim2.fromOffset(0, 31))
			local segs = cfg.Segments or {
				{ ratio = 55, color = C.accentLight },
				{ ratio = 30, color = C.accent },
				{ ratio = 15, color = C.green },
			}
			donut:SetData(tostring(cfg.Value or "0%"), segs)
			handle.Chart = donut

			if type(cfg.Legend) == "table" then
				local leg = create("Frame", {
					Position = UDim2.fromOffset(86, 37),
					Size = UDim2.new(1, -86, 0, 64),
					BackgroundTransparency = 1,
					ZIndex = 3,
				}, cell)
				Util.list(leg, 8)
				for idx, item in cfg.Legend do
					local lrow = create("Frame", {
						LayoutOrder = idx,
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundTransparency = 1,
					}, leg)
					local dot = create("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromScale(0, 0.5),
						Size = UDim2.fromOffset(6, 6),
						BackgroundColor3 = item.Color or resolveTone(item.Tone),
						BorderSizePixel = 0,
					}, lrow)
					corner(dot, R.Pill)
					label({
						Position = UDim2.fromOffset(12, 0),
						Size = UDim2.new(1, -12, 1, 0),
						Text = tostring(item.Text or ""),
						TextSize = 10,
						Font = F.Regular,
						TextColor3 = C.textSoft,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}, lrow)
				end
			end

			if cfg.BannerTitle or cfg.Subtitle then
				local banner = create("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundColor3 = C.cardSecondary,
					BorderSizePixel = 0,
					ZIndex = 3,
				}, cell)
				corner(banner, 8)
				stroke(banner, C.borderSubtle, 1)
				local bDot = create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 8, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					BackgroundColor3 = C.greenPillBg,
					BorderSizePixel = 0,
				}, banner)
				corner(bDot, R.Pill)
				Icons.create(bDot, "check", 7, C.green)
				local bLbl = label({
					Position = UDim2.fromOffset(26, 0),
					Size = UDim2.new(1, -32, 1, 0),
					Text = cfg.BannerTitle or cfg.Subtitle or "",
					TextSize = 10,
					Font = F.Medium,
					TextColor3 = C.textSoft,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, banner)
				function handle:SetSubtitle(txt)
					bLbl.Text = tostring(txt or "")
				end
			end

			function handle:SetData(centerText, newSegs)
				donut:SetData(tostring(centerText or ""), newSegs or segs)
			end
			function handle:SetValue(val)
				donut:SetData(tostring(val or ""), segs)
			end
		elseif cfg.Chart == "segments" then
			if cfg.Value then
				label({
					Position = UDim2.fromOffset(0, 36),
					Size = UDim2.new(1, 0, 0, 26),
					RichText = true,
					Text = cfg.Suffix
							and string.format('%s<font color="#7A7A7A" size="12"> %s</font>', Util.escape(cfg.Value), Util.escape(cfg.Suffix))
						or Util.escape(cfg.Value),
					TextSize = 20,
					Font = F.Bold,
					TextColor3 = C.text,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, cell)
			end
			local metrics = cfg.Metrics or {}
			local mRow = create("Frame", {
				Position = UDim2.new(0, 0, 1, -66),
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundTransparency = 1,
				ZIndex = 3,
			}, cell)
			local mCount = math.max(1, #metrics)
			local mLabels = {}
			for mi, m in metrics do
				local col = create("Frame", {
					Position = UDim2.fromScale((mi - 1) / mCount, 0),
					Size = UDim2.fromScale(1 / mCount, 1),
					BackgroundTransparency = 1,
				}, mRow)
				label({
					Size = UDim2.new(1, -4, 0, 13),
					Text = string.upper(tostring(m.Label or "")),
					TextSize = 8,
					Font = F.Medium,
					TextColor3 = C.secondary,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, col)
				local vl = label({
					Position = UDim2.fromOffset(0, 14),
					Size = UDim2.new(1, -6, 0, 20),
					RichText = true,
					Text = m.Unit and string.format('%s<font color="#8A8A8A" size="8"> %s</font>', Util.escape(m.Value), Util.escape(m.Unit))
						or Util.escape(m.Value or ""),
					TextSize = 11,
					Font = F.Bold,
					TextColor3 = C.text,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, col)
				mLabels[mi] = vl
			end
			local segBar = Charts.SegmentedBar(cell, UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 1, -18))
			if cfg.Weights then
				segBar:SetWeights(cfg.Weights)
			end
			handle.Chart = segBar
			function handle:SetWeights(w)
				segBar:SetWeights(w)
			end
			function handle:SetMetric(index, value, unit)
				local lbl = mLabels[index]
				if lbl then
					lbl.Text = unit and string.format('%s<font color="#8A8A8A" size="8"> %s</font>', Util.escape(value), Util.escape(unit))
						or Util.escape(value)
				end
			end
		else
			local topY = 44
			if cfg.Caption then
				local cap = label({
					Position = UDim2.fromOffset(0, 36),
					Size = UDim2.new(1, 0, 0, 14),
					Text = tostring(cfg.Caption),
					TextSize = 10,
					Font = F.Regular,
					TextColor3 = C.secondary,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, cell)
				handle.CaptionLabel = cap
				topY = 54
			end

			local function formatVal(v, suf)
				if suf and suf ~= "" then
					return string.format('%s<font color="#6E6E6E" size="14">%s</font>', Util.escape(v), Util.escape(suf))
				end
				return Util.escape(v or "")
			end

			local valLbl = label({
				Position = UDim2.fromOffset(0, topY),
				Size = UDim2.new(1, 0, 0, 32),
				RichText = true,
				Text = formatVal(cfg.Value or "0", cfg.Suffix),
				TextSize = 26,
				Font = F.Bold,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 3,
			}, cell)
			handle.ValueLabel = valLbl

			local subLbl = label({
				Position = UDim2.fromOffset(0, topY + 32),
				Size = UDim2.new(1, 0, 0, 15),
				Text = cfg.Subtitle or "",
				TextSize = 10,
				Font = F.Regular,
				TextColor3 = C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Visible = cfg.Subtitle ~= nil and cfg.Subtitle ~= "",
				ZIndex = 3,
			}, cell)
			handle.SubtitleLabel = subLbl

			if cfg.Chart == "blue" or cfg.Chart == "accent" or cfg.Chart == "violet" then
				local bar = Charts.BlueBar(cell, UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 1, -20))
				bar:SetRatio(cfg.Ratio or 0.65, false)
				handle.Chart = bar
				function handle:SetRatio(r, anim)
					bar:SetRatio(r, anim)
				end
			elseif cfg.Chart == "green" then
				if type(cfg.Tiers) == "table" and #cfg.Tiers > 0 then
					local tRow = create("Frame", {
						Position = UDim2.new(0, 0, 1, -38),
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundTransparency = 1,
						ZIndex = 3,
					}, cell)
					local tc = #cfg.Tiers
					for ti, tname in cfg.Tiers do
						label({
							Position = UDim2.fromScale((ti - 1) / tc, 0),
							Size = UDim2.fromScale(1 / tc, 1),
							Text = tostring(tname),
							TextSize = 9,
							Font = F.Regular,
							TextColor3 = ti == (cfg.ActiveTier or tc) and C.textSoft or C.muted,
							TextXAlignment = ti == 1 and Enum.TextXAlignment.Left
								or (ti == tc and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
						}, tRow)
					end
				end
				local bar = Charts.GreenProgress(cell, UDim2.new(1, 0, 0, 22), UDim2.new(0, 0, 1, -22))
				bar:SetRatio(cfg.Ratio or 0.72, false)
				handle.Chart = bar
				function handle:SetRatio(r, anim)
					bar:SetRatio(r, anim)
				end
			end

			function handle:SetValue(v, suf)
				valLbl.Text = formatVal(v, suf ~= nil and suf or cfg.Suffix)
			end
			function handle:SetSubtitle(txt)
				subLbl.Text = tostring(txt or "")
				subLbl.Visible = subLbl.Text ~= ""
			end
		end

		handles[i] = handle
	end

	return handles
end

-- 2. Mini chart card & row
function Widgets.buildMiniChartCard(parent, cfg, props)
	local card = Util.card(parent, props or {}, R.Card, C.border, cfg.Glow or "subtle")
	local body = create("Frame", {
		Name = "Inner",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, card)
	padding(body, 14, 16, 12, 16)

	label({
		Size = UDim2.new(1, -34, 0, 16),
		Text = cfg.Title or "Activity",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.secondary,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, body)

	if cfg.Icon then
		local badge = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Color3.fromHex("#1A1A1A"),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, body)
		corner(badge, 8)
		stroke(badge, Color3.fromHex("#2B2B2B"), 1)
		Icons.create(badge, cfg.Icon, 12, C.textSoft)
	end

	local valLbl = label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, -34, 0, 22),
		Text = tostring(cfg.Value or ""),
		TextSize = 18,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, body)

	local subLbl = label({
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 12),
		Text = tostring(cfg.Subtitle or ""),
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#6E6E6E"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, body)

	-- Faint reference hairline behind mini plot
	create("Frame", {
		Name = "GuideLine",
		Position = UDim2.new(0, 0, 1, -24),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromHex("#1A1A1A"),
		BorderSizePixel = 0,
		ZIndex = 1,
	}, body)

	local chart
	if cfg.Kind == "bars" then
		chart = Charts.SteppedBars(body, UDim2.new(1, 0, 0, 48), UDim2.new(0, 0, 1, -48))
		chart:SetValues(cfg.Values or { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 })
	elseif cfg.Kind == "area" then
		chart = Charts.AreaLine(body, UDim2.new(1, 0, 0, 50), UDim2.new(0, 0, 1, -50))
		chart:SetValues(cfg.Values or { 12, 18, 15, 24, 32, 28, 40, 36, 48, 42, 34, 44 })
	else
		chart = Charts.WaveLines(body, UDim2.new(1, 0, 0, 48), UDim2.new(0, 0, 1, -48))
		chart:SetSeries(cfg.Series or {
			{ freq = 2.0, phase = 0.2, amp = 0.72, color = C.pureWhite, thickness = 1.6, transparency = 0.10 },
			{ freq = 2.0, phase = 0.55, amp = 0.68, color = C.accentLight, thickness = 1.4, transparency = 0.18 },
			{ freq = 1.7, phase = 2.1, amp = 0.56, color = Color3.fromHex("#4A4A4A"), thickness = 1.2, transparency = 0.35 },
		})
	end

	local api = { Instance = card, Chart = chart }
	function api:SetValue(v)
		valLbl.Text = tostring(v or "")
	end
	function api:SetSubtitle(s)
		subLbl.Text = tostring(s or "")
	end
	function api:SetValues(vals)
		if chart.SetValues then
			chart:SetValues(vals)
		end
	end
	function api:SetSeries(ser)
		if chart.SetSeries then
			chart:SetSeries(ser)
		end
	end
	return api
end

function Widgets.ChartRow(tab, cards, height)
	cards = cards or {}
	local count = math.max(1, #cards)
	height = height or 132
	tab.sectionCounter += 1

	local row = create("Frame", {
		Name = "ChartRow",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, tab.Scroller)

	local gap = 12
	local handles = {}
	for i, cfg in cards do
		local share = 1 / count
		handles[i] = Widgets.buildMiniChartCard(row, cfg, {
			Name = "Chart_" .. i,
			Position = UDim2.new((i - 1) * share, i > 1 and (gap * 0.5) or 0, 0, 0),
			Size = UDim2.new(share, -(gap * (count - 1) / count), 1, 0),
		})
	end
	return handles
end

-- 3. Quick Actions 2-column hairline-divided card
function Widgets.QuickActions(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local actions = cfg.Actions or {}
	local rowsCount = math.max(1, math.ceil(#actions / 2))
	local cardHeight = 46 + rowsCount * 38

	local qaCard = mountCardRoot(tab, "QuickActions", cardHeight, parentOverride, propsOverride, R.Card, cfg.Glow, C.border)
	padding(qaCard, 14, 16, 12, 16)
	label({
		Size = UDim2.new(1, 0, 0, 20),
		Text = cfg.Title or "Quick Actions",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
		ZIndex = 3,
	}, qaCard)

	for r = 1, rowsCount - 1 do
		create("Frame", {
			Position = UDim2.fromOffset(0, 26 + r * 38 - 3),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = C.borderSubtle,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, qaCard)
	end
	if #actions >= 2 then
		create("Frame", {
			Position = UDim2.new(0.5, 0, 0, 28),
			Size = UDim2.new(0, 1, 0, rowsCount * 38 - 10),
			BackgroundColor3 = C.borderSubtle,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, qaCard)
	end

	for idx, def in actions do
		local col = (idx - 1) % 2
		local r = math.floor((idx - 1) / 2)
		local qBtn = create("TextButton", {
			Name = "QA_" .. idx,
			Position = UDim2.new(col * 0.5, col == 1 and 8 or 0, 0, 26 + r * 38),
			Size = UDim2.new(0.5, -8, 0, 32),
			BackgroundColor3 = C.cardSecondary,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 4,
		}, qaCard)
		corner(qBtn, 8)

		local ic = Icons.create(qBtn, def.Icon or "plus", 13, C.textSoft, UDim2.new(0, 12, 0.5, 0), 5)
		label({
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, def.Hint and -72 or -32, 1, 0),
			Text = tostring(def.Name or "Action"),
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		}, qBtn)
		if def.Hint then
			label({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 0),
				Size = UDim2.fromOffset(36, 32),
				Text = tostring(def.Hint),
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 5,
			}, qBtn)
		end

		qBtn.MouseEnter:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 0 })
			ic.setColor(C.accentLight, T.Fast)
		end)
		qBtn.MouseLeave:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 1 })
			ic.setColor(C.textSoft, T.Fast)
		end)
		qBtn.MouseButton1Click:Connect(function()
			if type(def.Callback) == "function" then
				task.spawn(def.Callback)
			end
		end)
	end

	return { Instance = qaCard }
end

-- 4. Dark rounded data Table with colored avatar badges & dot-prefixed status pills
function Widgets.Table(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local columns = cfg.Columns or { "Name", "Info", "Status" }
	local rowsData = cfg.Rows or {}

	local card = mountCardRoot(
		tab,
		"DataTable",
		math.max(170, 86 + #rowsData * 46),
		parentOverride,
		propsOverride,
		R.Card,
		cfg.Glow,
		C.border
	)
	padding(card, 16, 18, 12, 18)

	label({
		Size = UDim2.new(1, -28, 0, 20),
		Text = cfg.Title or "Records",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
		ZIndex = 3,
	}, card)

	local colCount = math.max(1, #columns)
	local colWidths = {}
	if colCount == 1 then
		colWidths = { 1 }
	elseif colCount == 2 then
		colWidths = { 0.68, 0.32 }
	elseif colCount == 3 then
		colWidths = { 0.48, 0.28, 0.24 }
	elseif colCount == 4 then
		colWidths = { 0.38, 0.22, 0.20, 0.20 }
	else
		local first = 0.34
		local rem = (1 - first) / (colCount - 1)
		colWidths[1] = first
		for i = 2, colCount do
			colWidths[i] = rem
		end
	end

	local colOffsets = {}
	local acc = 0
	for i = 1, colCount do
		colOffsets[i] = acc
		acc += colWidths[i]
	end

	local hdr = create("Frame", {
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, card)
	for i, colName in columns do
		label({
			Position = UDim2.fromScale(colOffsets[i], 0),
			Size = UDim2.fromScale(colWidths[i], 1),
			Text = tostring(colName),
			TextSize = 10,
			Font = F.Regular,
			TextColor3 = C.muted,
			TextXAlignment = i == colCount and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
		}, hdr)
	end

	local body = create("ScrollingFrame", {
		Name = "Rows",
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 1, -56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.selected,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ZIndex = 3,
	}, card)
	Util.list(body, 0)

	local api = { Instance = card, Body = body }

	function api:SetRows(listRows)
		rowsData = listRows or {}
		Util.clearChildren(body, true)
		for idx, rowItem in rowsData do
			local rBtn = create("TextButton", {
				Name = "Row_" .. idx,
				LayoutOrder = idx,
				Size = UDim2.new(1, 0, 0, 46),
				BackgroundColor3 = C.hover,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, body)
			corner(rBtn, 10)

			if idx < #rowsData then
				create("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = C.borderSubtle,
					BorderSizePixel = 0,
				}, rBtn)
			end

			local toneFg, toneBg = resolveTone(rowItem.Tone or rowItem.StatusTone)
			local badgeText = rowItem.Badge or string.upper(string.sub(tostring(rowItem.Title or "?"), 1, 2))
			local avatar = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 4, 0.5, 0),
				Size = UDim2.fromOffset(28, 28),
				BackgroundColor3 = toneBg,
				BorderSizePixel = 0,
			}, rBtn)
			corner(avatar, R.Pill)
			stroke(avatar, toneFg, 1, 0.55)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = badgeText,
				TextSize = 10,
				Font = F.Bold,
				TextColor3 = toneFg,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, avatar)

			label({
				Position = UDim2.new(0, 40, 0, rowItem.Subtitle and 8 or 15),
				Size = UDim2.new(colWidths[1], -46, 0, 15),
				Text = tostring(rowItem.Title or ""),
				TextSize = 11,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, rBtn)
			if rowItem.Subtitle then
				label({
					Position = UDim2.new(0, 40, 0, 24),
					Size = UDim2.new(colWidths[1], -46, 0, 13),
					Text = tostring(rowItem.Subtitle),
					TextSize = 9,
					Font = F.Regular,
					TextColor3 = C.muted,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, rBtn)
			end

			local values = rowItem.Values or {}
			for ci = 2, colCount - 1 do
				label({
					Position = UDim2.fromScale(colOffsets[ci], 0),
					Size = UDim2.new(colWidths[ci], -6, 1, 0),
					Text = tostring(values[ci - 1] or ""),
					TextSize = 11,
					Font = F.Regular,
					TextColor3 = C.textSoft,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, rBtn)
			end

			if colCount >= 2 and rowItem.Status then
				makeStatusPill(rBtn, rowItem.Status, rowItem.StatusTone or rowItem.Tone, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(colOffsets[colCount] + colWidths[colCount] * 0.5, 0, 0.5, 0),
					Size = UDim2.fromOffset(78, 22),
				})
			end

			rBtn.MouseEnter:Connect(function()
				tween(rBtn, T.Fast, { BackgroundTransparency = 0 })
			end)
			rBtn.MouseLeave:Connect(function()
				tween(rBtn, T.Fast, { BackgroundTransparency = 1 })
			end)
			rBtn.MouseButton1Click:Connect(function()
				if type(rowItem.Callback) == "function" then
					task.spawn(rowItem.Callback, rowItem)
				elseif type(cfg.OnRowClick) == "function" then
					task.spawn(cfg.OnRowClick, rowItem)
				end
			end)
		end
	end

	function api:AddRow(rowItem)
		table.insert(rowsData, rowItem)
		api:SetRows(rowsData)
	end

	api:SetRows(rowsData)
	return api
end

-- 5. Combined 2-column dashboard middle band (Left: 2 mini charts + QuickActions | Right: Table)
function Widgets.DashboardGrid(tab, cfg)
	cfg = cfg or {}
	local height = cfg.Height or 268
	tab.sectionCounter += 1

	local band = create("Frame", {
		Name = "DashboardGrid",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
	}, tab.Scroller)

	local leftW = 0.40
	local chartH = 122
	local gap = 12
	local chartHandles = {}
	local chartsCfg = cfg.Charts or {}
	if #chartsCfg == 1 then
		chartHandles[1] = Widgets.buildMiniChartCard(band, chartsCfg[1], {
			Name = "MiniChart_1",
			Size = UDim2.new(leftW, -6, 0, chartH),
		})
	elseif #chartsCfg >= 2 then
		local leftHolder = create("Frame", {
			Size = UDim2.new(leftW, -6, 0, chartH),
			BackgroundTransparency = 1,
		}, band)
		chartHandles[1] = Widgets.buildMiniChartCard(leftHolder, chartsCfg[1], {
			Name = "MiniChart_1",
			Size = UDim2.new(0.5, -6, 1, 0),
		})
		chartHandles[2] = Widgets.buildMiniChartCard(leftHolder, chartsCfg[2], {
			Name = "MiniChart_2",
			Position = UDim2.new(0.5, 6, 0, 0),
			Size = UDim2.new(0.5, -6, 1, 0),
		})
	end

	local qaHandle = Widgets.QuickActions(tab, cfg.QuickActions or {}, band, {
		Name = "QuickActions",
		Position = UDim2.fromOffset(0, chartH + gap),
		Size = UDim2.new(leftW, -6, 1, -(chartH + gap)),
	})

	local tableHandle = Widgets.Table(tab, cfg.Table or {}, band, {
		Name = "DataTable",
		Position = UDim2.new(leftW, 6, 0, 0),
		Size = UDim2.new(1 - leftW, -6, 1, 0),
	})

	return {
		Instance = band,
		Charts = chartHandles,
		QuickActions = qaHandle,
		Table = tableHandle,
	}
end

-- 6. Bottom wide horizontal Card Strip with prev/next arrows & optional action button
function Widgets.CardStrip(tab, cfg)
	cfg = cfg or {}
	tab.sectionCounter += 1

	local outerPanel = Util.card(tab.Scroller, {
		Name = "CardStrip",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, cfg.Footer and 172 or 150),
	}, R.Card, C.border, cfg.Glow or "subtle")
	local panel = create("Frame", {
		Name = "Inner",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, outerPanel)
	padding(panel, 16, 18, 12, 18)

	local top = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, panel)
	label({
		Size = UDim2.new(0.55, 0, 1, 0),
		Text = cfg.Title or "Items",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, top)

	local rightBar = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0.45, 0, 0, 28),
		BackgroundTransparency = 1,
	}, top)
	Util.hlist(rightBar, 8, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

	local function navArrow(key, order, fn)
		local b = create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, rightBar)
		corner(b, R.Pill)
		stroke(b, C.border, 1)
		Icons.create(b, key, 11, C.textSoft)
		b.MouseEnter:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = C.cardHover })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = C.cardSecondary })
		end)
		b.MouseButton1Click:Connect(fn)
	end

	local dock = create("Frame", {
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 82),
		BackgroundColor3 = C.sidebarSecondary,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, panel)
	corner(dock, 14)
	stroke(dock, C.borderSubtle, 1)

	local scroller = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ElasticBehavior = Enum.ElasticBehavior.Never,
	}, dock)
	padding(scroller, 9, 10, 9, 10)
	Util.hlist(scroller, 10, Enum.VerticalAlignment.Center)

	navArrow("chevleft", 1, function()
		tween(scroller, T.Slow, { CanvasPosition = Vector2.new(math.max(0, scroller.CanvasPosition.X - 216), 0) })
	end)
	navArrow("chevright", 2, function()
		tween(scroller, T.Slow, { CanvasPosition = Vector2.new(scroller.CanvasPosition.X + 216, 0) })
	end)

	if cfg.ActionLabel then
		local aBtn = create("TextButton", {
			LayoutOrder = 3,
			Size = UDim2.fromOffset(math.max(96, #cfg.ActionLabel * 6.8 + 34), 28),
			BackgroundColor3 = Color3.fromHex("#EFEFEF"),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, rightBar)
		corner(aBtn, R.Pill)
		label({
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Text = cfg.ActionLabel,
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#090909"),
		}, aBtn)
		Icons.create(aBtn, "plus", 10, Color3.fromHex("#090909"), UDim2.new(1, -14, 0.5, 0))
		aBtn.MouseEnter:Connect(function()
			tween(aBtn, T.Fast, { BackgroundColor3 = C.pureWhite })
		end)
		aBtn.MouseLeave:Connect(function()
			tween(aBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#EFEFEF") })
		end)
		aBtn.MouseButton1Click:Connect(function()
			if type(cfg.OnAction) == "function" then
				task.spawn(cfg.OnAction)
			end
		end)
	end

	if type(cfg.Footer) == "table" and #cfg.Footer > 0 then
		local foot = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, panel)
		local fc = #cfg.Footer
		for i, txt in cfg.Footer do
			label({
				Position = UDim2.fromScale((i - 1) / fc, 0),
				Size = UDim2.fromScale(1 / fc, 1),
				Text = tostring(txt),
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = i == 1 and Enum.TextXAlignment.Left
					or (i == fc and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
			}, foot)
		end
	end

	local api = { Instance = outerPanel, Scroller = scroller }

	function api:SetItems(items)
		Util.clearChildren(scroller, true)
		for idx, it in (items or {}) do
			local fg, bg = resolveTone(it.Tone or "violet")
			local card = create("TextButton", {
				Name = "Item_" .. idx,
				LayoutOrder = idx,
				Size = UDim2.fromOffset(206, 62),
				BackgroundColor3 = C.card,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
			}, scroller)
			corner(card, R.SubCard)
			local st = stroke(card, C.border, 1)

			local icTile = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(32, 32),
				BackgroundColor3 = bg,
				BorderSizePixel = 0,
			}, card)
			corner(icTile, 9)
			stroke(icTile, fg, 1, 0.5)
			Icons.create(icTile, it.Icon or "star", 15, fg)

			label({
				Position = UDim2.fromOffset(52, 14),
				Size = UDim2.new(1, -84, 0, 16),
				Text = tostring(it.Title or "Item"),
				TextSize = 11,
				Font = F.Medium,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, card)
			label({
				Position = UDim2.fromOffset(52, 31),
				Size = UDim2.new(1, -84, 0, 13),
				Text = tostring(it.Subtitle or ""),
				TextSize = 9,
				Font = F.Regular,
				TextColor3 = it.Active and C.green or C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, card)

			local ind = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = it.Active and C.green or C.cardSecondary,
				BorderSizePixel = 0,
			}, card)
			corner(ind, R.Pill)
			if it.Active then
				Icons.create(ind, "check", 10, C.black)
			else
				stroke(ind, C.border, 1)
				Icons.create(ind, "check", 9, C.muted)
			end

			card.ClipsDescendants = true
			local icScale = create("UIScale", { Scale = 1 }, icTile)
			card.MouseEnter:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.cardHover })
				tween(st, T.Fast, { Color = C.borderFocus })
				tween(icScale, T.Bounce or T.Fast, { Scale = 1.07 })
			end)
			card.MouseLeave:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.card })
				tween(st, T.Fast, { Color = C.border })
				tween(icScale, T.Fast, { Scale = 1 })
			end)
			card.MouseButton1Click:Connect(function()
				Util.ripple(card, fg, 0.88, 0.36)
				Util.pop(ind, 1.2)
				if type(it.Callback) == "function" then
					task.spawn(it.Callback, it)
				end
			end)
		end
	end

	api:SetItems(cfg.Items)
	return api
end

-- Responsive filterable bento CardGrid (ideal for Item Shops, HUD Modules, Presets, Catalogs)
function Widgets.CardGrid(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local cols = math.clamp(tonumber(cfg.Columns) or 3, 1, 4)
	local gap = cfg.Gap or 10
	local cardH = cfg.CardHeight or 146
	local filters = cfg.Filters or cfg.Tabs or {}
	local activeFilter = cfg.DefaultFilter or filters[1] or "All"
	local allItems = cfg.Items or {}

	local targetParent = parentOverride or tab.Scroller
	if not parentOverride then
		tab.sectionCounter += 1
	end

	local rootProps = {
		Name = cfg.Name or "CardGrid",
		LayoutOrder = parentOverride and 0 or tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromHex("#0D0D0D"),
		ClipsDescendants = true,
	}
	if propsOverride then
		for k, v in propsOverride do
			rootProps[k] = v
		end
	end

	local panel = Util.card(targetParent, rootProps, R.Card, C.border, cfg.Glow or "subtle")

	local inner = create("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, panel)
	Util.list(inner, 0)

	local filterBtns = {}
	local countLbl
	local renderGrid

	if cfg.Title or #filters > 0 then
		local subText = cfg.Subtitle
		local hasSub = subText ~= nil and subText ~= ""
		local hdrH = hasSub and 56 or 48
		local hdr = create("Frame", {
			Name = "Header",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, hdrH),
			BackgroundColor3 = Color3.fromHex("#131313"),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, inner)
		padding(hdr, 0, 16, 0, 16)

		local textX = 0
		if cfg.Icon then
			local icBox = create("Frame", {
				Name = "IconTile",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(28, 28),
				BackgroundColor3 = Color3.fromHex("#1D1D1D"),
				BorderSizePixel = 0,
				ZIndex = 4,
			}, hdr)
			corner(icBox, 8)
			stroke(icBox, Color3.fromHex("#303030"), 1, 0.12)
			Icons.create(icBox, cfg.Icon, 13, C.text, UDim2.fromScale(0.5, 0.5), 5)
			textX = 38
		end

		if cfg.Title then
			label({
				Name = "Title",
				Position = UDim2.new(0, textX, 0, hasSub and 11 or 0),
				Size = UDim2.new(0.46, -textX, hasSub and 0 or 1, hasSub and 18 or 0),
				Text = tostring(cfg.Title),
				TextSize = 13,
				Font = F.Bold,
				TextColor3 = C.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 4,
			}, hdr)
			if hasSub then
				label({
					Name = "Subtitle",
					Position = UDim2.new(0, textX, 0, 30),
					Size = UDim2.new(0.46, -textX, 0, 14),
					Text = tostring(subText),
					TextSize = 10,
					Font = F.Regular,
					TextColor3 = Color3.fromHex("#7D7D7D"),
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 4,
				}, hdr)
			end
		end

		-- Right filter pills & counter chip
		local rightBar = create("Frame", {
			Name = "FilterBar",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.new(0.54, 0, 0, 28),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, hdr)
		Util.hlist(rightBar, 6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Right)

		if #filters > 0 then
			local dockW = 4
			for i, fName in filters do
				dockW += math.max(38, #tostring(fName) * 6.5 + 16) + (i > 1 and 2 or 0)
			end
			local pillDock = create("Frame", {
				Name = "FilterDock",
				LayoutOrder = 1,
				Size = UDim2.fromOffset(dockW, 26),
				BackgroundColor3 = Color3.fromHex("#0D0D0D"),
				BorderSizePixel = 0,
				ZIndex = 4,
			}, rightBar)
			corner(pillDock, 9)
			stroke(pillDock, Color3.fromHex("#242424"), 1)
			padding(pillDock, 2, 2, 2, 2)
			Util.hlist(pillDock, 2, Enum.VerticalAlignment.Center)

			for i, fName in filters do
				local str = tostring(fName)
				local bw = math.max(38, #str * 6.5 + 16)
				local fb = create("TextButton", {
					Name = "Filter_" .. str,
					LayoutOrder = i,
					Size = UDim2.fromOffset(bw, 22),
					BackgroundColor3 = Color3.fromHex("#222222"),
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					Text = str,
					TextSize = 10,
					Font = F.Medium,
					TextColor3 = C.secondary,
					TextXAlignment = Enum.TextXAlignment.Center,
					BorderSizePixel = 0,
					ZIndex = 5,
				}, pillDock)
				corner(fb, 7)
				local fStroke = stroke(fb, Color3.fromHex("#363636"), 1, 1)
				filterBtns[str] = { btn = fb, stroke = fStroke }

				fb.MouseEnter:Connect(function()
					if activeFilter ~= str then
						tween(fb, T.Fast, { TextColor3 = C.text })
					end
				end)
				fb.MouseLeave:Connect(function()
					if activeFilter ~= str then
						tween(fb, T.Fast, { TextColor3 = C.secondary })
					end
				end)
				fb.MouseButton1Click:Connect(function()
					if activeFilter == str then
						return
					end
					activeFilter = str
					Util.pop(fb, 1.08)
					renderGrid(true)
					if type(cfg.OnFilterChange) == "function" then
						task.spawn(cfg.OnFilterChange, str)
					end
				end)
			end
		end

		if cfg.ShowCount ~= false then
			local cPill = create("Frame", {
				Name = "CountChip",
				LayoutOrder = 2,
				Size = UDim2.fromOffset(30, 22),
				BackgroundColor3 = Color3.fromHex("#1B1B1B"),
				BorderSizePixel = 0,
				ZIndex = 4,
			}, rightBar)
			corner(cPill, R.Pill)
			stroke(cPill, Color3.fromHex("#2E2E2E"), 1)
			countLbl = label({
				Size = UDim2.fromScale(1, 1),
				Text = "0",
				TextSize = 9,
				Font = F.Mono,
				TextColor3 = C.textSoft,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
			}, cPill)
		end

		create("Frame", {
			Name = "HeaderDivider",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Color3.fromHex("#1F1F1F"),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, inner)
	end

	local body = create("Frame", {
		Name = "GridBody",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, inner)
	padding(body, 12, 12, 12, 12)
	Util.list(body, gap)

	local function resolveCardAccent(tone)
		if tone == "aurora" then
			return Color3.fromHex("#F09CD8"), Color3.fromHex("#251624"), Color3.fromHex("#8B5CF6"), true
		elseif tone == "green" or tone == "emerald" or tone == "success" then
			return C.green, C.greenPillBg, C.green, false
		elseif tone == "blue" or tone == "info" then
			return C.blue, C.bluePillBg, C.blue, false
		elseif tone == "yellow" or tone == "amber" or tone == "warning" then
			return C.yellow, C.yellowPillBg, C.amber, false
		elseif tone == "red" or tone == "danger" then
			return C.red, C.redPillBg, C.red, false
		elseif tone == "neutral" then
			return Color3.fromHex("#DCDCDC"), Color3.fromHex("#222222"), Color3.fromHex("#666666"), false
		end
		return C.accentLight, C.accentPillBg, C.accent, false
	end

	local cardHandles = {}

	local function updateFilterStyles(animate)
		local info = animate and T.Fast or nil
		for name, fb in filterBtns do
			local on = name == activeFilter
			tween(fb.btn, info, {
				BackgroundTransparency = on and 0 or 1,
				TextColor3 = on and C.pureWhite or C.secondary,
			})
			tween(fb.stroke, info, {
				Transparency = on and 0.25 or 1,
			})
		end
	end

	renderGrid = function(animate)
		Util.clearChildren(body, true)
		cardHandles = {}
		updateFilterStyles(animate)

		local filtered = {}
		for _, it in allItems do
			if #filters == 0 or activeFilter == "All" or tostring(it.Category or "") == activeFilter then
				table.insert(filtered, it)
			end
		end

		if countLbl then
			countLbl.Text = tostring(#filtered)
			if animate and countLbl.Parent then
				Util.pop(countLbl.Parent, 1.18)
			end
		end

		if #filtered == 0 then
			local empty = create("Frame", {
				Name = "Empty",
				Size = UDim2.new(1, 0, 0, 74),
				BackgroundColor3 = Color3.fromHex("#131313"),
				BorderSizePixel = 0,
			}, body)
			corner(empty, 11)
			stroke(empty, Color3.fromHex("#222222"), 1)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = "No items in " .. tostring(activeFilter),
				TextSize = 11,
				Font = F.Regular,
				TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
			}, empty)
			return
		end

		local totalGap = gap * (cols - 1)
		local wScale = 1 / cols
		local widthOffset = math.floor(-wScale * totalGap + 0.5)
		local rowCount = math.ceil(#filtered / cols)

		local idx = 0
		for r = 1, rowCount do
			local rowFrame = create("Frame", {
				Name = "Row_" .. r,
				LayoutOrder = r,
				Size = UDim2.new(1, 0, 0, cardH),
				BackgroundTransparency = 1,
			}, body)

			for c = 1, cols do
				idx += 1
				local it = filtered[idx]
				if not it then
					break
				end

				local leftPx = math.floor(((c - 1) * gap - ((c - 1) * wScale) * totalGap) + 0.5)
				local fg, bg, washCol, isAurora = resolveCardAccent(it.Tone or "violet")
				local isActive = it.Active == true

				local tile = create("Frame", {
					Name = "Card_" .. tostring(it.Id or idx),
					Position = UDim2.new((c - 1) * wScale, leftPx, 0, 0),
					Size = UDim2.new(wScale, widthOffset, 1, 0),
					BackgroundColor3 = Color3.fromHex("#141414"),
					BorderSizePixel = 0,
					ClipsDescendants = true,
				}, rowFrame)
				corner(tile, 13)
				local tileStroke = stroke(tile, isActive and fg or Color3.fromHex("#252525"), 1, isActive and 0.45 or 0)
				local tileScale = create("UIScale", { Scale = 1 }, tile)

				-- Seamless atmospheric top gradient wash (pure vertical fade to zero — no hard edge)
				local wash = create("Frame", {
					Name = "ToneWash",
					Size = UDim2.fromScale(1, 0.78),
					BackgroundColor3 = C.pureWhite,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					ZIndex = 1,
				}, tile)
				if isAurora then
					create("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromHex("#E8A7C8")),
							ColorSequenceKeypoint.new(0.45, Color3.fromHex("#A845A8")),
							ColorSequenceKeypoint.new(1, Color3.fromHex("#141414")),
						}),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.78),
							NumberSequenceKeypoint.new(0.48, 0.91),
							NumberSequenceKeypoint.new(0.88, 0.99),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}, wash)
				else
					create("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, washCol),
							ColorSequenceKeypoint.new(0.65, washCol),
							ColorSequenceKeypoint.new(1, Color3.fromHex("#141414")),
						}),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.85),
							NumberSequenceKeypoint.new(0.48, 0.94),
							NumberSequenceKeypoint.new(0.88, 0.99),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}, wash)
				end

				local topLine = Util.topHighlight(tile, 0.58, 4)
				topLine.BackgroundTransparency = isActive and 0 or 0.45

				-- Staggered pop animation when switching categories
				if animate then
					tileScale.Scale = 0.93
					local delaySec = (idx - 1) * 0.025
					if delaySec > 0 then
						task.delay(delaySec, function()
							if tileScale.Parent then
								tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
							end
						end)
					else
						tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
					end
				end

				-- Optional diagonal shimmer on featured spotlight items
				if it.Shimmer then
					Util.shimmer(tile, tab and tab.maid, C.pureWhite, 0.93, 5.2)
				end

				-- Top strip: Icon tile + rarity/status tag pill
				local icTile = create("Frame", {
					Name = "IconTile",
					Position = UDim2.fromOffset(13, 13),
					Size = UDim2.fromOffset(34, 34),
					BackgroundColor3 = bg,
					BorderSizePixel = 0,
					ZIndex = 3,
				}, tile)
				corner(icTile, 10)
				local icStroke = stroke(icTile, fg, 1, 0.48)
				local icScale = create("UIScale", { Scale = 1 }, icTile)
				Icons.create(icTile, it.Icon or "star", 16, fg, UDim2.fromScale(0.5, 0.5), 4)

				if it.Tag and it.Tag ~= "" then
					local tagStr = tostring(it.Tag)
					local tw = math.clamp(#tagStr * 6.0 + 18, 44, 88)
					local tagPill = create("Frame", {
						Name = "Tag",
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -12, 0, 14),
						Size = UDim2.fromOffset(tw, 20),
						BackgroundColor3 = isActive and C.greenPillBg or Color3.fromHex("#1C1C1C"),
						BorderSizePixel = 0,
						ZIndex = 3,
					}, tile)
					corner(tagPill, R.Pill)
					stroke(tagPill, isActive and C.green or fg, 1, isActive and 0.55 or 0.65)
					local tDot = create("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 7, 0.5, 0),
						Size = UDim2.fromOffset(4, 4),
						BackgroundColor3 = isActive and C.green or fg,
						BorderSizePixel = 0,
						ZIndex = 4,
					}, tagPill)
					corner(tDot, R.Pill)
					label({
						Position = UDim2.fromOffset(14, 0),
						Size = UDim2.new(1, -18, 1, 0),
						Text = tagStr,
						TextSize = 9,
						Font = F.Medium,
						TextColor3 = isActive and C.green or fg,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 4,
					}, tagPill)
				end

				-- Title & subtitle
				label({
					Name = "Title",
					Position = UDim2.fromOffset(13, 55),
					Size = UDim2.new(1, -26, 0, 17),
					Text = tostring(it.Title or "Item"),
					TextSize = 12,
					Font = F.Bold,
					TextColor3 = C.text,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, tile)

				label({
					Name = "Subtitle",
					Position = UDim2.fromOffset(13, 73),
					Size = UDim2.new(1, -26, 0, 26),
					Text = tostring(it.Subtitle or ""),
					TextSize = 10,
					Font = F.Regular,
					TextColor3 = Color3.fromHex("#808080"),
					TextWrapped = true,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, tile)

				-- Footer divider
				create("Frame", {
					Name = "FooterLine",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 12, 1, -40),
					Size = UDim2.new(1, -24, 0, 1),
					BackgroundColor3 = Color3.fromHex("#212121"),
					BorderSizePixel = 0,
					ZIndex = 3,
				}, tile)

				-- Footer price / metric on left
				local priceLbl = label({
					Name = "Price",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 13, 1, -11),
					Size = UDim2.new(0.55, -13, 0, 20),
					Text = tostring(it.Price or it.Meta or ""),
					TextSize = 12,
					Font = it.Price and F.Bold or F.Medium,
					TextColor3 = it.Price and C.pureWhite or C.secondary,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 3,
				}, tile)

				-- Footer action button pill on right
				local idleAct = tostring(it.ActionText or "Select")
				local onAct = tostring(it.ActiveActionText or "Active")
				local curAct = isActive and onAct or idleAct
				local actW = math.clamp(math.max(#idleAct, #onAct) * 6.4 + 22, 58, 96)

				local actBtn = create("TextButton", {
					Name = "Action",
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, -12, 1, -9),
					Size = UDim2.fromOffset(actW, 24),
					BackgroundColor3 = isActive and C.pureWhite or Color3.fromHex("#212121"),
					AutoButtonColor = false,
					Text = curAct,
					TextSize = 10,
					Font = isActive and F.Bold or F.Medium,
					TextColor3 = isActive and Color3.fromHex("#090909") or C.textSoft,
					TextXAlignment = Enum.TextXAlignment.Center,
					BorderSizePixel = 0,
					ZIndex = 5,
				}, tile)
				corner(actBtn, R.Pill)
				local actStroke = stroke(actBtn, isActive and C.pureWhite or Color3.fromHex("#343434"), 1)

				-- Invisible background hit button so clicking anywhere on the card works
				local hit = create("TextButton", {
					Name = "Hit",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					Text = "",
					ZIndex = 4,
				}, tile)

				local function applyActiveState(on, anim)
					local info = anim and T.Fast or nil
					it.Active = on
					isActive = on
					tween(tileStroke, info, {
						Color = on and fg or Color3.fromHex("#252525"),
						Transparency = on and 0.38 or 0,
					})
					tween(actBtn, info, {
						BackgroundColor3 = on and C.pureWhite or Color3.fromHex("#212121"),
						TextColor3 = on and Color3.fromHex("#090909") or C.textSoft,
					})
					tween(actStroke, info, {
						Color = on and C.pureWhite or Color3.fromHex("#343434"),
					})
					actBtn.Font = on and F.Bold or F.Medium
					actBtn.Text = on and onAct or idleAct
					if anim then
						Util.pop(actBtn, 1.12)
					end
				end

				local function setHover(hovered)
					tween(tile, T.Fast, { BackgroundColor3 = hovered and Color3.fromHex("#191919") or Color3.fromHex("#141414") })
					tween(tileStroke, T.Fast, {
						Color = hovered and fg or (isActive and fg or Color3.fromHex("#252525")),
						Transparency = hovered and 0.25 or (isActive and 0.38 or 0),
					})
					tween(icScale, T.Bounce or T.Fast, { Scale = hovered and 1.08 or 1 })
					tween(icStroke, T.Fast, { Transparency = hovered and 0.18 or 0.48 })
					if topLine then
						tween(topLine, T.Fast, { BackgroundTransparency = hovered and 0 or (isActive and 0 or 0.45) })
					end
					if not isActive then
						tween(actBtn, T.Fast, {
							BackgroundColor3 = hovered and Color3.fromHex("#2C2C2C") or Color3.fromHex("#212121"),
							TextColor3 = hovered and C.pureWhite or C.textSoft,
						})
					end
				end

				local function trigger()
					Util.playSound(it.Toggleable and (state.active and "toggleOff" or "toggleOn") or "click")
					tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
					Util.ripple(tile, fg, 0.86, 0.36)
					if it.Toggleable then
						applyActiveState(not isActive, true)
					else
						Util.pop(actBtn, 1.1)
					end
					if type(it.OnClick) == "function" then
						task.spawn(it.OnClick, it, isActive, priceLbl)
					elseif type(cfg.OnItemClick) == "function" then
						task.spawn(cfg.OnItemClick, it, isActive)
					end
				end

				hit.MouseEnter:Connect(function() setHover(true) end)
				hit.MouseLeave:Connect(function()
					setHover(false)
					tween(tileScale, T.Fast, { Scale = 1 })
				end)
				hit.MouseButton1Down:Connect(function()
					tween(tileScale, T.Press, { Scale = 0.975 })
				end)
				hit.MouseButton1Up:Connect(function()
					tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
				end)
				hit.MouseButton1Click:Connect(trigger)

				actBtn.MouseEnter:Connect(function() setHover(true) end)
				actBtn.MouseButton1Down:Connect(function()
					tween(tileScale, T.Press, { Scale = 0.975 })
				end)
				actBtn.MouseButton1Up:Connect(function()
					tween(tileScale, T.Spring or T.Fast, { Scale = 1 })
				end)
				actBtn.MouseButton1Click:Connect(trigger)

				if it.Id then
					cardHandles[it.Id] = {
						setActive = applyActiveState,
						priceLabel = priceLbl,
						item = it,
					}
				end
			end
		end
	end

	renderGrid(false)

	local api = { Instance = panel }
	function api:SetItems(items)
		allItems = items or {}
		renderGrid(true)
	end
	function api:GetItems()
		return allItems
	end
	function api:SetFilter(cat)
		activeFilter = tostring(cat or "All")
		renderGrid(true)
	end
	function api:GetFilter()
		return activeFilter
	end
	function api:SetCardActive(id, on)
		local h = cardHandles[id]
		if h then
			h.setActive(on == true, true)
		else
			for _, it in allItems do
				if it.Id == id then
					it.Active = on == true
				end
			end
		end
	end
	function api:UpdatePrices(fn)
		for _, h in cardHandles do
			local txt = fn(h.item)
			if txt ~= nil then
				h.priceLabel.Text = tostring(txt)
				h.item.Price = tostring(txt)
			end
		end
	end
	return api
end

return Widgets
