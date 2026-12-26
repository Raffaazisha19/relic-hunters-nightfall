--!strict

local Pedestal = require(script.Parent.Parent.Classes.Pedestal)
local Relic = require(game.ReplicatedStorage.Shared.Classes.Relic)

local function assertEqual<T>(actual: T, expected: T, message: string)
	assert(actual == expected, string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual)))
end

local function run()
	local model = Instance.new("Model")
	local pedestal = Pedestal.new(model, 100)
	local relic = Relic.new({
		Id = "phase3-relic",
		Name = "Night Relic",
		Rarity = "Rare",
		BaseValue = 100,
		Weight = 1,
		Mutation = "Normal",
		OwnerId = 100,
	})

	assertEqual(pedestal:PlaceRelic(relic), true, "owner places relic")
	assertEqual(pedestal:PlaceRelic(relic), false, "occupied pedestal rejects relic")
	assertEqual(pedestal:CollectPassiveIncome(false), 100, "day income")
	assertEqual(pedestal:CollectPassiveIncome(true), 300, "night income")
	assertEqual(pedestal:IsAvailableForSteal(false, os.clock()), false, "day blocks stealing")

	pedestal:Lock(60)
	assertEqual(pedestal:IsAvailableForSteal(true, os.clock()), false, "shield blocks stealing")
	pedestal.IsLocked = false
	local stolen = pedestal:StealRelic(200)
	assertEqual(stolen ~= nil, true, "night stealing transfers relic")
	assertEqual(stolen and stolen.OwnerId, 200, "ownership transfers to thief")
	assertEqual(pedestal.DisplayedRelic, nil, "pedestal empties after steal")

	model:Destroy()
	return true
end

return { run = run }
