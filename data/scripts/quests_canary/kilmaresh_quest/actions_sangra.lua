-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local sangra = Action()

function sangra.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Nine.Owl"]) == 2 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The arrow is still sticking in the tree. Fresh blood keeps trickling from the spot where the arrow hit the trunk.")
		player:setStorageValue(QS["Storage.Quest.U12_20.KilmareshQuest.Tem.Bleeds"], 1)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Sorry")
	end
	return true
end

QC.uid_A(sangra, 57526)
sangra:register()
