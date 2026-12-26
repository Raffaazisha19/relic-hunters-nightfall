--!strict

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.VisualConfig)
local POLISH_ATTRIBUTE = "RelicHuntersVisualPolish"

local function stylePart(instance: Instance, color: Color3, material: Enum.Material)
	if instance:IsA("BasePart") then
		instance.Color = color
		instance.Material = material
	end
end

local function addHighlight(parent: Instance, name: string, color: Color3)
	if parent:FindFirstChild(name) then
		return
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = name
	highlight.FillColor = color
	highlight.FillTransparency = 0.82
	highlight.OutlineColor = color
	highlight.OutlineTransparency = 0.15
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = parent
end

local function addSign(part: BasePart, text: string, color: Color3)
	if part:FindFirstChild("PolishSign") then
		return
	end
	local surface = Instance.new("SurfaceGui")
	surface.Name = "PolishSign"
	surface.Face = Enum.NormalId.Front
	surface.LightInfluence = 0
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 35
	surface.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.35
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = surface
end

local function addPedestalLight(displayPoint: BasePart)
	if displayPoint:FindFirstChild("PolishLight") then
		return
	end
	local light = Instance.new("PointLight")
	light.Name = "PolishLight"
	light.Color = Config.HighlightColor
	light.Brightness = 0.7
	light.Range = 8
	light.Shadows = true
	light.Parent = displayPoint
end

local function applyPolish()
	local map = Workspace:WaitForChild("Map", 10)
	if not map then
		warn("Visual polish skipped: Workspace.Map is missing after 10 seconds")
		return
	end
	map:WaitForChild("SafeHub", 10)
	map:WaitForChild("DigZone", 10)
	map:WaitForChild("Shop", 10)
	map:WaitForChild("PlayerBases", 10)
	Workspace:WaitForChild("Pedestals", 10)

	Lighting.Ambient = Config.Ambient
	Lighting.OutdoorAmbient = Config.OutdoorAmbient
	Lighting.Brightness = 2
	Lighting.ClockTime = 14
	Lighting.GlobalShadows = true

	local safeHub = map:FindFirstChild("SafeHub")
	if safeHub then
		for _, descendant in safeHub:GetDescendants() do
			stylePart(descendant, Config.SafeHubColor, Enum.Material.SmoothPlastic)
		end
	end

	local digZone = map:FindFirstChild("DigZone")
	if digZone and digZone:IsA("BasePart") then
		stylePart(digZone, Config.DigZoneColor, Enum.Material.Ground)
		addHighlight(digZone, "DigZoneHighlight", Config.HighlightColor)
		addSign(digZone, "EXCAVATION", Config.HighlightColor)
	end

	local shop = map:FindFirstChild("Shop")
	if shop then
		for _, descendant in shop:GetDescendants() do
			stylePart(descendant, Config.ShopColor, Enum.Material.WoodPlanks)
		end
		if shop:IsA("BasePart") then
			addHighlight(shop, "ShopHighlight", Config.HighlightColor)
			addSign(shop, "RELIC SHOP", Config.PanelColor)
		end
	end

	local bases = map:FindFirstChild("PlayerBases")
	if bases then
		for _, base in bases:GetChildren() do
			for _, descendant in base:GetDescendants() do
				stylePart(descendant, Config.BaseColor, Enum.Material.SmoothPlastic)
			end
		end
	end

	local pedestals = Workspace:FindFirstChild("Pedestals")
	if pedestals then
		for _, pedestal in pedestals:GetChildren() do
			for _, descendant in pedestal:GetDescendants() do
				stylePart(descendant, Config.PedestalColor, Enum.Material.Marble)
				if descendant:IsA("BasePart") and descendant.Name == "DisplayPoint" then
					addHighlight(descendant, "DisplayPointHighlight", Config.HighlightColor)
					addPedestalLight(descendant)
				end
			end
		end
	end

	map:SetAttribute(POLISH_ATTRIBUTE, true)
	map:SetAttribute("VisualPolishVersion", "v1")
end

task.spawn(function()
	for attempt = 1, 10 do
		local success, message = pcall(applyPolish)
		if success then
			local map = Workspace:FindFirstChild("Map")
			if map and map:GetAttribute(POLISH_ATTRIBUTE) == true then
				return
			end
		else
			warn(string.format("Visual polish attempt %d failed: %s", attempt, tostring(message)))
		end
		task.wait(1)
	end
	warn("Visual polish failed after 10 attempts")
end)
