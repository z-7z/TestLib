local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local BUNDLE_URL = "https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua"

local function getClientHttpGet()
	local ok, fn = pcall(function()
		return game.HttpGet
	end)
	if ok and type(fn) == "function" then
		return fn
	end
	return nil
end

local function checkHttpAvailability()
	local isClientOk, isClient = pcall(RunService.IsClient, RunService)
	local isServerOk, isServer = pcall(RunService.IsServer, RunService)
	isClient = isClientOk and isClient == true or false
	isServer = isServerOk and isServer == true or false

	local httpGet = getClientHttpGet()

	local canReadEnabled, httpEnabled = pcall(function()
		return HttpService.HttpEnabled
	end)
	local httpServiceEnabled = canReadEnabled and httpEnabled == true

	if httpServiceEnabled or httpGet then
		return true, {
			isClient = isClient,
			isServer = isServer,
			httpServiceEnabled = httpServiceEnabled,
			httpGet = httpGet,
		}
	end

	if isClient and not isServer then
		return false,
			"HTTP requests are not available in this client context. "
				.. "Standard Roblox LocalScripts cannot call HttpService directly; "
				.. "enable HTTP requests on the server and proxy the download, "
				.. "or run in a client environment that provides game:HttpGet."
	end

	if canReadEnabled and httpEnabled == false then
		return false,
			"HTTP requests are disabled (HttpService.HttpEnabled is false). "
				.. "Enable 'Allow HTTP Requests' in Game Settings > Security."
	end

	return false, "HTTP requests are unavailable because HttpService could not be accessed."
end

local function fetchViaHttpService(url)
	local hasRequestAsync, requestAsyncFn = pcall(function()
		return HttpService.RequestAsync
	end)

	if hasRequestAsync and type(requestAsyncFn) == "function" then
		local ok, response = pcall(requestAsyncFn, HttpService, {
			Url = url,
			Method = "GET",
			Headers = {
				Accept = "text/plain",
			},
		})
		if not ok then
			return false, "network", "HttpService:RequestAsync failed: " .. tostring(response)
		end
		if type(response) ~= "table" then
			return false,
				"http",
				"HttpService:RequestAsync returned an invalid response (" .. typeof(response) .. ")"
		end
		local statusCode = tonumber(response.StatusCode)
		if not response.Success or not statusCode or statusCode < 200 or statusCode >= 300 then
			local statusText = response.StatusMessage and tostring(response.StatusMessage) or "Unknown Status"
			return false,
				"http",
				string.format("HTTP %s (%s) while fetching %s", tostring(response.StatusCode or "?"), statusText, url)
		end
		return true, "ok", response.Body
	end

	local hasGetAsync, getAsyncFn = pcall(function()
		return HttpService.GetAsync
	end)
	if hasGetAsync and type(getAsyncFn) == "function" then
		local ok, body = pcall(getAsyncFn, HttpService, url, true)
		if not ok then
			return false, "network", "HttpService:GetAsync failed: " .. tostring(body)
		end
		return true, "ok", body
	end

	return false, "unavailable", "HttpService provides neither RequestAsync nor GetAsync"
end

local function fetchViaHttpGet(httpGet, url)
	local ok, body = pcall(httpGet, game, url)
	if not ok then
		return false, "network", "game:HttpGet failed: " .. tostring(body)
	end
	return true, "ok", body
end

local function downloadBundle(url, env)
	local attempts = {}

	if env.isClient and not env.isServer then
		if env.httpGet then
			local ok, kind, result = fetchViaHttpGet(env.httpGet, url)
			if ok then
				return true, result
			end
			table.insert(attempts, result)
			if kind == "http" then
				return false, result
			end
		end
		if env.httpServiceEnabled then
			local ok, kind, result = fetchViaHttpService(url)
			if ok then
				return true, result
			end
			table.insert(attempts, result)
			if kind == "http" then
				return false, result
			end
		end
	else
		if env.httpServiceEnabled then
			local ok, kind, result = fetchViaHttpService(url)
			if ok then
				return true, result
			end
			table.insert(attempts, result)
			if kind == "http" then
				return false, result
			end
		end
		if env.httpGet then
			local ok, _, result = fetchViaHttpGet(env.httpGet, url)
			if ok then
				return true, result
			end
			table.insert(attempts, result)
		end
	end

	if #attempts == 0 then
		return false, "No supported HTTP transport is available."
	end

	return false, "Failed to download Bundle.lua (" .. table.concat(attempts, "; ") .. ")"
end

local function validateResponseBody(body, url)
	if type(body) ~= "string" then
		return false, "Invalid HTTP response body: expected string, got " .. typeof(body)
	end

	local trimmed = string.match(body, "^%s*(.-)%s*$")
	if trimmed == "" then
		return false, "HTTP response body is empty for " .. url
	end

	if trimmed == "404: Not Found" or string.match(trimmed, "^404:") then
		return false, "GitHub returned 404: Not Found for " .. url
	end

	if string.match(trimmed, "^[45]%d%d:") then
		return false, "GitHub returned an error response (" .. string.sub(trimmed, 1, 80) .. ") for " .. url
	end

	local lowerHead = string.lower(string.sub(trimmed, 1, 64))
	if string.find(lowerHead, "^<!doctype%s+html") or string.find(lowerHead, "^<html") then
		return false, "Expected Lua source code but received an HTML response from " .. url
	end

	return true, body
end

local function loadLibraryFromGitHub(url)
	if type(url) ~= "string" or url == "" then
		error("Bundle URL must be a non-empty string.", 0)
	end

	-- 1. Check that HTTP requests are available
	local httpOk, envOrErr = checkHttpAvailability()
	if not httpOk then
		error(envOrErr, 0)
	end

	-- 2. Download Bundle.lua from GitHub (handling network errors)
	local downloadOk, bodyOrErr = downloadBundle(url, envOrErr)
	if not downloadOk then
		error(bodyOrErr, 0)
	end

	-- 3. Check the HTTP response
	local validOk, sourceOrErr = validateResponseBody(bodyOrErr, url)
	if not validOk then
		error(sourceOrErr, 0)
	end

	-- 4. Compile and initialize the downloaded library
	local compiler = loadstring
	if type(compiler) ~= "function" then
		error(
			"loadstring is not available in this context. "
				.. "Enable ServerScriptService.LoadStringEnabled on the server, "
				.. "or run in an environment that provides loadstring.",
			0
		)
	end

	local callOk, chunk, compileErr = pcall(compiler, sourceOrErr, "@TestLib/Bundle.lua")
	if not callOk then
		error(
			"loadstring could not be called: "
				.. tostring(chunk)
				.. " (Ensure ServerScriptService.LoadStringEnabled is enabled if running in Roblox Studio.)",
			0
		)
	end

	if type(chunk) ~= "function" then
		error("Syntax error while compiling Bundle.lua: " .. tostring(compileErr or "unknown error"), 0)
	end

	local initOk, library = pcall(chunk)
	if not initOk then
		error("Runtime error while initializing Bundle.lua: " .. tostring(library), 0)
	end

	-- 5. Validate and return the Library API
	if type(library) ~= "table" or type(library.CreateWindow) ~= "function" then
		error("Bundle.lua did not return a valid Library API table (missing CreateWindow).", 0)
	end

	return library
end

local loaded, Library = pcall(loadLibraryFromGitHub, BUNDLE_URL)
if not loaded then
	local errorMessage = string.format(
		"[TestLib] Failed to load library from %s\nReason: %s",
		BUNDLE_URL,
		tostring(Library)
	)
	warn(errorMessage)
	error(errorMessage, 0)
end

-- Launch the redesigned Lunor Hub script development dashboard.
-- (Classic Library:CreateWindow({ ... }) API remains fully supported.)
local Hub = Library:CreateHub({
	Title = "Lunor Hub",
	Greeting = "Welcome Back, Developer",
	Name = "LunorHub",
	ToggleKey = Enum.KeyCode.RightShift,
	Draggable = true,
})

Hub.NavChanged:Connect(function(pageId)
	print("[Lunor Hub] Active view:", pageId)
end)

Hub:Notify({
	Title = "Lunor Hub Ready",
	Content = "Workspace loaded (" .. Hub.Store:GetBackendName() .. " storage).",
	Type = "success",
	Duration = 3,
})
