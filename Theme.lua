local Theme = {}

Theme.Colors = {
	-- Modern dark obsidian + glass card palette
	mainBackground = Color3.fromHex("#050507"),
	window = Color3.fromHex("#09090C"),
	background = Color3.fromHex("#09090C"),
	sidebar = Color3.fromHex("#0E0E12"),
	sidebarSecondary = Color3.fromHex("#0B0B0F"),
	panel = Color3.fromHex("#09090C"),
	card = Color3.fromHex("#101015"),
	cardSecondary = Color3.fromHex("#16161D"),
	cardHover = Color3.fromHex("#1D1D26"),
	cardGlass = Color3.fromHex("#252530"),
	selected = Color3.fromHex("#262630"),
	hover = Color3.fromHex("#181820"),
	navActive = Color3.fromHex("#2A2A36"),
	navActiveBorder = Color3.fromHex("#464658"),
	navInactive = Color3.fromHex("#15151C"),
	border = Color3.fromHex("#21212B"),
	borderSubtle = Color3.fromHex("#191922"),
	borderFocus = Color3.fromHex("#3C3C4E"),

	-- Typography
	text = Color3.fromHex("#F5F5F7"),
	textSoft = Color3.fromHex("#CFCFD8"),
	secondary = Color3.fromHex("#8C8C9A"),
	muted = Color3.fromHex("#585866"),

	-- Signature Electric Violet & Aurora Glow accents
	accent = Color3.fromHex("#8B5CF6"),
	accentBright = Color3.fromHex("#A855F7"),
	accentLight = Color3.fromHex("#C084FC"),
	accentDeep = Color3.fromHex("#5B21B6"),
	accentTrack = Color3.fromHex("#1F1636"),
	accentPillBg = Color3.fromHex("#23153C"),
	violet = Color3.fromHex("#8B5CF6"),
	violetPillBg = Color3.fromHex("#23153C"),
	magenta = Color3.fromHex("#D85AD1"),
	pink = Color3.fromHex("#EC5CD8"),
	pinkPillBg = Color3.fromHex("#311530"),
	peach = Color3.fromHex("#F7B6A2"),
	blush = Color3.fromHex("#FFE1D4"),

	-- Semantic tones (backwards compatible)
	blue = Color3.fromHex("#3478F6"),
	blueTrack = Color3.fromHex("#1B2840"),
	bluePillBg = Color3.fromHex("#13233E"),
	green = Color3.fromHex("#35D878"),
	greenTrack = Color3.fromHex("#112419"),
	greenPillBg = Color3.fromHex("#10291B"),
	red = Color3.fromHex("#F16D79"),
	redPillBg = Color3.fromHex("#2E1519"),
	yellow = Color3.fromHex("#EBCB48"),
	yellowPillBg = Color3.fromHex("#2A2411"),
	amber = Color3.fromHex("#E59B3E"),

	-- Legacy semantic aliases (used by Elements & Notify)
	danger = Color3.fromHex("#F16D79"),
	success = Color3.fromHex("#35D878"),
	white = Color3.fromHex("#F5F5F7"),
	pureWhite = Color3.fromHex("#FFFFFF"),
	black = Color3.fromHex("#09090C"),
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
	HeroCard = 22,
	Card = 20,
	SubCard = 13,
	Row = 10,
	Control = 9,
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
