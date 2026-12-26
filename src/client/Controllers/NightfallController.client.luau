--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local events = ReplicatedStorage:WaitForChild("Events")
local phaseChanged = events:WaitForChild("PhaseChanged") :: RemoteEvent
local stealRequest = events:WaitForChild("StealRequest") :: RemoteEvent
local stealResult = events:WaitForChild("StealResult") :: RemoteEvent

local function bindPrompts()
	local folder = Workspace:FindFirstChild("Pedestals")
	if not folder then
		return
	end
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("ProximityPrompt") and descendant.Name == "StealPrompt" then
			descendant.Enabled = Workspace:GetAttribute("Phase") == "NIGHT"
			descendant.Triggered:Connect(function()
				stealRequest:FireServer(descendant.Parent and descendant.Parent.Parent and descendant.Parent.Parent.Name)
			end)
		end
	end
end

phaseChanged.OnClientEvent:Connect(function(phase: string, _startedAt: number, _endsAt: number)
	print("Phase changed:", phase)
	local folder = Workspace:FindFirstChild("Pedestals")
	if folder then
		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("ProximityPrompt") and descendant.Name == "StealPrompt" then
				descendant.Enabled = phase == "NIGHT"
			end
		end
	end
end)

stealResult.OnClientEvent:Connect(function(success: boolean, pedestalId: string)
	if success then
		print("Relic stolen from:", pedestalId)
	end
end)

bindPrompts()
