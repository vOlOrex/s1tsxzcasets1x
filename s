local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local plr = Players.LocalPlayer

local uiParent = (typeof(gethui) == "function" and gethui()) or CoreGui
if uiParent:FindFirstChild("ModernRainFruitsProUI") then
    uiParent.ModernRainFruitsProUI:Destroy()
end

-- استدعاء موديولات اللعبة
local commF, ItemId, ItemConfig, ItemReplicationService, KEYS, DialogueController
pcall(function() commF = ReplicatedStorage.Remotes.CommF_ end)
pcall(function() ItemId = require(ReplicatedStorage.Economy.ItemId) end)
pcall(function() ItemConfig = require(ReplicatedStorage.ItemConfig) end)
pcall(function() ItemReplicationService = require(ReplicatedStorage.ItemReplicationService) end)
pcall(function() KEYS = require(ReplicatedStorage.ItemReplicationService.KEYS) end)
pcall(function() DialogueController = require(ReplicatedStorage:FindFirstChild("DialogueController")) end)

local RARITY_MAP = {
    [0] = { Name = "Common",    Color = Color3.fromRGB(179, 179, 179) },
    [1] = { Name = "Uncommon",  Color = Color3.fromRGB(92, 140, 211) },
    [2] = { Name = "Rare",      Color = Color3.fromRGB(140, 82, 255) },
    [3] = { Name = "Legendary", Color = Color3.fromRGB(213, 43, 228) },
    [4] = { Name = "Mythical",  Color = Color3.fromRGB(255, 50, 50) },
}

local KNOWN_RARITY = {
    Spin = 0, Smoke = 0, Blade = 0, Chop = 0, Bomb = 0, Spike = 0, Rocket = 0, Spring = 0,
    Sand = 1, Ice = 1, Flame = 1, Dark = 1, Eagle = 1, Falcon = 1, Diamond = 1,
    Light = 2, Rubber = 2, Magma = 2, Ghost = 2,
    Buddha = 3, Portal = 3, Lightning = 3, Rumble = 3, Pain = 3, Quake = 3, Love = 3, Creation = 3, Barrier = 3, Spider = 3, Sound = 3, Phoenix = 3, Blizzard = 3,
    Shadow = 4, Control = 4, Tiger = 4, Leopard = 4, Gravity = 4, ["Dragon (East)"] = 4, Dragon = 4,
    Gas = 4, Kitsune = 4, Dough = 4, Yeti = 4, ["Dragon (West)"] = 4,
    ["T-Rex"] = 4, Mammoth = 4, Spirit = 4, Venom = 4,
}

local FolderName = "ModernClientRainFruits"
local ScannedCache = {}
local SelectedFruits = {}
local currentFilter = "All"
local isScanning = false
local rainCountPerFruit = 3

------------------------------------------------------------------------
-- دالة توحيد صيغة اسم الفاكهة للسيرفر (مثل Kitsune -> Kitsune-Kitsune)
------------------------------------------------------------------------
local function toStorageKey(rawName)
    if not rawName or rawName == "" then return nil end
    local clean = rawName:gsub("%s*[Ff]ruit$", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if clean:find("Dragon") then
        return "Dragon-Dragon", clean
    end
    if clean:find("%-") then
        local base = clean:match("^([^%-]+)")
        return clean, base or clean
    end
    return clean .. "-" .. clean, clean
end

------------------------------------------------------------------------
-- إنشاء الواجهة (UI)
------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModernRainFruitsProUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = uiParent

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Name = "MainFrame"
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 26)
MainFrame.BackgroundTransparency = 0.05
MainFrame.Position = UDim2.new(0.5, -165, 0.5, -210)
MainFrame.Size = UDim2.new(0, 330, 0, 420)
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(0, 229, 255)
Stroke.Thickness = 2

local Header = Instance.new("Frame", MainFrame)
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundTransparency = 1

local Title = Instance.new("TextLabel", Header)
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 14, 0, 0)
Title.Size = UDim2.new(1, -50, 1, 0)
Title.Font = Enum.Font.GothamBlack
Title.Text = "RAIN FRUITS SCANNER [VISUAL]"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 54)
CloseBtn.Position = UDim2.new(1, -34, 0, 6)
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 70, 90)
CloseBtn.TextSize = 13
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

local StatusLbl = Instance.new("TextLabel", MainFrame)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Position = UDim2.new(0, 14, 0, 38)
StatusLbl.Size = UDim2.new(1, -28, 0, 18)
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.Text = "Status: Choose rarity & click Scan Inventory"
StatusLbl.TextColor3 = Color3.fromRGB(0, 229, 255)
StatusLbl.TextSize = 11
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left

-- أزرار الفلترة
local FilterFrame = Instance.new("Frame", MainFrame)
FilterFrame.BackgroundTransparency = 1
FilterFrame.Position = UDim2.new(0, 14, 0, 62)
FilterFrame.Size = UDim2.new(1, -28, 0, 30)

local filterOptions = {
    { Name = "All",       Color = Color3.fromRGB(0, 180, 220) },
    { Name = "Mythical",  Color = Color3.fromRGB(255, 55, 65) },
    { Name = "Legendary", Color = Color3.fromRGB(213, 43, 228) },
    { Name = "Rare",      Color = Color3.fromRGB(140, 82, 255) },
}
local filterButtons = {}

for idx, opt in ipairs(filterOptions) do
    local btn = Instance.new("TextButton", FilterFrame)
    local w = (302 - (3 * 6)) / 4
    btn.Position = UDim2.new(0, (idx - 1) * (w + 6), 0, 0)
    btn.Size = UDim2.new(0, w, 1, 0)
    btn.BackgroundColor3 = (opt.Name == currentFilter) and opt.Color or Color3.fromRGB(24, 30, 48)
    btn.Font = Enum.Font.GothamBold
    btn.Text = opt.Name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 11
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("UIStroke", btn)
    st.Color = opt.Color
    st.Thickness = (opt.Name == currentFilter) and 1.5 or 0.8
    st.Transparency = (opt.Name == currentFilter) and 0 or 0.5

    filterButtons[opt.Name] = { btn = btn, stroke = st, color = opt.Color }
end

local ScanBtn = Instance.new("TextButton", MainFrame)
ScanBtn.Position = UDim2.new(0, 14, 0, 100)
ScanBtn.Size = UDim2.new(1, -28, 0, 34)
ScanBtn.BackgroundColor3 = Color3.fromRGB(0, 165, 215)
ScanBtn.Font = Enum.Font.GothamBlack
ScanBtn.Text = "1. SCAN INVENTORY (" .. currentFilter:upper() .. ")"
ScanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ScanBtn.TextSize = 12
Instance.new("UICorner", ScanBtn).CornerRadius = UDim.new(0, 8)

for name, data in pairs(filterButtons) do
    data.btn.MouseButton1Click:Connect(function()
        if isScanning then return end
        currentFilter = name
        for fName, fData in pairs(filterButtons) do
            local active = (fName == currentFilter)
            TweenService:Create(fData.btn, TweenInfo.new(0.15), {
                BackgroundColor3 = active and fData.color or Color3.fromRGB(24, 30, 48)
            }):Play()
            fData.stroke.Thickness = active and 1.5 or 0.8
            fData.stroke.Transparency = active and 0 or 0.5
        end
        ScanBtn.Text = "1. SCAN INVENTORY (" .. name:upper() .. ")"
        StatusLbl.Text = "Filter set to: " .. currentFilter .. " Fruits"
    end)
end

local ControlsBar = Instance.new("Frame", MainFrame)
ControlsBar.BackgroundTransparency = 1
ControlsBar.Position = UDim2.new(0, 14, 0, 140)
ControlsBar.Size = UDim2.new(1, -28, 0, 24)

local SelectAllBtn = Instance.new("TextButton", ControlsBar)
SelectAllBtn.Size = UDim2.new(0, 125, 1, 0)
SelectAllBtn.BackgroundColor3 = Color3.fromRGB(30, 38, 60)
SelectAllBtn.Font = Enum.Font.GothamBold
SelectAllBtn.Text = "Select All (0/0)"
SelectAllBtn.TextColor3 = Color3.fromRGB(220, 230, 255)
SelectAllBtn.TextSize = 11
Instance.new("UICorner", SelectAllBtn).CornerRadius = UDim.new(0, 6)

local CountBtn = Instance.new("TextButton", ControlsBar)
CountBtn.Position = UDim2.new(1, -125, 0, 0)
CountBtn.Size = UDim2.new(0, 125, 1, 0)
CountBtn.BackgroundColor3 = Color3.fromRGB(30, 38, 60)
CountBtn.Font = Enum.Font.GothamBold
CountBtn.Text = "Amount/Fruit: x3"
CountBtn.TextColor3 = Color3.fromRGB(0, 229, 255)
CountBtn.TextSize = 11
Instance.new("UICorner", CountBtn).CornerRadius = UDim.new(0, 6)

CountBtn.MouseButton1Click:Connect(function()
    local cycles = { 1, 3, 5, 10 }
    local nextVal = 3
    for i, v in ipairs(cycles) do
        if v == rainCountPerFruit then
            nextVal = cycles[(i % #cycles) + 1]
            break
        end
    end
    rainCountPerFruit = nextVal
    CountBtn.Text = "Amount/Fruit: x" .. tostring(rainCountPerFruit)
end)

local ListContainer = Instance.new("ScrollingFrame", MainFrame)
ListContainer.Position = UDim2.new(0, 14, 0, 170)
ListContainer.Size = UDim2.new(1, -28, 0, 160)
ListContainer.BackgroundColor3 = Color3.fromRGB(18, 22, 36)
ListContainer.BorderSizePixel = 0
ListContainer.ScrollBarThickness = 4
ListContainer.ScrollBarImageColor3 = Color3.fromRGB(0, 229, 255)
ListContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
Instance.new("UICorner", ListContainer).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", ListContainer).Color = Color3.fromRGB(45, 55, 85)

local ListLayout = Instance.new("UIListLayout", ListContainer)
ListLayout.Padding = UDim.new(0, 5)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder

local ListPadding = Instance.new("UIPadding", ListContainer)
ListPadding.PaddingTop = UDim.new(0, 6)
ListPadding.PaddingBottom = UDim.new(0, 6)
ListPadding.PaddingLeft = UDim.new(0, 6)
ListPadding.PaddingRight = UDim.new(0, 6)

local EmptyHint = Instance.new("TextLabel", ListContainer)
EmptyHint.Size = UDim2.new(1, 0, 0, 140)
EmptyHint.BackgroundTransparency = 1
EmptyHint.Font = Enum.Font.GothamMedium
EmptyHint.Text = "No scanned fruits yet.\nSelect a rarity above and click Scan!"
EmptyHint.TextColor3 = Color3.fromRGB(130, 145, 175)
EmptyHint.TextSize = 11
EmptyHint.TextWrapped = true

local RainBtn = Instance.new("TextButton", MainFrame)
RainBtn.Position = UDim2.new(0, 14, 0, 338)
RainBtn.Size = UDim2.new(1, -28, 0, 36)
RainBtn.BackgroundColor3 = Color3.fromRGB(41, 121, 255)
RainBtn.Font = Enum.Font.GothamBlack
RainBtn.Text = "2. RAIN SELECTED FRUITS"
RainBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RainBtn.TextSize = 13
Instance.new("UICorner", RainBtn).CornerRadius = UDim.new(0, 8)

local ClearBtn = Instance.new("TextButton", MainFrame)
ClearBtn.Position = UDim2.new(0, 14, 0, 380)
ClearBtn.Size = UDim2.new(1, -28, 0, 28)
ClearBtn.BackgroundColor3 = Color3.fromRGB(30, 35, 55)
ClearBtn.Font = Enum.Font.GothamBold
ClearBtn.Text = "Clear Dropped Visual Fruits"
ClearBtn.TextColor3 = Color3.fromRGB(200, 210, 230)
ClearBtn.TextSize = 11
Instance.new("UICorner", ClearBtn).CornerRadius = UDim.new(0, 6)

------------------------------------------------------------------------
-- دوال جلب الفواكه من الشنطة بـ 3 طرق مضمونة
------------------------------------------------------------------------
local function matchesFilter(rarityVal)
    if currentFilter == "All" then return true end
    if currentFilter == "Mythical" and rarityVal == 4 then return true end
    if currentFilter == "Legendary" and rarityVal == 3 then return true end
    if currentFilter == "Rare" and rarityVal == 2 then return true end
    return false
end

local function fetchAllInventoryFruits()
    local foundMap = {} -- لمنع التكرار

    local function addFruit(rawStorage, rawDisplay, rarityVal)
        local sKey, dName = toStorageKey(rawStorage or rawDisplay)
        if not sKey then return end
        dName = rawDisplay and rawDisplay ~= "" and rawDisplay or dName
        local rVal = tonumber(rarityVal) or KNOWN_RARITY[dName] or KNOWN_RARITY[sKey:match("^([^%-]+)")] or 0
        if not foundMap[sKey] then
            foundMap[sKey] = {
                StorageName = sKey,
                DisplayName = dName,
                RarityVal = rVal,
            }
        end
    end

    -- الطريقة 1: عن طريق CommF_:InvokeServer("getInventory")
    if commF then
        pcall(function()
            local inv = commF:InvokeServer("getInventory")
            if type(inv) == "table" then
                for _, item in pairs(inv) do
                    if type(item) == "table" and (item.Type == "Blox Fruit" or item.Category == "Blox Fruit") then
                        addFruit(item.Name, item.DisplayName or item.Name, item.Rarity)
                    end
                end
            end
        end)
    end

    -- الطريقة 2: عن طريق ItemReplicationService (نفس الملف المرفق)
    if next(foundMap) == nil and ItemReplicationService and KEYS and ItemConfig then
        pcall(function()
            local id = getthreadidentity and setthreadidentity and getthreadidentity()
            if id then setthreadidentity(2) end
            local items = ItemReplicationService:GetItems(KEYS.IS_OWNED)
            if id then setthreadidentity(id) end

            if type(items) == "table" then
                for _, item in pairs(items) do
                    if item.Value == true and item.ItemId then
                        local okCfg, cfg = pcall(function() return ItemConfig.tryGet(item.ItemId) end)
                        if okCfg and type(cfg) == "table" and cfg.Display and cfg.Display.Category == "Blox Fruit" then
                            if not cfg.Index or cfg.Index.IdType == "PhysicalMoveset" then
                                local sKey = cfg.Index and cfg.Index.StorageKey
                                local dName = cfg.Display.Name or sKey
                                local rVal = cfg.Quality and cfg.Quality.RarityValue
                                addFruit(sKey, dName, rVal)
                            end
                        end
                    end
                end
            end
        end)
    end

    -- الطريقة 3: قراءة الفواكه مباشرة من واجهة الشنطة في PlayerGui
    if next(foundMap) == nil then
        pcall(function()
            local pg = plr:FindFirstChild("PlayerGui")
            if not pg then return end
            for _, desc in ipairs(pg:GetDescendants()) do
                if desc:IsA("TextLabel") and desc.Text and desc.Text:find("Fruit") then
                    local clean = desc.Text:gsub("%s*[Ff]ruit$", ""):gsub("^%s+", ""):gsub("%s+$", "")
                    if KNOWN_RARITY[clean] ~= nil then
                        addFruit(clean, clean, KNOWN_RARITY[clean])
                    end
                end
            end
        end)
    end

    -- تصفية النتائج حسب الفلتر المختار
    local filteredList = {}
    for _, data in pairs(foundMap) do
        if matchesFilter(data.RarityVal) then
            table.insert(filteredList, data)
        end
    end
    return filteredList
end

------------------------------------------------------------------------
-- دوال الإسقاط والتفاعل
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

local function resolveSprite(fruitName)
    if not ItemId or not ItemConfig then return nil end
    local sKey, dName = toStorageKey(fruitName)
    for _, key in ipairs({ sKey, dName }) do
        if key then
            local ok1, idObj = pcall(function()
                return ItemId.getId(key, "PhysicalMoveset"):asNullable()
            end)
            if ok1 and idObj then
                local id = type(idObj) == "table" and (idObj.ItemId or idObj.Id) or idObj
                local ok2, cfg = pcall(function() return ItemConfig.tryGet(id) end)
                if ok2 and type(cfg) == "table" and cfg.Display and type(cfg.Display.Sprite) == "table" then
                    return cfg.Display.Sprite
                end
            end
        end
    end
    return nil
end

local function attachVisualDialogue(tool)
    if not DialogueController then return end
    tool.Activated:Connect(function()
        pcall(function()
            if DialogueController.Active then return end
            local dlg = DialogueController.new()
            dlg:setTitle("Blox Fruit")
            dlg:addPage("Main", function(page)
                page:addText("What do you wish to do with this Blox Fruit?<AnimateYield=3>")
                page:addOptionType("Chat", function(opt)
                    opt:setText("Eat (Visual)")
                    opt:jumpToPage(function(p2)
                        task.spawn(function()
                            local char = plr.Character
                            local hum = char and char:FindFirstChildWhichIsA("Humanoid")
                            local anim = hum and hum:FindFirstChildWhichIsA("Animator")
                            if anim then
                                local a = Instance.new("Animation")
                                a.AnimationId = "rbxassetid://10851812420"
                                local track = anim:LoadAnimation(a)
                                track.Priority = Enum.AnimationPriority.Action
                                track:Play()
                            end
                            task.wait(2.5)
                            if tool and tool.Parent then tool:Destroy() end
                        end)
                        p2:addText("[Eating Blox Fruit.]")
                        p2:advanceAfterDelay(1.5)
                    end)
                end)
                page:addOptionType("Chat", function(opt)
                    opt:setText("Drop")
                    opt:jumpToPage(function(p2)
                        task.spawn(function()
                            local char = plr.Character
                            local hum = char and char:FindFirstChildWhichIsA("Humanoid")
                            local handle = tool:FindFirstChild("Handle")
                            if hum and handle then
                                local cf = handle.CFrame
                                hum:UnequipTools()
                                task.wait(0.1)
                                tool.Parent = getContainer()
                                handle.CFrame = cf * CFrame.new(0, 0, -2)
                                handle.CanCollide = true
                            end
                        end)
                        p2:addText("[Blox Fruit dropped.]")
                        p2:advanceAfterDelay(1.2)
                    end)
                end)
            end)
            dlg:build()
            DialogueController.start(dlg)
        end)
    end)
end

local function dropRainTool(tool, originPos)
    tool:SetAttribute("ModernFakeFruit", true)
    tool.CanBeDropped = false
    tool.Parent = getContainer()

    local dropPos = originPos + Vector3.new(math.random(-45, 45), math.random(75, 115), math.random(-45, 45))
    if tool:IsA("Model") or tool:IsA("Tool") then
        tool:MoveTo(dropPos)
    end

    local handle = tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then
        handle.CanCollide = true
        handle.Anchored = false

        local fruitFolder = tool:FindFirstChild("Fruit")
        if fruitFolder then
            local ac = fruitFolder:FindFirstChildWhichIsA("AnimationController")
            local anim = fruitFolder:FindFirstChildWhichIsA("Animation", true)
            if ac and anim then
                local animator = ac:FindFirstChildWhichIsA("Animator") or Instance.new("Animator", ac)
                local track = animator:LoadAnimation(anim)
                track.Looped = true
                track:Play()
            end
        end

        local debounce = false
        handle.Touched:Connect(function(hit)
            if debounce then return end
            local char = plr.Character
            if char and hit:IsDescendantOf(char) then
                debounce = true
                handle.CanCollide = false
                tool.Parent = plr.Backpack
                local hum = char:FindFirstChildWhichIsA("Humanoid")
                if hum then hum:EquipTool(tool) end
                task.wait(1)
                debounce = false
            end
        end)
    end
end

------------------------------------------------------------------------
-- تحديث قائمة الواجهة
------------------------------------------------------------------------
local itemRows = {}

local function updateSelectAllLabel()
    local total, selectedCount = 0, 0
    for storageName, _ in pairs(itemRows) do
        total += 1
        if SelectedFruits[storageName] then
            selectedCount += 1
        end
    end
    SelectAllBtn.Text = string.format("Select All (%d/%d)", selectedCount, total)
end

local function refreshScannedListUI(scannedItems)
    for _, child in ipairs(ListContainer:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    itemRows = {}
    SelectedFruits = {}

    if #scannedItems == 0 then
        EmptyHint.Visible = true
        EmptyHint.Text = "No " .. currentFilter .. " fruits found in your inventory!"
        ListContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
        updateSelectAllLabel()
        return
    end

    EmptyHint.Visible = false

    for idx, data in ipairs(scannedItems) do
        local rInfo = RARITY_MAP[data.rarityVal] or RARITY_MAP[0]
        SelectedFruits[data.storage] = true

        local row = Instance.new("TextButton", ListContainer)
        row.Size = UDim2.new(1, 0, 0, 36)
        row.BackgroundColor3 = Color3.fromRGB(28, 35, 56)
        row.AutoButtonColor = false
        row.Text = ""
        row.LayoutOrder = idx
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

        local rStroke = Instance.new("UIStroke", row)
        rStroke.Color = rInfo.Color
        rStroke.Thickness = 1.4

        local icon = Instance.new("ImageLabel", row)
        icon.Position = UDim2.new(0, 6, 0.5, -13)
        icon.Size = UDim2.new(0, 26, 0, 26)
        icon.BackgroundTransparency = 1
        icon.ScaleType = Enum.ScaleType.Fit
        local sp = resolveSprite(data.display)
        if sp and sp.Image then
            icon.Image = sp.Image
            icon.ImageRectOffset = sp.ImageRectOffset or Vector2.new(0, 0)
            icon.ImageRectSize = sp.ImageRectSize or Vector2.new(0, 0)
        end

        local nameLbl = Instance.new("TextLabel", row)
        nameLbl.Position = UDim2.new(0, 38, 0, 2)
        nameLbl.Size = UDim2.new(1, -80, 0, 18)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Font = Enum.Font.GothamBold
        nameLbl.Text = data.display
        nameLbl.TextColor3 = rInfo.Color
        nameLbl.TextSize = 12
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left

        local rarLbl = Instance.new("TextLabel", row)
        rarLbl.Position = UDim2.new(0, 38, 0, 18)
        rarLbl.Size = UDim2.new(1, -80, 0, 14)
        rarLbl.BackgroundTransparency = 1
        rarLbl.Font = Enum.Font.GothamMedium
        rarLbl.Text = rInfo.Name
        rarLbl.TextColor3 = Color3.fromRGB(160, 175, 205)
        rarLbl.TextSize = 10
        rarLbl.TextXAlignment = Enum.TextXAlignment.Left

        local checkBox = Instance.new("Frame", row)
        checkBox.Position = UDim2.new(1, -28, 0.5, -10)
        checkBox.Size = UDim2.new(0, 20, 0, 20)
        checkBox.BackgroundColor3 = Color3.fromRGB(0, 229, 255)
        Instance.new("UICorner", checkBox).CornerRadius = UDim.new(0, 5)

        local checkMark = Instance.new("TextLabel", checkBox)
        checkMark.Size = UDim2.fromScale(1, 1)
        checkMark.BackgroundTransparency = 1
        checkMark.Font = Enum.Font.GothamBlack
        checkMark.Text = "✓"
        checkMark.TextColor3 = Color3.fromRGB(10, 15, 25)
        checkMark.TextSize = 13

        local function setRowSelected(isSel)
            SelectedFruits[data.storage] = isSel and true or nil
            checkBox.BackgroundColor3 = isSel and Color3.fromRGB(0, 229, 255) or Color3.fromRGB(40, 48, 72)
            checkMark.Visible = isSel
            rStroke.Transparency = isSel and 0 or 0.65
            row.BackgroundColor3 = isSel and Color3.fromRGB(28, 35, 56) or Color3.fromRGB(20, 24, 38)
            updateSelectAllLabel()
        end

        row.MouseButton1Click:Connect(function()
            setRowSelected(not SelectedFruits[data.storage])
        end)

        itemRows[data.storage] = { setSelected = setRowSelected }
    end

    ListContainer.CanvasSize = UDim2.new(0, 0, 0, (#scannedItems * 41) + 12)
    updateSelectAllLabel()
end

SelectAllBtn.MouseButton1Click:Connect(function()
    local anyUnselected = false
    for storageName, _ in pairs(itemRows) do
        if not SelectedFruits[storageName] then
            anyUnselected = true
            break
        end
    end
    for _, ctrl in pairs(itemRows) do
        ctrl.setSelected(anyUnselected)
    end
end)

------------------------------------------------------------------------
-- تنفيذ عملية الـ Scan الفعلية (إخراج من الشنطة -> مسك -> نسخ -> إرجاع)
------------------------------------------------------------------------
local function scanInventoryByFilter()
    local results = {}
    if not commF then
        StatusLbl.Text = "Status: CommF_ remote not found!"
        return results
    end

    StatusLbl.Text = "Reading inventory for [" .. currentFilter .. "]..."
    local invList = fetchAllInventoryFruits()

    if #invList == 0 then
        return results
    end

    local char = plr.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if not hum then
        StatusLbl.Text = "Status: Character not found!"
        return results
    end

    for idx, f in ipairs(invList) do
        StatusLbl.Text = string.format("Scanning (%d/%d): %s...", idx, #invList, f.DisplayName)

        if ScannedCache[f.StorageName] then
            table.insert(results, ScannedCache[f.StorageName])
        else
            -- إخراج الفاكهة من الشنطة
            pcall(function() commF:InvokeServer("LoadFruit", f.StorageName) end)

            -- البحث عن الفاكهة في الـ Backpack بعد خروجها
            local foundTool = nil
            local baseShort = f.DisplayName:match("^(.-)%s*%(") or f.DisplayName
            local t0 = tick()
            while tick() - t0 < 3.0 do
                for _, item in ipairs(plr.Backpack:GetChildren()) do
                    if item:IsA("Tool") and not item:GetAttribute("ModernFakeFruit") then
                        local n = item.Name:lower()
                        if n:find(baseShort:lower(), 1, true) or n:find(f.DisplayName:lower(), 1, true) then
                            foundTool = item
                            break
                        end
                    end
                end
                if foundTool then break end
                task.wait(0.1)
            end

            if foundTool then
                -- مسك الفاكهة في اليد لتحميل موديل الـ 3D بالكامل
                hum:EquipTool(foundTool)
                task.wait(0.85)

                local charFolder = workspace:FindFirstChild("Characters") and workspace.Characters:FindFirstChild(plr.Name)
                local equipped = (charFolder and charFolder:FindFirstChild(foundTool.Name)) or char:FindFirstChild(foundTool.Name) or foundTool

                if equipped then
                    local clone = equipped:Clone()
                    -- إزالة أي سكربتات داخل النسخة الوهمية لمنع التعارض
                    for _, d in ipairs(clone:GetDescendants()) do
                        if d:IsA("LuaSourceContainer") then d:Destroy() end
                    end

                    -- لحام أجزاء الموديل 3D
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

                    ScannedCache[f.StorageName] = {
                        model = clone,
                        storage = f.StorageName,
                        display = f.DisplayName,
                        rarityVal = f.RarityVal,
                    }
                    table.insert(results, ScannedCache[f.StorageName])
                end

                -- إرجاع الفاكهة الأصلية إلى الشنطة فوراً
                pcall(function() commF:InvokeServer("StoreFruit", f.StorageName, equipped or foundTool) end)
                task.wait(0.65)
            end
        end
    end

    return results
end

------------------------------------------------------------------------
-- أزرار التشغيل
------------------------------------------------------------------------
ScanBtn.MouseButton1Click:Connect(function()
    if isScanning then return end
    isScanning = true
    ScanBtn.Text = "SCANNING INVENTORY..."
    ScanBtn.BackgroundColor3 = Color3.fromRGB(60, 75, 110)

    task.spawn(function()
        local ok, scanned = pcall(scanInventoryByFilter)
        if ok and scanned then
            refreshScannedListUI(scanned)
            if #scanned > 0 then
                StatusLbl.Text = string.format("Done! Scanned %d (%s) fruits. Select & Rain!", #scanned, currentFilter)
            else
                StatusLbl.Text = "No " .. currentFilter .. " fruits found in your inventory!"
            end
        else
            StatusLbl.Text = "Error: " .. tostring(scanned):sub(1, 45)
        end
        isScanning = false
        ScanBtn.Text = "1. SCAN INVENTORY (" .. currentFilter:upper() .. ")"
        ScanBtn.BackgroundColor3 = Color3.fromRGB(0, 165, 215)
    end)
end)

RainBtn.MouseButton1Click:Connect(function()
    if isScanning then
        StatusLbl.Text = "Status: Wait for scan to finish!"
        return
    end

    local char = plr.Character
    if not char or not char.PrimaryPart then
        StatusLbl.Text = "Status: Character not found!"
        return
    end

    local toRain = {}
    for storageName, isSel in pairs(SelectedFruits) do
        if isSel and ScannedCache[storageName] then
            table.insert(toRain, ScannedCache[storageName])
        end
    end

    if #toRain == 0 then
        StatusLbl.Text = "Status: Scan and select at least 1 fruit first!"
        return
    end

    local origin = char.PrimaryPart.Position
    local totalDropped = 0

    for _, item in ipairs(toRain) do
        for _ = 1, rainCountPerFruit do
            local clone = item.model:Clone()
            clone.Name = item.display .. " Fruit"
            attachVisualDialogue(clone)
            dropRainTool(clone, origin)
            totalDropped += 1
        end
    end

    StatusLbl.Text = string.format("Rained %d visual fruits from the sky!", totalDropped)
end)

ClearBtn.MouseButton1Click:Connect(function()
    pcall(function()
        if workspace:FindFirstChild(FolderName) then
            workspace[FolderName]:Destroy()
        end
        for _, container in ipairs({ plr.Backpack, plr.Character }) do
            if container then
                for _, item in ipairs(container:GetChildren()) do
                    if item:GetAttribute("ModernFakeFruit") then
                        item:Destroy()
                    end
                end
            end
        end
        StatusLbl.Text = "Status: Cleared all dropped visual fruits."
    end)
end)
