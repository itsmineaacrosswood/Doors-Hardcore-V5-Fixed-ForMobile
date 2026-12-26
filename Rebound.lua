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

G.ReboundAssetCache = G.ReboundAssetCache or {audio = {}, modelAssetId = nil}

local function hashString(u)
	local hash = 0
	for i = 1, #u do
		hash = (hash * 31 + string.byte(u, i)) % 2^32
	end
	return tostring(hash)
end

local function loadAudio(url)
	if G.ReboundAssetCache.audio[url] then return G.ReboundAssetCache.audio[url] end
	if not (writefile and getcustomasset and request) then return nil end
	local fileName = "reb_a_" .. hashString(url) .. ".mp3"
	if not (isfile and isfile(fileName)) then
		local ok, res = pcall(request, {Url = url, Method = "GET"})
		if not ok or not res or res.StatusCode ~= 200 then return nil end
		pcall(writefile, fileName, res.Body)
	end
	local okA, id = pcall(getcustomasset, fileName)
	if okA and id then G.ReboundAssetCache.audio[url] = id return id end
	return nil
end

local function createSingleReboundModel()
	if not (writefile and getcustomasset and request) then return nil end
	local assetId = G.ReboundAssetCache.modelAssetId
	if not assetId then
		local fileName = "reb_m_" .. hashString(MODEL_URL) .. ".rbxm"
		if not (isfile and isfile(fileName)) then
			local ok, res = pcall(request, {Url = MODEL_URL, Method = "GET"})
			if not ok or not res or res.StatusCode ~= 200 then return nil end
			pcall(writefile, fileName, res.Body)
		end
		local okA, id = pcall(getcustomasset, fileName)
		if okA and id then
			assetId = id
			G.ReboundAssetCache.modelAssetId = id
		end
	end
	if not assetId then return nil end
	local okObj, obj = pcall(function() return game:GetObjects(assetId)[1] end)
	return okObj and obj or nil
end

local function isAlive(plr)
	local c = plr and plr.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return c and h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") ~= nil
end

local function isBoss(latestRoom)
	local r = latestRoom.Value
	if r == 50 or r == 100 then return true end
	return Workspace:FindFirstChild("SeekMovingNewClone") ~= nil or Workspace:FindFirstChild("SeekMoving") ~= nil
end

local function triggerJumpscare(plr, snd)
	if snd then snd:Stop() end
	local pg = plr:FindFirstChild("PlayerGui")
	if not pg then return end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ReboundJs"
	gui.IgnoreGuiInset = true
	gui.Parent = pg

	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Position = UDim2.new(0.25, 0, 0.15, 0)
	img.Size = UDim2.new(0.5, 0, 0.7, 0)
	img.Image = "rbxassetid://10914800940"
	img.Parent = gui

	local jsId = loadAudio(JS_SND_URL)
	if jsId then
		local s = Instance.new("Sound")
		s.SoundId = jsId
		s.Volume = 4
		s.Parent = Workspace
		s:Play()
		Debris:AddItem(s, 4)
	end

	local c = plr.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h and h.Health > 0 then
		h:TakeDamage(100)
		pcall(function()
			ReplicatedStorage.GameStats["Player_" .. plr.Name].Total.DeathCause.Value = "Rebound"
		end)
	end
	Debris:AddItem(gui, 1.5)
end

local function SpawnReb()
	if G.ReboundRunning then return end
	G.ReboundRunning = true

	local plr = Players.LocalPlayer
	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local currentRooms = Workspace:WaitForChild("CurrentRooms")

	local warnId = loadAudio(WARN_SND_URL)
	if warnId then
		local w = Instance.new("Sound")
		w.SoundId = warnId
		w.Volume = 5
		w.Parent = Workspace
		w:Play()
		Debris:AddItem(w, 8)
	end

	local camShake = G.SharedCamShake
	if camShake then
		pcall(function() camShake:Start() end)
		camShake:ShakeOnce(10, 3, 0.1, 6, 2, 0.5)
	end

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ReboundWarnEffect"
	cc.TintColor = Color3.fromRGB(65, 138, 255)
	cc.Saturation = -0.7
	cc.Contrast = 0.2
	cc.Parent = Lighting
	TweenService:Create(cc, TweenInfo.new(12), {
		TintColor = Color3.fromRGB(255, 255, 255),
		Saturation = 0,
		Contrast = 0
	}):Play()
	Debris:AddItem(cc, 12.5)

	local entity = createSingleReboundModel()
	if not entity then
		G.ReboundRunning = false
		return
	end

	local entityPart = entity.PrimaryPart or entity:FindFirstChildWhichIsA("BasePart")
	if not entityPart then
		entity:Destroy()
		G.ReboundRunning = false
		return
	end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
			obj.CastShadow = false
		elseif obj:IsA("ParticleEmitter") then
			if obj.Rate > 14 then obj.Rate = 14 end
		elseif obj:IsA("Light") then
			obj.Shadows = false
		end
	end

	entity.Parent = Workspace
	local moveId = loadAudio(MOVE_SND_URL)
	local moving = Instance.new("Sound")
	if moveId then moving.SoundId = moveId end
	moving.Volume = 10
	moving.Looped = true
	moving.Parent = entityPart

	local died = false
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local function runPass()
		if died or not entity.Parent or isBoss(latestRoom) then return end
		local spawnRoom = currentRooms:FindFirstChild(tostring(latestRoom.Value + 1)) or currentRooms:FindFirstChild(tostring(latestRoom.Value))
		local exitPart = spawnRoom and (spawnRoom:FindFirstChild("RoomExit") or spawnRoom:FindFirstChild("RoomEntrance"))
		if not exitPart then return end

		entityPart.CFrame = exitPart.CFrame + Vector3.new(0, 0.6, 0)
		task.wait(3.5)
		if died or not entity.Parent or isBoss(latestRoom) then return end

		moving:Play()
		local passActive = true
		local shakenThisPass = false

		task.spawn(function()
			while passActive and entity.Parent and not died do
				task.wait(0.25)
				if not isAlive(plr) then died = true break end
				local char = plr.Character
				local hrp = char:FindFirstChild("HumanoidRootPart")
				local dist = (entityPart.Position - hrp.Position).Magnitude

				if 65 >= dist and not shakenThisPass and camShake then
					shakenThisPass = true
					camShake:ShakeOnce(14, 9, 0, 2, 1, 6)
				end

				if 48 >= dist and not char:GetAttribute("Hiding") and not isBoss(latestRoom) then
					rayParams.FilterDescendantsInstances = {entity, char}
					local hit = Workspace:Raycast(entityPart.Position, hrp.Position - entityPart.Position, rayParams)
					if not hit then
						died = true
						triggerJumpscare(plr, moving)
						break
					end
				end
			end
		end)

		local minR = math.max(1, latestRoom.Value - 7)
		for i = latestRoom.Value, minR, -1 do
			if died or not entity.Parent then break end
			local r = currentRooms:FindFirstChild(tostring(i))
			local ent = r and r:FindFirstChild("RoomEntrance")
			if ent then
				local tw = TweenService:Create(entityPart, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {CFrame = ent.CFrame + Vector3.new(0, 0.9, 0)})
				tw:Play()
				tw.Completed:Wait()
			end
		end

		passActive = false
		moving:Stop()
		entityPart.CFrame = CFrame.new(0, -500, 0)
	end

	pcall(runPass)

	local rebounds = 4
	while rebounds > 0 and not died do
		latestRoom.Changed:Wait()
		if died or not isAlive(plr) or isBoss(latestRoom) then break end
		task.wait(2)
		pcall(runPass)
		rebounds -= 1
	end

	if moving then moving:Stop() end
	if entity and entity.Parent then entity:Destroy() end

	if not died and isAlive(plr) and G.GrantHardcoreAchievement then
		pcall(G.GrantHardcoreAchievement, "Rebound")
	end

	G.ReboundRunning = false
end

task.spawn(function() pcall(SpawnReb) end)
