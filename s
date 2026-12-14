local print = function() end
local warn = function() end

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
while not player do
	task.wait(0.1)
	player = Players.LocalPlayer
end

-- Silent runner (executes loadstring without console output)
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

-- Cleanup previous instance
pcall(function()
	local old = uiParent:FindFirstChild("nil visuals")
	if old then
		old:Destroy()
	end
end)

local THEME = {
	Void = Color3.fromRGB(0, 0, 0),
	Glass = Color3.fromRGB(20, 12, 40),
	Ghost = Color3.fromRGB(150, 95, 255),
	GhostDeep = Color3.fromRGB(70, 30, 140),
	Mist = Color3.fromRGB(225, 212, 255),
	Pink = Color3.fromRGB(255, 90, 200),
	Cyan = Color3.fromRGB(90, 230, 255),
	Gold = Color3.fromRGB(255, 215, 110),
	Emerald = Color3.fromRGB(90, 255, 175),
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

local function addStroke(parent, color, thickness, transparency)
	return make("UIStroke", {
		Color = color,
		Thickness = thickness or 1.5,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function pulse(obj, property, low, high, duration)
	TweenService:Create(
		obj,
		TweenInfo.new(duration or 1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ [property] = high }
	):Play()
	obj[property] = low
end

local function addHover(button)
	local scale = make("UIScale", { Scale = 1 }, button)
	button.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Scale = 1.04 }):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
	end)
end

-- Root
local gui = make("ScreenGui", {
	Name = "nil visuals",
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

-- Main panel
local panel = make("Frame", {
	Name = "Panel",
	Size = UDim2.fromOffset(0, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = THEME.Glass,
	BackgroundTransparency = 0.08,
	ClipsDescendants = true,
	ZIndex = 5,
}, gui)
addCorner(panel, 20)
local panelStroke = addStroke(panel, THEME.Ghost, 2)
pulse(panelStroke, "Transparency", 0, 0.6, 2)

make("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(60, 30, 110), THEME.Glass),
	Rotation = 90,
}, panel)

-- Lightning layer
local lightningLayer = make("Frame", {
	Name = "Lightning",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, panel)

local function spawnBolt()
	local width = lightningLayer.AbsoluteSize.X
	local height = lightningLayer.AbsoluteSize.Y
	if width == 0 or height == 0 then
		return
	end

	local points = {}
	local x = math.random()
	local y = -0.02
	for _ = 1, 9 do
		table.insert(points, Vector2.new(x, y))
		x = math.clamp(x + (math.random() - 0.5) * 0.14, 0.02, 0.98)
		y += 0.11
	end

	local parts = {}
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local dx = (b.X - a.X) * width
		local dy = (b.Y - a.Y) * height
		local length = math.sqrt(dx * dx + dy * dy)
		local angle = -math.deg(math.atan2(dx, dy))
		local center = UDim2.fromScale((a.X + b.X) / 2, (a.Y + b.Y) / 2)

		table.insert(parts, make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = center,
			Size = UDim2.fromOffset(10, length),
			Rotation = angle,
			BackgroundColor3 = THEME.Ghost,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, lightningLayer))

		table.insert(parts, make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = center,
			Size = UDim2.fromOffset(2, length),
			Rotation = angle,
			BackgroundColor3 = THEME.Mist,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, lightningLayer))
	end

	for _, part in ipairs(parts) do
		TweenService:Create(part, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
	end
	task.delay(0.4, function()
		for _, part in ipairs(parts) do
			if part.Parent then
				part:Destroy()
			end
		end
	end)
end

local function flashPanel()
	TweenService:Create(panel, TweenInfo.new(0.05), { BackgroundColor3 = Color3.fromRGB(60, 35, 110) }):Play()
	task.delay(0.08, function()
		if panel.Parent then
			TweenService:Create(panel, TweenInfo.new(0.3), { BackgroundColor3 = THEME.Glass }):Play()
		end
	end)
end

task.spawn(function()
	while gui.Parent do
		task.wait(math.random(10, 26) / 10)
		if not gui.Parent then
			break
		end
		spawnBolt()
		flashPanel()
		if math.random() < 0.4 then
			task.delay(0.14, function()
				if gui.Parent then
					spawnBolt()
				end
			end)
		end
	end
end)

-- Panel content
make("TextLabel", {
	Name = "Title",
	Size = UDim2.new(1, 0, 0, 40),
	Position = UDim2.fromOffset(0, 14),
	BackgroundTransparency = 1,
	Text = "N I L   V I S U A L S",
	TextColor3 = THEME.Mist,
	Font = Enum.Font.GothamBlack,
	TextSize = 26,
	ZIndex = 6,
}, panel)

make("TextLabel", {
	Name = "Status",
	Size = UDim2.new(1, 0, 0, 18),
	Position = UDim2.fromOffset(0, 50),
	BackgroundTransparency = 1,
	Text = "◢ SYSTEM ONLINE ◣",
	TextColor3 = THEME.Cyan,
	Font = Enum.Font.Code,
	TextSize = 13,
	ZIndex = 6,
}, panel)

local pages = make("Frame", {
	Name = "Pages",
	Size = UDim2.new(1, -40, 1, -92),
	Position = UDim2.fromOffset(20, 78),
	BackgroundTransparency = 1,
	ZIndex = 6,
}, panel)

-- Menu (4 cards layout)
local menuPage = make("Frame", {
	Name = "Menu",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 6,
}, pages)

make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 12),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, menuPage)

local function createCard(icon, title, subtitle, color, order)
	local card = make("TextButton", {
		Size = UDim2.new(1 / 4, -9, 1, 0),
		LayoutOrder = order,
		BackgroundColor3 = THEME.Glass,
		BackgroundTransparency = 0.2,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 7,
	}, menuPage)
	addCorner(card, 18)
	local stroke = addStroke(card, color, 2)
	pulse(stroke, "Transparency", 0, 0.7, 1.4)
	make("UIGradient", {
		Color = ColorSequence.new(color, THEME.Glass),
		Rotation = 45,
		Transparency = NumberSequence.new(0.7, 0.95),
	}, card)

	make("TextLabel", {
		Size = UDim2.new(1, -16, 0, 68),
		Position = UDim2.fromOffset(8, 16),
		BackgroundTransparency = 1,
		Text = icon,
		TextSize = 46,
		ZIndex = 8,
	}, card)
	local titleLabel = make("TextLabel", {
		Size = UDim2.new(1, -16, 0, 34),
		Position = UDim2.fromOffset(8, 96),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = THEME.Mist,
		Font = Enum.Font.GothamBlack,
		TextSize = 18,
		TextScaled = true,
		ZIndex = 8,
	}, card)
	make("UITextSizeConstraint", { MaxTextSize = 18 }, titleLabel)
	make("TextLabel", {
		Size = UDim2.new(1, -16, 0, 32),
		Position = UDim2.fromOffset(8, 134),
		BackgroundTransparency = 1,
		Text = subtitle,
		TextColor3 = color,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextWrapped = true,
		ZIndex = 8,
	}, card)
	make("TextLabel", {
		Size = UDim2.new(1, -16, 0, 30),
		Position = UDim2.new(0, 8, 1, -40),
		BackgroundTransparency = 1,
		Text = "LOAD  ▸",
		TextColor3 = THEME.Mist,
		Font = Enum.Font.Code,
		TextSize = 15,
		ZIndex = 8,
	}, card)

	addHover(card)
	return card
end

local rainCard = createCard("🌧️", "RAIN FRUITS", "Launch Rain Fruits script", THEME.Pink, 1)
local spinCard = createCard("🎡", "SPIN PREDICTOR", "Launch Fruit Spin Predictor", THEME.Cyan, 2)
local permCard = createCard("🔓", "PERM UNLOCKER", "Launch Perm Fruit Unlocker", THEME.Gold, 3)
local skinCard = createCard("🎨", "SKIN USES", "Launch Skin Uses script", THEME.Emerald, 4)

-- Launch & close hub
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
	local closeTw = TweenService:Create(
		panel,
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
	launchAndClose("https://pastefy.app/PFYwvhRh/raw")
end)

spinCard.MouseButton1Click:Connect(function()
	launchAndClose("https://pastefy.app/Vm0g4Hm4/raw")
end)

permCard.MouseButton1Click:Connect(function()
	launchAndClose("https://pastefy.app/PDIGtkGp/raw")
end)

skinCard.MouseButton1Click:Connect(function()
	launchAndClose("https://pastefy.app/jLQd5Mxu/raw")
end)

-- Responsive intro animation
local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local targetW = math.min(960, vp.X - 30)
local targetH = math.min(440, vp.Y - 30)

TweenService:Create(panel, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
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
