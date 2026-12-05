-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local destroyPies = MoveEvent()

function destroyPies.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U8_1.WhatAFoolishQuest.PieBoxTimer"]) > os.time() then
		player:getStorageValue(QS["Storage.Quest.U8_1.WhatAFoolishQuest.PieBoxTimer"], 1)
	end

	local pieBox = player:getItemById(8218, true)
	if not pieBox then
		return true
	end

	pieBox:transform(2250)
	player:getPosition():sendMagicEffect(CONST_ME_POFF)
	player:say("Stand still! These pies are confiscated!", TALKTYPE_MONSTER_SAY, false, player, Position(33189, 31788, 7))
	player:say("Dirty pie smuggler!", TALKTYPE_MONSTER_SAY, false, player, Position(33193, 31788, 7))
	return true
end

destroyPies:type("stepin")
QC.aid_M(destroyPies, 4201)
destroyPies:register()
