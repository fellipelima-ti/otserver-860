-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local glasshoneyfun = Action()

function glasshoneyfun.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Eighth.Narsai"]) == 2 then
		if table.contains({ 51376 }, target.itemid) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You are gently squishing some of the honey palm blossoms and golden honey is depping into the jug.")
			player:removeItem(51331, 1)
			player:addItem(51332, 1)
		end
	else
		player:sendTextMessage(MESSAGE_FAILURE, "Sorry, not possible.")
	end

	return true
end

glasshoneyfun:id(51331)
glasshoneyfun:register()
