-- Épisode : les maisons qui déménagent la nuit (client, cadrage vertical 9:16)
local chloe, papa, baker = get("Chloe"), get("Papa"), get("Baker")
local home, wand, tied, rod, fish = get("Home"), get("Wander"), get("Tied"), get("Rod"), get("Fish")
local cars = {}
for i = 1, 4 do cars[i] = get("Car" .. i) end
local forest = get("Forest")
local gface, tface = {}, {}
for _, p in ipairs(forest:GetChildren()) do if p.Name == "GEye" or p.Name == "GPupil" or p.Name == "GMouth" then gface[#gface + 1] = p end end
for _, p in ipairs(tied:GetChildren()) do if p.Name == "TEye" or p.Name == "TPupil" or p.Name == "TMouth" then tface[#tface + 1] = p end end
local door = home:FindFirstChild("Door")
local PI = math.pi
local HOMEV = C(-2, 0.5, 22)
local HOMEF = C(400, 0.3, 300)
local function setT(list, tr) for _, p in ipairs(list) do p.Transparency = tr end end
local function brightNight()
	night()
	Lighting.OutdoorAmbient = RGB(110, 118, 165); Lighting.Ambient = RGB(90, 92, 125); Lighting.Brightness = 2.6
	cc.Brightness = 0.06
end
function RESET(t, i)
	day()
	for _, m in ipairs({chloe, papa, baker}) do hide(m) end
	home:PivotTo(HIDE); wand:PivotTo(HIDE); tied:PivotTo(HIDE); rod:PivotTo(HIDE); fish:PivotTo(HIDE)
	for _, c in ipairs(cars) do c:PivotTo(HIDE) end
	setT(gface, 1); setT(tface, 1)
	door.Transparency = 0
end
SCENES = {
	function(lt, t) -- les maisons déménagent toutes seules, la nuit
		brightNight()
		local x = lerp(46, 14, lt / 5.9)
		local bob = 0.4 * math.sin(t * 3)
		home:PivotTo(C(x, 0.6 + bob, 0) * A(0, 0, R(2 * math.sin(t * 2))))
		wand:PivotTo(C(x - 30, 0.6 - bob, 0) * A(0, 0, R(-2 * math.sin(t * 2))))
		cam.CFrame = CFrame.lookAt(V(x - 4, 30, -12), V(x - 6, 6, 1))
	end,
	function(lt, t) -- lundi : à côté de la boulangerie, pratique
		home:PivotTo(HOMEV)
		if lt < 2.6 then
			place(chloe, -2, 0.5, 13.2, 0, lt < 1.4 and P.wave(t) or P.idle(t))
			cam.CFrame = closeMove(chloe, 4.4, 3.4, 0.2, 0.3, lt / 2.6)
		else
			place(chloe, -11, 0.5, 12.4, yawTo(-1, 0.3), P.point())
			place(baker, -20, 0.5, 13.2, 0, P.wave(t))
			cam.CFrame = shot(V(-9, 10, -17), V(-10, 9, 15), V(-9, 9.5, -14), V(-10, 9, 15), (lt - 2.6) / 4.1)
		end
	end,
	function(lt, t) -- mardi : au bord de la mer ; papa pêche depuis la fenêtre
		if lt < 2.6 then
			home:PivotTo(C(300, 0.4, 14))
			cam.CFrame = shot(V(300, 9, -30), V(300, 8, 14), V(300, 9, -24), V(300, 8, 14), lt / 2.6)
		else
			local l = lt - 2.6
			place(papa, 340, 0.8, 1.7, 0, {la = 70, ra = 70, nx = -5})
			local up = l > 2.6 and math.min(1, (l - 2.6) / 0.6) or 0
			rod:PivotTo(C(340.2, 4.9, -0.3) * A(0, R(-40), 0) * A(R(12 + 18 * up), 0, 0))
			if l > 2.6 then
				local k = math.min(1, (l - 2.6) / 1.2)
				fish:PivotTo(C(343.6, 1 + 4 * math.sin(k * PI) * 0.8 + 2 * k, -4.5) * A(R(60 * math.sin(t * 12)), R(40), 0))
			end
			cam.CFrame = shot(V(336.4, 5.6, -7.6), V(341.2, 5.2, -1.6), V(336.8, 5.5, -6.6), V(341.2, 5.2, -1.6), l / 4.3)
		end
	end,
	function(lt, t) -- mercredi : en haut de la colline ; une heure pour descendre
		home:PivotTo(C(-300, 20, 2))
		if lt < 2.6 then
			cam.CFrame = shot(V(-300, 24, -84), V(-300, 22, 0), V(-300, 25, -76), V(-300, 22, 0), lt / 2.6)
		else
			local k = (lt - 2.6) / 3.5
			local z = lerp(-44, -60, k)
			place(chloe, -300, 20 * (z + 65) / 40, z, 0, walkP(t * 0.6, 0.6, {nx = 15}))
			cam.CFrame = CFrame.lookAt(V(-303.6, 5.4, -83), V(-301.8, 5.6, -64))
		end
	end,
	function(lt, t) -- jeudi : au milieu du rond-point
		home:PivotTo(C(0, 0.6, 300))
		for i, c in ipairs(cars) do
			local a = t * 0.9 + i * PI / 2
			c:PivotTo(C(17 * math.sin(a), 0.2, 300 + 17 * math.cos(a)) * A(0, a + PI / 2, 0))
		end
		if lt < 3.4 then
			cam.CFrame = shot(V(0, 30, 258), V(0, 4, 300), V(0, 26, 264), V(0, 4, 300), lt / 3.4)
		else
			place(papa, -1.1, 0.6, 291.6, 0, P.shrug())
			place(chloe, 1.1, 0.6, 291.4, 0, P.shrug())
			cam.CFrame = CFrame.lookAt(V(0, 4.3, 285.6), V(0, 3.6, 292))
		end
	end,
	function(lt, t) -- papa a une idée : il attache la maison à un arbre
		home:PivotTo(C(0, 0.5, -300)); tied:PivotTo(C(0, 0.5, -300))
		if lt < 2.8 then
			place(papa, 0, 0.5, -308.6, 0, lt < 1.2 and P.idle(t) or {ra = 160, re = 20, nx = -8})
			cam.CFrame = closeMove(papa, 4.4, 3.3, -0.2, 0.3, lt / 2.8)
		else
			place(papa, 9.2, 0.5, -302.6, yawTo(1, 0.3), {la = 120, ra = 120, le = 40, re = 40, wx = -10 * math.abs(math.sin(t * 4))})
			cam.CFrame = shot(V(13.4, 7, -320), V(13.4, 7, -300), V(13.4, 7, -317), V(13.4, 7, -300), (lt - 2.8) / 4.4)
		end
	end,
	function(lt, t) -- vendredi soir : on dort tranquilles
		brightNight()
		home:PivotTo(C(0, 0.5, -300)); tied:PivotTo(C(0, 0.5, -300))
		if lt < 3 then
			cam.CFrame = shot(V(7, 12, -348), V(7, 8, -300), V(7, 11, -342), V(7, 8, -300), lt / 3)
		else
			cam.CFrame = CFrame.lookAt(V(16.4, 7.6, -306.5), V(16.6, 7.4, -300))
		end
	end,
	function(lt, t) -- samedi matin, papa ouvre la porte, tout fier
		home:PivotTo(HOMEF); tied:PivotTo(HOMEF)
		door.Transparency = 1
		place(papa, 400, 0.3, 292.3, 0, lt < 1.2 and P.idle(t) or P.cheer(t))
		cam.CFrame = closeMove(papa, 4.6, 3.6, 0, 0.4, lt / 4.8)
	end,
	function(lt, t) -- au milieu d'une forêt immense
		home:PivotTo(HOMEF); tied:PivotTo(HOMEF)
		door.Transparency = 1
		place(papa, 399, 0.3, 291.6, 0, P.scared(t))
		place(chloe, 401.2, 0.3, 291.4, 0, P.scared(t + 1))
		cam.CFrame = shot(V(400, 4.6, 285.4), V(400, 4.2, 292), V(400, 24, 248), V(400, 32, 300), lt / 3.6)
	end,
	function(lt, t) -- l'arbre était rentré chez lui, avec la maison
		home:PivotTo(HOMEF); tied:PivotTo(HOMEF)
		setT(tface, 0)
		if lt < 3.4 then
			cam.CFrame = shot(V(414.5, 7, 272), V(414.5, 7, 300), V(414.5, 7, 276), V(414.5, 7, 300), lt / 3.4)
		else
			cam.CFrame = shot(V(418.4, 5.4, 293), V(418.4, 4.9, 298.8), V(418.4, 5.2, 294.2), V(418.4, 4.9, 298.8), (lt - 3.4) / 3)
		end
	end,
	function(lt, t) -- on habite chez ses parents, et ils sont très grands
		home:PivotTo(HOMEF); tied:PivotTo(HOMEF)
		setT(tface, 0); setT(gface, 0)
		door.Transparency = 1
		if lt < 2.2 then
			place(papa, 399, 0.3, 291.6, 0, P.lookUp())
			place(chloe, 401.2, 0.3, 291.4, 0, {nx = -30, ra = 150, re = 20})
			cam.CFrame = CFrame.lookAt(V(400, 4.4, 285.4), V(400, 4.4, 292))
		else
			local blink = lt > 5.0 and lt < 5.25
			for _, p in ipairs(gface) do if p.Name == "GPupil" then p.Transparency = blink and 1 or 0 end end
			cam.CFrame = shot(V(384, 8, 299), V(368, 30, 302), V(381, 12, 299.5), V(367, 32, 302), (lt - 2.2) / 2.4)
		end
	end,
}
