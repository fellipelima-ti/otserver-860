-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local gravediggerScroll = Action()
function gravediggerScroll.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission53"]) == 1 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission54"]) < 1 then
		player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission54"], 1)
		player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission55"], 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Somebody left a card. It says: Looking for the scroll? Come find me. Take the stairs next to the students. Dorm.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
	end
	return true
end

QC.aid_A(gravediggerScroll, 4662)
gravediggerScroll:register()
