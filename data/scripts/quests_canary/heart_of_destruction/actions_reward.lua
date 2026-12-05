-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local heartDestructionReward = Action()
function heartDestructionReward.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if QC.uid_of(item) == 1038 then
		if player:getStorageValue(14337) < 1 then
			local container = player:addItem(43525)
			container:addItem(43512, 1)
			container:addItem(43538, 1)
			container:addItem(43536, 1)
			container:addItem(43509, 1)
			container:addItem(2160, 20)
			container:addItem(42721, 5)
			player:setStorageValue(14337, 1)
			player:addAchievement("Ender of the End")
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found an energetic backpack.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
		end
	end

	return true
end

QC.uid_A(heartDestructionReward, 1038)
heartDestructionReward:register()
