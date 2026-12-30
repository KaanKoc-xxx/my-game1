-- Client entry point: adds a soft dark vignette for the horror mood.
-- The vignette is only visual. It does not touch gameplay.

local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Vignette"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 5
screenGui.Parent = playerGui

local function edge(name: string, position: UDim2, size: UDim2, rotation: number)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	frame.BorderSizePixel = 0
	frame.Position = position
	frame.Size = size
	frame.Parent = screenGui

	local gradient = Instance.new("UIGradient")
	gradient.Rotation = rotation
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = frame
end

edge("Top", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.2), 90)
edge("Bottom", UDim2.new(0, 0, 0.78, 0), UDim2.fromScale(1, 0.22), 270)
edge("Left", UDim2.fromScale(0, 0), UDim2.fromScale(0.16, 1), 0)
edge("Right", UDim2.new(0.84, 0, 0, 0), UDim2.fromScale(0.16, 1), 180)
