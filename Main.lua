-- Build: Spooky Hub v1.7.1 | Repository: phamlimh239/Spooky_BloxFruits_Hub
-- Open Source UI Framework (Cleaned from Project Spooky by Darling)

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local HttpService      = game:GetService("HttpService")
local Lighting         = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

if type(getgenv) ~= "function" then
    getgenv = function() return _G end
end

_G.Spooky = _G.Spooky or {}
local Spooky = _G.Spooky
Spooky.UI = Spooky.UI or {}

local function getSafeParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    if syn and syn.protect_gui then
        pcall(syn.protect_gui, PlayerGui)
        return PlayerGui
    end
    return PlayerGui
end

local TargetParent = getSafeParent()
local function safeParent(gui)
    if not gui then return end
    local ok = pcall(function() gui.Parent = TargetParent end)
    if (not ok or not gui.Parent) and LocalPlayer then
        pcall(function()
            gui.Parent = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 3)
        end)
    end
end

if _G.Spooky_Cleanup then
    pcall(_G.Spooky_Cleanup)
end

local SCRIPT_SESSION = tick()
_G.Spooky_Session = SCRIPT_SESSION
local function isCurrentSession()
    return _G.Spooky_Session == SCRIPT_SESSION
end

local ActiveScriptConnections = {}
local function registerConnection(conn)
    if conn then
        table.insert(ActiveScriptConnections, conn)
    end
    return conn
end

-- Bảng lưu các kết nối RunService (theo key chức năng hoặc mảng) để dọn dẹp khi đóng UI
local Connections = {}

local function bindConnection(key, conn)
    if Connections[key] and Connections[key].Disconnect then
        pcall(function() Connections[key]:Disconnect() end)
    end
    Connections[key] = conn
    return conn
end

local function disconnectConnection(key)
    local conn = Connections[key]
    if conn and conn.Disconnect then
        pcall(function() conn:Disconnect() end)
    end
    Connections[key] = nil
end

local function cleanOldGuis(parent)
    if not parent then return end
    local guiNames = {
        "Spooky_GUI",
        "Spooky_LoadingGui",
        "Spooky_MobileToggle"
    }
    for _, name in ipairs(guiNames) do
        local g = parent:FindFirstChild(name)
        if g then pcall(function() g:Destroy() end) end
    end
end
cleanOldGuis(TargetParent)
if PlayerGui and PlayerGui ~= TargetParent then cleanOldGuis(PlayerGui) end

-- ==========================================
-- 1. MÀN HÌNH LOADING KHỞI ĐỘNG
-- ==========================================
_G.SpookyStartupLoaderFinished = false
_G.SpookyOnStartupLoaderFinished = nil
do
    local gui = Instance.new("ScreenGui")
    gui.Name = "Spooky_LoadingGui"
    gui.DisplayOrder = 99999
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    safeParent(gui)

    local blur = Instance.new("BlurEffect")
    blur.Name = "Spooky_LoaderBlur"
    blur.Size = 0
    blur.Parent = Lighting
    TweenService:Create(blur, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = 16 }):Play()

    local shade = Instance.new("Frame", gui)
    shade.Size = UDim2.fromScale(1, 1)
    shade.BackgroundColor3 = Color3.fromRGB(5, 6, 10)
    shade.BackgroundTransparency = 1
    shade.BorderSizePixel = 0
    TweenService:Create(shade, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.38 }):Play()

    local panel = Instance.new("CanvasGroup", gui)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.new(0.5, 0, 0.5, 24)
    panel.Size = UDim2.new(0, 440, 0, 220)
    panel.BackgroundColor3 = Color3.fromRGB(11, 13, 20)
    panel.BorderSizePixel = 0
    panel.GroupTransparency = 1
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)

    local stroke = Instance.new("UIStroke", panel)
    stroke.Color = Color3.fromRGB(140, 115, 235)
    stroke.Thickness = 1.3
    stroke.Transparency = 0.35

    local wash = Instance.new("UIGradient", panel)
    wash.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 20, 32)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 10, 16))
    })
    wash.Rotation = 45

    local scale = Instance.new("UIScale", panel)
    scale.Scale = 0.88

    local aura = Instance.new("ImageLabel", panel)
    aura.Name = "LogoAura"
    aura.Size = UDim2.new(0, 68, 0, 68)
    aura.Position = UDim2.new(0, 26, 0, 22)
    aura.BackgroundTransparency = 1
    aura.Image = "rbxassetid://124747708335361"
    aura.ImageColor3 = Color3.fromRGB(165, 120, 255)
    aura.ImageTransparency = 0.55
    Instance.new("UICorner", aura).CornerRadius = UDim.new(1, 0)

    local logo = Instance.new("ImageLabel", panel)
    logo.Name = "SpookyLogo"
    logo.Size = UDim2.new(0, 56, 0, 56)
    logo.Position = UDim2.new(0, 32, 0, 28)
    logo.BackgroundTransparency = 1
    logo.Image = "rbxassetid://124747708335361"
    logo.ImageColor3 = Color3.fromRGB(245, 240, 255)
    Instance.new("UICorner", logo).CornerRadius = UDim.new(1, 0)

    local logoStroke = Instance.new("UIStroke", logo)
    logoStroke.Color = Color3.fromRGB(180, 145, 255)
    logoStroke.Thickness = 1.4
    logoStroke.Transparency = 0.3

    local tag = Instance.new("TextLabel", panel)
    tag.Position = UDim2.fromOffset(104, 26)
    tag.Size = UDim2.new(1, -120, 0, 14)
    tag.BackgroundTransparency = 1
    tag.Font = Enum.Font.GothamBold
    tag.Text = "U I   F R A M E W O R K"
    tag.TextSize = 9.5
    tag.TextColor3 = Color3.fromRGB(145, 130, 255)
    tag.TextXAlignment = Enum.TextXAlignment.Left

    local title = Instance.new("TextLabel", panel)
    title.Position = UDim2.fromOffset(104, 42)
    title.Size = UDim2.new(1, -120, 0, 28)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "PROJECT SPOOKY"
    title.TextSize = 21
    title.TextColor3 = Color3.fromRGB(250, 250, 255)
    title.TextXAlignment = Enum.TextXAlignment.Left

    local verBadge = Instance.new("TextLabel", panel)
    verBadge.Position = UDim2.fromOffset(104, 71)
    verBadge.Size = UDim2.new(0, 58, 0, 16)
    verBadge.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
    verBadge.Font = Enum.Font.GothamBold
    verBadge.Text = "v1.7 UI"
    verBadge.TextSize = 9
    verBadge.TextColor3 = Color3.fromRGB(190, 170, 255)
    Instance.new("UICorner", verBadge).CornerRadius = UDim.new(0, 4)
    local vbStk = Instance.new("UIStroke", verBadge)
    vbStk.Color = Color3.fromRGB(58, 48, 80)
    vbStk.Thickness = 1

    local status = Instance.new("TextLabel", panel)
    status.Position = UDim2.fromOffset(30, 108)
    status.Size = UDim2.new(1, -120, 0, 18)
    status.BackgroundTransparency = 1
    status.Font = Enum.Font.GothamMedium
    status.Text = "Initializing interface..."
    status.TextSize = 12
    status.TextColor3 = Color3.fromRGB(180, 190, 215)
    status.TextXAlignment = Enum.TextXAlignment.Left

    local pctLbl = Instance.new("TextLabel", panel)
    pctLbl.Position = UDim2.new(1, -85, 0, 108)
    pctLbl.Size = UDim2.new(0, 55, 0, 18)
    pctLbl.BackgroundTransparency = 1
    pctLbl.Font = Enum.Font.GothamBold
    pctLbl.Text = "15%"
    pctLbl.TextSize = 12
    pctLbl.TextColor3 = Color3.fromRGB(165, 140, 255)
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right

    local track = Instance.new("Frame", panel)
    track.Position = UDim2.fromOffset(30, 134)
    track.Size = UDim2.new(1, -60, 0, 6)
    track.BackgroundColor3 = Color3.fromRGB(22, 24, 36)
    track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local trStk = Instance.new("UIStroke", track)
    trStk.Color = Color3.fromRGB(42, 40, 62)
    trStk.Thickness = 1

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.fromScale(0.15, 1)
    fill.BackgroundColor3 = Color3.fromRGB(150, 115, 255)
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local fillGrad = Instance.new("UIGradient", fill)
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(110, 95, 245)),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(165, 125, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 220, 255))
    })

    local spark = Instance.new("Frame", fill)
    spark.AnchorPoint = Vector2.new(0.5, 0.5)
    spark.Position = UDim2.new(1, 0, 0.5, 0)
    spark.Size = UDim2.fromOffset(10, 10)
    spark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    spark.BorderSizePixel = 0
    Instance.new("UICorner", spark).CornerRadius = UDim.new(1, 0)
    local spStk = Instance.new("UIStroke", spark)
    spStk.Color = Color3.fromRGB(180, 225, 255)
    spStk.Thickness = 2

    local footer = Instance.new("TextLabel", panel)
    footer.Position = UDim2.fromOffset(30, 166)
    footer.Size = UDim2.new(0.55, 0, 0, 22)
    footer.BackgroundTransparency = 1
    footer.Font = Enum.Font.GothamMedium
    footer.Text = "PHASE 01 / LOADING UI"
    footer.TextSize = 10
    footer.TextColor3 = Color3.fromRGB(120, 130, 155)
    footer.TextXAlignment = Enum.TextXAlignment.Left

    local skip = Instance.new("TextButton", panel)
    skip.Position = UDim2.new(1, -110, 0, 164)
    skip.Size = UDim2.fromOffset(80, 26)
    skip.BackgroundColor3 = Color3.fromRGB(22, 22, 34)
    skip.Font = Enum.Font.GothamBold
    skip.Text = "Skip"
    skip.TextSize = 11
    skip.TextColor3 = Color3.fromRGB(190, 195, 220)
    skip.AutoButtonColor = true
    Instance.new("UICorner", skip).CornerRadius = UDim.new(0, 6)
    local skStk = Instance.new("UIStroke", skip)
    skStk.Color = Color3.fromRGB(48, 46, 68)
    skStk.Thickness = 1

    TweenService:Create(panel, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        GroupTransparency = 0,
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()
    TweenService:Create(scale, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1
    }):Play()

    local pulsing = true
    task.spawn(function()
        while pulsing and panel.Parent do
            TweenService:Create(aura, TweenInfo.new(1.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Size = UDim2.new(0, 76, 0, 76),
                Position = UDim2.new(0, 22, 0, 18),
                ImageTransparency = 0.25
            }):Play()
            task.wait(1.0)
            if not pulsing or not panel.Parent then break end
            TweenService:Create(aura, TweenInfo.new(1.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Size = UDim2.new(0, 64, 0, 64),
                Position = UDim2.new(0, 28, 0, 24),
                ImageTransparency = 0.65
            }):Play()
            task.wait(1.0)
        end
    end)

    local currentPct = 15
    local targetPct = 15
    local function setProgress(pct, duration, statusText, phaseText)
        targetPct = math.clamp(pct, 0, 100)
        if statusText then status.Text = statusText end
        if phaseText then footer.Text = phaseText end
        TweenService:Create(fill, TweenInfo.new(duration or 0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            Size = UDim2.fromScale(targetPct / 100, 1)
        }):Play()

        local startP = currentPct
        local startTime = os.clock()
        local animDur = duration or 0.35
        task.spawn(function()
            while os.clock() - startTime < animDur do
                local alpha = (os.clock() - startTime) / animDur
                local val = math.floor(startP + (targetPct - startP) * alpha)
                pctLbl.Text = tostring(val) .. "%"
                task.wait(0.03)
            end
            currentPct = targetPct
            pctLbl.Text = tostring(targetPct) .. "%"
        end)
    end

    local finished = false
    local function finish()
        if finished then return end
        finished = true
        pulsing = false
        setProgress(100, 0.22, "Your workspace is ready!", "SPOOKY / READY")
        pctLbl.TextColor3 = Color3.fromRGB(120, 255, 180)
        TweenService:Create(spark, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(120, 255, 180) }):Play()

        task.delay(0.26, function()
            if not isCurrentSession() then
                pcall(function() blur:Destroy() end)
                gui:Destroy()
                return
            end
            TweenService:Create(blur, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = 0 }):Play()
            TweenService:Create(shade, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                GroupTransparency = 1,
                Position = UDim2.new(0.5, 0, 0.5, -20)
            }):Play()
            TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                Scale = 0.85
            }):Play()

            task.delay(0.32, function()
                _G.SpookyStartupLoaderFinished = true
                local reveal = _G.SpookyOnStartupLoaderFinished
                _G.SpookyOnStartupLoaderFinished = nil
                if reveal then pcall(reveal) end
                pcall(function() blur:Destroy() end)
                pcall(function() gui:Destroy() end)
            end)
        end)
    end

    local began = os.clock()
    _G.SpookyFinishStartup = function()
        task.delay(math.max(0, 0.55 - (os.clock() - began)), finish)
    end
    skip.Activated:Connect(finish)
end

-- ==========================================
-- 2. HỆ THỐNG ĐÓNG / DỌN DẸP UI
-- ==========================================
local function performFullScriptShutdown()
    _G.Spooky_Session = nil
    _G.Spooky_Loaded = false

    for _, conn in ipairs(ActiveScriptConnections) do
        if conn and conn.Disconnect then
            pcall(function() conn:Disconnect() end)
        end
    end
    table.clear(ActiveScriptConnections)

    for key, conn in pairs(Connections) do
        if conn and conn.Disconnect then
            pcall(function() conn:Disconnect() end)
        end
        Connections[key] = nil
    end
    table.clear(Connections)

    cleanOldGuis(TargetParent)
    if PlayerGui and PlayerGui ~= TargetParent then cleanOldGuis(PlayerGui) end

    pcall(function()
        if Spooky.UI.screen and Spooky.UI.screen.Parent then
            Spooky.UI.screen:Destroy()
        end
    end)
end
_G.Spooky_Cleanup = performFullScriptShutdown
_G.Spooky_Loaded = true

-- ==========================================
-- 3. QUẢN LÝ TRẠNG THÁI & GIAO DIỆN COMPONENT
-- ==========================================
local CurrentLang = "EN"
local CurrentTheme = "White"
local isSpookyTransparentActive = false
local currentWallpaperOpacity = 0.85
local currentCustomWallpaperId = "rbxassetid://98256258425377"
local currentPanelTransparency = 0
local currentBorderThickness = 1.5
local currentCornerRadius = 8
local currentUIFontName = "GothamBold"

_G.SpookyThemedElements = { AllHeaderEmblems = {} }
local FeatureStates    = {}
local FeatureCallbacks = {}
local ToggleButtons    = {}
Spooky.ToggleCopies    = {}
_G.FeatureStates       = FeatureStates
_G.FeatureCallbacks    = FeatureCallbacks

local function updateToggleVisual(name, active)
    for _, data in ipairs(Spooky.ToggleCopies[name] or {}) do
        if data.btn and data.btn.Parent then
            TweenService:Create(data.btn, TweenInfo.new(0.18), {
                BackgroundColor3 = active and Color3.fromRGB(24, 22, 34) or Color3.fromRGB(16, 16, 18)
            }):Play()
            if data.txtLbl then
                TweenService:Create(data.txtLbl, TweenInfo.new(0.18), {
                    TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 215)
                }):Play()
            end
            local curAccent = _G.CurrentAccentColor or Color3.fromRGB(65, 145, 255)
            if data.btnStk then
                TweenService:Create(data.btnStk, TweenInfo.new(0.18), {
                    Color = active and curAccent or Color3.fromRGB(36, 36, 42)
                }):Play()
            end
            if data.switchPill then
                TweenService:Create(data.switchPill, TweenInfo.new(0.18), {
                    BackgroundColor3 = active and curAccent or Color3.fromRGB(24, 24, 32)
                }):Play()
            end
            if data.pillStk then
                TweenService:Create(data.pillStk, TweenInfo.new(0.18), {
                    Color = active and Color3.fromRGB(240, 245, 255) or Color3.fromRGB(45, 45, 58)
                }):Play()
            end
            if data.switchKnob then
                TweenService:Create(data.switchKnob, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Position = active and UDim2.new(1, -11, 0.5, -4.5) or UDim2.new(0, 2, 0.5, -4.5),
                    BackgroundColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 95)
                }):Play()
            end
        end
    end
end

local function setFeatureState(name, active, skipCallback)
    active = active == true
    FeatureStates[name] = active
    pcall(updateToggleVisual, name, active)
    if not skipCallback and FeatureCallbacks[name] then
        task.spawn(function()
            pcall(FeatureCallbacks[name], active)
        end)
    end
end

local function notifyToggle(name, state)
    if _G.Spooky_Log then
        pcall(_G.Spooky_Log, (state and "[+] " or "[-] ") .. tostring(name))
    end
end

local function toggleFeature(name)
    local newState = not (FeatureStates[name] or false)
    setFeatureState(name, newState)
    local data = ToggleButtons[name]
    notifyToggle(data and data.text or name, newState)
    return newState
end
_G.toggleFeature = toggleFeature
_G.setFeatureState = setFeatureState

-- ==========================================
-- 4. KHỞI TẠO KHUNG UI CHÍNH (MAIN FRAME)
-- ==========================================
local ScreenGui
local MAINUIframe
local PagesFolder
local createScrollPage
local showTab
local NavButtons = {}
local AllCardFrames = {}
local AllUIButtons = {}
local UIScale
local currentBaseScale = 0.85
local userCustomScale = nil
local lastUIPos = nil

-- Kích thước & vị trí cột chuẩn trong Card
local BW = UDim2.new(0, 124, 0, 30)
local BS = UDim2.new(0, 124, 0, 26)
local X1, X2, X3 = 6, 134, 262

local function computeScale()
    local camera = workspace.CurrentCamera
    if not camera then return 0.85 end
    local vp = camera.ViewportSize
    local scaleX = (vp.X * 0.92) / 650
    local scaleY = (vp.Y * 0.90) / 369
    local minScale = math.min(scaleX, scaleY, 1)
    return math.clamp(minScale * 0.95, 0.35, 1.0)
end

do
    ScreenGui = Instance.new("ScreenGui")
    Spooky.UI.screen = ScreenGui
    ScreenGui.Name = "Spooky_GUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true
    safeParent(ScreenGui)

    MAINUIframe = Instance.new("Frame")
    MAINUIframe.Name = "MainFrame"
    MAINUIframe.Size = UDim2.new(0, 650, 0, 369)
    MAINUIframe.Position = UDim2.new(0.5, 0, 0.5, 0)
    MAINUIframe.AnchorPoint = Vector2.new(0.5, 0.5)
    MAINUIframe.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
    MAINUIframe.BorderSizePixel = 0
    MAINUIframe.ClipsDescendants = false
    MAINUIframe.Visible = false
    MAINUIframe.Parent = ScreenGui

    local UIFrameCorner = Instance.new("UICorner", MAINUIframe)
    UIFrameCorner.CornerRadius = UDim.new(0, 8)

    local UIFrameStroke = Instance.new("UIStroke", MAINUIframe)
    UIFrameStroke.Thickness = 1.5
    UIFrameStroke.Color = Color3.fromRGB(9, 9, 13)
    UIFrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    getgenv().SpookyUIFrame = MAINUIframe
    getgenv().SpookyUIStroke = UIFrameStroke

    local UIFrameWallpaper = Instance.new("ImageLabel", MAINUIframe)
    UIFrameWallpaper.Name = "SpookyUIWallpaper"
    UIFrameWallpaper.Size = UDim2.new(1, 0, 1, 0)
    UIFrameWallpaper.BackgroundTransparency = 1
    UIFrameWallpaper.ScaleType = Enum.ScaleType.Crop
    UIFrameWallpaper.ZIndex = 1
    UIFrameWallpaper.Image = "rbxassetid://98256258425377"
    UIFrameWallpaper.ImageTransparency = 0.15
    UIFrameWallpaper.Visible = true
    Instance.new("UICorner", UIFrameWallpaper).CornerRadius = UIFrameCorner.CornerRadius
    getgenv().SpookyUIWallpaper = UIFrameWallpaper

    UIScale = Instance.new("UIScale", MAINUIframe)
    local function updateMobileScaling()
        if userCustomScale then
            currentBaseScale = userCustomScale
            UIScale.Scale = userCustomScale
            return
        end
        currentBaseScale = computeScale()
        UIScale.Scale = currentBaseScale
    end
    updateMobileScaling()
    if workspace.CurrentCamera then
        registerConnection(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateMobileScaling))
    end

    local function makeDraggable(dragBars, targetFrame)
        local bars = (typeof(dragBars) == "table") and dragBars or { dragBars }
        local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
        local function update(input)
            if not dragging or not dragStart or not startPos then return end
            local s = (UIScale and UIScale.Scale > 0.1) and UIScale.Scale or 1
            local delta = (input.Position - dragStart) / s
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y
            local cam = workspace.CurrentCamera
            if cam and cam.ViewportSize then
                local vp = cam.ViewportSize
                newX = math.clamp(newX, -vp.X / 2 + 100, vp.X / 2 - 100)
                newY = math.clamp(newY, -vp.Y / 2 + 60, vp.Y / 2 - 60)
            end
            targetFrame.Position = UDim2.new(startPos.X.Scale, newX, startPos.Y.Scale, newY)
        end
        for _, b in ipairs(bars) do
            if b then
                b.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        dragStart = input.Position
                        startPos = targetFrame.Position
                        input.Changed:Connect(function()
                            if input.UserInputState == Enum.UserInputState.End then
                                dragging = false
                                lastUIPos = targetFrame.Position
                            end
                        end)
                    end
                end)
                b.InputChanged:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                        dragInput = input
                    end
                end)
            end
        end
        registerConnection(UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                update(input)
                lastUIPos = targetFrame.Position
            end
        end))
        registerConnection(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then
                    dragging = false
                    lastUIPos = targetFrame.Position
                end
            end
        end))
    end

    local topDragHandle = Instance.new("Frame", MAINUIframe)
    topDragHandle.Name = "TopDragHandle"
    topDragHandle.Size = UDim2.new(1, -120, 0, 42)
    topDragHandle.BackgroundTransparency = 1
    topDragHandle.ZIndex = 2
    makeDraggable({ topDragHandle, MAINUIframe }, MAINUIframe)

    -- Sidebar Trái
    local leftSideImg = Instance.new("Frame", MAINUIframe)
    _G.SpookyThemedElements.leftSideImg = leftSideImg
    leftSideImg.Name = "leftSide"
    makeDraggable(leftSideImg, MAINUIframe)
    leftSideImg.Size = UDim2.new(0, 128, 0, 369)
    leftSideImg.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
    leftSideImg.BorderSizePixel = 0
    Instance.new("UICorner", leftSideImg).CornerRadius = UDim.new(0, 8)

    local leftDivider = Instance.new("Frame", leftSideImg)
    leftDivider.Size = UDim2.new(0, 1, 1, 0)
    leftDivider.Position = UDim2.new(1, -1, 0, 0)
    leftDivider.BackgroundColor3 = Color3.fromRGB(28, 26, 38)
    leftDivider.BorderSizePixel = 0

    local initSpookyColor = Color3.fromRGB(165, 80, 255)

    local spookyFireAura = Instance.new("ImageLabel", MAINUIframe)
    spookyFireAura.Size = UDim2.new(0, 88, 0, 88)
    spookyFireAura.Position = UDim2.new(0, 20, 0, 6)
    spookyFireAura.BackgroundTransparency = 1
    spookyFireAura.ZIndex = 7
    spookyFireAura.Image = "rbxassetid://124747708335361"
    spookyFireAura.ImageColor3 = initSpookyColor
    spookyFireAura.ImageTransparency = 0.65
    Instance.new("UICorner", spookyFireAura).CornerRadius = UDim.new(0.5, 0)
    _G.SpookyThemedElements.spookyFireAura = spookyFireAura

    local spookyAuraStroke = Instance.new("UIStroke", spookyFireAura)
    spookyAuraStroke.Thickness = 3.0
    spookyAuraStroke.Transparency = 0.6
    spookyAuraStroke.Color = initSpookyColor
    _G.SpookyThemedElements.spookyAuraStroke = spookyAuraStroke

    local spookyIcon = Instance.new("ImageLabel", MAINUIframe)
    spookyIcon.Size = UDim2.new(0, 80, 0, 80)
    spookyIcon.Position = UDim2.new(0, 24, 0, 10)
    spookyIcon.BackgroundTransparency = 1
    spookyIcon.ZIndex = 8
    spookyIcon.Image = "rbxassetid://124747708335361"
    spookyIcon.ImageColor3 = initSpookyColor
    Instance.new("UICorner", spookyIcon).CornerRadius = UDim.new(0.5, 0)
    _G.SpookyThemedElements.spookyIcon = spookyIcon

    local spookyIconStroke = Instance.new("UIStroke", spookyIcon)
    spookyIconStroke.Thickness = 2.0
    spookyIconStroke.Transparency = 0.35
    spookyIconStroke.Color = initSpookyColor
    _G.SpookyThemedElements.spookyIconStroke = spookyIconStroke

    local spookyLbl = Instance.new("TextLabel", MAINUIframe)
    _G.SpookyThemedElements.spookyLbl = spookyLbl
    spookyLbl.Size = UDim2.new(0, 128, 0, 24)
    spookyLbl.Position = UDim2.new(0, 0, 0, 96)
    spookyLbl.BackgroundTransparency = 1
    spookyLbl.Font = Enum.Font.GothamBold
    spookyLbl.Text = "SPOOKY"
    spookyLbl.TextSize = 15
    spookyLbl.TextColor3 = Color3.fromRGB(255, 255, 255)

    -- Sidebar Phải
    local rightSideImg = Instance.new("Frame", MAINUIframe)
    _G.SpookyThemedElements.rightSideImg = rightSideImg
    rightSideImg.Name = "rightSide"
    rightSideImg.Size = UDim2.new(0, 122, 0, 369)
    rightSideImg.Position = UDim2.new(0.811, 0, 0, 0)
    rightSideImg.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
    rightSideImg.BorderSizePixel = 0
    Instance.new("UICorner", rightSideImg).CornerRadius = UDim.new(0, 8)

    local rightDivider = Instance.new("Frame", rightSideImg)
    rightDivider.Size = UDim2.new(0, 1, 1, 0)
    rightDivider.BackgroundColor3 = Color3.fromRGB(28, 26, 38)
    rightDivider.BorderSizePixel = 0

    local CloseBtn = Instance.new("TextButton", MAINUIframe)
    CloseBtn.Size = UDim2.new(0, 26, 0, 26)
    CloseBtn.Position = UDim2.new(0.938, 0, 0, 8)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Text = "X"
    CloseBtn.TextSize = 14
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.ZIndex = 10
    _G.SpookyThemedElements.CloseBtn = CloseBtn

    local MinimizeBtn = Instance.new("TextButton", MAINUIframe)
    MinimizeBtn.Size = UDim2.new(0, 26, 0, 26)
    MinimizeBtn.Position = UDim2.new(0.888, 0, 0, 8)
    MinimizeBtn.BackgroundTransparency = 1
    MinimizeBtn.Font = Enum.Font.GothamBold
    MinimizeBtn.Text = "-"
    MinimizeBtn.TextSize = 18
    MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MinimizeBtn.ZIndex = 10
    _G.SpookyThemedElements.MinimizeBtn = MinimizeBtn

    local versionBadge = Instance.new("Frame", MAINUIframe)
    versionBadge.Size = UDim2.new(0, 106, 0, 22)
    versionBadge.Position = UDim2.new(0.824, 0, 0, 38)
    versionBadge.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
    versionBadge.ZIndex = 10
    Instance.new("UICorner", versionBadge).CornerRadius = UDim.new(0, 6)
    local vbStk = Instance.new("UIStroke", versionBadge)
    vbStk.Color = Color3.fromRGB(36, 36, 48)
    vbStk.Thickness = 1

    local versionLbl = Instance.new("TextLabel", versionBadge)
    versionLbl.Size = UDim2.new(1, 0, 1, 0)
    versionLbl.BackgroundTransparency = 1
    versionLbl.Font = Enum.Font.GothamBold
    versionLbl.Text = "Version 1.7"
    versionLbl.TextSize = 10.5
    versionLbl.TextColor3 = Color3.fromRGB(200, 200, 220)
    versionLbl.ZIndex = 11

    local changeHudBtn = Instance.new("TextButton", MAINUIframe)
    changeHudBtn.Size = UDim2.new(0, 106, 0, 20)
    changeHudBtn.Position = UDim2.new(0.824, 0, 0, 66)
    changeHudBtn.BackgroundTransparency = 1
    changeHudBtn.Font = Enum.Font.Michroma
    changeHudBtn.Text = "Change Hud"
    changeHudBtn.TextSize = 10
    changeHudBtn.TextColor3 = Color3.fromRGB(210, 210, 230)
    changeHudBtn.ZIndex = 10
    _G.SpookyThemedElements.changeHudBtn = changeHudBtn
    changeHudBtn.MouseButton1Click:Connect(function()
        if _G.CycleSpookyTheme then _G.CycleSpookyTheme() end
    end)

    -- Bảng Logs bên phải
    local LogsScroll = Instance.new("ScrollingFrame", MAINUIframe)
    LogsScroll.Size = UDim2.new(0, 112, 0, 258)
    LogsScroll.Position = UDim2.new(0.820, 0, 0, 96)
    LogsScroll.BackgroundTransparency = 1
    LogsScroll.BorderSizePixel = 0
    LogsScroll.ScrollBarThickness = 2
    LogsScroll.ScrollBarImageColor3 = Color3.fromRGB(60, 58, 80)
    LogsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    LogsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    LogsScroll.ZIndex = 10

    local logsLayout = Instance.new("UIListLayout", LogsScroll)
    logsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    logsLayout.Padding = UDim.new(0, 5)

    local logCount = 0
    local function addLog(text)
        pcall(function()
            logCount = logCount + 1
            local lbl = Instance.new("TextLabel")
            lbl.Name = "Log_" .. logCount
            lbl.Size = UDim2.new(1, -6, 0, 0)
            lbl.AutomaticSize = Enum.AutomaticSize.Y
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamMedium
            lbl.Text = "- " .. tostring(text)
            lbl.TextSize = 9
            lbl.TextColor3 = Color3.fromRGB(195, 195, 215)
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextWrapped = true
            lbl.LayoutOrder = logCount
            lbl.Parent = LogsScroll
            if logCount > 40 then
                local first = LogsScroll:FindFirstChildOfClass("TextLabel")
                if first then first:Destroy() end
            end
        end)
    end
    _G.Spooky_Log = addLog
    addLog("Spooky UI Ready")

    -- ==========================================
    -- 5. TRANG HOME (BANNER, AVATAR, THÔNG TIN)
    -- ==========================================
    local titleBanner = Instance.new("ImageLabel", MAINUIframe)
    titleBanner.Size = UDim2.new(0, 390, 0, 85)
    titleBanner.Position = UDim2.new(0, 135, 0, 6)
    titleBanner.BackgroundTransparency = 1
    titleBanner.Image = "rbxassetid://139775297797213"
    titleBanner.ScaleType = Enum.ScaleType.Fit
    titleBanner.ZIndex = 5

    local profileContainer = Instance.new("Frame", MAINUIframe)
    profileContainer.Size = UDim2.new(0, 72, 0, 72)
    profileContainer.Position = UDim2.new(0, 294, 0, 98)
    profileContainer.BackgroundTransparency = 1
    profileContainer.ClipsDescendants = true
    profileContainer.ZIndex = 5
    Instance.new("UICorner", profileContainer).CornerRadius = UDim.new(0.5, 0)

    local playerProfile = Instance.new("ImageLabel", profileContainer)
    playerProfile.Size = UDim2.new(1, 0, 1, 0)
    playerProfile.BackgroundTransparency = 1
    playerProfile.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
    playerProfile.ScaleType = Enum.ScaleType.Crop
    playerProfile.ZIndex = 6
    Instance.new("UICorner", playerProfile).CornerRadius = UDim.new(0.5, 0)

    local pfStroke = Instance.new("UIStroke", playerProfile)
    pfStroke.Color = Color3.fromRGB(255, 255, 255)
    pfStroke.Thickness = 2

    task.spawn(function()
        pcall(function()
            local thumb = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
            if thumb and thumb ~= "" then playerProfile.Image = thumb end
        end)
    end)

    local welcomeLbl = Instance.new("TextLabel", MAINUIframe)
    welcomeLbl.Size = UDim2.new(0, 360, 0, 16)
    welcomeLbl.Position = UDim2.new(0, 150, 0, 176)
    welcomeLbl.BackgroundTransparency = 1
    welcomeLbl.Font = Enum.Font.GothamBold
    welcomeLbl.Text = LocalPlayer.DisplayName or LocalPlayer.Name
    welcomeLbl.TextSize = 12
    welcomeLbl.TextColor3 = Color3.fromRGB(240, 240, 255)
    welcomeLbl.ZIndex = 5

    _G.SpookyThemedElements.titleBanner = titleBanner
    _G.SpookyThemedElements.playerProfile = playerProfile
    _G.SpookyThemedElements.playerProfileStroke = pfStroke
    _G.SpookyThemedElements.welcomeLbl = welcomeLbl

    local HomeStatsContainer = Instance.new("Frame", MAINUIframe)
    HomeStatsContainer.Size = UDim2.new(0, 360, 0, 96)
    HomeStatsContainer.Position = UDim2.new(0, 150, 0, 202)
    HomeStatsContainer.BackgroundTransparency = 1
    HomeStatsContainer.ZIndex = 5

    local function makeStatCard(parent, pos, size, capText, defVal)
        local card = Instance.new("Frame", parent)
        card.Size = size
        card.Position = pos
        card.BackgroundColor3 = Color3.fromRGB(13, 13, 19)
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
        local cstk = Instance.new("UIStroke", card)
        cstk.Color = Color3.fromRGB(36, 34, 48)
        cstk.Thickness = 1

        local cap = Instance.new("TextLabel", card)
        cap.Size = UDim2.new(1, -16, 0, 12)
        cap.Position = UDim2.new(0, 8, 0, 5)
        cap.BackgroundTransparency = 1
        cap.Font = Enum.Font.GothamBold
        cap.Text = capText
        cap.TextSize = 8
        cap.TextColor3 = Color3.fromRGB(130, 130, 155)
        cap.TextXAlignment = Enum.TextXAlignment.Left

        local val = Instance.new("TextLabel", card)
        val.Size = UDim2.new(1, -16, 0, 18)
        val.Position = UDim2.new(0, 8, 0, 18)
        val.BackgroundTransparency = 1
        val.Font = Enum.Font.GothamBold
        val.Text = defVal
        val.TextSize = 11
        val.TextColor3 = Color3.fromRGB(245, 245, 255)
        val.TextXAlignment = Enum.TextXAlignment.Left
        val.TextTruncate = Enum.TextTruncate.AtEnd
        return val
    end

    local playerNameLbl   = makeStatCard(HomeStatsContainer, UDim2.new(0, 0, 0, 0),   UDim2.new(0, 172, 0, 42), "PLAYER", LocalPlayer.DisplayName or LocalPlayer.Name)
    local playerBountyLbl = makeStatCard(HomeStatsContainer, UDim2.new(0, 188, 0, 0), UDim2.new(0, 172, 0, 42), "USER ID", tostring(LocalPlayer.UserId))
    local playerLevelLbl  = makeStatCard(HomeStatsContainer, UDim2.new(0, 0, 0, 48),  UDim2.new(0, 172, 0, 42), "STATUS", "Studio Framework")
    _G.SpookyThemedElements.playerLevelLbl = playerLevelLbl
    local teamLbl         = makeStatCard(HomeStatsContainer, UDim2.new(0, 188, 0, 48),UDim2.new(0, 172, 0, 42), "TEAM", LocalPlayer.Team and LocalPlayer.Team.Name or "None")

    local creditsBadge = Instance.new("Frame", MAINUIframe)
    creditsBadge.Size = UDim2.new(0, 280, 0, 26)
    creditsBadge.Position = UDim2.new(0, 190, 0, 312)
    creditsBadge.BackgroundColor3 = Color3.fromRGB(15, 14, 22)
    creditsBadge.BackgroundTransparency = 0.35
    creditsBadge.ZIndex = 5
    Instance.new("UICorner", creditsBadge).CornerRadius = UDim.new(0, 13)
    local cbStroke = Instance.new("UIStroke", creditsBadge)
    cbStroke.Color = Color3.fromRGB(48, 44, 68)
    cbStroke.Thickness = 1

    local creditsLbl = Instance.new("TextLabel", creditsBadge)
    creditsLbl.Size = UDim2.new(1, 0, 1, 0)
    creditsLbl.BackgroundTransparency = 1
    creditsLbl.Font = Enum.Font.GothamBold
    creditsLbl.Text = "Project Spooky UI  •  By Darling"
    creditsLbl.TextSize = 10
    creditsLbl.TextColor3 = Color3.fromRGB(210, 210, 235)
    creditsLbl.ZIndex = 6

    -- Khu vực chứa các trang Tab ở giữa
    local centerPagesBg = Instance.new("Frame", MAINUIframe)
    centerPagesBg.Size = UDim2.new(0, 404, 0, 369)
    centerPagesBg.Position = UDim2.new(0, 128, 0, 0)
    centerPagesBg.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
    centerPagesBg.BorderSizePixel = 0
    centerPagesBg.ZIndex = 2
    _G.SpookyThemedElements.centerPagesBg = centerPagesBg

    PagesFolder = Instance.new("Frame", MAINUIframe)
    PagesFolder.Name = "Pages"
    PagesFolder.Size = UDim2.new(0, 404, 0, 353)
    PagesFolder.Position = UDim2.new(0, 128, 0, 8)
    PagesFolder.BackgroundTransparency = 1
    PagesFolder.ZIndex = 8

    createScrollPage = function(pageName, canvasHeight)
        local sf = Instance.new("ScrollingFrame")
        sf.Name = pageName
        sf.Size = UDim2.new(1, 0, 1, 0)
        sf.BackgroundTransparency = 1
        sf.BorderSizePixel = 0
        sf.ScrollBarThickness = 4
        sf.ScrollBarImageColor3 = Color3.fromRGB(48, 48, 55)
        sf.CanvasSize = UDim2.new(0, 0, 0, canvasHeight or 450)
        sf.Visible = false
        sf.ZIndex = 8
        sf.ClipsDescendants = true
        sf.Parent = PagesFolder
        return sf
    end

    -- ==========================================
    -- 6. THANH DANH SÁCH TAB (SIDEBAR)
    -- ==========================================
    local SidebarScroll = Instance.new("ScrollingFrame", MAINUIframe)
    SidebarScroll.Size = UDim2.new(0, 112, 0, 235)
    SidebarScroll.Position = UDim2.new(0, 8, 0, 126)
    SidebarScroll.BackgroundTransparency = 1
    SidebarScroll.BorderSizePixel = 0
    SidebarScroll.ScrollBarThickness = 2
    SidebarScroll.ScrollBarImageColor3 = Color3.fromRGB(65, 65, 85)
    SidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    SidebarScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    SidebarScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    SidebarScroll.ZIndex = 8

    local sideLayout = Instance.new("UIListLayout", SidebarScroll)
    sideLayout.SortOrder = Enum.SortOrder.LayoutOrder
    sideLayout.Padding = UDim.new(0, 3)

    -- Danh sách các Tab trên Sidebar (tương ứng <tabId>_Page)
    local tabDefinitions = {
        { id = "Home",  label = "Home" },
        { id = "Main",  label = "Main" },
        { id = "Move",  label = "Move" },
        { id = "Stats", label = "Stats" },
        { id = "Nav",   label = "Nav" },
        { id = "Misc",  label = "Misc" },
        { id = "UI",    label = "UI Settings" },
    }

    local currentActiveTab = "Home"
    _G.CurrentActiveTab = currentActiveTab

    local function updateSidebarVisual(selectedId)
        local curAccent = _G.CurrentAccentColor or Color3.fromRGB(140, 115, 235)
        local curBright = _G.CurrentAccentColorBright or Color3.fromRGB(175, 145, 255)
        for id, btnData in pairs(NavButtons) do
            local isSel = (id == selectedId)
            TweenService:Create(btnData.btn, TweenInfo.new(0.15), {
                BackgroundColor3 = isSel and Color3.fromRGB(24, 22, 38) or Color3.fromRGB(12, 12, 17)
            }):Play()
            TweenService:Create(btnData.st, TweenInfo.new(0.15), {
                Color = isSel and curAccent or Color3.fromRGB(30, 28, 40),
                Thickness = isSel and 1.2 or 1
            }):Play()
            TweenService:Create(btnData.ind, TweenInfo.new(0.15), {
                Size = isSel and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 0, 0, 14),
                BackgroundColor3 = curBright,
                BackgroundTransparency = isSel and 0 or 1
            }):Play()
            TweenService:Create(btnData.lbl, TweenInfo.new(0.15), {
                TextColor3 = isSel and curBright or Color3.fromRGB(150, 150, 170)
            }):Play()
        end
    end
    _G.UpdateSidebarVisual = updateSidebarVisual

    showTab = function(tabId)
        currentActiveTab = tabId
        _G.CurrentActiveTab = tabId
        local isHome = (tabId == "Home")

        titleBanner.Visible = isHome
        profileContainer.Visible = isHome
        welcomeLbl.Visible = isHome
        HomeStatsContainer.Visible = isHome
        creditsBadge.Visible = isHome

        for _, page in ipairs(PagesFolder:GetChildren()) do
            if page:IsA("GuiObject") then
                page.Visible = (not isHome) and (page.Name == tabId .. "_Page")
            end
        end
        updateSidebarVisual(tabId)
        addLog("[TAB] " .. tostring(tabId))
    end
    _G.SpookyShowTab = showTab

    for idx, tdef in ipairs(tabDefinitions) do
        local isDefault = (tdef.id == "Home")
        local btn = Instance.new("TextButton", SidebarScroll)
        btn.Name = tdef.id .. "_Btn"
        btn.Size = UDim2.new(1, -6, 0, 27)
        btn.BackgroundColor3 = isDefault and Color3.fromRGB(24, 22, 38) or Color3.fromRGB(12, 12, 17)
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.LayoutOrder = idx
        btn.ZIndex = 9
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

        local st = Instance.new("UIStroke", btn)
        st.Color = isDefault and Color3.fromRGB(120, 95, 195) or Color3.fromRGB(30, 28, 40)
        st.Thickness = isDefault and 1.2 or 1

        local ind = Instance.new("Frame", btn)
        ind.Size = isDefault and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 0, 0, 14)
        ind.Position = UDim2.new(0, 3, 0.5, -7)
        ind.BackgroundColor3 = Color3.fromRGB(160, 130, 255)
        ind.BackgroundTransparency = isDefault and 0 or 1
        ind.BorderSizePixel = 0
        Instance.new("UICorner", ind).CornerRadius = UDim.new(1, 0)

        local lbl = Instance.new("TextLabel", btn)
        lbl.Size = UDim2.new(1, -14, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = tdef.label
        lbl.TextSize = 10.5
        lbl.TextColor3 = isDefault and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 170)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 10

        NavButtons[tdef.id] = { btn = btn, st = st, ind = ind, lbl = lbl }
        btn.Activated:Connect(function()
            showTab(tdef.id)
        end)
    end

    -- ==========================================
    -- 7. NÚT NỔI THU NHỎ (MOBILE TOGGLE) & ANIMATION
    -- ==========================================
    local MobileToggle = Instance.new("ImageButton", ScreenGui)
    _G.SpookyThemedElements.MobileToggle = MobileToggle
    MobileToggle.Name = "Spooky_MobileToggle"
    MobileToggle.Size = UDim2.new(0, 52, 0, 52)
    MobileToggle.Position = UDim2.new(0, 20, 0, 80)
    MobileToggle.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
    MobileToggle.Image = "rbxassetid://124747708335361"
    MobileToggle.ClipsDescendants = true
    MobileToggle.Visible = false
    MobileToggle.ZIndex = 9999
    Instance.new("UICorner", MobileToggle).CornerRadius = UDim.new(0, 8)
    local toggleStroke = Instance.new("UIStroke", MobileToggle)
    toggleStroke.Color = Color3.fromRGB(180, 180, 200)
    toggleStroke.Thickness = 1.2

    local userMovedTogglePos = nil
    local toggleDragging, toggleDragStart, toggleStartPos, toggleMoved = false, nil, nil, false
    MobileToggle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            toggleDragging = true
            toggleMoved = false
            toggleDragStart = input.Position
            toggleStartPos = MobileToggle.Position
        end
    end)
    registerConnection(UserInputService.InputChanged:Connect(function(input)
        if toggleDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - toggleDragStart
            if delta.Magnitude > 8 then toggleMoved = true end
            if toggleStartPos then
                local newPos = UDim2.new(
                    toggleStartPos.X.Scale, toggleStartPos.X.Offset + delta.X,
                    toggleStartPos.Y.Scale, toggleStartPos.Y.Offset + delta.Y
                )
                MobileToggle.Position = newPos
                userMovedTogglePos = newPos
            end
        end
    end))
    registerConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            toggleDragging = false
            if toggleMoved then task.delay(0.15, function() toggleMoved = false end) end
        end
    end))

    local isAnimatingUI = false
    local currentUIAnimation = "Pop"
    local uiAnimDuration = 0.28
    _G.SpookySetUIAnimation = function(name, dur)
        currentUIAnimation = name or "Pop"
        if dur then uiAnimDuration = math.clamp(tonumber(dur), 0.1, 0.6) end
    end

    local function setUIVisibility(visible)
        if not isCurrentSession() then return end
        visible = visible == true
        isAnimatingUI = true
        local scale = tonumber(userCustomScale or currentBaseScale) or 0.85
        local base = lastUIPos or UDim2.new(0.5, 0, 0.5, 0)
        local duration = visible and uiAnimDuration or (uiAnimDuration * 0.75)

        MobileToggle.Visible = true
        local offset = currentUIAnimation == "SlideDown" and -80 or (currentUIAnimation == "SlideUp" and 80 or 0)
        local startPosition = base + UDim2.fromOffset(0, offset)
        local factor = currentUIAnimation == "ZoomSmooth" and 0.72 or (currentUIAnimation == "Pop" and 0.88 or (currentUIAnimation == "Bounce" and 0.80 or 1))
        local compact = scale * factor

        if visible and not MAINUIframe.Visible then
            MAINUIframe.Position = startPosition
            UIScale.Scale = compact
        end
        MAINUIframe.Visible = true

        local style = visible and (currentUIAnimation == "Pop" and Enum.EasingStyle.Back or (currentUIAnimation == "Bounce" and Enum.EasingStyle.Bounce or Enum.EasingStyle.Quint)) or Enum.EasingStyle.Quad
        local info = TweenInfo.new(duration, style, visible and Enum.EasingDirection.Out or Enum.EasingDirection.In)
        TweenService:Create(MAINUIframe, info, { Position = visible and base or startPosition }):Play()
        TweenService:Create(UIScale, info, { Scale = visible and scale or compact }):Play()

        task.delay(duration, function()
            if not isCurrentSession() or not MAINUIframe.Parent then return end
            MAINUIframe.Visible = visible
            MAINUIframe.Position = base
            UIScale.Scale = scale
            isAnimatingUI = false
            if not visible then
                MobileToggle.Position = userMovedTogglePos or UDim2.new(0, 20, 0, 80)
            end
        end)
    end

    CloseBtn.Activated:Connect(function()
        if isAnimatingUI then return end
        isAnimatingUI = true
        TweenService:Create(UIScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.02 }):Play()
        task.delay(0.22, performFullScriptShutdown)
    end)
    MinimizeBtn.Activated:Connect(function() setUIVisibility(false) end)
    MobileToggle.Activated:Connect(function()
        if not toggleMoved then setUIVisibility(not MAINUIframe.Visible) end
    end)

    registerConnection(UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe or UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == Enum.KeyCode.RightControl or input.KeyCode == Enum.KeyCode.Insert then
            setUIVisibility(not MAINUIframe.Visible)
        end
    end))

    -- ==========================================
    -- 8. HỆ THỐNG ĐỔI MÀU THEME & TÙY CHỈNH UI
    -- ==========================================
    local ThemeAccents = {
        ["White"]  = { accent = Color3.fromRGB(255, 255, 255), bright = Color3.fromRGB(235, 235, 245) },
        ["Purple"] = { accent = Color3.fromRGB(160, 130, 255), bright = Color3.fromRGB(195, 170, 255) },
        ["Red"]    = { accent = Color3.fromRGB(255, 60, 75),   bright = Color3.fromRGB(255, 115, 125) },
        ["Cyan"]   = { accent = Color3.fromRGB(0, 215, 255),   bright = Color3.fromRGB(90, 235, 255) },
        ["Green"]  = { accent = Color3.fromRGB(50, 225, 120),  bright = Color3.fromRGB(110, 255, 170) },
        ["Blue"]   = { accent = Color3.fromRGB(65, 145, 255),  bright = Color3.fromRGB(120, 180, 255) },
        ["Yellow"] = { accent = Color3.fromRGB(255, 215, 50),  bright = Color3.fromRGB(255, 235, 110) },
        ["Orange"] = { accent = Color3.fromRGB(255, 135, 30),  bright = Color3.fromRGB(255, 175, 75) },
        ["Pink"]   = { accent = Color3.fromRGB(255, 105, 180), bright = Color3.fromRGB(255, 155, 210) },
        ["Gold"]   = { accent = Color3.fromRGB(238, 190, 40),  bright = Color3.fromRGB(255, 215, 80) },
    }

    local function applyTheme(themeName)
        CurrentTheme = ThemeAccents[themeName] and themeName or "White"
        local th = ThemeAccents[CurrentTheme]
        _G.CurrentAccentColor = th.accent
        _G.CurrentAccentColorBright = th.bright

        pcall(function()
            local el = _G.SpookyThemedElements
            if el.titleBanner then el.titleBanner.ImageColor3 = th.accent end
            if el.spookyIcon then el.spookyIcon.ImageColor3 = th.accent end
            if el.spookyIconStroke then el.spookyIconStroke.Color = th.accent end
            if el.spookyFireAura then el.spookyFireAura.ImageColor3 = th.accent end
            if el.spookyAuraStroke then el.spookyAuraStroke.Color = th.accent end
            if el.spookyLbl then el.spookyLbl.TextColor3 = th.accent end
            if el.CloseBtn then el.CloseBtn.TextColor3 = th.accent end
            if el.MinimizeBtn then el.MinimizeBtn.TextColor3 = th.accent end
            if el.playerProfileStroke then el.playerProfileStroke.Color = th.accent end
            if el.MobileToggle then
                el.MobileToggle.ImageColor3 = th.accent
                local mtStk = el.MobileToggle:FindFirstChildOfClass("UIStroke")
                if mtStk then mtStk.Color = th.accent end
            end
            for _, emb in ipairs(el.AllHeaderEmblems or {}) do
                if emb and emb.Parent then emb.ImageColor3 = th.accent end
            end
            updateSidebarVisual(currentActiveTab)
            for btnName, state in pairs(FeatureStates) do
                if state then updateToggleVisual(btnName, true) end
            end
        end)
    end
    _G.ApplyTheme = applyTheme

    local themesList = { "White", "Purple", "Red", "Cyan", "Green", "Blue", "Yellow", "Orange", "Pink", "Gold" }
    _G.CycleSpookyTheme = function()
        local nextTheme = "White"
        for i, t in ipairs(themesList) do
            if t == CurrentTheme then
                nextTheme = themesList[(i % #themesList) + 1]
                break
            end
        end
        applyTheme(nextTheme)
        notifyToggle("Theme: " .. nextTheme, true)
    end

    -- Mở UI sau khi Loading xong
    local function revealSpookyUI()
        if not isCurrentSession() or not MAINUIframe.Parent then return end
        setUIVisibility(true)
        MobileToggle.Visible = true
        showTab("Home")
    end

    if _G.SpookyStartupLoaderFinished then
        revealSpookyUI()
    else
        _G.SpookyOnStartupLoaderFinished = revealSpookyUI
    end
end

-- ==========================================
-- 9. BỘ HÀM TẠO COMPONENT UI (BUILDERS)
-- ==========================================
local function makeCard(parent, titleText, h, y)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -10, 0, h)
    card.Position = UDim2.new(0, 5, 0, y)
    card.BackgroundColor3 = Color3.fromRGB(11, 11, 16)
    card.BorderSizePixel = 0
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

    local cardGrad = Instance.new("UIGradient", card)
    cardGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 16, 24)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 15))
    })
    cardGrad.Rotation = 90

    local cStroke = Instance.new("UIStroke", card)
    cStroke.Color = Color3.fromRGB(38, 36, 52)
    cStroke.Thickness = 1.1
    table.insert(AllCardFrames, card)

    local cardTop = Instance.new("Frame", card)
    cardTop.Size = UDim2.new(1, 0, 0, 22)
    cardTop.BackgroundTransparency = 1

    local spookyHeaderIcon = Instance.new("ImageLabel", cardTop)
    spookyHeaderIcon.Size = UDim2.new(0, 13, 0, 13)
    spookyHeaderIcon.Position = UDim2.new(0, 8, 0.5, -6.5)
    spookyHeaderIcon.BackgroundTransparency = 1
    spookyHeaderIcon.Image = "rbxassetid://124747708335361"
    spookyHeaderIcon.ImageColor3 = Color3.fromRGB(200, 210, 235)
    spookyHeaderIcon.ZIndex = 3
    Instance.new("UICorner", spookyHeaderIcon).CornerRadius = UDim.new(1, 0)
    table.insert(_G.SpookyThemedElements.AllHeaderEmblems, spookyHeaderIcon)

    local hdr = Instance.new("TextLabel", cardTop)
    hdr.Size = UDim2.new(1, -26, 1, 0)
    hdr.Position = UDim2.new(0, 25, 0, 0)
    hdr.BackgroundTransparency = 1
    hdr.Font = Enum.Font.GothamBold
    hdr.Text = titleText
    hdr.TextSize = 11
    hdr.TextColor3 = Color3.fromRGB(240, 240, 252)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    hdr.ZIndex = 3

    local hairline = Instance.new("Frame", card)
    hairline.Size = UDim2.new(1, -16, 0, 1)
    hairline.Position = UDim2.new(0, 8, 0, 22)
    hairline.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
    hairline.BorderSizePixel = 0

    return card
end

local function createToggleButton(parent, featureKey, labelText, size, pos, onToggleCallback)
    local btn = Instance.new("TextButton")
    btn.Name = featureKey
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
    btn.Text = ""
    btn.AutoButtonColor = true
    btn.Parent = parent
    btn.ClipsDescendants = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

    local btnStk = Instance.new("UIStroke", btn)
    btnStk.Color = Color3.fromRGB(36, 36, 42)
    btnStk.Thickness = 1.2

    local txtLbl = Instance.new("TextLabel", btn)
    txtLbl.Size = UDim2.new(1, -38, 1, 0)
    txtLbl.Position = UDim2.new(0, 8, 0, 0)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Font = Enum.Font.GothamBold
    txtLbl.Text = labelText
    txtLbl.TextXAlignment = Enum.TextXAlignment.Left
    txtLbl.TextSize = 11
    txtLbl.TextColor3 = Color3.fromRGB(200, 200, 215)
    txtLbl.TextTruncate = Enum.TextTruncate.AtEnd
    txtLbl.ZIndex = 3

    local switchPill = Instance.new("Frame", btn)
    switchPill.Size = UDim2.new(0, 24, 0, 13)
    switchPill.Position = UDim2.new(1, -28, 0.5, -6.5)
    switchPill.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
    switchPill.BorderSizePixel = 0
    switchPill.ZIndex = 3
    Instance.new("UICorner", switchPill).CornerRadius = UDim.new(1, 0)

    local pillStk = Instance.new("UIStroke", switchPill)
    pillStk.Color = Color3.fromRGB(48, 48, 62)
    pillStk.Thickness = 1

    local switchKnob = Instance.new("Frame", switchPill)
    switchKnob.Size = UDim2.new(0, 9, 0, 9)
    switchKnob.Position = UDim2.new(0, 2, 0.5, -4.5)
    switchKnob.BackgroundColor3 = Color3.fromRGB(80, 80, 95)
    switchKnob.BorderSizePixel = 0
    switchKnob.ZIndex = 4
    Instance.new("UICorner", switchKnob).CornerRadius = UDim.new(1, 0)

    local copyData = {
        btn = btn, txtLbl = txtLbl, btnStk = btnStk,
        switchPill = switchPill, pillStk = pillStk, switchKnob = switchKnob,
        text = labelText
    }
    ToggleButtons[featureKey] = copyData
    Spooky.ToggleCopies[featureKey] = Spooky.ToggleCopies[featureKey] or {}
    table.insert(Spooky.ToggleCopies[featureKey], copyData)

    if onToggleCallback then
        FeatureCallbacks[featureKey] = onToggleCallback
    end
    if FeatureStates[featureKey] == nil then FeatureStates[featureKey] = false end
    updateToggleVisual(featureKey, FeatureStates[featureKey])

    btn.Activated:Connect(function()
        toggleFeature(featureKey)
    end)
    return btn
end

local function createActionButton(parent, labelText, size, pos, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    btn.Text = ""
    btn.AutoButtonColor = true
    btn.Parent = parent
    btn.ClipsDescendants = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

    local aStk = Instance.new("UIStroke", btn)
    aStk.Color = Color3.fromRGB(45, 45, 58)
    aStk.Thickness = 1

    local txtLbl = Instance.new("TextLabel", btn)
    txtLbl.Size = UDim2.new(1, -10, 1, 0)
    txtLbl.Position = UDim2.new(0, 5, 0, 0)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Font = Enum.Font.GothamBold
    txtLbl.Text = labelText
    txtLbl.TextSize = 11
    txtLbl.TextColor3 = Color3.fromRGB(235, 235, 245)
    txtLbl.ZIndex = 3

    btn.MouseEnter:Connect(function()
        local curAccent = _G.CurrentAccentColor or Color3.fromRGB(65, 145, 255)
        TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(25, 26, 36) }):Play()
        TweenService:Create(aStk, TweenInfo.new(0.12), { Color = curAccent }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(20, 20, 26) }):Play()
        TweenService:Create(aStk, TweenInfo.new(0.12), { Color = Color3.fromRGB(45, 45, 58) }):Play()
    end)
    if onClick then
        btn.Activated:Connect(onClick)
    end
    return btn
end

local function createSlider(parent, labelText, minV, maxV, defV, isFloat, step, suffix, callback, pos)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -12, 0, 38)
    frame.Position = pos or UDim2.new(0, 6, 0, 26)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local titleLbl = Instance.new("TextLabel", frame)
    titleLbl.Size = UDim2.new(0.65, 0, 0, 16)
    titleLbl.Position = UDim2.new(0, 4, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = labelText
    titleLbl.TextSize = 11
    titleLbl.TextColor3 = Color3.fromRGB(210, 210, 225)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left

    local sfx = suffix or ""
    local valLbl = Instance.new("TextLabel", frame)
    valLbl.Size = UDim2.new(0.35, -4, 0, 16)
    valLbl.Position = UDim2.new(0.65, 0, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.Text = isFloat and string.format("%.2f%s", defV, sfx) or string.format("%d%s", math.floor(defV), sfx)
    valLbl.TextSize = 11
    valLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    valLbl.TextXAlignment = Enum.TextXAlignment.Right

    local track = Instance.new("Frame", frame)
    track.Size = UDim2.new(1, -8, 0, 6)
    track.Position = UDim2.new(0, 4, 0, 24)
    track.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
    track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local trStk = Instance.new("UIStroke", track)
    trStk.Color = Color3.fromRGB(42, 42, 55)
    trStk.Thickness = 1

    local fill = Instance.new("Frame", track)
    local curPct = math.clamp((defV - minV) / (maxV - minV), 0, 1)
    fill.Size = UDim2.new(curPct, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(195, 205, 230)
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("ImageButton", track)
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(curPct, -9, 0.5, -9)
    knob.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
    knob.Image = "rbxassetid://124747708335361"
    knob.BorderSizePixel = 0
    knob.ZIndex = 5
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local knStk = Instance.new("UIStroke", knob)
    knStk.Color = Color3.fromRGB(240, 240, 255)
    knStk.Thickness = 1.5

    local isDragging = false
    local function updateValue(inputX)
        local absPos = track.AbsolutePosition.X
        local absSize = track.AbsoluteSize.X
        if absSize <= 0 then return end
        local pct = math.clamp((inputX - absPos) / absSize, 0, 1)
        local rawVal = minV + pct * (maxV - minV)
        if step and step > 0 then
            rawVal = math.floor(rawVal / step + 0.5) * step
        end
        rawVal = math.clamp(rawVal, minV, maxV)
        pct = (rawVal - minV) / (maxV - minV)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -9, 0.5, -9)
        valLbl.Text = isFloat and string.format("%.2f%s", rawVal, sfx) or string.format("%d%s", math.floor(rawVal), sfx)
        if callback then callback(rawVal) end
    end

    knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            updateValue(input.Position.X)
        end
    end)
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            updateValue(input.Position.X)
        end
    end)
    registerConnection(UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateValue(input.Position.X)
        end
    end))
    registerConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end))

    return frame
end

local function createCycleButton(parent, prefixText, choices, defaultIdx, size, pos, onChange)
    local currentIdx = defaultIdx or 1
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
    btn.Text = ""
    btn.AutoButtonColor = true
    btn.Parent = parent
    btn.ClipsDescendants = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

    local cStk = Instance.new("UIStroke", btn)
    cStk.Color = Color3.fromRGB(42, 42, 54)
    cStk.Thickness = 1

    local txtLbl = Instance.new("TextLabel", btn)
    txtLbl.Size = UDim2.new(1, -26, 1, 0)
    txtLbl.Position = UDim2.new(0, 8, 0, 0)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Font = Enum.Font.GothamBold
    txtLbl.Text = string.format("%s: %s", prefixText, tostring(choices[currentIdx]))
    txtLbl.TextSize = 11
    txtLbl.TextColor3 = Color3.fromRGB(225, 225, 240)
    txtLbl.TextXAlignment = Enum.TextXAlignment.Left
    txtLbl.TextTruncate = Enum.TextTruncate.AtEnd
    txtLbl.ZIndex = 3

    local arrowLbl = Instance.new("TextLabel", btn)
    arrowLbl.Size = UDim2.new(0, 16, 1, 0)
    arrowLbl.Position = UDim2.new(1, -18, 0, 0)
    arrowLbl.BackgroundTransparency = 1
    arrowLbl.Font = Enum.Font.GothamBold
    arrowLbl.Text = "v"
    arrowLbl.TextSize = 8.5
    arrowLbl.TextColor3 = Color3.fromRGB(130, 135, 155)
    arrowLbl.ZIndex = 3

    btn.Activated:Connect(function()
        currentIdx = (currentIdx % #choices) + 1
        local choice = choices[currentIdx]
        txtLbl.Text = string.format("%s: %s", prefixText, tostring(choice))
        if onChange then onChange(choice, currentIdx) end
    end)
    return btn
end

-- ==========================================
-- 10. MODULE LOGIC & CÁC TAB CHỨC NĂNG HOÀN CHỈNH
-- ==========================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser       = game:GetService("VirtualUser")
local TeleportService   = game:GetService("TeleportService")

local StudioConfig = {
    Weapon      = "Melee",
    MoveSpeed   = 280,
    HoverHeight = 25,
    AttackRange = 85,
    JumpPower   = 50,
    WalkSpeed   = 16,
    FlySpeed    = 60,
    StatTarget  = "Melee",
    Waypoint    = "",
}

-- ==========================================
-- HỆ THỐNG AUTO FARM LEVEL V4 (CHỐNG ĐẨY BAY LẠC - TÁCH BẠCH ĐƯỜNG BAY & VỊ TRÍ ĐÁNH)
-- ==========================================
local CurrentSea = 1
if game.PlaceId == 4442272183 then
    CurrentSea = 2
elseif game.PlaceId == 7449423635 then
    CurrentSea = 3
end

-- Cập nhật hiển thị Level & Sea lên thẻ STATUS ở trang Home
task.spawn(function()
    pcall(function()
        local data = LocalPlayer:WaitForChild("Data", 5)
        local lvlObj = data and data:WaitForChild("Level", 5)
        local lvlLbl = _G.SpookyThemedElements and _G.SpookyThemedElements.playerLevelLbl
        if lvlObj and lvlLbl then
            local function refreshLvl()
                lvlLbl.Text = string.format("Lv.%d (Sea %d)", lvlObj.Value, CurrentSea)
            end
            refreshLvl()
            registerConnection(lvlObj:GetPropertyChangedSignal("Value"):Connect(refreshLvl))
        end
    end)
end)

-- ------------------------------------------
-- 1. BỘ ĐIỀU KHIỂN DI CHUYỂN TWEEN PHẲNG (CHỐNG ĐẨY BAY LẠC)
-- ------------------------------------------
local activeFarmTween = nil
local currentTweenGoal = nil
local isFlightJumpHeld = false

local function clearPilot()
    if activeFarmTween then
        pcall(function() activeFarmTween:Cancel() end)
        activeFarmTween = nil
    end
    currentTweenDest = nil
    currentTweenGoal = nil

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hrp then
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
        local bv = hrp:FindFirstChild("SpookyPilotBV")
        if bv then bv:Destroy() end
    end
    if hum and not FeatureStates["Flight"] then
        hum.PlatformStand = false
    end
end

local function ensureStabilizer(hrp)
    if not hrp then return end
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
    local bv = hrp:FindFirstChild("SpookyPilotBV")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "SpookyPilotBV"
        bv.MaxForce = Vector3.new(100000, 100000, 100000)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
    else
        bv.Velocity = Vector3.zero
    end
end

-- Bay 3 pha chuẩn: (1) Nâng thẳng lên độ cao hành trình -> (2) Bay ngang theo mặt phẳng XZ -> (3) Hạ thẳng xuống mục tiêu
local function setPilotTarget(pos, usePhasedFlight)
    if typeof(pos) == "CFrame" then
        pos = pos.Position
    end
    if not pos then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    ensureStabilizer(hrp)

    local cur = hrp.Position
    local dist = (cur - pos).Magnitude

    if dist <= 18 then
        if activeFarmTween then
            pcall(function() activeFarmTween:Cancel() end)
            activeFarmTween = nil
        end
        currentTweenGoal = nil
        hrp.CFrame = CFrame.new(pos)
        return
    end

    local waypoint = pos
    if usePhasedFlight ~= false and pos.Y > -500 then
        local cruiseY = math.max(pos.Y + 35, 120)
        local xzDelta = Vector3.new(pos.X - cur.X, 0, pos.Z - cur.Z)
        local xzDist = xzDelta.Magnitude

        if xzDist > 45 then
            -- Pha 1: Đang bay ngang -> giữ ở độ cao hành trình cruiseY để không va núi/đảo
            if math.abs(cur.Y - cruiseY) > 14 then
                waypoint = Vector3.new(cur.X, cruiseY, cur.Z)
            else
                waypoint = Vector3.new(pos.X, cruiseY, pos.Z)
            end
        else
            -- Pha 3: Đã nằm ngay phía trên đầu mục tiêu (trong vòng 45 studs theo mặt phẳng XZ) -> hạ thẳng xuống vị trí đánh
            waypoint = pos
        end
    end

    if activeFarmTween and activeFarmTween.PlaybackState == Enum.PlaybackState.Playing and currentTweenGoal then
        if (currentTweenGoal - waypoint).Magnitude <= 14 then
            return
        end
    end

    if activeFarmTween then
        pcall(function() activeFarmTween:Cancel() end)
        activeFarmTween = nil
    end

    currentTweenGoal = waypoint
    local segDist = math.max(1, (cur - waypoint).Magnitude)
    local speed = math.clamp(StudioConfig.MoveSpeed or 260, 80, 360)
    local duration = math.max(0.08, segDist / speed)

    activeFarmTween = TweenService:Create(
        hrp,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = CFrame.new(waypoint) }
    )
    activeFarmTween:Play()
end

-- ------------------------------------------
-- 2. DỮ LIỆU NHIỆM VỤ + TỰ ĐỘNG ĐO TỌA ĐỘ THẬT TRONG GAME
-- ------------------------------------------
local QuestTable = {
    [1] = {
        { min = 1,   max = 9,   mob = "Bandit",              qName = "BanditQuest1",     qLv = 1, npcName = "Bandit Quest Giver",     npcPos = Vector3.new(1059.37, 16.45, 1549.02),    mobPos = Vector3.new(1145.00, 17.00, 1634.00) },
        { min = 10,  max = 14,  mob = "Monkey",              qName = "JungleQuest",      qLv = 1, npcName = "Adventurer",             npcPos = Vector3.new(-1598.09, 36.85, 153.39),    mobPos = Vector3.new(-1448.14, 67.85, 11.46) },
        { min = 15,  max = 29,  mob = "Gorilla",             qName = "JungleQuest",      qLv = 2, npcName = "Adventurer",             npcPos = Vector3.new(-1598.09, 36.85, 153.39),    mobPos = Vector3.new(-1129.88, 40.46, -525.42) },
        { min = 30,  max = 39,  mob = "Pirate",              qName = "BuggyQuest1",      qLv = 1, npcName = "Pirate Adventurer",      npcPos = Vector3.new(-1141.07, 4.75, 3831.55),    mobPos = Vector3.new(-1103.51, 13.75, 3896.09) },
        { min = 40,  max = 59,  mob = "Brute",               qName = "BuggyQuest1",      qLv = 2, npcName = "Pirate Adventurer",      npcPos = Vector3.new(-1141.07, 4.75, 3831.55),    mobPos = Vector3.new(-1140.08, 14.81, 4322.92) },
        { min = 60,  max = 74,  mob = "Desert Bandit",       qName = "DesertQuest",      qLv = 1, npcName = "Desert Adventurer",      npcPos = Vector3.new(894.49, 6.44, 4392.43),      mobPos = Vector3.new(924.80, 6.45, 4481.59) },
        { min = 75,  max = 89,  mob = "Desert Officer",      qName = "DesertQuest",      qLv = 2, npcName = "Desert Adventurer",      npcPos = Vector3.new(894.49, 6.44, 4392.43),      mobPos = Vector3.new(1608.28, 8.61, 4371.01) },
        { min = 90,  max = 99,  mob = "Snow Bandit",         qName = "SnowQuest",        qLv = 1, npcName = "Villager",               npcPos = Vector3.new(1389.74, 87.27, -1298.91),   mobPos = Vector3.new(1354.35, 87.27, -1393.95) },
        { min = 100, max = 119, mob = "Snowman",             qName = "SnowQuest",        qLv = 2, npcName = "Villager",               npcPos = Vector3.new(1389.74, 87.27, -1298.91),   mobPos = Vector3.new(1201.64, 144.58, -1550.07) },
        { min = 120, max = 149, mob = "Chief Petty Officer", qName = "MarineQuest2",     qLv = 1, npcName = "Marine",                 npcPos = Vector3.new(-5039.59, 28.65, 4324.68),   mobPos = Vector3.new(-4881.23, 22.65, 4273.75) },
        { min = 150, max = 174, mob = "Sky Bandit",          qName = "SkyQuest",         qLv = 1, npcName = "Sky Adventurer",         npcPos = Vector3.new(-4839.53, 717.67, -2619.44), mobPos = Vector3.new(-4953.21, 295.74, -2899.23) },
        { min = 175, max = 189, mob = "Dark Master",         qName = "SkyQuest",         qLv = 2, npcName = "Sky Adventurer",         npcPos = Vector3.new(-4839.53, 717.67, -2619.44), mobPos = Vector3.new(-5259.84, 391.40, -2229.04) },
        { min = 190, max = 209, mob = "Prisoner",            qName = "PrisonerQuest",    qLv = 1, npcName = "Jail Keeper",            npcPos = Vector3.new(5308.93, 1.66, 475.12),      mobPos = Vector3.new(5098.97, -0.32, 474.24) },
        { min = 210, max = 249, mob = "Dangerous Prisoner",  qName = "PrisonerQuest",    qLv = 2, npcName = "Jail Keeper",            npcPos = Vector3.new(5308.93, 1.66, 475.12),      mobPos = Vector3.new(5654.56, 15.63, 866.30) },
        { min = 250, max = 274, mob = "Toga Warrior",        qName = "ColosseumQuest",   qLv = 1, npcName = "Colosseum Quest Giver",  npcPos = Vector3.new(-1580.05, 7.39, -2986.48),   mobPos = Vector3.new(-1820.21, 51.68, -2740.67) },
        { min = 275, max = 299, mob = "Gladiator",           qName = "ColosseumQuest",   qLv = 2, npcName = "Colosseum Quest Giver",  npcPos = Vector3.new(-1580.05, 7.39, -2986.48),   mobPos = Vector3.new(-1292.84, 56.38, -3339.03) },
        { min = 300, max = 324, mob = "Military Soldier",    qName = "MagmaQuest",       qLv = 1, npcName = "The Mayor",              npcPos = Vector3.new(-5313.37, 12.26, 8515.29),   mobPos = Vector3.new(-5411.16, 11.08, 8454.29) },
        { min = 325, max = 374, mob = "Military Spy",        qName = "MagmaQuest",       qLv = 2, npcName = "The Mayor",              npcPos = Vector3.new(-5313.37, 12.26, 8515.29),   mobPos = Vector3.new(-5802.87, 86.26, 8828.86) },
        { min = 375, max = 399, mob = "Fishman Warrior",     qName = "FishmanQuest",     qLv = 1, npcName = "King Neptune",           npcPos = Vector3.new(61122.65, 18.50, 1569.40),   mobPos = Vector3.new(60878.30, 18.48, 1543.76) },
        { min = 400, max = 449, mob = "Fishman Commando",    qName = "FishmanQuest",     qLv = 2, npcName = "King Neptune",           npcPos = Vector3.new(61122.65, 18.50, 1569.40),   mobPos = Vector3.new(61922.63, 18.48, 1493.93) },
        { min = 450, max = 474, mob = "God's Guard",         qName = "SkyExp1Quest",     qLv = 1, npcName = "Mole",                   npcPos = Vector3.new(-4721.89, 845.30, -1953.85), mobPos = Vector3.new(-4710.04, 845.28, -1927.31) },
        { min = 475, max = 524, mob = "Shanda",              qName = "SkyExp1Quest",     qLv = 2, npcName = "Mole",                   npcPos = Vector3.new(-7859.10, 5544.19, -381.48), mobPos = Vector3.new(-7678.49, 5566.40, -497.22) },
        { min = 525, max = 549, mob = "Royal Squad",         qName = "SkyExp2Quest",     qLv = 1, npcName = "Sky Quest Giver 2",      npcPos = Vector3.new(-7906.82, 5635.99, -1411.99),mobPos = Vector3.new(-7624.25, 5658.13, -1467.35) },
        { min = 550, max = 624, mob = "Royal Soldier",       qName = "SkyExp2Quest",     qLv = 2, npcName = "Sky Quest Giver 2",      npcPos = Vector3.new(-7906.82, 5635.99, -1411.99),mobPos = Vector3.new(-7836.75, 5645.66, -1790.62) },
        { min = 625, max = 649, mob = "Galley Pirate",       qName = "FountainQuest",    qLv = 1, npcName = "Freezeburg Quest Giver", npcPos = Vector3.new(5259.82, 38.50, 4050.03),    mobPos = Vector3.new(5551.02, 78.90, 3930.41) },
        { min = 650, max = 9999,mob = "Galley Captain",      qName = "FountainQuest",    qLv = 2, npcName = "Freezeburg Quest Giver", npcPos = Vector3.new(5259.82, 38.50, 4050.03),    mobPos = Vector3.new(5441.95, 78.90, 4950.09) },
    },
    [2] = {
        { min = 700,  max = 724,  mob = "Raider",            qName = "Area1Quest",        qLv = 1, npcName = "Area 1 Quest Giver",     npcPos = Vector3.new(-429.54, 73.00, 1836.00),    mobPos = Vector3.new(-728.33, 52.78, 2345.77) },
        { min = 725,  max = 774,  mob = "Mercenary",         qName = "Area1Quest",        qLv = 2, npcName = "Area 1 Quest Giver",     npcPos = Vector3.new(-429.54, 73.00, 1836.00),    mobPos = Vector3.new(-1004.32, 80.16, 1424.62) },
        { min = 775,  max = 799,  mob = "Swan Pirate",       qName = "Area2Quest",        qLv = 1, npcName = "Area 2 Quest Giver",     npcPos = Vector3.new(638.44, 73.14, 918.00),      mobPos = Vector3.new(1068.66, 137.61, 1322.11) },
        { min = 800,  max = 874,  mob = "Factory Staff",     qName = "Area2Quest",        qLv = 2, npcName = "Area 2 Quest Giver",     npcPos = Vector3.new(638.44, 73.14, 918.00),      mobPos = Vector3.new(73.08, 81.86, -27.47) },
        { min = 875,  max = 899,  mob = "Marine Lieutenant", qName = "MarineQuest3",      qLv = 1, npcName = "Marine Quest Giver",     npcPos = Vector3.new(-2440.80, 73.04, -3216.00),  mobPos = Vector3.new(-2821.37, 75.90, -3070.09) },
        { min = 900,  max = 949,  mob = "Marine Captain",    qName = "MarineQuest3",      qLv = 2, npcName = "Marine Quest Giver",     npcPos = Vector3.new(-2440.80, 73.04, -3216.00),  mobPos = Vector3.new(-1861.23, 80.18, -3254.70) },
        { min = 950,  max = 974,  mob = "Zombie",            qName = "ZombieQuest",       qLv = 1, npcName = "Graveyard Quest Giver",  npcPos = Vector3.new(-5497.06, 47.59, -795.24),   mobPos = Vector3.new(-5657.78, 78.97, -928.69) },
        { min = 975,  max = 999,  mob = "Vampire",           qName = "ZombieQuest",       qLv = 2, npcName = "Graveyard Quest Giver",  npcPos = Vector3.new(-5497.06, 47.59, -795.24),   mobPos = Vector3.new(-6037.67, 32.18, -1340.66) },
        { min = 1000, max = 1049, mob = "Snow Trooper",      qName = "SnowMountainQuest", qLv = 1, npcName = "Snow Quest Giver",       npcPos = Vector3.new(609.86, 401.45, -5372.26),   mobPos = Vector3.new(549.15, 427.39, -5563.70) },
        { min = 1050, max = 1099, mob = "Winter Warrior",    qName = "SnowMountainQuest", qLv = 2, npcName = "Snow Quest Giver",       npcPos = Vector3.new(609.86, 401.45, -5372.26),   mobPos = Vector3.new(1142.75, 475.64, -5199.42) },
        { min = 1100, max = 1124, mob = "Lab Subordinate",   qName = "IceSideQuest",      qLv = 1, npcName = "Ice Quest Giver",        npcPos = Vector3.new(-6064.07, 15.24, -4902.98),  mobPos = Vector3.new(-5707.47, 15.95, -4513.39) },
        { min = 1125, max = 1174, mob = "Horned Warrior",    qName = "IceSideQuest",      qLv = 2, npcName = "Ice Quest Giver",        npcPos = Vector3.new(-6064.07, 15.24, -4902.98),  mobPos = Vector3.new(-6341.37, 15.95, -5723.16) },
        { min = 1175, max = 1199, mob = "Magma Ninja",       qName = "FireSideQuest",     qLv = 1, npcName = "Fire Quest Giver",       npcPos = Vector3.new(-5428.03, 15.06, -5299.43),  mobPos = Vector3.new(-5449.67, 76.66, -5808.20) },
        { min = 1200, max = 1249, mob = "Lava Pirate",       qName = "FireSideQuest",     qLv = 2, npcName = "Fire Quest Giver",       npcPos = Vector3.new(-5428.03, 15.06, -5299.43),  mobPos = Vector3.new(-5213.33, 49.74, -4701.45) },
        { min = 1250, max = 1274, mob = "Ship Deckhand",     qName = "ShipQuest1",        qLv = 1, npcName = "Rear Admiral",           npcPos = Vector3.new(1037.80, 125.09, 32911.60),  mobPos = Vector3.new(1212.01, 150.79, 33059.25) },
        { min = 1275, max = 1299, mob = "Ship Engineer",     qName = "ShipQuest1",        qLv = 2, npcName = "Rear Admiral",           npcPos = Vector3.new(1037.80, 125.09, 32911.60),  mobPos = Vector3.new(919.48, 43.54, 32779.97) },
        { min = 1300, max = 1324, mob = "Ship Steward",      qName = "ShipQuest2",        qLv = 1, npcName = "High-rank Officer",      npcPos = Vector3.new(968.81, 125.09, 33244.13),   mobPos = Vector3.new(919.44, 129.56, 33436.04) },
        { min = 1325, max = 1349, mob = "Ship Officer",      qName = "ShipQuest2",        qLv = 2, npcName = "High-rank Officer",      npcPos = Vector3.new(968.81, 125.09, 33244.13),   mobPos = Vector3.new(1036.02, 181.44, 33315.73) },
        { min = 1350, max = 1374, mob = "Arctic Warrior",    qName = "FrostQuest",        qLv = 1, npcName = "Frost Quest Giver",      npcPos = Vector3.new(5667.66, 26.80, -6486.09),   mobPos = Vector3.new(5966.25, 77.47, -6248.40) },
        { min = 1375, max = 1424, mob = "Snow Lurker",       qName = "FrostQuest",        qLv = 2, npcName = "Frost Quest Giver",      npcPos = Vector3.new(5667.66, 26.80, -6486.09),   mobPos = Vector3.new(5407.07, 69.19, -6880.88) },
        { min = 1425, max = 1449, mob = "Sea Soldier",       qName = "ForgottenQuest",    qLv = 1, npcName = "Forgotten Quest Giver",  npcPos = Vector3.new(-3054.44, 236.87, -10142.82),mobPos = Vector3.new(-3028.22, 64.67, -9775.43) },
        { min = 1450, max = 9999, mob = "Water Fighter",     qName = "ForgottenQuest",    qLv = 2, npcName = "Forgotten Quest Giver",  npcPos = Vector3.new(-3054.44, 236.87, -10142.82),mobPos = Vector3.new(-3262.00, 298.69, -10552.52) },
    },
    [3] = {
        { min = 1500, max = 1524, mob = "Pirate Millionaire",    qName = "PiratePortQuest",     qLv = 1, npcName = "Pirate Port Quest Giver",      npcPos = Vector3.new(-290.07, 42.90, 5581.59),    mobPos = Vector3.new(-245.99, 47.31, 5584.10) },
        { min = 1525, max = 1574, mob = "Pistol Billionaire",    qName = "PiratePortQuest",     qLv = 2, npcName = "Pirate Port Quest Giver",      npcPos = Vector3.new(-290.07, 42.90, 5581.59),    mobPos = Vector3.new(-187.33, 86.24, 6013.51) },
        { min = 1575, max = 1599, mob = "Dragon Crew Warrior",   qName = "AmazonQuest",         qLv = 1, npcName = "Dragon Crew Quest Giver",      npcPos = Vector3.new(5832.84, 51.68, -1101.52),   mobPos = Vector3.new(6141.14, 51.35, -1340.74) },
        { min = 1600, max = 1624, mob = "Dragon Crew Archer",    qName = "AmazonQuest",         qLv = 2, npcName = "Dragon Crew Quest Giver",      npcPos = Vector3.new(5832.84, 51.68, -1101.52),   mobPos = Vector3.new(6616.42, 441.77, 446.05) },
        { min = 1625, max = 1649, mob = "Hydra Enforcer",        qName = "AmazonQuest2",        qLv = 1, npcName = "Hydra Town Quest Giver",       npcPos = Vector3.new(5446.88, 601.63, 749.46),    mobPos = Vector3.new(4685.26, 735.81, 815.34) },
        { min = 1650, max = 1699, mob = "Venomous Assailant",    qName = "AmazonQuest2",        qLv = 2, npcName = "Hydra Town Quest Giver",       npcPos = Vector3.new(5446.88, 601.63, 749.46),    mobPos = Vector3.new(4729.09, 590.44, -36.98) },
        { min = 1700, max = 1724, mob = "Marine Commodore",      qName = "MarineTreeIsland",    qLv = 1, npcName = "Marine Tree Quest Giver",      npcPos = Vector3.new(2180.54, 27.82, -6741.55),   mobPos = Vector3.new(2286.01, 73.13, -7159.80) },
        { min = 1725, max = 1774, mob = "Marine Rear Admiral",   qName = "MarineTreeIsland",    qLv = 2, npcName = "Marine Tree Quest Giver",      npcPos = Vector3.new(2180.54, 27.82, -6741.55),   mobPos = Vector3.new(3656.77, 160.52, -7001.60) },
        { min = 1775, max = 1799, mob = "Fishman Raider",        qName = "DeepForestIsland3",   qLv = 1, npcName = "Deep Forest Quest Giver",      npcPos = Vector3.new(-10581.66, 330.87, -8761.19),mobPos = Vector3.new(-10407.53, 331.76, -8368.52) },
        { min = 1800, max = 1824, mob = "Fishman Captain",       qName = "DeepForestIsland3",   qLv = 2, npcName = "Deep Forest Quest Giver",      npcPos = Vector3.new(-10581.66, 330.87, -8761.19),mobPos = Vector3.new(-10994.70, 332.00, -8940.31) },
        { min = 1825, max = 1849, mob = "Forest Pirate",         qName = "DeepForestIsland",    qLv = 1, npcName = "Turtle Adventure Quest Giver", npcPos = Vector3.new(-13234.04, 331.49, -7625.40),mobPos = Vector3.new(-13274.48, 332.38, -7769.58) },
        { min = 1850, max = 1899, mob = "Mythological Pirate",   qName = "DeepForestIsland",    qLv = 2, npcName = "Turtle Adventure Quest Giver", npcPos = Vector3.new(-13234.04, 331.49, -7625.40),mobPos = Vector3.new(-13680.61, 501.08, -6991.19) },
        { min = 1900, max = 1924, mob = "Jungle Pirate",         qName = "DeepForestIsland2",   qLv = 1, npcName = "Muskets Quest Giver",          npcPos = Vector3.new(-12680.38, 389.97, -9902.02),mobPos = Vector3.new(-12256.16, 331.74, -10485.84) },
        { min = 1925, max = 1974, mob = "Musketeer Pirate",      qName = "DeepForestIsland2",   qLv = 2, npcName = "Muskets Quest Giver",          npcPos = Vector3.new(-12680.38, 389.97, -9902.02),mobPos = Vector3.new(-13457.90, 391.55, -9859.18) },
        { min = 1975, max = 1999, mob = "Reborn Skeleton",       qName = "HauntedQuest1",       qLv = 1, npcName = "Haunted Castle Quest Giver 1", npcPos = Vector3.new(-9479.22, 141.22, 5566.09),  mobPos = Vector3.new(-8763.72, 165.72, 6159.86) },
        { min = 2000, max = 2024, mob = "Living Zombie",         qName = "HauntedQuest1",       qLv = 2, npcName = "Haunted Castle Quest Giver 1", npcPos = Vector3.new(-9479.22, 141.22, 5566.09),  mobPos = Vector3.new(-10144.13, 138.63, 5838.09) },
        { min = 2025, max = 2049, mob = "Demonic Soul",          qName = "HauntedQuest2",       qLv = 1, npcName = "Haunted Castle Quest Giver 2", npcPos = Vector3.new(-9516.99, 172.02, 6078.47),  mobPos = Vector3.new(-9505.87, 172.10, 6158.99) },
        { min = 2050, max = 2074, mob = "Posessed Mummy",       qName = "HauntedQuest2",       qLv = 2, npcName = "Haunted Castle Quest Giver 2", npcPos = Vector3.new(-9516.99, 172.02, 6078.47),  mobPos = Vector3.new(-9582.02, 6.25, 6205.48) },
        { min = 2075, max = 2099, mob = "Peanut Scout",          qName = "NutsIslandQuest",     qLv = 1, npcName = "Peanut Quest Giver",           npcPos = Vector3.new(-2104.39, 38.10, -10194.22), mobPos = Vector3.new(-2143.24, 47.72, -10029.99) },
        { min = 2100, max = 2124, mob = "Peanut President",      qName = "NutsIslandQuest",     qLv = 2, npcName = "Peanut Quest Giver",           npcPos = Vector3.new(-2104.39, 38.10, -10194.22), mobPos = Vector3.new(-1859.35, 38.10, -10422.43) },
        { min = 2125, max = 2149, mob = "Ice Cream Chef",        qName = "IceCreamIslandQuest", qLv = 1, npcName = "Ice Cream Quest Giver",        npcPos = Vector3.new(-820.65, 65.82, -10965.80),  mobPos = Vector3.new(-872.25, 65.82, -10919.96) },
        { min = 2150, max = 2199, mob = "Ice Cream Commander",   qName = "IceCreamIslandQuest", qLv = 2, npcName = "Ice Cream Quest Giver",        npcPos = Vector3.new(-820.65, 65.82, -10965.80),  mobPos = Vector3.new(-558.06, 112.05, -11290.77) },
        { min = 2200, max = 2224, mob = "Cookie Crafter",        qName = "CakeQuest1",          qLv = 1, npcName = "Cake Quest Giver 1",           npcPos = Vector3.new(-2021.32, 37.80, -12028.73), mobPos = Vector3.new(-2374.14, 37.80, -12125.31) },
        { min = 2225, max = 2249, mob = "Cake Guard",            qName = "CakeQuest1",          qLv = 2, npcName = "Cake Quest Giver 1",           npcPos = Vector3.new(-2021.32, 37.80, -12028.73), mobPos = Vector3.new(-1598.31, 43.77, -12244.58) },
        { min = 2250, max = 2274, mob = "Baking Staff",          qName = "CakeQuest2",          qLv = 1, npcName = "Cake Quest Giver 2",           npcPos = Vector3.new(-1927.92, 37.80, -12842.54), mobPos = Vector3.new(-1887.81, 77.62, -12998.35) },
        { min = 2275, max = 2299, mob = "Head Baker",            qName = "CakeQuest2",          qLv = 2, npcName = "Cake Quest Giver 2",           npcPos = Vector3.new(-1927.92, 37.80, -12842.54), mobPos = Vector3.new(-2216.19, 82.88, -12869.29) },
        { min = 2300, max = 2324, mob = "Cocoa Warrior",         qName = "ChocQuest1",          qLv = 1, npcName = "Chocolate Quest Giver 1",      npcPos = Vector3.new(233.23, 29.88, -12201.23),   mobPos = Vector3.new(-21.55, 80.57, -12352.39) },
        { min = 2325, max = 2349, mob = "Chocolate Bar Battler", qName = "ChocQuest1",          qLv = 2, npcName = "Chocolate Quest Giver 1",      npcPos = Vector3.new(233.23, 29.88, -12201.23),   mobPos = Vector3.new(582.59, 77.19, -12463.16) },
        { min = 2350, max = 2374, mob = "Sweet Thief",           qName = "ChocQuest2",          qLv = 1, npcName = "Chocolate Quest Giver 2",      npcPos = Vector3.new(150.51, 30.69, -12774.50),   mobPos = Vector3.new(165.19, 76.06, -12600.84) },
        { min = 2375, max = 2399, mob = "Candy Rebel",           qName = "ChocQuest2",          qLv = 2, npcName = "Chocolate Quest Giver 2",      npcPos = Vector3.new(150.51, 30.69, -12774.50),   mobPos = Vector3.new(134.87, 77.25, -12876.54) },
        { min = 2400, max = 2424, mob = "Candy Pirate",          qName = "CandyQuest1",         qLv = 1, npcName = "Candy Cane Quest Giver",       npcPos = Vector3.new(-1150.04, 20.38, -14446.33), mobPos = Vector3.new(-1310.50, 26.02, -14562.40) },
        { min = 2425, max = 2449, mob = "Snow Demon",            qName = "CandyQuest1",         qLv = 2, npcName = "Candy Cane Quest Giver",       npcPos = Vector3.new(-1150.04, 20.38, -14446.33), mobPos = Vector3.new(-880.20, 71.25, -14538.61) },
        { min = 2450, max = 2474, mob = "Isle Outlaw",           qName = "TikiQuest1",          qLv = 1, npcName = "Tiki Quest Giver 1",           npcPos = Vector3.new(-16547.75, 61.14, -173.41),  mobPos = Vector3.new(-16442.81, 116.14, -264.46) },
        { min = 2475, max = 2499, mob = "Island Boy",            qName = "TikiQuest1",          qLv = 2, npcName = "Tiki Quest Giver 1",           npcPos = Vector3.new(-16547.75, 61.14, -173.41),  mobPos = Vector3.new(-16901.26, 84.07, -192.89) },
        { min = 2500, max = 2524, mob = "Sun-kissed Warrior",    qName = "TikiQuest2",          qLv = 1, npcName = "Tiki Quest Giver 2",           npcPos = Vector3.new(-16539.08, 55.69, 1051.57),  mobPos = Vector3.new(-16347.00, 64.00, 984.00) },
        { min = 2525, max = 2549, mob = "Isle Champion",         qName = "TikiQuest2",          qLv = 2, npcName = "Tiki Quest Giver 2",           npcPos = Vector3.new(-16539.08, 55.69, 1051.57),  mobPos = Vector3.new(-16341.90, 88.00, 1127.67) },
        { min = 2550, max = 2574, mob = "Serpent Hunter",        qName = "TikiQuest3",          qLv = 1, npcName = "Tiki Quest Giver 3",           npcPos = Vector3.new(-16661.89, 105.29, 1576.70), mobPos = Vector3.new(-16521.06, 106.09, 1488.78) },
        { min = 2575, max = 2599, mob = "Skull Slayer",          qName = "TikiQuest3",          qLv = 2, npcName = "Tiki Quest Giver 3",           npcPos = Vector3.new(-16661.89, 105.29, 1576.70), mobPos = Vector3.new(-16850.00, 108.00, 1620.00) },
        { min = 2600, max = 2624, mob = "Reef Bandit",           qName = "SubmergedQuest1",     qLv = 1, npcName = "Submerged Quest Giver 1",      npcPos = Vector3.new(10655.00, -2018.00, 9254.00),  mobPos = Vector3.new(11019.00, -2146.00, 9342.00) },
        { min = 2625, max = 2649, mob = "Coral Pirate",          qName = "SubmergedQuest1",     qLv = 2, npcName = "Submerged Quest Giver 1",      npcPos = Vector3.new(10655.00, -2018.00, 9254.00),  mobPos = Vector3.new(10808.00, -2030.00, 9364.00) },
        { min = 2650, max = 2674, mob = "Sea Chanter",           qName = "SubmergedQuest2",     qLv = 1, npcName = "Submerged Quest Giver 2",      npcPos = Vector3.new(10882.00, -2086.00, 10034.00), mobPos = Vector3.new(10750.00, -2086.00, 10280.00) },
        { min = 2675, max = 2699, mob = "Ocean Prophet",         qName = "SubmergedQuest2",     qLv = 2, npcName = "Submerged Quest Giver 2",      npcPos = Vector3.new(10882.00, -2086.00, 10034.00), mobPos = Vector3.new(11020.00, -2086.00, 10180.00) },
        { min = 2700, max = 2724, mob = "High Disciple",         qName = "SubmergedQuest3",     qLv = 1, npcName = "Submerged Quest Giver 3",      npcPos = Vector3.new(10720.00, -2086.00, 10680.00), mobPos = Vector3.new(10920.00, -2086.00, 10850.00) },
        { min = 2725, max = 9999, mob = "Grand Devotee",         qName = "SubmergedQuest3",     qLv = 2, npcName = "Submerged Quest Giver 3",      npcPos = Vector3.new(10720.00, -2086.00, 10680.00), mobPos = Vector3.new(11120.00, -2086.00, 11020.00) },
    }
}

local WaypointsBySea = {
    [1] = {
        ["Starter Island"]   = CFrame.new(1071, 16, 1426),
        ["Jungle"]           = CFrame.new(-1612, 37, 149),
        ["Pirate Village"]   = CFrame.new(-1181, 5, 3803),
        ["Desert"]           = CFrame.new(944, 21, 4373),
        ["Frozen Village"]   = CFrame.new(1347, 104, -1319),
        ["Marineford"]       = CFrame.new(-4914, 51, 4281),
        ["Skylands"]         = CFrame.new(-4869, 733, -2667),
        ["Prison"]           = CFrame.new(4875, 6, 734),
        ["Colosseum"]        = CFrame.new(-1427, 7, -2792),
        ["Magma Village"]    = CFrame.new(-5247, 13, 8504),
        ["Underwater City"]  = CFrame.new(61163, 12, 1819),
        ["Fountain City"]    = CFrame.new(5127, 59, 4105),
    },
    [2] = {
        ["Kingdom of Rose"]  = CFrame.new(-429, 73, 1836),
        ["Cafe"]             = CFrame.new(-380, 77, 255),
        ["Green Zone"]       = CFrame.new(-2448, 73, -3210),
        ["Graveyard"]        = CFrame.new(-5411, 49, -721),
        ["Snow Mountain"]    = CFrame.new(753, 408, -5274),
        ["Hot and Cold"]     = CFrame.new(-5924, 16, -5096),
        ["Cursed Ship"]      = CFrame.new(923, 126, 32852),
        ["Ice Castle"]       = CFrame.new(5400, 28, -6236),
        ["Forgotten Island"] = CFrame.new(-3032, 318, -10075),
    },
    [3] = {
        ["Port Town"]         = CFrame.new(-290, 44, 5368),
        ["Hydra Island"]      = CFrame.new(5749, 611, -276),
        ["Great Tree"]        = CFrame.new(2681, 1682, -7190),
        ["Floating Turtle"]   = CFrame.new(-13274, 532, -7579),
        ["Castle on the Sea"] = CFrame.new(-5075, 315, -3150),
        ["Haunted Castle"]    = CFrame.new(-9515, 164, 5786),
        ["Sea of Treats"]     = CFrame.new(-2122, 53, -10185),
        ["Tiki Outpost"]      = CFrame.new(-16547, 61, -173),
        ["Submerged Island"]  = CFrame.new(10655, -2018, 9254),
    }
}

local function stripMobLevel(rawName)
    if type(rawName) ~= "string" then return "" end
    local clean = string.gsub(rawName, "%s*%[Lv%.%s*%d+%]%s*$", "")
    clean = string.gsub(clean, "^%s+", "")
    clean = string.gsub(clean, "%s+$", "")
    return clean
end

local LiveCalibratedStats = { npcs = 0, mobs = 0 }

local function calibrateLiveCoordinates(exportReport)
    local seaQuests = QuestTable[CurrentSea] or QuestTable[1]
    local liveNpcs = {}
    local liveMobSpawns = {}

    for _, folder in ipairs({ ReplicatedStorage:FindFirstChild("NPCs"), workspace:FindFirstChild("NPCs") }) do
        if folder then
            for _, npc in ipairs(folder:GetChildren()) do
                local nHrp = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart or npc:FindFirstChildWhichIsA("BasePart")
                if nHrp then
                    liveNpcs[npc.Name] = nHrp.Position
                end
            end
        end
    end

    local wo = workspace:FindFirstChild("_WorldOrigin")
    local es = wo and wo:FindFirstChild("EnemySpawns")
    if es then
        for _, sp in ipairs(es:GetChildren()) do
            local mName = stripMobLevel(sp.Name)
            local cf = nil
            if sp:IsA("BasePart") then
                cf = sp.CFrame
            elseif sp:IsA("Model") then
                local pp = sp.PrimaryPart or sp:FindFirstChildWhichIsA("BasePart")
                if pp then cf = pp.CFrame end
            end
            if cf and mName ~= "" then
                liveMobSpawns[mName] = liveMobSpawns[mName] or {}
                table.insert(liveMobSpawns[mName], cf.Position)
            end
        end
    end

    local enemiesFolder = workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        for _, mob in ipairs(enemiesFolder:GetChildren()) do
            local mName = stripMobLevel(mob.Name)
            local mHrp = mob:FindFirstChild("HumanoidRootPart")
            if mHrp and mName ~= "" then
                liveMobSpawns[mName] = liveMobSpawns[mName] or {}
                table.insert(liveMobSpawns[mName], mHrp.Position)
            end
        end
    end

    local updatedNpcCount, updatedMobCount = 0, 0
    for _, q in ipairs(seaQuests) do
        if q.npcName and liveNpcs[q.npcName] then
            q.npcPos = liveNpcs[q.npcName]
            updatedNpcCount = updatedNpcCount + 1
        end
        local spawns = liveMobSpawns[q.mob]
        if spawns and #spawns > 0 then
            local sum, count = Vector3.zero, 0
            for _, p in ipairs(spawns) do
                if (p - q.mobPos).Magnitude <= 600 then
                    sum = sum + p
                    count = count + 1
                end
            end
            if count > 0 then
                q.mobPos = sum / count
                updatedMobCount = updatedMobCount + 1
            end
        end
    end

    LiveCalibratedStats.npcs = updatedNpcCount
    LiveCalibratedStats.mobs = updatedMobCount

    if exportReport then
        local reportLines = {
            string.format("=== BLOX FRUITS LIVE COORDS (SEA %d | PlaceId: %d) ===", CurrentSea, game.PlaceId)
        }
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            table.insert(reportLines, string.format("MyPos = Vector3.new(%.2f, %.2f, %.2f)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z))
        end
        for _, q in ipairs(seaQuests) do
            table.insert(reportLines, string.format(
                "[Lv.%d-%d] %s | NPC(%s)=Vector3.new(%.2f, %.2f, %.2f) | MOB=Vector3.new(%.2f, %.2f, %.2f)",
                q.min, q.max, q.mob, tostring(q.npcName),
                q.npcPos.X, q.npcPos.Y, q.npcPos.Z,
                q.mobPos.X, q.mobPos.Y, q.mobPos.Z
            ))
        end
        local reportText = table.concat(reportLines, "\n")
        print(reportText)
        if setclipboard then pcall(setclipboard, reportText) end
        if writefile then pcall(writefile, "Spooky_Live_Coords.txt", reportText) end
        if _G.Spooky_Log then
            _G.Spooky_Log(string.format("Scanned %d NPCs & %d Camps (Copied!)", updatedNpcCount, updatedMobCount))
        end
    end
end

task.spawn(function()
    calibrateLiveCoordinates(false)
    if _G.Spooky_Log and (LiveCalibratedStats.npcs > 0 or LiveCalibratedStats.mobs > 0) then
        _G.Spooky_Log(string.format("Live Sync: %d NPCs, %d Mobs", LiveCalibratedStats.npcs, LiveCalibratedStats.mobs))
    end
    local npcFolder = workspace:FindFirstChild("NPCs")
    if npcFolder then
        registerConnection(npcFolder.ChildAdded:Connect(function()
            task.delay(0.5, function()
                if isCurrentSession() then calibrateLiveCoordinates(false) end
            end)
        end))
    end
end)

-- ------------------------------------------
-- 3. CÁC HÀM CHỌN NHIỆM VỤ & CHUYỂN SEA
-- ------------------------------------------
local submergedFallbackActive = false
local submergedWaitStart = 0
local lastSubmarineInvoke = 0

local function selectQuestForPlayer()
    local seaQuests = QuestTable[CurrentSea] or QuestTable[1]
    local lv = 1
    pcall(function()
        lv = LocalPlayer.Data.Level.Value
    end)

    if CurrentSea == 3 and lv >= 2600 and submergedFallbackActive then
        for _, q in ipairs(seaQuests) do
            if q.qName == "TikiQuest3" and q.qLv == 2 then
                return q
            end
        end
    end

    for _, q in ipairs(seaQuests) do
        if lv >= q.min and lv <= q.max then
            return q
        end
    end
    return seaQuests[#seaQuests]
end

local function readQuestFromGui(questGui)
    if not (questGui and questGui.Visible) then return nil end
    local container = questGui:FindFirstChild("Container")
    local qTitle = container and container:FindFirstChild("QuestTitle")
    local titleLbl = qTitle and qTitle:FindFirstChild("Title")
    if not (titleLbl and type(titleLbl.Text) == "string" and titleLbl.Text ~= "") then
        return nil
    end

    local seaQuests = QuestTable[CurrentSea] or QuestTable[1]
    for _, q in ipairs(seaQuests) do
        if string.find(titleLbl.Text, q.mob, 1, true) then
            return q
        end
    end
    return nil
end

local seaTransferStart = 0
local lastSeaTransferInvoke = 0
local seaTransferBlocked = false

local function processOverLevelSeaTransfer()
    if not FeatureStates["AutoSeaTravel"] or seaTransferBlocked then
        return false
    end

    local lv = 1
    pcall(function()
        lv = LocalPlayer.Data.Level.Value
    end)

    local remoteCmd = nil
    local destSea = CurrentSea
    if CurrentSea == 1 and lv >= 700 then
        remoteCmd = "TravelDressrosa"
        destSea = 2
    elseif CurrentSea == 2 and lv >= 1500 then
        remoteCmd = "TravelZou"
        destSea = 3
    end

    if not remoteCmd then
        seaTransferStart = 0
        return false
    end

    if seaTransferStart == 0 then
        seaTransferStart = os.clock()
        if _G.Spooky_Log then
            _G.Spooky_Log(string.format("Lv.%d -> Moving to Sea %d...", lv, destSea))
        end
    end

    if os.clock() - seaTransferStart > 6.0 then
        seaTransferBlocked = true
        if _G.Spooky_Log then
            _G.Spooky_Log("Sea " .. destSea .. " locked -> Farming Sea " .. CurrentSea)
        end
        return false
    end

    if os.clock() - lastSeaTransferInvoke >= 2.0 then
        lastSeaTransferInvoke = os.clock()
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer(remoteCmd)
        end)
    end
    return true
end

local function processSubmergedWarp(hrp, quest)
    if CurrentSea ~= 3 or quest.npcPos.Y >= -500 then
        submergedWaitStart = 0
        return false
    end
    if hrp.Position.Y < -500 then
        submergedWaitStart = 0
        return false
    end

    if submergedWaitStart == 0 then
        submergedWaitStart = os.clock()
    end

    if os.clock() - submergedWaitStart > 5.0 then
        submergedWaitStart = 0
        submergedFallbackActive = true
        if _G.Spooky_Log then
            _G.Spooky_Log("Submerged locked -> Tiki Outpost")
        end
        return true
    end

    if os.clock() - lastSubmarineInvoke >= 1.5 then
        lastSubmarineInvoke = os.clock()
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("SubmarineWorker", "SubmergedIsland")
        end)
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelToSubmergedIsland")
        end)
    end
    return true
end

-- ==========================================
-- CÁC HÀM XỬ LÝ TIỆN ÍCH KHÁC (ANTI-IDLE, MOVE, FLIGHT, COMBAT)
-- ==========================================

-- 1. Anti-Idle (Chống văng AFK)
local function setAntiIdle(enabled)
    disconnectConnection("AntiIdle")
    if enabled then
        bindConnection("AntiIdle", LocalPlayer.Idled:Connect(function()
            if FeatureStates["AntiIdle"] then
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end
        end))
    end
end

-- 2. JumpPower & WalkSpeed
local function updatePhysicsLoop()
    local needLoop = FeatureStates["JumpPower"] or FeatureStates["WalkSpeed"]
    if not needLoop then
        disconnectConnection("PhysicsLoop")
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            if not FeatureStates["JumpPower"] then hum.JumpPower = 50 end
            if not FeatureStates["WalkSpeed"] then hum.WalkSpeed = 16 end
        end
        return
    end

    if not Connections["PhysicsLoop"] then
        bindConnection("PhysicsLoop", RunService.Heartbeat:Connect(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            if FeatureStates["JumpPower"] then
                hum.UseJumpPower = true
                hum.JumpPower = StudioConfig.JumpPower
            end
            if FeatureStates["WalkSpeed"] then
                hum.WalkSpeed = StudioConfig.WalkSpeed
            end
        end))
    end
end

-- 3. Air Jump (Nhảy vô hạn trên không)
local function setAirJump(enabled)
    disconnectConnection("AirJump")
    if enabled then
        bindConnection("AirJump", UserInputService.JumpRequest:Connect(function()
            if FeatureStates["AirJump"] then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end))
    end
end

-- 4. NoClip (Xuyên vật cản)
local function updateNoClipLoop()
    local needNoClip = FeatureStates["NoClip"] or FeatureStates["AutoQuest"] or FeatureStates["FarmLevel"] or FeatureStates["AutoCollect"] or FeatureStates["Flight"] or (activeFarmTween ~= nil)
    if not needNoClip then
        disconnectConnection("NoClip")
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
        return
    end

    if not Connections["NoClip"] then
        bindConnection("NoClip", RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end))
    end
end

-- 5. Flight (Bay tự do 3D mượt trên Mobile & PC)
local cachedControlModule = nil
local function getControlModule()
    if cachedControlModule then return cachedControlModule end
    pcall(function()
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        local pm = ps and ps:FindFirstChild("PlayerModule")
        local cm = pm and pm:FindFirstChild("ControlModule")
        if cm then
            cachedControlModule = require(cm)
        end
    end)
    return cachedControlModule
end

local function setFlight(enabled)
    disconnectConnection("Flight")
    disconnectConnection("FlightJump")
    isFlightJumpHeld = false
    updateNoClipLoop()

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not enabled then
        if hrp then
            if hrp:FindFirstChild("SpookyFlyBV") then hrp.SpookyFlyBV:Destroy() end
            if hrp:FindFirstChild("SpookyFlyBG") then hrp.SpookyFlyBG:Destroy() end
            pcall(function()
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        if hum then
            hum.PlatformStand = false
        end
        return
    end

    if FeatureStates["FarmLevel"] then setFeatureState("FarmLevel", false, true) end
    if FeatureStates["AutoQuest"] then setFeatureState("AutoQuest", false, true) end
    clearPilot()

    bindConnection("FlightJump", UserInputService.JumpRequest:Connect(function()
        if FeatureStates["Flight"] then
            isFlightJumpHeld = true
            task.delay(0.22, function()
                isFlightJumpHeld = false
            end)
        end
    end))

    bindConnection("Flight", RunService.RenderStepped:Connect(function()
        if not FeatureStates["Flight"] then return end
        local c = LocalPlayer.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        local h = c and c:FindFirstChildOfClass("Humanoid")
        local cam = workspace.CurrentCamera
        if not (root and h and cam) then return end

        h.PlatformStand = true
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)

        local bv = root:FindFirstChild("SpookyFlyBV")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "SpookyFlyBV"
            bv.MaxForce = Vector3.new(100000, 100000, 100000)
            bv.Velocity = Vector3.zero
            bv.Parent = root
        end

        local bg = root:FindFirstChild("SpookyFlyBG")
        if not bg then
            bg = Instance.new("BodyGyro")
            bg.Name = "SpookyFlyBG"
            bg.MaxTorque = Vector3.new(100000, 100000, 100000)
            bg.P = 90000
            bg.Parent = root
        end

        local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if flatLook.Magnitude > 0.01 then
            bg.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
        end

        local moveVec = Vector3.zero
        local cm = getControlModule()
        if cm and cm.GetMoveVector then
            local ok, vec = pcall(function() return cm:GetMoveVector() end)
            if ok and typeof(vec) == "Vector3" then
                moveVec = vec
            end
        end

        if moveVec.Magnitude < 0.01 and not UserInputService:GetFocusedTextBox() then
            local x, z = 0, 0
            if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then z = z - 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then z = z + 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then x = x - 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then x = x + 1 end
            moveVec = Vector3.new(x, 0, z)
        end

        local vertical = 0
        if isFlightJumpHeld or h.Jump or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vertical = vertical + 1
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
            vertical = vertical - 1
        end

        local forward = -moveVec.Z
        local right = moveVec.X
        local wishDir = (cam.CFrame.LookVector * forward) + (cam.CFrame.RightVector * right) + Vector3.new(0, vertical, 0)

        if wishDir.Magnitude > 0.01 then
            bv.Velocity = wishDir.Unit * (StudioConfig.FlySpeed or 60)
        else
            bv.Velocity = Vector3.zero
        end
    end))
end

-- 6. Trang bị vũ khí & Haki
local function equipSelectedWeapon(char)
    local wanted = StudioConfig.Weapon
    if wanted == "Fruit" then wanted = "Blox Fruit" end

    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped and equipped.ToolTip == wanted then return end

    for _, tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == wanted then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum:EquipTool(tool) end
            return
        end
    end
end

local function ensureBusoHaki(char)
    if not char:FindFirstChild("HasBuso") then
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
        end)
    end
end

local function performNormalAttack(char)
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end
    VirtualUser:CaptureController()
    VirtualUser:Button1Down(Vector2.new(1280, 672))
end

-- 7A. Luồng Đánh Nhanh & Đánh Xa Đa Mục Tiêu (Modules.Net - Giữ nguyên)
local cachedRegisterAttack, cachedRegisterHit = nil, nil
local function getNetCombatRemotes()
    if cachedRegisterAttack and cachedRegisterAttack.Parent and cachedRegisterHit and cachedRegisterHit.Parent then
        return cachedRegisterAttack, cachedRegisterHit
    end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    if net then
        cachedRegisterAttack = net:FindFirstChild("RE/RegisterAttack")
        cachedRegisterHit    = net:FindFirstChild("RE/RegisterHit")
    end
    return cachedRegisterAttack, cachedRegisterHit
end

task.spawn(function()
    while task.wait(0.06) do
        if not isCurrentSession() then break end
        if FeatureStates["FastAttack"] then
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local tool = char and char:FindFirstChildOfClass("Tool")

            if hrp and hum and hum.Health > 0 and tool then
                local enemies = workspace:FindFirstChild("Enemies")
                local hitTargets = {}

                if enemies then
                    for _, enemy in ipairs(enemies:GetChildren()) do
                        local eHrp = enemy:FindFirstChild("HumanoidRootPart")
                        local eHum = enemy:FindFirstChildOfClass("Humanoid")
                        if eHrp and eHum and eHum.Health > 0 then
                            if (hrp.Position - eHrp.Position).Magnitude <= StudioConfig.AttackRange then
                                eHrp.CanCollide = false
                                eHrp.Size = Vector3.new(60, 60, 60)
                                table.insert(hitTargets, { enemy, eHrp })
                            end
                        end
                    end
                end

                if #hitTargets > 0 then
                    local regAttack, regHit = getNetCombatRemotes()
                    if regAttack and regHit then
                        pcall(function() regAttack:FireServer(0) end)
                        pcall(function() regHit:FireServer(hitTargets[1][2], hitTargets) end)
                    else
                        performNormalAttack(char)
                    end
                end
            end
        end
    end
end)

-- ------------------------------------------
-- 4. VÒNG LẶP CHÍNH AUTO FARM LEVEL & AUTO QUEST (KHÓA MỤC TIÊU BÃI & CHỐNG TRÔI)
-- ------------------------------------------
local activeTargetMob = nil
local lastAnnouncedMob = ""
local lastQuestInvokeTime = 0
local wasAutoRunning = false

task.spawn(function()
    while task.wait(0.12) do
        if not isCurrentSession() then break end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if char and hrp and hum and hum.Health > 0 then
            if FeatureStates["AutoBuff"] then
                ensureBusoHaki(char)
            end

            local runFarm = (FeatureStates["FarmLevel"] == true)
            local runQuestOnly = (not runFarm) and (FeatureStates["AutoQuest"] == true)

            if FeatureStates["AutoAction"] and not runFarm and not runQuestOnly and not FeatureStates["FastAttack"] then
                performNormalAttack(char)
            end

            if runFarm or runQuestOnly then
                wasAutoRunning = true
                updateNoClipLoop()

                if runFarm and processOverLevelSeaTransfer() then
                    task.wait(0.25)
                    continue
                end

                local quest = selectQuestForPlayer()
                local mainGui = LocalPlayer.PlayerGui:FindFirstChild("Main")
                local questGui = mainGui and mainGui:FindFirstChild("Quest")
                local questActive = (questGui ~= nil and questGui.Visible == true)

                if runFarm and questActive then
                    local guiQuest = readQuestFromGui(questGui)
                    if guiQuest and guiQuest.mob ~= quest.mob then
                        activeTargetMob = nil
                        pcall(function()
                            ReplicatedStorage.Remotes.CommF_:InvokeServer("AbandonQuest")
                        end)
                        if _G.Spooky_Log then _G.Spooky_Log("New Tier: " .. quest.mob) end
                        task.wait(0.4)
                        continue
                    end
                end

                if runQuestOnly and questActive then
                    local guiQuest = readQuestFromGui(questGui)
                    if guiQuest then
                        quest = guiQuest
                    end
                end

                if lastAnnouncedMob ~= quest.mob then
                    lastAnnouncedMob = quest.mob
                    activeTargetMob = nil
                    if _G.Spooky_Log then
                        _G.Spooky_Log(string.format("[Sea %d] Farm: %s", CurrentSea, quest.mob))
                    end
                end

                if processSubmergedWarp(hrp, quest) then
                    task.wait(0.2)
                    continue
                end

                -- TRẠNG THÁI A: CHƯA CÓ NHIỆM VỤ -> BAY TỚI NPC NHẬN NHIỆM VỤ
                if not questActive then
                    activeTargetMob = nil
                    local npcGoal = quest.npcPos + Vector3.new(0, 3, 0)
                    setPilotTarget(npcGoal, true)

                    if (hrp.Position - npcGoal).Magnitude <= 16 then
                        if os.clock() - lastQuestInvokeTime >= 1.0 then
                            lastQuestInvokeTime = os.clock()
                            pcall(function()
                                ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", quest.qName, quest.qLv)
                            end)
                        end
                    end

                -- TRẠNG THÁI B: ĐÃ CÓ NHIỆM VỤ -> ĐÁNH QUÁI TẠI BÃI (NẾU BẬT FARM LEVEL)
                elseif runFarm then
                    equipSelectedWeapon(char)
                    local enemies = workspace:FindFirstChild("Enemies")

                    -- Kiểm tra mục tiêu đang khóa còn sống và vẫn nằm trong bãi quái (<= 220 studs từ tâm bãi) không
                    if activeTargetMob then
                        local tHrp = activeTargetMob:FindFirstChild("HumanoidRootPart")
                        local tHum = activeTargetMob:FindFirstChildOfClass("Humanoid")
                        local outOfCamp = tHrp and ((tHrp.Position - quest.mobPos).Magnitude > 220)
                        if not (activeTargetMob.Parent and tHrp and tHum and tHum.Health > 0 and stripMobLevel(activeTargetMob.Name) == quest.mob) or outOfCamp then
                            activeTargetMob = nil
                        end
                    end

                    -- Tìm quái gần bãi/gần nhân vật nhất nhưng bắt buộc nằm trong bán kính 220 studs quanh tâm bãi quái
                    if not activeTargetMob and enemies then
                        local bestDist = math.huge
                        for _, mob in ipairs(enemies:GetChildren()) do
                            local mHrp = mob:FindFirstChild("HumanoidRootPart")
                            local mHum = mob:FindFirstChildOfClass("Humanoid")
                            if mHrp and mHum and mHum.Health > 0 and stripMobLevel(mob.Name) == quest.mob then
                                if (mHrp.Position - quest.mobPos).Magnitude <= 220 then
                                    local d = (hrp.Position - mHrp.Position).Magnitude
                                    if d < bestDist then
                                        bestDist = d
                                        activeTargetMob = mob
                                    end
                                end
                            end
                        end
                    end

                    if activeTargetMob and activeTargetMob:FindFirstChild("HumanoidRootPart") then
                        local targetHrp = activeTargetMob.HumanoidRootPart

                        if FeatureStates["BringTargets"] and enemies and (hrp.Position - targetHrp.Position).Magnitude <= 140 then
                            pcall(function()
                                if sethiddenproperty then
                                    sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
                                end
                            end)
                            pcall(function()
                                targetHrp.AssemblyLinearVelocity = Vector3.zero
                                targetHrp.CanCollide = false
                            end)
                            for _, mob in ipairs(enemies:GetChildren()) do
                                if mob ~= activeTargetMob and stripMobLevel(mob.Name) == quest.mob then
                                    local mHrp = mob:FindFirstChild("HumanoidRootPart")
                                    local mHum = mob:FindFirstChildOfClass("Humanoid")
                                    if mHrp and mHum and mHum.Health > 0 and (mHrp.Position - targetHrp.Position).Magnitude <= 180 then
                                        mHrp.CFrame = targetHrp.CFrame
                                        mHrp.CanCollide = false
                                        mHrp.AssemblyLinearVelocity = Vector3.zero
                                        mHrp.Size = Vector3.new(60, 60, 60)
                                    end
                                end
                            end
                        end

                        local hoverGoal = targetHrp.Position + Vector3.new(0, StudioConfig.HoverHeight, 0)
                        setPilotTarget(hoverGoal, true)

                        if not FeatureStates["FastAttack"] and (hrp.Position - hoverGoal).Magnitude <= math.max(30, StudioConfig.AttackRange) then
                            performNormalAttack(char)
                        end
                    else
                        -- Chưa thấy quái sống: giữ vị trí ổn định ngay trên tâm bãi quái chờ hồi sinh
                        setPilotTarget(quest.mobPos + Vector3.new(0, StudioConfig.HoverHeight, 0), true)
                    end
                else
                    clearPilot()
                end
            elseif wasAutoRunning then
                wasAutoRunning = false
                activeTargetMob = nil
                clearPilot()
                updateNoClipLoop()
            end
        end
    end
end)

-- 8. Vòng lặp Auto Stats
task.spawn(function()
    while task.wait(0.5) do
        if not isCurrentSession() then break end
        if FeatureStates["AutoStats"] then
            local statKey = StudioConfig.StatTarget
            if statKey == "Fruit" then statKey = "Demon Fruit" end
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint", statKey, 1)
            end)
        end
    end
end)

-- 9. Entity Markers (ESP Players / Devil Fruits / Chests)
local espFolder = Instance.new("Folder")
espFolder.Name = "Spooky_ESP_Markers"
espFolder.Parent = TargetParent

local function clearAllMarkers()
    for _, child in ipairs(espFolder:GetChildren()) do
        pcall(function() child:Destroy() end)
    end
end

local function attachMarker(adornee, key, text, color)
    if not adornee or not adornee.Parent then return end
    local existing = espFolder:FindFirstChild(key)
    if existing then
        existing.Adornee = adornee
        local lbl = existing:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.Text = text end
        return
    end
    local bb = Instance.new("BillboardGui")
    bb.Name = key
    bb.Adornee = adornee
    bb.Size = UDim2.new(0, 180, 0, 28)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Parent = espFolder

    local lbl = Instance.new("TextLabel", bb)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.Text = text
    lbl.TextSize = 11
    lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.3
end

local function setEntityMarkers(enabled)
    disconnectConnection("EntityMarkers")
    if not enabled then
        clearAllMarkers()
        return
    end

    local lastScan = 0
    bindConnection("EntityMarkers", RunService.Heartbeat:Connect(function()
        if not FeatureStates["EntityMarkers"] then return end
        if os.clock() - lastScan < 0.6 then return end
        lastScan = os.clock()

        local myChar = LocalPlayer.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myHrp then return end

        local validKeys = {}

        -- ESP Người chơi
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local pHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
                if pHrp and pHum and pHum.Health > 0 then
                    local dist = math.floor((myHrp.Position - pHrp.Position).Magnitude)
                    local key = "Plr_" .. plr.UserId
                    validKeys[key] = true
                    attachMarker(pHrp, key, string.format("%s [%dm]", plr.DisplayName, dist), Color3.fromRGB(110, 210, 255))
                end
            end
        end

        -- ESP Trái Ác Quỷ & Rương
        for _, obj in ipairs(workspace:GetChildren()) do
            if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit") then
                local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                if handle then
                    local dist = math.floor((myHrp.Position - handle.Position).Magnitude)
                    local key = "Fruit_" .. obj:GetDebugId()
                    validKeys[key] = true
                    attachMarker(handle, key, string.format("[Fruit] %s [%dm]", obj.Name, dist), Color3.fromRGB(255, 110, 220))
                end
            elseif string.find(obj.Name, "Chest") and obj:IsA("BasePart") then
                local dist = math.floor((myHrp.Position - obj.Position).Magnitude)
                if dist <= 1500 then
                    local key = "Chest_" .. obj:GetDebugId()
                    validKeys[key] = true
                    attachMarker(obj, key, string.format("[Chest] [%dm]", dist), Color3.fromRGB(255, 215, 75))
                end
            end
        end

        for _, marker in ipairs(espFolder:GetChildren()) do
            if not validKeys[marker.Name] then
                marker:Destroy()
            end
        end
    end))
end

-- 10. Auto Collect (Tự động bay nhặt Trái Ác Quỷ rơi trên bản đồ)
task.spawn(function()
    while task.wait(0.8) do
        if not isCurrentSession() then break end
        if FeatureStates["AutoCollect"] and not (FeatureStates["FarmLevel"] or FeatureStates["AutoQuest"]) then
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, obj in ipairs(workspace:GetChildren()) do
                    if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit") then
                        local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                        if handle then
                            if _G.Spooky_Log then _G.Spooky_Log("Collecting: " .. obj.Name) end
                            setPilotTarget(handle.Position, true)
                            break
                        end
                    end
                end
            end
        end
    end
end)

-- 11. Tối ưu đồ họa & Rejoin
local function optimizeGraphics()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
            obj.Reflectance = 0
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
            obj.Enabled = false
        end
    end
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    if _G.Spooky_Log then _G.Spooky_Log("Graphics Optimized") end
end

local function rejoinSession()
    if _G.Spooky_Log then _G.Spooky_Log("Rejoining server...") end
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end

-- Dọn dẹp vật thể phụ (ESP, BodyVelocity, Tween) khi người dùng bấm X đóng hẳn UI
bindConnection("SessionWatchdog", RunService.Heartbeat:Connect(function()
    if not isCurrentSession() then
        clearPilot()
        clearAllMarkers()
        pcall(function() espFolder:Destroy() end)
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            if hrp:FindFirstChild("SpookyPilotBV") then hrp.SpookyPilotBV:Destroy() end
            if hrp:FindFirstChild("SpookyFlyBV") then hrp.SpookyFlyBV:Destroy() end
            if hrp:FindFirstChild("SpookyFlyBG") then hrp.SpookyFlyBG:Destroy() end
        end
        disconnectConnection("SessionWatchdog")
    end
end))

-- ==========================================
-- BỘ DỰNG TRANG & GẮN CÁC CONTROL VÀO 5 TAB
-- ==========================================
local LAYOUT = {
    CARD_GAP        = 8,
    CARD_HEADER_H   = 30,
    CARD_PAD_BOTTOM = 10,
    ROW_H           = 30,
    ROW_GAP         = 8,
    SLIDER_H        = 38,
    SLIDER_GAP      = 8,
    COL2_X1         = 6,
    COL2_X2         = 200,
    COL2_SIZE       = UDim2.new(0, 188, 0, 30),
    FULL_X          = 6,
    FULL_SIZE       = UDim2.new(1, -12, 0, 30),
}

local function createPageBuilder(pageName)
    local page = createScrollPage(pageName, 360)
    local builder = {
        page = page,
        nextCardY = 6,
    }

    function builder:addCard(titleText, buildFn)
        local card = makeCard(self.page, titleText, 60, self.nextCardY)
        local cursorY = LAYOUT.CARD_HEADER_H
        local lastGap = 0
        local ctx = { card = card }

        function ctx:rowFull(createFn)
            local y = cursorY
            lastGap = LAYOUT.ROW_GAP
            cursorY = cursorY + LAYOUT.ROW_H + lastGap
            return createFn(card, LAYOUT.FULL_SIZE, UDim2.new(0, LAYOUT.FULL_X, 0, y))
        end

        function ctx:row2(leftFn, rightFn)
            local y = cursorY
            lastGap = LAYOUT.ROW_GAP
            cursorY = cursorY + LAYOUT.ROW_H + lastGap
            local leftCtrl = leftFn and leftFn(card, LAYOUT.COL2_SIZE, UDim2.new(0, LAYOUT.COL2_X1, 0, y))
            local rightCtrl = rightFn and rightFn(card, LAYOUT.COL2_SIZE, UDim2.new(0, LAYOUT.COL2_X2, 0, y))
            return leftCtrl, rightCtrl
        end

        function ctx:row3(fn1, fn2, fn3)
            local y = cursorY
            lastGap = LAYOUT.ROW_GAP
            cursorY = cursorY + LAYOUT.ROW_H + lastGap
            local c1 = fn1 and fn1(card, BW, UDim2.new(0, X1, 0, y))
            local c2 = fn2 and fn2(card, BW, UDim2.new(0, X2, 0, y))
            local c3 = fn3 and fn3(card, BW, UDim2.new(0, X3, 0, y))
            return c1, c2, c3
        end

        function ctx:slider(labelText, minV, maxV, defV, isFloat, step, suffix, callback)
            local y = cursorY
            lastGap = LAYOUT.SLIDER_GAP
            cursorY = cursorY + LAYOUT.SLIDER_H + lastGap
            return createSlider(card, labelText, minV, maxV, defV, isFloat, step, suffix, callback, UDim2.new(0, LAYOUT.FULL_X, 0, y))
        end

        buildFn(ctx)

        local finalHeight = math.max(50, cursorY - lastGap + LAYOUT.CARD_PAD_BOTTOM)
        card.Size = UDim2.new(1, -10, 0, finalHeight)
        self.nextCardY = self.nextCardY + finalHeight + LAYOUT.CARD_GAP
        self.page.CanvasSize = UDim2.new(0, 0, 0, math.max(353, self.nextCardY + 8))
        return card
    end

    return builder
end

-- ------------------------------------------
-- TAB 1: Main (Combat & Farm Level 2800)
-- ------------------------------------------
do
    local mainTab = createPageBuilder("Main_Page")

    mainTab:addCard("Combat & Farm (Update 30)", function(c)
        c:rowFull(function(parent, size, pos)
            return createCycleButton(parent, "Weapon", { "Melee", "Sword", "Fruit" }, 1, size, pos, function(choice)
                StudioConfig.Weapon = choice
            end)
        end)

        c:row2(
            function(parent, size, pos)
                return createToggleButton(parent, "FarmLevel", "Farm Level", size, pos, function(state)
                    updateNoClipLoop()
                    if not state and not FeatureStates["AutoQuest"] then
                        clearPilot()
                    end
                end)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "AutoQuest", "Auto Quest", size, pos, function(state)
                    updateNoClipLoop()
                    if not state and not FeatureStates["FarmLevel"] then
                        clearPilot()
                    end
                end)
            end
        )

        c:row2(
            function(parent, size, pos)
                return createToggleButton(parent, "FastAttack", "Fast Attack", size, pos, nil)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "BringTargets", "Bring Targets", size, pos, nil)
            end
        )

        c:row2(
            function(parent, size, pos)
                return createToggleButton(parent, "AutoAction", "Auto Action", size, pos, nil)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "AutoBuff", "Auto Buff (Haki)", size, pos, nil)
            end
        )

        FeatureStates["AutoSeaTravel"] = true
        c:row2(
            function(parent, size, pos)
                return createToggleButton(parent, "AutoSeaTravel", "Auto Sea Travel", size, pos, function(state)
                    if state then
                        seaTransferBlocked = false
                        seaTransferStart = 0
                    end
                end)
            end,
            function(parent, size, pos)
                return createActionButton(parent, "Scan Live Coords", size, pos, function()
                    calibrateLiveCoordinates(true)
                end)
            end
        )
    end)

    mainTab:addCard("Attack Range & Movement", function(c)
        c:slider("Attack Range", 20, 150, StudioConfig.AttackRange, false, 5, "", function(val)
            StudioConfig.AttackRange = val
        end)

        c:slider("Move Speed", 100, 400, StudioConfig.MoveSpeed, false, 5, "", function(val)
            StudioConfig.MoveSpeed = val
        end)

        c:slider("Hover Height", 5, 50, StudioConfig.HoverHeight, false, 1, "", function(val)
            StudioConfig.HoverHeight = val
        end)
    end)
end

-- ------------------------------------------
-- TAB 2: Move (Character Physics)
-- ------------------------------------------
do
    local moveTab = createPageBuilder("Move_Page")

    moveTab:addCard("Character Physics", function(c)
        c:row2(
            function(parent, size, pos)
                return createToggleButton(parent, "JumpPower", "Jump Power", size, pos, function()
                    updatePhysicsLoop()
                end)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "WalkSpeed", "Walk Speed", size, pos, function()
                    updatePhysicsLoop()
                end)
            end
        )

        c:slider("Jump Power", 50, 300, StudioConfig.JumpPower, false, 1, "", function(val)
            StudioConfig.JumpPower = val
        end)

        c:slider("Walk Speed", 16, 200, StudioConfig.WalkSpeed, false, 1, "", function(val)
            StudioConfig.WalkSpeed = val
        end)
    end)

    moveTab:addCard("Aerial & Collision", function(c)
        c:row3(
            function(parent, size, pos)
                return createToggleButton(parent, "AirJump", "Air Jump", size, pos, function(state)
                    setAirJump(state)
                end)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "NoClip", "NoClip", size, pos, function()
                    updateNoClipLoop()
                end)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "Flight", "Flight", size, pos, function(state)
                    setFlight(state)
                end)
            end
        )

        c:slider("Fly Speed", 20, 200, StudioConfig.FlySpeed, false, 1, "", function(val)
            StudioConfig.FlySpeed = val
        end)
    end)
end

-- ------------------------------------------
-- TAB 3: Stats (Attributes)
-- ------------------------------------------
do
    local statsTab = createPageBuilder("Stats_Page")

    statsTab:addCard("Attributes", function(c)
        c:row2(
            function(parent, size, pos)
                return createCycleButton(parent, "Stat", { "Melee", "Defense", "Sword", "Gun", "Fruit" }, 1, size, pos, function(choice)
                    StudioConfig.StatTarget = choice
                end)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "AutoStats", "Auto Stats", size, pos, nil)
            end
        )
    end)
end

-- ------------------------------------------
-- TAB 4: Nav (Waypoints theo Sea hiện tại)
-- ------------------------------------------
do
    local navTab = createPageBuilder("Nav_Page")
    local seaLocations = WaypointsBySea[CurrentSea] or WaypointsBySea[1]
    local locationNames = {}
    for name in pairs(seaLocations) do
        table.insert(locationNames, name)
    end
    table.sort(locationNames)
    StudioConfig.Waypoint = locationNames[1]

    navTab:addCard("Island Navigation (Sea " .. CurrentSea .. ")", function(c)
        c:rowFull(function(parent, size, pos)
            return createCycleButton(parent, "Island", locationNames, 1, size, pos, function(choice)
                StudioConfig.Waypoint = choice
            end)
        end)

        c:row2(
            function(parent, size, pos)
                return createActionButton(parent, "Tween To Island", size, pos, function()
                    local targetCF = seaLocations[StudioConfig.Waypoint]
                    if targetCF then
                        if _G.Spooky_Log then _G.Spooky_Log("Moving: " .. StudioConfig.Waypoint) end
                        setPilotTarget(targetCF.Position, true)
                    end
                end)
            end,
            function(parent, size, pos)
                return createActionButton(parent, "Stop Tween", size, pos, function()
                    clearPilot()
                    if _G.Spooky_Log then _G.Spooky_Log("Tween Stopped") end
                end)
            end
        )
    end)
end

-- ------------------------------------------
-- TAB 5: Misc (System & Graphics)
-- ------------------------------------------
do
    local miscTab = createPageBuilder("Misc_Page")

    FeatureStates["AntiIdle"] = true
    setAntiIdle(true)

    miscTab:addCard("System & Utilities", function(c)
        c:row3(
            function(parent, size, pos)
                return createToggleButton(parent, "AntiIdle", "Anti Idle", size, pos, function(state)
                    setAntiIdle(state)
                end)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "EntityMarkers", "ESP Markers", size, pos, function(state)
                    setEntityMarkers(state)
                end)
            end,
            function(parent, size, pos)
                return createToggleButton(parent, "AutoCollect", "Auto Fruit", size, pos, function()
                    updateNoClipLoop()
                end)
            end
        )
    end)

    miscTab:addCard("Graphics & Session", function(c)
        c:row2(
            function(parent, size, pos)
                return createActionButton(parent, "Optimize Graphics", size, pos, optimizeGraphics)
            end,
            function(parent, size, pos)
                return createActionButton(parent, "Rejoin Session", size, pos, rejoinSession)
            end
        )
    end)
end

-- Trang UI Settings (Tùy chỉnh giao diện gốc của Spooky UI)
local UIPage = createScrollPage("UI_Page", 380)
local uiCard = makeCard(UIPage, "UI Customization", 165, 6)

createCycleButton(uiCard, "Theme", { "White", "Purple", "Red", "Cyan", "Green", "Blue", "Yellow", "Orange", "Pink", "Gold" }, 1, UDim2.new(0, 188, 0, 28), UDim2.new(0, 6, 0, 30), function(choice)
    if _G.ApplyTheme then _G.ApplyTheme(choice) end
end)

createCycleButton(uiCard, "Anim", { "Pop", "Bounce", "SlideUp", "SlideDown", "ZoomSmooth", "Fade" }, 1, UDim2.new(0, 188, 0, 28), UDim2.new(0, 200, 0, 30), function(choice)
    if _G.SpookySetUIAnimation then _G.SpookySetUIAnimation(choice, 0.28) end
end)

createSlider(uiCard, "UI Scale", 0.50, 1.25, currentBaseScale, true, 0.05, "x", function(val)
    userCustomScale = val
    currentBaseScale = val
    if UIScale then UIScale.Scale = val end
end, UDim2.new(0, 6, 0, 68))

createSlider(uiCard, "Wallpaper Opacity", 0, 1, 0.85, true, 0.05, "", function(val)
    local wp = getgenv().SpookyUIWallpaper
    if wp then wp.ImageTransparency = 1 - val end
end, UDim2.new(0, 6, 0, 114))

-- Hoàn tất Loading và hiện UI
if _G.SpookyFinishStartup then
    _G.SpookyFinishStartup()
end
