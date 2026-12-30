-- Outside area at the front: entrance apron, ice box, canopy, petrol pumps, pole sign and dumpster.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local Forecourt = {}

local C = Theme.Colors
local PAVEMENT_Y = 0.2 -- Top of the parking asphalt.
local ISLAND_Y = 0.6 -- Top of the pump islands.
local CANOPY_Y = 15.1 -- Underside of the canopy.

local function buildApron(folder: Instance)
	local apron = Instance.new("Folder")
	apron.Name = "EntranceApron"
	apron.Parent = folder

	-- Concrete apron in front of the store. Top is y = 0.35.
	Kit.box(apron, "Apron", Vector3.new(36, 0.35, 3.5), Vector3.new(0, 0.175, 29.75), C.concrete, Enum.Material.Concrete)
	local apronTop = 0.35

	-- Two yellow bollards that protect the storefront.
	for _, x in { -5.9, 5.9 } do
		Kit.cylinder(apron, "Bollard", Vector3.new(x, apronTop + 1.6, 31.0), 3.2, 0.7, Color3.fromRGB(158, 138, 54), Enum.Material.Metal)
		Kit.cylinder(apron, "BollardBand", Vector3.new(x, apronTop + 2.5, 31.0), 0.45, 0.74, C.darkMetal, Enum.Material.Metal, { canCollide = false, canTouch = false })
	end

	-- Old ice box against the wall, right of the entrance.
	Kit.box(apron, "IceBox", Vector3.new(3.4, 6, 2.8), Vector3.new(16.1, apronTop + 3.0, 29.9), C.iceBox, Enum.Material.Metal)
	Kit.box(apron, "IceBoxLid", Vector3.new(3.5, 1.0, 2.9), Vector3.new(16.1, apronTop + 5.5, 29.9), C.iceLid, Enum.Material.Metal)
	Kit.box(apron, "IceBoxVent", Vector3.new(2.4, 0.9, 0.08), Vector3.new(16.1, apronTop + 1.6, 28.46), C.darkMetal, Enum.Material.Metal, { canCollide = false, canTouch = false })

	-- Trash can beside the entrance.
	Kit.cylinder(apron, "TrashCan", Vector3.new(7.4, apronTop + 1.5, 29.6), 3.0, 1.7, C.trim, Enum.Material.Metal)
end

-- Petrol pump that stands on a pump island. Top of the island is y = 0.6.
local function buildPump(parent: Instance, name: string, x: number, z: number, lit: boolean)
	local pump = Instance.new("Folder")
	pump.Name = name
	pump.Parent = parent

	local base = ISLAND_Y
	Kit.box(pump, "Body", Vector3.new(3.0, 4.4, 2.2), Vector3.new(x, base + 2.2, z), C.pumpBody, Enum.Material.Metal)
	Kit.box(pump, "LightBox", Vector3.new(3.0, 1.2, 2.2), Vector3.new(x, base + 5.0, z), C.pumpLightBox, Enum.Material.SmoothPlastic)
	Kit.box(pump, "RedBand", Vector3.new(3.08, 0.5, 2.28), Vector3.new(x, base + 4.0, z), C.canopyStripe, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })

	-- Screens and keypads on both long sides (facing the driving lanes).
	for _, side in { -1, 1 } do
		Kit.box(pump, "ScreenFrame", Vector3.new(0.08, 1.5, 1.4), Vector3.new(x + side * 1.53, base + 3.1, z), C.pumpScreen, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
		Kit.box(pump, "ScreenGlow", Vector3.new(0.04, 0.8, 0.9), Vector3.new(x + side * 1.585, base + 3.25, z), if lit then Color3.fromRGB(104, 150, 130) else C.tubeDead, Enum.Material.Neon, {
			transparency = if lit then 0.2 else 0.5,
			canCollide = false,
			canTouch = false,
			castShadow = false,
		})
		Kit.box(pump, "Keypad", Vector3.new(0.08, 0.7, 0.8), Vector3.new(x + side * 1.54, base + 2.05, z), C.darkMetal, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
	end

	-- Hoses and nozzles on the two short sides.
	for _, side in { -1, 1 } do
		Kit.box(pump, "Hose", Vector3.new(0.4, 3.1, 0.28), Vector3.new(x, base + 2.3, z + side * 1.22), Color3.fromRGB(26, 26, 28), Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
		Kit.box(pump, "Nozzle", Vector3.new(0.55, 0.9, 0.4), Vector3.new(x, base + 3.8, z + side * 1.3), Color3.fromRGB(46, 46, 48), Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
		Kit.box(pump, "TopStrip", Vector3.new(2.3, 0.45, 0.08), Vector3.new(x, base + 5.0, z + side * 1.12), if lit then C.tubeCool else C.tubeDead, Enum.Material.Neon, {
			transparency = if lit then 0.1 else 0.6,
			canCollide = false,
			canTouch = false,
			castShadow = false,
		})
	end
end

local function buildCanopy(folder: Instance, ctx)
	local canopy = Instance.new("Folder")
	canopy.Name = "Canopy"
	canopy.Parent = folder

	-- Slab: x -24..24, z 35..53, y 15.1..16.3.
	Kit.box(canopy, "CanopySlab", Vector3.new(48, 1.2, 18), Vector3.new(0, 15.7, 44), C.canopy, Enum.Material.SmoothPlastic)

	-- Fascia around the canopy edges, with a faded red stripe.
	Kit.box(canopy, "FasciaFront", Vector3.new(48.8, 2.4, 0.4), Vector3.new(0, 16.1, 53.2), C.canopy, Enum.Material.SmoothPlastic)
	Kit.box(canopy, "FasciaBack", Vector3.new(48.8, 2.4, 0.4), Vector3.new(0, 16.1, 34.8), C.canopy, Enum.Material.SmoothPlastic)
	Kit.box(canopy, "FasciaLeft", Vector3.new(0.4, 2.4, 18), Vector3.new(-24.0, 16.1, 44), C.canopy, Enum.Material.SmoothPlastic)
	Kit.box(canopy, "FasciaRight", Vector3.new(0.4, 2.4, 18), Vector3.new(24.0, 16.1, 44), C.canopy, Enum.Material.SmoothPlastic)

	Kit.box(canopy, "StripeFront", Vector3.new(48.8, 0.45, 0.1), Vector3.new(0, 15.45, 53.42), C.canopyStripe, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
	Kit.box(canopy, "StripeBack", Vector3.new(48.8, 0.45, 0.1), Vector3.new(0, 15.45, 34.58), C.canopyStripe, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
	Kit.box(canopy, "StripeLeft", Vector3.new(0.1, 0.45, 18), Vector3.new(-24.22, 15.45, 44), C.canopyStripe, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
	Kit.box(canopy, "StripeRight", Vector3.new(0.1, 0.45, 18), Vector3.new(24.22, 15.45, 44), C.canopyStripe, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })

	-- Four columns that stand on the pump islands and reach the canopy.
	local columnHeight = CANOPY_Y - ISLAND_Y
	for _, x in { -11, 11 } do
		for _, z in { 38.0, 50.0 } do
			Kit.box(canopy, "Column", Vector3.new(1.2, columnHeight, 1.2), Vector3.new(x, ISLAND_Y + columnHeight / 2, z), C.canopy, Enum.Material.SmoothPlastic)
			Kit.box(canopy, "ColumnGuard", Vector3.new(1.6, 2.4, 1.6), Vector3.new(x, ISLAND_Y + 1.2, z), C.canopyStripe, Enum.Material.Metal)
		end
	end

	-- Lights under the canopy. One flickers and one is dead.
	local lights = Instance.new("Folder")
	lights.Name = "CanopyLights"
	lights.Parent = canopy

	local canopyLights = {
		{ x = -16, z = 39.5, style = "steady" },
		{ x = 0, z = 39.5, style = "steady" },
		{ x = 16, z = 39.5, style = "steady" },
		{ x = -16, z = 48.5, style = "flicker" },
		{ x = 0, z = 48.5, style = "steady" },
		{ x = 16, z = 48.5, style = "off" },
	}
	for index, spec in canopyLights do
		Kit.fluorescent(ctx, {
			parent = lights,
			name = "CanopyLight" .. index,
			center = Vector3.new(spec.x, CANOPY_Y, spec.z),
			length = 5,
			width = 0.7,
			brightness = 1.25,
			range = 19,
			lightColor = C.lightCanopy,
			tubeColor = Color3.fromRGB(212, 226, 232),
			shadows = false,
			style = spec.style,
		})
	end
end

local function buildPumps(folder: Instance)
	local pumps = Instance.new("Folder")
	pumps.Name = "Pumps"
	pumps.Parent = folder

	-- Two pump islands. Each one is a raised concrete slab, top y = 0.6.
	Kit.box(pumps, "IslandWest", Vector3.new(4.5, 0.4, 14), Vector3.new(-11, 0.4, 44), C.concrete, Enum.Material.Concrete)
	Kit.box(pumps, "IslandEast", Vector3.new(4.5, 0.4, 14), Vector3.new(11, 0.4, 44), C.concrete, Enum.Material.Concrete)

	-- Three pumps. The last one is dead.
	buildPump(pumps, "Pump1", -11, 44, true)
	buildPump(pumps, "Pump2", 11, 41.4, true)
	buildPump(pumps, "Pump3", 11, 46.6, false)

	-- Two old traffic cones in the driving lanes.
	local function cone(name: string, x: number, z: number)
		Kit.box(pumps, name .. "Base", Vector3.new(1.7, 0.2, 1.7), Vector3.new(x, PAVEMENT_Y + 0.1, z), C.cone, Enum.Material.SmoothPlastic)
		Kit.cylinder(pumps, name .. "Body", Vector3.new(x, PAVEMENT_Y + 0.2 + 1.1, z), 2.2, 1.0, C.cone, Enum.Material.SmoothPlastic)
		Kit.cylinder(pumps, name .. "Band", Vector3.new(x, PAVEMENT_Y + 0.2 + 1.35, z), 0.35, 1.05, C.coneWhite, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
	end
	cone("Cone1", -19.0, 48.0)
	cone("Cone2", 19.2, 39.0)
end

local function buildPoleSign(folder: Instance)
	local sign = Instance.new("Folder")
	sign.Name = "PoleSign"
	sign.Parent = folder

	local centerX, centerZ = -32.5, 62.6
	for _, x in { -35.5, -29.5 } do
		Kit.cylinder(sign, "Pole", Vector3.new(x, PAVEMENT_Y + 11, centerZ), 22, 0.9, C.metal, Enum.Material.Metal)
	end

	-- Sign cabinet: x -38..-27, y 21.5..27.5.
	Kit.box(sign, "Cabinet", Vector3.new(11, 6, 1.2), Vector3.new(centerX, 24.5, centerZ), C.signDark, Enum.Material.SmoothPlastic)
	Kit.box(sign, "FaceFront", Vector3.new(10.2, 5.2, 0.1), Vector3.new(centerX, 24.5, centerZ + 0.65), C.signFace, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
	Kit.box(sign, "FaceBack", Vector3.new(10.2, 5.2, 0.1), Vector3.new(centerX, 24.5, centerZ - 0.65), C.signFace, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })

	-- Red neon "GAS" letters on the face that looks at the road. The "S" is half dead.
	Kit.pixelText(sign, "GasPixel", "GAS", centerX - 4.125, 26.375, centerZ + 0.76, 0.75, 0.75, 0.12, C.tubeRed, Enum.Material.Neon, 3)
end

local function buildDumpster(folder: Instance)
	local dumpster = Instance.new("Folder")
	dumpster.Name = "Dumpster"
	dumpster.Parent = folder
	Kit.box(dumpster, "Body", Vector3.new(8, 5, 4.4), Vector3.new(10, 2.5, 1.8), C.dumpster, Enum.Material.Metal)
	Kit.box(dumpster, "Lid", Vector3.new(8.1, 0.3, 4.5), Vector3.new(10, 5.15, 1.8), Color3.fromRGB(40, 56, 46), Enum.Material.Metal)
	for _, side in { -1, 1 } do
		Kit.box(dumpster, "SidePocket", Vector3.new(0.4, 1.2, 1.8), Vector3.new(10 + side * 4.1, 3.6, 1.8), Color3.fromRGB(40, 56, 46), Enum.Material.Metal)
	end
end

function Forecourt.build(parent: Instance, ctx)
	local folder = Instance.new("Folder")
	folder.Name = "Forecourt"
	folder.Parent = parent
	buildApron(folder)
	buildCanopy(folder, ctx)
	buildPumps(folder)
	buildPoleSign(folder)
	buildDumpster(folder)
end

return Forecourt
