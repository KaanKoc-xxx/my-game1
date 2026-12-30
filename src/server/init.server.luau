-- Server entry point for THE LAST SHIFT.
-- Builds the whole gas station map from code, sets the night mood and starts the light flicker.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameInfo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameInfo"))

-- Rojo puts the modules of src/server/Map inside a Folder named "Map" under this script.
local Map = script:WaitForChild("Map")
local Lighting = require(Map.Lighting)
local Site = require(Map.Site)
local Building = require(Map.Building)
local Store = require(Map.Store)
local BackRooms = require(Map.BackRooms)
local Props = require(Map.Props)
local Forecourt = require(Map.Forecourt)
local Forest = require(Map.Forest)

print("[THE LAST SHIFT] Building the map")

-- Remove an older copy of the map, for example after a script reload.
local oldMap = Workspace:FindFirstChild(GameInfo.MapName)
if oldMap then
	oldMap:Destroy()
end

local map = Instance.new("Folder")
map.Name = GameInfo.MapName
map.Parent = Workspace

-- Shared context for the light flicker. Seeded random keeps the flicker stable.
local ctx = {
	flickers = {},
	flickerSeed = 0,
}

Lighting.applyNight()

-- Ground, parking lot and road first, so the buildings sit on top.
Site.build(map)
Building.build(map, ctx)
Store.build(map, ctx)
BackRooms.build(map, ctx)
Props.build(map)
Forecourt.build(map, ctx)
Forest.build(map)

-- A default template Baseplate or spawn pad would fight with the map.
-- Hide them so the station always looks right and every player spawns at StationSpawn.
for _, item in Workspace:GetDescendants() do
	if item:IsA("SpawnLocation") and not item:IsDescendantOf(map) then
		item.Enabled = false
		item.Transparency = 1
		item.CanCollide = false
		item.CanTouch = false
		item.CastShadow = false
	elseif item:IsA("BasePart") and item.Name == "Baseplate" and item.Parent == Workspace then
		item.Transparency = 1
		item.CanCollide = false
		item.CanTouch = false
		item.CastShadow = false
	end
end

Lighting.startFlicker(ctx.flickers)
