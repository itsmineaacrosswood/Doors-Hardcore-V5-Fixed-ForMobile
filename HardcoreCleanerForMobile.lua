-- Antilag & freezing interface
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local function wipeCacheSafe(cacheObj, isRunning)
	if isRunning or type(cacheObj) ~= "table" then return end
	if cacheObj.modelTemplate then
		pcall(function()
			if typeof(cacheObj.modelTemplate) == "Instance" then
				cacheObj.modelTemplate:Destroy()
			end
		end)
		cacheObj.modelTemplate = nil
	end
	if type(cacheObj.audio) == "table" then
		table.clear(cacheObj.audio)
	end
end

local modFilePrefixes = {
	"rebound_",
	"ripper_v2_",
	"cease_",
	"frost_",
	"shocker_v5_",
	"silence_v2_",
	"deergodchase_",
	"HardcoreAchImg_"
}

local function cleanExecutorWorkspaceFiles()
	if not (listfiles and delfile) then return 0 end
	local deletedBytes = 0
	local okList, files = pcall(listfiles, "")
	if not okList or type(files) ~= "table" then return 0 end

	for _, filePath in ipairs(files) do
		local nameOnly = tostring(filePath):match("([^/\\]+)$") or tostring(filePath)
		for _, prefix in ipairs(modFilePrefixes) do
			if nameOnly:sub(1, #prefix) == prefix then
				if readfile then
					local okRead, content = pcall(readfile, filePath)
					if okRead and type(content) == "string" then
						deletedBytes += #content
					end
				end
				pcall(delfile, filePath)
				task.wait(0.02)
				break
			end
		end
	end
	return deletedBytes
end

local function RunRealMobileCleanup()
	if G.CleanerBusy then return end
	G.CleanerBusy = true

	task.spawn(function()
		wipeCacheSafe(G.DeerGodAssetCache, G.DeerGodRunning)
		wipeCacheSafe(G.FrostbiteAssetCache, G.FrostbiteRunning)
		wipeCacheSafe(G.SilenceAssetCache, G.SilenceRunning)
		wipeCacheSafe(G.RipperAssetCache, G.RipperRunning)
		wipeCacheSafe(G.ReboundAssetCache, G.ReboundRunning)
		wipeCacheSafe(G.CeaseAssetCache, G.CeaseRunning)
		wipeCacheSafe(G.ShockerAssetCache, G.ShockerRunning)

		if type(G.ScriptFnCache) == "table" then
			for k, _ in pairs(G.ScriptFnCache) do
				if k ~= "HardcoreCleanerForMobile.lua" then
					G.ScriptFnCache[k] = nil
				end
			end
		end

		cleanExecutorWorkspaceFiles()

		local gameData = ReplicatedStorage:FindFirstChild("GameData")
		local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
		local currentNum = latestRoom and latestRoom.Value or 0

		local junkNames = {
			ripperAnchor = true,
			CustomChristmasTree = true
		}
		if not G.RipperRunning then junkNames.Death = true end
		if not G.SilenceRunning then junkNames.Silence = true end
		if not G.CeaseRunning then junkNames.Cease = true end
		if not G.ShockerRunning then junkNames.Shocker = true end

		for _, obj in ipairs(Workspace:GetChildren()) do
			if junkNames[obj.Name] then
				pcall(function() obj:Destroy() end)
				task.wait(0.03)
			elseif obj:IsA("Sound") and not obj.IsPlaying then
				pcall(function() obj:Destroy() end)
				task.wait(0.03)
			end
		end

		for _, obj in ipairs(Lighting:GetChildren()) do
			if (obj.Name == "FrostbiteColorCorrection" and not G.FrostbiteRunning) or obj.Name == "ReboundWarnEffect" then
				pcall(function() obj:Destroy() end)
			end
		end

		for _, snd in ipairs(SoundService:GetChildren()) do
			if snd:IsA("Sound") and snd.Name ~= "CustomChristmasMusic" and not snd.IsPlaying then
				pcall(function() snd:Destroy() end)
			end
		end

		local plr = Players.LocalPlayer
		local pGui = plr and plr:FindFirstChild("PlayerGui")
		if pGui then
			if not G.RipperRunning and pGui:FindFirstChild("Noise") then
				pcall(function() pGui.Noise:Destroy() end)
			end
			if not G.ReboundRunning and pGui:FindFirstChild("ReboundJs") then
				pcall(function() pGui.ReboundJs:Destroy() end)
			end
		end

		local currentRooms = Workspace:FindFirstChild("CurrentRooms")
		if currentRooms and currentNum > 0 then
			for _, room in ipairs(currentRooms:GetChildren()) do
				local rNum = tonumber(room.Name)
				if rNum and (currentNum - rNum) >= 1 then
					local garlands = room:FindFirstChild("CustomChristmasGarlands")
					if garlands then
						pcall(function() garlands:Destroy() end)
						task.wait(0.04)
					end
					local tree = room:FindFirstChild("CustomChristmasTree")
					if tree then
						pcall(function() tree:Destroy() end)
						task.wait(0.04)
					end
				end
			end
		end

		for i = 1, 3 do
			pcall(collectgarbage, "collect")
			task.wait(0.05)
		end

		if G.ResetMonitorBaseline then
			pcall(G.ResetMonitorBaseline)
		end

		G.CleanerBusy = false
	end)
end

G.RunDeepMemoryCleanup = RunRealMobileCleanup
RunRealMobileCleanup()

