-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local explorerSocietyBotanist = Action()

function explorerSocietyBotanist.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid == 4138 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.ThePlantCollection"]) == 18 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 18 then
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.ThePlantCollection"], 19)
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 19)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		item:transform(4870)
	elseif target.itemid == 4149 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.ThePlantCollection"]) == 21 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 21 then
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.ThePlantCollection"], 22)
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 22)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		item:transform(4871)
	elseif target.itemid == 4142 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.ThePlantCollection"]) == 24 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 24 then
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.ThePlantCollection"], 25)
		player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 25)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		item:transform(4872)
	elseif target.itemid == 5659 and target.uid == 3152 and player:getStorageValue(QS["Storage.Quest.U7_8.DruidOutfits.GriffinclawFlower"]) ~= 1 then --Mission-independent function that uses the same item
		toPosition:sendMagicEffect(CONST_ME_MAGIC_RED)
		item:transform(5937)
		target:transform(5687)
		player:setStorageValue(QS["Storage.Quest.U7_8.DruidOutfits.GriffinclawFlower"], 1)
		player:say("You successfully took a sample of the rare griffinclaw flower.", TALKTYPE_MONSTER_SAY)
	end

	return true
end

explorerSocietyBotanist:id(4869)
explorerSocietyBotanist:register()
