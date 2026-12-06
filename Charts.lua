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
		BackgroundColor3 = C.blueTrack,
		BorderSizePixel = 0,
	}, root)
	corner(track, 6)

	local fill = create("Frame", {
		Name = "Fill",
		Size = UDim2.new(0.65, -2, 1, 0),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, root)
	corner(fill, 6)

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
			local ratio = math.clamp(v / maxVal, 0.18, 1)
			local col = create("Frame", {
				Name = "Col_" .. i,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale((i - 1) / count, 1),
				Size = UDim2.new(1 / count, 1, ratio, 0),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
			}, root)
			create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, C.blue),
					ColorSequenceKeypoint.new(0.28, Color3.fromHex("#1F4B99")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#0E1D38")),
				}),
			}, col)
			create("Frame", {
				Name = "Cap",
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = C.blue,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, col)
		end
	end
	return api
end

return Charts
