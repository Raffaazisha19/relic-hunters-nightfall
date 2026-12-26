--!strict

local Relic = require(script.Parent.Parent.Classes.Relic)
local RelicDatabase = require(script.Parent.Parent.Config.RelicDatabase)
local MutationConfig = require(script.Parent.Parent.Config.MutationConfig)
local RNGCalculator = require(script.Parent.Parent.RNGCalculator)

local function assertEqual<T>(actual: T, expected: T, message: string)
	assert(actual == expected, string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual)))
end

local function assertClose(actual: number, expected: number, message: string)
	assert(math.abs(actual - expected) < 0.000001, string.format("%s: expected %f, got %f", message, expected, actual))
end

local function run()
	assertEqual(#RelicDatabase, 5, "database contains one definition per rarity")
	assertEqual(MutationConfig.ById.Eclipse.Multiplier, 20, "Eclipse multiplier")
	assertClose(Relic.calculateFinalValue(100, 2, 4), 800, "final value formula")

	local relic = Relic.new({
		Id = "test-relic",
		Name = "Test Relic",
		Rarity = "Mythic",
		BaseValue = 100,
		Weight = 2,
		Mutation = "Eclipse",
		OwnerId = 7,
	})
	assertClose(relic:CalculateFinalValue(), 4000, "Relic final value")
	assertEqual(relic:Serialize().OwnerId, 7, "Relic serialization")

	local rarity, rarityIndex = RNGCalculator.selectWeighted(
		RNGCalculator.RarityEntries,
		function()
			return 0.999
		end
	)
	assertEqual(rarity, "Mythic", "weighted rarity selection")
	assertEqual(rarityIndex, 5, "weighted rarity index")

	local mutation = RNGCalculator.selectWeighted(
		RNGCalculator.MutationEntries,
		function()
			return 0.9999
		end
	)
	assertEqual(mutation, "Eclipse", "weighted mutation selection")

	return true
end

return {
	run = run,
}
