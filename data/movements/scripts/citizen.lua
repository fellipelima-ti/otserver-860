-- Portais de cidadania (action id = actionIds.citizenship + id da cidade)
-- O mapa global (x > 10000) foi juntado ao nosso com as cidades renumeradas (+5, ver
-- tools/juntar_mapas.py), mas os action ids dos portais dele continuaram com a numeracao antiga.
local OFFSET_MAPA_GLOBAL = 5

function onStepIn(creature, item, position, fromPosition)
	if item.actionid > actionIds.citizenship and item.actionid < actionIds.citizenshipLast then
		if not creature:isPlayer() then
			return false
		end
		-- o portal VIP de Thais nao muda a cidade (ver data/scripts/helblazer/vip.lua)
		if HELBLAZER_VIP and position == HELBLAZER_VIP.portal then
			return true
		end
		local id = item.actionid - actionIds.citizenship
		if position.x > 10000 then
			id = id + OFFSET_MAPA_GLOBAL
		end
		local town = Town(id)
		if not town then
			return false
		end
		creature:setTown(town)
		creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Agora voce e cidadao de " .. town:getName() .. ".")
	end
	return true
end
