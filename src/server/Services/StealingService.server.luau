--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config.DayNightConfig)
local Pedestal = require(script.Parent.Parent.Classes.Pedestal)
local ProfileRegistry = require(script.Parent.Parent.ProfileRegistry)

local events = ReplicatedStorage:FindFirstChild("Events")
if not events then
	events = Instance.new("Folder")
	events.Name = "Events"
	events.Parent = ReplicatedStorage
end

local stealRequest = events:FindFirstChild("StealRequest")
if not stealRequest then
	stealRequest = Instance.new("RemoteEvent")
	stealRequest.Name = "StealRequest"
	stealRequest.Parent = events
end

local stealResult = events:FindFirstChild("StealResult")
if not stealResult then
	stealResult = Instance.new("RemoteEvent")
	stealResult.Name = "StealResult"
	stealResult.Parent = events
end

local placeRelicRequest = events:FindFirstChild("PlaceRelicRequest")
if not placeRelicRequest then
	placeRelicRequest = Instance.new("RemoteEvent")
	placeRelicRequest.Name = "PlaceRelicRequest"
	placeRelicRequest.Parent = events
end

local pedestals: { [Model]: Pedestal.Pedestal } = {}
local lastStealAt: { [Player]: number } = {}

local function getProfile(player: Player)
	return ProfileRegistry.get(player)
end

local function getPedestal(pedestalId: unknown): Pedestal.Pedestal?
	if type(pedestalId) ~= "string" then
		return nil
	end
	local folder = Workspace:FindFirstChild("Pedestals")
	local model = folder and folder:FindFirstChild(pedestalId)
	if not model or not model:IsA("Model") then
		return nil
	end
	local pedestal = pedestals[model]
	if pedestal then
		local currentOwnerId = model:GetAttribute("OwnerId")
		if type(currentOwnerId) == "number" then
			pedestal.OwnerId = currentOwnerId
		end
		return pedestal
	end
	local ownerId = model:GetAttribute("OwnerId")
	if type(ownerId) ~= "number" then
		return nil
	end
	pedestal = Pedestal.new(model, ownerId)
	pedestals[model] = pedestal
	local displayPoint = model:FindFirstChild("DisplayPoint")
	if displayPoint and displayPoint:IsA("BasePart") and not displayPoint:FindFirstChildOfClass("ProximityPrompt") then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "StealPrompt"
		prompt.ActionText = "Steal"
		prompt.ObjectText = "Relic"
		prompt.MaxActivationDistance = Config.StealRangeStuds
		prompt.Enabled = false
		prompt.Parent = displayPoint
	end
	return pedestal
end

local function withinRange(player: Player, pedestal: Pedestal.Pedestal): boolean
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local displayPoint = pedestal.Instance:FindFirstChild("DisplayPoint")
	if not root or not root:IsA("BasePart") or not displayPoint or not displayPoint:IsA("BasePart") then
		return false
	end
	return (root.Position - displayPoint.Position).Magnitude < Config.StealRangeStuds
end

local function onPlaceRelicRequest(player: Player, relicId: unknown, pedestalId: unknown)
	if type(relicId) ~= "string" or type(pedestalId) ~= "string" then
		return
	end
	local pedestal = getPedestal(pedestalId)
	if not pedestal or pedestal.OwnerId ~= player.UserId or not withinRange(player, pedestal) then
		return
	end
	local profile = getProfile(player)
	for _, relic in profile.Inventory do
		if relic.Id == relicId and pedestal:PlaceRelic(relic) then
			profile:RemoveRelic(relicId)
			return
		end
	end
end

local function onStealRequest(player: Player, pedestalId: unknown)
	if type(pedestalId) ~= "string" or Workspace:GetAttribute("Phase") ~= "NIGHT" then
		return
	end
	local now = os.clock()
	if now - (lastStealAt[player] or 0) < 1 then
		return
	end
	local pedestal = getPedestal(pedestalId)
	if not pedestal or pedestal.OwnerId == player.UserId or not withinRange(player, pedestal) then
		return
	end
	if not pedestal:IsAvailableForSteal(true, now) then
		return
	end

	lastStealAt[player] = now
	local relic = pedestal:StealRelic(player.UserId)
	if not relic then
		return
	end
	local profile = getProfile(player)
	if not profile:AddRelic(relic) then
		relic.OwnerId = pedestal.OwnerId
		pedestal.DisplayedRelic = relic
		return
	end
	stealResult:FireClient(player, true, pedestal.Instance.Name, relic:Serialize())
end

local placeRelicRemote = placeRelicRequest :: RemoteEvent
local stealRemote = stealRequest :: RemoteEvent
placeRelicRemote.OnServerEvent:Connect(onPlaceRelicRequest)
stealRemote.OnServerEvent:Connect(onStealRequest)

local pedestalFolder = Workspace:FindFirstChild("Pedestals")
if pedestalFolder then
	for _, child in pedestalFolder:GetChildren() do
		if child:IsA("Model") then
			getPedestal(child.Name)
		end
	end
end

Players.PlayerRemoving:Connect(function(player)
	lastStealAt[player] = nil
end)
