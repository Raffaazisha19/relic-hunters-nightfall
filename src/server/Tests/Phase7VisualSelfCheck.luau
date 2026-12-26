--!strict

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local function run()
	local map = Workspace:FindFirstChild("Map")
	assert(map ~= nil, "visual polish requires Map")
	if map:GetAttribute("RelicHuntersVisualPolish") ~= true then
		task.wait(1)
	end
	assert(map:GetAttribute("RelicHuntersVisualPolish") == true, "visual polish applied")
	assert(map:GetAttribute("VisualPolishVersion") == "v1", "visual polish version")
	assert(Lighting.GlobalShadows == true, "global shadows enabled")
	assert(Lighting.Brightness > 0, "lighting brightness configured")

	local digZone = map:FindFirstChild("DigZone")
	assert(digZone and digZone:FindFirstChild("DigZoneHighlight") ~= nil, "DigZone highlight exists")
	assert(digZone:FindFirstChild("PolishSign") ~= nil, "DigZone sign exists")

	local shop = map:FindFirstChild("Shop")
	assert(shop and shop:FindFirstChild("PolishSign") ~= nil, "Shop sign exists")

	local pedestals = Workspace:FindFirstChild("Pedestals")
	assert(pedestals ~= nil, "Pedestals exists")
	for index = 1, 4 do
		local pedestal = pedestals:FindFirstChild(string.format("Pedestal_%d", index))
		assert(pedestal ~= nil, "pedestal exists")
		local displayPoint = pedestal:FindFirstChild("DisplayPoint")
		assert(displayPoint and displayPoint:FindFirstChild("PolishLight") ~= nil, "pedestal light exists")
	end
	return true
end

return { run = run }
