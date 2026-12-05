-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local keyForge = Action()

function keyForge.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target.itemid == 8649 or target.itemid == 8650 or target.itemid == 8651 or target.itemid == 8652 then
		if item.itemid == 47263 then
			item:transform(47266)
			target:decay()
			return true
		elseif item.itemid == 47264 then
			item:transform(47265)
			target:decay()
			return true
		end
	elseif target.itemid == 47266 or target.itemid == 47265 then
		if item.itemid == 47266 then
			target:transform(47267)
			return item:remove(1)
		elseif item.itemid == 47265 then
			target:transform(47267)
			return item:remove(1)
		end
	elseif target.itemid == 2555 then
		if item.itemid == 47267 then
			toPosition:sendMagicEffect(CONST_ME_BLOCKHIT)
			item:transform(47268)
			return true
		end
	elseif target.itemid == 11030 then
		if item.itemid == 47268 then
			toPosition:sendMagicEffect(CONST_ME_POFF)
			item:transform(47269)
			return true
		end
	end
end

keyForge:id(47263, 47264, 47266, 47265, 47267, 47268)
keyForge:register()
