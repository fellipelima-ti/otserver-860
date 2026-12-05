-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local explorerSocietyButterfly = Action()
function explorerSocietyButterfly.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid == 4993 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheButterflyHunt"]) == 9 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 9 then
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheButterflyHunt"], 10)
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 10)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		item:transform(4866)
		target:remove()
	elseif target.itemid == 4994 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheButterflyHunt"]) == 12 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 12 then
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheButterflyHunt"], 13)
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 13)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		item:transform(4867)
		target:remove()
	elseif target.itemid == 4992 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheButterflyHunt"]) == 15 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 15 then
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheButterflyHunt"], 16)
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 16)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		item:transform(4868)
		target:remove()
	end
	return true
end

explorerSocietyButterfly:id(4865)
explorerSocietyButterfly:register()
