-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local buckets = {
	[20053] = 20054,
	[20054] = 20053,
}

local lowerRoshamuulMixtune = Action()

function lowerRoshamuulMixtune.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not target or type(target) ~= "userdata" or not target:isItem() then
		return false
	end

	if target:getId() == buckets[item:getId()] then
		item:transform(2005, 0)
		target:transform(40169)
	end
	return true
end

lowerRoshamuulMixtune:id(40053, 40054)
lowerRoshamuulMixtune:register()
