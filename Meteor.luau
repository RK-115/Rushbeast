--!strict
-- Shared meteor shower: pure server state machine. Call update before collect or claim.
local M = {}

export type Entry = { stars: { number }, claimed: boolean }
export type State = {
	phase: string, -- idle, warn or active
	id: number, -- increases on each real start
	startAt: number, -- start being telegraphed, or the next scheduled start
	endsAt: number,
	goal: number,
	total: number,
	users: { [string]: Entry },
}

local PERIOD = 240 -- start to start
local WARNING = 8
local DURATION = 45
local STARS = 10
local PER_RACER = 5
local REWARD = 25

local function finite(n: any): boolean
	return type(n) == "number" and n == n and math.abs(n) < math.huge
end

-- String keys keep the state serializable. Studio test clients use negative IDs.
local function keyOf(userId: any): string?
	if not finite(userId) or userId % 1 ~= 0 then
		return nil
	end
	return string.format("%d", userId)
end

function M.new(now: number): State
	assert(finite(now), "now must be finite")
	return {
		phase = "idle",
		id = 0,
		startAt = now + PERIOD,
		endsAt = 0,
		goal = 0,
		total = 0,
		users = {},
	}
end

-- Makes at most one transition per call and returns warn, start, end, skip or nil.
function M.update(state: State, now: number, activeCount: number): string?
	assert(finite(now), "now must be finite")
	assert(finite(activeCount), "activeCount must be finite")
	local racers = math.max(0, math.floor(activeCount))

	if state.phase == "idle" then
		if now < state.startAt - WARNING then
			return nil
		end
		-- A late update delays the start so players always get the full warning.
		local startAt = math.max(state.startAt, now + WARNING)
		if racers == 0 then
			state.startAt = startAt + PERIOD
			return "skip"
		end
		state.startAt = startAt
		state.phase = "warn"
		return "warn"
	end

	if state.phase == "warn" then
		if now < state.startAt then
			return nil
		end
		state.startAt = now + PERIOD
		if racers == 0 then
			state.phase = "idle"
			return "skip"
		end
		state.phase = "active"
		state.id += 1
		state.endsAt = now + DURATION
		state.goal = math.max(PER_RACER, PER_RACER * racers)
		state.total = 0
		state.users = {}
		return "start"
	end

	if now >= state.endsAt then
		state.phase = "idle"
		return "end"
	end
	return nil
end

-- True only when this player newly collects this star.
function M.collect(state: State, userId: number, starId: any): boolean
	local key = keyOf(userId)
	if state.phase ~= "active" or not key then
		return false
	end
	if not finite(starId) or starId % 1 ~= 0 or starId < 1 or starId > STARS then
		return false
	end
	local entry = state.users[key]
	if not entry then
		entry = { stars = {}, claimed = false }
		state.users[key] = entry
	end
	if table.find(entry.stars, starId) then
		return false
	end
	table.insert(entry.stars, starId)
	state.total += 1
	return true
end

-- Pays each contributor once after the goal is met, until the next event starts.
function M.claim(state: State, userId: number): number
	local key = keyOf(userId)
	if not key or state.goal <= 0 or state.total < state.goal then
		return 0
	end
	local entry = state.users[key]
	if not entry or entry.claimed or #entry.stars == 0 then
		return 0
	end
	entry.claimed = true
	return REWARD
end

function M.test(): boolean
	-- Telegraph, frozen goal and invalid input
	local s = M.new(0)
	assert(M.update(s, 231.9, 1) == nil, "quiet before warning")
	assert(M.update(s, 232, 1) == "warn" and s.startAt == 240, "warning")
	assert(not M.collect(s, 1, 1), "no stars during warning")
	assert(M.update(s, 239.9, 1) == nil, "full warning")
	assert(M.update(s, 240, 2) == "start", "start")
	assert(s.id == 1 and s.goal == 10 and s.endsAt == 285, "goal uses count at start")
	assert(M.update(s, 250, 8) == nil and s.goal == 10, "goal stays frozen")
	for _, bad in ipairs({ 0, 11, -1, 1.5, 0 / 0, math.huge, "1", true } :: { any }) do
		assert(not M.collect(s, 1, bad), "invalid star")
	end
	assert(not M.collect(s, 0 / 0, 1), "invalid user")
	assert(s.total == 0 and next(s.users) == nil, "invalid input leaves no state")

	-- Unique stars, team success and single payouts
	for star = 1, 5 do
		assert(M.collect(s, 1, star), "new star")
		assert(not M.collect(s, 1, star), "duplicate star")
	end
	assert(s.total == 5 and M.claim(s, 1) == 0, "no payout before goal")
	for star = 1, 5 do
		assert(M.collect(s, -2, star), "stars are personal")
	end
	assert(M.claim(s, 1) == REWARD and M.claim(s, 1) == 0, "first player paid once")
	assert(M.claim(s, -2) == REWARD and M.claim(s, -2) == 0, "second player paid once")
	assert(M.claim(s, 3) == 0, "non-contributor")
	assert(M.collect(s, 3, 7), "late joiner contributes")
	assert(M.claim(s, 3) == REWARD and M.claim(s, 3) == 0, "late joiner paid once")
	for star = 1, STARS do
		M.collect(s, 1, star)
	end
	assert(#s.users["1"].stars == STARS and s.total == 16, "ten stars per player")
	assert(M.claim(s, 1) == 0, "more stars never pay again")

	-- Claims survive the end but not the next start
	assert(M.collect(s, 4, 1), "last contributor")
	assert(M.update(s, 285, 2) == "end" and s.phase == "idle", "end")
	assert(not M.collect(s, 5, 1), "no stars after end")
	assert(M.claim(s, 4) == REWARD and M.claim(s, 4) == 0, "claim after end")
	assert(M.update(s, 471.9, 1) == nil, "four minute spacing")
	assert(M.update(s, 472, 1) == "warn", "second warning")
	assert(M.update(s, 480, 1) == "start" and s.id == 2, "second start")
	assert(s.goal == 5 and s.total == 0 and next(s.users) == nil, "solo goal and reset")

	-- A missed goal pays nothing
	assert(M.collect(s, 1, 1), "star IDs reusable in a new event")
	assert(M.update(s, 525, 1) == "end" and M.claim(s, 1) == 0, "failure pays nothing")

	-- Empty servers skip at the warning or at the start
	local empty = M.new(0)
	assert(M.update(empty, 232, 0) == "skip" and empty.startAt == 480, "empty at warning")
	assert(M.update(empty, 472, 1) == "warn", "next slot")
	assert(M.update(empty, 480, 0) == "skip", "empty at start")
	assert(empty.phase == "idle" and empty.id == 0 and empty.startAt == 720, "cancelled")

	-- A stalled server keeps full warning and duration without catch-up events
	local late = M.new(0)
	assert(M.update(late, 1000, 1) == "warn" and late.startAt == 1008, "late warning")
	assert(M.update(late, 1007, 1) == nil, "late warning is full length")
	assert(M.update(late, 5000, 1) == "start" and late.endsAt == 5045, "late start")
	assert(M.update(late, 5044, 1) == nil and M.update(late, 5045, 1) == "end", "full duration")
	assert(M.update(late, 5046, 1) == nil and late.startAt == 5240, "no catch-up event")
	return true
end

return M
