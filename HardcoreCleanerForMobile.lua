-- Entities and models cleaner
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function wipeTemplateCache(cacheTable)
	if type(cacheTable) ~= "table" then return end
	if cacheTable.modelTemplate then
		pcall(function()
			if typeof(cacheTable.modelTemplate) == "Instance" then
				cacheTable.modelTemplate:Destroy()
			end
		end)
		cacheTable.modelTemplate = nil
	end
	if type(cacheTable.audio) == "table" then
		table.clear(cacheTable.audio)
	end
end

local function isAnyEntityRunning()
	return G.ReboundRunning
		or G.RipperRunning
		or G.CeaseRunning
		or G.FrostbiteRunning
		or G.DeerGodRunning
		or G.SilenceRunning
		or G.ShockerRunning
end

local function RunDeepMemoryCleanup()
	if isAnyEntityRunning() then return end

	wipeTemplateCache(G.ReboundAssetCache)
	wipeTemplateCache(G.RipperAssetCache)
	wipeTemplateCache(G.CeaseAssetCache)
	wipeTemplateCache(G.FrostbiteAssetCache)
	wipeTemplateCache(G.ShockerAssetCache)
	wipeTemplateCache(G.DeerGodAssetCache)
	wipeTemplateCache(G.SilenceAssetCache)

	local entityNames = {
		Death = true,
		Silence = true,
		Cease = true,
		Shocker = true,
		ripperAnchor = true,
		CustomChristmasTree = true
	}

	for _, obj in ipairs(Workspace:GetChildren()) do
		if entityNames[obj.Name] then
			pcall(function() obj:Destroy() end)
		elseif obj:IsA("Sound") and not obj.IsPlaying then
			pcall(function() obj:Destroy() end)
		end
	end

	for _, obj in ipairs(Lighting:GetChildren()) do
		if obj.Name == "FrostbiteColorCorrection" or obj.Name == "ReboundWarnEffect" then
			pcall(function() obj:Destroy() end)
		end
	end

	for _, snd in ipairs(SoundService:GetChildren()) do
		if snd:IsA("Sound") and snd.Name ~= "CustomChristmasMusic" and not snd.IsPlaying then
			pcall(function() snd:Destroy() end)
		end
	end

	local gameData = ReplicatedStorage:FindFirstChild("GameData")
	local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
	local currentNum = latestRoom and latestRoom.Value or 0
	local currentRooms = Workspace:FindFirstChild("CurrentRooms")

	if currentRooms and currentNum > 0 then
		for _, room in ipairs(currentRooms:GetChildren()) do
			local rNum = tonumber(room.Name)
			if rNum and (currentNum - rNum) >= 2 then
				local garlands = room:FindFirstChild("CustomChristmasGarlands")
				if garlands then pcall(function() garlands:Destroy() end) end
				local tree = room:FindFirstChild("CustomChristmasTree")
				if tree then pcall(function() tree:Destroy() end) end
			end
		end
	end

	for i = 1, 3 do
		pcall(collectgarbage, "collect")
		task.wait(0.05)
	end
end

G.RunDeepMemoryCleanup = RunDeepMemoryCleanup
RunDeepMemoryCleanup()
