-- Épisode : il pleut des objets perdus
street(F, 0, 0, 200, {seed = 2})
sign(F, "Meteo", V(10, 4, 0.3), C(0, -300, 0), RGB(40, 60, 110), "MÉTÉO DU MARDI\n12h00 : PLUIE D'OBJETS", RGB(255, 230, 120))
-- école (x = 150)
local sc = folder("School")
house(sc, C(150, 0.3, 22), RGB(240, 230, 200), RGB(60, 90, 160), {w = 24, h = 12, name = "SchoolB"})
sign(sc, "SchoolName", V(10, 2, 0.3), C(150, 10, 14.6), RGB(250, 250, 250), "ÉCOLE", RGB(40, 60, 110))
sign(sc, "Closed", V(8, 3, 0.3), C(155, 4, 14.5), RGB(200, 40, 40), "FERMÉE\nLE MARDI", RGB(255, 255, 255))
-- affiche « perdu »
sign(F, "Poster", V(4, 5, 0.2), C(0, -300, 0), RGB(255, 255, 240), "PERDU\n\nLAPINOU\n(très doux)", RGB(40, 40, 40))
-- buanderie (x = 300)
local la = room(F, C(300, 0, 0), 24, 16, 12, RGB(210, 230, 240), RGB(220, 220, 225), {name = "Laundry", bright = 1.6, floorMat = M.Marble})
local MW = RGB(245, 245, 250)
part(la, "MBack", V(5, 5.5, 0.4), C(300, 3.15, 7.05), MW)
part(la, "MLeft", V(0.4, 5.5, 4.5), C(297.7, 3.15, 5), MW)
part(la, "MRight", V(0.4, 5.5, 4.5), C(302.3, 3.15, 5), MW)
part(la, "MTop", V(5, 0.4, 4.5), C(300, 5.7, 5), MW)
part(la, "MBot", V(5, 0.8, 4.5), C(300, 0.8, 5), MW)
part(la, "MFrontL", V(1, 4.3, 0.3), C(298, 3.4, 2.85), MW)
part(la, "MFrontR", V(1, 4.3, 0.3), C(302, 3.4, 2.85), MW)
part(la, "MFrontT", V(5, 0.6, 0.3), C(300, 5.2, 2.85), MW)
part(la, "MFrontB", V(5, 0.6, 0.3), C(300, 1.5, 2.85), MW)
cyl(la, "Porthole", 0.2, 3.6, C(300, 3.4, 2.6) * A(R(90), 0, 0), RGB(150, 160, 170), M.Metal)
cyl(la, "PortGlass", 0.1, 3.0, C(300, 3.4, 2.55) * A(R(90), 0, 0), RGB(170, 210, 240), M.Glass).Transparency = 0.8
part(la, "Panel", V(5, 0.6, 0.3), C(300, 5.8, 2.7), RGB(200, 200, 210))
part(la, "Basket", V(3, 2, 2), C(305, 1.4, 3), RGB(200, 170, 120), M.Fabric)
-- objets qui tombent (précréés, posés par le client)
local OBJ = {}
local sockCols = {RGB(220, 60, 60), RGB(60, 120, 220), RGB(250, 250, 250), RGB(60, 180, 90), RGB(240, 200, 50), RGB(150, 80, 180)}
for i = 1, 60 do
	local k = i % 6
	local m = model("O" .. i)
	if k <= 2 then -- chaussette
		part(m, "Leg", V(0.8, 1.8, 0.5), C(0, 0.5, 0), sockCols[i % 6 + 1], M.Fabric)
		part(m, "Foot", V(0.8, 0.6, 1.3), C(0, -0.3, -0.45), sockCols[i % 6 + 1], M.Fabric)
	elseif k == 3 then -- clés
		part(m, "Ring", V(0.7, 0.7, 0.15), C(0, 0, 0), RGB(200, 200, 210), M.Metal, Enum.PartType.Ball)
		part(m, "Key", V(0.25, 1.4, 0.1), C(0, -0.9, 0), RGB(220, 190, 60), M.Metal)
	elseif k == 4 then -- parapluie
		part(m, "Top", V(3, 0.8, 3), C(0, 1.2, 0), sockCols[i % 6 + 1], M.Fabric, Enum.PartType.Ball)
		part(m, "Stick", V(0.15, 2.6, 0.15), C(0, 0, 0), RGB(40, 40, 40))
	else -- lunettes
		part(m, "L", V(0.6, 0.45, 0.1), C(-0.4, 0, 0), RGB(30, 30, 30), M.Glass)
		part(m, "R", V(0.6, 0.45, 0.1), C(0.4, 0, 0), RGB(30, 30, 30), M.Glass)
		part(m, "Bar", V(1.4, 0.1, 0.1), C(0, 0.1, 0), RGB(30, 30, 30))
	end
	m.WorldPivot = CFrame.new(); m:PivotTo(C(0, -300, 0))
end
-- objets du filet
local tv = model("Remote"); part(tv, "B", V(0.6, 0.25, 2), C(0, 0, 0), RGB(30, 30, 35)); part(tv, "Btn", V(0.3, 0.1, 0.3), C(0, 0.15, -0.6), RGB(220, 40, 40))
local dn = model("Teeth"); part(dn, "Gum", V(1.4, 0.4, 1), C(0, 0, 0), RGB(240, 140, 150)); part(dn, "T", V(1.2, 0.35, 0.2), C(0, 0.3, -0.35), RGB(250, 250, 245))
local mu = model("Stache"); part(mu, "S", V(1.6, 0.35, 0.3), C(0, 0, 0), RGB(50, 30, 20))
for _, m in ipairs({tv, dn, mu}) do m.WorldPivot = CFrame.new(); m:PivotTo(C(0, -300, 0)) end
-- filet
local nt = model("Net")
part(nt, "Pole", V(0.3, 7, 0.3), C(0, 0, 0), RGB(140, 100, 60), M.Wood)
cyl(nt, "Ring", 0.25, 3.2, C(0, 3.7, 0), RGB(80, 80, 90), M.Metal)
local bag = cyl(nt, "Bag", 2.2, 3.0, C(0, 2.6, 0), RGB(250, 250, 250), M.Fabric); bag.Transparency = 0.5
nt.WorldPivot = CFrame.new(); nt:PivotTo(C(0, -300, 0))
-- Lapinou
local lp = model("Lapinou")
ball(lp, "Body", V(1.4, 1.6, 1.2), C(0, 0, 0), RGB(250, 250, 250), M.Fabric)
ball(lp, "Head", V(1.2, 1.1, 1.1), C(0, 1.1, 0), RGB(250, 250, 250), M.Fabric)
for _, sx in ipairs({-1, 1}) do
	part(lp, "Ear", V(0.35, 1.3, 0.2), C(sx * 0.3, 2.1, 0), RGB(250, 250, 250), M.Fabric)
	part(lp, "EarIn", V(0.2, 1.0, 0.1), C(sx * 0.3, 2.1, -0.08), RGB(250, 180, 200))
	ball(lp, "Eye", V(0.18, 0.18, 0.1), C(sx * 0.25, 1.2, -0.52), RGB(20, 20, 20))
end
ball(lp, "Nose", V(0.2, 0.15, 0.1), C(0, 1.0, -0.56), RGB(250, 140, 170))
lp.WorldPivot = CFrame.new(); lp:PivotTo(C(0, -300, 0))
wedge(F, "Cheese", V(1.4, 0.8, 1.4), C(0, -300, 0), RGB(250, 210, 70))

------------------------------------------------------------------ personnages
makeChar("Chloe", {kid = true, torso = RGB(120, 190, 240), legs = RGB(240, 120, 160), hair = RGB(230, 120, 40), style = "tails", hat = {kind = "helmet", color = RGB(250, 210, 40)}})
makeChar("Papa", {torso = RGB(70, 120, 70), legs = RGB(50, 50, 70), hair = RGB(60, 40, 25), beard = RGB(60, 40, 25)})
makeChar("Maman", {torso = RGB(200, 70, 90), legs = RGB(50, 50, 70), hair = RGB(230, 120, 40), style = "long"})
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(250, 200, 60), RGB(90, 150, 220), RGB(240, 150, 60)}
for i = 1, 5 do
	makeChar("X" .. i, {kid = i % 2 == 0, torso = cols[i], legs = RGB(50, 50, 80), hair = RGB(60, 40, 20), hat = {kind = "helmet", color = ({RGB(240, 60, 60), RGB(60, 120, 240), RGB(250, 250, 250), RGB(60, 180, 90), RGB(30, 30, 30)})[i]}})
end
