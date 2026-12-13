-- Épisode : 15h12 (client)
local kid, teacher, teacherOld, bro, broOld = get("Kid"), get("Teacher"), get("TeacherOld"), get("Bro"), get("BroOld")
local kids = {}
for i = 1, 5 do kids[i] = get("K" .. i) end
local minH, hourH, cMin, cHour = get("MinuteHand"), get("HourHand"), get("CMin"), get("CHour")
local gum, toolbox, dog = get("Gum"), get("Toolbox"), get("Dog")
local gears, G0 = {}, {}
for i = 1, 3 do gears[i] = get("Gear" .. i) end
local snacks = {}
for i = 1, 5 do snacks[i] = get("Snack" .. i) end
local dogParts = {}
INIT = function()
	for i = 1, 3 do G0[i] = gears[i]:GetPivot() end
	for _, p in ipairs(dog:GetChildren()) do if p:IsA("BasePart") and p.Name ~= "Nose" and p.Name ~= "Eye" then dogParts[p] = p.Color end end
end
local FACE = C(0, 32, 23.3)
local function setClock(minutes) -- minutes depuis minuit
	local ma = (minutes % 60) / 60 * 2 * math.pi
	local ha = (minutes % 720) / 720 * 2 * math.pi
	minH.CFrame = FACE * A(0, 0, ma) * C(0, 1.8, 0)
	hourH.CFrame = FACE * C(0, 0, -0.05) * A(0, 0, ha) * C(0, 1.1, 0)
	local CF = C(310, 9.5, 11.35)
	cMin.CFrame = CF * A(0, 0, ma) * C(0, 0.7, 0)
	cHour.CFrame = CF * C(0, 0, -0.03) * A(0, 0, ha) * C(0, 0.45, 0)
end
local T1512 = 15 * 60 + 12
local function dogGray(k) for p, c in pairs(dogParts) do p.Color = c:Lerp(RGB(170, 170, 170), k) end end
local function gearsSpin(a) for i = 1, 3 do gears[i]:PivotTo(G0[i] * A(0, 0, (i % 2 == 0 and -1 or 1) * a * (i == 2 and 1.4 or 1))) end end
function RESET(t, i)
	day()
	setClock(T1512)
	for _, m in ipairs({kid, teacher, teacherOld, bro, broOld}) do hide(m) end
	for _, m in ipairs(kids) do hide(m) end
	for _, s in ipairs(snacks) do s.CFrame = HIDE end
	toolbox.CFrame = HIDE; dog:PivotTo(HIDE); dogGray(0)
	gum.CFrame = C(-301.5, 12.4, 5)
	if G0[1] then gearsSpin(0) end
end
local function squareKids(t)
	for k, m in ipairs(kids) do
		place(m, -12 + k * 4, 0.3, 4 - (k % 2) * 3, math.pi * 0.05 * k, {ra = 80 + 30 * math.abs(math.sin(t * 3 + k)), re = 60, nx = 5})
		snacks[k].CFrame = m.RightHand.CFrame * C(0, -0.4, -0.3)
	end
end
SCENES = {
	function(lt, t) -- toujours 15h12
		cam.CFrame = shot(V(0, 32, 10), V(0, 32, 23.7), V(0, 32, 15), V(0, 32, 23.7), lt / 4.4)
	end,
	function(lt, t) -- l'horloge bloquée, le temps arrêté
		squareKids(t)
		cam.CFrame = shot(V(0, 6, -24), V(0, 22, 30), V(0, 9, -12), V(0, 28, 30), lt / 5)
	end,
	function(lt, t) -- personne ne vieillit, goûter, l'école ne finit jamais
		if lt < 3.4 then
			squareKids(t)
			local h = headOf(kids[3])
			cam.CFrame = shot(h + V(-2, 0.4, -6), h, h + V(-1.2, 0.2, -4.4), h, lt / 3.4)
		else
			place(teacher, 300, 0.4, 8.5, math.pi, {ra = 120 + 15 * math.sin(t * 6), re = 20})
			for k = 1, 4 do
				local dx = ({-8, 0, 8, -8})[k]; local dz = k < 4 and -6 or 1
				kids[k]:PivotTo(C(300 + dx, 1.6 + 1.0, dz - 2.6) * A(0, math.pi, 0)); pose(kids[k], {ll = 90, rl = 90, lk = -90, rk = -90, la = 40, ra = 40, nx = 10})
			end
			if lt < 5.4 then
				cam.CFrame = shot(V(300, 7, -10), V(300, 6, 11), V(300, 6.5, -6), V(300, 6.5, 11), (lt - 3.4) / 2)
			else
				cam.CFrame = shot(V(309, 9, 7.5), V(310, 9.5, 11.6), V(309.6, 9.4, 9), V(310, 9.5, 11.6), (lt - 5.4) / 2.1)
			end
		end
	end,
	function(lt, t) -- moi c'est Zoé, CE2, j'en ai marre
		kid:PivotTo(C(300, 1.6 + 1.0, 1 - 2.6) * A(0, math.pi, 0)); pose(kid, {ll = 90, rl = 90, lk = -90, rk = -90, la = 70, ra = 70, le = 110, re = 110, nx = 15})
		if lt < 3.2 then
			cam.CFrame = closeMove(kid, 4.5, 3.4, 0.3, 0.3, lt / 3.2)
		else
			cam.CFrame = shot(V(292, 7.5, 7), V(291, 7.5, 11.6), V(291.6, 7.5, 8.5), V(291, 7.5, 11.6), (lt - 3.2) / 2.4)
		end
	end,
	function(lt, t) -- la caisse à outils de papa
		local z = lerp(5, 21, clamp(lt / 4.6, 0, 1))
		place(kid, 0.5, 0.3, z, 0, lt < 4.6 and walkP(t, 1, {ra = 10}) or P.idle(t))
		kid:PivotTo(C(0.5, 0.3 + rig(kid).H, z) * A(0, math.pi, 0)); pose(kid, lt < 4.6 and walkP(t, 1, {ra = 5}) or P.idle(t))
		toolbox.CFrame = kid.RightHand.CFrame * C(0, -0.9, 0)
		local h = headOf(kid)
		cam.CFrame = CFrame.lookAt(h + V(4, 1.5, -6), h + V(0, -0.5, 0))
	end,
	function(lt, t) -- en haut de la tour, un chewing-gum dans les engrenages
		place(kid, -304, 9.9, -1, math.pi * 0.85, P.lookUp())
		toolbox.CFrame = C(-305.5, 10.5, -1.5)
		if lt < 3 then
			cam.CFrame = shot(V(-296, 6, -9), V(-302, 11, 4), V(-297, 9, -7), V(-302, 12, 5), lt / 3)
		else
			cam.CFrame = shot(V(-301, 12.8, 1.2), V(-301.5, 12.4, 5), V(-301.3, 12.6, 2.4), V(-301.5, 12.4, 5), (lt - 3) / 3.1)
		end
	end,
	function(lt, t) -- je l'ai enlevé, tic
		local pull = ease((lt - 0.4) / 0.8)
		place(kid, -302, 9.9, 1.3, math.pi, {ra = lerp(150, 100, pull), re = 20})
		gum.CFrame = lt < 0.4 and C(-301.5, 12.4, 5) or kid.RightHand.CFrame * C(0, -0.6, 0)
		if lt < 2.3 then
			cam.CFrame = shot(V(-298, 12.5, -2), V(-301.5, 12, 4), V(-298.6, 12.4, -1), V(-301.5, 12, 4), lt / 2.3)
		else
			setClock(T1512 + (lt > 2.9 and 1 or 0))
			cam.CFrame = C(0, 32, 16) * CFrame.lookAt(V(), V(0, 0, 1))
			cam.CFrame = CFrame.lookAt(V(0, 32, 17), V(0, 32, 23.7))
		end
	end,
	function(lt, t) -- puis elle s'est mise à tourner, trop vite
		local sp = lt * lt * 600
		setClock(T1512 + 1 + sp)
		cam.CFrame = CFrame.lookAt(V(0, 32, lerp(17, 14, lt / 4.6)), V(0, 32, 23.7)) * shake(lt, 0.02 * lt)
	end,
	function(lt, t) -- toutes les années d'un coup
		setClock(T1512 + 13000 + lt * 6000)
		Lighting.ClockTime = (lt * 24 * 3) % 24
		squareKids(t)
		if math.floor(lt * 6) % 2 == 0 then flash.BackgroundTransparency = 0.75 end
		cam.CFrame = shot(V(-10, 12, -22), V(0, 25, 30), V(10, 14, -18), V(0, 25, 30), lt / 3.6) * shake(lt, 0.15)
	end,
	function(lt, t) -- la maîtresse, le chien, le petit frère
		setClock(T1512 + 33)
		if lt < 2.4 then
			place(teacherOld, -6, 0.3, 6, 0, P.shrug(t))
			cam.CFrame = closeMove(teacherOld, 5.2, 4, 0.2, 0.2, lt / 2.4)
		elseif lt < 4.6 then
			dogGray(1)
			dog:PivotTo(C(0, 0.3, 6) * A(0, R(20), 0))
			local h = dog.Head.Position
			cam.CFrame = shot(h + V(1, 0.6, -5), h, h + V(0.6, 0.4, -4), h, (lt - 2.4) / 2.2)
		else
			place(broOld, 4, 0.3, 6, 0, P.idle(t))
			cam.CFrame = shot(headOf(broOld) + V(0, -1, -9), headOf(broOld) + V(0, -1.2, 0), headOf(broOld) + V(0, -0.6, -5.5), headOf(broOld) + V(0, -0.6, 0), (lt - 4.6) / 2.5)
		end
	end,
	function(lt, t) -- c'est l'heure du goûter ?
		setClock(T1512 + 34)
		place(broOld, 4, 0.3, 6, lt < 2.6 and math.pi or 0, lt < 2.6 and P.lookUp() or talkP(t, P.shrug()))
		place(kid, 1, 0.3, 4.5, yawTo(1, 0.5), lt > 4 and {ra = 150, re = 140, nx = 20} or P.idle(t))
		if lt < 2.6 then
			cam.CFrame = shot(V(5, 3, 0), V(0, 30, 23.7), V(5, 4, 1), V(0, 32, 23.7), lt / 2.6)
		else
			cam.CFrame = closeMove(broOld, 5, 4, 0.2, 0.2, (lt - 2.6) / 3.5)
		end
	end,
}
