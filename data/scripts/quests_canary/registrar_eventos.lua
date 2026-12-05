-- FolgaOt: liga os eventos de morte dos bosses das quests portadas do Canary (no Canary isso vem no arquivo do monstro)
local EVENTOS = {
	["ushuriel"] = "InquisitionBossDeath", ["zugurosh"] = "InquisitionBossDeath", ["madareth"] = "InquisitionBossDeath",
	["latrivan"] = "InquisitionBossDeath", ["golgordan"] = "InquisitionBossDeath", ["annihilon"] = "InquisitionBossDeath",
	["hellgorak"] = "InquisitionBossDeath", ["ungreez"] = "UngreezDeath",
}

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	local e = EVENTOS[monster:getName():lower()]
	if e then
		monster:registerEvent(e)
	end
	return true
end
nascer:register()
