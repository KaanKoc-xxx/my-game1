-- Server entry point for THE LAST SHIFT.
-- Builds the whole gas station map from code, sets the night mood and starts the light flicker.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameInfo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameInfo"))
local Lighting = require(script.Lighting)
local Site = require(script.Site)
local Building = require(script.Building)
local Store = require(script.Store)
local BackRooms = require(script.BackRooms)
local Forecourt = require(script.Forecourt)
local Forest = require(script.Forest)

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
Forecourt.build(map, ctx)
Forest.build(map)

Lighting.startFlicker(ctx.flickers)
