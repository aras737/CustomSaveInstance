-- modules/TeleportBypass.lua
-- Scans the map by moving ReplicationFocus across a grid to pull streamed instances in.
-- This avoids teleporting the character, which is usually safer, but can still be detected by some games.

local Players = game:GetService("Players")

local TeleportBypass = {}

function TeleportBypass.ScanFullMap(opts)
	opts = opts or {}
	local player = Players.LocalPlayer
	if not player then
		return false, "LocalPlayer yok"
	end

	local range = tonumber(opts.Range) or 2000
	local step = tonumber(opts.Step) or 400
	local height = tonumber(opts.Height) or 100
	local waitTime = tonumber(opts.Wait) or 0.2
	local status = opts.Status or function() end

	local origin = Vector3.new(0, height, 0)
	local character = player.Character
	if character then
		local ok, pivot = pcall(character.GetPivot, character)
		if ok and typeof(pivot) == "CFrame" then
			origin = Vector3.new(pivot.Position.X, height, pivot.Position.Z)
		end
	end

	local oldFocus = player.ReplicationFocus
	local totalX = math.floor((range * 2) / step) + 1
	local totalZ = math.floor((range * 2) / step) + 1
	local total = math.max(1, totalX * totalZ)
	local done = 0

	status("ReplicationFocus taraması başladı...")

	local ok, scanErr = pcall(function()
		for x = -range, range, step do
			for z = -range, range, step do
				local focusPart = Instance.new("Part")
				focusPart.Name = "__ARAS_FOCUS__"
				focusPart.Anchored = true
				focusPart.Transparency = 1
				focusPart.CanCollide = false
				focusPart.CanQuery = false
				focusPart.CanTouch = false
				focusPart.Size = Vector3.new(1, 1, 1)
				focusPart.CFrame = CFrame.new(origin.X + x, height, origin.Z + z)
				focusPart.Parent = workspace

				player.ReplicationFocus = focusPart
				task.wait(waitTime)
				focusPart:Destroy()

				done += 1
				if done % 10 == 0 or done == total then
					status(string.format("Replication tarama: %d/%d", done, total))
				end
			end
			task.wait(0.05)
		end
	end)

	player.ReplicationFocus = oldFocus

	if not ok then
		return false, "Tarama hatası: " .. tostring(scanErr)
	end
	return true, "Replication taraması tamamlandı"
end

return TeleportBypass
