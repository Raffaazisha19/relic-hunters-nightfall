--!strict

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.VisualConfig)
local POLISH_ATTRIBUTE = "FinalAssetPolish"

local function part(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.Position = position
	item.Anchored = true
	item.CanCollide = false
	item.Color = color
	item.Material = material
	if shape then
		item.Shape = shape
	end
	item.Parent = parent
	return item
end

local function rock(parent: Instance, position: Vector3, scale: number)
	local item = part(parent, "Rock", Vector3.new(3, 2, 2) * scale, position, Color3.fromRGB(91, 99, 112), Enum.Material.Slate, Enum.PartType.Ball)
	item.Orientation = Vector3.new(0, math.random(0, 360), math.random(-12, 12))
end

local function lantern(parent: Instance, position: Vector3)
	local stem = part(parent, "LanternPost", Vector3.new(0.35, 4, 0.35), position + Vector3.new(0, 2, 0), Color3.fromRGB(47, 50, 62), Enum.Material.Metal)
	local glow = part(parent, "LanternGlow", Vector3.new(1.2, 1.2, 1.2), stem.Position + Vector3.new(0, 2.2, 0), Config.HighlightColor, Enum.Material.Neon, Enum.PartType.Ball)
	local light = Instance.new("PointLight")
	light.Name = "LanternLight"
	light.Color = Config.HighlightColor
	light.Brightness = 0.8
	light.Range = 10
	light.Parent = glow
end

local function marker(parent: Instance, position: Vector3, color: Color3)
	part(parent, "PathMarker", Vector3.new(2, 0.15, 2), position, color, Enum.Material.Neon)
end

local function buildAssets()
	local map = Workspace:WaitForChild("Map", 10)
	if not map then
		warn("Final asset polish skipped: Map missing")
		return
	end
	local existing = map:FindFirstChild("VisualAssets")
	if existing and existing:GetAttribute(POLISH_ATTRIBUTE) == true then
		return
	end
	if existing then
		existing:Destroy()
	end

	local assets = Instance.new("Folder")
	assets.Name = "VisualAssets"
	assets:SetAttribute(POLISH_ATTRIBUTE, true)
	assets.Parent = map

	local safeHub = map:FindFirstChild("SafeHub")
	local digZone = map:FindFirstChild("DigZone")
	if safeHub and safeHub:IsA("Folder") then
		local decorations = Instance.new("Folder")
		decorations.Name = "SafeHubDecor"
		decorations.Parent = assets
		for _, position in {
			Vector3.new(-38, 1, -28), Vector3.new(38, 1, -28),
			Vector3.new(-38, 1, 28), Vector3.new(38, 1, 28),
		} do
			rock(decorations, position, 1)
		end
	end

	if digZone and digZone:IsA("BasePart") then
		local markers = Instance.new("Folder")
		markers.Name = "DigZoneMarkers"
		markers.Parent = assets
		for _, offset in {
			Vector3.new(-24, 1.6, -24), Vector3.new(24, 1.6, -24),
			Vector3.new(-24, 1.6, 24), Vector3.new(24, 1.6, 24),
		} do
			marker(markers, digZone.Position + offset, Config.HighlightColor)
		end
	end

	local pathProps = Instance.new("Folder")
	pathProps.Name = "PathProps"
	pathProps.Parent = assets
	for _, position in {
		Vector3.new(-32, 1, 0), Vector3.new(32, 1, 0),
		Vector3.new(0, 1, -32), Vector3.new(0, 1, 32),
	} do
		lantern(pathProps, position)
	end

	map:SetAttribute("VisualAssetVersion", "v1")
end

task.spawn(function()
	for attempt = 1, 10 do
		local success, message = pcall(buildAssets)
		if success then
			local map = Workspace:FindFirstChild("Map")
			if map and map:GetAttribute("VisualAssetVersion") == "v1" then
				return
			end
		else
			warn(string.format("Final asset polish attempt %d failed: %s", attempt, tostring(message)))
		end
		task.wait(1)
	end
	warn("Final asset polish failed after 10 attempts")
end)
