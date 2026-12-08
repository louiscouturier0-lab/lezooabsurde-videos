-- Le Clos des Abonnés, épisode Roblox 2 « Les CLAP » : animation + caméra + clap magenta de synchro.
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local W = workspace
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)

local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false
gui.DisplayOrder = 100; gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local cover = Instance.new("Frame"); cover.Size = UDim2.fromScale(1, 1); cover.BorderSizePixel = 0
cover.BackgroundColor3 = Color3.new(0, 0, 0); cover.Parent = gui
local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BorderSizePixel = 0
flash.BackgroundColor3 = Color3.fromRGB(255, 235, 190); flash.BackgroundTransparency = 1; flash.Parent = gui

while not W:GetAttribute("EpisodeReady") do task.wait(0.1) end
local F = W:WaitForChild("Episode")
local kid, dad, mom, man = F:WaitForChild("Kid"), F:WaitForChild("Dad"), F:WaitForChild("Mom"), F:WaitForChild("Man")
local guests = {}
for i = 1, 4 do guests[i] = F:WaitForChild("Guest" .. i) end
kid:WaitForChild("Torch"); kid:WaitForChild("TorchTip"); man:WaitForChild("Tie")
local home = F:WaitForChild("Home")
local door, tag, knob = home:WaitForChild("ParentsDoor"), home:WaitForChild("DoorTag"), home:WaitForChild("Knob")
local glow = home:WaitForChild("UnderGlow")
task.wait(1)
local cam = W.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 60
local cc = Instance.new("ColorCorrectionEffect"); cc.Parent = Lighting

local function loadAnims(m)
	local hum = m:WaitForChild("Humanoid")
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local t = {}
	for k, id in pairs({idle = 507766388, walk = 507777826, cheer = 507770677, wave = 507770239, point = 507770453, laugh = 507770818, jump = 507765000}) do
		local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. id
		local tr = animator:LoadAnimation(a); tr.Looped = true
		t[k] = tr
	end
	t.current = nil
	return t
end
local function setAnim(A, name)
	if A.current == name then return end
	for k, tr in pairs(A) do if typeof(tr) == "Instance" and k ~= name then tr:Stop(0.15) end end
	if name ~= "none" then A[name]:Play(0.15) end
	A.current = name
end
local KA, DA, MA = loadAnims(kid), loadAnims(dad), loadAnims(mom)
local NA = {current = nil}
do local an = man:WaitForChild("Humanoid"):FindFirstChildOfClass("Animator"); if an then an:Destroy() end end
local GA = {}
for i = 1, 4 do GA[i] = loadAnims(guests[i]) end

-- applaudissements du monsieur (bras pilotés à la main)
local RS = man:WaitForChild("RightUpperArm"):WaitForChild("RightShoulder")
local LS = man:WaitForChild("LeftUpperArm"):WaitForChild("LeftShoulder")
local function clap(t, on)
	if not on then RS.Transform = CFrame.identity; LS.Transform = CFrame.identity; return end
	local s = 0.25 + 0.22 * math.sin(t * 2 * math.pi * 3.2)
	RS.Transform = CFrame.Angles(0, s, 0) * CFrame.Angles(math.rad(80), 0, 0)
	LS.Transform = CFrame.Angles(0, -s, 0) * CFrame.Angles(math.rad(80), 0, 0)
end

local DUR = {8.5, 4.4, 8.0, 5.4, 6.6, 7.9, 5.6, 7.4, 4.2, 7.6, 4.9}
local S = {0}
for i, d in ipairs(DUR) do S[i + 1] = S[i] + d end
local TOTAL = S[#S]
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function ease(x) x = clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local HIDE = C(0, -100, 0)
local function place(m, x, y, z, yaw) m:PivotTo(C(x, y + 3, z) * A(0, yaw, 0)) end
local function shot(p0, l0, p1, l1, x)
	local e = ease(x)
	return CFrame.lookAt(p0:Lerp(p1, e), l0:Lerp(l1, e))
end
local function headOf(m) return m.Head.Position end
local function yawTo(dx, dz) return math.atan2(-dx, -dz) end
-- héroïne allongée (tête vers +Z), k = 0 allongée, 1 assise
local function kidBed(k)
	local a = math.rad(90) * (1 - k)
	kid:PivotTo(C(300, lerp(3.6, 4.6, k), lerp(5.6, 5.0, k)) * A(a, 0, 0))
end
local DZ = 450
local function setDoor(ang)
	local hinge = C(-2, 20, DZ) * A(0, -ang, 0)
	door.CFrame = hinge * C(2, 0, 0)
	tag.CFrame = hinge * C(2, 2, -0.2)
	knob.CFrame = hinge * C(3.5, -0.4, -0.25)
end
local function torchOn(on)
	kid.Torch.SpotLight.Brightness = on and 5 or 0
	kid.Torch.Transparency = on and 0 or 1
	kid.TorchTip.Transparency = on and 0 or 1
end
local function night()
	Lighting.ClockTime = 0; Lighting.Brightness = 2
	Lighting.OutdoorAmbient = Color3.fromRGB(70, 78, 115); Lighting.Ambient = Color3.fromRGB(45, 45, 70)
	cc.Saturation = 0; cc.Contrast = 0; cc.TintColor = Color3.new(1, 1, 1); cc.Brightness = 0
end

local START = W:GetAttribute("StartAt") or 0
local T0 = os.clock() + 4.0
RunService.RenderStepped:Connect(function()
	local t = os.clock() - T0
	if t < -1.5 then cover.Visible = true; cover.BackgroundColor3 = Color3.new(0, 0, 0)
	elseif t < 0 then cover.Visible = true; cover.BackgroundColor3 = Color3.fromRGB(255, 0, 255)
	elseif t + START > TOTAL then cover.Visible = true; cover.BackgroundColor3 = Color3.new(0, 0, 0); return
	else cover.Visible = false end
	t = clamp(t + START, 0, TOTAL)
	night()
	flash.BackgroundTransparency = 1
	torchOn(false)
	clap(t, false)
	setDoor(0)
	glow.Transparency = 0
	-- par défaut : tout le monde à sa place
	kidBed(0); setAnim(KA, "idle")
	place(dad, 3.2, 16.6, DZ + 17.5, 0); place(mom, 6.8, 16.6, DZ + 17.5, 0)
	setAnim(DA, "idle"); setAnim(MA, "idle")
	place(man, -6, 16.2, DZ + 20.8, 0); setAnim(NA, "none")
	for i = 1, 4 do place(guests[i], -300 - 7.5 + i * 3, 0, 3.4, 0); setAnim(GA[i], "idle") end

	if t < S[2] then -- 0 : la ville où l'on n'applaudit pas, puis Léa au lit
		local lt = t - S[1]
		if lt < 4.3 then
			cam.CFrame = shot(V(-30, 26, -34), V(-10, 6, 16), V(-14, 11, -14), V(-12, 7, 14), lt / 4.3)
		else
			local h = headOf(kid)
			cam.CFrame = shot(h + V(0, 7, -2.5), h, h + V(0, 4.2, -1.6), h, (lt - 4.3) / 4.2)
		end
	elseif t < S[3] then -- 1 : CLAP ! elle se redresse
		local lt = t - S[2]
		kidBed(ease((lt - 0.2) / 0.5))
		local h = headOf(kid)
		local shake = lt > 0.3 and lt < 3.5 and math.sin(lt * 40) * 0.04 or 0
		cam.CFrame = shot(h + V(0.4, 0.3, -6), h, h + V(0.3, 0.2, -4), h, lt / DUR[2]) * C(shake, 0, 0)
	elseif t < S[4] then -- 2 : souvenir, personne n'applaudit à l'anniversaire
		local lt = t - S[3]
		cc.Saturation = -0.85; cc.TintColor = Color3.fromRGB(255, 225, 185); cc.Contrast = 0.1
		Lighting.ClockTime = 18.2; Lighting.OutdoorAmbient = Color3.fromRGB(160, 130, 110); Lighting.Ambient = Color3.fromRGB(120, 100, 90)
		if lt > 4.5 then setAnim(GA[2], "point") end
		cam.CFrame = shot(V(-300, 7, -13), V(-300, 5.8, 3), V(-300, 6.4, -8.5), V(-300, 6, 3), lt / DUR[3])
	elseif t < S[5] then -- 3 : l'affiche DISPARU
		local lt = t - S[4]
		cam.CFrame = shot(V(-39, 7.5, 1), V(-36, 6.2, 12), V(-36.3, 6.3, 7.2), V(-36, 6, 12), lt / DUR[4])
	elseif t < S[6] then -- 4 : minuit, la lampe torche, elle fouille les rues
		local lt = t - S[5]
		torchOn(true)
		local x = lerp(-66, -40, clamp(lt / 5.2, 0, 1))
		local look = lt > 5.2 and math.sin((lt - 5.2) * 3) * 0.9 or 0
		place(kid, x, 0.5, 7.5, -math.pi / 2 + look)
		setAnim(KA, lt < 5.2 and "walk" or "idle")
		cam.CFrame = shot(V(x + 9, 5.5, 1), V(x, 3.5, 8), V(x + 6, 4.5, -1), V(x, 3.5, 8.5), lt / DUR[5])
	elseif t < S[7] then -- 5 : elle entend, suit le bruit jusqu'à chez elle
		local lt = t - S[6]
		torchOn(true)
		if lt < 3.2 then
			place(kid, -12, 0.5, 7.5, lerp(-math.pi / 2, 0, ease(lt / 0.5)))
			setAnim(KA, "idle")
			local h = headOf(kid)
			cam.CFrame = shot(h + V(0.5, 0.2, -5.5), h, h + V(0.3, 0.1, -3.8), h, lt / 3.2)
		else
			local p = clamp((lt - 3.2) / 4.2, 0, 1)
			local x, z = lerp(-12, 0, p), lerp(7.5, 20.5, p)
			place(kid, x, z > 13 and 0 or 0.5, z, yawTo(12, 13))
			setAnim(KA, p < 1 and "walk" or "idle")
			cam.CFrame = shot(V(x - 5, 7, z - 13), V(0, 4, 22), V(x - 3, 6, z - 9), V(0, 4, 22), (lt - 3.2) / 4.7)
		end
	elseif t < S[8] then -- 6 : elle monte l'escalier
		local lt = t - S[7]
		torchOn(true)
		local p = clamp(lt / 5.2, 0, 1)
		local z = lerp(397.5, 421, p)
		place(kid, 0, clamp(math.ceil((z - 400) / 2.5) * 2, 0.3, 16), z, math.pi)
		setAnim(KA, p < 1 and "walk" or "idle")
		local h = headOf(kid)
		cam.CFrame = CFrame.lookAt(V(-2.5, 26, 430), h)
	elseif t < S[9] then -- 7 : le couloir, la porte de papa et maman, elle frappe
		local lt = t - S[8]
		torchOn(true)
		if lt < 3.6 then
			local p = clamp(lt / 3.4, 0, 1)
			local z = lerp(422, 446.6, p)
			place(kid, 0, 16, z, math.pi)
			setAnim(KA, p < 1 and "walk" or "idle")
			cam.CFrame = CFrame.lookAt(V(1.5, 20.5, 448.6), headOf(kid) + V(0, -0.5, 0))
		else
			place(kid, 0, 16, 446.6, math.pi)
			setAnim(KA, lt > 4.6 and lt < 5.6 and "point" or "idle")
			cam.CFrame = shot(V(-4.5, 19.8, 441), V(0, 19.5, 449), V(-4, 19.6, 442.5), V(0, 19.5, 449), (lt - 3.6) / 3.8)
		end
	elseif t < S[10] then -- 8 : pas de lave-vaisselle... elle ouvre
		local lt = t - S[9]
		torchOn(true)
		place(kid, 0, 16, 446.6, math.pi)
		if lt < 2.3 then
			local h = headOf(kid)
			setAnim(KA, "idle")
			cam.CFrame = shot(h + V(1.2, 0.3, 3.2), h, h + V(0.8, 0.2, 2.6), h, lt / 2.3)
		else
			setAnim(KA, "point")
			local o = ease((lt - 2.6) / 0.8)
			setDoor(math.rad(100) * o)
			glow.Transparency = o
			flash.BackgroundTransparency = 1 - 0.6 * math.max(0, 1 - math.abs(lt - 3.3) / 0.5)
			cam.CFrame = CFrame.lookAt(V(-1.2, 21.2, 439), V(0, 20, 452))
		end
	elseif t < S[11] then -- 9 : dans l'armoire, le monsieur disparu applaudit
		local lt = t - S[10]
		setDoor(math.rad(100)); glow.Transparency = 1
		place(kid, 0, 16, 448.5, math.pi)
		setAnim(DA, "none"); setAnim(MA, "none")
		clap(t, true)
		if lt < 3.3 then
			cam.CFrame = shot(V(5, 22.5, 455), V(5, 21, 467.5), V(5, 22, 458), V(5, 21, 467.5), lt / 3.3)
		else
			cam.CFrame = shot(V(-4, 21.5, 461), V(-6, 21, 470.8), V(-5, 21.3, 464.5), V(-6, 21.2, 470.8), (lt - 3.3) / 4.3)
		end
	else -- 10 : il paie son loyer en bravos
		local lt = t - S[11]
		setDoor(math.rad(100)); glow.Transparency = 1
		place(kid, 0, 16, 448.5, math.pi)
		setAnim(DA, "none"); setAnim(MA, "none")
		clap(t, true)
		local h = headOf(man)
		cam.CFrame = shot(h + V(1.8, 0.0, -6.5), h + V(0.8, -0.4, 0), h + V(1.4, -0.1, -5.2), h + V(0.8, -0.5, 0), lt / DUR[11])
	end
end)
