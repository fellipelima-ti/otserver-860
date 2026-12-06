-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local actions_ceirons_waterskin = Action()

function actions_ceirons_waterskin.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid == 5663 and target.uid == 40096 and player:getStorageValue(QS["Storage.Quest.U7_8.DruidOutfits.CeironsWaterskin"]) ~= 1 then
		toPosition:sendMagicEffect(CONST_ME_LOSEENERGY)
		item:transform(9109)
		player:setStorageValue(QS["Storage.Quest.U7_8.DruidOutfits.CeironsWaterskin"], 1)
		player:say("You have successfully collected a special water sample from the hydra cave.", TALKTYPE_MONSTER_SAY)
		return true
	end

	return false
end

-- FolgaOt: a waterskin ja tem script (fluids): a quest roda antes dele (data/scripts/lib/acoes_quest.lua)
folgaotAcaoQuest({2031}, actions_ceirons_waterskin.onUse)
