-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local cultsOfTibiaCrate = Action()
function cultsOfTibiaCrate.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local posCrate = Position(33300, 32277, 12)
	-- Document
	if item:getPosition() == posCrate then
		if player:getStorageValue(QS["Storage.Quest.U11_40.CultsOfTibia.MotA.Mission"]) == 7 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Perfect! You took a wonderful loupe from this crate.")
			player:addItem(45306, 1)
			player:setStorageValue(QS["Storage.Quest.U11_40.CultsOfTibia.MotA.Mission"], 8)
		elseif player:getStorageValue(QS["Storage.Quest.U11_40.CultsOfTibia.MotA.Mission"]) > 7 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already took the magnifier.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This crate belongs to Angelo. You should talk to him before taking something out.")
		end
	end
	return true
end

QC.aid_A(cultsOfTibiaCrate, 5523)
cultsOfTibiaCrate:register()
