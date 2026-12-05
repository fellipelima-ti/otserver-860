-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local zamuloshTeleport = MoveEvent()

function zamuloshTeleport.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if QC.aid_of(item) == 34313 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ZamuloshTeleports"]) >= 9 then
			player:teleportTo(Position(33618, 32620, 10))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "What was wrong is not necessarily right now. Nevertheless you nade it further.")
			return true
		else
			local pos = player:getPosition()
			pos.x = pos.x - 2
			player:teleportTo(pos)
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You don't have access to this teleport yet.")
			return true
		end
	elseif QC.aid_of(item) == 34314 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ZamuloshTeleports"]) >= 4 and player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Habitats.AllHabitats"]) >= 7 then
			player:teleportTo(Position(33618, 32620, 10))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "What was wrong is not necessarily right now. Nevertheless you nade it further.")
			player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ZamuloshTeleports"], 9)
			return true
		else
			local pos = player:getPosition()
			pos.x = pos.x - 2
			player:teleportTo(pos)
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You don't have access to this teleport yet.")
			return true
		end
	end
	return true
end

zamuloshTeleport:type("stepin")
QC.aid_M(zamuloshTeleport, 34313, 34314)
zamuloshTeleport:register()
