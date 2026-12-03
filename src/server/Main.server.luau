-- Ponto de entrada dos sistemas do servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local ProfileService = require(script.Parent:WaitForChild("ProfileService"))

local remoteFolder = ReplicatedStorage:FindFirstChild("GachaRemotes")
if not remoteFolder then
	remoteFolder = Instance.new("Folder")
	remoteFolder.Name = "GachaRemotes"
	remoteFolder.Parent = ReplicatedStorage
end

local function getRemote(name, className)
	local remote = remoteFolder:FindFirstChild(name)
	if not remote then
		remote = Instance.new(className)
		remote.Name = name
		remote.Parent = remoteFolder
	end
	return remote
end

local getState = getRemote("GetState", "RemoteFunction")
local rollRequest = getRemote("RollRequest", "RemoteFunction")
local characterById = {}
for _, character in ipairs(GameConfig.Roll.Characters) do
	characterById[character.id] = character
end

local busy = {}

local function clientState(player)
	local profile = ProfileService.get(player)
	if not profile then
		return { status = "unavailable" }
	end
	local inventory = {}
	for _, item in ipairs(profile.inventory) do
		local character = characterById[item.characterId]
		if character then
			table.insert(inventory, {
				itemId = item.itemId,
				characterId = character.id,
				name = character.name,
				rarity = character.rarity,
				incomePerSecond = character.incomePerSecond,
			})
		end
	end
	return {
		status = "ready",
		money = profile.money,
		freeRollUsed = profile.freeRollUsed,
		inventory = inventory,
	}
end

getState.OnServerInvoke = function(player)
	if ProfileService.isReady(player) then
		return clientState(player)
	end
	return { status = ProfileService.getLoadStatus(player) }
end

local function loadPlayer(player)
	local ok, reason = ProfileService.load(player)
	if not ok then
		warn(string.format("Perfil de %d indisponível: %s", player.UserId, tostring(reason)))
	end
end

Players.PlayerAdded:Connect(loadPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(loadPlayer, player)
end

local function drawCharacter()
	local roll = math.random(1, GameConfig.Roll.TotalWeight)
	for _, character in ipairs(GameConfig.Roll.Characters) do
		roll -= character.weight
		if roll <= 0 then
			return character
		end
	end
	error("O peso total do catálogo não corresponde aos personagens")
end

rollRequest.OnServerInvoke = function(player, requestId)
	if typeof(requestId) ~= "string" or #requestId < 1 or #requestId > 100 then
		return { ok = false, code = "invalid_request" }
	end
	local deadline = os.clock() + 10
	while busy[player] and os.clock() < deadline do
		task.wait()
	end
	if busy[player] then
		return { ok = false, code = "busy" }
	end
	busy[player] = true
	local function finish(response)
		busy[player] = nil
		return response
	end

	local profile = ProfileService.get(player)
	if not profile then
		return finish({ ok = false, code = "profile_unavailable" })
	end
	for _, processedId in ipairs(profile.processedRequests) do
		if processedId == requestId then
			return finish({ ok = false, code = "duplicate", state = clientState(player) })
		end
	end

	local isFree = not profile.freeRollUsed
	if not isFree and profile.money < GameConfig.Roll.Cost then
		return finish({ ok = false, code = "insufficient_funds", state = clientState(player) })
	end
	local character = drawCharacter()
	local success, result = ProfileService.commit(player, function(candidate)
		-- A repetição pode ter sido gravada por uma sessão que recuperou a posse.
		for _, processedId in ipairs(candidate.processedRequests) do
			if processedId == requestId then
				return false, "duplicate"
			end
		end
		local free = not candidate.freeRollUsed
		if not free and candidate.money < GameConfig.Roll.Cost then
			return false, "insufficient_funds"
		end
		if not free then
			candidate.money -= GameConfig.Roll.Cost
		end
		candidate.freeRollUsed = true
		local itemId = candidate.nextItemId
		candidate.nextItemId += 1
		table.insert(candidate.inventory, { itemId = itemId, characterId = character.id })
		table.insert(candidate.processedRequests, requestId)
		return { itemId = itemId, characterId = character.id, charged = free and 0 or GameConfig.Roll.Cost }
	end)
	if not success then
		return finish({ ok = false, code = result or "save_failed", state = clientState(player) })
	end
	local awarded = characterById[result.characterId]
	return finish({
		ok = true,
		result = {
			itemId = result.itemId,
			characterId = awarded.id,
			name = awarded.name,
			rarity = awarded.rarity,
			incomePerSecond = awarded.incomePerSecond,
			charged = result.charged,
		},
		state = clientState(player),
	})
end
