--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local DayNightConfig = require(ReplicatedStorage.Shared.Config.DayNightConfig)
local PersistenceConfig = require(ReplicatedStorage.Shared.Config.PersistenceConfig)
local RelicDatabase = require(ReplicatedStorage.Shared.Config.RelicDatabase)
local MutationConfig = require(ReplicatedStorage.Shared.Config.MutationConfig)

local function assertEqual<T>(actual: T, expected: T, message: string)
	assert(actual == expected, string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual)))
end

local function run()
	assertEqual(DayNightConfig.DayDurationSeconds, 600, "day duration")
	assertEqual(DayNightConfig.NightDurationSeconds, 240, "night duration")
	assert(DayNightConfig.StealRangeStuds > 0 and DayNightConfig.StealRangeStuds <= 10, "steal range limit")
	assertEqual(PersistenceConfig.DataStoreName, "RelicHunters_v1", "datastore name")
	assert(PersistenceConfig.MaxSaveRetries >= 1, "save retry count")

	local seenRelics: { [string]: boolean } = {}
	for _, relic in RelicDatabase do
		assert(not seenRelics[relic.Id], "relic IDs are unique")
		seenRelics[relic.Id] = true
	end
	local mutationTotal = 0
	for _, mutation in MutationConfig.Definitions do
		mutationTotal += mutation.Chance
		assert(mutation.Multiplier > 0, "mutation multiplier is positive")
	end
	assert(math.abs(mutationTotal - 100) < 0.000001, "mutation weights total 100")

	local events = ReplicatedStorage:FindFirstChild("Events")
	if events then
		for _, name in { "DigRequest", "ArtifactFound", "RequestInventory", "PhaseChanged", "PlaceRelicRequest", "StealRequest", "StealResult" } do
			assert(events:FindFirstChild(name) ~= nil, name .. " remote exists")
		end
	else
		-- Edit-mode Command Bar does not execute server bootstrap scripts. Validate remotes during Playtest.
		warn("Events folder not initialized; run this check during Playtest for remote validation")
	end
	assert(type(Workspace:GetAttribute("Phase")) == "string" or Workspace:GetAttribute("Phase") == nil, "phase attribute type")
	return true
end

return { run = run }
