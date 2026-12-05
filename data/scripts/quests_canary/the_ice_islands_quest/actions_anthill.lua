-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local iceAntHill = Action()

function iceAntHill.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local mast = { x = 32360, y = 31365, z = 7 }

	if target.itemid == 3323 and item.itemid == 2014 then
		if player:getStorageValue(QS["Storage.Quest.U8_0.TheIceIslands.Questline"]) == 6 then
			toPosition:sendMagicEffect(CONST_ME_GROUNDSHAKER)
			player:setStorageValue(QS["Storage.Quest.U8_0.TheIceIslands.Mission03"], 2) -- Questlog The Ice Islands Quest, Nibelor 2: Ecological Terrorism
			player:say("You fill the jug with ants.", TALKTYPE_MONSTER_SAY)
			item:transform(7244)
		end
	elseif target.itemid == 4942 and item.itemid == 7244 and toPosition.x == mast.x and toPosition.y == mast.y and toPosition.z == mast.z then
		if player:getStorageValue(QS["Storage.Quest.U8_0.TheIceIslands.Questline"]) == 6 then
			toPosition:sendMagicEffect(CONST_ME_HITAREA)
			player:setStorageValue(QS["Storage.Quest.U8_0.TheIceIslands.Questline"], 7)
			player:setStorageValue(QS["Storage.Quest.U8_0.TheIceIslands.Mission03"], 3) -- Questlog The Ice Islands Quest, Nibelor 2: Ecological Terrorism
			player:say("You released ants on the hill.", TALKTYPE_MONSTER_SAY)
			player:removeItem(2014, 1)
		end
	end

	return true
end

iceAntHill:id(2014, 7244)
iceAntHill:register()
