--!strict

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local digRequest = events:WaitForChild("DigRequest") :: RemoteEvent
local artifactFound = events:WaitForChild("ArtifactFound") :: RemoteEvent
local sellAllRequest = events:WaitForChild("SellAllRequest") :: RemoteEvent

local function digAction(_actionName: string, inputState: Enum.UserInputState): Enum.ContextActionResult
	if inputState == Enum.UserInputState.Begin then
		digRequest:FireServer("DigZone")
	end
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction("Excavate", digAction, true, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
ContextActionService:SetTitle("Excavate", "Dig")
ContextActionService:SetPosition("Excavate", UDim2.fromScale(0.78, 0.7))

local autoDigEnabled = false
local function toggleAutoDig(_actionName: string, inputState: Enum.UserInputState): Enum.ContextActionResult
	if inputState == Enum.UserInputState.Begin then
		autoDigEnabled = not autoDigEnabled
		print("Auto-Dig:", autoDigEnabled and "ON" or "OFF")
	end
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction("ToggleAutoDig", toggleAutoDig, false, Enum.KeyCode.R, Enum.KeyCode.ButtonY)

task.spawn(function()
	while true do
		task.wait(1.1)
		if autoDigEnabled then
			digRequest:FireServer("DigZone")
		end
	end
end)

local function playFindEffect()
	local character = game.Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local attachment = Instance.new("Attachment")
	attachment.Parent = root
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "RelicFindBurst"
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 210, 102))
	emitter.LightEmission = 0.8
	emitter.Lifetime = NumberRange.new(0.35, 0.7)
	emitter.Rate = 0
	emitter.Speed = NumberRange.new(5, 9)
	emitter.SpreadAngle = Vector2.new(360, 360)
	emitter.Parent = attachment
	emitter:Emit(18)
	task.delay(1, function()
		attachment:Destroy()
	end)
end

artifactFound.OnClientEvent:Connect(function(relicData: { [string]: unknown }, coins: number, inventoryCount: number)
	print(string.format(
		"Artifact found: %s [%s/%s] | Coins: %d | Inventory: %d",
		tostring(relicData.Name),
		tostring(relicData.Rarity),
		tostring(relicData.Mutation),
		coins,
		inventoryCount
	))
	playFindEffect()
end)
