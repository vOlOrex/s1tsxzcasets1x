------------------------------------------------------------------------
-- DISCORD BANNER CONFIG (NO IMAGE / NO EXTERNAL LOADSTRING)
------------------------------------------------------------------------
local BANNER_CONFIG = {
	Link         = "https://discord.gg/K4xE6Q5yFb",
	BannerName   = "FRUIT SPIN",
	BannerTag    = "DISCORD",
	BannerSub    = "JOIN OUR DISCORD SERVER FOR UPDATES & SUPPORT!",
	BannerAccent = Color3.fromRGB(0, 229, 255),
	BannerColor  = Color3.fromRGB(11, 14, 24),

	PC     = { Width = 480, Height = 76 },
	Mobile = { Width = 340, Height = 64 },

	BannerStays        = true,
	BannerAfterSeconds = 6,
}

------------------------------------------------------------------------
-- CONFIG
------------------------------------------------------------------------
local CONFIG = {
	PredictionURL      = "",            -- your JSON endpoint ("" = none)
	AutoRefreshSeconds = 30,            -- re-check the source while ON (0 = off)
	ScanDuration       = 1.0,           -- minimum radar scan time (seconds)
	SpinAnimation      = true,          -- gacha-style spin before the reveal
	RequestTimeout     = 10,
	BrandName          = "FRUIT SPIN",  -- glowing brand tag (change to your own)
	BrandTag           = "PREDICTOR",
	Version            = "v2.6",
	ToggleKey          = Enum.KeyCode.RightControl,
}

local FRUIT_ICONS = {
	-- Kitsune = "rbxassetid://000000",
}

local FRUIT_EMOJIS = {
	Rocket     = "🚀",
	Spin       = "🌀",
	Blade      = "🗡️",
	Spring     = "🌀",
	Bomb       = "💣",
	Smoke      = "💨",
	Spike      = "📌",
	Flame      = "🔥",
	Ice        = "❄️",
	Sand       = "⏳",
	Dark       = "🌑",
	Eagle      = "🦅",
	Diamond    = "💎",
	Light      = "⚡",
	Rubber     = "🫧",
	Ghost      = "👻",
	Magma      = "🌋",
	Quake      = "🌊",
	Buddha     = "🪷",
	Love       = "💖",
	Creation   = "🧱",
	Spider     = "🕸️",
	Sound      = "🎵",
	Phoenix    = "🐦‍🔥",
	Portal     = "🌀",
	Lightning  = "⚡",
	Pain       = "🩸",
	Blizzard   = "🌨️",
	Gravity    = "🌌",
	Mammoth    = "🦣",
	["T-Rex"]  = "🦖",
	Dough      = "🍩",
	Shadow     = "🦇",
	Venom      = "☠️",
	Gas        = "🧪",
	Spirit     = "👹",
	Tiger      = "🐯",
	Yeti       = "☃️",
	Kitsune    = "🦊",
	Control    = "💠",
	Dragon     = "🐉",
	["Dragon (East)"] = "🐉",
	["Dragon (West)"] = "🐲",
}

local FRUITS = {
	Common    = {"Rocket","Spin","Blade","Spring","Bomb","Smoke","Spike"},
	Uncommon  = {"Flame","Ice","Sand","Dark","Eagle","Diamond"},
	Rare      = {"Light","Rubber","Ghost","Magma"},
	Legendary = {"Quake","Buddha","Love","Creation","Spider","Sound","Phoenix","Portal",
	             "Lightning","Pain","Blizzard"},
	Mythical  = {"Gravity","Mammoth","T-Rex","Dough","Shadow","Venom","Gas","Spirit",
	             "Tiger","Yeti","Kitsune","Control","Dragon"},
}
local ALIASES = { Chop = "Blade", Falcon = "Eagle", Barrier = "Creation", Rumble = "Lightning", Leopard = "Tiger" }

------------------------------------------------------------------------
-- SERVICES
------------------------------------------------------------------------
if not game:IsLoaded() then game.Loaded:Wait() end

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local RunService        = game:GetService("RunService")
local UIS               = game:GetService("UserInputService")
local HttpService       = game:GetService("HttpService")
local LocalPlayer       = Players.LocalPlayer
while not LocalPlayer do task.wait(0.1); LocalPlayer = Players.LocalPlayer end

local MOBILE = false
pcall(function() MOBILE = UIS.TouchEnabled and not UIS.KeyboardEnabled end)

local function note(text)
	task.spawn(function()
		for _ = 1, 5 do
			local ok = pcall(function()
				game:GetService("StarterGui"):SetCore("SendNotification",
					{ Title = "Fruit Spin Predictor", Text = text, Duration = 5 })
			end)
			if ok then return end
			task.wait(1)
		end
	end)
end

local ENV = (typeof(getgenv) == "function" and getgenv()) or _G
if ENV.__FruitSpinPredictorDestroy then pcall(ENV.__FruitSpinPredictorDestroy) end

local FRUIT_LOOKUP, REEL_LIST = {}, {}
for _, rarity in ipairs({ "Common", "Uncommon", "Rare", "Legendary", "Mythical" }) do
	for _, name in ipairs(FRUITS[rarity]) do
		FRUIT_LOOKUP[name:lower()] = { name = name, rarity = rarity }
		table.insert(REEL_LIST, { name = name, rarity = rarity })
	end
end
for old, cur in pairs(ALIASES) do FRUIT_LOOKUP[old:lower()] = FRUIT_LOOKUP[cur:lower()] end

local function getFruitEmoji(fruitName)
	if type(fruitName) ~= "string" then return "🍎" end
	local clean = fruitName:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s*[Ff]ruit$", "")
	if FRUIT_EMOJIS[clean] then return FRUIT_EMOJIS[clean] end
	local mapped = FRUIT_LOOKUP[clean:lower()]
	if mapped and FRUIT_EMOJIS[mapped.name] then return FRUIT_EMOJIS[mapped.name] end
	return "🍎"
end

------------------------------------------------------------------------
-- TOP DISCORD BANNER (NO IMAGE)
------------------------------------------------------------------------
local function buildTopBanner(container)
	local bannerGui = Instance.new("ScreenGui")
	bannerGui.Name = "HSBanner"
	bannerGui.IgnoreGuiInset = true
	bannerGui.ResetOnSpawn = false
	bannerGui.DisplayOrder = 2147483647
	bannerGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(bannerGui) end end)
	pcall(function() if protectgui then protectgui(bannerGui) end end)
	bannerGui.Parent = container

	local B = { hv = 0, cp = 0, hover = false, shownAt = os.clock() }
	local white = Color3.new(1, 1, 1)
	local acc = BANNER_CONFIG.BannerAccent
	local acc2 = acc:Lerp(white, 0.45)
	local NSK = NumberSequenceKeypoint.new
	local CSK = ColorSequenceKeypoint.new

	local function bCorner(p, r)
		local c = Instance.new("UICorner"); c.CornerRadius = r or UDim.new(1, 0); c.Parent = p; return c
	end
	local function accentGrad(p, rot)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({ CSK(0, acc), CSK(0.5, acc2), CSK(1, acc) })
		g.Rotation = rot or 0
		g.Parent = p
		return g
	end
	local function bFrame(parent, z)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = white; f.BorderSizePixel = 0; f.ZIndex = z or 1; f.Parent = parent
		return f
	end
	local function bLabel(parent, text, font, color, z)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1; l.Text = text; l.Font = font; l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left; l.TextTruncate = Enum.TextTruncate.AtEnd
		l.ZIndex = z or 1; l.Parent = parent
		return l
	end

	local root = Instance.new("TextButton")
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.Text = ""
	root.ZIndex = 1001
	root.Visible = true
	root.Parent = bannerGui
	local punch = Instance.new("UIScale"); punch.Parent = root

	local shadow = bFrame(root, 0)
	shadow.BackgroundColor3 = Color3.new(0, 0, 0)
	shadow.Position = UDim2.new(0, 8, 0, 10)
	shadow.Size = UDim2.new(1, -16, 1, 0)
	shadow.BackgroundTransparency = 1
	bCorner(shadow, UDim.new(0, 22))

	local glow = bFrame(root, 1)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	glow.Size = UDim2.new(1, 26, 1, 26)
	glow.BackgroundTransparency = 0.85
	bCorner(glow, UDim.new(0, 26))
	accentGrad(glow, 45)

	local body = Instance.new("CanvasGroup")
	body.Size = UDim2.fromScale(1, 1)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ZIndex = 2
	body.GroupTransparency = 1
	body.Parent = root
	bCorner(body, UDim.new(0, 18))

	local bg = bFrame(body, 1)
	bg.Size = UDim2.fromScale(1, 1)
	local bgGrad = Instance.new("UIGradient")
	bgGrad.Color = ColorSequence.new({
		CSK(0, BANNER_CONFIG.BannerColor:Lerp(acc, 0.10)),
		CSK(0.5, BANNER_CONFIG.BannerColor:Lerp(acc, 0.34)),
		CSK(1, BANNER_CONFIG.BannerColor:Lerp(acc, 0.12)),
	})
	bgGrad.Rotation = 25
	bgGrad.Parent = bg

	local blob = bFrame(body, 2)
	blob.AnchorPoint = Vector2.new(0.5, 0.5)
	blob.BackgroundColor3 = acc
	blob.BackgroundTransparency = 0.82
	bCorner(blob)

	local shine = bFrame(body, 5)
	shine.AnchorPoint = Vector2.new(0.5, 0.5)
	shine.Size = UDim2.new(0, 44, 2, 0)
	shine.Rotation = 20
	local shineGrad = Instance.new("UIGradient")
	shineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0.82), NSK(1, 1) })
	shineGrad.Parent = shine

	local dots = {}
	for i = 1, 9 do
		local d = bFrame(body, 3)
		local sz = 2 + (i % 3)
		d.Size = UDim2.fromOffset(sz, sz)
		d.AnchorPoint = Vector2.new(0.5, 0.5)
		d.BackgroundColor3 = (i % 2 == 0) and white or acc2
		bCorner(d)
		dots[i] = { obj = d, x = (i * 0.137) % 1, y = (i * 0.291) % 1, sp = 0.03 + (i % 4) * 0.012, ph = i * 1.7 }
	end

	local line = bFrame(body, 6)
	line.AnchorPoint = Vector2.new(0, 1)
	line.Position = UDim2.fromScale(0, 1)
	line.Size = UDim2.new(1, 0, 0, 2)
	local lineGrad = Instance.new("UIGradient")
	lineGrad.Color = ColorSequence.new({ CSK(0, acc), CSK(0.5, white), CSK(1, acc) })
	lineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0), NSK(1, 1) })
	lineGrad.Parent = line

	local border = Instance.new("Frame")
	border.Size = UDim2.fromScale(1, 1)
	border.BackgroundTransparency = 1
	border.ZIndex = 10
	border.Parent = root
	bCorner(border, UDim.new(0, 18))
	local strokeObj = Instance.new("UIStroke")
	strokeObj.Thickness = 1.8; strokeObj.Color = white
	strokeObj.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	strokeObj.Parent = border
	local borderGrad = accentGrad(strokeObj, 0)
	borderGrad.Transparency = NumberSequence.new({ NSK(0, 0), NSK(0.4, 0.85), NSK(0.6, 0.85), NSK(1, 0) })

	-- Texts (aligned without image)
	local title = bLabel(root, BANNER_CONFIG.BannerName, Enum.Font.GothamBlack, white, 20)
	local titleGrad = Instance.new("UIGradient")
	titleGrad.Color = ColorSequence.new({ CSK(0, white), CSK(0.5, acc2), CSK(1, white) })
	titleGrad.Parent = title

	local chip = bFrame(root, 20)
	chip.BackgroundColor3 = acc
	chip.BackgroundTransparency = 1
	bCorner(chip)
	local chipStroke = Instance.new("UIStroke")
	chipStroke.Thickness = 1; chipStroke.Color = acc2; chipStroke.Transparency = 1; chipStroke.Parent = chip
	local chipText = Instance.new("TextLabel")
	chipText.Size = UDim2.fromScale(1, 1); chipText.BackgroundTransparency = 1
	chipText.Font = Enum.Font.GothamBold; chipText.Text = BANNER_CONFIG.BannerTag
	chipText.TextColor3 = white; chipText.TextTransparency = 1; chipText.ZIndex = 21; chipText.Parent = chip

	local sub = bLabel(root, BANNER_CONFIG.BannerSub, Enum.Font.GothamMedium, Color3.fromRGB(196, 204, 222), 20)
	sub.TextWrapped = true
	sub.TextTruncate = Enum.TextTruncate.None
	sub.TextYAlignment = Enum.TextYAlignment.Top
	local linkText = BANNER_CONFIG.Link:gsub("^https?://", "")
	local link = bLabel(root, linkText, Enum.Font.GothamBold, acc2, 20)

	-- Join button
	local join = bFrame(root, 20)
	join.ClipsDescendants = true
	bCorner(join)
	local joinGrad = accentGrad(join, 0)
	local joinShine = bFrame(join, 21)
	joinShine.AnchorPoint = Vector2.new(0.5, 0.5)
	joinShine.Size = UDim2.new(0, 16, 2, 0)
	joinShine.Rotation = 20
	local joinShineGrad = Instance.new("UIGradient")
	joinShineGrad.Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0.55), NSK(1, 1) })
	joinShineGrad.Parent = joinShine
	local joinText = Instance.new("TextLabel")
	joinText.Size = UDim2.fromScale(1, 1); joinText.BackgroundTransparency = 1
	joinText.Font = Enum.Font.GothamBlack; joinText.Text = "JOIN"; joinText.TextColor3 = white
	joinText.ZIndex = 22; joinText.Parent = join

	root.MouseEnter:Connect(function() B.hover = true end)
	root.MouseLeave:Connect(function() B.hover = false end)

	local tickCount = 0
	root.Activated:Connect(function()
		local fn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
		if fn then pcall(fn, BANNER_CONFIG.Link) end
		tickCount = tickCount + 1
		local mine = tickCount
		joinText.Text = "COPIED!"
		link.Text = "Link copied to clipboard"
		B.cp = 1
		local c = B.joinCenter or Vector2.new(0, 0)
		for i = 1, 12 do
			local sz = 3 + (i % 3)
			local s = bFrame(root, 40)
			s.AnchorPoint = Vector2.new(0.5, 0.5)
			s.BackgroundColor3 = (i % 2 == 0) and white or acc2
			s.Size = UDim2.fromOffset(sz, sz)
			s.Position = UDim2.fromOffset(c.X, c.Y)
			bCorner(s)
			local ang = (i / 12) * math.pi * 2 + (i % 2) * 0.3
			local dist = 26 + (i % 4) * 8
			TweenService:Create(s, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(c.X + math.cos(ang) * dist, c.Y + math.sin(ang) * dist),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 0),
			}):Play()
			task.delay(0.7, function() s:Destroy() end)
		end
		task.delay(1.8, function()
			if tickCount == mine then
				joinText.Text = "JOIN"
				link.Text = linkText
			end
		end)
	end)

	local startedAt = os.clock()
	local bannerConn
	bannerConn = RunService.RenderStepped:Connect(function()
		if not bannerGui.Parent then bannerConn:Disconnect(); return end
		local t = os.clock() - startedAt
		local vp = bannerGui.AbsoluteSize
		if vp.Y <= 0 then return end

		if not BANNER_CONFIG.BannerStays and t > BANNER_CONFIG.BannerAfterSeconds then
			bannerConn:Disconnect()
			bannerGui:Destroy()
			return
		end

		local bw, bh
		if MOBILE then
			bw = math.min(BANNER_CONFIG.Mobile.Width, vp.X - 16)
			bh = BANNER_CONFIG.Mobile.Height
		else
			bw = math.min(BANNER_CONFIG.PC.Width, vp.X - 16)
			bh = BANNER_CONFIG.PC.Height
		end

		local dt = math.clamp(t - (B.last or t), 0, 0.1)
		B.last = t
		local p = math.clamp(t / 0.8, 0, 1)
		local e = 1 + 2.70158 * (p - 1) ^ 3 + 1.70158 * (p - 1) ^ 2
		local top = math.max(16, vp.Y * 0.04)

		B.hv = B.hv + ((B.hover and 1 or 0) - B.hv) * math.min(dt * 10, 1)
		B.cp = math.max(0, B.cp - dt * 4)

		root.Size = UDim2.fromOffset(bw, bh)
		root.Position = UDim2.new(0.5, 0, 0, top - (1 - e) * (bh + top + 40) - B.hv * 3 + math.sin(t * 1.8) * 1.5 * p)
		punch.Scale = (0.9 + 0.1 * e) * (1 + 0.02 * B.hv) * (1 - 0.05 * B.cp)
		body.GroupTransparency = 1 - math.min(p * 3, 1)
		shadow.BackgroundTransparency = 0.55 + 0.45 * (1 - math.min(p * 2, 1))

		glow.BackgroundTransparency = 0.85 - 0.07 * B.hv + math.sin(t * 2) * 0.04
		bgGrad.Rotation = 25 + math.sin(t * 0.5) * 25
		borderGrad.Rotation = (t * 60) % 360
		strokeObj.Thickness = 1.8 + B.hv * 0.8
		titleGrad.Offset = Vector2.new(math.sin(t * 1.5) * 0.3, 0)
		joinGrad.Offset = Vector2.new(math.sin(t * 1.8) * 0.3, 0)
		lineGrad.Offset = Vector2.new(((t * 0.45) % 2) - 1, 0)
		shine.Position = UDim2.new(0, ((t % 3.4) / 3.4) * (bw + 140) - 70, 0.5, 0)
		blob.Size = UDim2.fromOffset(bh * 2.2, bh * 2.2)
		blob.Position = UDim2.new(0, (0.5 + 0.5 * math.sin(t * 0.55)) * bw, 0.5, math.cos(t * 0.4) * bh * 0.2)
		for _, d in ipairs(dots) do
			d.y = d.y - d.sp * dt
			if d.y < -0.05 then d.y = 1.05 end
			d.obj.Position = UDim2.fromScale(d.x, d.y)
			d.obj.BackgroundTransparency = 0.45 + 0.4 * math.sin(t * 2 + d.ph)
		end

		local pad = bh * 0.18
		local tx = pad
		local joinW, joinH = bh * 1.15, bh * 0.44
		local textW = math.max(60, bw - tx - joinW - pad * 1.8)

		local function tr(delay) return 1 - math.clamp((t - delay) / 0.4, 0, 1) end

		title.Position = UDim2.fromOffset(tx, bh * 0.09)
		title.Size = UDim2.fromOffset(textW, bh * 0.27)
		title.TextSize = math.max(11, math.floor(bh * 0.25))
		title.TextTransparency = tr(0.15)

		local chipH = bh * 0.21
		chipText.TextSize = math.max(7, math.floor(bh * 0.11))
		local chipW = chipText.TextBounds.X + bh * 0.22
		local chipX = tx + title.TextBounds.X + bh * 0.12
		chip.Size = UDim2.fromOffset(chipW, chipH)
		chip.Position = UDim2.fromOffset(chipX, bh * 0.09 + (bh * 0.27 - chipH) / 2)
		chip.Visible = (chipX + chipW) <= (tx + textW)
		chip.BackgroundTransparency = 0.78 + 0.22 * tr(0.5)
		chipStroke.Transparency = 0.5 + 0.5 * tr(0.5)
		chipText.TextTransparency = tr(0.5)

		sub.Position = UDim2.fromOffset(tx, bh * 0.38)
		sub.Size = UDim2.fromOffset(textW, bh * 0.38)
		sub.TextSize = math.max(8, math.floor(bh * 0.15))
		sub.TextTransparency = tr(0.3)

		link.Position = UDim2.fromOffset(tx, bh * 0.77)
		link.Size = UDim2.fromOffset(textW, bh * 0.17)
		link.TextSize = math.max(8, math.floor(bh * 0.14))
		link.TextTransparency = tr(0.45)

		join.Size = UDim2.fromOffset(joinW, joinH)
		join.Position = UDim2.fromOffset(bw - pad - joinW, (bh - joinH) / 2)
		join.BackgroundTransparency = tr(0.35)
		joinText.TextSize = math.max(9, math.floor(bh * 0.19))
		joinText.TextTransparency = tr(0.35)
		joinShine.Position = UDim2.new(0, (((t + 0.8) % 2.6) / 2.6) * (joinW + 40) - 20, 0.5, 0)
		B.joinCenter = Vector2.new(bw - pad - joinW / 2, bh / 2)
	end)

	return bannerGui, bannerConn
end

------------------------------------------------------------------------
-- THEME
------------------------------------------------------------------------
local C = {
	bg0    = Color3.fromRGB(8, 10, 18),
	bg1    = Color3.fromRGB(18, 22, 38),
	sea    = Color3.fromRGB(10, 36, 70),
	panel  = Color3.fromRGB(26, 31, 50),
	line   = Color3.fromRGB(60, 70, 104),
	text   = Color3.fromRGB(244, 247, 255),
	sub    = Color3.fromRGB(150, 162, 195),
	cyan   = Color3.fromRGB(0, 229, 255),
	blue   = Color3.fromRGB(41, 121, 255),
	purple = Color3.fromRGB(168, 82, 255),
	red    = Color3.fromRGB(255, 70, 90),
	gold   = Color3.fromRGB(255, 205, 70),
	gray   = Color3.fromRGB(140, 148, 170),
	off    = Color3.fromRGB(50, 56, 80),
	ink    = Color3.fromRGB(6, 8, 16),
	white  = Color3.new(1, 1, 1),
}

local RARITY = {
	Common    = { color = Color3.fromRGB(205, 210, 222), dark = Color3.fromRGB(80, 86, 100),  fx = 0 },
	Uncommon  = { color = Color3.fromRGB(70, 165, 255),  dark = Color3.fromRGB(16, 60, 130),  fx = 0 },
	Rare      = { color = Color3.fromRGB(170, 95, 255),  dark = Color3.fromRGB(60, 20, 130),  fx = 1 },
	Legendary = { color = Color3.fromRGB(255, 85, 205),  dark = Color3.fromRGB(120, 20, 95),  fx = 2 },
	Mythical  = { color = Color3.fromRGB(255, 60, 72),   dark = Color3.fromRGB(110, 8, 22),   fx = 3 },
	Unknown   = { color = C.cyan,                         dark = Color3.fromRGB(0, 70, 95),    fx = 0 },
}

local F_TITLE = Enum.Font.GothamBlack
pcall(function()
	local t = Instance.new("TextLabel")
	t.Font = Enum.Font.FredokaOne
	F_TITLE = Enum.Font.FredokaOne
	t:Destroy()
end)
local F_BOLD  = Enum.Font.GothamBold
local F_REG   = Enum.Font.GothamMedium

------------------------------------------------------------------------
-- HELPERS
------------------------------------------------------------------------
local alive, conns = true, {}
local function bind(signal, fn) local c = signal:Connect(fn); table.insert(conns, c); return c end

local function new(class, props, children)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do if k == "Parent" then parent = v else o[k] = v end end
	for _, ch in ipairs(children or {}) do ch.Parent = o end
	if parent then o.Parent = parent end
	return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function circle() return new("UICorner", { CornerRadius = UDim.new(1, 0) }) end
local function stroke(color, thick, trans)
	return new("UIStroke", { Color = color, Thickness = thick or 1, Transparency = trans or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function textStroke(color, thick)
	return new("UIStroke", { Color = color, Thickness = thick or 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual })
end
local function grad(colors, rot)
	local kp = {}
	for i, col in ipairs(colors) do kp[i] = ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), col) end
	return new("UIGradient", { Color = ColorSequence.new(kp), Rotation = rot or 0 })
end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play(); return tw
end
local function label(props, children)
	props.BackgroundTransparency = 1
	props.Font = props.Font or F_REG
	props.TextSize = props.TextSize or 12
	props.TextColor3 = props.TextColor3 or C.text
	return new("TextLabel", props, children)
end
local function frame(props, children)
	if props.BorderSizePixel == nil then props.BorderSizePixel = 0 end
	return new("Frame", props, children)
end
local function fadeEdges(mid)
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, mid or 0), NumberSequenceKeypoint.new(1, 1) })
end

local SWIRL_T = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.55, 0.1),
	NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) })
local function makeFruit(parent, size, z, pos)
	local body = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = pos or UDim2.new(0.5, 0, 0.5, size * 0.06),
		Size = UDim2.fromOffset(size, size), BackgroundColor3 = C.white, ZIndex = z, Parent = parent }, { circle() })
	local g = grad({ C.cyan, C.blue }, 135); g.Parent = body
	local outline = stroke(C.ink, math.max(1, size / 26), 0.1); outline.Parent = body
	local swirls = {}
	for i, s in ipairs({ { 0.66, -0.06, 0.02, 40 }, { 0.4, 0.1, 0.1, 160 }, { 0.2, -0.04, 0.16, 280 } }) do
		local ring = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + s[2], 0.5 + s[3]),
			Size = UDim2.fromScale(s[1], s[1]), BackgroundTransparency = 1, ZIndex = z + 1, Parent = body }, { circle() })
		local st = stroke(C.ink, math.max(1, size / 22), 0.35); st.Parent = ring
		new("UIGradient", { Rotation = s[4], Transparency = SWIRL_T, Parent = st })
		swirls[i] = st
	end
	frame({ Position = UDim2.fromScale(0.18, 0.14), Size = UDim2.fromScale(0.26, 0.16), Rotation = -30,
		BackgroundColor3 = C.white, BackgroundTransparency = 0.45, ZIndex = z + 2, Parent = body }, { circle() })
	frame({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, size * 0.08), Size = UDim2.fromOffset(math.max(2, size * 0.07), size * 0.2),
		Rotation = 12, BackgroundColor3 = Color3.fromRGB(70, 45, 25), ZIndex = z + 2, Parent = body }, { corner(2) })
	frame({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.5, 1, 0, size * 0.04), Size = UDim2.fromOffset(size * 0.3, size * 0.15),
		Rotation = -22, BackgroundColor3 = Color3.fromRGB(70, 220, 120), ZIndex = z + 2, Parent = body }, { circle(), stroke(C.ink, 1, 0.3) })
	return { body = body, grad = g, swirls = swirls }
end

------------------------------------------------------------------------
-- SCREEN GUI
------------------------------------------------------------------------
local function build(container)
alive, conns = true, {}
local bannerGui, bannerConn = buildTopBanner(container)

local gui = new("ScreenGui", { Name = "FruitSpinPredictor", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999999, Enabled = true })
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
pcall(function() if protectgui then protectgui(gui) end end)
gui.Parent = container

------------------------------------------------------------------------
-- X100 LUCKY LOGIC (no Show Fruits)
------------------------------------------------------------------------
local x10Flags = {
	boostLuck  = false,
	bypassTime = false,
	bypassCash = false,
	realMode   = true,
}
local state = { enabled = false, busy = false, rolling = false, token = 0, minimized = false,
	status = "Waiting", current = nil, view = nil, fx = nil, fxLevel = 0, rays = false }
local finishDealerSpin, syncDealer, removeOverlays, updateCenterScannerWithFruit

local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local DialogueController, GachaWindow, commF, TextUtil, ItemId, ItemConfig, SpinnerUtil
pcall(function() DialogueController = require(ReplicatedStorage:FindFirstChild("DialogueController")) end)
pcall(function() GachaWindow = require(ReplicatedStorage.Controllers.UI.GachaWindow) end)
pcall(function() commF = ReplicatedStorage.Remotes.CommF_ end)
pcall(function() TextUtil = require(ReplicatedStorage.Modules.Util.TextUtil) end)
pcall(function() ItemId = require(ReplicatedStorage.Economy.ItemId) end)
pcall(function() ItemConfig = require(ReplicatedStorage.ItemConfig) end)
pcall(function() SpinnerUtil = require(ReplicatedStorage.Controllers.UI.Spinner.SpinnerUtil) end)

local origGachaOpen = GachaWindow and GachaWindow.Open
local origApplyImage = SpinnerUtil and SpinnerUtil.applyImage

local nextSelectedFruit = nil
local tbl3 = { [0] = "Common", "Uncommon", "Rare", "Legendary", "Mythical" }
local tbl4 = {
	[0] = Color3.fromRGB(179, 179, 179),
	Color3.fromRGB(92, 140, 211),
	Color3.fromRGB(140, 82, 255),
	Color3.fromRGB(213, 43, 228),
	Color3.fromRGB(255, 50, 50),
}
local tbl5, tbl6, tbl7, tbl8, tbl9, tbl10, tbl11 = {}, {}, {}, {}, {}, {}, {}

local function resolveGameFruitSprite(fruitName)
	if type(fruitName) ~= "string" or fruitName == "" then return nil end
	local mapped = FRUIT_LOOKUP[fruitName:lower()]
	local canonical = mapped and mapped.name or fruitName:gsub("%s*[Ff]ruit$", "")
	local storageCandidates = {
		canonical .. "-" .. canonical,
		fruitName .. "-" .. fruitName,
		canonical,
	}
	if canonical == "Dragon (East)" or canonical == "Dragon (West)" or canonical == "Dragon" then
		table.insert(storageCandidates, 1, "Dragon-Dragon")
	end

	if ItemId and ItemConfig then
		for _, key in ipairs(storageCandidates) do
			local ok1, idObj = pcall(function()
				return ItemId.getId(key, "PhysicalMoveset"):asNullable()
			end)
			if ok1 and idObj then
				local itemId = type(idObj) == "table" and (idObj.ItemId or idObj.Id) or idObj
				local ok2, cfg = pcall(function() return ItemConfig.tryGet(itemId) end)
				if ok2 and type(cfg) == "table" and cfg.Display and type(cfg.Display.Sprite) == "table" and cfg.Display.Sprite.Image and cfg.Display.Sprite.Image ~= "" then
					return cfg.Display.Sprite
				end
			end
		end
	end

	for _, key in ipairs(storageCandidates) do
		local entry
		for _, item in ipairs(tbl6) do
			if item.StorageName == key or item.DisplayName == key then
				entry = item
				break
			end
		end
		if entry and entry.Image and entry.Image ~= "" then
			return {
				Image = entry.Image,
				ImageRectOffset = entry.ImageRectOffset or Vector2.new(0, 0),
				ImageRectSize = entry.ImageRectSize or Vector2.new(0, 0),
			}
		end
	end

	local customIcon = FRUIT_ICONS[canonical] or FRUIT_ICONS[fruitName]
	if type(customIcon) == "number" then customIcon = "rbxassetid://" .. customIcon end
	if type(customIcon) == "string" and customIcon ~= "" then
		return {
			Image = customIcon,
			ImageRectOffset = Vector2.new(0, 0),
			ImageRectSize = Vector2.new(0, 0),
		}
	end
	return nil
end

local function getItemId(arg)
	if not ItemId then return nil end
	local str3 = arg .. "-" .. arg
	local ok3, result3 = pcall(function()
		return ItemId.getId(str3, "PhysicalMoveset"):asNullable()
	end)
	if not ok3 or not result3 then return nil end
	return type(result3) == "table" and (result3.ItemId or result3.Id) or result3
end

local function makeFruitEntry(arg, arg2)
	local str3 = arg .. "-" .. arg
	local v2 = resolveGameFruitSprite(arg)
	local image, imageRectOffset, imageRectSize
	if v2 then
		image = v2.Image
		imageRectOffset = v2.ImageRectOffset or Vector2.new(0, 0)
		imageRectSize = v2.ImageRectSize or Vector2.new(0, 0)
	else
		imageRectSize = Vector2.new(0, 0)
		imageRectOffset = Vector2.new(0, 0)
		image = nil
	end
	tbl5[str3] = arg
	return {
		StorageName = str3,
		DisplayName = arg,
		ImageName = str3,
		ItemId = getItemId(arg),
		Image = image,
		ImageRectOffset = imageRectOffset,
		ImageRectSize = imageRectSize,
		Rarity = { Name = tbl3[arg2], Value = arg2, Color = tbl4[arg2] },
		Attributes = {},
		Filter = nil,
		ItemType = "Item",
		Awards = nil,
		_UID = HttpService:GenerateGUID(false),
	}
end

local fruitDefs = {
	{"Spin", 0}, {"Smoke", 0}, {"Blade", 0}, {"Bomb", 0}, {"Spike", 0}, {"Rocket", 0},
	{"Sand", 1}, {"Ice", 1}, {"Flame", 1}, {"Dark", 1}, {"Eagle", 1},
	{"Light", 2}, {"Rubber", 2}, {"Magma", 2},
	{"Buddha", 3}, {"Portal", 3}, {"Lightning", 3}, {"Pain", 3},
	{"Shadow", 4}, {"Control", 4}, {"Tiger", 4}, {"Gravity", 4}, {"Dragon (East)", 4},
	{"Gas", 4}, {"Kitsune", 4}, {"Dough", 4}, {"Yeti", 4}, {"Dragon (West)", 4},
	{"T-Rex", 4}, {"Mammoth", 4}, {"Spirit", 4}, {"Venom", 4},
}
for i, def in ipairs(fruitDefs) do
	local entry = makeFruitEntry(def[1], def[2])
	tbl6[i] = entry
	if entry.Rarity.Value == 4 then
		table.insert(tbl7, entry)
	else
		table.insert(tbl8, entry)
	end
end

local function entryFor(name, rarity)
	for _, entry in ipairs(tbl6) do
		if entry.DisplayName == name then return entry end
	end
	local value = 0
	for i = 0, 4 do
		if tbl3[i] == rarity then value = i end
	end
	local entry = makeFruitEntry(name, value)
	table.insert(tbl6, entry)
	return entry
end

task.spawn(function()
	local images, seen = {}, {}
	for _, entry in ipairs(tbl6) do
		if entry.Image and not seen[entry.Image] then
			seen[entry.Image] = true
			table.insert(images, entry.Image)
		end
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(images) end)
end)

if SpinnerUtil and type(origApplyImage) == "function" then
	SpinnerUtil.applyImage = function(arg, arg2, arg3, arg4, arg5)
		local v5 = tbl5[arg2]
		if v5 then
			local v6 = resolveGameFruitSprite(v5)
			if v6 then
				arg.Image = v6.Image
				arg.ImageRectOffset = v6.ImageRectOffset or Vector2.new(0, 0)
				arg.ImageRectSize = v6.ImageRectSize or Vector2.new(0, 0)
				return v6
			end
		end
		return origApplyImage(arg, arg2, arg3, arg4, arg5)
	end
end

local replicatedFruits = playerGui:FindFirstChild("__ReplicatedFruits") or Instance.new("Folder")
replicatedFruits.Name = "__ReplicatedFruits"
replicatedFruits.Parent = playerGui

local function pickCandidateFruit(isBoosted)
	local pool = tbl8
	if isBoosted then pool = #tbl9 > 0 and tbl9 or tbl7 end
	return pool[math.random(1, #pool)]
end

local function fruitEntryToPredictionData(entry)
	if not entry then return nil end
	local name = entry.DisplayName or entry.StorageName or "Unknown"
	local rarity = (entry.Rarity and entry.Rarity.Name) or "Common"
	local sprite = resolveGameFruitSprite(name)
	return {
		name = name,
		rarity = rarity,
		sprite = sprite,
		icon = sprite and sprite.Image or entry.Image,
		source = "X100 Lucky",
	}
end

local function getPrimeTool(fruitName)
	local base = fruitName:match("^(.+)%-%1$") or fruitName
	local plain = base:match("^(.-)%s*%(") or base
	for _, name in ipairs({ base .. " Fruit", fruitName .. " Fruit", plain .. "-" .. plain .. " Fruit", plain .. " Fruit" }) do
		for _, holder in ipairs({ LocalPlayer.Backpack, LocalPlayer.Character }) do
			local tool = holder:FindFirstChild(name)
			if tool and tool:IsA("Tool") and not tool:GetAttribute("X10Fake") then return tool end
		end
	end
	return nil
end

local function attachFakeFruitDialogue(arg, arg2, arg3)
	if not DialogueController or not commF then return end
	local str3, str4
	if arg3 == "Dragon (East)" then
		str3 = "Dragon-Dragon"; str4 = "East"
	elseif arg3 == "Dragon (West)" then
		str3 = "Dragon-Dragon"; str4 = "West"
	else
		str3 = arg2; str4 = nil
	end

	local function fn18(arg4)
		return (arg4:match("^(.+)%-") or arg4):gsub("_", " ")
	end

	local function fn19()
		task.spawn(function()
			local character = LocalPlayer.Character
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
			local hasPrime = primeTool ~= nil
			local flag4 = arg.Parent == character and arg or nil
			if flag4 and flag4:IsA("Tool") then flag4:Destroy() end
			if hasPrime then
				if str4 then commF:InvokeServer("SwitchFruit", str3, str4) else commF:InvokeServer("SwitchFruit", str3) end
			else
				local cloneTool = LocalPlayer.Backpack:FindFirstChild(arg3 .. " Fruit") or LocalPlayer.Backpack:FindFirstChild(arg.Name)
				if cloneTool and cloneTool:IsA("Tool") and humanoid then
					humanoid:EquipTool(cloneTool)
					task.wait(0.5)
					pcall(function() commF:InvokeServer("SwitchFruit", cloneTool.Name:gsub(" Fruit$", "")) end)
				else
					pcall(function() if str4 then commF:InvokeServer("SwitchFruit", str3, str4) else commF:InvokeServer("SwitchFruit", str3) end end)
				end
			end
		end)
	end

	local function fn20()
		if DialogueController.Active then return end
		local v5 = DialogueController.new()
		v5:setTitle("Blox Fruit")
		v5:addPage("Main", function(arg4)
			arg4:addText("What do you wish to do with this Blox Fruit?<AnimateYield=3>")
			arg4:addOptionType("Chat", function(arg5)
				arg5:setText("Eat")
				arg5:jumpToPage(function(arg6)
					local str5 = ""
					pcall(function() str5 = LocalPlayer.Data.DevilFruit.Value end)
					if str5 == "" then
						fn19(); arg6:addText("[Eating Blox Fruit.]"); arg6:advanceAfterDelay(1.5); return
					end
					local str6 = "><Color=/> with <Color=Yellow><" .. arg3 .. "><Color=/>. Are you sure?"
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
						local character = LocalPlayer.Character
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
						local v6 = flag4
						local flag5 = false
						local connection3 = nil
						connection3 = RunService.Heartbeat:Connect(function()
							if flag5 then return end
							local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
							if not humanoidRootPart or not handle or not handle.Parent then connection3:Disconnect(); return end
							if (humanoidRootPart.Position - handle.Position).Magnitude < 3.5 then
								flag5 = true; connection3:Disconnect(); task.wait(0.1)
								if handle then handle.CanCollide = false end
								v6.CanBeDropped = false
								v6.Parent = LocalPlayer.Backpack
								task.wait()
								humanoid:EquipTool(v6)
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
	end

	bind(arg.Activated, function()
		local ok3, result3 = pcall(fn20)
		if not ok3 then warn("[X10Lucky] fruit dialogue failed:", result3) end
	end)
end

local function injectPreviewModel(arg)
	if not ItemConfig then return end
	local v5 = tbl11[arg.StorageName]
	local fruit = v5 and v5:FindFirstChild("Fruit")
	local itemId = arg.ItemId
	if not fruit or not itemId then return end
	local ok3, name = pcall(function() return ItemConfig.tryGet(itemId).Index.DebugLabel end)
	if not ok3 or type(name) ~= "string" or name == "" then
		name = arg.StorageName .. " [PhysicalMoveset-" .. tostring(itemId) .. "]"
	end
	local replicatedSpinnerInstances = playerGui:FindFirstChild("__ReplicatedSpinnerInstances")
	if not replicatedSpinnerInstances then
		replicatedSpinnerInstances = Instance.new("ScreenGui")
		replicatedSpinnerInstances.Name = "__ReplicatedSpinnerInstances"
		replicatedSpinnerInstances.ResetOnSpawn = false
		replicatedSpinnerInstances.Parent = playerGui
	end
	local v6 = replicatedSpinnerInstances:FindFirstChild(name)
	if v6 then v6:Destroy() end
	local clone = fruit:Clone()
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("LuaSourceContainer") then descendant:Destroy() end
	end
	clone.Name = name
	local rootPart = clone:FindFirstChild("RootPart")
	if rootPart and not rootPart:IsA("BasePart") then rootPart = nil end
	clone.PrimaryPart = rootPart or clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)
	if not clone.PrimaryPart then clone:Destroy(); return end
	clone:SetAttribute("ItemId", itemId)
	clone:SetAttribute("__Size", clone:GetExtentsSize())
	clone.Parent = replicatedSpinnerInstances
	task.spawn(function()
		local okSp, Spinner = pcall(function() return require(ReplicatedStorage.Controllers.UI.Spinner) end)
		if not okSp or not Spinner then return end
		local now = tick()
		while alive and tick() - now < 5 and not Spinner:IsOpen() do task.wait(0.1) end
		while alive and tick() - now < 600 and Spinner:IsOpen() do task.wait(0.5) end
		if clone.Parent then clone:Destroy() end
	end)
end

local function deliverFruit(entry)
	local storageName = entry.StorageName
	if x10Flags.realMode and commF then
		if not getPrimeTool(storageName) then
			pcall(function() commF:InvokeServer("LoadFruit", storageName) end)
			local now = os.clock()
			while alive and not getPrimeTool(storageName) and os.clock() - now < 2 do task.wait(0.1) end
		end
		local primeTool = getPrimeTool(storageName)
		if primeTool then
			local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
			if not humanoid then return end
			humanoid:EquipTool(primeTool)
			task.wait(1)
			local handle = primeTool:FindFirstChild("Handle")
			if handle then
				local cFrame = handle.CFrame
				humanoid:UnequipTools()
				task.wait(0.1)
				primeTool.CanBeDropped = true
				primeTool.Parent = workspace
				handle.CFrame = cFrame * CFrame.new(0, 0, -1.5)
				handle.CanCollide = true
				task.wait(2)
				if primeTool.Parent == workspace then
					primeTool.Parent = LocalPlayer.Backpack
				end
			end
			return
		end
	end

	local model = tbl11[storageName]
	if not model then return end
	local clone = model:Clone()
	clone.Name = entry.DisplayName .. " Fruit"
	clone:SetAttribute("X10Fake", true)
	attachFakeFruitDialogue(clone, storageName, entry.DisplayName)
	clone.Parent = LocalPlayer.Backpack
	bind(clone.Equipped, function()
		local fruit = clone:FindFirstChild("Fruit")
		if not fruit then return end
		local animationController = fruit:FindFirstChildWhichIsA("AnimationController")
		if not animationController then return end
		local animator = animationController:FindFirstChildWhichIsA("Animator")
		local animation = fruit:FindFirstChildWhichIsA("Animation", true)
		if animator and animation then
			local track = animator:LoadAnimation(animation)
			track.Looped = true
			track:Play()
		end
	end)
end

local function triggerX10Spin()
	local current = state.enabled and state.current
	local entry = current and entryFor(current.name, current.rarity)
		or nextSelectedFruit or pickCandidateFruit(x10Flags.boostLuck)
	nextSelectedFruit = entry
	state.rolling = true

	task.spawn(function()
		local ok3, result3 = pcall(injectPreviewModel, entry)
		if not ok3 then warn("[X10Lucky] injectPreviewModel failed:", result3) end

		local ok4, result4 = pcall(function()
			local winner = table.clone(entry)
			winner._UID = HttpService:GenerateGUID(false)
			local identity = getthreadidentity and setthreadidentity and getthreadidentity()
			if identity then setthreadidentity(2) end
			local spinner = require(ReplicatedStorage.Controllers.UI.Spinner)
			local opened, failure = pcall(spinner.Open, spinner, { winner }, tbl6, "ZiolesGacha")
			if identity then setthreadidentity(identity) end
			if not opened then error(failure, 0) end
			local now = os.clock()
			while alive and spinner:IsOpen() and os.clock() - now < 600 do task.wait(0.2) end
			if alive then deliverFruit(entry) end
		end)
		if not ok4 then warn("[X10Lucky] spin failed:", result4) end

		state.rolling = false
		if alive then finishDealerSpin() end
	end)
end

do
	local function hasEnoughBeli(cost)
		local ok, val = pcall(function() return LocalPlayer.Data.Beli.Value >= cost end)
		return ok and val or false
	end

	local n2 = 0
	local flag4 = false
	local overrideText = nil
	local tbl12 = {}
	local tbl13 = { btn = Color3.fromRGB(50, 185, 65), stroke = Color3.fromRGB(27, 112, 36), trans = Color3.fromRGB(76, 214, 90) }
	local tbl14 = {}

	local function isBypassActive() return x10Flags.bypassCash or x10Flags.bypassTime end

	local function lockProp(arg, arg2, arg3)
		if tbl14[arg] then return end
		local tbl15 = { prop = arg2, orig = arg[arg2], want = arg3 }
		tbl15.conn = arg:GetPropertyChangedSignal(arg2):Connect(function()
			if arg[arg2] ~= tbl15.want then
				tbl15.orig = arg[arg2]
				arg[arg2] = tbl15.want
			end
		end)
		tbl14[arg] = tbl15
		arg[arg2] = arg3
	end

	local function unlockProps()
		for k, v5 in pairs(tbl14) do
			v5.conn:Disconnect()
			if k.Parent then k[v5.prop] = v5.orig end
		end
		tbl14 = {}
	end

	local function stylePurchaseButton(arg)
		lockProp(arg, "BackgroundColor3", tbl13.btn)
		local uiStrokeObj = arg:FindFirstChildOfClass("UIStroke")
		if uiStrokeObj then lockProp(uiStrokeObj, "Color", tbl13.stroke) end
		local trans = arg:FindFirstChild("Trans")
		if trans and trans:IsA("Frame") then lockProp(trans, "BackgroundColor3", tbl13.trans) end
	end

	local function lockLabelText(arg)
		if tbl12[arg] then return end
		local tbl15 = { orig = arg.Text }
		tbl15.conn = arg:GetPropertyChangedSignal("Text"):Connect(function()
			if overrideText then
				if arg.Text ~= overrideText then tbl15.orig = arg.Text; arg.Text = overrideText end
			else
				tbl15.orig = arg.Text
			end
		end)
		tbl12[arg] = tbl15
		if overrideText then arg.Text = overrideText end
	end

	local function setOverrideText(text2)
		overrideText = text2
		for k, v5 in pairs(tbl12) do
			if k.Parent then k.Text = text2 or v5.orig end
		end
	end

	local function clearPurchaseOverrides()
		overrideText = nil
		for k, v5 in pairs(tbl12) do
			v5.conn:Disconnect()
			if k.Parent then k.Text = v5.orig end
		end
		tbl12 = {}
		unlockProps()
	end

	local function commaText(value)
		local ok, text = pcall(function() return TextUtil.commaValue(value) end)
		return ok and text or tostring(value)
	end

	local function purchaseText()
		if x10Flags.bypassCash then return "FREE" end
		if x10Flags.bypassTime then return n2 > 0 and "$" .. commaText(n2) or "FREE" end
		return nil
	end

	local function wantsDealer()
		return state.enabled or x10Flags.boostLuck or isBypassActive()
	end

	local function attachFakeOverlay(parent)
		local fakeOverlay = parent:FindFirstChild("FakeOverlay")
		if fakeOverlay then fakeOverlay:Destroy() end
		local flag5 = false
		local textButton = Instance.new("TextButton")
		textButton.Name = "FakeOverlay"
		textButton.Size = UDim2.fromScale(1, 1)
		textButton.BackgroundTransparency = 1
		textButton.Text = ""
		textButton.ZIndex = 100
		textButton.Parent = parent

		bind(textButton.Activated, function()
			if flag5 or state.rolling then return end
			if not x10Flags.bypassCash and not hasEnoughBeli(n2) then
				local ok, beli = pcall(function() return LocalPlayer.Data.Beli.Value end)
				setOverrideText(("Need $%s more"):format(commaText(math.max(0, n2 - (ok and beli or 0)))))
				task.delay(2, function() if textButton.Parent then setOverrideText(purchaseText()) end end)
				return
			end
			flag5 = true
			task.delay(0.5, function()
				if not alive then return end
				flag4 = false
				textButton:Destroy()
				if GachaWindow then pcall(function() GachaWindow:Close(true) end) end
				triggerX10Spin()
			end)
		end)

		for _, descendant in ipairs(parent:GetDescendants()) do
			if descendant:IsA("TextLabel") then lockLabelText(descendant) end
		end
		if isBypassActive() then stylePurchaseButton(parent) end
	end

	local function handleZiolesDescendant(arg)
		if arg.Name == "PurchaseButton" and arg:IsA("GuiButton") then
			if arg:FindFirstAncestor("ZiolesGacha_Window") and not arg:FindFirstChild("FakeOverlay") then attachFakeOverlay(arg) end
		elseif arg:IsA("TextLabel") and arg:FindFirstAncestor("PurchaseButton") and arg:FindFirstAncestor("ZiolesGacha_Window") then
			lockLabelText(arg)
		elseif isBypassActive() and arg.Parent and arg.Parent.Name == "PurchaseButton" and arg:FindFirstAncestor("ZiolesGacha_Window") then
			if arg:IsA("UIStroke") then lockProp(arg, "Color", tbl13.stroke)
			elseif arg.Name == "Trans" and arg:IsA("Frame") then lockProp(arg, "BackgroundColor3", tbl13.trans) end
		end
	end

	bind(playerGui.DescendantAdded, function(descendant)
		if flag4 then handleZiolesDescendant(descendant) end
	end)

	local function sweepDealer()
		local window = playerGui:FindFirstChild("ZiolesGacha_Window")
		if window then
			for _, descendant in ipairs(window:GetDescendants()) do handleZiolesDescendant(descendant) end
		end
	end

	function removeOverlays()
		flag4 = false
		clearPurchaseOverrides()
		local window = playerGui:FindFirstChild("ZiolesGacha_Window")
		if window then
			for _, descendant in ipairs(window:GetDescendants()) do
				if descendant.Name == "FakeOverlay" then descendant:Destroy() end
			end
		end
	end

	syncDealer = function()
		removeOverlays()
		flag4 = wantsDealer() and playerGui:FindFirstChild("ZiolesGacha_Window") ~= nil
		if flag4 then
			overrideText = purchaseText()
			sweepDealer()
		end
	end

	if GachaWindow and type(origGachaOpen) == "function" then
		GachaWindow.Open = function(self, name, cost, ...)
			if name == "ZiolesGacha" then
				removeOverlays()
				n2 = type(cost) == "table" and tonumber(cost.Value) or 0
				flag4 = wantsDealer()
				if flag4 then
					overrideText = purchaseText()
					for _, delay in ipairs({ 0, 0.05, 0.15, 0.3, 0.6 }) do
						task.delay(delay, function()
							if alive and flag4 then sweepDealer() end
						end)
					end
				end
			end
			return origGachaOpen(self, name, cost, ...)
		end
	end
end

for _, v5 in ipairs({ LocalPlayer.Backpack, LocalPlayer.Character }) do
	if v5 then
		for _, child in ipairs(v5:GetChildren()) do
			if child:IsA("Tool") and child:GetAttribute("X10Fake") then child:Destroy() end
		end
	end
end

local function getInventoryFruits()
	local ok3, result3 = pcall(function()
		local ItemReplicationService = require(ReplicatedStorage.ItemReplicationService)
		local KEYS = require(ReplicatedStorage.ItemReplicationService.KEYS)
		local ItemConfigMod = require(ReplicatedStorage.ItemConfig)
		local items = ItemReplicationService:GetItems(KEYS.IS_OWNED)
		local items2 = ItemReplicationService:GetItems(KEYS.QUANTITY)
		local items3 = ItemReplicationService:GetItems(KEYS.PREFERRED_MUTATION)
		local tbl2Inv = {}

		if type(items2) == "table" then
			for _, v2 in pairs(items2) do
				if v2.ItemId then tbl2Inv[v2.ItemId] = v2.Value end
			end
		end

		local tbl3Inv = {}
		if type(items3) == "table" then
			for _, v2 in pairs(items3) do
				if v2.ItemId and v2.Value and v2.Value ~= "" then tbl3Inv[v2.ItemId] = true end
			end
		end

		local tbl4Inv = {}
		if type(items) == "table" then
			for _, item in pairs(items) do
				if item.Value == true and item.ItemId then
					local okCfg, resCfg = pcall(function() return ItemConfigMod.tryGet(item.ItemId) end)
					if okCfg and type(resCfg) == "table" and resCfg.Display and resCfg.Display.Category == "Blox Fruit" then
						local storageKey = resCfg.Index and resCfg.Index.StorageKey
						local name = resCfg.Display.Name
						storageKey = name and name ~= "" and name or storageKey or ""
						local idType = resCfg.Index and resCfg.Index.IdType
						local str3
						if idType == "PhysicalMoveset" then
							str3 = tbl3Inv[item.ItemId] and "Mutated Fruit" or "Blox Fruit"
						elseif idType == "Redeemable" then
							str3 = "Premium"
						end
						if str3 then
							table.insert(tbl4Inv, {
								ItemId = item.ItemId,
								Id = item.ItemId,
								Name = resCfg.Index and resCfg.Index.StorageKey or storageKey,
								DisplayName = storageKey,
								Type = str3,
								Rarity = resCfg.Quality and resCfg.Quality.RarityValue or 0,
								Value = resCfg.Quality and resCfg.Quality.MoneyPrice or 0,
								Count = tbl2Inv[item.ItemId] or 1,
							})
						end
					end
				end
			end
		end
		return tbl4Inv
	end)
	if not ok3 then
		warn("[BF Spinner] getInventory failed:", result3)
		return {}
	end
	return result3 or {}
end

local function preloadX10Mythicals()
	task.spawn(function()
		local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		if not alive then return end
		local inv = getInventoryFruits()
		local mythList = {}
		for _, v6 in pairs(inv) do
			if v6.Type == "Blox Fruit" and (v6.Rarity or 0) == 4 then
				table.insert(mythList, v6)
			end
		end

		for _, v6 in ipairs(mythList) do
			if not alive then return end
			local name = v6.Name or (v6.DisplayName .. "-" .. v6.DisplayName)
			local displayName = v6.DisplayName or name
			local cached = replicatedFruits:FindFirstChild(name)
			if cached then
				tbl10[name] = true
				tbl11[name] = cached
			elseif commF then
				pcall(function() commF:InvokeServer("LoadFruit", name) end)
				local v7 = nil
				local now = tick()
				while alive and tick() - now < 3 do
					local v8 = LocalPlayer.Backpack:FindFirstChild(displayName .. " Fruit") or LocalPlayer.Backpack:FindFirstChild(v6.Name .. " Fruit")
					if v8 then v7 = v8; break else task.wait(0.1) end
				end
				if v7 then
					tbl10[name] = true
					pcall(function()
						local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
						if humanoid then
							humanoid:EquipTool(v7)
							task.wait(1)
							local v8 = workspace:FindFirstChild("Characters") and workspace.Characters:FindFirstChild(LocalPlayer.Name)
							if v8 then v8 = v8:FindFirstChild(displayName .. " Fruit") or v8:FindFirstChild(v6.Name .. " Fruit") end
							if v8 then
								local clone2 = v8:Clone()
								clone2.Name = name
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
								tbl11[name] = clone2
								commF:InvokeServer("StoreFruit", name, v8)
							end
						end
					end)
					task.wait(0.8)
				end
			end
		end

		for i = #tbl9, 1, -1 do tbl9[i] = nil end
		for _, v6 in ipairs(tbl7) do
			if tbl10[v6.StorageName] then table.insert(tbl9, v6) end
		end

		if alive and x10Flags.boostLuck and #tbl9 > 0 and not state.rolling and not table.find(tbl9, nextSelectedFruit) then
			nextSelectedFruit = pickCandidateFruit(true)
			updateCenterScannerWithFruit(nextSelectedFruit, "Next roll ready")
		end
	end)
end

local function cleanupX10()
	removeOverlays()
	if GachaWindow and origGachaOpen then GachaWindow.Open = origGachaOpen end
	if SpinnerUtil and origApplyImage then SpinnerUtil.applyImage = origApplyImage end
	if bannerConn then pcall(function() bannerConn:Disconnect() end) end
	if bannerGui then pcall(function() bannerGui:Destroy() end) end
	for _, containerObj in ipairs({ LocalPlayer.Backpack, LocalPlayer.Character }) do
		if containerObj then
			for _, child in ipairs(containerObj:GetChildren()) do
				if child:IsA("Tool") and child:GetAttribute("X10Fake") then child:Destroy() end
			end
		end
	end
end

ENV.__FruitSpinPredictorDestroy = function()
	alive = false
	cleanupX10()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() gui:Destroy() end)
end

local W, H, HEADER = 278, 406, 44
local CARD_W, CARD_H = W - 20, 176

local Holder = frame({ Name = "Holder", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, -H / 2 + 24),
	Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Parent = gui })
local rootScale = new("UIScale", { Parent = Holder })
local Pop = frame({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = Holder })
local mainScale = new("UIScale", { Scale = 0.9, Parent = Pop })

local Main = frame({ Name = "Main", Active = true, Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.white, ClipsDescendants = true,
	ZIndex = 2, Parent = Pop }, { corner(14), grad({ C.bg1, C.bg0, C.sea }, 100) })
local borderStroke = stroke(C.white, 2, 0); borderStroke.Parent = Main
local borderGrad = grad({ C.cyan, C.blue, C.purple, C.blue, C.cyan }, 0); borderGrad.Parent = borderStroke

------------------------------------------------------------------------
-- HEADER
------------------------------------------------------------------------
local Header = frame({ Name = "Header", Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1, ZIndex = 4, Parent = Main })
local DragHandle = new("TextButton", { Name = "DragHandle", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
	Text = "", AutoButtonColor = false, Active = true, ZIndex = 6, Parent = Header })

local headIcon = frame({ Position = UDim2.fromOffset(9, 7), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = C.panel,
	ZIndex = 5, Parent = Header }, { corner(8) })
stroke(C.cyan, 1.2, 0.2).Parent = headIcon
local headFruit = makeFruit(headIcon, 17, 6)
headFruit.grad.Color = ColorSequence.new(C.cyan, C.purple)
for _, s in ipairs(headFruit.swirls) do s.Color = Color3.fromRGB(30, 20, 80) end

label({ Position = UDim2.fromOffset(46, 7), Size = UDim2.new(1, -106, 0, 18), Text = "Fruit Spin Predictor",
	Font = F_TITLE, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = Header },
	{ textStroke(C.ink, 1.5) })
local brandLbl = label({ Position = UDim2.fromOffset(47, 25), Size = UDim2.new(1, -106, 0, 12),
	Text = CONFIG.BrandName .. " • " .. CONFIG.BrandTag .. " " .. CONFIG.Version, Font = F_BOLD, TextSize = 9,
	TextColor3 = C.white, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = Header })
local brandGrad = grad({ C.cyan, C.blue, C.purple, C.cyan }, 0); brandGrad.Parent = brandLbl

local function headerButton(text, xOff)
	local b = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, xOff, 0, 10), Size = UDim2.fromOffset(23, 23),
		BackgroundColor3 = C.panel, AutoButtonColor = false, Text = text, Font = F_TITLE, TextSize = 15,
		TextColor3 = C.text, ZIndex = 6, Parent = Header }, { corner(7), textStroke(C.ink, 1) })
	local s = stroke(C.line, 1.2, 0); s.Parent = b
	return b, s
end
local MinBtn, minStroke = headerButton("–", -37)
local CloseBtn, closeStroke = headerButton("X", -10)

frame({ Position = UDim2.new(0, 14, 0, HEADER - 2), Size = UDim2.new(1, -28, 0, 2), BackgroundColor3 = C.cyan,
	ZIndex = 5, Parent = Main }, { new("UIGradient", { Transparency = fadeEdges(0) }) })

------------------------------------------------------------------------
-- BODY
------------------------------------------------------------------------
local Body = frame({ Name = "Body", Position = UDim2.fromOffset(0, HEADER), Size = UDim2.new(1, 0, 1, -HEADER),
	BackgroundTransparency = 1, ZIndex = 3, Parent = Main })

local ToggleRow = frame({ Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 38), BackgroundColor3 = C.panel,
	ZIndex = 4, Parent = Body }, { corner(10) })
local toggleRowStroke = stroke(C.line, 1.2, 0); toggleRowStroke.Parent = ToggleRow
label({ Position = UDim2.fromOffset(11, 5), Size = UDim2.new(1, -64, 0, 15), Text = "Enable Fruit Predictor",
	Font = F_TITLE, TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = ToggleRow },
	{ textStroke(C.ink, 1) })
local toggleSub = label({ Position = UDim2.fromOffset(11, 22), Size = UDim2.new(1, -64, 0, 11), Text = "OFF",
	Font = F_BOLD, TextSize = 9, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = ToggleRow })
local Switch = frame({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 20),
	BackgroundColor3 = C.off, ZIndex = 5, Parent = ToggleRow }, { circle(), stroke(C.ink, 1, 0.3) })
local switchGrad = grad({ C.cyan, C.blue, C.purple }, 0); switchGrad.Enabled = false; switchGrad.Parent = Switch
local Knob = frame({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(14, 14),
	BackgroundColor3 = Color3.fromRGB(185, 192, 212), ZIndex = 6, Parent = Switch }, { circle() })
local ToggleHit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 7, Parent = ToggleRow })

local modSpecs = {
	{ key = "boostLuck",  text = "Boost\nLuck",   dot = Color3.fromRGB(80, 215, 95),  bgOn = Color3.fromRGB(34, 74, 50),  stroke = Color3.fromRGB(58, 125, 76) },
	{ key = "bypassTime", text = "Bypass\nTime",   dot = Color3.fromRGB(0, 220, 240), bgOn = Color3.fromRGB(14, 70, 84),  stroke = Color3.fromRGB(56, 108, 160) },
	{ key = "bypassCash", text = "Bypass\nMoney",  dot = Color3.fromRGB(255, 200, 65), bgOn = Color3.fromRGB(82, 64, 28),  stroke = Color3.fromRGB(145, 112, 46) },
}

local MOD_OFF = Color3.fromRGB(24, 29, 48)
local ModRow = frame({ Name = "ModRow", Position = UDim2.fromOffset(10, 48), Size = UDim2.new(1, -20, 0, 36),
	BackgroundTransparency = 1, ZIndex = 4, Parent = Body })
local modGap = 6
local modW = math.floor((W - 20 - modGap * 2) / 3)

for idx, spec in ipairs(modSpecs) do
	local xPos = (idx - 1) * (modW + modGap)
	local btn = new("TextButton", {
		Name = "Mod_" .. spec.key,
		Position = UDim2.fromOffset(xPos, 0),
		Size = UDim2.fromOffset(modW, 36),
		BackgroundColor3 = MOD_OFF,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 5,
		Parent = ModRow,
	}, { corner(8) })
	local st = stroke(C.line, 1.1, 0.25)
	st.Parent = btn

	local dot = frame({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 7, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = C.gray,
		ZIndex = 6,
		Parent = btn,
	}, { circle() })

	local text = label({
		Position = UDim2.fromOffset(18, 1),
		Size = UDim2.new(1, -20, 1, -2),
		Text = spec.text,
		Font = F_BOLD,
		TextSize = 10,
		TextColor3 = C.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LineHeight = 0.95,
		ZIndex = 6,
		Parent = btn,
	}, { textStroke(C.ink, 1) })

	local function applyMod(on)
		x10Flags[spec.key] = on
		tween(btn, 0.16, { BackgroundColor3 = on and spec.bgOn or MOD_OFF })
		tween(st, 0.16, { Color = on and spec.dot or C.line, Transparency = on and 0 or 0.25, Thickness = on and 1.5 or 1.1 })
		tween(dot, 0.16, { BackgroundColor3 = on and spec.dot or C.gray })
		tween(text, 0.16, { TextColor3 = on and C.text or C.sub })
		if spec.key == "boostLuck" and not state.rolling then
			nextSelectedFruit = pickCandidateFruit(on)
			updateCenterScannerWithFruit(nextSelectedFruit, on and "Boost Luck ON" or "Boost Luck OFF")
		end
		syncDealer()
	end

	bind(btn.Activated, function() applyMod(not x10Flags[spec.key]) end)
end

local StatusChip = frame({ Position = UDim2.fromOffset(10, 90), Size = UDim2.fromOffset(0, 21), AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = C.gray, BackgroundTransparency = 0.82, ZIndex = 4, Parent = Body }, {
	circle(), new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 9) }),
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5) }),
})
local statusStroke = stroke(C.gray, 1, 0.4); statusStroke.Parent = StatusChip
local StatusDot = frame({ Size = UDim2.fromOffset(6, 6), BackgroundColor3 = C.gray, ZIndex = 5, LayoutOrder = 1, Parent = StatusChip }, { circle() })
local StatusText = label({ Size = UDim2.fromOffset(0, 21), AutomaticSize = Enum.AutomaticSize.X, Text = "Waiting",
	Font = F_BOLD, TextSize = 9.5, TextColor3 = C.gray, ZIndex = 5, LayoutOrder = 2, Parent = StatusChip })
local UpdatedLbl = label({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 90), Size = UDim2.fromOffset(120, 21),
	Text = "No data yet", TextSize = 9, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4, Parent = Body })

local Card = frame({ Name = "Card", Position = UDim2.fromOffset(10, 118), Size = UDim2.new(1, -20, 0, CARD_H),
	BackgroundColor3 = C.white, ClipsDescendants = true, ZIndex = 4, Parent = Body },
	{ corner(12), grad({ Color3.fromRGB(28, 36, 62), Color3.fromRGB(12, 16, 30), C.sea }, 90) })
local cardStroke = stroke(C.line, 1.6, 0); cardStroke.Parent = Card
local cardTint = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.cyan, BackgroundTransparency = 1, ZIndex = 4, Parent = Card },
	{ corner(12), new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.15) }) })

local waves = {}
for li, spec in ipairs({ { C.blue, 0.7, 26, 16, 4 }, { C.cyan, 0.84, 20, -24, 10 } }) do
	local col, tr, sz, speed, rise = table.unpack(spec)
	local layer = { dots = {}, tr = tr, sp = speed, gap = sz * 0.8, y = CARD_H - rise - sz * 0.35, ph = li }
	for i = 1, math.ceil(CARD_W / layer.gap) + 2 do
		layer.dots[i] = frame({ AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = col,
			BackgroundTransparency = tr, ZIndex = 4, Parent = Card }, { circle() })
	end
	waves[li] = layer
end

local FX = frame({ Name = "FX", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5, Parent = Card })
local Flash = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.white, BackgroundTransparency = 1, ZIndex = 14, Parent = Card }, { corner(12) })

local function view(name)
	return frame({ Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 6, Parent = Card })
end
local EmptyView, ScanView, ReelView, ResultView = view("Empty"), view("Scan"), view("Reel"), view("Result")

local EmptyIcon = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 66), Size = UDim2.fromOffset(58, 58),
	BackgroundColor3 = C.panel, ZIndex = 6, Parent = EmptyView }, { circle() })
local emptyIconStroke = stroke(C.line, 2, 0); emptyIconStroke.Parent = EmptyIcon
local EmptyGlyph = label({ Size = UDim2.fromScale(1, 1), Text = "?", Font = F_TITLE, TextSize = 28, TextColor3 = C.sub,
	ZIndex = 7, Parent = EmptyIcon }, { textStroke(C.ink, 1.5) })
local EmptyTitle = label({ Position = UDim2.fromOffset(0, 104), Size = UDim2.new(1, 0, 0, 18), Text = "No Fruit Detected",
	Font = F_TITLE, TextSize = 14, ZIndex = 6, Parent = EmptyView }, { textStroke(C.ink, 1.5) })
local EmptySub = label({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 124), Size = UDim2.new(1, -28, 0, 28),
	Text = "Turn on the predictor to see the next shop fruit.", TextSize = 10, TextColor3 = C.sub, TextWrapped = true, ZIndex = 6, Parent = EmptyView })

local Radar = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(86, 86),
	BackgroundColor3 = C.cyan, BackgroundTransparency = 0.9, ZIndex = 6, Parent = ScanView }, { circle(), stroke(C.cyan, 1.5, 0.15) })
frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(48, 48),
	BackgroundTransparency = 1, ZIndex = 6, Parent = Radar }, { circle(), stroke(C.cyan, 1, 0.5) })
frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(7, 7),
	BackgroundColor3 = C.cyan, ZIndex = 8, Parent = Radar }, { circle() })
local RadarSweep = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(82, 3),
	BackgroundColor3 = C.cyan, ZIndex = 7, Parent = Radar }, { new("UIGradient", { Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0) }) }) })
label({ Position = UDim2.fromOffset(0, 111), Size = UDim2.new(1, 0, 0, 16), Text = "Scanning Dealer...",
	Font = F_TITLE, TextSize = 13, TextColor3 = C.cyan, ZIndex = 8, Parent = ScanView }, { textStroke(C.ink, 1.5) })
local ProgTrack = frame({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 133), Size = UDim2.fromOffset(150, 6),
	BackgroundColor3 = C.ink, ZIndex = 6, Parent = ScanView }, { circle(), stroke(C.line, 1, 0) })
local ProgFill = frame({ Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.white, ZIndex = 7, Parent = ProgTrack },
	{ circle(), grad({ C.cyan, C.blue, C.purple }, 0) })
local ScanLine = frame({ Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = C.cyan, ZIndex = 8, Parent = ScanView },
	{ new("UIGradient", { Transparency = fadeEdges(0.05) }) })
frame({ AnchorPoint = Vector2.new(0, 1), Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = C.cyan, ZIndex = 7, Parent = ScanLine },
	{ new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.8) }) })

-- Reel view (in-game fruit sprite or emoji fallback)
label({ Position = UDim2.fromOffset(0, 13), Size = UDim2.new(1, 0, 0, 16), Text = "SPINNING...",
	Font = F_TITLE, TextSize = 13, TextColor3 = C.gold, ZIndex = 7, Parent = ReelView }, { textStroke(C.ink, 1.5) })
local Slot = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 85), Size = UDim2.fromOffset(207, 76),
	BackgroundColor3 = C.ink, ZIndex = 6, Parent = ReelView }, { corner(12) })
local slotStroke = stroke(C.gold, 2, 0); slotStroke.Parent = Slot
local slotScale = new("UIScale", { Parent = Slot })
for _, arrow in ipairs({ { ">", 7 }, { "<", 185 } }) do
	label({ Position = UDim2.fromOffset(arrow[2], 0), Size = UDim2.new(0, 15, 1, 0), Text = arrow[1],
		Font = F_TITLE, TextSize = 20, TextColor3 = C.gold, ZIndex = 8, Parent = Slot })
end
local ReelBox = frame({ Position = UDim2.fromOffset(22, 13), Size = UDim2.fromOffset(50, 50),
	BackgroundColor3 = C.panel, ZIndex = 7, Parent = Slot }, { corner(10) })
local reelBoxStroke = stroke(C.line, 1.4, 0.15); reelBoxStroke.Parent = ReelBox
local ReelSprite = new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.9, 0.9),
	BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = "", Visible = false, ZIndex = 8, Parent = ReelBox })
local ReelEmoji = label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.9, 0.9),
	Text = "", TextSize = 28, Visible = false, ZIndex = 9, Parent = ReelBox })
local ReelName = label({ Position = UDim2.fromOffset(81, 0), Size = UDim2.new(0, 102, 1, 0), Text = "",
	Font = F_TITLE, TextSize = 17, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8, Parent = Slot },
	{ textStroke(C.ink, 1.5), new("UITextSizeConstraint", { MaxTextSize = 17 }) })

-- Result view (in-game fruit sprite from ItemConfig)
local ICON_X, ICON_Y = CARD_W / 2, 63

label({ Position = UDim2.fromOffset(0, 7), Size = UDim2.new(1, 0, 0, 12), Text = "NEXT SHOP FRUIT",
	Font = F_BOLD, TextSize = 9, TextColor3 = C.sub, ZIndex = 12, Parent = ResultView }, { textStroke(C.ink, 1) })
local ResultName = label({ Position = UDim2.fromOffset(0, 106), Size = UDim2.new(1, 0, 0, 24), Text = "",
	Font = F_TITLE, TextSize = 20, ZIndex = 10, Parent = ResultView }, { textStroke(C.ink, 1.8) })
local Pill = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 141), Size = UDim2.fromOffset(0, 17),
	AutomaticSize = Enum.AutomaticSize.X, ZIndex = 10, Parent = ResultView },
	{ circle(), new("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }) })
local pillStroke = stroke(C.gold, 1.4, 0); pillStroke.Parent = Pill
local PillText = label({ Size = UDim2.fromOffset(0, 17), AutomaticSize = Enum.AutomaticSize.X, Text = "",
	Font = F_TITLE, TextSize = 10.5, ZIndex = 11, Parent = Pill }, { textStroke(C.ink, 1) })
local DropLbl = label({ Position = UDim2.fromOffset(0, 154), Size = UDim2.new(1, 0, 0, 14), Text = "", RichText = true,
	TextSize = 9.5, ZIndex = 10, Parent = ResultView }, { textStroke(C.ink, 1) })

local rays = {}
for i = 1, 12 do
	rays[i] = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(i % 2 == 0 and 4 or 7, 34),
		BackgroundColor3 = C.cyan, BackgroundTransparency = 1, ZIndex = 6, Parent = ResultView },
		{ corner(4), new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.15) }) })
end
local Halo = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(ICON_X, ICON_Y), Size = UDim2.fromOffset(108, 108),
	BackgroundColor3 = C.cyan, BackgroundTransparency = 0.9, ZIndex = 6, Parent = ResultView }, { circle() })
local GlowRing = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(ICON_X, ICON_Y), Size = UDim2.fromOffset(92, 92),
	BackgroundColor3 = C.cyan, BackgroundTransparency = 0.82, ZIndex = 6, Parent = ResultView }, { circle() })
local ringStroke = stroke(C.cyan, 2.5, 0.1); ringStroke.Parent = GlowRing
local glowScale = new("UIScale", { Parent = GlowRing })
local haloScale = new("UIScale", { Parent = Halo })

local IconHolder = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(ICON_X, ICON_Y), Size = UDim2.fromOffset(73, 73),
	BackgroundColor3 = C.ink, ZIndex = 7, Parent = ResultView }, { circle() })
local iconStroke = stroke(C.cyan, 2.5, 0); iconStroke.Parent = IconHolder
local iconScale = new("UIScale", { Scale = 0, Parent = IconHolder })
local IconImage = new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.88, 0.88),
	BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = "", Visible = false, ZIndex = 8, Parent = IconHolder })
local FruitEmojiLbl = label({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.85, 0.85),
	Text = "", TextSize = 44, Visible = false, ZIndex = 9, Parent = IconHolder })

local Shine = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(-0.3, 0, 0.5, 0), Size = UDim2.new(0, 34, 1.6, 0),
	Rotation = 18, BackgroundColor3 = C.white, ZIndex = 13, Parent = Card }, { new("UIGradient", { Transparency = fadeEdges(0.78) }) })

-- Refresh Fruit Button
local BtnBase = frame({ Position = UDim2.fromOffset(10, 300), Size = UDim2.new(1, -20, 0, 33), BackgroundColor3 = Color3.fromRGB(28, 30, 46),
	ZIndex = 4, Parent = Body }, { corner(10) })
local RefreshBtn = new("TextButton", { Position = UDim2.fromOffset(0, -3), Size = UDim2.fromScale(1, 1), AutoButtonColor = false,
	BackgroundColor3 = C.off, Text = "", ZIndex = 5, Parent = BtnBase }, { corner(10) })
local refreshGrad = grad({ C.cyan, C.blue, C.purple }, 0); refreshGrad.Enabled = false; refreshGrad.Parent = RefreshBtn
local refreshStroke = stroke(C.ink, 1.5, 0); refreshStroke.Parent = RefreshBtn
frame({ Position = UDim2.fromOffset(6, 3), Size = UDim2.new(1, -12, 0, 8), BackgroundColor3 = C.white, BackgroundTransparency = 0.82,
	ZIndex = 6, Parent = RefreshBtn }, { corner(4) })
local RefreshLbl = label({ Size = UDim2.fromScale(1, 1), Text = "Refresh Fruit", Font = F_TITLE, TextSize = 15,
	TextColor3 = C.sub, ZIndex = 7, Parent = RefreshBtn }, { textStroke(C.ink, 1.5) })
local Spinner = frame({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, -44, 0.5, 0), Size = UDim2.fromOffset(13, 13),
	BackgroundTransparency = 1, Visible = false, ZIndex = 7, Parent = RefreshBtn }, { circle() })
local spinStroke = stroke(C.white, 2.2, 0); spinStroke.Parent = Spinner
new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = spinStroke })

-- Footer (Discord button removed from here)
local HideKeyLbl = label({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 340), Size = UDim2.fromOffset(120, 14),
	Text = CONFIG.ToggleKey.Name .. " = hide", TextSize = 9, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4, Parent = Body })

------------------------------------------------------------------------
-- WHOLE-WINDOW FADE
------------------------------------------------------------------------
local function snapshot(root)
	local list = {}
	for _, o in ipairs(root:GetDescendants()) do
		if o:IsA("GuiObject") then
			local e = { o = o, p = { BackgroundTransparency = o.BackgroundTransparency } }
			if o:IsA("TextLabel") or o:IsA("TextButton") then e.p.TextTransparency = o.TextTransparency end
			if o:IsA("ImageLabel") then e.p.ImageTransparency = o.ImageTransparency end
			table.insert(list, e)
		elseif o:IsA("UIStroke") then
			table.insert(list, { o = o, p = { Transparency = o.Transparency } })
		end
	end
	return list
end
local function fadeAll(list, show, t)
	for _, e in ipairs(list) do
		local goal = {}
		for k, v in pairs(e.p) do if show then e.o[k] = 1; goal[k] = v else goal[k] = 1 end end
		tween(e.o, t, goal)
	end
end

------------------------------------------------------------------------
-- STATE
------------------------------------------------------------------------
local function rarityInfo(r) return RARITY[r] or RARITY.Unknown end

local function setStatus(kind, rarity)
	state.status = kind
	local col = (kind == "Scanning" and C.cyan) or (kind == "Error" and C.red)
		or (kind == "Detected" and rarityInfo(rarity).color) or C.gray
	StatusText.Text = kind
	tween(StatusText, 0.25, { TextColor3 = col })
	tween(StatusDot, 0.25, { BackgroundColor3 = col, BackgroundTransparency = 0 })
	tween(StatusChip, 0.25, { BackgroundColor3 = col })
	tween(statusStroke, 0.25, { Color = col })
end
local function stamp(text) UpdatedLbl.Text = text or ("Updated " .. os.date("%H:%M:%S")) end

local VIEWS = { Empty = EmptyView, Scan = ScanView, Reel = ReelView, Result = ResultView }
local function showView(name)
	if state.view == name then return end
	for n, v in pairs(VIEWS) do v.Visible = (n == name) end
	state.view = name
	local v = VIEWS[name]
	v.Position = UDim2.fromOffset(0, 10)
	tween(v, 0.35, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back)
end

local function clearFX()
	state.fx, state.fxLevel, state.rays = nil, 0, false
	for _, c in ipairs(FX:GetChildren()) do c:Destroy() end
	for _, r in ipairs(rays) do r.BackgroundTransparency = 1 end
	tween(cardStroke, 0.3, { Color = C.line, Transparency = 0 })
	tween(cardTint, 0.3, { BackgroundTransparency = 1 })
end

local function showEmpty(title, sub, kind)
	clearFX()
	EmptyTitle.Text, EmptySub.Text = title, sub
	local col = (kind == "error" and C.red) or (kind == "source" and C.cyan) or C.sub
	EmptyGlyph.Text = (kind == "error" and "!") or (kind == "source" and "i") or "?"
	EmptyGlyph.TextColor3 = col
	emptyIconStroke.Color = kind and col or C.line
	showView("Empty")
end

local function setButtonEnabled(on)
	refreshGrad.Enabled = on
	tween(RefreshBtn, 0.3, { BackgroundColor3 = on and C.white or C.off })
	tween(RefreshLbl, 0.3, { TextColor3 = on and C.white or C.sub })
end
local function setButtonLoading(on)
	Spinner.Visible = on
	RefreshLbl.Text = on and "    Scanning..." or "Refresh Fruit"
end

------------------------------------------------------------------------
-- FX
------------------------------------------------------------------------
local function fxCount() return #FX:GetChildren() end

local function spawnParticle(color, fromX, fromY, dx, dy, life)
	if fxCount() > (MOBILE and 22 or 42) then return end
	local sz = math.random(3, 6)
	local p = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(sz, sz),
		Position = UDim2.fromOffset(fromX or math.random(24, CARD_W - 24), fromY or math.random(110, CARD_H - 10)),
		BackgroundColor3 = (math.random() < 0.3) and C.white or color, BackgroundTransparency = 0.05, ZIndex = 5, Parent = FX }, { circle() })
	tween(p, life or math.random(12, 20) / 10, {
		Position = p.Position + UDim2.fromOffset(dx or math.random(-14, 14), dy or -math.random(50, 100)),
		BackgroundTransparency = 1, Size = UDim2.fromOffset(1, 1),
	}, Enum.EasingStyle.Sine).Completed:Connect(function() p:Destroy() end)
end

local function spawnStar(color)
	if fxCount() > (MOBILE and 22 or 42) then return end
	local s = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1,
		Position = UDim2.fromOffset(math.random(12, CARD_W - 12), math.random(12, CARD_H - 30)), Rotation = math.random(0, 45),
		ZIndex = 5, Parent = FX })
	local sc = new("UIScale", { Scale = 0.2, Parent = s })
	local bars = {
		frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = color, BackgroundTransparency = 1, Parent = s }, { circle() }),
		frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 2, 1, 0),
			BackgroundColor3 = C.white, BackgroundTransparency = 1, Parent = s }, { circle() }),
	}
	tween(sc, 0.35, { Scale = 1.2 }, Enum.EasingStyle.Back)
	for _, b in ipairs(bars) do tween(b, 0.35, { BackgroundTransparency = 0 }) end
	task.delay(0.4, function()
		if not s.Parent then return end
		tween(sc, 0.5, { Scale = 0 })
		for _, b in ipairs(bars) do tween(b, 0.5, { BackgroundTransparency = 1 }) end
		task.delay(0.55, function() s:Destroy() end)
	end)
end

local function spawnShockwave(color)
	local ring = frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(ICON_X, ICON_Y), Size = UDim2.fromOffset(72, 72),
		BackgroundTransparency = 1, ZIndex = 5, Parent = FX }, { circle() })
	local st = stroke(color, 3, 0.1); st.Parent = ring
	local sc = new("UIScale", { Parent = ring })
	tween(sc, 0.8, { Scale = 2.4 }, Enum.EasingStyle.Quad)
	tween(st, 0.8, { Transparency = 1, Thickness = 1 }).Completed:Connect(function() ring:Destroy() end)
end

local function spawnLightning(color)
	local ang = math.random() * math.pi * 2
	local x, y = ICON_X + math.cos(ang) * 40, ICON_Y + math.sin(ang) * 40
	local parts = {}
	for _ = 1, 4 do
		local len = math.random(9, 16)
		local a = ang + (math.random() - 0.5) * 1.6
		local nx, ny = x + math.cos(a) * len, y + math.sin(a) * len
		local mid = UDim2.fromOffset((x + nx) / 2, (y + ny) / 2)
		table.insert(parts, frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = mid, Size = UDim2.fromOffset(len + 2, 7),
			Rotation = math.deg(a), BackgroundColor3 = color, BackgroundTransparency = 0.5, ZIndex = 5, Parent = FX }, { circle() }))
		table.insert(parts, frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = mid, Size = UDim2.fromOffset(len + 2, 2),
			Rotation = math.deg(a), BackgroundColor3 = C.white, ZIndex = 5, Parent = FX }))
		x, y = nx, ny
	end
	cardTint.BackgroundTransparency = 0.75
	tween(cardTint, 0.35, { BackgroundTransparency = 0.9 })
	for _, p in ipairs(parts) do tween(p, 0.3, { BackgroundTransparency = 1 }).Completed:Connect(function() p:Destroy() end) end
end

local function shineSweep()
	Shine.Position = UDim2.new(-0.3, 0, 0.5, 0)
	tween(Shine, 0.85, { Position = UDim2.new(1.3, 0, 0.5, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
end

local function shake(power)
	task.spawn(function()
		for i = 1, 7 do
			local p = math.max(1, math.floor(power * (1 - i / 8)))
			Pop.Position = UDim2.new(0.5, math.random(-p, p), 0, math.random(-p, p))
			task.wait(0.03)
		end
		Pop.Position = UDim2.fromScale(0.5, 0)
	end)
end

local function applySpriteToImageLabel(imgLabel, sprite, fallbackImage)
	if sprite and sprite.Image and sprite.Image ~= "" then
		imgLabel.Image = sprite.Image
		imgLabel.ImageRectOffset = sprite.ImageRectOffset or Vector2.new(0, 0)
		imgLabel.ImageRectSize = sprite.ImageRectSize or Vector2.new(0, 0)
		return true
	elseif fallbackImage and fallbackImage ~= "" then
		imgLabel.Image = fallbackImage
		imgLabel.ImageRectOffset = Vector2.new(0, 0)
		imgLabel.ImageRectSize = Vector2.new(0, 0)
		return true
	end
	return false
end

------------------------------------------------------------------------
-- REEL + REVEAL (in-game fruit sprite)
------------------------------------------------------------------------
local function spinReel(final, my)
	showView("Reel")
	slotScale.Scale = 1
	slotStroke.Color = C.gold
	local steps, start = 18, math.random(#REEL_LIST)
	for i = 1, steps do
		if not alive or my ~= state.token then return false end
		local pick = (i == steps) and final or REEL_LIST[(start + i) % #REEL_LIST + 1]
		local col = rarityInfo(pick.rarity).color
		if applySpriteToImageLabel(ReelSprite, resolveGameFruitSprite(pick.name), pick.icon) then
			ReelSprite.Visible = true
			ReelEmoji.Visible = false
		else
			ReelSprite.Visible = false
			ReelEmoji.Text = getFruitEmoji(pick.name)
			ReelEmoji.Visible = true
		end
		ReelName.Text, ReelName.TextColor3, reelBoxStroke.Color = pick.name, col, col
		slotScale.Scale = 0.96
		tween(slotScale, 0.07, { Scale = 1 })
		task.wait(0.03 + (i / steps) ^ 3 * 0.22)
	end
	if not alive or my ~= state.token then return false end
	slotStroke.Color = rarityInfo(final.rarity).color
	slotScale.Scale = 1.06
	tween(slotScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	task.wait(0.45)
	return alive and my == state.token
end

local function reveal(data)
	state.current = data
	local info = rarityInfo(data.rarity)
	local col = info.color
	local special = info.fx >= 2
	clearFX()
	state.fx, state.fxLevel, state.rays = col, info.fx, info.fx >= 1

	GlowRing.BackgroundColor3, ringStroke.Color, Halo.BackgroundColor3 = col, col, col
	iconStroke.Color = special and C.gold or col
	for i, r in ipairs(rays) do r.BackgroundColor3 = (info.fx == 3 and i % 2 == 0) and C.gold or col end
	cardTint.BackgroundColor3 = col
	tween(cardTint, 0.5, { BackgroundTransparency = 0.9 })
	tween(cardStroke, 0.4, { Color = special and C.gold or col })

	local sp = data.sprite or resolveGameFruitSprite(data.name)
	if applySpriteToImageLabel(IconImage, sp, data.icon) then
		IconImage.Visible = true
		FruitEmojiLbl.Visible = false
	else
		IconImage.Visible = false
		FruitEmojiLbl.Text = getFruitEmoji(data.name)
		FruitEmojiLbl.Visible = true
	end

	ResultName.Text, ResultName.TextColor3 = data.name, col
	PillText.Text = data.rarity:upper()
	Pill.BackgroundColor3, pillStroke.Color = col, special and C.gold or col
	Pill.BackgroundTransparency, PillText.TextTransparency = 1, 1
	tween(Pill, 0.5, { BackgroundTransparency = 0 })
	tween(PillText, 0.5, { TextTransparency = 0 })
	DropLbl.Text = ('Shop Drop: <b>%s</b>  |  Rarity: <font color="#%s">%s</font>'):format(data.name, col:ToHex(), data.rarity)

	showView("Result")
	Flash.BackgroundTransparency = special and 0.15 or 0.45
	tween(Flash, 0.6, { BackgroundTransparency = 1 })
	if special then shake(info.fx == 3 and 6 or 4) end

	iconScale.Scale = 0
	tween(iconScale, 0.34, { Scale = 1.18 }, Enum.EasingStyle.Back).Completed:Connect(function()
		tween(iconScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Sine)
	end)

	spawnShockwave(col)
	if special then task.delay(0.15, function() spawnShockwave(C.gold) end) end
	local n = 10 + info.fx * 5
	for i = 1, n do
		local a = (i / n) * math.pi * 2
		spawnParticle((special and i % 3 == 0) and C.gold or col, ICON_X, ICON_Y,
			math.cos(a) * math.random(50, 80), math.sin(a) * math.random(50, 80), 0.75)
	end
	task.delay(0.3, shineSweep)
end

------------------------------------------------------------------------
-- DATA SOURCE (real data + X100 Lucky fallback)
------------------------------------------------------------------------
local function normalize(d, sourceName)
	local fruit = d.fruit or d.Fruit or d.name or d.Name
	if type(fruit) ~= "string" or fruit:match("^%s*$") then return nil, "Prediction data has no fruit name." end
	fruit = fruit:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s*[Ff]ruit$", "")
	local known = FRUIT_LOOKUP[fruit:lower()]
	local name = known and known.name or fruit
	local rarity = tostring(d.rarity or d.Rarity or (known and known.rarity) or "Unknown")
	rarity = rarity:sub(1, 1):upper() .. rarity:sub(2):lower()
	local sprite = resolveGameFruitSprite(name)
	local icon = d.icon or d.Icon or (sprite and sprite.Image) or FRUIT_ICONS[name]
	if type(icon) == "number" then icon = "rbxassetid://" .. icon end
	if type(icon) ~= "string" or icon == "" then icon = nil end
	return { name = name, rarity = rarity, sprite = sprite, icon = icon, source = sourceName }
end

local function fetchPrediction()
	local src = ENV.FruitPrediction
	if type(src) == "function" then
		local ok, res = pcall(src)
		if not ok then return nil, "Prediction source error: " .. tostring(res):sub(1, 60) end
		src = res
	end
	if type(src) == "string" and src ~= "" then src = { fruit = src } end
	if type(src) == "table" then return normalize(src, "Custom source") end
	if CONFIG.PredictionURL ~= "" then
		local ok, body = pcall(function() return game:HttpGet(CONFIG.PredictionURL) end)
		if not ok or type(body) ~= "string" then return nil, "Couldn't reach the prediction server." end
		local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
		if not ok2 or type(data) ~= "table" then return nil, "The server sent data the UI can't read." end
		return normalize(data, "Prediction server")
	end
	local picked = nextSelectedFruit or pickCandidateFruit(x10Flags.boostLuck)
	nextSelectedFruit = picked
	return fruitEntryToPredictionData(picked)
end

local function fetchWithTimeout(timeout)
	local done, res, err = false, nil, nil
	task.spawn(function()
		local ok, r, e = pcall(fetchPrediction)
		if ok then res, err = r, e else err = "Something went wrong reading the prediction." end
		done = true
	end)
	local t0 = os.clock()
	while not done and os.clock() - t0 < timeout do task.wait(0.05) end
	if not done then return nil, "The prediction source took too long." end
	return res, err
end

local function runPrediction()
	if not state.enabled or state.busy or state.rolling then return end
	state.busy = true
	state.current = nil
	state.token += 1
	local my = state.token

	clearFX()
	setStatus("Scanning")
	setButtonLoading(true)
	showView("Scan")
	ProgFill.Size = UDim2.fromScale(0, 1)
	tween(ProgFill, CONFIG.ScanDuration, { Size = UDim2.fromScale(0.9, 1) }, Enum.EasingStyle.Sine)

	local t0 = os.clock()
	local res, err = fetchWithTimeout(CONFIG.RequestTimeout)
	local left = CONFIG.ScanDuration - (os.clock() - t0)
	if left > 0 then task.wait(left) end
	if not alive or my ~= state.token then return end
	tween(ProgFill, 0.15, { Size = UDim2.fromScale(1, 1) })
	task.wait(0.18)
	if not alive or my ~= state.token then return end

	if res then
		state.current = res
		if CONFIG.SpinAnimation and not spinReel(res, my) then return end
		state.busy = false
		setButtonLoading(false)
		reveal(res); setStatus("Detected", res.rarity); stamp("Next roll ready")
		return
	end
	state.busy = false
	setButtonLoading(false)
	state.current = nil
	if err == "NO_SOURCE" then
		showEmpty("No Prediction Source", "Connect a prediction source. No fruit is shown until real data arrives.", "source")
		setStatus("Waiting"); stamp("No source connected")
	else
		showEmpty("Prediction Unavailable", err, "error")
		setStatus("Error"); stamp("Last try failed")
	end
end

updateCenterScannerWithFruit = function(entry, note_text)
	if not state.enabled or ENV.FruitPrediction or CONFIG.PredictionURL ~= "" then return end
	state.token += 1
	state.busy = false
	setButtonLoading(false)
	local predData = fruitEntryToPredictionData(entry)
	reveal(predData)
	setStatus("Detected", predData.rarity)
	stamp(note_text)
end

finishDealerSpin = function()
	nextSelectedFruit = nil
	if not state.enabled then return end
	state.token += 1
	state.busy = false
	task.spawn(runPrediction)
end

------------------------------------------------------------------------
-- TOGGLE
------------------------------------------------------------------------
local function setEnabled(on)
	state.enabled = on
	tween(Knob, 0.3, { Position = on and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		BackgroundColor3 = on and C.white or Color3.fromRGB(185, 192, 212) }, Enum.EasingStyle.Back)
	switchGrad.Enabled = on
	tween(Switch, 0.25, { BackgroundColor3 = on and C.white or C.off })
	tween(toggleRowStroke, 0.25, { Color = on and C.cyan or C.line })
	toggleSub.Text = on and "ON" or "OFF"
	toggleSub.TextColor3 = on and C.cyan or C.sub
	setButtonEnabled(on)
	state.token += 1
	state.busy, state.current = false, nil
	if not state.rolling then nextSelectedFruit = nil end
	if on then
		task.spawn(runPrediction)
	else
		setButtonLoading(false)
		showEmpty("No Fruit Detected", "Turn on the predictor to see the next shop fruit.")
		setStatus("Waiting"); stamp("No data yet")
	end
	syncDealer()
end

------------------------------------------------------------------------
-- INTERACTIONS
------------------------------------------------------------------------
bind(ToggleHit.Activated, function() setEnabled(not state.enabled) end)
bind(ToggleHit.MouseEnter, function() tween(ToggleRow, 0.2, { BackgroundColor3 = Color3.fromRGB(36, 43, 68) }) end)
bind(ToggleHit.MouseLeave, function() tween(ToggleRow, 0.2, { BackgroundColor3 = C.panel }) end)

bind(RefreshBtn.MouseEnter, function() tween(RefreshBtn, 0.15, { Position = UDim2.fromOffset(0, -5) }) end)
bind(RefreshBtn.MouseLeave, function() tween(RefreshBtn, 0.15, { Position = UDim2.fromOffset(0, -3) }) end)
bind(RefreshBtn.MouseButton1Down, function() tween(RefreshBtn, 0.06, { Position = UDim2.fromOffset(0, 0) }) end)
bind(RefreshBtn.MouseButton1Up, function() tween(RefreshBtn, 0.15, { Position = UDim2.fromOffset(0, -3) }, Enum.EasingStyle.Back) end)
bind(RefreshBtn.Activated, function()
	if not state.enabled then
		toggleRowStroke.Color = C.cyan
		tween(ToggleRow, 0.08, { Position = UDim2.fromOffset(15, 6) }).Completed:Connect(function()
			tween(ToggleRow, 0.35, { Position = UDim2.fromOffset(10, 6) }, Enum.EasingStyle.Elastic)
			tween(toggleRowStroke, 0.6, { Color = C.line })
		end)
		return
	end
	if state.busy or state.rolling then return end
	nextSelectedFruit = nil
	task.spawn(runPrediction)
end)

local function headerHover(btn, s, hot)
	bind(btn.MouseEnter, function() tween(btn, 0.18, { BackgroundColor3 = hot }); tween(s, 0.18, { Color = hot }) end)
	bind(btn.MouseLeave, function() tween(btn, 0.18, { BackgroundColor3 = C.panel }); tween(s, 0.18, { Color = C.line }) end)
end
headerHover(MinBtn, minStroke, C.blue)
headerHover(CloseBtn, closeStroke, C.red)

bind(MinBtn.Activated, function()
	state.minimized = not state.minimized
	MinBtn.Text = state.minimized and "+" or "–"
	tween(Holder, 0.35, { Size = UDim2.fromOffset(W, state.minimized and HEADER or H) })
end)

local function destroy()
	if not alive then return end
	alive = false
	cleanupX10()
	for _, c in ipairs(conns) do c:Disconnect() end
	if ENV.__FruitSpinPredictorDestroy == destroy then ENV.__FruitSpinPredictorDestroy = nil end
	gui:Destroy()
end
ENV.__FruitSpinPredictorDestroy = destroy

bind(CloseBtn.Activated, function()
	fadeAll(snapshot(Holder), false, 0.22)
	tween(mainScale, 0.25, { Scale = 0.9 })
	task.delay(0.27, destroy)
end)

bind(UIS.InputBegan, function(input, gp)
	if not gp and input.KeyCode == CONFIG.ToggleKey then Holder.Visible = not Holder.Visible end
end)

local dragging, dragStart, startPos
bind(DragHandle.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging, dragStart, startPos = true, input.Position, Holder.Position
		local c; c = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false; c:Disconnect() end
		end)
	end
end)
bind(UIS.InputChanged, function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - dragStart
		Holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

local function rescale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	rootScale.Scale = math.clamp(math.min(vp.X / (W + 80), vp.Y / (H + 80)), 0.7, 1)
end
rescale()
if workspace.CurrentCamera then bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), rescale) end

------------------------------------------------------------------------
-- ANIMATION LOOP
------------------------------------------------------------------------
local T, partAcc, starAcc, boltAcc, shineAcc, waveAcc = 0, 0, 0, 0, 0, 0
bind(RunService.Heartbeat, function(dt)
	if not Holder.Visible or state.minimized then return end
	T += dt
	borderGrad.Rotation = (T * 55) % 360
	local wave = math.sin(T * 1.4)
	brandGrad.Offset = Vector2.new(wave * 0.35, 0)
	if state.enabled then refreshGrad.Offset = Vector2.new(math.sin(T * 1.2) * 0.25, 0) end
	headFruit.body.Rotation = math.sin(T * 2) * 8

	for _, L in ipairs(waves) do
		local span = #L.dots * L.gap
		for i, d in ipairs(L.dots) do
			local x = ((i - 1) * L.gap + T * L.sp) % span - L.gap
			local edge = math.clamp(math.min(x, CARD_W - x) / 26, 0, 1)
			d.Position = UDim2.fromOffset(x, L.y + math.sin(T * 2.2 + i * 0.9 + L.ph) * 2.5)
			d.BackgroundTransparency = 1 - (1 - L.tr) * edge
		end
	end

	if state.status == "Scanning" then
		RadarSweep.Rotation = (T * 300) % 360
		ScanLine.Position = UDim2.new(0, 0, (T * 0.85) % 1.1, 0)
		Spinner.Rotation = (T * 540) % 360
		StatusDot.BackgroundTransparency = 0.5 + 0.5 * math.sin(T * 10)
	end

	local col = state.fx
	if col then
		local s = math.sin(T * 3)
		GlowRing.BackgroundTransparency = 0.8 + 0.08 * s
		ringStroke.Transparency = 0.15 + 0.25 * s
		glowScale.Scale = 1 + 0.05 * s
		haloScale.Scale = 1 + 0.08 * math.sin(T * 2)
		cardStroke.Transparency = 0.15 + 0.2 * s
		IconImage.Rotation = math.sin(T * 1.8) * 5
		FruitEmojiLbl.Rotation = math.sin(T * 1.8) * 6

		if state.rays then
			local lvl = state.fxLevel
			local baseT = (lvl == 1 and 0.75) or (lvl == 2 and 0.5) or 0.35
			for i, r in ipairs(rays) do
				local a = math.rad(i * (360 / #rays) + T * (lvl == 3 and 40 or 25))
				local rad = 46 + math.sin(T * 3 + i) * 3
				r.Position = UDim2.fromOffset(ICON_X + math.sin(a) * rad, ICON_Y - math.cos(a) * rad)
				r.Rotation = math.deg(a)
				r.BackgroundTransparency = baseT + 0.15 * math.sin(T * 4 + i)
			end
		end

		local lvl = state.fxLevel
		if lvl >= 2 then
			partAcc += dt
			if partAcc > (lvl == 3 and 0.08 or 0.14) then
				partAcc = 0
				spawnParticle((lvl == 3 and math.random() < 0.35) and C.gold or col)
			end
			waveAcc += dt
			if waveAcc > (lvl == 3 and 1.4 or 2.2) then waveAcc = 0; spawnShockwave(col) end
		end
		if lvl >= 1 then
			starAcc += dt
			if starAcc > (lvl == 3 and 0.3 or lvl == 2 and 0.5 or 1.1) then
				starAcc = 0
				spawnStar(lvl >= 2 and C.gold or col)
			end
		end
		if lvl == 3 then
			boltAcc += dt
			if boltAcc > 2 then boltAcc = math.random() * 0.8; spawnLightning(col) end
		end
		shineAcc += dt
		if shineAcc > 3.4 then shineAcc = 0; shineSweep() end
	end
end)

task.spawn(function()
	local acc = 0
	while alive do
		task.wait(1)
		if CONFIG.AutoRefreshSeconds > 0 and state.enabled and not state.busy and not state.rolling then
			acc += 1
			if acc >= CONFIG.AutoRefreshSeconds then
				acc = 0
				local my = state.token
				local res, err = fetchWithTimeout(CONFIG.RequestTimeout)
				if alive and state.enabled and not state.busy and not state.rolling and my == state.token then
					if res then
						local cur = state.current
						if not cur or cur.name ~= res.name or cur.rarity ~= res.rarity then reveal(res) end
						setStatus("Detected", res.rarity); stamp("Next roll ready")
					elseif err ~= "NO_SOURCE" and state.current then
						stamp("Live update failed")
					end
				end
			end
		else
			acc = 0
		end
	end
end)

------------------------------------------------------------------------
-- OPEN ANIMATION + X10 PRELOAD
------------------------------------------------------------------------
showEmpty("No Fruit Detected", "Turn on the predictor to see the next shop fruit.")
setButtonEnabled(false)
preloadX10Mythicals()

fadeAll(snapshot(Holder), true, 0.45)
local stagger = { ToggleRow, ModRow, StatusChip, UpdatedLbl, Card, BtnBase }
for i, obj in ipairs(stagger) do
	local target = obj.Position
	obj.Position = target + UDim2.fromOffset(0, 12)
	task.delay(0.1 + i * 0.05, function() if obj.Parent then tween(obj, 0.45, { Position = target }) end end)
end
tween(Holder, 0.5, { Position = UDim2.new(0.5, 0, 0.5, -H / 2) })
tween(mainScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
task.delay(1, function()
	if not alive then return end
	mainScale.Scale = 1
	if not dragging then Holder.Position = UDim2.new(0.5, 0, 0.5, -H / 2) end
end)
return gui
end

------------------------------------------------------------------------
-- LAUNCH
------------------------------------------------------------------------
local function containers()
	local list = {}
	pcall(function() if typeof(gethui) == "function" then local h = gethui(); if h then table.insert(list, { "gethui", h }) end end end)
	pcall(function() local cg = game:GetService("CoreGui"); local _ = cg.Name; table.insert(list, { "CoreGui", cg }) end)
	pcall(function()
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
		if pg then table.insert(list, { "PlayerGui", pg }) end
	end)
	return list
end

local function launch()
	local waited = 0
	while (not workspace.CurrentCamera or workspace.CurrentCamera.ViewportSize.X < 50) and waited < 3 do
		task.wait(0.1); waited += 0.1
	end
	local list = containers()
	for _, c in ipairs(list) do
		pcall(function()
			for _, o in ipairs(c[2]:GetChildren()) do
				if o.Name == "FruitSpinPredictor" or o.Name == "HSBanner" then o:Destroy() end
			end
		end)
	end
	local lastErr = "no UI container found"
	for _, c in ipairs(list) do
		local ok, res = xpcall(build, debug.traceback, c[2])
		if ok and res then
			task.wait(0.5)
			local shown = false
			pcall(function() shown = res.Parent ~= nil and res:IsDescendantOf(game) end)
			if shown then
				print("[FruitSpinPredictor] loaded in " .. c[1])
				return true
			end
			lastErr = "UI was removed from " .. c[1]
		else
			lastErr = tostring(res)
			warn("[FruitSpinPredictor] failed in " .. c[1] .. ": " .. lastErr)
		end
		if ENV.__FruitSpinPredictorDestroy then pcall(ENV.__FruitSpinPredictorDestroy) end
	end
	note("UI failed to load: " .. lastErr:sub(1, 120))
	return false
end

local okLaunch, launchErr = xpcall(launch, debug.traceback)
if not okLaunch then
	warn("[FruitSpinPredictor] FATAL: " .. tostring(launchErr))
	note("Error: " .. tostring(launchErr):sub(1, 120))
end
