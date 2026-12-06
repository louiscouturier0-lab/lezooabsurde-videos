-- Le Clos des Abonnés : anime tout côté client (fluide) + caméra + clap magenta de synchro.
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local W = workspace
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)

local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false
gui.DisplayOrder = 100; gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local cover = Instance.new("Frame"); cover.Size = UDim2.fromScale(1, 1); cover.BorderSizePixel = 0
cover.BackgroundColor3 = Color3.new(0, 0, 0); cover.Parent = gui

while not W:GetAttribute("EpisodeReady") do task.wait(0.1) end
local F = W:WaitForChild("Episode")
local lucas, kevin = F:WaitForChild("Lucas"), F:WaitForChild("Kevin")
local blocks, towers, clouds, town = F:WaitForChild("Blocks"), F:WaitForChild("Towers"), F:WaitForChild("Clouds"), F:WaitForChild("Town")
local moon = F:WaitForChild("Moon")
blocks:WaitForChild("B3"); towers:WaitForChild("K36"); clouds:WaitForChild("C7"); lucas:WaitForChild("Sash"); lucas:WaitForChild("Letter")
task.wait(1)
local cam = W.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 70

local function loadAnims(m)
	local hum = m:WaitForChild("Humanoid")
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local t = {}
	for k, id in pairs({idle = 507766388, walk = 507777826, cheer = 507770677, wave = 507770239, point = 507770453, laugh = 507770818, jump = 507765000}) do
		local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. id
		local tr = animator:LoadAnimation(a); tr.Looped = true
		t[k] = tr
	end
	t.current = nil
	return t
end
local LA, KA = loadAnims(lucas), loadAnims(kevin)
local function setAnim(A, name)
	if A.current == name then return end
	for k, tr in pairs(A) do if typeof(tr) == "Instance" and k ~= name then tr:Stop(0.15) end end
	A[name]:Play(0.15); A.current = name
end

local S = {0, 6.791, 11.179, 18.31, 25.911, 31.997, 42.635}
local TOTAL = S[7]
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function ease(x) x = clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local V, C = Vector3.new, CFrame.new
local function place(m, x, y, z, yaw) m:PivotTo(C(x, y + 3, z) * CFrame.Angles(0, yaw, 0)) end
local function setVis(folder, prefix, n)
	for _, p in ipairs(folder:GetChildren()) do
		local i = tonumber(p.Name:sub(#prefix + 1))
		if p.Name:sub(1, #prefix) == prefix and i then p.Transparency = (i <= n) and 0 or 1 end
	end
end
local function shot(p0, l0, p1, l1, x)
	local e = ease(x)
	return CFrame.lookAt(p0:Lerp(p1, e), l0:Lerp(l1, e))
end
local B = {blocks:WaitForChild("B1"), blocks:WaitForChild("B2"), blocks:WaitForChild("B3")}
local function drop(i, t, t0, x, z)
	if t < t0 then B[i].CFrame = C(0, -50, 0); return end
	local p = clamp((t - t0) / 0.35, 0, 1)
	local y = 2 + 14 * (1 - p) ^ 2
	if p >= 1 then local q = clamp((t - t0 - 0.35) / 0.25, 0, 1); y = 2 + 0.8 * math.sin(q * math.pi) * (1 - q) end
	B[i].CFrame = C(x, y, z)
end
local townShown = false
local function showTown(v)
	if townShown == v then return end
	townShown = v
	for _, d in ipairs(town:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = v and 0 or 1 end end
end

local T0 = os.clock() + 4.0
RunService.RenderStepped:Connect(function()
	local t = os.clock() - T0
	if t < -1.5 then cover.Visible = true; cover.BackgroundColor3 = Color3.new(0, 0, 0)
	elseif t < 0 then cover.Visible = true; cover.BackgroundColor3 = Color3.fromRGB(255, 0, 255)
	elseif t > TOTAL then cover.Visible = true; cover.BackgroundColor3 = Color3.new(0, 0, 0); return
	else cover.Visible = false end
	t = clamp(t, 0, TOTAL)
	local lucasSash, lucasLetter = lucas.Sash, lucas.Letter
	lucasSash.Transparency = 1; lucasLetter.Transparency = 1
	moon.CFrame = C(13, -200, 10)
	for _, c in ipairs(clouds:GetChildren()) do c.Position = V(c.Position.X, -200, c.Position.Z) end
	Lighting.ClockTime = 14
	Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
	showTown(false)

	if t < S[2] then -- S0 : Lucas arrive avec un bloc
		local lt = t - S[1]
		local x = lerp(-30, -6, ease(lt / 3.6))
		local walking = lt < 3.6
		place(lucas, x, 0, 0, walking and -math.pi / 2 or -0.5)
		setAnim(LA, walking and "walk" or "idle")
		B[1].CFrame = lucas.HumanoidRootPart.CFrame * C(0, 0.2, -2.6)
		B[2].CFrame = C(0, -50, 0); B[3].CFrame = C(0, -50, 0)
		place(kevin, 6, -20, 20, 0)
		setVis(towers, "L", 0); setVis(towers, "K", 0)
		cam.CFrame = shot(V(x, 6.5, -20), V(x, 4, 0), V(-6, 6.5, -18), V(-6, 4, 0), lt / (S[2] - S[1]))
	elseif t < S[3] then -- S1 : premier et deuxième bloc
		local lt = t - S[2]
		place(lucas, -6, 0, 0, -0.6)
		setAnim(LA, lt > 2.4 and "cheer" or "idle")
		drop(1, t, S[2] + 0.3, 1, 2); drop(2, t, S[2] + 1.6, 5.2, 2); B[3].CFrame = C(0, -50, 0)
		cam.CFrame = shot(V(-2.5, 7, -20), V(-2.5, 3.2, 1), V(-2.5, 6.5, -17), V(-2.5, 3.2, 1), lt / (S[3] - S[2]))
	elseif t < S[4] then -- S2 : Kévin derrière la haie
		local lt = t - S[3]
		local turn = ease((lt - 1.6) / 0.6)
		place(lucas, -6, 0, 0, lerp(-0.6, math.pi - 0.3, turn))
		setAnim(LA, "idle")
		drop(1, t, -10, 1, 2); drop(2, t, -10, 5.2, 2); drop(3, t, S[3] + 0.2, 9.4, 2)
		local rise = ease((lt - 0.9) / 0.7)
		place(kevin, 6, lerp(-6, 3.4, rise), 19.5, math.pi * 0.05)
		setAnim(KA, lt > 3.4 and "point" or "idle")
		cam.CFrame = shot(V(-6, 6.5, -14), V(-6, 4, 2), V(4, 9, -4), V(6, 8.5, 19.5), (lt - 0.8) / 2.6)
	elseif t < S[5] then -- S3 : la course aux étages
		local lt = t - S[4]
		local nl = 1 + math.floor(math.min(lt, 7.1) * 1.1)
		local nk = 1 + math.floor(math.min(lt, 7.1) * 2.2)
		setVis(towers, "L", nl); setVis(towers, "K", nk)
		for i = 1, 3 do B[i].CFrame = C(0, -50, 0) end
		place(lucas, -12, nl * 4, 8, -0.3); setAnim(LA, "cheer")
		place(kevin, 13, nk * 4, 10, 0.3); setAnim(KA, "laugh")
		local h = math.max(nl, nk) * 4
		cam.CFrame = shot(V(1, 10, -32), V(1, 10, 8), V(1, h * 0.6 + 8, -40 - h * 0.9), V(1, h * 0.55, 8), lt / (S[5] - S[4]))
	elseif t < S[6] then -- S4 : nuages et Lune
		local lt = t - S[5]
		Lighting.ClockTime = 17.6
		Lighting.OutdoorAmbient = Color3.fromRGB(170, 130, 150)
		setVis(towers, "L", 22); setVis(towers, "K", 34)
		place(lucas, -12, 88, 8, 0); place(kevin, 13, 136, 10, 0)
		moon.CFrame = C(13, 136 + 22, 10)
		for i, c in ipairs(clouds:GetChildren()) do
			c.Position = V(-12 + (i - 4) * 6 + math.sin(t + i) * 1.5, 84 + (i % 3) * 3, c.Position.Z)
		end
		cam.CFrame = shot(V(0, 5, -70), V(1, 70, 9), V(0, 5, -64), V(1, 100, 9), lt / (S[6] - S[5]))
	else -- S5 : la ville, Lucas maire
		local lt = t - S[6]
		showTown(true)
		setVis(towers, "L", 24); setVis(towers, "K", 36)
		for i = 1, 3 do B[i].CFrame = C(0, -50, 0) end
		place(lucas, -3, 0, -8, 0.25); setAnim(LA, "idle")
		place(kevin, 3.5, 0, -6.5, -0.45); setAnim(KA, lt > 3 and "point" or "idle")
		lucasSash.Transparency = 0; lucasLetter.Transparency = 0
		cam.CFrame = shot(V(-0.5, 6.5, -25), V(-0.5, 4.8, -6), V(-1, 5.8, -19), V(-1, 4.6, -6), lt / (S[7] - S[6]))
	end
end)
