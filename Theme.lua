local Theme = {}

Theme.Colors = {
	-- Pure neutral OLED carbon & monochrome glass palette (zero navy/purple surface cast)
	mainBackground = Color3.fromHex("#040404"),
	window = Color3.fromHex("#080808"),
	background = Color3.fromHex("#080808"),
	sidebar = Color3.fromHex("#0C0C0C"),
	sidebarSecondary = Color3.fromHex("#0A0A0A"),
	panel = Color3.fromHex("#080808"),
	card = Color3.fromHex("#111111"),
	cardSecondary = Color3.fromHex("#161616"),
	cardHover = Color3.fromHex("#1C1C1C"),
	cardGlass = Color3.fromHex("#202020"),
	selected = Color3.fromHex("#242424"),
	hover = Color3.fromHex("#171717"),
	navActive = Color3.fromHex("#202020"),
	navActiveBorder = Color3.fromHex("#3A3A3A"),
	navInactive = Color3.fromHex("#121212"),
	border = Color3.fromHex("#222222"),
	borderSubtle = Color3.fromHex("#191919"),
	borderFocus = Color3.fromHex("#3A3A3A"),

	-- Typography (true crisp neutral greys)
	text = Color3.fromHex("#F5F5F5"),
	textSoft = Color3.fromHex("#D0D0D0"),
	secondary = Color3.fromHex("#8A8A8A"),
	muted = Color3.fromHex("#565656"),

	-- Signature Electric Violet & Aurora Glow accents (used for highlights & photo bento charts)
	accent = Color3.fromHex("#8B5CF6"),
	accentBright = Color3.fromHex("#A855F7"),
	accentLight = Color3.fromHex("#C084FC"),
	accentDeep = Color3.fromHex("#5B21B6"),
	accentTrack = Color3.fromHex("#1E1E1E"),
	accentPillBg = Color3.fromHex("#1D1629"),
	violet = Color3.fromHex("#8B5CF6"),
	violetPillBg = Color3.fromHex("#1D1629"),
	magenta = Color3.fromHex("#D85AD1"),
	pink = Color3.fromHex("#EC5CD8"),
	pinkPillBg = Color3.fromHex("#2B162A"),
	peach = Color3.fromHex("#F7B6A2"),
	blush = Color3.fromHex("#FFE1D4"),

	-- Semantic tones (backwards compatible)
	blue = Color3.fromHex("#3478F6"),
	blueTrack = Color3.fromHex("#1B2433"),
	bluePillBg = Color3.fromHex("#131F32"),
	green = Color3.fromHex("#35D878"),
	greenTrack = Color3.fromHex("#132118"),
	greenPillBg = Color3.fromHex("#102418"),
	red = Color3.fromHex("#F16D79"),
	redPillBg = Color3.fromHex("#291518"),
	yellow = Color3.fromHex("#EBCB48"),
	yellowPillBg = Color3.fromHex("#262111"),
	amber = Color3.fromHex("#E59B3E"),

	-- Legacy semantic aliases (used by Elements & Notify)
	danger = Color3.fromHex("#F16D79"),
	success = Color3.fromHex("#35D878"),
	white = Color3.fromHex("#F5F5F5"),
	pureWhite = Color3.fromHex("#FFFFFF"),
	black = Color3.fromHex("#080808"),
}

Theme.Fonts = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Mono = Enum.Font.Code,
}

Theme.Radius = {
	Window = 22,
	Sidebar = 20,
	HeroCard = 22,
	Card = 18,
	SubCard = 12,
	Row = 10,
	Control = 8,
	Pill = 999,
}

Theme.Tween = {
	Fast = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.38, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	Spring = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Bounce = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

Theme.Sizes = {
	Nav = 58,
	Sidebar = 216,
	OuterPad = 12,
	Gap = 10,
	Topbar = 50,
	Row = 36,
	StandaloneWidth = 310,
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
