-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local dangerousDepthChest = Action()

function dangerousDepthChest.onUse(player, item)
	if player:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Scouts.GnomishChest"]) == 1 then
		player:addItem(47498, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found gnomish pesticides.")
		player:setStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Scouts.GnomishChest"], 2)
	elseif player:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Scouts.GnomishChest"]) == 2 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "It is empty.")
	end
	return true
end

QC.uid_A(dangerousDepthChest, 57234)
dangerousDepthChest:register()
