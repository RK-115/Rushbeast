--!strict
-- Rushbeast creatures. Original modular beasts built from primitives, no external assets.
-- Usage: require(Creatures)(world, M, a, b) -> Model
--   a = first element  (0 none, 1 Ember, 2 Volt, 3 Bloom)
--   b = second element (0 none, 1 Ember, 2 Volt, 3 Bloom)
--
-- Models face -Z. Pose parts are named for the companion rig.
local v, rgb, ang = Vector3.new, Color3.fromRGB, CFrame.Angles
local PI = math.pi

local WHITE = rgb(255, 255, 255)
local INK = rgb(20, 20, 36)
local BONE = rgb(255, 243, 214)
local GOLD = rgb(255, 222, 76)
local COAL = rgb(44, 40, 60)

-- Lighter than the track deck so the silhouette always reads.
local HIDES = { [0] = rgb(147,131,213), rgb(247,112,81), rgb(69,174,225), rgb(73,198,150) }
local LIMBS = { [0] = rgb(94,71,159), rgb(185,62,70), rgb(45,99,181), rgb(38,138,122) }
local PINK=rgb(255,131,156)
local CREAM=rgb(255,237,204)
return function(world: Instance, M: any, a: number, b: number): Model
	local model = Instance.new("Model")
	model.Name = if a == 0 then "Peb" elseif b == 0 then M.forms[a] else M.hybrids[a][b]

	local glow: Color3 = M.colors[a] or GOLD
	local accent: Color3 = M.colors[b] or glow
	if a > 0 and a == b then
		-- Pure forms get their own second tone instead of repeating the first.
		accent = ({ GOLD, rgb(226, 250, 255), rgb(255, 150, 206) })[a]
	end
	local hide = HIDES[a]
	if b > 0 then
		hide = hide:Lerp(accent, 0.16)
	end
	local limb = LIMBS[a]

	------------------------------------------------------------------ primitives
	local function make(kind: string, f: CFrame, size: Vector3, color: Color3, lit: boolean?): BasePart
		local o = Instance.new(if kind == "wedge" then "WedgePart" else "Part") :: BasePart
		o.Anchored = true
		o.CanCollide = false
		o.CanTouch = false
		o.CanQuery = false
		o.CastShadow = false
		o.TopSurface = Enum.SurfaceType.Smooth
		o.BottomSurface = Enum.SurfaceType.Smooth
		if kind == "cyl" then
			(o :: Part).Shape = Enum.PartType.Cylinder
		end
		o.Size = size
		o.CFrame = f
		o.Color = color
		o.Material = Enum.Material.SmoothPlastic
		if lit then o.Color=color:Lerp(WHITE,.14) end
		if kind == "ell" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = o
		end
		o.Parent = model
		return o
	end

	local function one(kind: string, p: Vector3, size: Vector3, color: Color3, lit: boolean?, r: Vector3?): BasePart
		local t = r or Vector3.zero
		return make(kind, CFrame.new(p) * ang(t.X, t.Y, t.Z), size, color, lit)
	end

	-- Authored for the right side (+X) and mirrored to the left.
	local function pair(kind: string, p: Vector3, size: Vector3, color: Color3, lit: boolean?, r: Vector3?)
		local t = r or Vector3.zero
		one(kind, p, size, color, lit, t)
		one(kind, v(-p.X, p.Y, p.Z), size, color, lit, v(t.X, -t.Y, -t.Z))
	end

	-- Stretches a box or ellipsoid from p to q.
	local function link(kind: string, p: Vector3, q: Vector3, w: number, color: Color3, lit: boolean?)
		local d = q - p
		local up = if math.abs(d.Unit.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
		make(kind, CFrame.lookAt((p + q) / 2, q, up), v(w, w, d.Magnitude), color, lit)
	end

	local function links(kind: string, p: Vector3, q: Vector3, w: number, color: Color3, lit: boolean?)
		link(kind, p, q, w, color, lit)
		link(kind, v(-p.X, p.Y, p.Z), v(-q.X, q.Y, q.Z), w, color, lit)
	end

	------------------------------------------------------------------ base, 17 parts
	model.PrimaryPart = one("ell",v(0,0,0),v(4.35,3.8,3.92),hide)
	model.PrimaryPart.Name="Plush"
	one("ell",v(0,-.34,-1.23),v(3.88,2.88,1.84),CREAM)
	one("ell",v(0,-1.02,-.94),v(2.61,1.47,1.87),CREAM)
	for _,s in {-1,1} do
		local function dot(name:string,x:number,y:number,z:number,w:number,h:number,l:number,c:Color3,tilt:number?)
			local o=one("ell",v(s*x,y,z),v(w,h,l),c,false,v(0,0,s*(tilt or 0)))
			o.Name=name
			return o
		end
		dot("Foot",1.08,-1.48,-.38,1.23,1.04,1.65,limb)
		dot("Toe",1.08,-1.51,-1,1.01,.71,.65,CREAM)
		dot("Paw",1.91,-.77,-.81,.94,1.21,.97,hide,-.42)
		dot("Pad",1.89,-.82,-1.22,.55,.57,.29,CREAM)
		dot("Eye",.86,.24,-1.98,1.04,1.23,.54,INK)
		dot("Iris",.86,.025,-2.16,.83,.66,.23,limb)
		dot("Pupil",.86,.32,-2.19,.8,.89,.24,INK)
		dot("Shine",.86-.16*s,.51,-2.31,.37,.38,.13,WHITE)
		dot("Shine",.86+.17*s,.1,-2.30,.16,.17,.1,WHITE)
		dot("Lid",.86,.16,-2.12,.8,.125,.11,INK,-.11).Transparency=1
		dot("Blush",1.35,-.34,-1.9,.68,.34,.23,PINK,.1)
		dot("Muzzle",.205,-.29,-2.144,.56,.45,.26,WHITE)
		dot("Smile",.137,-.433,-2.28,.32,.092,.08,INK,.27)
		if a==0 then
			dot("Ear",1.55,1.41,.03,1.37,1.55,.93,limb,-.58)
			dot("Ear",1.6,1.5,-.35,.8,.87,.38,PINK,-.58)
		end
	end
	one("ell",v(0,-.16,-2.29),v(.33,.21,.19),INK)
	one("ell",v(0,-.525,-2.236),v(.27,.29,.12),PINK).Name="Tongue"

	------------------------------------------------------------------ first-form kits
	if a == 0 then
		-- Peb: stubby horns, blush, a tuft and a lamp on the tail. 11 parts.
		pair("ell",v(.37,1.85,-.54),v(.59,1.02,.58),hide,false,v(.12,0,-.43))
		one("ell",v(0,2.13,-.36),v(.6,1.04,.71),hide,false,v(-.4,0,0))
		one("ell", v(0, 1.45, 1.3), v(0.85, 0.7, 0.5), glow, true, v(-0.85, 0, 0))
		one("ell", v(0, 0.72, 1.9), v(0.65, 0.6, 0.35), glow, true, v(-0.4, 0, 0))
		one("ell", v(0, -0.35, 2.3), v(0.95, 0.9, 1.4), COAL)
		one("ell", v(0, -0.12, 3.1), v(0.75, 0.75, 0.75), glow, true)
	elseif a == 1 then
		-- Ember: furnace cheeks, heavy jaw, bull horns, magma ribs. 12 parts.
		pair("ell", v(2.04, .21, -.47), v(.9, 1.02, .87), glow, true)
		one("ell", v(0, 1.97, -.3), v(1.2, 1.48, .92), GOLD)
		links("ell", v(1, 1.35, -0.1), v(2.05, 2.15, -0.1), 0.85, limb)
		links("ell", v(1.85, 1.95, -0.1), v(2.2, 3.05, -0.35), 0.52, glow, true)
		one("ell", v(0, 1.5, 1.15), v(1.9, 0.42, 0.6), glow, true, v(-0.85, 0, 0))
		one("ell", v(0, 0.8, 1.78), v(2.3, 0.42, 0.5), glow, true, v(-0.4, 0, 0))
		one("ell", v(0, -0.3, 2.35), v(1.1, 1, 1.7), limb)
		one("ell", v(0, 0.15, 3.25), v(0.95, 1.3, 1), glow, true, v(0.4, 0, 0))
		one("ell", v(0, 0.1, 1.98), v(2, 0.38, 0.45), glow, true)
	elseif a == 2 then
		-- Volt: swept ears and side fins, forked tail, bolt down the back. 11 parts.
		pair("ell", v(1.4, 1.75, 0.65), v(0.5, 0.85, 2.7), glow, true, v(-0.5, 0.35, 0))
		pair("wedge", v(2.6, 0.05, 0.6), v(0.25, 2, 2.5), glow, true, v(0, 0, -1.15))
		one("wedge", v(0, 2.15, 0.1), v(0.35, 1.3, 2), limb)
		one("ell", v(0, -0.2, 2.5), v(0.9, 0.85, 1.9), limb)
		pair("wedge", v(0.72, 0.42, 3.3), v(0.25, 1.9, 1.4), glow, true, v(0, 0, -0.72))
		one("wedge", v(0.18, 1.5, 1.35), v(0.34, 0.5, 0.95), GOLD, true, v(0.55, 0, 0.25))
		one("part", v(0, 1.08, 1.75), v(0.95, 0.3, 0.32), GOLD, true, v(-0.5, 0, 0.35))
		one("part", v(-0.15, 0.62, 1.98), v(0.32, 0.85, 0.3), GOLD, true, v(-0.25, 0, -0.45))
	else
		-- Bloom: broad leaf ears, a bud on the brow, layered leaf cape. 11 parts.
		pair("ell", v(2.05, 1.75, 0), v(1.15, 2.5, 0.4), hide:Lerp(glow, 0.45), false, v(-0.15, 0, -0.85))
		pair("ell", v(2.08, 1.78, 0.17), v(0.4, 1.9, 0.24), glow, true, v(-0.15, 0, -0.85))
		link("ell", v(0, 1.6, -0.7), v(0, 2.6, -0.95), 0.42, limb)
		one("ell", v(0, 2.75, -1), v(0.85, 1.1, 0.85), glow, true)
		pair("ell", v(0.95, 0.35, 1.7), v(1.4, 2, 0.45), hide:Lerp(glow, 0.3), false, v(-0.2, 0.5, 0.35))
		one("ell", v(0, 0.95, 1.8), v(1.35, 1.9, 0.42), glow, true, v(-0.5, 0, 0))
		pair("ell", v(0.6, -0.35, 2.6), v(0.75, 0.32, 1.8), glow, false, v(-0.35, 0.45, 0))
	end

	------------------------------------------------------------------ hybrid kits
	local kits: { { () -> () } } = {
		{
			-- Kiln King: a crown of working chimneys. 12 parts.
			function()
				one("cyl", v(0, 1.95, 0.1), v(0.6, 2.5, 2.5), GOLD, false, v(0, 0, PI / 2))
				for k = 0, 4 do
					local t = k * PI * 0.4
					local h = if k == 0 then 2 else 1.35
					local x, z = 0.92 * math.sin(t), 0.1 + 0.92 * math.cos(t)
					one("cyl", v(x, 2.1 + h / 2, z), v(h, 0.68, 0.68), COAL, false, v(0, 0, PI / 2))
					one("ell", v(x, 2.25 + h, z), v(0.55, 0.95, 0.55), if k % 2 == 0 then accent else glow, true)
				end
				one("ell", v(0, 0.95, 3.6), v(0.6, 1.5, 0.7), accent, true, v(0.35, 0, 0))
			end,
			-- Arcjaw: zigzag tusks and a live arc between two back pylons. 12 parts.
			function()
				links("part", v(1.2, -0.95, -2), v(2.65, -0.65, -2.1), 0.42, accent, true)
				links("part", v(2.6, -0.7, -2.1), v(2.4, 0.5, -1.9), 0.36, accent, true)
				links("part", v(2.4, 0.45, -1.9), v(3.3, 1.5, -1.6), 0.28, accent, true)
				links("part", v(0.75, 1.4, 1), v(1.15, 3, 1.5), 0.4, COAL)
				pair("ell", v(1.18, 3.15, 1.55), v(0.72, 0.72, 0.72), accent, true)
				link("part", v(-1.1, 3.15, 1.55), v(0.2, 3.6, 1.55), 0.2, GOLD, true)
				link("part", v(0.15, 3.6, 1.55), v(1.1, 3.15, 1.55), 0.2, GOLD, true)
			end,
			-- Bramblecoal: a wide rack of burning antlers. 12 parts.
			function()
				links("ell", v(0.6, 1.5, 0.3), v(1.7, 3.3, 0.6), 0.5, rgb(110, 72, 56))
				links("ell", v(1.55, 3.05, 0.6), v(3, 4.1, 0.5), 0.42, rgb(110, 72, 56))
				links("ell", v(1.5, 2.95, 0.6), v(1.05, 4.2, 0.7), 0.36, rgb(110, 72, 56))
				pair("ell", v(3.1, 4.3, 0.5), v(0.7, 1.25, 0.7), accent, true, v(0, 0, -0.25))
				pair("ell", v(1.02, 4.4, 0.7), v(0.62, 1.15, 0.62), glow, true)
				pair("ell", v(2.35, 3.35, 0.65), v(1.1, 0.5, 0.75), accent, false, v(0, 0, 0.5))
			end,
		},
		{
			-- Comet Fang: a burning comet for a tail and sabre fangs. 12 parts.
			function()
				one("ell", v(0, 0.55, 3.75), v(1.8, 1.8, 1.8), GOLD, true)
				link("ell", v(0, 0.6, 3.6), v(0, 1.7, 6.2), 1.45, accent, true)
				links("ell", v(0.5, 0.5, 3.6), v(1.45, 1, 5.6), 1, accent, true)
				links("ell", v(0.55, -0.7, -2.1), v(0.7, -1.7, -2.4), 0.34, BONE)
				link("ell", v(0, 1.6, -0.6), v(0, 3.5, 0.7), 0.85, accent, true)
				links("ell", v(0.6, 1.5, -0.4), v(1.1, 2.9, 0.8), 0.65, accent, true)
				pair("ell", v(1.72, 0, -1.1), v(0.7, 0.75, 0.8), accent, true)
				one("ell", v(0, 2.3, -0.35), v(0.5, 1.1, 0.5), GOLD, true, v(0.5, 0, 0))
			end,
			-- Thunderwing: twin storm sails. 13 parts.
			function()
				links("part", v(0.7, 1, 0.9), v(0.95, 4.5, 1.35), 0.26, COAL)
				pair("wedge", v(2.05, 2.75, 1.15), v(0.18, 3.3, 2.2), glow, true, v(0.12, -PI / 2, 0))
				pair("wedge", v(2.5, 2.1, 1.4), v(0.18, 1.9, 3.1), accent, true, v(0.12, -PI / 2, 0))
				pair("ell", v(0.96, 4.6, 1.36), v(0.6, 0.6, 0.6), GOLD, true)
				pair("ell", v(1.72, -0.05, -1.1), v(0.6, 0.5, 0.7), accent, true)
				link("part", v(0.35, 3.9, 0.2), v(-0.35, 3.2, 0.2), 0.3, GOLD, true)
				link("part", v(-0.35, 3.2, 0.2), v(0.35, 3, 0.2), 0.3, GOLD, true)
				link("part", v(0.35, 3, 0.2), v(-0.2, 2.2, 0.2), 0.3, GOLD, true)
			end,
			-- Sparkvine: long cable whiskers ending in lit plugs. 13 parts.
			function()
				links("ell", v(1.3, 0.1, -1.5), v(3.1, 1.1, -0.9), 0.32, limb)
				links("ell", v(2.95, 1, -0.95), v(4, 2.6, 0.5), 0.3, accent, true)
				pair("ell", v(4.05, 2.75, 0.6), v(0.62, 0.8, 0.62), GOLD, true)
				links("ell", v(1.3, -0.3, -1.5), v(3.3, -0.4, -0.6), 0.32, limb)
				links("ell", v(3.15, -0.4, -0.7), v(4.2, 0.6, 1.1), 0.3, accent, true)
				pair("ell", v(4.25, 0.72, 1.2), v(0.62, 0.8, 0.62), GOLD, true)
				one("ell", v(0, 3.1, 0.75), v(1.1, 1.5, 0.35), accent, true, v(0.25, 0, 0))
			end,
		},
		{
			-- Roseflare: a full mane of flame-tipped petals. 13 parts.
			function()
				for k = 0, 8 do
					local t = math.rad(-25 + k * 28.75)
					local color = if k % 2 == 0 then rgb(255, 92, 128) else accent
					make("ell", CFrame.new(0, 0.25, 0.35) * ang(0, 0, t) * CFrame.new(2.35, 0, 0) * ang(0, -0.3, 0),
						v(2.3, 1.55, 0.5), color, k % 2 == 1)
				end
				for k = 0, 3 do
					local t = math.rad(18 + k * 48)
					make("ell", CFrame.new(0, 0.3, 0.95) * ang(0, 0, t) * CFrame.new(1.7, 0, 0) * ang(0, -0.45, 0),
						v(1.5, 0.95, 0.42), GOLD, true)
				end
			end,
			-- Stormroot: coil horns and a jagged root tail. 13 parts.
			function()
				local p, q = v(0.85, 1.4, -0.1), v(2.1, 4.3, 0.3)
				links("part", p, q, 0.36, COAL)
				for k = 1, 3 do
					local size = 1.35 - k * 0.2
					for _, s in { -1, 1 } do
						local from, to = v(s * p.X, p.Y, p.Z), v(s * q.X, q.Y, q.Z)
						make("cyl", CFrame.lookAt(from:Lerp(to, 0.14 + k * 0.2), to) * ang(0, PI / 2, 0),
							v(0.26, size, size), if k == 2 then GOLD else accent, true)
					end
				end
				pair("ell", v(2.15, 4.4, 0.32), v(0.75, 0.75, 0.75), accent, true)
				link("part", v(0, -0.3, 2), v(0.7, 0.5, 3.1), 0.45, limb)
				link("part", v(0.7, 0.45, 3.05), v(-0.4, 1, 3.8), 0.36, accent, true)
				link("part", v(-0.4, 0.95, 3.75), v(0.4, 1.9, 4.6), 0.28, accent, true)
			end,
			-- Groveback: a whole forest growing on its shoulders. 13 parts.
			function()
				one("ell", v(0, 1.3, 0.55), v(3.5, 1.8, 3.1), rgb(104, 190, 82))
				for i, s in { v(0, 1.35, 0.2), v(-1.15, 0.95, 0.95), v(1.15, 1.05, 1) } do
					local h = s.Y
					local leaf = if i == 1 then accent else glow
					link("part", v(s.X, 1.6, s.Z), v(s.X * 1.15, 2.1 + h, s.Z), 0.36, rgb(116, 76, 58))
					one("ell", v(s.X * 1.15, 2.2 + h, s.Z), v(1.75, 1.25, 1.75) * (0.55 + h * 0.4), leaf)
					one("ell", v(s.X * 1.15, 2.85 + h * 1.15, s.Z), v(1.15, 1.1, 1.15) * (0.55 + h * 0.4), leaf:Lerp(WHITE, 0.25), true)
				end
				link("part", v(0.15, 1.3, 1.85), v(0.15, 2.1, 2.2), 0.22, BONE)
				one("ell", v(0.15, 2.2, 2.22), v(0.95, 0.55, 0.95), accent)
				one("ell", v(-0.7, 1.55, 1.85), v(0.45, 0.45, 0.45), GOLD, true)
			end,
		},
	}
	if a > 0 and b > 0 then
		kits[a][b]()
	end

	for _,part in model:GetChildren() do
		if part:IsA("BasePart") and part.Name=="Part" then
			if part.Position.Z>2.15 then part.Name="Tail"
			elseif part.Position.Y>1.4 and math.abs(part.Position.X)>1 and part.Position.Y<2.8 then part.Name="Ear" end
		end
	end
	model:ScaleTo(if b > 0 then 2 elseif a > 0 then 1.45 else 1)
	model.Parent = world
	return model
end
