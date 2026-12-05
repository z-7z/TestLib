local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local S = Theme.Syntax

local Highlighter = {}

local KEYWORDS = {
	["and"] = true,
	["break"] = true,
	["continue"] = true,
	["do"] = true,
	["else"] = true,
	["elseif"] = true,
	["end"] = true,
	["export"] = true,
	["for"] = true,
	["function"] = true,
	["if"] = true,
	["in"] = true,
	["local"] = true,
	["not"] = true,
	["or"] = true,
	["repeat"] = true,
	["return"] = true,
	["self"] = true,
	["then"] = true,
	["type"] = true,
	["until"] = true,
	["while"] = true,
}

local BOOLEANS = {
	["true"] = true,
	["false"] = true,
	["nil"] = true,
}

local BUILTINS = {
	["assert"] = true,
	["bit32"] = true,
	["buffer"] = true,
	["CFrame"] = true,
	["Color3"] = true,
	["ColorSequence"] = true,
	["coroutine"] = true,
	["debug"] = true,
	["Enum"] = true,
	["error"] = true,
	["game"] = true,
	["getmetatable"] = true,
	["Instance"] = true,
	["ipairs"] = true,
	["loadstring"] = true,
	["math"] = true,
	["next"] = true,
	["NumberRange"] = true,
	["NumberSequence"] = true,
	["os"] = true,
	["pairs"] = true,
	["pcall"] = true,
	["print"] = true,
	["rawequal"] = true,
	["rawget"] = true,
	["rawlen"] = true,
	["rawset"] = true,
	["Ray"] = true,
	["Rect"] = true,
	["require"] = true,
	["script"] = true,
	["select"] = true,
	["setmetatable"] = true,
	["shared"] = true,
	["string"] = true,
	["table"] = true,
	["task"] = true,
	["tick"] = true,
	["time"] = true,
	["tonumber"] = true,
	["tostring"] = true,
	["TweenInfo"] = true,
	["type"] = true,
	["typeof"] = true,
	["UDim"] = true,
	["UDim2"] = true,
	["unpack"] = true,
	["utf8"] = true,
	["Vector2"] = true,
	["Vector3"] = true,
	["warn"] = true,
	["workspace"] = true,
	["xpcall"] = true,
	["_G"] = true,
}

local function matchLongBracket(src, pos)
	if string.sub(src, pos, pos) ~= "[" then
		return nil
	end
	local i = pos + 1
	local len = #src
	while i <= len and string.sub(src, i, i) == "=" do
		i = i + 1
	end
	if i <= len and string.sub(src, i, i) == "[" then
		return i - pos - 1
	end
	return nil
end

local function wrap(colorHex, rawText)
	return '<font color="' .. colorHex .. '">' .. Util.escape(rawText) .. "</font>"
end

local function isIdentStart(ch)
	return string.match(ch, "^[A-Za-z_]$") ~= nil
end

local function isIdentChar(ch)
	return string.match(ch, "^[A-Za-z0-9_]$") ~= nil
end

local function isDigit(ch)
	return string.match(ch, "^%d$") ~= nil
end

function Highlighter.Tokenize(source)
	source = tostring(source or "")
	local tokens = {}
	local n = #source
	local i = 1

	while i <= n do
		local ch = string.sub(source, i, i)

		-- Whitespace
		if ch == " " or ch == "\t" or ch == "\n" or ch == "\r" then
			local j = i + 1
			while j <= n do
				local c = string.sub(source, j, j)
				if c ~= " " and c ~= "\t" and c ~= "\n" and c ~= "\r" then
					break
				end
				j = j + 1
			end
			tokens[#tokens + 1] = { kind = "ws", text = string.sub(source, i, j - 1) }
			i = j

		-- Comments
		elseif ch == "-" and string.sub(source, i + 1, i + 1) == "-" then
			local eq = matchLongBracket(source, i + 2)
			if eq then
				local closer = "]" .. string.rep("=", eq) .. "]"
				local _, stop = string.find(source, closer, i + 4 + eq, true)
				local endPos = stop or n
				tokens[#tokens + 1] = { kind = "comment", text = string.sub(source, i, endPos), unclosed = stop == nil }
				i = endPos + 1
			else
				local nl = string.find(source, "\n", i + 2, true)
				local endPos = nl and (nl - 1) or n
				tokens[#tokens + 1] = { kind = "comment", text = string.sub(source, i, endPos) }
				i = endPos + 1
			end

		-- Long bracket strings
		elseif ch == "[" and matchLongBracket(source, i) ~= nil then
			local eq = matchLongBracket(source, i)
			local closer = "]" .. string.rep("=", eq) .. "]"
			local _, stop = string.find(source, closer, i + 2 + eq, true)
			local endPos = stop or n
			tokens[#tokens + 1] = { kind = "string", text = string.sub(source, i, endPos), unclosed = stop == nil }
			i = endPos + 1

		-- Quoted / interpolated strings
		elseif ch == '"' or ch == "'" or ch == "`" then
			local quote = ch
			local j = i + 1
			local closed = false
			while j <= n do
				local c = string.sub(source, j, j)
				if c == "\\" then
					j = j + 2
				elseif c == quote then
					closed = true
					j = j + 1
					break
				elseif c == "\n" and quote ~= "`" then
					break
				else
					j = j + 1
				end
			end
			tokens[#tokens + 1] = { kind = "string", text = string.sub(source, i, j - 1), unclosed = not closed }
			i = j

		-- Numbers
		elseif isDigit(ch) or (ch == "." and i < n and isDigit(string.sub(source, i + 1, i + 1))) then
			local j = i
			local nextCh = string.sub(source, i + 1, i + 1)
			if ch == "0" and (nextCh == "x" or nextCh == "X") then
				j = i + 2
				while j <= n and string.match(string.sub(source, j, j), "^[%da-fA-F_]$") do
					j = j + 1
				end
			elseif ch == "0" and (nextCh == "b" or nextCh == "B") then
				j = i + 2
				while j <= n and string.match(string.sub(source, j, j), "^[01_]$") do
					j = j + 1
				end
			else
				while j <= n and string.match(string.sub(source, j, j), "^[%d_]$") do
					j = j + 1
				end
				if j <= n and string.sub(source, j, j) == "." then
					j = j + 1
					while j <= n and string.match(string.sub(source, j, j), "^[%d_]$") do
						j = j + 1
					end
				end
				local exp = string.sub(source, j, j)
				if exp == "e" or exp == "E" then
					j = j + 1
					local sign = string.sub(source, j, j)
					if sign == "+" or sign == "-" then
						j = j + 1
					end
					while j <= n and string.match(string.sub(source, j, j), "^[%d_]$") do
						j = j + 1
					end
				end
			end
			tokens[#tokens + 1] = { kind = "number", text = string.sub(source, i, j - 1) }
			i = j

		-- Identifiers & keywords
		elseif isIdentStart(ch) then
			local j = i + 1
			while j <= n and isIdentChar(string.sub(source, j, j)) do
				j = j + 1
			end
			local word = string.sub(source, i, j - 1)
			local kind = "ident"
			if KEYWORDS[word] then
				kind = "keyword"
			elseif BOOLEANS[word] then
				kind = "boolean"
			elseif BUILTINS[word] then
				kind = "builtin"
			else
				local peek = string.match(source, "^%s*([%(])", j)
				if peek == "(" then
					kind = "func"
				end
			end
			tokens[#tokens + 1] = { kind = kind, text = word }
			i = j

		-- Multi-character operators / punctuation
		else
			local two = string.sub(source, i, i + 1)
			local three = string.sub(source, i, i + 2)
			if three == "..." or three == "..=" then
				tokens[#tokens + 1] = { kind = "op", text = three }
				i = i + 3
			elseif
				two == "=="
				or two == "~="
				or two == "<="
				or two == ">="
				or two == ".."
				or two == "+="
				or two == "-="
				or two == "*="
				or two == "/="
				or two == "//"
				or two == "->"
				or two == "::"
			then
				tokens[#tokens + 1] = { kind = "op", text = two }
				i = i + 2
			else
				tokens[#tokens + 1] = { kind = "op", text = ch }
				i = i + 1
			end
		end
	end

	return tokens
end

function Highlighter.Format(source, enabled)
	source = tostring(source or "")
	if enabled == false then
		return Util.escape(source)
	end
	local tokens = Highlighter.Tokenize(source)
	local parts = table.create and table.create(#tokens) or {}
	for idx, tok in tokens do
		local kind = tok.kind
		if kind == "ws" or kind == "ident" then
			parts[idx] = Util.escape(tok.text)
		elseif kind == "keyword" then
			parts[idx] = wrap(S.keyword, tok.text)
		elseif kind == "boolean" then
			parts[idx] = wrap(S.boolean, tok.text)
		elseif kind == "builtin" then
			parts[idx] = wrap(S.builtin, tok.text)
		elseif kind == "string" then
			parts[idx] = wrap(S.string, tok.text)
		elseif kind == "number" then
			parts[idx] = wrap(S.number, tok.text)
		elseif kind == "comment" then
			parts[idx] = wrap(S.comment, tok.text)
		elseif kind == "func" then
			parts[idx] = wrap(S.func, tok.text)
		else
			parts[idx] = wrap(S.operator, tok.text)
		end
	end
	return table.concat(parts)
end

-- Returns ok (boolean), message (string)
function Highlighter.Validate(source, chunkName)
	source = tostring(source or "")

	-- Prefer real Luau compilation check when loadstring is allowed
	if type(loadstring) == "function" then
		local callOk, fn, err = pcall(loadstring, source, chunkName or "@script.lua")
		if callOk then
			if type(fn) == "function" then
				return true, "Valid Luau syntax"
			end
			return false, tostring(err or "Syntax error")
		end
	end

	-- Pure-Luau structural fallback (for standard LocalScripts where loadstring is disabled)
	local tokens = Highlighter.Tokenize(source)
	local openers = { ["("] = ")", ["{"] = "}", ["["] = "]" }
	local closers = { [")"] = "(", ["}"] = "{", ["]"] = "[" }
	local stack = {}
	local line = 1

	for _, tok in tokens do
		if tok.unclosed then
			return false, string.format("Line %d: unclosed %s", line, tok.kind)
		end
		if tok.kind == "op" then
			if openers[tok.text] then
				table.insert(stack, { ch = tok.text, line = line })
			elseif closers[tok.text] then
				local top = stack[#stack]
				if not top or top.ch ~= closers[tok.text] then
					return false, string.format("Line %d: unexpected '%s'", line, tok.text)
				end
				table.remove(stack)
			end
		elseif tok.kind == "keyword" then
			if tok.text == "function" or tok.text == "do" or tok.text == "then" or tok.text == "repeat" then
				-- Avoid double-counting `elseif ... then`
				if tok.text == "then" and stack[#stack] and stack[#stack].ch == "elseif" then
					stack[#stack].ch = "then"
				else
					table.insert(stack, { ch = tok.text, line = line })
				end
			elseif tok.text == "elseif" then
				if stack[#stack] and stack[#stack].ch == "then" then
					stack[#stack].ch = "elseif"
				end
			elseif tok.text == "until" then
				local top = stack[#stack]
				if not top or top.ch ~= "repeat" then
					return false, string.format("Line %d: unexpected 'until'", line)
				end
				table.remove(stack)
			elseif tok.text == "end" then
				local top = stack[#stack]
				if not top or (top.ch ~= "function" and top.ch ~= "do" and top.ch ~= "then") then
					return false, string.format("Line %d: unexpected 'end'", line)
				end
				table.remove(stack)
			end
		end
		local _, nl = string.gsub(tok.text, "\n", "")
		line = line + nl
	end

	if #stack > 0 then
		local top = stack[#stack]
		return false, string.format("Line %d: unclosed '%s'", top.line, top.ch)
	end

	return true, "Valid syntax"
end

return Highlighter
