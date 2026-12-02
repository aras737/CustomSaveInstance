-- modules/StreamingBypass.lua
-- Loads streamed map chunks by requesting areas around the player and key map points.

local Players = game:GetService("Players")

local StreamingBypass = {}

local function getCharacterPivot()
	local player = Players.LocalPlayer
	local character = player and (player.Character or player.CharacterAdded:Wait())
	if not character then
		return CFrame.new(0, 0, 0)
	end
	local ok, pivot = pcall(character.GetPivot, character)
	if ok and typeof(pivot) == "CFrame" then
		return pivot
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		return hrp.CFrame
	end
	return CFrame.new(0, 0, 0)
end

function StreamingBypass.LoadMap(opts)
	opts = opts or {}
	local player = Players.LocalPlayer
	if not player then
		return false, "LocalPlayer yok"
	end

	if not workspace.StreamingEnabled then
		return true, "Streaming kapalı"
	end

	local radius = tonumber(opts.Radius) or 1500
	local step = tonumber(opts.Step) or 500
	local waitTime = tonumber(opts.Wait) or 0.25
	local status = opts.Status or function() end

	local origin = getCharacterPivot().Position
	local points = {}
	local seen = {}

	local function addPoint(v)
		local key = string.format("%d,%d,%d", math.floor(v.X + 0.5), math.floor(v.Y + 0.5), math.floor(v.Z + 0.5))
		if seen[key] then
			return
		end
		seen[key] = true
		table.insert(points, v)
	end

	addPoint(origin)
	for x = -radius, radius, step do
		for z = -radius, radius, step do
			addPoint(Vector3.new(origin.X + x, origin.Y, origin.Z + z))
		end
	end

	-- Request around current area first, then expand.
	for i, pos in ipairs(points) do
		local ok, err = pcall(function()
			player:RequestStreamAroundAsync(pos)
		end)
		status(string.format("Streaming: %d/%d nokta%s", i, #points, ok and "" or (" (hata: " .. tostring(err) .. ")")))
		task.wait(waitTime)
	end

	task.wait(0.5)
	return true, "Harita chunk'ları istendi"
end

return StreamingBypass
