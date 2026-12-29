--!strict
-- One chase, as plain numbers on the ground plane. The server steps it, the tests replay it.

local Balance = require("./Balance")

export type Chase = {
	x: number,
	z: number,
	speed: number,
	wake: number, -- seconds until the giant starts (or restarts) running
	shield: boolean,
	reach: number, -- how close the giant must get
	age: number,
	lastX: number,
	lastZ: number,
	travelled: number,
	allowed: number,
}
export type Outcome = "running" | "caught" | "staggered" | "timeout" | "cheat"

local Chase = {}

local CHEAT_MARGIN = 1.3
local CHEAT_SLACK = 35 -- studs, covers lag spikes

function Chase.new(
	x: number,
	z: number,
	speed: number,
	wake: number,
	shield: boolean,
	reach: number,
	px: number,
	pz: number
): Chase
	return {
		x = x,
		z = z,
		speed = speed,
		wake = wake,
		shield = shield,
		reach = reach,
		age = 0,
		lastX = px,
		lastZ = pz,
		travelled = 0,
		allowed = 0,
	}
end

-- px, pz: where the runner is now. runSpeed: the speed the server gave the runner.
function Chase.step(chase: Chase, px: number, pz: number, runSpeed: number, dt: number): Outcome
	chase.age += dt
	chase.travelled += math.sqrt((px - chase.lastX) ^ 2 + (pz - chase.lastZ) ^ 2)
	chase.allowed += runSpeed * CHEAT_MARGIN * dt
	chase.lastX, chase.lastZ = px, pz
	if chase.travelled > chase.allowed + CHEAT_SLACK then
		return "cheat"
	end
	if chase.age > Balance.CHASE_TIMEOUT then
		return "timeout"
	end
	if chase.wake > 0 then
		chase.wake -= dt
		return "running"
	end

	local dx, dz = px - chase.x, pz - chase.z
	local distance = math.sqrt(dx * dx + dz * dz)
	local move = math.min(chase.speed * dt, distance)
	if distance > 0 then
		chase.x += dx / distance * move
		chase.z += dz / distance * move
	end
	if distance - move > chase.reach then
		return "running"
	end
	if chase.shield then
		chase.shield = false
		chase.wake = Balance.STAGGER_TIME
		return "staggered"
	end
	return "caught"
end

return Chase
