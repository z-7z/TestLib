local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Library = require(ReplicatedStorage:WaitForChild("Library"))

local Window = Library:CreateWindow({
	Title = "St. Aurelia General",
	ToggleKey = Enum.KeyCode.RightShift,
})

local Home = Window:AddNav({ Id = "home", Icon = "home", Title = "Home" })
local Overview = Home:AddTab({
	Id = "overview",
	Name = "Overview",
	Icon = "list",
	Description = "Quick controls for the whole system.",
})

local General = Overview:AddSection("General")
General:AddToggle({
	Name = "Notifications",
	Description = "Show alerts when a case changes status.",
	Default = true,
	Flag = "Notifications",
	Callback = function(value)
		print("Notifications:", value)
	end,
})
General:AddSlider({
	Name = "Refresh interval",
	Description = "Seconds between automatic refreshes.",
	Min = 1,
	Max = 60,
	Default = 15,
	Increment = 1,
	Suffix = "s",
	Flag = "RefreshInterval",
	Callback = function(value)
		print("Interval:", value)
	end,
})
General:AddDropdown({
	Name = "Sort by",
	Options = { "Newest", "Oldest", "Priority", "Department" },
	Default = "Newest",
	Flag = "SortBy",
	Callback = function(value)
		print("Sort:", value)
	end,
})
General:AddDropdown({
	Name = "Visible columns",
	Options = { "Name", "Room", "Doctor", "Status" },
	Default = { "Name", "Status" },
	Multi = true,
	Flag = "Columns",
	Callback = function(values)
		print("Columns:", table.concat(values, ", "))
	end,
})
General:AddInput({
	Name = "Hospital name",
	Placeholder = "Type here",
	Default = "St. Aurelia",
	Flag = "HospitalName",
	Callback = function(text, enterPressed)
		print("Name:", text, enterPressed)
	end,
})
General:AddKeybind({
	Name = "Quick search",
	Default = Enum.KeyCode.F,
	Flag = "SearchKey",
	Callback = function()
		Window:Notify({ Title = "Search", Content = "Quick search opened.", Duration = 3 })
	end,
})

local Actions = Overview:AddSection("Actions")
Actions:AddButton({
	Name = "Show notification",
	Description = "Test the toast system.",
	Callback = function()
		Window:Notify({ Title = "Saved", Content = "Your changes were applied.", Type = "success" })
	end,
})
Actions:AddButton({
	Name = "Save config",
	Description = "Print the current settings as JSON.",
	Callback = function()
		print(Window:SaveConfig())
		Window:Notify({ Title = "Config saved", Type = "success", Duration = 2 })
	end,
})

Window:AddNav({ Id = "agents", Icon = "bot", Title = "Agents" })
Window:AddNav({ Id = "inbox", Icon = "inbox", Title = "Inbox" })
Window:AddNav({ Id = "beds", Icon = "bed", Title = "Beds" })
Window:AddNav({ Id = "approvals", Icon = "shield", Title = "Approvals", Badge = 8 })

local Cases = Window:AddNav({ Id = "cases", Icon = "exit", Title = "Cases" })

local Main = Cases:AddGroup()
local All = Main:AddTab({
	Id = "all",
	Name = "All",
	Icon = "list",
	Count = 60,
	Locked = true,
	Description = "Every case across all departments.",
})
Main:AddTab({ Id = "archived", Name = "Archived", Icon = "archive", Count = 0, Locked = true })

local Display = All:AddSection("Display")
Display:AddToggle({ Name = "Compact rows", Default = false, Flag = "CompactRows" })
Display:AddToggle({
	Name = "Show archived",
	Description = "Include archived cases in the list.",
	Default = false,
})
Display:AddLabel("Changes apply immediately.")

local Status = Cases:AddGroup({ Title = "Status", Editable = true, Addable = true, AddLabel = "Add Status" })
local Open = Status:AddTab({
	Id = "open",
	Name = "Open",
	Icon = "half",
	Count = 31,
	Default = true,
	Description = "Cases currently being worked on.",
})
Status:AddTab({ Id = "new", Name = "New", Icon = "circle", Count = 11 })
Status:AddTab({ Id = "approval", Name = "Needs approval", Icon = "shield", Count = 7 })
Status:AddTab({ Id = "solved", Name = "Solved", Icon = "checkcircle", Count = 11 })

local OpenActions = Open:AddSection("Actions")
OpenActions:AddButton({
	Name = "Assign all",
	Description = "Assign every open case to the on-call team.",
	Callback = function()
		Window:Notify({ Title = "Assigned", Content = "31 cases assigned.", Type = "success" })
	end,
})
OpenActions:AddToggle({ Name = "Auto assign", Default = true })

local Department = Cases:AddGroup({ Title = "Department", Editable = true, Addable = true, AddLabel = "Add Department" })
Department:AddTab({ Id = "ed", Name = "ED", Icon = "alert", Count = 12 })
Department:AddTab({ Id = "icu", Name = "ICU", Icon = "pulse", Count = 17 })
Department:AddTab({ Id = "surgery", Name = "Surgery", Icon = "scissors", Count = 17 })
Department:AddTab({ Id = "pediatrics", Name = "Pediatrics", Icon = "smile", Count = 14 })
Department:AddTab({ Id = "pharmacy", Name = "Pharmacy", Icon = "pill", Count = 2 })

Window.TabChanged:Connect(function(id)
	print("Tab:", id)
end)

Window:Notify({ Title = "Ready", Content = "Library loaded.", Type = "success" })
