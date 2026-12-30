-- Handles checkpoints, hazards, the finish line and the reset button.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

type PlayerState = {
	stage: number,
	checkpoint: Vector3?,
	finished: boolean,
}

type MapInfo = {
	checkpoints: { [number]: BasePart },
	lavaParts: { BasePart },
	finish: BasePart,
}

type Remotes = {
	ResetCharacter: RemoteEvent,
	ShowMessage: RemoteEvent,
}

local ObbyService = {}

local states: { [Player]: PlayerState } = {}

local function getStatValue(player: Player, statName: string): IntValue?
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return nil
	end
	local value = leaderstats:FindFirstChild(statName)
	if value and value:IsA("IntValue") then
		return value
	end
	return nil
end

local function killCharacter(player: Player)
	local character = player.Character
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid.Health = 0
	end
end

function ObbyService.start(mapInfo: MapInfo, remotes: Remotes)
	local function onCharacterAdded(player: Player, character: Model)
		local state = states[player]
		local checkpoint = state and state.checkpoint
		if not checkpoint then
			return
		end

		-- Wait for the character to load, then move it to the saved checkpoint.
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if root and root:IsA("BasePart") and player.Character == character then
			root.CFrame = CFrame.new(checkpoint)
		end
	end

	local function onPlayerAdded(player: Player)
		states[player] = { stage = 0, checkpoint = nil, finished = false }

		local leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"

		local stageValue = Instance.new("IntValue")
		stageValue.Name = "Stage"
		stageValue.Parent = leaderstats

		local winsValue = Instance.new("IntValue")
		winsValue.Name = "Wins"
		winsValue.Parent = leaderstats

		leaderstats.Parent = player

		player.CharacterAdded:Connect(function(character)
			onCharacterAdded(player, character)
		end)

		if player.Character then
			task.spawn(onCharacterAdded, player, player.Character)
		end
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)

	-- Green checkpoint platforms save the progress of the player.
	for stage, platform in mapInfo.checkpoints do
		platform.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if not player then
				return
			end
			local state = states[player]
			if not state or state.finished then
				return
			end
			if state.stage >= stage then
				return
			end

			state.stage = stage
			state.checkpoint = platform.Position + Vector3.new(0, 4, 0)

			local stageValue = getStatValue(player, "Stage")
			if stageValue then
				stageValue.Value = stage
			end
		end)
	end

	-- Lava kills the player. The player respawns at the last checkpoint.
	for _, lava in mapInfo.lavaParts do
		lava.Touched:Connect(function(hit)
			local character = hit.Parent
			if not character then
				return
			end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				humanoid.Health = 0
			end
		end)
	end

	-- Finish platform gives one win, then sends the player back to the lobby.
	mapInfo.finish.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player then
			return
		end
		local state = states[player]
		if not state or state.finished then
			return
		end

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not humanoid or humanoid.Health <= 0 then
			return
		end

		state.finished = true
		state.stage = 0
		state.checkpoint = nil

		local stageValue = getStatValue(player, "Stage")
		if stageValue then
			stageValue.Value = 0
		end

		local winsValue = getStatValue(player, "Wins")
		if winsValue then
			winsValue.Value += 1
		end

		remotes.ShowMessage:FireClient(player, "You finished the Sky Obby!")

		task.delay(2, function()
			if player.Parent and player.Character == character then
				killCharacter(player)
			end
		end)

		task.delay(2.5, function()
			state.finished = false
		end)
	end)

	-- The reset button kills the player. The player respawns at the last checkpoint.
	remotes.ResetCharacter.OnServerEvent:Connect(function(player)
		killCharacter(player)
	end)
end

return ObbyService
