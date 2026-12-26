--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local events = ReplicatedStorage:WaitForChild("Events")
local digRequest = events:WaitForChild("DigRequest") :: RemoteEvent
local sellRequest = events:WaitForChild("SellAllRequest") :: RemoteEvent
local artifactFound = events:WaitForChild("ArtifactFound") :: RemoteEvent
local requestInventory = events:WaitForChild("RequestInventory") :: RemoteFunction

local old = player.PlayerGui:FindFirstChild("RelicHuntersHUD")
if old then
	old:Destroy()
end
local gui = Instance.new("ScreenGui")
gui.Name = "RelicHuntersPrivateHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Position = UDim2.fromOffset(16, 96)
panel.Size = UDim2.fromOffset(360, 160)
panel.BackgroundColor3 = Color3.fromRGB(24, 27, 42)
panel.BackgroundTransparency = 0.05
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local stats = Instance.new("TextLabel")
stats.Size = UDim2.new(1, -24, 0, 42)
stats.Position = UDim2.fromOffset(12, 42)
stats.BackgroundTransparency = 1
stats.TextColor3 = Color3.fromRGB(245, 247, 255)
stats.TextSize = 18
stats.Font = Enum.Font.GothamBold
stats.TextXAlignment = Enum.TextXAlignment.Left
stats.Text = "Coins: 0   Bag: 0/20"
stats.Parent = panel

local phase = Instance.new("TextLabel")
phase.Size = UDim2.new(1, -24, 0, 30)
phase.Position = UDim2.fromOffset(12, 8)
phase.BackgroundTransparency = 1
phase.TextColor3 = Color3.fromRGB(255, 229, 160)
phase.TextSize = 18
phase.Font = Enum.Font.GothamBold
phase.TextXAlignment = Enum.TextXAlignment.Left
phase.Parent = panel

local function button(name: string, text: string, x: number, color: Color3): TextButton
	local item = Instance.new("TextButton")
	item.Name = name
	item.Position = UDim2.fromOffset(x, 102)
	item.Size = UDim2.fromOffset(160, 40)
	item.BackgroundColor3 = color
	item.TextColor3 = Color3.fromRGB(24, 27, 42)
	item.Text = text
	item.TextSize = 16
	item.Font = Enum.Font.GothamBold
	item.Parent = panel
	Instance.new("UICorner", item).CornerRadius = UDim.new(0, 8)
	return item
end

local dig = button("DigButton", "DIG", 12, Color3.fromRGB(255, 210, 102))
local sell = button("SellButton", "SELL ALL", 188, Color3.fromRGB(235, 185, 92))
dig.Activated:Connect(function()
	digRequest:FireServer("DigZone")
end)
sell.Activated:Connect(function()
	sellRequest:FireServer()
end)

local index = Instance.new("TextButton")
index.Name = "RelicIndexButton"
index.AnchorPoint = Vector2.new(1, 0)
index.Position = UDim2.new(1, -16, 0, 96)
index.Size = UDim2.fromOffset(150, 42)
index.BackgroundColor3 = Color3.fromRGB(255, 210, 102)
index.TextColor3 = Color3.fromRGB(24, 27, 42)
index.Text = "RELIC INDEX"
index.TextSize = 16
index.Font = Enum.Font.GothamBold
index.Parent = gui
Instance.new("UICorner", index).CornerRadius = UDim.new(0, 8)

local indexPanel = Instance.new("Frame")
indexPanel.Name = "RelicIndexPanel"
indexPanel.AnchorPoint = Vector2.new(0.5, 0.5)
indexPanel.Position = UDim2.fromScale(0.5, 0.5)
indexPanel.Size = UDim2.fromScale(0.75, 0.6)
indexPanel.BackgroundColor3 = Color3.fromRGB(24, 27, 42)
indexPanel.Visible = false
indexPanel.Parent = gui
Instance.new("UICorner", indexPanel).CornerRadius = UDim.new(0, 12)

local indexText = Instance.new("TextLabel")
indexText.Position = UDim2.fromOffset(20, 16)
indexText.Size = UDim2.new(1, -40, 1, -32)
indexText.BackgroundTransparency = 1
indexText.TextColor3 = Color3.fromRGB(245, 247, 255)
indexText.TextSize = 20
indexText.Font = Enum.Font.GothamBold
indexText.TextWrapped = true
indexText.TextYAlignment = Enum.TextYAlignment.Top
indexText.Parent = indexPanel

local profileIndex: { [string]: boolean } = {}

local function refresh()
	local ok, data = pcall(function()
		return requestInventory:InvokeServer()
	end)
	if ok and type(data) == "table" then
		local profile = data :: { [string]: any }
		local inventory = profile.Inventory or {}
		stats.Text = string.format("Coins: %d   Bag: %d/%d", profile.Coins or 0, #inventory, profile.MaxCapacity or 20)
		local indexData = profile.RelicIndex or {}
		for relicId, unlocked in pairs(indexData) do
			profileIndex[relicId] = unlocked
		end
	end

	local currentPhase = workspace:GetAttribute("Phase")
	local endsAt = workspace:GetAttribute("PhaseEndsAt")
	if type(currentPhase) == "string" and type(endsAt) == "number" then
		local remaining = math.max(0, math.floor(endsAt - workspace:GetServerTimeNow()))
		phase.Text = string.format(
			"%s   %02d:%02d",
			if currentPhase == "NIGHT" then "NIGHTFALL" else "DAY",
			math.floor(remaining / 60),
			remaining % 60
		)
		phase.TextColor3 = if currentPhase == "NIGHT" then Color3.fromRGB(130, 160, 255) else Color3.fromRGB(255, 229, 160)
	else
		phase.Text = "PHASE --:--"
	end

	local lines = { "RELIC INDEX", "" }
	for relicId, unlocked in pairs(profileIndex) do
		if unlocked then table.insert(lines, "✓ " .. relicId) end
	end
	if #lines == 2 then table.insert(lines, "No relics discovered yet") end
	indexText.Text = table.concat(lines, "\n")
end

index.Activated:Connect(function()
	indexPanel.Visible = not indexPanel.Visible
	if indexPanel.Visible then refresh() end
end)
artifactFound.OnClientEvent:Connect(function()
	task.defer(refresh)
end)
task.spawn(function()
	while true do
		task.wait(0.5)
		refresh()
	end
end)
task.defer(refresh)
task.delay(1, function()
	local legacy = player.PlayerGui:FindFirstChild("RelicHuntersHUD")
	if legacy then
		legacy:Destroy()
	end
end)
