-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local ferumbrasAscendantHabitatLever = Action()
function ferumbrasAscendantHabitatLever.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.HabitatsAccess"]) >= 1 then
		return false
	end

	if item.itemid == 10044 then
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.HabitatsAccess"], 1)
		item:transform(10045)
	elseif item.itemid == 10045 then
		item:transform(10044)
	end
	return true
end

QC.aid_A(ferumbrasAscendantHabitatLever, 34324)
ferumbrasAscendantHabitatLever:register()
