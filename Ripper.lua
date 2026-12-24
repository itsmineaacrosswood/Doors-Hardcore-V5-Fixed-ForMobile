local G = getgenv()
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

G.RipperAssetCache = G.RipperAssetCache or {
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

G.LoadGithubModel = function(url)
	if G.RipperAssetCache.modelTemplate and G.RipperAssetCache.modelTemplate.Parent ~= nil then
		local okClone, cloned = pcall(function() return G.RipperAssetCache.modelTemplate:Clone() end)
		if okClone and cloned then return cloned end
	end
	if not (writefile and getcustomasset and request) then return nil end

	local fileName = "ripper_v2_" .. hashString(url) .. ".rbxm"
	local success, exists = pcall(function() return isfile and isfile(fileName) end)

	if not (success and exists) then
		local okReq, response = pcall(request, {Url = url, Method = "GET"})
		if not okReq or not response or response.StatusCode ~= 200 or not response.Body or 100 >= #response.Body then
			return nil
		end
		pcall(writefile, fileName, response.Body)
	end

	local okAsset, assetId = pcall(getcustomasset, fileName)
	if not okAsset or not assetId then return nil end

	local loadSuccess, result = pcall(function() return game:GetObjects(assetId)[1] end)
	if loadSuccess and result then
		G.RipperAssetCache.modelTemplate = result:Clone()
		return result
	end
	return nil
end

G.LoadGithubAudio = function(url)
	if G.RipperAssetCache.audio[url] then
		return G.RipperAssetCache.audio[url]
	end
	if not (writefile and getcustomasset and request) then return nil end

	local fileName = "ripper_v2_" .. hashString(url) .. ".mp3"
	local success, exists = pcall(function() return isfile and isfile(fileName) end)

	if success and exists then
		local ok, assetId = pcall(getcustomasset, fileName)
		if ok and assetId then
			G.RipperAssetCache.audio[url] = assetId
			return assetId
		end
	end

	local okReq, response = pcall(request, {Url = url, Method = "GET"})
	if not okReq or not response or response.StatusCode ~= 200 or not response.Body or 100 >= #response.Body then
		return nil
	end

	pcall(writefile, fileName, response.Body)
	local ok, assetId = pcall(getcustomasset, fileName)
	if ok and assetId then
		G.RipperAssetCache.audio[url] = assetId
		return assetId
	end
	return nil
end

local function CreateFallbackRipper()
	local model = Instance.new("Model")
	model.Name = "Death"
	local part = Instance.new("Part")
	part.Name = "Ripe"
	part.Size = Vector3.new(6, 6, 6)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.Parent = model

	local att = Instance.new("Attachment", part)
	att.Name = "ripe"

	local pe = Instance.new("ParticleEmitter", att)
	pe.Texture = "rbxassetid://11971789697"
	pe.Rate = 35
	pe.Lifetime = NumberRange.new(0.4, 0.8)
	pe.Speed = NumberRange.new(2, 6)
	pe.Size = NumberSequence.new(4.5)
	pe.LightEmission = 0.8
	pe.LockedToPart = true

	local light = Instance.new("PointLight", part)
	light.Color = Color3.fromRGB(255, 0, 0)
	light.Range = 25
	light.Brightness = 3

	local sp = Instance.new("Sound", part)
	sp.Name = "Spawn"
	sp.SoundId = "rbxassetid://9125713501"
	sp.Volume = 6

	local amb = Instance.new("Sound", part)
	amb.Name = "Ambush"
	amb.SoundId = "rbxassetid://6963538865"
	amb.Looped = true
	amb.Volume = 10

	return model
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

local function SPAWNHORROR()
	if G.RipperRunning then return end
	G.RipperRunning = true

	local breakMove = false
	local killed = false
	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local currentRooms = Workspace:WaitForChild("CurrentRooms")
	local player = Players.LocalPlayer

	if isBossActive(latestRoom) then
		G.RipperRunning = false
		return
	end

	local ambruhspeed = 120
	local ambruhheight = Vector3.new(0, 8, 0)

	local camShake, cameraShaker
	local okShake, mod = pcall(function() return require(ReplicatedStorage:WaitForChild("CameraShaker")) end)
	if okShake and mod then
		cameraShaker = mod
		local camera = Workspace.CurrentCamera
		camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
			if camera then camera.CFrame = camera.CFrame * cf end
		end)
		camShake:Start()
		camShake:Shake(cameraShaker.Presets.Earthquake)
	end

	local function cleanupAll()
		if camShake then
			pcall(function() camShake:Stop() end)
		end
		G.RipperRunning = false
	end

	local domain = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
	local rawURL = "https://" .. domain .. "/Francisco1692qzd/Doors-Hotel-Hardcore/main/ripperfix1.rbxm"
	local gameCrashURL = "https://" .. domain .. "/DripCapybara/Doors-Modes/main/HardcoreMode/game%20crash%20sound.mp3"

	local entity = (G.LoadGithubModel and G.LoadGithubModel(rawURL)) or CreateFallbackRipper()
	if not entity then
		cleanupAll()
		return
	end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
			obj.CastShadow = false
		end
	end
	entity.Parent = Workspace
	Debris:AddItem(entity, 45)

	local tweenLights = TweenInfo.new(1)
	local color = {Color = Color3.fromRGB(255, 0, 0)}
	for _, roomIdx in ipairs({latestRoom.Value, latestRoom.Value - 1}) do
		local r = currentRooms:FindFirstChild(tostring(roomIdx))
		if r then
			for _, v in ipairs(r:GetDescendants()) do
				if v:IsA("Light") then
					TweenService:Create(v, tweenLights, color):Play()
					if v.Parent and v.Parent.Name == "LightFixture" and v.Parent:IsA("BasePart") then
						TweenService:Create(v.Parent, tweenLights, color):Play()
					end
				end
			end
		end
	end

	local entityPart = entity:FindFirstChild("Ripe") or entity:FindFirstChildWhichIsA("BasePart")
	if not entityPart then
		entity:Destroy()
		cleanupAll()
		return
	end

	local origSpawn = entityPart:FindFirstChild("Spawn")
	if origSpawn and origSpawn:IsA("Sound") then
		local spawnSound = origSpawn:Clone()
		origSpawn:Destroy()
		spawnSound.Parent = Workspace
		spawnSound.TimePosition = 0
		spawnSound.Looped = false
		spawnSound:Play()
		Debris:AddItem(spawnSound, 10)
	end

	local slam = Instance.new("Sound")
	slam.Volume = 10
	slam.SoundId = "rbxassetid://1837829565"
	slam.Parent = entityPart

	local minRoom = math.max(1, latestRoom.Value - 7)
	local waypoints, roomNumbers = {}, {}
	for _, r in ipairs(currentRooms:GetChildren()) do
		local num = tonumber(r.Name)
		if num and not (minRoom > num) and not (num > latestRoom.Value) then
			table.insert(roomNumbers, num)
		end
	end
	table.sort(roomNumbers)

	for _, num in ipairs(roomNumbers) do
		local room = currentRooms:FindFirstChild(tostring(num))
		if room then
			local nodes = room:FindFirstChild("Nodes")
			local nodeChildren = nodes and nodes:GetChildren() or {}
			if #nodeChildren > 0 then
				for v_idx = 1, #nodeChildren do
					local node = nodes:FindFirstChild(tostring(v_idx))
					if node then
						table.insert(waypoints, {cf = node.CFrame + ambruhheight, room = room})
					end
				end
			else
				local entrance = room:FindFirstChild("RoomEntrance")
				local exit = room:FindFirstChild("RoomExit")
				if entrance then table.insert(waypoints, {cf = entrance.CFrame + ambruhheight, room = room}) end
				if exit then table.insert(waypoints, {cf = exit.CFrame + ambruhheight, room = room}) end
				if not entrance and not exit then
					table.insert(waypoints, {cf = room:GetBoundingBox() + ambruhheight, room = room})
				end
			end
		end
	end

	if #waypoints > 0 then
		if entity:IsA("Model") then entity:PivotTo(waypoints[1].cf) else entityPart.CFrame = waypoints[1].cf end
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {entity}
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local function canSeeTarget(target, size)
		if killed then return false end
		local hrp = target:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		local origin = entityPart.Position
		local diff = hrp.Position - origin
		if diff.Magnitude > size then return false end

		local result = Workspace:Raycast(origin, diff.Unit * size, rayParams)
		if result and result.Instance and result.Instance:IsDescendantOf(target) then
			killed = true
			return true
		end
		return false
	end

	local shakenRecently = false
	task.spawn(function()
		while entityPart and entityPart.Parent and entity and entity.Parent and not breakMove do
			task.wait(0.15)
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if char and hrp and hum and hum.Health > 0 then
				if canSeeTarget(char, 50) and not char:GetAttribute("Hiding") then
					breakMove = true
					local playerGui = player:WaitForChild("PlayerGui")
					local oldNoise = playerGui:FindFirstChild("Noise")
					if oldNoise then oldNoise:Destroy() end

					local gui = Instance.new("ScreenGui")
					gui.Name = "Noise"
					gui.IgnoreGuiInset = true
					gui.ResetOnSpawn = false
					gui.Parent = playerGui

					local img = Instance.new("ImageLabel")
					img.Size = UDim2.new(1, 0, 1, 0)
					img.BackgroundTransparency = 1
					img.Image = "rbxassetid://236542974"
					img.ImageTransparency = 1
					img.Parent = gui

					task.spawn(function()
						local clone = entityPart:Clone()
						clone.Parent = Workspace
						clone.CFrame = entityPart.CFrame
						Debris:AddItem(clone, 5)
						for _, x in ipairs(clone:GetDescendants()) do
							if x:IsA("ParticleEmitter") then
								task.spawn(function()
									x.Rate = 450
									task.wait(0.25)
									if x and x.Parent then x.TimeScale = 0.0 end
								end)
							elseif x:IsA("Sound") then
								x.Volume = 0
							end
						end
						entity:Destroy()

						local crash = Instance.new("Sound")
						local crashId = G.LoadGithubAudio(gameCrashURL)
						if crashId then crash.SoundId = crashId end
						crash.Volume = 4
						crash.Parent = Workspace
						crash:Play()
						Debris:AddItem(crash, 6)

						local static = Instance.new("Sound")
						static.SoundId = "rbxassetid://372770465"
						static.Volume = 10
						static.Pitch = 0.7
						static.Parent = Workspace
						Debris:AddItem(static, 5)

						local anchor = Instance.new("Part")
						anchor.Name = "ripperAnchor"
						anchor.Anchored = true
						anchor.CanCollide = false
						anchor.Transparency = 1
						anchor.CFrame = Workspace.CurrentCamera.CFrame
						anchor.Parent = Workspace
						Debris:AddItem(anchor, 5)

						hrp.Anchored = true
						Workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
						local viewLoop = true
						local staticIds = {8482795900, 236542974, 184251462, 236777652}
						task.spawn(function()
							while viewLoop and anchor and anchor.Parent do
								Workspace.CurrentCamera.CFrame = anchor.CFrame
								img.Image = "rbxassetid://" .. staticIds[math.random(1, 4)]
								task.wait(0.05)
							end
						end)

						TweenService:Create(anchor, TweenInfo.new(0.3), {CFrame = CFrame.lookAt(anchor.Position, clone.Position)}):Play()
						task.wait(1)
						TweenService:Create(img, TweenInfo.new(2), {ImageTransparency = 0}):Play()
						static:Play()
						task.wait(2)
						viewLoop = false
						TweenService:Create(img, TweenInfo.new(1), {ImageTransparency = 1}):Play()
						if hrp and hrp.Parent then hrp.Anchored = false end
						Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom

						local stats = ReplicatedStorage:FindFirstChild("GameStats")
						local pStats = stats and stats:FindFirstChild("Player_" .. char.Name)
						if pStats and pStats:FindFirstChild("Total") then
							pStats.Total.DeathCause.Value = "Ripper"
						end
						if hum and hum.Parent then hum:TakeDamage(100) end
						local hints = {
							"You died to who you call Ripper...",
							"He screams so making you know his presence is here...",
							"Hide when this happens!"
						}
						local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
						if rem and rem:FindFirstChild("DeathHint") then
							pcall(firesignal, rem.DeathHint.OnClientEvent, hints, "Blue")
						end
						task.wait(1.1)
						if gui and gui.Parent then gui:Destroy() end
						cleanupAll()
					end)
					break
				end

				if 60 >= (entityPart.Position - hrp.Position).Magnitude and camShake and not shakenRecently then
					shakenRecently = true
					camShake:ShakeOnce(15, 25, 0, 2)
					task.delay(1.8, function() shakenRecently = false end)
				end
			end
		end
	end)

	local ambushSound = entityPart:FindFirstChild("Ambush")
	if ambushSound and ambushSound:IsA("Sound") then
		ambushSound.SoundId = "rbxassetid://6963538865"
		ambushSound.PlaybackSpeed = 0.37
		ambushSound:Stop()
		ambushSound.Volume = 10
	end

	task.wait(8)

	if ambushSound and ambushSound:IsA("Sound") and not breakMove then
		ambushSound:Play()
		TweenService:Create(ambushSound, TweenInfo.new(6), {Volume = 0.8}):Play()
	end

	for idx = 2, #waypoints do
		if breakMove or not entity or not entity.Parent then break end
		local wp = waypoints[idx]
		local startPos = entity:GetPivot().Position
		local targetPos = wp.cf.Position
		local duration = math.max((targetPos - startPos).Magnitude / ambruhspeed, 0.02)
		local elapsed = 0

		while duration > elapsed and not breakMove and entity and entity.Parent do
			elapsed += RunService.Heartbeat:Wait()
			local alpha = math.clamp(elapsed / duration, 0, 1)
			local currentPos = startPos:Lerp(targetPos, alpha)
			local lookCF = CFrame.lookAt(currentPos, targetPos + Vector3.new(0, 0.001, 0))
			local finalCF = CFrame.new(currentPos) * lookCF.Rotation
			if entity:IsA("Model") then entity:PivotTo(finalCF) else entityPart.CFrame = finalCF end
		end

		if wp.room and wp.room:FindFirstChild("Door") then
			pcall(function() wp.room.Door.ClientOpen:FireServer() end)
		end
	end

	if not breakMove and entity and entity.Parent then
		if camShake and cameraShaker then camShake:Shake(cameraShaker.Presets.Explosion) end
		local lastR = currentRooms:FindFirstChild(tostring(latestRoom.Value))
		if lastR and lastR:FindFirstChild("Door") then
			pcall(function() lastR.Door.ClientOpen:FireServer() end)
		end
		slam:Play()
		task.wait(1)
		entityPart.Anchored = false
		entityPart.CanCollide = false

		if G.GrantHardcoreAchievement then
			pcall(G.GrantHardcoreAchievement, "Ripper")
		end

		Debris:AddItem(entity, 4)
	end

	cleanupAll()
end

task.spawn(function() pcall(SPAWNHORROR) end)
