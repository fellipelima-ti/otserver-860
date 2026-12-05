-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local gnomeOrdnance = MoveEvent()

function gnomeOrdnance.onStepIn(creature, position, fromPosition, toPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Gnomes.Ordnance"]) == 1 then
		player:setStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Gnomes.Ordnance"], 2)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You started an escort, get everyone to safety!")
	end
	return true
end

gnomeOrdnance:type("stepin")
QC.aid_M(gnomeOrdnance, 57241)
gnomeOrdnance:register()
