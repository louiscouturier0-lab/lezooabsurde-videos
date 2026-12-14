-- Épisode : Josette TV (client)
local emma, josette, paul, viewer = get("Emma"), get("Josette"), get("Paul"), get("Viewer")
local screen, binoc, camm, phone, bag, lastS = get("Screen"), get("Binoc"), get("Camera"), get("Phone"), get("Baguette"), get("LastScreen")
local SCR = C(300, 5.6, 8.15)
function RESET(t, i)
	day()
	for _, m in ipairs({emma, josette, paul, viewer}) do hide(m) end
	binoc:PivotTo(HIDE); camm:PivotTo(HIDE); phone.CFrame = HIDE; bag.CFrame = HIDE
	screen.CFrame = SCR
	text(screen, "JOSETTE TV")
	text(lastS, "EN DIRECT\nchambre ?")
end
local function tvShot(lt, d, z0, z1) cam.CFrame = shot(V(300, 5.6, z0 or -1), V(300, 5.6, 8.2), V(300, 5.6, z1 or 2), V(300, 5.6, 8.2), lt / d) end
local function josetteWindow(t, p)
	place(josette, 150, 4.6, 1.2, 0, p)
	binoc:PivotTo(josette.Head.CFrame * C(0, 0.1, -0.85))
end
local function bedroom(t, lt)
	night()
	place(viewer, -300, 2.0, 2.5, 0, {})
	viewer:PivotTo(C(-300, 3.4, 3.2) * A(R(75), 0, 0)); pose(viewer, {la = 150, ra = 150, le = 60, re = 60, nx = 10})
	phone.CFrame = CFrame.lookAt(viewer.Head.Position + V(0, 1.6, -0.4), viewer.Head.Position)
end
SCENES = {
	function(lt, t) -- une seule chaîne : Josette
		place(emma, 300, 0.4, -2.5, math.pi, {})
		emma:PivotTo(C(300, 1.6 + 1.0, -4) * A(0, math.pi, 0)); pose(emma, P.sit())
		if lt < 2.4 then
			cam.CFrame = shot(V(300, 6, -9), V(300, 5, 8), V(300, 6, -7), V(300, 5.2, 8), lt / 2.4)
		else tvShot(lt - 2.4, 2.4) end
	end,
	function(lt, t) -- fenêtre, jumelles, caméra, jour et nuit
		josetteWindow(t, {la = 120, ra = 120, le = 90, re = 90})
		camm:PivotTo(C(150.8, 6.9, -0.9))
		if lt > 3 then night() end
		if lt < 3 then
			cam.CFrame = shot(V(150, 6, -14), V(150, 8.5, 0), V(150, 7.5, -9), V(150, 8.5, 0), lt / 3)
		else
			cam.CFrame = shot(V(148.6, 8.7, -5), V(150, 8.5, 0), V(149.2, 8.6, -3.6), V(150, 8.5, 0), (lt - 3) / 2.6)
		end
	end,
	function(lt, t) -- journal de 20 h : M. Paul, la baguette trop cuite
		text(screen, "JOURNAL DE 20H\n\nM. Paul a acheté\nune baguette\n(trop cuite)")
		if lt < 3 then
			tvShot(lt, 3, -1, 3)
		else
			place(paul, 0, 0.5, -50, 0, {ra = 50, re = 70, nx = 5})
			bag.CFrame = paul.RightHand.CFrame * C(0, -0.4, -0.4) * A(R(70), 0, 0)
			cam.CFrame = shot(V(-4, 5, -58), V(0, 3.5, -50), V(-2.5, 4.5, -55), V(0, 3.8, -50), (lt - 3) / 3)
		end
	end,
	function(lt, t) -- la météo : il fait gris chez les Martin
		text(screen, "MÉTÉO\n\nIl fait gris\nchez les Martin")
		if lt < 1.6 then tvShot(lt, 1.6, 0, 2)
		else cam.CFrame = shot(V(4, 6, -46), V(6, 14, -20), V(4, 5, -42), V(6, 16, -20), (lt - 1.6) / 2) end
	end,
	function(lt, t) -- moi c'est Emma ; le programme, c'était moi
		emma:PivotTo(C(300, 1.6 + 1.0, -4) * A(0, math.pi, 0)); pose(emma, P.sit())
		if lt < 2.4 then
			cam.CFrame = closeMove(emma, 4.2, 3.2, 0.2, 0.3, lt / 2.4)
		else
			emma:PivotTo(C(300, 1.6 + 1.0, -4) * A(0, math.pi, 0)); pose(emma, P.sit())
			text(screen, "EN DIRECT\n\nEMMA")
			cam.CFrame = shot(V(298, 6.5, -8), V(300, 5.6, 8), V(299, 6, -6), V(300, 5.6, 8), (lt - 2.4) / 3)
		end
	end,
	function(lt, t) -- les dents, la chaussette, moi qui regarde la télé
		emma:PivotTo(C(300, 1.6 + 1.0, -4) * A(0, math.pi, 0)); pose(emma, P.sit())
		local s = lt < 1.7 and "EN DIRECT\nEmma se brosse\nles dents" or (lt < 3.3 and "EN DIRECT\nEmma cherche\nsa chaussette" or "EN DIRECT\nEmma regarde\nla télé")
		text(screen, s)
		if lt < 3.3 then tvShot(lt, 3.3, 0, 2.5)
		else cam.CFrame = shot(V(300, 5.5, -10), V(300, 5, 8), V(300, 6, -12), V(300, 5, 8), (lt - 3.3) / 1.6) end
	end,
	function(lt, t) -- je vais sonner chez Josette
		dusk()
		local z = lerp(-12, -2, clamp(lt / 2.2, 0, 1))
		emma:PivotTo(C(147.3, 0.3 + rig(emma).H, z) * A(0, math.pi, 0)); pose(emma, lt < 2.2 and walkP(t, 1) or {ra = 90, re = 10})
		cam.CFrame = CFrame.lookAt(V(151, 4.5, -14), V(146.5, 3.5, -1))
	end,
	function(lt, t) -- elle m'a ouvert : des centaines d'écrans
		place(josette, -150, 0.4, 1, 0, P.armsOut())
		place(emma, -150, 0.4, -4, math.pi, P.lookUp())
		emma:PivotTo(C(-150, 0.4 + rig(emma).H, -4) * A(0, math.pi, 0)); pose(emma, P.lookUp())
		josette:PivotTo(C(-147, 0.4 + rig(josette).H, 1)); pose(josette, P.armsOut())
		cam.CFrame = shot(V(-150, 4, -10), V(-150, 6, 8), V(-150, 7, -12), V(-150, 7, 8), lt / 5.6)
	end,
	function(lt, t) -- le dernier écran : une chambre inconnue
		if lt < 2.4 then
			cam.CFrame = shot(V(-139, 3.5, 3), V(-137.4, 2.4, 8.6), V(-137.4, 2.4, 6.4), V(-137.4, 2.4, 8.6), lt / 2.4)
			if lt > 2.1 then flash.BackgroundTransparency = 0.3 end
		else
			bedroom(t, lt)
			cam.CFrame = shot(V(-303, 8, -2), V(-300, 3.5, 3), V(-301.5, 6.5, 0), V(-300, 3.5, 3.5), (lt - 2.4) / 3.3)
		end
	end,
	function(lt, t) -- celui-là, c'est mon préféré
		if lt < 3.4 then
			josette:PivotTo(C(-147, 0.4 + rig(josette).H, 1)); pose(josette, talkP(t, {ra = 40, la = 40}))
			cam.CFrame = closeMove(josette, 4.4, 3.2, -0.25, 0.3, lt / 3.4)
		else
			bedroom(t, lt)
			local h = viewer.Head.Position
			cam.CFrame = CFrame.lookAt(h + V(1.6, 2.6, -1.2), h)
		end
	end,
	function(lt, t) -- abonne-toi : Josette ne filme jamais ses abonnés
		josette:PivotTo(C(-147, 0.4 + rig(josette).H, 1)); pose(josette, P.wave(t))
		text(lastS, "ABONNE-\nTOI")
		if lt < 2.6 then
			cam.CFrame = shot(V(-137.4, 2.5, 6.4), V(-137.4, 2.4, 8.6), V(-137.4, 2.5, 7), V(-137.4, 2.4, 8.6), lt / 2.6)
		else
			cam.CFrame = closeMove(josette, 4, 3.4, 0.2, 0.3, (lt - 2.6) / 3.1)
		end
	end,
}
