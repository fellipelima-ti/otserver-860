-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local crystalvortex = Action()
function crystalvortex.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"]) == 4 then
		if table.contains({ 34157 }, target.itemid) then
			player:removeItem(34162, 1)
			player:addItem(34018, 1)
			player:setStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"], 5)
		end
	end
	return true
end

crystalvortex:id(34162)
crystalvortex:register()
