-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local inServiceYalaharMatrix = Action()
function inServiceYalaharMatrix.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if table.contains({ 7911, 7912 }, target.itemid) and target.actionid == 100 then
		if table.contains({ 9743, 9744 }, item.itemid) and player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.MatrixState"]) < 1 then
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.MatrixState"], 1)
			item:remove(1)
			toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
			player:say("The machine was activated.", TALKTYPE_MONSTER_SAY)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"], 46)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Mission08"], 3) -- StorageValue for Questlog "Mission 08: Dangerous Machinations"
		end
	end
	return true
end

inServiceYalaharMatrix:id(9743, 9744)
inServiceYalaharMatrix:register()
