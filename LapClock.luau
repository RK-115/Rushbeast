--!strict
-- Rushbeast LapClock: server lap timing and personal bests, no Roblox dependencies.
-- Callers supply `now` from one monotonic clock, so paused and home time counts.

export type State = { start: number, valid: boolean, seconds: number? }

local Clock = {}

local GEARS = { "Explorer", "Collector", "Sprinter" }

local function finite(n: any): boolean
	return type(n) == "number" and n == n and math.abs(n) < math.huge
end

local function isGear(gear: any): boolean
	return table.find(GEARS, gear) ~= nil
end

-- A bad start time yields a clock that can never set a record.
function Clock.new(now: any): State
	local ok = finite(now)
	return { start = if ok then now else 0, valid = ok, seconds = nil }
end

function Clock.invalidate(clock: any)
	if type(clock) == "table" then clock.valid = false end
end

-- Frozen at the final time once the lap is finished.
function Clock.elapsed(clock: any, now: any): number
	if type(clock) ~= "table" then return 0 end
	if finite(clock.seconds) then return clock.seconds end
	if not finite(clock.start) or not finite(now) then return 0 end
	local seconds = now - clock.start
	return if finite(seconds) then math.max(0, seconds) else 0
end

function Clock.best(profile: any, gear: any): number
	if type(profile) ~= "table" or type(profile.times) ~= "table" or not isGear(gear) then return 0 end
	local value = profile.times[gear]
	return if finite(value) and value > 0 then value else 0
end

-- Returns lap seconds and whether a new record was stored. Repeats return 0, false.
function Clock.finish(clock: any, now: any, profile: any, gear: any): (number, boolean)
	if type(clock) ~= "table" or clock.seconds ~= nil then return 0, false end
	local seconds = Clock.elapsed(clock, now)
	if seconds <= 0 then return 0, false end
	clock.seconds = seconds
	if clock.valid ~= true or type(profile) ~= "table" or not isGear(gear) then return seconds, false end
	local old = Clock.best(profile, gear)
	if old > 0 and seconds >= old then return seconds, false end
	-- Rebuild so malformed entries never reach storage.
	local times: { [string]: number } = {}
	for _, key in GEARS do
		local value = Clock.best(profile, key)
		if value > 0 then times[key] = value end
	end
	times[gear] = seconds
	profile.times = times
	return seconds, true
end

function Clock.test(): boolean
	local profile: any = {}
	local function lap(seconds: number, gear: any): (number, boolean)
		return Clock.finish(Clock.new(100), 100 + seconds, profile, gear)
	end
	local clock = Clock.new(10)
	assert(Clock.elapsed(clock, 10) == 0 and Clock.elapsed(clock, 75) == 65 and Clock.elapsed(clock, 5) == 0)
	local seconds, record = Clock.finish(clock, 70, profile, "Explorer")
	assert(seconds == 60 and record and Clock.best(profile, "Explorer") == 60)
	seconds, record = Clock.finish(clock, 71, profile, "Explorer")
	assert(seconds == 0 and not record and Clock.elapsed(clock, 500) == 60)

	clock = Clock.new(0)
	Clock.invalidate(clock)
	seconds, record = Clock.finish(clock, 30, profile, "Explorer")
	assert(seconds == 30 and not record and Clock.best(profile, "Explorer") == 60)

	seconds, record = lap(60, "Explorer")
	assert(seconds == 60 and not record)
	seconds, record = lap(80, "Collector")
	assert(record and Clock.best(profile, "Collector") == 80 and Clock.best(profile, "Sprinter") == 0)
	seconds, record = lap(50, "Explorer")
	assert(record and Clock.best(profile, "Explorer") == 50 and Clock.best(profile, "Collector") == 80)
	seconds, record = lap(20, "Unknown")
	assert(seconds == 20 and not record and profile.times.Unknown == nil)

	for _, bad in { 0 / 0, math.huge, -5, 0, "40", {} } :: { any } do
		profile = { times = { Explorer = bad, Sprinter = 45, junk = 1 } }
		assert(Clock.best(profile, "Explorer") == 0)
		seconds, record = lap(90, "Explorer")
		assert(record and profile.times.Explorer == 90 and profile.times.Sprinter == 45 and profile.times.junk == nil)
	end
	assert(Clock.best(nil, "Explorer") == 0 and Clock.best({ times = 7 }, "Explorer") == 0 and Clock.best(profile, nil) == 0)
	clock = Clock.new(10)
	seconds, record = Clock.finish(clock, 0 / 0, profile, "Sprinter")
	assert(seconds == 0 and not record and clock.seconds == nil)
	seconds, record = Clock.finish(Clock.new(0 / 0), 20, profile, "Sprinter")
	assert(not record and Clock.best(profile, "Sprinter") == 45)
	Clock.invalidate(nil)
	assert(Clock.elapsed(nil, 5) == 0)
	return true
end

return Clock
