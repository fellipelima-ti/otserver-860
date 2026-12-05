-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local actions_colourfulMushroom = Action()

function actions_colourfulMushroom.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U12_00.TheDreamCourts.TheSevenKeys.MushRoom"]) == 1 then
		player:removeItem(50009, 1)
		player:setStorageValue(QS["Storage.Quest.U12_00.TheDreamCourts.TheSevenKeys.MushRoom"], 2)
		player:setStorageValue(QS["Storage.Quest.U12_00.TheDreamCourts.TheSevenKeys.Count"], player:getStorageValue(QS["Storage.Quest.U12_00.TheDreamCourts.TheSevenKeys.Count"]) + 1)
		return true
	end
end

actions_colourfulMushroom:id(50009)
actions_colourfulMushroom:register()
