-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local slimeGobbler = Action()
function slimeGobbler.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return Gobbler_onUse(player, item, fromPosition, target, toPosition, isHotkey)
end

slimeGobbler:id(32077)
slimeGobbler:register()
