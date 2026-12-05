-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local notescoordinates = Action()

function notescoordinates.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U9_4.LiquidBlackQuest.Visitor"]) == 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found notes and coordinates.")
		player:addItem(34176, 1)
		player:setStorageValue(QS["Storage.Quest.U9_4.LiquidBlackQuest.Visitor"], 2)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Empty.")
	end

	return true
end

QC.uid_A(notescoordinates, 57743)
notescoordinates:register()
