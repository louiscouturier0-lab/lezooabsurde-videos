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
