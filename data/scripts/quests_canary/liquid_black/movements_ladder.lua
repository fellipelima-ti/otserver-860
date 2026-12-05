-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local ladder = MoveEvent()

function ladder.onStepIn(creature, item, toPosition, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U9_4.LiquidBlackQuest.Visitor"]) >= 4 then
		player:getPosition():sendMagicEffect(CONST_ME_WATERSPLASH)
	else
		player:teleportTo(fromPosition, true)
		player:getPosition():sendMagicEffect(CONST_ME_WATERSPLASH)
	end
	return true
end

QC.aid_M(ladder, 57745)
ladder:register()
