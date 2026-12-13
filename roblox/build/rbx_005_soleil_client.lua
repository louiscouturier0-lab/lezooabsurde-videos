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
local DUR = {4.388, 8.411, 2.794, 6.399, 6.086, 7.914, 7.131, 6.634, 5.119, 9.926, 6.321}
-- Épisode : le soleil (client)
local gaston, kid, mayor = get("Gaston"), get("Kid"), get("Mayor")
local crowd = {}
for i = 1, 6 do crowd[i] = get("P" .. i) end
local sun, lever = get("SunRig"), get("Lever")
local hens, flowers = {}, {}
for i = 1, 3 do hens[i] = get("Hen" .. i) end
for i = 1, 8 do flowers[i] = get("Flower" .. i) end
local HEN0, FL0 = {}, {}
local function hillY(z) local u = (z - 110) / 40; return -5 + 25 * math.sqrt(math.max(0, 1 - u * u)) end
local function setDay(k) -- 0 = nuit, 1 = jour
	night()
	if k > 0 then
		Lighting.ClockTime = lerp(4.5, 11, k)
		Lighting.OutdoorAmbient = RGB(70, 78, 115):Lerp(RGB(140, 140, 150), k)
		Lighting.Ambient = RGB(50, 50, 75):Lerp(RGB(110, 110, 120), k)
		Lighting.Brightness = lerp(2, 2.6, k)
		cc.Saturation = 0.15 * k
	end
end
local function sunAt(y) sun:PivotTo(C(0, y, 160)) end
local function crowdAt(t, p)
	for i, m in ipairs(crowd) do place(m, 34 + (i - 1) % 3 * 3.5 + (i > 3 and 1.7 or 0), 0.5, 4 - (i > 3 and 4 or 0), 0, p and p(t + i) or P.idle(t + i)) end
end
INIT = function()
	for i = 1, 3 do HEN0[i] = hens[i]:GetPivot() end
	for i = 1, 8 do FL0[i] = flowers[i]:GetPivot() end
end
function RESET(t, i)
	setDay(0)
	for _, m in ipairs({gaston, kid, mayor}) do hide(m) end
	for _, m in ipairs(crowd) do hide(m) end
	sunAt(-60)
	lever.CFrame = C(298, 4.2, 2.4)
end
SCENES = {
	function(lt, t) -- le soleil se lève si on lui dit bonjour
		cam.CFrame = shot(V(0, 5, -24), V(0, 16, 110), V(0, 8, -2), V(0, 18, 110), lt / 4.4)
	end,
	function(lt, t) -- Gaston, tous les matins sur la colline
		local p = clamp(lt / 5, 0, 1)
		local z = lerp(72, 107, p)
		if p < 1 then place(gaston, 0, hillY(z) + 0.3, z, 0, walkP(t, 0.8, {nx = 10}))
		else place(gaston, 0, hillY(107) + 0.3, 107, math.pi, P.shout(t)) end
		if lt < 5 then
			local h = headOf(gaston)
			cam.CFrame = CFrame.lookAt(h + V(12, 2, -6), h)
		else
			cam.CFrame = closeMove(gaston, 6, 4.2, 0.35, 0.3, (lt - 5) / 3.4)
		end
	end,
	function(lt, t) -- et hop, le soleil se lève
		local k = ease(lt / 2.6)
		setDay(k)
		sunAt(lerp(-10, 34, k))
		place(gaston, 0, hillY(107) + 0.3, 107, math.pi, P.cheer(t))
		cam.CFrame = shot(V(0, 9, 20), V(0, 24, 130), V(0, 10, 30), V(0, 26, 130), lt / 2.8)
	end,
	function(lt, t) -- Gaston enrhumé
		gaston:PivotTo(C(-300, 4.3, 5) * A(0, math.pi, 0))
		local sneeze = lt > 1.0 and lt < 1.6
		pose(gaston, {ll = 90, rl = 90, la = sneeze and 60 or 20, ra = sneeze and 60 or 20, le = 90, re = 90, nx = sneeze and 30 or (lt > 3 and -20 or 0)})
		local h = headOf(gaston)
		cam.CFrame = CFrame.lookAt(h + V(1.5, 0.6, -5.2), h) * (sneeze and shake(lt, 0.08) or CFrame.identity)
	end,
	function(lt, t) -- poules en grève, tournesols perdus
		for i = 1, 3 do hens[i]:PivotTo(HEN0[i] * C(math.sin(t * 2 + i) * 1.2, math.abs(math.sin(t * 6 + i)) * 0.3, 0)) end
		for i = 1, 8 do flowers[i]:PivotTo(FL0[i] * A(R(15 * math.sin(t * 1.5 + i)), R(70 * math.sin(t * 0.9 + i * 1.3)), 0)) end
		if lt < 3 then
			cam.CFrame = shot(V(-72, 4, -26), V(-74, 2.5, -38), V(-73, 3.5, -30), V(-74, 2.5, -38), lt / 3)
		else
			cam.CFrame = shot(V(-77, 9, -40), V(-77, 7.5, -50), V(-77, 8.5, -43), V(-77, 7.5, -50), (lt - 3) / 3.1)
		end
	end,
	function(lt, t) -- le maire cherche un volontaire, Inès lève la main
		place(mayor, 40, 1.5, 14, math.pi, talkP(t, lt < 3 and P.armsOut() or {}))
		crowdAt(t)
		place(kid, 40, 0.5, 6, math.pi, lt > 2.8 and {ra = 175, raz = 10 + 10 * math.sin(t * 8)} or P.idle(t))
		if lt < 2.8 then
			cam.CFrame = shot(V(40, 6, -8), V(40, 5.5, 14), V(40, 5.5, -4), V(40, 6, 14), lt / 2.8)
		elseif lt < 4.8 then
			cam.CFrame = shot(V(46, 6, -6), V(40, 4.5, 6), V(44, 5.5, -3), V(40, 4.5, 6), (lt - 2.8) / 2)
		else
			cam.CFrame = closeMove(kid, 4.5, 3.4, -0.25, 0.3, (lt - 4.8) / 3.1)
		end
	end,
	function(lt, t) -- Inès crie BONJOUR SOLEIL
		place(kid, 0, hillY(107) + 0.3, 107, 0, lt < 3 and {la = 30 + lt * 15, ra = 30 + lt * 15, laz = 20, raz = 20, nx = -10} or P.shout(t))
		if lt < 3 then
			cam.CFrame = closeMove(kid, 6, 4.5, 0.4, 0.4, lt / 3)
		else
			cam.CFrame = closeMove(kid, 4, 3.2, -0.2, 0.3, (lt - 3) / 4) * shake(lt, 0.06)
		end
	end,
	function(lt, t) -- rien, plus fort, quelque chose bouge derrière la colline
		place(kid, 0, hillY(107) + 0.3, 107, 0, P.shout(t))
		if lt < 3 then
			cam.CFrame = closeMove(kid, 3.4, 2.6, 0.1, 0.3, lt / 3) * shake(lt, 0.12)
		else
			sunAt(lerp(-14, -2, ease((lt - 3) / 3.6)))
			cam.CFrame = shot(V(1.5, 26, 96), V(0, 24, 150), V(1, 25, 98), V(0, 26, 150), (lt - 3) / 3.6)
		end
	end,
	function(lt, t) -- une grue et une énorme ampoule jaune
		local k = ease(lt / 4)
		setDay(k)
		sunAt(lerp(-2, 22, k))
		place(kid, 0, hillY(107) + 0.3, 107, 0, P.armsOut())
		cam.CFrame = shot(V(3, 23, 96), V(0, 28, 160), V(5, 22, 94), V(0, 34, 165), lt / 5.1)
	end,
	function(lt, t) -- Gaston dans la cabine : chut
		setDay(1); sunAt(22)
		if lt < 2.6 then
			cam.CFrame = shot(V(10, 44, 152), V(0, 43, 172), V(6, 44, 160), V(0, 43, 172), lt / 2.6)
		else
			place(gaston, 300, 0.4, 0.5, math.pi, lt < 4.8 and P.idle(t) or {ra = 150, re = 120, raz = -25})
			place(kid, 295.5, 0.4, -2.5, -math.pi * 0.75, P.idle(t))
			if lt < 4.8 then
				cam.CFrame = shot(V(300, 5.5, -9), V(299, 4.5, 0.5), V(300, 5.2, -7), V(299, 4.5, 0.5), (lt - 2.6) / 2.2)
			else
				cam.CFrame = closeMove(gaston, 4.5, 3.2, 0.2, 0.2, (lt - 4.8) / 5.1)
			end
		end
	end,
	function(lt, t) -- c'est moi qui allume le soleil, facture 4 milliards
		setDay(1)
		local pull = ease((lt - 0.6) / 0.8)
		lever.CFrame = C(298, 4.2, 2.4) * A(R(-40 * pull), 0, 0)
		place(kid, 298, 0.4, 0.3, math.pi, {ra = 100 - 40 * pull, re = 20})
		place(gaston, 302, 0.4, 0.2, math.pi, P.idle(t))
		if lt < 3.2 then
			cam.CFrame = closeMove(kid, 4.6, 3.6, 0.35, 0.4, lt / 3.2)
		else
			cam.CFrame = shot(V(303, 6.4, 0.2), V(303, 6.4, 4.5), V(303, 6.4, 1.6), V(303, 6.4, 4.5), (lt - 3.2) / 3.1)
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
