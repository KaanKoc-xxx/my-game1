-- The gas station building: floor, walls, windows, doors, roof and storefront sign.
-- Footprint: x -18..18, z 4..28. Floor top: y = 0.6. Wall top: y = 12.6.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local Building = {}

local X0, X1 = -18, 18
local Z0, Z1 = 4, 28
local T = 0.6
local FY = Theme.FLOOR_Y
local TOP = Theme.WALL_TOP
local EXT = Theme.Colors.wall
local C = Theme.Colors
local CONCRETE = Enum.Material.Concrete

local function xWall(parent, name, xMin, xMax, yMin, yMax, zCenter, thickness)
	return Kit.box(parent, name, Vector3.new(xMax - xMin, yMax - yMin, thickness or T), Vector3.new((xMin + xMax) / 2, (yMin + yMax) / 2, zCenter), EXT, CONCRETE)
end

local function zWall(parent, name, zMin, zMax, yMin, yMax, xCenter, thickness)
	return Kit.box(parent, name, Vector3.new(thickness or T, yMax - yMin, zMax - zMin), Vector3.new(xCenter, (yMin + yMax) / 2, (zMin + zMax) / 2), EXT, CONCRETE)
end

-- Window in a wall that runs along X. The glass blocks players but can be seen through.
local function windowX(parent, name, xMin, xMax, yMin, yMax, zCenter, depth, mullions)
	local midX, midY = (xMin + xMax) / 2, (yMin + yMax) / 2
	Kit.box(parent, name .. "Glass", Vector3.new(xMax - xMin, yMax - yMin, 0.1), Vector3.new(midX, midY, zCenter), C.glass, Enum.Material.Glass, {
		transparency = 0.55,
		reflectance = 0.06,
	})
	local bar = 0.2
	local opts = { canTouch = false }
	Kit.box(parent, name .. "FrameTop", Vector3.new(xMax - xMin, bar, depth), Vector3.new(midX, yMax - bar / 2, zCenter), C.darkMetal, Enum.Material.Metal, opts)
	Kit.box(parent, name .. "FrameBottom", Vector3.new(xMax - xMin, bar, depth), Vector3.new(midX, yMin + bar / 2, zCenter), C.darkMetal, Enum.Material.Metal, opts)
	Kit.box(parent, name .. "FrameLeft", Vector3.new(bar, yMax - yMin, depth), Vector3.new(xMin + bar / 2, midY, zCenter), C.darkMetal, Enum.Material.Metal, opts)
	Kit.box(parent, name .. "FrameRight", Vector3.new(bar, yMax - yMin, depth), Vector3.new(xMax - bar / 2, midY, zCenter), C.darkMetal, Enum.Material.Metal, opts)
	for i = 1, mullions do
		local x = xMin + (xMax - xMin) * i / (mullions + 1)
		Kit.box(parent, name .. "Mullion" .. i, Vector3.new(0.14, yMax - yMin, depth - 0.06), Vector3.new(x, midY, zCenter), C.darkMetal, Enum.Material.Metal, opts)
	end
end

-- Window in a wall that runs along Z.
local function windowZ(parent, name, zMin, zMax, yMin, yMax, xCenter, depth, mullions)
	local midZ, midY = (zMin + zMax) / 2, (yMin + yMax) / 2
	Kit.box(parent, name .. "Glass", Vector3.new(0.1, yMax - yMin, zMax - zMin), Vector3.new(xCenter, midY, midZ), C.glass, Enum.Material.Glass, {
		transparency = 0.55,
		reflectance = 0.06,
	})
	local bar = 0.2
	local opts = { canTouch = false }
	Kit.box(parent, name .. "FrameTop", Vector3.new(depth, bar, zMax - zMin), Vector3.new(xCenter, yMax - bar / 2, midZ), C.darkMetal, Enum.Material.Metal, opts)
	Kit.box(parent, name .. "FrameBottom", Vector3.new(depth, bar, zMax - zMin), Vector3.new(xCenter, yMin + bar / 2, midZ), C.darkMetal, Enum.Material.Metal, opts)
	Kit.box(parent, name .. "FrameLeft", Vector3.new(depth, yMax - yMin, bar), Vector3.new(xCenter, midY, zMin + bar / 2), C.darkMetal, Enum.Material.Metal, opts)
	Kit.box(parent, name .. "FrameRight", Vector3.new(depth, yMax - yMin, bar), Vector3.new(xCenter, midY, zMax - bar / 2), C.darkMetal, Enum.Material.Metal, opts)
	for i = 1, mullions do
		local z = zMin + (zMax - zMin) * i / (mullions + 1)
		Kit.box(parent, name .. "Mullion" .. i, Vector3.new(depth - 0.06, yMax - yMin, 0.14), Vector3.new(xCenter, midY, z), C.darkMetal, Enum.Material.Metal, opts)
	end
end

-- An open door leaf. It hangs on the hinge and swings to "angleDeg" around Y.
local function openLeaf(parent, name, hinge, width, height, thickness, angleDeg, color, material, withHandle)
	local base = CFrame.new(hinge) * CFrame.Angles(0, math.rad(angleDeg), 0)
	Kit.cfBox(parent, name, Vector3.new(width, height, thickness), base * CFrame.new(width / 2, height / 2, 0), color, material, {
		canCollide = false,
		canTouch = false,
	})
	if withHandle then
		Kit.cfBox(parent, name .. "Handle", Vector3.new(0.14, 1.6, 0.34), base * CFrame.new(width - 0.35, height * 0.48, 0), C.metal, Enum.Material.Metal, {
			canCollide = false,
			canTouch = false,
		})
	end
end

function Building.build(parent: Instance, ctx)
	local folder = Instance.new("Folder")
	folder.Name = "Building"
	folder.Parent = parent

	local zS = Z1 - T / 2 -- 27.7, south wall center
	local zN = Z0 + T / 2 -- 4.3, north wall center
	local xW = X0 + T / 2 -- -17.7, west wall center
	local xE = X1 - T / 2 -- 17.7, east wall center

	-- Floor slab. The top of the slab is y = 0.6.
	Kit.box(folder, "FloorSlab", Vector3.new(X1 - X0, FY, Z1 - Z0), Vector3.new(0, FY / 2, (Z0 + Z1) / 2), C.foundation, CONCRETE)

	-- South wall (storefront): entrance x -4..4 and two big windows.
	xWall(folder, "SouthWallLeft", X0, -15.2, FY, TOP, zS)
	xWall(folder, "SouthWallLeftSill", -15.2, -6.2, FY, 3.2, zS)
	xWall(folder, "SouthWallLeftTop", -15.2, -6.2, 9.2, TOP, zS)
	xWall(folder, "SouthWallMidLeft", -6.2, -4.0, FY, TOP, zS)
	xWall(folder, "SouthWallEntranceTop", -4.0, 4.0, 9.6, TOP, zS)
	xWall(folder, "SouthWallMidRight", 4.0, 6.2, FY, TOP, zS)
	xWall(folder, "SouthWallRightSill", 6.2, 15.2, FY, 3.2, zS)
	xWall(folder, "SouthWallRightTop", 6.2, 15.2, 9.2, TOP, zS)
	xWall(folder, "SouthWallRight", 15.2, X1, FY, TOP, zS)

	windowX(folder, "LeftStorefrontWindow", -15.2, -6.2, 3.2, 9.2, zS, 0.78, 2)
	windowX(folder, "RightStorefrontWindow", 6.2, 15.2, 3.2, 9.2, zS, 0.78, 2)

	-- Entrance frame. The clear opening is 7.3 wide and 8.65 high.
	Kit.box(folder, "EntranceJambLeft", Vector3.new(0.35, 9.0, 0.8), Vector3.new(-3.825, FY + 4.5, zS), C.darkMetal, Enum.Material.Metal)
	Kit.box(folder, "EntranceJambRight", Vector3.new(0.35, 9.0, 0.8), Vector3.new(3.825, FY + 4.5, zS), C.darkMetal, Enum.Material.Metal)
	Kit.box(folder, "EntranceHeader", Vector3.new(8.0, 0.35, 0.8), Vector3.new(0, FY + 9.0 - 0.175, zS), C.darkMetal, Enum.Material.Metal)
	Kit.box(folder, "EntranceThreshold", Vector3.new(7.3, 0.06, 0.6), Vector3.new(0, FY + 0.03, zS + 0.05), C.metal, Enum.Material.DiamondPlate)

	-- Glass double doors, fixed open outward. They do not block the entrance.
	local doorBottom = FY
	local doorHeight = 8.5
	openLeaf(folder, "EntranceDoorLeft", Vector3.new(-3.65, doorBottom, zS + 0.05), 3.6, doorHeight, 0.14, -105, C.glass, Enum.Material.Glass, true)
	openLeaf(folder, "EntranceDoorRight", Vector3.new(3.65, doorBottom, zS + 0.05), 3.6, doorHeight, 0.14, -75, C.glass, Enum.Material.Glass, true)

	-- North wall (back of the building).
	xWall(folder, "NorthWall", X0, X1, FY, TOP, zN)

	-- Closed service door on the outside of the north wall. Decoration only.
	Kit.box(folder, "BackServiceDoor", Vector3.new(4.6, 8.0, 0.16), Vector3.new(-12, FY + 4.0, Z0 - 0.06), C.door, Enum.Material.Metal)
	Kit.box(folder, "BackServiceDoorHandle", Vector3.new(0.16, 0.9, 0.16), Vector3.new(-10.2, FY + 3.6, Z0 - 0.2), C.metal, Enum.Material.Metal)

	-- West wall with a sales floor window: z 15.5..21.5, y 3.6..9.0.
	zWall(folder, "WestWallA", Z0, 15.5, FY, TOP, xW)
	zWall(folder, "WestWallSill", 15.5, 21.5, FY, 3.6, xW)
	zWall(folder, "WestWallTop", 15.5, 21.5, 9.0, TOP, xW)
	zWall(folder, "WestWallB", 21.5, Z1, FY, TOP, xW)
	windowZ(folder, "WestWindow", 15.5, 21.5, 3.6, 9.0, xW, 0.78, 1)

	-- East wall with a security office window: z 5.8..9.4, y 3.8..8.4.
	zWall(folder, "EastWallA", Z0, 5.8, FY, TOP, xE)
	zWall(folder, "EastWallSill", 5.8, 9.4, FY, 3.8, xE)
	zWall(folder, "EastWallTop", 5.8, 9.4, 8.4, TOP, xE)
	zWall(folder, "EastWallB", 9.4, Z1, FY, TOP, xE)
	windowZ(folder, "OfficeOuterWindow", 5.8, 9.4, 3.8, 8.4, xE, 0.78, 1)

	-- Back partition at z = 10.75, thickness 0.5, between sales floor and back rooms.
	local zP = 10.75
	local PT = 0.5
	local doorTop = FY + 8 -- 8.6

	-- Storage part of the partition: solid, then storage door x -7..-2.
	xWall(folder, "PartitionWest", -17.4, -7.0, FY, TOP, zP, PT)
	xWall(folder, "StorageDoorHeader", -7.0, -2.0, doorTop, TOP, zP, PT)
	xWall(folder, "PartitionMiddle", -2.0, 6.8, FY, TOP, zP, PT)

	-- Security office window in the partition: x 6.8..11.0, y 4.0..8.8.
	xWall(folder, "OfficeWindowSill", 6.8, 11.0, FY, 4.0, zP, PT)
	xWall(folder, "OfficeWindowTop", 6.8, 11.0, 8.8, TOP, zP, PT)
	windowX(folder, "OfficeInnerWindow", 6.8, 11.0, 4.0, 8.8, zP, PT + 0.12, 1)

	-- Office door x 11.8..16.8, then the east end of the partition.
	xWall(folder, "OfficeDoorPillar", 11.0, 11.8, FY, TOP, zP, PT)
	xWall(folder, "OfficeDoorHeader", 11.8, 16.8, doorTop, TOP, zP, PT)
	xWall(folder, "PartitionEast", 16.8, 17.4, FY, TOP, zP, PT)

	-- Divider between the storage room and the security office at x = 6.
	Kit.box(folder, "BackRoomDivider", Vector3.new(PT, TOP - FY, 5.9), Vector3.new(6.0, FY + (TOP - FY) / 2, 7.55), EXT, CONCRETE)

	-- Frames and open door leaves for the storage room.
	Kit.box(folder, "StorageDoorJambLeft", Vector3.new(0.3, 8.0, 0.66), Vector3.new(-6.85, FY + 4.0, zP), C.darkMetal, Enum.Material.Metal)
	Kit.box(folder, "StorageDoorJambRight", Vector3.new(0.3, 8.0, 0.66), Vector3.new(-2.15, FY + 4.0, zP), C.darkMetal, Enum.Material.Metal)
	Kit.box(folder, "StorageDoorTop", Vector3.new(4.7, 0.3, 0.66), Vector3.new(-4.5, doorTop - 0.15, zP), C.darkMetal, Enum.Material.Metal)
	openLeaf(folder, "StorageDoorLeaf", Vector3.new(-6.7, FY, zP - 0.05), 4.4, 7.9, 0.14, 105, C.door, Enum.Material.Wood, true)

	-- Frames and open door leaf for the security office.
	Kit.box(folder, "OfficeDoorJambLeft", Vector3.new(0.3, 8.0, 0.66), Vector3.new(11.95, FY + 4.0, zP), C.darkMetal, Enum.Material.Metal)
	Kit.box(folder, "OfficeDoorJambRight", Vector3.new(0.3, 8.0, 0.66), Vector3.new(16.65, FY + 4.0, zP), C.darkMetal, Enum.Material.Metal)
	Kit.box(folder, "OfficeDoorTop", Vector3.new(4.7, 0.3, 0.66), Vector3.new(14.3, doorTop - 0.15, zP), C.darkMetal, Enum.Material.Metal)
	openLeaf(folder, "OfficeDoorLeaf", Vector3.new(16.7, FY, zP - 0.05), 4.4, 7.9, 0.14, 110, C.door, Enum.Material.Wood, true)

	-- Roof slab, with a small overhang. Top of the roof is y = 13.4.
	Kit.box(folder, "Roof", Vector3.new(37.2, 0.8, 25.2), Vector3.new(0, 13.0, 16), C.roof, CONCRETE)

	-- Interior ceiling layer. Underside is y = 12.3.
	Kit.box(folder, "Ceiling", Vector3.new(34.8, 0.3, 22.8), Vector3.new(0, 12.45, 16), C.interiorCeiling, Enum.Material.SmoothPlastic, { canTouch = false })

	-- Roof equipment: two air conditioners and two vent pipes.
	Kit.box(folder, "ACUnit1", Vector3.new(9, 3.2, 2.6), Vector3.new(-9, 15.0, 11), C.metal, Enum.Material.Metal)
	Kit.box(folder, "ACUnit2", Vector3.new(8, 2.8, 2.5), Vector3.new(8, 14.8, 20), C.metal, Enum.Material.Metal)
	Kit.cylinder(folder, "RoofVent1", Vector3.new(0, 14.5, 8), 2.2, 0.8, C.darkMetal, Enum.Material.Metal)
	Kit.cylinder(folder, "RoofVent2", Vector3.new(5, 14.4, 12), 2.0, 0.7, C.darkMetal, Enum.Material.Metal)

	-- Exterior sign band above the entrance, with a faded red stripe.
	Kit.box(folder, "SignBand", Vector3.new(20, 1.6, 0.4), Vector3.new(0, 11.6, 28.15), C.signDark, Enum.Material.SmoothPlastic)
	Kit.box(folder, "SignBandStripe", Vector3.new(19.4, 0.3, 0.1), Vector3.new(0, 11.0, 28.37), C.canopyStripe, Enum.Material.SmoothPlastic)

	-- Exterior entrance lamp above the door. It flickers.
	Kit.box(folder, "EntranceLampHousing", Vector3.new(2.2, 0.5, 0.8), Vector3.new(0, 10.5, 28.4), C.darkMetal, Enum.Material.Metal)
	local lampTube = Kit.box(folder, "EntranceLampTube", Vector3.new(1.7, 0.14, 0.5), Vector3.new(0, 10.18, 28.42), C.tubeWarm, Enum.Material.Neon, {
		canCollide = false,
		canTouch = false,
		transparency = 0.05,
		castShadow = false,
	})
	local lampLight = Kit.pointLight(lampTube, 2.2, 22, C.lightWarm, true)
	Kit.registerFlicker(ctx, lampTube, lampLight, "flicker")

	-- Old red "OPEN" neon sign hanging inside the left storefront window.
	local neon = Instance.new("Folder")
	neon.Name = "OpenNeonSign"
	neon.Parent = folder
	Kit.box(neon, "Board", Vector3.new(8.2, 3.2, 0.12), Vector3.new(-10.75, 7.95, 27.33), C.signDark, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })
	Kit.box(neon, "RodLeft", Vector3.new(0.1, 2.75, 0.1), Vector3.new(-13.5, 10.925, 27.33), C.darkMetal, Enum.Material.Metal, { canCollide = false, canTouch = false })
	Kit.box(neon, "RodRight", Vector3.new(0.1, 2.75, 0.1), Vector3.new(-8.0, 10.925, 27.33), C.darkMetal, Enum.Material.Metal, { canCollide = false, canTouch = false })
	Kit.pixelText(neon, "OpenPixel", "OPEN", -14.65, 9.05, 27.21, 0.5, 0.6, 0.12, C.tubeRed, Enum.Material.Neon, 4)

	return folder
end

return Building
