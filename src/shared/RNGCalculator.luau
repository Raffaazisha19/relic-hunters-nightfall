--!strict

local MutationConfig = require(script.Parent.Config.MutationConfig)
local RelicDatabase = require(script.Parent.Config.RelicDatabase)

export type WeightedEntry = {
	Id: string,
	Weight: number,
}

local random = Random.new()

local RNGCalculator = {}

RNGCalculator.RarityEntries = {
	{ Id = "Common", Weight = 60 },
	{ Id = "Uncommon", Weight = 25 },
	{ Id = "Rare", Weight = 10 },
	{ Id = "Legendary", Weight = 4 },
	{ Id = "Mythic", Weight = 1 },
} :: { WeightedEntry }

local mutationEntries: { WeightedEntry } = {}
for _, definition in MutationConfig.Definitions do
	table.insert(mutationEntries, {
		Id = definition.Id,
		Weight = definition.Chance,
	})
end
RNGCalculator.MutationEntries = mutationEntries

local function defaultRandom(): number
	return random:NextNumber()
end

local function validateRelicDatabase()
	local seen: { [string]: boolean } = {}
	for _, relic in RelicDatabase do
		assert(not seen[relic.Id], "Relic IDs must be unique")
		assert(relic.BaseValue >= 0, "Relic.BaseValue must be non-negative")
		seen[relic.Id] = true
	end
end

function RNGCalculator.validate(entries: { WeightedEntry }): number
	assert(#entries > 0, "Weighted entries cannot be empty")

	local total = 0
	for _, entry in entries do
		assert(entry.Id ~= "", "Weighted entry ID cannot be empty")
		assert(entry.Weight > 0, "Weighted entry weight must be positive")
		total += entry.Weight
	end

	assert(total > 0, "Weighted entry total must be positive")
	assert(math.abs(total - 100) < 0.000001, "Weighted entry total must equal 100")
	return total
end

function RNGCalculator.selectWeighted(
	entries: { WeightedEntry },
	randomFn: (() -> number)?
): (string, number)
	local total = RNGCalculator.validate(entries)
	local roll = (randomFn or defaultRandom)()
	assert(roll >= 0 and roll < 1, "Random value must be in [0, 1)")

	local threshold = roll * total
	local cumulative = 0
	for index, entry in entries do
		cumulative += entry.Weight
		if threshold < cumulative then
			return entry.Id, index
		end
	end

	local lastIndex = #entries
	return entries[lastIndex].Id, lastIndex
end

function RNGCalculator.rollRarity(randomFn: (() -> number)?): string
	local rarity = RNGCalculator.selectWeighted(RNGCalculator.RarityEntries, randomFn)
	return rarity
end

function RNGCalculator.rollMutation(randomFn: (() -> number)?): string
	local mutation = RNGCalculator.selectWeighted(RNGCalculator.MutationEntries, randomFn)
	return mutation
end

validateRelicDatabase()
RNGCalculator.validate(RNGCalculator.RarityEntries)
RNGCalculator.validate(RNGCalculator.MutationEntries)

return RNGCalculator
