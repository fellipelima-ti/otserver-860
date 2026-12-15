-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local questFirst = Action()

function questFirst.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"]) == 7 then
		player:addItem(2152, 10)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a reward.")
		player:setStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"], 8)
		return true
	end
	return false
end

QC.uid_A(questFirst, 1105)
questFirst:register()
