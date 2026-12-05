-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local inServiceYalaharReward = Action()
function inServiceYalaharReward.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if QC.uid_of(item) == 3088 then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) == 53 then
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"], 54)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Mission10"], 5) -- StorageValue for Questlog "Mission 10: The Final Battle"
			player:addItem(9776, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a yalahari armor.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
		end
	elseif QC.uid_of(item) == 3089 then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) == 53 then
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"], 54)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Mission10"], 5) -- StorageValue for Questlog "Mission 10: The Final Battle"
			player:addItem(9778, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a yalahari mask.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
		end
	elseif QC.uid_of(item) == 3090 then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) == 53 then
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"], 54)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Mission10"], 5) -- StorageValue for Questlog "Mission 10: The Final Battle"
			player:addItem(9777, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a yalahari leg piece.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
		end
	elseif QC.uid_of(item) == 30091 then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) == 53 then
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"], 54)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Mission10"], 5) -- StorageValue for Questlog "Mission 10: The Final Battle"
			player:addItem(50289, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a pair of yalahari footwraps.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
		end
	end

	return true
end

QC.uid_A(inServiceYalaharReward, 3088, 3089, 3090, 30091)
inServiceYalaharReward:register()
