--!strict
-- Daily contracts: three of six goals per UTC day, each paying once. Pure Luau.
local C = {}

type Goal = { key: string, label: string, target: number }
export type State = { day: number, counts: { [string]: number }, hybrids: { [string]: boolean } }

local REWARD = 35
local GOALS: { Goal } = {
	{ key = "finish", label = "Finish laps", target = 2 },
	{ key = "smash", label = "Smash obstacles", target = 20 },
	{ key = "spark", label = "Gather sparks", target = 150 },
	{ key = "power", label = "Use powers", target = 8 },
	{ key = "hybrid", label = "Different hybrids", target = 2 },
	{ key = "core", label = "Collect cores", target = 5 },
}
local HYBRIDS: { [string]: boolean } = {
	["Kiln King"] = true, ["Arcjaw"] = true, ["Bramblecoal"] = true,
	["Comet Fang"] = true, ["Thunderwing"] = true, ["Sparkvine"] = true,
	["Roseflare"] = true, ["Stormroot"] = true, ["Groveback"] = true,
}
local EVENTS: { [string]: boolean } = { finish = true, smash = true, spark = true, power = true, core = true }

local BY_KEY: { [string]: Goal } = {}
for _, goal in ipairs(GOALS) do
	BY_KEY[goal.key] = goal
end
local COMBOS: { { Goal } } = {}
for a = 1, #GOALS - 2 do
	for b = a + 1, #GOALS - 1 do
		for c = b + 1, #GOALS do
			table.insert(COMBOS, { GOALS[a], GOALS[b], GOALS[c] })
		end
	end
end

-- Stride 7 is coprime with the 20 combinations, so all appear before any repeats.
local function activeGoals(day: number): { Goal }
	return COMBOS[(day * 7) % #COMBOS + 1]
end

function C.normalize(raw: any, day: number): State
	assert(type(day) == "number" and day % 1 == 0, "day must be an integer")
	local state: State = { day = day, counts = {}, hybrids = {} }
	local saved: any = if type(raw) == "table" and raw.day == day then raw else {}
	local counts: any = if type(saved.counts) == "table" then saved.counts else {}
	local hybrids: any = if type(saved.hybrids) == "table" then saved.hybrids else {}
	for _, goal in ipairs(GOALS) do
		local n = counts[goal.key]
		local valid = type(n) == "number" and n == n
		state.counts[goal.key] = if valid then math.floor(math.clamp(n, 0, goal.target)) else 0
	end
	local distinct = 0
	for name in pairs(HYBRIDS) do
		if hybrids[name] == true then
			state.hybrids[name] = true
			distinct += 1
		end
	end
	state.counts.hybrid = math.min(distinct, BY_KEY.hybrid.target)
	return state
end

-- Counts stop at the target, so a goal can only be crossed once, even after a reload.
local function advance(state: State, key: string): number
	local goal = BY_KEY[key]
	local before = state.counts[key] or 0
	if before >= goal.target then
		return 0
	end
	state.counts[key] = before + 1
	if before + 1 < goal.target then
		return 0
	end
	return if table.find(activeGoals(state.day), goal) then REWARD else 0
end

function C.record(state: State, kind: string, value: any?): number
	if not EVENTS[kind] then
		return 0
	end
	local earned = advance(state, kind)
	if kind == "finish" and type(value) == "string" and HYBRIDS[value] and not state.hybrids[value] then
		state.hybrids[value] = true
		earned += advance(state, "hybrid")
	end
	return earned
end

function C.summary(state: State): string
	local parts = {}
	for _, goal in ipairs(activeGoals(state.day)) do
		table.insert(parts, string.format("%s %d/%d", goal.label, state.counts[goal.key] or 0, goal.target))
	end
	return table.concat(parts, " | ")
end

function C.test(): boolean
	local seen: { [string]: boolean } = {}
	for day = 20000, 20019 do
		local state = C.normalize(nil, day)
		local label = C.summary(state)
		assert(not seen[label] and label == C.summary(C.normalize(nil, day)), "rotation")
		seen[label] = true
		local total = 0
		for i = 1, 300 do
			for kind in pairs(EVENTS) do
				total += C.record(state, kind, if i % 2 == 0 then "Arcjaw" else "Roseflare")
			end
			state = C.normalize(state, day) -- simulated save and reload
		end
		assert(total == 3 * REWARD, "each active goal pays exactly once")
		local nextDay = C.normalize(state, day + 1)
		assert(nextDay.day == day + 1 and nextDay.counts.spark == 0, "rollover counts")
		assert(next(nextDay.hybrids) == nil and state.counts.spark == 150, "rollover isolation")
	end
	local state = C.normalize(nil, 0) -- day 0: finish, smash, spark
	assert(C.record(state, "finish", "Arcjaw") == 0, "first finish")
	assert(C.record(state, "finish", "Arcjaw") == REWARD, "second finish pays")
	assert(C.record(state, "finish", "Arcjaw") == 0, "no repeat payout")
	assert(state.counts.hybrid == 1, "duplicate hybrid ignored")
	assert(C.record(state, "finish", "Fake") == 0 and state.hybrids.Fake == nil, "invalid hybrid")
	assert(C.record(state, "hybrid") == 0 and state.counts.hybrid == 1, "invalid kind")
	local bad = C.normalize({ day = 0, counts = { spark = 0 / 0, smash = -4, core = "x" }, hybrids = 7 }, 0)
	assert(bad.counts.spark == 0 and bad.counts.smash == 0 and bad.counts.core == 0, "corrupt save")
	return true
end

return C
