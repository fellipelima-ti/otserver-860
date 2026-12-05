-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local actions_isles_telescope = Action()

function actions_isles_telescope.onUse(player, item, fromPosition, itemEx, toPosition)
	if player:getStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.SmallIslands.BoatStages"]) == 2 then
		player:setStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.SmallIslands.BoatStages"], 3)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The telescope provides a perfect view over the endless ocean - no land in sight")
	end

	return true
end

QC.aid_A(actions_isles_telescope, 4935)
actions_isles_telescope:register()
