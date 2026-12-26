-- Lights
local G = getgenv()
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentRooms = Workspace:WaitForChild("CurrentRooms")

if G.LightsCleanup then pcall(G.LightsCleanup) end

local alive = true
local active = {}
local conns = {}

local function setupLight(neon, roomKey)
	local a1 = Instance.new("Attachment", neon)
	a1.WorldPosition = neon.Position + Vector3.new(0, 1.4, 0)
	local a0 = Instance.new("Attachment", neon)
	a0.WorldPosition = neon.Position + Vector3.new(0, -9.5, 0)

	local beam = Instance.new("Beam", neon)
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Texture = "rbxassetid://867619398"
	beam.Color = ColorSequence.new(Color3.fromRGB(215, 170, 115))
	beam.LightEmission = 0.85
	beam.FaceCamera = true
	beam.Width0 = 5.4
	beam.Width1 = 2.7
	beam.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.65, 0.55), NumberSequenceKeypoint.new(1, 0.7)})

	local dust = Instance.new("ParticleEmitter", a0)
	dust.Texture = "rbxassetid://1084962479"
	dust.Color = ColorSequence.new(Color3.fromRGB(255, 225, 175))
	dust.LightEmission = 0.85
	dust.Rate = 2
	dust.Lifetime = NumberRange.new(2.5, 4)
	dust.Speed = NumberRange.new(0.1, 0.25)
	dust.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.018, 0.01), NumberSequenceKeypoint.new(1, 0.015, 0.008)})

	table.insert(active[roomKey].objs, a0)
	table.insert(active[roomKey].objs, a1)
	table.insert(active[roomKey].objs, beam)
	table.insert(active[roomKey].objs, dust)
end

local function loadRoom(room)
	if not alive or not room or active[room.Name] or room.Name == "50" or room.Name == "100" then return end
	local key = room.Name
	active[key] = {objs = {}}
	task.spawn(function()
		for i, m in ipairs(room:GetDescendants()) do
			if not alive or not active[key] then break end
			if m:IsA("Model") and not m:GetAttribute("WallGlow") then
				local n = m.Name:lower()
				if (n:find("sconce") or n:find("wall") or n:find("lamp") or n:find("fixture")) and not n:find("chandelier") and not n:find("ceiling") then
					local neon = m:FindFirstChild("Neon", true)
					if neon and neon:IsA("BasePart") and 0.5 > neon.Transparency then
						m:SetAttribute("WallGlow", true)
						neon.Color = Color3.fromRGB(255, 215, 165)
						neon.CastShadow = false
						setupLight(neon, key)
					end
				end
			end
			if i % 50 == 0 then task.wait() end
		end
	end)
end

local function refresh()
	if not alive then return end
	local cur = ReplicatedStorage.GameData.LatestRoom.Value
	local keep = {[tostring(cur - 1)] = true, [tostring(cur)] = true, [tostring(cur + 1)] = true}
	for k, data in pairs(active) do
		if not keep[k] then
			for _, o in ipairs(data.objs) do if o and o.Parent then o:Destroy() end end
			active[k] = nil
		end
	end
	for k in pairs(keep) do
		local r = CurrentRooms:FindFirstChild(k)
		if r then loadRoom(r) end
	end
end

G.LightsCleanup = function()
	alive = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	for k, data in pairs(active) do
		for _, o in ipairs(data.objs) do if o and o.Parent then o:Destroy() end end
		active[k] = nil
	end
end

refresh()
table.insert(conns, ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function() task.delay(0.15, refresh) end))
table.insert(conns, CurrentRooms.ChildAdded:Connect(function() task.delay(0.25, refresh) end))
