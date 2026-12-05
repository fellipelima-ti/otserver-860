-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local wrathEmperorMiss12Just = Action()

function wrathEmperorMiss12Just.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U8_6.WrathOfTheEmperor.Mission12"]) == 0 then
		player:addOutfit(366, 0)
		player:addOutfit(367, 0)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found some clothes in wardrobe")
		player:setStorageValue(QS["Storage.Quest.U8_6.WrathOfTheEmperor.Mission12"], 1) --Questlog, Wrath of the Emperor "Mission 12: Just Rewards"
		player:setStorageValue(1150, 1)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The wardrobe is empty.")
		player:setStorageValue(1150, 1)
	end
	return true
end

QC.uid_A(wrathEmperorMiss12Just, 3200)
wrathEmperorMiss12Just:register()
