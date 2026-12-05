-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local enterDiprathTeleport = MoveEvent()

function enterDiprathTeleport.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local destination = Position(33083, 32568, 14)
	if player:getStorageValue(QS["Storage.Quest.U7_4.TheAncientTombs.DiprathSwitchesGlobalStorage"]) < 7 then
		player:teleportTo(fromPosition, true)
		fromPosition:sendMagicEffect(CONST_ME_TELEPORT)
	else
		player:teleportTo(destination)
		destination:sendMagicEffect(CONST_ME_TELEPORT)
	end

	return true
end

enterDiprathTeleport:type("stepin")
QC.uid_M(enterDiprathTeleport, 50137)
enterDiprathTeleport:register()
