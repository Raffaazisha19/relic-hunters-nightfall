--!strict

local MutationConfig = require(script.Parent.Parent.Config.MutationConfig)

export type RelicData = {
	Id: string,
	Name: string,
	Rarity: string,
	BaseValue: number,
	Weight: number,
	Mutation: string,
	OwnerId: number,
	IndexId: string?,
}

export type Relic = RelicData & {
	CalculateFinalValue: (self: Relic) -> number,
	GetVisualConfig: (self: Relic) -> { [string]: unknown },
	Serialize: (self: Relic) -> RelicData,
}

local Relic = {}
Relic.__index = Relic

function Relic.calculateFinalValue(baseValue: number, weightMultiplier: number, mutationMultiplier: number): number
	return math.floor(baseValue * weightMultiplier * mutationMultiplier)
end

function Relic.new(data: RelicData): Relic
	assert(type(data.Id) == "string" and data.Id ~= "", "Relic.Id must be a non-empty string")
	assert(type(data.BaseValue) == "number" and data.BaseValue >= 0, "Relic.BaseValue must be non-negative")
	assert(type(data.Weight) == "number" and data.Weight > 0, "Relic.Weight must be positive")
	assert(MutationConfig.ById[data.Mutation] ~= nil, "Relic.Mutation is invalid")

	return setmetatable({
		Id = data.Id,
		Name = data.Name,
		Rarity = data.Rarity,
		BaseValue = data.BaseValue,
		Weight = data.Weight,
		Mutation = data.Mutation,
		OwnerId = data.OwnerId,
		IndexId = data.IndexId,
	}, Relic) :: Relic
end

function Relic:CalculateFinalValue(): number
	local mutation = MutationConfig.ById[self.Mutation]
	assert(mutation ~= nil, "Relic.Mutation is invalid")
	return Relic.calculateFinalValue(self.BaseValue, self.Weight, mutation.Multiplier)
end

function Relic:GetVisualConfig(): { [string]: unknown }
	return {
		Rarity = self.Rarity,
		Mutation = self.Mutation,
		IsGiant = self.Mutation == "Giant",
	}
end

function Relic:Serialize(): RelicData
	return {
		Id = self.Id,
		Name = self.Name,
		Rarity = self.Rarity,
		BaseValue = self.BaseValue,
		Weight = self.Weight,
		Mutation = self.Mutation,
		OwnerId = self.OwnerId,
		IndexId = self.IndexId,
	}
end

return Relic
