-- Pure-Instance Floating Daily Streak Overlay GUI (zero external images, zero app background)
-- Inspired by modern OLED streak celebration overlays: floats cleanly directly over gameplay
-- with a layered animated glowing flame, radial light aura, light rays, shockwave rings,
-- rising ember sparks, count-up spring animation, pure-OLED-black weekly pill card & Continue pill.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local create, tween, corner, stroke, padding, label =
	Util.create, Util.tween, Util.corner, Util.stroke, Util.padding, Util.label

local C = Theme.Colors
local F = Theme.Fonts
local T = Theme.Tween

local Streak = {}

-- 5 curated volumetric flame palettes (default "fire" matches classic blazing crimson-orange-gold)
Streak.Themes = {
	fire = {
		auraOuter = Color3.fromHex("#FF2200"),
		auraMid = Color3.fromHex("#FF4500"),
		auraInner = Color3.fromHex("#FF7B1F"),
		auraHot = Color3.fromHex("#FFC266"),
		rayColor = Color3.fromHex("#FF4E1A"),
		outerTop = Color3.fromHex("#FFAD42"),
		outerMid = Color3.fromHex("#FF4D1A"),
		outerBot = Color3.fromHex("#D91D0B"),
		midTop = Color3.fromHex("#FFE596"),
		midMid = Color3.fromHex("#FF9C2A"),
		midBot = Color3.fromHex("#FF4D14"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#FFF3D1"),
		coreBot = Color3.fromHex("#FFC978"),
		numTop = Color3.fromHex("#FF8A47"),
		numMid = Color3.fromHex("#FF471F"),
		numBot = Color3.fromHex("#E0260B"),
		subtitle = Color3.fromHex("#FF5E2B"),
		trackL = Color3.fromHex("#2B0E09"),
		trackR = Color3.fromHex("#57180C"),
		trackStroke = Color3.fromHex("#FF4D1F"),
		activeTop = Color3.fromHex("#FF7D3B"),
		activeBot = Color3.fromHex("#F02E14"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#FFE394"),
			Color3.fromHex("#FF9E30"),
			Color3.fromHex("#FF511A"),
		},
		ringColor = Color3.fromHex("#FF6E30"),
	},
	violet = {
		auraOuter = Color3.fromHex("#6D28D9"),
		auraMid = Color3.fromHex("#9333EA"),
		auraInner = Color3.fromHex("#C084FC"),
		auraHot = Color3.fromHex("#F5D0FE"),
		rayColor = Color3.fromHex("#A855F7"),
		outerTop = Color3.fromHex("#F0ABFC"),
		outerMid = Color3.fromHex("#A855F7"),
		outerBot = Color3.fromHex("#5B21B6"),
		midTop = Color3.fromHex("#FAE8FF"),
		midMid = Color3.fromHex("#D946EF"),
		midBot = Color3.fromHex("#7E22CE"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#FAF5FF"),
		coreBot = Color3.fromHex("#E9D5FF"),
		numTop = Color3.fromHex("#E879F9"),
		numMid = Color3.fromHex("#A855F7"),
		numBot = Color3.fromHex("#7C3AED"),
		subtitle = Color3.fromHex("#C084FC"),
		trackL = Color3.fromHex("#1A0B2E"),
		trackR = Color3.fromHex("#3B1464"),
		trackStroke = Color3.fromHex("#A855F7"),
		activeTop = Color3.fromHex("#D946EF"),
		activeBot = Color3.fromHex("#7C3AED"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#F5D0FE"),
			Color3.fromHex("#C084FC"),
			Color3.fromHex("#9333EA"),
		},
		ringColor = Color3.fromHex("#C084FC"),
	},
	cyan = {
		auraOuter = Color3.fromHex("#0369A1"),
		auraMid = Color3.fromHex("#0EA5E9"),
		auraInner = Color3.fromHex("#38BDF8"),
		auraHot = Color3.fromHex("#BAE6FD"),
		rayColor = Color3.fromHex("#22D3EE"),
		outerTop = Color3.fromHex("#A5F3FC"),
		outerMid = Color3.fromHex("#0EA5E9"),
		outerBot = Color3.fromHex("#075985"),
		midTop = Color3.fromHex("#ECFEFF"),
		midMid = Color3.fromHex("#38BDF8"),
		midBot = Color3.fromHex("#0284C7"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#F0F9FF"),
		coreBot = Color3.fromHex("#BAE6FD"),
		numTop = Color3.fromHex("#67E8F9"),
		numMid = Color3.fromHex("#38BDF8"),
		numBot = Color3.fromHex("#0284C7"),
		subtitle = Color3.fromHex("#38BDF8"),
		trackL = Color3.fromHex("#061E2B"),
		trackR = Color3.fromHex("#0B3B54"),
		trackStroke = Color3.fromHex("#38BDF8"),
		activeTop = Color3.fromHex("#38BDF8"),
		activeBot = Color3.fromHex("#0284C7"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#CFFAFE"),
			Color3.fromHex("#38BDF8"),
			Color3.fromHex("#0EA5E9"),
		},
		ringColor = Color3.fromHex("#38BDF8"),
	},
	emerald = {
		auraOuter = Color3.fromHex("#047857"),
		auraMid = Color3.fromHex("#10B981"),
		auraInner = Color3.fromHex("#34D399"),
		auraHot = Color3.fromHex("#A7F3D0"),
		rayColor = Color3.fromHex("#10B981"),
		outerTop = Color3.fromHex("#A7F3D0"),
		outerMid = Color3.fromHex("#10B981"),
		outerBot = Color3.fromHex("#065F46"),
		midTop = Color3.fromHex("#ECFDF5"),
		midMid = Color3.fromHex("#34D399"),
		midBot = Color3.fromHex("#059669"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#ECFDF5"),
		coreBot = Color3.fromHex("#A7F3D0"),
		numTop = Color3.fromHex("#6EE7B7"),
		numMid = Color3.fromHex("#34D399"),
		numBot = Color3.fromHex("#059669"),
		subtitle = Color3.fromHex("#34D399"),
		trackL = Color3.fromHex("#052218"),
		trackR = Color3.fromHex("#0B4330"),
		trackStroke = Color3.fromHex("#34D399"),
		activeTop = Color3.fromHex("#34D399"),
		activeBot = Color3.fromHex("#059669"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#D1FAE5"),
			Color3.fromHex("#34D399"),
			Color3.fromHex("#10B981"),
		},
		ringColor = Color3.fromHex("#34D399"),
	},
	gold = {
		auraOuter = Color3.fromHex("#B45309"),
		auraMid = Color3.fromHex("#F59E0B"),
		auraInner = Color3.fromHex("#FBBF24"),
		auraHot = Color3.fromHex("#FEF08A"),
		rayColor = Color3.fromHex("#F59E0B"),
		outerTop = Color3.fromHex("#FEF08A"),
		outerMid = Color3.fromHex("#F59E0B"),
		outerBot = Color3.fromHex("#B45309"),
		midTop = Color3.fromHex("#FEFCE8"),
		midMid = Color3.fromHex("#FCD34D"),
		midBot = Color3.fromHex("#D97706"),
		coreTop = Color3.fromHex("#FFFFFF"),
		coreMid = Color3.fromHex("#FEFCE8"),
		coreBot = Color3.fromHex("#FDE68A"),
		numTop = Color3.fromHex("#FDE047"),
		numMid = Color3.fromHex("#F59E0B"),
		numBot = Color3.fromHex("#D97706"),
		subtitle = Color3.fromHex("#FBBF24"),
		trackL = Color3.fromHex("#261805"),
		trackR = Color3.fromHex("#4D310A"),
		trackStroke = Color3.fromHex("#F59E0B"),
		activeTop = Color3.fromHex("#FBBF24"),
		activeBot = Color3.fromHex("#D97706"),
		sparkColors = {
			Color3.fromHex("#FFFFFF"),
			Color3.fromHex("#FEF08A"),
			Color3.fromHex("#FBBF24"),
			Color3.fromHex("#F59E0B"),
		},
		ringColor = Color3.fromHex("#FBBF24"),
	},
}

-- Pure-Lua Gregorian civil-day serial number (zero dependence on os.time(tbl) quirks)
local function daysFromCivil(y, m, d)
	y = m <= 2 and (y - 1) or y
	local era = math.floor((y >= 0 and y or (y - 399)) / 400)
	local yoe = y - era * 400
	local mp = m > 2 and (m - 3) or (m + 9)
	local doy = math.floor((153 * mp + 2) / 5) + d - 1
	local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
	return era * 146097 + doe - 719468
end

local function civilFromDays(z)
	z = z + 719468
	local era = math.floor((z >= 0 and z or (z - 146096)) / 146097)
	local doe = z - era * 146097
	local yoe = math.floor((doe - math.floor(doe / 1460) + math.floor(doe / 36524) - math.floor(doe / 146096)) / 365)
	local y = yoe + era * 400
	local doy = doe - (365 * yoe + math.floor(yoe / 4) - math.floor(yoe / 100))
	local mp = math.floor((5 * doy + 2) / 153)
	local d = doy - math.floor((153 * mp + 2) / 5) + 1
	local m = mp < 10 and (mp + 3) or (mp - 9)
	y = m <= 2 and (y + 1) or y
	return y, m, d
end

local function formatDateKey(y, m, d)
	return string.format("%04d-%02d-%02d", y, m, d)
end

local function parseDateKey(str)
	if type(str) ~= "string" then
		return nil
	end
	local y, m, d = str:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	if not y then
		return nil
	end
	return daysFromCivil(tonumber(y), tonumber(m), tonumber(d))
end

local function getTodayCivil()
	local ok, t = pcall(os.date, "*t")
	if ok and type(t) == "table" and t.year and t.month and t.day then
		return t.year, t.month, t.day
	end
	return 2026, 12, 6
end

-- Monday = 1 .. Sunday = 7 (1970-01-01 was Thursday = 4)
local function weekdayMon1(serialDay)
	return ((serialDay + 3) % 7) + 1
end

-- Safe storage backend (file system if available, seamless memory fallback in Studio)
local function getMemStore()
	local env = nil
	pcall(function()
		if type(getgenv) == "function" then
			env = getgenv()
		end
	end)
	if type(env) ~= "table" then
		pcall(function()
			if type(shared) == "table" then
				env = shared
			end
		end)
	end
	if type(env) ~= "table" then
		Streak._mem = Streak._mem or {}
		return Streak._mem
	end
	if type(env.__TestLibStreakStore) ~= "table" then
		env.__TestLibStreakStore = {}
	end
	return env.__TestLibStreakStore
end

local function hasFS()
	return type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(isfile) == "function"
		and type(readfile) == "function"
		and type(writefile) == "function"
end

local function sanitizeKey(key)
	local s = tostring(key or "default"):gsub("[^%w_%-]", "_"):gsub("^_+", ""):gsub("_+$", "")
	return s ~= "" and s or "default"
end

local function readRecord(storageKey, folder)
	local k = sanitizeKey(storageKey)
	local dir = tostring(folder or "TestLibStreaks"):gsub("[^%w_%-/]", "_")
	local fp = dir .. "/" .. k .. ".json"
	local mem = getMemStore()
	if hasFS() then
		local ok, raw = pcall(function()
			return isfile(fp) and readfile(fp) or nil
		end)
		if ok and type(raw) == "string" and raw ~= "" then
			local dok, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
			if dok and type(parsed) == "table" then
				mem[k] = parsed
				return parsed
			end
		end
	end
	return type(mem[k]) == "table" and mem[k] or nil
end

local function writeRecord(storageKey, data, folder)
	local k = sanitizeKey(storageKey)
	local dir = tostring(folder or "TestLibStreaks"):gsub("[^%w_%-/]", "_")
	local fp = dir .. "/" .. k .. ".json"
	getMemStore()[k] = data
	if hasFS() then
		pcall(function()
			if not isfolder(dir) then
				makefolder(dir)
			end
			local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
			if ok and type(encoded) == "string" then
				writefile(fp, encoded)
			end
		end)
	end
end

function Streak.GetInfo(storageKey, folder)
	local rec = readRecord(storageKey, folder)
	local y, m, d = getTodayCivil()
	local todayStr = formatDateKey(y, m, d)
	local todaySerial = daysFromCivil(y, m, d)
	if not rec then
		return {
			Streak = 0,
			Best = 0,
			TotalDays = 0,
			LastDate = nil,
			Today = todayStr,
			CheckedInToday = false,
			History = {},
		}
	end
	local lastSerial = parseDateKey(rec.lastDate)
	local activeStreak = tonumber(rec.streak) or 0
	if lastSerial and (todaySerial - lastSerial) > 1 then
		activeStreak = 0
	end
	return {
		Streak = activeStreak,
		Best = math.max(tonumber(rec.best) or 0, activeStreak),
		TotalDays = tonumber(rec.totalDays) or activeStreak,
		LastDate = rec.lastDate,
		Today = todayStr,
		CheckedInToday = rec.lastDate == todayStr,
		History = type(rec.history) == "table" and table.clone(rec.history) or {},
	}
end

function Streak.RecordDaily(storageKey, folder, customTodayStr)
	local y, m, d = getTodayCivil()
	local todayStr = type(customTodayStr) == "string" and customTodayStr or formatDateKey(y, m, d)
	local todaySerial = parseDateKey(todayStr) or daysFromCivil(y, m, d)
	local rec = readRecord(storageKey, folder)

	local prevStreak = 0
	local newStreak = 1
	local best = 1
	local totalDays = 1
	local isNewToday = true
	local broken = false
	local history = {}

	if rec then
		prevStreak = tonumber(rec.streak) or 0
		best = tonumber(rec.best) or prevStreak
		totalDays = tonumber(rec.totalDays) or prevStreak
		if type(rec.history) == "table" then
			for _, dt in ipairs(rec.history) do
				table.insert(history, tostring(dt))
			end
		end
		local lastSerial = parseDateKey(rec.lastDate)
		if rec.lastDate == todayStr then
			newStreak = math.max(1, prevStreak)
			isNewToday = false
		elseif lastSerial and (todaySerial - lastSerial) == 1 then
			newStreak = math.max(1, prevStreak) + 1
			totalDays += 1
			isNewToday = true
		elseif lastSerial and (todaySerial - lastSerial) < 0 then
			-- Clock moved backwards; preserve current streak gracefully
			newStreak = math.max(1, prevStreak)
			isNewToday = false
		else
			newStreak = 1
			totalDays += 1
			broken = prevStreak > 0
			isNewToday = true
		end
	end

	local isNewRecord = newStreak > best or (best == 0 and newStreak == 1)
	best = math.max(best, newStreak)

	-- Keep unique sorted history of last 35 check-in dates
	local seen = {}
	for _, dt in ipairs(history) do
		seen[dt] = true
	end
	if not seen[todayStr] then
		table.insert(history, todayStr)
	end
	table.sort(history)
	while #history > 35 do
		table.remove(history, 1)
	end

	writeRecord(storageKey, {
		streak = newStreak,
		best = best,
		totalDays = totalDays,
		lastDate = todayStr,
		history = history,
	}, folder)

	return {
		Streak = newStreak,
		Previous = isNewToday and prevStreak or newStreak,
		Best = best,
		TotalDays = totalDays,
		LastDate = todayStr,
		Today = todayStr,
		IsNewToday = isNewToday,
		IsNewRecord = isNewRecord,
		Broken = broken,
		History = history,
	}
end

function Streak.Reset(storageKey, folder)
	local k = sanitizeKey(storageKey)
	getMemStore()[k] = nil
	if hasFS() and type(delfile) == "function" then
		local dir = tostring(folder or "TestLibStreaks"):gsub("[^%w_%-/]", "_")
		local fp = dir .. "/" .. k .. ".json"
		pcall(function()
			if isfile(fp) then
				delfile(fp)
			end
		end)
	end
end

-- Pure-Instance crisp checkmark vector (no images / no missing unicode font boxes!)
local function buildCheckmark(parent, size, color, zIndex)
	local holder = create("Frame", {
		Name = "Check",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, parent)
	local shortBar = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.32, 0.58),
		Size = UDim2.fromOffset(math.max(4, math.floor(size * 0.42)), math.max(1.8, size * 0.16)),
		Rotation = 45,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, holder)
	corner(shortBar, 99)
	local longBar = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.62, 0.48),
		Size = UDim2.fromOffset(math.max(6, math.floor(size * 0.72)), math.max(1.8, size * 0.16)),
		Rotation = -48,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, holder)
	corner(longBar, 99)
	return holder
end

-- Pure-Instance mini chevron '>' for Continue pill
local function buildChevronRight(parent, xOffset, size, color, zIndex)
	local holder = create("Frame", {
		Name = "Chevron",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, xOffset, 0.5, 0),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, parent)
	local armLen = math.max(5, math.floor(size * 0.6))
	local thick = math.max(1.6, size * 0.15)
	local topArm = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.34),
		Size = UDim2.fromOffset(armLen, thick),
		Rotation = 42,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, holder)
	corner(topArm, 99)
	local botArm = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.66),
		Size = UDim2.fromOffset(armLen, thick),
		Rotation = -42,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, holder)
	corner(botArm, 99)
	return holder
end

-- Sample a continuous 3-stop Color3 ramp at t in [0, 1] (zero per-slice gradient seams!)
local function sampleRamp3(c0, c1, c2, t)
	t = math.clamp(t, 0, 1)
	if t <= 0.5 then
		return c0:Lerp(c1, t * 2)
	end
	return c1:Lerp(c2, (t - 0.5) * 2)
end

-- Build a silky-smooth parametric teardrop flame lobe using overlapping capsule slices
-- (100% pure Instance, zero external images, zero gradient restart bands, zero scalloped bumps!)
local function addSmoothTeardrop(parentObj, opts)
	local steps = opts.steps or 26
	local baseX = opts.baseX
	local baseY = opts.baseY
	local maxW = opts.maxW
	local height = opts.height
	local sway1 = opts.sway1 or 0
	local sway2 = opts.sway2 or 0
	local cBot = opts.cBot
	local cMid = opts.cMid
	local cTop = opts.cTop
	local z = opts.z or 1
	local trans = opts.trans or 0
	local minTip = opts.minTip or 2.4
	local stepY = height / steps
	local sliceH = math.max(3.6, stepY * 2.35)

	local tipFrame = nil
	-- Rounded lower-belly cap so the bottom curve forms a seamless semicircle (no flat pinch)
	local cap = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(baseX + sway1 * 0.14, baseY - height * 0.14),
		Size = UDim2.fromOffset(maxW * 0.72, math.max(maxW * 0.50, height * 0.28)),
		BackgroundColor3 = sampleRamp3(cBot, cMid, cTop, 0.08),
		BackgroundTransparency = trans,
		BorderSizePixel = 0,
		ZIndex = z,
	}, parentObj)
	corner(cap, 999)

	for i = 1, steps do
		local t = i / steps
		-- Classic sculpted teardrop envelope: plump rounded base, sweeping waist, tapered sharp tip
		local env = math.sin(math.pi * (t ^ 0.54)) * ((1 - t) ^ 0.26)
		local w = math.max(minTip, maxW * env)
		local h = math.min(sliceH, math.max(minTip, w * 0.92 + stepY))
		if i == steps then
			w = minTip
			h = minTip * 1.45
		end
		local cx = baseX + sway1 * math.sin(t * math.pi * 1.12) + sway2 * (t ^ 1.85)
		local cy = baseY - t * height
		-- Solid continuous color sampled along global lobe height -> 100% smooth gradient!
		local col = sampleRamp3(cBot, cMid, cTop, t)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(cx, cy),
			Size = UDim2.fromOffset(w, h),
			BackgroundColor3 = col,
			BackgroundTransparency = trans,
			BorderSizePixel = 0,
			ZIndex = z,
		}, parentObj)
		corner(f, 999)
		tipFrame = f
	end
	return tipFrame
end

-- Build an ultra-smooth feathered Gaussian radial bloom from N faint concentric circles
-- (each single step has <= 4% alpha so NO hard target-ring edges ever appear!)
local function addFeatheredBloom(parentObj, name, cxScale, cyScale, ox, oy, maxW, maxH, layers, colOuter, colMid, colInner, stepTransOuter, stepTransInner, zBase)
	local wrap = create("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(cxScale, ox or 0, cyScale, oy or 0),
		Size = UDim2.fromOffset(maxW, maxH),
		BackgroundTransparency = 1,
		ZIndex = zBase,
	}, parentObj)
	local sc = create("UIScale", { Scale = 1 }, wrap)
	for i = 0, layers - 1 do
		local u = i / math.max(1, layers - 1) -- 0 = outermost, 1 = innermost
		local frac = 1 - u * 0.80
		local w = maxW * (frac ^ 1.12)
		local h = maxH * (frac ^ 1.12)
		local col = sampleRamp3(colOuter, colMid, colInner, u)
		local tr = stepTransOuter + (stepTransInner - stepTransOuter) * (u ^ 1.4)
		local ring = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(w, h),
			BackgroundColor3 = col,
			BackgroundTransparency = math.clamp(tr, 0.1, 0.992),
			BorderSizePixel = 0,
			ZIndex = zBase,
		}, wrap)
		corner(ring, 999)
	end
	return wrap, sc
end

-- Mini pure-Instance sculpted flame badge for the card footer
local function buildMiniFlame(parent, color, zIndex)
	local wrap = create("Frame", {
		Name = "MiniFlame",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, parent)
	addSmoothTeardrop(wrap, {
		steps = 10,
		baseX = 9,
		baseY = 14.5,
		maxW = 11.5,
		height = 12.5,
		sway1 = -1.1,
		sway2 = 1.4,
		cBot = color,
		cMid = color,
		cTop = color,
		minTip = 1.4,
		z = zIndex,
	})
	-- Hollow inner notch matching sleek outline flame aesthetic
	addSmoothTeardrop(wrap, {
		steps = 6,
		baseX = 9,
		baseY = 13.8,
		maxW = 5.4,
		height = 6.2,
		sway1 = -0.4,
		sway2 = 0.6,
		cBot = Color3.fromHex("#090909"),
		cMid = Color3.fromHex("#090909"),
		cTop = Color3.fromHex("#090909"),
		minTip = 1.0,
		z = zIndex + 1,
	})
	return wrap
end

-- Construct a silky volumetric 3D-style flame with feathered Gaussian fire glow (pure Instances)
local function buildVolumetricFlame(parent, pal, zBase)
	local stage = create("Frame", {
		Name = "FlameStage",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 92),
		Size = UDim2.fromOffset(260, 190),
		BackgroundTransparency = 1,
		ZIndex = zBase,
	}, parent)

	-- 14-layer silky Gaussian outer fire aura (NO hard target-ring edges over bright gameplay!)
	local auraOuter, auraOuterSc = addFeatheredBloom(
		stage, "AuraOuter", 0.5, 0.54, 0, 0,
		276, 256, 14,
		pal.auraOuter, pal.auraOuter, pal.auraMid,
		0.974, 0.946, zBase
	)
	-- 9-layer mid warm corona hugging the flame silhouette
	local auraMid, auraMidSc = addFeatheredBloom(
		stage, "AuraMid", 0.5, 0.56, 0, 2,
		154, 152, 9,
		pal.auraMid, pal.auraInner, pal.auraInner,
		0.958, 0.910, zBase + 1
	)
	-- 6-layer incandescent hot core glow behind the lower heart
	local auraInner, auraInnerSc = addFeatheredBloom(
		stage, "AuraInner", 0.5, 0.61, 0, 2,
		94, 94, 6,
		pal.auraInner, pal.auraHot, pal.coreTop,
		0.935, 0.860, zBase + 2
	)
	local auraHot, auraHotSc = addFeatheredBloom(
		stage, "AuraHot", 0.5, 0.64, 0, 2,
		56, 56, 4,
		pal.auraHot, pal.coreMid, pal.coreTop,
		0.910, 0.840, zBase + 3
	)

	-- Delicate tapered radial light rays (thin & airy, fading cleanly to 100% transparent!)
	local raysHolder = create("Frame", {
		Name = "LightRays",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.56, 0),
		Size = UDim2.fromOffset(240, 240),
		BackgroundTransparency = 1,
		ZIndex = zBase + 1,
	}, stage)
	local rayAngles = { -72, -48, -26, -8, 12, 34, 58, 82 }
	local rayFrames = {}
	for i, ang in ipairs(rayAngles) do
		local ray = create("Frame", {
			Name = "Ray_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(i % 2 == 0 and 3.5 or 2.2, i % 3 == 0 and 216 or 178),
			Rotation = ang,
			BackgroundColor3 = pal.rayColor,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = zBase + 1,
		}, raysHolder)
		corner(ray, 99)
		create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.24, 0.94),
				NumberSequenceKeypoint.new(0.5, 0.84),
				NumberSequenceKeypoint.new(0.76, 0.94),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, ray)
		table.insert(rayFrames, ray)
	end

	-- Main animated flame pivot (anchored near bottom-center so it sways organically like real fire!)
	local flameBody = create("Frame", {
		Name = "FlameBody",
		AnchorPoint = Vector2.new(0.5, 0.82),
		Position = UDim2.new(0.5, 0, 0.58, 30),
		Size = UDim2.fromOffset(108, 118),
		BackgroundTransparency = 1,
		ZIndex = zBase + 5,
	}, stage)
	local flameScale = create("UIScale", { Scale = 1 }, flameBody)

	-- Soft silhouette rim halo hugging the outer teardrop
	addSmoothTeardrop(flameBody, {
		steps = 16,
		baseX = 54,
		baseY = 107,
		maxW = 84,
		height = 104,
		sway1 = -7.5,
		sway2 = 9.5,
		cBot = pal.outerBot,
		cMid = pal.outerMid,
		cTop = pal.outerTop,
		trans = 0.86,
		minTip = 5,
		z = zBase + 4,
	})

	-- LAYER 1: OUTER BLAZING FLAME SILHOUETTE (smooth seamless sweeping teardrop!)
	local tipLobe = addSmoothTeardrop(flameBody, {
		steps = 30,
		baseX = 54,
		baseY = 103,
		maxW = 72,
		height = 95,
		sway1 = -7.5,
		sway2 = 10.5,
		cBot = pal.outerBot,
		cMid = pal.outerMid,
		cTop = pal.outerTop,
		minTip = 2.4,
		z = zBase + 5,
	})

	-- Left sculpted licking flame shoulder
	local leftTongue = create("Frame", {
		Name = "LeftTongue",
		AnchorPoint = Vector2.new(0.5, 0.88),
		Position = UDim2.fromOffset(30, 88),
		Size = UDim2.fromOffset(36, 56),
		BackgroundTransparency = 1,
		ZIndex = zBase + 5,
	}, flameBody)
	addSmoothTeardrop(leftTongue, {
		steps = 18,
		baseX = 20,
		baseY = 50,
		maxW = 28,
		height = 45,
		sway1 = -6.5,
		sway2 = 2.8,
		cBot = pal.outerBot,
		cMid = pal.outerMid,
		cTop = pal.outerTop,
		minTip = 2.0,
		z = zBase + 5,
	})

	-- Iconic right rising flame tongue (matches reference silhouette's sweeping right curve!)
	local rightTongue = create("Frame", {
		Name = "RightTongue",
		AnchorPoint = Vector2.new(0.5, 0.88),
		Position = UDim2.fromOffset(77, 90),
		Size = UDim2.fromOffset(40, 68),
		BackgroundTransparency = 1,
		ZIndex = zBase + 5,
	}, flameBody)
	addSmoothTeardrop(rightTongue, {
		steps = 20,
		baseX = 16,
		baseY = 61,
		maxW = 32,
		height = 57,
		sway1 = 9.0,
		sway2 = -5.5,
		cBot = pal.outerBot,
		cMid = pal.outerMid,
		cTop = pal.outerTop,
		minTip = 2.0,
		z = zBase + 5,
	})

	-- Subtle bright outer-edge sheen inside the left curve
	addSmoothTeardrop(flameBody, {
		steps = 16,
		baseX = 48,
		baseY = 100,
		maxW = 58,
		height = 76,
		sway1 = -6.5,
		sway2 = 8.0,
		cBot = pal.outerMid,
		cMid = pal.midBot,
		cTop = pal.midMid,
		trans = 0.45,
		minTip = 2.0,
		z = zBase + 6,
	})

	-- LAYER 2: MID LUMINOUS AMBER-GOLD TEARDROP
	local midGroup = create("Frame", {
		Name = "MidFlame",
		AnchorPoint = Vector2.new(0.5, 0.86),
		Position = UDim2.fromOffset(54, 100),
		Size = UDim2.fromOffset(76, 82),
		BackgroundTransparency = 1,
		ZIndex = zBase + 7,
	}, flameBody)
	local midScale = create("UIScale", { Scale = 1 }, midGroup)
	addSmoothTeardrop(midGroup, {
		steps = 24,
		baseX = 38,
		baseY = 74,
		maxW = 52,
		height = 68,
		sway1 = -5.5,
		sway2 = 7.2,
		cBot = pal.midBot,
		cMid = pal.midMid,
		cTop = pal.midTop,
		minTip = 2.0,
		z = zBase + 7,
	})
	-- Mid nested right curl
	addSmoothTeardrop(midGroup, {
		steps = 14,
		baseX = 52,
		baseY = 70,
		maxW = 20,
		height = 36,
		sway1 = 5.5,
		sway2 = -3.0,
		cBot = pal.midBot,
		cMid = pal.midMid,
		cTop = pal.midTop,
		minTip = 1.8,
		z = zBase + 7,
	})

	-- LAYER 3: HOT PEARL-WHITE INNER CORE TEARDROP (glowing heart from reference!)
	local coreGroup = create("Frame", {
		Name = "InnerCore",
		AnchorPoint = Vector2.new(0.5, 0.88),
		Position = UDim2.fromOffset(53, 101),
		Size = UDim2.fromOffset(48, 54),
		BackgroundTransparency = 1,
		ZIndex = zBase + 9,
	}, flameBody)
	local coreScale = create("UIScale", { Scale = 1 }, coreGroup)
	-- Soft inner halo
	addSmoothTeardrop(coreGroup, {
		steps = 12,
		baseX = 24,
		baseY = 48,
		maxW = 37,
		height = 45,
		sway1 = -3.8,
		sway2 = 4.6,
		cBot = pal.coreBot,
		cMid = pal.coreMid,
		cTop = pal.coreTop,
		trans = 0.62,
		minTip = 2.0,
		z = zBase + 8,
	})
	addSmoothTeardrop(coreGroup, {
		steps = 18,
		baseX = 24,
		baseY = 47,
		maxW = 30,
		height = 41,
		sway1 = -3.8,
		sway2 = 4.8,
		cBot = pal.coreTop,
		cMid = pal.coreMid,
		cTop = pal.coreBot,
		minTip = 1.6,
		z = zBase + 9,
	})
	-- Crisp side spark curl inside the white heart
	addSmoothTeardrop(coreGroup, {
		steps = 10,
		baseX = 33,
		baseY = 45,
		maxW = 13,
		height = 20,
		sway1 = 3.2,
		sway2 = -2.0,
		cBot = pal.coreTop,
		cMid = pal.coreMid,
		cTop = pal.coreBot,
		minTip = 1.4,
		z = zBase + 9,
	})

	-- Ambient twinkling ember dash streaks & floating spark orbs around the flame
	local dashSpecs = {
		{ x = -40, y = -40, w = 2.2, h = 9, rot = -32, a = 0.22 },
		{ x = 42, y = -34, w = 2.2, h = 9, rot = 34, a = 0.24 },
		{ x = -22, y = -62, w = 2.0, h = 7, rot = -16, a = 0.30 },
		{ x = 24, y = -58, w = 2.0, h = 8, rot = 18, a = 0.28 },
		{ x = -56, y = -8, w = 3.5, h = 3.5, rot = 0, a = 0.34 },
		{ x = 58, y = -14, w = 3.0, h = 3.0, rot = 0, a = 0.32 },
		{ x = -46, y = 26, w = 2.8, h = 2.8, rot = 0, a = 0.42 },
		{ x = 48, y = 22, w = 3.2, h = 3.2, rot = 0, a = 0.40 },
		{ x = -12, y = -74, w = 2.4, h = 2.4, rot = 0, a = 0.38 },
		{ x = 14, y = -70, w = 2.6, h = 2.6, rot = 0, a = 0.44 },
	}
	local dashNodes = {}
	for i, sp in ipairs(dashSpecs) do
		local d = create("Frame", {
			Name = "SparkDash_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, sp.x, 0.56, sp.y),
			Size = UDim2.fromOffset(sp.w, sp.h),
			Rotation = sp.rot,
			BackgroundColor3 = pal.sparkColors[((i - 1) % #pal.sparkColors) + 1],
			BackgroundTransparency = sp.a,
			BorderSizePixel = 0,
			ZIndex = zBase + 10,
		}, stage)
		corner(d, 99)
		table.insert(dashNodes, { frame = d, spec = sp })
	end

	-- Dedicated particle container for rising live embers & shockwave bursts
	local fxLayer = create("Frame", {
		Name = "ParticleLayer",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.56, 0),
		Size = UDim2.fromOffset(300, 260),
		BackgroundTransparency = 1,
		ZIndex = zBase + 11,
	}, stage)

	return {
		stage = stage,
		fxLayer = fxLayer,
		flameBody = flameBody,
		flameScale = flameScale,
		leftTongue = leftTongue,
		rightTongue = rightTongue,
		tipLobe = tipLobe,
		midGroup = midGroup,
		midScale = midScale,
		coreGroup = coreGroup,
		coreScale = coreScale,
		raysHolder = raysHolder,
		rayFrames = rayFrames,
		auraOuter = auraOuter,
		auraOuterSc = auraOuterSc,
		auraMid = auraMid,
		auraMidSc = auraMidSc,
		auraInner = auraInner,
		auraInnerSc = auraInnerSc,
		auraHot = auraHot,
		auraHotSc = auraHotSc,
		dashNodes = dashNodes,
	}
end

local function defaultMessage(streak, isNewRecord, broken)
	if broken then
		return "Fresh flame lit today — come back tomorrow to rebuild your momentum and beat your best streak."
	elseif streak >= 30 then
		return "Unstoppable discipline — your flame is legendary. Every daily session compounds your mastery."
	elseif streak >= 7 then
		return "A full week+ of consistency! Your streak is blazing strong — keep showing up every day."
	elseif isNewRecord and streak > 1 then
		return "New personal record unlocked! Your streak is growing — every session keeps the fire burning brighter."
	elseif streak == 1 then
		return "Day 1 flame ignited! Come back tomorrow to grow your streak and keep the momentum alive."
	end
	return "Your streak is growing — and so is your momentum. Every session you complete keeps the flame alive."
end

local function milestoneLabel(streak, isNewRecord)
	if streak == 100 then
		return "100-DAY LEGEND"
	elseif streak == 50 then
		return "50-DAY MASTER"
	elseif streak == 30 then
		return "30-DAY MILESTONE"
	elseif streak == 14 then
		return "2-WEEK STREAK"
	elseif streak == 7 then
		return "7-DAY MILESTONE"
	elseif isNewRecord and streak >= 2 then
		return "NEW RECORD"
	end
	return nil
end

local DAY_LETTERS = { "M", "T", "W", "T", "F", "S", "S" }

-- Show the floating pure-Instance Streak Overlay GUI
function Streak.Show(cfg)
	cfg = type(cfg) == "table" and cfg or {}

	-- Determine streak data (auto-persisted daily tracker OR explicit preview/override)
	local storageKey = cfg.Key or cfg.StorageKey or cfg.UniqueId or "default"
	local folder = cfg.Folder or "TestLibStreaks"
	local info
	if cfg.Streak ~= nil or cfg.DemoStreak ~= nil then
		local val = math.max(1, math.floor(tonumber(cfg.Streak or cfg.DemoStreak) or 1))
		local y, m, d = getTodayCivil()
		local todayStr = type(cfg.Today) == "string" and cfg.Today or formatDateKey(y, m, d)
		local prev = cfg.Previous ~= nil and tonumber(cfg.Previous) or (val > 1 and (val - 1) or 0)
		info = {
			Streak = val,
			Previous = prev,
			Best = math.max(val, tonumber(cfg.Best) or val),
			TotalDays = math.max(val, tonumber(cfg.TotalDays) or val),
			Today = todayStr,
			LastDate = todayStr,
			IsNewToday = cfg.IsNewToday ~= false,
			IsNewRecord = cfg.IsNewRecord == true,
			Broken = cfg.Broken == true,
			History = type(cfg.History) == "table" and cfg.History or {},
		}
	elseif cfg.AutoRecord == false then
		info = Streak.GetInfo(storageKey, folder)
		if info.Streak == 0 then
			info.Streak = 1
			info.Best = math.max(1, info.Best)
		end
		info.Previous = info.Streak
		info.IsNewToday = false
	else
		info = Streak.RecordDaily(storageKey, folder, cfg.Today)
	end

	-- Respect OnlyOncePerDay unless Force = true
	if cfg.OnlyOncePerDay == true and not cfg.Force and not info.IsNewToday then
		return nil, info
	end

	local themeKey = string.lower(tostring(cfg.Theme or "fire"))
	local pal = Streak.Themes[themeKey] or Streak.Themes.fire

	local lp = Players.LocalPlayer
	local parent = cfg.Parent or (lp and lp:WaitForChild("PlayerGui"))
	if not parent then
		return nil, info
	end

	-- Singleton guard: replace any existing Streak overlay cleanly
	local guiName = tostring(cfg.Name or "TestLibStreakGui")
	local prevGui = parent:FindFirstChild(guiName)
	if prevGui then
		prevGui:Destroy()
	end

	local gui = create("ScreenGui", {
		Name = guiName,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = tonumber(cfg.DisplayOrder) or 120,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, parent)

	local maid = Util.Maid.new()
	local alive = true
	local closing = false

	-- NO opaque app/phone background! Ultra-light optional dim (default 0.86 transparent; 1 = 100% clear over game)
	local targetDim = cfg.BackdropTransparency ~= nil and math.clamp(tonumber(cfg.BackdropTransparency), 0, 1) or 0.86
	local backdrop = create("TextButton", {
		Name = "Backdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#030202"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 1,
	}, gui)
	tween(backdrop, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = targetDim,
	})

	-- Floating center wrapper (100% transparent — ZERO card wall / phone box behind flame & digit!)
	local stageW, stageH = 356, 488
	local root = create("Frame", {
		Name = "StreakFloatingRoot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(stageW, stageH),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, gui)

	local rootScale = create("UIScale", { Scale = 0.86 }, root)
	local baseScale = 1
	local function updateScale()
		local cam = Workspace.CurrentCamera
		if not cam then
			baseScale = 1
			return
		end
		local vp = cam.ViewportSize
		local sx = (vp.X - 28) / stageW
		local sy = (vp.Y - 28) / stageH
		baseScale = math.clamp(math.min(sx, sy, 1.12), 0.48, 1.12)
		if not closing then
			rootScale.Scale = baseScale
		end
	end
	updateScale()
	if Workspace.CurrentCamera then
		maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end
	rootScale.Scale = baseScale * 0.82
	tween(rootScale, T.Spring or TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = baseScale })
	tween(root, TweenInfo.new(0.40, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) })

	-- 1) Optional floating top header pill (subtle, transparent floating text or milestone pill)
	local mBadgeTxt = cfg.Badge or milestoneLabel(info.Streak, info.IsNewRecord)
	if mBadgeTxt and mBadgeTxt ~= "" then
		local bw = math.clamp(math.floor(#tostring(mBadgeTxt) * 6.4 + 28), 88, 196)
		local mb = create("Frame", {
			Name = "MilestoneBadge",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -10),
			Size = UDim2.fromOffset(bw, 22),
			BackgroundColor3 = Color3.fromHex("#0A0A0A"),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ZIndex = 20,
		}, root)
		corner(mb, 99)
		stroke(mb, pal.ringColor, 1, 0.32)
		label({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(mBadgeTxt),
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			TextColor3 = pal.auraHot,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 21,
		}, mb)
	elseif cfg.HeaderTitle and cfg.HeaderTitle ~= "" then
		label({
			Name = "HeaderTitle",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -10),
			Size = UDim2.new(1, 0, 0, 20),
			Text = tostring(cfg.HeaderTitle),
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = Color3.fromHex("#F2F2F2"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 20,
		}, root)
	end

	-- 2) Layered Volumetric Animated Glowing Pure-Instance Flame
	local flame = buildVolumetricFlame(root, pal, 6)

	-- Shockwave burst helper
	local function spawnShockwave(maxScale, dur, startTrans)
		if not alive or not flame.fxLayer.Parent then
			return
		end
		local ring = create("Frame", {
			Name = "ShockRing",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(72, 72),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 17,
		}, flame.fxLayer)
		corner(ring, 999)
		local rStroke = stroke(ring, pal.ringColor, 2.2, startTrans or 0.15)
		local rScale = create("UIScale", { Scale = 0.65 }, ring)
		tween(rScale, TweenInfo.new(dur or 0.72, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = maxScale or 2.6 })
		local tw = tween(rStroke, TweenInfo.new(dur or 0.72, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1, Thickness = 0.5 })
		if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
			tw.Completed:Once(function()
				if ring.Parent then
					ring:Destroy()
				end
			end)
		else
			task.delay(dur or 0.72, function()
				if ring.Parent then
					ring:Destroy()
				end
			end)
		end
	end

	-- Radial spark burst helper (on ignite + count-up flip!)
	local function spawnSparkBurst(count, speed)
		if not alive or not flame.fxLayer.Parent then
			return
		end
		local n = count or 14
		for i = 1, n do
			local ang = ((i - 1) / n) * math.pi * 2 + (math.random() - 0.5) * 0.35
			local dist = (speed or 82) * (0.55 + math.random() * 0.75)
			local sz = math.random(3, 6)
			local isDash = i % 3 == 0
			local sp = create("Frame", {
				Name = "BurstSpark",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(isDash and 2.5 or sz, isDash and (sz + 5) or sz),
				Rotation = isDash and math.deg(ang) + 90 or 0,
				BackgroundColor3 = pal.sparkColors[((i - 1) % #pal.sparkColors) + 1],
				BackgroundTransparency = 0.05,
				BorderSizePixel = 0,
				ZIndex = 19,
			}, flame.fxLayer)
			corner(sp, 99)
			local dur = 0.48 + math.random() * 0.42
			local tx = math.cos(ang) * dist
			local ty = math.sin(ang) * dist - 18
			tween(sp, TweenInfo.new(dur, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, tx, 0.5, ty),
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
			})
			task.delay(dur + 0.05, function()
				if sp.Parent then
					sp:Destroy()
				end
			end)
		end
	end

	-- Continuous rising ember spawner (pure recursive task.delay — zero while loops!)
	local function startEmberLoop()
		local function tickEmber()
			if not alive or not flame.fxLayer.Parent then
				return
			end
			local startX = (math.random() - 0.5) * 58
			local startY = 12 + (math.random() - 0.5) * 26
			local driftX = startX + (math.random() - 0.5) * 44
			local riseY = startY - (68 + math.random() * 64)
			local sz = 2 + math.random() * 3.4
			local dur = 0.95 + math.random() * 0.85
			local col = pal.sparkColors[math.random(1, #pal.sparkColors)]

			local ember = create("Frame", {
				Name = "Ember",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, startX, 0.5, startY),
				Size = UDim2.fromOffset(sz, sz),
				BackgroundColor3 = col,
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ZIndex = 18,
			}, flame.fxLayer)
			corner(ember, 99)
			tween(ember, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, driftX, 0.5, riseY),
				Size = UDim2.fromOffset(0.5, 0.5),
				BackgroundTransparency = 1,
			})
			task.delay(dur + 0.05, function()
				if ember.Parent then
					ember:Destroy()
				end
			end)
			task.delay(0.11 + math.random() * 0.12, tickEmber)
		end
		task.delay(0.08, tickEmber)
	end

	-- Organic flame breathing, sway, inner core flicker & ambient rays animation
	local flickerStep = 0
	local function startFlameAnim()
		local function tickFlicker()
			if not alive or not flame.flameBody.Parent then
				return
			end
			flickerStep += 1
			local phase = flickerStep % 4
			local sc = phase == 0 and 1.045 or (phase == 1 and 0.985 or (phase == 2 and 1.028 or 0.972))
			local rot = phase == 0 and -2.2 or (phase == 1 and 1.8 or (phase == 2 and -1.2 or 2.4))
			local dur = 0.34
			local ease = TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			tween(flame.flameScale, ease, { Scale = sc })
			tween(flame.flameBody, ease, { Rotation = rot })
			tween(flame.leftTongue, ease, { Rotation = -rot * 2.1 })
			tween(flame.rightTongue, ease, { Rotation = rot * 2.3 })
			tween(flame.midScale, ease, { Scale = phase % 2 == 0 and 1.06 or 0.94 })
			tween(flame.coreScale, ease, { Scale = phase % 2 == 0 and 0.94 or 1.07 })
			tween(flame.auraOuterSc, ease, { Scale = phase % 2 == 0 and 1.08 or 0.94 })
			tween(flame.auraMidSc, ease, { Scale = phase % 2 == 0 and 1.06 or 0.95 })
			tween(flame.auraInnerSc, ease, { Scale = phase % 2 == 0 and 1.10 or 0.92 })
			tween(flame.auraHotSc, ease, { Scale = phase % 2 == 0 and 1.12 or 0.90 })
			tween(flame.raysHolder, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
				Rotation = (flickerStep * 3.2) % 360,
			})
			for idx, dn in ipairs(flame.dashNodes) do
				local bright = (flickerStep + idx) % 2 == 0
				tween(dn.frame, ease, {
					BackgroundTransparency = bright and math.max(0.08, dn.spec.a - 0.16) or math.min(0.85, dn.spec.a + 0.28),
				})
			end
			if flickerStep % 7 == 0 then
				spawnShockwave(2.15, 0.95, 0.58)
			end
			task.delay(dur, tickFlicker)
		end
		task.delay(0.18, tickFlicker)
	end

	-- 3) Giant Glowing Streak Number flanked by horizontal wing hairlines (───  4  ───)
	local numBlock = create("Frame", {
		Name = "NumberBlock",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 166),
		Size = UDim2.new(1, 0, 0, 114),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, root)

	-- Ultra-smooth 10-layer feathered Gaussian radial glow behind digits (ZERO hard oval edge!)
	addFeatheredBloom(
		numBlock, "NumberGlow", 0.5, 0, 0, 46,
		204, 134, 10,
		pal.auraOuter, pal.auraMid, pal.auraInner,
		0.978, 0.946, 11
	)

	-- Crisp flanking tapered hairlines matching right-hand reference image
	local function makeWing(isRight)
		local w = create("Frame", {
			Name = isRight and "RightWing" or "LeftWing",
			AnchorPoint = Vector2.new(isRight and 0 or 1, 0.5),
			Position = UDim2.new(0.5, isRight and 72 or -72, 0, 44),
			Size = UDim2.fromOffset(74, 1),
			BackgroundColor3 = Color3.fromHex("#FFFFFF"),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 12,
		}, numBlock)
		create("UIGradient", {
			Rotation = isRight and 0 or 180,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.52),
				NumberSequenceKeypoint.new(0.7, 0.78),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, w)
		return w
	end
	makeWing(false)
	makeWing(true)

	local initialNum = (info.IsNewToday and info.Previous and info.Previous >= 1 and info.Previous < info.Streak)
		and info.Previous
		or info.Streak

	local numHolder = create("Frame", {
		Name = "DigitHolder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 42),
		Size = UDim2.fromOffset(160, 82),
		BackgroundTransparency = 1,
		ZIndex = 13,
	}, numBlock)
	local numScale = create("UIScale", { Scale = 1 }, numHolder)

	-- Soft drop shadow digit so it pops over bright sky/snow Roblox maps with zero solid background
	local numShadow = label({
		Name = "DigitShadow",
		Position = UDim2.fromOffset(0, 4),
		Size = UDim2.fromScale(1, 1),
		Text = tostring(initialNum),
		TextSize = 72,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Color3.fromHex("#000000"),
		TextTransparency = 0.42,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 13,
	}, numHolder)

	local numLabel = label({
		Name = "StreakNumber",
		Size = UDim2.fromScale(1, 1),
		Text = tostring(initialNum),
		TextSize = 72,
		Font = Enum.Font.GothamBlack,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
	}, numHolder)
	local numGrad = create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, pal.numTop),
			ColorSequenceKeypoint.new(0.52, pal.numMid),
			ColorSequenceKeypoint.new(1, pal.numBot),
		}),
	}, numLabel)
	local _ = numGrad

	local subText = cfg.Subtitle
		or (info.Streak == 1 and "Day Streak" or "Days Streak")
	label({
		Name = "SubtitleShadow",
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 0, 24),
		Text = tostring(subText),
		TextSize = 20,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromHex("#000000"),
		TextTransparency = 0.45,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 13,
	}, numBlock)
	local subLabel = label({
		Name = "StreakSubtitle",
		Position = UDim2.fromOffset(0, 84),
		Size = UDim2.new(1, 0, 0, 24),
		Text = tostring(subText),
		TextSize = 20,
		Font = Enum.Font.GothamBold,
		TextColor3 = pal.subtitle,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 14,
	}, numBlock)
	local _ = subLabel

	-- 4) Floating Pure-OLED-Black Weekly Calendar Pill Card (M T W T F S S)
	local cardW = 332
	local weekCard = create("Frame", {
		Name = "WeekCard",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 286),
		Size = UDim2.fromOffset(cardW, 134),
		BackgroundColor3 = C.pureWhite,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 14,
	}, root)
	corner(weekCard, 22)
	-- Pure neutral OLED black sculpted obsidian surface (R == G == B)
	create("UIGradient", {
		Name = "WeekCardGrad",
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#111111")),
			ColorSequenceKeypoint.new(0.52, Color3.fromHex("#090909")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, weekCard)
	local wcStroke = stroke(weekCard, C.pureWhite, 1.1, 0.14)
	create("UIGradient", {
		Rotation = 22,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#464646")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#222222")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#363636")),
		}),
	}, wcStroke)
	Util.topHighlight(weekCard, 0.62, 16)

	local padX = 16
	local innerW = cardW - padX * 2
	local colW = innerW / 7
	local todaySerial = parseDateKey(info.Today) or daysFromCivil(getTodayCivil())
	local todayIdx = weekdayMon1(todaySerial) -- 1=Mon .. 7=Sun
	local mondaySerial = todaySerial - (todayIdx - 1)

	-- Build completed day lookup from saved history + backfill current consecutive streak ending today
	local completedSet = {}
	if type(info.History) == "table" then
		for _, dt in ipairs(info.History) do
			local ser = parseDateKey(dt)
			if ser then
				completedSet[ser] = true
			end
		end
	end
	for off = 0, math.min(info.Streak, 7) - 1 do
		completedSet[todaySerial - off] = true
	end

	-- Find contiguous streak run in this week ending on today (for connected ember pill capsule!)
	local runStart = todayIdx
	while runStart > 1 and completedSet[mondaySerial + (runStart - 2)] do
		runStart -= 1
	end

	local rowY = 44
	if todayIdx > runStart then
		local spanCols = todayIdx - runStart + 1
		local capX = padX + (runStart - 1) * colW + (colW - 32) * 0.5
		local capW = (spanCols - 1) * colW + 32
		local streakTrack = create("Frame", {
			Name = "StreakRunPill",
			Position = UDim2.fromOffset(capX, rowY - 16),
			Size = UDim2.fromOffset(capW, 32),
			BackgroundColor3 = C.pureWhite,
			BorderSizePixel = 0,
			ZIndex = 15,
		}, weekCard)
		corner(streakTrack, 99)
		create("UIGradient", {
			Rotation = 0,
			Color = ColorSequence.new(pal.trackL, pal.trackR),
		}, streakTrack)
		stroke(streakTrack, pal.trackStroke, 1, 0.72)
	end

	local todayCircleScale = nil
	for i = 1, 7 do
		local daySerial = mondaySerial + (i - 1)
		local _, _, dayNum = civilFromDays(daySerial)
		local cx = padX + (i - 0.5) * colW
		local isToday = i == todayIdx
		local isDone = completedSet[daySerial] == true
		local isFuture = i > todayIdx

		-- Day letter header (M T W T F S S)
		label({
			Name = "Dow_" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(cx, 18),
			Size = UDim2.fromOffset(24, 14),
			Text = DAY_LETTERS[i],
			TextSize = 10,
			Font = isToday and F.Bold or F.Medium,
			TextColor3 = isToday and C.pureWhite or Color3.fromHex("#A3A3A3"),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 16,
		}, weekCard)

		if isToday then
			-- Feathered 6-layer Gaussian fire halo behind today's checkmark circle
			addFeatheredBloom(
				weekCard, "TodayHalo", 0, 0, cx, rowY,
				50, 50, 6,
				pal.auraOuter, pal.auraMid, pal.auraHot,
				0.945, 0.80, 16
			)

			local circ = create("Frame", {
				Name = "TodayCircle",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, rowY),
				Size = UDim2.fromOffset(30, 30),
				BackgroundColor3 = C.pureWhite,
				BorderSizePixel = 0,
				ZIndex = 17,
			}, weekCard)
			corner(circ, 999)
			create("UIGradient", {
				Rotation = 135,
				Color = ColorSequence.new(pal.activeTop, pal.activeBot),
			}, circ)
			stroke(circ, pal.auraHot, 1, 0.45)
			todayCircleScale = create("UIScale", { Scale = 0.5 }, circ)
			buildCheckmark(circ, 13, C.pureWhite, 18)
		elseif isDone then
			-- Completed streak day: crisp white checkmark inside connected ember capsule
			local slot = create("Frame", {
				Name = "DoneDay_" .. i,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, rowY),
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = pal.trackL,
				BackgroundTransparency = (i >= runStart and i <= todayIdx) and 1 or 0.15,
				BorderSizePixel = 0,
				ZIndex = 17,
			}, weekCard)
			corner(slot, 999)
			buildCheckmark(slot, 11, C.pureWhite, 18)
		elseif isFuture then
			-- Upcoming day: subtle dark circular pill with date number
			local pill = create("Frame", {
				Name = "FutureDay_" .. i,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, rowY),
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = Color3.fromHex("#181818"),
				BorderSizePixel = 0,
				ZIndex = 16,
			}, weekCard)
			corner(pill, 999)
			stroke(pill, Color3.fromHex("#262626"), 1, 0.35)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = tostring(dayNum),
				TextSize = 10,
				Font = F.Medium,
				TextColor3 = Color3.fromHex("#C8C8C8"),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 17,
			}, pill)
		else
			-- Past missed day: minimalist bare date numeral (matches reference "5")
			label({
				Name = "MissedDay_" .. i,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(cx, rowY),
				Size = UDim2.fromOffset(26, 26),
				Text = tostring(dayNum),
				TextSize = 10,
				Font = F.Medium,
				TextColor3 = Color3.fromHex("#8F8F8F"),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 16,
			}, weekCard)
		end
	end

	-- Hairline divider inside OLED weekly card
	create("Frame", {
		Name = "CardDivider",
		Position = UDim2.fromOffset(padX, 72),
		Size = UDim2.new(1, -padX * 2, 0, 1),
		BackgroundColor3 = Color3.fromHex("#1F1F1F"),
		BorderSizePixel = 0,
		ZIndex = 15,
	}, weekCard)

	-- Bottom motivational copy + mini flame glyph
	local msgRow = create("Frame", {
		Name = "MessageRow",
		Position = UDim2.fromOffset(padX, 82),
		Size = UDim2.new(1, -padX * 2, 0, 40),
		BackgroundTransparency = 1,
		ZIndex = 16,
	}, weekCard)
	buildMiniFlame(msgRow, Color3.fromHex("#C4C4C4"), 17)
	local msgText = tostring(cfg.Message or defaultMessage(info.Streak, info.IsNewRecord, info.Broken))
	label({
		Name = "MessageText",
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -26, 1, 0),
		Text = msgText,
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#B4B4B4"),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 17,
	}, msgRow)

	-- 5) Floating Pure-OLED-Black "Continue  >" Capsule Pill Button
	local btnText = tostring(cfg.ButtonText or "Continue")
	local continueBtn = create("TextButton", {
		Name = "ContinueButton",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 434),
		Size = UDim2.fromOffset(cardW, 46),
		BackgroundColor3 = C.pureWhite,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 16,
	}, root)
	corner(continueBtn, 99)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#121212")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#050505")),
		}),
	}, continueBtn)
	local btnStroke = stroke(continueBtn, C.pureWhite, 1.25, 0.14)
	create("UIGradient", {
		Rotation = 16,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#B0B0B0")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#3A3A3A")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#8C8C8C")),
		}),
	}, btnStroke)
	local btnScale = create("UIScale", { Scale = 1 }, continueBtn)

	label({
		Name = "BtnLabel",
		Position = UDim2.fromOffset(-7, 0),
		Size = UDim2.fromScale(1, 1),
		Text = btnText,
		TextSize = 13,
		Font = F.Bold,
		TextColor3 = C.pureWhite,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 17,
	}, continueBtn)
	local chevOffset = math.clamp(math.floor(#btnText * 3.8 + 10), 28, 76)
	buildChevronRight(continueBtn, chevOffset, 10, C.pureWhite, 17)

	-- Controller handle
	local closedSignal = Util.Signal.new()
	local handle = {
		Gui = gui,
		Info = info,
		Closed = closedSignal,
	}

	function handle:Close(instant)
		if closing then
			return
		end
		closing = true
		alive = false
		maid:Destroy()
		local function finalize()
			if gui.Parent then
				gui:Destroy()
			end
			closedSignal:Fire(info)
			if type(cfg.OnContinue) == "function" then
				task.spawn(cfg.OnContinue, info)
			end
		end
		if instant then
			finalize()
			return
		end
		Util.playSound("close")
		tween(rootScale, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = baseScale * 0.86 })
		tween(root, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 0.5, -18) })
		local tw = tween(backdrop, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
		if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
			tw.Completed:Once(finalize)
		else
			finalize()
		end
	end
	function handle:Destroy()
		self:Close(true)
	end
	function handle:IsOpen()
		return alive and not closing and gui.Parent ~= nil
	end

	continueBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(btnStroke, T.Fast, { Transparency = 0 })
		tween(btnScale, T.Fast, { Scale = 1.02 })
	end)
	continueBtn.MouseLeave:Connect(function()
		tween(btnStroke, T.Fast, { Transparency = 0.14 })
		tween(btnScale, T.Fast, { Scale = 1 })
	end)
	continueBtn.MouseButton1Down:Connect(function()
		tween(btnScale, T.Press, { Scale = 0.95 })
	end)
	continueBtn.MouseButton1Up:Connect(function()
		tween(btnScale, T.Spring or T.Fast, { Scale = 1 })
	end)
	continueBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		handle:Close()
	end)

	if cfg.DismissOnBackdrop == true then
		backdrop.MouseButton1Click:Connect(function()
			handle:Close()
		end)
	end

	maid:Give(UserInputService.InputBegan:Connect(function(inp, processed)
		if processed then
			return
		end
		if inp.KeyCode == Enum.KeyCode.Escape or inp.KeyCode == Enum.KeyCode.Return or inp.KeyCode == Enum.KeyCode.Space then
			handle:Close()
		end
	end))

	-- Launch entrance choreography (ignition sound, shockwave, burst sparks, count-up flip, live embers!)
	if cfg.Sound ~= false then
		Util.playSound("open")
	end
	spawnShockwave(2.5, 0.72, 0.18)
	spawnSparkBurst(14, 78)
	startEmberLoop()
	startFlameAnim()

	-- Pop today's glowing checkmark badge
	if todayCircleScale then
		task.delay(0.22, function()
			if alive and todayCircleScale.Parent then
				tween(todayCircleScale, T.Spring or TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			end
		end)
	end

	-- Dramatic count-up tick animation (prev -> streak) when advancing daily streak!
	if initialNum < info.Streak then
		task.delay(0.42, function()
			if not alive or not numLabel.Parent then
				return
			end
			if cfg.Sound ~= false then
				Util.playSound("success")
			end
			numScale.Scale = 0.58
			numLabel.Text = tostring(info.Streak)
			numShadow.Text = tostring(info.Streak)
			tween(numScale, T.Spring or TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			spawnShockwave(2.85, 0.78, 0.10)
			spawnSparkBurst(18, 102)
		end)
	elseif todayCircleScale then
		todayCircleScale.Scale = 1
	end

	-- Optional AutoDismiss timeout
	if type(cfg.AutoDismiss) == "number" and cfg.AutoDismiss > 0 then
		task.delay(cfg.AutoDismiss, function()
			if alive then
				handle:Close()
			end
		end)
	end

	return handle, info
end

return Streak
