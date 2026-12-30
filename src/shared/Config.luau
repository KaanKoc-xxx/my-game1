-- Values shared by the server and the client.

local Config = {}

Config.GameName = "Sky Obby"

-- Number of jumping stages before the finish platform.
Config.StageCount = 20

-- Every Nth stage is a green checkpoint that saves your progress.
Config.CheckpointEvery = 4

-- Lobby.
Config.LobbyPosition = Vector3.new(0, 10, 0)
Config.LobbySize = Vector3.new(40, 2, 40)
Config.SpawnOffset = Vector3.new(0, 1.5, -12)

-- Platforms.
Config.PlatformSize = Vector3.new(10, 1, 10)
Config.CheckpointSize = Vector3.new(12, 1, 12)
Config.FinishSize = Vector3.new(22, 2, 22)

return Config
