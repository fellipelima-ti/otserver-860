-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local ultimateBoozer = Action()
function ultimateBoozer.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid ~= 8176 then
		return false
	end

	if player:getStorageValue(QS["Storage.Quest.U8_1.TibiaTales.UltimateBoozeQuest"]) == 1 then
		player:setStorageValue(QS["Storage.Quest.U8_1.TibiaTales.UltimateBoozeQuest"], 2)
	end
	player:removeItem(2007, 1)
	player:addItem(7495, 1)
	player:say("GULP, GULP, GULP", TALKTYPE_MONSTER_SAY, false, 0, toPosition)
	toPosition:sendMagicEffect(CONST_ME_SOUND_YELLOW)
	return true
end

-- FolgaOt: a garrafa ja tem script (fluids): a quest roda antes dele (data/scripts/lib/acoes_quest.lua)
folgaotAcaoQuest({2007}, ultimateBoozer.onUse)
