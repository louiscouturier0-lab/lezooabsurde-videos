-- Épisode : les maisons qui déménagent la nuit (tourné en vertical 9:16)
-- 1) le village (rue z = 0) avec la boulangerie au nord (x = -12)
street(F, 0, 0, 168, {skipN = function(x) return math.abs(x + 24) < 2 or math.abs(x) < 2 end, skipS = function(x) return math.abs(x + 12) < 2 end, lit = true})
for _, d in ipairs(F:GetDescendants()) do
	if d:IsA("BasePart") and (d.Name == "Pole" or d.Name == "Bulb") and math.abs(d.Position.X + 8) < 30 then d:Destroy() end
end
house(F, C(-20, 0.5, 22), RGB(250, 225, 170), RGB(150, 80, 50), {name = "Bakery", door = RGB(160, 90, 40)})
sign(F, "BakerySign", V(3.4, 3.6, 0.3), C(-20, 9.6, 14.6), RGB(140, 70, 30), "PAIN\nCHAUD", RGB(255, 235, 170))
-- une autre maison qui part en balade la nuit
local wand = house(F, C(0, 0.5, 0), RGB(208, 223, 245), RGB(91, 107, 191), {name = "Wander", lit = true})
setPivot(wand, C(0, 0.5, 0)); wand:PivotTo(C(0, -300, 0))
-- 2) notre maison (modèle mobile, pivot = milieu du sol, porte vers -Z)
local home = house(F, C(0, 0, 0), RGB(250, 200, 215), RGB(70, 110, 190), {name = "Home", lit = true, door = RGB(60, 120, 180), shut = RGB(255, 255, 255)})
setPivot(home, C(0, 0, 0)); home:PivotTo(C(0, -300, 0))
-- 3) la mer (x = 300) : plage, eau, et la fenêtre de la cuisine (x = 340)
part(F, "Sand", V(140, 0.4, 40), C(320, 0.2, 10), RGB(235, 215, 160), M.Sand)
local sea = part(F, "Sea", V(160, 1, 140), C(320, 0.1, -80), RGB(40, 120, 190), M.SmoothPlastic)
sea.Transparency = 0.1; sea.Reflectance = 0.15
local kf = folder("Kitchen")
local KW = RGB(250, 200, 215)
part(kf, "WallL", V(8, 14, 0.8), C(335, 7, 0), KW, M.Concrete)
part(kf, "WallR", V(8, 14, 0.8), C(345, 7, 0), KW, M.Concrete)
part(kf, "WallB", V(2, 4.2, 0.8), C(340, 2.1, 0), KW, M.Concrete)
part(kf, "WallT", V(2, 6.8, 0.8), C(340, 10.6, 0), KW, M.Concrete)
part(kf, "Sill", V(2.8, 0.3, 1.2), C(340, 4.25, -0.4), RGB(255, 255, 255))
for _, sx in ipairs({-1, 1}) do part(kf, "Shutter", V(1.1, 3.4, 0.2), C(340 + sx * 1.6, 5.9, -0.55), RGB(255, 255, 255), M.Wood) end
part(kf, "InFloor", V(8, 0.4, 8), C(340, 0.6, 4.4), RGB(150, 100, 70), M.WoodPlanks)
part(kf, "InBack", V(8, 12, 0.4), C(340, 6, 8.2), RGB(250, 240, 190))
for _, sx in ipairs({-1, 1}) do part(kf, "InSide", V(0.4, 12, 8), C(340 + sx * 4, 6, 4.2), RGB(250, 240, 190)) end
part(kf, "Pan", V(1.6, 0.2, 1.6), C(338.6, 6.6, 8), RGB(60, 60, 65), M.Metal)
local kl = part(kf, "KLamp", V(1, 0.3, 1), C(340, 11.6, 4), RGB(255, 240, 210), M.Neon)
light(kl, RGB(255, 235, 205), 2, 14)
local rod = model("Rod")
part(rod, "Stick", V(0.15, 0.15, 7), C(0, 0, -3.5), RGB(90, 60, 40), M.Wood)
part(rod, "Line", V(0.05, 4.2, 0.05), C(0, -2.1, -7), RGB(240, 240, 240))
rod.WorldPivot = CFrame.new(); rod:PivotTo(C(0, -300, 0))
local fish = model("Fish")
ball(fish, "Body", V(0.6, 0.9, 1.8), C(0, 0, 0), RGB(250, 150, 40))
wedge(fish, "Tail", V(0.15, 0.9, 0.7), C(0, 0, 1.1), RGB(250, 120, 30))
ball(fish, "Eye", V(0.25, 0.25, 0.25), C(0.22, 0.15, -0.55), RGB(20, 20, 20))
fish.WorldPivot = CFrame.new(); fish:PivotTo(C(0, -300, 0))
-- 4) la colline (x = -300) : plateau + rampe vers -Z, panneau de l'école en bas
cyl(F, "Hill", 20, 50, C(-300, 10, 0), RGB(80, 160, 70), M.Grass)
wedge(F, "Ramp", V(10, 20, 40), C(-300, 10, -45), RGB(80, 160, 70), M.Grass)
tree(F, -318, 8, 1.2); tree(F, -284, 12, 1)
sign(F, "SchoolSign", V(3.2, 4, 0.3), C(-305.2, 5.2, -70), RGB(60, 110, 190), "ÉCOLE\n1 HEURE\nÀ PIED", RGB(255, 255, 255))
part(F, "SchoolLeg", V(0.3, 3.4, 0.3), C(-305.2, 1.7, -69.8), RGB(110, 80, 50), M.Wood)
-- 5) le rond-point (x = 0, z = 300) avec des voitures
cyl(F, "RingRoad", 0.2, 46, C(0, 0.1, 300), RGB(60, 62, 70), M.Asphalt)
cyl(F, "Island", 0.6, 24, C(0, 0.3, 300), RGB(90, 170, 80), M.Grass)
local CARC = {RGB(220, 50, 50), RGB(60, 120, 220), RGB(250, 200, 40), RGB(60, 170, 90)}
for i = 1, 4 do
	local car = model("Car" .. i)
	part(car, "Body", V(2.4, 1.2, 4.4), C(0, 0.9, 0), CARC[i])
	part(car, "Cabin", V(2.2, 1, 2.4), C(0, 2, 0.3), RGB(180, 220, 250), M.Glass)
	for _, w in ipairs({{-1.2, -1.4}, {1.2, -1.4}, {-1.2, 1.4}, {1.2, 1.4}}) do part(car, "Wheel", V(0.4, 0.9, 0.9), C(w[1], 0.45, w[2]), RGB(25, 25, 25)) end
	car.WorldPivot = CFrame.new(); car:PivotTo(C(0, -300, 0))
end
-- 6) le pré (x = 0, z = -300) : l'arbre et la corde, déplacés avec la maison (pivot = pivot de la maison)
local tied = model("Tied")
part(tied, "Trunk", V(2.4, 10, 2.4), C(18, 5, 0), RGB(100, 70, 45), M.Wood)
ball(tied, "Leaves", V(13, 12, 13), C(18, 14, 0), RGB(60, 130, 60), M.Grass)
part(tied, "Rope", V(9.2, 0.45, 0.45), C(12.6, 7, 0), RGB(190, 150, 90), M.Fabric)
part(tied, "Knot", V(1.2, 1.2, 2.8), C(17.6, 7, 0), RGB(190, 150, 90), M.Fabric)
local te = {}
for _, sx in ipairs({-1, 1}) do
	te[#te + 1] = ball(tied, "TEye", V(0.9, 0.9, 0.5), C(18 + sx * 0.55, 4.8, -1.25), RGB(255, 255, 255))
	te[#te + 1] = ball(tied, "TPupil", V(0.4, 0.4, 0.3), C(18 + sx * 0.55, 4.8, -1.5), RGB(20, 20, 20))
end
te[#te + 1] = part(tied, "TMouth", V(0.9, 0.2, 0.2), C(18, 3.9, -1.25), RGB(40, 25, 15))
tied.WorldPivot = CFrame.new(); tied:PivotTo(C(0, -300, 0))
-- 7) la forêt immense (x = 400, z = 300) : arbres géants, pas d'arbre devant la maison (côté -Z)
local fo = folder("Forest")
part(fo, "Moss", V(200, 0.3, 200), C(400, 0.15, 320), RGB(60, 120, 60), M.Grass)
local function giant(x, z, eyes, faceTo)
	part(fo, "GTrunk", V(10, 70, 10), C(x, 35, z), RGB(95, 65, 40), M.Wood)
	ball(fo, "GLeaves", V(56, 40, 56), C(x, 80, z), RGB(45, 110, 50), M.Grass)
	if eyes then
		local cf = CFrame.lookAt(V(x, 0, z), V(faceTo.X, 0, faceTo.Z))
		for _, sx in ipairs({-1, 1}) do
			ball(fo, "GEye", V(4.2, 4.2, 2), cf * C(sx * 2.4, 34, -5), RGB(255, 255, 255))
			ball(fo, "GPupil", V(2, 2, 1.2), cf * C(sx * 2.4, 33.6, -5.9), RGB(20, 20, 20))
		end
		part(fo, "GMouth", V(4, 0.6, 0.6), cf * C(0, 28.5, -5.1), RGB(50, 30, 20))
	end
end
giant(362, 302, true, V(400, 0, 300))
giant(440, 304, true, V(400, 0, 300))
giant(400, 352, true, V(400, 0, 300))
giant(372, 338, false); giant(430, 345, false); giant(452, 330, false); giant(350, 330, false)
giant(344, 270, false); giant(458, 270, false)
for k = 0, 16 do
	local bx, bz = 360 + (k * 37) % 90, 270 + (k * 53) % 90
	if not (bx > 384 and bx < 432 and bz < 312) then ball(fo, "Bush", V(5, 4, 5), C(bx, 1.5, bz), RGB(50, 120, 55), M.Grass) end
end

------------------------------------------------------------------ personnages
makeChar("Chloe", {kid = true, torso = RGB(230, 60, 80), legs = RGB(40, 50, 110), hair = RGB(240, 200, 100), style = "curly"})
makeChar("Papa", {torso = RGB(70, 130, 90), legs = RGB(60, 60, 80), hair = RGB(80, 50, 30), beard = RGB(80, 50, 30), glasses = RGB(60, 60, 60), hat = {kind = "cap", color = RGB(230, 120, 40)}, longSleeves = true})
makeChar("Baker", {torso = RGB(245, 245, 245), legs = RGB(60, 60, 70), hair = RGB(60, 40, 30), hat = {kind = "chef", color = RGB(250, 250, 250)}, mustache = RGB(60, 40, 30), apron = RGB(230, 230, 230)})
