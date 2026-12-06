local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local C = Theme.Colors
local create, tween, corner, stroke, label = Util.create, Util.tween, Util.corner, Util.stroke, Util.label

local Charts = {}

-- 1. Chunky split horizontal blue progress bar (matches Health Score bar)
function Charts.BlueBar(parent, size, position)
	local root = create("Frame", {
		Name = "BlueProgressBar",
		Position = position or UDim2.new(0, 0, 1, -24),
		Size = size or UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
	}, parent)

	local track = create("Frame", {
		Name = "Track",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.accentTrack,
		BorderSizePixel = 0,
	}, root)
	corner(track, 7)
	stroke(track, Color3.fromHex("#2A2A2A"), 1)

	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.new(0.65, -2, 1, 0),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, root)
	corner(fill, 7)
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.accentDeep),
			ColorSequenceKeypoint.new(0.55, C.accent),
			ColorSequenceKeypoint.new(1, C.accentLight),
		}),
	}, fill)

	local divider = create("Frame", {
		Name = "Gap",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0.65, -2, 0, 0),
		Size = UDim2.new(0, 3, 1, 0),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, root)

	local api = { Instance = root }
	function api:SetRatio(ratio, animate)
		ratio = math.clamp(ratio or 0, 0.08, 1)
		local info = animate and Theme.Tween.Slow or nil
		local isFull = ratio >= 0.99
		tween(fill, info, { Size = UDim2.new(ratio, isFull and 0 or -2, 1, 0) })
		divider.Visible = not isFull
		tween(divider, info, { Position = UDim2.new(ratio, -2, 0, 0) })
	end
	return api
end

-- 2. Green horizontal slider indicator bar (matches Hydration bar)
function Charts.GreenProgress(parent, size, position)
	local root = create("Frame", {
		Name = "GreenProgressBar",
		Position = position or UDim2.new(0, 0, 1, -24),
		Size = size or UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, parent)
	corner(root, 6)

	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#121A15")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#1F5E34")),
			ColorSequenceKeypoint.new(1, C.green),
		}),
	}, root)

	local rail = create("Frame", {
		Name = "Rail",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.new(1, -20, 0, 2),
		BackgroundColor3 = Color3.fromHex("#7CF0A8"),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, root)
	corner(rail, 1)

	local handle = create("Frame", {
		Name = "Handle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.68, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, rail)
	corner(handle, 999)
	stroke(handle, C.pureWhite, 2, 0)

	local api = { Instance = root }
	function api:SetRatio(ratio, animate)
		ratio = math.clamp(ratio or 0.5, 0.04, 0.96)
		tween(handle, animate and Theme.Tween.Slow or nil, {
			Position = UDim2.fromScale(ratio, 0.5),
		})
	end
	return api
end

-- 3. 5-segment horizontal pill status indicator (matches Blood Pressure pills)
function Charts.SegmentedBar(parent, size, position)
	local root = create("Frame", {
		Name = "SegmentedBar",
		Position = position or UDim2.new(0, 0, 1, -22),
		Size = size or UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
	}, parent)

	local palette = {
		C.green,
		C.green,
		C.yellow,
		C.amber,
		C.red,
	}

	local segments = {}
	local count = #palette
	for i = 1, count do
		local seg = create("Frame", {
			Name = "Seg_" .. i,
			Position = UDim2.new((i - 1) / count, i == 1 and 0 or 2, 0, 0),
			Size = UDim2.new(1 / count, (i == 1 or i == count) and -2 or -4, 1, 0),
			BackgroundColor3 = palette[i],
			BorderSizePixel = 0,
		}, root)
		corner(seg, 5)
		segments[i] = seg
	end

	local api = { Instance = root, Segments = segments }
	function api:SetWeights(weights)
		for i, seg in segments do
			local active = not weights or weights[i] ~= false
			seg.BackgroundTransparency = active and 0 or 0.65
		end
	end
	return api
end

-- 4. Smooth multi-segment circular donut chart (matches Health Status chart)
function Charts.Donut(parent, diameter, thickness, position, bgColor)
	diameter = diameter or 84
	thickness = thickness or 11
	bgColor = bgColor or C.card

	local root = create("Frame", {
		Name = "DonutChart",
		Position = position or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(diameter, diameter),
		BackgroundTransparency = 1,
	}, parent)

	local ringCount = 72
	local radius = (diameter - thickness) * 0.5
	local cx = diameter * 0.5
	local cy = diameter * 0.5
	local stepRad = (math.pi * 2) / ringCount
	local arcW = (radius * stepRad) + 1.8

	local ringBars = {}
	for i = 1, ringCount do
		-- Start at top-right (-90 deg) going clockwise
		local angleRad = ((i - 1) / ringCount) * math.pi * 2 - math.pi * 0.5
		local px = cx + math.cos(angleRad) * radius
		local py = cy + math.sin(angleRad) * radius
		local bar = create("Frame", {
			Name = "Arc_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(px, py),
			Size = UDim2.fromOffset(thickness, arcW),
			Rotation = math.deg(angleRad),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, root)
		corner(bar, 2)
		ringBars[i] = bar
	end

	local innerSize = diameter - thickness * 2 + 2
	local inner = create("Frame", {
		Name = "InnerHole",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(innerSize, innerSize),
		BackgroundColor3 = bgColor,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, root)
	corner(inner, 999)

	local valueLabel = label({
		Name = "Percent",
		Size = UDim2.fromScale(1, 1),
		Text = "0%",
		TextSize = 16,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
	}, inner)

	local api = { Instance = root, Label = valueLabel }
	-- segments = { { ratio = 0.5, color = Color3 }, ... }
	function api:SetData(centerText, segDefs)
		valueLabel.Text = tostring(centerText or "0%")
		local total = 0
		for _, def in segDefs do
			total = total + math.max(0, def.ratio or 0)
		end
		if total <= 0 then
			for _, bar in ringBars do
				bar.BackgroundColor3 = C.selected
			end
			return
		end
		local cursor = 0
		local ranges = {}
		for _, def in segDefs do
			local span = (math.max(0, def.ratio or 0) / total) * ringCount
			local startIdx = cursor + 1
			local endIdx = cursor + span
			table.insert(ranges, { s = startIdx, e = endIdx, color = def.color })
			cursor = endIdx
		end
		for i, bar in ringBars do
			local chosen = C.selected
			for _, r in ranges do
				if i >= r.s and i <= r.e + 0.001 then
					chosen = r.color
					break
				end
			end
			bar.BackgroundColor3 = chosen
		end
	end

	return api
end

-- 5. Overlapping multi-line flowing wave chart (supports UDim2 size or pixel width/height)
function Charts.WaveLines(parent, sizeOrWidth, heightOrPos, maybePos)
	local size, position, fallbackW, fallbackH
	if typeof(sizeOrWidth) == "UDim2" then
		size = sizeOrWidth
		position = heightOrPos or UDim2.new(0, 0, 1, -44)
		fallbackW = size.X.Offset > 0 and size.X.Offset or 180
		fallbackH = size.Y.Offset > 0 and size.Y.Offset or 44
	else
		fallbackW = tonumber(sizeOrWidth) or 180
		fallbackH = tonumber(heightOrPos) or 44
		size = UDim2.fromOffset(fallbackW, fallbackH)
		position = maybePos or UDim2.new(0, 12, 1, -54)
	end

	local root = create("Frame", {
		Name = "WaveChart",
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, parent)

	local lastArg = 1
	local function render(arg)
		Util.clearChildren(root, false)
		local width = (root.AbsoluteSize and root.AbsoluteSize.X > 16) and root.AbsoluteSize.X or fallbackW
		local height = (root.AbsoluteSize and root.AbsoluteSize.Y > 8) and root.AbsoluteSize.Y or fallbackH
		local steps = 26
		local curves
		if type(arg) == "table" and #arg > 0 then
			curves = {}
			for i, c in arg do
				table.insert(curves, {
					color = c.color or C.textSoft,
					amp = math.clamp((c.amp or 0.6) * 0.45, 0.1, 0.42),
					freq = c.freq or 1.8,
					phase = c.phase or (i * 0.8),
					thick = c.thickness or c.thick or 1.5,
					trans = c.transparency or c.trans or 0.2,
					z = c.z or i,
				})
			end
		else
			local seed = tonumber(arg) or 1
			curves = {
				{ color = C.muted, amp = 0.28, freq = 1.65, phase = 0.4 + seed * 0.15, thick = 1.3, trans = 0.35, z = 1 },
				{ color = C.red, amp = 0.34, freq = 1.85, phase = 1.8 + seed * 0.22, thick = 1.5, trans = 0.15, z = 2 },
				{ color = C.textSoft, amp = 0.30, freq = 2.05, phase = 3.1 + seed * 0.1, thick = 1.6, trans = 0.25, z = 3 },
			}
		end
		for _, curve in curves do
			local prevX, prevY
			for i = 0, steps do
				local t = i / steps
				local x = t * width
				local wave = math.sin(t * math.pi * 2 * curve.freq + curve.phase)
					+ 0.25 * math.cos(t * math.pi * 4 + curve.phase * 0.7)
				local env = 0.55 + 0.45 * math.sin(t * math.pi)
				local y = (height * 0.54) - (wave * env * height * curve.amp)
				y = math.clamp(y, 3, height - 3)
				if prevX then
					Util.line(root, prevX, prevY, x, y, curve.thick, curve.color, curve.trans, curve.z)
				end
				prevX, prevY = x, y
			end
		end
	end

	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if root.Parent then
			render(lastArg)
		end
	end)

	local api = { Instance = root }
	function api:SetSeries(arg)
		lastArg = arg
		render(arg)
	end
	return api
end

-- 6. Stepped blue histogram bar chart (matches Glucoge Label card)
function Charts.SteppedBars(parent, size, position)
	local root = create("Frame", {
		Name = "SteppedBarChart",
		Position = position or UDim2.new(0, 14, 1, -50),
		Size = size or UDim2.new(1, -28, 0, 40),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, parent)

	local api = { Instance = root }
	function api:SetValues(values)
		Util.clearChildren(root, false)
		values = values or { 4, 7, 11, 10, 7, 6, 9, 10, 7, 5, 8, 6 }
		local count = math.max(1, #values)
		local maxVal = 1
		for _, v in values do
			if v > maxVal then
				maxVal = v
			end
		end
		for i, v in values do
			local ratio = math.clamp(v / maxVal, 0.16, 1)
			local isPeak = v >= maxVal * 0.96
			local col = create("Frame", {
				Name = "Col_" .. i,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale((i - 0.5) / count, 1),
				Size = UDim2.new(1 / count, -4, ratio, 0),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
			}, root)
			corner(col, 4)
			if isPeak then
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, C.accentLight),
						ColorSequenceKeypoint.new(0.5, C.accent),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#251642")),
					}),
				}, col)
				stroke(col, C.accentLight, 1, 0.55)
			else
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#303030")),
						ColorSequenceKeypoint.new(0.65, Color3.fromHex("#1E1E1E")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#141414")),
					}),
				}, col)
			end
		end
	end
	return api
end

-- 7. Left-to-right fading polyline sparkline + optional uppercase axis labels (Hero Metric Card)
function Charts.Sparkline(parent, size, position)
	local root = create("Frame", {
		Name = "SparklineChart",
		Position = position or UDim2.new(0, 0, 1, -56),
		Size = size or UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, parent)

	local plot = create("Frame", {
		Name = "Plot",
		Size = UDim2.new(1, 0, 1, -20),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 3,
	}, root)

	local axis = create("Frame", {
		Name = "Axis",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, root)

	local lastValues = { 18, 32, 24, 34, 22, 16, 30, 44 }
	local lastLabels = { "SAT", "SUN", "MON", "TUE", "WED", "THU", "FRI" }
	local lineColor = C.text

	local function render()
		Util.clearChildren(plot, false)
		Util.clearChildren(axis, false)

		local w = (plot.AbsoluteSize and plot.AbsoluteSize.X > 24) and plot.AbsoluteSize.X or 280
		local h = (plot.AbsoluteSize and plot.AbsoluteSize.Y > 8) and plot.AbsoluteSize.Y or 34
		local vals = lastValues
		local count = #vals
		if count >= 2 then
			local minV, maxV = vals[1], vals[1]
			for i = 2, count do
				if vals[i] < minV then
					minV = vals[i]
				end
				if vals[i] > maxV then
					maxV = vals[i]
				end
			end
			local span = math.max(0.001, maxV - minV)
			local prevX, prevY
			for i = 1, count do
				local t = (i - 1) / (count - 1)
				local x = t * w
				local norm = (vals[i] - minV) / span
				local y = (h - 4) - norm * (h - 8)
				if prevX then
					-- Smooth fade-in from left (dim) to right (crisp bright)
					local segT = (i - 1.5) / math.max(1, count - 1)
					local trans = math.clamp(0.84 - segT * 0.80, 0.04, 0.86)
					local col = C.muted:Lerp(lineColor, math.clamp(segT * 1.15, 0, 1))
					Util.line(plot, prevX, prevY, x, y, 1.8, col, trans, 4)
				end
				prevX, prevY = x, y
			end
		end

		local lc = #lastLabels
		if lc > 0 then
			for i, txt in lastLabels do
				label({
					Position = UDim2.fromScale((i - 1) / lc, 0),
					Size = UDim2.fromScale(1 / lc, 1),
					Text = string.upper(tostring(txt)),
					TextSize = 9,
					Font = Theme.Fonts.Medium,
					TextColor3 = C.muted,
					TextXAlignment = i == 1 and Enum.TextXAlignment.Left
						or (i == lc and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center),
					ZIndex = 4,
				}, axis)
			end
		end
	end

	plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if root.Parent then
			render()
		end
	end)

	local api = { Instance = root, Plot = plot }
	function api:SetData(values, labels, color)
		if type(values) == "table" and #values >= 2 then
			lastValues = values
		end
		if type(labels) == "table" then
			lastLabels = labels
		end
		if color then
			lineColor = color
		end
		render()
	end
	return api
end

-- 8. Diverging vertical split bar chart (Cashflow Inflow/Outflow) with glowing active column & floating tooltip
function Charts.DivergingBars(parent, size, position, onSelect)
	local root = create("Frame", {
		Name = "DivergingBarChart",
		Position = position or UDim2.new(0, 0, 0, 32),
		Size = size or UDim2.new(1, 0, 1, -32),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, parent)

	local items = {}
	local activeIndex = 1
	local inflowLabel = "Inflow"
	local outflowLabel = "Outflow"

	local function formatNum(v)
		if type(v) == "string" then
			return v
		end
		return string.format("%.2f", tonumber(v) or 0)
	end

	local function render()
		Util.clearChildren(root, false)
		local count = #items
		if count == 0 then
			return
		end
		activeIndex = math.clamp(activeIndex, 1, count)

		local maxIn, maxOut = 1, 1
		for _, it in items do
			local iv = tonumber(it.Inflow or it.inflow or 0) or 0
			local ov = tonumber(it.Outflow or it.outflow or 0) or 0
			if iv > maxIn then
				maxIn = iv
			end
			if ov > maxOut then
				maxOut = ov
			end
		end

		local plotH = UDim2.new(1, 0, 1, -22)
		local plot = create("Frame", {
			Name = "Plot",
			Size = plotH,
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, root)

		local baseScaleY = 0.57
		-- Subtle dashed midpoint baseline
		local dashCount = 28
		for d = 1, dashCount do
			if d % 2 == 1 then
				create("Frame", {
					Position = UDim2.fromScale((d - 1) / dashCount, baseScaleY),
					Size = UDim2.new(1 / dashCount, -1, 0, 1),
					BackgroundColor3 = C.borderFocus,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					ZIndex = 4,
				}, plot)
			end
		end

		local axis = create("Frame", {
			Name = "Axis",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, root)

		for i, it in items do
			local isActive = i == activeIndex
			local share = 1 / count
			local colHolder = create("TextButton", {
				Name = "Col_" .. i,
				Position = UDim2.fromScale((i - 1) * share, 0),
				Size = UDim2.fromScale(share, 1),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 5,
			}, plot)

			local iv = tonumber(it.Inflow or it.inflow or 0) or 0
			local ov = tonumber(it.Outflow or it.outflow or 0) or 0
			local inRatio = math.clamp(iv / maxIn, 0.20, 0.92) * (baseScaleY - 0.04)
			local outRatio = math.clamp(ov / maxOut, 0.16, 0.88) * (1 - baseScaleY - 0.06)

			-- Vertical dashed highlight guide line on active bar
			if isActive then
				for vd = 1, 14 do
					if vd % 2 == 1 then
						create("Frame", {
							AnchorPoint = Vector2.new(0.5, 0),
							Position = UDim2.fromScale(0.5, (vd - 1) / 14),
							Size = UDim2.new(0, 1, 1 / 14, -2),
							BackgroundColor3 = C.accentLight,
							BackgroundTransparency = 0.48,
							BorderSizePixel = 0,
							ZIndex = 6,
						}, colHolder)
					end
				end
			end

			-- Upper bar (Inflow)
			local upBar = create("Frame", {
				Name = "Up",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, baseScaleY, -1),
				Size = UDim2.new(1, -6, inRatio, 0),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, colHolder)
			corner(upBar, 7)
			if isActive then
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, C.accentLight),
						ColorSequenceKeypoint.new(0.45, C.accent),
						ColorSequenceKeypoint.new(1, C.accentDeep),
					}),
				}, upBar)
				stroke(upBar, C.accentLight, 1, 0.45)
			else
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#282828")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#161616")),
					}),
				}, upBar)
			end

			-- Lower bar (Outflow)
			local dnBar = create("Frame", {
				Name = "Down",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, baseScaleY, 2),
				Size = UDim2.new(1, -6, outRatio, 0),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, colHolder)
			corner(dnBar, 7)
			if isActive then
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#4C1D95")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#1B0F30")),
					}),
				}, dnBar)
			else
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#1B1B1B")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#101010")),
					}),
				}, dnBar)
			end

			colHolder.MouseButton1Click:Connect(function()
				activeIndex = i
				render()
				if type(onSelect) == "function" then
					task.spawn(onSelect, i, it)
				end
			end)

			label({
				Position = UDim2.fromScale((i - 1) * share, 0),
				Size = UDim2.fromScale(share, 1),
				Text = tostring(it.Label or it.label or ""),
				TextSize = 9,
				Font = isActive and Theme.Fonts.Medium or Theme.Fonts.Regular,
				TextColor3 = isActive and C.textSoft or C.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 4,
			}, axis)
		end

		-- Floating dark frosted tooltip pinned near active column
		local activeItem = items[activeIndex]
		if activeItem then
			local placeLeft = activeIndex > math.ceil(count * 0.58)
			local anchorX = placeLeft and 1 or 0
			local colCenter = (activeIndex - 0.5) / count
			local tipX = placeLeft and (colCenter - 0.04) or (colCenter + 0.04)

			local tip = create("Frame", {
				Name = "Tooltip",
				AnchorPoint = Vector2.new(anchorX, 0),
				Position = UDim2.new(math.clamp(tipX, 0.02, 0.98), 0, 0, 4),
				Size = UDim2.fromOffset(118, 52),
				BackgroundColor3 = Color3.fromHex("#121212"),
				BackgroundTransparency = 0.06,
				BorderSizePixel = 0,
				ZIndex = 12,
			}, plot)
			corner(tip, 9)
			stroke(tip, C.borderFocus, 1, 0.15)
			Util.padding(tip, 6, 8, 6, 8)

			label({
				Size = UDim2.new(1, 0, 0, 11),
				Text = tostring(activeItem.Period or activeItem.Label or ""),
				TextSize = 8,
				Font = Theme.Fonts.Regular,
				TextColor3 = C.secondary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 13,
			}, tip)

			local function tipRow(y, dotColor, name, val)
				local dot = create("Frame", {
					Position = UDim2.fromOffset(0, y + 3),
					Size = UDim2.fromOffset(5, 5),
					BackgroundColor3 = dotColor,
					BorderSizePixel = 0,
					ZIndex = 13,
				}, tip)
				corner(dot, 99)
				label({
					Position = UDim2.fromOffset(9, y),
					Size = UDim2.new(0.54, -9, 0, 12),
					Text = name,
					TextSize = 8,
					Font = Theme.Fonts.Regular,
					TextColor3 = C.textSoft,
					ZIndex = 13,
				}, tip)
				label({
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, y),
					Size = UDim2.new(0.46, 0, 0, 12),
					Text = formatNum(val),
					TextSize = 8,
					Font = Theme.Fonts.Bold,
					TextColor3 = C.text,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 13,
				}, tip)
			end

			tipRow(15, C.accentLight, inflowLabel, activeItem.InflowText or activeItem.Inflow or 0)
			tipRow(28, Color3.fromHex("#5B21B6"), outflowLabel, activeItem.OutflowText or activeItem.Outflow or 0)
		end
	end

	local api = { Instance = root }
	function api:SetData(data, selectedIdx, labels)
		items = data or {}
		if selectedIdx then
			activeIndex = selectedIdx
		end
		if type(labels) == "table" then
			inflowLabel = labels[1] or inflowLabel
			outflowLabel = labels[2] or outflowLabel
		end
		render()
	end
	function api:SelectIndex(idx)
		activeIndex = idx or 1
		render()
	end
	return api
end

-- 9. Electric-violet gradient area line chart (Apple Inc. / Stock / Traffic card)
function Charts.AreaLine(parent, size, position)
	local root = create("Frame", {
		Name = "AreaLineChart",
		Position = position or UDim2.new(0, 0, 0, 44),
		Size = size or UDim2.new(1, 0, 1, -92),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
	}, parent)

	local lastValues = { 18, 22, 19, 28, 31, 26, 38, 44, 41, 56, 62, 58, 72, 68, 76, 82, 70, 52, 48, 54, 46, 40, 49, 44 }
	local strokeColor = C.accentBright
	local fillTop = C.accent
	local fillBot = C.card

	local function render()
		Util.clearChildren(root, false)
		local vals = lastValues
		local count = #vals
		if count < 2 then
			return
		end
		local w = (root.AbsoluteSize and root.AbsoluteSize.X > 24) and root.AbsoluteSize.X or 280
		local h = (root.AbsoluteSize and root.AbsoluteSize.Y > 12) and root.AbsoluteSize.Y or 86

		local minV, maxV = vals[1], vals[1]
		for i = 2, count do
			if vals[i] < minV then
				minV = vals[i]
			end
			if vals[i] > maxV then
				maxV = vals[i]
			end
		end
		local span = math.max(0.001, maxV - minV)

		-- Dense vertical gradient slices under curve for smooth area fill
		local slices = math.max(count - 1, 24)
		for s = 1, slices do
			local t = (s - 0.5) / slices
			local fIdx = 1 + t * (count - 1)
			local i0 = math.floor(fIdx)
			local i1 = math.min(count, i0 + 1)
			local frac = fIdx - i0
			local interp = vals[i0] + (vals[i1] - vals[i0]) * frac
			local norm = (interp - minV) / span
			local y = (h - 6) - norm * (h - 14)
			local barH = math.max(2, h - y)

			local col = create("Frame", {
				Name = "Fill_" .. s,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new((s - 1) / slices, 0, 1, 0),
				Size = UDim2.new(1 / slices, 1, 0, barH),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, root)
			create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, strokeColor),
					ColorSequenceKeypoint.new(0.45, fillTop),
					ColorSequenceKeypoint.new(1, fillBot),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.42),
					NumberSequenceKeypoint.new(0.55, 0.78),
					NumberSequenceKeypoint.new(1, 0.98),
				}),
			}, col)
		end

		-- Crisp glowing polyline across the peak edge
		local prevX, prevY
		for i = 1, count do
			local t = (i - 1) / (count - 1)
			local x = t * w
			local norm = (vals[i] - minV) / span
			local y = (h - 6) - norm * (h - 14)
			if prevX then
				Util.line(root, prevX, prevY, x, y, 2.0, strokeColor, 0.02, 5)
			end
			prevX, prevY = x, y
		end
	end

	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if root.Parent then
			render()
		end
	end)

	local api = { Instance = root }
	function api:SetValues(values, color)
		if type(values) == "table" and #values >= 2 then
			lastValues = values
		end
		if color then
			strokeColor = color
			fillTop = color
		end
		render()
	end
	return api
end

-- 10. Gapped segmented luminous violet ring donut (May, 2023 / Expenses card)
function Charts.SegmentedDonut(parent, diameter, thickness, position, bgColor)
	diameter = diameter or 122
	thickness = thickness or 11
	bgColor = bgColor or C.card

	local root = create("Frame", {
		Name = "SegmentedDonutChart",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(diameter, diameter),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, parent)

	local ringCount = 72
	local radius = (diameter - thickness) * 0.5
	local cx = diameter * 0.5
	local cy = diameter * 0.5
	local stepRad = (math.pi * 2) / ringCount
	local arcW = (radius * stepRad) + 1.4

	local ringBars = {}
	for i = 1, ringCount do
		local angleRad = ((i - 1) / ringCount) * math.pi * 2 - math.pi * 0.5
		local px = cx + math.cos(angleRad) * radius
		local py = cy + math.sin(angleRad) * radius
		local bar = create("Frame", {
			Name = "Arc_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(px, py),
			Size = UDim2.fromOffset(thickness, arcW),
			Rotation = math.deg(angleRad),
			BackgroundColor3 = C.cardSecondary,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, root)
		corner(bar, 2)
		ringBars[i] = bar
	end

	local innerSize = diameter - thickness * 2 + 2
	local inner = create("Frame", {
		Name = "InnerHole",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(innerSize, innerSize),
		BackgroundColor3 = bgColor,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, root)
	corner(inner, 999)

	local subLabel = label({
		Name = "Subtitle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -10),
		Size = UDim2.new(1, -12, 0, 14),
		Text = "Total",
		TextSize = 10,
		Font = Theme.Fonts.Regular,
		TextColor3 = C.secondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	}, inner)

	local valLabel = label({
		Name = "Value",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 8),
		Size = UDim2.new(1, -8, 0, 22),
		Text = "$0",
		TextSize = 16,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	}, inner)

	local defaultPalette = {
		C.accentLight,
		C.accentBright,
		C.accent,
		Color3.fromHex("#7C3AED"),
		Color3.fromHex("#5B21B6"),
		Color3.fromHex("#3D1E75"),
	}

	local api = { Instance = root, ValueLabel = valLabel, SubtitleLabel = subLabel }
	function api:SetData(subtitle, value, segDefs)
		subLabel.Text = tostring(subtitle or "")
		valLabel.Text = tostring(value or "")
		segDefs = segDefs or {
			{ ratio = 22, color = defaultPalette[1] },
			{ ratio = 18, color = defaultPalette[2] },
			{ ratio = 18, color = defaultPalette[3] },
			{ ratio = 16, color = defaultPalette[4] },
			{ ratio = 14, color = defaultPalette[5] },
			{ ratio = 12, color = defaultPalette[6] },
		}
		local total = 0
		for _, def in segDefs do
			total += math.max(0, def.ratio or 0)
		end
		if total <= 0 then
			for _, bar in ringBars do
				bar.BackgroundTransparency = 0.8
			end
			return
		end

		local gapBars = #segDefs > 1 and 1.4 or 0
		local usable = math.max(1, ringCount - gapBars * #segDefs)
		local cursor = 0
		local ranges = {}
		for idx, def in segDefs do
			local span = (math.max(0, def.ratio or 0) / total) * usable
			local s = cursor + 1
			local e = cursor + span
			table.insert(ranges, {
				s = s,
				e = e,
				color = def.color or defaultPalette[((idx - 1) % #defaultPalette) + 1],
			})
			cursor = e + gapBars
		end

		for i, bar in ringBars do
			local chosen = nil
			for _, r in ranges do
				if i >= r.s and i <= r.e then
					chosen = r.color
					break
				end
			end
			if chosen then
				bar.BackgroundColor3 = chosen
				bar.BackgroundTransparency = 0
			else
				bar.BackgroundColor3 = bgColor
				bar.BackgroundTransparency = 1
			end
		end
	end

	return api
end

return Charts
