--!strict

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.MonetizationConfig)
local PersistenceConfig = require(ReplicatedStorage.Shared.Config.PersistenceConfig)
local ProfileRegistry = require(script.Parent.Parent.ProfileRegistry)

local playerStore = DataStoreService:GetDataStore(PersistenceConfig.DataStoreName)

local function keyFor(userId: number): string
	return string.format("Player_%d", userId)
end

for _, gamePassId in Config.GamePassIds do
	if gamePassId > 0 then
		MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, purchasedPassId, wasPurchased)
			if purchasedPassId == gamePassId and wasPurchased then
				local profile = ProfileRegistry.get(player)
				profile.HasVIP = true
			end
		end)
	end
end

Players.PlayerAdded:Connect(function(player)
	for _, gamePassId in Config.GamePassIds do
		if gamePassId > 0 then
			local success, ownsPass = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamePassId)
			end)
			if success and ownsPass then
				ProfileRegistry.get(player).HasVIP = true
			end
		end
	end
end)

local function processReceipt(receiptInfo): Enum.ProductPurchaseDecision
	local reward = Config.DeveloperProductRewards[receiptInfo.ProductId]
	if not reward then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local grantedThisAttempt = false
	local success = pcall(function()
		playerStore:UpdateAsync(keyFor(receiptInfo.PlayerId), function(previous)
			local data = if type(previous) == "table" then previous else {}
			local processed = if type(data.ProcessedReceipts) == "table" then data.ProcessedReceipts else {}
			local receiptId = tostring(receiptInfo.PurchaseId)
			if processed[receiptId] == true then
				return data
			end
			data.Coins = (if type(data.Coins) == "number" then data.Coins else 0) + (reward.Coins or 0)
			if reward.BoostSeconds and reward.BoostSeconds > 0 then
				local currentBoost = if type(data.BoostEndsAt) == "number" then data.BoostEndsAt else 0
				data.BoostEndsAt = math.max(currentBoost, os.time()) + reward.BoostSeconds
			end
			processed[receiptId] = true
			data.ProcessedReceipts = processed
			grantedThisAttempt = true
			return data
		end)
	end)
	if not success then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if player and grantedThisAttempt then
		local profile = ProfileRegistry.get(player)
		profile.Coins += reward.Coins or 0
		if reward.BoostSeconds and reward.BoostSeconds > 0 then
			profile.BoostEndsAt = math.max(profile.BoostEndsAt, os.time()) + reward.BoostSeconds
		end
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

MarketplaceService.ProcessReceipt = processReceipt
