-- Épisode : le fantôme qui a peur des humains
street(F, 0, -40, 200, {lit = true, skipN = function(x) return math.abs(x) <= 16 end})
-- la maison n°13 (côté nord, face à la rue), x = 0
local hm = folder("House13")
local base = C(0, 0.5, -16)
part(hm, "Body", V(18, 16, 14), base * C(0, 8, 0), RGB(90, 90, 100), M.Concrete)
part(hm, "Roof1", V(20, 2, 16), base * C(0, 17, 0), RGB(40, 35, 45), M.Slate)
part(hm, "Roof2", V(15, 2, 11), base * C(0, 19, 0), RGB(40, 35, 45), M.Slate)
part(hm, "Roof3", V(8, 3, 6), base * C(0, 21.5, 0), RGB(40, 35, 45), M.Slate)
for _, sx in ipairs({-1, 1}) do
	local w = part(hm, "Win", V(3.5, 3.5, 0.4), base * C(sx * 5, 11, -7.1), RGB(40, 30, 20), M.Glass)
	part(hm, "Plank", V(4.4, 0.5, 0.3), base * C(sx * 5, 11, -7.35) * A(0, 0, R(sx * 25)), RGB(110, 80, 50), M.Wood)
	part(hm, "Plank", V(4.4, 0.5, 0.3), base * C(sx * 5, 11, -7.35) * A(0, 0, R(-sx * 25)), RGB(110, 80, 50), M.Wood)
end
part(hm, "WinGlow", V(3, 3, 0.2), base * C(-5, 11, -7.05), RGB(150, 255, 170), M.Neon)
part(F, "Door13", V(4, 7, 0.4), C(0, -300, 0), RGB(70, 45, 30), M.Wood)
sign(hm, "Num", V(2.4, 2.4, 0.2), base * C(0, 9, -7.15), RGB(30, 30, 30), "13", RGB(230, 230, 230))
for _, sx in ipairs({-1, 1}) do part(hm, "DeadTree", V(0.8, 9, 0.8), C(sx * 12, 4.5, -26) * A(0, 0, R(sx * 10)), RGB(60, 50, 40), M.Wood) end
part(hm, "Gate1", V(0.4, 4, 0.4), C(-2.5, 2, -27), RGB(30, 30, 30), M.Metal)
part(hm, "Gate2", V(0.4, 4, 0.4), C(2.5, 2, -27), RGB(30, 30, 30), M.Metal)
-- le salon hanté (x = 300)
local lv = room(F, C(300, 0, 0), 30, 20, 13, RGB(120, 110, 130), RGB(90, 70, 60), {name = "Haunted", bright = 0.9, wallMat = M.Fabric})
part(lv, "Sofa", V(10, 2, 3.5), C(300, 1.4, 6.5), RGB(110, 40, 50), M.Fabric)
part(lv, "SofaBack", V(10, 3, 1), C(300, 3, 8.4), RGB(110, 40, 50), M.Fabric)
part(lv, "Curtain1", V(3, 11, 0.6), C(310, 6, 8.8), RGB(130, 20, 30), M.Fabric)
part(lv, "Curtain2", V(3, 11, 0.6), C(313.2, 6, 8.8), RGB(130, 20, 30), M.Fabric)
part(lv, "Window", V(6, 7, 0.2), C(311.6, 7, 9.6), RGB(40, 50, 90), M.Glass)
part(lv, "Clock", V(3, 9, 2), C(289, 4.7, 8), RGB(90, 60, 40), M.Wood)
sign(lv, "Portrait", V(4, 5, 0.2), C(300, 8.5, 9.6), RGB(200, 180, 120), "Arrière-grand-\npapi\n1789", RGB(60, 40, 20))
-- porte intérieure avec chaînes
part(lv, "InDoor", V(4.5, 8, 0.4), C(287, 4.2, 2), RGB(80, 50, 35), M.Wood)
for k = -1, 1, 2 do part(lv, "Chain", V(5, 0.25, 0.25), C(287.3, 4.2 + k * 1.2, 2) * A(0, R(90), R(k * 20)), RGB(150, 150, 160), M.DiamondPlate) end
part(lv, "Padlock", V(0.9, 1.1, 0.5), C(286.9, 4.2, 2), RGB(220, 180, 60), M.Metal)
-- table des devoirs
tableP(lv, C(300, 0.4, 1), 6, 4)
sign(F, "Book", V(3.2, 2.2, 0.2), C(0, -300, 0), RGB(250, 245, 230), "HISTOIRE\nLa Révolution", RGB(130, 40, 40))
-- classe (x = -300)
local cl = room(F, C(-300, 0, 0), 28, 22, 13, RGB(250, 235, 190), RGB(170, 120, 80), {name = "Class", bright = 1.6})
sign(cl, "Board", V(14, 6, 0.3), C(-300, 6.5, 10.6), RGB(40, 70, 50), "Contrôle d'histoire", RGB(255, 255, 255))
sign(F, "Copy", V(2.6, 3.4, 0.1), C(0, -300, 0), RGB(255, 255, 255), "Louna\n\n20/20\nBravo !", RGB(200, 30, 30))
-- le fantôme (modèle mobile)
local g = model("Ghost")
local wh = RGB(245, 245, 250)
part(g, "Body", V(3.2, 3.6, 3.2), C(0, 0, 0), wh, M.SmoothPlastic, Enum.PartType.Ball)
part(g, "Skirt", V(3.6, 2.4, 3.6), C(0, -2, 0), wh)
for k = 0, 5 do
	local a = k * math.pi / 3
	wedge(g, "Fringe", V(1, 1, 1), C(math.cos(a) * 1.4, -3.6, math.sin(a) * 1.4) * A(0, -a, 0), wh)
end
for _, sx in ipairs({-0.6, 0.6}) do part(g, "Eye", V(0.7, 1.0, 0.3), C(sx, 0.4, -1.5), RGB(15, 15, 20), M.SmoothPlastic, Enum.PartType.Ball) end
part(g, "Mouth", V(0.7, 0.5, 0.2), C(0, -0.5, -1.55), RGB(15, 15, 20), M.SmoothPlastic, Enum.PartType.Ball)
for _, sx in ipairs({-1, 1}) do part(g, "Arm", V(0.8, 1.6, 0.8), C(sx * 1.9, -0.6, -0.3) * A(0, 0, R(sx * 30)), wh) end
for _, p in ipairs(g:GetChildren()) do if p:IsA("BasePart") and p.Name ~= "Eye" and p.Name ~= "Mouth" then p.Transparency = 0.1 end end
g.WorldPivot = CFrame.new(); g:PivotTo(C(0, -300, 0))
-- lampe de poche + goûter
local lamp = part(F, "Torch", V(0.4, 0.4, 1.4), C(0, -300, 0), RGB(240, 200, 40), M.Metal)
local sl = Instance.new("SpotLight"); sl.Face = Enum.NormalId.Front; sl.Angle = 50; sl.Range = 30; sl.Brightness = 4; sl.Color = RGB(255, 240, 200); sl.Shadows = true; sl.Parent = lamp
part(F, "Snack", V(1, 0.5, 0.7), C(0, -300, 0), RGB(200, 140, 70))

------------------------------------------------------------------ personnages
makeChar("Louna", {kid = true, torso = RGB(250, 180, 40), legs = RGB(60, 60, 110), hair = RGB(20, 20, 25), style = "curly", skin = RGB(150, 100, 70)})
makeChar("Teacher", {torso = RGB(90, 160, 200), legs = RGB(60, 60, 80), hair = RGB(190, 100, 40), style = "long", glasses = RGB(40, 40, 40), longSleeves = true})
local cols = {RGB(220, 90, 90), RGB(90, 170, 120), RGB(90, 150, 220)}
for i = 1, 3 do
	makeChar("K" .. i, {kid = true, torso = cols[i], legs = RGB(50, 50, 80), hair = ({RGB(40, 30, 20), RGB(200, 150, 70), RGB(120, 60, 30)})[i], style = ({"short", "long", "spiky"})[i]})
end
