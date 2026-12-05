local Theme = {}

Theme.Colors = {
	background = Color3.fromHex("#080808"),
	sidebar = Color3.fromHex("#090909"),
	panel = Color3.fromHex("#111111"),
	card = Color3.fromHex("#202020"),
	cardSecondary = Color3.fromHex("#191919"),
	cardHover = Color3.fromHex("#262626"),
	selected = Color3.fromHex("#303030"),
	hover = Color3.fromHex("#151515"),
	text = Color3.fromHex("#F2F2F2"),
	textSoft = Color3.fromHex("#B8B8B8"),
	secondary = Color3.fromHex("#858585"),
	muted = Color3.fromHex("#4E4E4E"),
	accent = Color3.fromHex("#FFB52E"),
	border = Color3.fromHex("#242424"),
	danger = Color3.fromHex("#D9534F"),
	success = Color3.fromHex("#4CAF50"),
	white = Color3.fromHex("#FFFFFF"),
	black = Color3.fromHex("#0A0A0A"),
}

Theme.Tween = {
	Fast = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

Theme.Sizes = {
	Nav = 76,
	Sidebar = 260,
	Topbar = 52,
	Row = 38,
	StandaloneWidth = 336,
	StandaloneHeight = 640,
}

function Theme.Apply(overrides)
	if type(overrides) ~= "table" then
		return
	end
	for key, value in overrides do
		if typeof(value) == "Color3" then
			Theme.Colors[key] = value
		elseif type(value) == "string" and string.sub(value, 1, 1) == "#" then
			Theme.Colors[key] = Color3.fromHex(value)
		end
	end
end

return Theme
