--[[
	FolgaOt - manda a vocacao para o OTClient (opcode 210)
	O protocolo 8.60 nao informa a vocacao ao cliente: a barra de atalhos (action bar) achava que o jogador nao tinha
	vocacao e mostrava todas as magias apagadas. O cliente (mods/folgaot) usa este numero quando o protocolo da 0.
	Numeracao do cliente: knight 1, paladin 2, sorcerer 3, druid 4 (+10 promovido).
]]
local OPCODE = 210
local CLIENTE = {[1] = 3, [2] = 4, [3] = 2, [4] = 1, [5] = 13, [6] = 14, [7] = 12, [8] = 11}

function folgaotEnviarVocacao(player)
	if player and player:isPlayer() then
		player:sendExtendedOpcode(OPCODE, tostring(CLIENTE[player:getVocation():getId()] or 0))
	end
end

local login = CreatureEvent("FolgaOtVocacaoCliente")
function login.onLogin(player)
	local id = player:getId()
	addEvent(function()
		folgaotEnviarVocacao(Player(id))
	end, 1000)
	return true
end
login:register()
