--!strict
-- Rushbeast scenery. Purely decorative: anchored, non-colliding, no external assets.
-- Usage: require(Scenery)(world, M) -> Folder
--
-- Course frame convention (M.frame): local -Z is the direction of travel, +X points away
-- from the lagoon. Track surface is y = 0. The loop bends towards -X, so tall landmarks sit
-- on the outside (+X), where they fill the view ahead without hiding the next fork.
-- Clearance rule: nothing with |x| < 39 below y = 32.

local PART_LIMIT = 940
local SECTOR = 420

local cf, v, rgb, ang = CFrame.new, Vector3.new, Color3.fromRGB, CFrame.Angles
local PI = math.pi
local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local ROCK, METAL = Enum.Material.Basalt, Enum.Material.Metal

type Theme = {
	name: string,
	top: Color3,
	rock: Color3,
	main: Color3,
	glow: Color3,
	accent: Color3,
}

local CREAM = rgb(255, 244, 218)
local INK = rgb(20, 23, 43)
local GOLD = rgb(255, 222, 76)

local THEMES: { Theme } = {
	{ name = "HATCH BAY", top = rgb(255, 224, 154), rock = rgb(96, 82, 122), main = rgb(255, 240, 208), glow = rgb(72, 255, 214), accent = rgb(255, 132, 178) },
	{ name = "EMBER FOUNDRY", top = rgb(92, 58, 66), rock = rgb(42, 34, 50), main = rgb(68, 54, 70), glow = rgb(255, 138, 40), accent = rgb(196, 62, 48) },
	{ name = "COIL CANYON", top = rgb(214, 130, 96), rock = rgb(132, 68, 88), main = rgb(74, 74, 128), glow = rgb(84, 226, 255), accent = rgb(180, 116, 255) },
	{ name = "BLOOM FALLS", top = rgb(98, 206, 104), rock = rgb(66, 84, 86), main = rgb(48, 146, 88), glow = rgb(186, 255, 96), accent = rgb(255, 120, 190) },
	{ name = "CLOUD QUARRY", top = rgb(232, 240, 255), rock = rgb(128, 146, 190), main = rgb(196, 210, 238), glow = rgb(140, 214, 255), accent = rgb(255, 204, 82) },
	{ name = "STAR MOUTH", top = rgb(104, 78, 186), rock = rgb(48, 38, 96), main = rgb(74, 52, 142), glow = rgb(255, 222, 76), accent = rgb(255, 112, 214) },
}

return function(world: Instance, M: any): Folder
	local root = Instance.new("Folder")
	root.Name = "Scenery"

	local target: Instance = root
	local count = 0

	------------------------------------------------------------------ primitives
	local function make(class: string, f: CFrame, size: Vector3, color: Color3, mat: Enum.Material?): BasePart
		local o = Instance.new(class) :: BasePart
		o.Anchored = true
		o.CanCollide = false
		o.CanTouch = false
		o.CanQuery = false
		o.CastShadow = false
		o.TopSurface = Enum.SurfaceType.Smooth
		o.BottomSurface = Enum.SurfaceType.Smooth
		o.Size = size
		o.CFrame = f
		o.Color = color
		o.Material = mat or SMOOTH
		count += 1
		if count <= PART_LIMIT then
			o.Parent = target
		end
		return o
	end

	local function box(f: CFrame, size: Vector3, color: Color3, mat: Enum.Material?): BasePart
		return make("Part", f, size, color, mat)
	end

	local function wedge(f: CFrame, size: Vector3, color: Color3, mat: Enum.Material?): BasePart
		return make("WedgePart", f, size, color, mat)
	end

	-- True ellipsoid. A Ball-shaped Part would collapse to its smallest axis.
	local function ell(f: CFrame, size: Vector3, color: Color3, mat: Enum.Material?): BasePart
		local o = make("Part", f, size, color, mat)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = o
		return o
	end

	-- Upright cylinder centred on f.
	local function cyl(f: CFrame, height: number, diameter: number, color: Color3, mat: Enum.Material?): BasePart
		local o = make("Part", f * ang(0, 0, PI / 2), v(height, diameter, diameter), color, mat) :: Part
		o.Shape = Enum.PartType.Cylinder
		return o
	end

	-- Frame at the midpoint of a-b (local to f) looking along the segment.
	local function between(f: CFrame, a: Vector3, b: Vector3): (CFrame, number)
		local d = b - a
		local up = if math.abs(d.Unit.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
		return f * CFrame.lookAt((a + b) / 2, b, up), d.Magnitude
	end

	local function beam(f: CFrame, a: Vector3, b: Vector3, w: number, h: number, color: Color3, mat: Enum.Material?): BasePart
		local c, len = between(f, a, b)
		return box(c, v(w, h, len), color, mat)
	end

	local function spindle(f: CFrame, a: Vector3, b: Vector3, w: number, color: Color3, mat: Enum.Material?): BasePart
		local c, len = between(f, a, b)
		return ell(c, v(w, w, len), color, mat)
	end

	local function zigzag(f: CFrame, points: { Vector3 }, w: number, color: Color3)
		for i = 1, #points - 1 do
			beam(f, points[i], points[i + 1], w, w, color, NEON)
		end
	end

	-- Isosceles triangle in the XY plane. f is the middle of the base, +Y the point. 2 parts.
	local function tri(f: CFrame, base: number, height: number, thick: number, color: Color3, mat: Enum.Material?)
		for _, s in { -1, 1 } do
			wedge(f * cf(s * base / 4, height / 2, 0) * ang(0, -s * PI / 2, 0), v(thick, height, base / 2), color, mat)
		end
	end

	-- Low poly crystal standing on f. 3 parts.
	local function crystal(f: CFrame, height: number, w: number, color: Color3, mat: Enum.Material?)
		local g = f * ang(0, PI / 4, 0)
		box(g * cf(0, height * 0.35, 0), v(w, height * 0.7, w), color, mat)
		tri(g * cf(0, height * 0.7, 0), w, height * 0.3, w, color, mat)
	end

	-- Floating island, walkable-looking top at y = 0 of f. 5 parts.
	local function island(f: CFrame, w: number, l: number, depth: number, t: Theme)
		box(f * cf(0, -1.5, 0), v(w, 3, l), t.top)
		box(f * cf(0, -1.9, 0) * ang(0, PI / 4, 0), v(w * 0.84, 3, l * 0.84), t.top)
		box(f * cf(0, -3 - depth * 0.2, 0) * ang(0, 0.35, 0), v(w * 0.8, depth * 0.4, l * 0.8), t.rock, ROCK)
		for _, turn in { 0, PI } do
			local g = f * ang(0, 0.35 + turn, 0)
			wedge(g * cf(0, -3 - depth * 0.7, -l * 0.17) * ang(0, 0, PI), v(w * 0.62, depth * 0.6, l * 0.34), t.rock, ROCK)
		end
	end

	-- Cylinder whose flat face points along +Z, plus three crossbars and a hub. 5 parts.
	local function cog(f: CFrame, r: number, thick: number, color: Color3, glow: Color3)
		local function disc(size: Vector3, c: Color3, m: Enum.Material)
			local o = make("Part", f * ang(0, PI / 2, 0), size, c, m) :: Part
			o.Shape = Enum.PartType.Cylinder
		end
		disc(v(thick, r * 2, r * 2), color, METAL)
		disc(v(thick * 1.3, r * 0.8, r * 0.8), glow, NEON)
		for k = 0, 2 do
			box(f * ang(0, 0, k * PI / 3), v(r * 2.5, r * 0.42, thick * 0.8), color, METAL)
		end
	end

	-- 6 parts.
	local function palm(f: CFrame, h: number, t: Theme)
		local bend = v(h * 0.12, h * 0.55, 0)
		local tip = v(h * 0.34, h, 0)
		beam(f, v(0, -1, 0), bend, h * 0.13, h * 0.13, rgb(150, 98, 82))
		beam(f, bend, tip, h * 0.1, h * 0.1, rgb(172, 116, 92))
		for k = 0, 3 do
			ell(f * cf(tip) * ang(0, k * PI / 2 + 0.4, 0) * ang(0, 0, -0.35) * cf(h * 0.3, 0, 0),
				v(h * 0.68, h * 0.06, h * 0.22), if k % 2 == 0 then rgb(66, 206, 132) else t.glow)
		end
	end

	-- 2 parts.
	local function mushroom(f: CFrame, h: number, cap: Color3, glow: boolean)
		cyl(f * cf(0, h * 0.4, 0), h * 0.9, h * 0.22, CREAM)
		ell(f * cf(0, h * 0.85, 0), v(h, h * 0.5, h), cap, if glow then NEON else SMOOTH)
	end

	-- Five pointed star facing +Z. 11 parts.
	local function star(f: CFrame, r: number, thick: number, color: Color3, core: Color3)
		for k = 0, 4 do
			tri(f * ang(0, 0, k * PI * 0.4) * cf(0, r * 0.32, 0), r * 0.5, r * 0.68, thick, color, NEON)
		end
		ell(f, v(r * 0.95, r * 0.95, thick * 2), core, NEON)
	end

	-- Text on the face seen by an approaching runner.
	local function sign(panel: BasePart, title: string, small: string, color: Color3)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Back
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 14
		gui.LightInfluence = 0
		local function line(text: string, y: number, h: number, c: Color3)
			local o = Instance.new("TextLabel")
			o.BackgroundTransparency = 1
			o.Position = UDim2.fromScale(0.04, y)
			o.Size = UDim2.fromScale(0.92, h)
			o.Font = Enum.Font.GothamBlack
			o.TextScaled = true
			o.TextColor3 = c
			o.Text = text
			o.Parent = gui
		end
		line(small, 0.07, 0.25, color)
		line(title, 0.34, 0.58, Color3.new(1, 1, 1))
		gui.Parent = panel
	end

	------------------------------------------------------------------ sector gates
	-- 8 shared parts plus a themed emblem of 3 to 11 parts.
	local function gate(index: number, d: number)
		local t = THEMES[index]
		local f = M.frame(d, 0, 0)
		local round = index == 1 or index == 3 or index == 4
		for _, s in { -1, 1 } do
			local post = f * cf(s * 45, 19, 0)
			if round then
				cyl(post, 66, 5, t.main)
				ell(post * cf(0, 35, 0), v(9, 9, 9), t.glow, NEON)
			else
				box(post, v(5, 66, 5), t.main)
				box(post * cf(0, 35, 0) * ang(PI / 4, 0, PI / 4), v(6, 6, 6), t.glow, NEON)
			end
		end
		box(f * cf(0, 44, -1.5), v(88, 3, 2), t.main)
		local panel = box(f * cf(0, 44, 0), v(62, 12, 1.6), INK)
		sign(panel, t.name, "SECTOR " .. index, t.glow)
		box(f * cf(0, 50.6, 0), v(64, 1.2, 2.4), t.glow, NEON)
		box(f * cf(0, 37.4, 0), v(64, 1.2, 2.4), t.accent, NEON)

		local e = f * cf(0, 59, 0)
		if index == 1 then
			ell(e, v(12, 15, 12), t.main)
			zigzag(e, { v(-5, 1, 4.6), v(-1.8, 3.4, 5.6), v(1.4, 0, 6), v(5, 2.6, 4.6) }, 1.1, t.glow)
		elseif index == 2 then
			ell(e, v(9, 15, 5), t.glow, NEON)
			ell(e * cf(-5, -2, 0) * ang(0, 0, 0.35), v(5, 11, 4), t.accent, NEON)
			ell(e * cf(5, -2, 0) * ang(0, 0, -0.35), v(5, 11, 4), t.accent, NEON)
			ell(e * cf(0, -2.5, 2), v(4, 8, 3), GOLD, NEON)
		elseif index == 3 then
			zigzag(e, { v(3, 9, 0), v(-4, 0.5, 0), v(4, 0.5, 0), v(-3, -8, 0) }, 2.6, t.glow)
		elseif index == 4 then
			for k = 0, 4 do
				ell(e * ang(0, 0, k * PI * 0.4 + PI / 2) * cf(5.2, 0, 0), v(8, 5.6, 2.4), t.accent)
			end
			ell(e * cf(0, 0, 1), v(5, 5, 3), GOLD, NEON)
		elseif index == 5 then
			ell(e * cf(0, 0, 0), v(12, 11, 8), CREAM)
			ell(e * cf(-7, -2, 0), v(10, 7, 7), CREAM)
			ell(e * cf(7, -2, 0), v(10, 7, 7), CREAM)
			box(e * cf(0, 0, 4.4) * ang(0, 0, PI / 4), v(4.5, 4.5, 2), t.glow, NEON)
		else
			star(e * cf(0, 1, 0), 9.5, 2, t.glow, t.accent)
		end
	end

	-- Roadside pennant announcing the next sector. 6 parts.
	local function banner(d: number, nextIndex: number)
		local t = THEMES[nextIndex]
		local f = M.frame(d, 57, 0) * ang(0, -0.28, 0)
		cyl(f * cf(0, 2, -1.2), 46, 1.8, t.rock)
		local panel = box(f * cf(0, 18, 0), v(18, 9, 1), INK)
		sign(panel, t.name, "NEXT", t.glow)
		box(f * cf(0, 23, 0), v(19, 1, 1.6), t.glow, NEON)
		box(f * cf(0, 13, 0), v(19, 1, 1.6), t.accent, NEON)
		tri(f * cf(0, 12.5, 0) * ang(0, 0, PI), 18, 7, 0.8, t.accent)
	end

	------------------------------------------------------------------ landmarks
	local landmarks: { (CFrame, Theme) -> () } = {}

	-- 1. A colossal egg, already cracking, with somebody peering out. 50 parts.
	landmarks[1] = function(f, t)
		island(f, 74, 74, 44, t)
		local e = f * cf(0, 32, 0)
		ell(e, v(48, 64, 48), t.main)
		local function surface(az: number, el: number, k: number): Vector3
			return v(24 * math.cos(el) * math.sin(az), 32 * math.sin(el), 24 * math.cos(el) * math.cos(az)) * k
		end
		for i, spot in { v(-1, -0.45, 11), v(0.15, -0.7, 9), v(1.1, -0.3, 12), v(-0.7, 0.85, 9), v(0.7, 0.95, 8) } do
			ell(e * cf(surface(spot.X, spot.Y, 0.9)), Vector3.one * spot.Z, if i % 2 == 0 then t.glow else t.accent)
		end
		local crack: { Vector3 } = {}
		for i = 0, 7 do
			crack[i + 1] = surface(-1.4 + i * 0.4, if i % 2 == 0 then 0.32 else 0.62, 1.01)
		end
		zigzag(e, crack, 2.2, t.glow)
		for _, s in { -1, 1 } do
			ell(e * cf(s * 6.5, 3, 22), v(9, 11, 6), Color3.new(1, 1, 1))
			ell(e * cf(s * 5.8, 3, 25), v(4.4, 6.5, 2), INK)
			spindle(e, v(s * 7, 26, 0), v(s * 14, 40, 0), 7, t.rock)
		end
		for i = 0, 9 do
			local a = i * PI / 5
			local b = a + 0.95
			beam(f, v(27 * math.sin(a), 1 + i % 3 * 1.6, 27 * math.cos(a)), v(27 * math.sin(b), 5 + i % 2 * 3, 27 * math.cos(b)), 3.4, 3.4,
				if i % 2 == 0 then rgb(152, 100, 82) else rgb(194, 138, 96))
		end
		palm(f * cf(-29, 0, 22) * ang(0, PI, 0), 27, t)
		palm(f * cf(30, 0, 18), 22, t)
		palm(f * cf(20, 0, -28) * ang(0, 0.8, 0), 34, t)
	end

	-- 2. A furnace shaped like a roaring beast, pouring lava over the edge. 47 parts.
	landmarks[2] = function(f, t)
		island(f, 78, 72, 48, t)
		box(f * cf(0, 24, -6), v(46, 48, 34), t.main)
		box(f * cf(0, 51, -6), v(38, 7, 28), t.rock)
		box(f * cf(0, 15, 11.6), v(32, 20, 2), t.glow, NEON)
		for i = 0, 2 do
			local x = -10.5 + i * 10.5
			wedge(f * cf(x, 21.5, 13.4) * ang(0, 0, PI) * ang(0, PI / 2, 0), v(2.5, 8, 9), CREAM)
			wedge(f * cf(x, 8, 13.4) * ang(0, PI / 2, 0), v(2.5, 7, 9), CREAM)
		end
		for _, s in { -1, 1 } do
			-- Slanted glowing eyes, armored shoulders and exhaust pipes.
			box(f * cf(s * 11, 36, 11.8) * ang(0, 0, s * 0.35), v(12, 5, 2), GOLD, NEON)
			box(f * cf(s * 26, 34, -4) * ang(0, 0, -s * 0.3), v(14, 18, 26), t.accent)
			beam(f, v(s * 22, 10, -6), v(s * 35, 10, -6), 5, 5, t.accent, METAL)
			beam(f, v(s * 34, 8, -6), v(s * 34, 27, -6), 5, 5, t.accent, METAL)
		end
		for i, x in { -13, 0, 13 } do
			local h = if i == 2 then 38 else 26
			local stack = f * cf(x, 52, -8)
			cyl(stack * cf(0, h / 2, 0), h, 9, t.rock)
			cyl(stack * cf(0, h, 0), 2.4, 10.5, t.glow, NEON)
			ell(stack * cf(3, h + 8, 0), v(12, 10, 11), rgb(188, 168, 190))
			ell(stack * cf(9, h + 18, -2), v(18, 13, 15), rgb(216, 200, 214))
		end
		cog(f * cf(-31, 13, 17), 10, 4, rgb(150, 112, 88), t.glow)
		cog(f * cf(31, 15, 16) * ang(0, 0, 0.3), 12, 4, rgb(118, 92, 96), t.glow)
		box(f * cf(0, 1, 25), v(18, 2.4, 25), t.glow, NEON)
		box(f * cf(0, -18, 37.6), v(18, 40, 2.4), t.glow, NEON)
	end

	-- 3. Twin storm coils arcing over stacked canyon mesas. 45 parts.
	landmarks[3] = function(f, t)
		island(f, 80, 66, 46, t)
		for _, s in { -1, 1 } do
			local c = f * cf(s * 21, 0, 4)
			cyl(c * cf(0, 3, 0), 6, 20, t.rock)
			cyl(c * cf(0, 26, 0), 46, 7, t.main, METAL)
			for k = 0, 4 do
				cyl(c * cf(0, 11 + k * 7.5, 0), 2.4, 16 - k * 1.3, if k % 2 == 0 then t.glow else t.accent, NEON)
			end
			ell(c * cf(0, 52, 0), v(23, 9, 23), t.main, METAL)
			ell(c * cf(0, 60, 0), v(9, 9, 9), t.glow, NEON)
		end
		zigzag(f, { v(-17, 60, 4), v(-9, 66, 5), v(-4, 57, 4), v(4, 65, 3), v(9, 56, 4), v(17, 60, 4) }, 1.8, GOLD)
		for i, m in { v(-29, 22, -20), v(0, 34, -24), v(29, 27, -19) } do
			local g = f * cf(m.X, 0, m.Z) * ang(0, i * 0.5, 0)
			box(g * cf(0, m.Y * 0.25, 0), v(24, m.Y * 0.5, 20), t.rock)
			box(g * cf(0, m.Y * 0.62, 0) * ang(0, 0.2, 0), v(19, m.Y * 0.26, 16), t.top)
			box(g * cf(0, m.Y * 0.88, 0) * ang(0, -0.15, 0), v(22, m.Y * 0.26, 18), rgb(238, 164, 112))
		end
		-- A balanced stone bridge behind the coils.
		beam(f, v(-29, 24, -20), v(0, 38, -24), 9, 5, t.rock)
		beam(f, v(0, 38, -24), v(29, 29, -19), 9, 5, t.rock)
		crystal(f * cf(-6, 0, 24) * ang(0, 0, 0.2), 15, 5, t.accent, NEON)
		crystal(f * cf(6, 0, 23) * ang(0, 0, -0.25), 11, 4, t.glow, NEON)
	end

	-- 4. A skyscraper blossom above a triple waterfall. 48 parts.
	landmarks[4] = function(f, t)
		island(f, 78, 74, 46, t)
		beam(f, v(0, -2, -8), v(-5, 34, -10), 8, 8, t.main)
		beam(f, v(-5, 32, -10), v(0, 62, -3), 6.5, 6.5, t.main)
		local bloom = f * cf(0, 65, 0) * ang(-0.3, 0, 0)
		for k = 0, 9 do
			ell(bloom * ang(0, 0, k * PI / 5) * cf(20, 0, -1) * ang(0, 0.25, 0), v(28, 13, 4),
				if k % 2 == 0 then t.accent else rgb(255, 162, 214))
		end
		for k = 0, 5 do
			ell(bloom * ang(0, 0, k * PI / 3 + 0.3) * cf(9, 0, 3) * ang(0, 0.45, 0), v(16, 9, 4), rgb(255, 214, 236))
		end
		ell(bloom * cf(0, 0, 5), v(13, 13, 8), GOLD, NEON)
		for i, leaf in { v(0.35, 14, 40), v(PI - 0.35, 20, 44), v(-0.5, 30, 30), v(PI + 0.5, 36, 32) } do
			local g = f * cf(0, leaf.Y, -8) * ang(0, leaf.X, 0) * ang(0, 0, 0.3) * cf(leaf.Z / 2, 0, 0)
			ell(g, v(leaf.Z, 2.4, 14), if i % 2 == 0 then t.main else rgb(82, 190, 104))
			box(g * cf(0, 1.1, 0), v(leaf.Z * 0.8, 0.8, 1), t.glow, NEON)
		end
		for i, x in { -22, 0, 22 } do
			local h = 14 - math.abs(i - 2) * 4
			box(f * cf(x, h / 2, 20), v(17, h, 15), t.rock, ROCK)
			local water = box(f * cf(x, h / 2 - 24, 37.5), v(12, h + 48, 1.6), rgb(112, 232, 255), NEON)
			water.Transparency = 0.25
			ell(f * cf(x, -48, 38), v(20, 9, 13), CREAM)
		end
		box(f * cf(0, 0.4, 32), v(60, 1.6, 11), rgb(112, 232, 255), NEON)
		mushroom(f * cf(-32, 0, -4), 17, t.accent, false)
		mushroom(f * cf(33, 0, 0), 13, rgb(255, 190, 92), false)
		mushroom(f * cf(27, 0, -20), 21, t.glow, true)
	end

	-- 5. A marble quarry cut out of a cloud, with a crane and giant pickaxe. 50 parts.
	landmarks[5] = function(f, t)
		island(f, 80, 74, 42, t)
		for i = 0, 4 do
			box(f * cf(-10 + i * 2.5, 4 + i * 8, -6 - i * 4.5), v(56 - i * 9, 8, 42 - i * 7), if i % 2 == 0 then t.main else rgb(238, 242, 255))
		end
		for _, c in { v(-34, 2, 25), v(30, 0, 22), v(-38, 5, -10), v(36, 3, -14), v(-20, -3, 36), v(12, -5, 37), v(0, 1, -36) } do
			ell(f * cf(c.X, c.Y - 3, c.Z), v(30, 17, 23), CREAM)
		end
		-- Pickaxe buried in the top step.
		local pick = f * cf(-5, 44, -14) * ang(0.15, 0, -0.5)
		box(pick * cf(0, 20, 0), v(4, 50, 4), rgb(168, 112, 88))
		box(pick * cf(0, 44, 0), v(10, 7, 6), t.accent, METAL)
		for _, s in { -1, 1 } do
			wedge(pick * cf(s * 14, 43, 0) * ang(0, -s * PI / 2, 0), v(5, 7, 18), t.glow, NEON)
		end
		-- Crane.
		local mast = f * cf(29, 0, 2)
		box(mast * cf(0, 34, 0), v(5, 68, 5), t.accent)
		box(mast * cf(-15, 66, 0), v(60, 4, 4), t.accent)
		box(mast * cf(11, 61, 0), v(9, 9, 8), t.rock)
		box(mast * cf(0, 72, 0), v(8, 8, 8), rgb(72, 84, 132))
		box(mast * cf(-38, 53, 0), v(0.8, 24, 0.8), INK)
		box(mast * cf(-38, 36, 0) * ang(0, 0.4, 0), v(13, 11, 13), rgb(246, 248, 255))
		beam(mast, v(0, 76, 0), v(-32, 68, 0), 1.2, 1.2, INK)
		beam(mast, v(0, 76, 0), v(13, 68, 0), 1.2, 1.2, INK)
		for k = 0, 3 do
			local s = if k % 2 == 0 then 1 else -1
			beam(mast, v(-s * 4, 6 + k * 14, 3.2), v(s * 4, 18 + k * 14, 3.2), 1.6, 1.2, CREAM)
		end
		crystal(f * cf(-24, 0, 21) * ang(0, 0, 0.25), 25, 7, t.glow, NEON)
		crystal(f * cf(-15, 0, 24) * ang(0, 0, -0.15), 16, 5, rgb(196, 170, 255), NEON)
		crystal(f * cf(12, 0, 24) * ang(0, 0, 0.12), 20, 6, t.glow, NEON)
		crystal(f * cf(21, 0, 19) * ang(0, 0, -0.3), 13, 5, rgb(196, 170, 255), NEON)
	end

	-- 6. A captured star held by crystal claws, trailing a comet. 41 parts.
	landmarks[6] = function(f, t)
		island(f, 72, 72, 50, t)
		star(f * cf(0, 60, 0) * ang(-0.12, 0, 0.15), 31, 6, t.glow, rgb(255, 250, 206))
		for k = 0, 3 do
			local g = f * ang(0, k * PI / 2 + PI / 4, 0)
			beam(g, v(0, -2, 27), v(0, 24, 32), 7, 7, t.main)
			spindle(g, v(0, 20, 32), v(0, 44, 21), 7, t.accent, NEON)
		end
		for i, c in { v(-15, 24, 12), v(14, 19, 15), v(0, 30, -14), v(-4, 15, 20) } do
			crystal(f * cf(c.X, 0, c.Z) * ang(0, i, 0.16 * (if i % 2 == 0 then 1 else -1)), c.Y, 6, if i % 2 == 0 then t.accent else rgb(112, 206, 255), NEON)
		end
		local trail = { v(34, 78, -8), v(50, 88, -14), v(64, 100, -20), v(77, 113, -26), v(88, 126, -32) }
		for i, p in trail do
			ell(f * cf(p) * ang(0, 0, 0.75), v(23 - i * 2, 11 - i * 1.6, 9 - i), if i % 2 == 0 then t.accent else t.glow, NEON)
		end
	end

	-- The colossal finish ring: a friendly star beast whose jaws are the exit. 40 parts.
	local function finishRing(d: number)
		local t = THEMES[6]
		local f = M.frame(d, 0, 12)
		for k = 0, 23 do
			box(f * ang(0, 0, k * PI / 12) * cf(0, 56, 0), v(15.2, 5, 6), if k % 2 == 0 then t.glow else t.main, if k % 2 == 0 then NEON else SMOOTH)
		end
		for k = -4, 4 do
			wedge(f * ang(0, 0, k * PI / 12) * cf(0, 50.5, 0) * ang(0, 0, PI) * ang(0, PI / 2, 0), v(3, 7, 6), CREAM)
		end
		for _, s in { -1, 1 } do
			ell(f * cf(s * 27, 58, 2), v(15, 17, 10), Color3.new(1, 1, 1))
			ell(f * cf(s * 25, 58, 7), v(7, 10, 3), INK)
			spindle(f, v(s * 41, 42, 0), v(s * 60, 72, 0), 12, t.accent, NEON)
		end
		sign(box(f * cf(0, 64, 0), v(34, 11, 2), INK), "FINISH", "STAR MOUTH", t.glow)
	end

	------------------------------------------------------------------ satellite islands
	-- Each decorates an island of half-width s. 6 to 8 parts.
	local decor: { (CFrame, number, Theme) -> () } = {}
	decor[1] = function(f, s, t)
		palm(f * cf(-s * 0.3, 0, 0), s * 1.1, t)
		ell(f * cf(s * 0.35, s * 0.24, s * 0.2) * ang(0, 0, -0.2), v(s * 0.5, s * 0.65, s * 0.5), t.main)
		ell(f * cf(s * 0.35, s * 0.3, s * 0.4), v(s * 0.2, s * 0.2, s * 0.14), t.accent)
	end
	decor[2] = function(f, s, t)
		cyl(f * cf(0, s * 0.5, 0), s, s * 0.45, t.main)
		cyl(f * cf(0, s, 0), s * 0.1, s * 0.52, t.glow, NEON)
		box(f * cf(s * 0.3, 0.3, s * 0.45), v(s * 0.8, 1.4, s * 0.4), t.glow, NEON)
		crystal(f * cf(-s * 0.5, 0, s * 0.2) * ang(0, 0, 0.25), s * 0.8, s * 0.2, t.accent, NEON)
	end
	decor[3] = function(f, s, t)
		cyl(f * cf(0, s * 0.6, 0), s * 1.2, s * 0.17, t.main, METAL)
		for k = 0, 2 do
			cyl(f * cf(0, s * (0.35 + k * 0.28), 0), s * 0.07, s * (0.55 - k * 0.09), t.glow, NEON)
		end
		ell(f * cf(0, s * 1.3, 0), Vector3.one * s * 0.32, t.accent, NEON)
		crystal(f * cf(s * 0.5, 0, s * 0.3) * ang(0, 0, -0.25), s * 0.6, s * 0.18, t.accent, NEON)
	end
	decor[4] = function(f, s, t)
		mushroom(f * cf(-s * 0.3, 0, 0), s * 0.95, t.accent, false)
		mushroom(f * cf(s * 0.4, 0, s * 0.3), s * 0.55, t.glow, true)
		for _, side in { -1, 1 } do
			ell(f * cf(side * s * 0.35, s * 0.25, -s * 0.4) * ang(0, 0, side * -0.6), v(s * 0.35, s * 1.1, s * 0.1), t.main)
		end
	end
	decor[5] = function(f, s, t)
		box(f * cf(-s * 0.25, s * 0.22, 0) * ang(0, 0.3, 0), v(s * 0.7, s * 0.45, s * 0.6), t.main)
		box(f * cf(-s * 0.2, s * 0.6, 0) * ang(0, 0.7, 0), v(s * 0.42, s * 0.32, s * 0.4), rgb(246, 248, 255))
		crystal(f * cf(s * 0.45, 0, s * 0.25) * ang(0, 0, -0.2), s * 0.95, s * 0.2, t.glow, NEON)
		ell(f * cf(s * 0.75, -2, -s * 0.2), v(s, s * 0.5, s * 0.8), CREAM)
		ell(f * cf(-s * 0.7, -2, s * 0.6), v(s * 0.9, s * 0.42, s * 0.7), CREAM)
	end
	decor[6] = function(f, s, t)
		crystal(f * cf(-s * 0.2, 0, 0) * ang(0, 0, 0.12), s * 1.4, s * 0.28, t.accent, NEON)
		crystal(f * cf(s * 0.35, 0, s * 0.2) * ang(0, 0, -0.25), s * 0.85, s * 0.22, rgb(112, 206, 255), NEON)
		box(f * cf(s * 0.3, s * 1.35, 0) * ang(PI / 4, 0.4, PI / 4), Vector3.one * s * 0.24, t.glow, NEON)
	end

	-- Low ornaments bracketed to the deck edge, clear of rails and basalt columns. 2 parts each.
	local function trackside(index: number, d: number, side: number)
		local t = THEMES[index]
		local f = M.frame(d, side * 42.5, 0)
		box(f * cf(-side * 2.5, -2.2, 0), v(9, 1.4, 5), t.rock)
		local tone = if side > 0 then t.glow else t.accent
		if index == 1 then
			ell(f * cf(0, 0.2, 0), v(4, 5.2, 4), tone)
		elseif index == 2 then
			box(f * cf(0, 0, 0), v(3.4, 4.4, 3.4), tone, NEON)
		elseif index == 3 then
			cyl(f * cf(0, 0, 0), 4.6, 2.6, tone, NEON)
		elseif index == 4 then
			ell(f * cf(0, 0, 0) * ang(0, 0, -side * 0.35), v(3, 5.2, 4.4), tone)
		elseif index == 5 then
			ell(f * cf(0, -0.8, 0), v(5.6, 4, 9), CREAM)
		else
			box(f * cf(0, 0, 0) * ang(PI / 4, 0, PI / 4), v(3, 3, 3), tone, NEON)
		end
	end

	------------------------------------------------------------------ assembly
	for index, t in THEMES do
		local folder = Instance.new("Folder")
		folder.Name = t.name
		folder.Parent = root
		target = folder
		local start = (index - 1) * SECTOR

		-- The first gate sits further in so it does not crowd the finish arches.
		gate(index, start + (if index == 1 then 42 else 22))
		banner(start + 336, index % 6 + 1)
		landmarks[index](M.frame(start + 225, 132, -8) * ang(0, -0.7, 0), t)

		for i, p in { v(80, -10, -126), v(235, 18, -205), v(95, -14, 120), v(355, 10, 132) } do
			local size = 34 + (i * 7 + index * 5) % 15
			local f = M.frame(start + p.X, p.Z, p.Y + index % 3 * 3) * ang(0, if p.Z < 0 then 0.6 else -0.6, 0)
			island(f, size, size * 0.9, size * 0.8, t)
			decor[index](f, size / 2, t)
		end
		for _, offset in { 62, 150, 262, 372 } do
			trackside(index, start + offset, -1)
			trackside(index, start + offset, 1)
		end
	end
	target = root:FindFirstChild("STAR MOUTH") or root
	finishRing(2490)

	------------------------------------------------------------------ sky
	local sky = Instance.new("Folder")
	sky.Name = "Sky"
	sky.Parent = root
	target = sky

	-- Cream clouds drift high around the loop. 36 parts.
	local rng = Random.new(77)
	for i = 0, 11 do
		local x = if i % 2 == 0 then rng:NextNumber(210, 330) else rng:NextNumber(-170, -110)
		local f = M.frame(i * 210 + 60, x, rng:NextNumber(82, 135))
		local s = rng:NextNumber(0.8, 1.35)
		ell(f, v(46, 22, 30) * s, CREAM)
		ell(f * cf(24 * s, -4 * s, 3 * s), v(36, 15, 24) * s, CREAM)
		ell(f * cf(-23 * s, -5 * s, -3 * s), v(34, 14, 24) * s, Color3.new(1, 1, 1))
	end
	-- A cloud sea below keeps the drop soft and gives the islands scale. 20 parts.
	for i = 0, 9 do
		local f = M.frame(i * 252 + 130, if i % 2 == 0 then 78 else -90, -88 - i % 3 * 9)
		ell(f, v(120, 26, 92), CREAM)
		ell(f * cf(38, 6, 26), v(76, 24, 64), Color3.new(1, 1, 1))
	end
	-- Two ringed worlds on the horizon. 6 parts.
	for i, p in { v(720, 230, 640), v(1980, 290, 700) } do
		local f = M.frame(p.X, p.Z, p.Y) * ang(0.35, 0, 0.3)
		local body = if i == 1 then rgb(255, 172, 196) else rgb(176, 156, 255)
		ell(f, Vector3.one * 170, body)
		local ring = cyl(f, 3, 290, if i == 1 then CREAM else GOLD, NEON)
		ring.Transparency = 0.45
		ell(f * cf(150, 58, 40), Vector3.one * 34, if i == 1 then GOLD else rgb(130, 240, 255))
	end
	-- Diamond glints. 18 parts.
	for i = 0, 17 do
		local s = 3 + i % 4
		box(M.frame(i * 140 + 35, if i % 3 == 0 then -70 else 95 + i % 5 * 34, 104 + i * 37 % 70) * ang(PI / 4, i, PI / 4),
			Vector3.one * s, THEMES[i % 6 + 1].glow, NEON)
	end
	-- Translucent aurora ribbons outside the loop. 15 parts.
	for r = 0, 2 do
		local color = ({ rgb(92, 255, 214), rgb(255, 136, 214), rgb(140, 170, 255) })[r + 1]
		local base = 560 + r * 840
		for k = 0, 4 do
			local a = M.frame(base + k * 52, 330, 150 + 22 * math.sin(k * 1.5)).Position
			local b = M.frame(base + (k + 1) * 52, 330, 150 + 22 * math.sin((k + 1) * 1.5)).Position
			beam(CFrame.identity, a, b, 2, 26, color, NEON).Transparency = 0.72
		end
	end

	root:SetAttribute("PartCount", math.min(count, PART_LIMIT))
	if count > PART_LIMIT then
		warn(string.format("Scenery wanted %d parts, capped at %d", count, PART_LIMIT))
	end
	root.Parent = world
	return root
end
