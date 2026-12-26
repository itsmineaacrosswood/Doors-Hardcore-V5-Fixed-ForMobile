-- Achievements
local G = getgenv()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local ghHost = table.concat({"raw", "github" .. "usercontent", "com"}, ".")
local imgBase = "https://" .. ghHost .. "/Francisco1692qzd/AchievementsImages/main/"
local FALLBACK = "rbxassetid://11394027261"

local function loadImg(url, def)
	if not (writefile and getcustomasset and request) then return def end
	local fn = "ach_" .. tostring(#url) .. ".png"
	if not (isfile and isfile(fn)) then
		local ok, res = pcall(request, {Url = url, Method = "GET"})
		if not ok or not res or res.StatusCode ~= 200 then return def end
		pcall(writefile, fn, res.Body)
	end
	local okA, id = pcall(getcustomasset, fn)
	return (okA and id) or def
end

local Data = {
	HardcoreSurvivor = {Title = "HARDCORE SURVIVOR", Desc = "You survived the 100 rooms!", Reason = "Survive until Room 100.", Image = FALLBACK},
	Shocker = {Title = "Shocking Experience", Desc = "Look at me.", Reason = "Encounter Shocker.", Image = "rbxassetid://94319277869668"},
	Rebound = {Title = "Out of Many Rebounds", Desc = "Back for more!", Reason = "Encounter Rebound.", Image = "rbxassetid://14889947785"},
	Ripper = {Title = "Torn Apart", Desc = "Don't Leave Too Early.", Reason = "Encounter Ripper.", Image = "rbxassetid://12231244908"},
	DeerGod = {Title = "Last Chance to Look Away", Desc = "Why are you running?", Reason = "Encounter Dear God.", Image = "rbxassetid://11394027261"},
	Silence = {Title = "Eyes Closed Ears Open", Desc = "Shhh.. do you hear that?", Reason = "Encounter Silence.", Image = FALLBACK},
	Multimonster = {Title = "A Nostalgic Fright", Desc = "So many familiar faces!", Reason = "Encounter A-60.", Image = FALLBACK}
}

task.spawn(function()
	Data.HardcoreSurvivor.Image = loadImg(imgBase .. "Door100Achievement.png", FALLBACK)
	Data.Silence.Image = loadImg(imgBase .. "silenceachievement.png", FALLBACK)
	Data.Multimonster.Image = loadImg(imgBase .. "a60achievement.png", FALLBACK)
end)

local Unlocked, Queue, busy = {}, {}, false

local function runQueue()
	if busy or #Queue == 0 then return end
	busy = true
	while #Queue > 0 do
		local info = Data[table.remove(Queue, 1)]
		local mod = playerGui:FindFirstChild("AchievementUnlock", true)
		if info and mod then
			local conns = {}
			local c = playerGui.DescendantAdded:Connect(function(o)
				if o:IsA("TextLabel") and o.Text:find("Out Of My Way") then
					local card = o.Parent and o.Parent.Parent
					if card then
						for _, d in ipairs(card:GetDescendants()) do
							if d:IsA("TextLabel") then
								if d.Text:find("Out Of My Way") then d.Text = info.Title
								elseif d.Text:find("walkin") then d.Text = info.Desc
								elseif d.Text:find("survive Rush") then d.Text = info.Reason end
							elseif d:IsA("ImageLabel") and d:FindFirstChildOfClass("UIAspectRatioConstraint") then
								d.Image = info.Image
							end
						end
					end
				end
			end)
			table.insert(conns, c)
			pcall(function() require(mod)(nil, "SurviveRush") end)
			task.wait(5)
			for _, cn in ipairs(conns) do pcall(function() cn:Disconnect() end) end
		end
	end
	busy = false
end

G.GrantHardcoreAchievement = function(id)
	if Unlocked[id] or not Data[id] then return end
	Unlocked[id] = true
	table.insert(Queue, id)
	task.spawn(runQueue)
end

ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function(r)
	if r >= 100 then task.wait(3) G.GrantHardcoreAchievement("HardcoreSurvivor") end
end)
