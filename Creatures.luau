local BALL, BLOCK, WEDGE = Enum.PartType.Ball, Enum.PartType.Block, Enum.PartType.Wedge

-- Feet sit at y=-2 at scale 1. Scaling is about the pivot, so they sit at -2*scale.
return function(world, M, a, b)
	local model = Instance.new("Model")
	model.Name = "Beast_" .. a .. "_" .. b

	local dark = Color3.fromRGB(43, 42, 54)
	local ink = Color3.fromRGB(14, 13, 20)
	local cream = Color3.fromRGB(255, 246, 222)
	local main = M.colors[a] or Color3.fromRGB(190, 255, 80)
	local second = M.colors[b] or main
	local skin = a > 0 and dark:Lerp(main, 0.22) or dark

	local function add(shape, size, pos, color, rot, glow)
		local p = Instance.new("Part")
		p.Shape = shape
		p.Size = size
		p.Color = color
		p.Material = glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		local r = rot or Vector3.zero
		p.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
		p.Parent = model
		return p
	end
	local V = Vector3.new
	local function ball(d, pos, color, glow)
		return add(BALL, V(d, d, d), pos, color, nil, glow)
	end

	local root = add(BLOCK, V(1, 1, 1), Vector3.zero, dark)
	root.Name = "Root"
	root.Transparency = 1
	root.CastShadow = false
	model.PrimaryPart = root

	-- Body and face
	ball(3.4, Vector3.zero, skin)
	ball(2.4, V(0, -0.65, -0.6), main, true)
	add(BLOCK, V(0.75, 0.14, 0.2), V(0, -0.25, -1.78), ink)
	for s = -1, 1, 2 do
		ball(0.95, V(s * 0.65, 0.5, -1.4), cream)
		ball(0.5, V(s * 0.6, 0.5, -1.72), ink)
		add(BLOCK, V(0.85, 0.2, 0.35), V(s * 0.65, 1.1, -1.4), ink, V(0, 0, s * 14))
		for z = -1, 1, 2 do
			add(BLOCK, V(0.9, 0.7, 1), V(s * 0.95, -1.65, z * 0.75), skin)
		end
	end

	-- First element: silhouette
	if a == 1 then -- wide furnace bruiser
		for s = -1, 1, 2 do
			ball(1.7, V(s * 1.6, -0.2, -0.3), main, true)
			add(BLOCK, V(1.3, 1.1, 1.8), V(s * 1.6, 0.9, 0.6), skin, V(0, 0, s * -20))
			add(BLOCK, V(0.5, 1.6, 0.5), V(s * 1.3, 1.9, -0.4), cream, V(0, 0, s * -30))
		end
		add(BLOCK, V(1.1, 1.2, 1.1), V(0, 1.8, 0.5), ink)
	elseif a == 2 then -- swept, finned racer
		for s = -1, 1, 2 do
			add(WEDGE, V(0.3, 2.2, 2.8), V(s * 1.9, 0.5, 0.8), main, V(0, s * 20, s * -35))
			add(WEDGE, V(0.25, 0.9, 1.6), V(s * 1.5, -0.9, 1.1), main, V(0, s * 25, s * -80), true)
		end
		add(WEDGE, V(0.35, 1.8, 2.6), V(0, 1.9, 0.4), main)
	elseif a == 3 then -- tall leaf ears, mossy humps
		for s = -1, 1, 2 do
			add(BLOCK, V(1, 2.2, 0.3), V(s * 1.3, 2.1, -0.2), main, V(0, 0, s * -28))
			add(BLOCK, V(0.75, 0.75, 0.25), V(s * 1.82, 3.08, -0.2), main, V(0, 0, s * -73))
			ball(1.7, V(s * 0.75, 0.8, 0.9), main:Lerp(dark, 0.35))
		end
	else -- stubby horns
		for s = -1, 1, 2 do
			add(BLOCK, V(0.45, 0.8, 0.45), V(s * 0.85, 1.6, -0.2), cream, V(0, 0, s * -25))
		end
	end

	-- Second element: tail and spikes, readable from behind
	if b == 1 then -- rising flame tail, ember crest
		ball(1.4, V(0, -0.3, 1.9), second, true)
		ball(1.05, V(0, 0.4, 2.6), second:Lerp(cream, 0.3), true)
		ball(0.7, V(0, 1.1, 3), second:Lerp(cream, 0.6), true)
		for i = -1, 1 do
			local h = i == 0 and 1.9 or 1.3
			add(WEDGE, V(0.5, h, 0.9), V(i * 0.9, 1.9, 1), second, V(0, 0, i * -18), true)
		end
	elseif b == 2 then -- zigzag bolt tail, twin sails
		for i = 0, 2 do
			local tilt = i % 2 == 0 and -45 or 45
			add(BLOCK, V(0.45, 1.6, 0.4), V(0, i - 0.2, 2 + i * 0.35), second, V(0, 0, tilt), true)
		end
		for s = -1, 1, 2 do
			add(WEDGE, V(0.25, 1.9, 1.6), V(s * 0.9, 2, 0.8), second, V(0, 0, s * -15), true)
		end
	elseif b == 3 then -- vine tail ending in a flower
		ball(0.9, V(0, -0.4, 1.8), second)
		ball(0.7, V(0, 0.1, 2.4), second)
		for i = 0, 4 do
			local t = math.rad(i * 72)
			add(BLOCK, V(0.7, 1.1, 0.25), V(math.sin(t) * 0.85, 0.8 + math.cos(t) * 0.85, 2.8), second, V(0, 0, -i * 72))
		end
		ball(0.8, V(0, 0.8, 2.9), cream, true)
	else -- nub tail
		ball(0.8, V(0, -0.4, 1.8), main, true)
	end

	model:ScaleTo(b > 0 and 2 or a > 0 and 1.45 or 1)
	model.Parent = world
	return model
end
