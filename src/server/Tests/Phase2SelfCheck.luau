--!strict

local PlayerProfile = require(script.Parent.Parent.Classes.PlayerProfile)
local Relic = require(game.ReplicatedStorage.Shared.Classes.Relic)

local function assertEqual<T>(actual: T, expected: T, message: string)
	assert(actual == expected, string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual)))
end

local function run()
	local profile = PlayerProfile.new(nil, {
		Coins = 0,
		Inventory = {},
		RelicIndex = {},
		MaxCapacity = 2,
	})

	local rareRelic = Relic.new({
		Id = "phase2-rare",
		Name = "Test Rare",
		Rarity = "Rare",
		BaseValue = 100,
		Weight = 2,
		Mutation = "Normal",
		OwnerId = 1,
	})
	assertEqual(profile:AddRelic(rareRelic), true, "rare relic enters inventory")
	assertEqual(profile:GetInventoryCount(), 1, "inventory count")
	assertEqual(profile.RelicIndex[rareRelic.Id], true, "relic index unlock")

	local commonRelic = Relic.new({
		Id = "phase2-common",
		Name = "Test Common",
		Rarity = "Common",
		BaseValue = 100,
		Weight = 2,
		Mutation = "Normal",
		OwnerId = 1,
	})
	assertEqual(profile:AddRelic(commonRelic), true, "common relic auto-sells")
	assertEqual(profile.Coins, 200, "common relic sale value")
	assertEqual(profile:GetInventoryCount(), 1, "auto-sold relic not stored")

	assertEqual(profile:RemoveRelic(rareRelic.Id), true, "relic removal")
	assertEqual(profile:GetInventoryCount(), 0, "inventory empty after removal")
	assertEqual(profile:RemoveRelic("missing"), false, "missing relic rejected")

	return true
end

return { run = run }
