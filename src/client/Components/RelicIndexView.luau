--!strict

local UIConfig = require(game.ReplicatedStorage.Shared.Config.UIConfig)

local RelicIndexView = {}

function RelicIndexView.create(parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = "RelicIndex"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.8, 0.72)
	frame.BackgroundColor3 = UIConfig.PanelColor
	frame.BackgroundTransparency = 0.05
	frame.Visible = false
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = frame

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -32, 0, 44)
	title.Position = UDim2.fromOffset(16, 12)
	title.BackgroundTransparency = 1
	title.Text = "Relic Index"
	title.TextColor3 = UIConfig.TextColor
	title.TextSize = 26
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = frame

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromScale(0.29, 0.25)
	grid.CellPadding = UDim2.fromScale(0.025, 0.035)
	grid.SortOrder = Enum.SortOrder.LayoutOrder

	local cards = Instance.new("Frame")
	cards.Name = "Cards"
	cards.Position = UDim2.fromScale(0.04, 0.17)
	cards.Size = UDim2.fromScale(0.92, 0.76)
	cards.BackgroundTransparency = 1
	cards.Parent = frame
	grid.Parent = cards

	return frame
end

function RelicIndexView.render(frame: Frame, relicIndex: { [string]: boolean }, relicIds: { string })
	local cards = frame:FindFirstChild("Cards")
	if not cards then
		return
	end
	for _, child in cards:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for index, relicId in relicIds do
		local card = Instance.new("TextLabel")
		card.Name = relicId
		card:SetAttribute("RelicCard", true)
		card.BackgroundColor3 = UIConfig.PanelColor
		card.TextColor3 = UIConfig.TextColor
		card.TextSize = 14
		card.Font = Enum.Font.GothamMedium
		card.TextWrapped = true
		card.Text = if relicIndex[relicId] then relicId else "???"
		card.LayoutOrder = index
		card.Parent = cards

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = card
	end
end

return RelicIndexView
