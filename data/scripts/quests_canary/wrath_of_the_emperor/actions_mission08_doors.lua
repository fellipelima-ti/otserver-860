-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local doors = Action()
function doors.onUse(player, target)
	if not player then
		return true
	end
	local pos = player:getPosition()
	local tpos = target:getPosition()
	if pos.y == 31112 then
		player:teleportTo(Position(tpos.x, tpos.y - 1, 12))
		pos:sendMagicEffect(CONST_ME_POFF)
	else
		player:teleportTo(Position(tpos.x, tpos.y + 1, 12))
		pos:sendMagicEffect(CONST_ME_POFF)
	end
	return true
end

doors:id(12097)
doors:register()
