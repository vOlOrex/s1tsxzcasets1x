local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local plr = Players.LocalPlayer

-- إزالة الواجهة القديمة إذا كانت موجودة
if CoreGui:FindFirstChild("RainFruitsUI") then
    CoreGui.RainFruitsUI:Destroy()
end

-- إنشاء الواجهة الرئيسية
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RainFruitsUI"
ScreenGui.Parent = CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BackgroundTransparency = 0.1
MainFrame.Position = UDim2.new(0.4, 0, 0.35, 0)
MainFrame.Size = UDim2.new(0, 220, 0, 145)
MainFrame.Active = true
MainFrame.Draggable = true

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = MainFrame

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(231, 54, 54)
Stroke.Thickness = 2
Stroke.Parent = MainFrame

-- العنوان
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Font = Enum.Font.GothamBold
Title.Text = "RAIN FRUITS [CLIENT]"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14

-- زر إغلاق الواجهة
local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = MainFrame
CloseBtn.BackgroundTransparency = 1
CloseBtn.Position = UDim2.new(1, -30, 0, 0)
CloseBtn.Size = UDim2.new(0, 30, 0, 35)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(231, 54, 54)
CloseBtn.TextSize = 14
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- زر إسقاط الفواكه
local RainBtn = Instance.new("TextButton")
RainBtn.Parent = MainFrame
RainBtn.BackgroundColor3 = Color3.fromRGB(231, 54, 54)
RainBtn.Position = UDim2.new(0.1, 0, 0.32, 0)
RainBtn.Size = UDim2.new(0.8, 0, 0, 38)
RainBtn.Font = Enum.Font.GothamBold
RainBtn.Text = "Drop Rain Fruits"
RainBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RainBtn.TextSize = 14

local RainCorner = Instance.new("UICorner")
RainCorner.CornerRadius = UDim.new(0, 6)
RainCorner.Parent = RainBtn

-- زر مسح الفواكه الوهمية
local ClearBtn = Instance.new("TextButton")
ClearBtn.Parent = MainFrame
ClearBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ClearBtn.Position = UDim2.new(0.1, 0, 0.65, 0)
ClearBtn.Size = UDim2.new(0.8, 0, 0, 34)
ClearBtn.Font = Enum.Font.Gotham
ClearBtn.Text = "Clear Spawned Fruits"
ClearBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
ClearBtn.TextSize = 13

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 6)
ClearCorner.Parent = ClearBtn

-- مجلد لتنظيم الفواكه المسقطة
local FolderName = "ClientRainFruits"

RainBtn.MouseButton1Click:Connect(function()
    pcall(function()
        local char = plr.Character
        if not char or not char.PrimaryPart then return end

        local container = workspace:FindFirstChild(FolderName)
        if not container then
            container = Instance.new("Folder")
            container.Name = FolderName
            container.Parent = workspace
        end

        local objects = game:GetObjects("rbxassetid://14759368201")[1]
        for _, v in pairs(objects:GetChildren()) do
            v.Parent = container
            v:MoveTo(char.PrimaryPart.Position + Vector3.new(math.random(-50, 50), 100, math.random(-50, 50)))

            if v:FindFirstChild("Fruit") and v.Fruit:FindFirstChild("AnimationController") then
                local idle = v.Fruit:FindFirstChild("Idle")
                if idle then
                    v.Fruit.AnimationController:LoadAnimation(idle):Play()
                end
            end

            if v:FindFirstChild("Handle") then
                v.Handle.Touched:Connect(function(otherPart)
                    if otherPart.Parent == char then
                        v:SetAttribute("FakeFruit", true)
                        v.Parent = plr.Backpack
                        if char:FindFirstChild("Humanoid") then
                            char.Humanoid:EquipTool(v)
                        end
                    end
                end)
            end
        end
    end)
end)

ClearBtn.MouseButton1Click:Connect(function()
    pcall(function()
        if workspace:FindFirstChild(FolderName) then
            workspace[FolderName]:Destroy()
        end
        for _, item in pairs(plr.Backpack:GetChildren()) do
            if item:GetAttribute("FakeFruit") then
                item:Destroy()
            end
        end
        if plr.Character then
            for _, item in pairs(plr.Character:GetChildren()) do
                if item:GetAttribute("FakeFruit") then
                    item:Destroy()
                end
            end
        end
    end)
end)
