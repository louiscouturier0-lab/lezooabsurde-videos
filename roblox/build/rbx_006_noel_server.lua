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
-- Épisode : il neige tous les jours sauf à Noël
local WHITE = RGB(245, 248, 255)
if bp then bp.Color = RGB(235, 240, 248); bp.Material = M.Snow end
street(F, 0, 0, 200, {lit = true})
part(F, "SnowCover", V(400, 0.3, 300), C(0, 0.72, 0), WHITE, M.Snow)
local sk = part(F, "SnowSky", V(260, 1, 200), C(0, 70, 20), WHITE)
sk.Transparency = 1; sk.CastShadow = false
local pe = Instance.new("ParticleEmitter"); pe.Name = "Snow"; pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
pe.Color = ColorSequence.new(Color3.new(1, 1, 1)); pe.LightEmission = 0.4; pe.Size = NumberSequence.new(0.7)
pe.Lifetime = NumberRange.new(10, 14); pe.Rate = 500; pe.Speed = NumberRange.new(6, 9)
pe.EmissionDirection = Enum.NormalId.Bottom; pe.SpreadAngle = Vector2.new(15, 15); pe.Parent = sk
-- guirlandes
for x = -96, 96, 6 do
	ball(F, "Garland", V(0.6, 0.6, 0.6), C(x, 9 + math.sin(x) * 0.4, 7.6), ({RGB(255, 60, 60), RGB(255, 220, 60), RGB(60, 200, 90), RGB(80, 150, 255)})[(x / 6) % 4 + 1], M.Neon)
end
-- l'église au bout de la rue (toit plat accessible)
local ch = folder("Church")
part(ch, "Body", V(24, 18, 30), C(0, 9, 62), RGB(225, 215, 195), M.Brick)
part(ch, "RoofSnow", V(24.4, 0.5, 30.4), C(0, 18.25, 62), WHITE, M.Snow).Name = "SnowCover"
part(ch, "ParapetF", V(24.4, 1.6, 0.6), C(0, 19, 47), RGB(200, 190, 170), M.Brick)
part(ch, "Tower", V(8, 22, 8), C(0, 29, 73), RGB(225, 215, 195), M.Brick)
wedge(ch, "Spire1", V(8, 10, 4), C(0, 45, 71), RGB(90, 100, 120), M.Slate)
wedge(ch, "Spire2", V(8, 10, 4), C(0, 45, 75) * A(0, math.pi, 0), RGB(90, 100, 120), M.Slate)
part(ch, "Door", V(6, 10, 0.4), C(0, 5, 46.8), RGB(110, 60, 40), M.Wood)
part(ch, "Rose", V(5, 5, 0.3), C(0, 13, 46.8), RGB(200, 80, 160), M.Glass)
sign(ch, "ClockFace", V(5, 5, 0.3), C(0, 34, 68.8), RGB(250, 250, 240), "12", RGB(30, 30, 30))
part(ch, "Ladder", V(2, 18, 0.4), C(-10, 9, 46.6), RGB(140, 100, 60), M.Wood)
-- l'aspirateur du Père Noël
local vac = model("Vacuum")
part(vac, "Body", V(4, 3.5, 5), C(0, 1.75, 0), RGB(200, 30, 40), M.Metal)
cyl(vac, "Tank", 3, 3.2, C(0, 5, 0.5), RGB(220, 220, 230), M.Glass).Transparency = 0.3
ball(vac, "SnowIn", V(2.8, 2.6, 2.8), C(0, 4.8, 0.5), WHITE, M.Snow)
cyl(vac, "Hose", 9, 1.2, C(0, 8, -2) * A(R(-35), 0, 0), RGB(60, 60, 70))
cyl(vac, "Nozzle", 2, 2.4, C(0, 12, -4.8) * A(R(-35), 0, 0), RGB(60, 60, 70))
cyl(vac, "Wheel1", 0.5, 1.6, C(-2.2, 0.8, -1.8) * A(0, 0, R(90)), RGB(30, 30, 30))
cyl(vac, "Wheel2", 0.5, 1.6, C(2.2, 0.8, -1.8) * A(0, 0, R(90)), RGB(30, 30, 30))
part(vac, "Cord", V(0.3, 0.3, 8), C(0, 0.3, 6.5), RGB(30, 30, 30))
part(vac, "Plug", V(0.8, 0.8, 1.2), C(0, 0.4, 10.8), RGB(240, 240, 240))
local vpe = Instance.new("ParticleEmitter"); vpe.Name = "Blast"; vpe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
vpe.Color = ColorSequence.new(Color3.new(1, 1, 1)); vpe.Size = NumberSequence.new(1.6); vpe.Rate = 0; vpe.Speed = NumberRange.new(40, 60)
vpe.Lifetime = NumberRange.new(2, 3); vpe.SpreadAngle = Vector2.new(30, 30); vpe.EmissionDirection = Enum.NormalId.Top; vpe.Parent = vac.Nozzle
vac.WorldPivot = CFrame.new(); vac:PivotTo(C(4, 18.5, 56))
part(ch, "Socket", V(1.4, 1.4, 0.3), C(4, 19.2, 66.9), RGB(240, 240, 240))
-- traîneau et cadeaux
local sl = model("Sleigh")
part(sl, "Base", V(5, 1, 9), C(0, 1, 0), RGB(170, 30, 40), M.Wood)
part(sl, "Back", V(5, 3, 1), C(0, 2.5, 4), RGB(170, 30, 40), M.Wood)
part(sl, "SideL", V(0.5, 2, 9), C(-2.5, 2, 0), RGB(170, 30, 40), M.Wood)
part(sl, "SideR", V(0.5, 2, 9), C(2.5, 2, 0), RGB(170, 30, 40), M.Wood)
part(sl, "RunL", V(0.4, 0.4, 11), C(-2, 0.2, -0.5), RGB(230, 190, 60), M.Metal)
part(sl, "RunR", V(0.4, 0.4, 11), C(2, 0.2, -0.5), RGB(230, 190, 60), M.Metal)
sl.WorldPivot = CFrame.new(); sl:PivotTo(C(-6, 18.5, 60))
local gc = {RGB(230, 50, 50), RGB(60, 130, 230), RGB(80, 190, 90), RGB(250, 200, 50), RGB(180, 80, 200), RGB(250, 130, 40), RGB(240, 240, 240), RGB(60, 200, 200)}
for i = 1, 8 do
	local g = model("Gift" .. i)
	part(g, "Box", V(1.6, 1.4, 1.6), C(0, 0.7, 0), gc[i])
	part(g, "Rib1", V(1.65, 1.45, 0.3), C(0, 0.7, 0), RGB(255, 230, 120))
	part(g, "Rib2", V(0.3, 1.45, 1.65), C(0, 0.7, 0), RGB(255, 230, 120))
	g.WorldPivot = CFrame.new(); g:PivotTo(C(-6 + ((i - 1) % 2) * 1.8 - 0.9, 20, 58 + math.floor((i - 1) / 2) * 1.8 - 2))
end
-- la chambre de Rose (x = 300)
local rr = room(F, C(300, 0, 0), 22, 18, 12, RGB(250, 200, 210), RGB(150, 100, 70), {name = "RoseRoom", bright = 0.7})
part(rr, "Bed", V(6, 2, 9), C(296, 1.2, 3), RGB(255, 255, 255), M.Wood)
part(rr, "Mattress", V(5.6, 0.8, 8.6), C(296, 2.6, 3), RGB(245, 245, 250), M.Fabric)
part(rr, "Blanket", V(5.8, 1, 5), C(296, 3.2, 1.5), RGB(60, 170, 100), M.Fabric)
part(rr, "Win", V(6, 5, 0.2), C(303, 6.5, 8.6), RGB(20, 30, 70), M.Glass)
sign(rr, "Clock", V(3.4, 1.4, 0.3), C(300, 9.5, 8.5), RGB(20, 20, 20), "23:59", RGB(255, 60, 60))
-- le salon du Père Noël (x = -300)
local lr = room(F, C(-300, 0, 0), 24, 20, 12, RGB(170, 60, 60), RGB(120, 80, 55), {name = "SantaLiving", bright = 1.2})
part(lr, "Chair", V(5, 3, 4), C(-300, 1.5, 4), RGB(90, 50, 30), M.Fabric)
part(lr, "ChairBack", V(5, 5, 1), C(-300, 3.5, 6), RGB(90, 50, 30), M.Fabric)
local tv = sign(lr, "TV", V(7, 4, 0.5), C(-300, 4.5, -6) * A(0, math.pi, 0), RGB(20, 20, 30), "★ FILM DE NOËL ★", RGB(255, 230, 120))
part(lr, "Fire", V(5, 4, 2), C(-308, 2, 9), RGB(255, 140, 40), M.Neon)
-- le chien
local dog = model("Dog")
part(dog, "Body", V(2.2, 1.8, 3.6), C(0, 2, 0), RGB(190, 130, 70))
part(dog, "Head", V(1.8, 1.8, 1.8), C(0, 3.2, -2.2), RGB(190, 130, 70))
part(dog, "Snout", V(1, 0.8, 0.8), C(0, 2.9, -3.4), RGB(230, 190, 140))
ball(dog, "Nose", V(0.4, 0.3, 0.3), C(0, 3.2, -3.85), RGB(20, 20, 20))
for _, sx in ipairs({-1, 1}) do
	part(dog, "Ear", V(0.4, 1.2, 0.8), C(sx * 1.0, 3.3, -2.0), RGB(120, 80, 40))
	ball(dog, "Eye", V(0.3, 0.3, 0.2), C(sx * 0.45, 3.5, -3.1), RGB(20, 20, 20))
	for _, sz in ipairs({-1.2, 1.2}) do part(dog, "Leg", V(0.5, 1.2, 0.5), C(sx * 0.7, 0.6, sz), RGB(190, 130, 70)) end
end
part(dog, "Tail", V(0.3, 0.3, 1.4), C(0, 2.6, 2.3) * A(R(30), 0, 0), RGB(190, 130, 70))
part(dog, "Perfume", V(0.6, 0.9, 0.6), C(0.6, 2.7, -3.9), RGB(255, 120, 200), M.Glass)
dog.WorldPivot = CFrame.new(); dog:PivotTo(C(0, -300, 0))
sign(F, "ConsoleBox", V(1.8, 1.2, 0.4), C(0, -300, 0), RGB(30, 30, 40), "CONSOLE\nULTRA 5", RGB(80, 220, 255))
sign(F, "DollBox", V(1.4, 2, 0.4), C(0, -300, 0), RGB(255, 170, 210), "POUPÉE\nQUI PARLE", RGB(150, 30, 90))

------------------------------------------------------------------ personnages
makeChar("Kid", {kid = true, torso = RGB(70, 170, 110), legs = RGB(70, 170, 110), hair = RGB(220, 100, 40), style = "tails", longSleeves = true})
makeChar("Santa", {torso = RGB(200, 30, 40), legs = RGB(200, 30, 40), beard = RGB(250, 250, 250), longBeard = true, mustache = RGB(250, 250, 250), style = "bald", hat = {kind = "santa", color = RGB(200, 30, 40)}, belly = true, longSleeves = true})
makeChar("Mamie", {torso = RGB(150, 100, 190), legs = RGB(90, 70, 110), hair = RGB(220, 220, 225), style = "bun", glasses = RGB(40, 40, 40), longSleeves = true})
local mayor = makeChar("Mayor", {torso = RGB(40, 40, 50), legs = RGB(40, 40, 50), hair = RGB(130, 130, 130), mustache = RGB(130, 130, 130), longSleeves = true})
attach(mayor, "UpperTorso", V(0.5, 2.6, 2.3), C(0, 0, 0) * A(0, 0, R(35)) * C(0, 0, -0.1), RGB(40, 70, 200), nil, nil, "SashB")
-- bonnet de Père Noël pour Rose (placé par le client)
part(F, "RoseHat", V(1.3, 1.0, 1.3), C(0, -300, 0), RGB(200, 30, 40), M.Fabric)
part(F, "RoseHatBrim", V(1.45, 0.35, 1.45), C(0, -300, 0), RGB(250, 250, 250), M.Fabric)

W:SetAttribute("EpisodeReady", true)
print("EPISODE SERVER OK")
