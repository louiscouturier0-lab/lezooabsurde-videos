-- Le Clos des Abonnés : construit le décor et les personnages (statique). Le client anime tout.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
Players.CharacterAutoLoads = false
Lighting.ClockTime = 14
Lighting.Brightness = 3
Lighting.GlobalShadows = true

local W = workspace
local old = W:FindFirstChild("Episode")
if old then old:Destroy() end
local F = Instance.new("Folder"); F.Name = "Episode"; F.Parent = W
local sp = W:FindFirstChildOfClass("SpawnLocation"); if sp then sp:Destroy() end
local bp = W:FindFirstChild("Baseplate")
if bp then bp.Color = Color3.fromRGB(104, 186, 74); bp.Material = Enum.Material.Grass; bp.Transparency = 0 end
for _, d in ipairs(bp and bp:GetChildren() or {}) do if d:IsA("Texture") or d:IsA("Decal") then d:Destroy() end end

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
local V, C, RGB = Vector3.new, CFrame.new, Color3.fromRGB

-- haie, arbres, maisons du jardin
part(F, "Hedge", V(70, 7, 3), C(0, 3.5, 16), RGB(52, 128, 58), Enum.Material.Grass)
local function tree(parent, x, z, s)
	part(parent, "Trunk", V(2, 10, 2) * s, C(x, 5 * s, z), RGB(110, 72, 44), Enum.Material.Wood)
	part(parent, "Leaves", V(12, 12, 12) * s, C(x, 13 * s, z), RGB(76, 168, 72), Enum.Material.Grass, Enum.PartType.Ball)
end
local function house(parent, x, z, wall, roof)
	local m = Instance.new("Model"); m.Name = "House"; m.Parent = parent
	part(m, "Body", V(16, 12, 14), C(x, 6, z), wall, Enum.Material.Concrete)
	part(m, "Roof1", V(18, 2, 16), C(x, 13, z), roof, Enum.Material.Slate)
	part(m, "Roof2", V(13, 2, 11), C(x, 15, z), roof, Enum.Material.Slate)
	part(m, "Roof3", V(8, 2, 6), C(x, 17, z), roof, Enum.Material.Slate)
	part(m, "Door", V(3.5, 6, 0.4), C(x, 3, z - 7.1), RGB(110, 70, 40), Enum.Material.Wood)
	part(m, "WinL", V(3.5, 3, 0.4), C(x - 4.8, 7.5, z - 7.1), RGB(160, 215, 240), Enum.Material.Glass)
	part(m, "WinR", V(3.5, 3, 0.4), C(x + 4.8, 7.5, z - 7.1), RGB(160, 215, 240), Enum.Material.Glass)
	return m
end
tree(F, -26, 30, 1); tree(F, 28, 34, 1.2); tree(F, -40, 46, 1.1)
house(F, -34, 48, RGB(242, 225, 194), RGB(192, 80, 59))
house(F, 36, 56, RGB(230, 211, 240), RGB(91, 107, 191))

-- tas de blocs + blocs de la cabane
local BRICK = RGB(201, 123, 74)
local blocks = Instance.new("Folder"); blocks.Name = "Blocks"; blocks.Parent = F
for i, p in ipairs({V(16, 2, 4), V(20, 2, 4), V(18, 2, 8), V(18, 6, 6)}) do
	part(blocks, "Pile" .. i, V(4, 4, 4), C(p), BRICK, Enum.Material.Brick)
end
for i = 1, 3 do part(blocks, "B" .. i, V(4, 4, 4), C(0, -50, 0), BRICK, Enum.Material.Brick) end

-- tours (étages révélés par le client)
local towers = Instance.new("Folder"); towers.Name = "Towers"; towers.Parent = F
for i = 1, 24 do
	local p = part(towers, "L" .. i, V(7, 4, 7), C(-12, 2 + (i - 1) * 4, 8), i % 2 == 0 and RGB(186, 110, 64) or BRICK, Enum.Material.Brick)
	p.Transparency = 1
end
for i = 1, 36 do
	local p = part(towers, "K" .. i, V(9, 4, 9), C(13, 2 + (i - 1) * 4, 10), i % 2 == 0 and RGB(140, 148, 165) or RGB(156, 164, 182), Enum.Material.Cobblestone)
	p.Transparency = 1
end
local moon = part(F, "Moon", V(40, 40, 40), C(13, -200, 10), RGB(255, 243, 196), Enum.Material.Neon, Enum.PartType.Ball)
local clouds = Instance.new("Folder"); clouds.Name = "Clouds"; clouds.Parent = F
for i = 1, 7 do
	local p = part(clouds, "C" .. i, V(14, 10, 14) * (0.7 + (i % 3) * 0.25), C(-12 + (i - 4) * 6, -200, 8 + (i % 2) * 4), RGB(255, 255, 255), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
end

-- la ville (cachée au début)
local town = Instance.new("Folder"); town.Name = "Town"; town.Parent = F
local walls = {RGB(242, 225, 194), RGB(230, 211, 240), RGB(207, 232, 208), RGB(245, 208, 192), RGB(208, 223, 245)}
local roofs = {RGB(192, 80, 59), RGB(91, 107, 191), RGB(63, 143, 58), RGB(181, 82, 59), RGB(122, 75, 155)}
local k = 0
for row, z in ipairs({30, 52, 74}) do
	for x = -84, 84, 24 do
		if not (row == 1 and math.abs(x) < 30) then
			k += 1
			local m = house(town, x + (row % 2) * 12, z, walls[k % 5 + 1], roofs[k % 5 + 1])
			for _, d in ipairs(m:GetChildren()) do d.Transparency = 1 end
		end
	end
end

-- personnages (vrais avatars Roblox R15, couleurs perso)
local function makeChar(name, torso, legs, skin)
	local d = Instance.new("HumanoidDescription")
	d.HeadColor = skin; d.TorsoColor = torso; d.LeftArmColor = torso; d.RightArmColor = torso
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
local function attach(m, partName, size, offset, color, mat, transp)
	local base = m:FindFirstChild(partName)
	local p = Instance.new("Part")
	p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.CanCollide = false; p.Anchored = false; p.Massless = true; p.Transparency = transp or 0
	p.CFrame = base.CFrame * offset
	local w = Instance.new("WeldConstraint"); w.Part0 = base; w.Part1 = p; w.Parent = p
	p.Parent = m
	return p
end
local lucas = makeChar("Lucas", RGB(61, 123, 217), RGB(59, 63, 88), RGB(243, 198, 155))
local kevin = makeChar("Kevin", RGB(224, 83, 61), RGB(47, 79, 58), RGB(217, 162, 122))
attach(lucas, "Head", V(1.35, 0.45, 1.35), C(0, 0.62, 0.05), RGB(90, 58, 34)).Name = "Hair"
attach(lucas, "Head", V(1.35, 0.9, 0.35), C(0, 0.25, 0.55), RGB(90, 58, 34)).Name = "HairBack"
attach(kevin, "Head", V(1.4, 0.5, 1.4), C(0, 0.65, 0.05), RGB(30, 30, 36)).Name = "Cap"
attach(kevin, "Head", V(1.2, 0.15, 0.7), C(0, 0.45, -0.85), RGB(30, 30, 36)).Name = "Brim"
local sash = attach(lucas, "UpperTorso", V(0.5, 2.6, 0.12), C(0, 0, -0.55) * CFrame.Angles(0, 0, math.rad(40)), RGB(216, 52, 63), nil, 1)
sash.Name = "Sash"
local letter = attach(lucas, "RightHand", V(1.6, 1.1, 0.1), C(0, -0.4, -0.6) * CFrame.Angles(math.rad(-20), 0, 0), RGB(255, 255, 255), nil, 1)
letter.Name = "Letter"

W:SetAttribute("EpisodeReady", true)
