local Util = require(script.Parent.Util)

local Icons = {}

Icons.Shapes = {
	list = { { 10, 5, 14, 2, "f", 1 }, { 10, 10, 14, 2, "f", 1 }, { 10, 15, 14, 2, "f", 1 } },
	archive = { { 10, 6, 16, 4, "o", 1 }, { 10, 13, 14, 8, "o", 2 }, { 10, 12, 4, 2, "f", 1 } },
	circle = { { 10, 10, 15, 15, "o", 8 } },
	half = { { 10, 10, 15, 15, "o", 8 }, { 10, 10, 7, 7, "f", 4 } },
	dot = { { 10, 10, 8, 8, "f", 4 } },
	tick = { { 7, 11, 5, 2, "f", 1, 45 }, { 12.5, 9.5, 10, 2, "f", 1, -50 } },
	checkcircle = { { 10, 10, 16, 16, "o", 8 }, { 8, 11, 4, 2, "f", 1, 45 }, { 11.5, 9.5, 7, 2, "f", 1, -50 } },
	shield = { { 10, 10, 14, 15, "o", 5 }, { 8.5, 11, 3.5, 2, "f", 1, 45 }, { 11.5, 9.5, 7, 2, "f", 1, -50 } },
	home = { { 10, 13, 12, 8, "o", 2 }, { 6.5, 6.5, 9, 2, "f", 1, -40 }, { 13.5, 6.5, 9, 2, "f", 1, 40 } },
	bot = { { 10, 11, 14, 10, "o", 3 }, { 7.5, 11, 3, 3, "f", 2 }, { 12.5, 11, 3, 3, "f", 2 }, { 10, 4, 2, 3, "f", 1 } },
	inbox = { { 10, 10, 15, 15, "o", 3 }, { 10, 11.5, 14, 2, "f", 0 } },
	bed = { { 10, 14, 16, 2, "f", 1 }, { 3.5, 10.5, 2, 9, "f", 1 }, { 7, 10, 5, 3, "o", 1.5 }, { 14, 10, 8, 4, "o", 1.5 } },
	exit = { { 7, 10, 10, 15, "o", 2 }, { 12, 10, 9, 2, "f", 1 }, { 15.5, 7.5, 5, 2, "f", 1, 45 }, { 15.5, 12.5, 5, 2, "f", 1, -45 } },
	history = { { 10, 10, 15, 15, "o", 8 }, { 10, 8, 2, 6, "f", 1 }, { 12, 11, 5, 2, "f", 1 } },
	books = { { 5, 10, 3, 14, "o", 1 }, { 10, 10, 3, 14, "o", 1 }, { 15, 10, 3, 14, "o", 1, 14 } },
	users = { { 7.5, 7, 6, 6, "o", 3 }, { 7.5, 15.5, 10, 5, "o", 2.5 }, { 14.5, 8.5, 4, 4, "o", 2 } },
	alert = { { 10, 10, 15, 15, "o", 8 }, { 10, 8, 2, 5, "f", 1 }, { 10, 13.5, 2, 2, "f", 1 } },
	pulse = { { 10, 10, 16, 16, "o", 5 }, { 10, 10, 12, 2, "f", 1 }, { 10, 9, 2, 7, "f", 1 } },
	scissors = { { 6, 14.5, 5, 5, "o", 3 }, { 14, 14.5, 5, 5, "o", 3 }, { 8.5, 8, 2, 11, "f", 1, -30 }, { 11.5, 8, 2, 11, "f", 1, 30 } },
	smile = { { 10, 10, 15, 15, "o", 8 }, { 7.5, 8.5, 2, 2, "f", 1 }, { 12.5, 8.5, 2, 2, "f", 1 }, { 10, 13, 6, 2, "f", 1 } },
	pill = { { 10, 10, 17, 8, "o", 4, -45 }, { 10, 10, 2, 8, "f", 0, 45 } },
	plus = { { 10, 10, 12, 2, "f", 1 }, { 10, 10, 2, 12, "f", 1 } },
	chevup = { { 7.5, 10, 8, 2, "f", 1, -45 }, { 12.5, 10, 8, 2, "f", 1, 45 } },
	chevdown = { { 7.5, 10, 8, 2, "f", 1, 45 }, { 12.5, 10, 8, 2, "f", 1, -45 } },
	chevright = { { 9, 7.5, 8, 2, "f", 1, 45 }, { 9, 12.5, 8, 2, "f", 1, -45 } },
	close = { { 10, 10, 14, 2, "f", 1, 45 }, { 10, 10, 14, 2, "f", 1, -45 } },
	logo = { { 10, 10, 16, 16, "o", 8 }, { 10, 10, 6, 6, "f", 3 } },
	settings = { { 10, 5, 14, 2, "f", 1 }, { 10, 10, 14, 2, "f", 1 }, { 10, 15, 14, 2, "f", 1 }, { 6, 5, 4, 4, "f", 2 }, { 13, 10, 4, 4, "f", 2 }, { 7, 15, 4, 4, "f", 2 } },
	star = { { 10, 10, 10, 10, "o", 2, 0 }, { 10, 10, 10, 10, "o", 2, 45 } },
}

Icons.Images = {}

function Icons.Register(name, definition)
	if type(definition) == "string" or (type(definition) == "table" and definition.Image) then
		Icons.Images[name] = definition
	else
		Icons.Shapes[name] = definition
	end
end

function Icons.create(parent, key, px, color, position)
	local holder = Util.create("Frame", {
		Name = "Icon_" .. key,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(px, px),
		BackgroundTransparency = 1,
	}, parent)

	local parts = {}
	local custom = Icons.Images[key]

	if custom then
		local definition = type(custom) == "table" and custom or { Image = custom }
		local image = Util.create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = definition.Image,
			ImageColor3 = color,
			ScaleType = Enum.ScaleType.Fit,
		}, holder)
		if definition.RectOffset then
			image.ImageRectOffset = definition.RectOffset
			image.ImageRectSize = definition.RectSize or Vector2.new(48, 48)
		end
		parts[1] = { instance = image, property = "ImageColor3" }
	else
		local canvas = Util.create("Frame", {
			Name = "Canvas",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
		}, holder)
		Util.create("UIScale", { Scale = px / 20 }, canvas)

		for _, spec in Icons.Shapes[key] or Icons.Shapes.dot do
			local shape = Util.create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(spec[1], spec[2]),
				Size = UDim2.fromOffset(spec[3], spec[4]),
				Rotation = spec[7] or 0,
				BorderSizePixel = 0,
				BackgroundColor3 = color,
				BackgroundTransparency = spec[5] == "f" and 0 or 1,
			}, canvas)
			Util.corner(shape, spec[6] or 0)
			if spec[5] == "f" then
				parts[#parts + 1] = { instance = shape, property = "BackgroundColor3" }
			else
				local stroke = Util.stroke(shape, color, 1.6, 0)
				parts[#parts + 1] = { instance = stroke, property = "Color" }
			end
		end
	end

	local icon = { holder = holder }

	function icon.setColor(newColor, info)
		for _, part in parts do
			Util.tween(part.instance, info, { [part.property] = newColor })
		end
	end

	return icon
end

return Icons
