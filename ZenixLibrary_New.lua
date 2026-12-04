local ThemeColors = {
	DeepBlack = Color3.fromRGB(0, 0, 0),
	DarkPanel = Color3.fromRGB(10, 10, 10),
	ButtonNormal = Color3.fromRGB(16, 16, 16),
	ButtonHover = Color3.fromRGB(46, 46, 46),
	ButtonPress = Color3.fromRGB(8, 8, 8),
	MidGray = Color3.fromRGB(120, 120, 120),
	LightGray = Color3.fromRGB(200, 200, 200),
	PureWhite = Color3.fromRGB(255, 255, 255),
	SoftWhite = Color3.fromRGB(235, 235, 235),
	Gold = Color3.fromRGB(200, 160, 0),
	GoldDark = Color3.fromRGB(120, 90, 0),
	GoldLight = Color3.fromRGB(230, 200, 100),
}

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local ZenixFonts = {
    { Name = "Goldman", Id = 115884882777577 },
    { Name = "Eater", Id = 12187372382 },
    { Name = "Rye", Id = 12187372175 },
    { Name = "Caesar Dressing", Id = 12187368843 },
    { Name = "Blaka", Id = 12187365104 },
    { Name = "Finger Paint", Id = 12187375716 },
    { Name = "Pacifico", Id = 12187367362 },
    { Name = "Akronim", Id = 12187368317 },
    { Name = "Lobster", Id = 8836875837 },
    { Name = "Rubik Wet Paint", Id = 12187369046 },
    { Name = "Frijole", Id = 12187375194 },
    { Name = "Audiowide", Id = 12187360881 },
    { Name = "Sedgwick Ave Display", Id = 12187376357 },
    { Name = "Nosifer", Id = 12187377325 },
    { Name = "Irish Grover", Id = 12187376910 },
    { Name = "Bungee Shade", Id = 12187367666 },
    { Name = "Great Vibes", Id = 12187375958 },
    { Name = "Nothing You Could Do", Id = 12187367901 },
    { Name = "Monoton", Id = 12187374098 },
    { Name = "Londrina Solid", Id = 113086061264643 },
    { Name = "Italianno", Id = 12187374273 },
    { Name = "Bungee Inline", Id = 12187370000 },
    { Name = "Silkscreen", Id = 12187371840 },
    { Name = "Dancing Script", Id = 8764312106 },
}
local CurrentFont = ZenixFonts[1]
local UIFontFace = Font.new("rbxassetid://115884882777577")
local activeGradients = {}
local function SafeInsert(tbl, val) pcall(function() if type(tbl) == "table" then table.insert(tbl, val) end end) end
local function SafeCall(fn, ...) local ok, r1, r2, r3 = pcall(fn, ...) if ok then return r1, r2, r3 end return nil end
local function SafeSpawn(fn) task.spawn(function() pcall(fn) end) end
local function SafeDelay(d, fn) task.delay(d, function() pcall(fn) end) end
local function SafeConnect(sig, fn) local ok, conn = pcall(function() return sig:Connect(function(...) local cok, cerr = pcall(fn, ...) end) end) if ok then return conn end return nil end

local function Tween(obj, props, time, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function ApplyMetallicBorder(parentElement, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = ThemeColors.PureWhite
	stroke.Thickness = (thickness or 2.5) * 0.7
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = parentElement
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ThemeColors.PureWhite),
		ColorSequenceKeypoint.new(0.25, ThemeColors.MidGray),
		ColorSequenceKeypoint.new(0.5, ThemeColors.DeepBlack),
		ColorSequenceKeypoint.new(0.75, ThemeColors.MidGray),
		ColorSequenceKeypoint.new(1, ThemeColors.PureWhite)
	})
	gradient.Rotation = math.random(0, 359)
	gradient.Parent = stroke
	SafeInsert(activeGradients, gradient)
	return stroke, gradient
end

local function ApplyGoldBorder(parentElement, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = ThemeColors.Gold
	stroke.Thickness = thickness or 2.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = parentElement
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ThemeColors.GoldLight),
		ColorSequenceKeypoint.new(0.25, ThemeColors.Gold),
		ColorSequenceKeypoint.new(0.5, ThemeColors.GoldDark),
		ColorSequenceKeypoint.new(0.75, ThemeColors.Gold),
		ColorSequenceKeypoint.new(1, ThemeColors.GoldLight)
	})
	gradient.Rotation = math.random(0, 359)
	gradient.Parent = stroke
	SafeInsert(activeGradients, gradient)
	return stroke, gradient
end

SafeConnect(RunService.RenderStepped, function(dt)
	for i = #activeGradients, 1, -1 do
		local gradient = activeGradients[i]
		if gradient and gradient.Parent then
			gradient.Rotation = (gradient.Rotation + (100 * dt)) % 360
		else
			table.remove(activeGradients, i)
		end
	end
end)

local Player = Players.LocalPlayer
if not Player then
	Players.PlayerAdded:Wait()
	Player = Players.LocalPlayer
end
local playerGui = Player:WaitForChild("PlayerGui")
local MainHubFrame, ScreenGuiHub
local ZenixRefreshFontMenuSelection = nil
local ZenixApplyEnglishLayout = nil
local ZenixGothamCached = nil
local function ZenixGetGotham()
    if ZenixGothamCached then return ZenixGothamCached end
    local ok, f = pcall(function() return Font.fromName("Gotham", Enum.FontWeight.Regular) end)
    if ok and f then ZenixGothamCached = f else local ok2, f2 = pcall(function() return Font.new("Gotham") end) if ok2 and f2 then ZenixGothamCached = f2 else ZenixGothamCached = UIFontFace end end
    return ZenixGothamCached
end
local function ZenixHasArabic(s)
    if type(s) ~= "string" or s == "" then return false end
    local clean = string.gsub(s, "<[^>]+>", "")
    for _, cp in utf8.codes(clean) do
        if (cp >= 1536 and cp <= 1791) or (cp >= 65136 and cp <= 65279) or (cp >= 64336 and cp <= 65023) then return true end
    end
    return false
end
local function ZenixFontForText(txt)
    if ZenixHasArabic(txt) then return ZenixGetGotham() end
    return Font.new("rbxassetid://" .. tostring(CurrentFont.Id))
end
local function ZenixRefreshFonts()
    if not ScreenGuiHub then return end
    pcall(function()
        for _, obj in ipairs(ScreenGuiHub:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                pcall(function()
                    if obj:GetAttribute("ZenixFontPreview") then return end
                    local raw = obj.Text or ""
                    local probe = raw
                    if obj:IsA("TextBox") and probe == "" then probe = obj.PlaceholderText or "" end
                    if obj.RichText and string.find(raw, "<font") then
                        local clean = string.gsub(raw, "<[^>]+>", "")
                        if ZenixHasArabic(clean) then
                            local stripped = string.gsub(raw, "<font[^>]*>", "")
                            stripped = string.gsub(stripped, "</font>", "")
                            obj.Text = stripped
                        else
                            local t1 = string.gsub(raw, 'family="%d+"', 'family="' .. tostring(CurrentFont.Id) .. '"')
                            t1 = string.gsub(t1, "family='%d+'", "family='" .. tostring(CurrentFont.Id) .. "'")
                            obj.Text = t1
                        end
                        raw = obj.Text
                        probe = string.gsub(raw, "<[^>]+>", "")
                    end
                    obj.FontFace = ZenixFontForText(probe)
                end)
            end
        end
    end)
end
local function ZenixSetFont(nameOrId)
    local found = nil
    if type(nameOrId) == "number" then for _, f in ipairs(ZenixFonts) do if f.Id == nameOrId then found = f break end end
    elseif type(nameOrId) == "string" then local low = string.lower(nameOrId) for _, f in ipairs(ZenixFonts) do if string.lower(f.Name) == low or tostring(f.Id) == nameOrId then found = f break end end
    elseif type(nameOrId) == "table" then found = nameOrId end
    if not found then return false end
    CurrentFont = found
    UIFontFace = Font.new("rbxassetid://" .. tostring(found.Id))
    ZenixRefreshFonts()
    if ZenixRefreshFontMenuSelection then pcall(ZenixRefreshFontMenuSelection) end
    return true
end
if playerGui:FindFirstChild("ZenixDarkJoker_Final_Version") then
	playerGui.ZenixDarkJoker_Final_Version:Destroy()
end

local redzlib = {
	Themes = {
		Dark = {
			["Color Hub 1"] = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 0, 0)),
				ColorSequenceKeypoint.new(0.50, Color3.fromRGB(15, 15, 15)),
				ColorSequenceKeypoint.new(1.00, Color3.fromRGB(30, 30, 30))
			}),
			["Color Hub 2"] = Color3.fromRGB(0, 0, 0),
			["Color Stroke"] = Color3.fromRGB(255, 255, 255),
			["Color Theme"] = Color3.fromRGB(0, 0, 0),
			["Color Text"] = Color3.fromRGB(255, 255, 255),
			["Color Dark Text"] = Color3.fromRGB(200, 200, 200),
			["Color Button"] = Color3.fromRGB(22, 22, 22),
			["Color TextBox"] = Color3.fromRGB(28, 28, 28)
		}
	},
	Info = { Version = "2.0.0" },
	Save = { UISize = { 490, 360 }, TabSize = 160, Theme = "Dark" }
}

local ViewportSize = workspace.CurrentCamera.ViewportSize
local function DetectDevice()
	local touch = UserInputService.TouchEnabled
	local keyboard = UserInputService.KeyboardEnabled
	if touch and not keyboard then
		if ViewportSize.X < 750 then
			return "Phone"
		else
			return "Tablet"
		end
	end
	if touch and ViewportSize.X >= 900 and ViewportSize.Y >= 600 and not keyboard then
		return "Tablet"
	end
	return "Desktop"
end
local DeviceType = DetectDevice()
local UIScale
local HUB_W, HUB_H
local DEFAULT_TAB_SIZE
if DeviceType == "Phone" then
	UIScale = 1
	HUB_W = 305
	HUB_H = 250
	DEFAULT_TAB_SIZE = 160
elseif DeviceType == "Tablet" then
	UIScale = 1
	HUB_W = 535
	HUB_H = 350
	DEFAULT_TAB_SIZE = 160
else
	UIScale = ViewportSize.Y / 450
	HUB_W = 495
	HUB_H = 360
	DEFAULT_TAB_SIZE = 160
end
redzlib.Save.TabSize = DEFAULT_TAB_SIZE
redzlib.Save.UISize = { HUB_W, HUB_H }
redzlib.Device = DeviceType

local Theme = redzlib.Themes[redzlib.Save.Theme]

local function SetProps(Instance, Props)
	if Props then
		for prop, value in Props do
			Instance[prop] = value
		end
	end
	return Instance
end
local function SetChildren(Instance, Children)
	if Children then
		for _, Child in Children do
			Child.Parent = Instance
		end
	end
	return Instance
end
local function Create(Class, ...)
	local args = { ... }
	local new = Instance.new(Class)
	if type(args[1]) == "table" then
		SetProps(new, args[1])
		SetChildren(new, args[2])
	elseif typeof(args[1]) == "Instance" then
		new.Parent = args[1]
		SetProps(new, args[2])
		SetChildren(new, args[3])
	end
	return new
end

local WindowDraggingBlocked = false
local function MakeDrag(handle, target)
	target = target or handle
	local dragging = false
	local dragInput, dragStart, startPos
	SafeConnect(handle.InputBegan, function(input)
		if WindowDraggingBlocked then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			SafeConnect(input.Changed, function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	SafeConnect(handle.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	SafeConnect(UserInputService.InputChanged, function(input)
		if WindowDraggingBlocked then dragging = false return end
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + (delta.X / UIScale), startPos.Y.Scale, startPos.Y.Offset + (delta.Y / UIScale))
		end
	end)
	return handle
end

local function StyleInteractive(frame)
	frame.BackgroundColor3 = ThemeColors.ButtonNormal
	if frame:IsA("GuiButton") then frame.AutoButtonColor = false end
	local hovering = false
	SafeConnect(frame.MouseEnter, function()
		hovering = true
		Tween(frame, { BackgroundColor3 = ThemeColors.ButtonHover }, 0.16)
	end)
	SafeConnect(frame.MouseLeave, function()
		hovering = false
		Tween(frame, { BackgroundColor3 = ThemeColors.ButtonNormal }, 0.16)
	end)
	if frame:IsA("GuiButton") then
		SafeConnect(frame.MouseButton1Down, function() Tween(frame, { BackgroundColor3 = ThemeColors.ButtonPress }, 0.08) end)
		SafeConnect(frame.MouseButton1Up, function() Tween(frame, { BackgroundColor3 = hovering and ThemeColors.ButtonHover or ThemeColors.ButtonNormal }, 0.12) end)
	end
end

redzlib.Elements = {}
redzlib.Elements["Corner"] = function(parent, CornerRadius)
	return Create("UICorner", parent, { CornerRadius = CornerRadius or UDim.new(0, 15) })
end
redzlib.Elements["Gradient"] = function(parent, props)
	return Create("UIGradient", parent, { Color = Theme["Color Hub 1"] })
end

local function CreateTween(config)
	local tween = TweenService:Create(config[1], TweenInfo.new(config[4] or 0.5, Enum.EasingStyle.Quint), { [config[2]] = config[3] })
	tween:Play()
	if config[5] then tween.Completed:Wait() end
	return tween
end

local function GetWorkspaceLanguageText()
	local ws = workspace
	local target = nil
	local direct = ws:FindFirstChild("Zenix dark joker language key")
	if direct then target = direct end
	if not target then
		for _, child in ipairs(ws:GetChildren()) do
			local n = string.lower(child.Name)
			if n == "zenix dark joker language key" or (string.find(n, "zenix") and string.find(n, "language") and string.find(n, "key")) then
				target = child
				break
			end
		end
	end
	if not target then return nil end
	if target:IsA("StringValue") then return target.Value end
	if target:IsA("TextLabel") or target:IsA("TextBox") or target:IsA("TextButton") then return target.Text end
	for _, child in ipairs(target:GetDescendants()) do
		if child:IsA("StringValue") then return child.Value end
		if child:IsA("TextLabel") or child:IsA("TextBox") then return child.Text end
	end
	local attr = nil
	pcall(function() attr = target:GetAttribute("Language") or target:GetAttribute("Value") or target:GetAttribute("Text") end)
	if type(attr) == "string" then return attr end
	return target.Name
end

local function DetectLanguageFromText(txt)
	if type(txt) ~= "string" then return "ar" end
	local low = string.lower(txt)
	if string.find(low, "arab") or string.find(txt, "عربي") or string.find(txt, "عربى") or string.find(low, "arabic") then
		return "ar"
	end
	if string.find(low, "eng") or string.find(low, "english") then
		return "en"
	end
	return "ar"
end

local function SetWorkspaceLanguage(code)
	local val = (code == "ar") and "Arabic" or "English"
	local ok, _ = pcall(function()
		local target = workspace:FindFirstChild("Zenix dark joker language key")
		if target and target:IsA("StringValue") then
			target.Value = val
			return
		end
		if target then
			for _, child in ipairs(target:GetDescendants()) do
				if child:IsA("StringValue") then
					child.Value = val
					return
				end
			end
			pcall(function() target:SetAttribute("Language", val) end)
			return
		end
		local sv = Instance.new("StringValue")
		sv.Name = "Zenix dark joker language key"
		sv.Value = val
		sv.Parent = workspace
	end)
	return ok
end

local currentLang = "ar"
do
	local t = GetWorkspaceLanguageText()
	if t then currentLang = DetectLanguageFromText(t) end
end
redzlib.Save.TabSize = DEFAULT_TAB_SIZE

local Languages = {
	ar = {
		code = "ar",
		dict = {
			notifyTitle = "رسالة المطور",
			welcome1 = "نورت السكربت يا غالي",
			welcome2 = "أنت الآن تستخدم سكربت Zenix Dark Joker",
			langChanged = "تم تغيير اللغة",
			emptyTab = "التاب فاضي",
			fontMenuTitle = "اختر الخط",
			closeQuestion = "هل تريد إغلاق السكربت؟",
			yes = "نعم",
			no = "لا",
			langMenuTitle = "اختر اللغة",
			placeholderWrite = "اكتب هنا...",
			defButton = "زر",
			defToggle = "مفتاح",
			defSlider = "شريط",
			defTextBox = "مربع نص",
			defDropdown = "قائمة منسدلة",
			copied = "تم النسخ",
			copyTikTok = "تم نسخ رابط التيك توك",
			copyDiscord = "تم نسخ الديسكورد",
		}
	},
	en = {
		code = "en",
		dict = {
			notifyTitle = "Developer Message",
			welcome1 = "Welcome! Enjoy the script",
			welcome2 = "You are now using the Zenix Dark Joker script",
			langChanged = "Language changed",
			emptyTab = "Empty tap",
			fontMenuTitle = "Choose line",
			closeQuestion = "Do you want to close the script?",
			yes = "Yes",
			no = "No",
			langMenuTitle = "Select Language",
			placeholderWrite = "Type here...",
			defButton = "Button",
			defToggle = "Toggle",
			defSlider = "Slider",
			defTextBox = "Text Box",
			defDropdown = "Dropdown",
			copied = "Copied",
			copyTikTok = "TikTok link copied",
			copyDiscord = "Discord copied",
		}
	},
}

local function D() return Languages[currentLang].dict end
local localizationTargets = {}
local refreshLangMenuSelection = nil

local function ResolveBilingual(primary, translationParam)
	local ar = ""
	local en = ""
	if type(primary) == "table" then
		ar = primary.ar or primary.Arabic or primary[1] or ""
		en = primary.en or primary.English or primary[2] or ""
	elseif type(primary) == "string" then
		ar = primary
	end
	if translationParam ~= nil then
		if type(translationParam) == "string" then
			en = translationParam
		elseif type(translationParam) == "table" then
			if translationParam.en ~= nil then en = translationParam.en end
			if translationParam.English ~= nil then en = translationParam.English end
			if translationParam[2] ~= nil and type(translationParam[2]) == "string" then en = translationParam[2] end
			if (ar == "" or ar == nil) and translationParam.ar ~= nil then ar = translationParam.ar end
			if translationParam[1] ~= nil and ar == "" and type(translationParam[1]) == "string" then ar = translationParam[1] end
		end
	end
	if ar == nil then ar = "" end
	if en == nil then en = "" end
	if en == "" and ar ~= "" then en = ar end
	if ar == "" and en ~= "" then ar = en end
	return { ar = tostring(ar), en = tostring(en) }
end

local function ZenixStripDecor(s)
	if type(s) ~= "string" then return "" end
	local t = s
	t = t:gsub("•", "")
	t = t:gsub("﴿", "")
	t = t:gsub("﴾", "")
	t = t:gsub("ـ", "")
	t = t:gsub("​", "")
	t = t:gsub("‌", "")
	t = t:gsub("‏", "")
	t = t:gsub("^عنوان%-%s*", "")
	t = t:gsub("^%s+", "")
	t = t:gsub("%s+$", "")
	return t
end

local function BindBilingual(label, bilingual, keepPlace)
	if not label or not bilingual then return end
	local function update()
		if not label.Parent and label.Parent ~= nil then return end
		if currentLang == "ar" then
			label.Text = bilingual.ar or ""
		else
			label.Text = bilingual.en or ""
		end
		if label:GetAttribute("AlignByLang") then
			if currentLang == "ar" then
				label.TextXAlignment = Enum.TextXAlignment.Right
			else
				label.TextXAlignment = Enum.TextXAlignment.Left
			end
		end
		if keepPlace then
			label.Visible = true
		else
			if (bilingual.ar or "") == "" and (bilingual.en or "") == "" then
				label.Visible = false
			else
				label.Visible = true
			end
		end
	end
	update()
	SafeInsert(localizationTargets, update)
	return update
end

local function getTranslationText(translation)
	if type(translation) == "string" then return translation end
	if type(translation) == "table" then
		local text = translation[currentLang] or translation.ar or translation.en
		if type(text) == "string" then return text end
	end
	return nil
end
local function registerTranslation(label, titleText, translation)
	if not translation then return end
	local bi = ResolveBilingual(titleText, translation)
	BindBilingual(label, bi, true)
end

local function ApplyLanguage(code)
	if not Languages[code] then return end
	currentLang = code
	for _, fn in ipairs(localizationTargets) do
		pcall(fn)
	end
	if refreshLangMenuSelection then refreshLangMenuSelection() end
	if ZenixApplyEnglishLayout then pcall(ZenixApplyEnglishLayout) end
	pcall(ZenixRefreshFonts)
end

SafeSpawn(function()
	task.wait(1)
	local function check()
		local t = GetWorkspaceLanguageText()
		if t then
			local lang = DetectLanguageFromText(t)
			if lang ~= currentLang then ApplyLanguage(lang) end
		end
	end
	local obj = workspace:FindFirstChild("Zenix dark joker language key")
	if obj and obj:IsA("StringValue") then
		SafeConnect(obj.Changed, function() check() end)
	end
	SafeConnect(workspace.ChildAdded, function(child)
		local n = string.lower(child.Name)
		if n == "zenix dark joker language key" or (string.find(n, "zenix") and string.find(n, "language")) then
			task.wait(0.2)
			check()
			if child:IsA("StringValue") then SafeConnect(child.Changed, function() check() end) end
		end
	end)
	while true do
		task.wait(2)
		pcall(check)
	end
end)

redzlib.Icons = {
	["abbr-api"] = "rbxthumb://type=Asset&id=135442589868056&w=420&h=420",
	["abbr-ml"] = "rbxthumb://type=Asset&id=137903102602332&w=420&h=420",
	["abbr-ql"] = "rbxthumb://type=Asset&id=110049046211149&w=420&h=420",
	["abbr-sql"] = "rbxthumb://type=Asset&id=103476362200814&w=420&h=420",
	["abbr-zip"] = "rbxthumb://type=Asset&id=120035177960621&w=420&h=420",
	["alarm"] = "rbxthumb://type=Asset&id=103714651740365&w=420&h=420",
	["alarm-fill"] = "rbxthumb://type=Asset&id=134908962222196&w=420&h=420",
	["almost-equal"] = "rbxthumb://type=Asset&id=137719956647405&w=420&h=420",
	["antenna-signal"] = "rbxthumb://type=Asset&id=104559571857549&w=420&h=420",
	["aperture"] = "rbxthumb://type=Asset&id=71507557113696&w=420&h=420",
	["archive"] = "rbxthumb://type=Asset&id=138648712889342&w=420&h=420",
	["arrow-chevron-down"] = "rbxthumb://type=Asset&id=90698670707878&w=420&h=420",
	["arrow-chevron-left"] = "rbxthumb://type=Asset&id=97609998912425&w=420&h=420",
	["arrow-chevron-right"] = "rbxthumb://type=Asset&id=108948582252594&w=420&h=420",
	["arrow-chevron-up"] = "rbxthumb://type=Asset&id=115419992736798&w=420&h=420",
	["arrow-down"] = "rbxthumb://type=Asset&id=123939608472713&w=420&h=420",
	["arrow-down-from-line"] = "rbxthumb://type=Asset&id=99325768084725&w=420&h=420",
	["arrow-down-left"] = "rbxthumb://type=Asset&id=121587236109837&w=420&h=420",
	["arrow-down-right"] = "rbxthumb://type=Asset&id=115685270562753&w=420&h=420",
	["arrow-down-to-line"] = "rbxthumb://type=Asset&id=135415490774542&w=420&h=420",
	["arrow-down-to-square"] = "rbxthumb://type=Asset&id=120848266158193&w=420&h=420",
	["arrow-left"] = "rbxthumb://type=Asset&id=88189557452621&w=420&h=420",
	["arrow-left-from-line"] = "rbxthumb://type=Asset&id=116154200261474&w=420&h=420",
	["arrow-left-to-line"] = "rbxthumb://type=Asset&id=105416504042116&w=420&h=420",
	["arrow-right"] = "rbxthumb://type=Asset&id=95123964581528&w=420&h=420",
	["arrow-right-arrow-left"] = "rbxthumb://type=Asset&id=95237050232611&w=420&h=420",
	["arrow-right-from-line"] = "rbxthumb://type=Asset&id=73250388679868&w=420&h=420",
	["arrow-right-from-square"] = "rbxthumb://type=Asset&id=138630384007334&w=420&h=420",
	["arrow-right-to-line"] = "rbxthumb://type=Asset&id=101169643700290&w=420&h=420",
	["arrow-right-to-square"] = "rbxthumb://type=Asset&id=84589002276353&w=420&h=420",
	["arrow-rotate-left"] = "rbxthumb://type=Asset&id=74661102290864&w=420&h=420",
	["arrow-rotate-left-number-5"] = "rbxthumb://type=Asset&id=128917736449941&w=420&h=420",
	["arrow-rotate-right"] = "rbxthumb://type=Asset&id=127787397790437&w=420&h=420",
	["arrow-rotate-right-number-5"] = "rbxthumb://type=Asset&id=86653279618055&w=420&h=420",
	["arrow-shape-down"] = "rbxthumb://type=Asset&id=72218786566992&w=420&h=420",
	["arrow-shape-down-from-line"] = "rbxthumb://type=Asset&id=86427289862341&w=420&h=420",
	["arrow-shape-down-to-line"] = "rbxthumb://type=Asset&id=91327159930160&w=420&h=420",
	["arrow-shape-left"] = "rbxthumb://type=Asset&id=89941924562574&w=420&h=420",
	["arrow-shape-left-from-line"] = "rbxthumb://type=Asset&id=108670324374670&w=420&h=420",
	["arrow-shape-left-to-line"] = "rbxthumb://type=Asset&id=109558157057198&w=420&h=420",
	["arrow-shape-right"] = "rbxthumb://type=Asset&id=100458021003226&w=420&h=420",
	["arrow-shape-right-from-line"] = "rbxthumb://type=Asset&id=84964570689486&w=420&h=420",
	["arrow-shape-right-to-line"] = "rbxthumb://type=Asset&id=115960328054212&w=420&h=420",
	["arrow-shape-turn-up-left"] = "rbxthumb://type=Asset&id=132996249289474&w=420&h=420",
	["arrow-shape-turn-up-right"] = "rbxthumb://type=Asset&id=119618287119462&w=420&h=420",
	["arrow-shape-up"] = "rbxthumb://type=Asset&id=124602193050386&w=420&h=420",
	["arrow-shape-up-from-line"] = "rbxthumb://type=Asset&id=117424691508865&w=420&h=420",
	["arrow-shape-up-to-line"] = "rbxthumb://type=Asset&id=96133419760114&w=420&h=420",
	["arrow-up"] = "rbxthumb://type=Asset&id=100806733672183&w=420&h=420",
	["arrow-up-arrow-down"] = "rbxthumb://type=Asset&id=140168473463286&w=420&h=420",
	["arrow-up-from-line"] = "rbxthumb://type=Asset&id=95503719226933&w=420&h=420",
	["arrow-up-from-square"] = "rbxthumb://type=Asset&id=72403202160720&w=420&h=420",
	["arrow-up-from-square-slash"] = "rbxthumb://type=Asset&id=108335176349985&w=420&h=420",
	["arrow-up-left"] = "rbxthumb://type=Asset&id=134676894387453&w=420&h=420",
	["arrow-up-right"] = "rbxthumb://type=Asset&id=107224539026693&w=420&h=420",
	["arrow-up-right-from-square"] = "rbxthumb://type=Asset&id=92937384604050&w=420&h=420",
	["arrow-up-to-line"] = "rbxthumb://type=Asset&id=110555587066032&w=420&h=420",
	["arrow-uturn-ccw-down"] = "rbxthumb://type=Asset&id=105699476132562&w=420&h=420",
	["arrow-uturn-ccw-left"] = "rbxthumb://type=Asset&id=115664707371307&w=420&h=420",
	["arrow-uturn-ccw-right"] = "rbxthumb://type=Asset&id=126380726894011&w=420&h=420",
	["arrow-uturn-cw-down"] = "rbxthumb://type=Asset&id=134787361730075&w=420&h=420",
	["arrow-uturn-cw-left"] = "rbxthumb://type=Asset&id=139071077829245&w=420&h=420",
	["arrow-uturn-cw-right"] = "rbxthumb://type=Asset&id=91889095232886&w=420&h=420",
	["arrows-3-rotate-left"] = "rbxthumb://type=Asset&id=137959578609474&w=420&h=420",
	["arrows-3-rotate-left-letter-a"] = "rbxthumb://type=Asset&id=120991923936761&w=420&h=420",
	["arrows-3-rotate-right"] = "rbxthumb://type=Asset&id=84915394441695&w=420&h=420",
	["arrows-expand"] = "rbxthumb://type=Asset&id=122410949695631&w=420&h=420",
	["arrows-expand-horizontal"] = "rbxthumb://type=Asset&id=133458600060285&w=420&h=420",
	["arrows-expand-vertical"] = "rbxthumb://type=Asset&id=126477345242638&w=420&h=420",
	["arrows-opposite-to-dots"] = "rbxthumb://type=Asset&id=109943465092674&w=420&h=420",
	["arrows-rotate-left"] = "rbxthumb://type=Asset&id=119636631750077&w=420&h=420",
	["arrows-rotate-left-slash"] = "rbxthumb://type=Asset&id=83953788137425&w=420&h=420",
	["arrows-rotate-right"] = "rbxthumb://type=Asset&id=71163834754608&w=420&h=420",
	["arrows-rotate-right-slash"] = "rbxthumb://type=Asset&id=71635699550719&w=420&h=420",
	["at"] = "rbxthumb://type=Asset&id=71604977143985&w=420&h=420",
	["backward-step"] = "rbxthumb://type=Asset&id=115416356295964&w=420&h=420",
	["backward-step-fill"] = "rbxthumb://type=Asset&id=73165472334476&w=420&h=420",
	["ban"] = "rbxthumb://type=Asset&id=81039427320809&w=420&h=420",
	["bars"] = "rbxthumb://type=Asset&id=78693767420779&w=420&h=420",
	["bars-ascending-align-center"] = "rbxthumb://type=Asset&id=84484070067864&w=420&h=420",
	["bars-ascending-align-left"] = "rbxthumb://type=Asset&id=139158749201798&w=420&h=420",
	["bars-ascending-align-left-arrow-down"] = "rbxthumb://type=Asset&id=128006052892634&w=420&h=420",
	["bars-ascending-align-left-arrow-up"] = "rbxthumb://type=Asset&id=96654587441659&w=420&h=420",
	["bars-ascending-align-right"] = "rbxthumb://type=Asset&id=123301249654664&w=420&h=420",
	["bars-descending-align-center"] = "rbxthumb://type=Asset&id=99351433688614&w=420&h=420",
	["bars-descending-align-left"] = "rbxthumb://type=Asset&id=118174229311920&w=420&h=420",
	["bars-descending-align-left-arrow-down"] = "rbxthumb://type=Asset&id=104541816646102&w=420&h=420",
	["bars-descending-align-left-arrow-up"] = "rbxthumb://type=Asset&id=115635127737647&w=420&h=420",
	["bars-descending-align-right"] = "rbxthumb://type=Asset&id=87267446493492&w=420&h=420",
	["bars-play"] = "rbxthumb://type=Asset&id=108518006095531&w=420&h=420",
	["bars-unaligned"] = "rbxthumb://type=Asset&id=100960781217209&w=420&h=420",
	["bell"] = "rbxthumb://type=Asset&id=78246583582436&w=420&h=420",
	["bell-dot"] = "rbxthumb://type=Asset&id=136008595824222&w=420&h=420",
	["bell-fill"] = "rbxthumb://type=Asset&id=86681986971272&w=420&h=420",
	["bell-slash"] = "rbxthumb://type=Asset&id=117431958262965&w=420&h=420",
	["binoculars"] = "rbxthumb://type=Asset&id=79600106885790&w=420&h=420",
	["bold"] = "rbxthumb://type=Asset&id=72536284189901&w=420&h=420",
	["book"] = "rbxthumb://type=Asset&id=81445376833998&w=420&h=420",
	["book-open"] = "rbxthumb://type=Asset&id=70499214384560&w=420&h=420",
	["bookmark"] = "rbxthumb://type=Asset&id=92062140569721&w=420&h=420",
	["bookmark-fill"] = "rbxthumb://type=Asset&id=102864828026385&w=420&h=420",
	["books"] = "rbxthumb://type=Asset&id=94122657588748&w=420&h=420",
	["box"] = "rbxthumb://type=Asset&id=75012424452065&w=420&h=420",
	["boxes-3"] = "rbxthumb://type=Asset&id=87626327475239&w=420&h=420",
	["branches-down"] = "rbxthumb://type=Asset&id=130945471079494&w=420&h=420",
	["branches-right"] = "rbxthumb://type=Asset&id=85923853676231&w=420&h=420",
	["branches-right-arrow-right"] = "rbxthumb://type=Asset&id=112215804244328&w=420&h=420",
	["briefcase"] = "rbxthumb://type=Asset&id=71551404712337&w=420&h=420",
	["briefcase-fill"] = "rbxthumb://type=Asset&id=85257920743453&w=420&h=420",
	["broadcast-signal"] = "rbxthumb://type=Asset&id=102816146091577&w=420&h=420",
	["broom-motion"] = "rbxthumb://type=Asset&id=76078843644229&w=420&h=420",
	["broom-motion-fill"] = "rbxthumb://type=Asset&id=124943679507818&w=420&h=420",
	["brush"] = "rbxthumb://type=Asset&id=107845488140370&w=420&h=420",
	["bucket"] = "rbxthumb://type=Asset&id=121417289879029&w=420&h=420",
	["bucket-paint"] = "rbxthumb://type=Asset&id=99596953231201&w=420&h=420",
	["bug"] = "rbxthumb://type=Asset&id=98670706168887&w=420&h=420",
	["bulb"] = "rbxthumb://type=Asset&id=93108336233221&w=420&h=420",
	["calculator"] = "rbxthumb://type=Asset&id=137475273962332&w=420&h=420",
	["calendar"] = "rbxthumb://type=Asset&id=116377708026056&w=420&h=420",
	["calendar-xmark"] = "rbxthumb://type=Asset&id=104770084996807&w=420&h=420",
	["camera"] = "rbxthumb://type=Asset&id=81803093224716&w=420&h=420",
	["car"] = "rbxthumb://type=Asset&id=120604577353177&w=420&h=420",
	["card-club"] = "rbxthumb://type=Asset&id=127117910964137&w=420&h=420",
	["card-diamond"] = "rbxthumb://type=Asset&id=80236056413008&w=420&h=420",
	["card-heart"] = "rbxthumb://type=Asset&id=120906275097794&w=420&h=420",
	["card-spade"] = "rbxthumb://type=Asset&id=115590808323293&w=420&h=420",
	["caret-down"] = "rbxthumb://type=Asset&id=79701968834514&w=420&h=420",
	["caret-left"] = "rbxthumb://type=Asset&id=89316921568167&w=420&h=420",
	["caret-right"] = "rbxthumb://type=Asset&id=139321289081149&w=420&h=420",
	["caret-up"] = "rbxthumb://type=Asset&id=83059411586095&w=420&h=420",
	["carets-expand-vertical"] = "rbxthumb://type=Asset&id=133896897248826&w=420&h=420",
	["chart-area-stacked"] = "rbxthumb://type=Asset&id=130180931327397&w=420&h=420",
	["chart-area-stacked-normalized"] = "rbxthumb://type=Asset&id=103830652069922&w=420&h=420",
	["chart-bar"] = "rbxthumb://type=Asset&id=135127077453879&w=420&h=420",
	["chart-bar-stacked"] = "rbxthumb://type=Asset&id=122493586521135&w=420&h=420",
	["chart-column"] = "rbxthumb://type=Asset&id=94234923490933&w=420&h=420",
	["chart-column-stacked"] = "rbxthumb://type=Asset&id=84907763465405&w=420&h=420",
	["chart-donut"] = "rbxthumb://type=Asset&id=70741662222470&w=420&h=420",
	["chart-line"] = "rbxthumb://type=Asset&id=75770898321861&w=420&h=420",
	["chart-line-arrow-up"] = "rbxthumb://type=Asset&id=128755383700684&w=420&h=420",
	["chart-line-label"] = "rbxthumb://type=Asset&id=78343344318924&w=420&h=420",
	["chart-line-points"] = "rbxthumb://type=Asset&id=71936816563951&w=420&h=420",
	["chart-mixed"] = "rbxthumb://type=Asset&id=129003368317817&w=420&h=420",
	["chart-pie"] = "rbxthumb://type=Asset&id=133652199723190&w=420&h=420",
	["chart-treemap"] = "rbxthumb://type=Asset&id=121384142935035&w=420&h=420",
	["check"] = "rbxthumb://type=Asset&id=103056138350584&w=420&h=420",
	["check-double"] = "rbxthumb://type=Asset&id=88408199250132&w=420&h=420",
	["check-shape"] = "rbxthumb://type=Asset&id=90791112302147&w=420&h=420",
	["check-shape-fill"] = "rbxthumb://type=Asset&id=106578333608881&w=420&h=420",
	["cherry"] = "rbxthumb://type=Asset&id=131117375627466&w=420&h=420",
	["chevron-down"] = "rbxthumb://type=Asset&id=101196795066767&w=420&h=420",
	["chevron-down-wide"] = "rbxthumb://type=Asset&id=98214643270970&w=420&h=420",
	["chevron-left"] = "rbxthumb://type=Asset&id=96477998975284&w=420&h=420",
	["chevron-right"] = "rbxthumb://type=Asset&id=133716111451411&w=420&h=420",
	["chevron-up"] = "rbxthumb://type=Asset&id=81099149547925&w=420&h=420",
	["chevron-up-wide"] = "rbxthumb://type=Asset&id=114214751384551&w=420&h=420",
	["chevrons-collapse-from-lines"] = "rbxthumb://type=Asset&id=117887712595429&w=420&h=420",
	["chevrons-collapse-horizontal"] = "rbxthumb://type=Asset&id=132606049984534&w=420&h=420",
	["chevrons-collapse-to-line"] = "rbxthumb://type=Asset&id=139365137473627&w=420&h=420",
	["chevrons-collapse-up-right"] = "rbxthumb://type=Asset&id=114550385026285&w=420&h=420",
	["chevrons-collapse-vertical"] = "rbxthumb://type=Asset&id=88863993031023&w=420&h=420",
	["chevrons-down"] = "rbxthumb://type=Asset&id=123759343294827&w=420&h=420",
	["chevrons-down-wide"] = "rbxthumb://type=Asset&id=126852609626773&w=420&h=420",
	["chevrons-expand-from-line"] = "rbxthumb://type=Asset&id=81584080383503&w=420&h=420",
	["chevrons-expand-horizontal"] = "rbxthumb://type=Asset&id=100945919368709&w=420&h=420",
	["chevrons-expand-to-lines"] = "rbxthumb://type=Asset&id=87651107148342&w=420&h=420",
	["chevrons-expand-up-right"] = "rbxthumb://type=Asset&id=94174346416829&w=420&h=420",
	["chevrons-expand-vertical"] = "rbxthumb://type=Asset&id=93809445072743&w=420&h=420",
	["chevrons-left"] = "rbxthumb://type=Asset&id=102534065706809&w=420&h=420",
	["chevrons-right"] = "rbxthumb://type=Asset&id=96202292878843&w=420&h=420",
	["chevrons-up"] = "rbxthumb://type=Asset&id=78078270586609&w=420&h=420",
	["chevrons-up-wide"] = "rbxthumb://type=Asset&id=131005459829839&w=420&h=420",
	["circle"] = "rbxthumb://type=Asset&id=137383572905673&w=420&h=420",
	["circle-arrow-down"] = "rbxthumb://type=Asset&id=120314249950202&w=420&h=420",
	["circle-arrow-down-fill"] = "rbxthumb://type=Asset&id=91451793265769&w=420&h=420",
	["circle-arrow-left"] = "rbxthumb://type=Asset&id=123388016121218&w=420&h=420",
	["circle-arrow-left-fill"] = "rbxthumb://type=Asset&id=120596831742130&w=420&h=420",
	["circle-arrow-right"] = "rbxthumb://type=Asset&id=101229493655480&w=420&h=420",
	["circle-arrow-right-fill"] = "rbxthumb://type=Asset&id=113087947378891&w=420&h=420",
	["circle-arrow-up"] = "rbxthumb://type=Asset&id=121237631084166&w=420&h=420",
	["circle-arrow-up-fill"] = "rbxthumb://type=Asset&id=124180379825426&w=420&h=420",
	["circle-check"] = "rbxthumb://type=Asset&id=84441736605020&w=420&h=420",
	["circle-check-fill"] = "rbxthumb://type=Asset&id=136945651864502&w=420&h=420",
	["circle-chevron-down"] = "rbxthumb://type=Asset&id=122051087562651&w=420&h=420",
	["circle-chevron-down-fill"] = "rbxthumb://type=Asset&id=113557422611978&w=420&h=420",
	["circle-chevron-left"] = "rbxthumb://type=Asset&id=89977279697563&w=420&h=420",
	["circle-chevron-left-fill"] = "rbxthumb://type=Asset&id=119025519682054&w=420&h=420",
	["circle-chevron-right"] = "rbxthumb://type=Asset&id=73607483249296&w=420&h=420",
	["circle-chevron-right-fill"] = "rbxthumb://type=Asset&id=95916652600208&w=420&h=420",
	["circle-chevron-up"] = "rbxthumb://type=Asset&id=97772187879743&w=420&h=420",
	["circle-chevron-up-fill"] = "rbxthumb://type=Asset&id=120393306329974&w=420&h=420",
	["circle-chevrons-down"] = "rbxthumb://type=Asset&id=85496131237752&w=420&h=420",
	["circle-chevrons-left"] = "rbxthumb://type=Asset&id=98715112437146&w=420&h=420",
	["circle-chevrons-right"] = "rbxthumb://type=Asset&id=79444813576823&w=420&h=420",
	["circle-chevrons-up"] = "rbxthumb://type=Asset&id=101477927637665&w=420&h=420",
	["circle-dashed"] = "rbxthumb://type=Asset&id=122858665756800&w=420&h=420",
	["circle-dollar"] = "rbxthumb://type=Asset&id=82400975917075&w=420&h=420",
	["circle-exclamation"] = "rbxthumb://type=Asset&id=82169163218994&w=420&h=420",
	["circle-exclamation-fill"] = "rbxthumb://type=Asset&id=97043397618250&w=420&h=420",
	["circle-fill"] = "rbxthumb://type=Asset&id=94990574750335&w=420&h=420",
	["circle-info"] = "rbxthumb://type=Asset&id=94896614951723&w=420&h=420",
	["circle-info-fill"] = "rbxthumb://type=Asset&id=104842691994208&w=420&h=420",
	["circle-letter-a"] = "rbxthumb://type=Asset&id=110682804507256&w=420&h=420",
	["circle-letter-b"] = "rbxthumb://type=Asset&id=131915066352114&w=420&h=420",
	["circle-letter-c"] = "rbxthumb://type=Asset&id=120338087811400&w=420&h=420",
	["circle-letter-d"] = "rbxthumb://type=Asset&id=130741771880107&w=420&h=420",
	["circle-letter-e"] = "rbxthumb://type=Asset&id=138887757846336&w=420&h=420",
	["circle-letter-f"] = "rbxthumb://type=Asset&id=100273312746183&w=420&h=420",
	["circle-letter-g"] = "rbxthumb://type=Asset&id=138724669470541&w=420&h=420",
	["circle-letter-h"] = "rbxthumb://type=Asset&id=108122906545875&w=420&h=420",
	["circle-letter-i"] = "rbxthumb://type=Asset&id=115119050404830&w=420&h=420",
	["circle-letter-j"] = "rbxthumb://type=Asset&id=114756737367727&w=420&h=420",
	["circle-letter-k"] = "rbxthumb://type=Asset&id=76746119020732&w=420&h=420",
	["circle-letter-l"] = "rbxthumb://type=Asset&id=121394965902583&w=420&h=420",
	["circle-letter-m"] = "rbxthumb://type=Asset&id=94265144812900&w=420&h=420",
	["circle-letter-n"] = "rbxthumb://type=Asset&id=78178247320190&w=420&h=420",
	["circle-letter-o"] = "rbxthumb://type=Asset&id=132976570923110&w=420&h=420",
	["circle-letter-p"] = "rbxthumb://type=Asset&id=108919995898285&w=420&h=420",
	["circle-letter-q"] = "rbxthumb://type=Asset&id=108843487550689&w=420&h=420",
	["circle-letter-r"] = "rbxthumb://type=Asset&id=98326067563194&w=420&h=420",
	["circle-letter-s"] = "rbxthumb://type=Asset&id=103894277089244&w=420&h=420",
	["circle-letter-t"] = "rbxthumb://type=Asset&id=131148273820031&w=420&h=420",
	["circle-letter-u"] = "rbxthumb://type=Asset&id=127458231439418&w=420&h=420",
	["circle-letter-v"] = "rbxthumb://type=Asset&id=101002192432518&w=420&h=420",
	["circle-letter-w"] = "rbxthumb://type=Asset&id=77310450045931&w=420&h=420",
	["circle-letter-x"] = "rbxthumb://type=Asset&id=135153805304501&w=420&h=420",
	["circle-letter-y"] = "rbxthumb://type=Asset&id=128644240416254&w=420&h=420",
	["circle-letter-z"] = "rbxthumb://type=Asset&id=77875031623708&w=420&h=420",
	["circle-link"] = "rbxthumb://type=Asset&id=70534705255826&w=420&h=420",
	["circle-minus"] = "rbxthumb://type=Asset&id=109230493518470&w=420&h=420",
	["circle-minus-fill"] = "rbxthumb://type=Asset&id=82217360639927&w=420&h=420",
	["circle-number-0"] = "rbxthumb://type=Asset&id=139948957580308&w=420&h=420",
	["circle-number-1"] = "rbxthumb://type=Asset&id=109640039151570&w=420&h=420",
	["circle-number-2"] = "rbxthumb://type=Asset&id=92480552098950&w=420&h=420",
	["circle-number-3"] = "rbxthumb://type=Asset&id=103817768553696&w=420&h=420",
	["circle-number-4"] = "rbxthumb://type=Asset&id=94141847254472&w=420&h=420",
	["circle-number-5"] = "rbxthumb://type=Asset&id=129276854981437&w=420&h=420",
	["circle-number-6"] = "rbxthumb://type=Asset&id=80118979117292&w=420&h=420",
	["circle-number-7"] = "rbxthumb://type=Asset&id=135668138548066&w=420&h=420",
	["circle-number-8"] = "rbxthumb://type=Asset&id=138966720517801&w=420&h=420",
	["circle-number-9"] = "rbxthumb://type=Asset&id=88336496960699&w=420&h=420",
	["circle-pause"] = "rbxthumb://type=Asset&id=125456661498548&w=420&h=420",
	["circle-pause-fill"] = "rbxthumb://type=Asset&id=119839378934874&w=420&h=420",
	["circle-play"] = "rbxthumb://type=Asset&id=131885354857527&w=420&h=420",
	["circle-play-fill"] = "rbxthumb://type=Asset&id=116647054855820&w=420&h=420",
	["circle-plus"] = "rbxthumb://type=Asset&id=129360492879939&w=420&h=420",
	["circle-plus-fill"] = "rbxthumb://type=Asset&id=78315607252810&w=420&h=420",
	["circle-question"] = "rbxthumb://type=Asset&id=93356247795233&w=420&h=420",
	["circle-question-dot"] = "rbxthumb://type=Asset&id=77195781813589&w=420&h=420",
	["circle-question-fill"] = "rbxthumb://type=Asset&id=109914335358349&w=420&h=420",
	["circle-ruble"] = "rbxthumb://type=Asset&id=99021046363225&w=420&h=420",
	["circle-stop"] = "rbxthumb://type=Asset&id=130063510431342&w=420&h=420",
	["circle-stop-fill"] = "rbxthumb://type=Asset&id=100877093103614&w=420&h=420",
	["circle-tree"] = "rbxthumb://type=Asset&id=85080090742001&w=420&h=420",
	["circle-xmark"] = "rbxthumb://type=Asset&id=130360653653495&w=420&h=420",
	["circle-xmark-fill"] = "rbxthumb://type=Asset&id=101136893109914&w=420&h=420",
	["circles-3-plus"] = "rbxthumb://type=Asset&id=112285424384524&w=420&h=420",
	["circles-4-diamond"] = "rbxthumb://type=Asset&id=124361523430952&w=420&h=420",
	["circles-4-square"] = "rbxthumb://type=Asset&id=96622207131032&w=420&h=420",
	["circles-5-random"] = "rbxthumb://type=Asset&id=104341448925971&w=420&h=420",
	["circles-concentric"] = "rbxthumb://type=Asset&id=112364968682650&w=420&h=420",
	["circles-intersection"] = "rbxthumb://type=Asset&id=73334375522049&w=420&h=420",
	["clock"] = "rbxthumb://type=Asset&id=95091173743042&w=420&h=420",
	["clock-arrow-rotate-left"] = "rbxthumb://type=Asset&id=127310177043478&w=420&h=420",
	["clock-fill"] = "rbxthumb://type=Asset&id=117237925777447&w=420&h=420",
	["cloud"] = "rbxthumb://type=Asset&id=101918816626609&w=420&h=420",
	["cloud-arrow-up-in"] = "rbxthumb://type=Asset&id=137117278628772&w=420&h=420",
	["cloud-check"] = "rbxthumb://type=Asset&id=103059266691426&w=420&h=420",
	["cloud-gear"] = "rbxthumb://type=Asset&id=110509558530780&w=420&h=420",
	["cloud-nut-hex"] = "rbxthumb://type=Asset&id=125304015018252&w=420&h=420",
	["cloud-slash"] = "rbxthumb://type=Asset&id=88532364599721&w=420&h=420",
	["clouds"] = "rbxthumb://type=Asset&id=79789514014401&w=420&h=420",
	["code"] = "rbxthumb://type=Asset&id=127032800584061&w=420&h=420",
	["code-commit"] = "rbxthumb://type=Asset&id=111643949198037&w=420&h=420",
	["code-commit-horizontal"] = "rbxthumb://type=Asset&id=127576006316043&w=420&h=420",
	["code-commits"] = "rbxthumb://type=Asset&id=91309338263007&w=420&h=420",
	["code-compare"] = "rbxthumb://type=Asset&id=138656697539302&w=420&h=420",
	["code-fork"] = "rbxthumb://type=Asset&id=104298384240721&w=420&h=420",
	["code-merge"] = "rbxthumb://type=Asset&id=104709907415001&w=420&h=420",
	["code-pull-request"] = "rbxthumb://type=Asset&id=108743032859939&w=420&h=420",
	["code-pull-request-arrow-left"] = "rbxthumb://type=Asset&id=98599280503024&w=420&h=420",
	["code-pull-request-arrow-right"] = "rbxthumb://type=Asset&id=129705050027475&w=420&h=420",
	["code-pull-request-check"] = "rbxthumb://type=Asset&id=103378571731120&w=420&h=420",
	["code-pull-request-xmark"] = "rbxthumb://type=Asset&id=78829301966639&w=420&h=420",
	["code-trunk"] = "rbxthumb://type=Asset&id=103810952923597&w=420&h=420",
	["comment"] = "rbxthumb://type=Asset&id=109466230642253&w=420&h=420",
	["comment-dot"] = "rbxthumb://type=Asset&id=134629650483759&w=420&h=420",
	["comment-fill"] = "rbxthumb://type=Asset&id=112831725085208&w=420&h=420",
	["comment-plus"] = "rbxthumb://type=Asset&id=98359578614408&w=420&h=420",
	["comment-slash"] = "rbxthumb://type=Asset&id=138995689318032&w=420&h=420",
	["comments"] = "rbxthumb://type=Asset&id=112347681716575&w=420&h=420",
	["compass"] = "rbxthumb://type=Asset&id=111538538589488&w=420&h=420",
	["copy"] = "rbxthumb://type=Asset&id=122456870046625&w=420&h=420",
	["copy-arrow-right"] = "rbxthumb://type=Asset&id=104912869060624&w=420&h=420",
	["copy-check"] = "rbxthumb://type=Asset&id=76642966313268&w=420&h=420",
	["copy-check-xmark"] = "rbxthumb://type=Asset&id=122253044982865&w=420&h=420",
	["copy-chevron-right"] = "rbxthumb://type=Asset&id=114153241555814&w=420&h=420",
	["copy-minus"] = "rbxthumb://type=Asset&id=96922644771240&w=420&h=420",
	["copy-picture"] = "rbxthumb://type=Asset&id=72428819718946&w=420&h=420",
	["copy-plus"] = "rbxthumb://type=Asset&id=137867936354461&w=420&h=420",
	["copy-transparent"] = "rbxthumb://type=Asset&id=124327837016861&w=420&h=420",
	["copy-xmark"] = "rbxthumb://type=Asset&id=127865292095709&w=420&h=420",
	["cpu"] = "rbxthumb://type=Asset&id=85871203780132&w=420&h=420",
	["cpus"] = "rbxthumb://type=Asset&id=70602536224036&w=420&h=420",
	["credit-card"] = "rbxthumb://type=Asset&id=119980351960932&w=420&h=420",
	["crop"] = "rbxthumb://type=Asset&id=92000335381082&w=420&h=420",
	["crown-diamond"] = "rbxthumb://type=Asset&id=137870034022669&w=420&h=420",
	["cube"] = "rbxthumb://type=Asset&id=127347610823511&w=420&h=420",
	["cubes-3"] = "rbxthumb://type=Asset&id=78370998312932&w=420&h=420",
	["cubes-3-overlap"] = "rbxthumb://type=Asset&id=86277627995457&w=420&h=420",
	["cup"] = "rbxthumb://type=Asset&id=101351327561915&w=420&h=420",
	["curly-brackets"] = "rbxthumb://type=Asset&id=109276236803255&w=420&h=420",
	["curly-brackets-function"] = "rbxthumb://type=Asset&id=112157245376014&w=420&h=420",
	["curly-brackets-lock"] = "rbxthumb://type=Asset&id=134432768252956&w=420&h=420",
	["database"] = "rbxthumb://type=Asset&id=70527848574090&w=420&h=420",
	["database-arrow-right"] = "rbxthumb://type=Asset&id=101415863987351&w=420&h=420",
	["database-fill"] = "rbxthumb://type=Asset&id=133484249821797&w=420&h=420",
	["database-magnifier"] = "rbxthumb://type=Asset&id=125148893054496&w=420&h=420",
	["databases"] = "rbxthumb://type=Asset&id=90706490669456&w=420&h=420",
	["databases-fill"] = "rbxthumb://type=Asset&id=124304495065051&w=420&h=420",
	["delete"] = "rbxthumb://type=Asset&id=81915416250149&w=420&h=420",
	["diamond"] = "rbxthumb://type=Asset&id=104594307062320&w=420&h=420",
	["diamond-exclamation"] = "rbxthumb://type=Asset&id=72475760887740&w=420&h=420",
	["diamond-exclamation-fill"] = "rbxthumb://type=Asset&id=92750439068579&w=420&h=420",
	["diamond-fill"] = "rbxthumb://type=Asset&id=96228419948263&w=420&h=420",
	["dice-1"] = "rbxthumb://type=Asset&id=103689239525832&w=420&h=420",
	["dice-2"] = "rbxthumb://type=Asset&id=96389219075812&w=420&h=420",
	["dice-3"] = "rbxthumb://type=Asset&id=70621804370506&w=420&h=420",
	["dice-4"] = "rbxthumb://type=Asset&id=89218365690474&w=420&h=420",
	["dice-5"] = "rbxthumb://type=Asset&id=131630624927476&w=420&h=420",
	["dice-6"] = "rbxthumb://type=Asset&id=138833379439041&w=420&h=420",
	["display"] = "rbxthumb://type=Asset&id=80550180662275&w=420&h=420",
	["display-pulse"] = "rbxthumb://type=Asset&id=138647930249888&w=420&h=420",
	["dots-9"] = "rbxthumb://type=Asset&id=122077000646371&w=420&h=420",
	["droplet"] = "rbxthumb://type=Asset&id=85217490213932&w=420&h=420",
	["ear"] = "rbxthumb://type=Asset&id=135065014224646&w=420&h=420",
	["ellipsis"] = "rbxthumb://type=Asset&id=108825746682489&w=420&h=420",
	["ellipsis-vertical"] = "rbxthumb://type=Asset&id=97426157363170&w=420&h=420",
	["envelope"] = "rbxthumb://type=Asset&id=109118565314106&w=420&h=420",
	["envelope-open"] = "rbxthumb://type=Asset&id=105358726132066&w=420&h=420",
	["envelope-open-xmark"] = "rbxthumb://type=Asset&id=80866920799385&w=420&h=420",
	["equal"] = "rbxthumb://type=Asset&id=93419050665965&w=420&h=420",
	["eraser"] = "rbxthumb://type=Asset&id=106523014738195&w=420&h=420",
	["exclamation-shape"] = "rbxthumb://type=Asset&id=77426370164778&w=420&h=420",
	["exclamation-shape-fill"] = "rbxthumb://type=Asset&id=93650541968093&w=420&h=420",
	["eye"] = "rbxthumb://type=Asset&id=120707831495409&w=420&h=420",
	["eye-closed"] = "rbxthumb://type=Asset&id=72035002941128&w=420&h=420",
	["eye-dashed"] = "rbxthumb://type=Asset&id=94920104462212&w=420&h=420",
	["eye-slash"] = "rbxthumb://type=Asset&id=74632388395769&w=420&h=420",
	["eyes-look-left"] = "rbxthumb://type=Asset&id=135888127006421&w=420&h=420",
	["eyes-look-right"] = "rbxthumb://type=Asset&id=115523274237362&w=420&h=420",
	["face-alien"] = "rbxthumb://type=Asset&id=122493985129489&w=420&h=420",
	["face-angry"] = "rbxthumb://type=Asset&id=105657465280044&w=420&h=420",
	["face-fun"] = "rbxthumb://type=Asset&id=125279182467038&w=420&h=420",
	["face-neutral"] = "rbxthumb://type=Asset&id=71086502634377&w=420&h=420",
	["face-neutral-dashed"] = "rbxthumb://type=Asset&id=78798054777773&w=420&h=420",
	["face-robot"] = "rbxthumb://type=Asset&id=105302404019498&w=420&h=420",
	["face-robot-smile"] = "rbxthumb://type=Asset&id=74419780881388&w=420&h=420",
	["face-sad"] = "rbxthumb://type=Asset&id=119695487707918&w=420&h=420",
	["face-smile"] = "rbxthumb://type=Asset&id=79817174074777&w=420&h=420",
	["face-surprise"] = "rbxthumb://type=Asset&id=94214134808069&w=420&h=420",
	["factory"] = "rbxthumb://type=Asset&id=84085474112768&w=420&h=420",
	["file"] = "rbxthumb://type=Asset&id=107833047300916&w=420&h=420",
	["file-arrow-down"] = "rbxthumb://type=Asset&id=110456463755544&w=420&h=420",
	["file-arrow-left"] = "rbxthumb://type=Asset&id=91953364759480&w=420&h=420",
	["file-arrow-right"] = "rbxthumb://type=Asset&id=75382423167566&w=420&h=420",
	["file-arrow-right-out"] = "rbxthumb://type=Asset&id=91570928055045&w=420&h=420",
	["file-arrow-up"] = "rbxthumb://type=Asset&id=103734210881903&w=420&h=420",
	["file-check"] = "rbxthumb://type=Asset&id=85119975202211&w=420&h=420",
	["file-code"] = "rbxthumb://type=Asset&id=126119599889094&w=420&h=420",
	["file-dollar"] = "rbxthumb://type=Asset&id=88995968130496&w=420&h=420",
	["file-exclamation"] = "rbxthumb://type=Asset&id=137422014587320&w=420&h=420",
	["file-letter-p"] = "rbxthumb://type=Asset&id=117140793705373&w=420&h=420",
	["file-letter-w"] = "rbxthumb://type=Asset&id=72104258718446&w=420&h=420",
	["file-letter-x"] = "rbxthumb://type=Asset&id=73195755082293&w=420&h=420",
	["file-magnifier"] = "rbxthumb://type=Asset&id=126110080855699&w=420&h=420",
	["file-minus"] = "rbxthumb://type=Asset&id=95479115601838&w=420&h=420",
	["file-plus"] = "rbxthumb://type=Asset&id=105240495106677&w=420&h=420",
	["file-question"] = "rbxthumb://type=Asset&id=100446629151131&w=420&h=420",
	["file-ruble"] = "rbxthumb://type=Asset&id=74637291969088&w=420&h=420",
	["file-text"] = "rbxthumb://type=Asset&id=133376156175387&w=420&h=420",
	["file-xmark"] = "rbxthumb://type=Asset&id=139863878410957&w=420&h=420",
	["file-zipper"] = "rbxthumb://type=Asset&id=71253058147459&w=420&h=420",
	["files"] = "rbxthumb://type=Asset&id=83062861217187&w=420&h=420",
	["filmstrip"] = "rbxthumb://type=Asset&id=98311073132457&w=420&h=420",
	["firewall"] = "rbxthumb://type=Asset&id=119509701461101&w=420&h=420",
	["flag"] = "rbxthumb://type=Asset&id=123555524822059&w=420&h=420",
	["flame"] = "rbxthumb://type=Asset&id=118156841707888&w=420&h=420",
	["flask"] = "rbxthumb://type=Asset&id=100829678702990&w=420&h=420",
	["floppy-disk"] = "rbxthumb://type=Asset&id=123778614731407&w=420&h=420",
	["folder"] = "rbxthumb://type=Asset&id=121178377882882&w=420&h=420",
	["folder-arrow-down"] = "rbxthumb://type=Asset&id=97468473569904&w=420&h=420",
	["folder-arrow-left"] = "rbxthumb://type=Asset&id=105044315724840&w=420&h=420",
	["folder-arrow-right"] = "rbxthumb://type=Asset&id=134579629548406&w=420&h=420",
	["folder-arrow-up"] = "rbxthumb://type=Asset&id=107063036939545&w=420&h=420",
	["folder-arrow-up-in"] = "rbxthumb://type=Asset&id=117563761638574&w=420&h=420",
	["folder-check"] = "rbxthumb://type=Asset&id=104012006265308&w=420&h=420",
	["folder-code"] = "rbxthumb://type=Asset&id=107125298152045&w=420&h=420",
	["folder-exclamation"] = "rbxthumb://type=Asset&id=76140673562587&w=420&h=420",
	["folder-fill"] = "rbxthumb://type=Asset&id=101900623025419&w=420&h=420",
	["folder-flows"] = "rbxthumb://type=Asset&id=137790120021992&w=420&h=420",
	["folder-house"] = "rbxthumb://type=Asset&id=94345069309317&w=420&h=420",
	["folder-keyhole"] = "rbxthumb://type=Asset&id=120770116606982&w=420&h=420",
	["folder-lock"] = "rbxthumb://type=Asset&id=105884426146404&w=420&h=420",
	["folder-magnifier"] = "rbxthumb://type=Asset&id=122954171576076&w=420&h=420",
	["folder-open"] = "rbxthumb://type=Asset&id=116588458323209&w=420&h=420",
	["folder-open-fill"] = "rbxthumb://type=Asset&id=102372531181401&w=420&h=420",
	["folder-plus"] = "rbxthumb://type=Asset&id=121839906515471&w=420&h=420",
	["folder-tree"] = "rbxthumb://type=Asset&id=84827525485024&w=420&h=420",
	["folders"] = "rbxthumb://type=Asset&id=78596087518530&w=420&h=420",
	["font"] = "rbxthumb://type=Asset&id=113737577046086&w=420&h=420",
	["font-case"] = "rbxthumb://type=Asset&id=109181669437944&w=420&h=420",
	["font-cursor"] = "rbxthumb://type=Asset&id=79018629030822&w=420&h=420",
	["forward-step"] = "rbxthumb://type=Asset&id=76735557633834&w=420&h=420",
	["forward-step-fill"] = "rbxthumb://type=Asset&id=131398028156993&w=420&h=420",
	["frame"] = "rbxthumb://type=Asset&id=121828062350954&w=420&h=420",
	["frames"] = "rbxthumb://type=Asset&id=71233848128981&w=420&h=420",
	["function"] = "rbxthumb://type=Asset&id=84386313846201&w=420&h=420",
	["funnel"] = "rbxthumb://type=Asset&id=95476072665064&w=420&h=420",
	["funnel-xmark"] = "rbxthumb://type=Asset&id=106950038809874&w=420&h=420",
	["gear"] = "rbxthumb://type=Asset&id=130653350850377&w=420&h=420",
	["gear-branches"] = "rbxthumb://type=Asset&id=124635609929435&w=420&h=420",
	["gear-dot"] = "rbxthumb://type=Asset&id=94678631000745&w=420&h=420",
	["gear-play"] = "rbxthumb://type=Asset&id=132051405025286&w=420&h=420",
	["gem"] = "rbxthumb://type=Asset&id=123582791292356&w=420&h=420",
	["geo"] = "rbxthumb://type=Asset&id=112530836084262&w=420&h=420",
	["geo-dots"] = "rbxthumb://type=Asset&id=125473964555170&w=420&h=420",
	["geo-fill"] = "rbxthumb://type=Asset&id=125270420058642&w=420&h=420",
	["geo-pin"] = "rbxthumb://type=Asset&id=77931214242710&w=420&h=420",
	["geo-polygons"] = "rbxthumb://type=Asset&id=86291018663554&w=420&h=420",
	["ghost"] = "rbxthumb://type=Asset&id=106544313918701&w=420&h=420",
	["gift"] = "rbxthumb://type=Asset&id=88942366605587&w=420&h=420",
	["globe"] = "rbxthumb://type=Asset&id=124472253147461&w=420&h=420",
	["gpu"] = "rbxthumb://type=Asset&id=80435443421528&w=420&h=420",
	["graduation-cap"] = "rbxthumb://type=Asset&id=72291379767367&w=420&h=420",
	["graph-node"] = "rbxthumb://type=Asset&id=121418203381727&w=420&h=420",
	["grip"] = "rbxthumb://type=Asset&id=77797757994986&w=420&h=420",
	["grip-horizontal"] = "rbxthumb://type=Asset&id=103457330094853&w=420&h=420",
	["hammer"] = "rbxthumb://type=Asset&id=96934135124621&w=420&h=420",
	["hand"] = "rbxthumb://type=Asset&id=88875046551218&w=420&h=420",
	["hand-ok"] = "rbxthumb://type=Asset&id=73421195330990&w=420&h=420",
	["hand-point-down"] = "rbxthumb://type=Asset&id=133449559362454&w=420&h=420",
	["hand-point-left"] = "rbxthumb://type=Asset&id=75545630547214&w=420&h=420",
	["hand-point-right"] = "rbxthumb://type=Asset&id=96326952803878&w=420&h=420",
	["hand-point-up"] = "rbxthumb://type=Asset&id=76992889322585&w=420&h=420",
	["hand-stop"] = "rbxthumb://type=Asset&id=95261381545988&w=420&h=420",
	["handset"] = "rbxthumb://type=Asset&id=94749731410407&w=420&h=420",
	["handset-arrow-in"] = "rbxthumb://type=Asset&id=127330216639355&w=420&h=420",
	["handset-arrow-out"] = "rbxthumb://type=Asset&id=136244597857388&w=420&h=420",
	["hard-drive"] = "rbxthumb://type=Asset&id=134209413192545&w=420&h=420",
	["hashtag"] = "rbxthumb://type=Asset&id=104931068902382&w=420&h=420",
	["heading"] = "rbxthumb://type=Asset&id=114958398586380&w=420&h=420",
	["heading-1"] = "rbxthumb://type=Asset&id=83778976927134&w=420&h=420",
	["heading-2"] = "rbxthumb://type=Asset&id=133304878410887&w=420&h=420",
	["heading-3"] = "rbxthumb://type=Asset&id=73341928217597&w=420&h=420",
	["heading-4"] = "rbxthumb://type=Asset&id=77755375432268&w=420&h=420",
	["heading-5"] = "rbxthumb://type=Asset&id=78067061590164&w=420&h=420",
	["heading-6"] = "rbxthumb://type=Asset&id=139894519888639&w=420&h=420",
	["headphones"] = "rbxthumb://type=Asset&id=103286933144222&w=420&h=420",
	["heart"] = "rbxthumb://type=Asset&id=113973336125121&w=420&h=420",
	["heart-crack"] = "rbxthumb://type=Asset&id=114161017562451&w=420&h=420",
	["heart-fill"] = "rbxthumb://type=Asset&id=113631886629502&w=420&h=420",
	["heart-pulse"] = "rbxthumb://type=Asset&id=94559254303679&w=420&h=420",
	["hierarchy"] = "rbxthumb://type=Asset&id=87193001404534&w=420&h=420",
	["house"] = "rbxthumb://type=Asset&id=84017953453024&w=420&h=420",
	["house-fill"] = "rbxthumb://type=Asset&id=71433571410756&w=420&h=420",
	["italic"] = "rbxthumb://type=Asset&id=81115641708810&w=420&h=420",
	["key"] = "rbxthumb://type=Asset&id=103889368375394&w=420&h=420",
	["keyboard"] = "rbxthumb://type=Asset&id=130539369569844&w=420&h=420",
	["layers"] = "rbxthumb://type=Asset&id=129316465231678&w=420&h=420",
	["layers-3-diagonal"] = "rbxthumb://type=Asset&id=120377297652057&w=420&h=420",
	["layers-vertical"] = "rbxthumb://type=Asset&id=110354922373224&w=420&h=420",
	["layout-cells"] = "rbxthumb://type=Asset&id=98696521748547&w=420&h=420",
	["layout-cells-large"] = "rbxthumb://type=Asset&id=100255098354000&w=420&h=420",
	["layout-columns"] = "rbxthumb://type=Asset&id=84427832581937&w=420&h=420",
	["layout-columns-3"] = "rbxthumb://type=Asset&id=71735447854881&w=420&h=420",
	["layout-footer"] = "rbxthumb://type=Asset&id=113622765670575&w=420&h=420",
	["layout-header"] = "rbxthumb://type=Asset&id=105610307834609&w=420&h=420",
	["layout-header-cells"] = "rbxthumb://type=Asset&id=131170467534038&w=420&h=420",
	["layout-header-cells-large"] = "rbxthumb://type=Asset&id=137791004130120&w=420&h=420",
	["layout-header-cells-large-fill"] = "rbxthumb://type=Asset&id=70589884836899&w=420&h=420",
	["layout-header-cells-large-letter-d"] = "rbxthumb://type=Asset&id=117150888842613&w=420&h=420",
	["layout-header-cells-large-thunderbolt"] = "rbxthumb://type=Asset&id=70539880056080&w=420&h=420",
	["layout-header-columns"] = "rbxthumb://type=Asset&id=127466539759012&w=420&h=420",
	["layout-header-cursor"] = "rbxthumb://type=Asset&id=94950003069391&w=420&h=420",
	["layout-header-side-content"] = "rbxthumb://type=Asset&id=111700822607720&w=420&h=420",
	["layout-list"] = "rbxthumb://type=Asset&id=93047942420928&w=420&h=420",
	["layout-rows"] = "rbxthumb://type=Asset&id=100647663038001&w=420&h=420",
	["layout-rows-3"] = "rbxthumb://type=Asset&id=90425482127526&w=420&h=420",
	["layout-side-content"] = "rbxthumb://type=Asset&id=112944931847823&w=420&h=420",
	["layout-side-content-left"] = "rbxthumb://type=Asset&id=82393275916629&w=420&h=420",
	["layout-side-content-right"] = "rbxthumb://type=Asset&id=106198598011193&w=420&h=420",
	["layout-split-columns"] = "rbxthumb://type=Asset&id=81956652547064&w=420&h=420",
	["layout-split-columns-3"] = "rbxthumb://type=Asset&id=135156385761292&w=420&h=420",
	["layout-split-rows"] = "rbxthumb://type=Asset&id=120184403763480&w=420&h=420",
	["layout-split-side-content-left"] = "rbxthumb://type=Asset&id=115583962402116&w=420&h=420",
	["layout-split-side-content-right"] = "rbxthumb://type=Asset&id=125684182014400&w=420&h=420",
	["layout-tabs"] = "rbxthumb://type=Asset&id=123109511030647&w=420&h=420",
	["letter-a-underline"] = "rbxthumb://type=Asset&id=137318351668255&w=420&h=420",
	["letter-group"] = "rbxthumb://type=Asset&id=134098861018996&w=420&h=420",
	["letter-m"] = "rbxthumb://type=Asset&id=124776688403365&w=420&h=420",
	["life-ring"] = "rbxthumb://type=Asset&id=124114396162528&w=420&h=420",
	["link"] = "rbxthumb://type=Asset&id=127654461623913&w=420&h=420",
	["link-slash"] = "rbxthumb://type=Asset&id=86714437340868&w=420&h=420",
	["list-check"] = "rbxthumb://type=Asset&id=72975481210972&w=420&h=420",
	["list-check-lock"] = "rbxthumb://type=Asset&id=95781063192246&w=420&h=420",
	["list-ol"] = "rbxthumb://type=Asset&id=123831960497637&w=420&h=420",
	["list-timeline"] = "rbxthumb://type=Asset&id=75879925920734&w=420&h=420",
	["list-ul"] = "rbxthumb://type=Asset&id=123133222715096&w=420&h=420",
	["location-arrow"] = "rbxthumb://type=Asset&id=71897095805613&w=420&h=420",
	["location-arrow-fill"] = "rbxthumb://type=Asset&id=94565046462607&w=420&h=420",
	["lock"] = "rbxthumb://type=Asset&id=132362477716273&w=420&h=420",
	["lock-fill"] = "rbxthumb://type=Asset&id=78340628553221&w=420&h=420",
	["lock-open"] = "rbxthumb://type=Asset&id=81326871090745&w=420&h=420",
	["lock-open-fill"] = "rbxthumb://type=Asset&id=131243965606901&w=420&h=420",
	["logo-acrobat"] = "rbxthumb://type=Asset&id=77758480016386&w=420&h=420",
	["logo-android"] = "rbxthumb://type=Asset&id=85377374331361&w=420&h=420",
	["logo-debian"] = "rbxthumb://type=Asset&id=93074623442525&w=420&h=420",
	["logo-docker"] = "rbxthumb://type=Asset&id=112115815862225&w=420&h=420",
	["logo-draw-io"] = "rbxthumb://type=Asset&id=96320557568840&w=420&h=420",
	["logo-facebook"] = "rbxthumb://type=Asset&id=91676718976544&w=420&h=420",
	["logo-figma"] = "rbxthumb://type=Asset&id=127053693352358&w=420&h=420",
	["logo-github"] = "rbxthumb://type=Asset&id=109140464637712&w=420&h=420",
	["logo-gitlab"] = "rbxthumb://type=Asset&id=112942421350236&w=420&h=420",
	["logo-linkedin"] = "rbxthumb://type=Asset&id=137058953014556&w=420&h=420",
	["logo-linux"] = "rbxthumb://type=Asset&id=112716255017277&w=420&h=420",
	["logo-macos"] = "rbxthumb://type=Asset&id=115977192058220&w=420&h=420",
	["logo-markdown"] = "rbxthumb://type=Asset&id=94192304735756&w=420&h=420",
	["logo-mcp"] = "rbxthumb://type=Asset&id=99978388756048&w=420&h=420",
	["logo-mermaid"] = "rbxthumb://type=Asset&id=113773127670999&w=420&h=420",
	["logo-microsoft-office"] = "rbxthumb://type=Asset&id=72281287708367&w=420&h=420",
	["logo-nodejs"] = "rbxthumb://type=Asset&id=85662644955233&w=420&h=420",
	["logo-notion"] = "rbxthumb://type=Asset&id=112104007451593&w=420&h=420",
	["logo-osi"] = "rbxthumb://type=Asset&id=129020182333515&w=420&h=420",
	["logo-python"] = "rbxthumb://type=Asset&id=108546719377285&w=420&h=420",
	["logo-slack"] = "rbxthumb://type=Asset&id=96956955585721&w=420&h=420",
	["logo-stack-overflow"] = "rbxthumb://type=Asset&id=108294339893412&w=420&h=420",
	["logo-telegram"] = "rbxthumb://type=Asset&id=78021764535568&w=420&h=420",
	["logo-ubuntu"] = "rbxthumb://type=Asset&id=87355948774846&w=420&h=420",
	["logo-windows"] = "rbxthumb://type=Asset&id=103987175937231&w=420&h=420",
	["logo-yandex"] = "rbxthumb://type=Asset&id=85363542282523&w=420&h=420",
	["logo-yandex-cloud"] = "rbxthumb://type=Asset&id=70811487120976&w=420&h=420",
	["logo-yandex-messenger"] = "rbxthumb://type=Asset&id=101194358875111&w=420&h=420",
	["logo-yandex-tracker"] = "rbxthumb://type=Asset&id=118664096172733&w=420&h=420",
	["magic-wand"] = "rbxthumb://type=Asset&id=117815236842546&w=420&h=420",
	["magnet"] = "rbxthumb://type=Asset&id=87480686988492&w=420&h=420",
	["magnifier"] = "rbxthumb://type=Asset&id=122754210010897&w=420&h=420",
	["magnifier-minus"] = "rbxthumb://type=Asset&id=84516692474671&w=420&h=420",
	["magnifier-plus"] = "rbxthumb://type=Asset&id=94022624784789&w=420&h=420",
	["map-pin"] = "rbxthumb://type=Asset&id=88496867972782&w=420&h=420",
	["map-pin-minus"] = "rbxthumb://type=Asset&id=127988204475002&w=420&h=420",
	["map-pin-plus"] = "rbxthumb://type=Asset&id=105808264416140&w=420&h=420",
	["math-intersection-shape"] = "rbxthumb://type=Asset&id=106794166770550&w=420&h=420",
	["math-operations"] = "rbxthumb://type=Asset&id=103226134327086&w=420&h=420",
	["math-union-shape"] = "rbxthumb://type=Asset&id=125633228072117&w=420&h=420",
	["medal"] = "rbxthumb://type=Asset&id=77629794806774&w=420&h=420",
	["megaphone"] = "rbxthumb://type=Asset&id=100616565190065&w=420&h=420",
	["microphone"] = "rbxthumb://type=Asset&id=139538522148314&w=420&h=420",
	["microphone-slash"] = "rbxthumb://type=Asset&id=103601475520943&w=420&h=420",
	["microscope"] = "rbxthumb://type=Asset&id=82196704162955&w=420&h=420",
	["minus"] = "rbxthumb://type=Asset&id=108872870188126&w=420&h=420",
	["minus-shape"] = "rbxthumb://type=Asset&id=126969485042490&w=420&h=420",
	["minus-shape-fill"] = "rbxthumb://type=Asset&id=85672016158837&w=420&h=420",
	["molecule"] = "rbxthumb://type=Asset&id=83213930150159&w=420&h=420",
	["moon"] = "rbxthumb://type=Asset&id=133378404835359&w=420&h=420",
	["mug"] = "rbxthumb://type=Asset&id=133596134867753&w=420&h=420",
	["music-note"] = "rbxthumb://type=Asset&id=118344544185512&w=420&h=420",
	["nodes-down"] = "rbxthumb://type=Asset&id=78959155873218&w=420&h=420",
	["nodes-left"] = "rbxthumb://type=Asset&id=128423983338128&w=420&h=420",
	["nodes-right"] = "rbxthumb://type=Asset&id=118544021258370&w=420&h=420",
	["nodes-up"] = "rbxthumb://type=Asset&id=92522278145067&w=420&h=420",
	["nut-hex"] = "rbxthumb://type=Asset&id=81847321109216&w=420&h=420",
	["object-align-bottom"] = "rbxthumb://type=Asset&id=103798951610656&w=420&h=420",
	["object-align-center-horizontal"] = "rbxthumb://type=Asset&id=97416331490032&w=420&h=420",
	["object-align-center-vertical"] = "rbxthumb://type=Asset&id=120211347778371&w=420&h=420",
	["object-align-justify-horizontal"] = "rbxthumb://type=Asset&id=79979775646576&w=420&h=420",
	["object-align-justify-vertical"] = "rbxthumb://type=Asset&id=110854565778147&w=420&h=420",
	["object-align-left"] = "rbxthumb://type=Asset&id=105346144625665&w=420&h=420",
	["object-align-right"] = "rbxthumb://type=Asset&id=103097923432348&w=420&h=420",
	["object-align-top"] = "rbxthumb://type=Asset&id=98079578772618&w=420&h=420",
	["objects-align-bottom"] = "rbxthumb://type=Asset&id=95388778271651&w=420&h=420",
	["objects-align-center-horizontal"] = "rbxthumb://type=Asset&id=110438134614711&w=420&h=420",
	["objects-align-center-vertical"] = "rbxthumb://type=Asset&id=79198463408501&w=420&h=420",
	["objects-align-justify-horizontal"] = "rbxthumb://type=Asset&id=122875167898478&w=420&h=420",
	["objects-align-justify-vertical"] = "rbxthumb://type=Asset&id=78441673968689&w=420&h=420",
	["objects-align-left"] = "rbxthumb://type=Asset&id=120648874528302&w=420&h=420",
	["objects-align-right"] = "rbxthumb://type=Asset&id=83569867209815&w=420&h=420",
	["objects-align-top"] = "rbxthumb://type=Asset&id=138094321995396&w=420&h=420",
	["octagon-xmark"] = "rbxthumb://type=Asset&id=139784898655656&w=420&h=420",
	["office-badge"] = "rbxthumb://type=Asset&id=105708603646268&w=420&h=420",
	["paintbrush"] = "rbxthumb://type=Asset&id=116170048634161&w=420&h=420",
	["palette"] = "rbxthumb://type=Asset&id=91973234300212&w=420&h=420",
	["paper-plane"] = "rbxthumb://type=Asset&id=84096293617435&w=420&h=420",
	["paperclip"] = "rbxthumb://type=Asset&id=104675861538941&w=420&h=420",
	["passport"] = "rbxthumb://type=Asset&id=112257954225409&w=420&h=420",
	["pause"] = "rbxthumb://type=Asset&id=121534471795622&w=420&h=420",
	["pause-fill"] = "rbxthumb://type=Asset&id=103348022852527&w=420&h=420",
	["pencil"] = "rbxthumb://type=Asset&id=132145192304391&w=420&h=420",
	["pencil-to-line"] = "rbxthumb://type=Asset&id=86977727845037&w=420&h=420",
	["pencil-to-square"] = "rbxthumb://type=Asset&id=138949256779509&w=420&h=420",
	["percent"] = "rbxthumb://type=Asset&id=72754559570110&w=420&h=420",
	["person"] = "rbxthumb://type=Asset&id=135548958804125&w=420&h=420",
	["person-fill"] = "rbxthumb://type=Asset&id=93649699513763&w=420&h=420",
	["person-gear"] = "rbxthumb://type=Asset&id=105283855461666&w=420&h=420",
	["person-magnifier"] = "rbxthumb://type=Asset&id=126714669722336&w=420&h=420",
	["person-nut-hex"] = "rbxthumb://type=Asset&id=127185374454347&w=420&h=420",
	["person-pencil"] = "rbxthumb://type=Asset&id=88660023708396&w=420&h=420",
	["person-planet-earth"] = "rbxthumb://type=Asset&id=112713297610152&w=420&h=420",
	["person-plus"] = "rbxthumb://type=Asset&id=126802984104475&w=420&h=420",
	["person-speaker"] = "rbxthumb://type=Asset&id=118694133626529&w=420&h=420",
	["person-worker"] = "rbxthumb://type=Asset&id=72283067948452&w=420&h=420",
	["person-xmark"] = "rbxthumb://type=Asset&id=100514977902172&w=420&h=420",
	["persons"] = "rbxthumb://type=Asset&id=70469668008783&w=420&h=420",
	["persons-lock"] = "rbxthumb://type=Asset&id=125295333446575&w=420&h=420",
	["picture"] = "rbxthumb://type=Asset&id=121179811894958&w=420&h=420",
	["pill"] = "rbxthumb://type=Asset&id=95053376969510&w=420&h=420",
	["pin"] = "rbxthumb://type=Asset&id=98714172077933&w=420&h=420",
	["pin-fill"] = "rbxthumb://type=Asset&id=135455996455542&w=420&h=420",
	["pin-slash"] = "rbxthumb://type=Asset&id=106760998399458&w=420&h=420",
	["pin-slash-fill"] = "rbxthumb://type=Asset&id=135561989808725&w=420&h=420",
	["pipeline"] = "rbxthumb://type=Asset&id=127156532534466&w=420&h=420",
	["plane"] = "rbxthumb://type=Asset&id=111442137230748&w=420&h=420",
	["plane-fill"] = "rbxthumb://type=Asset&id=106514623588033&w=420&h=420",
	["planet-earth"] = "rbxthumb://type=Asset&id=109328327555253&w=420&h=420",
	["play"] = "rbxthumb://type=Asset&id=87316717636842&w=420&h=420",
	["play-fill"] = "rbxthumb://type=Asset&id=81944593209262&w=420&h=420",
	["plug-connection"] = "rbxthumb://type=Asset&id=135837147660701&w=420&h=420",
	["plug-wire"] = "rbxthumb://type=Asset&id=97698299546425&w=420&h=420",
	["plus"] = "rbxthumb://type=Asset&id=80662775071567&w=420&h=420",
	["plus-shape"] = "rbxthumb://type=Asset&id=76944214577840&w=420&h=420",
	["plus-shape-fill"] = "rbxthumb://type=Asset&id=139105857222301&w=420&h=420",
	["power"] = "rbxthumb://type=Asset&id=138353101694958&w=420&h=420",
	["pulse"] = "rbxthumb://type=Asset&id=77126153989476&w=420&h=420",
	["puzzle"] = "rbxthumb://type=Asset&id=95674201006671&w=420&h=420",
	["qr-code"] = "rbxthumb://type=Asset&id=130769619091887&w=420&h=420",
	["quote-close"] = "rbxthumb://type=Asset&id=88565840976359&w=420&h=420",
	["quote-open"] = "rbxthumb://type=Asset&id=70929167034922&w=420&h=420",
	["receipt"] = "rbxthumb://type=Asset&id=131474240985462&w=420&h=420",
	["rectangle-pulse"] = "rbxthumb://type=Asset&id=111711523683961&w=420&h=420",
	["rectangles-4"] = "rbxthumb://type=Asset&id=120618780846189&w=420&h=420",
	["rocket"] = "rbxthumb://type=Asset&id=72732501782164&w=420&h=420",
	["round-brackets"] = "rbxthumb://type=Asset&id=101689273727463&w=420&h=420",
	["route"] = "rbxthumb://type=Asset&id=123758427507398&w=420&h=420",
	["sack"] = "rbxthumb://type=Asset&id=79102076460844&w=420&h=420",
	["scales-balanced"] = "rbxthumb://type=Asset&id=84869600023351&w=420&h=420",
	["scales-unbalanced"] = "rbxthumb://type=Asset&id=125351393561428&w=420&h=420",
	["scissors"] = "rbxthumb://type=Asset&id=83891508648427&w=420&h=420",
	["seal-check"] = "rbxthumb://type=Asset&id=114383699967547&w=420&h=420",
	["seal-percent"] = "rbxthumb://type=Asset&id=81252577691087&w=420&h=420",
	["server"] = "rbxthumb://type=Asset&id=103032027904546&w=420&h=420",
	["shapes-3"] = "rbxthumb://type=Asset&id=126934895067024&w=420&h=420",
	["shapes-4"] = "rbxthumb://type=Asset&id=94346755009249&w=420&h=420",
	["shield"] = "rbxthumb://type=Asset&id=126492969629387&w=420&h=420",
	["shield-check"] = "rbxthumb://type=Asset&id=130212494205207&w=420&h=420",
	["shield-exclamation"] = "rbxthumb://type=Asset&id=106149755930805&w=420&h=420",
	["shield-keyhole"] = "rbxthumb://type=Asset&id=132765890698199&w=420&h=420",
	["shopping-bag"] = "rbxthumb://type=Asset&id=119045069462549&w=420&h=420",
	["shopping-basket"] = "rbxthumb://type=Asset&id=75353938654634&w=420&h=420",
	["shopping-cart"] = "rbxthumb://type=Asset&id=124870886755485&w=420&h=420",
	["shuffle"] = "rbxthumb://type=Asset&id=73102173859910&w=420&h=420",
	["signal"] = "rbxthumb://type=Asset&id=90913466131390&w=420&h=420",
	["skull"] = "rbxthumb://type=Asset&id=83420758450923&w=420&h=420",
	["sliders"] = "rbxthumb://type=Asset&id=122721161727239&w=420&h=420",
	["sliders-vertical"] = "rbxthumb://type=Asset&id=76400438334805&w=420&h=420",
	["smartphone"] = "rbxthumb://type=Asset&id=86886555582618&w=420&h=420",
	["snail"] = "rbxthumb://type=Asset&id=115576237784392&w=420&h=420",
	["snowflake"] = "rbxthumb://type=Asset&id=110909689744928&w=420&h=420",
	["sparkles"] = "rbxthumb://type=Asset&id=128421724798018&w=420&h=420",
	["sparkles-fill"] = "rbxthumb://type=Asset&id=78549168418570&w=420&h=420",
	["speedometer"] = "rbxthumb://type=Asset&id=110143476875973&w=420&h=420",
	["sphere"] = "rbxthumb://type=Asset&id=130283294594898&w=420&h=420",
	["square"] = "rbxthumb://type=Asset&id=122997226258883&w=420&h=420",
	["square-article"] = "rbxthumb://type=Asset&id=118698086520012&w=420&h=420",
	["square-bars"] = "rbxthumb://type=Asset&id=134764451469323&w=420&h=420",
	["square-bars-vertical"] = "rbxthumb://type=Asset&id=85407882752366&w=420&h=420",
	["square-brackets"] = "rbxthumb://type=Asset&id=135215679548914&w=420&h=420",
	["square-brackets-bars-vertical"] = "rbxthumb://type=Asset&id=131077560251497&w=420&h=420",
	["square-brackets-letter-a"] = "rbxthumb://type=Asset&id=73723438286165&w=420&h=420",
	["square-chart-bar"] = "rbxthumb://type=Asset&id=71015029807443&w=420&h=420",
	["square-chart-column"] = "rbxthumb://type=Asset&id=108233991388760&w=420&h=420",
	["square-check"] = "rbxthumb://type=Asset&id=129517577270214&w=420&h=420",
	["square-dashed"] = "rbxthumb://type=Asset&id=92148931490321&w=420&h=420",
	["square-dashed-circle"] = "rbxthumb://type=Asset&id=134346520018636&w=420&h=420",
	["square-dashed-letter-a"] = "rbxthumb://type=Asset&id=131729372968637&w=420&h=420",
	["square-dashed-letter-t"] = "rbxthumb://type=Asset&id=136241753535397&w=420&h=420",
	["square-dashed-text"] = "rbxthumb://type=Asset&id=89082306894894&w=420&h=420",
	["square-dot"] = "rbxthumb://type=Asset&id=76761544648980&w=420&h=420",
	["square-exclamation"] = "rbxthumb://type=Asset&id=89733968105684&w=420&h=420",
	["square-fill"] = "rbxthumb://type=Asset&id=114726013880233&w=420&h=420",
	["square-hashtag"] = "rbxthumb://type=Asset&id=96174044824758&w=420&h=420",
	["square-letter-p"] = "rbxthumb://type=Asset&id=80311910925439&w=420&h=420",
	["square-letter-t"] = "rbxthumb://type=Asset&id=104779586576361&w=420&h=420",
	["square-line-horizontal"] = "rbxthumb://type=Asset&id=103870626448212&w=420&h=420",
	["square-line-vertical"] = "rbxthumb://type=Asset&id=138681242128568&w=420&h=420",
	["square-list-ul"] = "rbxthumb://type=Asset&id=121934696651725&w=420&h=420",
	["square-minus"] = "rbxthumb://type=Asset&id=137380824267207&w=420&h=420",
	["square-plus"] = "rbxthumb://type=Asset&id=73319794514420&w=420&h=420",
	["square-xmark"] = "rbxthumb://type=Asset&id=119167539843240&w=420&h=420",
	["star"] = "rbxthumb://type=Asset&id=82714530610376&w=420&h=420",
	["star-fill"] = "rbxthumb://type=Asset&id=112908772848069&w=420&h=420",
	["stethoscope"] = "rbxthumb://type=Asset&id=119209664784890&w=420&h=420",
	["sticker"] = "rbxthumb://type=Asset&id=74654761442741&w=420&h=420",
	["stop"] = "rbxthumb://type=Asset&id=74753225999323&w=420&h=420",
	["stop-fill"] = "rbxthumb://type=Asset&id=129724408640217&w=420&h=420",
	["stopwatch"] = "rbxthumb://type=Asset&id=74070793986442&w=420&h=420",
	["strikethrough"] = "rbxthumb://type=Asset&id=122272460020631&w=420&h=420",
	["suitcase"] = "rbxthumb://type=Asset&id=85738170275917&w=420&h=420",
	["sun"] = "rbxthumb://type=Asset&id=73708402464015&w=420&h=420",
	["superscript"] = "rbxthumb://type=Asset&id=83205898623495&w=420&h=420",
	["t-shirt"] = "rbxthumb://type=Asset&id=126587578410655&w=420&h=420",
	["tachometer"] = "rbxthumb://type=Asset&id=75978178969685&w=420&h=420",
	["tag"] = "rbxthumb://type=Asset&id=73313248079703&w=420&h=420",
	["tag-dollar"] = "rbxthumb://type=Asset&id=123305928004312&w=420&h=420",
	["tag-ruble"] = "rbxthumb://type=Asset&id=138522126576318&w=420&h=420",
	["tags"] = "rbxthumb://type=Asset&id=115994346321994&w=420&h=420",
	["target"] = "rbxthumb://type=Asset&id=83246673249608&w=420&h=420",
	["target-dart"] = "rbxthumb://type=Asset&id=77322579126050&w=420&h=420",
	["terminal"] = "rbxthumb://type=Asset&id=82516228510416&w=420&h=420",
	["terminal-line"] = "rbxthumb://type=Asset&id=109543607242216&w=420&h=420",
	["text"] = "rbxthumb://type=Asset&id=100102832947962&w=420&h=420",
	["text-align-center"] = "rbxthumb://type=Asset&id=100721831476135&w=420&h=420",
	["text-align-justify"] = "rbxthumb://type=Asset&id=85225101337173&w=420&h=420",
	["text-align-left"] = "rbxthumb://type=Asset&id=110886200281818&w=420&h=420",
	["text-align-right"] = "rbxthumb://type=Asset&id=84289940846927&w=420&h=420",
	["text-indent"] = "rbxthumb://type=Asset&id=88989450737244&w=420&h=420",
	["text-outdent"] = "rbxthumb://type=Asset&id=105177909864797&w=420&h=420",
	["thumbs-down"] = "rbxthumb://type=Asset&id=81293559344920&w=420&h=420",
	["thumbs-down-fill"] = "rbxthumb://type=Asset&id=136111475904802&w=420&h=420",
	["thumbs-up"] = "rbxthumb://type=Asset&id=95381074098952&w=420&h=420",
	["thumbs-up-2"] = "rbxthumb://type=Asset&id=88066568102248&w=420&h=420",
	["thumbs-up-fill"] = "rbxthumb://type=Asset&id=76753866435892&w=420&h=420",
	["thunderbolt"] = "rbxthumb://type=Asset&id=72414364939300&w=420&h=420",
	["thunderbolt-fill"] = "rbxthumb://type=Asset&id=108407820702676&w=420&h=420",
	["ticket"] = "rbxthumb://type=Asset&id=133508781907204&w=420&h=420",
	["timeline"] = "rbxthumb://type=Asset&id=72053264904498&w=420&h=420",
	["timestamps"] = "rbxthumb://type=Asset&id=87694590140038&w=420&h=420",
	["toggle-off"] = "rbxthumb://type=Asset&id=72859661230887&w=420&h=420",
	["toggle-on"] = "rbxthumb://type=Asset&id=86779165441121&w=420&h=420",
	["traffic-light"] = "rbxthumb://type=Asset&id=114478626716752&w=420&h=420",
	["trapezoid-left-line-horizontal"] = "rbxthumb://type=Asset&id=115336243014706&w=420&h=420",
	["trapezoid-up-line-vertical"] = "rbxthumb://type=Asset&id=77563309671286&w=420&h=420",
	["trash-bin"] = "rbxthumb://type=Asset&id=103767256411949&w=420&h=420",
	["tray"] = "rbxthumb://type=Asset&id=126858057212120&w=420&h=420",
	["triangle-down"] = "rbxthumb://type=Asset&id=82238326686665&w=420&h=420",
	["triangle-down-fill"] = "rbxthumb://type=Asset&id=73294647242721&w=420&h=420",
	["triangle-exclamation"] = "rbxthumb://type=Asset&id=75884953438553&w=420&h=420",
	["triangle-exclamation-fill"] = "rbxthumb://type=Asset&id=126758384179031&w=420&h=420",
	["triangle-left"] = "rbxthumb://type=Asset&id=80006508286559&w=420&h=420",
	["triangle-left-fill"] = "rbxthumb://type=Asset&id=118587504462189&w=420&h=420",
	["triangle-right"] = "rbxthumb://type=Asset&id=105983229462016&w=420&h=420",
	["triangle-right-fill"] = "rbxthumb://type=Asset&id=105532309942682&w=420&h=420",
	["triangle-thunderbolt"] = "rbxthumb://type=Asset&id=116364993642883&w=420&h=420",
	["triangle-up"] = "rbxthumb://type=Asset&id=75462475600328&w=420&h=420",
	["triangle-up-fill"] = "rbxthumb://type=Asset&id=98393490832027&w=420&h=420",
	["trolley"] = "rbxthumb://type=Asset&id=124134039113349&w=420&h=420",
	["tv"] = "rbxthumb://type=Asset&id=89593768065837&w=420&h=420",
	["tv-retro"] = "rbxthumb://type=Asset&id=121138629350895&w=420&h=420",
	["umbrella"] = "rbxthumb://type=Asset&id=136855445429009&w=420&h=420",
	["underline"] = "rbxthumb://type=Asset&id=111037385861002&w=420&h=420",
	["universal-access"] = "rbxthumb://type=Asset&id=129578549178419&w=420&h=420",
	["vault"] = "rbxthumb://type=Asset&id=93600999120652&w=420&h=420",
	["vector-circle"] = "rbxthumb://type=Asset&id=121395907084692&w=420&h=420",
	["vector-square"] = "rbxthumb://type=Asset&id=88721655919497&w=420&h=420",
	["video"] = "rbxthumb://type=Asset&id=94409367676512&w=420&h=420",
	["volume"] = "rbxthumb://type=Asset&id=77672150892068&w=420&h=420",
	["volume-fill"] = "rbxthumb://type=Asset&id=78065739687252&w=420&h=420",
	["volume-low"] = "rbxthumb://type=Asset&id=83196721920754&w=420&h=420",
	["volume-low-fill"] = "rbxthumb://type=Asset&id=103130247429745&w=420&h=420",
	["volume-off"] = "rbxthumb://type=Asset&id=128835255389731&w=420&h=420",
	["volume-off-fill"] = "rbxthumb://type=Asset&id=95683800715478&w=420&h=420",
	["volume-slash"] = "rbxthumb://type=Asset&id=113444931410054&w=420&h=420",
	["volume-slash-fill"] = "rbxthumb://type=Asset&id=80072301093738&w=420&h=420",
	["volume-xmark"] = "rbxthumb://type=Asset&id=131964141919250&w=420&h=420",
	["volume-xmark-fill"] = "rbxthumb://type=Asset&id=110913274367125&w=420&h=420",
	["weight-hanging"] = "rbxthumb://type=Asset&id=133001442287715&w=420&h=420",
	["wrench"] = "rbxthumb://type=Asset&id=124105097858234&w=420&h=420",
	["xmark"] = "rbxthumb://type=Asset&id=116696831480300&w=420&h=420",
	["xmark-shape"] = "rbxthumb://type=Asset&id=113332623964226&w=420&h=420",
	["xmark-shape-fill"] = "rbxthumb://type=Asset&id=102835594333260&w=420&h=420",
	["lucide-accessibility"] = "rbxthumb://type=Asset&id=10709751939&w=420&h=420",
	["lucide-activity"] = "rbxthumb://type=Asset&id=10709752035&w=420&h=420",
	["lucide-air-vent"] = "rbxthumb://type=Asset&id=10709752131&w=420&h=420",
	["lucide-airplay"] = "rbxthumb://type=Asset&id=10709752254&w=420&h=420",
	["lucide-alarm-check"] = "rbxthumb://type=Asset&id=10709752405&w=420&h=420",
	["lucide-alarm-clock"] = "rbxthumb://type=Asset&id=10709752630&w=420&h=420",
	["lucide-alarm-clock-off"] = "rbxthumb://type=Asset&id=10709752508&w=420&h=420",
	["lucide-alarm-minus"] = "rbxthumb://type=Asset&id=10709752732&w=420&h=420",
	["lucide-alarm-plus"] = "rbxthumb://type=Asset&id=10709752825&w=420&h=420",
	["lucide-album"] = "rbxthumb://type=Asset&id=10709752906&w=420&h=420",
	["lucide-alert-circle"] = "rbxthumb://type=Asset&id=10709752996&w=420&h=420",
	["lucide-alert-octagon"] = "rbxthumb://type=Asset&id=10709753064&w=420&h=420",
	["lucide-alert-triangle"] = "rbxthumb://type=Asset&id=10709753149&w=420&h=420",
	["lucide-align-center"] = "rbxthumb://type=Asset&id=10709753570&w=420&h=420",
	["lucide-align-center-horizontal"] = "rbxthumb://type=Asset&id=10709753272&w=420&h=420",
	["lucide-align-center-vertical"] = "rbxthumb://type=Asset&id=10709753421&w=420&h=420",
	["lucide-align-end-horizontal"] = "rbxthumb://type=Asset&id=10709753692&w=420&h=420",
	["lucide-align-end-vertical"] = "rbxthumb://type=Asset&id=10709753808&w=420&h=420",
	["lucide-align-horizontal-distribute-center"] = "rbxthumb://type=Asset&id=10747779791&w=420&h=420",
	["lucide-align-horizontal-distribute-end"] = "rbxthumb://type=Asset&id=10747784534&w=420&h=420",
	["lucide-align-horizontal-distribute-start"] = "rbxthumb://type=Asset&id=10709754118&w=420&h=420",
	["lucide-align-horizontal-justify-center"] = "rbxthumb://type=Asset&id=10709754204&w=420&h=420",
	["lucide-align-horizontal-justify-end"] = "rbxthumb://type=Asset&id=10709754317&w=420&h=420",
	["lucide-align-horizontal-justify-start"] = "rbxthumb://type=Asset&id=10709754436&w=420&h=420",
	["lucide-align-horizontal-space-around"] = "rbxthumb://type=Asset&id=10709754590&w=420&h=420",
	["lucide-align-horizontal-space-between"] = "rbxthumb://type=Asset&id=10709754749&w=420&h=420",
	["lucide-align-justify"] = "rbxthumb://type=Asset&id=10709759610&w=420&h=420",
	["lucide-align-left"] = "rbxthumb://type=Asset&id=10709759764&w=420&h=420",
	["lucide-align-right"] = "rbxthumb://type=Asset&id=10709759895&w=420&h=420",
	["lucide-align-start-horizontal"] = "rbxthumb://type=Asset&id=10709760051&w=420&h=420",
	["lucide-align-start-vertical"] = "rbxthumb://type=Asset&id=10709760244&w=420&h=420",
	["lucide-align-vertical-distribute-center"] = "rbxthumb://type=Asset&id=10709760351&w=420&h=420",
	["lucide-align-vertical-distribute-end"] = "rbxthumb://type=Asset&id=10709760434&w=420&h=420",
	["lucide-align-vertical-distribute-start"] = "rbxthumb://type=Asset&id=10709760612&w=420&h=420",
	["lucide-align-vertical-justify-center"] = "rbxthumb://type=Asset&id=10709760814&w=420&h=420",
	["lucide-align-vertical-justify-end"] = "rbxthumb://type=Asset&id=10709761003&w=420&h=420",
	["lucide-align-vertical-justify-start"] = "rbxthumb://type=Asset&id=10709761176&w=420&h=420",
	["lucide-align-vertical-space-around"] = "rbxthumb://type=Asset&id=10709761324&w=420&h=420",
	["lucide-align-vertical-space-between"] = "rbxthumb://type=Asset&id=10709761434&w=420&h=420",
	["lucide-anchor"] = "rbxthumb://type=Asset&id=10709761530&w=420&h=420",
	["lucide-angry"] = "rbxthumb://type=Asset&id=10709761629&w=420&h=420",
	["lucide-annoyed"] = "rbxthumb://type=Asset&id=10709761722&w=420&h=420",
	["lucide-aperture"] = "rbxthumb://type=Asset&id=10709761813&w=420&h=420",
	["lucide-apple"] = "rbxthumb://type=Asset&id=10709761889&w=420&h=420",
	["lucide-archive"] = "rbxthumb://type=Asset&id=10709762233&w=420&h=420",
	["lucide-archive-restore"] = "rbxthumb://type=Asset&id=10709762058&w=420&h=420",
	["lucide-armchair"] = "rbxthumb://type=Asset&id=10709762327&w=420&h=420",
	["lucide-arrow-big-down"] = "rbxthumb://type=Asset&id=10747796644&w=420&h=420",
	["lucide-arrow-big-left"] = "rbxthumb://type=Asset&id=10709762574&w=420&h=420",
	["lucide-arrow-big-right"] = "rbxthumb://type=Asset&id=10709762727&w=420&h=420",
	["lucide-arrow-big-up"] = "rbxthumb://type=Asset&id=10709762879&w=420&h=420",
	["lucide-arrow-down"] = "rbxthumb://type=Asset&id=10709767827&w=420&h=420",
	["lucide-arrow-down-circle"] = "rbxthumb://type=Asset&id=10709763034&w=420&h=420",
	["lucide-arrow-down-left"] = "rbxthumb://type=Asset&id=10709767656&w=420&h=420",
	["lucide-arrow-down-right"] = "rbxthumb://type=Asset&id=10709767750&w=420&h=420",
	["lucide-arrow-left"] = "rbxthumb://type=Asset&id=10709768114&w=420&h=420",
	["lucide-arrow-left-circle"] = "rbxthumb://type=Asset&id=10709767936&w=420&h=420",
	["lucide-arrow-left-right"] = "rbxthumb://type=Asset&id=10709768019&w=420&h=420",
	["lucide-arrow-right"] = "rbxthumb://type=Asset&id=10709768347&w=420&h=420",
	["lucide-arrow-right-circle"] = "rbxthumb://type=Asset&id=10709768226&w=420&h=420",
	["lucide-arrow-up"] = "rbxthumb://type=Asset&id=10709768939&w=420&h=420",
	["lucide-arrow-up-circle"] = "rbxthumb://type=Asset&id=10709768432&w=420&h=420",
	["lucide-arrow-up-down"] = "rbxthumb://type=Asset&id=10709768538&w=420&h=420",
	["lucide-arrow-up-left"] = "rbxthumb://type=Asset&id=10709768661&w=420&h=420",
	["lucide-arrow-up-right"] = "rbxthumb://type=Asset&id=10709768787&w=420&h=420",
	["lucide-asterisk"] = "rbxthumb://type=Asset&id=10709769095&w=420&h=420",
	["lucide-at-sign"] = "rbxthumb://type=Asset&id=10709769286&w=420&h=420",
	["lucide-award"] = "rbxthumb://type=Asset&id=10709769406&w=420&h=420",
	["lucide-axe"] = "rbxthumb://type=Asset&id=10709769508&w=420&h=420",
	["lucide-axis-3d"] = "rbxthumb://type=Asset&id=10709769598&w=420&h=420",
	["lucide-baby"] = "rbxthumb://type=Asset&id=10709769732&w=420&h=420",
	["lucide-backpack"] = "rbxthumb://type=Asset&id=10709769841&w=420&h=420",
	["lucide-baggage-claim"] = "rbxthumb://type=Asset&id=10709769935&w=420&h=420",
	["lucide-banana"] = "rbxthumb://type=Asset&id=10709770005&w=420&h=420",
	["lucide-banknote"] = "rbxthumb://type=Asset&id=10709770178&w=420&h=420",
	["lucide-bar-chart"] = "rbxthumb://type=Asset&id=10709773755&w=420&h=420",
	["lucide-bar-chart-2"] = "rbxthumb://type=Asset&id=10709770317&w=420&h=420",
	["lucide-bar-chart-3"] = "rbxthumb://type=Asset&id=10709770431&w=420&h=420",
	["lucide-bar-chart-4"] = "rbxthumb://type=Asset&id=10709770560&w=420&h=420",
	["lucide-bar-chart-horizontal"] = "rbxthumb://type=Asset&id=10709773669&w=420&h=420",
	["lucide-barcode"] = "rbxthumb://type=Asset&id=10747360675&w=420&h=420",
	["lucide-baseline"] = "rbxthumb://type=Asset&id=10709773863&w=420&h=420",
	["lucide-bath"] = "rbxthumb://type=Asset&id=10709773963&w=420&h=420",
	["lucide-battery"] = "rbxthumb://type=Asset&id=10709774640&w=420&h=420",
	["lucide-battery-charging"] = "rbxthumb://type=Asset&id=10709774068&w=420&h=420",
	["lucide-battery-full"] = "rbxthumb://type=Asset&id=10709774206&w=420&h=420",
	["lucide-battery-low"] = "rbxthumb://type=Asset&id=10709774370&w=420&h=420",
	["lucide-battery-medium"] = "rbxthumb://type=Asset&id=10709774513&w=420&h=420",
	["lucide-beaker"] = "rbxthumb://type=Asset&id=10709774756&w=420&h=420",
	["lucide-bed"] = "rbxthumb://type=Asset&id=10709775036&w=420&h=420",
	["lucide-bed-double"] = "rbxthumb://type=Asset&id=10709774864&w=420&h=420",
	["lucide-bed-single"] = "rbxthumb://type=Asset&id=10709774968&w=420&h=420",
	["lucide-beer"] = "rbxthumb://type=Asset&id=10709775167&w=420&h=420",
	["lucide-bell"] = "rbxthumb://type=Asset&id=10709775704&w=420&h=420",
	["lucide-bell-minus"] = "rbxthumb://type=Asset&id=10709775241&w=420&h=420",
	["lucide-bell-off"] = "rbxthumb://type=Asset&id=10709775320&w=420&h=420",
	["lucide-bell-plus"] = "rbxthumb://type=Asset&id=10709775448&w=420&h=420",
	["lucide-bell-ring"] = "rbxthumb://type=Asset&id=10709775560&w=420&h=420",
	["lucide-bike"] = "rbxthumb://type=Asset&id=10709775894&w=420&h=420",
	["lucide-binary"] = "rbxthumb://type=Asset&id=10709776050&w=420&h=420",
	["lucide-bitcoin"] = "rbxthumb://type=Asset&id=10709776126&w=420&h=420",
	["lucide-bluetooth"] = "rbxthumb://type=Asset&id=10709776655&w=420&h=420",
	["lucide-bluetooth-connected"] = "rbxthumb://type=Asset&id=10709776240&w=420&h=420",
	["lucide-bluetooth-off"] = "rbxthumb://type=Asset&id=10709776344&w=420&h=420",
	["lucide-bluetooth-searching"] = "rbxthumb://type=Asset&id=10709776501&w=420&h=420",
	["lucide-bold"] = "rbxthumb://type=Asset&id=10747813908&w=420&h=420",
	["lucide-bomb"] = "rbxthumb://type=Asset&id=10709781460&w=420&h=420",
	["lucide-bone"] = "rbxthumb://type=Asset&id=10709781605&w=420&h=420",
	["lucide-book"] = "rbxthumb://type=Asset&id=10709781824&w=420&h=420",
	["lucide-book-open"] = "rbxthumb://type=Asset&id=10709781717&w=420&h=420",
	["lucide-bookmark"] = "rbxthumb://type=Asset&id=10709782154&w=420&h=420",
	["lucide-bookmark-minus"] = "rbxthumb://type=Asset&id=10709781919&w=420&h=420",
	["lucide-bookmark-plus"] = "rbxthumb://type=Asset&id=10709782044&w=420&h=420",
	["lucide-bot"] = "rbxthumb://type=Asset&id=10709782230&w=420&h=420",
	["lucide-box"] = "rbxthumb://type=Asset&id=10709782497&w=420&h=420",
	["lucide-box-select"] = "rbxthumb://type=Asset&id=10709782342&w=420&h=420",
	["lucide-boxes"] = "rbxthumb://type=Asset&id=10709782582&w=420&h=420",
	["lucide-briefcase"] = "rbxthumb://type=Asset&id=10709782662&w=420&h=420",
	["lucide-brush"] = "rbxthumb://type=Asset&id=10709782758&w=420&h=420",
	["lucide-bug"] = "rbxthumb://type=Asset&id=10709782845&w=420&h=420",
	["lucide-building"] = "rbxthumb://type=Asset&id=10709783051&w=420&h=420",
	["lucide-building-2"] = "rbxthumb://type=Asset&id=10709782939&w=420&h=420",
	["lucide-bus"] = "rbxthumb://type=Asset&id=10709783137&w=420&h=420",
	["lucide-cake"] = "rbxthumb://type=Asset&id=10709783217&w=420&h=420",
	["lucide-calculator"] = "rbxthumb://type=Asset&id=10709783311&w=420&h=420",
	["lucide-calendar"] = "rbxthumb://type=Asset&id=10709789505&w=420&h=420",
	["lucide-calendar-check"] = "rbxthumb://type=Asset&id=10709783474&w=420&h=420",
	["lucide-calendar-check-2"] = "rbxthumb://type=Asset&id=10709783392&w=420&h=420",
	["lucide-calendar-clock"] = "rbxthumb://type=Asset&id=10709783577&w=420&h=420",
	["lucide-calendar-days"] = "rbxthumb://type=Asset&id=10709783673&w=420&h=420",
	["lucide-calendar-heart"] = "rbxthumb://type=Asset&id=10709783835&w=420&h=420",
	["lucide-calendar-minus"] = "rbxthumb://type=Asset&id=10709783959&w=420&h=420",
	["lucide-calendar-off"] = "rbxthumb://type=Asset&id=10709788784&w=420&h=420",
	["lucide-calendar-plus"] = "rbxthumb://type=Asset&id=10709788937&w=420&h=420",
	["lucide-calendar-range"] = "rbxthumb://type=Asset&id=10709789053&w=420&h=420",
	["lucide-calendar-search"] = "rbxthumb://type=Asset&id=10709789200&w=420&h=420",
	["lucide-calendar-x"] = "rbxthumb://type=Asset&id=10709789407&w=420&h=420",
	["lucide-calendar-x-2"] = "rbxthumb://type=Asset&id=10709789329&w=420&h=420",
	["lucide-camera"] = "rbxthumb://type=Asset&id=10709789686&w=420&h=420",
	["lucide-camera-off"] = "rbxthumb://type=Asset&id=10747822677&w=420&h=420",
	["lucide-car"] = "rbxthumb://type=Asset&id=10709789810&w=420&h=420",
	["lucide-carrot"] = "rbxthumb://type=Asset&id=10709789960&w=420&h=420",
	["lucide-cast"] = "rbxthumb://type=Asset&id=10709790097&w=420&h=420",
	["lucide-charge"] = "rbxthumb://type=Asset&id=10709790202&w=420&h=420",
	["lucide-check"] = "rbxthumb://type=Asset&id=10709790644&w=420&h=420",
	["lucide-check-circle"] = "rbxthumb://type=Asset&id=10709790387&w=420&h=420",
	["lucide-check-circle-2"] = "rbxthumb://type=Asset&id=10709790298&w=420&h=420",
	["lucide-check-square"] = "rbxthumb://type=Asset&id=10709790537&w=420&h=420",
	["lucide-chef-hat"] = "rbxthumb://type=Asset&id=10709790757&w=420&h=420",
	["lucide-cherry"] = "rbxthumb://type=Asset&id=10709790875&w=420&h=420",
	["lucide-chevron-down"] = "rbxthumb://type=Asset&id=10709790948&w=420&h=420",
	["lucide-chevron-first"] = "rbxthumb://type=Asset&id=10709791015&w=420&h=420",
	["lucide-chevron-last"] = "rbxthumb://type=Asset&id=10709791130&w=420&h=420",
	["lucide-chevron-left"] = "rbxthumb://type=Asset&id=10709791281&w=420&h=420",
	["lucide-chevron-right"] = "rbxthumb://type=Asset&id=10709791437&w=420&h=420",
	["lucide-chevron-up"] = "rbxthumb://type=Asset&id=10709791523&w=420&h=420",
	["lucide-chevrons-down"] = "rbxthumb://type=Asset&id=10709796864&w=420&h=420",
	["lucide-chevrons-down-up"] = "rbxthumb://type=Asset&id=10709791632&w=420&h=420",
	["lucide-chevrons-left"] = "rbxthumb://type=Asset&id=10709797151&w=420&h=420",
	["lucide-chevrons-left-right"] = "rbxthumb://type=Asset&id=10709797006&w=420&h=420",
	["lucide-chevrons-right"] = "rbxthumb://type=Asset&id=10709797382&w=420&h=420",
	["lucide-chevrons-right-left"] = "rbxthumb://type=Asset&id=10709797274&w=420&h=420",
	["lucide-chevrons-up"] = "rbxthumb://type=Asset&id=10709797622&w=420&h=420",
	["lucide-chevrons-up-down"] = "rbxthumb://type=Asset&id=10709797508&w=420&h=420",
	["lucide-chrome"] = "rbxthumb://type=Asset&id=10709797725&w=420&h=420",
	["lucide-circle"] = "rbxthumb://type=Asset&id=10709798174&w=420&h=420",
	["lucide-circle-dot"] = "rbxthumb://type=Asset&id=10709797837&w=420&h=420",
	["lucide-circle-ellipsis"] = "rbxthumb://type=Asset&id=10709797985&w=420&h=420",
	["lucide-circle-slashed"] = "rbxthumb://type=Asset&id=10709798100&w=420&h=420",
	["lucide-citrus"] = "rbxthumb://type=Asset&id=10709798276&w=420&h=420",
	["lucide-clapperboard"] = "rbxthumb://type=Asset&id=10709798350&w=420&h=420",
	["lucide-clipboard"] = "rbxthumb://type=Asset&id=10709799288&w=420&h=420",
	["lucide-clipboard-check"] = "rbxthumb://type=Asset&id=10709798443&w=420&h=420",
	["lucide-clipboard-copy"] = "rbxthumb://type=Asset&id=10709798574&w=420&h=420",
	["lucide-clipboard-edit"] = "rbxthumb://type=Asset&id=10709798682&w=420&h=420",
	["lucide-clipboard-list"] = "rbxthumb://type=Asset&id=10709798792&w=420&h=420",
	["lucide-clipboard-signature"] = "rbxthumb://type=Asset&id=10709798890&w=420&h=420",
	["lucide-clipboard-type"] = "rbxthumb://type=Asset&id=10709798999&w=420&h=420",
	["lucide-clipboard-x"] = "rbxthumb://type=Asset&id=10709799124&w=420&h=420",
	["lucide-clock"] = "rbxthumb://type=Asset&id=10709805144&w=420&h=420",
	["lucide-clock-1"] = "rbxthumb://type=Asset&id=10709799535&w=420&h=420",
	["lucide-clock-10"] = "rbxthumb://type=Asset&id=10709799718&w=420&h=420",
	["lucide-clock-11"] = "rbxthumb://type=Asset&id=10709799818&w=420&h=420",
	["lucide-clock-12"] = "rbxthumb://type=Asset&id=10709799962&w=420&h=420",
	["lucide-clock-2"] = "rbxthumb://type=Asset&id=10709803876&w=420&h=420",
	["lucide-clock-3"] = "rbxthumb://type=Asset&id=10709803989&w=420&h=420",
	["lucide-clock-4"] = "rbxthumb://type=Asset&id=10709804164&w=420&h=420",
	["lucide-clock-5"] = "rbxthumb://type=Asset&id=10709804291&w=420&h=420",
	["lucide-clock-6"] = "rbxthumb://type=Asset&id=10709804435&w=420&h=420",
	["lucide-clock-7"] = "rbxthumb://type=Asset&id=10709804599&w=420&h=420",
	["lucide-clock-8"] = "rbxthumb://type=Asset&id=10709804784&w=420&h=420",
	["lucide-clock-9"] = "rbxthumb://type=Asset&id=10709804996&w=420&h=420",
	["lucide-cloud"] = "rbxthumb://type=Asset&id=10709806740&w=420&h=420",
	["lucide-cloud-cog"] = "rbxthumb://type=Asset&id=10709805262&w=420&h=420",
	["lucide-cloud-drizzle"] = "rbxthumb://type=Asset&id=10709805371&w=420&h=420",
	["lucide-cloud-fog"] = "rbxthumb://type=Asset&id=10709805477&w=420&h=420",
	["lucide-cloud-hail"] = "rbxthumb://type=Asset&id=10709805596&w=420&h=420",
	["lucide-cloud-lightning"] = "rbxthumb://type=Asset&id=10709805727&w=420&h=420",
	["lucide-cloud-moon"] = "rbxthumb://type=Asset&id=10709805942&w=420&h=420",
	["lucide-cloud-moon-rain"] = "rbxthumb://type=Asset&id=10709805838&w=420&h=420",
	["lucide-cloud-off"] = "rbxthumb://type=Asset&id=10709806060&w=420&h=420",
	["lucide-cloud-rain"] = "rbxthumb://type=Asset&id=10709806277&w=420&h=420",
	["lucide-cloud-rain-wind"] = "rbxthumb://type=Asset&id=10709806166&w=420&h=420",
	["lucide-cloud-snow"] = "rbxthumb://type=Asset&id=10709806374&w=420&h=420",
	["lucide-cloud-sun"] = "rbxthumb://type=Asset&id=10709806631&w=420&h=420",
	["lucide-cloud-sun-rain"] = "rbxthumb://type=Asset&id=10709806475&w=420&h=420",
	["lucide-cloudy"] = "rbxthumb://type=Asset&id=10709806859&w=420&h=420",
	["lucide-clover"] = "rbxthumb://type=Asset&id=10709806995&w=420&h=420",
	["lucide-code"] = "rbxthumb://type=Asset&id=10709810463&w=420&h=420",
	["lucide-code-2"] = "rbxthumb://type=Asset&id=10709807111&w=420&h=420",
	["lucide-codepen"] = "rbxthumb://type=Asset&id=10709810534&w=420&h=420",
	["lucide-codesandbox"] = "rbxthumb://type=Asset&id=10709810676&w=420&h=420",
	["lucide-coffee"] = "rbxthumb://type=Asset&id=10709810814&w=420&h=420",
	["lucide-cog"] = "rbxthumb://type=Asset&id=10709810948&w=420&h=420",
	["lucide-coins"] = "rbxthumb://type=Asset&id=10709811110&w=420&h=420",
	["lucide-columns"] = "rbxthumb://type=Asset&id=10709811261&w=420&h=420",
	["lucide-command"] = "rbxthumb://type=Asset&id=10709811365&w=420&h=420",
	["lucide-compass"] = "rbxthumb://type=Asset&id=10709811445&w=420&h=420",
	["lucide-component"] = "rbxthumb://type=Asset&id=10709811595&w=420&h=420",
	["lucide-concierge-bell"] = "rbxthumb://type=Asset&id=10709811706&w=420&h=420",
	["lucide-connection"] = "rbxthumb://type=Asset&id=10747361219&w=420&h=420",
	["lucide-contact"] = "rbxthumb://type=Asset&id=10709811834&w=420&h=420",
	["lucide-contrast"] = "rbxthumb://type=Asset&id=10709811939&w=420&h=420",
	["lucide-cookie"] = "rbxthumb://type=Asset&id=10709812067&w=420&h=420",
	["lucide-copy"] = "rbxthumb://type=Asset&id=10709812159&w=420&h=420",
	["lucide-copyleft"] = "rbxthumb://type=Asset&id=10709812251&w=420&h=420",
	["lucide-copyright"] = "rbxthumb://type=Asset&id=10709812311&w=420&h=420",
	["lucide-corner-down-left"] = "rbxthumb://type=Asset&id=10709812396&w=420&h=420",
	["lucide-corner-down-right"] = "rbxthumb://type=Asset&id=10709812485&w=420&h=420",
	["lucide-corner-left-down"] = "rbxthumb://type=Asset&id=10709812632&w=420&h=420",
	["lucide-corner-left-up"] = "rbxthumb://type=Asset&id=10709812784&w=420&h=420",
	["lucide-corner-right-down"] = "rbxthumb://type=Asset&id=10709812939&w=420&h=420",
	["lucide-corner-right-up"] = "rbxthumb://type=Asset&id=10709813094&w=420&h=420",
	["lucide-corner-up-left"] = "rbxthumb://type=Asset&id=10709813185&w=420&h=420",
	["lucide-corner-up-right"] = "rbxthumb://type=Asset&id=10709813281&w=420&h=420",
	["lucide-cpu"] = "rbxthumb://type=Asset&id=10709813383&w=420&h=420",
	["lucide-croissant"] = "rbxthumb://type=Asset&id=10709818125&w=420&h=420",
	["lucide-crop"] = "rbxthumb://type=Asset&id=10709818245&w=420&h=420",
	["lucide-cross"] = "rbxthumb://type=Asset&id=10709818399&w=420&h=420",
	["lucide-crosshair"] = "rbxthumb://type=Asset&id=10709818534&w=420&h=420",
	["lucide-crown"] = "rbxthumb://type=Asset&id=10709818626&w=420&h=420",
	["lucide-cup-soda"] = "rbxthumb://type=Asset&id=10709818763&w=420&h=420",
	["lucide-curly-braces"] = "rbxthumb://type=Asset&id=10709818847&w=420&h=420",
	["lucide-currency"] = "rbxthumb://type=Asset&id=10709818931&w=420&h=420",
	["lucide-database"] = "rbxthumb://type=Asset&id=10709818996&w=420&h=420",
	["lucide-delete"] = "rbxthumb://type=Asset&id=10709819059&w=420&h=420",
	["lucide-diamond"] = "rbxthumb://type=Asset&id=10709819149&w=420&h=420",
	["lucide-dice-1"] = "rbxthumb://type=Asset&id=10709819266&w=420&h=420",
	["lucide-dice-2"] = "rbxthumb://type=Asset&id=10709819361&w=420&h=420",
	["lucide-dice-3"] = "rbxthumb://type=Asset&id=10709819508&w=420&h=420",
	["lucide-dice-4"] = "rbxthumb://type=Asset&id=10709819670&w=420&h=420",
	["lucide-dice-5"] = "rbxthumb://type=Asset&id=10709819801&w=420&h=420",
	["lucide-dice-6"] = "rbxthumb://type=Asset&id=10709819896&w=420&h=420",
	["lucide-dices"] = "rbxthumb://type=Asset&id=10723343321&w=420&h=420",
	["lucide-diff"] = "rbxthumb://type=Asset&id=10723343416&w=420&h=420",
	["lucide-disc"] = "rbxthumb://type=Asset&id=10723343537&w=420&h=420",
	["lucide-divide"] = "rbxthumb://type=Asset&id=10723343805&w=420&h=420",
	["lucide-divide-circle"] = "rbxthumb://type=Asset&id=10723343636&w=420&h=420",
	["lucide-divide-square"] = "rbxthumb://type=Asset&id=10723343737&w=420&h=420",
	["lucide-dollar-sign"] = "rbxthumb://type=Asset&id=10723343958&w=420&h=420",
	["lucide-download"] = "rbxthumb://type=Asset&id=10723344270&w=420&h=420",
	["lucide-download-cloud"] = "rbxthumb://type=Asset&id=10723344088&w=420&h=420",
	["lucide-droplet"] = "rbxthumb://type=Asset&id=10723344432&w=420&h=420",
	["lucide-droplets"] = "rbxthumb://type=Asset&id=10734883356&w=420&h=420",
	["lucide-drumstick"] = "rbxthumb://type=Asset&id=10723344737&w=420&h=420",
	["lucide-edit"] = "rbxthumb://type=Asset&id=10734883598&w=420&h=420",
	["lucide-edit-2"] = "rbxthumb://type=Asset&id=10723344885&w=420&h=420",
	["lucide-edit-3"] = "rbxthumb://type=Asset&id=10723345088&w=420&h=420",
	["lucide-egg"] = "rbxthumb://type=Asset&id=10723345518&w=420&h=420",
	["lucide-egg-fried"] = "rbxthumb://type=Asset&id=10723345347&w=420&h=420",
	["lucide-electricity"] = "rbxthumb://type=Asset&id=10723345749&w=420&h=420",
	["lucide-electricity-off"] = "rbxthumb://type=Asset&id=10723345643&w=420&h=420",
	["lucide-equal"] = "rbxthumb://type=Asset&id=10723345990&w=420&h=420",
	["lucide-equal-not"] = "rbxthumb://type=Asset&id=10723345866&w=420&h=420",
	["lucide-eraser"] = "rbxthumb://type=Asset&id=10723346158&w=420&h=420",
	["lucide-euro"] = "rbxthumb://type=Asset&id=10723346372&w=420&h=420",
	["lucide-expand"] = "rbxthumb://type=Asset&id=10723346553&w=420&h=420",
	["lucide-external-link"] = "rbxthumb://type=Asset&id=10723346684&w=420&h=420",
	["lucide-eye"] = "rbxthumb://type=Asset&id=10723346959&w=420&h=420",
	["lucide-eye-off"] = "rbxthumb://type=Asset&id=10723346871&w=420&h=420",
	["lucide-factory"] = "rbxthumb://type=Asset&id=10723347051&w=420&h=420",
	["lucide-fan"] = "rbxthumb://type=Asset&id=10723354359&w=420&h=420",
	["lucide-fast-forward"] = "rbxthumb://type=Asset&id=10723354521&w=420&h=420",
	["lucide-feather"] = "rbxthumb://type=Asset&id=10723354671&w=420&h=420",
	["lucide-figma"] = "rbxthumb://type=Asset&id=10723354801&w=420&h=420",
	["lucide-file"] = "rbxthumb://type=Asset&id=10723374641&w=420&h=420",
	["lucide-file-archive"] = "rbxthumb://type=Asset&id=10723354921&w=420&h=420",
	["lucide-file-audio"] = "rbxthumb://type=Asset&id=10723355148&w=420&h=420",
	["lucide-file-audio-2"] = "rbxthumb://type=Asset&id=10723355026&w=420&h=420",
	["lucide-file-axis-3d"] = "rbxthumb://type=Asset&id=10723355272&w=420&h=420",
	["lucide-file-badge"] = "rbxthumb://type=Asset&id=10723355622&w=420&h=420",
	["lucide-file-badge-2"] = "rbxthumb://type=Asset&id=10723355451&w=420&h=420",
	["lucide-file-bar-chart"] = "rbxthumb://type=Asset&id=10723355887&w=420&h=420",
	["lucide-file-bar-chart-2"] = "rbxthumb://type=Asset&id=10723355746&w=420&h=420",
	["lucide-file-box"] = "rbxthumb://type=Asset&id=10723355989&w=420&h=420",
	["lucide-file-check"] = "rbxthumb://type=Asset&id=10723356210&w=420&h=420",
	["lucide-file-check-2"] = "rbxthumb://type=Asset&id=10723356100&w=420&h=420",
	["lucide-file-clock"] = "rbxthumb://type=Asset&id=10723356329&w=420&h=420",
	["lucide-file-code"] = "rbxthumb://type=Asset&id=10723356507&w=420&h=420",
	["lucide-file-cog"] = "rbxthumb://type=Asset&id=10723356830&w=420&h=420",
	["lucide-file-cog-2"] = "rbxthumb://type=Asset&id=10723356676&w=420&h=420",
	["lucide-file-diff"] = "rbxthumb://type=Asset&id=10723357039&w=420&h=420",
	["lucide-file-digit"] = "rbxthumb://type=Asset&id=10723357151&w=420&h=420",
	["lucide-file-down"] = "rbxthumb://type=Asset&id=10723357322&w=420&h=420",
	["lucide-file-edit"] = "rbxthumb://type=Asset&id=10723357495&w=420&h=420",
	["lucide-file-heart"] = "rbxthumb://type=Asset&id=10723357637&w=420&h=420",
	["lucide-file-image"] = "rbxthumb://type=Asset&id=10723357790&w=420&h=420",
	["lucide-file-input"] = "rbxthumb://type=Asset&id=10723357933&w=420&h=420",
	["lucide-file-json"] = "rbxthumb://type=Asset&id=10723364435&w=420&h=420",
	["lucide-file-json-2"] = "rbxthumb://type=Asset&id=10723364361&w=420&h=420",
	["lucide-file-key"] = "rbxthumb://type=Asset&id=10723364605&w=420&h=420",
	["lucide-file-key-2"] = "rbxthumb://type=Asset&id=10723364515&w=420&h=420",
	["lucide-file-line-chart"] = "rbxthumb://type=Asset&id=10723364725&w=420&h=420",
	["lucide-file-lock"] = "rbxthumb://type=Asset&id=10723364957&w=420&h=420",
	["lucide-file-lock-2"] = "rbxthumb://type=Asset&id=10723364861&w=420&h=420",
	["lucide-file-minus"] = "rbxthumb://type=Asset&id=10723365254&w=420&h=420",
	["lucide-file-minus-2"] = "rbxthumb://type=Asset&id=10723365086&w=420&h=420",
	["lucide-file-output"] = "rbxthumb://type=Asset&id=10723365457&w=420&h=420",
	["lucide-file-pie-chart"] = "rbxthumb://type=Asset&id=10723365598&w=420&h=420",
	["lucide-file-plus"] = "rbxthumb://type=Asset&id=10723365877&w=420&h=420",
	["lucide-file-plus-2"] = "rbxthumb://type=Asset&id=10723365766&w=420&h=420",
	["lucide-file-question"] = "rbxthumb://type=Asset&id=10723365987&w=420&h=420",
	["lucide-file-scan"] = "rbxthumb://type=Asset&id=10723366167&w=420&h=420",
	["lucide-file-search"] = "rbxthumb://type=Asset&id=10723366550&w=420&h=420",
	["lucide-file-search-2"] = "rbxthumb://type=Asset&id=10723366340&w=420&h=420",
	["lucide-file-signature"] = "rbxthumb://type=Asset&id=10723366741&w=420&h=420",
	["lucide-file-spreadsheet"] = "rbxthumb://type=Asset&id=10723366962&w=420&h=420",
	["lucide-file-symlink"] = "rbxthumb://type=Asset&id=10723367098&w=420&h=420",
	["lucide-file-terminal"] = "rbxthumb://type=Asset&id=10723367244&w=420&h=420",
	["lucide-file-text"] = "rbxthumb://type=Asset&id=10723367380&w=420&h=420",
	["lucide-file-type"] = "rbxthumb://type=Asset&id=10723367606&w=420&h=420",
	["lucide-file-type-2"] = "rbxthumb://type=Asset&id=10723367509&w=420&h=420",
	["lucide-file-up"] = "rbxthumb://type=Asset&id=10723367734&w=420&h=420",
	["lucide-file-video"] = "rbxthumb://type=Asset&id=10723373884&w=420&h=420",
	["lucide-file-video-2"] = "rbxthumb://type=Asset&id=10723367834&w=420&h=420",
	["lucide-file-volume"] = "rbxthumb://type=Asset&id=10723374172&w=420&h=420",
	["lucide-file-volume-2"] = "rbxthumb://type=Asset&id=10723374030&w=420&h=420",
	["lucide-file-x"] = "rbxthumb://type=Asset&id=10723374544&w=420&h=420",
	["lucide-file-x-2"] = "rbxthumb://type=Asset&id=10723374378&w=420&h=420",
	["lucide-files"] = "rbxthumb://type=Asset&id=10723374759&w=420&h=420",
	["lucide-film"] = "rbxthumb://type=Asset&id=10723374981&w=420&h=420",
	["lucide-filter"] = "rbxthumb://type=Asset&id=10723375128&w=420&h=420",
	["lucide-flag"] = "rbxthumb://type=Asset&id=10723375890&w=420&h=420",
	["lucide-flag-off"] = "rbxthumb://type=Asset&id=10723375443&w=420&h=420",
	["lucide-flag-triangle-left"] = "rbxthumb://type=Asset&id=10723375608&w=420&h=420",
	["lucide-flag-triangle-right"] = "rbxthumb://type=Asset&id=10723375727&w=420&h=420",
	["lucide-flame"] = "rbxthumb://type=Asset&id=10723376114&w=420&h=420",
	["lucide-flashlight"] = "rbxthumb://type=Asset&id=10723376471&w=420&h=420",
	["lucide-flashlight-off"] = "rbxthumb://type=Asset&id=10723376365&w=420&h=420",
	["lucide-flask-conical"] = "rbxthumb://type=Asset&id=10734883986&w=420&h=420",
	["lucide-flask-round"] = "rbxthumb://type=Asset&id=10723376614&w=420&h=420",
	["lucide-flip-horizontal"] = "rbxthumb://type=Asset&id=10723376884&w=420&h=420",
	["lucide-flip-horizontal-2"] = "rbxthumb://type=Asset&id=10723376745&w=420&h=420",
	["lucide-flip-vertical"] = "rbxthumb://type=Asset&id=10723377138&w=420&h=420",
	["lucide-flip-vertical-2"] = "rbxthumb://type=Asset&id=10723377026&w=420&h=420",
	["lucide-flower"] = "rbxthumb://type=Asset&id=10747830374&w=420&h=420",
	["lucide-flower-2"] = "rbxthumb://type=Asset&id=10723377305&w=420&h=420",
	["lucide-focus"] = "rbxthumb://type=Asset&id=10723377537&w=420&h=420",
	["lucide-folder"] = "rbxthumb://type=Asset&id=10723387563&w=420&h=420",
	["lucide-folder-archive"] = "rbxthumb://type=Asset&id=10723384478&w=420&h=420",
	["lucide-folder-check"] = "rbxthumb://type=Asset&id=10723384605&w=420&h=420",
	["lucide-folder-clock"] = "rbxthumb://type=Asset&id=10723384731&w=420&h=420",
	["lucide-folder-closed"] = "rbxthumb://type=Asset&id=10723384893&w=420&h=420",
	["lucide-folder-cog"] = "rbxthumb://type=Asset&id=10723385213&w=420&h=420",
	["lucide-folder-cog-2"] = "rbxthumb://type=Asset&id=10723385036&w=420&h=420",
	["lucide-folder-down"] = "rbxthumb://type=Asset&id=10723385338&w=420&h=420",
	["lucide-folder-edit"] = "rbxthumb://type=Asset&id=10723385445&w=420&h=420",
	["lucide-folder-heart"] = "rbxthumb://type=Asset&id=10723385545&w=420&h=420",
	["lucide-folder-input"] = "rbxthumb://type=Asset&id=10723385721&w=420&h=420",
	["lucide-folder-key"] = "rbxthumb://type=Asset&id=10723385848&w=420&h=420",
	["lucide-folder-lock"] = "rbxthumb://type=Asset&id=10723386005&w=420&h=420",
	["lucide-folder-minus"] = "rbxthumb://type=Asset&id=10723386127&w=420&h=420",
	["lucide-folder-open"] = "rbxthumb://type=Asset&id=10723386277&w=420&h=420",
	["lucide-folder-output"] = "rbxthumb://type=Asset&id=10723386386&w=420&h=420",
	["lucide-folder-plus"] = "rbxthumb://type=Asset&id=10723386531&w=420&h=420",
	["lucide-folder-search"] = "rbxthumb://type=Asset&id=10723386787&w=420&h=420",
	["lucide-folder-search-2"] = "rbxthumb://type=Asset&id=10723386674&w=420&h=420",
	["lucide-folder-symlink"] = "rbxthumb://type=Asset&id=10723386930&w=420&h=420",
	["lucide-folder-tree"] = "rbxthumb://type=Asset&id=10723387085&w=420&h=420",
	["lucide-folder-up"] = "rbxthumb://type=Asset&id=10723387265&w=420&h=420",
	["lucide-folder-x"] = "rbxthumb://type=Asset&id=10723387448&w=420&h=420",
	["lucide-folders"] = "rbxthumb://type=Asset&id=10723387721&w=420&h=420",
	["lucide-form-input"] = "rbxthumb://type=Asset&id=10723387841&w=420&h=420",
	["lucide-forward"] = "rbxthumb://type=Asset&id=10723388016&w=420&h=420",
	["lucide-frame"] = "rbxthumb://type=Asset&id=10723394389&w=420&h=420",
	["lucide-framer"] = "rbxthumb://type=Asset&id=10723394565&w=420&h=420",
	["lucide-frown"] = "rbxthumb://type=Asset&id=10723394681&w=420&h=420",
	["lucide-fuel"] = "rbxthumb://type=Asset&id=10723394846&w=420&h=420",
	["lucide-function-square"] = "rbxthumb://type=Asset&id=10723395041&w=420&h=420",
	["lucide-gamepad"] = "rbxthumb://type=Asset&id=10723395457&w=420&h=420",
	["lucide-gamepad-2"] = "rbxthumb://type=Asset&id=10723395215&w=420&h=420",
	["lucide-gauge"] = "rbxthumb://type=Asset&id=10723395708&w=420&h=420",
	["lucide-gavel"] = "rbxthumb://type=Asset&id=10723395896&w=420&h=420",
	["lucide-gem"] = "rbxthumb://type=Asset&id=10723396000&w=420&h=420",
	["lucide-ghost"] = "rbxthumb://type=Asset&id=10723396107&w=420&h=420",
	["lucide-gift"] = "rbxthumb://type=Asset&id=10723396402&w=420&h=420",
	["lucide-gift-card"] = "rbxthumb://type=Asset&id=10723396225&w=420&h=420",
	["lucide-git-branch"] = "rbxthumb://type=Asset&id=10723396676&w=420&h=420",
	["lucide-git-branch-plus"] = "rbxthumb://type=Asset&id=10723396542&w=420&h=420",
	["lucide-git-commit"] = "rbxthumb://type=Asset&id=10723396812&w=420&h=420",
	["lucide-git-compare"] = "rbxthumb://type=Asset&id=10723396954&w=420&h=420",
	["lucide-git-fork"] = "rbxthumb://type=Asset&id=10723397049&w=420&h=420",
	["lucide-git-merge"] = "rbxthumb://type=Asset&id=10723397165&w=420&h=420",
	["lucide-git-pull-request"] = "rbxthumb://type=Asset&id=10723397431&w=420&h=420",
	["lucide-git-pull-request-closed"] = "rbxthumb://type=Asset&id=10723397268&w=420&h=420",
	["lucide-git-pull-request-draft"] = "rbxthumb://type=Asset&id=10734884302&w=420&h=420",
	["lucide-glass"] = "rbxthumb://type=Asset&id=10723397788&w=420&h=420",
	["lucide-glass-2"] = "rbxthumb://type=Asset&id=10723397529&w=420&h=420",
	["lucide-glass-water"] = "rbxthumb://type=Asset&id=10723397678&w=420&h=420",
	["lucide-glasses"] = "rbxthumb://type=Asset&id=10723397895&w=420&h=420",
	["lucide-globe"] = "rbxthumb://type=Asset&id=10723404337&w=420&h=420",
	["lucide-globe-2"] = "rbxthumb://type=Asset&id=10723398002&w=420&h=420",
	["lucide-grab"] = "rbxthumb://type=Asset&id=10723404472&w=420&h=420",
	["lucide-graduation-cap"] = "rbxthumb://type=Asset&id=10723404691&w=420&h=420",
	["lucide-grape"] = "rbxthumb://type=Asset&id=10723404822&w=420&h=420",
	["lucide-grid"] = "rbxthumb://type=Asset&id=10723404936&w=420&h=420",
	["lucide-grip-horizontal"] = "rbxthumb://type=Asset&id=10723405089&w=420&h=420",
	["lucide-grip-vertical"] = "rbxthumb://type=Asset&id=10723405236&w=420&h=420",
	["lucide-hammer"] = "rbxthumb://type=Asset&id=10723405360&w=420&h=420",
	["lucide-hand"] = "rbxthumb://type=Asset&id=10723405649&w=420&h=420",
	["lucide-hand-metal"] = "rbxthumb://type=Asset&id=10723405508&w=420&h=420",
	["lucide-hard-drive"] = "rbxthumb://type=Asset&id=10723405749&w=420&h=420",
	["lucide-hard-hat"] = "rbxthumb://type=Asset&id=10723405859&w=420&h=420",
	["lucide-hash"] = "rbxthumb://type=Asset&id=10723405975&w=420&h=420",
	["lucide-haze"] = "rbxthumb://type=Asset&id=10723406078&w=420&h=420",
	["lucide-headphones"] = "rbxthumb://type=Asset&id=10723406165&w=420&h=420",
	["lucide-heart"] = "rbxthumb://type=Asset&id=10723406885&w=420&h=420",
	["lucide-heart-crack"] = "rbxthumb://type=Asset&id=10723406299&w=420&h=420",
	["lucide-heart-handshake"] = "rbxthumb://type=Asset&id=10723406480&w=420&h=420",
	["lucide-heart-off"] = "rbxthumb://type=Asset&id=10723406662&w=420&h=420",
	["lucide-heart-pulse"] = "rbxthumb://type=Asset&id=10723406795&w=420&h=420",
	["lucide-help-circle"] = "rbxthumb://type=Asset&id=10723406988&w=420&h=420",
	["lucide-hexagon"] = "rbxthumb://type=Asset&id=10723407092&w=420&h=420",
	["lucide-highlighter"] = "rbxthumb://type=Asset&id=10723407192&w=420&h=420",
	["lucide-history"] = "rbxthumb://type=Asset&id=10723407335&w=420&h=420",
	["lucide-home"] = "rbxthumb://type=Asset&id=10723407389&w=420&h=420",
	["lucide-hourglass"] = "rbxthumb://type=Asset&id=10723407498&w=420&h=420",
	["lucide-ice-cream"] = "rbxthumb://type=Asset&id=10723414308&w=420&h=420",
	["lucide-image"] = "rbxthumb://type=Asset&id=10723415040&w=420&h=420",
	["lucide-image-minus"] = "rbxthumb://type=Asset&id=10723414487&w=420&h=420",
	["lucide-image-off"] = "rbxthumb://type=Asset&id=10723414677&w=420&h=420",
	["lucide-image-plus"] = "rbxthumb://type=Asset&id=10723414827&w=420&h=420",
	["lucide-import"] = "rbxthumb://type=Asset&id=10723415205&w=420&h=420",
	["lucide-inbox"] = "rbxthumb://type=Asset&id=10723415335&w=420&h=420",
	["lucide-indent"] = "rbxthumb://type=Asset&id=10723415494&w=420&h=420",
	["lucide-indian-rupee"] = "rbxthumb://type=Asset&id=10723415642&w=420&h=420",
	["lucide-infinity"] = "rbxthumb://type=Asset&id=10723415766&w=420&h=420",
	["lucide-info"] = "rbxthumb://type=Asset&id=10723415903&w=420&h=420",
	["lucide-inspect"] = "rbxthumb://type=Asset&id=10723416057&w=420&h=420",
	["lucide-italic"] = "rbxthumb://type=Asset&id=10723416195&w=420&h=420",
	["lucide-japanese-yen"] = "rbxthumb://type=Asset&id=10723416363&w=420&h=420",
	["lucide-joystick"] = "rbxthumb://type=Asset&id=10723416527&w=420&h=420",
	["lucide-key"] = "rbxthumb://type=Asset&id=10723416652&w=420&h=420",
	["lucide-keyboard"] = "rbxthumb://type=Asset&id=10723416765&w=420&h=420",
	["lucide-lamp"] = "rbxthumb://type=Asset&id=10723417513&w=420&h=420",
	["lucide-lamp-ceiling"] = "rbxthumb://type=Asset&id=10723416922&w=420&h=420",
	["lucide-lamp-desk"] = "rbxthumb://type=Asset&id=10723417016&w=420&h=420",
	["lucide-lamp-floor"] = "rbxthumb://type=Asset&id=10723417131&w=420&h=420",
	["lucide-lamp-wall-down"] = "rbxthumb://type=Asset&id=10723417240&w=420&h=420",
	["lucide-lamp-wall-up"] = "rbxthumb://type=Asset&id=10723417356&w=420&h=420",
	["lucide-landmark"] = "rbxthumb://type=Asset&id=10723417608&w=420&h=420",
	["lucide-languages"] = "rbxthumb://type=Asset&id=10723417703&w=420&h=420",
	["lucide-laptop"] = "rbxthumb://type=Asset&id=10723423881&w=420&h=420",
	["lucide-laptop-2"] = "rbxthumb://type=Asset&id=10723417797&w=420&h=420",
	["lucide-lasso"] = "rbxthumb://type=Asset&id=10723424235&w=420&h=420",
	["lucide-lasso-select"] = "rbxthumb://type=Asset&id=10723424058&w=420&h=420",
	["lucide-laugh"] = "rbxthumb://type=Asset&id=10723424372&w=420&h=420",
	["lucide-layers"] = "rbxthumb://type=Asset&id=10723424505&w=420&h=420",
	["lucide-layout"] = "rbxthumb://type=Asset&id=10723425376&w=420&h=420",
	["lucide-layout-dashboard"] = "rbxthumb://type=Asset&id=10723424646&w=420&h=420",
	["lucide-layout-grid"] = "rbxthumb://type=Asset&id=10723424838&w=420&h=420",
	["lucide-layout-list"] = "rbxthumb://type=Asset&id=10723424963&w=420&h=420",
	["lucide-layout-template"] = "rbxthumb://type=Asset&id=10723425187&w=420&h=420",
	["lucide-leaf"] = "rbxthumb://type=Asset&id=10723425539&w=420&h=420",
	["lucide-library"] = "rbxthumb://type=Asset&id=10723425615&w=420&h=420",
	["lucide-life-buoy"] = "rbxthumb://type=Asset&id=10723425685&w=420&h=420",
	["lucide-lightbulb"] = "rbxthumb://type=Asset&id=10723425852&w=420&h=420",
	["lucide-lightbulb-off"] = "rbxthumb://type=Asset&id=10723425762&w=420&h=420",
	["lucide-line-chart"] = "rbxthumb://type=Asset&id=10723426393&w=420&h=420",
	["lucide-link"] = "rbxthumb://type=Asset&id=10723426722&w=420&h=420",
	["lucide-link-2"] = "rbxthumb://type=Asset&id=10723426595&w=420&h=420",
	["lucide-link-2-off"] = "rbxthumb://type=Asset&id=10723426513&w=420&h=420",
	["lucide-list"] = "rbxthumb://type=Asset&id=10723433811&w=420&h=420",
	["lucide-list-checks"] = "rbxthumb://type=Asset&id=10734884548&w=420&h=420",
	["lucide-list-end"] = "rbxthumb://type=Asset&id=10723426886&w=420&h=420",
	["lucide-list-minus"] = "rbxthumb://type=Asset&id=10723426986&w=420&h=420",
	["lucide-list-music"] = "rbxthumb://type=Asset&id=10723427081&w=420&h=420",
	["lucide-list-ordered"] = "rbxthumb://type=Asset&id=10723427199&w=420&h=420",
	["lucide-list-plus"] = "rbxthumb://type=Asset&id=10723427334&w=420&h=420",
	["lucide-list-start"] = "rbxthumb://type=Asset&id=10723427494&w=420&h=420",
	["lucide-list-video"] = "rbxthumb://type=Asset&id=10723427619&w=420&h=420",
	["lucide-list-x"] = "rbxthumb://type=Asset&id=10723433655&w=420&h=420",
	["lucide-loader"] = "rbxthumb://type=Asset&id=10723434070&w=420&h=420",
	["lucide-loader-2"] = "rbxthumb://type=Asset&id=10723433935&w=420&h=420",
	["lucide-locate"] = "rbxthumb://type=Asset&id=10723434557&w=420&h=420",
	["lucide-locate-fixed"] = "rbxthumb://type=Asset&id=10723434236&w=420&h=420",
	["lucide-locate-off"] = "rbxthumb://type=Asset&id=10723434379&w=420&h=420",
	["lucide-lock"] = "rbxthumb://type=Asset&id=10723434711&w=420&h=420",
	["lucide-log-in"] = "rbxthumb://type=Asset&id=10723434830&w=420&h=420",
	["lucide-log-out"] = "rbxthumb://type=Asset&id=10723434906&w=420&h=420",
	["lucide-luggage"] = "rbxthumb://type=Asset&id=10723434993&w=420&h=420",
	["lucide-magnet"] = "rbxthumb://type=Asset&id=10723435069&w=420&h=420",
	["lucide-mail"] = "rbxthumb://type=Asset&id=10734885430&w=420&h=420",
	["lucide-mail-check"] = "rbxthumb://type=Asset&id=10723435182&w=420&h=420",
	["lucide-mail-minus"] = "rbxthumb://type=Asset&id=10723435261&w=420&h=420",
	["lucide-mail-open"] = "rbxthumb://type=Asset&id=10723435342&w=420&h=420",
	["lucide-mail-plus"] = "rbxthumb://type=Asset&id=10723435443&w=420&h=420",
	["lucide-mail-question"] = "rbxthumb://type=Asset&id=10723435515&w=420&h=420",
	["lucide-mail-search"] = "rbxthumb://type=Asset&id=10734884739&w=420&h=420",
	["lucide-mail-x"] = "rbxthumb://type=Asset&id=10734885247&w=420&h=420",
	["lucide-mails"] = "rbxthumb://type=Asset&id=10734885614&w=420&h=420",
	["lucide-map"] = "rbxthumb://type=Asset&id=10734886202&w=420&h=420",
	["lucide-map-pin"] = "rbxthumb://type=Asset&id=10734886004&w=420&h=420",
	["lucide-map-pin-off"] = "rbxthumb://type=Asset&id=10734885803&w=420&h=420",
	["lucide-maximize"] = "rbxthumb://type=Asset&id=10734886735&w=420&h=420",
	["lucide-maximize-2"] = "rbxthumb://type=Asset&id=10734886496&w=420&h=420",
	["lucide-medal"] = "rbxthumb://type=Asset&id=10734887072&w=420&h=420",
	["lucide-megaphone"] = "rbxthumb://type=Asset&id=10734887454&w=420&h=420",
	["lucide-megaphone-off"] = "rbxthumb://type=Asset&id=10734887311&w=420&h=420",
	["lucide-meh"] = "rbxthumb://type=Asset&id=10734887603&w=420&h=420",
	["lucide-menu"] = "rbxthumb://type=Asset&id=10734887784&w=420&h=420",
	["lucide-message-circle"] = "rbxthumb://type=Asset&id=10734888000&w=420&h=420",
	["lucide-message-square"] = "rbxthumb://type=Asset&id=10734888228&w=420&h=420",
	["lucide-mic"] = "rbxthumb://type=Asset&id=10734888864&w=420&h=420",
	["lucide-mic-2"] = "rbxthumb://type=Asset&id=10734888430&w=420&h=420",
	["lucide-mic-off"] = "rbxthumb://type=Asset&id=10734888646&w=420&h=420",
	["lucide-microscope"] = "rbxthumb://type=Asset&id=10734889106&w=420&h=420",
	["lucide-microwave"] = "rbxthumb://type=Asset&id=10734895076&w=420&h=420",
	["lucide-milestone"] = "rbxthumb://type=Asset&id=10734895310&w=420&h=420",
	["lucide-minimize"] = "rbxthumb://type=Asset&id=10734895698&w=420&h=420",
	["lucide-minimize-2"] = "rbxthumb://type=Asset&id=10734895530&w=420&h=420",
	["lucide-minus"] = "rbxthumb://type=Asset&id=10734896206&w=420&h=420",
	["lucide-minus-circle"] = "rbxthumb://type=Asset&id=10734895856&w=420&h=420",
	["lucide-minus-square"] = "rbxthumb://type=Asset&id=10734896029&w=420&h=420",
	["lucide-monitor"] = "rbxthumb://type=Asset&id=10734896881&w=420&h=420",
	["lucide-monitor-off"] = "rbxthumb://type=Asset&id=10734896360&w=420&h=420",
	["lucide-monitor-speaker"] = "rbxthumb://type=Asset&id=10734896512&w=420&h=420",
	["lucide-moon"] = "rbxthumb://type=Asset&id=10734897102&w=420&h=420",
	["lucide-more-horizontal"] = "rbxthumb://type=Asset&id=10734897250&w=420&h=420",
	["lucide-more-vertical"] = "rbxthumb://type=Asset&id=10734897387&w=420&h=420",
	["lucide-mountain"] = "rbxthumb://type=Asset&id=10734897956&w=420&h=420",
	["lucide-mountain-snow"] = "rbxthumb://type=Asset&id=10734897665&w=420&h=420",
	["lucide-mouse"] = "rbxthumb://type=Asset&id=10734898592&w=420&h=420",
	["lucide-mouse-pointer"] = "rbxthumb://type=Asset&id=10734898476&w=420&h=420",
	["lucide-mouse-pointer-2"] = "rbxthumb://type=Asset&id=10734898194&w=420&h=420",
	["lucide-mouse-pointer-click"] = "rbxthumb://type=Asset&id=10734898355&w=420&h=420",
	["lucide-move"] = "rbxthumb://type=Asset&id=10734900011&w=420&h=420",
	["lucide-move-3d"] = "rbxthumb://type=Asset&id=10734898756&w=420&h=420",
	["lucide-move-diagonal"] = "rbxthumb://type=Asset&id=10734899164&w=420&h=420",
	["lucide-move-diagonal-2"] = "rbxthumb://type=Asset&id=10734898934&w=420&h=420",
	["lucide-move-horizontal"] = "rbxthumb://type=Asset&id=10734899414&w=420&h=420",
	["lucide-move-vertical"] = "rbxthumb://type=Asset&id=10734899821&w=420&h=420",
	["lucide-music"] = "rbxthumb://type=Asset&id=10734905958&w=420&h=420",
	["lucide-music-2"] = "rbxthumb://type=Asset&id=10734900215&w=420&h=420",
	["lucide-music-3"] = "rbxthumb://type=Asset&id=10734905665&w=420&h=420",
	["lucide-music-4"] = "rbxthumb://type=Asset&id=10734905823&w=420&h=420",
	["lucide-navigation"] = "rbxthumb://type=Asset&id=10734906744&w=420&h=420",
	["lucide-navigation-2"] = "rbxthumb://type=Asset&id=10734906332&w=420&h=420",
	["lucide-navigation-2-off"] = "rbxthumb://type=Asset&id=10734906144&w=420&h=420",
	["lucide-navigation-off"] = "rbxthumb://type=Asset&id=10734906580&w=420&h=420",
	["lucide-network"] = "rbxthumb://type=Asset&id=10734906975&w=420&h=420",
	["lucide-newspaper"] = "rbxthumb://type=Asset&id=10734907168&w=420&h=420",
	["lucide-octagon"] = "rbxthumb://type=Asset&id=10734907361&w=420&h=420",
	["lucide-option"] = "rbxthumb://type=Asset&id=10734907649&w=420&h=420",
	["lucide-outdent"] = "rbxthumb://type=Asset&id=10734907933&w=420&h=420",
	["lucide-package"] = "rbxthumb://type=Asset&id=10734909540&w=420&h=420",
	["lucide-package-2"] = "rbxthumb://type=Asset&id=10734908151&w=420&h=420",
	["lucide-package-check"] = "rbxthumb://type=Asset&id=10734908384&w=420&h=420",
	["lucide-package-minus"] = "rbxthumb://type=Asset&id=10734908626&w=420&h=420",
	["lucide-package-open"] = "rbxthumb://type=Asset&id=10734908793&w=420&h=420",
	["lucide-package-plus"] = "rbxthumb://type=Asset&id=10734909016&w=420&h=420",
	["lucide-package-search"] = "rbxthumb://type=Asset&id=10734909196&w=420&h=420",
	["lucide-package-x"] = "rbxthumb://type=Asset&id=10734909375&w=420&h=420",
	["lucide-paint-bucket"] = "rbxthumb://type=Asset&id=10734909847&w=420&h=420",
	["lucide-paintbrush"] = "rbxthumb://type=Asset&id=10734910187&w=420&h=420",
	["lucide-paintbrush-2"] = "rbxthumb://type=Asset&id=10734910030&w=420&h=420",
	["lucide-palette"] = "rbxthumb://type=Asset&id=10734910430&w=420&h=420",
	["lucide-palmtree"] = "rbxthumb://type=Asset&id=10734910680&w=420&h=420",
	["lucide-paperclip"] = "rbxthumb://type=Asset&id=10734910927&w=420&h=420",
	["lucide-party-popper"] = "rbxthumb://type=Asset&id=10734918735&w=420&h=420",
	["lucide-pause"] = "rbxthumb://type=Asset&id=10734919336&w=420&h=420",
	["lucide-pause-circle"] = "rbxthumb://type=Asset&id=10735024209&w=420&h=420",
	["lucide-pause-octagon"] = "rbxthumb://type=Asset&id=10734919143&w=420&h=420",
	["lucide-pen-tool"] = "rbxthumb://type=Asset&id=10734919503&w=420&h=420",
	["lucide-pencil"] = "rbxthumb://type=Asset&id=10734919691&w=420&h=420",
	["lucide-percent"] = "rbxthumb://type=Asset&id=10734919919&w=420&h=420",
	["lucide-person-standing"] = "rbxthumb://type=Asset&id=10734920149&w=420&h=420",
	["lucide-phone"] = "rbxthumb://type=Asset&id=10734921524&w=420&h=420",
	["lucide-phone-call"] = "rbxthumb://type=Asset&id=10734920305&w=420&h=420",
	["lucide-phone-forwarded"] = "rbxthumb://type=Asset&id=10734920508&w=420&h=420",
	["lucide-phone-incoming"] = "rbxthumb://type=Asset&id=10734920694&w=420&h=420",
	["lucide-phone-missed"] = "rbxthumb://type=Asset&id=10734920845&w=420&h=420",
	["lucide-phone-off"] = "rbxthumb://type=Asset&id=10734921077&w=420&h=420",
	["lucide-phone-outgoing"] = "rbxthumb://type=Asset&id=10734921288&w=420&h=420",
	["lucide-pie-chart"] = "rbxthumb://type=Asset&id=10734921727&w=420&h=420",
	["lucide-piggy-bank"] = "rbxthumb://type=Asset&id=10734921935&w=420&h=420",
	["lucide-pin"] = "rbxthumb://type=Asset&id=10734922324&w=420&h=420",
	["lucide-pin-off"] = "rbxthumb://type=Asset&id=10734922180&w=420&h=420",
	["lucide-pipette"] = "rbxthumb://type=Asset&id=10734922497&w=420&h=420",
	["lucide-pizza"] = "rbxthumb://type=Asset&id=10734922774&w=420&h=420",
	["lucide-plane"] = "rbxthumb://type=Asset&id=10734922971&w=420&h=420",
	["lucide-play"] = "rbxthumb://type=Asset&id=10734923549&w=420&h=420",
	["lucide-play-circle"] = "rbxthumb://type=Asset&id=10734923214&w=420&h=420",
	["lucide-plus"] = "rbxthumb://type=Asset&id=10734924532&w=420&h=420",
	["lucide-plus-circle"] = "rbxthumb://type=Asset&id=10734923868&w=420&h=420",
	["lucide-plus-square"] = "rbxthumb://type=Asset&id=10734924219&w=420&h=420",
	["lucide-podcast"] = "rbxthumb://type=Asset&id=10734929553&w=420&h=420",
	["lucide-pointer"] = "rbxthumb://type=Asset&id=10734929723&w=420&h=420",
	["lucide-pound-sterling"] = "rbxthumb://type=Asset&id=10734929981&w=420&h=420",
	["lucide-power"] = "rbxthumb://type=Asset&id=10734930466&w=420&h=420",
	["lucide-power-off"] = "rbxthumb://type=Asset&id=10734930257&w=420&h=420",
	["lucide-puzzle"] = "rbxthumb://type=Asset&id=10734930886&w=420&h=420",
	["lucide-quote"] = "rbxthumb://type=Asset&id=10734931234&w=420&h=420",
	["lucide-radio"] = "rbxthumb://type=Asset&id=10734931596&w=420&h=420",
	["lucide-radio-receiver"] = "rbxthumb://type=Asset&id=10734931402&w=420&h=420",
	["lucide-rectangle-horizontal"] = "rbxthumb://type=Asset&id=10734931777&w=420&h=420",
	["lucide-rectangle-vertical"] = "rbxthumb://type=Asset&id=10734932081&w=420&h=420",
	["lucide-recycle"] = "rbxthumb://type=Asset&id=10734932295&w=420&h=420",
	["lucide-redo"] = "rbxthumb://type=Asset&id=10734932822&w=420&h=420",
	["lucide-redo-2"] = "rbxthumb://type=Asset&id=10734932586&w=420&h=420",
	["lucide-refresh-ccw"] = "rbxthumb://type=Asset&id=10734933056&w=420&h=420",
	["lucide-refresh-cw"] = "rbxthumb://type=Asset&id=10734933222&w=420&h=420",
	["lucide-refrigerator"] = "rbxthumb://type=Asset&id=10734933465&w=420&h=420",
	["lucide-regex"] = "rbxthumb://type=Asset&id=10734933655&w=420&h=420",
	["lucide-repeat"] = "rbxthumb://type=Asset&id=10734933966&w=420&h=420",
	["lucide-repeat-1"] = "rbxthumb://type=Asset&id=10734933826&w=420&h=420",
	["lucide-reply"] = "rbxthumb://type=Asset&id=10734934252&w=420&h=420",
	["lucide-reply-all"] = "rbxthumb://type=Asset&id=10734934132&w=420&h=420",
	["lucide-rewind"] = "rbxthumb://type=Asset&id=10734934347&w=420&h=420",
	["lucide-rocket"] = "rbxthumb://type=Asset&id=10734934585&w=420&h=420",
	["lucide-rocking-chair"] = "rbxthumb://type=Asset&id=10734939942&w=420&h=420",
	["lucide-rotate-3d"] = "rbxthumb://type=Asset&id=10734940107&w=420&h=420",
	["lucide-rotate-ccw"] = "rbxthumb://type=Asset&id=10734940376&w=420&h=420",
	["lucide-rotate-cw"] = "rbxthumb://type=Asset&id=10734940654&w=420&h=420",
	["lucide-rss"] = "rbxthumb://type=Asset&id=10734940825&w=420&h=420",
	["lucide-ruler"] = "rbxthumb://type=Asset&id=10734941018&w=420&h=420",
	["lucide-russian-ruble"] = "rbxthumb://type=Asset&id=10734941199&w=420&h=420",
	["lucide-sailboat"] = "rbxthumb://type=Asset&id=10734941354&w=420&h=420",
	["lucide-save"] = "rbxthumb://type=Asset&id=10734941499&w=420&h=420",
	["lucide-scale"] = "rbxthumb://type=Asset&id=10734941912&w=420&h=420",
	["lucide-scale-3d"] = "rbxthumb://type=Asset&id=10734941739&w=420&h=420",
	["lucide-scaling"] = "rbxthumb://type=Asset&id=10734942072&w=420&h=420",
	["lucide-scan"] = "rbxthumb://type=Asset&id=10734942565&w=420&h=420",
	["lucide-scan-face"] = "rbxthumb://type=Asset&id=10734942198&w=420&h=420",
	["lucide-scan-line"] = "rbxthumb://type=Asset&id=10734942351&w=420&h=420",
	["lucide-scissors"] = "rbxthumb://type=Asset&id=10734942778&w=420&h=420",
	["lucide-screen-share"] = "rbxthumb://type=Asset&id=10734943193&w=420&h=420",
	["lucide-screen-share-off"] = "rbxthumb://type=Asset&id=10734942967&w=420&h=420",
	["lucide-scroll"] = "rbxthumb://type=Asset&id=10734943448&w=420&h=420",
	["lucide-search"] = "rbxthumb://type=Asset&id=10734943674&w=420&h=420",
	["lucide-send"] = "rbxthumb://type=Asset&id=10734943902&w=420&h=420",
	["lucide-separator-horizontal"] = "rbxthumb://type=Asset&id=10734944115&w=420&h=420",
	["lucide-separator-vertical"] = "rbxthumb://type=Asset&id=10734944326&w=420&h=420",
	["lucide-server"] = "rbxthumb://type=Asset&id=10734949856&w=420&h=420",
	["lucide-server-cog"] = "rbxthumb://type=Asset&id=10734944444&w=420&h=420",
	["lucide-server-crash"] = "rbxthumb://type=Asset&id=10734944554&w=420&h=420",
	["lucide-server-off"] = "rbxthumb://type=Asset&id=10734944668&w=420&h=420",
	["lucide-settings"] = "rbxthumb://type=Asset&id=10734950309&w=420&h=420",
	["lucide-settings-2"] = "rbxthumb://type=Asset&id=10734950020&w=420&h=420",
	["lucide-share"] = "rbxthumb://type=Asset&id=10734950813&w=420&h=420",
	["lucide-share-2"] = "rbxthumb://type=Asset&id=10734950553&w=420&h=420",
	["lucide-sheet"] = "rbxthumb://type=Asset&id=10734951038&w=420&h=420",
	["lucide-shield"] = "rbxthumb://type=Asset&id=10734951847&w=420&h=420",
	["lucide-shield-alert"] = "rbxthumb://type=Asset&id=10734951173&w=420&h=420",
	["lucide-shield-check"] = "rbxthumb://type=Asset&id=10734951367&w=420&h=420",
	["lucide-shield-close"] = "rbxthumb://type=Asset&id=10734951535&w=420&h=420",
	["lucide-shield-off"] = "rbxthumb://type=Asset&id=10734951684&w=420&h=420",
	["lucide-shirt"] = "rbxthumb://type=Asset&id=10734952036&w=420&h=420",
	["lucide-shopping-bag"] = "rbxthumb://type=Asset&id=10734952273&w=420&h=420",
	["lucide-shopping-cart"] = "rbxthumb://type=Asset&id=10734952479&w=420&h=420",
	["lucide-shovel"] = "rbxthumb://type=Asset&id=10734952773&w=420&h=420",
	["lucide-shower-head"] = "rbxthumb://type=Asset&id=10734952942&w=420&h=420",
	["lucide-shrink"] = "rbxthumb://type=Asset&id=10734953073&w=420&h=420",
	["lucide-shrub"] = "rbxthumb://type=Asset&id=10734953241&w=420&h=420",
	["lucide-shuffle"] = "rbxthumb://type=Asset&id=10734953451&w=420&h=420",
	["lucide-sidebar"] = "rbxthumb://type=Asset&id=10734954301&w=420&h=420",
	["lucide-sidebar-close"] = "rbxthumb://type=Asset&id=10734953715&w=420&h=420",
	["lucide-sidebar-open"] = "rbxthumb://type=Asset&id=10734954000&w=420&h=420",
	["lucide-sigma"] = "rbxthumb://type=Asset&id=10734954538&w=420&h=420",
	["lucide-signal"] = "rbxthumb://type=Asset&id=10734961133&w=420&h=420",
	["lucide-signal-high"] = "rbxthumb://type=Asset&id=10734954807&w=420&h=420",
	["lucide-signal-low"] = "rbxthumb://type=Asset&id=10734955080&w=420&h=420",
	["lucide-signal-medium"] = "rbxthumb://type=Asset&id=10734955336&w=420&h=420",
	["lucide-signal-zero"] = "rbxthumb://type=Asset&id=10734960878&w=420&h=420",
	["lucide-siren"] = "rbxthumb://type=Asset&id=10734961284&w=420&h=420",
	["lucide-skip-back"] = "rbxthumb://type=Asset&id=10734961526&w=420&h=420",
	["lucide-skip-forward"] = "rbxthumb://type=Asset&id=10734961809&w=420&h=420",
	["lucide-skull"] = "rbxthumb://type=Asset&id=10734962068&w=420&h=420",
	["lucide-slack"] = "rbxthumb://type=Asset&id=10734962339&w=420&h=420",
	["lucide-slash"] = "rbxthumb://type=Asset&id=10734962600&w=420&h=420",
	["lucide-slice"] = "rbxthumb://type=Asset&id=10734963024&w=420&h=420",
	["lucide-sliders"] = "rbxthumb://type=Asset&id=10734963400&w=420&h=420",
	["lucide-sliders-horizontal"] = "rbxthumb://type=Asset&id=10734963191&w=420&h=420",
	["lucide-smartphone"] = "rbxthumb://type=Asset&id=10734963940&w=420&h=420",
	["lucide-smartphone-charging"] = "rbxthumb://type=Asset&id=10734963671&w=420&h=420",
	["lucide-smile"] = "rbxthumb://type=Asset&id=10734964441&w=420&h=420",
	["lucide-smile-plus"] = "rbxthumb://type=Asset&id=10734964188&w=420&h=420",
	["lucide-snowflake"] = "rbxthumb://type=Asset&id=10734964600&w=420&h=420",
	["lucide-sofa"] = "rbxthumb://type=Asset&id=10734964852&w=420&h=420",
	["lucide-sort-asc"] = "rbxthumb://type=Asset&id=10734965115&w=420&h=420",
	["lucide-sort-desc"] = "rbxthumb://type=Asset&id=10734965287&w=420&h=420",
	["lucide-speaker"] = "rbxthumb://type=Asset&id=10734965419&w=420&h=420",
	["lucide-sprout"] = "rbxthumb://type=Asset&id=10734965572&w=420&h=420",
	["lucide-square"] = "rbxthumb://type=Asset&id=10734965702&w=420&h=420",
	["lucide-star"] = "rbxthumb://type=Asset&id=10734966248&w=420&h=420",
	["lucide-star-half"] = "rbxthumb://type=Asset&id=10734965897&w=420&h=420",
	["lucide-star-off"] = "rbxthumb://type=Asset&id=10734966097&w=420&h=420",
	["lucide-stethoscope"] = "rbxthumb://type=Asset&id=10734966384&w=420&h=420",
	["lucide-sticker"] = "rbxthumb://type=Asset&id=10734972234&w=420&h=420",
	["lucide-sticky-note"] = "rbxthumb://type=Asset&id=10734972463&w=420&h=420",
	["lucide-stop-circle"] = "rbxthumb://type=Asset&id=10734972621&w=420&h=420",
	["lucide-stretch-horizontal"] = "rbxthumb://type=Asset&id=10734972862&w=420&h=420",
	["lucide-stretch-vertical"] = "rbxthumb://type=Asset&id=10734973130&w=420&h=420",
	["lucide-strikethrough"] = "rbxthumb://type=Asset&id=10734973290&w=420&h=420",
	["lucide-subscript"] = "rbxthumb://type=Asset&id=10734973457&w=420&h=420",
	["lucide-sun"] = "rbxthumb://type=Asset&id=10734974297&w=420&h=420",
	["lucide-sun-dim"] = "rbxthumb://type=Asset&id=10734973645&w=420&h=420",
	["lucide-sun-medium"] = "rbxthumb://type=Asset&id=10734973778&w=420&h=420",
	["lucide-sun-moon"] = "rbxthumb://type=Asset&id=10734973999&w=420&h=420",
	["lucide-sun-snow"] = "rbxthumb://type=Asset&id=10734974130&w=420&h=420",
	["lucide-sunrise"] = "rbxthumb://type=Asset&id=10734974522&w=420&h=420",
	["lucide-sunset"] = "rbxthumb://type=Asset&id=10734974689&w=420&h=420",
	["lucide-superscript"] = "rbxthumb://type=Asset&id=10734974850&w=420&h=420",
	["lucide-swiss-franc"] = "rbxthumb://type=Asset&id=10734975024&w=420&h=420",
	["lucide-switch-camera"] = "rbxthumb://type=Asset&id=10734975214&w=420&h=420",
	["lucide-sword"] = "rbxthumb://type=Asset&id=10734975486&w=420&h=420",
	["lucide-swords"] = "rbxthumb://type=Asset&id=10734975692&w=420&h=420",
	["lucide-syringe"] = "rbxthumb://type=Asset&id=10734975932&w=420&h=420",
	["lucide-table"] = "rbxthumb://type=Asset&id=10734976230&w=420&h=420",
	["lucide-table-2"] = "rbxthumb://type=Asset&id=10734976097&w=420&h=420",
	["lucide-tablet"] = "rbxthumb://type=Asset&id=10734976394&w=420&h=420",
	["lucide-tag"] = "rbxthumb://type=Asset&id=10734976528&w=420&h=420",
	["lucide-tags"] = "rbxthumb://type=Asset&id=10734976739&w=420&h=420",
	["lucide-target"] = "rbxthumb://type=Asset&id=10734977012&w=420&h=420",
	["lucide-tent"] = "rbxthumb://type=Asset&id=10734981750&w=420&h=420",
	["lucide-terminal"] = "rbxthumb://type=Asset&id=10734982144&w=420&h=420",
	["lucide-terminal-square"] = "rbxthumb://type=Asset&id=10734981995&w=420&h=420",
	["lucide-text-cursor"] = "rbxthumb://type=Asset&id=10734982395&w=420&h=420",
	["lucide-text-cursor-input"] = "rbxthumb://type=Asset&id=10734982297&w=420&h=420",
	["lucide-thermometer"] = "rbxthumb://type=Asset&id=10734983134&w=420&h=420",
	["lucide-thermometer-snowflake"] = "rbxthumb://type=Asset&id=10734982571&w=420&h=420",
	["lucide-thermometer-sun"] = "rbxthumb://type=Asset&id=10734982771&w=420&h=420",
	["lucide-thumbs-down"] = "rbxthumb://type=Asset&id=10734983359&w=420&h=420",
	["lucide-thumbs-up"] = "rbxthumb://type=Asset&id=10734983629&w=420&h=420",
	["lucide-ticket"] = "rbxthumb://type=Asset&id=10734983868&w=420&h=420",
	["lucide-timer"] = "rbxthumb://type=Asset&id=10734984606&w=420&h=420",
	["lucide-timer-off"] = "rbxthumb://type=Asset&id=10734984138&w=420&h=420",
	["lucide-timer-reset"] = "rbxthumb://type=Asset&id=10734984355&w=420&h=420",
	["lucide-toggle-left"] = "rbxthumb://type=Asset&id=10734984834&w=420&h=420",
	["lucide-toggle-right"] = "rbxthumb://type=Asset&id=10734985040&w=420&h=420",
	["lucide-tornado"] = "rbxthumb://type=Asset&id=10734985247&w=420&h=420",
	["lucide-toy-brick"] = "rbxthumb://type=Asset&id=10747361919&w=420&h=420",
	["lucide-train"] = "rbxthumb://type=Asset&id=10747362105&w=420&h=420",
	["lucide-trash"] = "rbxthumb://type=Asset&id=10747362393&w=420&h=420",
	["lucide-trash-2"] = "rbxthumb://type=Asset&id=10747362241&w=420&h=420",
	["lucide-tree-deciduous"] = "rbxthumb://type=Asset&id=10747362534&w=420&h=420",
	["lucide-tree-pine"] = "rbxthumb://type=Asset&id=10747362748&w=420&h=420",
	["lucide-trees"] = "rbxthumb://type=Asset&id=10747363016&w=420&h=420",
	["lucide-trending-down"] = "rbxthumb://type=Asset&id=10747363205&w=420&h=420",
	["lucide-trending-up"] = "rbxthumb://type=Asset&id=10747363465&w=420&h=420",
	["lucide-triangle"] = "rbxthumb://type=Asset&id=10747363621&w=420&h=420",
	["lucide-trophy"] = "rbxthumb://type=Asset&id=10747363809&w=420&h=420",
	["lucide-truck"] = "rbxthumb://type=Asset&id=10747364031&w=420&h=420",
	["lucide-tv"] = "rbxthumb://type=Asset&id=10747364593&w=420&h=420",
	["lucide-tv-2"] = "rbxthumb://type=Asset&id=10747364302&w=420&h=420",
	["lucide-type"] = "rbxthumb://type=Asset&id=10747364761&w=420&h=420",
	["lucide-umbrella"] = "rbxthumb://type=Asset&id=10747364971&w=420&h=420",
	["lucide-underline"] = "rbxthumb://type=Asset&id=10747365191&w=420&h=420",
	["lucide-undo"] = "rbxthumb://type=Asset&id=10747365484&w=420&h=420",
	["lucide-undo-2"] = "rbxthumb://type=Asset&id=10747365359&w=420&h=420",
	["lucide-unlink"] = "rbxthumb://type=Asset&id=10747365771&w=420&h=420",
	["lucide-unlink-2"] = "rbxthumb://type=Asset&id=10747397871&w=420&h=420",
	["lucide-unlock"] = "rbxthumb://type=Asset&id=10747366027&w=420&h=420",
	["lucide-upload"] = "rbxthumb://type=Asset&id=10747366434&w=420&h=420",
	["lucide-upload-cloud"] = "rbxthumb://type=Asset&id=10747366266&w=420&h=420",
	["lucide-usb"] = "rbxthumb://type=Asset&id=10747366606&w=420&h=420",
	["lucide-user"] = "rbxthumb://type=Asset&id=10747373176&w=420&h=420",
	["lucide-user-check"] = "rbxthumb://type=Asset&id=10747371901&w=420&h=420",
	["lucide-user-cog"] = "rbxthumb://type=Asset&id=10747372167&w=420&h=420",
	["lucide-user-minus"] = "rbxthumb://type=Asset&id=10747372346&w=420&h=420",
	["lucide-user-plus"] = "rbxthumb://type=Asset&id=10747372702&w=420&h=420",
	["lucide-user-x"] = "rbxthumb://type=Asset&id=10747372992&w=420&h=420",
	["lucide-users"] = "rbxthumb://type=Asset&id=10747373426&w=420&h=420",
	["lucide-utensils"] = "rbxthumb://type=Asset&id=10747373821&w=420&h=420",
	["lucide-utensils-crossed"] = "rbxthumb://type=Asset&id=10747373629&w=420&h=420",
	["lucide-venetian-mask"] = "rbxthumb://type=Asset&id=10747374003&w=420&h=420",
	["lucide-verified"] = "rbxthumb://type=Asset&id=10747374131&w=420&h=420",
	["lucide-vibrate"] = "rbxthumb://type=Asset&id=10747374489&w=420&h=420",
	["lucide-vibrate-off"] = "rbxthumb://type=Asset&id=10747374269&w=420&h=420",
	["lucide-video"] = "rbxthumb://type=Asset&id=10747374938&w=420&h=420",
	["lucide-video-off"] = "rbxthumb://type=Asset&id=10747374721&w=420&h=420",
	["lucide-view"] = "rbxthumb://type=Asset&id=10747375132&w=420&h=420",
	["lucide-voicemail"] = "rbxthumb://type=Asset&id=10747375281&w=420&h=420",
	["lucide-volume"] = "rbxthumb://type=Asset&id=10747376008&w=420&h=420",
	["lucide-volume-1"] = "rbxthumb://type=Asset&id=10747375450&w=420&h=420",
	["lucide-volume-2"] = "rbxthumb://type=Asset&id=10747375679&w=420&h=420",
	["lucide-volume-x"] = "rbxthumb://type=Asset&id=10747375880&w=420&h=420",
	["lucide-wallet"] = "rbxthumb://type=Asset&id=10747376205&w=420&h=420",
	["lucide-wand"] = "rbxthumb://type=Asset&id=10747376565&w=420&h=420",
	["lucide-wand-2"] = "rbxthumb://type=Asset&id=10747376349&w=420&h=420",
	["lucide-watch"] = "rbxthumb://type=Asset&id=10747376722&w=420&h=420",
	["lucide-waves"] = "rbxthumb://type=Asset&id=10747376931&w=420&h=420",
	["lucide-webcam"] = "rbxthumb://type=Asset&id=10747381992&w=420&h=420",
	["lucide-wifi"] = "rbxthumb://type=Asset&id=10747382504&w=420&h=420",
	["lucide-wifi-off"] = "rbxthumb://type=Asset&id=10747382268&w=420&h=420",
	["lucide-wind"] = "rbxthumb://type=Asset&id=10747382750&w=420&h=420",
	["lucide-wrap-text"] = "rbxthumb://type=Asset&id=10747383065&w=420&h=420",
	["lucide-wrench"] = "rbxthumb://type=Asset&id=10747383470&w=420&h=420",
	["lucide-x"] = "rbxthumb://type=Asset&id=10747384394&w=420&h=420",
	["lucide-x-circle"] = "rbxthumb://type=Asset&id=10747383819&w=420&h=420",
	["lucide-x-octagon"] = "rbxthumb://type=Asset&id=10747384037&w=420&h=420",
	["lucide-x-square"] = "rbxthumb://type=Asset&id=10747384217&w=420&h=420",
	["lucide-zoom-in"] = "rbxthumb://type=Asset&id=10747384552&w=420&h=420",
	["lucide-zoom-out"] = "rbxthumb://type=Asset&id=10747384679&w=420&h=420",
}
function redzlib.GetIcon(name)
	if type(name) ~= "string" then return nil end
	return redzlib.Icons[name] or redzlib.Icons[string.lower(name)]
end

local transparencyBase = {}
local function RegisterTransparency(obj) end
local function ApplyTransparencyFactor(factor) end

local function ButtonFrame(Container, Title, Description, HolderSize, Translation, DescTranslation)
	local titleBi = ResolveBilingual(Title, Translation)
	local descBi = nil
	if type(Description) == "table" and (Description.ar or Description.en) then
		descBi = ResolveBilingual(Description, DescTranslation)
	elseif Description ~= nil and Description ~= "" then
		descBi = ResolveBilingual(Description, DescTranslation)
	else
		descBi = { ar = "", en = "" }
	end
	local TitleL = Create("TextLabel", {
		FontFace = UIFontFace,
		TextColor3 = Theme["Color Text"],
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		TextWrapped = true,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "",
		RichText = true,
		ZIndex = 15
	})
	BindBilingual(TitleL, titleBi, true)
	local DescL = Create("TextLabel", {
		FontFace = UIFontFace,
		TextColor3 = ThemeColors.LightGray,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		TextWrapped = true,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "",
		RichText = true,
		ZIndex = 15
	})
	BindBilingual(DescL, descBi, false)
	local TransL = Create("TextLabel", {
		FontFace = UIFontFace,
		TextColor3 = ThemeColors.LightGray,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		TextWrapped = true,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "",
		Visible = false,
		RichText = true,
		ZIndex = 15
	})
	local Frame = Create("TextButton", Container, {
		Size = UDim2.new(1, -20, 0, 34),
		AutomaticSize = Enum.AutomaticSize.Y,
		Name = "Option",
		Text = "",
		BackgroundColor3 = ThemeColors.ButtonNormal,
		AutoButtonColor = false,
		ZIndex = 14
	})
	redzlib.Elements["Corner"](Frame, UDim.new(0, 8))
	ApplyMetallicBorder(Frame, 2.1)
	local inner = Instance.new("Frame")
	inner.Name = "JooInner"
	inner.Size = UDim2.new(1, -2, 0, 1)
	inner.Position = UDim2.new(0, 1, 0, 1)
	inner.BackgroundColor3 = ThemeColors.PureWhite
	inner.BackgroundTransparency = 0.82
	inner.BorderSizePixel = 0
	inner.ZIndex = 15
	inner.Parent = Frame
	StyleInteractive(Frame)
	local LabelHolder = Create("Frame", Frame, {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = HolderSize,
		Position = UDim2.new(0, 12, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		ZIndex = 15
	}, {
		Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 3) }),
		Create("UIPadding", { PaddingBottom = UDim.new(0, 8), PaddingTop = UDim.new(0, 8) }),
		TitleL,
		TransL,
		DescL
	})
	local Label = {}
	function Label:SetTitle(t)
		if type(t) == "table" then
			local bi = ResolveBilingual(t, nil)
			BindBilingual(TitleL, bi, true)
		elseif type(t) == "string" and t:gsub(" ", ""):len() > 0 then
			TitleL.Text = t
			pcall(function() TitleL.FontFace = ZenixFontForText(t) end)
		end
	end
	function Label:SetDesc(d)
		if type(d) == "table" then
			local bi = ResolveBilingual(d, nil)
			BindBilingual(DescL, bi, false)
		elseif type(d) == "string" and d:gsub(" ", ""):len() > 0 then
			DescL.Text = d
			DescL.Visible = true
		else
			DescL.Visible = false
			DescL.Text = ""
		end
	end
	return Frame, Label
end

local activeNotifications = {}
local function CreateNotification(text, duration)
	local title = D().notifyTitle
	duration = duration or 6
	local displayText = text
	if type(text) == "table" then
		local bi = ResolveBilingual(text, nil)
		if currentLang == "ar" then displayText = bi.ar else displayText = bi.en end
	elseif type(text) ~= "string" then
		displayText = tostring(text)
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ZenixNotify_" .. tick()
	gui.Parent = playerGui
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 282, 0, 73)
	frame.Position = UDim2.new(1, 10, 1, 10)
	frame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.ZIndex = 100
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
	ApplyMetallicBorder(frame, 1.6)
	frame.Parent = gui
	local topBorder = Instance.new("Frame")
	topBorder.Size = UDim2.new(1, 0, 0, 2)
	topBorder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	topBorder.BorderSizePixel = 0
	topBorder.ZIndex = 101
	topBorder.Parent = frame
	local progressBar = Instance.new("Frame")
	progressBar.Size = UDim2.new(1, 0, 0, 3)
	progressBar.Position = UDim2.new(0, 0, 1, -3)
	progressBar.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
	progressBar.BorderSizePixel = 0
	progressBar.ZIndex = 101
	progressBar.Parent = frame
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -16, 0, 24)
	titleLabel.Position = UDim2.new(0, 8, 0, 6)
	titleLabel.Text = title
	titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLabel.TextSize = 13
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.BackgroundTransparency = 1
	titleLabel.FontFace = UIFontFace
	titleLabel.ZIndex = 101
	titleLabel.Parent = frame
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1, -16, 0, 22)
	textLabel.Position = UDim2.new(0, 8, 0, 32)
	textLabel.Text = displayText
	textLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	textLabel.TextSize = 11
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextWrapped = true
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = UIFontFace
	textLabel.ZIndex = 101
	textLabel.Parent = frame
	SafeSpawn(function()
		local startTime = tick()
		while tick() - startTime < duration and frame.Parent do
			progressBar.Size = UDim2.new(1 - (tick() - startTime) / duration, 0, 0, 3)
			task.wait()
		end
	end)
	local function RepositionNotifications()
		for idx, notif in ipairs(activeNotifications) do
			if notif.frame and notif.frame.Parent then
				local targetY = -83 - (idx - 1) * 83
				notif.frame:TweenPosition(UDim2.new(1, -292, 1, targetY), "Out", "Back", 0.5, true)
			end
		end
	end
	SafeInsert(activeNotifications, { frame = frame, gui = gui })
	RepositionNotifications()
	SafeDelay(duration, function()
		if frame.Parent then
			local targetPos = UDim2.new(1, 20, 1, frame.Position.Y.Offset)
			frame:TweenPosition(targetPos, "In", "Back", 0.45, true)
			task.wait(0.45)
			gui:Destroy()
		end
		for i, notif in ipairs(activeNotifications) do
			if notif.frame == frame then table.remove(activeNotifications, i) break end
		end
		RepositionNotifications()
	end)
	return frame
end

ScreenGuiHub = Create("ScreenGui", playerGui, {
	Name = "ZenixDarkJoker_Final_Version",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, { Create("UIScale", { Scale = UIScale, Name = "Scale" }) })
local ScreenFind = playerGui:FindFirstChild(ScreenGuiHub.Name)
if ScreenFind and ScreenFind ~= ScreenGuiHub then ScreenFind:Destroy() end

local MusicEnabled = true
local MusicPhase = "intro"
local MusicPausedByHide = false
local MusicPausedPhase = "intro"
local MusicPausedTime = 0
local IntroElapsed = 0
local MusicIntroSound = nil
local MusicLoopSound = nil
local MusicButtonRef = nil
local MUSIC_PLAYING_IMAGE = "rbxthumb://type=Asset&id=118344544185512&w=420&h=420"
local MUSIC_STOPPED_IMAGE = "rbxthumb://type=Asset&id=128835255389731&w=420&h=420"
local function UpdateMusicButtonImage()
	if MusicButtonRef then
		MusicButtonRef.Image = MusicEnabled and MUSIC_PLAYING_IMAGE or MUSIC_STOPPED_IMAGE
		MusicButtonRef.ImageColor3 = MusicEnabled and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 180)
	end
end
local function SwitchToLoop()
	if MusicPhase ~= "intro" then return end
	if not MusicEnabled then return end
	MusicPhase = "loop"
	pcall(function() MusicIntroSound:Stop() end)
	if MusicLoopSound then
		MusicLoopSound.TimePosition = 0
		MusicLoopSound:Play()
	end
end
local function StartMusicFromBeginning()
	if not MusicIntroSound or not MusicLoopSound then return end
	pcall(function() MusicIntroSound:Stop() end)
	pcall(function() MusicLoopSound:Stop() end)
	MusicPhase = "intro"
	IntroElapsed = 0
	MusicPausedByHide = false
	MusicPausedPhase = "intro"
	MusicPausedTime = 0
	MusicIntroSound.TimePosition = 0
	MusicLoopSound.TimePosition = 0
	MusicIntroSound:Play()
	UpdateMusicButtonImage()
end
local function PauseMusicForHide()
	if not MusicEnabled then return end
	if MusicPausedByHide then return end
	if MusicPhase == "intro" and MusicIntroSound and MusicIntroSound.IsPlaying then
		MusicPausedPhase = "intro"
		MusicPausedTime = MusicIntroSound.TimePosition
		pcall(function() MusicIntroSound:Pause() end)
		MusicPausedByHide = true
	elseif MusicPhase == "loop" and MusicLoopSound and MusicLoopSound.IsPlaying then
		MusicPausedPhase = "loop"
		MusicPausedTime = MusicLoopSound.TimePosition
		pcall(function() MusicLoopSound:Pause() end)
		MusicPausedByHide = true
	end
end
local function ResumeMusicFromPause()
	if not MusicEnabled then return end
	if not MusicPausedByHide then return end
	MusicPausedByHide = false
	if MusicPausedPhase == "intro" and MusicIntroSound then
		MusicPhase = "intro"
		MusicIntroSound.TimePosition = MusicPausedTime
		IntroElapsed = MusicPausedTime
		MusicIntroSound:Resume()
	elseif MusicPausedPhase == "loop" and MusicLoopSound then
		MusicPhase = "loop"
		MusicLoopSound.TimePosition = MusicPausedTime
		MusicLoopSound:Resume()
	end
end
do
	MusicIntroSound = Instance.new("Sound")
	MusicIntroSound.Name = "ZenixMusicIntro"
	MusicIntroSound.SoundId = "rbxassetid://105793641680364"
	MusicIntroSound.Volume = 0.5
	MusicIntroSound.Looped = false
	MusicIntroSound.PlaybackSpeed = 1
	MusicIntroSound.Parent = ScreenGuiHub
	MusicLoopSound = Instance.new("Sound")
	MusicLoopSound.Name = "ZenixMusicLoop"
	MusicLoopSound.SoundId = "rbxassetid://1848028342"
	MusicLoopSound.Volume = 0.5
	MusicLoopSound.Looped = true
	MusicLoopSound.PlaybackSpeed = 1
	MusicLoopSound.Parent = ScreenGuiHub
	SafeConnect(MusicIntroSound.Ended, function()
		if MusicEnabled and MusicPhase == "intro" and not MusicPausedByHide then
			SwitchToLoop()
		end
	end)
	SafeConnect(RunService.Heartbeat, function()
		if not MusicEnabled then return end
		if MusicPausedByHide then return end
		if MusicPhase == "intro" and MusicIntroSound and MusicIntroSound.IsPlaying then
			if MusicIntroSound.TimePosition >= 6 then
				SwitchToLoop()
			end
		end
	end)
end

MainHubFrame = Create("ImageLabel", ScreenGuiHub, {
	Size = UDim2.fromOffset(HUB_W, HUB_H),
	Position = UDim2.new(0.5, 0, 0.5, 28),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Visible = false,
	Active = true,
	Name = "Hub",
	ZIndex = 1
})
local GlowOuter = Create("Frame", MainHubFrame, {
	Name = "GlowOuter",
	Size = UDim2.new(1, 34, 1, 34),
	Position = (DeviceType == "Phone") and UDim2.new(0.5, 0, 0.5, 25) or UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = ThemeColors.PureWhite,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 0
})
Create("UICorner", GlowOuter, { CornerRadius = UDim.new(0, 24) })
Create("UIGradient", GlowOuter, {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ThemeColors.PureWhite),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 120, 120)),
		ColorSequenceKeypoint.new(1, ThemeColors.DeepBlack)
	}),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.45),
		NumberSequenceKeypoint.new(0.5, 0.65),
		NumberSequenceKeypoint.new(1, 0.25)
	})
})
local GlowMid = Create("Frame", MainHubFrame, {
	Name = "GlowMid",
	Size = UDim2.new(1, 14, 1, 14),
	Position = (DeviceType == "Phone") and UDim2.new(0.5, 0, 0.5, 25) or UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = ThemeColors.PureWhite,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 0
})
Create("UICorner", GlowMid, { CornerRadius = UDim.new(0, 14) })
Create("UIGradient", GlowMid, {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ThemeColors.PureWhite),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 120, 120)),
		ColorSequenceKeypoint.new(1, ThemeColors.DeepBlack)
	}),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(0.5, 0.5),
		NumberSequenceKeypoint.new(1, 0.1)
	})
})
local GlowStroke = Create("UIStroke", MainHubFrame, {
	Color = ThemeColors.PureWhite,
	Thickness = 7,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	LineJoinMode = Enum.LineJoinMode.Round,
	Transparency = 0.55
})
Create("UIGradient", GlowStroke, {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ThemeColors.PureWhite),
		ColorSequenceKeypoint.new(1, ThemeColors.DeepBlack)
	})
})
local WindowBackground = Create("ImageLabel", MainHubFrame, {
	Name = "WindowBackground",
	Size = UDim2.new(1, 0, 1, 0),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundTransparency = 0,
	Image = "rbxthumb://type=Asset&id=115546808060232&w=420&h=420",
	ImageTransparency = 0.1,
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 0
})
redzlib.Elements["Corner"](WindowBackground, UDim.new(0, 8))
local CloudImage = Instance.new("ImageLabel", MainHubFrame)
CloudImage.Size = UDim2.new(0, 190, 0, 190)
CloudImage.Position = UDim2.new(1, -100, 0, -96)
CloudImage.AnchorPoint = Vector2.new(0.5, 0.5)
CloudImage.Image = "rbxthumb://type=Asset&id=79765384238686&w=420&h=420"
CloudImage.BackgroundTransparency = 1
CloudImage.ZIndex = 0
CloudImage.Name = "Cloud"

local ParticleContainer = Instance.new("Frame")
ParticleContainer.Name = "Particles"
ParticleContainer.Size = UDim2.new(1, -redzlib.Save.TabSize, 1, -28)
ParticleContainer.Position = UDim2.new(1, 0, 1, 0)
ParticleContainer.AnchorPoint = Vector2.new(1, 1)
ParticleContainer.BackgroundTransparency = 1
ParticleContainer.ClipsDescendants = true
ParticleContainer.ZIndex = 2
Instance.new("UICorner", ParticleContainer).CornerRadius = UDim.new(0, 8)
ParticleContainer.Parent = MainHubFrame
local liveParticles = {}
local particleConfig = { MaxParticles = 30, SpawnRate = 0.1, SizeMin = 6, SizeMax = 10, SpeedMin = 15, SpeedMax = 25, Lifetime = 6 }
local lastParticleSpawn = 0
local function spawnThemeParticle()
	if #liveParticles >= particleConfig.MaxParticles then return end
	local area = ParticleContainer.AbsoluteSize
	if area.X < 12 or area.Y < 12 then return end
	local size = math.random(particleConfig.SizeMin, particleConfig.SizeMax)
	local speed = math.random(particleConfig.SpeedMin, particleConfig.SpeedMax)
	local useWhite = (#liveParticles % 2 == 0)
	local color = useWhite and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0)
	local x = math.random(10, math.max(11, math.floor(area.X - 10)))
	local y = area.Y + 20
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(size, size)
	frame.Position = UDim2.fromOffset(x, y)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ZIndex = 2
	frame.Parent = ParticleContainer
	Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)
	local glow = Instance.new("Frame")
	glow.Size = UDim2.new(1, 6, 1, 6)
	glow.Position = UDim2.new(0.5, 0, 0.5, 0)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.BackgroundColor3 = color
	glow.BackgroundTransparency = 1
	glow.BorderSizePixel = 0
	glow.ZIndex = 1
	glow.Parent = frame
	Instance.new("UICorner", glow).CornerRadius = UDim.new(1, 0)
	Tween(frame, { BackgroundTransparency = 0.2 }, 0.8)
	Tween(glow, { BackgroundTransparency = 0.7 }, 0.8)
	TweenService:Create(frame, TweenInfo.new(3.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundColor3 = useWhite and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255) }):Play()
	TweenService:Create(glow, TweenInfo.new(3.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundColor3 = useWhite and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255) }):Play()
	SafeInsert(liveParticles, { Frame = frame, Glow = glow, StartTime = tick(), Speed = speed })
end
SafeConnect(RunService.Heartbeat, function()
	if not MainHubFrame.Visible then return end
	for i = #liveParticles, 1, -1 do
		local p = liveParticles[i]
		local age = tick() - p.StartTime
		if age >= particleConfig.Lifetime or p.Frame.Position.Y.Offset < -20 then
			Tween(p.Frame, { BackgroundTransparency = 1 }, 0.5)
			Tween(p.Glow, { BackgroundTransparency = 1 }, 0.5)
			SafeDelay(0.5, function() if p.Frame then p.Frame:Destroy() end end)
			table.remove(liveParticles, i)
		else
			local pos = p.Frame.Position
			p.Frame.Position = UDim2.fromOffset(pos.X.Offset, pos.Y.Offset - p.Speed * 0.016)
			local life = age / particleConfig.Lifetime
			if life > 0.8 then p.Frame.BackgroundTransparency = math.clamp(0.2 + (life - 0.8) / 0.2 * 0.8, 0.2, 1) end
		end
	end
	if tick() - lastParticleSpawn >= particleConfig.SpawnRate then
		lastParticleSpawn = tick()
		spawnThemeParticle()
	end
end)

local Components = Create("Frame", MainHubFrame, {
	Name = "Components",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ZIndex = 10
})
local Stroke = Create("UIStroke", MainHubFrame, {
	Color = Color3.fromRGB(255, 255, 255),
	Thickness = 1.7,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border
})
local StrokeGradient = Create("UIGradient", Stroke, {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	}),
	Rotation = 0
})
SafeInsert(activeGradients, StrokeGradient)
redzlib.Elements["Gradient"](MainHubFrame, { Rotation = 45 })
redzlib.Elements["Corner"](MainHubFrame)

local ToggleButton = Instance.new("ImageButton", ScreenGuiHub)
ToggleButton.Size = UDim2.new(0, 48, 0, 48)
ToggleButton.Position = UDim2.new(0.02, 0, 0.28, 0)
ToggleButton.BackgroundTransparency = 1
ToggleButton.Image = "rbxthumb://type=Asset&id=118443343763821&w=420&h=420"
ToggleButton.ScaleType = Enum.ScaleType.Fit
ToggleButton.ZIndex = 50
ToggleButton.Name = "ZenixToggle"
ToggleButton.AutoButtonColor = false
ToggleButton.Visible = false
ToggleButton.ClipsDescendants = false
Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(0, 8)
ApplyMetallicBorder(ToggleButton, 1.2)
do
	local airStroke = Instance.new("UIStroke")
	airStroke.Color = Color3.fromRGB(255, 255, 255)
	airStroke.Transparency = 0.65
	airStroke.Thickness = 1
	airStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	airStroke.LineJoinMode = Enum.LineJoinMode.Round
	airStroke.Parent = ToggleButton
	local airGlow = Instance.new("UIGradient")
	airGlow.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(180, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)) })
	airGlow.Rotation = 45
	airGlow.Parent = airStroke
end

local function TryTriggerHexagon(force) end

local dragging = false
local dragInput = nil
local clickTimer = 0
local startPos = UDim2.new()
local dragStart = Vector3.new()
SafeConnect(ToggleButton.InputBegan, function(input)
	if not dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
		dragging = true
		dragInput = input
		startPos = ToggleButton.Position
		dragStart = input.Position
		clickTimer = tick()
	end
end)
SafeConnect(UserInputService.InputChanged, function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		local scale = ScreenGuiHub.Scale.Scale
		ToggleButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + (delta.X / scale), startPos.Y.Scale, startPos.Y.Offset + (delta.Y / scale))
	end
end)
SafeConnect(UserInputService.InputEnded, function(input)
	if dragging and input == dragInput then
		dragging = false
		dragInput = nil
		local endPos = input.Position
		if (endPos - dragStart).Magnitude < 15 or (tick() - clickTimer) < 0.2 then
			MainHubFrame.Visible = not MainHubFrame.Visible
			if MainHubFrame.Visible then ResumeMusicFromPause() else PauseMusicForHide() end
		end
	end
end)

local resizeHandle = Create("ImageButton", MainHubFrame, {
	Size = UDim2.new(0, 18, 0, 18),
	Position = UDim2.new(1, -1, 1, -1),
	AnchorPoint = Vector2.new(1, 1),
	BackgroundColor3 = ThemeColors.PureWhite,
	BackgroundTransparency = 0,
	Image = redzlib.GetIcon("arrows-expand") or "rbxthumb://type=Asset&id=122410949695631&w=420&h=420",
	ImageColor3 = ThemeColors.DeepBlack,
	Name = "ResizeHandle",
	ZIndex = 200,
	Active = true,
	AutoButtonColor = false
})
local resizing = false
local resizeStartPos, resizeStartSize

local resizeHitbox = Create("TextButton", MainHubFrame, {
	Size = UDim2.new(0, 27, 0, 27),
	Position = UDim2.new(1, -1, 1, -1),
	AnchorPoint = Vector2.new(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	Active = true,
	Name = "ResizeHitbox",
	ZIndex = 201
})
SafeConnect(resizeHitbox.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		resizing = true
		resizeStartPos = input.Position
		resizeStartSize = MainHubFrame.AbsoluteSize
	end
end)

SafeConnect(resizeHandle.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		resizing = true
		resizeStartPos = input.Position
		resizeStartSize = MainHubFrame.AbsoluteSize
	end
end)
SafeConnect(UserInputService.InputChanged, function(input)
	if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local scale = ScreenGuiHub.Scale.Scale
		local delta = input.Position - resizeStartPos
		local minW, maxW, minH, maxH = 400, 860, 250, 640
		if DeviceType == "Phone" then minW, maxW, minH, maxH = 300, 520, 260, 520 end
		if DeviceType == "Tablet" then minW, maxW, minH, maxH = 400, 720, 300, 600 end
		local newWidth = math.clamp((resizeStartSize.X + delta.X) / scale, minW, maxW)
		local newHeight = math.clamp((resizeStartSize.Y + delta.Y) / scale, minH, maxH)
		MainHubFrame.Size = UDim2.new(0, newWidth, 0, newHeight)
	end
end)
SafeConnect(UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then resizing = false end
end)

local openDropdowns = {}
local function closeAllDropdowns()
	for _, frame in ipairs(openDropdowns) do
		if frame and frame.Parent then frame.Visible = false end
	end
end
local TopBar = Create("Frame", Components, {
	Size = UDim2.new(1, 0, 0, 28),
	BackgroundTransparency = 1,
	Name = "Top Bar",
	ZIndex = 11,
	Active = true
})
MakeDrag(TopBar, MainHubFrame)
local TitleIcon = Instance.new("ImageLabel")
TitleIcon.Name = "TitleIcon"
TitleIcon.Size = UDim2.new(0, 16, 0, 16)
TitleIcon.Position = UDim2.new(0, 8, 0.5, 0)
TitleIcon.AnchorPoint = Vector2.new(0, 0.5)
TitleIcon.BackgroundTransparency = 1
TitleIcon.Image = "rbxthumb://type=Asset&id=83849225265819&w=420&h=420"
TitleIcon.ScaleType = Enum.ScaleType.Fit
TitleIcon.ZIndex = 12
TitleIcon.Parent = TopBar
local Title = Create("TextLabel", TopBar, {
	Position = UDim2.new(0, 30, 0, 1),
	Size = UDim2.new(1, -195, 0, 14),
	Text = "Zenix Dark Joker",
	RichText = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	TextSize = 13,
	TextColor3 = Theme["Color Text"],
	BackgroundTransparency = 1,
	TextTruncate = Enum.TextTruncate.AtEnd,
	FontFace = UIFontFace,
	Name = "Title",
	ZIndex = 12
})
local SubTitle = Create("TextLabel", TopBar, {
	Position = UDim2.new(0, 30, 0, 15),
	Size = UDim2.new(1, -195, 0, 11),
	Text = "by go2mohamed  |  BROOKHAVEN SCRIPT",
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	TextSize = 9,
	TextColor3 = Theme["Color Dark Text"],
	BackgroundTransparency = 1,
	TextTruncate = Enum.TextTruncate.AtEnd,
	FontFace = UIFontFace,
	Name = "SubTitle",
	ZIndex = 12
})

local MainScroll = Create("ScrollingFrame", Components, {
	Size = UDim2.new(0, redzlib.Save.TabSize, 1, -TopBar.Size.Y.Offset),
	ScrollBarImageColor3 = Theme["Color Theme"],
	Position = UDim2.new(0, 0, 1, 0),
	AnchorPoint = Vector2.new(0, 1),
	ScrollBarThickness = 3,
	BackgroundTransparency = 1,
	ScrollBarImageTransparency = 0.2,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = "Y",
	ScrollingDirection = "Y",
	BorderSizePixel = 0,
	Name = "Tab Scroll",
	ZIndex = 11
}, {
	Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 25) }),
	Create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Name = "TabList" })
})
local Containers = Create("Frame", Components, {
	Size = UDim2.new(1, -MainScroll.Size.X.Offset, 1, -TopBar.Size.Y.Offset),
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Name = "Containers",
	ZIndex = 11
})
local currentTabSize = DEFAULT_TAB_SIZE
local Minimized, SaveSize, WaitClick
local tabResizeHandle
local TabResetBtn = Create("ImageButton", ScreenGuiHub, {
	Size = UDim2.new(0, 22, 0, 22),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundColor3 = ThemeColors.PureWhite,
	BackgroundTransparency = 0,
	Image = "rbxthumb://type=Asset&id=10747384394&w=420&h=420",
	ImageColor3 = ThemeColors.DeepBlack,
	Visible = false,
	AutoButtonColor = false,
	Name = "TabReset",
	ZIndex = 80
})
Create("UICorner", TabResetBtn, { CornerRadius = UDim.new(1, 0) })
ApplyMetallicBorder(TabResetBtn, 1.2)

local TabResetHitbox = Create("TextButton", ScreenGuiHub, {
	Size = UDim2.new(0, 30, 0, 30),
	Position = UDim2.new(0, 0, 0, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Text = "",
	Active = true,
	Name = "TabResetHitbox",
	ZIndex = 81
})
SafeConnect(TabResetHitbox.Activated, function() ApplyTabPanelSize(DEFAULT_TAB_SIZE) end)
local function SyncTabResetOutside()
	pcall(function()
		local scale = ScreenGuiHub.Scale and ScreenGuiHub.Scale.Scale or 1
		local hubX = (MainHubFrame.AbsolutePosition.X - ScreenGuiHub.AbsolutePosition.X) / scale
		local hubY = (MainHubFrame.AbsolutePosition.Y - ScreenGuiHub.AbsolutePosition.Y) / scale
		local hubW = MainHubFrame.AbsoluteSize.X / scale
		local hubH = MainHubFrame.AbsoluteSize.Y / scale
		local x = hubX - 32
		local y = hubY + hubH - 14
		TabResetBtn.Position = UDim2.fromOffset(x, y)
		TabResetHitbox.Position = UDim2.fromOffset(x, y)
	end)
	pcall(function() TabResetHitbox.Visible = TabResetBtn.Visible end)
end
local function SyncTabResetHitbox() SyncTabResetOutside() end

local function ApplyTabPanelSize(width)
	currentTabSize = math.clamp(width, 160, 280)
	redzlib.Save.TabSize = currentTabSize
	MainScroll.Size = UDim2.new(0, currentTabSize, 1, -TopBar.Size.Y.Offset)
	Containers.Size = UDim2.new(1, -currentTabSize, 1, -TopBar.Size.Y.Offset)
	if ParticleContainer then ParticleContainer.Size = UDim2.new(1, -currentTabSize, 1, -28) end
	TabResetBtn.Visible = (not Minimized) and math.abs(currentTabSize - DEFAULT_TAB_SIZE) > 4
	SyncTabResetOutside()
	if tabResizeHandle then tabResizeHandle.Position = UDim2.new(0, currentTabSize + 2, 1, -7) end
	pcall(function() SyncTabResetOutside() end)
	pcall(function() if tabResizeHitbox then tabResizeHitbox.Position = UDim2.new(0, currentTabSize + 2, 1, -1) end end)
end
pcall(function()
	MainHubFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(function() SyncTabResetOutside() end)
	MainHubFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() SyncTabResetOutside() end)
	task.defer(function() SyncTabResetOutside() end)
end)
local tabResizing = false
local tabResizeStart, tabResizeWidth
tabResizeHandle = Create("ImageButton", Components, {
	Size = UDim2.new(0, 16, 0, 16),
	Position = UDim2.new(0, currentTabSize + 2, 1, -1),
	AnchorPoint = Vector2.new(1, 1),
	BackgroundColor3 = ThemeColors.PureWhite,
	BackgroundTransparency = 0,
	Image = redzlib.GetIcon("arrows-expand-horizontal") or "rbxthumb://type=Asset&id=133458600060285&w=420&h=420",
	ImageColor3 = ThemeColors.DeepBlack,
	Name = "TabResizeHandle",
	ZIndex = 40,
	Active = true,
	AutoButtonColor = false
})

local tabResizeHitbox = Create("TextButton", Components, {
	Size = UDim2.new(0, 24, 0, 24),
	Position = UDim2.new(0, currentTabSize + 2, 1, -1),
	AnchorPoint = Vector2.new(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	Active = true,
	Name = "TabResizeHitbox",
	ZIndex = 41
})
SafeConnect(tabResizeHitbox.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		tabResizing = true
		tabResizeStart = input.Position
		tabResizeWidth = currentTabSize
	end
end)

SafeConnect(tabResizeHandle.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		tabResizing = true
		tabResizeStart = input.Position
		tabResizeWidth = currentTabSize
	end
end)
SafeConnect(UserInputService.InputChanged, function(input)
	if tabResizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local scale = ScreenGuiHub.Scale.Scale
		local delta = (input.Position.X - tabResizeStart.X) / scale
		ApplyTabPanelSize(tabResizeWidth + delta)
	end
end)
SafeConnect(UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then tabResizing = false end
end)
SafeConnect(TabResetBtn.Activated, function() ApplyTabPanelSize(DEFAULT_TAB_SIZE) end)

local EmptyOverlay = Create("Frame", Containers, {
	Name = "EmptyOverlay",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 20
})
Create("TextLabel", EmptyOverlay, {
	Size = UDim2.new(1, 0, 0, 48),
	Position = UDim2.new(0.5, 0, 0.5, -16),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Text = "★",
	TextColor3 = ThemeColors.SoftWhite,
	TextSize = 34,
	ZIndex = 21
})
local EmptyTabText = Create("TextLabel", EmptyOverlay, {
	Size = UDim2.new(1, 0, 0, 24),
	Position = UDim2.new(0.5, 0, 0.5, 22),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Text = D().emptyTab,
	TextColor3 = ThemeColors.LightGray,
	FontFace = UIFontFace,
	TextSize = 14,
	ZIndex = 21
})
SafeInsert(localizationTargets, function()
	if EmptyTabText.Parent then EmptyTabText.Text = D().emptyTab end
end)

local ButtonsFolder = Create("Folder", TopBar, { Name = "Buttons" })
local CloseButton = Create("ImageButton", {
	Size = UDim2.new(0, 21, 0, 21),
	Position = UDim2.new(1, -10, 0.5),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundTransparency = 1,
	Image = "rbxthumb://type=Asset&id=10747384394&w=420&h=420",
	AutoButtonColor = false,
	Active = true,
	Name = "Close",
	ZIndex = 30
})
local MinimizeButton = Create("ImageButton", {
	Size = UDim2.new(0, 21, 0, 21),
	Position = UDim2.new(1, -35, 0.5),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundTransparency = 1,
	Image = "rbxthumb://type=Asset&id=10734896206&w=420&h=420",
	AutoButtonColor = false,
	Active = true,
	Name = "Minimize",
	ZIndex = 30
})
local LangButton = Create("TextButton", {
	Size = UDim2.new(0, 110, 0, 21),
	Position = UDim2.new(1, -180, 0.5),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundColor3 = ThemeColors.DarkPanel,
	BackgroundTransparency = 0.15,
	Text = "",
	TextColor3 = Theme["Color Text"],
	FontFace = UIFontFace,
	TextSize = 10,
	AutoButtonColor = false,
	Active = true,
	Name = "Language",
	ZIndex = 30
})
redzlib.Elements["Corner"](LangButton, UDim.new(0, 6))
ApplyMetallicBorder(LangButton, 1.2)
local LangIcon = Instance.new("ImageLabel")
LangIcon.Size = UDim2.new(0, 16, 0, 16)
LangIcon.Position = UDim2.new(0, 4, 0.5, 0)
LangIcon.AnchorPoint = Vector2.new(0, 0.5)
LangIcon.BackgroundTransparency = 1
LangIcon.Image = redzlib.GetIcon("languages") or redzlib.GetIcon("globe") or "rbxthumb://type=Asset&id=118443343763821&w=420&h=420"
LangIcon.ImageColor3 = ThemeColors.PureWhite
LangIcon.ScaleType = Enum.ScaleType.Fit
LangIcon.ZIndex = 31
LangIcon.Parent = LangButton
local LangText = Create("TextLabel", {
	Parent = LangButton,
	Size = UDim2.new(1, -24, 1, 0),
	Position = UDim2.new(0, 24, 0, 0),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Theme["Color Text"],
	FontFace = UIFontFace,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	TextTruncate = Enum.TextTruncate.AtEnd,
	RichText = false,
	ZIndex = 31
})
pcall(function() BindBilingual(LangText, { ar = "اختار اللغه", en = "Select language" }, true) end)
local MusicButton = Create("ImageButton", {
	Size = UDim2.new(0, 21, 0, 21),
	Position = UDim2.new(1, -60, 0.5),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundTransparency = 1,
	Image = MUSIC_PLAYING_IMAGE,
	ImageColor3 = Color3.fromRGB(255, 255, 255),
	AutoButtonColor = false,
	Active = true,
	Name = "Music",
	ZIndex = 30
})
MusicButtonRef = MusicButton
UpdateMusicButtonImage()
SafeConnect(MusicButton.Activated, function()
	if MusicEnabled then
		MusicEnabled = false
		MusicPausedByHide = false
		MusicPhase = "intro"
		IntroElapsed = 0
		pcall(function() MusicIntroSound:Stop() end)
		pcall(function() MusicLoopSound:Stop() end)
		if MusicIntroSound then MusicIntroSound.TimePosition = 0 end
		if MusicLoopSound then MusicLoopSound.TimePosition = 0 end
		UpdateMusicButtonImage()
	else
		MusicEnabled = true
		StartMusicFromBeginning()
	end
end)
local FontButton = Create("ImageButton", {
	Size = UDim2.new(0, 21, 0, 21),
	Position = UDim2.new(1, -85, 0.5),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundTransparency = 1,
	Image = redzlib.GetIcon("pencil") or "rbxthumb://type=Asset&id=132145192304391&w=420&h=420",
	ImageColor3 = ThemeColors.PureWhite,
	AutoButtonColor = false,
	Active = true,
	Name = "Font",
	ZIndex = 30
})
SetChildren(ButtonsFolder, { CloseButton, MinimizeButton, LangButton, MusicButton, FontButton })

local langMenuHolder = Create("TextButton", {
	Parent = ScreenGuiHub,
	Name = "LangMenuAntiClick",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	Visible = false,
	ZIndex = 490,
	Active = true
})
local langMenuFrame = Create("Frame", {
	Parent = langMenuHolder,
	Name = "LangMenuFrame",
	Size = UDim2.new(0, 210, 0, 66),
	BackgroundColor3 = ThemeColors.DarkPanel,
	BackgroundTransparency = 0.05,
	AnchorPoint = Vector2.new(0, 0),
	ClipsDescendants = true,
	ZIndex = 500,
	Active = true
})
redzlib.Elements["Corner"](langMenuFrame, UDim.new(0, 8))
ApplyMetallicBorder(langMenuFrame, 1.6)
local langMenuScroll = Create("ScrollingFrame", {
	Parent = langMenuFrame,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = ThemeColors.PureWhite,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	BorderSizePixel = 0,
	ZIndex = 501,
	Active = true
})
Create("UIListLayout", langMenuScroll, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
Create("UIPadding", langMenuScroll, { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) })
local langMenuItems = {}
local function buildLangMenu()
	for _, child in ipairs(langMenuScroll:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
	langMenuItems = {}
	local header = Create("TextLabel", langMenuScroll, {
		Size = UDim2.new(1, 0, 0, 18),
		Text = D().langMenuTitle,
		TextColor3 = Theme["Color Text"],
		FontFace = UIFontFace,
		TextSize = 12,
		BackgroundTransparency = 1,
		ZIndex = 502
	})
	SafeInsert(localizationTargets, function() if header.Parent then header.Text = D().langMenuTitle end end)
	local langs = { { "en", "English" }, { "ar", "arabic" } }
	for _, info in ipairs(langs) do
		local code = info[1]
		local name = info[2]
		local isSel = currentLang == code
		local item = Create("TextButton", langMenuScroll, {
			Size = UDim2.new(1, 0, 0, 26),
			Text = name,
			BackgroundColor3 = isSel and ThemeColors.ButtonHover or ThemeColors.ButtonNormal,
			AutoButtonColor = false,
			TextColor3 = isSel and ThemeColors.PureWhite or Theme["Color Text"],
			FontFace = UIFontFace,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 502
		})
		redzlib.Elements["Corner"](item, UDim.new(0, 6))
		ApplyMetallicBorder(item, 1.2)
		SafeConnect(item.MouseEnter, function() if currentLang ~= code then Tween(item, { BackgroundColor3 = ThemeColors.ButtonHover }, 0.12) end end)
		SafeConnect(item.MouseLeave, function() if currentLang ~= code then Tween(item, { BackgroundColor3 = ThemeColors.ButtonNormal }, 0.12) end end)
		SafeConnect(item.Activated, function()
			ApplyLanguage(code)
			SetWorkspaceLanguage(code)
			langMenuHolder.Visible = false
		end)
		if langMenuItems == nil then langMenuItems = {} end SafeInsert(langMenuItems, { Code = code, Button = item, Label = name })
	end
	langMenuFrame.Size = UDim2.new(0, 210, 0, 90)
end
refreshLangMenuSelection = function()
	for _, it in ipairs(langMenuItems) do
		local isSel = currentLang == it.Code
		it.Button.Text = it.Label
		it.Button.BackgroundColor3 = isSel and ThemeColors.ButtonHover or ThemeColors.ButtonNormal
		it.Button.TextColor3 = isSel and ThemeColors.PureWhite or Theme["Color Text"]
	end
end
local function placeLangMenu()
	local scale = ScreenGuiHub.Scale and ScreenGuiHub.Scale.Scale or 1
	local guiX = ScreenGuiHub.AbsoluteSize.X / scale
	local guiY = ScreenGuiHub.AbsoluteSize.Y / scale
	local hubTop = (MainHubFrame.AbsolutePosition.Y - ScreenGuiHub.AbsolutePosition.Y) / scale
	local hubBottom = hubTop + (MainHubFrame.AbsoluteSize.Y / scale)
	local btnX = (LangButton.AbsolutePosition.X - ScreenGuiHub.AbsolutePosition.X) / scale
	local btnY = (LangButton.AbsolutePosition.Y - ScreenGuiHub.AbsolutePosition.Y) / scale
	local btnW = LangButton.AbsoluteSize.X / scale
	local btnH = LangButton.AbsoluteSize.Y / scale
	local dw = langMenuFrame.Size.X.Offset
	local dh = langMenuFrame.Size.Y.Offset
	local x = btnX
	if x + dw > guiX - 8 then x = guiX - 8 - dw end
	if x < 8 then x = 8 end
	local y
	local anchorY
	if btnY + btnH + dh + 8 <= hubBottom then y = btnY + btnH + 4 anchorY = 0 else y = btnY - 4 anchorY = 1 end
	langMenuFrame.AnchorPoint = Vector2.new(0, anchorY)
	langMenuFrame.Position = UDim2.fromOffset(x, y)
end
buildLangMenu()
SafeConnect(LangButton.Activated, function()
	local wsTxt = GetWorkspaceLanguageText()
	if wsTxt then
		local wl = DetectLanguageFromText(wsTxt)
		if wl ~= currentLang then ApplyLanguage(wl) end
	end
	refreshLangMenuSelection()
	if langMenuHolder.Visible then langMenuHolder.Visible = false else closeAllDropdowns() langMenuHolder.Visible = true task.defer(placeLangMenu) end
end)
SafeConnect(langMenuHolder.Activated, function() langMenuHolder.Visible = false end)
if openDropdowns == nil then openDropdowns = {} end SafeInsert(openDropdowns, langMenuHolder)
SafeConnect(LangButton.MouseEnter, function() Tween(LangButton, { BackgroundTransparency = 0.7 }, 0.1) end)
SafeConnect(LangButton.MouseLeave, function() Tween(LangButton, { BackgroundTransparency = 1 }, 0.1) end)

local fontMenuHolder = Create("TextButton", {
	Parent = ScreenGuiHub,
	Name = "FontMenuAntiClick",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	Visible = false,
	ZIndex = 490,
	Active = true
})
local fontMenuFrame = Create("Frame", {
	Parent = fontMenuHolder,
	Name = "FontMenuFrame",
	Size = UDim2.new(0, 210, 0, 240),
	BackgroundColor3 = ThemeColors.DarkPanel,
	BackgroundTransparency = 0.05,
	AnchorPoint = Vector2.new(0, 0),
	ClipsDescendants = true,
	ZIndex = 500,
	Active = true
})
redzlib.Elements["Corner"](fontMenuFrame, UDim.new(0, 8))
ApplyMetallicBorder(fontMenuFrame, 1.6)
local fontMenuScroll = Create("ScrollingFrame", {
	Parent = fontMenuFrame,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = ThemeColors.PureWhite,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	BorderSizePixel = 0,
	ZIndex = 501,
	Active = true
})
Create("UIListLayout", fontMenuScroll, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
Create("UIPadding", fontMenuScroll, { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) })
local fontMenuItems = {}
local function buildFontMenu()
	for _, child in ipairs(fontMenuScroll:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
	fontMenuItems = {}
	local header = Create("TextLabel", fontMenuScroll, {
		Size = UDim2.new(1, 0, 0, 18),
		Text = D().fontMenuTitle,
		TextColor3 = Theme["Color Text"],
		FontFace = UIFontFace,
		TextSize = 12,
		BackgroundTransparency = 1,
		ZIndex = 502
	})
	SafeInsert(localizationTargets, function() if header.Parent then header.Text = D().fontMenuTitle pcall(function() header.FontFace = ZenixFontForText(header.Text) end) end end)
	for _, font in ipairs(ZenixFonts) do
		local isSel = CurrentFont.Id == font.Id
		local item = Create("TextButton", fontMenuScroll, {
			Size = UDim2.new(1, 0, 0, 22),
			Text = font.Name,
			BackgroundColor3 = isSel and ThemeColors.ButtonHover or ThemeColors.ButtonNormal,
			AutoButtonColor = false,
			TextColor3 = isSel and ThemeColors.PureWhite or Theme["Color Text"],
			FontFace = Font.new("rbxassetid://" .. tostring(font.Id)),
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 502
		})
		item:SetAttribute("ZenixFontPreview", true)
		redzlib.Elements["Corner"](item, UDim.new(0, 6))
		ApplyMetallicBorder(item, 1.2)
		SafeConnect(item.MouseEnter, function() if CurrentFont.Id ~= font.Id then Tween(item, { BackgroundColor3 = ThemeColors.ButtonHover }, 0.12) end end)
		SafeConnect(item.MouseLeave, function() if CurrentFont.Id ~= font.Id then Tween(item, { BackgroundColor3 = ThemeColors.ButtonNormal }, 0.12) end end)
		SafeConnect(item.Activated, function()
			ZenixSetFont(font)
			fontMenuHolder.Visible = false
		end)
		if fontMenuItems == nil then fontMenuItems = {} end SafeInsert(fontMenuItems, { Font = font, Button = item })
	end
end
ZenixRefreshFontMenuSelection = function()
	for _, it in ipairs(fontMenuItems) do
		local isSel = CurrentFont.Id == it.Font.Id
		it.Button.BackgroundColor3 = isSel and ThemeColors.ButtonHover or ThemeColors.ButtonNormal
		it.Button.TextColor3 = isSel and ThemeColors.PureWhite or Theme["Color Text"]
	end
end
local function placeFontMenu()
	local scale = ScreenGuiHub.Scale and ScreenGuiHub.Scale.Scale or 1
	local guiX = ScreenGuiHub.AbsoluteSize.X / scale
	local guiY = ScreenGuiHub.AbsoluteSize.Y / scale
	local hubTop = (MainHubFrame.AbsolutePosition.Y - ScreenGuiHub.AbsolutePosition.Y) / scale
	local hubBottom = hubTop + (MainHubFrame.AbsoluteSize.Y / scale)
	local btnX = (FontButton.AbsolutePosition.X - ScreenGuiHub.AbsolutePosition.X) / scale
	local btnY = (FontButton.AbsolutePosition.Y - ScreenGuiHub.AbsolutePosition.Y) / scale
	local btnW = FontButton.AbsoluteSize.X / scale
	local btnH = FontButton.AbsoluteSize.Y / scale
	local dw = fontMenuFrame.Size.X.Offset
	local dh = fontMenuFrame.Size.Y.Offset
	local x = btnX
	if x + dw > guiX - 8 then x = guiX - 8 - dw end
	if x < 8 then x = 8 end
	local y
	local anchorY
	if btnY + btnH + dh + 8 <= hubBottom then y = btnY + btnH + 4 anchorY = 0 else y = btnY - 4 anchorY = 1 end
	fontMenuFrame.AnchorPoint = Vector2.new(0, anchorY)
	fontMenuFrame.Position = UDim2.fromOffset(x, y)
end
buildFontMenu()
pcall(ZenixRefreshFonts)
SafeConnect(FontButton.Activated, function()
	if fontMenuHolder.Visible then fontMenuHolder.Visible = false else closeAllDropdowns() fontMenuHolder.Visible = true task.defer(placeFontMenu) end
end)
SafeConnect(fontMenuHolder.Activated, function() fontMenuHolder.Visible = false end)
if openDropdowns == nil then openDropdowns = {} end SafeInsert(openDropdowns, fontMenuHolder)
SafeConnect(FontButton.MouseEnter, function() Tween(FontButton, { ImageColor3 = ThemeColors.GoldLight }, 0.1) end)
SafeConnect(FontButton.MouseLeave, function() Tween(FontButton, { ImageColor3 = ThemeColors.PureWhite }, 0.1) end)

local TabContainers = {}
local TabButtons = {}
local TabPages = {}
ZenixApplyEnglishLayout = function()
	pcall(function()
		ApplyTabPanelSize(DEFAULT_TAB_SIZE)
		for _, btn in ipairs(TabButtons) do
			pcall(function()
				btn.Size = UDim2.new(1, 0, 0, 28)
				local lbl = btn:FindFirstChildOfClass("TextLabel")
				if lbl then lbl.Size = UDim2.new(1, -34, 0, 28) lbl.TextSize = 11 lbl.TextWrapped = false end
			end)
		end
	end)
end
pcall(ZenixApplyEnglishLayout)
local function applyTabOrders()
	for i, btn in ipairs(TabButtons) do btn.LayoutOrder = i end
end
local Window = {}
function Window:CloseBtn()
	closeAllDropdowns()
	local dict = D()
	Window:Dialog({
		Title = "Zenix Dark Joker",
		Text = dict.closeQuestion,
		Options = {
			{ dict.yes, function() ScreenGuiHub:Destroy() end },
			{ dict.no }
		}
	})
end
local function SetExtraChrome(vis)
	if resizeHandle then resizeHandle.Visible = vis end
	if tabResizeHandle then tabResizeHandle.Visible = vis end
	if TabResetBtn then TabResetBtn.Visible = vis and math.abs(currentTabSize - DEFAULT_TAB_SIZE) > 4 SyncTabResetOutside() end
end
function Window:MinimizeBtn()
	closeAllDropdowns()
	if WaitClick then return end
	WaitClick = true
	if Minimized then
		MinimizeButton.Image = "rbxthumb://type=Asset&id=10734896206&w=420&h=420"
		CreateTween({ MainHubFrame, "Size", SaveSize, 0.25, true })
		Minimized = false
		SetExtraChrome(true)
	else
		MinimizeButton.Image = "rbxthumb://type=Asset&id=10734924532&w=420&h=420"
		SaveSize = MainHubFrame.Size
		SetExtraChrome(false)
		CreateTween({ MainHubFrame, "Size", UDim2.fromOffset(MainHubFrame.Size.X.Offset, 28), 0.25, true })
		Minimized = true
	end
	WaitClick = false
end
function Window:Dialog(Configs)
	local DTitle = Configs.Title or "Dialog"
	if type(DTitle) == "table" then DTitle = ResolveBilingual(DTitle, Configs.TitleTranslation).ar end
	if type(Configs.Title) == "table" then
		local bi = ResolveBilingual(Configs.Title, Configs.TitleTranslation)
		DTitle = (currentLang == "ar" and bi.ar or bi.en) or bi.ar
	end
	local DText = Configs.Text or ""
	if type(Configs.Text) == "table" then
		local bi = ResolveBilingual(Configs.Text, Configs.TextTranslation)
		DText = (currentLang == "ar" and bi.ar or bi.en) or bi.ar
	end
	local DOptions = Configs.Options or {}
	local Screen = Create("Frame", MainHubFrame, {
		BackgroundTransparency = 1, Active = true, BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0), Name = "Dialog", ZIndex = 100
	})
	local Frame = Create("Frame", Screen, {
		Active = true, Size = UDim2.fromOffset(250, 150), Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(16, 16, 16), ZIndex = 101
	}, {
		Create("TextLabel", {
			FontFace = UIFontFace, Size = UDim2.new(1, 0, 0, 20), Text = DTitle, TextXAlignment = "Left",
			TextColor3 = Theme["Color Text"], TextSize = 15, Position = UDim2.fromOffset(15, 5),
			BackgroundTransparency = 1, ZIndex = 102
		}),
		Create("TextLabel", {
			FontFace = UIFontFace, Size = UDim2.new(1, -25), AutomaticSize = "Y", Text = DText, TextXAlignment = "Left",
			TextColor3 = Theme["Color Dark Text"], TextSize = 12, Position = UDim2.fromOffset(15, 25),
			BackgroundTransparency = 1, TextWrapped = true, ZIndex = 102
		})
	})
	redzlib.Elements["Corner"](Frame)
	ApplyMetallicBorder(Frame, 2)
	local ButtonsHolder = Create("Frame", Frame, {
		Size = UDim2.fromScale(1, 0.35), Position = UDim2.fromScale(0, 1), AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Theme["Color Hub 2"], BackgroundTransparency = 1, ZIndex = 102
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 10), VerticalAlignment = "Center", FillDirection = "Horizontal", HorizontalAlignment = "Center" })
	})
	CreateTween({ Screen, "BackgroundTransparency", 0.6, 0.15 })
	local ButtonCount, Dialog = 1, {}
	function Dialog:Button(Configs)
		local Name = Configs[1] or ""
		if type(Configs[1]) == "table" then
			local bi = ResolveBilingual(Configs[1], Configs.Translation)
			Name = (currentLang == "ar" and bi.ar or bi.en) or bi.ar
		end
		local Callback = Configs[2] or function() end
		ButtonCount = ButtonCount + 1
		local Button = Create("TextButton", ButtonsHolder, {
			Text = Name, FontFace = UIFontFace, TextColor3 = Theme["Color Text"], TextSize = 12,
			BackgroundColor3 = ThemeColors.ButtonNormal, AutoButtonColor = false, ZIndex = 105
		})
		redzlib.Elements["Corner"](Button, UDim.new(0, 6))
		ApplyMetallicBorder(Button, 2)
		StyleInteractive(Button)
		for _, Btn in pairs(ButtonsHolder:GetChildren()) do
			if Btn:IsA("TextButton") then Btn.Size = UDim2.new(1 / ButtonCount, -(((ButtonCount - 1) * 20) / ButtonCount), 0, 32) end
		end
		SafeConnect(Button.Activated, function() Dialog.Close() pcall(Callback) end)
	end
	function Dialog:Close() Screen:Destroy() end
	table.foreach(DOptions, function(_, Button) Dialog:Button(Button) end)
	return Dialog
end
CloseButton.Activated:Connect(Window.CloseBtn)
MinimizeButton.Activated:Connect(Window.MinimizeBtn)
SafeConnect(UserInputService.InputBegan, function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local mouse = UserInputService:GetMouseLocation()
	local raw = Vector2.new(input.Position.X, input.Position.Y)
	local inset = GuiService:GetGuiInset()
	local points = { mouse, raw, raw + inset, raw - inset }
	local inside = false
	for _, frame in ipairs(openDropdowns) do
		if frame and frame.Visible and frame.Parent then
			local abs = frame.AbsolutePosition
			local size = frame.AbsoluteSize
			for _, pos in ipairs(points) do
				if pos.X >= abs.X - 6 and pos.X <= abs.X + size.X + 6 and pos.Y >= abs.Y - 6 and pos.Y <= abs.Y + size.Y + 6 then inside = true break end
			end
			if inside then break end
		end
	end
	if not inside then closeAllDropdowns() end
end)

local function SetTabActive(btn, on)
	Tween(btn, { BackgroundColor3 = on and Color3.fromRGB(26, 26, 26) or ThemeColors.ButtonNormal }, 0.2)
	local bar = btn:FindFirstChild("ActiveBar")
	if bar then Tween(bar, { BackgroundTransparency = on and 0 or 0.82, Size = on and UDim2.new(0, 3, 0, 16) or UDim2.new(0, 3, 0, 7) }, 0.2) end
end
local function refreshTabCanvas()
	local list = MainScroll and MainScroll:FindFirstChild("TabList")
	if list then MainScroll.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 20) end
end
if MainScroll then
	local list = MainScroll:FindFirstChild("TabList")
	if list then list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshTabCanvas) end
	MainScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	MainScroll.ScrollingEnabled = true
end

function CreateTab(TabName, Extra, IsDev)
	local TabTranslation = nil
	local isDevelopers = false
	if IsDev == true then isDevelopers = true end
	if type(TabName) == "table" and (TabName.CreateTab or TabName.MakeTab or TabName.Gui or TabName.Frame or TabName.CloseBtn or TabName.Dialog or TabName.Page or TabName.Button) and Extra ~= nil then
		local realTrans = IsDev
		TabName = Extra
		Extra = realTrans
		IsDev = nil
		if type(Extra) == "string" then TabTranslation = Extra end
		if type(Extra) == "table" then TabTranslation = Extra.Translation or Extra end
	end
	if type(TabName) == "table" and (TabName.ar ~= nil or TabName.en ~= nil) and TabName.Title == nil and TabName.Name == nil and TabName.Text == nil then
		TabTranslation = TabName
		TabName = TabName.ar or TabName.en or ""
	end
	if type(TabName) == "table" then
		if TabName.IsDevelopers or TabName.Developers or TabName.IsDev then isDevelopers = true end
		TabTranslation = TabName.Translation or TabName.En or TabName.English or TabTranslation
		if type(TabName.Title) == "table" then
			TabTranslation = TabName.Title
			TabName = TabName.Title.ar or TabName.Title[1] or ""
		else
			TabName = TabName.Title or TabName.Name or TabName.Text or TabName[1]
		end
	end
	if type(Extra) == "table" then
		TabTranslation = Extra.Translation or Extra
		if Extra.IsDevelopers then isDevelopers = true end
	elseif type(Extra) == "string" and Extra ~= "" then
		TabTranslation = Extra
	end
	if TabName == nil then TabName = "" else TabName = tostring(TabName) end
	local tabBi = ResolveBilingual(TabName, TabTranslation)
	if type(TabName) == "table" then tabBi = ResolveBilingual(TabName, TabTranslation) end
	local TabBtn = Create("TextButton", {
		Parent = MainScroll,
		Size = UDim2.new(1, 0, 0, 28),
		Text = "",
		BackgroundColor3 = ThemeColors.ButtonNormal,
		AutoButtonColor = false,
		ZIndex = 12
	})
	redzlib.Elements["Corner"](TabBtn, UDim.new(0, 8))
	ApplyMetallicBorder(TabBtn, 2.1)
	StyleInteractive(TabBtn)
	TabBtn:SetAttribute("TabName", TabName)
	local userTabIndex = 0
	if isDevelopers then
		userTabIndex = 0
		TabBtn.LayoutOrder = 0
	else
		userTabIndex = #TabButtons
		TabBtn.LayoutOrder = #TabButtons
	end
	TabBtn:SetAttribute("UserTabIndex", userTabIndex)
	TabBtn:SetAttribute("IsDevelopers", isDevelopers)
	local activeBar = Instance.new("Frame")
	activeBar.Name = "ActiveBar"
	activeBar.Size = UDim2.new(0, 3, 0, 7)
	activeBar.Position = UDim2.new(0, 4, 0.5, 0)
	activeBar.AnchorPoint = Vector2.new(0, 0.5)
	activeBar.BackgroundColor3 = ThemeColors.PureWhite
	activeBar.BackgroundTransparency = 0.82
	activeBar.BorderSizePixel = 0
	activeBar.ZIndex = 14
	activeBar.Parent = TabBtn
	Instance.new("UICorner", activeBar).CornerRadius = UDim.new(1, 0)
	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.new(0, 18, 0, 18)
	icon.Position = UDim2.new(0, 12, 0.5, 0)
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.BackgroundTransparency = 1
	if isDevelopers then
		icon.Image = "rbxthumb://type=Asset&id=118443343763821&w=420&h=420"
	else
		icon.Image = "rbxthumb://type=Asset&id=118443343763821&w=420&h=420"
	end
	icon.ScaleType = Enum.ScaleType.Crop
	icon.ZIndex = 13
	icon.Parent = TabBtn
	Instance.new("UICorner", icon).CornerRadius = UDim.new(1, 0)
	local TabNameLabel = Create("TextLabel", {
		Parent = TabBtn,
		Size = UDim2.new(1, -34, 0, 28),
		Position = UDim2.new(0, 31, 0, 0),
		Text = "",
		TextColor3 = Theme["Color Text"],
		FontFace = UIFontFace,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		BackgroundTransparency = 1,
		RichText = false,
		TextWrapped = false,
		ZIndex = 13
	})
	BindBilingual(TabNameLabel, tabBi, true)
	local Page = Create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = "Y",
		ScrollingDirection = "Y",
		BorderSizePixel = 0,
		ZIndex = 12
	})
	Create("UIListLayout", Page, { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
	Create("UIPadding", Page, { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 30) })
	local function pageHasItems()
		for _, child in ipairs(Page:GetChildren()) do if child:IsA("GuiObject") then return true end end
		return false
	end
	local function refreshEmpty()
		if Page.Parent == Containers then EmptyOverlay.Visible = not pageHasItems() end
	end
	Page.ChildAdded:Connect(refreshEmpty)
	Page.ChildRemoved:Connect(refreshEmpty)
	TabPages[TabBtn] = Page
	if TabButtons == nil then TabButtons = {} end SafeInsert(TabButtons, TabBtn)
	if TabContainers == nil then TabContainers = {} end SafeInsert(TabContainers, Page)
	TabBtn.Active = true
	refreshTabCanvas()
	if #TabContainers == 1 then
		Page.Parent = Containers
		SetTabActive(TabBtn, true)
		refreshEmpty()
	end
	SafeConnect(TabBtn.Activated, function()
		closeAllDropdowns()
		for i, p in ipairs(TabContainers) do p.Parent = nil SetTabActive(TabButtons[i], false) end
		Page.Parent = Containers
		SetTabActive(TabBtn, true)
		refreshEmpty()
	end)
	local Tab = {}
	Tab.Button = TabBtn
	Tab.UserTabIndex = userTabIndex
	Tab.IsDevelopers = isDevelopers
	function Tab:AddLabel(Configs, Extra1)
		local text = Configs
		local translation = nil
		local descTranslation = nil
		if type(Configs) == "string" and type(Extra1) == "string" then translation = Extra1 end
		if type(Configs) == "table" then
			text = Configs.Title or Configs.Name or Configs.Text or Configs[1] or ""
			translation = Configs.Translation or Configs.En or Configs.English
			if type(Extra1) == "string" and not translation then translation = Extra1 end
		end
		local bi = ResolveBilingual(text, translation)
		local holder = Create("Frame", {
			Parent = Page,
			Size = UDim2.new(1, -10, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 15
		})
		local label = Create("TextLabel", {
			Parent = holder,
			Size = UDim2.new(1, -10, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.new(0, 5, 0, 0),
			BackgroundTransparency = 1,
			Text = "",
			TextColor3 = Theme["Color Text"],
			FontFace = UIFontFace,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = true,
			RichText = false,
			ZIndex = 15
		})
		BindBilingual(label, bi, true)
		return {
			Set = function(_, value)
				if type(value) == "table" then
					local b2 = ResolveBilingual(value, nil)
					BindBilingual(label, b2, true)
				else
					label.Text = tostring(value or "")
				end
			end,
			Destroy = function() holder:Destroy() end
		}
	end
	function Tab:AddSection(Configs) return Tab:AddLabel(Configs) end
	function Tab:AddBigBox(Configs)
		local height = 200
		local titleRaw = ""
		local titleTrans = nil
		if type(Configs) == "number" then height = Configs
		elseif type(Configs) == "string" then titleRaw = Configs
		elseif type(Configs) == "table" then
			height = Configs.Height or Configs.Length or Configs.H or Configs[2] or 200
			if type(Configs[1]) == "number" then height = Configs[1] end
			titleRaw = Configs.Title or Configs.Name or Configs.Text or Configs[1] or ""
			if type(titleRaw) == "number" then titleRaw = "" end
			titleTrans = Configs.Translation or Configs.En or Configs.English
		end
		if type(height) ~= "number" then height = 200 end
		height = math.clamp(height, 60, 1000)
		local titleBi = ResolveBilingual(titleRaw, titleTrans)
		local holder = Create("Frame", { Parent = Page, Size = UDim2.new(1, -10, 0, height), BackgroundColor3 = ThemeColors.DarkPanel, BackgroundTransparency = 0.1, ZIndex = 15 })
		if not holder then return nil end
		redzlib.Elements["Corner"](holder, UDim.new(0, 10))
		ApplyMetallicBorder(holder, 1.6)
		local titleLabel = Create("TextLabel", { Parent = holder, Size = UDim2.new(1, -20, 0, 22), Position = UDim2.new(0, 10, 0, 6), BackgroundTransparency = 1, Text = "", TextColor3 = Theme["Color Text"], FontFace = UIFontFace, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, RichText = false, ZIndex = 16 })
		if titleLabel then pcall(function() BindBilingual(titleLabel, titleBi, true) end) end
		local heightLabel = Create("TextLabel", { Parent = holder, Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 28), BackgroundTransparency = 1, Text = "الطول: " .. tostring(height) .. " | Height: " .. tostring(height), TextColor3 = ThemeColors.LightGray, FontFace = UIFontFace, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, RichText = false, ZIndex = 16 })
		local content = Create("Frame", { Parent = holder, Size = UDim2.new(1, -20, 1, -52), Position = UDim2.new(0, 10, 0, 48), BackgroundTransparency = 1, ZIndex = 16, Name = "BigBoxContent" })
		local box = {}
		box.Frame = holder
		box.Content = content
		box.Height = height
		function box:AddTitle(tConfigs)
			local txt = ""
			local trans = nil
			local pos = UDim2.new(0, 0, 0, 0)
			local sz = UDim2.new(0, 200, 0, 22)
			local tsize = 13
			if type(tConfigs) == "string" then txt = tConfigs
			elseif type(tConfigs) == "table" then
				txt = tConfigs.Title or tConfigs.Name or tConfigs.Text or tConfigs[1] or ""
				trans = tConfigs.Translation or tConfigs.En or tConfigs.English
				if tConfigs.Position then pos = tConfigs.Position end
				if tConfigs.Pos then pos = tConfigs.Pos end
				if tConfigs.X ~= nil or tConfigs.Y ~= nil then pos = UDim2.new(0, tConfigs.X or 0, 0, tConfigs.Y or 0) end
				if tConfigs.Size then sz = tConfigs.Size end
				if tConfigs.TextSize then tsize = tConfigs.TextSize end
				if tConfigs.Width then sz = UDim2.new(0, tConfigs.Width, 0, sz.Y.Offset) end
				if tConfigs.Height then sz = UDim2.new(0, sz.X.Offset, 0, tConfigs.Height) end
			end
			local bi = ResolveBilingual(txt, trans)
			local lbl = Create("TextLabel", { Parent = content, Size = sz, Position = pos, BackgroundTransparency = 1, Text = "", TextColor3 = Theme["Color Text"], FontFace = UIFontFace, TextSize = tsize, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, RichText = false, ZIndex = 17 })
			if lbl then pcall(function() BindBilingual(lbl, bi, true) end) end
			return lbl
		end
		box.AddLabel = box.AddTitle
		function box:SetHeight(newH)
			if type(newH) ~= "number" then return end
			newH = math.clamp(newH, 60, 1000)
			box.Height = newH
			pcall(function() holder.Size = UDim2.new(1, -10, 0, newH) end)
			pcall(function() if heightLabel then heightLabel.Text = "الطول: " .. tostring(newH) .. " | Height: " .. tostring(newH) end end)
		end
		box.SetLength = box.SetHeight
		function box:Destroy() pcall(function() holder:Destroy() end) end
		return box
	end
	Tab.AddBox = Tab.AddBigBox
	Tab.CreateBigBox = Tab.AddBigBox
	Tab.AddBigBoxFrame = Tab.AddBigBox

	function Tab:AddButton(Configs, Extra1, Extra2)
		if type(Configs) == "string" then
			local t = { [1] = Configs }
			if type(Extra1) == "string" then t.Translation = Extra1 if type(Extra2) == "function" then t.Callback = Extra2 end
			elseif type(Extra1) == "function" then t.Callback = Extra1 end
			Configs = t
		elseif type(Configs) == "table" and type(Extra1) == "function" then Configs.Callback = Configs.Callback or Extra1 end
		local nameRaw = Configs[1] or Configs.Title or Configs.Name or D().defButton
		local cb = Configs.Callback or Configs[2] or function() end
		if type(Configs[1]) == "table" and type(Configs[2]) == "function" then cb = Configs[2] end
		local descRaw = Configs.Desc or Configs.Description or ""
		local descTrans = Configs.DescTranslation or Configs.DescriptionTranslation
		local nameBi = ResolveBilingual(nameRaw, Configs.Translation or Configs.En)
		local descBi = ResolveBilingual(descRaw, descTrans)
		local btn = ButtonFrame(Page, nameBi, descBi, UDim2.new(1, -36), nil, nil)
		local arrow = Create("ImageLabel", btn, {
			Size = UDim2.new(0, 14, 0, 14),
			Position = UDim2.new(1, -12, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxthumb://type=Asset&id=10709791437&w=420&h=420",
			ImageColor3 = ThemeColors.SoftWhite,
			ZIndex = 16
		})
		SafeConnect(btn.Activated, function()
			Tween(arrow, { Rotation = 22, ImageColor3 = ThemeColors.PureWhite }, 0.08)
			SafeDelay(0.1, function() Tween(arrow, { Rotation = 0, ImageColor3 = ThemeColors.SoftWhite }, 0.16) end)
			if type(cb) == "function" then pcall(cb) end
		end)
		return btn
	end
	function Tab:AddToggle(Configs, Extra1, Extra2, Extra3)
		if type(Configs) == "string" then
			local t = { [1] = Configs }
			for _, a in ipairs({ Extra1, Extra2, Extra3 }) do
				if type(a) == "string" then t.Translation = a elseif type(a) == "boolean" then t[2] = a elseif type(a) == "function" then t.Callback = a t[3] = a end
			end
			Configs = t
		elseif type(Configs) == "table" and type(Extra1) == "function" then Configs.Callback = Configs.Callback or Extra1 end
		local nameRaw = Configs[1] or Configs.Title or Configs.Name or D().defToggle
		local default = Configs[2] or Configs.Default or false
		if type(Configs[2]) == "table" then default = Configs.Default or false end
		local cb = Configs.Callback or Configs[3] or function() end
		if type(Configs[3]) == "function" then cb = Configs[3] end
		local descRaw = Configs.Desc or Configs.Description
		local descTrans = Configs.DescTranslation or Configs.DescriptionTranslation
		local nameBi = ResolveBilingual(nameRaw, Configs.Translation or Configs.En)
		local descBi = descRaw and ResolveBilingual(descRaw, descTrans) or { ar = "", en = "" }
		local frame = ButtonFrame(Page, nameBi, descBi, UDim2.new(1, -50), nil, nil)
		local toggle = Create("Frame", {
			Parent = frame,
			Size = UDim2.new(0, 32, 0, 16),
			Position = UDim2.new(1, -10, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = default and Color3.fromRGB(230, 230, 230) or Color3.fromRGB(50, 50, 50),
			ZIndex = 15
		})
		redzlib.Elements["Corner"](toggle, UDim.new(1, 0))
		ApplyMetallicBorder(toggle, 1.6)
		local dot = Create("Frame", {
			Parent = toggle,
			Size = UDim2.new(0, 12, 0, 12),
			Position = default and UDim2.new(1, -14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = default and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(255, 255, 255),
			ZIndex = 16
		})
		redzlib.Elements["Corner"](dot, UDim.new(1, 0))
		local state = default
		local function set(v)
			state = v
			Tween(toggle, { BackgroundColor3 = state and Color3.fromRGB(230, 230, 230) or Color3.fromRGB(50, 50, 50) }, 0.18)
			dot:TweenPosition(state and UDim2.new(1, -14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), "Out", "Quart", 0.2, true)
			Tween(dot, { BackgroundColor3 = state and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(255, 255, 255) }, 0.18)
		end
		SafeConnect(frame.Activated, function()
			set(not state)
			if type(cb) == "function" then pcall(cb, state) end
		end)
		return { SetToggle = set }
	end
	function Tab:AddSlider(Configs, Extra1, Extra2, Extra3, Extra4, Extra5, Extra6, Extra7)
		if type(Configs) == "string" then
			local t = { [1] = Configs }
			if type(Extra1) == "string" then t.Translation = Extra1 t[2] = Extra2 t[3] = Extra3 t[5] = Extra5 t.Callback = Extra6 or Extra7
			elseif type(Extra1) == "number" then t[2] = Extra1 t[3] = Extra2 t[5] = Extra4 t.Callback = Extra5 or Extra6 end
			if type(t.Callback) == "function" then t[6] = t.Callback end
			Configs = t
		elseif type(Configs) == "table" and type(Extra1) == "function" then Configs.Callback = Configs.Callback or Extra1 end
		local nameRaw = Configs[1] or Configs.Title or Configs.Name or D().defSlider
		local min = Configs.Min or Configs[2] or 1
		local max = Configs.Max or Configs[3] or 100
		local default = Configs.Default or Configs[5] or 25
		local cb = Configs.Callback or Configs[6] or function() end
		local descRaw = Configs.Desc or Configs.Description or ""
		local nameBi = ResolveBilingual(nameRaw, Configs.Translation or Configs.En)
		local descBi = ResolveBilingual(descRaw, Configs.DescTranslation)
		local btn = ButtonFrame(Page, nameBi, descBi, UDim2.new(1, -180), nil, nil)
		local bar = Create("Frame", {
			Parent = btn,
			BackgroundColor3 = Color3.fromRGB(40, 40, 40),
			Size = UDim2.new(0, 95, 0, 6),
			Position = UDim2.new(1, -34, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			ZIndex = 15
		})
		redzlib.Elements["Corner"](bar, UDim.new(1, 0))
		ApplyMetallicBorder(bar, 1.5)
		local fill = Create("Frame", {
			Parent = bar,
			BackgroundColor3 = Theme["Color Stroke"],
			Size = UDim2.fromScale((default - min) / math.max(max - min, 1), 1),
			ZIndex = 16
		})
		redzlib.Elements["Corner"](fill, UDim.new(1, 0))
		local icon = Create("Frame", {
			Parent = bar,
			Size = UDim2.new(0, 11, 0, 11),
			BackgroundColor3 = Color3.fromRGB(230, 230, 230),
			Position = UDim2.fromScale((default - min) / math.max(max - min, 1), 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 17
		})
		redzlib.Elements["Corner"](icon, UDim.new(1, 0))
		ApplyMetallicBorder(icon, 1)
		local label = Create("TextLabel", {
			Parent = btn,
			Size = UDim2.new(0, 40, 0, 14),
			Position = UDim2.new(1, -137, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Text = tostring(default),
			TextColor3 = Theme["Color Text"],
			FontFace = UIFontFace,
			TextSize = 10,
			BackgroundTransparency = 1,
			ZIndex = 15
		})
		local function updateSlider(input)
			local ratio = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
			local val = math.floor(min + (ratio * (max - min)))
			label.Text = tostring(val)
			icon.Position = UDim2.fromScale(ratio, 0.5)
			fill.Size = UDim2.fromScale(ratio, 1)
			if type(cb) == "function" then pcall(cb, val) end
		end
		local allowedInputs = { Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch }
		local activeInput = nil
		local function setSliderValue(val)
			val = math.clamp(val, min, max)
			local ratio = (val - min) / math.max(max - min, 1)
			label.Text = tostring(val)
			icon.Position = UDim2.fromScale(ratio, 0.5)
			fill.Size = UDim2.fromScale(ratio, 1)
			if type(cb) == "function" then pcall(cb, val) end
			return val
		end
		local resetBtn = Create("ImageButton", {
			Parent = btn,
			Size = UDim2.new(0, 20, 0, 20),
			Position = UDim2.new(1, -6, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Image = redzlib.GetIcon("lucide-rotate-ccw") or "rbxthumb://type=Asset&id=10734940376&w=420&h=420",
			ImageColor3 = ThemeColors.SoftWhite,
			ScaleType = Enum.ScaleType.Fit,
			BackgroundColor3 = ThemeColors.ButtonNormal,
			AutoButtonColor = false,
			ZIndex = 16
		})
		redzlib.Elements["Corner"](resetBtn, UDim.new(0, 6))
		ApplyMetallicBorder(resetBtn, 1.2)
		StyleInteractive(resetBtn)
		SafeConnect(resetBtn.Activated, function() setSliderValue(default) end)
		SafeConnect(bar.InputBegan, function(input)
			if table.find(allowedInputs, input.UserInputType) then activeInput = input updateSlider(input) end
		end)
		SafeConnect(UserInputService.InputChanged, function(input) if input == activeInput then updateSlider(input) end end)
		SafeConnect(UserInputService.InputEnded, function(input) if input == activeInput then activeInput = nil end end)
		local sliderObj = { Frame = btn, Reset = function() setSliderValue(default) end, SetValue = function(v) setSliderValue(v) end, GetValue = function() return tonumber(label.Text) or default end }
		return sliderObj
	end
	function Tab:AddTextBox(Configs, Extra1, Extra2, Extra3, Extra4)
		if type(Configs) == "string" then
			local t = { [1] = Configs }
			if type(Extra1) == "string" then t.Translation = Extra1 if type(Extra2) == "string" then t[2] = Extra2 end if type(Extra3) == "string" then t.Placeholder = Extra3 end if type(Extra4) == "function" then t.Callback = Extra4 end
			elseif type(Extra1) == "function" then t.Callback = Extra1 end
			Configs = t
		elseif type(Configs) == "table" and type(Extra1) == "function" then Configs.Callback = Configs.Callback or Extra1 end
		local nameRaw = Configs[1] or Configs.Title or Configs.Name or D().defTextBox
		local default = Configs[2] or Configs.Default or ""
		local placeholderRaw = Configs.Placeholder or Configs.PlaceholderText or Configs[3] or D().placeholderWrite
		local placeholderTrans = Configs.PlaceholderTranslation
		local cb = Configs.Callback or Configs[4] or function() end
		if type(Configs[4]) == "function" then cb = Configs[4] end
		local nameBi = ResolveBilingual(nameRaw, Configs.Translation or Configs.En)
		local phBi = ResolveBilingual(placeholderRaw, placeholderTrans)
		if not Configs.Placeholder and not Configs.PlaceholderText then
			phBi = { ar = Languages.ar.dict.placeholderWrite, en = Languages.en.dict.placeholderWrite }
		end
		local btn = ButtonFrame(Page, nameBi, "", UDim2.new(1, -175), nil, nil)
		local boxFrame = Create("Frame", {
			Parent = btn,
			Size = UDim2.new(0, 150, 0, 18),
			Position = UDim2.new(1, -10, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(22, 22, 22),
			ZIndex = 15
		})
		redzlib.Elements["Corner"](boxFrame, UDim.new(0, 5))
		ApplyMetallicBorder(boxFrame, 1.6)
		local box = Create("TextBox", {
			Parent = boxFrame,
			Size = UDim2.new(0.9, 0, 0.85, 0),
			Position = (DeviceType == "Phone") and UDim2.new(0.5, 0, 0.5, 25) or UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Text = default,
			PlaceholderText = (currentLang == "ar" and phBi.ar or phBi.en) or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			FontFace = UIFontFace,
			TextSize = 11,
			ClearTextOnFocus = false,
			ZIndex = 16
		})
		SafeInsert(localizationTargets, function()
			if box.Parent then
				box.PlaceholderText = (currentLang == "ar" and phBi.ar or phBi.en) or ""
			end
		end)
		SafeConnect(box.FocusLost, function()
			if type(cb) == "function" then pcall(cb, box.Text) end
		end)
		local hasTriggeredOnType = false
		box:GetPropertyChangedSignal("Text"):Connect(function()
			if not hasTriggeredOnType and box.Text ~= "" and box:IsFocused() then
				hasTriggeredOnType = true
				SafeDelay(2, function() hasTriggeredOnType = false end)
			end
		end)
		return btn
	end
	local AvatarCache = {}
	local function GetPlayerAvatar(plr)
		if not plr then return "rbxthumb://type=Asset&id=118443343763821&w=420&h=420" end
		if AvatarCache[plr.UserId] then return AvatarCache[plr.UserId] end
		local url = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(plr.UserId) .. "&w=420&h=420"
		AvatarCache[plr.UserId] = url
		return url
	end
	function Tab:AddDropdown(Configs, Extra1, Extra2)
		if type(Configs) == "string" then
			local t = { [1] = Configs }
			if type(Extra1) == "string" then t.Translation = Extra1 end
			if type(Extra1) == "table" then t.Options = Extra1 end
			if type(Extra2) == "table" then t.Options = Extra2 end
			if type(Extra2) == "function" then t.Callback = Extra2 end
			if type(Extra1) == "function" then t.Callback = Extra1 end
			Configs = t
		elseif type(Configs) == "table" and type(Extra1) == "function" then Configs.Callback = Configs.Callback or Extra1 end
		local titleRaw = Configs.Title or Configs[1] or D().defDropdown
		local options = Configs.Options or Configs[2] or {}
		local optionsEn = Configs.OptionsEn or Configs.OptionsEnglish or nil
		local isPlayerDropdown = Configs.IsPlayerDropdown == true or Configs.PlayerDropdown == true or Configs.Players == true
		local cb = Configs.Callback or function() end
		local refreshCb = Configs.Refresh or Configs.RefreshCallback
		local function OptText(opt)
			if type(opt) == "table" then
				local bi = ResolveBilingual(opt, nil)
				return (currentLang == "ar" and bi.ar or bi.en) or ""
			end
			local s = tostring(opt)
			if currentLang == "en" and type(optionsEn) == "table" then
				for i, o in ipairs(options) do
					if tostring(o) == s and type(optionsEn[i]) == "string" and optionsEn[i] ~= "" then
						return optionsEn[i]
					end
				end
			end
			return s
		end
		local selected = options[1] or ""
		local dropdownObj = {}
		local titleBi = ResolveBilingual(titleRaw, Configs.Translation or Configs.En)
		local descBi = ResolveBilingual(Configs.Desc or Configs.Description or "", Configs.DescTranslation)
		local btn = ButtonFrame(Page, titleBi, descBi, UDim2.new(1, -132), nil, nil)
		local valueBtn = Create("TextButton", {
			Parent = btn,
			Size = UDim2.new(0, 122, 0, 26),
			Position = UDim2.new(1, -8, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Text = OptText(selected),
			TextColor3 = Theme["Color Text"],
			FontFace = UIFontFace,
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundColor3 = ThemeColors.ButtonNormal,
			AutoButtonColor = false,
			ZIndex = 16
		})
		redzlib.Elements["Corner"](valueBtn, UDim.new(0, 6))
		ApplyMetallicBorder(valueBtn, 1.4)
		local valueAvatar = Instance.new("ImageLabel")
		valueAvatar.Name = "ValueAvatar"
		valueAvatar.Size = UDim2.new(0, 18, 0, 18)
		valueAvatar.Position = UDim2.new(0, 4, 0.5, 0)
		valueAvatar.AnchorPoint = Vector2.new(0, 0.5)
		valueAvatar.BackgroundTransparency = 1
		valueAvatar.ScaleType = Enum.ScaleType.Crop
		valueAvatar.ZIndex = 17
		valueAvatar.Visible = false
		valueAvatar.Parent = valueBtn
		Instance.new("UICorner", valueAvatar).CornerRadius = UDim.new(1, 0)
		local function updateValueBtn()
			local selPlr = nil
				pcall(function() selPlr = FindPlayerForOpt(selected) end)
				if type(selected) == "string" and (selected == "على نفسك" or selected == "على نفسي" or selected == "self" or selected == "نفسي" or selected == "Yourself") then selPlr = LocalPlayer end
				if selPlr then
					valueAvatar.Image = GetPlayerAvatar(selPlr)
					valueAvatar.Visible = true
					valueBtn.Text = "  " .. (selPlr.DisplayName or selPlr.Name)
					valueBtn.TextXAlignment = Enum.TextXAlignment.Left
				else
					valueAvatar.Visible = false
					valueBtn.TextXAlignment = Enum.TextXAlignment.Center
					valueBtn.Text = OptText(selected)
				end
			end
		SafeInsert(localizationTargets, function()
			if valueBtn.Parent then pcall(updateValueBtn) end
		end)
		local dropdownHolder = Create("TextButton", {
			Parent = ScreenGuiHub,
			Name = "DropdownAntiClick",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			Visible = false,
			ZIndex = 490,
			Active = true
		})
		local dropdownFrame = Create("Frame", {
			Parent = dropdownHolder,
			Name = "DropdownFrame",
			Size = UDim2.new(0, 235, 0, 120),
			BackgroundColor3 = ThemeColors.DarkPanel,
			BackgroundTransparency = 0.05,
			AnchorPoint = Vector2.new(0, 0),
			ClipsDescendants = true,
			ZIndex = 500,
			Active = true
		})
		redzlib.Elements["Corner"](dropdownFrame, UDim.new(0, 8))
		ApplyMetallicBorder(dropdownFrame, 1.6)
		MakeDrag(dropdownFrame, dropdownFrame)
		local dropdownScroll = Create("ScrollingFrame", {
			Parent = dropdownFrame,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = ThemeColors.PureWhite,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			BorderSizePixel = 0,
			ZIndex = 501,
			Active = true
		})
		Create("UIListLayout", dropdownScroll, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
		Create("UIPadding", dropdownScroll, { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) })
		if openDropdowns == nil then openDropdowns = {} end SafeInsert(openDropdowns, dropdownHolder)
		local function FindPlayerForOpt(opt)
			local txt = OptText(opt)
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr.Name == txt or plr.DisplayName == txt or ("@" .. plr.Name) == txt or (type(plr.Name) == "string" and txt ~= "" and string.find(txt, plr.Name, 1, true)) or (type(plr.DisplayName) == "string" and txt ~= "" and string.find(txt, plr.DisplayName, 1, true)) then return plr end
			end
			if type(opt) == "table" then
				if opt.Player then return opt.Player end
				if opt.UserId then for _, plr in ipairs(Players:GetPlayers()) do if plr.UserId == opt.UserId then return plr end end end
			end
			return nil
		end
		local function dropdownHeight(count) local total = 8 for _, o in ipairs(options) do local p = nil pcall(function() p = FindPlayerForOpt(o) end) if not p and type(o) == "string" and (o == "على نفسك" or o == "على نفسي" or o == "self" or o == "نفسي" or o == "Yourself") then p = LocalPlayer end total = total + (p and 40 or 26) + 4 end return math.clamp(total, 44, 240) end
		local function refresh(opts)
			for _, child in ipairs(dropdownScroll:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
			for _, opt in ipairs(opts) do
				local isSel = OptText(opt) == OptText(selected)
				local plr = nil
				pcall(function() plr = FindPlayerForOpt(opt) end)
				if not plr and type(opt) == "string" and (opt == "على نفسك" or opt == "على نفسي" or opt == "self" or opt == "نفسي" or opt == "Yourself") then plr = LocalPlayer end
				local cardH = plr and 40 or 26
				local b = Create("TextButton", dropdownScroll, {
					Size = UDim2.new(1, 0, 0, cardH),
					Text = "",
					BackgroundColor3 = isSel and ThemeColors.ButtonHover or ThemeColors.ButtonNormal,
					AutoButtonColor = false,
					TextColor3 = isSel and ThemeColors.PureWhite or Theme["Color Text"],
					FontFace = UIFontFace,
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 502
				})
				if plr then
					local av = Instance.new("ImageLabel")
					av.Size = UDim2.new(0, 30, 0, 30)
					av.Position = UDim2.new(0, 4, 0.5, 0)
					av.AnchorPoint = Vector2.new(0, 0.5)
					av.BackgroundTransparency = 1
					av.Image = GetPlayerAvatar(plr)
					av.ScaleType = Enum.ScaleType.Crop
					av.ZIndex = 503
					av.Parent = b
					Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
					local nickLbl = Create("TextLabel", {
						Parent = b,
						Size = UDim2.new(1, -40, 0, 15),
						Position = UDim2.new(0, 38, 0, 4),
						BackgroundTransparency = 1,
						Text = plr.DisplayName or plr.Name,
						TextColor3 = isSel and ThemeColors.PureWhite or Theme["Color Text"],
						FontFace = UIFontFace,
						TextSize = 10,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 503
					})
					local userLbl = Create("TextLabel", {
						Parent = b,
						Size = UDim2.new(1, -40, 0, 13),
						Position = UDim2.new(0, 38, 0, 19),
						BackgroundTransparency = 1,
						Text = "@" .. plr.Name,
						TextColor3 = ThemeColors.LightGray,
						FontFace = UIFontFace,
						TextSize = 9,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 503
					})
				else
					local txtLbl = Create("TextLabel", {
						Parent = b,
						Size = UDim2.new(1, -12, 1, 0),
						Position = UDim2.new(0, 6, 0, 0),
						BackgroundTransparency = 1,
						Text = OptText(opt),
						TextColor3 = isSel and ThemeColors.PureWhite or Theme["Color Text"],
						FontFace = UIFontFace,
						TextSize = 11,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 503
					})
				end
				b:SetAttribute("OptValue", OptText(opt))
				redzlib.Elements["Corner"](b, UDim.new(0, 6))
				ApplyMetallicBorder(b, 1.2)
				SafeConnect(b.MouseEnter, function() if b:GetAttribute("OptValue") ~= OptText(selected) then Tween(b, { BackgroundColor3 = ThemeColors.ButtonHover }, 0.12) end end)
				SafeConnect(b.MouseLeave, function() if b:GetAttribute("OptValue") ~= OptText(selected) then Tween(b, { BackgroundColor3 = ThemeColors.ButtonNormal }, 0.12) end end)
				SafeConnect(b.Activated, function()
					selected = opt
					pcall(updateValueBtn)
					dropdownHolder.Visible = false
					for _, other in ipairs(dropdownScroll:GetChildren()) do
						if other:IsA("TextButton") then
							local on = other:GetAttribute("OptValue") == OptText(opt)
							other.BackgroundColor3 = on and ThemeColors.ButtonHover or ThemeColors.ButtonNormal
							other.TextColor3 = on and ThemeColors.PureWhite or Theme["Color Text"]
						end
					end
					if type(cb) == "function" then pcall(cb, opt) end
				end)
			end
			dropdownFrame.Size = UDim2.new(0, 180, 0, dropdownHeight(#opts))
		end
		pcall(refresh, options)
		pcall(updateValueBtn)
		local function placeDropdown()
			local scale = ScreenGuiHub.Scale and ScreenGuiHub.Scale.Scale or 1
			local guiX = ScreenGuiHub.AbsoluteSize.X / scale
			local guiY = ScreenGuiHub.AbsoluteSize.Y / scale
			local hubTop = (MainHubFrame.AbsolutePosition.Y - ScreenGuiHub.AbsolutePosition.Y) / scale
			local hubBottom = hubTop + (MainHubFrame.AbsoluteSize.Y / scale)
			local btnX = (valueBtn.AbsolutePosition.X - ScreenGuiHub.AbsolutePosition.X) / scale
			local btnY = (valueBtn.AbsolutePosition.Y - ScreenGuiHub.AbsolutePosition.Y) / scale
			local btnW = valueBtn.AbsoluteSize.X / scale
			local btnH = valueBtn.AbsoluteSize.Y / scale
			local dw = dropdownFrame.Size.X.Offset
			local dh = dropdownFrame.Size.Y.Offset
			local x = btnX
			if x + dw > guiX - 8 then x = guiX - 8 - dw end
			if x < 8 then x = 8 end
			local y
			local anchorY
			if btnY + btnH + dh + 8 <= hubBottom then y = btnY + btnH + 4 anchorY = 0 elseif btnY - dh - 4 >= hubTop then y = btnY - 4 anchorY = 1 else y = btnY + btnH + 4 anchorY = 0 end
			dropdownFrame.AnchorPoint = Vector2.new(0, anchorY)
			dropdownFrame.Position = UDim2.fromOffset(x, y)
		end
		local function AutoRefreshPlayers()
			local isPlayerDrop = isPlayerDropdown
			if not isPlayerDrop then
				for _, o in ipairs(options) do local okF, found = pcall(FindPlayerForOpt, o) if okF and found then isPlayerDrop = true break end end
			end
			if not isPlayerDrop then
				local tAr = ZenixStripDecor(titleBi.ar or "")
				local tEn = ZenixStripDecor(titleBi.en or "")
				local function hasKw(t, kw) return t ~= "" and string.find(t, kw, 1, true) ~= nil end
				if hasKw(tAr, "لاعب") or hasKw(tAr, "ضحية") or hasKw(tAr, "ضحيه") or hasKw(tAr, "مين") or hasKw(tEn, "Player") or hasKw(tEn, "Victim") or hasKw(tEn, "Target") then isPlayerDrop = true end
			end
			if isPlayerDrop and type(refreshCb) == "function" then pcall(refreshCb, dropdownObj) return true end
			if isPlayerDrop then
				local newOpts = {}
				local hasSelf = false
				for _, o in ipairs(options) do local txt = OptText(o) if txt == "على نفسك" or txt == "على نفسي" or txt == "self" or txt == "نفسي" or txt == "Yourself" then hasSelf = true table.insert(newOpts, o) break end end
				local livePlayers = {}
				for _, plr in ipairs(Players:GetPlayers()) do if plr.Name ~= LocalPlayer.Name then table.insert(livePlayers, plr.Name) end end
				if #livePlayers > 0 then
					for _, n in ipairs(livePlayers) do table.insert(newOpts, n) end
				else
					if not hasSelf then
						local hadEmpty = false
						for _, o in ipairs(options) do local txt = OptText(o) if txt == "لا يوجد لاعبين" or txt == "لا توجد" or txt == "No players" then hadEmpty = true table.insert(newOpts, o) break end end
						if not hadEmpty then table.insert(newOpts, (currentLang == "en" and "No players" or "لا يوجد لاعبين")) end
					end
				end
				if #newOpts > 0 then options = newOpts pcall(refresh, newOpts) end
				return true
			end
			if type(refreshCb) == "function" then pcall(refreshCb, dropdownObj) return true end
			return false
		end
		local function openDropdown()
			pcall(AutoRefreshPlayers)
			closeAllDropdowns()
			dropdownFrame.Size = UDim2.new(0, 235, 0, dropdownHeight(#options))
			dropdownHolder.Visible = true
			task.defer(placeDropdown)
		end
		SafeConnect(btn.Activated, function() if dropdownHolder.Visible then dropdownHolder.Visible = false else openDropdown() end end)
		SafeConnect(valueBtn.Activated, function() if dropdownHolder.Visible then dropdownHolder.Visible = false else openDropdown() end end)
		SafeConnect(dropdownHolder.Activated, function() dropdownHolder.Visible = false end)
		function dropdownObj:Refresh(opts)
			if opts then
				options = opts
				local stillValid = false
				for _, o in ipairs(opts) do if OptText(o) == OptText(selected) then stillValid = true break end end
				if not stillValid then selected = opts[1] or "" end
				pcall(refresh, opts)
				if type(updateValueBtn) == "function" then pcall(updateValueBtn) else valueBtn.Text = OptText(selected) end
			elseif isPlayerDropdown then
				pcall(AutoRefreshPlayers)
			elseif type(refreshCb) == "function" then refreshCb(dropdownObj) end
		end
		function dropdownObj:SetOptions(opts) dropdownObj:Refresh(opts) end
		function dropdownObj:AutoRefresh() AutoRefreshPlayers() end
		pcall(function()
			Players.PlayerAdded:Connect(function() if not dropdownHolder.Visible then AutoRefreshPlayers() end end)
			Players.PlayerRemoved:Connect(function() if not dropdownHolder.Visible then AutoRefreshPlayers() end end)
		end)
		return dropdownObj
	end
	Tab.Page = Page
	Tab.CreateTap = CreateTab
	Tab.MakeTap = CreateTab
	Tab.AddTap = CreateTab
	Tab.Tap = CreateTab
	Tab.AddTab = CreateTab
	Tab.CreateTab = CreateTab
	Tab.MakeTab = CreateTab
	Tab.CreateButton = Tab.AddButton
	Tab.MakeButton = Tab.AddButton
	Tab.AddBtn = Tab.AddButton
	Tab.Btn = Tab.AddButton
	Tab.CreateToggle = Tab.AddToggle
	Tab.MakeToggle = Tab.AddToggle
	Tab.Toggle = Tab.AddToggle
	Tab.CreateSlider = Tab.AddSlider
	Tab.MakeSlider = Tab.AddSlider
	Tab.Slider = Tab.AddSlider
	Tab.CreateTextBox = Tab.AddTextBox
	Tab.MakeTextBox = Tab.AddTextBox
	Tab.TextBox = Tab.AddTextBox
	Tab.CreateDropdown = Tab.AddDropdown
	Tab.MakeDropdown = Tab.AddDropdown
	Tab.Dropdown = Tab.AddDropdown
	Tab.CreateLabel = Tab.AddLabel
	Tab.MakeLabel = Tab.AddLabel
	Tab.Label = Tab.AddLabel
	Tab.CreateSection = Tab.AddSection
	Tab.Section = Tab.AddSection
	Tab.CreateBox = Tab.AddBigBox
	Tab.MakeBox = Tab.AddBigBox
	Tab.Box = Tab.AddBigBox
	return Tab
end

local function CopyText(txt, msg)
	local ok = false
	pcall(function()
		if setclipboard then setclipboard(txt) ok = true
		elseif toclipboard then toclipboard(txt) ok = true end
	end)
	CreateNotification(msg or D().copied, 3)
	return ok
end

local function BuildDevelopersTab()
	local devTab = CreateTab({ Title = { ar = "حقوق", en = "Developers" }, IsDevelopers = true })
	local Page = devTab.Page
	local isPhone = (DeviceType == "Phone")
	local centerSize = isPhone and 84 or 110
	local circlesTop = 8
	local contentH = isPhone and 880 or 720
	local DevContent = Instance.new("Frame")
	DevContent.Name = "DevelopersContent"
	DevContent.Size = UDim2.new(1, -10, 0, contentH)
	DevContent.BackgroundTransparency = 1
	DevContent.ZIndex = 12
	DevContent.Parent = Page

	local function CreatePersonCircle(centerX, topY, size, imageId, nameBi, tiktokLink, tiktokHandle, isDeveloper)
		local circle = Instance.new("Frame")
		circle.Name = "PersonCircle"
		circle.Size = UDim2.fromOffset(size, size)
		circle.Position = UDim2.fromOffset(centerX - size/2, topY)
		circle.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
		circle.BorderSizePixel = 0
		circle.ZIndex = 15
		circle.Parent = DevContent
		Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
		ApplyMetallicBorder(circle, isDeveloper and 3.5 or 2.8)
		local avatar = Instance.new("ImageLabel")
		avatar.Size = UDim2.new(1, -8, 1, -8)
		avatar.Position = UDim2.new(0.5, 0, 0.5, 0)
		avatar.AnchorPoint = Vector2.new(0.5, 0.5)
		avatar.BackgroundTransparency = 1
		avatar.Image = "rbxthumb://type=Asset&id=" .. tostring(imageId) .. "&w=420&h=420"
		avatar.ScaleType = Enum.ScaleType.Crop
		avatar.ZIndex = 16
		avatar.Parent = circle
		Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
		local sparkle = Instance.new("Frame")
		sparkle.Name = "GoldSparkle"
		sparkle.Size = UDim2.fromOffset(isDeveloper and 16 or 12, isDeveloper and 16 or 12)
		sparkle.Position = UDim2.new(0.5, 0, 0, -2)
		sparkle.AnchorPoint = Vector2.new(0.5, 0.5)
		sparkle.Rotation = 45
		sparkle.BackgroundColor3 = ThemeColors.PureWhite
		sparkle.BorderSizePixel = 0
		sparkle.ZIndex = 18
		sparkle.Parent = circle
		Instance.new("UICorner", sparkle).CornerRadius = UDim.new(0, 2)
		local whiteDot = Instance.new("Frame")
		whiteDot.Size = UDim2.fromOffset(6, 6)
		whiteDot.Position = UDim2.new(0.5, 0, 0.5, 0)
		whiteDot.AnchorPoint = Vector2.new(0.5, 0.5)
		whiteDot.BackgroundColor3 = ThemeColors.PureWhite
		whiteDot.BorderSizePixel = 0
		whiteDot.ZIndex = 19
		whiteDot.Parent = sparkle
		Instance.new("UICorner", whiteDot).CornerRadius = UDim.new(1, 0)
		SafeSpawn(function()
			while sparkle.Parent do
				sparkle.Rotation = (sparkle.Rotation + 2) % 360
				task.wait(0.05)
			end
		end)
		local clickBtn = Instance.new("TextButton")
		clickBtn.Size = UDim2.new(1, 0, 1, 0)
		clickBtn.BackgroundTransparency = 1
		clickBtn.Text = ""
		clickBtn.ZIndex = 20
		clickBtn.Parent = circle
		SafeConnect(clickBtn.Activated, function()
			if isDeveloper then
			else
			end
		end)
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.fromOffset(size + 30, 18)
		nameLabel.Position = UDim2.fromOffset(centerX - (size + 30)/2, topY + size + 4)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = ""
		nameLabel.TextColor3 = ThemeColors.PureWhite
		nameLabel.FontFace = UIFontFace
		nameLabel.TextSize = isDeveloper and 13 or 11
		nameLabel.TextXAlignment = Enum.TextXAlignment.Center
		nameLabel.ZIndex = 15
		nameLabel.Parent = DevContent
		BindBilingual(nameLabel, nameBi, true)
		local btnRow = Instance.new("Frame")
		btnRow.Size = UDim2.fromOffset(52, 22)
		btnRow.Position = UDim2.fromOffset(centerX - 26, topY + size + 24)
		btnRow.BackgroundTransparency = 1
		btnRow.ZIndex = 15
		btnRow.Parent = DevContent
		local tikBtn = Instance.new("ImageButton")
		tikBtn.Size = UDim2.fromOffset(22, 22)
		tikBtn.Position = UDim2.fromOffset(0, 0)
		tikBtn.BackgroundTransparency = 1
		tikBtn.Image = "rbxthumb://type=Asset&id=135157399729929&w=420&h=420"
		tikBtn.ScaleType = Enum.ScaleType.Fit
		tikBtn.ZIndex = 16
		tikBtn.AutoButtonColor = false
		tikBtn.Parent = btnRow
		Instance.new("UICorner", tikBtn).CornerRadius = UDim.new(0, 6)
		SafeConnect(tikBtn.Activated, function() CopyText(tiktokLink, D().copyTikTok) end)
		local secondBtn = Instance.new("ImageButton")
		secondBtn.Size = UDim2.fromOffset(22, 22)
		secondBtn.Position = UDim2.fromOffset(30, 0)
		secondBtn.BackgroundTransparency = 1
		secondBtn.Image = "rbxthumb://type=Asset&id=100281705390899&w=420&h=420"
		secondBtn.ScaleType = Enum.ScaleType.Fit
		secondBtn.ZIndex = 16
		secondBtn.AutoButtonColor = false
		secondBtn.Parent = btnRow
		Instance.new("UICorner", secondBtn).CornerRadius = UDim.new(0, 6)
		SafeConnect(secondBtn.Activated, function()
			if isDeveloper then
				CopyText("Zenix discord user is zenix.z", D().copyDiscord)
			else
				CopyText(tiktokHandle, D().copied .. " " .. tiktokHandle)
			end
		end)
		return circle
	end

	local contentW = isPhone and 230 or 340
	local midX = contentW / 2
	CreatePersonCircle(midX, circlesTop, centerSize,
		"97367659410488",
		{ ar = "المطور زينكس", en = "Dev Zenix" },
		"tiktok.com/@zenix_xlm",
		"@zenix_xlm",
		true)

	local boxTop = circlesTop + centerSize + 52
	local PapersContainer = Instance.new("Frame")
	PapersContainer.Name = "PapersContainer"
	PapersContainer.Size = UDim2.new(1, -8, 0, 0)
	PapersContainer.AutomaticSize = Enum.AutomaticSize.Y
	PapersContainer.Position = UDim2.fromOffset(0, boxTop)
	PapersContainer.BackgroundTransparency = 1
	PapersContainer.ZIndex = 14
	PapersContainer.Parent = DevContent
	local papersList = Instance.new("UIListLayout")
	papersList.Padding = UDim.new(0, 10)
	papersList.SortOrder = Enum.SortOrder.LayoutOrder
	papersList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	papersList.Parent = PapersContainer
	local function CreatePaper(paperName)
		local paper = Instance.new("Frame")
		paper.Name = paperName
		paper.Size = UDim2.new(1, 0, 0, 0)
		paper.AutomaticSize = Enum.AutomaticSize.Y
		paper.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
		paper.BorderSizePixel = 0
		paper.ZIndex = 14
		paper.Parent = PapersContainer
		Instance.new("UICorner", paper).CornerRadius = UDim.new(0, 10)
		ApplyMetallicBorder(paper, 2.2)
		local list = Instance.new("UIListLayout")
		list.Padding = UDim.new(0, 6)
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.Parent = paper
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingBottom = UDim.new(0, 10)
		pad.Parent = paper
		return paper
	end
	local function AddRuleLine(paper, arText, enText, isTitle)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, isTitle and 22 or 28)
		lbl.AutomaticSize = Enum.AutomaticSize.Y
		lbl.BackgroundTransparency = 1
		lbl.Text = ""
		lbl.TextWrapped = true
		lbl.FontFace = UIFontFace
		lbl.TextSize = isTitle and 15 or 12
		lbl.TextColor3 = ThemeColors.PureWhite
		lbl.ZIndex = 15
		lbl.Parent = paper
		if isTitle then
			lbl.TextXAlignment = Enum.TextXAlignment.Center
		else
			lbl:SetAttribute("AlignByLang", true)
			lbl.TextXAlignment = Enum.TextXAlignment.Right
		end
		BindBilingual(lbl, { ar = arText, en = enText }, true)
		return lbl
	end
	local RulesBox = CreatePaper("RulesBox")
	AddRuleLine(RulesBox, "قوانين المطور", "Dev Rights", true)
	AddRuleLine(RulesBox, "ممنوع سرقة حقوق السكربت في الشكل و التبويبات", "Stealing the script rights in design and tabs is forbidden", false)
	AddRuleLine(RulesBox, "حقوق قارب القراصنة و الحيوانات و الطفل وغيره", "Rights of the pirate boat, animals, baby and others are reserved", false)
	AddRuleLine(RulesBox, "السرقة هي انك تسرق افكار من التاب و تقوم بنسبه الى نفسك ومطوره زينكس", "Stealing is taking ideas from the tab and claiming them as yours, its developer is Zenix", false)
	AddRuleLine(RulesBox, "المطور صنع السكربت بالكامل زينكس", "The developer Zenix made the whole script", false)
	AddRuleLine(RulesBox, "الادمن ريكسم و جوو و تركي هم الادارين والسلطة لمنع التخريب ومعاقبة المخربين", "Admins Rexm, Joo and Turki are the admins and the authority to stop griefing and punish griefers", false)
	AddRuleLine(RulesBox, "قد يتم اضافة ادارين اخرين وجميع الرتب فوق رأس المستخدم", "More admins may be added later, and all ranks are above the user", false)
	local WhyBox = CreatePaper("WhyBox")
	AddRuleLine(WhyBox, "لماذا تم انشاء السكربت", "Why i create the script", true)
	AddRuleLine(WhyBox, "السكربت مبني لمنح الاعب الاولويه الاولى على جميع السكربتات المنافسه وبالنسبه لي السكربت المنافسه ليست الا سكربتات لتحدي نفسي ان ابني مستقبل اكبر في عالم السكربتات وانا احترم المطورين العرب و الاجانب ولاكن انا عربي وكلنا واحد و نحن في عالم السكربتات كـ أخوه بنتحدى بعض على المنافسه كأفضل سكربت عربي و اجنبي.", "The script is built to give the player the first priority over all competing scripts, and for me, competing scripts are nothing but scripts to challenge myself to build a bigger future in the world of scripts. I respect Arab and foreign developers, but I am Arab and we are all one, and in the world of scripts we are like brothers challenging each other in competition to be the best Arab and foreign script.", false)
	local InfoBox = CreatePaper("InfoBox")
	AddRuleLine(InfoBox, "معلومات المطور والسكربت", "Developer and script information", true)
	AddRuleLine(InfoBox, "السكربت اتصنع من طرف زينكس بدون مساعده", "The dev zenix, He created the script solo", false)
	AddRuleLine(InfoBox, "بداية تصنيع السكربت والبدأ فيه في عام 2024 وانتهى في عام 2026 بسبب قلة الخبره قديما و عدم الاهتمام بالفكره و اشكر كل بيستخدمو السكربت.", "The script started being made in 2024 and finished in 2026 because of lack of experience back then and not caring about the idea, and I thank everyone who uses the script.", false)
	return devTab
end

BuildDevelopersTab()

local HubSequenceReady = false
local WantShowHub = false
local function ShowMainHub()
	if not HubSequenceReady then WantShowHub = true return end
	ToggleButton.Visible = true
	MainHubFrame.Visible = true
	if MusicEnabled and not MusicPausedByHide and MusicIntroSound and MusicLoopSound then
		if not MusicIntroSound.IsPlaying and not MusicLoopSound.IsPlaying and MusicPhase == "intro" and IntroElapsed == 0 then
			StartMusicFromBeginning()
		end
	end
end
local function loadScript(url, callback)
	SafeSpawn(function()
		local success, result = pcall(function() return game:HttpGet(url) end)
		if success and result then
			local func, err = loadstring(result)
			if func then
				local ok, msg = pcall(func)
				if ok then if callback then callback(true) end else if callback then callback(false, msg) end end
			else if callback then callback(false, err) end end
		else if callback then callback(false, result) end end
	end)
end
local function waitForChildTimeout(parent, name, timeout)
	local t = 0
	local obj = parent and parent:FindFirstChild(name)
	while not obj and t < timeout do task.wait(0.1) t = t + 0.1 obj = parent and parent:FindFirstChild(name) end
	return obj
end
local function waitUntilGone(inst, timeout)
	local t = 0
	while inst and inst.Parent and t < timeout do task.wait(0.1) t = t + 0.1 end
end
SafeSpawn(function()
	ToggleButton.Visible = false
	MainHubFrame.Visible = false
	loadScript("https://raw.githubusercontent.com/Zenix-V-I-X/entro/refs/heads/main/entro")
	local introPlayerGui = Player:FindFirstChild("PlayerGui") or playerGui
	local introGui = waitForChildTimeout(introPlayerGui, "ZenixIntroGui", 12)
	if introGui then waitUntilGone(introGui, 90) task.wait(0.35) else task.wait(1) end
	loadScript("https://raw.githubusercontent.com/Zenix-V-I-X/ndam-al9ab-fo9-ras/refs/heads/main/al9ab%20fo9%20ras")
	task.wait(0.8)
	HubSequenceReady = true
	ShowMainHub()
end)
Window.MakeTab = CreateTab
Window.CreateTab = CreateTab
Window.CreateTap = CreateTab
Window.MakeTap = CreateTab
Window.AddTap = CreateTab
Window.Tap = CreateTab
Window.AddTab = CreateTab
Window.Tab = CreateTab
Window.SetFont = ZenixSetFont
Window.Fonts = ZenixFonts
Window.GetFont = function() return CurrentFont end
Window.SetLanguage = ApplyLanguage
Window.GetLanguage = function() return currentLang end
local Library = {
	CreateTab = CreateTab,
	MakeTab = CreateTab,
	CreateTap = CreateTab,
	MakeTap = CreateTab,
	AddTap = CreateTab,
	Tap = CreateTab,
	AddTab = CreateTab,
	Tab = CreateTab,
	SetFont = ZenixSetFont,
	Fonts = ZenixFonts,
	GetFont = function() return CurrentFont end,
	SetLanguage = ApplyLanguage,
	GetLanguage = function() return currentLang end,
	Notify = CreateNotification,
	Window = Window,
	Show = ShowMainHub,
	Frame = MainHubFrame,
	Gui = ScreenGuiHub,
	Icons = redzlib.Icons,
	GetIcon = redzlib.GetIcon,
	Device = DeviceType,
	Language = currentLang,
}
redzlib.Library = Library
return Library
