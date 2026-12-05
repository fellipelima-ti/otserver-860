-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local whatFoolishWorn = Action()

function whatFoolishWorn.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.actionid == 4203 then
		if player:getStorageValue(QS["Storage.Quest.U8_1.WhatAFoolishQuest.Questline"]) ~= 34 or player:getStorageValue(QS["Storage.Quest.U8_1.WhatAFoolishQuest.OldWornCloth"]) == 1 then
			return false
		end

		player:setStorageValue(QS["Storage.Quest.U8_1.WhatAFoolishQuest.OldWornCloth"], 1)
		player:say("Amazing! That was quite fast!", TALKTYPE_MONSTER_SAY)
		toPosition:sendMagicEffect(CONST_ME_BLOCKHIT)
		item:transform(7501)
		return true
	else
		return false
	end
end

whatFoolishWorn:id(7500)
whatFoolishWorn:register()
