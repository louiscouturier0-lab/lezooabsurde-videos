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
local DUR = {5.746, 6.948, 5.511, 6.869, 6.242, 6.399, 3.526, 6.869, 4.727, 6.791, 6.242}
-- Épisode : Noël sans neige (client)
local kid, santa, mamie, mayor = get("Kid"), get("Santa"), get("Mamie"), get("Mayor")
local vac, sleigh, dog = get("Vacuum"), get("Sleigh"), get("Dog")
local snowSky, clock = get("SnowSky"), get("Clock")
local consoleBox, dollBox = get("ConsoleBox"), get("DollBox")
local rHat, rBrim = get("RoseHat"), get("RoseHatBrim")
local gifts, G0 = {}, {}
for i = 1, 8 do gifts[i] = get("Gift" .. i) end
local covers = {}
local V0, S0
INIT = function()
	for _, d in ipairs(F:GetDescendants()) do if d:IsA("BasePart") and d.Name == "SnowCover" then table.insert(covers, d) end end
	for i = 1, 8 do G0[i] = gifts[i]:GetPivot() end
	V0 = vac:GetPivot(); S0 = sleigh:GetPivot()
end
local function snow(on, rate)
	snowSky.Snow.Enabled = on; snowSky.Snow.Rate = rate or 500
	for _, c in ipairs(covers) do c.Transparency = on and 0 or 1 end
end
local coverK = 1
local function cover(k) if k ~= coverK then for _, c in ipairs(covers) do c.Transparency = 1 - k end; coverK = k end end
-- cheminées des maisons de la rue (même calcul que street())
local CH = {}
for x = -88, 80, 24 do table.insert(CH, V(x + 4.8, 20.5, 24.8)); table.insert(CH, V(x + 12 - 4.8, 20.5, -24.8)) end
local function hat(m, on)
	if not on then rHat.CFrame = HIDE; rBrim.CFrame = HIDE; return end
	local h = m.Head.CFrame
	rBrim.CFrame = h * C(0, 0.68, 0); rHat.CFrame = h * C(0.1, 1.2, 0.1) * A(0, 0, R(-15))
end
function RESET(t, i)
	night()
	for _, m in ipairs({kid, santa, mamie, mayor}) do hide(m) end
	dog:PivotTo(HIDE); consoleBox.CFrame = HIDE; dollBox.CFrame = HIDE
	if V0 then vac:PivotTo(V0); sleigh:PivotTo(S0); for k = 1, 8 do gifts[k]:PivotTo(G0[k]) end end
	vac.Nozzle.Blast.Rate = 0
	hat(kid, false)
end
local function giftFly(k, p) -- p : 0 sur le traîneau -> 1 dans la cheminée
	local a = G0[k].Position
	local b = CH[(k * 3) % #CH + 1]
	local mid = a:Lerp(b, p) + V(0, 30 * math.sin(math.pi * p), 0)
	gifts[k]:PivotTo(C(mid) * A(p * 9, p * 7, 0))
end
SCENES = {
	function(lt, t) -- il neige tous les jours, sauf à Noël
		day(); Lighting.ClockTime = 13; cc.Saturation = 0; snow(true)
		place(kid, 0, 0.9, -12, math.pi, {la = 150, ra = 150, laz = 30, raz = 30, nx = -25})
		if lt < 3 then
			cam.CFrame = shot(V(0, 18, -50), V(0, 6, 20), V(0, 12, -36), V(0, 6, 20), lt / 3)
		else
			cam.CFrame = closeMove(kid, 6, 4, 0.2, 1.0, (lt - 3) / 2.8)
		end
	end,
	function(lt, t) -- le 24 décembre à minuit, pouf
		local pouf = lt > 3.0
		snow(not pouf)
		if pouf and lt < 3.5 then flash.BackgroundTransparency = (lt - 3.0) * 2 end
		if lt < 2.4 then
			cam.CFrame = shot(V(0, 34, 50), V(0, 34, 68.8), V(0, 34, 58), V(0, 34, 68.8), lt / 2.4)
		else
			cam.CFrame = shot(V(-20, 14, -30), V(0, 4, 20), V(-16, 13, -26), V(0, 4, 20), (lt - 2.4) / 4.6)
		end
	end,
	function(lt, t) -- moi c'est Rose, je voulais comprendre
		snow(false)
		place(kid, 301.5, 0.4, 3, math.pi, P.idle(t))
		cam.CFrame = lt < 2.4 and closeMove(kid, 5, 4, 0.5, 0.4, lt / 2.4) or closeMove(kid, 4, 3.3, -0.4, 0.2, (lt - 2.4) / 3.1)
	end,
	function(lt, t) -- restée éveillée, un bruit sur le toit de l'église
		snow(false)
		if lt < 3.8 then
			kid:PivotTo(C(296, 4.2, 4.5) * A(0, math.pi, 0)); pose(kid, {ll = 90, rl = 90, nx = lt > 2.3 and -15 or 10, ny = lt > 2.3 and 40 or 0})
			if lt < 1.6 then cam.CFrame = shot(V(300, 9, 3), V(300, 9.5, 8.5), V(300, 9.3, 5), V(300, 9.5, 8.5), lt / 1.6)
			else cam.CFrame = closeMove(kid, 4.6, 3.6, 0.3, 0.4, (lt - 1.6) / 2.2) end
		else
			santa:PivotTo(C(0, 18.5 + rig(santa).H, 56) * A(0, math.pi, 0)); pose(santa, {la = 60, ra = 60})
			cam.CFrame = shot(V(10, 16, 20), V(0, 21, 56), V(7, 17, 28), V(0, 21, 56), (lt - 3.8) / 3.1)
		end
	end,
	function(lt, t) -- le Père Noël avec un énorme aspirateur
		snow(false)
		place(santa, 1, 18.5, 56, math.pi, {la = 60, ra = 60, le = 30, re = 30})
		vac:PivotTo(V0 * C(0, 0, 0) * A(0, 0.1 * math.sin(t * 2), 0))
		local z = lerp(46.5, 49, clamp(lt / 2, 0, 1))
		place(kid, -3, 18.5, z, 0, lt < 2 and walkP(t, 0.8) or P.scared(t))
		if lt < 3 then
			cam.CFrame = shot(V(-4, 23, 40), V(0, 20, 56), V(-3.5, 22, 43), V(0, 20.5, 56), lt / 3)
		else
			cam.CFrame = shot(V(1, 21.5, 50), V(3, 21, 56), V(1.5, 21.4, 51.5), V(3, 21, 56), (lt - 3) / 3.2)
		end
	end,
	function(lt, t) -- chut, je suis allergique, atchoum
		snow(false)
		local sneeze = lt > 3.8 and lt < 4.6
		place(santa, 1, 18.5, 56, math.pi, lt < 2.6 and {ra = 150, re = 120, raz = -25} or (sneeze and {nx = 35, la = 70, ra = 70, le = 90, re = 90} or talkP(t)))
		place(kid, -3, 18.5, 49, 0, P.idle(t))
		cam.CFrame = closeMove(santa, 5, 4, 0.25, 0.3, lt / 6.4) * (sneeze and shake(lt, 0.1) or CFrame.identity)
	end,
	function(lt, t) -- je débranche l'aspirateur
		snow(false)
		local pull = ease((lt - 1.2) / 0.6)
		place(kid, 4, 18.5, 64.4, 0, {ra = 60 - 30 * pull, la = 20})
		local plug = vac.Plug
		plug.CFrame = C(4, 19.2, lerp(66.6, 65.0, pull))
		cam.CFrame = shot(V(6.5, 21, 61), V(4, 19.2, 66.6), V(6, 20.5, 62.5), V(4, 19.2, 66.4), lt / 3.5)
	end,
	function(lt, t) -- la neige ressort, atchoum, les cadeaux tombent
		snow(lt > 0.6, 1200)
		vac.Nozzle.Blast.Rate = lt > 0.3 and 400 or 0
		place(kid, 4, 18.5, 62, 0, P.scared(t))
		local sneeze = lt > 2.0 and lt < 3.0
		place(santa, 1, 18.5, 56, math.pi, sneeze and {nx = 40, la = 70, ra = 70, le = 90, re = 90} or P.scared(t))
		if lt > 0.3 and lt < 0.8 then flash.BackgroundTransparency = 0.3 + lt end
		local gp = clamp((lt - 2.4) / 4, 0, 1)
		for k = 1, 8 do giftFly(k, gp * 0.35) end
		if lt < 2 then
			cam.CFrame = shot(V(-8, 24, 46), V(2, 22, 56), V(-7, 23.5, 47), V(2, 22, 56), lt / 2) * shake(lt, 0.15)
		else
			cam.CFrame = shot(V(-14, 24, 40), V(-4, 28, 60), V(-18, 22, 34), V(-4, 32, 60), (lt - 2) / 4.9) * (sneeze and shake(lt, 0.2) or CFrame.identity)
		end
	end,
	function(lt, t) -- dans toutes les cheminées, mais pas les bonnes
		snow(true)
		local gp = 0.35 + 0.65 * ease(lt / 3.8)
		for k = 1, 8 do giftFly(k, gp) end
		cam.CFrame = shot(V(-30, 40, -40), V(0, 12, 10), V(-20, 34, -50), V(0, 14, 10), lt / 4.7)
	end,
	function(lt, t) -- mamie, le chien, le maire
		snow(true)
		if lt < 2.2 then
			place(mamie, -40, 0.9, -9, 0, P.cheer(t))
			consoleBox.CFrame = mamie.RightHand.CFrame * C(0, -0.3, -0.6)
			cam.CFrame = closeMove(mamie, 6, 4.8, 0.15, -0.3, lt / 2.2)
		elseif lt < 4.4 then
			dog:PivotTo(C(0, 0.9, -9) * A(0, math.pi, 0) * C(0, math.abs(math.sin(t * 6)) * 0.3, 0))
			local h = dog.Head.Position
			cam.CFrame = shot(h + V(1.5, 0.6, -5), h, h + V(1, 0.4, -4), h, (lt - 2.2) / 2.2)
		else
			place(mayor, 40, 0.9, -9, 0, P.shrug(t))
			dollBox.CFrame = C(mayor.Head.Position + V(0, -2.2, -1.2))
			cam.CFrame = closeMove(mayor, 6, 4.8, -0.15, -0.4, (lt - 4.4) / 2.4)
		end
	end,
	function(lt, t) -- Rose fait la tournée, le Père Noël devant la télé
		snow(true)
		if lt < 3.6 then
			local x = lerp(-60, 30, lt / 3.6)
			sleigh:PivotTo(C(x, 32 + math.sin(lt * 2) * 1.5, -5) * A(0, -math.pi / 2, 0))
			place(kid, 0, 0, 0, 0, P.cheer(t))
			kid:PivotTo(sleigh:GetPivot() * C(0, 1.4 + rig(kid).H * 0.6, 0) * A(0, 0, 0))
			pose(kid, {ll = 90, rl = 90, la = 160, ra = 160, laz = 20, raz = 20})
			hat(kid, true)
			local p = sleigh:GetPivot().Position
			cam.CFrame = CFrame.lookAt(p + V(-4, 3, -11), p + V(0, 2, 0))
		else
			night()
			santa:PivotTo(C(-300, 2.5 + 1.0, 4) * A(0, math.pi, 0)); pose(santa, {ll = 90, rl = 90, lk = -90, rk = -90, la = 30, ra = 30})
			cam.CFrame = shot(V(-302, 6, -3), V(-300, 4.5, 4), V(-301, 5.5, -1.5), V(-300, 5, 4), (lt - 3.6) / 2.6)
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
