-- Cease Fixed (V5)
local G = getgenv()
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local MODEL_URL = "https://" .. ghHost .. "/Francisco1692qzd/Doors-Hotel-Hardcore/main/Cease.rbxm"

G.CeaseAssetCache = G.CeaseAssetCache or {
	modelTemplate = nil
}

local function hashString(u)
	local hash = 0
	for i = 1, #u do
		hash = (hash * 31 + string.byte(u, i)) % 2^32
	end
	return tostring(hash)
end

local function loadCeaseModel(url)
	if G.CeaseAssetCache.modelTemplate and G.CeaseAssetCache.modelTemplate.Parent ~= nil then
		local okClone, cloned = pcall(function() return G.CeaseAssetCache.modelTemplate:Clone() end)
		if okClone and cloned then return cloned end
	end
	if not (writefile and getcustomasset and request) then return nil end

	local fileName = "cease_" .. hashString(url) .. ".rbxm"
	local success, exists = pcall(function() return isfile and isfile(fileName) end)

	if not (success and exists) then
		local okReq, response = pcall(request, {Url = url, Method = "GET"})
		if not okReq or not response or response.StatusCode ~= 200 or not response.Body then
			return nil
		end
		pcall(writefile, fileName, response.Body)
	end

	local okAsset, assetId = pcall(getcustomasset, fileName)
	if not okAsset or not assetId then return nil end

	local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
	if loadSuccess and result then
		G.CeaseAssetCache.modelTemplate = result:Clone()
		return result
	end
	return nil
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

local function ceasetheroom()
	if G.CeaseRunning then return end
	G.CeaseRunning = true

	local flySpeed = 58
	local heightOffset = Vector3.new(0, 3.8, 0)
	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local currentRooms = Workspace:WaitForChild("CurrentRooms")
	local player = Players.LocalPlayer

	if isBossActive(latestRoom) then
		G.CeaseRunning = false
		return
	end

	local entity = loadCeaseModel(MODEL_URL)
	if not entity then
		G.CeaseRunning = false
		return
	end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
			obj.CastShadow = false
		elseif obj:IsA("BodyMover") then
			obj:Destroy()
		elseif obj:IsA("ParticleEmitter") then
			if obj.Rate > 18 then obj.Rate = 18 end
		end
	end

	entity.Parent = Workspace
	Debris:AddItem(entity, 120)

	local entityPart = entity:FindFirstChild("Cease") or entity:FindFirstChildWhichIsA("BasePart")
	if not entityPart then
		entity:Destroy()
		G.CeaseRunning = false
		return
	end

	local camShake = G.SharedCamShake
	if camShake then
		pcall(function() camShake:Start() end)
		camShake:ShakeOnce(2.4, 25, 0.5, 2)
	end

	local silenceSound = entity:FindFirstChild("Silence", true)
	local rushSound = entity:FindFirstChild("Rush", true)
	local startAmbience = entity:FindFirstChild("Ambeince_Cease_Start", true)
	if silenceSound and silenceSound:IsA("Sound") then silenceSound:Play() end
	if startAmbience and startAmbience:IsA("Sound") then startAmbience:Play() end

	local tweenLights = TweenInfo.new(1)
	local blueColor = {Color = Color3.fromRGB(0, 0, 255)}
	local darkBlueColor = {Color = Color3.fromRGB(0, 0, 155)}

	local cachedLightTargets = {}
	for offset = 0, 2 do
		local r = currentRooms:FindFirstChild(tostring(latestRoom.Value - offset))
		if r then
			for _, v in ipairs(r:GetDescendants()) do
				if v:IsA("Light") and not v:GetAttribute("ChristmasStyled") then
					table.insert(cachedLightTargets, v)
					TweenService:Create(v, tweenLights, blueColor):Play()
					if v.Parent and v.Parent.Name == "LightFixture" and v.Parent:IsA("BasePart") then
						table.insert(cachedLightTargets, v.Parent)
						TweenService:Create(v.Parent, tweenLights, blueColor):Play()
					end
				end
			end
		end
	end

	task.delay(3, function()
		for _, target in ipairs(cachedLightTargets) do
			if target and target.Parent then
				TweenService:Create(target, tweenLights, darkBlueColor):Play()
			end
		end
	end)

	task.wait(2)
	if rushSound and rushSound:IsA("Sound") and entity.Parent then rushSound:Play() end

	local startRoomNum = math.max(1, latestRoom.Value - 6)
	local endRoomNum = latestRoom.Value + 1
	local waypoints = {}

	for num = startRoomNum, endRoomNum do
		local room = currentRooms:FindFirstChild(tostring(num))
		if room then
			local entrance = room:FindFirstChild("RoomEntrance")
			if entrance then
				table.insert(waypoints, entrance.CFrame + heightOffset)
			end

			local nodes = room:FindFirstChild("Nodes")
			local nodeChildren = nodes and nodes:GetChildren() or {}
			if #nodeChildren > 0 then
				for v = 1, #nodeChildren do
					local n = nodes:FindFirstChild(tostring(v))
					if n then table.insert(waypoints, n.CFrame + heightOffset) end
				end
			end

			local exit = room:FindFirstChild("RoomExit")
			if exit then
				table.insert(waypoints, exit.CFrame + heightOffset)
			end

			if num == endRoomNum then
				local doorModel = room:FindFirstChild("Door")
				local doorPart = doorModel and (doorModel:FindFirstChild("Door") or doorModel:FindFirstChildWhichIsA("BasePart"))
				if doorPart then
					table.insert(waypoints, doorPart.CFrame + heightOffset)
				end
			end
		end
	end

	if #waypoints > 0 then
		if entity:IsA("Model") then entity:PivotTo(waypoints[1]) else entityPart.CFrame = waypoints[1] end
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {entity}
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local killed, active = false, true
	local function canSeeTarget(target, range)
		if killed then return false end
		local hrp = target:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		local origin = entityPart.Position
		local diff = hrp.Position - origin
		if diff.Magnitude > range then return false end
		local result = Workspace:Raycast(origin, diff.Unit * range, rayParams)
		if result and result.Instance and result.Instance:IsDescendantOf(target) then
			killed = true
			return true
		end
		return false
	end

	local shakenRecently = false
	task.spawn(function()
		while active and entity and entity.Parent and not killed do
			task.wait(0.12)
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if char and hum and hrp and hum.Health > 0 then
				if canSeeTarget(char, 60) and hum.MoveDirection.Magnitude > 0 then
					hum:TakeDamage(100)
					pcall(function()
						ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Cease"
						local hints = {
							"You died to Cease...",
							"Maybe trying to not move when he's nearby?"
						}
						local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
						if rem and rem:FindFirstChild("DeathHint") then
							firesignal(rem.DeathHint.OnClientEvent, hints, "Blue")
						end
					end)
					break
				end
				if 65 >= (entityPart.Position - hrp.Position).Magnitude and camShake and not shakenRecently then
					shakenRecently = true
					camShake:ShakeOnce(2.4, 25, 0.5, 2)
					task.delay(1.8, function() shakenRecently = false end)
				end
			end
		end
	end)

	for idx = 2, #waypoints do
		if not entity or not entity.Parent or killed then break end
		local targetPos = waypoints[idx].Position
		local startPos = entity:GetPivot().Position
		local duration = math.max((targetPos - startPos).Magnitude / flySpeed, 0.05)
		local elapsed = 0

		while duration > elapsed and entity and entity.Parent and not killed do
			elapsed += RunService.Heartbeat:Wait()
			local alpha = math.clamp(elapsed / duration, 0, 1)
			local currentPos = startPos:Lerp(targetPos, alpha)
			local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
			local finalCF = CFrame.new(currentPos) * lookCF.Rotation
			if entity:IsA("Model") then entity:PivotTo(finalCF) else entityPart.CFrame = finalCF end
		end
	end

	active = false
	if not killed and G.GrantHardcoreAchievement then
		pcall(G.GrantHardcoreAchievement, "Cease")
	end

	if rushSound and rushSound:IsA("Sound") then rushSound:Stop() end
	if silenceSound and silenceSound:IsA("Sound") then silenceSound:Stop() end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = false
			obj.CanCollide = false
		end
	end
	if entityPart and entityPart.Parent then
		entityPart.Anchored = false
	end

	Debris:AddItem(entity, 3)
	G.CeaseRunning = false
end

task.spawn(function() pcall(ceasetheroom) end)
