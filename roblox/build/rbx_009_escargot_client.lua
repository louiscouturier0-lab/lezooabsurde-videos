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
local DUR = {7.679, 4.309, 4.388, 7.522, 6.791, 7.366, 4.884, 5.119, 5.668, 3.526, 5.511}
-- Épisode : l'escargot champion (client)
local manon, mayor, baker = get("Manon"), get("Mayor"), get("Baker")
local xs = {}
for i = 1, 6 do xs[i] = get("X" .. i) end
local gerard, shellM, cup = get("Gerard"), get("ShellM"), get("Cup")
function RESET(t, i)
	day()
	for _, m in ipairs({manon, mayor, baker}) do hide(m) end
	for _, m in ipairs(xs) do hide(m) end
	gerard:PivotTo(HIDE); shellM:PivotTo(HIDE); cup:PivotTo(HIDE)
end
-- l'escargot regarde vers -X quand yaw = math.pi/2 (sa tête est vers -Z local)
local function snailAt(x, z, yaw) gerard:PivotTo(C(x, 0.3, z) * A(0, yaw or -math.pi / 2, 0)) end
local function crowd(t, cheer)
	for k, m in ipairs(xs) do
		place(m, -9 + k * 3, 0.5, -32.5, 0, cheer and P.cheer(t + k) or P.idle(t + k))
	end
end
local function cupIn(m) cup:PivotTo(m.RightHand.CFrame * C(0, -0.2, -0.9)) end
SCENES = {
	function(lt, t) -- la grande course, toujours le même gagnant : Gérard, un escargot
		if lt < 3.4 then
			cam.CFrame = shot(V(-16, 6, -40), V(0, 10, -40), V(-12, 9, -40), V(0, 11, -40), lt / 3.4)
		else
			snailAt(20, -40, 0)
			gerard:PivotTo(C(20, 2.5, -40))
			cup:PivotTo(C(21.6, 3.8, -40))
			local h = V(20, 5.5, -41.5)
			cam.CFrame = shot(h + V(0, 1, -9), h, h + V(0, 0.2, -5.5), h, (lt - 3.4) / 3.7)
		end
	end,
	function(lt, t) -- 43 ans de victoires
		cam.CFrame = shot(V(300, 6, -6), V(300, 6, 8), V(300, 8, -2), V(300, 8.5, 8), lt / 3.7)
	end,
	function(lt, t) -- moi c'est Manon : je vais le battre
		place(manon, 300, 0.4, 2, 0, lt < 2 and P.idle(t) or {ra = 120, re = 100, la = 20, nx = -5})
		cam.CFrame = closeMove(manon, 4.5, 3, 0.25, 0.25, lt / 3.8)
	end,
	function(lt, t) -- entraînement : jardin, escaliers, pompes, épinards
		if lt < 2 then
			local a = lt * 2.2
			place(manon, -200 + math.cos(a) * 8, 0.3, 2 + math.sin(a) * 6, -a, walkP(t, 1.8))
			cam.CFrame = CFrame.lookAt(V(-200, 6, -14), V(-200, 2, 2))
		elseif lt < 3.6 then
			local k = (lt - 2) / 1.6
			local i = math.floor(k * 6)
			manon:PivotTo(C(-185, 1 + math.min(i, 5) + rig(manon).H, 6 - math.min(i, 5) * 2 - 0.5) * A(0, 0, 0)); pose(manon, walkP(t, 1.8))
			cam.CFrame = CFrame.lookAt(V(-176, 6, -6), V(-185, 3.5, 2))
		elseif lt < 5.2 then
			local up = 0.5 + 0.5 * math.sin(t * 9)
			manon:PivotTo(C(-195, 0.3 + 0.7 + up * 0.4, 0) * A(R(-90), 0, 0)); pose(manon, {la = 170, ra = 170, le = 60 * (1 - up), re = 60 * (1 - up)})
			cam.CFrame = CFrame.lookAt(V(-190, 3, -4), V(-195, 0.9, 0))
		else
			place(manon, -210, 0.3, 1.6, 0, {ra = 100, re = 120 + 20 * math.sin(t * 10), nx = 10})
			cam.CFrame = closeMove(manon, 4, 3.2, -0.3, 0.3, (lt - 5.2) / 1.7)
		end
	end,
	function(lt, t) -- jour de la course : Gérard la regarde, pas inquiet
		crowd(t)
		snailAt(-1.5, -38.5)
		place(manon, -1.5, 0.3, -41.5, -math.pi / 2, lt < 2.8 and P.idle(t) or {nx = 15, ny = 30})
		if lt < 2.8 then
			cam.CFrame = shot(V(-14, 5, -40), V(-1.5, 2.5, -40), V(-10, 4, -40), V(-1.5, 2.5, -40), lt / 2.8)
		else
			cam.CFrame = CFrame.lookAt(V(3.5, 4.3, -38.3), V(-1.5, 3.7, -38.5)) * shake(lt, 0.004)
		end
	end,
	function(lt, t) -- pan ! elle court ; Gérard avance d'un centimètre
		crowd(t, lt < 3.6)
		if lt < 0.4 then flash.BackgroundTransparency = 0.5 end
		snailAt(-1.5 + lt * 0.02, -38.5)
		local x = -1.5 + (lt > 0.3 and (lt - 0.3) * 14 or 0)
		place(manon, x, 0.3, -41.5, -math.pi / 2, lt > 0.3 and walkP(t, 1.8) or P.idle(t))
		if lt < 3.6 then
			local h = headOf(manon)
			cam.CFrame = CFrame.lookAt(h + V(-8, 1, -6), h)
		else
			cam.CFrame = shot(V(6, 3.4, -37.5), V(-1.5, 2.6, -38.5), V(3, 3, -38), V(-1.5, 2.6, -38.5), (lt - 3.6) / 3.2)
		end
	end,
	function(lt, t) -- tout le tour du village : la ligne d'arrivée devant
		local x = lerp(-70, -20, lt / 4.3)
		place(manon, x, 0.3, -41.5, -math.pi / 2, walkP(t, 1.8))
		local h = headOf(manon)
		cam.CFrame = CFrame.lookAt(h + V(-7, 1.5, -2), V(0, 9, -40))
	end,
	function(lt, t) -- elle franchit la ligne : tout le monde crie
		crowd(t, true)
		snailAt(-1.4, -38.5)
		local x = lerp(-8, 6, clamp(lt / 1.4, 0, 1))
		place(manon, x, 0.3, -41.5, -math.pi / 2, lt < 1.4 and walkP(t, 1.8) or P.cheer(t))
		if lt > 1.3 and lt < 1.6 then flash.BackgroundTransparency = 0.5 end
		if lt < 1.6 then
			cam.CFrame = CFrame.lookAt(V(14, 5, -44), V(0, 4, -40))
		else
			cam.CFrame = shot(V(0, 5, -46), V(0, 3.5, -33), V(0, 6, -48), V(0, 3.5, -33), (lt - 1.6) / 2.9)
		end
	end,
	function(lt, t) -- le maire, la coupe, le règlement
		crowd(t)
		place(manon, 20, 2.5, -40, 0, {ra = 100, re = 80})
		cupIn(manon)
		place(mayor, 23, 0.3, -42, yawTo(-3, 2), talkP(t, P.point()))
		if lt < 2.6 then
			cam.CFrame = shot(V(21.5, 6, -51), V(21.5, 4.5, -40), V(21.5, 6, -48), V(21.5, 4.5, -40), lt / 2.6)
		else
			cam.CFrame = closeMove(mayor, 4.5, 3.6, 0.3, 0.3, (lt - 2.6) / 2.5)
		end
	end,
	function(lt, t) -- le gagnant devient l'escargot de l'année prochaine
		place(mayor, 23, 0.3, -42, yawTo(-3, 2), talkP(t, {ra = 60, re = 30}))
		place(manon, 20, 2.5, -40, 0, {ra = 100, re = 80, nx = -10})
		cupIn(manon)
		cam.CFrame = closeMove(mayor, 3.2, 2.6, 0.2, 0.3, lt / 2.9) * shake(lt, 0.01)
	end,
	function(lt, t) -- une coquille pour moi ; Gérard enlève la sienne : le boulanger
		if lt < 1.9 then
			place(manon, 20, 2.5, -40, 0, P.sad())
			shellM:PivotTo(manon.UpperTorso.CFrame * C(0, 0, 1.6))
			cam.CFrame = CFrame.lookAt(V(17, 6.5, -45), V(20, 5.5, -40))
		else
			local k = ease((lt - 1.9) / 1.2)
			place(baker, 24, 0.3, -41, 0, k < 1 and {ra = 150, la = 150, laz = 20, raz = 20} or P.wave(t))
			shellM:PivotTo(C(24 + 2.6 * k, 1.8 + 3 * (1 - k), -40.6))
			cam.CFrame = shot(V(24, 5, -48), V(24.8, 3.5, -40.5), V(24, 5.2, -46), V(24.8, 4, -40.5), (lt - 1.9) / 3)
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
