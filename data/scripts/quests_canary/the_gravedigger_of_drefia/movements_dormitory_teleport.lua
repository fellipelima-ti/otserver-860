-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local dormitoryTeleport = MoveEvent()

function dormitoryTeleport.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if QC.aid_of(item) == 4534 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission55"]) == 1 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission56"]) < 1 then
		player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission56"], 1)
		player:teleportTo(Position(33015, 32440, 10))
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You should hurry, try not to dwell here any longer than a few minutes.")
	else
		player:teleportTo(Position(33018, 32437, 10))
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The teleport is accessible only once.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
	end
	return true
end

dormitoryTeleport:type("stepin")
QC.aid_M(dormitoryTeleport, 4534, 4535)
dormitoryTeleport:register()
