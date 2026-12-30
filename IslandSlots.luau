--!strict
-- Pure island slot assignment and visit tracking. No Roblox services or connections.

local MAX_SLOTS = 8

local IslandSlots = {}
IslandSlots.__index = IslandSlots
IslandSlots.MAX_SLOTS = MAX_SLOTS

type Data = {
	_capacity: number,
	_slotById: { [number]: number },
	_idBySlot: { [number]: number },
	_hostByGuest: { [number]: number },
}

export type IslandSlots = typeof(setmetatable({} :: Data, IslandSlots))

-- Negative IDs are valid because Studio local test players use them.
local function isValidId(id: any): boolean
	return type(id) == "number"
		and id == id
		and math.abs(id) ~= math.huge
		and id % 1 == 0
		and id ~= 0
end

function IslandSlots.new(capacity: number?): IslandSlots
	local data: Data = {
		_capacity = capacity or MAX_SLOTS,
		_slotById = {},
		_idBySlot = {},
		_hostByGuest = {},
	}
	return setmetatable(data, IslandSlots)
end

-- Returns the lowest free slot, the existing slot on a repeat join, or nil if full or invalid.
function IslandSlots.join(self: IslandSlots, id: number): number?
	if not isValidId(id) then
		return nil
	end
	local existing = self._slotById[id]
	if existing then
		return existing
	end
	for slot = 1, self._capacity do
		if self._idBySlot[slot] == nil then
			self._idBySlot[slot] = id
			self._slotById[id] = slot
			return slot
		end
	end
	return nil
end

-- Frees the slot and sends visitors home. Returns the displaced guest IDs in ascending order.
function IslandSlots.leave(self: IslandSlots, id: number): { number }
	local displaced: { number } = {}
	if not isValidId(id) then
		return displaced
	end
	local slot = self._slotById[id]
	if slot == nil then
		return displaced
	end

	self._slotById[id] = nil
	self._idBySlot[slot] = nil
	self._hostByGuest[id] = nil

	for guestId, hostId in pairs(self._hostByGuest) do
		if hostId == id then
			table.insert(displaced, guestId)
		end
	end
	for _, guestId in ipairs(displaced) do
		self._hostByGuest[guestId] = nil
	end
	table.sort(displaced)
	return displaced
end

-- Both players must be assigned. Visiting yourself returns you home.
-- A failed request leaves the current target unchanged.
function IslandSlots.visit(self: IslandSlots, guestId: number, hostId: number): boolean
	if not isValidId(guestId) or not isValidId(hostId) then
		return false
	end
	if self._slotById[guestId] == nil or self._slotById[hostId] == nil then
		return false
	end
	if guestId == hostId then
		self._hostByGuest[guestId] = nil
	else
		self._hostByGuest[guestId] = hostId
	end
	return true
end

-- Returns the visited host ID, defaulting to the player's own ID. Invalid IDs return nil.
function IslandSlots.target(self: IslandSlots, id: number): number?
	if not isValidId(id) then
		return nil
	end
	return self._hostByGuest[id] or id
end

function IslandSlots.slot(self: IslandSlots, id: number): number?
	if not isValidId(id) then
		return nil
	end
	return self._slotById[id]
end

-- Throws on the first failed assertion and returns true when all pass.
function IslandSlots.test(): boolean
	local slots = IslandSlots.new()
	local larger = IslandSlots.new(12)
	for i = 1, 12 do assert(larger:join(-i) == i) end
	assert(larger:visit(-12, -9) and larger:leave(-9)[1] == -12)

	-- Full capacity: unique slots 1..8, then rejection.
	local seen: { [number]: boolean } = {}
	for i = 1, MAX_SLOTS do
		local slot = slots:join(100 + i)
		assert(slot ~= nil, "join should succeed below capacity")
		assert(slot >= 1 and slot <= MAX_SLOTS, "slot should be in range")
		assert(not seen[slot], "slot should be unique")
		seen[slot] = true
		assert(slots:slot(100 + i) == slot, "slot lookup should match join")
		assert(slots:target(100 + i) == 100 + i, "target should default to self")
	end
	assert(slots:join(999) == nil, "join should fail when full")
	assert(slots:slot(999) == nil, "rejected player should have no slot")

	-- Duplicate join keeps the same slot, even when full.
	local original = slots:slot(103)
	assert(slots:join(103) == original, "duplicate join should return the same slot")

	-- Invalid IDs. Use a fresh instance so capacity cannot mask a validation failure.
	local fresh = IslandSlots.new()
	local invalidIds: { any } = { 0, 1.5, 0 / 0, math.huge, -math.huge, "101", {}, true }
	for _, bad in ipairs(invalidIds) do
		assert(fresh:join(bad) == nil, "invalid join should return nil")
		assert(fresh:slot(bad) == nil, "invalid slot should return nil")
		assert(fresh:target(bad) == nil, "invalid target should return nil")
		assert(#fresh:leave(bad) == 0, "invalid leave should be a no-op")
		assert(not slots:visit(bad, 101), "invalid guest should be rejected")
		assert(not slots:visit(101, bad), "invalid host should be rejected")
	end
	local missing: any = nil
	assert(fresh:join(missing) == nil, "nil join should return nil")
	assert(fresh:slot(missing) == nil, "nil slot should return nil")
	assert(fresh:target(missing) == nil, "nil target should return nil")
	assert(#fresh:leave(missing) == 0, "nil leave should be a no-op")
	assert(fresh:join(-1) == 1, "invalid joins should not consume slots; negative IDs are valid")

	-- Visits, including repeats, unassigned players and returning home.
	assert(slots:visit(101, 102), "visit should succeed")
	assert(slots:visit(101, 102), "duplicate visit should succeed")
	assert(slots:target(101) == 102, "target should be the host")
	assert(not slots:visit(101, 999), "unassigned host should be rejected")
	assert(slots:target(101) == 102, "failed visit should keep the current target")
	assert(not slots:visit(999, 101), "unassigned guest should be rejected")
	assert(slots:visit(101, 101), "visiting self should succeed")
	assert(slots:target(101) == 101, "visiting self should return home")

	-- Host departure returns only that host's visitors.
	assert(slots:visit(104, 102), "visit should succeed")
	assert(slots:visit(101, 102), "visit should succeed")
	assert(slots:visit(105, 106), "visit should succeed")
	assert(slots:visit(102, 107), "host may also be a guest")
	local freed = slots:slot(102)
	local displaced = slots:leave(102)
	assert(#displaced == 2, "both visitors should be displaced")
	assert(displaced[1] == 101 and displaced[2] == 104, "displaced guests should be sorted")
	assert(slots:target(101) == 101, "first visitor should be home")
	assert(slots:target(104) == 104, "second visitor should be home")
	assert(slots:target(105) == 106, "unrelated visit should be kept")
	assert(slots:slot(102) == nil, "departed player should have no slot")
	assert(slots:target(102) == 102, "departed player's own visit should be cleared")
	assert(not slots:visit(101, 102), "departed host should be rejected")
	assert(#slots:leave(102) == 0, "duplicate leave should be a no-op")

	-- The freed slot is reused without inheriting state.
	assert(slots:join(999) == freed, "freed slot should be reused")
	assert(slots:target(999) == 999, "new player should start at home")
	assert(slots:join(102) == nil, "rejoin should fail when full again")

	-- Guest departure clears its visit without affecting the host.
	assert(#slots:leave(105) == 0, "guest without visitors should displace nobody")
	assert(slots:slot(106) ~= nil, "host should keep its slot")
	assert(#slots:leave(106) == 0, "departed guest should not be displaced later")

	-- Instances are independent.
	assert(fresh:slot(101) == nil, "instances should not share state")

	return true
end

return IslandSlots
