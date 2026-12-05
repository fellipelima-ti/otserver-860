-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local secretServiceBugs = Action()
function secretServiceBugs.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.uid ~= 22005 then
		return false
	end

	if player:getStorageValue(QS["Storage.Quest.U8_1.SecretService.CGBMission03"]) == 1 then
		player:setStorageValue(QS["Storage.Quest.U8_1.SecretService.CGBMission03"], 2)
		item:remove()
		for i = 32909, 32912 do
			Game.createItem(8016, 1, Position(i, 32112, 7))
		end
		player:say("The bugs are at work!", TALKTYPE_MONSTER_SAY)
	end
	return true
end

secretServiceBugs:id(7698)
secretServiceBugs:register()
