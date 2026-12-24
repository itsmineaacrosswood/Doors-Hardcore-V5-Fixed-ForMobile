-- Lights
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentRooms = Workspace:WaitForChild("CurrentRooms")

if G.LightsCleanup then
	pcall(G.LightsCleanup)
end

local GLOW_COLOR = Color3.fromRGB(255, 215, 165)
local BEAM_COLOR = Color3.fromRGB(215, 170, 115)

local roomConnections = {}
local roomShafts = {}
local roomPropConns = {}
local activeRoomKeys = {}
local scriptAlive = true
local childAddedConn = nil

local function isChandelierOrCeiling(inst)
	local curr = inst
	while curr and curr ~= Workspace do
		local n = curr.Name:lower()
		if n:find("chandelier") or n:find("grand") or n:find("lobby") or n:find("ceiling") or n:find("hanging") or n:find("pendant") or n:find("luster") or n:find("fan") then
			return true
		end
		curr = curr.Parent
	end
	return false
end

local function isWallSconceOrStand(model)
	if not model:IsA("Model") then return false end
	local name = model.Name:lower()
	if name == "light_fixtures" or name == "assets" then return false end
	if isChandelierOrCeiling(model) then return false end

	local isMatch = name:find("sconce") or name:find("wall") or name:find("lightstand") or name:find("light") or name:find("lamp") or name:find("fixture")
	if not isMatch then return false end

	local ok, cf, size = pcall(function()
		return model:GetBoundingBox()
	end)
	if not ok or not cf or not size then return false end
	if size.X > 4.2 or size.Z > 4.2 or size.Y > 5.0 then
		return false
	end

	local room = model:FindFirstAncestorOfClass("Model")
	while room and room.Parent ~= CurrentRooms do
		room = room.Parent
	end
	if room then
		local floor = room:FindFirstChild("RoomStart") or room:FindFirstChild("RoomEntrance")
		if floor and (cf.Position.Y - floor.Position.Y) > 7.5 then
			return false
		end
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Include
		rayParams.FilterDescendantsInstances = {room}
		local upHit = Workspace:Raycast(cf.Position + Vector3.new(0, 1, 0), Vector3.new(0, 4.5, 0), rayParams)
		if upHit and upHit.Instance and not upHit.Instance:IsDescendantOf(model) then
			local hitName = upHit.Instance.Name:lower()
			if hitName:find("ceiling") or hitName:find("roof") or hitName:find("chain") or hitName:find("rod") then
				return false
			end
		end
	end

	return true
end

local function isColorBroken(col)
	return 0.15 > col.R and 0.15 > col.G and 0.15 > col.B
end

local function isFixtureWorking(fixture, targetNeon)
	if not fixture or not fixture.Parent or not targetNeon or not targetNeon.Parent then
		return false
	end
	if targetNeon.Transparency >= 0.5 then
		return false
	end
	if isColorBroken(targetNeon.Color) then
		return false
	end
	return true
end

local function trackShaftObj(roomKey, obj)
	if not roomKey then return end
	if not roomShafts[roomKey] then
		roomShafts[roomKey] = {}
	end
	table.insert(roomShafts[roomKey], obj)
end

local function trackPropConn(roomKey, conn)
	if not roomKey then return end
	if not roomPropConns[roomKey] then
		roomPropConns[roomKey] = {}
	end
	table.insert(roomPropConns[roomKey], conn)
end

local function buildExactHardcoreLight(neonPart, fixture, roomKey)
	local attTop = Instance.new("Attachment")
	attTop.Name = "atachm"
	attTop.Parent = neonPart
	attTop.WorldPosition = neonPart.Position + Vector3.new(0, 1.4, 0)
	trackShaftObj(roomKey, attTop)

	local attBottom = Instance.new("Attachment")
	attBottom.Name = "King attachment the second"
	attBottom.Parent = neonPart
	attBottom.WorldPosition = neonPart.Position + Vector3.new(0, -9.5, 0)
	trackShaftObj(roomKey, attBottom)

	local mainBeam = Instance.new("Beam")
	mainBeam.Name = "HardcoreMainBeam"
	mainBeam.Attachment0 = attBottom
	mainBeam.Attachment1 = attTop
	mainBeam.Texture = "rbxassetid://867619398"
	mainBeam.TextureMode = Enum.TextureMode.Stretch
	mainBeam.TextureSpeed = 0
	mainBeam.Color = ColorSequence.new(BEAM_COLOR)
	mainBeam.LightEmission = 0.85
	mainBeam.LightInfluence = 0.12
	mainBeam.FaceCamera = true
	mainBeam.Segments = 2
	mainBeam.Width0 = 5.4
	mainBeam.Width1 = 2.7
	mainBeam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.86),
		NumberSequenceKeypoint.new(0.62, 0.62),
		NumberSequenceKeypoint.new(0.82, 0.48),
		NumberSequenceKeypoint.new(1, 0.68)
	})
	mainBeam.Parent = neonPart
	trackShaftObj(roomKey, mainBeam)

	local haloAtt = Instance.new("Attachment")
	haloAtt.Name = "Bright sh idfk"
	haloAtt.Parent = neonPart
	haloAtt.WorldPosition = neonPart.Position + Vector3.new(0, 0.08, 0)
	trackShaftObj(roomKey, haloAtt)

	local haloParticle = Instance.new("ParticleEmitter")
	haloParticle.Texture = "rbxassetid://134531489"
	haloParticle.Color = ColorSequence.new(BEAM_COLOR)
	haloParticle.LightEmission = 0.55
	haloParticle.Rate = 2
	haloParticle.Speed = NumberRange.new(0, 0)
	haloParticle.Lifetime = NumberRange.new(0.5, 0.5)
	haloParticle.LockedToPart = true
	haloParticle.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.15),
		NumberSequenceKeypoint.new(0.5, 1.40),
		NumberSequenceKeypoint.new(1, 1.15)
	})
	haloParticle.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.82),
		NumberSequenceKeypoint.new(0.5, 0.88),
		NumberSequenceKeypoint.new(1, 1)
	})
	haloParticle.Parent = haloAtt
	trackShaftObj(roomKey, haloParticle)

	local dustBox = Instance.new("Part")
	dustBox.Name = "HardcoreDustZone"
	dustBox.Size = Vector3.new(3.8, 7.5, 3.8)
	dustBox.Position = neonPart.Position + Vector3.new(0, -4.2, 0)
	dustBox.Anchored = true
	dustBox.CanCollide = false
	dustBox.CanTouch = false
	dustBox.CanQuery = false
	dustBox.CastShadow = false
	dustBox.Transparency = 1
	dustBox.Parent = neonPart
	trackShaftObj(roomKey, dustBox)

	local dustParticle = Instance.new("ParticleEmitter")
	dustParticle.Name = "HardcoreDustParticles"
	dustParticle.Texture = "rbxassetid://1084962479"
	dustParticle.Color = ColorSequence.new(Color3.fromRGB(255, 225, 175))
	dustParticle.LightEmission = 0.85
	dustParticle.LightInfluence = 0.15
	dustParticle.Rate = 2
	dustParticle.Lifetime = NumberRange.new(2.5, 4.2)
	dustParticle.Speed = NumberRange.new(0.08, 0.28)
	dustParticle.SpreadAngle = Vector2.new(180, 180)
	dustParticle.Drag = 1.2
	dustParticle.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.018, 0.01),
		NumberSequenceKeypoint.new(0.5, 0.036, 0.02),
		NumberSequenceKeypoint.new(1, 0.015, 0.008)
	})
	dustParticle.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.35),
		NumberSequenceKeypoint.new(0.75, 0.4),
		NumberSequenceKeypoint.new(1, 1)
	})
	dustParticle.Parent = dustBox
	trackShaftObj(roomKey, dustParticle)

	local function setShaftVisible(state)
		if mainBeam and mainBeam.Parent then mainBeam.Enabled = state end
		if haloParticle and haloParticle.Parent then haloParticle.Enabled = state end
		if dustParticle and dustParticle.Parent then dustParticle.Enabled = state end
	end

	local function refreshState()
		if not neonPart or not neonPart.Parent or not fixture or not fixture.Parent then
			setShaftVisible(false)
			return
		end
		local alive = not (neonPart.Transparency >= 0.5) and (neonPart.Material == Enum.Material.Neon)
		setShaftVisible(alive)
	end

	local lastAppliedColor = nil
	local function syncBeamColorsOnly(newCol)
		if isColorBroken(newCol) then
			setShaftVisible(false)
			return
		end
		if lastAppliedColor == newCol then return end
		lastAppliedColor = newCol

		if mainBeam and mainBeam.Parent then mainBeam.Color = ColorSequence.new(newCol) end
		if haloParticle and haloParticle.Parent then haloParticle.Color = ColorSequence.new(newCol) end
		if dustParticle and dustParticle.Parent then dustParticle.Color = ColorSequence.new(newCol) end
	end

	trackPropConn(roomKey, neonPart:GetPropertyChangedSignal("Material"):Connect(refreshState))
	trackPropConn(roomKey, neonPart:GetPropertyChangedSignal("Transparency"):Connect(refreshState))

	for _, obj in ipairs(fixture:GetDescendants()) do
		if obj:IsA("Light") then
			trackPropConn(roomKey, obj:GetPropertyChangedSignal("Color"):Connect(function()
				syncBeamColorsOnly(obj.Color)
			end))
			trackPropConn(roomKey, obj:GetPropertyChangedSignal("Enabled"):Connect(refreshState))
		end
	end
end

local function applyHardcoreFixture(fixture, roomKey)
	if not scriptAlive or not activeRoomKeys[roomKey] then return end
	if not fixture or not fixture.Parent then return end
	if fixture.Name:lower() == "light_fixtures" then return end
	if isChandelierOrCeiling(fixture) then return end
	if fixture:GetAttribute("CustomWallGlow") then return end

	local room = fixture:FindFirstAncestorOfClass("Model")
	while room and room.Parent ~= CurrentRooms do
		room = room.Parent
	end
	if room and (room.Name == "50" or room.Name == "100" or room:GetAttribute("DarkRoom") or room:GetAttribute("IsDark")) then
		return
	end

	local targetNeon = fixture:FindFirstChild("Neon", true)
	if not (targetNeon and targetNeon:IsA("BasePart")) then
		for _, obj in ipairs(fixture:GetDescendants()) do
			if obj:IsA("BasePart") then
				local pName = obj.Name:lower()
				if obj.Material == Enum.Material.Neon or pName:find("bulb") or pName:find("glass") then
					targetNeon = obj
					break
				end
			end
		end
	end

	if not targetNeon then return end
	if not isFixtureWorking(fixture, targetNeon) then return end

	fixture:SetAttribute("CustomWallGlow", true)

	targetNeon.Material = Enum.Material.Neon
	targetNeon.Color = GLOW_COLOR
	targetNeon.CastShadow = false

	for _, obj in ipairs(fixture:GetDescendants()) do
		if obj:IsA("Beam") or obj:IsA("ParticleEmitter") then
			obj.Enabled = false
		end
	end

	buildExactHardcoreLight(targetNeon, fixture, roomKey)
end

local function unloadRoom(roomKey)
	activeRoomKeys[roomKey] = nil
	if roomShafts[roomKey] then
		for _, obj in ipairs(roomShafts[roomKey]) do
			if obj and obj.Parent then obj:Destroy() end
		end
		roomShafts[roomKey] = nil
	end
	if roomPropConns[roomKey] then
		for _, c in ipairs(roomPropConns[roomKey]) do
			if c then c:Disconnect() end
		end
		roomPropConns[roomKey] = nil
	end
	if roomConnections[roomKey] then
		roomConnections[roomKey]:Disconnect()
		roomConnections[roomKey] = nil
	end

	local room = CurrentRooms:FindFirstChild(roomKey)
	if room then
		for _, desc in ipairs(room:GetDescendants()) do
			if desc:GetAttribute("CustomWallGlow") then
				desc:SetAttribute("CustomWallGlow", nil)
			end
		end
	end
end

local function activateRoom(room)
	if not scriptAlive or not room or not room.Parent then return end
	local roomKey = room.Name
	if activeRoomKeys[roomKey] then return end
	if roomKey == "50" or roomKey == "100" then return end
	if room:GetAttribute("DarkRoom") or room:GetAttribute("IsDark") then return end

	activeRoomKeys[roomKey] = true
	local descs = room:GetDescendants()
	task.spawn(function()
		for i, desc in ipairs(descs) do
			if not scriptAlive or not activeRoomKeys[roomKey] then break end
			if isWallSconceOrStand(desc) then
				task.defer(applyHardcoreFixture, desc, roomKey)
			end
			if i % 35 == 0 then task.wait() end
		end
	end)

	if roomConnections[roomKey] then
		roomConnections[roomKey]:Disconnect()
	end
	roomConnections[roomKey] = room.DescendantAdded:Connect(function(desc)
		if scriptAlive and activeRoomKeys[roomKey] and isWallSconceOrStand(desc) then
			task.wait(0.2)
			applyHardcoreFixture(desc, roomKey)
		end
	end)
end

local function getPlayerCurrentRoomNumber()
	local plr = Players.LocalPlayer
	local char = plr and plr.Character
	local attrRoom = char and char:GetAttribute("CurrentRoom")
	if type(attrRoom) == "number" then
		return attrRoom
	end

	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
	return latestRoom and latestRoom.Value or 0
end

local lastCenterRoom = -999
local function updateSurroundingRooms(force)
	if not scriptAlive then return end
	local center = getPlayerCurrentRoomNumber()
	if not force and center == lastCenterRoom then return end
	lastCenterRoom = center

	local keepSet = {
		[tostring(center - 1)] = true,
		[tostring(center)] = true,
		[tostring(center + 1)] = true
	}

	for roomKey, _ in pairs(activeRoomKeys) do
		if not keepSet[roomKey] then
			unloadRoom(roomKey)
		end
	end

	for key, _ in pairs(keepSet) do
		local room = CurrentRooms:FindFirstChild(key)
		if room and not activeRoomKeys[key] then
			activateRoom(room)
		end
	end
end

G.LightsCleanup = function()
	scriptAlive = false
	if childAddedConn then
		childAddedConn:Disconnect()
		childAddedConn = nil
	end
	for roomKey, _ in pairs(activeRoomKeys) do
		unloadRoom(roomKey)
	end
end

updateSurroundingRooms(true)

childAddedConn = CurrentRooms.ChildAdded:Connect(function(room)
	task.wait(0.2)
	updateSurroundingRooms(true)
end)

task.spawn(function()
	while scriptAlive and task.wait(0.4) do
		updateSurroundingRooms(false)
	end
end)
