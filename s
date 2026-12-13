
        MiscPage_Visual = UI.page("MiscPage_Visual", "VISUAL", "Only you can see it but still cool")
        EatFruitAnim = Instance.new("Animation")
        EatFruitAnim.AnimationId = "rbxassetid://10851812420"
        EatGiftAnim = Instance.new("Animation")
        EatGiftAnim.AnimationId = "rbxassetid://11918289365"
        FruitFakeData = ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
        FakeToolToName = {}
        for _, fruit in pairs(FruitFakeData) do
            reg.fakeToolToName = FakeToolToName
            reg.fakeToolToName[mysplit(fruit.Name, "-")[1] .. " Fruit"] = fruit.Name
        end
        function GetRealNameFromFakeName(fakeName)
            for fakeToolName, realName in pairs(FakeToolToName) do
                if not string.find(fakeName, fakeToolName) then
                    continue
                end
                return realName
            end
        end
        function GetIconFromRealName(realName)
            for _, fruit in pairs(FruitFakeData) do
                if fruit.Name ~= realName then
                    continue
                end
                return fruit.Icon
            end
        end
        function GetIconFromModule(name)
            local sprite1 = name .. "1.png"
            local sprite = name .. "2.png"
            for image, frames in pairs(SpritesheetsModule) do
                local sheetImage = image
                for frameName, rect in pairs(frames) do
                    if not (frameName == sprite1 or frameName == sprite) then
                        continue
                    end
                    return sheetImage, rect
                end
            end
            return nil, nil
        end
        reg.fakeToolToName, reg.junk5, junkA, junkB = nil
        reg.hotFeatures = "Hot Features 🔥"
        local miscPage_Visual = MiscPage_Visual
                local buttons = table.create(19)
        local hoHoIslandButton = { [1] = "HoHo Island" }
        hoHoIslandButton[2] = function()
            if workspace:FindFirstChild("HOHOISLANDV4") then
                return window:Nof("Sail To Find HoHo's One Piece", 1, { [1] = "Ok" }, AlimiGirlPfp())
            end
            window:Nof("Sail To Find HoHo's One Piece", 1, { [1] = "Ok" }, AlimiGirlPfp())
            local hohoIsland = game:GetObjects("rbxassetid://18535850688")[1]
            hohoIsland:SetPrimaryPartCFrame(CFrame.new(-5003, 15, 2522))
            hohoIsland.Parent = workspace
        end
        local rainFruitV2Button = {
            [1] = "Rain Fruit V2",
            [2] = function()
                local dropFruit, realName
                if not _G.heheGameObject then
                    local assets = game:GetObjects("rbxassetid://96375671161494")[1]
                    for index, fruit in pairs(assets.Fruits:GetChildren()) do
                        dropFruit = index
                        fruit.ToolTip = "modded by Hоhо hub!"
                        realName = GetRealNameFromFakeName(fruit.Name)
                        if realName then
                            local image, rect = GetIconFromModule(realName)
                            fruit.TextureId = image
                            fruit:SetAttribute("ImageRectOffset", Vector2.new(rect[1], rect[2]))
                            fruit:SetAttribute("ImageRectSize", Vector2.new(rect[3], rect[4]))
                        end
                        fruit.Handle.CanCollide = true
                        fruit.Handle.CanTouch = true
                        local uwuowo = Instance.new("NumberValue")
                        uwuowo.Name = "uwuowo"
                        uwuowo.Parent = fruit
                    end
                    for index, gift in pairs(assets.Gifts:GetChildren()) do
                        dropFruit = index
                        gift.ToolTip = "modded by Hоhо hub!"
                        local image, rect = GetIconFromModule(gift.Name)
                        gift.TextureId = image
                        gift:SetAttribute("ImageRectOffset", Vector2.new(rect[1], rect[2]))
                        gift:SetAttribute("ImageRectSize", Vector2.new(rect[3], rect[4]))
                        gift.Handle.CanCollide = true
                        gift.Handle.CanTouch = true
                        local giftUwuowo = Instance.new("NumberValue")
                        giftUwuowo.Name = "uwuowo"
                        giftUwuowo.Parent = gift
                    end
                    _G.heheGameObject = assets
                end
                dropFruit = nil
                dropFruit = function(tool)
                    realName = 1016276778
                    coroutine.wrap(function()
                        local folder = Instance.new("Folder", tool)
                        mouse.Button1Down:Connect(function()
                            if folder.Parent and folder.Parent.Parent and folder.Parent.Parent == plr.Character then
                                local dialogue = { Title = "Fruit System" }
                                dialogue.Get = function(_)
                                    local prompt = { Text = { [1] = "What do you wish to do with this fruit?" } }
                                    local eatOption = { Label = "Eat" }
                                    eatOption.Text = { [1] = "Eating fruit." }
                                    eatOption.JumpTo = function()
                                        plr.Character.Humanoid:LoadAnimation(EatFruitAnim):Play()
                                        game.Debris:AddItem(folder.Parent, 2.5)
                                        delay(2, function()
                                            local originalName = folder.Parent:GetAttribute("OriginalName")
                                            local tool = GetTool("Blox Fruit")
                                            GetIconFromRealName(originalName)
                                            ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
                                            local switched = false
                                            for _, fruit in pairs(ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)) do
                                                if fruit.Name ~= originalName then
                                                    continue
                                                end
                                                if not fruit.HasPermanent then
                                                    continue
                                                end
                                                ReplicatedStorage.Remotes.CommF_:InvokeServer("SwitchFruit", originalName)
                                                switched = true
                                                break
                                            end
                                            if not switched then
                                                NotificationModule.Display(NotificationModule.new("<Color=Green>Blox Fruit <" .. originalName .. "> activated.<Color=/>"))
                                                local image, rect = GetIconFromModule("Permanent " .. originalName)
                                                tool.TextureId = image
                                                tool:SetAttribute("ImageRectOffset", Vector2.new(rect[1], rect[2]))
                                                tool:SetAttribute("ImageRectSize", Vector2.new(rect[3], rect[4]))
                                            end
                                        end)
                                        return { Text = { [1] = "Eating fruit." } }
                                    end
                                    prompt.Option1 = eatOption
                                    local dropOption = { Label = "Drop" }
                                    dropOption.Text = { [1] = "Fruit droped!" }
                                    dropOption.JumpTo = function()
                                        local clone = _G.heheGameObject.Fruits:FindFirstChild(folder.Parent.Name):Clone()
                                        dropFruit(clone)
                                        clone.Parent = workspace
                                        clone.Handle.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
                                        folder.Parent:Destroy()
                                        return { Text = { [1] = "Fruit droped!" } }
                                    end
                                    prompt.Option2 = dropOption
                                    local storeOption = { Label = "Store" }
                                    storeOption.Text = { [1] = "Fruit stored!" }
                                    storeOption.JumpTo = function()
                                        folder.Parent:Destroy()
                                        NotificationModule.Display(NotificationModule.new("Fruit stored."))
                                        plr.PlayerGui.Main.InventoryContainer:SetAttribute("totalNew", (plr.PlayerGui.Main.InventoryContainer:GetAttribute("totalNew") or 0) + 1)
                                        return { Text = { [1] = "Fruit stored!" } }
                                    end
                                    prompt.Option3 = storeOption
                                    return prompt
                                end
                                DialogueController.start(dialogue)
                            end
                        end)
                        folder.Parent.Handle.Touched:Connect(function(hit)
                            if folder.Parent.Parent ~= workspace then
                                return
                            end
                            if game.Players.LocalPlayer.Name ~= hit.Parent.Name then
                                return
                            else
                                folder.Parent.Parent = game.Players.LocalPlayer.Backpack
                                equiptool(folder.Parent.Name)
                                return
                            end
                        end)
                    end)()
                    tool.Parent = workspace
                    tool.Handle.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(math.random(-50, 50), 60, math.random(-50, 50))
                    if not tool:FindFirstChild("Fruit") or not tool.Fruit:FindFirstChild("AnimationController") or not tool.Fruit:FindFirstChild("Idle") then
                        if not tool:FindFirstChild("Fruit") then
                            return
                        elseif not tool.Fruit:FindFirstChild("AnimationController") then
                            return
                        elseif not tool.Fruit:FindFirstChild("Animation") then
                            return
                        else
                            tool.Fruit.AnimationController:LoadAnimation(tool.Fruit.Animation):Play()
                            return
                        end
                    end
                    tool.Fruit.AnimationController:LoadAnimation(tool.Fruit.Idle):Play()
                end
                for _, fruit in pairs(_G.heheGameObject.Fruits:GetChildren()) do
                    local fruit = fruit:Clone()
                    dropFruit(fruit)
                    wait()
                end
            end,
        }
        local rainGiftButton = { [1] = "Rain Gift" }
        rainGiftButton[2] = function()
            if not _G.heheGameObject then
                local assets = game:GetObjects("rbxassetid://120899973769983")[1]
                for _, fruit in pairs(assets.Fruits:GetChildren()) do
                    fruit.ToolTip = "modded by Hоhо hub!"
                    local realNameFromFakeName = GetRealNameFromFakeName(fruit.Name)
                    if realNameFromFakeName then
                        local image, rect = GetIconFromModule(realNameFromFakeName)
                        fruit.TextureId = image
                        fruit:SetAttribute("ImageRectOffset", Vector2.new(rect[1], rect[2]))
                        fruit:SetAttribute("ImageRectSize", Vector2.new(rect[3], rect[4]))
                    end
                    fruit.Handle.CanCollide = true
                    fruit.Handle.CanTouch = true
                    local uwuowo = Instance.new("NumberValue")
                    uwuowo.Name = "uwuowo"
                    uwuowo.Parent = fruit
                end
                for _, gift in pairs(assets.Gifts:GetChildren()) do
                    gift.ToolTip = "modded by Hоhо hub!"
                    local image, rect = GetIconFromModule(gift.Name)
                    gift.TextureId = image
                    gift:SetAttribute("ImageRectOffset", Vector2.new(rect[1], rect[2]))
                    gift:SetAttribute("ImageRectSize", Vector2.new(rect[3], rect[4]))
                    gift.Handle.CanCollide = true
                    gift.Handle.CanTouch = true
                    local uwuowo = Instance.new("NumberValue")
                    uwuowo.Name = "uwuowo"
                    uwuowo.Parent = gift
                end
                _G.heheGameObject = assets
            end
            local giveFruit = nil
            giveFruit = function(tool)
                coroutine.wrap(function()
                    local folder = Instance.new("Folder", tool)
                    mouse.Button1Down:Connect(function()
                        if folder.Parent and folder.Parent.Parent and folder.Parent.Parent == plr.Character then
                            local dialogue = { Title = "Fruit System" }
                            dialogue.Get = function(_)
                                local prompt = { Text = { [1] = "What do you wish to do with this fruit?" } }
                                local eatOption = { Label = "Eat" }
                                eatOption.Text = { [1] = "Eating fruit." }
                                eatOption.JumpTo = function()
                                    plr.Character.Humanoid:LoadAnimation(EatFruitAnim):Play()
                                    game.Debris:AddItem(folder.Parent, 2.5)
                                    delay(2, function()
                                        local attr = folder.Parent:GetAttribute("OriginalName")
                                        local tool = GetTool("Blox Fruit")
                                        GetIconFromRealName(attr)
                                        ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
                                        local switched = false
                                        for _, fruit in pairs(ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)) do
                                            if fruit.Name ~= attr then
                                                continue
                                            end
                                            if not fruit.HasPermanent then
                                                continue
                                            end
                                            ReplicatedStorage.Remotes.CommF_:InvokeServer("SwitchFruit", attr)
                                            switched = true
                                            break
                                        end
                                        if not switched then
                                            NotificationModule.Display(NotificationModule.new("<Color=Green>Blox Fruit <" .. attr .. "> activated.<Color=/>"))
                                            local image, rect = GetIconFromModule("Permanent " .. attr)
                                            tool.TextureId = image
                                            tool:SetAttribute("ImageRectOffset", Vector2.new(rect[1], rect[2]))
                                            tool:SetAttribute("ImageRectSize", Vector2.new(rect[3], rect[4]))
                                        end
                                    end)
                                    return { Text = { [1] = "Eating fruit." } }
                                end
                                prompt.Option1 = eatOption
                                local dropOption = { Label = "Drop" }
                                dropOption.Text = { [1] = "Fruit droped!" }
                                dropOption.JumpTo = function()
                                    local clone = _G.heheGameObject.Fruits:FindFirstChild(folder.Parent.Name):Clone()
                                    giveFruit(clone)
                                    clone.Parent = workspace
                                    clone.Handle.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
                                    folder.Parent:Destroy()
                                    return { Text = { [1] = "Fruit droped!" } }
                                end
                                prompt.Option2 = dropOption
                                local storeOption = { Label = "Store" }
                                storeOption.Text = { [1] = "Fruit stored!" }
                                storeOption.JumpTo = function()
                                    folder.Parent:Destroy()
                                    NotificationModule.Display(NotificationModule.new("Fruit stored."))
                                    plr.PlayerGui.Main.InventoryContainer:SetAttribute("totalNew", (plr.PlayerGui.Main.InventoryContainer:GetAttribute("totalNew") or 0) + 1)
                                    return { Text = { [1] = "Fruit stored!" } }
                                end
                                prompt.Option3 = storeOption
                                return prompt
                            end
                            DialogueController.start(dialogue)
                        end
                    end)
                    folder.Parent.Handle.Touched:Connect(function(hit)
                        if folder.Parent.Parent == workspace and game.Players.LocalPlayer.Name == hit.Parent.Name then
                            folder.Parent.Parent = game.Players.LocalPlayer.Backpack
                            equiptool(folder.Parent.Name)
                        end
                    end)
                end)()
                tool.Parent = game.Players.LocalPlayer.Backpack
                if not tool:FindFirstChild("Fruit") or not tool.Fruit:FindFirstChild("AnimationController") or not tool.Fruit:FindFirstChild("Idle") then
                    if not tool:FindFirstChild("Fruit") then
                        return
                    elseif not tool.Fruit:FindFirstChild("AnimationController") then
                        return
                    elseif not tool.Fruit:FindFirstChild("Animation") then
                        return
                    else
                        tool.Fruit.AnimationController:LoadAnimation(tool.Fruit.Animation):Play()
                        return
                    end
                end
                tool.Fruit.AnimationController:LoadAnimation(tool.Fruit.Idle):Play()
            end
            local dropGift = nil
            dropGift = function(gift)
                coroutine.wrap(function()
                    local folder = Instance.new("Folder", gift)
                    mouse.Button1Down:Connect(function()
                        if folder.Parent and folder.Parent.Parent and folder.Parent.Parent == plr.Character then
                            local dialogue = { Title = "Holiday Gift" }
                            dialogue.Get = function(_)
                                local prompt = { Text = { [1] = "What do you wish to do with this Gift?" } }
                                local openOption = { Label = "Open" }
                                openOption.Text = { [1] = "Opening Gift." }
                                openOption.JumpTo = function()
                                    plr.Character.Humanoid:LoadAnimation(EatGiftAnim):Play()
                                    game.Debris:AddItem(folder.Parent, 1.5)
                                    delay(1.2, function()
                                        local clone = _G.heheGameObject.Fruits:GetChildren()[math.random(1, #_G.heheGameObject.Fruits:GetChildren())]:Clone()
                                        NotificationModule.Display(NotificationModule.new("<Color=Yellow>Received gift <" .. clone.Name .. "> from Hоhо hub!<Color=/>"))
                                        giveFruit(clone)
                                    end)
                                    return { Text = { [1] = "Opening gift." } }
                                end
                                prompt.Option1 = openOption
                                local dropOption = { Label = "Drop" }
                                dropOption.Text = { [1] = "Gift droped!" }
                                dropOption.JumpTo = function()
                                    local clone = _G.heheGameObject.Gifts:FindFirstChild(folder.Parent.Name):Clone()
                                    dropGift(clone)
                                    clone.Parent = workspace
                                    clone.Handle.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
                                    folder.Parent:Destroy()
                                    return { Text = { [1] = "Gift droped!" } }
                                end
                                prompt.Option2 = dropOption
                                local storeOption = { Label = "Store" }
                                storeOption.Text = { [1] = "Gift stored!" }
                                storeOption.JumpTo = function()
                                    folder.Parent:Destroy()
                                    NotificationModule.Display(NotificationModule.new("Gift stored."))
                                    plr.PlayerGui.Main.InventoryContainer:SetAttribute("totalNew", (plr.PlayerGui.Main.InventoryContainer:GetAttribute("totalNew") or 0) + 1)
                                    return { Text = { [1] = "Gift stored!" } }
                                end
                                prompt.Option3 = storeOption
                                return prompt
                            end
                            DialogueController.start(dialogue)
                        end
                    end)
                    folder.Parent.Handle.Touched:Connect(function(hit)
                        if folder.Parent.Parent == workspace and game.Players.LocalPlayer.Name == hit.Parent.Name then
                            folder.Parent.Parent = game.Players.LocalPlayer.Backpack
                            equiptool(folder.Parent.Name)
                        end
                    end)
                end)()
                gift.Parent = workspace
                gift.Handle.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(math.random(-50, 50), 60, math.random(-50, 50))
            end
            for i = 1, 4 do
                for _, gift in pairs(_G.heheGameObject.Gifts:GetChildren()) do
                    dropGift((gift:Clone()))
                    wait()
                end
            end
        end
        local fruitGiftsButton = {
            "Fruit Gifts",
            function()
                local addFruitMenu
                if not _G.listmodeo then
                    local assets = game:GetObjects("rbxassetid://15672696121")[1]
                    local fruitsByName = {}
                    for index, child in pairs(assets:GetChildren()) do
                        addFruitMenu = index
                        child.Grip = CFrame.new(0, 0, 0, 1, 0, 0, 0, -4.37113883e-08, -1, 0, 1, -4.37113883e-08)
                        child.ToolTip = "modded by Hоhо hub!"
                        local handle = child.Handle
                        handle.Massless = true
                        handle.CanCollide = true
                        handle.CanTouch = true
                        for _, descendant in pairs(child.Fruit:GetDescendants()) do
                            if not descendant:IsA("BasePart") and not descendant:IsA("MeshPart") then
                                continue
                            end
                            local handleWeldConstraint = Instance.new("WeldConstraint")
                            handleWeldConstraint.Parent = handle
                            handleWeldConstraint.Part0 = handle
                            handleWeldConstraint.Part1 = descendant
                        end
                        fruitsByName[child.Name] = child
                    end
                    _G.listmodeo = fruitsByName
                end
                local dialogueController = DialogueController or require(game:GetService("ReplicatedStorage"):WaitForChild("DialogueController"))
                addFruitMenu = nil
                addFruitMenu = function(tool)
                    coroutine.wrap(function()
                        local junkA = 40854350
                        local localScript = Instance.new("LocalScript", tool)
                        mouse.Button1Down:Connect(function()
                            local junkB = nil
                            if localScript.Parent.Parent ~= plr.Character then
                                return
                            end
                            local dialogue = { Title = "Fruit System" }
                            dialogue.Get = function(_)
                                junkB = 913642131
                                local prompt = { Text = { [1] = "What do you wish to do with this fruit?" } }
                                local junkC = 418216229
                                local eatOption = { Label = "Eat" }
                                eatOption.Text = { [1] = "Eating fruit." }
                                eatOption.JumpTo = function()
                                    plr.Character.Humanoid:LoadAnimation(EatFruitAnim):Play()
                                    game.Debris:AddItem(localScript.Parent, 2.5)
                                    delay(2, function()
                                        local realNameFromFakeName = GetRealNameFromFakeName(localScript.Parent.Name)
                                        local tool = GetTool("Blox Fruit")
                                        local iconFromRealName = GetIconFromRealName(realNameFromFakeName)
                                        ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
                                        local switched = false
                                        for _, fruit in pairs(ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)) do
                                            if fruit.Name ~= realNameFromFakeName then
                                                continue
                                            end
                                            if not fruit.HasPermanent then
                                                continue
                                            end
                                            ReplicatedStorage.Remotes.CommF_:InvokeServer("SwitchFruit", realNameFromFakeName)
                                            switched = true
                                        end
                                        if switched then
                                            return
                                        end
                                        NotificationModule.Display(NotificationModule.new("<Color=Green>Blox Fruit <" .. realNameFromFakeName .. "> activated.<Color=/>"))
                                        tool.TextureId = iconFromRealName.Image
                                        tool:SetAttribute("ImageRectOffset", iconFromRealName.ImageRectOffset)
                                        tool:SetAttribute("ImageRectSize", iconFromRealName.ImageRectSize)
                                    end)
                                    return { Text = { [1] = "Eating fruit." } }
                                end
                                prompt.Option1 = eatOption
                                local dropOption = { Label = "Drop" }
                                dropOption.Text = { [1] = "Fruit droped!" }
                                dropOption.JumpTo = function()
                                    local clone = _G.listmodeo[localScript.Parent.Name]:Clone()
                                    addFruitMenu(clone)
                                    clone.Parent = workspace
                                    clone.Handle.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
                                    localScript.Parent:Destroy()
                                    return { Text = { [1] = "Fruit droped!" } }
                                end
                                prompt.Option2 = dropOption
                                local junkD = nil
                                local storeOption = { Label = "Store" }
                                storeOption.Text = { [1] = "Fruit stored!" }
                                storeOption.JumpTo = function()
                                    junkD = 324580493
                                    localScript.Parent:Destroy()
                                    NotificationModule.Display(NotificationModule.new("Fruit stored."))
                                    if junkA ~= 40854350 then
                                        junkC = junkC - 23
                                        junkA = 572430628
                                        junkD = junkD + 977
                                        junkB = junkB - 1307
                                    else
                                        plr.PlayerGui.Main.InventoryContainer:SetAttribute("totalNew", (plr.PlayerGui.Main.InventoryContainer:GetAttribute("totalNew") or 0) + 1)
                                    end
                                    return { Text = { [1] = "Fruit stored!" } }
                                end
                                prompt.Option3 = storeOption
                                return prompt
                            end
                            dialogueController:Start(dialogue)
                        end)
                        localScript.Parent.Handle.Touched:Connect(function(hit)
                            if localScript.Parent.Parent == workspace and game.Players.LocalPlayer.Name == hit.Parent.Name then
                                localScript.Parent.Parent = game.Players.LocalPlayer.Backpack
                                equiptool(localScript.Parent.Name)
                            end
                        end)
                    end)()
                end
                for _, fruit in pairs(_G.listmodeo) do
                    local clone = fruit:Clone()
                    addFruitMenu(clone)
                    clone.Parent = game.Players.LocalPlayer.Backpack
                    NotificationModule.Display(NotificationModule.new("<Color=Yellow>Received gift <" .. clone.Name .. "> from Hоhо hub!<Color=/>"))
                    NotificationModule.Display(NotificationModule.new("<Color=Blue>Check <Backpack> to equip your new fruit!<Color=/>"))
                    wait()
                end
            end,
        }
        local rainFruitButton = { [1] = "Rain Fruit" }
        rainFruitButton[2] = function()
            if not _G.v2listmodeo then
                local fruitsByName = {}
                for _, child in pairs(game:GetObjects("rbxassetid://15755557937")[1]:GetChildren()) do
                    for _, descendant in pairs(child:GetDescendants()) do
                        if descendant:IsA("WeldConstraint") then
                            descendant.Enabled = true
                            continue
                        end
                        if descendant:IsA("Weld") then
                            descendant.Enabled = true
                        elseif descendant:IsA("Motor6D") then
                            descendant.Enabled = true
                        end
                    end
                    child.ToolTip = "modded by Hоhо hub!"
                    local handle = child:FindFirstChild("Handle ") or child:FindFirstChild("Handle")
                    handle.Name = "Handle"
                    handle.CanCollide = true
                    handle.CanTouch = true
                    handle.Anchored = false
                    fruitsByName[child.Name] = child
                end
                _G.v2listmodeo = fruitsByName
            end
            local addFruitMenu = nil
            addFruitMenu = function(tool)
                coroutine.wrap(function()
                    local localScript = Instance.new("LocalScript", tool)
                    mouse.Button1Down:Connect(function()
                        if localScript.Parent.Parent ~= plr.Character then
                            return
                        end
                        local dialogue = { Title = "Fruit System" }
                        dialogue.Get = function(_)
                            local prompt = { Text = { [1] = "What do you wish to do with this fruit?" } }
                            local eatOption = { Label = "Eat" }
                            eatOption.Text = { [1] = "Eating fruit." }
                            eatOption.JumpTo = function()
                                plr.Character.Humanoid:LoadAnimation(EatFruitAnim):Play()
                                game.Debris:AddItem(localScript.Parent, 2.5)
                                delay(2, function()
                                    local realNameFromFakeName = GetRealNameFromFakeName(localScript.Parent.Name)
                                    local tool = GetTool("Blox Fruit")
                                    local iconFromRealName = GetIconFromRealName(realNameFromFakeName)
                                    ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
                                    local switched = false
                                    for _, fruit in pairs(ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)) do
                                        if fruit.Name ~= realNameFromFakeName then
                                            continue
                                        end
                                        if not fruit.HasPermanent then
                                            continue
                                        end
                                        ReplicatedStorage.Remotes.CommF_:InvokeServer("SwitchFruit", realNameFromFakeName)
                                        switched = true
                                    end
                                    if not switched then
                                        NotificationModule.Display(NotificationModule.new("<Color=Green>Blox Fruit <" .. realNameFromFakeName .. "> activated.<Color=/>"))
                                        tool.TextureId = iconFromRealName.Image
                                        tool:SetAttribute("ImageRectOffset", iconFromRealName.ImageRectOffset)
                                        tool:SetAttribute("ImageRectSize", iconFromRealName.ImageRectSize)
                                    end
                                end)
                                return { Text = { [1] = "Eating fruit." } }
                            end
                            prompt.Option1 = eatOption
                            local dropOption = { Label = "Drop" }
                            dropOption.Text = { [1] = "Fruit droped!" }
                            dropOption.JumpTo = function()
                                local clone = Lighting.FruitList:FindFirstChild(localScript.Parent.Name):Clone()
                                addFruitMenu(clone)
                                clone.Parent = workspace
                                clone.Handle.CFrame = plr.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
                                localScript.Parent:Destroy()
                                return { Text = { [1] = "Fruit droped!" } }
                            end
                            prompt.Option2 = dropOption
                            local storeOption = { Label = "Store" }
                            storeOption.Text = { [1] = "Fruit stored!" }
                            storeOption.JumpTo = function()
                                localScript.Parent:Destroy()
                                NotificationModule.Display(NotificationModule.new("Fruit stored."))
                                plr.PlayerGui.Main.InventoryContainer:SetAttribute("totalNew", (plr.PlayerGui.Main.InventoryContainer:GetAttribute("totalNew") or 0) + 1)
                                return { Text = { [1] = "Fruit stored!" } }
                            end
                            prompt.Option3 = storeOption
                            return prompt
                        end
                        DialogueController.start(dialogue)
                    end)
                    localScript.Parent.Handle.Touched:Connect(function(hit)
                        if localScript.Parent.Parent == workspace and plr.Name == hit.Parent.Name then
                            localScript.Parent.Parent = plr.Backpack
                            equiptool(localScript.Parent.Name)
                        end
                    end)
                end)()
                tool.Parent = workspace
                tool.Handle.CFrame = plr.Character.HumanoidRootPart.CFrame * CFrame.new(math.random(-30, 30), 30, math.random(-30, 30))
                if tool:FindFirstChild("Fruit") and tool.Fruit:FindFirstChildOfClass("Animation") then
                    tool.Fruit:FindFirstChildOfClass("AnimationController"):LoadAnimation(tool.Fruit:FindFirstChildOfClass("Animation")):Play()
                end
            end
            for _, fruit in pairs(_G.v2listmodeo) do
                local clone = fruit:Clone()
                addFruitMenu(clone)
                clone.Parent = workspace
                clone.Handle.CFrame = plr.Character.HumanoidRootPart.CFrame * CFrame.new(math.random(-30, 30), 30, math.random(-30, 30))
                wait()
            end
        end
        local gachaModButton = { [1] = "Gacha Mod" }
        gachaModButton[2] = function()
            if game.CoreGui:FindFirstChild("GachaMod") then
                game.CoreGui.GachaMod.Enabled = not game.CoreGui.GachaMod.Enabled
                return window:Nof("Gacha Mod Toggled", 1, { [1] = "Ok" }, AlimiGirlPfp())
            end
            window:Nof("Gacha Mod Toggled", 1, { [1] = "Ok" }, AlimiGirlPfp())
            local gachaMod = Instance.new("ScreenGui")
            gachaMod.Name = "GachaMod"
            gachaMod.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            local gachaButton = Instance.new("TextButton")
            gachaButton.Name = "GachaButton"
            gachaButton.Size = UDim2.new(0.0343171, 0, 0.0628141, 0)
            gachaButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
            gachaButton.Position = UDim2.new(0.790056, 0, 0, 0)
            gachaButton.BorderSizePixel = 0
            gachaButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            gachaButton.FontSize = Enum.FontSize.Size14
            gachaButton.TextSize = 14
            gachaButton.TextColor3 = Color3.fromRGB(0, 0, 0)
            gachaButton.Text = "Gacha"
            gachaButton.Font = Enum.Font.SourceSans
            gachaButton.Parent = gachaMod
            Instance.new("UIAspectRatioConstraint").Parent = gachaButton
            local settingButton = Instance.new("TextButton")
            settingButton.Name = "SettingButton"
            settingButton.Size = UDim2.new(0.0343171, 0, 0.0628141, 0)
            settingButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
            settingButton.Position = UDim2.new(0.7523072, 0, 0, 0)
            settingButton.BorderSizePixel = 0
            settingButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            settingButton.FontSize = Enum.FontSize.Size14
            settingButton.TextSize = 14
            settingButton.TextColor3 = Color3.fromRGB(0, 0, 0)
            settingButton.Text = "Config"
            settingButton.Font = Enum.Font.SourceSans
            settingButton.Parent = gachaMod
            Instance.new("UIAspectRatioConstraint").Parent = settingButton
            local gachaConfigFrame = Instance.new("Frame")
            gachaConfigFrame.Name = "GachaConfigFrame"
            gachaConfigFrame.Size = UDim2.new(0.4804392, 0, 0.5288945, 0)
            gachaConfigFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            gachaConfigFrame.BackgroundTransparency = 0.2
            gachaConfigFrame.Position = UDim2.new(0.2594373, 0, 0.1683417, 0)
            gachaConfigFrame.BorderSizePixel = 0
            gachaConfigFrame.BackgroundColor3 = Color3.fromRGB(0, 85, 0)
            gachaConfigFrame.Parent = gachaMod
            local listSelect = Instance.new("ScrollingFrame")
            listSelect.Name = "listSelect"
            listSelect.Size = UDim2.new(0.53, 0, 0.8598574, 0)
            listSelect.BorderColor3 = Color3.fromRGB(0, 0, 0)
            listSelect.Position = UDim2.new(0, 0, 0.1401425, 0)
            listSelect.Active = true
            listSelect.BorderSizePixel = 0
            listSelect.BackgroundColor3 = Color3.fromRGB(230, 230, 230)
            listSelect.ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0)
            listSelect.Parent = gachaConfigFrame
            local listSelectGridLayout = Instance.new("UIGridLayout")
            listSelectGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
            listSelectGridLayout.CellSize = UDim2.new(0, 70, 0, 70)
            listSelectGridLayout.Parent = listSelect
            local sampleSelect = Instance.new("ImageButton")
            sampleSelect.Name = "SampleSelect"
            sampleSelect.Size = UDim2.new(0, 100, 0, 100)
            sampleSelect.BorderColor3 = Color3.fromRGB(0, 0, 0)
            sampleSelect.BorderSizePixel = 0
            sampleSelect.BackgroundColor3 = Color3.fromRGB(31, 31, 31)
            sampleSelect.BackgroundTransparency = 0.5
            sampleSelect.Image = "rbxassetid://17501436281"
            sampleSelect.Parent = listSelect
            local labelSampleSelect = Instance.new("TextLabel")
            labelSampleSelect.Name = "LabelSampleSelect"
            labelSampleSelect.Size = UDim2.new(1, 0, 1, 0)
            labelSampleSelect.BorderColor3 = Color3.fromRGB(0, 0, 0)
            labelSampleSelect.BackgroundTransparency = 1
            labelSampleSelect.BorderSizePixel = 0
            labelSampleSelect.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            labelSampleSelect.FontSize = Enum.FontSize.Size14
            labelSampleSelect.TextStrokeTransparency = 0.6
            labelSampleSelect.TextSize = 14
            labelSampleSelect.TextColor3 = Color3.fromRGB(255, 255, 255)
            labelSampleSelect.Text = "Dragon-Dragon"
            labelSampleSelect.TextWrapped = true
            labelSampleSelect.TextWrap = true
            labelSampleSelect.Font = Enum.Font.SourceSans
            labelSampleSelect.TextScaled = true
            labelSampleSelect.Parent = sampleSelect
            Instance.new("UIAspectRatioConstraint").Parent = labelSampleSelect
            Instance.new("UIAspectRatioConstraint").Parent = sampleSelect
            local listSelectAspectRatio = Instance.new("UIAspectRatioConstraint")
            listSelectAspectRatio.AspectRatio = 1.0248619
            listSelectAspectRatio.Parent = listSelect
            local listGacha = Instance.new("ScrollingFrame")
            listGacha.Name = "listGacha"
            listGacha.Size = UDim2.new(0.41, 0, 0.8598575, 0)
            listGacha.BorderColor3 = Color3.fromRGB(0, 0, 0)
            listGacha.Position = UDim2.new(0.5896917, 0, 0.1401425, 0)
            listGacha.Active = true
            listGacha.BorderSizePixel = 0
            listGacha.BackgroundColor3 = Color3.fromRGB(230, 230, 230)
            listGacha.ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0)
            listGacha.Parent = gachaConfigFrame
            local listGachaListLayout = Instance.new("UIListLayout")
            listGachaListLayout.SortOrder = Enum.SortOrder.LayoutOrder
            listGachaListLayout.Parent = listGacha
            local samepleGachaFrame = Instance.new("Frame")
            samepleGachaFrame.Name = "SamepleGachaFrame"
            samepleGachaFrame.Size = UDim2.new(0, 287, 0, 70)
            samepleGachaFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            samepleGachaFrame.BorderSizePixel = 0
            samepleGachaFrame.BackgroundColor3 = Color3.fromRGB(184, 184, 184)
            samepleGachaFrame.Parent = listGacha
            local samepleGachaFrameImage = Instance.new("ImageLabel")
            samepleGachaFrameImage.Size = UDim2.new(0.2439024, 0, 1, 0)
            samepleGachaFrameImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
            samepleGachaFrameImage.BorderSizePixel = 0
            samepleGachaFrameImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            samepleGachaFrameImage.Image = "rbxassetid://17501436281"
            samepleGachaFrameImage.Parent = samepleGachaFrame
            local label = Instance.new("TextLabel")
            label.Name = "Label"
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BorderColor3 = Color3.fromRGB(0, 0, 0)
            label.BackgroundTransparency = 1
            label.BorderSizePixel = 0
            label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            label.FontSize = Enum.FontSize.Size14
            label.TextStrokeTransparency = 0.6
            label.TextSize = 14
            label.TextColor3 = Color3.fromRGB(255, 255, 255)
            label.Text = "Dragon-Dragon"
            label.TextWrapped = true
            label.TextWrap = true
            label.Font = Enum.Font.SourceSans
            label.TextScaled = true
            label.Parent = samepleGachaFrameImage
            Instance.new("UIAspectRatioConstraint").Parent = label
            Instance.new("UIAspectRatioConstraint").Parent = samepleGachaFrameImage
            local selectRarity = Instance.new("TextButton")
            selectRarity.Name = "SelectRarity"
            selectRarity.Size = UDim2.new(0.4912891, 0, 0.4285714, 0)
            selectRarity.BorderColor3 = Color3.fromRGB(0, 0, 0)
            selectRarity.Position = UDim2.new(0.2543554, 0, 0.1428571, 0)
            selectRarity.BorderSizePixel = 0
            selectRarity.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
            selectRarity.FontSize = Enum.FontSize.Size14
            selectRarity.TextSize = 14
            selectRarity.TextColor3 = Color3.fromRGB(0, 0, 0)
            selectRarity.Text = "Rarity: 5"
            selectRarity.TextWrapped = true
            selectRarity.TextWrap = true
            selectRarity.Font = Enum.Font.SourceSans
            selectRarity.TextScaled = true
            selectRarity.Parent = samepleGachaFrame
            local selectRarityAspectRatio = Instance.new("UIAspectRatioConstraint")
            selectRarityAspectRatio.AspectRatio = 4.6999998
            selectRarityAspectRatio.Parent = selectRarity
            local selectReward = Instance.new("TextButton")
            selectReward.Name = "SelectReward"
            selectReward.Size = UDim2.new(0.4912891, 0, 0.4285714, 0)
            selectReward.BorderColor3 = Color3.fromRGB(0, 0, 0)
            selectReward.Position = UDim2.new(0.2543554, 0, 0.5714286, 0)
            selectReward.BorderSizePixel = 0
            selectReward.BackgroundColor3 = Color3.fromRGB(0, 255, 255)
            selectReward.FontSize = Enum.FontSize.Size14
            selectReward.TextSize = 14
            selectReward.TextColor3 = Color3.fromRGB(0, 0, 0)
            selectReward.Text = "Select Reward"
            selectReward.TextWrapped = true
            selectReward.TextWrap = true
            selectReward.Font = Enum.Font.SourceSans
            selectReward.TextScaled = true
            selectReward.Parent = samepleGachaFrame
            local selectRewardAspectRatio = Instance.new("UIAspectRatioConstraint")
            selectRewardAspectRatio.AspectRatio = 4.6999998
            selectRewardAspectRatio.Parent = selectReward
            local removeBtn = Instance.new("TextButton")
            removeBtn.Name = "RemoveBtn"
            removeBtn.Size = UDim2.new(0.1567944, 0, 0.4285714, 0)
            removeBtn.BorderColor3 = Color3.fromRGB(0, 0, 0)
            removeBtn.Position = UDim2.new(0.7585906, 0, 0.2857143, 0)
            removeBtn.BorderSizePixel = 0
            removeBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
            removeBtn.FontSize = Enum.FontSize.Size14
            removeBtn.TextSize = 14
            removeBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
            removeBtn.Text = "X"
            removeBtn.TextWrapped = true
            removeBtn.TextWrap = true
            removeBtn.Font = Enum.Font.SourceSans
            removeBtn.TextScaled = true
            removeBtn.Parent = samepleGachaFrame
            local removeBtnAspectRatio = Instance.new("UIAspectRatioConstraint")
            removeBtnAspectRatio.AspectRatio = 1.5
            removeBtnAspectRatio.Parent = removeBtn
            local samepleGachaFrameAspectRatio = Instance.new("UIAspectRatioConstraint")
            samepleGachaFrameAspectRatio.AspectRatio = 4.0999999
            samepleGachaFrameAspectRatio.Parent = samepleGachaFrame
            local listGachaAspectRatio = Instance.new("UIAspectRatioConstraint")
            listGachaAspectRatio.AspectRatio = 0.7928177
            listGachaAspectRatio.Parent = listGacha
            local randomReward = Instance.new("TextButton")
            randomReward.Name = "RandomReward"
            randomReward.Size = UDim2.new(0.2014285, 0, 0.0712589, 0)
            randomReward.BorderColor3 = Color3.fromRGB(0, 0, 0)
            randomReward.Position = UDim2.new(0.0186411, 0, 0.0288429, 0)
            randomReward.BorderSizePixel = 0
            randomReward.BackgroundColor3 = Color3.fromRGB(170, 170, 255)
            randomReward.FontSize = Enum.FontSize.Size14
            randomReward.TextSize = 14
            randomReward.TextColor3 = Color3.fromRGB(0, 0, 0)
            randomReward.Text = "Random Rewards"
            randomReward.TextWrapped = true
            randomReward.TextWrap = true
            randomReward.Font = Enum.Font.SourceSans
            randomReward.TextScaled = true
            randomReward.Parent = gachaConfigFrame
            local randomRewardAspectRatio = Instance.new("UIAspectRatioConstraint")
            randomRewardAspectRatio.AspectRatio = 4.6999998
            randomRewardAspectRatio.Parent = randomReward
            local clearReward = Instance.new("TextButton")
            clearReward.Name = "ClearReward"
            clearReward.Size = UDim2.new(0.2014285, 0, 0.0712589, 0)
            clearReward.BorderColor3 = Color3.fromRGB(0, 0, 0)
            clearReward.Position = UDim2.new(0.2372125, 0, 0.0288429, 0)
            clearReward.BorderSizePixel = 0
            clearReward.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
            clearReward.FontSize = Enum.FontSize.Size14
            clearReward.TextSize = 14
            clearReward.TextColor3 = Color3.fromRGB(0, 0, 0)
            clearReward.Text = "Clear Rewards"
            clearReward.TextWrapped = true
            clearReward.TextWrap = true
            clearReward.Font = Enum.Font.SourceSans
            clearReward.TextScaled = true
            clearReward.Parent = gachaConfigFrame
            local clearRewardAspectRatio = Instance.new("UIAspectRatioConstraint")
            clearRewardAspectRatio.AspectRatio = 4.6999998
            clearRewardAspectRatio.Parent = clearReward
            local gachaConfigFrameAspectRatio = Instance.new("UIAspectRatioConstraint")
            gachaConfigFrameAspectRatio.AspectRatio = 1.6627078
            gachaConfigFrameAspectRatio.Parent = gachaConfigFrame
            gachaMod.Parent = game:GetService("CoreGui")
            sampleSelect.Parent = nil
            samepleGachaFrame.Parent = nil
            listSelect.CanvasSize = UDim2.new(listSelect.CanvasSize.X.Scale, listSelect.CanvasSize.X.Offset, 0, listSelectGridLayout.AbsoluteContentSize.Y)
            listSelectGridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                listSelect.CanvasSize = UDim2.new(listSelect.CanvasSize.X.Scale, listSelect.CanvasSize.X.Offset, 0, listSelectGridLayout.AbsoluteContentSize.Y)
            end)
            listGacha.CanvasSize = UDim2.new(listGacha.CanvasSize.X.Scale, listGacha.CanvasSize.X.Offset, 0, listGachaListLayout.AbsoluteContentSize.Y)
            listGachaListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                listGacha.CanvasSize = UDim2.new(listGacha.CanvasSize.X.Scale, listGacha.CanvasSize.X.Offset, 0, listGachaListLayout.AbsoluteContentSize.Y)
            end)
            local itemNames = {}
            local selectedReward = nil
            local legacy = require(ReplicatedStorage.Spritesheets).LEGACY
            for _, sheet in pairs(legacy) do
                for frameName, rect in pairs(sheet) do
                    table.insert(itemNames, (frameName:gsub("1%.png", ""):gsub("2%.png", "")))
                end
            end
            local getNextItemId = nil
            for _, fn in getgc() do
                if type(fn) ~= "function" then
                    continue
                end
                if getinfo(fn).name ~= "getNextItemId" then
                    continue
                end
                getNextItemId = fn
                break
            end
            if getNextItemId then
                for _, itemDef in pairs(getupvalues(getNextItemId)[1]) do
                    table.insert(itemNames, itemDef.Id.StorageKey)
                end
            end
            local seen = {}
            local uniqueNames = {}
            for _, name in ipairs(itemNames) do
                if seen[name] then
                    continue
                end
                seen[name] = true
                table.insert(uniqueNames, name)
            end
            settingButton.MouseButton1Click:Connect(function()
                gachaConfigFrame.Visible = not gachaConfigFrame.Visible
            end)
            local function collectRewards()
                local rewards = {}
                for _, child in pairs(listGacha:GetChildren()) do
                    if not child:IsA("Frame") then
                        continue
                    end
                    if child.Name == "SamepleGachaFrame" then
                        continue
                    end
                    local name = child.Name
                    rewards[name] = {
                        Rarity = tonumber(child.SelectRarity.Text:match("Rarity: (%d+)")) or 0,
                        DisplayName = name,
                        ImageName = name,
                        Attributes = {},
                    }
                end
                return rewards
            end
            gachaButton.MouseButton1Click:Connect(function()
                local rewards = collectRewards()
                if next(rewards) == nil then
                    warn("No items in gacha list!")
                    return
                end
                if not selectedReward then
                    selectedReward = next(rewards)
                elseif not rewards[selectedReward] then
                    selectedReward = next(rewards)
                end
                setthreadidentity(2)
                firesignal(ReplicatedStorage.Modules.Net["RE/SpinGacha"].OnClientEvent, {
                    Winners = {
                        [1] = {
                            StorageName = rewards[selectedReward].DisplayName,
                            Item = rewards[selectedReward].DisplayName,
                            Rarity = rewards[selectedReward].Rarity,
                            ImageName = rewards[selectedReward].ImageName,
                            DisplayName = rewards[selectedReward].DisplayName,
                            SpinType = "Default",
                            Attributes = {},
                        },
                    },
                    BoxName = "DLCBoxData",
                    RaffleData = rewards,
                })
                setthreadidentity(8)
            end)
            local mouseButton1Click = randomReward.MouseButton1Click
            local signal, connect = mouseButton1Click, mouseButton1Click.Connect
            local function addReward(name)
                if not listGacha:FindFirstChild(name) then
                    local rewardFrame = samepleGachaFrame:Clone()
                    rewardFrame.Name = name
                    pcall(function()
                        local sprite1 = name .. "1.png"
                        local sprite = name .. "2.png"
                        local found = false
                        for image, frames in pairs(legacy) do
                            local sheetImage = image
                            for frameName, rect in pairs(frames) do
                                if frameName ~= sprite1 then
                                    continue
                                end
                                rewardFrame.ImageLabel.Image = sheetImage
                                rewardFrame.ImageLabel.ImageRectOffset = Vector2.new(rect[1], rect[2])
                                rewardFrame.ImageLabel.ImageRectSize = Vector2.new(rect[3], rect[4])
                                found = true
                                break
                            end
                            if found then
                                break
                            end
                        end
                        if found then
                            return
                        end
                        for image, frames in pairs(legacy) do
                            local sheetImage = image
                            for frameName, rect in pairs(frames) do
                                if frameName ~= sprite then
                                    continue
                                end
                                rewardFrame.ImageLabel.Image = sheetImage
                                rewardFrame.ImageLabel.ImageRectOffset = Vector2.new(rect[1], rect[2])
                                rewardFrame.ImageLabel.ImageRectSize = Vector2.new(rect[3], rect[4])
                                break
                            end
                        end
                    end)
                    rewardFrame.ImageLabel.Label.Text = name
                    rewardFrame.Parent = listGacha
                    rewardFrame.RemoveBtn.MouseButton1Click:Connect(function()
                        rewardFrame:Destroy()
                    end)
                    rewardFrame.SelectRarity.MouseButton1Click:Connect(function()
                        if rewardFrame.SelectRarity.Text == "Rarity: 5" then
                            rewardFrame.SelectRarity.Text = "Rarity: 0"
                            return
                        end
                        if rewardFrame.SelectRarity.Text == "Rarity: 0" then
                            rewardFrame.SelectRarity.Text = "Rarity: 1"
                            return
                        end
                        if rewardFrame.SelectRarity.Text == "Rarity: 1" then
                            rewardFrame.SelectRarity.Text = "Rarity: 2"
                            return
                        end
                        if rewardFrame.SelectRarity.Text ~= "Rarity: 2" then
                            if rewardFrame.SelectRarity.Text == "Rarity: 3" then
                                rewardFrame.SelectRarity.Text = "Rarity: 4"
                                return
                            end
                            if rewardFrame.SelectRarity.Text ~= "Rarity: 4" then
                                return
                            else
                                rewardFrame.SelectRarity.Text = "Rarity: 5"
                                return
                            end
                        end
                        rewardFrame.SelectRarity.Text = "Rarity: 3"
                    end)
                    rewardFrame.SelectReward.MouseButton1Click:Connect(function()
                        selectedReward = name
                    end)
                end
            end
            connect(signal, function()
                local shuffled = {}
                for i, name in ipairs(uniqueNames) do
                    shuffled[i] = name
                end
                for i = #shuffled, 2, -1 do
                    local j = math.random(i)
                    local swap = shuffled[i]
                    shuffled[i] = shuffled[j]
                    shuffled[j] = swap
                end
                for i = 1, math.min(15, #shuffled) do
                    addReward(shuffled[i])
                end
            end)
            clearReward.MouseButton1Click:Connect(function()
                for _, child in pairs(listGacha:GetChildren()) do
                    if not child:IsA("Frame") then
                        continue
                    end
                    if child.Name == "SamepleGachaFrame" then
                        continue
                    end
                    child:Destroy()
                end
                selectedReward = nil
            end)
            for _, name in pairs(uniqueNames) do
                local selectButton = sampleSelect:Clone()
                selectButton.Name = name
                pcall(function()
                    local sprite1 = name .. "1.png"
                    local sprite = name .. "2.png"
                    local found = false
                    for image, frames in pairs(legacy) do
                        local sheetImage = image
                        for frameName, rect in pairs(frames) do
                            if frameName ~= sprite1 then
                                continue
                            end
                            selectButton.Image = sheetImage
                            selectButton.ImageRectOffset = Vector2.new(rect[1], rect[2])
                            selectButton.ImageRectSize = Vector2.new(rect[3], rect[4])
                            found = true
                            break
                        end
                        if found then
                            break
                        end
                    end
                    if not found then
                        for image, frames in pairs(legacy) do
                            local sheetImage = image
                            for frameName, rect in pairs(frames) do
                                if frameName ~= sprite then
                                    continue
                                end
                                selectButton.Image = sheetImage
                                selectButton.ImageRectOffset = Vector2.new(rect[1], rect[2])
                                selectButton.ImageRectSize = Vector2.new(rect[3], rect[4])
                                break
                            end
                        end
                    end
                end)
                selectButton.LabelSampleSelect.Text = name
                selectButton.Parent = listSelect
                selectButton.MouseButton1Click:Connect(function()
                    addReward(name)
                end)
            end
        end
        local profileShowcaseButton = {
            [1] = "Profile Showcase+",
            [2] = function()
                local selectedCategory
                if game.CoreGui:FindFirstChild("ProfileShowcaseMod") then
                    game.CoreGui.ProfileShowcaseMod.Enabled = not game.CoreGui.ProfileShowcaseMod.Enabled
                    return window:Nof("Profile Showcase Toggled", 1, { [1] = "Ok" }, AlimiGirlPfp())
                end
                window:Nof("Profile Showcase Toggled", 1, { [1] = "Ok" }, AlimiGirlPfp())
                local profileShowcaseMod = Instance.new("ScreenGui")
                profileShowcaseMod.Name = "ProfileShowcaseMod"
                profileShowcaseMod.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                local showcaseButton = Instance.new("TextButton")
                showcaseButton.Name = "ShowcaseButton"
                showcaseButton.Size = UDim2.new(0.0343171, 0, 0.0628141, 0)
                showcaseButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
                showcaseButton.Position = UDim2.new(0.790056, 0, 0, 0)
                showcaseButton.BorderSizePixel = 0
                showcaseButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                showcaseButton.FontSize = Enum.FontSize.Size14
                showcaseButton.TextSize = 14
                showcaseButton.TextColor3 = Color3.fromRGB(0, 0, 0)
                showcaseButton.Text = "Showcase"
                showcaseButton.Font = Enum.Font.SourceSans
                showcaseButton.Parent = profileShowcaseMod
                Instance.new("UIAspectRatioConstraint").Parent = showcaseButton
                local showcaseFrame = Instance.new("Frame")
                showcaseFrame.Name = "ShowcaseFrame"
                showcaseFrame.Size = UDim2.new(0.5, 0, 0.6, 0)
                showcaseFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                showcaseFrame.BackgroundTransparency = 0.2
                showcaseFrame.Position = UDim2.new(0.25, 0, 0.2, 0)
                showcaseFrame.BorderSizePixel = 0
                showcaseFrame.BackgroundColor3 = Color3.fromRGB(85, 0, 85)
                showcaseFrame.Parent = profileShowcaseMod
                local title = Instance.new("TextLabel")
                title.Name = "Title"
                title.Size = UDim2.new(0.8, 0, 0.08, 0)
                title.Position = UDim2.new(0.1, 0, 0.02, 0)
                title.BorderSizePixel = 0
                title.BackgroundTransparency = 1
                title.TextColor3 = Color3.fromRGB(255, 255, 255)
                title.Text = "Profile Showcase Editor"
                title.Font = Enum.Font.SourceSansBold
                title.TextScaled = true
                title.Parent = showcaseFrame
                local slotsFrame = Instance.new("Frame")
                slotsFrame.Name = "SlotsFrame"
                slotsFrame.Size = UDim2.new(0.9, 0, 0.3, 0)
                slotsFrame.Position = UDim2.new(0.05, 0, 0.12, 0)
                slotsFrame.BackgroundTransparency = 1
                slotsFrame.Parent = showcaseFrame
                local cellWidth = 0.3
                local slotsFrameGridLayout = Instance.new("UIGridLayout")
                slotsFrameGridLayout.CellSize = UDim2.new(cellWidth, 0, 0.45, 0)
                slotsFrameGridLayout.CellPadding = UDim2.new(0.02, 0, 0.05, 0)
                slotsFrameGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
                slotsFrameGridLayout.Parent = slotsFrame
                local itemSelectFrame = Instance.new("Frame")
                itemSelectFrame.Name = "ItemSelectFrame"
                itemSelectFrame.Size = UDim2.new(0.9, 0, 0.5, 0)
                itemSelectFrame.Position = UDim2.new(0.05, 0, 0.45, 0)
                itemSelectFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
                itemSelectFrame.BorderSizePixel = 0
                itemSelectFrame.Visible = false
                itemSelectFrame.Parent = showcaseFrame
                local selectTitle = Instance.new("TextLabel")
                selectTitle.Name = "SelectTitle"
                selectTitle.Size = UDim2.new(0.7, 0, 0.1, 0)
                selectTitle.Position = UDim2.new(0.05, 0, 0.02, 0)
                selectTitle.BackgroundTransparency = 1
                selectTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
                selectTitle.Text = "Select Item for Slot 1"
                selectTitle.Font = Enum.Font.SourceSansBold
                selectTitle.TextScaled = true
                selectTitle.TextXAlignment = Enum.TextXAlignment.Left
                selectTitle.Parent = itemSelectFrame
                local closeButton = Instance.new("TextButton")
                closeButton.Name = "CloseButton"
                closeButton.Size = UDim2.new(0.15, 0, 0.1, 0)
                closeButton.Position = UDim2.new(0.8, 0, 0.02, 0)
                closeButton.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
                closeButton.Text = "Close"
                closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
                closeButton.Font = Enum.Font.SourceSansBold
                closeButton.TextScaled = true
                closeButton.Parent = itemSelectFrame
                local itemSelectFrameSearchBox = Instance.new("TextBox")
                itemSelectFrameSearchBox.Name = "SearchBox"
                itemSelectFrameSearchBox.Size = UDim2.new(0.45, 0, 0.08, 0)
                itemSelectFrameSearchBox.Position = UDim2.new(0.05, 0, 0.14, 0)
                itemSelectFrameSearchBox.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
                itemSelectFrameSearchBox.BorderColor3 = Color3.fromRGB(150, 150, 150)
                itemSelectFrameSearchBox.BorderSizePixel = 1
                itemSelectFrameSearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
                itemSelectFrameSearchBox.PlaceholderText = "Search items..."
                itemSelectFrameSearchBox.Text = ""
                itemSelectFrameSearchBox.Font = Enum.Font.SourceSans
                itemSelectFrameSearchBox.TextSize = 14
                itemSelectFrameSearchBox.TextXAlignment = Enum.TextXAlignment.Left
                itemSelectFrameSearchBox.ClearTextOnFocus = false
                itemSelectFrameSearchBox.Parent = itemSelectFrame
                local typeDropdown = Instance.new("TextButton")
                typeDropdown.Name = "TypeDropdown"
                typeDropdown.Size = UDim2.new(0.35, 0, 0.08, 0)
                typeDropdown.Position = UDim2.new(0.55, 0, 0.14, 0)
                typeDropdown.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
                typeDropdown.BorderSizePixel = 1
                typeDropdown.BorderColor3 = Color3.fromRGB(150, 150, 150)
                typeDropdown.Text = "Type: All ▼"
                typeDropdown.TextColor3 = Color3.fromRGB(255, 255, 255)
                typeDropdown.Font = Enum.Font.SourceSansBold
                typeDropdown.TextSize = 14
                typeDropdown.Parent = itemSelectFrame
                local itemSelectFrameDropdownMenu = Instance.new("ScrollingFrame")
                itemSelectFrameDropdownMenu.Name = "DropdownMenu"
                itemSelectFrameDropdownMenu.Size = UDim2.new(0.35, 0, 0.55, 0)
                itemSelectFrameDropdownMenu.Position = UDim2.new(0.55, 0, 0.23, 0)
                itemSelectFrameDropdownMenu.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                itemSelectFrameDropdownMenu.BorderSizePixel = 1
                itemSelectFrameDropdownMenu.BorderColor3 = Color3.fromRGB(150, 150, 150)
                itemSelectFrameDropdownMenu.Visible = false
                itemSelectFrameDropdownMenu.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
                itemSelectFrameDropdownMenu.ScrollBarThickness = 6
                itemSelectFrameDropdownMenu.ZIndex = 10
                itemSelectFrameDropdownMenu.Parent = itemSelectFrame
                local scrollingFrameListLayout = Instance.new("UIListLayout")
                scrollingFrameListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                scrollingFrameListLayout.Padding = UDim.new(0, 0)
                scrollingFrameListLayout.Parent = itemSelectFrameDropdownMenu
                local itemScroll = Instance.new("ScrollingFrame")
                itemScroll.Name = "ItemScroll"
                itemScroll.Size = UDim2.new(0.9, 0, 0.64, 0)
                itemScroll.Position = UDim2.new(0.05, 0, 0.32, 0)
                itemScroll.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                itemScroll.BorderSizePixel = 0
                itemScroll.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
                itemScroll.ScrollBarThickness = 8
                itemScroll.Parent = itemSelectFrame
                local itemScrollGridLayout = Instance.new("UIGridLayout")
                itemScrollGridLayout.CellSize = UDim2.new(0, 70, 0, 70)
                itemScrollGridLayout.CellPadding = UDim2.new(0.005, 0, 0.005, 0)
                itemScrollGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
                itemScrollGridLayout.Parent = itemScroll
                profileShowcaseMod.Parent = game:GetService("CoreGui")
                local replicatedStorage = "ReplicatedStorage"
                local legacy = require(ReplicatedStorage.Spritesheets).LEGACY
                local itemId = require(game:GetService(replicatedStorage).Economy.ItemId)
                local allItems = {}
                local itemsByType = {}
                if itemId._IDS and itemId._IDS._ok then
                    for key, entry in pairs(itemId._IDS._ok) do
                        selectedCategory = key
                        local item = { Name = entry.Id.StorageKey, Type = entry.Id.Type, ItemId = entry.Id.ItemId }
                        table.insert(allItems, item)
                        if not itemsByType[item.Type] then
                            itemsByType[item.Type] = {}
                        end
                        table.insert(itemsByType[item.Type], item)
                    end
                end
                local selectedSlot = 1
                selectedCategory = "All"
                local searchText = ""
                local categories = { [1] = "All" }
                local pairsFn = pairs
                local showcase = {}
                local function setItemIcon(button, name)
                    pcall(function()
                        local found = false
                        local sprite1 = name .. "1.png"
                        local sprite = name .. "2.png"
                        for image, frames in pairs(legacy) do
                            local sheetImage = image
                            for frameName, rect in pairs(frames) do
                                if frameName ~= sprite1 then
                                    continue
                                end
                                button.Image = sheetImage
                                button.ImageRectOffset = Vector2.new(rect[1], rect[2])
                                button.ImageRectSize = Vector2.new(rect[3], rect[4])
                                found = true
                                break
                            end
                            if found then
                                break
                            end
                        end
                        if not found then
                            for image, frames in pairs(legacy) do
                                local sheetImage = image
                                for frameName, rect in pairs(frames) do
                                    if frameName ~= sprite then
                                        continue
                                    end
                                    button.Image = sheetImage
                                    button.ImageRectOffset = Vector2.new(rect[1], rect[2])
                                    button.ImageRectSize = Vector2.new(rect[3], rect[4])
                                    break
                                end
                            end
                        end
                    end)
                end
                local function refreshItems(category, search)
                    for _, child in pairs(itemScroll:GetChildren()) do
                        if not child:IsA("ImageButton") then
                            continue
                        end
                        child:Destroy()
                    end
                    search = (search or ""):lower()
                    local matches = {}
                    if category ~= "All" then
                        for _, item in ipairs(itemsByType[category] or {}) do
                            if search == "" then
                                table.insert(matches, item)
                                continue
                            end
                            if item.Name:lower():find(search, 1, true) then
                                table.insert(matches, item)
                            end
                        end
                    else
                        for _, item in ipairs(allItems) do
                            if search == "" then
                                table.insert(matches, item)
                                continue
                            end
                            if item.Name:lower():find(search, 1, true) then
                                table.insert(matches, item)
                            end
                        end
                    end
                    for _, item in ipairs(matches) do
                        local itemScrollImageButton = Instance.new("ImageButton")
                        itemScrollImageButton.Name = item.Name
                        itemScrollImageButton.Size = UDim2.new(0, 70, 0, 70)
                        itemScrollImageButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                        itemScrollImageButton.BorderSizePixel = 1
                        itemScrollImageButton.BorderColor3 = Color3.fromRGB(100, 100, 100)
                        itemScrollImageButton.Parent = itemScroll
                        setItemIcon(itemScrollImageButton, item.Name)
                        local imageButtonLabel = Instance.new("TextLabel")
                        imageButtonLabel.Size = UDim2.new(1, 0, 0.3, 0)
                        imageButtonLabel.Position = UDim2.new(0, 0, 0.7, 0)
                        imageButtonLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                        imageButtonLabel.BackgroundTransparency = 0.3
                        imageButtonLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                        imageButtonLabel.Text = item.Name
                        imageButtonLabel.Font = Enum.Font.SourceSans
                        imageButtonLabel.TextSize = 10
                        imageButtonLabel.TextWrapped = true
                        imageButtonLabel.Parent = itemScrollImageButton
                        itemScrollImageButton.MouseButton1Click:Connect(function()
                            showcase[selectedSlot] = item
                            local slot = slotsFrame:FindFirstChild("Slot" .. selectedSlot)
                            if slot then
                                setItemIcon(slot, item.Name)
                                slot.ItemLabel.Text = item.Name
                            end
                            local request = { [1] = "Showcase", [2] = selectedSlot, [3] = item.ItemId }
                            game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("UpdatePlayerProfileValue"):InvokeServer(unpack(request))
                            itemSelectFrame.Visible = false
                            local text = "Item Set: " .. item.Name
                            window:Nof(text, 1, { [1] = "Ok" }, AlimiGirlPfp())
                        end)
                    end
                    task.wait()
                    itemScroll.CanvasSize = UDim2.new(0, 0, 0, itemScrollGridLayout.AbsoluteContentSize.Y)
                end
                for category, items in pairsFn(itemsByType) do
                    table.insert(categories, category)
                end
                table.sort(categories, function(a, b)
                    if a == "All" then
                        return true
                    end
                    if b == "All" then
                        return false
                    end
                    return a < b
                end)
                for _, category in ipairs(categories) do
                    local scrollingFrameTextButton = Instance.new("TextButton")
                    scrollingFrameTextButton.Name = category
                    scrollingFrameTextButton.Size = UDim2.new(1, 0, 0, 30)
                    scrollingFrameTextButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
                    scrollingFrameTextButton.BorderSizePixel = 0
                    scrollingFrameTextButton.Text = category
                    scrollingFrameTextButton.TextColor3 = Color3.fromRGB(255, 255, 255)
                    scrollingFrameTextButton.Font = Enum.Font.SourceSans
                    scrollingFrameTextButton.TextSize = 14
                    scrollingFrameTextButton.Parent = itemSelectFrameDropdownMenu
                    scrollingFrameTextButton.MouseButton1Click:Connect(function()
                        selectedCategory = category
                        typeDropdown.Text = "Type: " .. category .. " ▼"
                        itemSelectFrameDropdownMenu.Visible = false
                        refreshItems(category, searchText)
                    end)
                    scrollingFrameTextButton.MouseEnter:Connect(function()
                        scrollingFrameTextButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
                    end)
                    scrollingFrameTextButton.MouseLeave:Connect(function()
                        scrollingFrameTextButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
                    end)
                end
                itemSelectFrameDropdownMenu.CanvasSize = UDim2.new(0, 0, 0, scrollingFrameListLayout.AbsoluteContentSize.Y)
                scrollingFrameListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    itemSelectFrameDropdownMenu.CanvasSize = UDim2.new(0, 0, 0, scrollingFrameListLayout.AbsoluteContentSize.Y)
                end)
                typeDropdown.MouseButton1Click:Connect(function()
                    itemSelectFrameDropdownMenu.Visible = not itemSelectFrameDropdownMenu.Visible
                end)
                itemSelectFrameSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    searchText = itemSelectFrameSearchBox.Text
                    refreshItems(selectedCategory, searchText)
                end)
                for i = 1, 6 do
                    local slotsFrameImageButton = Instance.new("ImageButton")
                    slotsFrameImageButton.Name = "Slot" .. i
                    slotsFrameImageButton.LayoutOrder = i
                    slotsFrameImageButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
                    slotsFrameImageButton.BorderSizePixel = 2
                    slotsFrameImageButton.BorderColor3 = Color3.fromRGB(200, 200, 200)
                    slotsFrameImageButton.Image = ""
                    slotsFrameImageButton.Parent = slotsFrame
                    local slotNumber = Instance.new("TextLabel")
                    slotNumber.Name = "SlotNumber"
                    slotNumber.Size = UDim2.new(0.3, 0, 0.2, 0)
                    slotNumber.Position = UDim2.new(0, 0, 0, 0)
                    slotNumber.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    slotNumber.BackgroundTransparency = 0.3
                    slotNumber.TextColor3 = Color3.fromRGB(255, 255, 0)
                    slotNumber.Text = tostring(i)
                    slotNumber.Font = Enum.Font.SourceSansBold
                    slotNumber.TextScaled = true
                    slotNumber.Parent = slotsFrameImageButton
                    local itemLabel = Instance.new("TextLabel")
                    itemLabel.Name = "ItemLabel"
                    itemLabel.Size = UDim2.new(1, 0, 0.25, 0)
                    itemLabel.Position = UDim2.new(0, 0, 0.75, 0)
                    itemLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    itemLabel.BackgroundTransparency = 0.3
                    itemLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                    itemLabel.Text = "Empty"
                    itemLabel.Font = Enum.Font.SourceSans
                    itemLabel.TextScaled = true
                    itemLabel.TextWrapped = true
                    itemLabel.Parent = slotsFrameImageButton
                    slotsFrameImageButton.MouseButton1Click:Connect(function()
                        selectedSlot = i
                        selectTitle.Text = "Select Item for Slot " .. i
                        itemSelectFrame.Visible = true
                        itemSelectFrameSearchBox.Text = ""
                        searchText = ""
                        itemSelectFrameDropdownMenu.Visible = false
                        refreshItems(selectedCategory, "")
                    end)
                end
                itemScrollGridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    itemScroll.CanvasSize = UDim2.new(0, 0, 0, itemScrollGridLayout.AbsoluteContentSize.Y)
                end)
                closeButton.MouseButton1Click:Connect(function()
                    itemSelectFrame.Visible = false
                    itemSelectFrameDropdownMenu.Visible = false
                end)
                showcaseButton.MouseButton1Click:Connect(function()
                    showcaseFrame.Visible = not showcaseFrame.Visible
                    if not showcaseFrame.Visible then
                        itemSelectFrame.Visible = false
                        itemSelectFrameDropdownMenu.Visible = false
                    end
                end)
                refreshItems("All", "")
            end,
        }
        local x9999EverythingButton = {
            [1] = "x9999 Everything",
            [2] = function()
                local enable = not getgenv().HOHO_X9999_HOOK.enabled
                if not SetX9999Enabled(enable) then
                    NotificationModule.Display(NotificationModule.new("<Color=Red>x9999 hook failed to install!<Color=/>"))
                    return
                end
                if not enable then
                    NotificationModule.Display(NotificationModule.new("<Color=Yellow>x9999 disabled. Reopen your inventory to refresh.<Color=/>"))
                else
                    pcall(function()
                        plr.PlayerGui.Main.InventoryContainer:SetAttribute("totalNew", 9999)
                    end)
                    NotificationModule.Display(NotificationModule.new("<Color=Yellow>Received gifts from Hоhо hub! Reopen your inventory to see x9999 everything.<Color=/>"))
                end
            end,
        }
        function reg.driftCarFn()
            local localPlayer = game.Players.LocalPlayer
            local car = game:GetObjects("rbxassetid://16187294701")[1]
            car.DriveSeat.CanCollide = false
            car.Parent = localPlayer.Character
            local body = car.Body
            local spawnCFrame = game.Players.LocalPlayer.Character.PrimaryPart.CFrame * CFrame.new(2, -2, -4)
            body:SetPrimaryPartCFrame(spawnCFrame * CFrame.Angles(0, 3.141592653589793, 0))
            local weldConstraint = Instance.new("WeldConstraint", car.Body.PrimaryPart)
            weldConstraint.Part0 = car.Body.PrimaryPart
            weldConstraint.Part1 = localPlayer.Character.PrimaryPart
            localPlayer.Character.Humanoid.WalkSpeed = 200
            localPlayer.Character.Humanoid.JumpPower = 0
            localPlayer.Character.Humanoid.HipHeight = 3
            game.Players.LocalPlayer.Character:SetAttribute("SpeedMultiplier", 10)
            local userInputService = game:GetService("UserInputService")
            local rayCaster = {}
            rayCaster.new = function(origin, direction)
                local magnitude = direction.magnitude
                local unit = direction.unit
                local start = origin
                local travelled = 0
                local ignore = {}
                local hit = nil
                local hitPos = nil
                local hitNormal = nil
                while true do
                    local part, pos, normal = workspace:FindPartOnRayWithIgnoreList(Ray.new(start, unit * (magnitude - travelled)), ignore, false, true)
                    hit = part
                    hitPos = pos
                    hitNormal = normal
                    if hit and not hit.CanCollide then
                        table.insert(ignore, hit)
                    end
                    travelled = (origin - hitPos).magnitude
                    start = hitPos
                    if magnitude - 0.1 <= travelled then
                        break
                    end
                    if not hit then
                        continue
                    end
                    if hit.CanCollide then
                        break
                    end
                end
                return hit, hitPos, hitNormal
            end
            local currentCamera = workspace.CurrentCamera
            local driveInput = Vector2.new()
            local driveSeat = car:WaitForChild("DriveSeat")
            userInputService.InputBegan:Connect(function(input)
                if input.KeyCode == Enum.KeyCode.W then
                    driveSeat.Throttle = 1
                end
                if input.KeyCode == Enum.KeyCode.S then
                    driveSeat.Throttle = -1
                end
                if input.KeyCode == Enum.KeyCode.A then
                    driveSeat.Steer = -1
                end
                if input.KeyCode == Enum.KeyCode.D then
                    driveSeat.Steer = 1
                end
            end)
            userInputService.InputEnded:Connect(function(input)
                if input.KeyCode == Enum.KeyCode.W then
                    driveSeat.Throttle = 0
                end
                if input.KeyCode == Enum.KeyCode.S then
                    driveSeat.Throttle = 0
                end
                if input.KeyCode == Enum.KeyCode.A then
                    driveSeat.Steer = 0
                end
                if input.KeyCode == Enum.KeyCode.D then
                    driveSeat.Steer = 0
                end
            end)
            driveSeat.Changed:Connect(function(property)
                if property == "Throttle" then
                    driveInput = -Vector2.new(driveInput.X, driveSeat.Throttle)
                end
                if property == "Steer" then
                    driveInput = Vector2.new(-driveSeat.Steer, driveInput.Y)
                end
            end)
            local damping = 0
            local stiffness = 800
            damping = stiffness / 100
            local bodyVelocity = Instance.new("BodyVelocity", car.Body.PrimaryPart)
            bodyVelocity.velocity = Vector3.new(0, 0, 0)
            bodyVelocity.maxForce = Vector3.new(0, 0, 0)
            local bodyAngularVelocity = Instance.new("BodyAngularVelocity", car.Body.PrimaryPart)
            bodyAngularVelocity.angularvelocity = Vector3.new(0, 0, 0)
            bodyAngularVelocity.maxTorque = Vector3.new(0, 0, 0)
            local wheelSpin = 0
            currentCamera.CameraType = Enum.CameraType.Follow
            local diTrenNuoc = Instance.new("Part")
            diTrenNuoc.Name = "DiTrenNUOC"
            local function updateThruster(thruster)
                local bodyThrust = thruster:FindFirstChild("BodyThrust") or Instance.new("BodyThrust", thruster)
                local hit, hitPos = rayCaster.new(thruster.Position, thruster.CFrame:vectorToWorldSpace(Vector3.new(0, -1, 0)) * 3.5)
                local magnitude = (hitPos - thruster.Position).magnitude
                local noGround = false
                if not hit or not hit.CanCollide then
                    bodyThrust.force = Vector3.new(0, 0, 0)
                    noGround = true
                end
                if not noGround then
                    bodyThrust.force = Vector3.new(0, (3.5 - magnitude) ^ 2 * (stiffness / 12.25), 0)
                    bodyThrust.force = bodyThrust.force - Vector3.new(0, (thruster.CFrame:toObjectSpace(CFrame.new(thruster.Velocity + thruster.Position)).p * damping).Y, 0)
                end
                local wheelWeld = thruster:FindFirstChild("WheelWeld")
                if wheelWeld then
                    wheelWeld.C0 = CFrame.new(0, -math.min(magnitude, 2.8000000000000003) + wheelWeld.Part1.Size.Y / 2, 0)
                    local offset = car.Body.PrimaryPart.CFrame:inverse() * thruster.CFrame
                    local localVelocity = car.Body.PrimaryPart.CFrame:vectorToObjectSpace(car.Body.PrimaryPart.Velocity)
                    if 0 < offset.Z then
                        local direction = 1
                        if 0 < localVelocity.Z then
                            direction = -1
                        end
                        wheelWeld.C0 = wheelWeld.C0 * CFrame.Angles(0, car.Body.PrimaryPart.RotVelocity.Y / 2 * -direction, 0)
                    end
                    wheelWeld.C0 = wheelWeld.C0 * CFrame.Angles(wheelSpin, 0, 0)
                end
            end
            diTrenNuoc.Position = Vector3.new(0, 10, 0)
            diTrenNuoc.Size = Vector3.new(150, 5, 150)
            diTrenNuoc.Anchored = true
            diTrenNuoc.CanCollide = true
            diTrenNuoc.Transparency = 1
            diTrenNuoc.Parent = localPlayer.Character
            function MoveWalk()
                diTrenNuoc.Position = Vector3.new(car.Body.PrimaryPart.Position.X, -4.2, car.Body.PrimaryPart.Position.Z)
                localPlayer.Character.HumanoidRootPart.Size = Vector3.new(2, 1, 2)
            end
            spawn(function()
                while true do
                    game:GetService("RunService").RenderStepped:wait()
                    pcall(MoveWalk)
                    car.Body.PrimaryPart.CFrame:vectorToWorldSpace(Vector3.new(driveInput.Y * 300 / 50, 0, -car.Body.PrimaryPart.RotVelocity.Y * 5 * driveInput.Y))
                    local speedDir = -car.Body.PrimaryPart.CFrame:vectorToObjectSpace(car.Body.PrimaryPart.Velocity).unit.Z
                    wheelSpin = wheelSpin + math.rad(60 * driveInput.Y)
                    if not (0.2 < math.abs(speedDir)) then
                        driveSeat.Rev.Volume = 0
                    else
                        driveSeat.Rev.Volume = 10
                        car.Body.PrimaryPart.CFrame:vectorToWorldSpace((Vector3.new(0, -driveInput.X * speedDir * 2, 0)))
                    end
                    for _, wheel in pairs(car.Wheels:GetChildren()) do
                        if wheel.Name ~= "Thruster" then
                            continue
                        end
                        updateThruster(wheel)
                    end
                end
            end)
        end
        reg.tokyoDriftCarButton = { "Tokyo Drift Car", reg.driftCarFn }
        function reg.yelanVoiceFn(...)
            junkB = 308901781
            if not isfolder("Sounds") then
                makefolder("Sounds")
            end
            if not isfolder("Sounds//Yelan") then
                makefolder("Sounds//Yelan")
            end
            if not isfile("Sounds//Yelan//hello2.ogg") then
                writefile("Sounds//Yelan//hello2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/6/6f/VO_Yelan_Feelings_About_Ascension_-_01.ogg"))
            end
            if not isfile("Sounds//Yelan//sprint1.ogg") then
                writefile("Sounds//Yelan//sprint1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/4/41/VO_Yelan_Sprint_Start_01.ogg"))
            end
            if not isfile("Sounds//Yelan//sprint2.ogg") then
                writefile("Sounds//Yelan//sprint2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/3/3c/VO_Yelan_Sprint_Start_02.ogg"))
            end
            if not isfile("Sounds//Yelan//sprint3.ogg") then
                writefile("Sounds//Yelan//sprint3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/5/56/VO_Yelan_Sprint_Start_03.ogg"))
            end
            if not isfile("Sounds//Yelan//money1.ogg") then
                writefile("Sounds//Yelan//money1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/5/50/VO_Yelan_Opening_Treasure_Chest_01.ogg"))
            end
            if not isfile("Sounds//Yelan//money2.ogg") then
                writefile("Sounds//Yelan//money2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/1/14/VO_Yelan_Opening_Treasure_Chest_02.ogg"))
            end
            if not isfile("Sounds//Yelan//money3.ogg") then
                writefile("Sounds//Yelan//money3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/8/83/VO_Yelan_Opening_Treasure_Chest_03.ogg"))
            end
            if not isfile("Sounds//Yelan//skill1.ogg") then
                writefile("Sounds//Yelan//skill1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/a/a3/VO_Yelan_Elemental_Skill_1_01.ogg"))
            end
            if not isfile("Sounds//Yelan//skill2.ogg") then
                writefile("Sounds//Yelan//skill2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/e/e2/VO_Yelan_Elemental_Skill_1_02.ogg"))
            end
            if not isfile("Sounds//Yelan//skill3.ogg") then
                writefile("Sounds//Yelan//skill3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/5/5b/VO_Yelan_Elemental_Skill_1_03.ogg"))
            end
            if not isfile("Sounds//Yelan//skill4.ogg") then
                writefile("Sounds//Yelan//skill4.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/8/8d/VO_Yelan_Elemental_Burst_01.ogg"))
            end
            if not isfile("Sounds//Yelan//skill5.ogg") then
                writefile("Sounds//Yelan//skill5.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/2/2d/VO_Yelan_Elemental_Burst_02.ogg"))
            end
            if not isfile("Sounds//Yelan//skill6.ogg") then
                writefile("Sounds//Yelan//skill6.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/f/fc/VO_Yelan_Elemental_Burst_03.ogg"))
            end
            if not isfile("Sounds//Yelan//hit1.ogg") then
                writefile("Sounds//Yelan//hit1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/9/90/VO_Yelan_Light_Hit_Taken_01.ogg"))
            end
            if not isfile("Sounds//Yelan//hit2.ogg") then
                writefile("Sounds//Yelan//hit2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/7/7d/VO_Yelan_Light_Hit_Taken_03.ogg"))
            end
            if not isfile("Sounds//Yelan//hit3.ogg") then
                writefile("Sounds//Yelan//hit3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/3/3d/VO_Yelan_Light_Hit_Taken_06.ogg"))
            end
            if not isfile("Sounds//Yelan//die.ogg") then
                writefile("Sounds//Yelan//die.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/3/33/VO_Yelan_Fallen_02.ogg"))
            end
            if not isfile("Sounds//Yelan//a1.ogg") then
                writefile("Sounds//Yelan//a1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/9/90/VO_Yelan_Light_Hit_Taken_01.ogg"))
            end
            if not isfile("Sounds//Yelan//a2.ogg") then
                writefile("Sounds//Yelan//a2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/2/2d/VO_Yelan_Light_Attack_02.ogg"))
            end
            if not isfile("Sounds//Yelan//a3.ogg") then
                writefile("Sounds//Yelan//a3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/a/a4/VO_Yelan_Light_Attack_03.ogg"))
            end
            if not isfile("Sounds//Yelan//a4.ogg") then
                writefile("Sounds//Yelan//a4.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/7/7a/VO_Yelan_Light_Attack_06.ogg"))
            end
            local localPlayer = game.Players.LocalPlayer
            local module = require(ReplicatedStorage:WaitForChild("Effect"))
            local sound = Instance.new("Sound")
            sound.Volume = 3
            function make_sound(path)
                local newSound = sound:Clone()
                newSound.SoundId = getsynasset(path)
                newSound.Parent = workspace
                return newSound
            end
            local hello2Sound = make_sound("Sounds//Yelan//hello2.ogg")
            local sprint1Sound = make_sound("Sounds//Yelan//sprint1.ogg")
            local sprint2Sound = make_sound("Sounds//Yelan//sprint2.ogg")
            local sprint3Sound = make_sound("Sounds//Yelan//sprint3.ogg")
            local money1Sound = make_sound("Sounds//Yelan//money1.ogg")
            local money2Sound = make_sound("Sounds//Yelan//money2.ogg")
            local money3Sound = make_sound("Sounds//Yelan//money3.ogg")
            local skill1Sound = make_sound("Sounds//Yelan//skill1.ogg")
            local skill2Sound = make_sound("Sounds//Yelan//skill2.ogg")
            local skill3Sound = make_sound("Sounds//Yelan//skill3.ogg")
            local skill4Sound = make_sound("Sounds//Yelan//skill4.ogg")
            local skill5Sound = make_sound("Sounds//Yelan//skill5.ogg")
            local skill6Sound = make_sound("Sounds//Yelan//skill6.ogg")
            local hit1Sound = make_sound("Sounds//Yelan//hit1.ogg")
            local hit2Sound = make_sound("Sounds//Yelan//hit2.ogg")
            local hit3Sound = make_sound("Sounds//Yelan//hit3.ogg")
            local dieSound = make_sound("Sounds//Yelan//die.ogg")
            local a1Sound = make_sound("Sounds//Yelan//a1.ogg")
            local a2Sound = make_sound("Sounds//Yelan//a2.ogg")
            local a3Sound = make_sound("Sounds//Yelan//a3.ogg")
            local a4Sound = make_sound("Sounds//Yelan//a4.ogg")
            hello2Sound:Play()
            local talkHead = Instance.new("BillboardGui")
            local talkHeadText = Instance.new("TextLabel")
            talkHead.Name = "TalkHead"
            talkHead.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            talkHead.Active = true
            talkHead.AlwaysOnTop = true
            talkHead.LightInfluence = 1
            talkHead.Size = UDim2.new(20, 0, 2, 0)
            talkHead.StudsOffset = Vector3.new(0, 2.5, 0)
            talkHeadText.Name = "TalkHeadText"
            talkHeadText.Parent = talkHead
            talkHeadText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            talkHeadText.BackgroundTransparency = 1
            talkHeadText.BorderColor3 = Color3.fromRGB(0, 0, 0)
            talkHeadText.BorderSizePixel = 0
            talkHeadText.Size = UDim2.new(1, 0, 1, 0)
            talkHeadText.Font = Enum.Font.Kalam
            talkHeadText.Text = "You have no way to run now"
            talkHeadText.TextColor3 = Color3.fromRGB(255, 255, 255)
            talkHeadText.TextScaled = true
            talkHeadText.TextSize = 14
            talkHeadText.TextWrapped = true
            function WannaTalk(message)
                if localPlayer.Character.Head:FindFirstChild("TalkHead") then
                    localPlayer.Character.Head:FindFirstChild("TalkHead"):Destroy()
                end
                local bubble = talkHead:Clone()
                bubble.TalkHeadText.Text = message
                bubble.Parent = localPlayer.Character.Head
                game.Debris:AddItem(bubble, 2)
            end
            WannaTalk("In my line of work, combat skills are essential.")
            local lastMoneyLine = tick() - 10
            local lastBeli = localPlayer.Data.Beli.Value
            localPlayer.Data.Beli.Changed:Connect(function()
                if lastBeli < localPlayer.Data.Beli.Value and 3 <= tick() - lastMoneyLine then
                    lastMoneyLine = tick()
                    local pick = math.random(1, 3)
                    if pick ~= 1 then
                        if pick ~= 2 then
                            WannaTalk("A chest full of valuables... and a trove of potential clues.")
                            money3Sound:Play()
                        else
                            WannaTalk("Treasure... one way to draw your target out of hiding.")
                            money2Sound:Play()
                        end
                    else
                        WannaTalk("Easy money.")
                        money1Sound:Play()
                    end
                end
                lastBeli = localPlayer.Data.Beli.Value
            end)
            function SKILLSOUND()
                local pick = math.random(1, 6)
                if pick ~= 1 then
                    if pick ~= 2 then
                        if pick ~= 3 then
                            if pick ~= 4 then
                                if pick ~= 5 then
                                    WannaTalk("Things are about to get dicey.")
                                    skill6Sound:Play()
                                else
                                    WannaTalk("Here comes the catch.")
                                    skill5Sound:Play()
                                end
                            else
                                WannaTalk("Game's up, fun's over!")
                                skill4Sound:Play()
                            end
                        else
                            WannaTalk("Quietly now.")
                            skill3Sound:Play()
                        end
                    else
                        WannaTalk("Gotcha.")
                        skill2Sound:Play()
                    end
                else
                    WannaTalk("Busted.")
                    skill1Sound:Play()
                end
            end
            (function()
                return function()
                    local metatable = getrawmetatable(game)
                    local oldNamecall = metatable.__namecall
                    setreadonly(metatable, false)
                    metatable.__namecall = newcclosure(function(...)
                        local namecallmethod = getnamecallmethod()
                        local args = { ... }
                        if tostring(namecallmethod) == "InvokeServer" and (tostring(args[1]) == "" or tostring(args[1]) == " ") then
                            spawn(SKILLSOUND)
                        end
                        return oldNamecall(...)
                    end)
                end
            end)()()
            local lastHurt = tick() - 10
            function RefreshChar()
                wait(2)
                local health = localPlayer.Character.Humanoid.Health
                localPlayer.Character.Humanoid.HealthChanged:Connect(function()
                    if localPlayer.Character.Humanoid.Health < health then
                        lastHurt = tick()
                        local pick = math.random(1, 6)
                        if pick ~= 1 then
                            if pick ~= 2 then
                                hit3Sound:Play()
                            else
                                hit2Sound:Play()
                            end
                        else
                            hit1Sound:Play()
                        end
                    end
                    health = localPlayer.Character.Humanoid.Health
                end)
                localPlayer.Character.Humanoid.Died:Connect(function()
                    dieSound:Play()
                end)
                local lingeringLifeline = Instance.new("Tool")
                lingeringLifeline.RequiresHandle = false
                lingeringLifeline.CanBeDropped = false
                local active = junkB
                lingeringLifeline.Name = "Lingering Lifeline"
                active = false
                lingeringLifeline.Activated:Connect(function()
                    if active == false then
                        active = true
                        local pick = math.random(1, 3)
                        if pick ~= 1 then
                            if pick ~= 2 then
                                sprint3Sound:Play()
                            else
                                sprint2Sound:Play()
                            end
                        else
                            WannaTalk("Take it easy.")
                            sprint1Sound:Play()
                        end
                        local startTime = tick()
                        localPlayer.Character:SetAttribute("SpeedMultiplier", localPlayer.Character:GetAttribute("SpeedMultiplier") + 3)
                        repeat
                            wait()
                            local cloneFadeEffect = module.new("CloneFade")
                            cloneFadeEffect.replicate(cloneFadeEffect, {
                                Character = localPlayer.Character,
                                CFrame = localPlayer.Character.HumanoidRootPart.CFrame,
                                Midnight = true,
                            })
                            if 5 <= tick() - startTime then
                                break
                            end
                        until localPlayer.Character.Humanoid.Health == 0
                        localPlayer.Character:SetAttribute("SpeedMultiplier", localPlayer.Character:GetAttribute("SpeedMultiplier") - 3)
                        active = false
                    end
                end)
                lingeringLifeline.Parent = localPlayer.Backpack
            end
            localPlayer.CharacterAdded:Connect(RefreshChar)
            RefreshChar()
            for _, weapon in pairs(require(ReplicatedStorage.ClientWeapons)) do
                local attackStartCallback = weapon.attackStartCallback
                if not attackStartCallback then
                    continue
                end
                weapon.attackStartCallback = function(...)
                    if tostring(({ ... })[2]) ~= localPlayer.Name then
                        attackStartCallback(...)
                        return
                    end
                    local pick = math.random(1, 4)
                    if pick == 1 then
                        a1Sound:Play()
                        attackStartCallback(...)
                        return
                    end
                    if pick ~= 2 then
                        if pick ~= 3 then
                            a4Sound:Play()
                            attackStartCallback(...)
                            return
                        end
                        a3Sound:Play()
                        attackStartCallback(...)
                        return
                    end
                    a2Sound:Play()
                    attackStartCallback(...)
                end
            end
        end
        reg.yelanVoiceButton = { "Yelan Voice", reg.yelanVoiceFn }
        function reg.furinaVoiceFn(...)
            if not isfolder("Sounds") then
                makefolder("Sounds")
            end
            if not isfolder("Sounds//Furina") then
                makefolder("Sounds//Furina")
            end
            if not isfile("Sounds//Furina//hello2.ogg") then
                writefile("Sounds//Furina//hello2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/d/d5/VO_JA_Furina_Good_Morning.ogg"))
            end
            if not isfile("Sounds//Furina//money1.ogg") then
                writefile("Sounds//Furina//money1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/0/04/VO_JA_Furina_Opening_Treasure_Chest_01.ogg"))
            end
            if not isfile("Sounds//Furina//money2.ogg") then
                writefile("Sounds//Furina//money2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/9/92/VO_JA_Furina_Opening_Treasure_Chest_02.ogg"))
            end
            if not isfile("Sounds//Furina//money3.ogg") then
                writefile("Sounds//Furina//money3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/3/3b/VO_JA_Furina_Opening_Treasure_Chest_03.ogg"))
            end
            if not isfile("Sounds//Furina//skill1.ogg") then
                writefile("Sounds//Furina//skill1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/f/ff/VO_JA_Furina_Elemental_Skill_1_01.ogg"))
            end
            if not isfile("Sounds//Furina//skill2.ogg") then
                writefile("Sounds//Furina//skill2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/d/de/VO_JA_Furina_Elemental_Skill_1_02.ogg"))
            end
            if not isfile("Sounds//Furina//skill3.ogg") then
                writefile("Sounds//Furina//skill3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/8/8e/VO_JA_Furina_Elemental_Skill_1_03.ogg"))
            end
            if not isfile("Sounds//Furina//skill4.ogg") then
                writefile("Sounds//Furina//skill4.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/6/63/VO_JA_Furina_Elemental_Burst_01.ogg"))
            end
            if not isfile("Sounds//Furina//skill5.ogg") then
                writefile("Sounds//Furina//skill5.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/c/c4/VO_JA_Furina_Elemental_Burst_02.ogg"))
            end
            if not isfile("Sounds//Furina//skill6.ogg") then
                writefile("Sounds//Furina//skill6.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/f/fe/VO_JA_Furina_Elemental_Burst_03.ogg"))
            end
            if not isfile("Sounds//Furina//hit1.ogg") then
                writefile("Sounds//Furina//hit1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/e/e2/VO_JA_Furina_Heavy_Hit_Taken_03.ogg"))
            end
            if not isfile("Sounds//Furina//hit2.ogg") then
                writefile("Sounds//Furina//hit2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/f/f8/VO_JA_Furina_Heavy_Hit_Taken_04.ogg"))
            end
            if not isfile("Sounds//Furina//hit3.ogg") then
                writefile("Sounds//Furina//hit3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/4/41/VO_JA_Furina_Heavy_Hit_Taken_05.ogg"))
            end
            if not isfile("Sounds//Furina//die.ogg") then
                writefile("Sounds//Furina//die.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/0/08/VO_JA_Furina_Fallen_03.ogg"))
            end
            if not isfile("Sounds//Furina//a1.ogg") then
                writefile("Sounds//Furina//a1.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/6/66/VO_JA_Furina_Light_Attack_01.ogg"))
            end
            if not isfile("Sounds//Furina//a2.ogg") then
                writefile("Sounds//Furina//a2.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/2/24/VO_JA_Furina_Light_Attack_02.ogg"))
            end
            if not isfile("Sounds//Furina//a3.ogg") then
                writefile("Sounds//Furina//a3.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/b/b6/VO_JA_Furina_Light_Attack_03.ogg"))
            end
            if not isfile("Sounds//Furina//a4.ogg") then
                writefile("Sounds//Furina//a4.ogg", game:HttpGet("https://static.wikia.nocookie.net/gensin-impact/images/b/b6/VO_JA_Furina_Light_Attack_04.ogg"))
            end
            local localPlayer = game.Players.LocalPlayer
            require(game.ReplicatedStorage:WaitForChild("Effect"))
            local sound = Instance.new("Sound")
            sound.Volume = 3
            function make_sound(path)
                local newSound = sound:Clone()
                newSound.SoundId = getsynasset(path)
                newSound.Parent = workspace
                return newSound
            end
            local hello2Sound = make_sound("Sounds//Furina//hello2.ogg")
            local money1Sound = make_sound("Sounds//Furina//money1.ogg")
            local money2Sound = make_sound("Sounds//Furina//money2.ogg")
            local money3Sound = make_sound("Sounds//Furina//money3.ogg")
            local skill1Sound = make_sound("Sounds//Furina//skill1.ogg")
            local skill2Sound = make_sound("Sounds//Furina//skill2.ogg")
            local skill3Sound = make_sound("Sounds//Furina//skill3.ogg")
            local skill4Sound = make_sound("Sounds//Furina//skill4.ogg")
            local skill5Sound = make_sound("Sounds//Furina//skill5.ogg")
            local skill6Sound = make_sound("Sounds//Furina//skill6.ogg")
            local hit1Sound = make_sound("Sounds//Furina//hit1.ogg")
            local hit2Sound = make_sound("Sounds//Furina//hit2.ogg")
            local hit3Sound = make_sound("Sounds//Furina//hit3.ogg")
            local dieSound = make_sound("Sounds//Furina//die.ogg")
            local a1Sound = make_sound("Sounds//Furina//a1.ogg")
            local a2Sound = make_sound("Sounds//Furina//a2.ogg")
            local a3Sound = make_sound("Sounds//Furina//a3.ogg")
            local a4Sound = make_sound("Sounds//Furina//a4.ogg")
            hello2Sound:Play()
            local talkHead = Instance.new("BillboardGui")
            local talkHeadText = Instance.new("TextLabel")
            talkHead.Name = "TalkHead"
            talkHead.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            talkHead.Active = true
            talkHead.AlwaysOnTop = true
            talkHead.LightInfluence = 1
            talkHead.Size = UDim2.new(20, 0, 2, 0)
            talkHead.StudsOffset = Vector3.new(0, 2.5, 0)
            talkHeadText.Name = "TalkHeadText"
            talkHeadText.Parent = talkHead
            talkHeadText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            talkHeadText.BackgroundTransparency = 1
            talkHeadText.BorderColor3 = Color3.fromRGB(0, 0, 0)
            talkHeadText.BorderSizePixel = 0
            talkHeadText.Size = UDim2.new(1, 0, 1, 0)
            talkHeadText.Font = Enum.Font.Kalam
            talkHeadText.Text = "You have no way to run now"
            talkHeadText.TextColor3 = Color3.fromRGB(255, 255, 255)
            talkHeadText.TextScaled = true
            talkHeadText.TextSize = 14
            talkHeadText.TextWrapped = true
            function WannaTalk(message)
                if localPlayer.Character.Head:FindFirstChild("TalkHead") then
                    localPlayer.Character.Head:FindFirstChild("TalkHead"):Destroy()
                end
                local bubble = talkHead:Clone()
                bubble.TalkHeadText.Text = message
                bubble.Parent = localPlayer.Character.Head
                game.Debris:AddItem(bubble, 2)
            end
            WannaTalk("Ohayou... Fuwaaa~ ...Konna ni hayaku okiru hitsuyou aru no kai? Mou sukoshi netete mo... Ii to omou kedo...")
            local lastMoneyLine = tick() - 10
            local lastBeli = localPlayer.Data.Beli.Value
            localPlayer.Data.Beli.Changed:Connect(function(...)
                if lastBeli < localPlayer.Data.Beli.Value and 3 <= tick() - lastMoneyLine then
                    lastMoneyLine = tick()
                    local pick = math.random(1, 3)
                    if pick ~= 1 then
                        if pick ~= 2 then
                            WannaTalk("Omoshiroi mono wa ookereba ooi hodo ii.")
                            money3Sound:Play()
                        else
                            WannaTalk("Uketoru to ii. Kohon'... Boku ga yurusou!")
                            money2Sound:Play()
                        end
                    else
                        WannaTalk("Keeki ni notta oukan no you ni, yosougai no sapuraizu da ne.")
                        money1Sound:Play()
                    end
                end
                lastBeli = localPlayer.Data.Beli.Value
            end)
            function SKILLSOUND()
                local pick = math.random(1, 6)
                if pick == 1 then
                    WannaTalk("Boku wo tataeyou!")
                    skill1Sound:Play()
                    return
                end
                if pick == 2 then
                    WannaTalk("O-hirome da!")
                    skill2Sound:Play()
                    return
                end
                if pick == 3 then
                    WannaTalk("Jaja~n!")
                    skill3Sound:Play()
                    return
                end
                if pick == 4 then
                    WannaTalk("Sekai wo nekkyou no uzu ni.")
                    skill4Sound:Play()
                    return
                end
                if pick ~= 5 then
                    WannaTalk("Utae, boku no na no moto ni!")
                    skill6Sound:Play()
                    return
                end
                WannaTalk("Hikari-kagayaku ga ii!")
                skill5Sound:Play()
            end
            (function()
                return function()
                    local metatable = getrawmetatable(game)
                    local oldNamecall = metatable.__namecall
                    setreadonly(metatable, false)
                    metatable.__namecall = newcclosure(function(...)
                        local namecallmethod = getnamecallmethod()
                        local args = { ... }
                        if tostring(namecallmethod) == "InvokeServer" and (tostring(args[1]) == "" or tostring(args[1]) == " ") then
                            spawn(SKILLSOUND)
                        end
                        return oldNamecall(...)
                    end)
                end
            end)()()
            local lastHurt = tick() - 10
            function RefreshChar()
                wait(2)
                local health = localPlayer.Character.Humanoid.Health
                localPlayer.Character.Humanoid.HealthChanged:Connect(function()
                    if localPlayer.Character.Humanoid.Health < health then
                        lastHurt = tick()
                        local pick = math.random(1, 6)
                        if pick ~= 1 then
                            if pick ~= 2 then
                                hit3Sound:Play()
                            else
                                hit2Sound:Play()
                            end
                        else
                            hit1Sound:Play()
                        end
                    end
                    health = localPlayer.Character.Humanoid.Health
                end)
                localPlayer.Character.Humanoid.Died:Connect(function()
                    dieSound:Play()
                end)
            end
            localPlayer.CharacterAdded:Connect(RefreshChar)
            RefreshChar()
            for _, weapon in pairs(require(game.ReplicatedStorage.ClientWeapons)) do
                local attackStartCallback = weapon.attackStartCallback
                if not attackStartCallback then
                    continue
                end
                weapon.attackStartCallback = function(...)
                    if tostring(({ ... })[2]) == localPlayer.Name then
                        local pick = math.random(1, 4)
                        if pick ~= 1 then
                            if pick ~= 2 then
                                if pick ~= 3 then
                                    a4Sound:Play()
                                else
                                    a3Sound:Play()
                                end
                            else
                                a2Sound:Play()
                            end
                        else
                            a1Sound:Play()
                        end
                    end
                    attackStartCallback(...)
                end
            end
        end
        reg.furinaVoiceButton = { "Furina Voice [JP]", reg.furinaVoiceFn }
        function reg.florentinoVoiceFn()
            reg.fakeToolToName = 690409029
            if not isfolder("Sounds") then
                makefolder("Sounds")
            end
            if not isfolder("Sounds//Florentino") then
                makefolder("Sounds//Florentino")
            end
            if not isfile("Sounds//Florentino//money1.mp3") then
                writefile("Sounds//Florentino//money1.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/0/0b/Florentino.mp3"))
            end
            if not isfile("Sounds//Florentino//money2.mp3") then
                writefile("Sounds//Florentino//money2.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/9/95/Florentino2.mp3"))
            end
            if not isfile("Sounds//Florentino//money3.mp3") then
                writefile("Sounds//Florentino//money3.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/b/bb/Florentino3.mp3"))
            end
            if not isfile("Sounds//Florentino//skill1.mp3") then
                writefile("Sounds//Florentino//skill1.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/d/d7/Florentino4.mp3"))
            end
            if not isfile("Sounds//Florentino//skill2.mp3") then
                writefile("Sounds//Florentino//skill2.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/e/ef/Florentino5.mp3"))
            end
            if not isfile("Sounds//Florentino//skill3.mp3") then
                writefile("Sounds//Florentino//skill3.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/6/67/Florentino6.mp3"))
            end
            if not isfile("Sounds//Florentino//skill4.mp3") then
                writefile("Sounds//Florentino//skill4.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/9/9a/Florentino7.mp3"))
            end
            if not isfile("Sounds//Florentino//skill5.mp3") then
                writefile("Sounds//Florentino//skill5.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/d/da/Florentino8.mp3"))
            end
            if not isfile("Sounds//Florentino//skill6.mp3") then
                writefile("Sounds//Florentino//skill6.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/f/fc/Florentino9.mp3"))
            end
            if not isfile("Sounds//Florentino//die.mp3") then
                writefile("Sounds//Florentino//die.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/4/48/Florentino10.mp3"))
            end
            if not isfile("Sounds//Florentino//a1.mp3") then
                writefile("Sounds//Florentino//a1.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/b/ba/I.001.ogg"))
            end
            if not isfile("Sounds//Florentino//a2.mp3") then
                writefile("Sounds//Florentino//a2.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/1/11/I.002.ogg"))
            end
            if not isfile("Sounds//Florentino//a3.mp3") then
                writefile("Sounds//Florentino//a3.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/8/82/I.003.ogg"))
            end
            if not isfile("Sounds//Florentino//a4.mp3") then
                writefile("Sounds//Florentino//a4.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/e/eb/FlorentinoZ4.mp3"))
            end
            if not isfile("Sounds//Florentino//a5.mp3") then
                writefile("Sounds//Florentino//a5.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/f/fb/FlorentinoZ5.mp3"))
            end
            if not isfile("Sounds//Florentino//a6.mp3") then
                writefile("Sounds//Florentino//a6.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/f/fe/FlorentinoZ6.mp3"))
            end
            if not isfile("Sounds//Florentino//a7.mp3") then
                writefile("Sounds//Florentino//a7.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/9/9f/FlorentinoZ7.mp3"))
            end
            if not isfile("Sounds//Florentino//a8.mp3") then
                writefile("Sounds//Florentino//a8.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/a/a3/FlorentinoZ8.mp3"))
            end
            if not isfile("Sounds//Florentino//a9.mp3") then
                writefile("Sounds//Florentino//a9.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/7/76/FlorentinoZ9.mp3"))
            end
            if not isfile("Sounds//Florentino//a10.mp3") then
                writefile("Sounds//Florentino//a10.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/c/ce/FlorentinoZ10.mp3"))
            end
            if not isfile("Sounds//Florentino//a11.mp3") then
                writefile("Sounds//Florentino//a11.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/d/de/FlorentinoZ11.mp3"))
            end
            if not isfile("Sounds//Florentino//a12.mp3") then
                writefile("Sounds//Florentino//a12.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/b/b4/FlorentinoZ12.mp3"))
            end
            if not isfile("Sounds//Florentino//a13.mp3") then
                writefile("Sounds//Florentino//a13.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/a/a8/FlorentinoZ13.mp3"))
            end
            if not isfile("Sounds//Florentino//a14.mp3") then
                writefile("Sounds//Florentino//a14.mp3", game:HttpGet("https://static.wikia.nocookie.net/pholotino/images/b/b3/FlorentinoZ14.mp3"))
            end
            local localPlayer = game.Players.LocalPlayer
            local sound = Instance.new("Sound")
            sound.Volume = 3
            function make_sound(path)
                local newSound = sound:Clone()
                newSound.SoundId = getcustomasset(path)
                newSound.Parent = workspace
                return newSound
            end
            local money1Sound = make_sound("Sounds//Florentino//money1.mp3")
            local money2Sound = make_sound("Sounds//Florentino//money2.mp3")
            local money3Sound = make_sound("Sounds//Florentino//money3.mp3")
            local skill1Sound = make_sound("Sounds//Florentino//skill1.mp3")
            local skill2Sound = make_sound("Sounds//Florentino//skill2.mp3")
            local skill3Sound = make_sound("Sounds//Florentino//skill3.mp3")
            local skill4Sound = make_sound("Sounds//Florentino//skill4.mp3")
            local skill5Sound = make_sound("Sounds//Florentino//skill5.mp3")
            local skill6Sound = make_sound("Sounds//Florentino//skill6.mp3")
            local dieSound = make_sound("Sounds//Florentino//die.mp3")
            local a1Sound = make_sound("Sounds//Florentino//a1.mp3")
            local a2Sound = make_sound("Sounds//Florentino//a2.mp3")
            local a3Sound = make_sound("Sounds//Florentino//a3.mp3")
            local a4Sound = make_sound("Sounds//Florentino//a4.mp3")
            local a5Sound = make_sound("Sounds//Florentino//a5.mp3")
            local a6Sound = make_sound("Sounds//Florentino//a6.mp3")
            local a7Sound = make_sound("Sounds//Florentino//a7.mp3")
            local a8Sound = make_sound("Sounds//Florentino//a8.mp3")
            local a9Sound = make_sound("Sounds//Florentino//a9.mp3")
            local a10Sound = make_sound("Sounds//Florentino//a10.mp3")
            local a11Sound = make_sound("Sounds//Florentino//a11.mp3")
            local a12Sound = make_sound("Sounds//Florentino//a12.mp3")
            local a13Sound = make_sound("Sounds//Florentino//a13.mp3")
            local a14Sound = make_sound("Sounds//Florentino//a14.mp3")
            local talkHead = Instance.new("BillboardGui")
            local talkHeadText = Instance.new("TextLabel")
            talkHead.Name = "TalkHead"
            talkHead.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            talkHead.Active = true
            talkHead.AlwaysOnTop = true
            talkHead.LightInfluence = 1
            talkHead.Size = UDim2.new(20, 0, 2, 0)
            talkHead.StudsOffset = Vector3.new(0, 2.5, 0)
            talkHeadText.Name = "TalkHeadText"
            talkHeadText.Parent = talkHead
            talkHeadText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            talkHeadText.BackgroundTransparency = 1
            talkHeadText.BorderColor3 = Color3.fromRGB(0, 0, 0)
            talkHeadText.BorderSizePixel = 0
            talkHeadText.Size = UDim2.new(1, 0, 1, 0)
            talkHeadText.Font = Enum.Font.Kalam
            talkHeadText.Text = "You have no way to run now"
            talkHeadText.TextColor3 = Color3.fromRGB(255, 255, 255)
            talkHeadText.TextScaled = true
            talkHeadText.TextSize = 14
            talkHeadText.TextWrapped = true
            function WannaTalk(message)
                if localPlayer.Character.Head:FindFirstChild("TalkHead") then
                    localPlayer.Character.Head:FindFirstChild("TalkHead"):Destroy()
                end
                local bubble = talkHead:Clone()
                bubble.TalkHeadText.Text = message
                bubble.Parent = localPlayer.Character.Head
                game.Debris:AddItem(bubble, 2)
            end
            WannaTalk("Loaded")
            local lastMoneyLine = tick() - 10
            local lastBeli = localPlayer.Data.Beli.Value
            localPlayer.Data.Beli.Changed:Connect(function()
                if lastBeli < localPlayer.Data.Beli.Value and 3 <= tick() - lastMoneyLine then
                    lastMoneyLine = tick()
                    local pick = math.random(1, 3)
                    if pick ~= 1 then
                        if pick ~= 2 then
                            WannaTalk("Une minute de combat")
                            money3Sound:Play()
                        else
                            WannaTalk("Gah! Touché!")
                            money2Sound:Play()
                        end
                    else
                        WannaTalk("Wow!")
                        money1Sound:Play()
                    end
                end
                lastBeli = localPlayer.Data.Beli.Value
            end)
            function SKILLSOUND()
                local pick = math.random(1, 6)
                if pick == 1 then
                    WannaTalk("Luck be with me")
                    skill1Sound:Play()
                    return
                end
                if pick == 2 then
                    WannaTalk("Let the dance begin")
                    skill2Sound:Play()
                    return
                end
                if pick == 3 then
                    WannaTalk("Watch me")
                    skill3Sound:Play()
                    return
                end
                if pick == 4 then
                    WannaTalk("Here we go")
                    skill4Sound:Play()
                    return
                end
                if pick ~= 5 then
                    WannaTalk("Step first, thrust later")
                    skill6Sound:Play()
                    return
                end
                WannaTalk("Fairly well")
                skill5Sound:Play()
            end
            do
                ((function()
                    return function()
                        local metatable = getrawmetatable(game)
                        local oldNamecall = metatable.__namecall
                        setreadonly(metatable, false)
                        metatable.__namecall = newcclosure(function(...)
                            local namecallmethod = getnamecallmethod()
                            local args = { ... }
                            if tostring(namecallmethod) == "InvokeServer" and (tostring(args[1]) == "" or tostring(args[1]) == " ") then
                                spawn(SKILLSOUND)
                            end
                            return oldNamecall(...)
                        end)
                    end
                end)())()
            end
            tick()
            function RefreshChar()
                wait(2)
                localPlayer.Character.Humanoid.Died:Connect(function()
                    dieSound:Play()
                end)
                local character = localPlayer.Character
                while true do
                    if not wait() then
                        return
                    end
                    if not character then
                        wait(30)
                        continue
                    end
                    local pick = math.random(1, 14)
                    if pick == 1 then
                        WannaTalk("Uhm! The fragrance of romance is truly intoxicating")
                        a1Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 2 then
                        WannaTalk("Ahh! Shall I compare thee to a summer’s day?")
                        a2Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 3 then
                        WannaTalk("Aha! A wonderful day for a duel among gentleman!")
                        a3Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 4 then
                        WannaTalk("Shunizu ba vawhor!")
                        a4Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 5 then
                        WannaTalk("Min chonghoran iwing")
                        a5Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 6 then
                        WannaTalk("Min naho n’athaparan ivawbanan")
                        a6Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 7 then
                        WannaTalk("Fairest ladies, thy lips are like … whatever I’ll finish this later")
                        a7Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 8 then
                        WannaTalk("With whom do I have a date today?")
                        a8Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 9 then
                        WannaTalk("You have bad form my friend")
                        a9Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 10 then
                        WannaTalk("It’s good to spend sometime with lower folks")
                        a10Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 11 then
                        WannaTalk("I’d wear a Fedora but they haven’t invented them yet")
                        a11Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick == 12 then
                        WannaTalk("Try not to bleed on my shoes")
                        a12Sound:Play()
                        wait(30)
                        continue
                    end
                    if pick ~= 13 then
                        WannaTalk("Ah! Relationships are such a bother!")
                        a14Sound:Play()
                        wait(30)
                        continue
                    end
                    WannaTalk("Any lady here that needs saving?")
                    a13Sound:Play()
                    wait(30)
                end
            end
            localPlayer.CharacterAdded:Connect(RefreshChar)
            RefreshChar()
        end
        reg.florentinoVoiceButton = { "Florentino Voice", reg.florentinoVoiceFn }
        function reg.gojoVoiceFn()
            if not isfolder("Sounds") then
                makefolder("Sounds")
            end
            if not isfolder("Sounds//Gojo") then
                makefolder("Sounds//Gojo")
            end
            if not isfile("Sounds//Gojo//money1.mp3") then
                writefile("Sounds//Gojo//money1.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/c/cf/Audio1153-move03.ogg"))
            end
            if not isfile("Sounds//Gojo//money2.mp3") then
                writefile("Sounds//Gojo//money2.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/a/a3/Audio1153-move04.ogg"))
            end
            if not isfile("Sounds//Gojo//money3.mp3") then
                writefile("Sounds//Gojo//money3.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/4/40/Audio1153-death01.ogg"))
            end
            if not isfile("Sounds//Gojo//skill1.mp3") then
                writefile("Sounds//Gojo//skill1.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/d/dd/Audio1153-move17.ogg"))
            end
            if not isfile("Sounds//Gojo//skill2.mp3") then
                writefile("Sounds//Gojo//skill2.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/1/15/Audio1153-move18.ogg"))
            end
            if not isfile("Sounds//Gojo//skill3.mp3") then
                writefile("Sounds//Gojo//skill3.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/a/aa/Audio1153-move19.ogg"))
            end
            if not isfile("Sounds//Gojo//skill4.mp3") then
                writefile("Sounds//Gojo//skill4.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/3/34/Audio1153-ult01.ogg"))
            end
            if not isfile("Sounds//Gojo//skill5.mp3") then
                writefile("Sounds//Gojo//skill5.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/d/d4/Audio1153-ult02.ogg"))
            end
            if not isfile("Sounds//Gojo//die.mp3") then
                writefile("Sounds//Gojo//die.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/3/36/Audio1153-death02.ogg"))
            end
            if not isfile("Sounds//Gojo//a1.mp3") then
                writefile("Sounds//Gojo//a1.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/5/5b/Audio1153-move01.ogg"))
            end
            if not isfile("Sounds//Gojo//a2.mp3") then
                writefile("Sounds//Gojo//a2.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/a/a9/Audio1153-move02.ogg"))
            end
            if not isfile("Sounds//Gojo//a3.mp3") then
                writefile("Sounds//Gojo//a3.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/d/de/Audio1153-move05.ogg"))
            end
            if not isfile("Sounds//Gojo//a4.mp3") then
                writefile("Sounds//Gojo//a4.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/e/e7/Audio1153-move06.ogg"))
            end
            if not isfile("Sounds//Gojo//a5.mp3") then
                writefile("Sounds//Gojo//a5.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/3/30/Audio1153-move07.ogg"))
            end
            if not isfile("Sounds//Gojo//a6.mp3") then
                writefile("Sounds//Gojo//a6.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/9/9a/Audio1153-move08.ogg"))
            end
            if not isfile("Sounds//Gojo//a7.mp3") then
                writefile("Sounds//Gojo//a7.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/2/23/Audio1153-move09.ogg"))
            end
            if not isfile("Sounds//Gojo//a8.mp3") then
                writefile("Sounds//Gojo//a8.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/6/6c/Audio1153-move10.ogg"))
            end
            if not isfile("Sounds//Gojo//a9.mp3") then
                writefile("Sounds//Gojo//a9.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/5/58/Audio1153-move11.ogg"))
            end
            if not isfile("Sounds//Gojo//a10.mp3") then
                writefile("Sounds//Gojo//a10.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/d/d4/Audio1153-move12.ogg"))
            end
            if not isfile("Sounds//Gojo//a11.mp3") then
                writefile("Sounds//Gojo//a11.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/b/bb/Audio1153-move13.ogg"))
            end
            if not isfile("Sounds//Gojo//a12.mp3") then
                writefile("Sounds//Gojo//a12.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/a/af/Audio1153-move14.ogg"))
            end
            if not isfile("Sounds//Gojo//a13.mp3") then
                writefile("Sounds//Gojo//a13.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/2/21/Audio1153-move15.ogg"))
            end
            if not isfile("Sounds//Gojo//a14.mp3") then
                writefile("Sounds//Gojo//a14.mp3", game:HttpGet("https://static.wikia.nocookie.net/mobile-legends/images/b/ba/Audio1153-move16.ogg"))
            end
            local localPlayer = game.Players.LocalPlayer
            local sound = Instance.new("Sound")
            sound.Volume = 3
            function make_sound(path)
                local newSound = sound:Clone()
                newSound.SoundId = getcustomasset(path)
                newSound.Parent = workspace
                return newSound
            end
            local money1Sound = make_sound("Sounds//Gojo//money1.mp3")
            local money2Sound = make_sound("Sounds//Gojo//money2.mp3")
            local money3Sound = make_sound("Sounds//Gojo//money3.mp3")
            local skill1Sound = make_sound("Sounds//Gojo//skill1.mp3")
            local skill2Sound = make_sound("Sounds//Gojo//skill2.mp3")
            local skill3Sound = make_sound("Sounds//Gojo//skill3.mp3")
            local skill4Sound = make_sound("Sounds//Gojo//skill4.mp3")
            local skill5Sound = make_sound("Sounds//Gojo//skill5.mp3")
            local dieSound = make_sound("Sounds//Gojo//die.mp3")
            local a1Sound = make_sound("Sounds//Gojo//a1.mp3")
            local a2Sound = make_sound("Sounds//Gojo//a2.mp3")
            local a3Sound = make_sound("Sounds//Gojo//a3.mp3")
            local a4Sound = make_sound("Sounds//Gojo//a4.mp3")
            local a5Sound = make_sound("Sounds//Gojo//a5.mp3")
            local a6Sound = make_sound("Sounds//Gojo//a6.mp3")
            local a7Sound = make_sound("Sounds//Gojo//a7.mp3")
            local a8Sound = make_sound("Sounds//Gojo//a8.mp3")
            local a9Sound = make_sound("Sounds//Gojo//a9.mp3")
            local a10Sound = make_sound("Sounds//Gojo//a10.mp3")
            local a11Sound = make_sound("Sounds//Gojo//a11.mp3")
            local a12Sound = make_sound("Sounds//Gojo//a12.mp3")
            local a13Sound = make_sound("Sounds//Gojo//a13.mp3")
            local a14Sound = make_sound("Sounds//Gojo//a14.mp3")
            local billboardGui = Instance.new("BillboardGui")
            local talkHeadText = Instance.new("TextLabel")
            billboardGui.Name = "TalkHead"
            billboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            billboardGui.Active = true
            billboardGui.AlwaysOnTop = true
            billboardGui.LightInfluence = 1
            billboardGui.Size = UDim2.new(20, 0, 2, 0)
            billboardGui.StudsOffset = Vector3.new(0, 2.5, 0)
            talkHeadText.Name = "TalkHeadText"
            talkHeadText.Parent = billboardGui
            talkHeadText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            talkHeadText.BackgroundTransparency = 1
            talkHeadText.BorderColor3 = Color3.fromRGB(0, 0, 0)
            talkHeadText.BorderSizePixel = 0
            talkHeadText.Size = UDim2.new(1, 0, 1, 0)
            talkHeadText.Font = Enum.Font.Kalam
            talkHeadText.Text = "You have no way to run now"
            talkHeadText.TextColor3 = Color3.fromRGB(255, 255, 255)
            talkHeadText.TextScaled = true
            talkHeadText.TextSize = 14
            talkHeadText.TextWrapped = true
            function WannaTalk(message)
                if localPlayer.Character.Head:FindFirstChild("TalkHead") then
                    localPlayer.Character.Head:FindFirstChild("TalkHead"):Destroy()
                end
                local billboardGui = billboardGui:Clone()
                billboardGui.TalkHeadText.Text = message
                billboardGui.Parent = localPlayer.Character.Head
                game.Debris:AddItem(billboardGui, 2)
            end
            WannaTalk("Loaded")
            local lastMoneyLine = tick() - 10
            local lastBeli = localPlayer.Data.Beli.Value
            localPlayer.Data.Beli.Changed:Connect(function()
                if not (lastBeli < localPlayer.Data.Beli.Value) then
                    lastBeli = localPlayer.Data.Beli.Value
                    return
                end
                if not (3 <= tick() - lastMoneyLine) then
                    lastBeli = localPlayer.Data.Beli.Value
                    return
                else
                    lastMoneyLine = tick()
                    local pick = math.random(1, 3)
                    if pick == 1 then
                        WannaTalk("お待た〜！")
                        money1Sound:Play()
                        lastBeli = localPlayer.Data.Beli.Value
                        return
                    end
                    if pick ~= 2 then
                        WannaTalk("お目が高い。")
                        money3Sound:Play()
                        lastBeli = localPlayer.Data.Beli.Value
                        return
                    end
                    WannaTalk("まだまだ！")
                    money2Sound:Play()
                    lastBeli = localPlayer.Data.Beli.Value
                    return
                end
            end)
            function SKILLSOUND()
                local pick = math.random(1, 6)
                if pick ~= 1 then
                    if pick ~= 2 then
                        if pick ~= 3 then
                            if pick ~= 4 then
                                if pick == 5 then
                                    WannaTalk("なるほど。")
                                    skill5Sound:Play()
                                end
                            else
                                WannaTalk("勝つさ。")
                                skill4Sound:Play()
                            end
                        else
                            WannaTalk("行ってらっしゃい。")
                            skill3Sound:Play()
                        end
                    else
                        WannaTalk("お疲れ様さん。")
                        skill2Sound:Play()
                    end
                else
                    WannaTalk("イエーイ！一件落着！")
                    skill1Sound:Play()
                end
            end
            do
                ((function()
                    return function()
                        local metatable = getrawmetatable(game)
                        local oldNamecall = metatable.__namecall
                        setreadonly(metatable, false)
                        metatable.__namecall = newcclosure(function(...)
                            local namecallmethod = getnamecallmethod()
                            local args = { ... }
                            if tostring(namecallmethod) == "InvokeServer" and (tostring(args[1]) == "" or tostring(args[1]) == " ") then
                                spawn(SKILLSOUND)
                            end
                            return oldNamecall(...)
                        end)
                    end
                end)())()
            end
            tick()
            function RefreshChar()
                wait(2)
                localPlayer.Character.Humanoid.Died:Connect(function()
                    dieSound:Play()
                end)
                local character = localPlayer.Character
                while true do
                    if not wait() then
                        break
                    end
                    if character then
                        local pick = math.random(1, 14)
                        if pick ~= 1 then
                            if pick ~= 2 then
                                if pick ~= 3 then
                                    if pick ~= 4 then
                                        if pick ~= 5 then
                                            if pick ~= 6 then
                                                if pick ~= 7 then
                                                    if pick ~= 8 then
                                                        if pick ~= 9 then
                                                            if pick ~= 10 then
                                                                if pick ~= 11 then
                                                                    if pick ~= 12 then
                                                                        if pick ~= 13 then
                                                                            WannaTalk("五条悟の大好きなところで山手線ゲーム！")
                                                                            a14Sound:Play()
                                                                        else
                                                                            WannaTalk("目標を設定したら、後はひたすら駆け上がるだけ。")
                                                                            a13Sound:Play()
                                                                        end
                                                                    else
                                                                        WannaTalk("僕はいつだって生徒思いのナイスガイさ。")
                                                                        a12Sound:Play()
                                                                    end
                                                                else
                                                                    WannaTalk("いっそのこと上の連中、全員殺してしまおうか。")
                                                                    a11Sound:Play()
                                                                end
                                                            else
                                                                WannaTalk("本気でやれ。もっと欲張れ。")
                                                                a10Sound:Play()
                                                            end
                                                        else
                                                            WannaTalk("まあっ、好きな地獄を選んでよ。")
                                                            a9Sound:Play()
                                                        end
                                                    else
                                                        WannaTalk("牙を剥くのが僕だけだと思ってんなら、痛い目見るよ。")
                                                        a8Sound:Play()
                                                    end
                                                else
                                                    WannaTalk("無限はね、至る所にあるんだよ。")
                                                    a7Sound:Play()
                                                end
                                            else
                                                WannaTalk("楽しくなってきた。")
                                                a6Sound:Play()
                                            end
                                        else
                                            WannaTalk("夢があるんだ。")
                                            a5Sound:Play()
                                        end
                                    else
                                        WannaTalk("何が目的か知らないけど、一人でも死んだら、僕らの負けだ。")
                                        a4Sound:Play()
                                    end
                                else
                                    WannaTalk("大丈夫。僕から離れないでね。")
                                    a3Sound:Play()
                                end
                            else
                                WannaTalk("おみやげは期待するな。")
                                a2Sound:Play()
                            end
                        else
                            WannaTalk("さて。どこから行こうか。")
                            a1Sound:Play()
                        end
                    end
                    wait(30)
                end
            end
            localPlayer.CharacterAdded:Connect(RefreshChar)
            RefreshChar()
        end
        reg.gojoVoiceButton = { "Gojo Voiceline", reg.gojoVoiceFn }
        reg.goldenGatlingGunButton = { [1] = "Golden Gatling Gun" }
        reg.goldenGatlingGunButton[2] = function()
            if not game.Lighting:FindFirstChild("Golden Gatling Gun") then
                game:GetObjects("rbxassetid://13898956770")[1].Parent = game.Lighting
            end
            local localPlayer = game.Players.LocalPlayer
            local clone = game.Lighting:FindFirstChild("Golden Gatling Gun"):Clone()
            local part = clone:WaitForChild("Part")
            local holdAnim = Instance.new("Animation")
            holdAnim.AnimationId = "rbxassetid://507768375"
            local gunAnim = Instance.new("Animation")
            gunAnim.AnimationId = "rbxassetid://4286232844"
            local holdTrack = localPlayer.Character.Humanoid:LoadAnimation(holdAnim)
            local gunTrack = localPlayer.Character.Humanoid:LoadAnimation(gunAnim)
            local equipped = false
            clone.Equipped:Connect(function()
                equipped = true
                holdTrack:Play()
                gunTrack:Play()
            end)
            clone.Unequipped:Connect(function()
                equipped = false
                holdTrack:Stop()
                gunTrack:Stop()
            end)
            local mouse = localPlayer:GetMouse()
            local mouseDown = false
            mouse.Button1Down:Connect(function()
                mouseDown = true
            end)
            mouse.Button1Up:Connect(function()
                mouseDown = false
            end)
            clone.Parent = localPlayer.Backpack
            while true do
                if not wait() then
                    break
                end
                if not mouseDown or not equipped then
                    continue
                end
                clone.Fire:Play()
                local vec = Vector3.new(math.random(-100, 100), math.random(-100, 100), math.random(-100, 100))
                local bullet = Instance.new("Part", workspace)
                local trail = Instance.new("Trail", bullet)
                trail.FaceCamera = true
                trail.Lifetime = 0.3
                trail.MinLength = 0.15
                trail.LightEmission = 0.25
                local trailStart = Instance.new("Attachment", bullet)
                trailStart.Position = Vector3.new(0.2, 0, 0)
                trailStart.Name = "Attachment1"
                local trailEnd = Instance.new("Attachment", bullet)
                trailEnd.Position = Vector3.new(-0.2, 0, 0)
                trailEnd.Name = "Attachment1"
                trail.Attachment0 = trailStart
                trail.Attachment1 = trailEnd
                bullet.Name = "Bullet"
                bullet.BrickColor = BrickColor.new("Smoky gray")
                bullet.Shape = "Ball"
                bullet.Material = Enum.Material.Metal
                bullet.TopSurface = 0
                bullet.BottomSurface = 0
                bullet.Size = Vector3.new(1, 1, 1)
                bullet.Transparency = 1
                bullet.CFrame = CFrame.new(part.CFrame.p, mouse.Hit.p)
                bullet.CanCollide = false
                local startColor = Color3.new(255, 255, 0)
                local endColor = Color3.new(213, 115, 61)
                local keypoints = {}
                table.insert(keypoints, NumberSequenceKeypoint.new(0, 1))
                table.insert(keypoints, NumberSequenceKeypoint.new(0.25, 0))
                table.insert(keypoints, NumberSequenceKeypoint.new(1, 1))
                local sequence = NumberSequence.new(keypoints)
                local colorSeq = ColorSequence.new(startColor, endColor)
                trail.Transparency = sequence
                trail.Color = colorSeq
                local bodyVelocity = Instance.new("BodyVelocity", bullet)
                bodyVelocity.MaxForce = Vector3.new(9000000000, 9000000000, 9000000000)
                bodyVelocity.Velocity = mouse.Hit.lookVector * 625 + vec
                game.Debris:AddItem(bullet, 1)
                bullet.Touched:Connect(function(hit)
                    if hit.Parent:FindFirstChild("Humanoid") and not game.Players:FindFirstChild(hit.Parent.Name) then
                        sethiddenproperty(game.Players.LocalPlayer, "SimulationRadius", math.huge)
                        hit.Parent.Humanoid.Health = 0
                    end
                end)
            end
        end
        reg.tripleDarkbladeButton = { [1] = "Triple Darkblade" }
        reg.tripleDarkbladeButton[2] = function(...)
            junkA = 635009742
            if not game.Lighting:FindFirstChild("DarkBladeZ") then
                game:GetObjects("rbxassetid://8234622904")[1].Parent = game.Lighting
            end
            repeat
                wait()
            until game.Lighting:FindFirstChild("DarkBladeZ")
            local player = game.Players.LocalPlayer
            local character = player.Character
            local humanoid = character.Humanoid
            local playerGui = player.PlayerGui
            local idleTrack = humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.idle)
            local atk1Track = humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.atk1)
            local atk2Track = humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.atk2)
            local atk3Track = humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.atk3)
            local atk4Track = humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.atk4)
            humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.Z1)
            local z2Track = humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.Z2)
            humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.X1)
            local x2Track = humanoid:LoadAnimation(game.Lighting.DarkBladeZ.ani.X2)
            if not playerGui:FindFirstChild("DarkBladeZgui") then
                game.Lighting.DarkBladeZ.DarkBladeZgui:Clone().Parent = playerGui
                playerGui.DarkBladeZgui.Skills.Visible = false
            end
            local tripleDarkBlade = Instance.new("Tool")
            tripleDarkBlade.Name = "Triple DarkBlade"
            tripleDarkBlade.ToolTip = "Sword"
            tripleDarkBlade.CanBeDropped = false
            local equipped = false
            local combo = 1
            local bladeTool = tripleDarkBlade:Clone()
            bladeTool.Parent = player.Backpack
            local localPlayer = game.Players.LocalPlayer
            local playerSelf, getMouse = localPlayer, localPlayer.GetMouse
            getMouse(playerSelf).Button1Down:Connect(function()
                if equipped ~= true then
                    return
                end
                if combo ~= 1 then
                    if combo ~= 2 then
                        if combo ~= 3 then
                            if combo == 4 then
                                combo = 1
                                atk4Track:Play()
                            end
                        else
                            combo = 4
                            atk3Track:Play()
                        end
                    else
                        combo = 3
                        atk2Track:Play()
                    end
                else
                    combo = 2
                    atk1Track:Play()
                end
                spawn(function()
                    local bodyVelocity = Instance.new("BodyVelocity", character.HumanoidRootPart)
                    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bodyVelocity.Velocity = character.HumanoidRootPart.CFrame.LookVector * 25
                    game.Debris:AddItem(bodyVelocity, 0.1)
                    character.Humanoid.WalkSpeed = 5
                    wait(0.3)
                    character.Humanoid.WalkSpeed = 16
                end)
                local sound = Instance.new("Sound", character.Head)
                sound.SoundId = "rbxassetid://127484918"
                sound.Volume = 1
                sound:Play()
                game.Debris:AddItem(sound, 0.5)
            end)
            character.ChildAdded:Connect(function(child)
                if child.Name ~= bladeTool.Name then
                    return
                end
                idleTrack:Play()
                equipped = true
                playerGui.DarkBladeZgui.Skills.Visible = true
                if character:FindFirstChild("SheathTamYoru") then
                    character:FindFirstChild("SheathTamYoru"):Destroy()
                end
                if character:FindFirstChild("TamYoru") then
                    return
                else
                    local tamYoru = game.Lighting.DarkBladeZ.TamYoru:Clone()
                    tamYoru.Parent = character
                    tamYoru.Trai:SetPrimaryPartCFrame(character.LeftHand.CFrame)
                    tamYoru.Trai.LeftHand.WeldConstraint.Part0 = character.LeftHand
                    tamYoru.Phai:SetPrimaryPartCFrame(character.RightHand.CFrame)
                    tamYoru.Phai.RightHand.WeldConstraint.Part0 = character.RightHand
                    tamYoru.Mieng:SetPrimaryPartCFrame(character.Head.CFrame)
                    tamYoru.Mieng.Head.WeldConstraint.Part0 = character.Head
                    return
                end
            end)
            character.ChildRemoved:Connect(function(child)
                if child.Name == bladeTool.Name then
                    idleTrack:Stop()
                    equipped = false
                    playerGui.DarkBladeZgui.Skills.Visible = false
                    if character:FindFirstChild("TamYoru") then
                        character:FindFirstChild("TamYoru"):Destroy()
                    end
                    if not character:FindFirstChild("SheathTamYoru") then
                        local sheathTamYoru = game.Lighting.DarkBladeZ.SheathTamYoru:Clone()
                        sheathTamYoru.Parent = character
                        sheathTamYoru:SetPrimaryPartCFrame(character.UpperTorso.CFrame)
                        sheathTamYoru.UpperTorso.WeldConstraint.Part0 = character.UpperTorso
                    end
                end
            end)
            local zOnCooldown = false
            local xOnCooldown = false
            function thoudsandslash(...)
                local spawnFn = junkA
                spawnFn = spawn
                spawnFn(function()
                    local slash = game.Lighting.DarkBladeZ.Slash:Clone()
                    game.Debris:AddItem(slash, 4)
                    slash.Parent = workspace
                    slash.CFrame = character.HumanoidRootPart.CFrame * CFrame.fromOrientation(0, 3.15, 1.5) * CFrame.new(1, 0, 5)
                    local bodyVelocity = Instance.new("BodyVelocity", slash)
                    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bodyVelocity.Velocity = player.Character.HumanoidRootPart.CFrame.LookVector * 60
                    local tweenService = game:GetService("TweenService")
                    local goal = { Transparency = 1 }
                    tweenService.Create(tweenService, slash, TweenInfo.new(4), goal):Play()
                end)
                spawn(function()
                    local slash = game.Lighting.DarkBladeZ.Slash:Clone()
                    game.Debris:AddItem(slash, 4)
                    slash.Parent = workspace
                    slash.CFrame = character.HumanoidRootPart.CFrame * CFrame.fromOrientation(0, -3.6, 1.5) * CFrame.new(1, 0, 5)
                    local bodyVelocity = Instance.new("BodyVelocity", slash)
                    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bodyVelocity.Velocity = player.Character.HumanoidRootPart.CFrame.LookVector * 60 + player.Character.HumanoidRootPart.CFrame.RightVector * 30
                    local tweenService = game:GetService("TweenService")
                    local goal = { Transparency = 1 }
                    tweenService.Create(tweenService, slash, TweenInfo.new(4), goal):Play()
                end)
                spawn(function()
                    local slash = game.Lighting.DarkBladeZ.Slash:Clone()
                    game.Debris:AddItem(slash, 4)
                    slash.Parent = workspace
                    slash.CFrame = character.HumanoidRootPart.CFrame * CFrame.fromOrientation(0, 3.6, 1.5) * CFrame.new(1, 0, 5)
                    local bodyVelocity = Instance.new("BodyVelocity", slash)
                    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bodyVelocity.Velocity = player.Character.HumanoidRootPart.CFrame.LookVector * 60 + player.Character.HumanoidRootPart.CFrame.RightVector * -30
                    local tweenService = game:GetService("TweenService")
                    local goal = { Transparency = 1 }
                    tweenService.Create(tweenService, slash, TweenInfo.new(4), goal):Play()
                end)
            end
            function fastmove(_)
                local hit, hitPos = workspace:FindPartOnRay(Ray.new(character.HumanoidRootPart.CFrame.p, character.HumanoidRootPart.CFrame.LookVector * 50), character)
                character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -(hitPos - character.HumanoidRootPart.CFrame.p).Magnitude)
                local ball = game.Lighting.DarkBladeZ.Ball_Skill2:Clone()
                game.Debris:AddItem(ball, 1)
                ball.Parent = workspace
                ball.CFrame = character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 25)
                spawn(function()
                    ball.Anchored = true
                    while true do
                        pcall(function()
                            ball.CFrame = ball.CFrame * CFrame.fromEulerAnglesXYZ(0.1, 0.1, 0.1)
                        end)
                        wait(0.01)
                    end
                end)
                local tweenService = game:GetService("TweenService")
                local goal = { Transparency = 1 }
                goal.Size = Vector3.new(50, 50, 50)
                tweenService.Create(tweenService, ball, TweenInfo.new(1), goal):Play()
            end
            function activeZ()
                local cooldown = playerGui.DarkBladeZgui.Skills.GUI.Z.Cooldown
                if zOnCooldown == false then
                    zOnCooldown = true
                    thoudsandslash()
                    x2Track:Play()
                    cooldown.Size = UDim2.new(1, 0, 1, -1)
                    local tweenService = game:GetService("TweenService")
                    local goal = { Size = UDim2.new(0, 0, 1, -1) }
                    tweenService.Create(tweenService, cooldown, TweenInfo.new(7), goal):Play()
                    wait(7)
                    zOnCooldown = false
                end
            end
            function activeX()
                local cooldown = playerGui.DarkBladeZgui.Skills.GUI.X.Cooldown
                if xOnCooldown == false then
                    xOnCooldown = true
                    z2Track:Play()
                    wait(0.5)
                    fastmove()
                    cooldown.Size = UDim2.new(1, 0, 1, -1)
                    local tweenService = game:GetService("TweenService")
                    local goal = { Size = UDim2.new(0, 0, 1, -1) }
                    tweenService.Create(tweenService, cooldown, TweenInfo.new(8), goal):Play()
                    wait(8)
                    xOnCooldown = false
                end
            end
            game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
                if not gameProcessed and input.KeyCode == Enum.KeyCode.Z and equipped == true then
                    activeZ()
                end
            end)
            game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
                if not gameProcessed and input.KeyCode == Enum.KeyCode.X and equipped == true then
                    activeX()
                end
            end)
            playerGui.DarkBladeZgui.Skills.Z.MouseButton1Click:Connect(function()
                activeZ()
            end)
            playerGui.DarkBladeZgui.Skills.X.MouseButton1Click:Connect(function()
                activeX()
            end)
        end
        local adminCmdxButton = {
            [1] = "Admin CMDX",
            [2] = function()
                TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage("All Admin Commands: -cola -gboat -raun -gun -vncube -remap -place")
                local localPlayer = game.Players.LocalPlayer
                localPlayer:GetMouse()
                local character = localPlayer.Character
                local userInput = game:GetService("UserInputService")
                _G.flyb = false
                local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
                local mouse = localPlayer:GetMouse()
                local flying = false
                function onSeated(seated, _)
                    if not seated then
                        _G.flyb = false
                    else
                        _G.flyb = true
                    end
                end
                character.Humanoid.Seated:Connect(onSeated)
                function greenb()
                    local boats = workspace.Boats
                    if not boats then
                        return
                    end
                    for _, descendant in pairs(boats:GetDescendants()) do
                        if descendant:IsA("Part") or descendant:IsA("MeshPart") or descendant:IsA("Seat") or descendant:IsA("VehicleSeat") or descendant:IsA("WedgePart") then
                            descendant.BrickColor = BrickColor.new("Lime green")
                            descendant.Material = Enum.Material.ForceField
                            continue
                        end
                    end
                end
                userInput.InputBegan:Connect(function(input, gameProcessed)
                    if input.KeyCode == Enum.KeyCode.W and not (_G.flyb ~= true or gameProcessed) then
                        flying = true
                        local bodyVelocity = Instance.new("BodyVelocity", humanoidRootPart)
                        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        while true do
                            if flying ~= true then
                                break
                            end
                            bodyVelocity.Velocity = mouse.Hit.lookVector * 100
                            delay(0, function()
                                local boats = workspace.Boats
                                if not boats then
                                    return
                                end
                                for _, descendant in pairs(boats:GetDescendants()) do
                                    if not descendant:IsA("BodyVelocity") then
                                        if descendant:IsA("BodyPosition") then
                                            descendant:Destroy()
                                            continue
                                        end
                                        if not descendant:IsA("BodyGyro") then
                                            continue
                                        else
                                            descendant:Destroy()
                                            continue
                                        end
                                    end
                                    descendant.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                    descendant.Velocity = mouse.Hit.lookVector * 100
                                end
                            end)
                            wait()
                        end
                    end
                end)
                userInput.InputEnded:Connect(function(input, gameProcessed)
                    if not (input.KeyCode ~= Enum.KeyCode.W or gameProcessed) then
                        flying = false
                        if humanoidRootPart:FindFirstChildOfClass("BodyVelocity") then
                            humanoidRootPart:FindFirstChildOfClass("BodyVelocity"):remove()
                        end
                    end
                end)
                game.Players.LocalPlayer.Chatted:Connect(function(message)
                    if message ~= "-gboat" then
                        if message == "-remap" then
                            workspace.Map.Parent = nil
                        end
                    else
                        greenb()
                    end
                end)
                TextChatService.SendingMessage:Connect(function(message)
                    local text = message.Text
                    if text ~= "-gboat" then
                        if text == "-remap" then
                            workspace.Map.Parent = nil
                        end
                    else
                        greenb()
                    end
                end)
                local character = game.Players.LocalPlayer.Character
                function map()
                    local characterPart = Instance.new("Part")
                    characterPart.Size = Vector3.new(7, 7, 7)
                    characterPart.Anchored = true
                    characterPart.CanCollide = true
                    characterPart.CastShadow = false
                    characterPart.Parent = character
                    characterPart.Position = Vector3.new(0, 100, 0)
                    for i = 1, 100 do
                        local rowPart = characterPart:Clone()
                        rowPart.Parent = character
                        rowPart.Position = characterPart.Position + Vector3.new(7 * i, 0, 0)
                        rowPart.Anchored = true
                        rowPart.Size = Vector3.new(rowPart.Size.X, rowPart.Size.Y + math.random(1, 5), rowPart.Size.Z)
                        if i == 50 then
                            character.HumanoidRootPart.CFrame = CFrame.new(rowPart.Position + Vector3.new(140, 200, 50))
                        end
                        for i = 1, 100 do
                            local tile = rowPart:Clone()
                            tile.Parent = character
                            tile.Position = rowPart.Position + Vector3.new(0, 0, 7 * i)
                            tile.Size = Vector3.new(rowPart.Size.X, rowPart.Size.Y + math.random(1, 50), rowPart.Size.Z)
                        end
                    end
                    characterPart:Destroy()
                end
                function eff()
                    local part = Instance.new("Part")
                    part.Parent = workspace
                    part.Anchored = true
                    part.CanCollide = false
                    part.Transparency = 1
                    part.Position = character.HumanoidRootPart.Position
                    part.Size = Vector3.new(30.151, 0.05, 32.215)
                    game.Debris:AddItem(part, 5)
                    delay(0, function()
                        local fxPart = part
                        while true do
                            fxPart.CFrame = fxPart.CFrame * CFrame.new(0, 0, 0) * CFrame.fromEulerAnglesXYZ(0, 0.1, 0)
                            wait()
                        end
                    end)
                    local decal = Instance.new("Decal", part)
                    decal.Texture = "http://www.roblox.com/asset/?id=153700391"
                    decal.Face = "Bottom"
                    local decal = Instance.new("Decal", part)
                    decal.Texture = "http://www.roblox.com/asset/?id=153700391"
                    decal.Face = "Top"
                end
                function eff2()
                    local part = Instance.new("Part")
                    part.Parent = workspace
                    part.Anchored = true
                    part.CanCollide = false
                    part.Transparency = 1
                    part.Position = character.HumanoidRootPart.Position
                    part.Size = Vector3.new(30.151, 0.05, 32.215)
                    game.Debris:AddItem(part, 10)
                    delay(0, function()
                        local fxPart = part
                        while true do
                            fxPart.CFrame = fxPart.CFrame * CFrame.new(0, 0, 0) * CFrame.fromEulerAnglesXYZ(0, 0.1, 0)
                            wait()
                        end
                    end)
                    local decal = Instance.new("Decal", part)
                    decal.Texture = "http://www.roblox.com/asset/?id=153700391"
                    decal.Face = "Bottom"
                    local decal = Instance.new("Decal", part)
                    decal.Texture = "http://www.roblox.com/asset/?id=153700391"
                    decal.Face = "Top"
                end
                function fake_s()
                    local sky = Instance.new("Sky")
                    sky.SkyboxBk = "http://www.roblox.com/asset/?id=8772734"
                    sky.SkyboxDn = "http://www.roblox.com/asset/?id=8772734"
                    sky.SkyboxFt = "http://www.roblox.com/asset/?id=8772734"
                    sky.SkyboxLf = "http://www.roblox.com/asset/?id=8772734"
                    sky.SkyboxRt = "http://www.roblox.com/asset/?id=8772734"
                    sky.SkyboxUp = "http://www.roblox.com/asset/?id=8772734"
                    sky.Parent = game.Lighting
                    character.Humanoid.Died:Connect(function()
                        sky:Destroy()
                    end)
                end
                game.Players.LocalPlayer.Chatted:Connect(function(message)
                    if message == "-place" then
                        character.HumanoidRootPart.Anchored = true
                        eff()
                        wait(3)
                        map()
                        local colorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting)
                        colorCorrectionEffect.TintColor = Color3.fromRGB(0, 0, 0)
                        game.Debris:AddItem(colorCorrectionEffect, 1)
                        fake_s()
                        wait(1)
                        eff2()
                        character.HumanoidRootPart.Anchored = false
                    end
                end)
                TextChatService.SendingMessage:Connect(function(message)
                    if message.Text == "-place" then
                        character.HumanoidRootPart.Anchored = true
                        eff()
                        wait(3)
                        map()
                        local colorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting)
                        colorCorrectionEffect.TintColor = Color3.fromRGB(0, 0, 0)
                        game.Debris:AddItem(colorCorrectionEffect, 1)
                        fake_s()
                        wait(1)
                        eff2()
                        character.HumanoidRootPart.Anchored = false
                    end
                end)
                local localPlayer = game.Players.LocalPlayer
                function drinks(tool)
                    tool.GripForward = Vector3.new(-0.013, -0.413, -0.91)
                    tool.GripPos = Vector3.new(1.453, -0.293, -0.715)
                    tool.GripRight = Vector3.new(0.999, -0.032, 0)
                    tool.GripUp = Vector3.new(0.029, 0.91, -0.414)
                    wait(1)
                    tool.GripForward = Vector3.new(0, 0, -1)
                    tool.GripPos = Vector3.new(0, 0, 0)
                    tool.GripRight = Vector3.new(1, 0, 0)
                    tool.GripUp = Vector3.new(0, 1, 0)
                end
                function makecola()
                    local bloxyCola = Instance.new("Tool")
                    bloxyCola.Name = "Bloxy Cola"
                    bloxyCola.ToolTip = "Admin's Drink"
                    bloxyCola.CanBeDropped = false
                    local handle = Instance.new("Part")
                    handle.Anchored = false
                    handle.Transparency = 1
                    handle.Size = Vector3.new(3.229, 3.033, 0.058)
                    handle.Name = "Handle"
                    local decal = Instance.new("Decal", handle)
                    decal.Texture = "http://www.roblox.com/asset/?id=28591133"
                    decal.Face = "Front"
                    local decal = Instance.new("Decal", handle)
                    decal.Texture = "http://www.roblox.com/asset/?id=28591133"
                    decal.Face = "Back"
                    handle.Parent = bloxyCola
                    local cola = bloxyCola:Clone()
                    cola.Parent = localPlayer.Backpack
                    cola.Equipped:Connect(function(mouse)
                        mouse.Button1Down:connect(function()
                            drinks(cola)
                        end)
                    end)
                end
                game.Players.LocalPlayer.Chatted:Connect(function(message)
                    if message == "-cola" then
                        makecola()
                    end
                end)
                TextChatService.SendingMessage:Connect(function(message)
                    if message.Text == "-cola" then
                        makecola()
                    end
                end)
                local function makeAdminGun()
                    local holdAnim = Instance.new("Animation")
                    holdAnim.AnimationId = "rbxassetid://2900937014"
                    local fireAnim = Instance.new("Animation")
                    fireAnim.AnimationId = "rbxassetid://2900960934"
                    local adminsGun = Instance.new("Tool")
                    adminsGun.Name = "Admin's Gun"
                    adminsGun.ToolTip = "Cre: acsu123#9826"
                    adminsGun.CanBeDropped = false
                    local handle = Instance.new("Part")
                    handle.Size = Vector3.new(0.05, 1.518, 2.579)
                    handle.Transparency = 1
                    handle.CanCollide = false
                    local decal = Instance.new("Decal", handle)
                    decal.Texture = "rbxassetid://1537643509"
                    decal.Face = "Left"
                    local decal = Instance.new("Decal", handle)
                    decal.Texture = "rbxassetid://1503712490"
                    decal.Face = "Right"
                    local pointLight = Instance.new("PointLight", handle)
                    pointLight.Range = 6
                    pointLight.Enabled = false
                    pointLight.Color = Color3.new(0.333333, 1, 1)
                    local sound = Instance.new("Sound", handle)
                    sound.SoundId = "http://www.roblox.com/asset?id=130113322"
                    sound.TimePosition = 0
                    sound.Volume = 1
                    local part = Instance.new("Part")
                    part.Size = Vector3.new(0.1, 0.1, 0.1)
                    part.Anchored = true
                    part.CanCollide = true
                    part.Transparency = 1
                    local trail = Instance.new("Trail", part)
                    local trailStart = Instance.new("Attachment", part)
                    local trailEnd = Instance.new("Attachment", part)
                    trailEnd.Position = Vector3.new(trailEnd.Position.X, trailEnd.Position.Y + 0.1, trailEnd.Position.Z)
                    trail.Attachment0 = trailStart
                    trail.Attachment1 = trailEnd
                    handle.Name = "Handle"
                    handle.Parent = adminsGun
                    adminsGun.GripForward = Vector3.new(0, 0.152, -0.988)
                    adminsGun.GripPos = Vector3.new(0, -0.567, 0.357)
                    adminsGun.GripRight = Vector3.new(1, 0, 0)
                    adminsGun.GripUp = Vector3.new(0, 0.988, 0.152)
                    local localPlayer = game.Players.LocalPlayer
                    local playerMouse = localPlayer:GetMouse()
                    local character = localPlayer.Character
                    if character and character.HumanoidRootPart ~= nil then
                        local gun = adminsGun:Clone()
                        gun.Parent = localPlayer.Backpack
                        playerMouse.Icon = "rbxasset://textures/GunCursor.png"
                        local holdTrack = character.Humanoid:LoadAnimation(holdAnim)
                        local fireTrack = character.Humanoid:LoadAnimation(fireAnim)
                        gun.Unequipped:Connect(function(_)
                            holdTrack:Stop()
                        end)
                        gun.Equipped:Connect(function(mouse)
                            holdTrack:Play()
                            mouse.Button1Down:connect(function()
                                fireTrack:Play()
                                gun.Handle.Sound:Play()
                                delay(0, function()
                                    local bullet = part:Clone()
                                    bullet.CFrame = gun.Handle.CFrame
                                    bullet.Parent = game:GetService("Workspace")
                                    wait(0.1)
                                    bullet.Position = playerMouse.hit.p
                                end)
                                if not playerMouse.Target then
                                    return
                                end
                                if not playerMouse.Target.Parent:FindFirstChildOfClass("Humanoid") then
                                    return
                                else
                                    playerMouse.Target.Parent:FindFirstChildOfClass("Humanoid").Health = 0
                                    local pointLight = gun.Handle.PointLight:Clone()
                                    pointLight.Parent = playerMouse.Target.Parent.HumanoidRootPart
                                    pointLight.Enabled = true
                                    pointLight.Range = pointLight.Range + 2
                                    spawn(function()
                                        for _, child in pairs(playerMouse.Target.Parent:GetChildren()) do
                                            if not child:IsA("MeshPart") then
                                                continue
                                            end
                                            child.Anchored = true
                                            child.BrickColor = BrickColor.new("Toothpaste")
                                            local goal = { Transparency = 1 }
                                            game.TweenService:Create(child, TweenInfo.new(1), goal):Play()
                                        end
                                    end)
                                    return
                                end
                            end)
                        end)
                    end
                end
                game.Players.LocalPlayer.Chatted:Connect(function(message)
                    if message == "-gun" then
                        makeAdminGun()
                    end
                end)
                TextChatService.SendingMessage:Connect(function(message)
                    if message.Text == "-gun" then
                        makeAdminGun()
                    end
                end)
                local localPlayer = game.Players.LocalPlayer
                local faces = { [1] = "Back", [2] = "Bottom", [3] = "Front", [4] = "Left", [5] = "Right" }
                faces[6] = "Top"
                local chatted = localPlayer.Chatted
                local signal, connect = chatted, chatted.Connect
                local function switchToFruit(fruitName)
                    if fruitName ~= "Bomb Fruit" then
                        if fruitName ~= "Ice Fruit" then
                            if fruitName ~= "Dragon Fruit" then
                                if fruitName == "Flame Fruit" then
                                    game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SwitchFruit", "Flame-Flame")
                                end
                            else
                                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SwitchFruit", "Dragon-Dragon")
                            end
                        else
                            game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SwitchFruit", "Ice-Ice")
                        end
                    else
                        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SwitchFruit", "Bomb-Bomb")
                    end
                end
                local function makeFakeFruit(...)
                    local tool = Instance.new("Tool")
                    local name = (...)
                    tool.Name = name
                    tool.ToolTip = "Fruit"
                    local sizeX = 1.378
                    local sizeY = 1.378
                    local handle = Instance.new("Part")
                    handle.Size = Vector3.new(sizeX, sizeY, 1.378)
                    handle.BrickColor = select(2, ...)
                    handle.Material = select(3, ...)
                    handle.Anchored = false
                    handle.CanCollide = true
                    handle.Transparency = select(5, ...)
                    local faceList = faces
                    local textureId = select(4, ...)
                    for _, face in pairs(faceList) do
                        local texture = Instance.new("Texture", handle)
                        texture.Transparency = 0.6
                        texture.StudsPerTileU = 0.8
                        texture.StudsPerTileV = 0.8
                        texture.Texture = "http://www.roblox.com/asset/?id=186569490"
                        texture.Face = tostring(face)
                    end
                    handle.Name = "Handle"
                    handle.Parent = tool
                    tool.Parent = workspace
                    tool.Handle.CFrame = localPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(math.random(-30, 30), math.random(30, 40), math.random(-30, 30))
                    local pickedUp = false
                    tool.Handle.Touched:Connect(function(hit)
                        if hit.Parent.Name == localPlayer.Name and pickedUp == false then
                            pickedUp = true
                            tool.Parent = localPlayer.Backpack
                        end
                    end)
                    tool.Equipped:Connect(function(mouse)
                        mouse.Button1Down:connect(function()
                            if localPlayer.PlayerGui:FindFirstChild("EatFruit") then
                                return
                            end
                            local eatFruit = Instance.new("ScreenGui")
                            local eatFruitFrame = Instance.new("Frame")
                            local eat = Instance.new("TextButton")
                            local drop = Instance.new("TextButton")
                            local nVmind = Instance.new("TextButton")
                            local chat = Instance.new("TextLabel")
                            local tittle = Instance.new("TextLabel")
                            eatFruit.Name = "EatFruit"
                            eatFruit.Parent = game.CoreGui
                            eatFruit.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                            eatFruitFrame.Parent = eatFruit
                            eatFruitFrame.BackgroundColor3 = Color3.new(0.0235294, 0.0235294, 0.0235294)
                            eatFruitFrame.BackgroundTransparency = 0.60000002384186
                            eatFruitFrame.BorderSizePixel = 0
                            eatFruitFrame.Position = UDim2.new(0.246913582, 0, 0.490566045, 0)
                            eatFruitFrame.Size = UDim2.new(0.418981493, 0, 0.248427674, 0)
                            eat.Name = "Eat"
                            eat.Parent = eatFruitFrame
                            eat.BackgroundColor3 = Color3.new(0.0235294, 0.0235294, 0.0235294)
                            eat.BackgroundTransparency = 0.60000002384186
                            eat.BorderColor3 = Color3.new(0.105882, 0.164706, 0.207843)
                            eat.Position = UDim2.new(1.03683245, 0, 0, 0)
                            eat.Size = UDim2.new(0.307550639, 0, 0.24683544, 0)
                            eat.Font = Enum.Font.SourceSansBold
                            eat.Text = "Eat"
                            eat.TextColor3 = Color3.new(1, 1, 1)
                            eat.TextScaled = true
                            eat.TextSize = 14
                            eat.TextStrokeTransparency = 0
                            eat.TextWrapped = true
                            drop.Name = "Drop"
                            drop.Parent = eatFruitFrame
                            drop.BackgroundColor3 = Color3.new(0.0235294, 0.0235294, 0.0235294)
                            drop.BackgroundTransparency = 0.60000002384186
                            drop.BorderColor3 = Color3.new(0.105882, 0.164706, 0.207843)
                            drop.Position = UDim2.new(1.03683245, 0, 0.291139245, 0)
                            drop.Size = UDim2.new(0.307550639, 0, 0.24683544, 0)
                            drop.Font = Enum.Font.SourceSansBold
                            drop.Text = "Drop"
                            drop.TextColor3 = Color3.new(1, 1, 1)
                            drop.TextScaled = true
                            drop.TextSize = 14
                            drop.TextStrokeTransparency = 0
                            drop.TextWrapped = true
                            nVmind.Name = "NVmind"
                            nVmind.Parent = eatFruitFrame
                            nVmind.BackgroundColor3 = Color3.new(0.0235294, 0.0235294, 0.0235294)
                            nVmind.BackgroundTransparency = 0.60000002384186
                            nVmind.BorderColor3 = Color3.new(0.105882, 0.164706, 0.207843)
                            nVmind.Position = UDim2.new(1.03683245, 0, 0.75316453, 0)
                            nVmind.Size = UDim2.new(0.307550639, 0, 0.24683544, 0)
                            nVmind.Font = Enum.Font.SourceSansBold
                            nVmind.Text = "Nevermind"
                            nVmind.TextColor3 = Color3.new(1, 1, 1)
                            nVmind.TextScaled = true
                            nVmind.TextSize = 14
                            nVmind.TextStrokeTransparency = 0
                            nVmind.TextWrapped = true
                            chat.Name = "chat"
                            chat.Parent = eatFruitFrame
                            chat.BackgroundColor3 = Color3.new(1, 1, 1)
                            chat.BackgroundTransparency = 1
                            chat.Position = UDim2.new(0.0331491716, 0, 0.164556965, 0)
                            chat.Size = UDim2.new(0.913443804, 0, 0.658227861, 0)
                            chat.Font = Enum.Font.SourceSansBold
                            chat.Text = ""
                            chat.TextColor3 = Color3.new(1, 1, 1)
                            chat.TextScaled = true
                            chat.TextSize = 14
                            chat.TextStrokeTransparency = 0
                            chat.TextWrapped = true
                            tittle.Name = "tittle"
                            tittle.Parent = eatFruitFrame
                            tittle.BackgroundColor3 = Color3.new(1, 1, 1)
                            tittle.BackgroundTransparency = 1
                            tittle.Position = UDim2.new(0.00736648263, 0, -0.322784811, 0)
                            tittle.Size = UDim2.new(0.320441991, 0, 0.310126573, 0)
                            tittle.Font = Enum.Font.SourceSansBold
                            tittle.Text = "Blox Fruit"
                            tittle.TextColor3 = Color3.new(1, 1, 1)
                            tittle.TextScaled = true
                            tittle.TextSize = 14
                            tittle.TextStrokeTransparency = 0
                            tittle.TextWrapped = true
                            delay(0, function()
                                for i = 1, 39 do
                                    chat.Text = string.sub("What do you wish to do with this fruit?", 1, i)
                                    wait()
                                end
                            end)
                            drop.MouseButton1Click:Connect(function()
                                local dropped = tool:Clone()
                                dropped.Parent = workspace
                                dropped.Handle.CanCollide = true
                                dropped.Handle.CFrame = localPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 2, -5)
                                tool:Destroy()
                                delay(0, function()
                                    for i = 1, 16 do
                                        chat.Text = string.sub("[Fruit dropped.]", 1, i)
                                        wait()
                                    end
                                end)
                                eatFruit:Destroy()
                            end)
                            eat.MouseButton1Click:Connect(function()
                                drop.Visible = false
                                eat.Visible = false
                                nVmind.Visible = false
                                delay(0, function()
                                    for i = 1, 14 do
                                        chat.Text = string.sub("[Fruit eaten.]", 1, i)
                                        wait()
                                    end
                                end)
                                wait(1)
                                for _, child in pairs(localPlayer.Backpack:GetChildren()) do
                                    if not child:IsA("Tool") then
                                        continue
                                    end
                                    if child.ToolTip ~= "Blox Fruit" then
                                        continue
                                    end
                                    child.TextureId = textureId
                                    switchToFruit(name)
                                    tool:Destroy()
                                    eatFruit:Destroy()
                                end
                            end)
                            nVmind.MouseButton1Click:Connect(function()
                                eatFruit:Destroy()
                            end)
                        end)
                    end)
                end
                local function giveRandomFruit()
                    local pick = math.random(1, 13)
                    if pick ~= 1 then
                        if pick ~= 2 then
                            if pick ~= 3 then
                                if pick ~= 4 then
                                    if pick ~= 5 then
                                        if pick ~= 6 then
                                            if pick ~= 7 then
                                                if pick ~= 8 then
                                                    if pick ~= 9 then
                                                        if pick ~= 10 then
                                                            if pick ~= 11 then
                                                                if pick == 12 then
                                                                    makeFakeFruit("Dough Fruit", BrickColor.new("Brick yellow"), Enum.Material.SmoothPlastic, "rbxassetid://4506843413", 0)
                                                                end
                                                            else
                                                                makeFakeFruit("Gravity Fruit", BrickColor.new("Eggplant"), Enum.Material.Neon, "rbxassetid://3439825227", 0)
                                                            end
                                                        else
                                                            makeFakeFruit("Rumble Fruit", BrickColor.new("Cyan"), Enum.Material.Neon, "rbxassetid://3368497238", 0)
                                                        end
                                                    else
                                                        makeFakeFruit("Magma Fruit", BrickColor.new("Maroon"), Enum.Material.SmoothPlastic, "rbxassetid://2874526126", 0)
                                                    end
                                                else
                                                    makeFakeFruit("Rubber Fruit", BrickColor.new("Pink"), Enum.Material.SmoothPlastic, "rbxassetid://2874527003", 0)
                                                end
                                            else
                                                makeFakeFruit("Light Fruit", BrickColor.new("New Yeller"), Enum.Material.SmoothPlastic, "rbxassetid://2874526305", 0)
                                            end
                                        else
                                            makeFakeFruit("Sand Fruit", BrickColor.new("Cork"), Enum.Material.SmoothPlastic, "rbxassetid://3421077118", 0)
                                        end
                                    else
                                        makeFakeFruit("Ice Fruit", BrickColor.new("Toothpaste"), Enum.Material.SmoothPlastic, "rbxassetid://2874526541", 0)
                                    end
                                else
                                    makeFakeFruit("Flame Fruit", BrickColor.new("Br. yellowish orange"), Enum.Material.SmoothPlastic, "rbxassetid://2874527656", 0)
                                end
                            else
                                makeFakeFruit("Smoke Fruit", BrickColor.new("Medium stone grey"), Enum.Material.SmoothPlastic, "rbxassetid://3045632238", 0)
                            end
                        else
                            makeFakeFruit("Human: Buddah Fruit", BrickColor.new("Deep orange"), Enum.Material.Neon, "rbxassetid://2874526827", 0.2)
                        end
                    else
                        makeFakeFruit("Bomb Fruit", BrickColor.new("Bright red"), Enum.Material.SmoothPlastic, "rbxassetid://3016412575", 0)
                    end
                end
                connect(signal, function(message)
                    if message ~= "-rain 100" then
                        if message ~= "-rain 10" then
                            if message ~= "-rain" then
                                if message == "-rain 1000" then
                                    for i = 1, 1000 do
                                        giveRandomFruit()
                                        wait(0.1)
                                    end
                                end
                            else
                                giveRandomFruit()
                            end
                        else
                            for i = 1, 10 do
                                giveRandomFruit()
                                wait(0.5)
                            end
                        end
                    else
                        for i = 1, 100 do
                            giveRandomFruit()
                            wait(0.5)
                        end
                    end
                end)
                TextChatService.SendingMessage:Connect(function(message)
                    local text = message.Text
                    if text ~= "-rain 100" then
                        if text ~= "-rain 10" then
                            if text ~= "-rain" then
                                if text == "-rain 1000" then
                                    for i = 1, 1000 do
                                        giveRandomFruit()
                                        wait(0.1)
                                    end
                                end
                            else
                                giveRandomFruit()
                            end
                        else
                            for i = 1, 10 do
                                giveRandomFruit()
                                wait(0.5)
                            end
                        end
                    else
                        for i = 1, 100 do
                            giveRandomFruit()
                            wait(0.5)
                        end
                    end
                end)
                local faces = { [1] = "Back", [2] = "Bottom", [3] = "Front", [4] = "Left", [5] = "Right", [6] = "Top" }
                function vncube()
                    local vn = Instance.new("Part")
                    vn.Size = Vector3.new(10, 10, 10)
                    for _, face in pairs(faces) do
                        local decal = Instance.new("Decal", vn)
                        decal.Texture = "http://www.roblox.com/asset/?id=1061273365"
                        decal.Face = tostring(face)
                    end
                    vn.CastShadow = false
                    vn.Name = "VN"
                    vn.Parent = workspace
                    vn.CFrame = localPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 50, 5)
                end
                game.Players.LocalPlayer.Chatted:Connect(function(message)
                    if message == "-vncube" then
                        vncube()
                    end
                end)
                TextChatService.SendingMessage:Connect(function(message)
                    if message.Text == "-vncube" then
                        vncube()
                    end
                end)
            end,
        }
        local acsusSwordButton = {
            [1] = "acsu's sword",
            [2] = function()
                _G.dmg1 = 113
                _G.dmg2 = 101
                _G.dmg3 = 153
                local skillList = Instance.new("ScreenGui")
                local skills = Instance.new("Frame")
                local skillsTitle = Instance.new("TextLabel")
                local skillsLevel = Instance.new("TextLabel")
                local black = Instance.new("Frame")
                local line9 = Instance.new("Frame")
                local line8 = Instance.new("Frame")
                local line7 = Instance.new("Frame")
                local line6 = Instance.new("Frame")
                local line5 = Instance.new("Frame")
                local line4 = Instance.new("Frame")
                local line3 = Instance.new("Frame")
                local blackLine = Instance.new("Frame")
                local line = Instance.new("Frame")
                local exp = Instance.new("TextLabel")
                local bar = Instance.new("Frame")
                local trans = Instance.new("Frame")
                local rumbleRumble = Instance.new("Frame")
                local rumbleRumbleListLayout = Instance.new("UIListLayout")
                local z = Instance.new("Frame")
                local title3 = Instance.new("TextLabel")
                local level3 = Instance.new("TextLabel")
                local key3 = Instance.new("TextLabel")
                local frame3 = Instance.new("Frame")
                local cooldown3 = Instance.new("Frame")
                local rumbleRumbleX = Instance.new("Frame")
                local rumbleRumbleXTitle = Instance.new("TextLabel")
                local rumbleRumbleXLevel = Instance.new("TextLabel")
                local rumbleRumbleXKey = Instance.new("TextLabel")
                local rumbleRumbleXFrame = Instance.new("Frame")
                local rumbleRumbleXCooldown = Instance.new("Frame")
                local mobile4 = Instance.new("TextButton")
                local rumbleRumbleXMobile = Instance.new("TextButton")
                local c = Instance.new("Frame")
                local title = Instance.new("TextLabel")
                local level = Instance.new("TextLabel")
                local key = Instance.new("TextLabel")
                local frame = Instance.new("Frame")
                local cooldown = Instance.new("Frame")
                local mobile2 = Instance.new("TextButton")
                local mobile = Instance.new("TextButton")
                skillList.Name = "SkillList"
                skillList.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
                skillList.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                skills.Name = "Skills"
                skills.Parent = skillList
                skills.Visible = false
                skills.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
                skills.BackgroundTransparency = 0.25
                skills.BorderColor3 = Color3.fromRGB(117, 179, 255)
                skills.BorderSizePixel = 0
                skills.Position = UDim2.new(0.837025821, -10, 0.67133075, -10)
                skills.Size = UDim2.new(0.170000002, 0, 0.519999981, 0)
                skillsTitle.Name = "Title"
                skillsTitle.Parent = skills
                skillsTitle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                skillsTitle.BackgroundTransparency = 0.75
                skillsTitle.BorderColor3 = Color3.fromRGB(117, 179, 255)
                skillsTitle.BorderSizePixel = 0
                skillsTitle.Size = UDim2.new(1, 0, 0.119999997, 0)
                skillsTitle.Font = Enum.Font.SourceSansBold
                skillsTitle.LineHeight = 1.1
                skillsTitle.Text = "acsu's blade"
                skillsTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
                skillsTitle.TextScaled = true
                skillsTitle.TextSize = 14
                skillsTitle.TextWrapped = true
                skillsLevel.Name = "Level"
                skillsLevel.Parent = skills
                skillsLevel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                skillsLevel.BackgroundTransparency = 1
                skillsLevel.Position = UDim2.new(0, 3, -0.150000006, 0)
                skillsLevel.Size = UDim2.new(0.970000029, 0, 0.100000001, 5)
                skillsLevel.Font = Enum.Font.SourceSansBold
                skillsLevel.Text = "Mastery inf (Max. 600)"
                skillsLevel.TextColor3 = Color3.fromRGB(255, 255, 255)
                skillsLevel.TextScaled = true
                skillsLevel.TextSize = 26
                skillsLevel.TextStrokeTransparency = 0
                skillsLevel.TextWrapped = true
                black.Name = "Black"
                black.Parent = skillsLevel
                black.BackgroundColor3 = Color3.fromRGB(47, 47, 47)
                black.BorderColor3 = Color3.fromRGB(0, 0, 0)
                black.BorderSizePixel = 3
                black.ClipsDescendants = true
                black.Position = UDim2.new(0, 0, 0.930000007, 0)
                black.Size = UDim2.new(1, 0, 0.200000003, 0)
                line9.Name = "Line"
                line9.Parent = black
                line9.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                line9.BorderColor3 = Color3.fromRGB(0, 0, 0)
                line9.BorderSizePixel = 0
                line9.ClipsDescendants = true
                line9.Position = UDim2.new(0.100000001, 0, 0.5, 0)
                line9.Size = UDim2.new(0, 2, 0.5, 0)
                line9.ZIndex = 3
                line8.Name = "Line"
                line8.Parent = black
                line8.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                line8.BorderColor3 = Color3.fromRGB(0, 0, 0)
                line8.BorderSizePixel = 0
                line8.ClipsDescendants = true
                line8.Position = UDim2.new(0.200000003, 0, 0.5, 0)
                line8.Size = UDim2.new(0, 2, 0.5, 0)
                line8.ZIndex = 3
                line7.Name = "Line"
                line7.Parent = black
                line7.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                line7.BorderColor3 = Color3.fromRGB(0, 0, 0)
                line7.BorderSizePixel = 0
                line7.ClipsDescendants = true
                line7.Position = UDim2.new(0.300000012, 0, 0.5, 0)
                line7.Size = UDim2.new(0, 2, 0.5, 0)
                line7.ZIndex = 3
                line6.Name = "Line"
                line6.Parent = black
                line6.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                line6.BorderColor3 = Color3.fromRGB(0, 0, 0)
                line6.BorderSizePixel = 0
                line6.ClipsDescendants = true
                line6.Position = UDim2.new(0.400000006, 0, 0.5, 0)
                line6.Size = UDim2.new(0, 2, 0.5, 0)
                line6.ZIndex = 3
                line5.Name = "Line"
                line5.Parent = black
                line5.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                line5.BorderColor3 = Color3.fromRGB(0, 0, 0)
                line5.BorderSizePixel = 0
                line5.ClipsDescendants = true
                line5.Position = UDim2.new(0.5, 0, 0.5, 0)
                line5.Size = UDim2.new(0, 2, 0.5, 0)
                line5.ZIndex = 3
                line4.Name = "Line"
                line4.Parent = black
                line4.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                line4.BorderColor3 = Color3.fromRGB(0, 0, 0)
                line4.BorderSizePixel = 0
                line4.ClipsDescendants = true
                line4.Position = UDim2.new(0.600000024, 0, 0.5, 0)
                line4.Size = UDim2.new(0, 2, 0.5, 0)
                line4.ZIndex = 3
                line3.Name = "Line"
                line3.Parent = black
                line3.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                line3.BorderColor3 = Color3.fromRGB(0, 0, 0)
                line3.BorderSizePixel = 0
                line3.ClipsDescendants = true
                line3.Position = UDim2.new(0.699999988, 0, 0.5, 0)
                line3.Size = UDim2.new(0, 2, 0.5, 0)
                line3.ZIndex = 3
                blackLine.Name = "Line"
                blackLine.Parent = black
                blackLine.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                blackLine.BorderColor3 = Color3.fromRGB(0, 0, 0)
                blackLine.BorderSizePixel = 0
                blackLine.ClipsDescendants = true
                blackLine.Position = UDim2.new(0.800000012, 0, 0.5, 0)
                blackLine.Size = UDim2.new(0, 2, 0.5, 0)
                blackLine.ZIndex = 3
                line.Name = "Line"
                line.Parent = black
                line.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                line.BorderColor3 = Color3.fromRGB(0, 0, 0)
                line.BorderSizePixel = 0
                line.ClipsDescendants = true
                line.Position = UDim2.new(0.899999976, 0, 0.5, 0)
                line.Size = UDim2.new(0, 2, 0.5, 0)
                line.ZIndex = 3
                exp.Name = "Exp"
                exp.Parent = skillsLevel
                exp.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                exp.BackgroundTransparency = 1
                exp.Position = UDim2.new(0, 0, 0.75, 0)
                exp.Size = UDim2.new(1, 0, 0.5, 0)
                exp.ZIndex = 3
                exp.Font = Enum.Font.SourceSansSemibold
                exp.Text = "690,676/1,691,590"
                exp.TextColor3 = Color3.fromRGB(255, 255, 255)
                exp.TextScaled = true
                exp.TextSize = 14
                exp.TextWrapped = true
                bar.Name = "Bar"
                bar.Parent = skillsLevel
                bar.BackgroundColor3 = Color3.fromRGB(54, 135, 56)
                bar.BorderSizePixel = 0
                bar.ClipsDescendants = true
                bar.Position = UDim2.new(0, 0, 0.930000007, 0)
                bar.Size = UDim2.new(0.408299893, 0, 0.200000003, 0)
                bar.ZIndex = 2
                trans.Name = "Trans"
                trans.Parent = bar
                trans.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                trans.BackgroundTransparency = 0.6
                trans.BorderSizePixel = 0
                trans.Position = UDim2.new(0, 2, 0, 2)
                trans.Size = UDim2.new(1, -4, 0.333000004, 0)
                trans.ZIndex = 2
                rumbleRumble.Name = "Rumble-Rumble"
                rumbleRumble.Parent = skills
                rumbleRumble.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumble.BackgroundTransparency = 1
                rumbleRumble.Position = UDim2.new(0.0199999996, 0, 0.150000006, 0)
                rumbleRumble.Size = UDim2.new(1, 0, 1, 0)
                rumbleRumbleListLayout.Parent = rumbleRumble
                rumbleRumbleListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                z.Name = "Z"
                z.Parent = rumbleRumble
                z.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                z.BackgroundTransparency = 1
                z.LayoutOrder = 1
                z.Position = UDim2.new(0.0199999996, 0, 0.0199999996, 0)
                z.Size = UDim2.new(0.959999979, 0, 0.159999996, 0)
                title3.Name = "Title"
                title3.Parent = z
                title3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                title3.BackgroundTransparency = 1
                title3.Position = UDim2.new(0, 0, 0.150000006, 0)
                title3.Size = UDim2.new(0.600000024, 0, 0.800000012, 0)
                title3.Font = Enum.Font.SourceSansBold
                title3.Text = "sus"
                title3.TextColor3 = Color3.fromRGB(255, 255, 255)
                title3.TextScaled = true
                title3.TextSize = 14
                title3.TextWrapped = true
                title3.TextXAlignment = Enum.TextXAlignment.Left
                level3.Name = "Level"
                level3.Parent = z
                level3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                level3.BackgroundTransparency = 1
                level3.Position = UDim2.new(0.5, 0, 0, 0)
                level3.Size = UDim2.new(0.5, 0, 0.5, 0)
                level3.Font = Enum.Font.SourceSansBold
                level3.Text = "Mas. 1"
                level3.TextColor3 = Color3.fromRGB(255, 255, 255)
                level3.TextScaled = true
                level3.TextSize = 14
                level3.TextWrapped = true
                level3.TextXAlignment = Enum.TextXAlignment.Right
                key3.Name = "Key"
                key3.Parent = z
                key3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                key3.BackgroundTransparency = 1
                key3.Position = UDim2.new(0.5, 0, 0.5, 0)
                key3.Size = UDim2.new(0.5, 0, 0.5, 0)
                key3.Font = Enum.Font.SourceSansBold
                key3.Text = "[Z]"
                key3.TextColor3 = Color3.fromRGB(255, 255, 255)
                key3.TextScaled = true
                key3.TextSize = 14
                key3.TextWrapped = true
                key3.TextXAlignment = Enum.TextXAlignment.Right
                frame3.Parent = z
                frame3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                frame3.BorderSizePixel = 0
                frame3.Position = UDim2.new(0, 0, 1, 2)
                frame3.Size = UDim2.new(1, 0, 0, 1)
                cooldown3.Name = "Cooldown"
                cooldown3.Parent = z
                cooldown3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                cooldown3.BackgroundTransparency = 0.4
                cooldown3.BorderSizePixel = 0
                cooldown3.Position = UDim2.new(0, 0, 0, 2)
                cooldown3.Size = UDim2.new(0.00308359205, 0, 0.99999994, -1)
                rumbleRumbleX.Name = "X"
                rumbleRumbleX.Parent = rumbleRumble
                rumbleRumbleX.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleX.BackgroundTransparency = 1
                rumbleRumbleX.LayoutOrder = 2
                rumbleRumbleX.Position = UDim2.new(0.0199999996, 0, 0.0199999996, 0)
                rumbleRumbleX.Size = UDim2.new(0.959999979, 0, 0.159999996, 0)
                rumbleRumbleXTitle.Name = "Title"
                rumbleRumbleXTitle.Parent = rumbleRumbleX
                rumbleRumbleXTitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXTitle.BackgroundTransparency = 1
                rumbleRumbleXTitle.Position = UDim2.new(0, 0, 0.150000006, 0)
                rumbleRumbleXTitle.Size = UDim2.new(0.600000024, 0, 0.800000012, 0)
                rumbleRumbleXTitle.Font = Enum.Font.SourceSansBold
                rumbleRumbleXTitle.Text = "baka"
                rumbleRumbleXTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXTitle.TextScaled = true
                rumbleRumbleXTitle.TextSize = 14
                rumbleRumbleXTitle.TextWrapped = true
                rumbleRumbleXTitle.TextXAlignment = Enum.TextXAlignment.Left
                rumbleRumbleXLevel.Name = "Level"
                rumbleRumbleXLevel.Parent = rumbleRumbleX
                rumbleRumbleXLevel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXLevel.BackgroundTransparency = 1
                rumbleRumbleXLevel.Position = UDim2.new(0.5, 0, 0, 0)
                rumbleRumbleXLevel.Size = UDim2.new(0.5, 0, 0.5, 0)
                rumbleRumbleXLevel.Font = Enum.Font.SourceSansBold
                rumbleRumbleXLevel.Text = "Mas. 90"
                rumbleRumbleXLevel.TextColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXLevel.TextScaled = true
                rumbleRumbleXLevel.TextSize = 14
                rumbleRumbleXLevel.TextWrapped = true
                rumbleRumbleXLevel.TextXAlignment = Enum.TextXAlignment.Right
                rumbleRumbleXKey.Name = "Key"
                rumbleRumbleXKey.Parent = rumbleRumbleX
                rumbleRumbleXKey.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXKey.BackgroundTransparency = 1
                rumbleRumbleXKey.Position = UDim2.new(0.5, 0, 0.5, 0)
                rumbleRumbleXKey.Size = UDim2.new(0.5, 0, 0.5, 0)
                rumbleRumbleXKey.Font = Enum.Font.SourceSansBold
                rumbleRumbleXKey.Text = "[X]"
                rumbleRumbleXKey.TextColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXKey.TextScaled = true
                rumbleRumbleXKey.TextSize = 14
                rumbleRumbleXKey.TextWrapped = true
                rumbleRumbleXKey.TextXAlignment = Enum.TextXAlignment.Right
                rumbleRumbleXFrame.Parent = rumbleRumbleX
                rumbleRumbleXFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXFrame.BorderSizePixel = 0
                rumbleRumbleXFrame.Position = UDim2.new(0, 0, 1, 2)
                rumbleRumbleXFrame.Size = UDim2.new(1, 0, 0, 1)
                rumbleRumbleXCooldown.Name = "Cooldown"
                rumbleRumbleXCooldown.Parent = rumbleRumbleX
                rumbleRumbleXCooldown.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXCooldown.BackgroundTransparency = 0.4
                rumbleRumbleXCooldown.BorderSizePixel = 0
                rumbleRumbleXCooldown.Position = UDim2.new(0, 0, 0, 2)
                rumbleRumbleXCooldown.Size = UDim2.new(0, 0, 1, -1)
                mobile4.Name = "Mobile"
                mobile4.Parent = rumbleRumbleX
                mobile4.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                mobile4.BackgroundTransparency = 0.6
                mobile4.BorderColor3 = Color3.fromRGB(0, 0, 0)
                mobile4.BorderSizePixel = 0
                mobile4.Position = UDim2.new(-0.300000012, -10, 0, 0)
                mobile4.Size = UDim2.new(0.300000012, 0, 1, 0)
                mobile4.Visible = false
                mobile4.Font = Enum.Font.SourceSans
                mobile4.Text = "Use"
                mobile4.TextColor3 = Color3.fromRGB(255, 255, 255)
                mobile4.TextScaled = true
                mobile4.TextSize = 14
                mobile4.TextWrapped = true
                rumbleRumbleXMobile.Name = "_Mobile"
                rumbleRumbleXMobile.Parent = rumbleRumbleX
                rumbleRumbleXMobile.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                rumbleRumbleXMobile.BackgroundTransparency = 1
                rumbleRumbleXMobile.BorderColor3 = Color3.fromRGB(0, 0, 0)
                rumbleRumbleXMobile.BorderSizePixel = 0
                rumbleRumbleXMobile.Size = UDim2.new(1, 0, 1, 0)
                rumbleRumbleXMobile.Visible = false
                rumbleRumbleXMobile.ZIndex = 2
                rumbleRumbleXMobile.Font = Enum.Font.SourceSans
                rumbleRumbleXMobile.Text = ""
                rumbleRumbleXMobile.TextColor3 = Color3.fromRGB(255, 255, 255)
                rumbleRumbleXMobile.TextScaled = true
                rumbleRumbleXMobile.TextSize = 14
                rumbleRumbleXMobile.TextWrapped = true
                c.Name = "C"
                c.Parent = rumbleRumble
                c.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                c.BackgroundTransparency = 1
                c.LayoutOrder = 3
                c.Position = UDim2.new(0.0199999996, 0, 0.0199999996, 0)
                c.Size = UDim2.new(0.959999979, 0, 0.159999996, 0)
                title.Name = "Title"
                title.Parent = c
                title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                title.BackgroundTransparency = 1
                title.Position = UDim2.new(0, 0, 0.150000006, 0)
                title.Size = UDim2.new(0.600000024, 0, 0.800000012, 0)
                title.Font = Enum.Font.SourceSansBold
                title.Text = "go die"
                title.TextColor3 = Color3.fromRGB(255, 255, 255)
                title.TextScaled = true
                title.TextSize = 14
                title.TextWrapped = true
                title.TextXAlignment = Enum.TextXAlignment.Left
                level.Name = "Level"
                level.Parent = c
                level.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                level.BackgroundTransparency = 1
                level.Position = UDim2.new(0.5, 0, 0, 0)
                level.Size = UDim2.new(0.5, 0, 0.5, 0)
                level.Font = Enum.Font.SourceSansBold
                level.Text = "Mas. 160"
                level.TextColor3 = Color3.fromRGB(255, 255, 255)
                level.TextScaled = true
                level.TextSize = 14
                level.TextWrapped = true
                level.TextXAlignment = Enum.TextXAlignment.Right
                key.Name = "Key"
                key.Parent = c
                key.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                key.BackgroundTransparency = 1
                key.Position = UDim2.new(0.5, 0, 0.5, 0)
                key.Size = UDim2.new(0.5, 0, 0.5, 0)
                key.Font = Enum.Font.SourceSansBold
                key.Text = "[2xSpace]"
                key.TextColor3 = Color3.fromRGB(255, 255, 255)
                key.TextScaled = true
                key.TextSize = 14
                key.TextWrapped = true
                key.TextXAlignment = Enum.TextXAlignment.Right
                frame.Parent = c
                frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                frame.BorderSizePixel = 0
                frame.Position = UDim2.new(0, 0, 1, 2)
                frame.Size = UDim2.new(1, 0, 0, 1)
                cooldown.Name = "Cooldown"
                cooldown.Parent = c
                cooldown.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                cooldown.BackgroundTransparency = 0.4
                cooldown.BorderSizePixel = 0
                cooldown.Position = UDim2.new(0, 0, 0, 2)
                cooldown.Size = UDim2.new(0, 0, 1, -1)
                mobile2.Name = "Mobile"
                mobile2.Parent = c
                mobile2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                mobile2.BackgroundTransparency = 0.6
                mobile2.BorderColor3 = Color3.fromRGB(0, 0, 0)
                mobile2.BorderSizePixel = 0
                mobile2.Position = UDim2.new(-0.300000012, -10, 0, 0)
                mobile2.Size = UDim2.new(0.300000012, 0, 1, 0)
                mobile2.Visible = false
                mobile2.Font = Enum.Font.SourceSans
                mobile2.Text = "Use"
                mobile2.TextColor3 = Color3.fromRGB(255, 255, 255)
                mobile2.TextScaled = true
                mobile2.TextSize = 14
                mobile2.TextWrapped = true
                mobile.Name = "_Mobile"
                mobile.Parent = c
                mobile.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                mobile.BackgroundTransparency = 1
                mobile.BorderColor3 = Color3.fromRGB(0, 0, 0)
                mobile.BorderSizePixel = 0
                mobile.Size = UDim2.new(1, 0, 1, 0)
                mobile.Visible = false
                mobile.ZIndex = 2
                mobile.Font = Enum.Font.SourceSans
                mobile.Text = ""
                mobile.TextColor3 = Color3.fromRGB(255, 255, 255)
                mobile.TextScaled = true
                mobile.TextSize = 14
                mobile.TextWrapped = true
                local handle = Instance.new("Part")
                handle.Size = Vector3.new(10.012, 0.097, 9.711)
                handle.Transparency = 1
                handle.CanCollide = false
                handle.Anchored = false
                handle.Name = "Handle"
                handle.Massless = true
                local decal = Instance.new("Decal", handle)
                decal.Face = "Top"
                decal.Texture = "rbxassetid://4980776503"
                local decal = Instance.new("Decal", handle)
                decal.Face = "Bottom"
                decal.Texture = "rbxassetid://4980776503"
                Instance.new("Weld", handle).Part1 = handle
                local trail = Instance.new("Trail", handle)
                trail.LightEmission = 1
                trail.LightInfluence = 1
                trail.Texture = "http://www.roblox.com/asset/?id=4846324865"
                local trailStart = Instance.new("Attachment", handle)
                local attachment = Instance.new("Attachment", handle)
                trailStart.Position = Vector3.new(-0.047, 0, 4.238)
                attachment.Position = Vector3.new(-0.21, 0, -2.405)
                trail.Attachment0 = trailStart
                trail.Attachment1 = attachment
                trail.Enabled = false
                local beam = Instance.new("Beam", handle)
                beam.LightEmission = 1
                beam.LightInfluence = 1
                beam.Texture = "http://www.roblox.com/asset/?id=160041569"
                beam.TextureLength = 0.1
                beam.TextureSpeed = 1
                beam.ZOffset = 0.3
                beam.CurveSize0 = 1
                beam.CurveSize1 = 1
                beam.FaceCamera = true
                beam.Segments = 10
                beam.Width0 = 1
                beam.Width1 = 1
                beam.Attachment0 = trailStart
                beam.Attachment1 = attachment
                local bladePart = handle:Clone()
                local acsusBlade = Instance.new("Tool")
                bladePart.Parent = acsusBlade
                acsusBlade.Name = "acsu's blade"
                acsusBlade.ToolTip = "Cre: acsu123#9826"
                acsusBlade.CanBeDropped = false
                acsusBlade.GripForward = Vector3.new(0.05, 0.003, 0.999)
                acsusBlade.GripPos = Vector3.new(-0.053, 0, -3.645)
                acsusBlade.GripRight = Vector3.new(0.032, -0.999, 0.001)
                acsusBlade.GripUp = Vector3.new(-0.02, 0, 1)
                local player = game.Players.LocalPlayer
                local localPlayer = game.Players.LocalPlayer
                local character = player.Character
                local backpack = player.Backpack
                local humanoid = (localPlayer.Character or localPlayer.CharacterAdded:Wait()):WaitForChild("Humanoid")
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://2522658890"
                local userInputService = "UserInputService"
                humanoid:LoadAnimation(animation)
                local inputService = game:GetService(userInputService)
                localPlayer:GetMouse()
                local equipped = false
                local humanoid = character.Humanoid
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://5169816202"
                local idleTrack = humanoid:LoadAnimation(animation)
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://4394260372"
                local atk1Track = humanoid:LoadAnimation(animation)
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://4394493621"
                local atk2Track = humanoid:LoadAnimation(animation)
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://4394806729"
                local atk3Track = humanoid:LoadAnimation(animation)
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://2938123500"
                local zTrack = humanoid:LoadAnimation(animation)
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://2759503338"
                local xTrack = humanoid:LoadAnimation(animation)
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://7348569002"
                local animationTrack = humanoid:LoadAnimation(animation)
                local blade = acsusBlade:Clone()
                blade.Parent = backpack
                local hitCooldown = false
                local swingEnded = false
                local combo = 1
                blade.Activated:Connect(function()
                    if equipped ~= true then
                        return
                    end
                    blade.Handle.Trail.Enabled = true
                    swingEnded = false
                    local sound = Instance.new("Sound", character.Head)
                    sound.SoundId = "rbxassetid://127484918"
                    sound.Volume = 0.5
                    sound:Play()
                    game.Debris:AddItem(sound, 0.5)
                    spawn(function()
                        local bodyVelocity = Instance.new("BodyVelocity", character.HumanoidRootPart)
                        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bodyVelocity.Velocity = character.HumanoidRootPart.CFrame.LookVector * 20
                        game.Debris:AddItem(bodyVelocity, 0.1)
                        character.Humanoid.WalkSpeed = 5
                        wait(0.3)
                        character.Humanoid.WalkSpeed = 16
                    end)
                    blade.Handle.Touched:Connect(function(hit)
                        if hit and hit.Parent:FindFirstChild("Humanoid") and (hit.Parent.Name ~= player.Name and hitCooldown == false) and swingEnded == false then
                            hit.Parent:FindFirstChild("Humanoid")
                            hitCooldown = true
                            local iceRock = ReplicatedStorage.Assets.Models.IceRock:Clone()
                            iceRock.Parent = workspace
                            iceRock.Position = hit.Parent.Head.Position
                            hit.Parent.Humanoid.Health = hit.Parent.Humanoid.Health - _G.dmg1
                            local tweenService = game:GetService("TweenService")
                            local goal = { Size = Vector3.new(8.98, 17.959, 8.98), Transparency = 1 }
                            tweenService.Create(tweenService, iceRock, TweenInfo.new(0.7), goal):Play()
                            game.Debris:AddItem(iceRock, 0.7)
                            local sound = Instance.new("Sound", hit.Parent.Head)
                            sound.SoundId = "rbxassetid://566593606"
                            sound.Volume = 0.5
                            sound:Play()
                            game.Debris:AddItem(sound, 1)
                            wait(0.3)
                            hitCooldown = false
                        end
                    end)
                    if combo ~= 1 then
                        if combo ~= 2 then
                            if combo == 3 then
                                combo = 1
                                atk3Track:Play()
                            end
                        else
                            combo = 3
                            atk2Track:Play()
                        end
                    else
                        combo = 2
                        atk1Track:Play()
                    end
                    wait(0.3)
                    blade.Handle.Trail.Enabled = false
                    swingEnded = true
                end)
                blade.Unequipped:Connect(function()
                    equipped = false
                    idleTrack:Stop()
                    skills.Visible = false
                    if not workspace:FindFirstChild("Fs") then
                        local fs = Instance.new("Part")
                        fs.Size = Vector3.new(10.012, 0.097, 9.711)
                        fs.Transparency = 1
                        fs.CanCollide = false
                        fs.Anchored = false
                        fs.Name = "Fs"
                        fs.Massless = true
                        fs.Parent = workspace
                        local decal = Instance.new("Decal", fs)
                        decal.Face = "Top"
                        decal.Texture = "rbxassetid://4980776503"
                        local decal = Instance.new("Decal", fs)
                        decal.Face = "Bottom"
                        decal.Texture = "rbxassetid://4980776503"
                        local weldConstraint = Instance.new("WeldConstraint", fs)
                        weldConstraint.Part1 = fs
                        fs.CFrame = character.HumanoidRootPart.CFrame * CFrame.fromOrientation(2.5, 1.5, 1.5) * CFrame.new(0, 0.7, 0)
                        weldConstraint.Part0 = character.UpperTorso
                    end
                end)
                blade.Equipped:Connect(function()
                    equipped = true
                    idleTrack:Play()
                    skills.Visible = true
                    if workspace:FindFirstChild("Fs") then
                        workspace.Fs:Destroy()
                    end
                end)
                inputService.InputBegan:Connect(function(input, gameProcessed)
                    if not gameProcessed and not (equipped ~= true) and not (input.KeyCode ~= Enum.KeyCode.Z) then
                        zTrack:Play()
                        for i = 1, 10 do
                            spawn(function()
                                local shockwaveNeon = ReplicatedStorage.Assets.Models.ShockwaveNeon:Clone()
                                shockwaveNeon.Parent = workspace
                                shockwaveNeon.Position = character.HumanoidRootPart.Position
                                local tweenService = game:GetService("TweenService")
                                local goal = { Size = Vector3.new(3.489, 0.387, 3.489), Transparency = 1 }
                                tweenService.Create(tweenService, shockwaveNeon, TweenInfo.new(0.3), goal):Play()
                                game.Debris:AddItem(shockwaveNeon, 0.3)
                                local sound = Instance.new("Sound", character.Head)
                                sound.SoundId = "rbxassetid://586187912"
                                sound.Volume = 0.5
                                sound:Play()
                                game.Debris:AddItem(sound, 2)
                            end)
                            wait(0.1)
                        end
                        xTrack:Play()
                        local sound = Instance.new("Sound", character.Head)
                        sound.SoundId = "rbxassetid://432515400"
                        sound.Volume = 0.7
                        sound:Play()
                        game.Debris:AddItem(sound, 2)
                        spawn(function()
                            local humanoid = player.Character.Humanoid
                            for i = 1, 30 do
                                wait()
                                humanoid.CameraOffset = Vector3.new(math.random(-1, 1), math.random(-1, 1), math.random(-1, 1))
                            end
                            humanoid.CameraOffset = Vector3.new(0, 0, 0)
                        end)
                        spawn(function()
                            for _, descendant in pairs(workspace:GetDescendants()) do
                                if not descendant:IsA("Model") then
                                    continue
                                end
                                if not descendant:FindFirstChild("Humanoid") then
                                    continue
                                end
                                if descendant.Name == player.Name then
                                    continue
                                end
                                if not ((descendant.HumanoidRootPart.Position - character.HumanoidRootPart.Position).magnitude <= 100) then
                                    continue
                                end
                                descendant:FindFirstChild("Humanoid")
                                local iceRock = ReplicatedStorage.Assets.Models.IceRock:Clone()
                                descendant:FindFirstChild("Humanoid").Health = descendant:FindFirstChild("Humanoid").Health - _G.dmg2
                                iceRock.Parent = workspace
                                iceRock.Position = descendant.Head.Position
                                local tweenService = game:GetService("TweenService")
                                local create = tweenService.Create
                                local goal = { Size = Vector3.new(8.98, 17.959, 8.98), Transparency = 1 }
                                create(tweenService, iceRock, TweenInfo.new(0.7), goal):Play()
                                game.Debris:AddItem(iceRock, 0.7)
                            end
                        end)
                        spawn(function()
                            local iceSpikes = ReplicatedStorage.Assets.Models.IceSpikes4:Clone()
                            iceSpikes.Parent = workspace
                            iceSpikes.Position = character.HumanoidRootPart.Position
                            local tweenService = game:GetService("TweenService")
                            local goal = { Size = Vector3.new(148.234, 2, 136.39) }
                            tweenService.Create(tweenService, iceSpikes, TweenInfo.new(1), goal):Play()
                            game.Debris:AddItem(iceSpikes, 5)
                            iceSpikes.CanCollide = false
                            local fire = ReplicatedStorage.Assets.Models.FireBrush.Fire:Clone()
                            fire.Rate = 500
                            fire.Parent = iceSpikes
                            wait(4.5)
                            iceSpikes.Anchored = false
                        end)
                        spawn(function()
                            local iceBomb = ReplicatedStorage.Assets.Models.IceBomb:Clone()
                            iceBomb.Parent = workspace
                            iceBomb.Position = character.HumanoidRootPart.Position
                            local tweenService = game:GetService("TweenService")
                            local goal = { Size = Vector3.new(331.558, 84.042, 331.558) }
                            tweenService.Create(tweenService, iceBomb, TweenInfo.new(1), goal):Play()
                            game.Debris:AddItem(iceBomb, 5)
                            iceBomb.CanCollide = false
                            wait(1.5)
                            iceBomb.Anchored = false
                        end)
                        spawn(function()
                            local ballWind = ReplicatedStorage.Assets.Models.BallWind:Clone()
                            ballWind.Parent = workspace
                            ballWind:SetPrimaryPartCFrame(character.HumanoidRootPart.CFrame)
                            spawn(function()
                                while true do
                                    if not wait() then
                                        break
                                    end
                                    ballWind:SetPrimaryPartCFrame(ballWind.PrimaryPart.CFrame * CFrame.fromOrientation(0, 1, 0))
                                end
                            end)
                            for _, child in pairs(ballWind:GetChildren()) do
                                if not child:IsA("MeshPart") then
                                    continue
                                end
                                local tweenService = game:GetService("TweenService")
                                local create = tweenService.Create
                                local goal = { Size = Vector3.new(578.039, 112.115, 578.039), Transparency = 1 }
                                create(tweenService, child, TweenInfo.new(2), goal):Play()
                            end
                            game.Debris:AddItem(ballWind, 2)
                        end)
                        spawn(function()
                            local fireExplosion = ReplicatedStorage.Assets.Models.FireExplosion:Clone()
                            fireExplosion.Parent = workspace
                            fireExplosion.Position = character.HumanoidRootPart.Position
                            fireExplosion.Fire.Rate = 0
                            fireExplosion.Fire.Enabled = true
                            fireExplosion.Fire:Emit(1000)
                            game.Debris:AddItem(fireExplosion, 2)
                        end)
                        wait(1)
                        cooldown3.Size = UDim2.new(1, 0, 1, -1)
                        local tweenService = game:GetService("TweenService")
                        local goal = { Size = UDim2.new(0.00308359205, 0, 0.99999994, -1) }
                        tweenService.Create(tweenService, cooldown3, TweenInfo.new(1), goal):Play()
                    end
                    if input.KeyCode == Enum.KeyCode.X then
                        animationTrack:Play()
                        for i = 1, 30 do
                            local crosshair = ReplicatedStorage.Assets.Models.Crosshair:Clone()
                            crosshair.Parent = workspace
                            crosshair.Size = Vector3.new()
                            crosshair.CFrame = character.HumanoidRootPart.CFrame * CFrame.new(math.random(-20, 20), math.random(4, 10), 0)
                            spawn(function()
                                while true do
                                    if not wait() then
                                        break
                                    end
                                    crosshair.CFrame = crosshair.CFrame * CFrame.fromOrientation(0, 0, 0.051)
                                end
                            end)
                            local tweenService = game:GetService("TweenService")
                            local goal = { Size = Vector3.new(10, 10, 0.05) }
                            tweenService.Create(tweenService, crosshair, TweenInfo.new(0.5), goal):Play()
                            delay(0.5, function()
                                local sound = Instance.new("Sound", character.Head)
                                sound.SoundId = "rbxassetid://127484918"
                                sound.Volume = 0.7
                                sound:Play()
                                game.Debris:AddItem(sound, 0.5)
                                local meteorite = ReplicatedStorage.Assets.Models.Meteorite:Clone()
                                meteorite.Parent = workspace
                                meteorite.CFrame = crosshair.CFrame
                                meteorite.Anchored = false
                                local bodyVelocity = Instance.new("BodyVelocity", meteorite)
                                bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                bodyVelocity.Velocity = crosshair.CFrame.LookVector * math.random(80, 90)
                                meteorite.Touched:Connect(function(hit)
                                    if not hit then
                                        return
                                    end
                                    if hit.Parent.Name == player.Name then
                                        return
                                    elseif hit.Name == "Crosshair" then
                                        return
                                    elseif hit.Name == "Handle" then
                                        return
                                    elseif hit.Name == "Meteorite" then
                                        return
                                    elseif hit.Name == "InvertedSpikeMesh" then
                                        return
                                    else
                                        if hit.Parent:FindFirstChild("Humanoid") then
                                            hit.Parent:FindFirstChild("Humanoid")
                                            hit.Parent:FindFirstChild("Humanoid").Health = hit.Parent:FindFirstChild("Humanoid").Health - _G.dmg3
                                        end
                                        local invertedSpikeMesh = ReplicatedStorage.Assets.Models.InvertedSpikeMesh:Clone()
                                        invertedSpikeMesh.Parent = workspace
                                        invertedSpikeMesh.Position = meteorite.Position
                                        invertedSpikeMesh.Size = Vector3.new(1, 1, 1)
                                        invertedSpikeMesh.BrickColor = BrickColor.Random()
                                        local sound = Instance.new("Sound", invertedSpikeMesh)
                                        sound.SoundId = "rbxassetid://1211225730"
                                        sound.Volume = 0.7
                                        sound:Play()
                                        local tweenService = game:GetService("TweenService")
                                        local goal = { Size = Vector3.new(30.479, 33.02, 40.242), Transparency = 1 }
                                        tweenService.Create(tweenService, invertedSpikeMesh, TweenInfo.new(0.7), goal):Play()
                                        game.Debris:AddItem(invertedSpikeMesh, 1.4)
                                        meteorite:Destroy()
                                        return
                                    end
                                end)
                                local tweenService = game:GetService("TweenService")
                                local goal = { Size = Vector3.new(nil, 13, 13) }
                                tweenService.Create(tweenService, meteorite, TweenInfo.new(0.5), goal):Play()
                                game.Debris:AddItem(meteorite, 3)
                                wait(0.2)
                                local tweenService = game:GetService("TweenService")
                                local goal = { Size = Vector3.new(0, 0, 0) }
                                tweenService.Create(tweenService, crosshair, TweenInfo.new(0.5), goal):Play()
                                game.Debris:AddItem(crosshair, 0.5)
                            end)
                            wait(0.1)
                        end
                        rumbleRumbleXCooldown.Size = UDim2.new(1, 0, 1, -1)
                        local tweenService = game:GetService("TweenService")
                        local goal = { Size = UDim2.new(0.00308359205, 0, 0.99999994, -1) }
                        tweenService.Create(tweenService, rumbleRumbleXCooldown, TweenInfo.new(2), goal):Play()
                        animationTrack:Stop()
                    end
                end)
                spawn(function()
                    local sizeX = 32.302
                    local part = Instance.new("Part")
                    part.Size = Vector3.new(sizeX, 0.097, 31.409)
                    part.Transparency = 1
                    part.CanCollide = false
                    part.Anchored = false
                    local decal = Instance.new("Decal", part)
                    decal.Face = "Top"
                    decal.Texture = "rbxassetid://4980776503"
                    local decal = Instance.new("Decal", part)
                    decal.Face = "Bottom"
                    decal.Texture = "rbxassetid://4980776503"
                    Instance.new("WeldConstraint", part).Part1 = part
                    local trail = Instance.new("Trail", part)
                    trail.LightEmission = 1
                    trail.LightInfluence = 1
                    trail.Texture = "http://www.roblox.com/asset/?id=4846324865"
                    local trailStart = Instance.new("Attachment", part)
                    local attachment = Instance.new("Attachment", part)
                    trailStart.Position = Vector3.new(0.789, 0, -14.03)
                    attachment.Position = Vector3.new(-0.676, 0, -14.03)
                    trail.Attachment0 = trailStart
                    trail.Attachment1 = attachment
                    local localPlayer = game.Players.LocalPlayer
                    local character = game.Players.LocalPlayer.Character
                    local char = localPlayer.Character or localPlayer.CharacterAdded:Wait()
                    local humanoid = char:WaitForChild("Humanoid")
                    local animation = Instance.new("Animation")
                    animation.AnimationId = "rbxassetid://2522658890"
                    local userInputService = "UserInputService"
                    local animationTrack = humanoid:LoadAnimation(animation)
                    local humanoidRootPart = char:WaitForChild("HumanoidRootPart")
                    local inputService = game:GetService(userInputService)
                    local mouse = localPlayer:GetMouse()
                    local doubleTapArmed = false
                    local riding = false
                    inputService.InputBegan:Connect(function(input)
                        if input.KeyCode == Enum.KeyCode.Space and equipped == true then
                            if doubleTapArmed then
                                if riding ~= false then
                                    if riding == true then
                                        riding = false
                                        humanoidRootPart.Anchored = false
                                        character:FindFirstChild("FlySword"):Destroy()
                                        local tweenService = game:GetService("TweenService")
                                        local goal = { Size = UDim2.new(0.00308359205, 0, 0.99999994, -1) }
                                        tweenService.Create(tweenService, cooldown, TweenInfo.new(2), goal):Play()
                                        for _, child in pairs((humanoidRootPart:GetChildren())) do
                                            if not child:IsA("BodyVelocity") then
                                                continue
                                            end
                                            child:Destroy()
                                        end
                                    end
                                else
                                    local bodyVelocity = Instance.new("BodyVelocity", humanoidRootPart)
                                    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                    bodyVelocity.Velocity = Vector3.new(0, 50, 0)
                                    game.Debris:AddItem(bodyVelocity, 0.5)
                                    wait(0.5)
                                    humanoidRootPart.Anchored = true
                                    riding = true
                                    local flySword = part:Clone()
                                    flySword.Name = "FlySword"
                                    flySword.Parent = character
                                    flySword.CFrame = character.HumanoidRootPart.CFrame * CFrame.new(0, -3, -5) * CFrame.fromOrientation(0, 3, 0)
                                    flySword.WeldConstraint.Part0 = character.HumanoidRootPart
                                    cooldown.Size = UDim2.new(1, 0, 1, -1)
                                end
                            else
                                doubleTapArmed = true
                                wait(0.25)
                                doubleTapArmed = false
                            end
                        end
                    end)
                    inputService.InputBegan:Connect(function(input)
                        local otherKey = false
                        if input.KeyCode ~= Enum.KeyCode.W then
                            otherKey = true
                        end
                        if not otherKey then
                            if riding == false then
                                return
                            end
                            animationTrack:Play()
                            humanoidRootPart.Anchored = false
                            if humanoidRootPart:FindFirstChildOfClass("BodyVelocity") then
                                humanoidRootPart:FindFirstChildOfClass("BodyVelocity"):Destroy()
                            end
                            local forwardMovement = Instance.new("BodyVelocity", humanoidRootPart)
                            forwardMovement.Name = "ForwardMovement"
                            forwardMovement.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                            local bodyGyro = Instance.new("BodyGyro", humanoidRootPart)
                            bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                            bodyGyro.D = 100
                            bodyGyro.P = 10000
                            while true do
                                if riding ~= true then
                                    break
                                end
                                forwardMovement.Velocity = mouse.Hit.lookVector * 150
                                bodyGyro.CFrame = mouse.Hit
                                wait()
                            end
                            otherKey = true
                        end
                        if otherKey then
                            return
                        end
                    end)
                    inputService.InputEnded:Connect(function(input)
                        local otherKey = false
                        if input.KeyCode ~= Enum.KeyCode.W then
                            otherKey = true
                        end
                        if not otherKey then
                            if riding == false then
                                return
                            end
                            if not humanoidRootPart:FindFirstChild("ForwardMovement") then
                                otherKey = true
                            end
                            if not otherKey then
                                humanoidRootPart.ForwardMovement:Destroy()
                                humanoidRootPart.Anchored = true
                                animationTrack:Stop()
                                if not humanoidRootPart:FindFirstChildOfClass("BodyGyro") then
                                    otherKey = true
                                end
                                if not otherKey then
                                    humanoidRootPart:FindFirstChildOfClass("BodyGyro"):Destroy()
                                    otherKey = true
                                end
                            end
                        end
                        if otherKey then
                            return
                        end
                    end)
                    inputService.InputBegan:Connect(function(input)
                        if input.KeyCode ~= Enum.KeyCode.S then
                            return
                        end
                        if riding == false then
                            return
                        end
                        humanoidRootPart.Anchored = false
                        if humanoidRootPart:FindFirstChildOfClass("BodyVelocity") then
                            humanoidRootPart:FindFirstChildOfClass("BodyVelocity"):Destroy()
                        end
                        local backMovement = Instance.new("BodyVelocity", humanoidRootPart)
                        backMovement.Name = "BackMovement"
                        backMovement.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        local bodyGyro = Instance.new("BodyGyro", humanoidRootPart)
                        bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                        bodyGyro.D = 100
                        bodyGyro.P = 10000
                        while true do
                            if riding ~= true then
                                break
                            end
                            backMovement.Velocity = mouse.Hit.lookVector * -100
                            bodyGyro.CFrame = mouse.Hit
                            wait()
                        end
                    end)
                    inputService.InputEnded:Connect(function(input)
                        if input.KeyCode == Enum.KeyCode.S then
                            if riding == false then
                                return
                            end
                            if not humanoidRootPart:FindFirstChild("BackMovement") then
                                return
                            end
                            humanoidRootPart.BackMovement:Destroy()
                            humanoidRootPart.Anchored = true
                            if not humanoidRootPart:FindFirstChildOfClass("BodyGyro") then
                                return
                            end
                            humanoidRootPart:FindFirstChildOfClass("BodyGyro"):Destroy()
                        end
                    end)
                end)
            end,
        }
        function reg.haosokuHakiFn(...)
            _G.can_dmg = false
            local localPlayer = game.Players.LocalPlayer
            local character = localPlayer.Character
            local currentCamera = workspace.CurrentCamera
            local humanoidRootPart = character.HumanoidRootPart
            local backpack = localPlayer.Backpack
            local haoshokuHaki = Instance.new("Tool")
            haoshokuHaki.Name = "Haoshoku Haki"
            haoshokuHaki.ToolTip = "Cre: acsu123#9826"
            haoshokuHaki.CanBeDropped = false
            local hakiTool = haoshokuHaki:Clone()
            hakiTool.Parent = backpack
            local active = false
            function atk()
                if active ~= false then
                    return
                end
                active = true
                local colorCorrectionEffect = game:GetService("TweenService")
                local goal = { FieldOfView = 20 }
                colorCorrectionEffect.Create(colorCorrectionEffect, currentCamera, TweenInfo.new(1), goal):Play()
                local sound = Instance.new("Sound", character.Head)
                sound.SoundId = "rbxassetid://441202925"
                sound.Volume = 2
                sound:Play()
                game.Debris:AddItem(sound, 2)
                spawn(function()
                    local attachments = ReplicatedStorage.Assets.Attachments:Clone()
                    attachments.CanCollide = false
                    attachments.Anchored = true
                    attachments.Transparency = 1
                    attachments.TankyParticles.ParticleEmitter.Rate = 0
                    attachments.TankyParticles.ParticleEmitter.Size = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 10),
                        NumberSequenceKeypoint.new(0.7, 1),
                        NumberSequenceKeypoint.new(1, 1),
                    })
                    attachments.TankyParticles.ParticleEmitter.Lifetime = NumberRange.new(1, 1)
                    attachments.Parent = workspace
                    attachments.Position = humanoidRootPart.Position
                    attachments.TankyParticles.ParticleEmitter:Emit(1)
                    game.Debris:AddItem(attachments, 2)
                end)
                wait(1)
                local tweenService = game:GetService("TweenService")
                local goal = { FieldOfView = 120 }
                tweenService.Create(tweenService, currentCamera, TweenInfo.new(0.5), goal):Play()
                local colorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting)
                colorCorrectionEffect.TintColor = Color3.new(0, 0.666667, 1)
                colorCorrectionEffect.Contrast = 1
                for i = 1, 25 do
                    spawn(function()
                        local clone = ReplicatedStorage.Assets.Models.ShockwaveNeon:Clone()
                        clone.Parent = workspace
                        clone.Position = character.HumanoidRootPart.Position
                        local tweenService = game:GetService("TweenService")
                        local sound = tweenService.Create
                        local goal = { Size = Vector3.new(3.489, 0.387, 3.489), Transparency = 1 }
                        sound(tweenService, clone, TweenInfo.new(0.3), goal):Play()
                        game.Debris:AddItem(clone, 0.3)
                        local sound = Instance.new("Sound", character.Head)
                        sound.SoundId = "rbxassetid://586187912"
                        sound.Volume = 2
                        sound:Play()
                        game.Debris:AddItem(sound, 2)
                        local attachments = ReplicatedStorage.Assets.Attachments:Clone()
                        attachments.CanCollide = false
                        attachments.Anchored = true
                        attachments.Transparency = 1
                        attachments.TankyParticles.ParticleEmitter.Rate = 0
                        attachments.TankyParticles.ParticleEmitter.Size = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0),
                            NumberSequenceKeypoint.new(0.7, 50),
                            NumberSequenceKeypoint.new(1, 50),
                        })
                        attachments.Parent = clone
                        attachments.Position = humanoidRootPart.Position
                        attachments.TankyParticles.ParticleEmitter:Emit(1)
                    end)
                    task.wait(0.2)
                end
                local tweenService = game:GetService("TweenService")
                local goal = { FieldOfView = 70 }
                tweenService.Create(tweenService, currentCamera, TweenInfo.new(0.6), goal):Play()
                colorCorrectionEffect:Destroy()
                active = false
            end
            hakiTool.Equipped:Connect(function(mouse)
                mouse.Button1Down:connect(function()
                    if active == false then
                        atk()
                    end
                end)
            end)
            game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
                if not gameProcessed and input.KeyCode == Enum.KeyCode.H and active == false then
                    atk()
                end
            end)
        end
        local haosokuHakiButton = { "Haosoku Haki", reg.haosokuHakiFn }
        function reg.tripleWhitebladeFn()
            if not game.Lighting:FindFirstChild("Dark_B") then
                game:GetObjects("rbxassetid://7906479696")[1].Parent = game.Lighting
            end
            repeat
                wait()
            until game.Lighting:FindFirstChild("Dark_B")
            local localPlayer = game.Players.LocalPlayer
            local character = localPlayer.Character
            local humanoid = character.Humanoid
            local playerGui = localPlayer.PlayerGui
            local humanoidRootPart = character.HumanoidRootPart
            local idleTrack = humanoid:LoadAnimation(game.Lighting.Dark_B.ani.idle)
            local atk1Track = humanoid:LoadAnimation(game.Lighting.Dark_B.ani.atk1)
            local atk2Track = humanoid:LoadAnimation(game.Lighting.Dark_B.ani.atk2)
            local atk3Track = humanoid:LoadAnimation(game.Lighting.Dark_B.ani.atk3)
            local animationTrack = humanoid:LoadAnimation(game.Lighting.Dark_B.ani.atk4)
            humanoid:LoadAnimation(game.Lighting.Dark_B.ani.Z1)
            humanoid:LoadAnimation(game.Lighting.Dark_B.ani.Z2)
            humanoid:LoadAnimation(game.Lighting.Dark_B.ani.X1)
            humanoid:LoadAnimation(game.Lighting.Dark_B.ani.X2)
            if not playerGui:FindFirstChild("SKI") then
                game.Lighting.Dark_B.SKI:Clone().Parent = playerGui
                playerGui.SKI.Skills.Visible = false
            end
            local tripleDarkblade = Instance.new("Tool")
            tripleDarkblade.Name = "Triple Darkblade"
            tripleDarkblade.ToolTip = "Sword"
            tripleDarkblade.CanBeDropped = false
            local equipped = false
            local combo = 1
            local bladeTool = tripleDarkblade:Clone()
            bladeTool.Parent = localPlayer.Backpack
            game.Players.LocalPlayer:GetMouse().Button1Down:Connect(function()
                if equipped ~= true then
                    return
                end
                local skip = false
                if combo == 1 then
                    combo = 2
                    atk1Track:Play()
                    skip = true
                end
                if not skip then
                    if combo == 2 then
                        combo = 3
                        atk2Track:Play()
                        skip = true
                    end
                    if not skip then
                        if combo ~= 3 then
                            if combo ~= 4 then
                                skip = true
                            end
                            if not skip then
                                combo = 1
                                animationTrack:Play()
                                skip = true
                            end
                        end
                        if not skip then
                            combo = 4
                            atk3Track:Play()
                        end
                    end
                end
                spawn(function()
                    local bodyVelocity = Instance.new("BodyVelocity", character.HumanoidRootPart)
                    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bodyVelocity.Velocity = character.HumanoidRootPart.CFrame.LookVector * 20
                    game.Debris:AddItem(bodyVelocity, 0.1)
                    character.Humanoid.WalkSpeed = 5
                    wait(0.3)
                    character.Humanoid.WalkSpeed = 16
                end)
                local sound = Instance.new("Sound", character.Head)
                sound.SoundId = "rbxassetid://127484918"
                sound.Volume = 1
                sound:Play()
                game.Debris:AddItem(sound, 0.5)
            end)
            character.ChildAdded:Connect(function(child)
                if child.Name ~= bladeTool.Name then
                    return
                end
                idleTrack:Play()
                equipped = true
                playerGui.SKI.Skills.Visible = true
                if character:FindFirstChild("Sit") then
                    character:FindFirstChild("Sit"):Destroy()
                end
                if character:FindFirstChild("Sword") then
                    return
                else
                    local sword = game.Lighting.Dark_B.Sword:Clone()
                    sword.Parent = character
                    sword.Left:SetPrimaryPartCFrame(character.LeftHand.CFrame)
                    sword.Left.LeftHand.WeldConstraint.Part0 = character.LeftHand
                    sword.Right:SetPrimaryPartCFrame(character.RightHand.CFrame)
                    sword.Right.RightHand.WeldConstraint.Part0 = character.RightHand
                    sword.Up:SetPrimaryPartCFrame(character.Head.CFrame)
                    sword.Up.Head.WeldConstraint.Part0 = character.Head
                    return
                end
            end)
            character.ChildRemoved:Connect(function(child)
                if child.Name ~= bladeTool.Name then
                    return
                end
                idleTrack:Stop()
                equipped = false
                playerGui.SKI.Skills.Visible = false
                if character:FindFirstChild("Sword") then
                    character:FindFirstChild("Sword"):Destroy()
                end
                if character:FindFirstChild("Sit") then
                    return
                else
                    local sit = game.Lighting.Dark_B.Sit:Clone()
                    sit.Parent = character
                    sit:SetPrimaryPartCFrame(humanoidRootPart.CFrame)
                    sit.HumanoidRootPart.WeldConstraint.Part0 = humanoidRootPart
                    return
                end
            end)
        end
        reg.tripleWhitebladeButton = { "Triple Whiteblade", reg.tripleWhitebladeFn }
        buttons[1] = hoHoIslandButton
        buttons[2] = rainFruitV2Button
        buttons[3] = rainGiftButton
        buttons[4] = fruitGiftsButton
        buttons[5] = rainFruitButton
        buttons[6] = gachaModButton
        buttons[7] = profileShowcaseButton
        buttons[8] = x9999EverythingButton
        buttons[9] = reg.tokyoDriftCarButton
        buttons[10] = reg.yelanVoiceButton
        buttons[11] = reg.furinaVoiceButton
        buttons[12] = reg.florentinoVoiceButton
        buttons[13] = reg.gojoVoiceButton
        buttons[14] = reg.goldenGatlingGunButton
        buttons[15] = reg.tripleDarkbladeButton
        buttons[16] = adminCmdxButton
        buttons[17] = acsusSwordButton
        buttons[18] = haosokuHakiButton
        buttons[19] = reg.tripleWhitebladeButton
        miscPage_Visual:ButtonGroup(reg.hotFeatures, buttons)
    end
    do
        MiscPage_DragonSkin = UI.page("MiscPage_DragonSkin", "FRUITS SKIN & UPDATE", "Only you can see it but still cool")
        spawn(function()
            local applySkinLow = SkinUtil.applySkinLow
            local fruitSkins = SkinUtil.FruitSkins
            local vfxFolders = { [1] = "EagleFruitVFXColor" }
            vfxFolders[2] = "LightningFruitVFXColor"
            vfxFolders[3] = "DracoRaceVFXColors"
            vfxFolders[4] = "KitsuneFruitVFXColor"
            vfxFolders[5] = "DragonFruitVFXColor"
            vfxFolders[6] = "DiamondFruitVFXColor"
            vfxFolders[7] = "PainFruitVFXColor"
            vfxFolders[8] = "BombFruitVFXColor"
            vfxFolders[9] = "LeopardFruitVFXColor"
            vfxFolders[10] = "YetiFruitVFXColor"
            local westSkins = {}
            local eastSkins = {}
            local eagleSkins = {}
            local diamondSkins = {}
            local portalSkins = {}
            local lightningSkins = {}
            local painSkins = {}
            local bombSkins = {}
            local tigerSkins = {}
            local kitsuneSkins = {}
            local yetiSkins = {}
            local gravitySkins = {}
            local ghostSkins = {}
            local magnetSkins = {}
            local bladeSkins = {}
            for skinId, skin in pairs(fruitSkins.Ungrouped) do
                local id = skinId
                local skinData = skin
                table.insert(id:find("WSTDSKIN") and westSkins or id:find("ESTDSKIN") and eastSkins or id:find("FALCSKIN") and eagleSkins or id:find("DIAMONDSKIN") and diamondSkins or id:find("PORTALSKIN") and portalSkins or id:find("LIGHTNINGSKIN") and lightningSkins or id:find("PAINSKIN") and painSkins or id:find("BOMBSKIN") and bombSkins or id:find("TIGERSKIN") and tigerSkins or id:find("KYUKONSKIN") and kitsuneSkins or id:find("YETISKIN") and yetiSkins or id:find("FIENDSKIN") and yetiSkins or id:find("GRAVITYSKIN") and gravitySkins or id:find("GHOSTSKIN") and ghostSkins or id:find("MAGNETSKIN") and magnetSkins or id:find("BLADESKIN") and bladeSkins or {}, {
                    skinData.DisplayName,
                    function()
                        local tool = GetTool("Blox Fruit")
                        plr.Data.DevilFruit:SetAttribute("FruitSkin", id)
                        local paletteColors = { pink = Color3.fromRGB(255, 45, 170) }
                        paletteColors.orange = Color3.fromRGB(255, 140, 20)
                        paletteColors.blue = Color3.fromRGB(40, 120, 255)
                        paletteColors.red = Color3.fromRGB(255, 40, 40)
                        paletteColors.green = Color3.fromRGB(60, 220, 90)
                        paletteColors.purple = Color3.fromRGB(170, 60, 255)
                        paletteColors.yellow = Color3.fromRGB(255, 220, 40)
                        paletteColors.white = Color3.fromRGB(240, 240, 255)
                        paletteColors.black = Color3.fromRGB(45, 45, 60)
                        paletteColors.gold = Color3.fromRGB(255, 200, 60)
                        paletteColors.cyan = Color3.fromRGB(40, 220, 230)
                        paletteColors.lime = Color3.fromRGB(160, 255, 60)
                        local baseColor = nil
                        if not skinData.Colors then
                            local spriteName = tostring(skinData.DisplayName or id):lower()
                            for colorName, color in pairs(paletteColors) do
                                if not spriteName:find(colorName) then
                                    continue
                                end
                                baseColor = color
                                break
                            end
                        end
                        if not (not skinData.Sprite or not tool) then
                            local name = tool.Name
                            local sprite = skinData.Sprite
                            task.spawn(function()
                                local playerGui = plr:FindFirstChildOfClass("PlayerGui")
                                if not playerGui then
                                    return
                                end
                                local backpack = playerGui:WaitForChild("Backpack", 5)
                                if not backpack then
                                    return
                                end
                                if not backpack:FindFirstChild("Hotbar") then
                                    return
                                end
                                if backpack:FindFirstChild("Inventory") then
                                    for i = 1, 30 do
                                        local flag = false
                                        for _, v in ipairs({
                                            [1] = backpack.Hotbar.Container,
                                            [2] = backpack.Inventory.Container,
                                        }) do
                                            for _, child in ipairs(v:GetChildren()) do
                                                if not child:IsA("GuiObject") then
                                                    continue
                                                end
                                                if child:GetAttribute("ItemName") ~= name then
                                                    continue
                                                end
                                                local image = child:FindFirstChild("Image")
                                                if not image then
                                                    continue
                                                end
                                                pcall(function()
                                                    image.Image = sprite.Image
                                                    image.ImageRectOffset = sprite.ImageRectOffset
                                                    image.ImageRectSize = sprite.ImageRectSize
                                                end)
                                                flag = true
                                            end
                                        end
                                        if flag then
                                            break
                                        end
                                        task.wait(0.1)
                                    end
                                    return
                                else
                                    return
                                end
                            end)
                        end
                        if not skinData.Colors then
                            pcall(function()
                                local color = baseColor
                                if color then
                                    local hue, sat, val = color:ToHSV()
                                    local function shade(t)
                                        return Color3.fromHSV(hue, math.clamp(sat * (0.55 + 0.45 * t), 0, 1), math.clamp(val * (0.35 + 0.65 * t), 0, 1))
                                    end
                                    local function applyPalette(folder)
                                        if not folder then
                                            return
                                        end
                                        for i = 1, 9 do
                                            local shadeColor = shade(1 - (i - 1) / 8)
                                            if folder:FindFirstChild("Default") then
                                                folder.Default:SetAttribute("Default_Color" .. i, shadeColor)
                                            end
                                            if not folder:FindFirstChild("Shifted") then
                                                continue
                                            end
                                            folder.Shifted:SetAttribute("Shifted_Color" .. i, shadeColor)
                                        end
                                    end
                                    applyPalette(tool:FindFirstChild("VFXColor"))
                                    for _, child in ipairs(plr:GetChildren()) do
                                        if not child.Name:find("VFXColor") then
                                            continue
                                        end
                                        applyPalette(child)
                                    end
                                end
                            end)
                        else
                            if tool:FindFirstChild("RingColor") then
                                if not skinData.Colors.Ring_Color then
                                    tool.RingColor.Value = Color3.fromRGB(255, 85, 0)
                                else
                                    tool.RingColor.Value = skinData.Colors.Ring_Color
                                end
                            end
                            if skinData.Colors.GrayscaleToColorStrength then
                                tool.VFXColor.Shifted:SetAttribute("GrayscaleToColorStrength", skinData.Colors.GrayscaleToColorStrength)
                                tool.VFXColor.Shifted:SetAttribute("GrayscaleToColorSequence", skinData.Colors.GrayscaleToColorSequence)
                                for _, folderName in pairs(vfxFolders) do
                                    if not plr:FindFirstChild(folderName) then
                                        continue
                                    end
                                    if not plr[folderName]:FindFirstChild("Shifted") then
                                        continue
                                    end
                                    plr[folderName].Shifted:SetAttribute("GrayscaleToColorSequence", skinData.Colors.GrayscaleToColorSequence)
                                    plr[folderName].Shifted:SetAttribute("GrayscaleToColorSequence", skinData.Colors.GrayscaleToColorSequence)
                                end
                            end
                            pcall(function()
                                for i = 1, 9 do
                                    if skinData.Colors["Default_Color" .. i] then
                                        for _, child in pairs(plr:GetChildren()) do
                                            if not child.Name:find("VFXColor") then
                                                continue
                                            end
                                            child.Default:SetAttribute("Default_Color" .. i, skinData.Colors["Default_Color" .. i])
                                        end
                                        tool.VFXColor.Default:SetAttribute("Default_Color" .. i, skinData.Colors["Default_Color" .. i])
                                    end
                                    if not skinData.Colors["Shifted_Color" .. i] then
                                        continue
                                    end
                                    for _, child in pairs(plr:GetChildren()) do
                                        if not child.Name:find("VFXColor") then
                                            continue
                                        end
                                        child.Shifted:SetAttribute("Shifted_Color" .. i, skinData.Colors["Shifted_Color" .. i])
                                    end
                                    tool.VFXColor.Shifted:SetAttribute("Shifted_Color" .. i, skinData.Colors["Shifted_Color" .. i])
                                end
                            end)
                        end
                        pcall(function()
                            local function bumpPalette(folder)
                                if not folder then
                                    return
                                end
                                folder:SetAttribute("PaletteVersion", (folder:GetAttribute("PaletteVersion") or 0) + 1)
                            end
                            bumpPalette(tool:FindFirstChild("VFXColor"))
                            for _, child in ipairs(plr:GetChildren()) do
                                if not child.Name:find("VFXColor") then
                                    continue
                                end
                                bumpPalette(child)
                            end
                        end)
                        if plr.Character:FindFirstChild("EasternBloxfruitsDragon") then
                            for _, child in pairs(plr.Character.EasternBloxfruitsDragon:GetChildren()) do
                                local part = child
                                for _, descendant in pairs(SkinUtil.SkinnedRigs:GetDescendants()) do
                                    if part.Name ~= descendant.Name then
                                        continue
                                    end
                                    local applied = false
                                    if id:find("ESTDSKIN") and descendant.Parent.Parent.Name:find("East") then
                                        applied = true
                                    end
                                    if not applied then
                                        if not id:find("WSTDSKIN") then
                                            continue
                                        end
                                        if not descendant.Parent.Parent.Name:find("West") then
                                            continue
                                        end
                                    end
                                    setthreadidentity(2)
                                    applySkinLow(descendant.Parent.Parent, skinData.Id, part.Parent)
                                end
                            end
                        end
                        if plr.Character:FindFirstChild("WesternDragonRig") then
                            for _, child in pairs(plr.Character.WesternDragonRig.Rig:GetChildren()) do
                                local part = child
                                for _, descendant in pairs(SkinUtil.SkinnedRigs:GetDescendants()) do
                                    if part.Name ~= descendant.Name then
                                        continue
                                    end
                                    local skip = false
                                    if id:find("ESTDSKIN") and descendant.Parent.Parent.Name:find("East") then
                                        skip = true
                                    end
                                    if not skip then
                                        if not id:find("WSTDSKIN") then
                                            continue
                                        end
                                        if not descendant.Parent.Parent.Name:find("West") then
                                            continue
                                        end
                                    end
                                    setthreadidentity(2)
                                    applySkinLow(descendant.Parent.Parent, skinData.Id, part.Parent)
                                end
                            end
                        end
                        if plr.Character:FindFirstChild("FalconWings_Accessory") then
                            for _, falconWing in pairs(plr.Character.FalconWings_Accessory.FalconWings:GetChildren()) do
                                local wing = falconWing
                                for _, descendant in pairs(SkinUtil.SkinnedRigs:GetDescendants()) do
                                    if wing.Name ~= descendant.Name then
                                        continue
                                    end
                                    if not id:find("FALCSKIN") then
                                        continue
                                    end
                                    setthreadidentity(2)
                                    applySkinLow(descendant.Parent.Parent, skinData.Id, wing.Parent)
                                end
                            end
                        end
                        if plr.Character:FindFirstChild("Kitsune") then
                            for _, child in pairs(plr.Character.Kitsune.Kitsune:GetChildren()) do
                                local part = child
                                for _, descendant in pairs(SkinUtil.SkinnedRigs:GetDescendants()) do
                                    if part.Name ~= descendant.Name then
                                        continue
                                    end
                                    if not id:find("KYUKONSKIN") then
                                        continue
                                    end
                                    setthreadidentity(2)
                                    applySkinLow(descendant.Parent.Parent, skinData.Id, part.Parent)
                                end
                            end
                        end
                    end,
                })
            end
            local animationButton = { [1] = "🐯 Animation ➡ 🐺" }
            animationButton[2] = function()
                if not plr.Character:FindFirstChild("TigerRig") then
                    return
                end
                local localPlayer = game.Players.LocalPlayer
                local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
                local animationController = character:WaitForChild("TigerRig"):WaitForChild("TigerRig"):WaitForChild("AnimationController")
                local humanoid = character:WaitForChild("Humanoid")
                local animator = animationController:FindFirstChildOfClass("Animator") or Instance.new("Animator", animationController)
                local walkAnim = Instance.new("Animation")
                walkAnim.AnimationId = "rbxassetid://99049288828561"
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://126172427048120"
                local walkTrack = animator:LoadAnimation(walkAnim)
                local animationTrack = animator:LoadAnimation(animation)
                walkTrack.Priority = Enum.AnimationPriority.Movement
                animationTrack.Priority = Enum.AnimationPriority.Movement
                local state = "Idle"
                local getPropertyChangedSignal = humanoid.Running
                local signal, connect = getPropertyChangedSignal, getPropertyChangedSignal.Connect
                local function updateWalk()
                    if not (0 < humanoid.MoveDirection.Magnitude) then
                        if state ~= "Idle" then
                            animationTrack:Stop(0.1)
                            walkTrack:Play(0.1)
                            state = "Idle"
                        end
                    elseif state ~= "Walk" then
                        walkTrack:Stop(0.1)
                        animationTrack:Play(0.1)
                        state = "Walk"
                    end
                end
                connect(signal, updateWalk)
                humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(updateWalk)
                updateWalk()
                local function stopDefaultAnims()
                    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                        local animation = track.Animation
                        if not animation then
                            continue
                        end
                        if not animation.AnimationId then
                            continue
                        end
                        if animation.AnimationId:find("79732160844822") then
                            track:Stop(0)
                            continue
                        end
                        if animation.AnimationId:find("114330926181797") then
                            track:Stop(0)
                        elseif animation.AnimationId:lower():find("tiger") then
                            track:Stop(0)
                        end
                    end
                end
                game:GetService("RunService").RenderStepped:Connect(function()
                    stopDefaultAnims()
                end)
            end
            table.insert(tigerSkins, animationButton)
            local animationButton = { [1] = "🐺 Animation ➡ 🐯" }
            animationButton[2] = function()
                if not plr.Character:FindFirstChild("TigerRig") then
                    return
                end
                local localPlayer = game.Players.LocalPlayer
                local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
                local animationController = character:WaitForChild("TigerRig"):WaitForChild("TigerRig"):WaitForChild("AnimationController")
                local humanoid = character:WaitForChild("Humanoid")
                local animator = animationController:FindFirstChildOfClass("Animator") or Instance.new("Animator", animationController)
                local walkAnim = Instance.new("Animation")
                walkAnim.AnimationId = "rbxassetid://79732160844822"
                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://114330926181797"
                local walkTrack = animator:LoadAnimation(walkAnim)
                local animationTrack = animator:LoadAnimation(animation)
                walkTrack.Priority = Enum.AnimationPriority.Movement
                animationTrack.Priority = Enum.AnimationPriority.Movement
                local state = "Idle"
                local function updateWalk()
                    if not (0 < humanoid.MoveDirection.Magnitude) then
                        if state ~= "Idle" then
                            animationTrack:Stop(0.1)
                            walkTrack:Play(0.1)
                            state = "Idle"
                        end
                    elseif state ~= "Walk" then
                        walkTrack:Stop(0.1)
                        animationTrack:Play(0.1)
                        state = "Walk"
                    end
                end
                humanoid.Running:Connect(updateWalk)
                humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(updateWalk)
                updateWalk()
                local function stopDefaultAnims()
                    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                        local animation = track.Animation
                        if not animation then
                            continue
                        end
                        if not animation.AnimationId then
                            continue
                        end
                        if not animation.AnimationId:find("99049288828561") and not animation.AnimationId:find("126172427048120") and not animation.AnimationId:lower():find("werewolf") then
                            continue
                        end
                        track:Stop(0)
                    end
                end
                game:GetService("RunService").RenderStepped:Connect(function()
                    stopDefaultAnims()
                end)
            end
            table.insert(tigerSkins, animationButton)
            table.insert(yetiSkins, {
                [1] = "☃️ Animation ➡ 👹",
                [2] = function()
                    if not plr.Character:FindFirstChild("YetiRig") then
                        return
                    end
                    local localPlayer = game.Players.LocalPlayer
                    local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
                    local animationController = character:WaitForChild("YetiRig"):WaitForChild("YetiRig"):WaitForChild("AnimationController")
                    local humanoid = character:WaitForChild("Humanoid")
                    local animator = animationController:FindFirstChildOfClass("Animator") or Instance.new("Animator", animationController)
                    local walkAnim = Instance.new("Animation")
                    walkAnim.AnimationId = "rbxassetid://117906187649185"
                    local animation = Instance.new("Animation")
                    animation.AnimationId = "rbxassetid://89152171732551"
                    local walkTrack = animator:LoadAnimation(walkAnim)
                    local animationTrack = animator:LoadAnimation(animation)
                    walkTrack.Priority = Enum.AnimationPriority.Movement
                    animationTrack.Priority = Enum.AnimationPriority.Movement
                    local state = "Idle"
                    local function updateWalk()
                        if not (0 < humanoid.MoveDirection.Magnitude) then
                            if state ~= "Idle" then
                                animationTrack:Stop(0.1)
                                walkTrack:Play(0.1)
                                state = "Idle"
                            end
                        elseif state ~= "Walk" then
                            walkTrack:Stop(0.1)
                            animationTrack:Play(0.1)
                            state = "Walk"
                        end
                    end
                    humanoid.Running:Connect(updateWalk)
                    humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(updateWalk)
                    updateWalk()
                    local function stopDefaultAnims()
                        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                            local animation = track.Animation
                            if not animation then
                                continue
                            end
                            if not animation.AnimationId then
                                continue
                            end
                            if animation.AnimationId:find("134679062469237") then
                                track:Stop(0)
                                continue
                            end
                            if animation.AnimationId:find("136959772743151") then
                                track:Stop(0)
                            elseif animation.AnimationId:lower():find("yetitrans") then
                                track:Stop(0)
                            end
                        end
                    end
                    game:GetService("RunService").RenderStepped:Connect(function()
                        stopDefaultAnims()
                    end)
                end,
            })
            table.insert(yetiSkins, {
                [1] = "👹 Animation ➡ ☃️",
                [2] = function()
                    if not plr.Character:FindFirstChild("YetiRig") then
                        return
                    end
                    local localPlayer = game.Players.LocalPlayer
                    local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
                    local animationController = character:WaitForChild("YetiRig"):WaitForChild("YetiRig"):WaitForChild("AnimationController")
                    local humanoid = character:WaitForChild("Humanoid")
                    local animator = animationController:FindFirstChildOfClass("Animator") or Instance.new("Animator", animationController)
                    local walkAnim = Instance.new("Animation")
                    walkAnim.AnimationId = "rbxassetid://134679062469237"
                    local animation = Instance.new("Animation")
                    animation.AnimationId = "rbxassetid://136959772743151"
                    local walkTrack = animator:LoadAnimation(walkAnim)
                    local animationTrack = animator:LoadAnimation(animation)
                    walkTrack.Priority = Enum.AnimationPriority.Movement
                    animationTrack.Priority = Enum.AnimationPriority.Movement
                    local state = "Idle"
                    local function stopDefaultAnims()
                        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                            local animation = track.Animation
                            if not animation then
                                continue
                            end
                            if not animation.AnimationId then
                                continue
                            end
                            if animation.AnimationId:find("117906187649185") then
                                track:Stop(0)
                                continue
                            end
                            if animation.AnimationId:find("89152171732551") then
                                track:Stop(0)
                            elseif animation.AnimationId:lower():find("redyeti") then
                                track:Stop(0)
                            end
                        end
                    end
                    local function updateWalk()
                        if not (0 < humanoid.MoveDirection.Magnitude) then
                            if state ~= "Idle" then
                                animationTrack:Stop(0.1)
                                walkTrack:Play(0.1)
                                state = "Idle"
                            end
                        elseif state ~= "Walk" then
                            walkTrack:Stop(0.1)
                            animationTrack:Play(0.1)
                            state = "Walk"
                        end
                    end
                    humanoid.Running:Connect(updateWalk)
                    humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(updateWalk)
                    updateWalk()
                    game:GetService("RunService").RenderStepped:Connect(function()
                        stopDefaultAnims()
                    end)
                end,
            })
            MiscPage_DragonSkin:Paragraph({ Title = "Update Fruit (HIDDEN ABILITIES)" })
            local miscPageDragonSkin = MiscPage_DragonSkin
            local page = miscPageDragonSkin
            local column = 1
            local selectFruitToUpdateButtons = table.create(5)
            local function unlockAbility(abilityName)
                local tool = GetTool("Blox Fruit")
                if tool:FindFirstChild("HiddenAbilities") then
                    local folder = Instance.new("Folder")
                    folder.Name = abilityName
                    folder.Parent = tool:FindFirstChild("HiddenAbilities")
                end
            end
            local gravityFruitButton = {
                "Gravity Fruit",
                function()
                    unlockAbility("KineticAmplifier1")
                    unlockAbility("KineticAmplifier2")
                    unlockAbility("CelestialCataclysm")
                    unlockAbility("DarkMatterImplosion")
                end,
            }
            local eagleFruitButton = { [1] = "Eagle Fruit" }
            eagleFruitButton[2] = function()
                unlockAbility("EagleCharge")
                unlockAbility("EagleMeter")
                unlockAbility("EagleSpeed")
            end
            local lightningFruitButton = {
                "Lightning Fruit",
                function()
                    unlockAbility("LL1")
                    unlockAbility("LLE1")
                    unlockAbility("LL2")
                    unlockAbility("LLE2")
                    unlockAbility("LL3")
                    unlockAbility("LLE3")
                    unlockAbility("LL4")
                end,
            }
            local painFruitButton = {
                [1] = "Pain Fruit",
                [2] = function()
                    unlockAbility("InfernalEndurance")
                    unlockAbility("AgonySurge")
                    unlockAbility("TormentConductor")
                    unlockAbility("SpectralAssimilation")
                end,
            }
            local controlFruitButton = { [1] = "Control Fruit" }
            controlFruitButton[2] = function()
                unlockAbility("RoomRelocationProtocol")
                unlockAbility("SpatialCutAuthorization")
                unlockAbility("TotalControlOverride")
            end
            selectFruitToUpdateButtons[1] = gravityFruitButton
            selectFruitToUpdateButtons[2] = eagleFruitButton
            selectFruitToUpdateButtons[3] = lightningFruitButton
            selectFruitToUpdateButtons[4] = painFruitButton
            selectFruitToUpdateButtons[5] = controlFruitButton
            page:ButtonGroup("Select Fruit To Update", selectFruitToUpdateButtons)
            local localPlayer = game:GetService("Players").LocalPlayer
            local coreGui = game:GetService("CoreGui")
            local customSkinFrame, refreshCustomSkin = nil
            local function parseRgb(text)
                local matched, matchedB, matchedC = text:match("(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)")
                return tonumber(matched), tonumber(matchedB), tonumber(matchedC)
            end
            local function create(className, props, parent)
                local obj = Instance.new(className)
                for k, v in pairs(props) do
                    obj[k] = v
                end
                if parent then
                    obj.Parent = parent
                end
                return obj
            end
            local function parseColor(text)
                local r, g, b = parseRgb(text)
                if not r then
                    return nil
                end
                if 1 < r then
                    return Color3.fromRGB(r, g, b)
                end
                if 1 < g or 1 < b then
                    return Color3.fromRGB(r, g, b)
                else
                    return Color3.new(r, g, b)
                end
            end
            local function getGui()
                for _, descendant in ipairs(coreGui:GetDescendants()) do
                    if descendant.Name ~= "DEEP_SEARCH" then
                        continue
                    end
                    if not descendant.Parent then
                        continue
                    end
                    return descendant.Parent
                end
                for _, descendant in ipairs(coreGui:GetDescendants()) do
                    if descendant.Name ~= "PAGES_TAB" then
                        continue
                    end
                    return descendant
                end
                return coreGui:FindFirstChild("CUSTOM_SKIN_MOD_SG") or create("ScreenGui", {
                    Name = "CUSTOM_SKIN_MOD_SG",
                    ResetOnSpawn = false,
                    IgnoreGuiInset = true,
                    ZIndexBehavior = Enum.ZIndexBehavior.Global,
                }, coreGui)
            end
            local function formatValue(value)
                local kind = typeof(value)
                if kind == "Color3" then
                    return string.format("%d, %d, %d", math.round(value.R * 255), math.round(value.G * 255), math.round(value.B * 255))
                end
                if kind == "ColorSequence" then
                    local parts = {}
                    for _, keypoint in ipairs(value.Keypoints) do
                        parts[#parts + 1] = string.format("%.2f:%d,%d,%d", keypoint.Time, math.round(keypoint.Value.R * 255), math.round(keypoint.Value.G * 255), math.round(keypoint.Value.B * 255))
                    end
                    return table.concat(parts, " | ")
                end
                if kind == "Vector3" then
                    return string.format("%.4g, %.4g, %.4g", value.X, value.Y, value.Z)
                end
                if kind == "NumberSequence" then
                    local parts = {}
                    for _, keypoint in ipairs(value.Keypoints) do
                        parts[#parts + 1] = string.format("%.2f:%.4g", keypoint.Time, keypoint.Value)
                    end
                    return table.concat(parts, " | ")
                end
                return tostring(value)
            end
            local function parseValue(...)
                local kind = typeof((select(2, ...)))
                local text = (...)
                if kind == "Color3" then
                    return parseColor(text)
                end
                if kind == "number" then
                    return tonumber(text)
                end
                if kind == "boolean" then
                    local lower = text:lower()
                    if lower == "true" then
                        return true
                    end
                    if lower ~= "false" then
                        return nil
                    end
                    return false
                end
                if kind == "string" then
                    return text
                end
                if kind == "Vector3" then
                    local x, y, z = parseRgb(text)
                    if not x then
                        return nil
                    end
                    return Vector3.new(x, y, z)
                end
                if kind ~= "ColorSequence" then
                    return nil
                end
                local keypoints = {}
                for segment, extra in text:gmatch("[^|]+") do
                    local keyTime, r, g, b = segment:match("([%d%.]+)%s*:%s*(%-?%d+)%s*,%s*(%-?%d+)%s*,%s*(%-?%d+)")
                    if not keyTime then
                        local color = parseColor(segment)
                        if not color then
                            continue
                        end
                        if #keypoints ~= 0 then
                            continue
                        end
                        return ColorSequence.new(color)
                    end
                    local index = #keypoints + 1
                    keypoints[index] = ColorSequenceKeypoint.new(math.clamp(tonumber(keyTime), 0, 1), Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b)))
                end
                if not (2 <= #keypoints) then
                    if #keypoints ~= 1 then
                        return nil
                    else
                        return ColorSequence.new(keypoints[1].Value)
                    end
                end
                table.sort(keypoints, function(a, b)
                    return a.Time < b.Time
                end)
                local ok, result = pcall(function()
                    return ColorSequence.new(keypoints)
                end)
                if not ok then
                    return nil
                else
                    return result
                end
            end
            local function buildCustomSkinGui()
                local frameProps = { Name = "CUSTOM_SKIN_MOD" }
                frameProps.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                frameProps.BackgroundTransparency = 0.5
                frameProps.BorderSizePixel = 0
                frameProps.Size = UDim2.new(0.89, 0, 0.6, 0)
                frameProps.AnchorPoint = Vector2.new(0.5, 0)
                frameProps.Position = UDim2.new(0.5, 0, 0.34, 0)
                frameProps.Visible = false
                frameProps.ClipsDescendants = true
                frameProps.ZIndex = 10
                local frame = create("Frame", frameProps)
                create("UICorner", { CornerRadius = UDim.new(0.06, 0) }, frame)
                local gradientProps = { Name = "Gradient" }
                gradientProps.Size = UDim2.new(1, 0, 1, 0)
                gradientProps.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                gradientProps.BackgroundTransparency = 0.4
                gradientProps.BorderSizePixel = 0
                gradientProps.ZIndex = 10
                local gradient = create("Frame", gradientProps, frame)
                create("UICorner", { CornerRadius = UDim.new(0.06, 0) }, gradient)
                local filterBoxProps = {}
                local textBox = "TextBox"
                filterBoxProps.Name = "FilterBox"
                filterBoxProps.Size = UDim2.new(0.7, -4, 0, 22)
                filterBoxProps.Position = UDim2.new(0.04, 0, 0, 4)
                filterBoxProps.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                filterBoxProps.BackgroundTransparency = 0.3
                filterBoxProps.BorderSizePixel = 0
                filterBoxProps.PlaceholderText = "Filter attributes..."
                filterBoxProps.PlaceholderColor3 = Color3.fromRGB(117, 117, 117)
                filterBoxProps.Text = ""
                filterBoxProps.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Italic)
                filterBoxProps.TextSize = 14
                local color = Color3.fromRGB(255, 255, 255)
                filterBoxProps.TextColor3 = color
                filterBoxProps.ClearTextOnFocus = false
                filterBoxProps.ZIndex = color
                local filterBox = create(textBox, filterBoxProps, frame)
                create("UICorner", { CornerRadius = UDim.new(0, 2) }, filterBox)
                local paddingProps = { PaddingLeft = UDim.new(0, 6) }
                paddingProps.PaddingRight = UDim.new(0, 6)
                create("UIPadding", paddingProps, filterBox)
                local textButton = "TextButton"
                local refreshBtnProps = { Name = "RefreshBtn" }
                refreshBtnProps.Size = UDim2.new(0, 52, 0, 22)
                refreshBtnProps.AnchorPoint = Vector2.new(1, 0)
                refreshBtnProps.Position = UDim2.new(0.87, 0, 0, 4)
                refreshBtnProps.BackgroundColor3 = Color3.fromRGB(157, 2, 31)
                refreshBtnProps.BackgroundTransparency = 0.25
                refreshBtnProps.BorderSizePixel = 0
                refreshBtnProps.Text = "Refresh"
                refreshBtnProps.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
                refreshBtnProps.TextSize = 12
                refreshBtnProps.TextColor3 = Color3.fromRGB(255, 255, 255)
                refreshBtnProps.AutoButtonColor = false
                refreshBtnProps.ZIndex = 13
                local refreshBtn = create(textButton, refreshBtnProps, frame)
                create("UICorner", { CornerRadius = UDim.new(0, 3) }, refreshBtn)
                local textButton = "TextButton"
                local closeBtnProps = { Name = "CloseBtn" }
                closeBtnProps.Size = UDim2.new(0, 22, 0, 22)
                closeBtnProps.AnchorPoint = Vector2.new(1, 0)
                closeBtnProps.Position = UDim2.new(0.96, 0, 0, 4)
                closeBtnProps.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                closeBtnProps.BackgroundTransparency = 0.3
                closeBtnProps.BorderSizePixel = 0
                closeBtnProps.Text = "X"
                closeBtnProps.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
                closeBtnProps.TextSize = 14
                local color = Color3.fromRGB(255, 255, 255)
                closeBtnProps.TextColor3 = color
                closeBtnProps.AutoButtonColor = false
                closeBtnProps.ZIndex = color
                local closeBtn = create(textButton, closeBtnProps, frame)
                create("UICorner", { CornerRadius = UDim.new(0, 3) }, closeBtn)
                closeBtn.MouseButton1Click:Connect(function()
                    frame.Visible = false
                end)
                local scrollProps = { Name = "ScrollFrame" }
                scrollProps.Size = UDim2.new(0.94, 0, 1, -32)
                scrollProps.AnchorPoint = Vector2.new(0.5, 0)
                scrollProps.Position = UDim2.new(0.5, 0, 0, 30)
                scrollProps.BackgroundTransparency = 1
                scrollProps.BorderSizePixel = 0
                scrollProps.ScrollBarThickness = 4
                scrollProps.ScrollBarImageColor3 = Color3.fromRGB(51, 51, 51)
                scrollProps.CanvasSize = UDim2.new(0, 0, 0, 0)
                scrollProps.ZIndex = 12
                local scroll = create("ScrollingFrame", scrollProps, frame)
                local holderProps = { Name = "Holder" }
                holderProps.Size = UDim2.new(1, 0, 1, 0)
                holderProps.BackgroundTransparency = 1
                local holder = create("Frame", holderProps, scroll)
                local layoutProps = { HorizontalAlignment = Enum.HorizontalAlignment.Center }
                layoutProps.Padding = UDim.new(0, 3)
                layoutProps.SortOrder = Enum.SortOrder.LayoutOrder
                local layout = create("UIListLayout", layoutProps, holder)
                local holderPaddingProps = { PaddingTop = UDim.new(0, 3) }
                holderPaddingProps.PaddingBottom = UDim.new(0, 3)
                create("UIPadding", holderPaddingProps, holder)
                local function updateCanvas()
                    scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
                end
                layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
                local rows = {}
                local propertyChangedSignal = filterBox:GetPropertyChangedSignal("Text")
                local signal, connect = propertyChangedSignal, propertyChangedSignal.Connect
                local function applyFilter()
                    local filter = filterBox.Text:lower()
                    for _, row in ipairs(rows) do
                        row.frame.Visible = filter == "" or row.key:find(filter, 1, true) ~= nil
                    end
                    updateCanvas()
                end
                connect(signal, applyFilter)
                local order = 0
                local function addHeader(title)
                    order = order + 1
                    local headerProps = { Name = "Header" }
                    headerProps.Size = UDim2.new(1, 0, 0, 20)
                    headerProps.BackgroundColor3 = Color3.fromRGB(157, 2, 31)
                    headerProps.BackgroundTransparency = 0.35
                    headerProps.BorderSizePixel = 0
                    headerProps.Text = "  " .. title
                    headerProps.TextXAlignment = Enum.TextXAlignment.Left
                    headerProps.TextTruncate = Enum.TextTruncate.AtEnd
                    local font = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
                    headerProps.FontFace = font
                    headerProps.TextSize = font
                    headerProps.TextColor3 = Color3.fromRGB(255, 255, 255)
                    headerProps.ZIndex = 12
                    headerProps.LayoutOrder = order
                    local header = create("TextLabel", headerProps, holder)
                    create("UICorner", { CornerRadius = UDim.new(0, 3) }, header)
                    local headerRow = { frame = header }
                    local index = #rows + 1
                    headerRow.key = title:lower()
                    rows[index] = headerRow
                end
                local function addRow(folder, instance, attribute, value)
                    order = order + 1
                    local rowProps = { Name = "Row" }
                    rowProps.Size = (UDim2.new(1, 0, 0, 24))
                    rowProps.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                    rowProps.BackgroundTransparency = 0.55
                    rowProps.BorderSizePixel = 0
                    rowProps.ZIndex = 12
                    rowProps.LayoutOrder = order
                    local row = create("Frame", rowProps, holder)
                    create("UICorner", { CornerRadius = UDim.new(0, 3) }, row)
                    create("TextLabel", {
                        Size = UDim2.new(0.42, -4, 1, 0),
                        Position = UDim2.new(0, 6, 0, 0),
                        BackgroundTransparency = 1,
                        Text = attribute .. " [" .. typeof(value) .. "]",
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
                        TextSize = 12,
                        TextColor3 = Color3.fromRGB(230, 230, 230),
                        ZIndex = 12,
                    }, row)
                    local swatch = nil
                    if typeof(value) == "Color3" then
                        local swatchProps = {
                            Size = UDim2.new(0, 15, 0, 15),
                            AnchorPoint = Vector2.new(0, 0.5),
                            Position = UDim2.new(0.43, 0, 0.5, 0),
                            BackgroundColor3 = value,
                        }
                        local zero = 0
                        swatchProps.BorderSizePixel = zero
                        swatchProps.ZIndex = zero
                        swatch = create("Frame", swatchProps, row)
                        local cornerProps = { CornerRadius = UDim.new(0, 3) }
                        create("UICorner", cornerProps, swatch)
                    end
                    local textBox = "TextBox"
                    local boxProps = {
                        Size = UDim2.new(0.52, -24, 0, 18),
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(0.99, 0, 0.5, 0),
                        BackgroundColor3 = Color3.fromRGB(15, 15, 15),
                        BackgroundTransparency = 0.2,
                        BorderSizePixel = 0,
                    }
                    boxProps.Text = formatValue(value)
                    boxProps.ClearTextOnFocus = false
                    boxProps.TextTruncate = Enum.TextTruncate.AtEnd
                    boxProps.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
                    boxProps.TextSize = 12
                    local color = Color3.fromRGB(255, 255, 255)
                    boxProps.TextColor3 = color
                    boxProps.ZIndex = color
                    local box = create(textBox, boxProps, row)
                    create("UICorner", { CornerRadius = UDim.new(0, 2) }, box)
                    box.FocusLost:Connect(function()
                        local current = instance:GetAttribute(attribute)
                        local parsed = parseValue(box.Text, current)
                        if parsed ~= nil then
                            pcall(function()
                                instance:SetAttribute(attribute, parsed)
                            end)
                            if swatch and typeof(parsed) == "Color3" then
                                swatch.BackgroundColor3 = parsed
                            end
                            box.Text = formatValue(instance:GetAttribute(attribute))
                            if attribute ~= "PaletteVersion" then
                                pcall(function()
                                    folder:SetAttribute("PaletteVersion", (folder:GetAttribute("PaletteVersion") or 0) + 1)
                                end)
                            end
                            return
                        end
                        box.Text = formatValue(instance:GetAttribute(attribute))
                    end)
                    local rowEntry = { frame = row }
                    local index = #rows + 1
                    rowEntry.key = (instance.Name .. " " .. attribute .. " " .. typeof(value)):lower()
                    rows[index] = rowEntry
                end
                refreshCustomSkin = function()
                    for _, child in ipairs(holder:GetChildren()) do
                        if not child:IsA("GuiObject") then
                            continue
                        end
                        child:Destroy()
                    end
                    rows = {}
                    order = 0
                    for _, child in ipairs(localPlayer:GetChildren()) do
                        local folder = child
                        if not folder.Name:find("VFXColor") then
                            continue
                        end
                        local instances = { [1] = folder }
                        for _, child in ipairs(folder:GetChildren()) do
                            instances[#instances + 1] = child
                        end
                        for _, inst in ipairs(instances) do
                            local instance = inst
                            local attributes = instance:GetAttributes()
                            local names = {}
                            for name, attrValue in pairs(attributes) do
                                names[#names + 1] = name
                            end
                            table.sort(names)
                            if not (0 < #names) then
                                continue
                            end
                            local text = instance == folder
                            addHeader(text and folder.Name or folder.Name .. " . " .. instance.Name)
                            for _, attribute in ipairs(names) do
                                addRow(folder, instance, attribute, attributes[attribute])
                            end
                        end
                    end
                    if #rows == 0 then
                        addHeader("No *VFXColor folders found (eat a fruit / equip a skin first)")
                    end
                    applyFilter()
                    task.defer(updateCanvas)
                end
                refreshBtn.MouseButton1Click:Connect(function()
                    refreshCustomSkin()
                end)
                frame.Parent = getGui()
                customSkinFrame = frame
            end
            MiscPage_DragonSkin:Button({ Title = "Custom Skin Mod", Callback = function()
                if not customSkinFrame then
                    buildCustomSkinGui()
                end
                customSkinFrame.Visible = not customSkinFrame.Visible
                if not customSkinFrame.Visible then
                    return
                end
                refreshCustomSkin()
            end })
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (WEST)" })
            MiscPage_DragonSkin:ButtonGroup("Dragon Skins (WEST)", westSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (EAST)" })
            MiscPage_DragonSkin:ButtonGroup("Dragon Skins (EAST)", eastSkins)
            if MiscPage_DragonSkin.ColorPicker then
                MiscPage_DragonSkin:Colorpicker({ Title = "Halo Color", Default = Color3.fromRGB(255, 85, 0), Callback = function(color)
                    GetTool("Blox Fruit").RingColor.Value = color
                end })
                MiscPage_DragonSkin:Colorpicker({ Title = "Eyes Flame Color", Default = Color3.fromRGB(255, 85, 0), Callback = function(color)
                    GetTool("Blox Fruit").EyeFlamesColor.Value = color
                end })
                MiscPage_DragonSkin:Colorpicker({ Title = "Hands Flame Color", Default = Color3.fromRGB(255, 85, 0), Callback = function(color)
                    GetTool("Blox Fruit").HandFlamesColor.Value = color
                end })
            end
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (EAGLE)" })
            MiscPage_DragonSkin:ButtonGroup("Eagle Skins", eagleSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (BOMB)" })
            MiscPage_DragonSkin:ButtonGroup("Bomb Skins", bombSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (TIGER)" })
            MiscPage_DragonSkin:ButtonGroup("Tiger Skins", tigerSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (KITSUNE)" })
            MiscPage_DragonSkin:ButtonGroup("Kitsune Skins", kitsuneSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (YETI)" })
            MiscPage_DragonSkin:ButtonGroup("Yeti Skins", yetiSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (PAIN)" })
            MiscPage_DragonSkin:ButtonGroup("Pain Skins", painSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (LIGHTNING)" })
            MiscPage_DragonSkin:ButtonGroup("Lightning Skins", lightningSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (PORTAL)" })
            MiscPage_DragonSkin:ButtonGroup("Portal Skins", portalSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (DIAMOND)" })
            MiscPage_DragonSkin:ButtonGroup("Diamond Skins", diamondSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (GRAVITY)" })
            MiscPage_DragonSkin:ButtonGroup("Gravity Skins", gravitySkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (GHOST)" })
            MiscPage_DragonSkin:ButtonGroup("Ghost Skins", ghostSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (MAGNET)" })
            MiscPage_DragonSkin:ButtonGroup("Magnet Skins", magnetSkins)
            MiscPage_DragonSkin:Paragraph({ Title = "Mod Skins (BLADE)" })
            MiscPage_DragonSkin:ButtonGroup("Blade Skins", bladeSkins)
        end)
        if _G.lowend_device then
            StarterGui:SetCore("SendNotification", { Title = "Low-end device loading!", Text = "13/19", Icon = "rbxassetid://16276677105" })
            wait(1)
        end
        reg.creationModIcon = "http://www.roblox.com/asset/?id=125710095697689"
    end
    do
        MiscPage_CreationMod = UI.page("MiscPage_CreationMod", "CREATION FRUIT", "Buff your fruit, auto build macro")
        pcall(function()
            FortBuilder = require(ReplicatedStorage.Util.FortBuilder).new(plr)
        end)
        function distanceBuildPart(a, b)
            return (a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2
        end
        function sortPartsByProximity(parts)
            local current = parts[1]
            local ordered = {}
            table.insert(ordered, current)
            local visited = {}
            table.insert(visited, current)
            while true do
                if not (#visited < #parts) then
                    break
                end
                local nearest = nil
                local nearestDistance = nil
                for _, part in ipairs(parts) do
                    if table.find(visited, part) then
                        continue
                    end
                    local distance = distanceBuildPart(current.realPos, part.realPos)
                    if not (not nearestDistance or distance < nearestDistance) then
                        continue
                    end
                    nearest = part
                    nearestDistance = distance
                end
                table.insert(ordered, nearest)
                table.insert(visited, nearest)
                current = nearest
            end
            return ordered
        end
        COPY_OTHERS_BUILD = false
        CHANGE_BUILD_POSITION = false
        BUILD_POS_CHANGE_X = 0
        BUILD_POS_CHANGE_Y = 5
        BUILD_POS_CHANGE_Z = -10
        reg.creationColumn = 1
        local miscPage_CreationMod = MiscPage_CreationMod
                local creationFunctionsButtons = table.create(3)
        local modFruitBuildButton = {
            [1] = "Mod Fruit (Build+)",
            [2] = function()
                local clientFortBuilder = getrenv()._G.ClientFortBuilder
                clientFortBuilder.BUILD_RADIUS = 200
                clientFortBuilder.QUICK_BUILD_AUTO_DELETE_AFTER = 5000
                for _, fn in getgc() do
                    if type(fn) ~= "function" then
                        continue
                    end
                    if getinfo(fn).currentline ~= 863 then
                        continue
                    end
                    if getinfo(fn).name ~= "isPositionOutsideNoBuildZones" then
                        continue
                    end
                    hookfunction(fn, function()
                        return true
                    end)
                end
                window:Nof("Fruit Modded (+Build Radius, Time)!", 1, { [1] = "Ok" }, AlimiGirlPfp())
            end,
        }
        local deleteObjectsButton = {
            [1] = "Delete Objects",
            [2] = function()
                if GetTool("Blox Fruit").FortBuilderActive.Value == false then
                    return window:Nof("Hold F To Enter Build Mode First!", 1, { [1] = "Ok" }, AlimiGirlPfp())
                end
                DOING_FALLING_ACTION = true
                local cframe = plr.Character.PrimaryPart.CFrame
                local fortBuildRequest = ReplicatedStorage:FindFirstChild("FortBuildRequest")
                local count = 0
                for _, fortBuilderPlacedSurface in pairs(workspace.Map.FortBuilderPlacedSurfaces:GetChildren()) do
                    if fortBuilderPlacedSurface:GetAttribute("IsServerPart") ~= true then
                        continue
                    end
                    if fortBuilderPlacedSurface:GetAttribute("FortBuilderPlayerOwnerServer") ~= plr.UserId then
                        continue
                    end
                    count = count + 1
                    if 100 < plr:DistanceFromCharacter(fortBuilderPlacedSurface.Position) then
                        plr.Character.PrimaryPart.CFrame = CFrame.new(fortBuilderPlacedSurface.Position)
                        wait(0.1)
                    end
                    local request = { isQuickBuildMode = false }
                    local remote, fireServer = fortBuildRequest, fortBuildRequest.FireServer
                    request.directionFromNormalId = fortBuilderPlacedSurface:GetAttribute("VoxelDirectionFromNormalId")
                    request.voxelCellCoords = fortBuilderPlacedSurface:GetAttribute("VoxelCellCoordinates")
                    request.deleteModeType = fortBuilderPlacedSurface:GetAttribute("BuildMode")
                    request.buildMode = "Delete"
                    fireServer(remote, request)
                    wait(0.2)
                end
                plr.Character.PrimaryPart.CFrame = cframe
                DOING_FALLING_ACTION = false
                local buttons = { [1] = "Ok" }
                window:Nof("Removed " .. count .. " Objects!", 1, buttons, AlimiGirlPfp())
            end,
        }
        local copyObjectsButton = { [1] = "Copy Objects" }
        copyObjectsButton[2] = function()
            local alphabet = "ytepTsuLdvOaQkRKJqZBYUbHhDwPrGVgEFxocfWmijlznNXISMAC0123456789+/"
            local function encode(data)
                return (data:gsub(".", function(char)
                    local byte = char:byte()
                    local bits = ""
                    for i = 8, 1, -1 do
                        bits = bits .. (byte % 2 ^ i - byte % 2 ^ (i - 1) > 0 and "1" or "0")
                    end
                    return bits
                end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(chunk)
                    if #chunk < 6 then
                        return ""
                    end
                    local index = 0
                    for i = 1, 6 do
                        index = index + (chunk:sub(i, i) == "1" and 2 ^ (6 - i) or 0)
                    end
                    return alphabet:sub(index + 1, index + 1)
                end) .. ({ [1] = "", [2] = "==", [3] = "=" })[#data % 3 + 1]
            end
            local parts = {}
            for _, fortBuilderPlacedSurface in pairs(workspace.Map.FortBuilderPlacedSurfaces:GetChildren()) do
                if fortBuilderPlacedSurface:GetAttribute("IsServerPart") ~= true then
                    continue
                end
                if not COPY_OTHERS_BUILD then
                    if COPY_OTHERS_BUILD ~= false then
                        continue
                    end
                    if fortBuilderPlacedSurface:GetAttribute("FortBuilderPlayerOwnerServer") ~= plr.UserId then
                        continue
                    end
                end
                local corner = FortBuilder.voxelGrid:CellToWorldCorner(fortBuilderPlacedSurface:GetAttribute("VoxelCellCoordinates"))
                local part = { isQuickBuildMode = false }
                part.directionFromNormalId = {
                    fortBuilderPlacedSurface:GetAttribute("VoxelDirectionFromNormalId").X,
                    fortBuilderPlacedSurface:GetAttribute("VoxelDirectionFromNormalId").Y,
                    fortBuilderPlacedSurface:GetAttribute("VoxelDirectionFromNormalId").Z,
                }
                part.voxelCellCoords = {
                    fortBuilderPlacedSurface:GetAttribute("VoxelCellCoordinates").X,
                    fortBuilderPlacedSurface:GetAttribute("VoxelCellCoordinates").Y,
                    fortBuilderPlacedSurface:GetAttribute("VoxelCellCoordinates").Z,
                }
                part.modifierIndex = fortBuilderPlacedSurface:GetAttribute("ModifierIndex")
                part.buildMode = fortBuilderPlacedSurface:GetAttribute("BuildMode")
                part.realPos = { [1] = corner.X, [2] = corner.Y, [3] = corner.Z }
                table.insert(parts, part)
            end
            local sorted = sortPartsByProximity(parts)
            setclipboard(encode((game:GetService("HttpService"):JSONEncode(sorted))))
            window:Nof("Saved Objects Data To Your Clipboard", 1, { [1] = "Ok" }, AlimiGirlPfp())
        end
        creationFunctionsButtons[1] = modFruitBuildButton
        creationFunctionsButtons[2] = deleteObjectsButton
        creationFunctionsButtons[3] = copyObjectsButton
        miscPage_CreationMod:ButtonGroup("Creation Functions", creationFunctionsButtons)
        local function offsetBuild(parts, dx, dy, dz)
            local character = plr.Character
            if not character then
                return parts
            end
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
            if not humanoidRootPart then
                return parts
            end
            local cframe = humanoidRootPart.CFrame
            local y = dy or 0
            local z = dz or 0
            local offset = cframe.VectorToWorldSpace(cframe, Vector3.new(dx or 0, y, z))
            local shift = humanoidRootPart.Position + offset - Vector3.new(parts[1].realPos[1], parts[1].realPos[2], parts[1].realPos[3])
            local moved = {}
            for _, part in ipairs(parts) do
                local pos = Vector3.new(part.realPos[1], part.realPos[2], part.realPos[3]) + shift
                local cell = FortBuilder.voxelGrid:WorldPositionToCell(pos)
                local newPart = {
                    isQuickBuildMode = part.isQuickBuildMode,
                    directionFromNormalId = part.directionFromNormalId,
                }
                newPart.voxelCellCoords = { [1] = cell.X, [2] = cell.Y, [3] = cell.Z }
                newPart.realPos = { [1] = pos.X, [2] = pos.Y, [3] = pos.Z }
                newPart.modifierIndex = part.modifierIndex
                newPart.buildMode = part.buildMode
                table.insert(moved, newPart)
            end
            return moved
        end
        if not isfolder("ProjectNil//Blox Fruit Build Macro") then
            makefolder("ProjectNil//Blox Fruit Build Macro")
        end
        BuildMacroInput = ""
        BuildMacroList = {}
        function BuildMacroRefresh()
            BuildMacroList = {}
            if not isfolder("ProjectNil//Blox Fruit Build Macro") then
                makefolder("ProjectNil//Blox Fruit Build Macro")
            end
            for _, file in pairs(listfiles("ProjectNil//Blox Fruit Build Macro")) do
                table.insert(BuildMacroList, file)
            end
        end
        BuildMacroRefresh()
        SelectedBuildMacroFile = ""
        MiscPage_CreationMod_SelectMacro = MiscPage_CreationMod:Dropdown({ Title = "Select Saved Macro", Values = BuildMacroList, Callback = function(selected)
            if not isfile(selected) then
                local buttons = { [1] = "Ok" }
                window:Nof("no file " .. selected, 1, buttons, AlimiGirlPfp())
            else
                SelectedBuildMacroFile = selected
                BuildMacroInput = readfile(selected)
                local buttons = { [1] = "Ok" }
                window:Nof("Loaded " .. selected, 1, buttons, AlimiGirlPfp())
            end
        end })
        MiscPage_CreationMod:Input({ Title = "Build Macro Input", Callback = function(text)
            BuildMacroInput = text
        end })
        SaveMacroName = ""
        MiscPage_CreationMod:Input({ Title = "Macro Save Name", Callback = function(text)
            SaveMacroName = text
        end })
        local miscPageCreationMod = MiscPage_CreationMod
        local buttonGroup
        reg.creationPage = miscPageCreationMod
        local column = 1
        local runBuildButton = { [1] = "Run Build" }
        runBuildButton[2] = function()
            if GetTool("Blox Fruit").FortBuilderActive.Value == false then
                return window:Nof("Hold F To Enter Build Mode First!", 1, { [1] = "Ok" }, AlimiGirlPfp())
            end
            local alphabet = "ytepTsuLdvOaQkRKJqZBYUbHhDwPrGVgEFxocfWmijlznNXISMAC0123456789+/"
            local fortBuildRequest = ReplicatedStorage:FindFirstChild("FortBuildRequest")
            local json = (function(data)
                data = string.gsub(data, "[^ytepTsuLdvOaQkRKJqZBYUbHhDwPrGVgEFxocfWmijlznNXISMAC0123456789+/=]", "")
                return (data:gsub(".", function(char)
                    if char == "=" then
                        return ""
                    end
                    local index = alphabet:find(char) - 1
                    local bits = ""
                    for i = 6, 1, -1 do
                        bits = bits .. (index % 2 ^ i - index % 2 ^ (i - 1) > 0 and "1" or "0")
                    end
                    return bits
                end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(byteBits)
                    if #byteBits ~= 8 then
                        return ""
                    end
                    local byte = 0
                    for i = 1, 8 do
                        byte = byte + (byteBits:sub(i, i) == "1" and 2 ^ (8 - i) or 0)
                    end
                    return string.char(byte)
                end))
            end)(BuildMacroInput)
            local parts = HttpService:JSONDecode(json)
            if CHANGE_BUILD_POSITION then
                parts = offsetBuild(parts, BUILD_POS_CHANGE_X, BUILD_POS_CHANGE_Y, BUILD_POS_CHANGE_Z)
            end
            window:Nof("Building...", 1, { [1] = "Ok" }, AlimiGirlPfp())
            DOING_FALLING_ACTION = true
            local cframe = plr.Character.PrimaryPart.CFrame
            for _, part in pairs(parts) do
                local vector = Vector3.new(part.realPos[1], part.realPos[2], part.realPos[3])
                if 100 < plr:DistanceFromCharacter(vector) then
                    plr.Character.PrimaryPart.CFrame = CFrame.new(vector)
                    wait(0.1)
                end
                local request = { isQuickBuildMode = false }
                local remote, fireServer = fortBuildRequest, fortBuildRequest.FireServer
                request.directionFromNormalId = Vector3.new(part.directionFromNormalId[1], part.directionFromNormalId[2], part.directionFromNormalId[3])
                request.voxelCellCoords = Vector3.new(part.voxelCellCoords[1], part.voxelCellCoords[2], part.voxelCellCoords[3])
                request.modifierIndex = part.modifierIndex
                request.buildMode = part.buildMode
                fireServer(remote, request)
                wait(0.2)
            end
            plr.Character.PrimaryPart.CFrame = cframe
            DOING_FALLING_ACTION = false
            window:Nof("Done!", 1, { [1] = "Ok" }, AlimiGirlPfp())
        end
        reg.runBuildQButton = { [1] = "Run Build [Q+]" }
        reg.runBuildQButton[2] = function()
            if GetTool("Blox Fruit").FortBuilderActive.Value == false then
                return window:Nof("Hold F To Enter Build Mode First!", 1, { [1] = "Ok" }, AlimiGirlPfp())
            end
            local alphabet = "ytepTsuLdvOaQkRKJqZBYUbHhDwPrGVgEFxocfWmijlznNXISMAC0123456789+/"
            local fortBuildRequest = ReplicatedStorage:FindFirstChild("FortBuildRequest")
            local json = (function(data)
                data = string.gsub(data, "[^ytepTsuLdvOaQkRKJqZBYUbHhDwPrGVgEFxocfWmijlznNXISMAC0123456789+/=]", "")
                return (data:gsub(".", function(char)
                    if char == "=" then
                        return ""
                    end
                    local index = alphabet:find(char) - 1
                    local bits = ""
                    for i = 6, 1, -1 do
                        bits = bits .. (index % 2 ^ i - index % 2 ^ (i - 1) > 0 and "1" or "0")
                    end
                    return bits
                end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(byteBits)
                    if #byteBits ~= 8 then
                        return ""
                    end
                    local byte = 0
                    for i = 1, 8 do
                        byte = byte + (byteBits:sub(i, i) == "1" and 2 ^ (8 - i) or 0)
                    end
                    return string.char(byte)
                end))
            end)(BuildMacroInput)
            local parts = HttpService:JSONDecode(json)
            if CHANGE_BUILD_POSITION then
                parts = offsetBuild(parts, BUILD_POS_CHANGE_X, BUILD_POS_CHANGE_Y, BUILD_POS_CHANGE_Z)
            end
            window:Nof("Building...", 1, { [1] = "Ok" }, AlimiGirlPfp())
            DOING_FALLING_ACTION = true
            local cframe = plr.Character.PrimaryPart.CFrame
            for _, part in pairs(parts) do
                local vector = Vector3.new(part.realPos[1], part.realPos[2], part.realPos[3])
                if 100 < plr:DistanceFromCharacter(vector) then
                    plr.Character.PrimaryPart.CFrame = CFrame.new(vector)
                    wait(0.1)
                end
                local request = { isQuickBuildMode = true }
                local remote, fireServer = fortBuildRequest, fortBuildRequest.FireServer
                request.directionFromNormalId = Vector3.new(part.directionFromNormalId[1], part.directionFromNormalId[2], part.directionFromNormalId[3])
                request.voxelCellCoords = Vector3.new(part.voxelCellCoords[1], part.voxelCellCoords[2], part.voxelCellCoords[3])
                request.modifierIndex = part.modifierIndex
                request.buildMode = part.buildMode
                fireServer(remote, request)
                wait(0.2)
            end
            plr.Character.PrimaryPart.CFrame = cframe
            DOING_FALLING_ACTION = false
            window:Nof("Done!", 1, { [1] = "Ok" }, AlimiGirlPfp())
        end
        local refreshMacroButton = { [1] = "Refresh Macro" }
        refreshMacroButton[2] = function()
            BuildMacroRefresh()
            MiscPage_CreationMod_SelectMacro:Refresh(BuildMacroList)
        end
        local saveMacroButton = { [1] = "Save Macro" }
        saveMacroButton[2] = function()
            BuildMacroRefresh()
            local fileName = "SavedBuild" .. getTableLength(BuildMacroList) .. ".txt"
            if SaveMacroName ~= "" then
                fileName = SaveMacroName .. ".txt"
            end
            writefile("ProjectNil//Blox Fruit Build Macro//" .. fileName, BuildMacroInput)
            BuildMacroRefresh()
            MiscPage_CreationMod_SelectMacro:Refresh(BuildMacroList)
            local list2 = { [1] = "Ok" }
            return window:Nof("Saved macro to " .. fileName, 1, list2, AlimiGirlPfp())
        end
        local deleteMacroButton = { [1] = "Delete Macro" }
        deleteMacroButton[2] = function()
            if isfile(SelectedBuildMacroFile) then
                delfile(SelectedBuildMacroFile)
                local text = SelectedBuildMacroFile .. " removed"
                window:Nof(text, 1, { [1] = "Ok" }, AlimiGirlPfp())
            end
            BuildMacroRefresh()
            MiscPage_CreationMod_SelectMacro:Refresh(BuildMacroList)
        end
        reg.creationPage:ButtonGroup("Macro Functions", { runBuildButton, reg.runBuildQButton, refreshMacroButton, saveMacroButton, deleteMacroButton })
        MiscPage_CreationMod:Toggle({ Title = "Copy Other Creation Builds", Value = COPY_OTHERS_BUILD, Callback = function(enabled)
            COPY_OTHERS_BUILD = enabled
        end })
        MiscPage_CreationMod:Toggle({ Title = "Change Build Position", Value = CHANGE_BUILD_POSITION, Callback = function(enabled)
            CHANGE_BUILD_POSITION = enabled
        end })
        reg.visualButtons = nil
        MiscPage_CreationMod:Slider({ Title = "Change Build Pos X", Step = 1, Value = { -600, 600, BUILD_POS_CHANGE_X }, Callback = function(value)
            BUILD_POS_CHANGE_X = value
        end })
        MiscPage_CreationMod:Slider({ Title = "Change Build Pos Y", Step = 1, Value = { -600, 600, BUILD_POS_CHANGE_Y }, Callback = function(value)
            BUILD_POS_CHANGE_Y = value
        end })
        MiscPage_CreationMod:Slider({ Title = "Change Build Pos Z", Step = 1, Value = { -600, 600, BUILD_POS_CHANGE_Z }, Callback = function(value)
            BUILD_POS_CHANGE_Z = value
        end })
    end
    do
        MiscPage_ControlMod = UI.page("MiscPage_ControlMod", "CONTROL FRUIT", "Buff your fruit, op features")
        MiscPage_ControlMod:Toggle({ Title = "Auto Tp Room", Value = CURRENT_SCRIPT_DATA.AutoReopenControl, Callback = function(enabled)
            CURRENT_SCRIPT_DATA.AutoReopenControl = enabled
        end, Flag = "AutoReopenControl", Key = "AutoReopenControl" })
        MiscPage_ControlMod:Toggle({ Title = "Op Gamma Blade", Value = CURRENT_SCRIPT_DATA.OpGammaBlade, Callback = function(enabled)
            CURRENT_SCRIPT_DATA.OpGammaBlade = enabled
        end, Flag = "OpGammaBlade", Key = "OpGammaBlade" })
        reg.miscPageControlMod = MiscPage_ControlMod
        reg.miscPageControlMod:Button({ Title = "Control M1 No CD", Callback = function()
            local connections, start = getconnections(toolFruit.Activated)
            local cooldownState = nil
            for _, connection in next, connections, start do
                if getinfo(connection.Function).currentline ~= 1499 then
                    continue
                end
                cooldownState = getupvalues(connection.Function)[2]
            end
            if not cooldownState then
                return window:Nof("equipt fruit and click and retry", 2, { [1] = "Ok" }, AlimiGirlPfp())
            end
            window:Nof("ok", 2, { [1] = "Ok" }, AlimiGirlPfp())
            while true do
                if not wait() then
                    break
                end
                setupvalue(cooldownState, 6, 0)
            end
        end })
        MiscPage_TittlesMod = UI.page("MiscPage_TittlesMod", "TITLES MOD", "Only you can see it but still cool")
        reg.wydFormButton = nil
        MiscPage_TittlesMod:Button({ Title = "Unlock All Titles", Callback = function(...)
            reg.wydFormButton = 749754156
            if title_fetch_data then
                return
            end
            local tables = (function(html)
                local bodies = {}
                local pos = 1
                while true do
                    local titlesTable = html:find("<table[^>]*data%-tpt%-id=\"1\"", pos)
                    local colorsTable = html:find("<table[^>]*data%-tpt%-id=\"2\"", pos)
                    local sortableTable = html:find("<table class=\"sortable article%-table\"", pos)
                    local colorsPos = colorsTable or math.huge
                    local sortablePos = sortableTable or math.huge
                    local tableStart = math.min(titlesTable or math.huge, colorsPos, sortablePos)
                    if tableStart == math.huge then
                        break
                    end
                    local bodyStart, bodyOpenEnd = html:find("<tbody[^>]*>", tableStart)
                    local bodyEnd = html:find("</tbody>", bodyOpenEnd)
                    if not bodyStart or not bodyEnd then
                        pos = tableStart + 1
                        continue
                    end
                    table.insert(bodies, html:sub(bodyStart, bodyEnd + 7))
                    pos = bodyEnd + 8
                end
                return bodies
            end)((game:HttpGet("https://blox-fruits.fandom.com/wiki/Titles")))
            local titleData = { Titles = {}, Colors = {}, Unobtainable = {} }
            titleData.Custom = {
                { "Project Nil", "Project Nil user.", Color3.new(1, 0, 0) },
            }
            title_fetch_data = titleData
            local count = #tables
            local function hexToRgb(hex)
                if not hex then
                    return { R = 255, G = 255, B = 255 }
                end
                hex = hex:gsub("#", "")
                if #hex ~= 3 then
                    if #hex ~= 6 then
                        if hex ~= "000" then
                            return { R = 255, G = 255, B = 255 }
                        end
                        return { R = 0, G = 0, B = 0 }
                    end
                    local r = tonumber("0x" .. hex:sub(1, 2))
                    local g = tonumber("0x" .. hex:sub(3, 4))
                    local number = tonumber("0x" .. hex:sub(5, 6))
                    if not (not r or not g or not number) then
                        return { R = r, G = g, B = number }
                    end
                    return { R = 255, G = 255, B = 255 }
                end
                local r = tonumber("0x" .. hex:sub(1, 1) .. hex:sub(1, 1))
                local g = tonumber("0x" .. hex:sub(2, 2) .. hex:sub(2, 2))
                local number = tonumber("0x" .. hex:sub(3, 3) .. hex:sub(3, 3))
                if not r or not g or not number then
                    return { R = 255, G = 255, B = 255 }
                end
                return { R = r, G = g, B = number }
            end
            local function trim(text)
                return text:match("^%s*(.-)%s*$")
            end
            local skip = false
            if not (0 < count) then
                warn("Could not find any table body content")
                skip = true
            end
            if not skip then
                for tableIndex, body in ipairs(tables) do
                    local kind = tableIndex
                    for row, extra in body:gmatch("<tr>(.-)</tr>") do
                        local color = { R = 255, G = 255, B = 255 }
                        local column = 1
                        local target = kind == 1 and title_fetch_data.Titles or kind == 2 and title_fetch_data.Colors or kind == 3 and title_fetch_data.Unobtainable
                        local cells = {}
                        for cell, extra in row:gmatch("<td[^>]*>(.-)</td>") do
                            local matched = cell:match("color:%s*#([%x]+)")
                            local text = trim(cell:gsub("<[^>]+>", ""):gsub("&nbsp;", " "))
                            if matched then
                                color = hexToRgb(matched)
                            end
                            if text == "" then
                                continue
                            end
                            if kind == 1 then
                                cells[column] = text
                                if column == 2 then
                                    cells[4] = Color3.fromRGB(color.R, color.G, color.B)
                                end
                                column = column + 1
                                continue
                            end
                            if kind == 2 then
                                cells[column] = text
                                if column == 1 then
                                    cells[3] = Color3.fromRGB(color.R, color.G, color.B)
                                end
                                column = column + 1
                                continue
                            end
                            if kind ~= 3 then
                                continue
                            end
                            cells[column] = text
                            if column == 1 then
                                cells[3] = Color3.fromRGB(color.R, color.G, color.B)
                            end
                            column = column + 1
                        end
                        if not (0 < #cells) then
                            continue
                        end
                        table.insert(target, cells)
                    end
                end
            end
            local selectedTitle = ""
            local selectedColor = Color3.fromRGB(255, 255, 255)
            plr.PlayerGui.TitlesMenu.Open:Fire()
            wait(1)
            local function showTitles()
                local scratch
                plr.PlayerGui.TitlesMenu.ROOT.Frame.content.filters.left.numberUnlocked.Text = #title_fetch_data.Titles + #title_fetch_data.Unobtainable .. "/" .. #title_fetch_data.Titles .. " Unlocked"
                local buttonTemplate = nil
                local rowTemplate = nil
                for _, child in pairs(plr.PlayerGui.TitlesMenu.ROOT.Frame.content.scrollingFrame:GetChildren()) do
                    if not child:FindFirstChild("equipButton") then
                        continue
                    end
                    if child:FindFirstChild("artwork") then
                        continue
                    end
                    buttonTemplate = child.equipButton:Clone()
                    rowTemplate = child:Clone()
                    break
                end
                for _, child in pairs(plr.PlayerGui.TitlesMenu.ROOT.Frame.content.scrollingFrame:GetChildren()) do
                    local entry = child
                    if not entry:FindFirstChild("lockedImage") then
                        continue
                    end
                    if entry:FindFirstChild("equipButton") then
                        continue
                    end
                    entry.lockedImage:Destroy()
                    entry.titleName.Text = entry.titleName.Text:gsub("%(LOCKED%)", entry.Name)
                    if entry:FindFirstChild("artwork") then
                        entry.artwork.ImageColor3 = Color3.fromRGB(255, 255, 255)
                    end
                    local titleColor = Color3.fromRGB(255, 255, 255)
                    local description = "failed to fetch description"
                    for _, title in pairs(title_fetch_data.Titles) do
                        if not entry.Name:lower():find(title[1]:lower()) then
                            continue
                        end
                        titleColor = title[4]
                        description = title[3]
                        break
                    end
                    for _, title in pairs(title_fetch_data.Unobtainable) do
                        if not entry.Name:lower():find(title[1]:lower()) then
                            continue
                        end
                        titleColor = title[3]
                        description = title[2]
                        break
                    end
                    entry.hint.Text = description
                    entry.titleName.TextColor3 = titleColor
                    local clone = buttonTemplate:Clone()
                    clone.Name = "equipButton"
                    clone.Visible = true
                    clone.Parent = entry
                    clone.MouseButton1Click:Connect(function()
                        selectedTitle = entry.Name
                        selectedColor = titleColor
                        plr:SetAttribute("ChatTagText", entry.Name)
                        plr:SetAttribute("ChatTagTextColor", titleColor)
                        NotificationModule.Display(NotificationModule.new("Title changed to <" .. entry.Name .. "> ."))
                    end)
                    TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage("[New Title Unlocked: " .. entry.Name .. "]")
                    local chatMessage = { Text = "[New Title Unlocked: " .. entry.Name .. "]" }
                    chatMessage.Color = Color3.new(1, 0, 0)
                    game.StarterGui:SetCore("ChatMakeSystemMessage", chatMessage)
                end
                scratch = title_fetch_data
                scratch = scratch.Titles
                local count = #title_fetch_data.Titles
                for index, title in pairs(scratch) do
                    scratch = index
                    local row = rowTemplate:Clone()
                    row.Name = title[2]
                    count = count + 1
                    row.titleName.Text = "#" .. count .. " - " .. title[2]
                    row.titleName.TextColor3 = title[4]
                    row.hint.Text = title[3]
                    row.Parent = plr.PlayerGui.TitlesMenu.ROOT.Frame.content.scrollingFrame
                    row.equipButton.MouseButton1Click:Connect(function()
                        selectedTitle = title[1]
                        selectedColor = title[4]
                        plr:SetAttribute("ChatTagText", title[2])
                        plr:SetAttribute("ChatTagTextColor", title[4])
                        NotificationModule.Display(NotificationModule.new("Title changed to <" .. title[2] .. "> ."))
                    end)
                    TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage("[New Title Unlocked: " .. title[2] .. "]")
                    local chatMessage = { Text = "[New Title Unlocked: " .. title[2] .. "]" }
                    chatMessage.Color = Color3.new(1, 0, 0)
                    game.StarterGui:SetCore("ChatMakeSystemMessage", chatMessage)
                end
                scratch = title_fetch_data
                scratch = scratch.Unobtainable
                for index, title in pairs(scratch) do
                    scratch = index
                    count = count + 1
                    local row = rowTemplate:Clone()
                    row.Name = title[1]
                    row.titleName.Text = "#" .. count .. " - " .. title[1]
                    row.titleName.TextColor3 = title[3]
                    row.hint.Text = title[2]
                    row.Parent = plr.PlayerGui.TitlesMenu.ROOT.Frame.content.scrollingFrame
                    row.equipButton.MouseButton1Click:Connect(function()
                        selectedTitle = title[1]
                        selectedColor = title[3]
                        plr:SetAttribute("ChatTagText", title[1])
                        plr:SetAttribute("ChatTagTextColor", nil)
                        NotificationModule.Display(NotificationModule.new("Title changed to <" .. title[1] .. "> ."))
                    end)
                    TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage("[New Title Unlocked: " .. title[1] .. "]")
                    local chatMessage = { Text = "[New Title Unlocked: " .. title[1] .. "]" }
                    chatMessage.Color = Color3.new(1, 0, 0)
                    game.StarterGui:SetCore("ChatMakeSystemMessage", chatMessage)
                end
                scratch = nil
                for _, title in pairs(title_fetch_data.Custom) do
                    local row = rowTemplate:Clone()
                    row.Name = title[1]
                    count = count + 1
                    row.titleName.Text = "#" .. count .. " - " .. title[1]
                    row.titleName.TextColor3 = title[3]
                    row.hint.Text = title[2]
                    row.Parent = plr.PlayerGui.TitlesMenu.ROOT.Frame.content.scrollingFrame
                    row.equipButton.MouseButton1Click:Connect(function()
                        local titleText = title[1]
                        selectedTitle = titleText
                        selectedColor = titleText
                        local titleText = title[1]
                        plr:SetAttribute("ChatTagText", titleText)
                        plr:SetAttribute("ChatTagTextColor", titleText)
                        NotificationModule.Display(NotificationModule.new("Title changed to <" .. title[1] .. "> ."))
                    end)
                    TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage("[New Title Unlocked: " .. title[1] .. "]")
                    local chatMessage = { Text = "[New Title Unlocked: " .. title[1] .. "]" }
                    chatMessage.Color = Color3.new(1, 0, 0)
                    game.StarterGui:SetCore("ChatMakeSystemMessage", chatMessage)
                end
            end
            plr.PlayerGui.TitlesMenu.ROOT.ChildAdded:Connect(function(_)
                wait(1)
                showTitles()
            end)
            if plr.PlayerGui.TitlesMenu.ROOT:FindFirstChild("Frame") then
                showTitles()
            end
            window:Nof("Unlocked All Titles!", 1, { [1] = "Ok" }, AlimiGirlPfp())
        end })
        MiscPage_TittlesMod:Paragraph({ Title = "Note", Desc = "Press Button Above Before Add A Custom Title" })
        MiscPage_TittlesMod:Input({ Title = "Custom Title Name", Callback = function(text)
            CustomTitleName = text
        end })
        MiscPage_TittlesMod:Input({ Title = "Custom Title Desc", Callback = function(text)
            CustomTitleDesc = text
        end })
        if MiscPage_TittlesMod.ColorPicker then
            MiscPage_TittlesMod:Colorpicker({ Title = "Custom Title Color", Default = Color3.fromRGB(255, 85, 0), Callback = function(color)
                CustomTitleColor = color
            end })
        end
        MiscPage_TittlesMod:Button({ Title = "Add Custom Title", Callback = function()
            if title_fetch_data then
                table.insert(title_fetch_data.Custom, { [1] = CustomTitleName, [2] = CustomTitleDesc, [3] = CustomTitleColor })
                window:Nof("Added New Custom Title!", 1, { [1] = "Ok" }, AlimiGirlPfp())
            end
        end })
        reg.auraPageIcon = "rbxassetid://82088708978843"
        reg.auraPageEnabled = false
    end
    do
        MiscPage_AURAMOD = UI.page("MiscPage_AURAMOD", "AURA MOD", "Only you can see it but still cool")
        pcall(function()
            local module = require(ReplicatedStorage.Controllers.ModificationController)
            local itemConfig = require(ReplicatedStorage.ItemConfig)
            local appearance = require(ReplicatedStorage.Definitions.Skin.Appearance)
            local function auraColorFor(itemId)
                local ok, matched = pcall(function()
                    return appearance.match(itemId)
                end)
                if not ok or not matched then
                    return nil
                end
                local value = matched.asNullable and matched:asNullable() or matched.unwrap and matched:unwrap()
                if type(value) ~= "table" then
                    return
                end
                if value.Type ~= "ColorSet" then
                    return
                elseif not value.Color3 then
                    return
                else
                    return { main = value.Color3, fade = value.FadeColor3 }
                end
            end
            local auraButtons = {}
            for _, item in pairs(itemConfig.dumpItems()) do
                if type(item) ~= "table" then
                    continue
                end
                if not item.Skin then
                    continue
                end
                if item.Skin.Type ~= "Aura" then
                    continue
                end
                if not item.Index then
                    continue
                end
                local itemId = item.Index.ItemId
                local auraButton = { [1] = tostring(item.Display and item.Display.Name or item.Index.StorageKey) }
                auraButton[2] = function()
                    pcall(function()
                        module:SetEquipAsync(itemId, true)
                    end)
                    getgenv().HOHO_AURA_COLOR = auraColorFor(itemId)
                    getgenv().HOHO_AURA_TO_WEAPON = true
                    if getgenv().HOHO_startFxLoop then
                        getgenv().HOHO_startFxLoop()
                    end
                end
                table.insert(auraButtons, auraButton)
            end
            table.sort(auraButtons, function(a, b)
                return a[1] < b[1]
            end)
            local noneResetButton = { [1] = "None (Reset)" }
            noneResetButton[2] = function()
                getgenv().HOHO_AURA_COLOR = nil
                getgenv().HOHO_AURA_TO_WEAPON = false
            end
            table.insert(auraButtons, 1, noneResetButton)
            MiscPage_AURAMOD:Paragraph({ Title = "Mod Skins (AURA)" })
            MiscPage_AURAMOD:ButtonGroup("Aura Skins", auraButtons)
        end)
        pcall(function()
            local auraAssets = ReplicatedStorage.FX and ReplicatedStorage.FX:FindFirstChild("AuraAssets")
            if not auraAssets then
                return
            end
            local skipped = { Base = true, CharacterTemplate = true }
            local pairsFn = pairs
            local function isWeapon(tool)
                return tool:IsA("Tool") and (tool.ToolTip == "Sword" or tool.ToolTip == "Melee" or tool.ToolTip == "Gun")
            end
            local function getWeapon()
                local character = plr.Character
                local equipped = character and character:FindFirstChildOfClass("Tool")
                if equipped then
                    return equipped
                end
                for _, child in pairs(plr.Backpack:GetChildren()) do
                    if not isWeapon(child) then
                        continue
                    end
                    return child
                end
            end
            local function setEnchant(enchant)
                local character = plr.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local weapon = getWeapon()
                if not humanoid or not weapon then
                    return
                end
                weapon:SetAttribute("Enchant", enchant)
                humanoid:UnequipTools()
                task.wait(0.4)
                humanoid:EquipTool(weapon)
            end
            local enchantButtons = {}
            for _, asset in pairsFn(auraAssets:GetChildren()) do
                if skipped[asset.Name] then
                    continue
                end
                local name = asset.Name
                local enchantButton = { [1] = name }
                enchantButton[2] = function()
                    getgenv().HOHO_ENCHANT = name
                    if getgenv().HOHO_startFxLoop then
                        getgenv().HOHO_startFxLoop()
                    end
                    setEnchant(name)
                end
                table.insert(enchantButtons, enchantButton)
            end
            table.sort(enchantButtons, function(a, b)
                return a[1] < b[1]
            end)
            local position = 1
            local noneResetButton = { [1] = "None (Reset)" }
            noneResetButton[2] = function()
                getgenv().HOHO_ENCHANT = nil
                setEnchant(nil)
            end
            table.insert(enchantButtons, position, noneResetButton)
            MiscPage_AURAMOD:Paragraph({ Title = "Mod Enchant Effect" })
            MiscPage_AURAMOD:ButtonGroup("Enchant Effect", enchantButtons)
        end)
        getgenv().HOHO_FX_LOOP_ON = getgenv().HOHO_FX_LOOP_ON or false
        getgenv().HOHO_startFxLoop = function(...)
            if getgenv().HOHO_FX_LOOP_ON then
                return
            end
            getgenv().HOHO_FX_LOOP_ON = true
            spawn(function()
                local color = Color3.new(0, 0, 0)
                local function inAura(inst, root)
                    local node = inst.Parent
                    while true do
                        if not node or node == root then
                            return false
                        end
                        if node.Name:find("Aura") then
                            break
                        end
                        node = node.Parent
                    end
                    return true
                end
                local function isWeapon(tool)
                    return tool:IsA("Tool") and (tool.ToolTip == "Sword" or tool.ToolTip == "Melee" or tool.ToolTip == "Gun")
                end
                local function applyAuraColor()
                    local character = plr.Character
                    if not character then
                        return
                    end
                    local hoho_aura_color = getgenv().HOHO_AURA_COLOR
                    local main = nil
                    local busoColor = nil
                    if not hoho_aura_color then
                        for _, descendant in pairs(character:GetDescendants()) do
                            if not descendant:IsA("BasePart") then
                                continue
                            end
                            if not main and descendant.Name:find("_BusoLayer2") then
                                main = descendant.Color
                            end
                            if not busoColor and descendant.Name:find("_BusoLayer1") then
                                busoColor = descendant.Color
                            end
                            if not (not main or not busoColor) then
                                break
                            end
                        end
                    else
                        main = hoho_aura_color.main
                        busoColor = hoho_aura_color.fade or main:Lerp(color, 0.76)
                    end
                    if not main then
                        return
                    end
                    for _, model in pairs({ [1] = character, [2] = character:FindFirstChildOfClass("Tool") }) do
                        if not model then
                            continue
                        end
                        for _, descendant in pairs(model:GetDescendants()) do
                            if not descendant:IsA("BasePart") then
                                continue
                            end
                            if descendant.Name:find("BusoLayer2") then
                                descendant.Color = main
                            end
                            if not busoColor then
                                continue
                            end
                            if not descendant.Name:find("BusoLayer1") then
                                continue
                            end
                            descendant.Color = busoColor
                        end
                    end
                    local equippedWeapon = character:FindFirstChild("EquippedWeapon")
                    if equippedWeapon then
                        local colorSeq = ColorSequence.new(main)
                        local parent = equippedWeapon.Parent
                        local hasEnchant = getgenv().HOHO_ENCHANT ~= nil
                        for _, descendant in pairs(equippedWeapon:GetDescendants()) do
                            if descendant:IsA("Trail") then
                                descendant.Color = colorSeq
                                continue
                            end
                            if descendant:IsA("BasePart") and descendant.Name:find("Aura") then
                                if hasEnchant then
                                    continue
                                end
                                descendant.Color = main
                                continue
                            end
                            if descendant:IsA("Highlight") and descendant.Name:find("Aura") then
                                descendant.FillColor = main
                                descendant.OutlineColor = main
                                descendant.FillTransparency = 1
                                descendant.OutlineTransparency = 0
                                descendant.Enabled = true
                                continue
                            end
                            if not descendant:IsA("ParticleEmitter") then
                                if not descendant:IsA("Beam") then
                                    continue
                                else
                                    if not inAura(descendant, parent) or hasEnchant then
                                        continue
                                    end
                                    descendant.Color = colorSeq
                                    continue
                                end
                            end
                            if not inAura(descendant, parent) or hasEnchant then
                                continue
                            end
                            descendant.Color = colorSeq
                        end
                    end
                end
                local function applyEnchant()
                    local hoho_enchant = getgenv().HOHO_ENCHANT
                    if not hoho_enchant then
                        return
                    end
                    local character = plr.Character
                    if not character then
                        return
                    end
                    local tool = character:FindFirstChildOfClass("Tool")
                    if tool and isWeapon(tool) and tool:GetAttribute("Enchant") ~= hoho_enchant then
                        tool:SetAttribute("Enchant", hoho_enchant)
                    end
                    for _, child in pairs(plr.Backpack:GetChildren()) do
                        if not isWeapon(child) then
                            continue
                        end
                        if child:GetAttribute("Enchant") == hoho_enchant then
                            continue
                        end
                        child:SetAttribute("Enchant", hoho_enchant)
                    end
                end
                while true do
                    if not task.wait(0.3) then
                        return
                    end
                    if not getgenv().HOHO_AURA_COLOR and not getgenv().HOHO_AURA_TO_WEAPON then
                        pcall(applyEnchant)
                        continue
                    end
                    pcall(applyAuraColor)
                    pcall(applyEnchant)
                end
            end)
        end
        reg.settingPageIcon = "http://www.roblox.com/asset/?id=6031280882"
