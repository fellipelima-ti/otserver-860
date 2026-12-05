-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local pitsOfInfernoFountain = Action()
function pitsOfInfernoFountain.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.FountainOfLife"]) == 1 then
		return false
	end

	player:addHealth(player:getMaxHealth())
	player:addMana(player:getMaxMana())
	player:addAchievement("Fountain of Life")
	player:setStorageValue(QS["Storage.FountainOfLife"], 1)
	player:say("You feel very refreshed and relaxed.", TALKTYPE_MONSTER_SAY)
	return true
end

QC.aid_A(pitsOfInfernoFountain, 8815)
pitsOfInfernoFountain:register()
