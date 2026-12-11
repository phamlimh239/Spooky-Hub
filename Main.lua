-- ============================================================================
-- PROJECT SPOOKY : BLOX FRUITS FULL HUB (v1.7 UI)
-- Built on Spooky UI Framework (Cleaned by Darling)
-- Features: [1] Auto Farm -> [15] Utilities (All 15 Modules + Auto Sell Fish)
-- ============================================================================

local Players             = game:GetService("Players")
local TweenService        = game:GetService("TweenService")
local UserInputService    = game:GetService("UserInputService")
local RunService          = game:GetService("RunService")
local HttpService         = game:GetService("HttpService")
local Lighting            = game:GetService("Lighting")
local ReplicatedStorage   = game:GetService("ReplicatedStorage")
local TeleportService     = game:GetService("TeleportService")
local VirtualUser         = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CollectionService   = game:GetService("CollectionService")
local Workspace           = game:GetService("Workspace")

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

local function cleanOldGuis(parent)
    if not parent then return end
    local guiNames = {
        "Spooky_GUI",
        "Spooky_LoadingGui",
        "Spooky_MobileToggle",
        "Spooky_ESP_Folder"
    }
    for _, name in ipairs(guiNames) do
        local g = parent:FindFirstChild(name)
        if g then pcall(function() g:Destroy() end) end
    end
end
cleanOldGuis(TargetParent)
if PlayerGui and PlayerGui ~= TargetParent then cleanOldGuis(PlayerGui) end

-- ============================================================================
-- 1. MÀN HÌNH LOADING KHỞI ĐỘNG
-- ============================================================================
_G.SpookyStartupLoaderFinished = false
_G.SpookyOnStartupLoaderFinished = nil
local setLoaderProgress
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
    tag.Text = "B L O X   F R U I T S   E D I T I O N"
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
    verBadge.Size = UDim2.new(0, 72, 0, 16)
    verBadge.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
    verBadge.Font = Enum.Font.GothamBold
    verBadge.Text = "v1.7 FULL"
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
    status.Text = "Loading Blox Fruits modules..."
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
    footer.Text = "PHASE 01 / INITIALIZING"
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
    setLoaderProgress = function(pct, duration, statusText, phaseText)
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
        setLoaderProgress(100, 0.22, "Blox Fruits Hub Ready!", "SPOOKY / READY")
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

-- ============================================================================
-- 2. HỆ THỐNG ĐÓNG / DỌN DẸP UI & TWEEN
-- ============================================================================
local ActiveTween = nil
local ESPFolder = nil

local function stopActiveTween()
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
        ActiveTween = nil
    end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        local bv = hrp:FindFirstChild("SpookyBodyVel")
        if bv then bv:Destroy() end
    end
end

local function performFullScriptShutdown()
    _G.Spooky_Session = nil
    _G.Spooky_Loaded = false
    stopActiveTween()

    for _, conn in ipairs(ActiveScriptConnections) do
        if conn and conn.Disconnect then
            pcall(function() conn:Disconnect() end)
        end
    end
    table.clear(ActiveScriptConnections)

    if ESPFolder then
        pcall(function() ESPFolder:Destroy() end)
    end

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

-- ============================================================================
-- 3. QUẢN LÝ TRẠNG THÁI, CONFIG & GIAO DIỆN COMPONENT
-- ============================================================================
local CurrentTheme = "White"
local currentUIFont = Enum.Font.GothamBold

_G.SpookyThemedElements = { AllHeaderEmblems = {} }
local FeatureStates    = {}
local FeatureCallbacks = {}
local ToggleButtons    = {}
Spooky.ToggleCopies    = {}
_G.FeatureStates       = FeatureStates
_G.FeatureCallbacks    = FeatureCallbacks

-- Cấu hình thông số Blox Fruits
local Config = {
    SelectedWeapon     = "Melee",
    SelectedBoss       = "Auto Nearest",
    SelectedMaterial   = "Scrap Metal",
    SelectedRaidChip   = "Flame",
    SelectedIsland     = "Starter Island",
    SelectedNPC        = "Quest Giver",
    SelectedPlayer     = "",
    SelectedStyle      = "Superhuman",
    SelectedStat       = "Melee",
    SelectedBait       = "Basic Bait",
    SelectedRod        = "Auto Best Rod",
    SelectedLocation   = "Mansion / Cafe",
    TweenSpeed         = 300,
    FarmDistance       = 18,
    BringRadius        = 260,
    MasteryHealthPct   = 25,
    AimFOV             = 180,
    AimPart            = "HumanoidRootPart",
    WalkSpeed          = 80,
    JumpPower          = 120,
    FlySpeed           = 120,
    DashLength         = 80,
    ESPMaxDist         = 5000,
    FishSellThreshold  = 10,
    SafeModeHP         = 30,
    WebhookURL         = "",
}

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

-- ============================================================================
-- 4. KHỞI TẠO KHUNG UI CHÍNH (MAIN FRAME)
-- ============================================================================
local ScreenGui
local MAINUIframe
local PagesFolder
local createScrollPage
local showTab
local NavButtons = {}
local AllCardFrames = {}
local UIScale
local currentBaseScale = 0.85
local userCustomScale = nil
local lastUIPos = nil
local playerLevelLbl, playerBeliLbl, playerRaceLbl, playerBountyLbl
local BlackScreenFrame, WhiteScreenFrame

-- Kích thước 2 cột chuẩn trong Card (width 394px) -> Đọc rõ tên đầy đủ mọi tính năng
local COL1_X, COL2_X = 6, 198
local BTN_W2 = UDim2.new(0, 188, 0, 29)
local BTN_W3 = UDim2.new(0, 124, 0, 29)
local X3_1, X3_2, X3_3 = 6, 134, 262

local function computeScale()
    local camera = Workspace.CurrentCamera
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

    -- Overlay Black Screen & White Screen cho AFK tối ưu GPU
    BlackScreenFrame = Instance.new("Frame", ScreenGui)
    BlackScreenFrame.Name = "Spooky_BlackScreen"
    BlackScreenFrame.Size = UDim2.fromScale(1, 1)
    BlackScreenFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    BlackScreenFrame.BorderSizePixel = 0
    BlackScreenFrame.Visible = false
    BlackScreenFrame.ZIndex = 1
    local bsLbl = Instance.new("TextLabel", BlackScreenFrame)
    bsLbl.Size = UDim2.new(1, 0, 0, 30)
    bsLbl.Position = UDim2.new(0, 0, 0.92, 0)
    bsLbl.BackgroundTransparency = 1
    bsLbl.Font = Enum.Font.GothamBold
    bsLbl.Text = "SPOOKY BLACK SCREEN MODE (GPU SAVER ACTIVE)"
    bsLbl.TextSize = 12
    bsLbl.TextColor3 = Color3.fromRGB(90, 90, 110)

    WhiteScreenFrame = Instance.new("Frame", ScreenGui)
    WhiteScreenFrame.Name = "Spooky_WhiteScreen"
    WhiteScreenFrame.Size = UDim2.fromScale(1, 1)
    WhiteScreenFrame.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
    WhiteScreenFrame.BorderSizePixel = 0
    WhiteScreenFrame.Visible = false
    WhiteScreenFrame.ZIndex = 1
    local wsLbl = Instance.new("TextLabel", WhiteScreenFrame)
    wsLbl.Size = UDim2.new(1, 0, 0, 30)
    wsLbl.Position = UDim2.new(0, 0, 0.92, 0)
    wsLbl.BackgroundTransparency = 1
    wsLbl.Font = Enum.Font.GothamBold
    wsLbl.Text = "SPOOKY WHITE SCREEN MODE ACTIVE"
    wsLbl.TextSize = 12
    wsLbl.TextColor3 = Color3.fromRGB(110, 110, 130)

    MAINUIframe = Instance.new("Frame")
    MAINUIframe.Name = "MainFrame"
    MAINUIframe.Size = UDim2.new(0, 650, 0, 369)
    MAINUIframe.Position = UDim2.new(0.5, 0, 0.5, 0)
    MAINUIframe.AnchorPoint = Vector2.new(0.5, 0.5)
    MAINUIframe.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
    MAINUIframe.BorderSizePixel = 0
    MAINUIframe.ClipsDescendants = false
    MAINUIframe.Visible = false
    MAINUIframe.ZIndex = 5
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
    if Workspace.CurrentCamera then
        Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateMobileScaling)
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
            local cam = Workspace.CurrentCamera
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
        UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                update(input)
                lastUIPos = targetFrame.Position
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then
                    dragging = false
                    lastUIPos = targetFrame.Position
                end
            end
        end)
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
    spookyLbl.Text = "SPOOKY BF"
    spookyLbl.TextSize = 14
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
    versionLbl.Text = "Blox Fruits v1.7"
    versionLbl.TextSize = 10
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
            logCount += 1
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
            if logCount > 45 then
                local first = LogsScroll:FindFirstChildOfClass("TextLabel")
                if first then first:Destroy() end
            end
        end)
    end
    _G.Spooky_Log = addLog
    addLog("Spooky BF Ready")

    -- ============================================================================
    -- 5. TRANG HOME (BANNER, AVATAR, LIVE BLOX FRUITS STATS)
    -- ============================================================================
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
    welcomeLbl.Text = (LocalPlayer.DisplayName or LocalPlayer.Name) .. "  •  @" .. LocalPlayer.Name
    welcomeLbl.TextSize = 11.5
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

    playerLevelLbl  = makeStatCard(HomeStatsContainer, UDim2.new(0, 0, 0, 0),    UDim2.new(0, 172, 0, 42), "LEVEL & SEA", "Loading...")
    playerBeliLbl   = makeStatCard(HomeStatsContainer, UDim2.new(0, 188, 0, 0),  UDim2.new(0, 172, 0, 42), "BELI / FRAGMENTS", "$0  •  0f")
    playerRaceLbl   = makeStatCard(HomeStatsContainer, UDim2.new(0, 0, 0, 48),   UDim2.new(0, 172, 0, 42), "RACE & FRUIT", "Human  •  None")
    playerBountyLbl = makeStatCard(HomeStatsContainer, UDim2.new(0, 188, 0, 48), UDim2.new(0, 172, 0, 42), "BOUNTY / TEAM", "0  •  Pirates")

    local creditsBadge = Instance.new("Frame", MAINUIframe)
    creditsBadge.Size = UDim2.new(0, 290, 0, 26)
    creditsBadge.Position = UDim2.new(0, 185, 0, 312)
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
    creditsLbl.Text = "Project Spooky BF  •  15 Modules Active"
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

    -- ============================================================================
    -- 6. THANH DANH SÁCH TAB (16 TABS CHO ĐẦY ĐỦ 15 CHUYÊN MỤC)
    -- ============================================================================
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

    local tabDefinitions = {
        { id = "Home",      label = "Home" },
        { id = "Farm",      label = "[1] Auto Farm" },
        { id = "Fruit",     label = "[2] Fruit System" },
        { id = "Raid",      label = "[3] Raid & Awake" },
        { id = "SeaEvent",  label = "[4] Sea Events" },
        { id = "RaceHaki",  label = "[5] Race & Haki" },
        { id = "Items",     label = "[6] Sword & Style" },
        { id = "ESP",       label = "[7] ESP System" },
        { id = "Teleport",  label = "[8] Teleport" },
        { id = "PvP",       label = "[9] PvP System" },
        { id = "Movement",  label = "[10] Movement" },
        { id = "Shop",      label = "[11] Shop & Items" },
        { id = "Events",    label = "[12] Special Items" },
        { id = "Fishing",   label = "[13] Fishing" },
        { id = "VisualUI",  label = "[14] Perf & UI" },
        { id = "Utilities", label = "[15] Utilities" },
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
    end
    _G.SpookyShowTab = showTab

    for idx, tdef in ipairs(tabDefinitions) do
        local isDefault = (tdef.id == "Home")
        local btn = Instance.new("TextButton", SidebarScroll)
        btn.Name = tdef.id .. "_Btn"
        btn.Size = UDim2.new(1, -6, 0, 25)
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
        lbl.Size = UDim2.new(1, -12, 1, 0)
        lbl.Position = UDim2.new(0, 9, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = tdef.label
        lbl.TextSize = 10
        lbl.TextColor3 = isDefault and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 170)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 10

        NavButtons[tdef.id] = { btn = btn, st = st, ind = ind, lbl = lbl }
        btn.Activated:Connect(function()
            showTab(tdef.id)
        end)
    end

    -- ============================================================================
    -- 7. NÚT NỔI THU NHỎ (MOBILE TOGGLE) & ANIMATION
    -- ============================================================================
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
    UserInputService.InputChanged:Connect(function(input)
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
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            toggleDragging = false
            if toggleMoved then task.delay(0.15, function() toggleMoved = false end) end
        end
    end)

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

    -- ============================================================================
    -- 8. HỆ THỐNG ĐỔI MÀU THEME & FONT CHỮ
    -- ============================================================================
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

    local function applyUIFont(fontEnum)
        currentUIFont = fontEnum
        for _, obj in ipairs(MAINUIframe:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                obj.Font = fontEnum
            end
        end
    end
    _G.ApplyUIFont = applyUIFont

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

-- ============================================================================
-- 9. BỘ HÀM TẠO COMPONENT UI (BUILDERS)
-- ============================================================================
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
    hdr.Font = currentUIFont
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
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local btnStk = Instance.new("UIStroke", btn)
    btnStk.Color = Color3.fromRGB(36, 36, 42)
    btnStk.Thickness = 1.2

    local txtLbl = Instance.new("TextLabel", btn)
    txtLbl.Size = UDim2.new(1, -36, 1, 0)
    txtLbl.Position = UDim2.new(0, 8, 0, 0)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Font = currentUIFont
    txtLbl.Text = labelText
    txtLbl.TextXAlignment = Enum.TextXAlignment.Left
    txtLbl.TextSize = 10.5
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
    txtLbl.Font = currentUIFont
    txtLbl.Text = labelText
    txtLbl.TextSize = 10.5
    txtLbl.TextColor3 = Color3.fromRGB(235, 235, 245)
    txtLbl.TextTruncate = Enum.TextTruncate.AtEnd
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
    titleLbl.Font = currentUIFont
    titleLbl.Text = labelText
    titleLbl.TextSize = 10.5
    titleLbl.TextColor3 = Color3.fromRGB(210, 210, 225)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left

    local sfx = suffix or ""
    local valLbl = Instance.new("TextLabel", frame)
    valLbl.Size = UDim2.new(0.35, -4, 0, 16)
    valLbl.Position = UDim2.new(0.65, 0, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = currentUIFont
    valLbl.Text = isFloat and string.format("%.2f%s", defV, sfx) or string.format("%d%s", math.floor(defV), sfx)
    valLbl.TextSize = 10.5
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
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(curPct, -8, 0.5, -8)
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
        knob.Position = UDim2.new(pct, -8, 0.5, -8)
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
    UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateValue(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end)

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
    txtLbl.Size = UDim2.new(1, -24, 1, 0)
    txtLbl.Position = UDim2.new(0, 8, 0, 0)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Font = currentUIFont
    txtLbl.Text = string.format("%s: %s", prefixText, tostring(choices[currentIdx]))
    txtLbl.TextSize = 10.5
    txtLbl.TextColor3 = Color3.fromRGB(225, 225, 240)
    txtLbl.TextXAlignment = Enum.TextXAlignment.Left
    txtLbl.TextTruncate = Enum.TextTruncate.AtEnd
    txtLbl.ZIndex = 3

    local arrowLbl = Instance.new("TextLabel", btn)
    arrowLbl.Size = UDim2.new(0, 16, 1, 0)
    arrowLbl.Position = UDim2.new(1, -18, 0, 0)
    arrowLbl.BackgroundTransparency = 1
    arrowLbl.Font = currentUIFont
    arrowLbl.Text = "v"
    arrowLbl.TextSize = 8.5
    arrowLbl.TextColor3 = Color3.fromRGB(130, 135, 155)
    arrowLbl.ZIndex = 3

    btn.Activated:Connect(function()
        if #choices == 0 then return end
        currentIdx = (currentIdx % #choices) + 1
        local choice = choices[currentIdx]
        txtLbl.Text = string.format("%s: %s", prefixText, tostring(choice))
        if onChange then onChange(choice, currentIdx) end
    end)

    return btn, function(newChoices, newIdx)
        choices = newChoices or choices
        currentIdx = math.clamp(newIdx or 1, 1, math.max(1, #choices))
        txtLbl.Text = string.format("%s: %s", prefixText, tostring(choices[currentIdx] or "None"))
    end
end

local function createTextBox(parent, placeholder, defaultText, size, pos, onFocusLost)
    local box = Instance.new("TextBox")
    box.Size = size
    box.Position = pos
    box.BackgroundColor3 = Color3.fromRGB(15, 15, 21)
    box.PlaceholderText = placeholder
    box.Text = defaultText or ""
    box.Font = currentUIFont
    box.TextSize = 10.5
    box.TextColor3 = Color3.fromRGB(235, 235, 245)
    box.PlaceholderColor3 = Color3.fromRGB(115, 115, 135)
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.Parent = parent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

    local bStk = Instance.new("UIStroke", box)
    bStk.Color = Color3.fromRGB(40, 40, 52)
    bStk.Thickness = 1

    local pad = Instance.new("UIPadding", box)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)

    box.FocusLost:Connect(function()
        if onFocusLost then onFocusLost(box.Text) end
    end)
    return box
end

-- Helper tự động xếp Card và tính CanvasSize chuẩn không lệch hàng
local function buildGridCard(page, titleText, startY, items)
    local rows = math.ceil(#items / 2)
    local cardHeight = 32 + rows * 34 + 4
    local card = makeCard(page, titleText, cardHeight, startY)
    for idx, item in ipairs(items) do
        local col = (idx - 1) % 2
        local row = math.floor((idx - 1) / 2)
        local xPos = (col == 0) and COL1_X or COL2_X
        local yPos = 30 + row * 34
        if item.kind == "toggle" then
            createToggleButton(card, item.key, item.label, BTN_W2, UDim2.new(0, xPos, 0, yPos), item.cb)
        elseif item.kind == "action" then
            createActionButton(card, item.label, BTN_W2, UDim2.new(0, xPos, 0, yPos), item.cb)
        elseif item.kind == "cycle" then
            local btn, updater = createCycleButton(card, item.prefix, item.choices, item.defIdx or 1, BTN_W2, UDim2.new(0, xPos, 0, yPos), item.cb)
            if item.storeUpdater then item.storeUpdater(updater, btn) end
        end
    end
    return card, startY + cardHeight + 8
end

-- ============================================================================
-- 10. LÕI KẾT NỐI GAME BLOX FRUITS (REMOTES, SEA, MOVEMENT, COMBAT, QUESTS)
-- ============================================================================
if setLoaderProgress then
    setLoaderProgress(35, 0.3, "Connecting Blox Fruits Remotes...", "PHASE 02 / CORE ENGINE")
end

local World1 = (game.PlaceId == 2753915549)
local World2 = (game.PlaceId == 4442272183)
local World3 = (game.PlaceId == 7449423635)

local function getRemotesFolder()
    return ReplicatedStorage:FindFirstChild("Remotes")
end

local function invokeCommF(...)
    local args = { ... }
    local remotes = getRemotesFolder()
    local commF = remotes and remotes:FindFirstChild("CommF_")
    if commF and commF:IsA("RemoteFunction") then
        local ok, res = pcall(function()
            return commF:InvokeServer(unpack(args))
        end)
        if ok then return res end
    end
    return nil
end

local function fireCommE(...)
    local args = { ... }
    local remotes = getRemotesFolder()
    local commE = remotes and remotes:FindFirstChild("CommE")
    if commE and commE:IsA("RemoteEvent") then
        pcall(function()
            commE:FireServer(unpack(args))
        end)
    end
end

local function getHRP()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getPlayerLevel()
    local data = LocalPlayer:FindFirstChild("Data")
    local lvl = data and data:FindFirstChild("Level")
    return lvl and tonumber(lvl.Value) or 1
end

local function equipWeaponByMode(mode)
    local char = LocalPlayer.Character
    local hum = getHumanoid()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not char or not hum or not bp then return nil end

    -- Nếu đang cầm đúng loại thì giữ nguyên
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and (tool.ToolTip == mode or mode == "Any") then
            return tool
        end
    end

    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") then
            if mode == "Any" or tool.ToolTip == mode then
                pcall(function() hum:EquipTool(tool) end)
                return tool
            end
        end
    end

    -- Fallback: cầm bất kỳ vũ khí đánh nào
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") and (tool.ToolTip == "Melee" or tool.ToolTip == "Sword" or tool.ToolTip == "Blox Fruit") then
            pcall(function() hum:EquipTool(tool) end)
            return tool
        end
    end
    return nil
end

local function ensureBusoHaki()
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasBuso") then
        invokeCommF("Buso")
    end
end

local function ensureKenHaki()
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasKen") then
        fireCommE("Ken", true)
    end
end

-- Smooth Tween + Anti-Gravity Stabilizer
local function tweenToCFrame(targetCF, customSpeed)
    local hrp = getHRP()
    local hum = getHumanoid()
    if not hrp or not hum or hum.Health <= 0 or not targetCF then return end

    if FeatureStates["TeleportBypass"] then
        -- Bypass step ngắn chống giật lùi khi khoảng cách xa
        local dist = (hrp.Position - targetCF.Position).Magnitude
        if dist > 450 then
            pcall(function()
                hrp.CFrame = targetCF
                hrp.AssemblyLinearVelocity = Vector3.zero
            end)
            return
        end
    end

    local bv = hrp:FindFirstChild("SpookyBodyVel")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "SpookyBodyVel"
        bv.MaxForce = Vector3.new(9e4, 9e4, 9e4)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
    end

    local dist = (hrp.Position - targetCF.Position).Magnitude
    if dist <= 18 then
        if ActiveTween then
            pcall(function() ActiveTween:Cancel() end)
            ActiveTween = nil
        end
        hrp.CFrame = targetCF
        return
    end

    local speed = math.max(50, customSpeed or Config.TweenSpeed or 300)
    local duration = dist / speed
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
    end
    ActiveTween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCF })
    ActiveTween:Play()
end

-- Fast Attack Engine (Hỗ trợ cả Net RegisterAttack/RegisterHit mới & VirtualUser)
local lastFastAttack = 0
local function performFastAttack()
    if tick() - lastFastAttack < 0.065 then return end
    lastFastAttack = tick()

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(1280, 672))
    end)

    -- Hỗ trợ Blox Fruits Net Module (U20-U24+)
    pcall(function()
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        if net then
            local regAttack = net:FindFirstChild("RE/RegisterAttack")
            local regHit = net:FindFirstChild("RE/RegisterHit")
            local enemies = Workspace:FindFirstChild("Enemies")
            local hrp = getHRP()
            if regAttack and regHit and enemies and hrp then
                local targets = {}
                local mainPart = nil
                for _, mob in ipairs(enemies:GetChildren()) do
                    local mHum = mob:FindFirstChildOfClass("Humanoid")
                    local mRoot = mob:FindFirstChild("HumanoidRootPart")
                    if mHum and mRoot and mHum.Health > 0 and (mRoot.Position - hrp.Position).Magnitude <= 65 then
                        if not mainPart then mainPart = mRoot end
                        table.insert(targets, { mob, mRoot })
                    end
                end
                if #targets > 0 and mainPart then
                    regAttack:FireServer(0.05)
                    regHit:FireServer(mainPart, targets)
                end
            end
        end
    end)
end

-- Bring Mobs Engine
local function bringEnemiesTo(centerPos, targetNameFilter)
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies or not centerPos then return end
    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
        end
    end)
    local radius = Config.BringRadius or 260
    for _, mob in ipairs(enemies:GetChildren()) do
        local mHum = mob:FindFirstChildOfClass("Humanoid")
        local mRoot = mob:FindFirstChild("HumanoidRootPart")
        if mHum and mRoot and mHum.Health > 0 then
            if (not targetNameFilter or mob.Name == targetNameFilter) and (mRoot.Position - centerPos).Magnitude <= radius then
                pcall(function()
                    mRoot.CFrame = CFrame.new(centerPos)
                    mRoot.CanCollide = false
                    mRoot.AssemblyLinearVelocity = Vector3.zero
                    if mHum:FindFirstChild("Animator") then
                        mHum.WalkSpeed = 0
                        mHum.JumpPower = 0
                    end
                end)
            end
        end
    end
end

-- ============================================================================
-- 11. DỮ LIỆU QUEST THEO CẤP ĐỘ (SEA 1 - SEA 2 - SEA 3)
-- ============================================================================
local function getLevelQuestInfo()
    local lvl = getPlayerLevel()
    if World1 then
        if lvl < 10 then
            return "BanditQuest1", 1, "Bandit", CFrame.new(1059, 16, 1549), CFrame.new(1145, 17, 1634)
        elseif lvl < 15 then
            return "JungleQuest", 1, "Monkey", CFrame.new(-1598, 36, 153), CFrame.new(-1448, 67, 11)
        elseif lvl < 30 then
            return "JungleQuest", 2, "Gorilla", CFrame.new(-1598, 36, 153), CFrame.new(-1129, 40, -525)
        elseif lvl < 40 then
            return "BuggyQuest1", 1, "Pirate", CFrame.new(-1141, 4, 3831), CFrame.new(-1103, 13, 3896)
        elseif lvl < 60 then
            return "BuggyQuest1", 2, "Brute", CFrame.new(-1141, 4, 3831), CFrame.new(-1140, 14, 4322)
        elseif lvl < 75 then
            return "DesertQuest", 1, "Desert Bandit", CFrame.new(894, 6, 4392), CFrame.new(924, 6, 4481)
        elseif lvl < 90 then
            return "DesertQuest", 2, "Desert Officer", CFrame.new(894, 6, 4392), CFrame.new(1608, 8, 4371)
        elseif lvl < 100 then
            return "SnowQuest", 1, "Snow Bandit", CFrame.new(1389, 88, -1298), CFrame.new(1354, 87, -1393)
        elseif lvl < 120 then
            return "SnowQuest", 2, "Snowman", CFrame.new(1389, 88, -1298), CFrame.new(1201, 144, -1550)
        elseif lvl < 150 then
            return "MarineQuest2", 1, "Chief Petty Officer", CFrame.new(-5039, 27, 4324), CFrame.new(-4881, 22, 4273)
        elseif lvl < 175 then
            return "SkyQuest", 1, "Sky Bandit", CFrame.new(-4839, 717, -2619), CFrame.new(-4953, 295, -2899)
        elseif lvl < 190 then
            return "SkyQuest", 2, "Dark Master", CFrame.new(-4839, 717, -2619), CFrame.new(-5259, 391, -2229)
        elseif lvl < 210 then
            return "PrisonerQuest", 1, "Prisoner", CFrame.new(5308, 1, 475), CFrame.new(5098, 0, 474)
        elseif lvl < 250 then
            return "PrisonerQuest", 2, "Dangerous Prisoner", CFrame.new(5308, 1, 475), CFrame.new(5654, 15, 866)
        elseif lvl < 275 then
            return "ColosseumQuest", 1, "Toga Warrior", CFrame.new(-1580, 6, -2986), CFrame.new(-1820, 51, -2740)
        elseif lvl < 300 then
            return "ColosseumQuest", 2, "Gladiator", CFrame.new(-1580, 6, -2986), CFrame.new(-1292, 56, -3339)
        elseif lvl < 325 then
            return "MagmaQuest", 1, "Military Soldier", CFrame.new(-5313, 12, 8515), CFrame.new(-5411, 11, 8454)
        elseif lvl < 375 then
            return "MagmaQuest", 2, "Military Spy", CFrame.new(-5313, 12, 8515), CFrame.new(-5802, 86, 8828)
        elseif lvl < 400 then
            return "FishmanQuest", 1, "Fishman Warrior", CFrame.new(61122, 18, 1569), CFrame.new(60878, 18, 1543)
        elseif lvl < 450 then
            return "FishmanQuest", 2, "Fishman Commando", CFrame.new(61122, 18, 1569), CFrame.new(61922, 18, 1493)
        elseif lvl < 475 then
            return "SkyExp1Quest", 1, "God's Guard", CFrame.new(-4721, 843, -1949), CFrame.new(-4710, 845, -1927)
        elseif lvl < 525 then
            return "SkyExp1Quest", 2, "Shanda", CFrame.new(-7859, 5544, -381), CFrame.new(-7678, 5566, -497)
        elseif lvl < 550 then
            return "SkyExp2Quest", 1, "Royal Squad", CFrame.new(-7906, 5634, -1411), CFrame.new(-7624, 5658, -1467)
        elseif lvl < 625 then
            return "SkyExp2Quest", 2, "Royal Soldier", CFrame.new(-7906, 5634, -1411), CFrame.new(-7836, 5645, -1790)
        elseif lvl < 650 then
            return "FountainQuest", 1, "Galley Pirate", CFrame.new(5259, 37, 4050), CFrame.new(5551, 78, 3930)
        else
            return "FountainQuest", 2, "Galley Captain", CFrame.new(5259, 37, 4050), CFrame.new(5441, 42, 4950)
        end
    elseif World2 then
        if lvl < 725 then
            return "Area1Quest", 1, "Raider", CFrame.new(-429, 71, 1836), CFrame.new(-728, 52, 2345)
        elseif lvl < 775 then
            return "Area1Quest", 2, "Mercenary", CFrame.new(-429, 71, 1836), CFrame.new(-1004, 80, 1424)
        elseif lvl < 800 then
            return "Area2Quest", 1, "Swan Pirate", CFrame.new(638, 73, 918), CFrame.new(1068, 137, 1322)
        elseif lvl < 875 then
            return "Area2Quest", 2, "Factory Staff", CFrame.new(632, 73, 918), CFrame.new(73, 81, -27)
        elseif lvl < 900 then
            return "MarineQuest3", 1, "Marine Lieutenant", CFrame.new(-2440, 73, -3216), CFrame.new(-2821, 75, -3070)
        elseif lvl < 950 then
            return "MarineQuest3", 2, "Marine Captain", CFrame.new(-2440, 73, -3216), CFrame.new(-1861, 80, -3254)
        elseif lvl < 975 then
            return "ZombieQuest", 1, "Zombie", CFrame.new(-5497, 47, -795), CFrame.new(-5657, 78, -928)
        elseif lvl < 1000 then
            return "ZombieQuest", 2, "Vampire", CFrame.new(-5497, 47, -795), CFrame.new(-6037, 32, -1340)
        elseif lvl < 1050 then
            return "SnowMountainQuest", 1, "Snow Trooper", CFrame.new(609, 400, -5372), CFrame.new(549, 427, -5563)
        elseif lvl < 1100 then
            return "SnowMountainQuest", 2, "Winter Warrior", CFrame.new(609, 400, -5372), CFrame.new(1142, 475, -5199)
        elseif lvl < 1125 then
            return "IceSideQuest", 1, "Lab Subordinate", CFrame.new(-6064, 15, -4902), CFrame.new(-5707, 15, -4513)
        elseif lvl < 1175 then
            return "IceSideQuest", 2, "Horned Warrior", CFrame.new(-6064, 15, -4902), CFrame.new(-6341, 15, -5723)
        elseif lvl < 1200 then
            return "FireSideQuest", 1, "Magma Ninja", CFrame.new(-5428, 15, -5299), CFrame.new(-5449, 76, -5808)
        elseif lvl < 1250 then
            return "FireSideQuest", 2, "Lava Pirate", CFrame.new(-5428, 15, -5299), CFrame.new(-5213, 49, -4701)
        elseif lvl < 1275 then
            return "ShipQuest1", 1, "Ship Deckhand", CFrame.new(1037, 125, 32911), CFrame.new(1212, 150, 33059)
        elseif lvl < 1300 then
            return "ShipQuest1", 2, "Ship Engineer", CFrame.new(1037, 125, 32911), CFrame.new(919, 43, 32779)
        elseif lvl < 1325 then
            return "ShipQuest2", 1, "Ship Steward", CFrame.new(968, 125, 33244), CFrame.new(919, 129, 33436)
        elseif lvl < 1350 then
            return "ShipQuest2", 2, "Ship Officer", CFrame.new(968, 125, 33244), CFrame.new(1036, 181, 33315)
        elseif lvl < 1375 then
            return "FrostQuest", 1, "Arctic Warrior", CFrame.new(5667, 26, -6486), CFrame.new(5966, 62, -6179)
        elseif lvl < 1425 then
            return "FrostQuest", 2, "Snow Lurker", CFrame.new(5667, 26, -6486), CFrame.new(5407, 69, -6880)
        elseif lvl < 1450 then
            return "ForgottenQuest", 1, "Sea Soldier", CFrame.new(-3054, 235, -10142), CFrame.new(-3028, 64, -9775)
        else
            return "ForgottenQuest", 2, "Water Fighter", CFrame.new(-3054, 235, -10142), CFrame.new(-3352, 285, -10534)
        end
    else
        -- World 3 (Sea 3)
        if lvl < 1525 then
            return "PiratePortQuest", 1, "Pirate Millionaire", CFrame.new(-290, 42, 5581), CFrame.new(-245, 47, 5584)
        elseif lvl < 1575 then
            return "PiratePortQuest", 2, "Pistol Billionaire", CFrame.new(-290, 42, 5581), CFrame.new(-187, 86, 6013)
        elseif lvl < 1600 then
            return "AmazonQuest", 1, "Dragon Crew Warrior", CFrame.new(5832, 51, -1101), CFrame.new(6141, 51, -1341)
        elseif lvl < 1625 then
            return "AmazonQuest", 2, "Dragon Crew Archer", CFrame.new(5832, 51, -1101), CFrame.new(6616, 441, 446)
        elseif lvl < 1650 then
            return "AmazonQuest2", 1, "Female Islander", CFrame.new(5446, 601, 749), CFrame.new(4685, 735, 815)
        elseif lvl < 1700 then
            return "AmazonQuest2", 2, "Giant Islander", CFrame.new(5446, 601, 749), CFrame.new(4729, 590, -36)
        elseif lvl < 1725 then
            return "MarineTreeIsland", 1, "Marine Commodore", CFrame.new(2180, 27, -6741), CFrame.new(2286, 73, -7159)
        elseif lvl < 1775 then
            return "MarineTreeIsland", 2, "Marine Rear Admiral", CFrame.new(2180, 27, -6741), CFrame.new(3656, 160, -7001)
        elseif lvl < 1800 then
            return "DeepForestIsland3", 1, "Fishman Raider", CFrame.new(-10581, 330, -8761), CFrame.new(-10407, 331, -8368)
        elseif lvl < 1825 then
            return "DeepForestIsland3", 2, "Fishman Captain", CFrame.new(-10581, 330, -8761), CFrame.new(-10994, 352, -9002)
        elseif lvl < 1850 then
            return "DeepForestIsland", 1, "Forest Pirate", CFrame.new(-13234, 331, -7625), CFrame.new(-13274, 332, -7769)
        elseif lvl < 1900 then
            return "DeepForestIsland", 2, "Mythological Pirate", CFrame.new(-13234, 331, -7625), CFrame.new(-13680, 501, -6991)
        elseif lvl < 1925 then
            return "DeepForestIsland2", 1, "Jungle Pirate", CFrame.new(-12680, 388, -9902), CFrame.new(-12256, 331, -10485)
        elseif lvl < 1975 then
            return "DeepForestIsland2", 2, "Musketeer Pirate", CFrame.new(-12680, 388, -9902), CFrame.new(-13457, 391, -9859)
        elseif lvl < 2000 then
            return "HauntedQuest1", 1, "Reborn Skeleton", CFrame.new(-9479, 141, 5566), CFrame.new(-8763, 165, 6159)
        elseif lvl < 2025 then
            return "HauntedQuest1", 2, "Living Zombie", CFrame.new(-9479, 141, 5566), CFrame.new(-10144, 138, 5838)
        elseif lvl < 2050 then
            return "HauntedQuest2", 1, "Demonic Soul", CFrame.new(-9516, 172, 6078), CFrame.new(-9505, 172, 6158)
        elseif lvl < 2075 then
            return "HauntedQuest2", 2, "Posessed Mummy", CFrame.new(-9516, 172, 6078), CFrame.new(-9582, 6, 6205)
        elseif lvl < 2100 then
            return "NutsIslandQuest", 1, "Peanut Scout", CFrame.new(-2104, 38, -10194), CFrame.new(-2143, 47, -10029)
        elseif lvl < 2125 then
            return "NutsIslandQuest", 2, "Peanut President", CFrame.new(-2104, 38, -10194), CFrame.new(-1859, 38, -10422)
        elseif lvl < 2150 then
            return "IceCreamIslandQuest", 1, "Ice Cream Chef", CFrame.new(-820, 65, -10965), CFrame.new(-872, 65, -10919)
        elseif lvl < 2200 then
            return "IceCreamIslandQuest", 2, "Ice Cream Commander", CFrame.new(-820, 65, -10965), CFrame.new(-558, 112, -11290)
        elseif lvl < 2225 then
            return "CakeQuest1", 1, "Cookie Crafter", CFrame.new(-2021, 37, -12028), CFrame.new(-2374, 37, -12125)
        elseif lvl < 2250 then
            return "CakeQuest1", 2, "Cake Guard", CFrame.new(-2021, 37, -12028), CFrame.new(-1598, 43, -12244)
        elseif lvl < 2275 then
            return "CakeQuest2", 1, "Baking Staff", CFrame.new(-1927, 37, -12842), CFrame.new(-1887, 77, -12998)
        elseif lvl < 2300 then
            return "CakeQuest2", 2, "Head Baker", CFrame.new(-1927, 37, -12842), CFrame.new(-2216, 82, -12869)
        elseif lvl < 2325 then
            return "ChocQuest1", 1, "Cocoa Warrior", CFrame.new(233, 29, -12201), CFrame.new(-21, 80, -12352)
        elseif lvl < 2350 then
            return "ChocQuest1", 2, "Chocolate Bar Battler", CFrame.new(233, 29, -12201), CFrame.new(582, 77, -12463)
        elseif lvl < 2375 then
            return "ChocQuest2", 1, "Sweet Thief", CFrame.new(150, 30, -12774), CFrame.new(165, 76, -12600)
        elseif lvl < 2400 then
            return "ChocQuest2", 2, "Candy Rebel", CFrame.new(150, 30, -12774), CFrame.new(134, 77, -12876)
        elseif lvl < 2425 then
            return "CandyQuest1", 1, "Candy Pirate", CFrame.new(-1150, 20, -14446), CFrame.new(-1310, 26, -14562)
        elseif lvl < 2450 then
            return "CandyQuest1", 2, "Snow Demon", CFrame.new(-1150, 20, -14446), CFrame.new(-880, 71, -14538)
        elseif lvl < 2475 then
            return "TikiQuest1", 1, "Isle Outlaw", CFrame.new(-16547, 61, -173), CFrame.new(-16442, 116, -264)
        elseif lvl < 2500 then
            return "TikiQuest1", 2, "Island Boy", CFrame.new(-16547, 61, -173), CFrame.new(-16901, 84, -192)
        elseif lvl < 2525 then
            return "TikiQuest2", 1, "Sun-kissed Warrior", CFrame.new(-16539, 55, 1051), CFrame.new(-16349, 92, 1123)
        elseif lvl < 2550 then
            return "TikiQuest2", 2, "Isle Champion", CFrame.new(-16539, 55, 1051), CFrame.new(-16634, 85, 1106)
        else
            return "TikiQuest3", 1, "Serpent Hunter", CFrame.new(-16665, 105, 1579), CFrame.new(-16521, 106, 1488)
        end
    end
end

-- ============================================================================
-- 12. HỆ THỐNG ESP [7] (HỖ TRỢ ĐẦY ĐỦ 12 LOẠI ESP)
-- ============================================================================
ESPFolder = Instance.new("Folder")
ESPFolder.Name = "Spooky_ESP_Folder"
safeParent(ESPFolder)

local ESPColors = {
    NPC             = Color3.fromRGB(110, 210, 255),
    Player          = Color3.fromRGB(255, 85, 95),
    Fruit           = Color3.fromRGB(255, 195, 50),
    Chest           = Color3.fromRGB(255, 235, 95),
    Island          = Color3.fromRGB(120, 255, 165),
    Boss            = Color3.fromRGB(220, 75, 255),
    Berry           = Color3.fromRGB(255, 105, 180),
    Flower          = Color3.fromRGB(255, 150, 220),
    LegendarySword  = Color3.fromRGB(0, 240, 255),
    AuraDealer      = Color3.fromRGB(175, 120, 255),
    Material        = Color3.fromRGB(255, 155, 65),
    Event           = Color3.fromRGB(80, 255, 215),
}

local function attachESPBillboard(targetAdornee, idKey, title, color)
    if not targetAdornee or not targetAdornee.Parent then return end
    local hrp = getHRP()
    local dist = hrp and math.floor((targetAdornee.Position - hrp.Position).Magnitude) or 0
    if dist > (Config.ESPMaxDist or 5000) then
        local existing = ESPFolder:FindFirstChild(idKey)
        if existing then existing:Destroy() end
        return
    end

    local bbg = ESPFolder:FindFirstChild(idKey)
    if not bbg then
        bbg = Instance.new("BillboardGui")
        bbg.Name = idKey
        bbg.AlwaysOnTop = true
        bbg.Size = UDim2.new(0, 180, 0, 32)
        bbg.StudsOffset = Vector3.new(0, 2.5, 0)
        bbg.Adornee = targetAdornee
        bbg.Parent = ESPFolder

        local lbl = Instance.new("TextLabel", bbg)
        lbl.Name = "Tag"
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextStrokeTransparency = 0.35
        lbl.TextColor3 = color
    end
    bbg.Adornee = targetAdornee
    local lbl = bbg:FindFirstChild("Tag")
    if lbl then
        lbl.Text = string.format("%s [%dm]", title, dist)
        lbl.TextColor3 = color
    end
end

local function clearESPPrefix(prefix)
    if not ESPFolder then return end
    for _, child in ipairs(ESPFolder:GetChildren()) do
        if string.sub(child.Name, 1, #prefix) == prefix then
            child:Destroy()
        end
    end
end

local function refreshAllESP()
    -- 1. Player ESP
    if FeatureStates["ESP_Player"] then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local hp = hum and math.floor(hum.Health) or 0
                attachESPBillboard(plr.Character.HumanoidRootPart, "Player_" .. plr.UserId, plr.Name .. " (" .. hp .. " HP)", ESPColors.Player)
            end
        end
    else
        clearESPPrefix("Player_")
    end

    -- 2. Fruit ESP
    if FeatureStates["ESP_Fruit"] then
        for _, obj in ipairs(Workspace:GetChildren()) do
            if (obj:IsA("Tool") or obj:IsA("Model")) and (string.find(obj.Name, "Fruit") or obj:FindFirstChild("Handle")) then
                local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                if handle and string.find(string.lower(obj.Name), "fruit") then
                    attachESPBillboard(handle, "Fruit_" .. obj:GetDebugId(), obj.Name, ESPColors.Fruit)
                end
            end
        end
    else
        clearESPPrefix("Fruit_")
    end

    -- 3. Chest ESP
    if FeatureStates["ESP_Chest"] then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and (obj.Name == "Chest1" or obj.Name == "Chest2" or obj.Name == "Chest3" or string.find(obj.Name, "Chest")) then
                if obj.Transparency < 1 then
                    attachESPBillboard(obj, "Chest_" .. obj:GetDebugId(), obj.Name, ESPColors.Chest)
                end
            end
        end
    else
        clearESPPrefix("Chest_")
    end

    -- 4. Boss & Material Enemies ESP
    if FeatureStates["ESP_Boss"] or FeatureStates["ESP_Material"] then
        local enemies = Workspace:FindFirstChild("Enemies")
        if enemies then
            for _, mob in ipairs(enemies:GetChildren()) do
                local root = mob:FindFirstChild("HumanoidRootPart")
                local hum = mob:FindFirstChildOfClass("Humanoid")
                if root and hum and hum.Health > 0 then
                    if FeatureStates["ESP_Boss"] and (string.find(mob.Name, "Boss") or hum.MaxHealth >= 25000) then
                        attachESPBillboard(root, "Boss_" .. mob:GetDebugId(), "[BOSS] " .. mob.Name, ESPColors.Boss)
                    end
                    if FeatureStates["ESP_Material"] then
                        attachESPBillboard(root, "Mat_" .. mob:GetDebugId(), mob.Name, ESPColors.Material)
                    end
                end
            end
        end
    end
    if not FeatureStates["ESP_Boss"] then clearESPPrefix("Boss_") end
    if not FeatureStates["ESP_Material"] then clearESPPrefix("Mat_") end

    -- 5. NPC, Legendary Sword Dealer, Aura Color Dealer ESP
    if FeatureStates["ESP_NPC"] or FeatureStates["ESP_LegendarySword"] or FeatureStates["ESP_AuraDealer"] then
        local npcs = Workspace:FindFirstChild("NPCs")
        if npcs then
            for _, npc in ipairs(npcs:GetChildren()) do
                local root = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChildWhichIsA("BasePart")
                if root then
                    if FeatureStates["ESP_NPC"] then
                        attachESPBillboard(root, "NPC_" .. npc.Name, npc.Name, ESPColors.NPC)
                    end
                    if FeatureStates["ESP_LegendarySword"] and string.find(npc.Name, "Legendary Sword") then
                        attachESPBillboard(root, "LegSword_" .. npc.Name, "Legendary Sword Dealer", ESPColors.LegendarySword)
                    end
                    if FeatureStates["ESP_AuraDealer"] and (string.find(npc.Name, "Barista") or string.find(npc.Name, "Aura")) then
                        attachESPBillboard(root, "AuraDealer_" .. npc.Name, "Aura Color Dealer", ESPColors.AuraDealer)
                    end
                end
            end
        end
    end
    if not FeatureStates["ESP_NPC"] then clearESPPrefix("NPC_") end
    if not FeatureStates["ESP_LegendarySword"] then clearESPPrefix("LegSword_") end
    if not FeatureStates["ESP_AuraDealer"] then clearESPPrefix("AuraDealer_") end

    -- 6. Island ESP
    if FeatureStates["ESP_Island"] then
        local map = Workspace:FindFirstChild("Map")
        if map then
            for _, isl in ipairs(map:GetChildren()) do
                local part = isl:FindFirstChildWhichIsA("BasePart")
                if part then
                    attachESPBillboard(part, "Island_" .. isl.Name, isl.Name, ESPColors.Island)
                end
            end
        end
    else
        clearESPPrefix("Island_")
    end

    -- 7. Berry & Flower ESP
    if FeatureStates["ESP_Berry"] or FeatureStates["ESP_Flower"] then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                if FeatureStates["ESP_Berry"] and string.find(string.lower(obj.Name), "berry") then
                    attachESPBillboard(obj, "Berry_" .. obj:GetDebugId(), "Berry Bush", ESPColors.Berry)
                end
                if FeatureStates["ESP_Flower"] and (obj.Name == "Flower1" or obj.Name == "Flower2" or obj.Name == "Flower3") and obj.Transparency < 1 then
                    attachESPBillboard(obj, "Flower_" .. obj:GetDebugId(), obj.Name, ESPColors.Flower)
                end
            end
        end
    end
    if not FeatureStates["ESP_Berry"] then clearESPPrefix("Berry_") end
    if not FeatureStates["ESP_Flower"] then clearESPPrefix("Flower_") end

    -- 8. Event ESP (Mirage, Prehistoric, Kitsune, Sea Beast, Leviathan)
    if FeatureStates["ESP_Event"] then
        local locations = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
        if locations then
            for _, loc in ipairs(locations:GetChildren()) do
                if string.find(loc.Name, "Mirage") or string.find(loc.Name, "Prehistoric") or string.find(loc.Name, "Kitsune") or string.find(loc.Name, "Frozen") then
                    attachESPBillboard(loc, "Event_" .. loc.Name, "[EVENT] " .. loc.Name, ESPColors.Event)
                end
            end
        end
        local seaBeasts = Workspace:FindFirstChild("SeaBeasts")
        if seaBeasts then
            for _, sb in ipairs(seaBeasts:GetChildren()) do
                local root = sb:FindFirstChild("HumanoidRootPart") or sb:FindFirstChildWhichIsA("BasePart")
                if root then
                    attachESPBillboard(root, "Event_" .. sb:GetDebugId(), "[SEA EVENT] " .. sb.Name, ESPColors.Event)
                end
            end
        end
    else
        clearESPPrefix("Event_")
    end
end

-- ============================================================================
-- 13. DỰNG GIAO DIỆN & GẮN CHỨC NĂNG CHO TẤT CẢ 15 CHUYÊN MỤC
-- ============================================================================
if setLoaderProgress then
    setLoaderProgress(65, 0.3, "Building 15 Blox Fruits Tabs...", "PHASE 03 / INTERFACE")
end

-- ----------------------------------------------------------------------------
-- [1] TAB AUTO FARM
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("Farm_Page", 620)
    local y = 6

    _, y = buildGridCard(page, "[1] Auto Farm Core", y, {
        { kind = "toggle", key = "AutoFarmLevel",         label = "Auto Farm Level" },
        { kind = "toggle", key = "AutoQuest",             label = "Auto Quest" },
        { kind = "toggle", key = "AutoFarmNPC",           label = "Auto Farm NPC" },
        { kind = "toggle", key = "AutoFarmBoss",          label = "Auto Farm Boss" },
        { kind = "toggle", key = "AutoFarmAllBosses",     label = "Auto Farm All Bosses" },
        { kind = "toggle", key = "AutoFarmNearestMob",    label = "Auto Farm Nearest Mob" },
        { kind = "toggle", key = "AutoFarmMaterial",      label = "Auto Farm Material" },
        { kind = "toggle", key = "AutoFarmEliteHunter",   label = "Auto Farm Elite Hunter" },
        { kind = "toggle", key = "AutoFarmBounty",        label = "Auto Farm Bounty" },
        { kind = "toggle", key = "BringMobs",             label = "Bring Mobs" },
        { kind = "toggle", key = "FastAttack",            label = "Fast Attack" },
        { kind = "cycle",  prefix = "Weapon", choices = { "Melee", "Sword", "Blox Fruit", "Gun" }, cb = function(c) Config.SelectedWeapon = c end },
    })

    _, y = buildGridCard(page, "Mastery Farm System", y, {
        { kind = "toggle", key = "AutoFarmMastery",       label = "Auto Farm Mastery" },
        { kind = "toggle", key = "AutoFarmFruitMastery",  label = "Auto Farm Fruit Mastery" },
        { kind = "toggle", key = "AutoFarmSwordMastery",  label = "Auto Farm Sword Mastery" },
        { kind = "toggle", key = "AutoFarmGunMastery",    label = "Auto Farm Gun Mastery" },
    })

    local cfgCard = makeCard(page, "Farm Tuning & Distance", 136, y)
    createSlider(cfgCard, "Farm Height / Distance", 5, 45, Config.FarmDistance, false, 1, " st", function(v)
        Config.FarmDistance = v
    end, UDim2.new(0, 6, 0, 28))
    createSlider(cfgCard, "Bring Mobs Radius", 50, 450, Config.BringRadius, false, 10, " st", function(v)
        Config.BringRadius = v
    end, UDim2.new(0, 6, 0, 68))
    createSlider(cfgCard, "Mastery Switch HP %", 5, 60, Config.MasteryHealthPct, false, 5, "%", function(v)
        Config.MasteryHealthPct = v
    end, UDim2.new(0, 6, 0, 108))
    cfgCard.Size = UDim2.new(1, -10, 0, 152)
    y = y + 160
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [2] TAB FRUIT SYSTEM
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("Fruit_Page", 420)
    local y = 6

    _, y = buildGridCard(page, "[2] Blox Fruit Detection & Collect", y, {
        { kind = "toggle", key = "ESP_Fruit",             label = "Fruit ESP" },
        { kind = "toggle", key = "FruitNotifier",         label = "Fruit Notifier" },
        { kind = "toggle", key = "AutoFindFruit",         label = "Auto Find Fruit" },
        { kind = "toggle", key = "AutoCollectFruit",      label = "Auto Collect Fruit" },
        { kind = "toggle", key = "AutoBringFruit",        label = "Auto Bring Fruit" },
        { kind = "toggle", key = "AutoTeleportToFruit",   label = "Auto Teleport to Fruit" },
        { kind = "toggle", key = "AutoStoreFruit",        label = "Auto Store Fruit" },
        { kind = "toggle", key = "ServerHopForFruit",     label = "Server Hop for Fruit" },
    })

    _, y = buildGridCard(page, "Gacha & Fruit Dealer Stock", y, {
        { kind = "toggle", key = "AutoBuyRandomFruit",    label = "Auto Buy Random Fruit" },
        { kind = "toggle", key = "AutoBuyFruitStock",     label = "Auto Buy Fruit Stock" },
        { kind = "toggle", key = "AutoBuyMirageStock",    label = "Auto Buy Mirage Stock" },
        { kind = "action", label = "Spin Random Fruit Now", cb = function()
            local res = invokeCommF("Cousin", "Buy")
            notifyToggle("Random Fruit: " .. tostring(res or "Requested"), true)
        end },
    })
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [3] TAB RAID & AWAKENING
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("Raid_Page", 420)
    local y = 6

    local chipList = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }
    _, y = buildGridCard(page, "[3] Raid, Dungeon & Awakening", y, {
        { kind = "cycle",  prefix = "Chip", choices = chipList, cb = function(c) Config.SelectedRaidChip = c end },
        { kind = "toggle", key = "AutoBuyRaidChip",       label = "Auto Buy Raid Chip" },
        { kind = "toggle", key = "AutoStartRaid",         label = "Auto Start Raid" },
        { kind = "toggle", key = "AutoRaid",              label = "Auto Raid" },
        { kind = "toggle", key = "AutoCompleteRaid",      label = "Auto Complete Raid" },
        { kind = "toggle", key = "AutoAwakening",         label = "Auto Awakening" },
        { kind = "toggle", key = "AutoFarmFragments",     label = "Auto Farm Fragments" },
        { kind = "toggle", key = "AutoLawRaid",           label = "Auto Law Raid" },
        { kind = "toggle", key = "AutoDungeon",           label = "Auto Dungeon" },
        { kind = "toggle", key = "AutoFarmRaidBoss",      label = "Auto Farm Raid Boss" },
    })
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [4] TAB SEA EVENTS
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("SeaEvent_Page", 420)
    local y = 6

    _, y = buildGridCard(page, "[4] Sea Events & Leviathan Hunt", y, {
        { kind = "toggle", key = "AutoSeaEventFarm",      label = "Auto Sea Event Farm" },
        { kind = "toggle", key = "AutoSeaBeast",          label = "Auto Sea Beast" },
        { kind = "toggle", key = "AutoPirateShip",        label = "Auto Pirate Ship" },
        { kind = "toggle", key = "AutoPirateRaid",        label = "Auto Pirate Raid" },
        { kind = "toggle", key = "AutoLeviathanHunt",     label = "Auto Leviathan Hunt" },
        { kind = "toggle", key = "AutoKitsuneEvent",      label = "Auto Kitsune Event" },
        { kind = "toggle", key = "AutoFindMirageIsland",  label = "Auto Find Mirage Island" },
        { kind = "toggle", key = "AutoPrehistoricIsland", label = "Auto Prehistoric Island" },
        { kind = "toggle", key = "AutoVolcanicEvent",     label = "Auto Volcanic Event" },
        { kind = "toggle", key = "AutoBoatControl",       label = "Auto Boat Control" },
    })
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [5] TAB RACE & HAKI
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("RaceHaki_Page", 400)
    local y = 6

    _, y = buildGridCard(page, "[5] Race Evolution (V2 / V3 / V4)", y, {
        { kind = "toggle", key = "AutoRaceV2",            label = "Auto Race V2" },
        { kind = "toggle", key = "AutoRaceV3",            label = "Auto Race V3" },
        { kind = "toggle", key = "AutoRaceV4",            label = "Auto Race V4" },
        { kind = "toggle", key = "AutoTrial",             label = "Auto Trial" },
        { kind = "toggle", key = "AutoFindMirage",        label = "Auto Find Mirage" },
        { kind = "toggle", key = "AutoCollectBlueGear",   label = "Auto Collect Blue Gear" },
        { kind = "toggle", key = "AutoActivateRaceSkill", label = "Auto Activate Race Skill" },
    })

    _, y = buildGridCard(page, "Haki Automation", y, {
        { kind = "toggle", key = "AutoBusoHaki",          label = "Auto Buso Haki" },
        { kind = "toggle", key = "AutoObservationHaki",   label = "Auto Observation Haki" },
    })
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [6] TAB SWORD & FIGHTING STYLE
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("Items_Page", 450)
    local y = 6

    _, y = buildGridCard(page, "[6] Legendary Swords & Quests", y, {
        { kind = "toggle", key = "AutoObtainYama",            label = "Auto Obtain Yama" },
        { kind = "toggle", key = "AutoObtainTushita",         label = "Auto Obtain Tushita" },
        { kind = "toggle", key = "AutoObtainCDK",             label = "Auto Obtain Cursed Dual Katana" },
        { kind = "toggle", key = "AutoObtainTTK",             label = "Auto Obtain True Triple Katana" },
        { kind = "toggle", key = "AutoObtainRengoku",         label = "Auto Obtain Rengoku" },
        { kind = "toggle", key = "AutoObtainSharkAnchor",     label = "Auto Obtain Shark Anchor" },
        { kind = "toggle", key = "AutoObtainLegendarySwords", label = "Auto Obtain Legendary Swords" },
    })

    _, y = buildGridCard(page, "Fighting Styles V1 & V2", y, {
        { kind = "toggle", key = "AutoObtainSuperhuman",      label = "Auto Obtain Superhuman" },
        { kind = "toggle", key = "AutoObtainDeathStep",       label = "Auto Obtain Death Step" },
        { kind = "toggle", key = "AutoObtainSharkmanKarate",  label = "Auto Obtain Sharkman Karate" },
        { kind = "toggle", key = "AutoObtainElectricClaw",    label = "Auto Obtain Electric Claw" },
        { kind = "toggle", key = "AutoObtainDragonTalon",     label = "Auto Obtain Dragon Talon" },
    })
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [7] TAB ESP SYSTEM
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("ESP_Page", 430)
    local y = 6

    _, y = buildGridCard(page, "[7] Complete ESP Suite (12 Modules)", y, {
        { kind = "toggle", key = "ESP_NPC",             label = "NPC ESP" },
        { kind = "toggle", key = "ESP_Player",          label = "Player ESP" },
        { kind = "toggle", key = "ESP_Fruit",           label = "Fruit ESP" },
        { kind = "toggle", key = "ESP_Chest",           label = "Chest ESP" },
        { kind = "toggle", key = "ESP_Island",          label = "Island ESP" },
        { kind = "toggle", key = "ESP_Boss",            label = "Boss ESP" },
        { kind = "toggle", key = "ESP_Berry",           label = "Berry ESP" },
        { kind = "toggle", key = "ESP_Flower",          label = "Flower ESP" },
        { kind = "toggle", key = "ESP_LegendarySword",  label = "Legendary Sword ESP" },
        { kind = "toggle", key = "ESP_AuraDealer",      label = "Aura Color Dealer ESP" },
        { kind = "toggle", key = "ESP_Material",        label = "Material ESP" },
        { kind = "toggle", key = "ESP_Event",           label = "Event ESP" },
    })

    local distCard = makeCard(page, "ESP Render Distance", 72, y)
    createSlider(distCard, "Max ESP Range", 500, 15000, Config.ESPMaxDist, false, 250, "m", function(v)
        Config.ESPMaxDist = v
    end, UDim2.new(0, 6, 0, 28))
    y = y + 80
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [8] TAB TELEPORT SYSTEM
-- ----------------------------------------------------------------------------
local IslandPositions = {
    ["Starter Island"]      = CFrame.new(1071, 16, 1426),
    ["Jungle"]              = CFrame.new(-1612, 36, 149),
    ["Pirate Village"]      = CFrame.new(-1181, 4, 3803),
    ["Desert"]              = CFrame.new(944, 20, 4373),
    ["Frozen Village"]      = CFrame.new(1347, 104, -1319),
    ["Marineford"]          = CFrame.new(-4914, 50, 4281),
    ["Skylands"]            = CFrame.new(-4869, 733, -2667),
    ["Prison"]              = CFrame.new(4875, 5, 734),
    ["Colosseum"]           = CFrame.new(-1427, 7, -2792),
    ["Magma Village"]       = CFrame.new(-5247, 12, 8504),
    ["Underwater City"]     = CFrame.new(61163, 11, 1819),
    ["Kingdom of Rose"]     = CFrame.new(-387, 73, 297),
    ["Cafe (Sea 2)"]        = CFrame.new(-380, 77, 255),
    ["Green Zone"]          = CFrame.new(-2448, 73, -3210),
    ["Graveyard"]           = CFrame.new(-5411, 48, -721),
    ["Snow Mountain"]       = CFrame.new(561, 401, -5297),
    ["Hot and Cold"]        = CFrame.new(-5924, 15, -5030),
    ["Cursed Ship"]         = CFrame.new(923, 125, 32852),
    ["Ice Castle"]          = CFrame.new(5432, 28, -6242),
    ["Forgotten Island"]    = CFrame.new(-3032, 317, -10075),
    ["Port Town (Sea 3)"]   = CFrame.new(-290, 6, 5343),
    ["Hydra Island"]        = CFrame.new(5228, 604, 345),
    ["Great Tree"]          = CFrame.new(2681, 1682, -7190),
    ["Floating Turtle"]     = CFrame.new(-13274, 532, -7579),
    ["Mansion (Sea 3)"]     = CFrame.new(-12550, 337, -7476),
    ["Castle on the Sea"]   = CFrame.new(-5075, 314, -3150),
    ["Haunted Castle"]      = CFrame.new(-9515, 142, 5535),
    ["Sea of Treats"]       = CFrame.new(-2021, 38, -12028),
    ["Tiki Outpost"]        = CFrame.new(-16220, 9, 439),
}

local IslandNames = {}
for k, _ in pairs(IslandPositions) do table.insert(IslandNames, k) end
table.sort(IslandNames)

do
    local page = createScrollPage("Teleport_Page", 490)
    local y = 6

    _, y = buildGridCard(page, "[8] World Sea Travel", y, {
        { kind = "action", label = "Teleport Sea 1", cb = function()
            notifyToggle("Traveling to Sea 1...", true)
            invokeCommF("TravelMain")
        end },
        { kind = "action", label = "Teleport Sea 2", cb = function()
            notifyToggle("Traveling to Sea 2...", true)
            invokeCommF("TravelDressrosa")
        end },
        { kind = "action", label = "Teleport Sea 3", cb = function()
            notifyToggle("Traveling to Sea 3...", true)
            invokeCommF("TravelZou")
        end },
        { kind = "action", label = "Stop Active Tween", cb = function()
            stopActiveTween()
            notifyToggle("Tween Stopped", false)
        end },
    })

    local updatePlayerDropdown
    _, y = buildGridCard(page, "Targeted Teleports", y, {
        { kind = "cycle",  prefix = "Island", choices = IslandNames, cb = function(c) Config.SelectedIsland = c end },
        { kind = "action", label = "Teleport Island", cb = function()
            local cf = IslandPositions[Config.SelectedIsland]
            if cf then
                tweenToCFrame(cf)
                notifyToggle("Tween -> " .. Config.SelectedIsland, true)
            end
        end },
        { kind = "action", label = "Teleport NPC", cb = function()
            local npcs = Workspace:FindFirstChild("NPCs")
            local target = npcs and npcs:FindFirstChildOfClass("Model")
            local root = target and target:FindFirstChild("HumanoidRootPart")
            if root then tweenToCFrame(root.CFrame * CFrame.new(0, 3, 4)) end
        end },
        { kind = "action", label = "Teleport Boss", cb = function()
            local enemies = Workspace:FindFirstChild("Enemies")
            if enemies then
                for _, mob in ipairs(enemies:GetChildren()) do
                    local hum = mob:FindFirstChildOfClass("Humanoid")
                    local root = mob:FindFirstChild("HumanoidRootPart")
                    if hum and root and hum.Health > 0 and (string.find(mob.Name, "Boss") or hum.MaxHealth >= 25000) then
                        tweenToCFrame(root.CFrame * CFrame.new(0, 15, 0))
                        notifyToggle("Boss -> " .. mob.Name, true)
                        return
                    end
                end
            end
            notifyToggle("No Active Boss Found", false)
        end },
        { kind = "cycle",  prefix = "Player", choices = { "Select Player" }, storeUpdater = function(u) updatePlayerDropdown = u end, cb = function(c) Config.SelectedPlayer = c end },
        { kind = "action", label = "Teleport Player", cb = function()
            local plrList = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then table.insert(plrList, p.Name) end
            end
            if updatePlayerDropdown and #plrList > 0 then updatePlayerDropdown(plrList, 1) end
            local targetPlr = Players:FindFirstChild(Config.SelectedPlayer) or (#plrList > 0 and Players:FindFirstChild(plrList[1]))
            if targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart") then
                tweenToCFrame(targetPlr.Character.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0))
                notifyToggle("TP -> " .. targetPlr.Name, true)
            end
        end },
        { kind = "action", label = "Teleport Fruit", cb = function()
            for _, obj in ipairs(Workspace:GetChildren()) do
                if string.find(string.lower(obj.Name), "fruit") then
                    local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                    if handle then
                        tweenToCFrame(handle.CFrame)
                        notifyToggle("Fruit -> " .. obj.Name, true)
                        return
                    end
                end
            end
            notifyToggle("No Dropped Fruit", false)
        end },
        { kind = "action", label = "Teleport Mirage Island", cb = function()
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            local mirage = locs and locs:FindFirstChild("Mirage Island")
            if mirage then tweenToCFrame(mirage.CFrame * CFrame.new(0, 60, 0)) else notifyToggle("Mirage Not Spawned", false) end
        end },
        { kind = "action", label = "Teleport Prehistoric Island", cb = function()
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            local pre = locs and locs:FindFirstChild("Prehistoric Island")
            if pre then tweenToCFrame(pre.CFrame * CFrame.new(0, 50, 0)) else notifyToggle("Prehistoric Not Spawned", false) end
        end },
        { kind = "action", label = "Teleport Dungeon", cb = function()
            if World2 then
                tweenToCFrame(CFrame.new(-6438, 250, -4501))
            elseif World3 then
                tweenToCFrame(CFrame.new(-5017, 314, -2823))
            else
                notifyToggle("Dungeon in Sea 2 / 3", false)
            end
        end },
        { kind = "action", label = "Teleport Selected Location", cb = function()
            local cf = IslandPositions[Config.SelectedIsland] or CFrame.new(-380, 77, 255)
            tweenToCFrame(cf)
        end },
    })

    local spdCard = makeCard(page, "Tween Speed", 72, y)
    createSlider(spdCard, "Tween Travel Speed", 100, 500, Config.TweenSpeed, false, 10, " st/s", function(v)
        Config.TweenSpeed = v
    end, UDim2.new(0, 6, 0, 28))
    y = y + 80
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [9] TAB PVP SYSTEM
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("PvP_Page", 430)
    local y = 6

    _, y = buildGridCard(page, "[9] PvP Combat & Bounty Hunter", y, {
        { kind = "toggle", key = "Aimbot",            label = "Aimbot" },
        { kind = "toggle", key = "SkillAim",          label = "Skill Aim" },
        { kind = "toggle", key = "CameraLock",        label = "Camera Lock" },
        { kind = "toggle", key = "AutoAttackPlayer",  label = "Auto Attack Player" },
        { kind = "toggle", key = "KillAura",          label = "Kill Aura" },
        { kind = "toggle", key = "PlayerSnipe",       label = "Player Snipe" },
        { kind = "toggle", key = "SpectatePlayer",    label = "Spectate Player", cb = function(state)
            local cam = Workspace.CurrentCamera
            if not state and cam and LocalPlayer.Character then
                cam.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            end
        end },
        { kind = "toggle", key = "AutoBounty",        label = "Auto Bounty" },
        { kind = "toggle", key = "AutoBusOnKill",     label = "Auto Bus on Kill" },
        { kind = "toggle", key = "IgnoreSameTeam",    label = "Ignore Same Team" },
    })

    local aimCard = makeCard(page, "Aimbot FOV Settings", 72, y)
    createSlider(aimCard, "Aimbot FOV Radius", 40, 500, Config.AimFOV, false, 10, " px", function(v)
        Config.AimFOV = v
    end, UDim2.new(0, 6, 0, 28))
    y = y + 80
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [10] TAB MOVEMENT
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("Movement_Page", 490)
    local y = 6

    _, y = buildGridCard(page, "[10] Character Movement & Bypass", y, {
        { kind = "toggle", key = "Fly",                 label = "Fly" },
        { kind = "toggle", key = "NoClip",              label = "No Clip" },
        { kind = "toggle", key = "WalkSpeedModifier",   label = "Walk Speed Modifier" },
        { kind = "toggle", key = "JumpPowerModifier",   label = "Jump Power Modifier" },
        { kind = "toggle", key = "InfiniteJump",        label = "Infinite Jump" },
        { kind = "toggle", key = "DashModifier",        label = "Dash Modifier" },
        { kind = "toggle", key = "InfiniteSoru",        label = "Infinite Soru" },
        { kind = "toggle", key = "WalkOnWater",         label = "Walk on Water", cb = function(state)
            local map = Workspace:FindFirstChild("Map")
            local waterBase = map and map:FindFirstChild("WaterBase-Plane")
            if waterBase and waterBase:IsA("BasePart") then
                waterBase.CanCollide = state
                waterBase.Size = state and Vector3.new(1000, 112, 1000) or Vector3.new(1000, 80, 1000)
            end
        end },
        { kind = "toggle", key = "InfiniteEnergy",      label = "Infinite Energy" },
        { kind = "toggle", key = "TeleportBypass",      label = "Teleport Bypass" },
    })

    local movCard = makeCard(page, "Movement Speed Sliders", 152, y)
    createSlider(movCard, "Walk Speed", 16, 300, Config.WalkSpeed, false, 2, "", function(v)
        Config.WalkSpeed = v
    end, UDim2.new(0, 6, 0, 28))
    createSlider(movCard, "Jump Power", 50, 350, Config.JumpPower, false, 5, "", function(v)
        Config.JumpPower = v
    end, UDim2.new(0, 6, 0, 68))
    createSlider(movCard, "Fly Speed", 30, 350, Config.FlySpeed, false, 5, "", function(v)
        Config.FlySpeed = v
    end, UDim2.new(0, 6, 0, 108))
    y = y + 160
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [11] TAB SHOP & ITEMS
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("Shop_Page", 440)
    local y = 6

    local styles = { "BlackLeg", "Electro", "FishmanKarate", "DragonClaw", "Superhuman", "DeathStep", "SharkmanKarate", "ElectricClaw", "DragonTalon", "Godhuman", "SanguineArt" }
    local statsList = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }

    _, y = buildGridCard(page, "[11] Auto Buy Abilities, Styles & Stats", y, {
        { kind = "cycle",  prefix = "Style", choices = styles, cb = function(c) Config.SelectedStyle = c end },
        { kind = "toggle", key = "AutoBuyFightingStyle",  label = "Auto Buy Fighting Style" },
        { kind = "toggle", key = "AutoBuyLegendarySword", label = "Auto Buy Legendary Sword" },
        { kind = "toggle", key = "AutoBuyBuso",           label = "Auto Buy Buso" },
        { kind = "toggle", key = "AutoBuyGeppo",          label = "Auto Buy Geppo" },
        { kind = "toggle", key = "AutoBuySoru",           label = "Auto Buy Soru" },
        { kind = "toggle", key = "AutoBuyKen",            label = "Auto Buy Ken" },
        { kind = "toggle", key = "AutoBuyFruit",          label = "Auto Buy Fruit" },
        { kind = "toggle", key = "AutoBuyRaidChipShop",   label = "Auto Buy Raid Chip" },
        { kind = "toggle", key = "AutoBuyBaitShop",       label = "Auto Buy Bait" },
        { kind = "toggle", key = "AutoBuyAuraColor",      label = "Auto Buy Aura Color" },
        { kind = "cycle",  prefix = "Stat", choices = statsList, cb = function(c) Config.SelectedStat = c end },
        { kind = "toggle", key = "AutoSpendStats",        label = "Auto Spend Stats" },
    })
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [12] TAB SPECIAL EVENTS & ITEMS
-- ----------------------------------------------------------------------------
do
    local page = createScrollPage("Events_Page", 380)
    local y = 6

    _, y = buildGridCard(page, "[12] Special Events & Rare Accessories", y, {
        { kind = "toggle", key = "AutoCollectBones",           label = "Auto Collect Bones" },
        { kind = "toggle", key = "AutoCollectBerries",         label = "Auto Collect Berries" },
        { kind = "toggle", key = "AutoCollectDragonEggs",      label = "Auto Collect Dragon Eggs" },
        { kind = "toggle", key = "AutoCollectBlazeEmber",      label = "Auto Collect Blaze Ember" },
        { kind = "toggle", key = "AutoFarmSkullGuitarMats",    label = "Auto Farm Skull Guitar Materials" },
        { kind = "toggle", key = "AutoObtainDarkCoat",         label = "Auto Obtain Dark Coat" },
        { kind = "toggle", key = "AutoObtainHallowScythe",     label = "Auto Obtain Hallow Scythe" },
        { kind = "toggle", key = "AutoObtainSwanGlasses",      label = "Auto Obtain Swan Glasses" },
        { kind = "toggle", key = "AutoObtainDarkBladeUpgrade", label = "Auto Obtain Dark Blade Upgrade" },
        { kind = "toggle", key = "AutoCompleteVolcanic",       label = "Auto Complete Volcanic Event" },
    })
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [13] TAB FISHING SYSTEM (BAO GỒM AUTO SELL FISH CHUẨN XÁC)
-- ----------------------------------------------------------------------------
local function sellAllFishNow()
    local soldCount = 0
    -- Phương thức 1: Gọi Remote bán cá chính thức của Blox Fruits
    local res1 = invokeCommF("SellFish")
    local res2 = invokeCommF("Fishing", "SellAll")
    local res3 = invokeCommF("Fisherman", "Sell")
    if res1 or res2 or res3 then
        soldCount += 1
    end

    -- Phương thức 2: Quét các vật phẩm cá trong Backpack & bán từng con nếu cần
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            local lower = string.lower(item.Name)
            if string.find(lower, "fish") or string.find(lower, "shark") or string.find(lower, "tuna")
                or string.find(lower, "salmon") or string.find(lower, "crab") or string.find(lower, "squid")
                or string.find(lower, "eel") or string.find(lower, "whale") or string.find(lower, "carp") then
                soldCount += 1
                invokeCommF("SellFish", item.Name)
                invokeCommF("Fishing", "Sell", item.Name)
            end
        end
    end

    -- Phương thức 3: Hỗ trợ Net Remote (nếu game dùng Modules.Net cho Fishing)
    pcall(function()
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        if net then
            for _, rem in ipairs(net:GetChildren()) do
                if string.find(string.lower(rem.Name), "fish") or string.find(string.lower(rem.Name), "sell") then
                    if rem:IsA("RemoteFunction") then
                        pcall(function() rem:InvokeServer("SellAll") end)
                    elseif rem:IsA("RemoteEvent") then
                        pcall(function() rem:FireServer("SellAll") end)
                    end
                end
            end
        end
    end)

    notifyToggle("Sold Fish (" .. tostring(soldCount) .. " batch)", true)
end

do
    local page = createScrollPage("Fishing_Page", 400)
    local y = 6

    local baits = { "Basic Bait", "Good Bait", "Rare Bait", "Legendary Bait", "Mythical Bait" }
    local rods  = { "Auto Best Rod", "Wooden Rod", "Iron Rod", "Golden Rod", "Shark Rod", "Mythical Rod" }

    _, y = buildGridCard(page, "[13] Fishing System & Auto Sell Fish", y, {
        { kind = "toggle", key = "AutoFishing",               label = "Auto Fishing" },
        { kind = "toggle", key = "AutoSellFish",              label = "Auto Sell Fish" },
        { kind = "toggle", key = "AutoBuyBait",               label = "Auto Buy Bait" },
        { kind = "toggle", key = "AutoSelectFishingRod",      label = "Auto Select Fishing Rod" },
        { kind = "toggle", key = "AutoFishingQuest",          label = "Auto Fishing Quest" },
        { kind = "toggle", key = "AutoCompleteFishingQuest",  label = "Auto Complete Fishing Quest" },
        { kind = "cycle",  prefix = "Bait", choices = baits, cb = function(c) Config.SelectedBait = c end },
        { kind = "cycle",  prefix = "Rod",  choices = rods,  cb = function(c) Config.SelectedRod = c end },
        { kind = "action", label = "Sell All Fish Now", cb = sellAllFishNow },
        { kind = "action", label = "Buy Selected Bait x10", cb = function()
            invokeCommF("Fishing", "BuyBait", Config.SelectedBait, 10)
            invokeCommF("BuyBait", Config.SelectedBait, 10)
            notifyToggle("Bought 10x " .. Config.SelectedBait, true)
        end },
    })

    local fishCard = makeCard(page, "Auto Sell Fish Threshold", 72, y)
    createSlider(fishCard, "Auto Sell When Fish >=", 1, 50, Config.FishSellThreshold, false, 1, " fish", function(v)
        Config.FishSellThreshold = v
    end, UDim2.new(0, 6, 0, 28))
    y = y + 80
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [14] TAB PERFORMANCE & UI
-- ----------------------------------------------------------------------------
local CONFIG_FILE_NAME = "Spooky_BloxFruits_Config.json"

local function saveConfigToFile()
    local payload = {
        theme = CurrentTheme,
        features = FeatureStates,
        config = Config,
    }
    local ok, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
    if ok and writefile then
        pcall(writefile, CONFIG_FILE_NAME, encoded)
        notifyToggle("Config Saved!", true)
    else
        notifyToggle("Config Saved (Memory)", true)
    end
end

local function resetAllConfig()
    for k, _ in pairs(FeatureStates) do
        setFeatureState(k, false, false)
    end
    if BlackScreenFrame then BlackScreenFrame.Visible = false end
    if WhiteScreenFrame then WhiteScreenFrame.Visible = false end
    if _G.ApplyTheme then _G.ApplyTheme("White") end
    if delfile and isfile and isfile(CONFIG_FILE_NAME) then
        pcall(delfile, CONFIG_FILE_NAME)
    end
    notifyToggle("All Config Reset!", true)
end

do
    local page = createScrollPage("VisualUI_Page", 490)
    local y = 6

    local fontsList = {
        { name = "GothamBold", enum = Enum.Font.GothamBold },
        { name = "FredokaOne", enum = Enum.Font.FredokaOne },
        { name = "Michroma",   enum = Enum.Font.Michroma },
        { name = "Code",       enum = Enum.Font.Code },
        { name = "SciFi",      enum = Enum.Font.SciFi },
        { name = "Ubuntu",     enum = Enum.Font.Ubuntu },
    }
    local fontNames = {}
    for _, f in ipairs(fontsList) do table.insert(fontNames, f.name) end

    _, y = buildGridCard(page, "[14] Performance & Screen Modes", y, {
        { kind = "toggle", key = "FPSBoost", label = "FPS Boost", cb = function(state)
            if state then
                Lighting.GlobalShadows = false
                Lighting.FogEnd = 9e9
                pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
                for _, v in ipairs(Lighting:GetChildren()) do
                    if v:IsA("PostEffect") then v.Enabled = false end
                end
            else
                Lighting.GlobalShadows = true
            end
        end },
        { kind = "toggle", key = "RemoveEffects", label = "Remove Effects", cb = function(state)
            if state then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") then
                        obj.Enabled = false
                    end
                end
            end
        end },
        { kind = "toggle", key = "RemoveLava", label = "Remove Lava", cb = function(state)
            if state then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "lava") or string.find(string.lower(obj.Name), "magma")) then
                        obj.CanTouch = false
                        obj.Transparency = 0.8
                    end
                end
            end
        end },
        { kind = "toggle", key = "ReduceGraphics", label = "Reduce Graphics", cb = function(state)
            if state then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        obj.Material = Enum.Material.SmoothPlastic
                        obj.Reflectance = 0
                    elseif obj:IsA("Decal") or obj:IsA("Texture") then
                        obj.Transparency = 1
                    end
                end
            end
        end },
        { kind = "toggle", key = "BlackScreen", label = "Black Screen", cb = function(state)
            if state then
                setFeatureState("WhiteScreen", false, true)
                if WhiteScreenFrame then WhiteScreenFrame.Visible = false end
            end
            if BlackScreenFrame then BlackScreenFrame.Visible = state end
        end },
        { kind = "toggle", key = "WhiteScreen", label = "White Screen", cb = function(state)
            if state then
                setFeatureState("BlackScreen", false, true)
                if BlackScreenFrame then BlackScreenFrame.Visible = false end
            end
            if WhiteScreenFrame then WhiteScreenFrame.Visible = state end
        end },
        { kind = "toggle", key = "StretchScreen", label = "Stretch Screen", cb = function(state)
            local cam = Workspace.CurrentCamera
            if cam then
                cam.FieldOfView = state and 105 or 70
            end
        end },
        { kind = "cycle", prefix = "Font", choices = fontNames, cb = function(_, idx)
            local entry = fontsList[idx]
            if entry and _G.ApplyUIFont then _G.ApplyUIFont(entry.enum) end
        end },
        { kind = "cycle", prefix = "Theme", choices = { "White", "Purple", "Red", "Cyan", "Green", "Blue", "Yellow", "Orange", "Pink", "Gold" }, cb = function(choice)
            if _G.ApplyTheme then _G.ApplyTheme(choice) end
        end },
        { kind = "cycle", prefix = "Anim", choices = { "Pop", "Bounce", "SlideUp", "SlideDown", "ZoomSmooth", "Fade" }, cb = function(choice)
            if _G.SpookySetUIAnimation then _G.SpookySetUIAnimation(choice, 0.28) end
        end },
        { kind = "action", label = "Save Config",  cb = saveConfigToFile },
        { kind = "action", label = "Reset Config", cb = resetAllConfig },
    })

    local uiSlidersCard = makeCard(page, "UI Scale & Wallpaper", 112, y)
    createSlider(uiSlidersCard, "UI Scale", 0.50, 1.25, currentBaseScale, true, 0.05, "x", function(val)
        userCustomScale = val
        currentBaseScale = val
        if UIScale then UIScale.Scale = val end
    end, UDim2.new(0, 6, 0, 28))
    createSlider(uiSlidersCard, "Wallpaper Opacity", 0, 1, 0.85, true, 0.05, "", function(val)
        local wp = getgenv().SpookyUIWallpaper
        if wp then wp.ImageTransparency = 1 - val end
    end, UDim2.new(0, 6, 0, 68))
    y = y + 120
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ----------------------------------------------------------------------------
-- [15] TAB UTILITIES
-- ----------------------------------------------------------------------------
local function serverHop(lowServer)
    notifyToggle(lowServer and "Hopping Low Server..." or "Server Hopping...", true)
    task.spawn(function()
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100", game.PlaceId, lowServer and "Asc" or "Desc")
        local ok, raw = pcall(function() return game:HttpGet(url) end)
        if ok and raw then
            local decOk, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if decOk and data and data.data then
                for _, srv in ipairs(data.data) do
                    if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
                        return
                    end
                end
            end
        end
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)
end

local function sendDiscordWebhook(title, desc)
    local url = Config.WebhookURL
    if not url or url == "" or not string.find(url, "discord") then return end
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if not req then return end
    pcall(function()
        req({
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({
                username = "Project Spooky BF",
                embeds = {{
                    title = title,
                    description = desc,
                    color = 10846463
                }}
            })
        })
    end)
end

do
    local page = createScrollPage("Utilities_Page", 490)
    local y = 6

    local materials = { "Scrap Metal", "Leather", "Angel Wings", "Magma Ore", "Fish Tail", "Mystic Droplet", "Vampire Fang", "Radioactive Material", "Demonic Wisp", "Conjured Cocoa", "Dragon Scale", "Mini Tusk" }

    _, y = buildGridCard(page, "[15] Utilities, Safety & Automation", y, {
        { kind = "toggle", key = "AntiAFK",                  label = "Anti-AFK" },
        { kind = "toggle", key = "AutoRejoin",               label = "Auto Rejoin" },
        { kind = "toggle", key = "AutoExecute",              label = "Auto Execute", cb = function(state)
            if state and queue_on_teleport then
                pcall(queue_on_teleport, [[print("[Spooky BF] Auto Executed on Teleport")]])
            end
        end },
        { kind = "toggle", key = "DiscordWebhook",           label = "Discord Webhook" },
        { kind = "toggle", key = "AutoFarmSelectedMaterial", label = "Auto Farm Selected Material" },
        { kind = "cycle",  prefix = "Mat", choices = materials, cb = function(c) Config.SelectedMaterial = c end },
        { kind = "toggle", key = "AutoQuestBypass",          label = "Auto Quest Bypass" },
        { kind = "toggle", key = "AutoSelectWeapon",         label = "Auto Select Weapon" },
        { kind = "toggle", key = "AutoSelectTarget",         label = "Auto Select Target" },
        { kind = "toggle", key = "SafeMode",                 label = "Safe Mode" },
        { kind = "action", label = "Server Hop", cb = function() serverHop(false) end },
        { kind = "action", label = "Hop Low Player Server", cb = function() serverHop(true) end },
    })

    local whCard = makeCard(page, "Discord Webhook & Safe Mode HP", 118, y)
    createTextBox(whCard, "Paste Discord Webhook URL...", Config.WebhookURL, UDim2.new(1, -12, 0, 28), UDim2.new(0, 6, 0, 28), function(txt)
        Config.WebhookURL = txt
        notifyToggle("Webhook Updated", true)
    end)
    createSlider(whCard, "Safe Mode Retreat HP %", 10, 75, Config.SafeModeHP, false, 5, "%", function(v)
        Config.SafeModeHP = v
    end, UDim2.new(0, 6, 0, 64))
    y = y + 126
    page.CanvasSize = UDim2.new(0, 0, 0, y + 12)
end

-- ============================================================================
-- 14. VÒNG LẶP THỰC THI TẤT CẢ TÍNH NĂNG (BACKGROUND RUNNERS)
-- ============================================================================

-- Anti-AFK mặc định bật sẵn bảo vệ tài khoản
setFeatureState("AntiAFK", true, true)
registerConnection(LocalPlayer.Idled:Connect(function()
    if FeatureStates["AntiAFK"] then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- Auto Rejoin khi mất kết nối / bị kick
registerConnection(game:GetService("CoreGui").RobloxPromptGui.promptOverlay.ChildAdded:Connect(function(child)
    if FeatureStates["AutoRejoin"] and child.Name == "ErrorPrompt" then
        task.wait(1.5)
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end
end))

-- Infinite Jump Listener
registerConnection(UserInputService.JumpRequest:Connect(function()
    if FeatureStates["InfiniteJump"] then
        local hum = getHumanoid()
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

-- Stepped Loop: NoClip, Movement Modifiers, Fly, Infinite Energy/Soru
local flyBV, flyBG
registerConnection(RunService.Stepped:Connect(function()
    if not isCurrentSession() then return end
    local char = LocalPlayer.Character
    local hum = getHumanoid()
    local hrp = getHRP()
    if not char or not hum or not hrp then return end

    -- Tự động bật NoClip khi đang dùng bất kỳ chế độ Auto Farm / Tween nào
    local autoNoClip = FeatureStates["NoClip"]
        or FeatureStates["AutoFarmLevel"]
        or FeatureStates["AutoFarmBoss"]
        or FeatureStates["AutoFarmAllBosses"]
        or FeatureStates["AutoFarmNearestMob"]
        or FeatureStates["AutoFarmMastery"]
        or FeatureStates["AutoFarmFruitMastery"]
        or FeatureStates["AutoFarmSwordMastery"]
        or FeatureStates["AutoFarmGunMastery"]
        or FeatureStates["AutoFarmMaterial"]
        or FeatureStates["AutoFarmEliteHunter"]
        or FeatureStates["AutoRaid"]
        or FeatureStates["AutoSeaBeast"]
        or FeatureStates["AutoLeviathanHunt"]

    if autoNoClip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end

    if FeatureStates["WalkSpeedModifier"] then
        hum.WalkSpeed = Config.WalkSpeed
    end
    if FeatureStates["JumpPowerModifier"] then
        hum.UseJumpPower = true
        hum.JumpPower = Config.JumpPower
    end
    if FeatureStates["InfiniteEnergy"] then
        local energy = char:FindFirstChild("Energy")
        if energy and energy:IsA("NumberValue") then
            energy.Value = energy.MaxValue
        end
    end
    if FeatureStates["InfiniteSoru"] then
        pcall(function()
            for _, v in ipairs(getgc(true)) do
                if type(v) == "table" and rawget(v, "SoruCooldown") then
                    rawset(v, "SoruCooldown", 0)
                end
            end
        end)
    end

    -- Fly Controller
    if FeatureStates["Fly"] then
        if not flyBV or not flyBV.Parent then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(9e4, 9e4, 9e4)
            flyBV.Parent = hrp
        end
        if not flyBG or not flyBG.Parent then
            flyBG = Instance.new("BodyGyro")
            flyBG.MaxTorque = Vector3.new(9e4, 9e4, 9e4)
            flyBG.P = 9e4
            flyBG.Parent = hrp
        end
        local cam = Workspace.CurrentCamera
        local moveDir = hum.MoveDirection
        flyBG.CFrame = cam.CFrame
        if moveDir.Magnitude > 0 then
            flyBV.Velocity = (cam.CFrame.LookVector * (moveDir:Dot(cam.CFrame.LookVector)) + cam.CFrame.RightVector * (moveDir:Dot(cam.CFrame.RightVector))).Unit * Config.FlySpeed
        else
            flyBV.Velocity = Vector3.zero
        end
    else
        if flyBV then flyBV:Destroy() flyBV = nil end
        if flyBG then flyBG:Destroy() flyBG = nil end
    end
end))

-- RenderStepped Loop: Aimbot, Camera Lock, Spectate
registerConnection(RunService.RenderStepped:Connect(function()
    if not isCurrentSession() then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end

    if FeatureStates["SpectatePlayer"] and Config.SelectedPlayer ~= "" then
        local targetPlr = Players:FindFirstChild(Config.SelectedPlayer)
        if targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChildOfClass("Humanoid") then
            cam.CameraSubject = targetPlr.Character:FindFirstChildOfClass("Humanoid")
        end
    end

    if FeatureStates["Aimbot"] or FeatureStates["CameraLock"] then
        local closestRoot = nil
        local shortestDist = Config.AimFOV
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if not FeatureStates["IgnoreSameTeam"] or plr.Team ~= LocalPlayer.Team then
                    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                    local part = plr.Character:FindFirstChild(Config.AimPart) or plr.Character:FindFirstChild("HumanoidRootPart")
                    if hum and part and hum.Health > 0 then
                        local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local mag = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            if mag < shortestDist then
                                shortestDist = mag
                                closestRoot = part
                            end
                        end
                    end
                end
            end
        end

        if closestRoot then
            cam.CFrame = CFrame.new(cam.CFrame.Position, closestRoot.Position)
        end
    end
end))

-- Vòng lặp cập nhật Home Stats & ESP định kỳ (0.75s)
task.spawn(function()
    while isCurrentSession() do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            local lvl = data and data:FindFirstChild("Level") and data.Level.Value or 1
            local beli = data and data:FindFirstChild("Beli") and data.Beli.Value or 0
            local frag = data and data:FindFirstChild("Fragments") and data.Fragments.Value or 0
            local race = data and data:FindFirstChild("Race") and data.Race.Value or "Human"
            local fruit = data and data:FindFirstChild("DevilFruit") and data.DevilFruit.Value or "None"
            if fruit == "" then fruit = "None" end
            local seaTxt = World1 and "Sea 1" or (World2 and "Sea 2" or (World3 and "Sea 3" or "Sub-Place"))

            if playerLevelLbl then playerLevelLbl.Text = string.format("Lv. %s  •  %s", tostring(lvl), seaTxt) end
            if playerBeliLbl then playerBeliLbl.Text = string.format("$%s  •  %sf", tostring(beli), tostring(frag)) end
            if playerRaceLbl then playerRaceLbl.Text = string.format("%s  •  %s", tostring(race), tostring(fruit)) end
            local ls = LocalPlayer:FindFirstChild("leaderstats")
            local bounty = ls and ls:FindFirstChild("Bounty/Honor") and ls["Bounty/Honor"].Value or 0
            local teamName = LocalPlayer.Team and LocalPlayer.Team.Name or "Pirates"
            if playerBountyLbl then playerBountyLbl.Text = string.format("%s  •  %s", tostring(bounty), teamName) end
        end)

        pcall(refreshAllESP)
        task.wait(0.75)
    end
end)

-- Vòng lặp Farm Chính (Level, Boss, Mastery, Nearest Mob, Material, Elite Hunter, Raid, Sea Events)
task.spawn(function()
    while isCurrentSession() do
        task.wait(0.12)
        pcall(function()
            local char = LocalPlayer.Character
            local hum = getHumanoid()
            local hrp = getHRP()
            if not char or not hum or not hrp or hum.Health <= 0 then return end

            -- Safe Mode Check
            if FeatureStates["SafeMode"] then
                local hpPct = (hum.Health / math.max(1, hum.MaxHealth)) * 100
                if hpPct <= Config.SafeModeHP then
                    tweenToCFrame(hrp.CFrame + Vector3.new(0, 350, 0), 400)
                    return
                end
            end

            -- Auto Haki
            if FeatureStates["AutoBusoHaki"] then ensureBusoHaki() end
            if FeatureStates["AutoObservationHaki"] then ensureKenHaki() end

            -- Auto Activate Race Skill
            if FeatureStates["AutoActivateRaceSkill"] then
                fireCommE("ActivateAbility")
                invokeCommF("RaceV4", "Activate")
            end

            -- Fast Attack độc lập nếu bật
            if FeatureStates["FastAttack"] then
                performFastAttack()
            end

            -- Kill Aura
            if FeatureStates["KillAura"] then
                ensureBusoHaki()
                equipWeaponByMode(Config.SelectedWeapon)
                performFastAttack()
            end

            -- 1. Auto Farm Level / Auto Quest
            if FeatureStates["AutoFarmLevel"] then
                local qName, qIdx, mobName, questCF, mobSpawnCF = getLevelQuestInfo()
                local questGui = PlayerGui:FindFirstChild("Main") and PlayerGui.Main:FindFirstChild("Quest")
                local hasQuest = questGui and questGui.Visible

                if not FeatureStates["AutoQuestBypass"] and not hasQuest then
                    if (hrp.Position - questCF.Position).Magnitude > 12 then
                        tweenToCFrame(questCF)
                    else
                        invokeCommF("StartQuest", qName, qIdx)
                    end
                else
                    local targetMob = nil
                    local enemies = Workspace:FindFirstChild("Enemies")
                    if enemies then
                        for _, mob in ipairs(enemies:GetChildren()) do
                            local mHum = mob:FindFirstChildOfClass("Humanoid")
                            local mRoot = mob:FindFirstChild("HumanoidRootPart")
                            if mob.Name == mobName and mHum and mRoot and mHum.Health > 0 then
                                targetMob = mob
                                break
                            end
                        end
                    end

                    if targetMob then
                        local mRoot = targetMob.HumanoidRootPart
                        local mHum = targetMob:FindFirstChildOfClass("Humanoid")
                        ensureBusoHaki()

                        -- Chuyển vũ khí Mastery nếu HP quái thấp
                        if (FeatureStates["AutoFarmFruitMastery"] or FeatureStates["AutoFarmGunMastery"] or FeatureStates["AutoFarmSwordMastery"])
                            and (mHum.Health / math.max(1, mHum.MaxHealth)) * 100 <= Config.MasteryHealthPct then
                            if FeatureStates["AutoFarmFruitMastery"] then equipWeaponByMode("Blox Fruit")
                            elseif FeatureStates["AutoFarmGunMastery"] then equipWeaponByMode("Gun")
                            elseif FeatureStates["AutoFarmSwordMastery"] then equipWeaponByMode("Sword") end
                        else
                            equipWeaponByMode(Config.SelectedWeapon)
                        end

                        tweenToCFrame(mRoot.CFrame * CFrame.new(0, Config.FarmDistance, 0))
                        if FeatureStates["BringMobs"] then
                            bringEnemiesTo(mRoot.Position, mobName)
                        end
                        performFastAttack()
                    else
                        tweenToCFrame(mobSpawnCF * CFrame.new(0, Config.FarmDistance, 0))
                    end
                end
                return
            end

            -- 2. Auto Farm Nearest Mob / Mastery / Material
            if FeatureStates["AutoFarmNearestMob"] or FeatureStates["AutoFarmMastery"]
                or FeatureStates["AutoFarmFruitMastery"] or FeatureStates["AutoFarmSwordMastery"]
                or FeatureStates["AutoFarmGunMastery"] or FeatureStates["AutoFarmMaterial"]
                or FeatureStates["AutoFarmSelectedMaterial"] then
                local enemies = Workspace:FindFirstChild("Enemies")
                local nearest, bestDist = nil, math.huge
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        local mHum = mob:FindFirstChildOfClass("Humanoid")
                        local mRoot = mob:FindFirstChild("HumanoidRootPart")
                        if mHum and mRoot and mHum.Health > 0 then
                            local d = (mRoot.Position - hrp.Position).Magnitude
                            if d < bestDist then
                                bestDist = d
                                nearest = mob
                            end
                        end
                    end
                end
                if nearest then
                    ensureBusoHaki()
                    if FeatureStates["AutoFarmFruitMastery"] then equipWeaponByMode("Blox Fruit")
                    elseif FeatureStates["AutoFarmSwordMastery"] then equipWeaponByMode("Sword")
                    elseif FeatureStates["AutoFarmGunMastery"] then equipWeaponByMode("Gun")
                    else equipWeaponByMode(Config.SelectedWeapon) end

                    local mRoot = nearest.HumanoidRootPart
                    tweenToCFrame(mRoot.CFrame * CFrame.new(0, Config.FarmDistance, 0))
                    if FeatureStates["BringMobs"] then
                        bringEnemiesTo(mRoot.Position, nearest.Name)
                    end
                    performFastAttack()
                end
                return
            end

            -- 3. Auto Farm Boss / All Bosses / Elite Hunter
            if FeatureStates["AutoFarmBoss"] or FeatureStates["AutoFarmAllBosses"] or FeatureStates["AutoFarmEliteHunter"] then
                if FeatureStates["AutoFarmEliteHunter"] then
                    invokeCommF("EliteHunter")
                end
                local enemies = Workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        local mHum = mob:FindFirstChildOfClass("Humanoid")
                        local mRoot = mob:FindFirstChild("HumanoidRootPart")
                        if mHum and mRoot and mHum.Health > 0 then
                            local isElite = string.find(mob.Name, "Diablo") or string.find(mob.Name, "Deandre") or string.find(mob.Name, "Urban")
                            local isBoss = string.find(mob.Name, "Boss") or mHum.MaxHealth >= 25000
                            if (FeatureStates["AutoFarmEliteHunter"] and isElite) or ((FeatureStates["AutoFarmBoss"] or FeatureStates["AutoFarmAllBosses"]) and isBoss) then
                                ensureBusoHaki()
                                equipWeaponByMode(Config.SelectedWeapon)
                                tweenToCFrame(mRoot.CFrame * CFrame.new(0, Config.FarmDistance + 4, 0))
                                performFastAttack()
                                return
                            end
                        end
                    end
                end
            end

            -- 4. Auto Raid / Auto Complete Raid / Auto Farm Raid Boss
            if FeatureStates["AutoRaid"] or FeatureStates["AutoCompleteRaid"] or FeatureStates["AutoFarmRaidBoss"] then
                local enemies = Workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        local mHum = mob:FindFirstChildOfClass("Humanoid")
                        local mRoot = mob:FindFirstChild("HumanoidRootPart")
                        if mHum and mRoot and mHum.Health > 0 then
                            ensureBusoHaki()
                            equipWeaponByMode(Config.SelectedWeapon)
                            tweenToCFrame(mRoot.CFrame * CFrame.new(0, Config.FarmDistance + 6, 0))
                            bringEnemiesTo(mRoot.Position)
                            performFastAttack()
                            return
                        end
                    end
                end
                -- Chuyển đảo kế tiếp trong Raid
                local map = Workspace:FindFirstChild("Map")
                local raidMap = map and map:FindFirstChild("RaidMap")
                if raidMap then
                    for idx = 5, 1, -1 do
                        local isl = raidMap:FindFirstChild("Island " .. idx)
                        local part = isl and isl:FindFirstChildWhichIsA("BasePart")
                        if part then
                            tweenToCFrame(part.CFrame * CFrame.new(0, 45, 0))
                            break
                        end
                    end
                end
            end

            -- 5. Auto Sea Events (Sea Beast, Leviathan, Pirate Ship)
            if FeatureStates["AutoSeaBeast"] or FeatureStates["AutoLeviathanHunt"] or FeatureStates["AutoSeaEventFarm"] then
                local seaBeasts = Workspace:FindFirstChild("SeaBeasts")
                if seaBeasts then
                    for _, sb in ipairs(seaBeasts:GetChildren()) do
                        local root = sb:FindFirstChild("HumanoidRootPart") or sb:FindFirstChildWhichIsA("BasePart")
                        if root then
                            ensureBusoHaki()
                            equipWeaponByMode("Blox Fruit")
                            tweenToCFrame(root.CFrame * CFrame.new(0, 45, 0))
                            performFastAttack()
                            return
                        end
                    end
                end
            end
        end)
    end
end)

-- Vòng lặp Quản Lý Fruit, Raid Chip, Shop, Stats, Special Collectibles & FISHING SYSTEM (1.0s)
local lastFruitNotified = ""
local fishCycleCount = 0
task.spawn(function()
    while isCurrentSession() do
        task.wait(1.0)
        pcall(function()
            -- A. Fruit System
            if FeatureStates["FruitNotifier"] or FeatureStates["AutoFindFruit"] or FeatureStates["AutoCollectFruit"]
                or FeatureStates["AutoBringFruit"] or FeatureStates["AutoTeleportToFruit"] then
                local foundFruit = nil
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if string.find(string.lower(obj.Name), "fruit") then
                        local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                        if handle then
                            foundFruit = obj
                            if FeatureStates["FruitNotifier"] and lastFruitNotified ~= obj.Name then
                                lastFruitNotified = obj.Name
                                notifyToggle("Fruit Spawned: " .. obj.Name, true)
                                sendDiscordWebhook("Devil Fruit Spawned!", "Detected **" .. obj.Name .. "** in current server!")
                            end
                            if FeatureStates["AutoBringFruit"] then
                                local hrp = getHRP()
                                if hrp then handle.CFrame = hrp.CFrame end
                            end
                            if FeatureStates["AutoCollectFruit"] or FeatureStates["AutoTeleportToFruit"] or FeatureStates["AutoFindFruit"] then
                                tweenToCFrame(handle.CFrame)
                            end
                            break
                        end
                    end
                end
                if not foundFruit and FeatureStates["ServerHopForFruit"] then
                    serverHop(false)
                end
            end

            if FeatureStates["AutoStoreFruit"] then
                local bp = LocalPlayer:FindFirstChild("Backpack")
                local char = LocalPlayer.Character
                for _, container in ipairs({ bp, char }) do
                    if container then
                        for _, item in ipairs(container:GetChildren()) do
                            if item:IsA("Tool") and string.find(item.Name, "Fruit") then
                                local originalName = item:GetAttribute("OriginalName") or item.Name
                                invokeCommF("StoreFruit", originalName, item)
                            end
                        end
                    end
                end
            end

            if FeatureStates["AutoBuyRandomFruit"] or FeatureStates["AutoBuyFruit"] then
                invokeCommF("Cousin", "Buy")
            end

            if FeatureStates["AutoBuyFruitStock"] then
                local stock = invokeCommF("GetFruits")
                if type(stock) == "table" then
                    for _, f in ipairs(stock) do
                        if f.OnSale and f.Name then
                            invokeCommF("PurchaseRawFruit", f.Name, false)
                        end
                    end
                end
            end

            if FeatureStates["AutoBuyMirageStock"] then
                local stock = invokeCommF("GetFruits", true)
                if type(stock) == "table" then
                    for _, f in ipairs(stock) do
                        if f.OnSale and f.Name then
                            invokeCommF("PurchaseRawFruit", f.Name, true)
                        end
                    end
                end
            end

            -- B. Raid Chip & Awakening
            if FeatureStates["AutoBuyRaidChip"] or FeatureStates["AutoBuyRaidChipShop"] then
                invokeCommF("RaidsNpc", "Select", Config.SelectedRaidChip)
            end
            if FeatureStates["AutoLawRaid"] then
                invokeCommF("BlackbeardReward", "Microchip", "2")
            end
            if FeatureStates["AutoAwakening"] then
                invokeCommF("Awakener", "Check")
                invokeCommF("Awakener", "Awaken")
            end

            -- C. Shop & Stats
            if FeatureStates["AutoBuyFightingStyle"] then
                invokeCommF("Buy" .. Config.SelectedStyle)
            end
            if FeatureStates["AutoBuyLegendarySword"] then
                invokeCommF("LegendarySwordDealer", "1")
                invokeCommF("LegendarySwordDealer", "2")
                invokeCommF("LegendarySwordDealer", "3")
            end
            if FeatureStates["AutoBuyBuso"] then invokeCommF("BuyHaki", "Buso") end
            if FeatureStates["AutoBuyGeppo"] then invokeCommF("BuyHaki", "Geppo") end
            if FeatureStates["AutoBuySoru"] then invokeCommF("BuyHaki", "Soru") end
            if FeatureStates["AutoBuyKen"] then invokeCommF("BuyHaki", "Ken") end
            if FeatureStates["AutoBuyAuraColor"] then
                invokeCommF("ColorsDealer", "1")
                invokeCommF("ColorsDealer", "2")
            end
            if FeatureStates["AutoSpendStats"] then
                invokeCommF("AddPoint", Config.SelectedStat, 3)
            end

            -- D. Special Items & Race V2/V3/V4
            if FeatureStates["AutoCollectBones"] then
                invokeCommF("Bones", "Buy", 1, 1)
            end
            if FeatureStates["AutoRaceV2"] then
                invokeCommF("Alchemist", "1")
                invokeCommF("Alchemist", "2")
            end
            if FeatureStates["AutoRaceV3"] then
                invokeCommF("Wenlocktoad", "1")
                invokeCommF("Wenlocktoad", "2")
            end
            if FeatureStates["AutoObtainCDK"] then
                invokeCommF("CDKQuest", "Progress", "Good")
                invokeCommF("CDKQuest", "Progress", "Evil")
            end
            if FeatureStates["AutoObtainTTK"] then
                invokeCommF("MysteriousMan", "1")
                invokeCommF("MysteriousMan", "2")
            end

            -- E. [13] FISHING SYSTEM (AUTO FISHING + AUTO SELL FISH)
            if FeatureStates["AutoBuyBait"] or FeatureStates["AutoBuyBaitShop"] then
                invokeCommF("Fishing", "BuyBait", Config.SelectedBait, 5)
                invokeCommF("BuyBait", Config.SelectedBait, 5)
            end

            if FeatureStates["AutoFishingQuest"] then
                invokeCommF("Fishing", "StartQuest")
                invokeCommF("FishingQuest", "Accept")
            end

            if FeatureStates["AutoCompleteFishingQuest"] then
                invokeCommF("Fishing", "CompleteQuest")
                invokeCommF("FishingQuest", "Claim")
            end

            if FeatureStates["AutoSelectFishingRod"] or FeatureStates["AutoFishing"] then
                local char = LocalPlayer.Character
                local hum = getHumanoid()
                local bp = LocalPlayer:FindFirstChild("Backpack")
                if char and hum and bp then
                    local currentRod = nil
                    for _, t in ipairs(char:GetChildren()) do
                        if t:IsA("Tool") and string.find(string.lower(t.Name), "rod") then
                            currentRod = t
                            break
                        end
                    end
                    if not currentRod then
                        for _, t in ipairs(bp:GetChildren()) do
                            if t:IsA("Tool") and string.find(string.lower(t.Name), "rod") then
                                if Config.SelectedRod == "Auto Best Rod" or t.Name == Config.SelectedRod then
                                    pcall(function() hum:EquipTool(t) end)
                                    currentRod = t
                                    break
                                end
                            end
                        end
                    end

                    if FeatureStates["AutoFishing"] and currentRod then
                        pcall(function() currentRod:Activate() end)
                        invokeCommF("Fishing", "Cast")
                        invokeCommF("Fishing", "Reel")
                        fishCycleCount += 1
                    end
                end
            end

            if FeatureStates["AutoSellFish"] then
                local bp = LocalPlayer:FindFirstChild("Backpack")
                local fishInBag = 0
                if bp then
                    for _, item in ipairs(bp:GetChildren()) do
                        local lower = string.lower(item.Name)
                        if string.find(lower, "fish") or string.find(lower, "shark") or string.find(lower, "tuna")
                            or string.find(lower, "salmon") or string.find(lower, "crab") or string.find(lower, "squid") then
                            fishInBag += 1
                        end
                    end
                end
                if fishInBag >= (Config.FishSellThreshold or 10) or fishCycleCount >= (Config.FishSellThreshold or 10) then
                    fishCycleCount = 0
                    sellAllFishNow()
                end
            end
        end)
    end
end)

-- ============================================================================
-- 15. TỰ ĐỘNG TẢI CONFIG ĐÃ LƯU & HOÀN TẤT KHỞI ĐỘNG
-- ============================================================================
pcall(function()
    if readfile and isfile and isfile(CONFIG_FILE_NAME) then
        local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE_NAME))
        if type(decoded) == "table" then
            if decoded.theme and _G.ApplyTheme then
                _G.ApplyTheme(decoded.theme)
            end
            if type(decoded.config) == "table" then
                for k, v in pairs(decoded.config) do
                    Config[k] = v
                end
            end
            if type(decoded.features) == "table" then
                for k, v in pairs(decoded.features) do
                    if v == true and k ~= "BlackScreen" and k ~= "WhiteScreen" then
                        setFeatureState(k, true, false)
                    end
                end
            end
            if _G.Spooky_Log then _G.Spooky_Log("Loaded Saved Config") end
        end
    end
end)

if _G.SpookyFinishStartup then
    _G.SpookyFinishStartup()
end
