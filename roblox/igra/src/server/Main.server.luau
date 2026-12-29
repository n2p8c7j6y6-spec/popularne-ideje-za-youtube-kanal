--!strict
-- Runs the game. The client only asks; every number is decided here.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Balance)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Chase = require(ReplicatedStorage.Shared.Chase)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local GiantModel = require(script.Parent.GiantModel)
local PlayerData = require(script.Parent.PlayerData)
local World = require(script.Parent.World)

type Sleeper = {
	zone: number,
	position: Vector3,
	giant: Formulas.Giant,
	model: Model?,
	prompt: ProximityPrompt?,
	busy: boolean,
	bornAt: number,
}
type Session = {
	player: Player,
	data: PlayerData.Data,
	plot: World.Plot,
	friends: number,
	boostUntil: number,
	speed: number,
	chase: Chase.Chase?,
	sleeper: Sleeper?,
	sentAt: number,
	actionAt: number,
}

local REROLL_AFTER = 90 -- seconds a sleeping giant stays before a new one takes its place

local sessions: { [Player]: Session } = {}
local sleepers: { Sleeper } = {}
local random = Random.new()

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local actionRemote = Instance.new("RemoteEvent")
actionRemote.Name = "Action"
actionRemote.Parent = remotes
local notifyRemote = Instance.new("RemoteEvent")
notifyRemote.Name = "Notify"
notifyRemote.Parent = remotes

-- kind: "good", "bad", "info", "wake", "big"
local function notify(player: Player, kind: string, text: string)
	notifyRemote:FireClient(player, kind, text)
end

local function indexCount(data: PlayerData.Data): number
	local count = 0
	for _ in data.index do
		count += 1
	end
	return count
end

local function income(session: Session): number
	local sum = 0
	for _, giant in session.data.pen do
		sum += Formulas.income(giant)
	end
	return sum * Formulas.incomeMultiplier(session.data.rebirths, indexCount(session.data), session.friends)
end

-- Attributes are how the client learns the state. It never sends them back.
local function publish(session: Session)
	local player, data = session.player, session.data
	player:SetAttribute("Power", data.power)
	player:SetAttribute("Cash", data.cash)
	player:SetAttribute("Income", income(session))
	player:SetAttribute("Shoe", data.shoe)
	player:SetAttribute("Slots", data.slots)
	player:SetAttribute("Pen", #data.pen)
	player:SetAttribute("Rebirths", data.rebirths)
	player:SetAttribute("Captures", data.captures)
	player:SetAttribute("ChestAt", data.chestAt)
	local keys = {}
	for key in data.index do
		table.insert(keys, key)
	end
	table.sort(keys)
	player:SetAttribute("Index", table.concat(keys, ","))

	local stats = player:FindFirstChild("leaderstats")
	if stats then
		(stats:FindFirstChild("Power") :: IntValue).Value = math.floor(data.power);
		(stats:FindFirstChild("Cash") :: IntValue).Value = math.floor(math.min(data.cash, 9e15))
	end
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function setSpeed(session: Session)
	local speed = Formulas.speed(session.data.power)
	if os.clock() < session.boostUntil then
		speed *= Balance.BOOST_MULTIPLIER
	end
	session.speed = speed
	local character = session.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.WalkSpeed ~= speed then
		humanoid.WalkSpeed = speed
	end
end

-- Pens -----------------------------------------------------------------

local function sortPen(data: PlayerData.Data)
	table.sort(data.pen, function(a, b)
		return Formulas.income(a) > Formulas.income(b)
	end)
end

local function drawPen(session: Session)
	local plot = session.plot
	plot.folder:ClearAllChildren()
	for index, giant in session.data.pen do
		local column = (index - 1) % 5
		local row = (index - 1) // 5
		local scale = math.min(0.45 + 0.05 * giant.size + 0.02 * giant.rarity, 0.75)
		local model = GiantModel.build(giant, scale)
		GiantModel.labelPen(model, giant, scale)
		local at = plot.center + Vector3.new((column - 2) * 6, 0.3 + 4 * scale, 8 - row * 9)
		model:PivotTo(CFrame.new(at) * CFrame.Angles(0, math.pi, 0))
		model.Parent = plot.folder
	end
end

-- Puts a giant in the pen. A full pen swaps out the weakest giant and pays for it.
local function addToPen(session: Session, giant: Formulas.Giant): string?
	local data = session.data
	table.insert(data.pen, giant)
	sortPen(data)
	if #data.pen <= data.slots then
		return nil
	end
	local sold = table.remove(data.pen) :: Formulas.Giant
	local cash = Formulas.income(sold) * Balance.SELL_SECONDS
	data.cash += cash
	return `Pen full: sold {Formulas.name(sold)} for ${Formulas.short(cash)}`
end

-- Giants on the islands -------------------------------------------------

local startChase: (session: Session, sleeper: Sleeper) -> ()

local function fillSleeper(sleeper: Sleeper)
	if sleeper.model then
		sleeper.model:Destroy()
	end
	local storm = Formulas.event(os.time())
	local giant = Formulas.roll(sleeper.zone, function()
		return random:NextNumber()
	end, if storm then Balance.EVENT_MUTATION_BOOST else 1)
	local scale = GiantModel.scale(giant)
	local model = GiantModel.build(giant, scale)
	GiantModel.labelWild(model, giant, scale)
	GiantModel.setAwake(model, false)
	model:SetAttribute("Zone", sleeper.zone)
	model:SetAttribute("Asleep", true)
	model:PivotTo(CFrame.new(sleeper.position + Vector3.new(0, 4 * scale, 0)))

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Poke!"
	prompt.ObjectText = Formulas.name(giant)
	prompt.MaxActivationDistance = Balance.POKE_RANGE + 4 * scale -- the prompt sits at chest height
	prompt.RequiresLineOfSight = false
	prompt.Parent = model.PrimaryPart
	prompt.Triggered:Connect(function(player)
		local session = sessions[player]
		if session then
			startChase(session, sleeper)
		end
	end)

	sleeper.giant = giant
	sleeper.model = model
	sleeper.prompt = prompt
	sleeper.busy = false
	sleeper.bornAt = os.clock()
	model.Parent = World.giants
end

local function endChase(session: Session)
	local sleeper = session.sleeper
	session.chase = nil
	session.sleeper = nil
	session.player:SetAttribute("Chasing", false)
	if sleeper then
		if sleeper.model then
			sleeper.model:Destroy()
			sleeper.model = nil
		end
		task.delay(Balance.GIANT_RESPAWN, fillSleeper, sleeper)
	end
end

local function funnel(player: Player, step: number, name: string)
	pcall(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, name)
	end)
end

function startChase(session: Session, sleeper: Sleeper)
	local root = rootOf(session.player)
	local model = sleeper.model
	if session.chase or sleeper.busy or not root or not model then
		return
	end
	-- Prompts can be fired from anywhere by exploiters
	if (root.Position - sleeper.position).Magnitude > Balance.POKE_RANGE + 4 * GiantModel.scale(sleeper.giant) + 6 then
		return
	end
	local first = session.data.captures == 0
	local speed = Formulas.chaseSpeed(sleeper.giant, session.speed)
	if first then
		speed = session.speed * Balance.TUTORIAL_PRESSURE
		funnel(session.player, 2, "Poked a giant")
	end
	sleeper.busy = true
	if sleeper.prompt then
		sleeper.prompt.Enabled = false
	end
	session.sleeper = sleeper
	session.chase = Chase.new(
		sleeper.position.X,
		sleeper.position.Z,
		speed,
		if first then Balance.TUTORIAL_WAKE else Formulas.wakeTime(sleeper.zone),
		session.data.rebirths > 0,
		-- A bigger giant reaches further, otherwise you would run inside it
		math.max(Balance.CATCH_RADIUS, 2.6 * GiantModel.scale(sleeper.giant)),
		root.Position.X,
		root.Position.Z
	)
	GiantModel.setAwake(model, true)
	model:SetAttribute("Asleep", false)
	model:SetAttribute("Target", sleeper.position)
	model:SetAttribute("Hunting", session.player.UserId)
	session.player:SetAttribute("Chasing", true)
	notify(session.player, "wake", "IT WOKE UP!  RUN HOME!")
end

local function capture(session: Session)
	local sleeper = session.sleeper :: Sleeper
	local giant, data = sleeper.giant, session.data
	local rarity = Catalog.RARITIES[giant.rarity]
	endChase(session)
	data.captures += 1
	if data.captures == 1 then
		funnel(session.player, 3, "Caught a giant")
	end
	local key = Formulas.speciesKey(giant)
	local new = not data.index[key]
	data.index[key] = true
	local sold = addToPen(session, giant)
	drawPen(session)
	publish(session)
	notify(
		session.player,
		"good",
		`{if new then "NEW! " else ""}{Formulas.name(giant)}  +${Formulas.short(Formulas.income(giant))}/s`
	)
	if sold then
		notify(session.player, "info", sold)
	end
	if giant.rarity >= 5 then
		for other in sessions do
			notify(other, "big", `{session.player.DisplayName} trapped a {rarity.name} {Formulas.name(giant)}!`)
		end
	end
end

local function lose(session: Session, reason: string)
	endChase(session)
	local cash = income(session) * Balance.CONSOLATION_SECONDS
	session.data.cash += cash
	notify(session.player, "bad", `{reason}  +${Formulas.short(cash)}`)
end

-- Actions the client may ask for ----------------------------------------

local actions: { [string]: (Session) -> () } = {}

function actions.shoe(session: Session)
	local data = session.data
	local nextShoe = Balance.SHOES[data.shoe + 1]
	if nextShoe and data.cash >= nextShoe.cost then
		data.cash -= nextShoe.cost
		data.shoe += 1
		if data.shoe == 2 and data.rebirths == 0 then
			funnel(session.player, 4, "Bought shoes")
		end
		notify(session.player, "good", `{nextShoe.name}! Training x{nextShoe.multiplier}`)
	end
end

function actions.slot(session: Session)
	local data = session.data
	local cost = Formulas.slotCost(data.slots)
	if data.slots < Balance.MAX_SLOTS and data.cash >= cost then
		data.cash -= cost
		data.slots += 1
		notify(session.player, "good", `Room for {data.slots} giants`)
	end
end

function actions.chest(session: Session)
	local data = session.data
	if os.time() >= data.chestAt then
		data.chestAt = os.time() + Balance.CHEST_COOLDOWN
		local cash = math.max(Balance.CHEST_MIN, income(session) * Balance.CHEST_SECONDS)
		data.cash += cash
		notify(session.player, "good", `Chest: +${Formulas.short(cash)}`)
	end
end

function actions.rebirth(session: Session)
	local data = session.data
	if session.chase or data.power < Formulas.rebirthPower(data.rebirths) then
		return
	end
	data.rebirths += 1
	data.power = 0
	data.cash = 0
	data.shoe = 1
	data.trophies = 0
	notify(
		session.player,
		"big",
		`REBIRTH {data.rebirths}! Everything earns +{data.rebirths * Balance.REBIRTH_BONUS * 100}%`
	)
end

actionRemote.OnServerEvent:Connect(function(player: Player, name: unknown)
	local session = sessions[player]
	if not session or type(name) ~= "string" then
		return
	end
	local action = actions[name]
	if not action or os.clock() - session.actionAt < 0.15 then
		return
	end
	session.actionAt = os.clock()
	action(session)
	setSpeed(session)
	publish(session)
end)

-- Joining and leaving ----------------------------------------------------

local function countFriends(session: Session)
	local count = 0
	for other in sessions do
		if other ~= session.player then
			local ok, friends = pcall(function()
				return session.player:IsFriendsWithAsync(other.UserId)
			end)
			if ok and friends then
				count += 1
			end
		end
	end
	session.friends = count
end

local function refreshFriends()
	for _, session in sessions do
		task.spawn(countFriends, session)
	end
end

local function join(player: Player)
	if sessions[player] then
		return
	end
	local data = PlayerData.load(player)
	if not data then
		return
	end
	local plot: World.Plot?
	for _, candidate in World.plots do
		if not candidate.owner then
			plot = candidate
			break
		end
	end
	if not plot then
		PlayerData.release(player)
		player:Kick("This server is full. Please join another one.")
		return
	end
	plot.owner = player
	plot.sign.Text = `{player.DisplayName}'s Giants`

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, name in { "Power", "Cash" } do
		local value = Instance.new("IntValue")
		value.Name = name
		value.Parent = stats
	end
	stats.Parent = player

	local session: Session = {
		player = player,
		data = data,
		plot = plot,
		friends = 0,
		boostUntil = 0,
		speed = Balance.BASE_SPEED,
		sentAt = 0,
		actionAt = 0,
	}
	sessions[player] = session
	sortPen(data)
	drawPen(session)

	if data.lastSeen > 0 then
		local cash = Formulas.offline(income(session), os.time() - data.lastSeen)
		if cash > 0 then
			data.cash += cash
			notify(player, "big", `Welcome back! Your giants earned ${Formulas.short(cash)}`)
		end
	else
		funnel(player, 1, "Joined")
	end
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Humanoid", 10)
		setSpeed(session)
	end)
	setSpeed(session)
	publish(session)
	player:SetAttribute("Plot", plot.index) -- last: tells the client that everything is ready
	refreshFriends()
end

local function leave(player: Player)
	local session = sessions[player]
	if session then
		if session.chase then
			endChase(session)
		end
		session.plot.owner = nil
		session.plot.sign.Text = "Empty pen"
		session.plot.folder:ClearAllChildren()
		sessions[player] = nil
	end
	PlayerData.release(player)
	refreshFriends()
end

-- Loops --------------------------------------------------------------------

local function stepChase(session: Session, root: BasePart?, dt: number)
	local chase, sleeper = session.chase, session.sleeper
	if not chase or not sleeper then
		return
	end
	if not root then
		lose(session, "You fell! The giant went back to sleep.")
		return
	end
	local position = root.Position
	local outcome = Chase.step(chase, position.X, position.Z, session.speed, dt)
	if outcome == "cheat" or outcome == "timeout" then
		endChase(session)
		notify(session.player, "bad", "The giant lost you and went back to sleep.")
	elseif outcome == "caught" then
		lose(session, "GULP! It spat you out.")
		local character = session.player.Character
		if character then
			character:PivotTo(
				CFrame.lookAt(
					session.plot.pad.Position + Vector3.new(0, 4, 8),
					session.plot.pad.Position + Vector3.new(0, 4, 40)
				)
			)
		end
	elseif World.inPlot(session.plot, position) then
		capture(session)
	else
		if outcome == "staggered" then
			notify(session.player, "info", "Shield! Keep running!")
		end
		if os.clock() - session.sentAt > 0.1 and sleeper.model then
			session.sentAt = os.clock()
			sleeper.model:SetAttribute("Target", Vector3.new(chase.x, 0, chase.z))
		end
	end
end

local function train(session: Session, seconds: number)
	local data = session.data
	data.power += Formulas.trainPerSecond(data.shoe, data.rebirths) * seconds
	while Formulas.trophies(data.power) > data.trophies do
		data.trophies += 1
		local cash = Formulas.trophyCash(income(session))
		data.cash += cash
		notify(
			session.player,
			"good",
			`Trophy: {Formulas.short(Formulas.trophyPower(data.trophies))} power!  +${Formulas.short(cash)}`
		)
	end
	setSpeed(session)
end

World.build()
for zone in Catalog.ZONES do
	for index = 1, Balance.GIANTS_PER_ZONE do
		local along = 24 + (index - 1) * (Balance.ZONE_LENGTH - 48) / (Balance.GIANTS_PER_ZONE - 1)
		local side = if index % 2 == 0 then 1 else -1
		local sleeper: Sleeper = {
			zone = zone,
			position = Vector3.new(side * random:NextNumber(8, 30), 0, World.zoneStart(zone) + along),
			giant = { zone = zone, rarity = 1, size = 1, mutation = 1 },
			busy = false,
			bornAt = 0,
		}
		table.insert(sleepers, sleeper)
		fillSleeper(sleeper)
	end
end
remotes.Parent = ReplicatedStorage

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(leave)
for _, player in Players:GetPlayers() do
	task.spawn(join, player)
end

RunService.Heartbeat:Connect(function(dt)
	for _, session in sessions do
		local root = rootOf(session.player)
		if root then
			local now = os.clock()
			for _, pad in World.boosts do
				if now > session.boostUntil and World.onPart(pad, root.Position, 1) then
					session.boostUntil = now + Balance.BOOST_TIME
				end
			end
		end
		setSpeed(session)
		stepChase(session, root, dt)
	end
end)

task.spawn(function()
	while true do
		local seconds = task.wait(Balance.TRAIN_TICK)
		for _, session in sessions do
			local root = rootOf(session.player)
			local training = root ~= nil and not session.chase and World.onPart(session.plot.pad, root.Position, 1)
			session.player:SetAttribute("Training", training)
			if training then
				train(session, seconds)
			end
			session.data.cash += income(session) * seconds
			session.data.lastSeen = os.time()
			publish(session)
		end
	end
end)

-- Never swap a giant that somebody is about to poke
local function someoneNear(position: Vector3): boolean
	for player in sessions do
		local root = rootOf(player)
		if root and (root.Position - position).Magnitude < 70 then
			return true
		end
	end
	return false
end

local stormWas = false
while true do
	task.wait(1)
	local storm = Formulas.event(os.time())
	local started = storm and not stormWas
	if storm ~= stormWas then
		stormWas = storm
		Workspace:SetAttribute("Storm", storm)
	end
	if started then
		for player in sessions do
			notify(player, "big", "GOLDEN STORM! Special giants everywhere!")
		end
	end
	for _, sleeper in sleepers do
		local due = started or os.clock() - sleeper.bornAt > REROLL_AFTER
		if due and not sleeper.busy and not someoneNear(sleeper.position) then
			fillSleeper(sleeper)
		end
	end
end
