-- Épisode : le feu rouge qui dure trois semaines (tourné en vertical 9:16)
-- rue le long de X (z = 0), passage piéton à x = 12, boulangerie au nord (x = 12)
street(F, 0, 0, 192, {skipN = function(x) return math.abs(x - 12) < 2 end})
-- on enlève les lampadaires près du passage (ils boucheraient la vue)
for _, d in ipairs(F:GetDescendants()) do
	if d:IsA("BasePart") and (d.Name == "Pole" or d.Name == "Bulb") and math.abs(d.Position.X - 12) < 22 then d:Destroy() end
end
local cw = folder("Crosswalk")
for k = -5, 5 do part(cw, "Stripe", V(5, 0.22, 0.9), C(12, 0.13, k * 1.3), RGB(245, 245, 245)) end
-- boulangerie (nord, porte vers la rue)
house(F, C(12, 0.5, 22), RGB(250, 225, 170), RGB(150, 80, 50), {name = "Bakery", door = RGB(160, 90, 40)})
sign(F, "BakerySign", V(3.4, 3.6, 0.3), C(12, 9.6, 14.6), RGB(140, 70, 30), "PAIN\nCHAUD", RGB(255, 235, 170))
-- feu piéton : boîtier noir, bonhomme rouge en haut, bonhomme vert en bas
local function walker(parent, prefix, cf, walking)
	ball(parent, prefix .. "Head", V(0.42, 0.42, 0.2), cf * C(0, 0.55, 0), RGB(80, 20, 20), M.SmoothPlastic)
	part(parent, prefix .. "Body", V(0.42, 0.6, 0.2), cf * C(0, 0.05, 0), RGB(80, 20, 20))
	if walking then
		part(parent, prefix .. "LegA", V(0.16, 0.55, 0.2), cf * C(-0.15, -0.45, 0) * A(0, 0, R(-25)), RGB(80, 20, 20))
		part(parent, prefix .. "LegB", V(0.16, 0.55, 0.2), cf * C(0.15, -0.45, 0) * A(0, 0, R(25)), RGB(80, 20, 20))
		part(parent, prefix .. "ArmA", V(0.14, 0.5, 0.2), cf * C(-0.3, 0.1, 0) * A(0, 0, R(-35)), RGB(80, 20, 20))
	else
		part(parent, prefix .. "LegA", V(0.16, 0.55, 0.2), cf * C(-0.1, -0.5, 0), RGB(80, 20, 20))
		part(parent, prefix .. "LegB", V(0.16, 0.55, 0.2), cf * C(0.1, -0.5, 0), RGB(80, 20, 20))
	end
end
-- cf = haut du poteau, face avant vers -Z local
local function signal(name, cf, label)
	local m = model(name)
	part(m, "Pole", V(0.5, 10, 0.5), cf * C(0, -5, 0.6), RGB(40, 44, 50), M.Metal)
	part(m, "Box", V(2, 4.4, 1), cf * C(0, 1.4, 0), RGB(25, 25, 28))
	part(m, "PanelR", V(1.6, 1.8, 0.1), cf * C(0, 2.45, -0.5), RGB(15, 15, 15))
	part(m, "PanelG", V(1.6, 1.8, 0.1), cf * C(0, 0.35, -0.5), RGB(15, 15, 15))
	walker(m, "Red", cf * C(0, 2.45, -0.6), false)
	walker(m, "Green", cf * C(0, 0.35, -0.6), true)
	if label then sign(m, "Label", V(2.4, 3.2, 0.2), cf * C(0, -2.6, 0.1), RGB(250, 250, 250), label, RGB(200, 30, 30)) end
	return m
end
signal("SigN", C(8.6, 8, 8.4), "ROUGE\n=\n3\nSEMAINES")
signal("SigS", C(15.4, 8, -8.4) * A(0, math.pi, 0), "ROUGE\n=\n3\nSEMAINES")
-- ardoise des jours (trottoir sud, face à la rue)
sign(F, "Days", V(2.4, 2.6, 0.2), C(5.5, 2.6, -11) * A(0, math.pi, 0) * A(R(-8), 0, 0), RGB(40, 55, 45), "JOUR\n1", RGB(250, 250, 250))
part(F, "DaysLeg", V(0.2, 1.4, 0.2), C(5.5, 1.2, -11.2), RGB(110, 80, 50), M.Wood)
-- la tente de M. Robert
local tent = model("Tent")
wedge(tent, "SideA", V(4, 3, 2), C(0, 1.5, -1), RGB(60, 140, 90), M.Fabric)
wedge(tent, "SideB", V(4, 3, 2), C(0, 1.5, 1) * A(0, math.pi, 0), RGB(60, 140, 90), M.Fabric)
part(tent, "Door", V(1.2, 1.8, 0.05), C(0, 0.9, -2.0), RGB(30, 70, 45), M.Fabric)
tent.WorldPivot = CFrame.new(); tent:PivotTo(C(0, -300, 0))
-- les échoppes sur le trottoir sud (face à la rue = +Z)
local function stall(x, txt, color)
	local f = folder("Stall")
	part(f, "Counter", V(3.6, 2.4, 1.4), C(x, 1.7, -12), color, M.Wood)
	part(f, "PostL", V(0.25, 6.5, 0.25), C(x - 1.7, 3.75, -12.6), RGB(120, 90, 60), M.Wood)
	part(f, "PostR", V(0.25, 6.5, 0.25), C(x + 1.7, 3.75, -12.6), RGB(120, 90, 60), M.Wood)
	sign(f, "Sign", V(3.4, 3, 0.25), C(x, 8.4, -12.6) * A(0, math.pi, 0), color, txt, RGB(255, 255, 255))
	return f
end
stall(-2, "BOULAN-\nGERIE", RGB(190, 110, 50))
local sc = stall(-10, "ÉCOLE", RGB(60, 110, 190))
part(sc, "Board", V(3, 1.8, 0.2), C(-10, 4.4, -12.7), RGB(30, 60, 40))
stall(-18, "COIF-\nFEUR", RGB(200, 70, 140))
for k = 0, 2 do ball(F, "Bread", V(1.2, 0.5, 0.5), C(-3 + k * 1, 3.1, -11.8), RGB(220, 170, 90)) end
-- inauguration : plaque + ruban
sign(F, "Plaque", V(3, 4.2, 0.3), C(20, 5.2, -12.5) * A(0, math.pi, 0), RGB(40, 70, 150), "PLACE\nDU\nFEU\nROUGE", RGB(255, 255, 255))
part(F, "PlaqueLeg", V(0.3, 3, 0.3), C(20, 1.8, -12.6), RGB(60, 60, 70), M.Metal)
local rb = model("Ribbon")
part(rb, "Ribbon", V(5, 0.35, 0.1), C(0, 0, 0), RGB(220, 30, 40), M.Fabric)
ball(rb, "Knot", V(0.7, 0.7, 0.3), C(0, 0, -0.05), RGB(220, 30, 40), M.Fabric)
rb.WorldPivot = CFrame.new(); rb:PivotTo(C(0, -300, 0))
-- arche de fleurs (mariage) à x = 28
local ar = folder("Arch")
for _, sx in ipairs({-1, 1}) do part(ar, "ArchPost", V(0.4, 7, 0.4), C(28 + sx * 2.6, 4, -12), RGB(250, 250, 250), M.Wood) end
part(ar, "ArchTop", V(5.6, 0.4, 0.4), C(28, 7.5, -12), RGB(250, 250, 250), M.Wood)
for k = -5, 5 do ball(ar, "Flower", V(0.8, 0.8, 0.8), C(28 + k * 0.5, 7.7 + (k % 2) * 0.3, -11.8), k % 2 == 0 and RGB(255, 140, 180) or RGB(255, 230, 240)) end
for k = 0, 6 do
	ball(ar, "Flower", V(0.7, 0.7, 0.7), C(25.4, 1 + k * 0.95, -11.8), k % 2 == 0 and RGB(255, 140, 180) or RGB(255, 255, 255))
	ball(ar, "Flower", V(0.7, 0.7, 0.7), C(30.6, 1 + k * 0.95, -11.8), k % 2 == 1 and RGB(255, 140, 180) or RGB(255, 255, 255))
end
-- baguette
local bag = model("Baguette")
part(bag, "Bread", V(0.4, 0.4, 2.6), C(0, 0, 0), RGB(215, 160, 80))
bag.WorldPivot = CFrame.new(); bag:PivotTo(C(0, -300, 0))

------------------------------------------------------------------ personnages
makeChar("Lina", {kid = true, torso = RGB(250, 190, 60), legs = RGB(60, 70, 140), hair = RGB(70, 40, 25), style = "tails"})
makeChar("Robert", {torso = RGB(150, 110, 80), legs = RGB(80, 70, 60), hair = RGB(220, 220, 220), hat = {kind = "beret", color = RGB(30, 30, 50)}, mustache = RGB(230, 230, 230), belly = true, longSleeves = true})
makeChar("Mayor", {torso = RGB(40, 40, 60), legs = RGB(40, 40, 60), hair = RGB(90, 70, 50), tie = RGB(200, 30, 40), longSleeves = true, scarf = RGB(30, 80, 200), glasses = RGB(120, 160, 200)})
makeChar("Bride", {torso = RGB(250, 250, 250), legs = RGB(250, 250, 250), hair = RGB(200, 140, 60), style = "long", longSleeves = true})
makeChar("Groom", {torso = RGB(25, 25, 30), legs = RGB(25, 25, 30), hair = RGB(30, 25, 20), tie = RGB(250, 250, 250), longSleeves = true, skin = RGB(160, 110, 80)})
makeChar("Baker", {torso = RGB(245, 245, 245), legs = RGB(60, 60, 70), hair = RGB(60, 40, 30), style = "bun", hat = {kind = "chef", color = RGB(250, 250, 250)}, apron = RGB(230, 230, 230)})
makeChar("Teacher", {torso = RGB(120, 60, 120), legs = RGB(50, 50, 70), hair = RGB(40, 30, 25), style = "bun", glasses = RGB(60, 60, 60), longSleeves = true})
makeChar("Pupil", {kid = true, torso = RGB(90, 200, 120), legs = RGB(50, 50, 80), hair = RGB(230, 200, 100), style = "spiky"})
makeChar("Hair", {torso = RGB(240, 120, 170), legs = RGB(40, 40, 50), hair = RGB(150, 60, 180), style = "curly"})
local cols = {RGB(220, 90, 90), RGB(90, 170, 220), RGB(120, 190, 100), RGB(240, 150, 60)}
for i = 1, 4 do
	makeChar("X" .. i, {torso = cols[i], legs = RGB(50, 50, 80), hair = ({RGB(40, 30, 20), RGB(200, 150, 70), RGB(120, 60, 30), RGB(30, 30, 30)})[i], style = ({"short", "long", "short", "bun"})[i], skin = i % 2 == 0 and RGB(160, 110, 80) or nil})
end
