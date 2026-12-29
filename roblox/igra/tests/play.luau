-- Plays the real server code outside Roblox: joins, pokes, runs home, trains, buys, gets caught.
-- Roblox itself is replaced by small stand-ins, so this does not test physics, the screen or saving.
-- Run from roblox/igra:  lune run tests/play [map.json]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Instance = roblox.Instance

-- Virtual time and scheduler ------------------------------------------------
local now = 1000
local queue = {}
local function resume(thread, ...)
	local ok, err = coroutine.resume(thread, ...)
	if not ok then
		error(debug.traceback(thread, tostring(err)))
	end
end
local task = {}
function task.wait(seconds)
	local started = now
	table.insert(queue, { at = now + math.max(seconds or 0, 1 / 60), thread = coroutine.running() })
	coroutine.yield()
	return now - started
end
function task.spawn(callback, ...)
	local thread = coroutine.create(callback)
	resume(thread, ...)
	return thread
end
function task.delay(seconds, callback, ...)
	local arguments = { ... }
	table.insert(queue, {
		at = now + seconds,
		thread = coroutine.create(function()
			callback(table.unpack(arguments))
		end),
	})
end

-- Signals, one per instance and name ------------------------------------------
local signals = {}
local function signal(key, name)
	signals[key] = signals[key] or {}
	local found = signals[key][name]
	if not found then
		local handlers = {}
		found = {
			Connect = function(_, handler)
				table.insert(handlers, handler)
			end,
			Fire = function(_, ...)
				for _, handler in handlers do
					task.spawn(handler, ...)
				end
			end,
		}
		signals[key][name] = found
	end
	return found
end
local nextId = 0
local function idOf(instance)
	local id = instance:GetAttribute("__id")
	if not id then
		nextId += 1
		id = nextId
		instance:SetAttribute("__id", id)
	end
	return id
end
for class, names in
	{
		Players = { "PlayerAdded", "PlayerRemoving" },
		Player = { "CharacterAdded" },
		ProximityPrompt = { "Triggered" },
		RunService = { "Heartbeat" },
		RemoteEvent = { "OnServerEvent" },
	}
do
	for _, name in names do
		roblox.implementProperty(class, name, function(instance)
			return signal(if class == "Players" or class == "RunService" then class else idOf(instance), name)
		end)
	end
end

local notes = {}
local players = {}
roblox.implementMethod("RemoteEvent", "FireClient", function(_, _, kind, text)
	table.insert(notes, { kind = kind, text = text })
end)
roblox.implementMethod("RunService", "IsStudio", function()
	return true
end)
roblox.implementMethod("Players", "GetPlayers", function()
	return players
end)
roblox.implementMethod("Player", "IsFriendsWithAsync", function()
	return true
end)
roblox.implementMethod("Instance", "WaitForChild", function(self, name)
	return self:FindFirstChild(name)
end)
roblox.implementMethod("AnalyticsService", "LogOnboardingFunnelStepEvent", function() end)
roblox.implementMethod("Model", "GetPivot", function(self)
	return self.PrimaryPart.CFrame
end)
roblox.implementMethod("Model", "PivotTo", function(self, target)
	local pivot = self.PrimaryPart.CFrame
	for _, part in self:GetDescendants() do
		if part:IsA("BasePart") then
			part.CFrame = target * pivot:ToObjectSpace(part.CFrame)
		end
	end
end)

-- The place, with the real module sources ----------------------------------------
local game = Instance.new("DataModel")
local storage = game:GetService("ReplicatedStorage")
local service = game:GetService("ServerScriptService")
local sources = {} -- read up front, because reading a file yields
local function folder(parent, name, directory)
	local item = Instance.new("Folder")
	item.Name = name
	for _, file in fs.readDir(directory) do
		local module = Instance.new("ModuleScript")
		module.Name = string.gsub(string.gsub(file, "%.luau$", ""), "%.server$", "")
		module.Parent = item
		sources[`{name}/{module.Name}`] = fs.readFile(`{directory}/{file}`)
	end
	item.Parent = parent
	return item
end
folder(storage, "Shared", "src/shared")
local serverFolder = folder(service, "Server", "src/server")

local released = {}
local fakeStore = {}
function fakeStore.StartSessionAsync()
	return {
		Data = fakeStore.template,
		AddUserId = function() end,
		Reconcile = function() end,
		IsActive = function()
			return true
		end,
		EndSession = function()
			table.insert(released, true)
		end,
		OnSessionEnd = signal("profile", "OnSessionEnd"),
	}
end
fakeStore.Mock = fakeStore

local loaded = {
	["Server/ProfileStore"] = {
		New = function(_, template)
			fakeStore.template = template
			return fakeStore
		end,
	},
}
local random = 12345
local Random = {}
function Random.new()
	return {
		NextNumber = function(_, low, high)
			random = (random * 48271) % 2147483647
			local value = random / 2147483647
			return if low then low + value * (high - low) else value
		end,
	}
end
local environment
local function run(key, script)
	-- Lune parts have a CFrame but no Position, so Position is rewritten for the test
	local source = string.gsub(sources[key], "part%.Position = ([^\n]+)", "part.CFrame = CFrame.new(%1)")
	for _, name in { "part", "root", "pad" } do
		source = string.gsub(source, `(%f[%w]{name})%.Position`, "%1.CFrame.Position")
	end
	local chunk = luau.load(source, { debugName = key, environment = environment(script) })
	return chunk()
end
local function requireModule(target)
	local key = if type(target) == "string"
		then `Shared/{string.gsub(target, "^%./", "")}`
		else `{target.Parent.Name}/{target.Name}`
	if loaded[key] == nil then
		loaded[key] = run(key, if type(target) == "string" then nil else target)
	end
	return loaded[key]
end
function environment(script)
	return {
		game = game,
		script = script,
		require = requireModule,
		task = task,
		Random = Random,
		Instance = Instance,
		Vector3 = roblox.Vector3,
		Vector2 = roblox.Vector2,
		CFrame = roblox.CFrame,
		Color3 = roblox.Color3,
		UDim2 = roblox.UDim2,
		UDim = roblox.UDim,
		Enum = roblox.Enum,
		os = {
			clock = function()
				return now
			end,
			time = function()
				return math.floor(now) + 300
			end,
		},
	}
end

local failures = 0
local function check(name, ok, detail)
	print((if ok then "PASS  " else "FAIL  ") .. name .. (if detail then `   {detail}` else ""))
	if not ok then
		failures += 1
	end
end

local Balance = requireModule("./Balance")
local Formulas = requireModule("./Formulas")
task.spawn(function()
	run("Server/Main", serverFolder:FindFirstChild("Main"))
end)
local World = loaded["Server/World"]
local workspace = game:GetService("Workspace")
local map = workspace:FindFirstChild("Map")
check("map is built", map ~= nil, map and `{#map:GetDescendants()} objects`)

local function step(dt)
	now += dt
	local due = {}
	for index = #queue, 1, -1 do
		if queue[index].at <= now then
			table.insert(due, table.remove(queue, index).thread)
		end
	end
	for _, thread in due do
		resume(thread)
	end
	signal("RunService", "Heartbeat"):Fire(dt)
end

-- A player ---------------------------------------------------------------------
local Vector3 = roblox.Vector3
local player = Instance.new("Player")
player.Name = "Tester"
player.Parent = game:GetService("Players")
player.DisplayName = "Tester"
player.UserId = 1
local character = Instance.new("Model")
local root = Instance.new("Part")
root.Name = "HumanoidRootPart"
root.CFrame = roblox.CFrame.new(0, 3, -14)
root.Parent = character
character.PrimaryPart = root
local humanoid = Instance.new("Humanoid")
humanoid.Health = 100
humanoid.Parent = character
character.Parent = workspace
player.Character = character
table.insert(players, player)
signal("Players", "PlayerAdded"):Fire(player)
check("player gets a pen", player:GetAttribute("Plot") == 1)
check("one giant earns from the first second", player:GetAttribute("Income") == 1)

local FRAME = 1 / 30
local function walk(target, stop)
	local seconds = 0
	while seconds < 60 do
		local offset = Vector3.new(target.X - root.CFrame.Position.X, 0, target.Z - root.CFrame.Position.Z)
		local distance = math.min(humanoid.WalkSpeed * FRAME, offset.Magnitude)
		if offset.Magnitude < 1 or (stop and stop()) then
			return seconds
		end
		root.CFrame = roblox.CFrame.new(root.CFrame.Position + offset.Unit * distance)
		step(FRAME)
		seconds += FRAME
	end
	return seconds
end
local function rest(seconds)
	for _ = 1, seconds / FRAME do
		step(FRAME)
	end
end
local function sleeper(zone, wanted)
	local best
	for _, model in World.giants:GetChildren() do
		if model:GetAttribute("Zone") == zone and model:GetAttribute("Asleep") and (not wanted or wanted(model)) then
			local at = model.PrimaryPart.CFrame.Position
			if not best or at.Z < best.PrimaryPart.CFrame.Position.Z then
				best = model
			end
		end
	end
	return best
end
local function poke(model)
	signal(idOf(model.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")), "Triggered"):Fire(player)
end
local function chasing()
	return player:GetAttribute("Chasing") == true
end
local plot = World.plots[1]
local home = plot.center

poke(sleeper(1))
check("poking from far away does nothing", not chasing())

local joined = now
local target = sleeper(1)
walk(target.PrimaryPart.CFrame.Position - Vector3.new(0, 0, 9))
poke(target)
check("poke wakes the giant", chasing())
walk(home, function()
	return not chasing()
end)
check(
	"first giant is trapped",
	player:GetAttribute("Captures") == 1,
	string.format("%.0f s after joining", now - joined)
)
check("pen shows two giants", #plot.folder:GetChildren() == 2)

walk(plot.pad.CFrame.Position)
rest(20)
check("training raises power", player:GetAttribute("Power") > 35, `{player:GetAttribute("Power")}`)
check("power raises speed", humanoid.WalkSpeed > Balance.BASE_SPEED + 5, string.format("%.1f", humanoid.WalkSpeed))
local remote = storage:FindFirstChild("Remotes"):FindFirstChild("Action")
local function ask(name)
	signal(idOf(remote), "OnServerEvent"):Fire(player, name)
	rest(0.2)
end
ask("shoe")
check("shoes can be bought", player:GetAttribute("Shoe") == 2)
ask("chest")
local cash = player:GetAttribute("Cash")
ask("chest")
check("chest opens once", player:GetAttribute("Cash") - cash < 10)
ask("rebirth")
ask("nonsense")
signal(idOf(remote), "OnServerEvent"):Fire(player, { 1 })
check("early rebirth and bad requests are refused", player:GetAttribute("Rebirths") == 0)

-- Standing still must lose
rest(8)
target = sleeper(1)
walk(target.PrimaryPart.CFrame.Position - Vector3.new(0, 0, 9))
poke(target)
rest(6)
check("standing still gets you caught", not chasing() and player:GetAttribute("Captures") == 1)
check("caught players land at their pad", (root.CFrame.Position - plot.pad.CFrame.Position).Magnitude < 14)

-- Teleporting home must not pay
rest(8)
target = sleeper(1)
walk(target.PrimaryPart.CFrame.Position - Vector3.new(0, 0, 9))
poke(target)
rest(0.5)
root.CFrame = roblox.CFrame.new(home + Vector3.new(0, 3, 0))
rest(0.5)
check("teleporting home does not count", not chasing() and player:GetAttribute("Captures") == 1)

-- Play on for ten minutes: train, hunt, buy
local finish = now + 600
while now < finish do
	walk(plot.pad.CFrame.Position)
	rest(15)
	ask("shoe")
	ask("slot")
	target = sleeper(1)
	if target then
		walk(target.PrimaryPart.CFrame.Position - Vector3.new(0, 0, 9))
		poke(target)
		walk(home, function()
			return not chasing()
		end)
	end
end
check(
	"ten more minutes run without errors",
	player:GetAttribute("Captures") > 8,
	`{player:GetAttribute("Captures")} giants, ${Formulas.short(player:GetAttribute("Income"))}/s, {Formulas.short(
		player:GetAttribute("Power")
	)} power`
)
check("pen never holds more than its slots", player:GetAttribute("Pen") <= player:GetAttribute("Slots"))

-- Optional picture data: the map in the middle of a chase
if process.args[1] then
	rest(8)
	target = sleeper(2)
	walk(target.PrimaryPart.CFrame.Position - Vector3.new(0, 0, 9))
	poke(target)
	local stopAt = now + 1.6
	walk(home, function()
		return now > stopAt
	end)
	local at = target:GetAttribute("Target")
	local height = target.PrimaryPart.CFrame.Position.Y
	-- Lune's CFrame.lookAt points backwards, so the turn is worked out here
	local turn = math.atan2(at.X - root.CFrame.Position.X, at.Z - root.CFrame.Position.Z)
	target:PivotTo(roblox.CFrame.new(at.X, height, at.Z) * roblox.CFrame.Angles(0, turn, 0))
	local parts = {}
	for _, part in map:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local components = { part.CFrame:GetComponents() }
			table.insert(parts, {
				c = components,
				s = { part.Size.X, part.Size.Y, part.Size.Z },
				k = { part.Color.R, part.Color.G, part.Color.B },
				b = part.Shape == roblox.Enum.PartType.Ball,
				n = part.Material == roblox.Enum.Material.Neon,
			})
		end
	end
	local labels = {}
	for _, item in map:GetDescendants() do
		if item:IsA("TextLabel") and item.Parent:IsA("SurfaceGui") then
			local part = item.Parent.Parent
			table.insert(labels, {
				t = item.Text,
				p = { part.CFrame.Position.X, part.CFrame.Position.Y, part.CFrame.Position.Z },
				s = { part.Size.X, part.Size.Y, part.Size.Z },
				f = item.Parent.Face.Name,
			})
		elseif item:IsA("TextLabel") and item.Parent:IsA("BillboardGui") and item.Visible then
			local billboard = item.Parent
			local at = billboard.Parent.CFrame.Position + billboard.StudsOffsetWorldSpace
			local drop = (item.Position.Y.Scale + item.Size.Y.Scale / 2 - 0.5) * billboard.Size.Y.Scale
			table.insert(labels, {
				t = item.Text,
				p = { at.X, at.Y - drop, at.Z },
				s = { billboard.Size.X.Scale, 2, 0 },
				f = "Billboard",
				k = item.TextColor3:ToHex(),
			})
		end
	end
	fs.writeFile(
		process.args[1],
		serde.encode("json", {
			parts = parts,
			labels = labels,
			player = { root.CFrame.Position.X, root.CFrame.Position.Z },
			home = { home.X, home.Z },
		})
	)
end

signal("Players", "PlayerRemoving"):Fire(player)
check("leaving saves and frees the pen", #released == 1 and plot.owner == nil)
if failures > 0 then
	error(`{failures} checks failed`)
end
process.exit(0)
