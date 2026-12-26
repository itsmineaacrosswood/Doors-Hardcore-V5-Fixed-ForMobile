-- Silence Fixed (V5)
local G = getgenv()
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local MODEL_URL = "https://" .. ghHost .. "/Francisco1692qzd/Doors-Hotel-Hardcore/main/silence.rbxm"

G.SilenceAssetCache = G.SilenceAssetCache or {assetId = nil}

local function loadSilenceModel()
	if not (writefile and getcustomasset and request) then return nil end
	local assetId = G.SilenceAssetCache.assetId
	if not assetId then
		local fileName = "silence_mob_v5.rbxm"
		if not (isfile and isfile(fileName)) then
			local ok, res = pcall(request, {Url = MODEL_URL, Method = "GET"})
			if not ok or not res or res.StatusCode ~= 200 or not res.Body or 500 >= #res.Body then return nil end
			pcall(writefile, fileName, res.Body)
		end
		local okA, id = pcall(getcustomasset, fileName)
		if okA and id then
			assetId = id
			G.SilenceAssetCache.assetId = id
		end
	end
	if not assetId then return nil end
	local okObj, obj = pcall(function() return game:GetObjects(assetId)[1] end)
	return okObj and obj or nil
end

local function Silence()
	if G.SilenceRunning then return end
	G.SilenceRunning = true

	local flySpeed = 28
	local heightOffset = Vector3.new(0, 3.5, 0)
	local gameData = ReplicatedStorage:WaitForChild("GameData")
	local latestRoom = gameData:WaitForChild("LatestRoom")
	local currentRooms = Workspace:WaitForChild("CurrentRooms")
	local player = Players.LocalPlayer

	if latestRoom.Value == 50 or latestRoom.Value == 100 then
		G.SilenceRunning = false
		return
	end

	local entity = loadSilenceModel()
	if not entity then
		G.SilenceRunning = false
		return
	end

	for _, obj in ipairs(entity:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
			obj.CastShadow = false
		elseif obj:IsA("ParticleEmitter") then
			if obj.Rate > 12 then obj.Rate = 12 end
		elseif obj:IsA("Light") then
			obj.Shadows = false
		end
	end

	entity.Parent = Workspace
	Debris:AddItem(entity, 90)

	local entityPart = entity.PrimaryPart or entity:FindFirstChildWhichIsA("BasePart")
	if not entityPart then
		entity:Destroy()
		G.SilenceRunning = false
		return
	end

	local camShake = G.SharedCamShake
	if camShake then
		pcall(function() camShake:Start() end)
		camShake:ShakeOnce(5, 4, 0.2, 2.5)
	end

	local minRoom = math.max(1, latestRoom.Value - 6)
	local waypoints = {}
	for num = minRoom, latestRoom.Value + 1 do
		local room = currentRooms:FindFirstChild(tostring(num))
		if room then
			local nodes = room:FindFirstChild("Nodes")
			local count = nodes and #nodes:GetChildren() or 0
			if count > 0 then
				for v = 1, count do
					local n = nodes:FindFirstChild(tostring(v))
					if n then table.insert(waypoints, {cf = n.CFrame + heightOffset, room = room}) end
				end
			else
				local ent = room:FindFirstChild("RoomEntrance")
				local ext = room:FindFirstChild("RoomExit")
				if ent then table.insert(waypoints, {cf = ent.CFrame + heightOffset, room = room}) end
				if ext then table.insert(waypoints, {cf = ext.CFrame + heightOffset, room = room}) end
			end
		end
	end

	if #waypoints > 0 then
		if entity:IsA("Model") then entity:PivotTo(waypoints[1].cf) else entityPart.CFrame = waypoints[1].cf end
	end

	local killed, active = false, true
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	task.wait(1)
	task.spawn(function()
		while active and entity.Parent and entityPart.Parent and not killed do
			task.wait(0.25)
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if char and hum and hrp and hum.Health > 0 and not char:GetAttribute("Hiding") then
				local diff = hrp.Position - entityPart.Position
				if 48 >= diff.Magnitude then
					rayParams.FilterDescendantsInstances = {entity, char}
					local hit = Workspace:Raycast(entityPart.Position, diff, rayParams)
					if not hit then
						killed = true
						hum:TakeDamage(100)
						pcall(function()
							ReplicatedStorage.GameStats["Player_" .. char.Name].Total.DeathCause.Value = "Silence"
							local rem = ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")
							if rem and rem:FindFirstChild("DeathHint") then
								firesignal(rem.DeathHint.OnClientEvent, {
									"You died to who you call Silence...",
									"Its heard when you're quiet!",
									"Hiding in a far away spot should be safer."
								}, "Blue")
							end
						end)
						break
					end
				end
			end
		end
	end)

	local shattered = {}
	local moduleEvents = nil
	pcall(function()
		local init = player.PlayerGui.MainUI.Initiator.Main_Game
		if init:FindFirstChild("RemoteListener") and init.RemoteListener:FindFirstChild("Modules") then
			moduleEvents = require(init.RemoteListener.Modules)
		end
	end)

	for idx = 2, #waypoints do
		if not entity.Parent or killed then break end
		local wp = waypoints[idx]
		if wp.room and not shattered[wp.room] then
			shattered[wp.room] = true
			if moduleEvents and moduleEvents.shatter then
				pcall(function() moduleEvents.shatter(wp.room) end)
			end
		end

		local startPos = entity:GetPivot().Position
		local targetPos = wp.cf.Position
		local duration = math.max((targetPos - startPos).Magnitude / flySpeed, 0.05)
		local elapsed = 0

		while duration > elapsed and entity.Parent and not killed do
			elapsed += RunService.Heartbeat:Wait()
			local alpha = math.clamp(elapsed / duration, 0, 1)
			local cur = startPos:Lerp(targetPos, alpha)
			local cf = CFrame.new(cur) * CFrame.lookAt(cur, targetPos + Vector3.new(0, 0.001, 0)).Rotation
			if entity:IsA("Model") then entity:PivotTo(cf) else entityPart.CFrame = cf end
		end
	end

	active = false
	if not killed and G.GrantHardcoreAchievement then
		pcall(G.GrantHardcoreAchievement, "Silence")
	end

	if entity and entity.Parent then entity:Destroy() end
	G.SilenceRunning = false
end

task.spawn(function() pcall(Silence) end)
