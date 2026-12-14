-- Épisode : l'escargot champion
street(F, 0, -40, 240, {})
local rc = folder("Race")
-- ligne de départ / arrivée (damier en travers de la route, à x = 0)
for k = -6, 6 do
	for j = 0, 1 do
		part(rc, "Check", V(1, 0.24, 1), C(j - 0.5, 0.13, -40 + k), (k + j) % 2 == 0 and RGB(250, 250, 250) or RGB(20, 20, 20))
	end
end
part(rc, "PoleN", V(0.6, 12, 0.6), C(0, 6, -32.5), RGB(60, 60, 70), M.Metal)
part(rc, "PoleS", V(0.6, 12, 0.6), C(0, 6, -47.5), RGB(60, 60, 70), M.Metal)
sign(rc, "BannerA", V(14.6, 3, 0.3), C(0, 11, -40) * A(0, math.pi / 2, 0), RGB(220, 50, 50), "GRANDE COURSE\nDÉPART - ARRIVÉE", RGB(255, 255, 255))
sign(rc, "BannerB", V(14.6, 3, 0.3), C(0.3, 11, -40) * A(0, -math.pi / 2, 0), RGB(220, 50, 50), "ARRIVÉE", RGB(255, 255, 255))
-- barrières du public (côté nord)
for x = -30, 30, 6 do part(rc, "Barrier", V(5.6, 2, 0.3), C(x, 1.5, -34.5), RGB(240, 240, 245), M.Metal) end
-- podium (x = 20)
part(rc, "Pod1", V(4, 2, 4), C(20, 1.5, -40), RGB(240, 200, 60))
part(rc, "Pod2", V(4, 1.2, 4), C(24, 1.1, -40), RGB(200, 200, 210))
sign(rc, "PodSign", V(3.6, 1.2, 0.2), C(20, 1.6, -42.1), RGB(240, 200, 60), "1", RGB(120, 80, 10))
-- trophées de la mairie (x = 300)
local mr = room(F, C(300, 0, 0), 30, 18, 13, RGB(240, 230, 200), RGB(150, 100, 70), {name = "Mairie", bright = 1.6})
sign(mr, "Wall", V(14, 3, 0.3), C(300, 10, 8.6), RGB(40, 60, 110), "GÉRARD : 43 VICTOIRES", RGB(255, 225, 120))
for row = 0, 2 do
	part(mr, "Shelf", V(24, 0.3, 1.6), C(300, 1.8 + row * 2.6, 7.6), RGB(120, 80, 50), M.Wood)
	for k = -5, 5 do
		local x = 300 + k * 2.1
		part(mr, "CupBase", V(0.8, 0.3, 0.8), C(x, 2.1 + row * 2.6, 7.6), RGB(200, 160, 40), M.Metal)
		part(mr, "CupStem", V(0.25, 0.8, 0.25), C(x, 2.6 + row * 2.6, 7.6), RGB(230, 190, 50), M.Metal)
		cyl(mr, "CupBowl", 0.9, 1.0, C(x, 3.4 + row * 2.6, 7.6), RGB(240, 200, 60), M.Metal)
	end
end
-- jardin d'entraînement (x = -200)
local gd = folder("Garden")
part(gd, "Lawn", V(40, 0.3, 30), C(-200, 0.15, 0), RGB(90, 170, 80), M.Grass)
for x = -219, -181, 2 do part(gd, "Fence", V(0.4, 2.4, 0.4), C(x, 1.2, 14), RGB(250, 250, 250), M.Wood) end
part(gd, "FenceRail", V(40, 0.3, 0.3), C(-200, 1.8, 14), RGB(250, 250, 250), M.Wood)
for i = 0, 5 do part(gd, "Step", V(6, 1, 2), C(-185, 0.5 + i, 6 - i * 2), RGB(190, 180, 170), M.Concrete) end
tableP(gd, C(-210, 0.3, 4), 5, 3)
cyl(gd, "Bowl", 0.8, 2, C(-210, 3.8, 4), RGB(250, 250, 250))
cyl(gd, "Spinach", 0.3, 1.8, C(-210, 4.25, 4), RGB(40, 120, 40), M.Grass)
house(gd, C(-200, 0.3, 26), WALLS[3], ROOFS[2], {})
-- l'escargot (modèle mobile)
local function snail(name, scale)
	local m = model(name)
	local s = scale
	part(m, "Body", V(1.2, 0.6, 3.4) * s, C(0, 0.3 * s, 0), RGB(200, 190, 150))
	part(m, "Neck", V(1, 1.2, 0.9) * s, C(0, 0.9 * s, -1.4 * s), RGB(200, 190, 150))
	for _, sx in ipairs({-1, 1}) do
		part(m, "Stalk", V(0.18, 1.2, 0.18) * s, C(sx * 0.3 * s, 1.9 * s, -1.5 * s) * A(0, 0, R(-sx * 15)), RGB(200, 190, 150))
		ball(m, "EyeBall", V(0.45, 0.45, 0.45) * s, C(sx * 0.45 * s, 2.5 * s, -1.5 * s), RGB(250, 250, 250))
		ball(m, "Pupil", V(0.2, 0.2, 0.12) * s, C(sx * 0.45 * s, 2.5 * s, -1.72 * s), RGB(20, 20, 20))
	end
	ball(m, "Shell", V(1.1, 2.6, 2.6) * s, C(0, 1.6 * s, 0.5 * s), RGB(170, 100, 50))
	cyl(m, "Spiral", 1.15, 1.4, C(0, 1.6 * s, 0.5 * s) * A(0, 0, R(90)) * A(0, 0, R(90)), RGB(120, 70, 30))
	m.WorldPivot = CFrame.new(); m:PivotTo(C(0, -300, 0))
	return m
end
snail("Gerard", 1.6)
-- coquille seule (pour la fin) + coupe à tenir
local sh = model("ShellM")
ball(sh, "Shell", V(1.6, 3.8, 3.8), C(0, 0, 0), RGB(170, 100, 50))
cyl(sh, "Spiral", 1.7, 2, C(0, 0, 0) * A(0, 0, R(90)) * A(0, 0, R(90)), RGB(120, 70, 30))
sh.WorldPivot = CFrame.new(); sh:PivotTo(C(0, -300, 0))
local cup = model("Cup")
part(cup, "Base", V(0.9, 0.3, 0.9), C(0, -0.8, 0), RGB(200, 160, 40), M.Metal)
part(cup, "Stem", V(0.3, 0.8, 0.3), C(0, -0.3, 0), RGB(230, 190, 50), M.Metal)
cyl(cup, "Bowl", 1.1, 1.3, C(0, 0.5, 0), RGB(250, 210, 60), M.Metal)
cup.WorldPivot = CFrame.new(); cup:PivotTo(C(0, -300, 0))

------------------------------------------------------------------ personnages
makeChar("Manon", {kid = true, torso = RGB(240, 80, 90), legs = RGB(40, 40, 60), hair = RGB(60, 35, 20), style = "bun"})
makeChar("Mayor", {torso = RGB(40, 40, 60), legs = RGB(40, 40, 60), hair = RGB(200, 200, 200), hat = {kind = "top", color = RGB(20, 20, 25)}, tie = RGB(30, 70, 200), longSleeves = true, belly = true, mustache = RGB(200, 200, 200)})
local bk = makeChar("Baker", {torso = RGB(245, 245, 245), legs = RGB(60, 60, 70), hair = RGB(60, 40, 30), hat = {kind = "chef", color = RGB(250, 250, 250)}, mustache = RGB(60, 40, 30), apron = RGB(230, 230, 230)})
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(250, 200, 60), RGB(90, 150, 220), RGB(240, 150, 60), RGB(170, 110, 200)}
for i = 1, 6 do
	makeChar("X" .. i, {kid = i % 3 == 0, torso = cols[i], legs = RGB(50, 50, 80), hair = ({RGB(40, 30, 20), RGB(200, 150, 70), RGB(120, 60, 30), RGB(230, 230, 230)})[i % 4 + 1], style = ({"short", "long", "spiky", "bun", "curly", "short"})[i], skin = i % 3 == 1 and RGB(150, 100, 70) or nil})
end
