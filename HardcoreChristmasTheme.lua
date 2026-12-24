-- Christmas Update!
local G = getgenv()
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")

if G.ChristmasCleanup then
	pcall(G.ChristmasCleanup)
end

local SEEK_EYE_IMAGE_ID = "rbxassetid://105004021255195"
local CHRISTMAS_MUSIC_ID = "rbxassetid://1841342574"
local MUSIC_VOLUME = 0.08
local MIN_ROOM_SIZE = 36
local EARLY_RANGE = {12, 30}
local LATE_RANGE = {51, 98}
local MAX_EARLY_SPAWNS = 3
local MAX_LATE_SPAWNS = 3

local earlySpawnsCount = 0
local lateSpawnsCount = 0
local activeTrees = {}
local activeGarlandFolders = {}
local activeGarlandBulbs = {}
local themeAlive = true
local themeConns = {}

local CHRISTMAS_PALETTE = {
	Color3.fromRGB(185, 35, 35),
	Color3.fromRGB(28, 125, 55),
	Color3.fromRGB(235, 240, 245),
	Color3.fromRGB(218, 175, 55)
}

local GARLAND_COLORS = {
	Color3.fromRGB(255, 45, 45),
	Color3.fromRGB(45, 255, 95),
	Color3.fromRGB(55, 165, 255),
	Color3.fromRGB(255, 215, 45),
	Color3.fromRGB(255, 75, 210),
	Color3.fromRGB(65, 245, 255)
}

local function applyDarkSettings()
	if not themeAlive then return end
	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
	if latestRoom and latestRoom.Value == 50 then return end
	Lighting.Ambient = Color3.fromRGB(6, 6, 8)
	Lighting.OutdoorAmbient = Color3.fromRGB(4, 4, 6)
	Lighting.Brightness = 0.15
	Lighting.ExposureCompensation = -0.35
	Lighting.FogColor = Color3.fromRGB(4, 4, 6)
	Lighting.FogStart = 5
	if Lighting.FogEnd > 55 or Lighting.FogEnd == 0 then
		Lighting.FogEnd = 55
	end
end

local function enableDarkRooms()
	applyDarkSettings()
	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
	if latestRoom then
		table.insert(themeConns, latestRoom.Changed:Connect(function()
			task.delay(0.1, applyDarkSettings)
		end))
	end
end

local function playChristmasMusic()
	pcall(function()
		local old = SoundService:FindFirstChild("CustomChristmasMusic")
		if old then old:Destroy() end
		local sound = Instance.new("Sound")
		sound.Name = "CustomChristmasMusic"
		sound.SoundId = CHRISTMAS_MUSIC_ID
		sound.Volume = MUSIC_VOLUME
		sound.Looped = true
		sound.Parent = SoundService
		sound:Play()
	end)
end

local function styleSeekEyeFast(eyeObj)
	if not eyeObj or eyeObj:GetAttribute("EyeStyled") then return end
	eyeObj:SetAttribute("EyeStyled", true)
	local parts = eyeObj:IsA("BasePart") and {eyeObj} or eyeObj:GetChildren()
	for _, p in ipairs(parts) do
		if p:IsA("BasePart") then
			p:SetAttribute("ChristmasStyled", true)
			p.Color = Color3.fromRGB(220, 35, 35)
			p.Material = Enum.Material.Neon
			for _, d in ipairs(p:GetChildren()) do
				if d:IsA("Decal") or d:IsA("Texture") then
					d.Texture = SEEK_EYE_IMAGE_ID
				end
			end
		end
	end
end

local function stylePart(part, index)
	if not part:IsA("BasePart") or part:GetAttribute("ChristmasStyled") or part.Transparency >= 0.95 then return end
	local n = string.lower(part.Name)
	local p = part.Parent and string.lower(part.Parent.Name) or ""
	if n == "eye" or p == "eye" then
		styleSeekEyeFast(p == "eye" and part.Parent or part)
		return
	end
	if string.find(n, "hitbox") or string.find(n, "collision") or string.find(n, "trigger") then return end
	part:SetAttribute("ChristmasStyled", true)
	if string.find(n, "wall") or string.find(p, "wall") or string.find(n, "pillar") then
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.fromRGB(228, 234, 242)
	elseif string.find(n, "floor") or string.find(p, "floor") or string.find(n, "rug") then
		part.Color = Color3.fromRGB(145, 25, 30)
		part.Material = Enum.Material.Fabric
	else
		local col = CHRISTMAS_PALETTE[(index % #CHRISTMAS_PALETTE) + 1]
		part.Color = part.Color:Lerp(col, 0.65)
	end
end

local function startGarlandTwinkleLoop()
	task.spawn(function()
		local step = 0
		while themeAlive do
			step += 1
			for i = #activeGarlandBulbs, 1, -1 do
				local item = activeGarlandBulbs[i]
				if not item.bulb or not item.bulb.Parent then
					table.remove(activeGarlandBulbs, i)
				else
					local colorIdx = ((step + item.offset) % #GARLAND_COLORS) + 1
					local targetColor = GARLAND_COLORS[colorIdx]
					local isBright = ((step + item.offset) % 2) == 0
					item.bulb.Color = targetColor
					item.bulb.Transparency = isBright and 0 or 0.25
					if item.light and item.light.Parent then
						item.light.Color = targetColor
						item.light.Brightness = isBright and 1.35 or 0.45
					end
				end
			end
			task.wait(0.55)
		end
	end)
end

local function createWireSegment(p1, p2, parent)
	local dist = (p2 - p1).Magnitude
	if 0.05 > dist then return end
	local wire = Instance.new("Part")
	wire.Name = "GarlandWire"
	wire.Size = Vector3.new(0.12, 0.12, dist + 0.08)
	wire.CFrame = CFrame.lookAt((p1 + p2) * 0.5, p2)
	wire.Anchored = true
	wire.CanCollide = false
	wire.CastShadow = false
	wire.Material = Enum.Material.SmoothPlastic
	wire.Color = Color3.fromRGB(22, 32, 24)
	wire:SetAttribute("ChristmasStyled", true)
	wire.Parent = parent
end

local function spawnRoomGarlands(room, roomNum)
	if room:FindFirstChild("CustomChristmasGarlands") then return end
	local wallParts = {}
	for _, obj in ipairs(room:GetDescendants()) do
		if obj:IsA("BasePart") and 0.5 > obj.Transparency and obj.Size.Y >= 7.5 then
			local n = string.lower(obj.Name)
			if not string.find(n, "door") and not string.find(n, "closet") and not string.find(n, "wardrobe") then
				local maxHoriz = math.max(obj.Size.X, obj.Size.Z)
				local minHoriz = math.min(obj.Size.X, obj.Size.Z)
				if maxHoriz >= 9 and 95 >= maxHoriz and 6 >= minHoriz then
					table.insert(wallParts, obj)
				end
			end
		end
	end
	if #wallParts == 0 then return end

	local garlandFolder = Instance.new("Folder")
	garlandFolder.Name = "CustomChristmasGarlands"
	garlandFolder.Parent = room
	if roomNum then
		activeGarlandFolders[roomNum] = garlandFolder
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = {room}

	for w = 1, math.min(#wallParts, 8) do
		local wall = wallParts[w]
		local cf = wall.CFrame
		local size = wall.Size
		local isXLong = size.X >= size.Z
		local length = isXLong and size.X or size.Z
		local thickness = isXLong and size.Z or size.X

		local topY = (size.Y * 0.5) - 0.55
		local sideOffset = (thickness * 0.5) + 0.35

		local sideSign = 1
		local testA = cf:PointToWorldSpace(isXLong and Vector3.new(0, 0, sideOffset + 1) or Vector3.new(sideOffset + 1, 0, 0))
		local testB = cf:PointToWorldSpace(isXLong and Vector3.new(0, 0, -sideOffset - 1) or Vector3.new(-sideOffset - 1, 0, 0))
		local hitA = Workspace:Raycast(testA, Vector3.new(0, -25, 0), rayParams)
		local hitB = Workspace:Raycast(testB, Vector3.new(0, -25, 0), rayParams)
		if hitB and not hitA then
			sideSign = -1
		end

		local bulbCount = math.clamp(math.floor(length / 2.8), 5, 16)
		local prevPoint = nil

		for b = 1, bulbCount do
			local t = (b - 0.5) / bulbCount
			local along = (t - 0.5) * (length - 0.8)
			local sag = math.sin(t * math.pi) * 0.95
			local localPos = isXLong
				and Vector3.new(along, topY - sag, sideOffset * sideSign)
				or Vector3.new(sideOffset * sideSign, topY - sag, along)
			local worldPos = cf:PointToWorldSpace(localPos)

			if prevPoint then
				createWireSegment(prevPoint, worldPos, garlandFolder)
			end
			prevPoint = worldPos

			local socket = Instance.new("Part")
			socket.Name = "GarlandSocket"
			socket.Size = Vector3.new(0.24, 0.28, 0.24)
			socket.Position = worldPos + Vector3.new(0, -0.15, 0)
			socket.Anchored = true
			socket.CanCollide = false
			socket.CastShadow = false
			socket.Material = Enum.Material.SmoothPlastic
			socket.Color = Color3.fromRGB(25, 35, 25)
			socket:SetAttribute("ChristmasStyled", true)
			socket.Parent = garlandFolder

			local bulb = Instance.new("Part")
			bulb.Name = "GarlandBulb"
			bulb.Shape = Enum.PartType.Ball
			bulb.Size = Vector3.new(0.58, 0.58, 0.58)
			bulb.Position = worldPos + Vector3.new(0, -0.45, 0)
			bulb.Anchored = true
			bulb.CanCollide = false
			bulb.CastShadow = false
			bulb.Material = Enum.Material.Neon
			bulb.Color = GARLAND_COLORS[(b % #GARLAND_COLORS) + 1]
			bulb:SetAttribute("ChristmasStyled", true)
			bulb.Parent = garlandFolder

			local light = nil
			if b % 4 == 1 then
				light = Instance.new("PointLight")
				light.Range = 12
				light.Brightness = 1.2
				light.Color = bulb.Color
				light.Parent = bulb
			end

			table.insert(activeGarlandBulbs, {bulb = bulb, light = light, offset = b + w})
		end
	end
end

local function cleanupOldDecorations(currentRoomNum)
	for roomNum, tree in pairs(activeTrees) do
		if currentRoomNum - roomNum >= 2 then
			if tree and tree.Parent then tree:Destroy() end
			activeTrees[roomNum] = nil
		end
	end
	for roomNum, folder in pairs(activeGarlandFolders) do
		if currentRoomNum - roomNum >= 2 then
			if folder and folder.Parent then folder:Destroy() end
			activeGarlandFolders[roomNum] = nil
		end
	end
end

local function spawnChristmasTree(room, groundPos, roomNum)
	local treeModel = Instance.new("Model")
	treeModel.Name = "CustomChristmasTree"
	treeModel.Parent = room
	activeTrees[roomNum] = treeModel

	local trunk = Instance.new("Part")
	trunk.Name = "Trunk"
	trunk.Size = Vector3.new(2.4, 5, 2.4)
	trunk.Position = groundPos + Vector3.new(0, 2.5, 0)
	trunk.Anchored = true
	trunk.CanCollide = true
	trunk.CastShadow = false
	trunk.Material = Enum.Material.Wood
	trunk.Color = Color3.fromRGB(92, 58, 33)
	trunk.Parent = treeModel

	local tiers = {
		{y = 6.2, size = Vector3.new(11, 3.2, 11)},
		{y = 9.0, size = Vector3.new(8.8, 3.0, 8.8)},
		{y = 11.6, size = Vector3.new(6.6, 2.8, 6.6)},
		{y = 14.0, size = Vector3.new(4.4, 2.5, 4.4)},
		{y = 16.0, size = Vector3.new(2.4, 2.2, 2.4)}
	}
	local ornamentColors = {
		Color3.fromRGB(235, 40, 40),
		Color3.fromRGB(250, 210, 50),
		Color3.fromRGB(60, 160, 255),
		Color3.fromRGB(255, 255, 255)
	}
	for tierIdx, data in ipairs(tiers) do
		local leaves = Instance.new("Part")
		leaves.Name = "Leaves_" .. tostring(tierIdx)
		leaves.Size = data.size
		leaves.Position = groundPos + Vector3.new(0, data.y, 0)
		leaves.Orientation = Vector3.new(0, tierIdx * 22, 0)
		leaves.Anchored = true
		leaves.CanCollide = false
		leaves.CastShadow = false
		leaves.Material = Enum.Material.Grass
		leaves.Color = Color3.fromRGB(24, 108, 42)
		leaves.Parent = treeModel
		local hx, hz = data.size.X * 0.48, data.size.Z * 0.48
		local corners = {
			Vector3.new(hx, -0.5, hz), Vector3.new(-hx, -0.5, hz),
			Vector3.new(hx, -0.5, -hz), Vector3.new(-hx, -0.5, -hz)
		}
		for cIdx, offset in ipairs(corners) do
			local ball = Instance.new("Part")
			ball.Shape = Enum.PartType.Ball
			ball.Size = Vector3.new(0.85, 0.85, 0.85)
			ball.Position = leaves.Position + offset
			ball.Anchored = true
			ball.CanCollide = false
			ball.CastShadow = false
			ball.Material = Enum.Material.Neon
			ball.Color = ornamentColors[((tierIdx + cIdx) % #ornamentColors) + 1]
			ball.Parent = treeModel
		end
	end

	local star = Instance.new("Part")
	star.Name = "TreeStar"
	star.Size = Vector3.new(1.8, 1.8, 1.8)
	star.Position = groundPos + Vector3.new(0, 17.8, 0)
	star.Orientation = Vector3.new(0, 45, 45)
	star.Anchored = true
	star.CanCollide = false
	star.CastShadow = false
	star.Material = Enum.Material.Neon
	star.Color = Color3.fromRGB(255, 225, 75)
	star.Parent = treeModel

	local treeLight = Instance.new("PointLight")
	treeLight.Brightness = 1.4
	treeLight.Range = 22
	treeLight.Color = Color3.fromRGB(255, 225, 165)
	treeLight.Parent = star
end

local function findSafeCenterInsideRoom(room)
	local floorParts = {}
	for _, obj in ipairs(room:GetDescendants()) do
		if obj:IsA("BasePart") and obj.CanCollide and 1 > obj.Transparency then
			local n = string.lower(obj.Name)
			local p = obj.Parent and string.lower(obj.Parent.Name) or ""
			if string.find(n, "floor") or string.find(p, "floor") then
				table.insert(floorParts, obj)
			end
		end
	end
	if #floorParts == 0 then return nil end
	local minX, minY, minZ = math.huge, math.huge, math.huge
	local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
	for _, fp in ipairs(floorParts) do
		local pos, half = fp.Position, fp.Size * 0.5
		minX, maxX = math.min(minX, pos.X - half.X), math.max(maxX, pos.X + half.X)
		minY, maxY = math.min(minY, pos.Y - half.Y), math.max(maxY, pos.Y + half.Y)
		minZ, maxZ = math.min(minZ, pos.Z - half.Z), math.max(maxZ, pos.Z + half.Z)
	end
	if MIN_ROOM_SIZE > (maxX - minX) or MIN_ROOM_SIZE > (maxZ - minZ) then return nil end
	local center = Vector3.new((minX + maxX) * 0.5, maxY + 4, (minZ + maxZ) * 0.5)
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = {room}
	local down = Workspace:Raycast(center, Vector3.new(0, -15, 0), rayParams)
	if not down then return nil end
	local groundPoint = down.Position
	local checkOrigin = groundPoint + Vector3.new(0, 3, 0)
	for _, dir in ipairs({Vector3.new(10,0,0), Vector3.new(-10,0,0), Vector3.new(0,0,10), Vector3.new(0,0,-10)}) do
		if Workspace:Raycast(checkOrigin, dir, rayParams) then return nil end
	end
	return groundPoint
end

local function processRoom(room)
	if not themeAlive or not room or room:GetAttribute("ChristmasRoomProcessed") then return end
	room:SetAttribute("ChristmasRoomProcessed", true)
	task.wait(0.45)
	pcall(function()
		local roomNum = tonumber(room.Name)
		if roomNum then cleanupOldDecorations(roomNum) end
		for i, obj in ipairs(room:GetDescendants()) do
			stylePart(obj, i)
			if i % 40 == 0 then task.wait() end
		end
		spawnRoomGarlands(room, roomNum)
		if not roomNum or roomNum == 50 or roomNum >= 100 then return end
		local canEarly = (roomNum >= EARLY_RANGE[1] and EARLY_RANGE[2] >= roomNum) and (MAX_EARLY_SPAWNS > earlySpawnsCount)
		local canLate = (roomNum >= LATE_RANGE[1] and LATE_RANGE[2] >= roomNum) and (MAX_LATE_SPAWNS > lateSpawnsCount)
		if not canEarly and not canLate then return end
		local safeGround = findSafeCenterInsideRoom(room)
		if safeGround and 65 >= math.random(1, 100) then
			spawnChristmasTree(room, safeGround, roomNum)
			if canEarly then earlySpawnsCount += 1 else lateSpawnsCount += 1 end
		end
	end)
end

G.ChristmasCleanup = function()
	themeAlive = false
	for _, c in ipairs(themeConns) do
		pcall(function() c:Disconnect() end)
	end
	themeConns = {}
end

enableDarkRooms()
playChristmasMusic()
startGarlandTwinkleLoop()

local currentRooms = Workspace:WaitForChild("CurrentRooms")
for _, room in ipairs(currentRooms:GetChildren()) do
	task.spawn(processRoom, room)
end
table.insert(themeConns, currentRooms.ChildAdded:Connect(function(newRoom)
	task.spawn(processRoom, newRoom)
end))
