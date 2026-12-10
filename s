local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local plr = Players.LocalPlayer

-- إزالة الواجهة القديمة إن وجدت
local uiParent = (typeof(gethui) == "function" and gethui()) or CoreGui
if uiParent:FindFirstChild("CustomRainFruitsUI") then
    uiParent.CustomRainFruitsUI:Destroy()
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
local commF, ItemId, ItemConfig, ItemReplicationService, KEYS, DialogueController
pcall(function() commF = ReplicatedStorage.Remotes.CommF_ end)
pcall(function() ItemId = require(ReplicatedStorage.Economy.ItemId) end)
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
local ScannedCache = {}
local SelectedFruits = {}
local WebhookSent = {}
local activeFilter = "All"
local rainCountPerFruit = 3
local isScanning = false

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
-- دوال استخراج الصورة وبيانات الـ 3D وإرسال الويب هوك للفواكه
------------------------------------------------------------------------
local function getAssetNumericId(assetStr)
    if type(assetStr) ~= "string" then return nil end
    return assetStr:match("%d+")
end

local function resolveDiscordImageUrl(itemIdVal, storageName)
    local assetId = nil
    pcall(function()
        if ItemConfig and itemIdVal then
            local cfg = ItemConfig.tryGet(itemIdVal)
            if type(cfg) == "table" and cfg.Display and type(cfg.Display.Sprite) == "table" and cfg.Display.Sprite.Image then
                assetId = getAssetNumericId(cfg.Display.Sprite.Image)
            end
        end
    end)

    if not assetId and ItemId and ItemConfig and storageName then
        pcall(function()
            local idObj = ItemId.getId(storageName, "PhysicalMoveset"):asNullable()
            local id = type(idObj) == "table" and (idObj.ItemId or idObj.Id) or idObj
            local cfg = id and ItemConfig.tryGet(id)
            if type(cfg) == "table" and cfg.Display and type(cfg.Display.Sprite) == "table" and cfg.Display.Sprite.Image then
                assetId = getAssetNumericId(cfg.Display.Sprite.Image)
            end
        end)
    end

    if not assetId or not httpRequest then return nil end

    local imgUrl = nil
    pcall(function()
        local res = httpRequest({
            Url = "https://thumbnails.roblox.com/v1/assets?assetIds=" .. assetId .. "&size=420x420&format=Png&isCircular=false",
            Method = "GET",
        })
        if res and res.Body then
            local decoded = HttpService:JSONDecode(res.Body)
            if decoded and decoded.data and decoded.data[1] and decoded.data[1].imageUrl then
                imgUrl = decoded.data[1].imageUrl
            end
        end
    end)
    return imgUrl
end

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
            local imageUrl = resolveDiscordImageUrl(fruitData.itemId, fruitData.storage)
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

            if imageUrl then
                embed.thumbnail = { url = imageUrl }
                embed.image = { url = imageUrl }
            end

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

local ScanBtn = Instance.new("TextButton")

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
        ScanBtn.Text = "1. Scan Inventory (" .. activeFilter .. ")"
        StatusLbl.Text = "Filter set to: " .. activeFilter
    end)
end
updateFilterVisuals()

ScanBtn.Size = UDim2.new(1, -24, 0, 32)
ScanBtn.Position = UDim2.fromOffset(12, 94)
ScanBtn.BackgroundColor3 = Color3.fromRGB(0, 165, 210)
ScanBtn.Font = Enum.Font.GothamBold
ScanBtn.Text = "1. Scan Inventory (" .. activeFilter .. ")"
ScanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ScanBtn.TextSize = 12
ScanBtn.Parent = MainFrame
Instance.new("UICorner", ScanBtn).CornerRadius = UDim.new(0, 7)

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

-- البحث عن أداة البريم (Perm) الحقيقية إن وجدت في الشنطة أو الشخصية (نفس طريقة الملف المرفق)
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

-- تفعيل التقاط الفاكهة من الأرض بالمسافة وإمساكها في اليد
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

-- قائمة التفاعل الأصلية (Eat / Drop / Store) مع دعم تفعيل الفاكهة البريم عند الأكل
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
                    -- إذا كان اللاعب يمتلك البريم يتم تفعيله مباشرة عبر SwitchFruit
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
-- تحديث قائمة الفواكه في الواجهة
------------------------------------------------------------------------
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

                            -- إرسال للويب هوك تلقائياً إذا كانت Mythical أو Legendary أو Rare
                            if f.Rarity == 4 or f.Rarity == 3 or f.Rarity == 2 then
                                sendFruitWebhook(fruitData)
                            end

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
            attachFruitDialogue(clone, item.storage, item.display)
            dropRainTool(clone, origin)
            total += 1
        end
    end
    StatusLbl.Text = string.format("Rained %d 3D fruits!", total)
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
    StatusLbl.Text = "Status: Cleared all spawned fruits"
end)
