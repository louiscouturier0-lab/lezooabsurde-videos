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
local DUR = {5.354, 6.164, 6.556, 4.153, 6.007, 5.511, 3.918, 6.164, 6.321, 7.444, 6.321}
-- Épisode : Josette TV (client)
local emma, josette, paul, viewer = get("Emma"), get("Josette"), get("Paul"), get("Viewer")
local screen, binoc, camm, phone, bag, lastS = get("Screen"), get("Binoc"), get("Camera"), get("Phone"), get("Baguette"), get("LastScreen")
local SCR = C(300, 5.6, 8.15)
function RESET(t, i)
	day()
	for _, m in ipairs({emma, josette, paul, viewer}) do hide(m) end
	binoc:PivotTo(HIDE); camm:PivotTo(HIDE); phone.CFrame = HIDE; bag.CFrame = HIDE
	screen.CFrame = SCR
	text(screen, "JOSETTE TV")
	text(lastS, "EN DIRECT\nchambre ?")
end
local function tvShot(lt, d, z0, z1) cam.CFrame = shot(V(300, 5.6, z0 or -1), V(300, 5.6, 8.2), V(300, 5.6, z1 or 2), V(300, 5.6, 8.2), lt / d) end
local function josetteWindow(t, p)
	place(josette, 150, 4.6, 1.2, 0, p)
	binoc:PivotTo(josette.Head.CFrame * C(0, 0.1, -0.85))
end
local function bedroom(t, lt)
	night()
	place(viewer, -300, 2.0, 2.5, 0, {})
	viewer:PivotTo(C(-300, 3.4, 3.2) * A(R(75), 0, 0)); pose(viewer, {la = 150, ra = 150, le = 60, re = 60, nx = 10})
	phone.CFrame = CFrame.lookAt(viewer.Head.Position + V(0, 1.6, -0.4), viewer.Head.Position)
end
SCENES = {
	function(lt, t) -- une seule chaîne : Josette
		place(emma, 300, 0.4, -2.5, math.pi, {})
		emma:PivotTo(C(300, 1.6 + 1.0, -4) * A(0, math.pi, 0)); pose(emma, P.sit())
		if lt < 2.4 then
			cam.CFrame = shot(V(300, 6, -9), V(300, 5, 8), V(300, 6, -7), V(300, 5.2, 8), lt / 2.4)
		else tvShot(lt - 2.4, 2.4) end
	end,
	function(lt, t) -- fenêtre, jumelles, caméra, jour et nuit
		josetteWindow(t, {la = 120, ra = 120, le = 90, re = 90})
		camm:PivotTo(C(150.8, 6.9, -0.9))
		if lt > 3 then night() end
		if lt < 3 then
			cam.CFrame = shot(V(150, 6, -14), V(150, 8.5, 0), V(150, 7.5, -9), V(150, 8.5, 0), lt / 3)
		else
			cam.CFrame = shot(V(148.6, 8.7, -5), V(150, 8.5, 0), V(149.2, 8.6, -3.6), V(150, 8.5, 0), (lt - 3) / 2.6)
		end
	end,
	function(lt, t) -- journal de 20 h : M. Paul, la baguette trop cuite
		text(screen, "JOURNAL DE 20H\n\nM. Paul a acheté\nune baguette\n(trop cuite)")
		if lt < 3 then
			tvShot(lt, 3, -1, 3)
		else
			place(paul, 0, 0.5, -50, 0, {ra = 50, re = 70, nx = 5})
			bag.CFrame = paul.RightHand.CFrame * C(0, -0.4, -0.4) * A(R(70), 0, 0)
			cam.CFrame = shot(V(-4, 5, -58), V(0, 3.5, -50), V(-2.5, 4.5, -55), V(0, 3.8, -50), (lt - 3) / 3)
		end
	end,
	function(lt, t) -- la météo : il fait gris chez les Martin
		text(screen, "MÉTÉO\n\nIl fait gris\nchez les Martin")
		if lt < 1.6 then tvShot(lt, 1.6, 0, 2)
		else cam.CFrame = shot(V(4, 6, -46), V(6, 14, -20), V(4, 5, -42), V(6, 16, -20), (lt - 1.6) / 2) end
	end,
	function(lt, t) -- moi c'est Emma ; le programme, c'était moi
		emma:PivotTo(C(300, 1.6 + 1.0, -4) * A(0, math.pi, 0)); pose(emma, P.sit())
		if lt < 2.4 then
			cam.CFrame = closeMove(emma, 4.2, 3.2, 0.2, 0.3, lt / 2.4)
		else
			emma:PivotTo(C(300, 1.6 + 1.0, -4) * A(0, math.pi, 0)); pose(emma, P.sit())
			text(screen, "EN DIRECT\n\nEMMA")
			cam.CFrame = shot(V(298, 6.5, -8), V(300, 5.6, 8), V(299, 6, -6), V(300, 5.6, 8), (lt - 2.4) / 3)
		end
	end,
	function(lt, t) -- les dents, la chaussette, moi qui regarde la télé
		emma:PivotTo(C(300, 1.6 + 1.0, -4) * A(0, math.pi, 0)); pose(emma, P.sit())
		local s = lt < 1.7 and "EN DIRECT\nEmma se brosse\nles dents" or (lt < 3.3 and "EN DIRECT\nEmma cherche\nsa chaussette" or "EN DIRECT\nEmma regarde\nla télé")
		text(screen, s)
		if lt < 3.3 then tvShot(lt, 3.3, 0, 2.5)
		else cam.CFrame = shot(V(300, 5.5, -10), V(300, 5, 8), V(300, 6, -12), V(300, 5, 8), (lt - 3.3) / 1.6) end
	end,
	function(lt, t) -- je vais sonner chez Josette
		dusk()
		local z = lerp(-12, -2, clamp(lt / 2.2, 0, 1))
		emma:PivotTo(C(147.3, 0.3 + rig(emma).H, z) * A(0, math.pi, 0)); pose(emma, lt < 2.2 and walkP(t, 1) or {ra = 90, re = 10})
		cam.CFrame = CFrame.lookAt(V(151, 4.5, -14), V(146.5, 3.5, -1))
	end,
	function(lt, t) -- elle m'a ouvert : des centaines d'écrans
		place(josette, -150, 0.4, 1, 0, P.armsOut())
		place(emma, -150, 0.4, -4, math.pi, P.lookUp())
		emma:PivotTo(C(-150, 0.4 + rig(emma).H, -4) * A(0, math.pi, 0)); pose(emma, P.lookUp())
		josette:PivotTo(C(-147, 0.4 + rig(josette).H, 1)); pose(josette, P.armsOut())
		cam.CFrame = shot(V(-150, 4, -10), V(-150, 6, 8), V(-150, 7, -12), V(-150, 7, 8), lt / 5.6)
	end,
	function(lt, t) -- le dernier écran : une chambre inconnue
		if lt < 2.4 then
			cam.CFrame = shot(V(-139, 3.5, 3), V(-137.4, 2.4, 8.6), V(-137.4, 2.4, 6.4), V(-137.4, 2.4, 8.6), lt / 2.4)
			if lt > 2.1 then flash.BackgroundTransparency = 0.3 end
		else
			bedroom(t, lt)
			cam.CFrame = shot(V(-303, 8, -2), V(-300, 3.5, 3), V(-301.5, 6.5, 0), V(-300, 3.5, 3.5), (lt - 2.4) / 3.3)
		end
	end,
	function(lt, t) -- celui-là, c'est mon préféré
		if lt < 3.4 then
			josette:PivotTo(C(-147, 0.4 + rig(josette).H, 1)); pose(josette, talkP(t, {ra = 40, la = 40}))
			cam.CFrame = closeMove(josette, 4.4, 3.2, -0.25, 0.3, lt / 3.4)
		else
			bedroom(t, lt)
			local h = viewer.Head.Position
			cam.CFrame = CFrame.lookAt(h + V(1.6, 2.6, -1.2), h)
		end
	end,
	function(lt, t) -- abonne-toi : Josette ne filme jamais ses abonnés
		josette:PivotTo(C(-147, 0.4 + rig(josette).H, 1)); pose(josette, P.wave(t))
		text(lastS, "ABONNE-\nTOI")
		if lt < 2.6 then
			cam.CFrame = shot(V(-137.4, 2.5, 6.4), V(-137.4, 2.4, 8.6), V(-137.4, 2.5, 7), V(-137.4, 2.4, 8.6), lt / 2.6)
		else
			cam.CFrame = closeMove(josette, 4, 3.4, 0.2, 0.3, (lt - 2.6) / 3.1)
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
