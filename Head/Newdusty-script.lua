
local Services = {
    Players = game:GetService("Players"),
    TweenService = game:GetService("TweenService"),
    UserInputService = game:GetService("UserInputService"),
    RunService = game:GetService("RunService"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    CollectionService = game:GetService("CollectionService"),
    Lighting = game:GetService("Lighting"),
    VirtualUser = game:GetService("VirtualUser"),
    HttpService = game:GetService("HttpService"),
}

local LocalPlayer = Services.Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CurrentCamera = workspace.CurrentCamera

local env = (getgenv and getgenv()) or _G
if env.__MetanDustyCleanup then
    pcall(env.__MetanDustyCleanup)
end

local UI_NAME = "MetanHub_V15"
local existing = PlayerGui:FindFirstChild(UI_NAME)
if existing then
    existing:Destroy()
end

-- ═══════════════════════════════════════════════════════════════
-- ASSETS & THEME (METAN HUB v15)
-- ═══════════════════════════════════════════════════════════════
local Assets = {
    AnimeBG = "rbxassetid://15264359816",
    Tabs = {
        Main = "rbxassetid://7733960981",
        Visuals = "rbxassetid://7733774602",
        Combat = "rbxassetid://7733765307",
        Player = "rbxassetid://7743875962",
        Farm = "rbxassetid://7743872071",
        Whitelist = "rbxassetid://7734056411",
        Teleport = "rbxassetid://7733992789",
        Misc = "rbxassetid://7734058803",
        Atmosphere = "rbxassetid://7733746880",
        Credits = "rbxassetid://7733964719",
    },
    Controls = {
        Search = "rbxassetid://7734052925",
        Clear = "rbxassetid://10747384394",
        Check = "rbxassetid://7733715400",
        ChevronDown = "rbxassetid://7733717447",
        ChevronRight = "rbxassetid://7733717755",
        WinMin = "rbxassetid://10734896206",
        WinMax = "rbxassetid://10734886735",
        WinClose = "rbxassetid://10747384394",
        Sparkle = "rbxassetid://7734068321",
        Bell = "rbxassetid://70672086193734",
    },
    Devices = {
        Desktop = "rbxassetid://7733955793",
        Mobile = "rbxassetid://7734058979",
        Console = "rbxassetid://7733765307",
    },
    Sections = {
        Protection = "rbxassetid://7734056326",
        Troll = "rbxassetid://7743872492",
    }
}

local Theme = {
    WindowBg = Color3.fromRGB(24, 34, 54),
    WindowBorder = Color3.fromRGB(56, 82, 126),
    SidebarBg = Color3.fromRGB(18, 25, 42),
    CardBg = Color3.fromRGB(36, 50, 80),
    CardBorder = Color3.fromRGB(60, 85, 130),
    InputBg = Color3.fromRGB(22, 31, 49),
    AccentBlue = Color3.fromRGB(75, 145, 255),
    AccentGlow = Color3.fromRGB(120, 180, 255),
    ToggleOffBg = Color3.fromRGB(25, 34, 52),
    ToggleOffKnob = Color3.fromRGB(110, 125, 155),
    TextWhite = Color3.fromRGB(240, 245, 255),
    TextMuted = Color3.fromRGB(150, 168, 200),
    TextDarkMuted = Color3.fromRGB(105, 120, 150),
    OnlineGreen = Color3.fromRGB(52, 211, 153),
}

-- ═══════════════════════════════════════════════════════════════
-- CONNECTION & LIFECYCLE MANAGEMENT
-- ═══════════════════════════════════════════════════════════════
local IsAlive = true
local Connections = {}

local function AddConnection(conn)
    table.insert(Connections, conn)
    return conn
end

local function SafeCall(callback, ...)
    if not callback then return end
    local ok, err = pcall(callback, ...)
    if not ok then
        warn("[MetanHub Callback Error]:", err)
    end
end

local function Tween(instance, duration, props, style, dir)
    local tween = Services.TweenService:Create(
        instance,
        TweenInfo.new(duration, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out),
        props
    )
    tween:Play()
    return tween
end

local function GetDeviceInfo()
    if Services.UserInputService.TouchEnabled and not Services.UserInputService.KeyboardEnabled then
        return "Mobile", Assets.Devices.Mobile
    elseif Services.UserInputService.GamepadEnabled and not Services.UserInputService.KeyboardEnabled then
        return "Console", Assets.Devices.Console
    else
        return "Desktop PC", Assets.Devices.Desktop
    end
end

-- ═══════════════════════════════════════════════════════════════
-- GAME REFERENCES & REGISTRIES
-- ═══════════════════════════════════════════════════════════════
local function safeRequire(inst)
    if not inst then return nil end
    local ok, res = pcall(require, inst)
    return ok and res or nil
end

local Modules = Services.ReplicatedStorage:WaitForChild("Modules")
local Tables = Services.ReplicatedStorage:WaitForChild("Tables")

local Network = safeRequire(Modules:FindFirstChild("Network"))
local ClientGunHandler = safeRequire(Modules:FindFirstChild("ClientGunHandler"))
local MeleeHandler = safeRequire(Modules:FindFirstChild("MeleeHandler"))
local GunTable = safeRequire(Tables:FindFirstChild("GunTable"))
local MeleeTable = safeRequire(Tables:FindFirstChild("MeleeTable"))
local RareItems = safeRequire(Tables:FindFirstChild("RareItems")) or {}

local CameraFolder = Modules:FindFirstChild("Camera")
local CutsceneState = safeRequire(CameraFolder and CameraFolder:FindFirstChild("CutsceneState"))

local TerrainShared = Modules:FindFirstChild("TerrainShared")
local TerrainConstants = safeRequire(TerrainShared and TerrainShared:FindFirstChild("Constants"))
local RoadPath = safeRequire(TerrainShared and TerrainShared:FindFirstChild("Classes") and TerrainShared.Classes:FindFirstChild("Path") and TerrainShared.Classes.Path:FindFirstChild("RoadPath"))
local WorldSampler = safeRequire(TerrainShared and TerrainShared:FindFirstChild("Classes") and TerrainShared.Classes:FindFirstChild("Nav") and TerrainShared.Classes.Nav:FindFirstChild("WorldSampler"))

local CarQOL = Modules:FindFirstChild("CarQOLController")
local CarShared = CarQOL and CarQOL:FindFirstChild("Shared")
local CarUtil = safeRequire(CarShared and CarShared:FindFirstChild("CarUtil"))
local CarStats = safeRequire(CarShared and CarShared:FindFirstChild("CarStats"))

local NetworkFolder = Services.ReplicatedStorage:FindFirstChild("Network")
local DragRemote = Services.ReplicatedStorage:FindFirstChild("drag")
local EatRemote = Services.ReplicatedStorage:FindFirstChild("eat")

local RareSet = {}
for _, name in ipairs(RareItems) do
    RareSet[name] = true
end
RareSet["Golden Egg Launcher"] = true

local CommonFoodSet = {
    ["Bread"] = true, ["Burger"] = true, ["Donut"] = true,
    ["Onion"] = true, ["Pizza"] = true, ["Peper"] = true,
}

local FuelNames = {
    ["GasCan"] = true, ["gascan"] = true, ["DieselCan"] = true,
    ["OilCan"] = true, ["SmallOilCan"] = true, ["WaterCan"] = true,
    ["PremiumGasCan"] = true,
}

local ExcludedPropNames = {
    ["Grill"] = true, ["CampfireKit"] = true, ["Table"] = true, ["Chair"] = true,
    ["RockingChair"] = true, ["Couch"] = true, ["Door"] = true,
}

local KnownBossNames = {
    ["Shocker"] = true, ["Hazmat Mutant"] = true, ["Chef"] = true,
    ["Plant Mutant"] = true, ["Vampire"] = true, ["Farmer"] = true,
    ["Trucker"] = true, ["Gunslinger"] = true, ["Parlourman"] = true,
    ["Miss Karen"] = true, ["Broadcaster Bob"] = true, ["BroadcasterBobBoss"] = true,
    ["Werewolf"] = true, ["LeprechaunBoss"] = true, ["LeprechaunBossTest"] = true,
    ["TurkeyBoss"] = true, ["TurkeyMiniBoss"] = true, ["GingerbreadBrute"] = true,
    ["Krampus"] = true, ["Rudolph"] = true,
}

local KnownEnemyNames = {
    ["MutantBase"] = true, ["NormalMutant"] = true, ["LeatherArmouredMutant"] = true,
    ["ChainmailArmouredMutant"] = true, ["FireMutant"] = true, ["CrimsonFireMutant"] = true,
    ["Alien"] = true, ["QueenAlien"] = true, ["BuffMutant"] = true,
    ["BuffMutantExtendedDistance"] = true, ["CowboyMutant"] = true, ["EasterMutant"] = true,
    ["EasterWaveMutant"] = true, ["GunMutant"] = true, ["Bandit"] = true, ["Josep"] = true,
    ["StalkerMutant"] = true, ["SpiritMutant"] = true, ["GluttonMutant"] = true,
    ["SandMutant"] = true, ["Leprechaun"] = true, ["LeprechaunMinion"] = true,
    ["EvilChickenMutant"] = true, ["PoweredMutant"] = true, ["AcidSpitterMutant"] = true,
    ["DebrisThrowingMutant"] = true, ["ElectricMutant"] = true, ["FireworkMutant"] = true,
    ["ConfettiBombMutant"] = true, ["ExplodingMutant"] = true, ["GasMutant"] = true,
    ["DuplicationMutant"] = true, ["DuplicatedMutant"] = true, ["PinataMutant"] = true,
    ["WeakPinataMutant"] = true, ["Zombie"] = true, ["Mutant"] = true
}

local State = {
    DiagnosticTest = false,
    GunKillAura = false,
    GunAuraRange = 150,
    MeleeKillAura = false,
    MeleeAuraRange = 35,
    SmartBossCheck = true,
    NoRecoil = false,
    InfiniteAmmo = false,
    RapidFire = false,
    FastMelee = false,
    EggRapidAmmo = false,
    EggAutoGround = false,
    EggAutoFarm = false,
    EggFarmReturn = true,
    InfStamina = false,
    AntiCold = false,
    WalkSpeedBonus = 0,
    Fly = false,
    FlySpeed = 60,
    Noclip = false,
    InfJump = false,
    AutoEat = false,
    AutoRevive = false,
    AntiAFK = false,
    AutoCaps = false,
    AutoCollectables = false,
    BringCount = 5,
    CarBoost = false,
    CarBoostPower = 140,
    CarTuneBoost = false,
    EspEnemies = false,
    EspRare = false,
    EspGuns = false,
    EspCars = false,
    EspCaps = false,
    Fullbright = false,
    NoFog = false,
    AutoSaveConfig = true,
}

-- ═══════════════════════════════════════════════════════════════
-- JSON CONFIGURATION AUTO-SAVE & LOAD SYSTEM
-- ═══════════════════════════════════════════════════════════════
local CONFIG_FILE = "MetanHub_DustyTrip_Config.json"

local function SaveConfig()
    local writeFn = writefile or (env and env.writefile)
    if not writeFn then return false end

    local dataToSave = {}
    for key, val in pairs(State) do
        if key ~= "DiagnosticTest" and key ~= "EggAutoFarm" then
            dataToSave[key] = val
        end
    end

    local ok, encoded = pcall(function()
        return Services.HttpService:JSONEncode(dataToSave)
    end)
    if ok and encoded then
        pcall(writeFn, CONFIG_FILE, encoded)
        return true
    end
    return false
end

local function LoadConfig()
    local readFn = readfile or (env and env.readfile)
    local isFileFn = isfile or (env and env.isfile)
    if not (readFn and isFileFn) then return false end

    if isFileFn(CONFIG_FILE) then
        local ok, content = pcall(readFn, CONFIG_FILE)
        if ok and content and #content > 0 then
            local decOk, decoded = pcall(function()
                return Services.HttpService:JSONDecode(content)
            end)
            if decOk and type(decoded) == "table" then
                for k, v in pairs(decoded) do
                    if State[k] ~= nil and k ~= "DiagnosticTest" and k ~= "EggAutoFarm" then
                        State[k] = v
                    end
                end
                return true
            end
        end
    end
    return false
end

LoadConfig()

local OriginalGunStats = {}
local OriginalActiveGunStats = setmetatable({}, { __mode = "k" })
local OriginalMeleeStats = {}
local OriginalCarTunes = setmetatable({}, { __mode = "k" })
local OriginalCollide = setmetatable({}, { __mode = "k" })
local OriginalLighting = nil

-- ═══════════════════════════════════════════════════════════════
-- METAN HUB v15 GUI SETUP
-- ═══════════════════════════════════════════════════════════════
local MetanHub = {
    ToggleKey = Enum.KeyCode.RightControl
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = UI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local BASE_SIZE = Vector2.new(630, 430)
local MAX_SIZE = Vector2.new(740, 490)
local CurrentWindowSize = BASE_SIZE
local IsMaximized = false

local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.Size = UDim2.fromOffset(BASE_SIZE.X, BASE_SIZE.Y)
MainWindow.Position = UDim2.fromScale(0.5, 0.5)
MainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
MainWindow.BackgroundColor3 = Theme.WindowBg
MainWindow.BackgroundTransparency = 0.22
MainWindow.BorderSizePixel = 0
MainWindow.ClipsDescendants = true
MainWindow.Parent = ScreenGui

local WindowScale = Instance.new("UIScale")
WindowScale.Parent = MainWindow

local function AdjustScale()
    local viewport = CurrentCamera.ViewportSize
    if viewport.X <= 0 or viewport.Y <= 0 then return end
    local scaleX = (viewport.X - 24) / CurrentWindowSize.X
    local scaleY = (viewport.Y - 24) / CurrentWindowSize.Y
    WindowScale.Scale = math.clamp(math.min(scaleX, scaleY, 1), 0.50, 1)
end
AdjustScale()
AddConnection(CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(AdjustScale))

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainWindow

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.WindowBorder
MainStroke.Transparency = 0.4
MainStroke.Thickness = 1.2
MainStroke.Parent = MainWindow

local BackgroundAnime = Instance.new("ImageLabel")
BackgroundAnime.Name = "AnimeBackground"
BackgroundAnime.Size = UDim2.fromScale(1, 1)
BackgroundAnime.BackgroundTransparency = 1
BackgroundAnime.Image = Assets.AnimeBG
BackgroundAnime.ImageColor3 = Color3.fromRGB(180, 205, 255)
BackgroundAnime.ImageTransparency = 0.88
BackgroundAnime.ScaleType = Enum.ScaleType.Crop
BackgroundAnime.ZIndex = 1
BackgroundAnime.Parent = MainWindow

-- Notifications
local NotifContainer = Instance.new("Frame")
NotifContainer.Name = "NotifContainer"
NotifContainer.Size = UDim2.new(0, 250, 1, -24)
NotifContainer.Position = UDim2.new(1, -262, 0, 12)
NotifContainer.BackgroundTransparency = 1
NotifContainer.ClipsDescendants = false
NotifContainer.ZIndex = 25
NotifContainer.Parent = ScreenGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifLayout.Padding = UDim.new(0, 8)
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.Parent = NotifContainer

function MetanHub:Notify(title, message, duration)
    if not IsAlive then return end
    local dur = duration or 3.0

    local Wrapper = Instance.new("Frame")
    Wrapper.Name = "NotifWrapper"
    Wrapper.Size = UDim2.new(1, 0, 0, 48)
    Wrapper.BackgroundTransparency = 1
    Wrapper.BorderSizePixel = 0
    Wrapper.ClipsDescendants = false
    Wrapper.Parent = NotifContainer

    local ToastCard = Instance.new("CanvasGroup")
    ToastCard.Name = "ToastCard"
    ToastCard.Size = UDim2.fromScale(1, 1)
    ToastCard.Position = UDim2.fromOffset(35, 0)
    ToastCard.GroupTransparency = 1
    ToastCard.BackgroundColor3 = Color3.fromRGB(18, 25, 42)
    ToastCard.BorderSizePixel = 0
    ToastCard.Parent = Wrapper

    local ToastCorner = Instance.new("UICorner")
    ToastCorner.CornerRadius = UDim.new(0, 8)
    ToastCorner.Parent = ToastCard

    local ToastStroke = Instance.new("UIStroke")
    ToastStroke.Color = Theme.WindowBorder
    ToastStroke.Transparency = 0.45
    ToastStroke.Thickness = 1
    ToastStroke.Parent = ToastCard

    local IconHousing = Instance.new("Frame")
    IconHousing.Name = "IconHousing"
    IconHousing.Size = UDim2.fromOffset(26, 26)
    IconHousing.Position = UDim2.fromOffset(10, 8)
    IconHousing.BackgroundColor3 = Color3.fromRGB(28, 40, 65)
    IconHousing.BackgroundTransparency = 0.4
    IconHousing.BorderSizePixel = 0
    IconHousing.Parent = ToastCard

    local HousingCorner = Instance.new("UICorner")
    HousingCorner.CornerRadius = UDim.new(0, 6)
    HousingCorner.Parent = IconHousing

    local HousingStroke = Instance.new("UIStroke")
    HousingStroke.Color = Theme.AccentBlue
    HousingStroke.Thickness = 1
    HousingStroke.Transparency = 0.65
    HousingStroke.Parent = IconHousing

    local Bell = Instance.new("ImageLabel")
    Bell.Name = "Bell"
    Bell.Size = UDim2.fromOffset(14, 14)
    Bell.AnchorPoint = Vector2.new(0.5, 0.5)
    Bell.Position = UDim2.fromScale(0.5, 0.5)
    Bell.BackgroundTransparency = 1
    Bell.Image = Assets.Controls.Bell
    Bell.ImageColor3 = Theme.AccentBlue
    Bell.Parent = IconHousing

    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Size = UDim2.new(1, -48, 0, 14)
    TitleLbl.Position = UDim2.fromOffset(44, 7)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Font = Enum.Font.GothamBold
    TitleLbl.Text = string.upper(title)
    TitleLbl.TextColor3 = Theme.AccentBlue
    TitleLbl.TextSize = 10.5
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    TitleLbl.Parent = ToastCard

    local MsgLbl = Instance.new("TextLabel")
    MsgLbl.Size = UDim2.new(1, -48, 0, 14)
    MsgLbl.Position = UDim2.fromOffset(44, 21)
    MsgLbl.BackgroundTransparency = 1
    MsgLbl.Font = Enum.Font.GothamMedium
    MsgLbl.Text = message
    MsgLbl.TextColor3 = Theme.TextWhite
    MsgLbl.TextSize = 11
    MsgLbl.TextXAlignment = Enum.TextXAlignment.Left
    MsgLbl.TextTruncate = Enum.TextTruncate.AtEnd
    MsgLbl.Parent = ToastCard

    local ProgressTrack = Instance.new("Frame")
    ProgressTrack.Name = "ProgressTrack"
    ProgressTrack.Size = UDim2.new(1, -20, 0, 2)
    ProgressTrack.Position = UDim2.new(0, 10, 1, -5)
    ProgressTrack.BackgroundColor3 = Color3.fromRGB(12, 17, 28)
    ProgressTrack.BorderSizePixel = 0
    ProgressTrack.Parent = ToastCard

    local TrackCorner = Instance.new("UICorner")
    TrackCorner.CornerRadius = UDim.new(1, 0)
    TrackCorner.Parent = ProgressTrack

    local ProgressBar = Instance.new("Frame")
    ProgressBar.Name = "ProgressBar"
    ProgressBar.Size = UDim2.fromScale(1, 1)
    ProgressBar.BackgroundColor3 = Theme.AccentBlue
    ProgressBar.BorderSizePixel = 0
    ProgressBar.Parent = ProgressTrack

    local BarCorner = Instance.new("UICorner")
    BarCorner.CornerRadius = UDim.new(1, 0)
    BarCorner.Parent = ProgressBar

    Tween(ToastCard, 0.35, {
        Position = UDim2.fromOffset(0, 0),
        GroupTransparency = 0
    }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    Tween(ProgressBar, dur, {Size = UDim2.fromScale(0, 1)}, Enum.EasingStyle.Linear)

    task.delay(dur, function()
        if Wrapper.Parent then
            local exitTween = Tween(ToastCard, 0.22, {
                Position = UDim2.fromOffset(35, 0),
                GroupTransparency = 1
            }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

            exitTween.Completed:Connect(function()
                local collapse = Tween(Wrapper, 0.16, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                collapse.Completed:Connect(function()
                    Wrapper:Destroy()
                end)
            end)
        end
    end)
end

-- Floating Widget
local FloatingWidget = Instance.new("TextButton")
FloatingWidget.Name = "FloatingReopenBtn"
FloatingWidget.Size = UDim2.fromOffset(42, 42)
FloatingWidget.Position = UDim2.new(0, 15, 0.5, -21)
FloatingWidget.BackgroundColor3 = Theme.WindowBg
FloatingWidget.BackgroundTransparency = 0.2
FloatingWidget.Visible = false
FloatingWidget.Text = ""
FloatingWidget.Parent = ScreenGui

local WidgetCorner = Instance.new("UICorner")
WidgetCorner.CornerRadius = UDim.new(1, 0)
WidgetCorner.Parent = FloatingWidget

local WidgetStroke = Instance.new("UIStroke")
WidgetStroke.Color = Theme.AccentBlue
WidgetStroke.Thickness = 1.4
WidgetStroke.Parent = FloatingWidget

local WidgetIcon = Instance.new("ImageLabel")
WidgetIcon.Size = UDim2.fromOffset(20, 20)
WidgetIcon.Position = UDim2.fromOffset(11, 11)
WidgetIcon.BackgroundTransparency = 1
WidgetIcon.Image = Assets.Controls.Sparkle
WidgetIcon.ImageColor3 = Theme.AccentBlue
WidgetIcon.Parent = FloatingWidget

local IsWindowOpen = true
local function ToggleMainWindow(show)
    IsWindowOpen = show
    if show then
        FloatingWidget.Visible = false
        MainWindow.Visible = true
        MainWindow.Size = UDim2.fromOffset(CurrentWindowSize.X - 35, CurrentWindowSize.Y - 25)
        Tween(MainWindow, 0.3, {Size = UDim2.fromOffset(CurrentWindowSize.X, CurrentWindowSize.Y)}, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    else
        local hideTween = Tween(MainWindow, 0.22, {Size = UDim2.fromOffset(CurrentWindowSize.X - 40, CurrentWindowSize.Y - 30)}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        hideTween.Completed:Connect(function()
            if not IsWindowOpen and MainWindow.Parent then
                MainWindow.Visible = false
                FloatingWidget.Visible = true
            end
        end)
    end
end

local WidgetDrag, WidgetStart, WidgetStartPos, WidgetMoved = false, Vector3.zero, UDim2.identity, false
FloatingWidget.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        WidgetDrag = true
        WidgetMoved = false
        WidgetStart = input.Position
        WidgetStartPos = FloatingWidget.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                WidgetDrag = false
                if not WidgetMoved then
                    ToggleMainWindow(true)
                end
            end
        end)
    end
end)

AddConnection(Services.UserInputService.InputChanged:Connect(function(input)
    if WidgetDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - WidgetStart
        if delta.Magnitude > 6 then
            WidgetMoved = true
        end
        local vp = CurrentCamera.ViewportSize
        local newX = math.clamp(WidgetStartPos.X.Offset + delta.X, 10, vp.X - 52)
        local newY = math.clamp(WidgetStartPos.Y.Offset + delta.Y, -vp.Y/2 + 25, vp.Y/2 - 25)
        FloatingWidget.Position = UDim2.new(WidgetStartPos.X.Scale, newX, WidgetStartPos.Y.Scale, newY)
    end
end))

function MetanHub:SetToggleKey(keyCode)
    self.ToggleKey = keyCode
end

AddConnection(Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and not Services.UserInputService:GetFocusedTextBox() then
        if MetanHub.ToggleKey and input.KeyCode == MetanHub.ToggleKey then
            ToggleMainWindow(not IsWindowOpen)
        end
    end
end))

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundTransparency = 1
Header.ZIndex = 5
Header.Parent = MainWindow

local HubTitle = Instance.new("TextLabel")
HubTitle.Size = UDim2.fromOffset(200, 38)
HubTitle.Position = UDim2.fromOffset(16, 0)
HubTitle.BackgroundTransparency = 1
HubTitle.Font = Enum.Font.GothamMedium
HubTitle.Text = "Metan Hub v15  <font color=\"#6886b4\">Dusty Trip</font>"
HubTitle.RichText = true
HubTitle.TextColor3 = Theme.TextMuted
HubTitle.TextSize = 13
HubTitle.TextXAlignment = Enum.TextXAlignment.Left
HubTitle.Parent = Header

local PerfTag = Instance.new("Frame")
PerfTag.Size = UDim2.fromOffset(125, 22)
PerfTag.Position = UDim2.new(1, -332, 0, 8)
PerfTag.BackgroundColor3 = Color3.fromRGB(30, 42, 68)
PerfTag.BackgroundTransparency = 0.55
PerfTag.Parent = Header

local PerfCorner = Instance.new("UICorner")
PerfCorner.CornerRadius = UDim.new(0, 6)
PerfCorner.Parent = PerfTag

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.fromOffset(6, 6)
StatusDot.Position = UDim2.fromOffset(8, 8)
StatusDot.BackgroundColor3 = Theme.OnlineGreen
StatusDot.BorderSizePixel = 0
StatusDot.Parent = PerfTag

local DotCorner = Instance.new("UICorner")
DotCorner.CornerRadius = UDim.new(1, 0)
DotCorner.Parent = StatusDot

local PerfText = Instance.new("TextLabel")
PerfText.Size = UDim2.new(1, -22, 1, 0)
PerfText.Position = UDim2.fromOffset(18, 0)
PerfText.BackgroundTransparency = 1
PerfText.Font = Enum.Font.GothamMedium
PerfText.Text = "60 FPS • 40ms"
PerfText.TextColor3 = Theme.TextMuted
PerfText.TextSize = 10
PerfText.TextXAlignment = Enum.TextXAlignment.Left
PerfText.Parent = PerfTag

local frameCount, lastTime = 0, tick()
AddConnection(Services.RunService.RenderStepped:Connect(function()
    frameCount += 1
    if tick() - lastTime >= 1 then
        local fps = math.clamp(frameCount, 1, 240)
        local ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
        PerfText.Text = string.format("%d FPS • %dms", fps, ping)
        frameCount = 0
        lastTime = tick()
    end
end))

local devTextStr, devIconId = GetDeviceInfo()

local DeviceTag = Instance.new("Frame")
DeviceTag.Size = UDim2.fromOffset(98, 22)
DeviceTag.Position = UDim2.new(1, -196, 0, 8)
DeviceTag.BackgroundColor3 = Color3.fromRGB(35, 48, 75)
DeviceTag.BackgroundTransparency = 0.5
DeviceTag.ClipsDescendants = true
DeviceTag.Parent = Header

local DeviceCorner = Instance.new("UICorner")
DeviceCorner.CornerRadius = UDim.new(0, 6)
DeviceCorner.Parent = DeviceTag

local DevIcon = Instance.new("ImageLabel")
DevIcon.Size = UDim2.fromOffset(13, 13)
DevIcon.Position = UDim2.fromOffset(8, 4.5)
DevIcon.BackgroundTransparency = 1
DevIcon.Image = devIconId
DevIcon.ImageColor3 = Theme.TextMuted
DevIcon.ZIndex = 2
DevIcon.Parent = DeviceTag

local DevText = Instance.new("TextLabel")
DevText.Size = UDim2.new(1, -26, 1, 0)
DevText.Position = UDim2.fromOffset(26, 0)
DevText.BackgroundTransparency = 1
DevText.Font = Enum.Font.GothamMedium
DevText.Text = devTextStr
DevText.TextColor3 = Theme.TextMuted
DevText.TextSize = 11
DevText.TextXAlignment = Enum.TextXAlignment.Left
DevText.ZIndex = 2
DevText.Parent = DeviceTag

local Shimmer = Instance.new("Frame")
Shimmer.Size = UDim2.new(0, 32, 1.8, 0)
Shimmer.Position = UDim2.new(-0.8, 0, -0.4, 0)
Shimmer.Rotation = 25
Shimmer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Shimmer.BorderSizePixel = 0
Shimmer.ZIndex = 3
Shimmer.Parent = DeviceTag

local ShimmerGradient = Instance.new("UIGradient")
ShimmerGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(0.5, 0.45),
    NumberSequenceKeypoint.new(1, 1)
})
ShimmerGradient.Parent = Shimmer

task.spawn(function()
    while IsAlive and ScreenGui.Parent do
        Shimmer.Position = UDim2.new(-0.8, 0, -0.4, 0)
        Tween(Shimmer, 1.15, {Position = UDim2.new(1.7, 0, -0.4, 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        task.wait(4.2)
    end
end)

local function CreateDecalWinBtn(iconId, xOffset, callback)
    local btn = Instance.new("ImageButton")
    btn.Size = UDim2.fromOffset(15, 15)
    btn.Position = UDim2.new(1, xOffset, 0, 11)
    btn.BackgroundTransparency = 1
    btn.Image = iconId
    btn.ImageColor3 = Theme.TextMuted
    btn.Parent = Header

    btn.MouseEnter:Connect(function() Tween(btn, 0.15, {ImageColor3 = Theme.TextWhite}) end)
    btn.MouseLeave:Connect(function() Tween(btn, 0.15, {ImageColor3 = Theme.TextMuted}) end)
    btn.MouseButton1Click:Connect(callback)
end

CreateDecalWinBtn(Assets.Controls.WinMin, -76, function() ToggleMainWindow(false) end)
CreateDecalWinBtn(Assets.Controls.WinMax, -52, function()
    IsMaximized = not IsMaximized
    CurrentWindowSize = IsMaximized and MAX_SIZE or BASE_SIZE
    AdjustScale()
    Tween(MainWindow, 0.3, {Size = UDim2.fromOffset(CurrentWindowSize.X, CurrentWindowSize.Y)})
end)
CreateDecalWinBtn(Assets.Controls.WinClose, -28, function() ScreenGui:Destroy() end)

local Dragging, DragInput, DragStart, StartPos = false, nil, Vector3.zero, UDim2.identity
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = true
        DragStart = input.Position
        StartPos = MainWindow.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                Dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        DragInput = input
    end
end)

AddConnection(Services.UserInputService.InputChanged:Connect(function(input)
    if input == DragInput and Dragging then
        local delta = input.Position - DragStart
        local s = WindowScale.Scale
        local vp = CurrentCamera.ViewportSize

        local rawX = StartPos.X.Offset + (delta.X / s)
        local rawY = StartPos.Y.Offset + (delta.Y / s)

        local maxX = (vp.X / 2) / s
        local maxY = (vp.Y / 2) / s

        MainWindow.Position = UDim2.new(
            StartPos.X.Scale, math.clamp(rawX, -maxX + 60, maxX - 60),
            StartPos.Y.Scale, math.clamp(rawY, -maxY + 40, maxY - 40)
        )
    end
end))

-- Sidebar & Search
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 155, 1, -44)
Sidebar.Position = UDim2.fromOffset(12, 40)
Sidebar.BackgroundColor3 = Theme.SidebarBg
Sidebar.BackgroundTransparency = 0.5
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 4
Sidebar.Parent = MainWindow

local SideCorner = Instance.new("UICorner")
SideCorner.CornerRadius = UDim.new(0, 8)
SideCorner.Parent = Sidebar

local SideStroke = Instance.new("UIStroke")
SideStroke.Color = Theme.WindowBorder
SideStroke.Transparency = 0.7
SideStroke.Parent = Sidebar

local SearchBoxContainer = Instance.new("Frame")
SearchBoxContainer.Size = UDim2.new(1, -12, 0, 26)
SearchBoxContainer.Position = UDim2.fromOffset(6, 6)
SearchBoxContainer.BackgroundColor3 = Color3.fromRGB(28, 40, 65)
SearchBoxContainer.BackgroundTransparency = 0.5
SearchBoxContainer.Parent = Sidebar

local SearchCorner = Instance.new("UICorner")
SearchCorner.CornerRadius = UDim.new(0, 6)
SearchCorner.Parent = SearchBoxContainer

local SearchIcon = Instance.new("ImageLabel")
SearchIcon.Size = UDim2.fromOffset(12, 12)
SearchIcon.Position = UDim2.fromOffset(7, 7)
SearchIcon.BackgroundTransparency = 1
SearchIcon.Image = Assets.Controls.Search
SearchIcon.ImageColor3 = Theme.TextDarkMuted
SearchIcon.Parent = SearchBoxContainer

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -44, 1, 0)
SearchInput.Position = UDim2.fromOffset(24, 0)
SearchInput.BackgroundTransparency = 1
SearchInput.Font = Enum.Font.Gotham
SearchInput.PlaceholderText = "Search..."
SearchInput.PlaceholderColor3 = Theme.TextDarkMuted
SearchInput.Text = ""
SearchInput.TextColor3 = Theme.TextWhite
SearchInput.TextSize = 11
SearchInput.TextXAlignment = Enum.TextXAlignment.Left
SearchInput.ClearTextOnFocus = false
SearchInput.Parent = SearchBoxContainer

local ClearSearchBtn = Instance.new("ImageButton")
ClearSearchBtn.Size = UDim2.fromOffset(12, 12)
ClearSearchBtn.Position = UDim2.new(1, -18, 0.5, -6)
ClearSearchBtn.BackgroundTransparency = 1
ClearSearchBtn.Image = Assets.Controls.Clear
ClearSearchBtn.ImageColor3 = Theme.TextDarkMuted
ClearSearchBtn.Visible = false
ClearSearchBtn.Parent = SearchBoxContainer

ClearSearchBtn.MouseEnter:Connect(function() Tween(ClearSearchBtn, 0.15, {ImageColor3 = Theme.TextWhite}) end)
ClearSearchBtn.MouseLeave:Connect(function() Tween(ClearSearchBtn, 0.15, {ImageColor3 = Theme.TextDarkMuted}) end)

local TabScroll = Instance.new("ScrollingFrame")
TabScroll.Name = "TabScroll"
TabScroll.Size = UDim2.new(1, 0, 1, -38)
TabScroll.Position = UDim2.fromOffset(0, 36)
TabScroll.BackgroundTransparency = 1
TabScroll.BorderSizePixel = 0
TabScroll.ScrollBarThickness = 0
TabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
TabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabScroll.Parent = Sidebar

local TabLayout = Instance.new("UIListLayout")
TabLayout.Padding = UDim.new(0, 2)
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Parent = TabScroll

local TabPadding = Instance.new("UIPadding")
TabPadding.PaddingTop = UDim.new(0, 2)
TabPadding.PaddingLeft = UDim.new(0, 4)
TabPadding.PaddingRight = UDim.new(0, 4)
TabPadding.Parent = TabScroll

local NoResultsLabel = Instance.new("TextLabel")
NoResultsLabel.Size = UDim2.new(1, -10, 0, 30)
NoResultsLabel.Position = UDim2.fromOffset(5, 10)
NoResultsLabel.BackgroundTransparency = 1
NoResultsLabel.Font = Enum.Font.Gotham
NoResultsLabel.Text = "No tabs found"
NoResultsLabel.TextColor3 = Theme.TextDarkMuted
NoResultsLabel.TextSize = 11
NoResultsLabel.Visible = false
NoResultsLabel.Parent = TabScroll

local FloatingTabIndicator = Instance.new("Frame")
FloatingTabIndicator.Name = "FloatingTabIndicator"
FloatingTabIndicator.Size = UDim2.new(0, 3, 0, 16)
FloatingTabIndicator.AnchorPoint = Vector2.new(0, 0.5)
FloatingTabIndicator.Position = UDim2.fromOffset(6, -50)
FloatingTabIndicator.BackgroundColor3 = Theme.AccentBlue
FloatingTabIndicator.BorderSizePixel = 0
FloatingTabIndicator.ZIndex = 8
FloatingTabIndicator.Parent = Sidebar

local IndCorner = Instance.new("UICorner")
IndCorner.CornerRadius = UDim.new(1, 0)
IndCorner.Parent = FloatingTabIndicator

local IndGlow = Instance.new("UIStroke")
IndGlow.Color = Theme.AccentGlow
IndGlow.Thickness = 1
IndGlow.Transparency = 0.4
IndGlow.Parent = FloatingTabIndicator

local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -182, 1, -44)
ContentArea.Position = UDim2.fromOffset(174, 40)
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true
ContentArea.ZIndex = 4
ContentArea.Parent = MainWindow

local PageTitle = Instance.new("TextLabel")
PageTitle.Size = UDim2.new(1, 0, 0, 26)
PageTitle.Position = UDim2.fromOffset(4, 0)
PageTitle.BackgroundTransparency = 1
PageTitle.Font = Enum.Font.GothamBold
PageTitle.Text = "Main"
PageTitle.TextColor3 = Theme.TextWhite
PageTitle.TextSize = 20
PageTitle.TextXAlignment = Enum.TextXAlignment.Left
PageTitle.Parent = ContentArea

local TabPages = {}
local TabButtons = {}
local CurrentActiveBtn = nil
local CurrentActiveTab = ""

local function UpdateIndicatorPosition(instant)
    if not CurrentActiveBtn or not CurrentActiveBtn.Visible then
        Tween(FloatingTabIndicator, 0.2, {BackgroundTransparency = 1})
        Tween(IndGlow, 0.2, {Transparency = 1})
        return
    end

    Tween(FloatingTabIndicator, 0.2, {BackgroundTransparency = 0})
    Tween(IndGlow, 0.2, {Transparency = 0.4})

    local s = WindowScale.Scale
    local targetAbsoluteY = CurrentActiveBtn.AbsolutePosition.Y
    local sidebarAbsoluteY = Sidebar.AbsolutePosition.Y
    local btnHeight = CurrentActiveBtn.AbsoluteSize.Y
    local targetYOffset = ((targetAbsoluteY - sidebarAbsoluteY) / s) + (btnHeight / (2 * s))

    if instant or FloatingTabIndicator.Position.Y.Offset <= 0 then
        FloatingTabIndicator.Position = UDim2.fromOffset(6, targetYOffset)
        return
    end

    Tween(FloatingTabIndicator, 0.35, {
        Position = UDim2.fromOffset(6, targetYOffset)
    }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
end

TabScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function() UpdateIndicatorPosition(true) end)
WindowScale:GetPropertyChangedSignal("Scale"):Connect(function() UpdateIndicatorPosition(true) end)

local function ExecuteSearch()
    local raw = SearchInput.Text
    local query = string.lower(raw:match("^%s*(.-)%s*$") or "")
    ClearSearchBtn.Visible = (raw ~= "")

    local visibleCount = 0
    for tabName, tabBtn in pairs(TabButtons) do
        local isMatch = (query == "") or (string.find(string.lower(tabName), query, 1, true) ~= nil)
        tabBtn.Visible = isMatch
        if isMatch then visibleCount += 1 end
    end

    NoResultsLabel.Visible = (visibleCount == 0)
    task.defer(function() UpdateIndicatorPosition(false) end)
end

SearchInput:GetPropertyChangedSignal("Text"):Connect(ExecuteSearch)
ClearSearchBtn.MouseButton1Click:Connect(function()
    SearchInput.Text = ""
    ExecuteSearch()
end)

-- Card Factory
local TabMethods = {}
TabMethods.__index = TabMethods

function MetanHub:CreateTab(name, iconId)
    local PageGroup = Instance.new("CanvasGroup")
    PageGroup.Name = name .. "_Group"
    PageGroup.Size = UDim2.new(1, 0, 1, -32)
    PageGroup.Position = UDim2.fromOffset(0, 32)
    PageGroup.BackgroundTransparency = 1
    PageGroup.BorderSizePixel = 0
    PageGroup.GroupTransparency = 1
    PageGroup.Visible = false
    PageGroup.Parent = ContentArea

    local PageScroll = Instance.new("ScrollingFrame")
    PageScroll.Name = name .. "_Scroll"
    PageScroll.Size = UDim2.fromScale(1, 1)
    PageScroll.BackgroundTransparency = 1
    PageScroll.BorderSizePixel = 0
    PageScroll.ScrollBarThickness = 3
    PageScroll.ScrollBarImageColor3 = Color3.fromRGB(56, 82, 126)
    PageScroll.ScrollBarImageTransparency = 0.5
    PageScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    PageScroll.Parent = PageGroup

    local PageList = Instance.new("UIListLayout")
    PageList.Padding = UDim.new(0, 6)
    PageList.SortOrder = Enum.SortOrder.LayoutOrder
    PageList.Parent = PageScroll

    local PagePadding = Instance.new("UIPadding")
    PagePadding.PaddingRight = UDim.new(0, 10)
    PagePadding.PaddingLeft = UDim.new(0, 4)
    PagePadding.PaddingTop = UDim.new(0, 2)
    PagePadding.PaddingBottom = UDim.new(0, 8)
    PagePadding.Parent = PageScroll

    local TabBtn = Instance.new("TextButton")
    TabBtn.Name = name
    TabBtn.Size = UDim2.new(1, 0, 0, 28)
    TabBtn.BackgroundColor3 = Color3.fromRGB(35, 52, 85)
    TabBtn.BackgroundTransparency = 1
    TabBtn.Text = ""
    TabBtn.AutoButtonColor = false
    TabBtn.Parent = TabScroll

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = TabBtn

    local TabIcon = Instance.new("ImageLabel")
    TabIcon.Name = "TabIcon"
    TabIcon.Size = UDim2.fromOffset(14, 14)
    TabIcon.Position = UDim2.fromOffset(14, 7)
    TabIcon.BackgroundTransparency = 1
    TabIcon.Image = iconId
    TabIcon.ImageColor3 = Theme.TextMuted
    TabIcon.Parent = TabBtn

    local TabLabel = Instance.new("TextLabel")
    TabLabel.Size = UDim2.new(1, -56, 1, 0)
    TabLabel.Position = UDim2.fromOffset(34, 0)
    TabLabel.BackgroundTransparency = 1
    TabLabel.Font = Enum.Font.GothamMedium
    TabLabel.Text = name
    TabLabel.TextColor3 = Theme.TextMuted
    TabLabel.TextSize = 12
    TabLabel.TextXAlignment = Enum.TextXAlignment.Left
    TabLabel.Parent = TabBtn

    local ArrowIndicator = Instance.new("ImageLabel")
    ArrowIndicator.Name = "Arrow"
    ArrowIndicator.Size = UDim2.fromOffset(13, 13)
    ArrowIndicator.Position = UDim2.new(1, -20, 0.5, -6.5)
    ArrowIndicator.BackgroundTransparency = 1
    ArrowIndicator.Image = Assets.Controls.ChevronDown
    ArrowIndicator.Rotation = 0
    ArrowIndicator.ImageColor3 = Theme.TextDarkMuted
    ArrowIndicator.Parent = TabBtn

    local function SwitchTo()
        if CurrentActiveTab == name then return end

        if CurrentActiveTab ~= "" and TabPages[CurrentActiveTab] then
            local prevBtn = TabButtons[CurrentActiveTab]
            local prevPage = TabPages[CurrentActiveTab]

            prevPage.Group.Visible = false
            prevPage.Group.GroupTransparency = 1
            Tween(prevBtn, 0.2, {BackgroundTransparency = 1})
            Tween(prevBtn:FindFirstChildOfClass("TextLabel"), 0.2, {TextColor3 = Theme.TextMuted})

            local prevIcon = prevBtn:FindFirstChild("TabIcon")
            if prevIcon then Tween(prevIcon, 0.2, {ImageColor3 = Theme.TextMuted}) end

            local prevArrow = prevBtn:FindFirstChild("Arrow")
            if prevArrow then Tween(prevArrow, 0.2, {Rotation = 0, ImageColor3 = Theme.TextDarkMuted}) end
        end

        CurrentActiveTab = name
        CurrentActiveBtn = TabBtn
        PageTitle.Text = name
        PageScroll.CanvasPosition = Vector2.zero

        PageGroup.Visible = true
        PageGroup.GroupTransparency = 1
        PageGroup.Position = UDim2.fromOffset(12, 32)

        Tween(PageGroup, 0.22, {
            Position = UDim2.fromOffset(0, 32),
            GroupTransparency = 0
        }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

        Tween(TabBtn, 0.2, {BackgroundTransparency = 0.5})
        Tween(TabLabel, 0.2, {TextColor3 = Theme.TextWhite})
        Tween(TabIcon, 0.25, {ImageColor3 = Theme.AccentBlue})
        Tween(ArrowIndicator, 0.2, {Rotation = 180, ImageColor3 = Theme.AccentBlue})

        UpdateIndicatorPosition(false)
    end

    TabBtn.MouseButton1Click:Connect(SwitchTo)
    TabButtons[name] = TabBtn
    TabPages[name] = {Group = PageGroup, Scroll = PageScroll}

    if CurrentActiveTab == "" then
        task.defer(SwitchTo)
    end

    return setmetatable({Scroll = PageScroll, Group = PageGroup}, TabMethods)
end

local function CreateCardBase(parent, height)
    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, 0, 0, height or 32)
    Card.BackgroundColor3 = Theme.CardBg
    Card.BackgroundTransparency = 0.65
    Card.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Card

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Theme.CardBorder
    Stroke.Transparency = 0.7
    Stroke.Parent = Card

    return Card
end

function TabMethods:CreateSection(title, iconId)
    local Sec = Instance.new("Frame")
    Sec.Name = "SectionHeader"
    Sec.Size = UDim2.new(1, 0, 0, 24)
    Sec.BackgroundTransparency = 1
    Sec.Parent = self.Scroll

    local PosX = 2
    if iconId then
        local Icon = Instance.new("ImageLabel")
        Icon.Size = UDim2.fromOffset(13, 13)
        Icon.Position = UDim2.fromOffset(2, 5)
        Icon.BackgroundTransparency = 1
        Icon.Image = iconId
        Icon.ImageColor3 = Theme.AccentBlue
        Icon.Parent = Sec
        PosX = 20
    end

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -PosX, 1, 0)
    Label.Position = UDim2.fromOffset(PosX, 0)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.GothamBold
    Label.Text = title
    Label.TextColor3 = Theme.TextWhite
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Sec
    return Sec
end

function TabMethods:CreateParagraph(title, content)
    local Card = CreateCardBase(self.Scroll, 48)
    Card.AutomaticSize = Enum.AutomaticSize.Y

    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 8)
    Padding.PaddingBottom = UDim.new(0, 8)
    Padding.PaddingLeft = UDim.new(0, 12)
    Padding.PaddingRight = UDim.new(0, 12)
    Padding.Parent = Card

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 3)
    Layout.Parent = Card

    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Size = UDim2.new(1, 0, 0, 16)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Font = Enum.Font.GothamBold
    TitleLbl.Text = title
    TitleLbl.TextColor3 = Theme.AccentBlue
    TitleLbl.TextSize = 12
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.Parent = Card

    local ContentLbl = Instance.new("TextLabel")
    ContentLbl.Size = UDim2.new(1, 0, 0, 0)
    ContentLbl.AutomaticSize = Enum.AutomaticSize.Y
    ContentLbl.BackgroundTransparency = 1
    ContentLbl.Font = Enum.Font.Gotham
    ContentLbl.Text = content
    ContentLbl.TextColor3 = Theme.TextMuted
    ContentLbl.TextSize = 11
    ContentLbl.TextWrapped = true
    ContentLbl.TextXAlignment = Enum.TextXAlignment.Left
    ContentLbl.Parent = Card

    return {
        Instance = Card,
        Set = function(_, newTitle, newContent)
            TitleLbl.Text = newTitle
            if newContent then
                ContentLbl.Text = newContent
            end
        end
    }
end

function TabMethods:CreateButton(text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Name = "ButtonCard"
    Btn.Size = UDim2.new(1, 0, 0, 32)
    Btn.BackgroundColor3 = Theme.CardBg
    Btn.BackgroundTransparency = 0.65
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.Parent = self.Scroll

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Btn

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Theme.CardBorder
    Stroke.Transparency = 0.7
    Stroke.Parent = Btn

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -34, 1, 0)
    Label.Position = UDim2.fromOffset(12, 0)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.GothamMedium
    Label.Text = text
    Label.TextColor3 = Theme.TextWhite
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Btn

    local Chevron = Instance.new("ImageLabel")
    Chevron.Size = UDim2.fromOffset(13, 13)
    Chevron.Position = UDim2.new(1, -22, 0.5, -6.5)
    Chevron.BackgroundTransparency = 1
    Chevron.Image = Assets.Controls.ChevronRight
    Chevron.ImageColor3 = Theme.TextDarkMuted
    Chevron.Parent = Btn

    Btn.MouseEnter:Connect(function()
        Tween(Btn, 0.15, {BackgroundTransparency = 0.45})
        Tween(Chevron, 0.15, {ImageColor3 = Theme.TextWhite})
    end)
    Btn.MouseLeave:Connect(function()
        Tween(Btn, 0.15, {BackgroundTransparency = 0.65})
        Tween(Chevron, 0.15, {ImageColor3 = Theme.TextDarkMuted})
    end)
    Btn.MouseButton1Click:Connect(function()
        SafeCall(callback)
    end)

    return Btn
end

function TabMethods:CreateToggle(text, default, callback)
    local TState = default or false
    local ToggleCard = CreateCardBase(self.Scroll, 32)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -55, 1, 0)
    Label.Position = UDim2.fromOffset(12, 0)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.GothamMedium
    Label.Text = text
    Label.TextColor3 = Theme.TextWhite
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = ToggleCard

    local BoxSwitch = Instance.new("Frame")
    BoxSwitch.Size = UDim2.fromOffset(36, 18)
    BoxSwitch.Position = UDim2.new(1, -48, 0.5, -9)
    BoxSwitch.BackgroundColor3 = TState and Theme.AccentBlue or Theme.ToggleOffBg
    BoxSwitch.Parent = ToggleCard

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(0, 4)
    SwitchCorner.Parent = BoxSwitch

    local SwitchStroke = Instance.new("UIStroke")
    SwitchStroke.Color = TState and Theme.AccentGlow or Theme.CardBorder
    SwitchStroke.Thickness = 1
    SwitchStroke.Transparency = TState and 0.4 or 0.8
    SwitchStroke.Parent = BoxSwitch

    local SquareKnob = Instance.new("Frame")
    SquareKnob.Size = UDim2.fromOffset(12, 12)
    SquareKnob.Position = TState and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
    SquareKnob.BackgroundColor3 = TState and Color3.new(1, 1, 1) or Theme.ToggleOffKnob
    SquareKnob.Parent = BoxSwitch

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(0, 2.5)
    KnobCorner.Parent = SquareKnob

    local ClickTrigger = Instance.new("TextButton")
    ClickTrigger.Size = UDim2.fromScale(1, 1)
    ClickTrigger.BackgroundTransparency = 1
    ClickTrigger.Text = ""
    ClickTrigger.Parent = ToggleCard

    local function SetState(newState, skipCallback)
        TState = newState == true
        local targetPos = TState and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
        local targetBoxColor = TState and Theme.AccentBlue or Theme.ToggleOffBg
        local targetKnobColor = TState and Color3.new(1, 1, 1) or Theme.ToggleOffKnob

        Tween(SquareKnob, 0.2, {Position = targetPos, BackgroundColor3 = targetKnobColor})
        Tween(BoxSwitch, 0.2, {BackgroundColor3 = targetBoxColor})
        Tween(SwitchStroke, 0.2, {
            Color = TState and Theme.AccentGlow or Theme.CardBorder,
            Transparency = TState and 0.4 or 0.8
        })

        if not skipCallback then
            task.spawn(SafeCall, callback, TState)
        end
    end

    ClickTrigger.MouseButton1Click:Connect(function() SetState(not TState) end)
    ClickTrigger.MouseEnter:Connect(function() Tween(ToggleCard, 0.15, {BackgroundTransparency = 0.45}) end)
    ClickTrigger.MouseLeave:Connect(function() Tween(ToggleCard, 0.15, {BackgroundTransparency = 0.65}) end)

    return {
        Instance = ToggleCard,
        Set = function(_, val, silent) SetState(val, silent) end,
        Get = function() return TState end
    }
end

function TabMethods:CreateSlider(text, min, max, default, callback)
    local CurrentVal = math.clamp(default or min, min, max)
    local SliderCard = CreateCardBase(self.Scroll, 32)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -155, 1, 0)
    Label.Position = UDim2.fromOffset(12, 0)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.GothamMedium
    Label.Text = text
    Label.TextColor3 = Theme.TextWhite
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = SliderCard

    local ControlHolder = Instance.new("Frame")
    ControlHolder.Size = UDim2.fromOffset(135, 32)
    ControlHolder.Position = UDim2.new(1, -145, 0, 0)
    ControlHolder.BackgroundTransparency = 1
    ControlHolder.Parent = SliderCard

    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Size = UDim2.fromOffset(26, 32)
    ValueLabel.Position = UDim2.fromOffset(0, 0)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Font = Enum.Font.GothamMedium
    ValueLabel.Text = tostring(CurrentVal)
    ValueLabel.TextColor3 = Theme.TextMuted
    ValueLabel.TextSize = 12
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValueLabel.Parent = ControlHolder

    local Track = Instance.new("Frame")
    Track.Size = UDim2.fromOffset(96, 4)
    Track.Position = UDim2.fromOffset(36, 14)
    Track.BackgroundColor3 = Color3.fromRGB(20, 28, 45)
    Track.BorderSizePixel = 0
    Track.Parent = ControlHolder

    local TrackCorner = Instance.new("UICorner")
    TrackCorner.CornerRadius = UDim.new(1, 0)
    TrackCorner.Parent = Track

    local Fill = Instance.new("Frame")
    local initRatio = (CurrentVal - min) / math.max(max - min, 1)
    Fill.Size = UDim2.fromScale(initRatio, 1)
    Fill.BackgroundColor3 = Theme.AccentBlue
    Fill.BorderSizePixel = 0
    Fill.Parent = Track

    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(1, 0)
    FillCorner.Parent = Fill

    local Thumb = Instance.new("Frame")
    Thumb.Size = UDim2.fromOffset(18, 10)
    Thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    Thumb.Position = UDim2.new(initRatio, 0, 0.5, 0)
    Thumb.BackgroundColor3 = Theme.AccentBlue
    Thumb.BorderSizePixel = 0
    Thumb.Parent = Track

    local ThumbCorner = Instance.new("UICorner")
    ThumbCorner.CornerRadius = UDim.new(1, 0)
    ThumbCorner.Parent = Thumb

    local DragBtn = Instance.new("TextButton")
    DragBtn.Size = UDim2.new(1, 16, 1, 20)
    DragBtn.Position = UDim2.fromOffset(-8, -10)
    DragBtn.BackgroundTransparency = 1
    DragBtn.Text = ""
    DragBtn.Parent = Track

    local function SetValue(val, skipCallback)
        CurrentVal = math.clamp(math.floor(val), min, max)
        local pct = (CurrentVal - min) / math.max(max - min, 1)
        ValueLabel.Text = tostring(CurrentVal)
        Fill.Size = UDim2.fromScale(pct, 1)
        Thumb.Position = UDim2.new(pct, 0, 0.5, 0)
        if not skipCallback then
            task.spawn(SafeCall, callback, CurrentVal)
        end
    end

    local isSliding = false
    local function UpdateFromInput(input)
        local deltaX = input.Position.X - Track.AbsolutePosition.X
        local pct = math.clamp(deltaX / Track.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * pct)
        SetValue(val, false)
    end

    DragBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isSliding = true
            UpdateFromInput(input)
        end
    end)

    AddConnection(Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isSliding = false
        end
    end))

    AddConnection(Services.UserInputService.InputChanged:Connect(function(input)
        if isSliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            UpdateFromInput(input)
        end
    end))

    return {
        Instance = SliderCard,
        Set = function(_, val, silent) SetValue(val, silent) end,
        Get = function() return CurrentVal end
    }
end

function TabMethods:CreateDropdown(text, options, callback)
    local SelectedOption = options[1] or "--"
    local DropCard = CreateCardBase(self.Scroll, 32)
    DropCard.ClipsDescendants = true

    local HeaderFrame = Instance.new("Frame")
    HeaderFrame.Size = UDim2.new(1, 0, 0, 32)
    HeaderFrame.BackgroundTransparency = 1
    HeaderFrame.Parent = DropCard

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.55, 0, 1, 0)
    Label.Position = UDim2.fromOffset(12, 0)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.GothamMedium
    Label.Text = text
    Label.TextColor3 = Theme.TextWhite
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = HeaderFrame

    local Trigger = Instance.new("TextButton")
    Trigger.Size = UDim2.new(0, 125, 0, 22)
    Trigger.Position = UDim2.new(1, -135, 0, 5)
    Trigger.BackgroundColor3 = Theme.InputBg
    Trigger.BackgroundTransparency = 0.3
    Trigger.Text = ""
    Trigger.Parent = HeaderFrame

    local TrigCorner = Instance.new("UICorner")
    TrigCorner.CornerRadius = UDim.new(0, 4)
    TrigCorner.Parent = Trigger

    local SelText = Instance.new("TextLabel")
    SelText.Size = UDim2.new(1, -22, 1, 0)
    SelText.Position = UDim2.fromOffset(8, 0)
    SelText.BackgroundTransparency = 1
    SelText.Font = Enum.Font.Gotham
    SelText.Text = SelectedOption
    SelText.TextColor3 = Theme.TextMuted
    SelText.TextSize = 11
    SelText.TextXAlignment = Enum.TextXAlignment.Left
    SelText.TextTruncate = Enum.TextTruncate.AtEnd
    SelText.Parent = Trigger

    local Arrow = Instance.new("ImageLabel")
    Arrow.Size = UDim2.fromOffset(12, 12)
    Arrow.Position = UDim2.new(1, -16, 0.5, -6)
    Arrow.BackgroundTransparency = 1
    Arrow.Image = Assets.Controls.ChevronDown
    Arrow.ImageColor3 = Theme.TextMuted
    Arrow.Parent = Trigger

    local OptionsScroll = Instance.new("ScrollingFrame")
    OptionsScroll.Size = UDim2.new(1, -24, 0, 0)
    OptionsScroll.Position = UDim2.fromOffset(12, 34)
    OptionsScroll.BackgroundTransparency = 1
    OptionsScroll.BorderSizePixel = 0
    OptionsScroll.ScrollBarThickness = 2
    OptionsScroll.ScrollBarImageColor3 = Theme.AccentBlue
    OptionsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    OptionsScroll.Parent = DropCard

    local OptLayout = Instance.new("UIListLayout")
    OptLayout.Padding = UDim.new(0, 2)
    OptLayout.Parent = OptionsScroll

    local currentOptions = options
    local isOpen = false

    local function GetMaxScrollHeight()
        return math.min(#currentOptions * 26, 104)
    end

    local function ToggleDropdown()
        isOpen = not isOpen
        local scrollH = GetMaxScrollHeight()
        OptionsScroll.Size = UDim2.new(1, -24, 0, scrollH)
        local targetHeight = isOpen and (38 + scrollH) or 32
        Tween(DropCard, 0.25, {Size = UDim2.new(1, 0, 0, targetHeight)})
        Tween(Arrow, 0.2, {Rotation = isOpen and 180 or 0})
    end

    Trigger.MouseButton1Click:Connect(ToggleDropdown)

    local function BuildOptions(list)
        currentOptions = list
        for _, child in ipairs(OptionsScroll:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end

        for _, optName in ipairs(list) do
            local OptBtn = Instance.new("TextButton")
            OptBtn.Size = UDim2.new(1, -4, 0, 24)
            OptBtn.BackgroundColor3 = Color3.fromRGB(28, 38, 60)
            OptBtn.BackgroundTransparency = 0.5
            OptBtn.Font = Enum.Font.Gotham
            OptBtn.Text = optName
            OptBtn.TextColor3 = (optName == SelectedOption) and Theme.AccentBlue or Theme.TextMuted
            OptBtn.TextSize = 11
            OptBtn.Parent = OptionsScroll

            local OptCorner = Instance.new("UICorner")
            OptCorner.CornerRadius = UDim.new(0, 4)
            OptCorner.Parent = OptBtn

            OptBtn.MouseEnter:Connect(function() Tween(OptBtn, 0.15, {BackgroundTransparency = 0.2, TextColor3 = Theme.TextWhite}) end)
            OptBtn.MouseLeave:Connect(function()
                local col = (optName == SelectedOption) and Theme.AccentBlue or Theme.TextMuted
                Tween(OptBtn, 0.15, {BackgroundTransparency = 0.5, TextColor3 = col})
            end)
            OptBtn.MouseButton1Click:Connect(function()
                SelectedOption = optName
                SelText.Text = optName
                ToggleDropdown()
                BuildOptions(currentOptions)
                task.spawn(SafeCall, callback, optName)
            end)
        end
    end

    BuildOptions(options)

    return {
        Instance = DropCard,
        Refresh = function(_, newOptions, resetSelection)
            if resetSelection then
                SelectedOption = newOptions[1] or "--"
                SelText.Text = SelectedOption
            end
            BuildOptions(newOptions)
            if isOpen then
                local scrollH = GetMaxScrollHeight()
                OptionsScroll.Size = UDim2.new(1, -24, 0, scrollH)
                Tween(DropCard, 0.2, {Size = UDim2.new(1, 0, 0, 38 + scrollH)})
            end
        end,
        Set = function(_, val)
            SelectedOption = val
            SelText.Text = val
            BuildOptions(currentOptions)
        end,
        Get = function() return SelectedOption end
    }
end

function TabMethods:CreateKeybind(text, defaultKey, callback)
    local CurrentKey = defaultKey
    local Listening = false
    local KeyCard = CreateCardBase(self.Scroll, 32)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 1, 0)
    Label.Position = UDim2.fromOffset(12, 0)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.GothamMedium
    Label.Text = text
    Label.TextColor3 = Theme.TextWhite
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = KeyCard

    local KeyBtn = Instance.new("TextButton")
    KeyBtn.Size = UDim2.new(0, 90, 0, 22)
    KeyBtn.Position = UDim2.new(1, -100, 0, 5)
    KeyBtn.BackgroundColor3 = Theme.InputBg
    KeyBtn.BackgroundTransparency = 0.3
    KeyBtn.Font = Enum.Font.GothamMedium
    KeyBtn.Text = CurrentKey and CurrentKey.Name or "None"
    KeyBtn.TextColor3 = Theme.TextMuted
    KeyBtn.TextSize = 11
    KeyBtn.Parent = KeyCard

    local KeyCorner = Instance.new("UICorner")
    KeyCorner.CornerRadius = UDim.new(0, 4)
    KeyCorner.Parent = KeyBtn

    KeyBtn.MouseButton1Click:Connect(function()
        Listening = true
        KeyBtn.Text = "..."
        KeyBtn.TextColor3 = Theme.AccentBlue
    end)

    AddConnection(Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if Listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                Listening = false
                if input.KeyCode == Enum.KeyCode.Escape then
                    CurrentKey = nil
                    KeyBtn.Text = "None"
                else
                    CurrentKey = input.KeyCode
                    KeyBtn.Text = input.KeyCode.Name
                end
                KeyBtn.TextColor3 = Theme.TextMuted
                if callback then task.spawn(SafeCall, callback, CurrentKey) end
            end
        elseif not gameProcessed and not Services.UserInputService:GetFocusedTextBox() then
            if CurrentKey and input.KeyCode == CurrentKey then
                if callback then task.spawn(SafeCall, callback, CurrentKey) end
            end
        end
    end))

    return {
        Instance = KeyCard,
        Set = function(_, newKey)
            CurrentKey = newKey
            KeyBtn.Text = newKey and newKey.Name or "None"
        end,
        Get = function() return CurrentKey end
    }
end

-- ═══════════════════════════════════════════════════════════════
-- GAME LOGIC & AURA ENGINE
-- ═══════════════════════════════════════════════════════════════
local function diagLog(msg)
    if State.DiagnosticTest then
        print("[DIAG] " .. tostring(msg))
    end
end

local function fireNet(name, ...)
    if Network and Network.FireServer then
        pcall(Network.FireServer, name, ...)
    elseif NetworkFolder then
        local r = NetworkFolder:FindFirstChild(name)
        if r and r:IsA("RemoteEvent") then
            pcall(function(...) r:FireServer(...) end, ...)
        end
    end
end

local function getChar()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
    return char, hum, hrp
end

local function getEquippedGun()
    if ClientGunHandler and ClientGunHandler.ActiveGuns then
        for model, fw in pairs(ClientGunHandler.ActiveGuns) do
            if model and model.Parent then
                return model, fw
            end
        end
    end
    local tag = "Holding_" .. LocalPlayer.Name
    for _, obj in ipairs(Services.CollectionService:GetTagged(tag)) do
        if obj:IsA("Model") and obj:HasTag("Gun") then
            return obj, nil
        end
    end
    return nil, nil
end

local function getEquippedMelee()
    if MeleeHandler and MeleeHandler.ActiveMelees then
        for model, fw in pairs(MeleeHandler.ActiveMelees) do
            if model and model.Parent then
                return model, fw
            end
        end
    end
    local tag = "Holding_" .. LocalPlayer.Name
    for _, obj in ipairs(Services.CollectionService:GetTagged(tag)) do
        if obj:IsA("Model") and obj:HasTag("Melee") then
            return obj, nil
        end
    end
    return nil, nil
end

local function isTargetBoss(model, hum)
    if KnownBossNames[model.Name] then
        return true
    end
    if model:HasTag("Boss") or model:HasTag("MiniBoss") or model:HasTag("BossNPC") then
        return true
    end
    if model:GetAttribute("IsBoss") or model:GetAttribute("Boss") or model:GetAttribute("MiniBoss") then
        return true
    end
    if hum and hum.MaxHealth >= 1500 then
        return true
    end
    local lower = string.lower(model.Name)
    if string.find(lower, "boss", 1, true) or string.find(lower, "krampus", 1, true) or string.find(lower, "rudolph", 1, true) then
        return true
    end
    return false
end

local function isEnemyModel(model)
    if not model or not model:IsA("Model") or not model.Parent then return false end
    if model == LocalPlayer.Character then return false end
    if Services.Players:GetPlayerFromCharacter(model) then return false end

    if model:HasTag("Dead") or model:HasTag("Ally") or model:HasTag("Companion") or model:HasTag("Invulnerable") then
        return false
    end
    if model:HasTag("DialogInteractable") or model:FindFirstChildWhichIsA("ProximityPrompt", true) then
        return false
    end

    if model:HasTag("Enemy") or model:HasTag("NPCInstance") or model:HasTag("Animal") then
        return true
    end
    if KnownEnemyNames[model.Name] or KnownBossNames[model.Name] then
        return true
    end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 and not hum:HasTag("Invulnerable") then
        return true
    end
    return false
end

local function isAuraTargetReady(model, part, hrp)
    if not isEnemyModel(model) or not part or not hrp then return false end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then
        return false
    end

    local isBoss = isTargetBoss(model, hum)

    if isBoss and State.SmartBossCheck then
        if CutsceneState and CutsceneState.IsActive and CutsceneState.IsActive() then
            return false
        end
        if part.Position.Y < -5 or (hrp.Position.Y - part.Position.Y) > 20 then
            return false
        end
        local rootPart = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or part
        if rootPart.Anchored then
            return false
        end
        if model:GetAttribute("Dormant") or model:GetAttribute("Intro") or model:GetAttribute("IntroActive") or model:GetAttribute("Frozen") then
            return false
        end
        return true
    end

    if (hrp.Position.Y - part.Position.Y) > 30 then
        return false
    end

    return true
end

local function getClosestEnemy(maxDist)
    local _, _, hrp = getChar()
    if not hrp then return nil, nil end
    local pos = hrp.Position
    local bestModel, bestPart, bestDist = nil, nil, maxDist or 150
    local checked = {}

    local function checkModel(m)
        if checked[m] then return end
        checked[m] = true
        if not isEnemyModel(m) then return end

        local part = m:FindFirstChild("Head") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
        if not part then return end

        local d = (part.Position - pos).Magnitude
        if d < bestDist and isAuraTargetReady(m, part, hrp) then
            bestDist = d
            bestModel = m
            bestPart = part
        end
    end

    for _, m in ipairs(Services.CollectionService:GetTagged("Enemy")) do checkModel(m) end
    for _, m in ipairs(Services.CollectionService:GetTagged("NPCInstance")) do checkModel(m) end

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and (KnownEnemyNames[obj.Name] or KnownBossNames[obj.Name]) then
            checkModel(obj)
        end
    end

    return bestModel, bestPart
end

local function applyGunMods()
    if GunTable then
        for name, data in pairs(GunTable) do
            if type(data) == "table" then
                if not OriginalGunStats[name] then
                    OriginalGunStats[name] = {
                        FireRate = data.FireRate,
                        ReloadTime = data.ReloadTime,
                        MagSize = data.MagSize,
                        MaxBulletsAmount = data.MaxBulletsAmount,
                        MinRecoilX = data.MinRecoilX,
                        MaxRecoilX = data.MaxRecoilX,
                        MinRecoilY = data.MinRecoilY,
                        MaxRecoilY = data.MaxRecoilY,
                        MinRecoilZ = data.MinRecoilZ,
                        MaxRecoilZ = data.MaxRecoilZ,
                        ChargingTime = data.ChargingTime,
                    }
                end
                local orig = OriginalGunStats[name]
                local isEgg = (name == "Golden Egg Launcher")

                if State.NoRecoil then
                    data.MinRecoilX, data.MaxRecoilX = 0, 0
                    data.MinRecoilY, data.MaxRecoilY = 0, 0
                    data.MinRecoilZ, data.MaxRecoilZ = 0, 0
                else
                    data.MinRecoilX, data.MaxRecoilX = orig.MinRecoilX, orig.MaxRecoilX
                    data.MinRecoilY, data.MaxRecoilY = orig.MinRecoilY, orig.MaxRecoilY
                    data.MinRecoilZ, data.MaxRecoilZ = orig.MinRecoilZ, orig.MaxRecoilZ
                end

                if State.RapidFire or (isEgg and State.EggRapidAmmo) then
                    data.FireRate = 0.04
                    if orig.ChargingTime then data.ChargingTime = 0.01 end
                else
                    data.FireRate = orig.FireRate
                    data.ChargingTime = orig.ChargingTime
                end

                if State.InfiniteAmmo or (isEgg and State.EggRapidAmmo) then
                    data.ReloadTime = 0.01
                    data.MagSize = 999
                    data.MaxBulletsAmount = 9999
                else
                    data.ReloadTime = orig.ReloadTime
                    data.MagSize = orig.MagSize
                    data.MaxBulletsAmount = orig.MaxBulletsAmount
                end
            end
        end
    end

    if ClientGunHandler and ClientGunHandler.ActiveGuns then
        for weapon, fw in pairs(ClientGunHandler.ActiveGuns) do
            if weapon and weapon.Parent then
                if not OriginalActiveGunStats[weapon] then
                    OriginalActiveGunStats[weapon] = {
                        FireRate = fw.FireRate,
                        ChargingTime = fw.ChargingTime,
                        ReloadTime = fw.ReloadTime,
                        MagSize = fw.MagSize,
                        MaxBulletsAmount = fw.MaxBulletsAmount,
                        MinRecoilX = fw.MinRecoilX,
                        MaxRecoilX = fw.MaxRecoilX,
                        MinRecoilY = fw.MinRecoilY,
                        MaxRecoilY = fw.MaxRecoilY,
                        MinRecoilZ = fw.MinRecoilZ,
                        MaxRecoilZ = fw.MaxRecoilZ,
                        AttrMagSize = weapon:GetAttribute("MagSize"),
                        AttrMaxBullets = weapon:GetAttribute("MaxBulletsAmount"),
                    }
                end
                local orig = OriginalActiveGunStats[weapon]
                local isEgg = (weapon.Name == "Golden Egg Launcher")

                if State.NoRecoil then
                    fw.MinRecoilX, fw.MaxRecoilX = 0, 0
                    fw.MinRecoilY, fw.MaxRecoilY = 0, 0
                    fw.MinRecoilZ, fw.MaxRecoilZ = 0, 0
                else
                    fw.MinRecoilX, fw.MaxRecoilX = orig.MinRecoilX, orig.MaxRecoilX
                    fw.MinRecoilY, fw.MaxRecoilY = orig.MinRecoilY, orig.MaxRecoilY
                    fw.MinRecoilZ, fw.MaxRecoilZ = orig.MinRecoilZ, orig.MaxRecoilZ
                end

                if State.RapidFire or (isEgg and State.EggRapidAmmo) then
                    fw.FireRate = 0.04
                    if orig.ChargingTime then fw.ChargingTime = 0.01 end
                else
                    fw.FireRate = orig.FireRate
                    fw.ChargingTime = orig.ChargingTime
                end

                if State.InfiniteAmmo or (isEgg and State.EggRapidAmmo) then
                    fw.ReloadTime = 0.01
                    fw.MagSize = 999
                    fw.CurrentMagSize = 999
                    fw.MaxBulletsAmount = 9999
                    fw.ReloadStarted = nil
                    weapon:SetAttribute("MagSize", 999)
                    weapon:SetAttribute("CurrentMagSize", 999)
                    weapon:SetAttribute("MaxBulletsAmount", 9999)
                else
                    fw.ReloadTime = orig.ReloadTime
                    fw.MagSize = orig.MagSize
                    fw.MaxBulletsAmount = orig.MaxBulletsAmount
                    if fw.CurrentMagSize and orig.MagSize and fw.CurrentMagSize > orig.MagSize then
                        fw.CurrentMagSize = orig.MagSize
                    end
                    weapon:SetAttribute("MagSize", orig.AttrMagSize or orig.MagSize)
                    weapon:SetAttribute("MaxBulletsAmount", orig.AttrMaxBullets or orig.MaxBulletsAmount)
                    local curAttr = weapon:GetAttribute("CurrentMagSize")
                    if type(curAttr) == "number" and orig.MagSize and curAttr > orig.MagSize then
                        weapon:SetAttribute("CurrentMagSize", orig.MagSize)
                    end
                end
            end
        end
    end
end

local function applyMeleeMods()
    if not MeleeTable then return end
    for name, data in pairs(MeleeTable) do
        if type(data) == "table" and type(data.AttackTypes) == "table" then
            if not OriginalMeleeStats[name] then
                OriginalMeleeStats[name] = {}
            end
            for atkName, atk in pairs(data.AttackTypes) do
                if type(atk) == "table" then
                    if not OriginalMeleeStats[name][atkName] then
                        OriginalMeleeStats[name][atkName] = {
                            SwingTime = atk.SwingTime,
                            SwingCooldown = atk.SwingCooldown,
                            Stamina = atk.Stamina,
                        }
                    end
                    local orig = OriginalMeleeStats[name][atkName]
                    if State.FastMelee then
                        atk.SwingTime = 0.03
                        atk.SwingCooldown = 0
                        atk.Stamina = 0
                    else
                        atk.SwingTime = orig.SwingTime
                        atk.SwingCooldown = orig.SwingCooldown
                        atk.Stamina = orig.Stamina
                    end
                end
            end
        end
    end
end

local function shootGoldenEggAtGround()
    local _, _, hrp = getChar()
    if not hrp then return false end

    local eggGun = nil
    local activeGun, fw = getEquippedGun()
    if activeGun and activeGun.Name == "Golden Egg Launcher" then
        eggGun = activeGun
    else
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name == "Golden Egg Launcher" then
                eggGun = obj
                break
            end
        end
    end
    if not eggGun then return false end

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = { LocalPlayer.Character, eggGun }

    local origin = hrp.Position + Vector3.new(0, 1, 0)
    local result = workspace:Raycast(origin, Vector3.new(0, -30, 0), rayParams)
    local hitPart = result and result.Instance or workspace.Terrain
    local hitPos = result and result.Position or (hrp.Position - Vector3.new(0, 3, 0))

    local handle = eggGun:FindFirstChild("Handle")
    local shootPoint = handle and handle:FindFirstChild("ShootPoint")
    local shootPos = shootPoint and shootPoint.WorldPosition or origin
    local dir = hitPos - shootPos
    local dirUnit = dir.Magnitude > 0.01 and dir.Unit or Vector3.new(0, -1, 0)

    if fw and fw.Shoot and eggGun == activeGun then
        pcall(function()
            fw.CurrentMagSize = math.max(fw.CurrentMagSize or 1, 1)
            fw:Shoot(nil, true, nil, 1, { Pellet = 1 })
        end)
    end

    fireNet("GunFramework_CreateTracer", shootPos, dirUnit, workspace:GetServerTimeNow(), eggGun, false, { Pellet = 1 })
    fireNet("GunFramework_HitObject", eggGun, hitPart, hitPos)
    fireNet("REQUEST_BREAK_MULTIPLE", hitPos, 2, eggGun.Name)
    return true
end

local function findNearestCar()
    local _, hum, hrp = getChar()
    if hum and hum.SeatPart and CarUtil then
        local car = CarUtil.ResolveCar(hum.SeatPart)
        if car then return car end
    end
    if not hrp or not CarUtil then return nil end
    local best, bestDist = nil, math.huge
    for _, carModel in ipairs(Services.CollectionService:GetTagged("Cars")) do
        if carModel:IsDescendantOf(workspace) then
            local chassis = CarUtil.GetChassis(carModel) or carModel
            local d = (chassis:GetPivot().Position - hrp.Position).Magnitude
            if d < bestDist then
                bestDist = d
                best = chassis
            end
        end
    end
    return best
end

local function applyCarTuneMods(enable)
    if not CarUtil then return end
    for _, carModel in ipairs(Services.CollectionService:GetTagged("Cars")) do
        if carModel:IsDescendantOf(workspace) then
            local tune = CarUtil.GetTune(carModel)
            if type(tune) == "table" then
                if not OriginalCarTunes[tune] then
                    OriginalCarTunes[tune] = {
                        Horsepower = tune.Horsepower,
                        PeakRPM = tune.PeakRPM,
                        Redline = tune.Redline,
                        FinalDrive = tune.FinalDrive,
                    }
                end
                local orig = OriginalCarTunes[tune]
                if enable then
                    if type(orig.Horsepower) == "number" then tune.Horsepower = orig.Horsepower * 2.5 end
                    if type(orig.PeakRPM) == "number" then tune.PeakRPM = orig.PeakRPM * 1.4 end
                    if type(orig.Redline) == "number" then tune.Redline = orig.Redline * 1.4 end
                    if type(orig.FinalDrive) == "number" then tune.FinalDrive = orig.FinalDrive * 0.75 end
                else
                    tune.Horsepower = orig.Horsepower
                    tune.PeakRPM = orig.PeakRPM
                    tune.Redline = orig.Redline
                    tune.FinalDrive = orig.FinalDrive
                end
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════════
-- SMART MULTI-ITEM BRING & GIFT OPENER
-- ═══════════════════════════════════════════════════════════════
local isBringingNow = false

local function isRealGunModel(obj)
    if not (obj and obj:IsA("Model")) then return false end
    if ExcludedPropNames[obj.Name] then return false end
    if GunTable and GunTable[obj.Name] ~= nil then
        return true
    end
    return obj:HasTag("Gun")
end

local function isGiftModel(obj)
    if not (obj and obj:IsA("Model")) then return false end
    if ExcludedPropNames[obj.Name] then return false end
    local lower = string.lower(obj.Name)
    if string.find(lower, "gift", 1, true)
        or string.find(lower, "present", 1, true)
        or obj.Name == "RedEnvelope"
        or obj.Name == "XenoShard"
        or obj.Name == "EasterEgg"
        or obj:FindFirstChild("RedEnvelope")
        or obj:FindFirstChild("XenoShard")
        or obj:FindFirstChild("EasterEgg") then
        return true
    end
    return false
end

local function isFoodModel(obj)
    if not (obj and obj:IsA("Model")) then return false end
    if ExcludedPropNames[obj.Name] then return false end
    if obj:FindFirstChild("hunger") ~= nil or obj:HasTag("GenericEdible") then
        return true
    end
    return false
end

local function hasExternalWeld(target, part)
    for _, j in ipairs(part:GetJoints()) do
        if j:IsA("Weld") or j:IsA("WeldConstraint") or j:IsA("ManualWeld") then
            local other = (j.Part0 == part) and j.Part1 or j.Part0
            if other and not other:IsDescendantOf(target) then
                return true
            end
        end
    end
    return false
end

local function isPartInCarOrLocked(target)
    if not target or not target.Parent then return true end
    if ExcludedPropNames[target.Name] then return true end
    if target:GetAttribute("SHOP_ITEM") then return true end

    for _, p in ipairs(Services.Players:GetPlayers()) do
        if p.Character and target:IsDescendantOf(p.Character) then
            return true
        end
    end

    local anc = target
    while anc and anc ~= workspace do
        if anc:HasTag("Cars") or anc:GetAttribute("Locked") == true or ExcludedPropNames[anc.Name] then
            if anc ~= target then
                return true
            end
        end
        anc = anc.Parent
    end

    local part = target:IsA("BasePart") and target or (target:FindFirstChild("Handle") or target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true))
    if not part or part.Anchored then return true end
    if part:FindFirstChild("dragweld") or part:FindFirstChild("placeweld") or part:GetAttribute("drag") == true then
        return true
    end
    if hasExternalWeld(target, part) then
        return true
    end
    return false
end

local function bringObjectAtOffset(target, offsetCF, keepDragged)
    local _, _, hrp = getChar()
    if not hrp or not target or not target.Parent then return false end
    local part = target:IsA("BasePart") and target or (target:FindFirstChild("Handle") or target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true))
    if not part or part.Anchored then return false end

    local dropPos = hrp.CFrame * (offsetCF or CFrame.new(0, 1.5, -5))
    if DragRemote then
        pcall(function() DragRemote:InvokeServer(part, true) end)
    end
    if not part.Parent then return false end
    pcall(function()
        local model = part:FindFirstAncestorWhichIsA("Model")
        if model and model ~= workspace then
            model:PivotTo(dropPos)
        else
            part.CFrame = dropPos
        end
        part.AssemblyLinearVelocity = Vector3.zero
        part.AssemblyAngularVelocity = Vector3.zero
    end)
    task.wait(0.06)
    if not keepDragged then
        if DragRemote and part.Parent then
            pcall(function() DragRemote:InvokeServer(part, false, 0, Vector3.new(0, 0, -1)) end)
        end
        task.wait(0.04)
    end
    return true
end

local function bringObject(target)
    return bringObjectAtOffset(target, CFrame.new(0, 1.5, -5), false)
end

local function openGiftModel(obj)
    if not obj or not obj.Parent then return end
    local part = obj:FindFirstChild("Handle") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)

    if obj.Name == "RedEnvelope" or obj:FindFirstChild("RedEnvelope") then
        fireNet("UseRedEnvelope", obj)
    end
    if obj.Name == "XenoShard" or obj:FindFirstChild("XenoShard") then
        fireNet("UseXenoShard", obj)
    end
    if obj.Name == "EasterEgg" or obj:FindFirstChild("EasterEgg") then
        fireNet("UseEasterEgg", obj)
    end
    if string.find(string.lower(obj.Name), "elf", 1, true) then
        fireNet("CollectElfGift", obj)
    end
    if obj:HasTag("ToolItem") then
        fireNet("TOOLITEM_ACTIVATE", obj)
    end

    for _, desc in ipairs(obj:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and fireproximityprompt then
            pcall(fireproximityprompt, desc)
        elseif desc:IsA("ClickDetector") and fireclickdetector then
            pcall(fireclickdetector, desc)
        elseif desc:IsA("RemoteEvent") then
            pcall(function() desc:FireServer() end)
        end
    end

    if DragRemote and part and part.Parent then
        pcall(function() DragRemote:InvokeServer(part, false, 0, Vector3.new(0, 0, -1)) end)
    end
end

local function bringMultipleByFilter(predicate, maxCount, title, onBroughtEach, keepDraggedBeforeCb)
    if isBringingNow then
        MetanHub:Notify("LOOT", "Already bringing items...", 1.5)
        return
    end
    local _, _, hrp = getChar()
    if not hrp then return end

    local list = {}
    local seen = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and not seen[obj] and predicate(obj) and not isPartInCarOrLocked(obj) then
            seen[obj] = true
            local d = (obj:GetPivot().Position - hrp.Position).Magnitude
            if d <= 450 then
                table.insert(list, { Obj = obj, Dist = d })
            end
        end
    end

    table.sort(list, function(a, b) return a.Dist < b.Dist end)
    local limit = math.min(#list, maxCount or State.BringCount or 5)
    if limit == 0 then
        MetanHub:Notify("LOOT", "No " .. title .. " found nearby.", 2.0)
        return
    end

    isBringingNow = true
    task.spawn(function()
        local count = 0
        pcall(function()
            for i = 1, limit do
                if not IsAlive then break end
                local itemObj = list[i].Obj
                local col = (i - 1) % 5 - 2
                local row = math.floor((i - 1) / 5)
                local offset = CFrame.new(col * 2.2, 1.5, -5 - row * 2.2)
                if bringObjectAtOffset(itemObj, offset, keepDraggedBeforeCb) then
                    count += 1
                    if onBroughtEach then
                        pcall(onBroughtEach, itemObj)
                        task.wait(0.05)
                    end
                end
            end
        end)
        isBringingNow = false
        MetanHub:Notify("LOOT", string.format("Brought %d %s.", count, title), 2.5)
    end)
end

-- ═══════════════════════════════════════════════════════════════
-- CONTINUOUS GOLDEN EGG LAUNCHER AUTO FARM (TERRAIN SYNC + CHUNK WAIT)
-- ═══════════════════════════════════════════════════════════════
local EggFarmToggle = nil
local EggFarmStatusPara = nil

local function setEggFarmStatus(txt)
    if EggFarmStatusPara then
        EggFarmStatusPara:Set("Egg Farm Status", txt)
    end
end

local function findGoldenEggInWorkspace()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name == "Golden Egg Launcher" then
            local p = obj.PrimaryPart or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
            if p then
                return obj, p
            end
        end
    end
    return nil, nil
end

local function fetchWorldSampler()
    local ts = Services.ReplicatedStorage:FindFirstChild("TerrainSync")
    local tsd = ts and ts:FindFirstChild("TerrainSyncData")
    if not (tsd and WorldSampler and RoadPath) then return nil end

    local ok, packet = pcall(function() return tsd:InvokeServer() end)
    if not (ok and type(packet) == "table" and packet.version == 1 and type(packet.config) == "table") then
        return nil
    end
    if TerrainConstants and TerrainConstants.Rebind then
        pcall(TerrainConstants.Rebind, packet.config)
    end
    pcall(RoadPath.Configure, packet.config)
    local sOk, sampler = pcall(WorldSampler.newFromSnapshot, packet)
    return sOk and sampler or nil
end

local function waitForChunkReady(targetPos, rayParams)
    local lastSpawnTime = os.clock()
    local spawnConn = workspace.DescendantAdded:Connect(function()
        lastSpawnTime = os.clock()
    end)

    local startWait = os.clock()
    while IsAlive and State.EggAutoFarm do
        local elapsed = os.clock() - startWait
        if elapsed >= 3.5 then break end

        local meshFolder = workspace:FindFirstChild("TerrainMeshChunks")
        local meshReady = true
        if meshFolder then
            local missing = meshFolder:GetAttribute("Missing") or 0
            local inflight = meshFolder:GetAttribute("Inflight") or 0
            meshReady = (missing == 0 and inflight == 0)
        else
            -- Voxel terrain mode: ensure ground exists beneath us
            local hit = workspace:Raycast(Vector3.new(targetPos.X, targetPos.Y + 120, targetPos.Z), Vector3.new(0, -350, 0), rayParams)
            meshReady = (hit ~= nil)
        end

        local idleTime = os.clock() - lastSpawnTime
        if meshReady and elapsed >= 0.45 and idleTime >= 0.30 then
            break
        end

        -- Early exit immediately if Golden Egg Launcher appears during wait
        if findGoldenEggInWorkspace() then
            break
        end

        task.wait(0.1)
    end

    spawnConn:Disconnect()
end

local function RunGoldenEggAutoFarm()
    local char, hum, hrp = getChar()
    if not (char and hum and hrp) then
        State.EggAutoFarm = false
        if EggFarmToggle then EggFarmToggle:Set(false, true) end
        setEggFarmStatus("Done: Not Found (No character)")
        MetanHub:Notify("EGG FARM", "Done: Not Found (No character)", 3.0)
        return
    end

    setEggFarmStatus("Checking loaded area...")

    -- 1. Check currently loaded workspace first
    local foundObj, foundPart = findGoldenEggInWorkspace()
    if foundObj and foundPart then
        if not isPartInCarOrLocked(foundObj) then
            bringObject(foundObj)
        else
            hrp.CFrame = foundPart.CFrame + Vector3.new(0, 4, 0)
        end
        State.EggAutoFarm = false
        if EggFarmToggle then EggFarmToggle:Set(false, true) end
        setEggFarmStatus("Done: FOUND! Golden Egg Launcher")
        MetanHub:Notify("EGG FARM", "Done: FOUND! Golden Egg Launcher", 5.0)
        print("[EGG FARM] Done: FOUND at", foundPart.Position)
        return
    end

    -- 2. Get exact Road Sampler from server (TerrainSyncData)
    setEggFarmStatus("Syncing road path...")
    local sampler = fetchWorldSampler()
    local startCF = hrp.CFrame
    local wasAnchored = hrp.Anchored
    local currentMeter = sampler and sampler:NearestRoadMeter(startCF.Position.X, startCF.Position.Z) or (-startCF.Position.Z)

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = { char }

    local caughtObj = nil
    local eggCatchConn = workspace.DescendantAdded:Connect(function(d)
        if d:IsA("Model") and d.Name == "Golden Egg Launcher" then
            caughtObj = d
        end
    end)

    MetanHub:Notify("EGG FARM", "Continuous road search started...", 2.5)

    -- 3. Continuous infinite loop until FOUND or user turns OFF
    while IsAlive and State.EggAutoFarm do
        currentMeter += 350

        local targetX, targetY, targetZ
        if sampler then
            local roadCF = sampler:RoadCFrameAt(currentMeter)
            targetX = roadCF.Position.X
            targetZ = roadCF.Position.Z
            targetY = sampler:GetGroundHeight(targetX, targetZ) + 18
        else
            targetX = startCF.Position.X
            targetZ = -currentMeter
            targetY = startCF.Position.Y + 25
        end

        local targetVec = Vector3.new(targetX, targetY, targetZ)
        setEggFarmStatus(string.format("Streaming chunk at %dm...", math.floor(currentMeter)))

        pcall(function() LocalPlayer:RequestStreamAroundAsync(targetVec) end)

        if hrp and hrp.Parent then
            hrp.Anchored = true
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = CFrame.new(targetVec)
        end

        waitForChunkReady(targetVec, rayParams)

        local obj, part = findGoldenEggInWorkspace()
        if not obj and caughtObj and caughtObj.Parent then
            obj = caughtObj
            part = obj.PrimaryPart or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
        end

        if obj and part then
            eggCatchConn:Disconnect()
            if hrp and hrp.Parent then
                hrp.Anchored = false
                hrp.CFrame = part.CFrame + Vector3.new(0, 4, 0)
            end
            task.wait(0.2)
            pcall(bringObject, obj)
            State.EggAutoFarm = false
            if EggFarmToggle then EggFarmToggle:Set(false, true) end
            setEggFarmStatus(string.format("Done: FOUND at %dm!", math.floor(currentMeter)))
            MetanHub:Notify("EGG FARM", "Done: FOUND! Golden Egg Launcher", 5.0)
            print("[EGG FARM] Done: FOUND at", currentMeter, "m", part.Position)
            return
        end
    end

    -- 4. User manually turned OFF before finding it
    eggCatchConn:Disconnect()

    if hrp and hrp.Parent then
        if State.EggFarmReturn then
            hrp.CFrame = startCF
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.Anchored = wasAnchored
    end

    State.EggAutoFarm = false
    if EggFarmToggle then EggFarmToggle:Set(false, true) end
    setEggFarmStatus(string.format("Done: Not Found (Stopped at %dm)", math.floor(currentMeter)))
    MetanHub:Notify("EGG FARM", "Done: Not Found", 3.5)
    print("[EGG FARM] Done: Not Found (Stopped at", math.floor(currentMeter), "m)")
end

-- ═══════════════════════════════════════════════════════════════
-- IMPROVED ESP SYSTEM (FAIR QUOTA POOL + SELECTIONBOX FALLBACK)
-- ═══════════════════════════════════════════════════════════════
local EspFolder = Instance.new("Folder")
EspFolder.Name = "MetanEspFolder"
EspFolder.Parent = ScreenGui

local EspCategories = {
    Enemy = {},
    Rare = {},
    Gun = {},
    Car = {},
    Cap = {},
}

local EspConfig = {
    Enemy = { Color = Color3.fromRGB(255, 75, 75), Offset = Vector3.new(0, 3.2, 0), MaxDist = 700 },
    Gun   = { Color = Color3.fromRGB(80, 180, 255), Offset = Vector3.new(0, 1.4, 0), MaxDist = 700 },
    Rare  = { Color = Color3.fromRGB(255, 215, 40), Offset = Vector3.new(0, 2.2, 0), MaxDist = 800 },
    Car   = { Color = Color3.fromRGB(100, 255, 140), Offset = Vector3.new(0, 7.5, 0), MaxDist = 1500 },
    Cap   = { Color = Color3.fromRGB(255, 170, 60), Offset = Vector3.new(0, 1.0, 0), MaxDist = 300 },
}

local MAX_HIGHLIGHTS = 28
local HighlightPool = {}
for i = 1, MAX_HIGHLIGHTS do
    local hl = Instance.new("Highlight")
    hl.Name = "_EspPoolHL_" .. i
    hl.FillTransparency = 1
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = false
    hl.Adornee = nil
    hl.Parent = EspFolder
    HighlightPool[i] = hl
end

local function isEspKeyEnabled(espKey)
    if espKey == "Enemy" then return State.EspEnemies end
    if espKey == "Rare" then return State.EspRare end
    if espKey == "Gun" then return State.EspGuns end
    if espKey == "Car" then return State.EspCars end
    if espKey == "Cap" then return State.EspCaps end
    return false
end

local function getEspAdornee(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function ensureEspEntry(obj, espKey, labelText)
    if not obj or not obj.Parent then return end
    local bucket = EspCategories[espKey]
    if bucket[obj] then return end

    local part = getEspAdornee(obj)
    if not part then return end

    local cfg = EspConfig[espKey]
    local bb = Instance.new("BillboardGui")
    bb.Name = "_EspBB_" .. espKey
    bb.Adornee = part
    bb.Size = UDim2.new(0, 150, 0, 28)
    bb.StudsOffset = cfg.Offset
    bb.AlwaysOnTop = true
    bb.Parent = EspFolder

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = cfg.Color
    lbl.TextStrokeTransparency = 0.25
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.Text = labelText
    lbl.Parent = bb

    local sb = Instance.new("SelectionBox")
    sb.Name = "_EspSB_" .. espKey
    sb.Adornee = obj
    sb.Color3 = cfg.Color
    sb.LineThickness = 0.03
    sb.Transparency = 0.2
    sb.SurfaceTransparency = 1
    sb.Visible = false
    sb.Parent = EspFolder

    bucket[obj] = {
        Billboard = bb,
        Label = lbl,
        SelectionBox = sb,
        Name = labelText,
        Part = part,
        HLTarget = obj,
    }
end

local function clearEsp(category)
    local function clearOne(espKey)
        local bucket = EspCategories[espKey]
        if not bucket then return end
        for obj, data in pairs(bucket) do
            if data.Billboard then data.Billboard:Destroy() end
            if data.SelectionBox then data.SelectionBox:Destroy() end
            bucket[obj] = nil
        end
    end
    if category then
        clearOne(category)
    else
        for espKey in pairs(EspCategories) do
            clearOne(espKey)
        end
    end
    for _, hl in ipairs(HighlightPool) do
        if hl.Enabled then
            local keep = false
            for k, b in pairs(EspCategories) do
                if isEspKeyEnabled(k) then
                    for _, d in pairs(b) do
                        if d.HLTarget == hl.Adornee then
                            keep = true
                            break
                        end
                    end
                end
                if keep then break end
            end
            if not keep then
                hl.Enabled = false
                hl.Adornee = nil
            end
        end
    end
end

local espDirty = false

local function refreshEsp()
    if not IsAlive then return end
    local char, _, hrp = getChar()
    local myPos = hrp and hrp.Position or CurrentCamera.CFrame.Position

    if State.EspEnemies then
        for _, m in ipairs(Services.CollectionService:GetTagged("Enemy")) do
            if isEnemyModel(m) then ensureEspEntry(m, "Enemy", m.Name) end
        end
        for _, m in ipairs(Services.CollectionService:GetTagged("NPCInstance")) do
            if isEnemyModel(m) then ensureEspEntry(m, "Enemy", m.Name) end
        end
        for _, m in ipairs(Services.CollectionService:GetTagged("Animal")) do
            if isEnemyModel(m) then ensureEspEntry(m, "Enemy", m.Name) end
        end
    end

    if State.EspGuns then
        for _, g in ipairs(Services.CollectionService:GetTagged("Gun")) do
            if g:IsA("Model") and not ExcludedPropNames[g.Name] and g:IsDescendantOf(workspace) and (not char or not g:IsDescendantOf(char)) then
                ensureEspEntry(g, "Gun", g.Name)
            end
        end
    end

    if State.EspCars then
        for _, c in ipairs(Services.CollectionService:GetTagged("Cars")) do
            if c:IsDescendantOf(workspace) then
                ensureEspEntry(c, "Car", c.Name)
            end
        end
    end

    if State.EspRare or State.EspCaps or State.EspEnemies or State.EspGuns then
        for _, desc in ipairs(workspace:GetDescendants()) do
            if State.EspRare and desc:IsA("Model") and RareSet[desc.Name] and not ExcludedPropNames[desc.Name] and (not char or not desc:IsDescendantOf(char)) then
                ensureEspEntry(desc, "Rare", desc.Name)
            elseif State.EspGuns and desc:IsA("Model") and GunTable and GunTable[desc.Name] ~= nil and (not char or not desc:IsDescendantOf(char)) then
                ensureEspEntry(desc, "Gun", desc.Name)
            elseif State.EspCaps and (desc.Name == "BottleCap" or desc.Name == "BottleCapPile") and not desc:GetAttribute("Collected") then
                ensureEspEntry(desc, "Cap", "Caps")
            elseif State.EspEnemies and desc:IsA("Model") and (KnownEnemyNames[desc.Name] or KnownBossNames[desc.Name]) and isEnemyModel(desc) then
                ensureEspEntry(desc, "Enemy", desc.Name)
            end
        end
    end

    local perCategory = {}
    local activeKeys = {}
    for _, espKey in ipairs({ "Enemy", "Gun", "Rare", "Car", "Cap" }) do
        if isEspKeyEnabled(espKey) then
            table.insert(activeKeys, espKey)
            perCategory[espKey] = {}
        end
    end

    for espKey, bucket in pairs(EspCategories) do
        local enabled = isEspKeyEnabled(espKey)
        local cfg = EspConfig[espKey]
        for obj, data in pairs(bucket) do
            local valid = enabled and obj and obj.Parent and obj:IsDescendantOf(workspace)
            if valid and espKey == "Enemy" then
                valid = isEnemyModel(obj)
            elseif valid and espKey == "Cap" then
                valid = not obj:GetAttribute("Collected")
            elseif valid and (espKey == "Gun" or espKey == "Rare") then
                valid = not (char and obj:IsDescendantOf(char))
            end

            if valid then
                if not (data.Part and data.Part.Parent) then
                    data.Part = getEspAdornee(obj)
                    if data.Billboard and data.Part then
                        data.Billboard.Adornee = data.Part
                    end
                end
                valid = data.Part ~= nil
            end

            if not valid then
                if data.Billboard then data.Billboard:Destroy() end
                if data.SelectionBox then data.SelectionBox:Destroy() end
                bucket[obj] = nil
            else
                local d = (data.Part.Position - myPos).Magnitude
                local inRange = d <= cfg.MaxDist
                data.Billboard.Enabled = inRange
                if data.SelectionBox then data.SelectionBox.Visible = false end
                if inRange then
                    data.Label.Text = string.format("%s [%dm]", data.Name, math.floor(d))
                    if perCategory[espKey] then
                        local subPenalty = (espKey == "Rare" and CommonFoodSet[data.Name]) and 5000 or 0
                        if data.Name == "Golden Egg Launcher" then subPenalty = -10000 end
                        table.insert(perCategory[espKey], {
                            Data = data,
                            Color = cfg.Color,
                            SortKey = subPenalty + d,
                        })
                    end
                end
            end
        end
    end

    for _, list in pairs(perCategory) do
        table.sort(list, function(a, b) return a.SortKey < b.SortKey end)
    end

    local chosenHL = {}
    local seenHL = {}
    local idx = {}
    for _, k in ipairs(activeKeys) do idx[k] = 1 end

    while #chosenHL < MAX_HIGHLIGHTS and #activeKeys > 0 do
        local addedAny = false
        for _, k in ipairs(activeKeys) do
            if #chosenHL >= MAX_HIGHLIGHTS then break end
            local list = perCategory[k]
            while idx[k] <= #list do
                local item = list[idx[k]]
                idx[k] += 1
                local target = item.Data.HLTarget
                if target and target.Parent and not seenHL[target] then
                    seenHL[target] = true
                    table.insert(chosenHL, item)
                    addedAny = true
                    break
                end
            end
        end
        if not addedAny then break end
    end

    for i = 1, MAX_HIGHLIGHTS do
        local hl = HighlightPool[i]
        local item = chosenHL[i]
        if item then
            hl.Adornee = item.Data.HLTarget
            hl.FillTransparency = 1
            hl.OutlineTransparency = 0
            hl.OutlineColor = item.Color
            hl.Enabled = true
        else
            hl.Enabled = false
            hl.Adornee = nil
        end
    end

    for _, list in pairs(perCategory) do
        for _, item in ipairs(list) do
            if not seenHL[item.Data.HLTarget] and item.Data.SelectionBox then
                item.Data.SelectionBox.Visible = true
            end
        end
    end
end

local function hookEspTag(tagName, stateKey)
    AddConnection(Services.CollectionService:GetInstanceAddedSignal(tagName):Connect(function()
        if IsAlive and State[stateKey] then
            espDirty = true
        end
    end))
end
hookEspTag("Enemy", "EspEnemies")
hookEspTag("NPCInstance", "EspEnemies")
hookEspTag("Animal", "EspEnemies")
hookEspTag("Gun", "EspGuns")
hookEspTag("Cars", "EspCars")

AddConnection(workspace.DescendantAdded:Connect(function(desc)
    if not IsAlive then return end
    if State.EspEnemies and desc:IsA("Model") and (desc:HasTag("Enemy") or desc:HasTag("NPCInstance") or desc:HasTag("Animal") or KnownEnemyNames[desc.Name] or KnownBossNames[desc.Name]) then
        espDirty = true
    elseif State.EspRare and desc:IsA("Model") and RareSet[desc.Name] then
        espDirty = true
    elseif State.EspGuns and desc:IsA("Model") and (desc:HasTag("Gun") or (GunTable and GunTable[desc.Name] ~= nil)) then
        espDirty = true
    elseif State.EspCars and desc:IsA("Model") and desc:HasTag("Cars") then
        espDirty = true
    elseif State.EspCaps and (desc.Name == "BottleCap" or desc.Name == "BottleCapPile") then
        espDirty = true
    elseif (State.EspEnemies or State.EspRare or State.EspGuns or State.EspCars) and desc:IsA("BasePart") then
        espDirty = true
    end
end))

-- Anti-Blizzard & Frost FX Helper (Client protection)
local function applyAntiCold()
    if not State.AntiCold then return end

    if LocalPlayer:GetAttribute("FreezeMeterActive") ~= false then
        LocalPlayer:SetAttribute("FreezeMeterActive", false)
    end
    if LocalPlayer:GetAttribute("FreezeMeterWarming") ~= true then
        LocalPlayer:SetAttribute("FreezeMeterWarming", true)
    end
    if LocalPlayer:GetAttribute("FreezeMeterSheltered") ~= true then
        LocalPlayer:SetAttribute("FreezeMeterSheltered", true)
    end
    if workspace:GetAttribute("ChillingNightActive") == true then
        workspace:SetAttribute("ChillingNightActive", false)
    end

    local vig = PlayerGui:FindFirstChild("FreezeMeterVignette")
    if vig and vig:IsA("ScreenGui") and vig.Enabled then
        vig.Enabled = false
    end
    local haze = PlayerGui:FindFirstChild("FreezeMeterHaze")
    if haze and haze:IsA("ScreenGui") and haze.Enabled then
        haze.Enabled = false
    end
end

-- Movement, Fly & Atmosphere
local flyBV, flyBG

local function stopFly()
    if flyBV then flyBV:Destroy(); flyBV = nil end
    if flyBG then flyBG:Destroy(); flyBG = nil end
    local _, hum = getChar()
    if hum then hum.PlatformStand = false end
end

local function stepFly()
    local _, hum, hrp = getChar()
    if not (hum and hrp) then return end
    if not flyBV or flyBV.Parent ~= hrp then
        stopFly()
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = hrp

        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        flyBG.P = 9e4
        flyBG.Parent = hrp
    end
    hum.PlatformStand = true
    local move = hum.MoveDirection
    local vel = Vector3.zero
    if move.Magnitude > 0.05 then
        local camCF = CurrentCamera.CFrame
        local forward = camCF.LookVector
        local right = camCF.RightVector
        local fDot = move:Dot(Vector3.new(forward.X, 0, forward.Z).Unit)
        local rDot = move:Dot(Vector3.new(right.X, 0, right.Z).Unit)
        vel = forward * fDot + right * rDot
        if vel.Magnitude > 0.01 then
            vel = vel.Unit * State.FlySpeed
        end
    end
    if Services.UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        vel = vel + Vector3.new(0, State.FlySpeed, 0)
    elseif Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        vel = vel - Vector3.new(0, State.FlySpeed, 0)
    end
    flyBV.Velocity = vel
    flyBG.CFrame = CurrentCamera.CFrame
end

local function restoreNoclip()
    for part, wasCollide in pairs(OriginalCollide) do
        if part and part.Parent then
            part.CanCollide = wasCollide
        end
        OriginalCollide[part] = nil
    end
end

local function captureLighting()
    if not OriginalLighting then
        local atmos = Services.Lighting:FindFirstChildOfClass("Atmosphere")
        OriginalLighting = {
            Brightness = Services.Lighting.Brightness,
            ClockTime = Services.Lighting.ClockTime,
            GlobalShadows = Services.Lighting.GlobalShadows,
            Ambient = Services.Lighting.Ambient,
            OutdoorAmbient = Services.Lighting.OutdoorAmbient,
            FogEnd = Services.Lighting.FogEnd,
            FogStart = Services.Lighting.FogStart,
            AtmosDensity = atmos and atmos.Density or nil,
            AtmosHaze = atmos and atmos.Haze or nil,
        }
    end
end

local function applyAtmosphere()
    captureLighting()
    if State.Fullbright then
        Services.Lighting.Brightness = 2
        Services.Lighting.ClockTime = 14
        Services.Lighting.GlobalShadows = false
        Services.Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Services.Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
    else
        Services.Lighting.Brightness = OriginalLighting.Brightness
        Services.Lighting.ClockTime = OriginalLighting.ClockTime
        Services.Lighting.GlobalShadows = OriginalLighting.GlobalShadows
        Services.Lighting.Ambient = OriginalLighting.Ambient
        Services.Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
    end

    local atmos = Services.Lighting:FindFirstChildOfClass("Atmosphere")
    if State.NoFog then
        Services.Lighting.FogEnd = 100000
        Services.Lighting.FogStart = 100000
        if atmos then
            atmos.Density = 0
            atmos.Haze = 0
        end
    else
        Services.Lighting.FogEnd = OriginalLighting.FogEnd
        Services.Lighting.FogStart = OriginalLighting.FogStart
        if atmos and OriginalLighting.AtmosDensity then
            atmos.Density = OriginalLighting.AtmosDensity
            atmos.Haze = OriginalLighting.AtmosHaze or atmos.Haze
        end
    end
end

local function stepCarBoost(dt)
    if not State.CarBoost then return end
    local _, hum = getChar()
    if not (hum and hum.SeatPart) then return end
    local seat = hum.SeatPart
    if not (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then return end

    local car = (CarUtil and CarUtil.ResolveCar(seat)) or seat:FindFirstAncestorWhichIsA("Model")
    local root = seat.AssemblyRootPart or seat
    if not root then return end

    local throttle = 0
    if seat:IsA("VehicleSeat") then
        throttle = seat.ThrottleFloat
    end
    if CarUtil and car then
        local vf = CarUtil.GetValuesFolder(car)
        if vf then
            local t = vf:FindFirstChild("Throttle")
            if t and t:IsA("NumberValue") then
                if t.Value > 0.05 then
                    throttle = t.Value
                elseif vf:FindFirstChild("Brake") and vf.Brake:IsA("NumberValue") and vf.Brake.Value > 0.1 then
                    throttle = -vf.Brake.Value
                end
            end
        end
    end
    if throttle == 0 and not Services.UserInputService:GetFocusedTextBox() then
        if Services.UserInputService:IsKeyDown(Enum.KeyCode.W) or Services.UserInputService:IsKeyDown(Enum.KeyCode.Up) then
            throttle = 1
        elseif Services.UserInputService:IsKeyDown(Enum.KeyCode.S) or Services.UserInputService:IsKeyDown(Enum.KeyCode.Down) then
            throttle = -0.6
        elseif hum.MoveDirection.Magnitude > 0.1 then
            throttle = 1
        end
    end

    if math.abs(throttle) > 0.05 then
        local look = seat.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        flatLook = flatLook.Magnitude > 0.01 and flatLook.Unit or look.Unit

        local currentVel = root.AssemblyLinearVelocity
        local forwardSpeed = currentVel:Dot(flatLook)
        local maxSpeed = State.CarBoostPower

        if throttle > 0 and forwardSpeed < maxSpeed then
            local add = math.min(maxSpeed - forwardSpeed, State.CarBoostPower * dt * 1.8)
            root.AssemblyLinearVelocity = currentVel + flatLook * (add * throttle)
        elseif throttle < 0 and forwardSpeed > -maxSpeed * 0.5 then
            local add = State.CarBoostPower * dt * 1.2
            root.AssemblyLinearVelocity = currentVel + flatLook * (add * throttle)
        end
    end
end

-- ═══════════════════════════════════════════════════════════════
-- BACKGROUND LOOPS (COMBAT, ANTI-BLIZZARD, ESP, AUTO-EAT, ETC.)
-- ═══════════════════════════════════════════════════════════════
task.spawn(function()
    while IsAlive and ScreenGui.Parent do
        task.wait(0.08)
        if IsAlive and State.GunKillAura then
            local gun = getEquippedGun()
            if gun then
                local target = getClosestEnemy(State.GunAuraRange)
                if target and State.GunKillAura then
                    fireNet("GunFramework_RequestDamage", gun, target, true, { Pellet = 1 })
                end
            end
        end
    end
end)

task.spawn(function()
    while IsAlive and ScreenGui.Parent do
        task.wait(0.12)
        if IsAlive and State.MeleeKillAura then
            local melee = getEquippedMelee()
            if melee then
                local target, part = getClosestEnemy(State.MeleeAuraRange)
                if target and part and State.MeleeKillAura then
                    fireNet("MeleeFramework_RequestDamage", melee, "ChargeAttack", part.Position, target, part, false)
                end
            end
        end
    end
end)

task.spawn(function()
    while IsAlive and ScreenGui.Parent do
        task.wait(0.15)
        if IsAlive and State.EggAutoGround then
            shootGoldenEggAtGround()
        end
    end
end)

task.spawn(function()
    while IsAlive and ScreenGui.Parent do
        task.wait(0.35)
        if State.InfiniteAmmo or State.RapidFire or State.NoRecoil or State.EggRapidAmmo then
            applyGunMods()
        end
        if State.AutoCaps or State.AutoCollectables then
            local _, _, hrp = getChar()
            if hrp then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if not (IsAlive and ScreenGui.Parent) then break end
                    if State.AutoCaps and (obj.Name == "BottleCap" or obj.Name == "BottleCapPile") and not obj:GetAttribute("Collected") then
                        local p = obj:IsA("BasePart") and obj or obj:FindFirstAncestorWhichIsA("Model")
                        if p and (p:GetPivot().Position - hrp.Position).Magnitude < 120 then
                            if obj.Name == "BottleCap" then
                                obj:SetAttribute("Collected", true)
                                fireNet("TakeBottleCap", obj)
                            elseif obj.Parent then
                                obj.Parent:SetAttribute("Collected", true)
                                fireNet("TakeBottleCap", obj.Parent)
                            end
                        end
                    elseif State.AutoCollectables then
                        if obj.Name == "CharmPickup" and obj.Parent then
                            fireNet("UnlockCharm", obj)
                        elseif obj.Name == "RedEnvelope" then
                            fireNet("UseRedEnvelope", obj:IsA("BasePart") and obj.Parent or obj)
                        elseif obj.Name == "XenoShard" then
                            fireNet("UseXenoShard", obj:IsA("BasePart") and obj.Parent or obj)
                        elseif obj.Name == "EasterEgg" then
                            fireNet("UseEasterEgg", obj:IsA("BasePart") and obj.Parent or obj)
                        elseif obj.Name == "ElfGift" or (obj:IsA("Model") and string.find(string.lower(obj.Name), "elfgift", 1, true)) then
                            fireNet("CollectElfGift", obj)
                        end
                    end
                end
            end
        end
        if State.AutoEat and EatRemote then
            local _, _, hrp = getChar()
            if hrp then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if isFoodModel(obj) and not isPartInCarOrLocked(obj) then
                        if (obj:GetPivot().Position - hrp.Position).Magnitude <= 45 then
                            pcall(function() EatRemote:InvokeServer(obj) end)
                            break
                        end
                    end
                end
            end
        end
        if State.AutoRevive then
            fireNet("ATTEMPT_REVIVE_ALL", Services.Players:GetPlayers())
            for _, p in ipairs(Services.Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    fireNet("ATTEMPT_REVIVE_GIFT", p)
                end
            end
        end
    end
end)

task.spawn(function()
    local elapsed = 0
    while IsAlive and ScreenGui.Parent do
        local dt = task.wait(0.15)
        elapsed += dt
        local anyEsp = State.EspEnemies or State.EspRare or State.EspGuns or State.EspCars or State.EspCaps
        if anyEsp and (espDirty or elapsed >= 0.45) then
            espDirty = false
            elapsed = 0
            refreshEsp()
        end
    end
end)

AddConnection(Services.RunService.Stepped:Connect(function()
    if not IsAlive then return end
    if State.Noclip then
        local char = getChar()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if OriginalCollide[part] == nil then
                        OriginalCollide[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        end
    elseif next(OriginalCollide) ~= nil then
        restoreNoclip()
    end
end))

AddConnection(Services.RunService.Heartbeat:Connect(function(dt)
    if not IsAlive then return end
    local _, hum = getChar()
    if hum then
        if State.InfStamina then
            hum:SetAttribute("Stamina", 1)
            hum:SetAttribute("Energized", true)
        elseif hum:GetAttribute("Energized") then
            hum:SetAttribute("Energized", nil)
        end
        if State.WalkSpeedBonus > 0 then
            hum:SetAttribute("TempSpeed", State.WalkSpeedBonus)
        elseif hum:GetAttribute("TempSpeed") ~= nil and State.WalkSpeedBonus == 0 then
            hum:SetAttribute("TempSpeed", nil)
        end
    end
    applyAntiCold()
    stepCarBoost(dt)
    if State.Fly then
        stepFly()
    elseif flyBV then
        stopFly()
    end
end))

AddConnection(Services.UserInputService.JumpRequest:Connect(function()
    if IsAlive and State.InfJump then
        local _, hum = getChar()
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

AddConnection(LocalPlayer.Idled:Connect(function()
    if IsAlive and State.AntiAFK then
        pcall(function()
            Services.VirtualUser:CaptureController()
            Services.VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- ═══════════════════════════════════════════════════════════════
-- DIAGNOSTIC TEST (PRINT & CLIPBOARD)
-- ═══════════════════════════════════════════════════════════════
local function RunDiagnosticTest()
    local lines = {}
    local function addLine(tag, label, detail)
        local line = string.format("[%s] %-26s : %s", tag, label, tostring(detail))
        table.insert(lines, line)
        print(line)
    end

    print("========== METAN HUB DIAGNOSTIC TEST START ==========")
    local clipFn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    addLine(clipFn and "OK" or "WARN", "Clipboard API", clipFn and "Available" or "Unavailable")
    addLine(Network and "OK" or "FAIL", "Module: Network", Network and "Loaded" or "Missing")
    addLine(ClientGunHandler and "OK" or "FAIL", "Module: ClientGunHandler", ClientGunHandler and "Loaded" or "Missing")
    addLine(MeleeHandler and "OK" or "FAIL", "Module: MeleeHandler", MeleeHandler and "Loaded" or "Missing")
    addLine(GunTable and "OK" or "FAIL", "Table: GunTable", GunTable and "Loaded" or "Missing")
    addLine(MeleeTable and "OK" or "FAIL", "Table: MeleeTable", MeleeTable and "Loaded" or "Missing")
    addLine(CarUtil and "OK" or "FAIL", "Module: CarUtil", CarUtil and "Loaded" or "Missing")
    addLine(CarStats and "OK" or "FAIL", "Module: CarStats", CarStats and "Loaded" or "Missing")
    addLine(RoadPath and "OK" or "WARN", "Module: RoadPath", RoadPath and "Loaded" or "Missing")
    addLine(WorldSampler and "OK" or "WARN", "Module: WorldSampler", WorldSampler and "Loaded" or "Missing")
    addLine(CutsceneState and "OK" or "WARN", "CutsceneState", CutsceneState and "Loaded" or "Missing")

    local char, hum, hrp = getChar()
    addLine((char and hum and hrp) and "OK" or "WARN", "Player State", (hum and string.format("HP=%.0f Stamina=%s Freeze=%s/%s",
        hum.Health,
        tostring(hum:GetAttribute("Stamina")),
        tostring(LocalPlayer:GetAttribute("FreezeMeter")),
        tostring(LocalPlayer:GetAttribute("FreezeMeterMax"))
    )) or "Not spawned")

    local meshFolder = workspace:FindFirstChild("TerrainMeshChunks")
    addLine(meshFolder and "OK" or "INFO", "TerrainMeshChunks", meshFolder and string.format("Live=%s Missing=%s Inflight=%s",
        tostring(meshFolder:GetAttribute("Live")),
        tostring(meshFolder:GetAttribute("Missing")),
        tostring(meshFolder:GetAttribute("Inflight"))
    ) or "Voxel terrain mode")

    local eqGun = getEquippedGun()
    addLine(eqGun and "OK" or "INFO", "Equipped Gun", eqGun and eqGun.Name or "None equipped")

    local validTarget = getClosestEnemy(State.GunAuraRange)
    addLine("INFO", "Aura Target Ready", validTarget and validTarget.Name or "None in range")

    local car = findNearestCar()
    addLine(car and "OK" or "INFO", "Nearest Car", car and car.Name or "No car found")

    local featureList = {
        "GunKillAura", "MeleeKillAura", "SmartBossCheck", "NoRecoil", "InfiniteAmmo",
        "RapidFire", "FastMelee", "EggRapidAmmo", "EggAutoGround", "EggAutoFarm",
        "EggFarmReturn", "InfStamina", "AntiCold", "WalkSpeedBonus",
        "Fly", "Noclip", "InfJump", "AutoEat", "AutoRevive", "AntiAFK",
        "AutoCaps", "AutoCollectables", "BringCount", "CarBoost", "CarTuneBoost",
        "EspEnemies", "EspRare", "EspGuns", "EspCars", "EspCaps", "Fullbright", "NoFog"
    }
    for _, key in ipairs(featureList) do
        addLine("STATUS", "Feature: " .. key, tostring(State[key]))
    end

    print("=========== METAN HUB DIAGNOSTIC TEST END ===========")
    local fullReport = table.concat(lines, "\n")
    if clipFn then
        pcall(clipFn, fullReport)
        MetanHub:Notify("DIAGNOSTIC", "Printed to Console & copied to Clipboard.", 3.0)
    else
        MetanHub:Notify("DIAGNOSTIC", "Printed to Console.", 3.0)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- CLEANUP
-- ═══════════════════════════════════════════════════════════════
local function CleanupAll()
    if not IsAlive then return end
    IsAlive = false

    for k, v in pairs(State) do
        if type(v) == "boolean" then
            State[k] = false
        elseif type(v) == "number" and k == "WalkSpeedBonus" then
            State[k] = 0
        end
    end

    pcall(applyGunMods)
    pcall(applyMeleeMods)
    pcall(applyCarTuneMods, false)
    pcall(stopFly)
    pcall(restoreNoclip)
    pcall(clearEsp)
    if OriginalLighting then
        pcall(applyAtmosphere)
    end

    local _, hum, hrp = getChar()
    if hum then
        hum:SetAttribute("Energized", nil)
        hum:SetAttribute("TempSpeed", nil)
    end
    if hrp then
        hrp.Anchored = false
    end

    local vig = PlayerGui:FindFirstChild("FreezeMeterVignette")
    if vig and vig:IsA("ScreenGui") then vig.Enabled = true end
    local haze = PlayerGui:FindFirstChild("FreezeMeterHaze")
    if haze and haze:IsA("ScreenGui") then haze.Enabled = true end

    for _, conn in ipairs(Connections) do
        if conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(Connections)
end

env.__MetanDustyCleanup = function()
    CleanupAll()
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

ScreenGui.Destroying:Connect(CleanupAll)

-- ═══════════════════════════════════════════════════════════════
-- TABS & CONTROLS BINDING
-- ═══════════════════════════════════════════════════════════════
local MainTab = MetanHub:CreateTab("Main", Assets.Tabs.Main)
local CombatTab = MetanHub:CreateTab("Combat", Assets.Tabs.Combat)
local VehicleTab = MetanHub:CreateTab("Vehicle", Assets.Tabs.Misc)
local PlayerTab = MetanHub:CreateTab("Player", Assets.Tabs.Player)
local FarmTab = MetanHub:CreateTab("Farm", Assets.Tabs.Farm)
local VisualsTab = MetanHub:CreateTab("Visuals", Assets.Tabs.Visuals)
local TeleportTab = MetanHub:CreateTab("Teleport", Assets.Tabs.Teleport)
local AtmosphereTab = MetanHub:CreateTab("Atmosphere", Assets.Tabs.Atmosphere)
local MiscTab = MetanHub:CreateTab("Misc", Assets.Tabs.Misc)
local CreditsTab = MetanHub:CreateTab("Credits", Assets.Tabs.Credits)

local function bindToggle(tab, label, key, onChange)
    return tab:CreateToggle(label, State[key], function(val)
        State[key] = val
        diagLog(key .. " = " .. tostring(val))
        if onChange then onChange(val) end
        if State.AutoSaveConfig and key ~= "EggAutoFarm" and key ~= "DiagnosticTest" then
            SaveConfig()
        end
    end)
end

local function bindSlider(tab, label, key, min, max, onChange)
    return tab:CreateSlider(label, min, max, State[key], function(val)
        State[key] = val
        if onChange then onChange(val) end
        if State.AutoSaveConfig then
            SaveConfig()
        end
    end)
end

-- MAIN TAB
MainTab:CreateSection("System & Diagnostics", Assets.Sections.Protection)
MainTab:CreateParagraph("Metan Hub v15", "A Dusty Trip edition. Config is automatically saved to JSON on every toggle change.")
bindToggle(MainTab, "Diagnostic Test (Print & Clipboard)", "DiagnosticTest", function(val)
    if val then
        task.spawn(RunDiagnosticTest)
    else
        MetanHub:Notify("DIAGNOSTIC", "Diagnostic mode turned OFF.", 2.0)
    end
end)
MainTab:CreateButton("Refresh Active Weapon Mods", function()
    applyGunMods()
    applyMeleeMods()
    MetanHub:Notify("SYSTEM", "Refreshed weapon modifiers.", 2.0)
end)

-- COMBAT TAB
CombatTab:CreateSection("Kill Aura (Full Wallbang)", Assets.Tabs.Combat)
bindToggle(CombatTab, "Gun Kill Aura", "GunKillAura")
bindSlider(CombatTab, "Gun Aura Range", "GunAuraRange", 25, 500)
bindToggle(CombatTab, "Melee Kill Aura", "MeleeKillAura")
bindSlider(CombatTab, "Melee Aura Range", "MeleeAuraRange", 10, 100)
bindToggle(CombatTab, "Smart Boss Protection (Wait for Intro)", "SmartBossCheck")

CombatTab:CreateSection("Weapon Modifiers", Assets.Sections.Protection)
bindToggle(CombatTab, "No Recoil", "NoRecoil", applyGunMods)
bindToggle(CombatTab, "Infinite Ammo / No Reload", "InfiniteAmmo", applyGunMods)
bindToggle(CombatTab, "Rapid Fire (All Guns)", "RapidFire", applyGunMods)
bindToggle(CombatTab, "Fast Melee / No Cooldown", "FastMelee", applyMeleeMods)

CombatTab:CreateSection("Golden Egg Launcher", Assets.Sections.Troll)
bindToggle(CombatTab, "Egg Launcher Rapid & Inf Ammo", "EggRapidAmmo", applyGunMods)
bindToggle(CombatTab, "Auto Shoot Ground (Spam Weapons)", "EggAutoGround")
CombatTab:CreateButton("Shoot Ground Once", function()
    local ok = shootGoldenEggAtGround()
    MetanHub:Notify("EGG LAUNCHER", ok and "Fired at ground." or "Golden Egg Launcher not found.", 2.5)
end)
CombatTab:CreateButton("Bring Golden Egg Launcher", function()
    local obj = findGoldenEggInWorkspace()
    if obj and bringObject(obj) then
        MetanHub:Notify("EGG LAUNCHER", "Brought Golden Egg Launcher.", 2.5)
    else
        MetanHub:Notify("EGG LAUNCHER", "Not found / anchored.", 2.5)
    end
end)

-- VEHICLE TAB
VehicleTab:CreateSection("Car Telemetry", Assets.Sections.Protection)
local CarStatusPara = VehicleTab:CreateParagraph("Car Status", "Press Refresh Car Status to read telemetry.")
VehicleTab:CreateButton("Refresh Car Status", function()
    local car = findNearestCar()
    if not car or not CarStats then
        CarStatusPara:Set("Car Status", "No car found nearby.")
        return
    end
    local lines = {}
    for _, entry in ipairs(CarStats.GetAll(car)) do
        table.insert(lines, string.format("%s: %s", entry.Name, entry.Reading.Text))
    end
    CarStatusPara:Set("Car: " .. car.Name, #lines > 0 and table.concat(lines, " | ") or "Car found (No readings).")
end)

VehicleTab:CreateSection("Car Boost & Controls", Assets.Tabs.Misc)
bindToggle(VehicleTab, "Car Speed Boost (A-Chassis)", "CarBoost")
bindSlider(VehicleTab, "Car Boost Power", "CarBoostPower", 40, 350)
bindToggle(VehicleTab, "Car Tune Overclock (HP/RPM)", "CarTuneBoost", function(val)
    applyCarTuneMods(val)
end)
VehicleTab:CreateButton("Recall Car", function()
    fireNet("CAR_RECALL_REQUEST")
    MetanHub:Notify("VEHICLE", "Requested car recall.", 2.0)
end)
VehicleTab:CreateButton("Flip / Unstuck Nearest Car", function()
    local car = findNearestCar()
    if car then
        local pos = car:GetPivot().Position
        car:PivotTo(CFrame.new(pos + Vector3.new(0, 6, 0)))
        MetanHub:Notify("VEHICLE", "Flipped car upright.", 2.0)
    else
        MetanHub:Notify("VEHICLE", "No car found.", 2.0)
    end
end)

-- PLAYER TAB
PlayerTab:CreateSection("Movement & Stamina", Assets.Tabs.Player)
bindToggle(PlayerTab, "Infinite Stamina", "InfStamina")
bindToggle(PlayerTab, "Anti-Blizzard & Frost FX", "AntiCold", function(on)
    if not on then
        local vig = PlayerGui:FindFirstChild("FreezeMeterVignette")
        if vig and vig:IsA("ScreenGui") then vig.Enabled = true end
        local haze = PlayerGui:FindFirstChild("FreezeMeterHaze")
        if haze and haze:IsA("ScreenGui") then haze.Enabled = true end
    else
        applyAntiCold()
    end
end)
PlayerTab:CreateButton("Bring Nearest Heat / Heater", function()
    bringMultipleByFilter(function(obj)
        return obj:HasTag("HeatSource") or obj.Name == "PortableHeater" or obj.Name == "CampfireKit" or string.find(string.lower(obj.Name), "heater", 1, true)
    end, 1, "Heat Source")
end)
bindSlider(PlayerTab, "WalkSpeed Bonus", "WalkSpeedBonus", 0, 100)
bindToggle(PlayerTab, "Fly", "Fly", function(on)
    if not on then stopFly() end
end)
bindSlider(PlayerTab, "Fly Speed", "FlySpeed", 15, 250)
bindToggle(PlayerTab, "Noclip", "Noclip", function(on)
    if not on then restoreNoclip() end
end)
bindToggle(PlayerTab, "Infinite Jump", "InfJump")

PlayerTab:CreateSection("Survival & Utility", Assets.Sections.Protection)
bindToggle(PlayerTab, "Auto Eat Nearby Food (45m)", "AutoEat")
bindToggle(PlayerTab, "Auto Revive Players", "AutoRevive")
bindToggle(PlayerTab, "Anti-AFK", "AntiAFK")
PlayerTab:CreateButton("Use Nearby Syringe", function()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "Stamina Syringe" or obj.Name == "Speed Syringe" then
            local mode = obj.Name == "Speed Syringe" and "Speed" or nil
            fireNet("UseSyringe", obj, mode)
        end
    end
    MetanHub:Notify("PLAYER", "Triggered nearby syringes.", 2.0)
end)

-- FARM TAB
FarmTab:CreateSection("Golden Egg Launcher Auto Farm", Assets.Sections.Troll)
EggFarmStatusPara = FarmTab:CreateParagraph("Egg Farm Status", "Idle. Toggle ON to continuously follow road until found or stopped.")
EggFarmToggle = bindToggle(FarmTab, "Auto Farm Golden Egg Launcher (Continuous)", "EggAutoFarm", function(on)
    if on then
        task.spawn(RunGoldenEggAutoFarm)
    end
end)
bindToggle(FarmTab, "Return to Start on Manual Stop", "EggFarmReturn")
FarmTab:CreateButton("Quick Scan Loaded Map Now", function()
    local obj, part = findGoldenEggInWorkspace()
    if obj and part then
        setEggFarmStatus("Done: FOUND! Golden Egg Launcher")
        MetanHub:Notify("EGG FARM", "Done: FOUND! Golden Egg Launcher", 4.0)
        print("[EGG FARM] Done: FOUND at", part.Position)
    else
        setEggFarmStatus("Done: Not Found (Loaded area)")
        MetanHub:Notify("EGG FARM", "Done: Not Found", 3.5)
        print("[EGG FARM] Done: Not Found")
    end
end)

FarmTab:CreateSection("Auto Collect", Assets.Tabs.Farm)
bindToggle(FarmTab, "Auto Collect BottleCaps", "AutoCaps")
bindToggle(FarmTab, "Auto Collect Charms / Eggs / Shards", "AutoCollectables")

FarmTab:CreateSection("Bring Multiple Items", Assets.Tabs.Whitelist)
bindSlider(FarmTab, "Bring Count (Items per click)", "BringCount", 1, 25)
FarmTab:CreateButton("Bring & Open Gifts / Presents", function()
    bringMultipleByFilter(isGiftModel, State.BringCount, "Gifts", openGiftModel, true)
end)
FarmTab:CreateButton("Bring Multiple Rare Items", function()
    bringMultipleByFilter(function(obj)
        return RareSet[obj.Name] == true and not ExcludedPropNames[obj.Name]
    end, State.BringCount, "Rare Items")
end)
FarmTab:CreateButton("Bring Multiple Guns", function()
    bringMultipleByFilter(isRealGunModel, State.BringCount, "Guns")
end)
FarmTab:CreateButton("Bring Multiple Fuel / Cans", function()
    bringMultipleByFilter(function(obj)
        return FuelNames[obj.Name] == true
    end, State.BringCount, "Fuel Cans")
end)
FarmTab:CreateButton("Bring Multiple Food", function()
    bringMultipleByFilter(isFoodModel, State.BringCount, "Food Items")
end)

-- VISUALS TAB
VisualsTab:CreateSection("ESP Overlays (Transparent Outline)", Assets.Tabs.Visuals)
bindToggle(VisualsTab, "ESP Enemies & Quest Mutants", "EspEnemies", function(on)
    if not on then clearEsp("Enemy") else espDirty = true; refreshEsp() end
end)
bindToggle(VisualsTab, "ESP Rare Items (+ Egg Launcher)", "EspRare", function(on)
    if not on then clearEsp("Rare") else espDirty = true; refreshEsp() end
end)
bindToggle(VisualsTab, "ESP Guns", "EspGuns", function(on)
    if not on then clearEsp("Gun") else espDirty = true; refreshEsp() end
end)
bindToggle(VisualsTab, "ESP Cars (High Offset)", "EspCars", function(on)
    if not on then clearEsp("Car") else espDirty = true; refreshEsp() end
end)
bindToggle(VisualsTab, "ESP BottleCaps", "EspCaps", function(on)
    if not on then clearEsp("Cap") else espDirty = true; refreshEsp() end
end)

-- TELEPORT TAB
TeleportTab:CreateSection("Locations & Objects", Assets.Tabs.Teleport)
TeleportTab:CreateButton("TP to Nearest Car", function()
    local _, _, hrp = getChar()
    local car = findNearestCar()
    if hrp and car then
        hrp.CFrame = car:GetPivot() + Vector3.new(0, 6, 0)
        MetanHub:Notify("TELEPORT", "Teleported to Car.", 2.0)
    else
        MetanHub:Notify("TELEPORT", "No Car found.", 2.0)
    end
end)
TeleportTab:CreateButton("TP to Golden Egg Launcher", function()
    local _, _, hrp = getChar()
    if not hrp then return end
    local obj, part = findGoldenEggInWorkspace()
    if obj and part then
        hrp.CFrame = part.CFrame + Vector3.new(0, 4, 0)
        MetanHub:Notify("TELEPORT", "Teleported to Egg Launcher.", 2.0)
    else
        MetanHub:Notify("TELEPORT", "Golden Egg Launcher not found.", 2.0)
    end
end)
TeleportTab:CreateButton("TP to Nearest Rare Item", function()
    local _, _, hrp = getChar()
    if not hrp then return end
    local best, bestD = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and RareSet[obj.Name] and not ExcludedPropNames[obj.Name] then
            local d = (obj:GetPivot().Position - hrp.Position).Magnitude
            if d < bestD then bestD = d; best = obj end
        end
    end
    if best then
        hrp.CFrame = best:GetPivot() + Vector3.new(0, 4, 0)
        MetanHub:Notify("TELEPORT", "Teleported to " .. best.Name, 2.0)
    else
        MetanHub:Notify("TELEPORT", "No rare item found.", 2.0)
    end
end)

TeleportTab:CreateSection("Players", Assets.Tabs.Player)
local function getOtherPlayerNames()
    local list = {}
    for _, p in ipairs(Services.Players:GetPlayers()) do
        if p ~= LocalPlayer then
            table.insert(list, p.Name)
        end
    end
    if #list == 0 then table.insert(list, "--") end
    return list
end
local SelectedPlayerName = getOtherPlayerNames()[1]
local PlayerDrop = TeleportTab:CreateDropdown("Target Player", getOtherPlayerNames(), function(val)
    SelectedPlayerName = val
end)
TeleportTab:CreateButton("Refresh Player List", function()
    PlayerDrop:Refresh(getOtherPlayerNames(), true)
    SelectedPlayerName = PlayerDrop:Get()
end)
TeleportTab:CreateButton("TP to Selected Player", function()
    local _, _, hrp = getChar()
    local targetPlr = Services.Players:FindFirstChild(SelectedPlayerName)
    local tChar = targetPlr and targetPlr.Character
    local tRoot = tChar and (tChar:FindFirstChild("HumanoidRootPart") or tChar.PrimaryPart)
    if hrp and tRoot then
        hrp.CFrame = tRoot.CFrame * CFrame.new(0, 3, 2)
        MetanHub:Notify("TELEPORT", "Teleported to " .. targetPlr.Name, 2.0)
    else
        MetanHub:Notify("TELEPORT", "Player character unavailable.", 2.0)
    end
end)

-- ATMOSPHERE TAB
AtmosphereTab:CreateSection("Lighting & Visibility", Assets.Tabs.Atmosphere)
bindToggle(AtmosphereTab, "Fullbright", "Fullbright", applyAtmosphere)
bindToggle(AtmosphereTab, "No Fog", "NoFog", applyAtmosphere)

-- MISC TAB
MiscTab:CreateSection("Configuration (JSON)", Assets.Sections.Protection)
bindToggle(MiscTab, "Auto-Save Changes to JSON", "AutoSaveConfig")
MiscTab:CreateButton("Manual Save Config", function()
    if SaveConfig() then
        MetanHub:Notify("CONFIG", "Saved to " .. CONFIG_FILE, 2.0)
    else
        MetanHub:Notify("CONFIG", "Failed to save file.", 2.0)
    end
end)
MiscTab:CreateButton("Manual Load Config", function()
    if LoadConfig() then
        applyGunMods()
        applyMeleeMods()
        applyAtmosphere()
        MetanHub:Notify("CONFIG", "Loaded config successfully.", 2.0)
    else
        MetanHub:Notify("CONFIG", "No config file found.", 2.0)
    end
end)

MiscTab:CreateSection("UI & Controls", Assets.Tabs.Misc)
MiscTab:CreateKeybind("Toggle UI Keybind", MetanHub.ToggleKey, function(newKey)
    if newKey and newKey ~= MetanHub.ToggleKey then
        MetanHub:SetToggleKey(newKey)
    end
end)
MiscTab:CreateButton("Unload Script & Restore All", function()
    ScreenGui:Destroy()
end)

-- CREDITS TAB
CreditsTab:CreateSection("Info", Assets.Tabs.Credits)
CreditsTab:CreateParagraph("Metan Hub v15", "UI Framework: Metan Hub v15 | Game Integration: A Dusty Trip")

task.defer(function()
    if State.NoRecoil or State.InfiniteAmmo or State.RapidFire or State.EggRapidAmmo then
        applyGunMods()
    end
    if State.FastMelee then
        applyMeleeMods()
    end
    if State.Fullbright or State.NoFog then
        applyAtmosphere()
    end
    if State.CarTuneBoost then
        applyCarTuneMods(true)
    end
    if State.AntiCold then
        applyAntiCold()
    end
    if State.EspEnemies or State.EspRare or State.EspGuns or State.EspCars or State.EspCaps then
        espDirty = true
        refreshEsp()
    end
end)

task.delay(0.5, function()
    MetanHub:Notify("SYSTEM", "Metan Hub v15 - Dusty Trip loaded cleanly.", 3.0)
end)
