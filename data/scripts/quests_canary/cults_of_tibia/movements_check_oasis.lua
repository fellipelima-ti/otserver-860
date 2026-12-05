-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local checkOasis = MoveEvent()

function checkOasis.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U11_40.CultsOfTibia.Life.Mission"]) == 2 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a lovely oasis with green fauna and juicy fruit. You didn't expect that.")
		player:setStorageValue(QS["Storage.Quest.U11_40.CultsOfTibia.Life.Mission"], 3)
	end
	return true
end

checkOasis:type("stepin")
QC.aid_M(checkOasis, 5560)
checkOasis:register()
