--!strict
-- Every number that shapes the game lives here. Change it, then run tests/sim.luau.

local Balance = {}

Balance.MAX_PLAYERS = 6

-- Map, in studs. The lane runs along +Z, the pens sit behind the start line.
Balance.LANE_WIDTH = 96
Balance.LANE_START = 40
Balance.ZONE_LENGTH = 140
Balance.PLOT_SIZE = 32
Balance.PLOT_GAP = 4
Balance.PLOT_Z = -70
Balance.GIANTS_PER_ZONE = 6

-- Running. Speed = BASE + PER_DECADE * log10(1 + power)
Balance.BASE_SPEED = 22
Balance.SPEED_PER_DECADE = 7
Balance.MAX_SPEED = 100

-- The chase
Balance.HEAD_START = 28 -- studs a runner gets while the giant wakes up
Balance.WAKE_MIN = 0.45
Balance.PRESSURE = 0.96 -- even a slow giant keeps up this share of the runner's speed
Balance.TUTORIAL_WAKE = 2
Balance.TUTORIAL_PRESSURE = 0.85 -- the very first giant is slow on purpose
Balance.CATCH_RADIUS = 5
Balance.POKE_RANGE = 16
Balance.CHASE_TIMEOUT = 75
Balance.GIANT_RESPAWN = 6
Balance.BOOST_MULTIPLIER = 1.3
Balance.BOOST_TIME = 1.5
Balance.CONSOLATION_SECONDS = 8 -- seconds of income when a giant gets you
Balance.STAGGER_TIME = 2 -- the shield unlocked by the first rebirth

-- Training
Balance.TRAIN_TICK = 0.5
Balance.TRAIN_PER_SECOND = 2

-- Power trophies: these steps from 100, then ten times each step, and so on. Each pays
Balance.TROPHY_START = 100
Balance.TROPHY_STEPS = { 1, 1.2, 1.5, 2, 2.5, 3, 3.5, 4, 5, 6, 7, 8, 9 }
Balance.TROPHY_SECONDS = 30
Balance.TROPHY_MIN = 20

-- Shoes multiply training. Level 1 is free.
Balance.SHOES = {
	{ name = "Flip Flops", cost = 0, multiplier = 1 },
	{ name = "Sneakers", cost = 35, multiplier = 1.5 },
	{ name = "Runners", cost = 260, multiplier = 2.2 },
	{ name = "Spring Boots", cost = 1200, multiplier = 3.4 },
	{ name = "Turbo Trainers", cost = 5500, multiplier = 5.1 },
	{ name = "Roller Blades", cost = 25000, multiplier = 7.6 },
	{ name = "Rocket Skates", cost = 120000, multiplier = 11 },
	{ name = "Storm Striders", cost = 530000, multiplier = 17 },
	{ name = "Lava Loafers", cost = 2.4e6, multiplier = 26 },
	{ name = "Comet Kicks", cost = 1.1e7, multiplier = 38 },
	{ name = "Nova Boots", cost = 5.2e7, multiplier = 58 },
	{ name = "Galaxy Boots", cost = 2.4e8, multiplier = 86 },
}

-- Pen slots
Balance.START_SLOTS = 6
Balance.MAX_SLOTS = 14
Balance.SLOT_BASE_COST = 200
Balance.SLOT_COST_GROWTH = 3.5
Balance.SELL_SECONDS = 60

-- Coming back
Balance.OFFLINE_RATE = 0.3
Balance.OFFLINE_CAP = 8 * 3600
Balance.OFFLINE_MIN = 120
Balance.CHEST_COOLDOWN = 300
Balance.CHEST_SECONDS = 90
Balance.CHEST_MIN = 50

-- Server event: Golden Storm. Same moment on every server.
Balance.EVENT_PERIOD = 900
Balance.EVENT_LENGTH = 180
Balance.EVENT_MUTATION_BOOST = 5

-- Rebirth
Balance.REBIRTH_POWER = 1.5e5
Balance.REBIRTH_GROWTH = 6
Balance.REBIRTH_BONUS = 0.5

-- Friends on the same server, capped so solo players are never left behind
Balance.FRIEND_BONUS = 0.1
Balance.FRIEND_CAP = 3

-- Index milestones: share of all species -> permanent income bonus
Balance.INDEX_MILESTONES = {
	{ share = 0.1, bonus = 0.05 },
	{ share = 0.25, bonus = 0.1 },
	{ share = 0.5, bonus = 0.2 },
	{ share = 1, bonus = 0.5 },
}

return Balance
