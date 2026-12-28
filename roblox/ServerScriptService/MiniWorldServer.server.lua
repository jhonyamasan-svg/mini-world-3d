-- Mini World 3D (Roblox) - server script
-- Builds the world at runtime: ground, spawn, trees, rocks, and 15 gems.
-- Put this Script in ServerScriptService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local WORLD = 120        -- half-size of the playable area (studs)
local GEM_COUNT = 15
local SPAWN_CLEAR = 10   -- keep the spawn area free of obstacles
local rng = Random.new(1234) -- fixed seed: the same world every time

-- Remote used to tell clients when every gem has been collected.
local remote = Instance.new("RemoteEvent")
remote.Name = "MiniWorldEvent"
remote.Parent = ReplicatedStorage

-- Remove the default baseplate so our ground is the only floor.
local oldBase = workspace:FindFirstChild("Baseplate")
if oldBase then oldBase:Destroy() end

-- ---------- Ground ----------
local ground = Instance.new("Part")
ground.Name = "Ground"
ground.Anchored = true
ground.Size = Vector3.new(WORLD * 2, 2, WORLD * 2)
ground.Position = Vector3.new(0, -1, 0)
ground.Color = Color3.fromRGB(95, 174, 75)
ground.Material = Enum.Material.Grass
ground.Parent = workspace

-- Spawn point at the centre.
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Spawn"
spawn.Anchored = true
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(0, 0.5, 0)
spawn.Neutral = true
spawn.Transparency = 0.3
spawn.Color = Color3.fromRGB(200, 200, 200)
spawn.Parent = workspace

-- Obstacles are stored as circles {x, z, r} so gems and rocks avoid them.
local obstacles = {}

local function tooClose(x, z, extra)
	if math.sqrt(x * x + z * z) < SPAWN_CLEAR then return true end
	for _, o in ipairs(obstacles) do
		if math.sqrt((o.x - x) ^ 2 + (o.z - z) ^ 2) < o.r + extra then
			return true
		end
	end
	return false
end

local function randomPos(margin)
	return rng:NextNumber(-WORLD + margin, WORLD - margin),
		rng:NextNumber(-WORLD + margin, WORLD - margin)
end

-- ---------- Trees ----------
local function addTree(x, z)
	local tree = Instance.new("Model")
	tree.Name = "Tree"

	local trunk = Instance.new("Part")
	trunk.Anchored = true
	trunk.Size = Vector3.new(2, 6, 2)
	trunk.Position = Vector3.new(x, 3, z)
	trunk.Color = Color3.fromRGB(139, 90, 43)
	trunk.Material = Enum.Material.Wood
	trunk.Parent = tree

	local leaves = Instance.new("Part")
	leaves.Anchored = true
	leaves.Size = Vector3.new(7, 6, 7)
	leaves.Position = Vector3.new(x, 9, z)
	leaves.Color = Color3.fromRGB(46, 125, 50)
	leaves.Material = Enum.Material.Grass
	leaves.Parent = tree

	tree.PrimaryPart = trunk
	tree.Parent = workspace
	table.insert(obstacles, { x = x, z = z, r = 1.5 })
end

-- ---------- Rocks ----------
local function addRock(x, z, size)
	local rock = Instance.new("Part")
	rock.Name = "Rock"
	rock.Shape = Enum.PartType.Ball
	rock.Anchored = true
	rock.Size = Vector3.new(size, size, size)
	rock.Position = Vector3.new(x, size / 2, z)
	rock.Color = Color3.fromRGB(125, 125, 125)
	rock.Material = Enum.Material.Slate
	rock.Parent = workspace
	table.insert(obstacles, { x = x, z = z, r = size / 2 })
end

-- Place trees and rocks.
for _ = 1, 180 do
	local x, z = randomPos(6)
	if not tooClose(x, z, 2) then
		if rng:NextNumber() < 0.75 then
			addTree(x, z)
		else
			addRock(x, z, rng:NextNumber(2, 4))
		end
	end
end

-- ---------- Gems ----------
local gemsLeft = GEM_COUNT
local gems = {}

local function addGem(x, z)
	local gem = Instance.new("Part")
	gem.Name = "Gem"
	gem.Anchored = true
	gem.CanCollide = false
	gem.Size = Vector3.new(2, 2, 2)
	gem.Shape = Enum.PartType.Block
	gem.Color = Color3.fromRGB(255, 213, 74)
	gem.Material = Enum.Material.Neon
	gem.Position = Vector3.new(x, 3, z)
	gem.Parent = workspace

	-- Gentle bob up and down.
	local info = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	TweenService:Create(gem, info, { Position = gem.Position + Vector3.new(0, 1, 0) }):Play()

	gem.Touched:Connect(function(hit)
		if gem:GetAttribute("Taken") then return end
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player then return end

		gem:SetAttribute("Taken", true)
		gem:Destroy()

		local stats = player:FindFirstChild("leaderstats")
		if stats and stats:FindFirstChild("Gems") then
			stats.Gems.Value += 1
		end

		gemsLeft -= 1
		if gemsLeft == 0 then
			remote:FireAllClients("win")
		end
	end)

	table.insert(gems, gem)
end

for _ = 1, GEM_COUNT do
	local x, z
	local tries = 0
	repeat
		x, z = randomPos(10)
		tries += 1
	until not tooClose(x, z, 2) or tries > 50
	addGem(x, z)
end

-- ---------- Players ----------
Players.PlayerAdded:Connect(function(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"

	local gemsValue = Instance.new("IntValue")
	gemsValue.Name = "Gems"
	gemsValue.Value = 0
	gemsValue.Parent = stats

	stats.Parent = player
end)
