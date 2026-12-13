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
