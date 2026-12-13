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
-- Épisode : la purée depuis 1987
local PUREE = RGB(246, 226, 160)
local POTATO = RGB(196, 152, 98)
------------------------------------------------------------------ la cantine (origine)
local can = room(F, C(0, 0, 0), 44, 32, 14, RGB(200, 230, 200), RGB(200, 190, 170), {name = "Canteen", floorMat = M.Marble, bright = 1.8})
for _, tz in ipairs({-6, 3}) do
	for _, tx in ipairs({-10, 10}) do
		tableP(can, C(tx, 0, tz), 14, 4, RGB(240, 150, 60))
		part(can, "BenchA", V(14, 1.6, 1.4), C(tx, 0.8, tz - 3), RGB(200, 120, 50), M.Wood)
		part(can, "BenchB", V(14, 1.6, 1.4), C(tx, 0.8, tz + 3), RGB(200, 120, 50), M.Wood)
		for k = -1, 1 do
			part(can, "Tray", V(2.4, 0.2, 1.6), C(tx + k * 4, 3.35, tz - 1), RGB(120, 160, 210))
			ball(can, "Puree", V(1.4, 0.8, 1.2), C(tx + k * 4, 3.6, tz - 1), PUREE)
			part(can, "Tray", V(2.4, 0.2, 1.6), C(tx + k * 4, 3.35, tz + 1), RGB(120, 160, 210))
			ball(can, "Puree", V(1.4, 0.8, 1.2), C(tx + k * 4, 3.6, tz + 1), PUREE)
		end
	end
end
sign(can, "Menu", V(12, 8, 0.3), C(-8, 7.5, 15.6), RGB(40, 70, 50), "MENU DE LA SEMAINE\nLundi : purée\nMardi : purée\nMercredi : purée\nJeudi : purée\nVendredi : purée", RGB(255, 255, 255))
sign(can, "Since", V(8, 1.4, 0.3), C(-8, 12.4, 15.6), RGB(255, 240, 200), "DEPUIS 1987", RGB(150, 40, 40))
-- sapin de Noël
part(can, "XTrunk", V(1, 2, 1), C(-18, 1.2, 10), RGB(100, 70, 40), M.Wood)
for k = 0, 3 do part(can, "XTree", V(6 - k * 1.4, 2, 6 - k * 1.4), C(-18, 3 + k * 1.8, 10), RGB(40, 120, 60), M.Grass) end
ball(can, "XStar", V(1, 1, 1), C(-18, 10.3, 10), RGB(255, 220, 60), M.Neon)
for k = 1, 8 do ball(can, "XBall", V(0.5, 0.5, 0.5), C(-18 + math.cos(k) * 2.2, 3 + k * 0.8, 10 + math.sin(k) * 2.2 - 0.5), ({RGB(230, 40, 40), RGB(250, 210, 60), RGB(60, 120, 230)})[k % 3 + 1], M.Neon) end
sign(can, "XSign", V(5, 2.2, 0.2), C(-13, 2.6, 8), RGB(255, 255, 255), "MENU DE NOËL :\nPURÉE", RGB(200, 30, 40))
-- porte de la cuisine
part(can, "KDoor", V(5, 9, 0.4), C(14, 4.7, 15.6), RGB(170, 175, 185), M.Metal)
part(can, "Lock", V(1, 1.3, 0.5), C(12.6, 4.6, 15.3), RGB(230, 190, 50), M.Metal)
part(can, "Chain", V(4.6, 0.25, 0.2), C(14, 4.9, 15.35), RGB(130, 130, 140), M.Metal)
sign(can, "KSign", V(4.2, 2.6, 0.1), C(14, 7, 15.35), RGB(255, 250, 230), "DÉFENSE D'ENTRER\n\n(sauf pour\nles patates)", RGB(190, 30, 30))
sign(can, "KTitle", V(5, 1.2, 0.2), C(14, 10.2, 15.55), RGB(40, 40, 50), "CUISINE", RGB(255, 255, 255))

------------------------------------------------------------------ la cour et le camion (x = 200)
local yard = folder("Yard")
part(yard, "Ground", V(80, 0.3, 60), C(200, 0.15, 0), RGB(150, 150, 155), M.Asphalt)
part(yard, "School", V(60, 16, 10), C(200, 8, 22), RGB(240, 220, 190), M.Brick)
part(yard, "SRoof", V(62, 2, 12), C(200, 17, 22), RGB(180, 70, 60), M.Slate)
sign(yard, "SName", V(20, 2.6, 0.3), C(200, 13, 16.8), RGB(30, 60, 120), "ÉCOLE DES PETITS POIS", RGB(255, 255, 255))
part(yard, "SDoor", V(5, 8, 0.4), C(200, 4, 16.8), RGB(60, 110, 160), M.Wood)
for i = -2, 2 do if i ~= 0 then part(yard, "SWin", V(5, 4, 0.3), C(200 + i * 11, 9, 16.8), RGB(120, 170, 210), M.Glass) end end
local van = model("Van")
part(van, "Box", V(8, 7, 14), C(0, 4.5, 0), RGB(250, 250, 250))
part(van, "Cab", V(8, 5, 4), C(0, 3.5, -9), RGB(250, 250, 250))
part(van, "Glass", V(7, 2, 0.2), C(0, 5, -11.05), RGB(100, 140, 180), M.Glass)
for _, wz in ipairs({-8, 4}) do for _, wx in ipairs({-4, 4}) do cyl(van, "Wheel", 1.2, 3, C(wx, 1.5, wz) * A(0, 0, R(90)), RGB(30, 30, 30)) end end
sign(van, "VanSign", V(0.2, 3, 10), C(-4.1, 5, 0), RGB(250, 250, 250), "PATATES & CIE", RGB(150, 90, 40))
van.WorldPivot = CFrame.new(); van:PivotTo(C(185, 0.3, 2) * A(0, R(90), 0))
for i = 1, 5 do
	local s = part(yard, "Sack", V(2.4, 3, 1.8), C(178 + i * 2.6, 1.8, 10), RGB(170, 130, 80), M.Fabric)
	sign(yard, "SackTag", V(1.6, 0.8, 0.05), C(178 + i * 2.6, 2, 9.08), RGB(250, 240, 210), "PATATES", RGB(120, 70, 30))
end
-- le gros sac où se cachent les enfants (déplacé par le client)
local bigSack = model("BigSack")
part(bigSack, "Bag", V(3.6, 4.2, 2.6), C(0, 2.1, 0), RGB(170, 130, 80), M.Fabric)
sign(bigSack, "BagTag", V(2.4, 1, 0.05), C(0, 2.2, -1.33), RGB(250, 240, 210), "PATATES", RGB(120, 70, 30))
bigSack.WorldPivot = CFrame.new(); bigSack:PivotTo(C(0, -300, 0))

------------------------------------------------------------------ la cuisine (x = 400)
local kit = room(F, C(400, 0, 0), 60, 48, 30, RGB(190, 200, 205), RGB(170, 175, 180), {name = "Kitchen", floorMat = M.DiamondPlate, bright = 2})
ball(kit, "Mountain", V(36, 20, 30), C(400, 2, 10), PUREE)
ball(kit, "Mountain2", V(22, 14, 20), C(400, 10, 10), PUREE)
for i = 1, 6 do ball(kit, "Blob", V(5, 3, 5), C(400 + math.cos(i) * 15, 1, 10 + math.sin(i) * 12 - 8), PUREE) end
local spoon = model("Spoon")
cyl(spoon, "Handle", 14, 0.6, C(0, 7, 0), RGB(200, 200, 210), M.Metal)
ball(spoon, "Bowl", V(3, 1, 4), C(0, 0, 0), RGB(200, 200, 210), M.Metal)
spoon.WorldPivot = CFrame.new(); spoon:PivotTo(C(0, -300, 0))
for i = 0, 2 do part(kit, "Pot", V(5, 4, 5), C(380 + i * 6, 2, 20), RGB(150, 150, 160), M.Metal) end
sign(kit, "KitSign", V(14, 2.4, 0.3), C(400, 25, 23.6), RGB(255, 255, 255), "PURÉE DEPUIS 1987", RGB(180, 120, 30))
-- la colle (dans la purée)
sign(kit, "Colle", V(8, 2.6, 0.3), C(-300, 0, 0), RGB(255, 245, 210), "2 HEURES\nDE COLLE", RGB(200, 30, 30))

------------------------------------------------------------------ souvenir 1987 (x = -200)
local fb = room(F, C(-200, 0, 0), 26, 20, 12, RGB(220, 190, 150), RGB(140, 100, 70), {name = "Flashback", bright = 1.5})
tableP(fb, C(-200, 0, 2), 6, 4, RGB(150, 100, 60))
part(fb, "Chair", V(2.5, 3, 2.5), C(-204.5, 1.5, 2), RGB(120, 80, 50), M.Wood)
part(fb, "Chair2", V(2.5, 3, 2.5), C(-195.5, 1.5, 2), RGB(120, 80, 50), M.Wood)
sign(fb, "Year", V(6, 2.4, 0.3), C(-200, 9, 9.6), RGB(250, 240, 220), "1987", RGB(80, 50, 30))
sign(fb, "Bet", V(5, 2, 0.1), C(-200, 3.3, 0.5) * A(R(-90), 0, 0), RGB(255, 255, 245), "PARI :\nle perdant\nfait la purée", RGB(60, 40, 30))

------------------------------------------------------------------ bureau de la directrice (x = -400)
local off = room(F, C(-400, 0, 0), 30, 22, 14, RGB(150, 120, 190), RGB(120, 80, 55), {name = "Office", bright = 1.5})
local desk = tableP(off, C(-400, 0, 4), 12, 5, RGB(100, 65, 40))
sign(off, "Plate", V(5, 1, 0.3), C(-400, 3.9, 1.3), RGB(240, 210, 80), "LA DIRECTRICE", RGB(40, 30, 20))
sign(off, "Diploma", V(5, 3.5, 0.2), C(-394, 8.5, 10.6), RGB(255, 250, 235), "DIPLÔME DE\nMEILLEURE\nPATATE", RGB(90, 60, 30))
sign(off, "DoorSign", V(5, 1.6, 0.2), C(-406, 9, 10.6), RGB(40, 40, 60), "BUREAU DE\nLA DIRECTRICE", RGB(255, 255, 255))

------------------------------------------------------------------ la pomme de terre directrice et celle de 1987
local function potato(name, s, boss)
	local m = model(name)
	ball(m, "Body", V(6, 7.5, 5) * s, C(0, 3.75 * s, 0), POTATO, M.Sand)
	for i = 1, 6 do ball(m, "Spot", V(0.5, 0.4, 0.2) * s, C(math.cos(i * 1.7) * 2.2 * s, (2 + i * 0.7) * s, -2.25 * s), RGB(150, 110, 70)) end
	for _, sx in ipairs({-1, 1}) do
		ball(m, "Eye", V(1.1, 1.3, 0.4) * s, C(sx * 1.0 * s, 5.3 * s, -2.3 * s), RGB(255, 255, 255))
		ball(m, "Pupil", V(0.5, 0.6, 0.3) * s, C(sx * 1.0 * s, 5.2 * s, -2.5 * s), RGB(20, 20, 20))
		part(m, "Arm", V(0.5, 2.6, 0.5) * s, C(sx * 3.2 * s, 3 * s, -0.5 * s) * A(0, 0, R(sx * 30)), POTATO, M.Sand)
	end
	part(m, "Mouth", V(1.6, 0.3, 0.2) * s, C(0, 3.9 * s, -2.45 * s), RGB(120, 40, 40))
	if boss then
		for _, sx in ipairs({-1, 1}) do part(m, "Lens", V(1.5, 1.5, 0.1) * s, C(sx * 1.0 * s, 5.3 * s, -2.6 * s), RGB(20, 20, 20), M.Glass).Transparency = 0.6 end
		part(m, "Bridge", V(0.6, 0.15, 0.1) * s, C(0, 5.5 * s, -2.62 * s), RGB(20, 20, 20))
		part(m, "Tie", V(0.7, 2.4, 0.15) * s, C(0, 1.9 * s, -2.5 * s), RGB(200, 30, 40))
		part(m, "Knot", V(0.8, 0.5, 0.2) * s, C(0, 3.2 * s, -2.5 * s), RGB(200, 30, 40))
	end
	m.WorldPivot = CFrame.new(); m:PivotTo(C(0, -300, 0))
	return m
end
potato("Boss", 1, true)
potato("OldPotato", 0.55, false)

------------------------------------------------------------------ personnages
makeChar("Kid", {kid = true, torso = RGB(230, 80, 120), legs = RGB(60, 70, 130), hair = RGB(40, 30, 25), style = "tails"})
makeChar("Noe", {kid = true, torso = RGB(70, 170, 110), legs = RGB(50, 50, 60), hair = RGB(220, 170, 80), style = "spiky"})
makeChar("Dir", {torso = RGB(50, 55, 80), legs = RGB(40, 40, 55), tie = RGB(200, 30, 40), mustache = RGB(120, 120, 120), style = "bald", hat = {kind = "chef", color = RGB(255, 255, 255)}, apron = RGB(255, 255, 255), longSleeves = true})
makeChar("DirYoung", {torso = RGB(50, 55, 80), legs = RGB(40, 40, 55), tie = RGB(200, 30, 40), hair = RGB(60, 40, 25), mustache = RGB(60, 40, 25), longSleeves = true})
makeChar("Driver", {torso = RGB(230, 120, 40), legs = RGB(50, 60, 90), hair = RGB(40, 30, 20), hat = {kind = "cap", color = RGB(40, 90, 160)}, beard = RGB(40, 30, 20)})
local cols = {RGB(220, 90, 90), RGB(90, 160, 230), RGB(250, 200, 70), RGB(150, 110, 200), RGB(110, 200, 140), RGB(240, 140, 60)}
for i = 1, 6 do
	makeChar("K" .. i, {kid = true, torso = cols[i], legs = RGB(50, 50, 80), hair = ({RGB(40, 30, 20), RGB(200, 150, 70), RGB(120, 60, 30)})[i % 3 + 1], style = ({"short", "long", "spiky", "bun", "curly", "tails"})[i], skin = i % 3 == 0 and RGB(150, 100, 70) or nil})
end

W:SetAttribute("EpisodeReady", true)
print("EPISODE SERVER OK")
