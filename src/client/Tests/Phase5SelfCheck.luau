--!strict

local UIConfig = require(game.ReplicatedStorage.Shared.Config.UIConfig)
local RelicIndexView = require(script.Parent.Parent.Components.RelicIndexView)

local function assertEqual<T>(actual: T, expected: T, message: string)
	assert(actual == expected, string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual)))
end

local function run()
	local gui = Instance.new("ScreenGui")
	local view = RelicIndexView.create(gui)
	assertEqual(view.Name, "RelicIndex", "index view created")
	assertEqual(view.Visible, false, "index starts hidden")
	assertEqual(UIConfig.NotificationSeconds, 3, "notification duration")

	RelicIndexView.render(view, { ["common-amber"] = true }, { "common-amber", "mythic-night-eye" })
	local cards = view:FindFirstChild("Cards")
	assert(cards ~= nil, "index cards container exists")
	local unlockedCard = cards:FindFirstChild("common-amber")
	local lockedCard = cards:FindFirstChild("mythic-night-eye")
	assert(unlockedCard and unlockedCard:IsA("TextLabel"), "unlocked relic card exists")
	assert(lockedCard and lockedCard:IsA("TextLabel"), "locked relic card exists")
	assertEqual((unlockedCard :: TextLabel).Text, "common-amber", "unlocked relic label")
	assertEqual((cards:FindFirstChild("mythic-night-eye") :: TextLabel).Text, "???", "locked relic silhouette")

	gui:Destroy()
	return true
end

return { run = run }
