local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local plr = Players.LocalPlayer
local playerGui = plr:WaitForChild("PlayerGui")

-- تنظيف الواجهة القديمة
for _, container in ipairs({ CoreGui, playerGui }) do
    if container:FindFirstChild("ModernRainFruitsUI") then
        container.ModernRainFruitsUI:Destroy()
    end
end

-- استدعاء موديولات اللعبة
local commF, ItemId, ItemConfig, ItemReplicationService, KEYS, DialogueController
pcall(function() commF = ReplicatedStorage.Remotes.CommF_ end)
pcall(function() ItemId = require(ReplicatedStorage.Economy.ItemId) end)
pcall(function() ItemConfig = require(ReplicatedStorage.ItemConfig) end)
pcall(function() ItemReplicationService = require(ReplicatedStorage.ItemReplicationService) end)
pcall(function() KEYS = require(ReplicatedStorage.ItemReplicationService.KEYS) end)
pcall(function() DialogueController = require(ReplicatedStorage:FindFirstChild("DialogueController")) end)

local replicatedFruits = playerGui:FindFirstChild("__ReplicatedFruits") or Instance.new("Folder")
replicatedFruits.Name = "__ReplicatedFruits"
replicatedFruits.Parent = playerGui

local FolderName = "ModernClientRainFruits"
local ScannedModels = {}
local isScanning = false

------------------------------------------------------------------------
-- الواجهة (UI)
------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModernRainFruitsUI"
ScreenGui.ResetOnSpawn = false
pcall(function() if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end end)
pcall(function() if protectgui then protectgui(ScreenGui) end end)
ScreenGui.Parent = (typeof(gethui) == "function" and gethui()) or CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 26)
MainFrame.BackgroundTransparency = 0.08
MainFrame.Position = UDim2.new(0.4, 0, 0.35, 0)
MainFrame.Size = UDim2.new(0, 260, 0, 180)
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
Title.Text = "3D FRUIT SCAN & RAIN"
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
StatusLbl.Position = UDim2.new(0, 12, 0, 32)
StatusLbl.Size = UDim2.new(1, -24, 0, 22)
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.Text = "Ready to scan inventory fruits"
StatusLbl.TextColor3 = Color3.fromRGB(0, 229, 255)
StatusLbl.TextSize = 11
StatusLbl.TextWrapped = true
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left

local function makeBtn(text, yPos, bgColor, textColor)
    local btn = Instance.new("TextButton")
    btn.Parent = MainFrame
    btn.BackgroundColor3 = bgColor
    btn.Position = UDim2.new(0.08, 0, 0, yPos)
    btn.Size = UDim2.new(0.84, 0, 0, 38)
    btn.Font = Enum.Font.GothamBold
    btn.Text = text
    btn.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 7)
    c.Parent = btn
    return btn
end

local ScanRainBtn = makeBtn("Scan Inv & Rain 3D Fruits", 64, Color3.fromRGB(0, 165, 210))
local ClearBtn = makeBtn("Clear Spawned Fruits", 114, Color3.fromRGB(30, 35, 55), Color3.fromRGB(200, 210, 230))

------------------------------------------------------------------------
-- دوال التفاعل (DialogueController)
------------------------------------------------------------------------
local function getPrimeTool(fruitName)
    local base = fruitName:match("^(.+)%-%1$") or fruitName
    local plain = base:match("^(.-)%s*%(") or base
    for _, name in ipairs({ base .. " Fruit", fruitName .. " Fruit", plain .. "-" .. plain .. " Fruit", plain .. " Fruit" }) do
        for _, holder in ipairs({ plr.Backpack, plr.Character }) do
            if holder then
                local tool = holder:FindFirstChild(name)
                if tool and tool:IsA("Tool") and not tool:GetAttribute("X10Fake") then
                    return tool
                end
            end
        end
    end
    return nil
end

local function attachFakeFruitDialogue(arg, storageName, displayName)
    if not DialogueController or not commF then return end
    local str3, str4
    if displayName == "Dragon (East)" then
        str3 = "Dragon-Dragon"; str4 = "East"
    elseif displayName == "Dragon (West)" then
        str3 = "Dragon-Dragon"; str4 = "West"
    else
        str3 = storageName; str4 = nil
    end

    local function fn18(arg4)
        return (arg4:match("^(.+)%-") or arg4):gsub("_", " ")
    end

    local function fn19()
        task.spawn(function()
            local character = plr.Character
            local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
            local animator = humanoid and humanoid:FindFirstChildWhichIsA("Animator")
            if humanoid and animator then
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://10851812420"
                local v5 = animator:LoadAnimation(animation)
                v5.Priority = Enum.AnimationPriority.Action
                v5:Play()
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
            local flag4 = arg.Parent == character and arg or nil
            if flag4 and flag4:IsA("Tool") then flag4:Destroy() end
            if primeTool then
                if str4 then commF:InvokeServer("SwitchFruit", str3, str4) else commF:InvokeServer("SwitchFruit", str3) end
            else
                pcall(function() if str4 then commF:InvokeServer("SwitchFruit", str3, str4) else commF:InvokeServer("SwitchFruit", str3) end end)
            end
        end)
    end

    arg.Activated:Connect(function()
        pcall(function()
            if DialogueController.Active then return end
            local v5 = DialogueController.new()
            v5:setTitle("Blox Fruit")
            v5:addPage("Main", function(arg4)
                arg4:addText("What do you wish to do with this Blox Fruit?<AnimateYield=3>")
                arg4:addOptionType("Chat", function(arg5)
                    arg5:setText("Eat")
                    arg5:jumpToPage(function(arg6)
                        local str5 = ""
                        pcall(function() str5 = plr.Data.DevilFruit.Value end)
                        if str5 == "" then
                            fn19(); arg6:addText("[Eating Blox Fruit.]"); arg6:advanceAfterDelay(1.5); return
                        end
                        local str6 = "><Color=/> with <Color=Yellow><" .. displayName .. "><Color=/>. Are you sure?"
                        arg6:addText("This will replace your <Color=Yellow><" .. fn18(str5) .. str6)
                        arg6:addOptionType("Chat", function(arg7)
                            arg7:setText("Confirm")
                            arg7:jumpToPage(function(arg8) fn19(); arg8:addText("[Eating Blox Fruit.]"); arg8:advanceAfterDelay(1.5) end)
                        end)
                        arg6:addOptionType("Chat", function(arg7)
                            arg7:setText("Cancel")
                            arg7:jumpToPage(function(arg8) arg8:addText("..."); arg8:advanceAfterDelay(0.3) end)
                        end)
                    end)
                end)
                arg4:addOptionType("Chat", function(arg5)
                    arg5:setText("Drop")
                    arg5:jumpToPage(function(arg6)
                        task.spawn(function()
                            task.wait()
                            local character = plr.Character
                            local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
                            local flag4 = arg.Parent == character and arg or nil
                            if not flag4 or not flag4:IsA("Tool") or not humanoid then return end
                            local handle = flag4:FindFirstChild("Handle")
                            local hrp = character:FindFirstChild("HumanoidRootPart")
                            local cFrame = handle and handle.CFrame or (hrp and hrp.CFrame)
                            humanoid:UnequipTools()
                            task.wait(0.1)
                            flag4.CanBeDropped = true
                            flag4.Parent = workspace
                            if handle and cFrame then handle.CFrame = cFrame * CFrame.new(0, 0, -1.5); handle.CanCollide = true end
                            local flag5 = false
                            local connection3
                            connection3 = RunService.Heartbeat:Connect(function()
                                if flag5 then return end
                                local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
                                if not humanoidRootPart or not handle or not handle.Parent then connection3:Disconnect(); return end
                                if (humanoidRootPart.Position - handle.Position).Magnitude < 3.5 then
                                    flag5 = true; connection3:Disconnect(); task.wait(0.1)
                                    if handle then handle.CanCollide = false end
                                    flag4.CanBeDropped = false
                                    flag4.Parent = plr.Backpack
                                    task.wait()
                                    humanoid:EquipTool(flag4)
                                end
                            end)
                        end)
                        arg6:addText("[Blox Fruit dropped.]"); arg6:advanceAfterDelay(1.5)
                    end)
                end)
                arg4:addOptionType("Chat", function(arg5)
                    arg5:setText("Store")
                    arg5:jumpToPage(function(arg6)
                        task.spawn(function()
                            local success = pcall(function()
                                local toolToStore = getPrimeTool(str3) or arg
                                commF:InvokeServer("StoreFruit", str3, toolToStore)
                            end)
                            if success then arg6:addText("[Blox Fruit stored.]") else arg6:addText("[Failed to store fruit.]") end
                            arg6:advanceAfterDelay(1.5)
                        end)
                    end)
                end)
            end)
            v5:build()
            DialogueController.start(v5)
        end)
    end)
end

------------------------------------------------------------------------
-- جلب الفواكه من المخزن (بطريقتين لضمان العمل دائماً)
------------------------------------------------------------------------
local function getInventoryFruits()
    local list = {}
    local seen = {}

    -- الطريقة الأولى: ItemReplicationService (نفس الملف المرفق)
    pcall(function()
        if ItemReplicationService and KEYS and ItemConfig then
            local items = ItemReplicationService:GetItems(KEYS.IS_OWNED)
            if type(items) == "table" then
                for _, item in pairs(items) do
                    if item.Value == true and item.ItemId then
                        local okCfg, cfg = pcall(function() return ItemConfig.tryGet(item.ItemId) end)
                        if okCfg and type(cfg) == "table" and cfg.Display and cfg.Display.Category == "Blox Fruit" then
                            if cfg.Index and cfg.Index.IdType == "PhysicalMoveset" then
                                local storageKey = cfg.Index.StorageKey
                                local dispName = (cfg.Display.Name and cfg.Display.Name ~= "") and cfg.Display.Name or storageKey
                                if storageKey and not seen[storageKey] then
                                    seen[storageKey] = true
                                    table.insert(list, {
                                        Name = storageKey,
                                        DisplayName = dispName,
                                    })
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    -- الطريقة الثانية: Remotes.CommF_ الاحتياطية في حال لم تُرجع الأولى شيئاً
    if #list == 0 and commF then
        pcall(function()
            local inv = commF:InvokeServer("getInventory")
            if type(inv) == "table" then
                for _, v in pairs(inv) do
                    if type(v) == "table" and (v.Type == "Blox Fruit" or v.Type == "Fruit") then
                        local storageKey = v.Name
                        local dispName = storageKey:match("^(.+)%-%1$") or storageKey
                        if storageKey and not seen[storageKey] then
                            seen[storageKey] = true
                            table.insert(list, {
                                Name = storageKey,
                                DisplayName = dispName,
                            })
                        end
                    end
                end
            end
        end)
    end

    return list
end

-- دالة مساعدة لاستنساخ الأداة بعد إمساكها وحفظها
local function cloneAndCacheEquippedTool(tool, storageName, displayName, humanoid, shouldStoreBack)
    pcall(function()
        humanoid:EquipTool(tool)
        task.wait(0.85)
        local charModel = workspace:FindFirstChild("Characters") and workspace.Characters:FindFirstChild(plr.Name)
        local equippedTool = (charModel and (charModel:FindFirstChild(tool.Name) or charModel:FindFirstChild(displayName .. " Fruit"))) or tool

        if equippedTool then
            local clone2 = equippedTool:Clone()
            clone2.Name = storageName
            local fruit = clone2:FindFirstChild("Fruit")
            local rootPart = fruit and fruit:FindFirstChild("RootPart")
            if rootPart then
                for _, descendant in ipairs(fruit:GetDescendants()) do
                    if descendant:IsA("BasePart") and descendant ~= rootPart then
                        if not descendant:FindFirstChildWhichIsA("WeldConstraint") then
                            local weldConstraint = Instance.new("WeldConstraint")
                            weldConstraint.Part0 = rootPart
                            weldConstraint.Part1 = descendant
                            weldConstraint.Parent = descendant
                        end
                    end
                end
            end
            clone2.Parent = replicatedFruits
            ScannedModels[storageName] = { model = clone2, storage = storageName, display = displayName }
        end

        if shouldStoreBack and commF then
            commF:InvokeServer("StoreFruit", storageName, equippedTool or tool)
        end
    end)
end

local function scanAndCacheAllFruits()
    local character = plr.Character or plr.CharacterAdded:Wait()
    local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
    if not humanoid then
        StatusLbl.Text = "Character Humanoid not found!"
        return
    end

    -- 1. فحص أي فاكهة موجودة مسبقاً في الشنطة (Backpack)
    for _, item in ipairs(plr.Backpack:GetChildren()) do
        if item:IsA("Tool") and item.Name:find("Fruit") and not item:GetAttribute("X10Fake") then
            local dispName = item.Name:gsub(" Fruit$", "")
            local storageName = item:GetAttribute("OriginalName") or (dispName .. "-" .. dispName)
            StatusLbl.Text = "Scanning backpack: " .. dispName
            cloneAndCacheEquippedTool(item, storageName, dispName, humanoid, false)
        end
    end

    -- 2. إخراج الفواكه من المخزن (Storage) وعمل Scan لها ثم إرجاعها
    if not commF then return end
    local inv = getInventoryFruits()
    if #inv == 0 then
        StatusLbl.Text = "No stored fruits found!"
        return
    end

    StatusLbl.Text = string.format("Found %d fruits in storage...", #inv)
    task.wait(0.3)

    for idx, v6 in ipairs(inv) do
        local name = v6.Name
        local displayName = v6.DisplayName or name
        StatusLbl.Text = string.format("Scanning (%d/%d): %s", idx, #inv, displayName)

        local cached = replicatedFruits:FindFirstChild(name)
        if cached then
            ScannedModels[name] = { model = cached, storage = name, display = displayName }
        else
            pcall(function() commF:InvokeServer("LoadFruit", name) end)
            local foundTool = nil
            local now = tick()
            while tick() - now < 3 do
                for _, child in ipairs(plr.Backpack:GetChildren()) do
                    if child:IsA("Tool") and not child:GetAttribute("X10Fake") then
                        if child.Name == (displayName .. " Fruit")
                            or child.Name == (name .. " Fruit")
                            or child:GetAttribute("OriginalName") == name
                            or child.Name:lower():find(displayName:lower(), 1, true) then
                            foundTool = child
                            break
                        end
                    end
                end
                if foundTool then break end
                task.wait(0.1)
            end

            if foundTool then
                cloneAndCacheEquippedTool(foundTool, name, displayName, humanoid, true)
                task.wait(0.6)
            end
        end
    end
end

------------------------------------------------------------------------
-- إسقاط الفواكه المستنسخة من الجو (Rain Fruits)
------------------------------------------------------------------------
local function dropRainFruit(itemData, originPos)
    local container = workspace:FindFirstChild(FolderName)
    if not container then
        container = Instance.new("Folder")
        container.Name = FolderName
        container.Parent = workspace
    end

    local clone = itemData.model:Clone()
    clone.Name = itemData.display .. " Fruit"
    clone:SetAttribute("X10Fake", true)
    clone.CanBeDropped = false
    attachFakeFruitDialogue(clone, itemData.storage, itemData.display)
    clone.Parent = container

    local targetPos = originPos + Vector3.new(math.random(-45, 45), math.random(70, 110), math.random(-45, 45))
    clone:MoveTo(targetPos)

    local function playFruitAnim()
        local fruit = clone:FindFirstChild("Fruit")
        if not fruit then return end
        local ac = fruit:FindFirstChildWhichIsA("AnimationController")
        if not ac then return end
        local animator = ac:FindFirstChildWhichIsA("Animator") or Instance.new("Animator", ac)
        local anim = fruit:FindFirstChildWhichIsA("Animation", true)
        if anim then
            local track = animator:LoadAnimation(anim)
            track.Looped = true
            track:Play()
        end
    end
    playFruitAnim()
    clone.Equipped:Connect(playFruitAnim)

    local handle = clone:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then
        handle.Anchored = false
        handle.CanCollide = true

        local picked = false
        handle.Touched:Connect(function(otherPart)
            if picked then return end
            local char = plr.Character
            if char and otherPart:IsDescendantOf(char) then
                picked = true
                handle.CanCollide = false
                clone.Parent = plr.Backpack
                local hum = char:FindFirstChildWhichIsA("Humanoid")
                if hum then
                    hum:EquipTool(clone)
                end
            end
        end)
    end
end

------------------------------------------------------------------------
-- أزرار التشغيل
------------------------------------------------------------------------
ScanRainBtn.MouseButton1Click:Connect(function()
    if isScanning then return end
    isScanning = true

    task.spawn(function()
        local ok, err = pcall(function()
            scanAndCacheAllFruits()

            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            local count = 0
            for _, itemData in pairs(ScannedModels) do
                for _ = 1, 3 do
                    dropRainFruit(itemData, hrp.Position)
                    count += 1
                end
            end

            if count > 0 then
                StatusLbl.Text = string.format("Rained %d modern 3D fruits!", count)
            else
                StatusLbl.Text = "Scan finished: 0 fruits found!"
            end
        end)
        if not ok then
            StatusLbl.Text = "Error: " .. tostring(err):sub(1, 35)
        end
        isScanning = false
    end)
end)

ClearBtn.MouseButton1Click:Connect(function()
    pcall(function()
        if workspace:FindFirstChild(FolderName) then
            workspace[FolderName]:Destroy()
        end
        for _, containerObj in ipairs({ plr.Backpack, plr.Character }) do
            if containerObj then
                for _, child in ipairs(containerObj:GetChildren()) do
                    if child:IsA("Tool") and child:GetAttribute("X10Fake") then
                        child:Destroy()
                    end
                end
            end
        end
        StatusLbl.Text = "Cleared all spawned fruits"
    end)
end)
