-- Economy check. Run from roblox/igra:  lune run tests/sim
local Balance = require("../src/shared/Balance")
local Catalog = require("../src/shared/Catalog")
local Chase = require("../src/shared/Chase")
local Formulas = require("../src/shared/Formulas")

local function median(list)
	table.sort(list)
	return list[math.ceil(#list / 2)] or math.huge
end

-- sessions: list of { play seconds, seconds away afterwards }
local function play(seed, policy, sessions)
	local rng = Random and Random.new(seed)
	local state = seed
	local function random()
		if rng then
			return rng:NextNumber()
		end
		state = (state * 48271) % 2147483647
		return state / 2147483647
	end
	for _ = 1, 8 do
		random()
	end

	local s = {
		t = 0,
		power = 0,
		cash = 0,
		shoe = 1,
		slots = Balance.START_SLOTS,
		pen = {},
		index = {},
		found = 0,
		trophies = 0,
	}
	local log = { zone = {}, firstBuy = nil, longestGap = 0, last = 0, tries = 0, caught = 0 }
	table.insert(s.pen, Formulas.income({ zone = 1, rarity = 1, size = 1, mutation = 1 }))

	local function income()
		local sum = 0
		for _, value in s.pen do
			sum += value
		end
		return sum * Formulas.incomeMultiplier(0, s.found, 0)
	end
	local function milestone()
		if s.t - log.last > log.longestGap then
			log.longestGap = s.t - log.last
			log.gapEnd = s.t
		end
		log.last = s.t
	end
	local function pass(seconds)
		s.t += seconds
		s.cash += income() * seconds
	end
	local function train(seconds)
		s.power += Formulas.trainPerSecond(s.shoe, 0) * seconds
		pass(seconds)
		while Formulas.trophies(s.power) > s.trophies do
			s.trophies += 1
			s.cash += Formulas.trophyCash(income())
			milestone()
		end
	end
	local function shop()
		while Balance.SHOES[s.shoe + 1] and s.cash >= Balance.SHOES[s.shoe + 1].cost do
			s.cash -= Balance.SHOES[s.shoe + 1].cost
			s.shoe += 1
			log.firstBuy = log.firstBuy or s.t
			milestone()
		end
		if s.slots < Balance.MAX_SLOTS and #s.pen >= s.slots and s.cash >= Formulas.slotCost(s.slots) then
			s.cash -= Formulas.slotCost(s.slots)
			s.slots += 1
			milestone()
		end
	end
	local function hunt()
		local speed = Formulas.speed(s.power)
		-- go to the furthest zone where a common giant can be outrun
		local zone = 1
		for index in Catalog.ZONES do
			local distance = Balance.LANE_START + (index - 0.5) * Balance.ZONE_LENGTH - Balance.PLOT_Z
			local common = { zone = index, rarity = 1, size = 1, mutation = 1 }
			if Formulas.escapes(speed, Formulas.giantSpeed(common), distance, Formulas.wakeTime(index)) then
				zone = index
			end
		end
		local distance = Balance.LANE_START + (zone - 0.5) * Balance.ZONE_LENGTH - Balance.PLOT_Z
		-- the zone shows several sleeping giants: pick the best one that can be outrun
		local best
		for _ = 1, Balance.GIANTS_PER_ZONE do
			local giant = Formulas.roll(zone, random)
			if Formulas.escapes(speed, Formulas.giantSpeed(giant), distance, Formulas.wakeTime(zone)) then
				if not best or Formulas.income(giant) > Formulas.income(best) then
					best = giant
				end
			end
		end
		pass(2 * distance / speed + 4)
		if not best then
			return
		end
		log.tries += 1
		if random() < 0.12 then -- human mistakes
			return
		end
		log.caught += 1
		if not log.zone[zone] then
			log.zone[zone] = s.t
			milestone()
		end
		local key = Formulas.speciesKey(best)
		if not s.index[key] then
			s.index[key] = true
			s.found += 1
			milestone()
		end
		local value = Formulas.income(best)
		table.insert(s.pen, value)
		if #s.pen > s.slots then
			table.sort(s.pen, function(a, b)
				return a > b
			end)
			local worst = table.remove(s.pen)
			s.cash += worst * Balance.SELL_SECONDS
		end
	end

	for _, session in sessions do
		local finish = s.t + session[1]
		while s.t < finish do
			if policy == "idle" then
				train(20)
			else
				hunt()
				shop()
				train(20)
			end
			shop()
		end
		s.cash += Formulas.offline(income(), session[2])
	end
	return s, log, income()
end

local failures = 0
local function check(label, ok, detail)
	print((if ok then "PASS  " else "FAIL  ") .. label .. "   " .. detail)
	if not ok then
		failures += 1
	end
end

local RUNS = 200
local zoneTimes, buys, gaps, activeIncome, casualIncome, idleIncome = {}, {}, {}, {}, {}, {}
for index in Catalog.ZONES do
	zoneTimes[index] = {}
end
for seed = 1, RUNS do
	local _, long = play(seed * 7919, "active", { { 12 * 3600, 0 } })
	for index in Catalog.ZONES do
		table.insert(zoneTimes[index], long.zone[index] or math.huge)
	end
	local _, hour, incomeA = play(seed * 7919, "active", { { 3600, 0 } })
	table.insert(buys, hour.firstBuy or math.huge)
	table.insert(gaps, hour.longestGap)
	table.insert(activeIncome, incomeA)
	local week = {}
	for _ = 1, 6 do
		table.insert(week, { 600, 85800 })
	end
	local _, _, incomeC = play(seed * 104729, "casual", week)
	table.insert(casualIncome, incomeC)
	local _, _, incomeI = play(seed * 1299709, "idle", { { 3600, 0 } })
	table.insert(idleIncome, incomeI)
end

print("Median time to first catch per zone (minutes of play):")
for index, zone in Catalog.ZONES do
	print(string.format("  %d %-18s %.1f", index, zone.name, median(zoneTimes[index]) / 60))
end
local z2 = median(zoneTimes[2]) / 60
local last = median(zoneTimes[#Catalog.ZONES]) / 3600
check("first shoes within 60 s", median(buys) <= 60, string.format("%.0f s", median(buys)))
-- Roblox measures early exits between 61 and 180 s, so the second zone should open around then
check("zone 2 after 1.5-4 min", z2 >= 1.5 and z2 <= 4, string.format("%.1f min", z2))
check("last zone after 4-9 h", last >= 4 and last <= 9, string.format("%.1f h", last))
check("no gap over 6 min in hour one", median(gaps) <= 360, string.format("%.1f min", median(gaps) / 60))
for index = 2, #Catalog.ZONES do
	check(`zone {index} comes after zone {index - 1}`, median(zoneTimes[index]) > median(zoneTimes[index - 1]), "")
end
check(
	"1 h idle earns less than 6 x 10 min of play",
	median(idleIncome) < median(casualIncome),
	`{Formulas.short(median(idleIncome))}/s against {Formulas.short(median(casualIncome))}/s`
)
-- How close is the escape? Runs one straight chase per zone at the recommended power.
local function gapAtHome(zone, rarity, power)
	local runner = Formulas.speed(power)
	local from = Balance.LANE_START + (zone - 0.5) * Balance.ZONE_LENGTH
	local home = Balance.PLOT_Z + Balance.PLOT_SIZE / 2
	local giant = { zone = zone, rarity = rarity, size = 1, mutation = 1 }
	local chase = Chase.new(0, from, Formulas.chaseSpeed(giant, runner), Formulas.wakeTime(zone), false, 5, 0, from - 9)
	local z = from - 9
	while z > home do
		z -= runner / 60
		if Chase.step(chase, 0, z, runner, 1 / 60) ~= "running" then
			return 0
		end
	end
	return math.abs(chase.z - z)
end
for zone, info in Catalog.ZONES do
	local common, mythic = gapAtHome(zone, 1, info.power), gapAtHome(zone, 6, info.power)
	check(
		`zone {zone} is a narrow escape`,
		common > 5 and common <= 40 and (zone == 1 or mythic == 0), -- the first zone forgives everything
		string.format("common ends %.0f studs behind you", common)
	)
	local strong = gapAtHome(zone, 6, math.max(info.power * 60, 300))
	check(`zone {zone} mythic can be beaten later`, strong > 0, string.format("%.0f studs", strong))
end
if failures > 0 then
	error(`{failures} checks failed`)
end
