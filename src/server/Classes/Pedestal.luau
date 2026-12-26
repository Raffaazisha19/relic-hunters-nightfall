--!strict

local Players = game:GetService("Players")
local DayNightConfig = require(game.ReplicatedStorage.Shared.Config.DayNightConfig)
local Relic = require(game.ReplicatedStorage.Shared.Classes.Relic)
local ProfileRegistry = require(script.Parent.Parent.ProfileRegistry)

export type IncomeProfile = {
	BoostEndsAt: number,
}

export type Pedestal = {
	Instance: Model,
	OwnerId: number,
	DisplayedRelic: Relic.Relic?,
	IsLocked: boolean,
	LockEndTime: number,
	PlaceRelic: (self: Pedestal, relic: Relic.Relic) -> boolean,
	RemoveRelic: (self: Pedestal) -> Relic.Relic?,
	StealRelic: (self: Pedestal, thiefUserId: number) -> Relic.Relic?,
	Lock: (self: Pedestal, durationSeconds: number) -> (),
	CollectPassiveIncome: (self: Pedestal, isNight: boolean) -> number,
	IsAvailableForSteal: (self: Pedestal, isNight: boolean, now: number) -> boolean,
}

local Pedestal = {}
Pedestal.__index = Pedestal

function Pedestal.new(model: Model, ownerId: number): Pedestal
	return setmetatable({
		Instance = model,
		OwnerId = ownerId,
		DisplayedRelic = nil,
		IsLocked = false,
		LockEndTime = 0,
	}, Pedestal) :: Pedestal
end

function Pedestal:PlaceRelic(relic: Relic.Relic): boolean
	if self.DisplayedRelic ~= nil then
		return false
	end
	if relic.OwnerId ~= self.OwnerId then
		return false
	end
	self.DisplayedRelic = relic
	return true
end

function Pedestal:RemoveRelic(): Relic.Relic?
	local relic = self.DisplayedRelic
	self.DisplayedRelic = nil
	return relic
end

function Pedestal:StealRelic(thiefUserId: number): Relic.Relic?
	if thiefUserId == self.OwnerId then
		return nil
	end
	local relic = self:RemoveRelic()
	if relic then
		relic.OwnerId = thiefUserId
	end
	return relic
end

function Pedestal:Lock(durationSeconds: number)
	assert(durationSeconds >= 0, "Lock duration cannot be negative")
	self.IsLocked = true
	self.LockEndTime = os.clock() + durationSeconds
end

function Pedestal:IsAvailableForSteal(isNight: boolean, now: number): boolean
	if not isNight or self.DisplayedRelic == nil then
		return false
	end
	if self.IsLocked and now < self.LockEndTime then
		return false
	end
	if self.IsLocked then
		self.IsLocked = false
	end
	return true
end

function Pedestal:CollectPassiveIncome(isNight: boolean): number
	if not self.DisplayedRelic then
		return 0
	end
	local multiplier = if isNight then DayNightConfig.NightIncomeMultiplier else DayNightConfig.DayIncomeMultiplier
	local owner = Players:GetPlayerByUserId(self.OwnerId)
	if owner then
		local profile = ProfileRegistry.get(owner)
		if profile.BoostEndsAt > os.time() then
			multiplier *= 2
		end
	end
	return math.floor(self.DisplayedRelic:CalculateFinalValue() * multiplier)
end

return Pedestal
