-- modules/Scanner.lua
-- Collects instances from common services for custom export.

local Players = game:GetService("Players")

local Scanner = {}

local DEFAULT_SERVICES = {
	"Workspace",
	"Lighting",
	"ReplicatedStorage",
	"ReplicatedFirst",
	"StarterGui",
	"StarterPack",
	"StarterPlayer",
	"Teams",
	"SoundService",
	"Chat",
	"TextChatService",
	"MaterialService",
}

local function shouldSkip(obj)
	if not obj then
		return true
	end
	if obj:IsA("Player") then
		return true
	end

	local lp = Players.LocalPlayer
	if lp then
		if obj == lp or obj:IsDescendantOf(lp) then
			return true
		end
		-- Skip other player characters if desired? Keep them by default; game may want them.
	end

	return false
end

function Scanner.GetServices(serviceNames)
	local services = {}
	for _, name in ipairs(serviceNames or DEFAULT_SERVICES) do
		local ok, svc = pcall(game.GetService, game, name)
		if ok and svc then
			table.insert(services, svc)
		end
	end
	return services
end

function Scanner.GetInstances(opts)
	opts = opts or {}
	local services = opts.Services or Scanner.GetServices(opts.ServiceNames)
	local includePlayers = opts.IncludePlayers == true
	local maxCount = tonumber(opts.MaxCount)
	local onProgress = opts.OnProgress

	local objects = {}
	local count = 0

	for _, service in ipairs(services) do
		local okDesc, descendants = pcall(service.GetDescendants, service)
		if okDesc then
			for _, obj in ipairs(descendants) do
				local skip = false
				if not includePlayers and shouldSkip(obj) then
					skip = true
				end
				if not skip then
					count += 1
					objects[count] = obj
					if maxCount and count >= maxCount then
						if onProgress then
							onProgress(count, service.Name, true)
						end
						return objects
					end
					if onProgress and count % 5000 == 0 then
						onProgress(count, service.Name, false)
						task.wait()
					end
				end
			end
		end
		if onProgress then
			onProgress(count, service.Name, false)
		end
		task.wait()
	end

	return objects
end

return Scanner
