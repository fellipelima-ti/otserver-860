-- FolgaOt: liga os eventos de criatura das quests portadas do Canary (no Canary isso vem no arquivo do monstro)
-- a lista QC_EVENTOS e gerada por tools/portar_quests_canary.py (data/scripts/lib/quests_canary_dados.lua)
local EXTRA = {
	["ushuriel"] = {"InquisitionBossDeath"}, ["zugurosh"] = {"InquisitionBossDeath"}, ["madareth"] = {"InquisitionBossDeath"},
	["latrivan"] = {"InquisitionBossDeath"}, ["golgordan"] = {"InquisitionBossDeath"}, ["annihilon"] = {"InquisitionBossDeath"},
	["hellgorak"] = {"InquisitionBossDeath"}, ["ungreez"] = {"UngreezDeath"},
}

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	local nome = monster:getName():lower()
	for _, lista in ipairs({QC_EVENTOS and QC_EVENTOS[nome] or {}, EXTRA[nome] or {}}) do
		for _, e in ipairs(lista) do
			monster:registerEvent(e)
		end
	end
	return true
end
nascer:register()
