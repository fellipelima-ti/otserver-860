-- FolgaOt: ao ligar, poe os action ids das quests portadas do Canary nos itens do mapa (data/scripts/lib/quests_canary.lua)
local iniciar = GlobalEvent("FolgaOtQuestsCanary")
function iniciar.onStartup()
	return QC.ligarPontos()
end
iniciar:register()
