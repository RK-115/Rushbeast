--!strict
-- Rushbeast Progression: pure session-state economy rules, no Roblox dependencies.

export type Profile = {
	coins: number,
	known: { [string]: boolean },
	finishes: number,
	best: number,
	lifetime: number,
}

local P = {}

local DISCOVERY_COINS = 20
local LAP_COINS = 40
local ENERGY_PER_COIN = 4
local ENERGY_COIN_CAP = 50
local BEGINNER_LIFETIME = 60

-- Non-finite or negative input counts as zero.
local function clean(n: number): number
	if type(n) ~= "number" or n ~= n or n < 0 or n == math.huge then return 0 end
	return n
end

local function pay(profile: Profile, amount: number): number
	profile.coins += amount
	profile.lifetime += amount
	return amount
end

function P.new(): Profile
	return { coins = 0, known = {}, finishes = 0, best = 0, lifetime = 0 }
end

function P.discover(profile: Profile, formName: string): number
	if type(formName) ~= "string" or formName == "" or profile.known[formName] then return 0 end
	profile.known[formName] = true
	return pay(profile, DISCOVERY_COINS)
end

-- lapNumber is 1-based; only the next unfinished lap pays, so repeats and skips return 0.
function P.finish(profile: Profile, energy: number, score: number, lapNumber: number): number
	if lapNumber ~= profile.finishes + 1 then return 0 end
	profile.finishes = lapNumber
	profile.best = math.max(profile.best, clean(score))
	local amount = LAP_COINS + math.min(ENERGY_COIN_CAP, math.floor(clean(energy) / ENERGY_PER_COIN))
	if lapNumber == 1 then -- one-time top-up to 60 lifetime coins
		amount = math.max(amount, BEGINNER_LIFETIME - profile.lifetime)
	end
	return pay(profile, amount)
end

function P.mult(chain: number): number
	return if chain >= 25 then 2 elseif chain >= 10 then 1.5 else 1
end

return P
