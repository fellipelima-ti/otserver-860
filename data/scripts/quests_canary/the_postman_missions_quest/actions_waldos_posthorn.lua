-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local postmanWaldos = Action()
function postmanWaldos.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U7_24.ThePostmanMissions.Mission08"]) == 1 then
		player:setStorageValue(QS["Storage.Quest.U7_24.ThePostmanMissions.Mission08"], 2)
		player:addItem(2332, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You found Waldo's posthorn.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The dead human is empty.")
	end
	return true
end

QC.uid_A(postmanWaldos, 3118)
postmanWaldos:register()
