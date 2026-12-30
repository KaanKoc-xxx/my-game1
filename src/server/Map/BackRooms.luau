-- Storage room and security office contents.
-- Storage room interior: x -17.4..5.75, z 4.6..10.5. Door at x -7..-2.
-- Security office interior: x 6.25..17.4, z 4.6..10.5. Door at x 11.8..16.8.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local BackRooms = {}

local FY = Theme.FLOOR_Y
local FLOOR_TOP = FY + 0.04 -- Top of the thin floor overlays in the back rooms.
local C = Theme.Colors
local CARDBOARD = Color3.fromRGB(128, 104, 74)
local CARDBOARD_DARK = Color3.fromRGB(104, 84, 58)

-- Metal shelving unit with cardboard boxes, standing against the north wall.
local function buildStorageShelf(parent, name: string, centerX: number, length: number, rng: Random)
	local model = Instance.new("Folder")
	model.Name = name
	model.Parent = parent

	local centerZ = 5.5
	local height = 6
	local postX = length / 2 - 0.1
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Kit.box(model, "Post", Vector3.new(0.12, height, 0.12), Vector3.new(centerX + sx * postX, FY + height / 2, centerZ + sz * 0.59), C.darkMetal, Enum.Material.Metal)
		end
	end

	local levels = { 0.35, 1.95, 3.55, 5.15 }
	for _, level in levels do
		Kit.box(model, "Board", Vector3.new(length, 0.1, 1.3), Vector3.new(centerX, FY + level - 0.05, centerZ), C.shelfBoard, Enum.Material.Metal)

		local x = centerX - length / 2 + 0.55
		while x < centerX + length / 2 - 0.55 do
			if rng:NextNumber() > 0.2 then
				local w = rng:NextNumber(0.9, 1.5)
				local h = rng:NextNumber(0.8, 1.35)
				local d = rng:NextNumber(0.8, 1.1)
				local color = if rng:NextNumber() < 0.5 then CARDBOARD else CARDBOARD_DARK
				Kit.box(model, "Box", Vector3.new(w, h, d), Vector3.new(x + w / 2, FY + level + h / 2, centerZ + rng:NextNumber(-0.08, 0.08)), color, Enum.Material.SmoothPlastic)
				x += w + rng:NextNumber(0.15, 0.5)
			else
				x += 0.8
			end
		end
	end
end

local function buildStorage(folder: Instance, ctx)
	local storage = Instance.new("Folder")
	storage.Name = "StorageRoom"
	storage.Parent = folder
	local rng = Random.new(8821)

	-- Floor overlay: bare, dirty concrete.
	Kit.box(storage, "StorageFloor", Vector3.new(23.15, 0.04, 5.9), Vector3.new(-5.825, FY + 0.02, 7.55), Color3.fromRGB(104, 104, 98), Enum.Material.Concrete, {
		canCollide = false,
		canTouch = false,
	})

	-- Shelving along the north wall.
	buildStorageShelf(storage, "StorageShelfWest", -12.6, 8.4, rng)
	buildStorageShelf(storage, "StorageShelfEast", -2.2, 9.2, rng)

	-- Stacked boxes in the west corner, clear of the doorway path.
	Kit.box(storage, "BoxStack1Bottom", Vector3.new(2.4, 2.0, 2.2), Vector3.new(-15.9, FLOOR_TOP + 1.0, 8.8), CARDBOARD, Enum.Material.SmoothPlastic)
	Kit.box(storage, "BoxStack1Top", Vector3.new(2.0, 1.6, 1.8), Vector3.new(-16.0, FLOOR_TOP + 2.0 + 0.8, 8.75), CARDBOARD_DARK, Enum.Material.SmoothPlastic)
	Kit.box(storage, "BoxSingle", Vector3.new(1.8, 1.4, 1.6), Vector3.new(-13.0, FLOOR_TOP + 0.7, 9.2), CARDBOARD, Enum.Material.SmoothPlastic)

	-- Wooden pallet with boxes in the east corner, against the office divider.
	Kit.box(storage, "Pallet", Vector3.new(2.8, 0.3, 2.6), Vector3.new(3.9, FLOOR_TOP + 0.15, 8.6), C.counterTop, Enum.Material.Wood)
	Kit.box(storage, "PalletBox1", Vector3.new(1.3, 1.3, 1.2), Vector3.new(3.2, FLOOR_TOP + 0.3 + 0.65, 8.5), CARDBOARD, Enum.Material.SmoothPlastic)
	Kit.box(storage, "PalletBox2", Vector3.new(1.3, 1.1, 1.2), Vector3.new(4.65, FLOOR_TOP + 0.3 + 0.55, 8.7), CARDBOARD_DARK, Enum.Material.SmoothPlastic)

	-- One dying fluorescent tube.
	Kit.fluorescent(ctx, {
		parent = storage,
		name = "StorageLight",
		center = Vector3.new(-5.8, 12.3, 7.55),
		length = 6,
		brightness = 0.95,
		range = 16,
		shadows = true,
		style = "dying",
	})
end

local function buildOffice(folder: Instance, ctx)
	local office = Instance.new("Folder")
	office.Name = "SecurityOffice"
	office.Parent = folder

	-- Floor overlay: old dark carpet.
	Kit.box(office, "OfficeFloor", Vector3.new(11.15, 0.04, 5.9), Vector3.new(11.825, FY + 0.02, 7.55), Color3.fromRGB(58, 62, 60), Enum.Material.Fabric, {
		canCollide = false,
		canTouch = false,
	})

	-- Desk along the north wall. Top surface is y = 3.89.
	local deskTopY = FLOOR_TOP + 3.0 + 0.125 -- 3.765
	local deskTop = deskTopY + 0.125 -- 3.89
	Kit.box(office, "DeskTop", Vector3.new(6.5, 0.25, 2.4), Vector3.new(10.2, deskTopY, 6.0), C.counterTop, Enum.Material.Wood)
	Kit.box(office, "DeskLegLeft", Vector3.new(0.25, 3.0, 2.3), Vector3.new(7.2, FLOOR_TOP + 1.5, 6.0), C.darkMetal, Enum.Material.Metal)
	Kit.box(office, "DeskLegRight", Vector3.new(0.25, 3.0, 2.3), Vector3.new(13.2, FLOOR_TOP + 1.5, 6.0), C.darkMetal, Enum.Material.Metal)

	-- Two old CRT monitors with dim glowing screens.
	local monitors = {
		{ x = 8.6, z = 5.7 },
		{ x = 10.9, z = 5.75 },
	}
	local firstScreen = nil
	for index, monitor in monitors do
		Kit.box(office, "Monitor" .. index, Vector3.new(2.1, 1.7, 1.7), Vector3.new(monitor.x, deskTop + 0.85, monitor.z), C.coolerFrame, Enum.Material.SmoothPlastic)
		local screen = Kit.box(office, "MonitorScreen" .. index, Vector3.new(1.55, 1.15, 0.05), Vector3.new(monitor.x, deskTop + 0.85, monitor.z + 0.875), C.lightMonitor, Enum.Material.Neon, {
			transparency = 0.25,
			canCollide = false,
			canTouch = false,
			castShadow = false,
		})
		if not firstScreen then
			firstScreen = screen
		end
		Kit.box(office, "Keyboard" .. index, Vector3.new(1.8, 0.12, 0.5), Vector3.new(monitor.x, deskTop + 0.06, 6.9), C.darkMetal, Enum.Material.SmoothPlastic, {
			canCollide = false,
			canTouch = false,
		})
	end
	-- Dim glow from the monitors.
	Kit.pointLight(firstScreen :: BasePart, 0.6, 7, C.lightMonitor, false)

	-- Desk phone on the right side of the desk.
	Kit.box(office, "DeskPhone", Vector3.new(0.8, 0.35, 0.7), Vector3.new(12.4, deskTop + 0.175, 6.85), C.darkMetal, Enum.Material.SmoothPlastic, {
		canCollide = false,
		canTouch = false,
	})

	-- Office chair in front of the desk.
	local chairX, chairZ = 9.75, 8.7
	Kit.cylinder(office, "ChairBase", Vector3.new(chairX, FLOOR_TOP + 0.8, chairZ), 1.6, 0.5, C.darkMetal, Enum.Material.Metal)
	Kit.cylinder(office, "ChairStem", Vector3.new(chairX, FLOOR_TOP + 1.6, chairZ), 0.4, 0.25, C.darkMetal, Enum.Material.Metal)
	Kit.box(office, "ChairSeat", Vector3.new(2.0, 0.3, 2.0), Vector3.new(chairX, FLOOR_TOP + 1.8 + 0.15, chairZ), Color3.fromRGB(54, 58, 60), Enum.Material.Fabric)
	Kit.box(office, "ChairBack", Vector3.new(2.0, 1.8, 0.25), Vector3.new(chairX, FLOOR_TOP + 2.1 + 0.9, chairZ + 0.85), Color3.fromRGB(54, 58, 60), Enum.Material.Fabric)

	-- Filing cabinet in the south-west corner, against the divider and the partition.
	Kit.box(office, "FilingCabinet", Vector3.new(1.8, 5.2, 2.6), Vector3.new(7.15, FLOOR_TOP + 2.6, 9.2), Color3.fromRGB(88, 94, 92), Enum.Material.Metal)
	for drawer = 0, 2 do
		local y = FLOOR_TOP + 0.9 + drawer * 1.45
		Kit.box(office, "CabinetHandle", Vector3.new(0.1, 0.16, 0.8), Vector3.new(8.09, y + 0.5, 9.2), C.darkMetal, Enum.Material.Metal, {
			canCollide = false,
			canTouch = false,
		})
	end

	-- Old notice board on the north wall above the desk.
	Kit.box(office, "NoticeBoard", Vector3.new(3.2, 2.0, 0.06), Vector3.new(11.8, 9.4, 4.63), Color3.fromRGB(96, 88, 68), Enum.Material.SmoothPlastic, {
		canCollide = false,
		canTouch = false,
	})

	-- Steady, weak fluorescent light.
	Kit.fluorescent(ctx, {
		parent = office,
		name = "OfficeLight",
		center = Vector3.new(11.8, 12.3, 7.55),
		length = 5,
		brightness = 0.95,
		range = 15,
		shadows = true,
		style = "steady",
	})
end

function BackRooms.build(parent: Instance, ctx)
	local folder = Instance.new("Folder")
	folder.Name = "BackRooms"
	folder.Parent = parent
	buildStorage(folder, ctx)
	buildOffice(folder, ctx)
end

return BackRooms
