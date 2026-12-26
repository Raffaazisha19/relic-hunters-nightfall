--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local function exists(parent: Instance, name: string): Instance
	local child = parent:FindFirstChild(name)
	assert(child ~= nil, name .. " exists")
	return child
end

local function run()
	local map = exists(Workspace, "Map")
	assert(map:GetAttribute("RelicHuntersGreybox") == true, "greybox contract active")
	assert(map:GetAttribute("VisualPolishVersion") == "v1", "visual polish active")
	assert(map:GetAttribute("VisualAssetVersion") == "v1", "final asset polish active")

	exists(map, "SafeHub")
	exists(map, "DigZone")
	exists(map, "Shop")
	exists(map, "PlayerBases")
	exists(map, "Boundaries")
	exists(Workspace, "SpawnLocation")

	local pedestals = exists(Workspace, "Pedestals")
	for index = 1, 4 do
		local pedestal = exists(pedestals, string.format("Pedestal_%d", index))
		exists(pedestal, "DisplayPoint")
	end

	local events = exists(ReplicatedStorage, "Events")
	for _, name in { "DigRequest", "ArtifactFound", "RequestInventory", "PhaseChanged", "PlaceRelicRequest", "StealRequest", "StealResult" } do
		exists(events, name)
	end

	assert(Lighting.GlobalShadows == true, "global shadows enabled")
	assert(Lighting.Brightness > 0, "lighting configured")
	assert(Workspace:GetAttribute("Phase") == "DAY" or Workspace:GetAttribute("Phase") == "NIGHT", "phase active")
	assert(type(Workspace:GetAttribute("PhaseEndsAt")) == "number", "phase timer active")
	return true
end

return { run = run }
