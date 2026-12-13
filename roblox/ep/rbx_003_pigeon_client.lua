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
