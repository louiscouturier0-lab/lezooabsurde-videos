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
local DUR = {4.571, 5.746, 8.489, 5.041, 7.287, 5.354, 5.433, 6.321, 5.354, 4.884, 4.806}
-- Épisode : il pleut des objets perdus (client)
local chloe, papa, maman = get("Chloe"), get("Papa"), get("Maman")
local xs = {}
for i = 1, 5 do xs[i] = get("X" .. i) end
local objs = {}
for i = 1, 60 do objs[i] = get("O" .. i) end
local meteo, poster, net, lapin, cheese = get("Meteo"), get("Poster"), get("Net"), get("Lapinou"), get("Cheese")
local remote, teeth, stache = get("Remote"), get("Teeth"), get("Stache")
local OP = {}
INIT = function()
	local rnd = Random.new(7)
	for i = 1, 60 do OP[i] = {x = rnd:NextNumber(-22, 22), z = rnd:NextNumber(-9, 9), ph = rnd:NextNumber(0, 50), sp = rnd:NextNumber(9, 14), rx = rnd:NextNumber(1, 4), ry = rnd:NextNumber(1, 4)} end
end
-- pluie d'objets autour de (cx, cz) ; n = nombre d'objets
local function rain(t, n, cx, cz, k)
	k = k or 1
	for i = 1, 60 do
		if i <= n then
			local o = OP[i]
			local y = 45 - ((t * o.sp + o.ph) % 45)
			objs[i]:PivotTo(C((cx or 0) + o.x * k, y, (cz or 0) + o.z * k) * A(t * o.rx, t * o.ry, 0))
		else objs[i]:PivotTo(HIDE) end
	end
end
-- tas d'objets au sol
local function piles(kind)
	for i = 1, 60 do
		local o = OP[i]
		if i % 6 == kind or (kind == 0 and i % 6 <= 2) then
			objs[i]:PivotTo(C(o.x * 0.25, 0.5 + (i % 4) * 0.35, o.z * 0.3 - 1) * A(R(90), o.rx, 0))
		end
	end
end
function RESET(t, i)
	day()
	for _, m in ipairs({chloe, papa, maman}) do hide(m) end
	for _, m in ipairs(xs) do hide(m) end
	for _, m in ipairs(objs) do m:PivotTo(HIDE) end
	for _, m in ipairs({net, lapin, remote, teeth, stache}) do m:PivotTo(HIDE) end
	meteo.CFrame = HIDE; poster.CFrame = HIDE; cheese.CFrame = HIDE
end
local function netIn(m, up) net:PivotTo(m.RightHand.CFrame * C(0, 0, 0) * C(0, 3.2, -0.5) * A(R(up or 0), 0, 0)) end
local NETC = C(0.6, 0, 3.2)
SCENES = {
	function(lt, t) -- il ne pleut pas de l'eau...
		rain(t + 2, 60, 0, 4, 0.35)
		cam.CFrame = shot(V(0, 3, -6), V(0, 25, 6), V(0, 4, -8), V(0, 18, 8), lt / 4)
	end,
	function(lt, t) -- chaque mardi à midi
		rain(t, 40)
		if lt < 2.5 then
			meteo.CFrame = C(0, 6, 5)
			cam.CFrame = shot(V(0, 6, -4), V(0, 6, 8), V(0, 6, 1), V(0, 6, 8), lt / 2.5)
		else
			cam.CFrame = shot(V(-25, 14, -6), V(0, 4, 0), V(-18, 10, -8), V(0, 4, 0), (lt - 2.5) / 2.6)
		end
	end,
	function(lt, t) -- des chaussettes, des clés, des parapluies, des lunettes
		if lt < 3.4 then
			piles(0)
			cam.CFrame = shot(V(0, 5, -9), V(0, 1, -1), V(0, 3, -5), V(0, 1, -1), lt / 3.4)
		elseif lt < 5 then
			rain(t, 60)
			cam.CFrame = CFrame.lookAt(V(2, 8, -12), V(0, 10, 0))
		else
			rain(t, 60)
			cam.CFrame = shot(V(-6, 2, -10), V(-2, 14, 4), V(6, 2, -10), V(2, 14, 4), (lt - 5) / 2.9)
		end
	end,
	function(lt, t) -- tout le monde a un casque ; l'école fermée le mardi
		if lt < 2.2 then
			rain(t, 30)
			for k, m in ipairs(xs) do place(m, -8 + k * 3, 0.5, -1 + (k % 2) * 2, 0, k % 2 == 0 and P.lookUp() or P.idle(t + k)) end
			cam.CFrame = shot(V(-4, 5, -11), V(-1, 4, 0), V(1, 5, -11), V(1, 4, 0), lt / 2.2)
		else
			cam.CFrame = shot(V(152, 5, -2), V(153, 5, 14.5), V(154, 4.5, 4), V(155, 4, 14.5), (lt - 2.2) / 2.2)
		end
	end,
	function(lt, t) -- moi c'est Chloé : j'ai perdu Lapinou, je pleure
		place(chloe, 0, 0.5, 0, 0, P.sad())
		if lt < 3.5 then
			cam.CFrame = closeMove(chloe, 4.6, 3.2, 0.25, 0.2, lt / 3.5)
		else
			hide(chloe)
			poster.CFrame = C(0, 5, 6)
			cam.CFrame = shot(V(0, 5, -1), V(0, 5, 6), V(0, 5, 1.5), V(0, 5, 6), (lt - 3.5) / 3.2)
		end
	end,
	function(lt, t) -- au milieu de la place avec un très grand filet
		place(chloe, 0, 0.5, 0, 0, {ra = 170, re = 0, la = 150, le = 0})
		net:PivotTo(C(1.7, 4.8, -0.6))
		cam.CFrame = shot(V(0, 5, -16), V(0, 5, 0), V(0, 4, -9), V(0, 5.5, 0), lt / 4.8)
	end,
	function(lt, t) -- une télécommande, un dentier, une moustache
		place(chloe, 0, 0.5, 0, 0, {ra = 170, re = 0, la = 150, le = 0, nx = -25})
		net:PivotTo(C(1.7, 4.8, -0.6))
		local top = V(1.7, 8.5, -0.6)
		local items = {remote, teeth, stache}
		for k, it in ipairs(items) do
			local t0 = (k - 1) * 1.5
			local y = lt < t0 and 40 or math.max(top.Y, 25 - (lt - t0) * 14)
			if lt >= t0 then it:PivotTo(C(top.X + (k - 2) * 0.4, y, top.Z) * A(0, lt * 2, 0)) end
		end
		cam.CFrame = CFrame.lookAt(V(4.5, 4, -5), V(1.7, 10, -0.6))
	end,
	function(lt, t) -- quelque chose de très gros tombe du ciel : aaaah
		local y = math.max(2, 50 - lt * 12)
		papa:PivotTo(C(0.6, y + rig(papa).H, 0.5) * A(0, 0, R(math.sin(t * 6) * 15))); pose(papa, P.scared(t))
		place(chloe, -2.5, 0.5, -1.5, yawTo(3, 2), P.lookUp())
		if lt < 3.6 then
			local h = headOf(papa)
			cam.CFrame = CFrame.lookAt(V(0, 3, -6), h)
		else
			cam.CFrame = CFrame.lookAt(V(-1, 5, -10), V(0, 3, 0)) * shake(lt, math.max(0, 0.3 - (lt - 3.6) * 0.3))
		end
	end,
	function(lt, t) -- papa, perdu au rayon fromages
		papa:PivotTo(C(0.6, 0.5 + rig(papa).H, 0.5)); pose(papa, talkP(t, P.shrug()))
		cheese.CFrame = papa.Head.CFrame * C(0, 1.1, 0)
		cam.CFrame = closeMove(papa, 4.6, 3.4, 0.25, 0.4, lt / 4.8)
	end,
	function(lt, t) -- Lapinou dans ses bras, retrouvé sur un nuage
		papa:PivotTo(C(0.6, 0.5 + rig(papa).H, 0.5)); pose(papa, P.hold())
		lapin:PivotTo(papa.UpperTorso.CFrame * C(0, -0.2, -1.4))
		place(chloe, -1.8, 0.5, -1.6, yawTo(2.4, 2), lt > 2 and P.cheer(t) or P.lookUp())
		local l = lapin:GetPivot().Position
		cam.CFrame = shot(l + V(0.5, 0.6, -6), l, l + V(0.3, 0.4, -3.6), l + V(0, 0.4, 0), lt / 4.3)
	end,
	function(lt, t) -- on garde les deux ; papa passe à la machine
		if lt < 1.8 then
			place(maman, 297, 0.4, -1, R(20), talkP(t, P.shrug()))
			cam.CFrame = closeMove(maman, 4.5, 3.6, 0.3, 0.3, lt / 1.8)
		else
			papa:PivotTo(C(300, 3.3, 5) * A(0, 0, (lt - 1.8) * 6) * C(0, 0.6, 0)); pose(papa, {la = 170, ra = 170, ll = 20, rl = -20})
			cam.CFrame = CFrame.lookAt(V(300, 3.8, -3.5), V(300, 3.4, 3))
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
