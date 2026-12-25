local G = getgenv()
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

if G.HardcoreLoaderCleanup then
	pcall(G.HardcoreLoaderCleanup)
end

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local BASE_URL = "https://" .. ghHost .. "/itsmineaacrosswood/Doors-Hardcore-V5-Fixed-ForMobile/refs/heads/main/"

local gameData = ReplicatedStorage:WaitForChild("GameData")
local latestRoom = gameData:WaitForChild("LatestRoom")
local player = Players.LocalPlayer

local loaderAlive = true
local loaderConns = {}
local entityStartTimes = {}
local lastCleanupTick = tick()
local afterFigureCleaned = false
local scriptFnCache = {}

local function initSharedCameraShaker()
	local okMod, CameraShaker = pcall(function()
		return require(ReplicatedStorage:WaitForChild("CameraShaker"))
	end)
	if not okMod or not CameraShaker then return end

	if not G.SharedCamShake then
		local shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value + 1, function(cf)
			local cam = Workspace.CurrentCamera
			if cam then
				cam.CFrame = cam.CFrame * cf
			end
		end)
		shaker:Start()
		shaker.Stop = function() end
		G.SharedCamShake = shaker
		G.SharedCamPresets = CameraShaker.Presets
	end
end

initSharedCameraShaker()

local function getScript(fileName)
	if scriptFnCache[fileName] then
		return scriptFnCache[fileName]
	end
	local url = BASE_URL .. fileName
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and #res > 20 then
		local compiled = loadstring(res)
		if compiled then
			scriptFnCache[fileName] = compiled
			return compiled
		end
	end
	return nil
end

local function triggerCleaner()
	if not loaderAlive then return end
	lastCleanupTick = tick()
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

local function startTimedAndFigureCleaner()
	lastCleanupTick = tick()

	table.insert(loaderConns, latestRoom.Changed:Connect(function(newRoom)
		if not loaderAlive then return end
		if newRoom == 51 and not afterFigureCleaned then
			afterFigureCleaned = true
			task.delay(4, function()
				if loaderAlive and not isBossRoom() then
					triggerCleaner()
				end
			end)
		elseif newRoom > 51 and (newRoom % 10 == 0) and not G.CleanerBusy then
			task.delay(3, function()
				if loaderAlive and not isBossRoom() and not G.CleanerBusy then
					triggerCleaner()
				end
			end)
		end
	end))

	task.spawn(function()
		while loaderAlive do
			task.wait(5)
			if not loaderAlive then break end
			if not isBossRoom() then
				local currentInterval = (latestRoom.Value >= 51) and 150 or 300
				if (tick() - lastCleanupTick) >= currentInterval then
					triggerCleaner()
				end
			end
		end
	end)
end

task.spawn(function()
	local playerGui = player:WaitForChild("PlayerGui")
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

startTimedAndFigureCleaner()

task.wait(1)
runSafe("Sprint.lua")

task.wait(1)
runSafe("LightsFromDoorsHardcore.lua")

task.wait(1)
runSafe("HardcoreAchievements.lua")

task.wait(0.3)
runSafe("HardcoreChristmasTheme.lua")

task.wait(0.3)
triggerCleaner()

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
	table.clear(scriptFnCache)
	for _, conn in ipairs(loaderConns) do
		pcall(function() conn:Disconnect() end)
	end
	loaderConns = {}
end
