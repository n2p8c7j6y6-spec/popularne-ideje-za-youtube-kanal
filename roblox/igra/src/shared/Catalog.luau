--!strict
-- Zones, species, rarities, sizes and mutations. One table drives rolls, labels and looks.
-- Colors are hex text so that the tests can load this file outside Roblox.

export type Rarity = { name: string, weight: number, income: number, speed: number, color: string }
export type Zone = {
	name: string,
	power: number, -- recommended power
	income: number,
	ground: string,
	accent: string,
	species: { string }, -- one per rarity, common first
}
export type Variant = { name: string, weight: number, income: number }

local Catalog = {}

Catalog.RARITIES = {
	{ name = "Common", weight = 50, income = 1, speed = 1.04, color = "#cdd6e0" },
	{ name = "Uncommon", weight = 27, income = 1.8, speed = 1.06, color = "#5cd65c" },
	{ name = "Rare", weight = 14, income = 3.5, speed = 1.09, color = "#409cff" },
	{ name = "Epic", weight = 6.5, income = 8, speed = 1.13, color = "#b55cff" },
	{ name = "Legendary", weight = 2.1, income = 20, speed = 1.17, color = "#ffb81c" },
	{ name = "Mythic", weight = 0.4, income = 60, speed = 1.22, color = "#ff4081" },
} :: { Rarity }

Catalog.ZONES = {
	{
		name = "Snoring Meadow",
		power = 0,
		income = 1,
		ground = "#76cc54",
		accent = "#ffd654",
		species = { "Mossback", "Clover Lump", "Buttercup Brute", "Haystack Hugo", "Honey Hulk", "King Dandelion" },
	},
	{
		name = "Mushroom Hollow",
		power = 1000,
		income = 5,
		ground = "#966aba",
		accent = "#ff6262",
		species = { "Puffcap", "Sporeling", "Toadstool Tom", "Glowgill", "Truffle Titan", "The Great Morel" },
	},
	{
		name = "Frostbite Ridge",
		power = 6000,
		income = 30,
		ground = "#bae6fa",
		accent = "#5296ff",
		species = { "Snowdrift", "Icicle Ike", "Slushback", "Glacier Gus", "Blizzard Baron", "Aurora Queen" },
	},
	{
		name = "Ember Crater",
		power = 30000,
		income = 200,
		ground = "#5c3c3c",
		accent = "#ff7828",
		species = { "Cinder", "Ashpaw", "Magma Mel", "Obsidian Ox", "Furnace Fred", "Volcanus Rex" },
	},
	{
		name = "Candy Canyon",
		power = 150000,
		income = 1400,
		ground = "#ffb0d6",
		accent = "#82e8dc",
		species = { "Gumdrop", "Toffee Thud", "Jellybelly", "Licorice Lou", "Sundae Smasher", "Emperor Nougat" },
	},
	{
		name = "Starfall Reach",
		power = 600000,
		income = 10000,
		ground = "#302a60",
		accent = "#9678ff",
		species = { "Moonpebble", "Orbit", "Nebula Ned", "Comet Colossus", "Eclipse", "The Last Star" },
	},
} :: { Zone }

Catalog.SIZES = {
	{ name = "", weight = 70, income = 1 },
	{ name = "Big", weight = 20, income = 1.6 },
	{ name = "Huge", weight = 7, income = 2.5 },
	{ name = "Massive", weight = 2.5, income = 5 },
	{ name = "Titan", weight = 0.5, income = 10 },
} :: { Variant }

Catalog.MUTATIONS = {
	{ name = "", weight = 93.4, income = 1 },
	{ name = "Gold", weight = 5, income = 2 },
	{ name = "Crystal", weight = 1.2, income = 4 },
	{ name = "Rainbow", weight = 0.35, income = 8 },
	{ name = "Cosmic", weight = 0.05, income = 15 },
} :: { Variant }

Catalog.SPECIES_COUNT = #Catalog.ZONES * #Catalog.RARITIES

return Catalog
