--!strict

local PlayerProfile = require(script.Parent.Classes.PlayerProfile)

local ProfileRegistry = {}
local profiles: { [Player]: PlayerProfile.PlayerProfile } = {}

function ProfileRegistry.get(player: Player): PlayerProfile.PlayerProfile
	local profile = profiles[player]
	if profile then
		return profile
	end
	profile = PlayerProfile.new(player, nil)
	profiles[player] = profile
	return profile
end

function ProfileRegistry.initialize(player: Player, savedData: PlayerProfile.SavedProfile?): PlayerProfile.PlayerProfile
	local existing = profiles[player]
	local profile = PlayerProfile.new(player, savedData)
	if existing and existing.HasVIP then
		profile.HasVIP = true
	end
	profiles[player] = profile
	return profile
end

function ProfileRegistry.remove(player: Player)
	profiles[player] = nil
end

function ProfileRegistry.serialize(player: Player): PlayerProfile.SavedProfile?
	local profile = profiles[player]
	return if profile then profile:Serialize() else nil
end

return ProfileRegistry
