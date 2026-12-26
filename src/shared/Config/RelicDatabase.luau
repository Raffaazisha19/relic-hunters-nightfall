--!strict

export type RelicDefinition = {
	Id: string,
	Name: string,
	Rarity: string,
	BaseValue: number,
}

local RelicDatabase: { RelicDefinition } = {
	{
		Id = "common-amber",
		Name = "Amber Shard",
		Rarity = "Common",
		BaseValue = 100,
	},
	{
		Id = "uncommon-moonstone",
		Name = "Moonstone Fragment",
		Rarity = "Uncommon",
		BaseValue = 250,
	},
	{
		Id = "rare-sun-disk",
		Name = "Sun Disk",
		Rarity = "Rare",
		BaseValue = 700,
	},
	{
		Id = "legendary-star-core",
		Name = "Star Core",
		Rarity = "Legendary",
		BaseValue = 2_000,
	},
	{
		Id = "mythic-night-eye",
		Name = "Night Eye",
		Rarity = "Mythic",
		BaseValue = 10_000,
	},
}

return RelicDatabase
