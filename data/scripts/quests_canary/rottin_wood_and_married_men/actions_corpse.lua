-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local rottinWoodCorpse = Action()

function rottinWoodCorpse.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if item.itemid == 32189 then
		local storageRottinWoodAndMariedCorpse = player:getStorageValue(QS["Storage.Quest.U8_7.RottinWoodAndTheMarriedMen.Corpse"])
		if player:getStorageValue(QS["Storage.Quest.U8_7.RottinWoodAndTheMarriedMen.Mission03"]) == 5 and storageRottinWoodAndMariedCorpse < 4 then
			player:say("You take no more gold than you actually need and release the merchant who makes away the very second you remove the ropes.", TALKTYPE_MONSTER_SAY)
			player:setStorageValue(QS["Storage.Quest.U8_7.RottinWoodAndTheMarriedMen.Corpse"], storageRottinWoodAndMariedCorpse + 1)
			item:remove(1)
		end
	end

	return true
end

rottinWoodCorpse:id(32189)
rottinWoodCorpse:register()
