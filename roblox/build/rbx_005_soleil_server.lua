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
-- Épisode : le soleil qui se lève quand on lui dit bonjour
local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
sky.SunAngularSize = 0; sky.MoonAngularSize = 0; sky.Parent = Lighting
street(F, 0, 0, 220, {lit = true})
-- la colline (centre 0, -5, 110 ; rayons 60 x 25 x 40)
local hill = folder("Hill")
ball(hill, "Hill", V(120, 50, 80), C(0, -5, 110), RGB(90, 160, 70), M.Grass)
ball(hill, "Hill2", V(90, 30, 60), C(-70, -5, 120), RGB(80, 150, 65), M.Grass)
ball(hill, "Hill3", V(90, 34, 60), C(70, -5, 125), RGB(80, 150, 65), M.Grass)
for i = 0, 10 do
	local z = 72 + i * 3.8
	local y = -5 + 25 * math.sqrt(math.max(0, 1 - ((z - 110) / 40) ^ 2))
	local u = (z - 110) / 40
	local dydz = -25 * u / (40 * math.sqrt(math.max(0.01, 1 - u * u)))
	part(hill, "Path", V(3, 0.3, 4), C(0, y + 0.1, z) * A(-math.atan(dydz), 0, 0), RGB(200, 170, 120), M.Ground)
end
part(hill, "Bench", V(4, 1, 1.5), C(4, 20.4, 110), RGB(120, 80, 50), M.Wood)
sign(hill, "HillSign", V(5, 1.8, 0.2), C(-4, 21.8, 106), RGB(250, 240, 210), "POINT DE VUE\nDU SOLEIL", RGB(90, 60, 30))
part(hill, "HillSignPost", V(0.3, 2.6, 0.3), C(-4, 20, 106.1), RGB(90, 60, 30), M.Wood)
-- la grue cachée derrière la colline
local crane = folder("Crane")
part(crane, "Tower", V(3, 46, 3), C(0, 23, 172), RGB(240, 190, 40), M.Metal)
for y = 4, 44, 5 do part(crane, "Brace", V(3.2, 0.4, 3.2), C(0, y, 172), RGB(60, 60, 60), M.Metal) end
part(crane, "Arm", V(2, 2, 50), C(0, 47, 160), RGB(240, 190, 40), M.Metal)
part(crane, "Counter", V(4, 4, 6), C(0, 46, 186), RGB(90, 90, 100), M.Concrete)
local cab = part(crane, "Cabin", V(7, 6, 7), C(0, 43, 172), RGB(250, 250, 250), M.Metal)
part(crane, "CabWin", V(6, 3, 0.2), C(0, 43.5, 168.4), RGB(120, 170, 220), M.Glass).Transparency = 0.6
sign(crane, "CraneSign", V(0.3, 2.4, 20), C(-1.2, 47, 160) * A(0, R(180), 0), RGB(240, 190, 40), "SOLEIL MUNICIPAL", RGB(40, 40, 40))
local sun = model("SunRig")
local bulb = ball(sun, "Bulb", V(16, 16, 16), C(0, 0, 0), RGB(255, 215, 70), M.Neon)
light(bulb, RGB(255, 230, 160), 4, 120)
part(sun, "Socket", V(6, 5, 6), C(0, 9.5, 0), RGB(170, 170, 180), M.Metal)
part(sun, "Cable", V(0.4, 30, 0.4), C(0, 27, 0), RGB(40, 40, 40))
sun.WorldPivot = CFrame.new(); sun:PivotTo(C(0, -300, 0))
-- intérieur de la cabine (x = 300)
local cabin = room(F, C(300, 0, 0), 14, 10, 9, RGB(230, 230, 235), RGB(90, 90, 100), {name = "CabinIn", floorMat = M.DiamondPlate, bright = 1.4})
part(cabin, "Window", V(14, 5, 0.2), C(300, 5, 4.7), RGB(150, 200, 240), M.Glass).Transparency = 0.5
part(cabin, "Desk", V(10, 3, 2.5), C(300, 1.5, 2.6), RGB(70, 75, 85), M.Metal)
local lever = part(cabin, "Lever", V(0.3, 2.5, 0.3), C(298, 4.2, 2.4), RGB(200, 30, 30), M.Metal)
ball(cabin, "LeverKnob", V(0.7, 0.7, 0.7), C(298, 5.5, 2.4), RGB(200, 30, 30))
sign(cabin, "SunBtn", V(3, 1, 0.2), C(302, 3.3, 1.3) * A(R(-60), 0, 0), RGB(30, 30, 30), "SOLEIL : ON / OFF", RGB(255, 220, 60))
sign(cabin, "Bill", V(5.5, 3.5, 0.2), C(303, 6.4, 4.5), RGB(255, 255, 255), "FACTURE EDF\nde la ville\n\n4 000 000 000 €", RGB(200, 30, 30))
-- la chambre de Gaston (x = -300)
local bed = room(F, C(-300, 0, 0), 22, 18, 12, RGB(220, 200, 160), RGB(150, 100, 70), {name = "GBedroom", bright = 0.8})
part(bed, "Bed", V(7, 2, 10), C(-300, 1.2, 3), RGB(120, 80, 50), M.Wood)
part(bed, "Mattress", V(6.6, 0.8, 9.6), C(-300, 2.6, 3), RGB(245, 245, 250), M.Fabric)
part(bed, "Blanket", V(6.8, 1, 6), C(-300, 3.2, 1.5), RGB(150, 60, 60), M.Fabric)
part(bed, "Pillow", V(4.5, 0.8, 2), C(-300, 3.3, 6.9), RGB(250, 250, 255), M.Fabric)
part(bed, "Night", V(2.5, 3, 2.5), C(-295.5, 1.5, 6), RGB(120, 80, 50), M.Wood)
for i = 1, 4 do ball(bed, "Tissue", V(0.8, 0.6, 0.8), C(-296 + i * 0.6, 0.6, -1 + (i % 2)), RGB(250, 250, 250)) end
part(bed, "GWin", V(5, 4, 0.2), C(-295, 7, 8.6), RGB(20, 25, 50), M.Glass)
-- poules en grève, tournesols perdus (z = -40)
local farm = folder("Farm")
part(farm, "Field", V(40, 0.3, 30), C(-70, 0.15, -45), RGB(120, 90, 60), M.Ground)
part(farm, "Fence", V(40, 2, 0.4), C(-70, 1, -30), RGB(150, 110, 70), M.Wood)
for i = 1, 3 do
	local h = model("Hen" .. i, farm)
	ball(h, "Body", V(2, 1.8, 2.4), C(0, 1.3, 0), RGB(250, 250, 245))
	ball(h, "Head", V(1, 1, 1), C(0, 2.5, -0.9), RGB(250, 250, 245))
	part(h, "Comb", V(0.2, 0.6, 0.7), C(0, 3.1, -0.9), RGB(220, 30, 30))
	wedge(h, "Beak", V(0.3, 0.3, 0.5), C(0, 2.45, -1.5) * A(0, math.pi, 0), RGB(240, 170, 50))
	part(h, "PicketStick", V(0.15, 2.5, 0.15), C(1.1, 2, -0.6), RGB(120, 80, 50), M.Wood)
	sign(h, "Picket", V(1.8, 1, 0.1), C(1.1, 3.6, -0.65), RGB(255, 255, 255), "GRÈVE", RGB(200, 30, 30))
	h.WorldPivot = C(0, 0, 0); h:PivotTo(C(-78 + i * 4, 0.3, -38) * A(0, R(-10 + i * 10), 0))
end
for i = 1, 8 do
	local x, z = -84 + (i % 4) * 7, -50 - math.floor((i - 1) / 4) * 6
	cyl(farm, "Stem", 7, 0.4, C(x, 3.8, z), RGB(60, 140, 50))
	local fl = model("Flower" .. i, farm)
	cyl(fl, "Petals", 0.3, 3.4, C(0, 0, 0) * A(R(90), 0, 0), RGB(255, 210, 40))
	cyl(fl, "Heart", 0.4, 1.8, C(0, 0, -0.1) * A(R(90), 0, 0), RGB(110, 70, 30))
	fl.WorldPivot = CFrame.new(); fl:PivotTo(C(x, 7.5, z))
end
-- la réunion sur la place (estrade)
part(F, "Stage", V(10, 1.5, 6), C(40, 0.75, 14), RGB(160, 110, 70), M.WoodPlanks)
sign(F, "Banner", V(14, 2.4, 0.3), C(40, 9, 16.5), RGB(30, 60, 140), "CHERCHE VOLONTAIRE", RGB(255, 230, 120))
part(F, "BPost1", V(0.4, 10, 0.4), C(33, 5, 16.6), RGB(90, 60, 40), M.Wood)
part(F, "BPost2", V(0.4, 10, 0.4), C(47, 5, 16.6), RGB(90, 60, 40), M.Wood)

------------------------------------------------------------------ personnages
local gaston = makeChar("Gaston", {torso = RGB(110, 90, 70), legs = RGB(70, 60, 50), hair = RGB(235, 235, 235), style = "bald", beard = RGB(240, 240, 240), longBeard = true, hat = {kind = "beret", color = RGB(40, 40, 60)}, scarf = RGB(200, 40, 40), longSleeves = true})
makeChar("Kid", {kid = true, torso = RGB(250, 140, 40), legs = RGB(60, 60, 110), hair = RGB(30, 20, 20), style = "curly"})
local mayor = makeChar("Mayor", {torso = RGB(40, 40, 50), legs = RGB(40, 40, 50), hair = RGB(130, 130, 130), mustache = RGB(130, 130, 130), belly = true, longSleeves = true})
attach(mayor, "UpperTorso", V(0.5, 2.6, 2.3), C(0, 0, 0) * A(0, 0, R(35)) * C(0, 0, -0.1), RGB(40, 70, 200), nil, nil, "SashB")
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(150, 110, 200), RGB(240, 150, 60), RGB(90, 150, 220), RGB(200, 200, 90)}
for i = 1, 6 do
	makeChar("P" .. i, {torso = cols[i], legs = RGB(50, 50, 70), hair = ({RGB(40, 30, 20), RGB(200, 160, 80), RGB(120, 60, 30), RGB(200, 200, 200)})[i % 4 + 1], style = ({"short", "long", "bun", "spiky", "curly", "short"})[i], skin = i % 3 == 0 and RGB(160, 110, 80) or nil})
end

W:SetAttribute("EpisodeReady", true)
print("EPISODE SERVER OK")
