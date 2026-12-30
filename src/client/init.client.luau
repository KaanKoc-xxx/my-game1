-- Client entry point: builds the UI from code and connects it to the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local resetRemote = remotesFolder:WaitForChild("ResetCharacter") :: RemoteEvent
local messageRemote = remotesFolder:WaitForChild("ShowMessage") :: RemoteEvent

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local PANEL_COLOR = Color3.fromRGB(20, 24, 34)
local TEXT_COLOR = Color3.fromRGB(255, 255, 255)

local function addCorner(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ObbyGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Title bar at the top center.
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.AnchorPoint = Vector2.new(0.5, 0)
titleBar.Position = UDim2.new(0.5, 0, 0, 14)
titleBar.Size = UDim2.fromOffset(340, 54)
titleBar.BackgroundColor3 = PANEL_COLOR
titleBar.BackgroundTransparency = 0.15
titleBar.BorderSizePixel = 0
titleBar.Parent = screenGui
addCorner(titleBar, 14)

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.BackgroundTransparency = 1
titleLabel.Size = UDim2.fromScale(1, 1)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = Config.GameName
titleLabel.TextColor3 = TEXT_COLOR
titleLabel.TextSize = 26
titleLabel.Parent = titleBar

-- Stage and win counters at the top right.
local statsPanel = Instance.new("Frame")
statsPanel.Name = "StatsPanel"
statsPanel.AnchorPoint = Vector2.new(1, 0)
statsPanel.Position = UDim2.new(1, -16, 0, 16)
statsPanel.Size = UDim2.fromOffset(180, 84)
statsPanel.BackgroundColor3 = PANEL_COLOR
statsPanel.BackgroundTransparency = 0.15
statsPanel.BorderSizePixel = 0
statsPanel.Parent = screenGui
addCorner(statsPanel, 14)

local stageLabel = Instance.new("TextLabel")
stageLabel.Name = "StageLabel"
stageLabel.BackgroundTransparency = 1
stageLabel.Position = UDim2.fromScale(0, 0)
stageLabel.Size = UDim2.fromScale(1, 0.5)
stageLabel.Font = Enum.Font.GothamBold
stageLabel.Text = string.format("Stage: 0 / %d", Config.StageCount)
stageLabel.TextColor3 = TEXT_COLOR
stageLabel.TextSize = 20
stageLabel.Parent = statsPanel

local winsLabel = Instance.new("TextLabel")
winsLabel.Name = "WinsLabel"
winsLabel.BackgroundTransparency = 1
winsLabel.Position = UDim2.fromScale(0, 0.5)
winsLabel.Size = UDim2.fromScale(1, 0.5)
winsLabel.Font = Enum.Font.GothamBold
winsLabel.Text = "Wins: 0"
winsLabel.TextColor3 = Color3.fromRGB(255, 225, 120)
winsLabel.TextSize = 20
winsLabel.Parent = statsPanel

-- Reset button at the bottom right.
local resetButton = Instance.new("TextButton")
resetButton.Name = "ResetButton"
resetButton.AnchorPoint = Vector2.new(1, 1)
resetButton.Position = UDim2.new(1, -20, 1, -20)
resetButton.Size = UDim2.fromOffset(190, 54)
resetButton.BackgroundColor3 = Color3.fromRGB(235, 80, 80)
resetButton.BorderSizePixel = 0
resetButton.Font = Enum.Font.GothamBold
resetButton.Text = "Reset to Checkpoint"
resetButton.TextColor3 = TEXT_COLOR
resetButton.TextSize = 17
resetButton.Parent = screenGui
addCorner(resetButton, 14)

-- Short hint at the bottom center.
local hintLabel = Instance.new("TextLabel")
hintLabel.Name = "HintLabel"
hintLabel.AnchorPoint = Vector2.new(0.5, 1)
hintLabel.Position = UDim2.new(0.5, 0, 1, -14)
hintLabel.Size = UDim2.fromOffset(520, 28)
hintLabel.BackgroundTransparency = 1
hintLabel.Font = Enum.Font.GothamMedium
hintLabel.Text = "Jump on the platforms. Green platforms save your progress. Jump over lava."
hintLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
hintLabel.TextStrokeTransparency = 0.4
hintLabel.TextSize = 17
hintLabel.Parent = screenGui

-- Message shown when the player finishes the obby.
local messageLabel = Instance.new("TextLabel")
messageLabel.Name = "Message"
messageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
messageLabel.Position = UDim2.fromScale(0.5, 0.3)
messageLabel.Size = UDim2.fromOffset(560, 70)
messageLabel.BackgroundTransparency = 1
messageLabel.Font = Enum.Font.GothamBold
messageLabel.Text = ""
messageLabel.TextColor3 = Color3.fromRGB(255, 235, 120)
messageLabel.TextStrokeTransparency = 0
messageLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
messageLabel.TextSize = 34
messageLabel.Visible = false
messageLabel.Parent = screenGui

resetButton.Activated:Connect(function()
	resetRemote:FireServer()
end)

local messageToken = 0
messageRemote.OnClientEvent:Connect(function(text: string)
	messageToken += 1
	local token = messageToken
	messageLabel.Text = text
	messageLabel.Visible = true

	task.delay(3, function()
		if token == messageToken then
			messageLabel.Visible = false
		end
	end)
end)

-- Keep the counters in sync with the leaderstats values from the server.
task.spawn(function()
	local leaderstats = player:WaitForChild("leaderstats")

	local stageValue = leaderstats:WaitForChild("Stage") :: IntValue
	local function updateStage(value: number)
		stageLabel.Text = string.format("Stage: %d / %d", value, Config.StageCount)
	end
	updateStage(stageValue.Value)
	stageValue.Changed:Connect(updateStage)

	local winsValue = leaderstats:WaitForChild("Wins") :: IntValue
	local function updateWins(value: number)
		winsLabel.Text = string.format("Wins: %d", value)
	end
	updateWins(winsValue.Value)
	winsValue.Changed:Connect(updateWins)
end)
