-- Rebound Fixed (V5)
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local baseF = "https://" .. ghHost .. "/Francisco1692qzd/"
local MODEL_URL = baseF .. "Doors-Hotel-Hardcore/main/rebounderlol.rbxm"
local MOVE_SND_URL = baseF .. "RevivedOldHardcore/main/MovingRebound.mp3"
local JS_SND_URL = baseF .. "RevivedOldHardcore/main/JumpscareReb.mp3"
local WARN_SND_URL = baseF .. "RevivedOldHardcore/main/Warning.mp3"

G.ReboundAssetCache = G.ReboundAssetCache or {
	audio = {},
	modelTemplate = nil
}

local function hashString(u)
	local hash = 0
	for i = 1, #u do
		hash = (hash * 31 + string.byte(u, i)) % 2^32
	end
	return tostring(hash)
end

local function loadReboundAudio(url)
	if G.ReboundAssetCache.audio[url] then
		return G.ReboundAssetCache.audio[url]
	end
	if not (writefile and getcustomasset and request) then return nil end

	local fileName = "rebound_fix_" .. hashString(url) .. ".mp3"
	local okExists, exists = pcall(function() return isfile and isfile(fileName) end)
	if okExists and exists then
		local okAsset, assetId = pcall(function() return getcustomasset(fileName) end)
		if okAsset and assetId then
			G.ReboundAssetCache.audio[url] = assetId
			return assetId
		end
	end

	local okReq, response = pcall(function()
		return request({
			Url = url,
			Method = "GET",
			Headers = { ["Accept"] = "audio/mpeg, audio/ogg, audio/octet-stream" }
		})
	end)
	if not okReq or not response or response.StatusCode ~= 200 then return nil end

	pcall(writefile, fileName, response.Body)
	local okAsset, assetId = pcall(function() return getcustomasset(fileName) end)
	if okAsset and assetId then
		G.ReboundAssetCache.audio[url] = assetId
		return assetId
	end
	return nil
end

local function loadReboundModel(url)
	if G.ReboundAssetCache.modelTemplate and G.ReboundAssetCache.modelTemplate.Parent ~= nil then
		local okClone, cloned = pcall(function() return G.ReboundAssetCache.modelTemplate:Clone() end)
		if okClone and cloned then return cloned end
	end
	if not (writefile and getcustomasset and request) then return nil end

	local fileName = "rebound_" .. hashString(url) .. ".rbxm"
	local okExists, exists = pcall(function() return isfile and isfile(fileName) end)
	if not (okExists and exists) then
		local okReq, response = pcall(function()
			return request({Url = url, Method = "GET"})
		end)
		if not okReq or not response or response.StatusCode ~= 200 then return nil end
		pcall(writefile, fileName, response.Body)
	end

	local okAsset, assetId = pcall(function() return getcustomasset(fileName) end)
	if not okAsset or not assetId then return nil end

	local okObj, result = pcall(function() return game:GetObjects(assetId)[1] end)
	if okObj and result then
		G.ReboundAssetCache.modelTemplate = result:Clone()
		return result
	end
	return nil
end

local function isPlayerAlive(plr)
	local char = plr and plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return char ~= nil and hum ~= nil and hum.Health > 0 and char:FindFirstChild("HumanoidRootPart") ~= nil
end

local function isBossActive(latestRoom)
	local room = latestRoom.Value
	if room == 50 or room == 100 then return true end
	if Workspace:FindFirstChild("SeekMovingNewClone") or Workspace:FindFirstChild("SeekMoving") then
		return true
	end
	for _, sound in ipairs(ReplicatedStorage:GetChildren()) do
		if sound:IsA("Sound") and sound.IsPlaying then
			if sound.Name == "Shade" or sound.Name == "SeekMusic" or sound.Name == "FigureMusic" then
				return true
			end
		end
	end
	return false
end

local function triggerReboundJumpscare(plr, movingSound)
	if movingSound then movingSound:Stop() end
	local playerGui = plr:FindFirstChild("PlayerGui")
	if not playerGui then return end

	local oldGui = playerGui:FindFirstChild("ReboundJs")
	if oldGui then oldGui:Destroy() end

	local ReboundJs = Instance.new("ScreenGui")
	ReboundJs.Name = "ReboundJs"
	ReboundJs.IgnoreGuiInset = true
	ReboundJs.ResetOnSpawn = false
	ReboundJs.Parent = playerGui

	local Static = Instance.new("ImageLabel")
	Static.Name = "Static"
	Static.BackgroundTransparency = 1
	Static.Size = UDim2.new(1.4, 0, 1.4, 0)
	Static.Position = UDim2.new(-0.2, 0, -0.2, 0)
	Static.Image = "rbxassetid://236543215"
	Static.ImageTransparency = 1
	Static.Parent = ReboundJs

	local ReboundImg = Instance.new("ImageLabel")
	ReboundImg.Name = "Rebound"
	ReboundImg.BackgroundTransparency = 1
	ReboundImg.Position = UDim2.new(0.4866, 0, 0.4793, 0)
	ReboundImg.Size = UDim2.new(0.0267, 0, 0.0387, 0)
	ReboundImg.Image = "rbxassetid://10914800940"
	ReboundImg.Parent = ReboundJs

	task.spawn(function()
		local toggle = false
		while ReboundJs and ReboundJs.Parent do
			toggle = not toggle
			Static.Image = toggle and "rbxassetid://236543215" or "rbxassetid://236777652"
			Static.Rotation = toggle and 0 or 180
			task.wait(0.06)
		end
	end)

	task.spawn(function()
		local jsAudio = loadReboundAudio(JS_SND_URL)
		if jsAudio then
			local jumpscare = Instance.new("Sound")
			jumpscare.SoundId = jsAudio
			jumpscare.Volume = 5
			jumpscare.Parent = Workspace
			jumpscare:Play()
			Debris:AddItem(jumpscare, 6)
		end

		TweenService:Create(Static, TweenInfo.new(0.45), {ImageTransparency = 0.75}):Play()
		TweenService:Create(ReboundImg, TweenInfo.new(0.45), {
			Size = UDim2.new(1.5, 0, 2.1, 0),
			Position = UDim2.new(-0.25, 0, -0.55, 0)
		}):Play()

		task.wait(0.3)
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			hum:TakeDamage(100)
			local gameStats = ReplicatedStorage:FindFirstChild("GameStats")
			local stats = gameStats and gameStats:FindFirstChild("Player_" .. plr.Name)
			if stats and stats:FindFirstChild("Total") and stats.Total:FindFirstChild("DeathCause") then
				stats.Total.DeathCause.Value = "Rebound"
			end
			local hints = {
				"You died to the entity designated as Rebound...",
				"He could trick you by coming through the next doors in the next few seconds!",
				"Whenever this happens, do not go forward, stay on your desired hiding spot!"
			}
			local remotesFolder = ReplicatedStorage:FindFirstChild("RemotesFolder")
			if remotesFolder and remotesFolder:FindFirstChild("DeathHint") then
				pcall(firesignal, remotesFolder.DeathHint.OnClientEvent, hints, "Blue")
			elseif ReplicatedStorage:FindFirstChild("Bricks") and ReplicatedStorage.Bricks:FindFirstChild("DeathHint") then
				pcall(firesignal, ReplicatedStorage.Bricks.DeathHint.OnClientEvent, hints)
			end
		end

		task.wait(0.5)
		if ReboundJs and ReboundJs.Parent then
			TweenService:Create(Static, TweenInfo.new(0.6), {ImageTransparency = 1}):Play()
			TweenService:Create(ReboundImg, TweenInfo.new(0.3), {ImageTransparency = 1}):Play()
			task.wait(0.65)
			ReboundJs:Destroy()
		end
	end)
end

local function getCamShaker()
	if G.SharedCamShake then
		pcall(function() G.SharedCamShake:Start() end)
		return G.SharedCamShake
	end
	local okShake, cameraShaker = pcall(require, ReplicatedStorage:WaitForChild("CameraShaker"))
	if okShake and cameraShaker then
		local camera = Workspace.CurrentCamera
		local cs = cameraShaker.new(Enum.RenderPriority.Last.Value, function(cf)
			if camera then
				camera.CFrame = camera.CFrame * cf
			end
		end)
		cs:Start()
		return cs
	end
	return nil
end

local function runSingleReboundPass(camShake, state)
	if state.playerDied then return end

	local plr = Players.LocalPlayer
	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local currentRooms = Workspace:WaitForChild("CurrentRooms")
	local plusRoom = latestRoom.Value + 1
	local speed = 2

	local entity = loadReboundModel(MODEL_URL)
	if not entity then return end

	local entityPart = entity.PrimaryPart or entity:FindFirstChildWhichIsA("BasePart")
	local spawnRoom = currentRooms:FindFirstChild(tostring(plusRoom)) or currentRooms:FindFirstChild(tostring(latestRoom.Value))
	local exitPart = spawnRoom and (spawnRoom:FindFirstChild("RoomExit") or spawnRoom:FindFirstChild("RoomEntrance"))

	if not entityPart or not exitPart then
		entity:Destroy()
		return
	end

	for _, part in ipairs(entity:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.Anchored = true
			part.CastShadow = false
		elseif part:IsA("ParticleEmitter") then
			if part.Rate > 35 then part.Rate = 35 end
		end
	end

	entityPart.CFrame = exitPart.CFrame + Vector3.new(0, 0.6, 0)
	entity.Parent = Workspace
	Debris:AddItem(entity, 50)

	task.wait(4)
	if not entity.Parent or isBossActive(latestRoom) or state.playerDied then
		if entity.Parent then entity:Destroy() end
		return
	end

	local rebmoving = loadReboundAudio(MOVE_SND_URL)
	local moving = Instance.new("Sound")
	if rebmoving then moving.SoundId = rebmoving end
	moving.Volume = 10
	moving.Looped = true
	moving.Parent = entityPart
	moving:Play()

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	task.spawn(function()
		while entity and entity.Parent and entityPart and entityPart.Parent and not state.playerDied do
			task.wait(0.25)
			if not isPlayerAlive(plr) then
				state.playerDied = true
				break
			end

			local char = plr.Character
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local dist = (entityPart.Position - hrp.Position).Magnitude

			if camShake and 150 >= dist then
				local power = math.clamp(1 - (dist / 150), 0.15, 1)
				camShake:ShakeOnce(12 * power, 10, 0.05, 0.45)
			end

			if 50 >= dist and not char:GetAttribute("Hiding") and not isBossActive(latestRoom) then
				rayParams.FilterDescendantsInstances = {entity, char}
				local dir = hrp.Position - entityPart.Position
				local hit = Workspace:Raycast(entityPart.Position, dir, rayParams)
				if not hit then
					state.playerDied = true
					triggerReboundJumpscare(plr, moving)
					break
				end
			end
		end
	end)

	local minRoom = math.max(1, latestRoom.Value - 7)
	for i = latestRoom.Value, minRoom, -1 do
		if state.playerDied then break end
		local room = currentRooms:FindFirstChild(tostring(i))
		local entrance = room and room:FindFirstChild("RoomEntrance")
		if entrance and entityPart and entityPart.Parent then
			local moveTween = TweenService:Create(
				entityPart,
				TweenInfo.new(speed, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{CFrame = entrance.CFrame + Vector3.new(0, 0.9, 0)}
			)
			moveTween:Play()
			moveTween.Completed:Wait()
		end
	end

	if moving and moving.Parent then moving:Stop() end
	if entity and entity.Parent then
		entityPart.Anchored = false
		Debris:AddItem(entity, 3)
	end
end

local function SpawnReb()
	if G.ReboundRunning then return end
	G.ReboundRunning = true

	local state = {playerDied = false}
	local maxRebounds = 5

	local rebarrival = loadReboundAudio(WARN_SND_URL)
	if rebarrival then
		local arrival = Instance.new("Sound")
		arrival.SoundId = rebarrival
		arrival.Volume = 5
		arrival.Parent = Workspace
		arrival:Play()
		Debris:AddItem(arrival, 8)
	end

	local camShake = getCamShaker()
	if camShake then
		camShake:ShakeOnce(9, 4, 0.1, 4.5)
	end

	local warnEffect = Instance.new("ColorCorrectionEffect")
	warnEffect.Name = "ReboundWarnEffect"
	warnEffect.TintColor = Color3.fromRGB(65, 138, 255)
	warnEffect.Saturation = -0.7
	warnEffect.Contrast = 0.2
	warnEffect.Parent = Lighting
	TweenService:Create(warnEffect, TweenInfo.new(15), {
		TintColor = Color3.fromRGB(255, 255, 255),
		Saturation = 0,
		Contrast = 0
	}):Play()
	Debris:AddItem(warnEffect, 15)

	pcall(runSingleReboundPass, camShake, state)

	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")

	while maxRebounds > 0 and not state.playerDied do
		latestRoom.Changed:Wait()
		if state.playerDied or not isPlayerAlive(Players.LocalPlayer) then
			state.playerDied = true
			break
		end
		task.wait(2)
		pcall(runSingleReboundPass, camShake, state)
		maxRebounds -= 1
	end

	if not state.playerDied and isPlayerAlive(Players.LocalPlayer) and G.GrantHardcoreAchievement then
		pcall(G.GrantHardcoreAchievement, "Rebound")
	end

	G.ReboundRunning = false
end

pcall(SpawnReb)
