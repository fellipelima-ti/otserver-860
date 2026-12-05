-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bigfootBeer = Action()
function bigfootBeer.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.NeedsBeer"]) == 1 then
		player:setStorageValue(QS["Storage.Quest.U9_60.BigfootsBurden.NeedsBeer"], 0)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your mind feels refreshed!")
	end

	player:say("Gulp!", TALKTYPE_MONSTER_SAY)
	item:remove(1)
	return true
end

bigfootBeer:id(35794)
bigfootBeer:register()
