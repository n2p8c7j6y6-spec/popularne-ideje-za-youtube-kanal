--!strict
-- Builds the whole map from code: start line, six pens and six islands in one lane.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Balance)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

export type Plot = {
	index: number,
	center: Vector3,
	pad: BasePart, -- training pad
	sign: TextLabel,
	folder: Folder, -- giants on display
	owner: Player?,
}

local World = {}
World.plots = {} :: { Plot }
World.boosts = {} :: { BasePart }
World.giants = Instance.new("Folder")

local root = Instance.new("Folder")
root.Name = "Map"

local function block(name: string, size: Vector3, position: Vector3, color: string, material: Enum.Material?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = Color3.fromHex(color)
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.Parent = root
	return part
end

local function decor(part: BasePart): BasePart
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	return part
end

local function sign(parent: BasePart, face: Enum.NormalId, text: string): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Text = text
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 4
	stroke.Color = Color3.fromHex("#121212")
	stroke.Parent = label
	label.Parent = gui
	gui.Parent = parent
	return label
end

function World.zoneStart(zone: number): number
	return Balance.LANE_START + (zone - 1) * Balance.ZONE_LENGTH
end

-- Invisible, so nobody falls off by accident
local function wall(size: Vector3, position: Vector3)
	local part = block("Wall", size, position, "#ffffff")
	part.Transparency = 1
	part.CanQuery = false
	part.CanTouch = false
end

local function buildHub()
	local width = Balance.MAX_PLAYERS * (Balance.PLOT_SIZE + Balance.PLOT_GAP) + 20
	local back = Balance.PLOT_Z - Balance.PLOT_SIZE / 2 - 10
	local depth = Balance.LANE_START - back
	block("Hub", Vector3.new(width, 4, depth), Vector3.new(0, -2, (Balance.LANE_START + back) / 2), "#7be05a")
	block(
		"HubRock",
		Vector3.new(width - 16, 14, depth - 16),
		Vector3.new(0, -11, (Balance.LANE_START + back) / 2),
		"#8a6a4f"
	)
	local line = block(
		"StartLine",
		Vector3.new(Balance.LANE_WIDTH, 0.2, 6),
		Vector3.new(0, 0.1, Balance.LANE_START - 3),
		"#ffc53d",
		Enum.Material.Neon
	)
	decor(line)

	local middle = (Balance.LANE_START + back) / 2
	local shoulder = (width - Balance.LANE_WIDTH) / 2
	for _, side in { -1, 1 } do
		wall(Vector3.new(2, 60, depth), Vector3.new(side * width / 2, 30, middle))
		wall(
			Vector3.new(shoulder, 60, 2),
			Vector3.new(side * (Balance.LANE_WIDTH + shoulder) / 2, 30, Balance.LANE_START)
		)
	end
	wall(Vector3.new(width, 60, 2), Vector3.new(0, 30, back))

	local spawnPart = Instance.new("SpawnLocation")
	spawnPart.Size = Vector3.new(14, 1, 10)
	spawnPart.CFrame = CFrame.new(0, 0.5, 8) * CFrame.Angles(0, math.pi, 0) -- face the lane
	spawnPart.Anchored = true
	spawnPart.Neutral = true
	spawnPart.Duration = 0
	spawnPart.Color = Color3.fromHex("#ffffff")
	spawnPart.TopSurface = Enum.SurfaceType.Smooth
	spawnPart.Parent = root

	-- A light path leads the eye from the pens to the lane
	decor(block("Path", Vector3.new(26, 0.1, 80), Vector3.new(0, 0.05, 0), "#f3e2b0"))
	decor(block("PathCross", Vector3.new(width - 20, 0.1, 10), Vector3.new(0, 0.06, -30), "#f3e2b0"))
	for _, side in { -1, 1 } do
		for step = 0, 1 do -- only in the corners, never on the way home
			local at = Vector3.new(side * (width / 2 - 8 - step * 14), 0, 32 - step * 4)
			block("Trunk", Vector3.new(3, 12, 3), at + Vector3.new(0, 6, 0), "#7a5638")
			decor(
				block(
					"Crown",
					Vector3.new(11, 9, 11),
					at + Vector3.new(0, 15, 0),
					if step % 2 == 0 then "#3fae4a" else "#58c95b"
				)
			)
		end
	end

	for index = 1, Balance.MAX_PLAYERS do
		local x = (index - (Balance.MAX_PLAYERS + 1) / 2) * (Balance.PLOT_SIZE + Balance.PLOT_GAP)
		local center = Vector3.new(x, 0, Balance.PLOT_Z)
		local half = Balance.PLOT_SIZE / 2
		decor(
			block(
				`Pen{index}`,
				Vector3.new(Balance.PLOT_SIZE, 0.3, Balance.PLOT_SIZE),
				center + Vector3.new(0, 0.15, 0),
				"#5cc442"
			)
		)
		for _, side in { -1, 1 } do
			block(
				"Fence",
				Vector3.new(1, 3, Balance.PLOT_SIZE),
				center + Vector3.new(side * half, 1.5, 0),
				"#d9a066",
				Enum.Material.WoodPlanks
			)
		end
		block(
			"FenceBack",
			Vector3.new(Balance.PLOT_SIZE, 3, 1),
			center + Vector3.new(0, 1.5, -half),
			"#d9a066",
			Enum.Material.WoodPlanks
		)
		local board = block("Board", Vector3.new(20, 5, 1), center + Vector3.new(0, 14, -half), "#3b2d63")
		local label = sign(board, Enum.NormalId.Back, "Empty pen")
		local pad = block(
			`Trainer{index}`,
			Vector3.new(10, 0.6, 8),
			Vector3.new(x, 0.3, Balance.PLOT_Z + half + 12),
			"#38b6ff",
			Enum.Material.Neon
		)
		pad.CanTouch = false
		sign(pad, Enum.NormalId.Top, "TRAIN")
		local folder = Instance.new("Folder")
		folder.Name = `PenGiants{index}`
		folder.Parent = root
		World.plots[index] = { index = index, center = center, pad = pad, sign = label, folder = folder, owner = nil }
	end
end

local function buildZone(index: number, zone: Catalog.Zone)
	local from = World.zoneStart(index)
	local middle = from + Balance.ZONE_LENGTH / 2
	local random = Random.new(index * 97)
	local width = Balance.LANE_WIDTH
	block(`Zone{index}`, Vector3.new(width, 4, Balance.ZONE_LENGTH), Vector3.new(0, -2, middle), zone.ground)
	block("Rock", Vector3.new(width - 14, 16, Balance.ZONE_LENGTH - 14), Vector3.new(0, -12, middle), "#6f5a4c")

	-- Checker strips give a sense of speed
	for step = 0, 6 do
		if step % 2 == 0 then
			local strip = block(
				"Strip",
				Vector3.new(width - 4, 0.1, 20),
				Vector3.new(0, 0.05, from + 10 + step * 20),
				zone.ground
			)
			strip.Color = strip.Color:Lerp(Color3.new(1, 1, 1), 0.12)
			decor(strip)
		end
	end
	for _, side in { -1, 1 } do
		block(
			"Edge",
			Vector3.new(3, 5, Balance.ZONE_LENGTH),
			Vector3.new(side * (width / 2 - 1.5), 2.5, middle),
			zone.accent
		)
		for _ = 1, 4 do
			local height = random:NextNumber(10, 22)
			local at = Vector3.new(
				side * random:NextNumber(width / 2 + 8, width / 2 + 34),
				0,
				random:NextNumber(from + 8, from + Balance.ZONE_LENGTH - 8)
			)
			decor(block("Trunk", Vector3.new(3, height, 3), at + Vector3.new(0, height / 2 - 6, 0), "#7a5638"))
			decor(block("Crown", Vector3.new(11, 9, 11), at + Vector3.new(0, height - 3, 0), zone.accent))
		end
	end
	-- Gate with the island name, readable from the start line
	for _, side in { -1, 1 } do
		block("GatePost", Vector3.new(4, 26, 4), Vector3.new(side * (width / 2 - 4), 13, from), zone.accent)
	end
	local beam = block("GateSign", Vector3.new(width, 9, 3), Vector3.new(0, 28, from), "#3b2d63")
	sign(
		beam,
		Enum.NormalId.Front,
		if zone.power == 0 then zone.name else `{zone.name}  -  {Formulas.short(zone.power)} power`
	)

	-- Boost pads reward steering on the way home
	for lane = -1, 1, 2 do
		local pad = block(
			"Boost",
			Vector3.new(9, 0.4, 12),
			Vector3.new(
				lane * random:NextNumber(12, 30),
				0.2,
				random:NextNumber(from + 30, from + Balance.ZONE_LENGTH - 30)
			),
			"#fff04d",
			Enum.Material.Neon
		)
		decor(pad)
		sign(pad, Enum.NormalId.Top, "^^^")
		table.insert(World.boosts, pad)
	end
end

function World.build()
	buildHub()
	for index, zone in Catalog.ZONES do
		buildZone(index, zone)
	end
	local length = #Catalog.ZONES * Balance.ZONE_LENGTH
	for _, side in { -1, 1 } do
		wall(
			Vector3.new(2, 60, length),
			Vector3.new(side * Balance.LANE_WIDTH / 2, 30, Balance.LANE_START + length / 2)
		)
	end
	wall(Vector3.new(Balance.LANE_WIDTH, 60, 2), Vector3.new(0, 30, Balance.LANE_START + length))

	-- The goal everybody can see from spawn
	local far = World.zoneStart(#Catalog.ZONES) + Balance.ZONE_LENGTH + 60
	local star = block("FarStar", Vector3.one * 70, Vector3.new(0, 110, far), "#b79cff", Enum.Material.Neon)
	star.Shape = Enum.PartType.Ball
	decor(star)

	World.giants.Name = "Giants"
	World.giants.Parent = root
	root.Parent = Workspace

	Lighting.ClockTime = 14
	Lighting.Brightness = 2.5
	Lighting.OutdoorAmbient = Color3.fromHex("#9fb4d8")
end

function World.inPlot(plot: Plot, position: Vector3): boolean
	local half = Balance.PLOT_SIZE / 2
	return math.abs(position.X - plot.center.X) <= half and math.abs(position.Z - plot.center.Z) <= half
end

function World.onPart(part: BasePart, position: Vector3, margin: number): boolean
	local offset = position - part.Position
	return math.abs(offset.X) <= part.Size.X / 2 + margin
		and math.abs(offset.Z) <= part.Size.Z / 2 + margin
		and offset.Y > -2
		and offset.Y < 12
end

return World
