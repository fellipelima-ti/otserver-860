--[[
	FolgaOt - clima: de tempos em tempos chove no mapa todo (para todos ao mesmo tempo).
	O servidor so avisa o OTClient FolgaOt (opcode 212); o cliente desenha a chuva ao ar livre (cliente/mods/folgaot_clima).
	A neve das terras geladas e sempre ligada, direto no cliente.
	/chuva on|off  (GM) liga ou desliga a chuva agora
]]

local OPCODE = 212
local CLIMA = {
	intervaloMin = 20 * 60, intervaloMax = 45 * 60, -- tempo sem chuva entre uma e outra (segundos)
	duracaoMin = 4 * 60, duracaoMax = 9 * 60,        -- quanto tempo a chuva dura
}

local chovendo = false
local proxima = os.time() + math.random(CLIMA.intervaloMin, CLIMA.intervaloMax)
local fim = 0

local function avisar(player)
	player:sendExtendedOpcode(OPCODE, chovendo and "1" or "0")
end

local function mudar(chuva)
	chovendo = chuva
	if chuva then
		fim = os.time() + math.random(CLIMA.duracaoMin, CLIMA.duracaoMax)
	else
		proxima = os.time() + math.random(CLIMA.intervaloMin, CLIMA.intervaloMax)
	end
	for _, p in ipairs(Game.getPlayers()) do
		avisar(p)
	end
end

local tempo = GlobalEvent("FolgaOtClima")
function tempo.onThink(interval)
	local agora = os.time()
	if chovendo and agora >= fim then
		mudar(false)
	elseif not chovendo and agora >= proxima then
		mudar(true)
	end
	return true
end
tempo:interval(30000)
tempo:register()

local login = CreatureEvent("FolgaOtClimaLogin")
function login.onLogin(player)
	if chovendo then
		addEvent(function(cid)
			local p = Player(cid)
			if p then
				avisar(p)
			end
		end, 1500, player:getId())
	end
	return true
end
login:register()

local cmd = TalkAction("/chuva")
function cmd.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	mudar(param:lower():find("on") ~= nil)
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Clima] Chuva " .. (chovendo and "ligada." or "desligada."))
	return false
end
cmd:separator(" ")
cmd:register()
