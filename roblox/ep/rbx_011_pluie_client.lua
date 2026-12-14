-- Épisode : il pleut des objets perdus (client)
local chloe, papa, maman = get("Chloe"), get("Papa"), get("Maman")
local xs = {}
for i = 1, 5 do xs[i] = get("X" .. i) end
local objs = {}
for i = 1, 60 do objs[i] = get("O" .. i) end
local meteo, poster, net, lapin, cheese = get("Meteo"), get("Poster"), get("Net"), get("Lapinou"), get("Cheese")
local remote, teeth, stache = get("Remote"), get("Teeth"), get("Stache")
local OP = {}
INIT = function()
	local rnd = Random.new(7)
	for i = 1, 60 do OP[i] = {x = rnd:NextNumber(-22, 22), z = rnd:NextNumber(-9, 9), ph = rnd:NextNumber(0, 50), sp = rnd:NextNumber(9, 14), rx = rnd:NextNumber(1, 4), ry = rnd:NextNumber(1, 4)} end
end
-- pluie d'objets autour de (cx, cz) ; n = nombre d'objets
local function rain(t, n, cx, cz, k)
	k = k or 1
	for i = 1, 60 do
		if i <= n then
			local o = OP[i]
			local y = 45 - ((t * o.sp + o.ph) % 45)
			objs[i]:PivotTo(C((cx or 0) + o.x * k, y, (cz or 0) + o.z * k) * A(t * o.rx, t * o.ry, 0))
		else objs[i]:PivotTo(HIDE) end
	end
end
-- tas d'objets au sol
local function piles(kind)
	for i = 1, 60 do
		local o = OP[i]
		if i % 6 == kind or (kind == 0 and i % 6 <= 2) then
			objs[i]:PivotTo(C(o.x * 0.25, 0.5 + (i % 4) * 0.35, o.z * 0.3 - 1) * A(R(90), o.rx, 0))
		end
	end
end
function RESET(t, i)
	day()
	for _, m in ipairs({chloe, papa, maman}) do hide(m) end
	for _, m in ipairs(xs) do hide(m) end
	for _, m in ipairs(objs) do m:PivotTo(HIDE) end
	for _, m in ipairs({net, lapin, remote, teeth, stache}) do m:PivotTo(HIDE) end
	meteo.CFrame = HIDE; poster.CFrame = HIDE; cheese.CFrame = HIDE
end
local function netIn(m, up) net:PivotTo(m.RightHand.CFrame * C(0, 0, 0) * C(0, 3.2, -0.5) * A(R(up or 0), 0, 0)) end
local NETC = C(0.6, 0, 3.2)
SCENES = {
	function(lt, t) -- il ne pleut pas de l'eau...
		rain(t + 2, 60, 0, 4, 0.35)
		cam.CFrame = shot(V(0, 3, -6), V(0, 25, 6), V(0, 4, -8), V(0, 18, 8), lt / 4)
	end,
	function(lt, t) -- chaque mardi à midi
		rain(t, 40)
		if lt < 2.5 then
			meteo.CFrame = C(0, 6, 5)
			cam.CFrame = shot(V(0, 6, -4), V(0, 6, 8), V(0, 6, 1), V(0, 6, 8), lt / 2.5)
		else
			cam.CFrame = shot(V(-25, 14, -6), V(0, 4, 0), V(-18, 10, -8), V(0, 4, 0), (lt - 2.5) / 2.6)
		end
	end,
	function(lt, t) -- des chaussettes, des clés, des parapluies, des lunettes
		if lt < 3.4 then
			piles(0)
			cam.CFrame = shot(V(0, 5, -9), V(0, 1, -1), V(0, 3, -5), V(0, 1, -1), lt / 3.4)
		elseif lt < 5 then
			rain(t, 60)
			cam.CFrame = CFrame.lookAt(V(2, 8, -12), V(0, 10, 0))
		else
			rain(t, 60)
			cam.CFrame = shot(V(-6, 2, -10), V(-2, 14, 4), V(6, 2, -10), V(2, 14, 4), (lt - 5) / 2.9)
		end
	end,
	function(lt, t) -- tout le monde a un casque ; l'école fermée le mardi
		if lt < 2.2 then
			rain(t, 30)
			for k, m in ipairs(xs) do place(m, -8 + k * 3, 0.5, -1 + (k % 2) * 2, 0, k % 2 == 0 and P.lookUp() or P.idle(t + k)) end
			cam.CFrame = shot(V(-4, 5, -11), V(-1, 4, 0), V(1, 5, -11), V(1, 4, 0), lt / 2.2)
		else
			cam.CFrame = shot(V(152, 5, -2), V(153, 5, 14.5), V(154, 4.5, 4), V(155, 4, 14.5), (lt - 2.2) / 2.2)
		end
	end,
	function(lt, t) -- moi c'est Chloé : j'ai perdu Lapinou, je pleure
		place(chloe, 0, 0.5, 0, 0, P.sad())
		if lt < 3.5 then
			cam.CFrame = closeMove(chloe, 4.6, 3.2, 0.25, 0.2, lt / 3.5)
		else
			hide(chloe)
			poster.CFrame = C(0, 5, 6)
			cam.CFrame = shot(V(0, 5, -1), V(0, 5, 6), V(0, 5, 1.5), V(0, 5, 6), (lt - 3.5) / 3.2)
		end
	end,
	function(lt, t) -- au milieu de la place avec un très grand filet
		place(chloe, 0, 0.5, 0, 0, {ra = 170, re = 0, la = 150, le = 0})
		net:PivotTo(C(1.7, 4.8, -0.6))
		cam.CFrame = shot(V(0, 5, -16), V(0, 5, 0), V(0, 4, -9), V(0, 5.5, 0), lt / 4.8)
	end,
	function(lt, t) -- une télécommande, un dentier, une moustache
		place(chloe, 0, 0.5, 0, 0, {ra = 170, re = 0, la = 150, le = 0, nx = -25})
		net:PivotTo(C(1.7, 4.8, -0.6))
		local top = V(1.7, 8.5, -0.6)
		local items = {remote, teeth, stache}
		for k, it in ipairs(items) do
			local t0 = (k - 1) * 1.5
			local y = lt < t0 and 40 or math.max(top.Y, 25 - (lt - t0) * 14)
			if lt >= t0 then it:PivotTo(C(top.X + (k - 2) * 0.4, y, top.Z) * A(0, lt * 2, 0)) end
		end
		cam.CFrame = CFrame.lookAt(V(4.5, 4, -5), V(1.7, 10, -0.6))
	end,
	function(lt, t) -- quelque chose de très gros tombe du ciel : aaaah
		local y = math.max(2, 50 - lt * 12)
		papa:PivotTo(C(0.6, y + rig(papa).H, 0.5) * A(0, 0, R(math.sin(t * 6) * 15))); pose(papa, P.scared(t))
		place(chloe, -2.5, 0.5, -1.5, yawTo(3, 2), P.lookUp())
		if lt < 3.6 then
			local h = headOf(papa)
			cam.CFrame = CFrame.lookAt(V(0, 3, -6), h)
		else
			cam.CFrame = CFrame.lookAt(V(-1, 5, -10), V(0, 3, 0)) * shake(lt, math.max(0, 0.3 - (lt - 3.6) * 0.3))
		end
	end,
	function(lt, t) -- papa, perdu au rayon fromages
		papa:PivotTo(C(0.6, 0.5 + rig(papa).H, 0.5)); pose(papa, talkP(t, P.shrug()))
		cheese.CFrame = papa.Head.CFrame * C(0, 1.1, 0)
		cam.CFrame = closeMove(papa, 4.6, 3.4, 0.25, 0.4, lt / 4.8)
	end,
	function(lt, t) -- Lapinou dans ses bras, retrouvé sur un nuage
		papa:PivotTo(C(0.6, 0.5 + rig(papa).H, 0.5)); pose(papa, P.hold())
		lapin:PivotTo(papa.UpperTorso.CFrame * C(0, -0.2, -1.4))
		place(chloe, -1.8, 0.5, -1.6, yawTo(2.4, 2), lt > 2 and P.cheer(t) or P.lookUp())
		local l = lapin:GetPivot().Position
		cam.CFrame = shot(l + V(0.5, 0.6, -6), l, l + V(0.3, 0.4, -3.6), l + V(0, 0.4, 0), lt / 4.3)
	end,
	function(lt, t) -- on garde les deux ; papa passe à la machine
		if lt < 1.8 then
			place(maman, 297, 0.4, -1, R(20), talkP(t, P.shrug()))
			cam.CFrame = closeMove(maman, 4.5, 3.6, 0.3, 0.3, lt / 1.8)
		else
			papa:PivotTo(C(300, 3.3, 5) * A(0, 0, (lt - 1.8) * 6) * C(0, 0.6, 0)); pose(papa, {la = 170, ra = 170, ll = 20, rl = -20})
			cam.CFrame = CFrame.lookAt(V(300, 3.8, -3.5), V(300, 3.4, 3))
		end
	end,
}
