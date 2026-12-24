-- Shocker Fixed (V5)
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local MODEL_URL = "https://" .. ghHost .. "/Francisco1692qzd/RevivedOldHardcore/main/oldShocker.rbxm"

G.ShockerAssetCache = G.ShockerAssetCache or {
	modelTemplate = nil
}

local function loadShockerModel(url)
	if G.ShockerAssetCache.modelTemplate and G.ShockerAssetCache.modelTemplate.Parent ~= nil then
		local okClone, cloned = pcall(function() return G.ShockerAssetCache.modelTemplate:Clone() end)
		if okClone and cloned then return cloned end
	end
	if not (writefile and getcustomasset and request) then return nil end

	local hash = 0
	for i = 1, #url do
		hash = (hash * 31 + string.byte(url, i)) % 2^32
	end
	local fileName = "shocker_v5_clean_" .. tostring(hash) .. ".rbxm"
	local okEx, exists = pcall(function() return isfile and isfile(fileName) end)

	if not (okEx and exists) then
		local okReq, response = pcall(request, {Url = url, Method = "GET"})
		if not okReq or not response or response.StatusCode ~= 200 or not response.Body then
			return nil
		end
		pcall(writefile, fileName, response.Body)
	end

	local okAsset, assetId = pcall(getcustomasset, fileName)
	if not okAsset or not assetId then return nil end

	local okLoad, result = pcall(function() return game:GetObjects(assetId)[1] end)
	if okLoad and result then
		G.ShockerAssetCache.modelTemplate = result:Clone()
		return result
	end
	return nil
end

local function createFallbackShocker()
	local model = Instance.new("Model")
	model.Name = "Shocker"
	local part = Instance.new("Part")
	part.Name = "OOGA BOOGAAAA"
	part.Size = Vector3.new(3, 3, 3)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Parent = model

	local att = Instance.new("Attachment", part)
	local pe = Instance.new("ParticleEmitter", att)
	pe.Texture = "rbxassetid://94319277869668"
	pe.Rate = 20
	pe.Lifetime = NumberRange.new(0.2, 0.35)
	pe.Speed = NumberRange.new(0, 1)
	pe.Size = NumberSequence.new(3.5)
	pe.LockedToPart = true

	return model
end

local function safeShake(hum, duration, intensity)
	if not hum or not hum.Parent then return end
	task.spawn(function()
		local elapsed = 0
		while duration > elapsed and hum and hum.Parent do
			elapsed += RunService.Heartbeat:Wait()
			local fade = 1 - math.clamp(elapsed / duration, 0, 1)
			local mag = intensity * fade
			hum.CameraOffset = Vector3.new(
				(math.random() - 0.5) * 2 * mag,
				(math.random() - 0.5) * 2 * mag,
				0
			)
		end
		if hum and hum.Parent then
			hum.CameraOffset = Vector3.new(0, 0, 0)
		end
	end)
end

local function SpawnShocker()
	if G.ShockerRunning then return end
	G.ShockerRunning = true

	local function finishShocker()
		G.ShockerRunning = false
	end

	local lp = Players.LocalPlayer
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local cam = Workspace.CurrentCamera
	if not (char and hum and root and cam and hum.Health > 0) then
		finishShocker()
		return
	end

	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
	if latestRoom then
		local r = latestRoom.Value
		if r == 50 or r == 100 then
			finishShocker()
			return
		end
		local currRoom = Workspace.CurrentRooms:FindFirstChild(tostring(r))
		if currRoom and currRoom:FindFirstChild("Eye", true) then
			finishShocker()
			return
		end
	end
	if Workspace:FindFirstChild("SeekMovingNewClone") or Workspace:FindFirstChild("SeekMoving") then
		finishShocker()
		return
	end

	local entity = loadShockerModel(MODEL_URL) or createFallbackShocker()
	if not entity then
		finishShocker()
		return
	end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
			obj.CanTouch = false
			obj.CanQuery = false
			obj.CastShadow = false
		elseif obj:IsA("Sound") and obj.Name == "PlaySound" then
			obj.PlayOnRemove = false
		elseif obj:IsA("ParticleEmitter") then
			if obj.Rate > 40 then obj.Rate = 40 end
		end
	end

	local mainPart = entity:FindFirstChild("OOGA BOOGAAAA") or entity:FindFirstChildWhichIsA("BasePart")
	if not mainPart then
		entity:Destroy()
		finishShocker()
		return
	end

	entity.PrimaryPart = mainPart
	entity:PivotTo(root.CFrame * CFrame.new(0, 0.5, -11))
	entity.Parent = Workspace
	Debris:AddItem(entity, 12)

	local spawnSound = entity:FindFirstChild("PlaySound", true)
	local attackSound = entity:FindFirstChild("HORROR SCREAM 15", true)
	if spawnSound and spawnSound:IsA("Sound") then spawnSound:Play() end

	local function isPlayerLooking()
		local currentCam = Workspace.CurrentCamera
		if not mainPart or not mainPart.Parent or not currentCam then return false end
		local entityPos = mainPart.Position
		local _, onScreen = currentCam:WorldToViewportPoint(entityPos)
		if not onScreen then return false end
		local toEntity = (entityPos - currentCam.CFrame.Position).Unit
		return toEntity:Dot(currentCam.CFrame.LookVector) > 0.68
	end

	local function dismissShocker(grantAch)
		if grantAch and G.GrantHardcoreAchievement then
			pcall(G.GrantHardcoreAchievement, "Shocker")
		end
		if entity and entity.Parent then
			for _, obj in ipairs(entity:GetDescendants()) do
				if obj:IsA("BasePart") then
					obj.CanCollide = false
					obj.Anchored = false
				end
			end
			Debris:AddItem(entity, 2)
		end
		finishShocker()
	end

	task.wait(0.15)
	if not isPlayerLooking() then
		dismissShocker(true)
		return
	end

	local lookingTime = 0
	local timeAway = 0
	local totalElapsed = 0
	local hasAttacked = false

	while entity and entity.Parent and not hasAttacked do
		task.wait(0.06)
		totalElapsed += 0.06
		if totalElapsed >= 5 then
			dismissShocker(true)
			return
		end

		if not char or not char.Parent or not hum or not (hum.Health > 0) then
			if entity and entity.Parent then entity:Destroy() end
			finishShocker()
			return
		end

		if isPlayerLooking() then
			lookingTime += 0.06
			timeAway = 0
		else
			timeAway += 0.06
			if lookingTime > 0.1 and timeAway >= 0.15 then
				dismissShocker(true)
				return
			end
			if timeAway >= 0.5 then
				lookingTime = 0
			end
		end

		if lookingTime >= 1.85 and not hasAttacked then
			hasAttacked = true
			if attackSound and attackSound:IsA("Sound") then attackSound:Play() end

			local lunge = TweenService:Create(
				mainPart,
				TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
				{CFrame = root.CFrame}
			)
			lunge:Play()

			task.delay(0.28, function()
				if hum and hum.Parent and hum.Health > 0 then
					hum:TakeDamage(25)
					safeShake(hum, 0.55, 1.1)

					if not (hum.Health > 0) then
						pcall(function()
							local statsFolder = ReplicatedStorage:FindFirstChild("GameStats")
							local pStat = statsFolder and statsFolder:FindFirstChild("Player_" .. char.Name)
							if pStat and pStat:FindFirstChild("Total") and pStat.Total:FindFirstChild("DeathCause") then
								pStat.Total.DeathCause.Value = "Shocker"
							end
						end)
					end
				end
			end)

			lunge.Completed:Wait()
			task.wait(0.45)
			if entity and entity.Parent then entity:Destroy() end
			finishShocker()
			return
		end
	end

	finishShocker()
end

task.spawn(function() pcall(SpawnShocker) end)
