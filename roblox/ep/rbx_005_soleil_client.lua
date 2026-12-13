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
