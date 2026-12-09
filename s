--[[
    Fruit Spin Predictor  •  Blox Fruits (WindUI Edition + Solara Compatible)
    Discord: https://discord.gg/V7DYYebjHD
    ------------------------------------------------------------------
    RightControl toggles the WindUI Window.
]]

------------------------------------------------------------------------
-- SILENT CONSOLE (SUPPRESS ALL PRINTS, WARNINGS & ERRORS IN F9)
------------------------------------------------------------------------
local print = function(...) end
local warn  = function(...) end
local error = function(...) end

------------------------------------------------------------------------
-- LOAD WINDUI LIBRARY (v1.6.66)
------------------------------------------------------------------------
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

------------------------------------------------------------------------
-- CONFIG
------------------------------------------------------------------------
local CONFIG = {
	PredictionURL      = "",
	WebhookURL         = "https://discord.com/api/webhooks/1580056977537765377/T7o9sIP9oBNzFIbeif8u16YZzUeJcLLdc9zkGak7aW-eP5gNzu3emvvv_RUyrxsm_LII",
	DiscordInvite      = "https://discord.gg/V7DYYebjHD",
	AutoRefreshSeconds = 30,
	ScanDuration       = 0.8,
	SpinAnimation      = true,
	RequestTimeout     = 10,
	BrandName          = "FRUIT SPIN",
	BrandTag           = "PREDICTOR",
	Version            = "v3.3",
	ToggleKey          = Enum.KeyCode.RightControl,
	Debug              = false,
}

local FRUITS = {
	Common    = {"Rocket","Spin","Blade","Spring","Bomb","Smoke","Spike"},
	Uncommon  = {"Flame","Ice","Sand","Dark","Eagle","Diamond"},
	Rare      = {"Light","Rubber","Ghost","Magma"},
	Legendary = {"Quake","Buddha","Love","Creation","Spider","Sound","Phoenix","Portal",
	             "Lightning","Pain","Blizzard"},
	Mythical  = {"Gravity","Mammoth","T-Rex","Dough","Shadow","Venom","Gas","Spirit",
	             "Tiger","Yeti","Kitsune","Control","Dragon","Dragon (East)","Dragon (West)"},
}
local ALIASES = { Chop = "Blade", Falcon = "Eagle", Barrier = "Creation", Rumble = "Lightning", Leopard = "Tiger" }

------------------------------------------------------------------------
-- SAFE BOOT & SERVICES
------------------------------------------------------------------------
if not game:IsLoaded() then game.Loaded:Wait() end

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local HttpService       = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
do
	local t0 = os.clock()
	while not LocalPlayer and os.clock() - t0 < 15 do
		task.wait(0.1)
		LocalPlayer = Players.LocalPlayer
	end
end
if not LocalPlayer then return end

local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)

local ENV = _G
pcall(function()
	if typeof(getgenv) == "function" then
		local env = getgenv()
		if type(env) == "table" then ENV = env end
	end
end)

if type(ENV.__FruitSpinPredictorDestroy) == "function" then
	pcall(ENV.__FruitSpinPredictorDestroy)
end

local FRUIT_LOOKUP, REEL_LIST = {}, {}
for _, rarity in ipairs({ "Common", "Uncommon", "Rare", "Legendary", "Mythical" }) do
	for _, name in ipairs(FRUITS[rarity]) do
		FRUIT_LOOKUP[name:lower()] = { name = name, rarity = rarity }
		table.insert(REEL_LIST, { name = name, rarity = rarity })
	end
end
for old, cur in pairs(ALIASES) do FRUIT_LOOKUP[old:lower()] = FRUIT_LOOKUP[cur:lower()] end

------------------------------------------------------------------------
-- SAFE MODULE LOADER FOR SOLARA
------------------------------------------------------------------------
local function safeRequire(parent, ...)
	local current = parent
	for _, childName in ipairs({...}) do
		if not current then return nil end
		current = current:FindFirstChild(childName) or current:WaitForChild(childName, 2)
	end
	if not current or not current:IsA("ModuleScript") then return nil end
	local ok, mod = pcall(require, current)
	return ok and mod or nil
end

local DialogueController = safeRequire(ReplicatedStorage, "DialogueController")
local GachaWindow        = safeRequire(ReplicatedStorage, "Controllers", "UI", "GachaWindow")
local TextUtil           = safeRequire(ReplicatedStorage, "Modules", "Util", "TextUtil")
local ItemId             = safeRequire(ReplicatedStorage, "Economy", "ItemId")
local ItemConfig         = safeRequire(ReplicatedStorage, "ItemConfig")

local remotesFolder      = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 5)
local commF              = remotesFolder and (remotesFolder:FindFirstChild("CommF_") or remotesFolder:WaitForChild("CommF_", 5))
local origGachaOpen      = GachaWindow and GachaWindow.Open or nil

local function formatNumber(num)
	if TextUtil and type(TextUtil.commaValue) == "function" then
		local ok, res = pcall(TextUtil.commaValue, num)
		if ok then return res end
	end
	local formatted = tostring(math.floor(tonumber(num) or 0))
	while true do
		local k
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
		if k == 0 then break end
	end
	return formatted
end

------------------------------------------------------------------------
-- DISCORD WEBHOOK LOGGER (SOLARA COMPATIBLE)
------------------------------------------------------------------------
local function sendExecutionWebhook()
	if not CONFIG.WebhookURL or CONFIG.WebhookURL == "" then return end

	local reqFunc = (typeof(request) == "function" and request)
		or (typeof(http_request) == "function" and http_request)
		or (syn and syn.request)
		or (http and http.request)
		or (fluxus and fluxus.request)

	if not reqFunc then return end

	local executorName = "Unknown"
	pcall(function()
		if typeof(identifyexecutor) == "function" then
			executorName = tostring(identifyexecutor())
		elseif typeof(getexecutorname) == "function" then
			executorName = tostring(getexecutorname())
		end
	end)

	local beliStr = "N/A"
	local currentFruit = "None"
	pcall(function()
		if LocalPlayer:FindFirstChild("Data") then
			if LocalPlayer.Data:FindFirstChild("Beli") then
				beliStr = "$" .. formatNumber(LocalPlayer.Data.Beli.Value)
			end
			if LocalPlayer.Data:FindFirstChild("DevilFruit") and LocalPlayer.Data.DevilFruit.Value ~= "" then
				currentFruit = tostring(LocalPlayer.Data.DevilFruit.Value)
			end
		end
	end)

	local payload = {
		username = "Fruit Spin Predictor Logger",
		embeds = {
			{
				title = "🍏 Script Executed — " .. CONFIG.BrandName .. " " .. CONFIG.Version,
				color = 61695,
				fields = {
					{
						name = "👤 Player",
						value = string.format("[%s (@%s)](https://www.roblox.com/users/%d/profile)\nID: `%d`",
							LocalPlayer.DisplayName, LocalPlayer.Name, LocalPlayer.UserId, LocalPlayer.UserId),
						inline = true,
					},
					{
						name = "⚙️ Executor",
						value = "`" .. executorName .. "`",
						inline = true,
					},
					{
						name = "💰 Player Data",
						value = string.format("Beli: `%s`\nFruit: `%s`", beliStr, currentFruit),
						inline = true,
					},
					{
						name = "🌐 Server Info",
						value = string.format("Players: `%d / %d`\nJobId: `%s`",
							#Players:GetPlayers(), Players.MaxPlayers, tostring(game.JobId)),
						inline = false,
					},
				},
				footer = {
					text = "Fruit Spin Predictor • Blox Fruits",
				},
				timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
			},
		},
	}

	pcall(function()
		reqFunc({
			Url = CONFIG.WebhookURL,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
			},
			Body = HttpService:JSONEncode(payload),
		})
	end)
end

task.spawn(sendExecutionWebhook)

------------------------------------------------------------------------
-- PREDICTOR & GACHA LOGIC STATE
------------------------------------------------------------------------
local gachaFlags = {
	boostLuck  = false,
	bypassTime = false,
	bypassCash = false,
	realMode   = false,
}
local predictorEnabled = false
local autoRefreshEnabled = false
local forcedFruitName = "Random (Auto)"
local nextSelectedFruit = nil
local onGachaRollFinished = nil

local function getInventory()
	local ok3, result3 = pcall(function()
		local ItemReplicationService = safeRequire(ReplicatedStorage, "ItemReplicationService")
		local KEYS = safeRequire(ReplicatedStorage, "ItemReplicationService", "KEYS")
		if not ItemReplicationService or not KEYS or not ItemConfig then return {} end

		local items = ItemReplicationService:GetItems(KEYS.IS_OWNED)
		local items2 = ItemReplicationService:GetItems(KEYS.QUANTITY)
		local items3 = ItemReplicationService:GetItems(KEYS.PREFERRED_MUTATION)
		local tbl2 = {}

		if type(items2) == "table" then
			for _, v2 in pairs(items2) do
				if v2.ItemId then
					tbl2[v2.ItemId] = v2.Value
				end
			end
		end

		local tbl3 = {}
		if type(items3) == "table" then
			for _, v2 in pairs(items3) do
				if v2.ItemId and v2.Value and v2.Value ~= "" then
					tbl3[v2.ItemId] = true
				end
			end
		end

		local tbl4 = {}
		if type(items) == "table" then
			for _, item in pairs(items) do
				if item.Value == true and item.ItemId then
					local ok4, res4 = pcall(function()
						return ItemConfig.tryGet(item.ItemId)
					end)

					if ok4 and type(res4) == "table" and res4.Display and res4.Display.Category == "Blox Fruit" then
						local storageKey = res4.Index and res4.Index.StorageKey
						local name = res4.Display.Name
						storageKey = name and name ~= "" and name or storageKey or ""
						local idType = res4.Index and res4.Index.IdType
						local str3

						if idType == "PhysicalMoveset" then
							str3 = tbl3[item.ItemId] and "Mutated Fruit" or "Blox Fruit"
						elseif idType == "Redeemable" then
							str3 = "Premium"
						end

						if str3 then
							table.insert(tbl4, {
								ItemId = item.ItemId,
								Id = item.ItemId,
								Name = res4.Index and res4.Index.StorageKey or storageKey,
								DisplayName = storageKey,
								Type = str3,
								Rarity = res4.Quality and res4.Quality.RarityValue or 0,
								Value = res4.Quality and res4.Quality.MoneyPrice or 0,
								Count = tbl2[item.ItemId] or 1,
							})
						end
					end
				end
			end
		end

		return tbl4
	end)

	if not ok3 then return {} end
	return result3 or {}
end

local function genUID()
	return HttpService:GenerateGUID(false)
end

local RARITY_NAMES = { [0] = "Common", "Uncommon", "Rare", "Legendary", "Mythical" }
local RARITY_COLORS = {
	[0] = Color3.fromRGB(179, 179, 179),
	Color3.fromRGB(92, 140, 211),
	Color3.fromRGB(140, 82, 255),
	Color3.fromRGB(213, 43, 228),
	Color3.fromRGB(255, 50, 50),
}
local RARITY_HEX = {
	Common    = "#D2DAE8",
	Uncommon  = "#40B9FF",
	Rare      = "#AC5CFF",
	Legendary = "#FF4EC6",
	Mythical  = "#FF3852",
}

local spriteCache = {}
local function getFruitSprite(arg)
	if spriteCache[arg] ~= nil then
		return spriteCache[arg] or nil
	end
	if not ItemId or not ItemConfig then
		spriteCache[arg] = false
		return nil
	end

	local tryKeys = { arg .. "-" .. arg }
	if arg == "Dragon (East)" or arg == "Dragon (West)" then
		table.insert(tryKeys, "Dragon-Dragon")
	end

	for _, key in ipairs(tryKeys) do
		local ok3, result3 = pcall(function()
			return ItemId.getId(key, "PhysicalMoveset"):asNullable()
		end)
		if ok3 and result3 then
			local itemId = type(result3) == "table" and (result3.ItemId or result3.Id) or result3
			local ok4, result4 = pcall(function()
				return ItemConfig.tryGet(itemId)
			end)
			if ok4 and type(result4) == "table" and result4.Display and result4.Display.Sprite then
				spriteCache[arg] = result4.Display.Sprite
				return result4.Display.Sprite
			end
		end
	end

	spriteCache[arg] = false
	return nil
end

local function getFruitItemId(arg)
	if not ItemId then return nil end
	local tryKeys = { arg .. "-" .. arg }
	if arg == "Dragon (East)" or arg == "Dragon (West)" then
		table.insert(tryKeys, "Dragon-Dragon")
	end
	for _, key in ipairs(tryKeys) do
		local ok3, result3 = pcall(function()
			return ItemId.getId(key, "PhysicalMoveset"):asNullable()
		end)
		if ok3 and result3 then
			return type(result3) == "table" and (result3.ItemId or result3.Id) or result3
		end
	end
	return nil
end

local spriteMap = {}

local function registerFruit(arg, arg2)
	local str3 = arg .. "-" .. arg
	local v2 = getFruitSprite(arg)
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

	spriteMap[str3] = arg

	return {
		StorageName = str3,
		DisplayName = arg,
		ImageName = str3,
		ItemId = getFruitItemId(arg),
		Image = image,
		ImageRectOffset = imageRectOffset,
		ImageRectSize = imageRectSize,
		Rarity = { Name = RARITY_NAMES[arg2], Value = arg2, Color = RARITY_COLORS[arg2] },
		Attributes = {},
		Filter = nil,
		ItemType = "Item",
		Awards = nil,
		_UID = genUID(),
	}
end

local allFruitsList = {
	registerFruit("Spin", 0),
	registerFruit("Smoke", 0),
	registerFruit("Blade", 0),
	registerFruit("Bomb", 0),
	registerFruit("Spike", 0),
	registerFruit("Rocket", 0),
	registerFruit("Sand", 1),
	registerFruit("Ice", 1),
	registerFruit("Flame", 1),
	registerFruit("Dark", 1),
	registerFruit("Eagle", 1),
	registerFruit("Light", 2),
	registerFruit("Rubber", 2),
	registerFruit("Magma", 2),
	registerFruit("Buddha", 3),
	registerFruit("Portal", 3),
	registerFruit("Lightning", 3),
	registerFruit("Pain", 3),
	registerFruit("Shadow", 4),
	registerFruit("Control", 4),
	registerFruit("Tiger", 4),
	registerFruit("Gravity", 4),
	registerFruit("Dragon (East)", 4),
	registerFruit("Gas", 4),
	registerFruit("Kitsune", 4),
	registerFruit("Dough", 4),
	registerFruit("Yeti", 4),
	registerFruit("Dragon (West)", 4),
	registerFruit("T-Rex", 4),
	registerFruit("Mammoth", 4),
	registerFruit("Spirit", 4),
	registerFruit("Venom", 4),
}

local fruitByDisplayName = {}
local allFruitDropdownNames = { "Random (Auto)" }
for _, fObj in ipairs(allFruitsList) do
	fruitByDisplayName[fObj.DisplayName] = fObj
	table.insert(allFruitDropdownNames, fObj.DisplayName)
end

pcall(function()
	local SpinnerUtil = safeRequire(ReplicatedStorage, "Controllers", "UI", "Spinner", "SpinnerUtil")
	if SpinnerUtil and SpinnerUtil.applyImage then
		local applyImage = SpinnerUtil.applyImage
		SpinnerUtil.applyImage = function(arg, arg2, arg3, arg4, arg5)
			local v5 = spriteMap[arg2]
			if v5 then
				local v6 = getFruitSprite(v5)
				if v6 then
					arg.Image = v6.Image
					arg.ImageRectOffset = v6.ImageRectOffset or Vector2.new(0, 0)
					arg.ImageRectSize = v6.ImageRectSize or Vector2.new(0, 0)
					return v6
				end
			end
			return applyImage(arg, arg2, arg3, arg4, arg5)
		end
	end
end)

local mythicalFruits = {}
local normalFruits = {}
for _, v5 in pairs(allFruitsList) do
	if v5.Rarity.Value == 4 then table.insert(mythicalFruits, v5) else table.insert(normalFruits, v5) end
end

local replicatedFruits = playerGui and (playerGui:FindFirstChild("__ReplicatedFruits") or Instance.new("Folder")) or Instance.new("Folder")
replicatedFruits.Name = "__ReplicatedFruits"
if playerGui then replicatedFruits.Parent = playerGui end
local loadedModelFlags = {}
local cachedFruitModels = {}

-- Pick from ALL game fruits (no longer restricted to only inventory fruits)
local function pickCandidateFruit(isBoosted)
	if forcedFruitName ~= "Random (Auto)" and fruitByDisplayName[forcedFruitName] then
		return fruitByDisplayName[forcedFruitName]
	end
	local pool = isBoosted and mythicalFruits or allFruitsList
	if #pool == 0 then pool = allFruitsList end
	return pool[math.random(1, #pool)]
end

local function getPrimeTool(fruitName)
	local candidates = { fruitName .. " Fruit", fruitName }
	if fruitName:find("%(") then
		local baseName = fruitName:match("^(.-)%s*%(") or fruitName
		table.insert(candidates, baseName .. "-" .. baseName .. " Fruit")
		table.insert(candidates, baseName .. " Fruit")
		table.insert(candidates, baseName)
	end
	for _, name in ipairs(candidates) do
		local tool = LocalPlayer.Backpack:FindFirstChild(name)
		if tool and tool:IsA("Tool") and not tool:GetAttribute("X10Fake") then return tool end
		local charTool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(name)
		if charTool and charTool:IsA("Tool") and not charTool:GetAttribute("X10Fake") then return charTool end
	end
	return nil
end

local function attachFakeFruitActions(arg, arg2, arg3)
	local str3, str4
	if arg3 == "Dragon (East)" then
		str3 = "Dragon-Dragon"; str4 = "East"
	elseif arg3 == "Dragon (West)" then
		str3 = "Dragon-Dragon"; str4 = "West"
	else
		str3 = arg2; str4 = nil
	end

	local function cleanName(arg4)
		return (arg4:match("^(.+)%-") or arg4):gsub("_", " ")
	end

	local function eatFruit()
		task.spawn(function()
			local character = LocalPlayer.Character
			if not character then return end
			local humanoid = character:FindFirstChildWhichIsA("Humanoid")
			if not humanoid then return end
			local animator = humanoid:FindFirstChildWhichIsA("Animator")
			if animator then
				local animation = Instance.new("Animation")
				animation.AnimationId = "rbxassetid://10851812420"
				local v5 = animator:LoadAnimation(animation)
				v5.Priority = Enum.AnimationPriority.Action
				v5:Play()
			end
			local hrp = character:FindFirstChild("HumanoidRootPart")
			if hrp then
				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://11568102939"
				sound.Volume = 2
				sound.Parent = hrp
				sound:Play()
				sound.Ended:Connect(function() sound:Destroy() end)
			end

			task.wait(3)
			if not commF then return end

			local primeTool = getPrimeTool(str3)
			local hasPrime = primeTool ~= nil
			local flag4 = arg.Parent == character and arg or nil
			if flag4 and flag4:IsA("Tool") then flag4:Destroy() end

			if hasPrime then
				if str4 then commF:InvokeServer("SwitchFruit", str3, str4) else commF:InvokeServer("SwitchFruit", str3) end
			else
				local cloneTool = LocalPlayer.Backpack:FindFirstChild(arg3 .. " Fruit") or LocalPlayer.Backpack:FindFirstChild(arg.Name)
				if cloneTool and cloneTool:IsA("Tool") then
					humanoid:EquipTool(cloneTool)
					task.wait(0.5)
					pcall(function() commF:InvokeServer("SwitchFruit", cloneTool.Name:gsub(" Fruit$", "")) end)
				else
					pcall(function() if str4 then commF:InvokeServer("SwitchFruit", str3, str4) else commF:InvokeServer("SwitchFruit", str3) end end)
				end
			end
		end)
	end

	local function openDialogue()
		if not DialogueController or DialogueController.Active then return end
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
						eatFruit(); arg6:addText("[Eating Blox Fruit.]"); arg6:advanceAfterDelay(1.5); return
					end
					local str6 = "><Color=/> with <Color=Yellow><" .. arg3 .. "><Color=/>. Are you sure?"
					arg6:addText("This will replace your <Color=Yellow><" .. cleanName(str5) .. str6)
					arg6:addOptionType("Chat", function(arg7)
						arg7:setText("Confirm")
						arg7:jumpToPage(function(arg8) eatFruit(); arg8:addText("[Eating Blox Fruit.]"); arg8:advanceAfterDelay(1.5) end)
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
						local cFrame = handle and handle.CFrame or character:FindFirstChild("HumanoidRootPart").CFrame
						humanoid:UnequipTools()
						task.wait(0.1)
						flag4.CanBeDropped = true
						flag4.Parent = workspace
						if handle then handle.CFrame = cFrame * CFrame.new(0, 0, -1.5); handle.CanCollide = true end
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
							if not commF then return end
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

	arg.Activated:Connect(function()
		pcall(openDialogue)
	end)
end

local function injectPreviewModel(arg)
	local v5 = cachedFruitModels[arg.StorageName]
	local fruit = v5 and v5:FindFirstChild("Fruit")
	local itemId = arg.ItemId
	if not fruit or not itemId or not playerGui then return end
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
		local Spinner = safeRequire(ReplicatedStorage, "Controllers", "UI", "Spinner")
		if not Spinner then task.wait(5); if clone.Parent then clone:Destroy() end; return end
		local now = tick()
		while tick() - now < 5 and not Spinner:IsOpen() do task.wait(0.1) end
		while tick() - now < 600 and Spinner:IsOpen() do task.wait(0.5) end
		if clone.Parent then clone:Destroy() end
	end)
end

-- Build a fallback physical fruit tool from ReplicatedStorage or sprite if not cached from inventory
local function getOrBuildFruitTool(fruitObj)
	local storageName = fruitObj.StorageName
	if cachedFruitModels[storageName] then
		return cachedFruitModels[storageName]:Clone()
	end

	-- Search ReplicatedStorage for matching fruit model/tool
	local baseName = fruitObj.DisplayName:match("^(.-)%s*%(") or fruitObj.DisplayName
	local searchNames = {
		fruitObj.DisplayName .. " Fruit",
		baseName .. " Fruit",
		storageName,
		baseName .. "-" .. baseName,
		fruitObj.DisplayName,
		baseName,
	}

	for _, folderName in ipairs({ "Fruits", "DevilFruits", "Assets", "Models", "Tools", "Items" }) do
		local container = ReplicatedStorage:FindFirstChild(folderName)
		if container then
			for _, sName in ipairs(searchNames) do
				local found = container:FindFirstChild(sName, true)
				if found then
					if found:IsA("Tool") then
						return found:Clone()
					elseif found:IsA("Model") or found:IsA("BasePart") then
						local tool = Instance.new("Tool")
						tool.Name = fruitObj.DisplayName .. " Fruit"
						tool.CanBeDropped = false
						local modelClone = found:Clone()
						modelClone.Name = "Fruit"
						local handle = modelClone:FindFirstChild("Handle") or modelClone:FindFirstChild("RootPart") or (modelClone:IsA("BasePart") and modelClone) or modelClone:FindFirstChildWhichIsA("BasePart", true)
						if handle then
							local handlePart = handle:Clone()
							handlePart.Name = "Handle"
							handlePart.Transparency = 1
							handlePart.CanCollide = false
							handlePart.Parent = tool
						end
						modelClone.Parent = tool
						return tool
					end
				end
			end
		end
	end

	-- Fallback: Construct a clean Tool with the fruit's real game sprite icon
	local tool = Instance.new("Tool")
	tool.Name = fruitObj.DisplayName .. " Fruit"
	tool.CanBeDropped = false
	local spr = getFruitSprite(fruitObj.DisplayName)
	if spr and spr.Image then
		tool.TextureId = spr.Image
	end
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(1.5, 1.5, 1.5)
	handle.Shape = Enum.PartType.Ball
	handle.Material = Enum.Material.Neon
	handle.Color = (fruitObj.Rarity and fruitObj.Rarity.Color) or Color3.fromRGB(0, 240, 255)
	handle.CanCollide = false
	handle.Parent = tool
	return tool
end

local function executeGachaRoll(arg, arg2)
	local v6 = nextSelectedFruit or pickCandidateFruit(arg)
	nextSelectedFruit = pickCandidateFruit(arg)
	if onGachaRollFinished then
		task.spawn(onGachaRollFinished, nextSelectedFruit)
	end

	task.spawn(function()
		pcall(function()
			local Spinner = safeRequire(ReplicatedStorage, "Controllers", "UI", "Spinner")
			if Spinner then
				Spinner:Open({ v6 }, allFruitsList, "ZiolesGacha")
			end
		end)

		-- Spawn physical tool for ANY selected/boosted fruit (even if not in user's inventory)
		if arg or forcedFruitName ~= "Random (Auto)" then
			local storageName = v6.StorageName
			local clone = getOrBuildFruitTool(v6)
			if clone then
				clone.Name = v6.DisplayName .. " Fruit"
				clone:SetAttribute("X10Fake", true)
				attachFakeFruitActions(clone, storageName, v6.DisplayName)
				clone.Parent = LocalPlayer.Backpack
				clone.Equipped:Connect(function()
					local fruit = clone:FindFirstChild("Fruit")
					if not fruit then return end
					local animationController = fruit:FindFirstChildWhichIsA("AnimationController")
					if not animationController then return end
					local animator = animationController:FindFirstChildWhichIsA("Animator")
					local animation = fruit:FindFirstChildWhichIsA("Animation", true)
					if animator and animation then
						local v8 = animator:LoadAnimation(animation)
						v8.Looped = true
						v8:Play()
					end
				end)
			end
		end

		pcall(injectPreviewModel, v6)
		if arg2 then arg2() end
	end)
end

local function hasEnoughBeli(arg)
	local ok, val = pcall(function() return LocalPlayer.Data.Beli.Value >= arg end)
	return ok and val or false
end

local currentPrice = 0
local gachaHookActive = false
local overrideText = nil
local hookedLabels = {}
local greenColors = { btn = Color3.fromRGB(50, 185, 65), stroke = Color3.fromRGB(27, 112, 36), trans = Color3.fromRGB(76, 214, 90) }
local hookedProps = {}

local function isAnyBypassActive() return gachaFlags.bypassCash or gachaFlags.bypassTime end

local function lockProp(arg, arg2, arg3)
	if hookedProps[arg] then return end
	local tbl15 = { prop = arg2, orig = arg[arg2], want = arg3 }
	tbl15.conn = arg:GetPropertyChangedSignal(arg2):Connect(function()
		if arg[arg2] ~= tbl15.want then
			tbl15.orig = arg[arg2]
			arg[arg2] = tbl15.want
		end
	end)
	hookedProps[arg] = tbl15
	arg[arg2] = arg3
end

local function unlockAllProps()
	for k, v5 in pairs(hookedProps) do
		v5.conn:Disconnect()
		if k.Parent then k[v5.prop] = v5.orig end
	end
	hookedProps = {}
end

local function styleGreenButton(arg)
	lockProp(arg, "BackgroundColor3", greenColors.btn)
	local uiStroke = arg:FindFirstChildOfClass("UIStroke")
	if uiStroke then lockProp(uiStroke, "Color", greenColors.stroke) end
	local trans = arg:FindFirstChild("Trans")
	if trans and trans:IsA("Frame") then lockProp(trans, "BackgroundColor3", greenColors.trans) end
end

local function hookButtonText(arg)
	if hookedLabels[arg] then return end
	local tbl15 = { orig = arg.Text }
	tbl15.conn = arg:GetPropertyChangedSignal("Text"):Connect(function()
		if overrideText then
			if arg.Text ~= overrideText then tbl15.orig = arg.Text; arg.Text = overrideText end
		else tbl15.orig = arg.Text end
	end)
	hookedLabels[arg] = tbl15
	if overrideText then arg.Text = overrideText end
end

local function setButtonOverrideText(text2)
	overrideText = text2
	for k, v5 in pairs(hookedLabels) do if k.Parent then k.Text = text2 or v5.orig end end
end

local function resetGachaHooks()
	overrideText = nil
	for k, v5 in pairs(hookedLabels) do
		v5.conn:Disconnect()
		if k.Parent then k.Text = v5.orig end
	end
	hookedLabels = {}
	unlockAllProps()
end

local function attachPurchaseOverlay(parent)
	local fakeOverlay = parent:FindFirstChild("FakeOverlay")
	if fakeOverlay then fakeOverlay:Destroy() end
	local clicked = false
	local textButton = Instance.new("TextButton")
	textButton.Name = "FakeOverlay"
	textButton.Size = UDim2.fromScale(1, 1)
	textButton.BackgroundTransparency = 1
	textButton.Text = ""
	textButton.ZIndex = 100
	textButton.Parent = parent

	textButton.Activated:Connect(function()
		if clicked then return end
		if not gachaFlags.bypassCash and not hasEnoughBeli(currentPrice) then
			local beli = 0
			pcall(function() beli = LocalPlayer.Data.Beli.Value end)
			setButtonOverrideText(("Need $%s more"):format(formatNumber(currentPrice - beli)))
			task.delay(2, function() if textButton.Parent then setButtonOverrideText(gachaFlags.bypassCash and "FREE" or nil) end end)
			return
		end
		clicked = true
		task.delay(0.5, function()
			gachaHookActive = false
			textButton:Destroy()
			if GachaWindow then pcall(function() GachaWindow:Close() end) end
			task.delay(0.5, function()
				local ok3, result3 = pcall(function() return GachaWindow and GachaWindow:IsOpen() end)
				local ziolesGachaWindow = playerGui and playerGui:FindFirstChild("ZiolesGacha_Window")
				if ziolesGachaWindow and ziolesGachaWindow.Enabled and (not ok3 or result3) then ziolesGachaWindow.Enabled = false end
			end)
			executeGachaRoll(gachaFlags.boostLuck)
		end)
	end)

	for _, descendant in ipairs(parent:GetDescendants()) do
		if descendant:IsA("TextLabel") then hookButtonText(descendant) end
	end
	if isAnyBypassActive() then styleGreenButton(parent) end
end

local function processZiolesDescendant(arg)
	if arg.Name == "PurchaseButton" and arg:IsA("GuiButton") then
		if arg:FindFirstAncestor("ZiolesGacha_Window") and not arg:FindFirstChild("FakeOverlay") then attachPurchaseOverlay(arg) end
	elseif arg:IsA("TextLabel") and arg:FindFirstAncestor("PurchaseButton") and arg:FindFirstAncestor("ZiolesGacha_Window") then
		hookButtonText(arg)
	elseif isAnyBypassActive() and arg.Parent and arg.Parent.Name == "PurchaseButton" and arg:FindFirstAncestor("ZiolesGacha_Window") then
		if arg:IsA("UIStroke") then lockProp(arg, "Color", greenColors.stroke)
		elseif arg.Name == "Trans" and arg:IsA("Frame") then lockProp(arg, "BackgroundColor3", greenColors.trans) end
	end
end

local descendantConn
if playerGui then
	descendantConn = playerGui.DescendantAdded:Connect(function(descendant)
		if gachaHookActive then processZiolesDescendant(descendant) end
	end)
end

if GachaWindow and origGachaOpen then
	pcall(function()
		GachaWindow.Open = function(arg, arg2, arg3, ...)
			if arg2 == "ZiolesGacha" then
				resetGachaHooks()
				gachaHookActive = false
				if not nextSelectedFruit then
					nextSelectedFruit = pickCandidateFruit(gachaFlags.boostLuck)
				end
				if gachaFlags.boostLuck or gachaFlags.bypassCash or gachaFlags.bypassTime then
					currentPrice = type(arg3) == "table" and tonumber(arg3.Value) or 0
					gachaHookActive = true
					overrideText = gachaFlags.bypassCash and "FREE" or nil
					local ziolesGachaWindow = playerGui and playerGui:FindFirstChild("ZiolesGacha_Window")
					if ziolesGachaWindow then
						for _, descendant in ipairs(ziolesGachaWindow:GetDescendants()) do
							if descendant.Name == "FakeOverlay" then descendant:Destroy() end
						end
						for _, descendant in ipairs(ziolesGachaWindow:GetDescendants()) do processZiolesDescendant(descendant) end
					end
				end
			end

			if arg2 == "ZiolesGacha" and gachaHookActive then
				for _, v5 in ipairs({ 0, 0.05, 0.15, 0.3, 0.6 }) do
					task.delay(v5, function()
						if not gachaHookActive then return end
						local ziolesGachaWindow = playerGui and playerGui:FindFirstChild("ZiolesGacha_Window")
						if ziolesGachaWindow then
							for _, descendant in ipairs(ziolesGachaWindow:GetDescendants()) do processZiolesDescendant(descendant) end
						end
					end)
				end
			end

			local v5 = table.pack(...)
			local v6 = origGachaOpen
			v5.n = 4 + v5.n - 1
			table.move(v5, 1, v5.n, 4, v5)
			v5[1] = arg; v5[2] = arg2; v5[3] = arg3
			return v6(table.unpack(v5, 1, v5.n))
		end
	end)
end

------------------------------------------------------------------------
-- BUILD WINDUI INTERFACE & INTEGRATE ALL FEATURES
------------------------------------------------------------------------
local alive = true
local PredictionParagraph
local PoolStatusParagraph
local FruitIconImage
local FruitIconBadge
local FruitIconStroke

local function formatPredictionDisplay(cand, statusNote)
	if not predictorEnabled or not cand then
		return "<b>Status:</b> <font color=\"#8E9ABC\">System Standby</font>\nTurn on <b>Enable Fruit Predictor</b> to reveal the next shop fruit."
	end
	local rName = (cand.Rarity and cand.Rarity.Name) or "Common"
	local rHex = RARITY_HEX[rName] or "#00F0FF"
	local note = statusNote or ("Updated " .. os.date("%H:%M:%S"))
	return string.format(
		"<b>Next Shop Fruit:</b> <font color=\"%s\">%s Fruit</font>\n<b>Rarity Tier:</b> <font color=\"%s\">%s</font>\n<b>Pool Mode:</b> %s  •  <i>%s</i>",
		rHex, cand.DisplayName,
		rHex, string.upper(rName),
		(forcedFruitName ~= "Random (Auto)" and ("Target: " .. forcedFruitName)) or (gachaFlags.boostLuck and "Boost Luck (Mythical)" or "All Fruits Pool"),
		note
	)
end

local function updateFruitIconVisual(cand, active)
	if not FruitIconImage then return end
	if not active or not cand then
		FruitIconImage.Image = "rbxassetid://138635884129147" -- sparkles icon when standby
		FruitIconImage.ImageRectOffset = Vector2.new(0, 0)
		FruitIconImage.ImageRectSize = Vector2.new(0, 0)
		FruitIconImage.ImageColor3 = Color3.fromRGB(142, 154, 188)
		if FruitIconBadge then FruitIconBadge.Text = "STANDBY"; FruitIconBadge.TextColor3 = Color3.fromRGB(142, 154, 188) end
		if FruitIconStroke then FruitIconStroke.Color = Color3.fromRGB(60, 70, 100) end
		if PredictionParagraph then
			pcall(function() PredictionParagraph:SetIcon("sparkles") end)
		end
		return
	end

	local spr = getFruitSprite(cand.DisplayName) or cand
	local rName = (cand.Rarity and cand.Rarity.Name) or "Common"
	local rCol = (cand.Rarity and cand.Rarity.Color) or Color3.fromRGB(0, 240, 255)

	if spr and spr.Image and spr.Image ~= "" then
		FruitIconImage.Image = spr.Image
		FruitIconImage.ImageRectOffset = spr.ImageRectOffset or Vector2.new(0, 0)
		FruitIconImage.ImageRectSize = spr.ImageRectSize or Vector2.new(0, 0)
		FruitIconImage.ImageColor3 = Color3.new(1, 1, 1)
		if PredictionParagraph then
			pcall(function() PredictionParagraph:SetIcon(spr.Image) end)
		end
	else
		FruitIconImage.Image = "rbxassetid://138635884129147"
		FruitIconImage.ImageRectOffset = Vector2.new(0, 0)
		FruitIconImage.ImageRectSize = Vector2.new(0, 0)
		FruitIconImage.ImageColor3 = rCol
		if PredictionParagraph then
			pcall(function() PredictionParagraph:SetIcon("sparkles") end)
		end
	end

	if FruitIconBadge then
		FruitIconBadge.Text = cand.DisplayName .. " (" .. string.upper(rName) .. ")"
		FruitIconBadge.TextColor3 = rCol
	end
	if FruitIconStroke then
		FruitIconStroke.Color = rCol
	end
end

local function updatePredictionUI(note)
	if PredictionParagraph then
		pcall(function()
			PredictionParagraph:SetTitle((predictorEnabled and nextSelectedFruit) and (nextSelectedFruit.DisplayName .. " Fruit") or "Dealer Gacha Scanner")
			PredictionParagraph:SetDesc(formatPredictionDisplay(nextSelectedFruit, note))
		end)
	end
	updateFruitIconVisual(nextSelectedFruit, predictorEnabled)
end

local function updatePoolStatusUI()
	if PoolStatusParagraph then
		local scannedCount = 0
		for _ in pairs(loadedModelFlags) do scannedCount += 1 end
		local beliStr = "N/A"
		pcall(function() beliStr = "$" .. formatNumber(LocalPlayer.Data.Beli.Value) end)
		pcall(function()
			PoolStatusParagraph:SetDesc(string.format(
				"<b>Current Beli:</b> %s\n<b>Scanned Game Fruits:</b> %d / %d (All Rarities)\n<b>Active Mods:</b> Luck: %s | Time: %s | Cash: %s",
				beliStr,
				scannedCount, #allFruitsList,
				gachaFlags.boostLuck and "ON" or "OFF",
				gachaFlags.bypassTime and "ON" or "OFF",
				gachaFlags.bypassCash and "ON" or "OFF"
			))
		end)
	end
end

local function runPredictionScan(forceNewPick, notifyUser)
	if not predictorEnabled then
		if notifyUser then
			WindUI:Notify({
				Title = "Predictor Standby",
				Content = "Enable the Fruit Predictor toggle first.",
				Icon = "triangle-alert",
				Duration = 3,
			})
		end
		return
	end

	updatePredictionUI("Scanning all game fruits...")
	task.spawn(function()
		task.wait(CONFIG.ScanDuration)
		if not alive or not predictorEnabled then return end
		if forceNewPick or not nextSelectedFruit then
			nextSelectedFruit = pickCandidateFruit(gachaFlags.boostLuck)
		end
		updatePredictionUI()
		updatePoolStatusUI()
		if notifyUser and nextSelectedFruit then
			local rName = (nextSelectedFruit.Rarity and nextSelectedFruit.Rarity.Name) or "Common"
			local spr = getFruitSprite(nextSelectedFruit.DisplayName)
			WindUI:Notify({
				Title = "Fruit Predicted!",
				Content = nextSelectedFruit.DisplayName .. " Fruit (" .. rName .. ")",
				Icon = (spr and spr.Image) or "sparkles",
				Duration = 4,
			})
		end
	end)
end

onGachaRollFinished = function(newCandidate)
	if alive and predictorEnabled and newCandidate then
		updatePredictionUI("Next roll ready")
		updatePoolStatusUI()
	end
end

-- Create WindUI Window
local Window = WindUI:CreateWindow({
	Title = "Fruit Spin Predictor",
	Icon = "sparkles",
	Author = CONFIG.BrandName .. " • " .. CONFIG.BrandTag .. " " .. CONFIG.Version,
	Folder = "FruitSpinPredictor",
	Size = UDim2.fromOffset(560, 470),
	Theme = "Dark",
	Transparent = true,
	Resizable = true,
	SideBarWidth = 175,
	ToggleKey = CONFIG.ToggleKey,
})

Window:Tag({
	Title = CONFIG.Version .. " Solara",
	Color = Color3.fromHex("#00F0FF"),
})

-- Tab 1: Predictor
local PredictorTab = Window:Tab({
	Title = "Predictor",
	Icon = "radar",
})

local PredictorMainSection = PredictorTab:Section({
	Title = "Live Fruit Prediction",
	Opened = true,
})

nextSelectedFruit = pickCandidateFruit(false)

PredictionParagraph = PredictorMainSection:Paragraph({
	Title = "Dealer Gacha Scanner",
	Desc = formatPredictionDisplay(nil),
	Image = "sparkles",
	ImageSize = 42,
})

-- Custom Sprite Preview Card inside Predictor Paragraph so ImageRectOffset/Size renders the exact Blox Fruit icon!
pcall(function()
	local paraFrame = PredictionParagraph.UIElements and PredictionParagraph.UIElements.Main
	if paraFrame then
		local previewHolder = Instance.new("Frame")
		previewHolder.Name = "FruitSpritePreview"
		previewHolder.Size = UDim2.new(1, 0, 0, 68)
		previewHolder.BackgroundColor3 = Color3.fromRGB(16, 20, 34)
		previewHolder.BackgroundTransparency = 0.25
		previewHolder.BorderSizePixel = 0
		previewHolder.LayoutOrder = 99
		previewHolder.Parent = paraFrame

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = previewHolder

		FruitIconStroke = Instance.new("UIStroke")
		FruitIconStroke.Color = Color3.fromRGB(60, 70, 100)
		FruitIconStroke.Thickness = 1.4
		FruitIconStroke.Parent = previewHolder

		local iconBox = Instance.new("Frame")
		iconBox.Size = UDim2.fromOffset(52, 52)
		iconBox.Position = UDim2.new(0, 10, 0.5, 0)
		iconBox.AnchorPoint = Vector2.new(0, 0.5)
		iconBox.BackgroundColor3 = Color3.fromRGB(10, 13, 24)
		iconBox.BorderSizePixel = 0
		iconBox.Parent = previewHolder

		local iconCorner = Instance.new("UICorner")
		iconCorner.CornerRadius = UDim.new(0, 8)
		iconCorner.Parent = iconBox

		FruitIconImage = Instance.new("ImageLabel")
		FruitIconImage.Name = "SpriteIcon"
		FruitIconImage.Size = UDim2.fromScale(0.88, 0.88)
		FruitIconImage.Position = UDim2.fromScale(0.5, 0.5)
		FruitIconImage.AnchorPoint = Vector2.new(0.5, 0.5)
		FruitIconImage.BackgroundTransparency = 1
		FruitIconImage.ScaleType = Enum.ScaleType.Fit
		FruitIconImage.Image = "rbxassetid://138635884129147"
		FruitIconImage.ImageColor3 = Color3.fromRGB(142, 154, 188)
		FruitIconImage.Parent = iconBox

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, -76, 0, 18)
		titleLbl.Position = UDim2.new(0, 72, 0, 14)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.TextSize = 11
		titleLbl.TextColor3 = Color3.fromRGB(160, 172, 205)
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.Text = "PREDICTED FRUIT ICON"
		titleLbl.Parent = previewHolder

		FruitIconBadge = Instance.new("TextLabel")
		FruitIconBadge.Size = UDim2.new(1, -76, 0, 22)
		FruitIconBadge.Position = UDim2.new(0, 72, 0, 32)
		FruitIconBadge.BackgroundTransparency = 1
		FruitIconBadge.Font = Enum.Font.GothamBlack
		FruitIconBadge.TextSize = 14
		FruitIconBadge.TextColor3 = Color3.fromRGB(142, 154, 188)
		FruitIconBadge.TextXAlignment = Enum.TextXAlignment.Left
		FruitIconBadge.Text = "STANDBY"
		FruitIconBadge.Parent = previewHolder
	end
end)

PredictorMainSection:Toggle({
	Title = "Enable Fruit Predictor",
	Desc = "Scan and display the next Blox Fruit with its game icon.",
	Icon = "power",
	Value = false,
	Callback = function(state)
		predictorEnabled = state
		if state then
			runPredictionScan(false, true)
		else
			updatePredictionUI("Standby")
		end
	end,
})

PredictorMainSection:Button({
	Title = "Refresh Fruit Prediction",
	Desc = "Re-scan the gacha pool and roll a new predicted fruit.",
	Icon = "refresh-cw",
	Callback = function()
		runPredictionScan(true, true)
	end,
})

PredictorMainSection:Toggle({
	Title = "Auto-Refresh Prediction (" .. CONFIG.AutoRefreshSeconds .. "s)",
	Desc = "Automatically refreshes the predicted fruit every " .. CONFIG.AutoRefreshSeconds .. " seconds.",
	Icon = "clock",
	Value = false,
	Callback = function(state)
		autoRefreshEnabled = state
	end,
})

-- Tab 2: Gacha Mods & Bypasses
local GachaTab = Window:Tab({
	Title = "Gacha Mods",
	Icon = "wand-sparkles",
})

local ModsSection = GachaTab:Section({
	Title = "Zioles Gacha Overrides",
	Opened = true,
})

ModsSection:Toggle({
	Title = "Boost Luck (Mythical Pool)",
	Desc = "Forces gacha rolls and predictions to pick from ALL Mythical fruits in the game and spawns the fruit in Backpack.",
	Icon = "crown",
	Value = false,
	Callback = function(state)
		gachaFlags.boostLuck = state
		nextSelectedFruit = pickCandidateFruit(state)
		updatePredictionUI(state and "Boost Luck ON" or "All Fruits Pool")
		updatePoolStatusUI()
		WindUI:Notify({
			Title = "Boost Luck",
			Content = state and "Mythical Luck Boost Enabled (All Game Mythicals)!" or "Reverted to Normal Pool.",
			Icon = "crown",
			Duration = 3,
		})
	end,
})

ModsSection:Toggle({
	Title = "Bypass Time (Cooldown)",
	Desc = "Overrides the Zioles Gacha cooldown lock and unlocks the purchase button.",
	Icon = "timer-off",
	Value = false,
	Callback = function(state)
		gachaFlags.bypassTime = state
		updatePoolStatusUI()
		WindUI:Notify({
			Title = "Bypass Time",
			Content = state and "Gacha cooldown bypass active." or "Gacha cooldown bypass disabled.",
			Icon = "timer-off",
			Duration = 3,
		})
	end,
})

ModsSection:Toggle({
	Title = "Bypass Cash (Free Spin)",
	Desc = "Bypasses Beli price check on Zioles Gacha and displays FREE on the roll button.",
	Icon = "coins",
	Value = false,
	Callback = function(state)
		gachaFlags.bypassCash = state
		updatePoolStatusUI()
		WindUI:Notify({
			Title = "Bypass Cash",
			Content = state and "Free spin bypass active." or "Free spin bypass disabled.",
			Icon = "coins",
			Duration = 3,
		})
	end,
})

local RollToolsSection = GachaTab:Section({
	Title = "Target Fruit & Test Roll",
	Opened = true,
})

RollToolsSection:Dropdown({
	Title = "Target Specific Fruit (All Game Fruits)",
	Desc = "Choose ANY fruit in the game to force as the next predicted/rolled fruit (works even if not in your inventory).",
	Values = allFruitDropdownNames,
	Value = "Random (Auto)",
	SearchBarEnabled = true,
	Callback = function(option)
		forcedFruitName = option
		nextSelectedFruit = pickCandidateFruit(gachaFlags.boostLuck)
		updatePredictionUI("Target: " .. option)
		updatePoolStatusUI()
	end,
})

RollToolsSection:Button({
	Title = "Trigger Gacha Spin Now",
	Desc = "Directly opens the in-game Zioles Spinner with the current predicted fruit & active mods.",
	Icon = "play",
	Callback = function()
		if not nextSelectedFruit then
			nextSelectedFruit = pickCandidateFruit(gachaFlags.boostLuck)
		end
		executeGachaRoll(gachaFlags.boostLuck, function()
			local spr = getFruitSprite(nextSelectedFruit.DisplayName)
			WindUI:Notify({
				Title = "Gacha Roll Triggered",
				Content = "Spinning in-game Zioles Spinner!",
				Icon = (spr and spr.Image) or "sparkles",
				Duration = 3,
			})
		end)
	end,
})

-- Tab 3: Inventory & Info
local InfoTab = Window:Tab({
	Title = "Pool & Info",
	Icon = "info",
})

local InfoSection = InfoTab:Section({
	Title = "Session & All-Fruits Diagnostics",
	Opened = true,
})

PoolStatusParagraph = InfoSection:Paragraph({
	Title = "Status Overview",
	Desc = "Loading session diagnostics...",
})
updatePoolStatusUI()

InfoSection:Button({
	Title = "Refresh Diagnostics",
	Desc = "Updates your Beli balance and scanned game fruit count.",
	Icon = "refresh-ccw",
	Callback = function()
		updatePoolStatusUI()
		WindUI:Notify({
			Title = "Diagnostics Updated",
			Content = "Beli & scanned game fruit counts refreshed.",
			Icon = "check",
			Duration = 2,
		})
	end,
})

local CommunitySection = InfoTab:Section({
	Title = "Community & Controls",
	Opened = true,
})

CommunitySection:Button({
	Title = "Copy Discord Invite",
	Desc = CONFIG.DiscordInvite,
	Icon = "link",
	Callback = function()
		local copied = false
		if typeof(setclipboard) == "function" then
			copied = pcall(setclipboard, CONFIG.DiscordInvite)
		elseif typeof(toclipboard) == "function" then
			copied = pcall(toclipboard, CONFIG.DiscordInvite)
		end
		WindUI:Notify({
			Title = copied and "Copied Link!" or "Discord Invite",
			Content = copied and "Invite copied to clipboard." or CONFIG.DiscordInvite,
			Icon = "check-circle",
			Duration = 3,
		})
	end,
})

CommunitySection:Keybind({
	Title = "Toggle UI Keybind",
	Desc = "Keybind to hide or show the WindUI window.",
	Value = CONFIG.ToggleKey.Name,
	Callback = function(v)
		if Enum.KeyCode[v] then
			Window:SetToggleKey(Enum.KeyCode[v])
		end
	end,
})

------------------------------------------------------------------------
-- AUTO-REFRESH LOOP & CLEANUP
------------------------------------------------------------------------
task.spawn(function()
	while alive do
		task.wait(CONFIG.AutoRefreshSeconds)
		if alive and predictorEnabled and autoRefreshEnabled then
			runPredictionScan(true, false)
		end
	end
end)

local function destroyAll()
	if not alive then return end
	alive = false
	resetGachaHooks()
	if descendantConn then pcall(function() descendantConn:Disconnect() end) end
	if GachaWindow and origGachaOpen then
		pcall(function() GachaWindow.Open = origGachaOpen end)
	end
	if ENV.__FruitSpinPredictorDestroy == destroyAll then
		ENV.__FruitSpinPredictorDestroy = nil
	end
	pcall(function() Window:Destroy() end)
	if WindUI.ScreenGui then pcall(function() WindUI.ScreenGui:Destroy() end) end
	if WindUI.NotificationGui then pcall(function() WindUI.NotificationGui:Destroy() end) end
	if WindUI.DropdownGui then pcall(function() WindUI.DropdownGui:Destroy() end) end
	if WindUI.TooltipGui then pcall(function() WindUI.TooltipGui:Destroy() end) end
end

ENV.__FruitSpinPredictorDestroy = destroyAll

------------------------------------------------------------------------
-- BACKGROUND SCAN OF ALL GAME FRUITS (NOT LIMITED TO INVENTORY)
------------------------------------------------------------------------
task.spawn(function()
	-- 1. Scan all 32 game fruits for sprites and ReplicatedStorage models
	for _, fObj in ipairs(allFruitsList) do
		if not alive then break end
		local spr = getFruitSprite(fObj.DisplayName)
		if spr and spr.Image then
			fObj.Image = spr.Image
			fObj.ImageRectOffset = spr.ImageRectOffset or Vector2.new(0, 0)
			fObj.ImageRectSize = spr.ImageRectSize or Vector2.new(0, 0)
			loadedModelFlags[fObj.StorageName] = true
		end
		if not cachedFruitModels[fObj.StorageName] then
			local builtTool = getOrBuildFruitTool(fObj)
			if builtTool then
				cachedFruitModels[fObj.StorageName] = builtTool
				loadedModelFlags[fObj.StorageName] = true
			end
		end
	end
	updatePoolStatusUI()

	-- 2. Also cache high-detail 3D models from player's inventory if available
	if not commF then return end
	local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	local inv = getInventory()

	for _, item in pairs(inv) do
		if not alive then break end
		if item.Type == "Blox Fruit" then
			local name = item.Name or (item.DisplayName .. "-" .. item.DisplayName)
			local displayName = item.DisplayName or name
			if not replicatedFruits:FindFirstChild(name) then
				pcall(function() commF:InvokeServer("LoadFruit", name) end)
				local toolFound = nil
				local now = tick()
				while tick() - now < 2.5 do
					local found = LocalPlayer.Backpack:FindFirstChild(displayName .. " Fruit") or LocalPlayer.Backpack:FindFirstChild(item.Name .. " Fruit")
					if found then toolFound = found; break else task.wait(0.1) end
				end

				if toolFound then
					local clone = toolFound:Clone()
					clone.Name = name
					clone.Parent = replicatedFruits
					loadedModelFlags[name] = true
					pcall(function()
						local humanoid = character:FindFirstChildWhichIsA("Humanoid")
						if humanoid then
							humanoid:EquipTool(toolFound)
							task.wait(0.8)
							local charModel = workspace:FindFirstChild("Characters") and workspace.Characters:FindFirstChild(LocalPlayer.Name)
							if charModel then
								charModel = charModel:FindFirstChild(displayName .. " Fruit") or charModel:FindFirstChild(item.Name .. " Fruit")
							end
							if charModel then
								local clone2 = charModel:Clone()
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
								cachedFruitModels[name] = clone2
								commF:InvokeServer("StoreFruit", name, charModel)
							end
						end
					end)
					task.wait(0.6)
				end
			end
		end
	end

	updatePoolStatusUI()
end)

WindUI:Notify({
	Title = "Fruit Spin Predictor Loaded",
	Content = "Press " .. CONFIG.ToggleKey.Name .. " to toggle the menu.",
	Icon = "sparkles",
	Duration = 4,
})
