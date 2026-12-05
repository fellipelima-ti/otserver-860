-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local keeperKill = CreatureEvent("TheKeeperDeath")
function keeperKill.onDeath(creature)
	Game.setStorageValue(QS["Storage.Quest.U8_6.WrathOfTheEmperor.Mission03"], 0)
	return true
end

keeperKill:register()
