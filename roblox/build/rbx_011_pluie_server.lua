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
-- Épisode : il pleut des objets perdus
street(F, 0, 0, 200, {seed = 2})
sign(F, "Meteo", V(10, 4, 0.3), C(0, -300, 0), RGB(40, 60, 110), "MÉTÉO DU MARDI\n12h00 : PLUIE D'OBJETS", RGB(255, 230, 120))
-- école (x = 150)
local sc = folder("School")
house(sc, C(150, 0.3, 22), RGB(240, 230, 200), RGB(60, 90, 160), {w = 24, h = 12, name = "SchoolB"})
sign(sc, "SchoolName", V(10, 2, 0.3), C(150, 10, 14.6), RGB(250, 250, 250), "ÉCOLE", RGB(40, 60, 110))
sign(sc, "Closed", V(8, 3, 0.3), C(155, 4, 14.5), RGB(200, 40, 40), "FERMÉE\nLE MARDI", RGB(255, 255, 255))
-- affiche « perdu »
sign(F, "Poster", V(4, 5, 0.2), C(0, -300, 0), RGB(255, 255, 240), "PERDU\n\nLAPINOU\n(très doux)", RGB(40, 40, 40))
-- buanderie (x = 300)
local la = room(F, C(300, 0, 0), 24, 16, 12, RGB(210, 230, 240), RGB(220, 220, 225), {name = "Laundry", bright = 1.6, floorMat = M.Marble})
local MW = RGB(245, 245, 250)
part(la, "MBack", V(5, 5.5, 0.4), C(300, 3.15, 7.05), MW)
part(la, "MLeft", V(0.4, 5.5, 4.5), C(297.7, 3.15, 5), MW)
part(la, "MRight", V(0.4, 5.5, 4.5), C(302.3, 3.15, 5), MW)
part(la, "MTop", V(5, 0.4, 4.5), C(300, 5.7, 5), MW)
part(la, "MBot", V(5, 0.8, 4.5), C(300, 0.8, 5), MW)
part(la, "MFrontL", V(1, 4.3, 0.3), C(298, 3.4, 2.85), MW)
part(la, "MFrontR", V(1, 4.3, 0.3), C(302, 3.4, 2.85), MW)
part(la, "MFrontT", V(5, 0.6, 0.3), C(300, 5.2, 2.85), MW)
part(la, "MFrontB", V(5, 0.6, 0.3), C(300, 1.5, 2.85), MW)
cyl(la, "Porthole", 0.2, 3.6, C(300, 3.4, 2.6) * A(R(90), 0, 0), RGB(150, 160, 170), M.Metal)
cyl(la, "PortGlass", 0.1, 3.0, C(300, 3.4, 2.55) * A(R(90), 0, 0), RGB(170, 210, 240), M.Glass).Transparency = 0.8
part(la, "Panel", V(5, 0.6, 0.3), C(300, 5.8, 2.7), RGB(200, 200, 210))
part(la, "Basket", V(3, 2, 2), C(305, 1.4, 3), RGB(200, 170, 120), M.Fabric)
-- objets qui tombent (précréés, posés par le client)
local OBJ = {}
local sockCols = {RGB(220, 60, 60), RGB(60, 120, 220), RGB(250, 250, 250), RGB(60, 180, 90), RGB(240, 200, 50), RGB(150, 80, 180)}
for i = 1, 60 do
	local k = i % 6
	local m = model("O" .. i)
	if k <= 2 then -- chaussette
		part(m, "Leg", V(0.8, 1.8, 0.5), C(0, 0.5, 0), sockCols[i % 6 + 1], M.Fabric)
		part(m, "Foot", V(0.8, 0.6, 1.3), C(0, -0.3, -0.45), sockCols[i % 6 + 1], M.Fabric)
	elseif k == 3 then -- clés
		part(m, "Ring", V(0.7, 0.7, 0.15), C(0, 0, 0), RGB(200, 200, 210), M.Metal, Enum.PartType.Ball)
		part(m, "Key", V(0.25, 1.4, 0.1), C(0, -0.9, 0), RGB(220, 190, 60), M.Metal)
	elseif k == 4 then -- parapluie
		part(m, "Top", V(3, 0.8, 3), C(0, 1.2, 0), sockCols[i % 6 + 1], M.Fabric, Enum.PartType.Ball)
		part(m, "Stick", V(0.15, 2.6, 0.15), C(0, 0, 0), RGB(40, 40, 40))
	else -- lunettes
		part(m, "L", V(0.6, 0.45, 0.1), C(-0.4, 0, 0), RGB(30, 30, 30), M.Glass)
		part(m, "R", V(0.6, 0.45, 0.1), C(0.4, 0, 0), RGB(30, 30, 30), M.Glass)
		part(m, "Bar", V(1.4, 0.1, 0.1), C(0, 0.1, 0), RGB(30, 30, 30))
	end
	m.WorldPivot = CFrame.new(); m:PivotTo(C(0, -300, 0))
end
-- objets du filet
local tv = model("Remote"); part(tv, "B", V(0.6, 0.25, 2), C(0, 0, 0), RGB(30, 30, 35)); part(tv, "Btn", V(0.3, 0.1, 0.3), C(0, 0.15, -0.6), RGB(220, 40, 40))
local dn = model("Teeth"); part(dn, "Gum", V(1.4, 0.4, 1), C(0, 0, 0), RGB(240, 140, 150)); part(dn, "T", V(1.2, 0.35, 0.2), C(0, 0.3, -0.35), RGB(250, 250, 245))
local mu = model("Stache"); part(mu, "S", V(1.6, 0.35, 0.3), C(0, 0, 0), RGB(50, 30, 20))
for _, m in ipairs({tv, dn, mu}) do m.WorldPivot = CFrame.new(); m:PivotTo(C(0, -300, 0)) end
-- filet
local nt = model("Net")
part(nt, "Pole", V(0.3, 7, 0.3), C(0, 0, 0), RGB(140, 100, 60), M.Wood)
cyl(nt, "Ring", 0.25, 3.2, C(0, 3.7, 0), RGB(80, 80, 90), M.Metal)
local bag = cyl(nt, "Bag", 2.2, 3.0, C(0, 2.6, 0), RGB(250, 250, 250), M.Fabric); bag.Transparency = 0.5
nt.WorldPivot = CFrame.new(); nt:PivotTo(C(0, -300, 0))
-- Lapinou
local lp = model("Lapinou")
ball(lp, "Body", V(1.4, 1.6, 1.2), C(0, 0, 0), RGB(250, 250, 250), M.Fabric)
ball(lp, "Head", V(1.2, 1.1, 1.1), C(0, 1.1, 0), RGB(250, 250, 250), M.Fabric)
for _, sx in ipairs({-1, 1}) do
	part(lp, "Ear", V(0.35, 1.3, 0.2), C(sx * 0.3, 2.1, 0), RGB(250, 250, 250), M.Fabric)
	part(lp, "EarIn", V(0.2, 1.0, 0.1), C(sx * 0.3, 2.1, -0.08), RGB(250, 180, 200))
	ball(lp, "Eye", V(0.18, 0.18, 0.1), C(sx * 0.25, 1.2, -0.52), RGB(20, 20, 20))
end
ball(lp, "Nose", V(0.2, 0.15, 0.1), C(0, 1.0, -0.56), RGB(250, 140, 170))
lp.WorldPivot = CFrame.new(); lp:PivotTo(C(0, -300, 0))
wedge(F, "Cheese", V(1.4, 0.8, 1.4), C(0, -300, 0), RGB(250, 210, 70))

------------------------------------------------------------------ personnages
makeChar("Chloe", {kid = true, torso = RGB(120, 190, 240), legs = RGB(240, 120, 160), hair = RGB(230, 120, 40), style = "tails", hat = {kind = "helmet", color = RGB(250, 210, 40)}})
makeChar("Papa", {torso = RGB(70, 120, 70), legs = RGB(50, 50, 70), hair = RGB(60, 40, 25), beard = RGB(60, 40, 25)})
makeChar("Maman", {torso = RGB(200, 70, 90), legs = RGB(50, 50, 70), hair = RGB(230, 120, 40), style = "long"})
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(250, 200, 60), RGB(90, 150, 220), RGB(240, 150, 60)}
for i = 1, 5 do
	makeChar("X" .. i, {kid = i % 2 == 0, torso = cols[i], legs = RGB(50, 50, 80), hair = RGB(60, 40, 20), hat = {kind = "helmet", color = ({RGB(240, 60, 60), RGB(60, 120, 240), RGB(250, 250, 250), RGB(60, 180, 90), RGB(30, 30, 30)})[i]}})
end

W:SetAttribute("EpisodeReady", true)
print("EPISODE SERVER OK")
