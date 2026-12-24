-- Frostbite Fixed (V5)
local G = getgenv()
local Workspace = game:GetService("Workspace")
local rep = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local hints = {
	"You seem to have freeze'd out...",
	"Maybe something that can keep you warm?"
}

local HEIGHT_OFFSET = 11.5

G.FrostbiteAssetCache = G.FrostbiteAssetCache or {
	modelTemplate = nil
}

G.LoadGithubModel = function(url)
	if G.FrostbiteAssetCache.modelTemplate and G.FrostbiteAssetCache.modelTemplate.Parent ~= nil then
		local okClone, cloned = pcall(function() return G.FrostbiteAssetCache.modelTemplate:Clone() end)
		if okClone and cloned then return cloned end
	end
	if not (writefile and getcustomasset and request) then return nil end

	local hash = 0
	for i = 1, #url do
		hash = (hash * 31 + string.byte(url, i)) % 2^32
	end
	local fileName = "frost_" .. tostring(hash) .. ".rbxm"
	local success, exists = pcall(function()
		return isfile and isfile(fileName)
	end)

	if not (success and exists) then
		local okReq, response = pcall(request, {Url = url, Method = "GET"})
		if not okReq or not response or response.StatusCode ~= 200 or not response.Body then
			return nil
		end
		pcall(writefile, fileName, response.Body)
	end

	local okAsset, assetId = pcall(getcustomasset, fileName)
	if not okAsset or not assetId then return nil end

	local loadSuccess, result = pcall(function()
		return game:GetObjects(assetId)[1]
	end)

	if loadSuccess and result then
		G.FrostbiteAssetCache.modelTemplate = result:Clone()
		return result
	end
	return nil
end

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local frostURL = "https://" .. ghHost .. "/Francisco1692qzd/Doors-Hotel-Hardcore/main/newFrostbite.rbxm"

task.spawn(function()
	if G.FrostbiteRunning then return end
	G.FrostbiteRunning = true

	local gameData = rep:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	if latestRoom.Value == 50 or latestRoom.Value == 100 then
		G.FrostbiteRunning = false
		return
	end

	local room = Workspace.CurrentRooms:FindFirstChild(tostring(latestRoom.Value))
	if not room then
		G.FrostbiteRunning = false
		return
	end

	local oldCC = Lighting:FindFirstChild("FrostbiteColorCorrection")
	if oldCC then oldCC:Destroy() end

	local camera = Workspace.CurrentCamera
	local camShake = nil
	local shakeOk, cameraShaker = pcall(function()
		return require(rep:WaitForChild("CameraShaker"))
	end)

	if shakeOk and cameraShaker then
		camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
			if camera then camera.CFrame = camera.CFrame * cf end
		end)
		camShake:Start()
	end

	local function cleanupAll(ccEffect)
		if camShake then
			pcall(function() camShake:Stop() end)
		end
		if ccEffect and ccEffect.Parent then
			ccEffect:Destroy()
		end
		G.FrostbiteRunning = false
	end

	local player = Players.LocalPlayer
	local entity = G.LoadGithubModel and G.LoadGithubModel(frostURL)
	if not entity then
		cleanupAll(nil)
		return
	end

	local staticSound = nil
	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Transparency = 1
			obj.Anchored = true
			obj.CanCollide = false
			obj.CastShadow = false
		elseif obj:IsA("ParticleEmitter") then
			if obj.Rate > 50 then obj.Rate = 50 end
		elseif obj:IsA("Sound") then
			if obj.Name == "Static Effect" then
				staticSound = obj
			else
				obj:Stop()
				obj.Volume = 0
			end
		end
	end

	entity.Parent = Workspace
	Debris:AddItem(entity, 90)

	local part = entity:FindFirstChild("Part") or entity:FindFirstChildWhichIsA("BasePart")
	if not part then
		entity:Destroy()
		cleanupAll(nil)
		return
	end

	part.Transparency = 1

	local spawnCFrame
	local nodes = room:FindFirstChild("Nodes")
	local childrenNodes = nodes and nodes:GetChildren() or {}

	if #childrenNodes > 0 then
		local randomNode = childrenNodes[math.random(1, #childrenNodes)]
		spawnCFrame = randomNode.CFrame * CFrame.new(math.random(-4, 4), HEIGHT_OFFSET, math.random(-4, 4))
	else
		local roomCF, roomSize = room:GetBoundingBox()
		local floorY = room:FindFirstChild("RoomStart") and room.RoomStart.Position.Y or (roomCF.Position.Y - roomSize.Y / 2)
		spawnCFrame = CFrame.new(roomCF.Position.X, floorY + HEIGHT_OFFSET, roomCF.Position.Z)
	end

	if entity:IsA("Model") then
		entity:PivotTo(spawnCFrame)
	else
		part.CFrame = spawnCFrame
	end

	if staticSound then
		staticSound.Looped = true
		staticSound.Volume = 1.5
		staticSound:Play()
	end

	local shaking = true
	local active = false
	local turn1 = true
	local killedByFrost = false

	task.spawn(function()
		while entity and entity.Parent and turn1 do
			task.wait(0.5)
			if shaking and camShake then
				camShake:ShakeOnce(14, 15, 0, 4)
			end
		end
	end)

	task.wait(5.33)
	shaking = false
	turn1 = false

	if staticSound and staticSound.Parent then
		TweenService:Create(staticSound, TweenInfo.new(1.2), {Volume = 0}):Play()
		task.delay(1.25, function()
			if staticSound and staticSound.Parent then
				staticSound:Stop()
				staticSound:Destroy()
			end
		end)
	end

	task.wait(2.8)
	if not entity or not entity.Parent then
		cleanupAll(nil)
		return
	end
	active = true

	local frostCC = Instance.new("ColorCorrectionEffect")
	frostCC.Name = "FrostbiteColorCorrection"
	frostCC.TintColor = Color3.fromRGB(255, 255, 255)
	frostCC.Saturation = 0
	frostCC.Contrast = 0
	frostCC.Brightness = 0
	frostCC.Parent = Lighting

	TweenService:Create(frostCC, TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		TintColor = Color3.fromRGB(0, 65, 255),
		Saturation = 0.15,
		Contrast = 0.45,
		Brightness = -0.08
	}):Play()

	local frostGlow = Instance.new("PointLight")
	frostGlow.Color = Color3.fromRGB(0, 85, 255)
	frostGlow.Brightness = 0
	frostGlow.Range = 55
	frostGlow.Shadows = false
	frostGlow.Parent = part

	TweenService:Create(frostGlow, TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		Brightness = 4.5
	}):Play()

	task.spawn(function()
		while entity and entity.Parent and active and not killedByFrost do
			task.wait(0.5)
			if not shaking and active and camShake then
				camShake:ShakeOnce(15, 15, 0, 3)
			end
		end
	end)

	local attachment = entity:FindFirstChild("Attachment", true)
	if attachment then
		local heylois = attachment:FindFirstChild("Heylois")
		local face = attachment:FindFirstChild("face")
		if heylois then heylois.Enabled = true end
		if face then face.Enabled = true end
	end

	task.delay(1.3, function()
		task.spawn(function()
			while active and entity and entity.Parent and not killedByFrost do
				local char = player.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if char and hum and hum.Health > 0 then
					local hasHeat = false
					local tool = char:FindFirstChild("Lighter") or char:FindFirstChild("Candle")

					if tool then
						for _, obj in ipairs(tool:GetDescendants()) do
							if obj:IsA("PointLight") and obj.Enabled then
								hasHeat = true
								break
							end
						end
					end

					if not hasHeat then
						hum:TakeDamage(5)
						if not (hum.Health > 0) then
							killedByFrost = true
							pcall(function()
								rep.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Frostbite"
								if rep:FindFirstChild("RemotesFolder") then
									firesignal(rep.RemotesFolder.DeathHint.OnClientEvent, hints, "Blue")
								elseif rep:FindFirstChild("Bricks") then
									firesignal(rep.Bricks.DeathHint.OnClientEvent, hints)
								end
							end)
							break
						end
					end
				end
				task.wait(1)
			end
		end)
	end)

	latestRoom.Changed:Wait()

	shaking = true
	active = false

	if attachment then
		local heylois = attachment:FindFirstChild("Heylois")
		local face = attachment:FindFirstChild("face")
		if heylois then heylois.Enabled = false end
		if face then face.Enabled = false end
	end

	TweenService:Create(frostGlow, TweenInfo.new(2.0), {
		Brightness = 0
	}):Play()

	task.spawn(function()
		local steps = 6
		for i = 1, steps do
			if camShake then
				local mag = 20 * (1 - ((i - 1) / steps))
				camShake:ShakeOnce(mag, 30, 0, 1.5)
			end
			task.wait(0.5)
		end
		if camShake then
			pcall(function() camShake:Stop() end)
		end
	end)

	task.delay(6, function()
		if frostCC and frostCC.Parent then
			TweenService:Create(frostCC, TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				TintColor = Color3.fromRGB(255, 255, 255),
				Saturation = 0,
				Contrast = 0,
				Brightness = 0
			}):Play()
			Debris:AddItem(frostCC, 2.6)
		end
	end)

	task.wait(2.6)
	if entity and entity.Parent then entity:Destroy() end
	G.FrostbiteRunning = false
end)
