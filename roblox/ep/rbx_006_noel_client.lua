-- Épisode : Noël sans neige (client)
local kid, santa, mamie, mayor = get("Kid"), get("Santa"), get("Mamie"), get("Mayor")
local vac, sleigh, dog = get("Vacuum"), get("Sleigh"), get("Dog")
local snowSky, clock = get("SnowSky"), get("Clock")
local consoleBox, dollBox = get("ConsoleBox"), get("DollBox")
local rHat, rBrim = get("RoseHat"), get("RoseHatBrim")
local gifts, G0 = {}, {}
for i = 1, 8 do gifts[i] = get("Gift" .. i) end
local covers = {}
local V0, S0
INIT = function()
	for _, d in ipairs(F:GetDescendants()) do if d:IsA("BasePart") and d.Name == "SnowCover" then table.insert(covers, d) end end
	for i = 1, 8 do G0[i] = gifts[i]:GetPivot() end
	V0 = vac:GetPivot(); S0 = sleigh:GetPivot()
end
local function snow(on, rate)
	snowSky.Snow.Enabled = on; snowSky.Snow.Rate = rate or 500
	for _, c in ipairs(covers) do c.Transparency = on and 0 or 1 end
end
local coverK = 1
local function cover(k) if k ~= coverK then for _, c in ipairs(covers) do c.Transparency = 1 - k end; coverK = k end end
-- cheminées des maisons de la rue (même calcul que street())
local CH = {}
for x = -88, 80, 24 do table.insert(CH, V(x + 4.8, 20.5, 24.8)); table.insert(CH, V(x + 12 - 4.8, 20.5, -24.8)) end
local function hat(m, on)
	if not on then rHat.CFrame = HIDE; rBrim.CFrame = HIDE; return end
	local h = m.Head.CFrame
	rBrim.CFrame = h * C(0, 0.68, 0); rHat.CFrame = h * C(0.1, 1.2, 0.1) * A(0, 0, R(-15))
end
function RESET(t, i)
	night()
	for _, m in ipairs({kid, santa, mamie, mayor}) do hide(m) end
	dog:PivotTo(HIDE); consoleBox.CFrame = HIDE; dollBox.CFrame = HIDE
	if V0 then vac:PivotTo(V0); sleigh:PivotTo(S0); for k = 1, 8 do gifts[k]:PivotTo(G0[k]) end end
	vac.Nozzle.Blast.Rate = 0
	hat(kid, false)
end
local function giftFly(k, p) -- p : 0 sur le traîneau -> 1 dans la cheminée
	local a = G0[k].Position
	local b = CH[(k * 3) % #CH + 1]
	local mid = a:Lerp(b, p) + V(0, 30 * math.sin(math.pi * p), 0)
	gifts[k]:PivotTo(C(mid) * A(p * 9, p * 7, 0))
end
SCENES = {
	function(lt, t) -- il neige tous les jours, sauf à Noël
		day(); Lighting.ClockTime = 13; cc.Saturation = 0; snow(true)
		place(kid, 0, 0.9, -12, math.pi, {la = 150, ra = 150, laz = 30, raz = 30, nx = -25})
		if lt < 3 then
			cam.CFrame = shot(V(0, 18, -50), V(0, 6, 20), V(0, 12, -36), V(0, 6, 20), lt / 3)
		else
			cam.CFrame = closeMove(kid, 6, 4, 0.2, 1.0, (lt - 3) / 2.8)
		end
	end,
	function(lt, t) -- le 24 décembre à minuit, pouf
		local pouf = lt > 3.0
		snow(not pouf)
		if pouf and lt < 3.5 then flash.BackgroundTransparency = (lt - 3.0) * 2 end
		if lt < 2.4 then
			cam.CFrame = shot(V(0, 34, 50), V(0, 34, 68.8), V(0, 34, 58), V(0, 34, 68.8), lt / 2.4)
		else
			cam.CFrame = shot(V(-20, 14, -30), V(0, 4, 20), V(-16, 13, -26), V(0, 4, 20), (lt - 2.4) / 4.6)
		end
	end,
	function(lt, t) -- moi c'est Rose, je voulais comprendre
		snow(false)
		place(kid, 301.5, 0.4, 3, math.pi, P.idle(t))
		cam.CFrame = lt < 2.4 and closeMove(kid, 5, 4, 0.5, 0.4, lt / 2.4) or closeMove(kid, 4, 3.3, -0.4, 0.2, (lt - 2.4) / 3.1)
	end,
	function(lt, t) -- restée éveillée, un bruit sur le toit de l'église
		snow(false)
		if lt < 3.8 then
			kid:PivotTo(C(296, 4.2, 4.5) * A(0, math.pi, 0)); pose(kid, {ll = 90, rl = 90, nx = lt > 2.3 and -15 or 10, ny = lt > 2.3 and 40 or 0})
			if lt < 1.6 then cam.CFrame = shot(V(300, 9, 3), V(300, 9.5, 8.5), V(300, 9.3, 5), V(300, 9.5, 8.5), lt / 1.6)
			else cam.CFrame = closeMove(kid, 4.6, 3.6, 0.3, 0.4, (lt - 1.6) / 2.2) end
		else
			santa:PivotTo(C(0, 18.5 + rig(santa).H, 56) * A(0, math.pi, 0)); pose(santa, {la = 60, ra = 60})
			cam.CFrame = shot(V(10, 16, 20), V(0, 21, 56), V(7, 17, 28), V(0, 21, 56), (lt - 3.8) / 3.1)
		end
	end,
	function(lt, t) -- le Père Noël avec un énorme aspirateur
		snow(false)
		place(santa, 1, 18.5, 56, math.pi, {la = 60, ra = 60, le = 30, re = 30})
		vac:PivotTo(V0 * C(0, 0, 0) * A(0, 0.1 * math.sin(t * 2), 0))
		local z = lerp(46.5, 49, clamp(lt / 2, 0, 1))
		place(kid, -3, 18.5, z, 0, lt < 2 and walkP(t, 0.8) or P.scared(t))
		if lt < 3 then
			cam.CFrame = shot(V(-4, 23, 40), V(0, 20, 56), V(-3.5, 22, 43), V(0, 20.5, 56), lt / 3)
		else
			cam.CFrame = shot(V(1, 21.5, 50), V(3, 21, 56), V(1.5, 21.4, 51.5), V(3, 21, 56), (lt - 3) / 3.2)
		end
	end,
	function(lt, t) -- chut, je suis allergique, atchoum
		snow(false)
		local sneeze = lt > 3.8 and lt < 4.6
		place(santa, 1, 18.5, 56, math.pi, lt < 2.6 and {ra = 150, re = 120, raz = -25} or (sneeze and {nx = 35, la = 70, ra = 70, le = 90, re = 90} or talkP(t)))
		place(kid, -3, 18.5, 49, 0, P.idle(t))
		cam.CFrame = closeMove(santa, 5, 4, 0.25, 0.3, lt / 6.4) * (sneeze and shake(lt, 0.1) or CFrame.identity)
	end,
	function(lt, t) -- je débranche l'aspirateur
		snow(false)
		local pull = ease((lt - 1.2) / 0.6)
		place(kid, 4, 18.5, 64.4, 0, {ra = 60 - 30 * pull, la = 20})
		local plug = vac.Plug
		plug.CFrame = C(4, 19.2, lerp(66.6, 65.0, pull))
		cam.CFrame = shot(V(6.5, 21, 61), V(4, 19.2, 66.6), V(6, 20.5, 62.5), V(4, 19.2, 66.4), lt / 3.5)
	end,
	function(lt, t) -- la neige ressort, atchoum, les cadeaux tombent
		snow(lt > 0.6, 1200)
		vac.Nozzle.Blast.Rate = lt > 0.3 and 400 or 0
		place(kid, 4, 18.5, 62, 0, P.scared(t))
		local sneeze = lt > 2.0 and lt < 3.0
		place(santa, 1, 18.5, 56, math.pi, sneeze and {nx = 40, la = 70, ra = 70, le = 90, re = 90} or P.scared(t))
		if lt > 0.3 and lt < 0.8 then flash.BackgroundTransparency = 0.3 + lt end
		local gp = clamp((lt - 2.4) / 4, 0, 1)
		for k = 1, 8 do giftFly(k, gp * 0.35) end
		if lt < 2 then
			cam.CFrame = shot(V(-8, 24, 46), V(2, 22, 56), V(-7, 23.5, 47), V(2, 22, 56), lt / 2) * shake(lt, 0.15)
		else
			cam.CFrame = shot(V(-14, 24, 40), V(-4, 28, 60), V(-18, 22, 34), V(-4, 32, 60), (lt - 2) / 4.9) * (sneeze and shake(lt, 0.2) or CFrame.identity)
		end
	end,
	function(lt, t) -- dans toutes les cheminées, mais pas les bonnes
		snow(true)
		local gp = 0.35 + 0.65 * ease(lt / 3.8)
		for k = 1, 8 do giftFly(k, gp) end
		cam.CFrame = shot(V(-30, 40, -40), V(0, 12, 10), V(-20, 34, -50), V(0, 14, 10), lt / 4.7)
	end,
	function(lt, t) -- mamie, le chien, le maire
		snow(true)
		if lt < 2.2 then
			place(mamie, -40, 0.9, -9, 0, P.cheer(t))
			consoleBox.CFrame = mamie.RightHand.CFrame * C(0, -0.3, -0.6)
			cam.CFrame = closeMove(mamie, 6, 4.8, 0.15, -0.3, lt / 2.2)
		elseif lt < 4.4 then
			dog:PivotTo(C(0, 0.9, -9) * A(0, math.pi, 0) * C(0, math.abs(math.sin(t * 6)) * 0.3, 0))
			local h = dog.Head.Position
			cam.CFrame = shot(h + V(1.5, 0.6, -5), h, h + V(1, 0.4, -4), h, (lt - 2.2) / 2.2)
		else
			place(mayor, 40, 0.9, -9, 0, P.shrug(t))
			dollBox.CFrame = C(mayor.Head.Position + V(0, -2.2, -1.2))
			cam.CFrame = closeMove(mayor, 6, 4.8, -0.15, -0.4, (lt - 4.4) / 2.4)
		end
	end,
	function(lt, t) -- Rose fait la tournée, le Père Noël devant la télé
		snow(true)
		if lt < 3.6 then
			local x = lerp(-60, 30, lt / 3.6)
			sleigh:PivotTo(C(x, 32 + math.sin(lt * 2) * 1.5, -5) * A(0, -math.pi / 2, 0))
			place(kid, 0, 0, 0, 0, P.cheer(t))
			kid:PivotTo(sleigh:GetPivot() * C(0, 1.4 + rig(kid).H * 0.6, 0) * A(0, 0, 0))
			pose(kid, {ll = 90, rl = 90, la = 160, ra = 160, laz = 20, raz = 20})
			hat(kid, true)
			local p = sleigh:GetPivot().Position
			cam.CFrame = CFrame.lookAt(p + V(-4, 3, -11), p + V(0, 2, 0))
		else
			night()
			santa:PivotTo(C(-300, 2.5 + 1.0, 4) * A(0, math.pi, 0)); pose(santa, {ll = 90, rl = 90, lk = -90, rk = -90, la = 30, ra = 30})
			cam.CFrame = shot(V(-302, 6, -3), V(-300, 4.5, 4), V(-301, 5.5, -1.5), V(-300, 5, 4), (lt - 3.6) / 2.6)
		end
	end,
}
