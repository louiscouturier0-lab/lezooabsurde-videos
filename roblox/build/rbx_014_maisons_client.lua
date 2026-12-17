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
local DUR = {5.919, 6.746, 6.868, 6.119, 6.241, 7.199, 5.684, 4.796, 4.869, 6.433, 7.688}
-- Épisode : les maisons qui déménagent la nuit (client, cadrage vertical 9:16)
local chloe, papa, baker = get("Chloe"), get("Papa"), get("Baker")
local home, wand, tied, rod, fish = get("Home"), get("Wander"), get("Tied"), get("Rod"), get("Fish")
local cars = {}
for i = 1, 4 do cars[i] = get("Car" .. i) end
local forest = get("Forest")
local gface, tface = {}, {}
for _, p in ipairs(forest:GetChildren()) do if p.Name == "GEye" or p.Name == "GPupil" or p.Name == "GMouth" then gface[#gface + 1] = p end end
for _, p in ipairs(tied:GetChildren()) do if p.Name == "TEye" or p.Name == "TPupil" or p.Name == "TMouth" then tface[#tface + 1] = p end end
local door = home:FindFirstChild("Door")
local PI = math.pi
local HOMEV = C(-2, 0.5, 22)
local HOMEF = C(400, 0.3, 300)
local function setT(list, tr) for _, p in ipairs(list) do p.Transparency = tr end end
local function brightNight()
	night()
	Lighting.OutdoorAmbient = RGB(110, 118, 165); Lighting.Ambient = RGB(90, 92, 125); Lighting.Brightness = 2.6
	cc.Brightness = 0.06
end
function RESET(t, i)
	day()
	for _, m in ipairs({chloe, papa, baker}) do hide(m) end
	home:PivotTo(HIDE); wand:PivotTo(HIDE); tied:PivotTo(HIDE); rod:PivotTo(HIDE); fish:PivotTo(HIDE)
	for _, c in ipairs(cars) do c:PivotTo(HIDE) end
	setT(gface, 1); setT(tface, 1)
	door.Transparency = 0
end
SCENES = {
	function(lt, t) -- les maisons déménagent toutes seules, la nuit
		brightNight()
		local x = lerp(46, 14, lt / 5.9)
		local bob = 0.4 * math.sin(t * 3)
		home:PivotTo(C(x, 0.6 + bob, 0) * A(0, 0, R(2 * math.sin(t * 2))))
		wand:PivotTo(C(x - 30, 0.6 - bob, 0) * A(0, 0, R(-2 * math.sin(t * 2))))
		cam.CFrame = CFrame.lookAt(V(x - 4, 30, -12), V(x - 6, 6, 1))
	end,
	function(lt, t) -- lundi : à côté de la boulangerie, pratique
		home:PivotTo(HOMEV)
		if lt < 2.6 then
			place(chloe, -2, 0.5, 13.2, 0, lt < 1.4 and P.wave(t) or P.idle(t))
			cam.CFrame = closeMove(chloe, 4.4, 3.4, 0.2, 0.3, lt / 2.6)
		else
			place(chloe, -11, 0.5, 12.4, yawTo(-1, 0.3), P.point())
			place(baker, -20, 0.5, 13.2, 0, P.wave(t))
			cam.CFrame = shot(V(-12, 10, -16), V(-12, 9, 15), V(-12, 9.5, -13), V(-12, 9, 15), (lt - 2.6) / 4.1)
		end
	end,
	function(lt, t) -- mardi : au bord de la mer ; papa pêche depuis la fenêtre
		if lt < 2.6 then
			home:PivotTo(C(300, 0.4, 14))
			cam.CFrame = shot(V(300, 9, -30), V(300, 8, 14), V(300, 9, -24), V(300, 8, 14), lt / 2.6)
		else
			local l = lt - 2.6
			place(papa, 340, 0.8, 1.7, 0, {la = 70, ra = 70, nx = -5})
			local up = l > 2.6 and math.min(1, (l - 2.6) / 0.6) or 0
			rod:PivotTo(C(340.2, 4.9, -0.3) * A(0, R(-40), 0) * A(R(12 + 18 * up), 0, 0))
			if l > 2.6 then
				local k = math.min(1, (l - 2.6) / 1.2)
				fish:PivotTo(C(342.3, 1 + 4 * math.sin(k * PI) * 0.8 + 2 * k, -4.5) * A(R(60 * math.sin(t * 12)), R(40), 0))
			end
			cam.CFrame = shot(V(339.4, 5.8, -7.4), V(340.6, 5.4, 0), V(339.6, 5.7, -6.4), V(340.6, 5.4, 0), l / 4.3)
		end
	end,
	function(lt, t) -- mercredi : en haut de la colline ; une heure pour descendre
		home:PivotTo(C(-300, 20, 2))
		if lt < 2.6 then
			cam.CFrame = shot(V(-300, 24, -84), V(-300, 22, 0), V(-300, 25, -76), V(-300, 22, 0), lt / 2.6)
		else
			local k = (lt - 2.6) / 3.5
			local z = lerp(-44, -60, k)
			place(chloe, -300, 20 * (z + 65) / 40, z, 0, walkP(t * 0.6, 0.6, {nx = 15}))
			cam.CFrame = CFrame.lookAt(V(-303.6, 5.4, -83), V(-301.8, 5.6, -64))
		end
	end,
	function(lt, t) -- jeudi : au milieu du rond-point
		home:PivotTo(C(0, 0.6, 300))
		for i, c in ipairs(cars) do
			local a = t * 0.9 + i * PI / 2
			c:PivotTo(C(17 * math.sin(a), 0.2, 300 + 17 * math.cos(a)) * A(0, a + PI / 2, 0))
		end
		if lt < 3.4 then
			cam.CFrame = shot(V(0, 30, 258), V(0, 4, 300), V(0, 26, 264), V(0, 4, 300), lt / 3.4)
		else
			place(papa, -1.1, 0.6, 291.6, 0, P.shrug())
			place(chloe, 1.1, 0.6, 291.4, 0, P.shrug())
			cam.CFrame = CFrame.lookAt(V(0, 4.3, 285.6), V(0, 3.6, 292))
		end
	end,
	function(lt, t) -- papa a une idée : il attache la maison à un arbre
		home:PivotTo(C(0, 0.5, -300)); tied:PivotTo(C(0, 0.5, -300))
		if lt < 2.8 then
			place(papa, 0, 0.5, -308.6, 0, lt < 1.2 and P.idle(t) or {ra = 160, re = 20, nx = -8})
			cam.CFrame = closeMove(papa, 4.4, 3.3, -0.2, 0.3, lt / 2.8)
		else
			place(papa, 9.2, 0.5, -302.6, yawTo(1, 0.3), {la = 120, ra = 120, le = 40, re = 40, wx = -10 * math.abs(math.sin(t * 4))})
			cam.CFrame = shot(V(12.4, 7, -321), V(12.4, 6.5, -300), V(12.4, 7, -318), V(12.4, 6.5, -300), (lt - 2.8) / 4.4)
		end
	end,
	function(lt, t) -- vendredi soir : on dort tranquilles
		brightNight()
		home:PivotTo(C(0, 0.5, -300)); tied:PivotTo(C(0, 0.5, -300))
		if lt < 3 then
			cam.CFrame = shot(V(7, 12, -348), V(7, 8, -300), V(7, 11, -342), V(7, 8, -300), lt / 3)
		else
			cam.CFrame = CFrame.lookAt(V(16.4, 7.6, -306.5), V(16.6, 7.4, -300))
		end
	end,
	function(lt, t) -- samedi matin, papa ouvre la porte, tout fier
		home:PivotTo(HOMEF); tied:PivotTo(HOMEF)
		door.Transparency = 1
		place(papa, 400, 0.3, 292.3, 0, lt < 1.2 and P.idle(t) or P.cheer(t))
		cam.CFrame = closeMove(papa, 4.6, 3.6, 0, 0.4, lt / 4.8)
	end,
	function(lt, t) -- au milieu d'une forêt immense
		home:PivotTo(HOMEF); tied:PivotTo(HOMEF)
		door.Transparency = 1
		place(papa, 399, 0.3, 291.6, 0, P.scared(t))
		place(chloe, 401.2, 0.3, 291.4, 0, P.scared(t + 1))
		cam.CFrame = shot(V(400, 4.6, 285.4), V(400, 4.2, 292), V(400, 24, 248), V(400, 32, 300), lt / 3.6)
	end,
	function(lt, t) -- l'arbre était rentré chez lui, avec la maison
		home:PivotTo(HOMEF); tied:PivotTo(HOMEF)
		setT(tface, 0)
		if lt < 3.4 then
			cam.CFrame = shot(V(414.5, 7, 272), V(414.5, 7, 300), V(414.5, 7, 276), V(414.5, 7, 300), lt / 3.4)
		else
			cam.CFrame = shot(V(418.4, 5.4, 293), V(418.4, 4.9, 298.8), V(418.4, 5.2, 294.2), V(418.4, 4.9, 298.8), (lt - 3.4) / 3)
		end
	end,
	function(lt, t) -- on habite chez ses parents, et ils sont très grands
		home:PivotTo(HOMEF); tied:PivotTo(HOMEF)
		setT(tface, 0); setT(gface, 0)
		door.Transparency = 1
		if lt < 2.2 then
			place(papa, 399, 0.3, 291.6, 0, P.lookUp())
			place(chloe, 401.2, 0.3, 291.4, 0, {nx = -30, ra = 150, re = 20})
			cam.CFrame = CFrame.lookAt(V(400, 4.4, 285.4), V(400, 4.4, 292))
		else
			local blink = lt > 5.0 and lt < 5.25
			for _, p in ipairs(gface) do if p.Name == "GPupil" then p.Transparency = blink and 1 or 0 end end
			cam.CFrame = shot(V(384, 8, 299), V(368, 30, 302), V(381, 12, 299.5), V(367, 32, 302), (lt - 2.2) / 2.4)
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
