-- Épisode : Josette, la seule chaîne de télé de la ville
street(F, 0, -40, 200, {})
-- nuage gris au-dessus de chez les Martin (maison nord x = 8)
local cl = folder("Cloud")
for k = -2, 2 do ball(cl, "Puff", V(7, 5, 6), C(8 + k * 3.5, 24 + (k % 2) * 1.5, -18), RGB(120, 120, 130), M.SmoothPlastic) end
sign(F, "Mailbox", V(2.6, 1.2, 0.3), C(4, 3, -26.5), RGB(250, 250, 250), "MARTIN", RGB(40, 40, 60))
part(F, "MailPost", V(0.3, 2.4, 0.3), C(4, 1.2, -26.4), RGB(60, 60, 70), M.Metal)
-- salon d'Emma avec la télé (x = 300)
local lv = room(F, C(300, 0, 0), 28, 20, 12, RGB(250, 235, 200), RGB(160, 110, 70), {name = "Living", bright = 1.4})
part(lv, "TVStand", V(8, 2.5, 2.5), C(300, 1.45, 8), RGB(110, 75, 50), M.Wood)
part(lv, "TVBox", V(9, 5.6, 0.8), C(300, 5.6, 8.6), RGB(20, 20, 25))
sign(F, "Screen", V(8.4, 5, 0.1), C(300, 5.6, 8.15), RGB(30, 40, 80), "JOSETTE TV", RGB(255, 230, 120))
part(lv, "Sofa", V(9, 2, 3.5), C(300, 1.4, -4), RGB(80, 120, 180), M.Fabric)
part(lv, "SofaBack", V(9, 3, 1), C(300, 3, -5.8), RGB(80, 120, 180), M.Fabric)
-- la fenêtre de Josette (façade à x = 150, fenêtre ouverte au 1er étage)
local fa = folder("Facade")
local WC = RGB(240, 210, 200)
part(fa, "WallL", V(10, 16, 1), C(144, 8, 0), WC, M.Concrete)
part(fa, "WallR", V(10, 16, 1), C(156, 8, 0), WC, M.Concrete)
part(fa, "WallB", V(2, 6, 1), C(150, 3, 0), WC, M.Concrete)
part(fa, "WallT", V(2, 6, 1), C(150, 13, 0), WC, M.Concrete)
part(fa, "Sill", V(2.8, 0.4, 1.6), C(150, 6.1, -0.3), RGB(250, 250, 250))
part(fa, "Roof", V(24, 2, 6), C(150, 17, 2), RGB(170, 70, 60), M.Slate)
part(fa, "InFloor", V(8, 0.4, 6), C(150, 4.4, 3), RGB(150, 100, 70), M.WoodPlanks)
part(fa, "InBack", V(8, 10, 0.4), C(150, 10, 6), RGB(230, 200, 220))
for _, sx in ipairs({-1, 1}) do part(fa, "Shutter", V(1.2, 4, 0.3), C(150 + sx * 1.7, 8, -0.7), RGB(80, 130, 90), M.Wood) end
part(fa, "Door", V(3.5, 6.5, 0.4), C(145, 3.25, -0.6), RGB(110, 60, 40), M.Wood)
ball(fa, "Bell", V(0.4, 0.4, 0.2), C(147.3, 4.5, -0.6), RGB(230, 190, 60), M.Neon)
sign(fa, "Antenna", V(3, 1.2, 0.2), C(150, 14.5, -0.55), RGB(200, 40, 40), "JOSETTE TV", RGB(255, 255, 255))
-- jumelles + caméra
local bn = model("Binoc")
for _, sx in ipairs({-0.3, 0.3}) do cyl(bn, "Tube", 0.8, 0.45, C(sx, 0, 0) * A(R(90), 0, 0), RGB(30, 30, 30), M.Metal) end
bn.WorldPivot = CFrame.new(); bn:PivotTo(C(0, -300, 0))
local cm = model("Camera")
part(cm, "Body", V(1.4, 1.1, 2), C(0, 0, 0), RGB(40, 40, 45))
cyl(cm, "Lens", 0.9, 0.8, C(0, 0, -1.3) * A(R(90), 0, 0), RGB(20, 20, 20), M.Glass)
ball(cm, "Rec", V(0.25, 0.25, 0.25), C(0.5, 0.6, -0.6), RGB(255, 30, 30), M.Neon)
cm.WorldPivot = CFrame.new(); cm:PivotTo(C(0, -300, 0))
-- la régie aux centaines d'écrans (x = -150)
local rg = room(F, C(-150, 0, 0), 30, 18, 14, RGB(60, 60, 70), RGB(60, 50, 50), {name = "Regie", bright = 0.6})
local scols = {RGB(90, 160, 220), RGB(120, 200, 120), RGB(230, 180, 90), RGB(200, 120, 200), RGB(140, 200, 220), RGB(230, 130, 110)}
for r = 0, 4 do
	for c = -6, 6 do
		if not (r == 0 and c == 6) then
			local s = part(rg, "Scr", V(1.9, 1.5, 0.2), C(-150 + c * 2.1, 2.4 + r * 1.9, 8.6), scols[(r * 13 + c) % 6 + 1], M.Neon)
			s.Transparency = 0.15
		end
	end
end
sign(rg, "LastScreen", V(1.9, 1.5, 0.2), C(-150 + 6 * 2.1, 2.4, 8.55), RGB(20, 20, 40), "EN DIRECT\nchambre ?", RGB(255, 255, 255))
sign(rg, "Label", V(10, 1.6, 0.2), C(-150, 12.3, 8.6), RGB(200, 40, 40), "TOUTE LA VILLE EN DIRECT", RGB(255, 255, 255))
part(rg, "Desk", V(10, 0.5, 3), C(-150, 3, 4.5), RGB(40, 40, 45))
-- la chambre de « quelqu'un » (x = -300), la nuit
local bd = room(F, C(-300, 0, 0), 20, 16, 11, RGB(60, 70, 110), RGB(90, 70, 60), {name = "Bedroom", bright = 0.05})
part(bd, "Bed", V(5, 1.6, 9), C(-300, 1.2, 3), RGB(200, 200, 220), M.Fabric)
part(bd, "Duvet", V(5.2, 0.6, 6), C(-300, 2.2, 1.5), RGB(70, 110, 200), M.Fabric)
part(bd, "Pillow", V(3.6, 0.8, 1.8), C(-300, 2.3, 6.4), RGB(250, 250, 250), M.Fabric)
local ph = part(F, "Phone", V(0.9, 1.6, 0.15), C(0, -300, 0), RGB(150, 200, 255), M.Neon)
light(ph, RGB(150, 200, 255), 3, 10)

------------------------------------------------------------------ personnages
makeChar("Emma", {kid = true, torso = RGB(250, 120, 160), legs = RGB(60, 60, 110), hair = RGB(240, 200, 90), style = "long"})
makeChar("Josette", {torso = RGB(120, 70, 160), legs = RGB(70, 60, 80), hair = RGB(200, 200, 210), style = "curly", glasses = RGB(200, 40, 120), longSleeves = true, scale = 0.95})
makeChar("Paul", {torso = RGB(60, 100, 170), legs = RGB(50, 50, 60), hair = RGB(40, 30, 20), hat = {kind = "beret", color = RGB(30, 30, 40)}, mustache = RGB(40, 30, 20)})
makeChar("Viewer", {kid = true, torso = RGB(90, 90, 100), legs = RGB(50, 50, 60), hair = RGB(60, 40, 20), style = "spiky"})
part(F, "Baguette", V(0.5, 0.5, 3.4), C(0, -300, 0), RGB(170, 100, 40))
