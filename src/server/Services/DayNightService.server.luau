--!strict

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.DayNightConfig)

local events = ReplicatedStorage:FindFirstChild("Events")
if not events then
	events = Instance.new("Folder")
	events.Name = "Events"
	events.Parent = ReplicatedStorage
end

local phaseChanged = events:FindFirstChild("PhaseChanged")
if not phaseChanged then
	phaseChanged = Instance.new("RemoteEvent")
	phaseChanged.Name = "PhaseChanged"
	phaseChanged.Parent = events
end

local function setPhase(phase: "DAY" | "NIGHT", duration: number)
	local startedAt = workspace:GetServerTimeNow()
	local endsAt = startedAt + duration
	workspace:SetAttribute("Phase", phase)
	workspace:SetAttribute("PhaseStartedAt", startedAt)
	workspace:SetAttribute("PhaseEndsAt", endsAt)
	phaseChanged:FireAllClients(phase, startedAt, endsAt)

	local targetClockTime = if phase == "DAY" then 14 else 0
	Lighting.ClockTime = targetClockTime
end

local function runCycle()
	while true do
		setPhase("DAY", Config.DayDurationSeconds)
		task.wait(Config.DayDurationSeconds)
		setPhase("NIGHT", Config.NightDurationSeconds)
		task.wait(Config.NightDurationSeconds)
	end
end

task.spawn(runCycle)
