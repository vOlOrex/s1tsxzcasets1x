local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
while not player do
	task.wait(0.1)
	player = Players.LocalPlayer
end

-- Silent runner (executes loadstring without printing anything to console)
local function runSilent(url)
	task.spawn(function()
		pcall(function()
			local body = game:HttpGet(url)
			if type(body) == "string" and #body > 0 then
				local fn = loadstring(body)
				if type(fn) == "function" then
					local env = setmetatable({
						print = function() end,
						warn = function() end,
					}, { __index = getfenv(fn) })
					setfenv(fn, env)
					fn()
				end
			end
		end)
	end)
end

-- Safe UI parent
local uiParent
pcall(function()
	if typeof(gethui) == "function" then
		uiParent = gethui()
	end
end)
if not uiParent then
	pcall(function()
		uiParent = game:GetService("CoreGui")
	end)
end
if not uiParent then
	uiParent = player:WaitForChild("PlayerGui")
end

-- Cleanup any previous instance
pcall(function()
	local old = uiParent:FindFirstChild("RainSpinHub")
	if old then
		old:Destroy()
	end
end)

local THEME = {
	Background = Color3.fromRGB(12, 10, 28),
	Panel = Color3.fromRGB(24, 20, 48),
	Pink = Color3.fromRGB(255, 80, 150),
	Blue = Color3.fromRGB(60, 190, 255),
	Gold = Color3.fromRGB(255, 205, 80),
	Text = Color3.new(1, 1, 1),
}

local function make(class, props, parent)
	local obj = Instance.new(class)
	for key, value in pairs(props) do
		obj[key] = value
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

local function addCorner(parent, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function addStroke(parent, color, thickness)
	return make("UIStroke", { Color = color, Thickness = thickness or 2 }, parent)
end

local function addHover(button, normalSize, hoverSize)
	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Size = hoverSize }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Size = normalSize }):Play()
	end)
end

local function pulseStroke(stroke)
	TweenService:Create(
		stroke,
		TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.7 }
	):Play()
end

-- Screen
local gui = make("ScreenGui", {
	Name = "RainSpinHub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999999,
}, uiParent)
pcall(function()
	if syn and syn.protect_gui then
		syn.protect_gui(gui)
	end
end)
pcall(function()
	if protectgui then
		protectgui(gui)
	end
end)

local dim = make("Frame", {
	Name = "Dim",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.45,
}, gui)

local main = make("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(0, 0),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = THEME.Background,
	ClipsDescendants = true,
}, gui)
addCorner(main, 22)
addStroke(main, THEME.Gold, 2)
make("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(45, 20, 80), THEME.Background),
	Rotation = 90,
}, main)

make("TextLabel", {
	Name = "Title",
	Size = UDim2.new(1, 0, 0, 56),
	Position = UDim2.fromOffset(0, 10),
	BackgroundTransparency = 1,
	Text = "✦ GAME HUB ✦",
	TextColor3 = THEME.Gold,
	Font = Enum.Font.GothamBlack,
	TextSize = 30,
}, main)

local pagesHolder = make("Frame", {
	Name = "Pages",
	Size = UDim2.new(1, -40, 0, 330),
	Position = UDim2.fromOffset(20, 75),
	BackgroundTransparency = 1,
}, main)

-- Menu page
local menuPage = make("Frame", {
	Name = "Menu",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
}, pagesHolder)

local function createCard(icon, title, subtitle, color, position)
	local card = make("TextButton", {
		Size = UDim2.new(0.5, -12, 1, 0),
		Position = position,
		BackgroundColor3 = THEME.Panel,
		AutoButtonColor = false,
		Text = "",
	}, menuPage)
	addCorner(card, 18)
	local stroke = addStroke(card, color, 3)
	pulseStroke(stroke)
	make("UIGradient", {
		Color = ColorSequence.new(color, THEME.Panel),
		Rotation = 45,
		Transparency = NumberSequence.new(0.75, 0.92),
	}, card)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 80),
		Position = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		Text = icon,
		TextSize = 56,
	}, card)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 40),
		Position = UDim2.fromOffset(10, 100),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamBlack,
		TextSize = 26,
	}, card)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 30),
		Position = UDim2.fromOffset(10, 142),
		BackgroundTransparency = 1,
		Text = subtitle,
		TextColor3 = color,
		Font = Enum.Font.GothamMedium,
		TextSize = 16,
	}, card)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 40),
		Position = UDim2.new(0, 10, 1, -50),
		BackgroundTransparency = 1,
		Text = "▶ LOAD SCRIPT",
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
	}, card)
	addHover(card, card.Size, card.Size + UDim2.fromOffset(0, -8))
	return card
end

local rainCard = createCard("🌧️", "RAIN FRUITS", "Launch Rain Fruits script", THEME.Pink, UDim2.fromScale(0, 0))
local spinCard = createCard("🎡", "SPIN PREDICTOR", "Launch Fruit Spin Predictor", THEME.Blue, UDim2.new(0.5, 12, 0, 0))

-- Launch & close hub helper
local launched = false
local toggleConn

local function launchAndClose(url)
	if launched then
		return
	end
	launched = true
	if toggleConn then
		toggleConn:Disconnect()
	end
	TweenService:Create(dim, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
	local closeTw = TweenService:Create(
		main,
		TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.In),
		{ Size = UDim2.fromOffset(0, 0) }
	)
	closeTw:Play()
	closeTw.Completed:Connect(function()
		pcall(function()
			gui:Destroy()
		end)
	end)
	runSilent(url)
end

rainCard.MouseButton1Click:Connect(function()
	launchAndClose("https://pastefy.app/2apSlFPI/raw")
end)

spinCard.MouseButton1Click:Connect(function()
	launchAndClose("https://pastefy.app/OqaL2z9M/raw")
end)

-- Intro animation (responsive for mobile & PC)
local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local targetW = math.min(680, vp.X - 30)
local targetH = math.min(420, vp.Y - 30)

TweenService:Create(main, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Size = UDim2.fromOffset(targetW, targetH),
}):Play()

-- Toggle with F
toggleConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or launched then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		gui.Enabled = not gui.Enabled
	end
end)
