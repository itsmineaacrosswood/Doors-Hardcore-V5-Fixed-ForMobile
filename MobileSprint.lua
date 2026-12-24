-- Sprint (Only for mobile)
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

if G.SprintConnections then
	for _, conn in ipairs(G.SprintConnections) do
		pcall(function() conn:Disconnect() end)
	end
end
G.SprintConnections = {}

local Plr = Players.LocalPlayer
local PlayerGui = Plr:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("StaminaGui") then
	PlayerGui.StaminaGui:Destroy()
end
if PlayerGui:FindFirstChild("erm") then
	PlayerGui.erm:Destroy()
end

local StaminaGui = Instance.new("ScreenGui")
StaminaGui.Name = "StaminaGui"
StaminaGui.ResetOnSpawn = false
StaminaGui.Enabled = true
StaminaGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
StaminaGui.Parent = PlayerGui

local Sprint = Instance.new("Frame")
Sprint.Name = "Sprint"
Sprint.Parent = StaminaGui
Sprint.AnchorPoint = Vector2.new(0, 1)
Sprint.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Sprint.BackgroundTransparency = 1
Sprint.Position = UDim2.new(0.931555569, 0, 0.987179458, 0)
Sprint.Size = UDim2.new(0.0556001104, 0, 0.0756410286, 0)
Sprint.SizeConstraint = Enum.SizeConstraint.RelativeYY
Sprint.ZIndex = 1005

local IconLabel = Instance.new("ImageLabel")
IconLabel.Parent = Sprint
IconLabel.BackgroundColor3 = Color3.fromRGB(255, 222, 189)
IconLabel.Size = UDim2.new(1, 0, 1, 0)
IconLabel.SizeConstraint = Enum.SizeConstraint.RelativeYY
IconLabel.Visible = false

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(1, 0)
UICorner.Parent = IconLabel

local UIPadding = Instance.new("UIPadding")
UIPadding.Parent = Sprint
UIPadding.PaddingBottom = UDim.new(0.3, -5)
UIPadding.PaddingLeft = UDim.new(0.02, 0)
UIPadding.PaddingRight = UDim.new(0.05, -15)
UIPadding.PaddingTop = UDim.new(0.3, -5)

local Bar = Instance.new("Frame")
Bar.Name = "Bar"
Bar.Parent = Sprint
Bar.AnchorPoint = Vector2.new(0, 0.5)
Bar.BackgroundColor3 = Color3.fromRGB(56, 46, 39)
Bar.BackgroundTransparency = 0.7
Bar.Position = UDim2.new(-2.72600269, 0, 0.5, 0)
Bar.Size = UDim2.new(3.60599804, 0, 0.6, 0)
Bar.ZIndex = 0

local UICorner_2 = Instance.new("UICorner")
UICorner_2.CornerRadius = UDim.new(0.25, 0)
UICorner_2.Parent = Bar

local UIPadding_2 = Instance.new("UIPadding")
UIPadding_2.Parent = Bar
UIPadding_2.PaddingBottom = UDim.new(0, 4)
UIPadding_2.PaddingLeft = UDim.new(0, 4)
UIPadding_2.PaddingRight = UDim.new(0, 4)
UIPadding_2.PaddingTop = UDim.new(0, 4)

local Fill = Instance.new("Frame")
Fill.Name = "Fill"
Fill.Parent = Bar
Fill.AnchorPoint = Vector2.new(0, 0.5)
Fill.BackgroundColor3 = Color3.fromRGB(213, 185, 158)
Fill.Position = UDim2.new(0, 0, 0.5, 0)
Fill.Size = UDim2.new(1, 0, 1, 0)
Fill.ZIndex = 2

local UICorner_3 = Instance.new("UICorner")
UICorner_3.CornerRadius = UDim.new(0.25, 0)
UICorner_3.Parent = Fill

local mobileHolding = false
local activeTouchObj = nil

local MobileBtn = Instance.new("TextButton")
MobileBtn.Name = "MobileSprintBtn"
MobileBtn.Parent = StaminaGui
MobileBtn.AnchorPoint = Vector2.new(0.5, 0.5)
MobileBtn.Position = UDim2.new(0.76, 0, 0.80, 0)
MobileBtn.Size = UDim2.new(0.145, 0, 0.145, 0)
MobileBtn.SizeConstraint = Enum.SizeConstraint.RelativeYY
MobileBtn.BackgroundColor3 = Color3.fromRGB(25, 20, 18)
MobileBtn.BackgroundTransparency = 0.25
MobileBtn.Text = "SPRINT"
MobileBtn.Font = Enum.Font.Oswald
MobileBtn.TextScaled = true
MobileBtn.TextColor3 = Color3.fromRGB(255, 222, 189)
MobileBtn.AutoButtonColor = false
MobileBtn.ZIndex = 1010

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(1, 0)
BtnCorner.Parent = MobileBtn

local BtnStroke = Instance.new("UIStroke")
BtnStroke.Color = Color3.fromRGB(255, 222, 189)
BtnStroke.Thickness = 3.5
BtnStroke.Transparency = 0.05
BtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BtnStroke.Parent = MobileBtn

local BtnPad = Instance.new("UIPadding")
BtnPad.PaddingTop = UDim.new(0.22, 0)
BtnPad.PaddingBottom = UDim.new(0.22, 0)
BtnPad.PaddingLeft = UDim.new(0.14, 0)
BtnPad.PaddingRight = UDim.new(0.14, 0)
BtnPad.Parent = MobileBtn

local erm = Instance.new("ScreenGui")
erm.IgnoreGuiInset = true
erm.ResetOnSpawn = false
erm.Name = "erm"
erm.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
erm.Parent = PlayerGui

local Vignette = Instance.new("ImageLabel")
Vignette.Parent = erm
Vignette.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Vignette.BackgroundTransparency = 1
Vignette.Size = UDim2.new(1, 0, 1, 0)
Vignette.Image = "rbxassetid://190596490"
Vignette.ImageColor3 = Color3.fromRGB(0, 0, 0)
Vignette.ImageTransparency = 1

local Char = Plr.Character or Plr.CharacterAdded:Wait()
local Hum = Char:WaitForChild("Humanoid")
local walkSpeedConn = nil

local stamina, staminaMax = 100, 100
local sprintTime = 6
local cooldown = false
local isSprinting = false
local activeLoop = false
local applyingSpeed = false
local currentTargetSpeed = 12
local speedRampThread = nil

local MainGame = nil
pcall(function()
	local mainUI = PlayerGui:FindFirstChild("MainUI")
	local initiator = mainUI and mainUI:FindFirstChild("Initiator")
	local mainGameObj = initiator and initiator:FindFirstChild("Main_Game")
	if mainGameObj then MainGame = require(mainGameObj) end
end)

local function getBaseTargetSpeed()
	local crouching = MainGame and MainGame.crouching or false
	local chasing = MainGame and MainGame.chase or false
	if chasing then
		return crouching and 15 or 22
	elseif crouching then
		return 8
	else
		return isSprinting and 20 or 12
	end
end

local function enforceWalkSpeed()
	if applyingSpeed or not Hum or not Hum.Parent then return end
	if not speedRampThread then
		currentTargetSpeed = getBaseTargetSpeed()
	end
	if Hum.WalkSpeed ~= currentTargetSpeed then
		applyingSpeed = true
		Hum.WalkSpeed = currentTargetSpeed
		applyingSpeed = false
	end
end

local function transitionToTargetSpeed()
	local goalSpeed = getBaseTargetSpeed()
	if speedRampThread then
		task.cancel(speedRampThread)
		speedRampThread = nil
	end
	if not Hum or not Hum.Parent then
		currentTargetSpeed = goalSpeed
		return
	end
	local startSpeed = Hum.WalkSpeed
	if math.abs(goalSpeed - startSpeed) == 0 then
		currentTargetSpeed = goalSpeed
		enforceWalkSpeed()
		return
	end
	speedRampThread = task.spawn(function()
		local duration = 0.1
		local steps = 5
		local stepTime = duration / steps
		for i = 1, steps do
			if not Hum or not Hum.Parent then break end
			local alpha = i / steps
			currentTargetSpeed = startSpeed + (goalSpeed - startSpeed) * alpha
			applyingSpeed = true
			Hum.WalkSpeed = currentTargetSpeed
			applyingSpeed = false
			task.wait(stepTime)
		end
		currentTargetSpeed = goalSpeed
		speedRampThread = nil
		enforceWalkSpeed()
	end)
end

local function bindHumanoid(h)
	if walkSpeedConn then
		pcall(function() walkSpeedConn:Disconnect() end)
	end
	Hum = h
	currentTargetSpeed = getBaseTargetSpeed()
	walkSpeedConn = Hum:GetPropertyChangedSignal("WalkSpeed"):Connect(enforceWalkSpeed)
	table.insert(G.SprintConnections, walkSpeedConn)
	Hum:SetAttribute("SpeedBoost", isSprinting and 4 or 0)
	enforceWalkSpeed()
end

bindHumanoid(Hum)

table.insert(G.SprintConnections, Plr.CharacterAdded:Connect(function(newChar)
	Char = newChar
	mobileHolding = false
	activeTouchObj = nil
	if speedRampThread then
		task.cancel(speedRampThread)
		speedRampThread = nil
	end
	local newHum = newChar:WaitForChild("Humanoid")
	bindHumanoid(newHum)
end))

local function updateButtonVisual(active)
	if not MobileBtn or not MobileBtn.Parent then return end
	if active then
		MobileBtn.BackgroundColor3 = Color3.fromRGB(255, 222, 189)
		MobileBtn.BackgroundTransparency = 0.1
		MobileBtn.TextColor3 = Color3.fromRGB(25, 20, 18)
	else
		MobileBtn.BackgroundColor3 = Color3.fromRGB(25, 20, 18)
		MobileBtn.BackgroundTransparency = 0.25
		MobileBtn.TextColor3 = Color3.fromRGB(255, 222, 189)
	end
end

local zeroStamTween = TweenService:Create(Vignette, TweenInfo.new(12), {ImageTransparency = 0})
local clearVignetteTween = TweenService:Create(Vignette, TweenInfo.new(1), {ImageTransparency = 1})

local function startSprint()
	local crouching = MainGame and MainGame.crouching or false
	if activeLoop or cooldown or crouching or not (stamina > 0) then
		return
	end
	activeLoop = true

	while StaminaGui and StaminaGui.Parent do
		if mobileHolding and not cooldown and stamina > 0 and not (MainGame and MainGame.crouching) then
			if not isSprinting then
				isSprinting = true
				updateButtonVisual(true)
				if Hum and Hum.Parent then Hum:SetAttribute("SpeedBoost", 4) end
				transitionToTargetSpeed()
				zeroStamTween:Play()
			end

			stamina = math.max(stamina - 1, 0)
			Fill.Size = UDim2.new(stamina / staminaMax, 0, 1, 0)
			task.wait(sprintTime / 100)
		else
			if isSprinting then
				isSprinting = false
				zeroStamTween:Pause()
				updateButtonVisual(false)
				if Hum and Hum.Parent then Hum:SetAttribute("SpeedBoost", 0) end
				transitionToTargetSpeed()
				clearVignetteTween:Play()
			end

			if stamina == 0 and not cooldown then
				cooldown = true
				pcall(function()
					local bricks = ReplicatedStorage:FindFirstChild("Bricks")
					if firesignal and bricks and bricks:FindFirstChild("Caption") then
						firesignal(bricks.Caption.OnClientEvent, "You're exhausted.")
					end
				end)

				local noStaminaSound = Instance.new("Sound")
				noStaminaSound.SoundId = "rbxassetid://8258601891"
				noStaminaSound.Volume = 0.8
				noStaminaSound.Parent = Workspace
				noStaminaSound:Play()
				Debris:AddItem(noStaminaSound, 3)

				TweenService:Create(Vignette, TweenInfo.new(0.3), {ImageTransparency = 0}):Play()
				task.wait(0.3)
				TweenService:Create(Vignette, TweenInfo.new(10), {ImageTransparency = 1}):Play()

				while staminaMax > stamina and StaminaGui and StaminaGui.Parent do
					stamina = math.min(stamina + 1, staminaMax)
					Fill.Size = UDim2.new(stamina / staminaMax, 0, 1, 0)
					task.wait(sprintTime / 50)
				end
				cooldown = false
			elseif staminaMax > stamina then
				stamina = math.min(stamina + 1, staminaMax)
				Fill.Size = UDim2.new(stamina / staminaMax, 0, 1, 0)
				task.wait(sprintTime / 50)
			else
				break
			end
		end
	end

	isSprinting = false
	activeLoop = false
	updateButtonVisual(false)
	if Hum and Hum.Parent then Hum:SetAttribute("SpeedBoost", 0) end
	transitionToTargetSpeed()
end

table.insert(G.SprintConnections, MobileBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		mobileHolding = true
		activeTouchObj = input
		task.spawn(startSprint)
	end
end))

table.insert(G.SprintConnections, MobileBtn.InputEnded:Connect(function(input)
	if input == activeTouchObj or input.UserInputType == Enum.UserInputType.MouseButton1 then
		mobileHolding = false
		activeTouchObj = nil
	end
end))

table.insert(G.SprintConnections, UIS.TouchEnded:Connect(function(input)
	if input == activeTouchObj then
		mobileHolding = false
		activeTouchObj = nil
	end
end))
