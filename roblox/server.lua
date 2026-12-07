-- Le Clos des Abonnés, épisode Roblox 2 « Les CLAP » : construit tous les décors et personnages (statique).
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
Players.CharacterAutoLoads = false
Lighting.ClockTime = 0
Lighting.Brightness = 2
Lighting.GlobalShadows = true
Lighting.OutdoorAmbient = Color3.fromRGB(70, 78, 115)
Lighting.Ambient = Color3.fromRGB(45, 45, 70)

local W = workspace
local old = W:FindFirstChild("Episode")
if old then old:Destroy() end
local F = Instance.new("Folder"); F.Name = "Episode"; F.Parent = W
local sp = W:FindFirstChildOfClass("SpawnLocation"); if sp then sp:Destroy() end
local bp = W:FindFirstChild("Baseplate")
if bp then bp.Color = Color3.fromRGB(70, 130, 60); bp.Material = Enum.Material.Grass; bp.Transparency = 0 end
for _, d in ipairs(bp and bp:GetChildren() or {}) do if d:IsA("Texture") or d:IsA("Decal") then d:Destroy() end end

local V, C, RGB, A = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false
	p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function light(p, color, bright, range, kind)
	local l = Instance.new(kind or "PointLight"); l.Color = color; l.Brightness = bright; l.Range = range; l.Shadows = true; l.Parent = p
	return l
end
local function sign(parent, name, size, cf, bg, txt, fg)
	local p = part(parent, name, size, cf, bg)
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 60; g.LightInfluence = 0.4; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(0.92, 0.9); t.Position = UDim2.fromScale(0.04, 0.05)
	t.BackgroundTransparency = 1; t.Text = txt; t.TextScaled = true; t.TextColor3 = fg; t.Font = Enum.Font.FredokaOne; t.Parent = g
	return p
end

------------------------------------------------------------------ LA VILLE (nuit)
local town = Instance.new("Folder"); town.Name = "Town"; town.Parent = F
part(town, "Road", V(320, 0.2, 14), C(0, 0.1, 0), RGB(52, 54, 62), Enum.Material.Asphalt)
for x = -150, 150, 12 do part(town, "Line", V(5, 0.22, 0.5), C(x, 0.12, 0), RGB(235, 220, 120)) end
part(town, "Walk", V(320, 0.5, 6), C(0, 0.25, 10), RGB(200, 196, 190), Enum.Material.Concrete)
part(town, "WalkB", V(320, 0.5, 6), C(0, 0.25, -10), RGB(200, 196, 190), Enum.Material.Concrete)
local function house(parent, x, z, wall, roof, lit)
	local m = Instance.new("Model"); m.Name = "House"; m.Parent = parent
	part(m, "Body", V(16, 12, 14), C(x, 6, z), wall, Enum.Material.Concrete)
	part(m, "Roof1", V(18, 2, 16), C(x, 13, z), roof, Enum.Material.Slate)
	part(m, "Roof2", V(13, 2, 11), C(x, 15, z), roof, Enum.Material.Slate)
	part(m, "Roof3", V(8, 2, 6), C(x, 17, z), roof, Enum.Material.Slate)
	part(m, "Door", V(3.5, 6, 0.4), C(x, 3, z - 7.1), RGB(110, 70, 40), Enum.Material.Wood)
	local wl = part(m, "WinL", V(3.5, 3, 0.4), C(x - 4.8, 7.5, z - 7.1), lit and RGB(255, 205, 120) or RGB(40, 50, 80), lit and Enum.Material.Neon or Enum.Material.Glass)
	part(m, "WinR", V(3.5, 3, 0.4), C(x + 4.8, 7.5, z - 7.1), RGB(40, 50, 80), Enum.Material.Glass)
	part(m, "DoorLamp", V(0.6, 0.6, 0.6), C(x + 2.6, 6.8, z - 7.4), RGB(255, 220, 150), Enum.Material.Neon)
	return m
end
local walls = {RGB(242, 225, 194), RGB(230, 211, 240), RGB(207, 232, 208), RGB(245, 208, 192), RGB(208, 223, 245)}
local roofs = {RGB(192, 80, 59), RGB(91, 107, 191), RGB(63, 143, 58), RGB(181, 82, 59), RGB(122, 75, 155)}
local k = 0
for x = -144, 144, 24 do
	k += 1
	house(town, x, 30, walls[k % 5 + 1], roofs[k % 5 + 1], k % 3 == 0)
	house(town, x + 12, -30, walls[(k + 2) % 5 + 1], roofs[(k + 1) % 5 + 1], k % 4 == 0)
end
-- la maison de l'héroïne (x = 0) : porte jaune
local hd = part(town, "HomeDoor", V(3.6, 6.1, 0.5), C(0, 3.05, 22.85), RGB(240, 190, 60), Enum.Material.Wood)
local function lamppost(x, z)
	part(town, "Pole", V(0.6, 12, 0.6), C(x, 6, z), RGB(40, 44, 50), Enum.Material.Metal)
	part(town, "Arm", V(0.4, 0.4, 2.5), C(x, 11.8, z - 1), RGB(40, 44, 50), Enum.Material.Metal)
	local b = part(town, "Bulb", V(1.4, 0.8, 1.4), C(x, 11.3, z - 2.2), RGB(255, 222, 150), Enum.Material.Neon)
	light(b, RGB(255, 210, 140), 2.2, 26)
end
for x = -132, 132, 24 do lamppost(x, 12.5) end
-- l'affiche DISPARU sur le lampadaire x = -36
sign(town, "Poster", V(3.2, 4.2, 0.1), C(-36, 6, 12.1), RGB(245, 238, 215), "DISPARU\n\nIl avait\napplaudi.\n\nIl y a 7 ans", RGB(40, 30, 30))
-- panneau de la ville
part(town, "SignPost1", V(0.5, 7, 0.5), C(-16, 3.5, 14.5), RGB(90, 60, 40), Enum.Material.Wood)
part(town, "SignPost2", V(0.5, 7, 0.5), C(-8, 3.5, 14.5), RGB(90, 60, 40), Enum.Material.Wood)
sign(town, "Rule", V(10, 3.6, 0.3), C(-12, 7.5, 14.3), RGB(200, 40, 50), "ICI, ON N'APPLAUDIT PAS", RGB(255, 255, 255))
for i, x in ipairs({-60, -20, 40, 76}) do
	part(town, "Trunk", V(1.6, 8, 1.6), C(x, 4, 40 + (i % 2) * 6), RGB(90, 60, 40), Enum.Material.Wood)
	part(town, "Leaves", V(10, 10, 10), C(x, 11, 40 + (i % 2) * 6), RGB(40, 90, 50), Enum.Material.Grass, Enum.PartType.Ball)
end

------------------------------------------------------------------ LA CHAMBRE DE L'HÉROÏNE (x = 300)
local room = Instance.new("Folder"); room.Name = "KidRoom"; room.Parent = F
local RX = 300
part(room, "Floor", V(24, 0.4, 24), C(RX, 0.2, 2), RGB(150, 100, 70), Enum.Material.WoodPlanks)
part(room, "WallBack", V(24, 16, 0.6), C(RX, 8, 13), RGB(45, 60, 120))
part(room, "WallL", V(0.6, 16, 24), C(RX - 12, 8, 2), RGB(45, 60, 120))
part(room, "WallR", V(0.6, 16, 24), C(RX + 12, 8, 2), RGB(45, 60, 120))
part(room, "Ceil", V(24, 0.4, 24), C(RX, 16, 2), RGB(35, 45, 90))
for i = 1, 14 do part(room, "Star", V(0.5, 0.5, 0.1), C(RX - 10 + (i * 7.3) % 20, 6 + (i * 3.7) % 9, 12.65), RGB(255, 230, 120), Enum.Material.Neon) end
part(room, "Window", V(5, 4, 0.2), C(RX + 6, 9, 12.6), RGB(20, 30, 60), Enum.Material.Glass)
part(room, "BedFrame", V(6, 2, 10), C(RX, 1.2, 4), RGB(220, 170, 60), Enum.Material.Wood)
part(room, "Headboard", V(6.4, 5, 0.6), C(RX, 2.7, 9.3), RGB(220, 170, 60), Enum.Material.Wood)
part(room, "Mattress", V(5.6, 0.8, 9.6), C(RX, 2.5, 4), RGB(240, 240, 250), Enum.Material.Fabric)
part(room, "Pillow", V(4, 0.7, 2), C(RX, 3.1, 7.9), RGB(250, 250, 255), Enum.Material.Fabric)
part(room, "Blanket", V(5.8, 1.1, 6.6), C(RX, 3.0, 1.6), RGB(200, 40, 55), Enum.Material.Fabric)
part(room, "Rug", V(8, 0.1, 6), C(RX - 6, 0.45, -3), RGB(240, 200, 60), Enum.Material.Fabric)
local nl = part(room, "NightLight", V(0.6, 0.6, 0.6), C(RX - 4, 3.2, 9), RGB(150, 190, 255), Enum.Material.Neon)
light(nl, RGB(140, 170, 255), 1.4, 18)

------------------------------------------------------------------ LE SOUVENIR : ANNIVERSAIRE (x = -300)
local party = Instance.new("Folder"); party.Name = "Party"; party.Parent = F
local PX = -300
part(party, "Floor", V(40, 0.4, 30), C(PX, 0.2, 2), RGB(170, 120, 80), Enum.Material.WoodPlanks)
part(party, "Table", V(14, 0.6, 4), C(PX, 3, 0), RGB(250, 250, 250))
for _, dx in ipairs({-6, 6}) do part(party, "Leg", V(0.5, 3, 0.5), C(PX + dx, 1.5, 0), RGB(200, 160, 90)) end
part(party, "Cake", V(3, 1.6, 3), C(PX, 4.1, 0), RGB(250, 220, 230), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).CFrame = C(PX, 4.1, 0) * A(0, 0, math.rad(90))
for i = -1, 1 do part(party, "Candle", V(0.2, 0.8, 0.2), C(PX + i * 0.7, 5.3, 0), RGB(120, 180, 255)); part(party, "Flame", V(0.25, 0.3, 0.25), C(PX + i * 0.7, 5.85, 0), RGB(255, 190, 60), Enum.Material.Neon) end
part(party, "PoleL", V(0.4, 11, 0.4), C(PX - 8, 5.5, 8), RGB(200, 160, 90))
part(party, "PoleR", V(0.4, 11, 0.4), C(PX + 8, 5.5, 8), RGB(200, 160, 90))
sign(party, "Banner", V(16, 2.4, 0.2), C(PX, 10, 8), RGB(250, 210, 80), "JOYEUX ANNIVERSAIRE JOJO !", RGB(170, 40, 40))
for i, c in ipairs({RGB(240, 80, 80), RGB(90, 160, 250), RGB(250, 210, 60), RGB(120, 220, 120)}) do
	part(party, "Balloon", V(1.6, 2, 1.6), C(PX - 11 + i * 4.4, 11.5 + (i % 2), 9), c, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
end
local pl = part(party, "Lamp", V(1, 1, 1), C(PX, 14, -4), RGB(255, 230, 190), Enum.Material.Neon)
light(pl, RGB(255, 225, 180), 2.5, 40)
part(party, "Back", V(40, 20, 0.5), C(PX, 10, 12), RGB(220, 150, 120))

------------------------------------------------------------------ LA MAISON : ESCALIER, COULOIR, CHAMBRE DES PARENTS (z = 400)
local home = Instance.new("Folder"); home.Name = "Home"; home.Parent = F
local Z = 400
part(home, "FloorLow", V(14, 0.4, 14), C(0, 0.2, Z - 6), RGB(150, 100, 70), Enum.Material.WoodPlanks)
for i = 1, 8 do
	part(home, "Step" .. i, V(9, 2, 2.6), C(0, i * 2 - 1, Z + (i - 1) * 2.5 + 1.25), RGB(190, 140, 90), Enum.Material.WoodPlanks)
	part(home, "StepRun" .. i, V(4, 0.12, 2.4), C(0, i * 2 + 0.06, Z + (i - 1) * 2.5 + 1.25), RGB(170, 40, 50), Enum.Material.Fabric)
end
for i = 0, 8 do part(home, "Baluster", V(0.3, 4, 0.3), C(4.4, i * 2 + 2.2, Z + i * 2.5), RGB(250, 250, 250)) end
do local p0, p1 = V(4.4, 4.3, Z), V(4.4, 20.3, Z + 20); part(home, "Rail", V(0.5, 0.5, (p1 - p0).Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), RGB(250, 250, 250)) end
part(home, "FloorUp", V(12, 0.4, 32), C(0, 15.8, Z + 36), RGB(150, 100, 70), Enum.Material.WoodPlanks)
part(home, "Carpet", V(3.5, 0.1, 28), C(0, 16.05, Z + 35), RGB(170, 40, 50), Enum.Material.Fabric)
for i = 0, 5 do part(home, "Dot", V(1.6, 0.12, 1.6), C(0, 16.1, Z + 23 + i * 4.5), RGB(240, 200, 70), Enum.Material.Fabric, Enum.PartType.Cylinder).CFrame = C(0, 16.1, Z + 23 + i * 4.5) * A(0, 0, math.rad(90)) end
part(home, "WallL", V(0.6, 34, 72), C(-6, 15, Z + 16), RGB(60, 90, 95))
part(home, "WallR", V(0.6, 34, 52), C(6, 15, Z + 26), RGB(60, 90, 95))
part(home, "WallBottom", V(14, 16, 0.6), C(0, 8, Z - 13), RGB(60, 90, 95))
part(home, "CeilHall", V(12, 0.4, 32), C(0, 30, Z + 36), RGB(50, 70, 75))
for i = 0, 3 do
	part(home, "Frame", V(0.2, 2.6, 2), C(-5.65, 21, Z + 24 + i * 6), RGB(120, 80, 50), Enum.Material.Wood)
	part(home, "Pic", V(0.22, 2, 1.4), C(-5.6, 21, Z + 24 + i * 6), ({RGB(240, 180, 80), RGB(120, 190, 240), RGB(200, 120, 200), RGB(140, 210, 140)})[i + 1])
end
local hl = part(home, "HallLamp", V(1, 0.4, 1), C(0, 29.6, Z + 30), RGB(200, 210, 255), Enum.Material.Neon)
light(hl, RGB(140, 160, 230), 0.8, 30)
-- mur du fond avec la porte des parents (z = 450)
local DZ = Z + 50
part(home, "DoorWallL", V(4, 14, 0.6), C(-4, 23, DZ), RGB(60, 90, 95))
part(home, "DoorWallR", V(4, 14, 0.6), C(4, 23, DZ), RGB(60, 90, 95))
part(home, "DoorWallTop", V(4, 6, 0.6), C(0, 27, DZ), RGB(60, 90, 95))
part(home, "DoorFrameL", V(0.4, 8.2, 0.8), C(-2.1, 20.1, DZ), RGB(245, 245, 245))
part(home, "DoorFrameR", V(0.4, 8.2, 0.8), C(2.1, 20.1, DZ), RGB(245, 245, 245))
part(home, "DoorFrameT", V(4.6, 0.4, 0.8), C(0, 24.1, DZ), RGB(245, 245, 245))
local door = part(home, "ParentsDoor", V(4, 8, 0.3), C(0, 20, DZ), RGB(240, 235, 225), Enum.Material.Wood)
local tag = sign(home, "DoorTag", V(2.4, 0.9, 0.05), C(0, 22, DZ - 0.2), RGB(255, 250, 240), "PAPA & MAMAN", RGB(200, 40, 60))
part(home, "Knob", V(0.3, 0.3, 0.3), C(1.5, 19.6, DZ - 0.25), RGB(220, 180, 60), Enum.Material.Metal, Enum.PartType.Ball)
part(home, "UnderGlow", V(3.8, 0.12, 0.2), C(0, 16.08, DZ - 0.3), RGB(255, 190, 90), Enum.Material.Neon)
-- chambre des parents
part(home, "PRoomL", V(0.6, 14, 24), C(-12, 23, DZ + 12), RGB(150, 70, 80))
part(home, "PRoomR", V(0.6, 14, 24), C(12, 23, DZ + 12), RGB(150, 70, 80))
part(home, "PRoomBack", V(24, 14, 0.6), C(0, 23, DZ + 23), RGB(150, 70, 80))
part(home, "PRoomL2", V(6, 14, 0.6), C(-9, 23, DZ), RGB(150, 70, 80))
part(home, "PRoomR2", V(6, 14, 0.6), C(9, 23, DZ), RGB(150, 70, 80))
part(home, "PRoomFloor", V(24, 0.4, 24), C(0, 15.8, DZ + 12), RGB(140, 95, 65), Enum.Material.WoodPlanks)
part(home, "PRoomCeil", V(24, 0.4, 24), C(0, 30, DZ + 12), RGB(120, 60, 70))
part(home, "PBed", V(9, 2, 10), C(5, 17, DZ + 16), RGB(120, 80, 50), Enum.Material.Wood)
part(home, "PMattress", V(8.6, 0.8, 9.6), C(5, 18.4, DZ + 16), RGB(245, 245, 250), Enum.Material.Fabric)
part(home, "PHead", V(9.4, 6, 0.6), C(5, 19, DZ + 21.3), RGB(120, 80, 50), Enum.Material.Wood)
part(home, "PBlanket", V(8.8, 1.3, 7), C(5, 19.3, DZ + 14), RGB(240, 200, 80), Enum.Material.Fabric)
part(home, "BedsideTable", V(2, 3, 2), C(10.5, 17.5, DZ + 20), RGB(120, 80, 50), Enum.Material.Wood)
local lamp = part(home, "BedsideLamp", V(1.2, 1.2, 1.2), C(10.5, 19.8, DZ + 20), RGB(255, 210, 140), Enum.Material.Neon)
light(lamp, RGB(255, 200, 130), 2.5, 30)
-- l'armoire
local WX, WZ = -6, DZ + 20.5
part(home, "WBack", V(6, 11, 0.4), C(WX, 21.5, WZ + 2), RGB(110, 70, 45), Enum.Material.Wood)
part(home, "WSideL", V(0.4, 11, 4), C(WX - 3, 21.5, WZ), RGB(110, 70, 45), Enum.Material.Wood)
part(home, "WSideR", V(0.4, 11, 4), C(WX + 3, 21.5, WZ), RGB(110, 70, 45), Enum.Material.Wood)
part(home, "WTop", V(6.4, 0.5, 4.4), C(WX, 27.2, WZ), RGB(110, 70, 45), Enum.Material.Wood)
part(home, "WBottom", V(6, 0.5, 4), C(WX, 16.2, WZ), RGB(110, 70, 45), Enum.Material.Wood)
part(home, "WDoorL", V(3, 10.5, 0.3), C(WX - 3, 21.5, WZ - 2) * A(0, math.rad(-110), 0) * C(-1.5, 0, 0), RGB(130, 85, 55), Enum.Material.Wood)
part(home, "WDoorR", V(3, 10.5, 0.3), C(WX + 3, 21.5, WZ - 2) * A(0, math.rad(110), 0) * C(1.5, 0, 0), RGB(130, 85, 55), Enum.Material.Wood)
part(home, "Hanger", V(5.4, 0.2, 0.2), C(WX, 26.2, WZ + 1), RGB(180, 180, 180), Enum.Material.Metal)
local wl2 = part(home, "WLight", V(0.5, 0.2, 0.5), C(WX, 26.8, WZ), RGB(255, 230, 180), Enum.Material.Neon)
light(wl2, RGB(255, 225, 170), 1.5, 10)
sign(home, "Sign7", V(2.4, 1.2, 0.05), C(WX + 1.8, 24.6, WZ + 1.75), RGB(255, 250, 230), "LOYER :\n1 BRAVO", RGB(60, 40, 30))

------------------------------------------------------------------ PERSONNAGES (avatars R15)
local function makeChar(name, torso, legs, skin)
	local d = Instance.new("HumanoidDescription")
	d.HeadColor = skin; d.TorsoColor = torso; d.LeftArmColor = skin; d.RightArmColor = skin
	d.LeftLegColor = legs; d.RightLegColor = legs
	local m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	m.Name = name
	m.HumanoidRootPart.Anchored = true
	m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.Humanoid.DisplayName = " "
	m.Humanoid.NameDisplayDistance = 0
	m.Humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
	local an = m:FindFirstChild("Animate"); if an then an:Destroy() end
	m.Parent = F
	m:PivotTo(C(0, -100, 0))
	return m
end
local function attach(m, partName, size, offset, color, mat, shape, name)
	local base = m:FindFirstChild(partName)
	local p = Instance.new("Part")
	p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.CanCollide = false; p.Anchored = false; p.Massless = true
	p.CFrame = base.CFrame * offset
	local w = Instance.new("WeldConstraint"); w.Part0 = base; w.Part1 = p; w.Parent = p
	p.Name = name or "Acc"
	p.Parent = m
	return p
end
local function sleeves(m, color)
	for _, n in ipairs({"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm"}) do
		local b = m:FindFirstChild(n); if b then b.Color = color end
	end
end
local SKIN = RGB(245, 205, 165)
-- Léa, l'héroïne, en pyjama étoilé
local kid = makeChar("Kid", RGB(40, 55, 120), RGB(40, 55, 120), SKIN)
sleeves(kid, RGB(40, 55, 120))
attach(kid, "Head", V(1.4, 0.5, 1.4), C(0, 0.62, 0.05), RGB(225, 100, 40), nil, nil, "Hair")
attach(kid, "Head", V(1.4, 1.5, 0.4), C(0, 0.0, 0.58), RGB(225, 100, 40), nil, nil, "HairBack")
attach(kid, "Head", V(0.45, 0.8, 0.45), C(-0.85, 0.1, 0.25), RGB(225, 100, 40), nil, nil, "TailL")
attach(kid, "Head", V(0.45, 0.8, 0.45), C(0.85, 0.1, 0.25), RGB(225, 100, 40), nil, nil, "TailR")
for i = 1, 5 do attach(kid, "UpperTorso", V(0.18, 0.18, 0.05), C(-0.6 + (i * 0.37) % 1.2, -0.5 + (i * 0.29) % 1, -0.52), RGB(255, 220, 90), Enum.Material.Neon, nil, "Star") end
local torch = attach(kid, "RightHand", V(0.35, 0.35, 1.3), C(0, -0.2, -0.55), RGB(200, 40, 40), Enum.Material.Metal, nil, "Torch")
local beam = Instance.new("SpotLight"); beam.Face = Enum.NormalId.Front; beam.Range = 45; beam.Angle = 40; beam.Brightness = 0
beam.Color = RGB(255, 245, 210); beam.Shadows = true; beam.Parent = torch
local tip = attach(kid, "RightHand", V(0.38, 0.38, 0.1), C(0, -0.2, -1.22), RGB(255, 250, 220), Enum.Material.Neon, nil, "TorchTip")
-- les parents
local dad = makeChar("Dad", RGB(230, 230, 235), RGB(60, 70, 120), RGB(230, 185, 145))
attach(dad, "Head", V(1.35, 0.4, 1.35), C(0, 0.62, 0.05), RGB(80, 55, 35), nil, nil, "Hair")
local mom = makeChar("Mom", RGB(240, 150, 180), RGB(240, 150, 180), SKIN)
attach(mom, "Head", V(1.4, 0.5, 1.4), C(0, 0.62, 0.05), RGB(225, 100, 40), nil, nil, "Hair")
attach(mom, "Head", V(1.4, 1.8, 0.4), C(0, -0.1, 0.58), RGB(225, 100, 40), nil, nil, "HairBack")
-- le monsieur disparu (barbe de sept ans)
local man = makeChar("Man", RGB(120, 120, 130), RGB(60, 60, 70), RGB(235, 195, 160))
sleeves(man, RGB(120, 120, 130))
attach(man, "Head", V(1.3, 0.35, 1.3), C(0, 0.72, 0), RGB(30, 30, 35), nil, nil, "HatBrim")
attach(man, "Head", V(0.95, 0.7, 0.95), C(0, 1.1, 0), RGB(30, 30, 35), nil, nil, "Hat")
attach(man, "Head", V(1.25, 1.6, 0.35), C(0, -0.85, -0.5), RGB(235, 235, 240), nil, nil, "Beard")
attach(man, "Head", V(0.9, 0.18, 0.15), C(0, -0.12, -0.62), RGB(235, 235, 240), nil, nil, "Moustache")
attach(man, "UpperTorso", V(0.3, 1.3, 0.05), C(0, -0.1, -0.53), RGB(170, 30, 40), nil, nil, "Tie")
-- les invités de l'anniversaire
local guests = {}
local gcol = {{RGB(220, 90, 90), RGB(60, 60, 90)}, {RGB(90, 170, 120), RGB(70, 50, 40)}, {RGB(250, 200, 80), RGB(50, 70, 120)}, {RGB(150, 110, 200), RGB(40, 40, 40)}}
for i = 1, 4 do
	local g = makeChar("Guest" .. i, gcol[i][1], gcol[i][2], i % 2 == 0 and RGB(200, 150, 110) or SKIN)
	attach(g, "Head", V(0.6, 1.0, 0.6), C(0, 1.1, 0), ({RGB(255, 80, 120), RGB(80, 200, 255), RGB(255, 220, 60), RGB(120, 230, 120)})[i], Enum.Material.Neon, nil, "PartyHat")
	guests[i] = g
end
W:SetAttribute("EpisodeReady", true)
