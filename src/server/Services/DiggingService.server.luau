--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Relic = require(ReplicatedStorage.Shared.Classes.Relic)
local RelicDatabase = require(ReplicatedStorage.Shared.Config.RelicDatabase)
local ExcavationConfig = require(ReplicatedStorage.Shared.Config.ExcavationConfig)
local RNGCalculator = require(ReplicatedStorage.Shared.RNGCalculator)
local ProfileRegistry = require(script.Parent.Parent.ProfileRegistry)

local events = ReplicatedStorage:FindFirstChild("Events")
if not events then
	events = Instance.new("Folder")
	events.Name = "Events"
	events.Parent = ReplicatedStorage
end

local digRequest = events:FindFirstChild("DigRequest")
if not digRequest then
	digRequest = Instance.new("RemoteEvent")
	digRequest.Name = "DigRequest"
	digRequest.Parent = events
end

local artifactFound = events:FindFirstChild("ArtifactFound")
if not artifactFound then
	artifactFound = Instance.new("RemoteEvent")
	artifactFound.Name = "ArtifactFound"
	artifactFound.Parent = events
end

local sellAllRequest = events:FindFirstChild("SellAllRequest")
if not sellAllRequest then
	sellAllRequest = Instance.new("RemoteEvent")
	sellAllRequest.Name = "SellAllRequest"
	sellAllRequest.Parent = events
end

local requestInventory = events:FindFirstChild("RequestInventory")
if not requestInventory then
	requestInventory = Instance.new("RemoteFunction")
	requestInventory.Name = "RequestInventory"
	requestInventory.Parent = events
end

local lastDigAt: { [Player]: number } = {}
local random = Random.new()

local function getDigZonePosition(): Vector3?
	local map = Workspace:FindFirstChild("Map")
	local digZone = Workspace:FindFirstChild("DigZone") or (map and map:FindFirstChild("DigZone"))
	if not digZone then
		return nil
	end
	if digZone:IsA("BasePart") then
		return digZone.Position
	end
	if digZone:IsA("Model") then
		return digZone:GetPivot().Position
	end
	return nil
end

local function isNearShop(player: Player): boolean
	local map = Workspace:FindFirstChild("Map")
	local shop = map and map:FindFirstChild("Shop")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not shop or not shop:IsA("BasePart") or not root or not root:IsA("BasePart") then
		return false
	end
	return (root.Position - shop.Position).Magnitude <= 20
end

local function isWithinDigRange(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local zonePosition = getDigZonePosition()
	if not root or not root:IsA("BasePart") or not zonePosition then
		return false
	end
	return (root.Position - zonePosition).Magnitude <= 15
end

local function getProfile(player: Player)
	return ProfileRegistry.get(player)
end

(requestInventory :: RemoteFunction).OnServerInvoke = function(player: Player)
	local profile = getProfile(player)
	return profile:Serialize()
end

(sellAllRequest :: RemoteEvent).OnServerEvent:Connect(function(player: Player)
	if not isNearShop(player) then
		return
	end
	local profile = getProfile(player)
	local sold = 0
	local total = 0
	for index = #profile.Inventory, 1, -1 do
		local relic = profile.Inventory[index]
		total += relic:CalculateFinalValue()
		table.remove(profile.Inventory, index)
		sold += 1
	end
	profile.Coins += total
	if sold > 0 then
		artifactFound:FireClient(player, { Name = "Sold Common Relics", Rarity = "SHOP", Mutation = "", Sold = sold }, profile.Coins, profile:GetInventoryCount())
	end
end)

local function createRelic(player: Player): Relic.Relic
	local rarity = RNGCalculator.rollRarity()
	local candidates = {}
	for _, definition in RelicDatabase do
		if definition.Rarity == rarity then
			table.insert(candidates, definition)
		end
	end
	assert(#candidates > 0, "No relic definition found for rarity")

	local definition = candidates[random:NextInteger(1, #candidates)]
	return Relic.new({
		Id = string.format("%s-%s", definition.Id, HttpService:GenerateGUID(false)),
		Name = definition.Name,
		Rarity = definition.Rarity,
		BaseValue = definition.BaseValue,
		Weight = random:NextNumber(ExcavationConfig.WeightMin, ExcavationConfig.WeightMax),
		Mutation = RNGCalculator.rollMutation(),
		OwnerId = player.UserId,
		IndexId = definition.Id,
	})
end

local function onDigRequest(player: Player, zoneId: unknown)
	if type(zoneId) ~= "string" or zoneId ~= "DigZone" then
		return
	end
	if Workspace:GetAttribute("Phase") == "NIGHT" then
		return
	end
	if not isWithinDigRange(player) then
		return
	end

	local now = os.clock()
	if now - (lastDigAt[player] or 0) < ExcavationConfig.DigCooldownSeconds then
		return
	end
	lastDigAt[player] = now

	local relic = createRelic(player)
	local profile = getProfile(player)
	if profile:AddRelic(relic) then
		artifactFound:FireClient(player, relic:Serialize(), profile.Coins, profile:GetInventoryCount())
	end
end

(digRequest :: RemoteEvent).OnServerEvent:Connect(onDigRequest)

Players.PlayerAdded:Connect(function(player)
	getProfile(player)
end)

Players.PlayerRemoving:Connect(function(player)
	lastDigAt[player] = nil
end)
