--!strict

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PersistenceConfig = require(ReplicatedStorage.Shared.Config.PersistenceConfig)
local MonetizationConfig = require(ReplicatedStorage.Shared.Config.MonetizationConfig)

local function exists(parent: Instance, name: string): Instance
	local child = parent:FindFirstChild(name)
	assert(child ~= nil, name .. " exists")
	return child
end

local function run()
	assert(RunService:IsServer(), "Phase 8 check must run on server")
	assert(PersistenceConfig.DataStoreName ~= "", "DataStore name configured")
	assert(PersistenceConfig.DataStoreName == "RelicHunters_v1", "approved DataStore name")
	assert(type((require(script.Parent.Parent.Classes.Pedestal)).new) == "function", "pedestal income service available")

	for name, id in MonetizationConfig.GamePassIds do
		assert(type(name) == "string", "GamePass name type")
		assert(type(id) == "number" and id > 0, "GamePass ID must be configured")
	end
	local expectedProducts = {
		[3752578527] = { Coins = 1_000, BoostSeconds = nil },
		[3752578718] = { Coins = 5_000, BoostSeconds = nil },
		[3752579089] = { Coins = 15_000, BoostSeconds = nil },
		[3752579623] = { Coins = 0, BoostSeconds = 300 },
		[3752580021] = { Coins = 0, BoostSeconds = 900 },
	}
	for productId, expected in expectedProducts do
		local reward = MonetizationConfig.DeveloperProductRewards[productId]
		assert(reward ~= nil, string.format("Developer Product %d is configured", productId))
		assert(reward.Coins == expected.Coins, string.format("Developer Product %d coin reward", productId))
		assert(reward.BoostSeconds == expected.BoostSeconds, string.format("Developer Product %d boost duration", productId))
	end

	local map = exists(Workspace, "Map")
	assert(map:GetAttribute("VisualAssetVersion") == "v1", "final visual assets active")
	assert(map:GetAttribute("VisualPolishVersion") == "v1", "visual polish active")
	exists(Workspace, "Pedestals")
	exists(ReplicatedStorage, "Events")
	return true
end

return { run = run }
