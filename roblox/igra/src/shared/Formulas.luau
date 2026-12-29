--!strict
-- Pure rules, no Roblox services. The server, the client and the tests all use these.

local Balance = require("./Balance")
local Catalog = require("./Catalog")

-- zone, rarity, size, mutation: indexes into Catalog
export type Giant = { zone: number, rarity: number, size: number, mutation: number }

local Formulas = {}

function Formulas.speed(power: number): number
	local raw = Balance.BASE_SPEED + Balance.SPEED_PER_DECADE * math.log10(1 + math.max(power, 0))
	return math.min(raw, Balance.MAX_SPEED)
end

function Formulas.giantSpeed(giant: Giant): number
	return Formulas.speed(Catalog.ZONES[giant.zone].power) * Catalog.RARITIES[giant.rarity].speed
end

-- Fast zones wake faster, so the giant is always close behind.
function Formulas.wakeTime(zone: number): number
	return math.max(Balance.WAKE_MIN, Balance.HEAD_START / Formulas.speed(Catalog.ZONES[zone].power))
end

function Formulas.chaseSpeed(giant: Giant, runnerSpeed: number): number
	return math.max(Formulas.giantSpeed(giant), runnerSpeed * Balance.PRESSURE)
end

function Formulas.income(giant: Giant): number
	return Catalog.ZONES[giant.zone].income
		* Catalog.RARITIES[giant.rarity].income
		* Catalog.SIZES[giant.size].income
		* Catalog.MUTATIONS[giant.mutation].income
end

-- Would a runner make it home in a straight line without boosts?
function Formulas.escapes(playerSpeed: number, giantSpeed: number, distance: number, wake: number): boolean
	return distance / playerSpeed <= wake + (distance - Balance.CATCH_RADIUS) / giantSpeed
end

local function pick(list: { any }, roll: number, boost: number): number
	local total = 0
	for index, entry in list do
		total += if index > 1 then entry.weight * boost else entry.weight
	end
	local left = roll * total
	for index, entry in list do
		left -= if index > 1 then entry.weight * boost else entry.weight
		if left < 0 then
			return index
		end
	end
	return 1
end

-- random returns a number in [0, 1)
function Formulas.roll(zone: number, random: () -> number, mutationBoost: number?): Giant
	return {
		zone = zone,
		rarity = pick(Catalog.RARITIES, random(), 1),
		size = pick(Catalog.SIZES, random(), 1),
		mutation = pick(Catalog.MUTATIONS, random(), mutationBoost or 1),
	}
end

function Formulas.isGiant(value: any): boolean
	if type(value) ~= "table" then
		return false
	end
	return Catalog.ZONES[value.zone] ~= nil
		and Catalog.RARITIES[value.rarity] ~= nil
		and Catalog.SIZES[value.size] ~= nil
		and Catalog.MUTATIONS[value.mutation] ~= nil
end

function Formulas.name(giant: Giant): string
	local words = {}
	for _, word in
		{
			Catalog.MUTATIONS[giant.mutation].name,
			Catalog.SIZES[giant.size].name,
			Catalog.ZONES[giant.zone].species[giant.rarity],
		}
	do
		if word ~= "" then
			table.insert(words, word)
		end
	end
	return table.concat(words, " ")
end

function Formulas.speciesKey(giant: Giant): string
	return `{giant.zone}-{giant.rarity}`
end

function Formulas.trainPerSecond(shoe: number, rebirths: number): number
	return Balance.TRAIN_PER_SECOND * Balance.SHOES[shoe].multiplier * (1 + rebirths * Balance.REBIRTH_BONUS)
end

-- Number of power trophies reached
function Formulas.trophies(power: number): number
	local count, base = 0, Balance.TROPHY_START
	while true do
		for _, step in Balance.TROPHY_STEPS do
			if power < base * step then
				return count
			end
			count += 1
		end
		base *= 10
	end
end

function Formulas.trophyPower(index: number): number
	local steps = Balance.TROPHY_STEPS
	return Balance.TROPHY_START * 10 ^ ((index - 1) // #steps) * steps[(index - 1) % #steps + 1]
end

function Formulas.trophyCash(incomePerSecond: number): number
	return math.max(Balance.TROPHY_MIN, incomePerSecond * Balance.TROPHY_SECONDS)
end

function Formulas.slotCost(slots: number): number
	return Balance.SLOT_BASE_COST * Balance.SLOT_COST_GROWTH ^ (slots - Balance.START_SLOTS)
end

function Formulas.rebirthPower(rebirths: number): number
	return Balance.REBIRTH_POWER * Balance.REBIRTH_GROWTH ^ rebirths
end

function Formulas.indexBonus(found: number): number
	local bonus = 0
	for _, milestone in Balance.INDEX_MILESTONES do
		if found >= math.ceil(milestone.share * Catalog.SPECIES_COUNT) then
			bonus = milestone.bonus
		end
	end
	return bonus
end

function Formulas.incomeMultiplier(rebirths: number, indexFound: number, friends: number): number
	return (1 + rebirths * Balance.REBIRTH_BONUS)
		* (1 + Formulas.indexBonus(indexFound))
		* (1 + math.min(friends, Balance.FRIEND_CAP) * Balance.FRIEND_BONUS)
end

function Formulas.offline(incomePerSecond: number, secondsAway: number): number
	if secondsAway < Balance.OFFLINE_MIN then
		return 0
	end
	return incomePerSecond * math.min(secondsAway, Balance.OFFLINE_CAP) * Balance.OFFLINE_RATE
end

-- Returns whether the Golden Storm is on, and the seconds until that changes.
function Formulas.event(now: number): (boolean, number)
	local phase = now % Balance.EVENT_PERIOD
	if phase < Balance.EVENT_LENGTH then
		return true, Balance.EVENT_LENGTH - phase
	end
	return false, Balance.EVENT_PERIOD - phase
end

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No" }

function Formulas.short(value: number): string
	if value < 1000 then
		return if value < 10 and value % 1 >= 0.05 then string.format("%.1f", value) else tostring(math.floor(value))
	end
	local tier = math.min(math.floor(math.log10(value) / 3), #SUFFIXES - 1)
	local scaled = value / 1000 ^ tier
	-- log10 can land just under a power of 1000
	if scaled >= 1000 and tier < #SUFFIXES - 1 then
		tier += 1
		scaled /= 1000
	end
	local text = if scaled < 10
		then string.format("%.2f", math.floor(scaled * 100) / 100)
		elseif scaled < 100 then string.format("%.1f", math.floor(scaled * 10) / 10)
		else string.format("%d", math.floor(scaled))
	if string.find(text, "%.") then
		text = string.gsub(string.gsub(text, "0+$", ""), "%.$", "")
	end
	return text .. SUFFIXES[tier + 1]
end

return Formulas
