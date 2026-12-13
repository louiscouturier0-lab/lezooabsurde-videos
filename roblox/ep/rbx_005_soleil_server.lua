-- Épisode : le soleil qui se lève quand on lui dit bonjour
local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
sky.SunAngularSize = 0; sky.MoonAngularSize = 0; sky.Parent = Lighting
street(F, 0, 0, 220, {lit = true})
-- la colline (centre 0, -5, 110 ; rayons 60 x 25 x 40)
local hill = folder("Hill")
ball(hill, "Hill", V(120, 50, 80), C(0, -5, 110), RGB(90, 160, 70), M.Grass)
ball(hill, "Hill2", V(90, 30, 60), C(-70, -5, 120), RGB(80, 150, 65), M.Grass)
ball(hill, "Hill3", V(90, 34, 60), C(70, -5, 125), RGB(80, 150, 65), M.Grass)
for i = 0, 10 do
	local z = 72 + i * 3.8
	local y = -5 + 25 * math.sqrt(math.max(0, 1 - ((z - 110) / 40) ^ 2))
	local u = (z - 110) / 40
	local dydz = -25 * u / (40 * math.sqrt(math.max(0.01, 1 - u * u)))
	part(hill, "Path", V(3, 0.3, 4), C(0, y + 0.1, z) * A(-math.atan(dydz), 0, 0), RGB(200, 170, 120), M.Ground)
end
part(hill, "Bench", V(4, 1, 1.5), C(4, 20.4, 110), RGB(120, 80, 50), M.Wood)
sign(hill, "HillSign", V(5, 1.8, 0.2), C(-4, 21.8, 106), RGB(250, 240, 210), "POINT DE VUE\nDU SOLEIL", RGB(90, 60, 30))
part(hill, "HillSignPost", V(0.3, 2.6, 0.3), C(-4, 20, 106.1), RGB(90, 60, 30), M.Wood)
-- la grue cachée derrière la colline
local crane = folder("Crane")
part(crane, "Tower", V(3, 46, 3), C(0, 23, 172), RGB(240, 190, 40), M.Metal)
for y = 4, 44, 5 do part(crane, "Brace", V(3.2, 0.4, 3.2), C(0, y, 172), RGB(60, 60, 60), M.Metal) end
part(crane, "Arm", V(2, 2, 50), C(0, 47, 160), RGB(240, 190, 40), M.Metal)
part(crane, "Counter", V(4, 4, 6), C(0, 46, 186), RGB(90, 90, 100), M.Concrete)
local cab = part(crane, "Cabin", V(7, 6, 7), C(0, 43, 172), RGB(250, 250, 250), M.Metal)
part(crane, "CabWin", V(6, 3, 0.2), C(0, 43.5, 168.4), RGB(120, 170, 220), M.Glass).Transparency = 0.6
sign(crane, "CraneSign", V(0.3, 2.4, 20), C(-1.2, 47, 160) * A(0, R(180), 0), RGB(240, 190, 40), "SOLEIL MUNICIPAL", RGB(40, 40, 40))
local sun = model("SunRig")
local bulb = ball(sun, "Bulb", V(16, 16, 16), C(0, 0, 0), RGB(255, 215, 70), M.Neon)
light(bulb, RGB(255, 230, 160), 4, 120)
part(sun, "Socket", V(6, 5, 6), C(0, 9.5, 0), RGB(170, 170, 180), M.Metal)
part(sun, "Cable", V(0.4, 30, 0.4), C(0, 27, 0), RGB(40, 40, 40))
sun.WorldPivot = CFrame.new(); sun:PivotTo(C(0, -300, 0))
-- intérieur de la cabine (x = 300)
local cabin = room(F, C(300, 0, 0), 14, 10, 9, RGB(230, 230, 235), RGB(90, 90, 100), {name = "CabinIn", floorMat = M.DiamondPlate, bright = 1.4})
part(cabin, "Window", V(14, 5, 0.2), C(300, 5, 4.7), RGB(150, 200, 240), M.Glass).Transparency = 0.5
part(cabin, "Desk", V(10, 3, 2.5), C(300, 1.5, 2.6), RGB(70, 75, 85), M.Metal)
local lever = part(cabin, "Lever", V(0.3, 2.5, 0.3), C(298, 4.2, 2.4), RGB(200, 30, 30), M.Metal)
ball(cabin, "LeverKnob", V(0.7, 0.7, 0.7), C(298, 5.5, 2.4), RGB(200, 30, 30))
sign(cabin, "SunBtn", V(3, 1, 0.2), C(302, 3.3, 1.3) * A(R(-60), 0, 0), RGB(30, 30, 30), "SOLEIL : ON / OFF", RGB(255, 220, 60))
sign(cabin, "Bill", V(5.5, 3.5, 0.2), C(303, 6.4, 4.5), RGB(255, 255, 255), "FACTURE EDF\nde la ville\n\n4 000 000 000 €", RGB(200, 30, 30))
-- la chambre de Gaston (x = -300)
local bed = room(F, C(-300, 0, 0), 22, 18, 12, RGB(220, 200, 160), RGB(150, 100, 70), {name = "GBedroom", bright = 0.8})
part(bed, "Bed", V(7, 2, 10), C(-300, 1.2, 3), RGB(120, 80, 50), M.Wood)
part(bed, "Mattress", V(6.6, 0.8, 9.6), C(-300, 2.6, 3), RGB(245, 245, 250), M.Fabric)
part(bed, "Blanket", V(6.8, 1, 6), C(-300, 3.2, 1.5), RGB(150, 60, 60), M.Fabric)
part(bed, "Pillow", V(4.5, 0.8, 2), C(-300, 3.3, 6.9), RGB(250, 250, 255), M.Fabric)
part(bed, "Night", V(2.5, 3, 2.5), C(-295.5, 1.5, 6), RGB(120, 80, 50), M.Wood)
for i = 1, 4 do ball(bed, "Tissue", V(0.8, 0.6, 0.8), C(-296 + i * 0.6, 0.6, -1 + (i % 2)), RGB(250, 250, 250)) end
part(bed, "GWin", V(5, 4, 0.2), C(-295, 7, 8.6), RGB(20, 25, 50), M.Glass)
-- poules en grève, tournesols perdus (z = -40)
local farm = folder("Farm")
part(farm, "Field", V(40, 0.3, 30), C(-70, 0.15, -45), RGB(120, 90, 60), M.Ground)
part(farm, "Fence", V(40, 2, 0.4), C(-70, 1, -30), RGB(150, 110, 70), M.Wood)
for i = 1, 3 do
	local h = model("Hen" .. i, farm)
	ball(h, "Body", V(2, 1.8, 2.4), C(0, 1.3, 0), RGB(250, 250, 245))
	ball(h, "Head", V(1, 1, 1), C(0, 2.5, -0.9), RGB(250, 250, 245))
	part(h, "Comb", V(0.2, 0.6, 0.7), C(0, 3.1, -0.9), RGB(220, 30, 30))
	wedge(h, "Beak", V(0.3, 0.3, 0.5), C(0, 2.45, -1.5) * A(0, math.pi, 0), RGB(240, 170, 50))
	part(h, "PicketStick", V(0.15, 2.5, 0.15), C(1.1, 2, -0.6), RGB(120, 80, 50), M.Wood)
	sign(h, "Picket", V(1.8, 1, 0.1), C(1.1, 3.6, -0.65), RGB(255, 255, 255), "GRÈVE", RGB(200, 30, 30))
	h.WorldPivot = C(0, 0, 0); h:PivotTo(C(-78 + i * 4, 0.3, -38) * A(0, R(-10 + i * 10), 0))
end
for i = 1, 8 do
	local x, z = -84 + (i % 4) * 7, -50 - math.floor((i - 1) / 4) * 6
	cyl(farm, "Stem", 7, 0.4, C(x, 3.8, z), RGB(60, 140, 50))
	local fl = model("Flower" .. i, farm)
	cyl(fl, "Petals", 0.3, 3.4, C(0, 0, 0) * A(R(90), 0, 0), RGB(255, 210, 40))
	cyl(fl, "Heart", 0.4, 1.8, C(0, 0, -0.1) * A(R(90), 0, 0), RGB(110, 70, 30))
	fl.WorldPivot = CFrame.new(); fl:PivotTo(C(x, 7.5, z))
end
-- la réunion sur la place (estrade)
part(F, "Stage", V(10, 1.5, 6), C(40, 0.75, 14), RGB(160, 110, 70), M.WoodPlanks)
sign(F, "Banner", V(14, 2.4, 0.3), C(40, 9, 16.5), RGB(30, 60, 140), "CHERCHE VOLONTAIRE", RGB(255, 230, 120))
part(F, "BPost1", V(0.4, 10, 0.4), C(33, 5, 16.6), RGB(90, 60, 40), M.Wood)
part(F, "BPost2", V(0.4, 10, 0.4), C(47, 5, 16.6), RGB(90, 60, 40), M.Wood)

------------------------------------------------------------------ personnages
local gaston = makeChar("Gaston", {torso = RGB(110, 90, 70), legs = RGB(70, 60, 50), hair = RGB(235, 235, 235), style = "bald", beard = RGB(240, 240, 240), longBeard = true, hat = {kind = "beret", color = RGB(40, 40, 60)}, scarf = RGB(200, 40, 40), longSleeves = true})
makeChar("Kid", {kid = true, torso = RGB(250, 140, 40), legs = RGB(60, 60, 110), hair = RGB(30, 20, 20), style = "curly"})
local mayor = makeChar("Mayor", {torso = RGB(40, 40, 50), legs = RGB(40, 40, 50), hair = RGB(130, 130, 130), mustache = RGB(130, 130, 130), belly = true, longSleeves = true})
attach(mayor, "UpperTorso", V(0.5, 2.6, 2.3), C(0, 0, 0) * A(0, 0, R(35)) * C(0, 0, -0.1), RGB(40, 70, 200), nil, nil, "SashB")
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(150, 110, 200), RGB(240, 150, 60), RGB(90, 150, 220), RGB(200, 200, 90)}
for i = 1, 6 do
	makeChar("P" .. i, {torso = cols[i], legs = RGB(50, 50, 70), hair = ({RGB(40, 30, 20), RGB(200, 160, 80), RGB(120, 60, 30), RGB(200, 200, 200)})[i % 4 + 1], style = ({"short", "long", "bun", "spiky", "curly", "short"})[i], skin = i % 3 == 0 and RGB(160, 110, 80) or nil})
end
