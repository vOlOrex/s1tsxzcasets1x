local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local plr = Players.LocalPlayer

-- إزالة الواجهة القديمة إن وجدت
local uiParent = (typeof(gethui) == "function" and gethui()) or CoreGui
if uiParent:FindFirstChild("CustomRainFruitsUI") then
    uiParent.CustomRainFruitsUI:Destroy()
end

-- استدعاء موديولات اللعبة (نفس طريقة السكربت المرفق)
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
    [0] = Color3.fromRGB(179, 179, 179),
    [1] = Color3.fromRGB(92, 140, 211),
    [2] = Color3.fromRGB(140, 82, 255),
    [3] = Color3.fromRGB(213, 43, 228),
    [4] = Color3.fromRGB(255, 50, 50),
}

local FolderName = "ClientRainFruitsFolder"
local ScannedCache = {}     -- [StorageName] = { model, storage, display, rarity }
local SelectedFruits = {}   -- [StorageName] = true/false
local activeFilter = "All"  -- "All", "Mythical", "Legendary", "Rare"
local rainCountPerFruit = 3
local isScanning = false

------------------------------------------------------------------------
-- إنشاء الواجهة (UI)
------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomRainFruitsUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = uiParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(310, 420)
MainFrame.Position = UDim2.new(0.5, -155, 0.5, -210)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 26)
MainFrame.BackgroundTransparency = 0.05
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Color3.fromRGB(0, 229, 255)
mainStroke.Thickness = 1.8

-- العنوان وزر الإغلاق
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -45, 0, 32)
Title.Position = UDim2.fromOffset(12, 4)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBlack
Title.Text = "RAIN FRUITS [3D SCANNER]"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(26, 26)
CloseBtn.Position = UDim2.new(1, -32, 0, 7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(30, 35, 55)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 70, 90)
CloseBtn.TextSize = 13
CloseBtn.Parent = MainFrame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- شريط الحالة
local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -24, 0, 18)
StatusLbl.Position = UDim2.fromOffset(12, 34)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.Text = "Status: Choose filter & press Scan"
StatusLbl.TextColor3 = Color3.fromRGB(0, 229, 255)
StatusLbl.TextSize = 11
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.Parent = MainFrame

------------------------------------------------------------------------
-- أزرار الفلتر (All / Mythical / Legendary / Rare)
------------------------------------------------------------------------
local FilterFrame = Instance.new("Frame")
FilterFrame.Size = UDim2.new(1, -24, 0, 28)
FilterFrame.Position = UDim2.fromOffset(12, 58)
FilterFrame.BackgroundTransparency = 1
FilterFrame.Parent = MainFrame

local filterLayout = Instance.new("UIListLayout", FilterFrame)
filterLayout.FillDirection = Enum.FillDirection.Horizontal
filterLayout.Padding = UDim.new(0, 5)
filterLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local filterBtns = {}
local filterSpecs = {
    { id = "All",       label = "All",       col = Color3.fromRGB(0, 229, 255) },
    { id = "Mythical",  label = "Mythical",  col = Color3.fromRGB(255, 50, 50) },
    { id = "Legendary", label = "Legendary", col = Color3.fromRGB(213, 43, 228) },
    { id = "Rare",      label = "Rare",      col = Color3.fromRGB(140, 82, 255) },
}

local function updateFilterVisuals()
    for id, data in pairs(filterBtns) do
        local isSelected = (id == activeFilter)
        data.btn.BackgroundColor3 = isSelected and data.col or Color3.fromRGB(24, 29, 48)
        data.btn.TextColor3 = isSelected and Color3.fromRGB(10, 12, 20) or Color3.fromRGB(210, 220, 240)
    end
end

for _, spec in ipairs(filterSpecs) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.25, -4, 1, 0)
    b.Font = Enum.Font.GothamBold
    b.Text = spec.label
    b.TextSize = 11
    b.Parent = FilterFrame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    filterBtns[spec.id] = { btn = b, col = spec.col }
    b.MouseButton1Click:Connect(function()
        if isScanning then return end
        activeFilter = spec.id
        updateFilterVisuals()
        StatusLbl.Text = "Filter set to: " .. activeFilter
    end)
end
updateFilterVisuals()

-- زر عمل الـ Scan
local ScanBtn = Instance.new("TextButton")
ScanBtn.Size = UDim2.new(1, -24, 0, 32)
ScanBtn.Position = UDim2.fromOffset(12, 94)
ScanBtn.BackgroundColor3 = Color3.fromRGB(0, 165, 210)
ScanBtn.Font = Enum.Font.GothamBold
ScanBtn.Text = "1. Scan Inventory (" .. activeFilter .. ")"
ScanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ScanBtn.TextSize = 12
ScanBtn.Parent = MainFrame
Instance.new("UICorner", ScanBtn).CornerRadius = UDim.new(0, 7)

-- قائمة الفواكه التي تم عمل Scan لها (لاختيار ما سيسقط)
local ListHeader = Instance.new("Frame")
ListHeader.Size = UDim2.new(1, -24, 0, 22)
ListHeader.Position = UDim2.fromOffset(12, 134)
ListHeader.BackgroundTransparency = 1
ListHeader.Parent = MainFrame

local ListTitle = Instance.new("TextLabel")
ListTitle.Size = UDim2.new(0.55, 0, 1, 0)
ListTitle.BackgroundTransparency = 1
ListTitle.Font = Enum.Font.GothamBold
ListTitle.Text = "Scanned Fruits (Click to select):"
ListTitle.TextColor3 = Color3.fromRGB(180, 190, 215)
ListTitle.TextSize = 10
ListTitle.TextXAlignment = Enum.TextXAlignment.Left
ListTitle.Parent = ListHeader

local SelectAllBtn = Instance.new("TextButton")
SelectAllBtn.Size = UDim2.fromOffset(65, 20)
SelectAllBtn.Position = UDim2.new(1, -65, 0, 1)
SelectAllBtn.BackgroundColor3 = Color3.fromRGB(30, 38, 60)
SelectAllBtn.Font = Enum.Font.GothamBold
SelectAllBtn.Text = "Select All"
SelectAllBtn.TextColor3 = Color3.fromRGB(0, 229, 255)
SelectAllBtn.TextSize = 10
SelectAllBtn.Parent = ListHeader
Instance.new("UICorner", SelectAllBtn).CornerRadius = UDim.new(0, 5)

local FruitsScroll = Instance.new("ScrollingFrame")
FruitsScroll.Size = UDim2.new(1, -24, 0, 140)
FruitsScroll.Position = UDim2.fromOffset(12, 158)
FruitsScroll.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
FruitsScroll.BorderSizePixel = 0
FruitsScroll.ScrollBarThickness = 4
FruitsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
FruitsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
FruitsScroll.Parent = MainFrame
Instance.new("UICorner", FruitsScroll).CornerRadius = UDim.new(0, 8)
local scrollStroke = Instance.new("UIStroke", FruitsScroll)
scrollStroke.Color = Color3.fromRGB(45, 55, 85)

local scrollLayout = Instance.new("UIListLayout", FruitsScroll)
scrollLayout.Padding = UDim.new(0, 4)
local scrollPad = Instance.new("UIPadding", FruitsScroll)
scrollPad.PaddingTop = UDim.new(0, 5)
scrollPad.PaddingBottom = UDim.new(0, 5)
scrollPad.PaddingLeft = UDim.new(0, 5)
scrollPad.PaddingRight = UDim.new(0, 5)

-- التحكم في عدد النسخ لكل فاكهة
local CountFrame = Instance.new("Frame")
CountFrame.Size = UDim2.new(1, -24, 0, 28)
CountFrame.Position = UDim2.fromOffset(12, 306)
CountFrame.BackgroundColor3 = Color3.fromRGB(20, 25, 42)
CountFrame.Parent = MainFrame
Instance.new("UICorner", CountFrame).CornerRadius = UDim.new(0, 7)

local CountLbl = Instance.new("TextLabel")
CountLbl.Size = UDim2.new(0.6, 0, 1, 0)
CountLbl.Position = UDim2.fromOffset(10, 0)
CountLbl.BackgroundTransparency = 1
CountLbl.Font = Enum.Font.GothamBold
CountLbl.Text = "Amount per fruit: 3"
CountLbl.TextColor3 = Color3.fromRGB(220, 230, 255)
CountLbl.TextSize = 11
CountLbl.TextXAlignment = Enum.TextXAlignment.Left
CountLbl.Parent = CountFrame

local MinusBtn = Instance.new("TextButton")
MinusBtn.Size = UDim2.fromOffset(26, 22)
MinusBtn.Position = UDim2.new(1, -60, 0, 3)
MinusBtn.BackgroundColor3 = Color3.fromRGB(40, 48, 75)
MinusBtn.Font = Enum.Font.GothamBlack
MinusBtn.Text = "-"
MinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinusBtn.TextSize = 14
MinusBtn.Parent = CountFrame
Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 5)

local PlusBtn = Instance.new("TextButton")
PlusBtn.Size = UDim2.fromOffset(26, 22)
PlusBtn.Position = UDim2.new(1, -30, 0, 3)
PlusBtn.BackgroundColor3 = Color3.fromRGB(40, 48, 75)
PlusBtn.Font = Enum.Font.GothamBlack
PlusBtn.Text = "+"
PlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PlusBtn.TextSize = 14
PlusBtn.Parent = CountFrame
Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 5)

MinusBtn.MouseButton1Click:Connect(function()
    rainCountPerFruit = math.max(1, rainCountPerFruit - 1)
    CountLbl.Text = "Amount per fruit: " .. rainCountPerFruit
end)
PlusBtn.MouseButton1Click:Connect(function()
    rainCountPerFruit = math.min(20, rainCountPerFruit + 1)
    CountLbl.Text = "Amount per fruit: " .. rainCountPerFruit
end)

-- زر إسقاط الفواكه (Rain) وزر المسح (Clear)
local RainBtn = Instance.new("TextButton")
RainBtn.Size = UDim2.new(1, -24, 0, 34)
RainBtn.Position = UDim2.fromOffset(12, 342)
RainBtn.BackgroundColor3 = Color3.fromRGB(41, 121, 255)
RainBtn.Font = Enum.Font.GothamBlack
RainBtn.Text = "2. RAIN SELECTED FRUITS"
RainBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RainBtn.TextSize = 12
RainBtn.Parent = MainFrame
Instance.new("UICorner", RainBtn).CornerRadius = UDim.new(0, 7)

local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(1, -24, 0, 28)
ClearBtn.Position = UDim2.fromOffset(12, 382)
ClearBtn.BackgroundColor3 = Color3.fromRGB(30, 35, 55)
ClearBtn.Font = Enum.Font.GothamBold
ClearBtn.Text = "Clear Spawned Fruits"
ClearBtn.TextColor3 = Color3.fromRGB(200, 210, 230)
ClearBtn.TextSize = 11
ClearBtn.Parent = MainFrame
Instance.new("UICorner", ClearBtn).CornerRadius = UDim.new(0, 7)

------------------------------------------------------------------------
-- دوال مساعدة (الحاوية + قائمة الفواكه + التفاعل الوهمي + الإسقاط)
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

    for _, item in ipairs(sorted) do
        local isSel = SelectedFruits[item.storage] == true
        local col = RARITY_COLORS[item.rarity] or Color3.fromRGB(0, 229, 255)

        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1, -6, 0, 26)
        row.BackgroundColor3 = isSel and Color3.fromRGB(32, 45, 72) or Color3.fromRGB(22, 26, 44)
        row.Font = Enum.Font.GothamBold
        row.Text = string.format(" %s  [%s] %s", isSel and "☑" or "☐", RARITY_NAMES[item.rarity] or "Fruit", item.display)
        row.TextColor3 = isSel and col or Color3.fromRGB(160, 170, 195)
        row.TextSize = 11
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.Parent = FruitsScroll
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

        local st = Instance.new("UIStroke", row)
        st.Color = isSel and col or Color3.fromRGB(45, 52, 75)
        st.Thickness = 1

        row.MouseButton1Click:Connect(function()
            SelectedFruits[item.storage] = not SelectedFruits[item.storage]
            refreshFruitListUI()
        end)
    end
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
    SelectAllBtn.Text = anyUnselected and "Unselect" or "Select All"
    refreshFruitListUI()
end)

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
    tool:SetAttribute("VisualRainFruit", true)
    tool.CanBeDropped = false
    tool.Parent = getContainer()

    local dropPos = originPos + Vector3.new(math.random(-45, 45), math.random(75, 115), math.random(-45, 45))
    tool:MoveTo(dropPos)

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
-- دالة الـ Scan من المخزن (نفس طريقة الملف المرفق مع دعم الفلاتر)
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
        return
    end

    local char = plr.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if not hum then
        StatusLbl.Text = "Error: Character not ready!"
        return
    end

    isScanning = true
    ScanBtn.Text = "Scanning..."
    local targets = getFilteredInventoryFruits()

    if #targets == 0 then
        StatusLbl.Text = "No " .. activeFilter .. " fruits found in inventory!"
        ScanBtn.Text = "1. Scan Inventory (" .. activeFilter .. ")"
        isScanning = false
        return
    end

    task.spawn(function()
        for idx, f in ipairs(targets) do
            StatusLbl.Text = string.format("Scanning (%d/%d): %s", idx, #targets, f.DisplayName)

            if not ScannedCache[f.StorageName] then
                -- إخراج الفاكهة من الشنطة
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

                            ScannedCache[f.StorageName] = {
                                model = clone,
                                storage = f.StorageName,
                                display = f.DisplayName,
                                rarity = f.Rarity,
                            }
                            SelectedFruits[f.StorageName] = true

                            -- إرجاع الفاكهة الأصلية للشنطة فوراً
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

        StatusLbl.Text = string.format("Scan done! %d fruits ready.", #targets)
        ScanBtn.Text = "1. Scan Inventory (" .. activeFilter .. ")"
        isScanning = false
    end)
end)

-- زر إسقاط الفواكه المختارة من السماء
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
        StatusLbl.Text = "Select at least 1 scanned fruit first!"
        return
    end

    local origin = char.PrimaryPart.Position
    local total = 0
    for _, item in ipairs(toRain) do
        for _ = 1, rainCountPerFruit do
            local clone = item.model:Clone()
            clone.Name = item.display .. " Fruit"
            attachVisualDialogue(clone)
            dropRainTool(clone, origin)
            total += 1
        end
    end
    StatusLbl.Text = string.format("Rained %d visual 3D fruits!", total)
end)

-- زر مسح الفواكه الوهمية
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
    StatusLbl.Text = "Status: Cleared all visual fruits"
end)
