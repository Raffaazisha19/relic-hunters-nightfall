--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local function assertExists(parent: Instance, name: string, message: string): Instance
	local child = parent:FindFirstChild(name)
	assert(child ~= nil, message)
	return child
end

local function run()
	local map = assertExists(Workspace, "Map", "greybox Map exists")
	local digZone = assertExists(map, "DigZone", "DigZone is integrated")
	assert(digZone:IsA("BasePart"), "DigZone is interactable")
	assert(digZone:GetAttribute("InteractionRangeStuds") == 15, "Dig range contract")

	local events = assertExists(ReplicatedStorage, "Events", "server Events exists")
	for _, name in { "DigRequest", "ArtifactFound", "RequestInventory", "PhaseChanged", "PlaceRelicRequest", "StealRequest", "StealResult" } do
		assertExists(events, name, name .. " is wired")
	end

	local pedestals = assertExists(Workspace, "Pedestals", "pedestals are integrated")
	for index = 1, 4 do
		local pedestal = assertExists(pedestals, string.format("Pedestal_%d", index), "pedestal is integrated")
		assert(pedestal:FindFirstChild("DisplayPoint") ~= nil, "display point is integrated")
	end

	local phase = Workspace:GetAttribute("Phase")
	assert(phase == "DAY" or phase == "NIGHT", "day/night service is running")
	assert(type(Workspace:GetAttribute("PhaseEndsAt")) == "number", "phase timer is running")
	return true
end

return { run = run }
