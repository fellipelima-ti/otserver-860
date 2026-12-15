-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local statuegod = Action()
function statuegod.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"]) == 6 then
		if table.contains({ 33827 }, target.itemid) then
			player:removeItem(34018, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You carefully insert the blood red gem but it would take a hundred hearts to replace the original.")
			player:setStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"], 7) -- FolgaOt: no Canary ficava em 6 e a quest travava
		end
	end
	return true
end

statuegod:id(34018)
statuegod:register()
