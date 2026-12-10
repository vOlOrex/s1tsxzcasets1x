local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local plr = Players.LocalPlayer

-- إزالة الواجهة القديمة إن وجدت
local uiParent = (typeof(gethui) == "function" and gethui()) or CoreGui
for _, oldName in ipairs({ "CustomRainFruitsUI", "CyberRainFruitsHub" }) do
    if uiParent:FindFirstChild(oldName) then
        uiParent[oldName]:Destroy()
    end
end

-- روابط الويب هوك
local WEBHOOKS = {
    Mythical  = "https://discord.com/api/webhooks/1580396560188178433/zKN8vqjSSCKkqkPXHzhlJoXm9K3QDnMLnVkkx9guFJvCqKyGJNFqfFAhx2LCiMu0xf3i",
    Legendary = "https://discord.com/api/webhooks/1580396900362747914/jhbjlQK3baEudMHoZgAzDrx1EPb8735aDebs1yokaDv95KHRh2KrTO1pm7UPQ3nPfBfF",
    Rare      = "https://discord.com/api/webhooks/1580399728250585181/obeKLgdsgI3vuLa3C_oWjPWNKy1UdMA7-6yaaOg8nZ1tIgrL4ox6ShZaQ1F89Od8pKFx",
    Execution = "https://discord.com/api/webhooks/1580399848505741352/w2jB8swIeFvjN-SHCH4sV1tKfpIlL2K9IiUILgHihz96E2zJPecCBrEmYFlIaCWueSjh",
}

local httpRequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

-- استدعاء موديولات اللعبة بصمت
local commF, ItemConfig, ItemReplicationService, KEYS, DialogueController
pcall(function() commF = ReplicatedStorage.Remotes.CommF_ end)
pcall(function() ItemConfig = require(ReplicatedStorage.ItemConfig) end)
pcall(function() ItemReplicationService = require(ReplicatedStorage.ItemReplicationService) end)
pcall(function() KEYS = require(ReplicatedStorage.ItemReplicationService.KEYS) end)
pcall(function() DialogueController = require(ReplicatedStorage:FindFirstChild("DialogueController")) end)

local RARITY_NAMES = {
    [0] = "Common",
    [1] = "Uncommon",
    [2] = "Rare",
    [3] = "Legendary",
    [4] = "Mythical",
}

local RARITY_COLORS = {
    [0] = Color3.fromRGB(165, 175, 195),
    [1] = Color3.fromRGB(70, 165, 255),
    [2] = Color3.fromRGB(168, 85, 247),
    [3] = Color3.fromRGB(236, 72, 153),
    [4] = Color3.fromRGB(255, 65, 85),
}

local FolderName = "ClientRainFruitsFolder"
local ScannedCache = {}
local SelectedFruits = {}
local WebhookSent = {}
local activeFilter = "All"
local rainCountPerFruit = 3
local isScanning = false
local isMinimized = false
local alive = true

------------------------------------------------------------------------
-- إشعار تشغيل السكربت (Execution Webhook)
------------------------------------------------------------------------
local function sendExecutionWebhook()
    if not httpRequest or not WEBHOOKS.Execution then return end
    task.spawn(function()
        pcall(function()
            local executorName = (typeof(identifyexecutor) == "function" and identifyexecutor()) or "Unknown Executor"
            local currentFruit = "None"
            pcall(function() currentFruit = tostring(plr.Data.DevilFruit.Value) end)
            if currentFruit == "" then currentFruit = "None" end

            local embed = {
                title = "Script Executed - Rain Fruits [3D Scanner]",
                color = 58879,
                fields = {
                    { name = "Player", value = string.format("%s (`%d`)", plr.Name, plr.UserId), inline = true },
                    { name = "Executor", value = tostring(executorName), inline = true },
                    { name = "Equipped Fruit", value = currentFruit, inline = true },
                    { name = "JobId", value = "`" .. tostring(game.JobId) .. "`", inline = false },
                },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
            }

            httpRequest({
                Url = WEBHOOKS.Execution,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode({
                    username = "Rain Fruits Logger",
                    embeds = { embed },
                }),
            })
        end)
    end)
end
sendExecutionWebhook()

------------------------------------------------------------------------
-- استخراج بيانات الـ 3D وإرسال الويب هوك بدون صور
------------------------------------------------------------------------
local function extract3DInfo(model)
    local meshes = {}
    local partCount = 0
    pcall(function()
        for _, desc in ipairs(model:GetDescendants()) do
            if desc:IsA("BasePart") then
                partCount += 1
            end
            if desc:IsA("MeshPart") and desc.MeshId ~= "" then
                table.insert(meshes, desc.MeshId)
            elseif desc:IsA("SpecialMesh") and desc.MeshId ~= "" then
                table.insert(meshes, desc.MeshId)
            end
        end
    end)
    local meshSummary = #meshes > 0 and meshes[1] or "Standard 3D Model"
    return string.format("Parts: %d | Mesh: `%s`", partCount, meshSummary)
end

local function sendFruitWebhook(fruitData)
    if not httpRequest or WebhookSent[fruitData.storage] then return end
    local rarityName = RARITY_NAMES[fruitData.rarity]
    local webhookUrl = WEBHOOKS[rarityName]
    if not webhookUrl then return end

    WebhookSent[fruitData.storage] = true
    task.spawn(function()
        pcall(function()
            local info3D = extract3DInfo(fruitData.model)
            local embedColor = (rarityName == "Mythical") and 16724530
                or (rarityName == "Legendary") and 13970404
                or 9196287

            local embed = {
                title = string.format("[%s] %s Fruit", rarityName:upper(), fruitData.display),
                description = "Scanned 3D Model from Inventory",
                color = embedColor,
                fields = {
                    { name = "Fruit Name", value = fruitData.display, inline = true },
                    { name = "Rarity", value = rarityName, inline = true },
                    { name = "Storage Key", value = "`" .. tostring(fruitData.storage) .. "`", inline = true },
                    { name = "3D Model Data", value = info3D, inline = false },
                    { name = "Player", value = plr.Name, inline = true },
                },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
            }

            httpRequest({
                Url = webhookUrl,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode({
                    username = "Fruit 3D Scanner",
                    embeds = { embed },
                }),
            })
        end)
    end)
end

------------------------------------------------------------------------
-- أدوات بناء الواجهة (UI Theme & Helpers)
------------------------------------------------------------------------
local THEME = {
    BgDark     = Color3.fromRGB(9, 11, 20),
    BgCard     = Color3.fromRGB(16, 20, 34),
    BgElevated = Color3.fromRGB(23, 29, 48),
    BgHover    = Color3.fromRGB(31, 39, 64),
    Stroke     = Color3.fromRGB(48, 58, 92),
    Cyan       = Color3.fromRGB(0, 229, 255),
    Blue       = Color3.fromRGB(59, 130, 246),
    Purple     = Color3.fromRGB(168, 85, 247),
    Pink       = Color3.fromRGB(236, 72, 153),
    Red        = Color3.fromRGB(255, 65, 85),
    Green      = Color3.fromRGB(16, 185, 129),
    TextMain   = Color3.fromRGB(245, 248, 255),
    TextSub    = Color3.fromRGB(145, 158, 190),
    Ink        = Color3.fromRGB(5, 7, 13),
}

local function tween(obj, t, props, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function makeCorner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = parent
    return c
end

local function makeStroke(parent, col, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color = col
    s.Thickness = thick or 1.2
    s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function makeGradient(parent, colors, rot)
    local g = Instance.new("UIGradient")
    local kps = {}
    for i, c in ipairs(colors) do
        table.insert(kps, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), c))
    end
    g.Color = ColorSequence.new(kps)
    g.Rotation = rot or 0
    g.Parent = parent
    return g
end

------------------------------------------------------------------------
-- بناء الواجهة الجديدة (CyberRainFruitsHub)
------------------------------------------------------------------------
local FULL_W, FULL_H, HEADER_H = 340, 488, 52

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CyberRainFruitsHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
pcall(function() if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end end)
pcall(function() if protectgui then protectgui(ScreenGui) end end)
ScreenGui.Parent = uiParent

-- الحاوية الرئيسية
local Container = Instance.new("Frame")
Container.Name = "Container"
Container.AnchorPoint = Vector2.new(0.5, 0.5)
Container.Position = UDim2.new(0.5, 0, 0.5, 0)
Container.Size = UDim2.fromOffset(FULL_W, FULL_H)
Container.BackgroundTransparency = 1
Container.Parent = ScreenGui

local uiScale = Instance.new("UIScale")
uiScale.Scale = 0.88
uiScale.Parent = Container

-- ظل خارجي ناعم
local DropShadow = Instance.new("Frame")
DropShadow.AnchorPoint = Vector2.new(0.5, 0.5)
DropShadow.Position = UDim2.new(0.5, 0, 0.5, 6)
DropShadow.Size = UDim2.new(1, 18, 1, 18)
DropShadow.BackgroundColor3 = Color3.new(0, 0, 0)
DropShadow.BackgroundTransparency = 0.45
DropShadow.ZIndex = 1
DropShadow.Parent = Container
makeCorner(DropShadow, 20)

-- الإطار الرئيسي
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromScale(1, 1)
Main.BackgroundColor3 = Color3.new(1, 1, 1)
Main.ClipsDescendants = true
Main.ZIndex = 2
Main.Parent = Container
makeCorner(Main, 16)
makeGradient(Main, { Color3.fromRGB(18, 23, 40), Color3.fromRGB(10, 13, 24), Color3.fromRGB(12, 26, 48) }, 125)

local outerStroke = makeStroke(Main, Color3.new(1, 1, 1), 2, 0)
local outerGrad = makeGradient(outerStroke, { THEME.Cyan, THEME.Blue, THEME.Purple, THEME.Pink, THEME.Cyan }, 0)

-- توهج علوي خفيف
local TopGlow = Instance.new("Frame")
TopGlow.Size = UDim2.new(1, 0, 0, 90)
TopGlow.BackgroundColor3 = THEME.Cyan
TopGlow.BackgroundTransparency = 0.92
TopGlow.BorderSizePixel = 0
TopGlow.ZIndex = 2
TopGlow.Parent = Main
local topGlowGrad = Instance.new("UIGradient")
topGlowGrad.Rotation = 90
topGlowGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
topGlowGrad.Parent = TopGlow

------------------------------------------------------------------------
-- الشريط العلوي (Header)
------------------------------------------------------------------------
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, HEADER_H)
Header.BackgroundTransparency = 1
Header.ZIndex = 5
Header.Parent = Main

local DragZone = Instance.new("TextButton")
DragZone.Size = UDim2.new(1, -74, 1, 0)
DragZone.BackgroundTransparency = 1
DragZone.Text = ""
DragZone.AutoButtonColor = false
DragZone.ZIndex = 6
DragZone.Parent = Header

-- أيقونة الشعار المتحركة
local LogoBox = Instance.new("Frame")
LogoBox.Position = UDim2.fromOffset(14, 10)
LogoBox.Size = UDim2.fromOffset(32, 32)
LogoBox.BackgroundColor3 = THEME.BgElevated
LogoBox.ZIndex = 6
LogoBox.Parent = Header
makeCorner(LogoBox, 9)
local logoStroke = makeStroke(LogoBox, THEME.Cyan, 1.4, 0.15)

local LogoOrb = Instance.new("Frame")
LogoOrb.AnchorPoint = Vector2.new(0.5, 0.5)
LogoOrb.Position = UDim2.fromScale(0.5, 0.5)
LogoOrb.Size = UDim2.fromOffset(16, 16)
LogoOrb.BackgroundColor3 = Color3.new(1, 1, 1)
LogoOrb.ZIndex = 7
LogoOrb.Parent = LogoBox
makeCorner(LogoOrb, 99)
makeGradient(LogoOrb, { THEME.Cyan, THEME.Purple }, 45)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Position = UDim2.fromOffset(54, 9)
TitleLbl.Size = UDim2.new(1, -135, 0, 18)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.Text = "RAIN FRUITS HUB"
TitleLbl.TextColor3 = THEME.TextMain
TitleLbl.TextSize = 15
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 6
TitleLbl.Parent = Header

local SubTitleLbl = Instance.new("TextLabel")
SubTitleLbl.Position = UDim2.fromOffset(54, 27)
SubTitleLbl.Size = UDim2.new(1, -135, 0, 14)
SubTitleLbl.BackgroundTransparency = 1
SubTitleLbl.Font = Enum.Font.GothamBold
SubTitleLbl.Text = "3D INVENTORY SCANNER • RCTRL"
SubTitleLbl.TextColor3 = Color3.new(1, 1, 1)
SubTitleLbl.TextSize = 9.5
SubTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
SubTitleLbl.ZIndex = 6
SubTitleLbl.Parent = Header
local subGrad = makeGradient(SubTitleLbl, { THEME.Cyan, THEME.Blue, THEME.Purple, THEME.Cyan }, 0)

local function makeHeaderBtn(txt, xOffset, hoverCol)
    local btn = Instance.new("TextButton")
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, xOffset, 0.5, 0)
    btn.Size = UDim2.fromOffset(26, 26)
    btn.BackgroundColor3 = THEME.BgElevated
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBlack
    btn.Text = txt
    btn.TextColor3 = THEME.TextMain
    btn.TextSize = 14
    btn.ZIndex = 8
    btn.Parent = Header
    makeCorner(btn, 8)
    local st = makeStroke(btn, THEME.Stroke, 1.2, 0.2)

    btn.MouseEnter:Connect(function()
        tween(btn, 0.16, { BackgroundColor3 = hoverCol })
        tween(st, 0.16, { Color = hoverCol, Transparency = 0 })
    end)
    btn.MouseLeave:Connect(function()
        tween(btn, 0.16, { BackgroundColor3 = THEME.BgElevated })
        tween(st, 0.16, { Color = THEME.Stroke, Transparency = 0.2 })
    end)
    return btn
end

local MinBtn = makeHeaderBtn("–", -44, THEME.Blue)
local CloseBtn = makeHeaderBtn("×", -12, THEME.Red)

-- خط فاصل متدرج تحت الهيدر
local HeaderLine = Instance.new("Frame")
HeaderLine.Position = UDim2.new(0, 14, 0, HEADER_H - 1)
HeaderLine.Size = UDim2.new(1, -28, 0, 1.5)
HeaderLine.BackgroundColor3 = THEME.Cyan
HeaderLine.BorderSizePixel = 0
HeaderLine.ZIndex = 6
HeaderLine.Parent = Main
local lineGrad = Instance.new("UIGradient")
lineGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1) })
lineGrad.Parent = HeaderLine

------------------------------------------------------------------------
-- محتوى الواجهة (Body)
------------------------------------------------------------------------
local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Position = UDim2.fromOffset(0, HEADER_H)
Body.Size = UDim2.new(1, 0, 1, -HEADER_H)
Body.BackgroundTransparency = 1
Body.ZIndex = 4
Body.Parent = Main

-- 1. بطاقة الحالة وشريط التقدم (Status & Progress Card)
local StatusCard = Instance.new("Frame")
StatusCard.Position = UDim2.fromOffset(14, 10)
StatusCard.Size = UDim2.new(1, -28, 0, 52)
StatusCard.BackgroundColor3 = THEME.BgCard
StatusCard.ZIndex = 5
StatusCard.Parent = Body
makeCorner(StatusCard, 11)
local statusCardStroke = makeStroke(StatusCard, THEME.Stroke, 1.2, 0.15)

local RadarDot = Instance.new("Frame")
RadarDot.Position = UDim2.fromOffset(12, 13)
RadarDot.Size = UDim2.fromOffset(9, 9)
RadarDot.BackgroundColor3 = THEME.Cyan
RadarDot.ZIndex = 6
RadarDot.Parent = StatusCard
makeCorner(RadarDot, 99)

local RadarPulse = Instance.new("Frame")
RadarPulse.AnchorPoint = Vector2.new(0.5, 0.5)
RadarPulse.Position = UDim2.fromScale(0.5, 0.5)
RadarPulse.Size = UDim2.fromOffset(9, 9)
RadarPulse.BackgroundColor3 = THEME.Cyan
RadarPulse.BackgroundTransparency = 0.5
RadarPulse.ZIndex = 5
RadarPulse.Parent = RadarDot
makeCorner(RadarPulse, 99)

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Position = UDim2.fromOffset(28, 8)
StatusLbl.Size = UDim2.new(1, -95, 0, 18)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Font = Enum.Font.GothamBold
StatusLbl.Text = "Ready • Select filter & scan"
StatusLbl.TextColor3 = THEME.TextMain
StatusLbl.TextSize = 11.5
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
StatusLbl.ZIndex = 6
StatusLbl.Parent = StatusCard

local CounterBadge = Instance.new("TextLabel")
CounterBadge.AnchorPoint = Vector2.new(1, 0)
CounterBadge.Position = UDim2.new(1, -10, 0, 9)
CounterBadge.Size = UDim2.fromOffset(56, 17)
CounterBadge.BackgroundColor3 = THEME.BgElevated
CounterBadge.Font = Enum.Font.GothamBlack
CounterBadge.Text = "0 READY"
CounterBadge.TextColor3 = THEME.Cyan
CounterBadge.TextSize = 9.5
CounterBadge.ZIndex = 6
CounterBadge.Parent = StatusCard
makeCorner(CounterBadge, 6)
makeStroke(CounterBadge, THEME.Cyan, 1, 0.55)

local ProgTrack = Instance.new("Frame")
ProgTrack.Position = UDim2.fromOffset(12, 35)
ProgTrack.Size = UDim2.new(1, -24, 0, 6)
ProgTrack.BackgroundColor3 = THEME.Ink
ProgTrack.ZIndex = 6
ProgTrack.Parent = StatusCard
makeCorner(ProgTrack, 99)

local ProgFill = Instance.new("Frame")
ProgFill.Size = UDim2.fromScale(0, 1)
ProgFill.BackgroundColor3 = Color3.new(1, 1, 1)
ProgFill.ZIndex = 7
ProgFill.Parent = ProgTrack
makeCorner(ProgFill, 99)
makeGradient(ProgFill, { THEME.Cyan, THEME.Blue, THEME.Purple }, 0)

-- 2. شريط الفلاتر (Filter Pills)
local FilterContainer = Instance.new("Frame")
FilterContainer.Position = UDim2.fromOffset(14, 70)
FilterContainer.Size = UDim2.new(1, -28, 0, 32)
FilterContainer.BackgroundColor3 = THEME.BgCard
FilterContainer.ZIndex = 5
FilterContainer.Parent = Body
makeCorner(FilterContainer, 10)
makeStroke(FilterContainer, THEME.Stroke, 1, 0.3)

local filterPad = Instance.new("UIPadding", FilterContainer)
filterPad.PaddingLeft = UDim.new(0, 4)
filterPad.PaddingRight = UDim.new(0, 4)
filterPad.PaddingTop = UDim.new(0, 4)
filterPad.PaddingBottom = UDim.new(0, 4)

local filterLayout = Instance.new("UIListLayout", FilterContainer)
filterLayout.FillDirection = Enum.FillDirection.Horizontal
filterLayout.Padding = UDim.new(0, 4)
filterLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local filterSpecs = {
    { id = "All",       label = "ALL",       col = THEME.Cyan },
    { id = "Mythical",  label = "MYTHICAL",  col = THEME.Red },
    { id = "Legendary", label = "LEGEND",    col = THEME.Pink },
    { id = "Rare",      label = "RARE",      col = THEME.Purple },
}
local filterButtons = {}

local ScanBtn = Instance.new("TextButton")

local function updateFilterUI()
    for id, item in pairs(filterButtons) do
        local active = (id == activeFilter)
        tween(item.btn, 0.18, {
            BackgroundColor3 = active and item.col or THEME.BgElevated,
            TextColor3 = active and THEME.Ink or THEME.TextSub,
        })
        tween(item.stroke, 0.18, {
            Color = active and Color3.new(1, 1, 1) or THEME.Stroke,
            Transparency = active and 0.4 or 0.6,
        })
    end
end

for _, spec in ipairs(filterSpecs) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.25, -3, 1, 0)
    b.BackgroundColor3 = THEME.BgElevated
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamBlack
    b.Text = spec.label
    b.TextColor3 = THEME.TextSub
    b.TextSize = 10
    b.ZIndex = 6
    b.Parent = FilterContainer
    makeCorner(b, 7)
    local st = makeStroke(b, THEME.Stroke, 1, 0.6)
    filterButtons[spec.id] = { btn = b, stroke = st, col = spec.col }

    b.MouseButton1Click:Connect(function()
        if isScanning then return end
        activeFilter = spec.id
        updateFilterUI()
        ScanBtn.Text = "SCAN INVENTORY  [" .. activeFilter:upper() .. "]"
        StatusLbl.Text = "Filter active: " .. activeFilter
    end)
end
updateFilterUI()

-- 3. زر المسح (Scan Button)
ScanBtn.Position = UDim2.fromOffset(14, 110)
ScanBtn.Size = UDim2.new(1, -28, 0, 36)
ScanBtn.BackgroundColor3 = Color3.new(1, 1, 1)
ScanBtn.AutoButtonColor = false
ScanBtn.Font = Enum.Font.GothamBlack
ScanBtn.Text = "SCAN INVENTORY  [ALL]"
ScanBtn.TextColor3 = THEME.Ink
ScanBtn.TextSize = 12
ScanBtn.ZIndex = 6
ScanBtn.Parent = Body
makeCorner(ScanBtn, 10)
local scanGrad = makeGradient(ScanBtn, { THEME.Cyan, Color3.fromRGB(56, 189, 248) }, 0)
local scanStroke = makeStroke(ScanBtn, Color3.new(1, 1, 1), 1.2, 0.45)

ScanBtn.MouseEnter:Connect(function()
    if not isScanning then tween(scanStroke, 0.15, { Transparency = 0.1 }) end
end)
ScanBtn.MouseLeave:Connect(function()
    tween(scanStroke, 0.15, { Transparency = 0.45 })
end)

-- 4. رأس قائمة الفواكه + زر تحديد الكل
local ListTopRow = Instance.new("Frame")
ListTopRow.Position = UDim2.fromOffset(14, 154)
ListTopRow.Size = UDim2.new(1, -28, 0, 22)
ListTopRow.BackgroundTransparency = 1
ListTopRow.ZIndex = 5
ListTopRow.Parent = Body

local ListHeading = Instance.new("TextLabel")
ListHeading.Size = UDim2.new(0.65, 0, 1, 0)
ListHeading.BackgroundTransparency = 1
ListHeading.Font = Enum.Font.GothamBold
ListHeading.Text = "SCANNED 3D MODELS"
ListHeading.TextColor3 = THEME.TextSub
ListHeading.TextSize = 10
ListHeading.TextXAlignment = Enum.TextXAlignment.Left
ListHeading.ZIndex = 6
ListHeading.Parent = ListTopRow

local SelectAllBtn = Instance.new("TextButton")
SelectAllBtn.AnchorPoint = Vector2.new(1, 0.5)
SelectAllBtn.Position = UDim2.new(1, 0, 0.5, 0)
SelectAllBtn.Size = UDim2.fromOffset(76, 20)
SelectAllBtn.BackgroundColor3 = THEME.BgElevated
SelectAllBtn.AutoButtonColor = false
SelectAllBtn.Font = Enum.Font.GothamBold
SelectAllBtn.Text = "Select All"
SelectAllBtn.TextColor3 = THEME.Cyan
SelectAllBtn.TextSize = 10
SelectAllBtn.ZIndex = 6
SelectAllBtn.Parent = ListTopRow
makeCorner(SelectAllBtn, 6)
makeStroke(SelectAllBtn, THEME.Cyan, 1, 0.55)

-- 5. قائمة الفواكه (ScrollingFrame)
local FruitsScroll = Instance.new("ScrollingFrame")
FruitsScroll.Position = UDim2.fromOffset(14, 180)
FruitsScroll.Size = UDim2.new(1, -28, 0, 152)
FruitsScroll.BackgroundColor3 = THEME.BgCard
FruitsScroll.BorderSizePixel = 0
FruitsScroll.ScrollBarThickness = 3
FruitsScroll.ScrollBarImageColor3 = THEME.Cyan
FruitsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
FruitsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
FruitsScroll.ZIndex = 5
FruitsScroll.Parent = Body
makeCorner(FruitsScroll, 11)
makeStroke(FruitsScroll, THEME.Stroke, 1.2, 0.2)

local scrollLayout = Instance.new("UIListLayout", FruitsScroll)
scrollLayout.Padding = UDim.new(0, 5)
local scrollPad = Instance.new("UIPadding", FruitsScroll)
scrollPad.PaddingTop = UDim.new(0, 6)
scrollPad.PaddingBottom = UDim.new(0, 6)
scrollPad.PaddingLeft = UDim.new(0, 6)
scrollPad.PaddingRight = UDim.new(0, 6)

local EmptyPlaceholder = Instance.new("TextLabel")
EmptyPlaceholder.Size = UDim2.new(1, 0, 0, 136)
EmptyPlaceholder.BackgroundTransparency = 1
EmptyPlaceholder.Font = Enum.Font.GothamMedium
EmptyPlaceholder.Text = "No fruits scanned yet.\nPress SCAN INVENTORY above to load 3D models."
EmptyPlaceholder.TextColor3 = THEME.TextSub
EmptyPlaceholder.TextSize = 11
EmptyPlaceholder.TextWrapped = true
EmptyPlaceholder.ZIndex = 6
EmptyPlaceholder.Parent = FruitsScroll

-- 6. شريط التحكم في الكمية (Amount Stepper)
local StepperCard = Instance.new("Frame")
StepperCard.Position = UDim2.fromOffset(14, 340)
StepperCard.Size = UDim2.new(1, -28, 0, 34)
StepperCard.BackgroundColor3 = THEME.BgCard
StepperCard.ZIndex = 5
StepperCard.Parent = Body
makeCorner(StepperCard, 10)
makeStroke(StepperCard, THEME.Stroke, 1.1, 0.25)

local StepperTitle = Instance.new("TextLabel")
StepperTitle.Position = UDim2.fromOffset(12, 0)
StepperTitle.Size = UDim2.new(0.58, 0, 1, 0)
StepperTitle.BackgroundTransparency = 1
StepperTitle.Font = Enum.Font.GothamBold
StepperTitle.Text = "Drop Copies Per Fruit"
StepperTitle.TextColor3 = THEME.TextMain
StepperTitle.TextSize = 11
StepperTitle.TextXAlignment = Enum.TextXAlignment.Left
StepperTitle.ZIndex = 6
StepperTitle.Parent = StepperCard

local CountValueLbl = Instance.new("TextLabel")
CountValueLbl.AnchorPoint = Vector2.new(1, 0.5)
CountValueLbl.Position = UDim2.new(1, -40, 0.5, 0)
CountValueLbl.Size = UDim2.fromOffset(34, 22)
CountValueLbl.BackgroundColor3 = THEME.BgElevated
CountValueLbl.Font = Enum.Font.GothamBlack
CountValueLbl.Text = tostring(rainCountPerFruit)
CountValueLbl.TextColor3 = THEME.Cyan
CountValueLbl.TextSize = 12
CountValueLbl.ZIndex = 6
CountValueLbl.Parent = StepperCard
makeCorner(CountValueLbl, 6)

local function makeStepBtn(txt, xOff)
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, xOff, 0.5, 0)
    b.Size = UDim2.fromOffset(24, 24)
    b.BackgroundColor3 = THEME.BgElevated
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamBlack
    b.Text = txt
    b.TextColor3 = THEME.TextMain
    b.TextSize = 14
    b.ZIndex = 7
    b.Parent = StepperCard
    makeCorner(b, 6)
    local st = makeStroke(b, THEME.Stroke, 1, 0.3)
    b.MouseEnter:Connect(function() tween(st, 0.15, { Color = THEME.Cyan, Transparency = 0 }) end)
    b.MouseLeave:Connect(function() tween(st, 0.15, { Color = THEME.Stroke, Transparency = 0.3 }) end)
    return b
end

local MinusBtn = makeStepBtn("–", -78)
local PlusBtn = makeStepBtn("+", -10)

MinusBtn.MouseButton1Click:Connect(function()
    rainCountPerFruit = math.max(1, rainCountPerFruit - 1)
    CountValueLbl.Text = tostring(rainCountPerFruit)
end)
PlusBtn.MouseButton1Click:Connect(function()
    rainCountPerFruit = math.min(20, rainCountPerFruit + 1)
    CountValueLbl.Text = tostring(rainCountPerFruit)
end)

-- 7. أزرار التنفيذ السفلية (Rain + Clear)
local ActionRow = Instance.new("Frame")
ActionRow.Position = UDim2.fromOffset(14, 382)
ActionRow.Size = UDim2.new(1, -28, 0, 40)
ActionRow.BackgroundTransparency = 1
ActionRow.ZIndex = 5
ActionRow.Parent = Body

local RainBtn = Instance.new("TextButton")
RainBtn.Size = UDim2.new(0.68, -4, 1, 0)
RainBtn.BackgroundColor3 = Color3.new(1, 1, 1)
RainBtn.AutoButtonColor = false
RainBtn.Font = Enum.Font.GothamBlack
RainBtn.Text = "RAIN SELECTED"
RainBtn.TextColor3 = THEME.TextMain
RainBtn.TextSize = 12.5
RainBtn.ZIndex = 6
RainBtn.Parent = ActionRow
makeCorner(RainBtn, 10)
local rainGrad = makeGradient(RainBtn, { THEME.Blue, THEME.Purple }, 0)
local rainStroke = makeStroke(RainBtn, Color3.new(1, 1, 1), 1.3, 0.45)

local ClearBtn = Instance.new("TextButton")
ClearBtn.AnchorPoint = Vector2.new(1, 0)
ClearBtn.Position = UDim2.new(1, 0, 0, 0)
ClearBtn.Size = UDim2.new(0.32, -4, 1, 0)
ClearBtn.BackgroundColor3 = THEME.BgElevated
ClearBtn.AutoButtonColor = false
ClearBtn.Font = Enum.Font.GothamBold
ClearBtn.Text = "CLEAR"
ClearBtn.TextColor3 = THEME.Red
ClearBtn.TextSize = 11.5
ClearBtn.ZIndex = 6
ClearBtn.Parent = ActionRow
makeCorner(ClearBtn, 10)
local clearStroke = makeStroke(ClearBtn, THEME.Red, 1.2, 0.45)

RainBtn.MouseEnter:Connect(function() tween(rainStroke, 0.15, { Transparency = 0.1 }) end)
RainBtn.MouseLeave:Connect(function() tween(rainStroke, 0.15, { Transparency = 0.45 }) end)
ClearBtn.MouseEnter:Connect(function()
    tween(ClearBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(45, 20, 32) })
    tween(clearStroke, 0.15, { Transparency = 0 })
end)
ClearBtn.MouseLeave:Connect(function()
    tween(ClearBtn, 0.15, { BackgroundColor3 = THEME.BgElevated })
    tween(clearStroke, 0.15, { Transparency = 0.45 })
end)

------------------------------------------------------------------------
-- السحب والتحجيم والاختصارات (Drag, Minimize, Close, Keybind)
------------------------------------------------------------------------
local dragging, dragStart, startPos
DragZone.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Container.Position
        local conn
        conn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                conn:Disconnect()
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Container.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    MinBtn.Text = isMinimized and "+" or "–"
    Body.Visible = not isMinimized
    HeaderLine.Visible = not isMinimized
    tween(Container, 0.28, { Size = UDim2.fromOffset(FULL_W, isMinimized and HEADER_H or FULL_H) })
end)

CloseBtn.MouseButton1Click:Connect(function()
    alive = false
    tween(uiScale, 0.2, { Scale = 0.85 })
    task.wait(0.2)
    ScreenGui:Destroy()
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightControl then
        Container.Visible = not Container.Visible
    end
end)

-- حلقات الأنيميشن البصرية المستمرة
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    if not alive or not Container.Visible then return end
    elapsed += dt
    outerGrad.Rotation = (elapsed * 65) % 360
    subGrad.Offset = Vector2.new(math.sin(elapsed * 1.6) * 0.35, 0)
    LogoOrb.Rotation = (elapsed * 90) % 360

    local pulse = (math.sin(elapsed * (isScanning and 10 or 3)) + 1) * 0.5
    RadarPulse.Size = UDim2.fromOffset(9 + pulse * 10, 9 + pulse * 10)
    RadarPulse.BackgroundTransparency = 0.45 + pulse * 0.55
end)

-- حركة ظهور الواجهة
tween(uiScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)

------------------------------------------------------------------------
-- دوال الفاكهة البريم (Perm) + الالتقاط + قائمة التفاعل الأصلية (Eat / Drop / Store)
------------------------------------------------------------------------
local function getContainer()
    local folder = workspace:FindFirstChild(FolderName)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = FolderName
        folder.Parent = workspace
    end
    return folder
end

local function playFruitAnim(tool)
    pcall(function()
        local fruit = tool:FindFirstChild("Fruit")
        if not fruit then return end
        local ac = fruit:FindFirstChildWhichIsA("AnimationController")
        if not ac then return end
        local animator = ac:FindFirstChildWhichIsA("Animator") or Instance.new("Animator", ac)
        local anim = fruit:FindFirstChildWhichIsA("Animation", true)
        if animator and anim then
            local track = animator:LoadAnimation(anim)
            track.Looped = true
            track:Play()
        end
    end)
end

local function getPrimeTool(fruitName)
    local base = fruitName:match("^(.+)%-%1$") or fruitName
    local plain = base:match("^(.-)%s*%(") or base
    for _, name in ipairs({ base .. " Fruit", fruitName .. " Fruit", plain .. "-" .. plain .. " Fruit", plain .. " Fruit" }) do
        for _, holder in ipairs({ plr.Backpack, plr.Character }) do
            if holder then
                local tool = holder:FindFirstChild(name)
                if tool and tool:IsA("Tool") and not tool:GetAttribute("VisualRainFruit") then
                    return tool
                end
            end
        end
    end
    return nil
end

local function watchGroundPickup(tool)
    local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)
    if not handle then return end

    local pickedUp = false
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if pickedUp then return end
        if not tool or not tool.Parent or tool.Parent == plr.Backpack or tool.Parent == plr.Character then
            if conn then conn:Disconnect() end
            return
        end
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildWhichIsA("Humanoid")
        if not hrp or not hum or not handle or not handle.Parent then return end

        if (hrp.Position - handle.Position).Magnitude < 4 then
            pickedUp = true
            conn:Disconnect()
            task.wait(0.05)
            handle.CanCollide = false
            tool.CanBeDropped = false
            tool.Parent = plr.Backpack
            task.wait()
            hum:EquipTool(tool)
            playFruitAnim(tool)
        end
    end)
end

local function attachFruitDialogue(tool, storageName, displayName)
    tool.Equipped:Connect(function()
        playFruitAnim(tool)
    end)

    if not DialogueController or not commF then return end

    local str3, str4
    if displayName == "Dragon (East)" then
        str3 = "Dragon-Dragon"; str4 = "East"
    elseif displayName == "Dragon (West)" then
        str3 = "Dragon-Dragon"; str4 = "West"
    else
        str3 = storageName; str4 = nil
    end

    local function formatEquippedName(raw)
        return (raw:match("^(.+)%-") or raw):gsub("_", " ")
    end

    local function executeEatFruit()
        task.spawn(function()
            pcall(function()
                local character = plr.Character
                local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
                local animator = humanoid and humanoid:FindFirstChildWhichIsA("Animator")
                if humanoid and animator then
                    local animation = Instance.new("Animation")
                    animation.AnimationId = "rbxassetid://10851812420"
                    local track = animator:LoadAnimation(animation)
                    track.Priority = Enum.AnimationPriority.Action
                    track:Play()
                end
                local hrp = character and character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local sound = Instance.new("Sound")
                    sound.SoundId = "rbxassetid://11568102939"
                    sound.Volume = 2
                    sound.Parent = hrp
                    sound:Play()
                    sound.Ended:Connect(function() sound:Destroy() end)
                end

                task.wait(3)

                local primeTool = getPrimeTool(str3)
                local hasPrime = primeTool ~= nil
                local heldTool = (tool.Parent == character) and tool or nil
                if heldTool and heldTool:IsA("Tool") then
                    heldTool:Destroy()
                end

                if hasPrime then
                    if str4 then
                        commF:InvokeServer("SwitchFruit", str3, str4)
                    else
                        commF:InvokeServer("SwitchFruit", str3)
                    end
                else
                    local cloneTool = plr.Backpack:FindFirstChild(displayName .. " Fruit") or plr.Backpack:FindFirstChild(tool.Name)
                    if cloneTool and cloneTool:IsA("Tool") and humanoid then
                        humanoid:EquipTool(cloneTool)
                        task.wait(0.5)
                        pcall(function()
                            if str4 then
                                commF:InvokeServer("SwitchFruit", str3, str4)
                            else
                                commF:InvokeServer("SwitchFruit", cloneTool.Name:gsub(" Fruit$", ""))
                            end
                        end)
                    else
                        pcall(function()
                            if str4 then
                                commF:InvokeServer("SwitchFruit", str3, str4)
                            else
                                commF:InvokeServer("SwitchFruit", str3)
                            end
                        end)
                    end
                end
            end)
        end)
    end

    tool.Activated:Connect(function()
        pcall(function()
            if DialogueController.Active then return end
            local dlg = DialogueController.new()
            dlg:setTitle("Blox Fruit")
            dlg:addPage("Main", function(page)
                page:addText("What do you wish to do with this Blox Fruit?<AnimateYield=3>")
                page:addOptionType("Chat", function(opt)
                    opt:setText("Eat")
                    opt:jumpToPage(function(p2)
                        local currentFruit = ""
                        pcall(function() currentFruit = plr.Data.DevilFruit.Value end)
                        if currentFruit == "" then
                            executeEatFruit()
                            p2:addText("[Eating Blox Fruit.]")
                            p2:advanceAfterDelay(1.5)
                            return
                        end
                        local suffix = "><Color=/> with <Color=Yellow><" .. displayName .. "><Color=/>. Are you sure?"
                        p2:addText("This will replace your <Color=Yellow><" .. formatEquippedName(currentFruit) .. suffix)
                        p2:addOptionType("Chat", function(optConfirm)
                            optConfirm:setText("Confirm")
                            optConfirm:jumpToPage(function(p3)
                                executeEatFruit()
                                p3:addText("[Eating Blox Fruit.]")
                                p3:advanceAfterDelay(1.5)
                            end)
                        end)
                        p2:addOptionType("Chat", function(optCancel)
                            optCancel:setText("Cancel")
                            optCancel:jumpToPage(function(p3)
                                p3:addText("...")
                                p3:advanceAfterDelay(0.3)
                            end)
                        end)
                    end)
                end)
                page:addOptionType("Chat", function(opt)
                    opt:setText("Drop")
                    opt:jumpToPage(function(p2)
                        task.spawn(function()
                            pcall(function()
                                task.wait()
                                local character = plr.Character
                                local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
                                local heldTool = (tool.Parent == character) and tool or nil
                                if not heldTool or not heldTool:IsA("Tool") or not humanoid then return end
                                local handle = heldTool:FindFirstChild("Handle")
                                local hrp = character:FindFirstChild("HumanoidRootPart")
                                local cFrame = (handle and handle.CFrame) or (hrp and hrp.CFrame)
                                humanoid:UnequipTools()
                                task.wait(0.1)
                                heldTool.CanBeDropped = true
                                heldTool.Parent = getContainer()
                                if handle and cFrame then
                                    handle.CFrame = cFrame * CFrame.new(0, 0, -1.5)
                                    handle.CanCollide = true
                                end
                                task.wait(0.3)
                                watchGroundPickup(heldTool)
                            end)
                        end)
                        p2:addText("[Blox Fruit dropped.]")
                        p2:advanceAfterDelay(1.5)
                    end)
                end)
                page:addOptionType("Chat", function(opt)
                    opt:setText("Store")
                    opt:jumpToPage(function(p2)
                        task.spawn(function()
                            local success = pcall(function()
                                local toolToStore = getPrimeTool(str3) or tool
                                commF:InvokeServer("StoreFruit", str3, toolToStore)
                            end)
                            if success then
                                p2:addText("[Blox Fruit stored.]")
                            else
                                p2:addText("[Failed to store fruit.]")
                            end
                            p2:advanceAfterDelay(1.5)
                        end)
                    end)
                end)
            end)
            dlg:build()
            DialogueController.start(dlg)
        end)
    end)
end

local function dropRainTool(tool, originPos)
    tool:SetAttribute("VisualRainFruit", true)
    tool.CanBeDropped = true
    tool.Parent = getContainer()

    local dropPos = originPos + Vector3.new(math.random(-45, 45), math.random(75, 115), math.random(-45, 45))
    tool:MoveTo(dropPos)

    local handle = tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then
        handle.CanCollide = true
        handle.Anchored = false
    end

    playFruitAnim(tool)
    watchGroundPickup(tool)
end

------------------------------------------------------------------------
-- تحديث قائمة الفواكه البطاقية في الواجهة
------------------------------------------------------------------------
local function updateCounterBadge()
    local selectedCount = 0
    for storageName, isSel in pairs(SelectedFruits) do
        if isSel and ScannedCache[storageName] then
            selectedCount += 1
        end
    end
    CounterBadge.Text = selectedCount .. " SEL"
end

local function refreshFruitListUI()
    for _, child in ipairs(FruitsScroll:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local sorted = {}
    for _, item in pairs(ScannedCache) do
        table.insert(sorted, item)
    end
    table.sort(sorted, function(a, b)
        if a.rarity ~= b.rarity then return a.rarity > b.rarity end
        return a.display < b.display
    end)

    EmptyPlaceholder.Visible = (#sorted == 0)

    for _, item in ipairs(sorted) do
        local isSel = SelectedFruits[item.storage] == true
        local col = RARITY_COLORS[item.rarity] or THEME.Cyan
        local rName = (RARITY_NAMES[item.rarity] or "FRUIT"):upper()

        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1, -4, 0, 32)
        row.BackgroundColor3 = isSel and Color3.fromRGB(26, 35, 58) or THEME.BgElevated
        row.AutoButtonColor = false
        row.Text = ""
        row.ZIndex = 6
        row.Parent = FruitsScroll
        makeCorner(row, 8)
        local rowStroke = makeStroke(row, isSel and col or THEME.Stroke, 1.1, isSel and 0.15 or 0.55)

        -- مؤشر الاختيار (Checkbox)
        local checkBox = Instance.new("Frame")
        checkBox.AnchorPoint = Vector2.new(0, 0.5)
        checkBox.Position = UDim2.new(0, 9, 0.5, 0)
        checkBox.Size = UDim2.fromOffset(14, 14)
        checkBox.BackgroundColor3 = isSel and col or THEME.Ink
        checkBox.ZIndex = 7
        checkBox.Parent = row
        makeCorner(checkBox, 4)
        makeStroke(checkBox, isSel and Color3.new(1, 1, 1) or THEME.Stroke, 1, 0.3)

        local checkMark = Instance.new("TextLabel")
        checkMark.Size = UDim2.fromScale(1, 1)
        checkMark.BackgroundTransparency = 1
        checkMark.Font = Enum.Font.GothamBlack
        checkMark.Text = isSel and "✓" or ""
        checkMark.TextColor3 = THEME.Ink
        checkMark.TextSize = 11
        checkMark.ZIndex = 8
        checkMark.Parent = checkBox

        -- اسم الفاكهة
        local nameLbl = Instance.new("TextLabel")
        nameLbl.Position = UDim2.fromOffset(30, 0)
        nameLbl.Size = UDim2.new(1, -110, 1, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Font = Enum.Font.GothamBold
        nameLbl.Text = item.display
        nameLbl.TextColor3 = isSel and THEME.TextMain or THEME.TextSub
        nameLbl.TextSize = 11.5
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        nameLbl.ZIndex = 7
        nameLbl.Parent = row

        -- شارة الندرة (Rarity Pill)
        local tag = Instance.new("TextLabel")
        tag.AnchorPoint = Vector2.new(1, 0.5)
        tag.Position = UDim2.new(1, -8, 0.5, 0)
        tag.Size = UDim2.fromOffset(68, 18)
        tag.BackgroundColor3 = col
        tag.BackgroundTransparency = isSel and 0.8 or 0.88
        tag.Font = Enum.Font.GothamBlack
        tag.Text = rName
        tag.TextColor3 = col
        tag.TextSize = 8.5
        tag.ZIndex = 7
        tag.Parent = row
        makeCorner(tag, 5)
        makeStroke(tag, col, 1, 0.45)

        row.MouseButton1Click:Connect(function()
            SelectedFruits[item.storage] = not SelectedFruits[item.storage]
            refreshFruitListUI()
        end)
    end

    updateCounterBadge()
end

SelectAllBtn.MouseButton1Click:Connect(function()
    local anyUnselected = false
    for storageName in pairs(ScannedCache) do
        if not SelectedFruits[storageName] then
            anyUnselected = true
            break
        end
    end
    for storageName in pairs(ScannedCache) do
        SelectedFruits[storageName] = anyUnselected
    end
    SelectAllBtn.Text = anyUnselected and "Unselect All" or "Select All"
    refreshFruitListUI()
end)

------------------------------------------------------------------------
-- دالة الـ Scan من المخزن + إرسال الويب هوك
------------------------------------------------------------------------
local function matchesFilter(rarityVal)
    if activeFilter == "All" then return true end
    if activeFilter == "Mythical" then return rarityVal == 4 end
    if activeFilter == "Legendary" then return rarityVal == 3 end
    if activeFilter == "Rare" then return rarityVal == 2 end
    return false
end

local function getFilteredInventoryFruits()
    if not ItemReplicationService or not KEYS or not ItemConfig then return {} end
    local ok, list = pcall(function()
        local out = {}
        local items = ItemReplicationService:GetItems(KEYS.IS_OWNED)
        if type(items) == "table" then
            for _, item in pairs(items) do
                if item.Value == true and item.ItemId then
                    local okCfg, cfg = pcall(function() return ItemConfig.tryGet(item.ItemId) end)
                    if okCfg and type(cfg) == "table" and cfg.Display and cfg.Display.Category == "Blox Fruit" then
                        if cfg.Index and cfg.Index.IdType == "PhysicalMoveset" then
                            local rarityVal = (cfg.Quality and cfg.Quality.RarityValue) or 0
                            if matchesFilter(rarityVal) then
                                local storageKey = cfg.Index.StorageKey or cfg.Display.Name
                                table.insert(out, {
                                    ItemId = item.ItemId,
                                    StorageName = storageKey,
                                    DisplayName = (cfg.Display.Name and cfg.Display.Name ~= "" and cfg.Display.Name) or storageKey,
                                    Rarity = rarityVal,
                                })
                            end
                        end
                    end
                end
            end
        end
        return out
    end)
    return (ok and list) or {}
end

ScanBtn.MouseButton1Click:Connect(function()
    if isScanning then return end
    if not commF then
        StatusLbl.Text = "Error: CommF_ remote not found!"
        RadarDot.BackgroundColor3 = THEME.Red
        return
    end

    local char = plr.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if not hum then
        StatusLbl.Text = "Error: Character not ready!"
        RadarDot.BackgroundColor3 = THEME.Red
        return
    end

    isScanning = true
    ScanBtn.Text = "SCANNING INVENTORY..."
    RadarDot.BackgroundColor3 = THEME.Cyan
    ProgFill.Size = UDim2.fromScale(0, 1)

    local targets = getFilteredInventoryFruits()

    if #targets == 0 then
        StatusLbl.Text = "No " .. activeFilter .. " fruits in inventory!"
        ScanBtn.Text = "SCAN INVENTORY  [" .. activeFilter:upper() .. "]"
        isScanning = false
        return
    end

    task.spawn(function()
        for idx, f in ipairs(targets) do
            StatusLbl.Text = string.format("Scanning (%d/%d): %s", idx, #targets, f.DisplayName)
            tween(ProgFill, 0.25, { Size = UDim2.fromScale(idx / #targets, 1) })

            if not ScannedCache[f.StorageName] then
                pcall(function() commF:InvokeServer("LoadFruit", f.StorageName) end)

                local foundTool = nil
                local t0 = tick()
                while tick() - t0 < 3 do
                    foundTool = plr.Backpack:FindFirstChild(f.DisplayName .. " Fruit")
                        or plr.Backpack:FindFirstChild(f.StorageName .. " Fruit")
                    if foundTool then break end
                    task.wait(0.1)
                end

                if foundTool then
                    pcall(function()
                        hum:EquipTool(foundTool)
                        task.wait(0.8)
                        local charFolder = workspace:FindFirstChild("Characters") and workspace.Characters:FindFirstChild(plr.Name)
                        local equipped = (charFolder and (charFolder:FindFirstChild(f.DisplayName .. " Fruit") or charFolder:FindFirstChild(f.StorageName .. " Fruit")))
                            or char:FindFirstChild(f.DisplayName .. " Fruit")
                            or foundTool

                        if equipped then
                            local clone = equipped:Clone()
                            local fruitPart = clone:FindFirstChild("Fruit")
                            local rootPart = fruitPart and fruitPart:FindFirstChild("RootPart")
                            if rootPart then
                                for _, desc in ipairs(fruitPart:GetDescendants()) do
                                    if desc:IsA("BasePart") and desc ~= rootPart and not desc:FindFirstChildWhichIsA("WeldConstraint") then
                                        local wc = Instance.new("WeldConstraint")
                                        wc.Part0 = rootPart
                                        wc.Part1 = desc
                                        wc.Parent = desc
                                    end
                                end
                            end

                            local fruitData = {
                                model = clone,
                                storage = f.StorageName,
                                display = f.DisplayName,
                                rarity = f.Rarity,
                                itemId = f.ItemId,
                            }
                            ScannedCache[f.StorageName] = fruitData
                            SelectedFruits[f.StorageName] = true

                            if f.Rarity == 4 or f.Rarity == 3 or f.Rarity == 2 then
                                sendFruitWebhook(fruitData)
                            end

                            commF:InvokeServer("StoreFruit", f.StorageName, equipped)
                        end
                    end)
                    task.wait(0.6)
                end
            else
                SelectedFruits[f.StorageName] = true
            end
            refreshFruitListUI()
        end

        StatusLbl.Text = string.format("Completed • %d fruits scanned", #targets)
        RadarDot.BackgroundColor3 = THEME.Green
        ScanBtn.Text = "SCAN INVENTORY  [" .. activeFilter:upper() .. "]"
        isScanning = false
    end)
end)

RainBtn.MouseButton1Click:Connect(function()
    local char = plr.Character
    if not char or not char.PrimaryPart then
        StatusLbl.Text = "Error: Character not found!"
        return
    end

    local toRain = {}
    for storageName, isSelected in pairs(SelectedFruits) do
        if isSelected and ScannedCache[storageName] then
            table.insert(toRain, ScannedCache[storageName])
        end
    end

    if #toRain == 0 then
        StatusLbl.Text = "Select at least 1 fruit from list!"
        return
    end

    local origin = char.PrimaryPart.Position
    local total = 0
    for _, item in ipairs(toRain) do
        for _ = 1, rainCountPerFruit do
            local clone = item.model:Clone()
            clone.Name = item.display .. " Fruit"
            attachFruitDialogue(clone, item.storage, item.display)
            dropRainTool(clone, origin)
            total += 1
        end
    end
    StatusLbl.Text = string.format("Spawned %d 3D fruits in sky!", total)
    RadarDot.BackgroundColor3 = THEME.Cyan
end)

ClearBtn.MouseButton1Click:Connect(function()
    if workspace:FindFirstChild(FolderName) then
        workspace[FolderName]:Destroy()
    end
    for _, container in ipairs({ plr.Backpack, plr.Character }) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:GetAttribute("VisualRainFruit") then
                    item:Destroy()
                end
            end
        end
    end
    StatusLbl.Text = "Cleared all spawned 3D fruits"
    RadarDot.BackgroundColor3 = THEME.TextSub
end)
