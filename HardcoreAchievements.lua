-- Achievements for all entities
local G = getgenv()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

if G.HardcoreAchCleanup then
	pcall(G.HardcoreAchCleanup)
end

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

G.HardcoreAchImgCache = G.HardcoreAchImgCache or {}

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local imgBase = "https://" .. ghHost .. "/Francisco1692qzd/AchievementsImages/main/"
local FALLBACK_ICON = "rbxassetid://11394027261"

local function ImageLoader(rawUrl, fallbackId)
	if G.HardcoreAchImgCache[rawUrl] then
		return G.HardcoreAchImgCache[rawUrl]
	end
	if not (writefile and getcustomasset and request) then
		return fallbackId
	end
	local hash = 0
	for i = 1, #rawUrl do
		hash = (hash * 31 + string.byte(rawUrl, i)) % 2^32
	end
	local fileName = "HardcoreAchImg_" .. tostring(hash) .. ".png"
	local okFile, exists = pcall(function() return isfile and isfile(fileName) end)
	if okFile and exists then
		local okAsset, asset = pcall(getcustomasset, fileName)
		if okAsset and asset then
			G.HardcoreAchImgCache[rawUrl] = asset
			return asset
		end
	end
	local okReq, res = pcall(function() return request({Url = rawUrl, Method = "GET"}) end)
	if not okReq or not res or res.StatusCode ~= 200 or not res.Body then
		return fallbackId
	end
	pcall(writefile, fileName, res.Body)
	local okAsset, asset = pcall(getcustomasset, fileName)
	local finalImg = (okAsset and asset) or fallbackId
	if okAsset and asset then
		G.HardcoreAchImgCache[rawUrl] = asset
	end
	return finalImg
end

local AchievementsData = {
	HardcoreSurvivor = {
		Title = "HARDCORE SURVIVOR",
		Desc = "You survived the 100 rooms of Hardcore!",
		Reason = "Survive until Room 100. Congrats!",
		Image = FALLBACK_ICON
	},
	Shocker = {
		Title = "Shocking Experience",
		Desc = "Look at me.",
		Reason = "Encounter Shocker.",
		Image = "rbxassetid://94319277869668"
	},
	Rebound = {
		Title = "Out of Many Rebounds",
		Desc = "Back for more!",
		Reason = "Encounter Rebound.",
		Image = "rbxassetid://14889947785"
	},
	Ripper = {
		Title = "Torn Apart",
		Desc = "Don't Leave Too Early.",
		Reason = "Encounter Ripper.",
		Image = "rbxassetid://12231244908"
	},
	DeerGod = {
		Title = "Last Chance to Look Away",
		Desc = "Why are you running?",
		Reason = "Encounter Dear God.",
		Image = "rbxassetid://11394027261"
	},
	Silence = {
		Title = "Eyes Closed Ears Open",
		Desc = "Shhh.. do you hear that?",
		Reason = "Successfully encounter Silence",
		Image = FALLBACK_ICON
	},
	Multimonster = {
		Title = "A Nostalgic Fright",
		Desc = "So many familiar faces!",
		Reason = "Encounter Multimonster (known as A-60).",
		Image = FALLBACK_ICON
	}
}

task.spawn(function()
	AchievementsData.HardcoreSurvivor.Image = ImageLoader(imgBase .. "Door100Achievement.png", FALLBACK_ICON)
	AchievementsData.Silence.Image = ImageLoader(imgBase .. "silenceachievement.png", FALLBACK_ICON)
	AchievementsData.Multimonster.Image = ImageLoader(imgBase .. "a60achievement.png", FALLBACK_ICON)
end)

local function findAchModule()
	local mainUI = playerGui:FindFirstChild("MainUI")
	if mainUI then
		local init = mainUI:FindFirstChild("Initiator")
		local mg = init and init:FindFirstChild("Main_Game")
		local rl = mg and mg:FindFirstChild("RemoteListener")
		local mods = rl and rl:FindFirstChild("Modules")
		local direct = mods and mods:FindFirstChild("AchievementUnlock")
		if direct and direct:IsA("ModuleScript") then
			return direct
		end
	end
	local found = playerGui:FindFirstChild("AchievementUnlock", true)
	if found and found:IsA("ModuleScript") then
		return found
	end
	return nil
end

local function showFallbackToast(data)
	local old = playerGui:FindFirstChild("HardcoreFallbackAchGui")
	if old then old:Destroy() end

	local sg = Instance.new("ScreenGui")
	sg.Name = "HardcoreFallbackAchGui"
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = playerGui

	local card = Instance.new("Frame")
	card.Size = UDim2.new(0, 310, 0, 82)
	card.Position = UDim2.new(0.5, -155, 0, -100)
	card.BackgroundColor3 = Color3.fromRGB(28, 22, 19)
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	card.Parent = sg

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 222, 189)
	stroke.Thickness = 2
	stroke.Parent = card

	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.new(0, 62, 0, 62)
	icon.Position = UDim2.new(0, 10, 0.5, -31)
	icon.BackgroundTransparency = 1
	icon.Image = data.Image
	icon.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -86, 0, 22)
	titleLbl.Position = UDim2.new(0, 80, 0, 8)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.Oswald
	titleLbl.TextSize = 20
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = Color3.fromRGB(255, 222, 189)
	titleLbl.Text = data.Title
	titleLbl.Parent = card

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.new(1, -86, 0, 18)
	descLbl.Position = UDim2.new(0, 80, 0, 31)
	descLbl.BackgroundTransparency = 1
	descLbl.Font = Enum.Font.Oswald
	descLbl.TextSize = 15
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextColor3 = Color3.fromRGB(220, 200, 180)
	descLbl.Text = data.Desc
	descLbl.Parent = card

	local reasonLbl = Instance.new("TextLabel")
	reasonLbl.Size = UDim2.new(1, -86, 0, 18)
	reasonLbl.Position = UDim2.new(0, 80, 0, 50)
	reasonLbl.BackgroundTransparency = 1
	reasonLbl.Font = Enum.Font.Oswald
	reasonLbl.TextSize = 14
	reasonLbl.TextXAlignment = Enum.TextXAlignment.Left
	reasonLbl.TextColor3 = Color3.fromRGB(175, 160, 145)
	reasonLbl.Text = data.Reason
	reasonLbl.Parent = card

	local snd = Instance.new("Sound")
	snd.SoundId = "rbxassetid://4590657391"
	snd.Volume = 1.5
	snd.Parent = sg
	snd:Play()

	TweenService:Create(card, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -155, 0, 24)
	}):Play()

	task.delay(4.6, function()
		if card and card.Parent then
			TweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(0.5, -155, 0, -100)
			}):Play()
		end
	end)
	Debris:AddItem(sg, 5.2)
end

local function hookCardOnly(card, data, tempConns)
	for _, obj in ipairs(card:GetDescendants()) do
		if obj:IsA("TextLabel") then
			local function fixText()
				if obj.Text == "Out Of My Way" or obj.Text:find("Out Of My Way") then
					obj.Text = data.Title
				elseif obj.Text == "I'm walkin' here!" or obj.Text:find("walkin' here") then
					obj.Text = data.Desc
				elseif obj.Text == "Successfully survive Rush." or obj.Text:find("survive Rush") then
					obj.Text = data.Reason
				end
			end
			fixText()
			table.insert(tempConns, obj:GetPropertyChangedSignal("Text"):Connect(fixText))
		elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
			local hasAspect = obj:FindFirstChildOfClass("UIAspectRatioConstraint") ~= nil
			local isSquareSize = (obj.Size.X.Scale > 0 and 0.35 >= obj.Size.X.Scale) or (obj.Size.X.Offset > 0 and 100 >= obj.Size.X.Offset)
			local function fixImg()
				if obj.ScaleType == Enum.ScaleType.Slice then return end
				if hasAspect or isSquareSize or obj.Image:find("10716368344") then
					if obj.Image ~= "" and obj.Image ~= data.Image then
						obj.Image = data.Image
						obj.ImageTransparency = 0
					end
				else
					obj.Image = ""
					obj.ImageTransparency = 1
				end
			end
			fixImg()
			table.insert(tempConns, obj:GetPropertyChangedSignal("Image"):Connect(fixImg))
		end
	end
end

local Unlocked = {}
local Queue = {}
local isShowing = false
local scriptAlive = true
local cachedAchModule = nil

local function ProcessQueue()
	if isShowing or #Queue == 0 or not scriptAlive then return end
	isShowing = true

	while #Queue > 0 and scriptAlive do
		local id = table.remove(Queue, 1)
		local data = AchievementsData[id]
		if data then
			if not cachedAchModule or not cachedAchModule.Parent then
				cachedAchModule = findAchModule()
			end

			if cachedAchModule then
				local tempConns = {}
				local hookedCards = {}

				local function inspectElement(obj)
					if obj:IsA("TextLabel") then
						local function onTitle()
							if obj.Text == "Out Of My Way" or obj.Text:find("Out Of My Way") then
								local card = (obj.Parent and obj.Parent.Parent) or obj.Parent
								if card and not hookedCards[card] then
									hookedCards[card] = true
									hookCardOnly(card, data, tempConns)
								end
							end
						end
						onTitle()
						table.insert(tempConns, obj:GetPropertyChangedSignal("Text"):Connect(onTitle))
					end
				end

				local guiConn = playerGui.DescendantAdded:Connect(function(obj)
					inspectElement(obj)
					for _, child in ipairs(obj:GetDescendants()) do
						inspectElement(child)
					end
				end)
				table.insert(tempConns, guiConn)

				local okRun = pcall(function()
					require(cachedAchModule)(nil, "SurviveRush")
				end)

				if not okRun then
					showFallbackToast(data)
				end

				task.wait(5.5)
				for _, conn in ipairs(tempConns) do
					pcall(function() conn:Disconnect() end)
				end
			else
				showFallbackToast(data)
				task.wait(5.5)
			end
		end
	end

	isShowing = false
end

local function GrantAchievement(id)
	if not scriptAlive or not AchievementsData[id] then return end
	if Unlocked[id] then return end

	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or not (hum.Health > 0) then return end

	Unlocked[id] = true
	table.insert(Queue, id)
	task.spawn(ProcessQueue)
end

local roomConn = nil
local gameData = ReplicatedStorage:FindFirstChild("GameData")
local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
if latestRoom then
	roomConn = latestRoom.Changed:Connect(function(room)
		if scriptAlive and room >= 100 then
			task.wait(3)
			GrantAchievement("HardcoreSurvivor")
		end
	end)
end

G.HardcoreAchCleanup = function()
	scriptAlive = false
	if roomConn then
		pcall(function() roomConn:Disconnect() end)
		roomConn = nil
	end
end

G.GrantHardcoreAchievement = GrantAchievement
