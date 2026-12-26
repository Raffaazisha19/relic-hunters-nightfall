--!strict

export type MutationDefinition = {
	Id: string,
	Chance: number,
	Multiplier: number,
}

local definitions: { MutationDefinition } = {
	{ Id = "Normal", Chance = 80, Multiplier = 1 },
	{ Id = "Shiny", Chance = 12, Multiplier = 1.5 },
	{ Id = "Giant", Chance = 5, Multiplier = 2.5 },
	{ Id = "Corrupted", Chance = 2, Multiplier = 4 },
	{ Id = "Solar", Chance = 0.8, Multiplier = 8 },
	{ Id = "Eclipse", Chance = 0.2, Multiplier = 20 },
}

local byId: { [string]: MutationDefinition } = {}
for _, definition in definitions do
	byId[definition.Id] = definition
end

return {
	Definitions = definitions,
	ById = byId,
}
