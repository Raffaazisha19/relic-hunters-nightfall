--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local assignedSlots: { [Player]: number } = {}
local occupiedSlots: { [number]: Player } = {}
local basePositions = {
	Vector3.new(-58, 5, -42),
	Vector3.new(58, 5, -42),
	Vector3.new(-58, 5, 42),
	Vector3.new(58, 5, 42),
}

local function assignSlot(player: Player): number?
	if assignedSlots[player] then
		return assignedSlots[player]
	end
	for index = 1, #basePositions do
		if not occupiedSlots[index] then
			assignedSlots[player] = index
			occupiedSlots[index] = player
			player:SetAttribute("BaseIndex", index)
			return index
		end
	end
	return nil
end

local function releaseSlot(player: Player)
	local index = assignedSlots[player]
	if index then
		assignedSlots[player] = nil
		occupiedSlots[index] = nil
	end
end

local function applySlot(player: Player, character: Model)
	local index = assignedSlots[player]
	if not index then
		return
	end
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if root and root:IsA("BasePart") then
		root.CFrame = CFrame.new(basePositions[index])
	end
	local pedestals = Workspace:FindFirstChild("Pedestals")
	local pedestal = pedestals and pedestals:FindFirstChild(string.format("Pedestal_%d", index))
	if pedestal and pedestal:IsA("Model") then
		pedestal:SetAttribute("OwnerId", player.UserId)
	end
	local bases = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("PlayerBases")
	local base = bases and bases:FindFirstChild(string.format("Base_%d", index))
	if base and base:IsA("Model") then
		base:SetAttribute("OwnerId", player.UserId)
	end
end

Players.PlayerAdded:Connect(function(player)
	local slot = assignSlot(player)
	if not slot then
		player:Kick("This test server supports four players.")
		return
	end
	player.CharacterAdded:Connect(function(character)
		applySlot(player, character)
	end)
	if player.Character then
		applySlot(player, player.Character)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local index = assignedSlots[player]
	local pedestals = Workspace:FindFirstChild("Pedestals")
	local pedestal = index and pedestals and pedestals:FindFirstChild(string.format("Pedestal_%d", index))
	if pedestal and pedestal:IsA("Model") then
		pedestal:SetAttribute("OwnerId", 0)
	end
	releaseSlot(player)
end)
