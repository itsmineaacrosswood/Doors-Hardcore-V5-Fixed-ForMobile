-- Entities and models cleaner
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function RunSafeModOnlyCleanup()
	if G.CleanerBusy then return end
	G.CleanerBusy = true

	task.spawn(function()
		local gameData = ReplicatedStorage:FindFirstChild("GameData")
		local latestRoom = gameData and gameData:FindFirstChild("LatestRoom")
		local currentNum = latestRoom and latestRoom.Value or 0

		local junkNames = {
			ripperAnchor = true,
			CustomChristmasTree = true,
			Death = true,
			Silence = true,
			Cease = true,
			Shocker = true
		}

		for _, obj in ipairs(Workspace:GetChildren()) do
			if junkNames[obj.Name] then
				pcall(function() obj:Destroy() end)
				task.wait(0.05)
			elseif obj:IsA("Sound") and not obj.IsPlaying then
				pcall(function() obj:Destroy() end)
				task.wait(0.05)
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

		local currentRooms = Workspace:FindFirstChild("CurrentRooms")
		if currentRooms and currentNum > 0 then
			for _, room in ipairs(currentRooms:GetChildren()) do
				local rNum = tonumber(room.Name)
				if rNum and (currentNum - rNum) >= 2 then
					local garlands = room:FindFirstChild("CustomChristmasGarlands")
					if garlands then
						pcall(function() garlands:Destroy() end)
						task.wait(0.05)
					end
					local tree = room:FindFirstChild("CustomChristmasTree")
					if tree then
						pcall(function() tree:Destroy() end)
						task.wait(0.05)
					end
				end
			end
		end

		pcall(collectgarbage, "step", 300)
		G.CleanerBusy = false
	end)
end

G.RunDeepMemoryCleanup = RunSmooth30SecCleanup or RunSafeModOnlyCleanup
G.RunDeepMemoryCleanup = RunSafeModOnlyCleanup
RunSafeModOnlyCleanup()
