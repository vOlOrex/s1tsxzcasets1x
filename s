local print = function() end
local warn = function() end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
while not player do
	task.wait(0.1)
	player = Players.LocalPlayer
end

local pg = player:WaitForChild("PlayerGui")
if pg:FindFirstChild("PermUnlockerEmber") then
	pg.PermUnlockerEmber:Destroy()
end

----------------------------------------------------------------------------------------------------
-- PERM UNLOCKER ENGINE (OWNED BADGE CONVERTER)
----------------------------------------------------------------------------------------------------
local convertedCache = {}
local unlockedFruits = {} -- [lowerName] = true
local unlockAllActive = false

local function convertToOwned(priceElement)
	if not priceElement or not priceElement.Parent or convertedCache[priceElement] then
		return
	end

	local parent = priceElement.Parent
	local parentName = parent.Name:lower()

	if parentName:find("health") or parentName:find("energy") or parentName:find("stat") or
		parentName:find("hud") or parentName:find("move") or parentName:find("skill") or
		parentName:find("requirement") or parentName:find("fury") or parentName:find("mastery") or
		parentName:find("level") then
		return
	end

	if priceElement.AbsoluteSize.X < 40 or priceElement.AbsoluteSize.Y < 15 then
		return
	end

	local templateOwnedContainer = nil
	for _, desc in ipairs(pg:GetDescendants()) do
		if desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
			for _, child in ipairs(desc:GetChildren()) do
				if (child:IsA("TextLabel") or child:IsA("TextButton")) and child.Text:upper():find("OWNED") then
					templateOwnedContainer = desc
					break
				end
			end
			if templateOwnedContainer then
				break
			end
		end
	end

	if templateOwnedContainer then
		if priceElement:FindFirstChild("ClonedOwnedBadge") then
			convertedCache[priceElement] = true
			return
		end

		priceElement.Text = ""
		priceElement.BackgroundTransparency = 1

		for _, child in ipairs(priceElement:GetChildren()) do
			if child.Name ~= "ClonedOwnedBadge" then
				pcall(function() child.Visible = false end)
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
				child.Text = "(OWNED)"
				child.TextColor3 = Color3.fromRGB(255, 204, 0)
				child.BackgroundTransparency = 1
				child.Visible = true
				child.ZIndex = clonedBadge.ZIndex + 1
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
			if sibling ~= priceElement and (sibling:IsA("ImageLabel") or sibling:IsA("ImageButton")) then
				local sName = sibling.Name:lower()
				if sName:find("robux") or sName:find("icon") or sName:find("coin") or sName:find("currency") then
					sibling.Visible = false
				end
			end
		end
	end

	convertedCache[priceElement] = true
end

local function matchesUnlockedFruit(guiElement)
	if unlockAllActive then
		return true
	end
	if not next(unlockedFruits) then
		return false
	end

	local card = guiElement
	for _ = 1, 5 do
		if not card or not card.Parent then
			break
		end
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

local function isShopPrice(guiElement)
	if not guiElement or convertedCache[guiElement] then
		return false
	end
	if not guiElement:IsA("TextLabel") and not guiElement:IsA("TextButton") then
		return false
	end

	local txt = guiElement.Text
	if not txt or txt == "" or txt:upper():find("OWNED") then
		return false
	end

	local cleaned = txt:gsub("%D", "")
	if cleaned ~= "" and tonumber(cleaned) then
		local ancestor = guiElement
		local inSkillsOrHud = false

		for _ = 1, 8 do
			if ancestor.Parent then
				ancestor = ancestor.Parent
				local aName = ancestor.Name:lower()
				if aName:find("skill") or aName:find("mastery") or aName:find("hud") or
					aName:find("dragon") or aName:find("fury") or aName:find("combat") or
					aName:find("ability") or aName:find("stat") or aName:find("permunlockerember") then
					inSkillsOrHud = true
					break
				end
			else
				break
			end
		end

		if inSkillsOrHud then
			return false
		end

		local parent = guiElement.Parent
		if parent then
			local pName = parent.Name:lower()
			if pName:find("health") or pName:find("energy") or pName:find("stat") or
				pName:find("hud") or pName:find("move") or pName:find("skill") or
				pName:find("requirement") or pName:find("fury") or pName:find("mastery") or
				pName:find("level") or pName:find("z") or pName:find("x") or pName:find("c") or pName:find("v") or pName:find("f") then
				return false
			end
			return matchesUnlockedFruit(guiElement)
		end
	end
	return false
end

local function scanShopNow()
	pcall(function()
		for _, guiElement in ipairs(pg:GetDescendants()) do
			if isShopPrice(guiElement) then
				convertToOwned(guiElement)
			end
		end
	end)
end

task.spawn(function()
	while true do
		if unlockAllActive or next(unlockedFruits) then
			scanShopNow()
		end
		task.wait(0.3)
	end
end)

pg.DescendantAdded:Connect(function(descendant)
	if not unlockAllActive and not next(unlockedFruits) then
		return
	end
	task.wait(0.05)
	pcall(function()
		if isShopPrice(descendant) then
			convertToOwned(descendant)
		end
	end)
end)

----------------------------------------------------------------------------------------------------
-- THEME & FRUITS DATA (In-Game ItemConfig Sprites + Fruit Emojis)
----------------------------------------------------------------------------------------------------
local C = {
	bg = Color3.fromRGB(14, 9, 8),
	panel = Color3.fromRGB(27, 17, 14),
	line = Color3.fromRGB(82, 50, 38),
	ember = Color3.fromRGB(255, 106, 43),
	gold = Color3.fromRGB(255, 194, 71),
	rose = Color3.fromRGB(255, 61, 110),
	green = Color3.fromRGB(79, 209, 161),
	tx = Color3.fromRGB(255, 244, 232),
	mut = Color3.fromRGB(184, 155, 138),
	dark = Color3.fromRGB(22, 10, 6),
	white = Color3.new(1, 1, 1),
}

local RARITY = {
	Common = Color3.fromRGB(201, 191, 180),
	Uncommon = Color3.fromRGB(79, 209, 161),
	Rare = Color3.fromRGB(77, 163, 255),
	Legendary = Color3.fromRGB(255, 194, 71),
	Mythical = Color3.fromRGB(255, 61, 110),
}

local RARITY_RANK = { Mythical = 5, Legendary = 4, Rare = 3, Uncommon = 2, Common = 1 }

local META = {
	["dragon (east)"] = { emoji = "🐉", col = Color3.fromRGB(255, 110, 65), c2 = Color3.fromRGB(170, 25, 50) },
	["dragon (west)"] = { emoji = "🐲", col = Color3.fromRGB(110, 225, 135), c2 = Color3.fromRGB(30, 110, 90) },
	["dragon"]        = { emoji = "🐉", col = Color3.fromRGB(255, 93, 77), c2 = Color3.fromRGB(160, 25, 45) },
	["kitsune"]       = { emoji = "🦊", col = Color3.fromRGB(120, 200, 255), c2 = Color3.fromRGB(240, 100, 190) },
	["control"]       = { emoji = "🎮", col = Color3.fromRGB(165, 220, 255), c2 = Color3.fromRGB(70, 100, 195) },
	["magnet"]        = { emoji = "🧲", col = Color3.fromRGB(255, 105, 115), c2 = Color3.fromRGB(85, 115, 245) },
	["tiger"]         = { emoji = "🐯", col = Color3.fromRGB(255, 195, 90), c2 = Color3.fromRGB(215, 110, 35) },
	["yeti"]          = { emoji = "⛄", col = Color3.fromRGB(220, 245, 255), c2 = Color3.fromRGB(130, 185, 235) },
	["spirit"]        = { emoji = "🔮", col = Color3.fromRGB(245, 155, 255), c2 = Color3.fromRGB(115, 70, 245) },
	["gas"]           = { emoji = "☁️", col = Color3.fromRGB(175, 255, 195), c2 = Color3.fromRGB(70, 165, 115) },
	["venom"]         = { emoji = "☠️", col = Color3.fromRGB(170, 90, 255), c2 = Color3.fromRGB(75, 20, 120) },
	["shadow"]        = { emoji = "👤", col = Color3.fromRGB(130, 95, 185), c2 = Color3.fromRGB(25, 15, 45) },
	["dough"]         = { emoji = "🍩", col = Color3.fromRGB(255, 158, 199), c2 = Color3.fromRGB(215, 130, 90) },
	["mammoth"]       = { emoji = "🐘", col = Color3.fromRGB(205, 165, 130), c2 = Color3.fromRGB(105, 75, 55) },
	["t-rex"]         = { emoji = "🦖", col = Color3.fromRGB(145, 225, 110), c2 = Color3.fromRGB(40, 115, 60) },
	["gravity"]       = { emoji = "🌌", col = Color3.fromRGB(165, 115, 255), c2 = Color3.fromRGB(35, 20, 90) },
	["blizzard"]      = { emoji = "❄️", col = Color3.fromRGB(143, 227, 255), c2 = Color3.fromRGB(80, 145, 220) },
	["pain"]          = { emoji = "💢", col = Color3.fromRGB(255, 135, 170), c2 = Color3.fromRGB(165, 30, 85) },
	["lightning"]     = { emoji = "⚡", col = Color3.fromRGB(255, 245, 120), c2 = Color3.fromRGB(75, 135, 245) },
	["portal"]        = { emoji = "🌀", col = Color3.fromRGB(145, 115, 255), c2 = Color3.fromRGB(40, 185, 245) },
	["phoenix"]       = { emoji = "🕊️", col = Color3.fromRGB(115, 225, 255), c2 = Color3.fromRGB(245, 185, 70) },
	["sound"]         = { emoji = "🎵", col = Color3.fromRGB(145, 255, 225), c2 = Color3.fromRGB(85, 85, 245) },
	["spider"]        = { emoji = "🕷️", col = Color3.fromRGB(155, 145, 185), c2 = Color3.fromRGB(45, 35, 65) },
	["creation"]      = { emoji = "🌟", col = Color3.fromRGB(255, 154, 61), c2 = Color3.fromRGB(95, 175, 245) },
	["love"]          = { emoji = "💖", col = Color3.fromRGB(255, 155, 205), c2 = Color3.fromRGB(240, 65, 140) },
	["buddha"]        = { emoji = "🧘", col = Color3.fromRGB(255, 211, 92), c2 = Color3.fromRGB(220, 145, 35) },
	["quake"]         = { emoji = "💥", col = Color3.fromRGB(190, 150, 255), c2 = Color3.fromRGB(110, 155, 245) },
	["magma"]         = { emoji = "🌋", col = Color3.fromRGB(255, 84, 40), c2 = Color3.fromRGB(140, 25, 20) },
	["ghost"]         = { emoji = "👻", col = Color3.fromRGB(215, 215, 255), c2 = Color3.fromRGB(125, 115, 210) },
	["rubber"]        = { emoji = "🎈", col = Color3.fromRGB(255, 111, 168), c2 = Color3.fromRGB(210, 45, 85) },
	["light"]         = { emoji = "✨", col = Color3.fromRGB(255, 243, 160), c2 = Color3.fromRGB(245, 185, 50) },
	["diamond"]       = { emoji = "💎", col = Color3.fromRGB(155, 235, 255), c2 = Color3.fromRGB(75, 130, 245) },
	["eagle"]         = { emoji = "🦅", col = Color3.fromRGB(235, 190, 130), c2 = Color3.fromRGB(130, 85, 45) },
	["dark"]          = { emoji = "🌑", col = Color3.fromRGB(120, 80, 175), c2 = Color3.fromRGB(25, 15, 45) },
	["sand"]          = { emoji = "⏳", col = Color3.fromRGB(240, 180, 74), c2 = Color3.fromRGB(190, 140, 65) },
	["ice"]           = { emoji = "🧊", col = Color3.fromRGB(92, 199, 255), c2 = Color3.fromRGB(65, 155, 230) },
	["flame"]         = { emoji = "🔥", col = Color3.fromRGB(255, 122, 46), c2 = Color3.fromRGB(225, 55, 25) },
	["spike"]         = { emoji = "🌵", col = Color3.fromRGB(130, 225, 115), c2 = Color3.fromRGB(35, 130, 65) },
	["smoke"]         = { emoji = "💨", col = Color3.fromRGB(215, 215, 230), c2 = Color3.fromRGB(110, 110, 130) },
	["bomb"]          = { emoji = "💣", col = Color3.fromRGB(138, 138, 160), c2 = Color3.fromRGB(35, 35, 45) },
	["spring"]        = { emoji = "🌸", col = Color3.fromRGB(255, 175, 215), c2 = Color3.fromRGB(220, 85, 150) },
	["blade"]         = { emoji = "🗡️", col = Color3.fromRGB(215, 225, 240), c2 = Color3.fromRGB(80, 90, 120) },
	["spin"]          = { emoji = "🌪️", col = Color3.fromRGB(207, 210, 224), c2 = Color3.fromRGB(65, 115, 210) },
	["rocket"]        = { emoji = "🚀", col = Color3.fromRGB(255, 135, 65), c2 = Color3.fromRGB(190, 35, 35) },
}

-- { name, rarity, col, emoji, image, rectOffset, rectSize, c2 }
local FRUITS = {
	{"Blizzard", "Legendary", C.ember, "❄️", nil, nil, nil, C.panel},
	{"Creation", "Legendary", C.ember, "🌟", nil, nil, nil, C.panel},
	{"Rubber",   "Rare",      C.ember, "🎈", nil, nil, nil, C.panel},
	{"Ice",      "Uncommon",  C.ember, "🧊", nil, nil, nil, C.panel},
	{"Sand",     "Uncommon",  C.ember, "⏳", nil, nil, nil, C.panel},
	{"Buddha",   "Legendary", C.ember, "🧘", nil, nil, nil, C.panel},
	{"Dough",    "Mythical",  C.ember, "🍩", nil, nil, nil, C.panel},
	{"Dragon",   "Mythical",  C.ember, "🐉", nil, nil, nil, C.panel},
	{"Light",    "Rare",      C.ember, "✨", nil, nil, nil, C.panel},
	{"Flame",    "Rare",      C.ember, "🔥", nil, nil, nil, C.panel},
	{"Magma",    "Rare",      C.ember, "🌋", nil, nil, nil, C.panel},
	{"Quake",    "Legendary", C.ember, "💥", nil, nil, nil, C.panel},
	{"Venom",    "Mythical",  C.ember, "☠️", nil, nil, nil, C.panel},
	{"Spin",     "Common",    C.ember, "🌪️", nil, nil, nil, C.panel},
	{"Bomb",     "Common",    C.ember, "💣", nil, nil, nil, C.panel},
}

local function applyMeta(entry)
	local m = META[entry[1]:lower()]
	if m then
		entry[3] = m.col
		entry[4] = m.emoji
		entry[8] = m.c2
	else
		entry[4] = entry[4] or "🍎"
		entry[8] = entry[8] or C.panel
	end
end

for _, f in ipairs(FRUITS) do
	applyMeta(f)
end

-- Load official fruit sprites from ItemConfig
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
					local sprite = physical.Display.Sprite
					local item = {
						name,
						rarity,
						RARITY[rarity] or C.ember,
						"🍎",
						sprite.Image,
						sprite.ImageRectOffset or Vector2.zero,
						sprite.ImageRectSize or Vector2.zero,
						C.panel,
					}
					applyMeta(item)
					table.insert(dynamicList, item)
				end
			end
		end
		if #dynamicList > 0 then
			FRUITS = dynamicList
		end
	end
end)

table.sort(FRUITS, function(a, b)
	local ra, rb = RARITY_RANK[a[2]] or 0, RARITY_RANK[b[2]] or 0
	if ra ~= rb then
		return ra > rb
	end
	return a[1] < b[1]
end)

local TABS = {
	{"All",       "🍎", "All Fruits"},
	{"Unlocked",  "🔓", "Unlocked"},
	{"Fav",       "⭐", "Favorites"},
	{"Mythical",  "🔥", "Mythical"},
	{"Legendary", "💎", "Legendary"},
	{"Rare",      "🔮", "Rare"},
	{"Uncommon",  "🍃", "Uncommon"},
	{"Common",    "⚪", "Common"},
}

----------------------------------------------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------------------------------------------
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function corner(p, r)
	return new("UICorner", { CornerRadius = r or UDim.new(0, 10) }, p)
end
local function stroke(p, c, t, tr)
	return new("UIStroke", {
		Color = c,
		Thickness = t or 1,
		Transparency = tr or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, p)
end
local function grad(p, c1, c2, rot)
	return new("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rot or 0 }, p)
end
local function tween(o, t, props, style, dir)
	local tw = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function text(props, parent)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Enum.Font.GothamBold
	props.TextColor3 = props.TextColor3 or C.tx
	return new("TextLabel", props, parent)
end
local function circle(props, parent)
	local f = new("Frame", props, parent)
	corner(f, UDim.new(1, 0))
	return f
end

local function makeFruitArt(f, px, parent, zIdx)
	local holder = new("Frame", {
		Size = UDim2.fromOffset(px, px),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = zIdx or 4,
	}, parent)
	corner(holder, UDim.new(1, 0))
	grad(holder, f[3], f[8] or C.panel, 45)
	stroke(holder, f[3]:Lerp(C.white, 0.45), math.max(1, px / 26), 0.15)

	if f[5] and f[5] ~= "" then
		local pad = math.max(3, math.floor(px * 0.16))
		local img = new("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = f[5],
			ImageRectOffset = f[6] or Vector2.zero,
			ImageRectSize = f[7] or Vector2.zero,
			ZIndex = (zIdx or 4) + 1,
		}, holder)
		new("UIPadding", {
			PaddingTop = UDim.new(0, pad),
			PaddingBottom = UDim.new(0, pad),
			PaddingLeft = UDim.new(0, pad),
			PaddingRight = UDim.new(0, pad),
		}, img)
	else
		text({
			Size = UDim2.fromScale(1, 1),
			Text = f[4] or "🍎",
			TextSize = math.floor(px * 0.56),
			ZIndex = (zIdx or 4) + 1,
		}, holder)
	end
	return holder
end

----------------------------------------------------------------------------------------------------
-- ROOT
----------------------------------------------------------------------------------------------------
local gui = new("ScreenGui", {
	Name = "PermUnlockerEmber",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, pg)
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
pcall(function() if protectgui then protectgui(gui) end end)

local fx = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100 }, gui)

local main = new("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(560, 340),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = C.bg,
	ClipsDescendants = true,
}, gui)
corner(main, UDim.new(0, 18))
grad(main, Color3.fromRGB(30, 17, 13), Color3.fromRGB(12, 8, 10), 120)

local uiScale = new("UIScale", { Scale = 0.01 }, main)
local function fitScale()
	local cam = workspace.CurrentCamera
	return cam and math.clamp(cam.ViewportSize.X / 640, 0.5, 1) or 1
end

local borderStroke = stroke(main, C.white, 2.5)
local borderGrad = new("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.ember),
		ColorSequenceKeypoint.new(0.33, C.rose),
		ColorSequenceKeypoint.new(0.66, C.gold),
		ColorSequenceKeypoint.new(1, C.ember),
	}),
}, borderStroke)

local pLayer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true }, main)

----------------------------------------------------------------------------------------------------
-- TITLE BAR
----------------------------------------------------------------------------------------------------
local header = new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1 }, main)
local logo = new("Frame", {
	Size = UDim2.fromOffset(22, 22),
	Position = UDim2.fromOffset(25, 22),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Rotation = 45,
	BackgroundColor3 = C.ember,
}, header)
corner(logo, UDim.new(0, 6))
grad(logo, C.gold, C.rose, 45)
text({ Size = UDim2.fromScale(1, 1), Text = "🔓", TextSize = 12, Rotation = -45 }, logo)

local title = text({
	Size = UDim2.fromOffset(210, 20),
	Position = UDim2.fromOffset(46, 5),
	Text = "PERM UNLOCKER",
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
}, header)
local titleGrad = grad(title, C.gold, C.rose, 0)

text({
	Size = UDim2.fromOffset(220, 13),
	Position = UDim2.fromOffset(46, 26),
	Text = "Ember Royal Shop Unlocker  •  v5.0",
	TextSize = 10,
	Font = Enum.Font.Gotham,
	TextColor3 = C.mut,
	TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local function hBtn(txt, x, col)
	local b = new("TextButton", {
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, x, 0, 8),
		BackgroundColor3 = col,
		BackgroundTransparency = 0.82,
		Text = txt,
		TextColor3 = C.tx,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
	}, header)
	corner(b, UDim.new(0, 9))
	b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.25, Size = UDim2.fromOffset(30, 30) }) end)
	b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.82, Size = UDim2.fromOffset(28, 28) }) end)
	return b
end
local minB, closeB = hBtn("–", -72, C.gold), hBtn("×", -38, C.rose)

local body = new("Frame", { Size = UDim2.new(1, 0, 1, -44), Position = UDim2.fromOffset(0, 44), BackgroundTransparency = 1 }, main)

----------------------------------------------------------------------------------------------------
-- SIDEBAR
----------------------------------------------------------------------------------------------------
local side = new("Frame", {
	Size = UDim2.fromOffset(46, 288),
	Position = UDim2.fromOffset(8, 0),
	BackgroundColor3 = C.panel,
	BackgroundTransparency = 0.1,
}, body)
corner(side, UDim.new(0, 14))
stroke(side, C.line, 1, 0.3)

local sideScroll = new("ScrollingFrame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, #TABS * 35 + 12),
	BorderSizePixel = 0,
}, side)

local indicator = new("Frame", {
	Size = UDim2.fromOffset(4, 22),
	Position = UDim2.fromOffset(-1, 11),
	BackgroundColor3 = C.ember,
}, sideScroll)
corner(indicator, UDim.new(1, 0))
grad(indicator, C.gold, C.rose, 90)
local tabBtns = {}

----------------------------------------------------------------------------------------------------
-- SHOWCASE
----------------------------------------------------------------------------------------------------
local show = new("Frame", {
	Size = UDim2.fromOffset(200, 288),
	Position = UDim2.fromOffset(60, 0),
	BackgroundColor3 = C.panel,
	BackgroundTransparency = 0.05,
}, body)
corner(show, UDim.new(0, 16))
grad(show, Color3.fromRGB(40, 22, 16), Color3.fromRGB(17, 10, 10), 90)
stroke(show, C.line, 1, 0.2)

local stage = new("Frame", { Size = UDim2.fromOffset(200, 150), BackgroundTransparency = 1, ClipsDescendants = true }, show)
local glows = {}
for i, sz in ipairs({ 150, 118, 90 }) do
	glows[i] = circle({
		Size = UDim2.fromOffset(sz, sz),
		Position = UDim2.fromOffset(100, 76),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = C.ember,
		BackgroundTransparency = 0.72 + i * 0.08,
	}, stage)
end
local ringGrads = {}
for i, sz in ipairs({ 112, 136 }) do
	local r = circle({
		Size = UDim2.fromOffset(sz, sz),
		Position = UDim2.fromOffset(100, 76),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
	}, stage)
	local st = stroke(r, C.white, 2 - i * 0.4)
	ringGrads[i] = new("UIGradient", {
		Color = ColorSequence.new(C.ember),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
	}, st)
end

local orbHolder = new("Frame", {
	Size = UDim2.fromOffset(78, 78),
	Position = UDim2.fromOffset(100, 76),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	ZIndex = 5,
}, stage)

local orbiters = {}
for i = 1, 3 do
	orbiters[i] = circle({
		Size = UDim2.fromOffset(i == 2 and 5 or 7, i == 2 and 5 or 7),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = C.white,
		ZIndex = 6,
	}, stage)
end

local nameLbl = text({ Size = UDim2.new(1, -16, 0, 26), Position = UDim2.fromOffset(8, 152), Text = "", TextSize = 21 }, show)
local tag = new("TextLabel", {
	Size = UDim2.fromOffset(80, 18),
	Position = UDim2.fromOffset(60, 182),
	Font = Enum.Font.GothamBlack,
	TextSize = 10,
	TextColor3 = C.dark,
	Text = "",
}, show)
corner(tag, UDim.new(1, 0))

local sub = text({
	Size = UDim2.new(1, -16, 0, 14),
	Position = UDim2.fromOffset(8, 204),
	Text = "",
	TextSize = 10,
	Font = Enum.Font.Gotham,
	TextColor3 = C.mut,
}, show)

local unlockBtn = new("TextButton", {
	Size = UDim2.fromOffset(104, 36),
	Position = UDim2.fromOffset(10, 240),
	BackgroundColor3 = C.ember,
	Text = "🔓 UNLOCK",
	TextSize = 13,
	Font = Enum.Font.GothamBlack,
	TextColor3 = C.dark,
	AutoButtonColor = false,
	ClipsDescendants = true,
}, show)
corner(unlockBtn, UDim.new(0, 11))
local unlockGrad = grad(unlockBtn, C.gold, C.rose, 0)
local shine = new("Frame", {
	Size = UDim2.fromOffset(26, 70),
	Position = UDim2.fromOffset(-40, -15),
	Rotation = 20,
	BackgroundColor3 = C.white,
	BackgroundTransparency = 0.65,
	BorderSizePixel = 0,
}, unlockBtn)

local function sq(txt, x)
	local b = new("TextButton", {
		Size = UDim2.fromOffset(34, 36),
		Position = UDim2.fromOffset(x, 240),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.9,
		Text = txt,
		TextSize = 16,
		TextColor3 = C.gold,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
	}, show)
	corner(b, UDim.new(0, 11))
	stroke(b, C.line, 1)
	b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.7 }) end)
	b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.9 }) end)
	return b
end
local allUnlockBtn, favBtn = sq("⚡", 120), sq("★", 158)

----------------------------------------------------------------------------------------------------
-- RIGHT PANEL
----------------------------------------------------------------------------------------------------
local right = new("Frame", { Size = UDim2.fromOffset(284, 288), Position = UDim2.fromOffset(268, 0), BackgroundTransparency = 1 }, body)
local resLbl = text({
	Size = UDim2.new(1, 0, 0, 16),
	Text = "",
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = C.gold,
}, right)

local search = new("TextBox", {
	Size = UDim2.new(1, 0, 0, 30),
	Position = UDim2.fromOffset(0, 20),
	BackgroundColor3 = C.panel,
	Text = "",
	PlaceholderText = "🔍  Search a fruit...",
	PlaceholderColor3 = C.mut,
	TextColor3 = C.tx,
	TextSize = 12,
	Font = Enum.Font.Gotham,
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, right)
corner(search, UDim.new(0, 10))
new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, search)
local sStroke = stroke(search, C.line, 1)
search.Focused:Connect(function() tween(sStroke, 0.2, { Color = C.ember, Thickness = 2 }) end)
search.FocusLost:Connect(function() tween(sStroke, 0.2, { Color = C.line, Thickness = 1 }) end)

local grid = new("ScrollingFrame", {
	Size = UDim2.new(1, 0, 0, 206),
	Position = UDim2.fromOffset(0, 56),
	BackgroundTransparency = 1,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = C.ember,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	BorderSizePixel = 0,
}, right)
new("UIGridLayout", {
	CellSize = UDim2.fromOffset(88, 92),
	CellPadding = UDim2.fromOffset(6, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)
new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6) }, grid)

local foot = new("Frame", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 266), BackgroundTransparency = 1 }, right)
local pulseDot = circle({ Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(2, 7), BackgroundColor3 = C.ember }, foot)
local statusLbl = text({
	Size = UDim2.fromOffset(106, 22),
	Position = UDim2.fromOffset(16, 0),
	Text = "Perm Unlocker",
	TextSize = 10,
	Font = Enum.Font.Gotham,
	TextColor3 = C.mut,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, foot)
local barBg = circle({ Size = UDim2.fromOffset(66, 5), Position = UDim2.fromOffset(126, 8), BackgroundColor3 = C.white, BackgroundTransparency = 0.9 }, foot)
local barFill = circle({ Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.ember }, barBg)
grad(barFill, C.gold, C.rose, 0)

local clearB = new("TextButton", {
	Size = UDim2.fromOffset(46, 20),
	Position = UDim2.fromOffset(198, 1),
	BackgroundColor3 = C.rose,
	BackgroundTransparency = 0.8,
	Text = "Clear",
	TextSize = 10,
	Font = Enum.Font.GothamBold,
	TextColor3 = Color3.fromRGB(255, 150, 170),
	AutoButtonColor = false,
}, foot)
corner(clearB, UDim.new(0, 7))
stroke(clearB, C.rose, 1, 0.2)
local favCount = text({ Size = UDim2.fromOffset(36, 22), Position = UDim2.fromOffset(248, 0), Text = "★ 0", TextSize = 12, TextColor3 = C.gold }, foot)

----------------------------------------------------------------------------------------------------
-- STATE, ANIMATION & UNLOCK LOGIC
----------------------------------------------------------------------------------------------------
local selected, filter, query, favs = 1, "All", "", {}
local cards, pulsers, typeToken = {}, {}, 0
local currentOrb = nil

local function isFruitUnlocked(f)
	if unlockAllActive then
		return true
	end
	return unlockedFruits[f[1]:lower()] == true
end

local function unlockedCount()
	if unlockAllActive then
		return #FRUITS
	end
	local n = 0
	for _ in pairs(unlockedFruits) do
		n += 1
	end
	return n
end

local function countFavs()
	local k = 0
	for _ in pairs(favs) do
		k += 1
	end
	return k
end

local function toast(msg, col)
	local t = new("Frame", {
		Size = UDim2.fromOffset(math.clamp(#msg * 7 + 44, 150, 320), 30),
		Position = UDim2.new(0.5, 0, 1, 40),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = C.dark,
		ZIndex = 30,
	}, main)
	corner(t, UDim.new(0, 15))
	stroke(t, col or C.ember, 1.5)
	text({ Size = UDim2.fromScale(1, 1), Text = msg, TextSize = 12, ZIndex = 31 }, t)
	tween(t, 0.4, { Position = UDim2.new(0.5, 0, 1, -14) }, Enum.EasingStyle.Back)
	task.delay(1.8, function()
		if t.Parent then
			tween(t, 0.3, { Position = UDim2.new(0.5, 0, 1, 40) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Connect(function()
				if t.Parent then t:Destroy() end
			end)
		end
	end)
end

local function playUnlockAnimation(f)
	local overlay = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.bg,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 45,
	}, main)

	local shock = circle({
		Size = UDim2.fromOffset(50, 50),
		Position = UDim2.fromScale(0.5, 0.42),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 46,
	}, overlay)
	local shockSt = stroke(shock, C.gold, 4, 0)

	local art = makeFruitArt(f, 84, overlay, 48)
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromScale(0.5, 0.42)
	art.Size = UDim2.fromOffset(10, 10)
	art.Rotation = -180

	local emojiBadge = text({
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -6, 0, -4),
		Text = f[4] or "🍎",
		TextSize = 18,
		ZIndex = 50,
	}, art)
	emojiBadge.Rotation = 0

	for i = 1, 14 do
		local sp = circle({
			Size = UDim2.fromOffset(6, 6),
			Position = UDim2.fromScale(0.5, 0.42),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = (i % 2 == 0) and C.gold or f[3],
			ZIndex = 47,
		}, overlay)
		local ang = (i / 14) * math.pi * 2
		local dist = math.random(65, 105)
		task.delay(0.12, function()
			if sp.Parent then
				tween(sp, 0.65, {
					Position = UDim2.new(0.5, math.cos(ang) * dist, 0.42, math.sin(ang) * dist),
					Size = UDim2.fromOffset(2, 2),
					BackgroundTransparency = 1,
				})
			end
		end)
	end

	text({
		Size = UDim2.new(1, -20, 0, 28),
		Position = UDim2.new(0, 10, 0.62, 0),
		Text = "🔓 UNLOCKED!",
		TextSize = 24,
		Font = Enum.Font.GothamBlack,
		TextColor3 = C.gold,
		ZIndex = 49,
	}, overlay)

	text({
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0.71, 0),
		Text = (f[4] or "🍎") .. "  " .. f[1] .. " Fruit  •  OWNED",
		TextSize = 13,
		TextColor3 = C.tx,
		ZIndex = 49,
	}, overlay)

	tween(art, 0.5, { Size = UDim2.fromOffset(84, 84), Rotation = 0 }, Enum.EasingStyle.Back)
	tween(shock, 0.75, { Size = UDim2.fromOffset(200, 200) }, Enum.EasingStyle.Quad)
	tween(shockSt, 0.75, { Transparency = 1, Thickness = 1 })

	task.delay(1.3, function()
		if overlay.Parent then
			tween(overlay, 0.25, { BackgroundTransparency = 1 }).Completed:Connect(function()
				if overlay.Parent then overlay:Destroy() end
			end)
		end
	end)
end

local function refreshProgress()
	local cnt = unlockedCount()
	local total = math.max(1, #FRUITS)
	tween(barFill, 0.35, { Size = UDim2.fromScale(math.clamp(cnt / total, 0, 1), 1) })
	if unlockAllActive then
		statusLbl.Text = "All Unlocked (" .. cnt .. "/" .. #FRUITS .. ")"
	elseif selected and FRUITS[selected] and isFruitUnlocked(FRUITS[selected]) then
		statusLbl.Text = FRUITS[selected][1] .. " • Unlocked"
	else
		statusLbl.Text = cnt .. "/" .. #FRUITS .. " unlocked"
	end
end

local function updateUnlockVisual()
	local f = FRUITS[selected]
	if f and isFruitUnlocked(f) then
		unlockBtn.Text = "✅ UNLOCKED"
		unlockGrad.Color = ColorSequence.new(C.green, Color3.fromRGB(24, 140, 95))
	else
		unlockBtn.Text = "🔓 UNLOCK"
		unlockGrad.Color = ColorSequence.new(C.gold, C.rose)
	end
	refreshProgress()
end

local function updateShowcase(animate)
	local f = FRUITS[selected]
	if not f then
		return
	end
	local col = f[3]
	for _, g in ipairs(glows) do
		g.BackgroundColor3 = col
	end
	for _, rg in ipairs(ringGrads) do
		rg.Color = ColorSequence.new(col)
	end

	if currentOrb then
		currentOrb:Destroy()
		currentOrb = nil
	end
	currentOrb = makeFruitArt(f, 78, orbHolder, 5)
	currentOrb.AnchorPoint = Vector2.new(0.5, 0.5)
	currentOrb.Position = UDim2.fromScale(0.5, 0.5)

	tag.Text = string.upper(f[2])
	tag.BackgroundColor3 = RARITY[f[2]] or C.gold
	local tagW = #f[2] * 8 + 24
	tag.Size = UDim2.fromOffset(tagW, 18)
	tag.Position = UDim2.new(0.5, -tagW / 2, 0, 182)

	sub.Text = (f[4] or "🍎") .. "  #" .. selected .. "  •  " .. (isFruitUnlocked(f) and "Unlocked (OWNED)" or "Ready to Unlock")
	favBtn.TextColor3 = favs[selected] and C.gold or C.mut

	if animate then
		currentOrb.Size = UDim2.fromOffset(22, 22)
		tween(currentOrb, 0.55, { Size = UDim2.fromOffset(78, 78) }, Enum.EasingStyle.Elastic)
		tag.BackgroundTransparency = 1
		tween(tag, 0.4, { BackgroundTransparency = 0 })
	end

	typeToken += 1
	local my, full = typeToken, f[1] .. " Fruit"
	task.spawn(function()
		for i = 1, #full do
			if my ~= typeToken then
				return
			end
			nameLbl.Text = string.sub(full, 1, i)
			task.wait(0.025)
		end
	end)

	updateUnlockVisual()
end

local function passes(i, f)
	if query ~= "" and not string.find(string.lower(f[1]), string.lower(query), 1, true) then
		return false
	end
	if filter == "All" then
		return true
	end
	if filter == "Unlocked" then
		return isFruitUnlocked(f)
	end
	if filter == "Fav" then
		return favs[i] == true
	end
	return f[2] == filter
end

local function render()
	for _, c in ipairs(cards) do
		c:Destroy()
	end
	cards, pulsers = {}, {}
	local n = 0
	for i, f in ipairs(FRUITS) do
		if passes(i, f) then
			n += 1
			local col, rc = f[3], RARITY[f[2]] or C.gold
			local isSel = i == selected
			local isUnl = isFruitUnlocked(f)

			local c = new("TextButton", {
				LayoutOrder = i,
				BackgroundColor3 = C.panel,
				Text = "",
				AutoButtonColor = false,
			}, grid)
			corner(c, UDim.new(0, 14))
			grad(c, Color3.fromRGB(46, 27, 20), Color3.fromRGB(17, 10, 10), 90)
			local st = stroke(c, rc, isSel and 2.5 or 1, isSel and 0 or 0.55)
			local sc = new("UIScale", { Scale = 0.4 }, c)

			local halo = circle({
				Size = UDim2.fromOffset(52, 52),
				Position = UDim2.new(0.5, 0, 0, 32),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = col,
				BackgroundTransparency = 0.82,
			}, c)

			local mini = makeFruitArt(f, 36, c, 4)
			mini.AnchorPoint = Vector2.new(0.5, 0.5)
			mini.Position = UDim2.new(0.5, 0, 0, 32)

			text({
				Size = UDim2.new(1, -6, 0, 15),
				Position = UDim2.fromOffset(3, 54),
				Text = (f[4] or "🍎") .. " " .. f[1],
				TextSize = 11,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, c)

			local bar = new("Frame", {
				Size = UDim2.new(1, -28, 0, 3),
				Position = UDim2.new(0, 14, 1, -10),
				BackgroundColor3 = isUnl and C.green or rc,
				BorderSizePixel = 0,
			}, c)
			corner(bar, UDim.new(1, 0))

			text({
				Size = UDim2.new(1, 0, 0, 10),
				Position = UDim2.fromOffset(0, 71),
				Text = isUnl and "OWNED" or string.upper(f[2]),
				TextSize = 7,
				TextColor3 = isUnl and C.green or rc,
			}, c)

			local fv = new("TextButton", {
				Size = UDim2.fromOffset(20, 20),
				Position = UDim2.new(1, -22, 0, 2),
				BackgroundTransparency = 1,
				Text = "★",
				TextSize = 13,
				Font = Enum.Font.GothamBold,
				TextColor3 = favs[i] and C.gold or Color3.fromRGB(110, 90, 80),
				ZIndex = 6,
			}, c)

			if isUnl then
				text({ Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(4, 2), Text = "✓", TextSize = 12, TextColor3 = C.green, ZIndex = 6 }, c)
			elseif isSel then
				text({ Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(4, 2), Text = "▸", TextSize = 12, TextColor3 = rc, ZIndex = 6 }, c)
			end

			if f[2] == "Legendary" or f[2] == "Mythical" then
				table.insert(pulsers, { st, isSel })
			end

			task.delay(math.min(n, 15) * 0.025, function()
				if c.Parent then tween(sc, 0.45, { Scale = 1 }, Enum.EasingStyle.Back) end
			end)

			c.MouseEnter:Connect(function()
				tween(sc, 0.15, { Scale = 1.07 })
				tween(halo, 0.2, { BackgroundTransparency = 0.55, Size = UDim2.fromOffset(60, 60) })
				tween(mini, 0.2, { Position = UDim2.new(0.5, 0, 0, 28) })
			end)
			c.MouseLeave:Connect(function()
				tween(sc, 0.15, { Scale = 1 })
				tween(halo, 0.2, { BackgroundTransparency = 0.82, Size = UDim2.fromOffset(52, 52) })
				tween(mini, 0.2, { Position = UDim2.new(0.5, 0, 0, 32) })
			end)
			c.MouseButton1Click:Connect(function()
				selected = i
				updateShowcase(true)
				render()
			end)
			fv.MouseButton1Click:Connect(function()
				favs[i] = not favs[i] or nil
				favCount.Text = "★ " .. countFavs()
				fv.TextColor3 = favs[i] and C.gold or Color3.fromRGB(110, 90, 80)
				if i == selected then favBtn.TextColor3 = favs[i] and C.gold or C.mut end
				toast(favs[i] and (f[1] .. " added to favorites") or (f[1] .. " removed"), C.gold)
				if filter == "Fav" then render() end
			end)
			table.insert(cards, c)
		end
	end

	if n == 0 then
		table.insert(cards, text({
			Size = UDim2.new(1, 0, 0, 40),
			Text = "No fruit found. Try another name or filter.",
			TextSize = 11,
			Font = Enum.Font.Gotham,
			TextColor3 = C.mut,
			TextWrapped = true,
		}, grid))
	end

	local labelTxt = "All Fruits"
	for _, t in ipairs(TABS) do
		if t[1] == filter then labelTxt = t[3] end
	end
	resLbl.Text = labelTxt .. "  •  " .. n .. " fruit" .. (n == 1 and "" or "s")
end

----------------------------------------------------------------------------------------------------
-- SIDEBAR BUILD
----------------------------------------------------------------------------------------------------
for idx, t in ipairs(TABS) do
	local yPos = 6 + (idx - 1) * 35
	local b = new("TextButton", {
		Size = UDim2.fromOffset(34, 31),
		Position = UDim2.fromOffset(6, yPos),
		BackgroundColor3 = C.ember,
		BackgroundTransparency = idx == 1 and 0.78 or 1,
		Text = t[2],
		TextSize = 16,
		AutoButtonColor = false,
	}, sideScroll)
	corner(b, UDim.new(0, 10))
	b.MouseEnter:Connect(function() if filter ~= t[1] then tween(b, 0.15, { BackgroundTransparency = 0.9 }) end end)
	b.MouseLeave:Connect(function() if filter ~= t[1] then tween(b, 0.15, { BackgroundTransparency = 1 }) end end)
	b.MouseButton1Click:Connect(function()
		filter = t[1]
		for _, o in ipairs(tabBtns) do
			tween(o[2], 0.2, { BackgroundTransparency = o[1] == filter and 0.78 or 1 })
		end
		tween(indicator, 0.35, { Position = UDim2.fromOffset(-1, yPos + 4) }, Enum.EasingStyle.Back)
		render()
	end)
	tabBtns[idx] = { t[1], b }
end

----------------------------------------------------------------------------------------------------
-- ACTIONS
----------------------------------------------------------------------------------------------------
search:GetPropertyChangedSignal("Text"):Connect(function()
	query = search.Text
	render()
end)

unlockBtn.MouseButton1Click:Connect(function()
	local f = FRUITS[selected]
	if not f then
		return
	end
	local lower = f[1]:lower()
	local plain = lower:gsub("%s*%b()", ""):gsub("^%s+", ""):gsub("%s+$", "")
	unlockedFruits[lower] = true
	if plain ~= "" then
		unlockedFruits[plain] = true
	end

	playUnlockAnimation(f)
	scanShopNow()
	updateShowcase(false)
	render()
	toast("🔓 Unlocked " .. f[1] .. "!", C.gold)
end)

allUnlockBtn.MouseButton1Click:Connect(function()
	unlockAllActive = true
	for _, f in ipairs(FRUITS) do
		unlockedFruits[f[1]:lower()] = true
	end
	allUnlockBtn.Rotation = 0
	tween(allUnlockBtn, 0.5, { Rotation = 360 }, Enum.EasingStyle.Back)
	scanShopNow()
	updateShowcase(true)
	render()
	toast("⚡ Unlocked All Perm Fruits (OWNED)!", C.gold)
end)

favBtn.MouseButton1Click:Connect(function()
	favs[selected] = not favs[selected] or nil
	favCount.Text = "★ " .. countFavs()
	tween(favBtn, 0.12, { Size = UDim2.fromOffset(38, 40) }).Completed:Connect(function()
		tween(favBtn, 0.25, { Size = UDim2.fromOffset(34, 36) }, Enum.EasingStyle.Back)
	end)
	updateShowcase(false)
	render()
end)

clearB.MouseButton1Click:Connect(function()
	favs = {}
	unlockedFruits = {}
	unlockAllActive = false
	favCount.Text = "★ 0"
	search.Text = ""
	query = ""
	filter = "All"
	for _, o in ipairs(tabBtns) do
		o[2].BackgroundTransparency = o[1] == "All" and 0.78 or 1
	end
	tween(indicator, 0.35, { Position = UDim2.fromOffset(-1, 11) }, Enum.EasingStyle.Back)
	updateShowcase(false)
	render()
	toast("Cleared filters & unlocked state", C.rose)
end)

-- Minimize / close / drag
local minimized = false
minB.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		body.Visible = false
		tween(main, 0.35, { Size = UDim2.fromOffset(560, 44) }, Enum.EasingStyle.Back)
	else
		tween(main, 0.35, { Size = UDim2.fromOffset(560, 340) }, Enum.EasingStyle.Back)
		task.delay(0.15, function() body.Visible = true end)
	end
end)

closeB.MouseButton1Click:Connect(function()
	tween(uiScale, 0.3, { Scale = 0.01 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Connect(function()
		gui:Destroy()
	end)
end)

do
	local dragging, startIn, startPos
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, startIn, startPos = true, i.Position, main.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startIn
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- ANIMATION LOOPS
----------------------------------------------------------------------------------------------------
local t = 0
RS.RenderStepped:Connect(function(dt)
	if not gui.Parent then
		return
	end
	t += dt
	borderGrad.Rotation = (t * 70) % 360
	titleGrad.Offset = Vector2.new(math.sin(t * 1.5) * 0.3, 0)
	unlockGrad.Offset = Vector2.new(math.sin(t * 2) * 0.35, 0)
	shine.Position = UDim2.fromOffset(((t * 0.7) % 1.8) * 140 - 40, -15)
	logo.Rotation = 45 + math.sin(t * 1.2) * 8
	pulseDot.BackgroundTransparency = 0.5 + math.sin(t * 6) * 0.5

	local pulseVal = math.sin(t * 2.2)
	for i, g in ipairs(glows) do
		local base = ({ 150, 118, 90 })[i]
		local s = base + pulseVal * (6 + i * 3)
		g.Size = UDim2.fromOffset(s, s)
	end
	orbHolder.Position = UDim2.fromOffset(100, 76 + math.sin(t * 2) * 4)
	for i, rg in ipairs(ringGrads) do
		rg.Rotation = (t * (i == 1 and 120 or -80)) % 360
	end
	for i, o in ipairs(orbiters) do
		local a = t * (1.6 + i * 0.5) + i * 2.1
		local r = 50 + i * 9
		o.Position = UDim2.fromOffset(100 + math.cos(a) * r, 76 + math.sin(a) * r * 0.55 + math.sin(t * 2) * 4)
		o.BackgroundColor3 = FRUITS[selected] and FRUITS[selected][3] or C.ember
	end
	for _, p in ipairs(pulsers) do
		if p[1].Parent and not p[2] then
			p[1].Transparency = 0.2 + (math.sin(t * 3) * 0.5 + 0.5) * 0.4
		end
	end
end)

task.spawn(function()
	while gui.Parent do
		if not minimized then
			local s = math.random(2, 5)
			local x = math.random()
			local e = circle({
				Size = UDim2.fromOffset(s, s),
				Position = UDim2.new(x, 0, 1, 4),
				BackgroundColor3 = math.random() > 0.5 and C.ember or C.gold,
				BackgroundTransparency = 0.2,
			}, pLayer)
			tween(e, 3 + math.random() * 3, {
				Position = UDim2.new(math.clamp(x + (math.random() - 0.5) * 0.2, 0, 1), 0, -0.05, 0),
				BackgroundTransparency = 1,
			}, Enum.EasingStyle.Linear).Completed:Connect(function()
				if e.Parent then e:Destroy() end
			end)
		end
		task.wait(0.15)
	end
end)

----------------------------------------------------------------------------------------------------
-- START
----------------------------------------------------------------------------------------------------
updateShowcase(true)
render()
tween(uiScale, 0.7, { Scale = fitScale() }, Enum.EasingStyle.Back)
toast("Welcome to PERM UNLOCKER", C.gold)
