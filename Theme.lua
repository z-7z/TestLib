local Theme = {}

Theme.Colors = {
	-- Exact Lunor Hub reference palette
	mainBackground = Color3.fromHex("#080808"),
	window = Color3.fromHex("#0B0B0B"),
	background = Color3.fromHex("#0B0B0B"),
	sidebar = Color3.fromHex("#101010"),
	panel = Color3.fromHex("#0B0B0B"),
	card = Color3.fromHex("#151515"),
	cardSecondary = Color3.fromHex("#191919"),
	cardHover = Color3.fromHex("#1E1E1E"),
	selected = Color3.fromHex("#2A2A2A"),
	hover = Color3.fromHex("#1C1C1C"),
	navActive = Color3.fromHex("#4C4C4C"),
	navActiveBorder = Color3.fromHex("#646464"),
	navInactive = Color3.fromHex("#161616"),
	border = Color3.fromHex("#242424"),
	borderSubtle = Color3.fromHex("#1E1E1E"),
	borderFocus = Color3.fromHex("#3A3A3A"),

	-- Typography
	text = Color3.fromHex("#F2F2F2"),
	textSoft = Color3.fromHex("#C8C8C8"),
	secondary = Color3.fromHex("#858585"),
	muted = Color3.fromHex("#555555"),

	-- Accents
	accent = Color3.fromHex("#3478F6"),
	blue = Color3.fromHex("#3478F6"),
	green = Color3.fromHex("#35D878"),
	red = Color3.fromHex("#F16D79"),
	yellow = Color3.fromHex("#EBCB48"),
	amber = Color3.fromHex("#E59B3E"),

	-- Tinted surfaces for status pills & charts
	blueTrack = Color3.fromHex("#1A2740"),
	blueDeep = Color3.fromHex("#163161"),
	blueTint = Color3.fromHex("#13223D"),
	greenTrack = Color3.fromHex("#14281D"),
	greenTint = Color3.fromHex("#12291C"),
	redTint = Color3.fromHex("#2C161A"),
	yellowTint = Color3.fromHex("#2B2512"),

	-- Semantic aliases (preserved for library compatibility)
	danger = Color3.fromHex("#F16D79"),
	success = Color3.fromHex("#35D878"),
	warning = Color3.fromHex("#EBCB48"),
	white = Color3.fromHex("#F2F2F2"),
	pureWhite = Color3.fromHex("#FFFFFF"),
	black = Color3.fromHex("#080808"),
}

Theme.Syntax = {
	keyword = "#3478F6",
	builtin = "#EBCB48",
	boolean = "#F16D79",
	string = "#35D878",
	number = "#EBCB48",
	comment = "#555555",
	operator = "#A8B2C1",
	func = "#8AB4F8",
	plain = "#F2F2F2",
}

Theme.Fonts = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	SemiBold = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Code = Enum.Font.Code,
}

Theme.Radius = {
	Window = 24,
	Sidebar = 32,
	Card = 18,
	SubCard = 14,
	Control = 10,
	Badge = 6,
	Pill = 999,
}

Theme.Tween = {
	Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

Theme.Sizes = {
	WindowWidth = 1160,
	WindowHeight = 836,
	OuterPad = 14,
	Nav = 64,
	Sidebar = 236,
	Topbar = 54,
	Row = 38,
	Gap = 12,
}

return Theme
