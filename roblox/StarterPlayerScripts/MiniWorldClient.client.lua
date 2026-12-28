-- Mini World 3D (Roblox) - client script
-- Shows the gem counter and a win message.
-- Put this LocalScript in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("MiniWorldEvent")
local GEM_COUNT = 15

-- ---------- HUD ----------
local gui = Instance.new("ScreenGui")
gui.Name = "MiniWorldHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local counter = Instance.new("TextLabel")
counter.Size = UDim2.new(0, 220, 0, 40)
counter.Position = UDim2.new(0, 12, 0, 12)
counter.BackgroundTransparency = 0.4
counter.BackgroundColor3 = Color3.new(0, 0, 0)
counter.TextColor3 = Color3.new(1, 1, 1)
counter.Font = Enum.Font.GothamBold
counter.TextSize = 22
counter.Text = "Gems: 0 / " .. GEM_COUNT
counter.Parent = gui

local winLabel = Instance.new("TextLabel")
winLabel.Size = UDim2.new(0, 600, 0, 80)
winLabel.Position = UDim2.new(0.5, -300, 0.35, 0)
winLabel.BackgroundTransparency = 1
winLabel.TextColor3 = Color3.fromRGB(255, 213, 74)
winLabel.TextStrokeTransparency = 0
winLabel.Font = Enum.Font.GothamBold
winLabel.TextSize = 40
winLabel.Text = "You collected every gem!"
winLabel.Visible = false
winLabel.Parent = gui

-- ---------- Keep the counter in sync with leaderstats ----------
local function watchGems()
	local stats = player:WaitForChild("leaderstats")
	local gemsValue = stats:WaitForChild("Gems")
	local function update()
		counter.Text = "Gems: " .. gemsValue.Value .. " / " .. GEM_COUNT
	end
	gemsValue.Changed:Connect(update)
	update()
end
task.spawn(watchGems)

-- ---------- Win message from the server ----------
remote.OnClientEvent:Connect(function(message)
	if message == "win" then
		winLabel.Visible = true
	end
end)
