--[[
	FolgaOt - escadas de mao (ladders) que o data/actions/scripts/other/teleport.lua nao conhece

	Ladders do Tibia atual (itens novos, id do servidor = id do cliente + 20000) e duas do 8.60 que nao estavam
	registradas: usar sobe um andar (como as ladders 1386, 3678 e 5543).
]]

local LADDERS = {8599, 10035, 48656, 51129, 51130, 51262, 53770, 54243}

local subir = Action()
function subir.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local destino = Position(fromPosition.x, fromPosition.y, fromPosition.z)
	destino:moveUpstairs()
	if player:isPzLocked() and Tile(destino) and Tile(destino):hasFlag(TILESTATE_PROTECTIONZONE) then
		player:sendCancelMessage(RETURNVALUE_PLAYERISPZLOCKED)
		return true
	end
	player:teleportTo(destino, false)
	return true
end
subir:id(unpack(LADDERS))
subir:register()
