-- Épisode : le fantôme qui a peur des humains (client)
local louna, teacher = get("Louna"), get("Teacher")
local ks = {}
for i = 1, 3 do ks[i] = get("K" .. i) end
local ghost, door, torch, snack, book, copy, glow = get("Ghost"), get("Door13"), get("Torch"), get("Snack"), get("Book"), get("Copy"), get("WinGlow")
local DOORC = C(0, 4.0, -23.3)
function RESET(t, i)
	if i >= 10 then day() else night(); Lighting.OutdoorAmbient = RGB(55, 60, 95) end
	for _, m in ipairs({louna, teacher}) do hide(m) end
	for _, m in ipairs(ks) do hide(m) end
	ghost:PivotTo(HIDE); torch.CFrame = HIDE; snack.CFrame = HIDE; book.CFrame = HIDE; copy.CFrame = HIDE
	door.CFrame = DOORC
	glow.Transparency = 0
end
local function openDoor(k) door.CFrame = C(-2, 4.0, -23.3) * A(0, R(-100 * k), 0) * C(2, 0, 0) end
local function torchOn(m) torch.CFrame = m.RightHand.CFrame * C(0, -0.3, -0.6) * A(R(-90), 0, 0) * A(R(90), 0, 0) end
local function torchFwd(m) torch.CFrame = CFrame.lookAt(m.RightHand.Position + m.UpperTorso.CFrame.LookVector * 0.6, m.RightHand.Position + m.UpperTorso.CFrame.LookVector * 5) end
local function ghostAt(x, y, z, yaw, t, shiver)
	local bob = math.sin(t * 2.2) * 0.25
	local sh = shiver and C(math.sin(t * 50) * 0.08, 0, 0) or CFrame.new()
	ghost:PivotTo(C(x, y + bob, z) * A(0, yaw or 0, 0) * sh)
end
SCENES = {
	function(lt, t) -- la maison n°13, personne n'y entre
		cam.CFrame = shot(V(0, 7, -52), V(0, 9, -16), V(0, 8, -36), V(0, 10, -16), lt / 5.6)
	end,
	function(lt, t) -- chaînes, portes qui grincent, hou hou
		glow.Transparency = (math.floor(lt * 4) % 2 == 0) and 0 or 0.7
		if lt < 3.2 then
			door.CFrame = C(-2, 4.0, -23.3) * A(0, R(-25 * (0.5 + 0.5 * math.sin(lt * 2))), 0) * C(2, 0, 0)
			cam.CFrame = shot(V(1.5, 4.5, -31), V(0, 4, -23), V(0.8, 4.3, -29), V(0, 4, -23), lt / 3.2)
		else
			cam.CFrame = shot(V(-5, 11.5, -32), V(-5, 11.5, -23), V(-5, 11.5, -29), V(-5, 11.5, -23), (lt - 3.2) / 3.2) * shake(lt, 0.03)
		end
	end,
	function(lt, t) -- moi c'est Louna
		place(louna, 0, 0.5, -31, math.pi, {ra = 60, re = 40})
		torchFwd(louna)
		louna:PivotTo(C(0, 0.5 + rig(louna).H, -31) * A(0, 0, 0)); pose(louna, {ra = 60, re = 40, nx = -5})
		torchFwd(louna)
		cam.CFrame = closeMove(louna, 4.5, 3.2, 0.3, 0.25, lt / 4.4)
	end,
	function(lt, t) -- courage, lampe, goûter : j'entre
		local z = lerp(-34, -24.5, clamp(lt / 3.6, 0, 1))
		louna:PivotTo(C(0, 0.5 + rig(louna).H, z) * A(0, math.pi, 0)); pose(louna, lt < 3.6 and walkP(t, 0.8, {ra = 60}) or {ra = 60, re = 30})
		torchFwd(louna)
		snack.CFrame = louna.LeftHand.CFrame * C(0, -0.4, 0)
		openDoor(clamp((lt - 3.2) / 1.2, 0, 1))
		cam.CFrame = CFrame.lookAt(V(4, 5, lerp(-40, -33, lt / 5.1)), V(0, 3.5, -23))
	end,
	function(lt, t) -- un drap blanc au-dessus du canapé... il se retourne
		local turn = ease((lt - 3.6) / 1.2)
		ghostAt(300, 6, 5.5, lerp(math.pi, 0, turn), t)
		if lt < 3.6 then
			place(louna, 299, 0.4, -4, math.pi, {ra = 70, re = 10, nx = -10})
			torchFwd(louna)
			cam.CFrame = shot(V(296, 4.5, -8), V(300, 5.5, 5), V(297.5, 5, -5), V(300, 6, 5), lt / 3.6)
		else
			local h = ghost.Body.Position
			cam.CFrame = shot(h + V(0, 0.3, -7), h, h + V(0, 0.2, -5), h, (lt - 3.6) / 3.3)
		end
	end,
	function(lt, t) -- on a hurlé tous les deux
		ghostAt(300, 6, 5.5, 0, t, true)
		place(louna, 299, 0.4, -1, math.pi, P.scared(t))
		if lt < 1.8 then
			cam.CFrame = CFrame.lookAt(V(300, 5, -2), ghost.Body.Position) * shake(lt, 0.08)
		else
			local h = headOf(louna)
			cam.CFrame = CFrame.lookAt(h + V(0.5, 0.2, 3.5), h) * shake(lt, 0.06)
		end
	end,
	function(lt, t) -- caché derrière les rideaux : ne me fais pas de mal
		local k = clamp(lt / 1.5, 0, 1)
		ghostAt(lerp(300, 311.6, ease(k)), lerp(6, 5, k), lerp(5.5, 8.2, k), 0, t, true)
		if lt < 1.5 then
			cam.CFrame = CFrame.lookAt(V(304, 5.5, -6), V(306, 5.5, 6))
		else
			ghost:PivotTo(C(311.6, 5, 7.6) * C(math.sin(t * 50) * 0.08, 0, 0))
			cam.CFrame = shot(V(311.6, 5.5, 0), V(311.6, 5.2, 8), V(311.6, 5.3, 2.5), V(311.6, 5.2, 8), (lt - 1.5) / 4.7)
		end
	end,
	function(lt, t) -- un fantôme qui a peur ; les chaînes, c'est pour fermer sa porte
		if lt < 2.4 then
			ghostAt(311.6, 5, 6.2, yawTo(-1, -1), t)
			place(louna, 309, 0.4, 2.5, yawTo(2, 3), {ra = 70, re = 10})
			torchFwd(louna)
			cam.CFrame = CFrame.lookAt(V(306, 5.5, -3), V(310.5, 4.8, 5))
		else
			ghostAt(289.5, 5.2, 0, -math.pi / 2, t)
			cam.CFrame = shot(V(292, 5, -4), V(287.5, 4.2, 2), V(291, 4.8, -2.5), V(287.5, 4.2, 2), (lt - 2.4) / 2.9)
		end
	end,
	function(lt, t) -- amis : les devoirs, très fort en histoire, il l'a vécue
		place(louna, 299, 0.4, -1.8, 0, {la = 60, ra = 60, le = 40, re = 40, nx = 15})
		louna:PivotTo(C(299, 0.4 + rig(louna).H, -1.8) * A(0, math.pi, 0)); pose(louna, {la = 60, ra = 60, le = 40, re = 40, nx = 15})
		ghostAt(301.5, 5.4, 3.2, R(15), t)
		book.CFrame = C(300, 3.6, 1) * A(R(-70), 0, 0) * A(0, 0, 0)
		book.CFrame = C(300, 4.2, 0.4) * A(R(25), math.pi, 0)
		if lt < 3.6 then
			cam.CFrame = shot(V(296, 6.5, 7), V(300.5, 4, 0.5), V(297.5, 6, 6), V(300.5, 4, 0.5), lt / 3.6)
		else
			cam.CFrame = CFrame.lookAt(V(299.4, 5.4, 3.6), V(300, 4.2, 0.4))
			cam.CFrame = shot(V(303, 6.5, 6), V(300, 4.2, 0.4), V(301.8, 5.8, 4), V(300, 4.4, 0.4), (lt - 3.6) / 3.2)
		end
	end,
	function(lt, t) -- la maîtresse : vingt sur vingt
		for k, m in ipairs(ks) do place(m, -306 + k * 4, 0.4, -4, 0, P.idle(t + k)) end
		place(louna, -296, 0.4, -4, 0, P.cheer(t))
		place(teacher, -300, 0.4, 2, math.pi, {ra = 90, re = 10})
		teacher:PivotTo(C(-300, 0.4 + rig(teacher).H, 0)); pose(teacher, {ra = 90, re = 10})
		copy.CFrame = teacher.RightHand.CFrame * C(0, -0.4, -1.2) * A(0, 0, 0)
		copy.CFrame = C(teacher.RightHand.Position + V(0, 0.3, -0.6))
		cam.CFrame = shot(V(-300, 5.5, -8), V(-300, 4.8, 0), V(-300, 5, -5), V(-300, 4.8, -0.6), lt / 4.8)
	end,
	function(lt, t) -- elle veut rencontrer mon prof particulier
		teacher:PivotTo(C(-300, 0.4 + rig(teacher).H, 0)); pose(teacher, talkP(t, P.shrug()))
		cam.CFrame = closeMove(teacher, 4.2, 3.2, 0.2, 0.3, lt / 3.2)
	end,
}
