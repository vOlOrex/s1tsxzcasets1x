local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local plr = Players.LocalPlayer

-- إزالة الواجهة القديمة إن وجدت
if CoreGui:FindFirstChild("ModernRainFruitsUI") then
    CoreGui.ModernRainFruitsUI:Destroy()
end

-- استدعاء موديولات اللعبة الحديثة (نفس طريقة السكربت المرفق)
local commF, ItemId, ItemConfig, ItemReplicationService, KEYS, DialogueController
pcall(function() commF = ReplicatedStorage.Remotes.CommF_ end)
pcall(function() ItemId = require(ReplicatedStorage.Economy.ItemId) end)
pcall(function() ItemConfig = require(ReplicatedStorage.ItemConfig) end)
pcall(function() ItemReplicationService = require(ReplicatedStorage.ItemReplicationService) end)
pcall(function() KEYS = require(ReplicatedStorage.ItemReplicationService.KEYS) end)
pcall(function() DialogueController = require(ReplicatedStorage:FindFirstChild("DialogueController")) end)

-- قائمة الفواكه الحديثة في اللعبة
local MODERN_FRUITS = {
    { "Spin", 0 }, { "Smoke", 0 }, { "Blade", 0 }, { "Bomb", 0 }, { "Spike", 0 }, { "Rocket", 0 },
    { "Sand", 1 }, { "Ice", 1 }, { "Flame", 1 }, { "Dark", 1 }, { "Eagle", 1 },
    { "Light", 2 }, { "Rubber", 2 }, { "Magma", 2 },
    { "Buddha", 3 }, { "Portal", 3 }, { "Lightning", 3 }, { "Pain", 3 },
    { "Shadow", 4 }, { "Control", 4 }, { "Tiger", 4 }, { "Gravity", 4 }, { "Dragon (East)", 4 },
    { "Gas", 4 }, { "Kitsune", 4 }, { "Dough", 4 }, { "Yeti", 4 }, { "Dragon (West)", 4 },
    { "T-Rex", 4 }, { "Mammoth", 4 }, { "Spirit", 4 }, { "Venom", 4 },
}

local RARITY_COLORS = {
    [0] = Color3.fromRGB(179, 179, 179),
    [1] = Color3.fromRGB(92, 140, 211),
    [2] = Color3.fromRGB(140, 82, 255),
    [3] = Color3.fromRGB(213, 43, 228),
    [4] = Color3.fromRGB(255, 50, 50),
}

local FolderName = "ModernClientRainFruits"
local ScannedCache = {}
local isScanning = false

------------------------------------------------------------------------
-- إنشاء الواجهة (UI)
------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModernRainFruitsUI"
ScreenGui.Parent = CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 26)
MainFrame.BackgroundTransparency = 0.08
MainFrame.Position = UDim2.new(0.4, 0, 0.32, 0)
MainFrame.Size = UDim2.new(0, 250, 0, 205)
MainFrame.Active = true
MainFrame.Draggable = true

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = MainFrame

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(0, 229, 255)
Stroke.Thickness = 2
Stroke.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 12, 0, 4)
Title.Size = UDim2.new(1, -40, 0, 28)
Title.Font = Enum.Font.GothamBlack
Title.Text = "MODERN FRUIT RAIN [SCAN]"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = MainFrame
CloseBtn.BackgroundTransparency = 1
CloseBtn.Position = UDim2.new(1, -30, 0, 2)
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 70, 90)
CloseBtn.TextSize = 14
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Parent = MainFrame
StatusLbl.BackgroundTransparency = 1
StatusLbl.Position = UDim2.new(0, 12, 0, 30)
StatusLbl.Size = UDim2.new(1, -24, 0, 18)
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.Text = "Status: Ready to scan"
StatusLbl.TextColor3 = Color3.fromRGB(0, 229, 255)
StatusLbl.TextSize = 11
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left

local function makeBtn(text, yPos, bgColor, textColor)
    local btn = Instance.new("TextButton")
    btn.Parent = MainFrame
    btn.BackgroundColor3 = bgColor
    btn.Position = UDim2.new(0.08, 0, 0, yPos)
    btn.Size = UDim2.new(0.84, 0, 0, 36)
    btn.Font = Enum.Font.GothamBold
    btn.Text = text
    btn.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 7)
    c.Parent = btn
    return btn
end

local ScanRainBtn = makeBtn("1. Scan Inv & Rain 3D Models", 56, Color3.fromRGB(0, 165, 210))
local AllModernBtn = makeBtn("2. Rain All 32 Modern Fruits", 102, Color3.fromRGB(41, 121, 255))
local ClearBtn = makeBtn("Clear Spawned Fruits", 148, Color3.fromRGB(30, 35, 55), Color3.fromRGB(200, 210, 230))

------------------------------------------------------------------------
-- دوال الاستخراج والـ Scan من ملفات اللعبة الحديثة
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

-- استخراج صورة الفاكهة الحديثة من ItemConfig
local function resolveModernSprite(fruitName)
    if not ItemId or not ItemConfig then return nil end
    local candidates = { fruitName .. "-" .. fruitName, fruitName }
    if fruitName:find("Dragon") then
        table.insert(candidates, 1, "Dragon-Dragon")
    end
    for _, key in ipairs(candidates) do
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
    return nil
end

-- ربط قائمة التفاعل الأصلية (Eat / Drop / Store) بالفاكهة الوهمية عند إمساكها
local function attachModernDialogue(tool, storageName, displayName)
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

-- دالة إسقاط الفاكهة في الجو وتفعيل اللمس والأنيميشن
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

        -- تشغيل أنيميشن الفاكهة إن وجد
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

        -- التقاط الفاكهة عند لمسها
        local debounce = false
        handle.Touched:Connect(function(hit)
            if debounce then return end
            local char = plr.Character
            if char and hit:IsDescendantOf(char) then
                debounce = true
                handle.CanCollide = false
                tool.Parent = plr.Backpack
                local hum = char:FindFirstChildWhichIsA("Humanoid")
                if hum then
                    hum:EquipTool(tool)
                end
                task.wait(1)
                debounce = false
            end
        end)
    end
end

-- بناء مجسم 3D حديث مزود بصورة الفاكهة من ItemConfig (للفواكه غير الموجودة في المخزن)
local function buildModernSpriteTool(fruitName, rarityVal)
    local tool = Instance.new("Tool")
    tool.Name = fruitName .. " Fruit"
    tool.RequiresHandle = true

    local col = RARITY_COLORS[rarityVal] or Color3.fromRGB(0, 229, 255)
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(2.2, 2.2, 2.2)
    handle.Shape = Enum.PartType.Ball
    handle.Material = Enum.Material.Neon
    handle.Color = col
    handle.TopSurface = Enum.SurfaceType.Smooth
    handle.BottomSurface = Enum.SurfaceType.Smooth
    handle.Parent = tool

    local light = Instance.new("PointLight")
    light.Color = col
    light.Range = 10
    light.Brightness = 1.5
    light.Parent = handle

    local sprite = resolveModernSprite(fruitName)
    if sprite and sprite.Image and sprite.Image ~= "" then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 65, 0, 65)
        bb.AlwaysOnTop = false
        bb.Parent = handle

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.fromScale(1, 1)
        img.BackgroundTransparency = 1
        img.Image = sprite.Image
        img.ImageRectOffset = sprite.ImageRectOffset or Vector2.new(0, 0)
        img.ImageRectSize = sprite.ImageRectSize or Vector2.new(0, 0)
        img.Parent = bb
    end

    attachModernDialogue(tool, fruitName .. "-" .. fruitName, fruitName)
    return tool
end

-- عمل Scan لمخزن اللاعب (ItemReplicationService) وسحب الموديلات 3D الحقيقية الحديثة
local function scanInventoryModernModels()
    local scanned = {}
    if not ItemReplicationService or not KEYS or not ItemConfig or not commF then
        return scanned
    end

    local ok, invFruits = pcall(function()
        local list = {}
        local items = ItemReplicationService:GetItems(KEYS.IS_OWNED)
        if type(items) == "table" then
            for _, item in pairs(items) do
                if item.Value == true and item.ItemId then
                    local okCfg, cfg = pcall(function() return ItemConfig.tryGet(item.ItemId) end)
                    if okCfg and type(cfg) == "table" and cfg.Display and cfg.Display.Category == "Blox Fruit" then
                        if cfg.Index and cfg.Index.IdType == "PhysicalMoveset" then
                            table.insert(list, {
                                StorageName = cfg.Index.StorageKey,
                                DisplayName = cfg.Display.Name or cfg.Index.StorageKey,
                            })
                        end
                    end
                end
            end
        end
        return list
    end)

    if not ok or #invFruits == 0 then return scanned end

    local char = plr.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if not hum then return scanned end

    for idx, f in ipairs(invFruits) do
        StatusLbl.Text = string.format("Scanning (%d/%d): %s", idx, #invFruits, f.DisplayName)
        if ScannedCache[f.StorageName] then
            table.insert(scanned, ScannedCache[f.StorageName])
        else
            pcall(function() commF:InvokeServer("LoadFruit", f.StorageName) end)
            local foundTool = nil
            local t0 = tick()
            while tick() - t0 < 2.5 do
                foundTool = plr.Backpack:FindFirstChild(f.DisplayName .. " Fruit")
                    or plr.Backpack:FindFirstChild(f.StorageName .. " Fruit")
                if foundTool then break end
                task.wait(0.1)
            end

            if foundTool then
                hum:EquipTool(foundTool)
                task.wait(0.6)
                local charFolder = workspace:FindFirstChild("Characters") and workspace.Characters:FindFirstChild(plr.Name)
                local equipped = (charFolder and (charFolder:FindFirstChild(f.DisplayName .. " Fruit") or charFolder:FindFirstChild(f.StorageName .. " Fruit"))) or foundTool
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
                    ScannedCache[f.StorageName] = { model = clone, storage = f.StorageName, display = f.DisplayName }
                    table.insert(scanned, ScannedCache[f.StorageName])
                end
                -- إرجاع الفاكهة الأصلية للمخزن فوراً
                pcall(function() commF:InvokeServer("StoreFruit", f.StorageName, foundTool) end)
                task.wait(0.4)
            end
        end
    end

    return scanned
end

------------------------------------------------------------------------
-- أزرار التشغيل
------------------------------------------------------------------------
ScanRainBtn.MouseButton1Click:Connect(function()
    if isScanning then return end
    isScanning = true
    pcall(function()
        local char = plr.Character
        if not char or not char.PrimaryPart then
            StatusLbl.Text = "Status: Character not found!"
            isScanning = false
            return
        end

        StatusLbl.Text = "Scanning inventory 3D models..."
        local models = scanInventoryModernModels()

        if #models == 0 then
            StatusLbl.Text = "No fruits in inv! Dropping all 32..."
            local origin = char.PrimaryPart.Position
            for _, info in ipairs(MODERN_FRUITS) do
                local tool = buildModernSpriteTool(info[1], info[2])
                dropRainTool(tool, origin)
            end
        else
            local origin = char.PrimaryPart.Position
            for _, item in ipairs(models) do
                -- إسقاط 3 نسخ من كل فاكهة حديثة تم عمل Scan لها
                for _ = 1, 3 do
                    local clone = item.model:Clone()
                    clone.Name = item.display .. " Fruit"
                    attachModernDialogue(clone, item.storage, item.display)
                    dropRainTool(clone, origin)
                end
            end
            StatusLbl.Text = string.format("Rained %d scanned 3D models!", #models * 3)
        end
    end)
    isScanning = false
end)

AllModernBtn.MouseButton1Click:Connect(function()
    pcall(function()
        local char = plr.Character
        if not char or not char.PrimaryPart then return end
        local origin = char.PrimaryPart.Position
        for _, info in ipairs(MODERN_FRUITS) do
            local tool = buildModernSpriteTool(info[1], info[2])
            dropRainTool(tool, origin)
        end
        StatusLbl.Text = "Rained all 32 modern fruits!"
    end)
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
        StatusLbl.Text = "Status: Cleared all fake fruits"
    end)
end)
