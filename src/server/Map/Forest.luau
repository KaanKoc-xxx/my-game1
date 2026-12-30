-- The dark forest that surrounds the station.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local Forest = {}

local C = Theme.Colors

-- Returns true when a tree must not grow at this spot.
local function isBlocked(x: number, z: number): boolean
	-- Road corridor, including its shoulders.
	if z > 58 and z < 90 then
		return true
	end
	-- Parking lot and pump area.
	if x > -45 and x < 45 and z > 26 then
		return true
	end
	-- Building, apron and area behind the building.
	if x > -23 and x < 23 and z > -4 and z < 34 then
		return true
	end
	return false
end

local function buildTree(parent: Instance, x: number, z: number, rng: Random)
	local height = rng:NextNumber(16, 26)
	local diameter = rng:NextNumber(1.3, 2.2)
	local shade = rng:NextNumber(0, 1)
	local trunkColor = Color3.fromRGB(46 + math.floor(shade * 12), 36 + math.floor(shade * 8), 28 + math.floor(shade * 6))

	-- Trunk stands on the ground (y = 0).
	Kit.cylinder(parent, "Trunk", Vector3.new(x, height / 2, z), height, diameter, trunkColor, Enum.Material.Wood)

	-- Some trees are dead and bare.
	if rng:NextNumber() < 0.15 then
		return
	end

	-- Overlapping leaf blobs around the top of the trunk. They do not block players.
	local mainDiameter = rng:NextNumber(8, 12)
	local leafShade = rng:NextNumber(0, 1)
	local leafColor = Color3.fromRGB(20 + math.floor(leafShade * 8), 34 + math.floor(leafShade * 10), 24 + math.floor(leafShade * 6))
	local leafOptions = { canCollide = false, canTouch = false, castShadow = false }

	Kit.ball(parent, "Leaves", Vector3.new(x, height - 2, z), mainDiameter, leafColor, Enum.Material.Grass, leafOptions)

	local angle = rng:NextNumber(0, math.pi * 2)
	local distance = mainDiameter * 0.5
	local secondDiameter = mainDiameter * rng:NextNumber(0.65, 0.85)
	Kit.ball(
		parent,
		"Leaves",
		Vector3.new(x + math.cos(angle) * distance, height - 4, z + math.sin(angle) * distance),
		secondDiameter,
		leafColor,
		Enum.Material.Grass,
		leafOptions
	)

	local angle2 = angle + rng:NextNumber(1.6, 2.6)
	local distance2 = mainDiameter * 0.42
	local thirdDiameter = mainDiameter * rng:NextNumber(0.5, 0.65)
	Kit.ball(
		parent,
		"Leaves",
		Vector3.new(x + math.cos(angle2) * distance2, height - 5.5, z + math.sin(angle2) * distance2),
		thirdDiameter,
		leafColor,
		Enum.Material.Grass,
		leafOptions
	)
end

function Forest.build(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Forest"
	folder.Parent = parent

	local rng = Random.new(90125)

	-- An even spread of trees with some random offset and small gaps.
	for gridX = -132, 132, 12 do
		for gridZ = -96, 144, 12 do
			local x = gridX + rng:NextNumber(-4, 4)
			local z = gridZ + rng:NextNumber(-4, 4)
			local skip = rng:NextNumber() < 0.1
			if not skip and not isBlocked(x, z) then
				buildTree(folder, x, z, rng)
			end
		end
	end

	-- Low bushes around the edges of the parking lot.
	local bushes = {
		Vector3.new(-47, 0, 30),
		Vector3.new(-49, 0, 43),
		Vector3.new(-48, 0, 56),
		Vector3.new(47.5, 0, 31),
		Vector3.new(49, 0, 46),
		Vector3.new(48, 0, 57),
		Vector3.new(-26, 0, -1),
		Vector3.new(26, 0, -2),
	}
	for _, spot in bushes do
		local diameter = rng:NextNumber(2.4, 3.2)
		Kit.ball(folder, "Bush", Vector3.new(spot.X, diameter / 2, spot.Z), diameter, C.leaf, Enum.Material.Grass, {
			canCollide = false,
			canTouch = false,
		})
	end
end

return Forest
