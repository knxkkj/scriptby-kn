--[[
  ============================================================
   KN MODS  |  MYSTICAL RIDE  (Roblox)
   Script de executor  ->  Delta / Fluxus / Codex / Arceus /
                           Solara / Xeno / Hydrogen
   Nao precisa de root, nao precisa de PC.

   COMO USAR
   1) Abre o Roblox e entra no Mystical Ride
   2) Abre o executor e cola este script inteiro
   3) Executa
   4) Toca na bolinha "KN" no canto da tela
   5) Aba PET: melhorar pets + puxar os melhores (mitico/divino)
  ============================================================
]]

local Players   = game:GetService("Players")
local RunService= game:GetService("RunService")
local UIS       = game:GetService("UserInputService")
local Lighting  = game:GetService("Lighting")
local TService  = game:GetService("TweenService")
local Teleport  = game:GetService("TeleportService")

local LP = Players.LocalPlayer
if not LP then return end
local PG = LP:WaitForChild("PlayerGui")

-- limpa versao antiga
local old = PG:FindFirstChild("KN_MODS")
if old then old:Destroy() end

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
local F = {
	speed = false,  speedVal = 32,
	jump  = false,  jumpVal = 60,
	infjump = false,
	fly   = false,  flySpeed = 70,
	noclip = false,
	espP  = false,
	espM  = false,
	bright = false,
	auto  = false,  autoMs = 150,
	antiafk = false,
	sniff = false,

	-- PETS
	petUp    = false, petUpMs   = 800,
	petEvo   = false, petEvoMs  = 1500,
	petHatch = false, petHatchMs= 1200,
	petTrash = false,
	petEquip = false,
	minRarity = 6,          -- 6 = mitico (veja RARITY_NAME)
}

local scanResults = {}
local currentTab = 1

------------------------------------------------------------
-- HELPERS
------------------------------------------------------------
local function hum()
	local c = LP.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function hrp()
	local c = LP.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function tpTo(pos)
	local r = hrp()
	if r then
		r.CFrame = CFrame.new(pos + Vector3.new(0, 6, 0))
	end
end

------------------------------------------------------------
-- GUI BASE
------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "KN_MODS"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 9999
gui.Parent = PG

-- bolinha
local bubble = Instance.new("TextButton")
bubble.Size = UDim2.fromOffset(48, 48)
bubble.Position = UDim2.new(0, 10, 0.42, 0)
bubble.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
bubble.Text = "KN"
bubble.TextColor3 = Color3.fromRGB(255, 255, 255)
bubble.Font = Enum.Font.GothamBold
bubble.TextSize = 16
bubble.BorderSizePixel = 0
bubble.AutoButtonColor = false
bubble.Parent = gui
local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bubble
local bs = Instance.new("UIStroke"); bs.Color = Color3.fromRGB(130, 90, 255); bs.Thickness = 2; bs.Parent = bubble

-- painel
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(300, 392)
panel.Position = UDim2.new(0.5, -150, 0.5, -196)
panel.BackgroundColor3 = Color3.fromRGB(16, 16, 21)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 12); pc.Parent = panel
local ps = Instance.new("UIStroke"); ps.Color = Color3.fromRGB(60, 46, 110); ps.Thickness = 1; ps.Parent = panel

-- header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = Color3.fromRGB(26, 20, 44)
header.BorderSizePixel = 0
header.Parent = panel
local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(0, 12); hc.Parent = header

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(12, 0)
title.Size = UDim2.new(1, -60, 1, 0)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextColor3 = Color3.fromRGB(235, 230, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "KN MODS  |  Mystical Ride"
title.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -38, 0, 7)
close.BackgroundColor3 = Color3.fromRGB(50, 30, 40)
close.Text = "X"
close.TextColor3 = Color3.fromRGB(255, 160, 160)
close.Font = Enum.Font.GothamBold
close.TextSize = 14
close.BorderSizePixel = 0
close.AutoButtonColor = false
close.Parent = header
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 8); cc.Parent = close

-- abas
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 32)
tabBar.Position = UDim2.fromOffset(8, 50)
tabBar.BackgroundTransparency = 1
tabBar.Parent = panel
local tl = Instance.new("UIListLayout")
tl.FillDirection = Enum.FillDirection.Horizontal
tl.Padding = UDim.new(0, 4)
tl.Parent = tabBar

-- conteudo
local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -16, 1, -96)
content.Position = UDim2.fromOffset(8, 88)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 3
content.ScrollBarImageColor3 = Color3.fromRGB(110, 80, 220)
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = panel

local holder = Instance.new("Frame")
holder.Size = UDim2.new(1, 0, 0, 0)
holder.BackgroundTransparency = 1
holder.AutomaticSize = Enum.AutomaticSize.Y
holder.Parent = content
local hl = Instance.new("UIListLayout")
hl.Padding = UDim.new(0, 6)
hl.SortOrder = Enum.SortOrder.LayoutOrder
hl.Parent = holder

------------------------------------------------------------
-- WIDGETS
------------------------------------------------------------
local function newRow(h)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, h or 34)
	f.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
	f.BorderSizePixel = 0
	f.Parent = holder
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = f
	return f
end

local function addHeader(text)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 20)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 11
	l.TextColor3 = Color3.fromRGB(130, 120, 170)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = string.upper(text)
	l.Parent = holder
end

local function addToggle(text, key, cb)
	local row = newRow(34)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromScale(1, 1)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.Size = UDim2.new(1, -80, 1, 0)
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 13
	lbl.TextColor3 = Color3.fromRGB(232, 232, 238)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = text
	lbl.Parent = row

	local st = Instance.new("TextLabel")
	st.BackgroundTransparency = 1
	st.Position = UDim2.new(1, -68, 0, 0)
	st.Size = UDim2.new(0, 58, 1, 0)
	st.Font = Enum.Font.GothamBold
	st.TextSize = 12
	st.TextXAlignment = Enum.TextXAlignment.Right
	st.Parent = row

	local function paint()
		if F[key] then
			st.Text = "ON"
			st.TextColor3 = Color3.fromRGB(120, 255, 165)
			row.BackgroundColor3 = Color3.fromRGB(46, 34, 82)
		else
			st.Text = "OFF"
			st.TextColor3 = Color3.fromRGB(135, 135, 148)
			row.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
		end
	end
	paint()

	btn.MouseButton1Click:Connect(function()
		F[key] = not F[key]
		paint()
		if cb then pcall(cb, F[key]) end
	end)
end

local function addSlider(text, key, minV, maxV, step)
	local row = newRow(34)

	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.Size = UDim2.new(1, -116, 1, 0)
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.TextColor3 = Color3.fromRGB(220, 220, 228)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = text
	lbl.Parent = row

	local function mkBtn(txt, x, delta, color)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(26, 26)
		b.Position = UDim2.new(1, x, 0.5, -13)
		b.BackgroundColor3 = color
		b.Text = txt
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 16
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.Parent = row
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 7); c.Parent = b
		b.MouseButton1Click:Connect(function()
			F[key] = math.clamp(F[key] + delta, minV, maxV)
		end)
		return b
	end

	local val = Instance.new("TextLabel")
	val.BackgroundTransparency = 1
	val.Position = UDim2.new(1, -80, 0, 0)
	val.Size = UDim2.new(0, 44, 1, 0)
	val.Font = Enum.Font.GothamBold
	val.TextSize = 13
	val.TextColor3 = Color3.fromRGB(150, 255, 190)
	val.Text = tostring(F[key])
	val.Parent = row
	local function refresh() val.Text = tostring(F[key]) end

	mkBtn("-", -112, -step, Color3.fromRGB(52, 40, 88))
	mkBtn("+", -30,  step, Color3.fromRGB(52, 40, 88))

	-- atualiza o rotulo quando muda
	task.spawn(function()
		while row.Parent do
			refresh()
			task.wait(0.2)
		end
	end)
end

local function addButton(text, cb, color)
	local row = newRow(34)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromScale(1, 1)
	b.BackgroundColor3 = color or Color3.fromRGB(34, 30, 48)
	b.Text = text
	b.TextColor3 = Color3.fromRGB(225, 220, 245)
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 12
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Parent = row
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b
	b.MouseButton1Click:Connect(function()
		if cb then pcall(cb) end
	end)
end

------------------------------------------------------------
-- LOG
------------------------------------------------------------
local logLines = {}
local logLabel

local function knLog(s)
	table.insert(logLines, s)
	while #logLines > 150 do table.remove(logLines, 1) end
	if logLabel and logLabel.Parent then
		logLabel.Text = table.concat(logLines, "\n")
	end
end

------------------------------------------------------------
-- MOVIMENTO
------------------------------------------------------------
local flyBV, flyBG
local flyPad, flyKeys = nil, { f = 0, b = 0, l = 0, r = 0, u = 0, d = 0 }

local function stopFly()
	flyKeys.f, flyKeys.b, flyKeys.l, flyKeys.r, flyKeys.u, flyKeys.d = 0,0,0,0,0,0
	if flyBV then flyBV:Destroy(); flyBV = nil end
	if flyBG then flyBG:Destroy(); flyBG = nil end
	if flyPad then flyPad.Visible = false end
end

local function makeFlyPad()
	if flyPad then flyPad.Visible = true return end
	local pad = Instance.new("Frame")
	pad.Size = UDim2.fromOffset(190, 120)
	pad.Position = UDim2.new(0, 10, 1, -240)
	pad.BackgroundTransparency = 1
	pad.Visible = F.fly
	pad.Parent = gui

	local function mk(txt, x, y, key)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(58, 34)
		b.Position = UDim2.fromOffset(x, y)
		b.BackgroundColor3 = Color3.fromRGB(24, 20, 40)
		b.BackgroundTransparency = 0.15
		b.Text = txt
		b.TextColor3 = Color3.fromRGB(220, 210, 255)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 14
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.Parent = pad
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b

		b.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				flyKeys[key] = 1
			end
		end)
		b.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				flyKeys[key] = 0
			end
		end)
	end

	mk("^", 66, 0, "f")
	mk("v", 66, 78, "d")
	mk("<", 4, 39, "l")
	mk(">", 128, 39, "r")
	mk("SUBIR", 66, 39, "u")
	flyPad = pad
end

RunService.RenderStepped:Connect(function()
	if not F.fly then return end
	local r = hrp()
	if not r then return end
	local cam = workspace.CurrentCamera
	if not cam then return end

	if not flyBV or flyBV.Parent ~= r then
		if flyBV then flyBV:Destroy() end
		if flyBG then flyBG:Destroy() end
		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		flyBV.Velocity = Vector3.zero
		flyBV.Parent = r
		flyBG = Instance.new("BodyGyro")
		flyBG.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
		flyBG.P = 3000
		flyBG.CFrame = r.CFrame
		flyBG.Parent = r
	end

	local look  = cam.CFrame.LookVector
	local right = cam.CFrame.RightVector
	local move = Vector3.zero

	if flyKeys.f == 1 or UIS:IsKeyDown(Enum.KeyCode.W) then move = move + look end
	if flyKeys.b == 1 or UIS:IsKeyDown(Enum.KeyCode.S) then move = move - look end
	if flyKeys.r == 1 or UIS:IsKeyDown(Enum.KeyCode.D) then move = move + right end
	if flyKeys.l == 1 or UIS:IsKeyDown(Enum.KeyCode.A) then move = move - right end
	if flyKeys.u == 1 or UIS:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
	if flyKeys.d == 1 or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end

	if move.Magnitude > 0 then
		flyBV.Velocity = move.Unit * F.flySpeed
	else
		flyBV.Velocity = Vector3.zero
	end
	flyBG.CFrame = CFrame.new(r.Position) * (cam.CFrame - cam.CFrame.Position)
end)

UIS.JumpRequest:Connect(function()
	if F.infjump then
		local h = hum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

RunService.Heartbeat:Connect(function()
	local h = hum()
	if h then
		if F.speed then h.WalkSpeed = F.speedVal end
		if F.jump then
			h.UseJumpPower = true
			h.JumpPower = F.jumpVal
			h.JumpHeight = F.jumpVal / 7
		end
	end
	if F.noclip then
		local c = LP.Character
		if c then
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end
	end
end)

------------------------------------------------------------
-- ESP
------------------------------------------------------------
local espList = {}

local function clearEsp()
	for _, o in pairs(espList) do
		pcall(function() if o.Destroy then o:Destroy() end end)
	end
	espList = {}
end

local function attachEsp(model, color, label)
	if not model or not model.Parent then return end
	local key = model

	if not espList[key] then
		local h = Instance.new("Highlight")
		h.Name = "KN_ESP"
		h.FillColor = color
		h.FillTransparency = 0.55
		h.OutlineColor = color
		h.OutlineTransparency = 0
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Adornee = model
		h.Parent = model
		espList[key] = h
	end

	local part = model.PrimaryPart or model:FindFirstChild("Head")
	if part and not part:FindFirstChild("KN_TAG") then
		local bb = Instance.new("BillboardGui")
		bb.Name = "KN_TAG"
		bb.Size = UDim2.fromOffset(140, 32)
		bb.StudsOffset = Vector3.new(0, 3, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = part
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.GothamBold
		t.TextSize = 11
		t.TextColor3 = color
		t.TextStrokeTransparency = 0.3
		t.Text = label or model.Name
		t.Parent = bb
		bb.Parent = part
	end
end

local function removeEspFrom(model)
	local h = espList[model]
	if h then pcall(function() h:Destroy() end) espList[model] = nil end
	local part = model and (model.PrimaryPart or model:FindFirstChild("Head"))
	local tag = part and part:FindFirstChild("KN_TAG")
	if tag then pcall(function() tag:Destroy() end) end
end

local function isNpcModel(m)
	if not m:IsA("Model") then return false end
	if Players:GetPlayerFromCharacter(m) then return false end
	if m == LP.Character then return false end
	local h = m:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then return false end
	return (m.PrimaryPart or m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart")) ~= nil
end

task.spawn(function()
	while gui.Parent do
		task.wait(1.5)

		if F.espP then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LP and p.Character then
					local r = hrp()
					local root = p.Character:FindFirstChild("HumanoidRootPart")
					local dist = (r and root) and math.floor((r.Position - root.Position).Magnitude) or 0
					attachEsp(p.Character, Color3.fromRGB(255, 90, 90), p.Name .. " [" .. dist .. "]")
				end
			end
		end

		if F.espM then
			local count = 0
			for _, m in ipairs(workspace:GetChildren()) do
				if count > 120 then break end
				if isNpcModel(m) then
					count = count + 1
					local r = hrp()
					local root = m.PrimaryPart or m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart")
					local dist = (r and root) and math.floor((r.Position - root.Position).Magnitude) or 0
					attachEsp(m, Color3.fromRGB(120, 255, 160), m.Name .. " [" .. dist .. "]")
				end
			end
		end
	end
end)

------------------------------------------------------------
-- FULLBRIGHT
------------------------------------------------------------
local savedLight = nil
local function setBright(on)
	if on then
		if not savedLight then
			savedLight = { b = Lighting.Brightness, f = Lighting.FogEnd, a = Lighting.Ambient }
		end
		Lighting.Brightness = 2.5
		Lighting.FogEnd = 1e6
		Lighting.Ambient = Color3.fromRGB(160, 160, 160)
	elseif savedLight then
		Lighting.Brightness = savedLight.b
		Lighting.FogEnd = savedLight.f
		Lighting.Ambient = savedLight.a
		savedLight = nil
	end
end

------------------------------------------------------------
-- SCAN / FARM
------------------------------------------------------------
local function scanMobs()
	local out = {}
	local r = hrp()
	local seen = 0
	for _, m in ipairs(workspace:GetChildren()) do
		seen = seen + 1
		if isNpcModel(m) then
			local root = m.PrimaryPart or m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart")
			if root then
				local dist = r and math.floor((root.Position - r.Position).Magnitude) or 0
				table.insert(out, { model = m, name = m.Name, pos = root.Position, dist = dist })
			end
		end
	end
	table.sort(out, function(a, b) return a.dist < b.dist end)
	return out
end

local function tpNearest()
	local list = scanMobs()
	if #list == 0 then
		knLog("Nenhuma criatura encontrada perto.")
		return
	end
	tpTo(list[1].pos)
	knLog("Teleportado para: " .. list[1].name)
end

-- auto lasso / auto ferramenta
task.spawn(function()
	while gui.Parent do
		task.wait(math.max(F.autoMs, 50) / 1000)
		if F.auto then
			local c = LP.Character
			local tool = c and c:FindFirstChildOfClass("Tool")
			if tool then pcall(function() tool:Activate() end) end
		end
	end
end)

------------------------------------------------------------
-- ANTI AFK
------------------------------------------------------------
local afkConn
local function setAntiAfk(on)
	if on then
		if not afkConn then
			afkConn = LP.Idled:Connect(function()
				local vu = game:GetService("VirtualUser")
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end)
		end
	else
		if afkConn then afkConn:Disconnect(); afkConn = nil end
	end
end

------------------------------------------------------------
-- REMOTE SNIFFER
------------------------------------------------------------
local seenRemotes = {}
local function hookRemotes()
	local ok = pcall(function()
		local mt = getrawmetatable(game)
		local oldNamecall = mt.__namecall
		setreadonly(mt, false)
		mt.__namecall = newcclosure(function(self, ...)
			local method = getnamecallmethod()
			if method == "FireServer" and typeof(self) == "Instance" and self:IsA("RemoteEvent") then
				local n = self:GetFullName()
				if not seenRemotes[n] then
					seenRemotes[n] = true
					knLog("> " .. n)
				end
			end
			return oldNamecall(self, ...)
		end)
		setreadonly(mt, true)
	end)
	if not ok then knLog("Hook nao disponivel neste executor.") end
end

------------------------------------------------------------
-- PETS  (v2)  -- melhorar + pegar os melhores (mitico/divino)
------------------------------------------------------------
local unpack = table.unpack or unpack

local ACCENT = {
	["á"]="a",["à"]="a",["â"]="a",["ã"]="a",["ä"]="a",["Á"]="A",["À"]="A",["Â"]="A",["Ã"]="A",["Ä"]="A",
	["é"]="e",["è"]="e",["ê"]="e",["ë"]="e",["É"]="E",["È"]="E",["Ê"]="E",["Ë"]="E",
	["í"]="i",["ì"]="i",["î"]="i",["ï"]="i",["Í"]="I",["Ì"]="I",["Î"]="I",["Ï"]="I",
	["ó"]="o",["ò"]="o",["ô"]="o",["õ"]="o",["ö"]="o",["Ó"]="O",["Ò"]="O",["Ô"]="O",["Õ"]="O",["Ö"]="O",
	["ú"]="u",["ù"]="u",["û"]="u",["ü"]="u",["Ú"]="U",["Ù"]="U",["Û"]="U",["Ü"]="U",
	["ç"]="c",["Ç"]="C",["ñ"]="n",["Ñ"]="N",
}

local function norm(s)
	s = tostring(s or "")
	for a, b in pairs(ACCENT) do s = s:gsub(a, b) end
	return string.lower(s)
end

-- quanto maior, melhor o pet
local RARITY = {
	["comum"]=1, ["common"]=1, ["basico"]=1, ["basic"]=1, ["normal"]=1,
	["incomum"]=2, ["uncommon"]=2,
	["raro"]=3, ["rare"]=3,
	["epico"]=4, ["epic"]=4,
	["lendario"]=5, ["legendary"]=5,
	["mitico"]=6, ["mythic"]=6, ["mythical"]=6,
	["divino"]=7, ["divine"]=7, ["celestial"]=7,
	["secreto"]=8, ["secret"]=8, ["exclusivo"]=8,
	["god"]=9, ["godly"]=9, ["deus"]=9,
}
local RARITY_NAME = { "Comum", "Incomum", "Raro", "Épico", "Lendário", "Mítico", "Divino", "Secreto", "Deus" }

local function rarityOfName(name)
	local n = norm(name)
	local best = 0
	for k, v in pairs(RARITY) do
		if v > best and string.find(n, k, 1, true) then best = v end
	end
	return best
end

-- le nome / raridade / nivel / dano de um pet (atributos, value objects, nome)
local function readPet(obj)
	local best = rarityOfName(obj.Name)
	local lvl, dmg = nil, nil

	local okA, attrs = pcall(function() return obj:GetAttributes() end)
	if okA and attrs then
		for k, v in pairs(attrs) do
			local nk = norm(k)
			if type(v) == "string" then
				local rr = rarityOfName(v)
				if rr > best then best = rr end
			elseif type(v) == "number" then
				if string.find(nk, "level") or string.find(nk, "nivel") or string.find(nk, "lvl") or string.find(nk, "nvl") then
					lvl = v
				end
				if string.find(nk, "damage") or string.find(nk, "dano") or string.find(nk, "power") or string.find(nk, "forca") then
					dmg = v
				end
			end
		end
	end

	local okD, desc = pcall(function() return obj:GetDescendants() end)
	if okD and desc then
		local c = 0
		for _, d in ipairs(desc) do
			c = c + 1
			if c > 400 then break end
			if d:IsA("StringValue") then
				local dn = norm(d.Name)
				if string.find(dn, "rarity") or string.find(dn, "raridade") or string.find(dn, "tier") or string.find(dn, "rank") then
					local rr = rarityOfName(d.Value)
					if rr > best then best = rr end
				end
			elseif d:IsA("NumberValue") or d:IsA("IntValue") then
				local dn = norm(d.Name)
				if string.find(dn, "level") or string.find(dn, "nivel") or string.find(dn, "lvl") then lvl = d.Value end
				if string.find(dn, "damage") or string.find(dn, "dano") or string.find(dn, "power") then dmg = d.Value end
			end
		end
	end

	return {
		obj = obj, name = obj.Name, rarity = best,
		rname = RARITY_NAME[best] or "?",
		level = lvl, dmg = dmg,
	}
end

-- pastas onde o jogo costuma guardar os pets
local containerCache, containerCacheT = nil, 0

local function petContainers(force)
	local now = os.clock()
	if containerCache and not force and (now - containerCacheT) < 5 then
		return containerCache
	end

	local out, seen = {}, {}
	local function add(c)
		if c and not seen[c] then seen[c] = true; table.insert(out, c) end
	end

	local function dig(inst, depth)
		if not inst or depth < 0 then return end
		local ok, kids = pcall(function() return inst:GetChildren() end)
		if not ok then return end
		for _, c in ipairs(kids) do
			local n = norm(c.Name)
			if string.find(n, "pet", 1, true) or string.find(n, "animal", 1, true)
				or string.find(n, "inventario", 1, true) or string.find(n, "inventory", 1, true)
				or string.find(n, "colecao", 1, true) or string.find(n, "collection", 1, true) then
				add(c)
			end
			if depth > 0 and (c:IsA("Folder") or c:IsA("Configuration") or c:IsA("Model")) then
				dig(c, depth - 1)
			end
		end
	end

	dig(LP, 2)
	if LP.Character then dig(LP.Character, 1) end
	dig(game:GetService("ReplicatedStorage"), 2)
	dig(workspace, 1)

	containerCache, containerCacheT = out, now
	return out
end

local petList = {}

local function looksLikePet(obj, info)
	if obj:IsA("GuiObject") or obj:IsA("ScreenGui") or obj:IsA("LayerCollector")
		or obj:IsA("LuaSourceContainer") or obj:IsA("BaseScript") then
		return false
	end
	if info.rarity > 0 or info.level then return true end
	local n = norm(obj.Name)
	if string.find(n, "pet", 1, true) or string.find(n, "animal", 1, true) then return true end
	return false
end

local function scanPets()
	local out, seen = {}, {}

	for _, cont in ipairs(petContainers()) do
		local ok, kids = pcall(function() return cont:GetChildren() end)
		if ok then
			for _, c in ipairs(kids) do
				if not seen[c] then
					seen[c] = true
					local info = readPet(c)
					if looksLikePet(c, info) then table.insert(out, info) end
				end
			end
		end
	end

	for _, m in ipairs(workspace:GetChildren()) do
		if not seen[m] and (m:IsA("Model") or m:IsA("Folder")) then
			local r = rarityOfName(m.Name)
			if r > 0 or string.find(norm(m.Name), "pet", 1, true) then
				seen[m] = true
				local info = readPet(m)
				info.rarity = math.max(info.rarity, r)
				info.rname = RARITY_NAME[info.rarity] or "?"
				table.insert(out, info)
			end
		end
	end

	table.sort(out, function(a, b)
		if a.rarity ~= b.rarity then return a.rarity > b.rarity end
		return (a.level or 0) > (b.level or 0)
	end)

	petList = out
	return out
end

-- remotes do jogo (o mapa real depende do jogo, por isso leio em tempo real)
local PET_KW = {
	"pet","pets","egg","ovo","hatch","chocar","upgrade","melhorar","evolve","evoluir",
	"merge","fundir","combine","combinar","fusion","feed","alimentar","level","nivel",
	"rank","star","estrela","summon","invocar","tame","domar","equip","equipar",
	"rarity","raridade","delete","trash","sell","vender","claim","resgatar",
	"inventory","inventario","colecao","collection",
}

local petRemotes = {}

local function scanPetRemotes()
	local out, seen = {}, {}
	local roots = { game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst"), workspace }

	for _, root in ipairs(roots) do
		pcall(function()
			local n = 0
			for _, d in ipairs(root:GetDescendants()) do
				n = n + 1
				if n > 25000 then break end
				if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
					local nm = norm(d.Name)
					for _, kw in ipairs(PET_KW) do
						if string.find(nm, kw, 1, true) then
							if not seen[d] then
								seen[d] = true
								table.insert(out, d)
							end
							break
						end
					end
				end
			end
		end)
	end

	petRemotes = out
	return out
end

-- dispara o remote tentando os formatos de argumento mais comuns
local function firePetRemote(rem, packs)
	for _, args in ipairs(packs) do
		local ok = pcall(function()
			if rem:IsA("RemoteFunction") then
				rem:InvokeServer(unpack(args))
			else
				rem:FireServer(unpack(args))
			end
		end)
		if ok then return true end
	end
	return false
end

local UP_KEYS    = { "upgrade","melhorar","level","nivel","lvl","rank","star","estrela","feed","alimentar" }
local EVO_KEYS   = { "evolve","evoluir","evolucao","merge","fundir","combinar","combine","fusion","ascend","ascender" }
local HATCH_KEYS = { "hatch","chocar","egg","ovo","summon","invocar","roll","spin","claim","resgatar" }
local TRASH_KEYS = { "delete","trash","sell","vender","descartar","discard","remove","destroy","apagar" }
local EQUIP_KEYS = { "equip","equipar","selectpet","setpet" }

local function remotesWith(keys)
	if #petRemotes == 0 then scanPetRemotes() end
	local out = {}
	for _, r in ipairs(petRemotes) do
		local nm = norm(r.Name)
		for _, k in ipairs(keys) do
			if string.find(nm, k, 1, true) then table.insert(out, r); break end
		end
	end
	return out
end

local function findEggNames()
	local names, seen = {}, {}
	local function scan(root)
		pcall(function()
			local n = 0
			for _, d in ipairs(root:GetDescendants()) do
				n = n + 1
				if n > 20000 then break end
				local nm = norm(d.Name)
				if not seen[nm] and (string.find(nm, "egg", 1, true) or string.find(nm, "ovo", 1, true)) then
					seen[nm] = true
					table.insert(names, d.Name)
					if #names >= 25 then break end
				end
			end
		end)
	end
	scan(game:GetService("ReplicatedStorage"))
	scan(workspace)
	return names
end

-- acao generica nos pets (upgrade / evolve / merge)
local function doPetAction(keys, cap)
	local rems = remotesWith(keys)
	if #rems == 0 then return 0 end
	local pets = scanPets()
	local n = 0

	if #pets == 0 then
		for _, rem in ipairs(rems) do
			if firePetRemote(rem, { {}, { LP } }) then n = n + 1 end
		end
		return n
	end

	for i = 1, math.min(#pets, cap or 8) do
		local p = pets[i]
		for _, rem in ipairs(rems) do
			if firePetRemote(rem, { { p.obj }, { p.name }, { p.obj, p.name }, {} }) then n = n + 1 end
		end
	end
	return n
end

local function doHatch()
	local rems = remotesWith(HATCH_KEYS)
	if #rems == 0 then return 0 end
	local eggs = findEggNames()
	local n = 0

	for _, rem in ipairs(rems) do
		if #eggs > 0 then
			for _, en in ipairs(eggs) do
				if firePetRemote(rem, { { en }, { en, 1 }, { en, 3 }, {} }) then n = n + 1 end
				if n >= 10 then return n end
			end
		else
			if firePetRemote(rem, { {}, { 1 }, { "1", 1 } }) then n = n + 1 end
		end
	end
	return n
end

local function doTrashLow()
	local rems = remotesWith(TRASH_KEYS)
	if #rems == 0 then return 0 end
	local pets = scanPets()
	local n = 0
	for _, p in ipairs(pets) do
		-- so descarta quando a raridade foi lida de verdade (rarity 0 = desconhecida)
		if p.rarity > 0 and p.rarity < F.minRarity then
			for _, rem in ipairs(rems) do
				if firePetRemote(rem, { { p.obj }, { p.name }, { p.name, 1 }, {} }) then n = n + 1 end
			end
		end
	end
	return n
end

local function doEquipBest()
	local rems = remotesWith(EQUIP_KEYS)
	if #rems == 0 then return 0 end
	local pets = scanPets()
	if #pets == 0 then return 0 end
	local best = pets[1]
	local n = 0
	for _, rem in ipairs(rems) do
		if firePetRemote(rem, { { best.obj }, { best.name }, { best.obj, true }, {} }) then n = n + 1 end
	end
	return n
end

-- ============================================================
-- CATALOGO DO SISTEMA  (le os pets que o JOGO conhece e puxa o melhor)
-- ============================================================
local petCatalog = {}

local function scanPetCatalog()
	local list, seen = {}, {}
	local RS = game:GetService("ReplicatedStorage")

	local function add(nm, r, src)
		if type(nm) ~= "string" then return end
		local clean = nm:gsub("^%s+", ""):gsub("%s+$", "")
		if #clean < 2 or #clean > 42 then return end
		local k = norm(clean)
		if seen[k] then return end
		local rr = r or rarityOfName(clean)
		seen[k] = true
		table.insert(list, { name = clean, key = k, rarity = rr, rname = RARITY_NAME[rr] or "?", src = src or "?" })
	end

	-- 1) objetos do jogo com nome de raridade (models, folders, values)
	pcall(function()
		local n = 0
		for _, d in ipairs(RS:GetDescendants()) do
			n = n + 1
			if n > 40000 then break end
			local r = rarityOfName(d.Name)
			if r > 0 and (d:IsA("Model") or d:IsA("Folder") or d:IsA("Configuration")
				or d:IsA("StringValue") or d:IsA("NumberValue") or d:IsA("IntValue")) then
				add(d.Name, r, "RS")
			end
			if d:IsA("StringValue") then
				local rv = rarityOfName(d.Value)
				if rv > 0 then add(d.Value, rv, "RS.valor") end
			end
		end
	end)

	-- 2) modulos de dados do jogo (tabela de pets) -- le o que estiver acessivel
	local function walk(t, depth)
		if type(t) ~= "table" or depth < 0 then return end
		local n = 0
		for k, v in pairs(t) do
			n = n + 1
			if n > 900 then return end
			if type(k) == "string" then
				local rk = rarityOfName(k)
				if rk > 0 then add(k, rk, "modulo") end
			end
			if type(v) == "string" then
				local rv = rarityOfName(v)
				if rv > 0 then add(v, rv, "modulo") end
			elseif type(v) == "table" then
				walk(v, depth - 1)
			end
		end
	end

	pcall(function()
		local mods = 0
		for _, d in ipairs(RS:GetDescendants()) do
			if mods >= 12 then break end
			if d:IsA("ModuleScript") then
				local nm = norm(d.Name)
				if string.find(nm, "pet", 1, true) or string.find(nm, "catalog", 1, true) then
					mods = mods + 1
					local ok, res = pcall(function() return require(d) end)
					if ok then walk(res, 3) end
				end
			end
		end
	end)

	-- 3) atributos do jogador (alguns jogos expoem a lista ali)
	pcall(function()
		local attrs = LP:GetAttributes()
		for k, v in pairs(attrs) do
			if type(v) == "string" then
				local r = rarityOfName(v)
				if r > 0 then add(v, r, "attr") end
			elseif type(v) == "table" then
				walk(v, 3)
			end
		end
	end)

	table.sort(list, function(a, b)
		if a.rarity ~= b.rarity then return a.rarity > b.rarity end
		return #a.name < #b.name
	end)
	if #list > 300 then
		local cut = {}
		for i = 1, 300 do cut[i] = list[i] end
		list = cut
	end

	petCatalog = list
	return list
end

-- remotes que costumam entregar pet no inventario
local GRANT_KEYS = { "give","grant","add","claim","reward","unlock","obtain","buy","purchase",
	"receber","resgatar","summon","invocar","spawn","gift","drop","recompensa" }

local function doGrantPet(pet, tries)
	if not pet then return 0 end
	if #petRemotes == 0 then scanPetRemotes() end
	local rems = remotesWith(GRANT_KEYS)

	-- fallback: usa os remotes de pet, MENOS os de apagar/vender
	-- (nunca manda nome de pet pra remote de delete)
	if #rems == 0 then
		local trash = remotesWith(TRASH_KEYS)
		local blocked = {}
		for _, t in ipairs(trash) do blocked[t] = true end
		for _, r in ipairs(petRemotes) do
			if not blocked[r] then table.insert(rems, r) end
		end
	end
	if #rems == 0 then return 0 end

	local n = 0
	local attempts = tries or 2
	for a = 1, attempts do
		for _, rem in ipairs(rems) do
			if firePetRemote(rem, {
				{ pet.name },
				{ pet.name, 1 },
				{ pet.name, true },
				{ pet.name, 1, true },
				{ pet.key },
				{ 1 },
			}) then
				n = n + 1
			end
		end
		if a < attempts then task.wait(0.35) end
	end
	return n
end

-- loop dos pets
task.spawn(function()
	local lastUp, lastEvo, lastHatch, lastEq, lastTrash = 0, 0, 0, 0, 0
	while gui.Parent do
		task.wait(0.2)
		local now = os.clock()

		if F.petUp and (now - lastUp) >= (F.petUpMs / 1000) then
			lastUp = now
			local n = doPetAction(UP_KEYS, 8)
			if n > 0 then knLog("upgrade -> " .. n .. " call(s)") end
		end

		if F.petEvo and (now - lastEvo) >= (F.petEvoMs / 1000) then
			lastEvo = now
			local n = doPetAction(EVO_KEYS, 8)
			if n > 0 then knLog("evolve/merge -> " .. n .. " call(s)") end
		end

		if F.petHatch and (now - lastHatch) >= (F.petHatchMs / 1000) then
			lastHatch = now
			local n = doHatch()
			if n > 0 then knLog("hatch -> " .. n) end
		end

		if F.petEquip and (now - lastEq) >= 2.5 then
			lastEq = now
			doEquipBest()
		end

		if F.petTrash and (now - lastTrash) >= 4 then
			lastTrash = now
			local n = doTrashLow()
			if n > 0 then knLog("descartados (< " .. RARITY_NAME[F.minRarity] .. ") -> " .. n) end
		end
	end
end)

------------------------------------------------------------
-- RENDER DAS ABAS
------------------------------------------------------------
local render

local function buildPet()
	addHeader("Leitura dos pets")
	addButton("Escanear meus pets", function()
		local list = scanPets()
		knLog("Pets lidos: " .. #list)
		if #list == 0 then
			knLog("Nada lido. Abre a aba de pets no jogo e escaneia de novo.")
		end
		for i = 1, math.min(#list, 15) do
			local p = list[i]
			knLog("  " .. p.name .. " | " .. p.rname .. " | lvl " .. tostring(p.level or "?"))
		end
		render(currentTab)
	end, Color3.fromRGB(34, 44, 62))

	addButton("Escanear remotes de pet", function()
		local list = scanPetRemotes()
		knLog("Remotes de pet: " .. #list)
		for i = 1, math.min(#list, 30) do
			knLog("  " .. list[i]:GetFullName())
		end
		if #list == 0 then knLog("Nenhum remote com nome de pet. Me manda o log do SIS.") end
		render(currentTab)
	end, Color3.fromRGB(34, 44, 62))

	addHeader("Melhorar os pets")
	addToggle("Auto upgrade (sobe nivel)", "petUp")
	addSlider("Intervalo up (ms):", "petUpMs", 200, 3000, 200)
	addToggle("Auto evolve / merge (fundir)", "petEvo")
	addSlider("Intervalo evo (ms):", "petEvoMs", 400, 5000, 200)
	addToggle("Auto equipar o melhor", "petEquip")
	addButton("Upgrade em todos (1x)", function()
		local n = doPetAction(UP_KEYS, 20)
		knLog("upgrade manual -> " .. n .. " call(s)")
		render(currentTab)
	end, Color3.fromRGB(40, 60, 40))

	addHeader("Melhores pets (mítico / divino)")
	addButton("Raridade mínima:  " .. RARITY_NAME[F.minRarity], function()
		F.minRarity = F.minRarity + 1
		if F.minRarity > 9 then F.minRarity = 1 end
		render(currentTab)
	end, Color3.fromRGB(54, 40, 92))

	addToggle("Auto hatch (chocar ovos)", "petHatch")
	addSlider("Intervalo hatch (ms):", "petHatchMs", 300, 4000, 200)
	addToggle("Descartar abaixo da raridade", "petTrash")

	addButton("MODO MELHORES PETS  (ligar tudo)", function()
		scanPets()
		scanPetRemotes()
		F.petHatch = true
		F.petEquip = true
		F.petTrash = true
		F.petUp    = true
		if F.minRarity < 6 then F.minRarity = 6 end
		knLog("Modo melhores pets ON | min " .. RARITY_NAME[F.minRarity] .. " | remotes " .. #petRemotes)
		render(currentTab)
	end, Color3.fromRGB(62, 32, 96))

	addButton("PARAR tudo dos pets", function()
		F.petHatch, F.petEquip, F.petTrash, F.petUp, F.petEvo = false, false, false, false, false
		knLog("Sistemas de pet desligados.")
		render(currentTab)
	end, Color3.fromRGB(62, 30, 36))

	addHeader("Puxar do sistema (o melhor de todos)")
	addButton("Escanear catálogo do jogo", function()
		local cat = scanPetCatalog()
		knLog("Catálogo do jogo: " .. #cat .. " pets")
		for i = 1, math.min(#cat, 10) do
			knLog("  " .. cat[i].rname .. " | " .. cat[i].name)
		end
		if #cat == 0 then
			knLog("Esse jogo não expõe o catálogo no cliente.")
		end
		render(currentTab)
	end, Color3.fromRGB(34, 44, 62))

	addButton("PUXAR O MELHOR PET DO SISTEMA", function()
		local cat = scanPetCatalog()
		scanPetRemotes()
		if #cat == 0 then
			knLog("Sem catálogo no cliente: o jogo só tem a lista no servidor.")
			render(currentTab)
			return
		end
		local best = cat[1]
		knLog("Melhor do sistema: " .. best.name .. " (" .. best.rname .. ")")
		local n = doGrantPet(best, 2)
		knLog("puxar -> " .. n .. " envio(s) | remotes lidos " .. #petRemotes)
		render(currentTab)
	end, Color3.fromRGB(110, 44, 30))

	addButton("Top 12 do sistema (toque = puxar)", nil, Color3.fromRGB(30, 26, 34))
	if #petCatalog == 0 then
		addButton("Escaneia o catálogo primeiro", nil, Color3.fromRGB(24, 24, 30))
	else
		for i = 1, math.min(#petCatalog, 12) do
			local p = petCatalog[i]
			addButton(p.rname .. "  |  " .. p.name, function()
				local n = doGrantPet(p, 2)
				knLog("puxar " .. p.name .. " -> " .. n)
			end, Color3.fromRGB(40, 32, 52))
		end
	end

	addButton("Copiar catálogo (pra mim)", function()
		local lines = {}
		for i, p in ipairs(petCatalog) do
			lines[i] = p.rname .. " | " .. p.name .. " | " .. p.src
		end
		local txt = table.concat(lines, "\n")
		pcall(function() if setclipboard then setclipboard(txt) end end)
		knLog("Catálogo copiado (" .. #petCatalog .. ").")
	end)

	addHeader("Pets lidos (toque = equipar)")
	if #petList == 0 then
		addButton("Nada lido ainda  ->  Escanear", nil, Color3.fromRGB(24, 24, 30))
	else
		for i = 1, math.min(#petList, 12) do
			local p = petList[i]
			addButton(p.rname .. "  |  " .. p.name .. "  lvl " .. tostring(p.level or "?"), function()
				local rems = remotesWith(EQUIP_KEYS)
				for _, rem in ipairs(rems) do
					firePetRemote(rem, { { p.obj }, { p.name }, {} })
				end
				knLog("equipar -> " .. p.name)
			end, Color3.fromRGB(30, 44, 34))
		end
	end

	addHeader("Remotes achados (toque = testar)")
	if #petRemotes == 0 then
		addButton("Nenhum remote lido ainda", nil, Color3.fromRGB(24, 24, 30))
	else
		for i = 1, math.min(#petRemotes, 10) do
			local r = petRemotes[i]
			addButton("> " .. r.Name, function()
				local ok = firePetRemote(r, { {}, { 1 }, { "1", 1 } })
				knLog((ok and "fire -> " or "falhou -> ") .. r.Name)
				render(currentTab)
			end, Color3.fromRGB(26, 30, 40))
		end
	end
end

local function buildMov()
	addHeader("Movimento")
	addToggle("Velocidade", "speed", function(on)
		if not on then
			local h = hum()
			if h then h.WalkSpeed = 16 end
		end
	end)
	addSlider("Velocidade:", "speedVal", 16, 300, 8)

	addToggle("Pulo alto", "jump", function(on)
		if not on then
			local h = hum()
			if h then h.UseJumpPower = true; h.JumpPower = 50 end
		end
	end)
	addSlider("Forca do pulo:", "jumpVal", 50, 400, 10)

	addToggle("Pulo infinito", "infjump")
	addToggle("Voar", "fly", function(on)
		if on then makeFlyPad() else stopFly() end
	end)
	addSlider("Vel. do voo:", "flySpeed", 20, 320, 10)
	addToggle("Atravessar paredes (noclip)", "noclip")

	addHeader("Teleporte")
	addButton("Ir para a criatura mais perto", tpNearest)
	addButton("Voltar ao spawn", function()
		local sp = workspace:FindFirstChildOfClass("SpawnLocation")
		if sp then tpTo(sp.Position) end
	end)
end

local function buildVis()
	addHeader("Visual")
	addToggle("ESP jogadores", "espP", function(on)
		if not on then clearEsp() end
	end)
	addToggle("ESP criaturas", "espM", function(on)
		if not on then clearEsp() end
	end)
	addToggle("Claridade total (fullbright)", "bright", function(on)
		setBright(on)
	end)
	addButton("Limpar ESP", function()
		clearEsp()
		F.espP = false
		F.espM = false
		render(currentTab)
	end)
end

local function buildFarm()
	addHeader("Auto farm")
	addToggle("Auto laco (usa a ferramenta sozinho)", "auto")
	addSlider("Intervalo (ms):", "autoMs", 50, 1500, 50)

	addHeader("Criaturas")
	addButton("Escanear agora", function()
		scanResults = scanMobs()
		knLog("Escaneado: " .. #scanResults .. " criaturas")
		render(currentTab)
	end)

	if #scanResults == 0 then
		addButton("Nada escaneado ainda", nil, Color3.fromRGB(24, 24, 30))
	else
		local n = math.min(#scanResults, 25)
		for i = 1, n do
			local item = scanResults[i]
			addButton(item.name .. "   (" .. item.dist .. " studs)", function()
				tpTo(item.pos)
				knLog("TP -> " .. item.name)
			end, Color3.fromRGB(30, 44, 34))
		end
	end
end

local function buildMisc()
	addHeader("Sistema")
	addToggle("Anti-AFK", "antiafk", function(on)
		setAntiAfk(on)
	end)
	addButton("Reentrar no servidor", function()
		Teleport:Teleport(game.PlaceId, LP)
	end)

	addHeader("Remotes (debug)")
	addToggle("Registrar remotes", "sniff", function(on)
		if on then hookRemotes() end
	end)

	logLabel = Instance.new("TextLabel")
	logLabel.Size = UDim2.new(1, 0, 0, 110)
	logLabel.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
	logLabel.TextColor3 = Color3.fromRGB(160, 255, 190)
	logLabel.Font = Enum.Font.Code
	logLabel.TextSize = 10
	logLabel.TextWrapped = true
	logLabel.TextXAlignment = Enum.TextXAlignment.Left
	logLabel.TextYAlignment = Enum.TextYAlignment.Top
	logLabel.Text = #logLines > 0 and table.concat(logLines, "\n") or "log vazio"
	logLabel.Parent = holder
	local lc = Instance.new("UICorner"); lc.CornerRadius = UDim.new(0, 8); lc.Parent = logLabel

	addButton("Copiar log", function()
		local txt = table.concat(logLines, "\n")
		pcall(function()
			if setclipboard then setclipboard(txt) end
		end)
	end)

	addHeader("KN MODS v2  |  Mystical Ride  |  aba PET")
end

local tabNames = { "MOV", "VIS", "PET", "FARM", "SIS" }
local tabButtons = {}

render = function(idx)
	currentTab = idx
	for i, b in ipairs(tabButtons) do
		if i == idx then
			b.BackgroundColor3 = Color3.fromRGB(70, 50, 130)
			b.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			b.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
			b.TextColor3 = Color3.fromRGB(150, 145, 170)
		end
	end

	holder:ClearAllChildren()
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 6)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = holder

	logLabel = nil

	if idx == 1 then buildMov()
	elseif idx == 2 then buildVis()
	elseif idx == 3 then buildPet()
	elseif idx == 4 then buildFarm()
	else buildMisc() end
end

for i, name in ipairs(tabNames) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1 / #tabNames, -3, 1, 0)
	b.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
	b.Text = name
	b.TextColor3 = Color3.fromRGB(150, 145, 170)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Parent = tabBar
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 7); c.Parent = b
	b.MouseButton1Click:Connect(function()
		render(i)
	end)
	table.insert(tabButtons, b)
end

------------------------------------------------------------
-- ARRASTAR
------------------------------------------------------------
local function makeDraggable(handle, target, isBubble)
	local dragging, dragStart, startPos, moved = false, nil, nil, 0

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = 0
			dragStart = input.Position
			startPos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if isBubble and moved < 10 then
						panel.Visible = not panel.Visible
					end
				end
			end)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			moved = moved + math.abs(delta.X) + math.abs(delta.Y)
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(bubble, bubble, true)
makeDraggable(header, panel, false)

close.MouseButton1Click:Connect(function()
	panel.Visible = false
end)

------------------------------------------------------------
-- START
------------------------------------------------------------
render(1)
knLog("KN MODS carregado.")
print("[KN MODS] carregado - toque na bolinha KN")
