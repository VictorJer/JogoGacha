-- Mantém perfis carregados e uma posse exclusiva coordenada no próprio registro.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ProfileData = require(script.Parent:WaitForChild("ProfileData"))

local LEASE_SECONDS = 180
local RENEW_SECONDS = 45
local STORE_NAME = RunService:IsStudio() and "JogoGacha_Studio_v1" or "JogoGacha_v1"
local store = DataStoreService:GetDataStore(STORE_NAME)
local sessions = {}
local loadStates = {}

local ProfileService = {}

local function clone(value)
	if typeof(value) ~= "table" then
		return value
	end
	local result = {}
	for key, child in pairs(value) do
		result[key] = clone(child)
	end
	return result
end

local function keyFor(userId)
	return "Player_" .. tostring(userId)
end

local function invalidate(session, reason)
	session.ready = false
	session.failure = reason
end

function ProfileService.load(player)
	if sessions[player] and sessions[player].ready then
		return true, clone(sessions[player].profile)
	end
	if loadStates[player] == "loading" then
		return false, "profile_load_in_progress"
	end
	loadStates[player] = "loading"
	local token = HttpService:GenerateGUID(false)
	local sawActiveOwner = false
	local ok, record = pcall(function()
		return store:UpdateAsync(keyFor(player.UserId), function(current)
			local now = os.time()
			if current ~= nil and typeof(current) ~= "table" then
				return nil
			end
			local profile = current and current.profile or ProfileData.new()
			local valid = ProfileData.validate(profile)
			if not valid then
				return nil
			end
			local lock = current and current.session
			if lock and typeof(lock.token) == "string" and typeof(lock.expiresAt) == "number"
				and lock.expiresAt > now and lock.token ~= token then
				sawActiveOwner = true
				return nil
			end
			return {
				profile = profile,
				session = { token = token, expiresAt = now + LEASE_SECONDS },
			}
		end)
	end)
	if not ok or typeof(record) ~= "table" or typeof(record.session) ~= "table"
		or record.session.token ~= token or not ProfileData.validate(record.profile) then
		local reason = sawActiveOwner and "profile_in_use" or "profile_load_failed"
		loadStates[player] = "unavailable"
		return false, reason
	end
	if player.Parent ~= Players then
		pcall(function()
			store:UpdateAsync(keyFor(player.UserId), function(current)
				if typeof(current) == "table" and typeof(current.session) == "table"
					and current.session.token == token then
					return { profile = current.profile, session = nil }
				end
				return nil
			end)
		end)
		loadStates[player] = nil
		return false, "player_left_during_load"
	end

	sessions[player] = {
		token = token,
		profile = clone(record.profile),
		ready = true,
	}
	loadStates[player] = "ready"
	return true, clone(record.profile)
end

function ProfileService.isReady(player)
	local session = sessions[player]
	return session ~= nil and session.ready
end

function ProfileService.getLoadStatus(player)
	return loadStates[player] or "loading"
end

function ProfileService.get(player)
	local session = sessions[player]
	if not session or not session.ready then
		return nil
	end
	return clone(session.profile)
end

function ProfileService.commit(player, transform)
	local session = sessions[player]
	if not session or not session.ready then
		return false, "profile_unavailable"
	end
	local candidate = clone(session.profile)
	local result, reason = transform(candidate)
	if result == false then
		return false, reason
	end
	local valid = ProfileData.validate(candidate)
	if not valid then
		invalidate(session, "invalid_profile_update")
		return false, "invalid_profile_update"
	end

	local ok, record = pcall(function()
		return store:UpdateAsync(keyFor(player.UserId), function(current)
			local now = os.time()
			if typeof(current) ~= "table" or typeof(current.session) ~= "table"
				or current.session.token ~= session.token or current.session.expiresAt <= now then
				return nil
			end
			return {
				profile = candidate,
				session = { token = session.token, expiresAt = now + LEASE_SECONDS },
			}
		end)
	end)
	if not ok or typeof(record) ~= "table" or typeof(record.session) ~= "table"
		or record.session.token ~= session.token or not ProfileData.validate(record.profile) then
		invalidate(session, ok and "session_ownership_lost" or "profile_save_failed")
		return false, session.failure
	end
	session.profile = clone(record.profile)
	return true, result, clone(record.profile)
end

local function renew(player, session)
	if not session.ready then
		return false
	end
	local ok, record = pcall(function()
		return store:UpdateAsync(keyFor(player.UserId), function(current)
			local now = os.time()
			if typeof(current) ~= "table" or typeof(current.session) ~= "table"
				or current.session.token ~= session.token or current.session.expiresAt <= now then
				return nil
			end
			return {
				profile = current.profile,
				session = { token = session.token, expiresAt = now + LEASE_SECONDS },
			}
		end)
	end)
	if not ok or typeof(record) ~= "table" or typeof(record.session) ~= "table"
		or record.session.token ~= session.token then
		invalidate(session, ok and "session_ownership_lost" or "lease_renewal_failed")
		return false
	end
	return true
end

function ProfileService.release(player)
	local session = sessions[player]
	if not session then
		return
	end
	sessions[player] = nil
	loadStates[player] = nil
	if not session.ready then
		return
	end
	local snapshot = clone(session.profile)
	for attempt = 1, 3 do
		local ok = pcall(function()
			store:UpdateAsync(keyFor(player.UserId), function(current)
				if typeof(current) ~= "table" or typeof(current.session) ~= "table"
					or current.session.token ~= session.token then
					return nil
				end
				return { profile = snapshot, session = nil }
			end)
		end)
		if ok then
			return
		end
		if attempt < 3 then
			task.wait(attempt)
		end
	end
	warn(string.format("Falha ao liberar a posse do perfil de %d; ela expirará automaticamente", player.UserId))
end

task.spawn(function()
	while true do
		task.wait(RENEW_SECONDS)
		for player, session in pairs(sessions) do
			if player.Parent == Players and session.ready then
				renew(player, session)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(ProfileService.release)
game:BindToClose(function()
	for player in pairs(sessions) do
		ProfileService.release(player)
	end
end)

return ProfileService
