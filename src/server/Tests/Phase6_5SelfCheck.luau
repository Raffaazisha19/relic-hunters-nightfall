--!strict

local Workspace = game:GetService("Workspace")

local function assertExists(parent: Instance, name: string, message: string): Instance
	local child = parent:FindFirstChild(name)
	assert(child ~= nil, message)
	return child
end

local function run()
	local map = assertExists(Workspace, "Map", "greybox Map exists")
	assert(map:GetAttribute("RelicHuntersGreybox") == true, "map is generated greybox")
	assert(map:GetAttribute("LayoutVersion") == "greybox-v1", "layout version")
	assertExists(map, "SafeHub", "SafeHub exists")
	assertExists(map, "DigZone", "DigZone exists")
	assertExists(map, "Shop", "Shop exists")
	assertExists(map, "PlayerBases", "PlayerBases exists")
	assertExists(map, "Boundaries", "Boundaries exist")
	assertExists(Workspace, "SpawnLocation", "spawn exists")

	local digZone = map:FindFirstChild("DigZone")
	assert(digZone and digZone:IsA("BasePart"), "DigZone is a BasePart")
	assert(digZone:GetAttribute("ZoneId") == "DigZone", "DigZone ID")

	local pedestals = assertExists(Workspace, "Pedestals", "Pedestals folder exists")
	for index = 1, 4 do
		local pedestal = assertExists(pedestals, string.format("Pedestal_%d", index), "pedestal exists")
		assert(pedestal:IsA("Model"), "pedestal is a Model")
		assertExists(pedestal, "DisplayPoint", "pedestal DisplayPoint exists")
	end

	return true
end

return { run = run }
