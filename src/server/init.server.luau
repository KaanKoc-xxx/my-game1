-- Server entry point: builds the map and starts the game logic.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local MapBuilder = require(script.MapBuilder)
local ObbyService = require(script.ObbyService)

-- A falling player respawns faster when this value is higher.
pcall(function()
	Workspace.FallenPartsDestroyHeight = -40
end)

-- Simple daylight for the sky obby.
Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(120, 120, 140)
Lighting.OutdoorAmbient = Color3.fromRGB(160, 160, 170)

-- Remote events for the client UI.
local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "Remotes"
remotesFolder.Parent = ReplicatedStorage

local function createRemote(name: string): RemoteEvent
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = remotesFolder
	return remote
end

local remotes = {
	ResetCharacter = createRemote("ResetCharacter"),
	ShowMessage = createRemote("ShowMessage"),
}

local mapInfo = MapBuilder.build()
ObbyService.start(mapInfo, remotes)
