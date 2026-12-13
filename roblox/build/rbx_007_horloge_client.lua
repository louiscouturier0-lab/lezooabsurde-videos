-- Le Clos des Abonnés : bibliothèque commune côté client (caméra, poses, clap magenta). Généré par roblox/build.py.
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
flash.BackgroundColor3 = Color3.new(1, 1, 1); flash.BackgroundTransparency = 1; flash.ZIndex = 2; flash.Parent = gui

while not W:GetAttribute("EpisodeReady") do task.wait(0.1) end
local F = W:WaitForChild("Episode")
task.wait(1.5)
local function get(name)
	local o = F:FindFirstChild(name, true)
	while not o do task.wait(0.1); o = F:FindFirstChild(name, true) end
	return o
end
local cam = W.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 60
local cc = Instance.new("ColorCorrectionEffect"); cc.Parent = Lighting

local V, C, A, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local R = math.rad
local HIDE = C(0, -300, 0)
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function ease(x) x = clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function prog(lt, t0, d) return clamp((lt - t0) / d, 0, 1) end
local function shot(p0, l0, p1, l1, x)
	local e = ease(x)
	return CFrame.lookAt(p0:Lerp(p1, e), l0:Lerp(l1, e))
end
local function yawTo(dx, dz) return math.atan2(-dx, -dz) end

------------------------------------------------------------------ personnages : poses procédurales
local RIG = {}
local JN = {"Neck", "Waist", "LeftShoulder", "RightShoulder", "LeftElbow", "RightElbow", "LeftHip", "RightHip", "LeftKnee", "RightKnee"}
local function rig(m)
	if RIG[m] then return RIG[m] end
	local hum = m:WaitForChild("Humanoid")
	local an = hum:FindFirstChildOfClass("Animator"); if an then an:Destroy() end
	local j = {}
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") then j[d.Name] = d end end
	RIG[m] = {j = j, H = m:GetAttribute("H") or 3}
	return RIG[m]
end
-- p : table d'angles en degrés : la/ra (épaules, + = bras vers l'avant), laz/raz (écart latéral), le/re (coudes),
--     ll/rl (hanches), lk/rk (genoux), nx/ny (tête : hocher / tourner), wx/wy (buste)
local function pose(m, p)
	local r = rig(m).j
	p = p or {}
	local function set(n, x, y, z) local mo = r[n]; if mo then mo.Transform = A(R(x or 0), R(y or 0), R(z or 0)) end end
	set("Neck", p.nx, p.ny, p.nz)
	set("Waist", p.wx, p.wy, 0)
	set("LeftShoulder", p.la, 0, -(p.laz or 0)); set("RightShoulder", p.ra, 0, p.raz or 0)
	set("LeftElbow", p.le, 0, 0); set("RightElbow", p.re, 0, 0)
	set("LeftHip", p.ll, 0, 0); set("RightHip", p.rl, 0, 0)
	set("LeftKnee", p.lk, 0, 0); set("RightKnee", p.rk, 0, 0)
end
-- marche / course : t en secondes, k = amplitude (1 marche, 1.8 course)
local function walkP(t, k, p)
	k = k or 1; p = p or {}
	local s = math.sin(t * (k > 1.3 and 11 or 7.5))
	p.la = (p.la or 0) - 35 * k * s; p.ra = (p.ra or 0) + 35 * k * s
	p.ll = 30 * k * s; p.rl = -30 * k * s
	p.lk = -math.max(0, -s) * 40 * k; p.rk = -math.max(0, s) * 40 * k
	p.le = k > 1.3 and 60 or 10; p.re = p.le
	return p
end
local function talkP(t, p) p = p or {}; p.nx = (p.nx or 0) + 5 * math.sin(t * 9); return p end
local P = {
	idle = function(t) return {nx = 2 * math.sin(t * 1.3), la = 3 * math.sin(t * 1.3), ra = -3 * math.sin(t * 1.3)} end,
	wave = function(t) return {ra = 170, raz = 20 + 25 * math.sin(t * 9), re = 10} end,
	point = function() return {ra = 90, re = 0} end,
	cheer = function(t) return {la = 165 + 10 * math.sin(t * 10), ra = 165 - 10 * math.sin(t * 10), laz = 20, raz = 20} end,
	hold = function() return {la = 55, ra = 55, le = 40, re = 40} end,
	armsOut = function() return {laz = 80, raz = 80} end,
	shrug = function() return {laz = 35, raz = 35, le = 70, re = 70, nx = -5} end,
	sit = function() return {ll = 90, rl = 90, lk = -90, rk = -90, la = 20, ra = 20} end,
	scared = function(t) return {la = 140, ra = 140, laz = 30, raz = 30, le = 60, re = 60, nx = 10 + 3 * math.sin(t * 30)} end,
	shiver = function(t) return {la = 40, ra = 40, laz = -15, raz = -15, le = 100, re = 100, wy = 4 * math.sin(t * 40)} end,
	shout = function(t) return {la = 30, ra = 30, laz = 30, raz = 30, le = 80, re = 80, nx = -15 + 3 * math.sin(t * 20)} end,
	sad = function() return {nx = 25, la = 5, ra = 5} end,
	lookUp = function() return {nx = -30} end,
	sing = function(t) return {la = 60 + 30 * math.sin(t * 4), ra = 60 - 30 * math.sin(t * 4), laz = 40, raz = 40, nx = -10, ny = 15 * math.sin(t * 2)} end,
	dance = function(t) return {la = 120 + 40 * math.sin(t * 8), ra = 120 - 40 * math.sin(t * 8), laz = 30, raz = 30, wy = 15 * math.sin(t * 8), ll = 15 * math.sin(t * 8), rl = -15 * math.sin(t * 8)} end,
	pushups = function(t) return {la = 180, ra = 180, le = 0, re = 0} end,
}
-- poser un personnage : x, z, y = niveau du sol, yaw (rad), p = pose
local function place(m, x, y, z, yaw, p)
	local r = rig(m)
	m:PivotTo(C(x, y + r.H, z) * A(0, yaw or 0, 0))
	pose(m, p)
end
local function hide(m) m:PivotTo(HIDE) end
local function headOf(m) return m.Head.Position end
-- gros plan sur la tête : d = distance, side = décalage latéral (rad), dy = hauteur
local function close(m, d, side, dy, look)
	local h = m.Head.CFrame
	local dir = (h.LookVector * Vector3.new(1, 0, 1)).Unit
	local rot = CFrame.fromAxisAngle(Vector3.yAxis, side or 0)
	local p = h.Position + rot:VectorToWorldSpace(dir) * d + V(0, dy or 0.3, 0)
	return CFrame.lookAt(p, h.Position + (look or V(0, -0.15, 0)))
end
local function closeMove(m, d0, d1, side, dy, x) return close(m, lerp(d0, d1, ease(x)), side, dy) end
local function shake(lt, a) return C(math.sin(lt * 47) * a, math.cos(lt * 39) * a, 0) end
local function day()
	Lighting.ClockTime = 14; Lighting.Brightness = 2.5; Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = RGB(140, 140, 150); Lighting.Ambient = RGB(110, 110, 120)
	cc.Saturation = 0.15; cc.Contrast = 0.05; cc.TintColor = Color3.new(1, 1, 1); cc.Brightness = 0
end
local function night()
	Lighting.ClockTime = 0; Lighting.Brightness = 2; Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = RGB(70, 78, 115); Lighting.Ambient = RGB(50, 50, 75)
	cc.Saturation = 0; cc.Contrast = 0.05; cc.TintColor = Color3.new(1, 1, 1); cc.Brightness = 0
end
local function dusk()
	Lighting.ClockTime = 17.8; Lighting.Brightness = 2.2; Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = RGB(150, 120, 110); Lighting.Ambient = RGB(100, 85, 85)
	cc.Saturation = 0.1; cc.Contrast = 0.05; cc.TintColor = RGB(255, 235, 215); cc.Brightness = 0
end
local function text(obj, s) obj.Gui.Text.Text = s end

------------------------------------------------------------------ ÉPISODE
local DUR = {4.388, 4.962, 7.444, 5.589, 5.511, 6.164, 4.074, 4.649, 3.604, 7.131, 6.086}
-- Épisode : 15h12 (client)
local kid, teacher, teacherOld, bro, broOld = get("Kid"), get("Teacher"), get("TeacherOld"), get("Bro"), get("BroOld")
local kids = {}
for i = 1, 5 do kids[i] = get("K" .. i) end
local minH, hourH, cMin, cHour = get("MinuteHand"), get("HourHand"), get("CMin"), get("CHour")
local gum, toolbox, dog = get("Gum"), get("Toolbox"), get("Dog")
local gears, G0 = {}, {}
for i = 1, 3 do gears[i] = get("Gear" .. i) end
local snacks = {}
for i = 1, 5 do snacks[i] = get("Snack" .. i) end
local dogParts = {}
INIT = function()
	for i = 1, 3 do G0[i] = gears[i]:GetPivot() end
	for _, p in ipairs(dog:GetChildren()) do if p:IsA("BasePart") and p.Name ~= "Nose" and p.Name ~= "Eye" then dogParts[p] = p.Color end end
end
local FACE = C(0, 32, 23.3)
local function setClock(minutes) -- minutes depuis minuit
	local ma = (minutes % 60) / 60 * 2 * math.pi
	local ha = (minutes % 720) / 720 * 2 * math.pi
	minH.CFrame = FACE * A(0, 0, ma) * C(0, 1.8, 0)
	hourH.CFrame = FACE * C(0, 0, -0.05) * A(0, 0, ha) * C(0, 1.1, 0)
	local CF = C(310, 9.5, 11.35)
	cMin.CFrame = CF * A(0, 0, ma) * C(0, 0.7, 0)
	cHour.CFrame = CF * C(0, 0, -0.03) * A(0, 0, ha) * C(0, 0.45, 0)
end
local T1512 = 15 * 60 + 12
local function dogGray(k) for p, c in pairs(dogParts) do p.Color = c:Lerp(RGB(170, 170, 170), k) end end
local function gearsSpin(a) for i = 1, 3 do gears[i]:PivotTo(G0[i] * A(0, 0, (i % 2 == 0 and -1 or 1) * a * (i == 2 and 1.4 or 1))) end end
function RESET(t, i)
	day()
	setClock(T1512)
	for _, m in ipairs({kid, teacher, teacherOld, bro, broOld}) do hide(m) end
	for _, m in ipairs(kids) do hide(m) end
	for _, s in ipairs(snacks) do s.CFrame = HIDE end
	toolbox.CFrame = HIDE; dog:PivotTo(HIDE); dogGray(0)
	gum.CFrame = C(-301.5, 12.4, 5)
	if G0[1] then gearsSpin(0) end
end
local function squareKids(t)
	for k, m in ipairs(kids) do
		place(m, -12 + k * 4, 0.3, 4 - (k % 2) * 3, math.pi * 0.05 * k, {ra = 80 + 30 * math.abs(math.sin(t * 3 + k)), re = 60, nx = 5})
		snacks[k].CFrame = m.RightHand.CFrame * C(0, -0.4, -0.3)
	end
end
SCENES = {
	function(lt, t) -- toujours 15h12
		cam.CFrame = shot(V(0, 32, 10), V(0, 32, 23.7), V(0, 32, 15), V(0, 32, 23.7), lt / 4.4)
	end,
	function(lt, t) -- l'horloge bloquée, le temps arrêté
		squareKids(t)
		cam.CFrame = shot(V(0, 6, -24), V(0, 22, 30), V(0, 9, -12), V(0, 28, 30), lt / 5)
	end,
	function(lt, t) -- personne ne vieillit, goûter, l'école ne finit jamais
		if lt < 3.4 then
			squareKids(t)
			local h = headOf(kids[3])
			cam.CFrame = shot(h + V(-2, 0.4, -6), h, h + V(-1.2, 0.2, -4.4), h, lt / 3.4)
		else
			place(teacher, 300, 0.4, 8.5, math.pi, {ra = 120 + 15 * math.sin(t * 6), re = 20})
			for k = 1, 4 do
				local dx = ({-8, 0, 8, -8})[k]; local dz = k < 4 and -6 or 1
				kids[k]:PivotTo(C(300 + dx, 1.6 + 1.0, dz - 2.6) * A(0, math.pi, 0)); pose(kids[k], {ll = 90, rl = 90, lk = -90, rk = -90, la = 40, ra = 40, nx = 10})
			end
			if lt < 5.4 then
				cam.CFrame = shot(V(300, 7, -10), V(300, 6, 11), V(300, 6.5, -6), V(300, 6.5, 11), (lt - 3.4) / 2)
			else
				cam.CFrame = shot(V(309, 9, 7.5), V(310, 9.5, 11.6), V(309.6, 9.4, 9), V(310, 9.5, 11.6), (lt - 5.4) / 2.1)
			end
		end
	end,
	function(lt, t) -- moi c'est Zoé, CE2, j'en ai marre
		kid:PivotTo(C(300, 1.6 + 1.0, 1 - 2.6) * A(0, math.pi, 0)); pose(kid, {ll = 90, rl = 90, lk = -90, rk = -90, la = 70, ra = 70, le = 110, re = 110, nx = 15})
		if lt < 3.2 then
			cam.CFrame = closeMove(kid, 4.5, 3.4, 0.3, 0.3, lt / 3.2)
		else
			cam.CFrame = shot(V(292, 7.5, 7), V(291, 7.5, 11.6), V(291.6, 7.5, 8.5), V(291, 7.5, 11.6), (lt - 3.2) / 2.4)
		end
	end,
	function(lt, t) -- la caisse à outils de papa
		local z = lerp(5, 21, clamp(lt / 4.6, 0, 1))
		place(kid, 0.5, 0.3, z, 0, lt < 4.6 and walkP(t, 1, {ra = 10}) or P.idle(t))
		kid:PivotTo(C(0.5, 0.3 + rig(kid).H, z) * A(0, math.pi, 0)); pose(kid, lt < 4.6 and walkP(t, 1, {ra = 5}) or P.idle(t))
		toolbox.CFrame = kid.RightHand.CFrame * C(0, -0.9, 0)
		local h = headOf(kid)
		cam.CFrame = CFrame.lookAt(h + V(4, 1.5, -6), h + V(0, -0.5, 0))
	end,
	function(lt, t) -- en haut de la tour, un chewing-gum dans les engrenages
		place(kid, -304, 9.9, -1, math.pi * 0.85, P.lookUp())
		toolbox.CFrame = C(-305.5, 10.5, -1.5)
		if lt < 3 then
			cam.CFrame = shot(V(-296, 6, -9), V(-302, 11, 4), V(-297, 9, -7), V(-302, 12, 5), lt / 3)
		else
			cam.CFrame = shot(V(-301, 12.8, 1.2), V(-301.5, 12.4, 5), V(-301.3, 12.6, 2.4), V(-301.5, 12.4, 5), (lt - 3) / 3.1)
		end
	end,
	function(lt, t) -- je l'ai enlevé, tic
		local pull = ease((lt - 0.4) / 0.8)
		place(kid, -302, 9.9, 1.3, math.pi, {ra = lerp(150, 100, pull), re = 20})
		gum.CFrame = lt < 0.4 and C(-301.5, 12.4, 5) or kid.RightHand.CFrame * C(0, -0.6, 0)
		if lt < 2.3 then
			cam.CFrame = shot(V(-298, 12.5, -2), V(-301.5, 12, 4), V(-298.6, 12.4, -1), V(-301.5, 12, 4), lt / 2.3)
		else
			setClock(T1512 + (lt > 2.9 and 1 or 0))
			cam.CFrame = C(0, 32, 16) * CFrame.lookAt(V(), V(0, 0, 1))
			cam.CFrame = CFrame.lookAt(V(0, 32, 17), V(0, 32, 23.7))
		end
	end,
	function(lt, t) -- puis elle s'est mise à tourner, trop vite
		local sp = lt * lt * 600
		setClock(T1512 + 1 + sp)
		cam.CFrame = CFrame.lookAt(V(0, 32, lerp(17, 14, lt / 4.6)), V(0, 32, 23.7)) * shake(lt, 0.02 * lt)
	end,
	function(lt, t) -- toutes les années d'un coup
		setClock(T1512 + 13000 + lt * 6000)
		Lighting.ClockTime = (lt * 24 * 3) % 24
		squareKids(t)
		if math.floor(lt * 6) % 2 == 0 then flash.BackgroundTransparency = 0.75 end
		cam.CFrame = shot(V(-10, 12, -22), V(0, 25, 30), V(10, 14, -18), V(0, 25, 30), lt / 3.6) * shake(lt, 0.15)
	end,
	function(lt, t) -- la maîtresse, le chien, le petit frère
		setClock(T1512 + 33)
		if lt < 2.4 then
			place(teacherOld, -6, 0.3, 6, 0, P.shrug(t))
			cam.CFrame = closeMove(teacherOld, 5.2, 4, 0.2, 0.2, lt / 2.4)
		elseif lt < 4.6 then
			dogGray(1)
			dog:PivotTo(C(0, 0.3, 6) * A(0, R(20), 0))
			local h = dog.Head.Position
			cam.CFrame = shot(h + V(1, 0.6, -5), h, h + V(0.6, 0.4, -4), h, (lt - 2.4) / 2.2)
		else
			place(broOld, 4, 0.3, 6, 0, P.idle(t))
			cam.CFrame = shot(headOf(broOld) + V(0, -1, -9), headOf(broOld) + V(0, -1.2, 0), headOf(broOld) + V(0, -0.6, -5.5), headOf(broOld) + V(0, -0.6, 0), (lt - 4.6) / 2.5)
		end
	end,
	function(lt, t) -- c'est l'heure du goûter ?
		setClock(T1512 + 34)
		place(broOld, 4, 0.3, 6, lt < 2.6 and math.pi or 0, lt < 2.6 and P.lookUp() or talkP(t, P.shrug()))
		place(kid, 1, 0.3, 4.5, yawTo(1, 0.5), lt > 4 and {ra = 150, re = 140, nx = 20} or P.idle(t))
		if lt < 2.6 then
			cam.CFrame = shot(V(5, 3, 0), V(0, 30, 23.7), V(5, 4, 1), V(0, 32, 23.7), lt / 2.6)
		else
			cam.CFrame = closeMove(broOld, 5, 4, 0.2, 0.2, (lt - 2.6) / 3.5)
		end
	end,
}

------------------------------------------------------------------ boucle principale (commune)
local S = {0}
for i, d in ipairs(DUR) do S[i + 1] = S[i] + d end
local TOTAL = S[#S]
if INIT then INIT() end
local START = W:GetAttribute("StartAt") or 0
local T0 = os.clock() + 4.0
RunService.RenderStepped:Connect(function()
	local t = os.clock() - T0
	if t < -1.5 then cover.Visible = true; cover.BackgroundColor3 = Color3.new(0, 0, 0)
	elseif t < 0 then cover.Visible = true; cover.BackgroundColor3 = Color3.fromRGB(255, 0, 255)
	elseif t + START > TOTAL then cover.Visible = true; cover.BackgroundColor3 = Color3.new(0, 0, 0); return
	else cover.Visible = false end
	t = clamp(t + START, 0, TOTAL)
	flash.BackgroundTransparency = 1
	local i = 1
	while i < #DUR and t >= S[i + 1] do i = i + 1 end
	RESET(t, i)
	local ok, err = pcall(SCENES[i], t - S[i], t)
	if not ok then warn("SCENE", i, err) end
end)
print("EPISODE CLIENT OK", TOTAL)
