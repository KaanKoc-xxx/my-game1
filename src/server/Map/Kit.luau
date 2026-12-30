-- Small helpers that create anchored parts and light fixtures.

local Theme = require(script.Parent.Theme)

local Kit = {}

type PartOptions = {
	transparency: number?,
	reflectance: number?,
	canCollide: boolean?,
	canTouch: boolean?,
	castShadow: boolean?,
}

type FixtureOptions = {
	parent: Instance,
	name: string,
	center: Vector3, -- Mounting point: under the ceiling or canopy.
	length: number?,
	width: number?,
	style: string?, -- "steady", "flicker", "dying" or "off".
	brightness: number?,
	range: number?,
	lightColor: Color3?,
	tubeColor: Color3?,
	shadows: boolean?,
}

local function decorate(part: Part, options: PartOptions?)
	if not options then
		return part
	end
	if options.transparency ~= nil then
		part.Transparency = options.transparency
	end
	if options.reflectance ~= nil then
		part.Reflectance = options.reflectance
	end
	if options.canCollide ~= nil then
		part.CanCollide = options.canCollide
	end
	if options.canTouch ~= nil then
		part.CanTouch = options.canTouch
	end
	if options.castShadow ~= nil then
		part.CastShadow = options.castShadow
	end
	return part
end

-- Axis-aligned box. "center" is the middle of the part.
function Kit.box(
	parent: Instance?,
	name: string,
	size: Vector3,
	center: Vector3,
	color: Color3,
	material: Enum.Material?,
	options: PartOptions?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = CFrame.new(center)
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	decorate(part, options)
	part.Parent = parent
	return part
end

-- Rotated box.
function Kit.cfBox(
	parent: Instance?,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?,
	options: PartOptions?
): Part
	local part = Kit.box(parent, name, size, Vector3.new(0, 0, 0), color, material, options)
	part.CFrame = cframe
	return part
end

-- Upright cylinder. "center" is the middle of the part.
function Kit.cylinder(
	parent: Instance?,
	name: string,
	center: Vector3,
	height: number,
	diameter: number,
	color: Color3,
	material: Enum.Material?,
	options: PartOptions?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(height, diameter, diameter)
	part.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90))
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	decorate(part, options)
	part.Parent = parent
	return part
end

-- Sphere.
function Kit.ball(
	parent: Instance?,
	name: string,
	center: Vector3,
	diameter: number,
	color: Color3,
	material: Enum.Material?,
	options: PartOptions?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(diameter, diameter, diameter)
	part.CFrame = CFrame.new(center)
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	decorate(part, options)
	part.Parent = parent
	return part
end

function Kit.pointLight(parent: Instance, brightness: number, range: number, color: Color3, shadows: boolean): PointLight
	local light = Instance.new("PointLight")
	light.Brightness = brightness
	light.Range = range
	light.Color = color
	light.Shadows = shadows
	light.Parent = parent
	return light
end

-- Adds a light fixture to the flicker list of the map context.
-- Lighting.luau owns the timing and probability values for each style.
function Kit.registerFlicker(
	ctx: { flickers: { any }, flickerSeed: number },
	tube: BasePart,
	light: PointLight,
	style: string
)
	ctx.flickerSeed += 1
	table.insert(ctx.flickers, {
		tube = tube,
		light = light,
		baseBrightness = light.Brightness,
		baseTransparency = tube.Transparency,
		style = style,
		random = Random.new(ctx.flickerSeed * 7919 + 13),
		overrideActive = false,
		overrideUntil = 0,
		nextEvent = 0,
	})
end

-- Ceiling fluorescent fixture: metal housing, diffuser tube and a point light.
function Kit.fluorescent(ctx: { flickers: { any }, flickerSeed: number }, options: FixtureOptions)
	local length = options.length or 6
	local width = options.width or 1
	local style = options.style or "steady"
	local lit = style ~= "off"

	Kit.box(
		options.parent,
		options.name .. "Housing",
		Vector3.new(length, 0.18, width),
		options.center + Vector3.new(0, -0.09, 0),
		Theme.Colors.fixtureHousing,
		Enum.Material.Metal,
		{ canCollide = false, canTouch = false }
	)

	local tube = Kit.box(
		options.parent,
		options.name .. "Tube",
		Vector3.new(length - 0.5, 0.12, width * 0.58),
		options.center + Vector3.new(0, -0.21, 0),
		if lit then (options.tubeColor or Theme.Colors.tubeCool) else Theme.Colors.tubeDead,
		Enum.Material.Neon,
		{
			canCollide = false,
			canTouch = false,
			transparency = if lit then 0.05 else 0.4,
			castShadow = false,
		}
	)

	if not lit then
		return nil
	end

	local light = Kit.pointLight(
		tube,
		options.brightness or 1.2,
		options.range or 18,
		options.lightColor or Theme.Colors.lightCool,
		if options.shadows == nil then true else options.shadows
	)

	if style == "flicker" or style == "dying" then
		Kit.registerFlicker(ctx, tube, light, style)
	end

	return light
end

-- Blocky 3x5 pixel letters, built from small parts on a plane that faces +Z.
-- "leftX" and "topY" are the top-left corner of the text.
local PIXEL_FONT = {
	O = { "111", "101", "101", "101", "111" },
	P = { "111", "101", "111", "100", "100" },
	E = { "111", "100", "111", "100", "111" },
	N = { "101", "111", "111", "111", "101" },
	G = { "111", "100", "101", "101", "111" },
	A = { "010", "101", "111", "101", "101" },
	S = { "111", "100", "111", "001", "111" },
}

function Kit.pixelText(
	parent: Instance,
	name: string,
	text: string,
	leftX: number,
	topY: number,
	z: number,
	cell: number,
	gap: number,
	depth: number,
	color: Color3,
	material: Enum.Material?,
	dimLetter: number?
)
	local cursorX = leftX
	for index = 1, #text do
		local letter = PIXEL_FONT[string.sub(text, index, index)]
		if letter then
			for row = 1, 5 do
				local bits = letter[row]
				for col = 1, 3 do
					if string.sub(bits, col, col) == "1" then
						local center = Vector3.new(cursorX + (col - 0.5) * cell, topY - (row - 0.5) * cell, z)
						Kit.box(parent, name, Vector3.new(cell * 0.86, cell * 0.86, depth), center, color, material, {
							canCollide = false,
							canTouch = false,
							castShadow = false,
							transparency = if dimLetter == index then 0.5 else 0,
						})
					end
				end
			end
			cursorX += 3 * cell + gap
		end
	end
end

return Kit
