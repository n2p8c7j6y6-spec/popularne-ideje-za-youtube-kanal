--!strict
-- Saved data. Session locking and autosave come from ProfileStore.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Balance)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local ProfileStore = require(script.Parent.ProfileStore) :: any

export type Data = {
	version: number,
	power: number,
	cash: number,
	shoe: number,
	slots: number,
	rebirths: number,
	trophies: number,
	pen: { Formulas.Giant },
	index: { [string]: boolean },
	captures: number,
	lastSeen: number,
	chestAt: number,
}

local TEMPLATE: Data = {
	version = 1,
	power = 0,
	cash = 0,
	shoe = 1,
	slots = Balance.START_SLOTS,
	rebirths = 0,
	trophies = 0,
	-- One giant already earns when a new player spawns
	pen = { { zone = 1, rarity = 1, size = 1, mutation = 1 } },
	index = { ["1-1"] = true },
	captures = 0,
	lastSeen = 0,
	chestAt = 0,
}

local PlayerData = {}

local store = ProfileStore.New("PlayerData", TEMPLATE)
if RunService:IsStudio() then
	-- Studio tests never touch real saves
	store = store.Mock
end

local profiles: { [Player]: any } = {}

local function clean(data: Data)
	for index = #data.pen, 1, -1 do
		if not Formulas.isGiant(data.pen[index]) then
			table.remove(data.pen, index)
		end
	end
	data.shoe = math.clamp(data.shoe, 1, #Balance.SHOES)
	data.slots = math.clamp(data.slots, Balance.START_SLOTS, Balance.MAX_SLOTS)
end

-- Yields. Returns nil when the save could not be opened; the player is kicked then.
function PlayerData.load(player: Player): Data?
	local profile = store:StartSessionAsync(`User_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if not profile then
		player:Kick("Your save could not be loaded. Please join again in a minute.")
		return nil
	end
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	clean(profile.Data)
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Your save was opened on another server. Please join again.")
	end)
	if player.Parent ~= Players then
		profile:EndSession()
		return nil
	end
	profiles[player] = profile
	return profile.Data
end

function PlayerData.get(player: Player): Data?
	local profile = profiles[player]
	return if profile and profile:IsActive() then profile.Data else nil
end

function PlayerData.release(player: Player)
	local profile = profiles[player]
	if profile then
		profile.Data.lastSeen = os.time()
		profile:EndSession()
		profiles[player] = nil
	end
end

return PlayerData
