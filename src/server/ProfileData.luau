-- Criação e validação dos dados persistidos. Este módulo não acessa DataStore.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

local ProfileData = {}

local knownCharacters = {}
for _, character in ipairs(GameConfig.Roll.Characters) do
	knownCharacters[character.id] = true
end

local function isNonNegativeInteger(value)
	return typeof(value) == "number" and value >= 0 and value % 1 == 0
end

local function isPositiveInteger(value)
	return typeof(value) == "number" and value >= 1 and value % 1 == 0
end

function ProfileData.new()
	return {
		version = 1,
		money = 0,
		freeRollUsed = false,
		nextItemId = 1,
		inventory = {},
		slots = { "", "", "" },
		processedRequests = {},
	}
end

function ProfileData.validate(profile)
	if typeof(profile) ~= "table" or profile.version ~= 1 then
		return false, "invalid_version"
	end
	if not isNonNegativeInteger(profile.money) or typeof(profile.freeRollUsed) ~= "boolean"
		or not isPositiveInteger(profile.nextItemId) or typeof(profile.inventory) ~= "table"
		or typeof(profile.slots) ~= "table" or typeof(profile.processedRequests) ~= "table" then
		return false, "invalid_fields"
	end

	local items = {}
	local largestItemId = 0
	for _, item in ipairs(profile.inventory) do
		if typeof(item) ~= "table" or not isPositiveInteger(item.itemId)
			or not knownCharacters[item.characterId] or items[item.itemId] then
			return false, "invalid_inventory"
		end
		items[item.itemId] = true
		largestItemId = math.max(largestItemId, item.itemId)
	end
	if profile.nextItemId <= largestItemId then
		return false, "invalid_next_item_id"
	end

	local occupied = {}
	for index = 1, 3 do
		local itemId = profile.slots[index]
		if itemId ~= "" then
			if not isPositiveInteger(itemId) or not items[itemId] or occupied[itemId] then
				return false, "invalid_slots"
			end
			occupied[itemId] = true
		end
	end
	for key in pairs(profile.slots) do
		if typeof(key) ~= "number" or key < 1 or key > 3 or key % 1 ~= 0 then
			return false, "invalid_slots"
		end
	end

	local seenRequests = {}
	for _, requestId in ipairs(profile.processedRequests) do
		if typeof(requestId) ~= "string" or #requestId < 1 or #requestId > 100 or seenRequests[requestId] then
			return false, "invalid_processed_requests"
		end
		seenRequests[requestId] = true
	end
	return true
end

return table.freeze(ProfileData)
