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
                            local slotIndex = selectedSlot
                            local function notify(message)
                                window:Nof(message, 3, { [1] = "Ok" }, AlimiGirlPfp())
                            end

                            -- real inventory: getInventoryIngame() reads the unhooked functions, so x9999 doesn't count
                            local owned = getInventoryIngame()
                            if #owned == 0 then
                                return notify("Could not read your inventory, nothing was sent")
                            end
                            local isOwned = false
                            for _, entry in ipairs(owned) do
                                if entry.Id == item.ItemId or entry.Name == item.Name then
                                    isOwned = true
                                    break
                                end
                            end
                            if not isOwned then
                                return notify("You don't own " .. item.Name .. ", it can't be saved")
                            end

                            local ok, result, extra = pcall(function()
                                return game:GetService("ReplicatedStorage")
                                    :WaitForChild("Remotes")
                                    :WaitForChild("UpdatePlayerProfileValue")
                                    :InvokeServer("Showcase", slotIndex, item.ItemId)
                            end)
                            print("[Showcase]", slotIndex, item.Name, "ok:", ok, "reply:", result, extra)
                            if not ok or result == false then
                                return notify("Update failed: " .. tostring(extra or result))
                            end

                            showcase[slotIndex] = item
                            local slot = slotsFrame:FindFirstChild("Slot" .. slotIndex)
                            if slot then
                                setItemIcon(slot, item.Name)
                                slot.ItemLabel.Text = item.Name
                            end
                            itemSelectFrame.Visible = false
                            notify("Sent: " .. item.Name .. " (rejoin to confirm it was saved)")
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
