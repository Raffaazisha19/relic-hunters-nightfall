--!strict

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileRegistry = require(script.Parent.Parent.ProfileRegistry)
local PersistenceConfig = require(ReplicatedStorage.Shared.Config.PersistenceConfig)

local store = DataStoreService:GetDataStore(PersistenceConfig.DataStoreName)
local activeSessions: { [Player]: boolean } = {}
local saving: { [Player]: boolean } = {}

local function keyFor(player: Player): string
	return string.format("Player_%d", player.UserId)
end

local function retry<T>(operation: () -> T): (boolean, T?)
	for attempt = 1, PersistenceConfig.MaxSaveRetries do
		local success, result = pcall(operation)
		if success then
			return true, result
		end
		if attempt < PersistenceConfig.MaxSaveRetries then
			task.wait(PersistenceConfig.RetryBaseDelaySeconds * attempt)
		end
	end
	return false, nil
end

local function normalizeData(raw: unknown): { [string]: any }
	if type(raw) ~= "table" then
		return {
			SchemaVersion = 1,
			Coins = 0,
			Inventory = {},
			RelicIndex = {},
			MaxCapacity = 20,
		}
	end
	local data = raw :: { [string]: any }
	data.SchemaVersion = if type(data.SchemaVersion) == "number" then data.SchemaVersion else 1
	data.Coins = if type(data.Coins) == "number" and data.Coins >= 0 then data.Coins else 0
	data.Inventory = if type(data.Inventory) == "table" then data.Inventory else {}
	data.RelicIndex = if type(data.RelicIndex) == "table" then data.RelicIndex else {}
	data.MaxCapacity = if type(data.MaxCapacity) == "number" and data.MaxCapacity > 0 then data.MaxCapacity else 20
	data.HasVIP = data.HasVIP == true
	data.BoostEndsAt = if type(data.BoostEndsAt) == "number" then data.BoostEndsAt else 0
	return data
end

local function loadProfile(player: Player): boolean
	local success, raw = retry(function()
		return store:GetAsync(keyFor(player))
	end)
	if not success then
		if RunService:IsStudio() then
			ProfileRegistry.initialize(player, nil)
			activeSessions[player] = true
			warn("DataStore unavailable in Studio; using an in-memory profile for playtest")
			return true
		end
		return false
	end
	local data = normalizeData(raw)
	ProfileRegistry.initialize(player, data)
	activeSessions[player] = true
	return true
end

local function saveProfile(player: Player): boolean
	if not activeSessions[player] or saving[player] then
		return false
	end
	saving[player] = true
	local serialized = ProfileRegistry.serialize(player)
	if not serialized then
		saving[player] = nil
		return false
	end
	local success = retry(function()
		return store:UpdateAsync(keyFor(player), function(previous)
			local nextData = serialized :: { [string]: any }
			nextData.SchemaVersion = 1
			nextData.LastSaveAt = os.time()
			return nextData
		end)
	end)
	saving[player] = nil
	return success
end

Players.PlayerAdded:Connect(function(player)
	if not loadProfile(player) then
		player:Kick("Unable to load your data. Please rejoin.")
	end
end)

Players.PlayerRemoving:Connect(function(player)
	saveProfile(player)
	activeSessions[player] = nil
	saving[player] = nil
	ProfileRegistry.remove(player)
end)

task.spawn(function()
	while true do
		task.wait(PersistenceConfig.AutosaveIntervalSeconds)
		for player in pairs(activeSessions) do
			saveProfile(player)
		end
	end
end)

game:BindToClose(function()
	local pending = 0
	for player in pairs(activeSessions) do
		pending += 1
		task.spawn(function()
			saveProfile(player)
			pending -= 1
		end)
	end
	local deadline = os.clock() + 25
	while pending > 0 and os.clock() < deadline do
		task.wait()
	end
end)
