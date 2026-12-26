-- Christmas Update!
local G = getgenv()
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")

if G.ChristmasCleanup then pcall(G.ChristmasCleanup) end

local alive = true
local conns = {}
local earlyTrees, lateTrees = 0, 0
local GARLAND_COLORS = {
	Color3.fromRGB(255, 45, 45), Color3.fromRGB(45, 255, 95),
	Color3.fromRGB(55, 165, 255), Color3.fromRGB(255, 215, 45)
}

local function setDark()
	if not alive or ReplicatedStorage.GameData.LatestRoom.Value == 50 then return end
	Lighting.Ambient = Color3.fromRGB(6, 6, 8)
	Lighting.OutdoorAmbient = Color3.fromRGB(4, 4, 6)
	Lighting.Brightness = 0.15
	Lighting.FogColor = Color3.fromRGB(4, 4, 6)
	Lighting.FogStart = 5
	if Lighting.FogEnd > 55 or Lighting.FogEnd == 0 then Lighting.FogEnd = 55 end
end

setDark()
table.insert(conns, ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function() task.delay(0.1, setDark) end))

pcall(function()
	local old = SoundService:FindFirstChild("CustomChristmasMusic")
	if old then old:Destroy() end
	local s = Instance.new("Sound", SoundService)
	s.Name = "CustomChristmasMusic"
	s.SoundId = "rbxassetid://1841342574"
	s.Volume = 0.08
	s.Looped = true
	s:Play()
end)

local function processRoom(room)
	if not alive or not room or room:GetAttribute("XmasDone") then return end
	room:SetAttribute("XmasDone", true)
	local num = tonumber(room.Name)
	if not num or num == 50 or num >= 100 then return end
	task.wait(0.4)

	local walls = {}
	for i, obj in ipairs(room:GetDescendants()) do
		if obj:IsA("BasePart") and 0.95 > obj.Transparency then
			local n = obj.Name:lower()
			local p = obj.Parent and obj.Parent.Name:lower() or ""
			if n == "eye" or p == "eye" then
				obj.Color = Color3.fromRGB(220, 35, 35)
				obj.Material = Enum.Material.Neon
				for _, d in ipairs(obj:GetChildren()) do
					if d:IsA("Decal") or d:IsA("Texture") then d.Texture = "rbxassetid://105004021255195" end
				end
			elseif math.max(obj.Size.X, obj.Size.Y, obj.Size.Z) >= 4 and not n:find("hitbox") and not n:find("trigger") then
				if n:find("wall") or p:find("wall") or n:find("pillar") then
					obj.Color = Color3.fromRGB(228, 234, 242)
					if obj.Size.Y >= 7.5 and not n:find("door") and not n:find("closet") then
						local mx, mn = math.max(obj.Size.X, obj.Size.Z), math.min(obj.Size.X, obj.Size.Z)
						if mx >= 10 and 90 >= mx and 6 >= mn then table.insert(walls, obj) end
					end
				elseif n:find("floor") or p:find("floor") or n:find("rug") then
					obj.Color = Color3.fromRGB(145, 25, 30)
				end
			end
		end
		if i % 80 == 0 then task.wait() end
	end

	if not G.ChristmasStopGarlands and #walls > 0 then
		local folder = Instance.new("Folder", room)
		folder.Name = "CustomChristmasGarlands"
		for w = 1, math.min(#walls, 3) do
			local wall = walls[w]
			local isX = wall.Size.X >= wall.Size.Z
			local len = isX and wall.Size.X or wall.Size.Z
			local off = ((isX and wall.Size.Z or wall.Size.X) * 0.5) + 0.35
			local topY = (wall.Size.Y * 0.5) - 0.6
			for b = 1, math.clamp(math.floor(len / 5), 3, 7) do
				local t = (b - 0.5) / 6
				local along = (t - 0.5) * (len - 1)
				local lp = isX and Vector3.new(along, topY, off) or Vector3.new(off, topY, along)
				local bulb = Instance.new("Part", folder)
				bulb.Shape = Enum.PartType.Ball
				bulb.Size = Vector3.new(0.6, 0.6, 0.6)
				bulb.Position = wall.CFrame:PointToWorldSpace(lp)
				bulb.Anchored = true
				bulb.CanCollide = false
				bulb.CastShadow = false
				bulb.Material = Enum.Material.Neon
				bulb.Color = GARLAND_COLORS[((b + w) % 4) + 1]
			end
		end
	end

	if not G.ChristmasStopGarlands then
		local okE = (num >= 12 and 30 >= num and 2 > earlyTrees)
		local okL = (num >= 51 and 98 >= num and 2 > lateTrees)
		if (okE or okL) and 55 >= math.random(1, 100) then
			local cf, sz = room:GetBoundingBox()
			if sz.X >= 36 and sz.Z >= 36 then
				if okE then earlyTrees += 1 else lateTrees += 1 end
				local tree = Instance.new("Model", room)
				tree.Name = "CustomChristmasTree"
				local trunk = Instance.new("Part", tree)
				trunk.Size = Vector3.new(2.2, 5, 2.2)
				trunk.Position = cf.Position - Vector3.new(0, (sz.Y * 0.5) - 2.5, 0)
				trunk.Anchored = true
				trunk.Material = Enum.Material.Wood
				trunk.Color = Color3.fromRGB(92, 58, 33)
				for idx = 1, 4 do
					local lv = Instance.new("Part", tree)
					lv.Size = Vector3.new(11 - idx * 2, 2.8, 11 - idx * 2)
					lv.Position = trunk.Position + Vector3.new(0, 2 + idx * 2.5, 0)
					lv.Anchored = true
					lv.CanCollide = false
					lv.Material = Enum.Material.Grass
					lv.Color = Color3.fromRGB(24, 108, 42)
				end
			end
		end
	end
end

G.ChristmasCleanup = function()
	alive = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end

for _, r in ipairs(Workspace.CurrentRooms:GetChildren()) do task.spawn(processRoom, r) end
table.insert(conns, Workspace.CurrentRooms.ChildAdded:Connect(function(r) task.spawn(processRoom, r) end))
