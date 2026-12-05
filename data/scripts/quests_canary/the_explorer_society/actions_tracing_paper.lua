-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local explorerSocietyPaper = Action()
function explorerSocietyPaper.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid == 1560 and target.uid == 3010 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheRuneWritings"]) == 42 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 42 then
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheRuneWritings"], 43)
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 43)
		item:transform(4854)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	end
	return true
end

explorerSocietyPaper:id(4853)
explorerSocietyPaper:register()
