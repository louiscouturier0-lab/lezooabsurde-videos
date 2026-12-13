-- Le Clos des Abonnés : bibliothèque commune côté serveur (décors + personnages). Généré par roblox/build.py.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
Players.CharacterAutoLoads = false
local W = workspace
W:SetAttribute("EpisodeReady", false)
local old = W:FindFirstChild("Episode")
if old then old:Destroy() end
local F = Instance.new("Folder"); F.Name = "Episode"; F.Parent = W
local sp = W:FindFirstChildOfClass("SpawnLocation"); if sp then sp:Destroy() end
local bp = W:FindFirstChild("Baseplate")
if bp then bp.Color = Color3.fromRGB(86, 150, 70); bp.Material = Enum.Material.Grass; bp.Transparency = 0
	for _, d in ipairs(bp:GetChildren()) do if d:IsA("Texture") or d:IsA("Decal") then d:Destroy() end end end
for _, e in ipairs(Lighting:GetChildren()) do if e:IsA("Atmosphere") or e:IsA("Clouds") then e:Destroy() end end

local V, C, RGB, A = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local R = math.rad
local M = Enum.Material
local function folder(name, parent)
	local f = Instance.new("Folder"); f.Name = name; f.Parent = parent or F; return f
end
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true
	p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or M.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function ball(parent, name, size, cf, color, mat) return part(parent, name, size, cf, color, mat, Enum.PartType.Ball) end
-- cylindre debout (axe vertical)
local function cyl(parent, name, height, diam, cf, color, mat)
	return part(parent, name, V(height, diam, diam), cf * A(0, 0, R(90)), color, mat, Enum.PartType.Cylinder)
end
local function wedge(parent, name, size, cf, color, mat)
	local p = Instance.new("WedgePart")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or M.SmoothPlastic; p.Parent = parent
	return p
end
local function light(p, color, bright, range, kind)
	local l = Instance.new(kind or "PointLight"); l.Color = color; l.Brightness = bright; l.Range = range; l.Shadows = true; l.Parent = p
	return l
end
-- panneau : texte sur la face avant (-Z de la pièce)
local function sign(parent, name, size, cf, bg, txt, fg, font)
	local p = part(parent, name, size, cf, bg)
	local g = Instance.new("SurfaceGui"); g.Name = "Gui"; g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 60; g.LightInfluence = 0.3; g.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "Text"; t.Size = UDim2.fromScale(0.92, 0.88); t.Position = UDim2.fromScale(0.04, 0.06)
	t.BackgroundTransparency = 1; t.Text = txt; t.TextScaled = true; t.TextColor3 = fg; t.Font = font or Enum.Font.FredokaOne; t.Parent = g
	return p
end
-- maison : cf = base au sol, porte vers -Z local
local function house(parent, cf, wall, roof, o)
	o = o or {}
	local m = Instance.new("Model"); m.Name = o.name or "House"; m.Parent = parent
	local w, d, h = o.w or 16, o.d or 14, o.h or 12
	part(m, "Body", V(w, h, d), cf * C(0, h / 2, 0), wall, M.Concrete)
	part(m, "Roof1", V(w + 2, 2, d + 2), cf * C(0, h + 1, 0), roof, M.Slate)
	part(m, "Roof2", V(w - 3, 2, d - 3), cf * C(0, h + 3, 0), roof, M.Slate)
	part(m, "Roof3", V(w - 8, 2, d - 8), cf * C(0, h + 5, 0), roof, M.Slate)
	part(m, "Door", V(3.5, 6, 0.4), cf * C(0, 3, -d / 2 - 0.1), o.door or RGB(110, 70, 40), M.Wood)
	local lit = o.lit
	for _, s in ipairs({-1, 1}) do
		part(m, "Win", V(3.5, 3, 0.4), cf * C(s * w * 0.3, h * 0.6, -d / 2 - 0.1), lit and RGB(255, 210, 130) or RGB(70, 100, 140), lit and M.Neon or M.Glass)
		part(m, "Shut", V(1.2, 3.2, 0.3), cf * C(s * w * 0.3 + s * 2.4, h * 0.6, -d / 2 - 0.15), o.shut or RGB(80, 130, 90), M.Wood)
	end
	part(m, "Chimney", V(2, 5, 2), cf * C(w * 0.3, h + 4, d * 0.2), RGB(150, 90, 70), M.Brick)
	return m
end
local function tree(parent, x, z, s, leaf)
	s = s or 1
	part(parent, "Trunk", V(1.6, 8, 1.6) * s, C(x, 4 * s, z), RGB(90, 60, 40), M.Wood)
	ball(parent, "Leaves", V(10, 10, 10) * s, C(x, 11 * s, z), leaf or RGB(50, 110, 55), M.Grass)
end
local function lamppost(parent, x, z, on)
	part(parent, "Pole", V(0.6, 12, 0.6), C(x, 6, z), RGB(40, 44, 50), M.Metal)
	local b = part(parent, "Bulb", V(1.4, 0.8, 1.4), C(x, 12.2, z), RGB(255, 222, 150), M.Neon)
	if on then light(b, RGB(255, 210, 140), 2, 26) end
	return b
end
-- rue de village le long de X (centre z = cz) : maisons de chaque côté, trottoirs, lampadaires
local WALLS = {RGB(242, 225, 194), RGB(230, 211, 240), RGB(207, 232, 208), RGB(245, 208, 192), RGB(208, 223, 245), RGB(250, 240, 200)}
local ROOFS = {RGB(192, 80, 59), RGB(91, 107, 191), RGB(63, 143, 58), RGB(181, 82, 59), RGB(122, 75, 155), RGB(170, 70, 60)}
local function street(parent, cx, cz, len, o)
	o = o or {}
	local f = folder("Street", parent)
	part(f, "Road", V(len, 0.2, 14), C(cx, 0.1, cz), RGB(60, 62, 70), M.Asphalt)
	for x = cx - len / 2 + 4, cx + len / 2 - 4, 12 do part(f, "Line", V(5, 0.22, 0.5), C(x, 0.12, cz), RGB(240, 235, 220)) end
	part(f, "WalkN", V(len, 0.5, 6), C(cx, 0.25, cz + 10), RGB(205, 200, 190), M.Concrete)
	part(f, "WalkS", V(len, 0.5, 6), C(cx, 0.25, cz - 10), RGB(205, 200, 190), M.Concrete)
	local k = o.seed or 0
	for x = cx - len / 2 + 12, cx + len / 2 - 12, 24 do
		k = k + 1
		if not (o.skipN and o.skipN(x)) then house(f, C(x, 0.5, cz + 22), WALLS[k % 6 + 1], ROOFS[k % 6 + 1], {lit = o.lit and k % 3 == 0}) end
		if not (o.skipS and o.skipS(x)) then house(f, C(x + 12, 0.5, cz - 22) * A(0, math.pi, 0), WALLS[(k + 3) % 6 + 1], ROOFS[(k + 2) % 6 + 1], {lit = o.lit and k % 4 == 0}) end
	end
	for x = cx - len / 2 + 6, cx + len / 2 - 6, 24 do lamppost(f, x, cz + 7.6, o.lit); lamppost(f, x + 12, cz - 7.6, o.lit) end
	return f
end
-- pièce : cf = centre du sol ; murs gauche/droite/fond (+Z), ouverte vers -Z (caméra)
local function room(parent, cf, w, d, h, wall, floor, o)
	o = o or {}
	local f = folder(o.name or "Room", parent)
	part(f, "Floor", V(w, 0.4, d), cf * C(0, 0.2, 0), floor or RGB(150, 100, 70), o.floorMat or M.WoodPlanks)
	part(f, "Back", V(w, h, 0.6), cf * C(0, h / 2, d / 2), wall, o.wallMat or M.SmoothPlastic)
	part(f, "Left", V(0.6, h, d), cf * C(-w / 2, h / 2, 0), wall, o.wallMat or M.SmoothPlastic)
	part(f, "Right", V(0.6, h, d), cf * C(w / 2, h / 2, 0), wall, o.wallMat or M.SmoothPlastic)
	part(f, "Ceil", V(w, 0.4, d), cf * C(0, h, 0), o.ceil or RGB(240, 235, 225))
	if o.front then part(f, "Front", V(w, h, 0.6), cf * C(0, h / 2, -d / 2), wall, o.wallMat or M.SmoothPlastic) end
	local lamp = part(f, "Lamp", V(2, 0.4, 2), cf * C(0, h - 0.4, 0), RGB(255, 240, 210), M.Neon)
	light(lamp, RGB(255, 235, 205), o.bright or 1.6, math.max(w, d) * 1.2)
	return f
end
local function tableP(parent, cf, w, d, color)
	local f = folder("Table", parent)
	part(f, "Top", V(w, 0.5, d), cf * C(0, 3, 0), color or RGB(160, 110, 70), M.Wood)
	for _, s in ipairs({{-1, -1}, {1, -1}, {-1, 1}, {1, 1}}) do part(f, "Leg", V(0.4, 3, 0.4), cf * C(s[1] * (w / 2 - 0.5), 1.5, s[2] * (d / 2 - 0.5)), color or RGB(140, 95, 60), M.Wood) end
	return f
end

------------------------------------------------------------------ personnages R15
local SKIN = RGB(245, 205, 165)
local function attach(m, partName, size, offset, color, mat, shape, name)
	local base = m:FindFirstChild(partName)
	local p = Instance.new("Part")
	p.Size = size; p.Color = color; p.Material = mat or M.SmoothPlastic
	if shape then p.Shape = shape end
	p.CanCollide = false; p.Anchored = false; p.Massless = true; p.CastShadow = true
	p.CFrame = base.CFrame * offset
	local w = Instance.new("WeldConstraint"); w.Part0 = base; w.Part1 = p; w.Parent = p
	p.Name = name or "Acc"
	p.Parent = m
	return p
end
-- o : torso, legs, skin, arms (couleur des manches), hair, style (short|long|tails|bun|spiky|bald|curly), hat {kind, color},
--     beard, mustache, glasses, tie, apron, kid (true = enfant), scale
local function makeChar(name, o)
	local d = Instance.new("HumanoidDescription")
	local skin = o.skin or SKIN
	d.HeadColor = skin; d.TorsoColor = o.torso or RGB(80, 120, 200)
	d.LeftArmColor = skin; d.RightArmColor = skin
	d.LeftLegColor = o.legs or RGB(50, 60, 90); d.RightLegColor = o.legs or RGB(50, 60, 90)
	local s = o.scale or (o.kid and 0.82 or 1)
	d.HeightScale = s; d.WidthScale = o.wide or (o.kid and 0.9 or 1); d.DepthScale = o.wide or (o.kid and 0.9 or 1); d.HeadScale = o.kid and 1.05 or 1
	d.BodyTypeScale = 0; d.ProportionScale = 0
	local m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	m.Name = name
	local hum = m.Humanoid
	m.HumanoidRootPart.Anchored = true
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.DisplayName = " "; hum.NameDisplayDistance = 0
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
	local an = m:FindFirstChild("Animate"); if an then an:Destroy() end
	if not m.Head:FindFirstChildOfClass("Decal") then
		local fd = Instance.new("Decal"); fd.Name = "face"; fd.Face = Enum.NormalId.Front; fd.Texture = o.face or "rbxasset://textures/face.png"; fd.Parent = m.Head
	end
	local sl = o.arms or o.torso
	if sl then for _, n in ipairs({"LeftUpperArm", "RightUpperArm"}) do m[n].Color = sl end end
	if o.longSleeves and sl then for _, n in ipairs({"LeftLowerArm", "RightLowerArm"}) do m[n].Color = sl end end
	local hc, st = o.hair, o.style or "short"
	if hc and st ~= "bald" then
		attach(m, "Head", V(1.35, 0.45, 1.35), C(0, 0.62, 0.05), hc, M.SmoothPlastic, nil, "Hair")
		if st == "long" or st == "tails" or st == "bun" or st == "curly" then attach(m, "Head", V(1.35, st == "long" and 1.6 or 1.0, 0.4), C(0, st == "long" and -0.15 or 0.15, 0.55), hc, nil, nil, "HairBack") end
		if st == "tails" then
			attach(m, "Head", V(0.45, 0.9, 0.45), C(-0.85, 0.05, 0.25), hc, nil, nil, "TailL")
			attach(m, "Head", V(0.45, 0.9, 0.45), C(0.85, 0.05, 0.25), hc, nil, nil, "TailR")
		elseif st == "bun" then
			attach(m, "Head", V(0.8, 0.8, 0.8), C(0, 0.95, 0.35), hc, nil, Enum.PartType.Ball, "Bun")
		elseif st == "spiky" then
			for i = -1, 1 do attach(m, "Head", V(0.4, 0.6, 0.4), C(i * 0.4, 0.95, 0.1) * A(0, 0, R(-i * 15)), hc, nil, nil, "Spike") end
		elseif st == "curly" then
			for i = -1, 1, 2 do attach(m, "Head", V(0.7, 0.7, 0.7), C(i * 0.7, 0.35, 0.2), hc, nil, Enum.PartType.Ball, "Curl") end
		end
	end
	if o.hat then
		local k, c = o.hat.kind, o.hat.color
		if k == "top" then
			attach(m, "Head", V(1.5, 0.15, 1.5), C(0, 0.72, 0), c, nil, nil, "HatBrim")
			attach(m, "Head", V(1.0, 1.1, 1.0), C(0, 1.3, 0), c, nil, nil, "Hat")
		elseif k == "cap" then
			attach(m, "Head", V(1.3, 0.4, 1.3), C(0, 0.72, 0), c, nil, nil, "Hat")
			attach(m, "Head", V(1.1, 0.12, 0.8), C(0, 0.58, -0.85), c, nil, nil, "HatBrim")
		elseif k == "beret" then
			attach(m, "Head", V(1.5, 0.35, 1.5), C(0.1, 0.78, 0), c, nil, nil, "Hat")
		elseif k == "chef" then
			attach(m, "Head", V(1.3, 1.4, 1.3), C(0, 1.25, 0), c, nil, nil, "Hat")
		elseif k == "helmet" then
			attach(m, "Head", V(1.5, 0.8, 1.5), C(0, 0.6, 0), c, M.SmoothPlastic, Enum.PartType.Ball, "Hat")
		elseif k == "santa" then
			attach(m, "Head", V(1.4, 0.4, 1.4), C(0, 0.68, 0), RGB(250, 250, 250), M.Fabric, nil, "HatBrim")
			attach(m, "Head", V(1.1, 1.0, 1.1), C(0.1, 1.2, 0.1) * A(0, 0, R(-15)), c, M.Fabric, nil, "Hat")
			attach(m, "Head", V(0.45, 0.45, 0.45), C(0.45, 1.75, 0.1), RGB(250, 250, 250), M.Fabric, Enum.PartType.Ball, "Pompom")
		end
	end
	if o.beard then
		attach(m, "Head", V(1.1, o.longBeard and 1.6 or 0.9, 0.35), C(0, o.longBeard and -0.9 or -0.55, -0.48), o.beard, M.SmoothPlastic, nil, "Beard")
	end
	if o.mustache then attach(m, "Head", V(0.85, 0.18, 0.15), C(0, -0.28, -0.62), o.mustache, nil, nil, "Moustache") end
	if o.glasses then
		for _, sx in ipairs({-0.27, 0.27}) do attach(m, "Head", V(0.42, 0.34, 0.08), C(sx, 0.05, -0.62), o.glasses, M.Glass, nil, "Glass") end
		attach(m, "Head", V(1.0, 0.08, 0.06), C(0, 0.12, -0.63), RGB(30, 30, 30), nil, nil, "GlassBar")
	end
	if o.tie then attach(m, "UpperTorso", V(0.3, 1.2, 0.05), C(0, -0.1, -0.53), o.tie, nil, nil, "Tie") end
	if o.apron then attach(m, "UpperTorso", V(1.6, 2.6, 0.08), C(0, -0.9, -0.55), o.apron, M.Fabric, nil, "Apron") end
	if o.scarf then attach(m, "UpperTorso", V(1.7, 0.45, 1.2), C(0, 0.8, 0), o.scarf, M.Fabric, nil, "Scarf") end
	if o.belly then attach(m, "UpperTorso", V(2.1, 1.8, 1.4), C(0, -0.5, -0.2), o.torso, nil, Enum.PartType.Ball, "Belly") end
	m.Parent = F
	-- hauteur du pivot au-dessus des pieds (lue par le client pour poser les personnages au sol)
	m:PivotTo(C(0, 200, 0))
	local minY = math.huge
	for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") and p.Name:find("Foot") then minY = math.min(minY, p.Position.Y - p.Size.Y / 2) end end
	m:SetAttribute("H", 200 - minY)
	m:PivotTo(C(0, -200, 0))
	return m
end
-- objet composé (Model) ancré, déplacé par le client avec PivotTo
local function model(name, parent)
	local m = Instance.new("Model"); m.Name = name; m.Parent = parent or F; return m
end
local function setPivot(m, cf) m.WorldPivot = cf end

------------------------------------------------------------------ ÉPISODE
-- Épisode : le maire est un pigeon
local GRAY, DARK = RGB(150, 155, 165), RGB(90, 95, 110)
-- pigeon construit à l'origine (pieds y = 0, bec vers -Z), pivot à l'origine
local function pigeon(name, s, o)
	o = o or {}
	local m = model(name)
	local body = ball(m, "Body", V(2.4, 2.2, 3.2) * s, C(0, 2.2 * s, 0.2 * s), o.color or GRAY)
	ball(m, "Neck", V(1.5, 1.6, 1.5) * s, C(0, 3.2 * s, -0.9 * s), RGB(110, 150, 130))
	local head = ball(m, "Head", V(1.3, 1.3, 1.3) * s, C(0, 3.9 * s, -1.2 * s), o.color or GRAY)
	wedge(m, "Beak", V(0.35, 0.35, 0.7) * s, C(0, 3.75 * s, -2.0 * s) * A(0, math.pi, 0), RGB(240, 170, 60))
	for _, sx in ipairs({-0.45, 0.45}) do
		ball(m, "Eye", V(0.32, 0.32, 0.32) * s, C(sx * s, 4.05 * s, -1.75 * s), RGB(240, 120, 40), M.Neon)
		ball(m, "Pupil", V(0.16, 0.16, 0.16) * s, C(sx * s, 4.05 * s, -1.9 * s), RGB(10, 10, 10))
		part(m, "Wing", V(0.3, 1.5, 2.6) * s, C(sx * 2.6 * s, 2.3 * s, 0.4 * s) * A(R(-10), 0, 0), DARK)
		part(m, "Leg", V(0.2, 1.2, 0.2) * s, C(sx * 1.1 * s, 0.6 * s, 0), RGB(230, 110, 90))
		part(m, "Foot", V(0.6, 0.15, 0.8) * s, C(sx * 1.1 * s, 0.08 * s, -0.2 * s), RGB(230, 110, 90))
	end
	part(m, "Tail", V(1.6, 0.3, 1.8) * s, C(0, 2.2 * s, 2.0 * s) * A(R(20), 0, 0), DARK)
	if o.sash then
		part(m, "SashB", V(2.55, 0.5, 3.3) * s, C(0, 2.6 * s, 0.1 * s) * A(0, 0, R(30)), RGB(40, 70, 200))
		part(m, "SashW", V(2.6, 0.5, 3.35) * s, C(0, 2.2 * s, 0.1 * s) * A(0, 0, R(30)), RGB(250, 250, 250))
		part(m, "SashR", V(2.55, 0.5, 3.3) * s, C(0, 1.8 * s, 0.1 * s) * A(0, 0, R(30)), RGB(220, 40, 50))
	end
	if o.cap then
		part(m, "Cap", V(1.2, 0.55, 1.2) * s, C(0, 4.65 * s, -1.2 * s), RGB(30, 40, 90))
		part(m, "CapBrim", V(1.1, 0.12, 0.7) * s, C(0, 4.45 * s, -1.95 * s), RGB(30, 40, 90))
		part(m, "Badge", V(0.4, 0.4, 0.05) * s, C(0, 4.7 * s, -1.82 * s), RGB(240, 200, 60), M.Neon)
	end
	if o.bow then
		ball(m, "BowL", V(0.5, 0.4, 0.3) * s, C(-0.3 * s, 4.6 * s, -1.1 * s), RGB(255, 120, 180))
		ball(m, "BowR", V(0.5, 0.4, 0.3) * s, C(0.3 * s, 4.6 * s, -1.1 * s), RGB(255, 120, 180))
	end
	m.WorldPivot = CFrame.new()
	m:PivotTo(C(0, -300, 0))
	return m
end
pigeon("Mayor", 0.9, {sash = true})
pigeon("Cop1", 1.25, {cap = true})
pigeon("Cop2", 1.25, {cap = true})
pigeon("Wife", 0.3, {bow = true, color = RGB(190, 185, 200)})
for i = 1, 6 do pigeon("Small" .. i, 0.4) end

------------------------------------------------------------------ la place et la mairie
local sq = folder("Square")
part(sq, "Plaza", V(140, 0.3, 90), C(0, 0.15, 10), RGB(215, 205, 185), M.Cobblestone)
local mairie = folder("Mairie", sq)
part(mairie, "Body", V(54, 24, 16), C(0, 12, 48), RGB(240, 228, 200), M.Concrete)
part(mairie, "Roof", V(56, 3, 18), C(0, 25.5, 48), RGB(80, 90, 110), M.Slate)
part(mairie, "Roof2", V(40, 3, 12), C(0, 28.5, 48), RGB(80, 90, 110), M.Slate)
part(mairie, "Tower", V(10, 10, 10), C(0, 32, 48), RGB(240, 228, 200), M.Concrete)
part(mairie, "TowerRoof", V(11, 2, 11), C(0, 38, 48), RGB(80, 90, 110), M.Slate)
local clk = cyl(mairie, "Clock", 0.4, 6, C(0, 32, 42.9) * A(R(90), 0, 0), RGB(250, 250, 245))
sign(mairie, "MairieSign", V(20, 3.2, 0.3), C(0, 21, 39.8), RGB(40, 60, 120), "MAIRIE", RGB(255, 230, 120))
for i = -2, 2 do
	if i ~= 0 then part(mairie, "Column", V(1.6, 11, 1.6), C(i * 9, 5.5, 39.3), RGB(250, 245, 235), M.Marble) end
	part(mairie, "Win", V(4, 5, 0.3), C(i * 9, 16, 39.85), RGB(80, 120, 160), M.Glass)
end
part(mairie, "Door", V(6, 9, 0.4), C(0, 4.5, 39.8), RGB(120, 60, 40), M.Wood)
part(mairie, "Steps", V(16, 1, 4), C(0, 0.5, 37), RGB(230, 225, 215), M.Marble)
-- balcon
part(mairie, "Balcony", V(12, 1, 4.5), C(0, 11.5, 37.6), RGB(250, 245, 235), M.Marble)
part(mairie, "Rail", V(12, 2.2, 0.3), C(0, 13.1, 35.5), RGB(60, 60, 70), M.Metal)
-- drapeau
part(mairie, "FlagPole", V(0.4, 10, 0.4), C(6, 42, 48), RGB(200, 200, 205), M.Metal)
part(mairie, "FlagB", V(0.2, 3, 1.6), C(6, 45.5, 46.9), RGB(40, 70, 200))
part(mairie, "FlagW", V(0.2, 3, 1.6), C(6, 45.5, 45.3), RGB(250, 250, 250))
part(mairie, "FlagR", V(0.2, 3, 1.6), C(6, 45.5, 43.7), RGB(220, 40, 50))
-- panneau de la nouvelle loi (le client le fait apparaître)
sign(sq, "LawSign", V(16, 5, 0.3), C(0, -300, 0), RGB(255, 245, 220), "NOUVELLE LOI\nCHAPEAUX INTERDITS", RGB(200, 30, 40))
-- statue réservée aux pigeons
part(sq, "Pedestal", V(6, 7, 6), C(-34, 3.5, 6), RGB(200, 195, 185), M.Marble)
sign(sq, "StatueSign", V(5.6, 2.2, 0.2), C(-34, 4, 2.9), RGB(250, 245, 230), "RÉSERVÉE\nAUX PIGEONS", RGB(40, 40, 40))
local stone = RGB(170, 175, 170)
part(sq, "SLegs", V(2.4, 4, 1.4), C(-34, 9, 6), stone, M.Marble)
part(sq, "SBody", V(3, 4, 1.6), C(-34, 13, 6), stone, M.Marble)
part(sq, "SArm", V(1, 4, 1), C(-35.9, 15, 6) * A(0, 0, R(-30)), stone, M.Marble)
ball(sq, "SHead", V(2, 2, 2), C(-34, 16, 6), stone, M.Marble)
-- miettes obligatoires
for i = 1, 60 do
	part(sq, "Crumb", V(0.35, 0.2, 0.3), C(-14 + (i * 7.31) % 28, 0.4, -6 + (i * 3.77) % 8) * A(0, i, 0), RGB(225, 190, 130))
end
part(sq, "CrumbPost", V(0.4, 6, 0.4), C(8, 3, -2), RGB(90, 90, 100), M.Metal)
sign(sq, "CrumbSign", V(7, 2.6, 0.2), C(8, 6.5, -2.2), RGB(30, 90, 170), "MIETTES\nOBLIGATOIRES", RGB(255, 255, 255))
-- panneau électoral
local bx = 36
part(sq, "BoardPost1", V(0.5, 8, 0.5), C(bx - 9, 4, 4), RGB(90, 70, 50), M.Wood)
part(sq, "BoardPost2", V(0.5, 8, 0.5), C(bx + 9, 4, 4), RGB(90, 70, 50), M.Wood)
sign(sq, "BoardTitle", V(18, 1.6, 0.2), C(bx, 8.6, 3.8), RGB(250, 250, 250), "ÉLECTIONS MUNICIPALES", RGB(30, 30, 80))
sign(sq, "Poster1", V(4, 5, 0.2), C(bx - 6.5, 4.8, 3.8), RGB(255, 230, 120), "VOTEZ\nROUCOULE\n\n« Roucou ! »", RGB(40, 40, 60))
for i = 2, 4 do sign(sq, "Poster" .. i, V(4, 5, 0.2), C(bx - 6.5 + (i - 1) * 4.4, 4.8, 3.8), RGB(235, 235, 235), "\n(personne)", RGB(150, 150, 150)) end
for i = -1, 1, 2 do tree(sq, i * 58, 20, 1.1) end
tree(sq, -55, -12, 1)
tree(sq, 58, -14, 1)
lamppost(sq, -16, 30); lamppost(sq, 16, 30)
street(F, 0, -60, 200, {})

------------------------------------------------------------------ la chambre de papa (x = 300)
local bed = room(F, C(300, 0, 0), 24, 22, 13, RGB(130, 170, 200), RGB(150, 100, 70), {name = "Bedroom", bright = 1})
part(bed, "BedFrame", V(7, 2, 10), C(300, 1.2, 4), RGB(120, 80, 50), M.Wood)
part(bed, "Mattress", V(6.6, 0.8, 9.6), C(300, 2.6, 4), RGB(245, 245, 250), M.Fabric)
part(bed, "Headboard", V(7.4, 5, 0.6), C(300, 2.7, 9.3), RGB(120, 80, 50), M.Wood)
part(bed, "Blanket", V(6.8, 1, 6.4), C(300, 3.2, 2.2), RGB(60, 120, 200), M.Fabric)
part(bed, "Pillow", V(4.5, 0.8, 2), C(300, 3.3, 7.9), RGB(250, 250, 255), M.Fabric)
sign(bed, "Frame", V(5, 3.5, 0.2), C(294, 8, 10.6), RGB(255, 250, 235), "MON\nCHAPEAU\n♥", RGB(120, 60, 40))

------------------------------------------------------------------ le bureau du maire (x = -300)
local off = room(F, C(-300, 0, 0), 30, 24, 16, RGB(160, 50, 60), RGB(120, 80, 55), {name = "Office", bright = 1.4})
local desk = tableP(off, C(-300, 0, 4), 12, 5, RGB(110, 70, 40))
part(off, "Chair", V(4, 8, 1), C(-300, 4, 9), RGB(60, 30, 30), M.Fabric)
sign(off, "Portrait", V(6, 7, 0.3), C(-306, 9, 11.6), RGB(230, 200, 120), "MONSIEUR\nLE MAIRE\n\nROUCOULE", RGB(80, 40, 20))
part(off, "OffFlagB", V(0.2, 4, 1.6), C(-292, 9, 11.3) * A(0, R(90), 0), RGB(40, 70, 200))
part(off, "OffFlagW", V(0.2, 4, 1.6), C(-290.4, 9, 11.3) * A(0, R(90), 0), RGB(250, 250, 250))
part(off, "OffFlagR", V(0.2, 4, 1.6), C(-288.8, 9, 11.3) * A(0, R(90), 0), RGB(220, 40, 50))
part(off, "Stamp", V(0.8, 1, 0.8), C(-297, 3.75, 3), RGB(40, 40, 40))
part(off, "Paper", V(2, 0.05, 2.6), C(-302, 3.28, 3.5), RGB(250, 250, 245))

------------------------------------------------------------------ personnages
local kid = makeChar("Kid", {kid = true, torso = RGB(250, 200, 60), legs = RGB(60, 80, 150), hair = RGB(110, 60, 30), style = "tails"})
local dad = makeChar("Dad", {torso = RGB(70, 120, 190), legs = RGB(60, 60, 70), hair = RGB(90, 55, 30), mustache = RGB(90, 55, 30)})
-- chapeau de papa et nid : pièces ancrées, placées par le client sur sa tête
part(F, "DadHatBrim", V(1.9, 0.15, 1.9), C(0, -300, 0), RGB(110, 70, 40), M.Fabric)
part(F, "DadHatTop", V(1.25, 1.0, 1.25), C(0, -300, 0), RGB(110, 70, 40), M.Fabric)
part(F, "DadHatBand", V(1.3, 0.25, 1.3), C(0, -300, 0), RGB(40, 30, 30), M.Fabric)
local nest = model("Nest")
cyl(nest, "NestBase", 0.5, 2.0, C(0, 0.25, 0), RGB(130, 95, 55), M.Grass)
for i = 0, 9 do part(nest, "Twig", V(0.15, 0.15, 1.0), C(math.cos(i * 0.63) * 0.95, 0.5, math.sin(i * 0.63) * 0.95) * A(0, -i * 0.63, R(20)), RGB(110, 75, 40), M.Wood) end
for i = 0, 2 do ball(nest, "Egg", V(0.38, 0.5, 0.38), C(-0.4 + i * 0.4, 0.6, 0.35), RGB(250, 248, 240)) end
nest.WorldPivot = CFrame.new(); nest:PivotTo(C(0, -300, 0))
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(150, 110, 200), RGB(240, 150, 60), RGB(90, 150, 220), RGB(200, 200, 90), RGB(230, 120, 170), RGB(120, 120, 130)}
for i = 1, 8 do
	makeChar("P" .. i, {torso = cols[i], legs = RGB(40 + i * 10, 50, 70), hair = ({RGB(40, 30, 20), RGB(200, 160, 80), RGB(120, 60, 30), RGB(230, 230, 230)})[i % 4 + 1],
		style = ({"short", "long", "bun", "spiky", "curly"})[i % 5 + 1], skin = i % 3 == 0 and RGB(160, 110, 80) or nil,
		hat = ({{kind = "beret", color = RGB(40, 40, 50)}, {kind = "cap", color = RGB(200, 50, 50)}, {kind = "top", color = RGB(30, 30, 35)}, {kind = "beret", color = RGB(120, 40, 60)}})[i % 4 + 1]})
end

W:SetAttribute("EpisodeReady", true)
print("EPISODE SERVER OK")
