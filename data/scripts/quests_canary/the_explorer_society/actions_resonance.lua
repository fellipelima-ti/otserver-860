-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local explorerSocietyResonance = Action()
function explorerSocietyResonance.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.uid == 40043 then
		if player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheIceMusic"]) == 60 and player:getStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"]) == 60 then
			player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.TheIceMusic"], 61)
			player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], 61)
			toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
			item:transform(7315)
			player:say("You recorded the ice music.", TALKTYPE_MONSTER_SAY)
		end
	end
	return true
end

explorerSocietyResonance:id(7242)
explorerSocietyResonance:register()
