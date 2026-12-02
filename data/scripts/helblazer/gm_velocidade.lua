--[[
	FolgaOt - /speed (so a equipe: GM/God)
	/speed 2000     fica com velocidade 2000 (continua ao relogar)
	/speed normal   volta a velocidade normal
	A velocidade maxima aceita e 3000.
]]

local STORAGE_VELOCIDADE = 47990

local function aplicar(player, alvo)
	local delta = alvo - player:getSpeed()
	if delta ~= 0 then
		player:changeSpeed(delta)
	end
end

local cmd = TalkAction("/speed")
function cmd.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	param = (param or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	if param == "normal" or param == "0" then
		player:setStorageValue(STORAGE_VELOCIDADE, -1)
		aplicar(player, player:getBaseSpeed())
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Velocidade normal.")
		return false
	end
	local v = tonumber(param)
	if not v then
		player:sendCancelMessage("Uso: /speed 2000  ou  /speed normal")
		return false
	end
	v = math.max(100, math.min(3000, math.floor(v)))
	player:setStorageValue(STORAGE_VELOCIDADE, v)
	aplicar(player, v)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("Velocidade: %d (fica ao relogar; /speed normal para voltar).", v))
	return false
end
cmd:separator(" ")
cmd:register()

-- ao logar: a equipe volta com a velocidade escolhida
local login = CreatureEvent("FolgaOtGmVelocidade")
function login.onLogin(player)
	local v = player:getStorageValue(STORAGE_VELOCIDADE)
	if v > 0 and player:getGroup():getAccess() then
		addEvent(function(cid)
			local p = Player(cid)
			if p then
				aplicar(p, v)
			end
		end, 500, player:getId())
	end
	return true
end
login:register()
