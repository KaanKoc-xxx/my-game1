-- Central color and light-intensity palette for the night map.

local Theme = {}

Theme.Colors = {
	-- Ground and outside
	grass = Color3.fromRGB(17, 26, 17),
	asphalt = Color3.fromRGB(34, 36, 40),
	road = Color3.fromRGB(28, 30, 34),
	concrete = Color3.fromRGB(104, 104, 98),
	concreteDark = Color3.fromRGB(72, 73, 70),
	lineWhite = Color3.fromRGB(196, 196, 180),
	lineYellow = Color3.fromRGB(170, 142, 50),
	stain = Color3.fromRGB(8, 8, 9),
	forestFloor = Color3.fromRGB(14, 20, 14),

	-- Building shell
	wallOuter = Color3.fromRGB(112, 108, 98),
	wallInner = Color3.fromRGB(132, 130, 118),
	wallStripe = Color3.fromRGB(150, 56, 40),
	roof = Color3.fromRGB(44, 45, 48),
	trim = Color3.fromRGB(58, 76, 70),
	darkMetal = Color3.fromRGB(40, 42, 46),
	metal = Color3.fromRGB(92, 96, 100),
	metalLight = Color3.fromRGB(140, 144, 146),
	rustMetal = Color3.fromRGB(86, 58, 38),
	glass = Color3.fromRGB(150, 190, 200),
	glassDark = Color3.fromRGB(40, 52, 58),
	rubber = Color3.fromRGB(18, 18, 20),

	-- Store interior
	floorStore = Color3.fromRGB(120, 116, 104),
	floorTile = Color3.fromRGB(104, 102, 92),
	floorBack = Color3.fromRGB(84, 86, 86),
	floorOffice = Color3.fromRGB(70, 66, 58),
	ceiling = Color3.fromRGB(88, 90, 88),
	shelf = Color3.fromRGB(66, 68, 72),
	shelfBack = Color3.fromRGB(48, 50, 54),
	counter = Color3.fromRGB(92, 74, 54),
	counterTop = Color3.fromRGB(140, 134, 118),
	productA = Color3.fromRGB(150, 60, 48),
	productB = Color3.fromRGB(52, 96, 112),
	productC = Color3.fromRGB(180, 150, 70),
	productD = Color3.fromRGB(70, 110, 70),
	productE = Color3.fromRGB(160, 160, 152),
	productF = Color3.fromRGB(110, 70, 120),
	paper = Color3.fromRGB(200, 196, 180),
	paperDark = Color3.fromRGB(150, 146, 132),
	cardboard = Color3.fromRGB(132, 104, 70),
	wood = Color3.fromRGB(96, 70, 46),
	woodDark = Color3.fromRGB(64, 46, 30),
	screen = Color3.fromRGB(30, 42, 46),
	screenOn = Color3.fromRGB(90, 160, 150),

	-- Machines, lights and signs
	tubeOn = Color3.fromRGB(244, 248, 232),
	tubeOff = Color3.fromRGB(70, 74, 72),
	lamp = Color3.fromRGB(255, 196, 120),
	lampRed = Color3.fromRGB(220, 50, 40),
	pumpBody = Color3.fromRGB(150, 44, 36),
	pumpPanel = Color3.fromRGB(206, 202, 190),
	pumpScreen = Color3.fromRGB(40, 60, 60),
	iceBox = Color3.fromRGB(150, 170, 178),
	iceBlue = Color3.fromRGB(90, 150, 200),
	vending = Color3.fromRGB(40, 70, 120),
	vendingGlow = Color3.fromRGB(120, 190, 255),
	posterA = Color3.fromRGB(168, 128, 62),
	posterB = Color3.fromRGB(92, 42, 42),
	posterC = Color3.fromRGB(56, 86, 104),

	-- Trees
	leaf = Color3.fromRGB(24, 40, 28),
	leafDark = Color3.fromRGB(16, 28, 20),
}

-- Light colors used by PointLights.
Theme.Lights = {
	fluorescent = Color3.fromRGB(226, 240, 216),
	warm = Color3.fromRGB(255, 190, 120),
	cool = Color3.fromRGB(170, 200, 220),
	red = Color3.fromRGB(255, 70, 50),
	harsh = Color3.fromRGB(236, 244, 255),
	sodium = Color3.fromRGB(255, 160, 80),
	green = Color3.fromRGB(120, 220, 150),
}

return Theme
