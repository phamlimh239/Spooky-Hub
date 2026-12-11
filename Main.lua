-- ============================================================================
-- PROJECT SPOOKY | BLOX FRUITS FULL SUITE (ALL 15 MODULES + BONE, KATA & LEVEL)
-- UI Framework: Project Spooky (Cleaned & Modularized for Zero Local-Limit)
-- ============================================================================

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local HttpService      = game:GetService("HttpService")
local Lighting         = game:GetService("Lighting")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local Workspace        = game:GetService("Workspace")
local VirtualUser      = game:GetService("VirtualUser")
local TeleportService  = game:GetService("TeleportService")
local GuiService       = game:GetService("GuiService")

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
    for _, name in ipairs({ "Spooky_GUI", "Spooky_LoadingGui", "Spooky_MobileToggle", "Spooky_OverlayScreen" }) do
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
    aura.Size = UDim2.new(0, 68, 0, 68)
    aura.Position = UDim2.new(0, 26, 0, 22)
    aura.BackgroundTransparency = 1
    aura.Image = "rbxassetid://124747708335361"
    aura.ImageColor3 = Color3.fromRGB(165, 120, 255)
    aura.ImageTransparency = 0.55
    Instance.new("UICorner", aura).CornerRadius = UDim.new(1, 0)

    local logo = Instance.new("ImageLabel", panel)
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
    tag.Text = "B L O X   F R U I T S   S U I T E"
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
    verBadge.Size = UDim2.new(0, 74, 0, 16)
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
    status.Text = "Loading 15 Blox Fruits modules..."
    status.TextSize = 12
    status.TextColor3 = Color3.fromRGB(180, 190, 215)
    status.TextXAlignment = Enum.TextXAlignment.Left

    local pctLbl = Instance.new("TextLabel", panel)
    pctLbl.Position = UDim2.new(1, -85, 0, 108)
    pctLbl.Size = UDim2.new(0, 55, 0, 18)
    pctLbl.BackgroundTransparency = 1
    pctLbl.Font = Enum.Font.GothamBold
    pctLbl.Text = "25%"
    pctLbl.TextSize = 12
    pctLbl.TextColor3 = Color3.fromRGB(165, 140, 255)
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right

    local track = Instance.new("Frame", panel)
    track.Position = UDim2.fromOffset(30, 134)
    track.Size = UDim2.new(1, -60, 0, 6)
    track.BackgroundColor3 = Color3.fromRGB(22, 24, 36)
    track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.fromScale(0.25, 1)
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

    local footer = Instance.new("TextLabel", panel)
    footer.Position = UDim2.fromOffset(30, 166)
    footer.Size = UDim2.new(0.55, 0, 0, 22)
    footer.BackgroundTransparency = 1
    footer.Font = Enum.Font.GothamMedium
    footer.Text = "PHASE 01 / ATTACHING MODULES"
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
    Instance.new("UICorner", skip).CornerRadius = UDim.new(0, 6)

    TweenService:Create(panel, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        GroupTransparency = 0,
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()
    TweenService:Create(scale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

    local finished = false
    local function finish()
        if finished then return end
        finished = true
        pctLbl.Text = "100%"
        pctLbl.TextColor3 = Color3.fromRGB(120, 255, 180)
        status.Text = "All 15 modules ready!"
        footer.Text = "SPOOKY / READY"
        TweenService:Create(fill, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            Size = UDim2.fromScale(1, 1)
        }):Play()
        task.delay(0.22, function()
            if not isCurrentSession() then
                pcall(function() blur:Destroy() end)
                gui:Destroy()
                return
            end
            TweenService:Create(blur, TweenInfo.new(0.25), { Size = 0 }):Play()
            TweenService:Create(shade, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(panel, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                GroupTransparency = 1,
                Position = UDim2.new(0.5, 0, 0.5, -20)
            }):Play()
            task.delay(0.28, function()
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
        task.delay(math.max(0, 0.45 - (os.clock() - began)), finish)
    end
    skip.Activated:Connect(finish)
end

-- ============================================================================
-- 2. HỆ THỐNG DỌN DẸP & TRẠNG THÁI CHUNG
-- ============================================================================
local function clearAllESP()
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst.Name == "Spooky_ESP_Tag" or inst.Name == "Spooky_ESP_HL" then
            pcall(function() inst:Destroy() end)
        end
    end
end

local function performFullScriptShutdown()
    _G.Spooky_Session = nil
    _G.Spooky_Loaded = false
    for _, conn in ipairs(ActiveScriptConnections) do
        if conn and conn.Disconnect then
            pcall(function() conn:Disconnect() end)
        end
    end
    table.clear(ActiveScriptConnections)
    pcall(function()
        local char = LocalPlayer.Character
        local pt = char and char:FindFirstChild("PartTele")
        if pt then pt:Destroy() end
    end)
    pcall(clearAllESP)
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

local CurrentTheme = "White"
_G.SpookyThemedElements = { AllHeaderEmblems = {}, AllTextLabels = {} }
local FeatureStates    = {}
local FeatureCallbacks = {}
local ToggleButtons    = {}
Spooky.ToggleCopies    = {}
_G.FeatureStates       = FeatureStates
_G.FeatureCallbacks    = FeatureCallbacks

-- Cấu hình giá trị số / lựa chọn (Slider & CycleButton)
local ConfigValues = {
    FarmDistance    = 18,
    TweenSpeed      = 350,
    SelectedWeapon  = "Melee",
    SelectedBoss    = "Auto",
    SelectedMaterial= "Auto",
    SelectedRaid    = "Flame",
    SelectedSea     = "Sea 1",
    SelectedIsland  = "Auto",
    SelectedNPC     = "Auto",
    SelectedPlayer  = "Nearest",
    SelectedStat    = "Melee",
    SelectedRod     = "Auto",
    WalkSpeed       = 65,
    JumpPower       = 100,
    FlySpeed        = 120,
    AimbotFOV       = 250,
    SafeHPPercent   = 30,
    StretchRatio    = 0.80,
    WebhookURL      = "",
}
_G.SpookyConfig = ConfigValues

local function updateToggleVisual(name, active)
    for _, data in ipairs(Spooky.ToggleCopies[name] or {}) do
        if data.btn and data.btn.Parent then
            TweenService:Create(data.btn, TweenInfo.new(0.16), {
                BackgroundColor3 = active and Color3.fromRGB(24, 22, 34) or Color3.fromRGB(16, 16, 18)
            }):Play()
            if data.txtLbl then
                TweenService:Create(data.txtLbl, TweenInfo.new(0.16), {
                    TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 215)
                }):Play()
            end
            local curAccent = _G.CurrentAccentColor or Color3.fromRGB(65, 145, 255)
            if data.btnStk then
                TweenService:Create(data.btnStk, TweenInfo.new(0.16), {
                    Color = active and curAccent or Color3.fromRGB(36, 36, 42)
                }):Play()
            end
            if data.switchPill then
                TweenService:Create(data.switchPill, TweenInfo.new(0.16), {
                    BackgroundColor3 = active and curAccent or Color3.fromRGB(24, 24, 32)
                }):Play()
            end
            if data.pillStk then
                TweenService:Create(data.pillStk, TweenInfo.new(0.16), {
                    Color = active and Color3.fromRGB(240, 245, 255) or Color3.fromRGB(45, 45, 58)
                }):Play()
            end
            if data.switchKnob then
                TweenService:Create(data.switchKnob, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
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
        pcall(_G.Spooky_Log, (state and "[ON] " or "[OFF] ") .. tostring(name))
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
-- 3. KHUNG UI CHÍNH & COMPONENT BUILDERS
-- ============================================================================
local UI = {}
local BW = UDim2.new(0, 124, 0, 30)
local X1, X2, X3 = 6, 134, 262

do
    local ScreenGui = Instance.new("ScreenGui")
    Spooky.UI.screen = ScreenGui
    ScreenGui.Name = "Spooky_GUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true
    safeParent(ScreenGui)
    UI.ScreenGui = ScreenGui

    local MAINUIframe = Instance.new("Frame", ScreenGui)
    MAINUIframe.Name = "MainFrame"
    MAINUIframe.Size = UDim2.new(0, 650, 0, 369)
    MAINUIframe.Position = UDim2.new(0.5, 0, 0.5, 0)
    MAINUIframe.AnchorPoint = Vector2.new(0.5, 0.5)
    MAINUIframe.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
    MAINUIframe.BorderSizePixel = 0
    MAINUIframe.Visible = false
    UI.MainFrame = MAINUIframe

    local UIFrameCorner = Instance.new("UICorner", MAINUIframe)
    UIFrameCorner.CornerRadius = UDim.new(0, 8)
    local UIFrameStroke = Instance.new("UIStroke", MAINUIframe)
    UIFrameStroke.Thickness = 1.5
    UIFrameStroke.Color = Color3.fromRGB(9, 9, 13)
    UIFrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local UIFrameWallpaper = Instance.new("ImageLabel", MAINUIframe)
    UIFrameWallpaper.Name = "SpookyUIWallpaper"
    UIFrameWallpaper.Size = UDim2.new(1, 0, 1, 0)
    UIFrameWallpaper.BackgroundTransparency = 1
    UIFrameWallpaper.ScaleType = Enum.ScaleType.Crop
    UIFrameWallpaper.ZIndex = 1
    UIFrameWallpaper.Image = "rbxassetid://98256258425377"
    UIFrameWallpaper.ImageTransparency = 0.15
    Instance.new("UICorner", UIFrameWallpaper).CornerRadius = UIFrameCorner.CornerRadius
    getgenv().SpookyUIWallpaper = UIFrameWallpaper

    local UIScale = Instance.new("UIScale", MAINUIframe)
    UI.UIScale = UIScale
    UI.currentBaseScale = 0.85
    UI.userCustomScale = nil
    UI.lastUIPos = nil

    local function computeScale()
        local camera = workspace.CurrentCamera
        if not camera then return 0.85 end
        local vp = camera.ViewportSize
        local minScale = math.min((vp.X * 0.92) / 650, (vp.Y * 0.90) / 369, 1)
        return math.clamp(minScale * 0.95, 0.35, 1.0)
    end

    local function updateMobileScaling()
        if UI.userCustomScale then
            UI.currentBaseScale = UI.userCustomScale
            UIScale.Scale = UI.userCustomScale
            return
        end
        UI.currentBaseScale = computeScale()
        UIScale.Scale = UI.currentBaseScale
    end
    updateMobileScaling()
    if workspace.CurrentCamera then
        registerConnection(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateMobileScaling))
    end

    local function makeDraggable(dragBars, targetFrame)
        local bars = (typeof(dragBars) == "table") and dragBars or { dragBars }
        local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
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
                                UI.lastUIPos = targetFrame.Position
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
            if input == dragInput and dragging and dragStart and startPos then
                local s = (UIScale and UIScale.Scale > 0.1) and UIScale.Scale or 1
                local delta = (input.Position - dragStart) / s
                targetFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                UI.lastUIPos = targetFrame.Position
            end
        end))
    end

    local topDragHandle = Instance.new("Frame", MAINUIframe)
    topDragHandle.Size = UDim2.new(1, -120, 0, 42)
    topDragHandle.BackgroundTransparency = 1
    topDragHandle.ZIndex = 2

    local leftSideImg = Instance.new("Frame", MAINUIframe)
    leftSideImg.Size = UDim2.new(0, 128, 0, 369)
    leftSideImg.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
    leftSideImg.BorderSizePixel = 0
    Instance.new("UICorner", leftSideImg).CornerRadius = UDim.new(0, 8)
    makeDraggable({ topDragHandle, leftSideImg, MAINUIframe }, MAINUIframe)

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

    local rightSideImg = Instance.new("Frame", MAINUIframe)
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
    changeHudBtn.MouseButton1Click:Connect(function()
        if _G.CycleSpookyTheme then _G.CycleSpookyTheme() end
    end)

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

    -- HOME DASHBOARD
    local titleBanner = Instance.new("ImageLabel", MAINUIframe)
    titleBanner.Size = UDim2.new(0, 390, 0, 85)
    titleBanner.Position = UDim2.new(0, 135, 0, 6)
    titleBanner.BackgroundTransparency = 1
    titleBanner.Image = "rbxassetid://139775297797213"
    titleBanner.ScaleType = Enum.ScaleType.Fit
    titleBanner.ZIndex = 5
    _G.SpookyThemedElements.titleBanner = titleBanner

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
    _G.SpookyThemedElements.playerProfileStroke = pfStroke

    local welcomeLbl = Instance.new("TextLabel", MAINUIframe)
    welcomeLbl.Size = UDim2.new(0, 360, 0, 16)
    welcomeLbl.Position = UDim2.new(0, 150, 0, 176)
    welcomeLbl.BackgroundTransparency = 1
    welcomeLbl.Font = Enum.Font.GothamBold
    welcomeLbl.Text = (LocalPlayer.DisplayName or LocalPlayer.Name) .. " (@" .. LocalPlayer.Name .. ")"
    welcomeLbl.TextSize = 12
    welcomeLbl.TextColor3 = Color3.fromRGB(240, 240, 255)
    welcomeLbl.ZIndex = 5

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

    UI.StatLevelLbl = makeStatCard(HomeStatsContainer, UDim2.new(0, 0, 0, 0),    UDim2.new(0, 172, 0, 42), "LEVEL / SEA", "Lv. -- | Sea --")
    UI.StatBeliLbl  = makeStatCard(HomeStatsContainer, UDim2.new(0, 188, 0, 0),  UDim2.new(0, 172, 0, 42), "BELI / FRAGMENTS", "$0 | 0f")
    UI.StatFishLbl  = makeStatCard(HomeStatsContainer, UDim2.new(0, 0, 0, 48),   UDim2.new(0, 172, 0, 42), "FISHING / SOLD", "Ready (0 Sold)")
    UI.StatTeamLbl  = makeStatCard(HomeStatsContainer, UDim2.new(0, 188, 0, 48), UDim2.new(0, 172, 0, 42), "TEAM / RACE", LocalPlayer.Team and LocalPlayer.Team.Name or "Pirates")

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
    creditsLbl.Text = "Project Spooky UI  •  Full 15-Module Suite"
    creditsLbl.TextSize = 10
    creditsLbl.TextColor3 = Color3.fromRGB(210, 210, 235)
    creditsLbl.ZIndex = 6

    local centerPagesBg = Instance.new("Frame", MAINUIframe)
    centerPagesBg.Size = UDim2.new(0, 404, 0, 369)
    centerPagesBg.Position = UDim2.new(0, 128, 0, 0)
    centerPagesBg.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
    centerPagesBg.BorderSizePixel = 0
    centerPagesBg.ZIndex = 2

    local PagesFolder = Instance.new("Frame", MAINUIframe)
    PagesFolder.Name = "Pages"
    PagesFolder.Size = UDim2.new(0, 404, 0, 353)
    PagesFolder.Position = UDim2.new(0, 128, 0, 8)
    PagesFolder.BackgroundTransparency = 1
    PagesFolder.ZIndex = 8
    UI.PagesFolder = PagesFolder

    function UI.createScrollPage(pageName, canvasHeight)
        local sf = Instance.new("ScrollingFrame")
        sf.Name = pageName
        sf.Size = UDim2.new(1, 0, 1, 0)
        sf.BackgroundTransparency = 1
        sf.BorderSizePixel = 0
        sf.ScrollBarThickness = 4
        sf.ScrollBarImageColor3 = Color3.fromRGB(68, 65, 90)
        sf.CanvasSize = UDim2.new(0, 0, 0, canvasHeight or 450)
        sf.Visible = false
        sf.ZIndex = 8
        sf.ClipsDescendants = true
        sf.Parent = PagesFolder
        return sf
    end

    -- SIDEBAR NAVIGATION (10 TABS CHO TOÀN BỘ 15 CHỨC NĂNG)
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
        { id = "Home",     label = "Home" },
        { id = "Farm",     label = "Auto Farm" },
        { id = "SeaFish",  label = "Sea & Fish" },
        { id = "Fruit",    label = "Fruit & Shop" },
        { id = "Raid",     label = "Raid & Race" },
        { id = "Items",    label = "Sword & Style" },
        { id = "ESP",      label = "ESP System" },
        { id = "Teleport", label = "Teleport" },
        { id = "PvP",      label = "PvP & Move" },
        { id = "Misc",     label = "Perf & Utils" },
    }

    local NavButtons = {}
    local currentActiveTab = "Home"

    local function updateSidebarVisual(selectedId)
        local curAccent = _G.CurrentAccentColor or Color3.fromRGB(140, 115, 235)
        local curBright = _G.CurrentAccentColorBright or Color3.fromRGB(175, 145, 255)
        for id, btnData in pairs(NavButtons) do
            local isSel = (id == selectedId)
            TweenService:Create(btnData.btn, TweenInfo.new(0.14), {
                BackgroundColor3 = isSel and Color3.fromRGB(24, 22, 38) or Color3.fromRGB(12, 12, 17)
            }):Play()
            TweenService:Create(btnData.st, TweenInfo.new(0.14), {
                Color = isSel and curAccent or Color3.fromRGB(30, 28, 40),
                Thickness = isSel and 1.2 or 1
            }):Play()
            TweenService:Create(btnData.ind, TweenInfo.new(0.14), {
                Size = isSel and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 0, 0, 14),
                BackgroundColor3 = curBright,
                BackgroundTransparency = isSel and 0 or 1
            }):Play()
            TweenService:Create(btnData.lbl, TweenInfo.new(0.14), {
                TextColor3 = isSel and curBright or Color3.fromRGB(150, 150, 170)
            }):Play()
        end
    end

    local function showTab(tabId)
        currentActiveTab = tabId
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
    UI.showTab = showTab

    for idx, tdef in ipairs(tabDefinitions) do
        local isDefault = (tdef.id == "Home")
        local btn = Instance.new("TextButton", SidebarScroll)
        btn.Name = tdef.id .. "_Btn"
        btn.Size = UDim2.new(1, -6, 0, 26)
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
        lbl.TextSize = 10
        lbl.TextColor3 = isDefault and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 170)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 10

        NavButtons[tdef.id] = { btn = btn, st = st, ind = ind, lbl = lbl }
        btn.Activated:Connect(function()
            showTab(tdef.id)
        end)
    end

    -- NÚT NỔI THU NHỎ (MOBILE TOGGLE)
    local MobileToggle = Instance.new("ImageButton", ScreenGui)
    _G.SpookyThemedElements.MobileToggle = MobileToggle
    MobileToggle.Name = "Spooky_MobileToggle"
    MobileToggle.Size = UDim2.new(0, 50, 0, 50)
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
                MobileToggle.Position = UDim2.new(
                    toggleStartPos.X.Scale, toggleStartPos.X.Offset + delta.X,
                    toggleStartPos.Y.Scale, toggleStartPos.Y.Offset + delta.Y
                )
            end
        end
    end))
    registerConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            toggleDragging = false
            if toggleMoved then task.delay(0.15, function() toggleMoved = false end) end
        end
    end))

    local function setUIVisibility(visible)
        if not isCurrentSession() then return end
        visible = visible == true
        local scale = tonumber(UI.userCustomScale or UI.currentBaseScale) or 0.85
        MobileToggle.Visible = true
        MAINUIframe.Visible = visible
        UIScale.Scale = scale
    end

    CloseBtn.Activated:Connect(performFullScriptShutdown)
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

    -- THEME SYSTEM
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

    local function revealSpookyUI()
        if not isCurrentSession() or not MAINUIframe.Parent then return end
        setUIVisibility(true)
        showTab("Home")
    end
    if _G.SpookyStartupLoaderFinished then revealSpookyUI() else _G.SpookyOnStartupLoaderFinished = revealSpookyUI end
end

-- ============================================================================
-- 4. BUILDERS CHUẨN HÓA (CARD, TOGGLE, ACTION, SLIDER, CYCLE, AUTO-GRID)
-- ============================================================================
function UI.makeCard(parent, titleText, h, y)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, -10, 0, h)
    card.Position = UDim2.new(0, 5, 0, y)
    card.BackgroundColor3 = Color3.fromRGB(11, 11, 16)
    card.BorderSizePixel = 0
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

    local cardTop = Instance.new("Frame", card)
    cardTop.Size = UDim2.new(1, 0, 0, 22)
    cardTop.BackgroundTransparency = 1

    local spookyHeaderIcon = Instance.new("ImageLabel", cardTop)
    spookyHeaderIcon.Size = UDim2.new(0, 13, 0, 13)
    spookyHeaderIcon.Position = UDim2.new(0, 8, 0.5, -6.5)
    spookyHeaderIcon.BackgroundTransparency = 1
    spookyHeaderIcon.Image = "rbxassetid://124747708335361"
    spookyHeaderIcon.ImageColor3 = Color3.fromRGB(200, 210, 235)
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
    table.insert(_G.SpookyThemedElements.AllTextLabels, hdr)

    local hairline = Instance.new("Frame", card)
    hairline.Size = UDim2.new(1, -16, 0, 1)
    hairline.Position = UDim2.new(0, 8, 0, 22)
    hairline.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
    hairline.BorderSizePixel = 0

    return card
end

function UI.createToggleButton(parent, featureKey, labelText, size, pos, onToggleCallback)
    local btn = Instance.new("TextButton", parent)
    btn.Name = featureKey
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
    btn.Text = ""
    btn.AutoButtonColor = true
    btn.ClipsDescendants = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

    local btnStk = Instance.new("UIStroke", btn)
    btnStk.Color = Color3.fromRGB(36, 36, 42)
    btnStk.Thickness = 1.2

    local txtLbl = Instance.new("TextLabel", btn)
    txtLbl.Size = UDim2.new(1, -34, 1, 0)
    txtLbl.Position = UDim2.new(0, 7, 0, 0)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Font = Enum.Font.GothamBold
    txtLbl.Text = labelText
    txtLbl.TextXAlignment = Enum.TextXAlignment.Left
    txtLbl.TextSize = 10
    txtLbl.TextColor3 = Color3.fromRGB(200, 200, 215)
    txtLbl.TextTruncate = Enum.TextTruncate.AtEnd
    txtLbl.ZIndex = 3
    table.insert(_G.SpookyThemedElements.AllTextLabels, txtLbl)

    local switchPill = Instance.new("Frame", btn)
    switchPill.Size = UDim2.new(0, 22, 0, 12)
    switchPill.Position = UDim2.new(1, -26, 0.5, -6)
    switchPill.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
    switchPill.BorderSizePixel = 0
    switchPill.ZIndex = 3
    Instance.new("UICorner", switchPill).CornerRadius = UDim.new(1, 0)

    local pillStk = Instance.new("UIStroke", switchPill)
    pillStk.Color = Color3.fromRGB(48, 48, 62)
    pillStk.Thickness = 1

    local switchKnob = Instance.new("Frame", switchPill)
    switchKnob.Size = UDim2.new(0, 8, 0, 8)
    switchKnob.Position = UDim2.new(0, 2, 0.5, -4)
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

function UI.createActionButton(parent, labelText, size, pos, onClick)
    local btn = Instance.new("TextButton", parent)
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
    btn.Text = ""
    btn.AutoButtonColor = true
    btn.ClipsDescendants = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

    local aStk = Instance.new("UIStroke", btn)
    aStk.Color = Color3.fromRGB(52, 52, 68)
    aStk.Thickness = 1

    local txtLbl = Instance.new("TextLabel", btn)
    txtLbl.Size = UDim2.new(1, -8, 1, 0)
    txtLbl.Position = UDim2.new(0, 4, 0, 0)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Font = Enum.Font.GothamBold
    txtLbl.Text = labelText
    txtLbl.TextSize = 10
    txtLbl.TextColor3 = Color3.fromRGB(235, 235, 248)
    txtLbl.TextTruncate = Enum.TextTruncate.AtEnd
    txtLbl.ZIndex = 3
    table.insert(_G.SpookyThemedElements.AllTextLabels, txtLbl)

    if onClick then
        btn.Activated:Connect(function()
            task.spawn(function() pcall(onClick) end)
        end)
    end
    return btn
end

function UI.createSlider(parent, labelText, minV, maxV, defV, isFloat, step, suffix, callback, pos)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -12, 0, 36)
    frame.Position = pos or UDim2.new(0, 6, 0, 26)
    frame.BackgroundTransparency = 1

    local titleLbl = Instance.new("TextLabel", frame)
    titleLbl.Size = UDim2.new(0.65, 0, 0, 15)
    titleLbl.Position = UDim2.new(0, 4, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = labelText
    titleLbl.TextSize = 10.5
    titleLbl.TextColor3 = Color3.fromRGB(210, 210, 225)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left

    local sfx = suffix or ""
    local valLbl = Instance.new("TextLabel", frame)
    valLbl.Size = UDim2.new(0.35, -4, 0, 15)
    valLbl.Position = UDim2.new(0.65, 0, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.Text = isFloat and string.format("%.2f%s", defV, sfx) or string.format("%d%s", math.floor(defV), sfx)
    valLbl.TextSize = 10.5
    valLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    valLbl.TextXAlignment = Enum.TextXAlignment.Right

    local track = Instance.new("Frame", frame)
    track.Size = UDim2.new(1, -8, 0, 6)
    track.Position = UDim2.new(0, 4, 0, 22)
    track.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
    track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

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
    knStk.Thickness = 1.4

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

function UI.createCycleButton(parent, prefixText, choices, defaultIdx, size, pos, onChange)
    local currentIdx = defaultIdx or 1
    local btn = Instance.new("TextButton", parent)
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
    btn.Text = ""
    btn.AutoButtonColor = true
    btn.ClipsDescendants = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

    local cStk = Instance.new("UIStroke", btn)
    cStk.Color = Color3.fromRGB(42, 42, 54)
    cStk.Thickness = 1

    local txtLbl = Instance.new("TextLabel", btn)
    txtLbl.Size = UDim2.new(1, -20, 1, 0)
    txtLbl.Position = UDim2.new(0, 7, 0, 0)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Font = Enum.Font.GothamBold
    txtLbl.Text = string.format("%s: %s", prefixText, tostring(choices[currentIdx]))
    txtLbl.TextSize = 10
    txtLbl.TextColor3 = Color3.fromRGB(225, 225, 240)
    txtLbl.TextXAlignment = Enum.TextXAlignment.Left
    txtLbl.TextTruncate = Enum.TextTruncate.AtEnd
    txtLbl.ZIndex = 3

    local arrowLbl = Instance.new("TextLabel", btn)
    arrowLbl.Size = UDim2.new(0, 14, 1, 0)
    arrowLbl.Position = UDim2.new(1, -16, 0, 0)
    arrowLbl.BackgroundTransparency = 1
    arrowLbl.Font = Enum.Font.GothamBold
    arrowLbl.Text = "v"
    arrowLbl.TextSize = 8.5
    arrowLbl.TextColor3 = Color3.fromRGB(130, 135, 155)
    arrowLbl.ZIndex = 3

    btn.Activated:Connect(function()
        local list = type(choices) == "function" and choices() or choices
        if not list or #list == 0 then return end
        currentIdx = (currentIdx % #list) + 1
        local choice = list[currentIdx]
        txtLbl.Text = string.format("%s: %s", prefixText, tostring(choice))
        if onChange then onChange(choice, currentIdx) end
    end)
    return btn
end

-- Hàm tự động dàn lưới 3 cột chuẩn vào Card và cập nhật CanvasSize của Page
function UI.buildCardSection(page, title, yOffset, items)
    local cols = { X1, X2, X3 }
    local colIdx = 1
    local curY = 28

    local tempCol, tempY = 1, 28
    for _, item in ipairs(items) do
        if item.kind == "slider" then
            if tempCol > 1 then
                tempCol = 1
                tempY += 34
            end
            tempY += 40
        elseif item.kind == "cycle2" then
            if tempCol > 2 then
                tempCol = 1
                tempY += 34
            end
            tempCol += 2
            if tempCol > 3 then
                tempCol = 1
                tempY += 34
            end
        else
            tempCol += 1
            if tempCol > 3 then
                tempCol = 1
                tempY += 34
            end
        end
    end
    if tempCol > 1 then tempY += 34 end
    local cardHeight = tempY + 4

    local card = UI.makeCard(page, title, cardHeight, yOffset)

    for _, item in ipairs(items) do
        if item.kind == "slider" then
            if colIdx > 1 then
                colIdx = 1
                curY += 34
            end
            UI.createSlider(card, item.label, item.min, item.max, item.def, item.isFloat, item.step, item.suffix, item.cb, UDim2.new(0, 6, 0, curY))
            curY += 40
        elseif item.kind == "cycle2" then
            if colIdx > 2 then
                colIdx = 1
                curY += 34
            end
            local xPos = (colIdx == 1) and 6 or 200
            UI.createCycleButton(card, item.prefix, item.choices, item.defIdx or 1, UDim2.new(0, 188, 0, 28), UDim2.new(0, xPos, 0, curY), item.cb)
            colIdx += 2
            if colIdx > 3 then
                colIdx = 1
                curY += 34
            end
        elseif item.kind == "cycle" then
            UI.createCycleButton(card, item.prefix, item.choices, item.defIdx or 1, BW, UDim2.new(0, cols[colIdx], 0, curY), item.cb)
            colIdx += 1
            if colIdx > 3 then
                colIdx = 1
                curY += 34
            end
        elseif item.kind == "action" then
            UI.createActionButton(card, item.label, BW, UDim2.new(0, cols[colIdx], 0, curY), item.cb)
            colIdx += 1
            if colIdx > 3 then
                colIdx = 1
                curY += 34
            end
        else
            UI.createToggleButton(card, item.key, item.label, BW, UDim2.new(0, cols[colIdx], 0, curY), item.cb)
            colIdx += 1
            if colIdx > 3 then
                colIdx = 1
                curY += 34
            end
        end
    end

    local nextY = yOffset + cardHeight + 8
    page.CanvasSize = UDim2.new(0, 0, 0, nextY + 12)
    return nextY
end

-- ============================================================================
-- 5. BLOX FRUITS ENGINE CORE (TỌA ĐỘ CHUẨN, PORTAL TELEPORT & PARTTELE TWEEN)
-- ============================================================================
local BF = {
    FishSoldCount    = 0,
    CurrentTween     = nil,
    IsTweening       = false,
    ActivePartTele   = nil,
    LastEntranceTry  = 0,
    LastBusoTry      = 0,
    LastKenTry       = 0,
    LastQuestTry     = 0,
    HadActiveQuest   = false,
    LastLoggedTarget = "",
}
_G.BF_Engine = BF

function BF.GetSea()
    local pid = game.PlaceId
    if pid == 2753915549 then return 1
    elseif pid == 4442272183 or pid == 79091703265657 then return 2
    elseif pid == 7449423635 or pid == 100117331123089 then return 3
    end
    return 1
end

function BF.InvokeCommF(...)
    local args = { ... }
    local ok, res = pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotes and remotes:FindFirstChild("CommF_")
        if commF then
            return commF:InvokeServer(unpack(args))
        end
    end)
    return ok and res or nil
end

function BF.FireCommE(...)
    local args = { ... }
    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commE = remotes and remotes:FindFirstChild("CommE")
        if commE then
            commE:FireServer(unpack(args))
        end
    end)
end

function BF.GetChar()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    return char, hrp, hum
end

-- Cổng dịch chuyển nhanh (requestEntrance) cho cả 3 Sea (kể cả vào/ra Fishman, Sky3, Cursed Ship)
function BF.CheckNearestTeleporter(targetPos)
    local pos = typeof(targetPos) == "CFrame" and targetPos.Position or targetPos
    local sea = BF.GetSea()
    local _, myHrp = BF.GetChar()
    local myPos = myHrp and myHrp.Position or Vector3.zero
    local teleporters = {}

    if sea == 3 then
        teleporters = {
            ["Floating Turtle"] = Vector3.new(-12462, 375, -7552),
            ["Hydra Island"]    = Vector3.new(5657.88, 1013.08, -335.50),
            ["Mansion"]         = Vector3.new(-12462, 375, -7552),
            ["Castle"]          = Vector3.new(-5036, 315, -3179),
            ["Temple of Time"]  = Vector3.new(28286, 14897, 103),
        }
    elseif sea == 2 then
        -- Nếu đang ở trong Cursed Ship (Z > 25000) mà mục tiêu ở ngoài -> dùng cổng thoát về Zombie Island
        if myPos.Z > 25000 and pos.Z < 25000 then
            return Vector3.new(-6509, 83, -133)
        end
        teleporters = {
            ["Swan Mansion"]  = Vector3.new(-390, 332, 673),
            ["Swan Room"]     = Vector3.new(2285, 15, 905),
            ["Cursed Ship"]   = Vector3.new(923, 126, 32852),
            ["Zombie Island"] = Vector3.new(-6509, 83, -133),
        }
    else
        -- Nếu đang trong Underwater City (X > 50000) mà mục tiêu ở ngoài -> cổng thoát
        if myPos.X > 50000 and pos.X < 50000 then
            return Vector3.new(3864.688, 6.737, -1926.214)
        end
        -- Nếu đang trên Upper Sky (Y > 4500) mà mục tiêu ở dưới thấp -> cổng thoát
        if myPos.Y > 4500 and pos.Y < 4500 then
            return Vector3.new(-4607.822, 874.390, -1667.556)
        end
        teleporters = {
            ["Sky3"]            = Vector3.new(-7894, 5547, -380),
            ["Underwater City"] = Vector3.new(61165.19, 0.19, 1897.38),
            ["Pirate Village"]  = Vector3.new(-1242.46, 4.79, 3901.28),
        }
    end

    local minDist = math.huge
    local nearest = nil
    for _, tpPos in pairs(teleporters) do
        local d = (tpPos - pos).Magnitude
        if d < minDist then
            minDist = d
            nearest = tpPos
        end
    end

    if nearest and minDist <= (pos - myPos).Magnitude - 150 then
        return nearest
    end
    return nil
end

function BF.StopTween()
    if BF.CurrentTween then
        pcall(function() BF.CurrentTween:Cancel() end)
        BF.CurrentTween = nil
    end
    BF.IsTweening = false
    local char, hrp = BF.GetChar()
    if char then
        local pt = char:FindFirstChild("PartTele")
        if pt then pcall(function() pt:Destroy() end) end
    end
    BF.ActivePartTele = nil
    if hrp then
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end

-- Tween ổn định bằng PartTele CFrame-Sync (tùy chỉnh tốc độ bay qua ConfigValues.TweenSpeed)
function BF.TweenTo(targetCF, customSpeed)
    local char, hrp, hum = BF.GetChar()
    if not char or not hrp or not hum or hum.Health <= 0 then return false end

    if FeatureStates["TeleportBypass"] then
        BF.StopTween()
        hrp.CFrame = targetCF
        hrp.AssemblyLinearVelocity = Vector3.zero
        return true
    end

    local dist = (hrp.Position - targetCF.Position).Magnitude
    if dist < 14 then
        BF.StopTween()
        hrp.CFrame = targetCF
        hrp.AssemblyLinearVelocity = Vector3.zero
        return true
    end

    -- Nếu khoảng cách xa (> 1500 studs) hoặc chuyển vùng nội thất, đi qua cổng requestEntrance gần nhất
    if dist > 1500 and (tick() - BF.LastEntranceTry >= 2.2) then
        local portal = BF.CheckNearestTeleporter(targetCF)
        if portal then
            BF.LastEntranceTry = tick()
            BF.StopTween()
            BF.InvokeCommF("requestEntrance", portal)
            return false
        end
    end

    local partTele = char:FindFirstChild("PartTele")
    if not partTele then
        partTele = Instance.new("Part")
        partTele.Name = "PartTele"
        partTele.Size = Vector3.new(10, 1, 10)
        partTele.Anchored = true
        partTele.Transparency = 1
        partTele.CanCollide = false
        partTele.CFrame = hrp.CFrame
        partTele.Parent = char
        partTele:GetPropertyChangedSignal("CFrame"):Connect(function()
            if BF.IsTweening and char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = partTele.CFrame
                char.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            end
        end)
    else
        if (partTele.Position - hrp.Position).Magnitude > 35 then
            partTele.CFrame = hrp.CFrame
        end
    end
    BF.ActivePartTele = partTele

    local speed = math.clamp(customSpeed or ConfigValues.TweenSpeed or 350, 100, 500)
    local duration = math.max(dist / speed, 0.08)
    BF.IsTweening = true
    if BF.CurrentTween then
        pcall(function() BF.CurrentTween:Cancel() end)
    end
    local tween = TweenService:Create(partTele, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCF })
    BF.CurrentTween = tween
    tween:Play()
    return false
end

function BF.EquipWeapon()
    local char, _, hum = BF.GetChar()
    if not char or not hum then return end
    local wantType = ConfigValues.SelectedWeapon or "Melee"

    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") then
            if not FeatureStates["AutoSelectWeapon"] or tool.ToolTip == wantType then
                return tool
            end
        end
    end

    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") then
                if not FeatureStates["AutoSelectWeapon"] or tool.ToolTip == wantType then
                    pcall(function() hum:EquipTool(tool) end)
                    return tool
                end
            end
        end
        local firstTool = bp:FindFirstChildOfClass("Tool")
        if firstTool then
            pcall(function() hum:EquipTool(firstTool) end)
            return firstTool
        end
    end
end

function BF.EnsureHaki()
    if FeatureStates["AutoBusoHaki"] then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if char and hum and hum.Health > 0 and not char:FindFirstChild("HasBuso") then
            if tick() - BF.LastBusoTry >= 1.0 then
                BF.LastBusoTry = tick()
                BF.InvokeCommF("Buso")
            end
        end
    end
    if FeatureStates["AutoObservationHaki"] then
        local pGui = LocalPlayer:FindFirstChild("PlayerGui")
        local kenUI = pGui and pGui:FindFirstChild("ScreenGui")
        if not (kenUI and kenUI:FindFirstChild("ImageLabel")) then
            if tick() - BF.LastKenTry >= 1.5 then
                BF.LastKenTry = tick()
                BF.FireCommE("Ken", true)
            end
        end
    end
end

function BF.HasMatchingQuest(q)
    local mainGui = PlayerGui:FindFirstChild("Main")
    local questUI = mainGui and mainGui:FindFirstChild("Quest")
    if not (questUI and questUI.Visible) then
        return false, false
    end
    local container = questUI:FindFirstChild("Container")
    local qTitle = container and container:FindFirstChild("QuestTitle")
    local titleLbl = qTitle and qTitle:FindFirstChild("Title")
    local txt = titleLbl and titleLbl.Text or ""
    local checkKey = q.stem or q.mob
    if txt ~= "" and checkKey and not string.find(string.lower(txt), string.lower(checkKey), 1, true) then
        return true, false -- Đang có quest nhưng lệch cấp / sai quái
    end
    return true, true
end

function BF.EnsureLevelQuest(q)
    if FeatureStates["AutoQuestBypass"] then return false end
    local hasAny, isMatch = BF.HasMatchingQuest(q)

    -- Khi đã nhận nhiệm vụ khớp -> đánh dấu đang làm nhiệm vụ & TỰ ĐỘNG TẮT AutoQuest
    if hasAny and isMatch then
        BF.HadActiveQuest = true
        if FeatureStates["AutoQuest"] then
            setFeatureState("AutoQuest", false, true)
            if _G.Spooky_Log then
                _G.Spooky_Log("[QUEST] Da nhan NV -> Tu dong tat Auto Quest")
            end
        end
        return false
    end

    -- Khi vừa xong nhiệm vụ (HadActiveQuest == true mà bảng Quest biến mất) -> TỰ ĐỘNG BẬT AutoQuest để nhận NV mới
    if not hasAny and BF.HadActiveQuest then
        BF.HadActiveQuest = false
        if not FeatureStates["AutoQuest"] then
            setFeatureState("AutoQuest", true, true)
            if _G.Spooky_Log then
                _G.Spooky_Log("[QUEST] Xong NV -> Tu dong bat Auto Quest")
            end
        end
    end

    -- Nếu đang dính nhiệm vụ cũ lệch cấp -> tự bật AutoQuest để hủy và nhận lại đúng cấp
    if hasAny and not isMatch then
        BF.HadActiveQuest = false
        if not FeatureStates["AutoQuest"] then
            setFeatureState("AutoQuest", true, true)
        end
        if tick() - BF.LastQuestTry >= 0.8 then
            BF.LastQuestTry = tick()
            BF.InvokeCommF("AbandonQuest")
        end
        return true
    end

    -- Chỉ đi nhận nhiệm vụ khi AutoQuest đang BẬT
    if not FeatureStates["AutoQuest"] then
        return false
    end

    local _, hrp = BF.GetChar()
    if hrp and (hrp.Position - q.qPos.Position).Magnitude > 16 then
        BF.TweenTo(q.qPos)
    else
        if tick() - BF.LastQuestTry >= 0.65 then
            BF.LastQuestTry = tick()
            BF.InvokeCommF("StartQuest", q.quest, q.lvl)
            if _G.Spooky_Log then
                _G.Spooky_Log(string.format("[QUEST] Nhan NV: %s (%s)", tostring(q.quest), tostring(q.mob)))
            end
        end
    end
    return true
end

function BF.AttackTarget(enemyModel, extraTargets)
    BF.EquipWeapon()
    BF.EnsureHaki()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(640, 360))
    end)
    if FeatureStates["FastAttack"] and enemyModel then
        pcall(function()
            local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
            if net then
                local regAtk = net:FindFirstChild("RE/RegisterAttack")
                local regHit = net:FindFirstChild("RE/RegisterHit")
                local head = enemyModel:FindFirstChild("Head") or enemyModel:FindFirstChild("HumanoidRootPart")
                if regAtk and regHit and head then
                    local hitList = { { enemyModel, head } }
                    if extraTargets then
                        for _, mob in ipairs(extraTargets) do
                            if mob ~= enemyModel and mob.Parent then
                                local mHead = mob:FindFirstChild("Head") or mob:FindFirstChild("HumanoidRootPart")
                                local mHum = mob:FindFirstChildOfClass("Humanoid")
                                if mHead and mHum and mHum.Health > 0 then
                                    table.insert(hitList, { mob, mHead })
                                end
                            end
                        end
                    end
                    regAtk:FireServer(0)
                    regHit:FireServer(head, hitList)
                end
            end
        end)
    end
end

function BF.BringEnemiesAround(anchorPos, filterNameOrList)
    if not FeatureStates["BringMobs"] then return {} end
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return {} end
    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
        end
    end)

    local function matchMob(name)
        if not filterNameOrList then return true end
        if type(filterNameOrList) == "table" then
            for _, item in ipairs(filterNameOrList) do
                if name == item or string.find(name, item, 1, true) then
                    return true
                end
            end
            return false
        end
        return name == filterNameOrList or string.find(name, filterNameOrList, 1, true) ~= nil
    end

    local grouped = {}
    for _, mob in ipairs(enemies:GetChildren()) do
        if mob:IsA("Model") and matchMob(mob.Name) then
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            local hum = mob:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 and (hrp.Position - anchorPos).Magnitude <= 320 then
                hrp.CFrame = CFrame.new(anchorPos)
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.Velocity = Vector3.zero
                hrp.RotVelocity = Vector3.zero
                hrp.CanCollide = false
                hum.WalkSpeed = 0
                hum.JumpPower = 0
                if hum:FindFirstChild("Animator") then
                    pcall(function() hum.Animator:Destroy() end)
                end
                table.insert(grouped, mob)
            end
        end
    end
    return grouped
end

function BF.CheckSafeMode()
    if not FeatureStates["SafeMode"] then return false end
    local _, hrp, hum = BF.GetChar()
    if not hrp or not hum then return false end
    local pct = (hum.Health / math.max(1, hum.MaxHealth)) * 100
    if pct <= (ConfigValues.SafeHPPercent or 30) then
        BF.TweenTo(CFrame.new(hrp.Position.X, hrp.Position.Y + 320, hrp.Position.Z), 380)
        return true
    end
    return false
end

-- ============================================================================
-- 5B. TỌA ĐỘ CHUẨN CHO LEVEL FARM (LẤY TỪ SOURCE ISLANDS_NIGHTSLAYER + QUEST)
-- ============================================================================
local QuestDatabase = {
    -- SEA 1 (Đầy đủ cấp độ 1 -> 699, khớp cả quest lvl 1 & lvl 2)
    { min = 1,    max = 9,    sea = 1, quest = "BanditQuest1",       lvl = 1, mob = "Bandit",              stem = "Bandit",              qPos = CFrame.new(1059, 16, 1549),    fPos = CFrame.new(1145, 17, 1634) },
    { min = 10,   max = 14,   sea = 1, quest = "JungleQuest",        lvl = 1, mob = "Monkey",              stem = "Monkey",              qPos = CFrame.new(-1598, 36, 153),    fPos = CFrame.new(-1448, 67, 11) },
    { min = 15,   max = 29,   sea = 1, quest = "JungleQuest",        lvl = 2, mob = "Gorilla",             stem = "Gorilla",             qPos = CFrame.new(-1598, 36, 153),    fPos = CFrame.new(-1129, 40, -525) },
    { min = 30,   max = 39,   sea = 1, quest = "BuggyQuest1",        lvl = 1, mob = "Pirate",              stem = "Pirate",              qPos = CFrame.new(-1141, 4, 3831),     fPos = CFrame.new(-1103, 13, 3896) },
    { min = 40,   max = 59,   sea = 1, quest = "BuggyQuest1",        lvl = 2, mob = "Brute",               stem = "Brute",               qPos = CFrame.new(-1141, 4, 3831),     fPos = CFrame.new(-1140, 14, 4322) },
    { min = 60,   max = 74,   sea = 1, quest = "DesertQuest",        lvl = 1, mob = "Desert Bandit",       stem = "Desert Bandit",       qPos = CFrame.new(894, 6, 4392),       fPos = CFrame.new(924, 6, 4481) },
    { min = 75,   max = 89,   sea = 1, quest = "DesertQuest",        lvl = 2, mob = "Desert Officer",      stem = "Desert Officer",      qPos = CFrame.new(894, 6, 4392),       fPos = CFrame.new(1608, 8, 4371) },
    { min = 90,   max = 99,   sea = 1, quest = "SnowQuest",          lvl = 1, mob = "Snow Bandit",         stem = "Snow Bandit",         qPos = CFrame.new(1389, 88, -1298),   fPos = CFrame.new(1354, 87, -1393) },
    { min = 100,  max = 119,  sea = 1, quest = "SnowQuest",          lvl = 2, mob = "Snowman",             stem = "Snowm",               qPos = CFrame.new(1389, 88, -1298),   fPos = CFrame.new(1201, 144, -1550) },
    { min = 120,  max = 149,  sea = 1, quest = "MarineQuest2",       lvl = 1, mob = "Chief Petty Officer", stem = "Chief Petty Officer", qPos = CFrame.new(-5039, 27, 4324),    fPos = CFrame.new(-4881, 22, 4273) },
    { min = 150,  max = 174,  sea = 1, quest = "SkyQuest",           lvl = 1, mob = "Sky Bandit",          stem = "Sky Bandit",          qPos = CFrame.new(-4839, 717, -2619),  fPos = CFrame.new(-4953, 295, -2899) },
    { min = 175,  max = 189,  sea = 1, quest = "SkyQuest",           lvl = 2, mob = "Dark Master",         stem = "Dark Master",         qPos = CFrame.new(-4839, 717, -2619),  fPos = CFrame.new(-5259, 391, -2229) },
    { min = 190,  max = 209,  sea = 1, quest = "PrisonerQuest",      lvl = 1, mob = "Prisoner",            stem = "Prisoner",            qPos = CFrame.new(5308, 1, 475),       fPos = CFrame.new(5098, 0, 474) },
    { min = 210,  max = 249,  sea = 1, quest = "PrisonerQuest",      lvl = 2, mob = "Dangerous Prisoner",  stem = "Dangerous Prisoner",  qPos = CFrame.new(5308, 1, 475),       fPos = CFrame.new(5654, 15, 866) },
    { min = 250,  max = 274,  sea = 1, quest = "ColosseumQuest",     lvl = 1, mob = "Toga Warrior",        stem = "Toga Warrior",        qPos = CFrame.new(-1580, 7, -2986),    fPos = CFrame.new(-1820, 51, -2740) },
    { min = 275,  max = 299,  sea = 1, quest = "ColosseumQuest",     lvl = 2, mob = "Gladiator",           stem = "Gladiator",           qPos = CFrame.new(-1580, 7, -2986),    fPos = CFrame.new(-1292, 7, -3339) },
    { min = 300,  max = 324,  sea = 1, quest = "MagmaQuest",         lvl = 1, mob = "Military Soldier",    stem = "Military Soldier",    qPos = CFrame.new(-5313, 12, 8515),    fPos = CFrame.new(-5411, 11, 8454) },
    { min = 325,  max = 374,  sea = 1, quest = "MagmaQuest",         lvl = 2, mob = "Military Spy",        stem = "Military Sp",         qPos = CFrame.new(-5313, 12, 8515),    fPos = CFrame.new(-5815, 84, 8820) },
    { min = 375,  max = 399,  sea = 1, quest = "FishmanQuest",       lvl = 1, mob = "Fishman Warrior",     stem = "Fishman Warrior",     qPos = CFrame.new(61122, 18, 1569),    fPos = CFrame.new(60878, 18, 1543) },
    { min = 400,  max = 449,  sea = 1, quest = "FishmanQuest",       lvl = 2, mob = "Fishman Commando",    stem = "Fishman Commando",    qPos = CFrame.new(61122, 18, 1569),    fPos = CFrame.new(61922, 18, 1493) },
    { min = 450,  max = 474,  sea = 1, quest = "SkyExp1Quest",       lvl = 1, mob = "God's Guard",         stem = "God's Guard",         qPos = CFrame.new(-4721, 843, -1949),  fPos = CFrame.new(-4710, 845, -1927) },
    { min = 475,  max = 524,  sea = 1, quest = "SkyExp1Quest",       lvl = 2, mob = "Shanda",              stem = "Shanda",              qPos = CFrame.new(-7859, 5544, -381),  fPos = CFrame.new(-7678, 5566, -497) },
    { min = 525,  max = 549,  sea = 1, quest = "SkyExp2Quest",       lvl = 1, mob = "Royal Squad",         stem = "Royal Squad",         qPos = CFrame.new(-7906, 5634, -1411), fPos = CFrame.new(-7624, 5637, -1460) },
    { min = 550,  max = 624,  sea = 1, quest = "SkyExp2Quest",       lvl = 2, mob = "Royal Soldier",       stem = "Royal Soldier",       qPos = CFrame.new(-7906, 5634, -1411), fPos = CFrame.new(-7828, 5606, -1744) },
    { min = 625,  max = 649,  sea = 1, quest = "FountainQuest",      lvl = 1, mob = "Galley Pirate",       stem = "Galley Pirate",       qPos = CFrame.new(5259, 37, 4050),     fPos = CFrame.new(5551, 78, 3930) },
    { min = 650,  max = 699,  sea = 1, quest = "FountainQuest",      lvl = 2, mob = "Galley Captain",      stem = "Galley Captain",      qPos = CFrame.new(5259, 37, 4050),     fPos = CFrame.new(5651, 38, 4928) },
    -- SEA 2 (Đầy đủ cấp độ 700 -> 1499, khớp cả quest lvl 1 & lvl 2)
    { min = 700,  max = 724,  sea = 2, quest = "Area1Quest",         lvl = 1, mob = "Raider",              stem = "Raider",              qPos = CFrame.new(-429, 71, 1836),     fPos = CFrame.new(-728, 52, 2345) },
    { min = 725,  max = 774,  sea = 2, quest = "Area1Quest",         lvl = 2, mob = "Mercenary",           stem = "Mercenar",            qPos = CFrame.new(-429, 71, 1836),     fPos = CFrame.new(-1004, 80, 1424) },
    { min = 775,  max = 799,  sea = 2, quest = "Area2Quest",         lvl = 1, mob = "Swan Pirate",         stem = "Swan Pirate",         qPos = CFrame.new(638, 73, 918),       fPos = CFrame.new(1068, 137, 1322) },
    { min = 800,  max = 874,  sea = 2, quest = "Area2Quest",         lvl = 2, mob = "Factory Staff",       stem = "Factory Staff",       qPos = CFrame.new(638, 73, 918),       fPos = CFrame.new(295, 73, -56) },
    { min = 875,  max = 899,  sea = 2, quest = "MarineQuest3",       lvl = 1, mob = "Marine Lieutenant",   stem = "Marine Lieutenant",   qPos = CFrame.new(-2440, 73, -3216),   fPos = CFrame.new(-2821, 75, -3070) },
    { min = 900,  max = 949,  sea = 2, quest = "MarineQuest3",       lvl = 2, mob = "Marine Captain",      stem = "Marine Captain",      qPos = CFrame.new(-2440, 73, -3216),   fPos = CFrame.new(-1864, 73, -3278) },
    { min = 950,  max = 974,  sea = 2, quest = "ZombieQuest",        lvl = 1, mob = "Zombie",              stem = "Zombie",              qPos = CFrame.new(-5497, 47, -795),    fPos = CFrame.new(-5657, 78, -928) },
    { min = 975,  max = 999,  sea = 2, quest = "ZombieQuest",        lvl = 2, mob = "Vampire",             stem = "Vampire",             qPos = CFrame.new(-5497, 47, -795),    fPos = CFrame.new(-6037, 32, -1340) },
    { min = 1000, max = 1049, sea = 2, quest = "SnowMountainQuest",  lvl = 1, mob = "Snow Trooper",        stem = "Snow Trooper",        qPos = CFrame.new(609, 400, -5372),    fPos = CFrame.new(549, 427, -5563) },
    { min = 1050, max = 1099, sea = 2, quest = "SnowMountainQuest",  lvl = 2, mob = "Winter Warrior",      stem = "Winter Warrior",      qPos = CFrame.new(609, 400, -5372),    fPos = CFrame.new(1142, 475, -5154) },
    { min = 1100, max = 1174, sea = 2, quest = "IceSideQuest",       lvl = 1, mob = "Lab Subordinate",     stem = "Lab Subordinate",     qPos = CFrame.new(-6064, 15, -4902),   fPos = CFrame.new(-5707, 15, -4513) },
    { min = 1175, max = 1249, sea = 2, quest = "IceSideQuest",       lvl = 2, mob = "Horned Warrior",      stem = "Horned Warrior",      qPos = CFrame.new(-6064, 15, -4902),   fPos = CFrame.new(-6400, 15, -5805) },
    { min = 1250, max = 1274, sea = 2, quest = "ShipQuest1",         lvl = 1, mob = "Ship Deckhand",       stem = "Ship Deckhand",       qPos = CFrame.new(1037, 125, 32911),   fPos = CFrame.new(1212, 150, 33059) },
    { min = 1275, max = 1299, sea = 2, quest = "ShipQuest1",         lvl = 2, mob = "Ship Engineer",       stem = "Ship Engineer",       qPos = CFrame.new(1037, 125, 32911),   fPos = CFrame.new(919, 43, 32777) },
    { min = 1300, max = 1324, sea = 2, quest = "ShipQuest2",         lvl = 1, mob = "Ship Steward",        stem = "Ship Steward",        qPos = CFrame.new(968, 125, 33244),    fPos = CFrame.new(919, 129, 33436) },
    { min = 1325, max = 1349, sea = 2, quest = "ShipQuest2",         lvl = 2, mob = "Ship Officer",        stem = "Ship Officer",        qPos = CFrame.new(968, 125, 33244),    fPos = CFrame.new(1036, 181, 33315) },
    { min = 1350, max = 1374, sea = 2, quest = "FrostQuest",         lvl = 1, mob = "Arctic Warrior",      stem = "Arctic Warrior",      qPos = CFrame.new(5667, 26, -6486),    fPos = CFrame.new(5966, 62, -6179) },
    { min = 1375, max = 1424, sea = 2, quest = "FrostQuest",         lvl = 2, mob = "Snow Lurker",         stem = "Snow Lurker",         qPos = CFrame.new(5667, 26, -6486),    fPos = CFrame.new(5518, 60, -6828) },
    { min = 1425, max = 1449, sea = 2, quest = "ForgottenQuest",     lvl = 1, mob = "Sea Soldier",         stem = "Sea Soldier",         qPos = CFrame.new(-3054, 235, -10142), fPos = CFrame.new(-3028, 64, -9775) },
    { min = 1450, max = 1499, sea = 2, quest = "ForgottenQuest",     lvl = 2, mob = "Water Fighter",       stem = "Water Fighter",       qPos = CFrame.new(-3054, 235, -10142), fPos = CFrame.new(-3352, 285, -10534) },
    -- SEA 3
    { min = 1500, max = 1574, sea = 3, quest = "PiratePortQuest",    lvl = 1, mob = "Pirate Millionaire",  islPos = CFrame.new(-226.751, 20.603, 5538.34),    qPos = CFrame.new(-290, 42, 5581),     fPos = CFrame.new(-245, 47, 5584) },
    { min = 1575, max = 1699, sea = 3, quest = "AmazonQuest",        lvl = 1, mob = "Female Islander",     islPos = CFrame.new(5291.249, 1005.443, 393.762),  qPos = CFrame.new(5832, 51, -1101),    fPos = CFrame.new(5446, 60, -748) },
    { min = 1700, max = 1774, sea = 3, quest = "MarineTreeIsland",   lvl = 1, mob = "Marine Commodore",    islPos = CFrame.new(2681.274, 1682.809, -7190.985),qPos = CFrame.new(2180, 28, -6740),    fPos = CFrame.new(2286, 73, -7159) },
    { min = 1775, max = 1899, sea = 3, quest = "DeepForestIsland3",  lvl = 1, mob = "Fishman Raider",      islPos = CFrame.new(-13274.528, 531.821, -7579.223),qPos = CFrame.new(-10581, 330, -8761), fPos = CFrame.new(-10407, 331, -8368) },
    { min = 1900, max = 1974, sea = 3, quest = "DeepForestIsland",   lvl = 1, mob = "Forest Pirate",       islPos = CFrame.new(-13274.528, 531.821, -7579.223),qPos = CFrame.new(-13234, 331, -7625), fPos = CFrame.new(-13274, 332, -7769) },
    { min = 1975, max = 2074, sea = 3, quest = "HauntedQuest1",      lvl = 1, mob = "Reborn Skeleton",     islPos = CFrame.new(-9515.372, 164.006, 5786.061), qPos = CFrame.new(-9479, 141, 5566),   fPos = CFrame.new(-8763, 165, 6159) },
    { min = 2075, max = 2199, sea = 3, quest = "NutsIslandQuest",    lvl = 1, mob = "Peanut Scout",        islPos = CFrame.new(-2062.748, 50.474, -10232.568),qPos = CFrame.new(-2104, 38, -10194),  fPos = CFrame.new(-2143, 47, -10029) },
    { min = 2200, max = 2299, sea = 3, quest = "IceCreamIslandQuest",lvl = 1, mob = "Ice Cream Chef",      islPos = CFrame.new(-902.568, 79.932, -10988.848), qPos = CFrame.new(-820, 65, -10965),   fPos = CFrame.new(-872, 65, -10919) },
    { min = 2300, max = 2449, sea = 3, quest = "CakeQuest1",         lvl = 1, mob = "Cookie Crafter",      islPos = CFrame.new(-1884.775, 19.328, -11666.897),qPos = CFrame.new(-2021, 37, -12028),  fPos = CFrame.new(-2374, 37, -12125) },
    { min = 2450, max = 2549, sea = 3, quest = "ChocQuest1",         lvl = 1, mob = "Cocoa Warrior",       islPos = CFrame.new(87.943, 73.555, -12319.465),   qPos = CFrame.new(233, 29, -12201),    fPos = CFrame.new(-21, 80, -12352) },
    { min = 2550, max = 9999, sea = 3, quest = "TikiQuest1",         lvl = 1, mob = "Isle Outlaw",         islPos = CFrame.new(-16218.683, 9.086, 445.618),   qPos = CFrame.new(-16547, 61, -173),   fPos = CFrame.new(-16442, 116, -264) },
}

function BF.GetPlayerLevel()
    local lv = 0
    local data = LocalPlayer:FindFirstChild("Data")
    if data and data:FindFirstChild("Level") then
        lv = tonumber(data.Level.Value) or 0
    end
    if lv <= 0 then
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls and ls:FindFirstChild("Level") then
            lv = tonumber(ls.Level.Value) or 0
        end
    end
    return lv
end

function BF.GetCurrentQuestData()
    local lv = BF.GetPlayerLevel()
    if lv <= 0 then lv = 1 end
    local sea = BF.GetSea()

    local exactMatch = nil
    local highestBelowOrEqual = nil
    local lowestInSea = nil

    for _, q in ipairs(QuestDatabase) do
        if q.sea == sea then
            if not lowestInSea or q.min < lowestInSea.min then
                lowestInSea = q
            end
            if lv >= q.min and lv <= q.max then
                exactMatch = q
                break
            end
            if q.min <= lv then
                if not highestBelowOrEqual or q.min > highestBelowOrEqual.min then
                    highestBelowOrEqual = q
                end
            end
        end
    end

    -- Nếu Lv cao hơn giới hạn của Sea hiện tại (vd: Lv 2800 ở Sea 1 hoặc Sea 2) -> chọn bãi cấp cao nhất của Sea đó
    return exactMatch or highestBelowOrEqual or lowestInSea or QuestDatabase[1]
end

-- ============================================================================
-- 5C. TỌA ĐỘ CHUẨN & LOGIC FARM XƯƠNG (HAUNTED CASTLE) + KATAKURI (CAKE ISLAND)
-- ============================================================================
BF.BoneData = {
    Mobs = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" },
    IslandPos = CFrame.new(-9515.372, 164.006, 5786.061), -- Haunted Castle (từ source)
    CenterPos = CFrame.new(-9503.388671875, 172.139892578125, 6143.0634765625),
    QuestNPC  = CFrame.new(-9479.2168, 141.215088, 5566.09277),
    DeathKing = CFrame.new(-9515.75, 142.13, 5537.58),
    SpotIndex = 1,
    LockedTarget = nil,
    ClusterAnchor = nil,
    PatrolSpots = {
        CFrame.new(-9515.372, 164.006, 5786.061), -- Điểm đáp chính Haunted Castle
        CFrame.new(-8763.0, 165.0, 6159.0),      -- Bãi Reborn Skeleton
        CFrame.new(-10155.0, 165.0, 5955.0),    -- Bãi Living Zombie
        CFrame.new(-9505.0, 195.0, 6145.0),      -- Đại sảnh Demonic Soul
        CFrame.new(-9565.0, 165.0, 6585.0),      -- Sân sau Posessed Mummy
    }
}

BF.KataData = {
    Mobs = { "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker" },
    Bosses = { "Cake Prince", "Dough King" },
    IslandPos = CFrame.new(-1884.775, 19.328, -11666.897), -- Cake Island (từ source)
    CenterPos = CFrame.new(-2077.0, 70.0, -12165.0),
    QuestNPC1 = CFrame.new(-2021.32007, 37.7982254, -12028.7295),
    QuestNPC2 = CFrame.new(-1927.916, 37.798, -12842.539),
    DripMama  = CFrame.new(-2151.0, 38.0, -12403.0),
    SpotIndex = 1,
    LockedTarget = nil,
    ClusterAnchor = nil,
    PatrolSpots = {
        CFrame.new(-1884.775, 45.0, -11666.897), -- Điểm đáp chính Cake Island
        CFrame.new(-2374.0, 65.0, -12125.0),     -- Bãi Cookie Crafter
        CFrame.new(-1625.0, 65.0, -12295.0),     -- Bãi Cake Guard
        CFrame.new(-2077.0, 70.0, -12165.0),     -- Khu trung tâm Drip Mama
        CFrame.new(-1928.0, 65.0, -12843.0),     -- Bãi Baking Staff & Head Baker
    }
}

function BF.IsNameInList(name, list)
    for _, item in ipairs(list) do
        if name == item or string.find(name, item, 1, true) then
            return true
        end
    end
    return false
end

function BF.IsMobAlive(mob)
    if not mob or not mob.Parent then return false end
    local hum = mob:FindFirstChildOfClass("Humanoid")
    local mHrp = mob:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hum.Health > 0 and mHrp ~= nil
end

function BF.HorizDist(posA, posB)
    local dx = posA.X - posB.X
    local dz = posA.Z - posB.Z
    return math.sqrt(dx * dx + dz * dz)
end

function BF.GetAliveMobsInList(list, refPos, maxRadius)
    local result = {}
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return result end
    for _, mob in ipairs(enemies:GetChildren()) do
        if BF.IsMobAlive(mob) and BF.IsNameInList(mob.Name, list) then
            if not refPos or not maxRadius or (mob.HumanoidRootPart.Position - refPos).Magnitude <= maxRadius then
                table.insert(result, mob)
            end
        end
    end
    return result
end

function BF.RunSpotClearFarm(farmState, questName, questLvl, questNPC, labelTag)
    local _, hrp = BF.GetChar()
    if not hrp then return end

    -- Nếu đang ở đảo khác (> 2500 studs), bay về tọa độ đảo chuẩn trước
    if (hrp.Position - farmState.IslandPos.Position).Magnitude > 2500 then
        farmState.LockedTarget = nil
        farmState.ClusterAnchor = nil
        BF.TweenTo(farmState.IslandPos * CFrame.new(0, 35, 0))
        return
    end

    -- 1. Quản lý AutoQuest (nhận xong tự tắt, xong nhiệm vụ tự bật nhận lại rồi tắt)
    if not FeatureStates["AutoQuestBypass"] then
        local questStub = { quest = questName, lvl = questLvl, mob = farmState.Mobs[1], stem = "", qPos = questNPC }
        if BF.EnsureLevelQuest(questStub) then
            farmState.LockedTarget = nil
            farmState.ClusterAnchor = nil
            return
        end
    end

    local spots = farmState.PatrolSpots
    local curSpot = spots[farmState.SpotIndex] or farmState.CenterPos

    -- 2. Khóa mục tiêu & cụm quái tại bãi hiện tại -> BẮT BUỘC GIẾT HẾT MỚI CHUYỂN BÃI
    if not BF.IsMobAlive(farmState.LockedTarget) then
        farmState.LockedTarget = nil
        local checkCenter = farmState.ClusterAnchor or curSpot.Position
        local remainingAtSpot = BF.GetAliveMobsInList(farmState.Mobs, checkCenter, 260)
        if #remainingAtSpot > 0 then
            table.sort(remainingAtSpot, function(a, b)
                return (a.HumanoidRootPart.Position - hrp.Position).Magnitude < (b.HumanoidRootPart.Position - hrp.Position).Magnitude
            end)
            farmState.LockedTarget = remainingAtSpot[1]
            if not farmState.ClusterAnchor then
                farmState.ClusterAnchor = farmState.LockedTarget.HumanoidRootPart.Position
            end
        else
            farmState.ClusterAnchor = nil
        end
    end

    -- 3. Gom chặt về ClusterAnchor và đánh cho đến khi chết sạch
    if BF.IsMobAlive(farmState.LockedTarget) then
        local targetMob = farmState.LockedTarget
        local anchor = farmState.ClusterAnchor or targetMob.HumanoidRootPart.Position
        farmState.ClusterAnchor = anchor

        local farmY = ConfigValues.FarmDistance or 18
        BF.TweenTo(CFrame.new(anchor + Vector3.new(0, farmY, 0), anchor))
        local packedMobs = BF.BringEnemiesAround(anchor, farmState.Mobs)
        BF.AttackTarget(targetMob, packedMobs)
        return
    end

    -- 4. Bãi hiện tại không còn quái sống -> Sang bãi tiếp theo ngay lập tức
    local hDist = BF.HorizDist(hrp.Position, curSpot.Position)
    if hDist <= 38 then
        local aliveHere = BF.GetAliveMobsInList(farmState.Mobs, curSpot.Position, 260)
        if #aliveHere > 0 then
            farmState.LockedTarget = aliveHere[1]
            farmState.ClusterAnchor = aliveHere[1].HumanoidRootPart.Position
        else
            farmState.SpotIndex = (farmState.SpotIndex % #spots) + 1
            farmState.ClusterAnchor = nil
            local nextSpot = spots[farmState.SpotIndex]
            if _G.Spooky_Log then
                _G.Spooky_Log(string.format("[%s] Bai %d chua spawn -> Sang bai %d", labelTag, ((farmState.SpotIndex - 2) % #spots) + 1, farmState.SpotIndex))
            end
            BF.TweenTo(nextSpot)
        end
    else
        local nearbyWhileMoving = BF.GetAliveMobsInList(farmState.Mobs, hrp.Position, 130)
        if #nearbyWhileMoving > 0 then
            farmState.LockedTarget = nearbyWhileMoving[1]
            farmState.ClusterAnchor = nearbyWhileMoving[1].HumanoidRootPart.Position
            return
        end
        BF.TweenTo(curSpot)
    end
end

function BF.RunBoneFarm()
    BF.RunSpotClearFarm(BF.BoneData, "HauntedQuest2", 1, BF.BoneData.QuestNPC, "BONE")
end

function BF.RunKatakuriFarm()
    local _, hrp = BF.GetChar()
    if not hrp then return end

    if FeatureStates["AutoSpawnCakePrince"] then
        BF.InvokeCommF("CakePrinceSpawner", true)
        BF.InvokeCommF("CakePrinceSpawner")
    end

    -- Ưu tiên 1: Săn Boss Cake Prince hoặc Dough King khi xuất hiện
    local aliveBosses = BF.GetAliveMobsInList(BF.KataData.Bosses)
    if #aliveBosses > 0 then
        local targetBoss = aliveBosses[1]
        local bHrp = targetBoss.HumanoidRootPart
        BF.TweenTo(bHrp.CFrame * CFrame.new(0, ConfigValues.FarmDistance or 18, 0))
        BF.AttackTarget(targetBoss)
        return
    end

    for _, bossName in ipairs(BF.KataData.Bosses) do
        local repBoss = ReplicatedStorage:FindFirstChild(bossName)
        if repBoss and repBoss:FindFirstChild("HumanoidRootPart") then
            BF.TweenTo(repBoss.HumanoidRootPart.CFrame * CFrame.new(0, 25, 0))
            return
        end
    end

    -- Tự động chui cổng gương Cake Dimension nếu cổng đang mở
    local map = Workspace:FindFirstChild("Map")
    local cakeLoaf = map and map:FindFirstChild("CakeLoaf")
    local bigMirror = cakeLoaf and cakeLoaf:FindFirstChild("BigMirror")
    local mirrorOther = bigMirror and bigMirror:FindFirstChild("Other")
    if mirrorOther and mirrorOther:IsA("BasePart") and mirrorOther.Transparency < 1 then
        BF.TweenTo(mirrorOther.CFrame)
        return
    end

    -- Ưu tiên 2: Đánh sạch từng bãi quái Cake Island, bãi nào chưa spawn thì sang bãi khác
    BF.RunSpotClearFarm(BF.KataData, "CakeQuest2", 1, BF.KataData.QuestNPC2, "KATA")
end

-- ============================================================================
-- 6. HỆ THỐNG CÂU CÁ & AUTO SELL FISH ([13] FISHING SYSTEM)
-- ============================================================================
function BF.FindFishermanNPC()
    local npcs = Workspace:FindFirstChild("NPCs")
    if npcs then
        for _, npc in ipairs(npcs:GetChildren()) do
            local n = string.lower(npc.Name)
            if string.find(n, "fish") or string.find(n, "angler") then
                return npc
            end
        end
    end
    local repNpcs = ReplicatedStorage:FindFirstChild("NPCs")
    if repNpcs then
        for _, npc in ipairs(repNpcs:GetChildren()) do
            local n = string.lower(npc.Name)
            if string.find(n, "fish") or string.find(n, "angler") then
                return npc
            end
        end
    end
    return nil
end

function BF.AutoSelectRod()
    local char, _, hum = BF.GetChar()
    if not char or not hum then return nil end
    local want = ConfigValues.SelectedRod or "Auto"

    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and string.find(string.lower(t.Name), "rod") then
            return t
        end
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        local bestRod = nil
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and string.find(string.lower(t.Name), "rod") then
                if want ~= "Auto" and string.find(string.lower(t.Name), string.lower(want)) then
                    bestRod = t
                    break
                end
                bestRod = t
            end
        end
        if bestRod then
            pcall(function() hum:EquipTool(bestRod) end)
            return bestRod
        end
    end
    return nil
end

function BF.SellAllFishNow()
    local soldAny = false
    local remotePayloads = {
        { "Fishing", "SellAll" },
        { "Fishing", "SellFish" },
        { "SellFish" },
        { "Fisherman", "SellAll" },
        { "Angler", "SellAll" },
    }
    for _, payload in ipairs(remotePayloads) do
        local res = BF.InvokeCommF(unpack(payload))
        if res ~= nil and res ~= false then
            soldAny = true
            break
        end
    end

    local bp = LocalPlayer:FindFirstChild("Backpack")
    local char = LocalPlayer.Character
    local fishTools = {}
    for _, container in ipairs({ bp, char }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    local lowerName = string.lower(item.Name)
                    if string.find(lowerName, "fish") or string.find(lowerName, "shark") or string.find(lowerName, "tuna")
                        or string.find(lowerName, "salmon") or string.find(lowerName, "eel") or string.find(lowerName, "carp")
                        or string.find(lowerName, "whale") or string.find(lowerName, "crab") then
                        if not string.find(lowerName, "rod") and not string.find(lowerName, "karate") then
                            table.insert(fishTools, item)
                        end
                    end
                end
            end
        end
    end

    if #fishTools > 0 then
        local npc = BF.FindFishermanNPC()
        if npc and npc:FindFirstChild("HumanoidRootPart") then
            local _, hrp = BF.GetChar()
            if hrp and (hrp.Position - npc.HumanoidRootPart.Position).Magnitude > 25 then
                BF.TweenTo(npc.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4))
            end
        end
        for _, fish in ipairs(fishTools) do
            BF.InvokeCommF("Fishing", "Sell", fish.Name)
            BF.InvokeCommF("SellFish", fish.Name)
        end
        BF.FishSoldCount += #fishTools
        soldAny = true
        if _G.Spooky_Log then
            _G.Spooky_Log("Sold " .. tostring(#fishTools) .. " fish!")
        end
    elseif soldAny then
        BF.FishSoldCount += 1
        if _G.Spooky_Log then
            _G.Spooky_Log("Auto Sell Fish: Synced")
        end
    end

    if UI.StatFishLbl then
        UI.StatFishLbl.Text = string.format("Sold: %d batch(es)", BF.FishSoldCount)
    end
    return soldAny
end

-- ============================================================================
-- 7. XÂY DỰNG 10 TRANG TAB CHO ĐẦY ĐỦ 15 NHÓM CHỨC NĂNG
-- ============================================================================
do
    -- TAB 2: AUTO FARM ([1] AUTO FARM & [12] SPECIAL EVENTS & ITEMS)
    local FarmPage = UI.createScrollPage("Farm_Page", 880)
    local y = 6
    y = UI.buildCardSection(FarmPage, "[1] Auto Farm Core", y, {
        { key = "AutoFarmLevel",       label = "Auto Farm Level", cb = function(state)
            if state then
                BF.HadActiveQuest = false
                BF.LastLoggedTarget = ""
                if not FeatureStates["AutoQuestBypass"] then
                    local q = BF.GetCurrentQuestData()
                    local hasAny, isMatch = BF.HasMatchingQuest(q)
                    if not (hasAny and isMatch) then
                        setFeatureState("AutoQuest", true, true)
                    else
                        BF.HadActiveQuest = true
                        setFeatureState("AutoQuest", false, true)
                    end
                end
            end
        end },
        { key = "AutoQuest",           label = "Auto Quest" },
        { key = "AutoFarmNPC",         label = "Auto Farm NPC" },
        { key = "AutoFarmBoss",        label = "Auto Farm Boss" },
        { key = "AutoFarmAllBosses",   label = "Auto Farm All Bosses" },
        { key = "AutoFarmNearestMob",  label = "Auto Farm Nearest Mob" },
        { key = "AutoFarmEliteHunter", label = "Auto Farm Elite Hunter" },
        { key = "AutoFarmBounty",      label = "Auto Farm Bounty" },
        { key = "AutoFarmMaterial",    label = "Auto Farm Material" },
        { key = "AutoFarmBone",        label = "Auto Farm Bone" },
        { key = "AutoTradeBone",       label = "Auto Random Bone" },
        { key = "AutoFarmKatakuri",    label = "Auto Farm Kata" },
        { key = "AutoSpawnCakePrince", label = "Auto Spawn Kata" },
        { key = "BringMobs",           label = "Bring Mobs" },
        { key = "FastAttack",          label = "Fast Attack" },
        { kind = "slider", label = "Farm Height / Distance", min = 5, max = 45, def = 18, isFloat = false, step = 1, suffix = "m", cb = function(v) ConfigValues.FarmDistance = v end },
        { kind = "slider", label = "Tween Fly Speed", min = 100, max = 500, def = 350, isFloat = false, step = 10, suffix = "", cb = function(v) ConfigValues.TweenSpeed = v end },
    })

    y = UI.buildCardSection(FarmPage, "[1] Mastery Farm", y, {
        { key = "AutoFarmMastery",      label = "Auto Farm Mastery" },
        { key = "AutoFarmFruitMastery", label = "Auto Fruit Mastery" },
        { key = "AutoFarmSwordMastery", label = "Auto Sword Mastery" },
        { key = "AutoFarmGunMastery",   label = "Auto Gun Mastery" },
        { kind = "cycle2", prefix = "Weapon", choices = { "Melee", "Sword", "Blox Fruit", "Gun" }, cb = function(c) ConfigValues.SelectedWeapon = c end },
    })

    UI.buildCardSection(FarmPage, "[12] Special Events & Items", y, {
        { key = "AutoCollectBones",       label = "Auto Collect Bones" },
        { key = "AutoCollectBerries",     label = "Auto Collect Berries" },
        { key = "AutoCollectDragonEggs",  label = "Auto Dragon Eggs" },
        { key = "AutoCollectBlazeEmber",  label = "Auto Blaze Ember" },
        { key = "AutoFarmSkullGuitar",    label = "Skull Guitar Mats" },
        { key = "AutoObtainDarkCoat",     label = "Obtain Dark Coat" },
        { key = "AutoObtainHallowScythe", label = "Obtain Hallow Scythe" },
        { key = "AutoObtainSwanGlasses",  label = "Obtain Swan Glasses" },
        { key = "AutoDarkBladeUpgrade",   label = "Dark Blade Upgrade" },
        { key = "AutoCompleteVolcanic",   label = "Complete Volcanic" },
    })

    -- TAB 3: SEA EVENTS & FISHING SYSTEM ([4] SEA EVENTS & [13] FISHING SYSTEM)
    local SeaFishPage = UI.createScrollPage("SeaFish_Page", 620)
    y = 6
    y = UI.buildCardSection(SeaFishPage, "[13] Fishing System & Auto Sell Fish", y, {
        { key = "AutoFishing",              label = "Auto Fishing" },
        { key = "AutoSellFish",             label = "Auto Sell Fish" },
        { key = "AutoBuyBait",              label = "Auto Buy Bait" },
        { key = "AutoSelectFishingRod",     label = "Auto Select Rod" },
        { key = "AutoFishingQuest",         label = "Auto Fishing Quest" },
        { key = "AutoCompleteFishingQuest", label = "Complete Fish Quest" },
        { kind = "cycle2", prefix = "Rod", choices = { "Auto", "Wooden Rod", "Fiberglass Rod", "Golden Rod", "Shark Rod" }, cb = function(c) ConfigValues.SelectedRod = c end },
        { kind = "action", label = "Sell All Fish Now", cb = function() BF.SellAllFishNow() end },
    })

    UI.buildCardSection(SeaFishPage, "[4] Sea Events", y, {
        { key = "AutoSeaEventFarm",       label = "Auto Sea Event Farm" },
        { key = "AutoBoatControl",        label = "Auto Boat Control" },
        { key = "AutoSeaBeast",           label = "Auto Sea Beast" },
        { key = "AutoPirateShip",         label = "Auto Pirate Ship" },
        { key = "AutoPirateRaid",         label = "Auto Pirate Raid" },
        { key = "AutoLeviathanHunt",      label = "Auto Leviathan Hunt" },
        { key = "AutoKitsuneEvent",       label = "Auto Kitsune Event" },
        { key = "AutoFindMirageIsland",   label = "Find Mirage Island" },
        { key = "AutoPrehistoricIsland",  label = "Prehistoric Island" },
        { key = "AutoVolcanicEvent",      label = "Auto Volcanic Event" },
    })

    -- TAB 4: FRUIT & SHOP ([2] FRUIT SYSTEM & [11] SHOP & ITEMS)
    local FruitPage = UI.createScrollPage("Fruit_Page", 680)
    y = 6
    y = UI.buildCardSection(FruitPage, "[2] Fruit System", y, {
        { key = "FruitESP",            label = "Fruit ESP" },
        { key = "FruitNotifier",       label = "Fruit Notifier" },
        { key = "AutoFindFruit",       label = "Auto Find Fruit" },
        { key = "AutoCollectFruit",    label = "Auto Collect Fruit" },
        { key = "AutoStoreFruit",      label = "Auto Store Fruit" },
        { key = "AutoBringFruit",      label = "Auto Bring Fruit" },
        { key = "AutoTeleportToFruit", label = "Teleport to Fruit" },
        { key = "AutoBuyRandomFruit",  label = "Buy Random Fruit" },
        { key = "AutoBuyFruitStock",   label = "Buy Fruit Stock" },
        { key = "AutoBuyMirageStock",  label = "Buy Mirage Stock" },
        { key = "ServerHopForFruit",   label = "Server Hop Fruit" },
    })

    UI.buildCardSection(FruitPage, "[11] Shop & Auto Buy Items", y, {
        { key = "AutoBuyFightingStyle",  label = "Buy Fighting Style" },
        { key = "AutoBuyLegendarySword", label = "Buy Legend Sword" },
        { key = "AutoBuyBuso",           label = "Auto Buy Buso" },
        { key = "AutoBuyGeppo",          label = "Auto Buy Geppo" },
        { key = "AutoBuySoru",           label = "Auto Buy Soru" },
        { key = "AutoBuyKen",            label = "Auto Buy Ken" },
        { key = "AutoBuyFruit",          label = "Auto Buy Fruit" },
        { key = "AutoBuyRaidChip",       label = "Auto Buy Raid Chip" },
        { key = "AutoBuyBaitShop",       label = "Auto Buy Bait" },
        { key = "AutoBuyAuraColor",      label = "Buy Aura Color" },
        { key = "AutoSpendStats",        label = "Auto Spend Stats" },
        { kind = "cycle", prefix = "Stat", choices = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, cb = function(c) ConfigValues.SelectedStat = c end },
    })

    -- TAB 5: RAID & RACE ([3] RAID & AWAKENING & [5] RACE & HAKI)
    local RaidPage = UI.createScrollPage("Raid_Page", 620)
    y = 6
    y = UI.buildCardSection(RaidPage, "[3] Raid & Awakening", y, {
        { key = "AutoRaid",          label = "Auto Raid" },
        { key = "AutoStartRaid",     label = "Auto Start Raid" },
        { key = "AutoCompleteRaid",  label = "Auto Complete Raid" },
        { key = "AutoBuyRaidChipR",  label = "Auto Buy Raid Chip" },
        { key = "AutoLawRaid",       label = "Auto Law Raid" },
        { key = "AutoAwakening",     label = "Auto Awakening" },
        { key = "AutoFarmFragments", label = "Auto Farm Fragments" },
        { key = "AutoDungeon",       label = "Auto Dungeon" },
        { key = "AutoFarmRaidBoss",  label = "Auto Farm Raid Boss" },
        { kind = "cycle2", prefix = "Chip", choices = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }, cb = function(c) ConfigValues.SelectedRaid = c end },
    })

    UI.buildCardSection(RaidPage, "[5] Race & Haki", y, {
        { key = "AutoRaceV2",           label = "Auto Race V2" },
        { key = "AutoRaceV3",           label = "Auto Race V3" },
        { key = "AutoRaceV4",           label = "Auto Race V4" },
        { key = "AutoTrial",            label = "Auto Trial" },
        { key = "AutoActivateRaceSkill",label = "Activate Race Skill" },
        { key = "AutoObservationHaki",  label = "Observation Haki" },
        { key = "AutoBusoHaki",         label = "Auto Buso Haki", cb = function(state)
            if state then
                BF.LastBusoTry = 0
                BF.EnsureHaki()
            end
        end },
        { key = "AutoFindMirage",       label = "Auto Find Mirage" },
        { key = "AutoCollectBlueGear",  label = "Collect Blue Gear" },
    })

    -- TAB 6: SWORD & FIGHTING STYLE ([6])
    local ItemsPage = UI.createScrollPage("Items_Page", 420)
    UI.buildCardSection(ItemsPage, "[6] Sword & Fighting Style", 6, {
        { key = "AutoObtainYama",            label = "Obtain Yama" },
        { key = "AutoObtainTushita",         label = "Obtain Tushita" },
        { key = "AutoObtainCDK",             label = "Cursed Dual Katana" },
        { key = "AutoObtainTTK",             label = "True Triple Katana" },
        { key = "AutoObtainRengoku",         label = "Obtain Rengoku" },
        { key = "AutoObtainSharkAnchor",     label = "Obtain Shark Anchor" },
        { key = "AutoObtainLegendarySwords", label = "Legendary Swords" },
        { key = "AutoObtainDeathStep",       label = "Obtain Death Step" },
        { key = "AutoObtainSharkmanKarate",  label = "Sharkman Karate" },
        { key = "AutoObtainElectricClaw",    label = "Obtain Electric Claw" },
        { key = "AutoObtainDragonTalon",     label = "Obtain Dragon Talon" },
        { key = "AutoObtainSuperhuman",      label = "Obtain Superhuman" },
    })

    -- TAB 7: ESP SYSTEM ([7])
    local ESPPage = UI.createScrollPage("ESP_Page", 380)
    UI.buildCardSection(ESPPage, "[7] ESP System", 6, {
        { key = "NPCESP",               label = "NPC ESP" },
        { key = "PlayerESP",            label = "Player ESP" },
        { key = "FruitESP_Tab",         label = "Fruit ESP", cb = function(s) setFeatureState("FruitESP", s, true) end },
        { key = "ChestESP",             label = "Chest ESP" },
        { key = "IslandESP",            label = "Island ESP" },
        { key = "BossESP",              label = "Boss ESP" },
        { key = "BerryESP",             label = "Berry ESP" },
        { key = "FlowerESP",            label = "Flower ESP" },
        { key = "LegendarySwordESP",    label = "Legend Sword ESP" },
        { key = "AuraColorDealerESP",   label = "Aura Dealer ESP" },
        { key = "MaterialESP",          label = "Material ESP" },
        { key = "EventESP",             label = "Event ESP" },
        { kind = "action", label = "Clear All ESP", cb = clearAllESP },
    })

    -- TAB 8: TELEPORT SYSTEM ([8])
    local TeleportPage = UI.createScrollPage("Teleport_Page", 420)
    UI.buildCardSection(TeleportPage, "[8] Teleport System", 6, {
        { kind = "action", label = "Teleport Sea 1", cb = function() BF.InvokeCommF("TravelMain") end },
        { kind = "action", label = "Teleport Sea 2", cb = function() BF.InvokeCommF("TravelDressrosa") end },
        { kind = "action", label = "Teleport Sea 3", cb = function() BF.InvokeCommF("TravelZou") end },
        { kind = "action", label = "Teleport Island", cb = function()
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            if locs then
                for _, l in ipairs(locs:GetChildren()) do
                    if l:IsA("BasePart") and (ConfigValues.SelectedIsland == "Auto" or l.Name == ConfigValues.SelectedIsland) then
                        BF.TweenTo(l.CFrame * CFrame.new(0, 35, 0))
                        break
                    end
                end
            end
        end },
        { kind = "action", label = "Teleport NPC", cb = function()
            local npc = BF.FindFishermanNPC() or (Workspace:FindFirstChild("NPCs") and Workspace.NPCs:FindFirstChildOfClass("Model"))
            if npc and npc:FindFirstChild("HumanoidRootPart") then
                BF.TweenTo(npc.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4))
            end
        end },
        { kind = "action", label = "Teleport Boss", cb = function()
            local enemies = Workspace:FindFirstChild("Enemies")
            if enemies then
                for _, e in ipairs(enemies:GetChildren()) do
                    local hum = e:FindFirstChildOfClass("Humanoid")
                    if hum and hum.MaxHealth >= 15000 and e:FindFirstChild("HumanoidRootPart") then
                        BF.TweenTo(e.HumanoidRootPart.CFrame * CFrame.new(0, 15, 0))
                        break
                    end
                end
            end
        end },
        { kind = "action", label = "Teleport Player", cb = function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    BF.TweenTo(p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0))
                    break
                end
            end
        end },
        { kind = "action", label = "Teleport Fruit", cb = function()
            for _, obj in ipairs(Workspace:GetChildren()) do
                if string.find(obj.Name, "Fruit") and obj:FindFirstChild("Handle") then
                    BF.TweenTo(obj.Handle.CFrame)
                    break
                end
            end
        end },
        { kind = "action", label = "Teleport Mirage", cb = function()
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            local m = locs and locs:FindFirstChild("Mirage Island")
            if m and m:IsA("BasePart") then BF.TweenTo(m.CFrame * CFrame.new(0, 80, 0)) end
        end },
        { kind = "action", label = "Teleport Prehistoric", cb = function()
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            local p = locs and locs:FindFirstChild("Prehistoric Island")
            if p and p:IsA("BasePart") then BF.TweenTo(p.CFrame * CFrame.new(0, 60, 0)) end
        end },
        { kind = "action", label = "Teleport Dungeon", cb = function()
            local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
            local d = locs and (locs:FindFirstChild("Raid") or locs:FindFirstChild("Dungeon"))
            if d and d:IsA("BasePart") then BF.TweenTo(d.CFrame * CFrame.new(0, 20, 0)) end
        end },
        { kind = "action", label = "Selected Location", cb = function()
            local q = BF.GetCurrentQuestData()
            if q then BF.TweenTo(q.fPos) end
        end },
    })

    -- TAB 9: PVP & MOVEMENT ([9] PVP SYSTEM & [10] MOVEMENT)
    local PvPPage = UI.createScrollPage("PvP_Page", 700)
    y = 6
    y = UI.buildCardSection(PvPPage, "[9] PvP System", y, {
        { key = "Aimbot",           label = "Aimbot" },
        { key = "SkillAim",         label = "Skill Aim" },
        { key = "CameraLock",       label = "Camera Lock" },
        { key = "AutoAttackPlayer", label = "Auto Attack Player" },
        { key = "KillAura",         label = "Kill Aura" },
        { key = "PlayerSnipe",      label = "Player Snipe" },
        { key = "SpectatePlayer",   label = "Spectate Player", cb = function(state)
            local cam = Workspace.CurrentCamera
            if not cam then return end
            if not state then
                local _, _, hum = BF.GetChar()
                if hum then cam.CameraSubject = hum end
            else
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChildOfClass("Humanoid") then
                        cam.CameraSubject = p.Character:FindFirstChildOfClass("Humanoid")
                        break
                    end
                end
            end
        end },
        { key = "AutoBounty",       label = "Auto Bounty" },
        { key = "AutoBusoOnKill",   label = "Auto Buso on Kill" },
        { key = "IgnoreSameTeam",   label = "Ignore Same Team" },
    })

    UI.buildCardSection(PvPPage, "[10] Movement", y, {
        { key = "Fly",               label = "Fly" },
        { key = "NoClip",            label = "No Clip" },
        { key = "WalkSpeedModifier", label = "Walk Speed Mod" },
        { key = "JumpPowerModifier", label = "Jump Power Mod" },
        { key = "InfiniteJump",      label = "Infinite Jump" },
        { key = "DashModifier",      label = "Dash Modifier" },
        { key = "InfiniteSoru",      label = "Infinite Soru" },
        { key = "WalkOnWater",       label = "Walk on Water" },
        { key = "InfiniteEnergy",    label = "Infinite Energy" },
        { key = "TeleportBypass",    label = "Teleport Bypass" },
        { kind = "slider", label = "Fly Speed", min = 20, max = 400, def = 120, isFloat = false, step = 5, suffix = "", cb = function(v) ConfigValues.FlySpeed = v end },
        { kind = "slider", label = "Walk Speed", min = 16, max = 300, def = 65, isFloat = false, step = 1, suffix = "", cb = function(v) ConfigValues.WalkSpeed = v end },
        { kind = "slider", label = "Jump Power", min = 50, max = 350, def = 100, isFloat = false, step = 5, suffix = "", cb = function(v) ConfigValues.JumpPower = v end },
    })

    -- TAB 10: PERFORMANCE, UI & UTILITIES ([14] & [15])
    local MiscPage = UI.createScrollPage("Misc_Page", 760)
    y = 6
    y = UI.buildCardSection(MiscPage, "[14] Performance & UI", y, {
        { key = "FPSBoost",       label = "FPS Boost", cb = function(state)
            if state then
                Lighting.GlobalShadows = false
                Lighting.FogEnd = 9e9
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic end
                end
            end
        end },
        { key = "RemoveEffects",  label = "Remove Effects", cb = function(state)
            if state then
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
                        v.Enabled = false
                    end
                end
            end
        end },
        { key = "RemoveLava",     label = "Remove Lava", cb = function(state)
            if state then
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if v:IsA("BasePart") and string.find(string.lower(v.Name), "lava") then
                        v:Destroy()
                    end
                end
            end
        end },
        { key = "ReduceGraphics", label = "Reduce Graphics", cb = function(state)
            pcall(function()
                settings().Rendering.QualityLevel = state and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
            end)
        end },
        { key = "BlackScreen",    label = "Black Screen", cb = function(state)
            local existing = TargetParent:FindFirstChild("Spooky_OverlayScreen")
            if existing then existing:Destroy() end
            if state then
                setFeatureState("WhiteScreen", false, true)
                local ov = Instance.new("ScreenGui", TargetParent)
                ov.Name = "Spooky_OverlayScreen"
                ov.IgnoreGuiInset = true
                ov.DisplayOrder = 500
                local f = Instance.new("Frame", ov)
                f.Size = UDim2.fromScale(1, 1)
                f.BackgroundColor3 = Color3.new(0, 0, 0)
            end
        end },
        { key = "WhiteScreen",    label = "White Screen", cb = function(state)
            local existing = TargetParent:FindFirstChild("Spooky_OverlayScreen")
            if existing then existing:Destroy() end
            if state then
                setFeatureState("BlackScreen", false, true)
                local ov = Instance.new("ScreenGui", TargetParent)
                ov.Name = "Spooky_OverlayScreen"
                ov.IgnoreGuiInset = true
                ov.DisplayOrder = 500
                local f = Instance.new("Frame", ov)
                f.Size = UDim2.fromScale(1, 1)
                f.BackgroundColor3 = Color3.new(1, 1, 1)
            end
        end },
        { key = "StretchScreen",  label = "Stretch Screen" },
        { kind = "cycle", prefix = "Font", choices = { "GothamBold", "Michroma", "Code", "FredokaOne", "SourceSansBold" }, cb = function(choice)
            local fEnum = Enum.Font[choice] or Enum.Font.GothamBold
            for _, lbl in ipairs(_G.SpookyThemedElements.AllTextLabels or {}) do
                if lbl and lbl.Parent then lbl.Font = fEnum end
            end
        end },
        { kind = "cycle", prefix = "Theme", choices = { "White", "Purple", "Red", "Cyan", "Green", "Blue", "Yellow", "Orange", "Pink", "Gold" }, cb = function(c)
            if _G.ApplyTheme then _G.ApplyTheme(c) end
        end },
        { kind = "action", label = "Save Config", cb = function()
            pcall(function()
                if writefile then
                    local dump = HttpService:JSONEncode({ toggles = FeatureStates, values = ConfigValues })
                    writefile("Spooky_BF_Config.json", dump)
                    notifyToggle("Config Saved", true)
                end
            end)
        end },
        { kind = "action", label = "Reset Config", cb = function()
            for k in pairs(FeatureStates) do setFeatureState(k, false) end
            pcall(function() if delfile and isfile and isfile("Spooky_BF_Config.json") then delfile("Spooky_BF_Config.json") end end)
            notifyToggle("Config Reset", false)
        end },
    })

    UI.buildCardSection(MiscPage, "[15] Utilities", y, {
        { key = "AntiAFK",               label = "Anti-AFK" },
        { key = "AutoRejoin",            label = "Auto Rejoin" },
        { key = "AutoExecute",           label = "Auto Execute" },
        { key = "DiscordWebhook",        label = "Discord Webhook" },
        { key = "AutoFarmSelectedMat",   label = "Farm Selected Mat" },
        { key = "AutoQuestBypass",       label = "Auto Quest Bypass" },
        { key = "AutoSelectWeapon",      label = "Auto Select Weapon" },
        { key = "AutoSelectTarget",      label = "Auto Select Target" },
        { key = "SafeMode",              label = "Safe Mode" },
        { kind = "action", label = "Server Hop", cb = function()
            pcall(function()
                local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
                local raw = game:HttpGet(url)
                local decoded = HttpService:JSONDecode(raw)
                for _, srv in ipairs(decoded.data or {}) do
                    if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
                        break
                    end
                end
            end)
        end },
    })
end

-- ============================================================================
-- 8. VÒNG LẶP THỰC THI THỜI GIAN THỰC (HEARTBEAT, STEPPED & SCHEDULER)
-- ============================================================================
do
    pcall(function()
        if isfile and readfile and isfile("Spooky_BF_Config.json") then
            local saved = HttpService:JSONDecode(readfile("Spooky_BF_Config.json"))
            if saved and saved.values then
                for k, v in pairs(saved.values) do ConfigValues[k] = v end
            end
            if saved and saved.toggles then
                for k, v in pairs(saved.toggles) do
                    if v == true then setFeatureState(k, true) end
                end
            end
        end
    end)

    -- Tự động bật Cường hóa (Auto Buso Haki) ngay khi bật Hub & mỗi lần hồi sinh
    setFeatureState("AutoBusoHaki", true)
    task.spawn(function()
        task.wait(0.6)
        if isCurrentSession() and FeatureStates["AutoBusoHaki"] then
            BF.LastBusoTry = 0
            BF.EnsureHaki()
        end
    end)
    registerConnection(LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.9)
        if isCurrentSession() and FeatureStates["AutoBusoHaki"] then
            BF.LastBusoTry = 0
            BF.EnsureHaki()
        end
    end))

    registerConnection(LocalPlayer.Idled:Connect(function()
        if FeatureStates["AntiAFK"] then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end))

    registerConnection(GuiService.ErrorMessageChanged:Connect(function()
        if FeatureStates["AutoRejoin"] then
            task.wait(2)
            pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
        end
    end))

    registerConnection(UserInputService.JumpRequest:Connect(function()
        if FeatureStates["InfiniteJump"] then
            local _, _, hum = BF.GetChar()
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end))

    local waterPad = Instance.new("Part")
    waterPad.Name = "Spooky_WaterPad"
    waterPad.Size = Vector3.new(18, 1, 18)
    waterPad.Anchored = true
    waterPad.Transparency = 1
    waterPad.CanCollide = false
    waterPad.Parent = Workspace

    -- Stepped Loop: NoClip, Movement Modifiers, Fly, Water Walk & Giữ quái gom chặt
    registerConnection(RunService.Stepped:Connect(function()
        if not isCurrentSession() then
            pcall(function() waterPad:Destroy() end)
            return
        end

        local char, hrp, hum = BF.GetChar()
        if not char or not hrp or not hum then return end

        local needNoClip = FeatureStates["NoClip"] or BF.IsTweening or FeatureStates["AutoFarmLevel"]
            or FeatureStates["AutoFarmNPC"] or FeatureStates["AutoFarmBoss"] or FeatureStates["AutoRaid"]
            or FeatureStates["AutoFarmBone"] or FeatureStates["AutoFarmKatakuri"]
        if needNoClip then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end

        if FeatureStates["BringMobs"] then
            if FeatureStates["AutoFarmBone"] and BF.BoneData.ClusterAnchor and BF.IsMobAlive(BF.BoneData.LockedTarget) then
                BF.BringEnemiesAround(BF.BoneData.ClusterAnchor, BF.BoneData.Mobs)
            elseif FeatureStates["AutoFarmKatakuri"] and BF.KataData.ClusterAnchor and BF.IsMobAlive(BF.KataData.LockedTarget) then
                BF.BringEnemiesAround(BF.KataData.ClusterAnchor, BF.KataData.Mobs)
            end
        end

        if FeatureStates["WalkSpeedModifier"] then
            hum.WalkSpeed = ConfigValues.WalkSpeed or 65
        end
        if FeatureStates["JumpPowerModifier"] then
            hum.UseJumpPower = true
            hum.JumpPower = ConfigValues.JumpPower or 100
        end
        if FeatureStates["InfiniteEnergy"] and char:FindFirstChild("Energy") then
            char.Energy.Value = char.Energy.MaxValue
        end

        if FeatureStates["WalkOnWater"] then
            waterPad.CanCollide = true
            waterPad.CFrame = CFrame.new(hrp.Position.X, -3.5, hrp.Position.Z)
        else
            waterPad.CanCollide = false
        end

        if FeatureStates["Fly"] then
            local moveDir = hum.MoveDirection
            local flySpd = ConfigValues.FlySpeed or 120
            local upVel = 0
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then upVel = flySpd end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then upVel = -flySpd end
            hrp.AssemblyLinearVelocity = Vector3.new(moveDir.X * flySpd, upVel, moveDir.Z * flySpd)
        end
    end))

    registerConnection(RunService.RenderStepped:Connect(function()
        if not isCurrentSession() then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end

        if FeatureStates["StretchScreen"] then
            local ratio = ConfigValues.StretchRatio or 0.80
            cam.CFrame = cam.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, ratio, 0, 0, 0, 1)
        end

        if FeatureStates["CameraLock"] or FeatureStates["Aimbot"] then
            local _, hrp = BF.GetChar()
            if hrp then
                local nearest, bestDist = nil, 450
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        if not (FeatureStates["IgnoreSameTeam"] and plr.Team == LocalPlayer.Team) then
                            local pHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                            local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
                            if pHrp and pHum and pHum.Health > 0 then
                                local d = (pHrp.Position - hrp.Position).Magnitude
                                if d < bestDist then
                                    bestDist = d
                                    nearest = pHrp
                                end
                            end
                        end
                    end
                end
                if nearest then
                    cam.CFrame = CFrame.new(cam.CFrame.Position, nearest.Position)
                end
            end
        end
    end))

    -- Vòng lặp chính cho Auto Farm Level, Bone, Kata, Fishing & Auto Sell Fish, Raid, Shop
    task.spawn(function()
        local lastFishSell = 0
        while isCurrentSession() do
            task.wait(0.15)
            pcall(function()
                local data = LocalPlayer:FindFirstChild("Data")
                if data and UI.StatLevelLbl and UI.StatBeliLbl then
                    local lv = data:FindFirstChild("Level") and data.Level.Value or 0
                    local beli = data:FindFirstChild("Beli") and data.Beli.Value or 0
                    local frag = data:FindFirstChild("Fragments") and data.Fragments.Value or 0
                    local race = data:FindFirstChild("Race") and data.Race.Value or "Human"
                    UI.StatLevelLbl.Text = string.format("Lv. %d | Sea %d", lv, BF.GetSea())
                    UI.StatBeliLbl.Text  = string.format("$%s | %df", tostring(beli), frag)
                    UI.StatTeamLbl.Text  = string.format("%s | %s", LocalPlayer.Team and LocalPlayer.Team.Name or "Pirate", tostring(race))
                end

                BF.EnsureHaki()

                if BF.CheckSafeMode() then return end

                if FeatureStates["AutoTradeBone"] then
                    BF.InvokeCommF("Bones", "Buy", 1, 1)
                end

                if FeatureStates["AutoSpawnCakePrince"] and not FeatureStates["AutoFarmKatakuri"] then
                    BF.InvokeCommF("CakePrinceSpawner", true)
                    BF.InvokeCommF("CakePrinceSpawner")
                end

                -- [13] FISHING SYSTEM & AUTO SELL FISH
                if FeatureStates["AutoSelectFishingRod"] then
                    BF.AutoSelectRod()
                end
                if FeatureStates["AutoBuyBait"] or FeatureStates["AutoBuyBaitShop"] then
                    BF.InvokeCommF("Fishing", "BuyBait", 1)
                end
                if FeatureStates["AutoFishingQuest"] then
                    BF.InvokeCommF("Fishing", "GetQuest")
                end
                if FeatureStates["AutoCompleteFishingQuest"] then
                    BF.InvokeCommF("Fishing", "CompleteQuest")
                end
                if FeatureStates["AutoFishing"] then
                    local rod = BF.AutoSelectRod()
                    if rod then
                        pcall(function() rod:Activate() end)
                        BF.InvokeCommF("Fishing", "Cast")
                        BF.InvokeCommF("Fishing", "Reel")
                    end
                end
                if FeatureStates["AutoSellFish"] and (tick() - lastFishSell >= 8) then
                    lastFishSell = tick()
                    BF.SellAllFishNow()
                end

                -- [11] AUTO SPEND STATS & SHOP
                if FeatureStates["AutoSpendStats"] then
                    BF.InvokeCommF("AddPoint", ConfigValues.SelectedStat or "Melee", 3)
                end
                if FeatureStates["AutoBuyRandomFruit"] then
                    BF.InvokeCommF("Cousin", "Buy")
                end
                if FeatureStates["AutoStoreFruit"] then
                    local bp = LocalPlayer:FindFirstChild("Backpack")
                    local char = LocalPlayer.Character
                    for _, cont in ipairs({ bp, char }) do
                        if cont then
                            for _, tool in ipairs(cont:GetChildren()) do
                                if tool:IsA("Tool") and string.find(tool.Name, "Fruit") then
                                    local origName = tool:GetAttribute("OriginalName") or tool.Name
                                    BF.InvokeCommF("StoreFruit", origName, tool)
                                end
                            end
                        end
                    end
                end

                -- [2] FRUIT COLLECT / BRING
                if FeatureStates["AutoCollectFruit"] or FeatureStates["AutoBringFruit"] then
                    local _, hrp = BF.GetChar()
                    if hrp then
                        for _, obj in ipairs(Workspace:GetChildren()) do
                            if string.find(obj.Name, "Fruit") and obj:FindFirstChild("Handle") then
                                if FeatureStates["AutoBringFruit"] then
                                    obj.Handle.CFrame = hrp.CFrame
                                else
                                    BF.TweenTo(obj.Handle.CFrame)
                                end
                            end
                        end
                    end
                end

                -- [1] AUTO FARM LEVEL / BONE / KATA / QUEST / NEAREST / BOSS
                if FeatureStates["AutoFarmLevel"] then
                    local lv = BF.GetPlayerLevel()
                    if lv <= 0 then return end -- Đợi dữ liệu Level load xong trước khi tìm đảo

                    local q = BF.GetCurrentQuestData()
                    local tagKey = tostring(lv) .. "_" .. tostring(q.quest) .. "_" .. tostring(q.lvl)
                    if BF.LastLoggedTarget ~= tagKey then
                        BF.LastLoggedTarget = tagKey
                        if _G.Spooky_Log then
                            _G.Spooky_Log(string.format("[FARM LV] Lv.%d (Sea %d) -> %s", lv, BF.GetSea(), tostring(q.mob)))
                        end
                    end

                    local _, hrp = BF.GetChar()

                    if BF.EnsureLevelQuest(q) then
                        -- Đang tự động di chuyển tới NPC nhận nhiệm vụ (nhận xong sẽ tự tắt AutoQuest)
                    else
                        local targetMob = nil
                        local bestDist = math.huge
                        local enemies = Workspace:FindFirstChild("Enemies")
                        if enemies and hrp then
                            for _, mob in ipairs(enemies:GetChildren()) do
                                local hum = mob:FindFirstChildOfClass("Humanoid")
                                local mHrp = mob:FindFirstChild("HumanoidRootPart")
                                if hum and hum.Health > 0 and mHrp then
                                    if string.find(mob.Name, q.mob, 1, true) then
                                        local d = (mHrp.Position - hrp.Position).Magnitude
                                        if d < bestDist then
                                            bestDist = d
                                            targetMob = mob
                                        end
                                    end
                                end
                            end
                        end
                        if targetMob and targetMob:FindFirstChild("HumanoidRootPart") then
                            local mHrp = targetMob.HumanoidRootPart
                            local farmY = ConfigValues.FarmDistance or 18
                            local offsetCF = CFrame.new(mHrp.Position + Vector3.new(0, farmY, 0), mHrp.Position)
                            BF.TweenTo(offsetCF)
                            local packed = BF.BringEnemiesAround(mHrp.Position, q.mob)
                            BF.AttackTarget(targetMob, packed)
                        else
                            BF.TweenTo(q.fPos)
                        end
                    end
                elseif FeatureStates["AutoFarmBone"] then
                    BF.RunBoneFarm()
                elseif FeatureStates["AutoFarmKatakuri"] then
                    BF.RunKatakuriFarm()
                elseif FeatureStates["AutoFarmNearestMob"] or FeatureStates["AutoFarmNPC"] then
                    local _, hrp = BF.GetChar()
                    local enemies = Workspace:FindFirstChild("Enemies")
                    if hrp and enemies then
                        local bestMob, bestDist = nil, 1500
                        for _, mob in ipairs(enemies:GetChildren()) do
                            local hum = mob:FindFirstChildOfClass("Humanoid")
                            local mHrp = mob:FindFirstChild("HumanoidRootPart")
                            if hum and hum.Health > 0 and mHrp then
                                local d = (mHrp.Position - hrp.Position).Magnitude
                                if d < bestDist then
                                    bestDist = d
                                    bestMob = mob
                                end
                            end
                        end
                        if bestMob then
                            BF.TweenTo(bestMob.HumanoidRootPart.CFrame * CFrame.new(0, ConfigValues.FarmDistance or 18, 0))
                            local packed = BF.BringEnemiesAround(bestMob.HumanoidRootPart.Position)
                            BF.AttackTarget(bestMob, packed)
                        end
                    end
                elseif FeatureStates["AutoFarmBoss"] or FeatureStates["AutoFarmAllBosses"] then
                    local enemies = Workspace:FindFirstChild("Enemies")
                    if enemies then
                        for _, mob in ipairs(enemies:GetChildren()) do
                            local hum = mob:FindFirstChildOfClass("Humanoid")
                            local mHrp = mob:FindFirstChild("HumanoidRootPart")
                            if hum and hum.Health > 0 and hum.MaxHealth >= 15000 and mHrp then
                                BF.TweenTo(mHrp.CFrame * CFrame.new(0, ConfigValues.FarmDistance or 18, 0))
                                BF.AttackTarget(mob)
                                break
                            end
                        end
                    end
                elseif FeatureStates["AutoQuest"] and not FeatureStates["AutoQuestBypass"] then
                    local lv = BF.GetPlayerLevel()
                    if lv > 0 then
                        local q = BF.GetCurrentQuestData()
                        BF.EnsureLevelQuest(q)
                    end
                end

                -- [3] AUTO RAID & AWAKENING
                if FeatureStates["AutoBuyRaidChip"] or FeatureStates["AutoBuyRaidChipR"] then
                    BF.InvokeCommF("RaidsNpc", "Select", ConfigValues.SelectedRaid or "Flame")
                end
                if FeatureStates["AutoAwakening"] then
                    BF.InvokeCommF("Awakener", "Check")
                    BF.InvokeCommF("Awakener", "Awaken")
                end
                if FeatureStates["AutoRaid"] or FeatureStates["AutoCompleteRaid"] then
                    local enemies = Workspace:FindFirstChild("Enemies")
                    local foundRaidMob = false
                    if enemies then
                        for _, mob in ipairs(enemies:GetChildren()) do
                            local hum = mob:FindFirstChildOfClass("Humanoid")
                            local mHrp = mob:FindFirstChild("HumanoidRootPart")
                            if hum and hum.Health > 0 and mHrp then
                                foundRaidMob = true
                                BF.TweenTo(mHrp.CFrame * CFrame.new(0, 18, 0))
                                local packed = BF.BringEnemiesAround(mHrp.Position)
                                BF.AttackTarget(mob, packed)
                                break
                            end
                        end
                    end
                    if not foundRaidMob then
                        local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
                        if locs then
                            for idx = 5, 1, -1 do
                                local isl = locs:FindFirstChild("Island " .. idx)
                                if isl and isl:IsA("BasePart") then
                                    BF.TweenTo(isl.CFrame * CFrame.new(0, 65, 0))
                                    break
                                end
                            end
                        end
                    end
                end

                -- [5] RACE SKILL
                if FeatureStates["AutoActivateRaceSkill"] then
                    BF.FireCommE("ActivateAbility")
                end

                -- [9] KILL AURA / AUTO ATTACK PLAYER
                if FeatureStates["KillAura"] or FeatureStates["AutoAttackPlayer"] then
                    local _, hrp = BF.GetChar()
                    if hrp then
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr ~= LocalPlayer and plr.Character then
                                if not (FeatureStates["IgnoreSameTeam"] and plr.Team == LocalPlayer.Team) then
                                    local pHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                                    local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
                                    if pHrp and pHum and pHum.Health > 0 and (pHrp.Position - hrp.Position).Magnitude <= 65 then
                                        BF.AttackTarget(plr.Character)
                                    end
                                end
                            end
                        end
                    end
                end
            end)
        end
    end)

    -- Vòng lặp cập nhật ESP nhẹ mỗi 1.5s
    local function attachTag(adornee, text, color)
        if not adornee or adornee:FindFirstChild("Spooky_ESP_Tag") then return end
        local bb = Instance.new("BillboardGui")
        bb.Name = "Spooky_ESP_Tag"
        bb.Adornee = adornee
        bb.Size = UDim2.new(0, 140, 0, 26)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Parent = adornee

        local lbl = Instance.new("TextLabel", bb)
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = text
        lbl.TextSize = 11
        lbl.TextColor3 = color
        lbl.TextStrokeTransparency = 0.4
    end

    task.spawn(function()
        while isCurrentSession() do
            task.wait(1.5)
            pcall(function()
                if FeatureStates["PlayerESP"] then
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                            attachTag(p.Character.Head, p.DisplayName, Color3.fromRGB(255, 95, 95))
                        end
                    end
                end
                if FeatureStates["FruitESP"] then
                    for _, obj in ipairs(Workspace:GetChildren()) do
                        if string.find(obj.Name, "Fruit") and obj:FindFirstChild("Handle") then
                            attachTag(obj.Handle, obj.Name, Color3.fromRGB(255, 215, 65))
                        end
                    end
                end
                if FeatureStates["ChestESP"] then
                    for _, obj in ipairs(Workspace:GetDescendants()) do
                        if obj:IsA("BasePart") and string.find(obj.Name, "Chest") then
                            attachTag(obj, obj.Name, Color3.fromRGB(80, 235, 255))
                        end
                    end
                end
                if FeatureStates["BossESP"] then
                    local enemies = Workspace:FindFirstChild("Enemies")
                    if enemies then
                        for _, mob in ipairs(enemies:GetChildren()) do
                            local hum = mob:FindFirstChildOfClass("Humanoid")
                            if hum and hum.MaxHealth >= 15000 and mob:FindFirstChild("Head") then
                                attachTag(mob.Head, "[BOSS] " .. mob.Name, Color3.fromRGB(220, 110, 255))
                            end
                        end
                    end
                end
                if FeatureStates["NPCESP"] then
                    local npcs = Workspace:FindFirstChild("NPCs")
                    if npcs then
                        for _, npc in ipairs(npcs:GetChildren()) do
                            if npc:FindFirstChild("Head") then
                                attachTag(npc.Head, npc.Name, Color3.fromRGB(120, 255, 160))
                            end
                        end
                    end
                end
            end)
        end
    end)
end

if _G.SpookyFinishStartup then
    _G.SpookyFinishStartup()
end
