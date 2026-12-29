--!strict
-- Builds a giant from simple parts. These are stand-ins until final 3D models exist.
-- Every part is welded to one invisible root, so moving the root moves the giant.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

local GiantModel = {}

local SIZE_SCALE = { 1.6, 1.9, 2.3, 2.8, 3.6 }

local function finish(part: BasePart, mutation: number)
	local name = Catalog.MUTATIONS[mutation].name
	if name == "Gold" then
		part.Color = Color3.fromHex("#ffcf3f")
		part.Material = Enum.Material.Metal
	elseif name == "Crystal" then
		part.Color = Color3.fromHex("#8df3ff")
		part.Material = Enum.Material.Glass
		part.Transparency = 0.15
	elseif name == "Rainbow" then
		part.Color = Color3.fromHSV((part.Position.Y * 0.09) % 1, 0.75, 1)
		part.Material = Enum.Material.Neon
	elseif name == "Cosmic" then
		part.Color = Color3.fromHex("#4b2ccf")
		part.Material = Enum.Material.ForceField
	end
end

function GiantModel.scale(giant: Formulas.Giant): number
	return SIZE_SCALE[giant.size] * (0.94 + giant.rarity * 0.06)
end

-- The model stands on y = 0 and faces -Z, around the origin.
function GiantModel.build(giant: Formulas.Giant, scale: number): Model
	local zone = Catalog.ZONES[giant.zone]
	local rarity = Catalog.RARITIES[giant.rarity]
	-- Each rarity of a zone gets its own shade
	local hue, saturation, value = Color3.fromHex(zone.accent):ToHSV()
	local body = Color3.fromHSV((hue + (giant.rarity - 1) * 0.09) % 1, saturation, value)
	local trim = Color3.fromHex(rarity.color)
	local model = Instance.new("Model")
	model.Name = Formulas.name(giant)

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one * scale
	root.CFrame = CFrame.new(0, 4 * scale, 0)
	root.Transparency = 1
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.Anchored = true
	root.Parent = model
	model.PrimaryPart = root

	local function add(
		name: string,
		shape: Enum.PartType,
		size: Vector3,
		at: Vector3,
		color: Color3,
		skin: boolean
	): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = shape
		part.Size = size * scale
		part.CFrame = CFrame.new(at * scale)
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		if skin then
			finish(part, giant.mutation)
		end
		local weld = Instance.new("Weld")
		weld.Part0 = root
		weld.Part1 = part
		weld.C0 = root.CFrame:ToObjectSpace(part.CFrame)
		weld.Parent = part
		part.Parent = model
		return part
	end

	local block, ball = Enum.PartType.Block, Enum.PartType.Ball
	add("Body", block, Vector3.new(5, 5, 3.6), Vector3.new(0, 4, 0), body, true)
	add(
		"Belly",
		block,
		Vector3.new(3.4, 3, 0.3),
		Vector3.new(0, 3.6, -1.9),
		body:Lerp(Color3.new(1, 1, 1), 0.45),
		false
	)
	add("LegL", block, Vector3.new(1.6, 1.6, 2), Vector3.new(-1.4, 0.8, 0), body:Lerp(Color3.new(), 0.2), true)
	add("LegR", block, Vector3.new(1.6, 1.6, 2), Vector3.new(1.4, 0.8, 0), body:Lerp(Color3.new(), 0.2), true)
	add("ArmL", block, Vector3.new(1.2, 3.6, 1.4), Vector3.new(-3.1, 4, -0.4), body, true)
	add("ArmR", block, Vector3.new(1.2, 3.6, 1.4), Vector3.new(3.1, 4, -0.4), body, true)
	add("Eye", ball, Vector3.one * 1.1, Vector3.new(-1.1, 5.4, -1.8), Color3.new(1, 1, 1), false)
	add("Eye", ball, Vector3.one * 1.1, Vector3.new(1.1, 5.4, -1.8), Color3.new(1, 1, 1), false)
	add("Pupil", ball, Vector3.one * 0.55, Vector3.new(-1.05, 5.35, -2.25), Color3.new(), false)
	add("Pupil", ball, Vector3.one * 0.55, Vector3.new(1.05, 5.35, -2.25), Color3.new(), false)

	for _, side in { -1, 1 } do
		local lid = add(
			"Lid",
			block,
			Vector3.new(1.2, 0.28, 0.3),
			Vector3.new(side * 1.1, 5.2, -1.95),
			Color3.fromHex("#2a2140"),
			false
		)
		lid.Transparency = 1
	end

	-- Rarer giants get a different outline, not only a different color
	if giant.rarity >= 2 then
		add("HornL", block, Vector3.new(0.7, 1.8, 0.7), Vector3.new(-1.7, 7.2, 0), trim, false)
		add("HornR", block, Vector3.new(0.7, 1.8, 0.7), Vector3.new(1.7, 7.2, 0), trim, false)
	end
	if giant.rarity >= 4 then
		add("SpikeA", block, Vector3.new(0.8, 2.2, 1), Vector3.new(0, 6.4, 1.6), trim, false)
		add("SpikeB", block, Vector3.new(0.8, 2.2, 1), Vector3.new(0, 4.2, 2.2), trim, false)
	end
	if giant.rarity >= 5 then
		for index = -1, 1 do
			add(
				"Crown",
				block,
				Vector3.new(0.9, 1.3 + 0.6 * (1 - math.abs(index)), 0.9),
				Vector3.new(index * 1.1, 7.3, -0.6),
				trim,
				false
			).Material =
				Enum.Material.Neon
		end
	end
	return model
end

-- Closed eyes are flat lines, and a sleeping giant snores.
function GiantModel.setAwake(model: Model, awake: boolean)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			if part.Name == "Eye" or part.Name == "Pupil" then
				part.Transparency = if awake then 0 else 1
			elseif part.Name == "Lid" then
				part.Transparency = if awake then 1 else 0
			end
		end
	end
	local gui = model.PrimaryPart and model.PrimaryPart:FindFirstChild("Label")
	local snore = gui and gui:FindFirstChild("Snore")
	if snore and snore:IsA("TextLabel") then
		snore.Visible = not awake
	end
end

type Line = { name: string, text: string, color: string }

local function addLabel(model: Model, lines: { Line }, width: number, height: number, distance: number)
	local root = model.PrimaryPart
	if not root then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromScale(width, #lines * 2)
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.MaxDistance = distance
	gui.LightInfluence = 0
	for index, line in lines do
		local text = Instance.new("TextLabel")
		text.Name = line.name
		text.BackgroundTransparency = 1
		text.Size = UDim2.fromScale(1, 1 / #lines)
		text.Position = UDim2.fromScale(0, (index - 1) / #lines)
		text.Font = Enum.Font.FredokaOne
		text.TextScaled = true
		text.Text = line.text
		text.TextColor3 = Color3.fromHex(line.color)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 2
		stroke.Color = Color3.fromHex("#121212")
		stroke.Parent = text
		text.Parent = gui
	end
	gui.Adornee = root
	gui.Parent = root
end

function GiantModel.labelWild(model: Model, giant: Formulas.Giant, scale: number)
	local rarity = Catalog.RARITIES[giant.rarity]
	addLabel(model, {
		{ name = "Snore", text = "Z z z", color = "#cfe6ff" },
		{ name = "Title", text = Formulas.name(giant), color = rarity.color },
		{ name = "Income", text = `{rarity.name}  ${Formulas.short(Formulas.income(giant))}/s`, color = "#ffffff" },
	}, 16, 4 * scale + 4, 190)
end

-- In a pen the giants stand close together, so only the income fits.
function GiantModel.labelPen(model: Model, giant: Formulas.Giant, scale: number)
	addLabel(model, {
		{
			name = "Income",
			text = `${Formulas.short(Formulas.income(giant))}/s`,
			color = Catalog.RARITIES[giant.rarity].color,
		},
	}, 5, 4 * scale + 1.6, 110)
end

return GiantModel
