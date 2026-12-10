-- ==========================================
-- ANTI-DETECT & SAFE ENVIRONMENT
-- ==========================================
local cloneref = (typeof(cloneref) == "function") and cloneref or function(obj) return obj end
local protect_gui = (typeof(syn) == "table" and typeof(syn.protect_gui) == "function") and syn.protect_gui
	or (typeof(protectgui) == "function") and protectgui
	or function() end
local get_hidden_ui = (typeof(gethui) == "function") and gethui or nil
local env = (typeof(getgenv) == "function") and getgenv() or _G

local function SafeService(name)
	local ok, svc = pcall(function()
		return cloneref(game:GetService(name))
	end)
	return ok and svc or game:GetService(name)
end

local function RandomName(len)
	local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	local n = len or 12
	local out = table.create(n)
	for i = 1, n do
		local idx = math.random(1, #chars)
		out[i] = string.sub(chars, idx, idx)
	end
	return table.concat(out)
end

local Connections = {}
local function TrackConn(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end

if type(env.__ST_UI_CLEANUP) == "function" then
	pcall(env.__ST_UI_CLEANUP)
end

local Players = SafeService("Players")
local TweenService = SafeService("TweenService")
local UserInputService = SafeService("UserInputService")
local TextService = SafeService("TextService")
local RunService = SafeService("RunService")
local CoreGui = SafeService("CoreGui")
local Lighting = SafeService("Lighting")
local HttpService = SafeService("HttpService")
local Stats = SafeService("Stats")
local SoundService = SafeService("SoundService")
local TeleportService = SafeService("TeleportService")
local VirtualUser = SafeService("VirtualUser")

print("[Zenin] Initializing...")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end
local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)

local function GetSafeGuiParent()
	if get_hidden_ui then
		local ok, res = pcall(get_hidden_ui)
		if ok and typeof(res) == "Instance" then return res end
	end
	local okCore, coreRes = pcall(function()
		return CoreGui:FindFirstChild("RobloxGui") or CoreGui
	end)
	if okCore and typeof(coreRes) == "Instance" then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Name = RandomName(6)
			f.Parent = coreRes
			f:Destroy()
		end)
		if testOk then return coreRes end
	end
	return PlayerGui
end

local Icons = {
	User = "rbxassetid://7743875962",
	Mountain = "rbxassetid://7734008868",
	Crosshair = "rbxassetid://7733765307",
	Eye = "rbxassetid://7733774602",
	Briefcase = "rbxassetid://7733919017",
	Scissors = "rbxassetid://7734052570",
	Map = "rbxassetid://7733992829",
	File = "rbxassetid://7733793319",
	Settings = "rbxassetid://7734053495",
	ChevronDown = "rbxassetid://7733717447",
	Tag = "rbxassetid://7734075797",
	Globe = "rbxassetid://7733954760",
	GitBranch = "rbxassetid://7733949149",
	Monitor = "rbxassetid://7734002839",
}

local function SafeFont(assetId, weight, fallbackEnum)
	local ok, f = pcall(function()
		return Font.new(assetId, weight, Enum.FontStyle.Normal)
	end)
	if ok and f then return f end
	return Font.fromEnum(fallbackEnum or Enum.Font.GothamBold)
end

local Fonts = {
	Sub = SafeFont("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.Font.GothamMedium),
	Medium = SafeFont("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.Font.GothamBold),
	Bold = SafeFont("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold, Enum.Font.GothamBold),
	Mono = SafeFont("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.SemiBold, Enum.Font.Code),
}

local Theme = {
	Background = Color3.fromRGB(16, 16, 19),
	Header = Color3.fromRGB(13, 13, 15),
	Card = Color3.fromRGB(22, 22, 26),
	Element = Color3.fromRGB(30, 30, 35),
	ElementHover = Color3.fromRGB(38, 38, 45),
	Border = Color3.fromRGB(36, 36, 42),
	Accent = Color3.fromRGB(255, 78, 68),
	AccentSoft = Color3.fromRGB(255, 118, 104),
	Blue = Color3.fromRGB(78, 108, 245),
	TextPrimary = Color3.fromRGB(242, 242, 246),
	TextSecondary = Color3.fromRGB(142, 142, 152),
	ToggleOff = Color3.fromRGB(46, 46, 54),
}

local ThemeRegistry = {
	GradientLines = {},
	FadeGradients = {},
	Toggles = {},
	Sliders = {},
	Cards = {},
	WatermarkAccentIcons = {},
	WatermarkGradient = nil,
}

local subTabs = {}
local bottomButtons = {}

local SmoothAnimations = true
local AnimSpeedScale = 1.0

local TweenFast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TweenSmooth = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function Tween(obj, info, props)
	if not obj or not obj.Parent then return nil end
	if not SmoothAnimations then
		for k, v in pairs(props) do
			pcall(function() obj[k] = v end)
		end
		return nil
	end
	local scaledTime = math.max(0.02, info.Time / math.max(0.2, AnimSpeedScale))
	local scaledInfo = TweenInfo.new(scaledTime, info.EasingStyle, info.EasingDirection)
	local ok, t = pcall(function()
		return TweenService:Create(obj, scaledInfo, props)
	end)
	if ok and t then
		t:Play()
		return t
	end
	return nil
end

local function AddCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 6)
	corner.Parent = parent
	return corner
end

local function AddStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Theme.Border
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function AddGradientLine(parent, position, centerAlpha, edgeOffset, isWatermark)
	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, -(edgeOffset or 24), 0, 1)
	line.Position = position
	line.AnchorPoint = Vector2.new(0.5, 0)
	line.BackgroundColor3 = Color3.new(1, 1, 1)
	line.BorderSizePixel = 0
	line.ZIndex = parent.ZIndex + 3
	line.Parent = parent

	local alpha = centerAlpha or 0.15
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 42, 36)),
		ColorSequenceKeypoint.new(0.5, Theme.AccentSoft),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 42, 36)),
	})
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, math.min(0.92, alpha + 0.4)),
		NumberSequenceKeypoint.new(0.5, alpha),
		NumberSequenceKeypoint.new(0.8, math.min(0.92, alpha + 0.4)),
		NumberSequenceKeypoint.new(1, 1),
	})
	grad.Parent = line
	if isWatermark then
		ThemeRegistry.WatermarkGradient = grad
	else
		table.insert(ThemeRegistry.GradientLines, grad)
	end
	return line
end

local function ApplyFadeGradient(frame)
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.Accent),
		ColorSequenceKeypoint.new(0.5, Theme.AccentSoft),
		ColorSequenceKeypoint.new(1, Theme.Accent),
	})
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.22, 0.15),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.78, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	grad.Parent = frame
	table.insert(ThemeRegistry.FadeGradients, grad)
end

local function CreateIcon(parent, iconId, size, color)
	local img = Instance.new("ImageLabel")
	img.Size = UDim2.fromOffset(size or 14, size or 14)
	img.BackgroundTransparency = 1
	img.Image = iconId
	img.ImageColor3 = color or Theme.TextSecondary
	img.ScaleType = Enum.ScaleType.Fit
	img.Parent = parent
	return img
end

local function IsPointInFrame(frame, pos)
	if not frame or not frame.Visible then return false end
	local p = frame.AbsolutePosition
	local s = frame.AbsoluteSize
	return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandomName(14)
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(protect_gui, ScreenGui)
ScreenGui.Parent = GetSafeGuiParent()

local CleanupCallbacks = {}
local function RegisterCleanup(fn)
	table.insert(CleanupCallbacks, fn)
end

local function UnloadUI()
	for _, fn in ipairs(CleanupCallbacks) do
		pcall(fn)
	end
	table.clear(CleanupCallbacks)
	for _, conn in ipairs(Connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(Connections)
	if ScreenGui and ScreenGui.Parent then
		pcall(function() ScreenGui:Destroy() end)
	end
	if env.__ST_UI_CLEANUP == UnloadUI then
		env.__ST_UI_CLEANUP = nil
	end
end
env.__ST_UI_CLEANUP = UnloadUI

-- ==========================================
-- УВЕДОМЛЕНИЯ (NOTIFICATIONS)
-- ==========================================
local NotifHolder = Instance.new("Frame")
NotifHolder.Name = RandomName(10)
NotifHolder.Size = UDim2.fromOffset(250, 320)
NotifHolder.Position = UDim2.new(1, -266, 1, -336)
NotifHolder.BackgroundTransparency = 1
NotifHolder.ZIndex = 120
NotifHolder.Parent = ScreenGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifLayout.Padding = UDim.new(0, 8)
NotifLayout.Parent = NotifHolder

local function Notify(titleText, bodyText, duration)
	if not NotifHolder or not NotifHolder.Parent then return end
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(240, 0)
	box.BackgroundColor3 = Theme.Card
	box.BackgroundTransparency = 0.08
	box.BorderSizePixel = 0
	box.ClipsDescendants = true
	box.ZIndex = 121
	box.Parent = NotifHolder
	AddCorner(box, 8)
	AddStroke(box, Theme.Border, 1)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, -12)
	bar.Position = UDim2.fromOffset(6, 6)
	bar.BackgroundColor3 = Theme.Accent
	bar.BorderSizePixel = 0
	bar.ZIndex = 122
	bar.Parent = box
	AddCorner(bar, 2)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -22, 0, 18)
	tLbl.Position = UDim2.fromOffset(16, 7)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = tostring(titleText or "")
	tLbl.FontFace = Fonts.Bold
	tLbl.TextSize = 12
	tLbl.TextColor3 = Theme.TextPrimary
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.ZIndex = 122
	tLbl.Parent = box

	local bLbl = Instance.new("TextLabel")
	bLbl.Size = UDim2.new(1, -22, 0, 16)
	bLbl.Position = UDim2.fromOffset(16, 26)
	bLbl.BackgroundTransparency = 1
	bLbl.Text = tostring(bodyText or "")
	bLbl.FontFace = Fonts.Sub
	bLbl.TextSize = 11
	bLbl.TextColor3 = Theme.TextSecondary
	bLbl.TextXAlignment = Enum.TextXAlignment.Left
	bLbl.ZIndex = 122
	bLbl.Parent = box

	Tween(box, TweenSmooth, { Size = UDim2.fromOffset(240, 52) })

	task.delay(duration or 2.8, function()
		if box and box.Parent then
			Tween(box, TweenFast, { Size = UDim2.fromOffset(240, 0), BackgroundTransparency = 1 })
			task.delay(0.18, function()
				if box and box.Parent then pcall(function() box:Destroy() end) end
			end)
		end
	end)
end

-- ==========================================
-- FOV CIRCLE (AIMBOT VISUAL)
-- ==========================================
local FovCircle = Instance.new("Frame")
FovCircle.Name = RandomName(10)
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircle.Position = UDim2.fromScale(0.5, 0.5)
FovCircle.Size = UDim2.fromOffset(160, 160)
FovCircle.BackgroundTransparency = 1
FovCircle.Visible = false
FovCircle.ZIndex = 40
FovCircle.Parent = ScreenGui
AddCorner(FovCircle, 999)
local FovStroke = AddStroke(FovCircle, Theme.Accent, 1.5, 0.15)

-- ==========================================
-- CLICK SOUND & KEYBIND LIST HUD
-- ==========================================
local ClickSoundEnabled = false
local ClickSoundVolume = 0.5
local ClickSound = Instance.new("Sound")
ClickSound.SoundId = "rbxassetid://6895079853"
ClickSound.Volume = 0.5
ClickSound.Parent = SoundService
RegisterCleanup(function()
	pcall(function() ClickSound:Destroy() end)
end)

local function PlayClick()
	if ClickSoundEnabled and ClickSound and ClickSound.Parent then
		ClickSound.Volume = ClickSoundVolume
		pcall(function() ClickSound:Play() end)
	end
end

local KeybindFrame = Instance.new("Frame")
KeybindFrame.Name = RandomName(10)
KeybindFrame.Size = UDim2.fromOffset(176, 0)
KeybindFrame.AutomaticSize = Enum.AutomaticSize.Y
KeybindFrame.Position = UDim2.fromOffset(14, 54)
KeybindFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
KeybindFrame.BackgroundTransparency = 0.1
KeybindFrame.BorderSizePixel = 0
KeybindFrame.Visible = false
KeybindFrame.ZIndex = 48
KeybindFrame.Parent = ScreenGui
AddCorner(KeybindFrame, 8)
AddStroke(KeybindFrame, Theme.Border, 1)
AddGradientLine(KeybindFrame, UDim2.new(0.5, 0, 0, 0), 0.2, 20)

local KbPad = Instance.new("UIPadding")
KbPad.PaddingTop = UDim.new(0, 8)
KbPad.PaddingBottom = UDim.new(0, 8)
KbPad.PaddingLeft = UDim.new(0, 10)
KbPad.PaddingRight = UDim.new(0, 10)
KbPad.Parent = KeybindFrame

local KbLayout = Instance.new("UIListLayout")
KbLayout.Padding = UDim.new(0, 4)
KbLayout.SortOrder = Enum.SortOrder.LayoutOrder
KbLayout.Parent = KeybindFrame

local KbTitle = Instance.new("TextLabel")
KbTitle.Size = UDim2.new(1, 0, 0, 16)
KbTitle.BackgroundTransparency = 1
KbTitle.Text = "Active Keybinds"
KbTitle.FontFace = Fonts.Bold
KbTitle.TextSize = 11
KbTitle.TextColor3 = Theme.TextPrimary
KbTitle.TextXAlignment = Enum.TextXAlignment.Left
KbTitle.ZIndex = 49
KbTitle.Parent = KeybindFrame

local ActiveKeybinds = {}
local KeybindRows = {}

local function SetKeybindActive(name, active, tag)
	ActiveKeybinds[name] = active and (tag or "ON") or nil
	if active then
		if not KeybindRows[name] then
			local row = Instance.new("TextLabel")
			row.Size = UDim2.new(1, 0, 0, 15)
			row.BackgroundTransparency = 1
			row.FontFace = Fonts.Medium
			row.TextSize = 11
			row.TextColor3 = Theme.TextSecondary
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.ZIndex = 49
			row.Parent = KeybindFrame
			KeybindRows[name] = row
		end
		KeybindRows[name].Text = "• " .. name .. " [" .. (tag or "ON") .. "]"
	else
		if KeybindRows[name] then
			pcall(function() KeybindRows[name]:Destroy() end)
			KeybindRows[name] = nil
		end
	end
end

do
	local dragging, dragInput, dragStart, startPos
	KeybindFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = KeybindFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	KeybindFrame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	TrackConn(UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			KeybindFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
end

local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local function GetBaseScale()
	local vs = ScreenGui.AbsoluteSize
	if vs.X <= 0 or vs.Y <= 0 then return 1 end
	local pad = IsMobile and 16 or 24
	return math.clamp(math.min((vs.X - pad) / 664, (vs.Y - pad) / 424), 0.45, 1)
end

-- ==========================================
-- ПЛАВАЮЩАЯ КНОПКА ОТКРЫТИЯ (MOBILE + PC) & КНОПКИ ПОЛЁТА
-- ==========================================
local ToggleMenuFunc = nil

local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = RandomName(10)
FloatBtn.Size = UDim2.fromOffset(44, 44)
FloatBtn.Position = UDim2.new(0, 14, 0.5, -22)
FloatBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
FloatBtn.BackgroundTransparency = 0.08
FloatBtn.Text = "Z"
FloatBtn.FontFace = Fonts.Bold
FloatBtn.TextSize = 20
FloatBtn.TextColor3 = Theme.Accent
FloatBtn.AutoButtonColor = false
FloatBtn.Visible = true
FloatBtn.ZIndex = 95
FloatBtn.Parent = ScreenGui
AddCorner(FloatBtn, 99)
local FloatStroke = AddStroke(FloatBtn, Theme.Accent, 1.5, 0.25)

do
	local dragging, dragInput, dragStart, startPos, moved
	FloatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = FloatBtn.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if not moved and ToggleMenuFunc then
						PlayClick()
						ToggleMenuFunc()
					end
				end
			end)
		end
	end)
	FloatBtn.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	TrackConn(UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			if delta.Magnitude > 8 then moved = true end
			FloatBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
end

local MobileFlyUp = false
local MobileFlyDown = false

local FlyControlsFrame = Instance.new("Frame")
FlyControlsFrame.Name = RandomName(10)
FlyControlsFrame.Size = UDim2.fromOffset(48, 104)
FlyControlsFrame.Position = UDim2.new(1, -64, 0.5, -52)
FlyControlsFrame.BackgroundTransparency = 1
FlyControlsFrame.Visible = false
FlyControlsFrame.ZIndex = 90
FlyControlsFrame.Parent = ScreenGui

local function MakeFlyBtn(text, posY, onState)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(46, 46)
	b.Position = UDim2.fromOffset(0, posY)
	b.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
	b.BackgroundTransparency = 0.12
	b.Text = text
	b.FontFace = Fonts.Bold
	b.TextSize = 18
	b.TextColor3 = Theme.TextPrimary
	b.AutoButtonColor = false
	b.ZIndex = 91
	b.Parent = FlyControlsFrame
	AddCorner(b, 12)
	AddStroke(b, Theme.Border, 1)
	b.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			onState(true)
			Tween(b, TweenFast, { BackgroundColor3 = Theme.Accent })
		end
	end)
	b.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			onState(false)
			Tween(b, TweenFast, { BackgroundColor3 = Color3.fromRGB(16, 16, 20) })
		end
	end)
	return b
end

MakeFlyBtn("▲", 0, function(s) MobileFlyUp = s end)
MakeFlyBtn("▼", 56, function(s) MobileFlyDown = s end)

-- ==========================================
-- WATERMARK (Z | zenin | Steclov | Roblox obt | internal)
-- ==========================================
local Watermark = Instance.new("Frame")
Watermark.Name = RandomName(10)
Watermark.Size = UDim2.fromOffset(0, 30)
Watermark.AutomaticSize = Enum.AutomaticSize.X
Watermark.Position = UDim2.fromOffset(14, 14)
Watermark.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
Watermark.BorderSizePixel = 0
Watermark.ZIndex = 50
Watermark.Parent = ScreenGui
AddCorner(Watermark, 15)
AddStroke(Watermark, Theme.Border, 1)

local WatermarkScale = Instance.new("UIScale")
WatermarkScale.Scale = GetBaseScale()
WatermarkScale.Parent = Watermark

local WmContainer = Instance.new("Frame")
WmContainer.Size = UDim2.fromOffset(0, 30)
WmContainer.AutomaticSize = Enum.AutomaticSize.X
WmContainer.BackgroundTransparency = 1
WmContainer.ZIndex = 51
WmContainer.Parent = Watermark

local WmPad = Instance.new("UIPadding")
WmPad.PaddingLeft = UDim.new(0, 8)
WmPad.PaddingRight = UDim.new(0, 12)
WmPad.Parent = WmContainer

local WmLayout = Instance.new("UIListLayout")
WmLayout.FillDirection = Enum.FillDirection.Horizontal
WmLayout.VerticalAlignment = Enum.VerticalAlignment.Center
WmLayout.Padding = UDim.new(0, 8)
WmLayout.Parent = WmContainer

AddGradientLine(Watermark, UDim2.new(0.5, 0, 1, -1), 0.3, 28, true)

local WmBadge = Instance.new("Frame")
WmBadge.Size = UDim2.fromOffset(20, 20)
WmBadge.BackgroundColor3 = Color3.fromRGB(40, 17, 19)
WmBadge.BorderSizePixel = 0
WmBadge.ZIndex = 52
WmBadge.Parent = WmContainer
AddCorner(WmBadge, 10)

local WmLogo = Instance.new("TextLabel")
WmLogo.Size = UDim2.fromScale(1, 1)
WmLogo.BackgroundTransparency = 1
WmLogo.Text = "Z"
WmLogo.FontFace = Fonts.Bold
WmLogo.TextSize = 12
WmLogo.TextColor3 = Theme.Accent
WmLogo.ZIndex = 53
WmLogo.Parent = WmBadge

-- SantaHat включена на ватермарке
local SantaHat = Instance.new("Frame")
SantaHat.Name = RandomName(8)
SantaHat.Size = UDim2.fromOffset(22, 16)
SantaHat.Position = UDim2.fromOffset(-5, -10)
SantaHat.Rotation = -18
SantaHat.BackgroundTransparency = 1
SantaHat.Visible = true
SantaHat.ZIndex = 56
SantaHat.Parent = WmBadge

do
	local body = Instance.new("Frame")
	body.Size = UDim2.fromOffset(15, 11)
	body.Position = UDim2.fromOffset(3, 2)
	body.Rotation = 6
	body.BackgroundColor3 = Color3.fromRGB(224, 38, 42)
	body.BorderSizePixel = 0
	body.ZIndex = 56
	body.Parent = SantaHat
	AddCorner(body, 6)

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 62, 62)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 22, 28)),
	})
	grad.Parent = body

	local tip = Instance.new("Frame")
	tip.Size = UDim2.fromOffset(10, 6)
	tip.Position = UDim2.fromOffset(12, 1)
	tip.Rotation = 36
	tip.BackgroundColor3 = Color3.fromRGB(214, 32, 38)
	tip.BorderSizePixel = 0
	tip.ZIndex = 56
	tip.Parent = SantaHat
	AddCorner(tip, 4)

	local brim = Instance.new("Frame")
	brim.Size = UDim2.fromOffset(20, 5)
	brim.Position = UDim2.fromOffset(0, 10)
	brim.BackgroundColor3 = Color3.fromRGB(248, 248, 252)
	brim.BorderSizePixel = 0
	brim.ZIndex = 57
	brim.Parent = SantaHat
	AddCorner(brim, 3)

	local pom = Instance.new("Frame")
	pom.Size = UDim2.fromOffset(6, 6)
	pom.Position = UDim2.fromOffset(19, 4)
	pom.BackgroundColor3 = Color3.fromRGB(250, 250, 255)
	pom.BorderSizePixel = 0
	pom.ZIndex = 58
	pom.Parent = SantaHat
	AddCorner(pom, 99)
end

local function AddWmSeparator()
	local sep = Instance.new("Frame")
	sep.Size = UDim2.fromOffset(1, 14)
	sep.BackgroundColor3 = Theme.Border
	sep.BorderSizePixel = 0
	sep.ZIndex = 52
	sep.Parent = WmContainer
end

local function AddWmSegment(iconId, iconColor, text, useAccent)
	AddWmSeparator()
	local seg = Instance.new("Frame")
	seg.Size = UDim2.fromOffset(0, 20)
	seg.AutomaticSize = Enum.AutomaticSize.X
	seg.BackgroundTransparency = 1
	seg.ZIndex = 52
	seg.Parent = WmContainer

	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.VerticalAlignment = Enum.VerticalAlignment.Center
	lay.Padding = UDim.new(0, 5)
	lay.Parent = seg

	local ic = CreateIcon(seg, iconId, 12, iconColor)
	ic.ZIndex = 53
	if useAccent then
		table.insert(ThemeRegistry.WatermarkAccentIcons, ic)
	end

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromOffset(0, 20)
	lbl.AutomaticSize = Enum.AutomaticSize.X
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.FontFace = Fonts.Medium
	lbl.TextSize = 11
	lbl.TextColor3 = Theme.TextPrimary
	lbl.ZIndex = 53
	lbl.Parent = seg
	return lbl, seg
end

AddWmSegment(Icons.Tag, Theme.Accent, "zenin", true)
AddWmSegment(Icons.Globe, Theme.Blue, "Steclov", false)
AddWmSegment(Icons.GitBranch, Theme.Accent, "Roblox obt", true)
AddWmSegment(Icons.Monitor, Theme.TextPrimary, "internal", false)
local WmFpsLabel, WmFpsSeg = AddWmSegment(Icons.Monitor, Theme.Accent, "60 FPS | 0 ms", true)

do
	local dragging, dragInput, dragStart, startPos
	Watermark.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Watermark.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	Watermark.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	TrackConn(UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			Watermark.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
end

-- ==========================================
-- DROPDOWN POPUP
-- ==========================================
local DropdownPopup = Instance.new("Frame")
DropdownPopup.Size = UDim2.fromOffset(140, 0)
DropdownPopup.BackgroundColor3 = Theme.Card
DropdownPopup.BorderSizePixel = 0
DropdownPopup.ClipsDescendants = true
DropdownPopup.Visible = false
DropdownPopup.Active = true
DropdownPopup.ZIndex = 101
DropdownPopup.Parent = ScreenGui
AddCorner(DropdownPopup, 6)
AddStroke(DropdownPopup, Theme.Border, 1)

do
	local listLay = Instance.new("UIListLayout")
	listLay.Padding = UDim.new(0, 2)
	listLay.Parent = DropdownPopup

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 4)
	pad.Parent = DropdownPopup
end

local activeDropdownClose = nil
local dropdownToken = 0

local function CloseDropdown()
	if DropdownPopup.Visible then
		dropdownToken += 1
		local token = dropdownToken
		Tween(DropdownPopup, TweenFast, { Size = UDim2.fromOffset(DropdownPopup.Size.X.Offset, 0) })
		task.delay(0.16, function()
			if dropdownToken == token and DropdownPopup then
				DropdownPopup.Visible = false
			end
		end)
	end
	if activeDropdownClose then
		activeDropdownClose()
		activeDropdownClose = nil
	end
end

-- ==========================================
-- COLOR PICKER POPUP
-- ==========================================
local PickerFrame = Instance.new("Frame")
PickerFrame.Size = UDim2.fromOffset(212, 0)
PickerFrame.BackgroundColor3 = Theme.Card
PickerFrame.BorderSizePixel = 0
PickerFrame.ClipsDescendants = true
PickerFrame.Visible = false
PickerFrame.Active = true
PickerFrame.ZIndex = 100
PickerFrame.Parent = ScreenGui
AddCorner(PickerFrame, 10)
AddStroke(PickerFrame, Theme.Border, 1)
AddGradientLine(PickerFrame, UDim2.new(0.5, 0, 0, 0), 0.12, 24)

local PickerScale = Instance.new("UIScale")
PickerScale.Scale = 0.88
PickerScale.Parent = PickerFrame

local SVBox = Instance.new("Frame")
SVBox.Size = UDim2.fromOffset(170, 134)
SVBox.Position = UDim2.fromOffset(10, 12)
SVBox.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
SVBox.BorderSizePixel = 0
SVBox.ClipsDescendants = true
SVBox.Active = true
SVBox.ZIndex = 101
SVBox.Parent = PickerFrame
AddCorner(SVBox, 6)

do
	local satLayer = Instance.new("Frame")
	satLayer.Size = UDim2.fromScale(1, 1)
	satLayer.BackgroundColor3 = Color3.new(1, 1, 1)
	satLayer.BorderSizePixel = 0
	satLayer.ZIndex = 102
	satLayer.Parent = SVBox
	local satGrad = Instance.new("UIGradient")
	satGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	satGrad.Parent = satLayer

	local valLayer = Instance.new("Frame")
	valLayer.Size = UDim2.fromScale(1, 1)
	valLayer.BackgroundColor3 = Color3.new(0, 0, 0)
	valLayer.BorderSizePixel = 0
	valLayer.ZIndex = 103
	valLayer.Parent = SVBox
	local valGrad = Instance.new("UIGradient")
	valGrad.Rotation = 90
	valGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
	valGrad.Parent = valLayer
end

local SVCursorOuter = Instance.new("Frame")
SVCursorOuter.Size = UDim2.fromOffset(12, 12)
SVCursorOuter.AnchorPoint = Vector2.new(0.5, 0.5)
SVCursorOuter.Position = UDim2.fromScale(1, 0)
SVCursorOuter.BackgroundTransparency = 1
SVCursorOuter.ZIndex = 105
SVCursorOuter.Parent = SVBox
AddCorner(SVCursorOuter, 6)
AddStroke(SVCursorOuter, Color3.fromRGB(15, 15, 18), 2)

do
	local inner = Instance.new("Frame")
	inner.Size = UDim2.fromOffset(8, 8)
	inner.AnchorPoint = Vector2.new(0.5, 0.5)
	inner.Position = UDim2.fromScale(0.5, 0.5)
	inner.BackgroundTransparency = 1
	inner.ZIndex = 106
	inner.Parent = SVCursorOuter
	AddCorner(inner, 4)
	AddStroke(inner, Color3.new(1, 1, 1), 1.5)
end

local HueBar = Instance.new("Frame")
HueBar.Size = UDim2.fromOffset(14, 134)
HueBar.Position = UDim2.fromOffset(188, 12)
HueBar.BackgroundColor3 = Color3.new(1, 1, 1)
HueBar.BorderSizePixel = 0
HueBar.Active = true
HueBar.ZIndex = 101
HueBar.Parent = PickerFrame
AddCorner(HueBar, 5)

do
	local hueGrad = Instance.new("UIGradient")
	hueGrad.Rotation = 90
	hueGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
		ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
		ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
		ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
		ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
		ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
	})
	hueGrad.Parent = HueBar
end

local HueCursor = Instance.new("Frame")
HueCursor.Size = UDim2.new(1, 4, 0, 5)
HueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
HueCursor.Position = UDim2.new(0.5, 0, 0, 0)
HueCursor.BackgroundColor3 = Color3.new(1, 1, 1)
HueCursor.BorderSizePixel = 0
HueCursor.ZIndex = 104
HueCursor.Parent = HueBar
AddCorner(HueCursor, 2)
AddStroke(HueCursor, Color3.fromRGB(20, 20, 24), 1)

local PickerPreview = Instance.new("Frame")
PickerPreview.Size = UDim2.fromOffset(20, 20)
PickerPreview.Position = UDim2.fromOffset(10, 154)
PickerPreview.BackgroundColor3 = Theme.Accent
PickerPreview.BorderSizePixel = 0
PickerPreview.ZIndex = 101
PickerPreview.Parent = PickerFrame
AddCorner(PickerPreview, 10)

local HexLabel = Instance.new("TextLabel")
HexLabel.Size = UDim2.fromOffset(164, 20)
HexLabel.Position = UDim2.fromOffset(38, 154)
HexLabel.BackgroundColor3 = Theme.Element
HexLabel.Text = "#FF4E44"
HexLabel.FontFace = Fonts.Mono
HexLabel.TextSize = 11
HexLabel.TextColor3 = Theme.TextPrimary
HexLabel.ZIndex = 101
HexLabel.Parent = PickerFrame
AddCorner(HexLabel, 5)

local pickerState = {
	h = 0, s = 1, v = 1,
	curS = 1, curV = 1, curH = 0,
	draggingSV = false,
	draggingHue = false,
	token = 0,
	activeSwatch = nil,
	callback = nil,
}

local function FormatHex(c)
	return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local function ApplyPickerColor()
	local color = Color3.fromHSV(pickerState.h, pickerState.s, pickerState.v)
	SVBox.BackgroundColor3 = Color3.fromHSV(pickerState.h, 1, 1)
	PickerPreview.BackgroundColor3 = color
	HexLabel.Text = FormatHex(color)
	if pickerState.activeSwatch then
		pickerState.activeSwatch.BackgroundColor3 = color
	end
	if pickerState.callback then
		pickerState.callback(color)
	end
end

TrackConn(RunService.RenderStepped:Connect(function(dt)
	if not PickerFrame.Visible then return end
	local alpha = 1 - math.exp(-7 * dt)
	pickerState.curS = pickerState.curS + (pickerState.s - pickerState.curS) * alpha
	pickerState.curV = pickerState.curV + (pickerState.v - pickerState.curV) * alpha
	pickerState.curH = pickerState.curH + (pickerState.h - pickerState.curH) * alpha

	SVCursorOuter.Position = UDim2.fromScale(pickerState.curS, 1 - pickerState.curV)
	HueCursor.Position = UDim2.new(0.5, 0, pickerState.curH, 0)
end))

local function CloseAllPopups()
	if PickerFrame.Visible then
		pickerState.token += 1
		local token = pickerState.token
		Tween(PickerFrame, TweenFast, { Size = UDim2.fromOffset(212, 0) })
		Tween(PickerScale, TweenFast, { Scale = GetBaseScale() * 0.88 })
		task.delay(0.16, function()
			if pickerState.token == token and PickerFrame then
				PickerFrame.Visible = false
				pickerState.activeSwatch = nil
			end
		end)
	end
	pickerState.draggingSV = false
	pickerState.draggingHue = false
	CloseDropdown()
end

TrackConn(UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local pos = input.Position
	if PickerFrame.Visible and not IsPointInFrame(PickerFrame, pos) then
		if not (pickerState.activeSwatch and IsPointInFrame(pickerState.activeSwatch, pos)) then
			CloseAllPopups()
		end
	elseif DropdownPopup.Visible and not IsPointInFrame(DropdownPopup, pos) then
		CloseDropdown()
	end
end))

local function OpenColorPicker(swatchBtn, initialColor, onChanged)
	if PickerFrame.Visible and pickerState.activeSwatch == swatchBtn then
		CloseAllPopups()
		return
	end
	CloseDropdown()
	pickerState.token += 1

	local h, s, v = initialColor:ToHSV()
	pickerState.h, pickerState.s, pickerState.v = h, s, v
	pickerState.curH, pickerState.curS, pickerState.curV = h, s, v
	SVCursorOuter.Position = UDim2.fromScale(s, 1 - v)
	HueCursor.Position = UDim2.new(0.5, 0, h, 0)

	pickerState.activeSwatch = swatchBtn
	pickerState.callback = onChanged
	ApplyPickerColor()

	local scale = GetBaseScale()
	local absPos = swatchBtn.AbsolutePosition
	local absSize = swatchBtn.AbsoluteSize
	local viewSize = ScreenGui.AbsoluteSize
	local w, hPx = 212 * scale, 184 * scale
	local posX = math.clamp(absPos.X + absSize.X + 8, 8, math.max(8, viewSize.X - w - 8))
	local posY = math.clamp(absPos.Y - 20, 8, math.max(8, viewSize.Y - hPx - 8))
	PickerFrame.Position = UDim2.fromOffset(posX, posY)

	PickerFrame.Visible = true
	PickerFrame.Size = UDim2.fromOffset(212, 0)
	PickerScale.Scale = scale * 0.88
	Tween(PickerFrame, TweenSmooth, { Size = UDim2.fromOffset(212, 184) })
	Tween(PickerScale, TweenSmooth, { Scale = scale })
end

local function UpdateSVFromInput(pos)
	local relX = math.clamp((pos.X - SVBox.AbsolutePosition.X) / math.max(1, SVBox.AbsoluteSize.X), 0, 1)
	local relY = math.clamp((pos.Y - SVBox.AbsolutePosition.Y) / math.max(1, SVBox.AbsoluteSize.Y), 0, 1)
	pickerState.s = relX
	pickerState.v = 1 - relY
	ApplyPickerColor()
end

local function UpdateHueFromInput(pos)
	local relY = math.clamp((pos.Y - HueBar.AbsolutePosition.Y) / math.max(1, HueBar.AbsoluteSize.Y), 0, 1)
	pickerState.h = relY
	ApplyPickerColor()
end

SVBox.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pickerState.draggingSV = true
		UpdateSVFromInput(input.Position)
	end
end)

HueBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pickerState.draggingHue = true
		UpdateHueFromInput(input.Position)
	end
end)

TrackConn(UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if pickerState.draggingSV then
			UpdateSVFromInput(input.Position)
		elseif pickerState.draggingHue then
			UpdateHueFromInput(input.Position)
		end
	end
end))

TrackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pickerState.draggingSV = false
		pickerState.draggingHue = false
	end
end))

-- ==========================================
-- ОСНОВНОЕ ОКНО
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = RandomName(10)
MainFrame.Size = UDim2.fromOffset(664, 424)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.fromScale(0.5, 0.5)
MainFrame.BackgroundColor3 = Theme.Background
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
AddCorner(MainFrame, 10)
AddStroke(MainFrame, Theme.Border, 1)

local MainScale = Instance.new("UIScale")
MainScale.Parent = MainFrame
MainScale.Scale = GetBaseScale() * 0.94
Tween(MainScale, TweenSmooth, { Scale = GetBaseScale() })

TrackConn(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	local s = GetBaseScale()
	WatermarkScale.Scale = s
	if MainFrame.Visible then
		MainScale.Scale = s
	end
end))

AddGradientLine(MainFrame, UDim2.new(0.5, 0, 0, 0), 0.12, 48)

-- ==========================================
-- ЧАСТИЦЫ В МЕНЮ (SNOW / STARS / SAKURA)
-- ==========================================
local MenuParticles = {
	Mode = "None",
	Items = {},
	Layer = Instance.new("Frame"),
}
MenuParticles.Layer.Name = RandomName(8)
MenuParticles.Layer.Size = UDim2.fromScale(1, 1)
MenuParticles.Layer.BackgroundTransparency = 1
MenuParticles.Layer.ClipsDescendants = true
MenuParticles.Layer.ZIndex = 0
MenuParticles.Layer.Parent = MainFrame

local function ClearMenuParticles()
	for _, p in ipairs(MenuParticles.Items) do
		if p.Obj and p.Obj.Parent then pcall(function() p.Obj:Destroy() end) end
	end
	table.clear(MenuParticles.Items)
end

local function SetMenuParticles(mode)
	MenuParticles.Mode = mode
	ClearMenuParticles()
	if mode == "None" then return end
	local count = (mode == "Stars") and 30 or 24
	for _ = 1, count do
		local dot = Instance.new("Frame")
		local sz = (mode == "Sakura") and math.random(4, 7) or math.random(2, 5)
		dot.Size = UDim2.fromOffset(sz, (mode == "Sakura") and math.max(2, sz - 2) or sz)
		dot.BorderSizePixel = 0
		dot.ZIndex = 0
		if mode == "Snow" then
			dot.BackgroundColor3 = Color3.fromRGB(235, 242, 255)
			dot.BackgroundTransparency = math.random(20, 55) / 100
		elseif mode == "Sakura" then
			dot.BackgroundColor3 = Color3.fromRGB(255, 160, 195)
			dot.BackgroundTransparency = math.random(15, 45) / 100
		else
			dot.BackgroundColor3 = Color3.fromRGB(255, 245, 200)
			dot.BackgroundTransparency = math.random(10, 60) / 100
		end
		AddCorner(dot, 99)
		dot.Parent = MenuParticles.Layer
		table.insert(MenuParticles.Items, {
			Obj = dot,
			X = math.random(),
			Y = math.random(),
			SpeedY = (mode == "Stars") and 0.02 or (math.random(6, 16) / 100),
			DriftX = (mode == "Sakura") and (math.random(-8, 8) / 100) or (math.random(-3, 3) / 100),
			Phase = math.random() * math.pi * 2,
		})
	end
end

TrackConn(RunService.RenderStepped:Connect(function(dt)
	if MenuParticles.Mode == "None" or not MainFrame.Visible then return end
	for _, p in ipairs(MenuParticles.Items) do
		if MenuParticles.Mode == "Stars" then
			p.Phase += dt * 2.5
			p.Obj.BackgroundTransparency = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(p.Phase))
			p.Obj.Position = UDim2.fromScale(p.X, p.Y)
		else
			p.Y += p.SpeedY * dt
			p.X += (p.DriftX + math.sin(p.Y * 8 + p.Phase) * 0.02) * dt
			if p.Y > 1.05 then
				p.Y = -0.05
				p.X = math.random()
			end
			if p.X < -0.05 then p.X = 1.05 elseif p.X > 1.05 then p.X = -0.05 end
			p.Obj.Position = UDim2.fromScale(p.X, p.Y)
		end
	end
end))

local TopBar = Instance.new("Frame")
TopBar.Name = RandomName(10)
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Theme.Header
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
AddCorner(TopBar, 10)

local TopBarCover = Instance.new("Frame")
TopBarCover.Size = UDim2.new(1, 0, 0, 10)
TopBarCover.Position = UDim2.new(0, 0, 1, -10)
TopBarCover.BackgroundColor3 = Theme.Header
TopBarCover.BorderSizePixel = 0
TopBarCover.Parent = TopBar

do
	local div = Instance.new("Frame")
	div.Size = UDim2.new(1, 0, 0, 1)
	div.Position = UDim2.new(0, 0, 1, -1)
	div.BackgroundColor3 = Theme.Border
	div.BorderSizePixel = 0
	div.Parent = TopBar

	local dragging, dragInput, dragStart, startPos
	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			CloseAllPopups()
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	TrackConn(UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
end

local LogoLabel = Instance.new("TextLabel")
LogoLabel.Size = UDim2.fromOffset(22, 22)
LogoLabel.Position = UDim2.new(0, 14, 0.5, -11)
LogoLabel.BackgroundTransparency = 1
LogoLabel.Text = "Z"
LogoLabel.FontFace = Fonts.Bold
LogoLabel.TextSize = 17
LogoLabel.TextColor3 = Theme.Accent
LogoLabel.Parent = TopBar

FloatBtn.TextColor3 = Theme.Accent
FloatStroke.Color = Theme.Accent

do
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromOffset(140, 22)
	title.Position = UDim2.new(0, 38, 0.5, -11)
	title.BackgroundTransparency = 1
	title.Text = "Zenin Internal"
	title.FontFace = Fonts.Bold
	title.TextSize = 13
	title.TextColor3 = Theme.TextPrimary
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = TopBar
end

local SubTabBar = Instance.new("Frame")
SubTabBar.Size = UDim2.new(1, -200, 1, 0)
SubTabBar.Position = UDim2.new(0, 190, 0, 0)
SubTabBar.BackgroundTransparency = 1
SubTabBar.Parent = TopBar

do
	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Right
	lay.VerticalAlignment = Enum.VerticalAlignment.Center
	lay.Padding = UDim.new(0, 4)
	lay.Parent = SubTabBar

	local pad = Instance.new("UIPadding")
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = SubTabBar
end

-- ==========================================
-- НИЖНЯЯ ПАНЕЛЬ
-- ==========================================
local BottomBar = Instance.new("Frame")
BottomBar.Name = RandomName(10)
BottomBar.Size = UDim2.new(1, 0, 0, 42)
BottomBar.Position = UDim2.new(0, 0, 1, -42)
BottomBar.BackgroundColor3 = Theme.Header
BottomBar.BorderSizePixel = 0
BottomBar.Parent = MainFrame
AddCorner(BottomBar, 10)

local BottomBarCover = Instance.new("Frame")
BottomBarCover.Size = UDim2.new(1, 0, 0, 10)
BottomBarCover.BackgroundColor3 = Theme.Header
BottomBarCover.BorderSizePixel = 0
BottomBarCover.Parent = BottomBar

do
	local div = Instance.new("Frame")
	div.Size = UDim2.new(1, 0, 0, 1)
	div.BackgroundColor3 = Theme.Border
	div.BorderSizePixel = 0
	div.Parent = BottomBar
end

local BottomButtonsHolder = Instance.new("Frame")
BottomButtonsHolder.Size = UDim2.fromScale(1, 1)
BottomButtonsHolder.BackgroundTransparency = 1
BottomButtonsHolder.ZIndex = 2
BottomButtonsHolder.Parent = BottomBar

do
	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lay.VerticalAlignment = Enum.VerticalAlignment.Center
	lay.Padding = UDim.new(0, 10)
	lay.Parent = BottomButtonsHolder
end

local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -24, 1, -104)
ContentHolder.Position = UDim2.new(0, 12, 0, 52)
ContentHolder.BackgroundTransparency = 1
ContentHolder.ClipsDescendants = true
ContentHolder.Parent = MainFrame

-- ==========================================
-- КОНСТРУКТОРЫ UI-КОМПОНЕНТОВ
-- ==========================================
local function CreateTwoColumnPage()
	local page = Instance.new("Frame")
	page.Name = RandomName(8)
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = ContentHolder

	local function makeColumn(posX)
		local scroll = Instance.new("ScrollingFrame")
		scroll.Size = UDim2.new(0.5, -6, 1, 0)
		scroll.Position = UDim2.new(posX, posX == 0 and 0 or 6, 0, 0)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 2
		scroll.ScrollBarImageColor3 = Theme.Border
		scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.Parent = page

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 10)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = scroll

		return scroll
	end

	return page, makeColumn(0), makeColumn(0.5)
end

local function CreateCard(parent, title, subtitle)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = Theme.Card
	card.BorderSizePixel = 0
	card.Parent = parent
	AddCorner(card, 8)
	local cardStroke = AddStroke(card, Theme.Border, 1)

	card.MouseEnter:Connect(function()
		Tween(cardStroke, TweenFast, { Color = Color3.fromRGB(52, 52, 60) })
	end)
	card.MouseLeave:Connect(function()
		Tween(cardStroke, TweenFast, { Color = Theme.Border })
	end)

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = card

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = card

	if title then
		local header = Instance.new("TextLabel")
		header.Size = UDim2.new(1, 0, 0, 16)
		header.BackgroundTransparency = 1
		header.Text = title
		header.FontFace = Fonts.Bold
		header.TextSize = 13
		header.TextColor3 = Theme.TextPrimary
		header.TextXAlignment = Enum.TextXAlignment.Left
		header.Parent = card
	end

	if subtitle then
		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, 0, 0, 14)
		sub.BackgroundTransparency = 1
		sub.Text = subtitle
		sub.FontFace = Fonts.Sub
		sub.TextSize = 11
		sub.TextColor3 = Theme.TextSecondary
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.Parent = card
	end

	table.insert(ThemeRegistry.Cards, card)
	return card
end

local function AddToggle(card, text, defaultState, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 22)
	row.BackgroundTransparency = 1
	row.Parent = card

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -42, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.FontFace = Fonts.Medium
	label.TextSize = 12
	label.TextColor3 = defaultState and Theme.TextPrimary or Theme.TextSecondary
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local switch = Instance.new("TextButton")
	switch.Size = UDim2.fromOffset(32, 16)
	switch.Position = UDim2.new(1, -32, 0.5, -8)
	switch.Text = ""
	switch.AutoButtonColor = false
	switch.BackgroundColor3 = defaultState and Theme.Accent or Theme.ToggleOff
	switch.Parent = row
	AddCorner(switch, 8)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(10, 10)
	knob.Position = defaultState and UDim2.new(1, -13, 0.5, -5) or UDim2.new(0, 3, 0.5, -5)
	knob.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	knob.BorderSizePixel = 0
	knob.Parent = switch
	AddCorner(knob, 5)

	local state = defaultState or false
	table.insert(ThemeRegistry.Toggles, {
		Switch = switch,
		GetState = function() return state end,
	})
	switch.MouseButton1Click:Connect(function()
		PlayClick()
		state = not state
		Tween(switch, TweenFast, { BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff })
		Tween(knob, TweenSmooth, { Position = state and UDim2.new(1, -13, 0.5, -5) or UDim2.new(0, 3, 0.5, -5) })
		Tween(label, TweenFast, { TextColor3 = state and Theme.TextPrimary or Theme.TextSecondary })
		if callback then callback(state) end
	end)
end

local function AddSlider(card, text, minVal, maxVal, defaultVal, suffix, callback)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 36)
	container.BackgroundTransparency = 1
	container.Parent = card

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(0.6, 0, 0, 16)
	title.BackgroundTransparency = 1
	title.Text = text
	title.FontFace = Fonts.Medium
	title.TextSize = 12
	title.TextColor3 = Theme.TextPrimary
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = container

	local valLabel = Instance.new("TextLabel")
	valLabel.Size = UDim2.new(0.4, 0, 0, 16)
	valLabel.Position = UDim2.new(0.6, 0, 0, 0)
	valLabel.BackgroundTransparency = 1
	valLabel.Text = tostring(defaultVal) .. (suffix or "")
	valLabel.FontFace = Fonts.Mono
	valLabel.TextSize = 11
	valLabel.TextColor3 = Theme.TextSecondary
	valLabel.TextXAlignment = Enum.TextXAlignment.Right
	valLabel.Parent = container

	local hitbox = Instance.new("Frame")
	hitbox.Size = UDim2.new(1, 0, 0, 20)
	hitbox.Position = UDim2.new(0, 0, 0, 16)
	hitbox.BackgroundTransparency = 1
	hitbox.Active = true
	hitbox.Parent = container

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 4)
	track.Position = UDim2.new(0, 0, 0.5, -2)
	track.BackgroundColor3 = Theme.Element
	track.BorderSizePixel = 0
	track.Parent = hitbox
	AddCorner(track, 2)

	local span = math.max(1e-6, maxVal - minVal)
	local ratio = math.clamp((defaultVal - minVal) / span, 0, 1)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	fill.BackgroundColor3 = Theme.Accent
	fill.BorderSizePixel = 0
	fill.Parent = track
	AddCorner(fill, 2)
	table.insert(ThemeRegistry.Sliders, fill)

	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.fromOffset(10, 10)
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
	thumb.BackgroundColor3 = Theme.Background
	thumb.BorderSizePixel = 0
	thumb.Parent = track
	AddCorner(thumb, 7)
	AddStroke(thumb, Color3.fromRGB(242, 242, 246), 2)

	local dragging = false
	local parentScroll = card.Parent and card.Parent:IsA("ScrollingFrame") and card.Parent or nil

	local function update(inputX)
		local rel = math.clamp((inputX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local value = math.floor((minVal + (maxVal - minVal) * rel) * 10 + 0.5) / 10
		fill.Size = UDim2.new(rel, 0, 1, 0)
		thumb.Position = UDim2.new(rel, 0, 0.5, 0)
		valLabel.Text = tostring(value) .. (suffix or "")
		if callback then callback(value) end
	end

	hitbox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			if parentScroll then parentScroll.ScrollingEnabled = false end
			Tween(thumb, TweenFast, { Size = UDim2.fromOffset(13, 13) })
			Tween(valLabel, TweenFast, { TextColor3 = Theme.TextPrimary })
			update(input.Position.X)
		end
	end)
	TrackConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			update(input.Position.X)
		end
	end))
	TrackConn(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			if parentScroll then parentScroll.ScrollingEnabled = true end
			Tween(thumb, TweenFast, { Size = UDim2.fromOffset(10, 10) })
			Tween(valLabel, TweenFast, { TextColor3 = Theme.TextSecondary })
		end
	end))
end

local function AddDropdown(card, text, options, defaultOption, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 26)
	row.BackgroundTransparency = 1
	row.Parent = card

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.45, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.FontFace = Fonts.Medium
	label.TextSize = 12
	label.TextColor3 = Theme.TextSecondary
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local current = defaultOption or options[1]
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.55, 0, 1, 0)
	btn.Position = UDim2.new(0.45, 0, 0, 0)
	btn.BackgroundColor3 = Theme.Element
	btn.Text = "  " .. tostring(current)
	btn.FontFace = Fonts.Medium
	btn.TextSize = 12
	btn.TextColor3 = Theme.TextPrimary
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.Parent = row
	AddCorner(btn, 5)
	AddStroke(btn, Theme.Border, 1)

	local arrow = CreateIcon(btn, Icons.ChevronDown, 12, Theme.TextSecondary)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Position = UDim2.new(1, -12, 0.5, 0)

	btn.MouseEnter:Connect(function()
		Tween(btn, TweenFast, { BackgroundColor3 = Theme.ElementHover })
	end)
	btn.MouseLeave:Connect(function()
		Tween(btn, TweenFast, { BackgroundColor3 = Theme.Element })
	end)

	btn.MouseButton1Click:Connect(function()
		if DropdownPopup.Visible and activeDropdownClose then
			CloseAllPopups()
			return
		end
		CloseAllPopups()
		dropdownToken += 1

		for _, child in ipairs(DropdownPopup:GetChildren()) do
			if child:IsA("TextButton") then pcall(function() child:Destroy() end) end
		end

		for _, opt in ipairs(options) do
			local item = Instance.new("TextButton")
			item.Size = UDim2.new(1, 0, 0, 24)
			item.BackgroundColor3 = (opt == current) and Theme.ElementHover or Theme.Card
			item.Text = "  " .. tostring(opt)
			item.FontFace = Fonts.Medium
			item.TextSize = 12
			item.TextColor3 = (opt == current) and Theme.Accent or Theme.TextPrimary
			item.TextXAlignment = Enum.TextXAlignment.Left
			item.AutoButtonColor = false
			item.ZIndex = 102
			item.Parent = DropdownPopup
			AddCorner(item, 4)

			item.MouseEnter:Connect(function()
				Tween(item, TweenFast, { BackgroundColor3 = Theme.ElementHover })
			end)
			item.MouseLeave:Connect(function()
				Tween(item, TweenFast, { BackgroundColor3 = (opt == current) and Theme.ElementHover or Theme.Card })
			end)
			item.MouseButton1Click:Connect(function()
				current = opt
				btn.Text = "  " .. tostring(opt)
				if callback then callback(opt) end
				CloseDropdown()
			end)
		end

		local absPos = btn.AbsolutePosition
		local absSize = btn.AbsoluteSize
		local viewSize = ScreenGui.AbsoluteSize
		local targetH = #options * 26 + 8
		local posY = math.clamp(absPos.Y + absSize.Y + 4, 8, math.max(8, viewSize.Y - targetH - 8))
		DropdownPopup.Position = UDim2.fromOffset(absPos.X, posY)
		DropdownPopup.Size = UDim2.fromOffset(absSize.X, 0)
		DropdownPopup.Visible = true

		Tween(arrow, TweenFast, { Rotation = 180 })
		Tween(DropdownPopup, TweenSmooth, { Size = UDim2.fromOffset(absSize.X, targetH) })
		activeDropdownClose = function()
			Tween(arrow, TweenFast, { Rotation = 0 })
		end
	end)
end

local function AddColorRow(card, text, colors, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 22)
	row.BackgroundTransparency = 1
	row.Parent = card

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.5, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.FontFace = Fonts.Medium
	label.TextSize = 12
	label.TextColor3 = Theme.TextSecondary
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(0.5, 0, 1, 0)
	holder.Position = UDim2.new(0.5, 0, 0, 0)
	holder.BackgroundTransparency = 1
	holder.Parent = row

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 6)
	layout.Parent = holder

	for i, c in ipairs(colors) do
		local currentColor = c
		local swatch = Instance.new("TextButton")
		swatch.Size = UDim2.fromOffset(16, 16)
		swatch.BackgroundColor3 = currentColor
		swatch.Text = ""
		swatch.AutoButtonColor = false
		swatch.Parent = holder
		AddCorner(swatch, 8)

		swatch.MouseEnter:Connect(function()
			Tween(swatch, TweenFast, { Size = UDim2.fromOffset(18, 18) })
		end)
		swatch.MouseLeave:Connect(function()
			Tween(swatch, TweenFast, { Size = UDim2.fromOffset(16, 16) })
		end)

		swatch.MouseButton1Click:Connect(function()
			OpenColorPicker(swatch, currentColor, function(newColor)
				currentColor = newColor
				if callback then callback(newColor, i) end
			end)
		end)
	end
end

local function AddButton(card, text, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 26)
	btn.BackgroundColor3 = Theme.Element
	btn.Text = text
	btn.FontFace = Fonts.Bold
	btn.TextSize = 12
	btn.TextColor3 = Theme.TextPrimary
	btn.AutoButtonColor = false
	btn.Parent = card
	AddCorner(btn, 6)
	AddStroke(btn, Theme.Border, 1)

	btn.MouseEnter:Connect(function()
		Tween(btn, TweenFast, { BackgroundColor3 = Theme.ElementHover })
	end)
	btn.MouseLeave:Connect(function()
		Tween(btn, TweenFast, { BackgroundColor3 = Theme.Element })
	end)
	btn.MouseButton1Click:Connect(function()
		PlayClick()
		if callback then callback() end
	end)
	return btn
end

local function AddTextBox(card, placeholder, defaultText, callback)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, 0, 0, 26)
	box.BackgroundColor3 = Theme.Element
	box.PlaceholderText = placeholder or "Enter text..."
	box.PlaceholderColor3 = Theme.TextSecondary
	box.Text = defaultText or ""
	box.FontFace = Fonts.Medium
	box.TextSize = 12
	box.TextColor3 = Theme.TextPrimary
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ClearTextOnFocus = false
	box.Parent = card
	AddCorner(box, 6)
	AddStroke(box, Theme.Border, 1)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = box

	box.FocusLost:Connect(function()
		if callback then callback(box.Text) end
	end)
	return box
end

-- ==========================================
-- СТРАНИЦЫ ДЛЯ ВСЕХ ВКЛАДОК
-- ==========================================
local allPages = {}
local function RegisterPage(name)
	local page, left, right = CreateTwoColumnPage()
	allPages[name] = page
	return page, left, right
end

local _, ProfileLeft, ProfileRight = RegisterPage("Profile")
local _, WorldLeft, WorldRight = RegisterPage("World")
local _, ChamsLeft, ChamsRight = RegisterPage("Chams")
local _, MapLeft, MapRight = RegisterPage("Map")
local _, ConfigLeft, ConfigRight = RegisterPage("Config")
local _, SettingsLeft, SettingsRight = RegisterPage("Settings")
local _, AimbotLeft, AimbotRight = RegisterPage("Aimbot")
local _, MiscLeft, MiscRight = RegisterPage("Misc")
local _, SkinsLeft, SkinsRight = RegisterPage("Skins")

local function UpdateAccentColor(newColor)
	Theme.Accent = newColor
	Theme.AccentSoft = newColor:Lerp(Color3.new(1, 1, 1), 0.25)
	local edgeColor = newColor:Lerp(Color3.new(0, 0, 0), 0.45)

	LogoLabel.TextColor3 = Theme.Accent
	FloatBtn.TextColor3 = Theme.Accent
	FloatStroke.Color = Theme.Accent

	local lineSeq = ColorSequence.new({
		ColorSequenceKeypoint.new(0, edgeColor),
		ColorSequenceKeypoint.new(0.5, Theme.AccentSoft),
		ColorSequenceKeypoint.new(1, edgeColor),
	})
	for _, grad in ipairs(ThemeRegistry.GradientLines) do
		grad.Color = lineSeq
	end

	local fadeSeq = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.Accent),
		ColorSequenceKeypoint.new(0.5, Theme.AccentSoft),
		ColorSequenceKeypoint.new(1, Theme.Accent),
	})
	for _, grad in ipairs(ThemeRegistry.FadeGradients) do
		grad.Color = fadeSeq
	end

	for _, t in ipairs(ThemeRegistry.Toggles) do
		if t.GetState() then
			t.Switch.BackgroundColor3 = Theme.Accent
		end
	end

	for _, fill in ipairs(ThemeRegistry.Sliders) do
		fill.BackgroundColor3 = Theme.Accent
	end

	for _, item in ipairs(subTabs) do
		if item.Active then
			item.Icon.ImageColor3 = Theme.Accent
		end
	end

	for _, b in ipairs(bottomButtons) do
		if b.Active then
			b.Icon.ImageColor3 = Theme.Accent
		end
	end
end

local function UpdateWatermarkAccent(newColor)
	local soft = newColor:Lerp(Color3.new(1, 1, 1), 0.25)
	local edge = newColor:Lerp(Color3.new(0, 0, 0), 0.45)

	WmLogo.TextColor3 = newColor
	WmBadge.BackgroundColor3 = newColor:Lerp(Color3.fromRGB(12, 12, 15), 0.8)

	if ThemeRegistry.WatermarkGradient then
		ThemeRegistry.WatermarkGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, edge),
			ColorSequenceKeypoint.new(0.5, soft),
			ColorSequenceKeypoint.new(1, edge),
		})
	end

	for _, ic in ipairs(ThemeRegistry.WatermarkAccentIcons) do
		ic.ImageColor3 = newColor
	end
end

local function UpdateMenuOpacity(percent)
	local t = math.clamp(1 - (percent / 100), 0, 0.8)
	MainFrame.BackgroundTransparency = t
	TopBar.BackgroundTransparency = t
	BottomBar.BackgroundTransparency = t
	TopBarCover.Visible = (t == 0)
	BottomBarCover.Visible = (t == 0)
	PickerFrame.BackgroundTransparency = t
	DropdownPopup.BackgroundTransparency = t
	Watermark.BackgroundTransparency = t
	for _, card in ipairs(ThemeRegistry.Cards) do
		card.BackgroundTransparency = math.clamp(t * 0.85, 0, 0.75)
	end
end

local AppState = {
	Language = "EN",
	MenuAccent = Theme.Accent,
	WatermarkAccent = Theme.Accent,
	WatermarkBG = Color3.fromRGB(12, 12, 15),
	MenuBG = Theme.Background,
	MenuOpacity = 100,
	ThemePreset = "Dark",
	ConfigFile = "zenin_steclov_cfg.json",
	ConfigName = "default",
}

local function UpdateMenuBackground(color)
	AppState.MenuBG = color
	Theme.Background = color
	Theme.Header = color:Lerp(Color3.new(0, 0, 0), 0.2)
	Theme.Card = color:Lerp(Color3.new(1, 1, 1), 0.04)
	MainFrame.BackgroundColor3 = Theme.Background
	TopBar.BackgroundColor3 = Theme.Header
	TopBarCover.BackgroundColor3 = Theme.Header
	BottomBar.BackgroundColor3 = Theme.Header
	BottomBarCover.BackgroundColor3 = Theme.Header
	PickerFrame.BackgroundColor3 = Theme.Card
	DropdownPopup.BackgroundColor3 = Theme.Card
	for _, card in ipairs(ThemeRegistry.Cards) do
		card.BackgroundColor3 = Theme.Card
	end
end

local function ApplyThemePreset(preset)
	AppState.ThemePreset = preset
	if preset == "Dark" then
		UpdateMenuBackground(Color3.fromRGB(16, 16, 19))
		UpdateMenuOpacity(100)
	elseif preset == "Glass" then
		UpdateMenuBackground(Color3.fromRGB(18, 20, 26))
		UpdateMenuOpacity(68)
	elseif preset == "Midnight" then
		UpdateMenuBackground(Color3.fromRGB(10, 12, 20))
		UpdateMenuOpacity(92)
	end
end

local LangDict = {
	EN = {
		Saved = "Config saved",
		Loaded = "Config loaded",
		NoFile = "Config file not found",
		NoFS = "Executor has no file API",
		ThemeChanged = "Theme updated",
		LangChanged = "Language: English",
	},
	RU = {
		Saved = "Конфиг сохранён",
		Loaded = "Конфиг загружен",
		NoFile = "Файл конфига не найден",
		NoFS = "Нет поддержки writefile/readfile",
		ThemeChanged = "Тема обновлена",
		LangChanged = "Язык: Русский",
	},
}

local function T(key)
	local dict = LangDict[AppState.Language] or LangDict.EN
	return dict[key] or key
end

local TabTranslations = {
	RU = {
		Aimbot = "Аимбот", Visuals = "Визуалы", Misc = "Разное", Skins = "Скины",
		Profile = "Профиль", World = "Мир", Chams = "Чамсы", Map = "Карта", Config = "Конфиг", Settings = "Настройки",
	},
	EN = {
		Aimbot = "Aimbot", Visuals = "Visuals", Misc = "Misc", Skins = "Skins",
		Profile = "Profile", World = "World", Chams = "Chams", Map = "Map", Config = "Config", Settings = "Settings",
	},
}

local function ApplyLanguage(lang)
	AppState.Language = lang
	local map = TabTranslations[lang] or TabTranslations.EN
	for _, b in ipairs(bottomButtons) do
		if map[b.Name] then
			b.Label.Text = map[b.Name]
		end
	end
	for _, item in ipairs(subTabs) do
		if map[item.PageName] then
			item.Label.Text = map[item.PageName]
		end
	end
	Notify("Zenin Internal", T("LangChanged"), 2)
end

local function ColorToTable(c) return { c.R, c.G, c.B } end
local function TableToColor(t, fallback)
	if type(t) == "table" and #t == 3 then
		return Color3.new(t[1], t[2], t[3])
	end
	return fallback
end

local function SaveConfigToPath(path)
	if typeof(writefile) ~= "function" then
		Notify("Config", T("NoFS"), 2.5)
		return
	end
	local payload = {
		Language = AppState.Language,
		MenuAccent = ColorToTable(AppState.MenuAccent),
		WatermarkAccent = ColorToTable(AppState.WatermarkAccent),
		WatermarkBG = ColorToTable(AppState.WatermarkBG),
		MenuBG = ColorToTable(AppState.MenuBG),
		MenuOpacity = AppState.MenuOpacity,
		ThemePreset = AppState.ThemePreset,
	}
	local ok = pcall(function()
		writefile(path, HttpService:JSONEncode(payload))
	end)
	Notify("Config", ok and T("Saved") or T("NoFS"), 2.2)
end

local function LoadConfigFromPath(path)
	if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then
		Notify("Config", T("NoFS"), 2.5)
		return
	end
	if not isfile(path) then
		Notify("Config", T("NoFile"), 2.5)
		return
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if ok and type(data) == "table" then
		if data.MenuAccent then
			AppState.MenuAccent = TableToColor(data.MenuAccent, Theme.Accent)
			UpdateAccentColor(AppState.MenuAccent)
		end
		if data.WatermarkAccent then
			AppState.WatermarkAccent = TableToColor(data.WatermarkAccent, Theme.Accent)
			UpdateWatermarkAccent(AppState.WatermarkAccent)
		end
		if data.WatermarkBG then
			AppState.WatermarkBG = TableToColor(data.WatermarkBG, Color3.fromRGB(12, 12, 15))
			Watermark.BackgroundColor3 = AppState.WatermarkBG
		end
		if data.MenuBG then
			UpdateMenuBackground(TableToColor(data.MenuBG, Theme.Background))
		end
		if type(data.MenuOpacity) == "number" then
			AppState.MenuOpacity = data.MenuOpacity
			UpdateMenuOpacity(data.MenuOpacity)
		end
		if data.Language then
			ApplyLanguage(data.Language)
		end
		Notify("Config", T("Loaded"), 2.2)
	end
end

local RainbowState = { Enabled = false, Hue = 0 }

-- Profile
do
	local pInfo = CreateCard(ProfileLeft, "Session", "Client & display info")
	AddToggle(pInfo, "Compact Header", false)
	AddToggle(pInfo, "Show Username", true)
	AddDropdown(pInfo, "Language", { "EN", "RU" }, "EN", function(lang)
		ApplyLanguage(lang)
	end)

	local pTheme = CreateCard(ProfileRight, "Appearance", "Menu accent & layout")
	AddDropdown(pTheme, "Theme Preset", { "Dark", "Glass", "Midnight" }, "Dark", function(preset)
		ApplyThemePreset(preset)
		Notify("Appearance", T("ThemeChanged") .. ": " .. preset, 2)
	end)
	AddDropdown(pTheme, "Menu Particles", { "None", "Snow", "Stars", "Sakura" }, "None", function(mode)
		SetMenuParticles(mode)
	end)
	AddToggle(pTheme, "Rainbow RGB Mode", false, function(val)
		RainbowState.Enabled = val
		SetKeybindActive("Rainbow RGB", val)
	end)
	TrackConn(RunService.RenderStepped:Connect(function(dt)
		if not RainbowState.Enabled then return end
		RainbowState.Hue = (RainbowState.Hue + dt * 0.18) % 1
		local c = Color3.fromHSV(RainbowState.Hue, 0.85, 1)
		UpdateAccentColor(c)
		UpdateWatermarkAccent(c)
		FovStroke.Color = c
	end))
	AddColorRow(pTheme, "Menu Accent", { Theme.Accent }, function(color)
		AppState.MenuAccent = color
		UpdateAccentColor(color)
	end)
	AddColorRow(pTheme, "Menu Background", { Theme.Background }, function(color)
		UpdateMenuBackground(color)
	end)
	AddColorRow(pTheme, "Watermark Accent", { Theme.Accent }, function(color)
		AppState.WatermarkAccent = color
		UpdateWatermarkAccent(color)
	end)
	AddColorRow(pTheme, "Watermark BG", { Color3.fromRGB(12, 12, 15) }, function(color)
		AppState.WatermarkBG = color
		Watermark.BackgroundColor3 = color
	end)
	AddSlider(pTheme, "Menu Opacity", 30, 100, 100, "%", function(val)
		AppState.MenuOpacity = val
		UpdateMenuOpacity(val)
	end)
end

-- ==========================================
-- WORLD (LIGHTING + EFFECTS + THIRD PERSON)
-- ==========================================
local WorldCtx = {
	Orig = {
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		ColorShift_Top = Lighting.ColorShift_Top,
		ClockTime = Lighting.ClockTime,
		GeographicLatitude = Lighting.GeographicLatitude,
		FogEnd = Lighting.FogEnd,
		FogColor = Lighting.FogColor,
		GlobalShadows = Lighting.GlobalShadows,
		Brightness = Lighting.Brightness,
		FOV = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70,
		CameraType = workspace.CurrentCamera and workspace.CurrentCamera.CameraType or Enum.CameraType.Custom,
		MaxZoom = LocalPlayer.CameraMaxZoomDistance,
		MinZoom = LocalPlayer.CameraMinZoomDistance,
	},
	State = {
		SkyColor = false,
		OverrideSun = false,
		IllumColor = Color3.fromRGB(255, 255, 255),
		OverrideRot = false,
		Pitch = 93,
		Yaw = 180,
		Removals = "None",
		ColoredFog = false,
		FogColor = Color3.fromRGB(120, 130, 160),
		FogEnd = 250,
		Fullbright = false,
		Bloom = false,
		StarNight = false,
		Particles = "None",
		CameraFOV = 70,
		ThirdPerson = false,
		TPMode = "Through Walls", -- "Through Walls" or "Wall Collision"
		TPDistance = 10,
		TPOffsetX = 1.5,
		TPOffsetY = 1.8,
	},
	Bloom = nil,
	Part = nil,
	Emitter = nil,
	Sky = nil,
	CamYaw = 0,
	CamPitch = -0.15,
}

do
	local bloom = Instance.new("BloomEffect")
	bloom.Name = RandomName(8)
	bloom.Enabled = false
	bloom.Intensity = 0.6
	bloom.Size = 24
	bloom.Threshold = 1.2
	bloom.Parent = Lighting
	WorldCtx.Bloom = bloom

	local part = Instance.new("Part")
	part.Name = RandomName(8)
	part.Size = Vector3.new(40, 1, 40)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = workspace
	WorldCtx.Part = part

	local em = Instance.new("ParticleEmitter")
	em.Enabled = false
	em.Rate = 45
	em.Lifetime = NumberRange.new(3, 6)
	em.Speed = NumberRange.new(4, 9)
	em.EmissionDirection = Enum.NormalId.Bottom
	em.SpreadAngle = Vector2.new(25, 25)
	em.Parent = part
	WorldCtx.Emitter = em
end

local function ApplyWorldLighting()
	local s = WorldCtx.State
	local o = WorldCtx.Orig
	if s.SkyColor or s.OverrideSun then
		Lighting.Ambient = s.IllumColor:Lerp(Color3.new(0, 0, 0), 0.35)
		Lighting.OutdoorAmbient = s.IllumColor
		Lighting.ColorShift_Top = s.IllumColor
	else
		Lighting.Ambient = o.Ambient
		Lighting.OutdoorAmbient = o.OutdoorAmbient
		Lighting.ColorShift_Top = o.ColorShift_Top
	end

	if s.OverrideRot then
		Lighting.ClockTime = math.clamp((s.Yaw / 360) * 24, 0, 24)
		Lighting.GeographicLatitude = math.clamp(s.Pitch - 90, -90, 90)
	else
		Lighting.ClockTime = o.ClockTime
		Lighting.GeographicLatitude = o.GeographicLatitude
	end

	if s.Removals == "Fog" then
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = o.GlobalShadows
	elseif s.Removals == "Shadows" then
		Lighting.GlobalShadows = false
		Lighting.FogEnd = o.FogEnd
	else
		Lighting.FogEnd = o.FogEnd
		Lighting.GlobalShadows = o.GlobalShadows
	end
end

local function ApplyWorldEffects()
	local s = WorldCtx.State
	local o = WorldCtx.Orig
	if s.Fullbright then
		Lighting.Brightness = 3
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(200, 200, 200)
		Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
	else
		Lighting.Brightness = o.Brightness
		ApplyWorldLighting()
	end

	if s.ColoredFog then
		Lighting.FogColor = s.FogColor
		Lighting.FogStart = 10
		Lighting.FogEnd = s.FogEnd
	else
		Lighting.FogColor = o.FogColor
		if s.Removals ~= "Fog" then
			Lighting.FogEnd = o.FogEnd
		end
	end

	if WorldCtx.Bloom then
		WorldCtx.Bloom.Enabled = s.Bloom
	end

	if s.StarNight then
		Lighting.ClockTime = 0
		if not WorldCtx.Sky then
			local sk = Instance.new("Sky")
			sk.Name = RandomName(8)
			sk.StarCount = 5000
			sk.CelestialBodiesShown = true
			sk.Parent = Lighting
			WorldCtx.Sky = sk
		end
	else
		if WorldCtx.Sky then
			pcall(function() WorldCtx.Sky:Destroy() end)
			WorldCtx.Sky = nil
		end
		if not s.OverrideRot then
			Lighting.ClockTime = o.ClockTime
		end
	end

	local em = WorldCtx.Emitter
	if em then
		if s.Particles == "None" then
			em.Enabled = false
		else
			em.Enabled = true
			if s.Particles == "Snow" then
				em.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
				em.Size = NumberSequence.new(0.25)
				em.Rate = 55
				em.Speed = NumberRange.new(5, 10)
				em.LightEmission = 0.2
			elseif s.Particles == "Stars" then
				em.Color = ColorSequence.new(Color3.fromRGB(255, 235, 140))
				em.Size = NumberSequence.new(0.35)
				em.Rate = 30
				em.Speed = NumberRange.new(1, 3)
				em.LightEmission = 1
			elseif s.Particles == "Sakura" then
				em.Color = ColorSequence.new(Color3.fromRGB(255, 150, 195))
				em.Size = NumberSequence.new(0.3)
				em.Rate = 40
				em.Speed = NumberRange.new(3, 7)
				em.LightEmission = 0.3
			end
		end
	end

	if workspace.CurrentCamera then
		workspace.CurrentCamera.FieldOfView = s.CameraFOV
	end
	SetKeybindActive("Fullbright", s.Fullbright)
end

local function ResetThirdPersonCamera()
	local cam = workspace.CurrentCamera
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then cam.CameraSubject = hum end
	end
	pcall(function()
		LocalPlayer.CameraMaxZoomDistance = WorldCtx.Orig.MaxZoom
		LocalPlayer.CameraMinZoomDistance = WorldCtx.Orig.MinZoom
	end)
end

TrackConn(UserInputService.InputChanged:Connect(function(input)
	if not WorldCtx.State.ThirdPerson then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		local sens = 0.004
		WorldCtx.CamYaw = WorldCtx.CamYaw - input.Delta.X * sens
		WorldCtx.CamPitch = math.clamp(WorldCtx.CamPitch - input.Delta.Y * sens, -1.35, 1.35)
	end
end))

TrackConn(RunService.RenderStepped:Connect(function()
	if WorldCtx.Emitter and WorldCtx.Emitter.Enabled and WorldCtx.Part and workspace.CurrentCamera then
		WorldCtx.Part.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position + Vector3.new(0, 22, 0))
	end

	local s = WorldCtx.State
	local cam = workspace.CurrentCamera
	if s.ThirdPerson and cam then
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if root then
			cam.CameraType = Enum.CameraType.Scriptable
			local pivot = root.Position + Vector3.new(0, s.TPOffsetY, 0)
			local rotCF = CFrame.fromOrientation(WorldCtx.CamPitch, WorldCtx.CamYaw, 0)
			local forwardLook = rotCF.LookVector
			local rightVec = rotCF.RightVector * s.TPOffsetX
			local backVec = forwardLook * (-s.TPDistance)
			local desiredPos = pivot + rightVec + backVec

			if s.TPMode == "Wall Collision" then
				local rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Exclude
				local ignoreList = { char }
				if WorldCtx.Part then table.insert(ignoreList, WorldCtx.Part) end
				rayParams.FilterDescendantsInstances = ignoreList

				local offsetFromPivot = desiredPos - pivot
				local dist = offsetFromPivot.Magnitude
				if dist > 0.05 then
					local result = workspace:Raycast(pivot, offsetFromPivot.Unit * dist, rayParams)
					if result then
						local safeDist = math.max(0.6, result.Distance - 0.5)
						desiredPos = pivot + offsetFromPivot.Unit * safeDist
					end
				end
			end

			local lookTarget = desiredPos + forwardLook * 100
			cam.CFrame = CFrame.lookAt(desiredPos, lookTarget)

			-- Разворачиваем персонажа по горизонтали в направление взгляда камеры, чтобы пули/выстрелы летели вперёд по прицелу, а не в спину
			local flatLook = Vector3.new(forwardLook.X, 0, forwardLook.Z)
			if flatLook.Magnitude > 0.001 and (not hum or hum.Health > 0) then
				local facePos = Vector3.new(root.Position.X + flatLook.X, root.Position.Y, root.Position.Z + flatLook.Z)
				if not hum or not hum.PlatformStand then
					local _, curY, _ = root.CFrame:ToOrientation()
					local targetCFrame = CFrame.lookAt(root.Position, facePos)
					local _, targetY, _ = targetCFrame:ToOrientation()
					local diffY = math.atan2(math.sin(targetY - curY), math.cos(targetY - curY))
					root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, curY + diffY * 0.45, 0)
				end
			end
		end
	end
end))

RegisterCleanup(function()
	ResetThirdPersonCamera()
	if WorldCtx.Bloom then pcall(function() WorldCtx.Bloom:Destroy() end) end
	if WorldCtx.Part then pcall(function() WorldCtx.Part:Destroy() end) end
	if WorldCtx.Sky then pcall(function() WorldCtx.Sky:Destroy() end) end
	pcall(function()
		Lighting.Ambient = WorldCtx.Orig.Ambient
		Lighting.OutdoorAmbient = WorldCtx.Orig.OutdoorAmbient
		Lighting.ColorShift_Top = WorldCtx.Orig.ColorShift_Top
		Lighting.ClockTime = WorldCtx.Orig.ClockTime
		Lighting.GeographicLatitude = WorldCtx.Orig.GeographicLatitude
		Lighting.FogEnd = WorldCtx.Orig.FogEnd
		Lighting.FogColor = WorldCtx.Orig.FogColor
		Lighting.GlobalShadows = WorldCtx.Orig.GlobalShadows
		Lighting.Brightness = WorldCtx.Orig.Brightness
		if workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = WorldCtx.Orig.FOV
		end
	end)
end)

do
	local tpCard = CreateCard(WorldLeft, "Third Person", "Camera offset & wall behavior")
	AddToggle(tpCard, "Third Person", false, function(val)
		WorldCtx.State.ThirdPerson = val
		SetKeybindActive("Third Person", val, WorldCtx.State.TPMode)
		if val then
			local cam = workspace.CurrentCamera
			if cam then
				local _, y, _ = cam.CFrame:ToOrientation()
				WorldCtx.CamYaw = y
				WorldCtx.CamPitch = -0.15
			end
		else
			ResetThirdPersonCamera()
		end
	end)
	AddDropdown(tpCard, "Camera Mode", { "Through Walls", "Wall Collision" }, "Through Walls", function(opt)
		WorldCtx.State.TPMode = opt
		if WorldCtx.State.ThirdPerson then
			SetKeybindActive("Third Person", true, opt)
		end
	end)
	AddSlider(tpCard, "Distance", 3, 25, 10, "m", function(val)
		WorldCtx.State.TPDistance = val
	end)
	AddSlider(tpCard, "Side Offset", -6, 6, 1.5, "m", function(val)
		WorldCtx.State.TPOffsetX = val
	end)
	AddSlider(tpCard, "Height Offset", -3, 6, 1.8, "m", function(val)
		WorldCtx.State.TPOffsetY = val
	end)

	local skyCard = CreateCard(WorldLeft, "Environment", nil)
	AddToggle(skyCard, "Sky Color", false, function(val)
		WorldCtx.State.SkyColor = val
		ApplyWorldLighting()
	end)
	AddToggle(skyCard, "Override Sunlight", false, function(val)
		WorldCtx.State.OverrideSun = val
		ApplyWorldLighting()
	end)
	AddColorRow(skyCard, "Illumination Color", { Color3.fromRGB(255, 255, 255) }, function(color)
		WorldCtx.State.IllumColor = color
		ApplyWorldLighting()
	end)
	AddToggle(skyCard, "Override Rotation", false, function(val)
		WorldCtx.State.OverrideRot = val
		ApplyWorldLighting()
	end)
	AddSlider(skyCard, "Pitch", 0, 180, 93, "", function(val)
		WorldCtx.State.Pitch = val
		ApplyWorldLighting()
	end)
	AddSlider(skyCard, "Yaw", 0, 360, 180, "", function(val)
		WorldCtx.State.Yaw = val
		ApplyWorldLighting()
	end)
	AddDropdown(skyCard, "Removals", { "None", "Fog", "Shadows" }, "None", function(opt)
		WorldCtx.State.Removals = opt
		ApplyWorldLighting()
	end)

	local fxCard = CreateCard(WorldRight, "World Effects", "Fog, stars, bloom & camera")
	AddToggle(fxCard, "Colored Fog", false, function(val)
		WorldCtx.State.ColoredFog = val
		ApplyWorldEffects()
	end)
	AddColorRow(fxCard, "Fog Color", { WorldCtx.State.FogColor }, function(color)
		WorldCtx.State.FogColor = color
		ApplyWorldEffects()
	end)
	AddSlider(fxCard, "Fog Distance", 50, 1500, 250, "", function(val)
		WorldCtx.State.FogEnd = val
		ApplyWorldEffects()
	end)
	AddDropdown(fxCard, "World Particles", { "None", "Snow", "Stars", "Sakura" }, "None", function(opt)
		WorldCtx.State.Particles = opt
		ApplyWorldEffects()
	end)
	AddToggle(fxCard, "Starry Night", false, function(val)
		WorldCtx.State.StarNight = val
		ApplyWorldEffects()
	end)
	AddToggle(fxCard, "Bloom Glow", false, function(val)
		WorldCtx.State.Bloom = val
		ApplyWorldEffects()
	end)
	AddToggle(fxCard, "Fullbright", false, function(val)
		WorldCtx.State.Fullbright = val
		ApplyWorldEffects()
	end)
	AddSlider(fxCard, "Camera FOV", 70, 120, 70, "°", function(val)
		WorldCtx.State.CameraFOV = val
		ApplyWorldEffects()
	end)

	local angleCard = CreateCard(WorldRight, "Viewmodel", nil)
	AddToggle(angleCard, "Override Angles", false)
	AddSlider(angleCard, "Pitch", -180, 180, 0, "°")
	AddSlider(angleCard, "Yaw", -180, 180, 0, "°")
	AddSlider(angleCard, "Roll", -180, 180, 0, "°")
	AddToggle(angleCard, "Left Hand", false)
end

-- ==========================================
-- CHAMS + ESP + TRACERS + LOCAL VISUALS
-- ==========================================
local VisCtx = {
	Chams = {
		Enabled = false,
		BehindWalls = true,
		Type = "Solid",
		FillColor = Color3.fromRGB(255, 86, 72),
		OutlineColor = Color3.fromRGB(95, 225, 115),
		Highlights = {},
	},
	Esp = {
		Enabled = false,
		ShowName = true,
		ShowDistance = true,
		ShowHP = true,
		TeamCheck = false,
		Color = Color3.fromRGB(242, 242, 246),
		Items = {},
	},
	Tracers = {
		Enabled = false,
		Lines = {},
	},
	CharVis = {
		Halo = false,
		Trail = false,
		Color = Theme.Accent,
		HaloPart = nil,
		TrailObj = nil,
		TrailAtt0 = nil,
		TrailAtt1 = nil,
	},
}

do
	local function UpdateHighlightProps(hl)
		local c = VisCtx.Chams
		hl.Enabled = c.Enabled
		hl.DepthMode = c.BehindWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
		hl.FillColor = c.FillColor
		hl.OutlineColor = c.OutlineColor
		if c.Type == "Solid" then
			hl.FillTransparency = 0.25
			hl.OutlineTransparency = 0
		elseif c.Type == "Glow" then
			hl.FillTransparency = 0.7
			hl.OutlineTransparency = 0
		else
			hl.FillTransparency = 0
			hl.OutlineTransparency = 1
		end
	end

	local function ApplyChamsToChar(plr, char)
		if plr == LocalPlayer or not char then return end
		if VisCtx.Chams.Highlights[plr] then
			pcall(function() VisCtx.Chams.Highlights[plr]:Destroy() end)
		end
		local hl = Instance.new("Highlight")
		hl.Name = RandomName(8)
		hl.Adornee = char
		UpdateHighlightProps(hl)
		hl.Parent = ScreenGui
		VisCtx.Chams.Highlights[plr] = hl
	end

	local function RefreshAllChams()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local existing = VisCtx.Chams.Highlights[plr]
				if existing and existing.Parent then
					UpdateHighlightProps(existing)
				elseif plr.Character then
					ApplyChamsToChar(plr, plr.Character)
				end
			end
		end
	end

	local function RemoveEsp(plr)
		local item = VisCtx.Esp.Items[plr]
		if item then
			pcall(function() item.Gui:Destroy() end)
			VisCtx.Esp.Items[plr] = nil
		end
	end

	local function GetCharAnchor(char)
		if not char then return nil end
		return char:FindFirstChild("HumanoidRootPart")
			or char:FindFirstChild("Head")
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")
			or char.PrimaryPart
			or char:FindFirstChildWhichIsA("BasePart", true)
	end

	-- Починенный ESP: стабильный BillboardGui с MaxDistance = math.huge, Active = false и корректным обновлением
	local function CreateEspForChar(plr, char)
		if plr == LocalPlayer or not char then return end
		local adornee = GetCharAnchor(char)
		if not adornee then
			adornee = char:WaitForChild("HumanoidRootPart", 2) or char:FindFirstChildWhichIsA("BasePart", true)
		end
		if not adornee or not char.Parent then return end
		RemoveEsp(plr)

		local bb = Instance.new("BillboardGui")
		bb.Name = RandomName(8)
		bb.Adornee = adornee
		bb.Size = UDim2.fromOffset(150, 48)
		bb.StudsOffset = Vector3.new(0, 3.0, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = math.huge
		bb.Active = false
		bb.ResetOnSpawn = false
		bb.Enabled = VisCtx.Esp.Enabled
		bb.Parent = ScreenGui

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, 0, 0, 16)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = plr.DisplayName
		nameLbl.FontFace = Fonts.Bold
		nameLbl.TextSize = 12
		nameLbl.TextColor3 = VisCtx.Esp.Color
		nameLbl.TextStrokeTransparency = 0.25
		nameLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
		nameLbl.Parent = bb

		local infoLbl = Instance.new("TextLabel")
		infoLbl.Size = UDim2.new(1, 0, 0, 14)
		infoLbl.Position = UDim2.fromOffset(0, 16)
		infoLbl.BackgroundTransparency = 1
		infoLbl.Text = ""
		infoLbl.FontFace = Fonts.Mono
		infoLbl.TextSize = 11
		infoLbl.TextColor3 = Color3.fromRGB(220, 220, 230)
		infoLbl.TextStrokeTransparency = 0.25
		infoLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
		infoLbl.Parent = bb

		local hpBg = Instance.new("Frame")
		hpBg.Size = UDim2.fromOffset(70, 4)
		hpBg.AnchorPoint = Vector2.new(0.5, 0)
		hpBg.Position = UDim2.new(0.5, 0, 0, 33)
		hpBg.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		hpBg.BorderSizePixel = 0
		hpBg.Parent = bb
		AddCorner(hpBg, 2)

		local hpFill = Instance.new("Frame")
		hpFill.Size = UDim2.fromScale(1, 1)
		hpFill.BackgroundColor3 = Color3.fromRGB(95, 225, 115)
		hpFill.BorderSizePixel = 0
		hpFill.Parent = hpBg
		AddCorner(hpFill, 2)

		VisCtx.Esp.Items[plr] = { Gui = bb, Name = nameLbl, Info = infoLbl, HpBg = hpBg, HpFill = hpFill }
	end

	local function RemoveTracer(plr)
		if VisCtx.Tracers.Lines[plr] then
			pcall(function() VisCtx.Tracers.Lines[plr]:Destroy() end)
			VisCtx.Tracers.Lines[plr] = nil
		end
	end

	local function ClearCharVisuals()
		local cv = VisCtx.CharVis
		if cv.HaloPart then pcall(function() cv.HaloPart:Destroy() end); cv.HaloPart = nil end
		if cv.TrailObj then pcall(function() cv.TrailObj:Destroy() end); cv.TrailObj = nil end
		if cv.TrailAtt0 then pcall(function() cv.TrailAtt0:Destroy() end); cv.TrailAtt0 = nil end
		if cv.TrailAtt1 then pcall(function() cv.TrailAtt1:Destroy() end); cv.TrailAtt1 = nil end
	end

	local function ApplyCharVisuals()
		ClearCharVisuals()
		local char = LocalPlayer.Character
		local cv = VisCtx.CharVis
		if not char then return end
		if cv.Halo then
			local head = char:FindFirstChild("Head")
			if head then
				local p = Instance.new("Part")
				p.Name = RandomName(8)
				p.Shape = Enum.PartType.Cylinder
				p.Size = Vector3.new(0.18, 2.8, 2.8)
				p.Material = Enum.Material.Neon
				p.Color = cv.Color
				p.Transparency = 0.25
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.Parent = workspace
				cv.HaloPart = p
			end
		end
		if cv.Trail then
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				local a0 = Instance.new("Attachment", root)
				a0.Position = Vector3.new(0, 1.2, 0)
				local a1 = Instance.new("Attachment", root)
				a1.Position = Vector3.new(0, -1.2, 0)
				local tr = Instance.new("Trail")
				tr.Attachment0 = a0
				tr.Attachment1 = a1
				tr.Lifetime = 0.65
				tr.Color = ColorSequence.new(cv.Color)
				tr.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.15),
					NumberSequenceKeypoint.new(1, 1),
				})
				tr.LightEmission = 1
				tr.Parent = root
				cv.TrailAtt0, cv.TrailAtt1, cv.TrailObj = a0, a1, tr
			end
		end
	end

	local function SetupPlayerVisuals(plr)
		if plr == LocalPlayer then return end
		if plr.Character then
			ApplyChamsToChar(plr, plr.Character)
			CreateEspForChar(plr, plr.Character)
		end
		TrackConn(plr.CharacterAdded:Connect(function(char)
			ApplyChamsToChar(plr, char)
			CreateEspForChar(plr, char)
			TrackConn(char.ChildAdded:Connect(function(child)
				if child:IsA("BasePart") and (child.Name == "HumanoidRootPart" or child.Name == "Head" or child.Name == "UpperTorso" or child.Name == "Torso") then
					CreateEspForChar(plr, char)
				end
			end))
		end))
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		SetupPlayerVisuals(plr)
	end

	TrackConn(Players.PlayerAdded:Connect(function(plr)
		SetupPlayerVisuals(plr)
	end))

	TrackConn(Players.PlayerRemoving:Connect(function(plr)
		if VisCtx.Chams.Highlights[plr] then
			pcall(function() VisCtx.Chams.Highlights[plr]:Destroy() end)
			VisCtx.Chams.Highlights[plr] = nil
		end
		RemoveEsp(plr)
		RemoveTracer(plr)
	end))

	TrackConn(LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.4)
		if VisCtx.CharVis.Halo or VisCtx.CharVis.Trail then ApplyCharVisuals() end
	end))

	RegisterCleanup(function()
		for _, hl in pairs(VisCtx.Chams.Highlights) do pcall(function() hl:Destroy() end) end
		table.clear(VisCtx.Chams.Highlights)
		for plr in pairs(VisCtx.Esp.Items) do RemoveEsp(plr) end
		for plr in pairs(VisCtx.Tracers.Lines) do RemoveTracer(plr) end
		ClearCharVisuals()
	end)

	TrackConn(RunService.RenderStepped:Connect(function()
		local myChar = LocalPlayer.Character
		local myRoot = GetCharAnchor(myChar)
		local cam = workspace.CurrentCamera

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local char = plr.Character
				local root = GetCharAnchor(char)
				local hum = char:FindFirstChildOfClass("Humanoid")
				local isAlive = hum and (hum.Health > 0) or (root ~= nil)
				local sameTeam = VisCtx.Esp.TeamCheck and LocalPlayer.Team and plr.Team == LocalPlayer.Team

				if VisCtx.Esp.Enabled and root and isAlive and not sameTeam then
					local esp = VisCtx.Esp.Items[plr]
					if not esp or not esp.Gui or not esp.Gui.Parent then
						CreateEspForChar(plr, char)
						esp = VisCtx.Esp.Items[plr]
					end
					if esp and esp.Gui then
						esp.Gui.Enabled = true
						if esp.Gui.Adornee ~= root then
							esp.Gui.Adornee = root
						end
						esp.Name.Visible = VisCtx.Esp.ShowName
						esp.Name.Text = plr.DisplayName
						esp.Name.TextColor3 = VisCtx.Esp.Color
						local distText = ""
						if VisCtx.Esp.ShowDistance and myRoot and root then
							distText = tostring(math.floor((myRoot.Position - root.Position).Magnitude)) .. "m"
						end
						esp.Info.Visible = VisCtx.Esp.ShowDistance
						esp.Info.Text = distText
						esp.HpBg.Visible = VisCtx.Esp.ShowHP and (hum ~= nil)
						if VisCtx.Esp.ShowHP and hum then
							local maxHp = math.max(1, hum.MaxHealth)
							local ratio = math.clamp(hum.Health / maxHp, 0, 1)
							esp.HpFill.Size = UDim2.fromScale(ratio, 1)
							local r = math.clamp(math.round(255 * (1 - ratio)), 0, 255)
							local g = math.clamp(math.round(225 * ratio), 0, 255)
							esp.HpFill.BackgroundColor3 = Color3.fromRGB(r, g, 70)
						end
					end
				elseif VisCtx.Esp.Items[plr] then
					VisCtx.Esp.Items[plr].Gui.Enabled = false
				end
			elseif VisCtx.Esp.Items[plr] then
				VisCtx.Esp.Items[plr].Gui.Enabled = false
			end
		end

		if VisCtx.Tracers.Enabled and cam then
			local origin = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer then
					local char = plr.Character
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
					local sameTeam = VisCtx.Esp.TeamCheck and LocalPlayer.Team and plr.Team == LocalPlayer.Team
					if char and hum and hum.Health > 0 and root and not sameTeam then
						local sp, onScreen = cam:WorldToViewportPoint(root.Position)
						if onScreen then
							local line = VisCtx.Tracers.Lines[plr]
							if not line or not line.Parent then
								line = Instance.new("Frame")
								line.Name = RandomName(6)
								line.AnchorPoint = Vector2.new(0.5, 0.5)
								line.BorderSizePixel = 0
								line.ZIndex = 35
								line.Parent = ScreenGui
								VisCtx.Tracers.Lines[plr] = line
							end
							local target = Vector2.new(sp.X, sp.Y)
							local diff = target - origin
							local mid = (origin + target) / 2
							line.Visible = true
							line.BackgroundColor3 = VisCtx.Esp.Color
							line.Size = UDim2.fromOffset(diff.Magnitude, 1)
							line.Position = UDim2.fromOffset(mid.X, mid.Y)
							line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
						elseif VisCtx.Tracers.Lines[plr] then
							VisCtx.Tracers.Lines[plr].Visible = false
						end
					elseif VisCtx.Tracers.Lines[plr] then
						VisCtx.Tracers.Lines[plr].Visible = false
					end
				end
			end
		end

		local cv = VisCtx.CharVis
		if cv.Halo and cv.HaloPart and cv.HaloPart.Parent then
			local head = myChar and myChar:FindFirstChild("Head")
			if head then
				cv.HaloPart.Color = RainbowState.Enabled and Color3.fromHSV(RainbowState.Hue, 0.85, 1) or cv.Color
				cv.HaloPart.CFrame = CFrame.new(head.Position + Vector3.new(0, 1.35, 0)) * CFrame.Angles(0, 0, math.rad(90))
			end
		end
		if cv.Trail and cv.TrailObj and cv.TrailObj.Parent and RainbowState.Enabled then
			cv.TrailObj.Color = ColorSequence.new(Color3.fromHSV(RainbowState.Hue, 0.85, 1))
		end
	end))

	local enemyCard = CreateCard(ChamsLeft, "Enemy", "Override enemy player material")
	AddToggle(enemyCard, "Enabled", false, function(val)
		VisCtx.Chams.Enabled = val
		RefreshAllChams()
	end)
	AddToggle(enemyCard, "Behind Walls", true, function(val)
		VisCtx.Chams.BehindWalls = val
		RefreshAllChams()
	end)
	AddDropdown(enemyCard, "Type", { "Solid", "Glow", "Flat" }, "Solid", function(opt)
		VisCtx.Chams.Type = opt
		RefreshAllChams()
	end)
	AddColorRow(enemyCard, "Color", { VisCtx.Chams.FillColor, VisCtx.Chams.OutlineColor }, function(color, idx)
		if idx == 1 then VisCtx.Chams.FillColor = color else VisCtx.Chams.OutlineColor = color end
		RefreshAllChams()
	end)

	local ragdollCard = CreateCard(ChamsLeft, "Ragdolls", "Override enemy ragdoll material")
	AddToggle(ragdollCard, "Behind Walls", true)
	AddDropdown(ragdollCard, "Type", { "Solid", "Glow", "Flat" }, "Solid")

	local charVisCard = CreateCard(ChamsLeft, "Local Visuals", "Halo ring & neon trail")
	AddToggle(charVisCard, "Neon Halo / Hat", false, function(val)
		VisCtx.CharVis.Halo = val
		ApplyCharVisuals()
	end)
	AddToggle(charVisCard, "Player Trail", false, function(val)
		VisCtx.CharVis.Trail = val
		ApplyCharVisuals()
	end)
	AddColorRow(charVisCard, "Visual Color", { VisCtx.CharVis.Color }, function(c)
		VisCtx.CharVis.Color = c
		if VisCtx.CharVis.HaloPart then VisCtx.CharVis.HaloPart.Color = c end
		if VisCtx.CharVis.TrailObj then VisCtx.CharVis.TrailObj.Color = ColorSequence.new(c) end
	end)

	local espCard = CreateCard(ChamsRight, "Player ESP", "Name, distance & HP bar")
	AddToggle(espCard, "Enabled", false, function(val)
		VisCtx.Esp.Enabled = val
		SetKeybindActive("ESP", val)
		if val then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character and not VisCtx.Esp.Items[plr] then
					task.spawn(CreateEspForChar, plr, plr.Character)
				end
			end
		end
	end)
	AddToggle(espCard, "Show Name", true, function(val) VisCtx.Esp.ShowName = val end)
	AddToggle(espCard, "Show Distance", true, function(val) VisCtx.Esp.ShowDistance = val end)
	AddToggle(espCard, "Show HP Bar", true, function(val) VisCtx.Esp.ShowHP = val end)
	AddToggle(espCard, "Team Check", false, function(val) VisCtx.Esp.TeamCheck = val end)
	AddColorRow(espCard, "ESP Color", { VisCtx.Esp.Color }, function(c) VisCtx.Esp.Color = c end)
	AddToggle(espCard, "Tracers", false, function(val)
		VisCtx.Tracers.Enabled = val
		SetKeybindActive("Tracers", val)
		if not val then
			for plr in pairs(VisCtx.Tracers.Lines) do RemoveTracer(plr) end
		end
	end)

	local weaponCard = CreateCard(ChamsRight, "Weapon", "Override local weapon material")
	AddToggle(weaponCard, "Enabled", true)
	AddDropdown(weaponCard, "Type", { "Glow", "Solid", "Wireframe" }, "Glow")
	AddColorRow(weaponCard, "Color", { Theme.Accent })
	AddSlider(weaponCard, "Exponent", 0, 300, 198, "%")
	AddToggle(weaponCard, "Fresnel Filling", true)
	AddColorRow(weaponCard, "Fill Color", { Color3.fromRGB(40, 200, 235) })
	AddToggle(weaponCard, "Original Texture", true)
end

-- ==========================================
-- 2D RADAR / MINIMAP (MAP TAB)
-- ==========================================
do
	local state = {
		Enabled = false,
		Scale = 1,
		Range = 180,
		EnemyColor = Theme.Accent,
		SelfColor = Theme.Blue,
		Shape = "Circle",
		Dots = {},
	}

	local frame = Instance.new("Frame")
	frame.Name = RandomName(10)
	frame.Size = UDim2.fromOffset(150, 150)
	frame.Position = UDim2.new(1, -170, 0, 14)
	frame.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	frame.BackgroundTransparency = 0.12
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.Visible = false
	frame.ZIndex = 46
	frame.Parent = ScreenGui
	AddCorner(frame, 10)
	AddStroke(frame, Theme.Border, 1)
	AddGradientLine(frame, UDim2.new(0.5, 0, 0, 0), 0.2, 16)

	local scaleObj = Instance.new("UIScale")
	scaleObj.Scale = 1
	scaleObj.Parent = frame

	local ch = Instance.new("Frame")
	ch.Size = UDim2.new(1, 0, 0, 1)
	ch.Position = UDim2.fromScale(0, 0.5)
	ch.BackgroundColor3 = Theme.Border
	ch.BackgroundTransparency = 0.4
	ch.BorderSizePixel = 0
	ch.ZIndex = 47
	ch.Parent = frame

	local cv = Instance.new("Frame")
	cv.Size = UDim2.new(0, 1, 1, 0)
	cv.Position = UDim2.fromScale(0.5, 0)
	cv.BackgroundColor3 = Theme.Border
	cv.BackgroundTransparency = 0.4
	cv.BorderSizePixel = 0
	cv.ZIndex = 47
	cv.Parent = frame

	local selfDot = Instance.new("Frame")
	selfDot.Size = UDim2.fromOffset(7, 7)
	selfDot.AnchorPoint = Vector2.new(0.5, 0.5)
	selfDot.Position = UDim2.fromScale(0.5, 0.5)
	selfDot.BackgroundColor3 = state.SelfColor
	selfDot.BorderSizePixel = 0
	selfDot.ZIndex = 49
	selfDot.Parent = frame
	AddCorner(selfDot, 99)

	local function StyleDot(dot)
		local corner = dot:FindFirstChildOfClass("UICorner")
		if state.Shape == "Circle" then
			if corner then corner.CornerRadius = UDim.new(0, 99) end
			dot.Rotation = 0
		elseif state.Shape == "Square" then
			if corner then corner.CornerRadius = UDim.new(0, 1) end
			dot.Rotation = 0
		else
			if corner then corner.CornerRadius = UDim.new(0, 1) end
			dot.Rotation = 45
		end
	end

	do
		local dragging, dragInput, dragStart, startPos
		frame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = frame.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then dragging = false end
				end)
			end
		end)
		frame.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		TrackConn(UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end))
	end

	TrackConn(Players.PlayerRemoving:Connect(function(plr)
		if state.Dots[plr] then
			pcall(function() state.Dots[plr]:Destroy() end)
			state.Dots[plr] = nil
		end
	end))

	TrackConn(RunService.RenderStepped:Connect(function()
		if not state.Enabled then return end
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local cam = workspace.CurrentCamera
		if not myRoot or not cam then return end

		local look = cam.CFrame.LookVector
		local yaw = math.atan2(-look.X, -look.Z)
		local cosY, sinY = math.cos(yaw), math.sin(yaw)

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local char = plr.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if root and hum and hum.Health > 0 then
					local dot = state.Dots[plr]
					if not dot or not dot.Parent then
						dot = Instance.new("Frame")
						dot.Size = UDim2.fromOffset(6, 6)
						dot.AnchorPoint = Vector2.new(0.5, 0.5)
						dot.BorderSizePixel = 0
						dot.ZIndex = 48
						AddCorner(dot, 99)
						dot.Parent = frame
						state.Dots[plr] = dot
					end
					local rel = root.Position - myRoot.Position
					local rx = (rel.X * cosY - rel.Z * sinY) / state.Range
					local rz = (rel.X * sinY + rel.Z * cosY) / state.Range
					local cx = math.clamp(0.5 + rx * 0.45, 0.06, 0.94)
					local cy = math.clamp(0.5 + rz * 0.45, 0.06, 0.94)
					dot.Visible = true
					dot.BackgroundColor3 = state.EnemyColor
					dot.Position = UDim2.fromScale(cx, cy)
					StyleDot(dot)
				elseif state.Dots[plr] then
					state.Dots[plr].Visible = false
				end
			end
		end
	end))

	local mapCard = CreateCard(MapLeft, "Radar & Map", "Live 2D player minimap")
	AddToggle(mapCard, "Show Minimap", false, function(val)
		state.Enabled = val
		frame.Visible = val
		SetKeybindActive("Radar", val)
	end)
	AddSlider(mapCard, "Radar Scale", 50, 150, 100, "%", function(val)
		state.Scale = val / 100
		scaleObj.Scale = state.Scale
	end)
	AddSlider(mapCard, "Radar Range", 60, 500, 180, "m", function(val)
		state.Range = val
	end)

	local mapStyle = CreateCard(MapRight, "Markers", nil)
	AddColorRow(mapStyle, "Marker Color", { state.EnemyColor, state.SelfColor }, function(color, idx)
		if idx == 1 then
			state.EnemyColor = color
		else
			state.SelfColor = color
			selfDot.BackgroundColor3 = color
		end
	end)
	AddDropdown(mapStyle, "Shape", { "Circle", "Square", "Diamond" }, "Circle", function(opt)
		state.Shape = opt
		for _, dot in pairs(state.Dots) do StyleDot(dot) end
	end)
end

-- ==========================================
-- CONFIG & SETTINGS
-- ==========================================
local MenuToggleKey = Enum.KeyCode.RightShift

do
	local function GetConfigPath()
		local clean = string.gsub(tostring(AppState.ConfigName or "default"), "[^%w_%-]", "")
		if clean == "" then clean = "default" end
		return "zenin_steclov_" .. clean .. ".json"
	end

	local cfgCard = CreateCard(ConfigLeft, "Multi-Config", "Create, load & delete profiles")
	AddTextBox(cfgCard, "Config name (e.g. Legit)", "default", function(txt)
		AppState.ConfigName = txt
	end)
	AddButton(cfgCard, "Save Config", function()
		AppState.ConfigFile = GetConfigPath()
		SaveConfigToPath(AppState.ConfigFile)
	end)
	AddButton(cfgCard, "Load Config", function()
		AppState.ConfigFile = GetConfigPath()
		LoadConfigFromPath(AppState.ConfigFile)
	end)
	AddButton(cfgCard, "Delete Config", function()
		if typeof(delfile) ~= "function" or typeof(isfile) ~= "function" then
			Notify("Config", T("NoFS"), 2.5)
			return
		end
		local path = GetConfigPath()
		if isfile(path) then
			pcall(delfile, path)
			Notify("Config", "Deleted: " .. tostring(AppState.ConfigName), 2.2)
		else
			Notify("Config", T("NoFile"), 2.2)
		end
	end)

	local cfgRight = CreateCard(ConfigRight, "Quick Presets", nil)
	AddDropdown(cfgRight, "Active Profile", { "default", "legit", "rage", "winter" }, "default", function(opt)
		AppState.ConfigName = opt
	end)
	AddToggle(cfgRight, "Include Colors", true)
	AddToggle(cfgRight, "Include Keybinds", true)

	local setCard = CreateCard(SettingsLeft, "Interface", "General menu settings")
	AddToggle(setCard, "Show Watermark", true, function(val)
		Watermark.Visible = val
	end)
	AddToggle(setCard, "Santa Hat", true, function(val)
		SantaHat.Visible = val
	end)
	AddToggle(setCard, "Floating Button (Z)", true, function(val)
		FloatBtn.Visible = val
	end)
	AddToggle(setCard, "Smooth Animations", true, function(val)
		SmoothAnimations = val
	end)

	local setBind = CreateCard(SettingsRight, "Controls", nil)
	AddDropdown(setBind, "Toggle Key", { "RightShift", "Insert", "F1" }, "RightShift", function(opt)
		if opt == "RightShift" then MenuToggleKey = Enum.KeyCode.RightShift
		elseif opt == "Insert" then MenuToggleKey = Enum.KeyCode.Insert
		elseif opt == "F1" then MenuToggleKey = Enum.KeyCode.F1 end
		Notify("Controls", "Toggle Key: " .. opt, 2)
	end)
	AddSlider(setBind, "Animation Speed", 50, 200, 100, "%", function(val)
		AnimSpeedScale = val / 100
	end)
	AddButton(setBind, "Unload UI (Panic)", function()
		UnloadUI()
	end)
end

-- ==========================================
-- AIMBOT (CAMERA + SILENT) + SPINBOT + KILL EFFECTS
-- ==========================================
do
	local aimState = {
		Enabled = false,
		Mode = "Silent", -- "Silent" or "Camera"
		HoldRMB = false,
		TeamCheck = false,
		WallCheck = false,
		FOV = 80,
		Smoothness = 0.35,
		HitChance = 100,
		HitHead = true,
		HitBody = false,
		HitLegs = false,
		SelectLogic = "Priority", -- "Priority", "Closest", "Random"
		CurrentTargetPart = nil,
		SilentHooked = false,
	}

	local spinState = {
		Enabled = false,
		Speed = 35,
		Mode = "Horizontal", -- "Horizontal", "Jitter", "Beyblade"
		Angle = 0,
		SavedAutoRotate = nil,
	}

	local killState = {
		Enabled = false,
		Style = "Lightning",
		Color = Theme.Accent,
		Sound = "Bell",
		TeamCheck = false,
		NotifyKill = true,
		FxList = {},
	}

	local soundIds = {
		Bell = "rbxassetid://9114488953",
		Hitmarker = "rbxassetid://160432334",
		Laser = "rbxassetid://138087017",
	}

	local function RestoreAutoRotate()
		if spinState.SavedAutoRotate ~= nil then
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.AutoRotate = spinState.SavedAutoRotate
			end
			spinState.SavedAutoRotate = nil
		end
	end

	RegisterCleanup(RestoreAutoRotate)

	local function GetCandidateParts(char)
		local list = {}
		if aimState.HitHead then
			local p = char:FindFirstChild("Head")
			if p and p:IsA("BasePart") then table.insert(list, p) end
		end
		if aimState.HitBody then
			local candidates = { "UpperTorso", "Torso", "HumanoidRootPart", "LowerTorso" }
			for _, name in ipairs(candidates) do
				local p = char:FindFirstChild(name)
				if p and p:IsA("BasePart") then
					table.insert(list, p)
					break
				end
			end
		end
		if aimState.HitLegs then
			local legCandidates = { "LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" }
			local foundLegs = {}
			for _, name in ipairs(legCandidates) do
				local p = char:FindFirstChild(name)
				if p and p:IsA("BasePart") then
					table.insert(foundLegs, p)
				end
			end
			if #foundLegs > 0 then
				if aimState.SelectLogic == "Closest" then
					for _, lp in ipairs(foundLegs) do table.insert(list, lp) end
				else
					table.insert(list, foundLegs[math.random(1, #foundLegs)])
				end
			end
		end
		if #list == 0 then
			local fallback = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart", true)
			if fallback then table.insert(list, fallback) end
		end
		return list
	end

	local function IsPartVisible(part, char, cam)
		if not aimState.WallCheck then return true end
		local origin = cam.CFrame.Position
		local direction = part.Position - origin
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { char }
		if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
		rayParams.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(origin, direction, rayParams)
		return hit == nil or hit.Instance:IsDescendantOf(char)
	end

	local function FindBestAimPart(cam)
		local center = cam.ViewportSize / 2
		local bestPart = nil
		local bestDist = aimState.FOV

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local sameTeam = aimState.TeamCheck and LocalPlayer.Team and plr.Team == LocalPlayer.Team
				local char = plr.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not sameTeam and char and (not hum or hum.Health > 0) then
					local parts = GetCandidateParts(char)
					if aimState.SelectLogic == "Random" and #parts > 1 then
						local chosen = parts[math.random(1, #parts)]
						local sp, onScreen = cam:WorldToViewportPoint(chosen.Position)
						if onScreen and sp.Z > 0 and IsPartVisible(chosen, char, cam) then
							local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
							if dist <= bestDist then
								bestDist = dist
								bestPart = chosen
							end
						end
					elseif aimState.SelectLogic == "Priority" then
						for _, part in ipairs(parts) do
							local sp, onScreen = cam:WorldToViewportPoint(part.Position)
							if onScreen and sp.Z > 0 and IsPartVisible(part, char, cam) then
								local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
								if dist <= bestDist then
									bestDist = dist
									bestPart = part
									break
								end
							end
						end
					else -- Closest
						for _, part in ipairs(parts) do
							local sp, onScreen = cam:WorldToViewportPoint(part.Position)
							if onScreen and sp.Z > 0 and IsPartVisible(part, char, cam) then
								local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
								if dist < bestDist then
									bestDist = dist
									bestPart = part
								end
							end
						end
					end
				end
			end
		end
		return bestPart
	end

	-- Silent Aim Hook (Metamethod __namecall & __index для Raycast / FindPartOnRay / Mouse.Hit / Mouse.Target)
	local function InstallSilentHook()
		if aimState.SilentHooked then return end
		if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then
			return
		end
		aimState.SilentHooked = true

		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if not checkcaller() and aimState.Enabled and aimState.Mode == "Silent" then
				local targetPart = aimState.CurrentTargetPart
				if targetPart and targetPart.Parent and math.random(1, 100) <= aimState.HitChance then
					local args = { ... }
					if self == workspace and method == "Raycast" and typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
						local origin = args[1]
						local dir = (targetPart.Position - origin)
						if dir.Magnitude > 0.001 then
							args[2] = dir.Unit * math.max(args[2].Magnitude, dir.Magnitude + 5)
							return oldNamecall(self, unpack(args))
						end
					elseif self == workspace and (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist") and typeof(args[1]) == "Ray" then
						local origin = args[1].Origin
						local dir = (targetPart.Position - origin)
						if dir.Magnitude > 0.001 then
							args[1] = Ray.new(origin, dir.Unit * math.max(args[1].Direction.Magnitude, dir.Magnitude + 5))
							return oldNamecall(self, unpack(args))
						end
					end
				end
			end
			return oldNamecall(self, ...)
		end)

		local oldIndex
		oldIndex = hookmetamethod(game, "__index", function(self, key)
			if not checkcaller() and aimState.Enabled and aimState.Mode == "Silent" then
				local targetPart = aimState.CurrentTargetPart
				if targetPart and targetPart.Parent and typeof(self) == "Instance" and self:IsA("Mouse") then
					if math.random(1, 100) <= aimState.HitChance then
						if key == "Hit" then
							return CFrame.new(targetPart.Position)
						elseif key == "Target" then
							return targetPart
						elseif key == "UnitRay" then
							local cam = workspace.CurrentCamera
							local origin = cam and cam.CFrame.Position or targetPart.Position
							local dir = (targetPart.Position - origin)
							return Ray.new(origin, dir.Magnitude > 0.001 and dir.Unit or Vector3.new(0, 0, -1))
						end
					end
				end
			end
			return oldIndex(self, key)
		end)
	end

	pcall(InstallSilentHook)

	local function MakeFxPart(size, cframe, color, mat, shape)
		local p = Instance.new("Part")
		p.Name = RandomName(6)
		p.Size = size
		p.CFrame = cframe
		p.Color = color
		p.Material = mat or Enum.Material.Neon
		if shape then p.Shape = shape end
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Parent = workspace
		table.insert(killState.FxList, p)
		return p
	end

	local function SpawnDeathEffect(pos, victimName)
		local col = RainbowState.Enabled and Color3.fromHSV(RainbowState.Hue, 0.9, 1) or killState.Color
		if killState.Sound ~= "None" and soundIds[killState.Sound] then
			local s = Instance.new("Sound")
			s.SoundId = soundIds[killState.Sound]
			s.Volume = 0.7
			s.Parent = SoundService
			pcall(function() s:Play() end)
			task.delay(2.5, function()
				if s and s.Parent then pcall(function() s:Destroy() end) end
			end)
		end
		if killState.NotifyKill and victimName then
			Notify("Eliminated", victimName .. " • " .. killState.Style, 2)
		end

		if killState.Style == "Lightning" then
			local cur = pos + Vector3.new(0, 38, 0)
			local bolts = {}
			for i = 1, 7 do
				local nextPos = (i == 7) and pos or (pos + Vector3.new(math.random(-3, 3), 38 * (1 - i / 7), math.random(-3, 3)))
				local diff = nextPos - cur
				table.insert(bolts, MakeFxPart(Vector3.new(0.45, 0.45, diff.Magnitude), CFrame.lookAt((cur + nextPos) / 2, nextPos), col))
				cur = nextPos
			end
			local ring = MakeFxPart(Vector3.new(0.2, 2, 2), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), col, Enum.Material.Neon, Enum.PartType.Cylinder)
			local light = Instance.new("PointLight", ring)
			light.Color = col
			light.Brightness = 4
			light.Range = 20
			TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = Vector3.new(0.1, 14, 14),
				Transparency = 1,
			}):Play()
			for _, b in ipairs(bolts) do
				TweenService:Create(b, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
			end
			task.delay(0.5, function()
				for _, b in ipairs(bolts) do pcall(function() b:Destroy() end) end
				pcall(function() ring:Destroy() end)
			end)
		elseif killState.Style == "Explosion" then
			local sphere = MakeFxPart(Vector3.new(1, 1, 1), CFrame.new(pos), col, Enum.Material.Neon, Enum.PartType.Ball)
			sphere.Transparency = 0.2
			local em = Instance.new("ParticleEmitter", sphere)
			em.Color = ColorSequence.new(col)
			em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
			em.Speed = NumberRange.new(10, 22)
			em.Lifetime = NumberRange.new(0.35, 0.7)
			em.SpreadAngle = Vector2.new(180, 180)
			em.LightEmission = 1
			em.Rate = 0
			em:Emit(35)
			TweenService:Create(sphere, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = Vector3.new(14, 14, 14),
				Transparency = 1,
			}):Play()
			task.delay(0.85, function() pcall(function() sphere:Destroy() end) end)
		elseif killState.Style == "Soul" then
			local orb = MakeFxPart(Vector3.new(1.6, 1.6, 1.6), CFrame.new(pos), col, Enum.Material.Neon, Enum.PartType.Ball)
			orb.Transparency = 0.15
			local sp = Instance.new("Sparkles", orb)
			sp.SparkleColor = col
			TweenService:Create(orb, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				CFrame = CFrame.new(pos + Vector3.new(0, 16, 0)),
				Size = Vector3.new(0.3, 0.3, 0.3),
				Transparency = 1,
			}):Play()
			task.delay(1.3, function() pcall(function() orb:Destroy() end) end)
		elseif killState.Style == "Confetti" then
			local anchor = MakeFxPart(Vector3.new(0.5, 0.5, 0.5), CFrame.new(pos), col, Enum.Material.SmoothPlastic)
			anchor.Transparency = 1
			local em = Instance.new("ParticleEmitter", anchor)
			em.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 75, 90)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 220, 75)),
				ColorSequenceKeypoint.new(0.66, Color3.fromRGB(75, 225, 130)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 150, 255)),
			})
			em.Size = NumberSequence.new(0.35)
			em.Speed = NumberRange.new(12, 24)
			em.Lifetime = NumberRange.new(0.8, 1.4)
			em.SpreadAngle = Vector2.new(180, 180)
			em.Acceleration = Vector3.new(0, -18, 0)
			em.Rate = 0
			em:Emit(50)
			task.delay(1.6, function() pcall(function() anchor:Destroy() end) end)
		elseif killState.Style == "Shatter" then
			local shards = {}
			for _ = 1, 14 do
				local sz = math.random(4, 10) / 10
				local shard = MakeFxPart(Vector3.new(sz, sz, sz), CFrame.new(pos), col)
				table.insert(shards, shard)
				local offset = Vector3.new(math.random(-8, 8), math.random(2, 10), math.random(-8, 8))
				local rot = CFrame.Angles(math.rad(math.random(0, 360)), math.rad(math.random(0, 360)), math.rad(math.random(0, 360)))
				TweenService:Create(shard, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					CFrame = CFrame.new(pos + offset) * rot,
					Transparency = 1,
				}):Play()
			end
			task.delay(0.85, function()
				for _, sh in ipairs(shards) do pcall(function() sh:Destroy() end) end
			end)
		end
	end

	local function HookDeath(plr, char)
		if plr == LocalPlayer or not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
		if not hum then return end
		TrackConn(hum.Died:Connect(function()
			if not killState.Enabled then return end
			if killState.TeamCheck and LocalPlayer.Team and plr.Team == LocalPlayer.Team then return end
			local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
			local pos = root and root.Position or (char.PrimaryPart and char.PrimaryPart.Position)
			if pos then SpawnDeathEffect(pos, plr.DisplayName) end
		end))
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			if plr.Character then task.spawn(HookDeath, plr, plr.Character) end
			TrackConn(plr.CharacterAdded:Connect(function(char) HookDeath(plr, char) end))
		end
	end
	TrackConn(Players.PlayerAdded:Connect(function(plr)
		TrackConn(plr.CharacterAdded:Connect(function(char) HookDeath(plr, char) end))
	end))

	RegisterCleanup(function()
		aimState.Enabled = false
		aimState.CurrentTargetPart = nil
		for _, obj in ipairs(killState.FxList) do
			if obj and obj.Parent then pcall(function() obj:Destroy() end) end
		end
		table.clear(killState.FxList)
	end)

	TrackConn(RunService.RenderStepped:Connect(function(dt)
		-- Spinbot
		if spinState.Enabled then
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if root and hum and hum.Health > 0 then
				if spinState.SavedAutoRotate == nil then
					spinState.SavedAutoRotate = hum.AutoRotate
				end
				hum.AutoRotate = false
				local pos = root.Position
				if spinState.Mode == "Horizontal" then
					spinState.Angle = (spinState.Angle + spinState.Speed * 12 * dt) % 360
					root.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(spinState.Angle), 0)
				elseif spinState.Mode == "Jitter" then
					spinState.Angle = (spinState.Angle + spinState.Speed * 25 * dt) % 360
					local jitterYaw = math.rad(spinState.Angle + math.random(-75, 75))
					local jitterTilt = math.rad(math.random(-18, 18))
					root.CFrame = CFrame.new(pos) * CFrame.Angles(jitterTilt, jitterYaw, 0)
				elseif spinState.Mode == "Beyblade" then
					spinState.Angle = (spinState.Angle + spinState.Speed * 18 * dt) % 360
					local wobble = math.rad(math.sin(spinState.Angle * 0.1) * 14)
					root.CFrame = CFrame.new(pos) * CFrame.Angles(wobble, math.rad(spinState.Angle), wobble * 0.5)
				end
			end
		elseif spinState.SavedAutoRotate ~= nil then
			RestoreAutoRotate()
		end

		-- Aimbot (Silent + Camera)
		aimState.CurrentTargetPart = nil
		if aimState.Enabled then
			local rmbOk = (not aimState.HoldRMB) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
			if rmbOk then
				local cam = workspace.CurrentCamera
				if cam then
					local bestPart = FindBestAimPart(cam)
					aimState.CurrentTargetPart = bestPart
					if bestPart and (aimState.Mode == "Camera" or not aimState.SilentHooked) then
						local targetCF = CFrame.new(cam.CFrame.Position, bestPart.Position)
						local alpha = (aimState.Mode == "Silent") and 1 or math.clamp(aimState.Smoothness, 0.05, 1)
						cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
					end
				end
			end
		end
	end))

	local aimMain = CreateCard(AimbotLeft, "General", "Silent & Camera aimbot")
	AddToggle(aimMain, "Enabled", false, function(val)
		aimState.Enabled = val
		if val and aimState.Mode == "Silent" then
			pcall(InstallSilentHook)
		end
		SetKeybindActive("Aimbot", val, aimState.Mode)
	end)
	AddDropdown(aimMain, "Aim Mode", { "Silent", "Camera" }, "Silent", function(opt)
		aimState.Mode = opt
		if opt == "Silent" then pcall(InstallSilentHook) end
		if aimState.Enabled then SetKeybindActive("Aimbot", true, opt) end
	end)
	AddToggle(aimMain, "Hold Right Click (PC)", false, function(val)
		aimState.HoldRMB = val
	end)
	AddToggle(aimMain, "Team Check", false, function(val) aimState.TeamCheck = val end)
	AddToggle(aimMain, "Wall Check", false, function(val) aimState.WallCheck = val end)
	AddSlider(aimMain, "FOV Radius", 10, 400, 80, "px", function(val)
		aimState.FOV = val
		local d = math.round(val * 2)
		FovCircle.Size = UDim2.fromOffset(d, d)
	end)
	AddSlider(aimMain, "Camera Smooth", 5, 100, 35, "%", function(val)
		aimState.Smoothness = val / 100
	end)
	AddSlider(aimMain, "Silent Hit Chance", 1, 100, 100, "%", function(val)
		aimState.HitChance = val
	end)

	local hitCard = CreateCard(AimbotLeft, "Silent Hitboxes", "Select target body parts")
	AddToggle(hitCard, "Head (Голова)", true, function(val) aimState.HitHead = val end)
	AddToggle(hitCard, "Body (Тело)", false, function(val) aimState.HitBody = val end)
	AddToggle(hitCard, "Legs (Ноги)", false, function(val) aimState.HitLegs = val end)
	AddDropdown(hitCard, "Hitbox Selection", { "Priority", "Closest", "Random" }, "Priority", function(opt)
		aimState.SelectLogic = opt
	end)

	local spinCard = CreateCard(AimbotLeft, "Spinbot", "Character rotation & modes")
	AddToggle(spinCard, "Enabled", false, function(val)
		spinState.Enabled = val
		SetKeybindActive("Spinbot", val, spinState.Mode)
		if not val then RestoreAutoRotate() end
	end)
	AddDropdown(spinCard, "Spin Mode", { "Horizontal", "Jitter", "Beyblade" }, "Horizontal", function(opt)
		spinState.Mode = opt
		if spinState.Enabled then SetKeybindActive("Spinbot", true, opt) end
	end)
	AddSlider(spinCard, "Spin Speed", 1, 100, 35, "", function(val)
		spinState.Speed = val
	end)

	local aimVis = CreateCard(AimbotRight, "FOV Circle", nil)
	AddToggle(aimVis, "Show Circle", false, function(val) FovCircle.Visible = val end)
	AddColorRow(aimVis, "Circle Color", { Theme.Accent }, function(color) FovStroke.Color = color end)
	AddSlider(aimVis, "Thickness", 1, 5, 1.5, "px", function(val) FovStroke.Thickness = val end)

	local killCard = CreateCard(AimbotRight, "Kill Effects", "Enemy death visual & sound")
	AddToggle(killCard, "Enabled", false, function(val)
		killState.Enabled = val
		SetKeybindActive("Kill FX", val, killState.Style)
	end)
	AddDropdown(killCard, "Effect Style", { "Lightning", "Explosion", "Soul", "Confetti", "Shatter" }, "Lightning", function(opt)
		killState.Style = opt
		if killState.Enabled then SetKeybindActive("Kill FX", true, opt) end
	end)
	AddColorRow(killCard, "Effect Color", { killState.Color }, function(c) killState.Color = c end)
	AddDropdown(killCard, "Kill Sound", { "Bell", "Hitmarker", "Laser", "None" }, "Bell", function(opt) killState.Sound = opt end)
	AddToggle(killCard, "Kill Notification", true, function(val) killState.NotifyKill = val end)
	AddToggle(killCard, "Team Check", false, function(val) killState.TeamCheck = val end)
	AddButton(killCard, "Test Effect (On Me)", function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			SpawnDeathEffect(root.Position + root.CFrame.LookVector * 6, "Test Dummy")
		end
	end)
end

-- ==========================================
-- MOVEMENT, LIVE FPS, TARGET & SERVER (MISC)
-- ==========================================
do
	local move = {
		SpeedEnabled = false,
		WalkSpeed = 32,
		JumpEnabled = false,
		JumpPower = 75,
		InfJump = false,
		Noclip = false,
		Fly = false,
		FlySpeed = 60,
		Invis = false,
		SavedTrans = {},
		FlyBV = nil,
		FlyBG = nil,
	}

	local util = {
		TargetName = nil,
		Spectating = false,
		AntiAfk = false,
	}

	local function StopFly()
		if move.FlyBV then pcall(function() move.FlyBV:Destroy() end); move.FlyBV = nil end
		if move.FlyBG then pcall(function() move.FlyBG:Destroy() end); move.FlyBG = nil end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand = false end
	end

	local function SetInvis(enabled)
		move.Invis = enabled
		SetKeybindActive("Invis", enabled)
		local char = LocalPlayer.Character
		if not char then return end
		if enabled then
			table.clear(move.SavedTrans)
			for _, obj in ipairs(char:GetDescendants()) do
				if obj:IsA("BasePart") then
					move.SavedTrans[obj] = obj.Transparency
					obj.Transparency = (obj.Name == "HumanoidRootPart") and 1 or 0.85
				elseif obj:IsA("Decal") or obj:IsA("Texture") then
					move.SavedTrans[obj] = obj.Transparency
					obj.Transparency = 1
				end
			end
		else
			for obj, orig in pairs(move.SavedTrans) do
				if obj and obj.Parent then pcall(function() obj.Transparency = orig end) end
			end
			table.clear(move.SavedTrans)
		end
	end

	local function FindTargetPlayer()
		if not util.TargetName or util.TargetName == "" then return nil end
		local lower = string.lower(util.TargetName)
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				if string.find(string.lower(plr.Name), lower, 1, true) or string.find(string.lower(plr.DisplayName), lower, 1, true) then
					return plr
				end
			end
		end
		return nil
	end

	RegisterCleanup(function()
		StopFly()
		if move.Invis then SetInvis(false) end
		if util.Spectating and workspace.CurrentCamera and LocalPlayer.Character then
			local h = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if h then workspace.CurrentCamera.CameraSubject = h end
		end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = 16
			hum.JumpPower = 50
		end
	end)

	TrackConn(LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.3)
		if move.Invis then SetInvis(true) end
	end))

	TrackConn(UserInputService.JumpRequest:Connect(function()
		if move.InfJump then
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end
	end))

	TrackConn(RunService.Stepped:Connect(function()
		local char = LocalPlayer.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			if move.SpeedEnabled then hum.WalkSpeed = move.WalkSpeed end
			if move.JumpEnabled then
				hum.UseJumpPower = true
				hum.JumpPower = move.JumpPower
			end
		end
		if move.Noclip then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide = false end
			end
		end
	end))

	TrackConn(RunService.RenderStepped:Connect(function()
		if not move.Fly then return end
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local cam = workspace.CurrentCamera
		if not root or not hum or not cam then return end

		if not move.FlyBV or move.FlyBV.Parent ~= root then
			StopFly()
			hum.PlatformStand = true
			local bv = Instance.new("BodyVelocity")
			bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
			bv.Velocity = Vector3.zero
			bv.Parent = root
			local bg = Instance.new("BodyGyro")
			bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
			bg.P = 9e4
			bg.Parent = root
			move.FlyBV, move.FlyBG = bv, bg
		end

		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or MobileFlyUp then dir += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or MobileFlyDown then dir -= Vector3.new(0, 1, 0) end
		if dir.Magnitude == 0 and hum.MoveDirection.Magnitude > 0 then
			local md = hum.MoveDirection
			local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
			local forward = (flatLook.Magnitude > 0.01) and flatLook.Unit or Vector3.new(0, 0, -1)
			local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z).Unit
			dir = cam.CFrame.LookVector * md:Dot(forward) + cam.CFrame.RightVector * md:Dot(right)
		end

		move.FlyBV.Velocity = (dir.Magnitude > 0) and (dir.Unit * move.FlySpeed) or Vector3.zero
		move.FlyBG.CFrame = cam.CFrame
	end))

	do
		local frames = 0
		local lastTick = os.clock()
		TrackConn(RunService.RenderStepped:Connect(function()
			frames += 1
			local now = os.clock()
			if now - lastTick >= 0.5 then
				local fps = math.round(frames / (now - lastTick))
				local ping = 0
				pcall(function()
					ping = math.round(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
				end)
				WmFpsLabel.Text = tostring(fps) .. " FPS | " .. tostring(ping) .. " ms"
				frames = 0
				lastTick = now
			end
		end))
	end

	TrackConn(LocalPlayer.Idled:Connect(function()
		if util.AntiAfk then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))

	local miscMove = CreateCard(MiscLeft, "Movement", "Speed, Jump, Noclip & Fly")
	AddToggle(miscMove, "WalkSpeed", false, function(val)
		move.SpeedEnabled = val
		SetKeybindActive("Speed", val)
		if not val and LocalPlayer.Character then
			local h = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if h then h.WalkSpeed = 16 end
		end
	end)
	AddSlider(miscMove, "Speed Value", 16, 120, 32, "", function(val) move.WalkSpeed = val end)
	AddToggle(miscMove, "JumpPower", false, function(val)
		move.JumpEnabled = val
		if not val and LocalPlayer.Character then
			local h = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if h then h.JumpPower = 50 end
		end
	end)
	AddSlider(miscMove, "Jump Value", 50, 200, 75, "", function(val) move.JumpPower = val end)
	AddToggle(miscMove, "Infinite Jump", false, function(val)
		move.InfJump = val
		SetKeybindActive("Inf Jump", val)
	end)
	AddToggle(miscMove, "Noclip", false, function(val)
		move.Noclip = val
		SetKeybindActive("Noclip", val)
	end)
	AddToggle(miscMove, "Fly (PC + Mobile)", false, function(val)
		move.Fly = val
		SetKeybindActive("Fly", val)
		FlyControlsFrame.Visible = val and UserInputService.TouchEnabled
		if not val then
			MobileFlyUp = false
			MobileFlyDown = false
			StopFly()
		end
	end)
	AddSlider(miscMove, "Fly Speed", 20, 150, 60, "", function(val) move.FlySpeed = val end)
	AddToggle(miscMove, "Invisibility (Ghost)", false, function(val) SetInvis(val) end)

	local miscHud = CreateCard(MiscRight, "HUD & Feedback", nil)
	AddToggle(miscHud, "FPS & Ping in Watermark", true, function(val) WmFpsSeg.Visible = val end)
	AddToggle(miscHud, "Keybind List", false, function(val) KeybindFrame.Visible = val end)
	AddToggle(miscHud, "Click Sounds", false, function(val) ClickSoundEnabled = val end)
	AddSlider(miscHud, "Volume", 0, 100, 50, "%", function(val) ClickSoundVolume = val / 100 end)

	local targetCard = CreateCard(MiscRight, "Target List", "Teleport & spectate players")
	AddTextBox(targetCard, "Player name (or partial)", "", function(txt) util.TargetName = txt end)
	AddButton(targetCard, "Teleport to Player", function()
		local target = FindTargetPlayer()
		if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
			LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
			Notify("Teleport", "Teleported to " .. target.Name, 2)
		else
			Notify("Teleport", "Player not found", 2)
		end
	end)
	AddToggle(targetCard, "Spectate Player", false, function(val)
		util.Spectating = val
		local cam = workspace.CurrentCamera
		if not cam then return end
		if val then
			local target = FindTargetPlayer()
			if target and target.Character and target.Character:FindFirstChildOfClass("Humanoid") then
				cam.CameraSubject = target.Character:FindFirstChildOfClass("Humanoid")
				Notify("Spectate", "Watching " .. target.Name, 2)
			else
				Notify("Spectate", "Player not found", 2)
			end
		elseif LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
			cam.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		end
	end)

	local srvCard = CreateCard(MiscRight, "Server & Utility", nil)
	AddToggle(srvCard, "Anti-AFK", false, function(val)
		util.AntiAfk = val
		SetKeybindActive("Anti-AFK", val)
	end)
	AddButton(srvCard, "Rejoin Server", function()
		Notify("Server", "Rejoining...", 2)
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
	end)
	AddButton(srvCard, "Server Hop", function()
		Notify("Server", "Hopping server...", 2)
		pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
	end)
end

-- ==========================================
-- SKINS (HELD TOOL SKINCHANGER)
-- ==========================================
do
	local skin = {
		Enabled = false,
		Material = "Neon",
		Color = Theme.Accent,
		OutlineColor = Color3.fromRGB(255, 255, 255),
		Rainbow = true,
		RgbSpeed = 0.35,
		Transparency = 0,
		RemoveTextures = true,
		PulseGlow = false,
		Outline = false,
		Aura = "None",
		Hue = 0,
		PulsePhase = 0,
		SavedTools = {},
		Effects = {},
	}

	local matMap = {
		Neon = Enum.Material.Neon,
		ForceField = Enum.Material.ForceField,
		Glass = Enum.Material.Glass,
		Foil = Enum.Material.Foil,
		SmoothPlastic = Enum.Material.SmoothPlastic,
	}

	local function ClearEffects()
		for _, fx in ipairs(skin.Effects) do
			if fx and fx.Parent then pcall(function() fx:Destroy() end) end
		end
		table.clear(skin.Effects)
	end

	local function RestoreTool(tool)
		if not tool then return end
		ClearEffects()
		local saved = skin.SavedTools[tool]
		if not saved then return end
		for obj, props in pairs(saved) do
			if obj and obj.Parent then
				pcall(function()
					if props.Type == "Part" then
						obj.Material = props.Material
						obj.Color = props.Color
						obj.Transparency = props.Transparency
						if obj:IsA("MeshPart") and props.TextureID ~= nil then
							obj.TextureID = props.TextureID
						end
					elseif props.Type == "SpecialMesh" then
						obj.TextureId = props.TextureId
					elseif props.Type == "Decal" then
						obj.Transparency = props.Transparency
					end
				end)
			end
		end
		skin.SavedTools[tool] = nil
	end

	local function RestoreAll()
		ClearEffects()
		for tool in pairs(skin.SavedTools) do RestoreTool(tool) end
		table.clear(skin.SavedTools)
	end

	local function GetEquippedTool()
		local char = LocalPlayer.Character
		if not char then return nil end
		for _, child in ipairs(char:GetChildren()) do
			if child:IsA("Tool") then return child end
		end
		return nil
	end

	local function ApplySkin(tool)
		if not tool or not tool.Parent then return end
		if not skin.Enabled then RestoreTool(tool); return end

		if not skin.SavedTools[tool] then
			local saved = {}
			for _, obj in ipairs(tool:GetDescendants()) do
				if obj:IsA("BasePart") then
					saved[obj] = {
						Type = "Part",
						Material = obj.Material,
						Color = obj.Color,
						Transparency = obj.Transparency,
						TextureID = obj:IsA("MeshPart") and obj.TextureID or nil,
					}
				elseif obj:IsA("SpecialMesh") then
					saved[obj] = { Type = "SpecialMesh", TextureId = obj.TextureId }
				elseif obj:IsA("Decal") or obj:IsA("Texture") then
					saved[obj] = { Type = "Decal", Transparency = obj.Transparency }
				end
			end
			skin.SavedTools[tool] = saved
		end

		local activeColor = skin.Rainbow and Color3.fromHSV(skin.Hue, 0.9, 1) or skin.Color
		local targetMat = matMap[skin.Material] or Enum.Material.Neon
		local baseTrans = math.clamp(skin.Transparency / 100, 0, 0.95)
		local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)

		for obj, props in pairs(skin.SavedTools[tool]) do
			if obj and obj.Parent then
				pcall(function()
					if props.Type == "Part" then
						if props.Transparency < 0.98 then
							obj.Material = targetMat
							obj.Color = activeColor
							obj.Transparency = baseTrans
						end
						if obj:IsA("MeshPart") then
							obj.TextureID = skin.RemoveTextures and "" or (props.TextureID or "")
						end
					elseif props.Type == "SpecialMesh" then
						obj.TextureId = skin.RemoveTextures and "" or (props.TextureId or "")
					elseif props.Type == "Decal" then
						obj.Transparency = skin.RemoveTextures and 1 or props.Transparency
					end
				end)
			end
		end

		ClearEffects()

		if skin.Outline then
			local hl = Instance.new("Highlight")
			hl.Name = RandomName(8)
			hl.Adornee = tool
			hl.FillTransparency = 1
			hl.OutlineTransparency = 0
			hl.OutlineColor = skin.Rainbow and activeColor or skin.OutlineColor
			hl.DepthMode = Enum.HighlightDepthMode.Occluded
			hl.Parent = ScreenGui
			table.insert(skin.Effects, hl)
		end

		if handle and skin.Aura ~= "None" then
			if skin.Aura == "Sparkles" then
				local sp = Instance.new("Sparkles")
				sp.Name = RandomName(8)
				sp.SparkleColor = activeColor
				sp.Parent = handle
				table.insert(skin.Effects, sp)
			elseif skin.Aura == "Stars" then
				local em = Instance.new("ParticleEmitter")
				em.Name = RandomName(8)
				em.Color = ColorSequence.new(activeColor)
				em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0) })
				em.Rate = 22
				em.Lifetime = NumberRange.new(0.4, 0.9)
				em.Speed = NumberRange.new(1, 3)
				em.SpreadAngle = Vector2.new(180, 180)
				em.LightEmission = 1
				em.Parent = handle
				table.insert(skin.Effects, em)
			elseif skin.Aura == "Smoke" then
				local sm = Instance.new("Smoke")
				sm.Name = RandomName(8)
				sm.Color = activeColor
				sm.Size = 0.4
				sm.Opacity = 0.35
				sm.RiseVelocity = 1.5
				sm.Parent = handle
				table.insert(skin.Effects, sm)
			end
		end
	end

	local function RefreshSkin()
		local tool = GetEquippedTool()
		if tool then ApplySkin(tool) else ClearEffects() end
	end

	local function HookTools(char)
		if not char then return end
		TrackConn(char.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and skin.Enabled then
				task.wait(0.05)
				ApplySkin(child)
			end
		end))
		TrackConn(char.ChildRemoved:Connect(function(child)
			if child:IsA("Tool") then ClearEffects() end
		end))
	end

	if LocalPlayer.Character then HookTools(LocalPlayer.Character) end
	TrackConn(LocalPlayer.CharacterAdded:Connect(function(char)
		RestoreAll()
		HookTools(char)
	end))

	TrackConn(RunService.RenderStepped:Connect(function(dt)
		if not skin.Enabled then return end
		if not skin.Rainbow and not skin.PulseGlow then return end
		local tool = GetEquippedTool()
		if not tool or not skin.SavedTools[tool] then return end

		if skin.Rainbow then skin.Hue = (skin.Hue + dt * skin.RgbSpeed) % 1 end
		if skin.PulseGlow then skin.PulsePhase = (skin.PulsePhase + dt * 3.2) % (math.pi * 2) end

		local c = skin.Rainbow and Color3.fromHSV(skin.Hue, 0.9, 1) or skin.Color
		local baseTrans = math.clamp(skin.Transparency / 100, 0, 0.95)
		local pulseTrans = skin.PulseGlow and math.clamp(baseTrans + (0.5 + 0.5 * math.sin(skin.PulsePhase)) * 0.45, 0, 0.95) or baseTrans

		for obj, props in pairs(skin.SavedTools[tool]) do
			if obj and obj.Parent and props.Type == "Part" and props.Transparency < 0.98 then
				if skin.Rainbow then obj.Color = c end
				if skin.PulseGlow then obj.Transparency = pulseTrans end
			end
		end

		if skin.Rainbow then
			for _, fx in ipairs(skin.Effects) do
				if fx and fx.Parent then
					if fx:IsA("Highlight") then fx.OutlineColor = c
					elseif fx:IsA("Sparkles") then fx.SparkleColor = c
					elseif fx:IsA("ParticleEmitter") then fx.Color = ColorSequence.new(c)
					elseif fx:IsA("Smoke") then fx.Color = c end
				end
			end
		end
	end))

	RegisterCleanup(RestoreAll)

	local skinMain = CreateCard(SkinsLeft, "Hand Skinchanger", "Neon, RGB & glass for held item")
	AddToggle(skinMain, "Enabled", false, function(val)
		skin.Enabled = val
		SetKeybindActive("Skins", val)
		if val then RefreshSkin() else RestoreAll() end
	end)
	AddDropdown(skinMain, "Material", { "Neon", "ForceField", "Glass", "Foil", "SmoothPlastic" }, "Neon", function(opt)
		skin.Material = opt
		RefreshSkin()
	end)
	AddToggle(skinMain, "Rainbow Shimmer (RGB)", true, function(val)
		skin.Rainbow = val
		RefreshSkin()
	end)
	AddSlider(skinMain, "RGB Speed", 5, 150, 35, "%", function(val) skin.RgbSpeed = val / 100 end)
	AddColorRow(skinMain, "Custom Color", { skin.Color, skin.OutlineColor }, function(c, idx)
		if idx == 1 then skin.Color = c else skin.OutlineColor = c end
		RefreshSkin()
	end)

	local skinFx = CreateCard(SkinsRight, "Transparency & Effects", "Ghost look, outline & aura")
	AddSlider(skinFx, "Transparency", 0, 95, 0, "%", function(val)
		skin.Transparency = val
		RefreshSkin()
	end)
	AddToggle(skinFx, "Remove Textures", true, function(val)
		skin.RemoveTextures = val
		RefreshSkin()
	end)
	AddToggle(skinFx, "Pulse Glow (Breathing)", false, function(val)
		skin.PulseGlow = val
		RefreshSkin()
	end)
	AddToggle(skinFx, "Neon Outline", false, function(val)
		skin.Outline = val
		RefreshSkin()
	end)
	AddDropdown(skinFx, "Aura Effect", { "None", "Sparkles", "Stars", "Smoke" }, "None", function(opt)
		skin.Aura = opt
		RefreshSkin()
	end)
end

-- ==========================================
-- ПЕРЕКЛЮЧЕНИЕ СТРАНИЦ
-- ==========================================
local currentPage = nil
local function ShowPage(pageName)
	local nextPage = allPages[pageName]
	if not nextPage or currentPage == nextPage then return end
	CloseAllPopups()
	if currentPage then currentPage.Visible = false end
	nextPage.Visible = true
	nextPage.Position = UDim2.fromOffset(0, 8)
	Tween(nextPage, TweenSmooth, { Position = UDim2.fromOffset(0, 0) })
	currentPage = nextPage
end

local function SelectSubTab(targetItem)
	for _, item in ipairs(subTabs) do
		local isTarget = (item == targetItem)
		item.Active = isTarget
		Tween(item.Btn, TweenSmooth, {
			Size = UDim2.fromOffset(isTarget and item.ActiveWidth or 28, 26),
			BackgroundTransparency = isTarget and 0 or 1,
		})
		Tween(item.Icon, TweenFast, { ImageColor3 = isTarget and Theme.Accent or Theme.TextSecondary })
		Tween(item.Label, TweenFast, { TextTransparency = isTarget and 0 or 1 })
		Tween(item.AccentLine, TweenFast, { BackgroundTransparency = isTarget and 0.1 or 1 })
	end
	if targetItem then ShowPage(targetItem.PageName) end
end

local function AddSubTab(name, iconId, isDefault)
	local activeWidth = 33 + math.ceil(#name * 6.5)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(isDefault and activeWidth or 28, 26)
	btn.BackgroundColor3 = Theme.Element
	btn.BackgroundTransparency = isDefault and 0 or 1
	btn.ClipsDescendants = true
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = SubTabBar
	AddCorner(btn, 6)

	local icon = CreateIcon(btn, iconId, 13, isDefault and Theme.Accent or Theme.TextSecondary)
	icon.Position = UDim2.new(0, 7.5, 0.5, -6.5)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 60, 1, 0)
	lbl.Position = UDim2.fromOffset(25, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = name
	lbl.FontFace = Fonts.Bold
	lbl.TextSize = 11
	lbl.TextColor3 = Theme.TextPrimary
	lbl.TextTransparency = isDefault and 0 or 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = btn

	local accentLine = Instance.new("Frame")
	accentLine.Size = UDim2.new(1, -12, 0, 1)
	accentLine.Position = UDim2.new(0.5, 0, 1, -1)
	accentLine.AnchorPoint = Vector2.new(0.5, 0)
	accentLine.BackgroundColor3 = Color3.new(1, 1, 1)
	accentLine.BackgroundTransparency = isDefault and 0.1 or 1
	accentLine.BorderSizePixel = 0
	accentLine.Parent = btn
	ApplyFadeGradient(accentLine)

	local item = {
		Btn = btn,
		Icon = icon,
		Label = lbl,
		AccentLine = accentLine,
		PageName = name,
		ActiveWidth = activeWidth,
		Active = isDefault,
	}
	table.insert(subTabs, item)

	task.spawn(function()
		local params = Instance.new("GetTextBoundsParams")
		params.Text = name
		params.Font = Fonts.Bold
		params.Size = 11
		params.Width = 200
		local ok, bounds = pcall(function()
			return TextService:GetTextBoundsAsync(params)
		end)
		if ok and bounds and btn and btn.Parent then
			item.ActiveWidth = 7.5 + 13 + 5 + math.ceil(bounds.X) + 8
			if btn.BackgroundTransparency == 0 then
				btn.Size = UDim2.fromOffset(item.ActiveWidth, 26)
			end
		end
	end)

	return item
end

AddSubTab("Profile", Icons.User, false)
AddSubTab("World", Icons.Mountain, false)
local chamsItem = AddSubTab("Chams", Icons.Eye, true)
AddSubTab("Map", Icons.Map, false)
AddSubTab("Config", Icons.File, false)
AddSubTab("Settings", Icons.Settings, false)

local function SetBottomActive(activeName)
	for _, b in ipairs(bottomButtons) do
		local active = (b.Name == activeName)
		b.Active = active
		Tween(b.Btn, TweenSmooth, { BackgroundTransparency = active and 0 or 1 })
		Tween(b.Icon, TweenFast, { ImageColor3 = active and Theme.Accent or Theme.TextSecondary })
		Tween(b.Label, TweenFast, { TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary })
		Tween(b.AccentLine, TweenFast, { BackgroundTransparency = active and 0.1 or 1 })
	end
end

for _, item in ipairs(subTabs) do
	item.Btn.MouseButton1Click:Connect(function()
		SetBottomActive("Visuals")
		SelectSubTab(item)
	end)
end

local bottomTabsConfig = {
	{ Name = "Aimbot", Icon = Icons.Crosshair },
	{ Name = "Visuals", Icon = Icons.Eye },
	{ Name = "Misc", Icon = Icons.Briefcase },
	{ Name = "Skins", Icon = Icons.Scissors },
}

for _, tabInfo in ipairs(bottomTabsConfig) do
	local isDefault = (tabInfo.Name == "Visuals")
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(120, 28)
	btn.BackgroundColor3 = Theme.Element
	btn.BackgroundTransparency = isDefault and 0 or 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 3
	btn.Parent = BottomButtonsHolder
	AddCorner(btn, 6)

	local icon = CreateIcon(btn, tabInfo.Icon, 14, isDefault and Theme.Accent or Theme.TextSecondary)
	icon.Position = UDim2.new(0, 22, 0.5, -7)
	icon.ZIndex = 4

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -44, 1, 0)
	lbl.Position = UDim2.fromOffset(42, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tabInfo.Name
	lbl.FontFace = Fonts.Bold
	lbl.TextSize = 12
	lbl.TextColor3 = isDefault and Theme.TextPrimary or Theme.TextSecondary
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 4
	lbl.Parent = btn

	local accentLine = Instance.new("Frame")
	accentLine.Size = UDim2.new(0, 36, 0, 1)
	accentLine.Position = UDim2.new(0.5, 0, 1, -1)
	accentLine.AnchorPoint = Vector2.new(0.5, 0)
	accentLine.BackgroundColor3 = Color3.new(1, 1, 1)
	accentLine.BackgroundTransparency = isDefault and 0.1 or 1
	accentLine.BorderSizePixel = 0
	accentLine.ZIndex = 4
	accentLine.Parent = btn
	ApplyFadeGradient(accentLine)

	local entry = { Name = tabInfo.Name, Btn = btn, Icon = icon, Label = lbl, AccentLine = accentLine, Active = isDefault }
	table.insert(bottomButtons, entry)

	btn.MouseEnter:Connect(function()
		if not entry.Active then Tween(lbl, TweenFast, { TextColor3 = Theme.TextPrimary }) end
	end)
	btn.MouseLeave:Connect(function()
		if not entry.Active then Tween(lbl, TweenFast, { TextColor3 = Theme.TextSecondary }) end
	end)

	btn.MouseButton1Click:Connect(function()
		SetBottomActive(tabInfo.Name)
		if tabInfo.Name == "Visuals" then
			SelectSubTab(chamsItem)
		else
			SelectSubTab(nil)
			ShowPage(tabInfo.Name)
		end
	end)
end

ShowPage("Chams")

TrackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.End then
		UnloadUI()
	end
end))

local isOpen = true
local menuToken = 0

local function SyncCursorState()
	if isOpen and MainFrame.Visible then
		pcall(function()
			UserInputService.MouseIconEnabled = true
			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end)
	end
end

TrackConn(RunService.RenderStepped:Connect(SyncCursorState))

ToggleMenuFunc = function()
	CloseAllPopups()
	menuToken += 1
	local token = menuToken
	isOpen = not isOpen
	if isOpen then
		MainFrame.Visible = true
		MainScale.Scale = GetBaseScale() * 0.92
		Tween(MainScale, TweenSmooth, { Scale = GetBaseScale() })
		SyncCursorState()
	else
		Tween(MainScale, TweenFast, { Scale = GetBaseScale() * 0.92 })
		task.delay(0.16, function()
			if menuToken == token and not isOpen and MainFrame then
				MainFrame.Visible = false
			end
		end)
	end
end

TrackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == MenuToggleKey then
		ToggleMenuFunc()
	end
end))

SyncCursorState()

print("[Zenin] UI loaded successfully")
task.defer(function()
	local hint = IsMobile and "Loaded • Tap Z button" or "Loaded • RightShift / Z / End"
	Notify("Zenin Internal", hint, 3)
end)
