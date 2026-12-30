-- Places the StoreProps model (from ReplicatedStorage.Assets) into the map.
-- StoreProps comes from the Sketchfab asset pack "[FREE] Store Props [Asset pack]" by SimplePolygon.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)

local Props = {}

local FY = Theme.FLOOR_Y -- Top of the building floor slab. Everything in the rooms stands on it.
local C = Theme.Colors

local STORAGE_WALL_Z = 4.6 -- Inner face of the storage room's north wall.
local COUNTER_TOP = FY + 3.6 -- 4.2
local DESK_TOP = FY + 3.29 -- 3.89

local PLASTIC_DARK = Color3.fromRGB(46, 50, 52)
local PLASTIC_MID = Color3.fromRGB(74, 78, 80)
local BOTTLE_WHITE = Color3.fromRGB(196, 192, 178)
local BOTTLE_GREEN = Color3.fromRGB(70, 112, 74)
local BOTTLE_RED = Color3.fromRGB(150, 56, 46)
local BOTTLE_BLUE = Color3.fromRGB(70, 120, 170)

local function subfolder(parent: Instance, name: string): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

-- Clones one mesh from the model. The bottom of the clone sits at y = bottom.
-- yaw is in degrees around the up axis. The model's fronts face -X, so yaw 90 turns a front to +Z.
local function place(
	parent: Instance,
	template: BasePart,
	name: string,
	scale: number,
	x: number,
	bottom: number,
	z: number,
	yaw: number,
	color: Color3,
	material: Enum.Material,
	collide: boolean?
): MeshPart
	local part = template:Clone() :: MeshPart
	part.Name = name
	part.Anchored = true
	part.Size = template.Size * scale
	part.Color = color
	part.Material = material
	part.CanCollide = collide ~= false
	part.CanTouch = part.CanCollide
	part.CastShadow = true
	if part.CanCollide then
		-- A box shape keeps walking and collision around the big racks simple and fast.
		pcall(function()
			part.CollisionFidelity = Enum.CollisionFidelity.Box
		end)
	end
	part.CFrame = CFrame.new(x, bottom + part.Size.Y / 2, z) * CFrame.Angles(0, math.rad(yaw), 0)
	part.Parent = parent
	return part
end

local function logWarn(message: string)
	if warn then
		warn(message)
	else
		print(message)
	end
end

local function pathOf(item: Instance): string
	local ok, path = pcall(function()
		return item:GetFullName()
	end)
	return if ok then path else item.Name
end

-- The pack model normally sits at ReplicatedStorage.Assets.StoreProps.
-- It can also sit nested deeper or elsewhere in the place, so look for one of its mesh parts.
local function findModel(): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local model = assets and assets:FindFirstChild("StoreProps")
	if model and model:FindFirstChild("Cube.058", true) then
		return model
	end
	for _, root in { ReplicatedStorage, Workspace } do
		for _, item in root:GetDescendants() do
			if item ~= model and item:FindFirstChild("Cube.058", true) then
				return item
			end
		end
	end
	return nil
end

function Props.build(parent: Instance)
	local model = findModel()
	if not model then
		logWarn("[Props] StoreProps model not found. Check that ReplicatedStorage.Assets.StoreProps exists (assets/models/StoreProps.rbxm).")
		return
	end

	local store = parent:FindFirstChild("Store")
	local backRooms = parent:FindFirstChild("BackRooms")
	local storage = backRooms and backRooms:FindFirstChild("StorageRoom")
	local office = backRooms and backRooms:FindFirstChild("SecurityOffice")
	local counter = store and store:FindFirstChild("CashierCounter")
	if not (store and storage and office and counter) then
		logWarn("[Props] Map folders are missing. StoreProps parts were not placed.")
		return
	end

	local function tpl(name: string): BasePart?
		local item = model:FindFirstChild(name, true)
		if item and item:IsA("BasePart") then
			return item
		end
		return nil
	end

	-- Sales floor: a wall rack and slat shelves along the walls, clear of the doors and windows.
	local sales = subfolder(store, "StoreProps")

	local wallRack = tpl("Cube.058")
	if wallRack then
		place(sales, wallRack, "EastWallRack", 0.32, 16.72, FY, 17.6, 0, C.shelfMetal, Enum.Material.Metal)
		-- Turned 90 degrees so its back stands against the partition wall.
		local depth = wallRack.Size.X * 0.32
		place(sales, wallRack, "NorthWallRack", 0.32, -13.0, FY, 11.0 + depth / 2, 90, C.shelfMetal, Enum.Material.Metal)
	end

	local slatShelf = tpl("Cube.055")
	if slatShelf then
		local depth = slatShelf.Size.X * 0.36
		place(sales, slatShelf, "NorthSlatShelfLeft", 0.36, 2.6, FY, 11.0 + depth / 2, 90, C.shelfMetal, Enum.Material.Metal)
		place(sales, slatShelf, "NorthSlatShelfRight", 0.36, 5.2, FY, 11.0 + depth / 2, 90, C.shelfMetal, Enum.Material.Metal)
	end

	local slatShelfLong = tpl("Cube.059")
	if slatShelfLong then
		place(sales, slatShelfLong, "EastSlatShelf", 0.36, 17.4 - slatShelfLong.Size.X * 0.36 / 2, FY, 22.3, 0, C.shelfMetal, Enum.Material.Metal)
	end

	-- Cash register and small products on the counter top.
	local counterProps = subfolder(counter, "StoreProps")

	local register = tpl("Cube.065")
	if register then
		place(counterProps, register, "CashRegister", 0.32, 13.2, COUNTER_TOP, 23.35, 90, PLASTIC_DARK, Enum.Material.SmoothPlastic)
	end

	local bottles = {
		{ from = "Cylinder.072", name = "BottleTall", x = 10.86, color = BOTTLE_WHITE },
		{ from = "Cylinder.075", name = "BottleGreen", x = 11.22, color = BOTTLE_GREEN },
		{ from = "Cylinder.074", name = "BottleRed", x = 11.55, color = BOTTLE_RED },
		{ from = "Cylinder.073", name = "CanBlue", x = 11.88, color = BOTTLE_BLUE },
		{ from = "Cylinder.076", name = "CanWhite", x = 12.18, color = BOTTLE_WHITE },
	}
	for _, spec in bottles do
		local template = tpl(spec.from)
		if template then
			place(counterProps, template, spec.name, 0.35, spec.x, COUNTER_TOP, 23.75, 0, spec.color, Enum.Material.SmoothPlastic, false)
		end
	end

	-- Storage room: tall metal racks along the north wall and a few cardboard boxes on the floor.
	local storageProps = subfolder(storage, "StoreProps")

	local corner = tpl("Cube.084")
	if corner then
		-- Back against the west wall, in the corner left of the storage door.
		place(storageProps, corner, "CornerShelf", 0.32, -15.55, FY, 8.65, 180, C.shelfMetal, Enum.Material.Metal)
	end

	local function wallRackTpl(from: string, name: string, scale: number, x: number)
		local template = tpl(from)
		if template then
			-- Turned 90 degrees so the back stands against the north wall and the shelves face the room.
			local depth = template.Size.X * scale
			place(storageProps, template, name, scale, x, FY, STORAGE_WALL_Z + depth / 2, 90, C.shelfMetal, Enum.Material.Metal)
		end
	end
	wallRackTpl("Cube.090", "RackWest", 0.30, -14.3)
	wallRackTpl("Cube.088", "RackMid", 0.30, -9.45)
	wallRackTpl("Cube.098", "RackEast", 0.30, -0.9)
	wallRackTpl("Cube.050", "RackCorner", 0.30, 3.65)

	local boxScale = 0.45
	local closedTall = tpl("Cube.121")
	local stackTop = FY
	if closedTall then
		place(storageProps, closedTall, "BoxClosedTall", boxScale, -1.6, FY, 8.8, 0, C.cardboard, Enum.Material.SmoothPlastic)
		stackTop = FY + closedTall.Size.Y * boxScale
	end
	local closedLow = tpl("Cube.120")
	if closedLow then
		place(storageProps, closedLow, "BoxClosedLow", boxScale, -1.6, stackTop, 8.8, 0, C.cardboardDark, Enum.Material.SmoothPlastic)
	end
	local openBox = tpl("Cube.122")
	if openBox then
		place(storageProps, openBox, "BoxOpen", boxScale, -10.6, FY, 8.4, 0, C.cardboardDark, Enum.Material.SmoothPlastic)
	end
	local labeledBox = tpl("Cube.100")
	if labeledBox then
		place(storageProps, labeledBox, "BoxLabeled", boxScale, 0.9, FY, 8.3, 0, C.cardboard, Enum.Material.SmoothPlastic)
	end

	-- Security office: flat computer and keyboard on the desk. The old CRT monitor stays on the left.
	local officeProps = subfolder(office, "StoreProps")
	local computer = tpl("Cube.064")
	if computer then
		place(officeProps, computer, "OfficeComputer", 0.30, 10.9, DESK_TOP, 5.55, 90, PLASTIC_DARK, Enum.Material.SmoothPlastic)
	end
	local keyboard = tpl("Cube.111")
	if keyboard then
		place(officeProps, keyboard, "OfficeKeyboard", 0.30, 10.9, DESK_TOP, 6.66, 90, PLASTIC_MID, Enum.Material.SmoothPlastic)
	end

	local placed = 0
	for _, folder in { sales, counterProps, storageProps, officeProps } do
		for _, item in folder:GetChildren() do
			if item:IsA("MeshPart") then
				placed += 1
			end
		end
	end
	if placed == 0 then
		logWarn("[Props] StoreProps model found at " .. pathOf(model) .. " but no mesh part was placed.")
	else
		print("[Props] Placed " .. placed .. " StoreProps parts from " .. pathOf(model))
	end
end

return Props
