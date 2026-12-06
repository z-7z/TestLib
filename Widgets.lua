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
	end
	return C.blue, C.bluePillBg
end

local function makeHeaderIcon(parent, iconKey, color)
	local pill = create("Frame", {
		Name = "IconPill",
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = C.cardSecondary,
		BorderSizePixel = 0,
	}, parent)
	corner(pill, R.Pill)
	stroke(pill, C.border, 1)
	Icons.create(pill, iconKey or "dot", 12, color or C.textSoft)
	return pill
end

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

	-- Calculate proportional widths so 3 KPIs + 1 Donut match the sleek modern layout
	local hasUnified = count >= 3 and donutIdx == count
	local leftCount = hasUnified and (count - 1) or count
	local leftContainer
	if hasUnified then
		leftContainer = Util.card(row, {
			Name = "UnifiedMetrics",
			Size = UDim2.new(0.71, -6, 1, 0),
		}, R.Card)
	end

	for i, cfg in cards do
		local cell
		local isDonut = cfg.Chart == "donut"
		if hasUnified and not isDonut then
			local share = 1 / leftCount
			cell = create("Frame", {
				Name = "Stat_" .. i,
				Position = UDim2.fromScale((i - 1) * share, 0),
				Size = UDim2.fromScale(share, 1),
				BackgroundTransparency = 1,
			}, leftContainer)
			if i > 1 then
				create("Frame", {
					Name = "Sep",
					Position = UDim2.new(0, 0, 0, 18),
					Size = UDim2.new(0, 1, 1, -36),
					BackgroundColor3 = C.borderSubtle,
					BorderSizePixel = 0,
				}, cell)
			end
		elseif hasUnified and isDonut then
			cell = Util.card(row, {
				Name = "Stat_" .. i,
				Position = UDim2.new(0.71, 6, 0, 0),
				Size = UDim2.new(0.29, -6, 1, 0),
			}, R.Card)
		else
			local share = 1 / count
			cell = Util.card(row, {
				Name = "Stat_" .. i,
				Position = UDim2.new((i - 1) * share, i > 1 and (gap * 0.5) or 0, 0, 0),
				Size = UDim2.new(share, -(gap * (count - 1) / count), 1, 0),
			}, R.Card)
		end

		padding(cell, 16, 16, 16, 16)

		-- Header icon + title
		local hdr = create("Frame", {
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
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
		}, hdr)

		local handle = { Instance = cell, TitleLabel = titleLbl }

		if isDonut then
			local donut = Charts.Donut(cell, 74, 10, UDim2.fromOffset(0, 31))
			local segs = cfg.Segments or {
				{ ratio = 55, color = C.green },
				{ ratio = 30, color = C.blue },
				{ ratio = 15, color = C.yellow },
			}
			donut:SetData(tostring(cfg.Value or "0%"), segs)
			handle.Chart = donut

			if type(cfg.Legend) == "table" then
				local leg = create("Frame", {
					Position = UDim2.fromOffset(86, 37),
					Size = UDim2.new(1, -86, 0, 64),
					BackgroundTransparency = 1,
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
			local metrics = cfg.Metrics or {}
			local mRow = create("Frame", {
				Position = UDim2.new(0, 0, 1, -68),
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundTransparency = 1,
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
					Text = m.Unit and string.format('%s<font color="#858585" size="8"> %s</font>', Util.escape(m.Value), Util.escape(m.Unit))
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
					lbl.Text = unit and string.format('%s<font color="#858585" size="8"> %s</font>', Util.escape(value), Util.escape(unit))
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
				}, cell)
				handle.CaptionLabel = cap
				topY = 54
			end

			local function formatVal(v, suf)
				if suf and suf ~= "" then
					return string.format('%s<font color="#555555" size="14">%s</font>', Util.escape(v), Util.escape(suf))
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
			}, cell)
			handle.SubtitleLabel = subLbl

			if cfg.Chart == "blue" then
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

-- 2. Split 2-column row: Left (Mini Charts + Quick Actions) & Right (Data Table)
-- Also usable individually via AddChartRow, AddQuickActions, AddTable.
function Widgets.buildMiniChartCard(parent, cfg, props)
	local card = Util.card(parent, props or {}, R.Card)
	padding(card, 14, 16, 12, 16)

	label({
		Size = UDim2.new(1, -30, 0, 16),
		Text = cfg.Title or "Activity",
		TextSize = 11,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, card)

	if cfg.Icon then
		local badge = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
		}, card)
		corner(badge, R.Pill)
		stroke(badge, C.borderSubtle, 1)
		Icons.create(badge, cfg.Icon, 11, C.secondary)
	end

	local valLbl = label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, -26, 0, 20),
		Text = tostring(cfg.Value or ""),
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, card)

	local subLbl = label({
		Position = UDim2.fromOffset(0, 39),
		Size = UDim2.new(1, 0, 0, 12),
		Text = tostring(cfg.Subtitle or ""),
		TextSize = 9,
		Font = F.Regular,
		TextColor3 = C.muted,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, card)

	local chart
	if cfg.Kind == "bars" then
		chart = Charts.SteppedBars(card, UDim2.new(1, 0, 0, 44), UDim2.new(0, 0, 1, -44))
		chart:SetValues(cfg.Values or { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 })
	else
		chart = Charts.WaveLines(card, UDim2.new(1, 0, 0, 44), UDim2.new(0, 0, 1, -44))
		chart:SetSeries(cfg.Series or {
			{ freq = 2.0, phase = 0.2, amp = 0.72, color = C.textSoft, thickness = 1.6, transparency = 0.05 },
			{ freq = 2.0, phase = 0.5, amp = 0.68, color = C.red, thickness = 1.4, transparency = 0.2 },
			{ freq = 1.7, phase = 2.1, amp = 0.56, color = C.muted, thickness = 1.2, transparency = 0.45 },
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
	height = height or 126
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

	local parent = parentOverride
	local props = propsOverride
	if not parent then
		tab.sectionCounter += 1
		parent = tab.Scroller
		props = {
			Name = "QuickActions",
			LayoutOrder = tab.sectionCounter,
			Size = UDim2.new(1, 0, 0, cardHeight),
		}
	end

	local qaCard = Util.card(parent, props, R.Card)
	padding(qaCard, 14, 16, 12, 16)
	label({
		Size = UDim2.new(1, 0, 0, 20),
		Text = cfg.Title or "Quick Actions",
		TextSize = 13,
		Font = F.Medium,
		TextColor3 = C.text,
	}, qaCard)

	for r = 1, rowsCount - 1 do
		create("Frame", {
			Position = UDim2.fromOffset(0, 26 + r * 38 - 3),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = C.borderSubtle,
			BorderSizePixel = 0,
		}, qaCard)
	end
	if #actions >= 2 then
		create("Frame", {
			Position = UDim2.new(0.5, 0, 0, 28),
			Size = UDim2.new(0, 1, 0, rowsCount * 38 - 10),
			BackgroundColor3 = C.borderSubtle,
			BorderSizePixel = 0,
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
		}, qaCard)
		corner(qBtn, 8)

		local ic = Icons.create(qBtn, def.Icon or "plus", 13, C.textSoft, UDim2.new(0, 12, 0.5, 0), 3)
		label({
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, def.Hint and -72 or -32, 1, 0),
			Text = tostring(def.Name or "Action"),
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.textSoft,
			TextTruncate = Enum.TextTruncate.AtEnd,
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
			}, qBtn)
		end

		qBtn.MouseEnter:Connect(function()
			tween(qBtn, T.Fast, { BackgroundTransparency = 0 })
			ic.setColor(C.blue, T.Fast)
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

-- 4. Modern dark rounded data Table with colored avatar badges & tinted status pills
function Widgets.Table(tab, cfg, parentOverride, propsOverride)
	cfg = cfg or {}
	local columns = cfg.Columns or { "Name", "Info", "Status" }
	local rowsData = cfg.Rows or {}

	local parent = parentOverride
	local props = propsOverride
	if not parent then
		tab.sectionCounter += 1
		parent = tab.Scroller
		props = {
			Name = "DataTable",
			LayoutOrder = tab.sectionCounter,
			Size = UDim2.new(1, 0, 0, math.max(170, 86 + #rowsData * 46)),
		}
	end

	local card = Util.card(parent, props, R.Card)
	padding(card, 16, 18, 12, 18)

	label({
		Size = UDim2.new(1, -28, 0, 20),
		Text = cfg.Title or "Records",
		TextSize = 14,
		Font = F.Medium,
		TextColor3 = C.text,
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
				local sFg, sBg = resolveTone(rowItem.StatusTone or rowItem.Tone)
				local pill = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(colOffsets[colCount] + colWidths[colCount] * 0.5, 0, 0.5, 0),
					Size = UDim2.fromOffset(78, 24),
					BackgroundColor3 = sBg,
					BorderSizePixel = 0,
				}, rBtn)
				corner(pill, 7)
				label({
					Size = UDim2.fromScale(1, 1),
					Text = tostring(rowItem.Status),
					TextSize = 10,
					Font = F.Medium,
					TextColor3 = sFg,
					TextXAlignment = Enum.TextXAlignment.Center,
				}, pill)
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
	local height = cfg.Height or 256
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

	local panel = Util.card(tab.Scroller, {
		Name = "CardStrip",
		LayoutOrder = tab.sectionCounter,
		Size = UDim2.new(1, 0, 0, cfg.Footer and 172 or 150),
	}, R.Card)
	padding(panel, 16, 18, 12, 18)

	local top = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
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
		scroller.CanvasPosition = Vector2.new(math.max(0, scroller.CanvasPosition.X - 210), 0)
	end)
	navArrow("chevright", 2, function()
		scroller.CanvasPosition = Vector2.new(scroller.CanvasPosition.X + 210, 0)
	end)

	if cfg.ActionLabel then
		local aBtn = create("TextButton", {
			LayoutOrder = 3,
			Size = UDim2.fromOffset(math.max(92, #cfg.ActionLabel * 7 + 34), 28),
			BackgroundColor3 = C.cardSecondary,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
		}, rightBar)
		corner(aBtn, R.Pill)
		stroke(aBtn, C.border, 1)
		label({
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Text = cfg.ActionLabel,
			TextSize = 11,
			Font = F.Medium,
			TextColor3 = C.text,
		}, aBtn)
		Icons.create(aBtn, "plus", 10, C.textSoft, UDim2.new(1, -14, 0.5, 0))
		aBtn.MouseEnter:Connect(function()
			tween(aBtn, T.Fast, { BackgroundColor3 = C.cardHover })
		end)
		aBtn.MouseLeave:Connect(function()
			tween(aBtn, T.Fast, { BackgroundColor3 = C.cardSecondary })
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

	local api = { Instance = panel, Scroller = scroller }

	function api:SetItems(items)
		Util.clearChildren(scroller, true)
		for idx, it in (items or {}) do
			local fg, bg = resolveTone(it.Tone or "blue")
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

			card.MouseEnter:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.cardHover })
				tween(st, T.Fast, { Color = C.borderFocus })
			end)
			card.MouseLeave:Connect(function()
				tween(card, T.Fast, { BackgroundColor3 = C.card })
				tween(st, T.Fast, { Color = C.border })
			end)
			card.MouseButton1Click:Connect(function()
				if type(it.Callback) == "function" then
					task.spawn(it.Callback, it)
				end
			end)
		end
	end

	api:SetItems(cfg.Items)
	return api
end

return Widgets
