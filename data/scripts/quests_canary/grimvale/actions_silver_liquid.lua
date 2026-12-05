-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local grimValeSilver = Action()
function grimValeSilver.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid == 2578 or target.itemid == 2579 then
		target:transform(42074)
		item:remove()
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		toPosition:sendMagicEffect(CONST_ME_POFF)
	else
		return false
	end
	return true
end

grimValeSilver:id(42058)
grimValeSilver:register()
