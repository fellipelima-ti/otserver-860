-- FolgaOt: registros da Soul War que nao podem ficar na lib (data/scripts/lib/quests_soulwar.lua)
-- Carrega antes dos spell_*.lua (ordem alfabetica): o "megalomania blue" precisa da zona criada pela alavanca.

-- alavancas dos bosses (no Canary isso e chamado em data/scripts/lib/quests.lua)
RegisterSoulWarBossesLevers()

-- eventos de criatura de cada tipo de monstro (no Canary vem no arquivo do monstro)
local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	SoulWarLigarEventos(monster)
	return true
end
nascer:register()
