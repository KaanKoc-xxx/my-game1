-- Convenience store interior: floor tiles, shelves, products, coolers, cashier counter, lights.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local Store = {}

local FY = Theme.FLOOR_Y
local C = Theme.Colors

local PRODUCT_COLORS = {
	Color3.fromRGB(150, 52, 48),
	Color3.fromRGB(168, 132, 58),
	Color3.fromRGB(62, 96, 128),
	Color3.fromRGB(72, 116, 76),
	Color3.fromRGB(156, 98, 52),
	Color3.fromRGB(172, 164, 142),
	Color3.fromRGB(112, 74, 124),
}

local function addStain(parent, position: Vector3, size: Vector2)
	Kit.box(parent, "FloorStain", Vector3.new(size.X, 0.02, size.Y), position, C.stain, Enum.Material.SmoothPlastic, {
		canCollide = false,
		canTouch = false,
		transparency = 0.35,
	})
end

-- Checker floor tiles on the sales floor. They are thin overlays on the floor slab.
local function buildFloorTiles(parent)
	local tiles = Instance.new("Folder")
	tiles.Name = "FloorTiles"
	tiles.Parent = parent

	local xMin, xMax = -17.4, 17.4
	local zMin, zMax = 11.0, 27.4
	local columns, rows = 10, 4
	local tileWidth = (xMax - xMin) / columns
	local tileDepth = (zMax - zMin) / rows

	for col = 0, columns - 1 do
		for row = 0, rows - 1 do
			local color = if (col + row) % 2 == 0 then C.tileLight else C.tileDark
			local center = Vector3.new(xMin + (col + 0.5) * tileWidth, FY + 0.03, zMin + (row + 0.5) * tileDepth)
			Kit.box(tiles, "Tile", Vector3.new(tileWidth, 0.06, tileDepth), center, color, Enum.Material.SmoothPlastic, {
				canCollide = false,
				canTouch = false,
			})
		end
	end
end

-- Gondola shelf with products on both sides.
local function buildGondola(parent, name: string, centerX: number, centerZ: number, length: number, height: number, rng: Random)
	local model = Instance.new("Folder")
	model.Name = name
	model.Parent = parent

	Kit.box(model, "Base", Vector3.new(2.4, 0.5, length), Vector3.new(centerX, FY + 0.25, centerZ), C.shelfMetal, Enum.Material.Metal)
	Kit.box(model, "Spine", Vector3.new(0.25, height, length), Vector3.new(centerX, FY + height / 2, centerZ), C.shelfMetal, Enum.Material.Metal)

	local levels = { 0.95, 2.25, 3.55, 4.85 }
	for _, level in levels do
		for side = -1, 1, 2 do
			local boardX = centerX + side * 0.675
			local boardCenter = Vector3.new(boardX, FY + level - 0.06, centerZ)
			Kit.box(model, "Shelf", Vector3.new(1.05, 0.12, length), boardCenter, C.shelfBoard, Enum.Material.Metal, { canCollide = false, canTouch = false })

			-- Products sit on the top face of the board.
			local top = FY + level
			local z = centerZ - length / 2 + 0.6
			while z < centerZ + length / 2 - 0.6 do
				local itemWidth = rng:NextNumber(0.65, 1.0)
				local itemHeight = rng:NextNumber(0.8, 1.5)
				local itemDepth = rng:NextNumber(0.55, 0.85)
				-- Some slots are empty: the store looks picked over.
				if rng:NextNumber() > 0.3 then
					local x = boardX + rng:NextNumber(-0.12, 0.12)
					local color = PRODUCT_COLORS[rng:NextInteger(1, #PRODUCT_COLORS)]
					Kit.box(model, "Product", Vector3.new(itemWidth, itemHeight, itemDepth), Vector3.new(x, top + itemHeight / 2, z), color, Enum.Material.SmoothPlastic, {
						canCollide = false,
						canTouch = false,
					})
				end
				z += itemWidth + rng:NextNumber(0.15, 0.5)
			end
		end
	end

	-- A small price sign on top of the spine.
	Kit.box(model, "TopSign", Vector3.new(0.15, 0.8, length * 0.5), Vector3.new(centerX, FY + height + 0.4, centerZ), C.counterTop, Enum.Material.SmoothPlastic, {
		canCollide = false,
		canTouch = false,
	})
	-- A few products that fell on the floor next to the shelf.
	for _ = 1, 3 do
		local side = if rng:NextNumber() < 0.5 then -1 else 1
		local x = centerX + side * rng:NextNumber(1.7, 2.2)
		local z = centerZ + rng:NextNumber(-length / 2 + 1, length / 2 - 1)
		local color = PRODUCT_COLORS[rng:NextInteger(1, #PRODUCT_COLORS)]
		Kit.box(model, "FallenProduct", Vector3.new(0.8, 0.55, 0.7), Vector3.new(x, FY + 0.05 + 0.275, z), color, Enum.Material.SmoothPlastic, {
			canCollide = false,
			canTouch = false,
		})
	end
end

-- Row of five glass door drink coolers against the west wall (x -17.4..-16.0).
local function buildCoolers(parent, rng: Random)
	local coolers = Instance.new("Folder")
	coolers.Name = "Coolers"
	coolers.Parent = parent

	local unitWidth = 2.9
	local startZ = 12.5
	local height = 8
	local depth = 1.4
	local centerX = -17.4 + depth / 2 -- -16.7
	local frontX = -17.4 + depth -- -16.0

	-- Frame bars: top and bottom rails run along the whole row.
	Kit.box(coolers, "CoolerTopRail", Vector3.new(depth, 0.3, unitWidth * 5), Vector3.new(centerX, FY + height - 0.15, startZ + unitWidth * 2.5), C.coolerFrame, Enum.Material.Metal)
	Kit.box(coolers, "CoolerBottomRail", Vector3.new(depth, 0.3, unitWidth * 5), Vector3.new(centerX, FY + 0.15, startZ + unitWidth * 2.5), C.coolerFrame, Enum.Material.Metal)
	Kit.box(coolers, "CoolerBack", Vector3.new(0.12, height - 0.6, unitWidth * 5), Vector3.new(-17.34, FY + height / 2, startZ + unitWidth * 2.5), C.coolerFrame, Enum.Material.Metal)

	for unit = 0, 4 do
		local unitCenterZ = startZ + unitWidth * (unit + 0.5)
		local frame = Instance.new("Folder")
		frame.Name = "Cooler" .. unit + 1
		frame.Parent = coolers

		-- Side posts.
		Kit.box(frame, "PostLeft", Vector3.new(depth, height - 0.6, 0.12), Vector3.new(centerX, FY + height / 2, unitCenterZ - unitWidth / 2 + 0.06), C.coolerFrame, Enum.Material.Metal)
		Kit.box(frame, "PostRight", Vector3.new(depth, height - 0.6, 0.12), Vector3.new(centerX, FY + height / 2, unitCenterZ + unitWidth / 2 - 0.06), C.coolerFrame, Enum.Material.Metal)

		-- Light strips inside the cooler.
		Kit.box(frame, "GlowStripLeft", Vector3.new(0.08, height - 1.0, 0.08), Vector3.new(frontX - 0.25, FY + height / 2, unitCenterZ - unitWidth / 2 + 0.2), C.lightCooler, Enum.Material.Neon, {
			canCollide = false,
			canTouch = false,
			transparency = 0.1,
			castShadow = false,
		})
		Kit.box(frame, "GlowStripRight", Vector3.new(0.08, height - 1.0, 0.08), Vector3.new(frontX - 0.25, FY + height / 2, unitCenterZ + unitWidth / 2 - 0.2), C.lightCooler, Enum.Material.Neon, {
			canCollide = false,
			canTouch = false,
			transparency = 0.1,
			castShadow = false,
		})

		-- Shelves and drinks.
		for shelf = 0, 2 do
			local shelfTop = FY + 1.3 + shelf * 1.9
			Kit.box(frame, "Shelf", Vector3.new(depth - 0.35, 0.08, unitWidth - 0.3), Vector3.new(centerX - 0.05, shelfTop, unitCenterZ), C.shelfBoard, Enum.Material.Metal, {
				canCollide = false,
				canTouch = false,
			})
			local z = unitCenterZ - unitWidth / 2 + 0.45
			while z < unitCenterZ + unitWidth / 2 - 0.45 do
				if rng:NextNumber() > 0.25 then
					local color = PRODUCT_COLORS[rng:NextInteger(1, #PRODUCT_COLORS)]
					Kit.box(frame, "Drink", Vector3.new(0.5, 0.85, 0.5), Vector3.new(frontX - 0.65, shelfTop + 0.04 + 0.425, z), color, Enum.Material.SmoothPlastic, {
						canCollide = false,
						canTouch = false,
					})
				end
				z += 0.72
			end
		end

		-- Glass door and handle.
		Kit.box(frame, "DoorGlass", Vector3.new(0.06, height - 0.9, unitWidth - 0.35), Vector3.new(frontX - 0.03, FY + height / 2, unitCenterZ), C.glass, Enum.Material.Glass, {
			transparency = 0.6,
			reflectance = 0.06,
		})
		Kit.box(frame, "DoorHandle", Vector3.new(0.14, 1.8, 0.14), Vector3.new(frontX + 0.05, FY + 3.6, unitCenterZ + unitWidth / 2 - 0.5), C.metal, Enum.Material.Metal, {
			canCollide = false,
			canTouch = false,
		})
	end

	-- One dim light for the whole cooler row.
	local coolerLight = Kit.box(coolers, "CoolerLightSource", Vector3.new(0.1, 0.1, 0.1), Vector3.new(centerX, FY + height - 0.15, startZ + unitWidth * 2.5), C.lightCooler, Enum.Material.SmoothPlastic, {
		transparency = 1,
		canCollide = false,
		canTouch = false,
		castShadow = false,
	})
	Kit.pointLight(coolerLight, 0.9, 14, C.lightCooler, false)
end

-- Cashier counter on the east side of the sales floor, plus register and small rack.
local function buildCounter(parent)
	local counter = Instance.new("Folder")
	counter.Name = "CashierCounter"
	counter.Parent = parent

	-- Counter body: x 6..16, z 22.4..24.4. The staff area behind it is 2.8 studs deep.
	local counterZ = 23.4
	Kit.box(counter, "CounterBody", Vector3.new(10, 3.3, 2.0), Vector3.new(11, FY + 1.65, counterZ), C.counterBody, Enum.Material.SmoothPlastic)
	local topY = FY + 3.6 -- 4.2
	Kit.box(counter, "CounterTop", Vector3.new(10.4, 0.3, 2.4), Vector3.new(11, topY - 0.15, counterZ), C.counterTop, Enum.Material.SmoothPlastic)

	-- Front panel strip on the customer side of the counter.
	Kit.box(counter, "CounterStripe", Vector3.new(10.02, 0.35, 0.06), Vector3.new(11, FY + 1.1, counterZ + 1.03), C.counterTop, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })

	-- Cash register: drawer, base, monitor and keypad, stacked so nothing floats.
	local reg = Instance.new("Folder")
	reg.Name = "Register"
	reg.Parent = counter
	Kit.box(reg, "RegisterBase", Vector3.new(1.9, 0.4, 1.6), Vector3.new(13, topY + 0.2, counterZ), C.darkMetal, Enum.Material.SmoothPlastic)
	Kit.box(reg, "RegisterDrawer", Vector3.new(1.7, 0.7, 1.4), Vector3.new(13, topY + 0.4 + 0.35, counterZ), C.coolerFrame, Enum.Material.SmoothPlastic)
	Kit.box(reg, "RegisterMonitor", Vector3.new(1.7, 1.25, 0.3), Vector3.new(13, topY + 1.1 + 0.625, counterZ + 0.25), C.darkMetal, Enum.Material.SmoothPlastic)
	Kit.box(reg, "RegisterScreen", Vector3.new(1.4, 0.9, 0.06), Vector3.new(13, topY + 1.725, counterZ + 0.43), Color3.fromRGB(110, 150, 140), Enum.Material.Neon, {
		transparency = 0.2,
		canCollide = false,
		canTouch = false,
		castShadow = false,
	})
	Kit.box(reg, "RegisterKeypad", Vector3.new(1.5, 0.12, 0.8), Vector3.new(13, topY + 0.06, counterZ + 0.7), C.darkMetal, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })

	-- Second, smaller terminal on the staff side.
	Kit.box(counter, "SecondTerminalBase", Vector3.new(1.2, 0.3, 1.1), Vector3.new(10.0, topY + 0.15, counterZ + 0.5), C.darkMetal, Enum.Material.SmoothPlastic)
	Kit.box(counter, "SecondTerminalScreen", Vector3.new(1.0, 0.8, 0.2), Vector3.new(10.0, topY + 0.3 + 0.4, counterZ + 0.5), C.coolerFrame, Enum.Material.SmoothPlastic, { canCollide = false, canTouch = false })

	-- Small impulse rack on the customer side of the counter top.
	Kit.box(counter, "ImpulseRack", Vector3.new(2.0, 0.2, 1.0), Vector3.new(8.2, topY + 0.1, counterZ), C.shelfMetal, Enum.Material.Metal, { canCollide = false, canTouch = false })
	local rackColors = { PRODUCT_COLORS[1], PRODUCT_COLORS[2], PRODUCT_COLORS[3], PRODUCT_COLORS[4], PRODUCT_COLORS[5] }
	for i = 1, 5 do
		Kit.box(counter, "RackItem", Vector3.new(0.3, 0.55, 0.6), Vector3.new(7.45 + (i - 1) * 0.37, topY + 0.2 + 0.275, counterZ), rackColors[i], Enum.Material.SmoothPlastic, {
			canCollide = false,
			canTouch = false,
		})
	end
end

-- Low display pallet of soda boxes near the entrance, on the left side.
local function buildSalePallet(parent)
	local pallet = Instance.new("Folder")
	pallet.Name = "SalePallet"
	pallet.Parent = parent
	local baseZ = 25.6
	Kit.box(pallet, "Pallet", Vector3.new(3.2, 0.3, 2.6), Vector3.new(-6.2, FY + 0.15, baseZ), C.counterTop, Enum.Material.Wood)
	local colors = { PRODUCT_COLORS[1], PRODUCT_COLORS[3], PRODUCT_COLORS[5], PRODUCT_COLORS[2] }
	local index = 1
	for layer = 0, 1 do
		for col = 0, 1 do
			for row = 0, 1 do
				local x = -6.2 + (col - 0.5) * 1.45
				local z = baseZ + (row - 0.5) * 1.15
				local y = FY + 0.3 + 0.45 + layer * 0.9
				Kit.box(pallet, "SodaBox", Vector3.new(1.3, 0.9, 1.0), Vector3.new(x, y, z), colors[index], Enum.Material.SmoothPlastic, {
					canCollide = false,
					canTouch = false,
				})
				index = index % #colors + 1
			end
		end
	end
end

-- Low magazine rack against the front wall, left of the entrance.
local function buildMagazineRack(parent)
	local rack = Instance.new("Folder")
	rack.Name = "MagazineRack"
	rack.Parent = parent
	Kit.box(rack, "RackBody", Vector3.new(4.4, 3.2, 0.8), Vector3.new(-11.5, FY + 1.6, 27.0), C.shelfMetal, Enum.Material.Metal)
	for shelf = 0, 2 do
		local y = FY + 0.7 + shelf * 1.0
		Kit.box(rack, "RackShelf", Vector3.new(4.2, 0.1, 0.2), Vector3.new(-11.5, y, 26.5), C.shelfBoard, Enum.Material.Metal, { canCollide = false, canTouch = false })
		for i = 0, 5 do
			local color = PRODUCT_COLORS[(i + shelf * 2) % #PRODUCT_COLORS + 1]
			Kit.box(rack, "Magazine", Vector3.new(0.55, 0.75, 0.08), Vector3.new(-13.3 + i * 0.72, y + 0.425, 26.42), color, Enum.Material.SmoothPlastic, {
				canCollide = false,
				canTouch = false,
			})
		end
	end
end

-- Trash bin in the back right corner behind the counter.
local function buildBin(parent)
	Kit.cylinder(parent, "CounterBin", Vector3.new(16.9, FY + 1.5, 26.8), 3.0, 1.7, C.trim, Enum.Material.Metal)
end

function Store.build(parent: Instance, ctx)
	local folder = Instance.new("Folder")
	folder.Name = "Store"
	folder.Parent = parent

	local rng = Random.new(4107)

	buildFloorTiles(folder)
	buildGondola(folder, "ShelfA", -9.5, 18.5, 9, 5.2, rng)
	buildGondola(folder, "ShelfB", 9.0, 18.0, 8, 5.2, rng)
	buildCoolers(folder, rng)
	buildCounter(folder)
	buildSalePallet(folder)
	buildMagazineRack(folder)
	buildBin(folder)

	-- Dirt and puddles on the tiles. Sales floor tiles end at y = 0.66.
	addStain(folder, Vector3.new(-13.0, 0.675, 23.2), Vector2.new(2.2, 1.4))
	addStain(folder, Vector3.new(0.5, 0.675, 20.5), Vector2.new(1.6, 2.4))
	addStain(folder, Vector3.new(12.5, 0.675, 21.0), Vector2.new(1.8, 1.2))

	-- Ceiling fluorescent lights. Underside of the ceiling is y = 12.3.
	local fixtures = Instance.new("Folder")
	fixtures.Name = "CeilingLights"
	fixtures.Parent = folder

	local ceilingY = 12.3
	-- Steady dim light near the back shelves.
	Kit.fluorescent(ctx, { parent = fixtures, name = "StoreLightBackLeft", center = Vector3.new(-9.5, ceilingY, 14.6), length = 8, brightness = 1.35, range = 20, shadows = true, style = "steady" })
	-- Flickering light, back right.
	Kit.fluorescent(ctx, { parent = fixtures, name = "StoreLightBackRight", center = Vector3.new(9.5, ceilingY, 14.6), length = 8, brightness = 1.3, range = 20, shadows = false, style = "flicker" })
	-- Dying light in the middle left.
	Kit.fluorescent(ctx, { parent = fixtures, name = "StoreLightMidLeft", center = Vector3.new(-9.5, ceilingY, 19.5), length = 8, brightness = 1.3, range = 20, shadows = false, style = "dying" })
	-- Steady light in the middle right.
	Kit.fluorescent(ctx, { parent = fixtures, name = "StoreLightMidRight", center = Vector3.new(9.5, ceilingY, 19.5), length = 8, brightness = 1.25, range = 20, shadows = true, style = "steady" })
	-- Flickering light over the left front.
	Kit.fluorescent(ctx, { parent = fixtures, name = "StoreLightFrontLeft", center = Vector3.new(-9.5, ceilingY, 24.4), length = 8, brightness = 1.25, range = 19, shadows = false, style = "flicker" })
	-- Steady light over the cashier counter.
	Kit.fluorescent(ctx, { parent = fixtures, name = "StoreLightCounter", center = Vector3.new(10.0, ceilingY, 24.4), length = 8, brightness = 1.3, range = 20, shadows = true, style = "steady" })
end

return Store
