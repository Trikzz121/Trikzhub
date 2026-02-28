repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer

--========================
-- INSTA GRAB DEPENDENCIES
--========================

local AnimalsData = require(ReplicatedStorage:WaitForChild("Datas"):WaitForChild("Animals"))

--========================
-- GUI SETUP
--========================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TrikzHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromScale(0.15, 0.25)
Main.Position = UDim2.fromScale(0.42, 0.38)
Main.BackgroundColor3 = Color3.fromRGB(12, 6, 25)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
Main.Active = true
Main.Draggable = true

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Thickness = 2

local hue = 0.75
RunService.RenderStepped:Connect(function(dt)
	hue += dt * 0.05
	if hue > 0.85 then hue = 0.75 end
	Stroke.Color = Color3.fromHSV(hue, 1, 1)
end)

--========================
-- NEON TITLE
--========================

local Title = Instance.new("TextLabel")
Title.Size = UDim2.fromScale(1, 0.22)
Title.BackgroundTransparency = 1
Title.Text = "⭐ Trikz hub ⭐"
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true
Title.TextColor3 = Color3.fromRGB(200, 0, 255)
Title.Parent = Main

local pulse = 0
RunService.RenderStepped:Connect(function(dt)
	pulse += dt * 2
	local brightness = 0.8 + math.sin(pulse) * 0.2
	Title.TextColor3 = Color3.fromHSV(0.78, 1, brightness)
end)

--========================
-- BUTTON CONTAINER
--========================

local Container = Instance.new("Frame")
Container.Size = UDim2.fromScale(1, 0.78)
Container.Position = UDim2.fromScale(0, 0.22)
Container.BackgroundTransparency = 1
Container.Parent = Main

local Layout = Instance.new("UIListLayout", Container)
Layout.Padding = UDim.new(0, 4)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

--========================
-- VISUAL ESP SYSTEM
--========================

local espEnabled = false
local espObjects = {}

local function createVisualESP(character)
	if not character:FindFirstChild("HumanoidRootPart") then return end

	local highlight = Instance.new("Highlight")
	highlight.Adornee = character
	highlight.FillColor = Color3.fromRGB(0,0,0)
	highlight.OutlineColor = Color3.fromRGB(170,0,255)
	highlight.FillTransparency = 0.6
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = character

	local box = Instance.new("BoxHandleAdornment")
	box.Size = Vector3.new(6,8,6)
	box.Adornee = character.HumanoidRootPart
	box.AlwaysOnTop = true
	box.Transparency = 0.6
	box.Color3 = Color3.fromRGB(170,0,255)
	box.ZIndex = 10
	box.Parent = character.HumanoidRootPart

	espObjects[character] = {highlight = highlight, box = box}
end

local function enableESP()
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= Player and plr.Character then
			createVisualESP(plr.Character)
		end
	end
end

local function disableESP()
	for _, data in pairs(espObjects) do
		if data.highlight then data.highlight:Destroy() end
		if data.box then data.box:Destroy() end
	end
	espObjects = {}
end

--========================
-- X-RAY SYSTEM
--========================

local xrayEnabled = false
local savedTransparency = {}

local function enableXray()
	for _, obj in pairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart")
		and not obj:IsDescendantOf(Player.Character)
		and obj.Transparency < 1 then
			savedTransparency[obj] = obj.Transparency
			obj.Transparency = 0.75
		end
	end
end

local function disableXray()
	for part, original in pairs(savedTransparency) do
		if part and part.Parent then
			part.Transparency = original
		end
	end
	savedTransparency = {}
end

--========================
-- TIMER ESP SYSTEM
--========================

local timerEnabled = false
local BASE_UPDATE_INTERVAL = 1.5
local plotCache = {}
local CACHE_LIFETIME = 3

local function getCachedDescendants(obj)
	if not obj or not obj.Parent then return {} end
	local now = tick()
	local cached = plotCache[obj]
	if cached and (now - cached.time) < CACHE_LIFETIME then
		return cached.descendants
	end
	local desc = obj:GetDescendants()
	plotCache[obj] = { descendants = desc, time = now }
	return desc
end

local function safeGetAttribute(obj, attribute)
	if obj and obj.GetAttribute then
		return obj:GetAttribute(attribute)
	end
	return nil
end

local function clearBaseESP()
	local plotsFolder = workspace:FindFirstChild("Plots")
	if not plotsFolder then return end
	for _, plot in pairs(plotsFolder:GetChildren()) do
		local descendants = getCachedDescendants(plot)
		for _, model in pairs(descendants) do
			if typeof(model) == "Instance" then
				if model:FindFirstChild("Base_ESP") then
					pcall(function() model.Base_ESP:Destroy() end)
				end
			end
		end
	end
end

local function updateESPBase()
	local plotsFolder = workspace:FindFirstChild("Plots")
	if not plotsFolder then return end

	local myPlotName
	for _, plot in pairs(plotsFolder:GetChildren()) do
		local plotSign = plot:FindFirstChild("PlotSign")
		if plotSign and plotSign:FindFirstChild("YourBase") and plotSign.YourBase.Enabled then
			myPlotName = plot.Name
			break
		end
	end

	if not timerEnabled or not myPlotName then
		clearBaseESP()
		return
	end

	for _, plot in pairs(plotsFolder:GetChildren()) do
		if plot.Name ~= myPlotName then
			local purchases = plot:FindFirstChild("Purchases")
			local pb = purchases and purchases:FindFirstChild("PlotBlock")
			local main = pb and pb:FindFirstChild("Main")
			local gui = main and main:FindFirstChild("BillboardGui")
			local timeLb = gui and gui:FindFirstChild("RemainingTime")

			if timeLb and main then
				local existingBillboard = main:FindFirstChild("Base_ESP")
				if not existingBillboard then
					local billboard = Instance.new("BillboardGui")
					billboard.Name = "Base_ESP"
					billboard.Size = UDim2.new(0, 140, 0, 36)
					billboard.StudsOffset = Vector3.new(0, 5, 0)
					billboard.AlwaysOnTop = true
					billboard.Parent = main

					local label = Instance.new("TextLabel")
					label.Text = timeLb.Text
					label.Size = UDim2.new(1, 0, 1, 0)
					label.BackgroundTransparency = 1
					label.TextScaled = true
					label.TextColor3 = Color3.fromRGB(255, 255, 255)
					label.Font = Enum.Font.GothamBold
					label.TextStrokeTransparency = 0.5
					label.TextStrokeColor3 = Color3.new(0, 0, 0)
					label.Parent = billboard

					pcall(function() billboard:SetAttribute("lastTime", label.Text) end)
				else
					local label = existingBillboard:FindFirstChildOfClass("TextLabel")
					if label then
						local last = safeGetAttribute(existingBillboard, "lastTime")
						local newText = timeLb.Text
						if last ~= newText then
							label.Text = newText
							pcall(function() existingBillboard:SetAttribute("lastTime", newText) end)
						end
					end
				end
			elseif main and main:FindFirstChild("Base_ESP") then
				pcall(function() main.Base_ESP:Destroy() end)
			end
		end
	end
end

task.spawn(function()
	while true do
		task.wait(BASE_UPDATE_INTERVAL)
		if timerEnabled then pcall(updateESPBase) end
	end
end)

--========================
-- SEMI-INVISIBLE SYSTEM
--========================

local invisConnections = {}
local isInvisible = false
local invisClone, oldRoot, hip, animTrack, invisConnection, characterConnection

local function removeFolders()
	local playerFolder = workspace:FindFirstChild(Player.Name)
	if not playerFolder then return end
	local doubleRig = playerFolder:FindFirstChild("DoubleRig")
	if doubleRig then doubleRig:Destroy() end
	local constraints = playerFolder:FindFirstChild("Constraints")
	if constraints then constraints:Destroy() end
	local conn = playerFolder.ChildAdded:Connect(function(child)
		if child.Name == "DoubleRig" or child.Name == "Constraints" then child:Destroy() end
	end)
	table.insert(invisConnections, conn)
end

local function doClone()
	if Player.Character and Player.Character:FindFirstChild("Humanoid") and Player.Character.Humanoid.Health > 0 then
		hip = Player.Character.Humanoid.HipHeight
		oldRoot = Player.Character:FindFirstChild("HumanoidRootPart")
		if not oldRoot or not oldRoot.Parent then return false end
		local tempParent = Instance.new("Model")
		tempParent.Parent = game
		Player.Character.Parent = tempParent
		invisClone = oldRoot:Clone()
		invisClone.Parent = Player.Character
		oldRoot.Parent = workspace.CurrentCamera
		invisClone.CFrame = oldRoot.CFrame
		Player.Character.PrimaryPart = invisClone
		Player.Character.Parent = workspace
		for _, v in pairs(Player.Character:GetDescendants()) do
			if v:IsA("Weld") or v:IsA("Motor6D") then
				if v.Part0 == oldRoot then v.Part0 = invisClone end
				if v.Part1 == oldRoot then v.Part1 = invisClone end
			end
		end
		tempParent:Destroy()
		return true
	end
	return false
end

local function revertClone()
	if not oldRoot or not oldRoot:IsDescendantOf(workspace) or not Player.Character or Player.Character.Humanoid.Health <= 0 then return false end
	local tempParent = Instance.new("Model")
	tempParent.Parent = game
	Player.Character.Parent = tempParent
	oldRoot.Parent = Player.Character
	Player.Character.PrimaryPart = oldRoot
	Player.Character.Parent = workspace
	oldRoot.CanCollide = true
	for _, v in pairs(Player.Character:GetDescendants()) do
		if v:IsA("Weld") or v:IsA("Motor6D") then
			if v.Part0 == invisClone then v.Part0 = oldRoot end
			if v.Part1 == invisClone then v.Part1 = oldRoot end
		end
	end
	if invisClone then
		local oldPos = invisClone.CFrame
		invisClone:Destroy()
		invisClone = nil
		oldRoot.CFrame = oldPos
	end
	oldRoot = nil
	if Player.Character and Player.Character.Humanoid then
		Player.Character.Humanoid.HipHeight = hip
	end
end

local function animationTrickery()
	if Player.Character and Player.Character:FindFirstChild("Humanoid") and Player.Character.Humanoid.Health > 0 then
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://913402848"
		local humanoid = Player.Character.Humanoid
		local animator = humanoid:FindFirstChild("Animator") or Instance.new("Animator", humanoid)
		animTrack = animator:LoadAnimation(anim)
		animTrack.Priority = Enum.AnimationPriority.Action4
		animTrack:Play(0, 1, 0)
		anim:Destroy()
		local conn = animTrack.Stopped:Connect(function()
			if isInvisible then animationTrickery() end
		end)
		table.insert(invisConnections, conn)
		task.delay(0, function()
			animTrack.TimePosition = 0.7
			task.delay(1, function() animTrack:AdjustSpeed(math.huge) end)
		end)
	end
end

local function enableInvisibility()
	if not Player.Character or Player.Character.Humanoid.Health <= 0 then return false end
	removeFolders()
	local success = doClone()
	if success then
		task.wait(0.1)
		animationTrickery()
		local DEPTH_OFFSET = 0.09
		invisConnection = RunService.PreSimulation:Connect(function()
			if Player.Character and Player.Character:FindFirstChild("Humanoid") and Player.Character.Humanoid.Health > 0 and oldRoot then
				local root = Player.Character.PrimaryPart or Player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local cf = root.CFrame - Vector3.new(0, Player.Character.Humanoid.HipHeight + (root.Size.Y / 2) - 1 + DEPTH_OFFSET, 0)
					oldRoot.CFrame = cf * CFrame.Angles(math.rad(180), 0, 0)
					oldRoot.Velocity = root.Velocity
					oldRoot.CanCollide = false
				end
			end
		end)
		table.insert(invisConnections, invisConnection)
		characterConnection = Player.CharacterAdded:Connect(function()
			if isInvisible then
				if animTrack then animTrack:Stop() animTrack:Destroy() animTrack = nil end
				if invisConnection then invisConnection:Disconnect() end
				revertClone()
				removeFolders()
				isInvisible = false
				for _, conn in ipairs(invisConnections) do if conn then conn:Disconnect() end end
				invisConnections = {}
			end
		end)
		table.insert(invisConnections, characterConnection)
		return true
	end
	return false
end

local function disableInvisibility()
	if animTrack then animTrack:Stop() animTrack:Destroy() animTrack = nil end
	if invisConnection then invisConnection:Disconnect() end
	if characterConnection then characterConnection:Disconnect() end
	revertClone()
	removeFolders()
	for _, conn in ipairs(invisConnections) do if conn then conn:Disconnect() end end
	invisConnections = {}
end

local function setupGodmode()
	local char = Player.Character or Player.CharacterAdded:Wait()
	local hum = char:WaitForChild("Humanoid")
	local mt = getrawmetatable(game)
	local oldNC = mt.__namecall
	local oldNI = mt.__newindex
	setreadonly(mt, false)
	mt.__namecall = newcclosure(function(self, ...)
		local m = getnamecallmethod()
		if self == hum then
			if m == "ChangeState" and select(1, ...) == Enum.HumanoidStateType.Dead then return end
			if m == "SetStateEnabled" then
				local st, en = ...
				if st == Enum.HumanoidStateType.Dead and en == true then return end
			end
			if m == "Destroy" then return end
		end
		if self == char and m == "BreakJoints" then return end
		return oldNC(self, ...)
	end)
	mt.__newindex = newcclosure(function(self, k, v)
		if self == hum then
			if k == "Health" and type(v) == "number" and v <= 0 then return end
			if k == "MaxHealth" and type(v) == "number" and v < hum.MaxHealth then return end
			if k == "BreakJointsOnDeath" and v == true then return end
			if k == "Parent" and v == nil then return end
		end
		return oldNI(self, k, v)
	end)
	setreadonly(mt, true)
end

local function toggleInvis(btn)
	if not isInvisible then
		removeFolders()
		setupGodmode()
		if enableInvisibility() then
			isInvisible = true
			btn.Text = "Invis: ON"
			TweenService:Create(btn, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(100, 0, 200) }):Play()
		end
	else
		disableInvisibility()
		isInvisible = false
		btn.Text = "Invis: OFF"
		TweenService:Create(btn, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(25, 10, 50) }):Play()
	end
end

--========================
-- INSTA GRAB SYSTEM
--========================

local autoStealEnabled = false
local allAnimalsCache = {}
local PromptMemoryCache = {}
local InternalStealCache = {}
local LastTargetUID = nil
local LastPlayerPosition = nil
local PlayerVelocity = Vector3.zero
local AUTO_STEAL_PROX_RADIUS = 20
local IsStealing = false
local StealProgress = 0
local CurrentStealTarget = nil
local stealConnection = nil
local velocityConnection = nil

-- Circle
local PART_THICKNESS = 0.3
local PART_HEIGHT = 0.2
local PART_COLOR = Color3.fromRGB(0, 255, 255)
local PartsCount = 65
local circleParts = {}

local function getHRP()
	local char = Player.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
end

local function isMyBase(plotName)
	local plot = workspace.Plots:FindFirstChild(plotName)
	if not plot then return false end
	local sign = plot:FindFirstChild("PlotSign")
	if sign then
		local yourBase = sign:FindFirstChild("YourBase")
		if yourBase and yourBase:IsA("BillboardGui") then
			return yourBase.Enabled == true
		end
	end
	return false
end

local function scanSinglePlot(plot)
	if not plot or not plot:IsA("Model") then return end
	if isMyBase(plot.Name) then return end
	local podiums = plot:FindFirstChild("AnimalPodiums")
	if not podiums then return end
	for _, podium in ipairs(podiums:GetChildren()) do
		if podium:IsA("Model") and podium:FindFirstChild("Base") then
			local animalName = "Unknown"
			local spawn = podium.Base:FindFirstChild("Spawn")
			if spawn then
				for _, child in ipairs(spawn:GetChildren()) do
					if child:IsA("Model") and child.Name ~= "PromptAttachment" then
						animalName = child.Name
						local animalInfo = AnimalsData[animalName]
						if animalInfo and animalInfo.DisplayName then
							animalName = animalInfo.DisplayName
						end
						break
					end
				end
			end
			table.insert(allAnimalsCache, {
				name = animalName,
				plot = plot.Name,
				slot = podium.Name,
				worldPosition = podium:GetPivot().Position,
				uid = plot.Name .. "_" .. podium.Name,
			})
		end
	end
end

local function initializeScanner()
	task.wait(2)
	local plots = workspace:WaitForChild("Plots", 10)
	if not plots then return end
	for _, plot in ipairs(plots:GetChildren()) do
		if plot:IsA("Model") then scanSinglePlot(plot) end
	end
	plots.ChildAdded:Connect(function(plot)
		if plot:IsA("Model") then task.wait(0.5) scanSinglePlot(plot) end
	end)
	task.spawn(function()
		while task.wait(5) do
			allAnimalsCache = {}
			for _, plot in ipairs(plots:GetChildren()) do
				if plot:IsA("Model") then scanSinglePlot(plot) end
			end
		end
	end)
end

local function findProximityPromptForAnimal(animalData)
	if not animalData then return nil end
	local cachedPrompt = PromptMemoryCache[animalData.uid]
	if cachedPrompt and cachedPrompt.Parent then return cachedPrompt end
	local plot = workspace.Plots:FindFirstChild(animalData.plot)
	if not plot then return nil end
	local podiums = plot:FindFirstChild("AnimalPodiums")
	if not podiums then return nil end
	local podium = podiums:FindFirstChild(animalData.slot)
	if not podium then return nil end
	local base = podium:FindFirstChild("Base")
	if not base then return nil end
	local spawn = base:FindFirstChild("Spawn")
	if not spawn then return nil end
	local attach = spawn:FindFirstChild("PromptAttachment")
	if not attach then return nil end
	for _, p in ipairs(attach:GetChildren()) do
		if p:IsA("ProximityPrompt") then
			PromptMemoryCache[animalData.uid] = p
			return p
		end
	end
	return nil
end

local function buildStealCallbacks(prompt)
	if InternalStealCache[prompt] then return end
	local data = { holdCallbacks = {}, triggerCallbacks = {}, ready = true }
	local ok1, conns1 = pcall(getconnections, prompt.PromptButtonHoldBegan)
	if ok1 and type(conns1) == "table" then
		for _, conn in ipairs(conns1) do
			if type(conn.Function) == "function" then table.insert(data.holdCallbacks, conn.Function) end
		end
	end
	local ok2, conns2 = pcall(getconnections, prompt.Triggered)
	if ok2 and type(conns2) == "table" then
		for _, conn in ipairs(conns2) do
			if type(conn.Function) == "function" then table.insert(data.triggerCallbacks, conn.Function) end
		end
	end
	if (#data.holdCallbacks > 0) or (#data.triggerCallbacks > 0) then
		InternalStealCache[prompt] = data
	end
end

local function executeInternalStealAsync(prompt, animalData)
	local data = InternalStealCache[prompt]
	if not data or not data.ready then return false end
	data.ready = false
	IsStealing = true
	StealProgress = 0
	CurrentStealTarget = animalData
	task.spawn(function()
		for _, fn in ipairs(data.holdCallbacks) do task.spawn(fn) end
		local startTime = tick()
		while tick() - startTime < 1.3 do
			StealProgress = (tick() - startTime) / 1.3
			task.wait(0.05)
		end
		StealProgress = 1
		for _, fn in ipairs(data.triggerCallbacks) do task.spawn(fn) end
		task.wait(0.1)
		data.ready = true
		task.wait(0.3)
		IsStealing = false
		StealProgress = 0
		CurrentStealTarget = nil
	end)
	return true
end

local function attemptSteal(prompt, animalData)
	if not prompt or not prompt.Parent then return false end
	buildStealCallbacks(prompt)
	if not InternalStealCache[prompt] then return false end
	return executeInternalStealAsync(prompt, animalData)
end

local function getNearestAnimal()
	local hrp = getHRP()
	if not hrp then return nil end
	local nearest = nil
	local minDist = math.huge
	for _, animalData in ipairs(allAnimalsCache) do
		if isMyBase(animalData.plot) then continue end
		if animalData.worldPosition then
			local dist = (hrp.Position - animalData.worldPosition).Magnitude
			if dist < minDist then minDist = dist nearest = animalData end
		end
	end
	return nearest
end

local function createCircle(character)
	for _, part in ipairs(circleParts) do if part then part:Destroy() end end
	circleParts = {}
	local root = character:WaitForChild("HumanoidRootPart")
	local points = {}
	for i = 0, PartsCount - 1 do
		local angle = math.rad(i * 360 / PartsCount)
		table.insert(points, Vector3.new(math.cos(angle), 0, math.sin(angle)) * AUTO_STEAL_PROX_RADIUS)
	end
	for i = 1, #points do
		local nextIndex = i % #points + 1
		local p1 = points[i]
		local p2 = points[nextIndex]
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.Size = Vector3.new((p2 - p1).Magnitude, PART_HEIGHT, PART_THICKNESS)
		part.Color = PART_COLOR
		part.Material = Enum.Material.Neon
		part.Transparency = 0.3
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = workspace
		table.insert(circleParts, part)
	end
end

local function updateCircle(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local points = {}
	for i = 0, PartsCount - 1 do
		local angle = math.rad(i * 360 / PartsCount)
		table.insert(points, Vector3.new(math.cos(angle), 0, math.sin(angle)) * AUTO_STEAL_PROX_RADIUS)
	end
	for i, part in ipairs(circleParts) do
		local nextIndex = i % #points + 1
		local p1 = points[i]
		local p2 = points[nextIndex]
		local center = (p1 + p2) / 2 + root.Position
		part.CFrame = CFrame.new(center, center + Vector3.new(p2.X - p1.X, 0, p2.Z - p1.Z)) * CFrame.Angles(0, math.pi/2, 0)
	end
end

local function destroyCircle()
	for _, part in ipairs(circleParts) do if part then part:Destroy() end end
	circleParts = {}
	RunService:UnbindFromRenderStep("CircleFollow")
end

local function startAutoStealLoop()
	if stealConnection then stealConnection:Disconnect() end
	if velocityConnection then velocityConnection:Disconnect() end

	velocityConnection = RunService.Heartbeat:Connect(function()
		local hrp = getHRP()
		if not hrp then return end
		local currentPos = hrp.Position
		if LastPlayerPosition then
			PlayerVelocity = (currentPos - LastPlayerPosition) / 0.03
		end
		LastPlayerPosition = currentPos
	end)

	stealConnection = RunService.Heartbeat:Connect(function()
		if not autoStealEnabled then return end
		if IsStealing then return end
		local targetAnimal = getNearestAnimal()
		if not targetAnimal or not targetAnimal.worldPosition then return end
		local hrp = getHRP()
		if not hrp then return end
		if (hrp.Position - targetAnimal.worldPosition).Magnitude > AUTO_STEAL_PROX_RADIUS then return end
		if LastTargetUID ~= targetAnimal.uid then LastTargetUID = targetAnimal.uid end
		local prompt = PromptMemoryCache[targetAnimal.uid]
		if not prompt or not prompt.Parent then prompt = findProximityPromptForAnimal(targetAnimal) end
		if prompt then attemptSteal(prompt, targetAnimal) end
	end)
end

local function stopAutoStealLoop()
	if stealConnection then stealConnection:Disconnect() stealConnection = nil end
	if velocityConnection then velocityConnection:Disconnect() velocityConnection = nil end
end

-- Progress bar UI
local progressBarBg = Instance.new("Frame")
progressBarBg.Size = UDim2.new(0, 200, 0, 8)
progressBarBg.Position = UDim2.fromScale(0.5, 0.95)
progressBarBg.AnchorPoint = Vector2.new(0.5, 0.5)
progressBarBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
progressBarBg.BorderSizePixel = 0
progressBarBg.Visible = false
progressBarBg.Parent = ScreenGui
Instance.new("UICorner", progressBarBg).CornerRadius = UDim.new(1, 0)

local progressBarFill = Instance.new("Frame")
progressBarFill.Size = UDim2.new(0, 0, 1, 0)
progressBarFill.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
progressBarFill.BorderSizePixel = 0
progressBarFill.Parent = progressBarBg
Instance.new("UICorner", progressBarFill).CornerRadius = UDim.new(1, 0)

local fillGrad = Instance.new("UIGradient")
fillGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 50)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 150, 50)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 50))
})
fillGrad.Parent = progressBarFill

-- Progress bar update loop
task.spawn(function()
	local progressTween = nil
	while true do
		task.wait(0.03)
		if IsStealing then
			progressBarBg.Visible = true
			if progressTween then progressTween:Cancel() end
			progressTween = TweenService:Create(progressBarFill, TweenInfo.new(0.1, Enum.EasingStyle.Linear), {
				Size = UDim2.new(StealProgress, 0, 1, 0)
			})
			progressTween:Play()
		else
			if progressTween then progressTween:Cancel() progressTween = nil end
			if progressBarFill.Size.X.Scale > 0 then
				progressBarFill.Size = UDim2.new(math.max(0, progressBarFill.Size.X.Scale - 0.03), 0, 1, 0)
			else
				progressBarBg.Visible = false
			end
		end
	end
end)

-- Character circle binding
local function onCharacterAdded(character)
	if autoStealEnabled then
		createCircle(character)
		RunService:BindToRenderStep("CircleFollow", Enum.RenderPriority.Camera.Value + 1, function()
			updateCircle(character)
		end)
	end
end

if Player.Character then onCharacterAdded(Player.Character) end
Player.CharacterAdded:Connect(onCharacterAdded)

initializeScanner()
startAutoStealLoop()

--========================
-- BUTTON CREATOR
--========================

local function createButton(text)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromScale(0.9, 0.17)
	btn.BackgroundColor3 = Color3.fromRGB(25, 10, 50)
	btn.Text = text .. ": OFF"
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextScaled = true
	btn.BorderSizePixel = 0
	btn.Parent = Container
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	local enabled = false
	btn.MouseButton1Click:Connect(function()
		enabled = not enabled
		btn.Text = text .. ": " .. (enabled and "ON" or "OFF")
		TweenService:Create(btn, TweenInfo.new(0.2), {
			BackgroundColor3 = enabled and Color3.fromRGB(100, 0, 200) or Color3.fromRGB(25, 10, 50)
		}):Play()

		if text == "ESP" then
			espEnabled = enabled
			if espEnabled then enableESP() else disableESP() end
		elseif text == "X-Ray" then
			xrayEnabled = enabled
			if xrayEnabled then enableXray() else disableXray() end
		elseif text == "Timer" then
			timerEnabled = enabled
			if timerEnabled then pcall(updateESPBase) else clearBaseESP() end
		elseif text == "Auto" then
			autoStealEnabled = enabled
			if autoStealEnabled then
				local char = Player.Character
				if char then
					createCircle(char)
					RunService:BindToRenderStep("CircleFollow", Enum.RenderPriority.Camera.Value + 1, function()
						updateCircle(char)
					end)
				end
			else
				destroyCircle()
			end
		end
	end)
	return btn
end

--========================
-- CREATE BUTTONS
--========================

createButton("Timer")
createButton("ESP")
createButton("Auto")
createButton("X-Ray")

-- Invis button
local invisBtn = Instance.new("TextButton")
invisBtn.Size = UDim2.fromScale(0.9, 0.17)
invisBtn.BackgroundColor3 = Color3.fromRGB(25, 10, 50)
invisBtn.Text = "Invis: OFF"
invisBtn.TextColor3 = Color3.new(1,1,1)
invisBtn.Font = Enum.Font.GothamSemibold
invisBtn.TextScaled = true
invisBtn.BorderSizePixel = 0
invisBtn.Parent = Container
Instance.new("UICorner", invisBtn).CornerRadius = UDim.new(0, 10)

invisBtn.MouseButton1Click:Connect(function()
	toggleInvis(invisBtn)
end)

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then
		toggleInvis(invisBtn)
	end
end)

--========================
-- OPEN / CLOSE (Right Shift)
--========================

local open = true
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		open = not open
		TweenService:Create(Main, TweenInfo.new(0.25), {
			Size = open and UDim2.fromScale(0.15, 0.25) or UDim2.fromScale(0, 0)
		}):Play()
	end
end)

print("⭐ Trikz hub loaded ⭐")
