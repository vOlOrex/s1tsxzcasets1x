local VISUAL9999_SAFE_CATEGORIES = {
	["Blox Fruit"] = true,
	Sword = true,
	Gun = true,
	["Fighting Style"] = true,
	Fish = true,
	Accessory = true,
	["Fruit Accessory"] = true,
	Material = true,
	Ring = true,
	Scroll = true,
	Potion = true,
	Bait = true,
	["Fishing Rod"] = true,
	["Fruit Skin"] = true,
	["Sword Skin"] = true,
	["Aura Skin"] = true,
	["Fruit Mutation"] = true,
}

getgenv().HOHO_X9999_HOOK = getgenv().HOHO_X9999_HOOK or { enabled = false, installed = false }

local function Notify(text)
	print("[x9999] " .. text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = "x9999", Text = text, Duration = 10 })
	end)
end

local function SetIdentity(level)
	pcall(function()
		(setthreadidentity or setidentity or setthreadcontext)(level)
	end)
end

local function InstallX9999Hook()
	local hook = getgenv().HOHO_X9999_HOOK
	if hook.installed then
		return true
	end

	-- اللعبة مبتقبلش require لملفاتها غير من identity 2
	SetIdentity(2)
	local ok, err = pcall(function()
		local replicatedStorage = game:GetService("ReplicatedStorage")
		local module = require(replicatedStorage.ItemReplicationService)
		local keys = module.KEYS
		local dumpItems = require(replicatedStorage.ItemConfig).dumpItems

		local allIds = {}
		for _, item in pairs(dumpItems()) do
			if type(item) ~= "table" then continue end
			if not item.Index or not item.Index.ItemId then continue end
			if not item.Display or not VISUAL9999_SAFE_CATEGORIES[item.Display.Category] then continue end
			if type(item.Inventory) ~= "table" or type(item.Inventory.Tags) ~= "table" then continue end
			allIds[item.Index.ItemId] = true
		end

		local count = 0
		for _ in pairs(allIds) do count += 1 end
		assert(count > 0, "no items found in ItemConfig")
		print("[x9999] items found:", count)

		hook.spoofSet = allIds
		hook.raw = {
			GetItems = module.GetItems,
			ReadItem = module.ReadItem,
		}

		module.GetItems = function(...)
			local key = select(2, ...)
			local items = hook.raw.GetItems(..., key, select(3, ...))
			if not hook.enabled then
				return items
			end
			if key ~= keys.QUANTITY and key ~= keys.IS_OWNED then
				return items
			end

			local fakeValue = (key == keys.QUANTITY) and 9999 or true
			local patched = {}
			local present = {}

			if items then
				for i, entry in pairs(items) do
					if type(entry) ~= "table" or entry.ItemId == nil or not allIds[entry.ItemId] then
						patched[i] = entry
						if type(entry) == "table" and entry.ItemId ~= nil then
							present[entry.ItemId] = true
						end
						continue
					end
					patched[i] = {
						Key = entry.Key,
						ItemId = entry.ItemId,
						NetworkedUID = entry.NetworkedUID,
						Value = fakeValue,
					}
					present[entry.ItemId] = true
				end
			end

			for itemId in pairs(allIds) do
				if present[itemId] then continue end
				patched["HOHO9999_" .. tostring(itemId)] = {
					Key = key,
					ItemId = itemId,
					Value = fakeValue,
				}
			end

			return patched
		end

		module.ReadItem = function(...)
			local service = (...)
			local key = select(2, ...)
			local itemId = select(3, ...)
			local extra = select(4, ...)

			if hook.enabled and allIds[itemId] then
				if key == keys.QUANTITY then
					return 9999
				elseif key == keys.IS_OWNED then
					return true
				end
			end

			return hook.raw.ReadItem(service, key, itemId, extra, select(5, ...))
		end

		local modification = require(replicatedStorage.Util.Modification)
		hook.raw.getUnlocked = modification.getUnlocked
		modification.getUnlocked = function(...)
			local modSelf = (...)
			local extra = select(4, ...)
			local unlocked = hook.raw.getUnlocked(modSelf, select(2, ...), select(3, ...), extra, select(5, ...))
			if not hook.enabled then
				return unlocked
			end

			local result = {}
			local seen = {}
			local function addAll(list)
				if type(list) ~= "table" then return end
				for _, id in ipairs(list) do
					if not seen[id] then
						seen[id] = true
						result[#result + 1] = id
					end
				end
			end

			addAll(unlocked)
			pcall(function()
				addAll(extra and modification.getAllModifications(nil, extra) or modification.getAllModifications())
			end)
			return result
		end
	end)

	SetIdentity(8)
	if not ok then
		Notify("ERROR: " .. tostring(err))
	end
	hook.installed = ok
	return ok
end

local function SetX9999Enabled(enable)
	if enable and not getgenv().HOHO_X9999_HOOK.installed and not InstallX9999Hook() then
		return false
	end
	getgenv().HOHO_X9999_HOOK.enabled = enable and true or false
	return true
end

-- للتفعيل المباشر (غيّرها إلى false للإيقاف)
if not game:IsLoaded() then game.Loaded:Wait() end
local player = game:GetService("Players").LocalPlayer
local mainGui = player:WaitForChild("PlayerGui"):WaitForChild("Main", 60) -- لازم تكون اخترت الفريق
task.wait(3)

if SetX9999Enabled(true) then
	pcall(function()
		mainGui.InventoryContainer:SetAttribute("totalNew", 9999)
	end)
	Notify("Done! Close and reopen your inventory")
end


----------------------------------------------------------------
-- حفظ الـ Showcase وإرجاعه تلقائياً كل ما تشغل الاسكربت
----------------------------------------------------------------
task.spawn(function()
	if getgenv().SHOWCASE_SAVER then return end
	getgenv().SHOWCASE_SAVER = true

	if not game:IsLoaded() then game.Loaded:Wait() end

	local FILE = "showcase_saved.json"
	local HttpService = game:GetService("HttpService")
	local remote = game:GetService("ReplicatedStorage")
		:WaitForChild("Remotes")
		:WaitForChild("UpdatePlayerProfileValue")

	local saved = {}
	pcall(function()
		if isfile(FILE) then
			saved = HttpService:JSONDecode(readfile(FILE))
		end
	end)

	local function save()
		pcall(function()
			writefile(FILE, HttpService:JSONEncode(saved))
		end)
	end

	-- أي حاجة تحطها أو تشيلها من الـ Showcase تتسجل
	local old
	old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		if self == remote and getnamecallmethod() == "InvokeServer" then
			local kind, slot, itemId = ...
			if kind == "Showcase" and slot then
				saved[tostring(slot)] = itemId
				task.defer(save)
			end
		end
		return old(self, ...)
	end))

	-- إرجاع المحفوظ
	task.wait(5)
	local copy = {}
	for slot, itemId in pairs(saved) do copy[slot] = itemId end
	for slot, itemId in pairs(copy) do
		local ok, result = pcall(function()
			return remote:InvokeServer("Showcase", tonumber(slot), itemId)
		end)
		print("[Showcase] slot", slot, "ok:", ok, "server:", result)
		task.wait(0.5)
	end
end)
