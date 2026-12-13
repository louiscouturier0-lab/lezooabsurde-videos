-- Épisode : il est toujours 15h12
street(F, 0, -40, 200, {})
local sq = folder("Square")
part(sq, "Plaza", V(90, 0.3, 50), C(0, 0.15, 5), RGB(215, 205, 185), M.Cobblestone)
-- la tour de l'horloge
local tw = folder("Tower", sq)
part(tw, "Base", V(12, 40, 12), C(0, 20, 30), RGB(225, 210, 180), M.Brick)
part(tw, "Top", V(14, 2, 14), C(0, 41, 30), RGB(150, 70, 60), M.Slate)
wedge(tw, "RoofA", V(14, 8, 7), C(0, 46, 26.5), RGB(150, 70, 60), M.Slate)
wedge(tw, "RoofB", V(14, 8, 7), C(0, 46, 33.5) * A(0, math.pi, 0), RGB(150, 70, 60), M.Slate)
part(tw, "Door", V(4, 7, 0.4), C(0, 3.5, 23.8), RGB(110, 70, 40), M.Wood)
cyl(tw, "Face", 0.4, 9.5, C(0, 32, 23.7) * A(R(90), 0, 0), RGB(250, 248, 235))
cyl(tw, "Rim", 0.3, 10.3, C(0, 32, 23.85) * A(R(90), 0, 0), RGB(60, 50, 40), M.Metal)
for k = 0, 11 do
	local a = k * math.pi / 6
	part(tw, "Tick", V(0.3, k % 3 == 0 and 1.2 or 0.6, 0.1), C(0, 32, 23.45) * A(0, 0, -a) * C(0, 4, 0), RGB(30, 30, 30))
end
part(F, "MinuteHand", V(0.35, 4, 0.12), C(0, -300, 0), RGB(20, 20, 20), M.Metal)
part(F, "HourHand", V(0.5, 2.6, 0.12), C(0, -300, 0), RGB(20, 20, 20), M.Metal)
ball(F, "HandPin", V(0.6, 0.6, 0.3), C(0, 32, 23.3), RGB(200, 170, 60), M.Metal)
sign(sq, "SquareSign", V(10, 2, 0.3), C(0, 9, 23.6), RGB(40, 60, 110), "PLACE DE L'HEURE DU GOÛTER", RGB(255, 230, 120))
for i = -1, 1, 2 do tree(sq, i * 30, 20, 1) end
for i = 1, 3 do part(sq, "Bench" .. i, V(5, 1.2, 1.5), C(-20 + i * 10, 0.9, 2), RGB(120, 80, 50), M.Wood) end
-- la classe (x = 300)
local cl = room(F, C(300, 0, 0), 30, 24, 13, RGB(250, 235, 190), RGB(170, 120, 80), {name = "Class", bright = 1.6})
sign(cl, "Board", V(14, 6, 0.3), C(300, 6.5, 11.6), RGB(40, 70, 50), "CE2\n\nSortie : 16h30\n(jamais)", RGB(255, 255, 255))
cyl(cl, "CFace", 0.3, 3.6, C(310, 9.5, 11.6) * A(R(90), 0, 0), RGB(250, 250, 245))
part(F, "CMin", V(0.2, 1.5, 0.08), C(0, -300, 0), RGB(20, 20, 20))
part(F, "CHour", V(0.3, 1.0, 0.08), C(0, -300, 0), RGB(20, 20, 20))
for _, dx in ipairs({-8, 0, 8}) do
	for _, dz in ipairs({-6, 1}) do
		part(cl, "Desk", V(5, 0.4, 3), C(300 + dx, 2.8, dz), RGB(200, 160, 100), M.Wood)
		part(cl, "DeskLeg", V(4.6, 2.6, 0.3), C(300 + dx, 1.3, dz + 1.3), RGB(80, 80, 90), M.Metal)
		part(cl, "Chair", V(2.4, 1.6, 2.4), C(300 + dx, 0.8, dz - 2.6), RGB(60, 120, 200))
	end
end
sign(cl, "Calendar", V(4, 4, 0.2), C(291, 7.5, 11.6), RGB(255, 255, 255), "ANNÉE\nDE CE2 :\n\n347e", RGB(200, 30, 30))
-- dans la tour : les engrenages (x = -300)
local ti = room(F, C(-300, 0, 0), 26, 16, 24, RGB(120, 100, 80), RGB(100, 80, 60), {name = "TowerIn", wallMat = M.Brick, bright = 1})
local gearCols = {RGB(200, 160, 60), RGB(170, 130, 50), RGB(210, 170, 80)}
local gp = {{-305, 14, 6, 9}, {-297.5, 16, 6, 6.5}, {-300, 8, 6, 7}}
for i, g in ipairs(gp) do
	local m = model("Gear" .. i)
	cyl(m, "Disc", 1, g[4], C(0, 0, 0) * A(R(90), 0, 0), gearCols[i], M.Metal)
	for k = 0, 9 do part(m, "Tooth", V(0.9, 1.2, 1), C(0, 0, 0) * A(0, 0, k * math.pi / 5) * C(0, g[4] / 2 + 0.4, 0), gearCols[i], M.Metal) end
	cyl(m, "Axle", 2, 1, C(0, 0, 0) * A(R(90), 0, 0), RGB(80, 80, 90), M.Metal)
	m.WorldPivot = CFrame.new(); m:PivotTo(C(g[1], g[2], g[3]))
end
ball(F, "Gum", V(1.6, 1.4, 1.2), C(-301.5, 12.4, 5), RGB(255, 120, 190))
for i = 0, 6 do part(ti, "Step", V(5, 1, 2.5), C(-309, 0.5 + i * 1.6, -4 + i * 1.6), RGB(130, 90, 60), M.WoodPlanks) end
-- props
part(F, "Toolbox", V(2, 1.2, 1), C(0, -300, 0), RGB(210, 40, 40), M.Metal)
for i = 1, 5 do part(F, "Snack" .. i, V(1, 0.5, 0.7), C(0, -300, 0), RGB(200, 140, 70)) end
local dog = model("Dog")
part(dog, "Body", V(2.2, 1.8, 3.6), C(0, 2, 0), RGB(190, 130, 70))
part(dog, "Head", V(1.8, 1.8, 1.8), C(0, 3.2, -2.2), RGB(190, 130, 70))
part(dog, "Snout", V(1, 0.8, 0.8), C(0, 2.9, -3.4), RGB(230, 190, 140))
ball(dog, "Nose", V(0.4, 0.3, 0.3), C(0, 3.2, -3.85), RGB(20, 20, 20))
for _, sx in ipairs({-1, 1}) do
	part(dog, "Ear", V(0.4, 1.2, 0.8), C(sx * 1.0, 3.3, -2.0), RGB(120, 80, 40))
	ball(dog, "Eye", V(0.3, 0.3, 0.2), C(sx * 0.45, 3.5, -3.1), RGB(20, 20, 20))
	for _, sz in ipairs({-1.2, 1.2}) do part(dog, "Leg", V(0.5, 1.2, 0.5), C(sx * 0.7, 0.6, sz), RGB(190, 130, 70)) end
end
part(dog, "Tail", V(0.3, 0.3, 1.4), C(0, 2.6, 2.3) * A(R(30), 0, 0), RGB(190, 130, 70))
dog.WorldPivot = CFrame.new(); dog:PivotTo(C(0, -300, 0))

------------------------------------------------------------------ personnages
makeChar("Kid", {kid = true, torso = RGB(150, 90, 200), legs = RGB(60, 60, 110), hair = RGB(240, 200, 90), style = "tails"})
makeChar("Teacher", {torso = RGB(90, 160, 200), legs = RGB(60, 60, 80), hair = RGB(110, 60, 30), style = "long", longSleeves = true})
makeChar("TeacherOld", {torso = RGB(90, 160, 200), legs = RGB(60, 60, 80), hair = RGB(245, 245, 245), style = "bun", glasses = RGB(40, 40, 40), longSleeves = true})
makeChar("Bro", {kid = true, scale = 0.7, torso = RGB(240, 90, 60), legs = RGB(50, 80, 140), hair = RGB(240, 200, 90), hat = {kind = "cap", color = RGB(40, 120, 220)}})
makeChar("BroOld", {torso = RGB(240, 90, 60), legs = RGB(50, 80, 140), hair = RGB(200, 200, 200), hat = {kind = "cap", color = RGB(40, 120, 220)}, beard = RGB(200, 200, 205), longBeard = true, belly = true})
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(250, 200, 60), RGB(90, 150, 220), RGB(240, 150, 60)}
for i = 1, 5 do
	makeChar("K" .. i, {kid = true, torso = cols[i], legs = RGB(50, 50, 80), hair = ({RGB(40, 30, 20), RGB(200, 150, 70), RGB(120, 60, 30)})[i % 3 + 1], style = ({"short", "long", "spiky", "bun", "curly"})[i], skin = i % 3 == 0 and RGB(150, 100, 70) or nil})
end
