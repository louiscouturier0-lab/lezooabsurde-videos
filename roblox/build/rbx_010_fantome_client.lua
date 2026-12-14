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
local DUR = {6.242, 7.026, 5.041, 5.668, 7.522, 4.727, 6.791, 5.929, 7.444, 5.433, 3.761}
-- Épisode : le fantôme qui a peur des humains (client)
local louna, teacher = get("Louna"), get("Teacher")
local ks = {}
for i = 1, 3 do ks[i] = get("K" .. i) end
local ghost, door, torch, snack, book, copy, glow = get("Ghost"), get("Door13"), get("Torch"), get("Snack"), get("Book"), get("Copy"), get("WinGlow")
local DOORC = C(0, 4.0, -23.3)
function RESET(t, i)
	if i >= 10 then day() else night(); Lighting.OutdoorAmbient = RGB(55, 60, 95) end
	for _, m in ipairs({louna, teacher}) do hide(m) end
	for _, m in ipairs(ks) do hide(m) end
	ghost:PivotTo(HIDE); torch.CFrame = HIDE; snack.CFrame = HIDE; book.CFrame = HIDE; copy.CFrame = HIDE
	door.CFrame = DOORC
	glow.Transparency = 0
end
local function openDoor(k) door.CFrame = C(-2, 4.0, -23.3) * A(0, R(-100 * k), 0) * C(2, 0, 0) end
local function torchOn(m) torch.CFrame = m.RightHand.CFrame * C(0, -0.3, -0.6) * A(R(-90), 0, 0) * A(R(90), 0, 0) end
local function torchFwd(m) torch.CFrame = CFrame.lookAt(m.RightHand.Position + m.UpperTorso.CFrame.LookVector * 0.6, m.RightHand.Position + m.UpperTorso.CFrame.LookVector * 5) end
local function ghostAt(x, y, z, yaw, t, shiver)
	local bob = math.sin(t * 2.2) * 0.25
	local sh = shiver and C(math.sin(t * 50) * 0.08, 0, 0) or CFrame.new()
	ghost:PivotTo(C(x, y + bob, z) * A(0, yaw or 0, 0) * sh)
end
SCENES = {
	function(lt, t) -- la maison n°13, personne n'y entre
		cam.CFrame = shot(V(0, 7, -52), V(0, 9, -16), V(0, 8, -36), V(0, 10, -16), lt / 5.6)
	end,
	function(lt, t) -- chaînes, portes qui grincent, hou hou
		glow.Transparency = (math.floor(lt * 4) % 2 == 0) and 0 or 0.7
		if lt < 3.2 then
			door.CFrame = C(-2, 4.0, -23.3) * A(0, R(-25 * (0.5 + 0.5 * math.sin(lt * 2))), 0) * C(2, 0, 0)
			cam.CFrame = shot(V(1.5, 4.5, -31), V(0, 4, -23), V(0.8, 4.3, -29), V(0, 4, -23), lt / 3.2)
		else
			cam.CFrame = shot(V(-5, 11.5, -32), V(-5, 11.5, -23), V(-5, 11.5, -29), V(-5, 11.5, -23), (lt - 3.2) / 3.2) * shake(lt, 0.03)
		end
	end,
	function(lt, t) -- moi c'est Louna
		place(louna, 0, 0.5, -31, math.pi, {ra = 60, re = 40})
		torchFwd(louna)
		louna:PivotTo(C(0, 0.5 + rig(louna).H, -31) * A(0, 0, 0)); pose(louna, {ra = 60, re = 40, nx = -5})
		torchFwd(louna)
		cam.CFrame = closeMove(louna, 4.5, 3.2, 0.3, 0.25, lt / 4.4)
	end,
	function(lt, t) -- courage, lampe, goûter : j'entre
		local z = lerp(-34, -24.5, clamp(lt / 3.6, 0, 1))
		louna:PivotTo(C(0, 0.5 + rig(louna).H, z) * A(0, math.pi, 0)); pose(louna, lt < 3.6 and walkP(t, 0.8, {ra = 60}) or {ra = 60, re = 30})
		torchFwd(louna)
		snack.CFrame = louna.LeftHand.CFrame * C(0, -0.4, 0)
		openDoor(clamp((lt - 3.2) / 1.2, 0, 1))
		cam.CFrame = CFrame.lookAt(V(4, 5, lerp(-40, -33, lt / 5.1)), V(0, 3.5, -23))
	end,
	function(lt, t) -- un drap blanc au-dessus du canapé... il se retourne
		local turn = ease((lt - 3.6) / 1.2)
		ghostAt(300, 6, 5.5, lerp(math.pi, 0, turn), t)
		if lt < 3.6 then
			place(louna, 299, 0.4, -4, math.pi, {ra = 70, re = 10, nx = -10})
			torchFwd(louna)
			cam.CFrame = shot(V(296, 4.5, -8), V(300, 5.5, 5), V(297.5, 5, -5), V(300, 6, 5), lt / 3.6)
		else
			local h = ghost.Body.Position
			cam.CFrame = shot(h + V(0, 0.3, -7), h, h + V(0, 0.2, -5), h, (lt - 3.6) / 3.3)
		end
	end,
	function(lt, t) -- on a hurlé tous les deux
		ghostAt(300, 6, 5.5, 0, t, true)
		place(louna, 299, 0.4, -1, math.pi, P.scared(t))
		if lt < 1.8 then
			cam.CFrame = CFrame.lookAt(V(300, 5, -2), ghost.Body.Position) * shake(lt, 0.08)
		else
			local h = headOf(louna)
			cam.CFrame = CFrame.lookAt(h + V(0.5, 0.2, 3.5), h) * shake(lt, 0.06)
		end
	end,
	function(lt, t) -- caché derrière les rideaux : ne me fais pas de mal
		local k = clamp(lt / 1.5, 0, 1)
		ghostAt(lerp(300, 311.6, ease(k)), lerp(6, 5, k), lerp(5.5, 8.2, k), 0, t, true)
		if lt < 1.5 then
			cam.CFrame = CFrame.lookAt(V(304, 5.5, -6), V(306, 5.5, 6))
		else
			ghost:PivotTo(C(311.6, 5, 7.6) * C(math.sin(t * 50) * 0.08, 0, 0))
			cam.CFrame = shot(V(311.6, 5.5, 0), V(311.6, 5.2, 8), V(311.6, 5.3, 2.5), V(311.6, 5.2, 8), (lt - 1.5) / 4.7)
		end
	end,
	function(lt, t) -- un fantôme qui a peur ; les chaînes, c'est pour fermer sa porte
		if lt < 2.4 then
			ghostAt(311.6, 5, 6.2, yawTo(-1, -1), t)
			place(louna, 309, 0.4, 2.5, yawTo(2, 3), {ra = 70, re = 10})
			torchFwd(louna)
			cam.CFrame = CFrame.lookAt(V(306, 5.5, -3), V(310.5, 4.8, 5))
		else
			ghostAt(289.5, 5.2, 0, -math.pi / 2, t)
			cam.CFrame = shot(V(292, 5, -4), V(287.5, 4.2, 2), V(291, 4.8, -2.5), V(287.5, 4.2, 2), (lt - 2.4) / 2.9)
		end
	end,
	function(lt, t) -- amis : les devoirs, très fort en histoire, il l'a vécue
		place(louna, 299, 0.4, -1.8, 0, {la = 60, ra = 60, le = 40, re = 40, nx = 15})
		louna:PivotTo(C(299, 0.4 + rig(louna).H, -1.8) * A(0, math.pi, 0)); pose(louna, {la = 60, ra = 60, le = 40, re = 40, nx = 15})
		ghostAt(301.5, 5.4, 3.2, R(15), t)
		book.CFrame = C(300, 3.6, 1) * A(R(-70), 0, 0) * A(0, 0, 0)
		book.CFrame = C(300, 4.2, 0.4) * A(R(25), math.pi, 0)
		if lt < 3.6 then
			cam.CFrame = shot(V(296, 6.5, 7), V(300.5, 4, 0.5), V(297.5, 6, 6), V(300.5, 4, 0.5), lt / 3.6)
		else
			cam.CFrame = CFrame.lookAt(V(299.4, 5.4, 3.6), V(300, 4.2, 0.4))
			cam.CFrame = shot(V(303, 6.5, 6), V(300, 4.2, 0.4), V(301.8, 5.8, 4), V(300, 4.4, 0.4), (lt - 3.6) / 3.2)
		end
	end,
	function(lt, t) -- la maîtresse : vingt sur vingt
		for k, m in ipairs(ks) do place(m, -306 + k * 4, 0.4, -4, 0, P.idle(t + k)) end
		place(louna, -296, 0.4, -4, 0, P.cheer(t))
		place(teacher, -300, 0.4, 2, math.pi, {ra = 90, re = 10})
		teacher:PivotTo(C(-300, 0.4 + rig(teacher).H, 0)); pose(teacher, {ra = 90, re = 10})
		copy.CFrame = teacher.RightHand.CFrame * C(0, -0.4, -1.2) * A(0, 0, 0)
		copy.CFrame = C(teacher.RightHand.Position + V(0, 0.3, -0.6))
		cam.CFrame = shot(V(-300, 5.5, -8), V(-300, 4.8, 0), V(-300, 5, -5), V(-300, 4.8, -0.6), lt / 4.8)
	end,
	function(lt, t) -- elle veut rencontrer mon prof particulier
		teacher:PivotTo(C(-300, 0.4 + rig(teacher).H, 0)); pose(teacher, talkP(t, P.shrug()))
		cam.CFrame = closeMove(teacher, 4.2, 3.2, 0.2, 0.3, lt / 3.2)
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
