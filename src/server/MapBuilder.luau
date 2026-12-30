-- Builds the whole obby map from code when the server starts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local MapBuilder = {}

local BASE_Y = 14
local BASE_Z = -30
local STAGE_GAP_Z = 12
local STAGE_RISE = 2.2

local MOVING_STAGES = { 7, 14 }
local LAVA_STAGES = { 6, 12 }

local MOVING_HEIGHT = 5

local STAGE_COLORS = {
	Color3.fromRGB(255, 120, 120),
	Color3.fromRGB(255, 190, 100),
	Color3.fromRGB(255, 240, 120),
	Color3.fromRGB(130, 230, 140),
	Color3.fromRGB(120, 200, 255),
	Color3.fromRGB(180, 150, 255),
}

local CHECKPOINT_COLOR = Color3.fromRGB(90, 220, 120)
local LAVA_COLOR = Color3.fromRGB(255, 60, 40)
local FINISH_COLOR = Color3.fromRGB(255, 215, 90)
local LOBBY_COLOR = Color3.fromRGB(70, 80, 100)

type MapInfo = {
	map: Folder,
	checkpoints: { [number]: BasePart },
	lavaParts: { BasePart },
	finish: BasePart,
}

local function stagePosition(stage: number): Vector3
	local x = if stage % 2 == 1 then -4 else 4
	local y = BASE_Y + (stage - 1) * STAGE_RISE
	local z = BASE_Z - (stage - 1) * STAGE_GAP_Z
	return Vector3.new(x, y, z)
end

local function createPart(
	parent: Instance,
	name: string,
	size: Vector3,
	position: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

function MapBuilder.build(): MapInfo
	local map = Instance.new("Folder")
	map.Name = "ObbyMap"
	map.Parent = Workspace

	local checkpoints: { [number]: BasePart } = {}
	local lavaParts: { BasePart } = {}

	-- Lobby floor and spawn point.
	createPart(map, "Lobby", Config.LobbySize, Config.LobbyPosition, LOBBY_COLOR)

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "LobbySpawn"
	spawnLocation.Size = Vector3.new(10, 1, 10)
	spawnLocation.Position = Config.LobbyPosition + Config.SpawnOffset
	spawnLocation.Anchored = true
	spawnLocation.Neutral = true
	spawnLocation.Duration = 0
	spawnLocation.Color = CHECKPOINT_COLOR
	spawnLocation.Material = Enum.Material.SmoothPlastic
	spawnLocation.TopSurface = Enum.SurfaceType.Smooth
	spawnLocation.BottomSurface = Enum.SurfaceType.Smooth
	spawnLocation.Parent = map

	-- Jumping stages.
	for stage = 1, Config.StageCount do
		local isCheckpoint = stage % Config.CheckpointEvery == 0
		local position = stagePosition(stage)
		local size = if isCheckpoint then Config.CheckpointSize else Config.PlatformSize
		local color = if isCheckpoint then CHECKPOINT_COLOR else STAGE_COLORS[(stage - 1) % #STAGE_COLORS + 1]

		local platform = createPart(map, "Stage" .. stage, size, position, color)

		if isCheckpoint then
			checkpoints[stage] = platform
		end

		-- Lava strip in the middle of the platform. Jump over it.
		if table.find(LAVA_STAGES, stage) then
			local lava = createPart(
				map,
				"Lava" .. stage,
				Vector3.new(size.X, 0.4, 1.6),
				position + Vector3.new(0, 0.7, 0),
				LAVA_COLOR,
				Enum.Material.Neon
			)
			lavaParts[#lavaParts + 1] = lava
		end

		-- A platform that moves up and down.
		if table.find(MOVING_STAGES, stage) then
			local tweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
			local tween = TweenService:Create(platform, tweenInfo, { Position = position + Vector3.new(0, MOVING_HEIGHT, 0) })
			tween:Play()
		end
	end

	-- Finish platform with a glowing trophy.
	local finishPosition = stagePosition(Config.StageCount + 1)
	finishPosition = Vector3.new(0, finishPosition.Y, finishPosition.Z)

	local finish = createPart(map, "Finish", Config.FinishSize, finishPosition, FINISH_COLOR)

	local trophy = createPart(
		map,
		"Trophy",
		Vector3.new(3, 5, 3),
		finishPosition + Vector3.new(0, 3.5, -7),
		Color3.fromRGB(255, 200, 40),
		Enum.Material.Neon
	)
	trophy.CanCollide = false

	return {
		map = map,
		checkpoints = checkpoints,
		lavaParts = lavaParts,
		finish = finish,
	}
end

return MapBuilder
