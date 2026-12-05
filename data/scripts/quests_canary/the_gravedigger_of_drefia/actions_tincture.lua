-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local gravediggerTincture = Action()
function gravediggerTincture.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.actionid ~= 4635 then
		return false
	end

	if player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission23"]) == 1 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission24"]) < 1 then
		player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission24"], 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You crash the vial and spill the blood tincture. This altar is anointed.")
		item:remove()
	end
	return true
end

gravediggerTincture:id(38928)
gravediggerTincture:register()
