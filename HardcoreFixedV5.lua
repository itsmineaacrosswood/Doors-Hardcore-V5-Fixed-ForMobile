local G = getgenv()
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

if G.HardcoreLoaderCleanup then
	pcall(G.HardcoreLoaderCleanup)
end

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local BASE_URL = "https://" .. ghHost .. "/itsmineaacrosswood/Doors-Hardcore-V5-Fixed-ForMobile/refs/heads/main/"

local gameData = ReplicatedStorage:WaitForChild("GameData")
local latestRoom = gameData:WaitForChild("LatestRoom")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local loaderAlive = true
local loaderConns = {}
local entityStartTimes = {}
local lastCleanupTick = tick()
local afterFigureCleaned = false
local room60Cleaned = false
local cleanedBannerUntil = 0
local lightsUnloadedForRam = false
local ultraCleanCooldown = 0
G.ScriptFnCache = {}

local function initSharedCameraShaker()
	local okMod, CameraShaker = pcall(function()
		return require(ReplicatedStorage:WaitForChild("CameraShaker"))
	end)
	if not okMod or not CameraShaker then return end

	if not G.SharedCamShake then
		local shaker = CameraShaker.new(Enum.RenderPriority.Last.Value, function(cf)
			local cam = Workspace.CurrentCamera
			if cam then
				cam.CFrame = cam.CFrame * cf
			end
		end)
		shaker:Start()
		shaker.Stop = function() end
		G.SharedCamShake = shaker
		G.SharedCamPresets = CameraShaker.Presets

		CameraShaker.new = function()
			if G.SharedCamShake then
				pcall(function() G.SharedCamShake:Start() end)
			end
			return G.SharedCamShake
		end
	end
end

initSharedCameraShaker()

local function getRawSceneScore()
	local instCount = 0
	pcall(function()
		instCount = Stats.InstanceCount
	end)
	return instCount * 0.011
end

local startSceneScore = getRawSceneScore()

local function getRealLoadMb()
	local luaMb = (collectgarbage("count") or 0) / 1024
	local sceneGrowth = math.max(0, getRawSceneScore() - startSceneScore)
	local roomWeight = (latestRoom.Value or 0) * 1.35

	local modBoost = 0
	if G.ReboundRunning then modBoost += 30 end
	if G.RipperRunning then modBoost += 35 end
	if G.CeaseRunning then modBoost += 25 end
	if G.FrostbiteRunning then modBoost += 40 end
	if G.DeerGodRunning then modBoost += 50 end
	if G.SilenceRunning then modBoost += 35 end
	if G.ShockerRunning then modBoost += 15 end

	local relief = lightsUnloadedForRam and 45 or 0
	return math.max(0, luaMb + sceneGrowth + roomWeight + modBoost - relief)
end

local oldMemGui = playerGui:FindFirstChild("HardcoreMemMonitorGui")
if oldMemGui then oldMemGui:Destroy() end

local MemGui = Instance.new("ScreenGui")
MemGui.Name = "HardcoreMemMonitorGui"
MemGui.ResetOnSpawn = false
MemGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MemGui.Parent = playerGui

local Panel = Instance.new("Frame")
Panel.Name = "MonitorPanel"
Panel.Parent = MemGui
Panel.AnchorPoint = Vector2.new(0, 1)
Panel.Position = UDim2.new(0.015, 0, 0.985, 0)
Panel.Size = UDim2.new(0, 200, 0, 48)
Panel.BackgroundColor3 = Color3.fromRGB(18, 15, 14)
Panel.BackgroundTransparency = 0.28
Panel.BorderSizePixel = 0
Panel.ZIndex = 1005

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 8)
PanelCorner.Parent = Panel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(85, 220, 110)
PanelStroke.Thickness = 1.5
PanelStroke.Parent = Panel

local DangerLabel = Instance.new("TextLabel")
DangerLabel.Name = "DangerLabel"
DangerLabel.Parent = Panel
DangerLabel.BackgroundTransparency = 1
DangerLabel.Position = UDim2.new(0, 8, 0, 4)
DangerLabel.Size = UDim2.new(1, -16, 0, 20)
DangerLabel.Font = Enum.Font.Code
DangerLabel.TextSize = 14
DangerLabel.TextXAlignment = Enum.TextXAlignment.Left
DangerLabel.TextColor3 = Color3.fromRGB(85, 220, 110)
DangerLabel.Text = "ЛЁГКАЯ ОПАСНОСТЬ"

local TimerLabel = Instance.new("TextLabel")
TimerLabel.Name = "TimerLabel"
TimerLabel.Parent = Panel
TimerLabel.BackgroundTransparency = 1
TimerLabel.Position = UDim2.new(0, 8, 0, 24)
TimerLabel.Size = UDim2.new(1, -16, 0, 18)
TimerLabel.Font = Enum.Font.Code
TimerLabel.TextSize = 12
TimerLabel.TextXAlignment = Enum.TextXAlignment.Left
TimerLabel.TextColor3 = Color3.fromRGB(225, 210, 190)
TimerLabel.Text = "Очистка: 300с | +0 MB"

local function getScript(fileName)
	if G.ScriptFnCache[fileName] then
		return G.ScriptFnCache[fileName]
	end
	local url = BASE_URL .. fileName
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and #res > 20 then
		local compiled = loadstring(res)
		if compiled then
			G.ScriptFnCache[fileName] = compiled
			return compiled
		end
	end
	return nil
end

local function triggerCleaner()
	if not loaderAlive then return end
	lastCleanupTick = tick()
	cleanedBannerUntil = tick() + 4
	if G.CleanerBusy then return end

	if G.RunDeepMemoryCleanup then
		task.spawn(function() pcall(G.RunDeepMemoryCleanup) end)
		return
	end
	local cleanerFn = getScript("HardcoreCleanerForMobile.lua")
	if cleanerFn then
		task.spawn(function() pcall(cleanerFn) end)
	end
end

local function runSafe(fileName)
	if not loaderAlive then return end
	local fn = getScript(fileName)
	if fn then
		task.spawn(function()
			pcall(fn)
		end)
	end
end

local function isPlayerAlive()
	local char = player and player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return char ~= nil and hum ~= nil and hum.Health > 0
end

local function isBossRoom()
	local room = latestRoom.Value
	if room == 0 or room == 50 or room == 100 then return true end
	if Workspace:FindFirstChild("SeekMovingNewClone") or Workspace:FindFirstChild("SeekMoving") then
		return true
	end
	return false
end

local runningFlags = {
	"ReboundRunning",
	"RipperRunning",
	"CeaseRunning",
	"FrostbiteRunning",
	"DeerGodRunning",
	"SilenceRunning",
	"ShockerRunning"
}

local function countActiveEntities()
	local count = 0
	local now = tick()
	for _, flag in ipairs(runningFlags) do
		if G[flag] then
			if not entityStartTimes[flag] then
				entityStartTimes[flag] = now
			elseif (now - entityStartTimes[flag]) > 95 then
				G[flag] = false
				entityStartTimes[flag] = nil
			else
				count += 1
			end
		else
			entityStartTimes[flag] = nil
		end
	end
	return count
end

local function startTimedAndMonitorLoop()
	lastCleanupTick = tick()

	table.insert(loaderConns, latestRoom.Changed:Connect(function(newRoom)
		if not loaderAlive then return end
		if newRoom == 51 and not afterFigureCleaned then
			afterFigureCleaned = true
			task.delay(1.5, function()
				if loaderAlive and not isBossRoom() then
					triggerCleaner()
				end
			end)
		elseif newRoom == 60 and not room60Cleaned then
			room60Cleaned = true
			G.ChristmasStopGarlands = true
			if G.ChristmasCleanup then pcall(G.ChristmasCleanup) end
			if not lightsUnloadedForRam and G.LightsCleanup then
				lightsUnloadedForRam = true
				pcall(G.LightsCleanup)
			end
			task.delay(1, function()
				if loaderAlive and not isBossRoom() then
					triggerCleaner()
				end
			end)
		elseif newRoom > 60 and (newRoom % 6 == 0) and not G.CleanerBusy then
			task.delay(1.5, function()
				if loaderAlive and not isBossRoom() and not G.CleanerBusy then
					triggerCleaner()
				end
			end)
		end
	end))

	task.spawn(function()
		while loaderAlive do
			task.wait(2.5)
			if not loaderAlive then break end

			local now = tick()
			local currentInterval = (latestRoom.Value >= 51) and 150 or 300
			local elapsed = now - lastCleanupTick
			local remaining = math.max(0, math.ceil(currentInterval - elapsed))

			local deltaMb = math.max(0, math.floor(getRealLoadMb()))

			local statusText = "ЛЁГКАЯ ОПАСНОСТЬ"
			local statusColor = Color3.fromRGB(85, 220, 110)

			if deltaMb >= 145 then
				statusText = "УЛЬТРА ОПАСНОСТЬ!"
				statusColor = Color3.fromRGB(255, 55, 55)
				G.ChristmasStopGarlands = true
				if G.ChristmasCleanup then pcall(G.ChristmasCleanup) end
				if not lightsUnloadedForRam and G.LightsCleanup then
					lightsUnloadedForRam = true
					pcall(G.LightsCleanup)
				end
				if now >= ultraCleanCooldown and not isBossRoom() then
					ultraCleanCooldown = now + 12
					G.CleanerBusy = false
					startSceneScore = getRawSceneScore()
					triggerCleaner()
				end
			elseif deltaMb >= 110 then
				statusText = "ЖЁСТКАЯ ОПАСНОСТЬ"
				statusColor = Color3.fromRGB(255, 125, 45)
				G.ChristmasStopGarlands = true
				if not lightsUnloadedForRam and G.LightsCleanup then
					lightsUnloadedForRam = true
					pcall(G.LightsCleanup)
				end
			elseif deltaMb >= 65 then
				statusText = "СРЕДНЯЯ ОПАСНОСТЬ"
				statusColor = Color3.fromRGB(255, 215, 65)
			end

			if DangerLabel and DangerLabel.Parent then
				DangerLabel.Text = statusText
				DangerLabel.TextColor3 = statusColor
			end
			if PanelStroke and PanelStroke.Parent then
				PanelStroke.Color = statusColor
			end

			if TimerLabel and TimerLabel.Parent then
				if cleanedBannerUntil > now then
					TimerLabel.Text = "ОЧИЩЕНО! | +" .. tostring(deltaMb) .. " MB"
					TimerLabel.TextColor3 = Color3.fromRGB(110, 255, 140)
				else
					TimerLabel.Text = "Очистка: " .. tostring(remaining) .. "с | +" .. tostring(deltaMb) .. " MB"
					TimerLabel.TextColor3 = Color3.fromRGB(225, 210, 190)
				end
			end

			if not isBossRoom() and elapsed >= currentInterval then
				triggerCleaner()
			end
		end
	end)
end

task.spawn(function()
	local mainUI = playerGui:WaitForChild("MainUI")
	local caption = mainUI:WaitForChild("MainFrame"):WaitForChild("Caption")
	local mainGame = require(mainUI:WaitForChild("Initiator"):WaitForChild("Main_Game"))

	caption.TextColor3 = Color3.fromRGB(176, 156, 2)
	task.wait(1)
	if not loaderAlive then return end
	mainGame.caption("Loaded (Mobile Optimized)", true)

	latestRoom.Changed:Wait()
	if not loaderAlive then return end

	caption.TextColor3 = Color3.fromRGB(255, 0, 0)
	mainGame.caption("Hardcore Initiated.", true)
	task.wait(4)
	if not loaderAlive then return end

	caption.TextColor3 = Color3.fromRGB(255, 115, 115)
	mainGame.caption("Made by Noonie (Scripter & Modeler) and Ping (Scripter)", true)
	task.wait(3)
	if not loaderAlive then return end

	caption.TextColor3 = Color3.fromRGB(164, 255, 156)
	mainGame.caption("Fix version made by Sunetax & Francisco1692 (Mobile Anti-Freeze)", true)
	task.wait(5)
	if not loaderAlive then return end

	caption.TextColor3 = Color3.fromRGB(164, 255, 156)
	mainGame.caption("Merry Christmas!", true)
end)

startTimedAndMonitorLoop()

task.wait(1)
runSafe("Sprint.lua")

task.wait(1)
runSafe("LightsFromDoorsHardcore.lua")

task.wait(1)
runSafe("HardcoreAchievements.lua")

task.wait(0.3)
runSafe("HardcoreChristmasTheme.lua")

local heavyEntities = {
	["Deergod.lua"] = true,
	["Silence.lua"] = true,
	["Frostbite.lua"] = true,
	["Ripper.lua"] = true
}

local function scheduleEntity(fileName, waitSeconds, waitForDoor)
	task.spawn(function()
		task.wait(1.5)
		while loaderAlive do
			task.wait(waitSeconds)
			if not loaderAlive then break end

			if waitForDoor then
				latestRoom.Changed:Wait()
				if not loaderAlive then break end
			end

			while loaderAlive and (isBossRoom() or not isPlayerAlive() or countActiveEntities() >= 2) do
				task.wait(2)
			end
			if not loaderAlive then break end

			if heavyEntities[fileName] and not G.CleanerBusy then
				triggerCleaner()
				task.wait(0.6)
			end

			runSafe(fileName)
		end
	end)
end

scheduleEntity("Shocker.lua", 53, false)
scheduleEntity("Ripper.lua", 211, true)
scheduleEntity("Cease.lua", 277, false)
scheduleEntity("Frostbite.lua", 337, true)
scheduleEntity("Rebound.lua", 353, true)
scheduleEntity("Deergod.lua", 419, false)
scheduleEntity("Silence.lua", 487, false)

G.HardcoreLoaderCleanup = function()
	loaderAlive = false
	G.CleanerBusy = false
	G.ChristmasStopGarlands = false
	table.clear(G.ScriptFnCache)
	for _, conn in ipairs(loaderConns) do
		pcall(function() conn:Disconnect() end)
	end
	loaderConns = {}
	if MemGui and MemGui.Parent then
		MemGui:Destroy()
	end
end
