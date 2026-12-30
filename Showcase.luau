--!strict
-- Island plinth choices. Pure Luau: the server owns the profile and checks who may edit it.
local S = {}

local SLOTS = 3

-- Discovered hybrids in Course order. First forms, unknown names and non-true flags never count.
local function unlocked(profile: any, M: any): { string }
	local names: { string } = {}
	if type(profile) ~= "table" or type(profile.known) ~= "table" then return names end
	if type(M) ~= "table" or type(M.hybrids) ~= "table" then return names end
	for _, row in ipairs(M.hybrids) do
		for _, name in ipairs(row) do
			if profile.known[name] == true then table.insert(names, name) end
		end
	end
	return names
end

local function arrange(profile: any, names: { string }): { string }
	local shown: { string } = {}
	for i = 1, SLOTS do
		shown[i] = ""
	end
	-- Valid manual choices keep their positions. The first of any duplicates wins.
	local saved: any = if type(profile) == "table" then profile.plinths else nil
	if type(saved) == "table" then
		for i = 1, SLOTS do
			local name: any = saved[i]
			if type(name) == "string" and table.find(names, name) and not table.find(shown, name) then
				shown[i] = name
			end
		end
	end
	-- Fill the gaps with discoveries that are not already on display.
	for _, name in ipairs(names) do
		if not table.find(shown, name) then
			local gap = table.find(shown, "")
			if not gap then break end
			shown[gap] = name
		end
	end
	return shown
end

-- Always returns a new array of three names, with empty strings for missing hybrids.
function S.view(profile: any, M: any): { string }
	return arrange(profile, unlocked(profile, M))
end

-- Moves one plinth to the next unlocked hybrid, swapping if another plinth already shows it.
-- Saves the whole arrangement so later discoveries cannot shift the other plinths.
function S.cycle(profile: any, M: any, index: any): boolean
	if index ~= 1 and index ~= 2 and index ~= 3 then return false end
	local names = unlocked(profile, M)
	if #names < 2 then return false end
	local shown = arrange(profile, names)
	local current = shown[index]
	local position = table.find(names, current)
	if not position then return false end -- Empty plinth.
	local target = names[position % #names + 1]
	local other = table.find(shown, target)
	if other then shown[other] = current end
	shown[index] = target
	profile.plinths = shown
	return true
end

function S.test(M: any): boolean
	local n: { string } = {}
	for _, row in ipairs(M.hybrids) do
		for _, name in ipairs(row) do
			table.insert(n, name)
		end
	end
	assert(#n == 9, "course lists nine hybrids")

	local function fresh(count: number, plinths: any?): any
		local known: { [string]: any } = {}
		for i = 1, count do
			known[n[i]] = true
		end
		return { known = known, coins = 25, plinths = plinths }
	end
	local function expect(profile: any, a: string, b: string, c: string, label: string)
		local shown = S.view(profile, M)
		assert(#shown == 3, label .. ": three slots")
		assert(shown[1] == a and shown[2] == b and shown[3] == c, label .. ": got " .. table.concat(shown, ", "))
	end

	-- Zero and one discovery have nothing to reorder.
	for count = 0, 1 do
		local profile = fresh(count)
		expect(profile, if count == 1 then n[1] else "", "", "", "few discoveries")
		for i = 1, 3 do
			assert(not S.cycle(profile, M, i), "nothing to cycle")
		end
		assert(profile.plinths == nil, "failed cycle does not save")
	end

	-- Invalid indices never change the profile.
	local four = fresh(4)
	local badIndices: { any } = { 0, 4, -1, 1.5, 0 / 0, math.huge, "1", true, {} }
	for _, index in ipairs(badIndices) do
		assert(not S.cycle(four, M, index), "invalid index")
	end
	assert(not S.cycle(four, M, nil), "nil index")
	expect(four, n[1], n[2], n[3], "auto fill")
	assert(four.plinths == nil, "view and bad indices do not save")

	-- Two discoveries can swap but never move into the empty plinth.
	local two = fresh(2)
	assert(not S.cycle(two, M, 3) and two.plinths == nil, "empty plinth")
	assert(S.cycle(two, M, 1), "swap two")
	expect(two, n[2], n[1], "", "swap two")
	assert(#two.plinths == 3 and two.plinths[3] == "", "dense saved array")
	assert(not S.cycle(two, M, 3), "still empty")
	-- A new discovery fills the empty plinth and leaves the manual order alone.
	two.known[n[3]] = true
	expect(two, n[2], n[1], n[3], "later discovery")

	-- Three discoveries wrap around and swap.
	local three = fresh(3)
	assert(S.cycle(three, M, 3), "swap three")
	expect(three, n[3], n[2], n[1], "swap three")

	-- Four discoveries: one plinth reaches every hybrid, including the hidden one.
	assert(S.cycle(four, M, 1), "first step")
	expect(four, n[2], n[1], n[3], "first step")
	assert(S.cycle(four, M, 1), "second step")
	expect(four, n[3], n[1], n[2], "second step")
	assert(S.cycle(four, M, 1), "third step")
	expect(four, n[4], n[1], n[2], "third step")
	assert(S.cycle(four, M, 1), "wrap")
	expect(four, n[1], n[4], n[2], "wrap")
	assert(four.coins == 25, "other fields untouched")

	-- All nine are reachable from each plinth without duplicates.
	for index = 1, 3 do
		local full = fresh(9)
		local seen: { [string]: boolean } = {}
		for _ = 1, 9 do
			assert(S.cycle(full, M, index), "full cycle")
			local shown = S.view(full, M)
			assert(shown[1] ~= shown[2] and shown[1] ~= shown[3] and shown[2] ~= shown[3], "no duplicates")
			assert(not seen[shown[index]], "each hybrid once")
			seen[shown[index]] = true
		end
	end

	-- Locked, repeated and missing choices are replaced around the valid ones.
	expect(fresh(3, { n[9], n[3], n[1] }), n[2], n[3], n[1], "locked choice")
	expect(fresh(4, { n[2], n[2], n[2] }), n[2], n[1], n[3], "duplicate choices")
	expect(fresh(4, { [3] = n[4] }), n[1], n[2], n[4], "sparse save")

	-- First forms and non-true flags are not unlocked hybrids.
	local odd = fresh(0, { M.forms[1], n[1], n[2] })
	odd.known[M.forms[1]] = true
	odd.known[n[1]] = "yes"
	odd.known[n[2]] = true
	expect(odd, "", "", n[2], "unlock rules")
	assert(not S.cycle(odd, M, 3), "single valid unlock")

	-- Malformed legacy saves fall back to auto fill and are repaired by the next change.
	local badPlinths: { any } = { 7, "x", false, {}, { 1, {}, true }, { "Fake", "", "Peb" }, { ["1"] = n[4] } }
	for _, saved in ipairs(badPlinths) do
		local profile = fresh(4, saved)
		expect(profile, n[1], n[2], n[3], "legacy save")
		assert(profile.plinths == saved, "view does not repair")
		assert(S.cycle(profile, M, 1), "legacy cycle")
		expect(profile, n[2], n[1], n[3], "legacy cycle")
		assert(type(profile.plinths) == "table" and #profile.plinths == 3, "legacy repaired")
	end
	local badProfiles: { any } = { 7, "x", false, {}, { known = 7 } }
	for _, profile in ipairs(badProfiles) do
		expect(profile, "", "", "", "invalid profile")
		assert(not S.cycle(profile, M, 1), "invalid profile cycle")
	end
	expect(nil, "", "", "", "nil profile")
	assert(not S.cycle(nil, M, 1), "nil profile cycle")

	-- Editing a result must not change the saved choices.
	local edited = S.view(three, M)
	edited[1] = "Fake"
	expect(three, n[3], n[2], n[1], "view returns a copy")
	return true
end

return S
