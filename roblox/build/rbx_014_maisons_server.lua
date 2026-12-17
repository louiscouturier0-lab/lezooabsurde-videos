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
-- Épisode : les maisons qui déménagent la nuit (tourné en vertical 9:16)
-- 1) le village (rue z = 0) avec la boulangerie au nord (x = -12)
street(F, 0, 0, 168, {skipN = function(x) return math.abs(x + 24) < 2 or math.abs(x) < 2 end, skipS = function(x) return math.abs(x + 12) < 2 end, lit = true})
for _, d in ipairs(F:GetDescendants()) do
	if d:IsA("BasePart") and (d.Name == "Pole" or d.Name == "Bulb") and math.abs(d.Position.X + 8) < 30 then d:Destroy() end
end
house(F, C(-20, 0.5, 22), RGB(250, 225, 170), RGB(150, 80, 50), {name = "Bakery", door = RGB(160, 90, 40)})
sign(F, "BakerySign", V(3.4, 3.6, 0.3), C(-20, 9.6, 14.6), RGB(140, 70, 30), "PAIN\nCHAUD", RGB(255, 235, 170))
-- une autre maison qui part en balade la nuit
local wand = house(F, C(0, 0.5, 0), RGB(208, 223, 245), RGB(91, 107, 191), {name = "Wander", lit = true})
setPivot(wand, C(0, 0.5, 0)); wand:PivotTo(C(0, -300, 0))
-- 2) notre maison (modèle mobile, pivot = milieu du sol, porte vers -Z)
local home = house(F, C(0, 0, 0), RGB(250, 200, 215), RGB(70, 110, 190), {name = "Home", lit = true, door = RGB(60, 120, 180), shut = RGB(255, 255, 255)})
setPivot(home, C(0, 0, 0)); home:PivotTo(C(0, -300, 0))
-- 3) la mer (x = 300) : plage, eau, et la fenêtre de la cuisine (x = 340)
part(F, "Sand", V(140, 0.4, 40), C(320, 0.2, 10), RGB(235, 215, 160), M.Sand)
local sea = part(F, "Sea", V(160, 1, 140), C(320, 0.1, -80), RGB(40, 120, 190), M.SmoothPlastic)
sea.Transparency = 0.1; sea.Reflectance = 0.15
local kf = folder("Kitchen")
local KW = RGB(250, 200, 215)
part(kf, "WallL", V(8, 14, 0.8), C(335, 7, 0), KW, M.Concrete)
part(kf, "WallR", V(8, 14, 0.8), C(345, 7, 0), KW, M.Concrete)
part(kf, "WallB", V(2, 4.2, 0.8), C(340, 2.1, 0), KW, M.Concrete)
part(kf, "WallT", V(2, 6.8, 0.8), C(340, 10.6, 0), KW, M.Concrete)
part(kf, "Sill", V(2.8, 0.3, 1.2), C(340, 4.25, -0.4), RGB(255, 255, 255))
for _, sx in ipairs({-1, 1}) do part(kf, "Shutter", V(1.1, 3.4, 0.2), C(340 + sx * 1.6, 5.9, -0.55), RGB(255, 255, 255), M.Wood) end
part(kf, "InFloor", V(8, 0.4, 8), C(340, 0.6, 4.4), RGB(150, 100, 70), M.WoodPlanks)
part(kf, "InBack", V(8, 12, 0.4), C(340, 6, 8.2), RGB(250, 240, 190))
for _, sx in ipairs({-1, 1}) do part(kf, "InSide", V(0.4, 12, 8), C(340 + sx * 4, 6, 4.2), RGB(250, 240, 190)) end
part(kf, "Pan", V(1.6, 0.2, 1.6), C(338.6, 6.6, 8), RGB(60, 60, 65), M.Metal)
local kl = part(kf, "KLamp", V(1, 0.3, 1), C(340, 11.6, 4), RGB(255, 240, 210), M.Neon)
light(kl, RGB(255, 235, 205), 2, 14)
local rod = model("Rod")
part(rod, "Stick", V(0.15, 0.15, 7), C(0, 0, -3.5), RGB(90, 60, 40), M.Wood)
part(rod, "Line", V(0.05, 4.2, 0.05), C(0, -2.1, -7), RGB(240, 240, 240))
rod.WorldPivot = CFrame.new(); rod:PivotTo(C(0, -300, 0))
local fish = model("Fish")
ball(fish, "Body", V(0.6, 0.9, 1.8), C(0, 0, 0), RGB(250, 150, 40))
wedge(fish, "Tail", V(0.15, 0.9, 0.7), C(0, 0, 1.1), RGB(250, 120, 30))
ball(fish, "Eye", V(0.25, 0.25, 0.25), C(0.22, 0.15, -0.55), RGB(20, 20, 20))
fish.WorldPivot = CFrame.new(); fish:PivotTo(C(0, -300, 0))
-- 4) la colline (x = -300) : plateau + rampe vers -Z, panneau de l'école en bas
cyl(F, "Hill", 20, 50, C(-300, 10, 0), RGB(80, 160, 70), M.Grass)
wedge(F, "Ramp", V(10, 20, 40), C(-300, 10, -45), RGB(80, 160, 70), M.Grass)
tree(F, -318, 8, 1.2); tree(F, -284, 12, 1)
sign(F, "SchoolSign", V(3.2, 4, 0.3), C(-305.2, 5.2, -70), RGB(60, 110, 190), "ÉCOLE\n1 HEURE\nÀ PIED", RGB(255, 255, 255))
part(F, "SchoolLeg", V(0.3, 3.4, 0.3), C(-305.2, 1.7, -69.8), RGB(110, 80, 50), M.Wood)
-- 5) le rond-point (x = 0, z = 300) avec des voitures
cyl(F, "RingRoad", 0.2, 46, C(0, 0.1, 300), RGB(60, 62, 70), M.Asphalt)
cyl(F, "Island", 0.6, 24, C(0, 0.3, 300), RGB(90, 170, 80), M.Grass)
local CARC = {RGB(220, 50, 50), RGB(60, 120, 220), RGB(250, 200, 40), RGB(60, 170, 90)}
for i = 1, 4 do
	local car = model("Car" .. i)
	part(car, "Body", V(2.4, 1.2, 4.4), C(0, 0.9, 0), CARC[i])
	part(car, "Cabin", V(2.2, 1, 2.4), C(0, 2, 0.3), RGB(180, 220, 250), M.Glass)
	for _, w in ipairs({{-1.2, -1.4}, {1.2, -1.4}, {-1.2, 1.4}, {1.2, 1.4}}) do part(car, "Wheel", V(0.4, 0.9, 0.9), C(w[1], 0.45, w[2]), RGB(25, 25, 25)) end
	car.WorldPivot = CFrame.new(); car:PivotTo(C(0, -300, 0))
end
-- 6) le pré (x = 0, z = -300) : l'arbre et la corde, déplacés avec la maison (pivot = pivot de la maison)
local tied = model("Tied")
part(tied, "Trunk", V(2.4, 10, 2.4), C(18, 5, 0), RGB(100, 70, 45), M.Wood)
ball(tied, "Leaves", V(13, 12, 13), C(18, 14, 0), RGB(60, 130, 60), M.Grass)
part(tied, "Rope", V(9.2, 0.45, 0.45), C(12.6, 7, 0), RGB(190, 150, 90), M.Fabric)
part(tied, "Knot", V(1.2, 1.2, 2.8), C(17.6, 7, 0), RGB(190, 150, 90), M.Fabric)
local te = {}
for _, sx in ipairs({-1, 1}) do
	te[#te + 1] = ball(tied, "TEye", V(0.9, 0.9, 0.5), C(18 + sx * 0.55, 4.8, -1.25), RGB(255, 255, 255))
	te[#te + 1] = ball(tied, "TPupil", V(0.4, 0.4, 0.3), C(18 + sx * 0.55, 4.8, -1.5), RGB(20, 20, 20))
end
te[#te + 1] = part(tied, "TMouth", V(0.9, 0.2, 0.2), C(18, 3.9, -1.25), RGB(40, 25, 15))
tied.WorldPivot = CFrame.new(); tied:PivotTo(C(0, -300, 0))
-- 7) la forêt immense (x = 400, z = 300) : arbres géants, pas d'arbre devant la maison (côté -Z)
local fo = folder("Forest")
part(fo, "Moss", V(200, 0.3, 200), C(400, 0.15, 320), RGB(60, 120, 60), M.Grass)
local function giant(x, z, eyes, faceTo)
	part(fo, "GTrunk", V(10, 70, 10), C(x, 35, z), RGB(95, 65, 40), M.Wood)
	ball(fo, "GLeaves", V(56, 40, 56), C(x, 80, z), RGB(45, 110, 50), M.Grass)
	if eyes then
		local cf = CFrame.lookAt(V(x, 0, z), V(faceTo.X, 0, faceTo.Z))
		for _, sx in ipairs({-1, 1}) do
			ball(fo, "GEye", V(4.2, 4.2, 2), cf * C(sx * 2.4, 34, -5), RGB(255, 255, 255))
			ball(fo, "GPupil", V(2, 2, 1.2), cf * C(sx * 2.4, 33.6, -5.9), RGB(20, 20, 20))
		end
		part(fo, "GMouth", V(4, 0.6, 0.6), cf * C(0, 28.5, -5.1), RGB(50, 30, 20))
	end
end
giant(362, 302, true, V(400, 0, 300))
giant(440, 304, true, V(400, 0, 300))
giant(400, 352, true, V(400, 0, 300))
giant(372, 338, false); giant(430, 345, false); giant(452, 330, false); giant(350, 330, false)
giant(344, 270, false); giant(458, 270, false)
for k = 0, 16 do
	local bx, bz = 360 + (k * 37) % 90, 270 + (k * 53) % 90
	if not (bx > 384 and bx < 432 and bz < 312) then ball(fo, "Bush", V(5, 4, 5), C(bx, 1.5, bz), RGB(50, 120, 55), M.Grass) end
end

------------------------------------------------------------------ personnages
makeChar("Chloe", {kid = true, torso = RGB(230, 60, 80), legs = RGB(40, 50, 110), hair = RGB(240, 200, 100), style = "curly"})
makeChar("Papa", {torso = RGB(70, 130, 90), legs = RGB(60, 60, 80), hair = RGB(80, 50, 30), beard = RGB(80, 50, 30), glasses = RGB(60, 60, 60), hat = {kind = "cap", color = RGB(230, 120, 40)}, longSleeves = true})
makeChar("Baker", {torso = RGB(245, 245, 245), legs = RGB(60, 60, 70), hair = RGB(60, 40, 30), hat = {kind = "chef", color = RGB(250, 250, 250)}, mustache = RGB(60, 40, 30), apron = RGB(230, 230, 230)})

W:SetAttribute("EpisodeReady", true)
print("EPISODE SERVER OK")
