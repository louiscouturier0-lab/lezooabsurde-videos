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
-- Épisode : le feu rouge qui dure trois semaines (tourné en vertical 9:16)
-- rue le long de X (z = 0), passage piéton à x = 12, boulangerie au nord (x = 12)
street(F, 0, 0, 192, {skipN = function(x) return math.abs(x - 12) < 2 end})
-- on enlève les lampadaires près du passage (ils boucheraient la vue)
for _, d in ipairs(F:GetDescendants()) do
	if d:IsA("BasePart") and (d.Name == "Pole" or d.Name == "Bulb") and math.abs(d.Position.X - 12) < 22 then d:Destroy() end
end
local cw = folder("Crosswalk")
for k = -5, 5 do part(cw, "Stripe", V(5, 0.22, 0.9), C(12, 0.13, k * 1.3), RGB(245, 245, 245)) end
-- boulangerie (nord, porte vers la rue)
house(F, C(12, 0.5, 22), RGB(250, 225, 170), RGB(150, 80, 50), {name = "Bakery", door = RGB(160, 90, 40)})
sign(F, "BakerySign", V(3.4, 3.6, 0.3), C(12, 9.6, 14.6), RGB(140, 70, 30), "PAIN\nCHAUD", RGB(255, 235, 170))
-- feu piéton : boîtier noir, bonhomme rouge en haut, bonhomme vert en bas
local function walker(parent, prefix, cf, walking)
	ball(parent, prefix .. "Head", V(0.42, 0.42, 0.2), cf * C(0, 0.55, 0), RGB(80, 20, 20), M.SmoothPlastic)
	part(parent, prefix .. "Body", V(0.42, 0.6, 0.2), cf * C(0, 0.05, 0), RGB(80, 20, 20))
	if walking then
		part(parent, prefix .. "LegA", V(0.16, 0.55, 0.2), cf * C(-0.15, -0.45, 0) * A(0, 0, R(-25)), RGB(80, 20, 20))
		part(parent, prefix .. "LegB", V(0.16, 0.55, 0.2), cf * C(0.15, -0.45, 0) * A(0, 0, R(25)), RGB(80, 20, 20))
		part(parent, prefix .. "ArmA", V(0.14, 0.5, 0.2), cf * C(-0.3, 0.1, 0) * A(0, 0, R(-35)), RGB(80, 20, 20))
	else
		part(parent, prefix .. "LegA", V(0.16, 0.55, 0.2), cf * C(-0.1, -0.5, 0), RGB(80, 20, 20))
		part(parent, prefix .. "LegB", V(0.16, 0.55, 0.2), cf * C(0.1, -0.5, 0), RGB(80, 20, 20))
	end
end
-- cf = haut du poteau, face avant vers -Z local
local function signal(name, cf, label)
	local m = model(name)
	part(m, "Pole", V(0.5, 10, 0.5), cf * C(0, -5, 0.6), RGB(40, 44, 50), M.Metal)
	part(m, "Box", V(2, 4.4, 1), cf * C(0, 1.4, 0), RGB(25, 25, 28))
	part(m, "PanelR", V(1.6, 1.8, 0.1), cf * C(0, 2.45, -0.5), RGB(15, 15, 15))
	part(m, "PanelG", V(1.6, 1.8, 0.1), cf * C(0, 0.35, -0.5), RGB(15, 15, 15))
	walker(m, "Red", cf * C(0, 2.45, -0.6), false)
	walker(m, "Green", cf * C(0, 0.35, -0.6), true)
	if label then sign(m, "Label", V(2.4, 3.2, 0.2), cf * C(0, -2.6, 0.1), RGB(250, 250, 250), label, RGB(200, 30, 30)) end
	return m
end
signal("SigN", C(8.6, 8, 8.4), "ROUGE\n=\n3\nSEMAINES")
signal("SigS", C(15.4, 8, -8.4) * A(0, math.pi, 0), "ROUGE\n=\n3\nSEMAINES")
-- ardoise des jours (trottoir sud, face à la rue)
sign(F, "Days", V(2.4, 2.6, 0.2), C(5.5, 2.6, -11) * A(0, math.pi, 0) * A(R(-8), 0, 0), RGB(40, 55, 45), "JOUR\n1", RGB(250, 250, 250))
part(F, "DaysLeg", V(0.2, 1.4, 0.2), C(5.5, 1.2, -11.2), RGB(110, 80, 50), M.Wood)
-- la tente de M. Robert
local tent = model("Tent")
wedge(tent, "SideA", V(4, 3, 2), C(0, 1.5, -1), RGB(60, 140, 90), M.Fabric)
wedge(tent, "SideB", V(4, 3, 2), C(0, 1.5, 1) * A(0, math.pi, 0), RGB(60, 140, 90), M.Fabric)
part(tent, "Door", V(1.2, 1.8, 0.05), C(0, 0.9, -2.0), RGB(30, 70, 45), M.Fabric)
tent.WorldPivot = CFrame.new(); tent:PivotTo(C(0, -300, 0))
-- les échoppes sur le trottoir sud (face à la rue = +Z)
local function stall(x, txt, color)
	local f = folder("Stall")
	part(f, "Counter", V(3.6, 2.4, 1.4), C(x, 1.7, -12), color, M.Wood)
	part(f, "PostL", V(0.25, 6.5, 0.25), C(x - 1.7, 3.75, -12.6), RGB(120, 90, 60), M.Wood)
	part(f, "PostR", V(0.25, 6.5, 0.25), C(x + 1.7, 3.75, -12.6), RGB(120, 90, 60), M.Wood)
	sign(f, "Sign", V(3.4, 3, 0.25), C(x, 8.4, -12.6) * A(0, math.pi, 0), color, txt, RGB(255, 255, 255))
	return f
end
stall(-2, "BOULAN-\nGERIE", RGB(190, 110, 50))
local sc = stall(-10, "ÉCOLE", RGB(60, 110, 190))
part(sc, "Board", V(3, 1.8, 0.2), C(-10, 5.2, -14.2), RGB(30, 60, 40))
stall(-18, "COIF-\nFEUR", RGB(200, 70, 140))
for k = 0, 2 do ball(F, "Bread", V(1.2, 0.5, 0.5), C(-3 + k * 1, 3.1, -11.8), RGB(220, 170, 90)) end
-- inauguration : plaque + ruban
sign(F, "Plaque", V(3, 4.2, 0.3), C(20, 5.2, -12.5) * A(0, math.pi, 0), RGB(40, 70, 150), "PLACE\nDU\nFEU\nROUGE", RGB(255, 255, 255))
part(F, "PlaqueLeg", V(0.3, 3, 0.3), C(20, 1.8, -12.6), RGB(60, 60, 70), M.Metal)
local rb = model("Ribbon")
part(rb, "Ribbon", V(5, 0.35, 0.1), C(0, 0, 0), RGB(220, 30, 40), M.Fabric)
ball(rb, "Knot", V(0.7, 0.7, 0.3), C(0, 0, -0.05), RGB(220, 30, 40), M.Fabric)
rb.WorldPivot = CFrame.new(); rb:PivotTo(C(0, -300, 0))
-- arche de fleurs (mariage) à x = 28
local ar = folder("Arch")
for _, sx in ipairs({-1, 1}) do part(ar, "ArchPost", V(0.4, 7, 0.4), C(28 + sx * 2.6, 4, -12), RGB(250, 250, 250), M.Wood) end
part(ar, "ArchTop", V(5.6, 0.4, 0.4), C(28, 7.5, -12), RGB(250, 250, 250), M.Wood)
for k = -5, 5 do ball(ar, "Flower", V(0.8, 0.8, 0.8), C(28 + k * 0.5, 7.7 + (k % 2) * 0.3, -11.8), k % 2 == 0 and RGB(255, 140, 180) or RGB(255, 230, 240)) end
for k = 0, 6 do
	ball(ar, "Flower", V(0.7, 0.7, 0.7), C(25.4, 1 + k * 0.95, -11.8), k % 2 == 0 and RGB(255, 140, 180) or RGB(255, 255, 255))
	ball(ar, "Flower", V(0.7, 0.7, 0.7), C(30.6, 1 + k * 0.95, -11.8), k % 2 == 1 and RGB(255, 140, 180) or RGB(255, 255, 255))
end
-- baguette
local bag = model("Baguette")
part(bag, "Bread", V(0.4, 0.4, 2.6), C(0, 0, 0), RGB(215, 160, 80))
bag.WorldPivot = CFrame.new(); bag:PivotTo(C(0, -300, 0))

------------------------------------------------------------------ personnages
makeChar("Lina", {kid = true, torso = RGB(250, 190, 60), legs = RGB(60, 70, 140), hair = RGB(70, 40, 25), style = "tails"})
makeChar("Robert", {torso = RGB(150, 110, 80), legs = RGB(80, 70, 60), hair = RGB(220, 220, 220), hat = {kind = "beret", color = RGB(30, 30, 50)}, mustache = RGB(230, 230, 230), belly = true, longSleeves = true})
makeChar("Mayor", {torso = RGB(40, 40, 60), legs = RGB(40, 40, 60), hair = RGB(90, 70, 50), tie = RGB(200, 30, 40), longSleeves = true, scarf = RGB(30, 80, 200), glasses = RGB(120, 160, 200)})
makeChar("Bride", {torso = RGB(250, 250, 250), legs = RGB(250, 250, 250), hair = RGB(200, 140, 60), style = "long", longSleeves = true})
makeChar("Groom", {torso = RGB(25, 25, 30), legs = RGB(25, 25, 30), hair = RGB(30, 25, 20), tie = RGB(250, 250, 250), longSleeves = true, skin = RGB(160, 110, 80)})
makeChar("Baker", {torso = RGB(245, 245, 245), legs = RGB(60, 60, 70), hair = RGB(60, 40, 30), style = "bun", hat = {kind = "chef", color = RGB(250, 250, 250)}, apron = RGB(230, 230, 230)})
makeChar("Teacher", {torso = RGB(120, 60, 120), legs = RGB(50, 50, 70), hair = RGB(40, 30, 25), style = "bun", glasses = RGB(60, 60, 60), longSleeves = true})
makeChar("Pupil", {kid = true, torso = RGB(90, 200, 120), legs = RGB(50, 50, 80), hair = RGB(230, 200, 100), style = "spiky"})
makeChar("Hair", {torso = RGB(240, 120, 170), legs = RGB(40, 40, 50), hair = RGB(150, 60, 180), style = "curly"})
local cols = {RGB(220, 90, 90), RGB(90, 170, 220), RGB(120, 190, 100), RGB(240, 150, 60)}
for i = 1, 4 do
	makeChar("X" .. i, {torso = cols[i], legs = RGB(50, 50, 80), hair = ({RGB(40, 30, 20), RGB(200, 150, 70), RGB(120, 60, 30), RGB(30, 30, 30)})[i], style = ({"short", "long", "short", "bun"})[i], skin = i % 2 == 0 and RGB(160, 110, 80) or nil})
end

W:SetAttribute("EpisodeReady", true)
print("EPISODE SERVER OK")
