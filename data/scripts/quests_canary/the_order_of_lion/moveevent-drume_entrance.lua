-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local drumeEntrance = MoveEvent()
function drumeEntrance.onStepIn(creature, item, position, fromPosition)
	if creature:isPlayer() and not creature:canFightBoss("Drume") then
		creature:teleportTo(fromPosition, true)
		creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You've been into the skirmish in the last 10 hours.")
	end
	return true
end

QC.aid_M(drumeEntrance, 59601)
drumeEntrance:register()
