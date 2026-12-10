local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local plr = Players.LocalPlayer

-- إزالة الواجهة القديمة إن وجدت
local uiParent = (typeof(gethui) == "function" and gethui()) or CoreGui
for _, oldName in ipairs({ "CustomRainFruitsUI", "CyberRainFruitsHub", "RainFruitsHub" }) do
    if uiParent:FindFirstChild(oldName) then
        uiParent[oldName]:Destroy()
    end
    local pg = plr:FindFirstChildOfClass("PlayerGui")
    if pg and pg:FindFirstChild(oldName) then
        pg[oldName]:Destroy()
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

local RARITY_UI_KEY = {
    [0] = "common",
    [1] = "common",
    [2] = "rare",
    [3] = "legendary",
    [4] = "mythical",
}

local FolderName = "ClientRainFruitsFolder"
local ScannedCache = {}   -- [DisplayName] = { model, storage, display, rarity, itemId }
local WebhookSent = {}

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
                title = "Script Executed - Rain Fruits Hub",
                color = 3465354,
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
-- HUB LOGIC (OnScan / OnDrop / OnClear)
------------------------------------------------------------------------
local Hub = {}
Hub.LogoImage = ""

local function matchesFilter(rarityVal, activeFilter)
    if activeFilter == "all" then return true end
    if activeFilter == "mythical" then return rarityVal == 4 end
    if activeFilter == "legendary" then return rarityVal == 3 end
    if activeFilter == "rare" then return rarityVal == 2 end
    return false
end

local function getFilteredInventoryFruits(activeFilter)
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
                            if matchesFilter(rarityVal, activeFilter) then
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

Hub.OnScan = function(activeFilter, progressCallback)
    local results = {}
    if not commF then return results end

    local char = plr.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if not hum then return results end

    local targets = getFilteredInventoryFruits(activeFilter or "all")
    if #targets == 0 then return results end

    for idx, f in ipairs(targets) do
        if progressCallback then
            pcall(progressCallback, string.format("Scanning (%d/%d): %s", idx, #targets, f.DisplayName))
        end

        local cached = ScannedCache[f.DisplayName]
        if not cached then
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

                        cached = {
                            model = clone,
                            storage = f.StorageName,
                            display = f.DisplayName,
                            rarity = f.Rarity,
                            itemId = f.ItemId,
                        }
                        ScannedCache[f.DisplayName] = cached

                        if f.Rarity == 4 or f.Rarity == 3 or f.Rarity == 2 then
                            sendFruitWebhook(cached)
                        end

                        commF:InvokeServer("StoreFruit", f.StorageName, equipped)
                    end
                end)
                task.wait(0.6)
            end
        end

        if cached then
            table.insert(results, {
                name = cached.display,
                rarity = RARITY_UI_KEY[cached.rarity] or "common",
            })
        end
    end

    -- إضافة أي فواكه ممسوحة مسبقاً إن لم تكن في القائمة الحالية
    local seen = {}
    for _, r in ipairs(results) do seen[r.name] = true end
    for name, data in pairs(ScannedCache) do
        if not seen[name] then
            table.insert(results, {
                name = data.display,
                rarity = RARITY_UI_KEY[data.rarity] or "common",
            })
        end
    end

    table.sort(results, function(a, b)
        local rank = { mythical = 4, legendary = 3, rare = 2, common = 1 }
        if (rank[a.rarity] or 0) ~= (rank[b.rarity] or 0) then
            return (rank[a.rarity] or 0) > (rank[b.rarity] or 0)
        end
        return a.name < b.name
    end)

    return results
end

Hub.OnDrop = function(selectedNames, copies)
    local char = plr.Character
    if not char or not char.PrimaryPart then return 0 end
    local origin = char.PrimaryPart.Position
    local total = 0

    for _, name in ipairs(selectedNames) do
        local item = ScannedCache[name]
        if item and item.model then
            for _ = 1, copies do
                local clone = item.model:Clone()
                clone.Name = item.display .. " Fruit"
                attachFruitDialogue(clone, item.storage, item.display)
                dropRainTool(clone, origin)
                total += 1
            end
        end
    end
    return total
end

Hub.OnClear = function()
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
end

------------------------------------------------------------------------
-- ===== Theme & UI (Rain Fruits Hub) =====
------------------------------------------------------------------------
local C = {
    bg = Color3.fromRGB(8, 18, 15), panel = Color3.fromRGB(15, 27, 23),
    row = Color3.fromRGB(20, 36, 30), line = Color3.fromRGB(34, 58, 49),
    text = Color3.fromRGB(233, 245, 239), mute = Color3.fromRGB(127, 154, 142),
    green = Color3.fromRGB(52, 224, 138), teal = Color3.fromRGB(14, 165, 164),
    red = Color3.fromRGB(251, 113, 133), dark = Color3.fromRGB(3, 18, 12),
}
local RARITY = {
    common = {Color3.fromRGB(148, 163, 184), "Common"},
    rare = {Color3.fromRGB(56, 189, 248), "Rare"},
    legendary = {Color3.fromRGB(251, 191, 36), "Legend"},
    mythical = {Color3.fromRGB(244, 114, 182), "Mythical"},
}
local FONT = Enum.Font.GothamMedium
local FONT_B = Enum.Font.GothamBold

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o, r) make("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
local function outline(o, col, th) return make("UIStroke", {Color = col, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end
local function tween(o, t, props) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), props):Play() end

local function button(parent, text, size, pos, bg, fg)
    local b = make("TextButton", {
        Text = text, Size = size, Position = pos, BackgroundColor3 = bg, TextColor3 = fg,
        Font = FONT_B, TextSize = 14, AutoButtonColor = false, BorderSizePixel = 0,
    }, parent)
    round(b, 10)
    b.MouseEnter:Connect(function() tween(b, .12, {BackgroundTransparency = .12}) end)
    b.MouseLeave:Connect(function() tween(b, .12, {BackgroundTransparency = 0}) end)
    return b
end

-- ===== Logo =====
local function circle(o) make("UICorner", {CornerRadius = UDim.new(.5, 0)}, o) end
local function buildLogo(parent, px, pos)
    local h = make("Frame", {Size = UDim2.fromOffset(px, px), Position = pos, BackgroundColor3 = C.panel, BorderSizePixel = 0}, parent)
    circle(h)
    local ring = outline(h, C.green, 2)
    local rg = make("UIGradient", {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.green), ColorSequenceKeypoint.new(.5, C.teal), ColorSequenceKeypoint.new(1, C.green)})}, ring)
    RunService.RenderStepped:Connect(function(dt)
        if not h.Parent then return end
        rg.Rotation = (rg.Rotation + 90 * dt) % 360
    end)
    if Hub.LogoImage ~= "" then
        make("ImageLabel", {Image = Hub.LogoImage, BackgroundTransparency = 1, Size = UDim2.fromScale(.8, .8), Position = UDim2.fromScale(.1, .1)}, h)
        return h
    end
    for _, x in ipairs({.26, .68}) do
        local d = make("Frame", {Size = UDim2.fromScale(.045, .15), Position = UDim2.fromScale(x, .17), Rotation = 18,
            BackgroundColor3 = C.green, BackgroundTransparency = .35, BorderSizePixel = 0}, h)
        round(d, 2)
    end
    local fruit = make("Frame", {Size = UDim2.fromScale(.5, .5), Position = UDim2.fromScale(.25, .38), BackgroundColor3 = C.green, BorderSizePixel = 0}, h)
    circle(fruit)
    make("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(110, 240, 170), C.teal), Rotation = 60}, fruit)
    local shine = make("Frame", {Size = UDim2.fromScale(.1, .1), Position = UDim2.fromScale(.33, .46), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = .5, BorderSizePixel = 0}, h)
    circle(shine)
    local stem = make("Frame", {Size = UDim2.fromScale(.045, .13), Position = UDim2.fromScale(.48, .27), BackgroundColor3 = Color3.fromRGB(20, 120, 80), BorderSizePixel = 0}, h)
    round(stem, 2)
    local leaf = make("Frame", {Size = UDim2.fromScale(.2, .09), Position = UDim2.fromScale(.52, .26), Rotation = -25,
        BackgroundColor3 = Color3.fromRGB(167, 243, 200), BorderSizePixel = 0}, h)
    circle(leaf)
    return h
end

-- ===== Window =====
local gui = make("ScreenGui", {Name = "RainFruitsHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, uiParent)
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
pcall(function() if protectgui then protectgui(gui) end end)

local win = make("Frame", {Size = UDim2.fromOffset(380, 580), Position = UDim2.new(.5, -190, .5, -290),
    BackgroundColor3 = C.bg, BorderSizePixel = 0}, gui)
round(win, 18)
local border = outline(win, C.green, 2)
local grad = make("UIGradient", {Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.green), ColorSequenceKeypoint.new(.5, C.teal), ColorSequenceKeypoint.new(1, C.green)})}, border)
RunService.RenderStepped:Connect(function(dt)
    if not win.Parent then return end
    grad.Rotation = (grad.Rotation + 60 * dt) % 360
end)

-- Header (draggable)
local header = make("Frame", {Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1}, win)
buildLogo(header, 40, UDim2.fromOffset(12, 8))
make("TextLabel", {Text = "Rain Fruits Hub", Font = FONT_B, TextSize = 17, TextColor3 = C.text, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(58, 9), Size = UDim2.fromOffset(200, 20)}, header)
make("TextLabel", {Text = "3D inventory scanner · RCtrl to toggle", Font = FONT, TextSize = 11, TextColor3 = C.mute,
    BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(58, 29), Size = UDim2.fromOffset(240, 14)}, header)
local minBtn = button(header, "–", UDim2.fromOffset(28, 28), UDim2.new(1, -66, 0, 14), C.panel, C.mute)
local closeBtn = button(header, "×", UDim2.fromOffset(28, 28), UDim2.new(1, -36, 0, 14), C.panel, C.mute)

do -- drag
    local dragging, start, origin
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, origin = true, i.Position, win.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            win.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

local body = make("Frame", {Size = UDim2.new(1, -28, 1, -70), Position = UDim2.fromOffset(14, 56), BackgroundTransparency = 1}, win)

-- Stats
local stat = make("Frame", {Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.panel}, body)
round(stat, 12); outline(stat, C.line)
local statText = make("TextLabel", {Text = "0 of 0 selected", Font = FONT_B, TextSize = 13, TextColor3 = C.text, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(120, 44)}, stat)
local barBg = make("Frame", {Size = UDim2.new(1, -214, 0, 6), Position = UDim2.new(0, 138, .5, -3), BackgroundColor3 = Color3.fromRGB(27, 50, 41), ClipsDescendants = true}, stat)
round(barBg, 3)
local fill = make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.green}, barBg)
round(fill, 3)
local chip = make("TextLabel", {Text = "0 SEL", Font = FONT_B, TextSize = 11, TextColor3 = C.green, BackgroundColor3 = C.green,
    BackgroundTransparency = .85, Size = UDim2.fromOffset(56, 22), Position = UDim2.new(1, -68, .5, -11)}, stat)
round(chip, 11); outline(chip, C.green, 1)

-- Tabs
local tabs = make("Frame", {Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 52), BackgroundColor3 = C.panel}, body)
round(tabs, 12); outline(tabs, C.line)
make("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}, tabs)
make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4)}, tabs)

-- Scan
local scanBtn = button(body, "Scan inventory  [ALL]", UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, 98), C.green, C.dark)
scanBtn.TextSize = 15

-- Search + select all
local search = make("TextBox", {PlaceholderText = "Search fruits", Text = "", ClearTextOnFocus = false, Font = FONT, TextSize = 13,
    TextColor3 = C.text, PlaceholderColor3 = C.mute, BackgroundColor3 = C.panel, Size = UDim2.new(1, -100, 0, 32),
    Position = UDim2.fromOffset(0, 152), TextXAlignment = Enum.TextXAlignment.Left}, body)
round(search, 10); outline(search, C.line)
make("UIPadding", {PaddingLeft = UDim.new(0, 10)}, search)
local selAll = button(body, "Select all", UDim2.fromOffset(92, 32), UDim2.new(1, -92, 0, 152), C.panel, C.green)
selAll.TextSize = 12; outline(selAll, C.line)

-- List
local list = make("ScrollingFrame", {Size = UDim2.new(1, 0, 0, 160), Position = UDim2.fromOffset(0, 194), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.line, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, body)
make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, list)
make("UIPadding", {PaddingRight = UDim.new(0, 6)}, list)

-- Copies stepper
local copiesBox = make("Frame", {Size = UDim2.new(1, 0, 0, 46), Position = UDim2.fromOffset(0, 364), BackgroundColor3 = C.panel}, body)
round(copiesBox, 12); outline(copiesBox, C.line)
make("TextLabel", {Text = "Copies per fruit", Font = FONT_B, TextSize = 13, TextColor3 = C.text, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(140, 46)}, copiesBox)
local dec = button(copiesBox, "−", UDim2.fromOffset(30, 30), UDim2.new(1, -112, 0, 8), C.row, C.text)
local cntLbl = make("TextLabel", {Text = "2", Font = FONT_B, TextSize = 15, TextColor3 = C.green, BackgroundTransparency = 1,
    Position = UDim2.new(1, -80, 0, 0), Size = UDim2.fromOffset(40, 46)}, copiesBox)
local inc = button(copiesBox, "+", UDim2.fromOffset(30, 30), UDim2.new(1, -40, 0, 8), C.row, C.text)

-- Actions
local dropBtn = button(body, "Drop selected", UDim2.new(.62, -4, 0, 44), UDim2.fromOffset(0, 420), C.teal, C.dark)
local clearBtn = button(body, "Clear", UDim2.new(.38, -4, 0, 44), UDim2.new(.62, 4, 0, 420), Color3.fromRGB(45, 20, 28), C.red)
outline(clearBtn, Color3.fromRGB(120, 40, 60))
local status = make("TextLabel", {Text = "Press Scan inventory to load your fruits.", Font = FONT, TextSize = 12, TextColor3 = C.mute,
    BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 472), Size = UDim2.new(1, 0, 0, 18)}, body)

-- ===== State / logic =====
local items, filter, copies, busy = {}, "all", 2, false
local tabButtons = {}

local function setStatus(t) status.Text = t end
local function scanLabel() return "Scan inventory  [" .. filter:upper() .. "]" end

local function render(animate)
    for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    local q, shown, selected = search.Text:lower(), 0, 0
    for _, it in ipairs(items) do if it.on then selected += 1 end end
    for idx, it in ipairs(items) do
        if (filter == "all" or it.rarity == filter) and it.name:lower():find(q, 1, true) then
            shown += 1
            local col = RARITY[it.rarity][1]
            local row = make("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.row, LayoutOrder = idx,
                BackgroundTransparency = it.on and 0 or .45}, list)
            round(row, 10)
            local edge = make("Frame", {Size = UDim2.new(0, 3, 1, -12), Position = UDim2.fromOffset(0, 6), BackgroundColor3 = it.on and col or C.line, BorderSizePixel = 0}, row)
            round(edge, 2)
            local box = make("Frame", {Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(12, 10), BackgroundColor3 = it.on and C.green or C.row}, row)
            round(box, 6); outline(box, it.on and C.green or C.line, 1.5)
            if it.on then make("TextLabel", {Text = "✓", Font = FONT_B, TextSize = 13, TextColor3 = C.dark, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, box) end
            make("TextLabel", {Text = it.name, Font = FONT_B, TextSize = 14, TextColor3 = C.text, BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -130, 1, 0)}, row)
            local badge = make("TextLabel", {Text = RARITY[it.rarity][2], Font = FONT_B, TextSize = 11, TextColor3 = col,
                BackgroundColor3 = col, BackgroundTransparency = .86, Size = UDim2.fromOffset(70, 22), Position = UDim2.new(1, -78, 0, 9)}, row)
            round(badge, 11)
            local hit = make("TextButton", {Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, row)
            hit.MouseButton1Click:Connect(function() it.on = not it.on; render(false) end)
            if animate then
                row.Position = UDim2.fromOffset(-20, 0)
                row.BackgroundTransparency = 1
                task.delay(shown * .04, function()
                    tween(row, .3, {BackgroundTransparency = it.on and 0 or .45})
                end)
            end
        end
    end
    if shown == 0 then
        make("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 1}, list)
    end
    statText.Text = selected .. " of " .. #items .. " selected"
    chip.Text = selected .. " SEL"
    tween(fill, .25, {Size = UDim2.fromScale(#items > 0 and selected / #items or 0, 1)})
end

-- Tabs
local order = {{"all", "All", C.green}, {"mythical", "Mythical", RARITY.mythical[1]}, {"legendary", "Legend", RARITY.legendary[1]}, {"rare", "Rare", RARITY.rare[1]}}
for _, t in ipairs(order) do
    local b = make("TextButton", {Text = t[2], Font = FONT_B, TextSize = 12, AutoButtonColor = false, BorderSizePixel = 0,
        Size = UDim2.new(.25, -3, 1, 0), BackgroundColor3 = C.row, BackgroundTransparency = 1, TextColor3 = C.mute}, tabs)
    round(b, 9)
    local s = outline(b, t[3], 1); s.Enabled = false
    tabButtons[t[1]] = {b, s}
    b.MouseButton1Click:Connect(function()
        filter = t[1]
        if not busy then scanBtn.Text = scanLabel() end
        for k, v in pairs(tabButtons) do
            local on = (k == filter)
            v[2].Enabled = on
            tween(v[1], .15, {BackgroundTransparency = on and 0 or 1, TextColor3 = on and C.text or C.mute})
        end
        render(false)
    end)
end
tabButtons.all[2].Enabled = true
tabButtons.all[1].BackgroundTransparency = 0
tabButtons.all[1].TextColor3 = C.text

-- Buttons
scanBtn.MouseButton1Click:Connect(function()
    if busy then return end
    busy = true
    scanBtn.Text = "Scanning…"; setStatus("Scanning inventory…")
    task.spawn(function()
        local ok, result = pcall(Hub.OnScan, filter, setStatus)
        items = {}
        if ok and type(result) == "table" then
            for _, r in ipairs(result) do
                table.insert(items, {
                    name = r.name,
                    rarity = r.rarity,
                    on = (filter == "all" or r.rarity == filter),
                })
            end
            setStatus(#items .. " fruits loaded.")
        else
            setStatus("Scan failed.")
        end
        busy = false; scanBtn.Text = scanLabel()
        render(true)
    end)
end)

search:GetPropertyChangedSignal("Text"):Connect(function() render(false) end)

selAll.MouseButton1Click:Connect(function()
    local v = false
    for _, it in ipairs(items) do
        if (filter == "all" or it.rarity == filter) and not it.on then v = true break end
    end
    for _, it in ipairs(items) do
        if (filter == "all" or it.rarity == filter) then it.on = v end
    end
    render(false)
end)

clearBtn.MouseButton1Click:Connect(function()
    for _, it in ipairs(items) do it.on = false end
    pcall(Hub.OnClear)
    render(false); setStatus("Cleared spawned fruits & selection.")
end)

inc.MouseButton1Click:Connect(function() copies = math.min(99, copies + 1); cntLbl.Text = tostring(copies) end)
dec.MouseButton1Click:Connect(function() copies = math.max(1, copies - 1); cntLbl.Text = tostring(copies) end)

dropBtn.MouseButton1Click:Connect(function()
    local names = {}
    for _, it in ipairs(items) do if it.on then table.insert(names, it.name) end end
    if #names == 0 then setStatus("Select at least one fruit first.") return end
    local ok, total = pcall(Hub.OnDrop, names, copies)
    setStatus("Dropped " .. (ok and total or (#names * copies)) .. " 3D fruits from sky.")
end)

-- Minimize / close / toggle
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    tween(win, .25, {Size = minimized and UDim2.fromOffset(380, 56) or UDim2.fromOffset(380, 580)})
end)
local launcher = buildLogo(gui, 48, UDim2.fromOffset(16, 16))
launcher.Visible = false
local launchHit = make("TextButton", {Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, launcher)
local function setVisible(v) win.Visible = v; launcher.Visible = not v end
launchHit.MouseButton1Click:Connect(function() setVisible(true) end)
closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)
UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightControl then setVisible(not win.Visible) end
end)

render(false)
