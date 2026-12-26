-- Loader
local G = getgenv()
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")

if G.HardcoreLoaderCleanup then pcall(G.HardcoreLoaderCleanup) end

local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local BASE_URL = "https://" .. ghHost .. "/itsmineaacrosswood/Doors-Hardcore-V5-Fixed-ForMobile/refs/heads/main/"
local latestRoom = ReplicatedStorage:WaitForChild("GameData"):WaitForChild("LatestRoom")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local alive = true
local conns = {}
local lastClean = tick()
local bannerUntil = 0
local unloadedDecor = false
G.ScriptFnCache = {}

local okCam, CameraShaker = pcall(function() return require(ReplicatedStorage:WaitForChild("CameraShaker")) end)
if okCam and CameraShaker and not G.SharedCamShake then
	local sh = CameraShaker.new(Enum.RenderPriority.Last.Value, function(cf)
		local cam = Workspace.CurrentCamera
		if cam then cam.CFrame = cam.CFrame * cf end
	end)
	sh:Start()
	sh.Stop = function() end
	G.SharedCamShake = sh
	G.SharedCamPresets = CameraShaker.Presets
	CameraShaker.new = function()
		pcall(function() G.SharedCamShake:Start() end)
		return G.SharedCamShake
	end
end

local oldGui = playerGui:FindFirstChild("HardcoreMemMonitorGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui", playerGui)
gui.Name = "HardcoreMemMonitorGui"
gui.ResetOnSpawn = false

local panel = Instance.new("Frame", gui)
panel.AnchorPoint = Vector2.new(0, 1)
panel.Position = UDim2.new(0.015, 0, 0.88, 0)
panel.Size = UDim2.new(0, 195, 0, 44)
panel.BackgroundColor3 = Color3.fromRGB(18, 15, 14)
panel.BackgroundTransparency = 0.3
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke", panel)
stroke.Color = Color3.fromRGB(85, 220, 110)

local dangerLbl = Instance.new("TextLabel", panel)
dangerLbl.BackgroundTransparency = 1
dangerLbl.Position = UDim2.new(0, 8, 0, 3)
dangerLbl.Size = UDim2.new(1, -16, 0, 18)
dangerLbl.Font = Enum.Font.Code
dangerLbl.TextSize = 13
dangerLbl.TextXAlignment = Enum.TextXAlignment.Left
dangerLbl.TextColor3 = Color3.fromRGB(85, 220, 110)
dangerLbl.Text = "ЛЁГКАЯ ОПАСНОСТЬ"

local timerLbl = Instance.new("TextLabel", panel)
timerLbl.BackgroundTransparency = 1
timerLbl.Position = UDim2.new(0, 8, 0, 22)
timerLbl.Size = UDim2.new(1, -16, 0, 18)
timerLbl.Font = Enum.Font.Code
timerLbl.TextSize = 12
timerLbl.TextXAlignment = Enum.TextXAlignment.Left
timerLbl.TextColor3 = Color3.fromRGB(225, 210, 190)
timerLbl.Text = "Очистка: 300с | +0 MB"

local function runFile(name)
	if not alive then return end
	local fn = G.ScriptFnCache[name]
	if not fn then
		local ok, res = pcall(game.HttpGet, game, BASE_URL .. name)
		if ok and type(res) == "string" and #res > 20 then
			fn = loadstring(res)
			G.ScriptFnCache[name] = fn
		end
	end
	if fn then task.spawn(pcall, fn) end
end

local function cleanNow()
	lastClean = tick()
	bannerUntil = tick() + 4
	if G.RunDeepMemoryCleanup then task.spawn(pcall, G.RunDeepMemoryCleanup) else runFile("HardcoreCleanerForMobile.lua") end
end

local function isBoss()
	local r = latestRoom.Value
	return r == 0 or r == 50 or r == 100 or Workspace:FindFirstChild("SeekMovingNewClone") ~= nil or Workspace:FindFirstChild("SeekMoving") ~= nil
end

local function activeCount()
	local c = 0
	for _, k in ipairs({"ReboundRunning", "RipperRunning", "CeaseRunning", "FrostbiteRunning", "DeerGodRunning", "SilenceRunning", "ShockerRunning"}) do
		if G[k] then c += 1 end
	end
	return c
end

local baseInst = 0
pcall(function() baseInst = Stats.InstanceCount end)

table.insert(conns, latestRoom.Changed:Connect(function(r)
	if not alive then return end
	if r == 51 or (r >= 60 and r % 6 == 0) then
		if r >= 60 and not unloadedDecor then
			unloadedDecor = true
			G.ChristmasStopGarlands = true
			if G.ChristmasCleanup then pcall(G.ChristmasCleanup) end
			if G.LightsCleanup then pcall(G.LightsCleanup) end
		end
		task.delay(1.5, function() if alive and not isBoss() then cleanNow() end end)
	end
end))

task.spawn(function()
	while alive do
		task.wait(3)
		if not alive then break end
		local now = tick()
		local interval = (latestRoom.Value >= 51) and 150 or 300
		local rem = math.max(0, math.ceil(interval - (now - lastClean)))
		local curInst = 0
		pcall(function() curInst = Stats.InstanceCount end)
		local mb = math.max(0, math.floor(((collectgarbage("count") or 0) / 1024) + (math.max(0, curInst - baseInst) * 0.011) + (latestRoom.Value * 1.2) + (activeCount() * 35) - (unloadedDecor and 45 or 0)))

		local txt, col = "ЛЁГКАЯ ОПАСНОСТЬ", Color3.fromRGB(85, 220, 110)
		if mb >= 145 then
			txt, col = "УЛЬТРА ОПАСНОСТЬ!", Color3.fromRGB(255, 55, 55)
			if not unloadedDecor then
				unloadedDecor = true
				G.ChristmasStopGarlands = true
				if G.ChristmasCleanup then pcall(G.ChristmasCleanup) end
				if G.LightsCleanup then pcall(G.LightsCleanup) end
			end
			if not isBoss() then cleanNow() end
		elseif mb >= 110 then
			txt, col = "ЖЁСТКАЯ ОПАСНОСТЬ", Color3.fromRGB(255, 125, 45)
		elseif mb >= 65 then
			txt, col = "СРЕДНЯЯ ОПАСНОСТЬ", Color3.fromRGB(255, 215, 65)
		end

		dangerLbl.Text = txt
		dangerLbl.TextColor3 = col
		stroke.Color = col
		timerLbl.Text = (bannerUntil > now and "ОЧИЩЕНО! | +" or ("Очистка: " .. rem .. "с | +")) .. mb .. " MB"
		if not isBoss() and (now - lastClean) >= interval then cleanNow() end
	end
end)

task.spawn(function()
	local mainUI = playerGui:WaitForChild("MainUI")
	local cap = mainUI:WaitForChild("MainFrame"):WaitForChild("Caption")
	local mg = require(mainUI:WaitForChild("Initiator"):WaitForChild("Main_Game"))
	cap.TextColor3 = Color3.fromRGB(176, 156, 2)
	task.wait(1)
	mg.caption("Loaded (Mobile Light)", true)
	latestRoom.Changed:Wait()
	cap.TextColor3 = Color3.fromRGB(255, 0, 0)
	mg.caption("Hardcore Initiated.", true)
	task.wait(4)
	cap.TextColor3 = Color3.fromRGB(255, 115, 115)
	mg.caption("Made by Noonie and Ping", true)
	task.wait(3)
	cap.TextColor3 = Color3.fromRGB(164, 255, 156)
	mg.caption("Fix by Sunetax & Francisco1692 (Mobile)", true)
	task.wait(4)
	mg.caption("Merry Christmas!", true)
end)

task.wait(1) runFile("Sprint.lua")
task.wait(1) runFile("LightsFromDoorsHardcore.lua")
task.wait(1) runFile("HardcoreAchievements.lua")
task.wait(0.3) runFile("HardcoreChristmasTheme.lua")

local function spawnLoop(file, sec, waitDoor)
	task.spawn(function()
		task.wait(1.5)
		while alive do
			task.wait(sec)
			if not alive then break end
			if waitDoor then latestRoom.Changed:Wait() end
			while alive and (isBoss() or activeCount() >= 2) do task.wait(2) end
			if not alive then break end
			runFile(file)
		end
	end)
end

spawnLoop("Shocker.lua", 53, false)
spawnLoop("Ripper.lua", 211, true)
spawnLoop("Cease.lua", 277, false)
spawnLoop("Frostbite.lua", 337, true)
spawnLoop("Rebound.lua", 353, true)
spawnLoop("Deergod.lua", 419, false)
spawnLoop("Silence.lua", 487, false)

G.HardcoreLoaderCleanup = function()
	alive = false
	table.clear(G.ScriptFnCache)
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	if gui and gui.Parent then gui:Destroy() end
end
