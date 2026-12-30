-- Shared colors and sizes for THE LAST SHIFT map.

local Theme = {}

Theme.FLOOR_Y = 0.6 -- Top of the building floor slab.
Theme.WALL_TOP = 12.6 -- Top of every wall.

Theme.Colors = {
	-- Building
	wall = Color3.fromRGB(150, 144, 128),
	foundation = Color3.fromRGB(92, 90, 84),
	interiorCeiling = Color3.fromRGB(138, 136, 124),
	roof = Color3.fromRGB(62, 64, 66),
	trim = Color3.fromRGB(58, 76, 70),
	darkMetal = Color3.fromRGB(48, 52, 54),
	metal = Color3.fromRGB(104, 108, 110),
	glass = Color3.fromRGB(120, 160, 160),
	door = Color3.fromRGB(88, 92, 84),

	-- Ground
	grass = Color3.fromRGB(34, 46, 34),
	asphalt = Color3.fromRGB(54, 56, 62),
	road = Color3.fromRGB(44, 46, 52),
	concrete = Color3.fromRGB(112, 110, 102),
	stain = Color3.fromRGB(18, 18, 20),
	lineWhite = Color3.fromRGB(150, 150, 142),
	lineYellow = Color3.fromRGB(176, 156, 66),

	-- Store
	tileLight = Color3.fromRGB(180, 174, 154),
	tileDark = Color3.fromRGB(104, 120, 104),
	shelfMetal = Color3.fromRGB(96, 100, 100),
	shelfBoard = Color3.fromRGB(124, 126, 122),
	counterBody = Color3.fromRGB(62, 86, 82),
	counterTop = Color3.fromRGB(148, 143, 128),
	cardboard = Color3.fromRGB(128, 104, 74),
	cardboardDark = Color3.fromRGB(104, 84, 58),
	coolerFrame = Color3.fromRGB(46, 50, 52),

	-- Forecourt
	canopy = Color3.fromRGB(166, 162, 148),
	canopyStripe = Color3.fromRGB(140, 44, 40),
	pumpBody = Color3.fromRGB(162, 158, 142),
	pumpLightBox = Color3.fromRGB(188, 182, 160),
	pumpScreen = Color3.fromRGB(12, 16, 16),
	iceBox = Color3.fromRGB(170, 176, 178),
	iceLid = Color3.fromRGB(54, 92, 132),
	dumpster = Color3.fromRGB(48, 68, 54),
	cone = Color3.fromRGB(190, 92, 34),
	coneWhite = Color3.fromRGB(180, 176, 168),
	signFace = Color3.fromRGB(186, 180, 160),
	signDark = Color3.fromRGB(46, 50, 52),

	-- Trees
	leaf = Color3.fromRGB(24, 40, 28),

	-- Light fixtures
	fixtureHousing = Color3.fromRGB(120, 122, 116),
	tubeCool = Color3.fromRGB(204, 224, 212),
	tubeWarm = Color3.fromRGB(255, 214, 150),
	tubeRed = Color3.fromRGB(255, 66, 62),
	tubeDead = Color3.fromRGB(60, 64, 62),
	lightCool = Color3.fromRGB(196, 218, 206),
	lightWarm = Color3.fromRGB(255, 214, 150),
	lightCanopy = Color3.fromRGB(190, 212, 224),
	lightMonitor = Color3.fromRGB(110, 200, 180),
	lightCooler = Color3.fromRGB(160, 210, 204),
}

return Theme
