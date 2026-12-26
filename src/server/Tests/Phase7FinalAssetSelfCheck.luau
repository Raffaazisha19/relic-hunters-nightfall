--!strict

local Workspace = game:GetService("Workspace")

local function run()
	local map = Workspace:FindFirstChild("Map")
	assert(map ~= nil, "final asset polish requires Map")
	assert(map:GetAttribute("VisualAssetVersion") == "v1", "final asset version")
	local assets = map:FindFirstChild("VisualAssets")
	assert(assets ~= nil, "visual assets folder exists")
	assert(assets:FindFirstChild("PathProps") ~= nil, "path props exist")
	assert(assets:FindFirstChild("DigZoneMarkers") ~= nil, "DigZone markers exist")
	assert(assets:FindFirstChild("SafeHubDecor") ~= nil, "SafeHub decorations exist")

	local lanternCount = 0
	for _, descendant in assets.PathProps:GetDescendants() do
		if descendant.Name == "LanternLight" then
			lanternCount += 1
		end
	end
	assert(lanternCount == 4, "four lantern lights exist")
	return true
end

return { run = run }
