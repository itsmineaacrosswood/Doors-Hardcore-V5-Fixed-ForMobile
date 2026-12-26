-- Cleaner
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local function RunClean()
	if G.CleanerBusy then return end
	G.CleanerBusy = true

	for _, k in ipairs({"DeerGodAssetCache", "FrostbiteAssetCache", "SilenceAssetCache", "RipperAssetCache", "ReboundAssetCache", "CeaseAssetCache"}) do
		local c = G[k]
		if type(c) == "table" and c.modelTemplate then
			pcall(function() c.modelTemplate:Destroy() end)
			c.modelTemplate = nil
		end
	end

	local junk = {ripperAnchor = true, CustomChristmasTree = true, Death = true, Silence = true, Cease = true, Shocker = true}
	for _, o in ipairs(Workspace:GetChildren()) do
		if junk[o.Name] or (o:IsA("Sound") and not o.IsPlaying) then pcall(function() o:Destroy() end) end
	end

	for _, o in ipairs(Lighting:GetChildren()) do
		if o.Name == "FrostbiteColorCorrection" or o.Name == "ReboundWarnEffect" then pcall(function() o:Destroy() end) end
	end

	for _, s in ipairs(SoundService:GetChildren()) do
		if s:IsA("Sound") and s.Name ~= "CustomChristmasMusic" and not s.IsPlaying then pcall(function() s:Destroy() end) end
	end

	local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		if pg:FindFirstChild("Noise") then pcall(function() pg.Noise:Destroy() end) end
		if pg:FindFirstChild("ReboundJs") then pcall(function() pg.ReboundJs:Destroy() end) end
	end

	local cur = ReplicatedStorage.GameData.LatestRoom.Value
	for _, r in ipairs(Workspace.CurrentRooms:GetChildren()) do
		local n = tonumber(r.Name)
		if n and (cur - n) >= 1 then
			local g = r:FindFirstChild("CustomChristmasGarlands")
			if g then pcall(function() g:Destroy() end) end
			local t = r:FindFirstChild("CustomChristmasTree")
			if t then pcall(function() t:Destroy() end) end
		end
	end

	pcall(collectgarbage, "collect")
	G.CleanerBusy = false
end

G.RunDeepMemoryCleanup = RunClean
RunClean()
