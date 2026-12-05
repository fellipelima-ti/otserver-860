-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local demonOakGrave = Action()
function demonOakGrave.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U8_2.TheDemonOak.Done"]) == 2 then
		player:teleportTo(DEMON_OAK_REWARDROOM_POSITION)
		DEMON_OAK_REWARDROOM_POSITION:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end
end

QC.uid_A(demonOakGrave, 1001)
demonOakGrave:register()
