--!strict

local PlayerProfile = require(script.Parent.Parent.Classes.PlayerProfile)
local Relic = require(game.ReplicatedStorage.Shared.Classes.Relic)

local function assertEqual<T>(actual: T, expected: T, message: string)
	assert(actual == expected, string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual)))
end

local function run()
	local profile = PlayerProfile.new(nil, {
		Coins = 50,
		Inventory = {},
		RelicIndex = {},
		MaxCapacity = 20,
		HasVIP = true,
	})
	assertEqual(profile.Coins, 50, "profile coins load")
	assertEqual(profile.HasVIP, true, "gamepass state load")

	local relic = Relic.new({
		Id = "phase4-relic",
		Name = "Persisted Relic",
		Rarity = "Rare",
		BaseValue = 100,
		Weight = 1,
		Mutation = "Normal",
		OwnerId = 7,
	})
	profile:AddRelic(relic)
	local saved = profile:Serialize()
	local restored = PlayerProfile.new(nil, saved)
	assertEqual(restored:GetInventoryCount(), 1, "inventory round trip")
	assertEqual(restored.RelicIndex[relic.Id], true, "index round trip")

	return true
end

return { run = run }
