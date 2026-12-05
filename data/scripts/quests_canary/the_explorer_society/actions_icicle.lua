-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local explorerSocietyIcicle = Action()
function explorerSocietyIcicle.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid == 4995 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheIceDelivery"]) == 6 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 6 then
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheIceDelivery"], 7)
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 7)
		player:addItem(4848, 1)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	end
	return true
end

explorerSocietyIcicle:id(11421)
explorerSocietyIcicle:register()
