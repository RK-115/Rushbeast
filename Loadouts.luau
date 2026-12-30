--!strict
-- Loadout unlocks and stat modifiers. Pure Luau: the server owns the profile and selection.
local L = {}

export type Stats = { key: string, speedBonus: number, radiusBonus: number, dashPenalty: number }

local COLLECTOR_FINISHES = 3
local SPRINTER_HYBRIDS = 5

-- speedBonus is studs/s before the ordinary cap, radiusBonus is studs, dashPenalty is added cooldown seconds.
local LOADOUTS: { [string]: Stats } = {
	Explorer = { key = "Explorer", speedBonus = 0, radiusBonus = 0, dashPenalty = 0 },
	Collector = { key = "Collector", speedBonus = 0, radiusBonus = 2, dashPenalty = 0.4 },
	Sprinter = { key = "Sprinter", speedBonus = 3, radiusBonus = -1, dashPenalty = 0 },
}

-- Malformed, fractional and non-finite counts are treated as zero.
local function finishCount(profile: any): number
	local n = if type(profile) == "table" then profile.finishes else nil
	return if type(n) == "number" and n % 1 == 0 then n else 0
end

-- Counts only names listed in Course.hybrids, so first forms and unknown names never count.
local function hybridCount(profile: any, M: any): number
	if type(profile) ~= "table" or type(profile.known) ~= "table" then return 0 end
	if type(M) ~= "table" or type(M.hybrids) ~= "table" then return 0 end
	local count = 0
	for _, row in ipairs(M.hybrids) do
		for _, name in ipairs(row) do
			if profile.known[name] == true then count += 1 end
		end
	end
	return count
end

-- Pass Course as M to evaluate Sprinter. Without it Sprinter stays locked.
function L.unlocked(profile: any, key: any, M: any?): boolean
	if key == "Explorer" then return true end
	if key == "Collector" then return finishCount(profile) >= COLLECTOR_FINISHES end
	if key == "Sprinter" then return hybridCount(profile, M) >= SPRINTER_HYBRIDS end
	return false
end

-- Locked or invalid requests return Explorer. Each call returns a new table.
function L.stats(profile: any, key: any, M: any?): Stats
	local source = LOADOUTS[if L.unlocked(profile, key, M) then key else "Explorer"]
	return {
		key = source.key,
		speedBonus = source.speedBonus,
		radiusBonus = source.radiusBonus,
		dashPenalty = source.dashPenalty,
	}
end

function L.test(M: any): boolean
	local function fresh(finishes: any): any
		return { finishes = finishes, known = {} }
	end
	local function expect(stats: Stats, key: string, speed: number, radius: number, dash: number)
		assert(stats.key == key, "expected " .. key .. ", got " .. stats.key)
		assert(stats.speedBonus == speed and stats.radiusBonus == radius and stats.dashPenalty == dash, key .. " stats")
	end

	-- Explorer is the default for a new player.
	local new = fresh(0)
	assert(L.unlocked(new, "Explorer", M), "explorer default")
	expect(L.stats(new, "Explorer", M), "Explorer", 0, 0, 0)
	expect(L.stats(new, "Collector", M), "Explorer", 0, 0, 0)
	expect(L.stats(new, "Sprinter", M), "Explorer", 0, 0, 0)

	-- Collector opens on the third finish and does not need Course.
	for finishes = 0, 5 do
		assert(L.unlocked(fresh(finishes), "Collector") == (finishes >= 3), "collector threshold")
	end
	expect(L.stats(fresh(3), "Collector", M), "Collector", 0, 2, 0.4)
	assert(not L.unlocked(fresh(100), "Sprinter", M), "finishes do not unlock sprinter")

	-- Sprinter opens on the fifth valid hybrid. First forms and bad entries do not count.
	local racer = fresh(0)
	for _, name in ipairs(M.forms) do
		racer.known[name] = true
	end
	for i = 1, 10 do
		racer.known["Fake " .. i] = true
	end
	assert(not L.unlocked(racer, "Sprinter", M), "only hybrids count")
	local found = 0
	for _, row in ipairs(M.hybrids) do
		for _, name in ipairs(row) do
			racer.known[name] = "yes"
			assert(L.unlocked(racer, "Sprinter", M) == (found >= 5), "non-true discovery ignored")
			racer.known[name] = true
			found += 1
			assert(L.unlocked(racer, "Sprinter", M) == (found >= 5), "sprinter threshold")
		end
	end
	assert(found == 9, "course lists nine hybrids")
	expect(L.stats(racer, "Sprinter", M), "Sprinter", 3, -1, 0)
	assert(not L.unlocked(racer, "Collector", M), "hybrids do not unlock collector")
	assert(not L.unlocked(racer, "Sprinter"), "sprinter locked without course")
	expect(L.stats(racer, "Sprinter"), "Explorer", 0, 0, 0)

	-- Invalid keys are refused even on a fully unlocked profile.
	racer.finishes = 3
	local badKeys: { any } = { "", "explorer", "SPRINTER", "Turbo", 1, 0 / 0, true, {} }
	for _, key in ipairs(badKeys) do
		assert(not L.unlocked(racer, key, M), "invalid key")
		expect(L.stats(racer, key, M), "Explorer", 0, 0, 0)
	end
	assert(not L.unlocked(racer, nil, M), "nil key")
	expect(L.stats(racer, nil, M), "Explorer", 0, 0, 0)

	-- Corrupt profiles never unlock anything or raise errors.
	local badCounts: { any } = { 0 / 0, math.huge, -3, 3.5, "3", {} }
	for _, count in ipairs(badCounts) do
		assert(not L.unlocked(fresh(count), "Collector", M), "invalid finishes")
	end
	local badProfiles: { any } = { 7, "x", {}, { finishes = 0, known = 7 } }
	for _, profile in ipairs(badProfiles) do
		assert(not L.unlocked(profile, "Collector", M) and not L.unlocked(profile, "Sprinter", M), "invalid profile")
		expect(L.stats(profile, "Sprinter", M), "Explorer", 0, 0, 0)
	end
	expect(L.stats(nil, "Collector", M), "Explorer", 0, 0, 0)

	-- Editing a result must not change later results.
	local edited = L.stats(racer, "Sprinter", M)
	edited.speedBonus = 999
	expect(L.stats(racer, "Sprinter", M), "Sprinter", 3, -1, 0)
	return true
end

return L
