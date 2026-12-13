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
local DUR = {6.791, 4.806, 7.914, 4.571, 6.556, 6.007, 5.354, 5.851, 4.571, 5.589, 6.086}
-- Épisode : le maire est un pigeon (client)
local kid, dad = get("Kid"), get("Dad")
local crowd = {}
for i = 1, 8 do crowd[i] = get("P" .. i) end
local mayor, cop1, cop2, wife = get("Mayor"), get("Cop1"), get("Cop2"), get("Wife")
local smalls = {}
for i = 1, 6 do smalls[i] = get("Small" .. i) end
local brim, hatTop, band = get("DadHatBrim"), get("DadHatTop"), get("DadHatBand")
local nest = get("Nest")
local law = get("LawSign")

-- pigeons : on mémorise la position de chaque pièce par rapport au pivot pour animer la tête
local PG = {}
local HEADP = {Head = true, Neck = true, Beak = true, Eye = true, Pupil = true, Cap = true, CapBrim = true, Badge = true, BowL = true, BowR = true}
local function prepPigeon(m)
	local piv = m:GetPivot()
	local t = {}
	for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then table.insert(t, {p, piv:ToObjectSpace(p.CFrame), HEADP[p.Name], p.Name == "Wing"}) end end
	PG[m] = t
end
for _, m in ipairs({mayor, cop1, cop2, wife, smalls[1], smalls[2], smalls[3], smalls[4], smalls[5], smalls[6]}) do prepPigeon(m) end
-- bob : avance de la tête, hop : saut, flap : battement d'ailes
local function pig(m, x, y, z, yaw, bob, hop, flap)
	local base = C(x, y + (hop or 0), z) * A(0, yaw or 0, 0)
	for _, e in ipairs(PG[m]) do
		local cf = base * e[2]
		if e[3] then cf = base * C(0, 0, -(bob or 0)) * e[2] end
		if e[4] and flap and flap > 0 then
			local sx = e[2].Position.X > 0 and 1 or -1
			cf = base * C(e[2].Position) * A(0, 0, sx * flap) * C(sx * 0.4, 0.6, 0) * (e[2] - e[2].Position)
		end
		e[1].CFrame = cf
	end
end
local function pigHide(m) for _, e in ipairs(PG[m]) do e[1].CFrame = HIDE end end
local function hat(lift, show)
	if not show then brim.CFrame = HIDE; hatTop.CFrame = HIDE; band.CFrame = HIDE; return end
	local h = dad.Head.CFrame * C(0, lift or 0, 0)
	brim.CFrame = h * C(0, 0.72, 0); hatTop.CFrame = h * C(0, 1.25, 0); band.CFrame = h * C(0, 0.85, 0)
end
local function nestOn(show, t, wifeUp)
	if not show then nest:PivotTo(HIDE); pigHide(wife); return end
	local h = dad.Head.CFrame
	nest:PivotTo(h * C(0, 0.6, 0.1))
	local w = h * C(0.1, 0.95, 0.35)
	local p = w.Position
	pig(wife, p.X, p.Y, p.Z, select(2, w:ToEulerAnglesYXZ()), 0.08 * math.sin((t or 0) * 7), wifeUp or 0)
end
local hatsOn = {}
local function crowdHats(n) -- n = nombre de passants qui ont encore leur chapeau
	for i, m in ipairs(crowd) do
		local on = i <= n
		if hatsOn[i] ~= on then
			for _, p in ipairs(m:GetChildren()) do if p.Name == "Hat" or p.Name == "HatBrim" then p.Transparency = on and 0 or 1 end end
			hatsOn[i] = on
		end
	end
end
local function crowdAt(t, z0, p)
	for i, m in ipairs(crowd) do
		local row = (i - 1) % 4
		local x = -9 + row * 6 + (i > 4 and 3 or 0)
		place(m, x, 0.3, z0 + (i > 4 and -5 or 0), math.pi, p and p(t + i * 0.37, i) or P.idle(t + i))
	end
end
local function crowdHide() for _, m in ipairs(crowd) do hide(m) end end

function RESET(t, i)
	day()
	hide(kid); hide(dad); crowdHide(); crowdHats(8)
	pigHide(mayor); pigHide(cop1); pigHide(cop2)
	for k = 1, 6 do pigHide(smalls[k]) end
	hat(0, true); nestOn(false)
	law.CFrame = HIDE
end
local MY, MZ = 12, 37.6
SCENES = {
	function(lt, t) -- le maire est un pigeon, élu à l'unanimité
		crowdAt(t, 20, function(tt) return P.cheer(tt) end)
		pig(mayor, 0, MY, MZ, 0, 0.12 * math.sin(t * 6), math.abs(math.sin(t * 5)) * 0.3, lt > 3.5 and 0.4 * math.abs(math.sin(t * 9)) or 0)
		if lt < 3.6 then
			cam.CFrame = shot(V(0, 7, -22), V(0, 14, 40), V(0, 12, 6), V(0, 14, 38), lt / 3.6)
		else
			cam.CFrame = shot(V(2.5, 16, 29), V(0, 15, MZ), V(1.2, 15.6, 32.5), V(0, 15.2, MZ), (lt - 3.6) / 3.2)
		end
	end,
	function(lt, t) -- le seul candidat
		local bx = 36
		place(kid, bx + 10.5, 0.3, 1.5, yawTo(-1, 0.4), P.shrug(t))
		cam.CFrame = shot(V(bx - 6.5, 5.3, -5), V(bx - 6.5, 4.9, 3.8), V(bx + 5.5, 5.6, -6.5), V(bx + 5, 5, 3.8), lt / 4.6)
	end,
	function(lt, t) -- miettes obligatoires, statues réservées
		if lt < 4.0 then
			local p2 = crowd[2]
			place(p2, -4, 0.3, -3.5, yawTo(0.3, -1), {ra = 60 + 50 * math.abs(math.sin(t * 4)), re = 20})
			for k = 1, 4 do pig(smalls[k], -10 + k * 3.5, 0.3, -6 + (k % 2) * 2, k * 1.3, 0, 0) end
			for k = 1, 4 do -- picorent
				local e = PG[smalls[k]]
				local piv = smalls[k]:GetPivot()
				for _, q in ipairs(e) do if q[3] then q[1].CFrame = piv * C(0, -0.6 * math.max(0, math.sin(t * 6 + k)), -0.3) * q[2] end end
			end
			cam.CFrame = shot(V(-2, 5.5, -18), V(0, 2.5, -3), V(2, 5, -14), V(3, 3.5, -2), lt / 4)
		else
			pig(smalls[1], -34, 17, 6, 0.3, 0.1 * math.sin(t * 5), 0)
			pig(smalls[2], -36.6, 16.6, 6, -0.5, 0, 0)
			pig(smalls[3], -32.3, 7, 4.3, 0.2, 0.1 * math.sin(t * 4), 0)
			pig(smalls[4], -35.6, 7, 4.5, -0.4, 0, 0)
			pig(smalls[5], -34, 11.2, 5.1, 0, 0, 0)
			cam.CFrame = shot(V(-30, 15, -6), V(-34, 15, 6), V(-33, 7, -6), V(-34, 5.5, 4), (lt - 4) / 3.7)
		end
	end,
	function(lt, t) -- roucouler l'hymne
		crowdAt(t, 20, function(tt) return P.sing(tt) end)
		pig(mayor, 0, MY, MZ, 0, 0.15 * math.sin(t * 8), 0, 0.6 * math.abs(math.sin(t * 4)))
		if lt < 2.3 then
			cam.CFrame = shot(V(10, 6, 10), V(0, 10, 34), V(8, 7, 13), V(0, 11, 34), lt / 2.3)
		else
			local h = headOf(crowd[2])
			cam.CFrame = shot(h + V(-2, 0.5, 5), h, h + V(-1.6, 0.4, 4.2), h, (lt - 2.3) / 2.2)
		end
	end,
	function(lt, t) -- nouvelle loi : chapeaux interdits
		local up = ease(lt / 0.6)
		law.CFrame = lt < 2.6 and C(0, lerp(-6, 8, up), 32) or HIDE
		pig(mayor, 0, MY, MZ, 0, 0.1 * math.sin(t * 6), 0, 0)
		local n = 8 - math.floor(clamp((lt - 2.6) / 0.45, 0, 8))
		crowdHats(n)
		crowdAt(t, 20, function(tt, i) if i > n and i <= n + 1 then return {la = 170, ra = 170, le = 40, re = 40} end return P.idle(tt) end)
		if lt < 2.6 then
			cam.CFrame = shot(V(0, 8.5, 18), V(0, 8, 32), V(0, 8.2, 22), V(0, 8, 32), lt / 2.6)
		else
			cam.CFrame = shot(V(0, 7, 40), V(0, 4.5, 18), V(3, 6.5, 37), V(0, 4.5, 18), (lt - 2.6) / 4)
		end
	end,
	function(lt, t) -- sauf papa, il dort avec son chapeau
		dad:PivotTo(C(300, 3.75, 5.0) * A(R(90), 0, 0))
		pose(dad, {nx = 2 * math.sin(t * 1.5)})
		hat(0, true)
		place(kid, 296.5, 0.4, -3, yawTo(0.6, 1), P.idle(t))
		if lt < 2.8 then
			cam.CFrame = shot(V(306, 9, -7), V(300, 3, 4), V(305, 8, -5), V(300, 3, 4.5), lt / 2.8)
		else
			local h = headOf(dad)
			cam.CFrame = shot(h + V(3.5, 3, -2), h + V(0, 0.4, 0), h + V(2.4, 2.2, -1.4), h + V(0, 0.4, 0), (lt - 2.8) / 3.2)
		end
	end,
	function(lt, t) -- deux pigeons policiers l'emmènent
		local x = lerp(-18, 4, lt / 5.35)
		place(dad, x, 0.2, -60, -math.pi / 2, walkP(t, 1, P.sad()))
		hat(0, true)
		pig(cop1, x - 0.3, 0.2, -57, -math.pi / 2, 0.25 * math.sin(t * 7.5), math.abs(math.sin(t * 7.5)) * 0.4)
		pig(cop2, x - 0.3, 0.2, -63, -math.pi / 2, 0.25 * math.sin(t * 7.5 + 1), math.abs(math.sin(t * 7.5 + 1)) * 0.4)
		place(kid, 10, 0.5, -51, yawTo(-1, -0.8), P.sad())
		if lt < 3.2 then
			cam.CFrame = shot(V(x + 4, 4.5, -73), V(x, 3.5, -60), V(x + 5, 4.5, -71), V(x, 3.5, -60), lt / 3.2)
		else
			local h = headOf(kid)
			cam.CFrame = shot(h + V(-1.5, 0.3, -4.5), h, h + V(-1.2, 0.2, -3.4), h, (lt - 3.2) / 2.2)
		end
	end,
	function(lt, t) -- le maire sur son bureau : roucou
		place(dad, -300, 0.4, -3, math.pi, P.idle(t))
		hat(0, true)
		pig(cop1, -306, 0.4, -1, math.pi * 0.8, 0, 0)
		pig(cop2, -294, 0.4, -1, -math.pi * 0.8, 0, 0)
		local rc = lt > 4.3 and lt < 5.4
		pig(mayor, -300, 3.25, 3.5, 0, rc and 0.35 * math.sin(lt * 20) or 0, 0, rc and 0.5 or 0)
		if lt < 2.6 then
			cam.CFrame = shot(V(-302, 7.5, -9), V(-300, 5.5, 3.5), V(-301.5, 7, -7.5), V(-300, 5.5, 3.5), lt / 2.6)
		else
			cam.CFrame = shot(V(-299, 7, -1.2), V(-300, 6.6, 3.5), V(-299.4, 6.9, 0), V(-300, 6.6, 3.5), (lt - 2.6) / 3.2)
		end
	end,
	function(lt, t) -- papa enlève son chapeau
		local lift = ease((lt - 1.2) / 1.0) * 2.2
		place(dad, -300, 0.4, -3, math.pi, lt > 1.0 and {la = 150 + lift * 8, ra = 150 + lift * 8, le = 40, re = 40, laz = 10, raz = 10} or P.idle(t))
		hat(lift, true)
		nestOn(lt > 1.5, t)
		pig(cop1, -306, 0.4, -1, math.pi * 0.8, 0, 0)
		pig(cop2, -294, 0.4, -1, -math.pi * 0.8, 0, 0)
		pig(mayor, -300, 3.25, 3.5, 0, 0, lt > 2.8 and math.abs(math.sin(lt * 10)) * 0.5 or 0)
		if lt > 2.3 and lt < 2.8 then flash.BackgroundTransparency = 0.4 + (lt - 2.3) * 1.2 end
		local h = headOf(dad)
		cam.CFrame = shot(h + V(0.6, 0.4, 6.5), h + V(0, 0.6, 0), h + V(0.4, 1.0, 5), h + V(0, 1.0, 0), lt / 4.5)
	end,
	function(lt, t) -- le nid, trois œufs, la femme du maire
		place(dad, -300, 0.4, -3, math.pi, P.idle(t))
		hat(0, false)
		nestOn(true, t, lt > 2.4 and lt < 3.2 and math.abs(math.sin(lt * 8)) * 0.3 or 0)
		pig(mayor, -300, 3.25, 3.5, 0, 0.1 * math.sin(t * 6), 0, lt > 3.2 and 0.5 * math.abs(math.sin(t * 12)) or 0)
		local h = headOf(dad)
		if lt < 3.1 then
			cam.CFrame = shot(h + V(0.4, 2.6, 3.4), h + V(0, 0.9, 0), h + V(0.3, 2.0, 2.6), h + V(0, 0.9, 0), lt / 3.1)
		else
			cam.CFrame = shot(V(-300.6, 7.2, -0.2), V(-300, 6.7, 3), V(-300.4, 7, 0.6), V(-300, 6.7, 3), (lt - 3.1) / 2.5)
		end
	end,
	function(lt, t) -- premier adjoint, interdit de se coiffer
		law.CFrame = C(0, 6.5, 35) * CFrame.new(0, 0, 0)
		place(dad, -2.5, MY, MZ, 0, P.wave(t))
		hat(0, false)
		nestOn(true, t)
		pig(mayor, 2.5, MY, MZ, 0, 0.1 * math.sin(t * 6), math.abs(math.sin(t * 4)) * 0.3, 0.5 * math.abs(math.sin(t * 7)))
		crowdHats(0)
		crowdAt(t, 20, function(tt) return P.cheer(tt) end)
		if lt < 2.5 then
			cam.CFrame = shot(V(0, 5, 6), V(0, 9, MZ), V(0, 6, 14), V(0, 10, MZ), lt / 2.5)
		else
			cam.CFrame = shot(V(0, 16, 26), V(0, 15, MZ), V(0, 15.6, 30), V(0, 15.2, MZ), (lt - 2.5) / 3.5)
		end
	end,
}
INIT = function()
	law.Gui.Text.Text = "NOUVELLE LOI\nCHAPEAUX INTERDITS"
end
local _law_done = false
local oldReset = RESET
RESET = function(t, i)
	oldReset(t, i)
	if i == 11 and not _law_done then law.Gui.Text.Text = "PREMIER ADJOINT\nPAPA"; _law_done = true end
	if i < 11 and _law_done then law.Gui.Text.Text = "NOUVELLE LOI\nCHAPEAUX INTERDITS"; _law_done = false end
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
