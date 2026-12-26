-- Sprint (only for monile)
local G = getgenv()
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

if G.SprintCleanup then pcall(G.SprintCleanup) end

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local alive = true
local sprinting = false
local exhausted = false
local stamina = 100
local conns = {}

local old = playerGui:FindFirstChild("HardcoreSprintGui")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui", playerGui)
gui.Name = "HardcoreSprintGui"
gui.ResetOnSpawn = false

local barBg = Instance.new("Frame", gui)
barBg.AnchorPoint = Vector2.new(0, 1)
barBg.Position = UDim2.new(0.015, 0, 0.965, 0)
barBg.Size = UDim2.new(0, 195, 0, 14)
barBg.BackgroundColor3 = Color3.fromRGB(20, 16, 14)
barBg.BackgroundTransparency = 0.25
Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 6)
local bgStroke = Instance.new("UIStroke", barBg)
bgStroke.Color = Color3.fromRGB(255, 222, 189)
bgStroke.Thickness = 1.4

local barFill = Instance.new("Frame", barBg)
barFill.Position = UDim2.new(0, 2, 0, 2)
barFill.Size = UDim2.new(1, -4, 1, -4)
barFill.BackgroundColor3 = Color3.fromRGB(255, 222, 189)
barFill.BorderSizePixel = 0
Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 4)

local btn = Instance.new("TextButton", gui)
btn.AnchorPoint = Vector2.new(0.5, 0.5)
btn.Position = UDim2.new(0.76, 0, 0.81, 0)
btn.Size = UDim2.new(0, 64, 0, 64)
btn.BackgroundColor3 = Color3.fromRGB(24, 20, 18)
btn.BackgroundTransparency = 0.25
btn.Font = Enum.Font.Oswald
btn.TextSize = 16
btn.TextColor3 = Color3.fromRGB(255, 222, 189)
btn.Text = "SPRINT"
Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
local btnStroke = Instance.new("UIStroke", btn)
btnStroke.Color = Color3.fromRGB(255, 222, 189)
btnStroke.Thickness = 1.6

local function setSprint(state)
	if state and not exhausted and stamina > 5 then
		sprinting = true
		btn.BackgroundColor3 = Color3.fromRGB(65, 52, 42)
	else
		sprinting = false
		btn.BackgroundColor3 = Color3.fromRGB(24, 20, 18)
	end
end

table.insert(conns, btn.MouseButton1Down:Connect(function() setSprint(true) end))
table.insert(conns, btn.MouseButton1Up:Connect(function() setSprint(false) end))
table.insert(conns, btn.MouseLeave:Connect(function() setSprint(false) end))

table.insert(conns, UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and (inp.KeyCode == Enum.KeyCode.Q or inp.KeyCode == Enum.KeyCode.LeftShift) then
		setSprint(true)
	end
end))

table.insert(conns, UserInputService.InputEnded:Connect(function(inp)
	if inp.KeyCode == Enum.KeyCode.Q or inp.KeyCode == Enum.KeyCode.LeftShift then
		setSprint(false)
	end
end))

task.spawn(function()
	while alive do
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local moving = hum and hum.MoveDirection.Magnitude > 0.05
		local hiding = char and char:GetAttribute("Hiding")
		local crouching = char and char:GetAttribute("Crouching")

		if not sprinting and stamina >= 100 and not exhausted then
			if hum and not hiding and not crouching and hum.WalkSpeed > 18 then
				hum.WalkSpeed = 15
			end
			task.wait(0.25)
		else
			if sprinting and moving and not hiding and not crouching and not exhausted and stamina > 0 then
				stamina = math.max(0, stamina - 2.2)
				if hum then hum.WalkSpeed = 21 end
				if 0 >= stamina then
					exhausted = true
					setSprint(false)
					barFill.BackgroundColor3 = Color3.fromRGB(220, 65, 65)
				end
			else
				if hum and not hiding and not crouching and hum.WalkSpeed > 18 then
					hum.WalkSpeed = 15
				end
				if 100 > stamina then
					stamina = math.min(100, stamina + 1.3)
					if exhausted and stamina >= 30 then
						exhausted = false
						barFill.BackgroundColor3 = Color3.fromRGB(255, 222, 189)
					end
				end
			end

			local ratio = math.clamp(stamina / 100, 0, 1)
			barFill.Size = UDim2.new(ratio, -4, 1, -4)
			task.wait(0.08)
		end
	end
end)

G.SprintCleanup = function()
	alive = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	if gui and gui.Parent then gui:Destroy() end
end
