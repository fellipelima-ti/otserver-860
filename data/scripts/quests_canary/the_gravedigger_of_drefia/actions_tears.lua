-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local gravediggerTears = Action()
function gravediggerTears.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.actionid ~= 4632 then
		return false
	end

	if player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission14"]) == 1 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission15"]) < 1 then
		player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission15"], 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The dragon tears glow and disappear. The old powers are appeased.")
		item:remove(3)
	end
	return true
end

gravediggerTears:id(39084)
gravediggerTears:register()
