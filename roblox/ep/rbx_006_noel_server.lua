-- Épisode : il neige tous les jours sauf à Noël
local WHITE = RGB(245, 248, 255)
if bp then bp.Color = RGB(235, 240, 248); bp.Material = M.Snow end
street(F, 0, 0, 200, {lit = true})
part(F, "SnowCover", V(400, 0.3, 300), C(0, 0.72, 0), WHITE, M.Snow)
local sk = part(F, "SnowSky", V(260, 1, 200), C(0, 70, 20), WHITE)
sk.Transparency = 1; sk.CastShadow = false
local pe = Instance.new("ParticleEmitter"); pe.Name = "Snow"; pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
pe.Color = ColorSequence.new(Color3.new(1, 1, 1)); pe.LightEmission = 0.4; pe.Size = NumberSequence.new(0.7)
pe.Lifetime = NumberRange.new(10, 14); pe.Rate = 500; pe.Speed = NumberRange.new(6, 9)
pe.EmissionDirection = Enum.NormalId.Bottom; pe.SpreadAngle = Vector2.new(15, 15); pe.Parent = sk
-- guirlandes
for x = -96, 96, 6 do
	ball(F, "Garland", V(0.6, 0.6, 0.6), C(x, 9 + math.sin(x) * 0.4, 7.6), ({RGB(255, 60, 60), RGB(255, 220, 60), RGB(60, 200, 90), RGB(80, 150, 255)})[(x / 6) % 4 + 1], M.Neon)
end
-- l'église au bout de la rue (toit plat accessible)
local ch = folder("Church")
part(ch, "Body", V(24, 18, 30), C(0, 9, 62), RGB(225, 215, 195), M.Brick)
part(ch, "RoofSnow", V(24.4, 0.5, 30.4), C(0, 18.25, 62), WHITE, M.Snow).Name = "SnowCover"
part(ch, "ParapetF", V(24.4, 1.6, 0.6), C(0, 19, 47), RGB(200, 190, 170), M.Brick)
part(ch, "Tower", V(8, 22, 8), C(0, 29, 73), RGB(225, 215, 195), M.Brick)
wedge(ch, "Spire1", V(8, 10, 4), C(0, 45, 71), RGB(90, 100, 120), M.Slate)
wedge(ch, "Spire2", V(8, 10, 4), C(0, 45, 75) * A(0, math.pi, 0), RGB(90, 100, 120), M.Slate)
part(ch, "Door", V(6, 10, 0.4), C(0, 5, 46.8), RGB(110, 60, 40), M.Wood)
part(ch, "Rose", V(5, 5, 0.3), C(0, 13, 46.8), RGB(200, 80, 160), M.Glass)
sign(ch, "ClockFace", V(5, 5, 0.3), C(0, 34, 68.8), RGB(250, 250, 240), "12", RGB(30, 30, 30))
part(ch, "Ladder", V(2, 18, 0.4), C(-10, 9, 46.6), RGB(140, 100, 60), M.Wood)
-- l'aspirateur du Père Noël
local vac = model("Vacuum")
part(vac, "Body", V(4, 3.5, 5), C(0, 1.75, 0), RGB(200, 30, 40), M.Metal)
cyl(vac, "Tank", 3, 3.2, C(0, 5, 0.5), RGB(220, 220, 230), M.Glass).Transparency = 0.3
ball(vac, "SnowIn", V(2.8, 2.6, 2.8), C(0, 4.8, 0.5), WHITE, M.Snow)
cyl(vac, "Hose", 9, 1.2, C(0, 8, -2) * A(R(-35), 0, 0), RGB(60, 60, 70))
cyl(vac, "Nozzle", 2, 2.4, C(0, 12, -4.8) * A(R(-35), 0, 0), RGB(60, 60, 70))
cyl(vac, "Wheel1", 0.5, 1.6, C(-2.2, 0.8, -1.8) * A(0, 0, R(90)), RGB(30, 30, 30))
cyl(vac, "Wheel2", 0.5, 1.6, C(2.2, 0.8, -1.8) * A(0, 0, R(90)), RGB(30, 30, 30))
part(vac, "Cord", V(0.3, 0.3, 8), C(0, 0.3, 6.5), RGB(30, 30, 30))
part(vac, "Plug", V(0.8, 0.8, 1.2), C(0, 0.4, 10.8), RGB(240, 240, 240))
local vpe = Instance.new("ParticleEmitter"); vpe.Name = "Blast"; vpe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
vpe.Color = ColorSequence.new(Color3.new(1, 1, 1)); vpe.Size = NumberSequence.new(1.6); vpe.Rate = 0; vpe.Speed = NumberRange.new(40, 60)
vpe.Lifetime = NumberRange.new(2, 3); vpe.SpreadAngle = Vector2.new(30, 30); vpe.EmissionDirection = Enum.NormalId.Top; vpe.Parent = vac.Nozzle
vac.WorldPivot = CFrame.new(); vac:PivotTo(C(4, 18.5, 56))
part(ch, "Socket", V(1.4, 1.4, 0.3), C(4, 19.2, 66.9), RGB(240, 240, 240))
-- traîneau et cadeaux
local sl = model("Sleigh")
part(sl, "Base", V(5, 1, 9), C(0, 1, 0), RGB(170, 30, 40), M.Wood)
part(sl, "Back", V(5, 3, 1), C(0, 2.5, 4), RGB(170, 30, 40), M.Wood)
part(sl, "SideL", V(0.5, 2, 9), C(-2.5, 2, 0), RGB(170, 30, 40), M.Wood)
part(sl, "SideR", V(0.5, 2, 9), C(2.5, 2, 0), RGB(170, 30, 40), M.Wood)
part(sl, "RunL", V(0.4, 0.4, 11), C(-2, 0.2, -0.5), RGB(230, 190, 60), M.Metal)
part(sl, "RunR", V(0.4, 0.4, 11), C(2, 0.2, -0.5), RGB(230, 190, 60), M.Metal)
sl.WorldPivot = CFrame.new(); sl:PivotTo(C(-6, 18.5, 60))
local gc = {RGB(230, 50, 50), RGB(60, 130, 230), RGB(80, 190, 90), RGB(250, 200, 50), RGB(180, 80, 200), RGB(250, 130, 40), RGB(240, 240, 240), RGB(60, 200, 200)}
for i = 1, 8 do
	local g = model("Gift" .. i)
	part(g, "Box", V(1.6, 1.4, 1.6), C(0, 0.7, 0), gc[i])
	part(g, "Rib1", V(1.65, 1.45, 0.3), C(0, 0.7, 0), RGB(255, 230, 120))
	part(g, "Rib2", V(0.3, 1.45, 1.65), C(0, 0.7, 0), RGB(255, 230, 120))
	g.WorldPivot = CFrame.new(); g:PivotTo(C(-6 + ((i - 1) % 2) * 1.8 - 0.9, 20, 58 + math.floor((i - 1) / 2) * 1.8 - 2))
end
-- la chambre de Rose (x = 300)
local rr = room(F, C(300, 0, 0), 22, 18, 12, RGB(250, 200, 210), RGB(150, 100, 70), {name = "RoseRoom", bright = 0.7})
part(rr, "Bed", V(6, 2, 9), C(296, 1.2, 3), RGB(255, 255, 255), M.Wood)
part(rr, "Mattress", V(5.6, 0.8, 8.6), C(296, 2.6, 3), RGB(245, 245, 250), M.Fabric)
part(rr, "Blanket", V(5.8, 1, 5), C(296, 3.2, 1.5), RGB(60, 170, 100), M.Fabric)
part(rr, "Win", V(6, 5, 0.2), C(303, 6.5, 8.6), RGB(20, 30, 70), M.Glass)
sign(rr, "Clock", V(3.4, 1.4, 0.3), C(300, 9.5, 8.5), RGB(20, 20, 20), "23:59", RGB(255, 60, 60))
-- le salon du Père Noël (x = -300)
local lr = room(F, C(-300, 0, 0), 24, 20, 12, RGB(170, 60, 60), RGB(120, 80, 55), {name = "SantaLiving", bright = 1.2})
part(lr, "Chair", V(5, 3, 4), C(-300, 1.5, 4), RGB(90, 50, 30), M.Fabric)
part(lr, "ChairBack", V(5, 5, 1), C(-300, 3.5, 6), RGB(90, 50, 30), M.Fabric)
local tv = sign(lr, "TV", V(7, 4, 0.5), C(-300, 4.5, -6) * A(0, math.pi, 0), RGB(20, 20, 30), "★ FILM DE NOËL ★", RGB(255, 230, 120))
part(lr, "Fire", V(5, 4, 2), C(-308, 2, 9), RGB(255, 140, 40), M.Neon)
-- le chien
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
part(dog, "Perfume", V(0.6, 0.9, 0.6), C(0.6, 2.7, -3.9), RGB(255, 120, 200), M.Glass)
dog.WorldPivot = CFrame.new(); dog:PivotTo(C(0, -300, 0))
sign(F, "ConsoleBox", V(1.8, 1.2, 0.4), C(0, -300, 0), RGB(30, 30, 40), "CONSOLE\nULTRA 5", RGB(80, 220, 255))
sign(F, "DollBox", V(1.4, 2, 0.4), C(0, -300, 0), RGB(255, 170, 210), "POUPÉE\nQUI PARLE", RGB(150, 30, 90))

------------------------------------------------------------------ personnages
makeChar("Kid", {kid = true, torso = RGB(70, 170, 110), legs = RGB(70, 170, 110), hair = RGB(220, 100, 40), style = "tails", longSleeves = true})
makeChar("Santa", {torso = RGB(200, 30, 40), legs = RGB(200, 30, 40), beard = RGB(250, 250, 250), longBeard = true, mustache = RGB(250, 250, 250), style = "bald", hat = {kind = "santa", color = RGB(200, 30, 40)}, belly = true, longSleeves = true})
makeChar("Mamie", {torso = RGB(150, 100, 190), legs = RGB(90, 70, 110), hair = RGB(220, 220, 225), style = "bun", glasses = RGB(40, 40, 40), longSleeves = true})
local mayor = makeChar("Mayor", {torso = RGB(40, 40, 50), legs = RGB(40, 40, 50), hair = RGB(130, 130, 130), mustache = RGB(130, 130, 130), longSleeves = true})
attach(mayor, "UpperTorso", V(0.5, 2.6, 2.3), C(0, 0, 0) * A(0, 0, R(35)) * C(0, 0, -0.1), RGB(40, 70, 200), nil, nil, "SashB")
-- bonnet de Père Noël pour Rose (placé par le client)
part(F, "RoseHat", V(1.3, 1.0, 1.3), C(0, -300, 0), RGB(200, 30, 40), M.Fabric)
part(F, "RoseHatBrim", V(1.45, 0.35, 1.45), C(0, -300, 0), RGB(250, 250, 250), M.Fabric)
