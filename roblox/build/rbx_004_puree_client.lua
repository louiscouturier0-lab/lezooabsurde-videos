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
local DUR = {8.567, 5.276, 4.806, 6.713, 6.321, 7.522, 7.758, 4.727, 7.679, 6.634, 1.749}
-- Épisode : la purée depuis 1987 (client)
local kid, noe, dir, dirY, driver = get("Kid"), get("Noe"), get("Dir"), get("DirYoung"), get("Driver")
local kids = {}
for i = 1, 6 do kids[i] = get("K" .. i) end
local boss, oldP, spoon, sack, colle = get("Boss"), get("OldPotato"), get("Spoon"), get("BigSack"), get("Colle")
local function sitAt(m, x, seatY, z, yaw, p)
	rig(m)
	m:PivotTo(C(x, seatY + 1.0, z) * A(0, yaw or 0, 0))
	local q = P.sit(); if p then for k, v in pairs(p) do q[k] = v end end
	pose(m, q)
end
local function canteenKids(t)
	local spots = {{-14, -9}, {-6, -9}, {6, -9}, {14, -9}, {-10, 6}, {10, 6}}
	for i, m in ipairs(kids) do
		local s = spots[i]
		local yaw = s[2] < 0 and 0 or math.pi
		sitAt(m, s[1], 1.6, s[2], yaw, {ra = 50 + 25 * math.abs(math.sin(t * 3 + i)), re = 60, nx = 8})
	end
end
local function bossAt(cf, t, slam)
	local hop = slam and math.abs(math.sin(t * 9)) * 1.2 or 0.15 * math.abs(math.sin(t * 2))
	boss:PivotTo(cf * C(0, hop, 0))
end

function RESET(t, i)
	day()
	for _, m in ipairs({kid, noe, dir, dirY, driver}) do hide(m) end
	for _, m in ipairs(kids) do hide(m) end
	boss:PivotTo(HIDE); oldP:PivotTo(HIDE); spoon:PivotTo(HIDE); sack:PivotTo(HIDE); colle.CFrame = HIDE
end
SCENES = {
	function(lt, t) -- la purée depuis 1987, même à Noël
		canteenKids(t)
		sitAt(kid, -2, 1.6, -9, 0, {nx = 20, la = 10, ra = 10})
		if lt < 3.4 then
			cam.CFrame = shot(V(0, 11, -20), V(0, 3, 2), V(0, 8, -15), V(0, 3, 2), lt / 3.4)
		elseif lt < 6.2 then
			cam.CFrame = shot(V(-8, 8, 4), V(-8, 8, 15.6), V(-8, 7.6, 7.5), V(-8, 7.6, 15.6), (lt - 3.4) / 2.8)
		else
			cam.CFrame = shot(V(-13, 5, -2), V(-15, 4, 9), V(-13.5, 4.5, 0.5), V(-15, 4, 9), (lt - 6.2) / 2.4)
		end
	end,
	function(lt, t) -- personne ne sait qui la cuisine, porte fermée
		place(kid, 12.5, 0.4, 9, math.pi, P.idle(t))
		place(noe, 15.5, 0.4, 9, math.pi, P.idle(t + 1))
		cam.CFrame = shot(V(14, 6, -2), V(14, 5, 15.6), V(14, 5.2, 4), V(14, 5, 15.6), lt / 5.2)
	end,
	function(lt, t) -- le panneau
		cam.CFrame = shot(V(14.5, 7.2, 10.5), V(14, 7, 15.4), V(14.2, 7.1, 11.8), V(14, 7, 15.4), lt / 4.8)
	end,
	function(lt, t) -- moi c'est Lila
		place(kid, 12.5, 0.4, 9, yawTo(0.4, -1), lt < 3.5 and talkP(t, {la = 40, ra = 40, le = 90, re = 90, wy = 10}) or P.idle(t))
		place(noe, 15.5, 0.4, 9, yawTo(-0.4, -1), lt > 3.6 and talkP(t, P.point()) or P.idle(t + 1))
		if lt < 3.6 then
			cam.CFrame = closeMove(kid, 5, 3.8, 0.25, 0.4, lt / 3.6)
		else
			cam.CFrame = shot(V(14, 4.5, 1), V(14, 3.6, 9), V(14, 4.2, 2.5), V(14, 3.6, 9), (lt - 3.6) / 3.1)
		end
	end,
	function(lt, t) -- cachés dans un sac de pommes de terre, le livreur les porte
		local x = lerp(186, 199, clamp(lt / 5.5, 0, 1))
		place(driver, x, 0.3, 6, yawTo(1, 0.5), walkP(t, 1, {la = 160, ra = 160, le = 30, re = 30}))
		local h = driver.Head.Position
		sack:PivotTo(C(h.X, h.Y + 0.6, h.Z) * A(0, yawTo(1, 0.5), 0))
		-- les deux têtes qui dépassent du sac
		local sp = sack:GetPivot()
		kid:PivotTo(sp * C(-0.7, 3.8 - rig(kid).H + rig(kid).H - 0.2, 0))
		noe:PivotTo(sp * C(0.7, 3.6, 0))
		pose(kid, {la = 0}); pose(noe, {la = 0})
		if lt < 3 then
			cam.CFrame = shot(V(194, 7, -14), V(190, 4, 6), V(196, 7, -10), V(193, 5, 6), lt / 3)
		else
			local p = sack:GetPivot().Position
			cam.CFrame = CFrame.lookAt(p + V(2.5, 2.5, -6), p + V(0, 2, 0))
		end
	end,
	function(lt, t) -- la montagne de purée, le directeur au sommet
		place(dir, 400, 19.2, 10, 0, {ra = 60 + 25 * math.sin(t * 3), la = 60 + 25 * math.sin(t * 3), le = 30, re = 30, wy = 15 * math.sin(t * 3)})
		local hp = dir.Head.Position
		spoon:PivotTo(C(hp.X + 2.5 * math.cos(t * 3), 17.5, hp.Z - 3 + 1.5 * math.sin(t * 3)) * A(R(20), t * 3, 0))
		place(kid, 397, 0.4, -14, 0, P.lookUp()); place(noe, 403, 0.4, -14, 0, P.lookUp())
		if lt < 3.6 then
			cam.CFrame = shot(V(400, 4, -26), V(400, 8, 10), V(400, 9, -24), V(400, 15, 10), lt / 3.6)
		else
			cam.CFrame = shot(V(406, 24, -4), V(400, 22, 10), V(403, 23, 2), V(400, 22, 10), (lt - 3.6) / 3.9)
		end
	end,
	function(lt, t) -- en 1987, le pari avec une pomme de terre
		if lt < 2.4 then
			place(dir, 400, 19.2, 10, 0, talkP(t, P.shrug()))
			cam.CFrame = closeMove(dir, 5, 4, 0.3, 0.3, lt / 2.4)
		else
			dusk()
			cc.Saturation = -0.7; cc.TintColor = RGB(255, 220, 170)
			local shake = lt > 5.4 and lt < 6.2
			sitAt(dirY, -204.5, 3, 2, -math.pi / 2, shake and {ra = 80, re = 10} or talkP(t))
			oldP:PivotTo(C(-196, 3, 2) * A(0, math.pi / 2, 0) * C(0, shake and 0.3 * math.abs(math.sin(t * 15)) or 0, 0))
			if lt < 5 then
				cam.CFrame = shot(V(-200, 7, -9), V(-200, 4, 3), V(-200, 6, -6), V(-200, 4, 3), (lt - 2.4) / 2.6)
			else
				cam.CFrame = shot(V(-200, 4.8, -2), V(-200, 3.4, 1.5), V(-200, 4.6, -1.2), V(-200, 3.4, 1.5), (lt - 5) / 2.8)
			end
		end
	end,
	function(lt, t) -- depuis c'est elle la directrice, lui il cuisine
		if lt < 2.4 then
			cam.CFrame = shot(V(-404, 9, 4), V(-406, 9, 10.6), V(-405, 9, 7), V(-406, 9, 10.6), lt / 2.4)
		else
			place(dir, 400, 19.2, 10, 0, {ra = 60 + 25 * math.sin(t * 3), la = 60 + 25 * math.sin(t * 3), le = 30, re = 30, nx = 25})
			local hp = dir.Head.Position
			spoon:PivotTo(C(hp.X + 2.5 * math.cos(t * 3), 17.5, hp.Z - 3 + 1.5 * math.sin(t * 3)) * A(R(20), t * 3, 0))
			cam.CFrame = closeMove(dir, 6, 4.5, -0.3, 0.6, (lt - 2.4) / 2.4)
		end
	end,
	function(lt, t) -- le bureau : une énorme pomme de terre avec lunettes et cravate
		local x1 = lerp(-404, -402, clamp(lt / 2.5, 0, 1))
		place(kid, x1, 0.4, -6, 0, lt < 2.5 and walkP(t, 1) or P.idle(t))
		place(noe, x1 + 3, 0.4, -6.5, 0, lt < 2.5 and walkP(t + 0.4, 1) or P.idle(t))
		bossAt(C(-400, 0.4, 7.5), t)
		if lt < 3.6 then
			cam.CFrame = shot(V(-401, 5, -13), V(-401, 3.5, 2), V(-400.5, 5.5, -11), V(-400, 4, 5), lt / 3.6)
		else
			cam.CFrame = shot(V(-400, 6.5, -1.5), V(-400, 6, 7.5), V(-400, 6.2, 0.5), V(-400, 5.8, 7.5), (lt - 3.6) / 4)
		end
	end,
	function(lt, t) -- elle tape sur la table : vous êtes punis
		local slam = lt < 1.6
		bossAt(C(-400, 0.4, 7.5), t, slam)
		place(kid, -402, 0.4, -6, 0, P.scared(t)); place(noe, -399, 0.4, -6.5, 0, P.scared(t + 0.3))
		if lt < 1.6 then
			cam.CFrame = shot(V(-400, 6, -2), V(-400, 4, 6), V(-400, 6, -1.5), V(-400, 4, 6), lt / 1.6) * shake(lt, 0.15)
		elseif lt < 4.2 then
			cam.CFrame = close(kid, 3.6, 0.2, 0.3)
		else
			cam.CFrame = shot(V(-400, 6.5, -1.5), V(-400, 6, 7.5), V(-400, 6.3, -0.2), V(-400, 6, 7.5), (lt - 4.2) / 2.4)
		end
	end,
	function(lt, t) -- dans la purée
		place(kid, 398.5, 0.6, -6, 0, P.sad()); place(noe, 401.5, 0.6, -6, 0, P.sad())
		kid:PivotTo(kid:GetPivot() * C(0, -2.4, 0)); noe:PivotTo(noe:GetPivot() * C(0, -2.4, 0))
		colle.CFrame = C(400, 4.5, -3.5)
		cam.CFrame = shot(V(400, 4.2, -14), V(400, 2.6, -5), V(400, 3.8, -12.5), V(400, 2.6, -5), lt / 1.75)
	end,
}
INIT = function()
	-- petite flaque de purée pour la colle
	local f = Instance.new("Part"); f.Anchored = true; f.CanCollide = false; f.Shape = Enum.PartType.Ball
	f.Size = V(10, 3.6, 6); f.CFrame = C(400, 0.8, -6); f.Color = RGB(246, 226, 160); f.Material = Enum.Material.SmoothPlastic; f.Parent = W
end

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
