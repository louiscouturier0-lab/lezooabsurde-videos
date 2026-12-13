-- Épisode : la purée depuis 1987
local PUREE = RGB(246, 226, 160)
local POTATO = RGB(196, 152, 98)
------------------------------------------------------------------ la cantine (origine)
local can = room(F, C(0, 0, 0), 44, 32, 14, RGB(200, 230, 200), RGB(200, 190, 170), {name = "Canteen", floorMat = M.Marble, bright = 1.8})
for _, tz in ipairs({-6, 3}) do
	for _, tx in ipairs({-10, 10}) do
		tableP(can, C(tx, 0, tz), 14, 4, RGB(240, 150, 60))
		part(can, "BenchA", V(14, 1.6, 1.4), C(tx, 0.8, tz - 3), RGB(200, 120, 50), M.Wood)
		part(can, "BenchB", V(14, 1.6, 1.4), C(tx, 0.8, tz + 3), RGB(200, 120, 50), M.Wood)
		for k = -1, 1 do
			part(can, "Tray", V(2.4, 0.2, 1.6), C(tx + k * 4, 3.35, tz - 1), RGB(120, 160, 210))
			ball(can, "Puree", V(1.4, 0.8, 1.2), C(tx + k * 4, 3.6, tz - 1), PUREE)
			part(can, "Tray", V(2.4, 0.2, 1.6), C(tx + k * 4, 3.35, tz + 1), RGB(120, 160, 210))
			ball(can, "Puree", V(1.4, 0.8, 1.2), C(tx + k * 4, 3.6, tz + 1), PUREE)
		end
	end
end
sign(can, "Menu", V(12, 8, 0.3), C(-8, 7.5, 15.6), RGB(40, 70, 50), "MENU DE LA SEMAINE\nLundi : purée\nMardi : purée\nMercredi : purée\nJeudi : purée\nVendredi : purée", RGB(255, 255, 255))
sign(can, "Since", V(8, 1.4, 0.3), C(-8, 12.4, 15.6), RGB(255, 240, 200), "DEPUIS 1987", RGB(150, 40, 40))
-- sapin de Noël
part(can, "XTrunk", V(1, 2, 1), C(-18, 1.2, 10), RGB(100, 70, 40), M.Wood)
for k = 0, 3 do part(can, "XTree", V(6 - k * 1.4, 2, 6 - k * 1.4), C(-18, 3 + k * 1.8, 10), RGB(40, 120, 60), M.Grass) end
ball(can, "XStar", V(1, 1, 1), C(-18, 10.3, 10), RGB(255, 220, 60), M.Neon)
for k = 1, 8 do ball(can, "XBall", V(0.5, 0.5, 0.5), C(-18 + math.cos(k) * 2.2, 3 + k * 0.8, 10 + math.sin(k) * 2.2 - 0.5), ({RGB(230, 40, 40), RGB(250, 210, 60), RGB(60, 120, 230)})[k % 3 + 1], M.Neon) end
sign(can, "XSign", V(5, 2.2, 0.2), C(-13, 2.6, 8), RGB(255, 255, 255), "MENU DE NOËL :\nPURÉE", RGB(200, 30, 40))
-- porte de la cuisine
part(can, "KDoor", V(5, 9, 0.4), C(14, 4.7, 15.6), RGB(170, 175, 185), M.Metal)
part(can, "Lock", V(1, 1.3, 0.5), C(12.6, 4.6, 15.3), RGB(230, 190, 50), M.Metal)
part(can, "Chain", V(4.6, 0.25, 0.2), C(14, 4.9, 15.35), RGB(130, 130, 140), M.Metal)
sign(can, "KSign", V(4.2, 2.6, 0.1), C(14, 7, 15.35), RGB(255, 250, 230), "DÉFENSE D'ENTRER\n\n(sauf pour\nles patates)", RGB(190, 30, 30))
sign(can, "KTitle", V(5, 1.2, 0.2), C(14, 10.2, 15.55), RGB(40, 40, 50), "CUISINE", RGB(255, 255, 255))

------------------------------------------------------------------ la cour et le camion (x = 200)
local yard = folder("Yard")
part(yard, "Ground", V(80, 0.3, 60), C(200, 0.15, 0), RGB(150, 150, 155), M.Asphalt)
part(yard, "School", V(60, 16, 10), C(200, 8, 22), RGB(240, 220, 190), M.Brick)
part(yard, "SRoof", V(62, 2, 12), C(200, 17, 22), RGB(180, 70, 60), M.Slate)
sign(yard, "SName", V(20, 2.6, 0.3), C(200, 13, 16.8), RGB(30, 60, 120), "ÉCOLE DES PETITS POIS", RGB(255, 255, 255))
part(yard, "SDoor", V(5, 8, 0.4), C(200, 4, 16.8), RGB(60, 110, 160), M.Wood)
for i = -2, 2 do if i ~= 0 then part(yard, "SWin", V(5, 4, 0.3), C(200 + i * 11, 9, 16.8), RGB(120, 170, 210), M.Glass) end end
local van = model("Van")
part(van, "Box", V(8, 7, 14), C(0, 4.5, 0), RGB(250, 250, 250))
part(van, "Cab", V(8, 5, 4), C(0, 3.5, -9), RGB(250, 250, 250))
part(van, "Glass", V(7, 2, 0.2), C(0, 5, -11.05), RGB(100, 140, 180), M.Glass)
for _, wz in ipairs({-8, 4}) do for _, wx in ipairs({-4, 4}) do cyl(van, "Wheel", 1.2, 3, C(wx, 1.5, wz) * A(0, 0, R(90)), RGB(30, 30, 30)) end end
sign(van, "VanSign", V(0.2, 3, 10), C(-4.1, 5, 0), RGB(250, 250, 250), "PATATES & CIE", RGB(150, 90, 40))
van.WorldPivot = CFrame.new(); van:PivotTo(C(185, 0.3, 2) * A(0, R(90), 0))
for i = 1, 5 do
	local s = part(yard, "Sack", V(2.4, 3, 1.8), C(178 + i * 2.6, 1.8, 10), RGB(170, 130, 80), M.Fabric)
	sign(yard, "SackTag", V(1.6, 0.8, 0.05), C(178 + i * 2.6, 2, 9.08), RGB(250, 240, 210), "PATATES", RGB(120, 70, 30))
end
-- le gros sac où se cachent les enfants (déplacé par le client)
local bigSack = model("BigSack")
part(bigSack, "Bag", V(3.6, 4.2, 2.6), C(0, 2.1, 0), RGB(170, 130, 80), M.Fabric)
sign(bigSack, "BagTag", V(2.4, 1, 0.05), C(0, 2.2, -1.33), RGB(250, 240, 210), "PATATES", RGB(120, 70, 30))
bigSack.WorldPivot = CFrame.new(); bigSack:PivotTo(C(0, -300, 0))

------------------------------------------------------------------ la cuisine (x = 400)
local kit = room(F, C(400, 0, 0), 60, 48, 30, RGB(190, 200, 205), RGB(170, 175, 180), {name = "Kitchen", floorMat = M.DiamondPlate, bright = 2})
ball(kit, "Mountain", V(36, 20, 30), C(400, 2, 10), PUREE)
ball(kit, "Mountain2", V(22, 14, 20), C(400, 10, 10), PUREE)
for i = 1, 6 do ball(kit, "Blob", V(5, 3, 5), C(400 + math.cos(i) * 15, 1, 10 + math.sin(i) * 12 - 8), PUREE) end
local spoon = model("Spoon")
cyl(spoon, "Handle", 14, 0.6, C(0, 7, 0), RGB(200, 200, 210), M.Metal)
ball(spoon, "Bowl", V(3, 1, 4), C(0, 0, 0), RGB(200, 200, 210), M.Metal)
spoon.WorldPivot = CFrame.new(); spoon:PivotTo(C(0, -300, 0))
for i = 0, 2 do part(kit, "Pot", V(5, 4, 5), C(380 + i * 6, 2, 20), RGB(150, 150, 160), M.Metal) end
sign(kit, "KitSign", V(14, 2.4, 0.3), C(400, 25, 23.6), RGB(255, 255, 255), "PURÉE DEPUIS 1987", RGB(180, 120, 30))
-- la colle (dans la purée)
sign(kit, "Colle", V(8, 2.6, 0.3), C(-300, 0, 0), RGB(255, 245, 210), "2 HEURES\nDE COLLE", RGB(200, 30, 30))

------------------------------------------------------------------ souvenir 1987 (x = -200)
local fb = room(F, C(-200, 0, 0), 26, 20, 12, RGB(220, 190, 150), RGB(140, 100, 70), {name = "Flashback", bright = 1.5})
tableP(fb, C(-200, 0, 2), 6, 4, RGB(150, 100, 60))
part(fb, "Chair", V(2.5, 3, 2.5), C(-204.5, 1.5, 2), RGB(120, 80, 50), M.Wood)
part(fb, "Chair2", V(2.5, 3, 2.5), C(-195.5, 1.5, 2), RGB(120, 80, 50), M.Wood)
sign(fb, "Year", V(6, 2.4, 0.3), C(-200, 9, 9.6), RGB(250, 240, 220), "1987", RGB(80, 50, 30))
sign(fb, "Bet", V(5, 2, 0.1), C(-200, 3.3, 0.5) * A(R(-90), 0, 0), RGB(255, 255, 245), "PARI :\nle perdant\nfait la purée", RGB(60, 40, 30))

------------------------------------------------------------------ bureau de la directrice (x = -400)
local off = room(F, C(-400, 0, 0), 30, 22, 14, RGB(150, 120, 190), RGB(120, 80, 55), {name = "Office", bright = 1.5})
local desk = tableP(off, C(-400, 0, 4), 12, 5, RGB(100, 65, 40))
sign(off, "Plate", V(5, 1, 0.3), C(-400, 3.9, 1.3), RGB(240, 210, 80), "LA DIRECTRICE", RGB(40, 30, 20))
sign(off, "Diploma", V(5, 3.5, 0.2), C(-394, 8.5, 10.6), RGB(255, 250, 235), "DIPLÔME DE\nMEILLEURE\nPATATE", RGB(90, 60, 30))
sign(off, "DoorSign", V(5, 1.6, 0.2), C(-406, 9, 10.6), RGB(40, 40, 60), "BUREAU DE\nLA DIRECTRICE", RGB(255, 255, 255))

------------------------------------------------------------------ la pomme de terre directrice et celle de 1987
local function potato(name, s, boss)
	local m = model(name)
	ball(m, "Body", V(6, 7.5, 5) * s, C(0, 3.75 * s, 0), POTATO, M.Sand)
	for i = 1, 6 do ball(m, "Spot", V(0.5, 0.4, 0.2) * s, C(math.cos(i * 1.7) * 2.2 * s, (2 + i * 0.7) * s, -2.25 * s), RGB(150, 110, 70)) end
	for _, sx in ipairs({-1, 1}) do
		ball(m, "Eye", V(1.1, 1.3, 0.4) * s, C(sx * 1.0 * s, 5.3 * s, -2.3 * s), RGB(255, 255, 255))
		ball(m, "Pupil", V(0.5, 0.6, 0.3) * s, C(sx * 1.0 * s, 5.2 * s, -2.5 * s), RGB(20, 20, 20))
		part(m, "Arm", V(0.5, 2.6, 0.5) * s, C(sx * 3.2 * s, 3 * s, -0.5 * s) * A(0, 0, R(sx * 30)), POTATO, M.Sand)
	end
	part(m, "Mouth", V(1.6, 0.3, 0.2) * s, C(0, 3.9 * s, -2.45 * s), RGB(120, 40, 40))
	if boss then
		for _, sx in ipairs({-1, 1}) do part(m, "Lens", V(1.5, 1.5, 0.1) * s, C(sx * 1.0 * s, 5.3 * s, -2.6 * s), RGB(20, 20, 20), M.Glass).Transparency = 0.6 end
		part(m, "Bridge", V(0.6, 0.15, 0.1) * s, C(0, 5.5 * s, -2.62 * s), RGB(20, 20, 20))
		part(m, "Tie", V(0.7, 2.4, 0.15) * s, C(0, 1.9 * s, -2.5 * s), RGB(200, 30, 40))
		part(m, "Knot", V(0.8, 0.5, 0.2) * s, C(0, 3.2 * s, -2.5 * s), RGB(200, 30, 40))
	end
	m.WorldPivot = CFrame.new(); m:PivotTo(C(0, -300, 0))
	return m
end
potato("Boss", 1, true)
potato("OldPotato", 0.55, false)

------------------------------------------------------------------ personnages
makeChar("Kid", {kid = true, torso = RGB(230, 80, 120), legs = RGB(60, 70, 130), hair = RGB(40, 30, 25), style = "tails"})
makeChar("Noe", {kid = true, torso = RGB(70, 170, 110), legs = RGB(50, 50, 60), hair = RGB(220, 170, 80), style = "spiky"})
makeChar("Dir", {torso = RGB(50, 55, 80), legs = RGB(40, 40, 55), tie = RGB(200, 30, 40), mustache = RGB(120, 120, 120), style = "bald", hat = {kind = "chef", color = RGB(255, 255, 255)}, apron = RGB(255, 255, 255), longSleeves = true})
makeChar("DirYoung", {torso = RGB(50, 55, 80), legs = RGB(40, 40, 55), tie = RGB(200, 30, 40), hair = RGB(60, 40, 25), mustache = RGB(60, 40, 25), longSleeves = true})
makeChar("Driver", {torso = RGB(230, 120, 40), legs = RGB(50, 60, 90), hair = RGB(40, 30, 20), hat = {kind = "cap", color = RGB(40, 90, 160)}, beard = RGB(40, 30, 20)})
local cols = {RGB(220, 90, 90), RGB(90, 160, 230), RGB(250, 200, 70), RGB(150, 110, 200), RGB(110, 200, 140), RGB(240, 140, 60)}
for i = 1, 6 do
	makeChar("K" .. i, {kid = true, torso = cols[i], legs = RGB(50, 50, 80), hair = ({RGB(40, 30, 20), RGB(200, 150, 70), RGB(120, 60, 30)})[i % 3 + 1], style = ({"short", "long", "spiky", "bun", "curly", "tails"})[i], skin = i % 3 == 0 and RGB(150, 100, 70) or nil})
end
