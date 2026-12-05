-- [[ ARAS V13: COLOSSUS - Custom SaveInstance ]]
-- Fix: sağlam yükleme, streaming/replication bypass, working USSI loader, proper cleanup.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local REPO = "https://raw.githubusercontent.com/aras737/CustomSaveInstance/main/"
local USSI_PRIMARY = "https://raw.githubusercontent.com/astralsc/UniversalSynSaveInstance/main/"
local USSI_BACKUP = "https://raw.githubusercontent.com/rbxlx/UniversalSynSaveInstance/main/"
local USSI_BACKUP2 = "https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/"
local OUTPUT_NAME = "Aras_Colossus_Map"

local function protectGui(gui)
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then
			gui.Parent = hui
			return gui
		end
	end
	local ok = pcall(function()
		gui.Parent = CoreGui
	end)
	if not ok then
		gui.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
	end
	return gui
end

local function httpGet(url)
	local req = (syn and syn.request) or (http and http.request) or http_request or request
	if req then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and res then
			local body = res.Body or res.body
			local status = res.StatusCode or res.Status or res.status
			if body and (status == nil or status == 200) then
				return true, body
			end
			return false, "HTTP " .. tostring(status)
		end
	end
	local ok, body = pcall(function()
		return game:HttpGet(url, true)
	end)
	if ok and type(body) == "string" and #body > 0 then
		return true, body
	end
	return false, tostring(body)
end

local function loadModuleFromRepo(name)
	local ok, src = httpGet(REPO .. "modules/" .. name .. ".lua")
	if not ok then
		warn("[CustomSaveInstance] Module indirilemedi:", name, src)
		return nil
	end
	local fn, err = loadstring(src, name)
	if not fn then
		warn("[CustomSaveInstance] Module compile hatası:", name, err)
		return nil
	end
	local okRun, mod = pcall(fn)
	if not okRun then
		warn("[CustomSaveInstance] Module runtime hatası:", name, mod)
		return nil
	end
	return mod
end

-- [UI]
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ArasColossusUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
protectGui(ScreenGui)

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 500, 0, 450)
MainFrame.Position = UDim2.new(0.5, -250, 0.1, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(0, 150, 255)
Stroke.Thickness = 2

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 48)
Title.Text = "  ARAS V13 - COLOSSUS [FIXED]"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundColor3 = Color3.fromRGB(0, 20, 40)
Title.BorderSizePixel = 0
Title.Font = Enum.Font.Code
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 16)

local Scroll = Instance.new("ScrollingFrame", MainFrame)
Scroll.Size = UDim2.new(1, -20, 1, -170)
Scroll.Position = UDim2.new(0, 10, 0, 58)
Scroll.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
Scroll.BorderSizePixel = 0
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.ScrollBarThickness = 4
Scroll.Parent = MainFrame
Instance.new("UICorner", Scroll).CornerRadius = UDim.new(0, 8)

local UIList = Instance.new("UIListLayout", Scroll)
UIList.Padding = UDim.new(0, 2)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

local LogStatus = Instance.new("TextLabel", MainFrame)
LogStatus.Position = UDim2.new(0, 15, 1, -100)
LogStatus.Size = UDim2.new(1, -30, 0, 38)
LogStatus.Text = "SİSTEM: Hazırlanıyor..."
LogStatus.TextColor3 = Color3.fromRGB(0, 255, 255)
LogStatus.BackgroundTransparency = 1
LogStatus.Font = Enum.Font.Code
LogStatus.TextSize = 14
LogStatus.TextWrapped = true
LogStatus.TextXAlignment = Enum.TextXAlignment.Left
LogStatus.Parent = MainFrame

local Hint = Instance.new("TextLabel", MainFrame)
Hint.Position = UDim2.new(0, 15, 1, -58)
Hint.Size = UDim2.new(1, -30, 0, 20)
Hint.Text = "Çıktı: Masaüstü (Win/Mac) + workspace: Aras_Colossus_Map.rbxlx"
Hint.TextColor3 = Color3.fromRGB(170, 170, 170)
Hint.BackgroundTransparency = 1
Hint.Font = Enum.Font.Code
Hint.TextSize = 12
Hint.TextXAlignment = Enum.TextXAlignment.Left
Hint.Parent = MainFrame

local CloseBtn = Instance.new("TextButton", MainFrame)
CloseBtn.Size = UDim2.new(0, 36, 0, 36)
CloseBtn.Position = UDim2.new(1, -44, 0, 6)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 20, 20)
CloseBtn.Parent = MainFrame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function()
	ScreenGui:Destroy()
end)

local function logLine(text, color)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -8, 0, 16)
	l.BackgroundTransparency = 1
	l.TextColor3 = color or Color3.fromRGB(180, 255, 180)
	l.Text = " " .. tostring(text)
	l.Font = Enum.Font.Code
	l.TextSize = 11
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Parent = Scroll
	-- keep scroll near bottom
	task.defer(function()
		Scroll.CanvasPosition = Vector2.new(0, math.max(0, Scroll.AbsoluteCanvasSize.Y))
	end)
end

local function setStatus(text, color)
	LogStatus.Text = tostring(text)
	if color then
		LogStatus.TextColor3 = color
	end
end

local function loadUSSI()
	local Params = {
		USSI = "saveinstance",
		Extension = ".luau",
		USSI_FOLDER = "ussi_cache/",
	}
	local Bases = { USSI_PRIMARY, USSI_BACKUP, USSI_BACKUP2 }
	local Cache = Params.USSI_FOLDER .. Params.USSI .. Params.Extension

	local function fetch(base)
		for _, ext in ipairs({ ".luau", ".lua" }) do
			local ok, src = httpGet(base .. Params.USSI .. ext)
			if ok and type(src) == "string" and #src > 0 then
				local fn, err = loadstring(src, Params.USSI)
				if fn then
					return fn, src
				end
				return nil, err
			end
		end
		return nil, "bulunamadı"
	end

	local fn, src, used = nil, nil, nil
	for _, base in ipairs(Bases) do
		fn, src = fetch(base)
		if fn then
			used = base
			break
		end
	end

	if fn and type(src) == "string" then
		task.spawn(function()
			pcall(makefolder, Params.USSI_FOLDER)
			pcall(writefile, Cache, src)
		end)
		return fn, used
	end

	local okCache, cached = pcall(readfile, Cache)
	if okCache and type(cached) == "string" and #cached > 0 then
		local cacheFn, cacheErr = loadstring(cached, Params.USSI)
		if cacheFn then
			return cacheFn, "cache"
		end
		return nil, cacheErr
	end

	return nil, tostring(src)
end

local function getUsername()
	for _, key in ipairs({ "USERNAME", "USER", "LOGNAME" }) do
		local okEnv, value = pcall(function()
			return os.getenv(key)
		end)
		if okEnv and type(value) == "string" and #value > 0 then
			return value
		end
	end
	return nil
end

local function desktopCandidates()
	local list = {}
	local user = getUsername()
	if user then
		table.insert(list, "C:/Users/" .. user .. "/Desktop/")
		table.insert(list, "C:/Users/" .. user .. "/OneDrive/Desktop/")
		table.insert(list, "C:/Users/" .. user .. "/OneDrive/Masaüstü/")
		table.insert(list, "/Users/" .. user .. "/Desktop/")
	end
	table.insert(list, "~/Desktop/")
	table.insert(list, "%USERPROFILE%/Desktop/")
	return list
end

local function copyFileToDesktop(sourcePath)
	local okRead, content = pcall(readfile, sourcePath)
	if not okRead or type(content) ~= "string" then
		return false, nil, tostring(content)
	end
	local name = sourcePath:match("([^/\\]+)$") or sourcePath
	local copied = {}
	local lastErr
	for _, dir in ipairs(desktopCandidates()) do
		local okWrite, err = pcall(writefile, dir .. name, content)
		if okWrite then
			table.insert(copied, dir .. name)
		else
			lastErr = err
		end
	end
	if #copied > 0 then
		return true, copied, nil
	end
	return false, nil, tostring(lastErr or "masaüstü yolu yazılamadı")
end

local function copyOutputToDesktop()
	local targets = { OUTPUT_NAME .. ".rbxlx", OUTPUT_NAME .. ".rbxl" }
	local anyCopied = {}
	local lastErr
	for _, path in ipairs(targets) do
		if pcall(readfile, path) then
			local ok, copied, err = copyFileToDesktop(path)
			if ok and copied then
				for _, p in ipairs(copied) do
					table.insert(anyCopied, p)
				end
			else
				lastErr = err
			end
		end
	end
	if #anyCopied > 0 then
		return true, anyCopied
	end
	return false, tostring(lastErr or "kaynak dosya bulunamadı")
end

local function doBypasses(statusCb)
	local StreamingBypass = loadModuleFromRepo("StreamingBypass")
	local TeleportBypass = loadModuleFromRepo("TeleportBypass")

	if not workspace.StreamingEnabled then
		statusCb("Streaming kapalı, bypass gerekmiyor.")
		return
	end

	if StreamingBypass and type(StreamingBypass.LoadMap) == "function" then
		statusCb("Streaming chunk'ları isteniyor...")
		local ok, msg = pcall(StreamingBypass.LoadMap, {
			Radius = 1500,
			Step = 500,
			Wait = 0.2,
			Status = statusCb,
		})
		if not ok then
			statusCb("StreamingBypass hata: " .. tostring(msg))
		else
			statusCb(tostring(msg or "Streaming bypass tamam"))
		end
	else
		statusCb("StreamingBypass modülü yüklenemedi, basit fallback...")
		local lp = LocalPlayer
		local okPivot, pivot = pcall(function()
			return lp.Character and lp.Character:GetPivot()
		end)
		local origin = (okPivot and pivot and pivot.Position) or Vector3.new(0, 0, 0)
		for i, off in ipairs({
			Vector3.new(0, 0, 0),
			Vector3.new(1000, 0, 0), Vector3.new(-1000, 0, 0),
			Vector3.new(0, 0, 1000), Vector3.new(0, 0, -1000),
			Vector3.new(1000, 0, 1000), Vector3.new(-1000, 0, -1000),
		}) do
			pcall(function() lp:RequestStreamAroundAsync(origin + off) end)
			statusCb("Streaming fallback: " .. i .. "/7")
			task.wait(0.25)
		end
	end

	-- ReplicationFocus scan is optional/aggressive; use small pass.
	if TeleportBypass and type(TeleportBypass.ScanFullMap) == "function" then
		statusCb("ReplicationFocus taraması (küçük geçiş)...")
		pcall(TeleportBypass.ScanFullMap, {
			Range = 800,
			Step = 400,
			Height = 100,
			Wait = 0.15,
			Status = statusCb,
		})
	end
end

local function runSave()
	if not game:IsLoaded() then
		setStatus("Oyun yükleniyor...")
		game.Loaded:Wait()
	end

	setStatus("Bypass/streaming hazırlanıyor...", Color3.fromRGB(255, 220, 120))
	doBypasses(function(msg)
		setStatus(msg, Color3.fromRGB(255, 220, 120))
	end)

	setStatus("USSI (saveinstance) yükleniyor...", Color3.fromRGB(0, 200, 255))
	local ussiFn, used = loadUSSI()
	if not ussiFn then
		setStatus("USSI yüklenemedi: " .. tostring(used), Color3.fromRGB(255, 80, 80))
		logLine("USSI yükleme hatası: " .. tostring(used), Color3.fromRGB(255, 120, 120))
		logLine("İnternet/HttpGet kapalı olabilir veya executor kısıtlıyor.", Color3.fromRGB(255, 200, 120))
		return
	end
	logLine("USSI kaynağı: " .. tostring(used), Color3.fromRGB(160, 220, 255))

	local okInit, saveinstance = pcall(ussiFn)
	if not okInit or type(saveinstance) ~= "function" then
		setStatus("USSI init hatası: " .. tostring(saveinstance), Color3.fromRGB(255, 80, 80))
		return
	end

	local options = {
		Mode = "optimized",
		FilePath = OUTPUT_NAME .. ".rbxlx",
		NilInstances = true,
		SaveTerrain = true,
		Decompile = true,
		DecompileTimeout = 20,
		IgnoreDefaultProps = true,
		ShowStatus = false,
		Callback = function(data)
			if type(data) ~= "table" then
				return
			end
			local inst = data.Instance
			if inst and inst.Name then
				-- Avoid flooding UI too much
				if (data.Count or 0) % 25 == 0 then
					logLine("[SAVED] " .. tostring(inst.Name))
				end
			end
			local progress = tonumber(data.Progress) or 0
			if progress > 1 then
				progress = progress / 100
			end
			local count = tonumber(data.Count) or 0
			setStatus(string.format("İLERLEME: %%%.1f | OBJE: %d", progress * 100, count), Color3.fromRGB(255, 200, 80))
		end,
	}

	setStatus("Kopyalama başladı - ekranı kapatma!", Color3.fromRGB(255, 165, 0))
	local okSave, err = pcall(saveinstance, options)
	if okSave then
		setStatus("✅ Kayıt tamam! Masaüstüne kopyalanıyor...", Color3.fromRGB(255, 220, 120))
		logLine("Kayıt tamamlandı: workspace/" .. OUTPUT_NAME .. ".rbxlx", Color3.fromRGB(120, 255, 120))

		task.wait(0.5)
		local okCopy, copied = copyOutputToDesktop()
		if okCopy then
			setStatus("✅ TAMAMLANDI! Masaüstüne kaydedildi", Color3.fromRGB(0, 255, 0))
			for _, p in ipairs(copied) do
				logLine("Masaüstü: " .. p, Color3.fromRGB(120, 255, 120))
			end
			Hint.Text = "Çıktı: Masaüstü + workspace: " .. OUTPUT_NAME .. ".rbxlx"
		else
			setStatus("⚠️ Kayıt tamam, masaüstü kopyalanamadı (workspace'te)", Color3.fromRGB(255, 200, 80))
			logLine("Masaüstü kopyalama başarısız: " .. tostring(copied), Color3.fromRGB(255, 200, 120))
			logLine("Dosya executor workspace klasöründe: " .. OUTPUT_NAME .. ".rbxlx", Color3.fromRGB(255, 200, 120))
		end
	else
		setStatus("❌ HATA: " .. tostring(err), Color3.fromRGB(255, 80, 80))
		logLine("Save hatası: " .. tostring(err), Color3.fromRGB(255, 120, 120))
	end
end

task.spawn(function()
	local ok, err = pcall(runSave)
	if not ok then
		setStatus("❌ Kritik hata: " .. tostring(err), Color3.fromRGB(255, 80, 80))
		logLine("Kritik hata: " .. tostring(err), Color3.fromRGB(255, 120, 120))
	end
end)
