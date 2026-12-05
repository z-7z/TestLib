local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Util = require(script.Parent.Util)
local Templates = require(script.Parent.Templates)

local Storage = {}
Storage.__index = Storage

local STORAGE_FOLDER = "LunorHub"
local STORAGE_FILE = "LunorHub/workspace_v2.json"
local PLUGIN_KEY = "LunorHub_Workspace_v2"
local ATTR_KEY = "LunorHub_Workspace_v2"

local DEFAULT_SETTINGS = {
	AutoSave = true,
	AutoSaveInterval = 2,
	SyntaxHighlight = true,
	LineNumbers = true,
	FontSize = 13,
	DefaultExt = ".lua",
	ToggleKey = "RightShift",
	ScriptQuota = 20,
	StorageQuotaBytes = 16384,
}

local function detectBackend(options)
	options = options or {}

	if type(options.Storage) == "table" and type(options.Storage.Load) == "function" and type(options.Storage.Save) == "function" then
		return {
			name = options.Storage.Name or "Custom",
			load = function()
				local ok, data = pcall(options.Storage.Load)
				return ok and data or nil
			end,
			save = function(json)
				local ok, err = pcall(options.Storage.Save, json)
				return ok, err
			end,
		}
	end

	if options.Plugin then
		local pluginRef = options.Plugin
		local canRead = pcall(function()
			return type(pluginRef.GetSetting) == "function" and type(pluginRef.SetSetting) == "function"
		end)
		if canRead then
			return {
				name = "PluginSetting",
				load = function()
					local ok, data = pcall(pluginRef.GetSetting, pluginRef, PLUGIN_KEY)
					return ok and type(data) == "string" and data or nil
				end,
				save = function(json)
					local ok, err = pcall(pluginRef.SetSetting, pluginRef, PLUGIN_KEY, json)
					return ok, err
				end,
			}
		end
	end

	local hasFs = type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function"
	if hasFs then
		return {
			name = "FileSystem",
			load = function()
				local okExists, exists = pcall(isfile, STORAGE_FILE)
				if not okExists or not exists then
					return nil
				end
				local okRead, content = pcall(readfile, STORAGE_FILE)
				return okRead and type(content) == "string" and content or nil
			end,
			save = function(json)
				if type(makefolder) == "function" then
					local hasFolder = type(isfolder) == "function" and select(2, pcall(isfolder, STORAGE_FOLDER))
					if not hasFolder then
						pcall(makefolder, STORAGE_FOLDER)
					end
				end
				local okWrite, err = pcall(writefile, STORAGE_FILE, json)
				return okWrite, err
			end,
		}
	end

	local lp = Players.LocalPlayer
	if lp and type(lp.GetAttribute) == "function" and type(lp.SetAttribute) == "function" then
		return {
			name = "SessionAttr",
			load = function()
				local ok, val = pcall(lp.GetAttribute, lp, ATTR_KEY)
				return ok and type(val) == "string" and val ~= "" and val or nil
			end,
			save = function(json)
				local ok, err = pcall(lp.SetAttribute, lp, ATTR_KEY, json)
				return ok, err
			end,
		}
	end

	local memoryBlob = nil
	return {
		name = "Memory",
		load = function()
			return memoryBlob
		end,
		save = function(json)
			memoryBlob = json
			return true
		end,
	}
end

local function createDefaultData()
	local now = Util.now()
	if now <= 0 then
		now = 1789464000
	end

	local p1 = {
		Id = "proj_lunor_core",
		Name = "Lunor Core",
		Description = "Main client UI & runtime",
		Language = "Luau",
		Status = "Active",
		Color = "green",
		CreatedAt = now - 86400 * 6,
		UpdatedAt = now - 120,
		Nodes = {
			{
				Id = "f_main",
				Name = "Main.client.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 6,
				UpdatedAt = now - 120,
				SavedAt = now - 120,
				Content = [[-- Lunor Core — Entry Client Script
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(script.Parent.Config)
local UI = require(script.Parent.UI)
local Utilities = require(script.Parent.Utilities)

local player = Players.LocalPlayer

local function bootstrap()
	local startedAt = os.clock()
	UI.Mount(player:WaitForChild("PlayerGui"), Config)

	local elapsed = math.round((os.clock() - startedAt) * 1000)
	Utilities.Log("Lunor Core initialized in " .. tostring(elapsed) .. "ms")
	return true
end

local ok, err = pcall(bootstrap)
if not ok then
	warn("[LunorCore] Startup error:", err)
end
]],
			},
			{
				Id = "f_config",
				Name = "Config.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 5,
				UpdatedAt = now - 900,
				SavedAt = now - 900,
				Content = [[-- Lunor Core Configuration
local Config = {
	Name = "Lunor Hub",
	Version = "2.4.0",
	ToggleKey = Enum.KeyCode.RightShift,
	AutoSave = true,
	AutoSaveDelay = 2,
	Palette = {
		Background = "#0B0B0B",
		Card = "#151515",
		Accent = "#3478F6",
		Success = "#35D878",
	},
	Features = {
		SyntaxHighlight = true,
		LineNumbers = true,
		LiveSearch = true,
	},
}

return Config
]],
			},
			{
				Id = "f_ui",
				Name = "UI.lua",
				Type = "file",
				ParentId = nil,
				Modified = true,
				CreatedAt = now - 86400 * 4,
				UpdatedAt = now - 300,
				SavedAt = now - 2400,
				Content = [[-- UI Mounting & Theme Helpers
local TweenService = game:GetService("TweenService")

local UI = {}

local FAST = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

function UI.Tween(instance, goal)
	local tween = TweenService:Create(instance, FAST, goal)
	tween:Play()
	return tween
end

function UI.Mount(playerGui, config)
	local existing = playerGui:FindFirstChild(config.Name)
	if existing then
		existing:Destroy()
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = config.Name
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.Parent = playerGui
	return screen
end

return UI
]],
			},
			{
				Id = "f_utilities",
				Name = "Utilities.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 4,
				UpdatedAt = now - 3600,
				SavedAt = now - 3600,
				Content = [[-- Shared Utility Helpers
local Utilities = {}

function Utilities.Log(message)
	print("[Lunor]", tostring(message))
end

function Utilities.Clamp(value, minVal, maxVal)
	return math.clamp(value, minVal, maxVal)
end

function Utilities.FormatBytes(bytes)
	if bytes >= 1024 then
		return string.format("%.1f KB", bytes / 1024)
	end
	return string.format("%d B", bytes)
end

function Utilities.Debounce(waitTime, fn)
	local token = 0
	return function(...)
		token += 1
		local current = token
		local args = table.pack(...)
		task.delay(waitTime, function()
			if current == token then
				fn(table.unpack(args, 1, args.n))
			end
		end)
	end
end

return Utilities
]],
			},
			{
				Id = "f_functions",
				Name = "Functions.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 3,
				UpdatedAt = now - 5400,
				SavedAt = now - 5400,
				Content = [[-- Functional Actions & Event Bindings
local Functions = {}

local registry = {}

function Functions.Register(name, handler)
	assert(type(name) == "string", "Action name must be a string")
	assert(type(handler) == "function", "Handler must be a function")
	registry[name] = handler
end

function Functions.Invoke(name, ...)
	local handler = registry[name]
	if not handler then
		warn("[Functions] Unknown action:", name)
		return false, nil
	end
	return pcall(handler, ...)
end

function Functions.List()
	local names = {}
	for key in registry do
		table.insert(names, key)
	end
	table.sort(names)
	return names
end

return Functions
]],
			},
			{
				Id = "dir_modules",
				Name = "modules",
				Type = "folder",
				ParentId = nil,
				CreatedAt = now - 86400 * 3,
				UpdatedAt = now - 7200,
			},
			{
				Id = "dir_components",
				Name = "components",
				Type = "folder",
				ParentId = "dir_modules",
				CreatedAt = now - 86400 * 2,
				UpdatedAt = now - 7200,
			},
			{
				Id = "f_signal",
				Name = "Signal.lua",
				Type = "file",
				ParentId = "dir_modules",
				Modified = false,
				CreatedAt = now - 86400 * 2,
				UpdatedAt = now - 7200,
				SavedAt = now - 7200,
				Content = Templates.GetById("module_signal").Content,
			},
			{
				Id = "f_card",
				Name = "Card.lua",
				Type = "file",
				ParentId = "dir_components",
				Modified = false,
				CreatedAt = now - 86400 * 1,
				UpdatedAt = now - 10800,
				SavedAt = now - 10800,
				Content = [[-- Dark Card Component
local Card = {}

function Card.Create(parent, radius)
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.fromHex("#151515")
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 18)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromHex("#242424")
	stroke.Thickness = 1
	stroke.Parent = frame

	return frame
end

return Card
]],
			},
			{
				Id = "dir_server",
				Name = "server",
				Type = "folder",
				ParentId = nil,
				CreatedAt = now - 86400 * 2,
				UpdatedAt = now - 14400,
			},
			{
				Id = "f_router",
				Name = "Router.server.lua",
				Type = "file",
				ParentId = "dir_server",
				Modified = false,
				CreatedAt = now - 86400 * 2,
				UpdatedAt = now - 14400,
				SavedAt = now - 14400,
				Content = Templates.GetById("remote_server").Content,
			},
		},
	}

	local p2 = {
		Id = "proj_combat",
		Name = "Combat Engine",
		Description = "Hitboxes & skill cooldowns",
		Language = "Luau",
		Status = "In Progress",
		Color = "blue",
		CreatedAt = now - 86400 * 12,
		UpdatedAt = now - 3600 * 5,
		Nodes = {
			{
				Id = "c_main",
				Name = "Combat.client.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 10,
				UpdatedAt = now - 3600 * 5,
				SavedAt = now - 3600 * 5,
				Content = [[-- Combat Input Controller
local UserInputService = game:GetService("UserInputService")
local Cooldowns = require(script.Parent.Cooldowns)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.Q and Cooldowns.Ready("Dash", 1.5) then
		print("[Combat] Dash triggered")
	end
end)
]],
			},
			{
				Id = "c_server",
				Name = "Validator.server.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 9,
				UpdatedAt = now - 3600 * 8,
				SavedAt = now - 3600 * 8,
				Content = [[-- Server Hit Validation
local MAX_REACH = 14

local function validateHit(origin, target)
	if not origin or not target then
		return false
	end
	return (origin.Position - target.Position).Magnitude <= MAX_REACH
end

print("[Validator] Active reach:", MAX_REACH)
]],
			},
			{
				Id = "c_cd",
				Name = "Cooldowns.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 8,
				UpdatedAt = now - 3600 * 12,
				SavedAt = now - 3600 * 12,
				Content = [[-- Ability Cooldown Tracker
local Cooldowns = {}
local stamps = {}

function Cooldowns.Ready(key, duration)
	local now = os.clock()
	if stamps[key] and (now - stamps[key]) < duration then
		return false
	end
	stamps[key] = now
	return true
end

function Cooldowns.Remaining(key, duration)
	local last = stamps[key]
	if not last then
		return 0
	end
	return math.max(0, duration - (os.clock() - last))
end

return Cooldowns
]],
			},
		},
	}

	local p3 = {
		Id = "proj_admin",
		Name = "Admin Suite",
		Description = "Moderation & command parser",
		Language = "Luau",
		Status = "In Progress",
		Color = "yellow",
		CreatedAt = now - 86400 * 18,
		UpdatedAt = now - 86400,
		Nodes = {
			{
				Id = "a_cmd",
				Name = "Commands.server.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 18,
				UpdatedAt = now - 86400,
				SavedAt = now - 86400,
				Content = [[-- Admin Command Registry
local Commands = {}

function Commands.Parse(text)
	local parts = string.split(text, " ")
	local name = string.lower(parts[1] or "")
	table.remove(parts, 1)
	return name, parts
end

print("[AdminSuite] Command parser online")
]],
			},
			{
				Id = "a_perms",
				Name = "Permissions.lua",
				Type = "file",
				ParentId = nil,
				Modified = false,
				CreatedAt = now - 86400 * 16,
				UpdatedAt = now - 86400 * 2,
				SavedAt = now - 86400 * 2,
				Content = [[-- Role Permission Levels
local Permissions = {
	Owner = 100,
	Admin = 70,
	Moderator = 40,
	Member = 10,
}

function Permissions.HasAccess(rank, required)
	return (rank or 0) >= (required or 0)
end

return Permissions
]],
			},
		},
	}

	return {
		Version = 2,
		ActiveProjectId = p1.Id,
		ActiveFolderId = nil,
		ActiveFileId = "f_main",
		OpenTabs = {
			{ ProjectId = p1.Id, FileId = "f_main" },
			{ ProjectId = p1.Id, FileId = "f_config" },
		},
		Settings = table.clone(DEFAULT_SETTINGS),
		Projects = { p1, p2, p3 },
		Activity = {
			{ Action = "edit", Label = "Main.client.lua", Project = "Lunor Core", Timestamp = now - 120 },
			{ Action = "edit", Label = "UI.lua", Project = "Lunor Core", Timestamp = now - 300 },
			{ Action = "save", Label = "Config.lua", Project = "Lunor Core", Timestamp = now - 900 },
			{ Action = "save", Label = "Utilities.lua", Project = "Lunor Core", Timestamp = now - 3600 },
			{ Action = "create", Label = "Functions.lua", Project = "Lunor Core", Timestamp = now - 5400 },
		},
		EditBuckets = { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 },
		LastSavedAt = now - 120,
		TotalEdits = 14,
	}
end

local function sanitizeSettings(raw)
	local out = table.clone(DEFAULT_SETTINGS)
	if type(raw) == "table" then
		for k, v in raw do
			if DEFAULT_SETTINGS[k] ~= nil and type(v) == type(DEFAULT_SETTINGS[k]) then
				out[k] = v
			end
		end
	end
	return out
end

function Storage.new(options)
	local self = setmetatable({}, Storage)
	self.options = options or {}
	self.backend = detectBackend(self.options)
	self.Changed = Util.Signal.new()
	self.FileUpdated = Util.Signal.new()
	self.Persisted = Util.Signal.new()
	self._saveToken = 0
	self._destroyed = false

	local loaded = self:_loadFromBackend()
	if loaded then
		self.data = loaded
	else
		self.data = createDefaultData()
		self:Persist(true)
	end

	return self
end

function Storage:_loadFromBackend()
	local raw = self.backend.load()
	if type(raw) ~= "string" or raw == "" then
		return nil
	end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(decoded) ~= "table" or type(decoded.Projects) ~= "table" or #decoded.Projects == 0 then
		return nil
	end
	decoded.Settings = sanitizeSettings(decoded.Settings)
	decoded.OpenTabs = type(decoded.OpenTabs) == "table" and decoded.OpenTabs or {}
	decoded.Activity = type(decoded.Activity) == "table" and decoded.Activity or {}
	decoded.EditBuckets = type(decoded.EditBuckets) == "table" and #decoded.EditBuckets >= 6 and decoded.EditBuckets
		or { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 }
	decoded.TotalEdits = tonumber(decoded.TotalEdits) or 0
	decoded.LastSavedAt = tonumber(decoded.LastSavedAt) or Util.now()

	local activeExists = false
	for _, proj in decoded.Projects do
		proj.Nodes = type(proj.Nodes) == "table" and proj.Nodes or {}
		proj.Language = proj.Language or "Luau"
		proj.Status = proj.Status or "Active"
		proj.Color = proj.Color or "blue"
		if proj.Id == decoded.ActiveProjectId then
			activeExists = true
		end
	end
	if not activeExists then
		decoded.ActiveProjectId = decoded.Projects[1].Id
		decoded.ActiveFolderId = nil
	end
	return decoded
end

function Storage:GetBackendName()
	return self.backend.name
end

function Storage:GetSettings()
	return self.data.Settings
end

function Storage:UpdateSetting(key, value)
	if DEFAULT_SETTINGS[key] == nil then
		return
	end
	self.data.Settings[key] = value
	self:Persist(true)
	self.Changed:Fire("settings", key)
end

function Storage:_recordActivity(action, label, projectName)
	local list = self.data.Activity
	table.insert(list, 1, {
		Action = action,
		Label = label,
		Project = projectName or "",
		Timestamp = Util.now(),
	})
	while #list > 30 do
		table.remove(list)
	end
	local buckets = self.data.EditBuckets
	if #buckets > 0 then
		buckets[#buckets] = math.min(24, (buckets[#buckets] or 1) + 1)
	end
	self.data.TotalEdits = (self.data.TotalEdits or 0) + 1
end

function Storage:Persist(silent)
	local okEnc, json = pcall(HttpService.JSONEncode, HttpService, self.data)
	if not okEnc then
		return false, tostring(json)
	end
	self.data.LastSavedAt = Util.now()
	local okSave, err = self.backend.save(json)
	if okSave and not silent then
		self.Persisted:Fire(self.data.LastSavedAt)
	end
	return okSave, err
end

function Storage:ScheduleAutoSave(projectId, fileId)
	local settings = self.data.Settings
	if not settings.AutoSave then
		return
	end
	self._saveToken = self._saveToken + 1
	local token = self._saveToken
	local delaySec = math.clamp(tonumber(settings.AutoSaveInterval) or 2, 0.5, 60)
	task.delay(delaySec, function()
		if self._destroyed or token ~= self._saveToken then
			return
		end
		if projectId and fileId then
			self:SaveFile(projectId, fileId, true)
		else
			self:SaveAll()
		end
	end)
end

-- Project accessors
function Storage:GetProjects()
	return self.data.Projects
end

function Storage:GetProject(projectId)
	for _, proj in self.data.Projects do
		if proj.Id == projectId then
			return proj
		end
	end
	return nil
end

function Storage:GetActiveProject()
	local proj = self:GetProject(self.data.ActiveProjectId)
	if not proj and #self.data.Projects > 0 then
		proj = self.data.Projects[1]
		self.data.ActiveProjectId = proj.Id
		self.data.ActiveFolderId = nil
	end
	return proj
end

function Storage:SetActiveProject(projectId)
	local proj = self:GetProject(projectId)
	if not proj then
		return false
	end
	self.data.ActiveProjectId = proj.Id
	self.data.ActiveFolderId = nil
	self:Persist(true)
	self.Changed:Fire("activeProject", proj.Id)
	return true
end

function Storage:GetActiveFolderId()
	local proj = self:GetActiveProject()
	if not proj or not self.data.ActiveFolderId then
		return nil
	end
	local node = self:GetNode(proj.Id, self.data.ActiveFolderId)
	if not node or node.Type ~= "folder" then
		self.data.ActiveFolderId = nil
		return nil
	end
	return node.Id
end

function Storage:SetActiveFolder(folderId)
	local proj = self:GetActiveProject()
	if not proj then
		return
	end
	if folderId ~= nil then
		local node = self:GetNode(proj.Id, folderId)
		if not node or node.Type ~= "folder" then
			return
		end
	end
	self.data.ActiveFolderId = folderId
	self.Changed:Fire("activeFolder", folderId)
end

function Storage:CreateProject(cfg)
	cfg = cfg or {}
	local name = Util.trim(cfg.Name or "")
	if name == "" then
		return nil, "Project name cannot be empty"
	end
	local colors = { "blue", "green", "yellow", "red" }
	local now = Util.now()
	local proj = {
		Id = Util.id("proj"),
		Name = name,
		Description = Util.trim(cfg.Description or "Custom Luau project"),
		Language = cfg.Language or "Luau",
		Status = cfg.Status or "Active",
		Color = cfg.Color or colors[(#self.data.Projects % #colors) + 1],
		CreatedAt = now,
		UpdatedAt = now,
		Nodes = {},
	}
	if cfg.WithStarter ~= false then
		table.insert(proj.Nodes, {
			Id = Util.id("file"),
			Name = "Main.client.lua",
			Type = "file",
			ParentId = nil,
			Modified = false,
			CreatedAt = now,
			UpdatedAt = now,
			SavedAt = now,
			Content = Templates.DefaultContent("Main.client.lua"),
		})
	end
	table.insert(self.data.Projects, 1, proj)
	self.data.ActiveProjectId = proj.Id
	self.data.ActiveFolderId = nil
	self:_recordActivity("create_project", proj.Name, proj.Name)
	self:Persist(true)
	self.Changed:Fire("projects", proj.Id)
	return proj
end

function Storage:RenameProject(projectId, newName)
	newName = Util.trim(newName or "")
	if newName == "" then
		return false, "Project name cannot be empty"
	end
	local proj = self:GetProject(projectId)
	if not proj then
		return false, "Project not found"
	end
	proj.Name = newName
	proj.UpdatedAt = Util.now()
	self:_recordActivity("rename_project", newName, newName)
	self:Persist(true)
	self.Changed:Fire("projects", projectId)
	return true
end

function Storage:SetProjectStatus(projectId, status)
	local proj = self:GetProject(projectId)
	if not proj then
		return false
	end
	proj.Status = status
	proj.UpdatedAt = Util.now()
	self:Persist(true)
	self.Changed:Fire("projects", projectId)
	return true
end

function Storage:DeleteProject(projectId)
	if #self.data.Projects <= 1 then
		return false, "At least one project must remain in the workspace"
	end
	for idx, proj in self.data.Projects do
		if proj.Id == projectId then
			table.remove(self.data.Projects, idx)
			-- Close open tabs belonging to deleted project
			local kept = {}
			for _, tab in self.data.OpenTabs do
				if tab.ProjectId ~= projectId then
					table.insert(kept, tab)
				end
			end
			self.data.OpenTabs = kept
			if self.data.ActiveProjectId == projectId then
				self.data.ActiveProjectId = self.data.Projects[1].Id
				self.data.ActiveFolderId = nil
			end
			self:_recordActivity("delete_project", proj.Name, proj.Name)
			self:Persist(true)
			self.Changed:Fire("projects", projectId)
			return true
		end
	end
	return false, "Project not found"
end

-- Node (file & folder) helpers
function Storage:GetNode(projectId, nodeId)
	local proj = self:GetProject(projectId)
	if not proj or not nodeId then
		return nil
	end
	for _, node in proj.Nodes do
		if node.Id == nodeId then
			return node
		end
	end
	return nil
end

function Storage:GetChildren(projectId, parentId, filterQuery)
	local proj = self:GetProject(projectId)
	if not proj then
		return {}
	end
	local query = filterQuery and string.lower(Util.trim(filterQuery)) or ""
	local folders = {}
	local files = {}
	for _, node in proj.Nodes do
		local matchesParent = (query ~= "") or (node.ParentId == parentId)
		if matchesParent then
			if query == "" or string.find(string.lower(node.Name), query, 1, true) then
				if node.Type == "folder" then
					table.insert(folders, node)
				else
					table.insert(files, node)
				end
			end
		end
	end
	table.sort(folders, function(a, b)
		return string.lower(a.Name) < string.lower(b.Name)
	end)
	table.sort(files, function(a, b)
		return (a.CreatedAt or 0) < (b.CreatedAt or 0)
	end)
	local combined = {}
	for _, f in folders do
		table.insert(combined, f)
	end
	for _, f in files do
		table.insert(combined, f)
	end
	return combined
end

function Storage:GetFolders(projectId)
	local proj = self:GetProject(projectId)
	if not proj then
		return {}
	end
	local result = {}
	for _, node in proj.Nodes do
		if node.Type == "folder" then
			table.insert(result, node)
		end
	end
	table.sort(result, function(a, b)
		return string.lower(self:GetNodePath(projectId, a.Id)) < string.lower(self:GetNodePath(projectId, b.Id))
	end)
	return result
end

function Storage:GetNodePath(projectId, nodeId)
	if not nodeId then
		return "root/"
	end
	local segments = {}
	local currentId = nodeId
	local guard = 0
	while currentId and guard < 32 do
		guard = guard + 1
		local node = self:GetNode(projectId, currentId)
		if not node then
			break
		end
		table.insert(segments, 1, node.Name)
		currentId = node.ParentId
	end
	if #segments == 0 then
		return "root/"
	end
	local last = self:GetNode(projectId, nodeId)
	return table.concat(segments, "/") .. (last and last.Type == "folder" and "/" or "")
end

function Storage:GetBreadcrumbs(projectId, folderId)
	local crumbs = {}
	local currentId = folderId
	local guard = 0
	while currentId and guard < 32 do
		guard = guard + 1
		local node = self:GetNode(projectId, currentId)
		if not node then
			break
		end
		table.insert(crumbs, 1, { Id = node.Id, Name = node.Name })
		currentId = node.ParentId
	end
	table.insert(crumbs, 1, { Id = nil, Name = "root" })
	return crumbs
end

function Storage:_hasSiblingName(projectId, parentId, name, ignoreId)
	local proj = self:GetProject(projectId)
	if not proj then
		return false
	end
	local target = string.lower(name)
	for _, node in proj.Nodes do
		if node.ParentId == parentId and node.Id ~= ignoreId and string.lower(node.Name) == target then
			return true
		end
	end
	return false
end

function Storage:CreateFolder(projectId, parentId, name)
	local proj = self:GetProject(projectId)
	if not proj then
		return nil, "Project not found"
	end
	name = string.gsub(Util.trim(name or ""), "[/\\]", "")
	if name == "" then
		return nil, "Folder name cannot be empty"
	end
	if parentId ~= nil then
		local pNode = self:GetNode(projectId, parentId)
		if not pNode or pNode.Type ~= "folder" then
			return nil, "Parent folder not found"
		end
	end
	if self:_hasSiblingName(projectId, parentId, name) then
		return nil, "A file or folder named '" .. name .. "' already exists here"
	end
	local now = Util.now()
	local folder = {
		Id = Util.id("dir"),
		Name = name,
		Type = "folder",
		ParentId = parentId,
		CreatedAt = now,
		UpdatedAt = now,
	}
	table.insert(proj.Nodes, folder)
	proj.UpdatedAt = now
	self:_recordActivity("create_folder", name .. "/", proj.Name)
	self:Persist(true)
	self.Changed:Fire("nodes", projectId)
	return folder
end

function Storage:CreateFile(projectId, parentId, name, content)
	local proj = self:GetProject(projectId)
	if not proj then
		return nil, "Project not found"
	end
	name = string.gsub(Util.trim(name or ""), "[/\\]", "")
	if name == "" then
		return nil, "File name cannot be empty"
	end
	if not string.find(name, ".", 1, true) then
		name = name .. (self.data.Settings.DefaultExt or ".lua")
	end
	if parentId ~= nil then
		local pNode = self:GetNode(projectId, parentId)
		if not pNode or pNode.Type ~= "folder" then
			return nil, "Parent folder not found"
		end
	end
	if self:_hasSiblingName(projectId, parentId, name) then
		return nil, "A file named '" .. name .. "' already exists in this folder"
	end
	local now = Util.now()
	local file = {
		Id = Util.id("file"),
		Name = name,
		Type = "file",
		ParentId = parentId,
		Content = content ~= nil and tostring(content) or Templates.DefaultContent(name),
		Modified = false,
		CreatedAt = now,
		UpdatedAt = now,
		SavedAt = now,
	}
	table.insert(proj.Nodes, file)
	proj.UpdatedAt = now
	self:_recordActivity("create", name, proj.Name)
	self:Persist(true)
	self.Changed:Fire("nodes", projectId)
	return file
end

function Storage:RenameNode(projectId, nodeId, newName)
	local proj = self:GetProject(projectId)
	local node = self:GetNode(projectId, nodeId)
	if not proj or not node then
		return false, "Item not found"
	end
	newName = string.gsub(Util.trim(newName or ""), "[/\\]", "")
	if newName == "" then
		return false, "Name cannot be empty"
	end
	if self:_hasSiblingName(projectId, node.ParentId, newName, nodeId) then
		return false, "An item named '" .. newName .. "' already exists here"
	end
	node.Name = newName
	node.UpdatedAt = Util.now()
	proj.UpdatedAt = node.UpdatedAt
	self:_recordActivity("rename", newName, proj.Name)
	self:Persist(true)
	self.Changed:Fire("nodes", projectId)
	return true
end

function Storage:DeleteNode(projectId, nodeId)
	local proj = self:GetProject(projectId)
	local target = self:GetNode(projectId, nodeId)
	if not proj or not target then
		return false, "Item not found"
	end

	-- Collect node + all recursive descendants
	local toRemove = { [nodeId] = true }
	local changed = true
	while changed do
		changed = false
		for _, node in proj.Nodes do
			if not toRemove[node.Id] and node.ParentId and toRemove[node.ParentId] then
				toRemove[node.Id] = true
				changed = true
			end
		end
	end

	local remaining = {}
	for _, node in proj.Nodes do
		if not toRemove[node.Id] then
			table.insert(remaining, node)
		end
	end
	proj.Nodes = remaining

	local keptTabs = {}
	for _, tab in self.data.OpenTabs do
		if not (tab.ProjectId == projectId and toRemove[tab.FileId]) then
			table.insert(keptTabs, tab)
		end
	end
	self.data.OpenTabs = keptTabs

	if self.data.ActiveProjectId == projectId and self.data.ActiveFolderId and toRemove[self.data.ActiveFolderId] then
		self.data.ActiveFolderId = target.ParentId
	end
	if self.data.ActiveFileId and toRemove[self.data.ActiveFileId] then
		self.data.ActiveFileId = keptTabs[1] and keptTabs[1].FileId or nil
	end

	proj.UpdatedAt = Util.now()
	self:_recordActivity("delete", target.Name, proj.Name)
	self:Persist(true)
	self.Changed:Fire("nodes", projectId)
	return true
end

function Storage:UpdateFileContent(projectId, fileId, newContent)
	local proj = self:GetProject(projectId)
	local file = self:GetNode(projectId, fileId)
	if not proj or not file or file.Type ~= "file" then
		return false
	end
	newContent = tostring(newContent or "")
	if file.Content == newContent then
		return true
	end
	file.Content = newContent
	file.Modified = true
	file.UpdatedAt = Util.now()
	proj.UpdatedAt = file.UpdatedAt
	self.FileUpdated:Fire(projectId, fileId, false)
	self:ScheduleAutoSave(projectId, fileId)
	return true
end

function Storage:SaveFile(projectId, fileId, isAuto)
	local proj = self:GetProject(projectId)
	local file = self:GetNode(projectId, fileId)
	if not proj or not file or file.Type ~= "file" then
		return false
	end
	local now = Util.now()
	file.Modified = false
	file.SavedAt = now
	file.UpdatedAt = now
	proj.UpdatedAt = now
	self:_recordActivity(isAuto and "autosave" or "save", file.Name, proj.Name)
	self:Persist(false)
	self.FileUpdated:Fire(projectId, fileId, true)
	self.Changed:Fire("save", fileId)
	return true
end

function Storage:SaveAll()
	local now = Util.now()
	local savedCount = 0
	for _, proj in self.data.Projects do
		for _, node in proj.Nodes do
			if node.Type == "file" and node.Modified then
				node.Modified = false
				node.SavedAt = now
				savedCount = savedCount + 1
			end
		end
	end
	self:Persist(false)
	if savedCount > 0 then
		self.Changed:Fire("saveAll", savedCount)
	end
	return savedCount
end

-- Open editor tabs
function Storage:GetOpenTabs()
	local valid = {}
	for _, tab in self.data.OpenTabs do
		local file = self:GetNode(tab.ProjectId, tab.FileId)
		if file and file.Type == "file" then
			table.insert(valid, tab)
		end
	end
	self.data.OpenTabs = valid
	return valid
end

function Storage:OpenTab(projectId, fileId)
	local file = self:GetNode(projectId, fileId)
	if not file or file.Type ~= "file" then
		return false
	end
	local exists = false
	for _, tab in self.data.OpenTabs do
		if tab.ProjectId == projectId and tab.FileId == fileId then
			exists = true
			break
		end
	end
	if not exists then
		table.insert(self.data.OpenTabs, { ProjectId = projectId, FileId = fileId })
	end
	self.data.ActiveProjectId = projectId
	self.data.ActiveFileId = fileId
	self:Persist(true)
	self.Changed:Fire("tabs", fileId)
	return true
end

function Storage:CloseTab(projectId, fileId)
	for idx, tab in self.data.OpenTabs do
		if tab.ProjectId == projectId and tab.FileId == fileId then
			table.remove(self.data.OpenTabs, idx)
			if self.data.ActiveFileId == fileId then
				local nextTab = self.data.OpenTabs[math.min(idx, #self.data.OpenTabs)]
				self.data.ActiveFileId = nextTab and nextTab.FileId or nil
			end
			self:Persist(true)
			self.Changed:Fire("tabs", fileId)
			return true
		end
	end
	return false
end

-- Search across all projects, files, folders, and templates
function Storage:Search(query)
	query = string.lower(Util.trim(query or ""))
	if query == "" then
		return {}
	end
	local hits = {}
	for _, proj in self.data.Projects do
		if string.find(string.lower(proj.Name), query, 1, true) then
			table.insert(hits, {
				Kind = "project",
				Title = proj.Name,
				Subtitle = proj.Description or "Project",
				ProjectId = proj.Id,
			})
		end
		for _, node in proj.Nodes do
			local nameMatch = string.find(string.lower(node.Name), query, 1, true) ~= nil
			local contentMatch = node.Type == "file"
				and not nameMatch
				and string.find(string.lower(node.Content or ""), query, 1, true) ~= nil
			if nameMatch or contentMatch then
				table.insert(hits, {
					Kind = node.Type,
					Title = node.Name,
					Subtitle = proj.Name .. " / " .. self:GetNodePath(proj.Id, node.ParentId) .. (contentMatch and " (code match)" or ""),
					ProjectId = proj.Id,
					NodeId = node.Id,
				})
			end
		end
	end
	for _, tpl in Templates.List do
		if
			string.find(string.lower(tpl.Name), query, 1, true)
			or string.find(string.lower(tpl.Category), query, 1, true)
		then
			table.insert(hits, {
				Kind = "template",
				Title = tpl.Name,
				Subtitle = "Template • " .. tpl.Category,
				TemplateId = tpl.Id,
			})
		end
	end
	return hits
end

-- Live metrics for dashboard & analytics
function Storage:GetProjectStats(projectId)
	local proj = self:GetProject(projectId)
	local files, folders, modules, lines, bytes, unsaved = 0, 0, 0, 0, 0, 0
	if proj then
		for _, node in proj.Nodes do
			if node.Type == "folder" then
				folders = folders + 1
			else
				files = files + 1
				local _, cat = Util.fileKind(node.Name)
				if cat == "module" or cat == "config" then
					modules = modules + 1
				end
				local content = node.Content or ""
				lines = lines + Util.countLines(content)
				bytes = bytes + #content
				if node.Modified then
					unsaved = unsaved + 1
				end
			end
		end
	end
	return {
		files = files,
		folders = folders,
		modules = modules,
		lines = lines,
		bytes = bytes,
		unsaved = unsaved,
	}
end

function Storage:GetStats()
	local totalProjects = #self.data.Projects
	local activeProjects = 0
	local totalFiles = 0
	local totalFolders = 0
	local totalModules = 0
	local clientScripts = 0
	local serverScripts = 0
	local configFiles = 0
	local totalLines = 0
	local totalBytes = 0
	local unsavedFiles = 0
	local recentFiles = {}

	for _, proj in self.data.Projects do
		if proj.Status ~= "Archived" then
			activeProjects = activeProjects + 1
		end
		for _, node in proj.Nodes do
			if node.Type == "folder" then
				totalFolders = totalFolders + 1
			else
				totalFiles = totalFiles + 1
				local content = node.Content or ""
				local lineCount = Util.countLines(content)
				totalLines = totalLines + lineCount
				totalBytes = totalBytes + #content
				if node.Modified then
					unsavedFiles = unsavedFiles + 1
				end
				local _, cat = Util.fileKind(node.Name)
				if cat == "client" then
					clientScripts = clientScripts + 1
				elseif cat == "server" then
					serverScripts = serverScripts + 1
				elseif cat == "config" then
					configFiles = configFiles + 1
					totalModules = totalModules + 1
				else
					totalModules = totalModules + 1
				end
				table.insert(recentFiles, {
					ProjectId = proj.Id,
					ProjectName = proj.Name,
					FileId = node.Id,
					Name = node.Name,
					Lines = lineCount,
					Bytes = #content,
					Modified = node.Modified == true,
					UpdatedAt = node.UpdatedAt or 0,
				})
			end
		end
	end

	table.sort(recentFiles, function(a, b)
		return a.UpdatedAt > b.UpdatedAt
	end)

	local quota = math.max(totalFiles, self.data.Settings.ScriptQuota or 20)
	local storageQuota = math.max(1024, self.data.Settings.StorageQuotaBytes or 16384)
	local storagePct = math.clamp(math.floor((totalBytes / storageQuota) * 100 + 0.5), 1, 100)

	local denom = math.max(1, totalFiles)
	local pctModules = math.floor(((totalModules - configFiles) / denom) * 100 + 0.5)
	local pctScripts = math.floor(((clientScripts + serverScripts) / denom) * 100 + 0.5)
	local pctConfig = math.max(0, 100 - pctModules - pctScripts)

	local qualityScore = 100
	if totalFiles > 0 then
		qualityScore = math.clamp(math.floor(100 - (unsavedFiles / totalFiles) * 30), 40, 100)
	end

	return {
		totalProjects = totalProjects,
		activeProjects = activeProjects,
		totalFiles = totalFiles,
		totalFolders = totalFolders,
		totalModules = totalModules,
		clientScripts = clientScripts,
		serverScripts = serverScripts,
		configFiles = configFiles,
		totalLines = totalLines,
		totalBytes = totalBytes,
		unsavedFiles = unsavedFiles,
		scriptQuota = quota,
		storageQuota = storageQuota,
		storagePct = storagePct,
		pctScripts = pctScripts,
		pctModules = pctModules,
		pctConfig = pctConfig,
		qualityScore = qualityScore,
		recentFiles = recentFiles,
		editBuckets = self.data.EditBuckets,
		totalEdits = self.data.TotalEdits or 0,
		lastSavedAt = self.data.LastSavedAt,
		activity = self.data.Activity,
	}
end

-- Import / Export JSON
function Storage:ExportWorkspace()
	return HttpService:JSONEncode(self.data)
end

function Storage:ExportProject(projectId)
	local proj = self:GetProject(projectId)
	if not proj then
		return nil, "Project not found"
	end
	return HttpService:JSONEncode({ LunorProject = true, Version = 2, Project = proj })
end

function Storage:ExportFile(projectId, fileId)
	local file = self:GetNode(projectId, fileId)
	if not file or file.Type ~= "file" then
		return nil, "File not found"
	end
	return file.Content or ""
end

function Storage:ImportJson(jsonText)
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, tostring(jsonText or ""))
	if not ok or type(decoded) ~= "table" then
		return false, "Invalid JSON payload"
	end

	-- Case 1: Full workspace bundle
	if type(decoded.Projects) == "table" and #decoded.Projects > 0 then
		decoded.Settings = sanitizeSettings(decoded.Settings)
		decoded.OpenTabs = type(decoded.OpenTabs) == "table" and decoded.OpenTabs or {}
		decoded.Activity = type(decoded.Activity) == "table" and decoded.Activity or {}
		decoded.EditBuckets = type(decoded.EditBuckets) == "table" and decoded.EditBuckets
			or { 4, 7, 11, 10, 8, 6, 9, 10, 7, 5, 8, 6 }
		self.data = decoded
		if not self:GetProject(self.data.ActiveProjectId) then
			self.data.ActiveProjectId = self.data.Projects[1].Id
		end
		self.data.ActiveFolderId = nil
		self:Persist(true)
		self.Changed:Fire("importWorkspace")
		return true, string.format("Imported workspace (%d projects)", #decoded.Projects)
	end

	-- Case 2: Single exported project
	local projData = decoded.LunorProject and decoded.Project or (decoded.Name and type(decoded.Nodes) == "table" and decoded or nil)
	if projData then
		local now = Util.now()
		projData.Id = Util.id("proj")
		projData.UpdatedAt = now
		projData.Language = projData.Language or "Luau"
		projData.Status = projData.Status or "Active"
		projData.Color = projData.Color or "blue"
		table.insert(self.data.Projects, 1, projData)
		self.data.ActiveProjectId = projData.Id
		self.data.ActiveFolderId = nil
		self:_recordActivity("import_project", projData.Name, projData.Name)
		self:Persist(true)
		self.Changed:Fire("projects", projData.Id)
		return true, "Imported project '" .. tostring(projData.Name) .. "'"
	end

	return false, "JSON is not a recognized Lunor workspace or project"
end

function Storage:ResetDefaults()
	self.data = createDefaultData()
	self:Persist(true)
	self.Changed:Fire("reset")
end

function Storage:Destroy()
	self._destroyed = true
	self._saveToken = self._saveToken + 1
	self.Changed:Destroy()
	self.FileUpdated:Destroy()
	self.Persisted:Destroy()
end

return Storage
