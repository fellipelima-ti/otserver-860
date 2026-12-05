-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local ferumbrasAscendantBoneWall = Action()
function ferumbrasAscendantBoneWall.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.BoneFluteWall"]) < 1 then
		player:addItem(42254)
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.BoneFluteWall"], 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a bone flute.")
		toPosition:sendMagicEffect(CONST_ME_THUNDER)
	else
		return false
	end
	return true
end

QC.aid_A(ferumbrasAscendantBoneWall, 54386)
ferumbrasAscendantBoneWall:register()
