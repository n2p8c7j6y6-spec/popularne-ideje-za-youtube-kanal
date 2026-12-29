--!strict
-- Screen, guide arrow and chase visuals. Reads attributes, sends only requests.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Balance"))
local Catalog = require(ReplicatedStorage.Shared:WaitForChild("Catalog"))
local Formulas = require(ReplicatedStorage.Shared:WaitForChild("Formulas"))

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local action = remotes:WaitForChild("Action") :: RemoteEvent
local notify = remotes:WaitForChild("Notify") :: RemoteEvent
local map = Workspace:WaitForChild("Map")
local giants = map:WaitForChild("Giants")

local function number(name: string): number
	return (player:GetAttribute(name) :: number?) or 0
end

local function hex(value: string): Color3
	return Color3.fromHex(value)
end

-- Building blocks ---------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "Hud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Sizes are drawn for a 720 px high screen. Each group scales from its own corner.
local scales: { UIScale } = {}

local function group(size: UDim2, position: UDim2, anchorPoint: Vector2): Frame
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.Position = position
	frame.AnchorPoint = anchorPoint
	frame.BackgroundTransparency = 1
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	table.insert(scales, scale)
	frame.Parent = gui
	return frame
end

local function round(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function outline(parent: Instance, thickness: number)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness
	stroke.Color = hex("#1b1530")
	stroke.ApplyStrokeMode = if parent:IsA("TextLabel")
		then Enum.ApplyStrokeMode.Contextual
		else Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
end

local function label(parent: Instance, size: UDim2, position: UDim2, text: string, color: string): TextLabel
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Size = size
	item.Position = position
	item.Font = Enum.Font.FredokaOne
	item.TextScaled = true
	item.TextColor3 = hex(color)
	item.Text = text
	outline(item, 2.5)
	item.Parent = parent
	return item
end

local function ping(pitch: number, volume: number)
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
	sound.PlaybackSpeed = pitch
	sound.Volume = volume
	sound.PlayOnRemove = true
	sound.Parent = SoundService
	sound:Destroy()
end

type Button = { frame: TextButton, title: TextLabel, detail: TextLabel }

local function button(parent: Instance, color: string, order: number, onClick: () -> ()): Button
	local frame = Instance.new("TextButton")
	frame.LayoutOrder = order
	frame.BackgroundColor3 = hex(color)
	frame.Text = ""
	round(frame, 14)
	outline(frame, 3)
	local title = label(frame, UDim2.new(1, -16, 0, 28), UDim2.fromOffset(8, 5), "", "#ffffff")
	local detail = label(frame, UDim2.new(1, -16, 0, 21), UDim2.fromOffset(8, 35), "", "#fff6c2")
	frame.Activated:Connect(function()
		ping(1.4, 0.3)
		onClick()
	end)
	frame.Parent = parent
	return { frame = frame, title = title, detail = detail }
end

-- Currency, top left ---------------------------------------------------------

local left = group(UDim2.fromOffset(290, 344), UDim2.fromOffset(12, 4), Vector2.zero)
local cashText = label(left, UDim2.fromOffset(260, 46), UDim2.fromOffset(16, 8), "$0", "#7dff6b")
cashText.TextXAlignment = Enum.TextXAlignment.Left
local incomeText = label(left, UDim2.fromOffset(260, 24), UDim2.fromOffset(18, 52), "", "#ffffff")
incomeText.TextXAlignment = Enum.TextXAlignment.Left
local powerText = label(left, UDim2.fromOffset(260, 34), UDim2.fromOffset(16, 78), "", "#ffd447")
powerText.TextXAlignment = Enum.TextXAlignment.Left

-- The one thing to do now, top middle ------------------------------------------

local goal = group(UDim2.fromOffset(430, 54), UDim2.new(0.5, 0, 0, 10), Vector2.new(0.5, 0))
goal.BackgroundColor3 = hex("#3b2d63")
goal.BackgroundTransparency = 0.15
round(goal, 16)
outline(goal, 3)
local goalText = label(goal, UDim2.new(1, -24, 0, 26), UDim2.fromOffset(12, 5), "", "#ffffff")
local barBack = Instance.new("Frame")
barBack.Position = UDim2.new(0, 14, 1, -18)
barBack.Size = UDim2.new(1, -28, 0, 10)
barBack.BackgroundColor3 = hex("#1b1530")
round(barBack, 5)
barBack.Parent = goal
local bar = Instance.new("Frame")
bar.Size = UDim2.fromScale(0, 1)
bar.BackgroundColor3 = hex("#ffd447")
round(bar, 5)
bar.Parent = barBack
local stormText = label(goal, UDim2.fromOffset(300, 24), UDim2.new(0.5, -150, 0, 60), "", "#ffd447")

-- Buttons, left side. Phones keep the thumb areas at the bottom free ---------------

local side = Instance.new("Frame")
side.BackgroundTransparency = 1
side.Position = UDim2.fromOffset(4, 122)
side.Size = UDim2.fromOffset(286, 222)
local list = Instance.new("UIGridLayout")
list.CellSize = UDim2.fromOffset(138, 66)
list.CellPadding = UDim2.fromOffset(10, 10)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = side
side.Parent = left

local shoes = button(side, "#2f9bff", 1, function()
	action:FireServer("shoe")
end)
local slots = button(side, "#ff8a3d", 2, function()
	action:FireServer("slot")
end)
local chest = button(side, "#33c46b", 3, function()
	action:FireServer("chest")
end)
local rebirth = button(side, "#b452ff", 4, function()
	action:FireServer("rebirth")
end)

-- Index ---------------------------------------------------------------------------

local index = group(UDim2.fromOffset(800, 470), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
index.BackgroundTransparency = 0
index.ZIndex = 5
index.BackgroundColor3 = hex("#3b2d63")
index.Visible = false
round(index, 20)
outline(index, 4)
local indexTitle = label(index, UDim2.new(1, -140, 0, 36), UDim2.fromOffset(20, 10), "", "#ffffff")
local close = Instance.new("TextButton")
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.new(1, -12, 0, 10)
close.Size = UDim2.fromOffset(48, 48)
close.BackgroundColor3 = hex("#ff4d5e")
close.Font = Enum.Font.FredokaOne
close.TextScaled = true
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
round(close, 12)
close.Activated:Connect(function()
	index.Visible = false
end)
close.Parent = index
local cells: { [string]: TextLabel } = {}
for zoneIndex, zone in Catalog.ZONES do
	for rarityIndex, name in zone.species do
		local cell = label(
			index,
			UDim2.fromOffset(122, 58),
			UDim2.fromOffset(20 + (rarityIndex - 1) * 128, 68 + (zoneIndex - 1) * 65),
			"?",
			Catalog.RARITIES[rarityIndex].color
		)
		cell.BackgroundTransparency = 0
		cell.BackgroundColor3 = hex(zone.ground):Lerp(Color3.new(), 0.45)
		cell.Name = name
		cell.TextWrapped = true
		round(cell, 10)
		local padding = Instance.new("UIPadding")
		for _, edge in { "PaddingLeft", "PaddingRight", "PaddingTop", "PaddingBottom" } do
			(padding :: any)[edge] = UDim.new(0, 7)
		end
		padding.Parent = cell
		cells[`{zoneIndex}-{rarityIndex}`] = cell
	end
end
local indexButton = button(side, "#ff5fa2", 5, function()
	index.Visible = not index.Visible
end)

-- Messages ---------------------------------------------------------------------------

local COLORS = { good = "#7dff6b", bad = "#ff7a7a", info = "#ffffff", wake = "#ff4d4d", big = "#ffd447" }
local messages = Instance.new("Frame")
messages.BackgroundTransparency = 1
messages.AnchorPoint = Vector2.new(0.5, 0)
messages.Position = UDim2.new(0.5, 0, 0, 90)
messages.Size = UDim2.fromOffset(620, 200)
local messageList = Instance.new("UIListLayout")
messageList.HorizontalAlignment = Enum.HorizontalAlignment.Center
messageList.Padding = UDim.new(0, 4)
messageList.Parent = messages
messages.Parent = goal

notify.OnClientEvent:Connect(function(kind: string, text: string)
	local height = if kind == "wake" or kind == "big" then 52 else 34
	local item = label(messages, UDim2.new(1, 0, 0, height), UDim2.new(), text, COLORS[kind] or "#ffffff")
	local pop = Instance.new("UIScale")
	pop.Scale = 0.4
	pop.Parent = item
	TweenService:Create(pop, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	ping(if kind == "bad" then 0.5 elseif kind == "wake" then 0.75 elseif kind == "big" then 1.7 else 1.2, 0.5)
	task.delay(if kind == "big" then 4 else 2.4, function()
		item:Destroy()
	end)
	local shown = messages:GetChildren()
	if #shown > 6 then -- the list layout plus five messages
		for _, child in shown do
			if child:IsA("TextLabel") and child ~= item then
				child:Destroy()
				break
			end
		end
	end
end)

-- Guide arrow: a beam from the runner to the next place -----------------------------------

local from, to = Instance.new("Attachment"), Instance.new("Attachment")
local anchor = Instance.new("Part")
anchor.Name = "GuideTarget"
anchor.Size = Vector3.one
anchor.Transparency = 1
anchor.Anchored = true
anchor.CanCollide = false
anchor.CanQuery = false
anchor.CanTouch = false
anchor.Parent = Workspace
to.Parent = anchor
local beam = Instance.new("Beam")
beam.Attachment0 = from
beam.Attachment1 = to
beam.FaceCamera = true
beam.Width0 = 1.6
beam.Width1 = 1.6
beam.LightEmission = 0.6
beam.LightInfluence = 0
beam.Transparency = NumberSequence.new(0.25)
beam.Enabled = false
beam.Parent = anchor

local function rootPart(): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function nearestSleeper(zone: number, position: Vector3): Vector3?
	local best, bestDistance
	for _, model in giants:GetChildren() do
		if model:IsA("Model") and model:GetAttribute("Zone") == zone and model:GetAttribute("Asleep") then
			local at = model:GetPivot().Position
			local distance = (at - position).Magnitude
			if not bestDistance or distance < bestDistance then
				best, bestDistance = at, distance
			end
		end
	end
	return best
end

local function bestZone(power: number): number
	local best = 1
	for zoneIndex, zone in Catalog.ZONES do
		if power >= zone.power then
			best = zoneIndex
		end
	end
	return best
end

-- Returns the text, the progress from 0 to 1, and where the arrow points.
local function currentGoal(): (string, number, Vector3?, string)
	local root = rootPart()
	local plot = number("Plot")
	if plot == 0 or not root then
		return "Loading...", 0, nil, "#ffffff"
	end
	local pen = (map:WaitForChild(`Pen{plot}`) :: BasePart).Position
	local pad = (map:WaitForChild(`Trainer{plot}`) :: BasePart).Position
	local power, cash, shoe = number("Power"), number("Cash"), number("Shoe")
	if player:GetAttribute("Chasing") then
		return "RUN TO YOUR PEN!", 1, pen, "#ff4d4d"
	end
	if number("Captures") == 0 then
		return "Poke a sleeping giant!", 0, nearestSleeper(1, root.Position), "#ffd447"
	end
	local nextShoe = Balance.SHOES[shoe + 1]
	if shoe == 1 and nextShoe then
		if cash >= nextShoe.cost then
			return "Buy faster shoes!", 1, nil, "#2f9bff"
		end
		return "Train on your blue pad!", cash / nextShoe.cost, pad, "#38b6ff"
	end
	local zone = bestZone(power)
	local nextZone = Catalog.ZONES[zone + 1]
	if nextZone then
		local start = Catalog.ZONES[zone].power
		return `{nextZone.name}: {Formulas.short(power)} / {Formulas.short(nextZone.power)} power`,
			(power - start) / (nextZone.power - start),
			nil,
			"#ffd447"
	end
	return "Trap The Last Star!", 1, nil, "#ffd447"
end

-- Refresh ------------------------------------------------------------------------------------

local function setButton(item: Button, title: string, detail: string, ready: boolean)
	item.title.Text = title
	item.detail.Text = detail
	item.frame.BackgroundTransparency = if ready then 0 else 0.45
end

local function refresh()
	local power, cash, shoe = number("Power"), number("Cash"), math.max(number("Shoe"), 1)
	cashText.Text = `${Formulas.short(cash)}`
	incomeText.Text = `+${Formulas.short(number("Income"))}/s   Pen {number("Pen")}/{number("Slots")}`
	powerText.Text = `{Formulas.short(power)} power`

	local nextShoe = Balance.SHOES[shoe + 1]
	if nextShoe then
		setButton(
			shoes,
			nextShoe.name,
			`${Formulas.short(nextShoe.cost)}  Train x{nextShoe.multiplier}`,
			cash >= nextShoe.cost
		)
	else
		setButton(shoes, Balance.SHOES[shoe].name, "Best shoes!", false)
	end
	local owned = math.max(number("Slots"), Balance.START_SLOTS)
	if owned < Balance.MAX_SLOTS then
		local cost = Formulas.slotCost(owned)
		setButton(slots, "Bigger Pen", `${Formulas.short(cost)}  +1 giant`, cash >= cost)
	else
		setButton(slots, "Bigger Pen", "Biggest pen!", false)
	end
	local wait = number("ChestAt") - Workspace:GetServerTimeNow()
	setButton(
		chest,
		"Free Chest",
		if wait > 0 then string.format("%d:%02d", wait // 60, wait % 60) else "OPEN!",
		wait <= 0
	)
	local rebirths = number("Rebirths")
	local needed = Formulas.rebirthPower(rebirths)
	setButton(rebirth, "Rebirth", `{Formulas.short(needed)} power  +50%`, power >= needed)
	-- New players see only what they can use
	rebirth.frame.Visible = rebirths > 0 or power >= needed / 50
	slots.frame.Visible = number("Captures") >= 2
	chest.frame.Visible = number("Captures") >= 1

	local found = 0
	local owns = {}
	for key in string.gmatch((player:GetAttribute("Index") :: string?) or "", "[^,]+") do
		owns[key] = true
		found += 1
	end
	for key, cell in cells do
		cell.Text = if owns[key] then cell.Name else "?"
	end
	indexTitle.Text =
		`Giants found {found}/{Catalog.SPECIES_COUNT}   Income +{math.round(Formulas.indexBonus(found) * 100)}%`
	setButton(indexButton, "Index", `{found}/{Catalog.SPECIES_COUNT} found`, true)

	local storm, left = Formulas.event(Workspace:GetServerTimeNow())
	stormText.Text =
		string.format("%s %d:%02d", if storm then "GOLDEN STORM" else "Golden Storm in", left // 60, left % 60)

	local text, progress, target, color = currentGoal()
	goalText.Text = text
	goalText.TextColor3 = hex(color)
	bar.Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)
	local root = rootPart()
	if target and root then
		from.Parent = root
		anchor.Position = Vector3.new(target.X, 2, target.Z)
		beam.Color = ColorSequence.new(hex(color))
	end
	beam.Enabled = target ~= nil and root ~= nil
end

-- Chasing giants: the server sends points, this makes them run smoothly -------------------------

local drawn: { [Model]: CFrame } = {}
local wasTrainingAt = 0

RunService.RenderStepped:Connect(function(dt)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local size = math.clamp(math.min(camera.ViewportSize.Y / 720, camera.ViewportSize.X / 1180), 0.6, 1.5)
	for _, scale in scales do
		scale.Scale = size
	end

	local nearest = math.huge
	local root = rootPart()
	for _, model in giants:GetChildren() do
		if model:IsA("Model") and model:GetAttribute("Hunting") then
			local target = model:GetAttribute("Target") :: Vector3?
			if target then
				local old = drawn[model] or model:GetPivot()
				local ground = Vector3.new(target.X, model:GetPivot().Position.Y, target.Z)
				local position = old.Position:Lerp(ground, 1 - math.exp(-9 * dt))
				local step = Vector3.new(ground.X - old.Position.X, 0, ground.Z - old.Position.Z)
				local facing = if step.Magnitude > 0.3
					then CFrame.lookAt(position, position + step)
					else CFrame.new(position) * old.Rotation
				drawn[model] = facing
				local waddle = if step.Magnitude > 0.3 then math.sin(os.clock() * 14) else 0
				if model.PrimaryPart then
					model.PrimaryPart.CFrame = facing * CFrame.Angles(0, 0, waddle * 0.14)
				end
				if root and model:GetAttribute("Hunting") == player.UserId then
					nearest = (root.Position - position).Magnitude
				end
			end
		end
	end
	for model in drawn do
		if not model.Parent then
			drawn[model] = nil
		end
	end

	-- Wider view while running for your life, a shake when it is right behind you
	local chasing = player:GetAttribute("Chasing") == true
	camera.FieldOfView += ((if chasing then 84 else 70) - camera.FieldOfView) * math.min(dt * 5, 1)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local shake = if chasing and nearest < 22 then (22 - nearest) / 22 * 0.35 else 0
		humanoid.CameraOffset =
			Vector3.new(math.noise(os.clock() * 18, 0) * shake, math.noise(0, os.clock() * 18) * shake, 0)
	end
end)

-- Small "+power" numbers while training
RunService.Heartbeat:Connect(function()
	if not player:GetAttribute("Training") or os.clock() - wasTrainingAt < 0.5 then
		return
	end
	wasTrainingAt = os.clock()
	local root = rootPart()
	if not root then
		return
	end
	local gain = Formulas.trainPerSecond(math.max(number("Shoe"), 1), number("Rebirths")) * 0.5
	local float = Instance.new("BillboardGui")
	float.Size = UDim2.fromScale(4, 1.4)
	float.StudsOffsetWorldSpace = Vector3.new(math.random(-20, 20) / 10, 2.5, 0)
	float.AlwaysOnTop = true
	float.Adornee = root
	label(float, UDim2.fromScale(1, 1), UDim2.new(), `+{Formulas.short(gain)}`, "#ffd447")
	float.Parent = gui
	TweenService
		:Create(
			float,
			TweenInfo.new(0.7),
			{ StudsOffsetWorldSpace = float.StudsOffsetWorldSpace + Vector3.new(0, 3, 0) }
		)
		:Play()
	task.delay(0.7, function()
		float:Destroy()
	end)
end)

local function drawStorm()
	local storm = Workspace:GetAttribute("Storm") == true
	TweenService:Create(Lighting, TweenInfo.new(2), {
		Ambient = if storm then hex("#c98f1d") else hex("#464646"),
		OutdoorAmbient = if storm then hex("#ffca4f") else hex("#9fb4d8"),
	}):Play()
end
Workspace:GetAttributeChangedSignal("Storm"):Connect(drawStorm)
drawStorm()

while true do
	refresh()
	task.wait(0.2)
end
