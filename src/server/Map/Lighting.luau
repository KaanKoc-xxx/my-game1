-- Night atmosphere and the old fluorescent light flicker.

local LightingService = game:GetService("Lighting")

local Lighting = {}

function Lighting.applyNight()
	LightingService.ClockTime = 0
	LightingService.Brightness = 1.1
	LightingService.Ambient = Color3.fromRGB(38, 42, 56)
	LightingService.OutdoorAmbient = Color3.fromRGB(48, 56, 78)
	LightingService.FogColor = Color3.fromRGB(10, 13, 20)
	LightingService.FogStart = 24
	LightingService.FogEnd = 150

	local atmosphere = LightingService:FindFirstChildOfClass("Atmosphere")
	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Parent = LightingService
	end
	atmosphere.Density = 0.3
	atmosphere.Offset = 0.1
	atmosphere.Color = Color3.fromRGB(20, 24, 34)
	atmosphere.Decay = Color3.fromRGB(8, 10, 16)
	atmosphere.Glare = 0
	atmosphere.Haze = 2.4
end

-- Timing and probability for each flicker style.
-- "flicker" tubes mostly stay on with short dropouts. "dying" tubes mostly stay off with short bursts.
local FLICKER_STYLES = {
	flicker = {
		restDim = false,
		chance = 0.5,
		minGap = 1.5,
		maxGap = 6.5,
		minDuration = 0.04,
		maxDuration = 0.18,
	},
	dying = {
		restDim = true,
		chance = 0.65,
		minGap = 0.4,
		maxGap = 2.4,
		minDuration = 0.06,
		maxDuration = 0.3,
	},
}

local function setDim(entry: any, dim: boolean)
	entry.light.Brightness = if dim then entry.baseBrightness * 0.08 else entry.baseBrightness
	entry.tube.Transparency = if dim then math.clamp(entry.baseTransparency + 0.65, 0, 1) else entry.baseTransparency
end

-- Makes old tubes drop out and, for dying tubes, flash back on now and then.
function Lighting.startFlicker(entries: { any })
	local now = os.clock()
	for _, entry in entries do
		local config = FLICKER_STYLES[entry.style] or FLICKER_STYLES.flicker
		entry.config = config
		setDim(entry, config.restDim)
		entry.nextEvent = now + entry.random:NextNumber(config.minGap, config.maxGap)
	end

	task.spawn(function()
		while true do
			now = os.clock()
			for _, entry in entries do
				local config = entry.config
				if now < entry.overrideUntil then
					continue
				end

				if entry.overrideActive then
					entry.overrideActive = false
					setDim(entry, config.restDim)
				end

				if now >= entry.nextEvent then
					if entry.random:NextNumber() < config.chance then
						entry.overrideActive = true
						entry.overrideUntil = now + entry.random:NextNumber(config.minDuration, config.maxDuration)
						setDim(entry, not config.restDim)
					end
					entry.nextEvent = now + entry.random:NextNumber(config.minGap, config.maxGap)
				end
			end
			task.wait(0.05)
		end
	end)
end

return Lighting
