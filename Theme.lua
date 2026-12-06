local Theme = {}

Theme.Colors = {
	-- Modern Lunor dark desktop palette
	mainBackground = Color3.fromHex("#080808"),
	window = Color3.fromHex("#0B0B0B"),
	background = Color3.fromHex("#0B0B0B"),
	sidebar = Color3.fromHex("#101010"),
	sidebarSecondary = Color3.fromHex("#0E0E0E"),
	panel = Color3.fromHex("#0B0B0B"),
	card = Color3.fromHex("#151515"),
	cardSecondary = Color3.fromHex("#191919"),
	cardHover = Color3.fromHex("#1E1E1E"),
	selected = Color3.fromHex("#282828"),
	hover = Color3.fromHex("#1A1A1A"),
	navActive = Color3.fromHex("#4C4C4C"),
	navActiveBorder = Color3.fromHex("#646464"),
	navInactive = Color3.fromHex("#161616"),
	border = Color3.fromHex("#242424"),
	borderSubtle = Color3.fromHex("#1D1D1D"),
	borderFocus = Color3.fromHex("#3A3A3A"),

	-- Typography
	text = Color3.fromHex("#F2F2F2"),
	textSoft = Color3.fromHex("#C8C8C8"),
	secondary = Color3.fromHex("#858585"),
	muted = Color3.fromHex("#555555"),

	-- Accents & semantic tones
	accent = Color3.fromHex("#3478F6"),
	blue = Color3.fromHex("#3478F6"),
	blueTrack = Color3.fromHex("#1B2840"),
	bluePillBg = Color3.fromHex("#13233E"),
	green = Color3.fromHex("#35D878"),
	greenTrack = Color3.fromHex("#112419"),
	greenPillBg = Color3.fromHex("#10291B"),
	red = Color3.fromHex("#F16D79"),
	redPillBg = Color3.fromHex("#2E1519"),
	yellow = Color3.fromHex("#EBCB48"),
	yellowPillBg = Color3.fromHex("#2C2612"),
	amber = Color3.fromHex("#E59B3E"),

	-- Legacy semantic aliases (used by Elements & Notify)
	danger = Color3.fromHex("#F16D79"),
	success = Color3.fromHex("#35D878"),
	white = Color3.fromHex("#F2F2F2"),
	pureWhite = Color3.fromHex("#FFFFFF"),
	black = Color3.fromHex("#0A0A0A"),
}

Theme.Fonts = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Mono = Enum.Font.Code,
}

Theme.Radius = {
	Window = 22,
	Sidebar = 30,
	Card = 18,
	SubCard = 12,
	Row = 10,
	Control = 8,
	Pill = 999,
}

Theme.Tween = {
	Fast = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

Theme.Sizes = {
	Nav = 64,
	Sidebar = 236,
	OuterPad = 14,
	Gap = 12,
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
