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
local DUR = {8.489, 6.086, 6.321, 5.119, 7.287, 6.556, 7.209, 4.649, 3.526, 7.758, 6.164}
-- Épisode : chaque mot coûte un euro (client)
local jade, mamie, baker, client, ref, postman = get("Jade"), get("Mamie"), get("Baker"), get("Client"), get("Ref"), get("Postman")
local ctrl1, ctrl2, mayor = get("Ctrl1"), get("Ctrl2"), get("Mayor")
local xs = {}
for i = 1, 6 do xs[i] = get("X" .. i) end
local singSign, bill, counter, cat = get("SingSign"), get("Bill"), get("Counter"), get("Cat")
local ALL = {jade, mamie, baker, client, ref, postman, ctrl1, ctrl2, mayor}
function RESET(t, i)
	day()
	for _, m in ipairs(ALL) do hide(m) end
	for _, m in ipairs(xs) do hide(m) end
	singSign.CFrame = HIDE; bill.CFrame = HIDE; counter.CFrame = HIDE
	cat:PivotTo(HIDE)
	text(singSign, "CHANTER :\nGRATUIT")
end
-- foule muette sur la place : chacun son geste
local GEST = {
	function(t) return P.wave(t) end,
	function(t) return P.shrug() end,
	function(t) return P.dance(t) end,
	function(t) return {la = 90, ra = 90, le = 100, re = 100, nx = -10 + 10 * math.sin(t * 6)} end,
	function(t) return P.point() end,
	function(t) return P.dance(t + 1) end,
}
local function crowd(t, fn)
	for k, m in ipairs(xs) do
		local x = -7.5 + (k - 1) * 3
		local z = 4 + (k % 2) * 2.5
		place(m, x, 0.3, z, math.pi + R((k - 3.5) * 6), fn and fn(t, k) or GEST[k](t))
	end
end
local function counterOn(m, val)
	counter.CFrame = m.RightHand.CFrame * C(0, -0.4, -0.9) * A(R(-20), math.pi, 0)
	text(counter, val .. " €")
end
SCENES = {
	function(lt, t) -- chaque mot coûte un euro : le tableau
		if lt < 2.6 then
			cam.CFrame = shot(V(0, 16, 6), V(0, 15.2, 22), V(0, 15, 10), V(0, 15.2, 22), lt / 2.6)
		else
			cam.CFrame = shot(V(-2, 11, 10), V(-1, 10.5, 22), V(1.5, 9, 12), V(1, 8.5, 22), (lt - 2.6) / 5.3)
		end
	end,
	function(lt, t) -- personne ne parle : signes, grimaces, danse
		crowd(t)
		if lt < 2.8 then
			cam.CFrame = shot(V(-4, 4, -9), V(-3, 3.5, 5), V(-1, 4.2, -7), V(-1, 3.5, 5), lt / 2.8)
		else
			cam.CFrame = shot(V(1, 4, -7), V(2, 3.5, 5), V(4, 4.2, -9), V(3, 3.5, 5), (lt - 2.8) / 2.7)
		end
	end,
	function(lt, t) -- boulangerie : on montre la baguette ; foot : sourcils
		if lt < 3.2 then
			place(baker, 150, 0.4, 5.6, 0, P.shrug())
			place(client, 151.2, 0.4, 0.4, math.pi, {ra = 100 + 5 * math.sin(t * 8), re = 0})
			cam.CFrame = shot(V(146, 6, -6), V(150, 4.5, 3), V(147.5, 5.5, -3.5), V(150, 4.5, 3), lt / 3.2)
		else
			place(ref, -150, 0.3, 4, 0, {nx = -8 + 6 * math.sin(t * 14), la = 10, ra = 10})
			local h = headOf(ref)
			cam.CFrame = CFrame.lookAt(h + V(0, 0.25, -lerp(4, 2.6, ease((lt - 3.2) / 2.5))), h + V(0, 0.2, 0)) * shake(lt, 0.01)
		end
	end,
	function(lt, t) -- moi c'est Jade ; mamie ne s'est jamais tue
		place(jade, 298, 0.4, 2, 0, P.idle(t))
		place(mamie, 300.3, 0.4, 3, 0, talkP(t, P.shrug()))
		if lt < 2.2 then
			cam.CFrame = closeMove(jade, 4.2, 3.2, 0.25, 0.2, lt / 2.2)
		else
			cam.CFrame = closeMove(mamie, 4.5, 3.4, -0.2, 0.3, (lt - 2.2) / 2.3)
		end
	end,
	function(lt, t) -- au facteur, au chat, au frigo... facture
		if lt < 1.6 then
			place(postman, 288.5, 0.4, 5.5, yawTo(2, -1), P.idle(t))
			place(mamie, 290.5, 0.4, 4.5, yawTo(-2, 1), talkP(t, P.shrug()))
			cam.CFrame = CFrame.lookAt(V(289.5, 5, -3.5), V(289.5, 4.5, 5))
		elseif lt < 3 then
			cat:PivotTo(C(300, 0.45, 1) * A(0, R(20), 0))
			place(mamie, 302, 0.4, 3.5, yawTo(-2, -2.5), talkP(t, {ra = 40, la = 40, nx = 20}))
			cam.CFrame = CFrame.lookAt(V(300.4, 3.8, -4.5), V(301, 2.4, 2.2))
		elseif lt < 4.3 then
			place(mamie, 307.8, 0.4, 3.2, yawTo(1.2, 1), talkP(t, P.shrug()))
			cam.CFrame = CFrame.lookAt(V(306, 5.6, -4), V(308.5, 5, 5))
		else
			bill.CFrame = C(300, 6, 6) * A(0, math.pi, 0)
			cam.CFrame = shot(V(300, 6, -2), V(300, 6, 6), V(300, 6, 1.2), V(300, 6, 6), (lt - 4.3) / 2.4) * shake(lt, 0.03)
		end
	end,
	function(lt, t) -- deux contrôleurs, un compteur : cling cling
		local z = lerp(-6, 0, clamp(lt / 2.5, 0, 1))
		place(ctrl1, 298.8, 0.4, z, math.pi, lt < 2.5 and walkP(t, 1, {ra = 60, re = 40}) or {ra = 60, re = 40})
		place(ctrl2, 301.2, 0.4, z - 0.5, math.pi, lt < 2.5 and walkP(t, 1) or P.idle(t))
		counterOn(ctrl1, tostring(math.floor(lt * 3)))
		if lt < 3 then
			cam.CFrame = shot(V(300, 5, 8), V(300, 4.5, -4), V(300, 5, 7), V(300, 4.5, -2), lt / 3)
		else
			local c = counter.Position
			cam.CFrame = shot(c + V(0.6, 0.6, -3.2), c, c + V(0.3, 0.3, -2.2), c, (lt - 3) / 3)
		end
	end,
	function(lt, t) -- bonjour, cling ; asseyez-vous ; un petit café
		place(ctrl1, 298.8, 0.4, 0, math.pi, {ra = 60, re = 40})
		place(ctrl2, 301.2, 0.4, -0.5, math.pi, P.idle(t))
		place(mamie, 300, 0.4, 3.4, 0, talkP(t, lt < 2 and P.wave(t) or P.shrug()))
		local n = lt < 1.6 and 1 or (lt < 3.8 and 3 or 6)
		counterOn(ctrl1, tostring(n))
		if lt < 2 then
			cam.CFrame = closeMove(mamie, 5, 4, 0.35, 0.3, lt / 2)
		elseif lt < 3.8 then
			local c = counter.Position
			cam.CFrame = CFrame.lookAt(c + V(-0.5, 0.4, 2.4), c) * shake(lt, 0.02)
		else
			cam.CFrame = shot(V(305, 6, 7), V(300, 4, 1), V(304, 5.5, 6), V(300, 4, 1.5), (lt - 3.8) / 2.8)
		end
	end,
	function(lt, t) -- une idée géniale : elle chante
		place(mamie, 300, 0.4, 3.4, 0, lt < 1.6 and {ra = 150, re = 120, nx = -10} or P.sing(t))
		if lt > 1.5 and lt < 1.8 then flash.BackgroundTransparency = 0.6 end
		cam.CFrame = closeMove(mamie, 5, 3.2, 0, 0.4, lt / 4)
	end,
	function(lt, t) -- chanter, c'est gratuit
		singSign.CFrame = C(0, 6, 14) * A(0, math.pi, 0)
		cam.CFrame = shot(V(0, 6, 4), V(0, 6, 14), V(0, 6, 7), V(0, 6, 14), lt / 2.9)
	end,
	function(lt, t) -- toute la ville chante : comédie musicale
		if lt < 2.6 then
			place(mamie, 300, 0.4, 3.4, 0, P.sing(t))
			place(ctrl1, 298.6, 0.4, 0.6, yawTo(1.4, 2.8), P.sing(t + 0.5))
			place(ctrl2, 301.4, 0.4, 0.4, yawTo(-1.4, 3), P.sing(t + 1))
			counterOn(ctrl1, "0")
			cam.CFrame = shot(V(300, 5, -6), V(300, 4.5, 2), V(300, 5.5, -9), V(300, 4.5, 2), lt / 2.6)
		else
			crowd(t, function(tt, k) return k % 2 == 0 and P.sing(tt + k) or P.dance(tt + k) end)
			place(mamie, 0, 0.3, 8.5, math.pi, P.sing(t))
			cam.CFrame = shot(V(0, 5, -7), V(0, 4, 6), V(0, 9, -15), V(0, 4, 6), (lt - 2.6) / 4.6)
		end
	end,
	function(lt, t) -- le maire rend les chansons payantes ; mamie siffle
		singSign.CFrame = C(0, 6, 14) * A(0, math.pi, 0)
		text(singSign, "CHANSONS :\n2 € LA NOTE")
		if lt < 2.8 then
			place(mayor, 0, 0.3, 10, 0, P.point())
			cam.CFrame = shot(V(-1, 6, 2), V(0, 5.5, 13), V(-0.5, 5.6, 4), V(0, 5.5, 13), lt / 2.8)
		else
			place(mamie, 0, 0.3, 8, 0, {nx = -15, ra = 30, la = 30, laz = 10, raz = 10, ny = 10 * math.sin(t * 3)})
			cam.CFrame = closeMove(mamie, 4.2, 3, 0.25, 0.3, (lt - 2.8) / 2.8)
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
