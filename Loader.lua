local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local CurrentPlaceId = game.PlaceId

-- Configuration
local Config = {
	FolderName = "Kerr hub",
	HubName = "Kerr hub",
	Subtitle = "LOADER",
	LoadingFontStyle = "editorial", -- "editorial" | "cyber" | "classic"
	LoadingCardScale = 1.16, -- Extra scale multiplier for the loading card
	FallbackLoadingDuration = 2.5, -- Used if audio length cannot be read
	MaxLoadingDuration = 25, -- Safety cap so loading never hangs forever
	LoadingAudioUrl = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/main/kerrhub_brand_bhd1_audio.ogg",
	LoadingAudioFile = "kerrhub_brand_bhd1_audio.ogg",
	LoadingAudioVolume = 0.7,
	AutoRunMatchedPlace = true, -- Only auto-runs if current PlaceId/Name matches a configured game
	KickOnWrongGame = true, -- Automatically kicks player if running on an unsupported/other game
	KickMessage = "[Kerr hub] This script is not supported in this game. You have been kicked.",
	LogoUrl = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/ee9e294b-1188-4e15-a17d-e98e53669cdb.jpeg",
	BackgroundUrl = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/_.jpeg",
	BackgroundTransparency = 0.72, -- Lower = clearer background photo, higher = deeper obsidian contrast
	Games = {
		{
			Name = "Murder Mystery 2",
			MatchByName = { "murder mystery 2", "mm2" },
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/76050789-fb77-4d4b-a625-1aa42f286d0b.jpeg",
			AccentTop = Color3.fromRGB(255, 255, 255),
			AccentBottom = Color3.fromRGB(16, 16, 18),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/main.lua/refs/heads/main/MM2.lua"))()
			end,
		},
		{
			Name = "[Fps] One Tap",
			PlaceId = 90568084448279,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/SAVE_20261129_041849.jpg",
			AccentTop = Color3.fromRGB(235, 235, 238),
			AccentBottom = Color3.fromRGB(12, 12, 14),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/main.lua/refs/heads/main/One%20Tap.lua"))()
			end,
		},
		{
			Name = "Draw Me! 🎨",
			PlaceId = 80898524797320,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/SAVE_20261201_031202.jpg",
			AccentTop = Color3.fromRGB(245, 245, 247),
			AccentBottom = Color3.fromRGB(14, 14, 16),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/main.lua/refs/heads/main/Draw%20me.lua"))()
			end,
		},
		{
			Name = "Throw Food For Animals",
			PlaceId = 120219252362013,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/SAVE_20261202_021729.jpg",
			AccentTop = Color3.fromRGB(245, 245, 247),
			AccentBottom = Color3.fromRGB(14, 14, 16),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/main.lua/refs/heads/main/Throw%20animal.lua"))()
			end,
		},
		{
			Name = "Dueling-Grounds",
			MatchByName = { "dueling-grounds", "dueling grounds", "dueling" },
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/IMG-20261213-WA0000.jpg",
			AccentTop = Color3.fromRGB(245, 245, 247),
			AccentBottom = Color3.fromRGB(14, 14, 16),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/main.lua/refs/heads/main/DuelingGrounds.lua"))()
			end,
		},
	},
}

local LoadingFontPresets = {
	editorial = {
		word = Enum.Font.Antique,
		sub = Enum.Font.Michroma,
		status = Enum.Font.GothamBold,
		detail = Enum.Font.RobotoMono,
		count = Enum.Font.RobotoMono,
		foot = Enum.Font.PermanentMarker,
		wordSpacing = 4,
		subSpacing = 3,
		statusSpacing = 1,
	},
	cyber = {
		word = Enum.Font.Michroma,
		sub = Enum.Font.Code,
		status = Enum.Font.GothamBold,
		detail = Enum.Font.Code,
		count = Enum.Font.Code,
		foot = Enum.Font.RobotoMono,
		wordSpacing = 3,
		subSpacing = 2,
		statusSpacing = 1,
	},
	classic = {
		word = Enum.Font.GothamBold,
		sub = Enum.Font.GothamMedium,
		status = Enum.Font.GothamMedium,
		detail = Enum.Font.Code,
		count = Enum.Font.Code,
		foot = Enum.Font.Gotham,
		wordSpacing = 1,
		subSpacing = 1,
		statusSpacing = 0,
	},
}

local function getLoadingFonts()
	return LoadingFontPresets[string.lower(tostring(Config.LoadingFontStyle or "editorial"))] or LoadingFontPresets.editorial
end

local cachedCurrentGameName = nil
local hasFetchedGameName = false

local function getCurrentGameName()
	if hasFetchedGameName then
		return cachedCurrentGameName
	end
	hasFetchedGameName = true
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(CurrentPlaceId, Enum.InfoType.Asset)
	end)
	if ok and info and typeof(info.Name) == "string" then
		cachedCurrentGameName = string.lower(info.Name)
	end
	return cachedCurrentGameName
end

local function isGameMatch(gameInfo)
	if not gameInfo then
		return false
	end
	if typeof(gameInfo.MatchByName) == "table" then
		local currentName = getCurrentGameName()
		if currentName and currentName ~= "" then
			for _, candidate in ipairs(gameInfo.MatchByName) do
				if string.find(currentName, string.lower(tostring(candidate)), 1, true) ~= nil then
					return true
				end
			end
		end
		return false
	end
	if gameInfo.PlaceId ~= nil then
		return gameInfo.PlaceId == CurrentPlaceId
	end
	return false
end

local function findMatchedGame()
	for _, gameInfo in ipairs(Config.Games) do
		if isGameMatch(gameInfo) then
			return true, gameInfo
		end
	end
	return false, nil
end

local function kickWrongGame()
	if not Config.KickOnWrongGame then
		return
	end
	pcall(function()
		if LocalPlayer then
			LocalPlayer:Kick(Config.KickMessage)
		end
	end)
end

local hasMatchedGame, matchedGame = findMatchedGame()

-- Safe GUI parent helper
local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	local okCore, core = pcall(function()
		return CoreGui
	end)
	if okCore and core then
		return core
	end
	if LocalPlayer then
		return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
	end
	return nil
end

-- Temp asset resolver for images & audio (with raw URL fallback)
local function ensureFolder()
	if typeof(makefolder) == "function" then
		pcall(function()
			if not (typeof(isfolder) == "function" and isfolder(Config.FolderName)) then
				makefolder(Config.FolderName)
			end
		end)
	end
end

local AssetCache = {}
local function resolveAsset(url, fileName)
	if type(url) ~= "string" or url == "" then
		return ""
	end
	if AssetCache[url] then
		return AssetCache[url]
	end
	if string.match(url, "^rbxassetid://") or tonumber(url) then
		local id = tonumber(url) and ("rbxassetid://" .. url) or url
		AssetCache[url] = id
		return id
	end
	if typeof(getcustomasset) == "function" and typeof(writefile) == "function" and typeof(game.HttpGet) == "function" then
		ensureFolder()
		local filePath = Config.FolderName .. "/" .. tostring(fileName)
		local ok, assetId = pcall(function()
			if typeof(isfile) == "function" and isfile(filePath) then
				return getcustomasset(filePath)
			end
			local bytes = game:HttpGet(url)
			if type(bytes) == "string" and #bytes > 0 then
				writefile(filePath, bytes)
				return getcustomasset(filePath)
			end
			return nil
		end)
		if ok and type(assetId) == "string" and assetId ~= "" then
			AssetCache[url] = assetId
			return assetId
		end
	end
	AssetCache[url] = url
	return url
end

local function applyImage(imageObject, url, fileName, fallbackUrl)
	if not imageObject then
		return
	end
	if fallbackUrl and fallbackUrl ~= "" then
		imageObject.Image = fallbackUrl
	end
	if not url or url == "" then
		return
	end
	task.spawn(function()
		local resolved = resolveAsset(url, fileName)
		if imageObject and imageObject.Parent and resolved and resolved ~= "" then
			imageObject.Image = resolved
		end
	end)
end

-- Temp audio player for loading screen only (stops and destroys on close)
local function startLoadingAudio()
	local url = Config.LoadingAudioUrl
	if type(url) ~= "string" or url == "" then
		return nil, nil
	end

	local soundId = resolveAsset(url, Config.LoadingAudioFile or "kerrhub_brand_bhd1_audio.ogg")
	if type(soundId) ~= "string" or soundId == "" then
		return nil, nil
	end

	local sound = Instance.new("Sound")
	sound.Name = "KerrHubLoadingAudio"
	sound.SoundId = soundId
	sound.Volume = tonumber(Config.LoadingAudioVolume) or 0.7
	sound.Looped = false
	sound.Parent = SoundService

	if not sound.IsLoaded then
		local loaded = false
		local conn = sound.Loaded:Connect(function()
			loaded = true
		end)
		local t0 = os.clock()
		while not loaded and (os.clock() - t0) < 2.5 do
			task.wait(0.05)
		end
		if conn then
			conn:Disconnect()
		end
	end

	pcall(function()
		sound:Play()
	end)

	local function stopAndDestroy()
		pcall(function()
			sound:Stop()
		end)
		if sound and sound.Parent then
			sound:Destroy()
		end
	end

	return sound, stopAndDestroy
end

local function applyTracking(label, spacing)
	if not spacing or spacing <= 0 then
		return
	end
	pcall(function()
		label.LetterSpacing = spacing
	end)
end

-- Audio-synced loading screen (extra-large card + unique typography)
local function createLoadingScreen(titleText, subtitleText)
	local parentGui = getGuiParent()
	if not parentGui then
		return nil
	end

	local old = parentGui:FindFirstChild("KerrHubLoadingScreen")
	if old then
		old:Destroy()
	end

	local fonts = getLoadingFonts()
	local sound, stopAudio = startLoadingAudio()

	local gui = Instance.new("ScreenGui")
	gui.Name = "KerrHubLoadingScreen"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 9500
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parentGui

	local shade = Instance.new("Frame")
	shade.Name = "Shade"
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 1
	shade.BorderSizePixel = 0
	shade.Parent = gui

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(650, 340)
	card.BackgroundColor3 = Color3.fromRGB(11, 11, 15)
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	card.Parent = gui
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 28)

	local rim = Instance.new("UIStroke")
	rim.Color = Color3.new(1, 1, 1)
	rim.Transparency = 1
	rim.Thickness = 1.3
	rim.Parent = card

	local zoom = Instance.new("UIScale")
	zoom.Scale = 1
	zoom.Parent = card

	local texts = {}
	local strokes = {}
	local function makeLabel(name, text, size, color, font, pos, extra, tracking, outline)
		local lbl = Instance.new("TextLabel")
		lbl.Name = name
		lbl.BackgroundTransparency = 1
		lbl.Font = font or Enum.Font.GothamMedium
		lbl.TextSize = size
		lbl.TextColor3 = color
		lbl.Text = text
		lbl.TextTransparency = 1
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Position = pos
		lbl.AutomaticSize = Enum.AutomaticSize.XY
		if extra then
			for k, v in pairs(extra) do
				lbl[k] = v
			end
		end
		applyTracking(lbl, tracking)
		if outline then
			local st = Instance.new("UIStroke")
			st.Color = outline.Color or Color3.new(1, 1, 1)
			st.Thickness = outline.Thickness or 0.7
			st.Transparency = 1
			st.Parent = lbl
			table.insert(strokes, { stroke = st, maxAlpha = outline.MaxAlpha or 0.35 })
		end
		lbl.Parent = card
		table.insert(texts, lbl)
		return lbl
	end

	makeLabel(
		"Word",
		string.upper(titleText or Config.HubName),
		38,
		Color3.fromRGB(250, 249, 245),
		fonts.word,
		UDim2.fromOffset(48, 36),
		nil,
		fonts.wordSpacing,
		{ Color = Color3.fromRGB(255, 255, 255), Thickness = 0.7, MaxAlpha = 0.35 }
	)
	makeLabel(
		"Sub",
		string.upper(subtitleText or Config.Subtitle),
		13,
		Color3.fromRGB(175, 175, 186),
		fonts.sub,
		UDim2.fromOffset(50, 82),
		nil,
		fonts.subSpacing,
		nil
	)

	local status = makeLabel(
		"Status",
		"Getting the hub ready",
		22,
		Color3.fromRGB(245, 244, 239),
		fonts.status,
		UDim2.fromOffset(48, 128),
		nil,
		fonts.statusSpacing,
		nil
	)
	local detail = makeLabel("Detail", "", 14, Color3.fromRGB(169, 168, 180), fonts.detail, UDim2.fromOffset(48, 164), {
		AutomaticSize = Enum.AutomaticSize.None,
		Size = UDim2.new(1, -96, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.fromOffset(48, 216)
	track.Size = UDim2.new(1, -96, 0, 7)
	track.BackgroundColor3 = Color3.new(1, 1, 1)
	track.BackgroundTransparency = 1
	track.BorderSizePixel = 0
	track.Parent = card
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	fill.BackgroundTransparency = 1
	fill.BorderSizePixel = 0
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local count = makeLabel("Count", "0%", 14, Color3.fromRGB(169, 168, 180), fonts.count, UDim2.fromOffset(48, 240))
	local foot = makeLabel("Foot", "Synced with loading audio", 15, Color3.fromRGB(140, 140, 154), fonts.foot, UDim2.fromOffset(48, 284))

	local cardScale = tonumber(Config.LoadingCardScale) or 1.16
	local view = { goal = 0, shown = 0, alpha = 0, leaving = false, gui = gui, sound = sound }
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		view.alpha += ((view.leaving and 0 or 1) - view.alpha) * math.min(1, dt * 12)
		view.shown += (view.goal - view.shown) * math.min(1, dt * 9)
		local a = view.alpha
		local cam = workspace.CurrentCamera
		local fit = cam and math.clamp(math.min(cam.ViewportSize.Y / 780, cam.ViewportSize.X / 720), 0.68, 1.42) or 1
		zoom.Scale = fit * cardScale * (0.965 + 0.035 * a)
		shade.BackgroundTransparency = 1 - 0.55 * a
		card.BackgroundTransparency = 1 - 0.98 * a
		rim.Transparency = 1 - 0.14 * a
		track.BackgroundTransparency = 1 - 0.12 * a
		fill.BackgroundTransparency = 1 - a
		fill.Size = UDim2.fromScale(math.clamp(view.shown, 0, 1), 1)
		for _, lbl in ipairs(texts) do
			lbl.TextTransparency = 1 - a
		end
		for _, item in ipairs(strokes) do
			item.stroke.Transparency = 1 - (item.maxAlpha * a)
		end
	end)

	function view.say(text, small)
		status.Text = text
		detail.Text = small or ""
	end

	function view.setGoal(pct)
		view.goal = math.clamp(pct, 0, 1)
		count.Text = string.format("%d%%", math.floor(view.goal * 100 + 0.5))
	end

	function view.close()
		if stopAudio then
			stopAudio()
			stopAudio = nil
		end
		view.leaving = true
		task.delay(0.38, function()
			if conn then conn:Disconnect() end
			if gui and gui.Parent then gui:Destroy() end
		end)
	end

	return view
end

local function playAudioSyncedLoading(titleText, subtitleText, statusText, detailText)
	local view = createLoadingScreen(titleText, subtitleText)
	if not view then
		return
	end

	local sound = view.sound
	local ended = false
	local endedConn = nil
	if sound then
		endedConn = sound.Ended:Connect(function()
			ended = true
		end)
	end

	local maxDur = math.max(0.5, tonumber(Config.MaxLoadingDuration) or 25)
	local fallbackDur = math.max(0.3, tonumber(Config.FallbackLoadingDuration) or 2.5)
	local startClock = os.clock()

	view.say(statusText or "Getting the hub ready", detailText or "Syncing with audio")
	while not ended do
		local elapsed = os.clock() - startClock
		local length = (sound and sound.TimeLength and sound.TimeLength > 0.2) and sound.TimeLength or fallbackDur
		local targetDur = math.min(maxDur, length)
		local pct = math.min(1, elapsed / targetDur)
		view.setGoal(pct)

		if pct > 0.7 then
			view.say("Starting", "")
		end
		if elapsed >= targetDur then
			break
		end
		task.wait(0.05)
	end

	if endedConn then
		endedConn:Disconnect()
	end
	view.setGoal(1)
	task.wait(0.2)
	view.close()
end

local ScreenGui = nil
local isExecutingScript = false

local function destroyLoader()
	if ScreenGui and ScreenGui.Parent then
		ScreenGui:Destroy()
	end
end

local function executeGameScript(gameInfo, buttonRef, showLoadingFirst)
	if isExecutingScript or not gameInfo or typeof(gameInfo.OnRun) ~= "function" then
		return
	end

	if not isGameMatch(gameInfo) then
		kickWrongGame()
		return
	end

	isExecutingScript = true

	if buttonRef and buttonRef.Parent then
		buttonRef.Text = "LOADING..."
	end

	task.spawn(function()
		if showLoadingFirst then
			playAudioSyncedLoading(
				Config.HubName,
				tostring(gameInfo.Name),
				"Matched game found",
				"Loading " .. tostring(gameInfo.Name)
			)
		end

		local ok, err = pcall(gameInfo.OnRun)
		if ok then
			destroyLoader()
		else
			warn("[" .. tostring(Config.FolderName) .. "] Script error for " .. tostring(gameInfo.Name) .. ": " .. tostring(err))
			if ScreenGui then
				ScreenGui.Enabled = true
			end
			if buttonRef and buttonRef.Parent then
				buttonRef.Text = "ERROR"
				task.wait(1.5)
				if buttonRef and buttonRef.Parent then
					buttonRef.Text = "RUN"
				end
			end
			isExecutingScript = false
		end
	end)
end

-- Matched game path: show audio-synced loading screen first, then run game script
if Config.AutoRunMatchedPlace and hasMatchedGame and matchedGame then
	executeGameScript(matchedGame, nil, true)
	return
end

-- Remove previous instance if re-executed
local parentGui = getGuiParent()
if not parentGui then
	return
end

local existing = parentGui:FindFirstChild("KerrHubLoaderUI")
if existing then
	existing:Destroy()
end

ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KerrHubLoaderUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Enabled = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

-- Main Window (Obsidian & Crisp Ivory Aesthetic)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(830, 490)
MainFrame.Position = UDim2.new(0.5, -415, 0.5, -245)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(245, 245, 247)
MainStroke.Transparency = 0.84
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Custom Background Layer
local BackgroundImage = Instance.new("ImageLabel")
BackgroundImage.Name = "BackgroundImage"
BackgroundImage.Size = UDim2.fromScale(1, 1)
BackgroundImage.Position = UDim2.fromScale(0, 0)
BackgroundImage.BackgroundTransparency = 1
BackgroundImage.BorderSizePixel = 0
BackgroundImage.Image = ""
BackgroundImage.ImageColor3 = Color3.fromRGB(220, 220, 225)
BackgroundImage.ScaleType = Enum.ScaleType.Crop
BackgroundImage.ZIndex = 0
BackgroundImage.Parent = MainFrame

local BackgroundTint = Instance.new("Frame")
BackgroundTint.Name = "BackgroundTint"
BackgroundTint.Size = UDim2.fromScale(1, 1)
BackgroundTint.Position = UDim2.fromScale(0, 0)
BackgroundTint.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
BackgroundTint.BackgroundTransparency = math.clamp(Config.BackgroundTransparency or 0.72, 0, 1)
BackgroundTint.BorderSizePixel = 0
BackgroundTint.ZIndex = 1
BackgroundTint.Parent = MainFrame

-- Top Minimalist Header Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 62)
TopBar.Position = UDim2.fromOffset(0, 0)
TopBar.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
TopBar.BackgroundTransparency = 0.25
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 3
TopBar.Parent = MainFrame

local TopDivider = Instance.new("Frame")
TopDivider.Name = "TopDivider"
TopDivider.Size = UDim2.new(1, 0, 0, 1)
TopDivider.Position = UDim2.new(0, 0, 1, -1)
TopDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopDivider.BackgroundTransparency = 0.88
TopDivider.BorderSizePixel = 0
TopDivider.ZIndex = 4
TopBar.Parent = MainFrame

local BrandLogo = Instance.new("ImageLabel")
BrandLogo.Name = "BrandLogo"
BrandLogo.Size = UDim2.fromOffset(38, 38)
BrandLogo.Position = UDim2.fromOffset(16, 12)
BrandLogo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
BrandLogo.BorderSizePixel = 0
BrandLogo.Image = ""
BrandLogo.ScaleType = Enum.ScaleType.Crop
BrandLogo.ZIndex = 4
BrandLogo.Parent = TopBar
Instance.new("UICorner", BrandLogo).CornerRadius = UDim.new(0, 10)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.fromOffset(260, 22)
TitleLabel.Position = UDim2.fromOffset(64, 11)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = string.upper(Config.HubName)
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 16
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 4
TitleLabel.Parent = TopBar

local SubtitleLabel = Instance.new("TextLabel")
SubtitleLabel.Size = UDim2.fromOffset(260, 16)
SubtitleLabel.Position = UDim2.fromOffset(64, 33)
SubtitleLabel.BackgroundTransparency = 1
SubtitleLabel.Text = string.upper(Config.Subtitle)
SubtitleLabel.TextColor3 = Color3.fromRGB(165, 165, 172)
SubtitleLabel.TextSize = 10
SubtitleLabel.Font = Enum.Font.GothamMedium
SubtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubtitleLabel.ZIndex = 4
SubtitleLabel.Parent = TopBar

-- Close ("X") Button in Top Header
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.fromOffset(32, 32)
CloseButton.Position = UDim2.new(1, -46, 0.5, -16)
CloseButton.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
CloseButton.BackgroundTransparency = 0.15
CloseButton.BorderSizePixel = 0
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 13
CloseButton.Font = Enum.Font.GothamBold
CloseButton.AutoButtonColor = true
CloseButton.ZIndex = 5
CloseButton.Parent = TopBar
Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(0, 8)

-- Left Slim Monochrome Rail
local Rail = Instance.new("Frame")
Rail.Name = "Rail"
Rail.Size = UDim2.new(0, 168, 1, -63)
Rail.Position = UDim2.fromOffset(0, 63)
Rail.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
Rail.BackgroundTransparency = 0.32
Rail.BorderSizePixel = 0
Rail.ZIndex = 3
Rail.Parent = MainFrame

local RailDivider = Instance.new("Frame")
RailDivider.Name = "RailDivider"
RailDivider.Size = UDim2.new(0, 1, 1, 0)
RailDivider.Position = UDim2.new(1, -1, 0, 0)
RailDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
RailDivider.BackgroundTransparency = 0.88
RailDivider.BorderSizePixel = 0
RailDivider.ZIndex = 4
RailDivider.Parent = Rail

local NavTitle = Instance.new("TextLabel")
NavTitle.Size = UDim2.new(1, -24, 0, 18)
NavTitle.Position = UDim2.fromOffset(14, 16)
NavTitle.BackgroundTransparency = 1
NavTitle.Text = "INDEX"
NavTitle.TextColor3 = Color3.fromRGB(130, 130, 138)
NavTitle.TextSize = 10
NavTitle.Font = Enum.Font.GothamBold
NavTitle.TextXAlignment = Enum.TextXAlignment.Left
NavTitle.ZIndex = 4
NavTitle.Parent = Rail

local ActiveNavButton = Instance.new("TextButton")
ActiveNavButton.Name = "ScriptNav"
ActiveNavButton.Size = UDim2.new(1, -20, 0, 36)
ActiveNavButton.Position = UDim2.fromOffset(10, 40)
ActiveNavButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ActiveNavButton.BorderSizePixel = 0
ActiveNavButton.Text = "   SCRIPT"
ActiveNavButton.TextColor3 = Color3.fromRGB(10, 10, 12)
ActiveNavButton.TextSize = 12
ActiveNavButton.Font = Enum.Font.GothamBold
ActiveNavButton.TextXAlignment = Enum.TextXAlignment.Left
ActiveNavButton.AutoButtonColor = false
ActiveNavButton.ZIndex = 4
ActiveNavButton.Parent = Rail
Instance.new("UICorner", ActiveNavButton).CornerRadius = UDim.new(0, 8)

local FooterInfo = Instance.new("TextLabel")
FooterInfo.Size = UDim2.new(1, -24, 0, 42)
FooterInfo.Position = UDim2.new(0, 12, 1, -54)
FooterInfo.BackgroundTransparency = 1
FooterInfo.Text = "BW EDITION\nTOGGLE: RIGHT SHIFT"
FooterInfo.TextColor3 = Color3.fromRGB(145, 145, 152)
FooterInfo.TextSize = 10
FooterInfo.Font = Enum.Font.GothamMedium
FooterInfo.TextXAlignment = Enum.TextXAlignment.Left
FooterInfo.ZIndex = 4
FooterInfo.Parent = Rail

-- Main Workspace Canvas
local ContentArea = Instance.new("ScrollingFrame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -186, 1, -79)
ContentArea.Position = UDim2.fromOffset(178, 71)
ContentArea.BackgroundTransparency = 1
ContentArea.ScrollBarThickness = 3
ContentArea.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
ContentArea.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentArea.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentArea.ZIndex = 3
ContentArea.Parent = MainFrame

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 14)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = ContentArea

-- Header Row with Label + Small SearchBar
local HeaderRow = Instance.new("Frame")
HeaderRow.Name = "HeaderRow"
HeaderRow.Size = UDim2.new(1, -6, 0, 28)
HeaderRow.BackgroundTransparency = 1
HeaderRow.LayoutOrder = 1
HeaderRow.ZIndex = 4
HeaderRow.Parent = ContentArea

local SectionLabel = Instance.new("TextLabel")
SectionLabel.Size = UDim2.new(1, -196, 1, 0)
SectionLabel.Position = UDim2.fromOffset(0, 0)
SectionLabel.BackgroundTransparency = 1
SectionLabel.Text = "AVAILABLE GAMES  —  " .. tostring(#Config.Games) .. " READY"
SectionLabel.TextColor3 = Color3.fromRGB(220, 220, 226)
SectionLabel.TextSize = 11
SectionLabel.Font = Enum.Font.GothamBold
SectionLabel.TextXAlignment = Enum.TextXAlignment.Left
SectionLabel.TextTruncate = Enum.TextTruncate.AtEnd
SectionLabel.ZIndex = 4
SectionLabel.Parent = HeaderRow

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.Size = UDim2.fromOffset(186, 26)
SearchBox.Position = UDim2.new(1, -186, 0.5, -13)
SearchBox.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
SearchBox.BackgroundTransparency = 0.15
SearchBox.BorderSizePixel = 0
SearchBox.PlaceholderText = "Search game..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 138)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBox.TextSize = 11
SearchBox.Font = Enum.Font.GothamMedium
SearchBox.ClearTextOnFocus = false
SearchBox.ZIndex = 5
SearchBox.Parent = HeaderRow
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 7)

local GridHolder = Instance.new("Frame")
GridHolder.Size = UDim2.new(1, -6, 0, 0)
GridHolder.AutomaticSize = Enum.AutomaticSize.Y
GridHolder.BackgroundTransparency = 1
GridHolder.LayoutOrder = 2
GridHolder.ZIndex = 4
GridHolder.Parent = ContentArea

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.49, 0, 0, 156)
GridLayout.CellPadding = UDim2.fromOffset(12, 12)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = GridHolder

local builtCards = {}

-- Build Monochrome Editorial Cards
for i, gameInfo in ipairs(Config.Games) do
	local isCurrentGame = isGameMatch(gameInfo)

	local Card = Instance.new("Frame")
	Card.Name = gameInfo.Name
	Card.BackgroundColor3 = Color3.fromRGB(18, 18, 21)
	Card.BackgroundTransparency = 0.14
	Card.BorderSizePixel = 0
	Card.LayoutOrder = i
	Card.ClipsDescendants = true
	Card.ZIndex = 5
	Card.Parent = GridHolder
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 12)

	local assetSlug = gameInfo.PlaceId and tostring(gameInfo.PlaceId) or ("name_" .. tostring(i))
	local Icon = Instance.new("ImageLabel")
	Icon.Size = UDim2.fromOffset(50, 50)
	Icon.Position = UDim2.fromOffset(14, 14)
	Icon.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
	Icon.Image = ""
	Icon.ScaleType = Enum.ScaleType.Crop
	Icon.ZIndex = 6
	Icon.Parent = Card
	Instance.new("UICorner", Icon).CornerRadius = UDim.new(0, 10)
	applyImage(Icon, gameInfo.IconUrl, "game_" .. assetSlug .. ".jpeg", Config.LogoUrl)

	local GameTitle = Instance.new("TextLabel")
	GameTitle.Size = UDim2.new(1, -82, 0, 24)
	GameTitle.Position = UDim2.fromOffset(74, 14)
	GameTitle.BackgroundTransparency = 1
	GameTitle.Text = gameInfo.Name
	GameTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	GameTitle.TextSize = 15
	GameTitle.Font = Enum.Font.GothamBold
	GameTitle.TextXAlignment = Enum.TextXAlignment.Left
	GameTitle.TextTruncate = Enum.TextTruncate.AtEnd
	GameTitle.ZIndex = 6
	GameTitle.Parent = Card

	local idLabel = gameInfo.PlaceId and ("ID " .. tostring(gameInfo.PlaceId)) or "NAME MATCH"
	local statusText = isCurrentGame and (idLabel .. "  •  ACTIVE MATCH") or (idLabel .. "  •  AVAILABLE")

	local PlaceTag = Instance.new("TextLabel")
	PlaceTag.Size = UDim2.new(1, -82, 0, 18)
	PlaceTag.Position = UDim2.fromOffset(74, 39)
	PlaceTag.BackgroundTransparency = 1
	PlaceTag.Text = statusText
	PlaceTag.TextColor3 = isCurrentGame and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(178, 178, 186)
	PlaceTag.TextSize = 11
	PlaceTag.Font = Enum.Font.GothamMedium
	PlaceTag.TextXAlignment = Enum.TextXAlignment.Left
	PlaceTag.TextTruncate = Enum.TextTruncate.AtEnd
	PlaceTag.ZIndex = 6
	PlaceTag.Parent = Card

	local RunButton = Instance.new("TextButton")
	RunButton.Size = UDim2.new(1, -28, 0, 38)
	RunButton.Position = UDim2.new(0, 14, 1, -52)
	RunButton.BackgroundColor3 = isCurrentGame and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(24, 24, 28)
	RunButton.BackgroundTransparency = isCurrentGame and 0 or 0.12
	RunButton.BorderSizePixel = 0
	RunButton.Text = "RUN"
	RunButton.TextColor3 = isCurrentGame and Color3.fromRGB(10, 10, 12) or Color3.fromRGB(255, 255, 255)
	RunButton.TextSize = 13
	RunButton.Font = Enum.Font.GothamBold
	RunButton.AutoButtonColor = true
	RunButton.ZIndex = 6
	RunButton.Parent = Card
	Instance.new("UICorner", RunButton).CornerRadius = UDim.new(0, 8)

	RunButton.MouseButton1Click:Connect(function()
		executeGameScript(gameInfo, RunButton, false)
	end)

	table.insert(builtCards, {
		Frame = Card,
		SearchHaystack = string.lower(tostring(gameInfo.Name) .. " " .. tostring(gameInfo.PlaceId or "")),
	})
end

local function applyGameFilter()
	local query = string.lower(string.match(SearchBox.Text, "^%s*(.-)%s*$") or "")
	local visibleCount = 0

	for _, entry in ipairs(builtCards) do
		local matches = (query == "") or (string.find(entry.SearchHaystack, query, 1, true) ~= nil)
		entry.Frame.Visible = matches
		if matches then
			visibleCount += 1
		end
	end

	SectionLabel.Text = "AVAILABLE GAMES  —  " .. tostring(visibleCount) .. " READY"
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(applyGameFilter)

-- Draggable helper (Touch + Mouse)
local function makeDraggable(targetFrame, onTap)
	local dragging = false
	local activeInput = nil
	local dragStart = nil
	local startPos = nil
	local movedDistance = 0
	local TAP_THRESHOLD = 6

	targetFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if not dragging then
				dragging = true
				activeInput = input
				dragStart = input.Position
				startPos = targetFrame.Position
				movedDistance = 0
			end
		end
	end)

	targetFrame.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			activeInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput and dragStart and startPos then
			local delta = input.Position - dragStart
			movedDistance = math.max(movedDistance, delta.Magnitude)
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then
			local wasTap = movedDistance <= TAP_THRESHOLD
			dragging = false
			activeInput = nil
			if wasTap and typeof(onTap) == "function" then
				onTap()
			end
		end
	end)
end

-- Draggable Floating Toggle Button
local FloatingToggle = Instance.new("ImageButton")
FloatingToggle.Name = "FloatingToggle"
FloatingToggle.Size = UDim2.fromOffset(54, 54)
FloatingToggle.Position = UDim2.new(0, 20, 0.5, -27)
FloatingToggle.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
FloatingToggle.BorderSizePixel = 0
FloatingToggle.Image = ""
FloatingToggle.ScaleType = Enum.ScaleType.Crop
FloatingToggle.AutoButtonColor = false
FloatingToggle.Active = true
FloatingToggle.ZIndex = 20
FloatingToggle.Parent = ScreenGui
Instance.new("UICorner", FloatingToggle).CornerRadius = UDim.new(0, 14)

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(255, 255, 255)
ToggleStroke.Transparency = 0.2
ToggleStroke.Thickness = 1.5
ToggleStroke.Parent = FloatingToggle

-- Apply logo, background, and panel toggle icon
applyImage(BrandLogo, Config.LogoUrl, "kerr_hub_logo.jpeg", Config.LogoUrl)
applyImage(FloatingToggle, Config.LogoUrl, "kerr_hub_logo.jpeg", Config.LogoUrl)
applyImage(BackgroundImage, Config.BackgroundUrl, "kerr_hub_bg.jpeg", Config.BackgroundUrl)

local function setHubVisible(state)
	MainFrame.Visible = state
	local targetTransp = state and 0.2 or 0.75
	TweenService:Create(ToggleStroke, TweenInfo.new(0.18), { Transparency = targetTransp }):Play()
end

CloseButton.MouseButton1Click:Connect(function()
	setHubVisible(false)
end)

makeDraggable(MainFrame, nil)
makeDraggable(FloatingToggle, function()
	setHubVisible(not MainFrame.Visible)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
		setHubVisible(not MainFrame.Visible)
	end
end)

-- Play loading screen synced to audio length, then open hub (and stop audio on close)
task.spawn(function()
	playAudioSyncedLoading(Config.HubName, Config.Subtitle, "Getting the hub ready", "Syncing with audio")
	setHubVisible(true)
end)
