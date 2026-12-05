-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local heroRathletonReward = Action()
function heroRathletonReward.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(24850) < 1 then
		player:addItem(41203, 5)
		player:addItem(2152, 4)
		player:addItem(41897)
		player:addItem(9971)
		player:addItem(7909)
		player:addAchievement("The Professors Nut")
		player:setStorageValue(24850, 1) -- storage da recompensa
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You opened the Maxxen's chest.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
	end
	return true
end

QC.uid_A(heroRathletonReward, 24850)
heroRathletonReward:register()
