-- FolgaOt - /pos x, y, z (GMs): teleporta para uma posicao do mapa
local pos = TalkAction("/pos")
function pos.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	local x, y, z = param:match("(%d+)%D+(%d+)%D+(%d+)")
	if not x then
		local p = player:getPosition()
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("Voce esta em %d, %d, %d. Uso: /pos x, y, z", p.x, p.y, p.z))
		return false
	end
	local destino = Position(tonumber(x), tonumber(y), tonumber(z))
	if not Tile(destino) then
		player:sendCancelMessage("Essa posicao nao existe no mapa.")
		return false
	end
	player:teleportTo(destino)
	destino:sendMagicEffect(CONST_ME_TELEPORT)
	return false
end
pos:separator(" ")
pos:register()
