-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local childrenMission3 = Action()

function childrenMission3.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U8_54.ChildrenOfTheRevolution.Questline"]) == 9 then
		player:setStorageValue(QS["Storage.Quest.U8_54.ChildrenOfTheRevolution.Questline"], 10)
		player:addItem(11100, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a flask of poison.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
	end

	return true
end

QC.uid_A(childrenMission3, 3164)
childrenMission3:register()
