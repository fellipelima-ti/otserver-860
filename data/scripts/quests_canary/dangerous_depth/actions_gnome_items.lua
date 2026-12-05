-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local dangerousDepthItems = Action()

function dangerousDepthItems.onUse(player, item)
	if QC.uid_of(item) == 57235 then
		if player:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Gnomes.GnomeChartPaper"]) == 1 then
			player:addItem(47308, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a gnome charts.")
			player:setStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Gnomes.GnomeChartPaper"], 2)
		elseif player:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Gnomes.GnomeChartPaper"]) == 2 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You can not use this item again.")
		end
	elseif QC.uid_of(item) == 57236 then
		if player:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Gnomes.GnomeChartChest"]) == 1 then
			player:addItem(47307, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a gnome trignometre.")
			player:setStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Gnomes.GnomeChartChest"], 2)
		elseif player:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Gnomes.GnomeChartChest"]) == 2 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "It is empty.")
		end
	end

	return true
end

QC.uid_A(dangerousDepthItems, 57235, 57236)
dangerousDepthItems:register()
