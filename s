----------------------------------------------------------------------------------------------------
-- SERVICES
----------------------------------------------------------------------------------------------------
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.1)
	LocalPlayer = Players.LocalPlayer
end

local uiParent = (typeof(gethui) == "function" and gethui()) or CoreGui
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- تنظيف أي واجهة قديمة
for _, parentObj in ipairs({ uiParent, PlayerGui }) do
	if parentObj then
		for _, n in ipairs({ "PermUnlockerUI", "RainFruitUI", "RainFruitLayer" }) do
			local old = parentObj:FindFirstChild(n)
			if old then
				pcall(function() old:Destroy() end)
			end
		end
	end
end

----------------------------------------------------------------------------------------------------
-- PERM UNLOCKER ENGINE (OWNED BADGE CONVERTER)
----------------------------------------------------------------------------------------------------
local convertedCache = {}
local unlockedFruits = {} -- [lowerName] = true
local unlockAllActive = false

local ROBUX_GLYPH = utf8.char(0xE002)

local function isRobuxIcon(obj)
	return (obj:IsA("ImageLabel") or obj:IsA("ImageButton"))
		and obj.Name:lower():find("robux", 1, true) ~= nil
end

local function convertToOwned(priceElement)
	if not priceElement or not priceElement.Parent or convertedCache[priceElement] then return end

	if priceElement.AbsoluteSize.X < 40 or priceElement.AbsoluteSize.Y < 15 then
		return
	end

	if priceElement:FindFirstChild("ClonedOwnedBadge") then
		convertedCache[priceElement] = true
		return
	end

	local templateOwnedContainer = nil
	for _, desc in ipairs(PlayerGui:GetDescendants()) do
		if desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
			for _, child in ipairs(desc:GetChildren()) do
				if (child:IsA("TextLabel") or child:IsA("TextButton")) and child.Text:upper():find("OWNED") then
					templateOwnedContainer = desc
					break
				end
			end
			if templateOwnedContainer then break end
		end
	end

	if templateOwnedContainer then
		priceElement.Text = ""
		priceElement.BackgroundTransparency = 1

		for _, child in ipairs(priceElement:GetChildren()) do
			if isRobuxIcon(child) then
				child.Visible = false
			end
		end

		local clonedBadge = templateOwnedContainer:Clone()
		clonedBadge.Name = "ClonedOwnedBadge"
		clonedBadge.Size = UDim2.new(1.02, 0, 1.08, 0)
		clonedBadge.Position = UDim2.new(-0.03, 0, -0.13, 0)
		clonedBadge.AnchorPoint = Vector2.new(0, 0)
		clonedBadge.BackgroundTransparency = 1
		clonedBadge.ImageColor3 = Color3.fromRGB(15, 15, 15)
		clonedBadge.Visible = true
		clonedBadge.ZIndex = priceElement.ZIndex + 5
		clonedBadge.Parent = priceElement

		for _, child in ipairs(clonedBadge:GetChildren()) do
			if child:IsA("TextLabel") or child:IsA("TextButton") then
				if child.Text:upper():find("OWNED") then
					child.Text = "(OWNED)"
					child.TextColor3 = Color3.fromRGB(255, 204, 0)
					child.BackgroundTransparency = 1
					child.Visible = true
					child.ZIndex = clonedBadge.ZIndex + 1
				else
					child.Visible = false
				end
			end
		end
	else
		priceElement.Text = "(OWNED)"
		priceElement.TextColor3 = Color3.fromRGB(255, 204, 0)
		priceElement.BackgroundTransparency = 1
		pcall(function() priceElement.Font = Enum.Font.SourceSansBold end)
	end

	if priceElement.Parent then
		for _, sibling in ipairs(priceElement.Parent:GetChildren()) do
			if sibling ~= priceElement and isRobuxIcon(sibling) then
				sibling.Visible = false
			end
		end
	end

	convertedCache[priceElement] = true
end

-- التحقق هل هذا السعر يخص إحدى الفواكه التي تم فتحها
local function matchesUnlockedFruit(guiElement)
	if unlockAllActive then return true end
	if not next(unlockedFruits) then return false end

	local card = guiElement
	for _ = 1, 5 do
		if not card or not card.Parent then break end
		card = card.Parent
		local cName = card.Name:lower()
		for fruitKey in pairs(unlockedFruits) do
			if cName:find(fruitKey, 1, true) then
				return true
			end
		end
		for _, desc in ipairs(card:GetDescendants()) do
			if desc:IsA("TextLabel") and desc ~= guiElement and desc.Text ~= "" then
				local tLower = desc.Text:lower()
				for fruitKey in pairs(unlockedFruits) do
					if tLower:find(fruitKey, 1, true) then
						return true
					end
				end
			end
		end
	end
	return false
end

local function isRobuxPrice(element)
	local text = element.Text
	local number = text:gsub(ROBUX_GLYPH, "")
	if not number:match("^%s*%d[%d,%.%s]*$") then return false end
	if text:find(ROBUX_GLYPH, 1, true) then return true end

	for _, child in ipairs(element:GetChildren()) do
		if isRobuxIcon(child) then return true end
	end

	local parent = element.Parent
	if parent then
		if parent.Name:lower():find("robux", 1, true) then return true end
		for _, sibling in ipairs(parent:GetChildren()) do
			if isRobuxIcon(sibling) then return true end
		end
	end
	return false
end

local function isShopPrice(guiElement)
	if not guiElement or convertedCache[guiElement] then return false end
	if not guiElement:IsA("TextLabel") and not guiElement:IsA("TextButton") then return false end
	if not isRobuxPrice(guiElement) then return false end

	local ancestor = guiElement
	for _ = 1, 8 do
		ancestor = ancestor.Parent
		if not ancestor then break end
		local aName = ancestor.Name:lower()
		if aName:find("skill") or aName:find("mastery") or aName:find("hud") or
			aName:find("fury") or aName:find("combat") or aName:find("ability") or
			aName:find("stat") or aName:find("permunlockerui") then
			return false
		end
	end

	return matchesUnlockedFruit(guiElement)
end

local function scanShopNow()
	pcall(function()
		for _, guiElement in ipairs(PlayerGui:GetDescendants()) do
			if isShopPrice(guiElement) then
				convertToOwned(guiElement)
			end
		end
	end)
end

-- فحص مستمر خفيف في الخلفية
task.spawn(function()
	while true do
		if unlockAllActive or next(unlockedFruits) then
			scanShopNow()
		end
		task.wait(0.3)
	end
end)

PlayerGui.DescendantAdded:Connect(function(descendant)
	if not unlockAllActive and not next(unlockedFruits) then return end
	task.wait(0.05)
	pcall(function()
		if isShopPrice(descendant) then
			convertToOwned(descendant)
		end
	end)
end)

----------------------------------------------------------------------------------------------------
-- CONFIG & COLORS
----------------------------------------------------------------------------------------------------
local CONFIG = {
	Title = "PERM UNLOCKER",
	Subtitle = "Shop Unlocker  •  v3.0",
	ToggleKey = Enum.KeyCode.RightShift,
	Width = 300,
	Height = 440,
	MinHeight = 360,
	BarHeight = 46,
	MaxScale = 1,
	MobileScale = 0.72,
	ShowIntro = true,
}

local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local SOFT = rgb(175, 200, 235)
local DIM = rgb(110, 135, 175)
local DARK = rgb(4, 10, 24)
local RED = rgb(255, 75, 95)
local GREEN = rgb(70, 230, 140)
local GOLD = rgb(255, 204, 0)

local ACC1 = rgb(70, 170, 255)
local ACC2 = rgb(40, 90, 235)
local ACC3 = rgb(110, 240, 255)
local BG1 = rgb(8, 14, 34)
local BG2 = rgb(12, 32, 72)

local RARITY = {
	Common = rgb(180, 190, 205),
	Uncommon = rgb(85, 175, 255),
	Rare = rgb(180, 120, 255),
	Legendary = rgb(255, 100, 210),
	Mythical = rgb(255, 80, 80),
}
local RARITY_ORDER = { "Mythical", "Legendary", "Rare", "Uncommon", "Common" }
local RARITY_RANK = { Mythical = 5, Legendary = 4, Rare = 3, Uncommon = 2, Common = 1 }

----------------------------------------------------------------------------------------------------
-- FRUITS CATALOG (استخدام صور الفواكه الرسمية من ItemConfig)
----------------------------------------------------------------------------------------------------
local function F(name, emoji, c1, c2, rarity)
	return { name = name, emoji = emoji, c1 = c1, c2 = c2, rarity = rarity }
end

local FRUITS = {
	F("Dragon (East)", "🐉", rgb(255, 120, 70), rgb(170, 20, 50), "Mythical"),
	F("Dragon (West)", "🐲", rgb(120, 230, 140), rgb(30, 110, 90), "Mythical"),
	F("Control", "🎮", rgb(180, 230, 255), rgb(80, 110, 200), "Mythical"),
	F("Kitsune", "🦊", rgb(130, 200, 255), rgb(255, 120, 200), "Mythical"),
	F("Magnet", "🧲", rgb(255, 110, 110), rgb(90, 120, 255), "Mythical"),
	F("Tiger", "🐯", rgb(255, 210, 110), rgb(225, 120, 40), "Mythical"),
	F("Yeti", "⛄", rgb(240, 250, 255), rgb(150, 200, 240), "Mythical"),
	F("Spirit", "🔮", rgb(255, 170, 255), rgb(120, 80, 255), "Mythical"),
	F("Gas", "☁️", rgb(200, 255, 200), rgb(80, 170, 120), "Mythical"),
	F("Venom", "☠️", rgb(200, 120, 255), rgb(80, 20, 120), "Mythical"),
	F("Shadow", "👤", rgb(125, 95, 175), rgb(15, 10, 30), "Mythical"),
	F("Dough", "🍩", rgb(255, 230, 190), rgb(230, 150, 100), "Mythical"),
	F("Mammoth", "🐘", rgb(200, 170, 140), rgb(110, 80, 60), "Mythical"),
	F("T-Rex", "🦖", rgb(150, 230, 110), rgb(40, 120, 60), "Mythical"),
	F("Gravity", "🌌", rgb(170, 120, 255), rgb(30, 20, 90), "Mythical"),
	F("Blizzard", "❄️", rgb(230, 250, 255), rgb(120, 180, 240), "Legendary"),
	F("Pain", "💢", rgb(255, 150, 180), rgb(170, 30, 90), "Legendary"),
	F("Lightning", "⚡", rgb(255, 255, 140), rgb(80, 140, 255), "Legendary"),
	F("Portal", "🌀", rgb(150, 120, 255), rgb(40, 200, 255), "Legendary"),
	F("Phoenix", "🕊️", rgb(120, 230, 255), rgb(255, 200, 80), "Legendary"),
	F("Sound", "🎵", rgb(150, 255, 230), rgb(90, 90, 255), "Legendary"),
	F("Spider", "🕷️", rgb(150, 150, 170), rgb(40, 30, 60), "Legendary"),
	F("Creation", "🌟", rgb(255, 240, 170), rgb(120, 200, 255), "Legendary"),
	F("Love", "💖", rgb(255, 170, 210), rgb(255, 70, 150), "Legendary"),
	F("Buddha", "🧘", rgb(255, 230, 120), rgb(230, 160, 40), "Legendary"),
	F("Quake", "💥", rgb(255, 255, 255), rgb(150, 190, 255), "Legendary"),
	F("Magma", "🌋", rgb(255, 150, 60), rgb(150, 30, 20), "Rare"),
	F("Ghost", "👻", rgb(230, 230, 255), rgb(140, 130, 220), "Rare"),
	F("Rubber", "🎈", rgb(255, 140, 140), rgb(220, 50, 90), "Rare"),
	F("Light", "✨", rgb(255, 250, 190), rgb(255, 200, 60), "Rare"),
	F("Diamond", "💎", rgb(170, 240, 255), rgb(80, 140, 255), "Uncommon"),
	F("Eagle", "🦅", rgb(240, 200, 140), rgb(140, 90, 50), "Uncommon"),
	F("Dark", "🌑", rgb(115, 75, 165), rgb(20, 10, 40), "Uncommon"),
	F("Sand", "⏳", rgb(250, 220, 150), rgb(200, 150, 70), "Uncommon"),
	F("Ice", "🧊", rgb(190, 245, 255), rgb(70, 170, 240), "Uncommon"),
	F("Flame", "🔥", rgb(255, 200, 60), rgb(240, 60, 30), "Uncommon"),
	F("Spike", "🌵", rgb(140, 230, 120), rgb(40, 140, 70), "Common"),
	F("Smoke", "💨", rgb(225, 225, 235), rgb(120, 120, 140), "Common"),
	F("Bomb", "💣", rgb(120, 120, 140), rgb(30, 30, 40), "Common"),
	F("Spring", "🌸", rgb(255, 180, 220), rgb(230, 90, 160), "Common"),
	F("Blade", "🗡️", rgb(225, 232, 242), rgb(90, 100, 130), "Common"),
	F("Spin", "🌪️", rgb(150, 230, 255), rgb(60, 120, 220), "Common"),
	F("Rocket", "🚀", rgb(255, 140, 60), rgb(200, 40, 40), "Common"),
}

local palette = {}
for _, fruit in ipairs(FRUITS) do
	palette[fruit.name:lower()] = fruit
end

pcall(function()
	local ItemConfig = require(ReplicatedStorage:WaitForChild("ItemConfig"))
	if ItemConfig and ItemConfig.Query then
		local dynamicList = {}
		for _, config in ItemConfig.Query.select({ Index = { IdType = "Moveset" } }) do
			if config.Moveset and config.Moveset.Type == "Fruit" and config.Moveset.Physical
				and config.Economy and config.Economy.PurchaseWith and config.Variant
				and config.Variant.IsFoundation and not config.Moveset.SkillRedirect then
				local physical = ItemConfig.tryGet(config.Moveset.Physical)
				if physical and physical.Display and physical.Display.Sprite then
					local name = physical.Display.Name or config.Index.StorageKey
					local rarity = physical.Quality.Rarity
					local colors = palette[name:lower()]
					local sprite = physical.Display.Sprite
					dynamicList[#dynamicList + 1] = {
						name = name,
						rarity = rarity,
						c1 = colors and colors.c1 or RARITY[rarity] or WHITE,
						c2 = colors and colors.c2 or ACC2,
						image = sprite.Image,
						image_rect_offset = sprite.ImageRectOffset or Vector2.zero,
						image_rect_size = sprite.ImageRectSize or Vector2.zero,
					}
				end
			end
		end
		if #dynamicList > 0 then
			FRUITS = dynamicList
		end
	end
end)

table.sort(FRUITS, function(a, b)
	local ra, rb = RARITY_RANK[a.rarity] or 0, RARITY_RANK[b.rarity] or 0
	if ra ~= rb then return ra > rb end
	return a.name < b.name
end)

----------------------------------------------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------------------------------------------
local function new(class, props, children)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = o end
	if parent then o.Parent = parent end
	return o
end

local function corner(r)
	return new("UICorner", { CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) })
end

local function stroke(color, thickness, transparency)
	return new("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function textStroke(transparency)
	return new("UIStroke", { Color = rgb(3, 10, 30), Thickness = 1, Transparency = transparency or 0.45 })
end

local function seq(...)
	local pts, args = {}, { ... }
	for i = 1, #args, 2 do table.insert(pts, ColorSequenceKeypoint.new(args[i], args[i + 1])) end
	return ColorSequence.new(pts)
end

local function nseq(...)
	local pts, args = {}, { ... }
	for i = 1, #args, 2 do table.insert(pts, NumberSequenceKeypoint.new(args[i], args[i + 1])) end
	return NumberSequence.new(pts)
end

local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local connections = {}
local function bind(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

local function textWidth(text, size, font)
	return TextService:GetTextSize(text, size, font, Vector2.new(1000, 100)).X
end

local function label(parent, props)
	local p = {
		Parent = parent,
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = WHITE,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
	for k, v in pairs(props) do p[k] = v end
	return new("TextLabel", p)
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- أيقونة الفاكهة بصورة اللعبة الرسمية (Sprite)
local function makeLogo(f, px)
	local logo = new("Frame", {
		Size = UDim2.fromOffset(px, px),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	}, {
		corner(),
		new("UIGradient", { Color = ColorSequence.new(f.c1, f.c2), Rotation = 45 }),
		new("UIStroke", { Color = f.c1:Lerp(WHITE, 0.5), Thickness = math.max(1, px / 26) }),
	})
	new("Frame", {
		Parent = logo,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.07),
		Size = UDim2.fromScale(0.68, 0.38),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
	}, { corner(), new("UIGradient", { Transparency = NumberSequence.new(0, 1), Rotation = 90 }) })
	new("Frame", {
		Parent = logo,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.74, 0.26),
		Size = UDim2.fromScale(0.1, 0.1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, { corner() })
	if f.image and f.image ~= "" then
		new("ImageLabel", {
			Parent = logo,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Image = f.image,
			ImageRectOffset = f.image_rect_offset or Vector2.zero,
			ImageRectSize = f.image_rect_size or Vector2.zero,
		}, {
			new("UIPadding", {
				PaddingTop = UDim.new(0.16, 0),
				PaddingBottom = UDim.new(0.16, 0),
				PaddingLeft = UDim.new(0.16, 0),
				PaddingRight = UDim.new(0.16, 0),
			}),
		})
	else
		label(logo, {
			Size = UDim2.fromScale(1, 1),
			Text = f.emoji or "🍎",
			TextSize = math.floor(px * 0.55),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
	end
	return logo
end

local function pulse(parent, color, radius)
	local p = new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.7, 0.7),
		BackgroundColor3 = color or WHITE,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, { corner(radius or 12) })
	tween(p, 0.45, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	Debris:AddItem(p, 0.5)
end

local function press(scaleObj)
	scaleObj.Scale = 0.9
	tween(scaleObj, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
end

----------------------------------------------------------------------------------------------------
-- SCREEN GUI
----------------------------------------------------------------------------------------------------
local gui = new("ScreenGui", {
	Name = "PermUnlockerUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 50,
	Parent = uiParent,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
pcall(function() if protectgui then protectgui(gui) end end)

local curHeight = CONFIG.Height
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local function computeLayout()
	local vs = gui.AbsoluteSize
	if vs.X <= 0 or vs.Y <= 0 then return 1, CONFIG.Height end
	local s = math.min((vs.X - 20) / CONFIG.Width, (vs.Y - 20) / CONFIG.MinHeight, CONFIG.MaxScale)
	if IS_MOBILE then s *= CONFIG.MobileScale end
	s = math.clamp(s, 0.4, CONFIG.MaxScale)
	local h = math.clamp((vs.Y - 20) / s, CONFIG.MinHeight, CONFIG.Height)
	return s, h
end

----------------------------------------------------------------------------------------------------
-- WINDOW
----------------------------------------------------------------------------------------------------
local window = new("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(CONFIG.Width, CONFIG.Height),
	BackgroundTransparency = 1,
	Parent = gui,
})
local uiScale = new("UIScale", { Scale = 0, Parent = window })

local main = new("Frame", {
	Name = "Main",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Active = true,
	Parent = window,
}, { corner(18) })
local mainGrad = new("UIGradient", {
	Parent = main,
	Rotation = 125,
	Color = seq(0, BG1, 0.55, BG1:Lerp(BG2, 0.5), 1, BG2),
})

local border = new("UIStroke", { Parent = main, Thickness = 2, Color = WHITE })
local borderGrad = new("UIGradient", {
	Parent = border,
	Color = seq(0, ACC1, 0.33, ACC2, 0.66, ACC3, 1, ACC1),
})

local starField = new("Frame", {
	Parent = main,
	Position = UDim2.fromOffset(16, 16),
	Size = UDim2.new(1, -32, 1, -32),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 0,
})
local stars = {}
for i = 1, 18 do
	local s = math.random(2, 4)
	local st = new("Frame", {
		Parent = starField,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(math.random(), math.random()),
		Size = UDim2.fromOffset(s, s),
		BackgroundColor3 = ({ ACC1, ACC3, WHITE })[i % 3 + 1],
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, { corner() })
	table.insert(stars, { obj = st, speed = 1 + math.random() * 2.5, phase = math.random() * 6.28 })
end

----------------------------------------------------------------------------------------------------
-- TITLE BAR
----------------------------------------------------------------------------------------------------
local BAR_H = CONFIG.BarHeight

local bar = new("Frame", {
	Parent = main,
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, BAR_H),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = true,
})
local barLine = new("Frame", {
	Parent = bar,
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
})
local barLineGrad = new("UIGradient", {
	Parent = barLine,
	Color = seq(0, ACC1, 0.5, ACC2, 1, ACC3),
	Transparency = nseq(0, 0.1, 0.5, 0.5, 1, 0.1),
})

local iconOrb = new("Frame", {
	Parent = bar,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 10, 0.5, 0),
	Size = UDim2.fromOffset(30, 30),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
}, { corner(10) })
local iconOrbGrad = new("UIGradient", { Parent = iconOrb, Rotation = 45, Color = ColorSequence.new(GOLD, ACC1) })
iconOrb.ClipsDescendants = true
local iconLabel = label(iconOrb, {
	Size = UDim2.fromScale(1, 1),
	Text = "🔓",
	TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 3,
})
new("UIPadding", {
	Parent = iconLabel,
	PaddingTop = UDim.new(0, 4),
	PaddingBottom = UDim.new(0, 4),
	PaddingLeft = UDim.new(0, 4),
	PaddingRight = UDim.new(0, 4),
})
local iconScale = new("UIScale", { Parent = iconLabel })

local title = label(bar, {
	Position = UDim2.fromOffset(48, 5),
	Size = UDim2.new(1, -120, 0, 22),
	Text = CONFIG.Title,
	Font = Enum.Font.FredokaOne,
	TextSize = 19,
})
textStroke(0.25).Parent = title
local titleGrad = new("UIGradient", {
	Parent = title,
	Offset = Vector2.new(-1, 0),
	Color = seq(0, ACC1, 0.42, GOLD, 0.5, WHITE, 0.58, ACC3, 1, ACC3),
})
TweenService:Create(
	titleGrad,
	TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ Offset = Vector2.new(1, 0) }
):Play()

label(bar, {
	Position = UDim2.fromOffset(49, 27),
	Size = UDim2.new(1, -120, 0, 12),
	Text = CONFIG.Subtitle,
	Font = Enum.Font.GothamMedium,
	TextSize = 10,
	TextColor3 = SOFT,
})

local function iconButton(xOffset, hoverColor)
	local b = new("TextButton", {
		Parent = bar,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, xOffset, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.9,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
	}, { corner(9), stroke(WHITE, 1, 0.8) })
	local sc = new("UIScale", { Parent = b })
	bind(b.MouseEnter, function()
		tween(b, 0.2, { BackgroundColor3 = hoverColor, BackgroundTransparency = 0.15 })
		tween(sc, 0.25, { Scale = 1.08 }, Enum.EasingStyle.Back)
	end)
	bind(b.MouseLeave, function()
		tween(b, 0.2, { BackgroundColor3 = WHITE, BackgroundTransparency = 0.9 })
		tween(sc, 0.2, { Scale = 1 })
	end)
	return b, sc
end

local function iconBar(parent, w, h, rot)
	return new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(w, h),
		Rotation = rot or 0,
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, { corner(2) })
end

local closeBtn, closeScale = iconButton(-9, RED)
iconBar(closeBtn, 13, 2.5, 45)
iconBar(closeBtn, 13, 2.5, -45)

local minBtn, minScale = iconButton(-43, rgb(60, 110, 220))
local minLine = iconBar(minBtn, 12, 2.5, 0)
local maxBox = new("Frame", {
	Parent = minBtn,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(10, 10),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 3,
}, { corner(3), new("UIStroke", { Color = WHITE, Thickness = 2 }) })

----------------------------------------------------------------------------------------------------
-- BODY & STATE
----------------------------------------------------------------------------------------------------
local FOOTER_H = 26

local body = new("Frame", {
	Parent = main,
	Name = "Body",
	Position = UDim2.fromOffset(0, BAR_H),
	Size = UDim2.new(1, 0, 1, -BAR_H),
	BackgroundTransparency = 1,
})

local selected = nil
local currentLogo = nil
local favs = {}
local currentFilter = "All"
local cards = {}
local rainbowStrokes = {}

----------------------------------------------------------------------------------------------------
-- PREVIEW CARD
----------------------------------------------------------------------------------------------------
local previewCard = new("Frame", {
	Parent = body,
	Name = "PreviewCard",
	Position = UDim2.fromOffset(10, 10),
	Size = UDim2.new(1, -20, 0, 104),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.94,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, { corner(14) })
local previewStroke = stroke(WHITE, 1, 0.82)
previewStroke.Parent = previewCard

local wash = new("Frame", {
	Parent = previewCard,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.82,
	BorderSizePixel = 0,
	ZIndex = 0,
}, { corner(14) })
local washGrad = new("UIGradient", {
	Parent = wash,
	Color = ColorSequence.new(ACC2, ACC2),
	Transparency = nseq(0, 0.2, 0.55, 1, 1, 1),
})

local previewHolder = new("Frame", {
	Parent = previewCard,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 8, 0.5, 0),
	Size = UDim2.fromOffset(84, 84),
	BackgroundTransparency = 1,
	ClipsDescendants = false,
})

local glowDisk = new("Frame", {
	Parent = previewHolder,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(74, 74),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.88,
	BorderSizePixel = 0,
}, { corner() })

local ring = new("Frame", {
	Parent = previewHolder,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(80, 80),
	BackgroundTransparency = 1,
}, { corner() })
local ringStroke = new("UIStroke", { Parent = ring, Thickness = 2.5, Color = WHITE })
local ringGrad = new("UIGradient", {
	Parent = ringStroke,
	Color = ColorSequence.new(ACC1, ACC3),
	Transparency = nseq(0, 0, 0.55, 0.6, 1, 1),
})
local ring2 = new("Frame", {
	Parent = previewHolder,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(72, 72),
	BackgroundTransparency = 1,
}, { corner() })
local ring2Stroke = new("UIStroke", { Parent = ring2, Thickness = 1.2, Color = WHITE, Transparency = 0.2 })
local ring2Grad = new("UIGradient", {
	Parent = ring2Stroke,
	Color = ColorSequence.new(ACC2, ACC3),
	Transparency = nseq(0, 1, 0.5, 0, 1, 1),
})

local orbiters = {}
for i = 1, 3 do
	local o = new("Frame", {
		Parent = previewHolder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(5, 5),
		BackgroundColor3 = ({ ACC1, ACC3, WHITE })[i],
		BorderSizePixel = 0,
		ZIndex = 5,
	}, { corner() })
	orbiters[i] = o
end

local placeholder = label(previewHolder, {
	Size = UDim2.fromScale(1, 1),
	Text = "🔒",
	Font = Enum.Font.FredokaOne,
	TextSize = 30,
	TextColor3 = SOFT,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local nameLabel = label(previewCard, {
	Position = UDim2.fromOffset(100, 10),
	Size = UDim2.new(1, -140, 0, 20),
	Text = "Pick a fruit",
	Font = Enum.Font.FredokaOne,
	TextSize = 18,
	TextTruncate = Enum.TextTruncate.AtEnd,
})
textStroke(0.3).Parent = nameLabel

local rarityPill = new("TextLabel", {
	Parent = previewCard,
	Position = UDim2.fromOffset(100, 34),
	Size = UDim2.fromOffset(16, 18),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = SOFT,
	BackgroundTransparency = 0.8,
	Text = "SELECT TO UNLOCK",
	Font = Enum.Font.GothamBlack,
	TextSize = 9,
	TextColor3 = WHITE,
}, { corner(), new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })

local favBtn = new("TextButton", {
	Parent = previewCard,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 8),
	Size = UDim2.fromOffset(26, 26),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.9,
	Text = "⭐",
	TextSize = 13,
	Font = Enum.Font.GothamBold,
	TextTransparency = 0.7,
	AutoButtonColor = false,
	Visible = false,
}, { corner(9), stroke(WHITE, 1, 0.8) })
local favScale = new("UIScale", { Parent = favBtn })

local function gradButton(parent, text, size, pos, textSize, c1, c2)
	local holder = new("Frame", {
		Parent = parent,
		Size = size,
		Position = pos,
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, { corner(10), stroke(WHITE, 1, 0.65) })
	local grad = new("UIGradient", { Parent = holder, Color = ColorSequence.new(c1, c2) })
	local shine = new("Frame", {
		Parent = holder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(-0.3, 0.5),
		Size = UDim2.new(0, 34, 1, -10),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, { corner(), new("UIGradient", { Transparency = nseq(0, 1, 0.5, 0.2, 1, 1) }) })
	local btn = new("TextButton", {
		Parent = holder,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.FredokaOne,
		TextSize = textSize,
		TextColor3 = WHITE,
		AutoButtonColor = false,
		ZIndex = 3,
	}, { textStroke(0.35) })
	local sc = new("UIScale", { Parent = holder })
	bind(btn.MouseEnter, function() tween(sc, 0.25, { Scale = 1.04 }, Enum.EasingStyle.Back) end)
	bind(btn.MouseLeave, function() tween(sc, 0.2, { Scale = 1 }) end)
	bind(btn.Activated, function()
		press(sc)
		pulse(holder, nil, 10)
	end)
	return { holder = holder, btn = btn, grad = grad, shine = shine, scale = sc }
end

local unlockButton = gradButton(previewCard, "🔓 UNLOCK", UDim2.new(1, -150, 0, 34), UDim2.fromOffset(100, 60), 14, ACC1, ACC2)
local unlockAllButton = gradButton(previewCard, "⚡", UDim2.fromOffset(38, 34), UDim2.new(1, -46, 0, 60), 17, GOLD, rgb(255, 130, 30))

local function sweepShine(shine)
	shine.Position = UDim2.fromScale(-0.3, 0.5)
	tween(shine, 0.8, { Position = UDim2.fromScale(1.3, 0.5) }, Enum.EasingStyle.Sine)
end

----------------------------------------------------------------------------------------------------
-- SEARCH
----------------------------------------------------------------------------------------------------
local SEARCH_Y = 122
local searchFrame = new("Frame", {
	Parent = body,
	Position = UDim2.fromOffset(10, SEARCH_Y),
	Size = UDim2.new(1, -20, 0, 34),
	BackgroundColor3 = DARK,
	BackgroundTransparency = 0.25,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, { corner(11) })
local searchStroke = stroke(ACC2, 1.2, 0.5)
searchStroke.Parent = searchFrame

local focusBar = new("Frame", {
	Parent = searchFrame,
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 1),
	Size = UDim2.new(0, 0, 0, 2),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
}, { new("UIGradient", { Color = seq(0, ACC1, 0.5, ACC2, 1, ACC3) }) })

label(searchFrame, {
	Position = UDim2.fromOffset(8, 0),
	Size = UDim2.new(0, 20, 1, 0),
	Text = "🔍",
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Center,
})
local searchBox = new("TextBox", {
	Parent = searchFrame,
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(32, 0),
	Size = UDim2.new(1, -64, 1, 0),
	Text = "",
	PlaceholderText = "Search a fruit...",
	PlaceholderColor3 = DIM,
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	TextColor3 = WHITE,
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local clearBtn = new("TextButton", {
	Parent = searchFrame,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -6, 0.5, 0),
	Size = UDim2.fromOffset(22, 22),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.86,
	Text = "",
	AutoButtonColor = false,
	Visible = false,
}, { corner() })
iconBar(clearBtn, 9, 2, 45)
iconBar(clearBtn, 9, 2, -45)

----------------------------------------------------------------------------------------------------
-- FILTER CHIPS
----------------------------------------------------------------------------------------------------
local CHIPS_Y = 164
local filterBar = new("ScrollingFrame", {
	Parent = body,
	Position = UDim2.fromOffset(10, CHIPS_Y),
	Size = UDim2.new(1, -20, 0, 24),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
}, {
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}),
})

local chips = {}
local function makeChip(key, text, tint, order)
	local w = textWidth(text, 11, Enum.Font.GothamBold) + 20
	local holder = new("Frame", {
		Parent = filterBar,
		Size = UDim2.fromOffset(w, 22),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.92,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ClipsDescendants = true,
	}, { corner() })
	local fill = new("Frame", {
		Parent = holder,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, { corner() })
	local fg = new("UIGradient", { Parent = fill })
	local btn = new("TextButton", {
		Parent = holder,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = tint or SOFT,
		AutoButtonColor = false,
		ZIndex = 3,
	})
	chips[key] = { holder = holder, fill = fill, grad = fg, btn = btn, tint = tint or SOFT }
end

makeChip("All", "All", nil, 1)
makeChip("Unlocked", "🔓 Unlocked", GREEN, 2)
makeChip("Fav", "⭐ Fav", nil, 3)
for i, r in ipairs(RARITY_ORDER) do
	makeChip(r, r, RARITY[r], i + 3)
end

local function renderChips()
	for key, c in pairs(chips) do
		local on = key == currentFilter
		if on then
			if RARITY[key] then
				c.grad.Color = ColorSequence.new(RARITY[key], RARITY[key]:Lerp(rgb(15, 30, 80), 0.45))
			elseif key == "Unlocked" then
				c.grad.Color = ColorSequence.new(GREEN, rgb(16, 120, 80))
			else
				c.grad.Color = ColorSequence.new(ACC1, ACC2)
			end
		end
		tween(c.fill, 0.25, { BackgroundTransparency = on and 0 or 1 })
		tween(c.btn, 0.25, { TextColor3 = on and WHITE or c.tint })
	end
end

----------------------------------------------------------------------------------------------------
-- GRID
----------------------------------------------------------------------------------------------------
local GRID_Y = 196
local grid = new("ScrollingFrame", {
	Parent = body,
	Position = UDim2.fromOffset(10, GRID_Y),
	Size = UDim2.new(1, -20, 1, -GRID_Y - FOOTER_H - 4),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = ACC1,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
}, {
	new("UIGridLayout", {
		CellSize = UDim2.new(1 / 3, -6, 0, 88),
		CellPadding = UDim2.fromOffset(6, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}),
	new("UIPadding", {
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 6),
	}),
})

local noResult = new("Frame", {
	Parent = body,
	Position = UDim2.fromOffset(10, GRID_Y + 10),
	Size = UDim2.new(1, -20, 0, 70),
	BackgroundTransparency = 1,
	Visible = false,
})
label(noResult, {
	Size = UDim2.new(1, 0, 0, 28),
	Text = "🔒",
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Center,
})
local noResultText = label(noResult, {
	Position = UDim2.fromOffset(0, 30),
	Size = UDim2.new(1, 0, 0, 16),
	Text = "No fruit found",
	Font = Enum.Font.FredokaOne,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Center,
})
local noResultSub = label(noResult, {
	Position = UDim2.fromOffset(0, 48),
	Size = UDim2.new(1, 0, 0, 14),
	Text = "Try another name or filter",
	Font = Enum.Font.GothamMedium,
	TextSize = 11,
	TextColor3 = SOFT,
	TextXAlignment = Enum.TextXAlignment.Center,
})

----------------------------------------------------------------------------------------------------
-- FOOTER
----------------------------------------------------------------------------------------------------
local footer = new("Frame", {
	Parent = body,
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, FOOTER_H),
	BackgroundColor3 = DARK,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
})
new("Frame", {
	Parent = footer,
	Position = UDim2.fromOffset(12, 0),
	Size = UDim2.new(1, -24, 0, 1),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
})
local liveDot = new("Frame", {
	Parent = footer,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, 0),
	Size = UDim2.fromOffset(6, 6),
	BackgroundColor3 = DIM,
	BorderSizePixel = 0,
}, { corner() })
local status = label(footer, {
	Position = UDim2.fromOffset(24, 0),
	Size = UDim2.new(1, -90, 1, 0),
	Text = "",
	Font = Enum.Font.GothamMedium,
	TextSize = 10,
	TextColor3 = SOFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local unlockedCounter = label(footer, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 0),
	Size = UDim2.fromOffset(65, FOOTER_H),
	Text = "🔓 0",
	TextSize = 10,
	TextColor3 = GOLD,
	TextXAlignment = Enum.TextXAlignment.Right,
})

----------------------------------------------------------------------------------------------------
-- TOASTS & UNLOCK CELEBRATION OVERLAY
----------------------------------------------------------------------------------------------------
local toastHolder = new("Frame", {
	Parent = gui,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 56),
	Size = UDim2.fromOffset(260, 140),
	BackgroundTransparency = 1,
}, {
	new("UIListLayout", {
		Padding = UDim.new(0, 5),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})
local toastScale = new("UIScale", { Parent = toastHolder })
local toastCount = 0

local function toast(text, color)
	toastCount += 1
	local items = {}
	for _, c in ipairs(toastHolder:GetChildren()) do
		if c:IsA("CanvasGroup") then table.insert(items, c) end
	end
	if #items >= 2 then items[1]:Destroy() end
	local w = math.min(260, textWidth(text, 12, Enum.Font.GothamBold) + 40)
	local g = new("CanvasGroup", {
		Parent = toastHolder,
		Size = UDim2.fromOffset(w, 32),
		BackgroundColor3 = rgb(10, 18, 40),
		BackgroundTransparency = 0.05,
		GroupTransparency = 1,
		LayoutOrder = toastCount,
	}, { corner(11), stroke(color or ACC1, 1.2, 0.2) })
	new("Frame", {
		Parent = g,
		Size = UDim2.new(0, 4, 1, 0),
		BackgroundColor3 = color or ACC1,
		BorderSizePixel = 0,
	})
	label(g, {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Text = text,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local sc = new("UIScale", { Parent = g, Scale = 0.8 })
	tween(g, 0.3, { GroupTransparency = 0 })
	tween(sc, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(2.2, function()
		if g.Parent then
			tween(g, 0.3, { GroupTransparency = 1 })
			tween(sc, 0.3, { Scale = 0.85 })
			Debris:AddItem(g, 0.35)
		end
	end)
end

-- أنيميشن تحرير الفاكهة ورسالة "تم الفتح"
local function playUnlockAnimation(f)
	local overlay = new("CanvasGroup", {
		Parent = main,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = rgb(6, 12, 28),
		BackgroundTransparency = 0.15,
		GroupTransparency = 1,
		ZIndex = 30,
	}, { corner(18) })

	-- حلقة توهج متسعة
	local shockRing = new("Frame", {
		Parent = overlay,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.43),
		Size = UDim2.fromOffset(60, 60),
		BackgroundTransparency = 1,
		ZIndex = 31,
	}, { corner() })
	local shockStroke = new("UIStroke", { Parent = shockRing, Color = GOLD, Thickness = 4, Transparency = 0 })

	-- أيقونة الفاكهة بصورتها الرسمية
	local bigLogo = makeLogo(f, 88)
	bigLogo.AnchorPoint = Vector2.new(0.5, 0.5)
	bigLogo.Position = UDim2.fromScale(0.5, 0.43)
	bigLogo.Size = UDim2.fromOffset(0, 0)
	bigLogo.Rotation = -180
	bigLogo.ZIndex = 33
	bigLogo.Parent = overlay

	-- شرارة انفجار حول الفاكهة
	for i = 1, 16 do
		local sp = new("Frame", {
			Parent = overlay,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.43),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = (i % 2 == 0) and GOLD or f.c1,
			BorderSizePixel = 0,
			ZIndex = 32,
		}, { corner() })
		local ang = (i / 16) * math.pi * 2
		local dist = math.random(70, 115)
		task.delay(0.15, function()
			if sp.Parent then
				tween(sp, 0.7, {
					Position = UDim2.new(0.5, math.cos(ang) * dist, 0.43, math.sin(ang) * dist),
					Size = UDim2.fromOffset(2, 2),
					BackgroundTransparency = 1,
				})
			end
		end)
	end

	local titleTxt = label(overlay, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.62, 0),
		Size = UDim2.new(1, -24, 0, 28),
		Text = "🔓 تم الفتح!",
		Font = Enum.Font.FredokaOne,
		TextSize = 24,
		TextColor3 = GOLD,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 34,
	})
	textStroke(0.2).Parent = titleTxt

	label(overlay, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.71, 0),
		Size = UDim2.new(1, -24, 0, 20),
		Text = f.name .. " Permanent (OWNED)",
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 34,
	})

	tween(overlay, 0.2, { GroupTransparency = 0 })
	tween(bigLogo, 0.55, { Size = UDim2.fromOffset(92, 92), Rotation = 0 }, Enum.EasingStyle.Back)
	tween(shockRing, 0.8, { Size = UDim2.fromOffset(210, 210) }, Enum.EasingStyle.Quad)
	tween(shockStroke, 0.8, { Transparency = 1, Thickness = 1 })

	task.delay(1.35, function()
		if overlay.Parent then
			tween(overlay, 0.3, { GroupTransparency = 1 })
			Debris:AddItem(overlay, 0.35)
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- STATUS & UNLOCK LOGIC
----------------------------------------------------------------------------------------------------
local function isFruitUnlocked(f)
	if unlockAllActive then return true end
	return unlockedFruits[f.name:lower()] == true
end

local function unlockedCount()
	if unlockAllActive then return #FRUITS end
	local n = 0
	for _ in pairs(unlockedFruits) do n += 1 end
	return n
end

local function updateStatus()
	local cnt = unlockedCount()
	if unlockAllActive then
		status.Text = "All Perms Unlocked (OWNED)"
		tween(liveDot, 0.25, { BackgroundColor3 = GOLD })
	elseif selected and isFruitUnlocked(selected) then
		status.Text = selected.name .. " • تم الفتح (OWNED)"
		tween(liveDot, 0.25, { BackgroundColor3 = GREEN })
	elseif selected then
		status.Text = selected.name .. " selected"
		tween(liveDot, 0.25, { BackgroundColor3 = ACC1 })
	else
		status.Text = #FRUITS .. " fruits • pick one to unlock"
		tween(liveDot, 0.25, { BackgroundColor3 = DIM })
	end
	unlockedCounter.Text = "🔓 " .. cnt
end

local function updateUnlockButtonVisual()
	if selected and isFruitUnlocked(selected) then
		unlockButton.btn.Text = "✅ تم الفتح"
		unlockButton.grad.Color = ColorSequence.new(GREEN, rgb(16, 150, 90))
	else
		unlockButton.btn.Text = "🔓 UNLOCK"
		unlockButton.grad.Color = ColorSequence.new(ACC1, ACC2)
	end
end

local function sparkleBurst(f)
	local cx, cy = 50, 52
	for i = 1, 12 do
		local s = new("Frame", {
			Parent = previewCard,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(cx, cy),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = (i % 3 == 0) and WHITE or ((i % 2 == 0) and f.c1 or f.c2),
			BorderSizePixel = 0,
			ZIndex = 6,
		}, { corner() })
		local a = (i / 12) * math.pi * 2 + math.random() * 0.3
		local d = math.random(40, 62)
		tween(s, 0.6, {
			Position = UDim2.fromOffset(cx + math.cos(a) * d, cy + math.sin(a) * d),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(2, 2),
		})
		Debris:AddItem(s, 0.65)
	end
end

local function wave(color)
	local w = new("Frame", {
		Parent = previewHolder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(64, 64),
		BackgroundTransparency = 1,
	}, { corner() })
	local ws = new("UIStroke", { Parent = w, Color = color, Thickness = 1.5, Transparency = 0.2 })
	tween(w, 1.4, { Size = UDim2.fromOffset(118, 118) }, Enum.EasingStyle.Sine)
	tween(ws, 1.4, { Transparency = 1 }, Enum.EasingStyle.Sine)
	Debris:AddItem(w, 1.45)
end

local function flashCard(color)
	local fl = new("Frame", {
		Parent = previewCard,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, { corner(14) })
	tween(fl, 0.45, { BackgroundTransparency = 1 })
	Debris:AddItem(fl, 0.5)
end

local function renderFav()
	if not selected then favBtn.Visible = false return end
	favBtn.Visible = true
	local on = favs[selected.name] == true
	tween(favBtn, 0.2, { TextTransparency = on and 0 or 0.7, BackgroundTransparency = on and 0.7 or 0.9 })
end

local function selectFruit(f, quick)
	if not f or selected == f then return end
	selected = f
	placeholder.Visible = false

	if currentLogo then
		local o = currentLogo
		tween(o, quick and 0.1 or 0.2, { Size = UDim2.fromOffset(0, 0), Rotation = -120 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		Debris:AddItem(o, quick and 0.12 or 0.22)
	end

	local logo = makeLogo(f, 64)
	logo.AnchorPoint = Vector2.new(0.5, 0.5)
	logo.Position = UDim2.fromScale(0.5, 0.5)
	logo.Size = UDim2.fromOffset(0, 0)
	logo.Rotation = 120
	logo.ZIndex = 4
	logo.Parent = previewHolder
	tween(logo, quick and 0.15 or 0.6, { Size = UDim2.fromOffset(64, 64), Rotation = 0 }, Enum.EasingStyle.Back)
	currentLogo = logo

	ringGrad.Color = ColorSequence.new(f.c1, f.c2)
	ring2Grad.Color = ColorSequence.new(f.c2, f.c1)
	orbiters[1].BackgroundColor3 = f.c1
	orbiters[2].BackgroundColor3 = f.c2
	tween(glowDisk, 0.3, { BackgroundColor3 = f.c1, BackgroundTransparency = 0.82 })
	washGrad.Color = ColorSequence.new(f.c1, f.c1)
	tween(previewStroke, 0.3, { Color = f.c1, Transparency = 0.4 })
	nameLabel.Text = f.name .. " Fruit"
	rarityPill.Text = string.upper(f.rarity)
	tween(rarityPill, 0.3, { BackgroundColor3 = RARITY[f.rarity] or SOFT, BackgroundTransparency = 0.1 })
	renderFav()

	if not quick then
		sparkleBurst(f)
		wave(f.c1)
		flashCard(f.c1)
	end

	for fr, c in pairs(cards) do
		local on = fr == f
		tween(c.stroke, 0.25, { Thickness = on and 2 or 1, Transparency = on and 0 or 0.6 })
		tween(c.btn, 0.25, { BackgroundTransparency = on and 0.82 or 0.94 })
	end

	updateUnlockButtonVisual()
	updateStatus()
end

----------------------------------------------------------------------------------------------------
-- FRUIT CARDS
----------------------------------------------------------------------------------------------------
local applyFilter

local function toggleFav(f)
	if favs[f.name] then
		favs[f.name] = nil
		toast("💔  " .. f.name .. " removed", rgb(160, 185, 220))
	else
		favs[f.name] = true
		toast("⭐  " .. f.name .. " added to favorites", rgb(255, 210, 80))
	end
	local c = cards[f]
	if c then
		c.fav.TextTransparency = favs[f.name] and 0 or 0.75
		press(c.favScale)
	end
	renderFav()
	if currentFilter == "Fav" then applyFilter(false) end
	updateStatus()
end

for i, f in ipairs(FRUITS) do
	local btn = new("TextButton", {
		Parent = grid,
		Name = f.name,
		LayoutOrder = i,
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.94,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
	}, { corner(12) })

	local isMythic = f.rarity == "Mythical"
	local st = stroke(isMythic and WHITE or (RARITY[f.rarity] or SOFT), 1, 0.6)
	st.Parent = btn
	if isMythic then
		local rg = new("UIGradient", {
			Parent = st,
			Color = seq(
				0, rgb(255, 80, 80),
				0.2, rgb(255, 200, 60),
				0.4, rgb(90, 255, 140),
				0.6, rgb(60, 200, 255),
				0.8, rgb(170, 90, 255),
				1, rgb(255, 80, 80)
			),
		})
		table.insert(rainbowStrokes, rg)
	end

	new("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.5),
		BackgroundColor3 = f.c1,
		BackgroundTransparency = 0.85,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, { corner(12), new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })

	local sc = new("UIScale", { Parent = btn })

	local shine = new("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(-0.4, 0.5),
		Size = UDim2.new(0.45, 0, 1, -14),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.75,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, { corner(), new("UIGradient", { Transparency = nseq(0, 1, 0.5, 0.3, 1, 1) }) })

	local logo = makeLogo(f, 44)
	logo.AnchorPoint = Vector2.new(0.5, 0)
	logo.Position = UDim2.new(0.5, 0, 0, 8)
	logo.Parent = btn

	local nameL = label(btn, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 56),
		Size = UDim2.new(1, -6, 0, 14),
		Text = f.name,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	textStroke(0.55).Parent = nameL
	label(btn, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 71),
		Size = UDim2.new(1, -6, 0, 10),
		Text = string.upper(f.rarity),
		Font = Enum.Font.GothamBlack,
		TextSize = 7,
		TextColor3 = RARITY[f.rarity] or SOFT,
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	local favB = new("TextButton", {
		Parent = btn,
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Text = "⭐",
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		TextTransparency = 0.75,
		AutoButtonColor = false,
		ZIndex = 6,
	})
	local favS = new("UIScale", { Parent = favB })

	-- علامة خضراء تظهر بمجرد فتح الفاكهة
	local check = new("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = GREEN,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 6,
	}, { corner() })
	label(check, {
		Size = UDim2.fromScale(1, 1),
		Text = "✓",
		TextSize = 10,
		TextColor3 = DARK,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 7,
	})

	bind(btn.MouseEnter, function()
		tween(sc, 0.3, { Scale = 1.05 }, Enum.EasingStyle.Back)
		tween(logo, 0.4, { Rotation = 12, Position = UDim2.new(0.5, 0, 0, 5) }, Enum.EasingStyle.Back)
		shine.Position = UDim2.fromScale(-0.4, 0.5)
		tween(shine, 0.6, { Position = UDim2.fromScale(1.4, 0.5) }, Enum.EasingStyle.Sine)
	end)
	bind(btn.MouseLeave, function()
		tween(sc, 0.25, { Scale = 1 })
		tween(logo, 0.4, { Rotation = 0, Position = UDim2.new(0.5, 0, 0, 8) }, Enum.EasingStyle.Back)
	end)
	bind(btn.Activated, function()
		press(sc)
		pulse(btn, f.c1)
		shine.Position = UDim2.fromScale(-0.4, 0.5)
		tween(shine, 0.5, { Position = UDim2.fromScale(1.4, 0.5) }, Enum.EasingStyle.Sine)
		selectFruit(f)
	end)
	bind(favB.Activated, function() toggleFav(f) end)

	cards[f] = { btn = btn, stroke = st, scale = sc, fav = favB, favScale = favS, check = check }
end

----------------------------------------------------------------------------------------------------
-- SEARCH + FILTER
----------------------------------------------------------------------------------------------------
local function popIn(list)
	for i, f in ipairs(list) do
		if i > 12 then break end
		local sc = cards[f].scale
		sc.Scale = 0.6
		task.delay((i - 1) * 0.025, function()
			tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end
end

applyFilter = function(pickFirst, animate)
	local q = string.lower(searchBox.Text):gsub("^%s+", ""):gsub("%s+$", "")
	clearBtn.Visible = q ~= ""
	local shown, starts, contains = {}, nil, nil
	for _, f in ipairs(FRUITS) do
		local n = string.lower(f.name)
		local passFilter = currentFilter == "All"
			or (currentFilter == "Fav" and favs[f.name] == true)
			or (currentFilter == "Unlocked" and isFruitUnlocked(f))
			or f.rarity == currentFilter
		local passSearch = q == "" or string.find(n, q, 1, true) ~= nil
		local hit = passFilter and passSearch
		cards[f].btn.Visible = hit
		if hit then
			table.insert(shown, f)
			if q ~= "" then
				if not starts and string.sub(n, 1, #q) == q then starts = f end
				if not contains then contains = f end
			end
		end
	end
	noResult.Visible = #shown == 0
	if #shown == 0 then
		if currentFilter == "Unlocked" then
			noResultText.Text = "No unlocked fruits yet"
			noResultSub.Text = "Select a fruit & press UNLOCK"
		elseif currentFilter == "Fav" and q == "" then
			noResultText.Text = "No favorites yet"
			noResultSub.Text = "Tap the ⭐ on a fruit card"
		else
			noResultText.Text = "No fruit found"
			noResultSub.Text = "Try another name or filter"
		end
	end
	grid.CanvasPosition = Vector2.new(0, 0)
	if animate then popIn(shown) end
	if q ~= "" and (pickFirst or starts) then selectFruit(starts or contains) end
end

bind(searchBox:GetPropertyChangedSignal("Text"), function() applyFilter(false, false) end)
bind(searchBox.Focused, function()
	tween(searchStroke, 0.25, { Color = ACC1, Transparency = 0, Thickness = 1.5 })
	tween(focusBar, 0.35, { Size = UDim2.new(1, -24, 0, 2) })
end)
bind(searchBox.FocusLost, function(enter)
	tween(searchStroke, 0.25, { Color = ACC2, Transparency = 0.5, Thickness = 1.2 })
	tween(focusBar, 0.3, { Size = UDim2.new(0, 0, 0, 2) })
	if enter then applyFilter(true, false) end
end)
bind(clearBtn.Activated, function()
	searchBox.Text = ""
	applyFilter(false, true)
end)

for key, c in pairs(chips) do
	bind(c.btn.Activated, function()
		currentFilter = key
		pulse(c.holder, nil, 11)
		renderChips()
		applyFilter(false, true)
	end)
end

bind(favBtn.Activated, function()
	if selected then
		press(favScale)
		toggleFav(selected)
	end
end)

----------------------------------------------------------------------------------------------------
-- UNLOCK BUTTONS
----------------------------------------------------------------------------------------------------
bind(unlockButton.btn.Activated, function()
	if not selected then
		task.spawn(function()
			local p = UDim2.fromOffset(10, SEARCH_Y)
			for i = 1, 4 do
				tween(searchFrame, 0.05, { Position = p + UDim2.fromOffset(i % 2 == 0 and -6 or 6, 0) }).Completed:Wait()
			end
			tween(searchFrame, 0.05, { Position = p })
		end)
		tween(searchStroke, 0.2, { Color = RED, Transparency = 0 })
		toast("👆  اختر فاكهة أولاً!", RED)
		return
	end

	local key = selected.name:lower()
	local plainKey = key:gsub("%s*%b()", ""):gsub("^%s+", ""):gsub("%s+$", "")
	unlockedFruits[key] = true
	if plainKey ~= "" then unlockedFruits[plainKey] = true end

	if cards[selected] then
		cards[selected].check.Visible = true
	end

	playUnlockAnimation(selected)
	scanShopNow()
	updateUnlockButtonVisual()
	updateStatus()
	toast("🔓 تم فتح بريم " .. selected.name .. "!", GOLD)
end)

-- زر ⚡ لفتح جميع البريمات دفعة واحدة
bind(unlockAllButton.btn.Activated, function()
	unlockAllActive = true
	for _, f in ipairs(FRUITS) do
		unlockedFruits[f.name:lower()] = true
		if cards[f] then cards[f].check.Visible = true end
	end
	scanShopNow()
	updateUnlockButtonVisual()
	updateStatus()
	toast("⚡ تم فتح جميع البريمات (OWNED)!", GOLD)
end)

----------------------------------------------------------------------------------------------------
-- MINIMIZE / CLOSE / DRAG
----------------------------------------------------------------------------------------------------
local minimized = false
bind(minBtn.Activated, function()
	minimized = not minimized
	press(minScale)
	pulse(minBtn, nil, 9)
	minLine.Visible = not minimized
	maxBox.Visible = minimized
	if minimized then
		tween(window, 0.45, { Size = UDim2.fromOffset(CONFIG.Width, BAR_H) })
		task.delay(0.35, function() if minimized then body.Visible = false end end)
	else
		body.Visible = true
		tween(window, 0.55, { Size = UDim2.fromOffset(CONFIG.Width, curHeight) }, Enum.EasingStyle.Back)
	end
end)

local closing = false
bind(closeBtn.Activated, function()
	if closing then return end
	closing = true
	press(closeScale)
	tween(uiScale, 0.4, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	task.delay(0.45, function()
		for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
		gui:Destroy()
	end)
end)

local dragging, dragStart, startPos = false, nil, nil
local function clampToScreen(pos)
	local vs = gui.AbsoluteSize
	local cx = math.clamp(vs.X * pos.X.Scale + pos.X.Offset, 40, math.max(41, vs.X - 40))
	local cy = math.clamp(vs.Y * pos.Y.Scale + pos.Y.Offset, 24, math.max(25, vs.Y - 24))
	return UDim2.fromOffset(cx, cy)
end

bind(bar.InputBegan, function(input)
	if isPointer(input) then
		dragging = true
		dragStart = input.Position
		startPos = clampToScreen(window.Position)
		window.Position = startPos
		tween(border, 0.2, { Thickness = 3 })
	end
end)
bind(UserInputService.InputChanged, function(input)
	if dragging and isMove(input) then
		local delta = input.Position - dragStart
		window.Position = clampToScreen(startPos + UDim2.fromOffset(delta.X, delta.Y))
	end
end)
bind(UserInputService.InputEnded, function(input)
	if dragging and isPointer(input) then
		dragging = false
		tween(border, 0.3, { Thickness = 2 })
	end
end)
bind(UserInputService.InputBegan, function(input, gp)
	if not gp and input.KeyCode == CONFIG.ToggleKey then
		window.Visible = not window.Visible
	end
end)

----------------------------------------------------------------------------------------------------
-- ANIMATION LOOP & RESPONSIVE
----------------------------------------------------------------------------------------------------
local clock, waveT, shineT = 0, 0, 0
bind(RunService.Heartbeat, function(dt)
	clock += dt
	borderGrad.Rotation = (borderGrad.Rotation + dt * 90) % 360
	mainGrad.Rotation = 125 + math.sin(clock * 0.5) * 20
	barLineGrad.Offset = Vector2.new(math.sin(clock * 0.8) * 0.3, 0)
	iconOrbGrad.Rotation = (iconOrbGrad.Rotation + dt * 60) % 360
	iconLabel.Rotation = math.sin(clock * 2) * 7
	iconScale.Scale = 1 + math.sin(clock * 2.6) * 0.05

	ringGrad.Rotation = (ringGrad.Rotation + dt * 200) % 360
	ring2Grad.Rotation = (ring2Grad.Rotation - dt * 120) % 360
	washGrad.Offset = Vector2.new(math.sin(clock * 0.9) * 0.15, 0)
	glowDisk.Size = UDim2.fromOffset(74 + math.sin(clock * 2) * 4, 74 + math.sin(clock * 2) * 4)

	for i, o in ipairs(orbiters) do
		local a = clock * 1.6 + (i - 1) * (math.pi * 2 / 3)
		o.Position = UDim2.new(0.5, math.cos(a) * 40, 0.5, math.sin(a) * 40)
	end
	for _, s in ipairs(stars) do
		s.obj.BackgroundTransparency = 0.55 + math.sin(clock * s.speed + s.phase) * 0.4
	end
	for _, g in ipairs(rainbowStrokes) do
		g.Rotation = (g.Rotation + dt * 120) % 360
	end
	if currentLogo and currentLogo.Parent then
		currentLogo.Position = UDim2.new(0.5, 0, 0.5, math.sin(clock * 2.2) * 3)
	end

	waveT += dt
	if selected and waveT > 1.2 then
		waveT = 0
		wave(selected.c1)
	end

	shineT += dt
	if shineT > 2.6 then
		shineT = 0
		sweepShine(unlockButton.shine)
		task.delay(0.3, function() sweepShine(unlockAllButton.shine) end)
	end
end)

local opened = false
local function applyLayout()
	local s, h = computeLayout()
	curHeight = h
	toastScale.Scale = s
	uiScale.Scale = s
	if not minimized then window.Size = UDim2.fromOffset(CONFIG.Width, h) end
	window.Position = clampToScreen(window.Position)
end

bind(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
	if opened and not closing then applyLayout() end
end)

----------------------------------------------------------------------------------------------------
-- INTRO & OPEN
----------------------------------------------------------------------------------------------------
local function playIntro()
	local s = computeLayout()
	local group = new("CanvasGroup", {
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(340, 130),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
	})
	local groupScale = new("UIScale", { Parent = group, Scale = s })

	local row = new("Frame", {
		Parent = group,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local letters = {}
	local text = CONFIG.Title
	for i = 1, #text do
		local ch = string.sub(text, i, i)
		local w = ch == " " and 12 or textWidth(ch, 34, Enum.Font.FredokaOne) + 1
		local holder = new("Frame", {
			Parent = row,
			Size = UDim2.fromOffset(w, 56),
			BackgroundTransparency = 1,
			LayoutOrder = i,
		})
		if ch ~= " " then
			local l = label(holder, {
				Position = UDim2.fromOffset(0, -40),
				Size = UDim2.fromScale(1, 1),
				Text = ch,
				Font = Enum.Font.FredokaOne,
				TextSize = 34,
				TextTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			local ls = new("UIStroke", { Parent = l, Color = rgb(5, 15, 45), Thickness = 2.5, Transparency = 1 })
			new("UIGradient", { Parent = l, Rotation = 90, Color = ColorSequence.new(WHITE, (i % 2 == 0) and GOLD or ACC1) })
			table.insert(letters, { l = l, s = ls })
		end
	end

	local track = new("Frame", {
		Parent = group,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 82),
		Size = UDim2.fromOffset(180, 5),
		BackgroundColor3 = rgb(25, 40, 80),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
	}, { corner() })
	local fill = new("Frame", {
		Parent = track,
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	}, { corner(), new("UIGradient", { Color = seq(0, ACC1, 0.5, GOLD, 1, ACC3) }) })
	local sub = label(group, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 94),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Loading permanent fruits...",
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = SOFT,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	for i, item in ipairs(letters) do
		task.delay((i - 1) * 0.04, function()
			tween(item.l, 0.55, { Position = UDim2.fromOffset(0, 0), TextTransparency = 0 }, Enum.EasingStyle.Back)
			tween(item.s, 0.55, { Transparency = 0 })
		end)
	end
	tween(sub, 0.4, { TextTransparency = 0 })
	tween(fill, 1.0, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

	task.wait(1.1)
	sub.Text = "Ready!"
	task.wait(0.2)
	tween(group, 0.35, { GroupTransparency = 1 })
	tween(groupScale, 0.35, { Scale = s * 1.12 })
	task.wait(0.35)
	group:Destroy()
end

local function openWindow()
	local s, h = computeLayout()
	curHeight = h
	toastScale.Scale = s
	window.Size = UDim2.fromOffset(CONFIG.Width, h)
	tween(uiScale, 0.7, { Scale = s }, Enum.EasingStyle.Back)
	task.delay(0.3, function() popIn(FRUITS) end)
	task.delay(0.7, function() opened = true end)
end

renderChips()
updateStatus()
task.wait()
if CONFIG.ShowIntro then playIntro() end
openWindow()
