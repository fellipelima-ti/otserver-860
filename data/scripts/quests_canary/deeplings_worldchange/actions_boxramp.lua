-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local boxRamp = Action()

function boxRamp.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"]) == 12 then
		player:removeItem(34165, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Clonk.")
		player:setStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"], 13)
		return true
	end
	return false
end

QC.uid_A(boxRamp, 1106)
boxRamp:register()
