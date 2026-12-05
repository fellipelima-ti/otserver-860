-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local lowerRoshamuulMortar = Action()
function lowerRoshamuulMortar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not target or type(target) ~= "userdata" or not target:isItem() then
		return false
	end

	if (target:getId() == 2873) and (target:getFluidType() == 1) then
		item:transform(2005, 0)
		target:transform(40170)
	end
	return true
end

lowerRoshamuulMortar:id(40169)
lowerRoshamuulMortar:register()
