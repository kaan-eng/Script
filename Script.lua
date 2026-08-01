

```lua
--[[
   Script Kralı Kaan - Mobil Uyumlu Tam Hile Paketi
   Tüm özellikler dokunmatik kontrollere göre tasarlanmıştır.
   Yürütücünüzün Drawing ve Input API'lerini desteklediğinden emin olun.
   Yorumlar tamamen teknik bilgiler içerir.
--]]

-- Servis değişkenleri
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

-- Ayar tabloları (varsayılanlar)
local Aimbot = {
    Enabled = false,
    TeamCheck = false,
    AimPart = "Head", -- Head, UpperTorso, HumanoidRootPart
    FOV = 200,
    Smoothness = 1,
    ActiveButtonHeld = false -- dokunmatik buton basılı mı?
}
local ESP = {
    Enabled = true,
    Boxes = true,
    Names = true,
    Health = true,
    Distance = true,
    Tracers = true,
    Skeleton = true,
    VisibleColor = Color3.new(0, 1, 0),  -- görüş açıksa yeşil
    HiddenColor = Color3.new(1, 0, 0),   -- duvar arkasındaysa kırmızı
    TextSize = 14
}
local Memory = {
    NoClip = false,
    Fly = false,
    FlySpeed = 50,  -- slider 1-100
    Speed = false,
    SpeedMultiplier = 3,
    InfiniteJump = false,
    JumpPower = 50   -- zıplama gücü ayarı
}

-- Menü GUI'si
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ScriptKraliKaan"
ScreenGui.Parent = (game.Players.LocalPlayer:FindFirstChild("PlayerGui") or game.CoreGui)

-- Ana çerçeve
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 400, 0, 300)
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -150)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

-- Kırmızı alt şerit
local RedBar = Instance.new("Frame")
RedBar.Size = UDim2.new(1, 0, 0, 30)
RedBar.Position = UDim2.new(0, 0, 1, -30)
RedBar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
RedBar.BorderSizePixel = 0
RedBar.Parent = MainFrame
local RedBarLabel = Instance.new("TextLabel")
RedBarLabel.Size = UDim2.new(1, 0, 1, 0)
RedBarLabel.BackgroundTransparency = 1
RedBarLabel.Text = "Script Kralı Kaan"
RedBarLabel.TextColor3 = Color3.new(1, 1, 1)
RedBarLabel.Font = Enum.Font.SourceSansBold
RedBarLabel.TextScaled = true
RedBarLabel.Parent = RedBar

-- Sol menü paneli
local LeftPanel = Instance.new("Frame")
LeftPanel.Size = UDim2.new(0, 80, 1, -30)
LeftPanel.Position = UDim2.new(0, 0, 0, 0)
LeftPanel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
LeftPanel.BorderSizePixel = 0
LeftPanel.Parent = MainFrame

-- İçerik alanı (orta/siyah)
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -80, 1, -30)
ContentFrame.Position = UDim2.new(0, 80, 0, 0)
ContentFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
ContentFrame.BorderSizePixel = 0
ContentFrame.Parent = MainFrame

-- Menü sekmeleri (AIMBOT, ESP, MEMORY, SETTINGS)
local Tabs = {}
local function CreateTab(name, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 40)
    btn.Position = UDim2.new(0, 5, 0, 10 + (order-1)*45)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextScaled = true
    btn.Text = name
    btn.BorderSizePixel = 0
    btn.Parent = LeftPanel
    return btn
end

local AimbotTabBtn = CreateTab("AIMBOT", 1)
local ESPTabBtn = CreateTab("ESP", 2)
local MemoryTabBtn = CreateTab("MEMORY", 3)
local SettingsTabBtn = CreateTab("SETTINGS", 4)

-- İçerik sayfaları
local AimbotPage = Instance.new("Frame")
AimbotPage.Size = UDim2.new(1, 0, 1, 0)
AimbotPage.BackgroundTransparency = 1
AimbotPage.Visible = false
AimbotPage.Parent = ContentFrame

local ESPPage = Instance.new("Frame")
ESPPage.Size = UDim2.new(1, 0, 1, 0)
ESPPage.BackgroundTransparency = 1
ESPPage.Visible = true -- varsayılan olarak açık
ESPPage.Parent = ContentFrame

local MemoryPage = Instance.new("Frame")
MemoryPage.Size = UDim2.new(1, 0, 1, 0)
MemoryPage.BackgroundTransparency = 1
MemoryPage.Visible = false
MemoryPage.Parent = ContentFrame

local SettingsPage = Instance.new("Frame")
SettingsPage.Size = UDim2.new(1, 0, 1, 0)
SettingsPage.BackgroundTransparency = 1
SettingsPage.Visible = false
SettingsPage.Parent = ContentFrame

-- Sayfa geçiş fonksiyonu
local function SwitchTab(page)
    AimbotPage.Visible = (page == "AIMBOT")
    ESPPage.Visible = (page == "ESP")
    MemoryPage.Visible = (page == "MEMORY")
    SettingsPage.Visible = (page == "SETTINGS")
end

AimbotTabBtn.MouseButton1Click:Connect(function() SwitchTab("AIMBOT") end)
ESPTabBtn.MouseButton1Click:Connect(function() SwitchTab("ESP") end)
MemoryTabBtn.MouseButton1Click:Connect(function() SwitchTab("MEMORY") end)
SettingsTabBtn.MouseButton1Click:Connect(function() SwitchTab("SETTINGS") end)

-- Yardımcı: slider oluşturucu
local function CreateSlider(parent, text, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 35)
    frame.Position = UDim2.new(0, 5, 0, 0) -- konum otomatik ayarlanacak
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 100, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Font = Enum.Font.SourceSans
    label.TextScaled = true
    label.Parent = frame

    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, -150, 0, 25)
    slider.Position = UDim2.new(0, 105, 0.5, -12)
    slider.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    slider.BorderSizePixel = 0
    slider.Parent = frame

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min)/(max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    fill.BorderSizePixel = 0
    fill.Parent = slider

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 40, 1, 0)
    valueLabel.Position = UDim2.new(1, 5, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Color3.new(1, 1, 1)
    valueLabel.Font = Enum.Font.SourceSans
    valueLabel.TextScaled = true
    valueLabel.Parent = frame

    -- Kaydırma işlemi (dokunmatik)
    local dragging = false
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.Touch then
            local mousePos = Vector2.new(input.Position.X, input.Position.Y)
            local sliderPos = slider.AbsolutePosition
            local sliderSize = slider.AbsoluteSize
            local relativeX = math.clamp((mousePos.X - sliderPos.X) / sliderSize.X, 0, 1)
            local value = math.floor(min + (max - min) * relativeX)
            valueLabel.Text = tostring(value)
            fill.Size = UDim2.new(relativeX, 0, 1, 0)
            callback(value)
        end
    end)
    return frame
end

-- AIMBOT sayfası içeriği
local aimToggle = nil
local function BuildAimbotPage()
    local y = 5
    -- Aimbot aç/kapat
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, -10, 0, 30)
    toggleBtn.Position = UDim2.new(0, 5, 0, y)
    toggleBtn.BackgroundColor3 = Aimbot.Enabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    toggleBtn.Text = "AIMBOT: " .. (Aimbot.Enabled and "AÇIK" or "KAPALI")
    toggleBtn.TextColor3 = Color3.new(1, 1, 1)
    toggleBtn.Font = Enum.Font.SourceSansBold
    toggleBtn.TextScaled = true
    toggleBtn.Parent = AimbotPage
    toggleBtn.MouseButton1Click:Connect(function()
        Aimbot.Enabled = not Aimbot.Enabled
        toggleBtn.Text = "AIMBOT: " .. (Aimbot.Enabled and "AÇIK" or "KAPALI")
        toggleBtn.BackgroundColor3 = Aimbot.Enabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    end)
    aimToggle = toggleBtn
    y = y + 35

    -- FOV slider
    local fovSlider = CreateSlider(AimbotPage, "FOV", 50, 500, Aimbot.FOV, function(val)
        Aimbot.FOV = val
    end)
    fovSlider.Position = UDim2.new(0, 5, 0, y)
    y = y + 35

    -- Smoothness slider
    local smoothSlider = CreateSlider(AimbotPage, "Smooth", 1, 20, Aimbot.Smoothness, function(val)
        Aimbot.Smoothness = val
    end)
    smoothSlider.Position = UDim2.new(0, 5, 0, y)
    y = y + 35

    -- Hedef bölge seçimi (Butonlar)
    local aimPartLabel = Instance.new("TextLabel")
    aimPartLabel.Size = UDim2.new(1, -10, 0, 20)
    aimPartLabel.Position = UDim2.new(0, 5, 0, y)
    aimPartLabel.BackgroundTransparency = 1
    aimPartLabel.Text = "Hedef Bölgesi: " .. Aimbot.AimPart
    aimPartLabel.TextColor3 = Color3.new(1, 1, 1)
    aimPartLabel.Font = Enum.Font.SourceSans
    aimPartLabel.TextScaled = true
    aimPartLabel.Parent = AimbotPage
    y = y + 25

    local parts = {"Head", "UpperTorso", "HumanoidRootPart"}
    for _, partName in ipairs(parts) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -10, 0, 25)
        btn.Position = UDim2.new(0, 5, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        btn.Text = partName
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Font = Enum.Font.SourceSans
        btn.TextScaled = true
        btn.Parent = AimbotPage
        btn.MouseButton1Click:Connect(function()
            Aimbot.AimPart = partName
            aimPartLabel.Text = "Hedef Bölgesi: " .. partName
        end)
        y = y + 27
    end

    -- Takım kontrolü
    local teamCheckBtn = Instance.new("TextButton")
    teamCheckBtn.Size = UDim2.new(1, -10, 0, 30)
    teamCheckBtn.Position = UDim2.new(0, 5, 0, y)
    teamCheckBtn.BackgroundColor3 = Aimbot.TeamCheck and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    teamCheckBtn.Text = "Takım Kontrolü: " .. (Aimbot.TeamCheck and "AÇIK" or "KAPALI")
    teamCheckBtn.TextColor3 = Color3.new(1, 1, 1)
    teamCheckBtn.Font = Enum.Font.SourceSansBold
    teamCheckBtn.TextScaled = true
    teamCheckBtn.Parent = AimbotPage
    teamCheckBtn.MouseButton1Click:Connect(function()
        Aimbot.TeamCheck = not Aimbot.TeamCheck
        teamCheckBtn.Text = "Takım Kontrolü: " .. (Aimbot.TeamCheck and "AÇIK" or "KAPALI")
        teamCheckBtn.BackgroundColor3 = Aimbot.TeamCheck and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    end)
end
BuildAimbotPage()

-- AIMBOT aktifleştirme butonu (sağ alt köşede mobil)
local AimActiveButton = Instance.new("TextButton")
AimActiveButton.Size = UDim2.new(0, 100, 0, 100)
AimActiveButton.Position = UDim2.new(1, -120, 1, -220)
AimActiveButton.AnchorPoint = Vector2.new(0, 0)
AimActiveButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
AimActiveButton.TextColor3 = Color3.new(1, 1, 1)
AimActiveButton.Text = "AIMBOT\nBASILI TUT"
AimActiveButton.Font = Enum.Font.SourceSansBold
AimActiveButton.TextScaled = true
AimActiveButton.BorderSizePixel = 0
AimActiveButton.Visible = true
AimActiveButton.Parent = ScreenGui
AimActiveButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        Aimbot.ActiveButtonHeld = true
    end
end)
AimActiveButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        Aimbot.ActiveButtonHeld = false
    end
end)

-- ESP sayfası içeriği
local function BuildESPPage()
    local y = 5
    local espsettings = {
        {"Kutular", "Boxes"},
        {"İsimler", "Names"},
        {"Can", "Health"},
        {"Mesafe", "Distance"},
        {"Çizgiler", "Tracers"},
        {"İskelet", "Skeleton"}
    }
    for _, opt in ipairs(espsettings) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -10, 0, 25)
        btn.Position = UDim2.new(0, 5, 0, y)
        btn.BackgroundColor3 = ESP[opt[2]] and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
        btn.Text = opt[1] .. ": " .. (ESP[opt[2]] and "AÇIK" or "KAPALI")
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Font = Enum.Font.SourceSansBold
        btn.TextScaled = true
        btn.Parent = ESPPage
        btn.MouseButton1Click:Connect(function()
            ESP[opt[2]] = not ESP[opt[2]]
            btn.Text = opt[1] .. ": " .. (ESP[opt[2]] and "AÇIK" or "KAPALI")
            btn.BackgroundColor3 = ESP[opt[2]] and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
        end)
        y = y + 27
    end

    -- ESP genel aç/kapat
    local espToggle = Instance.new("TextButton")
    espToggle.Size = UDim2.new(1, -10, 0, 30)
    espToggle.Position = UDim2.new(0, 5, 0, y)
    espToggle.BackgroundColor3 = ESP.Enabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    espToggle.Text = "ESP: " .. (ESP.Enabled and "AÇIK" or "KAPALI")
    espToggle.TextColor3 = Color3.new(1, 1, 1)
    espToggle.Font = Enum.Font.SourceSansBold
    espToggle.TextScaled = true
    espToggle.Parent = ESPPage
    espToggle.MouseButton1Click:Connect(function()
        ESP.Enabled = not ESP.Enabled
        espToggle.Text = "ESP: " .. (ESP.Enabled and "AÇIK" or "KAPALI")
        espToggle.BackgroundColor3 = ESP.Enabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    end)
end
BuildESPPage()

-- MEMORY sayfası
local function BuildMemoryPage()
    local y = 5
    -- NoClip toggle
    local noclipBtn = Instance.new("TextButton")
    noclipBtn.Size = UDim2.new(1, -10, 0, 30)
    noclipBtn.Position = UDim2.new(0, 5, 0, y)
    noclipBtn.BackgroundColor3 = Memory.NoClip and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    noclipBtn.Text = "NoClip: " .. (Memory.NoClip and "AÇIK" or "KAPALI")
    noclipBtn.TextColor3 = Color3.new(1, 1, 1)
    noclipBtn.Font = Enum.Font.SourceSansBold
    noclipBtn.TextScaled = true
    noclipBtn.Parent = MemoryPage
    noclipBtn.MouseButton1Click:Connect(function()
        Memory.NoClip = not Memory.NoClip
        noclipBtn.Text = "NoClip: " .. (Memory.NoClip and "AÇIK" or "KAPALI")
        noclipBtn.BackgroundColor3 = Memory.NoClip and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    end)
    y = y + 35

    -- Uçma toggle + slider
    local flyBtn = Instance.new("TextButton")
    flyBtn.Size = UDim2.new(1, -10, 0, 30)
    flyBtn.Position = UDim2.new(0, 5, 0, y)
    flyBtn.BackgroundColor3 = Memory.Fly and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    flyBtn.Text = "Uçma: " .. (Memory.Fly and "AÇIK" or "KAPALI")
    flyBtn.TextColor3 = Color3.new(1, 1, 1)
    flyBtn.Font = Enum.Font.SourceSansBold
    flyBtn.TextScaled = true
    flyBtn.Parent = MemoryPage
    flyBtn.MouseButton1Click:Connect(function()
        Memory.Fly = not Memory.Fly
        flyBtn.Text = "Uçma: " .. (Memory.Fly and "AÇIK" or "KAPALI")
        flyBtn.BackgroundColor3 = Memory.Fly and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    end)
    y = y + 35
    local flySlider = CreateSlider(MemoryPage, "Uçuş Hızı", 1, 100, Memory.FlySpeed, function(val)
        Memory.FlySpeed = val
    end)
    flySlider.Position = UDim2.new(0, 5, 0, y)
    y = y + 35

    -- Speed toggle + slider
    local speedBtn = Instance.new("TextButton")
    speedBtn.Size = UDim2.new(1, -10, 0, 30)
    speedBtn.Position = UDim2.new(0, 5, 0, y)
    speedBtn.BackgroundColor3 = Memory.Speed and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    speedBtn.Text = "Hız: " .. (Memory.Speed and "AÇIK" or "KAPALI")
    speedBtn.TextColor3 = Color3.new(1, 1, 1)
    speedBtn.Font = Enum.Font.SourceSansBold
    speedBtn.TextScaled = true
    speedBtn.Parent = MemoryPage
    speedBtn.MouseButton1Click:Connect(function()
        Memory.Speed = not Memory.Speed
        speedBtn.Text = "Hız: " .. (Memory.Speed and "AÇIK" or "KAPALI")
        speedBtn.BackgroundColor3 = Memory.Speed and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    end)
    y = y + 35
    local speedSlider = CreateSlider(MemoryPage, "Hız Çarpanı", 1, 10, Memory.SpeedMultiplier, function(val)
        Memory.SpeedMultiplier = val
    end)
    speedSlider.Position = UDim2.new(0, 5, 0, y)
    y = y + 35

    -- Jump toggle + slider
    local jumpBtn = Instance.new("TextButton")
    jumpBtn.Size = UDim2.new(1, -10, 0, 30)
    jumpBtn.Position = UDim2.new(0, 5, 0, y)
    jumpBtn.BackgroundColor3 = Memory.InfiniteJump and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    jumpBtn.Text = "Sonsuz Zıplama: " .. (Memory.InfiniteJump and "AÇIK" or "KAPALI")
    jumpBtn.TextColor3 = Color3.new(1, 1, 1)
    jumpBtn.Font = Enum.Font.SourceSansBold
    jumpBtn.TextScaled = true
    jumpBtn.Parent = MemoryPage
    jumpBtn.MouseButton1Click:Connect(function()
        Memory.InfiniteJump = not Memory.InfiniteJump
        jumpBtn.Text = "Sonsuz Zıplama: " .. (Memory.InfiniteJump and "AÇIK" or "KAPALI")
        jumpBtn.BackgroundColor3 = Memory.InfiniteJump and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    end)
    y = y + 35
    local jumpSlider = CreateSlider(MemoryPage, "Zıplama Gücü", 10, 200, Memory.JumpPower, function(val)
        Memory.JumpPower = val
    end)
    jumpSlider.Position = UDim2.new(0, 5, 0, y)
end
BuildMemoryPage()

-- SETTINGS sayfası (sadece bilgi)
local settingsLabel = Instance.new("TextLabel")
settingsLabel.Size = UDim2.new(1, -10, 1, 0)
settingsLabel.Position = UDim2.new(0, 5, 0, 0)
settingsLabel.BackgroundTransparency = 1
settingsLabel.Text = "Script Kralı Kaan\nMobil Hile Paketi v1.0\nTüm hakları saklıdır."
settingsLabel.TextColor3 = Color3.new(1, 1, 1)
settingsLabel.Font = Enum.Font.SourceSansBold
settingsLabel.TextScaled = true
settingsLabel.Parent = SettingsPage

-- // Hile çekirdeği // --

-- ESP Fonksiyonları
local espObjects = {}
local function RemoveESP()
    for _, obj in ipairs(espObjects) do
        if obj and obj.Parent then obj:Remove() end
    end
    espObjects = {}
end

local function CreateESPForPlayer(player)
    -- Her oyuncu için ESP container (ScreenGui kullanıyoruz)
    local holder = Instance.new("Frame")
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.new(0, 0, 0, 0)
    holder.Parent = ScreenGui
    table.insert(espObjects, holder)

    -- Kutu
    local box = Instance.new("Frame")
    box.BackgroundTransparency = 0.5
    box.BorderSizePixel = 1
    box.BorderColor3 = Color3.new(1,1,1)
    box.Size = UDim2.new(0, 0, 0, 0)
    box.Parent = holder
    local box2 = Instance.new("Frame") -- İçi boş kutu için çerçeve (daha iyi görüntü)
    box2.BackgroundTransparency = 1
    box2.BorderSizePixel = 2
    box2.BorderColor3 = Color3.new(1,1,1)
    box2.Size = UDim2.new(0, 0, 0, 0)
    box2.Parent = holder

    -- İsim
    local nameLabel = Instance.new("TextLabel")
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.SourceSansBold
    nameLabel.TextColor3 = Color3.new(1,1,1)
    nameLabel.Parent = holder

    -- Mesafe
    local distLabel = Instance.new("TextLabel")
    distLabel.BackgroundTransparency = 1
    distLabel.TextScaled = true
    distLabel.Font = Enum.Font.SourceSans
    distLabel.TextColor3 = Color3.new(1,1,1)
    distLabel.Parent = holder

    -- Can barı (iki çubuk)
    local healthBg = Instance.new("Frame")
    healthBg.BackgroundColor3 = Color3.new(0,0,0)
    healthBg.BorderSizePixel = 0
    healthBg.Size = UDim2.new(0, 0, 0, 4)
    healthBg.Parent = holder
    local healthBar = Instance.new("Frame")
    healthBar.BackgroundColor3 = Color3.new(0,1,0)
    healthBar.BorderSizePixel = 0
    healthBar.Size = UDim2.new(0, 0, 0, 4)
    healthBar.Parent = holder

    -- Çizgi (Tracer) - Uzun ince bir Frame ile
    local tracer = Instance.new("Frame")
    tracer.BorderSizePixel = 0
    tracer.BackgroundColor3 = Color3.new(1,1,1)
    tracer.AnchorPoint = Vector2.new(0.5, 0.5)
    tracer.Parent = holder

    -- İskelet çizgileri (dört ana hat: kafa-göğüs, göğüs-sağkol, göğüs-solkol, göğüs-bacak)
    local skeletonLines = {}
    for i=1,4 do
        local line = Instance.new("Frame")
        line.BorderSizePixel = 0
        line.BackgroundColor3 = Color3.new(1,1,1)
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Parent = holder
        table.insert(skeletonLines, line)
    end

    -- Oyuncu verisi saklama
    return {
        Holder = holder,
        Box = box,
        Box2 = box2,
        NameLabel = nameLabel,
        DistLabel = distLabel,
        HealthBg = healthBg,
        HealthBar = healthBar,
        Tracer = tracer,
        SkeletonLines = skeletonLines
    }
end

local espPlayerData = {}

-- Güncelleme döngüsü
local function UpdateESP()
    if not ESP.Enabled then
        for _, data in pairs(espPlayerData) do
            if data.Holder then data.Holder:Destroy() end
        end
        espPlayerData = {}
        return
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then
            if espPlayerData[player] then
                espPlayerData[player].Holder:Destroy()
                espPlayerData[player] = nil
            end
            continue
        end
        local root = char.HumanoidRootPart
        local head = char:FindFirstChild("Head")
        local humanoid = char:FindFirstChild("Humanoid")
        if not humanoid then continue end

        -- ESP verisi yoksa oluştur
        if not espPlayerData[player] then
            espPlayerData[player] = CreateESPForPlayer(player)
        end
        local data = espPlayerData[player]

        -- Ekran pozisyonu hesapla
        local rootScreenPos, rootOnScreen = Camera:WorldToViewportPoint(root.Position)
        local headScreenPos = head and Camera:WorldToViewportPoint(head.Position) or rootScreenPos + Vector2.new(0, -2)
        local footScreenPos = rootScreenPos + Vector2.new(0, 2) -- yaklaşık

        -- Görünürlük kontrolü (raycast)
        local visible = false
        if rootOnScreen then
            local ray = Ray.new(Camera.CFrame.Position, (root.Position - Camera.CFrame.Position).Unit * 1000)
            local hit, pos = workspace:FindPartOnRayWithIgnoreList(ray, {char})
            if hit and hit:IsDescendantOf(char) then
                visible = true
            end
        end

        local boxColor = visible and ESP.VisibleColor or ESP.HiddenColor
        local boxSize = Vector2.new(2000 / rootScreenPos.Z, 4000 / rootScreenPos.Z) * 0.5 -- kabaca
        local headY = headScreenPos.Y - boxSize.Y/2
        local boxX = rootScreenPos.X - boxSize.X/2

        -- Kutu güncelle
        if ESP.Boxes then
            data.Box.Size = UDim2.new(0, boxSize.X, 0, boxSize.Y)
            data.Box.Position = UDim2.new(0, boxX, 0, headY)
            data.Box.BackgroundColor3 = boxColor
            data.Box.Visible = true
            data.Box2.Size = data.Box.Size
            data.Box2.Position = data.Box.Position
            data.Box2.BorderColor3 = boxColor
            data.Box2.Visible = true
        else
            data.Box.Visible = false
            data.Box2.Visible = false
        end

        -- İsim
        if ESP.Names then
            data.NameLabel.Position = UDim2.new(0, rootScreenPos.X, 0, headY - 18)
            data.NameLabel.Size = UDim2.new(0, 100, 0, 16)
            data.NameLabel.Text = player.Name
            data.NameLabel.Visible = true
        else
            data.NameLabel.Visible = false
        end

        -- Mesafe
        if ESP.Distance then
            local dist = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and
                         (LocalPlayer.Character.HumanoidRootPart.Position - root.Position).Magnitude) or 0
            data.DistLabel.Position = UDim2.new(0, rootScreenPos.X, 0, headY - 34)
            data.DistLabel.Size = UDim2.new(0, 100, 0, 16)
            data.DistLabel.Text = string.format("%.0f m", dist)
            data.DistLabel.Visible = true
        else
            data.DistLabel.Visible = false
        end

        -- Can barı
        if ESP.Health then
            local health = humanoid.Health / humanoid.MaxHealth
            local barY = footScreenPos.Y + 2
            data.HealthBg.Size = UDim2.new(0, boxSize.X, 0, 4)
            data.HealthBg.Position = UDim2.new(0, boxX, 0, barY)
            data.HealthBar.Size = UDim2.new(0, boxSize.X * health, 0, 4)
            data.HealthBar.Position = UDim2.new(0, boxX, 0, barY)
            data.HealthBar.BackgroundColor3 = Color3.new(1 - health, health, 0)
            data.HealthBg.Visible = true
            data.HealthBar.Visible = true
        else
            data.HealthBg.Visible = false
            data.HealthBar.Visible = false
        end

        -- Çizgi
        if ESP.Tracers then
            local screenCenter = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
            local tracerMid = (screenCenter + rootScreenPos) / 2
            local tracerLength = (screenCenter - rootScreenPos).Magnitude
            local tracerAngle = math.deg(math.atan2(screenCenter.Y - rootScreenPos.Y, screenCenter.X - rootScreenPos.X))
            data.Tracer.Size = UDim2.new(0, 2, 0, tracerLength)
            data.Tracer.Position = UDim2.new(0, tracerMid.X, 0, tracerMid.Y)
            data.Tracer.Rotation = tracerAngle
            data.Tracer.BackgroundColor3 = boxColor
            data.Tracer.Visible = true
        else
            data.Tracer.Visible = false
        end

        -- İskelet (basit çubuk adam)
        if ESP.Skeleton and head and char:FindFirstChild("UpperTorso") and char:FindFirstChild("LowerTorso") then
            local upperTorso = char.UpperTorso
            local lowerTorso = char.LowerTorso
            local leftArm = char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("LeftHand")
            local rightArm = char:FindFirstChild("RightUpperArm") or char:FindFirstChild("RightHand")
            local leftLeg = char:FindFirstChild("LeftUpperLeg")
            local rightLeg = char:FindFirstChild("RightUpperLeg")

            local function drawLine(p1, p2, lineFrame)
                local sc1, on1 = Camera:WorldToViewportPoint(p1)
                local sc2, on2 = Camera:WorldToViewportPoint(p2)
                if on1 and on2 then
                    local mid = (sc1 + sc2) / 2
                    local length = (sc1 - sc2).Magnitude
                    local angle = math.deg(math.atan2(sc1.Y - sc2.Y, sc1.X - sc2.X))
                    lineFrame.Size = UDim2.new(0, 2, 0, length)
                    lineFrame.Position = UDim2.new(0, mid.X, 0, mid.Y)
                    lineFrame.Rotation = angle
                    lineFrame.Visible = true
                else
                    lineFrame.Visible = false
                end
            end

            drawLine(head.Position, upperTorso.Position, data.SkeletonLines[1])
            if leftArm then
                drawLine(upperTorso.Position, leftArm.Position, data.SkeletonLines[2])
            else
                data.SkeletonLines[2].Visible = false
            end
            if rightArm then
                drawLine(upperTorso.Position, rightArm.Position, data.SkeletonLines[3])
            else
                data.SkeletonLines[3].Visible = false
            end
            if leftLeg then
                drawLine(lowerTorso.Position, leftLeg.Position, data.SkeletonLines[4])
            else
                data.SkeletonLines[4].Visible = false
            end
        else
            for _, line in ipairs(data.SkeletonLines) do
                line.Visible = false
            end
        end
    end
end

-- Memory özellikleri uygulama
local function ApplyMovementHacks()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end

    -- Hız
    if Memory.Speed then
        hum.WalkSpeed = 16 * Memory.SpeedMultiplier
    else
        hum.WalkSpeed = 16
    end

    -- Sonsuz zıplama
    if Memory.InfiniteJump then
        if not hum:GetAttribute("InfiniteJumpHooked") then
            local oldJump = hum.Jump
            hum.Jump = function(self)
                if Memory.InfiniteJump and self == hum then
                    self.JumpPower = Memory.JumpPower
                    return true
                end
                return oldJump(self)
            end
            hum:SetAttribute("InfiniteJumpHooked", true)
        end
    else
        if hum:GetAttribute("InfiniteJumpHooked") then
            -- Geri alma mümkün değil, sadece JumpPower'ı sıfırlayalım
            hum.JumpPower = 0
            hum:SetAttribute("InfiniteJumpHooked", false)
        end
    end

    -- Uçma
    if Memory.Fly then
        if not root:FindFirstChild("FlyBodyGyro") then
            local gyro = Instance.new("BodyGyro")
            gyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            gyro.CFrame = root.CFrame
            gyro.Parent = root
            gyro.Name = "FlyBodyGyro"
            local velocity = Instance.new("BodyVelocity")
            velocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            velocity.Velocity = Vector3.new()
            velocity.Parent = root
            velocity.Name = "FlyBodyVelocity"
            hum.PlatformStand = true
        end
        local gyro = root:FindFirstChild("FlyBodyGyro")
        local vel = root:FindFirstChild("FlyBodyVelocity")
        if gyro and vel then
            gyro.CFrame = Camera.CFrame
            local moveDir = Vector3.new()
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir -= Vector3.new(0,1,0) end
            vel.Velocity = moveDir * Memory.FlySpeed
        end
    else
        if root and root:FindFirstChild("FlyBodyGyro") then
            root.FlyBodyGyro:Destroy()
            root.FlyBodyVelocity:Destroy()
            hum.PlatformStand = false
        end
    end

    -- NoClip
    if Memory.NoClip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    else
        -- NoClip kapandığında çarpışmayı geri açma (isteğe bağlı)
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- Aimbot fonksiyonu
local function ApplyAimbot()
    if not Aimbot.Enabled or not Aimbot.ActiveButtonHeld then return end
    local closestDist = Aimbot.FOV
    local closestPart = nil
    local camPos = Camera.CFrame.Position
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if Aimbot.TeamCheck and player.Team == LocalPlayer.Team then continue end
        local char = player.Character
        if not char then continue end
        local aimPart = char:FindFirstChild(Aimbot.AimPart) or char:FindFirstChild("HumanoidRootPart")
        if not aimPart then continue end
        local screenPos, onScreen = Camera:WorldToViewportPoint(aimPart.Position)
        if not onScreen then continue end
        local mousePos = UserInputService:GetMouseLocation()
        local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
        if dist < closestDist then
            -- Görünürlük kontrolü yap (duvar arkasına kitlenme)
            local ray = Ray.new(camPos, (aimPart.Position - camPos).Unit * 500)
            local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
            if hit and hit:IsDescendantOf(char) then
                closestDist = dist
                closestPart = aimPart
            end
        end
    end
    if closestPart then
        local targetScreen = Camera:WorldToViewportPoint(closestPart.Position)
        local moveVec = targetScreen - UserInputService:GetMouseLocation()
        if Aimbot.Smoothness <= 1 then
            mousemoverel(moveVec.X, moveVec.Y)
        else
            mousemoverel(moveVec.X / Aimbot.Smoothness, moveVec.Y / Aimbot.Smoothness)
        end
    end
end

-- Ana döngü
RunService.RenderStepped:Connect(function()
    UpdateESP()
    ApplyMovementHacks()
    ApplyAimbot()
end)

-- Menü sürüklenebilir yap
local guiDragging = false
local dragStartPos = nil
local frameStartPos = nil
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        guiDragging = true
        dragStartPos = input.Position
        frameStartPos = MainFrame.Position
    end
end)
MainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        guiDragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if guiDragging and input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStartPos
        MainFrame.Position = UDim2.new(frameStartPos.X.Scale, frameStartPos.X.Offset + delta.X,
                                       frameStartPos.Y.Scale, frameStartPos.Y.Offset + delta.Y)
    end
end)
```
