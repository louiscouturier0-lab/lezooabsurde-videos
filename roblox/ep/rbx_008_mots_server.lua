-- Épisode : chaque mot coûte un euro
street(F, 0, -40, 200, {})
local sq = folder("Square")
part(sq, "Plaza", V(90, 0.3, 50), C(0, 0.15, 5), RGB(215, 205, 185), M.Cobblestone)
for i = -1, 1, 2 do tree(sq, i * 30, 22, 1) end
-- grand tableau des tarifs
part(sq, "BoardPole1", V(0.6, 6, 0.6), C(-6, 3, 22), RGB(50, 50, 60), M.Metal)
part(sq, "BoardPole2", V(0.6, 6, 0.6), C(6, 3, 22), RGB(50, 50, 60), M.Metal)
sign(sq, "Tarifs", V(14, 9, 0.4), C(0, 9.5, 22), RGB(250, 245, 225), "TARIF DES MOTS\n\nBonjour ......... 1 €\nMerci ............ 1 €\nJe t'aime ........ 3 €", RGB(40, 40, 60))
sign(sq, "Rule", V(10, 2.4, 0.3), C(0, 15.2, 21.9), RGB(200, 40, 40), "1 MOT = 1 €", RGB(255, 255, 255))
-- panneau « chanter »
sign(F, "SingSign", V(9, 4, 0.3), C(0, -300, 0), RGB(60, 140, 80), "CHANTER :\nGRATUIT", RGB(255, 255, 255))
-- boulangerie (x = 150)
local bk = room(F, C(150, 0, 0), 26, 18, 12, RGB(250, 225, 190), RGB(170, 120, 80), {name = "Bakery", bright = 1.6})
sign(bk, "BakName", V(10, 2, 0.3), C(150, 9.5, 8.6), RGB(150, 90, 50), "BOULANGERIE", RGB(255, 240, 200))
part(bk, "Counter", V(14, 3.4, 2.5), C(150, 1.9, 3), RGB(140, 95, 60), M.Wood)
for k = -2, 2 do
	part(bk, "Baguette", V(3, 0.5, 0.5), C(150 + k * 2.4, 3.9, 3) * A(0, R(10 * k), 0), RGB(215, 160, 80))
end
for k = -1, 1 do part(bk, "Shelf", V(12, 0.3, 1.5), C(150, 3 + k * 2.4 + 2.4, 8.2), RGB(120, 80, 50), M.Wood) end
for k = -2, 2 do for j = 0, 2 do part(bk, "Bread", V(1.6, 0.8, 1), C(150 + k * 2.4, 3.6 + j * 2.4 + 0.2, 8.2), RGB(200, 140, 70)) end end
-- terrain de foot (x = -150)
local fo = folder("Foot")
part(fo, "Pitch", V(60, 0.3, 40), C(-150, 0.15, 5), RGB(70, 160, 70), M.Grass)
part(fo, "LineMid", V(0.4, 0.32, 40), C(-150, 0.17, 5), RGB(250, 250, 250))
part(fo, "GoalBar", V(10, 0.6, 0.6), C(-150, 6, 24), RGB(250, 250, 250))
part(fo, "GoalL", V(0.6, 6, 0.6), C(-155, 3, 24), RGB(250, 250, 250))
part(fo, "GoalR", V(0.6, 6, 0.6), C(-145, 3, 24), RGB(250, 250, 250))
ball(fo, "Ball", V(1.2, 1.2, 1.2), C(-147, 0.9, 6), RGB(250, 250, 250))
-- salon de mamie (x = 300)
local lv = room(F, C(300, 0, 0), 30, 20, 13, RGB(235, 210, 225), RGB(150, 100, 70), {name = "Living", bright = 1.6})
part(lv, "Sofa", V(9, 2, 3.5), C(296, 1.4, 7), RGB(160, 60, 80), M.Fabric)
part(lv, "SofaBack", V(9, 3, 1), C(296, 3, 8.8), RGB(160, 60, 80), M.Fabric)
part(lv, "Fridge", V(4, 9, 3.5), C(309, 4.7, 7.5), RGB(245, 245, 250), M.SmoothPlastic)
part(lv, "FridgeHandle", V(0.3, 2.5, 0.3), C(307.6, 6, 5.6), RGB(160, 160, 170), M.Metal)
part(lv, "FridgeLine", V(4, 0.1, 0.1), C(309, 6.8, 5.74), RGB(180, 180, 190))
part(lv, "Rug", V(12, 0.1, 8), C(300, 0.45, 2), RGB(200, 150, 80), M.Fabric)
part(lv, "DoorL", V(4, 7, 0.4), C(287, 3.7, 9.6), RGB(110, 70, 40), M.Wood)
sign(lv, "Frame", V(4, 3, 0.2), C(300, 8, 9.6), RGB(255, 250, 235), "MAMIE\n& PAPI\n1974", RGB(120, 60, 80))
-- facture + compteur
sign(F, "Bill", V(6, 8, 0.2), C(0, -300, 0), RGB(255, 255, 255), "FACTURE DE MOTS\n\nDécembre\n\nTOTAL :\n3 000 000 €", RGB(200, 30, 30))
sign(F, "Counter", V(2.4, 1.4, 0.6), C(0, -300, 0), RGB(30, 30, 35), "0 €", RGB(120, 255, 120), Enum.Font.Code)
-- le chat
local cat = model("Cat")
part(cat, "Body", V(1.4, 1.2, 2.4), C(0, 0.9, 0), RGB(240, 150, 60))
part(cat, "Head", V(1.3, 1.2, 1.1), C(0, 1.7, -1.3), RGB(240, 150, 60))
for _, sx in ipairs({-1, 1}) do
	wedge(cat, "Ear", V(0.2, 0.5, 0.4), C(sx * 0.4, 2.5, -1.3), RGB(240, 150, 60))
	ball(cat, "Eye", V(0.22, 0.22, 0.1), C(sx * 0.3, 1.85, -1.87), RGB(30, 120, 40))
end
part(cat, "Tail", V(0.3, 0.3, 1.8), C(0, 1.6, 1.6) * A(R(-40), 0, 0), RGB(240, 150, 60))
cat.WorldPivot = CFrame.new(); cat:PivotTo(C(0, -300, 0))

------------------------------------------------------------------ personnages
makeChar("Jade", {kid = true, torso = RGB(70, 170, 120), legs = RGB(60, 60, 110), hair = RGB(90, 50, 25), style = "tails"})
makeChar("Mamie", {torso = RGB(170, 80, 130), legs = RGB(90, 60, 90), hair = RGB(240, 240, 240), style = "bun", glasses = RGB(60, 40, 40), longSleeves = true, scale = 0.95})
makeChar("Baker", {torso = RGB(245, 245, 245), legs = RGB(60, 60, 70), hair = RGB(60, 40, 30), hat = {kind = "chef", color = RGB(250, 250, 250)}, mustache = RGB(60, 40, 30), apron = RGB(230, 230, 230)})
makeChar("Client", {torso = RGB(220, 140, 60), legs = RGB(50, 60, 90), hair = RGB(30, 30, 30), style = "short"})
makeChar("Ref", {torso = RGB(25, 25, 25), legs = RGB(25, 25, 25), hair = RGB(40, 30, 20), style = "bald", mustache = RGB(40, 30, 20)})
makeChar("Postman", {torso = RGB(250, 210, 60), legs = RGB(40, 60, 120), hair = RGB(120, 70, 40), hat = {kind = "cap", color = RGB(40, 60, 120)}})
makeChar("Ctrl1", {torso = RGB(110, 110, 120), legs = RGB(70, 70, 80), hair = RGB(30, 30, 30), tie = RGB(30, 30, 30), hat = {kind = "cap", color = RGB(70, 70, 80)}, longSleeves = true, glasses = RGB(20, 20, 20)})
makeChar("Ctrl2", {torso = RGB(110, 110, 120), legs = RGB(70, 70, 80), hair = RGB(150, 100, 50), tie = RGB(30, 30, 30), hat = {kind = "cap", color = RGB(70, 70, 80)}, longSleeves = true, mustache = RGB(150, 100, 50)})
makeChar("Mayor", {torso = RGB(40, 40, 60), legs = RGB(40, 40, 60), hair = RGB(200, 200, 200), hat = {kind = "top", color = RGB(20, 20, 25)}, tie = RGB(200, 30, 30), longSleeves = true, belly = true, mustache = RGB(200, 200, 200)})
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(250, 200, 60), RGB(90, 150, 220), RGB(240, 150, 60), RGB(170, 110, 200)}
for i = 1, 6 do
	makeChar("X" .. i, {kid = i % 3 == 0, torso = cols[i], legs = RGB(50, 50, 80), hair = ({RGB(40, 30, 20), RGB(200, 150, 70), RGB(120, 60, 30), RGB(230, 230, 230)})[i % 4 + 1], style = ({"short", "long", "spiky", "bun", "curly", "short"})[i], skin = i % 3 == 1 and RGB(150, 100, 70) or nil, hat = i == 5 and {kind = "beret", color = RGB(30, 30, 40)} or nil})
end
