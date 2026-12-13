-- Épisode : le maire est un pigeon
local GRAY, DARK = RGB(150, 155, 165), RGB(90, 95, 110)
-- pigeon construit à l'origine (pieds y = 0, bec vers -Z), pivot à l'origine
local function pigeon(name, s, o)
	o = o or {}
	local m = model(name)
	local body = ball(m, "Body", V(2.4, 2.2, 3.2) * s, C(0, 2.2 * s, 0.2 * s), o.color or GRAY)
	ball(m, "Neck", V(1.5, 1.6, 1.5) * s, C(0, 3.2 * s, -0.9 * s), RGB(110, 150, 130))
	local head = ball(m, "Head", V(1.3, 1.3, 1.3) * s, C(0, 3.9 * s, -1.2 * s), o.color or GRAY)
	wedge(m, "Beak", V(0.35, 0.35, 0.7) * s, C(0, 3.75 * s, -2.0 * s) * A(0, math.pi, 0), RGB(240, 170, 60))
	for _, sx in ipairs({-0.45, 0.45}) do
		ball(m, "Eye", V(0.32, 0.32, 0.32) * s, C(sx * s, 4.05 * s, -1.75 * s), RGB(240, 120, 40), M.Neon)
		ball(m, "Pupil", V(0.16, 0.16, 0.16) * s, C(sx * s, 4.05 * s, -1.9 * s), RGB(10, 10, 10))
		part(m, "Wing", V(0.3, 1.5, 2.6) * s, C(sx * 2.6 * s, 2.3 * s, 0.4 * s) * A(R(-10), 0, 0), DARK)
		part(m, "Leg", V(0.2, 1.2, 0.2) * s, C(sx * 1.1 * s, 0.6 * s, 0), RGB(230, 110, 90))
		part(m, "Foot", V(0.6, 0.15, 0.8) * s, C(sx * 1.1 * s, 0.08 * s, -0.2 * s), RGB(230, 110, 90))
	end
	part(m, "Tail", V(1.6, 0.3, 1.8) * s, C(0, 2.2 * s, 2.0 * s) * A(R(20), 0, 0), DARK)
	if o.sash then
		part(m, "SashB", V(2.55, 0.5, 3.3) * s, C(0, 2.6 * s, 0.1 * s) * A(0, 0, R(30)), RGB(40, 70, 200))
		part(m, "SashW", V(2.6, 0.5, 3.35) * s, C(0, 2.2 * s, 0.1 * s) * A(0, 0, R(30)), RGB(250, 250, 250))
		part(m, "SashR", V(2.55, 0.5, 3.3) * s, C(0, 1.8 * s, 0.1 * s) * A(0, 0, R(30)), RGB(220, 40, 50))
	end
	if o.cap then
		part(m, "Cap", V(1.2, 0.55, 1.2) * s, C(0, 4.65 * s, -1.2 * s), RGB(30, 40, 90))
		part(m, "CapBrim", V(1.1, 0.12, 0.7) * s, C(0, 4.45 * s, -1.95 * s), RGB(30, 40, 90))
		part(m, "Badge", V(0.4, 0.4, 0.05) * s, C(0, 4.7 * s, -1.82 * s), RGB(240, 200, 60), M.Neon)
	end
	if o.bow then
		ball(m, "BowL", V(0.5, 0.4, 0.3) * s, C(-0.3 * s, 4.6 * s, -1.1 * s), RGB(255, 120, 180))
		ball(m, "BowR", V(0.5, 0.4, 0.3) * s, C(0.3 * s, 4.6 * s, -1.1 * s), RGB(255, 120, 180))
	end
	m.WorldPivot = CFrame.new()
	m:PivotTo(C(0, -300, 0))
	return m
end
pigeon("Mayor", 0.9, {sash = true})
pigeon("Cop1", 1.25, {cap = true})
pigeon("Cop2", 1.25, {cap = true})
pigeon("Wife", 0.3, {bow = true, color = RGB(190, 185, 200)})
for i = 1, 6 do pigeon("Small" .. i, 0.4) end

------------------------------------------------------------------ la place et la mairie
local sq = folder("Square")
part(sq, "Plaza", V(140, 0.3, 90), C(0, 0.15, 10), RGB(215, 205, 185), M.Cobblestone)
local mairie = folder("Mairie", sq)
part(mairie, "Body", V(54, 24, 16), C(0, 12, 48), RGB(240, 228, 200), M.Concrete)
part(mairie, "Roof", V(56, 3, 18), C(0, 25.5, 48), RGB(80, 90, 110), M.Slate)
part(mairie, "Roof2", V(40, 3, 12), C(0, 28.5, 48), RGB(80, 90, 110), M.Slate)
part(mairie, "Tower", V(10, 10, 10), C(0, 32, 48), RGB(240, 228, 200), M.Concrete)
part(mairie, "TowerRoof", V(11, 2, 11), C(0, 38, 48), RGB(80, 90, 110), M.Slate)
local clk = cyl(mairie, "Clock", 0.4, 6, C(0, 32, 42.9) * A(R(90), 0, 0), RGB(250, 250, 245))
sign(mairie, "MairieSign", V(20, 3.2, 0.3), C(0, 21, 39.8), RGB(40, 60, 120), "MAIRIE", RGB(255, 230, 120))
for i = -2, 2 do
	if i ~= 0 then part(mairie, "Column", V(1.6, 11, 1.6), C(i * 9, 5.5, 39.3), RGB(250, 245, 235), M.Marble) end
	part(mairie, "Win", V(4, 5, 0.3), C(i * 9, 16, 39.85), RGB(80, 120, 160), M.Glass)
end
part(mairie, "Door", V(6, 9, 0.4), C(0, 4.5, 39.8), RGB(120, 60, 40), M.Wood)
part(mairie, "Steps", V(16, 1, 4), C(0, 0.5, 37), RGB(230, 225, 215), M.Marble)
-- balcon
part(mairie, "Balcony", V(12, 1, 4.5), C(0, 11.5, 37.6), RGB(250, 245, 235), M.Marble)
part(mairie, "Rail", V(12, 2.2, 0.3), C(0, 13.1, 35.5), RGB(60, 60, 70), M.Metal)
-- drapeau
part(mairie, "FlagPole", V(0.4, 10, 0.4), C(6, 42, 48), RGB(200, 200, 205), M.Metal)
part(mairie, "FlagB", V(0.2, 3, 1.6), C(6, 45.5, 46.9), RGB(40, 70, 200))
part(mairie, "FlagW", V(0.2, 3, 1.6), C(6, 45.5, 45.3), RGB(250, 250, 250))
part(mairie, "FlagR", V(0.2, 3, 1.6), C(6, 45.5, 43.7), RGB(220, 40, 50))
-- panneau de la nouvelle loi (le client le fait apparaître)
sign(sq, "LawSign", V(16, 5, 0.3), C(0, -300, 0), RGB(255, 245, 220), "NOUVELLE LOI\nCHAPEAUX INTERDITS", RGB(200, 30, 40))
-- statue réservée aux pigeons
part(sq, "Pedestal", V(6, 7, 6), C(-34, 3.5, 6), RGB(200, 195, 185), M.Marble)
sign(sq, "StatueSign", V(5.6, 2.2, 0.2), C(-34, 4, 2.9), RGB(250, 245, 230), "RÉSERVÉE\nAUX PIGEONS", RGB(40, 40, 40))
local stone = RGB(170, 175, 170)
part(sq, "SLegs", V(2.4, 4, 1.4), C(-34, 9, 6), stone, M.Marble)
part(sq, "SBody", V(3, 4, 1.6), C(-34, 13, 6), stone, M.Marble)
part(sq, "SArm", V(1, 4, 1), C(-35.9, 15, 6) * A(0, 0, R(-30)), stone, M.Marble)
ball(sq, "SHead", V(2, 2, 2), C(-34, 16, 6), stone, M.Marble)
-- miettes obligatoires
for i = 1, 60 do
	part(sq, "Crumb", V(0.35, 0.2, 0.3), C(-14 + (i * 7.31) % 28, 0.4, -6 + (i * 3.77) % 8) * A(0, i, 0), RGB(225, 190, 130))
end
part(sq, "CrumbPost", V(0.4, 6, 0.4), C(8, 3, -2), RGB(90, 90, 100), M.Metal)
sign(sq, "CrumbSign", V(7, 2.6, 0.2), C(8, 6.5, -2.2), RGB(30, 90, 170), "MIETTES\nOBLIGATOIRES", RGB(255, 255, 255))
-- panneau électoral
local bx = 36
part(sq, "BoardPost1", V(0.5, 8, 0.5), C(bx - 9, 4, 4), RGB(90, 70, 50), M.Wood)
part(sq, "BoardPost2", V(0.5, 8, 0.5), C(bx + 9, 4, 4), RGB(90, 70, 50), M.Wood)
sign(sq, "BoardTitle", V(18, 1.6, 0.2), C(bx, 8.6, 3.8), RGB(250, 250, 250), "ÉLECTIONS MUNICIPALES", RGB(30, 30, 80))
sign(sq, "Poster1", V(4, 5, 0.2), C(bx - 6.5, 4.8, 3.8), RGB(255, 230, 120), "VOTEZ\nROUCOULE\n\n« Roucou ! »", RGB(40, 40, 60))
for i = 2, 4 do sign(sq, "Poster" .. i, V(4, 5, 0.2), C(bx - 6.5 + (i - 1) * 4.4, 4.8, 3.8), RGB(235, 235, 235), "\n(personne)", RGB(150, 150, 150)) end
for i = -1, 1, 2 do tree(sq, i * 58, 20, 1.1) end
tree(sq, -55, -12, 1)
tree(sq, 58, -14, 1)
lamppost(sq, -16, 30); lamppost(sq, 16, 30)
street(F, 0, -60, 200, {})

------------------------------------------------------------------ la chambre de papa (x = 300)
local bed = room(F, C(300, 0, 0), 24, 22, 13, RGB(130, 170, 200), RGB(150, 100, 70), {name = "Bedroom", bright = 1})
part(bed, "BedFrame", V(7, 2, 10), C(300, 1.2, 4), RGB(120, 80, 50), M.Wood)
part(bed, "Mattress", V(6.6, 0.8, 9.6), C(300, 2.6, 4), RGB(245, 245, 250), M.Fabric)
part(bed, "Headboard", V(7.4, 5, 0.6), C(300, 2.7, 9.3), RGB(120, 80, 50), M.Wood)
part(bed, "Blanket", V(6.8, 1, 6.4), C(300, 3.2, 2.2), RGB(60, 120, 200), M.Fabric)
part(bed, "Pillow", V(4.5, 0.8, 2), C(300, 3.3, 7.9), RGB(250, 250, 255), M.Fabric)
sign(bed, "Frame", V(5, 3.5, 0.2), C(294, 8, 10.6), RGB(255, 250, 235), "MON\nCHAPEAU\n♥", RGB(120, 60, 40))

------------------------------------------------------------------ le bureau du maire (x = -300)
local off = room(F, C(-300, 0, 0), 30, 24, 16, RGB(160, 50, 60), RGB(120, 80, 55), {name = "Office", bright = 1.4})
local desk = tableP(off, C(-300, 0, 4), 12, 5, RGB(110, 70, 40))
part(off, "Chair", V(4, 8, 1), C(-300, 4, 9), RGB(60, 30, 30), M.Fabric)
sign(off, "Portrait", V(6, 7, 0.3), C(-306, 9, 11.6), RGB(230, 200, 120), "MONSIEUR\nLE MAIRE\n\nROUCOULE", RGB(80, 40, 20))
part(off, "OffFlagB", V(0.2, 4, 1.6), C(-292, 9, 11.3) * A(0, R(90), 0), RGB(40, 70, 200))
part(off, "OffFlagW", V(0.2, 4, 1.6), C(-290.4, 9, 11.3) * A(0, R(90), 0), RGB(250, 250, 250))
part(off, "OffFlagR", V(0.2, 4, 1.6), C(-288.8, 9, 11.3) * A(0, R(90), 0), RGB(220, 40, 50))
part(off, "Stamp", V(0.8, 1, 0.8), C(-297, 3.75, 3), RGB(40, 40, 40))
part(off, "Paper", V(2, 0.05, 2.6), C(-302, 3.28, 3.5), RGB(250, 250, 245))

------------------------------------------------------------------ personnages
local kid = makeChar("Kid", {kid = true, torso = RGB(250, 200, 60), legs = RGB(60, 80, 150), hair = RGB(110, 60, 30), style = "tails"})
local dad = makeChar("Dad", {torso = RGB(70, 120, 190), legs = RGB(60, 60, 70), hair = RGB(90, 55, 30), mustache = RGB(90, 55, 30)})
-- chapeau de papa et nid : pièces ancrées, placées par le client sur sa tête
part(F, "DadHatBrim", V(1.9, 0.15, 1.9), C(0, -300, 0), RGB(110, 70, 40), M.Fabric)
part(F, "DadHatTop", V(1.25, 1.0, 1.25), C(0, -300, 0), RGB(110, 70, 40), M.Fabric)
part(F, "DadHatBand", V(1.3, 0.25, 1.3), C(0, -300, 0), RGB(40, 30, 30), M.Fabric)
local nest = model("Nest")
cyl(nest, "NestBase", 0.5, 2.0, C(0, 0.25, 0), RGB(130, 95, 55), M.Grass)
for i = 0, 9 do part(nest, "Twig", V(0.15, 0.15, 1.0), C(math.cos(i * 0.63) * 0.95, 0.5, math.sin(i * 0.63) * 0.95) * A(0, -i * 0.63, R(20)), RGB(110, 75, 40), M.Wood) end
for i = 0, 2 do ball(nest, "Egg", V(0.38, 0.5, 0.38), C(-0.4 + i * 0.4, 0.6, 0.35), RGB(250, 248, 240)) end
nest.WorldPivot = CFrame.new(); nest:PivotTo(C(0, -300, 0))
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(150, 110, 200), RGB(240, 150, 60), RGB(90, 150, 220), RGB(200, 200, 90), RGB(230, 120, 170), RGB(120, 120, 130)}
for i = 1, 8 do
	makeChar("P" .. i, {torso = cols[i], legs = RGB(40 + i * 10, 50, 70), hair = ({RGB(40, 30, 20), RGB(200, 160, 80), RGB(120, 60, 30), RGB(230, 230, 230)})[i % 4 + 1],
		style = ({"short", "long", "bun", "spiky", "curly"})[i % 5 + 1], skin = i % 3 == 0 and RGB(160, 110, 80) or nil,
		hat = ({{kind = "beret", color = RGB(40, 40, 50)}, {kind = "cap", color = RGB(200, 50, 50)}, {kind = "top", color = RGB(30, 30, 35)}, {kind = "beret", color = RGB(120, 40, 60)}})[i % 4 + 1]})
end
