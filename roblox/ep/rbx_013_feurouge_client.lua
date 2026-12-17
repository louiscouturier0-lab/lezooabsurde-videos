-- Épisode : le feu rouge qui dure trois semaines (client, cadrage vertical 9:16)
local lina, robert, mayor, bride, groom = get("Lina"), get("Robert"), get("Mayor"), get("Bride"), get("Groom")
local baker, teacher, pupil, hairM = get("Baker"), get("Teacher"), get("Pupil"), get("Hair")
local xs = {}
for i = 1, 4 do xs[i] = get("X" .. i) end
local sigN, sigS = get("SigN"), get("SigS")
local days, plaque, tent, ribbon, bag = get("Days"), get("Plaque"), get("Tent"), get("Ribbon"), get("Baguette")
local PLQ = plaque.CFrame
local ALL = {lina, robert, mayor, bride, groom, baker, teacher, pupil, hairM, xs[1], xs[2], xs[3], xs[4]}
local function lights(m, red)
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA("BasePart") then
			if p.Name:sub(1, 3) == "Red" then
				p.Material = red and Enum.Material.Neon or Enum.Material.SmoothPlastic
				p.Color = red and RGB(255, 45, 45) or RGB(40, 16, 16)
			elseif p.Name:sub(1, 5) == "Green" then
				p.Material = red and Enum.Material.SmoothPlastic or Enum.Material.Neon
				p.Color = red and RGB(14, 30, 18) or RGB(60, 255, 110)
			end
		end
	end
end
local function sig(red) lights(sigN, red); lights(sigS, red) end
function RESET(t, i)
	day()
	for _, m in ipairs(ALL) do hide(m) end
	tent:PivotTo(HIDE); ribbon:PivotTo(HIDE); bag:PivotTo(HIDE)
	plaque.CFrame = i >= 6 and PLQ or HIDE
	sig(true)
	text(days, "JOUR\n1")
	text(sigS.Label, "ROUGE\n=\n3\nSEMAINES")
end
local PI = math.pi
-- la file d'attente au bord du trottoir sud (tout le monde regarde la rue = +Z)
local function queue(t, p)
	place(lina, 12, 0.5, -9.2, PI, p or P.idle(t))
	place(xs[1], 9.8, 0.5, -9.8, PI, P.idle(t + 1))
	place(xs[2], 14.2, 0.5, -9.6, PI, P.idle(t + 2))
	place(robert, 16.4, 0.5, -10, PI, P.idle(t + 3))
end
local function daysShot(lt, d) cam.CFrame = shot(V(5.5, 2.9, -6), V(5.5, 2.7, -11), V(5.5, 2.8, -7), V(5.5, 2.7, -11), lt / d) end
local function stallShot(x, lt, d) cam.CFrame = shot(V(x + 0.6, 7, -1.5), V(x, 7, -12.6), V(x, 7, -2.6), V(x, 7, -12.6), lt / d) end
SCENES = {
	function(lt, t) -- un seul feu rouge, rouge trois semaines
		sig(true)
		if lt < 4.2 then
			cam.CFrame = shot(V(8.6, 7.7, -7), V(8.6, 7.7, 8.4), V(8.6, 7.7, -3), V(8.6, 7.7, 8.4), lt / 4.2)
		else
			cam.CFrame = shot(V(8.6, 5.6, 2.4), V(8.6, 5.4, 8.4), V(8.6, 5.5, 3.2), V(8.6, 5.4, 8.4), (lt - 4.2) / 3)
		end
	end,
	function(lt, t) -- moi c'est Lina, du pain de l'autre côté
		sig(false)
		if lt < 3 then
			place(lina, 12, 0.5, -9.2, PI, lt < 1.6 and P.wave(t) or P.idle(t))
			cam.CFrame = closeMove(lina, 4.4, 3.4, 0.15, 0.3, lt / 3)
		else
			place(baker, 12, 0.5, 13.4, 0, P.wave(t))
			cam.CFrame = shot(V(12, 8.6, -1.5), V(12, 8.6, 14.6), V(12, 8.8, 0.5), V(12, 8.8, 14.6), (lt - 3) / 3)
		end
	end,
	function(lt, t) -- passé au rouge, tout le monde s'arrête
		if lt < 2.2 then
			sig(lt > 0.9)
			if lt > 0.9 and lt < 1.1 then flash.BackgroundTransparency = 0.6 end
			cam.CFrame = CFrame.lookAt(V(8.6, 9, 1.4), V(8.6, 9, 8.4))
		else
			sig(true)
			local k = clamp((lt - 2.2) / 0.8, 0, 1)
			local walking = k < 1
			local z = -11.5 + 2.3 * ease(k)
			place(lina, 12, 0.5, z, PI, walking and walkP(t, 1) or {la = 60, ra = 60, laz = 30, raz = 30, nx = -10})
			place(xs[1], 9.8, 0.5, z - 0.6, PI, walking and walkP(t + 0.4, 1) or P.shrug())
			place(xs[2], 14.2, 0.5, z - 0.4, PI, walking and walkP(t + 0.8, 1) or P.idle(t))
			place(robert, 16.4, 0.5, z - 0.8, PI, walking and walkP(t + 0.2, 1) or P.idle(t))
			cam.CFrame = CFrame.lookAt(V(13, 4.4, 2.8), V(13, 3.3, -9.5))
		end
	end,
	function(lt, t) -- jour 1 on attend ; jour 2 la tente de M. Robert
		sig(true)
		if lt < 3 then
			text(days, "JOUR\n1")
			queue(t)
			daysShot(lt, 3)
		else
			text(days, "JOUR\n2")
			local k = clamp((lt - 3.3) / 0.6, 0, 1)
			tent:PivotTo(C(21, 0.5 - 3.2 * (1 - ease(k)), -10.8))
			place(robert, 17.9, 0.5, -10, PI, k < 1 and P.hold() or P.cheer(t))
			cam.CFrame = shot(V(19.6, 4.4, 0.5), V(19.6, 3.5, -10.5), V(19.5, 4.3, -0.5), V(19.5, 3.5, -10.5), (lt - 3) / 4.2)
		end
	end,
	function(lt, t) -- une boulangerie, une école, un coiffeur
		sig(true)
		text(days, "JOUR\n8")
		place(baker, -2, 0.5, -13.3, PI, talkP(t, P.wave(t)))
		place(teacher, -10.8, 0.5, -13.3, PI, talkP(t, P.point()))
		place(pupil, -8.0, 0.5, -10.6, yawTo(-1, -0.6), P.idle(t))
		place(hairM, -18.6, 0.5, -13.3, PI, {ra = 120, re = 90 + 30 * math.sin(t * 12), la = 30})
		place(xs[3], -16.9, 0.5, -11.4, PI, P.idle(t))
		if lt < 2.6 then stallShot(-2, lt, 2.6)
		elseif lt < 5.2 then stallShot(-10, lt - 2.6, 2.6)
		else stallShot(-18, lt - 5.2, 2.7) end
	end,
	function(lt, t) -- le maire inaugure la place du Feu Rouge
		sig(true)
		place(mayor, 16.8, 0.5, -10.2, PI, lt < 4.4 and talkP(t, P.point()) or P.cheer(t))
		place(xs[1], 14.6, 0.5, -9.4, yawTo(1, -0.3), lt < 4.4 and P.idle(t) or P.cheer(t + 1))
		place(xs[4], 22.6, 0.5, -9.6, yawTo(-1, -0.3), lt < 4.4 and P.idle(t + 2) or P.cheer(t + 2))
		if lt < 4.4 then ribbon:PivotTo(C(19.6, 2.6, -10.6)) end
		if lt > 4.4 and lt < 4.6 then flash.BackgroundTransparency = 0.6 end
		if lt < 2.8 then
			cam.CFrame = closeMove(mayor, 4.2, 3.3, -0.2, 0.3, lt / 2.8)
		else
			cam.CFrame = shot(V(19.2, 5.2, -1.6), V(19.2, 4.6, -12), V(19.2, 5, -2.6), V(19.2, 4.6, -12), (lt - 2.8) / 3.2)
		end
	end,
	function(lt, t) -- deux voisins se marient sur le trottoir
		sig(true)
		local turn = lt > 3.2
		place(bride, 27.1, 0.5, -11.4, turn and -PI / 2 or PI, turn and {ra = 60, re = 40} or P.hold())
		place(groom, 28.9, 0.5, -11.4, turn and PI / 2 or PI, turn and {la = 60, le = 40} or P.idle(t))
		place(xs[2], 24.2, 0.5, -9.6, yawTo(1, -0.5), lt > 4.2 and P.cheer(t) or P.idle(t))
		cam.CFrame = shot(V(28, 5.4, -1.2), V(28, 4.9, -12), V(28, 5, -2.4), V(28, 4.7, -12), lt / 6.2)
	end,
	function(lt, t) -- jour 21 : le petit bonhomme passe au vert
		if lt < 2.6 then
			sig(true)
			text(days, "JOUR\n21")
			daysShot(lt, 2.6)
		else
			local green = lt > 4.4
			sig(not green)
			if lt > 4.4 and lt < 4.65 then flash.BackgroundTransparency = 0.5 end
			cam.CFrame = shot(V(8.6, 9, 0.6), V(8.6, 9, 8.4), V(8.6, 9, 1.6), V(8.6, 9, 8.4), (lt - 2.6) / 4)
		end
	end,
	function(lt, t) -- tout le monde court, on traverse, enfin !
		sig(false)
		local k = clamp(lt / 3.3, 0, 1)
		local run = k < 1
		local function runner(m, x, z1, off)
			local z = lerp(-9.5 - off, z1, ease(k))
			place(m, x, 0.4, z, PI, run and walkP(t + off, 1.8) or P.cheer(t + off))
		end
		runner(lina, 12, 6.2, 0)
		runner(xs[1], 10.2, 5.6, 0.6)
		runner(xs[2], 13.9, 5.2, 0.9)
		runner(robert, 9.6, 3.2, 1.6)
		runner(mayor, 14.6, 2.8, 1.3)
		runner(bride, 11.2, 1.6, 2)
		runner(groom, 12.9, 1.4, 2.2)
		cam.CFrame = CFrame.lookAt(V(12, 5.2, 14.2), V(12, 3.4, -2))
	end,
	function(lt, t) -- j'achète mon pain, je me retourne
		sig(true)
		place(baker, 12, 0.5, 13.4, 0, lt < 2.2 and {ra = 70, re = 20} or P.wave(t))
		if lt < 2.2 then
			place(lina, 12, 0.5, 10.6, PI, {ra = 70, re = 20})
			bag:PivotTo(C(12, 3.6, 12) * A(0, R(90), 0))
			cam.CFrame = CFrame.lookAt(V(18.6, 4.4, 12), V(12, 3.9, 12))
		else
			local k = ease((lt - 2.2) / 1)
			place(lina, 12, 0.5, 10.6, lerp(PI, 0, k), {ra = 40, re = 60})
			bag:PivotTo(lina.RightHand.CFrame * C(0, -0.2, -0.5) * A(R(60), 0, 0))
			cam.CFrame = CFrame.lookAt(V(12, 4.3, 6.4), V(12, 3.9, 10.6))
		end
	end,
	function(lt, t) -- le feu était rouge. Rendez-vous dans trois semaines.
		sig(true)
		if lt < 1.8 then
			place(lina, 12, 0.5, 10.6, 0, {ra = 40, re = 60, nx = 8})
			bag:PivotTo(lina.RightHand.CFrame * C(0, -0.2, -0.5) * A(R(60), 0, 0))
			cam.CFrame = closeMove(lina, 3.6, 2.9, 0, 0.25, lt / 1.8)
		elseif lt < 3.4 then
			cam.CFrame = shot(V(15.4, 10.3, -2.2), V(15.4, 10.3, -8.4), V(15.4, 10.3, -2.8), V(15.4, 10.3, -8.4), (lt - 1.8) / 1.6)
		else
			text(sigS.Label, "À DANS\n3\nSEMAINES")
			cam.CFrame = shot(V(15.4, 10.3, -2.8), V(15.4, 10.3, -8.4), V(15.4, 5.6, -3.2), V(15.4, 5.5, -8.4), (lt - 3.4) / 0.6)
		end
	end,
}
