-- Épisode : chaque mot coûte un euro (client)
local jade, mamie, baker, client, ref, postman = get("Jade"), get("Mamie"), get("Baker"), get("Client"), get("Ref"), get("Postman")
local ctrl1, ctrl2, mayor = get("Ctrl1"), get("Ctrl2"), get("Mayor")
local xs = {}
for i = 1, 6 do xs[i] = get("X" .. i) end
local singSign, bill, counter, cat = get("SingSign"), get("Bill"), get("Counter"), get("Cat")
local ALL = {jade, mamie, baker, client, ref, postman, ctrl1, ctrl2, mayor}
function RESET(t, i)
	day()
	for _, m in ipairs(ALL) do hide(m) end
	for _, m in ipairs(xs) do hide(m) end
	singSign.CFrame = HIDE; bill.CFrame = HIDE; counter.CFrame = HIDE
	cat:PivotTo(HIDE)
	text(singSign, "CHANTER :\nGRATUIT")
end
-- foule muette sur la place : chacun son geste
local GEST = {
	function(t) return P.wave(t) end,
	function(t) return P.shrug() end,
	function(t) return P.dance(t) end,
	function(t) return {la = 90, ra = 90, le = 100, re = 100, nx = -10 + 10 * math.sin(t * 6)} end,
	function(t) return P.point() end,
	function(t) return P.dance(t + 1) end,
}
local function crowd(t, fn)
	for k, m in ipairs(xs) do
		local x = -7.5 + (k - 1) * 3
		local z = 4 + (k % 2) * 2.5
		place(m, x, 0.3, z, math.pi + R((k - 3.5) * 6), fn and fn(t, k) or GEST[k](t))
	end
end
local function counterOn(m, val)
	counter.CFrame = m.RightHand.CFrame * C(0, -0.4, -0.9) * A(R(-20), math.pi, 0)
	text(counter, val .. " €")
end
SCENES = {
	function(lt, t) -- chaque mot coûte un euro : le tableau
		if lt < 2.6 then
			cam.CFrame = shot(V(0, 16, 6), V(0, 15.2, 22), V(0, 15, 10), V(0, 15.2, 22), lt / 2.6)
		else
			cam.CFrame = shot(V(-2, 11, 10), V(-1, 10.5, 22), V(1.5, 9, 12), V(1, 8.5, 22), (lt - 2.6) / 5.3)
		end
	end,
	function(lt, t) -- personne ne parle : signes, grimaces, danse
		crowd(t)
		if lt < 2.8 then
			cam.CFrame = shot(V(-4, 4, -9), V(-3, 3.5, 5), V(-1, 4.2, -7), V(-1, 3.5, 5), lt / 2.8)
		else
			cam.CFrame = shot(V(1, 4, -7), V(2, 3.5, 5), V(4, 4.2, -9), V(3, 3.5, 5), (lt - 2.8) / 2.7)
		end
	end,
	function(lt, t) -- boulangerie : on montre la baguette ; foot : sourcils
		if lt < 3.2 then
			place(baker, 150, 0.4, 5.6, 0, P.shrug())
			place(client, 151.2, 0.4, 0.4, math.pi, {ra = 100 + 5 * math.sin(t * 8), re = 0})
			cam.CFrame = shot(V(146, 6, -6), V(150, 4.5, 3), V(147.5, 5.5, -3.5), V(150, 4.5, 3), lt / 3.2)
		else
			place(ref, -150, 0.3, 4, 0, {nx = -8 + 6 * math.sin(t * 14), la = 10, ra = 10})
			local h = headOf(ref)
			cam.CFrame = CFrame.lookAt(h + V(0, 0.25, -lerp(4, 2.6, ease((lt - 3.2) / 2.5))), h + V(0, 0.2, 0)) * shake(lt, 0.01)
		end
	end,
	function(lt, t) -- moi c'est Jade ; mamie ne s'est jamais tue
		place(jade, 298, 0.4, 2, 0, P.idle(t))
		place(mamie, 300.3, 0.4, 3, 0, talkP(t, P.shrug()))
		if lt < 2.2 then
			cam.CFrame = closeMove(jade, 4.2, 3.2, 0.25, 0.2, lt / 2.2)
		else
			cam.CFrame = closeMove(mamie, 4.5, 3.4, -0.2, 0.3, (lt - 2.2) / 2.3)
		end
	end,
	function(lt, t) -- au facteur, au chat, au frigo... facture
		if lt < 1.6 then
			place(postman, 288.5, 0.4, 5.5, yawTo(2, -1), P.idle(t))
			place(mamie, 290.5, 0.4, 4.5, yawTo(-2, 1), talkP(t, P.shrug()))
			cam.CFrame = CFrame.lookAt(V(289.5, 5, -3.5), V(289.5, 4.5, 5))
		elseif lt < 3 then
			cat:PivotTo(C(300, 0.45, 1) * A(0, R(20), 0))
			place(mamie, 302, 0.4, 3.5, yawTo(-2, -2.5), talkP(t, {ra = 40, la = 40, nx = 20}))
			cam.CFrame = CFrame.lookAt(V(300.4, 3.8, -4.5), V(301, 2.4, 2.2))
		elseif lt < 4.3 then
			place(mamie, 307.8, 0.4, 3.2, yawTo(1.2, 1), talkP(t, P.shrug()))
			cam.CFrame = CFrame.lookAt(V(306, 5.6, -4), V(308.5, 5, 5))
		else
			bill.CFrame = C(300, 6, 6) * A(0, math.pi, 0)
			cam.CFrame = shot(V(300, 6, -2), V(300, 6, 6), V(300, 6, 1.2), V(300, 6, 6), (lt - 4.3) / 2.4) * shake(lt, 0.03)
		end
	end,
	function(lt, t) -- deux contrôleurs, un compteur : cling cling
		local z = lerp(-6, 0, clamp(lt / 2.5, 0, 1))
		place(ctrl1, 298.8, 0.4, z, math.pi, lt < 2.5 and walkP(t, 1, {ra = 60, re = 40}) or {ra = 60, re = 40})
		place(ctrl2, 301.2, 0.4, z - 0.5, math.pi, lt < 2.5 and walkP(t, 1) or P.idle(t))
		counterOn(ctrl1, tostring(math.floor(lt * 3)))
		if lt < 3 then
			cam.CFrame = shot(V(300, 5, 8), V(300, 4.5, -4), V(300, 5, 7), V(300, 4.5, -2), lt / 3)
		else
			local c = counter.Position
			cam.CFrame = shot(c + V(0.6, 0.6, -3.2), c, c + V(0.3, 0.3, -2.2), c, (lt - 3) / 3)
		end
	end,
	function(lt, t) -- bonjour, cling ; asseyez-vous ; un petit café
		place(ctrl1, 298.8, 0.4, 0, math.pi, {ra = 60, re = 40})
		place(ctrl2, 301.2, 0.4, -0.5, math.pi, P.idle(t))
		place(mamie, 300, 0.4, 3.4, 0, talkP(t, lt < 2 and P.wave(t) or P.shrug()))
		local n = lt < 1.6 and 1 or (lt < 3.8 and 3 or 6)
		counterOn(ctrl1, tostring(n))
		if lt < 2 then
			cam.CFrame = closeMove(mamie, 5, 4, 0.35, 0.3, lt / 2)
		elseif lt < 3.8 then
			local c = counter.Position
			cam.CFrame = CFrame.lookAt(c + V(-0.5, 0.4, 2.4), c) * shake(lt, 0.02)
		else
			cam.CFrame = shot(V(305, 6, 7), V(300, 4, 1), V(304, 5.5, 6), V(300, 4, 1.5), (lt - 3.8) / 2.8)
		end
	end,
	function(lt, t) -- une idée géniale : elle chante
		place(mamie, 300, 0.4, 3.4, 0, lt < 1.6 and {ra = 150, re = 120, nx = -10} or P.sing(t))
		if lt > 1.5 and lt < 1.8 then flash.BackgroundTransparency = 0.6 end
		cam.CFrame = closeMove(mamie, 5, 3.2, 0, 0.4, lt / 4)
	end,
	function(lt, t) -- chanter, c'est gratuit
		singSign.CFrame = C(0, 6, 14) * A(0, math.pi, 0)
		cam.CFrame = shot(V(0, 6, 4), V(0, 6, 14), V(0, 6, 7), V(0, 6, 14), lt / 2.9)
	end,
	function(lt, t) -- toute la ville chante : comédie musicale
		if lt < 2.6 then
			place(mamie, 300, 0.4, 3.4, 0, P.sing(t))
			place(ctrl1, 298.6, 0.4, 0.6, yawTo(1.4, 2.8), P.sing(t + 0.5))
			place(ctrl2, 301.4, 0.4, 0.4, yawTo(-1.4, 3), P.sing(t + 1))
			counterOn(ctrl1, "0")
			cam.CFrame = shot(V(300, 5, -6), V(300, 4.5, 2), V(300, 5.5, -9), V(300, 4.5, 2), lt / 2.6)
		else
			crowd(t, function(tt, k) return k % 2 == 0 and P.sing(tt + k) or P.dance(tt + k) end)
			place(mamie, 0, 0.3, 8.5, math.pi, P.sing(t))
			cam.CFrame = shot(V(0, 5, -7), V(0, 4, 6), V(0, 9, -15), V(0, 4, 6), (lt - 2.6) / 4.6)
		end
	end,
	function(lt, t) -- le maire rend les chansons payantes ; mamie siffle
		singSign.CFrame = C(0, 6, 14) * A(0, math.pi, 0)
		text(singSign, "CHANSONS :\n2 € LA NOTE")
		if lt < 2.8 then
			place(mayor, 0, 0.3, 10, 0, P.point())
			cam.CFrame = shot(V(-1, 6, 2), V(0, 5.5, 13), V(-0.5, 5.6, 4), V(0, 5.5, 13), lt / 2.8)
		else
			place(mamie, 0, 0.3, 8, 0, {nx = -15, ra = 30, la = 30, laz = 10, raz = 10, ny = 10 * math.sin(t * 3)})
			cam.CFrame = closeMove(mamie, 4.2, 3, 0.25, 0.3, (lt - 2.8) / 2.8)
		end
	end,
}
