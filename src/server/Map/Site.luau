-- Ground, parking lot, road and road markings.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local Site = {}

function Site.build(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Site"
	folder.Parent = parent

	-- Ground under everything. The top is y = 0.05, just above Roblox's default baseplate.
	Kit.box(folder, "Ground", Vector3.new(460, 2, 460), Vector3.new(0, -0.95, 25), Theme.Colors.grass, Enum.Material.Grass)

	-- Parking lot: x -42..42, z 27..64. It touches the road at z = 64.
	Kit.box(folder, "ParkingAsphalt", Vector3.new(84, 0.4, 37), Vector3.new(0, 0, 45.5), Theme.Colors.asphalt, Enum.Material.Asphalt)

	-- Road: x -170..170, z 64..86.
	Kit.box(folder, "RoadAsphalt", Vector3.new(340, 0.4, 22), Vector3.new(0, 0, 75), Theme.Colors.road, Enum.Material.Asphalt)

	-- Spawn point on the pavement in front of the station. Top is y = 0.6.
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "StationSpawn"
	spawnLocation.Size = Vector3.new(8, 0.4, 6)
	spawnLocation.CFrame = CFrame.new(0, 0.4, 33.5)
	spawnLocation.Anchored = true
	spawnLocation.Neutral = true
	spawnLocation.Duration = 0
	spawnLocation.Color = Theme.Colors.concrete
	spawnLocation.Material = Enum.Material.Concrete
	spawnLocation.TopSurface = Enum.SurfaceType.Smooth
	spawnLocation.BottomSurface = Enum.SurfaceType.Smooth
	spawnLocation.Parent = folder

	local markings = Instance.new("Folder")
	markings.Name = "Markings"
	markings.Parent = folder

	-- Dashed center line of the road.
	for x = -162, 162, 12 do
		Kit.box(markings, "CenterDash", Vector3.new(6, 0.04, 0.45), Vector3.new(x, 0.22, 75), Theme.Colors.lineYellow, Enum.Material.SmoothPlastic, {
			canCollide = false,
			canTouch = false,
			transparency = 0.2,
		})
	end

	-- Solid road edge lines.
	Kit.box(markings, "RoadEdgeSouth", Vector3.new(330, 0.04, 0.4), Vector3.new(0, 0.22, 65.6), Theme.Colors.lineWhite, Enum.Material.SmoothPlastic, {
		canCollide = false,
		canTouch = false,
		transparency = 0.3,
	})
	Kit.box(markings, "RoadEdgeNorth", Vector3.new(330, 0.04, 0.4), Vector3.new(0, 0.22, 84.4), Theme.Colors.lineWhite, Enum.Material.SmoothPlastic, {
		canCollide = false,
		canTouch = false,
		transparency = 0.3,
	})

	-- Parking stalls on the west and east sides.
	local stallLines = { 34, 39.4, 44.8, 50.2, 55.6, 61 }
	local stallStops = { 36.7, 42.1, 47.5, 52.9, 58.3 }

	for side = -1, 1, 2 do
		for index, z in stallLines do
			local worn = (index == 2 or index == 5)
			Kit.box(
				markings,
				if side < 0 then "ParkingLineWest" else "ParkingLineEast",
				Vector3.new(14, 0.04, 0.35),
				Vector3.new(side * 34, 0.22, z),
				Theme.Colors.lineWhite,
				Enum.Material.SmoothPlastic,
				{ canCollide = false, canTouch = false, transparency = if worn then 0.65 else 0.35 }
			)
		end

		for _, z in stallStops do
			Kit.box(
				folder,
				"WheelStop",
				Vector3.new(0.6, 0.35, 3.2),
				Vector3.new(side * 39.5, 0.375, z),
				Theme.Colors.concrete,
				Enum.Material.Concrete
			)
		end
	end

	-- Old oil stains on the pavement. They are flat and do not block movement.
	local stains = {
		{ Vector3.new(-16.5, 0.21, 46.5), Vector3.new(2.6, 0.02, 2.0) },
		{ Vector3.new(2.5, 0.21, 52.0), Vector3.new(2.0, 0.02, 3.0) },
		{ Vector3.new(20.5, 0.21, 45.5), Vector3.new(2.4, 0.02, 1.8) },
		{ Vector3.new(0, 0.21, 58.5), Vector3.new(1.8, 0.02, 2.6) },
	}
	for _, stain in stains do
		Kit.box(folder, "OilStain", stain[2], stain[1], Theme.Colors.stain, Enum.Material.SmoothPlastic, {
			canCollide = false,
			canTouch = false,
			transparency = 0.25,
		})
	end
end

return Site
