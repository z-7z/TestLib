local Templates = {}

Templates.List = {
	{
		Id = "client_ui",
		Name = "Client UI Controller",
		DefaultFile = "UIController.client.lua",
		Category = "Client",
		Kind = "LocalScript",
		Description = "Starter LocalScript with PlayerGui mounting and UserInputService keybinds.",
		Content = [[-- Client UI Controller
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local state = {
	enabled = true,
	toggleKey = Enum.KeyCode.RightShift,
}

local function setVisible(visible)
	state.enabled = visible
	print("[UIController] Visible:", visible)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == state.toggleKey then
		setVisible(not state.enabled)
	end
end)

print("[UIController] Ready for", player.Name, "in", playerGui.Name)
]],
	},
	{
		Id = "server_data",
		Name = "Server Data Manager",
		DefaultFile = "DataManager.server.lua",
		Category = "Server",
		Kind = "ServerScript",
		Description = "Server player lifecycle handler with safe session caching and save hooks.",
		Content = [[-- Server Data Manager
local Players = game:GetService("Players")

local DEFAULT_DATA = {
	Coins = 100,
	Level = 1,
	Settings = {
		Music = true,
		Shadows = true,
	},
}

local sessions = {}

local function cloneDefaults()
	return {
		Coins = DEFAULT_DATA.Coins,
		Level = DEFAULT_DATA.Level,
		Settings = table.clone(DEFAULT_DATA.Settings),
	}
end

local function onPlayerAdded(player)
	sessions[player.UserId] = cloneDefaults()
	print("[DataManager] Loaded profile for", player.Name)
end

local function onPlayerRemoving(player)
	local profile = sessions[player.UserId]
	if profile then
		sessions[player.UserId] = nil
		print("[DataManager] Saved profile for", player.Name)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
]],
	},
	{
		Id = "module_util",
		Name = "Utility Module",
		DefaultFile = "Utilities.lua",
		Category = "Module",
		Kind = "ModuleScript",
		Description = "Reusable ModuleScript with table helpers, clamping, and safe invocation.",
		Content = [[-- Utility Module
local Utilities = {}

function Utilities.Lerp(a, b, alpha)
	return a + (b - a) * math.clamp(alpha, 0, 1)
end

function Utilities.DeepCopy(source)
	if type(source) ~= "table" then
		return source
	end
	local copy = {}
	for key, value in source do
		copy[key] = Utilities.DeepCopy(value)
	end
	return copy
end

function Utilities.SafeCall(fn, ...)
	local ok, result = pcall(fn, ...)
	if not ok then
		warn("[Utilities]", result)
		return nil
	end
	return result
end

return Utilities
]],
	},
	{
		Id = "module_signal",
		Name = "Signal & Cleanup",
		DefaultFile = "Signal.lua",
		Category = "Module",
		Kind = "ModuleScript",
		Description = "Lightweight event Signal class with Connect, Once, Fire, and Destroy.",
		Content = [[-- Lightweight Signal Module
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _listeners = {} }, Signal)
end

function Signal:Connect(callback)
	local token = { fn = callback, once = false }
	self._listeners[token] = true
	return {
		Disconnect = function()
			self._listeners[token] = nil
		end,
	}
end

function Signal:Once(callback)
	local conn
	conn = self:Connect(function(...)
		conn.Disconnect()
		callback(...)
	end)
	return conn
end

function Signal:Fire(...)
	for token in table.clone(self._listeners) do
		if self._listeners[token] then
			task.spawn(token.fn, ...)
		end
	end
end

function Signal:Destroy()
	table.clear(self._listeners)
end

return Signal
]],
	},
	{
		Id = "config_module",
		Name = "Config Settings Table",
		DefaultFile = "Config.lua",
		Category = "Config",
		Kind = "Config Module",
		Description = "Structured project configuration table with environment toggles and constants.",
		Content = [[-- Project Configuration
local Config = {
	AppName = "Lunor Hub",
	Version = "2.0.0",
	Debug = false,
	Network = {
		Timeout = 15,
		RetryCount = 3,
	},
	Defaults = {
		AutoSave = true,
		AutoSaveInterval = 2,
		Theme = "Dark",
	},
}

return Config
]],
	},
	{
		Id = "remote_client",
		Name = "Remote Event Client",
		DefaultFile = "Network.client.lua",
		Category = "Client",
		Kind = "LocalScript",
		Description = "Client-side RemoteEvent wrapper with dispatch queue and error protection.",
		Content = [[-- Remote Event Client
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:FindFirstChild("Remotes")

local function dispatch(eventName, payload)
	if not remotes then
		warn("[Network] Remotes folder not found")
		return false
	end
	local remote = remotes:FindFirstChild(eventName)
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(payload)
		return true
	end
	return false
end

dispatch("ClientReady", { timestamp = os.time() })
]],
	},
	{
		Id = "remote_server",
		Name = "Remote Event Router",
		DefaultFile = "Router.server.lua",
		Category = "Server",
		Kind = "ServerScript",
		Description = "Validated server-side RemoteEvent router with rate limiting per player.",
		Content = [[-- Server Remote Router
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
folder.Name = "Remotes"
folder.Parent = ReplicatedStorage

local handlers = {}
local lastCall = {}

local function register(name, cooldown, fn)
	local remote = folder:FindFirstChild(name) or Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = folder
	handlers[name] = fn

	remote.OnServerEvent:Connect(function(player, payload)
		local key = player.UserId .. ":" .. name
		local now = os.clock()
		if lastCall[key] and (now - lastCall[key]) < cooldown then
			return
		end
		lastCall[key] = now
		local ok, err = pcall(fn, player, payload)
		if not ok then
			warn("[Router]", name, err)
		end
	end)
end

register("Ping", 0.5, function(player)
	print("[Router] Ping from", player.Name)
end)
]],
	},
	{
		Id = "lunor_window",
		Name = "Lunor Classic Window",
		DefaultFile = "MyScript.client.lua",
		Category = "Client",
		Kind = "LocalScript",
		Description = "Starter script using Lunor Hub's classic CreateWindow / AddSection API.",
		Content = [[-- Lunor Hub Starter Window
local BUNDLE_URL = "https://raw.githubusercontent.com/z-7z/TestLib/refs/heads/main/Bundle.lua"
local Library = loadstring(game:HttpGet(BUNDLE_URL))()

local Window = Library:CreateWindow({
	Title = "My Script",
	ToggleKey = Enum.KeyCode.RightShift,
})

local Home = Window:AddNav({ Id = "home", Icon = "grid", Title = "Main" })
local Tab = Home:AddTab({ Id = "general", Name = "General", Icon = "code" })
local Section = Tab:AddSection("Controls")

Section:AddToggle({
	Name = "Enable Feature",
	Default = false,
	Flag = "Enabled",
	Callback = function(value)
		print("Feature enabled:", value)
	end,
})

Section:AddButton({
	Name = "Notify",
	Callback = function()
		Window:Notify({ Title = "Lunor Hub", Content = "Action triggered.", Type = "success" })
	end,
})
]],
	},
}

function Templates.GetById(id)
	for _, tpl in Templates.List do
		if tpl.Id == id then
			return tpl
		end
	end
	return nil
end

function Templates.DefaultContent(filename)
	local lower = string.lower(tostring(filename or ""))
	if string.sub(lower, -11) == ".client.lua" then
		return "-- " .. filename .. "\nlocal Players = game:GetService(\"Players\")\nlocal player = Players.LocalPlayer\n\nprint(\"Loaded " .. filename .. " for\", player.Name)\n"
	elseif string.sub(lower, -11) == ".server.lua" then
		return "-- " .. filename .. "\nlocal Players = game:GetService(\"Players\")\n\nprint(\"Server script started: " .. filename .. "\")\n"
	elseif string.sub(lower, -5) == ".json" then
		return "{\n\t\"name\": \"config\",\n\t\"enabled\": true\n}\n"
	end
	local modName = string.match(filename or "Module", "^([A-Za-z_][A-Za-z0-9_]*)") or "Module"
	return "-- " .. filename .. "\nlocal " .. modName .. " = {}\n\nfunction " .. modName .. ".Init()\n\treturn true\nend\n\nreturn " .. modName .. "\n"
end

return Templates
