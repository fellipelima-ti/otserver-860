-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local svargrondArenaPlayerDeath = CreatureEvent("SvargrondArenaPlayerDeath")

function svargrondArenaPlayerDeath.onDeath(player, corpse, killer, mostDamageKiller, unjustified, mostDamageUnjustified)
	if player:getStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.PitDoor"]) > 0 then
		player:setStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.PitDoor"], 0)
	end
end

svargrondArenaPlayerDeath:register()
