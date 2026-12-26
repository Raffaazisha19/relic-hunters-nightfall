--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local UIConfig = require(ReplicatedStorage.Shared.Config.UIConfig)
local RelicDatabase = require(ReplicatedStorage.Shared.Config.RelicDatabase)
local RelicIndexView = require(script.Parent.Parent.Components.RelicIndexView)

local player = Players.LocalPlayer
local events = ReplicatedStorage:WaitForChild("Events")
local artifactFound = events:WaitForChild("ArtifactFound") :: RemoteEvent
local phaseChanged = events:WaitForChild("PhaseChanged") :: RemoteEvent
local requestInventory = events:WaitForChild("RequestInventory") :: RemoteFunction
local digRequest = events:WaitForChild("DigRequest") :: RemoteEvent
local sellAllRequest = events:WaitForChild("SellAllRequest") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "RelicHuntersHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Position = UDim2.fromOffset(16, 92)
topBar.Size = UDim2.fromOffset(360, 86)
topBar.BackgroundColor3 = UIConfig.PanelColor
topBar.BackgroundTransparency = 0.08
topBar.Parent = gui

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = topBar

local phaseLabel = Instance.new("TextLabel")
phaseLabel.Name = "Phase"
phaseLabel.Position = UDim2.fromOffset(14, 8)
phaseLabel.Size = UDim2.new(0.55, 0, 0, 28)
phaseLabel.BackgroundTransparency = 1
phaseLabel.TextColor3 = UIConfig.DayColor
phaseLabel.TextSize = 18
phaseLabel.Font = Enum.Font.GothamBold
phaseLabel.TextXAlignment = Enum.TextXAlignment.Left
phaseLabel.Parent = topBar

local timerLabel = Instance.new("TextLabel")
timerLabel.Name = "Timer"
timerLabel.Position = UDim2.new(0.55, 0, 0, 8)
timerLabel.Size = UDim2.new(0.4, 0, 0, 28)
timerLabel.BackgroundTransparency = 1
timerLabel.TextColor3 = UIConfig.TextColor
timerLabel.TextSize = 18
timerLabel.Font = Enum.Font.GothamBold
timerLabel.TextXAlignment = Enum.TextXAlignment.Right
timerLabel.Parent = topBar

local statsLabel = Instance.new("TextLabel")
statsLabel.Name = "Stats"
statsLabel.Position = UDim2.fromOffset(14, 42)
statsLabel.Size = UDim2.new(1, -28, 0, 30)
statsLabel.BackgroundTransparency = 1
statsLabel.TextColor3 = UIConfig.MutedTextColor
statsLabel.TextSize = 16
statsLabel.Font = Enum.Font.GothamMedium
statsLabel.TextXAlignment = Enum.TextXAlignment.Left
statsLabel.Parent = topBar

local indexButton = Instance.new("TextButton")
indexButton.Name = "IndexButton"
indexButton.AnchorPoint = Vector2.new(1, 0)
indexButton.Position = UDim2.new(1, -16, 0, 92)
indexButton.Size = UDim2.fromOffset(130, 42)
indexButton.BackgroundColor3 = UIConfig.AccentColor
indexButton.TextColor3 = UIConfig.PanelColor
indexButton.Text = "Relic Index"
indexButton.TextSize = 16
indexButton.Font = Enum.Font.GothamBold
indexButton.Parent = gui

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 10)
buttonCorner.Parent = indexButton

local actionBar = Instance.new("Frame")
actionBar.Name = "ActionBar"
actionBar.AnchorPoint = Vector2.new(1, 1)
actionBar.Position = UDim2.new(1, -16, 1, -16)
actionBar.Size = UDim2.fromOffset(300, 52)
actionBar.BackgroundTransparency = 1
actionBar.Parent = gui

local actionLayout = Instance.new("UIListLayout")
actionLayout.FillDirection = Enum.FillDirection.Horizontal
actionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
actionLayout.Padding = UDim.new(0, 8)
actionLayout.Parent = actionBar

local function actionButton(name: string, text: string, color: Color3): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.Size = UDim2.fromOffset(140, 52)
	button.BackgroundColor3 = color
	button.TextColor3 = UIConfig.PanelColor
	button.Text = text
	button.TextSize = 16
	button.Font = Enum.Font.GothamBold
	button.Parent = actionBar
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = button
	return button
end

local digButton = actionButton("DigButton", "DIG", UIConfig.HighlightColor)
local sellButton = actionButton("SellButton", "SELL ALL", UIConfig.ShopColor)
digButton.Activated:Connect(function()
	digRequest:FireServer("DigZone")
end)
sellButton.Activated:Connect(function()
	sellAllRequest:FireServer()
end)

local notification = Instance.new("TextLabel")
notification.Name = "Notification"
notification.AnchorPoint = Vector2.new(0.5, 1)
notification.Position = UDim2.fromScale(0.5, 0.92)
notification.Size = UDim2.fromOffset(460, 48)
notification.BackgroundColor3 = UIConfig.PanelColor
notification.TextColor3 = UIConfig.TextColor
notification.TextSize = 18
notification.Font = Enum.Font.GothamBold
notification.Visible = false
notification.Parent = gui

local notificationCorner = Instance.new("UICorner")
notificationCorner.CornerRadius = UDim.new(0, 10)
notificationCorner.Parent = notification

local indexView = RelicIndexView.create(gui)
local knownRelicIds: { string } = {}
for _, definition in RelicDatabase do
	table.insert(knownRelicIds, definition.Id)
end

local function showNotification(text: string)
	notification.Text = text
	notification.Visible = true
	notification.TextTransparency = 0
	task.delay(UIConfig.NotificationSeconds, function()
		if notification.Visible and notification.Text == text then
			local tween = TweenService:Create(notification, TweenInfo.new(0.25), { TextTransparency = 1 })
			tween:Play()
			tween.Completed:Wait()
			notification.Visible = false
		end
	end)
end

local function updateStats()
	local success, data = pcall(function()
		return requestInventory:InvokeServer()
	end)
	if success and type(data) == "table" then
		local profile = data :: { [string]: unknown }
		local coins = if type(profile.Coins) == "number" then profile.Coins else 0
		local inventory = if type(profile.Inventory) == "table" then profile.Inventory else {}
		local index = if type(profile.RelicIndex) == "table" then profile.RelicIndex else {}
		statsLabel.Text = string.format("Coins: %d   Bag: %d/%s", coins, #inventory, tostring(profile.MaxCapacity or 20))
		RelicIndexView.render(indexView, index :: { [string]: boolean }, knownRelicIds)
	end
end

indexButton.Activated:Connect(function()
	indexView.Visible = not indexView.Visible
	if indexView.Visible then
		updateStats()
	end
end)

artifactFound.OnClientEvent:Connect(function(relicData: { [string]: unknown }, coins: number, inventoryCount: number)
	statsLabel.Text = string.format("Coins: %d   Bag: %d", coins, inventoryCount)
	showNotification(string.format("Found %s • %s", tostring(relicData.Name), tostring(relicData.Mutation)))
	updateStats()
end)

phaseChanged.OnClientEvent:Connect(function(phase: string, _startedAt: number, _endsAt: number)
	phaseLabel.Text = if phase == "NIGHT" then "NIGHTFALL" else "DAY"
	phaseLabel.TextColor3 = if phase == "NIGHT" then UIConfig.NightColor else UIConfig.DayColor
end)

task.spawn(function()
	while true do
		task.wait(0.25)
		local endsAt = Workspace:GetAttribute("PhaseEndsAt")
		local phase = Workspace:GetAttribute("Phase")
		if type(endsAt) == "number" and type(phase) == "string" then
			phaseLabel.Text = if phase == "NIGHT" then "NIGHTFALL" else "DAY"
			local remaining = math.max(0, math.floor(endsAt - Workspace:GetServerTimeNow()))
			timerLabel.Text = string.format("%02d:%02d", math.floor(remaining / 60), remaining % 60)
		end
	end
end)

updateStats()
