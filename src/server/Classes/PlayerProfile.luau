--!strict

local Relic = require(game.ReplicatedStorage.Shared.Classes.Relic)

export type SavedProfile = {
	Coins: number?,
	Inventory: { Relic.RelicData }?,
	RelicIndex: { [string]: boolean }?,
	MaxCapacity: number?,
	HasVIP: boolean?,
	BoostEndsAt: number?,
}

export type PlayerProfile = {
	Player: Player?,
	Coins: number,
	Inventory: { Relic.Relic },
	RelicIndex: { [string]: boolean },
	MaxCapacity: number,
	HasVIP: boolean,
	BoostEndsAt: number,
	AddRelic: (self: PlayerProfile, relic: Relic.Relic) -> boolean,
	RemoveRelic: (self: PlayerProfile, relicId: string) -> boolean,
	SellRelic: (self: PlayerProfile, relicId: string) -> boolean,
	UnlockIndex: (self: PlayerProfile, relicId: string) -> (),
	GetInventoryCount: (self: PlayerProfile) -> number,
	Serialize: (self: PlayerProfile) -> SavedProfile,
}

local PlayerProfile = {}
PlayerProfile.__index = PlayerProfile

function PlayerProfile.new(player: Player?, savedData: SavedProfile?): PlayerProfile
	local profile = setmetatable({
		Player = player,
		Coins = savedData and savedData.Coins or 0,
		Inventory = {},
		RelicIndex = savedData and savedData.RelicIndex or {},
		MaxCapacity = savedData and savedData.MaxCapacity or 20,
		HasVIP = savedData and savedData.HasVIP or false,
		BoostEndsAt = savedData and savedData.BoostEndsAt or 0,
	}, PlayerProfile) :: PlayerProfile

	if savedData and savedData.Inventory then
		for _, relicData in savedData.Inventory do
			table.insert(profile.Inventory, Relic.new(relicData))
		end
	end

	return profile
end

function PlayerProfile:AddRelic(relic: Relic.Relic): boolean
	self:UnlockIndex(relic.IndexId or relic.Id)

	if relic.Rarity == "Common" then
		self.Coins += relic:CalculateFinalValue()
		return true
	end

	if self:GetInventoryCount() >= self.MaxCapacity then
		return false
	end

	relic.OwnerId = self.Player and self.Player.UserId or relic.OwnerId
	table.insert(self.Inventory, relic)
	return true
end

function PlayerProfile:RemoveRelic(relicId: string): boolean
	for index, relic in self.Inventory do
		if relic.Id == relicId then
			table.remove(self.Inventory, index)
			return true
		end
	end
	return false
end

function PlayerProfile:SellRelic(relicId: string): boolean
	for index, relic in self.Inventory do
		if relic.Id == relicId then
			self.Coins += relic:CalculateFinalValue()
			table.remove(self.Inventory, index)
			return true
		end
	end
	return false
end

function PlayerProfile:UnlockIndex(relicId: string)
	self.RelicIndex[relicId] = true
end

function PlayerProfile:GetInventoryCount(): number
	return #self.Inventory
end

function PlayerProfile:Serialize(): SavedProfile
	local inventory: { Relic.RelicData } = {}
	for _, relic in self.Inventory do
		table.insert(inventory, relic:Serialize())
	end

	return {
		Coins = self.Coins,
		Inventory = inventory,
		RelicIndex = self.RelicIndex,
		MaxCapacity = self.MaxCapacity,
		HasVIP = self.HasVIP,
		BoostEndsAt = self.BoostEndsAt,
	}
end

return PlayerProfile
