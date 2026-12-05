-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local whatFoolishContract = Action()
function whatFoolishContract.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid ~= 7492 then
		return false
	end

	if player:getStorageValue(QS["Storage.Quest.U8_1.WhatAFoolishQuest.Contract"]) ~= 1 then
		return false
	end

	player:say("You sign the contract", TALKTYPE_MONSTER_SAY)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	item:remove()
	target:transform(7491)
	return true
end

whatFoolishContract:id(2600)
whatFoolishContract:register()
