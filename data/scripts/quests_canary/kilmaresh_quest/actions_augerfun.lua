-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local augerfun = Action()

function augerfun.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Eighth.Narsai"]) == 2 then
		if table.contains({ 51377 }, target.itemid) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You are gathering some catus milk.")
			player:addItem(51335, 1)
		end
	else
		player:sendTextMessage(MESSAGE_FAILURE, "Sorry, not possible.")
	end

	return true
end

augerfun:id(51334)
augerfun:register()
